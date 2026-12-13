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
  default = "Standard_B2s_v2"
}
variable "nodes" {
  type    = number
  default = 2
}
