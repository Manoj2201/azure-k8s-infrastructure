variable "subscription_id" {
  description = "Azure subscription ID. Leave null to use ARM_SUBSCRIPTION_ID or OIDC context."
  type        = string
  default     = null
}

variable "tenant_id" {
  description = "Microsoft Entra ID tenant ID. Leave null to use the authenticated tenant."
  type        = string
  default     = null
}

variable "project_name" {
  description = "Short alphanumeric project identifier used for consistent resource naming."
  type        = string
  default     = "azk8s"

  validation {
    condition     = can(regex("^[a-z0-9]{2,12}$", var.project_name))
    error_message = "project_name must be 2 to 12 lowercase alphanumeric characters."
  }
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "e2e"

  validation {
    condition     = var.environment == "e2e"
    error_message = "This directory is scoped exclusively to the e2e environment."
  }
}

variable "location" {
  description = "Azure region for e2e resources."
  type        = string
  default     = "eastus2"
}

variable "location_short" {
  description = "Short region code used in resource names."
  type        = string
  default     = "eus2"
}

variable "owner" {
  description = "Team or individual owning the environment."
  type        = string
  default     = "platform-security"
}

variable "cost_center" {
  description = "Cost center identifier for billing allocation."
  type        = string
  default     = "security-e2e"
}

variable "additional_tags" {
  description = "Additional custom tags merged into common resource tags."
  type        = map(string)
  default     = {}
}

# Networking (isolated non-overlapping CIDR block for e2e)
variable "vnet_address_space" {
  description = "Virtual Network CIDR address space for e2e."
  type        = list(string)
  default     = ["10.30.0.0/16"]
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes for the AKS node subnet."
  type        = list(string)
  default     = ["10.30.0.0/20"]
}

variable "private_endpoints_subnet_address_prefixes" {
  description = "Address prefixes for the private endpoints subnet."
  type        = list(string)
  default     = ["10.30.16.0/24"]
}

# Monitoring
variable "log_retention_in_days" {
  description = "Log Analytics retention period in days."
  type        = number
  default     = 60
}

variable "log_daily_quota_gb" {
  description = "Daily ingestion cap in GB for Log Analytics."
  type        = number
  default     = 20
}

# ACR
variable "acr_name_suffix" {
  description = "Unique alphanumeric suffix appended to the ACR name for global uniqueness."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{4,16}$", var.acr_name_suffix))
    error_message = "acr_name_suffix must be 4 to 16 lowercase alphanumeric characters."
  }
}

variable "acr_sku" {
  description = "Azure Container Registry SKU."
  type        = string
  default     = "Premium"
}

variable "acr_public_network_access_enabled" {
  description = "Whether public network access is enabled for ACR."
  type        = bool
  default     = true
}

variable "acr_zone_redundancy_enabled" {
  description = "Enable zone redundancy for Premium ACR."
  type        = bool
  default     = true
}

# AKS
variable "kubernetes_version" {
  description = "Kubernetes version for AKS. Leave null for Azure default supported version."
  type        = string
  default     = null
}

variable "aks_sku_tier" {
  description = "AKS pricing SKU tier."
  type        = string
  default     = "Standard"
}

variable "admin_group_object_ids" {
  description = "Microsoft Entra ID group object IDs granted AKS cluster admin access."
  type        = list(string)
}

variable "private_cluster_enabled" {
  description = "Whether the AKS API server is private."
  type        = bool
  default     = false
}

variable "authorized_ip_ranges" {
  description = "Authorized public IP CIDR ranges allowed to reach the AKS API server."
  type        = list(string)
}

variable "system_pool_vm_size" {
  description = "VM size for the AKS system node pool."
  type        = string
  default     = "Standard_D4s_v5"
}

variable "system_pool_min_count" {
  description = "Minimum node count for the AKS system node pool."
  type        = number
  default     = 2
}

variable "system_pool_max_count" {
  description = "Maximum node count for the AKS system node pool."
  type        = number
  default     = 4
}

variable "workload_pool_vm_size" {
  description = "VM size for the AKS workload node pool."
  type        = string
  default     = "Standard_D4s_v5"
}

variable "workload_pool_min_count" {
  description = "Minimum node count for the AKS workload node pool."
  type        = number
  default     = 2
}

variable "workload_pool_max_count" {
  description = "Maximum node count for the AKS workload node pool."
  type        = number
  default     = 6
}

variable "availability_zones" {
  description = "Availability zones for AKS node pools."
  type        = list(string)
  default     = ["1", "2", "3"]
}
