data "azurerm_policy_definition" "require_tag_rg" {
  display_name = "Require a tag on resource groups"
}

resource "azurerm_subscription_policy_assignment" "require_rg_tag" {
  for_each             = toset(["project", "env", "owner", "ttl"])
  name                 = "req-rg-tag-${each.key}"
  display_name         = "Require tag ${each.key} on resource groups"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition.require_tag_rg.id
  parameters           = jsonencode({ tagName = { value = each.key } })
}
