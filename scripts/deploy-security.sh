#!/bin/bash
# Script to deploy security tools

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}[INFO]${NC} Deploying security tools..."

# Create namespace
kubectl create namespace security || true

# Deploy Trivy
echo -e "${GREEN}[INFO]${NC} Deploying Trivy..."
kubectl apply -f security/trivy/ || echo -e "${YELLOW}[WARN]${NC} Trivy deployment failed"

# Deploy Falco
echo -e "${GREEN}[INFO]${NC} Deploying Falco..."
kubectl apply -f security/falco/ || echo -e "${YELLOW}[WARN]${NC} Falco deployment failed"

# Deploy OPA
echo -e "${GREEN}[INFO]${NC} Deploying OPA..."
kubectl apply -f security/opa/ || echo -e "${YELLOW}[WARN]${NC} OPA deployment failed"

echo ""
echo "============================================"
echo "Security tools deployed!"
echo "============================================"
echo ""
echo "View security pods:"
echo "  kubectl get pods -n security"
echo ""
echo "View Falco logs:"
echo "  kubectl logs -n security -l app=falco"
echo ""
echo "Access OPA:"
echo "  kubectl port-forward -n security svc/opa 8181:8181"
echo "============================================"
