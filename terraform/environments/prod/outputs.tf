output "resource_group_name" {
  description = "Name of the prod resource group."
  value       = azurerm_resource_group.this.name
}

output "vnet_id" {
  description = "Resource ID of the prod Virtual Network."
  value       = module.networking.vnet_id
}

output "aks_subnet_id" {
  description = "Resource ID of the AKS node subnet."
  value       = module.networking.aks_subnet_id
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = module.monitoring.log_analytics_workspace_id
}

output "acr_id" {
  description = "Resource ID of the Azure Container Registry."
  value       = module.acr.acr_id
}

output "acr_login_server" {
  description = "Login server URL of the Azure Container Registry."
  value       = module.acr.acr_login_server
}

output "aks_cluster_id" {
  description = "Resource ID of the AKS cluster."
  value       = module.aks.cluster_id
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster."
  value       = module.aks.cluster_name
}

output "aks_oidc_issuer_url" {
  description = "OIDC issuer URL used by Workload Identity in downstream security/GitOps repositories."
  value       = module.aks.oidc_issuer_url
}

output "aks_kubelet_identity_principal_id" {
  description = "Principal ID of the AKS kubelet User-Assigned Managed Identity."
  value       = module.aks.kubelet_identity_principal_id
}
