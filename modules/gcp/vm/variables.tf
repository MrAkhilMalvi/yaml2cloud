variable "name" {
  type = string
}
variable "size" {
  type = string
}
variable "zone" {
  type = string
}
variable "public_ports" {
  type    = list(number)
  default = []
}
variable "network" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "email" {
  type = string
}
