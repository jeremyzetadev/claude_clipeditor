#!/usr/bin/env bash
# Pull the voice out of a clip's audio with Demucs (AI source separation).
# Usage: separate.sh <video or audio file (WSL or Windows path)> <output dir (WSL or Windows path)>
# Writes into <output dir>:
#   mix.wav          the original audio (44.1 kHz stereo)
#   vocals.wav       the separated voice stem (streamer + any game voices; music and effects removed)
#   no_vocals.wav    everything else (music, effects)
#   vocals_16k.wav   the voice stem as 16 kHz mono, ready for whisper-cli
# Install (once): see README.md in this folder. The venv and models live in ~/voice_separation (WSL), not in the repo.
set -euo pipefail
IN="$1"; OUT="$2"
VS="${VOICE_SEP_HOME:-$HOME/voice_separation}"
MODEL="${DEMUCS_MODEL:-htdemucs_ft}"
FFMPEG="/mnt/c/Program Files/Shotcut/ffmpeg.exe"
case "$IN"  in [A-Za-z]:*) IN="$(wslpath -u "$IN")";; esac
case "$OUT" in [A-Za-z]:*) OUT="$(wslpath -u "$OUT")";; esac
mkdir -p "$OUT"
[ -x "$VS/.venv/bin/python" ] || { echo "Demucs venv not found at $VS/.venv (see tools/voice_separation/README.md)" >&2; exit 1; }
export TORCH_HOME="$VS/models"
TMP="$VS/tmp/$$"; mkdir -p "$TMP"; trap 'rm -rf "$TMP"' EXIT
"$FFMPEG" -v error -y -i "$(wslpath -m "$IN")" -vn -ac 2 -ar 44100 "$(wslpath -m "$TMP")/mix.wav"
"$VS/.venv/bin/python" -m demucs --two-stems=vocals -n "$MODEL" -o "$TMP/sep" "$TMP/mix.wav" >&2
cp "$TMP/mix.wav" "$OUT/mix.wav"
cp "$TMP/sep/$MODEL/mix/vocals.wav" "$OUT/vocals.wav"
cp "$TMP/sep/$MODEL/mix/no_vocals.wav" "$OUT/no_vocals.wav"
"$FFMPEG" -v error -y -i "$(wslpath -m "$OUT")/vocals.wav" -ac 1 -ar 16000 "$(wslpath -m "$OUT")/vocals_16k.wav"
echo "OK: $OUT/vocals_16k.wav"
