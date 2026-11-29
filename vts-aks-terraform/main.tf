# ==============================================================================
# Azure AKS Infrastructure for OpenText VTS 26.1
# ==============================================================================
# Note: In Enterprise Landing Zone (ELZ) environments, replace raw azurerm_*
# resources below with the Cloud Platform Team's approved private TFE modules
# (AKS, Private Application Gateway, Key Vault, Defender, Diagnostics).
# ==============================================================================

data "azurerm_resource_group" "existing" {
  count = var.create_resource_group ? 0 : 1
  name  = var.resource_group_name
}

resource "azurerm_resource_group" "vts" {
  count    = var.create_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

locals {
  rg_name     = var.create_resource_group ? azurerm_resource_group.vts[0].name : data.azurerm_resource_group.existing[0].name
  rg_location = var.create_resource_group ? azurerm_resource_group.vts[0].location : data.azurerm_resource_group.existing[0].location
}

resource "azurerm_log_analytics_workspace" "vts" {
  count               = var.enable_monitoring ? 1 : 0
  name                = "${var.cluster_name}-law"
  location            = local.rg_location
  resource_group_name = local.rg_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_kubernetes_cluster" "vts" {
  name                    = var.cluster_name
  location                = local.rg_location
  resource_group_name     = local.rg_name
  dns_prefix              = var.cluster_name
  kubernetes_version      = var.kubernetes_version
  sku_tier                = var.sku_tier
  private_cluster_enabled = var.private_cluster_enabled

  default_node_pool {
    name       = "systempool"
    node_count = var.system_node_count
    vm_size    = var.system_vm_size
    zones      = length(var.availability_zones) > 0 ? var.availability_zones : null
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    load_balancer_sku   = "standard"
  }

  dynamic "oms_agent" {
    for_each = var.enable_monitoring ? [1] : []
    content {
      log_analytics_workspace_id = azurerm_log_analytics_workspace.vts[0].id
    }
  }

  tags = var.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "vts_user" {
  count                 = var.enable_user_node_pool ? 1 : 0
  name                  = "vtsuserpool"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.vts.id
  vm_size               = var.user_vm_size
  node_count            = var.user_node_count
  zones                 = length(var.availability_zones) > 0 ? var.availability_zones : null
  mode                  = "User"

  node_labels = {
    workload = "vts"
  }

  tags = var.tags
}
