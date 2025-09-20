#!/bin/bash

echo "🎬 Starting MediaMTX Demo Stream..."

# Create a colorful test pattern with moving text for 5 minutes
ffmpeg -re \
    -f lavfi -i "testsrc=size=1280x720:rate=30:duration=300" \
    -f lavfi -i "sine=frequency=1000:duration=300" \
    -vf "drawtext=fontfile=/System/Library/Fonts/Arial.ttf:text='MediaMTX Game Stream Demo - %{localtime}':fontsize=30:fontcolor=white:x=10:y=10" \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -c:a aac \
    -f rtsp rtsp://localhost:8554/gamestream

echo "🎬 Demo stream completed!"