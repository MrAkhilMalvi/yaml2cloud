variable "name" {
  type = string
}
variable "members" {
  type    = map(string)
  default = {}
}
