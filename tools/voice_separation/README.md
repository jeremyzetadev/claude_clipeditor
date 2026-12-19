# AI voice separation (Demucs)

Pulls the voice out of a clip's mixed audio (game + streamer mic), for `clip-subtitler` to transcribe.

## Where things are
- Script (in the repo): `tools/voice_separation/separate.sh <video or audio> <output dir>`
- Python venv + models (NOT in the repo, about 6 GB): `~/voice_separation/` on WSL
  - `.venv/`: Python 3.12 venv with torch, torchaudio, demucs 4.1, soundfile
  - `models/`: Demucs model cache (`TORCH_HOME`), downloaded on first run (`htdemucs_ft`)
  - `tmp/`: scratch, cleaned after each run

## Install (on a new PC)
```bash
mkdir -p ~/voice_separation && cd ~/voice_separation
python3 -m venv .venv
.venv/bin/pip install --upgrade pip
.venv/bin/pip install torch torchaudio
.venv/bin/pip install demucs soundfile
```
It uses Shotcut's bundled `ffmpeg.exe` (`/mnt/c/Program Files/Shotcut/ffmpeg.exe`) to read and write the audio.

## Output
`mix.wav`, `vocals.wav`, `no_vocals.wav`, and `vocals_16k.wav` (16 kHz mono for whisper-cli).

## Status (2026-12-19)
- Runs on the CPU: about 1 min for a 10 s clip including the first model download (about 15 s after that). torch can't see the
  RTX 3070 from WSL (`cuda False`); fixing that is optional.
- Tested on samplevideo: the separated voice did **not** recover the speech buried under the intro music (1.5–4.4 s gave only
  "Thank you."/junk), and on clear speech it was no better than plain audio ("light magician", "meat"). So it's an
  **optional second opinion** in clip-subtitler, not the default. Re-test on noisier clips with steady game sound.
