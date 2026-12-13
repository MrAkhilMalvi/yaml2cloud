output "statements" {
  value = [{ Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = [aws_secretsmanager_secret.this.arn] }]
}
output "arn" {
  value = aws_secretsmanager_secret.this.arn
}
