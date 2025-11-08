# DevSecOps KIND ArgoCD

[![Security Scanning](https://github.com/Z3ROX-lab/devsecops-kind-argocd/actions/workflows/security-scan.yaml/badge.svg)](https://github.com/Z3ROX-lab/devsecops-kind-argocd/actions/workflows/security-scan.yaml)
[![CI Pipeline](https://github.com/Z3ROX-lab/devsecops-kind-argocd/actions/workflows/ci.yaml/badge.svg)](https://github.com/Z3ROX-lab/devsecops-kind-argocd/actions/workflows/ci.yaml)

Une plateforme DevSecOps complète utilisant Kubernetes (KIND) et ArgoCD avec intégration de sécurité dès la conception.

## 🎯 Objectifs

Ce projet fournit un environnement de développement Kubernetes local avec :

- **Kubernetes local** via KIND (Kubernetes IN Docker)
- **GitOps** avec ArgoCD pour le déploiement continu
- **Sécurité intégrée** avec scanning de vulnérabilités, analyse de code et politiques
- **Pipeline CI/CD** automatisé avec contrôles de sécurité
- **Monitoring de sécurité** en temps réel avec Falco
- **Policies as Code** avec OPA Gatekeeper

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    GitHub Repository                     │
│                                                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   Security   │  │   CI/CD      │  │  K8s/Apps    │ │
│  │   Scanning   │  │   Pipeline   │  │  Manifests   │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│              KIND Cluster (Local K8s)                    │
│                                                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │                    ArgoCD                         │  │
│  │              (GitOps Operator)                    │  │
│  └──────────────────────────────────────────────────┘  │
│                          │                              │
│  ┌───────────────────┬───┴────────┬──────────────────┐ │
│  │                   │            │                  │ │
│  ▼                   ▼            ▼                  ▼ │
│  ┌────────────┐  ┌────────┐  ┌────────┐  ┌──────────┐│
│  │   Trivy    │  │ Falco  │  │  OPA   │  │Demo Apps ││
│  │  Operator  │  │        │  │Gateway │  │          ││
│  │            │  │        │  │keeper  │  │          ││
│  └────────────┘  └────────┘  └────────┘  └──────────┘│
│   Vulns Scan     Runtime      Policies    Applications│
└─────────────────────────────────────────────────────────┘
```

## 📋 Prérequis

- [Docker](https://docs.docker.com/get-docker/) (20.10+)
- [KIND](https://kind.sigs.k8s.io/docs/user/quick-start/#installation) (0.20+)
- [kubectl](https://kubernetes.io/docs/tasks/tools/) (1.28+)
- [Helm](https://helm.sh/docs/intro/install/) (3.12+)
- Make (optionnel mais recommandé)

**Guide d'installation détaillé** : [docs/INSTALLATION.md](docs/INSTALLATION.md)

## 🚀 Démarrage rapide

### 🪟 Windows 11 / PowerShell

**Guide complet** : [WINDOWS_README.md](WINDOWS_README.md) | [docs/WINDOWS_GUIDE.md](docs/WINDOWS_GUIDE.md)

```powershell
# 1. PowerShell en Administrateur
.\scripts\install-windows.ps1

# 2. Démarrer Docker Desktop

# 3. Créer l'environnement
.\scripts\setup-windows.ps1

# 4. Accéder à ArgoCD (nouveau terminal)
kubectl port-forward svc/argocd-server -n argocd 8080:443
# https://localhost:8080
```

### 🐧 Linux / macOS

#### Option 1 : Utiliser Make (Recommandé)

```bash
# Vérifier les outils installés
make check-tools

# Créer l'environnement complet
make all

# Obtenir le mot de passe ArgoCD
make get-argocd-password

# Accéder à l'interface ArgoCD
make port-forward-argocd
# Puis ouvrir https://localhost:8080
```

#### Option 2 : Scripts manuels

```bash
# 1. Créer le cluster KIND
./scripts/setup-kind-cluster.sh

# 2. Installer ArgoCD
./scripts/install-argocd.sh

# 3. Installer les outils de sécurité
./scripts/install-security-tools.sh

# 4. Déployer les applications
kubectl apply -f k8s/argocd/app-of-apps.yaml
```

## 🔐 Outils de sécurité intégrés

### 1. Trivy Operator
- Scan automatique des vulnérabilités dans les images
- Analyse de configuration Kubernetes
- Génération de rapports CIS Benchmark

```bash
# Voir les vulnérabilités détectées
kubectl get vulnerabilityreports -A
```

### 2. Falco
- Détection d'anomalies runtime
- Alertes sur comportements suspects
- Monitoring des appels système

```bash
# Voir les logs Falco
kubectl logs -n falco -l app.kubernetes.io/name=falco
```

### 3. OPA Gatekeeper
- Application de politiques de sécurité
- Validation des manifests avant déploiement
- Conformité automatisée

```bash
# Voir les contraintes actives
kubectl get constraints
```

## 🔄 Pipeline CI/CD

Le projet inclut deux workflows GitHub Actions :

### Security Scanning (`security-scan.yaml`)
- **Secret Detection** : TruffleHog pour détecter les secrets exposés
- **SAST** : Semgrep pour l'analyse statique du code
- **Kubernetes Security** : Kubesec et Checkov
- **Container Scanning** : Trivy pour les images et configurations
- **Policy Validation** : OPA Conftest
- **Dependency Check** : Snyk pour les vulnérabilités

### CI Pipeline (`ci.yaml`)
- **Linting** : Validation YAML
- **Validation** : Vérification des manifests Kubernetes
- **Tests** : Shellcheck sur les scripts
- **Integration** : Test de déploiement sur cluster KIND

## 📁 Structure du projet

```
devsecops-kind-argocd/
├── .github/
│   └── workflows/                 # GitHub Actions CI/CD
│       ├── ci.yaml               # Pipeline d'intégration
│       └── security-scan.yaml    # Scans de sécurité
├── docs/                          # Documentation
│   ├── GETTING_STARTED.md        # Guide de démarrage
│   ├── SECURITY.md               # Guide de sécurité
│   ├── INSTALLATION.md           # Installation des outils
│   └── SNYK_SETUP.md             # Configuration Snyk
├── k8s/
│   ├── argocd/                   # Configuration ArgoCD
│   │   └── app-of-apps.yaml
│   ├── apps/                     # Définitions d'applications ArgoCD
│   │   ├── demo-app.yaml
│   │   ├── nodejs-app.yaml
│   │   ├── postgres-app.yaml
│   │   └── monitoring.yaml
│   ├── demo-app/                 # Application Nginx
│   ├── nodejs-app/               # Application Node.js
│   ├── postgres-app/             # Base de données PostgreSQL
│   └── monitoring/               # Stack Prometheus
├── scripts/
│   ├── setup-kind-cluster.sh      # Création cluster
│   ├── install-argocd.sh          # Installation ArgoCD
│   ├── install-security-tools.sh  # Outils de sécurité
│   └── cleanup.sh                 # Nettoyage
├── .snyk                          # Configuration Snyk
├── Makefile                       # Commandes simplifiées
└── README.md
```

## 🎮 Commandes utiles

### Gestion du cluster

```bash
# Créer le cluster
make create-cluster

# Voir le statut
make status

# Supprimer le cluster
make delete-cluster
```

### ArgoCD

```bash
# Obtenir le mot de passe admin
make get-argocd-password

# Port-forward l'UI
make port-forward-argocd

# Déployer des applications
make deploy-apps
```

### Sécurité

```bash
# Scanner les vulnérabilités
make scan-vulnerabilities

# Valider les manifests
make validate-manifests

# Linter les YAML
make lint-yaml
```

## 📊 Accès aux interfaces

| Service | URL | Credentials |
|---------|-----|-------------|
| ArgoCD UI | https://localhost:8080 | user: `admin`<br>pwd: `make get-argocd-password` |
| Kubernetes API | Via kubectl | Configuré automatiquement |

## 🔧 Configuration

### Variables d'environnement

```bash
# Nom du cluster (défaut: devsecops-cluster)
export CLUSTER_NAME=my-cluster

# Version Kubernetes (défaut: v1.28.0)
export K8S_VERSION=v1.29.0

# Version ArgoCD (défaut: v2.9.3)
export ARGOCD_VERSION=v2.10.0
```

### Personnalisation ArgoCD

Modifiez `k8s/argocd/app-of-apps.yaml` pour pointer vers votre repository :

```yaml
spec:
  source:
    repoURL: https://github.com/Z3ROX-lab/devsecops-kind-argocd.git
```

## 🧪 Tests

### Tester localement

```bash
# Valider les manifests
make validate-manifests

# Linter les fichiers YAML
make lint-yaml

# Vérifier les scripts shell
shellcheck scripts/*.sh
```

### Tests d'intégration

Le workflow CI exécute automatiquement :
1. Création d'un cluster KIND de test
2. Déploiement des applications
3. Validation du déploiement

## 🐛 Troubleshooting

### Le cluster ne démarre pas

```bash
# Vérifier Docker
docker ps

# Nettoyer et recréer
make clean
make create-cluster
```

### ArgoCD ne synchronise pas

```bash
# Vérifier les applications
kubectl get applications -n argocd

# Voir les logs ArgoCD
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-server
```

### Problèmes de sécurité

```bash
# Vérifier Trivy Operator
kubectl get pods -n trivy-system

# Vérifier Falco
kubectl get pods -n falco

# Vérifier Gatekeeper
kubectl get pods -n gatekeeper-system
```

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. Fork le projet
2. Créez une branche feature (`git checkout -b feature/amazing-feature`)
3. Committez vos changements (`git commit -m 'Add amazing feature'`)
4. Push sur la branche (`git push origin feature/amazing-feature`)
5. Ouvrez une Pull Request

## 📝 Bonnes pratiques de sécurité

Ce projet implémente plusieurs bonnes pratiques DevSecOps :

- ✅ **Shift-Left Security** : Tests de sécurité dès le développement
- ✅ **Infrastructure as Code** : Tout est versionné et auditable
- ✅ **GitOps** : Déploiements déclaratifs et traçables
- ✅ **Least Privilege** : SecurityContext restrictif sur les pods
- ✅ **Scanning continu** : Vulnérabilités détectées automatiquement
- ✅ **Runtime Security** : Monitoring avec Falco
- ✅ **Policy Enforcement** : Validation avec OPA Gatekeeper
- ✅ **Secret Management** : Détection de secrets exposés

## 📖 Documentation

- [Guide de démarrage](docs/GETTING_STARTED.md) - Tutoriel pas à pas
- [Guide de sécurité](docs/SECURITY.md) - Bonnes pratiques et outils
- [Installation](docs/INSTALLATION.md) - Installation des prérequis
- [Configuration Snyk](docs/SNYK_SETUP.md) - Setup des scans Snyk

## 🎨 Applications incluses

Le projet inclut 4 applications d'exemple prêtes à déployer :

1. **demo-app** - Application Nginx sécurisée
2. **nodejs-app** - API Node.js avec healthchecks
3. **postgres-app** - Base de données PostgreSQL avec StatefulSet
4. **monitoring** - Stack Prometheus pour le monitoring

Toutes sont configurées avec :
- SecurityContext restrictif
- Resource limits
- Health probes
- GitOps via ArgoCD

## 📚 Ressources

- [KIND Documentation](https://kind.sigs.k8s.io/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Trivy Documentation](https://aquasecurity.github.io/trivy/)
- [Falco Documentation](https://falco.org/docs/)
- [OPA Gatekeeper](https://open-policy-agent.github.io/gatekeeper/)

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 👥 Auteurs

Créé avec ❤️ pour la communauté DevSecOps

---

**Note** : Ce projet est destiné à des fins éducatives et de développement local. Pour un usage en production, des ajustements de sécurité et de performance sont nécessaires.
