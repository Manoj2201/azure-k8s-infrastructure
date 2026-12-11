terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Remote state via Azure Storage (configured dynamically in CI/CD via -backend-config and OIDC).
  backend "azurerm" {}

  # Optional future migration to Terraform Cloud (HCP Terraform):
  # cloud {
  #   organization = "your-terraform-cloud-org"
  #   workspaces {
  #     name = "azure-k8s-infrastructure-prod"
  #   }
  # }
}

provider "azurerm" {
  subscription_id = var.subscription_id

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
