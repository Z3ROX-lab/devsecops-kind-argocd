.PHONY: help create-cluster delete-cluster install-argocd install-security deploy-apps clean all status

CLUSTER_NAME ?= devsecops-cluster

# Colors
GREEN  := \033[0;32m
YELLOW := \033[1;33m
NC     := \033[0m # No Color

help: ## Show this help message
	@echo "$(GREEN)DevSecOps KIND ArgoCD - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

all: create-cluster install-argocd install-security ## Setup complete environment

create-cluster: ## Create KIND cluster
	@echo "$(GREEN)Creating KIND cluster...$(NC)"
	@./scripts/setup-kind-cluster.sh

delete-cluster: ## Delete KIND cluster
	@echo "$(YELLOW)Deleting KIND cluster...$(NC)"
	@./scripts/cleanup.sh

install-argocd: ## Install ArgoCD
	@echo "$(GREEN)Installing ArgoCD...$(NC)"
	@./scripts/install-argocd.sh

install-security: ## Install security tools (Trivy, Falco, OPA)
	@echo "$(GREEN)Installing security tools...$(NC)"
	@./scripts/install-security-tools.sh

deploy-apps: ## Deploy demo applications via ArgoCD
	@echo "$(GREEN)Deploying applications...$(NC)"
	@kubectl apply -f k8s/argocd/app-of-apps.yaml
	@echo "$(GREEN)Applications deployed. Check ArgoCD UI for sync status.$(NC)"

port-forward-argocd: ## Port-forward ArgoCD UI to localhost:8080
	@echo "$(GREEN)Port-forwarding ArgoCD UI to https://localhost:8080$(NC)"
	@kubectl port-forward svc/argocd-server -n argocd 8080:443

get-argocd-password: ## Get ArgoCD admin password
	@echo "$(GREEN)ArgoCD Admin Password:$(NC)"
	@kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo

status: ## Show cluster status
	@echo "$(GREEN)=== Cluster Status ===$(NC)"
	@kubectl get nodes
	@echo ""
	@echo "$(GREEN)=== Namespaces ===$(NC)"
	@kubectl get namespaces
	@echo ""
	@echo "$(GREEN)=== ArgoCD Applications ===$(NC)"
	@kubectl get applications -n argocd 2>/dev/null || echo "ArgoCD not installed"
	@echo ""
	@echo "$(GREEN)=== Security Tools Status ===$(NC)"
	@echo "Trivy Operator:"
	@kubectl get pods -n trivy-system 2>/dev/null || echo "  Not installed"
	@echo "Falco:"
	@kubectl get pods -n falco 2>/dev/null || echo "  Not installed"
	@echo "Gatekeeper:"
	@kubectl get pods -n gatekeeper-system 2>/dev/null || echo "  Not installed"

scan-vulnerabilities: ## Run Trivy scan on demo app
	@echo "$(GREEN)Scanning for vulnerabilities...$(NC)"
	@kubectl get vulnerabilityreports -n demo -o wide

clean: delete-cluster ## Clean up everything (delete cluster)

validate-manifests: ## Validate Kubernetes manifests
	@echo "$(GREEN)Validating Kubernetes manifests...$(NC)"
	@for file in $$(find k8s/demo-app -name "*.yaml"); do \
		echo "Validating $$file"; \
		kubectl apply --dry-run=client -f $$file || exit 1; \
	done
	@echo "$(GREEN)All manifests are valid!$(NC)"

lint-yaml: ## Lint YAML files
	@echo "$(GREEN)Linting YAML files...$(NC)"
	@yamllint k8s/ || echo "$(YELLOW)yamllint not installed. Install with: pip install yamllint$(NC)"

check-tools: ## Check if required tools are installed
	@echo "$(GREEN)Checking required tools...$(NC)"
	@command -v kind >/dev/null 2>&1 || echo "$(YELLOW)⚠ KIND not installed$(NC)"
	@command -v kubectl >/dev/null 2>&1 || echo "$(YELLOW)⚠ kubectl not installed$(NC)"
	@command -v helm >/dev/null 2>&1 || echo "$(YELLOW)⚠ Helm not installed$(NC)"
	@command -v docker >/dev/null 2>&1 || echo "$(YELLOW)⚠ Docker not installed$(NC)"
	@echo "$(GREEN)Tool check complete!$(NC)"
