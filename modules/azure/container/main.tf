resource "azurerm_container_app_environment" "this" {
  name                = "${var.name}-env"
  resource_group_name = var.resource_group
  location            = var.location
}
resource "azurerm_container_app" "this" {
  name                         = var.name
  resource_group_name          = var.resource_group
  container_app_environment_id = azurerm_container_app_environment.this.id
  revision_mode                = "Single"
  identity {
    type = "SystemAssigned"
  }
  template {
    container {
      name   = "app"
      image  = var.image
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }
  ingress {
    external_enabled = var.public
    target_port      = var.port
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}
resource "azurerm_role_assignment" "this" {
  for_each             = var.grants
  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = azurerm_container_app.this.identity[0].principal_id
}
