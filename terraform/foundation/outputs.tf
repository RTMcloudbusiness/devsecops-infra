output "resource_group_name" {
  value = azurerm_resource_group.foundation.name
}

output "budget_action_group_id" {
  value = azurerm_monitor_action_group.budget.id
}
