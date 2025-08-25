#!/bin/bash

echo "🚀 Building Depth Pro Docker Image from Root Directory..."

# Check if we're in the project root
if [ ! -f "requirements.txt" ] || [ ! -f "dockers/Dockerfile" ]; then
    echo "❌ Error: This doesn't look like the project root directory!"
    echo "🔧 Please run this script from the Depth-pro-docker-file project root"
    echo "📁 Current directory: $(pwd)"
    echo "📁 Expected files: requirements.txt, dockers/Dockerfile"
    exit 1
fi

echo "✅ Project root detected"
echo "📁 Current directory: $(pwd)"
echo "📁 Dockerfile: dockers/Dockerfile"

# Build the Docker image
echo "🔨 Building Docker image..."
docker build -t depth-pro:latest -f dockers/Dockerfile .

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Docker image built successfully!"
    echo "📋 Image name: depth-pro:latest"
    echo ""
    echo "🔧 Next steps:"
    echo "1. Add images to input/ folder"
    echo "2. Run inference: ./dockers/run_inference.sh"
    echo "3. Or interactive mode: ./dockers/run.sh"
else
    echo "❌ Failed to build Docker image"
    exit 1
fi
