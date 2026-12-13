output "host" {
  value = google_sql_database_instance.this.public_ip_address
}
output "password" {
  value     = random_password.this.result
  sensitive = true
}
