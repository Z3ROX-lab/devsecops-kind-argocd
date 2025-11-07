#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Installing Security Tools ===${NC}"

# Install Trivy Operator for vulnerability scanning
echo -e "${GREEN}Installing Trivy Operator...${NC}"
kubectl create namespace trivy-system --dry-run=client -o yaml | kubectl apply -f -

helm repo add aqua https://aquasecurity.github.io/helm-charts/ 2>/dev/null || true
helm repo update

if ! helm list -n trivy-system | grep -q trivy-operator; then
    helm install trivy-operator aqua/trivy-operator \
      --namespace trivy-system \
      --create-namespace \
      --set="trivy.ignoreUnfixed=true"
    echo -e "${GREEN}✓ Trivy Operator installed${NC}"
else
    echo -e "${YELLOW}Trivy Operator already installed${NC}"
fi

# Install Falco for runtime security
echo -e "${GREEN}Installing Falco...${NC}"
kubectl create namespace falco --dry-run=client -o yaml | kubectl apply -f -

helm repo add falcosecurity https://falcosecurity.github.io/charts 2>/dev/null || true
helm repo update

if ! helm list -n falco | grep -q falco; then
    helm install falco falcosecurity/falco \
      --namespace falco \
      --create-namespace \
      --set tty=true
    echo -e "${GREEN}✓ Falco installed${NC}"
else
    echo -e "${YELLOW}Falco already installed${NC}"
fi

# Install OPA Gatekeeper for policy enforcement
echo -e "${GREEN}Installing OPA Gatekeeper...${NC}"
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/release-3.14/deploy/gatekeeper.yaml

echo -e "${GREEN}Waiting for Gatekeeper to be ready...${NC}"
kubectl wait --for=condition=Available deployment --all -n gatekeeper-system --timeout=300s

echo -e "${GREEN}✓ All security tools installed successfully!${NC}"
