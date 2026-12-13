# Cosmos DB data access uses its own role system.
resource "azurerm_cosmosdb_sql_role_assignment" "this" {
  for_each            = var.principals
  resource_group_name = var.resource_group
  account_name        = var.account_name
  role_definition_id  = "${var.account_id}/sqlRoleDefinitions/00000000-0000-0000-0000-000000000002"
  principal_id        = each.value
  scope               = var.account_id
}
