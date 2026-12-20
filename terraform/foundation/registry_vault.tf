locals {
  suffix = substr(sha256(data.azurerm_subscription.current.subscription_id), 0, 8)
}

resource "azurerm_container_registry" "main" {
  name                          = "acr${var.project}${local.suffix}"
  resource_group_name           = azurerm_resource_group.foundation.name
  location                      = azurerm_resource_group.foundation.location
  sku                           = "Basic"
  admin_enabled                 = false
  public_network_access_enabled = true
  tags                          = local.tags
}

resource "azurerm_key_vault" "main" {
  name                          = "kv-${var.project}-${local.suffix}"
  resource_group_name           = azurerm_resource_group.foundation.name
  location                      = azurerm_resource_group.foundation.location
  tenant_id                     = data.azurerm_subscription.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 7
  public_network_access_enabled = true
  tags                          = local.tags
}
