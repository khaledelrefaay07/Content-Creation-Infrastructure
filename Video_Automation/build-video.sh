#!/usr/bin/env bash
# تركيب فيديو من مجلد صور + تعليق صوتي
# الاستخدام: bash Video_Automation/build-video.sh <images_dir> <voice.wav> <out.mp4> [subs.srt]
set -euo pipefail

IMG_DIR="${1:?Usage: build-video.sh <images_dir> <voice.wav> <out.mp4> [subs.srt]}"
VOICE="${2:?Usage: build-video.sh <images_dir> <voice.wav> <out.mp4> [subs.srt]}"
OUT="${3:-out.mp4}"
SUBS="${4:-}"

FPS=30
W=1920
H=1080

mapfile -t IMGS < <(find "$IMG_DIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) | sort)
N=${#IMGS[@]}
[ "$N" -gt 0 ] || { echo "مفيش صور في $IMG_DIR"; exit 1; }

DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$VOICE")
PER=$(python3 -c "print(round(max(2.5, float('$DUR')/$N), 3))")
FRAMES=$(python3 -c "print(int(round($PER*$FPS)))")

inputs=()
graph=""
concat=""
for i in "${!IMGS[@]}"; do
  inputs+=(-i "${IMGS[$i]}")
  graph+="[$i:v]scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,"
  graph+="zoompan=z='min(zoom+0.0008,1.12)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=$FRAMES:s=${W}x${H}:fps=$FPS,"
  graph+="setsar=1[v$i];"
  concat+="[v$i]"
done
graph+="${concat}concat=n=$N:v=1:a=0[vall]"

ffmpeg -y -hide_banner -loglevel warning "${inputs[@]}" -i "$VOICE" \
  -filter_complex "$graph" \
  -map "[vall]" -map "$N:a" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -af "loudnorm=I=-14:TP=-1.0:LRA=11" -c:a aac -b:a 192k \
  -shortest -movflags +faststart "$OUT"

echo "خلص الفيديو: $OUT"

if [ -n "$SUBS" ] && [ -f "$SUBS" ]; then
  bash "$(dirname "$0")/burn-subtitles.sh" "$OUT" "$SUBS" "${OUT%.mp4}-sub.mp4"
fi
