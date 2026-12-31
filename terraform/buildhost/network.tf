locals {
  tags = {
    project = var.project
    env     = var.env
    layer   = "buildhost"
    owner   = var.owner
    ttl     = var.ttl
    managed = "terraform"
  }
}

resource "azurerm_resource_group" "buildhost" {
  name     = "rg-${var.project}-buildhost"
  location = var.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "buildhost" {
  name                = "vnet-${var.project}-buildhost"
  location            = azurerm_resource_group.buildhost.location
  resource_group_name = azurerm_resource_group.buildhost.name
  address_space       = ["10.20.0.0/24"]
  tags                = local.tags
}

resource "azurerm_subnet" "vm" {
  name                            = "snet-vm"
  resource_group_name             = azurerm_resource_group.buildhost.name
  virtual_network_name            = azurerm_virtual_network.buildhost.name
  address_prefixes                = ["10.20.0.0/26"]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.buildhost.name
  virtual_network_name = azurerm_virtual_network.buildhost.name
  address_prefixes     = ["10.20.0.64/26"]
}

resource "azurerm_network_security_group" "vm" {
  name                = "nsg-${var.project}-buildhost-vm"
  location            = azurerm_resource_group.buildhost.location
  resource_group_name = azurerm_resource_group.buildhost.name
  tags                = local.tags

  security_rule {
    name                       = "AllowBastionSsh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.20.0.64/26"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowBastionJenkins"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = "10.20.0.64/26"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowBastionSonarQube"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "9000"
    source_address_prefix      = "10.20.0.64/26"
    destination_address_prefix = "*"
  }

  # Prebíja predvolené pravidlo AllowVnetInBound
  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "vm" {
  subnet_id                 = azurerm_subnet.vm.id
  network_security_group_id = azurerm_network_security_group.vm.id
}

# Výstupná cesta na internet (apt, GitHub, registre) bez verejnej IP na VM
resource "azurerm_public_ip" "nat" {
  name                = "pip-${var.project}-buildhost-nat"
  location            = azurerm_resource_group.buildhost.location
  resource_group_name = azurerm_resource_group.buildhost.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_nat_gateway" "buildhost" {
  name                    = "nat-${var.project}-buildhost"
  location                = azurerm_resource_group.buildhost.location
  resource_group_name     = azurerm_resource_group.buildhost.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
  tags                    = local.tags
}

resource "azurerm_nat_gateway_public_ip_association" "buildhost" {
  nat_gateway_id       = azurerm_nat_gateway.buildhost.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

resource "azurerm_subnet_nat_gateway_association" "vm" {
  subnet_id      = azurerm_subnet.vm.id
  nat_gateway_id = azurerm_nat_gateway.buildhost.id
}
