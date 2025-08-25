# Depth Pro Docker Repository

This repository provides a Docker-based solution for running Apple's Depth Pro model for monocular depth estimation.

## 📁 Repository Structure

```
├── build.sh              # Build Docker image from root (NEW - SIMPLE)
├── run.sh                # Custom path inference runner from root (NEW - ENHANCED)
├── run_inference.sh      # Run inference from root (NEW - SIMPLE)
├── dockers/              # Docker-related files
│   ├── Dockerfile       # Docker image configuration
│   ├── build.sh         # Build Docker image from dockers folder
│   ├── run.sh           # Custom path inference runner from dockers folder (ENHANCED)
│   └── run_inference.sh # Quick inference runner from dockers folder
├── DepthPro/             # Main application folder
├── input/                # Input images folder
├── output/               # Output results folder
└── src/                  # Source code
```

## 🚀 Quick Start (ULTRA SIMPLE - FIXED)

### 1. Build Docker Image (From Root Directory)
```bash
# Make sure you're in the project root directory
chmod +x build.sh
./build.sh
```

**What this does:**
- ✅ Automatically detects project root
- ✅ Builds Docker image with correct paths
- ✅ Creates `depth-pro:latest` image
- ✅ No need to change directories

### 2. Add Your Images
```bash
# Copy your images to input folder
cp your_image.jpg input/
# Or create input folder and add images manually
mkdir -p input
# Then copy your .jpg, .jpeg, .png, or .bmp files to input/
```

### 3. Run Inference (Choose Your Method)

#### Method A: Custom Paths (Recommended - Full Control)
```bash
# From root directory
./run.sh
# Choose option 2: Custom input/output paths
# Enter your custom paths when prompted
```

**Features:**
- 🎯 **Custom input path** - Any image or folder on your system
- 🎯 **Custom output path** - Save results anywhere you want
- 🎯 **Full control** - No restrictions on paths

#### Method B: Quick Inference (Simple)
```bash
# From root directory - just one command!
chmod +x run_inference.sh
./run_inference.sh
```

**This automatically:**
- ✅ Processes all images in input folder
- ✅ Saves results to output folder
- ✅ Shows progress and results
- ✅ No complex commands needed

#### Method C: From Dockers Folder
```bash
cd dockers
./run.sh          # Choose options interactively
./run_inference.sh # Quick processing
```

## 🔧 Available Options in run.sh

### Option 1: Interactive Mode
- Start container and run commands manually
- Full control over inference process

### Option 2: Custom Paths (NEW!)
- **Input path**: Specify any image file or folder
- **Output path**: Choose where to save results
- **Examples**:
  - Input: `/home/user/photos/vacation.jpg`
  - Output: `/home/user/results/depth_analysis`

### Option 3: Default Input/Output
- Process all images in `input/` folder
- Save results to `output/` folder

### Option 4: Specific Image
- Process single image from `input/` folder
- Save to `output/` folder

## 📋 Usage Examples

### Quick Start (Recommended)
```bash
# 1. Build once
./build.sh

# 2. Add images to input/ folder
cp my_photo.jpg input/

# 3. Run inference
./run_inference.sh
```

### Custom Paths (Advanced)
```bash
# 1. Build once
./build.sh

# 2. Run with custom paths
./run.sh
# Choose option 2
# Input: /path/to/your/images/
# Output: /path/to/your/results/
```

### Run on Specific Image
```bash
./run.sh
# Choose option 4 and enter image filename
```

## 🔧 Available Models

- **DepthPro**: Apple's Depth Pro model for monocular depth estimation

## 📊 Output

For each input image, you'll get:
- `image_name.npz` - Raw depth data (NumPy format)
- `image_name.jpg` - Color-mapped depth visualization

**Color Mapping:**
- 🔴 Red/Orange: Closer objects (smaller depth values)
- 🔵 Blue/Purple: Farther objects (larger depth values)

## 🐳 Docker Commands (Manual - Advanced Users)

### Build
```bash
# From root directory
sudo docker build -t depth-pro:latest -f dockers/Dockerfile .
```

### Run
```bash
sudo docker run -it --rm \
    -v $(pwd)/DepthPro:/app/DepthPro \
    -v $(pwd)/input:/app/input \
    -v $(pwd)/output:/app/output \
    depth-pro:latest
```

## 📝 Important Notes

- ✅ **FIXED**: build.sh now works from ANY directory
- ✅ **FIXED**: run.sh now actually runs inference
- ✅ **NEW**: Root directory scripts for ultra-simple usage
- ✅ **NEW**: Custom path support in run.sh
- ✅ **NEW**: run_inference.sh for one-command processing
- 📁 Input images are mounted from `input/` (or custom path)
- 📁 Output results are saved to `output/` (or custom path)
- 🎯 Model automatically downloads during build (~1.8GB)
- 🖼️ Supports JPG, PNG, BMP image formats

## 🆘 Troubleshooting

### Check if image exists
```bash
sudo docker images | grep depth-pro
```

### Rebuild if needed
```bash
./build.sh
```

### Check input/output folders
```bash
ls -la input/
ls -la output/
```

### Permission issues
```bash
chmod +x *.sh dockers/*.sh
```

### Docker permission issues
```bash
# Use sudo for Docker commands
sudo ./run.sh
sudo ./run_inference.sh
```

### Still having issues?
```bash
# Check current directory
pwd

# Check if you're in the right place
ls -la

# Should show: requirements.txt, dockers/, build.sh, etc.
```

## 📄 License

This project is based on Apple's Depth Pro research implementation.
