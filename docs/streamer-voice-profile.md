# Streamer voice profile (senpaiplaysph)

Every clip uses the same streamer, so `clip-subtitler` reads this file **before** transcribing and **adds to it after**
every clip. Over time it should catch more of his words, and the right ones. Skipping a few mumbled or masked words is
fine: the goal is steady improvement, not perfection.
**Missed words are usually clear speech masked by game noise (music, effects, voices), not mumbling.** Treat it as a
separation problem: the better we pull his voice out of the mix, the more we catch.

## Who and how he talks
- A VTuber (white-haired anime avatar, top half of the clip) streaming games to chat. Channel: twitch.tv/senpaiplaysph.
- Language: **English mixed with Tagalog (Taglish)**. On 2026-12-19 (samplevideo) he spoke plain English.
- Style: short, casual reactions to what's on screen ("is it a like magician? oh, it's a mage"); questions to himself or chat.
- He often **reacts to on-screen text** (class names, title cards). If a word is unclear, check the frame: the game often shows it.
- He talks **over game music**. Speech under loud music is often missed: that's acceptable, but try the window trick below.

## Mic and audio fingerprint
- One mixed stereo track (game + mic). The mic is **mono/centred**: the side channel (L−R) is about 10 dB lower than the mid (L+R).
- In samplevideo his speech measured about −25 LUFS.
- The avatar's lip-sync follows his mic: mouth moving means he's talking (the deciding check for "is this him?").

## Whisper settings that work for him (update as you learn)
- Model: `ggml-large-v3-q5_0.bin`.
- **Transcribe speech windows, not the whole clip.** Whole-clip passes that start with music produce invented text
  ("This video is based on true events...", repeated "I'm not sure..."). Find speech windows (lip-sync + loudness), cut each window
  with about 0.5 s of padding, and transcribe each one on its own. On samplevideo this turned "nothing" into "Habochinko. Is it a magician? Oh, it's a mage."
- Language order: try **`-l en` first**, then `-l tl`, then `auto`, and compare. Use `--translate` only if a pass comes out in Tagalog.
- Use `-mc 0` (no carried context) to stop repetition loops.
- **Don't use `--prompt`**: on 2026-12-19 a descriptive prompt made whisper repeat one invented sentence for the whole clip.
- Plain audio (resampled to 16 kHz mono) did better than heavily filtered audio. Try the voice filter
  (`highpass=120,lowpass=6000,afftdn,dynaudnorm`) only as a second opinion.
- Under music: also try the window cut tight around the lip-sync movement, with `-nth 0.2`. If it still gives nothing or gibberish, skip it.

## Whisper junk to throw away (never subtitles)
Music or no-speech tags and stock phrases that whisper invents over music: `*Splash*`, `♪`, `🎵 Intro Music 🎵`, `*Badass music*`,
"Thank you for watching!", "This video is based on true events...", "I'm not sure what I'm saying", "I'm not sure if this is a good idea or not".
If a window gives only these, treat it as no usable speech and skip it.

## Words and names he uses (vocabulary)
Add names, game terms and catchphrases here, with how whisper mishears them.
- "mage": whisper sometimes hears "Midge" (confirmed by the on-screen MAGE card, samplevideo 2026-12-19).
- "magician": heard correctly.

## Mis-hearings to check (unresolved)
These sounds keep coming out as nonsense. When the user tells you what he really said, move them to the vocabulary list.
- samplevideo 5.7–7.1 s: "Habochinko" / "How about Shinko?" / "ハボチンコ". Unknown; left out of the subs.
- samplevideo 0–5.7 s: the avatar's mouth moves under the game music, but whisper hears no speech. Possibly about 5 words, per the user. Tested on 2026-12-19
  (alone, plain and voice-filtered, en and tl, `-nth 0.2`): only music tags. Treated as masked by music and skipped.

## Learning log (one line per clip: what worked, what was missed, what the user corrected)
- 2026-12-19 samplevideo: 4 cues kept. The first ~5 words were missed (under music, plus "Habochinko"). Fixes: window
  transcription, English first, no prompt. The user clarified the missed words weren't mumbled:
  they were hard to catch under game noise. Next upgrade: real voice separation (see below).

## Upgrades to catch more of his voice (ranked)
1. **Record the mic on its own audio track** (OBS: Settings → Output → Recording → Audio Track 2 = mic only). Then the subtitler
   transcribes the clean mic track and the game noise problem is gone. Best fix, and free.
2. **AI voice separation** before whisper (e.g. Demucs or UVR "vocals" models) to pull speech out of the music. Not installed yet;
   it needs Python + PyTorch (several GB). Only worth it if (1) isn't possible.
3. Already in use: per-window transcription, English first, plain audio, `-mc 0`, lip-sync windows.

