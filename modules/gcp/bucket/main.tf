resource "random_id" "this" {
  byte_length = 4
}
resource "google_storage_bucket" "this" {
  name                        = "${var.name}-${random_id.this.hex}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
}
resource "google_storage_bucket_iam_member" "this" {
  for_each = var.members
  bucket   = google_storage_bucket.this.name
  role     = "roles/storage.objectAdmin"
  member   = "serviceAccount:${each.value}"
}
