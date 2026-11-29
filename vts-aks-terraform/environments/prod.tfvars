# Enterprise Cloud Landing Zone - PROD Environment
# Private Standard AKS, System + User node pools across 3 Availability Zones for ZRS failover.

environment             = "prod"
location                = "australiaeast"
create_resource_group   = true
resource_group_name     = "rg-vts-aks-prod-01"
cluster_name            = "aks-vts-prod-01"
kubernetes_version      = "1.31"
sku_tier                = "Standard"
private_cluster_enabled = true

system_node_count       = 3
system_vm_size          = "Standard_D4s_v5"
enable_user_node_pool   = true
user_node_count         = 3 # 1 node per Availability Zone (1, 2, 3) for ZRS PVC failover
user_vm_size            = "Standard_D8s_v5"
availability_zones      = ["1", "2", "3"]
enable_monitoring       = true

tags = {
  environment = "prod"
  workload    = "opentext-vts"
  managed_by  = "terraform-enterprise"
}
