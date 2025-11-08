# Guide d'installation des outils

Ce guide détaille l'installation de tous les outils nécessaires pour utiliser cette plateforme DevSecOps.

## 🐧 Linux (Ubuntu/Debian)

### Docker

```bash
# Mise à jour des paquets
sudo apt-get update

# Installation des dépendances
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Ajout de la clé GPG officielle de Docker
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Configuration du repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Installation de Docker
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Ajouter votre user au groupe docker
sudo usermod -aG docker $USER
newgrp docker

# Vérification
docker --version
```

### KIND

```bash
# Téléchargement de KIND
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64

# Rendre exécutable
chmod +x ./kind

# Déplacer vers /usr/local/bin
sudo mv ./kind /usr/local/bin/kind

# Vérification
kind --version
```

### kubectl

```bash
# Téléchargement de kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# Vérification du checksum (optionnel)
curl -LO "https://dl.k8s.io/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl.sha256"
echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check

# Installation
chmod +x kubectl
sudo mv ./kubectl /usr/local/bin/kubectl

# Vérification
kubectl version --client
```

### Helm

```bash
# Script d'installation officiel
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Vérification
helm version
```

### Make (si non installé)

```bash
sudo apt-get install -y make
```

## 🍎 macOS

### Homebrew (gestionnaire de paquets)

Si vous n'avez pas Homebrew :

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Docker Desktop

```bash
brew install --cask docker
```

Ou téléchargez depuis [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/)

Lancez Docker Desktop après l'installation.

### KIND

```bash
brew install kind
```

### kubectl

```bash
brew install kubectl
```

### Helm

```bash
brew install helm
```

## 🪟 Windows

### Chocolatey (gestionnaire de paquets)

Si vous n'avez pas Chocolatey, ouvrez PowerShell en admin :

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### Docker Desktop

```powershell
choco install docker-desktop
```

Ou téléchargez depuis [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/)

### KIND

```powershell
choco install kind
```

### kubectl

```powershell
choco install kubernetes-cli
```

### Helm

```powershell
choco install kubernetes-helm
```

### Make (via Git Bash ou WSL)

Option 1 - Git Bash :
```powershell
choco install git
```

Option 2 - WSL (recommandé) :
```powershell
wsl --install
```

## ✅ Vérification de l'installation

Utilisez le Makefile pour vérifier que tous les outils sont installés :

```bash
make check-tools
```

Sortie attendue :
```
Checking required tools...
✓ Docker installed
✓ KIND installed
✓ kubectl installed
✓ Helm installed
Tool check complete!
```

## 🔧 Configuration post-installation

### Configurer Docker (Linux)

```bash
# Démarrer Docker au boot
sudo systemctl enable docker
sudo systemctl start docker

# Tester
docker run hello-world
```

### Configurer kubectl (autocomplétion)

**Bash:**
```bash
echo 'source <(kubectl completion bash)' >>~/.bashrc
source ~/.bashrc
```

**Zsh:**
```bash
echo 'source <(kubectl completion zsh)' >>~/.zshrc
source ~/.zshrc
```

### Configurer Helm (autocomplétion)

**Bash:**
```bash
echo 'source <(helm completion bash)' >>~/.bashrc
source ~/.bashrc
```

**Zsh:**
```bash
echo 'source <(helm completion zsh)' >>~/.zshrc
source ~/.zshrc
```

## 🐛 Dépannage

### Docker : "permission denied"

```bash
# Vérifier que votre user est dans le groupe docker
groups

# Si 'docker' n'apparaît pas, relancez
newgrp docker

# Ou déconnectez-vous et reconnectez-vous
```

### KIND : "failed to create cluster"

```bash
# Vérifier que Docker est en cours d'exécution
docker ps

# Supprimer les clusters existants
kind delete cluster --name devsecops-cluster

# Réessayer
kind create cluster --name devsecops-cluster
```

### kubectl : "connection refused"

```bash
# Vérifier le contexte
kubectl config current-context

# Lister les contextes disponibles
kubectl config get-contexts

# Changer de contexte si nécessaire
kubectl config use-context kind-devsecops-cluster
```

## 📦 Outils optionnels recommandés

### k9s (UI terminal pour Kubernetes)

**Linux:**
```bash
curl -sS https://webinstall.dev/k9s | bash
```

**macOS:**
```bash
brew install derailed/k9s/k9s
```

**Windows:**
```powershell
choco install k9s
```

### kubectx et kubens (changement rapide de contexte)

**Linux:**
```bash
sudo git clone https://github.com/ahmetb/kubectx /opt/kubectx
sudo ln -s /opt/kubectx/kubectx /usr/local/bin/kubectx
sudo ln -s /opt/kubectx/kubens /usr/local/bin/kubens
```

**macOS:**
```bash
brew install kubectx
```

### yq (parser YAML en ligne de commande)

**Linux:**
```bash
sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
sudo chmod +x /usr/local/bin/yq
```

**macOS:**
```bash
brew install yq
```

### yamllint (linter YAML)

```bash
pip install yamllint
# ou
brew install yamllint  # macOS
```

### shellcheck (linter pour scripts shell)

**Linux:**
```bash
sudo apt-get install shellcheck
```

**macOS:**
```bash
brew install shellcheck
```

**Windows:**
```powershell
choco install shellcheck
```

## 🎯 Vérification complète

Après avoir installé tous les outils, testez :

```bash
# Clone du projet
git clone https://github.com/Z3ROX-lab/devsecops-kind-argocd.git
cd devsecops-kind-argocd

# Vérification des outils
make check-tools

# Test complet
make all
```

Si tout fonctionne, vous devriez voir un cluster Kubernetes avec ArgoCD installé !

## 📚 Ressources

- [Docker Documentation](https://docs.docker.com/)
- [KIND Documentation](https://kind.sigs.k8s.io/)
- [kubectl Documentation](https://kubernetes.io/docs/reference/kubectl/)
- [Helm Documentation](https://helm.sh/docs/)

---

**Besoin d'aide ?** Ouvrez une [issue](https://github.com/Z3ROX-lab/devsecops-kind-argocd/issues) !
