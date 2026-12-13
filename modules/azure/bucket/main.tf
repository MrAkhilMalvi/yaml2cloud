resource "random_id" "this" {
  byte_length = 3
}
resource "azurerm_storage_account" "this" {
  name                            = "${substr(lower(replace(var.name, "/[^a-zA-Z0-9]/", "")), 0, 18)}${random_id.this.hex}"
  resource_group_name             = var.resource_group
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = false
}
