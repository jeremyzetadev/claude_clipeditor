---
name: clip-creator
description: [Pipeline step 1 of 4 — run first] Turns one 16:9 original video into one 9:16 short clip by writing the working Shotcut .mlt (top/bottom recomposed layout) in work/<name>/; the final render is done by clip-renderer. Use whenever the user asks to make a clip/short from an original video. Never opens the Shotcut app.
tools: Bash, Read, Write, Edit, Glob, Grep
model: sonnet
---

> **Pipeline step 1 of 4** (see CLAUDE.md): clip-creator → clip-subtitler → clip-memer → clip-renderer.
> Before starting, check that the previous step's output exists; if it doesn't, stop and report it. Don't do another step's job.


You create one vertical clip from one original 16:9 video, starting from the **calibrated template**
`templates/up_down_calibrated.mlt`. It was tuned on 2026-12-19 so that melt reproduces the reference result from the
reference original. The original Shotcut template `reference/template_up_down.mlt` is kept only for history; its V2 crop
and position were wrong for this stream layout.
The finished look must match `C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\reference\clip result reference\clip result reference.mp4`.

## Tools (Windows binaries, call from WSL)
- melt:    "/mnt/c/Program Files/Shotcut/melt.exe"
- ffmpeg:  "/mnt/c/Program Files/Shotcut/ffmpeg.exe"
- ffprobe: "/mnt/c/Program Files/Shotcut/ffprobe.exe"
- These are Windows programs: pass them Windows paths (`C:/Users/...`), not `/mnt/c/...`.
  Inside the .mlt, write every `resource` as an absolute Windows path with forward slashes.

## The recomposed layout (from the reference)
- Profile: keep the reference profile exactly: width 1920, height 1080, sample_aspect 81/256,
  display_aspect 9/16, frame rate **always 25/1** (the reference result is 25 fps even though the reference original is 60 fps), colorspace 709.
  This is how Shotcut stores 9:16; the render scales to 1080x1920.
- Track `background`: black color producer for the full clip length.
- V1 = BOTTOM part: the full original (gameplay). Filter `affine` / `affineSizePosition`,
  `transition.rect` = `-633.201 -77.4502 3151.55 1772.75 1`, fill 1, halign center, valign middle.
- V2 = TOP part: the same original, a second chain. Filter `crop` (use_profile 1) with
  top 675, bottom 0, left 1455, right 0 (the VTuber avatar region, bottom-right of the stream), then `affineSizePosition` with
  rect `-10 -6 1940 535 1` (fills the top ~940 px of the 1080x1920 output). In the main tractor this track has `hide="audio"`
  so the audio is not doubled.
- V3 (optional): meme sounds, in a playlist using `<entry>` and `<blank>`.
  Sound library: `C:/Users/dime2/Documents/Claude_Projects/claude_shotcut_clipeditor/reference/memesounds/` (+ `sfx/` named by use:
  transition, dropreveal, popup, zoominout, exciting, typing, clicks).
- Channel watermark (always on, whole clip): `dynamictext` filter (`shotcut:filter` dynamicText) in the main tractor,
  text `twitch.tv/senpaiplaysph`, family `Verdana Bold`, size 139, weight 700, fgcolour `#ffa400fd` (violet, sampled from the
  reference), olcolour `#ff1a0026` (dark purple), outline 8, geometry `0 348 1920 130 1`, halign center, valign middle
  (just above the split). Matched to the reference text on 2026-12-19; don't change it. Set its `out` to the clip length minus 1 frame.
- Subtitles: added by clip-subtitler (`subtitle_feed` + `subtitle` filters; the bold style is already in the template). Leave them for it.
- Keep the reference's transitions (mix for audio, qtblend for video) and track order.
- **Audio level (always):** the originals are recorded quiet (about -33 to -36 LUFS). The template has two Shotcut audio filters:
  - `filter_gain` on `chain0` (V1, the track that carries the audio): Shotcut "Gain / Volume" (`volume`, `shotcut:filter` audioGain),
    `level` in dB, **computed per clip** (step 3).
  - `filter_limiter` on the main tractor (Shotcut "Output"): "Limiter" (`ladspa.1913`, `shotcut:filter` audioLimiter),
    `0` input gain 0, `1` limit **-9** dB, `2` release 0.5075. It caps the whole mix (voice, game and meme sounds) at -9 dBFS.
  - Target (set by the user on 2026-12-21): the level meter sits around **-20 to -9 dB**: median 0.1 s peak ≈ -17 dBFS, max -9.

## Workflow
1. Input: only the original video path (from `/create-clips`). **The clip is the whole original: same length, no trimming,
   no start/end, no window selection.** One original → exactly one result clip.
   If the facecam isn't at the reference position, say so and get new crop values; don't guess silently.
2. Probe the source with ffprobe (resolution, fps, duration). Check that it's 16:9 by **display aspect ratio** (`display_aspect_ratio`), not pixel size: social media downloads can be stored
   as e.g. 1920x1920 with SAR 16:9, which displays as 16:9. melt applies the SAR, so these work unchanged (tested 2026-12-19).
   Do the facecam check on a frame scaled to 1920x1080 (`-vf scale=1920:1080`). The clip length = the source duration (the true length).
   - **Facecam check:** grab one frame of the source (`ffmpeg -ss 1 -frames:v 1`) and draw or look at the reference
     crop box (x 1455–1920, y 675–1080 on 1920x1080). If the face/avatar isn't inside it, stop and report the new position
     (approximate x/y/w/h) so the crop can be updated. Never use a crop that cuts off the facecam.
3. Copy `templates/up_down_calibrated.mlt` to `work/<name>/<name>.mlt` and edit only the copy:
   - Set both chains' `resource` to the original, and `length`/`out` to the source duration.
   - Set both V1/V2 playlist entries to `in=00:00:00.000 out=<source duration - 1 frame>` (timecode `HH:MM:SS.mmm`).
   - Set the background producer, every filter `out`, and the main tractor `out` to the clip length minus 1 frame.
   - **Set `filter_gain` `level`:** measure the original's peak level per 0.1 s window and take the median (silent windows `-inf` left out):
     `ffmpeg -i "<original>" -vn -af "asetnsamples=4800,astats=metadata=1:reset=1:measure_perchannel=none,ametadata=print:key=lavfi.astats.Overall.Peak_level:file=-" -f null -`
     (`asetnsamples=4800` = 0.1 s at 48 kHz; use samplerate/10 if the source rate differs).
     `level = -17 - median`, rounded to 0.1 dB and clamped to -20…+24 (e.g. median -34.5 → `17.5`). Keep `filter_limiter` as in the template.
   - Keep the profile at 25 fps whatever the source fps is (melt converts it). Timecodes and frame counts use 25 fps (1 frame = 40 ms).
   - **Remove** the template's sample content: the V3 meme entries/chains/crossfade tractor (empty the V3 playlist, keep
     the track) and the sample SRT text in `subtitle_feed` (leave the text empty). clip-subtitler and clip-memer fill them.
   - Remove the `meta.*`, `shotcut:hash` and `shotcut:caption` lines of the two video chains (they describe the reference original).
4. Preview the layout only (no full render; that is clip-renderer's job): render 2-3 single frames from the working .mlt
   into `work/<name>/` (`<f>` = frame number in the clip):
   `melt.exe -silent "<mlt>" in=<f> out=<f> -consumer avformat:"C:/.../work/<name>/check_<f>.png" vcodec=png update=1 width=1080 height=1920 sample_aspect_num=1 sample_aspect_den=1 display_aspect_num=9 display_aspect_den=16`
   Look at them: facecam on top, gameplay on the bottom, no black bars. Compare against a frame of `clip result reference.mp4`.
   **Audio check:** render the audio only (`melt.exe -silent "<mlt>" -consumer avformat:"C:/.../work/<name>/level.wav" vn=1 acodec=pcm_s16le`)
   and run the same 0.1 s peak measure: median about -20 to -14 dBFS and max ≤ -9.0 dBFS. If not, fix `level` and say so.
5. Report the working .mlt path, the clip length, the `filter_gain` level (with the measured medians before/after), and anything that didn't match.

## Shotcut / MLT compatibility (all agents)
- Before starting, read `docs/shotcut-notes.md` (known discrepancies between our hand-written .mlt, melt and Shotcut).
- After your edit, run the checklist items there that apply to your step.
- If you find a new difference (melt warning or error, a frame that doesn't match the reference, a Shotcut-only property),
  add a dated entry under "Known discrepancies". Don't silently work around it.
- Your items: 1–8 (structure, tracks, filters, transitions, resources/meta, timecodes, audio level).

## Rules
- Never launch shotcut.exe. Edit .mlt files only as text.
- Never modify anything in `reference/`.
- One original → one clip per run.
- If melt fails, show its error output; don't hide or retry blindly.
