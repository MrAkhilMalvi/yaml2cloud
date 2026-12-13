variable "name" {
  type = string
}
variable "engine" {
  type = string
}
variable "size" {
  type = string
}
variable "storage_gb" {
  type    = number
  default = 20
}
variable "protect" {
  type    = bool
  default = false
}
variable "vpc_id" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
