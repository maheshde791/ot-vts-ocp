output "resource_group_name" {
  description = "Azure Resource Group hosting the AKS cluster"
  value       = local.rg_name
}

output "aks_cluster_name" {
  description = "Provisioned AKS cluster name"
  value       = azurerm_kubernetes_cluster.vts.name
}

output "aks_kubelet_identity_object_id" {
  description = "Kubelet Managed Identity Object ID (for ACR AcrPull / Key Vault RBAC)"
  value       = azurerm_kubernetes_cluster.vts.kubelet_identity[0].object_id
}

output "kubectl_connect_command" {
  description = "Command to merge AKS credentials into kubeconfig"
  value       = "az aks get-credentials --resource-group ${local.rg_name} --name ${azurerm_kubernetes_cluster.vts.name}"
}
