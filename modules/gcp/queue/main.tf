resource "google_pubsub_topic" "this" {
  name = var.name
}
resource "google_pubsub_subscription" "this" {
  name  = "${var.name}-sub"
  topic = google_pubsub_topic.this.id
}
resource "google_pubsub_topic_iam_member" "publish" {
  for_each = var.members
  topic    = google_pubsub_topic.this.name
  role     = "roles/pubsub.publisher"
  member   = "serviceAccount:${each.value}"
}
resource "google_pubsub_subscription_iam_member" "consume" {
  for_each     = var.members
  subscription = google_pubsub_subscription.this.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${each.value}"
}
