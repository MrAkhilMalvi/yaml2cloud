variable "name" {
  type = string
}
variable "size" {
  type = string
}
variable "public_ports" {
  type    = list(number)
  default = []
}
variable "vpc_id" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "statements" {
  type    = any
  default = []
}
