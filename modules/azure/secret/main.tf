resource "random_id" "this" {
  byte_length = 3
}

resource "azurerm_key_vault" "this" {
  name                       = "${substr(var.name, 0, 17)}-${random_id.this.hex}"
  resource_group_name        = var.resource_group
  location                   = var.location
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
}
