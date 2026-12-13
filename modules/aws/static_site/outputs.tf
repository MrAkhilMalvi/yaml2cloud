output "url" {
  value = aws_cloudfront_distribution.this.domain_name
}
output "bucket" {
  value = aws_s3_bucket.this.bucket
}
