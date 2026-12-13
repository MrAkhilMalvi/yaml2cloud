resource "google_firestore_database" "this" {
  name        = var.name
  location_id = var.region
  type        = "FIRESTORE_NATIVE"
}
resource "google_project_iam_member" "access" {
  for_each = var.members
  project  = var.project_id
  role     = "roles/datastore.user"
  member   = "serviceAccount:${each.value}"
  condition {
    title      = "only-${var.name}"
    expression = "resource.name == \"projects/${var.project_id}/databases/${var.name}\""
  }
}
