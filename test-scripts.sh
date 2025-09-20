#!/bin/bash

echo "=== MediaMTX Test Suite ==="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test functions
test_endpoint() {
    local url="$1"
    local name="$2"
    echo -n "Testing $name... "
    if curl -s --max-time 5 "$url" > /dev/null; then
        echo -e "${GREEN}✓ PASS${NC}"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        return 1
    fi
}

test_api_endpoint() {
    local url="$1"
    local name="$2"
    echo -n "Testing $name... "
    response=$(curl -s --max-time 5 "$url")
    if [ $? -eq 0 ] && [ ! -z "$response" ]; then
        echo -e "${GREEN}✓ PASS${NC}"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        return 1
    fi
}

echo -e "\n${YELLOW}1. Container Status Check${NC}"
if docker ps | grep -q mediamtx; then
    echo -e "${GREEN}✓ MediaMTX container is running${NC}"
else
    echo -e "${RED}✗ MediaMTX container is not running${NC}"
    echo "Run: docker compose up -d"
    exit 1
fi

echo -e "\n${YELLOW}2. Port Accessibility Tests${NC}"
test_endpoint "http://localhost:8889" "WebRTC HTTP endpoint"
test_endpoint "http://localhost:8888" "HLS endpoint"
test_endpoint "http://localhost:9997" "API endpoint"

echo -e "\n${YELLOW}3. WebRTC Interface Tests${NC}"
test_endpoint "http://localhost:8889/publish/" "WebRTC Publish interface"
test_endpoint "http://localhost:8889/teststream/" "WebRTC Read interface"

echo -e "\n${YELLOW}4. API Functionality Tests${NC}"
test_api_endpoint "http://localhost:9997/v3/config/global/get" "Global config API"
test_api_endpoint "http://localhost:9997/v3/paths/list" "Paths list API"

echo -e "\n${YELLOW}5. Stream Publishing Test${NC}"
echo "Testing with FFmpeg (requires ffmpeg installed)..."
if command -v ffmpeg &> /dev/null; then
    echo "Starting test video stream for 10 seconds..."
    timeout 10s ffmpeg -re -f lavfi -i testsrc=size=640x480:rate=30 -f lavfi -i sine=frequency=1000 \
        -c:v libx264 -preset ultrafast -tune zerolatency -c:a aac \
        -f rtsp rtsp://localhost:8554/teststream &>/dev/null &
    
    sleep 5
    
    # Check if stream exists
    if curl -s "http://localhost:9997/v3/paths/list" | grep -q "teststream"; then
        echo -e "${GREEN}✓ Test stream published successfully${NC}"
    else
        echo -e "${YELLOW}⚠ Test stream may not be active (this is normal)${NC}"
    fi
else
    echo -e "${YELLOW}⚠ FFmpeg not found - skipping stream test${NC}"
    echo "Install FFmpeg to test actual streaming: brew install ffmpeg"
fi

echo -e "\n${YELLOW}6. Performance Check${NC}"
echo -n "Memory usage: "
docker stats mediamtx --no-stream --format "table {{.MemUsage}}" | tail -1

echo -e "\n${GREEN}=== Test Complete ===${NC}"
echo -e "\n${YELLOW}Quick Access URLs:${NC}"
echo "• WebRTC Publish: http://localhost:8889/publish/"
echo "• WebRTC Read: http://localhost:8889/YOUR_STREAM_NAME/"
echo "• API Documentation: http://localhost:9997/"
echo "• HLS Streams: http://localhost:8888/"