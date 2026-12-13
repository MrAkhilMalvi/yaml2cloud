resource "random_id" "this" {
  byte_length = 3
}

resource "azurerm_managed_redis" "this" {
  name                = "${var.name}-${random_id.this.hex}"
  resource_group_name = var.resource_group
  location            = var.location
  sku_name            = var.size
  default_database {}
}
