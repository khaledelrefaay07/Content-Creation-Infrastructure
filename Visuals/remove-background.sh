#!/usr/bin/env bash
# شيل خلفية كل الصور في مجلد
# الاستخدام: bash Visuals/remove-background.sh <folder_in> <folder_out>
set -euo pipefail

IN="${1:?Usage: remove-background.sh <in_dir> <out_dir>}"
OUT="${2:?Usage: remove-background.sh <in_dir> <out_dir>}"
mkdir -p "$OUT"

command -v rembg >/dev/null 2>&1 || { echo "rembg مش مثبت:  pip install rembg"; exit 1; }

count=0
for f in "$IN"/*.{jpg,jpeg,png,webp}; do
  [ -e "$f" ] || continue
  name="$(basename "${f%.*}")"
  rembg i "$f" "$OUT/$name.png"
  count=$((count+1))
done
echo "خلص: $count صورة -> $OUT"
