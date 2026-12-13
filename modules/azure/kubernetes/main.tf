resource "azurerm_kubernetes_cluster" "this" {
  name                = var.name
  resource_group_name = var.resource_group
  location            = var.location
  dns_prefix          = var.name
  node_provisioning_profile {
    mode = "Manual"
  }
  default_node_pool {
    name       = "main"
    vm_size    = var.size
    node_count = var.nodes
  }
  identity {
    type = "SystemAssigned"
  }
}
