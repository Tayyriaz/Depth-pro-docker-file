#!/bin/bash

echo "🚀 Building Depth Pro Docker Image..."

# Build the Docker image
docker build -t depth-pro:latest .

if [ $? -eq 0 ]; then
    echo "✅ Docker image built successfully!"
    echo "📋 Image name: depth-pro:latest"
    echo ""
    echo "🔧 Next steps:"
    echo "1. Run: ./run.sh to start the container"
    echo "2. Use: ./run.sh DepthPro /path/to/input /path/to/output"
else
    echo "❌ Failed to build Docker image"
    exit 1
fi
