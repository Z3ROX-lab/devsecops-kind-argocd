# DevSecOps KIND ArgoCD - Setup complet pour Windows 11
# Ce script crée le cluster KIND et installe tous les composants

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DevSecOps Platform Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Fonction pour afficher un message de succès
function Write-Success {
    param($Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

# Fonction pour afficher un message d'information
function Write-Info {
    param($Message)
    Write-Host "[INFO] $Message" -ForegroundColor Yellow
}

# Fonction pour afficher un message d'erreur
function Write-ErrorMsg {
    param($Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Vérifier que Docker est démarré
Write-Info "Vérification de Docker..."
try {
    docker ps | Out-Null
    Write-Success "Docker est actif"
} catch {
    Write-ErrorMsg "Docker n'est pas démarré. Veuillez démarrer Docker Desktop."
    exit 1
}

# Variables
$ClusterName = if ($env:CLUSTER_NAME) { $env:CLUSTER_NAME } else { "devsecops-cluster" }

Write-Host ""
Write-Info "Configuration:"
Write-Host "  Nom du cluster: $ClusterName" -ForegroundColor White
Write-Host ""

# Vérifier si le cluster existe déjà
Write-Info "Vérification du cluster existant..."
$existingCluster = kind get clusters 2>$null | Select-String -Pattern "^$ClusterName$"

if ($existingCluster) {
    Write-Host ""
    Write-Host "Le cluster '$ClusterName' existe déjà." -ForegroundColor Yellow
    $response = Read-Host "Voulez-vous le supprimer et le recréer? (o/n)"

    if ($response -eq "o" -or $response -eq "O") {
        Write-Info "Suppression du cluster existant..."
        kind delete cluster --name $ClusterName
        Write-Success "Cluster supprimé"
    } else {
        Write-Info "Utilisation du cluster existant"
        Write-Host ""
        Write-Host "Passez directement à l'installation d'ArgoCD avec:" -ForegroundColor Yellow
        Write-Host "  .\scripts\install-argocd-windows.ps1" -ForegroundColor White
        exit 0
    }
}

# Créer le cluster KIND
Write-Host ""
Write-Info "Création du cluster KIND '$ClusterName'..."

# Configuration KIND en YAML
$kindConfig = @"
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  kubeadmConfigPatches:
  - |
    kind: InitConfiguration
    nodeRegistration:
      kubeletExtraArgs:
        node-labels: "ingress-ready=true"
  extraPortMappings:
  - containerPort: 80
    hostPort: 80
    protocol: TCP
  - containerPort: 443
    hostPort: 443
    protocol: TCP
- role: worker
- role: worker
"@

# Sauvegarder la config dans un fichier temporaire
$tempConfig = [System.IO.Path]::GetTempFileName()
$kindConfig | Out-File -FilePath $tempConfig -Encoding UTF8

try {
    kind create cluster --name $ClusterName --config $tempConfig
    Write-Success "Cluster créé avec succès"
} catch {
    Write-ErrorMsg "Échec de la création du cluster: $_"
    exit 1
} finally {
    Remove-Item $tempConfig -ErrorAction SilentlyContinue
}

# Attendre que le cluster soit prêt
Write-Info "Attente que le cluster soit prêt..."
Start-Sleep -Seconds 10

kubectl wait --for=condition=Ready nodes --all --timeout=300s

if ($LASTEXITCODE -eq 0) {
    Write-Success "Le cluster est prêt!"
} else {
    Write-ErrorMsg "Le cluster n'est pas prêt"
    exit 1
}

# Afficher les nœuds
Write-Host ""
Write-Info "Nœuds du cluster:"
kubectl get nodes

# Installer ArgoCD
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Installation d'ArgoCD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$namespace = "argocd"

Write-Info "Création du namespace '$namespace'..."
kubectl create namespace $namespace 2>$null
Write-Success "Namespace créé"

Write-Info "Installation d'ArgoCD..."
kubectl apply -n $namespace -f https://raw.githubusercontent.com/argoproj/argo-cd/v2.9.3/manifests/install.yaml

if ($LASTEXITCODE -eq 0) {
    Write-Success "Manifests ArgoCD appliqués"
} else {
    Write-ErrorMsg "Échec de l'installation d'ArgoCD"
    exit 1
}

Write-Info "Attente qu'ArgoCD soit prêt (cela peut prendre 2-3 minutes)..."
kubectl wait --for=condition=Available deployment --all -n $namespace --timeout=600s

if ($LASTEXITCODE -eq 0) {
    Write-Success "ArgoCD est prêt!"
} else {
    Write-ErrorMsg "ArgoCD n'est pas prêt"
    exit 1
}

# Récupérer le mot de passe admin
Write-Host ""
Write-Info "Récupération du mot de passe ArgoCD..."
$password = kubectl -n $namespace get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }

# Afficher les informations de connexion
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installation terminée avec succès!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Informations de connexion ArgoCD:" -ForegroundColor Cyan
Write-Host "  Username: admin" -ForegroundColor White
Write-Host "  Password: $password" -ForegroundColor White
Write-Host ""
Write-Host "Pour accéder à l'interface ArgoCD:" -ForegroundColor Cyan
Write-Host "  1. Dans un nouveau terminal PowerShell, exécutez:" -ForegroundColor White
Write-Host "     kubectl port-forward svc/argocd-server -n argocd 8080:443" -ForegroundColor Gray
Write-Host "  2. Ouvrez votre navigateur à: https://localhost:8080" -ForegroundColor White
Write-Host "  3. Acceptez le certificat auto-signé" -ForegroundColor White
Write-Host ""
Write-Host "Prochaines étapes:" -ForegroundColor Cyan
Write-Host "  - Installer les outils de sécurité:" -ForegroundColor White
Write-Host "    .\scripts\install-security-windows.ps1" -ForegroundColor Gray
Write-Host "  - Déployer les applications:" -ForegroundColor White
Write-Host "    kubectl apply -f k8s\argocd\app-of-apps.yaml" -ForegroundColor Gray
Write-Host ""
Write-Host "Commandes utiles:" -ForegroundColor Cyan
Write-Host "  - Voir les pods: kubectl get pods -A" -ForegroundColor Gray
Write-Host "  - Voir les applications ArgoCD: kubectl get applications -n argocd" -ForegroundColor Gray
Write-Host "  - Supprimer le cluster: kind delete cluster --name $ClusterName" -ForegroundColor Gray
Write-Host ""
