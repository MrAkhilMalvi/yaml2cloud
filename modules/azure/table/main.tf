resource "random_id" "this" {
  byte_length = 3
}

resource "azurerm_cosmosdb_account" "this" {
  name                = "${var.name}-${random_id.this.hex}"
  resource_group_name = var.resource_group
  location            = var.location
  offer_type          = "Standard"
  capabilities {
    name = "EnableServerless"
  }
  consistency_policy {
    consistency_level = "Session"
  }
  geo_location {
    location          = var.location
    failover_priority = 0
  }
}
