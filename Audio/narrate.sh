#!/usr/bin/env bash
# التعليق الصوتي: نص عربي -> ملف صوت
# الاستخدام: bash Audio/narrate.sh script.txt out.wav [voice]
# الصوت الافتراضي: ar_JO-kareem-medium
set -euo pipefail

IN="${1:?Usage: narrate.sh <script.txt> <out.wav> [voice]}"
OUT="${2:?Usage: narrate.sh <script.txt> <out.wav> [voice]}"
VOICE="${3:-ar_JO-kareem-medium}"

if ! command -v piper >/dev/null 2>&1; then
  echo "piper مش مثبت. التثبيت:  pip install piper-tts"
  echo "وتنزيل صوت عربي:  python -m piper.download_voices ${VOICE}"
  exit 1
fi

# 1) تحويل النص لصوت
piper --model "$VOICE" --output_file "$OUT" < "$IN"

# 2) توحيد مستوى الصوت على معيار يوتيوب (-16 LUFS)
ffmpeg -y -hide_banner -loglevel error -i "$OUT" \
  -af "loudnorm=I=-16:TP=-1.5:LRA=11" \
  -ar 48000 -ac 1 "${OUT%.wav}-norm.wav"

echo "خلص: ${OUT%.wav}-norm.wav"
