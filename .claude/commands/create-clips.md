---
description: Make 9:16 clips from samplevideo1.mp4, samplevideo2.mp4 … in originalvideo/, one video at a time (the only clip command)
argument-hint: [N or range A-B] [--redo]
---

Create clips: $ARGUMENTS

This is the **only** clip command. It finds the originals in `originalvideo/` by name, starting from `samplevideo1.mp4`,
and runs each one through the 4-agent pipeline from CLAUDE.md, **strictly one video after another**. Within each video,
the 4 agents run in the CLAUDE.md order, one at a time. Never run two videos (or two agents) in parallel: the agents
share `work/` and `docs/streamer-voice-profile.md`.

Examples: `/create-clips` (every samplevideo not done yet), `/create-clips 7` (only samplevideo7.mp4),
`/create-clips 5-20`, `/create-clips 3 --redo` (re-make samplevideo3's clip).

## 1. Find the videos
- Folder: `C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\originalvideo\` (`originalvideo/`).
- **Exact name match, never by eye or by prefix.** A file is an input only if its *whole* name matches
  `^samplevideo([1-9][0-9]?|100)\.mp4$`, which means N = 1 … 100 written without leading zeros, lowercase `samplevideo`, lowercase `.mp4`,
  nothing before or after. N is the captured number, so `samplevideo1.mp4` is N=1 and `samplevideo10.mp4` is N=10,
  and neither one ever matches the other. Everything else is **ignored and listed with its name**, e.g.:
  `samplevideo.mp4` (no number: rename to `samplevideo<N>.mp4`), `samplevideo.mp4100`, `samplevideo0.mp4`,
  `samplevideo07.mp4` (leading zero: rename to `samplevideo7.mp4`), `samplevideo101.mp4` (over the limit of **100**),
  `samplevideo2.MP4` / `Samplevideo3.mp4` (wrong case), `samplevideo5.mp4.mp4`, `samplevideo 4.mp4`, `.mov` files,
  any other name, and loose `*_clip.*` files. The output subfolders `samplevideo<N>/` are not inputs and are skipped silently.
  For an ignored file that looks like an original or a typo, tell the user the name to rename it to.
- Build the list with this exact script (don't hand-pick files):
  ```bash
  cd "<project>/originalvideo"
  for f in *; do
    if [[ "$f" =~ ^samplevideo([1-9][0-9]?|100)\.mp4$ ]]; then echo "IN ${BASH_REMATCH[1]} $f"
    elif [[ -d "$f" && "$f" =~ ^samplevideo([1-9][0-9]?|100)$ ]]; then :   # output subfolder
    else echo "IGNORED - $f"; fi
  done | sort -k2,2n
  ```
- Gaps are fine (e.g. 1, 2, 5): process what exists.
- Order: **numeric**, starting from 1 (1, 2, 3 … 9, 10, 11 … 100), not alphabetical (never 1, 10, 100, 2).
- Optional argument: a single `N` or a range `A-B`: only process numbers in that range.
- **Names come from N only:** input `samplevideo<N>.mp4` → `<name>` = `samplevideo<N>_clip` → outputs
  `samplevideo<N>_clip.mp4` + `samplevideo<N>_clip.mlt`, saved in **the clip's own subfolder `originalvideo/samplevideo<N>/`**
  (e.g. `samplevideo100.mp4` → `originalvideo/samplevideo100/samplevideo100_clip.mp4`). The original stays in `originalvideo/`
  itself. Create the subfolder if it doesn't exist; it holds only that clip's 2 output files.
  Before each video, print `N=<N>: <input> → <name>.mp4 + <name>.mlt` and check that the input file name is exactly
  `samplevideo<N>.mp4` for that same N.
- **Resume / skip:** by default, skip a video whose `samplevideo<N>/samplevideo<N>_clip.mp4` **and** `samplevideo<N>/samplevideo<N>_clip.mlt` both already
  exist (so an interrupted run can be started again and continues where it stopped). With `--redo`, re-make them
  (delete the old pair first, see step 3). A half-finished pair (only one of the two files) is always re-made.
- No start/end: the whole original is used. Each clip has **the same length** as its original.
- Before starting, print the list: which numbers will be made, which are skipped (already done), and which files are ignored.
  If nothing is left to make, stop and say so (if `originalvideo/` has no `samplevideo<N>.mp4` at all, say how to name the originals).

## 2. Once, before the first video
- Empty the project's `work/` folder (only `<project>/work/`: never `originalvideo/`, `reference/`, `templates/` or anything else),
  so no leftover srt, sfx, wav or frames interfere.
- Create `work/_batch/progress.md` with a table: `N | input | status | length | subs | sounds | notes`.
- Paths: use the WSL form (`/mnt/c/...`) in the shell and the Windows form `C:/...` for melt/ffmpeg and inside the .mlt
  (`wslpath -u` / `wslpath -m`).

## 3. For each video, in numeric order
1. `<name>` = `samplevideo<N>_clip`. If `--redo` (or a half-finished pair), delete only `originalvideo/samplevideo<N>/<name>.mp4` / `.mlt`
   (never the original video or anything else) and say which files you deleted. Fresh ones get the same names (no `_v2`).
   Delete `work/<name>/` if it exists. (Keep other clips' `work/` folders.)
2. Run the pipeline in the CLAUDE.md order, one agent at a time, checking each step's "Produces" files before the next:
   1. `clip-creator`: original path (Windows form), `<name>`
   2. `clip-subtitler`: `work/<name>/<name>.mlt`
   3. `clip-memer`: `work/<name>/<name>.mlt` + `work/<name>/<name>.srt`
   4. `clip-renderer`: `work/<name>/<name>.mlt`, **output folder = `originalvideo/samplevideo<N>/`** (create it first)
3. Check the result: both `<name>.mp4` and `<name>.mlt` exist in `originalvideo/samplevideo<N>/` with **exactly** that name (same N as the input),
   the .mp4 is 1080x1920 (quick `ffprobe`), and its length matches `samplevideo<N>.mp4` (same video, not a neighbour's).
   Also check that the .mlt's source `resource` path ends in `/samplevideo<N>.mp4`.
4. Update the row in `work/_batch/progress.md` (`done`, or `FAILED at step X: reason`) and print one short progress
   line, e.g. `[7/42] samplevideo7_clip.mp4 done (14.1 s, 9 subs, intro + 3 sounds)`.
- **If a step fails:** stop *that* video (don't run its later steps, as CLAUDE.md says), mark it `FAILED` with the step and
  reason, leave its `work/<name>/` for inspection, and **continue with the next video**. Only stop the whole run if the
  failure would hit every video (e.g. melt/ffmpeg/whisper missing, disk full, templates missing): then report it and stop.

## 4. At the end
Report a summary table: made / skipped / failed, with the Windows path of each new clip, its length, subtitle count and
meme sounds, and any lines or sounds the agents weren't sure of. List failures with the step and reason so they can be
re-run with `/create-clips <N>` (add `--redo` if a full pair already exists).
