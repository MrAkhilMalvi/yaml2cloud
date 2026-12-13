variable "name" {
  type = string
}
variable "queue_arns" {
  type    = map(string)
  default = {}
}
variable "queue_urls" {
  type    = map(string)
  default = {}
}
