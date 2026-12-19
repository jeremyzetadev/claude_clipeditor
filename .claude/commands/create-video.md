---
description: Make a 9:16 clip from one original video; the result .mp4 + .mlt are saved next to the original
argument-hint: <path to original video> [start] [end]
---

Create a clip from this video: $ARGUMENTS

## 1. Parse the arguments
- The first argument is the original video path. It may be a Windows path (`C:\...`, with spaces and maybe in quotes)
  or a WSL path (`/mnt/c/...`). Work out both forms:
  - WSL form for the shell (`wslpath -u`), Windows form `C:/...` for melt/ffmpeg and inside the .mlt (`wslpath -m`).
- Optional start and end (seconds or `HH:MM:SS.mmm`). If missing: clip-creator uses the whole video if it's ≤ 60 s,
  otherwise it proposes the best 15–60 s window (starting on the hook) and asks you first.
- If no path was given, or the file doesn't exist, stop and ask for the path.

## 2. Set up the names
- `<name>` = the video's file name without extension + `_clip` (e.g. `stream1.mp4` → `stream1_clip`).
- **Output folder = the folder of the original video** (not `output/`).
- If `<name>.mp4` or `<name>.mlt` already exists there, use `<name>_v2`, `_v3`, ... Never overwrite.
- Working files go in the project's `work/<name>/` as usual.

## 3. Run the pipeline, strictly in the order from CLAUDE.md, one agent at a time
1. `clip-creator`: original path, start, end, `<name>`
2. `clip-subtitler`: `work/<name>/<name>.mlt`
3. `clip-memer`: `work/<name>/<name>.mlt` + `work/<name>/<name>.srt`
4. `clip-renderer`: `work/<name>/<name>.mlt`, **output folder = the original video's folder**
Check each step's output before starting the next. On any failure, stop and report which step failed.

## 4. Result
Exactly two new files in the original video's folder:
- `<name>.mp4`: the result clip
- `<name>.mlt`: the .mlt of that clip

Report both Windows paths, the clip length, the subtitle count and the meme sounds used. Mention any lines or sounds the agents weren't sure of.
