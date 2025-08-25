#!/bin/bash

echo "🚀 Depth Pro - Quick Inference Runner from Root Directory"

# Check if we're in the project root
if [ ! -f "requirements.txt" ] || [ ! -f "dockers/Dockerfile" ]; then
    echo "❌ Error: This doesn't look like the project root directory!"
    echo "🔧 Please run this script from the Depth-pro-docker-file project root"
    exit 1
fi

# Check if Docker image exists
if [[ "$(docker images -q depth-pro:latest 2> /dev/null)" == "" ]]; then
    echo "❌ Docker image 'depth-pro:latest' not found!"
    echo "🔧 Please run './build.sh' first to build the image."
    exit 1
fi

# Check if input and output directories exist
if [ ! -d "input" ]; then
    echo "📁 Creating input directory..."
    mkdir -p input
fi

if [ ! -d "output" ]; then
    echo "📁 Creating output directory..."
    mkdir -p output
fi

# Check if there are images in input folder
if [ -z "$(ls -A input/*.jpg input/*.jpeg input/*.png input/*.bmp 2>/dev/null)" ]; then
    echo "❌ No images found in input folder!"
    echo "📁 Please add some images (.jpg, .jpeg, .png, .bmp) to the input folder first."
    echo "📁 Example: cp your_image.jpg input/"
    exit 1
fi

echo "📊 Found images in input folder:"
ls -la input/*.jpg input/*.jpeg input/*.png input/*.bmp 2>/dev/null

echo ""
echo "🚀 Running inference on all images..."
docker run --rm \
    -v $(pwd)/DepthPro:/app/DepthPro \
    -v $(pwd)/input:/app/input \
    -v $(pwd)/output:/app/output \
    depth-pro:latest bash -c "python /app/run_inference.py -i /app/input -o /app/output --checkpoint /app/checkpoints/depth_pro.pt --verbose"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Inference completed successfully!"
    echo "📁 Results saved to output folder:"
    ls -la output/
else
    echo "❌ Inference failed!"
    exit 1
fi
