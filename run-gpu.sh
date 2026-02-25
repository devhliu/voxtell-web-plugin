#!/bin/bash
# run-gpu.sh - Build and run VoxTell with specific GPU selection

IMAGE_NAME="mic-dkfz/voxtell-web"
# Default to GPU 0 if not specified. Can be multiple like "0,1"
GPU_IDS=${1:-0}

# echo "Building Docker image ${IMAGE_NAME}..."
# docker build -t ${IMAGE_NAME} .

echo "------------------------------------------------"
echo "Starting VoxTell on GPU Device(s): ${GPU_IDS}"
echo "------------------------------------------------"

# Use the exact --gpus syntax requested
docker run -it --rm \
    --gpus "'\"device=${GPU_IDS}\"'" \
    --name voxtell-instance \
    -p 9000:9000 \
    -p 5173:5173 \
    -v "$(pwd)/models:/app/models" \
    ${IMAGE_NAME}
