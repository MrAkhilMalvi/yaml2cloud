variable "name" {
  type = string
}
variable "compartment_id" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "ssh_public_key" {
  type = string
}
variable "shape" {
  type    = string
  default = "VM.Standard.E4.Flex"
}
variable "ocpus" {
  type    = number
  default = 1
}
variable "memory_gb" {
  type    = number
  default = 8
}
