variable "resource_group_name" {
  description = "Name of the resource group where the ACR will be deployed."
  type        = string
}

variable "location" {
  description = "Azure region for the ACR."
  type        = string
}

variable "acr_name" {
  description = "Globally unique alphanumeric name for the Azure Container Registry (5-50 chars)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "ACR name must be 5 to 50 alphanumeric characters with no hyphens or special characters."
  }
}

variable "sku" {
  description = "SKU tier for the Azure Container Registry (Basic, Standard, or Premium)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "ACR SKU must be one of: Basic, Standard, Premium."
  }
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled for the ACR."
  type        = bool
  default     = true
}

variable "zone_redundancy_enabled" {
  description = "Enable zone redundancy (only supported for Premium SKU)."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Optional Log Analytics workspace ID for ACR diagnostic logs and metrics."
  type        = string
  default     = null
}

variable "enable_diagnostics" {
  description = "Enable Azure Monitor diagnostic settings for ACR."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Resource tags applied to the ACR."
  type        = map(string)
  default     = {}
}