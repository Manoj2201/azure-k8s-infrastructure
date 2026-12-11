module "networking" {
  source = "../../modules/networking"

  resource_group_name                       = azurerm_resource_group.this.name
  location                                  = azurerm_resource_group.this.location
  vnet_name                                 = local.names.vnet
  vnet_address_space                        = var.vnet_address_space
  aks_subnet_name                           = local.names.aks_subnet
  aks_subnet_address_prefixes               = var.aks_subnet_address_prefixes
  private_endpoints_subnet_name             = local.names.private_endpoints_subnet
  private_endpoints_subnet_address_prefixes = var.private_endpoints_subnet_address_prefixes
  aks_nsg_name                              = local.names.aks_nsg
  private_endpoints_nsg_name                = local.names.private_endpoints_nsg
  tags                                      = local.common_tags
}
