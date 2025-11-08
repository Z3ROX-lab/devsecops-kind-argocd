# Script de vérification des prérequis pour Windows 11

$ErrorActionPreference = "Continue"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Vérification des outils" -ForegroundColor Cyan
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

# Fonction pour afficher un résultat
function Show-Status {
    param(
        [string]$Tool,
        [bool]$Installed,
        [string]$Version = ""
    )

    if ($Installed) {
        Write-Host "[" -NoNewline
        Write-Host "OK" -ForegroundColor Green -NoNewline
        Write-Host "] $Tool" -NoNewline
        if ($Version) {
            Write-Host " - $Version" -ForegroundColor Gray
        } else {
            Write-Host ""
        }
    } else {
        Write-Host "[" -NoNewline
        Write-Host "✗" -ForegroundColor Red -NoNewline
        Write-Host "] $Tool - Non installé" -ForegroundColor Red
    }
}

$allInstalled = $true

# Vérifier Docker
Write-Host "Vérification de Docker..." -ForegroundColor Yellow
if (Test-Command "docker") {
    $dockerVersion = (docker --version 2>$null)
    Show-Status -Tool "Docker" -Installed $true -Version $dockerVersion

    # Vérifier si Docker est en cours d'exécution
    try {
        docker ps | Out-Null
        Write-Host "   Docker est actif et accessible" -ForegroundColor Green
    } catch {
        Write-Host "   Docker est installé mais n'est pas démarré!" -ForegroundColor Yellow
        Write-Host "   Veuillez démarrer Docker Desktop" -ForegroundColor Yellow
        $allInstalled = $false
    }
} else {
    Show-Status -Tool "Docker" -Installed $false
    $allInstalled = $false
}

# Vérifier KIND
Write-Host "`nVérification de KIND..." -ForegroundColor Yellow
if (Test-Command "kind") {
    $kindVersion = (kind version 2>$null)
    Show-Status -Tool "KIND" -Installed $true -Version $kindVersion
} else {
    Show-Status -Tool "KIND" -Installed $false
    $allInstalled = $false
}

# Vérifier kubectl
Write-Host "`nVérification de kubectl..." -ForegroundColor Yellow
if (Test-Command "kubectl") {
    $kubectlVersion = (kubectl version --client --short 2>$null)
    if (-not $kubectlVersion) {
        $kubectlVersion = (kubectl version --client 2>$null | Select-String "Client Version").ToString().Trim()
    }
    Show-Status -Tool "kubectl" -Installed $true -Version $kubectlVersion
} else {
    Show-Status -Tool "kubectl" -Installed $false
    $allInstalled = $false
}

# Vérifier Helm
Write-Host "`nVérification de Helm..." -ForegroundColor Yellow
if (Test-Command "helm") {
    $helmVersion = (helm version --short 2>$null)
    Show-Status -Tool "Helm" -Installed $true -Version $helmVersion
} else {
    Show-Status -Tool "Helm" -Installed $false
    $allInstalled = $false
}

# Vérifier Git
Write-Host "`nVérification de Git..." -ForegroundColor Yellow
if (Test-Command "git") {
    $gitVersion = (git --version 2>$null)
    Show-Status -Tool "Git" -Installed $true -Version $gitVersion
} else {
    Show-Status -Tool "Git" -Installed $false
    $allInstalled = $false
}

# Vérifier Make (optionnel)
Write-Host "`nVérification de Make (optionnel)..." -ForegroundColor Yellow
if (Test-Command "make") {
    $makeVersion = (make --version 2>$null | Select-Object -First 1)
    Show-Status -Tool "Make" -Installed $true -Version $makeVersion
} else {
    Show-Host "[ ]" -NoNewline
    Write-Host " Make - Non installé (optionnel)" -ForegroundColor Gray
    Write-Host "   Utilisez les scripts PowerShell à la place" -ForegroundColor Gray
}

# Résumé
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

if ($allInstalled) {
    Write-Host "Tous les outils requis sont installés!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Vous pouvez maintenant:" -ForegroundColor Cyan
    Write-Host "  1. Créer le cluster avec:" -ForegroundColor White
    Write-Host "     .\scripts\setup-windows.ps1" -ForegroundColor Gray
    Write-Host "  2. Ou suivre le guide dans docs/GETTING_STARTED.md" -ForegroundColor White
} else {
    Write-Host "Certains outils sont manquants!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Pour installer automatiquement tous les outils:" -ForegroundColor Cyan
    Write-Host "  1. Ouvrez PowerShell en tant qu'Administrateur" -ForegroundColor White
    Write-Host "  2. Exécutez:" -ForegroundColor White
    Write-Host "     .\scripts\install-windows.ps1" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Ou installez manuellement en suivant:" -ForegroundColor Cyan
    Write-Host "  docs/INSTALLATION.md" -ForegroundColor White
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Informations système
Write-Host "Informations système:" -ForegroundColor Cyan
Write-Host "  OS: $([System.Environment]::OSVersion.VersionString)" -ForegroundColor Gray
Write-Host "  PowerShell: $($PSVersionTable.PSVersion)" -ForegroundColor Gray
Write-Host "  Architecture: $([System.Environment]::Is64BitOperatingSystem)" -ForegroundColor Gray
Write-Host ""
