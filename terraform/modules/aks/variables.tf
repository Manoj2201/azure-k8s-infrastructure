variable "resource_group_name" {
  description = "Name of the resource group where AKS resources will be deployed."
  type        = string
}

variable "location" {
  description = "Azure region for the AKS cluster."
  type        = string
}

variable "cluster_name" {
  description = "Name of the AKS cluster."
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS API server."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the AKS cluster. Leave null for Azure default supported version."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "AKS SKU tier (Free, Standard, or Premium)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "AKS sku_tier must be one of: Free, Standard, Premium."
  }
}

variable "aks_subnet_id" {
  description = "Resource ID of the subnet where AKS nodes will be placed."
  type        = string
}

variable "acr_id" {
  description = "Resource ID of the Azure Container Registry to grant AcrPull access."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace for Container Insights and diagnostics."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra ID tenant ID for cluster authentication. Defaults to current tenant if null."
  type        = string
  default     = null
}

variable "admin_group_object_ids" {
  description = "List of Microsoft Entra ID group object IDs granted cluster admin privileges."
  type        = list(string)

  validation {
    condition     = length(var.admin_group_object_ids) > 0
    error_message = "At least one Entra ID admin group object ID must be provided."
  }
}

variable "private_cluster_enabled" {
  description = "Whether the AKS API server is private (no public endpoint)."
  type        = bool
  default     = false
}

variable "authorized_ip_ranges" {
  description = "Allowed IP CIDR ranges for the AKS API server when private_cluster_enabled is false."
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(var.authorized_ip_ranges, "0.0.0.0/0")
    error_message = "0.0.0.0/0 is not permitted in authorized_ip_ranges; specify explicit administrative CIDR ranges."
  }
}

variable "system_pool_vm_size" {
  description = "VM size for the system node pool."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "system_pool_min_count" {
  description = "Minimum node count for the system node pool."
  type        = number
  default     = 2
}

variable "system_pool_max_count" {
  description = "Maximum node count for the system node pool."
  type        = number
  default     = 3
}

variable "workload_pool_vm_size" {
  description = "VM size for the user workload node pool."
  type        = string
  default     = "Standard_D4s_v5"
}

variable "workload_pool_min_count" {
  description = "Minimum node count for the user workload node pool."
  type        = number
  default     = 1
}

variable "workload_pool_max_count" {
  description = "Maximum node count for the user workload node pool."
  type        = number
  default     = 4
}

variable "node_os_sku" {
  description = "OS SKU for AKS nodes (Ubuntu or AzureLinux)."
  type        = string
  default     = "AzureLinux"

  validation {
    condition     = contains(["Ubuntu", "AzureLinux"], var.node_os_sku)
    error_message = "node_os_sku must be Ubuntu or AzureLinux."
  }
}

variable "availability_zones" {
  description = "Availability zones for AKS node pools."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "pod_cidr" {
  description = "Pod CIDR used by Azure CNI Overlay."
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "Kubernetes service CIDR (must not overlap with VNet or pod CIDR)."
  type        = string
  default     = "172.16.0.0/16"
}

variable "dns_service_ip" {
  description = "IP address within service_cidr assigned to Kubernetes DNS."
  type        = string
  default     = "172.16.0.10"
}

variable "azure_policy_enabled" {
  description = "Enable Azure Policy Add-on for AKS."
  type        = bool
  default     = true
}

variable "control_plane_identity_name" {
  description = "Name of the User-Assigned Managed Identity for the AKS control plane."
  type        = string
}

variable "kubelet_identity_name" {
  description = "Name of the User-Assigned Managed Identity for the AKS kubelet."
  type        = string
}

variable "tags" {
  description = "Resource tags applied to AKS resources."
  type        = map(string)
  default     = {}
}
