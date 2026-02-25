#!/bin/bash
# start.sh - Start VoxTell Backend and Frontend using local download script

# Exit on error
set -e

# Configuration
BACKEND_PORT=${BACKEND_PORT:-9000}
FRONTEND_PORT=${FRONTEND_PORT:-5173}

# 1. Start Backend
echo "Starting Backend on port ${BACKEND_PORT}..."
cd /app/backend
python3 server.py &
BACKEND_PID=$!

# 3. Start Frontend
echo "Starting Frontend on port ${FRONTEND_PORT}..."
# Serve the built frontend using Python's built-in HTTP server for production.
# This is simple, lightweight, and doesn't require node_modules.
# The --directory flag specifies the root directory to serve.
python3 -m http.server ${FRONTEND_PORT} --bind 0.0.0.0 --directory /app/frontend/dist &
FRONTEND_PID=$!

# Wait for processes
echo "VoxTell is running."
echo "Backend: http://localhost:${BACKEND_PORT}"
echo "Frontend: http://localhost:${FRONTEND_PORT}"

# Trap signals for graceful shutdown
trap "kill $BACKEND_PID $FRONTEND_PID; exit" SIGINT SIGTERM

wait
