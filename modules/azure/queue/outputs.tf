output "grant" {
  value = { scope = azurerm_servicebus_queue.this.id, role = "Azure Service Bus Data Owner" }
}
