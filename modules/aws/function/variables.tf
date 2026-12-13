variable "name" {
  type = string
}
variable "source_dir" {
  type = string
}
variable "handler" {
  type    = string
  default = "index.handler"
}
variable "runtime" {
  type    = string
  default = "python3.13"
}
variable "environment" {
  type    = map(string)
  default = {}
}
variable "statements" {
  type    = any
  default = []
}
