#!/bin/bash
set -e

# Cria a pasta de output
mkdir -p output

echo "==> Building Docker image..."
docker build --platform linux/arm/v7 -t kernel-builder-armv7 .

echo "==> Running build container..."
docker run --rm \
    --platform linux/arm/v7 \
    -v "$(pwd)/output:/output" \
    kernel-builder-armv7

echo ""
echo "==> Done! Built files:"
ls -lh output/
