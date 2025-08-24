#!/usr/bin/env python3
"""
Docker container script for Depth Pro inference.
This script processes images from the input directory and saves results to the output directory.
"""

import argparse
import logging
import os
import sys
from pathlib import Path
from typing import Optional

import numpy as np
import torch
from PIL import Image
import matplotlib.pyplot as plt

# Add the src directory to Python path
sys.path.insert(0, '/app/src')

from depth_pro import create_model_and_transforms, load_rgb

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

def get_device() -> torch.device:
    """Get the best available device."""
    if torch.cuda.is_available():
        return torch.device("cuda:0")
    elif torch.backends.mps.is_available():
        return torch.device("mps")
    else:
        return torch.device("cpu")

def process_image(
    image_path: Path,
    output_dir: Path,
    model,
    transform,
    device: torch.device
) -> None:
    """Process a single image and save the results."""
    try:
        logger.info(f"Processing image: {image_path}")
        
        # Load and preprocess image
        image, _, f_px = load_rgb(image_path)
        image = transform(image)
        
        # Run inference
        with torch.no_grad():
            prediction = model.infer(image, f_px=f_px)
        
        # Extract results
        depth = prediction["depth"].detach().cpu().numpy().squeeze()
        focallength_px = prediction.get("focallength_px")
        
        if f_px is not None:
            logger.info(f"Focal length (from EXIF): {f_px:.2f}")
        elif focallength_px is not None:
            logger.info(f"Estimated focal length: {focallength_px.item():.2f}")
        
        # Create output filename
        output_base = output_dir / image_path.stem
        
        # Save depth as NPZ file
        npz_path = output_base.with_suffix('.npz')
        np.savez_compressed(npz_path, depth=depth)
        logger.info(f"Saved depth data to: {npz_path}")
        
        # Save color-mapped depth visualization
        jpg_path = output_base.with_suffix('.jpg')
        
        # Create inverse depth for better visualization
        inverse_depth = 1 / depth
        max_invdepth_vizu = min(inverse_depth.max(), 1 / 0.1)
        min_invdepth_vizu = max(1 / 250, inverse_depth.min())
        inverse_depth_normalized = (inverse_depth - min_invdepth_vizu) / (
            max_invdepth_vizu - min_invdepth_vizu
        )
        
        # Apply turbo colormap
        cmap = plt.get_cmap("turbo")
        color_depth = (cmap(inverse_depth_normalized)[..., :3] * 255).astype(np.uint8)
        
        # Save as JPG
        Image.fromarray(color_depth).save(jpg_path)
        logger.info(f"Saved depth visualization to: {jpg_path}")
        
        # Print depth statistics
        logger.info(f"Depth range: {depth.min():.3f}m to {depth.max():.3f}m")
        logger.info(f"Image processed successfully: {image_path.name}")
        
    except Exception as e:
        logger.error(f"Error processing {image_path}: {str(e)}")

def main():
    parser = argparse.ArgumentParser(description="Depth Pro Docker Inference")
    parser.add_argument(
        "-i", "--input", 
        type=Path, 
        default="/app/input",
        help="Input image path or directory (default: /app/input)"
    )
    parser.add_argument(
        "-o", "--output", 
        type=Path, 
        default="/app/output",
        help="Output directory (default: /app/output)"
    )
    parser.add_argument(
        "--checkpoint", 
        type=Path, 
        default="/app/checkpoints/depth_pro.pt",
        help="Path to model checkpoint (default: /app/checkpoints/depth_pro.pt)"
    )
    parser.add_argument(
        "--verbose", 
        action="store_true",
        help="Enable verbose logging"
    )
    
    args = parser.parse_args()
    
    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)
    
    # Check if checkpoint exists
    if not args.checkpoint.exists():
        logger.error(f"Checkpoint not found: {args.checkpoint}")
        sys.exit(1)
    
    # Create output directory
    args.output.mkdir(parents=True, exist_ok=True)
    
    # Get device
    device = get_device()
    logger.info(f"Using device: {device}")
    
    # Load model
    logger.info("Loading Depth Pro model...")
    try:
        model, transform = create_model_and_transforms()
        model.to(device)
        model.eval()
        logger.info("Model loaded successfully")
    except Exception as e:
        logger.error(f"Failed to load model: {str(e)}")
        sys.exit(1)
    
    # Process input
    if args.input.is_file():
        # Single image
        if not args.input.suffix.lower() in ['.jpg', '.jpeg', '.png', '.bmp']:
            logger.error(f"Unsupported image format: {args.input.suffix}")
            sys.exit(1)
        process_image(args.input, args.output, model, transform, device)
        
    elif args.input.is_dir():
        # Directory of images
        image_extensions = {'.jpg', '.jpeg', '.png', '.bmp'}
        image_files = [
            f for f in args.input.iterdir() 
            if f.is_file() and f.suffix.lower() in image_extensions
        ]
        
        if not image_files:
            logger.warning(f"No image files found in {args.input}")
            sys.exit(0)
        
        logger.info(f"Found {len(image_files)} images to process")
        for image_file in image_files:
            process_image(image_file, args.output, model, transform, device)
            
    else:
        logger.error(f"Input path does not exist: {args.input}")
        sys.exit(1)
    
    logger.info("All images processed successfully!")

if __name__ == "__main__":
    main()
