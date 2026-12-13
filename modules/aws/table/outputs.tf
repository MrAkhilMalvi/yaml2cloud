output "name" {
  value = aws_dynamodb_table.this.name
}
output "statements" {
  value = [{ Effect = "Allow", Action = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:UpdateItem", "dynamodb:DeleteItem", "dynamodb:Query"], Resource = [aws_dynamodb_table.this.arn] }]
}
