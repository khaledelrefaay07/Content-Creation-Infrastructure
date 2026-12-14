#!/usr/bin/env bash
# تحويل الصوت لنص مع توقيت لكل مقطع -> ملف srt
# الاستخدام: bash Audio/transcribe.sh voice.wav out.srt [ar] [large-v3]
set -euo pipefail

IN="${1:?Usage: transcribe.sh <audio> <out.srt> [lang] [model]}"
OUT="${2:?Usage: transcribe.sh <audio> <out.srt> [lang] [model]}"
LANG_CODE="${3:-ar}"
MODEL="${4:-large-v3}"

python3 - "$IN" "$OUT" "$LANG_CODE" "$MODEL" <<'PY'
import sys
from faster_whisper import WhisperModel

audio, out, lang, model_size = sys.argv[1:5]
model = WhisperModel(model_size, device="auto", compute_type="int8")
segments, info = model.transcribe(
    audio, language=lang, vad_filter=True, word_timestamps=True,
    beam_size=5, condition_on_previous_text=False,
)

def ts(t: float) -> str:
    h, rem = divmod(t, 3600)
    m, s = divmod(rem, 60)
    return f"{int(h):02d}:{int(m):02d}:{int(s):02d},{int((s - int(s)) * 1000):03d}"

count = 0
with open(out, "w", encoding="utf-8") as f:
    for i, seg in enumerate(segments, 1):
        text = seg.text.strip()
        if not text:
            continue
        f.write(f"{i}\n{ts(seg.start)} --> {ts(seg.end)}\n{text}\n\n")
        count += 1
print(f"خلص: {count} مقطع -> {out}")
PY
