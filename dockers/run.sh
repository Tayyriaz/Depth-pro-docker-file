#!/bin/bash

echo "🐳 Starting Depth Pro Docker Container..."

# Check if image exists
if [[ "$(docker images -q depth-pro:latest 2> /dev/null)" == "" ]]; then
    echo "❌ Docker image 'depth-pro:latest' not found!"
    echo "🔧 Please run './build.sh' first to build the image."
    exit 1
fi

# Start the container
echo "🚀 Starting container..."
docker run -it --rm \
    -v $(pwd)/../DepthPro:/app/DepthPro \
    -v $(pwd)/../input:/app/input \
    -v $(pwd)/../output:/app/output \
    depth-pro:latest

echo "✅ Container stopped."
