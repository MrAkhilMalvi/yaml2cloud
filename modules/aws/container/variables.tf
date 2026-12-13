variable "name" {
  type = string
}
variable "image" {
  type = string
}
variable "port" {
  type    = number
  default = 80
}
variable "public" {
  type    = bool
  default = false
}
variable "cpu" {
  type    = number
  default = 256
}
variable "memory" {
  type    = number
  default = 512
}
variable "desired" {
  type    = number
  default = 1
}
variable "environment" {
  type    = map(string)
  default = {}
}
variable "statements" {
  type    = any
  default = []
}
variable "vpc_id" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
