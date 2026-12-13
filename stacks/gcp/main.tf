locals {
  # Attachments can be lists (buckets: [a]) or switches (connect: { buckets.a: true }).
  kinds = ["buckets", "databases", "queues", "registries", "secrets", "tables"]
  vms = { for n, v in try(local.c.vms, {}) : n => merge(v, {
    for kind in local.kinds : kind => distinct(concat(try(v[kind], []), [
      for k, on in try(v.connect, {}) : trimprefix(k, "${kind}.") if startswith(k, "${kind}.") && on
    ]))
  }) }
  containers = { for n, v in try(local.c.containers, {}) : n => merge(v, {
    for kind in local.kinds : kind => distinct(concat(try(v[kind], []), [
      for k, on in try(v.connect, {}) : trimprefix(k, "${kind}.") if startswith(k, "${kind}.") && on
    ]))
  }) }
  root       = yamldecode(file("${path.module}/../../infra.yaml"))
  c          = local.root.gcp
  project    = local.root.project
  buckets    = try(local.c.buckets, {})
  queues     = try(local.c.queues, {})
  databases  = try(local.c.databases, {})
  secrets    = try(local.c.secrets, {})
  registries = try(local.c.registries, {})
  tables     = try(local.c.tables, {})
  caches     = try(local.c.caches, {})
  clusters   = try(local.c.kubernetes, {})
}

module "network" {
  source = "../../modules/gcp/network"
  name   = local.project
  region = local.c.region
}
resource "google_service_account" "vm" {
  for_each   = local.vms
  account_id = "${local.project}-${each.key}-vm"
}
module "vm" {
  source       = "../../modules/gcp/vm"
  for_each     = local.vms
  name         = "${local.project}-${each.key}"
  size         = each.value.size
  zone         = "${local.c.region}-a"
  public_ports = try(each.value.public_ports, [])
  network      = module.network.name
  subnet_id    = module.network.subnet_id
  email        = google_service_account.vm[each.key].email
}
module "bucket" {
  source   = "../../modules/gcp/bucket"
  for_each = local.buckets
  name     = "${local.project}-${each.key}"
  region   = local.c.region
  members = merge(
    { for k, v in local.vms : "vm-${k}" => google_service_account.vm[k].email if contains(try(v.buckets, []), each.key) },
    { for k, v in local.containers : "run-${k}" => google_service_account.run[k].email if contains(try(v.buckets, []), each.key) },
  )
}
module "queue" {
  source   = "../../modules/gcp/queue"
  for_each = local.queues
  name     = "${local.project}-${each.key}"
  members = merge(
    { for k, v in local.vms : "vm-${k}" => google_service_account.vm[k].email if contains(try(v.queues, []), each.key) },
    { for k, v in local.containers : "run-${k}" => google_service_account.run[k].email if contains(try(v.queues, []), each.key) },
  )
}
resource "google_service_account" "run" {
  for_each   = local.containers
  account_id = "${local.project}-${each.key}-run"
}
module "secret" {
  source   = "../../modules/gcp/secret"
  for_each = local.secrets
  name     = "${local.project}-${each.key}"
  members = merge(
    { for k, v in local.vms : "vm-${k}" => google_service_account.vm[k].email if contains(try(v.secrets, []), each.key) },
    { for k, v in local.containers : "run-${k}" => google_service_account.run[k].email if contains(try(v.secrets, []), each.key) },
  )
}
module "registry" {
  source   = "../../modules/gcp/registry"
  for_each = local.registries
  name     = "${local.project}-${each.key}"
  region   = local.c.region
  members = merge(
    { for k, v in local.vms : "vm-${k}" => google_service_account.vm[k].email if contains(try(v.registries, []), each.key) },
    { for k, v in local.containers : "run-${k}" => google_service_account.run[k].email if contains(try(v.registries, []), each.key) },
  )
}
module "table" {
  source     = "../../modules/gcp/table"
  for_each   = local.tables
  name       = "${local.project}-${each.key}"
  region     = local.c.region
  project_id = local.c.project_id
  members = merge(
    { for k, v in local.vms : "vm-${k}" => google_service_account.vm[k].email if contains(v.tables, each.key) },
    { for k, v in local.containers : "run-${k}" => google_service_account.run[k].email if contains(v.tables, each.key) },
  )
}
module "cache" {
  source     = "../../modules/gcp/cache"
  for_each   = local.caches
  name       = "${local.project}-${each.key}"
  region     = local.c.region
  size_gb    = try(each.value.size_gb, 1)
  network_id = module.network.id
}
module "container" {
  source   = "../../modules/gcp/container"
  for_each = local.containers
  name     = "${local.project}-${each.key}"
  region   = local.c.region
  image    = each.value.image
  port     = try(each.value.port, 8080)
  public   = try(each.value.public, false)
  email    = google_service_account.run[each.key].email
}
module "kubernetes" {
  source    = "../../modules/gcp/kubernetes"
  for_each  = local.clusters
  name      = "${local.project}-${each.key}"
  zone      = "${local.c.region}-a"
  network   = module.network.name
  subnet_id = module.network.subnet_id
  size      = try(each.value.size, "e2-medium")
  nodes     = try(each.value.nodes, 2)
}
module "database" {
  source     = "../../modules/gcp/database"
  for_each   = local.databases
  name       = "${local.project}-${each.key}"
  region     = local.c.region
  size       = try(each.value.size, "db-f1-micro")
  protect    = try(each.value.protect, false)
  client_ips = { for k, v in local.vms : k => module.vm[k].public_ip if contains(try(v.databases, []), each.key) }
}

# Fail on a spelling mistake in infra.yaml instead of silently ignoring it.
resource "terraform_data" "check_yaml" {
  lifecycle {
    precondition {
      condition = alltrue(flatten([
        for section, allowed in {
          vms        = ["size", "public_ports", "buckets", "queues", "databases", "secrets", "registries", "connect"]
          buckets    = []
          queues     = []
          databases  = ["size", "protect"]
          secrets    = []
          registries = []
          tables     = []
          caches     = ["size_gb"]
          containers = ["image", "port", "public", "buckets", "queues", "secrets", "registries", "connect"]
          kubernetes = ["size", "nodes"]
          } : [
          for n, item in try(local.c[section], {}) : [for k in keys(item) : contains(allowed, k)]
        ]
      ]))
      error_message = "Unknown setting in the gcp section of infra.yaml."
    }
  }
}

output "vm_public_ips" {
  value = { for k, m in module.vm : k => m.public_ip }
}
output "database_hosts" {
  value = { for k, m in module.database : k => m.host }
}

# A switch that is true but not supported, or names a missing resource, stops the plan.
resource "terraform_data" "check_connect" {
  lifecycle {
    precondition {
      condition = alltrue(flatten([
        for section, kinds in {
          vms        = ["buckets", "queues", "secrets", "registries", "databases", "tables"]
          containers = ["buckets", "queues", "secrets", "registries", "tables"]
          } : [
          for n, item in try(local.c[section], {}) : [
            for k, on in try(item.connect, {}) :
            contains(kinds, split(".", k)[0]) && can(local.c[split(".", k)[0]][split(".", k)[1]])
          ]
        ]
      ]))
      error_message = "A connect entry in the gcp section is unsupported or names a missing resource. Use kind.name: true."
    }
  }
}
