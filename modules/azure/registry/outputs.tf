output "grant" {
  value = { scope = azurerm_container_registry.this.id, role = "AcrPull" }
}
