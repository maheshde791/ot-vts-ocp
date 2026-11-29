variable "environment" {
  description = "Target environment name (kodekloud, dev, test, prod)"
  type        = string
}

variable "location" {
  description = "Azure region (e.g., australiaeast for Enterprise, eastus for sandbox)"
  type        = string
  default     = "australiaeast"
}

variable "create_resource_group" {
  description = "Create a new Resource Group (false in KodeKloud sandbox where RG is pre-assigned)"
  type        = bool
  default     = true
}

variable "resource_group_name" {
  description = "Target Azure Resource Group name"
  type        = string
}

variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
}

variable "kubernetes_version" {
  description = "AKS Kubernetes control-plane version"
  type        = string
  default     = "1.31"
}

variable "sku_tier" {
  description = "AKS SKU tier (Standard for Enterprise SLA, Free for sandbox)"
  type        = string
  default     = "Standard"
}

variable "private_cluster_enabled" {
  description = "Enable Private AKS API server (true in Enterprise ELZ, false in sandbox)"
  type        = bool
  default     = true
}

variable "system_node_count" {
  description = "Initial node count for the System node pool"
  type        = number
  default     = 2
}

variable "system_vm_size" {
  description = "VM SKU for the System node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "enable_user_node_pool" {
  description = "Provision a dedicated User node pool for VTS workloads"
  type        = bool
  default     = true
}

variable "user_node_count" {
  description = "Node count for the User node pool (3 = 1 node per AZ for ZRS failover)"
  type        = number
  default     = 3
}

variable "user_vm_size" {
  description = "VM SKU for the User node pool"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "availability_zones" {
  description = "Availability Zones for node pools (empty list for single-zone sandbox)"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "enable_monitoring" {
  description = "Enable Log Analytics / Container Insights & diagnostics (false in KodeKloud sandbox)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Standard enterprise resource tags"
  type        = map(string)
  default     = {}
}
