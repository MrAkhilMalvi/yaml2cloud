variable "name" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "location" {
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
variable "grants" {
  type    = map(object({ scope = string, role = string }))
  default = {}
}
