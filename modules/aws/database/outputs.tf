output "endpoint" {
  value = aws_db_instance.this.endpoint
}
output "statements" {
  value = [{ Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = [aws_db_instance.this.master_user_secret[0].secret_arn] }]
}
output "sg_id" {
  value = aws_security_group.this.id
}
