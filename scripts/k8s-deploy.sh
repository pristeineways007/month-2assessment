#!/bin/bash
set -e

CLUSTER_NAME="muchtodo-cluster"
IMAGE_NAME="container--assessment-backend:latest"

echo "=== Step 1: Creating Kind cluster ==="
kind create cluster --name "$CLUSTER_NAME" || echo "Cluster already exists, continuing..."

echo ""
echo "=== Step 2: Setting vm.max_map_count ==="
docker exec "$CLUSTER_NAME-control-plane" sysctl -w vm.max_map_count=2000000

echo ""
echo "=== Step 3: Building Docker image ==="
docker build -t "$IMAGE_NAME" .

echo ""
echo "=== Step 4: Loading image into Kind cluster ==="
kind load docker-image "$IMAGE_NAME" --name "$CLUSTER_NAME"

echo ""
echo "=== Step 5: Applying Kubernetes manifests ==="
kubectl apply -f kubernetes/namespace.yaml
kubectl apply -f kubernetes/mongodb/mongodb-configmap.yaml
kubectl apply -f kubernetes/mongodb/mongodb-secret.yaml
kubectl apply -f kubernetes/mongodb/mongodb-pvc.yaml
kubectl apply -f kubernetes/mongodb/mongodb-deployment.yaml
kubectl apply -f kubernetes/mongodb/mongodb-service.yaml
kubectl apply -f kubernetes/backend/backend-configmap.yaml
kubectl apply -f kubernetes/backend/backend-secret.yaml
kubectl apply -f kubernetes/backend/backend-deployment.yaml
kubectl apply -f kubernetes/backend/backend-service.yaml
kubectl apply -f kubernetes/ingress.yaml

echo ""
echo "=== Step 6: Waiting for MongoDB to be ready ==="
kubectl wait --namespace muchtodo \
  --for=condition=ready pod \
  --selector=app=mongodb \
  --timeout=180s

echo ""
echo "=== Step 7: Waiting for backend to be ready ==="
kubectl wait --namespace muchtodo \
  --for=condition=ready pod \
  --selector=app=muchtodo-backend \
  --timeout=120s

echo ""
echo "=== Deployment complete ==="
kubectl get all -n muchtodo

echo ""
echo "To access the application run:"
echo "kubectl port-forward service/backend-service 8081:8080 -n muchtodo"
echo "Then visit: http://localhost:8081/health"