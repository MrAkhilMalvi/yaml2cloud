output "host" {
  value = azurerm_postgresql_flexible_server.this.fqdn
}
output "password" {
  value     = random_password.this.result
  sensitive = true
}
