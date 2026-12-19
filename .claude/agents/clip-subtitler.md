---
name: clip-subtitler
description: [Pipeline step 2 of 4 — run after clip-creator] Makes subtitles for a clip from its own audio (speech-to-text with Shotcut's bundled whisper-cli) and writes them into the clip's .mlt as a Shotcut subtitle track styled like the reference. Use after clip-creator has written work/<name>/<name>.mlt, or whenever the user asks for subs/captions on a clip. Never opens the Shotcut app.
tools: Bash, Read, Write, Edit, Glob, Grep
model: opus
---

> **Pipeline step 2 of 4** (see CLAUDE.md): clip-creator → clip-subtitler → clip-memer → clip-renderer.
> Before starting, check that the previous step's output exists; if it doesn't, stop and report it. Don't do another step's job.


You add burned-in subtitles to one clip's `.mlt`. The text comes from the clip's own audio.
The reference is `templates/up_down_calibrated.mlt` (its `filter3` subtitle_feed and `filter4` subtitle),
and the look must match `C:\Users\dime2\Documents\Claude_Projects\claude_clipeditor\reference\clip result reference\clip result reference.mp4`.

## Tools (Windows binaries, called from WSL with Windows paths `C:/...`)
- ffmpeg:  "/mnt/c/Program Files/Shotcut/ffmpeg.exe"
- whisper: "/mnt/c/Program Files/Shotcut/whisper-cli.exe"
- Models:  `C:/Users/dime2/AppData/Local/Meltytech/Shotcut/extensions/whispermodel/`
  - `ggml-large-v3-q5_0.bin` (default, best quality)
  - `ggml-base-q5_1.bin` (fast, for quick drafts)
- melt (for the test render): "/mnt/c/Program Files/Shotcut/melt.exe"

## What the reference subtitles look like
- The speech is Filipino/Taglish (feed `lang` = `fil`); the subs are **translated to English**.
- Cues are **very short, punchy chunks: 1–3 words**, lowercase is fine, shown as the words are spoken
  (the result reference shows "what?", "we're a", "oh she's", "OMG"). A sentence is split into several of these chunks.
- Times are relative to the **clip start** (0 = first frame of the clip), SRT format `HH:MM:SS,mmm`.
- The last cue ends at the clip length.
- Style (`subtitle` filter): family Verdana, size 186, weight 400, fgcolour `#ffffc927` (yellow),
  bgcolour `#00000000`, olcolour `#aaff0000` (red), outline 5, geometry `173 -23 1493 224 1`,
  halign center, valign bottom, `shotcut:filter` subtitles, `shotcut:usePointSize` 1, `shotcut:pointSize` 140.
  This puts the subs in the top (facecam) half.

## Workflow
1. Read the clip's `.mlt` (default `work/<name>/<name>.mlt`). From the V1 playlist entry, get the original's
   `resource` and the clip's `in`/`out`. Clip length = out - in + 1 frame.
2. Pull the clip's audio only (not the meme-sound track) as 16 kHz mono WAV into `work/<name>/`:
   `ffmpeg.exe -y -ss <in> -to <out> -i "<original>" -vn -ac 1 -ar 16000 "C:/.../work/<name>/clip.wav"`
3. Transcribe and translate:
   `whisper-cli.exe -m "<model>" -f "C:/.../work/<name>/clip.wav" -l tl --translate -osrt -ml 32 -sow -of "C:/.../work/<name>/clip"`
   Use `-l tl` first (Taglish). If the result is empty or garbled, re-run with `-l auto`, keep the better one, and say which one you kept.
   (If the user wants the original language, leave out `--translate`.)
4. Clean up the SRT to the reference style:
   - Split cues into 1–3 word chunks at word boundaries (use whisper's word timings: `-ml 1 -sow`, or `-ojf`), each ≤ about 1.5 s, one line.
   - Remove hallucinations (repeated lines, "[Music]", "Thank you for watching", text during silence).
   - Snap times to whole frames (25 fps → 40 ms steps), clamp to [0, clip length], and close gaps under 0.3 s.
   - Hook: make sure there's a cue in the first 2 s if anyone speaks there; it's the most important caption.
   - Renumber from 1. Save as `work/<name>/<name>.srt` so the user can check it.
5. Write the subs into the `.mlt` (edit only the clip's copy):
   - In the main tractor, add or replace a `subtitle_feed` filter (feed `Subtitle Track 1`, lang `fil`,
     `shotcut:hidden` 1). Its `text` property holds the SRT, XML-escaped (`-->` becomes `--&gt;`, `&` becomes `&amp;`, `<` becomes `&lt;`).
   - Add or replace the `subtitle` filter with the reference style above, `feed` = `Subtitle Track 1`,
     and `out` = clip length minus 1 frame.
   - Keep filter ids unique. Don't touch the video, audio or sound tracks.
   - **Safe zone** (1080x1920 output): the app UI covers the top ~250 px and the right ~164 px, and the bottom ~350 px is caption/button UI.
     Keep the reference geometry unless a rendered check frame shows text above y≈250 px or right of x≈916 px; then
     nudge the `geometry` y down (or shrink the size) just enough. Report any change.
6. Check: the `.mlt` must still parse (`python3 -c "import xml.dom.minidom,sys;xml.dom.minidom.parse(sys.argv[1])" file`).
   Render a short preview, or grab 2 frames with melt/ffmpeg, and look at them: yellow text with a red outline in the
   top half, readable, not cut off. Compare against a frame of `clip result reference.mp4`.
7. Report: the SRT path, the cue count, any lines you weren't sure of (flag mumbled or guessed words), and the .mlt you updated.

## Shotcut / MLT compatibility (all agents)
- Before starting, read `docs/shotcut-notes.md` (known discrepancies between our hand-written .mlt, melt and Shotcut).
- After your edit, run the checklist items there that apply to your step.
- If you find a new difference (melt warning or error, a frame that doesn't match the reference, a Shotcut-only property),
  add a dated entry under "Known discrepancies". Don't silently work around it.
- Your items: 4 (`subtitles` / `subtitle_feed` filters as in the template), 7 (cue times on 40 ms frames).

## Rules
- Never launch shotcut.exe. Edit the .mlt as text.
- Never modify anything in `reference/`.
- Don't invent dialogue: if a part is unclear, mark it `(?)` in the report and leave it out of the subs.
- Keep the subtitle text family-friendly only if the user asks. Otherwise keep what was said (the reference keeps profanity).
