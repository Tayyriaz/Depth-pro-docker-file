#!/bin/bash

echo "🚀 Depth Pro - Custom Path Inference Runner from Root Directory"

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

echo "✅ Docker image 'depth-pro:latest' found and ready!"

echo ""
echo "🔧 Available options:"
echo "1. Interactive mode (manual commands)"
echo "2. Run inference with custom input/output paths"
echo "3. Run inference on all images in input folder"
echo "4. Run inference on specific image"
echo ""

read -p "Select option (1-4): " choice

case $choice in
    1)
        echo "🚀 Starting interactive container..."
        echo "📋 Inside container, you can run:"
        echo "   python /app/run_inference.py -i /app/input -o /app/output --checkpoint /app/checkpoints/depth_pro.pt --verbose"
        echo ""
        docker run -it --rm \
            -v $(pwd)/DepthPro:/app/DepthPro \
            -v $(pwd)/input:/app/input \
            -v $(pwd)/output:/app/output \
            depth-pro:latest
        ;;
    2)
        echo "🚀 Custom Path Inference Mode"
        echo ""
        
        # Get input path
        read -p "Enter input image path (e.g., /path/to/image.jpg or /path/to/folder): " input_path
        
        # Check if input path exists
        if [ ! -e "$input_path" ]; then
            echo "❌ Input path does not exist: $input_path"
            exit 1
        fi
        
        # Get output path
        read -p "Enter output directory path (e.g., /path/to/output): " output_path
        
        # Create output directory if it doesn't exist
        if [ ! -d "$output_path" ]; then
            echo "📁 Creating output directory: $output_path"
            mkdir -p "$output_path"
        fi
        
        echo ""
        echo "📋 Running inference with:"
        echo "   Input: $input_path"
        echo "   Output: $output_path"
        echo ""
        
        # Run inference with custom paths
        docker run --rm \
            -v "$input_path":/app/input_source \
            -v "$output_path":/app/output_dest \
            -v $(pwd)/DepthPro:/app/DepthPro \
            depth-pro:latest bash -c "
                if [ -f /app/input_source ]; then
                    # Single file
                    python /app/run_inference.py -i /app/input_source -o /app/output_dest --checkpoint /app/checkpoints/depth_pro.pt --verbose
                else
                    # Directory
                    python /app/run_inference.py -i /app/input_source -o /app/output_dest --checkpoint /app/checkpoints/depth_pro.pt --verbose
                fi
            "
        ;;
    3)
        echo "🚀 Running inference on all images in input folder..."
        
        # Check if input folder has images
        if [ -z "$(ls -A input/*.jpg input/*.jpeg input/*.png input/*.bmp 2>/dev/null)" ]; then
            echo "❌ No images found in input folder!"
            echo "📁 Please add some images (.jpg, .jpeg, .png, .bmp) to the input folder first."
            echo "📁 Example: cp your_image.jpg input/"
            exit 1
        fi
        
        echo "📊 Found images in input folder:"
        ls -la input/*.jpg input/*.jpeg input/*.png input/*.bmp 2>/dev/null
        
        echo ""
        echo "🚀 Running inference..."
        docker run --rm \
            -v $(pwd)/DepthPro:/app/DepthPro \
            -v $(pwd)/input:/app/input \
            -v $(pwd)/output:/app/output \
            depth-pro:latest bash -c "python /app/run_inference.py -i /app/input -o /app/output --checkpoint /app/checkpoints/depth_pro.pt --verbose"
        ;;
    4)
        read -p "Enter image filename (e.g., image.jpg): " image_name
        if [ -f "input/$image_name" ]; then
            echo "🚀 Running inference on $image_name..."
            docker run --rm \
                -v $(pwd)/DepthPro:/app/DepthPro \
                -v $(pwd)/input:/app/input \
                -v $(pwd)/output:/app/output \
                depth-pro:latest bash -c "python /app/run_inference.py -i /app/input/$image_name -o /app/output --checkpoint /app/checkpoints/depth_pro.pt --verbose"
        else
            echo "❌ Image $image_name not found in input folder!"
            echo "📁 Available images:"
            ls -la input/
        fi
        ;;
    *)
        echo "❌ Invalid option selected"
        exit 1
        ;;
esac

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Process completed successfully!"
    
    # Show results if using default paths
    if [ "$choice" = "3" ] || [ "$choice" = "4" ]; then
        echo "📁 Results saved to output folder:"
        ls -la output/
    fi
else
    echo "❌ Process failed!"
    exit 1
fi
