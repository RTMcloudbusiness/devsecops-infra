output "vm_name" {
  value = azurerm_linux_virtual_machine.buildhost.name
}

output "vm_identity_principal_id" {
  value = azurerm_linux_virtual_machine.buildhost.identity[0].principal_id
}

output "resource_group_name" {
  value = azurerm_resource_group.buildhost.name
}
