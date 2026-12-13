variable "name" {
  type = string
}
variable "region" {
  type = string
}
variable "image" {
  type = string
}
variable "port" {
  type    = number
  default = 8080
}
variable "public" {
  type    = bool
  default = false
}
variable "email" {
  type = string
}
