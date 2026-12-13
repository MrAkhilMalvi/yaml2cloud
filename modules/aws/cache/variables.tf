variable "name" {
  type = string
}
variable "size" {
  type    = string
  default = "cache.t4g.micro"
}
variable "vpc_id" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
