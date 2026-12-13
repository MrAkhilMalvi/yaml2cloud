output "name" {
  value = aws_s3_bucket.this.bucket
}
output "statements" {
  value = [{ Effect = "Allow", Action = ["s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:DeleteObject"], Resource = [aws_s3_bucket.this.arn, "${aws_s3_bucket.this.arn}/*"] }]
}
