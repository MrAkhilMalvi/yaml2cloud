resource "google_redis_instance" "this" {
  name               = var.name
  region             = var.region
  memory_size_gb     = var.size_gb
  authorized_network = var.network_id
  auth_enabled       = true
}
