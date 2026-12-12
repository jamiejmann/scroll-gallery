# Vesuvius on a Normal Computer: CPU Compatibility Guide

Curious about the Vesuvius Challenge, but all you have is a regular laptop or desktop without an NVIDIA graphics card? You're not alone. This guide collects what happened when I tried a few Vesuvius tools on a CPU-only machine: whether they ran, how much memory they used, how long they took, and the small snags that slowed me down.

> **A note on honesty.** I'm a history lover learning about AI, not a programmer. These tests were run with AI assistance on one **8-core, 16 GB, CPU-only Linux machine** with no graphics card. That machine is shared with other work, so timings can vary from run to run and may be slower than on a quiet computer. My own Windows reader app was also tested on a Windows laptop (an AMD Ryzen 5 7520U, no graphics card).
>
> The tests of community tools are **independent checks by me**. They are not official endorsements by the tool authors or by the Vesuvius Challenge. They check whether a tool runs on a CPU and gives sensible output; they are not accuracy tests. Tools change over time, so please check each project's own page for the latest instructions.

## At a glance

Tested between 10 and 12 December 2026.

| Tool | Author | What it does | Runs on CPU? | Peak RAM | Real CPU speed | Key gotchas & link |
|---|---|---|---|---|---|---|
| **Vesuvius Reader 1.3.0** (Windows app) | Jamie Manning (jamiejmann) | One-click Windows app that turns a published scroll segment into an ink image with Reader V3 or three other published ink models. | **Yes**: Windows, no graphics card, no Python install | Not recorded for the Windows app. The command-line reader it is built on peaked at 1.8 GB (2.0 GB for a whole segment) on the Linux box. | On the Ryzen 5 7520U laptop, a 2048 × 4096 px area took about 11 minutes; smaller boxes finish in a minute or two. | Windows may say "Windows protected your PC" (the app isn't code-signed yet): click "More info", then "Run anyway". [Release 1.3.0](https://github.com/jamiejmann/vesuvius-cpu-reader/releases/tag/v1.3.0) |
| **vesuvius-volume-align 0.1.1** | hagh04 | Lines up two different scans of the same scroll, so work traced on one scan can be carried over to the other. | **Yes**: Linux tested | 1.1–1.7 GB in my runs (1,128–1,710 MB) | Full alignment of PHerc0846A: 12.1 min (version 0.1.0). Checking an existing alignment for PHerc0841: 5.7 min (0.1.0) and 6.2 min (0.1.1). | Runs can be quiet for several minutes, which is normal. Version 0.1.1 can read local folders, including fully offline. [GitHub](https://github.com/hagh04/vesuvius-volume-align) |
| **v8-in** (ink-8um-v8in) | Youssef Nader (YoussefMoNader) | Ink-detection model for flattened surface renders of ~8 µm scans (24 rendered layers per tile). | **Yes, for small patches**: Linux tested, no code changes | About 2.0 GB (batch 1), 3.4 GB (batch 2), 6.2 GB (batch 4). The default batch of 16 ran out of memory. | About 4–9 s per 64 × 64 px tile. A real 192 × 192 px crop (49 tiles, batch 2) took 202 s. | Use `--batch-size 1` or `2`. A whole winding would take days on this CPU. Needs a flattened surface render. [Hugging Face](https://huggingface.co/YoussefMoNader/ink-8um-v8in) |
| **stos 9 µm checkpoint** (Lift9) | LINC Innovations | 3D ink detection straight from the 9 µm CT scan, one 256³ cube at a time. | **Yes**: Linux tested, no code changes | 1.6–2.5 GB | About 40–55 s per 256³ cube (a 2.4 mm cube) on 8 cores. | Setup is the hard part: Python 3.14, a pinned villa checkout, and building `vc_reader`, which needed extra Linux libraries and `CMAKE_BUILD_PARALLEL_LEVEL=2`. [GitHub](https://github.com/andreBurnt/stos-9um-3d-ink) |

## The tools, one by one

### Vesuvius Reader 1.3.0: the one-click Windows app

By me, Jamie Manning (jamiejmann) · [github.com/jamiejmann/vesuvius-cpu-reader](https://github.com/jamiejmann/vesuvius-cpu-reader) · [release 1.3.0](https://github.com/jamiejmann/vesuvius-cpu-reader/releases/tag/v1.3.0) (10 December 2026)

This is my own free app for Windows. Unzip it, double-click `Vesuvius Reader.bat`, pick a segment from the list, and press "Read the ink". There's no graphics card, no Python install and no command line needed. It uses **Reader V3** by Domenico Russo by default, and a menu lets you try Argus V3, ScribblePU or Reader V4 instead. Version 1.3.0 adds an optional "Quicker back reading" tick box to the back-of-the-sheet check (an idea from Manaf).

- **Runs on CPU?** Yes, on Windows, with no graphics card.
- **Memory:** Not recorded for the Windows app itself. The command-line reader peaked at 1.8 GB on the Linux box, and 2.0 GB for a whole segment.
- **Speed:** Windows laptop (Ryzen 5 7520U): about 11 minutes (681 s) for a 2048 × 4096 px area. Linux box: 161 s for the same size of area.

**Tips and gotchas**

- If Windows says "Windows protected your PC", click "More info" and then "Run anyway". The app is new and not code-signed yet; the source is public on GitHub.
- Unzip to a short folder such as `C:\VesuviusReader`. It has many small files, so unzipping can take a few minutes.
- The first run downloads the Reader V3 model (about 140 MB).
- Smaller boxes finish in a minute or two. Close other heavy programs for the best speed.
- Your images are saved in `Documents\Vesuvius Reader`. If something goes wrong, `last-run-log.txt` in that folder has the details.
- The optional back-of-the-sheet check reads the sheet again from the other side. On a larger 1024 × 1536 px test area (Linux CPU, not Windows), a normal read took about 71 s, the usual back check about 146 s, and the back check with quicker back reading about 99 s. It's a hint, not proof.

Sources: the app's README, the [1.3.0 release notes](https://github.com/jamiejmann/vesuvius-cpu-reader/releases/tag/v1.3.0), and the project README.

### vesuvius-volume-align 0.1.1: lining up two scans of one scroll

By hagh04 · [github.com/hagh04/vesuvius-volume-align](https://github.com/hagh04/vesuvius-volume-align) · MIT license · tested commit `bf97380`

Many scrolls have been scanned more than once. This tool finds how two scans of the same scroll line up, using only the image data, and can move existing traced surfaces from one scan to the other. It says it runs on a laptop CPU, and in my tests it did.

- **Runs on CPU?** Yes. Installed first time on the Linux box.
- **Peak RAM:** 1.1–1.7 GB across my runs.
- **Speed:** About 12 minutes for a full alignment, about 6 minutes to check an existing one.

**What I measured**

- **Version 0.1.0 (10 December):** the README's full alignment example on PHerc0846A took 12.1 min with a peak of 1,710 MB, and reproduced the author's published numbers (fit RMS 3.8 µm, leave-one-out RMS 6.4 µm). The README's check-only example on PHerc0841 passed in 5.7 min with a peak of 1,263 MB.
- **Version 0.1.1 (12 December):** the same PHerc0841 check, streamed from the open-data bucket, passed again in 6.2 min with a peak of 1,267 MB.
- **Local folders, fully offline (0.1.1):** with network access blocked, a full alignment from local copies of downsampled PHerc0841 pyramid levels (about 1.3 GB each) finished in 31.5 min with a peak of 1,538 MB. A check from local folders took 2.7 min (peak 1,128 MB), and 8 local-path tests passed in 3.4 min. All of these runs made 0 network attempts. Because those local copies were downsampled, the 31.5 min isn't comparable with the full-resolution times above.

**Tips and gotchas**

- **Local folders now work.** In 0.1.0, giving a local folder failed even though the README said paths were supported. Version 0.1.1 fixes this, and the offline runs above confirm it.
- **Memory:** version 0.1.0 said "well under 1 GB of RAM". I measured about 1.3–1.7 GB, and 0.1.1 now gives that measured figure. It's still comfortable for a normal laptop.
- **Be patient:** the first few minutes can pass with no new lines on screen. That's normal.
- **Friendlier errors:** in 0.1.0 a mistyped scroll or volume ID printed a raw Python error. In 0.1.1 it prints a one-line message listing the valid IDs. A folder that isn't a zarr volume now gets a clear message too.

The 0.1.1 changelog thanks jamiejmann for testing 0.1.0 on a CPU-only Linux machine and reporting both bugs. Thank you to hagh04 for the quick fix.

### v8-in: an ink model for flattened ~8 µm surfaces

By Youssef Nader (YoussefMoNader) · [huggingface.co/YoussefMoNader/ink-8um-v8in](https://huggingface.co/YoussefMoNader/ink-8um-v8in) · MIT license · tested 12 December 2026

v8-in looks for ink in **flattened surface renders**: it reads 24 rendered layers of a 64 × 64 px tile at a time. It needs a surface that has already been segmented and flattened. It is an ~8 µm model, not a 9 µm one, and not a full-3D model.

- **Runs on CPU?** Yes, with no code changes. It switches to the CPU by itself when there's no graphics card.
- **Peak RAM:** About 2.0 GB at batch 1, 3.4 GB at batch 2, 6.2 GB at batch 4.
- **Speed:** About 8.8 s per tile at batch 1, 6.1 s at batch 2, 5.0 s at batch 4. Real crop: 202 s for 49 tiles.

**Tips and gotchas**

- **Lower the batch size.** The default `--batch-size` is 16, which ran out of memory on this 16 GB machine. Batch 1 or 2 kept memory to about 2–3.5 GB:

  ```bash
  python ink-8um-v8in/predict.py --layers /path/to/segment/layers --output prediction.png --batch-size 2
  ```

- The README's Python example calls `.cuda()`. On a CPU-only machine, just leave that out.
- You may need `pip install imagecodecs` to read the compressed layer images.
- **Speed is the limit.** At roughly 4 s per tile, a whole winding (about 69,800 tiles with the documented settings) would take on the order of 80 hours on this CPU, against the 15–20 minutes the model card gives for one recent GPU. Small patches are realistic on a CPU; whole surfaces are not.
- The box was busy with other work during this test (load average about 9–10 on 8 cores), so these times are probably on the slow side.

### stos 9 µm checkpoint (Lift9): 3D ink detection from the scan

By LINC Innovations · [github.com/andreBurnt/stos-9um-3d-ink](https://github.com/andreBurnt/stos-9um-3d-ink) · MIT license · tested commit `e1dadc2` (11 December 2026)

This is a fine-tune of the Vesuvius Challenge team's `stos` 3D ink model for ~9 µm scans. It reads the CT scan directly, one 256 × 256 × 256 voxel cube at a time, with no flattened surface needed.

- **Runs on CPU?** Yes. With no `--device` given, it picks the CPU by itself when there's no graphics card.
- **Peak RAM:** 1.6–2.5 GB.
- **Speed:** About 40–55 s per 256³ cube on 8 cores.

**What I measured**

- The project's own test suite on the CPU: **325 passed, 5 skipped** in 97.6 s. The skips were expected (they need extra data or checkouts).
- Five runs on a 256³ cube of PHerc0841 (9.366 µm), using the author's command unchanged, took 37.5–54.2 s with peak memory of 1.61–2.49 GB. The outputs looked sensible, and repeated runs gave identical results.

**Tips and gotchas**

- **Python 3.14 is required** (the package asks for `>=3.14,<3.15`), and villa must be checked out at the pinned commit `7b71d139`.
- **Extra Linux libraries:** the README's local install lists a C++20 compiler, libcurl, zlib, SQLite and nlohmann-json for building `vc_reader`. On this clean machine the build also needed `cmake`, `g++`, `libboost-dev`, `libconcurrentqueue-dev`, `libblosc-dev`, `libblosc2-dev`, `liblz4-dev`, `libzstd-dev`, `libtiff-dev`, `libpng-dev`, `libjpeg-dev` and `pkg-config`.
- **Build ran out of memory:** the first `vc_reader` build was stopped because several compiler processes ran at once and used too much memory. Limiting the build to 2 jobs worked, in 6 min 25 s:

  ```bash
  CMAKE_BUILD_PARALLEL_LEVEL=2 pip install --config-settings=cmake.define.VC_READER_ENABLE_CUDA=OFF ./villa/vc_reader
  ```

- **Partial local downloads:** if you run from a local folder that holds only part of a zarr scan, missing pieces are quietly treated as empty, with no warning, and the result can change. Include a margin of at least one 128-voxel chunk on every side of the area you want.
- **Whole scrolls:** a full scroll would be many thousands of these cubes, so on a CPU this is practical for small regions, not whole scrolls.
- For context, the author's README notes that on PHerc1447 all 3D stos models are near chance. My test only checked that it runs and gives sensible output.

## Want your tool CPU-tested?

If you've built a Vesuvius tool and wonder how it behaves without a graphics card, you're welcome to reach out. I'm **jamiejmann** on the [Vesuvius Challenge Discord](https://discord.gg/V4fJhvtaQn), or you can open an issue on [GitHub](https://github.com/jamiejmann/vesuvius-cpu-reader). I'll test what I can, when I can, and share plainly what I find, including anything that doesn't work.

## Thank you

None of this would be possible without the people who share their work: the **Vesuvius Challenge** team and volunteers, who scan and openly publish the scrolls and the villa code; **Domenico Russo**, who made Reader V3; **hagh04**, **Youssef Nader** and **LINC Innovations**, who built the community tools tested here; and **Manaf** and **Ahggggg**, who have helped people without a graphics card. Thank you.

---

Made by Jamie Manning, a history lover learning about AI. Scroll scans: [Vesuvius Challenge](https://scrollprize.org), [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/): free for non-commercial use with credit. Please cite *Vesuvius Challenge – CT Scans of Herculaneum Papyri*. This is a personal project, not an official Vesuvius Challenge site.
