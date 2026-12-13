resource "random_id" "this" {
  byte_length = 3
}
resource "random_password" "this" {
  length  = 24
  special = false
}
resource "google_sql_database_instance" "this" {
  name                = "${var.name}-${random_id.this.hex}"
  region              = var.region
  database_version    = "POSTGRES_16"
  deletion_protection = var.protect
  settings {
    tier    = var.size
    edition = "ENTERPRISE"
    ip_configuration {
      ssl_mode = "ENCRYPTED_ONLY"
      dynamic "authorized_networks" {
        for_each = var.client_ips
        content {
          name  = authorized_networks.key
          value = authorized_networks.value
        }
      }
    }
  }
}
resource "google_sql_user" "this" {
  name     = "appadmin"
  instance = google_sql_database_instance.this.name
  password = random_password.this.result
}
