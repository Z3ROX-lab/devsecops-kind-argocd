#!/bin/bash
# Setup script for DevSecOps KIND ArgoCD pipeline
# This script sets up the complete infrastructure

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
CLUSTER_NAME="devsecops"
KIND_CONFIG="kind/cluster-config.yaml"
ARGOCD_VERSION="stable"

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_prerequisites() {
    log_info "Checking prerequisites..."

    # Check Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed. Please install Docker first."
        exit 1
    fi

    # Check kubectl
    if ! command -v kubectl &> /dev/null; then
        log_error "kubectl is not installed. Please install kubectl first."
        exit 1
    fi

    # Check KIND
    if ! command -v kind &> /dev/null; then
        log_error "KIND is not installed. Please install KIND first."
        exit 1
    fi

    # Check Helm (optional)
    if ! command -v helm &> /dev/null; then
        log_warn "Helm is not installed. Some features may not be available."
    fi

    log_info "All prerequisites are met!"
}

create_kind_cluster() {
    log_info "Creating KIND cluster: $CLUSTER_NAME..."

    # Check if cluster already exists
    if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
        log_warn "Cluster $CLUSTER_NAME already exists. Deleting..."
        kind delete cluster --name "$CLUSTER_NAME"
    fi

    # Create cluster
    kind create cluster --config "$KIND_CONFIG" --name "$CLUSTER_NAME"

    # Wait for cluster to be ready
    log_info "Waiting for cluster to be ready..."
    kubectl wait --for=condition=Ready nodes --all --timeout=300s

    log_info "KIND cluster created successfully!"
}

install_ingress_controller() {
    log_info "Installing NGINX Ingress Controller..."

    kubectl apply -f kind/ingress-config.yaml

    # Wait for ingress controller to be ready
    log_info "Waiting for ingress controller..."
    kubectl wait --namespace ingress-nginx \
        --for=condition=ready pod \
        --selector=app.kubernetes.io/component=controller \
        --timeout=300s

    log_info "Ingress controller installed successfully!"
}

install_argocd() {
    log_info "Installing ArgoCD..."

    # Create namespace
    kubectl create namespace argocd || true

    # Install ArgoCD
    kubectl apply -n argocd -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

    # Apply custom configuration
    kubectl apply -f argocd/base/rbac.yaml

    # Wait for ArgoCD to be ready
    log_info "Waiting for ArgoCD to be ready..."
    kubectl wait --namespace argocd \
        --for=condition=ready pod \
        --selector=app.kubernetes.io/name=argocd-server \
        --timeout=600s

    # Get initial admin password
    log_info "ArgoCD installed successfully!"
    echo ""
    echo "============================================"
    echo "ArgoCD Admin Password:"
    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
    echo ""
    echo "============================================"
    echo ""
    echo "Access ArgoCD UI:"
    echo "  kubectl port-forward svc/argocd-server -n argocd 8080:443"
    echo "  Then visit: https://localhost:8080"
    echo "  Username: admin"
    echo "============================================"
}

create_namespaces() {
    log_info "Creating namespaces..."

    kubectl create namespace demo || true
    kubectl create namespace security || true
    kubectl create namespace monitoring || true

    # Apply namespace manifests
    kubectl apply -f manifests/namespaces/ 2>/dev/null || true

    log_info "Namespaces created successfully!"
}

deploy_demo_apps() {
    log_info "Deploying demo applications..."

    # Deploy frontend
    kubectl apply -f apps/demo-frontend/

    # Deploy backend
    kubectl apply -f apps/demo-backend/

    # Deploy database
    kubectl apply -f apps/demo-database/

    log_info "Demo applications deployed!"
}

deploy_security_tools() {
    log_info "Deploying security tools..."

    # Deploy Trivy
    kubectl apply -f security/trivy/ || log_warn "Trivy deployment skipped"

    # Deploy Falco
    kubectl apply -f security/falco/ || log_warn "Falco deployment skipped"

    # Deploy OPA
    kubectl apply -f security/opa/ || log_warn "OPA deployment skipped"

    log_info "Security tools deployed!"
}

wait_for_deployments() {
    log_info "Waiting for all deployments to be ready..."

    # Wait for demo apps
    kubectl wait --for=condition=available --timeout=300s deployment --all -n demo 2>/dev/null || log_warn "Some demo deployments are not ready yet"

    # Wait for security tools
    kubectl wait --for=condition=available --timeout=300s deployment --all -n security 2>/dev/null || log_warn "Some security deployments are not ready yet"

    log_info "Deployments are ready!"
}

display_status() {
    log_info "Cluster Status:"
    echo ""
    echo "Nodes:"
    kubectl get nodes
    echo ""
    echo "Pods (all namespaces):"
    kubectl get pods --all-namespaces
    echo ""
    echo "Services (all namespaces):"
    kubectl get svc --all-namespaces
    echo ""
}

main() {
    echo ""
    echo "============================================"
    echo "  DevSecOps KIND ArgoCD Setup"
    echo "============================================"
    echo ""

    check_prerequisites
    create_kind_cluster
    install_ingress_controller
    install_argocd
    create_namespaces
    deploy_demo_apps
    deploy_security_tools
    wait_for_deployments
    display_status

    echo ""
    echo "============================================"
    echo "  Setup Complete!"
    echo "============================================"
    echo ""
    echo "Next steps:"
    echo "  1. Access ArgoCD UI: kubectl port-forward svc/argocd-server -n argocd 8080:443"
    echo "  2. Access demo app: kubectl port-forward -n demo svc/frontend 3000:80"
    echo "  3. View logs: kubectl logs -f <pod-name> -n <namespace>"
    echo ""
}

# Run main function
main "$@"
