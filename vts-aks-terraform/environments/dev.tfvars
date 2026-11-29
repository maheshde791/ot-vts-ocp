# Enterprise Cloud Landing Zone - DEV Environment
# In TFE, substitute azurerm_kubernetes_cluster with Cloud Platform Team's approved private AKS module.

environment             = "dev"
location                = "australiaeast"
create_resource_group   = true
resource_group_name     = "rg-vts-aks-dev-01"
cluster_name            = "aks-vts-dev-01"
kubernetes_version      = "1.31"
sku_tier                = "Standard"
private_cluster_enabled = true

system_node_count       = 2
system_vm_size          = "Standard_D2s_v3"
enable_user_node_pool   = true
user_node_count         = 2
user_vm_size            = "Standard_D4s_v5"
availability_zones      = ["1", "2"]
enable_monitoring       = true

tags = {
  environment = "dev"
  workload    = "opentext-vts"
  managed_by  = "terraform-enterprise"
}
