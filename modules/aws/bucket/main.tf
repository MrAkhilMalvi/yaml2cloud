resource "aws_s3_bucket" "this" {
  bucket_prefix = "${var.name}-"
}
resource "aws_s3_bucket_versioning" "this" {
  count  = var.versioning ? 1 : 0
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}
