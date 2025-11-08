# 🪟 Guide rapide pour Windows 11

## Installation automatique en 3 étapes

### 1️⃣ Ouvrir PowerShell en Administrateur
- Clic droit sur le menu Démarrer
- Sélectionner **"Terminal (Admin)"** ou **"PowerShell (Admin)"**

### 2️⃣ Cloner et installer
```powershell
# Cloner le projet
cd $HOME\Documents
git clone https://github.com/Z3ROX-lab/devsecops-kind-argocd.git
cd devsecops-kind-argocd

# Autoriser les scripts
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Installer tous les outils automatiquement
.\scripts\install-windows.ps1
```

### 3️⃣ Créer le cluster
```powershell
# Démarrer Docker Desktop d'abord !

# Puis créer le cluster complet
.\scripts\setup-windows.ps1
```

## 🎯 Accès rapide

### ArgoCD UI

**Nouveau terminal PowerShell** :
```powershell
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

**Navigateur** : https://localhost:8080
- Username: `admin`
- Password: Affiché à la fin du script

## 📚 Documentation complète

Pour le guide détaillé : **[docs/WINDOWS_GUIDE.md](docs/WINDOWS_GUIDE.md)**

## ✅ Vérifier que tout fonctionne

```powershell
.\scripts\check-windows.ps1
```

## 🚀 Commandes utiles

```powershell
# Voir tous les pods
kubectl get pods -A

# Voir les applications ArgoCD
kubectl get applications -n argocd

# Déployer les applications d'exemple
kubectl apply -f k8s/argocd/app-of-apps.yaml

# Supprimer le cluster
kind delete cluster --name devsecops-cluster
```

## ❓ Problèmes ?

### Docker n'est pas accessible
→ Démarrez Docker Desktop et attendez que l'icône soit verte

### Port déjà utilisé
→ Utilisez un autre port : `kubectl port-forward ... 9090:443`

### kubectl ne fonctionne pas
→ Redémarrez votre terminal PowerShell

## 📖 Ressources

- **Guide complet Windows** : [docs/WINDOWS_GUIDE.md](docs/WINDOWS_GUIDE.md)
- **Guide de sécurité** : [docs/SECURITY.md](docs/SECURITY.md)
- **Installation détaillée** : [docs/INSTALLATION.md](docs/INSTALLATION.md)

---

**C'est aussi simple que ça !** 🎉
