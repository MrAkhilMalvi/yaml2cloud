variable "name" {
  type = string
}
variable "port" {
  type    = number
  default = 80
}
variable "target_port" {
  type    = number
  default = 80
}
variable "vpc_id" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
variable "targets" {
  type = map(object({ id = string, sg_id = string }))
}
