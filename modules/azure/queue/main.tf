resource "random_id" "this" {
  byte_length = 3
}
resource "azurerm_servicebus_namespace" "this" {
  name                = "${var.name}-${random_id.this.hex}"
  location            = var.location
  resource_group_name = var.resource_group
  sku                 = "Basic"
}
resource "azurerm_servicebus_queue" "this" {
  name         = "main"
  namespace_id = azurerm_servicebus_namespace.this.id
}
