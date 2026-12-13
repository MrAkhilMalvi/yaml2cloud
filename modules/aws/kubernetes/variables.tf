variable "name" {
  type = string
}
variable "size" {
  type    = string
  default = "t3.medium"
}
variable "nodes" {
  type    = number
  default = 2
}
variable "subnet_ids" {
  type = list(string)
}
