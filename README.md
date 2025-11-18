# DevSecOps KIND ArgoCD Pipeline

> Complete DevSecOps pipeline using Kubernetes IN Docker (KIND) and ArgoCD for GitOps-based continuous delivery with integrated security.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.28+-blue.svg)](https://kubernetes.io/)
[![ArgoCD](https://img.shields.io/badge/ArgoCD-2.9+-green.svg)](https://argo-cd.readthedocs.io/)

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Demo Applications](#demo-applications)
- [Security Tools](#security-tools)
- [Project Structure](#project-structure)
- [Usage](#usage)
- [CI/CD Pipeline](#cicd-pipeline)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Overview

This project demonstrates a complete DevSecOps pipeline that integrates security at every stage of the development lifecycle. It uses:

- **KIND (Kubernetes IN Docker)**: Local Kubernetes clusters for development and testing
- **ArgoCD**: GitOps continuous delivery for Kubernetes
- **Security Tools**: Trivy, Falco, OPA for comprehensive security scanning
- **Demo Applications**: Real-world examples showcasing the pipeline

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Developer Workstation                    │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │   Git    │  │  Docker  │  │   KIND   │  │  kubectl │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│              KIND Kubernetes Cluster (Local)                 │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                    Control Plane                      │  │
│  └──────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  ArgoCD                                               │  │
│  │  ┌────────┐  ┌────────┐  ┌────────┐  ┌────────┐    │  │
│  │  │ Server │  │  Repo  │  │  Dex   │  │  Redis │    │  │
│  │  └────────┘  └────────┘  └────────┘  └────────┘    │  │
│  └──────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Security Tools                                       │  │
│  │  ┌────────┐  ┌────────┐  ┌────────┐                 │  │
│  │  │ Trivy  │  │ Falco  │  │  OPA   │                 │  │
│  │  └────────┘  └────────┘  └────────┘                 │  │
│  └──────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Demo Applications                                    │  │
│  │  ┌────────┐  ┌────────┐  ┌────────┐                 │  │
│  │  │Frontend│  │Backend │  │Database│                 │  │
│  │  └────────┘  └────────┘  └────────┘                 │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## ✨ Features

### Core Features
- 🚀 **One-Command Setup**: Deploy entire infrastructure with a single script
- 🔄 **GitOps Workflow**: ArgoCD manages all deployments declaratively
- 🛡️ **Security-First**: Integrated security scanning and policy enforcement
- 🎭 **Multi-Environment**: Dev, Staging, and Production configurations
- 📊 **Monitoring**: Built-in observability and logging

### Security Features
- **Container Scanning**: Trivy for vulnerability detection
- **Runtime Security**: Falco for threat detection
- **Policy Enforcement**: Open Policy Agent (OPA) for compliance
- **Secret Management**: Sealed Secrets for encrypted credentials
- **Network Policies**: Kubernetes network segmentation

### Demo Applications
- **E-Commerce App**: Frontend (React) + Backend (Node.js) + Database (PostgreSQL)
- **Microservices Demo**: Multiple services showing service mesh integration
- **Vulnerable App**: Intentionally vulnerable app for security testing

## 📦 Prerequisites

### Required Tools
- **Docker**: 20.10+ ([Install](https://docs.docker.com/get-docker/))
- **kubectl**: 1.28+ ([Install](https://kubernetes.io/docs/tasks/tools/))
- **KIND**: 0.20+ ([Install](https://kind.sigs.k8s.io/docs/user/quick-start/#installation))
- **Helm**: 3.12+ ([Install](https://helm.sh/docs/intro/install/))

### Optional Tools
- **Trivy**: For local vulnerability scanning
- **ArgoCD CLI**: For ArgoCD management
- **k9s**: Terminal UI for Kubernetes

### System Requirements
- **OS**: Linux, macOS, or Windows (with WSL2)
- **RAM**: 8GB minimum (16GB recommended)
- **CPU**: 4 cores minimum
- **Disk**: 20GB free space

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/Z3ROX-lab/devsecops-kind-argocd.git
cd devsecops-kind-argocd
```

### 2. Setup the Cluster

```bash
# Create KIND cluster with custom configuration
./scripts/setup.sh

# Wait for cluster to be ready (2-3 minutes)
kubectl wait --for=condition=Ready nodes --all --timeout=300s
```

### 3. Deploy ArgoCD

```bash
# Install ArgoCD
./scripts/deploy-argocd.sh

# Get ArgoCD admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Access ArgoCD UI (in a new terminal)
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Visit: https://localhost:8080 (username: `admin`)

### 4. Deploy Demo Applications

```bash
# Deploy all demo applications
./scripts/deploy-demos.sh

# Or deploy individually
kubectl apply -f apps/demo-frontend/
kubectl apply -f apps/demo-backend/
kubectl apply -f apps/demo-database/
```

### 5. Deploy Security Tools

```bash
# Deploy security stack
./scripts/deploy-security.sh
```

### 6. Verify Deployment

```bash
# Check all pods
kubectl get pods --all-namespaces

# Check ArgoCD applications
kubectl get applications -n argocd

# Check services
kubectl get svc --all-namespaces
```

## 🎪 Demo Applications

### 1. E-Commerce Application

A full-stack e-commerce application demonstrating microservices architecture.

**Components:**
- **Frontend**: React SPA with Material-UI
- **Backend**: Node.js REST API
- **Database**: PostgreSQL with persistent storage
- **Cache**: Redis for session management

**Access:**
```bash
kubectl port-forward -n demo svc/frontend 3000:80
```
Visit: http://localhost:3000

**Features:**
- User authentication
- Product catalog
- Shopping cart
- Order management
- Payment simulation

### 2. Microservices Demo

Multiple interconnected services showcasing service mesh patterns.

**Services:**
- API Gateway
- User Service
- Product Service
- Order Service
- Notification Service

**Access:**
```bash
kubectl port-forward -n microservices svc/api-gateway 8080:80
```

**Features:**
- Service-to-service communication
- Circuit breakers
- Rate limiting
- Distributed tracing
- Canary deployments

### 3. Vulnerable Application (OWASP)

Intentionally vulnerable application for security testing and training.

**Vulnerabilities:**
- SQL Injection
- Cross-Site Scripting (XSS)
- Insecure Deserialization
- Broken Authentication
- Security Misconfiguration

**Access:**
```bash
kubectl port-forward -n vulnerable-app svc/vuln-app 9090:80
```

**⚠️ Warning**: Only use in isolated environments for educational purposes!

## 🛡️ Security Tools

### Trivy (Vulnerability Scanner)

Scans container images for vulnerabilities.

```bash
# Scan an image
trivy image nginx:latest

# Scan with severity filter
trivy image --severity HIGH,CRITICAL nginx:latest

# Generate report
trivy image -f json -o report.json nginx:latest
```

### Falco (Runtime Security)

Monitors runtime behavior and detects threats.

```bash
# View Falco logs
kubectl logs -n falco -l app=falco

# Check Falco rules
kubectl get configmap -n falco falco-rules -o yaml
```

**Common Alerts:**
- Unexpected process execution
- Sensitive file access
- Network connections to suspicious IPs
- Privilege escalation attempts

### OPA (Policy Enforcement)

Enforces policies for admission control.

```bash
# Test a policy
kubectl apply -f security/opa/policies/test-pod.yaml

# View policy violations
kubectl get events --field-selector reason=FailedAdmission
```

**Default Policies:**
- Prevent privileged containers
- Require resource limits
- Enforce label standards
- Block latest tags
- Require security contexts

## 📁 Project Structure

```
devsecops-kind-argocd/
├── apps/                          # Demo applications
│   ├── demo-frontend/            # React frontend application
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── ingress.yaml
│   ├── demo-backend/             # Node.js backend API
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── configmap.yaml
│   └── demo-database/            # PostgreSQL database
│       ├── statefulset.yaml
│       ├── service.yaml
│       └── pvc.yaml
├── argocd/                       # ArgoCD configurations
│   ├── base/                     # Base manifests
│   │   ├── install.yaml
│   │   └── rbac.yaml
│   └── overlays/                 # Environment-specific overlays
│       ├── dev/
│       ├── staging/
│       └── prod/
├── kind/                         # KIND cluster configs
│   ├── cluster-config.yaml      # Multi-node cluster configuration
│   └── ingress-config.yaml      # Ingress controller setup
├── security/                     # Security tools
│   ├── trivy/                   # Vulnerability scanning
│   │   ├── config.yaml
│   │   └── cronjob.yaml
│   ├── falco/                   # Runtime security
│   │   ├── deployment.yaml
│   │   └── rules.yaml
│   └── opa/                     # Policy enforcement
│       ├── deployment.yaml
│       └── policies/
├── pipelines/                    # CI/CD pipelines
│   ├── .github/
│   │   └── workflows/
│   │       ├── build.yaml
│   │       ├── scan.yaml
│   │       └── deploy.yaml
│   └── gitlab-ci.yaml           # GitLab CI alternative
├── manifests/                    # Kubernetes manifests
│   ├── namespaces/              # Namespace definitions
│   ├── networking/              # Network policies
│   └── monitoring/              # Monitoring stack
├── scripts/                      # Automation scripts
│   ├── setup.sh                 # Full setup script
│   ├── deploy-argocd.sh         # ArgoCD deployment
│   ├── deploy-demos.sh          # Demo apps deployment
│   ├── deploy-security.sh       # Security tools deployment
│   └── cleanup.sh               # Cleanup script
├── docs/                         # Documentation
│   ├── ARCHITECTURE.md          # Architecture details
│   ├── SECURITY.md              # Security guide
│   ├── DEMOS.md                 # Demo applications guide
│   └── TROUBLESHOOTING.md       # Common issues
├── README.md                     # This file
├── LICENSE                       # MIT License
└── CONTRIBUTING.md              # Contribution guidelines
```

## 🎯 Usage

### Managing the Cluster

```bash
# Start the cluster
kind create cluster --config kind/cluster-config.yaml --name devsecops

# Stop the cluster
kind delete cluster --name devsecops

# Get cluster info
kubectl cluster-info --context kind-devsecops
```

### Working with ArgoCD

```bash
# Login to ArgoCD CLI
argocd login localhost:8080

# Create an application
argocd app create my-app \
  --repo https://github.com/Z3ROX-lab/devsecops-kind-argocd.git \
  --path apps/demo-frontend \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace demo

# Sync an application
argocd app sync my-app

# Get application status
argocd app get my-app
```

### Running Security Scans

```bash
# Scan all images in cluster
./scripts/scan-cluster.sh

# Run OPA policy tests
./scripts/test-policies.sh

# Check Falco alerts
./scripts/check-falco-alerts.sh
```

### Monitoring and Debugging

```bash
# View all resources
kubectl get all --all-namespaces

# Check pod logs
kubectl logs -f <pod-name> -n <namespace>

# Execute into a pod
kubectl exec -it <pod-name> -n <namespace> -- /bin/bash

# Port forward to a service
kubectl port-forward svc/<service-name> -n <namespace> <local-port>:<remote-port>
```

## 🔄 CI/CD Pipeline

The project includes GitHub Actions workflows for complete CI/CD automation:

### Pipeline Stages

1. **Build**: Compile applications and build container images
2. **Test**: Run unit tests, integration tests, and linting
3. **Scan**: Security scanning with Trivy and SAST tools
4. **Deploy**: Deploy to KIND cluster via ArgoCD
5. **Verify**: Smoke tests and health checks

### Workflow Files

- `pipelines/.github/workflows/build.yaml`: Build and test workflow
- `pipelines/.github/workflows/scan.yaml`: Security scanning workflow
- `pipelines/.github/workflows/deploy.yaml`: Deployment workflow

### Triggering Pipelines

```bash
# Push to trigger build
git push origin main

# Create PR to trigger tests
gh pr create --title "New feature" --body "Description"

# Tag release to trigger deployment
git tag v1.0.0 && git push --tags
```

## 🎓 Learning Resources

### Tutorials
- [Getting Started Guide](docs/GETTING_STARTED.md)
- [Security Best Practices](docs/SECURITY.md)
- [Demo Walkthrough](docs/DEMOS.md)

### External Resources
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [KIND Documentation](https://kind.sigs.k8s.io/)
- [DevSecOps Best Practices](https://www.devsecops.org/)

## 🤝 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

### How to Contribute

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📧 Support

- **Issues**: [GitHub Issues](https://github.com/Z3ROX-lab/devsecops-kind-argocd/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Z3ROX-lab/devsecops-kind-argocd/discussions)
- **Email**: stefilou1971@gmail.com

## 🙏 Acknowledgments

- Kubernetes community for KIND
- Argo Project for ArgoCD
- Aqua Security for Trivy
- Falco Project for runtime security
- Open Policy Agent for policy enforcement

---

**Made with ❤️ by the DevSecOps community**
