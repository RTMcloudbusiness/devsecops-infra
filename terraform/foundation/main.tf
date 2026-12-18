locals {
  tags = {
    project = var.project
    env     = "shared"
    layer   = "foundation"
    owner   = var.owner
    ttl     = "permanent"
    managed = "terraform"
  }

  budget_alerts = {
    actual-50    = { threshold = 50, type = "Actual" }
    actual-80    = { threshold = 80, type = "Actual" }
    actual-100   = { threshold = 100, type = "Actual" }
    forecast-100 = { threshold = 100, type = "Forecasted" }
  }
}

data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "foundation" {
  name     = "rg-${var.project}-foundation"
  location = var.location
  tags     = local.tags
}

resource "azurerm_monitor_action_group" "budget" {
  name                = "ag-${var.project}-budget"
  resource_group_name = azurerm_resource_group.foundation.name
  short_name          = "budget"
  tags                = local.tags

  email_receiver {
    name                    = "owner"
    email_address           = var.budget_email
    use_common_alert_schema = true
  }
}

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "budget-${var.project}-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = var.monthly_budget
  time_grain      = "Monthly"

  time_period {
    start_date = formatdate("YYYY-MM-01'T'00:00:00'Z'", timestamp())
  }

  dynamic "notification" {
    for_each = local.budget_alerts
    content {
      enabled        = true
      threshold      = notification.value.threshold
      threshold_type = notification.value.type
      operator       = "GreaterThan"
      contact_emails = [var.budget_email]
      contact_groups = [azurerm_monitor_action_group.budget.id]
    }
  }

  lifecycle {
    ignore_changes = [time_period] # timestamp() by inak vyrábal diff pri každom plane
  }
}
