resource "random_id" "this" {
  byte_length = 3
}

resource "azurerm_container_registry" "this" {
  name                = "${substr(replace(var.name, "-", ""), 0, 40)}${random_id.this.hex}"
  resource_group_name = var.resource_group
  location            = var.location
  sku                 = "Basic"
}
