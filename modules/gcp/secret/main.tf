resource "google_secret_manager_secret" "this" {
  secret_id = var.name
  replication {
    auto {}
  }
}
resource "google_secret_manager_secret_iam_member" "member" {
  for_each  = var.members
  secret_id = google_secret_manager_secret.this.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${each.value}"
}
