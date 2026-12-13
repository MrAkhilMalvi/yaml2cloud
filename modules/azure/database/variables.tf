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
  type    = string
  default = "B_Standard_B1ms"
}
variable "client_ips" {
  type    = map(string)
  default = {}
}
