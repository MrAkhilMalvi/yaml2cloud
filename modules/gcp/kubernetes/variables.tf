variable "name" {
  type = string
}
variable "zone" {
  type = string
}
variable "network" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "size" {
  type    = string
  default = "e2-medium"
}
variable "nodes" {
  type    = number
  default = 2
}
