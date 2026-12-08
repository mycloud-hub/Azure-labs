
resource "azurerm_monitor_autoscale_setting" "vmss-autoscale-setting" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vmss-autoscale"
  target_resource_id = azurerm_orchestrated_virtual_machine_scale_set.vmss-project.id
  profile {
    name = "cpu-autoscale"
    capacity {
      default = 3
      minimum = 1
      maximum = 5
    }

    # Scale OUT: CPU above 80% (5 min average) -> add 1 VM
    rule {
      metric_trigger {
        metric_name = "Percentage CPU"
        metric_resource_id = azurerm_orchestrated_virtual_machine_scale_set.vmss-project.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 80
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = 1
        cooldown  = "PT5M"
      }
    }

    # Scale IN: CPU below 10% (5 min average) -> remove 1 VM
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_orchestrated_virtual_machine_scale_set.vmss-project.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 10
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = 1
        cooldown  = "PT5M"
      }

    }
  }

}