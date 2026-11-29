terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Enterprise Terraform Enterprise (TFE) API Backend:
  # Uncomment and configure organization/workspace tags for TFE execution.
  # For local/KodeKloud sandbox testing, keep local state (default when block is omitted).
  #
  # cloud {
  #   organization = "enterprise-org"
  #   workspaces {
  #     tags = ["vts", "aks"]
  #   }
  # }
}

provider "azurerm" {
  features {}
}
