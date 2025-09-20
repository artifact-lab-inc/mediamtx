# 🎮 MediaMTX Game Streaming Examples

## Quick Start Commands

### 1. Test Video Stream (with FFmpeg)
```bash
# Generate test pattern and send to MediaMTX
ffmpeg -re -f lavfi -i testsrc=size=1280x720:rate=30 -f lavfi -i sine=frequency=1000 \
    -c:v libx264 -preset ultrafast -tune zerolatency -c:a aac \
    -f rtsp rtsp://localhost:8554/gametest

# View in browser: http://localhost:8889/gametest/
```

### 2. Screen Capture Stream
```bash
# macOS screen capture
ffmpeg -f avfoundation -i "1:0" -c:v libx264 -preset ultrafast \
    -tune zerolatency -c:a aac -f rtsp rtsp://localhost:8554/screen

# Windows screen capture  
ffmpeg -f gdigrab -i desktop -c:v libx264 -preset ultrafast \
    -tune zerolatency -f rtsp rtsp://localhost:8554/screen

# Linux screen capture
ffmpeg -f x11grab -i :0.0 -c:v libx264 -preset ultrafast \
    -tune zerolatency -f rtsp rtsp://localhost:8554/screen
```

### 3. Game Development Scenarios

#### A. Low Latency Game Stream
```bash
# Ultra-low latency for competitive gaming
ffmpeg -f avfoundation -i "1:0" \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -b:v 2000k -maxrate 2000k -bufsize 1000k \
    -g 30 -keyint_min 30 -sc_threshold 0 \
    -f rtsp rtsp://localhost:8554/competitive
```

#### B. Multi-Quality Stream
```bash
# High quality for recording
ffmpeg -f avfoundation -i "1:0" \
    -c:v libx264 -preset slow -crf 18 \
    -f rtsp rtsp://localhost:8554/hq

# Low latency for live play
ffmpeg -f avfoundation -i "1:0" \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -s 854x480 -b:v 1000k \
    -f rtsp rtsp://localhost:8554/live
```

#### C. Game + Webcam + Audio Mix
```bash
# Game capture with overlay webcam (advanced setup)
ffmpeg \
    -f avfoundation -i "1:0" \
    -f avfoundation -i "0:1" \
    -filter_complex "[0:v][1:v]overlay=W-w-10:10" \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -f rtsp rtsp://localhost:8554/gamestream
```

## 🔧 API Examples

### Stream Management via API
```bash
# List all active streams
curl http://localhost:9997/v3/paths/list

# Get specific stream info
curl http://localhost:9997/v3/paths/get/gamestream

# Get server configuration
curl http://localhost:9997/v3/config/global/get

# Get performance metrics
curl http://localhost:9998/metrics
```

### WebRTC API Examples
```javascript
// JavaScript example for game integration
async function startGameStream(streamName) {
    try {
        const stream = await navigator.mediaDevices.getDisplayMedia({
            video: { width: 1920, height: 1080, frameRate: 60 },
            audio: true
        });
        
        // Connect to MediaMTX WebRTC endpoint
        const response = await fetch(`http://localhost:8889/publish/${streamName}`);
        // Implementation would continue with WebRTC signaling...
        
        console.log(`Game stream started: ${streamName}`);
    } catch (error) {
        console.error('Failed to start game stream:', error);
    }
}
```

## 🎯 Game-Specific Use Cases

### 1. Real-time Multiplayer Streaming
- **Use Case**: Stream gameplay to spectators with minimal delay
- **Configuration**: WebRTC with ultrafast preset
- **Latency**: < 100ms
- **URL**: `http://localhost:8889/multiplayer/`

### 2. Game Development Preview
- **Use Case**: Share game development progress with team
- **Configuration**: Higher quality RTSP with recording
- **Quality**: High bitrate for detail visibility
- **URL**: `rtsp://localhost:8554/dev-preview`

### 3. Esports Tournament Stream
- **Use Case**: Professional tournament broadcasting
- **Configuration**: Multiple bitrates for different viewers
- **Features**: Recording + live streaming
- **URLs**: 
  - Live: `http://localhost:8889/tournament/`
  - Archive: API-based playback

### 4. Game Testing Stream
- **Use Case**: QA testing with remote team observation
- **Configuration**: Screen capture with audio commentary
- **Setup**: Desktop capture + microphone
- **URL**: `http://localhost:8889/testing/`

## 📊 Performance Tuning for Games

### Low Latency Settings
```yaml
# In mediamtx.yml, optimize for gaming:
webrtcTrackGatherTimeout: 1s
webrtcSTUNGatherTimeout: 2s
writeQueueSize: 256
udpMaxPayloadSize: 1200
```

### High Quality Settings
```yaml
# For game recording/archival:
writeQueueSize: 1024
# Enable recording
record: yes
recordPath: ./recordings/%path/%Y-%m-%d_%H-%M-%S-%f.mp4
```

## 🧪 Testing Commands

Run the test suite:
```bash
./test-scripts.sh
```

Test specific scenarios:
```bash
# Test WebRTC latency
curl -w "Time: %{time_total}s\n" http://localhost:8889/

# Test stream publishing
ffmpeg -f lavfi -i testsrc=duration=10:size=640x480:rate=30 \
    -f rtsp rtsp://localhost:8554/test

# Monitor active streams
watch -n 2 "curl -s http://localhost:9997/v3/paths/list | jq '.items[] | {name: .name, ready: .sourceReady}'"
```

## 🌐 Browser Integration

### HTML5 Video Player
```html
<video id="gameStream" controls autoplay>
    <source src="http://localhost:8888/gamestream/index.m3u8" type="application/x-mpegURL">
</video>
```

### WebRTC Integration
```javascript
// For real-time game streaming
const pc = new RTCPeerConnection();
// Connect to MediaMTX WebRTC endpoint...
```

## 📈 Monitoring & Analytics

- **Performance**: http://localhost:9998/metrics
- **API Status**: http://localhost:9997/
- **Stream Health**: Use API to monitor stream quality
- **Log Analysis**: Check container logs for performance insights

---

**Pro Tips for Game Development:**
1. Use WebRTC for ultra-low latency (< 100ms)
2. Use RTMP/RTSP for higher quality streams
3. Record important gameplay sessions automatically
4. Monitor bandwidth usage for mobile game streaming
5. Test with various network conditions