locals {
  tags = {
    project = var.project
    env     = var.env
    layer   = "platform"
    owner   = var.owner
    ttl     = var.ttl
    managed = "terraform"
  }
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${var.project}-${var.env}"
  location = var.location
  tags     = local.tags
}
