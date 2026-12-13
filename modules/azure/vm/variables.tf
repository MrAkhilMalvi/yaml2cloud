variable "name" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "location" {
  type = string
}
variable "size" {
  type = string
}
variable "public_ports" {
  type    = list(number)
  default = []
}
variable "subnet_id" {
  type = string
}
variable "ssh_public_key" {
  type = string
}
variable "grants" {
  type    = map(object({ scope = string, role = string }))
  default = {}
}
