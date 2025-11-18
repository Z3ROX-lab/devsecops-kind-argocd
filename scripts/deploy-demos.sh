#!/bin/bash
# Script to deploy demo applications

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}[INFO]${NC} Deploying demo applications..."

# Create namespace
kubectl create namespace demo || true

# Deploy frontend
echo -e "${GREEN}[INFO]${NC} Deploying frontend..."
kubectl apply -f apps/demo-frontend/

# Deploy backend
echo -e "${GREEN}[INFO]${NC} Deploying backend..."
kubectl apply -f apps/demo-backend/

# Deploy database
echo -e "${GREEN}[INFO]${NC} Deploying database..."
kubectl apply -f apps/demo-database/

# Wait for deployments
echo -e "${GREEN}[INFO]${NC} Waiting for deployments to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment --all -n demo 2>/dev/null || \
    echo -e "${YELLOW}[WARN]${NC} Some deployments are not ready yet"

echo ""
echo "============================================"
echo "Demo applications deployed!"
echo "============================================"
echo ""
echo "Access frontend:"
echo "  kubectl port-forward -n demo svc/frontend 3000:80"
echo "  Then visit: http://localhost:3000"
echo ""
echo "View pods:"
echo "  kubectl get pods -n demo"
echo "============================================"
