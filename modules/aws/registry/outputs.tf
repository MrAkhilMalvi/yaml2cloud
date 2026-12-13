output "url" {
  value = aws_ecr_repository.this.repository_url
}
output "statements" {
  value = concat([{ Effect = "Allow", Action = ["ecr:GetAuthorizationToken"], Resource = ["*"] }], [{ Effect = "Allow", Action = ["ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"], Resource = [aws_ecr_repository.this.arn] }])
}
