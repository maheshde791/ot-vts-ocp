# KodeKloud Azure Playground Sandbox Profile
# Replace resource_group_name with: az group list --query "[0].name" -o tsv

environment             = "kodekloud"
location                = "eastus"
create_resource_group   = false
resource_group_name     = "<PRE_ASSIGNED_KODEKLOUD_RG>"
cluster_name            = "vts-aks-tf-sandbox"
kubernetes_version      = "1.31"
sku_tier                = "Free"
private_cluster_enabled = false

# KodeKloud sandbox caps VMSS at 3 nodes total and restricts SKUs to Standard_D2s_v3 / B2s
system_node_count       = 2
system_vm_size          = "Standard_D2s_v3"
enable_user_node_pool   = false
availability_zones      = []

# Container Insights / Azure Monitor must be disabled in KodeKloud sandbox
enable_monitoring       = false

tags = {
  environment = "sandbox"
  workload    = "opentext-vts"
}
