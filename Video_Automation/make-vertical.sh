#!/usr/bin/env bash
# نسخة رأسية 1080x1920 للشورت والريلز وتيك توك، بخلفية مموّهة
# الاستخدام: bash Video_Automation/make-vertical.sh <in.mp4> [out.mp4]
set -euo pipefail

IN="${1:?Usage: make-vertical.sh <in.mp4> [out.mp4]}"
OUT="${2:-${IN%.mp4}-vertical.mp4}"

ffmpeg -y -hide_banner -loglevel warning -i "$IN" \
  -filter_complex "\
[0:v]split=2[bg][fg];\
[bg]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=24:4[b];\
[fg]scale=1080:-2[f];\
[b][f]overlay=(W-w)/2:(H-h)/2:shortest=1,setsar=1[v]" \
  -map "[v]" -map 0:a? -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -c:a copy "$OUT"

echo "خلص: $OUT"
