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
8. melt renders a 2 s test (`in=0 out=49`) without errors, and the frames match `clip result reference.mp4`.

## Known discrepancies
- 2026-12-19: The profile is 1920x1080 with SAR 81/256 (that's how Shotcut stores 9:16). melt must render with
  `width=1080 height=1920`; without them the file comes out 1920x1080 with non-square pixels.
- 2026-12-19: Without `progressive=1`, melt + libx264 encodes interlaced.
- 2026-12-19: In a melt test without `width/height`, the subtitles didn't show; with `width=1080 height=1920` they did.
  Always render with width/height.
- 2026-12-19: **Confirmed with the reference pair:** `reference/template_up_down.mlt` does NOT reproduce
  `clip result reference.mp4` in melt. Its V2 crop (top 517, bottom 372, left 1455) shows the wrong area and leaves a black band.
  The result also has a `twitch.tv/senpaiplaysph` text overlay that's not in the template, and 1–3 word subtitle chunks.
  Fixed in `templates/up_down_calibrated.mlt`: crop top 696 / bottom 39 / left 1490 / right 35, V2 rect `-20 -10 1960 548 1`,
  a dynamictext watermark, and subtitle geometry y -23. V1 (gameplay) values were already right.
  Remaining small differences: the subtitle font in the result looks rounder and heavier than Verdana; the watermark font is close but not exact.
- 2026-12-19: The template's sound `resource` paths point to an old folder (`C:/Users/dime2/Documents/streaming/...`).
  Always repoint them to `reference/memesounds/`.
- Expected, not a problem: when Shotcut re-saves a file it adds or reorders properties (`meta.*`, `shotcut:hash`,
  `shotcut:projectAudioChannels`...). Only structural differences (tracks, filters, rects, in/out, text) matter.

## When the user opens a generated .mlt in Shotcut
- Ask what looked different (position, size, subtitles, audio, timing), and get the re-saved `.mlt` if they saved one.
- Diff it against ours (ignoring `meta.*`, hashes and property order), work out what Shotcut changed, then fix the agent or
  template rule and add an entry above.
