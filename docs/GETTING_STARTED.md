# Guide de démarrage

Ce guide vous accompagne pas à pas dans la mise en place de votre environnement DevSecOps.

## 📦 Installation des prérequis

### 1. Docker

**Linux (Ubuntu/Debian)**
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

**macOS**
```bash
brew install --cask docker
```

**Windows**
- Télécharger [Docker Desktop](https://www.docker.com/products/docker-desktop/)

### 2. KIND

**Linux**
```bash
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
```

**macOS**
```bash
brew install kind
```

**Windows**
```powershell
choco install kind
```

### 3. kubectl

**Linux**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

**macOS**
```bash
brew install kubectl
```

**Windows**
```powershell
choco install kubernetes-cli
```

### 4. Helm

**Linux**
```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

**macOS**
```bash
brew install helm
```

**Windows**
```powershell
choco install kubernetes-helm
```

## 🚀 Premier déploiement

### Étape 1 : Cloner le projet

```bash
git clone https://github.com/your-username/devsecops-kind-argocd.git
cd devsecops-kind-argocd
```

### Étape 2 : Vérifier les outils

```bash
make check-tools
```

Vous devriez voir que tous les outils sont installés.

### Étape 3 : Créer le cluster

```bash
make create-cluster
```

Cette commande :
- Crée un cluster Kubernetes avec 1 control-plane et 2 workers
- Configure les port-mappings pour l'ingress
- Vérifie que le cluster est opérationnel

**Temps estimé** : 2-3 minutes

### Étape 4 : Installer ArgoCD

```bash
make install-argocd
```

Cette commande :
- Crée le namespace `argocd`
- Installe ArgoCD
- Configure le service en NodePort
- Affiche le mot de passe admin

**Temps estimé** : 2-3 minutes

**Notez le mot de passe** affiché ou récupérez-le avec :
```bash
make get-argocd-password
```

### Étape 5 : Accéder à ArgoCD

Dans un terminal, lancez :
```bash
make port-forward-argocd
```

Puis ouvrez votre navigateur à : https://localhost:8080

- **Username** : `admin`
- **Password** : Celui obtenu à l'étape précédente

⚠️ Acceptez le certificat auto-signé dans votre navigateur.

### Étape 6 : Installer les outils de sécurité

```bash
make install-security
```

Cette commande installe :
- **Trivy Operator** : Scan de vulnérabilités
- **Falco** : Détection d'anomalies runtime
- **OPA Gatekeeper** : Application de politiques

**Temps estimé** : 3-5 minutes

### Étape 7 : Déployer l'application de démonstration

```bash
make deploy-apps
```

Cette commande :
- Déploie le pattern App-of-Apps d'ArgoCD
- ArgoCD synchronise automatiquement l'application demo

Vérifiez dans l'interface ArgoCD que l'application se synchronise.

### Étape 8 : Vérifier le déploiement

```bash
make status
```

Vous devriez voir :
- 3 nodes (1 control-plane + 2 workers)
- Plusieurs namespaces créés
- Les applications ArgoCD
- Les outils de sécurité actifs

## 🔍 Exploration de l'environnement

### Vérifier les pods

```bash
# Tous les pods
kubectl get pods -A

# Application demo
kubectl get pods -n demo

# ArgoCD
kubectl get pods -n argocd

# Outils de sécurité
kubectl get pods -n trivy-system
kubectl get pods -n falco
kubectl get pods -n gatekeeper-system
```

### Voir les vulnérabilités détectées

```bash
kubectl get vulnerabilityreports -A
kubectl describe vulnerabilityreport -n demo
```

### Consulter les logs Falco

```bash
kubectl logs -n falco -l app.kubernetes.io/name=falco --tail=50
```

### Voir les applications ArgoCD

```bash
kubectl get applications -n argocd
```

## 🎯 Prochaines étapes

### 1. Personnaliser l'application demo

Modifiez les fichiers dans `k8s/demo-app/` :
- `deployment.yaml` : Configuration des pods
- `service.yaml` : Exposition du service

Committez et poussez les changements. ArgoCD synchronisera automatiquement !

### 2. Ajouter une nouvelle application

Créez un nouveau fichier dans `k8s/apps/` :

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/your-username/devsecops-kind-argocd.git
    targetRevision: HEAD
    path: k8s/my-app
  destination:
    server: https://kubernetes.default.svc
    namespace: my-namespace
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

### 3. Créer des politiques OPA

Créez un fichier `policy/require-labels.rego` :

```rego
package kubernetes.admission

deny[msg] {
    input.request.kind.kind == "Deployment"
    not input.request.object.metadata.labels.team
    msg := "Deployments must have a 'team' label"
}
```

## 🧹 Nettoyage

Pour supprimer l'environnement complet :

```bash
make clean
```

Ou seulement le cluster :

```bash
make delete-cluster
```

## ❓ Problèmes fréquents

### "Cannot connect to Docker daemon"

Docker n'est pas démarré. Lancez :
```bash
sudo systemctl start docker
```

### "Cluster already exists"

Un cluster avec ce nom existe déjà. Supprimez-le :
```bash
make delete-cluster
```

### Port 8080 déjà utilisé

Changez le port pour ArgoCD :
```bash
kubectl port-forward svc/argocd-server -n argocd 9090:443
```

### ArgoCD ne synchronise pas

Vérifiez que le repository URL est correct dans `k8s/argocd/app-of-apps.yaml`

## 📖 Documentation supplémentaire

- [Architecture détaillée](ARCHITECTURE.md)
- [Guide de sécurité](SECURITY.md)
- [FAQ](FAQ.md)

## 🎓 Tutoriels

- [Créer votre première application](tutorials/first-app.md)
- [Configurer des politiques OPA](tutorials/opa-policies.md)
- [Analyser les rapports de sécurité](tutorials/security-reports.md)

---

**Besoin d'aide ?** Ouvrez une [issue](https://github.com/your-username/devsecops-kind-argocd/issues) sur GitHub !
