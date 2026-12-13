variable "name" {
  type = string
}
variable "region" {
  type = string
}
variable "size" {
  type    = string
  default = "db-f1-micro"
}
variable "protect" {
  type    = bool
  default = false
}
variable "client_ips" {
  type    = map(string)
  default = {}
}
