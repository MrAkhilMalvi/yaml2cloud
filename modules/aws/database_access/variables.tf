variable "db_sg_id" {
  type = string
}
variable "port" {
  type = number
}
variable "client_sg_ids" {
  type = map(string)
}
