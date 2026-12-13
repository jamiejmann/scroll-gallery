# CPU-only ink-checkpoint leaderboard on held-out PHerc0841 human labels

Run Sat Dec 12, 2026, 8:26-9:01 PM ET on the 8-vCPU / 16 GB box. Folder: `/workspace/vesuvius/december_prize_hunt/ink_leaderboard/`.
Every number below was measured in this run (scripts + raw logs in this folder). Pilot results from earlier today are superseded.

## Executive summary
- **16 public drop-in 9 um ink checkpoints** (villa `ink_9um` network, 68.2M params) run CPU-only on the same 3.62 cm² region of PHerc0841 w00,
  scored against the team's human ink labels moved onto the scan grid with the **exact tifxyz canvas map** (pilot used plain resize, which is 7 px off).
- **15 checkpoints verified held-out** (no PHerc0841 in their training data, by stored config + model card). **1 leaked and excluded from the ranking:
  jeff's 0846A sub-8 Reader V3 fine-tune** - its stored training config samples PHerc0841 w00 and ag405 (and PHerc1447) (it scores ROC-AUC 0.943, shown only as an in-distribution reference).
- **Top held-out ROC-AUC:** rectina-m4 0.936 [0.909, 0.960]; argus-v3 0.935 [0.906, 0.962]; rectina-m2 0.932 [0.902, 0.958]; argus-v3-ik-clean 0.931 [0.900, 0.957]; argus-v2 0.926 [0.893, 0.955]. Reader V3 (reference): reader-v3 0.916 [0.881, 0.948].
- **Significantly better than Reader V3 (paired bootstrap CI > 0):** rectina-m4, argus-v3, argus-v3-ik-clean. **Significantly worse:** scribblepu, rectina-m3, reader-v2, argus-v1, ink9-s43-75k, tequila-prod-s42, ink9-s42-75k. All others: not distinguishable from Reader V3 on this region.
- **Thin-stroke metric (cross-fitted clDice):** best argus-v3 0.779, argus-v3-ik-clean 0.748, reader-v3 0.733; Reader V3 0.733; Reader V4 0.709; ScribblePU 0.725.
- **CPU cost (6 threads, batch 2):** wall 23-39 s/cm², CPU 82-113 CPU-s/cm², peak RSS 1610-2488 MB. All checkpoints share one network, so cost differences come from tile size (Argus V3 runs at its authors' 256 px) and machine noise, not model quality.

## Leaderboard (held-out ranked first; leaked row last, unranked)
| # | Checkpoint | Status | ROC-AUC [95% CI] | dAUC vs Reader V3 [95% CI] | PR-AUC [95% CI] | Dice cv | F0.5 cv | clDice cv | FA@80 | wall s/cm² | CPU-s/cm² | Peak RSS MB | Licence |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | rectina-m4 | held-out | 0.936 [0.909, 0.960] | +0.020 [+0.006, +0.037] | 0.845 [0.785, 0.895] | 0.722 | 0.808 | 0.724 | 0.082 | 27 | 99 | 2430 | CC BY-NC 4.0 |
| 2 | argus-v3 | held-out | 0.935 [0.906, 0.962] | +0.019 [+0.004, +0.037] | 0.839 [0.779, 0.888] | 0.696 | 0.785 | 0.779 | 0.084 | 23 | 82 | 1624 | MIT |
| 3 | rectina-m2 | held-out | 0.932 [0.902, 0.958] | +0.015 [-0.004, +0.039] | 0.808 [0.743, 0.857] | 0.685 | 0.756 | 0.721 | 0.102 | 32 | 112 | 2427 | CC BY-NC 4.0 |
| 4 | argus-v3-ik-clean | held-out | 0.931 [0.900, 0.957] | +0.014 [+0.005, +0.026] | 0.831 [0.760, 0.886] | 0.708 | 0.778 | 0.748 | 0.097 | 26 | 99 | 2407 | MIT |
| 5 | argus-v2 | held-out | 0.926 [0.893, 0.955] | +0.010 [-0.003, +0.025] | 0.822 [0.754, 0.877] | 0.711 | 0.784 | 0.711 | 0.108 | 32 | 104 | 2442 | MIT |
| 6 | reader-v3 | held-out | 0.916 [0.881, 0.948] | ref | 0.815 [0.740, 0.872] | 0.691 | 0.786 | 0.733 | 0.135 | 30 | 107 | 2434 | MIT |
| 7 | rectina-m1 | held-out | 0.909 [0.873, 0.939] | -0.008 [-0.029, +0.013] | 0.781 [0.701, 0.839] | 0.652 | 0.747 | 0.709 | 0.144 | 31 | 88 | 1622 | CC BY-NC 4.0 |
| 8 | scribblepu | held-out | 0.904 [0.866, 0.937] | -0.012 [-0.021, -0.005] | 0.796 [0.713, 0.858] | 0.668 | 0.760 | 0.725 | 0.155 | 25 | 99 | 2420 | MIT |
| 9 | reader-v4 | held-out | 0.901 [0.864, 0.934] | -0.015 [-0.036, +0.003] | 0.773 [0.687, 0.839] | 0.623 | 0.744 | 0.709 | 0.174 | 27 | 99 | 2400 | MIT |
| 10 | rectina-m3 | held-out | 0.901 [0.866, 0.934] | -0.016 [-0.033, -0.001] | 0.798 [0.726, 0.856] | 0.668 | 0.777 | 0.699 | 0.148 | 35 | 89 | 1639 | CC BY-NC 4.0 |
| 11 | reader-v2 | held-out | 0.877 [0.831, 0.918] | -0.039 [-0.065, -0.019] | 0.750 [0.658, 0.820] | 0.638 | 0.734 | 0.659 | 0.213 | 39 | 98 | 1610 | MIT |
| 12 | argus-v1 | held-out | 0.863 [0.817, 0.903] | -0.053 [-0.078, -0.028] | 0.689 [0.586, 0.770] | 0.541 | 0.618 | 0.625 | 0.213 | 32 | 108 | 2488 | MIT |
| 13 | ink9-s43-75k | held-out | 0.781 [0.712, 0.839] | -0.136 [-0.199, -0.085] | 0.567 [0.427, 0.680] | 0.447 | 0.541 | 0.497 | 0.403 | 29 | 86 | 1613 | MIT |
| 14 | tequila-prod-s42 | held-out | 0.759 [0.699, 0.808] | -0.157 [-0.200, -0.120] | 0.569 [0.437, 0.659] | 0.482 | 0.581 | 0.506 | 0.486 | 29 | 87 | 1630 | CC BY-NC 4.0 |
| 15 | ink9-s42-75k | held-out | 0.746 [0.691, 0.806] | -0.170 [-0.224, -0.120] | 0.548 [0.419, 0.652] | 0.420 | 0.540 | 0.419 | 0.498 | 37 | 94 | 1615 | MIT |
| - | jeff-sub8-reader | leaked | 0.943 [0.912, 0.967] | +0.027 [-0.002, +0.060] | 0.894 [0.833, 0.938] | 0.765 | 0.824 | 0.804 | 0.050 | 35 | 113 | 2388 | MIT on MIT base |

ROI 3072x1344 px (3.62 cm²) of PHerc0841 w00 at 9.366 um; scored pixels: fully supervised, ink share >= 0.5 vs <= 0.05. cv = spatially cross-fitted threshold. clDice = thin-stroke (centerline) Dice. Runtime: 6 threads, batch 2, sequential, on the shared box (another agent's monitor process used ~1.6 cores throughout).

Full numbers (CIs, paired deltas, thresholds, centerline precision/recall, runtime fields, provenance, plain-resize AUC): `results/leaderboard.json`.

## Method
- **Data:** PHerc0841 segment 20260220213127-w00: 9.366 um / 113 keV surface volume (28 layers, 4220x4760) and the team's human labels of 2026-09-18
  (inklabels / supervision on the 2.403 um canvas), Vesuvius Challenge open data, CC BY-NC 4.0. ROI rows 384-3456, cols 2624-3968 covers all of w00's supervised area.
  Scored pixels: >= 95% supervised and CT present in the middle layer; ink share >= 0.5 = positive (about 355k px), <= 0.05 = negative (about 1.24M px).
- **Inference:** Vesuvius CPU Reader worker on villa `infer` (villa c8f3ba4), forward layer order (as the team publishes for 0841), overlap 0.5, Hann blending,
  checkpoint's stored tile size (384 px; Argus V3 at its authors' 256 px), sequential, 6 threads, batch 2, `nice`. Memory guard: SIGSTOP when system RAM < 2.5 GB (never triggered: paused 0 s in every run).
- **Exact label transfer:** `scripts/prep_labels_exact.py` - tifxyz canvas map (Chris Thomas & Sebastien Chicoineau, tifxyz-canvas-map; villa#2243) via inkbench.canvasmap (MIT, vendored in third_party/).
  Per axis p_9um = a + b p_2.4um with a = -7.81, b = 0.2565 for all three segments; the plain resize sits **(-7, -7) px** away from it (cross-correlation peak).
- **Metrics** (`scripts/eval_full.py`): exact ROC-AUC (tie-aware) and PR-AUC from 256-bin histograms of the uint8 maps; FA@80 = share of negatives flagged at 80% ink recall;
  Dice / IoU / F0.5 and clDice with a spatially cross-fitted threshold (fit on one half of the region, scored on the other); 95% CIs and paired deltas from a 1000-draw spatial
  block bootstrap (256 px blocks, same draws for every checkpoint).
- **clDice** (Shit et al., CVPR 2021) = harmonic mean of centerline precision (skeleton of the prediction inside the label) and centerline recall (skeleton of the label covered by the prediction).
  It rewards getting the stroke spine right and does not penalise a thinner-than-label stroke, which is fairer to thin-stroke models than Dice on thick brush masks.

## Provenance and leakage (checked BEFORE inclusion)
`results/provenance_flags.json` and `results/ckpt_provenance_all.json` (sha256, stored training config). Evidence per checkpoint:

| Checkpoint | Author | Licence | Status | Evidence |
|---|---|---|---|---|
| argus-v1 | ruiconte / Louis De Puyfontaine | MIT | held-out | card: "No Argus training run ever saw this scroll" (0841) |
| argus-v2 | ruiconte / Louis De Puyfontaine | MIT | held-out | card: 0841 + 1447 "no model here was trained on" |
| argus-v3 | ruiconte / Louis De Puyfontaine | MIT | held-out | card: "Never used for training or selection: PHerc0841 and PHerc1447" |
| argus-v3-ik-clean | l1t-w1n | MIT | held-out | card: "Never read in training: PHerc0841, PHerc1447" |
| ink9-s42-75k | Vesuvius Challenge team | MIT | held-out | ink_9um corpus: 0139,0814,1667,Paris4 (29 segments) |
| ink9-s43-75k | Vesuvius Challenge team | MIT | held-out | ink_9um corpus: 0139,0814,1667,Paris4 |
| jeff-sub8-reader | jeff (jeffchen), re-hosted by pscamillo | MIT on MIT base | leaked | LEAKED: stored config samples 0841 segments 20260220213127 (w00) + 20260221022814 (ag405), and 1447 |
| reader-v2 | Domenico Russo | MIT | held-out | train list (inkbench public_training_sets): 0139,1667,Paris4,0814,0009B,0500P2,0343P,0172 |
| reader-v3 | Domenico Russo | MIT | held-out | same corpus as Reader v2; card: 0841 never seen |
| reader-v4 | Domenico Russo | MIT | held-out | config datasets 0139,1667,Paris4,0814,0009B,0343P,0500P2,0172 |
| rectina-m1 | Giovanni Pellerano (evilaliv3) | CC BY-NC 4.0 | held-out | card: 8 training scrolls; 0841 = control unit, never trained |
| rectina-m2 | Giovanni Pellerano (evilaliv3) | CC BY-NC 4.0 | held-out | card: same; 0841 control |
| rectina-m3 | Giovanni Pellerano (evilaliv3) | CC BY-NC 4.0 | held-out | card: 87 segments, 8 scrolls; 0841 control |
| rectina-m4 | Giovanni Pellerano (evilaliv3) | CC BY-NC 4.0 | held-out | card: 87 segments, 8 scrolls; 0841 control |
| scribblepu | Domenico Russo | MIT | held-out | Reader V3 retune, same corpus; no 0841 in config |
| tequila-prod-s42 | TequilaYuen | CC BY-NC 4.0 | held-out | card: trained on 1667,Paris4,0814,0139; 0841 "none of these models saw" |

Notes: the stored config of Argus / ScribblePU / Reader V4 / ik-clean is inherited from Reader V3, so for those the model card is the main evidence (authors' statements, not independently provable).
Not included: Hecate and v8-in / Studio (different code; Hecate's training data unpublished), `paranke/*814-841*` Studio models (trained on 0841), dense_native and d9v4C (not run for time).

## Held-out data: what was and was not run
- **PHerc0841 w00: run for all 16 checkpoints.**
- **PHerc0841 ag896 and ag405:** labels exact-transferred and surface volumes downloaded (`data/labels_exact_ag896.npz`, `..._ag405.npz`), but **not run** - not enough compute time in this session.
  They are overlapping views of the same papyrus patch as w00, so they would add robustness, not independent samples. ag405 is also in jeff's training data.
- **PHerc1447 (w058, w060, HF YoussefMoNader/ink-8um-pherc1447-surfaces @7e4d9187): downloaded (layers, labels, mask) but not run.** Blockers stated honestly: (1) its labels were
  refined with the v8-in model in the loop, so they are not purely human and favour v8-in-like outputs; (2) the 24-layer render is a TIFF stack read in reverse, needing a small
  converter; (3) time. jeff's checkpoint trained on 1447.

## Alignment check (exact vs plain labels)
`scripts/align_check.py` (Reader V3 map, labels shifted -10..+4 px): exact labels AUC at (0,0) = 0.9162, peak 0.9198 at shift [4, 2];
plain labels AUC at (0,0) = 0.9175, peak 0.9199 at [0, -6]. The AUC surface is flat (<= 0.004 across +-10 px), so AUC cannot confirm
alignment to better than a few pixels; the exact map is used because it is geometrically derived and validated on 206 published pairs by its authors. Visual overlay: `results/fig_alignment_overlay.png`
(green = exact, red = plain). Effect on scores: exact vs plain-resize ROC-AUC per checkpoint is in leaderboard.json (`roc_auc_plain_resize_labels`).

## Limitations
- The organisers' ink_9um seeds (s42/s43, 75k) and TequilaYuen's production model score far lower (0.75-0.78). They were trained mostly on renders from 2.4 um scans (ink_9um corpus: 0139, 0814, 1667, Paris 4), and TequilaYuen's own card reports 0.75-0.78 on 0841, which matches. So this most likely reflects the native-113 keV domain gap, not a harness error. It is still a single-pass, default-settings result.
- One segment (3.62 cm² ROI, ~1.4 cm² supervised) of one scroll. Rankings within ~0.01 AUC are not meaningful; use the paired CIs.
- Labels are thick hand-painted brush masks. AUC/Dice favour thick outputs; clDice partly corrects this. Reader V4 / ScribblePU are built for letter separation, which none of these metrics measures directly.
- Single forward pass, no test-time augmentation, default villa settings; authors' own numbers (with TTA / other tiles) differ.
- Timing: another agent's `monitor.py` used ~1.6 cores the whole time, and evaluation scripts briefly ran at nice 19 during inference. A clean 2-thread profile was not re-run;
  earlier today's loaded-box 2-thread pilot measured 98-127 CPU-s/cm² and 1.6-2.0 GB peak RSS. A 2-thread laptop run needs about 3-5 min per checkpoint for this ROI.
- Leakage status rests on stored configs and authors' cards; author peeking at 0841 for model selection cannot be ruled out except where the card says so (Argus V3).

## Reproduce
`./reproduce.sh --check` (prerequisites), `./reproduce.sh --smoke` (about 80 s end-to-end test: reader-v3 on one 512x512 px window, writes only to results_smoke/), `THREADS=6 ./reproduce.sh` (full run, about 35-45 min at 6 threads on an 8-core CPU; use THREADS=2 on a laptop). See the header of reproduce.sh for requirements. Smoke-test log: logs/smoke_run.log.

## Figures
- `results/fig_panel_w00.png` - labels vs top held-out checkpoints, Reader V3/V4, ScribblePU and the leaked model on the most-inked 512 px window (picked from labels only). Rendered by scripts/make_figures_polished.py (matplotlib, 300 dpi); the earlier PIL version is in results/old_figs/.
- `results/fig_pareto_auc_vs_cpu.png` - ROC-AUC vs CPU-s/cm² (marker size = peak RAM; red = leaked).
- `results/fig_alignment_overlay.png` - exact vs plain label contours on the Reader V3 map.

## Credits
Checkpoints: Domenico Russo (Reader v2, V3, V4, ScribblePU); ruiconte / Louis De Puyfontaine (Argus V1-V3); l1t-w1n (argus-v3-ik-clean); Giovanni Pellerano / evilaliv3 (Rectina m1-m4);
the Vesuvius Challenge team (ink_9um network and seeds, scans, surface volumes, PHerc0841 human labels); TequilaYuen (cross-scroll production model); jeff / jeffchen and pscamillo (sub-8 re-host).
Methods: Chris Thomas and Sebastien Chicoineau (canvas map), inksweep/inkbench (canvasmap implementation, checkpoint pins, leakage lists), Shit et al. 2021 (clDice). Data: Vesuvius Challenge open data, CC BY-NC 4.0.
Benchmark harness and CPU runs: Jamie Manning, with AI assistance.
