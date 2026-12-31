data "azurerm_shared_image_version" "ubuntu" {
  name                = var.image_version
  image_name          = "ubuntu-24-04-hardened"
  gallery_name        = "gal_${var.project}"
  resource_group_name = "rg-${var.project}-foundation"
}

resource "azurerm_network_interface" "buildhost" {
  name                           = "nic-${var.project}-buildhost"
  location                       = azurerm_resource_group.buildhost.location
  resource_group_name            = azurerm_resource_group.buildhost.name
  accelerated_networking_enabled = true
  tags                           = local.tags

  ip_configuration {
    name                          = "ipconf"
    subnet_id                     = azurerm_subnet.vm.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "buildhost" {
  name                            = "vm-${var.project}-buildhost"
  location                        = azurerm_resource_group.buildhost.location
  resource_group_name             = azurerm_resource_group.buildhost.name
  size                            = var.vm_size
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.buildhost.id]
  source_image_id                 = data.azurerm_shared_image_version.ubuntu.id
  secure_boot_enabled             = var.trusted_launch
  vtpm_enabled                    = var.trusted_launch
  encryption_at_host_enabled      = var.encryption_at_host
  tags                            = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.admin_ssh_public_key
  }

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  boot_diagnostics {}
}

resource "azurerm_managed_disk" "data" {
  name                 = "disk-${var.project}-buildhost-data"
  location             = azurerm_resource_group.buildhost.location
  resource_group_name  = azurerm_resource_group.buildhost.name
  storage_account_type = "StandardSSD_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.data_disk_size_gb
  tags                 = local.tags
}

resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  managed_disk_id    = azurerm_managed_disk.data.id
  virtual_machine_id = azurerm_linux_virtual_machine.buildhost.id
  lun                = 0
  caching            = "ReadWrite"
}

data "azurerm_key_vault" "main" {
  name                = var.key_vault_name
  resource_group_name = var.foundation_rg
}

resource "azurerm_role_assignment" "vm_kv_secrets_user" {
  scope                            = data.azurerm_key_vault.main.id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = azurerm_linux_virtual_machine.buildhost.identity[0].principal_id
  skip_service_principal_aad_check = true
}
