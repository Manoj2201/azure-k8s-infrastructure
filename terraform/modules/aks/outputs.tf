output "cluster_id" {
  description = "Resource ID of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.id
}

output "cluster_name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.name
}

output "cluster_fqdn" {
  description = "FQDN of the AKS cluster API server."
  value       = azurerm_kubernetes_cluster.this.fqdn
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for Kubernetes Workload Identity federation."
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
}

output "control_plane_identity_id" {
  description = "Resource ID of the AKS control plane User-Assigned Managed Identity."
  value       = azurerm_user_assigned_identity.control_plane.id
}

output "control_plane_identity_principal_id" {
  description = "Principal ID of the AKS control plane User-Assigned Managed Identity."
  value       = azurerm_user_assigned_identity.control_plane.principal_id
}

output "kubelet_identity_id" {
  description = "Resource ID of the AKS kubelet User-Assigned Managed Identity."
  value       = azurerm_user_assigned_identity.kubelet.id
}

output "kubelet_identity_principal_id" {
  description = "Principal ID of the AKS kubelet User-Assigned Managed Identity."
  value       = azurerm_user_assigned_identity.kubelet.principal_id
}

output "node_resource_group" {
  description = "Auto-generated resource group containing AKS cluster infrastructure."
  value       = azurerm_kubernetes_cluster.this.node_resource_group
}
