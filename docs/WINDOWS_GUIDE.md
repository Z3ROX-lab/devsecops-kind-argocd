# Guide complet pour Windows 11

Ce guide vous accompagne étape par étape pour installer et utiliser la plateforme DevSecOps sur Windows 11.

## 📋 Table des matières

1. [Prérequis](#prérequis)
2. [Installation automatique](#installation-automatique)
3. [Installation manuelle](#installation-manuelle)
4. [Configuration du projet](#configuration-du-projet)
5. [Démarrage du cluster](#démarrage-du-cluster)
6. [Accès aux interfaces](#accès-aux-interfaces)
7. [Dépannage](#dépannage)
8. [Commandes PowerShell utiles](#commandes-powershell-utiles)

## 🎯 Prérequis

- **Windows 11** (ou Windows 10 avec WSL 2)
- **PowerShell 5.1+** (inclus dans Windows)
- **Droits administrateur** pour l'installation
- **16 GB RAM** recommandé (8 GB minimum)
- **20 GB d'espace disque** libre

## 🚀 Installation automatique

### Option 1 : Installation rapide (Recommandée)

1. **Ouvrir PowerShell en Administrateur**
   - Clic droit sur le menu Démarrer
   - Sélectionner "Terminal (Admin)" ou "PowerShell (Admin)"

2. **Cloner le projet**
   ```powershell
   cd $HOME\Documents
   git clone https://github.com/Z3ROX-lab/devsecops-kind-argocd.git
   cd devsecops-kind-argocd
   ```

3. **Autoriser l'exécution des scripts**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

4. **Lancer l'installation automatique**
   ```powershell
   .\scripts\install-windows.ps1
   ```

   Ce script va installer automatiquement :
   - Chocolatey (gestionnaire de paquets)
   - Docker Desktop
   - kubectl
   - Helm
   - KIND
   - Git
   - Make (optionnel)

5. **Redémarrer le terminal** après l'installation

6. **Démarrer Docker Desktop**
   - Lancer Docker Desktop depuis le menu Démarrer
   - Attendre que Docker soit complètement démarré (icône verte)

## 🔧 Installation manuelle

Si vous préférez installer manuellement :

### 1. Installer Chocolatey

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### 2. Installer les outils

```powershell
choco install docker-desktop -y
choco install kubernetes-cli -y
choco install kubernetes-helm -y
choco install kind -y
choco install git -y
choco install make -y
```

### 3. Redémarrer le terminal

Fermez et rouvrez PowerShell pour que les changements prennent effet.

## ✅ Vérification de l'installation

Exécutez le script de vérification :

```powershell
.\scripts\check-windows.ps1
```

Vous devriez voir :
```
[OK] Docker - Docker version 24.x.x
[OK] KIND - kind v0.20.0
[OK] kubectl - Client Version: v1.28.x
[OK] Helm - v3.12.x
[OK] Git - git version 2.x.x
```

## 🎮 Configuration du projet

### 1. Vérifier que Docker est démarré

```powershell
docker ps
```

Si vous voyez une erreur, démarrez Docker Desktop.

### 2. Configurer Docker Desktop

- Ouvrir Docker Desktop
- Aller dans Settings (engrenage)
- Resources > WSL Integration
  - Activer l'intégration WSL 2
- Resources > Advanced
  - Allouer au moins 4 GB de RAM
  - 2 CPUs minimum
- Appliquer et redémarrer

## 🚀 Démarrage du cluster

### Méthode 1 : Script automatique (Recommandé)

```powershell
.\scripts\setup-windows.ps1
```

Ce script va :
1. Créer le cluster KIND avec 3 nœuds
2. Installer ArgoCD
3. Afficher le mot de passe admin
4. Donner les instructions pour accéder à l'interface

**Durée totale** : ~5-10 minutes

### Méthode 2 : Étape par étape

#### 1. Créer le cluster KIND

```powershell
# Utiliser le script bash via Git Bash ou WSL
bash scripts/setup-kind-cluster.sh

# OU créer manuellement avec PowerShell
kind create cluster --name devsecops-cluster
```

#### 2. Vérifier le cluster

```powershell
kubectl cluster-info
kubectl get nodes
```

#### 3. Installer ArgoCD

```powershell
# Créer le namespace
kubectl create namespace argocd

# Installer ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/v2.9.3/manifests/install.yaml

# Attendre que tout soit prêt
kubectl wait --for=condition=Available deployment --all -n argocd --timeout=600s
```

#### 4. Récupérer le mot de passe ArgoCD

```powershell
$password = kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}"
[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($password))
```

## 🌐 Accès aux interfaces

### ArgoCD UI

**Terminal 1** (garder ouvert) :
```powershell
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

**Navigateur** :
- URL : https://localhost:8080
- Username : `admin`
- Password : Celui obtenu à l'étape précédente

⚠️ **Important** : Acceptez le certificat auto-signé dans votre navigateur.

### Déployer les applications

```powershell
kubectl apply -f k8s/argocd/app-of-apps.yaml
```

Vérifier dans l'interface ArgoCD que les applications se synchronisent.

### Accéder aux autres services

**Node.js App** :
```powershell
kubectl port-forward -n nodejs svc/nodejs-app 3000:3000
# Ouvrir http://localhost:3000
```

**Prometheus** :
```powershell
kubectl port-forward -n monitoring svc/prometheus 9090:9090
# Ouvrir http://localhost:9090
```

**PostgreSQL** :
```powershell
kubectl port-forward -n postgres svc/postgres 5432:5432
# Utiliser un client PostgreSQL sur localhost:5432
# User: postgresuser
# Password: changeme123
```

## 🐛 Dépannage

### Docker n'est pas accessible

**Problème** : `error during connect: this error may indicate that the docker daemon is not running`

**Solution** :
1. Démarrer Docker Desktop
2. Attendre que l'icône soit verte
3. Vérifier avec `docker ps`

### KIND : "failed to create cluster"

**Problème** : Le cluster ne se crée pas

**Solutions** :
```powershell
# Supprimer les anciens clusters
kind delete cluster --name devsecops-cluster

# Vérifier que Docker a assez de ressources
docker info

# Recréer le cluster
.\scripts\setup-windows.ps1
```

### kubectl : "connection refused"

**Problème** : kubectl ne peut pas se connecter

**Solution** :
```powershell
# Vérifier le contexte
kubectl config current-context

# Devrait afficher: kind-devsecops-cluster

# Si pas le bon contexte
kubectl config use-context kind-devsecops-cluster
```

### Port déjà utilisé

**Problème** : `bind: address already in use`

**Solution** :
```powershell
# Trouver le processus qui utilise le port 8080
netstat -ano | findstr :8080

# Tuer le processus (remplacer PID par l'ID du processus)
taskkill /PID <PID> /F

# Ou utiliser un autre port
kubectl port-forward svc/argocd-server -n argocd 9090:443
```

### WSL 2 non activé

**Problème** : Docker demande WSL 2

**Solution** :
```powershell
# Dans PowerShell Admin
wsl --install

# Redémarrer l'ordinateur
# Puis relancer Docker Desktop
```

## 💻 Commandes PowerShell utiles

### Gestion du cluster

```powershell
# Créer le cluster complet
.\scripts\setup-windows.ps1

# Voir les clusters KIND
kind get clusters

# Supprimer un cluster
kind delete cluster --name devsecops-cluster

# Vérifier les nœuds
kubectl get nodes

# Voir tous les pods
kubectl get pods -A
```

### Gestion d'ArgoCD

```powershell
# Mot de passe admin
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" |
    ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }

# Port-forward
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Voir les applications
kubectl get applications -n argocd

# Logs ArgoCD
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-server
```

### Debugging

```powershell
# Voir les événements
kubectl get events -A --sort-by='.lastTimestamp'

# Décrire un pod
kubectl describe pod <pod-name> -n <namespace>

# Logs d'un pod
kubectl logs <pod-name> -n <namespace>

# Shell dans un pod
kubectl exec -it <pod-name> -n <namespace> -- /bin/sh
```

### Nettoyage

```powershell
# Supprimer tout
kind delete cluster --name devsecops-cluster

# Nettoyer les images Docker
docker system prune -a
```

## 🎨 Raccourcis PowerShell

Créez un profil PowerShell pour des commandes plus rapides :

```powershell
# Éditer le profil
notepad $PROFILE

# Ajouter ces alias
function k { kubectl $args }
function kgp { kubectl get pods $args }
function kgs { kubectl get svc $args }
function kgn { kubectl get nodes $args }
function kdp { kubectl describe pod $args }
function kl { kubectl logs $args }

Set-Alias -Name kc -Value kubectl
```

Après avoir sauvegardé, rechargez :
```powershell
. $PROFILE
```

Maintenant vous pouvez utiliser :
```powershell
k get pods -A
kgp -n argocd
kl my-pod -n default
```

## 📱 Alternative : WSL 2 + Linux

Si vous préférez une expérience Linux :

1. **Installer WSL 2**
   ```powershell
   wsl --install -d Ubuntu
   ```

2. **Dans WSL Ubuntu**
   ```bash
   # Suivre le guide Linux
   cd /mnt/c/Users/VotreNom/Documents/devsecops-kind-argocd
   make all
   ```

## 🎯 Workflow complet

Voici un workflow typique sur Windows 11 :

```powershell
# 1. Démarrer Docker Desktop (GUI)

# 2. Vérifier que tout est prêt
.\scripts\check-windows.ps1

# 3. Créer l'environnement complet
.\scripts\setup-windows.ps1

# 4. Dans un NOUVEAU terminal : Port-forward ArgoCD
kubectl port-forward svc/argocd-server -n argocd 8080:443

# 5. Navigateur → https://localhost:8080

# 6. Déployer les apps
kubectl apply -f k8s/argocd/app-of-apps.yaml

# 7. Vérifier le déploiement
kubectl get applications -n argocd
kubectl get pods -A

# 8. Accéder aux autres services (nouveaux terminaux)
kubectl port-forward -n nodejs svc/nodejs-app 3000:3000
kubectl port-forward -n monitoring svc/prometheus 9090:9090

# 9. Quand vous avez fini
kind delete cluster --name devsecops-cluster
```

## 📚 Ressources supplémentaires

- [Documentation Docker Desktop](https://docs.docker.com/desktop/windows/)
- [WSL 2 Documentation](https://docs.microsoft.com/en-us/windows/wsl/)
- [PowerShell Documentation](https://docs.microsoft.com/en-us/powershell/)
- [KIND Documentation](https://kind.sigs.k8s.io/)

## 💡 Astuces Windows

1. **Windows Terminal** (recommandé) : Plus moderne que PowerShell classique
   - Installer depuis le Microsoft Store
   - Support des onglets
   - Meilleure intégration WSL

2. **VS Code** : Éditeur recommandé
   - Extensions : Kubernetes, YAML, GitLens
   - Terminal intégré

3. **k9s** : Interface terminal pour Kubernetes
   ```powershell
   choco install k9s
   k9s
   ```

---

**Besoin d'aide ?** Ouvrez une [issue](https://github.com/Z3ROX-lab/devsecops-kind-argocd/issues) !
