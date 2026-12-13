output "grant" {
  value = { scope = azurerm_storage_account.this.id, role = "Storage Blob Data Contributor" }
}
