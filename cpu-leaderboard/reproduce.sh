#!/bin/bash
# One-command, CPU-only reproduction of the PHerc0841 w00 ink-checkpoint leaderboard (16 public checkpoints).
#
#   ./reproduce.sh --check      only verify that every prerequisite is in place, then exit
#   ./reproduce.sh --smoke      ~2 minute end-to-end test: 1 checkpoint (reader-v3) on one 512x512 px window (0.23 cm2);
#                               data check -> inference -> exact label alignment -> scoring -> JSON/MD tables. Writes ONLY to results_smoke/.
#   THREADS=6 ./reproduce.sh    the full run: 16 checkpoints on the 3.62 cm2 ROI (~35-45 min at 6 threads; THREADS=2 on a laptop ~3-5 min per checkpoint)
#
# Needs (Linux x86_64, CPU only, ~8 GB RAM free, ~10 GB disk):
#   * a Python 3.12 venv with CPU torch, numpy, zarr>=3, tifffile, imagecodecs, pillow, einops, timm, pyyaml, aiohttp (requirements-cpu.txt of the
#     Vesuvius CPU Reader repo). Point to it with  PY=/path/to/venv/bin/python  (default: $VESUVIUS_HOME/inkenv/bin/python, then python3).
#   * the Vesuvius CPU Reader repo (reader_core.py + vcr_lite). Defaults assume $VESUVIUS_HOME/model_menu/vesuvius-cpu-reader (VESUVIUS_HOME defaults to
#     /workspace/vesuvius). Override with READER_APP, VCR_SRC, READER_HOME (where reader-v3/argus-v3/scribblepu/reader-v4 .pth are kept), EXTRA_PYPATH.
#   * villa @ c8f3ba4:  mkdir -p villa_pinned && git -C <villa clone> archive c8f3ba4 vesuvius/src | tar -x -C villa_pinned
#   * optional for the polished figures: matplotlib (pip install matplotlib); without it the plain PIL figures are written instead.
set -euo pipefail
cd "$(dirname "$0")"
MODE=full; case "${1:-}" in --smoke) MODE=smoke;; --check) MODE=check;; "" ) ;; *) sed -n '2,9p' "$0"; exit 2;; esac
export VESUVIUS_HOME=${VESUVIUS_HOME:-/workspace/vesuvius}
if [ -z "${PY:-}" ]; then for c in "$VESUVIUS_HOME/inkenv/bin/python" "$(command -v python3 || true)"; do [ -x "$c" ] && PY=$c && break; done; fi
export PY READER_PY=$PY
T=${THREADS:-6}
export OMP_NUM_THREADS=$T MKL_NUM_THREADS=$T OPENBLAS_NUM_THREADS=$T
export READER_APP=${READER_APP:-$VESUVIUS_HOME/model_menu/vesuvius-cpu-reader/winapp/app/reader_core.py}
export VCR_SRC=${VCR_SRC:-$VESUVIUS_HOME/model_menu/vesuvius-cpu-reader/vcr_lite/src}
export READER_HOME=${READER_HOME:-$VESUVIUS_HOME/model_research/test/mm_home}
export EXTRA_PYPATH=${EXTRA_PYPATH:-$VESUVIUS_HOME/model_research/test/pydeps}

# ---- preflight: fail early with a clear message ----
fail() { echo "PREFLIGHT FAILED: $*" >&2; exit 1; }
[ -x "$PY" ] || fail "no usable Python: set PY=/path/to/venv/bin/python"
"$PY" -c "import torch, numpy, zarr, tifffile, PIL, einops, timm, yaml" 2>/dev/null || fail "$PY lacks torch/numpy/zarr/tifffile/pillow/einops/timm/pyyaml (see requirements-cpu.txt)"
[ -f "$READER_APP" ] || fail "Vesuvius CPU Reader not found at $READER_APP (set READER_APP / VESUVIUS_HOME)"
[ -d "$VCR_SRC" ] || fail "vcr_lite src not found at $VCR_SRC (set VCR_SRC)"
[ -d villa_pinned/src ] || [ -d villa_pinned/vesuvius/src ] || fail "put villa @ c8f3ba4 in villa_pinned/ (see header)"
[ "$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)" -gt 3500 ] || echo "WARNING: < 3.5 GB RAM available; run_model.py will pause (SIGSTOP) below 2.5 GB" >&2
echo "preflight ok: PY=$PY  threads=$T  mode=$MODE  (CPU only: no --cuda flag is ever passed)"
[ "$MODE" = check ] && exit 0

mkdir -p logs
fetch_data() {
  SEG=data/PHerc0841/segments/20260220213127-w00
  if [ -d "$SEG/surface-volumes" ] && [ -d "$SEG/ink-labels" ] && [ -z "${FORCE_FETCH:-}" ]; then echo "data present ($SEG); skipping download (FORCE_FETCH=1 to re-sync)"
  else python3 scripts/fetch_data.py; fi      # PHerc0841 w00 surface volume + labels (open data, CC BY-NC 4.0); stdlib only
}
ensure_skimage() { PYTHONPATH=third_party/pydeps "$PY" -c "import skimage" 2>/dev/null || { echo "installing scikit-image into third_party/pydeps"; \
  if command -v uv >/dev/null; then uv pip install --python "$PY" --target third_party/pydeps scikit-image; else "$PY" -m pip install --target third_party/pydeps scikit-image; fi; }; }
figures() { # $1 = out dir
  if PYTHONPATH=third_party/pydeps_plot "$PY" -c "import matplotlib" 2>/dev/null || "$PY" -c "import matplotlib" 2>/dev/null; then "$PY" scripts/make_figures_polished.py --out "$1"
  else echo "matplotlib missing -> plain figures"; "$PY" scripts/make_figures.py; fi; }

if [ "$MODE" = smoke ]; then
  S=results_smoke; ROI="2752 3264 2752 3264"          # y0 y1 x0 x1 inside the PHerc0841 w00 supervised area (most-inked 512 px window)
  H0=$(sha256sum results/leaderboard.json results/leaderboard_full.json 2>/dev/null || true)
  rm -rf "$S"; mkdir -p "$S/maps"
  fetch_data; ensure_skimage
  [ -f data/labels_exact_w00.npz ] || "$PY" scripts/prep_labels_exact.py          # exact canvas-map label transfer
  "$PY" scripts/run_model.py reader-v3 $ROI "$S/maps" "$T" 2                      # real CPU inference, timed (wall, CPU-s, peak RSS)
  "$PY" scripts/eval_full.py --maps "$S/maps" --out "$S" --bootstrap 100          # ROC/PR-AUC, Dice, clDice, block-bootstrap CIs
  "$PY" scripts/align_check.py "$S/maps/reader-v3" "$S/alignment_check.json"
  "$PY" scripts/write_tables.py "$S"                                              # results_smoke/leaderboard.json + .md
  "$PY" scripts/smoke_check.py "$S" reader-v3
  H1=$(sha256sum results/leaderboard.json results/leaderboard_full.json 2>/dev/null || true)
  if [ "$H0" = "$H1" ]; then echo "full-run results untouched (sha256 unchanged)"; else echo "ERROR: smoke run modified results/" >&2; exit 1; fi
  exit 0
fi

fetch_data
bash scripts/fetch_all.sh                           # every checkpoint (pinned URLs) + other held-out inputs (several GB)
ensure_skimage
"$PY" scripts/prep_labels_exact.py                    # exact canvas-map label transfer (+ plain resize for comparison)
"$PY" scripts/ckpt_provenance_all.py                  # leakage audit from the stored training configs
THREADS=$T bash scripts/run_full.sh                  # 16 checkpoints, sequential, timed (wall, CPU-s, peak RSS)
"$PY" scripts/eval_full.py --maps results/full_maps --out results --bootstrap 1000
"$PY" scripts/eval_full.py --maps results/full_maps --out results --bootstrap 200 --plain
"$PY" scripts/align_check.py results/full_maps/reader-v3
"$PY" scripts/write_tables.py results
figures results
echo "done: results/leaderboard.md, results/leaderboard.json, results/fig_*.png"
