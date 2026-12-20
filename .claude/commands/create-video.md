---
description: Make a 9:16 clip from one original video; the result .mp4 + .mlt are saved next to the original
argument-hint: [video file in originalvideo/ or full path]
---

Create a clip from this video: $ARGUMENTS

## 1. Parse the arguments
- **Default input folder:** `C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\originalvideo\` (`originalvideo/` in the project).
  - No argument: use the original video in `originalvideo/`. Ignore `*_clip*.mp4` files (earlier results). If there is
    exactly one original without a matching `_clip`, use it. If there are several, list them and ask which one.
  - Just a file name (e.g. `samplevideo.mp4`): look for it in `originalvideo/`.
  - A full path: use it as given.
- The path may be a Windows path (`C:\...`, with spaces and maybe in quotes)
  or a WSL path (`/mnt/c/...`). Work out both forms:
  - WSL form for the shell (`wslpath -u`), Windows form `C:/...` for melt/ffmpeg and inside the .mlt (`wslpath -m`).
- No start/end: the whole original is used. The result clip has **the same length** as the original (its true length).
- If the file doesn't exist, or `originalvideo/` has no original, stop and ask.

## 2. Set up the names
- `<name>` = the video's file name without extension + `_clip` (e.g. `stream1.mp4` → `stream1_clip`).
- **Output folder = the folder of the original video** (not `output/`).
- **Re-run = replace.** If `<name>.mp4` and/or `<name>.mlt` already exist in the output folder (from an earlier run of this
  same original), **delete them** before starting the pipeline, and say which files you deleted. The new run writes fresh
  ones with the same names (no `_v2`). Delete only those two exact files: never the original video or anything else.
  (Old versions stay in git history.)
- **Clean the work folder at the start of every run:** delete everything inside the project's `work/` folder (all
  subfolders from any earlier clip) before step 1, so no leftover srt, sfx, wav or frames interfere with this edit.
  Only touch `<project>/work/`: never `originalvideo/`, `reference/`, `templates/` or anything else.
- Working files go in the project's `work/<name>/` as usual.

## 3. Run the pipeline, strictly in the order from CLAUDE.md, one agent at a time
1. `clip-creator`: original path, `<name>`
2. `clip-subtitler`: `work/<name>/<name>.mlt`
3. `clip-memer`: `work/<name>/<name>.mlt` + `work/<name>/<name>.srt`
4. `clip-renderer`: `work/<name>/<name>.mlt`, **output folder = the original video's folder**
Check each step's output before starting the next. On any failure, stop and report which step failed.

## 4. Result
Exactly two new files in the original video's folder:
- `<name>.mp4`: the result clip
- `<name>.mlt`: the .mlt of that clip

Report both Windows paths, the clip length, the subtitle count and the meme sounds used. Mention any lines or sounds the agents weren't sure of.
