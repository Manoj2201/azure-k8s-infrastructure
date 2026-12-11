module "acr" {
  source = "../../modules/acr"

  resource_group_name           = azurerm_resource_group.this.name
  location                      = azurerm_resource_group.this.location
  acr_name                      = local.names.acr
  sku                           = var.acr_sku
  public_network_access_enabled = var.acr_public_network_access_enabled
  zone_redundancy_enabled       = var.acr_zone_redundancy_enabled
  log_analytics_workspace_id    = module.monitoring.log_analytics_workspace_id
  tags                          = local.common_tags
}
