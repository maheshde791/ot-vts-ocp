# OpenText VTS 26.1 — Azure AKS Terraform Infrastructure (`vts-aks-terraform`)

Stage 1 infrastructure-as-code definitions for provisioning the **Azure Kubernetes Service (AKS)** cluster before deploying the VTS Helm chart (`../vts-aks-helm`).

---

## 1. Architecture Alignment
- **Private Standard AKS:** Enforces `sku_tier = "Standard"` and `private_cluster_enabled = true` for enterprise environments (`dev`, `test`, `prod`).
- **System + User Node Pools:** Separates Kubernetes system workloads (`systempool`) from VTS stateful pods (`vtsuserpool`, labeled `workload=vts`).
- **Multi-AZ ZRS Readiness:** Provisions **3 User nodes across Availability Zones `1`, `2`, and `3`** (`1` node per zone) in `test` and `prod` so Zone-Redundant Storage (`managed-csi-zrs`) PVCs can fail over cleanly across zones.
- **Enterprise Terraform Enterprise (TFE) Integration:**
  - `versions.tf` includes a commented `cloud {}` block for TFE remote state and policy execution.
  - In Enterprise Landing Zone (ELZ) builds, `azurerm_*` blocks in `main.tf` are swapped for the Cloud Platform Team's approved private TFE modules (AKS, Private Application Gateway, Key Vault, Defender, Diagnostics).

---

## 2. Directory Structure

```text
vts-aks-terraform/
├── versions.tf                  # Terraform & azurerm provider + TFE cloud backend config
├── variables.tf                 # Generic input variable definitions
├── main.tf                      # AKS cluster, System/User node pools, Log Analytics
├── outputs.tf                   # Cluster name, Kubelet Identity ID, kubectl connect command
└── environments/
    ├── kodekloud.tfvars         # Sandbox profile (existing RG, Free tier, 2x Standard_D2s_v3, no AZs)
    ├── dev.tfvars               # Enterprise Dev (australiaeast, Private Standard AKS)
    ├── test.tfvars              # Enterprise Test (australiaeast, Private Standard AKS, 3 AZs)
    └── prod.tfvars              # Enterprise Prod (australiaeast, Private Standard AKS, 3 AZs)
```

---

## 3. Sandbox Execution (`kodekloud.tfvars`)

```bash
# 1. Retrieve pre-assigned KodeKloud Resource Group
RG=$(az group list --query "[0].name" -o tsv)
sed -i "s/<PRE_ASSIGNED_KODEKLOUD_RG>/$RG/" environments/kodekloud.tfvars

# 2. Initialize, validate, plan, and apply
terraform init
terraform validate
terraform plan -var-file=environments/kodekloud.tfvars
terraform apply -var-file=environments/kodekloud.tfvars -auto-approve

# 3. Connect kubectl
az aks get-credentials --resource-group "$RG" --name vts-aks-tf-sandbox --overwrite-existing
kubectl get nodes
```

After Stage 1 completes, proceed to **`../vts-aks-helm`** to deploy the VTS application workloads.
