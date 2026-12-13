resource "aws_security_group" "this" {
  name   = "${var.name}-lb"
  vpc_id = var.vpc_id
}
resource "aws_vpc_security_group_ingress_rule" "public" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = var.port
  to_port           = var.port
}
resource "aws_vpc_security_group_egress_rule" "to_vm" {
  for_each                     = var.targets
  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value.sg_id
  ip_protocol                  = "tcp"
  from_port                    = var.target_port
  to_port                      = var.target_port
}
resource "aws_vpc_security_group_ingress_rule" "from_lb" {
  for_each                     = var.targets
  security_group_id            = each.value.sg_id
  referenced_security_group_id = aws_security_group.this.id
  ip_protocol                  = "tcp"
  from_port                    = var.target_port
  to_port                      = var.target_port
}
resource "aws_lb" "this" {
  name            = var.name
  subnets         = var.subnet_ids
  security_groups = [aws_security_group.this.id]
}
resource "aws_lb_target_group" "this" {
  name     = var.name
  port     = var.target_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}
resource "aws_lb_target_group_attachment" "this" {
  for_each         = var.targets
  target_group_arn = aws_lb_target_group.this.arn
  target_id        = each.value.id
}
resource "aws_lb_listener" "this" {
  load_balancer_arn = aws_lb.this.arn
  port              = var.port
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}
