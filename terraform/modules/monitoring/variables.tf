variable "resource_group_name" {
  description = "Name of the resource group for monitoring resources."
  type        = string
}

variable "location" {
  description = "Azure region for monitoring resources."
  type        = string
}

variable "workspace_name" {
  description = "Name of the Log Analytics workspace."
  type        = string
}

variable "sku" {
  description = "Pricing SKU for the Log Analytics workspace."
  type        = string
  default     = "PerGB2018"
}

variable "retention_in_days" {
  description = "Number of days to retain logs in the workspace (30-730)."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "Log Analytics retention_in_days must be between 30 and 730."
  }
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap in GB (-1 for unlimited)."
  type        = number
  default     = 5
}

variable "internet_ingestion_enabled" {
  description = "Whether ingestion from the public internet is enabled."
  type        = bool
  default     = true
}

variable "internet_query_enabled" {
  description = "Whether querying from the public internet is enabled."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Resource tags applied to monitoring resources."
  type        = map(string)
  default     = {}
}
