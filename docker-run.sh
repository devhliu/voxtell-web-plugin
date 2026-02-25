#!/bin/bash
# docker-run.sh - Build and run VoxTell Web Plugin with NVIDIA GPU support

IMAGE_NAME="voxtell-web-plugin"

# Build the image
echo "Building Docker image ${IMAGE_NAME}..."
docker build -t ${IMAGE_NAME} .

# Run the container
echo "Running Docker container with GPU support..."
# --gpus all: Exposes all NVIDIA GPUs to the container
# -p 9000:9000: Backend port
# -p 5173:5173: Frontend port
# -v $(pwd)/models:/app/models: Persist models locally
docker run -it --rm \
    --gpus all \
    --name voxtell-instance \
    -p 9000:9000 \
    -p 5173:5173 \
    -v "$(pwd)/models:/app/models" \
    ${IMAGE_NAME}
