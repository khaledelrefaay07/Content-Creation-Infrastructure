#!/usr/bin/env bash
# تنقية تعليق صوتي: قطع الترددات الواطية، تقليل الضجيج، ضغط خفيف، وتوحيد المستوى
# الاستخدام: bash Audio/clean-audio.sh raw.wav clean.wav
set -euo pipefail

IN="${1:?Usage: clean-audio.sh <in.wav> <out.wav>}"
OUT="${2:-clean.wav}"

ffmpeg -y -hide_banner -loglevel error -i "$IN" -af "\
highpass=f=85,\
lowpass=f=13000,\
afftdn=nf=-25,\
acompressor=threshold=-18dB:ratio=3:attack=10:release=200,\
loudnorm=I=-16:TP=-1.5:LRA=11" \
  -ar 48000 -ac 1 "$OUT"

echo "خلص: $OUT"
