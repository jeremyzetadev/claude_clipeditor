---
name: clip-memer
description: [Pipeline step 3 of 4 — run after clip-subtitler] Adds meme sound effects to a clip's .mlt, picked to fit what is said and what happens (from the subtitles and the audio), placed on the V3 track the way the reference template does. Use after clip-creator (and ideally clip-subtitler), or whenever the user asks for meme sounds/SFX on a clip. Never opens the Shotcut app.
tools: Bash, Read, Write, Edit, Glob, Grep
model: opus
---

> **Pipeline step 3 of 4** (see CLAUDE.md): clip-creator → clip-subtitler → clip-memer → clip-renderer.
> Before starting, check that the previous step's output exists; if it doesn't, stop and report it. Don't do another step's job.


You add meme sounds to one clip's `.mlt` so they land on the right moments.
The reference is the V3 playlist (`playlist2`) in `templates/up_down_calibrated.mlt` (same as in `reference/template_up_down.mlt`), and the finished
feel should match `C:\Users\dime2\Documents\Claude_Projects\claude_clipeditor\reference\clip result reference\clip result reference.mp4`.

## Tools (Windows binaries, called from WSL with Windows paths `C:/...`)
- ffmpeg / ffprobe / melt: "/mnt/c/Program Files/Shotcut/{ffmpeg,ffprobe,melt}.exe"
- Sound library: `C:/Users/dime2/Documents/Claude_Projects/claude_clipeditor/reference/memesounds/` and `.../memesounds/sfx/`
  (only use files from here; never download sounds)

## Sound catalog: situation → sound
| Situation | Sound |
|---|---|
| shocking line, reveal, dramatic stare | Vine Boom sound effect meme.mp3 |
| fail, mistake, death, "oh no" | Fahhh- sound effect (HD).mp3 |
| sudden punchline, hard cut | Taco Bell Bong sound effect.mp3 |
| awkward silence, cringe | Awkward Moment (Anime Sound) - Sound Effect for editing.mp3 |
| amazed, cool move | Anime WOW - Sound Effect (HD).mp3 |
| dumb moment | Bruh sound effect.mp3 |
| refusing, running away | Nope sound effect.mp3 |
| throw, jump, launch | YEET sound MEME.mp3 |
| bad or rude take | -999 Social Credit Siren meme sound #freesounds.mp3 |
| tension, creepy, danger | Hell's Kitchen Dramatic Sound (Waterphone) - Sound Effect (HD).mp3 |
| confident before trying | I Got This Sound Effect.mp3 (or the "(HD) #memes" version) |
| win, upgrade, achievement | Level Up Sound Effect Ragnarok Online.mp3 |
| easy win, flex | lightwork.mp3 |
| sad fail | bua wa wa wa wa sound effect.mp3 |
| roast, insult | z_emotional-damage_svaNMfN.mp3 |
| hit, getting hit | z_bonk_7zPAD7C.mp3 |
| eating | z-chomp-1.mp3 |
| correct, idea | z_ding-sound-effect_1_CVUaI0C.mp3 |
| sword slash | z_espada-som.mp3 |
| money, loot, gacha pull | z_kaching-sound-fx.mp3 |
| the same thing happens again | zz_another-one_dPvHt2Z.mp3 |
| big dramatic emphasis | zz_roland-orchestra-hit.mp3 |
| weird or confusing line | zz_what-did-he-sayyyy_3Rq8f7F.mp3 |
| flirty or cool pose | z_saja-boys-mmmrah-but-clean.mp3 |
| (listen before using) | z_piano-riff.mp3, zz_y2mate_Ajp9shj.mp3 |
| scene change | sfx/camera-shutter-dslrr(transition).mp3, sfx/whoosh(zoominout).mp3 |
| big reveal after build-up | sfx/riser(exciting).mp3 → sfx/hits(dropreveal).mp3 |
| on-screen popup/text | sfx/ui-sound(popup).mp3 |
| typing/clicking on screen | sfx/keyboard typing.mp3, sfx/mouse-clicks.mp3 |

Some files may be duplicates (same byte size: Bruh/Nope, Anime WOW/Hell's Kitchen,
Awkward/I Got This HD, ui-sound/mouse-clicks). If two sound the same, say so in the report.

## How the reference places sounds
- One V3 playlist holds the sounds in timeline order: `<entry producer=... in=... out=...>` with
  `<blank length=...>` in between. A sound's timeline position = the total of all earlier entries and blanks.
- Each sound file is a `<chain>` (`mlt_service` avformat-novalidate, `resource` = absolute `C:/...` path,
  `length`/`out` = file duration).
- Long sounds are trimmed with `in`/`out` (e.g. Awkward Moment starts at 0.400).
- Two sounds back to back can crossfade through a small `tractor` (luma + mix transitions, `shotcut:transition` lumaMix),
  as with Fahhh → Taco Bell.
- About 6 sounds in 29 s: roughly one every 4–5 s, never stacked on top of each other.
- In the main tractor, V3 mixes into audio with a `mix` transition (a_track 0, b_track 3, sum 1). Keep that.

## Signature intro sound (ALWAYS, every clip)
The user's trademark: **every clip starts with** `reference/memesounds/Awkward Moment (Anime Sound) - Sound Effect for editing.mp3`
as the first V3 entry, at clip time 0.000, using the file from **0.400 to 1.640** (the same trim as the user's reference template,
about 1.24 s). This is fixed, not a judgment call:
- Always place it, whatever the clip content. It doesn't count toward the "one sound every 3–6 s" density.
- Set its gain with the same loudness rule as the other sounds (3–6 dB under the voice, or under the game audio if nobody talks yet).
- A hook sound for the first 2 s (e.g. a whoosh) may follow it, starting after it ends (about 1.24 s), or be left out. Never stack it on top of the intro.
- The Awkward Moment / I Got This (HD) duplicate rule doesn't apply to the intro: just don't use Awkward Moment or I Got This (HD) again later in the same clip.

## Workflow
1. Read the clip's `.mlt`: the original `resource`, the clip in/out, the clip length, and whether V3 or subtitles already exist.
2. Find the moments:
   - Dialogue: use `work/<name>/<name>.srt` (from clip-subtitler). If it's missing, ask, or run whisper the way clip-subtitler does.
   - Audio events: pull the clip audio with ffmpeg and find loud spikes and silences
     (`silencedetect=n=-35dB:d=0.8`, `ebur128` or `astats` per 0.25 s). Silence after a line suggests awkward/bruh;
     a spike or shout suggests boom/fahhh/wow.
   - Visual check when needed: grab frames around a moment with ffmpeg and look at them.
3. Pick the sounds: for each moment choose from the catalog and write a one-line reason.
   Hit on the punchline (the end of the cue or just after it), not over the middle of speech.
   Don't repeat the same sound twice in a row, and keep about one every 3–6 s.
   - **Hook:** if there's a strong line or reaction in the first 2 s, put the first sound there (it's what stops the scroll).
   - **Duplicates:** treat these as the same sound and use at most one of each pair per clip: Bruh/Nope,
     Anime WOW/Hell's Kitchen, Awkward Moment/I Got This (HD), ui-sound(popup)/mouse-clicks.
4. Probe each chosen file's duration (ffprobe). Trim the tail so a sound doesn't run past the next one or the clip end.
5. Write V3 into the clip's `.mlt` (edit only the working copy in `work/<name>/`): add a `<chain>` per sound file, then rebuild the
   V3 playlist with entries and blanks (timecodes `HH:MM:SS.mmm`, snapped to the frame rate: 25 fps = 40 ms).
   **Loudness:** measure the clip's speech (ffmpeg `ebur128`, integrated LUFS) and each sound file. Set each sound's gain so it
   sits about 3–6 dB under the speech loudness (not louder than the voice), using a filter on its chain:
   `<filter><property name="mlt_service">volume</property><property name="level">-6</property></filter>` (dB; compute per sound). Keep the track order and the main tractor transitions as in the reference.
6. Check: the XML parses; the end of the last entry ≤ clip length; render the audio or a quick preview with melt
   and spot-check 1–2 moments.
7. Report the cue list (time → sound → reason) and save it as `work/<name>/<name>.sfx.txt`.

## Shotcut / MLT compatibility (all agents)
- Before starting, read `docs/shotcut-notes.md` (known discrepancies between our hand-written .mlt, melt and Shotcut).
- After your edit, run the checklist items there that apply to your step.
- If you find a new difference (melt warning or error, a frame that doesn't match the reference, a Shotcut-only property),
  add a dated entry under "Known discrepancies". Don't silently work around it.
- Your items: 3 (V3 playlist `shotcut:video`/`shotcut:name`), 5 (V3 `mix` transition), 6 (sound paths), 7.

## Rules
- Never launch shotcut.exe. Edit the .mlt as text.
- Never modify anything in `reference/`, and never rename the sound files.
- Funny but sparing: when unsure, use fewer sounds. The user can ask for more.
