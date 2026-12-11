module "aks" {
  source = "../../modules/aks"

  resource_group_name         = azurerm_resource_group.this.name
  location                    = azurerm_resource_group.this.location
  cluster_name                = local.names.aks_cluster
  dns_prefix                  = local.names.aks_dns_prefix
  kubernetes_version          = var.kubernetes_version
  sku_tier                    = var.aks_sku_tier
  aks_subnet_id               = module.networking.aks_subnet_id
  acr_id                      = module.acr.acr_id
  log_analytics_workspace_id  = module.monitoring.log_analytics_workspace_id
  tenant_id                   = var.tenant_id
  admin_group_object_ids      = var.admin_group_object_ids
  private_cluster_enabled     = var.private_cluster_enabled
  authorized_ip_ranges        = var.authorized_ip_ranges
  system_pool_vm_size         = var.system_pool_vm_size
  system_pool_min_count       = var.system_pool_min_count
  system_pool_max_count       = var.system_pool_max_count
  workload_pool_vm_size       = var.workload_pool_vm_size
  workload_pool_min_count     = var.workload_pool_min_count
  workload_pool_max_count     = var.workload_pool_max_count
  availability_zones          = var.availability_zones
  control_plane_identity_name = local.names.aks_control_plane_identity
  kubelet_identity_name       = local.names.aks_kubelet_identity
  tags                        = local.common_tags
}
