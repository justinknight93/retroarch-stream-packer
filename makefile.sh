#!/bin/bash

URL="http://api.toonamiaftermath.com:3000/est/playlist.m3u8"
LIMIT=$((10 * 1024 * 1024 * 1024)) # 10 GiB
OUT="output.mkv"
rm -f "$OUT"
ffmpeg -i "$URL" -c copy $OUT &
PID=$!

while kill -0 "$PID" 2>/dev/null; do
    if [ -f output.mkv ]; then
        SIZE=$(stat -c%s output.mkv)
        if [ "$SIZE" -ge "$LIMIT" ]; then
            echo "10 GB reached, stopping FFmpeg..."
            kill -INT "$PID"   # Gracefully stops and finalizes the MKV
            wait "$PID"
            break
        fi
    fi
    sleep 2
done
