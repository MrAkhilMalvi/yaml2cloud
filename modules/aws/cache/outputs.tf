output "sg_id" {
  value = aws_security_group.this.id
}
output "endpoint" {
  value = aws_elasticache_replication_group.this.primary_endpoint_address
}
