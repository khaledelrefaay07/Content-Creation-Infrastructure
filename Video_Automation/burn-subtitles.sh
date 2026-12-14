#!/usr/bin/env bash
# حرق الترجمة العربية على الفيديو
# الاستخدام: bash Video_Automation/burn-subtitles.sh <in.mp4> <subs.srt> [out.mp4]
set -euo pipefail

IN="${1:?Usage: burn-subtitles.sh <in.mp4> <subs.srt> [out.mp4]}"
SUBS="${2:?Usage: burn-subtitles.sh <in.mp4> <subs.srt> [out.mp4]}"
OUT="${3:-${IN%.mp4}-sub.mp4}"
FONT="${FONT_NAME:-Noto Naskh Arabic}"

ffmpeg -y -hide_banner -loglevel warning -i "$IN" \
  -vf "subtitles=${SUBS}:force_style='FontName=${FONT},FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=1,Alignment=2,MarginV=60'" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -c:a copy "$OUT"

echo "خلص: $OUT"
