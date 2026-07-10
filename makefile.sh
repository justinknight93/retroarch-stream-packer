#!/bin/bash

URL="http://api.toonamiaftermath.com:3000/est/playlist.m3u8"
LIMIT=$((10 * 1024 * 1024 * 1024)) # 10 GiB
OUT="output.mkv"
# Leave empty ("") to keep the original resolution.
OUTPUT_RESOLUTION="1024x768"

rm -f "$OUT"

if [ -z "$OUTPUT_RESOLUTION" ]; then
    # No scaling
    ffmpeg -i "$URL" -c copy "$OUT" &
else
    WIDTH="${OUTPUT_RESOLUTION%x*}"
    HEIGHT="${OUTPUT_RESOLUTION#*x}"

    ffmpeg -i "$URL" \
        -vf "scale=${WIDTH}:${HEIGHT}:force_original_aspect_ratio=decrease,pad=${WIDTH}:${HEIGHT}:(ow-iw)/2:(oh-ih)/2" \
        -c:v libx264 \
        -preset veryfast \
        -crf 18 \
        -c:a copy \
        "$OUT" &
fi

PID=$!

while kill -0 "$PID" 2>/dev/null; do
    if [ -f "$OUT" ]; then
        SIZE=$(stat -c%s "$OUT")
        if [ "$SIZE" -ge "$LIMIT" ]; then
            echo "10 GB reached, stopping FFmpeg..."
            kill -INT "$PID"
            wait "$PID"
            break
        fi
    fi
    sleep 2
done