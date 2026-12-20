---
description: Batch: make clips from samplevideo1.mp4 … samplevideo100.mp4 in originalvideo/, one video at a time
argument-hint: [range, e.g. 5-20] [--redo]
---

Batch-create clips: $ARGUMENTS

This runs the single-video pipeline from `/create-video` (`.claude/commands/create-video.md`) on many originals,
**strictly one video after another**. Within each video, the 4 agents run in the CLAUDE.md order, one at a time.
Never run two videos (or two agents) in parallel: the agents share `work/` and `docs/streamer-voice-profile.md`.

## 1. Find the batch
- Folder: `C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\originalvideo\` (`originalvideo/`).
- **Exact name match, never by eye or by prefix.** A file is an input only if its *whole* name matches
  `^samplevideo([1-9][0-9]?|100)\.mp4$`, which means N = 1 … 100 written without leading zeros, lowercase `samplevideo`, lowercase `.mp4`,
  nothing before or after. N is the captured number, so `samplevideo1.mp4` is N=1 and `samplevideo10.mp4` is N=10,
  and neither one ever matches the other. Everything else is **ignored and listed with its name**, e.g.:
  `samplevideo.mp4` (no number: use `/create-video samplevideo.mp4`), `samplevideo.mp4100`, `samplevideo0.mp4`,
  `samplevideo07.mp4` (leading zero: rename to `samplevideo7.mp4`), `samplevideo101.mp4` (over the limit of **100**),
  `samplevideo2.MP4` / `Samplevideo3.mp4` (wrong case), `samplevideo5.mp4.mp4`, `samplevideo 4.mp4`, `.mov` files, and all `*_clip.*` files.
  For an ignored file that looks like a typo, tell the user the name to rename it to.
- Build the list with this exact script (don't hand-pick files):
  ```bash
  cd "<project>/originalvideo"
  for f in *; do
    if [[ "$f" =~ ^samplevideo([1-9][0-9]?|100)\.mp4$ ]]; then echo "IN ${BASH_REMATCH[1]} $f"
    elif [[ ! "$f" =~ ^samplevideo([1-9][0-9]?|100)?_clip\.(mp4|mlt)$ ]]; then echo "IGNORED - $f"; fi
  done | sort -k2,2n
  ```
- Gaps are fine (e.g. 1, 2, 5): process what exists.
- Order: **numeric** (1, 2, 3 … 9, 10, 11 … 100), not alphabetical (never 1, 10, 100, 2).
- **Names come from N only:** input `samplevideo<N>.mp4` → `<name>` = `samplevideo<N>_clip` → outputs
  `samplevideo<N>_clip.mp4` + `samplevideo<N>_clip.mlt` (e.g. `samplevideo100.mp4` → `samplevideo100_clip.mp4`).
  Before each video, print `N=<N>: <input> → <name>.mp4 + <name>.mlt` and check that the input file name is exactly
  `samplevideo<N>.mp4` for that same N.
- Optional range argument `A-B` (or a single `N`): only process numbers in that range.
- Output names line up with the input number: `samplevideo<N>.mp4` → `samplevideo<N>_clip.mp4` + `samplevideo<N>_clip.mlt`,
  saved next to the original in `originalvideo/`.
- **Resume / skip:** by default, skip a video whose `samplevideo<N>_clip.mp4` **and** `samplevideo<N>_clip.mlt` both already
  exist (so an interrupted batch can be started again and continues where it stopped). With `--redo`, re-make them all
  (delete the old pair first, exactly as `/create-video` does). A half-finished pair (only one of the two files) is always re-made.
- Before starting, print the list: which numbers will be made, which are skipped (already done), and which are ignored.
  If nothing is left to make, stop.

## 2. Once, before the first video
- Empty the project's `work/` folder (only `<project>/work/`, nothing else).
- Create `work/_batch/progress.md` with a table: `N | input | status | length | subs | sounds | notes`.

## 3. For each video, in numeric order
1. `<name>` = `samplevideo<N>_clip`. If `--redo` (or a half-finished pair), delete only `originalvideo/<name>.mp4` / `.mlt`.
   Delete `work/<name>/` if it exists. (Keep other clips' `work/` folders.)
2. Run the pipeline exactly as `/create-video` step 3, one agent at a time, checking each step's "Produces" files:
   `clip-creator` → `clip-subtitler` → `clip-memer` → `clip-renderer` (output folder = `originalvideo/`).
3. Check the result: both `<name>.mp4` and `<name>.mlt` exist in `originalvideo/` with **exactly** that name (same N as the input),
   the .mp4 is 1080x1920 (quick `ffprobe`), and its length matches `samplevideo<N>.mp4` (same video, not a neighbour's).
   Also check that the .mlt's source `resource` path ends in `/samplevideo<N>.mp4`.
4. Update the row in `work/_batch/progress.md` (`done`, or `FAILED at step X: reason`) and print one short progress
   line, e.g. `[7/42] samplevideo7_clip.mp4 done (14.1 s, 9 subs, intro + 3 sounds)`.
- **If a step fails:** stop *that* video (don't run its later steps, as CLAUDE.md says), mark it `FAILED` with the step and
  reason, leave its `work/<name>/` for inspection, and **continue with the next video**. Only stop the whole batch if the
  failure would hit every video (e.g. melt/ffmpeg/whisper missing, disk full, templates missing): then report it and stop.

## 4. At the end
Report a summary table: made / skipped / failed, with the Windows path of each new clip, its length, subtitle count and
meme sounds, and any lines or sounds the agents weren't sure of. List failures with the step and reason so they can be
re-run with `/create-video samplevideo<N>.mp4` or `/create-videos <N>`.
