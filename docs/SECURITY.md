# Guide de sécurité

Ce document décrit les pratiques de sécurité implémentées dans ce projet et comment les utiliser efficacement.

## 🛡️ Vue d'ensemble de la sécurité

Ce projet adopte une approche **DevSecOps** avec la sécurité intégrée à chaque étape :

1. **Développement** : Détection de secrets, SAST
2. **Build** : Scan d'images, validation de manifests
3. **Déploiement** : Politiques OPA, admission controllers
4. **Runtime** : Détection d'anomalies avec Falco
5. **Maintenance** : Scan continu de vulnérabilités

## 🔐 Couches de sécurité

### 1. Sécurité du code source

#### Détection de secrets (TruffleHog)

Le pipeline CI scanne automatiquement les commits pour détecter :
- Clés API
- Tokens
- Mots de passe
- Certificats privés

**Configuration** : `.github/workflows/security-scan.yaml`

**Tester localement** :
```bash
docker run --rm -v "$(pwd):/workdir" trufflesecurity/trufflehog:latest filesystem /workdir
```

#### Analyse statique (Semgrep)

Détecte :
- Vulnérabilités OWASP Top 10
- Mauvaises pratiques Kubernetes
- Problèmes de sécurité dans les scripts

**Règles activées** :
- `p/security-audit`
- `p/secrets`
- `p/owasp-top-ten`
- `p/kubernetes`

### 2. Sécurité des manifests Kubernetes

#### Kubesec

Évalue la sécurité des déploiements Kubernetes.

**Exemple de scan** :
```bash
docker run -i kubesec/kubesec:latest scan /dev/stdin < k8s/demo-app/deployment.yaml
```

**Critères évalués** :
- SecurityContext
- Capabilities
- Privilèges
- Resource limits

#### Checkov

Scan les configurations Infrastructure as Code.

**Commandes** :
```bash
# Scanner tous les manifests
checkov -d k8s/

# Scanner un fichier spécifique
checkov -f k8s/demo-app/deployment.yaml
```

### 3. Sécurité des conteneurs

#### Trivy

Scan les vulnérabilités dans :
- Images de conteneurs
- Configurations Kubernetes
- Dépendances

**Utilisation** :

```bash
# Scanner une image
trivy image nginx:1.25-alpine

# Scanner les manifests
trivy config k8s/

# Scanner le système de fichiers
trivy fs .
```

**Trivy Operator dans le cluster** :

```bash
# Voir tous les rapports de vulnérabilités
kubectl get vulnerabilityreports -A

# Détails d'un rapport
kubectl describe vulnerabilityreport <name> -n <namespace>

# Rapports critiques uniquement
kubectl get vulnerabilityreports -A -o json | \
  jq '.items[] | select(.report.summary.criticalCount > 0)'
```

### 4. Politiques de sécurité (OPA Gatekeeper)

Gatekeeper applique des politiques au niveau de l'admission Kubernetes.

#### Politiques incluses

**Example : Requérir des labels**

```yaml
apiVersion: templates.gatekeeper.sh/v1
kind: ConstraintTemplate
metadata:
  name: k8srequiredlabels
spec:
  crd:
    spec:
      names:
        kind: K8sRequiredLabels
      validation:
        openAPIV3Schema:
          type: object
          properties:
            labels:
              type: array
              items:
                type: string
  targets:
    - target: admission.k8s.gatekeeper.sh
      rego: |
        package k8srequiredlabels

        violation[{"msg": msg, "details": {"missing_labels": missing}}] {
          provided := {label | input.review.object.metadata.labels[label]}
          required := {label | label := input.parameters.labels[_]}
          missing := required - provided
          count(missing) > 0
          msg := sprintf("Missing required labels: %v", [missing])
        }
```

**Appliquer la contrainte** :

```yaml
apiVersion: constraints.gatekeeper.sh/v1beta1
kind: K8sRequiredLabels
metadata:
  name: require-team-label
spec:
  match:
    kinds:
      - apiGroups: ["apps"]
        kinds: ["Deployment"]
  parameters:
    labels: ["team", "app"]
```

#### Vérifier les contraintes

```bash
# Lister les contraintes
kubectl get constraints

# Voir les violations
kubectl get k8srequiredlabels require-team-label -o yaml
```

### 5. Runtime Security (Falco)

Falco détecte les comportements anormaux en temps réel.

#### Règles activées

- Exécution de shell dans un conteneur
- Lecture de fichiers sensibles
- Modification de fichiers système
- Connexions réseau suspectes
- Escalade de privilèges

#### Consulter les alertes

```bash
# Logs en temps réel
kubectl logs -n falco -l app.kubernetes.io/name=falco -f

# Filtrer les alertes critiques
kubectl logs -n falco -l app.kubernetes.io/name=falco | grep "Priority: Critical"
```

#### Règle personnalisée Falco

Créez un fichier `custom-rules.yaml` :

```yaml
- rule: Unauthorized Process in Container
  desc: Detect unexpected process executions
  condition: >
    spawned_process and
    container and
    not proc.name in (nginx, sh, bash)
  output: >
    Unexpected process started in container
    (user=%user.name command=%proc.cmdline container=%container.name)
  priority: WARNING
```

## 🔒 Bonnes pratiques implémentées

### SecurityContext strict

Tous les déploiements utilisent un SecurityContext restrictif :

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 101
  allowPrivilegeEscalation: false
  capabilities:
    drop:
      - ALL
  readOnlyRootFilesystem: true
```

### Resource Limits

Tous les pods ont des limites de ressources :

```yaml
resources:
  requests:
    memory: "64Mi"
    cpu: "100m"
  limits:
    memory: "128Mi"
    cpu: "200m"
```

### Network Policies

Exemple de NetworkPolicy pour isoler les pods :

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: demo
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
```

### Pod Security Standards

Le cluster applique les standards de sécurité :

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: demo
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/audit: restricted
    pod-security.kubernetes.io/warn: restricted
```

## 📊 Rapports de sécurité

### Générer un rapport complet

```bash
# Script pour générer un rapport de sécurité
cat << 'EOF' > generate-security-report.sh
#!/bin/bash

echo "=== Security Report ==="
echo "Date: $(date)"
echo ""

echo "=== Vulnerability Summary ==="
kubectl get vulnerabilityreports -A -o json | \
  jq '.items[] | {
    name: .metadata.name,
    namespace: .metadata.namespace,
    critical: .report.summary.criticalCount,
    high: .report.summary.highCount,
    medium: .report.summary.mediumCount
  }'

echo ""
echo "=== Policy Violations ==="
kubectl get constraints -o json | \
  jq '.items[] | select(.status.totalViolations > 0) | {
    kind: .kind,
    name: .metadata.name,
    violations: .status.totalViolations
  }'

echo ""
echo "=== Falco Alerts (Last 100) ==="
kubectl logs -n falco -l app.kubernetes.io/name=falco --tail=100 | \
  grep "Priority:" || echo "No alerts"
EOF

chmod +x generate-security-report.sh
./generate-security-report.sh
```

### Dashboard Grafana (optionnel)

Pour visualiser les métriques de sécurité :

```bash
# Installer Prometheus + Grafana
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install kube-prometheus prometheus-community/kube-prometheus-stack -n monitoring --create-namespace

# Port-forward Grafana
kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80

# Default credentials: admin / prom-operator
```

## 🚨 Réponse aux incidents

### Processus de réponse

1. **Détection** : Alertes Falco ou rapports Trivy
2. **Évaluation** : Analyser la criticité
3. **Isolation** : NetworkPolicy pour isoler le pod
4. **Investigation** : Logs et events Kubernetes
5. **Remédiation** : Patch ou rollback
6. **Post-mortem** : Documentation de l'incident

### Commandes utiles

```bash
# Isoler un pod compromis
kubectl label pod <pod-name> security=quarantine -n <namespace>

# Voir les events récents
kubectl get events -n <namespace> --sort-by='.lastTimestamp'

# Extraire les logs d'un pod
kubectl logs <pod-name> -n <namespace> --previous > incident-logs.txt

# Supprimer un pod compromis
kubectl delete pod <pod-name> -n <namespace>
```

## 🔄 Maintenance de sécurité

### Mises à jour régulières

```bash
# Mettre à jour Trivy Operator
helm upgrade trivy-operator aqua/trivy-operator -n trivy-system

# Mettre à jour Falco
helm upgrade falco falcosecurity/falco -n falco

# Mettre à jour Gatekeeper
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/release-3.14/deploy/gatekeeper.yaml
```

### Scan périodique

Ajoutez un CronJob pour scanner régulièrement :

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: security-scan
  namespace: default
spec:
  schedule: "0 2 * * *"  # Tous les jours à 2h
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: trivy
            image: aquasec/trivy:latest
            command:
            - trivy
            - image
            - --severity
            - CRITICAL,HIGH
            - nginx:latest
          restartPolicy: OnFailure
```

## 📚 Ressources

- [CIS Kubernetes Benchmark](https://www.cisecurity.org/benchmark/kubernetes)
- [OWASP Kubernetes Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Kubernetes_Security_Cheat_Sheet.html)
- [NSA Kubernetes Hardening Guide](https://media.defense.gov/2022/Aug/29/2003066362/-1/-1/0/CTR_KUBERNETES_HARDENING_GUIDANCE_1.2_20220829.PDF)

## ✅ Checklist de sécurité

- [ ] Secrets gérés avec des outils dédiés (pas dans Git)
- [ ] SecurityContext configuré sur tous les pods
- [ ] Resource limits définis
- [ ] Images scannées pour vulnérabilités
- [ ] NetworkPolicies en place
- [ ] RBAC configuré avec principe du moindre privilège
- [ ] Logs centralisés
- [ ] Monitoring de sécurité actif
- [ ] Politiques OPA appliquées
- [ ] Plan de réponse aux incidents documenté

---

**Rappel** : La sécurité est un processus continu, pas un état final. Restez vigilant ! 🛡️
