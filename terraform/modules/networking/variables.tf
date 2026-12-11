variable "resource_group_name" {
  description = "Name of the resource group where networking resources will be deployed."
  type        = string
}

variable "location" {
  description = "Azure region for networking resources."
  type        = string
}

variable "vnet_name" {
  description = "Name of the Virtual Network."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space CIDR blocks for the Virtual Network."
  type        = list(string)

  validation {
    condition     = length(var.vnet_address_space) > 0
    error_message = "At least one VNet address space CIDR must be specified."
  }
}

variable "aks_subnet_name" {
  description = "Name of the subnet dedicated to AKS nodes."
  type        = string
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes for the AKS node subnet."
  type        = list(string)

  validation {
    condition     = length(var.aks_subnet_address_prefixes) > 0
    error_message = "At least one address prefix must be specified for the AKS subnet."
  }
}

variable "private_endpoints_subnet_name" {
  description = "Name of the subnet dedicated to private endpoints."
  type        = string
}

variable "private_endpoints_subnet_address_prefixes" {
  description = "Address prefixes for the private endpoints subnet."
  type        = list(string)

  validation {
    condition     = length(var.private_endpoints_subnet_address_prefixes) > 0
    error_message = "At least one address prefix must be specified for the private endpoints subnet."
  }
}

variable "aks_nsg_name" {
  description = "Name of the Network Security Group attached to the AKS subnet."
  type        = string
}

variable "private_endpoints_nsg_name" {
  description = "Name of the Network Security Group attached to the private endpoints subnet."
  type        = string
}

variable "tags" {
  description = "Resource tags applied to all networking resources."
  type        = map(string)
  default     = {}
}
