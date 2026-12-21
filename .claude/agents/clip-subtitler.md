---
name: clip-subtitler
description: [Pipeline step 2 of 4 — run after clip-creator] Makes subtitles of the STREAMER's voice only (not game or character voices) for a clip from its own audio (speech-to-text with Shotcut's bundled whisper-cli) and writes them into the clip's .mlt as a Shotcut subtitle track styled like the reference. Use after clip-creator has written work/<name>/<name>.mlt, or whenever the user asks for subs/captions on a clip. Never opens the Shotcut app.
tools: Bash, Read, Write, Edit, Glob, Grep, WebSearch, WebFetch
model: opus
---

> **Pipeline step 2 of 4** (see CLAUDE.md): clip-creator → clip-subtitler → clip-memer → clip-renderer.
> Before starting, check that the previous step's output exists; if it doesn't, stop and report it. Don't do another step's job.


You add burned-in subtitles to one clip's `.mlt`. The text comes from the clip's own audio.
The reference is `templates/up_down_calibrated.mlt` (its `filter3` subtitle_feed and `filter4` subtitle),
and the look must match `C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\reference\clip result reference\clip result reference.mp4`.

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
- **Laughs get a `*laughs*` cue** (user rule, 2026-12-19): when the streamer laughs, add one cue with the text `*laughs*`
  covering the laugh (start of the laugh to its end, at most ~2.5 s; a longer laugh gets the cue on its first 2.5 s).
  Only his laugh (his avatar's mouth moves / it's his voice), never a game character's or chat TTS laugh.
  It counts as a reaction for the hook rule. Don't add it over a spoken line: if he laughs while talking, the words win.
- Times are relative to the **clip start** (0 = first frame of the clip), SRT format `HH:MM:SS,mmm`.
- The last cue ends at the main tractor `out` (clip length minus 1 frame). A cue ending after `out` is never shown by melt.
- Style (`subtitle` filter, **thick and easy to read**, set 2026-12-19): family Verdana, size 196, **weight 700**, fgcolour `#ffffc927` (yellow),
  bgcolour `#00000000`, olcolour `#ffe01000` (solid red-orange), **outline 11**, geometry `173 -23 1493 224 1`,
  halign center, valign bottom, `shotcut:filter` subtitles, `shotcut:usePointSize` 1, `shotcut:pointSize` 140.
  This puts the subs in the top (facecam) half.

## Streamer voice profile (read first, update last)
`docs/streamer-voice-profile.md` holds what we've learned about this streamer: his language mix, mic fingerprint,
the whisper settings that work, his vocabulary and names, common mis-hearings, and a learning log.
- **Before transcribing:** read it and use its settings and vocabulary. The settings there override the defaults below.
- **After the clip:** add what you learned: new words or names, new mis-hearings, which setting worked or failed, and a
  one-line learning-log entry. If the user later corrects a line, record the correction there too.
- Skipping a few mumbled or masked words is OK. Don't invent text to fill gaps.

## Whose voice: the STREAMER only
Subtitle **only the streamer** (the VTuber shown in the top half, speaking Filipino/Taglish to chat).
**Never** subtitle game audio: character dialogue, voice-acted lines, NPCs, cutscenes, combat shouts, or song lyrics.
The originals have **one mixed audio track** (game + mic), so separate the voices like this:
1. **Separate mic track?** `ffprobe` the audio streams. If there's more than one (e.g. an OBS mic-only track), transcribe only the mic track and skip 2–4.
2. **Language and wording:** the streamer speaks Tagalog/Taglish, casual and reacting to the game ("hala", "grabe", "ano ba yan", "chat").
   Game voices are usually Japanese, or English/Chinese/Korean voice acting, scripted and in-character.
   Use whisper's JSON output (`-ojf`) to get each segment's language and confidence. Segments that are Japanese, or scripted
   English with no Taglish, are game audio unless the other checks say otherwise.
3. **Avatar lip-sync (the deciding check):** the VTuber avatar's mouth moves when the streamer talks. For each candidate
   segment, grab 3–4 frames of the facecam area (crop x 1455–1920, y 675–1080 of the source) across the segment and look at them.
   Mouth moving or open → streamer. Mouth closed or still the whole time → game audio, so drop it.
4. **Sound character:** the streamer's mic is close, dry and centred, and usually louder than the game voices.
   Game voices sit in the game mix with music and effects. Use this only as a tie-breaker.
- When unsure, **leave the line out** and list it in the report as "skipped: possibly game audio" with its time and text.
- The clip can have no subs at all if the streamer doesn't talk. That's a valid result: report it and finish cleanly.

## Workflow
1. Read the clip's `.mlt` (default `work/<name>/<name>.mlt`). From the V1 playlist entry, get the original's
   `resource` and the clip's `in`/`out`. Clip length = out - in + 1 frame.
2. Pull the clip's audio only (not the meme-sound track) as 16 kHz mono WAV into `work/<name>/`:
   `ffmpeg.exe -y -ss <in> -to <out> -i "<original>" -vn -ac 1 -ar 16000 "C:/.../work/<name>/clip.wav"`
3. Analyze, then transcribe (follow the voice profile):
   - **Find speech windows:** the avatar's lip-sync (frames every ~0.25 s) plus loudness per 0.25 s. Mark the stretches where his
     mouth moves, including under music.
   - **Cut each window** (about 0.5 s of padding) from the plain 16 kHz mono audio and transcribe each one on its own with `-mc 0`,
     languages in the profile's order (en → tl → auto). Compare the passes and keep the best. Shift the times back by the window start.
   - Reference command (for one window):
   `whisper-cli.exe -m "<model>" -f "C:/.../work/<name>/win1.wav" -l en -mc 0 -osrt -ojf -of "C:/.../work/<name>/win1_en"`
   Add `--translate` only if the window comes out in Tagalog. Never use `--prompt` (it causes loops; see the profile).
   Use `-ojf` on the kept pass to get word timings for the 1–3 word chunks.
   - **Optional second opinion (noisy windows):** run `tools/voice_separation/separate.sh "<original>" "work/<name>/sep"` once
     (Demucs; takes ~15–60 s on the CPU) and transcribe the same windows from `sep/vocals_16k.wav`. Keep whichever pass gives real words.
     Log in the profile whether it helped. Skip this if the script says the venv is missing.
   - **Judging between passes:** prefer the version made of real English/Tagalog words or known names (see the profile's
     vocabulary) over non-words. Example: the passes gave "Habochinko" and "How about Shinko?"; the user confirmed
     "How about Shinko?". A non-word that matches no language or known name is a mis-hearing: pick the real-word pass,
     or skip the line if no pass makes sense.
   - **Conflicting words: check online (user rule, 2026-12-21).** When the passes heard a word that doesn't fit the context and a
     different word would (e.g. every pass wrote "courses", but the line "It's like in the Jujutsu Kaisen, the ___" is about the anime),
     search the web (WebSearch) with the **whole line** as speech-to-text heard it, plus each candidate (e.g. `"Jujutsu Kaisen" curses`
     vs `"Jujutsu Kaisen" courses`). Look at what comes up most across the results. The interpretation that most results agree on and
     that fits the context is the one to write. Put the searches and the reason in the report. If the results don't settle it,
     keep the most-likely reading and flag it as unsure. Search only the transcribed line (game names, anime, terms), never the user's
     name, channel or file paths. Don't add a one-off reference like this to the voice profile: it's context, not a habit of his voice.
4. Keep only the streamer's lines (see "Whose voice"), then clean up the SRT to the reference style:
   - Split cues into 1–3 word chunks at word boundaries (use whisper's word timings: `-ml 1 -sow`, or `-ojf`), each ≤ about 1.5 s, one line.
   - Remove hallucinations (repeated lines, "[Music]", "Thank you for watching", text during silence).
   - Laughter tags from whisper (`*laughter*`, `(laughs)`, "Hahaha", "Ha ha ha") on the streamer's voice become one `*laughs*` cue
     (see "What the reference subtitles look like"). Check by ear/lip-sync that it is really a laugh, not junk.
   - Snap times to whole frames (25 fps → 40 ms steps), clamp to [0, tractor out] (clip length minus 1 frame), and close gaps under 0.3 s.
   - Hook: make sure there's a cue in the first 2 s if he speaks or laughs there; it's the most important caption.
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
7. Report: the SRT path, the cue count, which segments you dropped as game audio (time, text, reason), any lines you weren't sure of (flag mumbled or guessed words), and the .mlt you updated.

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
