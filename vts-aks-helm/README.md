# OpenText VTS 26.1 — Enterprise AKS Helm Chart (`vts-aks-helm`)

Stage 2 application chart for deploying isolated **OpenText VTS 26.1** tenant releases onto the Azure AKS cluster provisioned by **`../vts-aks-terraform`**.

---

## 1. Key Design Features
- **Single Generic Chart, Multi-Tenant Releases:** Deploys `vts-app1-team`, `vts-app2-team`, or additional isolated tenants using one shared template set.
- **Enterprise Ingress Flexibility:** Supports **`appgw`** (Private Application Gateway / AGIC), **`istio`** (`Gateway` + `VirtualService`), or **`none`** (`LoadBalancer` for sandbox testing).
- **Hardened Pod Security:** `runAsNonRoot: true`, `UID/GID 54345`, `allowPrivilegeEscalation: false`, `capabilities: drop: [ALL]`, `seccompProfile: RuntimeDefault`.
- **Externalized Secrets & TLS:** Renders `/opt/OT/OT_VTS/web/configure.json` (`0600`) at container startup from Kubernetes Secrets (managed by Key Vault CSI / ExternalSecrets in Enterprise AKS, or created inline when `secret.create=true` in sandbox).
- **Validated Health & Storage:** Uses `tcpSocket: 8443` probes (avoiding `httpGet` `401` Basic Auth failures), `Recreate` strategy, `preStop` Valkey flush, and `managed-csi-zrs` for Multi-AZ failover in `test`/`prod`.

---

## 2. Chart Structure

```text
vts-aks-helm/
├── Chart.yaml
├── values.yaml                        # Generic chart defaults
├── templates/
│   ├── _helpers.tpl                   # Naming, labels, and digest/tag image helper
│   ├── pvc.yaml                       # RWO PersistentVolumeClaim (managed-csi / managed-csi-zrs)
│   ├── secret.yaml                    # Optional Secret creation (sandbox only)
│   ├── configmap.yaml                 # configure.json template + CVE-remediated NGINX config
│   ├── deployment.yaml                # Hardened Pod + Secret injection + tcpSocket probes + preStop
│   ├── service.yaml                   # ClusterIP (Enterprise) or LoadBalancer (Sandbox)
│   ├── ingress-appgw.yaml             # Azure Application Gateway Ingress (ingress.mode=appgw)
│   └── istio-ingress.yaml             # Istio Gateway + VirtualService (ingress.mode=istio)
└── environments/
    ├── values-kodekloud.yaml          # Sandbox profile (Docker Hub, managed-csi, LoadBalancer)
    ├── values-dev.yaml                # Enterprise Dev
    ├── values-test.yaml               # Enterprise Test (ZRS, ClusterIP, AppGW/Istio)
    └── values-prod.yaml               # Enterprise Prod (ZRS, ClusterIP, AppGW/Istio)
```

---

## 3. Sandbox Deployment (`values-kodekloud.yaml`)

```bash
# 1. Create namespace & sandbox TLS Secret
kubectl create namespace lre-vts
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /tmp/vts-tls.key -out /tmp/vts-tls.crt \
  -subj "/CN=vts-app1.internal.cloud.corp"
kubectl create secret tls vts-app1-tls-cert -n lre-vts \
  --cert=/tmp/vts-tls.crt --key=/tmp/vts-tls.key
rm -f /tmp/vts-tls.crt /tmp/vts-tls.key

# 2. Validate & preview rendered YAMLs
helm lint ./vts-aks-helm
helm template vts-app1 ./vts-aks-helm -f ./vts-aks-helm/environments/values-kodekloud.yaml

# 3. Deploy App1 release
helm upgrade --install vts-app1 ./vts-aks-helm \
  -n lre-vts \
  -f ./vts-aks-helm/environments/values-kodekloud.yaml

# 4. Deploy isolated App2 release using the same chart
kubectl create secret tls vts-app2-tls-cert -n lre-vts \
  --cert=/tmp/vts-tls.crt --key=/tmp/vts-tls.key # (generate separate cert for app2)
helm upgrade --install vts-app2 ./vts-aks-helm \
  -n lre-vts \
  -f ./vts-aks-helm/environments/values-kodekloud.yaml \
  --set tenantName=app2-team \
  --set secret.name=vts-app2-credentials \
  --set tls.secretName=vts-app2-tls-cert

# 5. Verify releases & workloads
helm list -n lre-vts
kubectl get pods,pvc,svc -n lre-vts
```

---

## 4. ArgoCD GitOps Integration (Enterprise AKS)

ArgoCD deploys this chart directly from Git without running `helm package`:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: vts-app1-test
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://git.internal.cloud.corp/performance/vts-aks-repo.git
    targetRevision: main
    path: vts-aks-helm
    helm:
      valueFiles:
        - environments/values-test.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: lre-vts
  syncPolicy:
    automated:
      prune: false
      selfHeal: true
```
