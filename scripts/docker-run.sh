#!/bin/bash
set -e

echo "Starting MuchToDo with Docker Compose..."
docker compose up --build -d

echo ""
echo "Waiting for services to be healthy..."
sleep 5

echo ""
echo "Services status:"
docker compose ps

echo ""
echo "Application available at: http://localhost:8080"
echo "Health check: http://localhost:8080/health"