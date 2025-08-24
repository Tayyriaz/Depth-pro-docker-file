FROM python:3.9-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the source code
COPY src/ ./src/
COPY pyproject.toml .

# Install the depth_pro package
RUN pip install -e .

# Create directories for input/output
RUN mkdir -p /app/input /app/output /app/checkpoints /app/DepthPro

# Download pretrained model
RUN wget https://ml-site.cdn-apple.com/models/depth-pro/depth_pro.pt -P /app/checkpoints

# Copy the inference script
COPY run_inference.py .

# Copy the DepthPro run script
COPY DepthPro/run.sh /app/DepthPro/

# Set environment variables
ENV PYTHONPATH=/app/src
ENV PYTHONUNBUFFERED=1

# Default command - show help
CMD ["bash", "-c", "echo '🚀 Depth Pro Docker Container Ready!' && echo '📋 Usage:' && echo '  cd /app/DepthPro' && echo '  ./run.sh DepthPro /app/input /app/output' && echo '' && echo '🔧 Available commands:' && echo '  ./run.sh --help' && echo '  ls /app/input' && echo '  ls /app/output' && bash"]
