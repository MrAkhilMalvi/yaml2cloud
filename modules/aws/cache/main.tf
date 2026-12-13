resource "aws_elasticache_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.subnet_ids
}
resource "aws_security_group" "this" {
  name   = "${var.name}-cache"
  vpc_id = var.vpc_id
}
resource "aws_elasticache_replication_group" "this" {
  replication_group_id       = var.name
  description                = var.name
  engine                     = "valkey"
  node_type                  = var.size
  num_cache_clusters         = 1
  subnet_group_name          = aws_elasticache_subnet_group.this.name
  security_group_ids         = [aws_security_group.this.id]
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
}
