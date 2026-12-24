# Shotcut / MLT discrepancy log

We write the `.mlt` by hand (as text) and render it with `melt.exe`. Shotcut itself may read, show or export the
same file differently. This file is the running list of known differences. **Every agent reads it before working,
and adds a dated entry when it finds a new one.** The user adds entries after opening a generated `.mlt` in Shotcut.

## How to check a generated .mlt (the Shotcut compatibility checklist)
1. It parses as XML, the root is `<mlt LC_NUMERIC="C" ... producer="main_bin">`, and `main_bin` has `xml_retain` 1.
2. The main tractor has `<property name="shotcut">1</property>` (without it, Shotcut opens it as a clip, not a project).
3. Every track playlist has `shotcut:video` 1 (or `shotcut:audio` 1) and a `shotcut:name` (V1, V2, V3...).
4. Every filter Shotcut should show in its UI has its `shotcut:filter` id (`affineSizePosition`, `subtitles`, ...).
   The `crop` filter and `subtitle_feed` (`shotcut:hidden` 1) are as in the template.
5. Each video track above V1 has a `qtblend` transition and each track has a `mix` transition, with
   a_track/b_track matching the track order (as in the template).
6. Every `resource` is an absolute `C:/...` path that exists. Media changed from the template: remove the old
   `meta.*`, `shotcut:hash` and `shotcut:caption` lines (or update the caption) so Shotcut re-probes the new file.
7. In/out timecodes are `HH:MM:SS.mmm`, on whole 25 fps frames (40 ms steps), and nothing goes past the tractor `out`.
8. Audio: `filter_gain` (volume, audioGain) is on `chain0` with a computed `level`, and `filter_limiter` (ladspa.1913, audioLimiter,
   limit `1` = -9) is on the main tractor. The rendered audio peaks at ≤ -9 dBFS (≤ -8.5 after AAC).
9. melt renders a 2 s test (`in=0 out=49`) without errors, and the frames match `clip result reference.mp4`.

## Known discrepancies
- 2026-12-19: The profile is 1920x1080 with SAR 81/256 (that's how Shotcut stores 9:16). melt must render with
  `width=1080 height=1920`; without them the file comes out 1920x1080 with non-square pixels.
- 2026-12-19: Without `progressive=1`, melt + libx264 encodes interlaced.
- 2026-12-19: In a melt test without `width/height`, the subtitles didn't show; with `width=1080 height=1920` they did.
  Always render with width/height.
- 2026-12-19: **Confirmed with the reference pair:** `reference/template_up_down.mlt` does NOT reproduce
  `clip result reference.mp4` in melt. Its V2 crop (top 517, bottom 372) shows the wrong area and leaves a black band.
  The result also has a written `twitch.tv/senpaiplaysph` text that's not in the template, and 1–3 word subtitle chunks.
  Fixed in `templates/up_down_calibrated.mlt`: crop top 675 / bottom 0 / left 1455 / right 0, V2 rect `-10 -6 1940 535 1`,
  a dynamictext watermark (Verdana Bold 139, `#ffa400fd`, outline 8 `#ff1a0026`, geometry `0 348 1920 130 1`), and
  subtitle geometry y -23. V1 (gameplay) values were already right.
- 2026-12-19: Rendering with only `width=1080 height=1920` squeezes the picture horizontally (about 35 px black bars on each side).
  Add `sample_aspect_num=1 sample_aspect_den=1 display_aspect_num=9 display_aspect_den=16`. Calibrate only with these settings.
- 2026-12-19: For dynamictext, `weight` 700/900 on family `Verdana` did not render bold in melt; family `Verdana Bold` does.
- 2026-12-19: In the `subtitle` filter, `weight` 700 with family `Verdana` does render bold (unlike dynamictext, where you need the family
  `Verdana Bold`). Subtitle style made thicker on the user's request: Verdana 700, size 196, outline 11, `#ffe01000`.
- Remaining small difference: the result's subtitle font looks rounder, heavier and more orange-red than our Verdana subtitles.
- 2026-12-19: The template's sound `resource` paths point to an old folder (`C:/Users/dime2/Documents/streaming/...`).
  Always repoint them to `reference/memesounds/`.
- 2026-12-19: melt's `subtitle` filter does not show a cue whose end time is past the tractor `out`. In samplevideo_clip the
  last cue `00:00:09,560 --> 00:00:10,520` (tractor out 00:00:10.480, length 10.520) never rendered; changing the cue end to
  `00:00:10,480` made it show. Keep the last cue's end at or before the tractor `out` (not the clip length). (Found by clip-memer.)
- 2026-12-19: melt prints `[mp3float] Could not update timestamps for skipped/discarded samples.` for each mp3 sound on V3.
  Harmless: the render completes and the sounds play at the right times and levels (checked with ebur128 per window in
  samplevideo_clip). Ignore this warning for mp3 chains. (Found by clip-memer.)
- 2026-12-19: melt also prints `[mp3 @ ...] Estimating duration from bitrate, this may be inaccurate` for each mp3 chain on V3.
  Harmless: in samplevideo_clip (5 mp3 sounds) the audio render was full length (21.320 s) and each sound started and ended
  within 40 ms of its playlist position (checked on the sound-only difference track). Keep chain `length` from ffprobe, snapped down to 40 ms. (Found by clip-memer.)
- 2026-12-24: The Output limiter (-9 dBFS) lowers the loudness of peaky meme sounds, so they come out below the computed `level`
  (samplevideo1_clip: aimed at about -14.7 LUFS, rendered at -17.7 to -23.3). About 4 dB more gain only added 0.4 to 1.8 dB.
  Set the gain by comparing the rendered mix with the same render without V3; quiet, fast-decaying sounds need more gain than the formula. (Found by clip-memer.)
- Expected, not a problem: when Shotcut re-saves a file it adds or reorders properties (`meta.*`, `shotcut:hash`,
  `shotcut:projectAudioChannels`...). Only structural differences (tracks, filters, rects, in/out, text) matter.

## When the user opens a generated .mlt in Shotcut
- Ask what looked different (position, size, subtitles, audio, timing), and get the re-saved `.mlt` if they saved one.
- Diff it against ours (ignoring `meta.*`, hashes and property order), work out what Shotcut changed, then fix the agent or
  template rule and add an entry above.
- 2026-12-21: The originals are very quiet (samplevideo1–3: -32 to -36 LUFS, peaks -12 to -16 dBFS). Added a Gain filter on V1
  (`volume`, `level` = -17 - median 0.1 s peak) and Shotcut's Limiter (`ladspa.1913`, limit -9) on the main tractor. Tested in melt:
  samplevideo1–3 come out with a median 0.1 s peak of -17 dBFS and max -9.0 dBFS, meme sounds included. The bundled melt has
  `ladspa.1913`, so the Shotcut Limiter renders headless. Not yet checked by opening in Shotcut (the filter should show under Output).
- 2026-12-24: When the container duration is longer than the video stream (samplevideo7: format 15.786 s from the audio, video 15.767 s,
  last frame pts 15.750), rounding the format duration to 25 fps gives one frame too many and melt renders the last frame blank
  (watermark on transparent). Take the clip length from the video stream: its last frame (out) must start before the video ends.
  samplevideo7_clip: 394 frames, out 00:00:15.720. (Found by clip-creator.)
