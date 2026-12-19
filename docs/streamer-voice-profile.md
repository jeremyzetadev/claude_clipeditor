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
- **Judging rule when passes disagree:** prefer the version made of real English/Tagalog words or known names (see vocabulary)
  over a non-word token. Example: `-l en` gave "how about chinko" while `tl`/`auto` gave "Habochinko"; the real line is "How about Shinko?".
- **Word timings:** whisper-cli's token times are unreliable on these short windows (`-ojf` offsets bunch up, and `--dtw large.v3`
  with `-ml 1 -sow` gave the same crude, evenly spread times). What worked better (2026-12-19): cut 2 s sub-windows (e.g. 5.5–7.6, 7.5–9.5, 9.0–10.5),
  transcribe each to see which phrase lives where, then place chunk boundaries on the 50 ms loudness bursts (one burst ≈ one syllable).

## Whisper junk to throw away (never subtitles)
Music or no-speech tags and stock phrases that whisper invents over music: `*Splash*`, `♪`, `♪ ♪`, `ㄴㄴ`,
counting ("1, 2, 3, 4, 5, 6, 7, 8, 9, 10"), `🎵 Intro Music 🎵`, `*Badass music*`,
"Thank you for watching!", "This video is based on true events...", "I'm not sure what I'm saying", "I'm not sure if this is a good idea or not".
If a window gives only these, treat it as no usable speech and skip it.

## Words and names he uses (vocabulary)
Add names, game terms and catchphrases here, with how whisper mishears them.
- "Shinko": a name he uses ("How about Shinko?", samplevideo ~5.8–7.6 s, confirmed by the user 2026-12-19). Whisper hears it as
  "Habochinko" / "How about Shinko?" / "how about chinko" / "ハボチンコ".
- "mage": whisper hears "Midge" in every pass (en/tl/auto, both runs on 2026-12-19); confirmed by the on-screen MAGE card. Always write "mage".
- "magician": heard correctly.

## Mis-hearings to check (unresolved)
These sounds keep coming out as nonsense. When the user tells you what he really said, move them to the vocabulary list.
- samplevideo 0–5.7 s: the avatar's mouth moves under the game music, but whisper hears no speech. Possibly about 5 words, per the user. Tested on 2026-12-19
  (alone, plain and voice-filtered, en and tl, `-nth 0.2`): only music tags. Treated as masked by music and skipped.
  Re-tested 2026-12-19 (re-run): lip-sync shows mouth movement at ~1.5–4.4 s; windows 1.0–5.0 and 1.8–4.6 (en/tl/auto, plus voice filter
  with `-nth 0.2`) gave only "♪", "*Splash*", "Thank you for watching!", "ㄴㄴ", "1, 2, 3, ... 10". Still skipped. The mid/side gap there is
  only 3–8 dB (vs 12–27 dB when he's clearly talking at 5.8–9.8 s), so the music sits on top of him: a separation job (Demucs/UVR).

## Learning log (one line per clip: what worked, what was missed, what the user corrected)
- 2026-12-19 samplevideo: 4 cues kept. The first ~5 words were missed (under music, plus "Habochinko"). Fixes: window
  transcription, English first, no prompt. The user clarified the missed words weren't mumbled:
  they were hard to catch under game noise. Next upgrade: real voice separation (see below).
- 2026-12-19 samplevideo re-run: 6 cues (how about / Shinko? / is it a / like magician? / oh, it's a / mage!). "Shinko" confirmed by the user;
  the 1.5–4.4 s speech is still lost under music. Sub-window passes + loudness bursts placed the chunks better than whisper's word times.

## Upgrades to catch more of his voice (ranked)
1. **Record the mic on its own audio track** (the user will try this later; most originals now come from social media, mixed) (OBS: Settings → Output → Recording → Audio Track 2 = mic only). Then the subtitler
   transcribes the clean mic track and the game noise problem is gone. Best fix, and free.
2. **AI voice separation (Demucs): installed 2026-12-19**, `tools/voice_separation/separate.sh` (venv in `~/voice_separation`).
   Test on samplevideo: it didn't recover the 1.5–4.4 s speech under music and wasn't better on clear speech. Use it as a second
   opinion on noisy windows, and log here whenever it helps or doesn't.
3. Already in use: per-window transcription, English first, plain audio, `-mc 0`, lip-sync windows.

