resource "azurerm_public_ip" "bastion" {
  count               = var.enable_bastion ? 1 : 0
  name                = "pip-${var.project}-buildhost-bastion"
  location            = azurerm_resource_group.buildhost.location
  resource_group_name = azurerm_resource_group.buildhost.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_bastion_host" "buildhost" {
  count                  = var.enable_bastion ? 1 : 0
  name                   = "bas-${var.project}-buildhost"
  location               = azurerm_resource_group.buildhost.location
  resource_group_name    = azurerm_resource_group.buildhost.name
  sku                    = "Standard"
  scale_units            = 2
  tunneling_enabled      = true
  copy_paste_enabled     = true
  file_copy_enabled      = false
  ip_connect_enabled     = false
  shareable_link_enabled = false
  tags                   = local.tags

  ip_configuration {
    name                 = "ipconf"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion[0].id
  }
}
