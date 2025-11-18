# Contributing to DevSecOps KIND ArgoCD

First off, thank you for considering contributing to this project! It's people like you that make this project such a great tool for the DevSecOps community.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [Coding Standards](#coding-standards)
- [Testing Guidelines](#testing-guidelines)
- [Documentation](#documentation)

## Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code. Please report unacceptable behavior to stefilou1971@gmail.com.

### Our Standards

**Positive behavior includes:**
- Using welcoming and inclusive language
- Being respectful of differing viewpoints and experiences
- Gracefully accepting constructive criticism
- Focusing on what is best for the community
- Showing empathy towards other community members

**Unacceptable behavior includes:**
- Trolling, insulting/derogatory comments, and personal or political attacks
- Public or private harassment
- Publishing others' private information without explicit permission
- Other conduct which could reasonably be considered inappropriate

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps to reproduce the problem**
- **Provide specific examples**
- **Describe the behavior you observed and what you expected**
- **Include screenshots if relevant**
- **Include your environment details:**
  - OS and version
  - Kubernetes version
  - KIND version
  - Docker version
  - kubectl version

**Bug Report Template:**

```markdown
## Description
[Clear description of the bug]

## Steps to Reproduce
1.
2.
3.

## Expected Behavior
[What you expected to happen]

## Actual Behavior
[What actually happened]

## Environment
- OS:
- Kubernetes version:
- KIND version:
- Docker version:

## Logs
[Relevant logs or error messages]

## Screenshots
[If applicable]
```

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

- **Use a clear and descriptive title**
- **Provide a detailed description of the proposed enhancement**
- **Explain why this enhancement would be useful**
- **Provide examples of how it would be used**

**Enhancement Request Template:**

```markdown
## Feature Description
[Clear description of the feature]

## Use Case
[Why this feature would be useful]

## Proposed Solution
[How you think it should be implemented]

## Alternatives Considered
[Other approaches you've considered]

## Additional Context
[Screenshots, mockups, or other context]
```

### Your First Code Contribution

Unsure where to begin? You can start by looking through these issues:

- `good-first-issue` - Issues which should only require a few lines of code
- `help-wanted` - Issues which should be a bit more involved
- `documentation` - Documentation improvements

### Pull Requests

1. Fork the repo and create your branch from `main`
2. If you've added code, add tests
3. If you've changed APIs, update the documentation
4. Ensure the test suite passes
5. Make sure your code follows the existing style
6. Issue the pull request

## Development Setup

### Prerequisites

Make sure you have the following installed:

- Docker 20.10+
- kubectl 1.28+
- KIND 0.20+
- Helm 3.12+
- Git

### Setting Up Your Development Environment

```bash
# Clone your fork
git clone https://github.com/YOUR-USERNAME/devsecops-kind-argocd.git
cd devsecops-kind-argocd

# Add upstream remote
git remote add upstream https://github.com/Z3ROX-lab/devsecops-kind-argocd.git

# Create a branch for your changes
git checkout -b feature/your-feature-name

# Set up the development cluster
./scripts/setup.sh
```

### Making Changes

```bash
# Make your changes
# ...

# Test your changes
./scripts/deploy-demos.sh

# Verify everything works
kubectl get pods --all-namespaces
```

### Running Tests

```bash
# Lint Kubernetes manifests
kubectl apply --dry-run=client -f apps/

# Test OPA policies
opa test security/opa/policies/ -v

# Run security scans
trivy config .
```

## Pull Request Process

1. **Update Documentation**: Update the README.md or relevant documentation with details of changes

2. **Update CHANGELOG**: Add a note to CHANGELOG.md under "Unreleased" section

3. **Follow Commit Guidelines**:
   - Use the present tense ("Add feature" not "Added feature")
   - Use the imperative mood ("Move cursor to..." not "Moves cursor to...")
   - Limit the first line to 72 characters or less
   - Reference issues and pull requests liberally after the first line

   **Commit Message Format:**
   ```
   <type>(<scope>): <subject>

   <body>

   <footer>
   ```

   **Types:**
   - `feat`: New feature
   - `fix`: Bug fix
   - `docs`: Documentation changes
   - `style`: Formatting changes
   - `refactor`: Code refactoring
   - `test`: Adding tests
   - `chore`: Maintenance tasks

   **Example:**
   ```
   feat(security): add Falco custom rules for container escape detection

   - Added new Falco rules to detect container escape attempts
   - Integrated rules with existing security monitoring
   - Updated documentation with rule descriptions

   Closes #123
   ```

4. **Code Review**: Your PR will be reviewed by maintainers. Be open to feedback and make requested changes

5. **Merge**: Once approved, a maintainer will merge your PR

## Coding Standards

### Kubernetes Manifests

- Use YAML for all Kubernetes manifests
- Follow Kubernetes best practices
- Include resource limits and requests
- Add proper labels and annotations
- Use security contexts appropriately

**Example:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
  namespace: demo
  labels:
    app: my-app
    version: v1.0.0
spec:
  replicas: 3
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
      containers:
        - name: app
          image: my-app:1.0.0
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              cpu: 500m
              memory: 512Mi
```

### Shell Scripts

- Use bash for all scripts
- Include shebang: `#!/bin/bash`
- Use `set -e` to exit on errors
- Add comments for complex logic
- Use meaningful variable names
- Include error handling

**Example:**
```bash
#!/bin/bash
set -e

# Colors for output
GREEN='\033[0;32m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

main() {
    log_info "Starting deployment..."
    # Your code here
}

main "$@"
```

### OPA Policies

- Write clear, readable Rego code
- Include comments explaining policy intent
- Add test cases for all policies
- Follow OPA best practices

### Documentation

- Use Markdown for all documentation
- Include code examples
- Add screenshots where helpful
- Keep documentation up to date with code changes

## Testing Guidelines

### Unit Tests

- Write tests for all OPA policies
- Test edge cases
- Use descriptive test names

**Example OPA Test:**
```rego
test_deny_privileged_container {
    deny["Privileged container not allowed: nginx"] with input as {
        "request": {
            "object": {
                "spec": {
                    "containers": [{
                        "name": "nginx",
                        "securityContext": {
                            "privileged": true
                        }
                    }]
                }
            }
        }
    }
}
```

### Integration Tests

- Test complete workflows
- Verify cross-component interactions
- Include cleanup steps

### Security Tests

- Run Trivy scans
- Test OPA policies
- Verify RBAC configurations
- Check for exposed secrets

## Documentation

### When to Update Documentation

Update documentation when you:
- Add new features
- Change existing functionality
- Fix bugs that affect documented behavior
- Add new configuration options
- Change deployment procedures

### Documentation Style

- Use clear, concise language
- Include examples
- Add diagrams for complex concepts
- Keep formatting consistent
- Proofread before submitting

### Documentation Structure

```
docs/
├── ARCHITECTURE.md      # System architecture
├── SECURITY.md         # Security guidelines
├── DEMOS.md           # Demo applications
└── TROUBLESHOOTING.md # Common issues
```

## Community

### Getting Help

- GitHub Issues: For bugs and feature requests
- GitHub Discussions: For questions and general discussion
- Email: stefilou1971@gmail.com

### Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- GitHub contributors page

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to DevSecOps KIND ArgoCD! 🎉
