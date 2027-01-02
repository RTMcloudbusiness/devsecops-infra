terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }

  backend "azurerm" {
    use_azuread_auth = true
    # zvyšok sa dodáva cez -backend-config v CI
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "extended" # providery sme zaregistrovali vedome
  # tenant, subscription, klient a OIDC prichádzajú z ARM_* premenných
}
