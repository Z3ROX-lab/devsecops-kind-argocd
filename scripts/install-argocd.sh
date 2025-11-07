#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ARGOCD_VERSION="${ARGOCD_VERSION:-v2.9.3}"
NAMESPACE="argocd"

echo -e "${GREEN}=== Installing ArgoCD ===${NC}"

# Create namespace
echo -e "${GREEN}Creating namespace '${NAMESPACE}'...${NC}"
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
echo -e "${GREEN}Installing ArgoCD ${ARGOCD_VERSION}...${NC}"
kubectl apply -n "${NAMESPACE}" -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

# Wait for ArgoCD to be ready
echo -e "${GREEN}Waiting for ArgoCD to be ready...${NC}"
kubectl wait --for=condition=Available deployment --all -n "${NAMESPACE}" --timeout=600s

# Patch ArgoCD server service to use NodePort
echo -e "${GREEN}Configuring ArgoCD service...${NC}"
kubectl patch svc argocd-server -n "${NAMESPACE}" -p '{"spec": {"type": "NodePort"}}'

# Get initial admin password
echo -e "${GREEN}Getting ArgoCD admin password...${NC}"
ARGOCD_PASSWORD=$(kubectl -n "${NAMESPACE}" get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)

echo -e "${GREEN}✓ ArgoCD installed successfully!${NC}"
echo -e "${YELLOW}========================================${NC}"
echo -e "${GREEN}ArgoCD Login Information:${NC}"
echo -e "${YELLOW}Username:${NC} admin"
echo -e "${YELLOW}Password:${NC} ${ARGOCD_PASSWORD}"
echo -e "${YELLOW}========================================${NC}"
echo -e "${GREEN}To access ArgoCD UI, run:${NC}"
echo -e "kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo -e "Then visit: https://localhost:8080"
