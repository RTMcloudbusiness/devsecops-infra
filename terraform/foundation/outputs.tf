output "resource_group_name" {
  value = azurerm_resource_group.foundation.name
}

output "budget_action_group_id" {
  value = azurerm_monitor_action_group.budget.id
}

output "acr_name" {
  value = azurerm_container_registry.main.name
}

output "acr_login_server" {
  value = azurerm_container_registry.main.login_server
}

output "key_vault_name" {
  value = azurerm_key_vault.main.name
}
