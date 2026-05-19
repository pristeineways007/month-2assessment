#!/bin/bash
set -e

IMAGE_NAME="container--assessment-backend"
IMAGE_TAG="${1:-latest}"

echo "Building Docker image: $IMAGE_NAME:$IMAGE_TAG"
docker build -t "$IMAGE_NAME:$IMAGE_TAG" .

echo "Build complete: $IMAGE_NAME:$IMAGE_TAG"
docker images | grep "$IMAGE_NAME"