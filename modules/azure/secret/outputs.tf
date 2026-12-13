output "grant" {
  value = { scope = azurerm_key_vault.this.id, role = "Key Vault Secrets User" }
}
