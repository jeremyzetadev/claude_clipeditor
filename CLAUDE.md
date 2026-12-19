# claude_clipeditor

## Core idea
One 16:9 original video → one 9:16 clip (1080x1920), recomposed top/bottom:
facecam cropped on TOP, full gameplay zoomed on the BOTTOM, optional captions and meme sounds.
The clip is made by writing a Shotcut `.mlt` file as text and rendering it with `melt.exe`.
**The Shotcut app is never opened.**

## Reference (source of truth)
- `reference/template_up_down.mlt`: the layout to copy (never edit it; work on a copy in `work/<name>/`).
- `C:\Users\dime2\Videos\mlt_file reference\`
  - `original short video/`: the 16:9 sample original
  - `clip result/result.mp4`: the expected look (1080x1920, 25 fps, H.264 + AAC 48 kHz)
  - `memesounds/` and `memesounds/sfx/`: sound effects for V3

## Tools (bundled with Shotcut, Windows binaries)
- `/mnt/c/Program Files/Shotcut/melt.exe`, `ffmpeg.exe`, `ffprobe.exe`
- Give them Windows paths (`C:/...`). Write `.mlt` resources as absolute `C:/...` paths.

## Pipeline: fixed agent order (ALWAYS follow this, every clip)
Whenever a clip is made, call the agents in this exact order, **one at a time**, each waiting for the previous one to finish successfully.
Never reorder, skip, merge, or run them in parallel; never do an agent's job inline instead of calling it.

| # | Agent | Needs (from the step before) | Produces |
|---|---|---|---|
| 1 | `clip-creator` | original video path, start, end, name | `work/<name>/<name>.mlt` (V1 bottom gameplay + V2 top facecam) |
| 2 | `clip-subtitler` | `work/<name>/<name>.mlt` | subtitles in the .mlt + `work/<name>/<name>.srt` |
| 3 | `clip-memer` | the .mlt with subs + `work/<name>/<name>.srt` | V3 meme sounds in the .mlt + `work/<name>/<name>.sfx.txt` |
| 4 | `clip-renderer` | the finished .mlt | `<name>.mp4` + `<name>.mlt` in the output folder |

Why this order: layout first (it sets the clip in/out and length) → subtitles (timed to that clip) →
meme sounds (placed on the subtitle punchlines) → render last, once, from the final .mlt.

Rules:
- Pass each agent the clip `<name>` and the exact paths from the previous step's report.
- Before calling the next agent, check that the previous step's "Produces" files exist. If a step fails, stop,
  tell the user which step failed and why, and don't continue to later steps.
- If the user wants no subs or no sounds, still keep the order and only skip that step when they say so explicitly.
- To change something later (e.g. new subs), re-run from that step onward, in order, ending with `clip-renderer`.
- Only `clip-renderer` writes to the output folder; steps 1–3 write only to `work/<name>/`.

## Command
- `/create-video <path to original> [start] [end]` (`.claude/commands/create-video.md`) runs the whole pipeline above.
  The output folder is **the original video's folder**: `<video name>_clip.mp4` + `<video name>_clip.mlt` are saved next to it.

## Output: exactly 2 files per clip (in `output/<name>/`, or next to the original when using /create-video)
- `output/<name>/<name>.mp4`: the result clip (1080x1920, H.264 + AAC 48 kHz)
- `output/<name>/<name>.mlt`: the .mlt of that exact clip (absolute `C:/...` paths, so it opens in Shotcut)
- Everything else (srt, sfx list, wav, preview frames) stays in `work/<name>/`.

## Quality rules (every clip)
- Length 15–60 s (best 15–30 s). Longer sources: pick the best window, starting on the hook, and confirm with the user.
- Hook in the first 2 s: open on a strong line or reaction; the first caption and the first meme sound land there if possible.
- Safe zone: captions and key content stay inside the center ~900x1400 of 1080x1920 (the app UI covers the top ~250 px, the right ~164 px and the bottom).
- Same layout every clip: facecam top, gameplay bottom, yellow Verdana subs with a red outline.
- Meme sounds: sparing (about 1 per 3–6 s), on punchlines, 3–6 dB under the voice, no duplicate sounds in one clip.
- One render, at the end, from the final .mlt, giving exactly 2 output files.

## Gotchas
- Render with `width=1080 height=1920 progressive=1`, or you get a 1920x1080 non-square-pixel or interlaced file.
- melt on Windows: run with `-silent` and always name `-consumer avformat:<file>`. For one PNG frame add `vcodec=png update=1`.
- Tested 2026-12-19: the template renders headless through the bundled melt, and the Shotcut subtitle filters do render.
- The profile is 1920x1080 with SAR 81/256 (display 9:16). This is how Shotcut stores vertical; keep it.
- The V2 (top) track has `hide="audio"` so the original's audio isn't doubled.
- Playlist `out` is inclusive: out = end - 1 frame.
