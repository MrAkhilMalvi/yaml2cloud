variable "name" {
  type = string
}
variable "region" {
  type = string
}
variable "members" {
  type    = map(string)
  default = {}
}
