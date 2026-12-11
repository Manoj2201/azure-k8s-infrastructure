locals {
  name_prefix = "${var.project_name}-${var.environment}"

  names = {
    resource_group             = "rg-${local.name_prefix}-${var.location_short}"
    vnet                       = "vnet-${local.name_prefix}-${var.location_short}"
    aks_subnet                 = "snet-${local.name_prefix}-aks"
    private_endpoints_subnet   = "snet-${local.name_prefix}-pe"
    aks_nsg                    = "nsg-${local.name_prefix}-aks"
    private_endpoints_nsg      = "nsg-${local.name_prefix}-pe"
    log_analytics_workspace    = "law-${local.name_prefix}-${var.location_short}"
    acr                        = "acr${var.project_name}${var.environment}${var.acr_name_suffix}"
    aks_cluster                = "aks-${local.name_prefix}-${var.location_short}"
    aks_dns_prefix             = "${local.name_prefix}-${var.location_short}"
    aks_control_plane_identity = "id-${local.name_prefix}-aks-cp"
    aks_kubelet_identity       = "id-${local.name_prefix}-aks-kubelet"
  }

  common_tags = merge(
    {
      Project     = "azure-k8s-security-platform"
      Environment = var.environment
      ManagedBy   = "terraform"
      Repository  = "azure-k8s-infrastructure"
      Owner       = var.owner
      CostCenter  = var.cost_center
    },
    var.additional_tags
  )
}

resource "azurerm_resource_group" "this" {
  name     = local.names.resource_group
  location = var.location
  tags     = local.common_tags
}
