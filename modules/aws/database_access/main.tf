# Separate module: keeps VM -> database permission and network rule free of dependency cycles.
resource "aws_vpc_security_group_ingress_rule" "client" {
  for_each                     = var.client_sg_ids
  security_group_id            = var.db_sg_id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = var.port
  to_port                      = var.port
}
