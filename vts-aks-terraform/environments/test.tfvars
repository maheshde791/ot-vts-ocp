# Enterprise Cloud Landing Zone - TEST Environment
# Aligned with Budgetary Guidance: Private Standard AKS, System/User node pools, Multi-AZ (Zones 1-3) for ZRS disks.

environment             = "test"
location                = "australiaeast"
create_resource_group   = true
resource_group_name     = "rg-vts-aks-test-01"
cluster_name            = "aks-vts-test-01"
kubernetes_version      = "1.31"
sku_tier                = "Standard"
private_cluster_enabled = true

system_node_count       = 3
system_vm_size          = "Standard_D2s_v3"
enable_user_node_pool   = true
user_node_count         = 3 # 1 node per Availability Zone (1, 2, 3) for ZRS PVC failover
user_vm_size            = "Standard_D4s_v5"
availability_zones      = ["1", "2", "3"]
enable_monitoring       = true

tags = {
  environment = "test"
  workload    = "opentext-vts"
  managed_by  = "terraform-enterprise"
}
