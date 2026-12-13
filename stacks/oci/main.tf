locals {
  root    = yamldecode(file("${path.module}/../../infra.yaml"))
  c       = local.root.oci
  project = local.root.project
  vms     = try(local.c.vms, {})
  buckets = try(local.c.buckets, {})
}
module "network" {
  source         = "../../modules/oci/network"
  name           = local.project
  compartment_id = local.c.compartment_id
  ports          = distinct(flatten([for k, v in local.vms : try(v.public_ports, [])]))
}
module "vm" {
  source         = "../../modules/oci/vm"
  for_each       = local.vms
  name           = "${local.project}-${each.key}"
  compartment_id = local.c.compartment_id
  subnet_id      = module.network.subnet_id
  ssh_public_key = local.c.ssh_public_key
  shape          = try(each.value.shape, "VM.Standard.E4.Flex")
  ocpus          = try(each.value.ocpus, 1)
  memory_gb      = try(each.value.memory_gb, 8)
}
module "bucket" {
  source         = "../../modules/oci/bucket"
  for_each       = local.buckets
  name           = "${local.project}-${each.key}"
  compartment_id = local.c.compartment_id
}
output "vm_public_ips" {
  value = { for k, m in module.vm : k => m.public_ip }
}
