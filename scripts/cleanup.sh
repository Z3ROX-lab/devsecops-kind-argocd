#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

CLUSTER_NAME="${CLUSTER_NAME:-devsecops-cluster}"

echo -e "${YELLOW}=== Cleanup DevSecOps Environment ===${NC}"
echo -e "${RED}This will delete the KIND cluster '${CLUSTER_NAME}'${NC}"
read -p "Are you sure? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}Cleanup cancelled.${NC}"
    exit 0
fi

if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
    echo -e "${YELLOW}Deleting cluster '${CLUSTER_NAME}'...${NC}"
    kind delete cluster --name "${CLUSTER_NAME}"
    echo -e "${GREEN}✓ Cluster deleted successfully!${NC}"
else
    echo -e "${YELLOW}Cluster '${CLUSTER_NAME}' not found.${NC}"
fi
