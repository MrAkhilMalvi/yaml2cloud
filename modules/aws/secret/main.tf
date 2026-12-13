resource "aws_secretsmanager_secret" "this" {
  name_prefix = "${var.name}-"
}
