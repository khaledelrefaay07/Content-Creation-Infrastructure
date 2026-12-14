#!/usr/bin/env bash
# تجهيز الصور لمقاس الفيديو (قص من النص، من غير تشويه)
# الاستخدام: bash Visuals/prepare-frames.sh <folder_in> <folder_out> [1920x1080]
set -euo pipefail

IN="${1:?Usage: prepare-frames.sh <in_dir> <out_dir> [WxH]}"
OUT="${2:?Usage: prepare-frames.sh <in_dir> <out_dir> [WxH]}"
SIZE="${3:-1920x1080}"
mkdir -p "$OUT"

python3 - "$IN" "$OUT" "$SIZE" <<'PY'
import sys, pathlib
from PIL import Image

src, dst, size = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = (int(x) for x in size.lower().split("x"))
done = 0
for p in sorted(pathlib.Path(src).iterdir()):
    if p.suffix.lower() not in {".jpg", ".jpeg", ".png", ".webp"}:
        continue
    im = Image.open(p).convert("RGB")
    scale = max(W / im.width, H / im.height)
    im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    left = (im.width - W) // 2
    top = (im.height - H) // 2
    im.crop((left, top, left + W, top + H)).save(pathlib.Path(dst) / f"{p.stem}.png")
    done += 1
print(f"خلص: {done} صورة بمقاس {W}x{H} -> {dst}")
PY
