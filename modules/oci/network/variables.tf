variable "name" {
  type = string
}
variable "compartment_id" {
  type = string
}
variable "ports" {
  type    = list(number)
  default = []
}
