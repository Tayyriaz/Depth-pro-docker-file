#!/bin/bash

# Depth Pro Inference Script
# Usage: ./run.sh <model> </path/to/input> </path/to/output>
# Example: ./run.sh DepthPro /app/input /app/output

if [ $# -ne 3 ]; then
    echo "❌ Usage: ./run.sh <model> </path/to/input> </path/to/output>"
    echo "📋 Example: ./run.sh DepthPro /app/input /app/output"
    echo ""
    echo "🔧 Available models:"
    echo "  - DepthPro: Apple's Depth Pro model"
    exit 1
fi

MODEL=$1
INPUT_PATH=$2
OUTPUT_PATH=$3

echo "🚀 Starting Depth Pro Inference..."
echo "📋 Model: $MODEL"
echo "📁 Input: $INPUT_PATH"
echo "📁 Output: $OUTPUT_PATH"
echo ""

# Check if input path exists
if [ ! -d "$INPUT_PATH" ] && [ ! -f "$INPUT_PATH" ]; then
    echo "❌ Input path does not exist: $INPUT_PATH"
    exit 1
fi

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_PATH"

# Check if model is DepthPro
if [ "$MODEL" = "DepthPro" ]; then
    echo "🔍 Processing with Depth Pro model..."
    
    # Run inference
    python /app/run_inference.py -i "$INPUT_PATH" -o "$OUTPUT_PATH" --verbose
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "✅ Inference completed successfully!"
        echo "📁 Results saved to: $OUTPUT_PATH"
        
        # List output files
        echo ""
        echo "📊 Generated files:"
        ls -la "$OUTPUT_PATH"
    else
        echo "❌ Inference failed!"
        exit 1
    fi
else
    echo "❌ Unknown model: $MODEL"
    echo "🔧 Available models: DepthPro"
    exit 1
fi
