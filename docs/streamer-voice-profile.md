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
- "cinematic" (new samplevideo1, 2026-12-24, 2.04-2.50 s, cutscene start): identical on every pass (en/tl/auto).
- "is this a teleport device?" (same clip, 11.24-12.12 s, said very fast, about 0.9 s, magic-circle cutscene): **unconfirmed, likely.** Heard by whole-clip `tl` on the mix
  and whole-clip `en` on the Demucs stem; whole-clip `en` on the mix gave "This is a teleporter device". Tight windows garbled it: "I don't know if that's the only place in the country",
  "Is this the end of your country?", "This is a title for the device", "sa isa talaga po ito yung paris" (tl).
- "oh, she could become a bird" (new samplevideo3, 2026-12-24, 1.64-4.0 s, Blackbird scene): **"could" is likely, unconfirmed.** "she could become a bird" on 4 passes (whole-clip stem en + tl, stem window en,
  mix 0-5 s en); "she became a" / "she become a" on the others; the tight mix window garbled it ("I forgot to pick up a bird", auto gave Indonesian). "bird" is solid.
- "she's a crow" (same clip, 14.0-14.6 s): "crow" on 8 of 9 passes, "girl" once (tl, tight mix window).
- "it's haunted" (new samplevideo4, 2026-12-24, 3.5-4.1 s): identical on every pass. He **finishes the character's unfinished line** as a joke ("This place... ugh." -> "it's haunted").
- "it's trap!" (same clip, 14.5-14.9 s, finishing "This must be what they call..."): **"trap" is likely, unconfirmed.** Passes: "Strap!" (whole clip en + tl, mix and stem; tl windows),
  "It's Thrat!" (en + auto, tight mix window), "Slap!" (en, stem and wide windows). The sound is a faint click, "s", a stop gap, then "tr...", with no "a" heard, so "a" was not added.
- "they are burning someone, who's that bird?" (new samplevideo5, 2026-12-24, 0.56-2.36 s, villagers with torches, a figure at a tree): "they are burning someone" is solid.
  **"who's that bird" is likely, unconfirmed**: 8 of 8 passes with the full sentence agree (whole clip + 0-2.9 window, mix and stem, en/tl/auto), but cuts of only the tail gave "Is that really?" (en, tl) and
  "So that's brilliant." (en, tl), and no bird is visible on screen.
- "Fadia" (new samplevideo6, 2026-12-24, 0.7-1.2 s, "shit, it's Fadia, right?"): a character of this story game (Neverness to Everness). **Likely, unconfirmed.** Whisper hears "Padilla" (en, stem) /
  "Spadia" (tl, auto). Chosen because the chained woman on screen (lavender hair with gold strands, pink eyes, thin glasses) matches her published description.
- "masochist" (same clip, 5.8-6.5 s, stretched "ma-so-kist"): **likely, unconfirmed.** No pass wrote it: "Mass of kiss-" / "Mass of his-" (en), "Masok is..." / "Masok isa" (tl, auto). Fits the grinning character in chains.
- "Fadia" / "masochist" again (new samplevideo7, 2026-12-24, 7.88-8.36 s and 10.36-11.2 s, boss fight): **still likely, unconfirmed.** "Fadia" came out as "Adia" / "Pag-iya" / "Oh yeah" / "I need ya" / "Aduh iya",
  "masochist" as "Massacis" / "Masakis" / "Masok is" / "mass of peace" / "Masuk, please". The spectrograms of both words closely resemble the samplevideo6 ones, so he likely says the same two words.
- "masochist" (new samplevideo9, 2026-12-24, 14.70-15.36 s, said about Fadia): **now well supported** (not yet confirmed by the user). The tight 14.4-15.6 mix window in `en` wrote "Masochist." outright, `tl` / `auto` gave
  "masokis" / "Masukis" / "Masok isposh", and the spectrogram matches the samplevideo6 and 7 ones. He says it "ma-so-kis(t)". "Fadia" is a real character name in this game: the samplevideo9 dialogue box shows it.
- "Inquisitor?" (same clip, 0.82-1.50 s): clear on all whole-clip passes; the tight mix window garbled it ("Pink whisper?", "Pinky spot?"). It's the boss name on screen.
- "NPC BOSS" (new samplevideo8, 2026-12-24, 0.40-1.25 s, said very fast, sword-vs-boss cutscene): **confirmed by the user 2026-12-24**; no pass wrote it. Whisper heard "Hindi siya pa." / "Hindi siya pa mas..." /
  "Humpi siya pa." (tl), "I'm busy, but..." / "I don't think so." / "I don't know." (en), "C'est pas mal." (auto), and on slowed audio "Invisible" / "Invisibar" / "Invisibong" / "Ang pisipan".
  Lesson: "N-P-C" spoken fast comes out as "...n-pi-si..." ("hindi siya", "invisi-", "-pisi-"), so try spelled-out gaming abbreviations when a fast line gives that sound.
- "getting removed" / "it's unalive!" (new samplevideo10, 2026-12-24, 3.20-4.0 s and 5.44-6.5 s, joking on Annie's line "You're so worried about being removed"): **"unalive" is well supported**
  ("It's unalive." on 10 of 10 passes of the 4.75-6.95 and 5.3-6.95 windows, mix and stem; the whole-clip passes shortened it to "Alive?" / "And alive."). **"getting removed" is likely, unconfirmed**: one pass wrote it
  (3.12-6.95 window, stem, en); the others gave "Get in the room" / "Gating rin (yun)". Chosen because he repeats the dialogue's word. He **picks up a word from the dialogue box** for a joke, so check garbled words against it.
- "she's a gossip" (new samplevideo11, 2026-12-24, 8.05-8.65 s, his comment on Abigail offering to trade secrets): identical on every pass that covers it (whole clip and windows, mix and stem, en/tl/auto).
- "everyone's acting out!" (new samplevideo12, 2026-12-24, 9.44-10.52 s, laughing at Abigail and the girls faking fits): "everyone's" and "out" are solid. **"acting" is likely, unconfirmed**: the mix windows gave
  "acting out" (4 passes) / "acting up" (1) / "opting out" (1); the stem and all whole-clip passes gave "opting out". Probably a Tagalog-style "akting" vowel; "acting out" is the reading that fits the scene.

- "it's my duty!" (new samplevideo13, 2026-12-24, 1.76-2.50 s, joking in the hero's voice during the "Senpai" character's vow line): "It's my duty." on every whole-clip and window pass in `en`/`tl` that covered it,
  except whole-clip `tl` on the mix, which dropped it. `auto` on the mix window translated it to Indonesian ("Itu tugas saya", same meaning).
- "episode 4?" (new samplevideo14, 2026-12-24, 12.28-13.2 s, right after "this episode?"): identical on 6 of 6 window passes; whole-clip passes swallowed it into the game VO.
- "favorite anime?" (same clip, 15.76-16.55 s, echoing the "Senpai" character's "This is your favorite anime."): **likely, unconfirmed.** Written by 3 mix passes (15.3-17.15 `tl`, 15.7-16.56 `en` + `auto`), and the
  spectrogram fits; the other passes returned the game VO running under it ("We were born at the witch's house") or junk ("Babies can't work", "Pwede ba?", "May pagtanib").
- "it's tragic" (new samplevideo15, 2026-12-24, 8.52-9.05 s, burning-crowd cutscene): identical on 6 of 6 window passes and both whole-clip `en` passes.
- "that's her form!" (new samplevideo17, 2026-12-24, 6.96-7.76 s, witches merging in a cutscene): **"her form" is likely, unconfirmed.** 4 of 4 passes of the 5.75-8.2 window (mix and stem, en + tl) gave it; the wider windows and
  the whole clip gave "that's helpful", a 6.68-8.2 cut gave "that's so cool". Chosen from the spectrogram ("her"-like vowel with a low third formant, then a long voiced "or" + m) and the scene.
- "Inquisitor" again (same clip, 14.7-15.4 s): whisper also wrote "infestor" (whole clip, mix) and "his own riches" (stem window).
- "game!" (new samplevideo18, 2026-12-24, 5.24-5.46 s, right after the boss's last hit, black screen): **likely, unconfirmed.** One 0.2 s syllable. The plain mix gave "Game." on 4 of 6 en/tl passes, the others "Sting!" / "Okay.";
  the stem gave "Dang" / "Gah!" / "Kaya..." / "Okay." / "I can't."; `auto` gave Vietnamese and Portuguese junk. Chosen because it fits the win ("game!" = game over).
- "school uniform?" (samplevideo1 of the second batch, 2026-12-24, 3.08-4.04 s, pitch rising like a question): identical on all 9 passes that heard speech (whole clip and window, mix and stem, en/tl/auto).
- "yes, the student one" (samplevideo3 of the second batch, 2026-12-24, 1.46-2.78 s, about a student outfit): identical on all 10 passes (whole clip and window, mix and stem).
- "can he... can he spin?" (samplevideo4 of the second batch, 2026-12-24, 8.64-9.05 s and 10.80-11.46 s, posing a male character in photo mode): **"he" is well supported** (9 of 12 passes that covered the full question;
  3 `tl` passes wrote "we"). The first "can he" alone in a 1.5 s cut came out as "You can..." (en) / "Ikinig." (tl): include the full question in the window.

- "shot!" (samplevideo5 of the second batch, 2026-12-24, 5.24-5.54 s, as he presses the photo-mode shutter after "alright!"): **likely, unconfirmed.** Two quick syllables; "shot" on the 7 passes that heard it with "alright", but the
  lead word differed ("that's a" / "let's get the" / "get the" / "the"), so only "shot!" is shown. Cut on its own it became "That's that." / "Ta-shot" / "Bye, chat."; the spectrogram shows a clear "sh".
- "oh, you could have the other pose" (same clip, 10.24-12.72 s, just after the photo-mode character changed pose): "the other" is solid, "could have" well supported. **"pose" is likely** (whisper: "pose" 2, "post" 7, "foes" 4+); chosen from the scene.
  "you" had the most passes ("you" 3, "we" 2, "he" 1).

- "hey, who's this girl?" (samplevideo6 of the second batch, 2026-12-24, 1.76-3.0 s, first look at a new character): **"who's this girl" is likely, unconfirmed** (both `en` passes of the 1.6-3.1 window, mix and stem; `tl` / `auto` garbled it as
  "Eh, mas nisigal" / "nasagaling", which has the same sounds). The lead word was "Hey" (1), "Okay" (2) or "Eh" (3); "hey" was chosen because there is no "k" gap in the sound.
- "she's a cool design" (same clip, 4.96-6.25 s): "cool design" on every pass; "she's a" on 3 `en` passes ("Ito, cool design" in `tl`). There is a loud syllable before "cool", so it could be "she's got a cool design" (no pass wrote it).
- "like a little princess" (same clip, 9.6-10.85 s): identical on all 6 window passes.

- "oh, it's a comic style!" (samplevideo7 of the second batch, 2026-12-24, 7.20-8.40 s, a drawn 2D band cutscene): "oh, it's a ... style" is solid. **"comic" is likely, unconfirmed**: 3 of 4 whole-clip passes wrote it (the other "god");
  every shorter cut gave "gun style" (5) or "gum style" (7), which don't fit the scene. The spectrogram supports "comic": a breathy "k" release at 7.65 s, a closed "m", then a click (final "k") just before the "s".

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
- New samplevideo2 (2026-12-24) 1.52-1.98 s: his voice (mid -13 to -23 dB, lips slightly parted), one syllable. Plain mix = "Hmm." (4 of 4 window passes),
  Demucs stem = "Truth." / "True, true." / "True." There is a 3-4 kHz noise burst at 1.52-1.65 s, then a low voiced sound to 1.98 s. Could be "hmm" or "true". Left out; ask the user.
- New samplevideo5 (2026-12-24) 0.12-0.24 s: one very short centred sound before his line, mouth closed. One tight `en` pass gave "Hm?", every wider pass ignored it. Left out.
- New samplevideo15 (2026-12-24) about 2.95-3.95 s: "That's what happened in ___" (burning-tree / witch cutscene). The start is solid; the ending is probably a name or title and is unresolved:
  "Sintano, Magdalena" / "Sintano, Magdal" (stem), "Fintano, magiging talagang" (mix, tl), "Sinti Anong, my good friend" / "Cindano Magital" (whole clip). Two web searches found no match. Left out; ask the user.
- New samplevideo18 (2026-12-24) 6.60-7.20 s: a faint centred sound (-28 to -40 dB, gap up to 40 dB), mouth closed until about 7.2 s, then parted to 7.5 s. "I don't know." on the `en` window (mix and stem), "Thank you for watching!" (tl),
  nothing on the whole-clip passes. Could be a mumble or a game sound. Left out; ask the user.

- Samplevideo5 of the second batch (2026-12-24) 13.90-14.28 s and 16.24-16.44 s: two soft low "huh" / "hm" sounds (-28 to -32 dB, gap 22-27 dB; "Huh." on every window pass), mouth almost closed. Could be him or the
  photo-mode character's voice. Left out; ask the user.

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
- 2026-12-24 samplevideo1 (new video under the same file name: witch cutscene, 12.96 s): 4 cues (cinematic! / is this a / teleport / device?). For a very fast line, the short windows
  were worse than the **whole-clip** passes, so run whole-clip `en` + `tl` on mix and stem as candidates and check them against the scene and the syllable bursts. Demucs helped a little (its whole-clip
  `en` pass agreed with `tl` on the mix). Dropped: gasp/effort sounds at 3.7-4.0 and 6.3-7.0 s (mouth closed). His speech: -16 to -20 dB, gap 15-37 dB. No speech before 2.0 s. No WAV boost needed.
- 2026-12-24 samplevideo2 (new video under the same file name: chain/magic-circle cutscene, 13.24 s): 2 cues (oh, it's a / pact!), 10.52-12.00 s. No game VO found in the passes.
  The last word is **unconfirmed**: passes gave "bat" (en, mix + one stem window), "pack" (en, stem), "sapat" / "isa pa" (tl); no pass wrote "pact". Chosen from the scene (chains binding two hands),
  the unvoiced gap before the word (p, not b) and a second release at 11.32 s. Web searches did not settle it. Lip-sync lagged his audio by about 0.15-0.2 s. The 1.52 s syllable was left out, so there is no hook cue.
- 2026-12-24 samplevideo3 (new video under the same file name: Blackbird lands and turns into a woman, 16.44 s): 6 cues (oh, / she could / become a / bird / she's a / crow), 1.64-14.96 s; "oh," is the hook.
  Dropped as game VO: "I'm here, Appraiser." (0-0.9 s) and "Sorry about that. Once I stepped out of the house..." (13.0-13.7, 14.9-16.0 s): dialogue box word for word, mouth closed, -33 to -40 dB vs his -14 to -25 dB.
  Demucs **helped**: the stem gave the same line on whole clip and window where the mix window garbled. A 1.9 s cut ending mid-sentence was useless in all 3 languages: keep the full sentence in the window.
  Lip-sync lagged his audio by about 0.1-0.2 s. Web search did not help with "crow"/"girl".
- 2026-12-24 samplevideo4 (new video under the same file name: Blackbird headache scene, 16.6 s): 3 cues (it's / haunted / it's trap!), 3.40-15.12 s. Dropped as game VO, all matching the dialogue
  box with his mouth closed: "I got a headache. This place... ugh" (0.2-2.7 s), "Is it bad? You can lean on me for a bit." ("Senpai" character, about 6.5-9.9 s), "I knew it. This must be what they call..." (10.4-13.6 s).
  Loudness and gap separated them clearly: him -12 to -28 dB, gap 22-41 dB; VO -32 to -41 dB, gap 8-21 dB. No line from him in the first 2 s, so no hook cue. Demucs gave no better words. Web search did not settle "trap".
- 2026-12-24 samplevideo5 (new video under the same file name: torch crowd / burning cutscene, 11.16 s): 5 cues (they are / burning / someone / who's that / bird?), 0.56-2.80 s; "they are" is the hook.
  No game VO words found; 2.4-11.16 s is music/effects with his mouth closed (no words on any pass, "♪ ♪" on the 6.8-11.15 window). His speech: -15 to -22 dB, gap 30-60 dB. Demucs gave the same words as the mix;
  its 20 ms loudness placed the chunks. Cuts of 1 s or less garbled the end of the sentence again: keep the full sentence. Web searches did not settle "bird".
- 2026-12-24 samplevideo6 (new video under the same file name: Fadia in chains, 7.08 s): 5 cues (shit, / it's Fadia, / right? / *laughs* / masochist!), 0.08-6.80 s; "shit," is the hook (heard by the 3 whole-clip mix passes,
  dropped by the stem and the 0-2.0 window). His laugh at 4.04-5.12 s is four regular breathy bursts with the mouth open and eyes shut; short windows misread it as "What's that?" / "What the...", so look at the spectrogram
  before trusting words there. Dropped: the character's soft gasps (2.7-4.0 s and 6.7-7.0 s, about -29 dB vs his -8 to -20 dB, mouth closed). Demucs gave no better words but a clean spectrogram for chunk edges.
  When every pass gives a near-word, say it aloud and check the game's character names.
- 2026-12-24 samplevideo7 (new video under the same file name: Inquisitor boss fight, 15.76 s): 3 cues (Inquisitor? / Fadia / masochist!), 0.80-11.28 s; "Inquisitor?" is the hook. His speech: -11 to -22 dB, gap 19-30 dB.
  Dropped: the boss's voiced line (about 2.4-7 s, "...the Devil's work", matches the dialogue box, -20 to -28 dB, gap 8-22 dB) and combat shouts after 11.2 s ("Let me teach you.", mouth closed). His mouth hangs open
  6.5-7.6 s with no audible speech, so an open mouth alone isn't speech. The whole-clip stem pass looped ("He's in the bush."). Comparing a word's spectrogram with an earlier clip's helped with garbled repeat words.
- 2026-12-24 samplevideo8 (new video under the same file name: sword-vs-boss cutscene, 16.6 s): 1 cue (NPC BOSS), 0.40-1.60 s, the hook. His only line (0.40-1.25 s) stayed unresolved after about 20 passes; the user supplied the words (see the vocabulary).
  1.3-16.6 s: mouth closed, music, effects and wordless game combat shouts (about 2.6, 7.7, 10.3, 13.0 s). Demucs gave a clean stem but no better words. Slowing the audio (`atempo` 0.65-0.85) changed the
  wording each time instead of settling it, so don't treat a slowed pass as proof.
- 2026-12-24 samplevideo9 (new video under the same file name: Fadia dialogue scene, 16.52 s): 2 cues (*laughs* / masochist!), 12.08-15.60 s. No hook cue: his mouth is closed and only game VO plays until 11.5 s.
  Dropped as game VO, matching the dialogue box: Fadia 0-7.3 s, "Senpai" character 8.0-11.1 s and 11.6-16.5 s (-31 to -40 dB; his -10 to -29 dB). The last VO line runs under his voice, so windows there return the VO
  instead of him: cut tight to his bursts. The laugh (12.10, 12.36 breathy, then 13.12-13.66 "ha" bursts falling in pitch, mouth open, eyes narrowing) is **likely, unconfirmed**: passes invented different words for it
  ("Habi-gita", "I'll be good", "I'll make it"). Demucs gave no better words but clean loudness for the edges.
- 2026-12-24 samplevideo10 (new video under the same file name: Annie dialogue scene, 7.24 s): 5 cues (getting / removed / *laughs* / it's / unalive!), 3.20-6.60 s. No hook cue: mouth closed and only game VO in the first 2 s.
  Dropped as game VO: Annie's line (0-1.35 s and 2.25 to about 4.45 s, running under his voice) and the start of the next character's line (6.95 s on): -30 to -40 dB vs his -9 to -20 dB. The laugh (4.44-5.08 s: a quick double burst,
  then a breath, smirk then open mouth) is **likely, unconfirmed**: no pass tagged it, and that window alone gave only junk. A window starting in the pause between his two phrases fixed the second one.
- 2026-12-24 samplevideo11 (new video under the same file name: Abigail trades secrets, 10.84 s): 2 cues (she's a / gossip), 8.00-9.04 s. No hook cue: mouth closed and only game VO in the first 2 s.
  Dropped as game VO, matching the dialogue box: "Senpai" character 0-0.7 s and 8.9 s on, Abigail's giggle and line 1.0-4.8 s (her "(*Giggles*)" is hers, not a `*laughs*` cue), Blackbird 4.9-7.9 s; -30 to -40 dB, gap 15-24 dB,
  vs his -13 to -27 dB, gap 30-65 dB. His mouth also opened at 6.4-7.2 s (only a 0.1 s mic pop at 6.6 s) and 10.0-10.8 s (no audible speech of his). Demucs gave the same words as the mix.
  Whole-clip passes blended two game lines ("If you tell the appraiser") where the dialogue was skipped.
- 2026-12-24 samplevideo12 (new video under the same file name: Abigail and the girls scream "Save me!", 12.4 s): 3 cues (*laughs* / everyone's / acting out!), 8.12-10.76 s. No hook cue: only game VO in the first 2 s.
  Dropped as game VO, matching the dialogue box: Victor (about 1.2-2.8 s), Abigail (3.6-5.4 s), Girls (5.9 s on); -31 to -41 dB, gap 5-15 dB, vs his -13 to -29 dB, gap 16-38 dB. His mouth hung open and still 1.4-7.4 s
  with no speech of his. The laugh (breath at 8.15, bursts at 8.74, 8.96, 9.26 s, smiling) was tagged "*laughter*" / "hihihi" on the 7.6-9.4 window; whole-clip passes ignored it. Demucs was worse on the disputed word.
  Web search did not settle "acting"/"opting".

- 2026-12-24 samplevideo13 (new video under the same file name: "Senpai" character's vow about Blackbird, 6.84 s): 2 cues (it's my / duty!), 1.76-2.84 s; "it's my" is the hook. He speaks in the pause between two game lines.
  Dropped as game VO, matching the dialogue box with his mouth closed: "I'd keep Blackbird safe" (0-1.4 s), "I'm not leaving until the commission is complete" (2.64-4.5 s), "I have to bring Blackbird home" (5.0-6.5 s);
  about -31 to -40 dB, gap 8-19 dB, vs his -16 to -25 dB, gap 17-29 dB. His line isn't in the dialogue box, so a phrase in character style can still be his: check box, mouth and loudness. Demucs gave the same words.
- 2026-12-24 samplevideo14 (new video under the same file name: Merula and the crystal-ball anime, 18.24 s): 5 cues (this / episode? / episode 4? / favorite / anime?), 11.40-17.00 s. No hook cue: mouth closed and only game VO until 11 s.
  Dropped as game VO, matching the dialogue box: Merula (0-3 s, 4.9-11.1 s) and the "Senpai" character (13.4-15.1 s and about 15.9 s on); -32 to -40 dB, gap 7-20 dB, vs his -11 to -28 dB, gap 18-37 dB.
  He **echoes the dialogue's words as a question**, so his line can match the box: loudness and mouth decide. His mouth hung open 14-15.6 s and 17-18.2 s with no speech of his. Demucs was worse on the VO-overlapped line.
- 2026-12-24 samplevideo15 (new video under the same file name: burning crowd, a bird turns into a witch, 24.76 s): 3 cues (that's what / happened / it's tragic), 2.00-9.40 s. No hook cue: his first sound is at about 2.0 s.
  Dropped as game VO, matching the on-screen subtitle: the witch's "I will help you... quell all the madness." (18.0-20.2 s and 22.7-23.9 s). His mouth hung open and still 17.6-19.2 s (head tilted down), so lip-sync misled there;
  **pitch** helped: his lines run about 125-180 Hz, hers mostly 160-245 Hz, and hers were about 10 dB quieter. Whole-clip `tl` returned only the game line. Cutting just the unclear tail garbled it further.
- 2026-12-24 samplevideo16 (new video under the same file name: witch / burning-tree cutscene, 10.44 s): **0 cues, he doesn't speak or laugh.** Dropped as game VO, all matching the on-screen subtitle with his mouth closed:
  "(I will use my way to) make our wish come true" (0-1.4 s), "and end our pain" (2.4-3.7 s), "Merula," (9.0-9.6 s; whisper wrote "Barola" / "Gorilla" / "The ruler" / "Urola"). -25 to -36 dB, gap 8-21 dB, pitch about 165-260 Hz
  (above his usual 125-180 Hz). The Demucs stem was near silent everywhere else, which quickly confirmed there was no line of his.
- 2026-12-24 samplevideo17 (new video under the same file name: unburning-witches cutscene, 16.72 s): 9 cues (or did they / combine? / oh, they / combine! / oh, that's / her form! / okay, we / fight the / Inquisitor!), 1.48-15.80 s;
  "or did they" is the hook. The lead word is "or" (stem and whole-clip passes) or "Oh" (mix window). Dropped as game VO: "we are" (10.56-11.3 s, matches the on-screen subtitle, mouth closed, -24 to -31 dB, gap 4-11 dB) vs his
  -13 to -25 dB, gap 10-22 dB. Demucs was near silent between lines (good for finding windows) but garbled the last line on its own window ("He is fighting for his own riches"); the mix window and all whole-clip passes had it.
- 2026-12-24 samplevideo18 (new video under the same file name: Fallen Inquisitor fight, then the sunrise cutscene, 23.68 s): 2 cues (game! / oh!), 5.24-23.64 s. No hook cue: mouth closed and only a combat voice in the first 2 s.
  "oh!" (23.42 s to the end) is cut off by the end of the video; the stem's whole-clip "Oh, please." was invented. Dropped as game VO: "Rest. I'll take over." (0-1.4 s, mouth closed) and "The sunrise in Hethereau, what a sight to behold!"
  (19.8-21.8 s, matches the on-screen subtitle; whisper heard "is beautiful"). His -10 to -17 dB at the peaks, VO -27 to -42 dB; the VO's gap (up to 45 dB) was as wide as his, so gap alone did not separate them here.
- 2026-12-24 samplevideo1, **second batch** (new video under the same file name: clothes-shop cutscene, school uniform, then buried in clothes, 19.28 s): 3 cues (school / uniform? / *laughs*), 3.08-18.88 s. No hook cue: only faint character
  sounds in the first 2 s. The laugh (a "pfft" snort at 16.88-17.14, breathy bursts at 18.34-18.50 and 18.66-18.76) is **likely, unconfirmed**: the mix window gave "Pfft! Heh heh!" (en + tl), the stem only junk
  ("PLEASE SUBSCRIBE..."), whole-clip `en` tagged coughs and laughs all over the clip. The snort's mid/side gap **above 1.5 kHz** was 60-88 dB, like his "s" in "school", though the full-band gap was only 17-22 dB under loud music:
  check the gap per frequency band when music hides a breathy sound. Dropped as game voice: "Ta-da!" (4.3-5.0 s, pitch about 390 Hz, -30 dB, mouth closing to a smile) and wordless character sounds (0.2-0.4, 1.2, 6-11.7, 19.0-19.24 s).
  His mouth was open at 1.7-2.1 s with no audible speech. His speech: -10 to -26 dB, gap 36-56 dB.
- 2026-12-24 samplevideo2, **second batch** (new video under the same file name: clothes-shop outfit cutscene, three girls in school-style outfits, 14.16 s): 14 cues (oh okay / that's the / that's the / outfit / you get / now /
  they have / like school / outfit / okay / I think it's / always / the same / outfit), 3.24-14.12 s. Plain English, clear and loud; mix and stem agreed, except the final "same outfit" (6 passes), which the stem window alone heard as "same all of it" (en) / "same old thing" (tl). No hook cue: he is silent until 3.24 s, though his mouth hangs open
  0-3 s (open mouth alone is not proof of speech). He **restarts phrases** ("that's the... that's the outfit"): most passes collapse the repeat into one, so check the loudness bursts for it. "now" (8.04-8.65 s, soft) is
  **likely, unconfirmed** (5 passes wrote it, 4 of them on the stem; the others skipped it). Tight cuts garbled clear words again ("It's there, it's there", "Yeah, that would be nice"). Dropped as game voice: a character's "mm" (0.1-0.5 s, pitch about 480 Hz,
  -36 dB, gap 8-16 dB; whisper "Mmm." / "Eek!"). His speech: -8 to -30 dB, gap 17-49 dB.
- 2026-12-24 samplevideo3, **second batch** (new video under the same file name: male character walks out in a student uniform, 10.2 s): 3 cues (yes, / the student / one), 1.40-3.00 s; "yes," is the hook. Mix and stem agreed.
  Dropped as game voice: wordless throat-clearing at 6.5-8.1 s ("Uh, ahem." / "Uh, uh, uh"), just as the character raises his fist to his mouth; -26 to -43 dB vs his -18 to -28 dB. One burst had a 31 dB gap, so gap alone
  did not separate it. His mouth hung open and still from about 5.3 s to the end with no speech of his.
- 2026-12-24 samplevideo4, **second batch** (new video under the same file name: photo mode with a boy in a blue school blazer, 17.48 s): 6 cues (where's the / camera? / can he... / can he spin? / alright! / okay), 2.40-17.44 s. No hook cue:
  no voice before 2.4 s, though his mouth moves from about 0.25 s. No game voice lines or laughs found. He **restarts phrases** again ("can he... can he spin?"); 4 passes collapsed the repeat. Plain English; Demucs gave the same
  words and was near silent between his lines, so it was the quickest way to find the windows. His speech: -13 to -31 dB, gap 20-50 dB. "can he spin?" (12 characters) fits the safe zone (right edge about x 903).

- 2026-12-24 samplevideo5, **second batch** (new video under the same file name: group photo mode, 18.64 s): 7 cues (alright! / shot! / oh, / you could / have the / other / pose!), 3.68-13.00 s. No hook cue: no voice before 3.7 s, though his
  mouth hangs open 1.5-2.3 s. No clear laugh or voiced game dialogue. The loud peak (-8 dB) is the stretched "oh". Whole-clip `tl` / `auto` on the mix gave only "Thank you for watching!", so one junk whole-clip pass doesn't mean silence.
  Demucs was near silent between lines (good for windows and edges); its `tl` / `auto` passes garbled "you could have" into "hindi daw". His speech: -10 to -26 dB, gap 17-44 dB.

- 2026-12-24 samplevideo6, **second batch** (new video under the same file name: Klingsna's chocolate dialogue, 13.36 s): 8 cues (hey, / who's this / girl? / she's a / cool design / like a / little / princess), 1.76-11.20 s; "hey," is the hook.
  Dropped as game VO, matching the dialogue box: Klingsna 0.7-6.8 s and 7.4 s to the end, running under his voice; -32 to -45 dB, gap 10-33 dB, vs his -12 to -30 dB, gap 28-60+ dB. All 4 whole-clip passes returned **only the VO** and none of his
  three lines, so a clean whole-clip transcript of game dialogue doesn't mean he is silent: find his loudness jumps (15-20 dB) and cut tight to them. A wider window (1.2-3.3 s) let the VO change the ending ("what's this guy doing?").
  Mix and stem agreed on the main words.

- 2026-12-24 samplevideo7, **second batch** (new video under the same file name: band cutscene with guitars and drums, 24.52 s): 8 cues (okay, / event! / oh, it's a / comic style! / so what / will they / play / this time?), 0.12-16.80 s; "okay," is the hook.
  No singing, game voice or laugh found: the stem is near silent outside his three lines (0.12-1.0, 7.2-8.4, 14.36-16.6 s), and his mouth is closed there. The rest is instrumental music. Plain English; mix and stem agreed on lines 1 and 3.
  His speech: -11 to -28 dB, gap 15-38 dB. For a short unclear word, the whole-clip pass can beat the tight windows. Two web searches did not settle "comic".

## Upgrades to catch more of his voice (ranked)
1. **Record the mic on its own audio track** (the user will try this later; most originals now come from social media, mixed) (OBS: Settings → Output → Recording → Audio Track 2 = mic only). Then the subtitler
   transcribes the clean mic track and the game noise problem is gone. Best fix, and free.
2. **AI voice separation (Demucs): installed 2026-12-19**, `tools/voice_separation/separate.sh` (venv in `~/voice_separation`).
   Test on samplevideo: it didn't recover the 1.5–4.4 s speech under music and wasn't better on clear speech. Use it as a second
   opinion on noisy windows, and log here whenever it helps or doesn't.
   2026-12-19 2nd samplevideo: **helped**: it turned a garbled window ("What the fuck are you doing?"/Indonesian) into the real line "Yeah, they have other costumes too".
   2026-12-19 3rd samplevideo: **did not help**: on clear, loud speech it changed real words ("transformation" → "confirmation", "Change!" → "Sheesh!"). Plain mix kept.
3. Already in use: per-window transcription, English first, plain audio, `-mc 0`, lip-sync windows.

