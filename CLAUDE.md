# claude_shotcut_clipeditor

## Core idea
One 16:9 original video → one 9:16 clip (1080x1920), recomposed top/bottom:
facecam cropped on TOP, full gameplay zoomed on the BOTTOM, optional captions and meme sounds.
The clip is made by writing a Shotcut `.mlt` file as text and rendering it with `melt.exe`.
**The Shotcut app is never opened.**

## Reference (source of truth)
- `templates/up_down_calibrated.mlt`: **the template to copy** (calibrated against the reference pair on 2026-12-19; work on a copy in `work/<name>/`).
- `reference/template_up_down.mlt`: the original Shotcut template, kept for history (its facecam crop was wrong for this stream layout).
- `C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\reference\`
  - `original short video reference/original short video reference.mp4`: the 16:9 sample original (input)
  - `clip result reference/clip result reference.mp4`: the expected result made from that original (1080x1920, 25 fps, H.264 + AAC 48 kHz)
  - The original is 1920x1080 at 60 fps, 14.06 s; the result is the same length at 25 fps. Output is always 25 fps.
  - These two are the **comparison pair**: running the pipeline on the original reference should give a clip that looks like the result reference.
  - `memesounds/` and `memesounds/sfx/`: sound effects for V3

## Tools (bundled with Shotcut, Windows binaries)
- `/mnt/c/Program Files/Shotcut/melt.exe`, `ffmpeg.exe`, `ffprobe.exe`
- Give them Windows paths (`C:/...`). Write `.mlt` resources as absolute `C:/...` paths.

## Pipeline: fixed agent order (ALWAYS follow this, every clip)
Whenever a clip is made, call the agents in this exact order, **one at a time**, each waiting for the previous one to finish successfully.
Never reorder, skip, merge, or run them in parallel; never do an agent's job inline instead of calling it.

| # | Agent | Needs (from the step before) | Produces |
|---|---|---|---|
| 1 | `clip-creator` | original video path, name | `work/<name>/<name>.mlt` (V1 bottom gameplay + V2 top facecam) |
| 2 | `clip-subtitler` | `work/<name>/<name>.mlt` | subtitles of the **streamer's voice only** in the .mlt + `work/<name>/<name>.srt` |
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

## Models (set in each agent's `model:` frontmatter)
- `clip-creator`: sonnet (structured .mlt edits and a facecam frame check: fast and accurate enough)
- `clip-subtitler`: opus (Taglish → English translation and cleanup need the strongest language judgment)
- `clip-memer`: opus (choosing meme sounds is judgment about humor and context)
- `clip-renderer`: sonnet (checklist checks, render, frame verification)
- The orchestrating session (running `/create-clips`) should be on Opus.

## Command
- Put originals in `originalvideo/` (`C:\Users\dime2\Documents\Claude_Projects\claude_shotcut_clipeditor\originalvideo\`).
- `/create-clips [N or A-B] [--redo]` (`.claude/commands/create-clips.md`) is **the only clip command**. It finds the
  originals in `originalvideo/` by exact name, starting from `samplevideo1.mp4` (`samplevideo1.mp4` … `samplevideo100.mp4`;
  limit 100, no leading zeros, N read by regex so 1/10/100 never mix), and processes them in numeric order, **one video at a time**,
  each through the 4-agent pipeline above, giving `samplevideo<N>_clip.mp4` + `samplevideo<N>_clip.mlt` in a subfolder per clip, `originalvideo/samplevideo<N>/`
  (the original itself stays in `originalvideo/`).
  Other file names are ignored (rename them to `samplevideo<N>.mp4`). `/create-clips 7` makes just one; `/create-clips 5-20` a range.
  It **empties `work/` first**. It skips videos that already have both output files (so a stopped run resumes), unless `--redo`,
  which **deletes the old clip .mp4 + .mlt** first and makes fresh ones with the same names. A failed video is
  marked in `work/_batch/progress.md` and the run continues with the next one.

## Output: exactly 2 files per clip (in `output/<name>/`, or in `originalvideo/samplevideo<N>/` when using /create-clips)
- `output/<name>/<name>.mp4`: the result clip (1080x1920, H.264 + AAC 48 kHz)
- `output/<name>/<name>.mlt`: the .mlt of that exact clip (absolute `C:/...` paths, so it opens in Shotcut)
- Everything else (srt, sfx list, wav, preview frames) stays in `work/<name>/`.

## Quality rules (every clip)
- Length: the result clip is always the **whole original, same length**. No trimming, no start/end. One original → one clip.
- Hook in the first 2 s: if there's a line or reaction there, the first caption and the first meme sound land on it.
- Safe zone: captions and key content stay inside the center ~900x1400 of 1080x1920 (the app UI covers the top ~250 px, the right ~164 px and the bottom).
- Subtitles are the streamer's voice only (English/Taglish → English), never game or character voices. The avatar's lip-sync decides unclear cases.
- When the streamer laughs, add a `*laughs*` caption over the laugh (his laugh only, not over his spoken words).
- `docs/streamer-voice-profile.md` is the learning file for his voice: clip-subtitler reads it first and updates it after every clip. A few missed mumbled words are OK.
- Same layout every clip: avatar/facecam top, gameplay bottom, purple `twitch.tv/senpaiplaysph` watermark above the split,
  thick yellow subs (Verdana 700, size 196) with a solid red-orange outline (11), as 1–3 word chunks.
- **Signature intro:** every clip opens with `Awkward Moment (Anime Sound) - Sound Effect for editing.mp3` (file 0.000–1.640, the first 1.64 s) at 0.000 on V3. It's the user's trademark.
- Audio level: the originals are quiet, so every clip is leveled to sit around **-20 to -9 dB** on the meter: clip-creator sets a
  Gain filter on V1 (median 0.1 s peak → about -17 dBFS) and the template's Limiter on the main tractor (Output) caps the mix at -9 dBFS.
- Meme sounds: sparing (about 1 per 3–6 s), on punchlines, **a little louder than the voice (about +1 to +3 dB) so they're pronounced**, no duplicate sounds in one clip.
- Favorite meme sounds: **Fahhh, bua wa wa wa, YEET and Vine Boom** appear about 50% more often than the other sounds across a batch, where they fit (rule in `clip-memer`).
- One render, at the end, from the final .mlt, giving exactly 2 output files.

## Shotcut vs our .mlt (discrepancy check)
- We build each setup by writing the .mlt as text. That file should also open and edit cleanly in Shotcut, but what we write,
  what melt renders and what Shotcut shows or exports can differ.
- `docs/shotcut-notes.md` holds the compatibility checklist and the running list of known differences. Every agent
  reads it first, runs its checklist items, and logs any new difference with a date.
- Agents never launch Shotcut. You can open an output .mlt in Shotcut to check or tweak it. If something looks different
  there, tell Claude (and save the .mlt from Shotcut if you can). Claude diffs it, fixes the agent or template rule, and logs it.
- The reference pair (original reference → clip result reference) is the test: if our render doesn't match it, that's a discrepancy.

## Git (milestone commits)
- The remote `origin` (https://github.com/jeremyzetadev/claude_shotcut_clipeditor, `main`) is a full copy of the project,
  media included (reference videos, sounds, templates), so the setup can be rebuilt if this PC is lost.
  **Exceptions:** `.gitignore` excludes `originalvideo/` (originals and their rendered clips) and `work/` (working files), because they change every run.
- After every milestone or big update, use the `milestone-commit` skill (`.claude/skills/milestone-commit/SKILL.md`):
  it reviews, commits and pushes. Milestones: agent/command/skill changes, CLAUDE.md rule changes, reference/template/notes
  changes, a verified clip render (commits the agent/profile/notes changes; the clip itself and `work/` stay local), a verified fix.

## Gotchas
- Render with `width=1080 height=1920 sample_aspect_num=1 sample_aspect_den=1 display_aspect_num=9 display_aspect_den=16 progressive=1`.
  Without these you get a 1920x1080 non-square-pixel file, an interlaced file, or a squeezed picture with black side bars.
- melt on Windows: run with `-silent` and always name `-consumer avformat:<file>`. For one PNG frame add `vcodec=png update=1` (plus the same size and aspect settings).
- Tested 2026-12-19: the template renders headless through the bundled melt, and the Shotcut subtitle filters do render.
- The profile is 1920x1080 with SAR 81/256 (display 9:16). This is how Shotcut stores vertical; keep it.
- The V2 (top) track has `hide="audio"` so the original's audio isn't doubled.
- Playlist `out` is inclusive: out = source duration - 1 frame.
