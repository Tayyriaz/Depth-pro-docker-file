#!/bin/bash

echo "🚀 Building Depth Pro Docker Image..."

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "📁 Script directory: $SCRIPT_DIR"
echo "📁 Project root: $PROJECT_ROOT"

# Check if we're in the right directory or if we can find the Dockerfile
if [ -f "Dockerfile" ]; then
    echo "✅ Dockerfile found in current directory"
    CURRENT_DIR="$(pwd)"
    DOCKERFILE_PATH="Dockerfile"
elif [ -f "$SCRIPT_DIR/Dockerfile" ]; then
    echo "✅ Dockerfile found in script directory"
    CURRENT_DIR="$SCRIPT_DIR"
    DOCKERFILE_PATH="$SCRIPT_DIR/Dockerfile"
else
    echo "❌ Error: Dockerfile not found!"
    echo "🔧 Please run this script from the project root or dockers folder"
    echo "📁 Current directory: $(pwd)"
    echo "📁 Script directory: $SCRIPT_DIR"
    exit 1
fi

# Check if requirements.txt exists in project root
if [ ! -f "$PROJECT_ROOT/requirements.txt" ]; then
    echo "❌ Error: requirements.txt not found in project root!"
    echo "📁 Project root: $PROJECT_ROOT"
    echo "🔧 Please make sure you're in the correct project directory"
    exit 1
fi

echo "📁 Building from project root: $PROJECT_ROOT"
echo "📁 Using Dockerfile: $DOCKERFILE_PATH"

# Build the Docker image from project root
cd "$PROJECT_ROOT"
docker build -t depth-pro:latest -f "$DOCKERFILE_PATH" .

if [ $? -eq 0 ]; then
    echo "✅ Docker image built successfully!"
    echo "📋 Image name: depth-pro:latest"
    echo ""
    echo "🔧 Next steps:"
    echo "1. cd dockers"
    echo "2. ./run.sh to start the container"
    echo "3. Or run inference directly: ./run_inference.sh"
else
    echo "❌ Failed to build Docker image"
    exit 1
fi
