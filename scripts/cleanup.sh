#!/bin/bash
# Cleanup script for DevSecOps KIND ArgoCD pipeline

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

CLUSTER_NAME="devsecops"

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

delete_cluster() {
    log_info "Deleting KIND cluster: $CLUSTER_NAME..."

    if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
        kind delete cluster --name "$CLUSTER_NAME"
        log_info "Cluster deleted successfully!"
    else
        log_warn "Cluster $CLUSTER_NAME does not exist"
    fi
}

cleanup_docker() {
    log_info "Cleaning up Docker resources..."

    # Remove dangling images
    docker image prune -f || true

    # Remove unused volumes
    docker volume prune -f || true

    log_info "Docker cleanup complete!"
}

main() {
    echo ""
    echo "============================================"
    echo "  DevSecOps KIND ArgoCD Cleanup"
    echo "============================================"
    echo ""

    # Confirm deletion
    read -p "Are you sure you want to delete the cluster and cleanup resources? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "Cleanup cancelled"
        exit 0
    fi

    delete_cluster
    cleanup_docker

    echo ""
    echo "============================================"
    echo "  Cleanup Complete!"
    echo "============================================"
    echo ""
}

main "$@"
