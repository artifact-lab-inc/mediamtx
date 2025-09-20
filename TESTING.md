# 🎮 MediaMTX Testing Guide

## 🚀 Quick Start

### 1. Launch All Services
```bash
docker compose up -d
```

### 2. Access Interfaces
- **📊 Web Dashboard**: http://localhost:3000
- **📤 WebRTC Publisher**: http://localhost:8889/publish/
- **📥 WebRTC Viewer**: http://localhost:8889/YOUR_STREAM_NAME/
- **🔧 API**: http://localhost:9997/
- **📺 HLS**: http://localhost:8888/

### 3. Run Test Suite
```bash
./test-scripts.sh
```

## 🎯 Testing Scenarios

### A. Basic WebRTC Test
1. Open http://localhost:3000
2. Click "Start Publishing" in the Publisher section
3. Allow camera/microphone access
4. Open http://localhost:8889/gamestream/ to view

### B. FFmpeg Stream Test
```bash
# Test pattern stream (10 seconds)
ffmpeg -re -f lavfi -i testsrc=size=1280x720:rate=30 -f lavfi -i sine=frequency=1000 \
    -c:v libx264 -preset ultrafast -tune zerolatency -c:a aac \
    -t 10 -f rtsp rtsp://localhost:8554/test

# View at: http://localhost:8889/test/
```

### C. Screen Capture Test
```bash
# macOS screen capture
ffmpeg -f avfoundation -i "1:0" -c:v libx264 -preset ultrafast \
    -tune zerolatency -t 30 -f rtsp rtsp://localhost:8554/screen

# View at: http://localhost:8889/screen/
```

## 📊 Dashboard Features

The web dashboard at http://localhost:3000 provides:

- **🟢 Server Status**: Real-time health monitoring
- **📤 Publisher**: WebRTC publishing interface with local video preview
- **📥 Viewer**: Stream viewing with remote video display
- **🔧 Management**: API testing and stream listing
- **🎮 Game Tools**: Specialized testing for game development

## 🔧 API Testing

### List Active Streams
```bash
curl http://localhost:9997/v3/paths/list
```

### Stream Information
```bash
curl http://localhost:9997/v3/paths/get/YOUR_STREAM_NAME
```

### Server Statistics
```bash
curl http://localhost:9998/metrics
```

## 🎮 Game Development Examples

### 1. Ultra-Low Latency Gaming
```bash
# For competitive/real-time gaming (< 100ms latency)
ffmpeg -f avfoundation -i "1:0" \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -b:v 2000k -maxrate 2000k -bufsize 1000k \
    -g 30 -keyint_min 30 -sc_threshold 0 \
    -f rtsp rtsp://localhost:8554/competitive
```

### 2. Game + Webcam Overlay
```bash
# Game capture with webcam overlay
ffmpeg \
    -f avfoundation -i "1:0" \
    -f avfoundation -i "0:1" \
    -filter_complex "[0:v][1:v]overlay=W-w-10:10" \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -f rtsp rtsp://localhost:8554/gamestream
```

## 📈 Performance Testing

### Latency Test
```bash
# Test API response time
time curl http://localhost:9997/v3/config/global/get
```

### Stress Test
```bash
# Multiple concurrent requests
for i in {1..10}; do
    curl -w "Request $i: %{time_total}s\n" \
    http://localhost:9997/v3/paths/list &
done
wait
```

### Memory Usage
```bash
# Monitor container memory
docker stats mediamtx --no-stream
```

## 🧪 Test Cases Results

Run the automated test suite:
```bash
./test-scripts.sh
```

Expected results:
- ✅ Container running
- ✅ WebRTC endpoints accessible
- ✅ Streaming interfaces available
- ⚠️ API may show fails (normal without auth)

## 🔍 Troubleshooting

### Common Issues

1. **Container won't start**
   ```bash
   docker compose logs mediamtx
   ```

2. **WebRTC not accessible**
   - Check firewall settings
   - Verify port 8889 is available
   - Test with: `curl http://localhost:8889/`

3. **Streaming issues**
   - Check available bandwidth
   - Verify codec support
   - Monitor container resources

4. **CORS issues in browser**
   - MediaMTX allows all origins by default
   - Check browser console for errors

### Debug Commands
```bash
# Check all services
docker compose ps

# View logs
docker compose logs -f

# Test networking
docker exec mediamtx netstat -tlnp

# Container resource usage
docker stats
```

## 🎯 Game Integration Tips

1. **For Real-time Games**: Use WebRTC (< 100ms latency)
2. **For Streaming**: Use RTMP/HLS (better quality)
3. **For Recording**: Enable recording in mediamtx.yml
4. **For Mobile**: Test with different bitrates
5. **For Multiplayer**: Consider multiple stream instances

## 📚 Additional Resources

- **Configuration**: See `mediamtx.yml` for settings
- **Examples**: Check `examples/game-streaming-examples.md`
- **API Docs**: http://localhost:9997/ when running
- **Official Docs**: https://mediamtx.org/

---

**🎮 Happy Gaming & Streaming!**

For questions or issues, check the logs and test with the provided examples.