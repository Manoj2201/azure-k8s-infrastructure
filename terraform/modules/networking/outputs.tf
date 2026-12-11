output "vnet_id" {
  description = "Resource ID of the Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "aks_subnet_id" {
  description = "Resource ID of the AKS node subnet."
  value       = azurerm_subnet.aks_nodes.id
}

output "aks_subnet_name" {
  description = "Name of the AKS node subnet."
  value       = azurerm_subnet.aks_nodes.name
}

output "private_endpoints_subnet_id" {
  description = "Resource ID of the private endpoints subnet."
  value       = azurerm_subnet.private_endpoints.id
}

output "aks_nsg_id" {
  description = "Resource ID of the AKS subnet Network Security Group."
  value       = azurerm_network_security_group.aks_nodes.id
}
