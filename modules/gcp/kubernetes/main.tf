resource "google_container_cluster" "this" {
  name                = var.name
  location            = var.zone
  network             = var.network
  subnetwork          = var.subnet_id
  initial_node_count  = var.nodes
  deletion_protection = false
  node_config {
    machine_type = var.size
  }
}
