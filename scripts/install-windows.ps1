# DevSecOps KIND ArgoCD - Installation automatique pour Windows 11
# Ce script installe tous les outils nécessaires via Chocolatey

#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DevSecOps KIND ArgoCD - Setup Windows" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Fonction pour vérifier si une commande existe
function Test-Command {
    param($Command)
    try {
        if (Get-Command $Command -ErrorAction Stop) {
            return $true
        }
    }
    catch {
        return $false
    }
}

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
function Write-Error {
    param($Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Vérifier si Chocolatey est installé
Write-Info "Vérification de Chocolatey..."
if (-not (Test-Command "choco")) {
    Write-Info "Chocolatey n'est pas installé. Installation en cours..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

    # Rafraîchir l'environnement
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

    Write-Success "Chocolatey installé"
} else {
    Write-Success "Chocolatey est déjà installé"
}

# Liste des outils à installer
$tools = @{
    "docker-desktop" = "Docker Desktop"
    "kubernetes-cli" = "kubectl"
    "kubernetes-helm" = "Helm"
    "kind" = "KIND"
    "git" = "Git"
    "make" = "Make"
}

# Installation des outils
Write-Host ""
Write-Info "Installation des outils nécessaires..."
Write-Host ""

foreach ($package in $tools.Keys) {
    $name = $tools[$package]

    Write-Info "Vérification de $name..."

    # Vérifier si déjà installé via Chocolatey
    $installed = choco list --local-only | Select-String -Pattern "^$package "

    if ($installed) {
        Write-Success "$name est déjà installé"
    } else {
        Write-Info "Installation de $name..."
        choco install $package -y

        if ($LASTEXITCODE -eq 0) {
            Write-Success "$name installé avec succès"
        } else {
            Write-Error "Échec de l'installation de $name"
        }
    }
}

# Rafraîchir les variables d'environnement
Write-Host ""
Write-Info "Rafraîchissement des variables d'environnement..."
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Vérification finale
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Vérification des installations" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allOk = $true

# Docker
if (Test-Command "docker") {
    $dockerVersion = docker --version
    Write-Success "Docker: $dockerVersion"
} else {
    Write-Error "Docker n'est pas accessible. Vous devrez peut-être redémarrer votre terminal ou votre machine."
    $allOk = $false
}

# kubectl
if (Test-Command "kubectl") {
    $kubectlVersion = kubectl version --client --short 2>$null
    if (-not $kubectlVersion) {
        $kubectlVersion = (kubectl version --client 2>$null | Select-String "Client Version").ToString().Trim()
    }
    Write-Success "kubectl: $kubectlVersion"
} else {
    Write-Error "kubectl n'est pas accessible"
    $allOk = $false
}

# Helm
if (Test-Command "helm") {
    $helmVersion = helm version --short
    Write-Success "Helm: $helmVersion"
} else {
    Write-Error "Helm n'est pas accessible"
    $allOk = $false
}

# KIND
if (Test-Command "kind") {
    $kindVersion = kind version
    Write-Success "KIND: $kindVersion"
} else {
    Write-Error "KIND n'est pas accessible"
    $allOk = $false
}

# Git
if (Test-Command "git") {
    $gitVersion = git --version
    Write-Success "Git: $gitVersion"
} else {
    Write-Error "Git n'est pas accessible"
    $allOk = $false
}

# Make
if (Test-Command "make") {
    $makeVersion = make --version | Select-Object -First 1
    Write-Success "Make: $makeVersion"
} else {
    Write-Info "Make n'est pas accessible. Utilisez les scripts PowerShell à la place."
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

if ($allOk) {
    Write-Success "Tous les outils sont installés correctement!"
    Write-Host ""
    Write-Info "Prochaines étapes:"
    Write-Host "  1. Assurez-vous que Docker Desktop est démarré" -ForegroundColor White
    Write-Host "  2. Clonez le repository:" -ForegroundColor White
    Write-Host "     git clone https://github.com/Z3ROX-lab/devsecops-kind-argocd.git" -ForegroundColor Gray
    Write-Host "  3. Naviguez dans le dossier:" -ForegroundColor White
    Write-Host "     cd devsecops-kind-argocd" -ForegroundColor Gray
    Write-Host "  4. Lancez le setup:" -ForegroundColor White
    Write-Host "     .\scripts\setup-windows.ps1" -ForegroundColor Gray
} else {
    Write-Error "Certains outils n'ont pas pu être installés correctement."
    Write-Info "Vous devrez peut-être:"
    Write-Host "  - Redémarrer votre terminal PowerShell" -ForegroundColor White
    Write-Host "  - Redémarrer votre ordinateur" -ForegroundColor White
    Write-Host "  - Démarrer Docker Desktop manuellement" -ForegroundColor White
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Info "Pour Docker Desktop, n'oubliez pas de:"
Write-Host "  - Activer WSL 2 dans les paramètres" -ForegroundColor White
Write-Host "  - Allouer suffisamment de ressources (4GB RAM minimum)" -ForegroundColor White
Write-Host ""

# Pause pour lire les messages
Write-Host "Appuyez sur une touche pour quitter..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
