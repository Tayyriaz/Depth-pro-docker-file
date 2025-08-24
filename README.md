# Depth Pro Docker Repository

This repository provides a Docker-based solution for running Apple's Depth Pro model for monocular depth estimation.

## 📁 Repository Structure

```
├── dockers/           # Docker-related files
│   ├── Dockerfile    # Docker image configuration
│   ├── build.sh      # Build Docker image
│   └── run.sh        # Start Docker container
├── DepthPro/          # Main application folder
│   └── run.sh        # Run inference script
├── input/             # Input images folder
├── output/            # Output results folder
└── src/               # Source code
```

## 🚀 Quick Start

### 1. Build Docker Image
```bash
cd dockers
chmod +x build.sh
./build.sh
```

### 2. Start Container
```bash
chmod +x run.sh
./run.sh
```

### 3. Run Inference
Inside the container:
```bash
cd /app/DepthPro
chmod +x run.sh
./run.sh DepthPro /app/input /app/output
```

## 📋 Usage

### Build Image
```bash
cd dockers
./build.sh
```

### Start Container
```bash
cd dockers
./run.sh
```

### Run Inference
```bash
# Inside container
./run.sh <model> </path/to/input> </path/to/output>

# Examples:
./run.sh DepthPro /app/input /app/output
./run.sh DepthPro /app/input/single_image.jpg /app/output
```

## 🔧 Available Models

- **DepthPro**: Apple's Depth Pro model for monocular depth estimation

## 📊 Output

For each input image, you'll get:
- `image_name.npz` - Raw depth data (NumPy format)
- `image_name.jpg` - Color-mapped depth visualization

## 🐳 Docker Commands

### Build
```bash
docker build -t depth-pro:latest .
```

### Run
```bash
docker run -it --rm \
    -v $(pwd)/../DepthPro:/app/DepthPro \
    -v $(pwd)/../input:/app/input \
    -v $(pwd)/../output:/app/output \
    depth-pro:latest
```

## 📝 Notes

- Input images are mounted from `../input/`
- Output results are saved to `../output/`
- The model automatically downloads during build (~1.8GB)
- Supports JPG, PNG, BMP image formats

## 🆘 Troubleshooting

### Check if image exists
```bash
docker images | grep depth-pro
```

### Rebuild if needed
```bash
cd dockers
./build.sh
```

## 📄 License

This project is based on Apple's Depth Pro research implementation.
