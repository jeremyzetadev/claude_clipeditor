# Streamer voice profile (senpaiplaysph)

Every clip uses the same streamer, so `clip-subtitler` reads this file **before** transcribing and **adds to it after**
every clip. Over time it should catch more of his words, and the right ones. Skipping a few mumbled or masked words is
fine: the goal is steady improvement, not perfection.
**Missed words are usually clear speech masked by game noise (music, effects, voices), not mumbling.** Treat it as a
separation problem: the better we pull his voice out of the mix, the more we catch.

## Who and how he talks
- A VTuber (white-haired anime avatar, top half of the clip) streaming games to chat. Channel: twitch.tv/senpaiplaysph.
- Language: **English mixed with Tagalog (Taglish)**. On 2026-12-19 (samplevideo) he spoke plain English.
  The second samplevideo (2026-12-19, character-creator intro) was plain English too.
  The third samplevideo (2026-12-19, red/purple transformation scene) was mostly English with a little Tagalog: the `tl` pass heard
  "Ito yung transformation sound" ("this is the...") where `en` heard "The transformation sound".
- He **laughs** on stream (3rd samplevideo: whisper gives `*laughs*` (en) / "Hahaha" (tl) on the 0.4–3.4 s window). His laugh gets a `*laughs*` cue (user rule 2026-12-19; before that, laughs were skipped).
  Confirmed 2026-12-19: the audible laugh is **1.12–2.80 s** (50 ms bursts: a loud first "ha" at 1.15 s, then softer bursts to 2.75 s), mouth closed-smile until 1.0 s,
  eyes squint shut from 1.25 s and mouth open from 1.75 s. Place the cue on the audio bursts, not the 0.7 s mouth/eye change. Cue used: 1.12–2.88.
  A laugh has a small mid/side gap (5–9 dB, quieter than speech) except its first burst (18 dB): don't rely on the gap alone to find laughs.
- He **addresses chat by name** (3rd samplevideo: "Wow, that's cool, Shinku/Shinko!" while chatter `Shinichi_Ichi` was on the chat list). Read the chat names in the frame.
- Style: short, casual reactions to what's on screen ("is it a like magician? oh, it's a mage"); questions to himself or chat.
- He often **reacts to on-screen text** (class names, title cards). If a word is unclear, check the frame: the game often shows it.
- **Game VO can be as centred as his mic** (samplevideo1, 2026-12-21, a voiced story game with a dialogue box): the game's English VO
  (Blackbird: "That's why we should bring more lucky charms for safety."; the player character, named **"Senpai"** in the game: "We...? Am I going to
  travel with Blackbird for this commission?") had a 15–20 dB mid/side gap, so the gap alone did NOT separate it. What did: (1) the line matched the
  on-screen dialogue box word for word, (2) the avatar's mouth stayed closed 0–8.5 s, (3) his own speech was 10–15 dB louder (mid -24 to -30 dB vs
  -42 to -48 for the VO) with a 30–45 dB gap. A dialogue-box speaker named "Senpai" is the game protagonist, not him.
  **Loudness is not proof either** (samplevideo2, 2026-12-21): a male game line "That's suspicious." came in as loud as his mic (-23 to -30 dB, 40 dB gap).
  The dialogue-box match + closed mouth decided it. In this game, check every line against the dialogue box first.
- He talks **over game music**. Speech under loud music is often missed: that's acceptable, but try the window trick below.

## Mic and audio fingerprint
- One mixed stereo track (game + mic). The mic is **mono/centred**: the side channel (L−R) is about 10 dB lower than the mid (L+R).
- In samplevideo his speech measured about −25 LUFS.
- The avatar's lip-sync follows his mic: mouth moving means he's talking (the deciding check for "is this him?").
- **Lip-sync can be offset in reposted videos.** In the 2026-12-19 second samplevideo (1920x1920 SAR 16:9 social-media repost) the mouth
  moved ~0.4–0.9 s *before* his voice at 5 s and 8 s (in sync at 0 s), and moved at 11.5–12.0 s with no audible speech. Match the
  *pattern* (talk / pause / talk) instead of exact times, and place cue times on the audio (loudness bursts), not on the mouth.
- In that clip his clear speech had a mid/side gap of 12–21 dB (same fingerprint as before).
- 3rd samplevideo (2026-12-19): same fingerprint, gap 12–24 dB on every speech burst; music-only stretches 2–6 dB. Lip-sync was roughly in sync
  (mouth open on 7.75–8.5, 9.8–9.9, 13.25–13.5, 17.25, 19.75 s with speech there). The mid/side gap was the fastest way to find his windows.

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
- **Whole-clip pass = orientation only.** It can copy an earlier line onto a later window (context echo). Confirm each line on its own window.
- **Demucs per window (2026-12-19, 2nd samplevideo): helped.** Window 6.9–10.1 on the plain mix gave "What the fuck are you doing?" (en),
  "Kaya diya pa rata kasi yusto" (tl) and Indonesian garble (auto). The same window from `sep/vocals_16k.wav` gave "Yeah, they have other costumes too",
  which fits his question two seconds earlier. Demucs also gave the cleanest window 1 ("The fantasy world."). On noisy or music windows, run the `en` pass on the vocals stem by default.
  The vocals stem's 50 ms loudness is also a cleaner guide for chunk edges than the mix.
- **Demucs, 3rd samplevideo (2026-12-19): mixed, not better.** The vocals stem turned clear words into other words: "transformation" → "confirmation" /
  "Sustainable", "Sailor Moon" → "Sustainable", and the 9.65–10.1 s shout "Change!" (mix, 4 passes) → "Sheesh!" (stem, 4 passes). On *clear, loud*
  speech, trust the plain mix; use the stem for music-masked windows and for its 50 ms loudness map (it was still the best guide for chunk edges).
- **Speed:** each large-v3 run on a 1–5 s window takes about 25–35 s on this PC. 6 windows x 3 languages x 2 sources is about 18 min; for a first pass do `en` + `tl` only, then `auto` just where they disagree.
- **Chunk width:** at the house style (Verdana 700, size 196) a chunk of about 13 characters ("fantasy world", "costumes too!") reaches x≈925 of 1080,
  past the 916 px right safe edge. Keep chunks to about 10–11 characters (split into single words) instead of changing the style. The top of the text sits at y≈245–254.
  A single 14-character word ("transformation", 3rd samplevideo) can't be split: it rendered at x≈102–924 (8 px past 916), one line, not cut off.
  It was kept and reported rather than changing the style.

## Whisper junk to throw away (never subtitles)
Music or no-speech tags and stock phrases that whisper invents over music: `*Splash*`, `♪`, `♪ ♪`, `ㄴㄴ`,
counting ("1, 2, 3, 4, 5, 6, 7, 8, 9, 10"), `🎵 Intro Music 🎵`, `*Badass music*`,
"Thank you for watching!", "This video is based on true events...", "I'm not sure what I'm saying", "I'm not sure if this is a good idea or not".
If a window gives only these, treat it as no usable speech and skip it.
Also seen on 2026-12-19 (2nd samplevideo, silent 10.8–12.08 s tail): "We'll see you next time."
Laughter tags (`*laughter*`, "Hahaha", "Ha ha ha") are a real laugh, not speech: write them as one `*laughs*` cue, never as "hahaha". Korean filler (`으으으...`) on a long "woo" (auto pass) is junk.

## Words and names he uses (vocabulary)
Add names, game terms and catchphrases here, with how whisper mishears them.
- "Shinko": a name he uses ("How about Shinko?", samplevideo ~5.8–7.6 s, confirmed by the user 2026-12-19). Whisper hears it as
  "Habochinko" / "How about Shinko?" / "how about chinko" / "ハボチンコ".
- "mage": whisper hears "Midge" in every pass (en/tl/auto, both runs on 2026-12-19); confirmed by the on-screen MAGE card. Always write "mage".
- "magician": heard correctly.
- "fantasy world" (2nd samplevideo, 0.1–1.0 s, over the space intro): heard as "It's a fantasy world" / "The fantasy world" (Demucs) / "The panther's world" /
  "the panther swirl" / "sa pansa si Ray" (tl). The lead word ("It's a" or "The") is unresolved, so the sub shows only "fantasy world".
- "costumes" (2nd samplevideo, character select): "And they have other costumes?" (tl, auto, Demucs en; plain en said "Do they") and
  "Yeah, they have other costumes too!" (the plain tight window misheard it as "a lot of eclectic stuff").
- "Shinku" (3rd samplevideo, 16.95–17.55 s, "Wow, that's cool, Shinku!"): every pass (en/tl/auto, mix and stem) said "Shinku" / "Shin-Ku" / "Shingku".
  Written as the confirmed name **"Shinko"** (likely the same name; chatter `Shinichi_Ichi` was on screen). **Unconfirmed: ask the user which is right.**
- "Sailor Moon" / "transformation sound": heard correctly on the plain mix ("It's a Sailor Moon transformation sound"). Demucs garbled both.
- "dragon armor" (3rd samplevideo, 12.75–13.8 s): clear on every pass.
- "woo!" (19.45–20.4 s): "Woo!" / "Woooooh!".

- "a guard?" / "personal bodyguard?" (samplevideo1, 11.7–13.6 s): the full window (en, tl, whole clip) heard "a guard?"; a tight 11.5–12.4 cut heard
  "Anchor?" (en) / "Ang card?" (tl). Kept "a guard?" (real words, fits "personal bodyguard?"). Tight cuts can garble a 2-syllable word: confirm on the wider window.

- "it's a trap!" (samplevideo2, 7.15–7.65 s, reacting to a suspicious letter in the story game): plain-mix `en` on the tight 6.8–7.9 window and `tl` on
  6.5–8.3 both gave "It's a trap."; `en` on the wider window mixed in the game VO ("They much beyond that. - Sit drop."), `auto` gave Turkish "Sıfır at.".
  Lesson: when a window starts inside game VO, cut it tight to his bursts.

## Mis-hearings to check (unresolved)
These sounds keep coming out as nonsense. When the user tells you what he really said, move them to the vocabulary list.
- samplevideo 0–5.7 s: the avatar's mouth moves under the game music, but whisper hears no speech. Possibly about 5 words, per the user. Tested on 2026-12-19
  (alone, plain and voice-filtered, en and tl, `-nth 0.2`): only music tags. Treated as masked by music and skipped.
  Re-tested 2026-12-19 (re-run): lip-sync shows mouth movement at ~1.5–4.4 s; windows 1.0–5.0 and 1.8–4.6 (en/tl/auto, plus voice filter
  with `-nth 0.2`) gave only "♪", "*Splash*", "Thank you for watching!", "ㄴㄴ", "1, 2, 3, ... 10". Still skipped. The mid/side gap there is
  only 3–8 dB (vs 12–27 dB when he's clearly talking at 5.8–9.8 s), so the music sits on top of him: a separation job (Demucs/UVR).
- 3rd samplevideo 11.6–12.45 s: "It's a ___, ___? Dragon armor". The repeated word came out as "black, black" (whole-clip pass), "knock, knock" (window en, mix and stem),
  "duck" / "nap" / "nak" (tight windows). Maybe "knight" (the end card at ~20 s reads "...GON KNIGHT"), but it wasn't on screen yet. Left out; the subs show "it's a" ... "dragon armor!".
- 3rd samplevideo 9.65–10.1 s: a loud centred shout, mouth moving: "Change!" (plain mix, en/tl/auto + tight window) vs "Sheesh!" (Demucs stem, all passes).
  Left out as uncertain. If the user says which it was, note which source was right.

## Learning log (one line per clip: what worked, what was missed, what the user corrected)
- 2026-12-19 samplevideo: 4 cues kept. The first ~5 words were missed (under music, plus "Habochinko"). Fixes: window
  transcription, English first, no prompt. The user clarified the missed words weren't mumbled:
  they were hard to catch under game noise. Next upgrade: real voice separation (see below).
- 2026-12-19 samplevideo re-run: 6 cues (how about / Shinko? / is it a / like magician? / oh, it's a / mage!). "Shinko" confirmed by the user;
  the 1.5–4.4 s speech is still lost under music. Sub-window passes + loudness bursts placed the chunks better than whisper's word times.
- 2026-12-19 samplevideo #2 (new video, character-creator intro): 9 cues (fantasy / world / and they / have other / costumes? / yeah, they / have other / costumes / too!).
  Demucs `en` on the vocals stem fixed the 8–10 s line that the plain mix garbled. Game VO/subtitles ("Who are you? What kind of person...",
  "Do you want to be this time?") were not subtitled. The 10.8–12.08 s mouth movement had no audible speech, so it was skipped. Lip-sync ran ~0.5 s ahead of the audio in this repost.
- 2026-12-19 samplevideo #3 (new video, red/purple transformation): 14 cues (the / transformation / sound! / it's a / Sailor Moon / transformation / sound! /
  it's a / dragon / armor! / wow, / that's cool / Shinko! / woo!). Plain-mix `en` was kept everywhere; Demucs was worse on this clear, loud speech.
  Skipped: the 0.7–3.2 s laugh, the 9.65–10.1 s "Change!"/"Sheesh!" shout, the 11.6–12.45 s "black/knock/knight?" word. No game voice lines were heard. "Shinku" written as "Shinko" (unconfirmed).
- 2026-12-19 samplevideo #3 re-run (laugh rule): 15 cues = `*laughs*` (1.12–2.88, now the hook cue) + the same 14. Re-ran `en` on all 6 windows: identical words
  ("The transformation sound!", "It's a Sailor Moon transformation sound.", "Change!", "It's a knock, knock dragon armor.", "Wow, that's cool, Shinku!", "Woo!"),
  so the earlier timing/cue choices were kept. "Change!" and "knock, knock" still left out (unresolved). Facecam crop for mouth checks on this 1920x1920 repost: x 1600–1800, y 1600–1760 (source pixels).
- 2026-12-21 samplevideo1 (story game, dialogue box): 5 cues (so what / am I / a guard? / personal / bodyguard?), 9.36–14.20 s. Dropped as game VO: 0–2.75 s
  Blackbird line and 4.0–8.5 s protagonist "Senpai" line (on-screen text + closed mouth). No speech or laugh in the first 2 s, so no hook cue. Plain-mix `en` on one
  8.8–14.24 window was enough; no Demucs. Loudness: original is quiet (~-34 dBFS peaks); boosting the WAV +17 dB before whisper worked fine.
- 2026-12-21 samplevideo2 (same story game, Lavinia/Blackbird dialogue): 2 cues (it's a / trap!), 7.12–8.40 s. Dropped as game VO: 0.5–1.05 s "That's suspicious."
  (loud, 40 dB mid/side gap like his mic, but word for word the dialogue box and mouth closed) and Lavinia's line 1.5–11.5 s (-43 dB, gap 15–20 dB). No hook in the
  first 2 s. Lip-sync lagged his audio by ~0.25 s (mouth open 7.4–8.1 s). Facecam mouth crop on this 1920x1080 layout: x 1610–1770, y 880–990. +16 dB WAV boost, no Demucs.
- 2026-12-21 samplevideo3 (same story game, Lavinia explaining Oracle Stones): 5 cues (it's like / in the / Jujutsu / Kaisen, / the curses), 16.80–19.48 s.
  Dropped as game VO: Lavinia 0–16.5 s ("Oracle Stones are born of specific human activities. Simply put, when negative emotions ... crystallize into
  what's known as an Oracle Stone."): dialogue box word for word, mouth closed, mid -41 to -47 dB, gap 15–28 dB. His line was -28 to -32 dB mid with a 30–35 dB gap,
  so in this game loudness + gap did separate them. The whole-clip `en` pass alone gave both lines correctly; one window (16.2–19.52) en + tl confirmed. tl added
  a leading "Hmm" (mouth still closed at 16.8): left out. No hook in the first 2 s. +16 dB WAV boost, no Demucs.

## Upgrades to catch more of his voice (ranked)
1. **Record the mic on its own audio track** (the user will try this later; most originals now come from social media, mixed) (OBS: Settings → Output → Recording → Audio Track 2 = mic only). Then the subtitler
   transcribes the clean mic track and the game noise problem is gone. Best fix, and free.
2. **AI voice separation (Demucs): installed 2026-12-19**, `tools/voice_separation/separate.sh` (venv in `~/voice_separation`).
   Test on samplevideo: it didn't recover the 1.5–4.4 s speech under music and wasn't better on clear speech. Use it as a second
   opinion on noisy windows, and log here whenever it helps or doesn't.
   2026-12-19 2nd samplevideo: **helped**: it turned a garbled window ("What the fuck are you doing?"/Indonesian) into the real line "Yeah, they have other costumes too".
   2026-12-19 3rd samplevideo: **did not help**: on clear, loud speech it changed real words ("transformation" → "confirmation", "Change!" → "Sheesh!"). Plain mix kept.
3. Already in use: per-window transcription, English first, plain audio, `-mc 0`, lip-sync windows.

