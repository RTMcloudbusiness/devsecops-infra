resource "azurerm_shared_image_gallery" "main" {
  name                = "gal_${var.project}"
  resource_group_name = azurerm_resource_group.foundation.name
  location            = azurerm_resource_group.foundation.location
  description         = "Hardened base images"
  tags                = local.tags
}

resource "azurerm_shared_image" "ubuntu" {
  name                     = "ubuntu-24-04-hardened"
  gallery_name             = azurerm_shared_image_gallery.main.name
  resource_group_name      = azurerm_resource_group.foundation.name
  location                 = azurerm_resource_group.foundation.location
  os_type                  = "Linux"
  hyper_v_generation       = "V2"
  trusted_launch_supported = true

  identifier {
    publisher = var.project
    offer     = "ubuntu-hardened"
    sku       = "24_04-lts"
  }

  tags = local.tags
}

# Pracovná RG pre dočasné build VM (Packer ju nemaže, maže len svoje zdroje)
resource "azurerm_resource_group" "imagebuild" {
  name     = "rg-${var.project}-imagebuild"
  location = var.location
  tags     = merge(local.tags, { layer = "image-build" })
}
