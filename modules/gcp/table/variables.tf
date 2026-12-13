variable "name" {
  type = string
}
variable "region" {
  type = string
}
variable "project_id" {
  type = string
}
variable "members" {
  type    = map(string)
  default = {}
}
