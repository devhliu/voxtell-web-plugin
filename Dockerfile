# Use NVIDIA CUDA base image with Ubuntu 24.04
FROM nvidia/cuda:12.9.1-cudnn-devel-ubuntu24.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PYTORCH_CUDA_ALLOC_CONF="expandable_segments:True"
ENV PIP_BREAK_SYSTEM_PACKAGES=1

# Configure Apt PKU Mirror
RUN sed -i 's/archive.ubuntu.com/mirrors.pku.edu.cn/g' /etc/apt/sources.list.d/ubuntu.sources && \
    sed -i 's/security.ubuntu.com/mirrors.pku.edu.cn/g' /etc/apt/sources.list.d/ubuntu.sources

# Install system dependencies
RUN apt-get update && apt-get install -y \
    software-properties-common \
    curl \
    git \
    ffmpeg \
    libsm6 \
    libxext6 \
    python3.12 \
    python3.12-dev \
    python3-pip \
    python-is-python3 \
    && rm -rf /var/lib/apt/lists/*

# Set python3.12 as default
RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.12 1 && \
    update-alternatives --set python3 /usr/bin/python3.12 && \
    update-alternatives --install /usr/bin/python python /usr/bin/python3.12 1 && \
    update-alternatives --set python /usr/bin/python3.12

# Configure Pip PKU Mirror
RUN pip config set global.index-url https://mirrors.pku.edu.cn/pypi/web/simple

# Install PyTorch 2.8.0 with CUDA 12.x
# Note: Using --index-url for specific torch version
RUN pip install --no-cache-dir torch==2.8.0 torchvision==0.23.0 torchaudio==2.8.0 --index-url https://download.pytorch.org/whl/cu129

# Install dcm2niix via pip as requested
RUN pip install dcm2niix

# Install Node.js v22.x
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs

# Set up working directory
WORKDIR /app

# Copy dependency files first
COPY pyproject.toml .

# Copy the application code
COPY . .

# Install the project and dependencies
RUN pip install -e . && \
    pip install requests tqdm && \
    pip cache purge

# Download model during build and cleanup script
RUN python download_model_local.py && \
    rm download_model_local.py download_model.py

# Install frontend dependencies and build
WORKDIR /app/frontend
RUN npm install && \
    npm run build && \
    npm cache clean --force && \
    rm -rf node_modules package-lock.json tsconfig*.json vite.config.ts src index.html public

# Return to root
WORKDIR /app

# Expose ports
EXPOSE 9000 5173

# Make start.sh executable
RUN chmod +x start.sh

# Run start.sh
CMD ["./start.sh"]
