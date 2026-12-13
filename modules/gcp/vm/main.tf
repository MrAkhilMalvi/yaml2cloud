resource "google_compute_firewall" "this" {
  count                   = length(var.public_ports) > 0 ? 1 : 0
  name                    = var.name
  network                 = var.network
  source_ranges           = ["0.0.0.0/0"]
  target_service_accounts = [var.email]
  allow {
    protocol = "tcp"
    ports    = [for p in var.public_ports : tostring(p)]
  }
}
resource "google_compute_instance" "this" {
  name         = var.name
  machine_type = var.size
  zone         = var.zone
  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }
  network_interface {
    subnetwork = var.subnet_id
    access_config {}
  }
  service_account {
    email  = var.email
    scopes = ["cloud-platform"]
  }
}
