resource "random_id" "this" {
  byte_length = 3
}
resource "random_password" "this" {
  length  = 24
  special = false
}
resource "azurerm_postgresql_flexible_server" "this" {
  name                   = "${var.name}-${random_id.this.hex}"
  resource_group_name    = var.resource_group
  location               = var.location
  version                = "16"
  sku_name               = var.size
  storage_mb             = 32768
  administrator_login    = "appadmin"
  administrator_password = random_password.this.result
  lifecycle {
    ignore_changes = [zone]
  }
}
resource "azurerm_postgresql_flexible_server_firewall_rule" "client" {
  for_each         = var.client_ips
  name             = each.key
  server_id        = azurerm_postgresql_flexible_server.this.id
  start_ip_address = each.value
  end_ip_address   = each.value
}
