# Configuration Snyk pour GitHub Actions

Ce guide vous explique comment configurer Snyk pour les scans de sécurité automatisés dans vos workflows GitHub Actions.

## 🔑 Obtenir un token Snyk

1. **Créer un compte Snyk** (si vous n'en avez pas)
   - Visitez [https://snyk.io/](https://snyk.io/)
   - Créez un compte gratuit (Free tier disponible)

2. **Générer un token API**
   - Connectez-vous à votre compte Snyk
   - Allez dans **Account Settings** > **General** > **Auth Token**
   - Cliquez sur **Show** puis copiez votre token
   - Ou générez un nouveau token si nécessaire

## 📝 Ajouter le secret à GitHub

1. **Accéder aux secrets du repository**
   - Allez sur votre repository GitHub
   - Cliquez sur **Settings** > **Secrets and variables** > **Actions**
   - Cliquez sur **New repository secret**

2. **Créer le secret**
   - Name: `SNYK_TOKEN`
   - Secret: Collez votre token Snyk
   - Cliquez sur **Add secret**

## ✅ Vérification

Une fois le secret ajouté, le workflow de sécurité (`security-scan.yaml`) pourra utiliser Snyk pour :

- Scanner les configurations Infrastructure as Code
- Détecter les vulnérabilités dans les dépendances
- Vérifier les manifests Kubernetes
- Analyser les configurations Docker

## 🧪 Tester Snyk localement

Vous pouvez tester Snyk localement avant de l'utiliser dans CI/CD :

### Installation

```bash
# Via npm
npm install -g snyk

# Via Homebrew (macOS)
brew tap snyk/tap
brew install snyk

# Via Scoop (Windows)
scoop bucket add snyk https://github.com/snyk/scoop-snyk
scoop install snyk
```

### Authentification

```bash
snyk auth
```

Cette commande ouvrira votre navigateur pour vous authentifier.

### Tests locaux

```bash
# Tester les manifests Kubernetes
snyk iac test k8s/

# Tester un fichier spécifique
snyk iac test k8s/demo-app/deployment.yaml

# Format JSON pour parsing
snyk iac test k8s/ --json

# Voir uniquement les vulnérabilités critiques et hautes
snyk iac test k8s/ --severity-threshold=high
```

## 📊 Intégration dans le workflow

Le workflow `security-scan.yaml` inclut déjà la configuration Snyk :

```yaml
dependency-check:
  name: Dependency Vulnerability Scan
  runs-on: ubuntu-latest
  steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Run Snyk
      uses: snyk/actions/iac@master
      continue-on-error: true
      env:
        SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
      with:
        file: k8s/
```

### Comportement actuel

- `continue-on-error: true` : Le pipeline continue même si Snyk trouve des vulnérabilités
- Ceci est utile pour ne pas bloquer le développement tout en restant informé

### Pour rendre Snyk bloquant

Si vous voulez que le pipeline échoue en cas de vulnérabilités :

```yaml
- name: Run Snyk
  uses: snyk/actions/iac@master
  continue-on-error: false  # Changez à false
  env:
    SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
  with:
    file: k8s/
    args: --severity-threshold=high  # Échoue seulement pour HIGH et CRITICAL
```

## 🔧 Configuration avancée

### Ignorer certaines vulnérabilités

Créez un fichier `.snyk` à la racine du projet :

```yaml
# Snyk (https://snyk.io) policy file
version: v1.25.0

ignore:
  SNYK-CC-K8S-1: # ID de la vulnérabilité
    - '*':
        reason: False positive - configuration nécessaire pour notre cas d'usage
        expires: 2025-12-31T00:00:00.000Z
```

### Monitoring continu

Vous pouvez activer le monitoring continu de vos projets :

```bash
# Monitorer le projet
snyk monitor --file=k8s/demo-app/deployment.yaml

# Voir les projets monitorés
snyk projects list
```

### Snyk CLI dans le Makefile

Ajoutez une commande au Makefile pour faciliter les scans :

```makefile
snyk-scan: ## Scan with Snyk
	@echo "$(GREEN)Running Snyk scan...$(NC)"
	@snyk iac test k8s/ --severity-threshold=medium
```

## 🎯 Meilleures pratiques

1. **Ne jamais committer le token** : Toujours utiliser les secrets GitHub
2. **Scanner régulièrement** : Activer les scans hebdomadaires automatiques
3. **Triager les résultats** : Ne pas tout fixer d'un coup, prioriser
4. **Documenter les exceptions** : Utiliser `.snyk` pour documenter pourquoi certaines vulnérabilités sont ignorées
5. **Combiner avec d'autres outils** : Snyk + Trivy + Checkov = couverture complète

## 📚 Ressources

- [Documentation Snyk](https://docs.snyk.io/)
- [Snyk CLI Reference](https://docs.snyk.io/snyk-cli)
- [Snyk GitHub Actions](https://github.com/snyk/actions)
- [Best Practices](https://docs.snyk.io/scan-application-code/snyk-open-source/getting-started-snyk-open-source)

## ❓ Troubleshooting

### "SNYK_TOKEN not found"

Vérifiez que le secret est bien configuré dans GitHub Settings > Secrets.

### "Rate limit exceeded"

Le plan gratuit a des limites. Considérez :
- Réduire la fréquence des scans
- Upgrader vers un plan payant
- Utiliser `snyk monitor` plutôt que `snyk test` en CI

### "False positives"

Utilisez le fichier `.snyk` pour ignorer les faux positifs après vérification.

---

**Note** : Snyk est optionnel. Les autres outils de sécurité (Trivy, Checkov, Semgrep) fonctionnent sans configuration supplémentaire.
