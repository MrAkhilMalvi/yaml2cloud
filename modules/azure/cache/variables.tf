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
  default = "Balanced_B0"
}
