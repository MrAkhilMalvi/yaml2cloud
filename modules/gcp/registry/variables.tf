variable "name" {
  type = string
}
variable "members" {
  type    = map(string)
  default = {}
}
variable "region" {
  type = string
}
