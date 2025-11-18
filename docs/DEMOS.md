# Demo Applications Guide

This guide provides detailed information about the demo applications included in this DevSecOps pipeline.

## Table of Contents

- [Overview](#overview)
- [E-Commerce Application](#e-commerce-application)
- [Microservices Demo](#microservices-demo)
- [Vulnerable Application](#vulnerable-application)
- [Deployment Instructions](#deployment-instructions)
- [Testing Guide](#testing-guide)
- [Troubleshooting](#troubleshooting)

## Overview

The demo applications showcase:

- **Kubernetes Best Practices**: Proper resource limits, health checks, security contexts
- **GitOps Workflow**: All deployments managed via ArgoCD
- **Security Integration**: Vulnerability scanning, runtime monitoring, policy enforcement
- **Real-World Scenarios**: Production-ready configurations

## E-Commerce Application

### Description

A full-stack e-commerce application demonstrating microservices architecture with frontend, backend, and database components.

### Architecture

```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │
       ▼
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│    Frontend     │────▶│     Backend     │────▶│   PostgreSQL    │
│  (React/Nginx)  │     │   (Node.js)     │     │    Database     │
└─────────────────┘     └─────────────────┘     └─────────────────┘
                               │
                               ▼
                        ┌─────────────────┐
                        │      Redis      │
                        │  (Session Cache)│
                        └─────────────────┘
```

### Components

#### Frontend

- **Technology**: React SPA served by Nginx
- **Port**: 80
- **Features**:
  - Product catalog browsing
  - Shopping cart management
  - User authentication
  - Responsive design
- **Security**:
  - Non-root user
  - Read-only root filesystem
  - Security headers enabled
  - No privileged access

#### Backend

- **Technology**: Node.js REST API
- **Port**: 8080
- **Features**:
  - RESTful API endpoints
  - Database connectivity
  - Session management
  - Business logic processing
- **Security**:
  - Non-root user
  - Read-only root filesystem
  - Environment-based configuration
  - Secret management via Kubernetes secrets

#### Database

- **Technology**: PostgreSQL 15
- **Port**: 5432
- **Features**:
  - Persistent storage
  - Automatic backups
  - Health monitoring
  - Performance tuning
- **Security**:
  - Non-root user
  - Encrypted credentials
  - Network policies
  - Resource limits

### Quick Start

```bash
# Deploy all components
kubectl apply -f apps/demo-frontend/
kubectl apply -f apps/demo-backend/
kubectl apply -f apps/demo-database/

# Wait for deployments
kubectl wait --for=condition=available --timeout=300s deployment --all -n demo

# Access the application
kubectl port-forward -n demo svc/frontend 3000:80

# Visit http://localhost:3000
```

### API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/products` | GET | List all products |
| `/api/products/:id` | GET | Get product details |
| `/api/cart` | GET | Get cart items |
| `/api/cart` | POST | Add item to cart |
| `/api/cart/:id` | DELETE | Remove item from cart |
| `/api/orders` | GET | List user orders |
| `/api/orders` | POST | Create new order |
| `/api/auth/login` | POST | User login |
| `/api/auth/register` | POST | User registration |

### Environment Variables

#### Frontend
- `BACKEND_URL`: Backend API URL
- `NODE_ENV`: Environment (development/production)

#### Backend
- `DATABASE_HOST`: PostgreSQL hostname
- `DATABASE_PORT`: PostgreSQL port
- `DATABASE_NAME`: Database name
- `DATABASE_USER`: Database username (from secret)
- `DATABASE_PASSWORD`: Database password (from secret)
- `REDIS_HOST`: Redis hostname
- `REDIS_PORT`: Redis port
- `LOG_LEVEL`: Logging level (info/debug/error)

### Scaling

```bash
# Scale frontend
kubectl scale deployment frontend -n demo --replicas=5

# Scale backend
kubectl scale deployment backend -n demo --replicas=10

# Enable HPA
kubectl apply -f apps/demo-backend/hpa.yaml
```

## Microservices Demo

### Description

Multiple interconnected services demonstrating service mesh patterns, distributed tracing, and inter-service communication.

### Services

1. **API Gateway**
   - Entry point for all requests
   - Request routing
   - Rate limiting
   - Authentication

2. **User Service**
   - User management
   - Authentication
   - Profile management

3. **Product Service**
   - Product catalog
   - Inventory management
   - Search functionality

4. **Order Service**
   - Order processing
   - Payment integration
   - Order tracking

5. **Notification Service**
   - Email notifications
   - SMS alerts
   - Push notifications

### Deployment

```bash
# Deploy all microservices
kubectl apply -f apps/microservices/

# Verify deployment
kubectl get pods -n microservices

# Access API Gateway
kubectl port-forward -n microservices svc/api-gateway 8080:80
```

### Service Mesh Integration

The microservices demo works with Istio or Linkerd for:

- Traffic management
- Service discovery
- Load balancing
- Circuit breaking
- Retry logic
- Observability

### Testing Inter-Service Communication

```bash
# Test API Gateway
curl http://localhost:8080/health

# Test user service through gateway
curl http://localhost:8080/api/users

# Test product service
curl http://localhost:8080/api/products

# Create order (requires authentication)
curl -X POST http://localhost:8080/api/orders \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"product_id": "123", "quantity": 2}'
```

## Vulnerable Application

### ⚠️ Warning

**This application is intentionally vulnerable and should ONLY be used in isolated environments for educational and testing purposes.**

### Description

An intentionally vulnerable web application based on OWASP Top 10 vulnerabilities for security testing and training.

### Vulnerabilities Included

1. **SQL Injection**
   - Unsanitized database queries
   - Login bypass
   - Data extraction

2. **Cross-Site Scripting (XSS)**
   - Reflected XSS
   - Stored XSS
   - DOM-based XSS

3. **Insecure Deserialization**
   - Object injection
   - Remote code execution

4. **Broken Authentication**
   - Weak passwords
   - Session fixation
   - Missing 2FA

5. **Security Misconfiguration**
   - Default credentials
   - Exposed admin panels
   - Verbose error messages

6. **Sensitive Data Exposure**
   - Unencrypted data transmission
   - Hardcoded credentials
   - Information leakage

### Deployment

```bash
# Deploy to isolated namespace
kubectl create namespace vulnerable-app

# Apply network policies first (isolation)
kubectl apply -f security/network-policies/vulnerable-app-isolation.yaml

# Deploy application
kubectl apply -f apps/vulnerable-app/

# Access (only from within cluster or via port-forward)
kubectl port-forward -n vulnerable-app svc/vuln-app 9090:80
```

### Security Testing Scenarios

#### Scenario 1: SQL Injection
```bash
# Login with SQL injection
curl -X POST http://localhost:9090/login \
  -d "username=admin' OR '1'='1&password=anything"
```

#### Scenario 2: XSS
```bash
# Submit XSS payload
curl -X POST http://localhost:9090/comment \
  -d "comment=<script>alert('XSS')</script>"
```

#### Scenario 3: Security Scanning
```bash
# Run Trivy scan
trivy image vulnerable-app:latest

# Run OWASP ZAP
zap-cli quick-scan http://localhost:9090
```

### Educational Use

This vulnerable app is perfect for:

- Security training workshops
- Penetration testing practice
- Vulnerability scanning demonstrations
- DevSecOps pipeline testing
- Security tool validation

## Deployment Instructions

### Using kubectl

```bash
# Deploy specific application
kubectl apply -f apps/demo-frontend/

# Deploy all applications
for app in apps/demo-*; do
    kubectl apply -f "$app/"
done

# Verify deployments
kubectl get deployments -n demo
kubectl get pods -n demo
kubectl get svc -n demo
```

### Using ArgoCD

```bash
# Create ArgoCD application
argocd app create demo-app \
  --repo https://github.com/Z3ROX-lab/devsecops-kind-argocd.git \
  --path apps/demo-frontend \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace demo \
  --sync-policy automated

# Sync application
argocd app sync demo-app

# Check status
argocd app get demo-app
```

### Using Helm (if charts are created)

```bash
# Install with Helm
helm install demo-app ./charts/demo-app \
  --namespace demo \
  --create-namespace \
  --values values.yaml
```

## Testing Guide

### Health Checks

```bash
# Check frontend health
kubectl exec -n demo deployment/frontend -- curl -s http://localhost/health

# Check backend health
kubectl exec -n demo deployment/backend -- curl -s http://localhost:8080/health

# Check database health
kubectl exec -n demo statefulset/database -- pg_isready
```

### Load Testing

```bash
# Install k6 or hey for load testing
# Using hey
hey -n 1000 -c 10 http://localhost:3000

# Using k6
k6 run loadtest.js
```

### Integration Testing

```bash
# Run integration test suite
kubectl apply -f tests/integration-tests-job.yaml

# Check test results
kubectl logs -n demo job/integration-tests
```

## Troubleshooting

### Common Issues

#### Pods not starting

```bash
# Check pod status
kubectl describe pod <pod-name> -n demo

# Check logs
kubectl logs <pod-name> -n demo

# Check events
kubectl get events -n demo --sort-by='.lastTimestamp'
```

#### Database connection issues

```bash
# Test database connectivity
kubectl exec -n demo deployment/backend -- nc -zv database 5432

# Check database logs
kubectl logs -n demo statefulset/database

# Verify secrets
kubectl get secret -n demo database-secrets -o yaml
```

#### Service not accessible

```bash
# Check service endpoints
kubectl get endpoints -n demo

# Test service from within cluster
kubectl run test --rm -it --image=busybox -- sh
# then: wget -O- http://frontend.demo.svc.cluster.local
```

### Debugging Commands

```bash
# Get detailed pod information
kubectl get pod <pod-name> -n demo -o yaml

# Execute shell in pod
kubectl exec -it <pod-name> -n demo -- /bin/sh

# Port forward for local testing
kubectl port-forward <pod-name> -n demo 8080:8080

# View resource usage
kubectl top pods -n demo
kubectl top nodes
```

### Performance Issues

```bash
# Check resource limits
kubectl describe pod <pod-name> -n demo | grep -A 5 Limits

# View HPA status
kubectl get hpa -n demo

# Check node resources
kubectl describe nodes
```

## Next Steps

1. Explore ArgoCD UI for GitOps workflows
2. Run security scans with Trivy and Falco
3. Test OPA policies with different configurations
4. Set up monitoring with Prometheus and Grafana
5. Implement custom applications based on these demos

For more information, see:
- [README.md](../README.md) - Main project documentation
- [SECURITY.md](SECURITY.md) - Security best practices
- [ARCHITECTURE.md](ARCHITECTURE.md) - Architectural details
