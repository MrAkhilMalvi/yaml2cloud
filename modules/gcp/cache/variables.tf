variable "name" {
  type = string
}
variable "region" {
  type = string
}
variable "size_gb" {
  type    = number
  default = 1
}
variable "network_id" {
  type = string
}
