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
  c          = local.root.azure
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

resource "azurerm_resource_group" "this" {
  name     = "${local.project}-rg"
  location = local.c.region
}
module "network" {
  source         = "../../modules/azure/network"
  name           = local.project
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
}
module "bucket" {
  source         = "../../modules/azure/bucket"
  for_each       = local.buckets
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
}
module "queue" {
  source         = "../../modules/azure/queue"
  for_each       = local.queues
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
}
module "vm" {
  source         = "../../modules/azure/vm"
  for_each       = local.vms
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
  size           = each.value.size
  public_ports   = try(each.value.public_ports, [])
  subnet_id      = module.network.subnet_id
  ssh_public_key = local.c.ssh_public_key
  grants = merge(
    { for n in try(each.value.buckets, []) : "bucket-${n}" => module.bucket[n].grant },
    { for n in try(each.value.queues, []) : "queue-${n}" => module.queue[n].grant },
    { for n in try(each.value.secrets, []) : "secret-${n}" => module.secret[n].grant },
    { for n in try(each.value.registries, []) : "registry-${n}" => module.registry[n].grant },
  )
}
data "azurerm_client_config" "current" {}
module "secret" {
  source         = "../../modules/azure/secret"
  for_each       = local.secrets
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
  tenant_id      = data.azurerm_client_config.current.tenant_id
}
module "registry" {
  source         = "../../modules/azure/registry"
  for_each       = local.registries
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
}
module "table" {
  source         = "../../modules/azure/table"
  for_each       = local.tables
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
}
module "cache" {
  source         = "../../modules/azure/cache"
  for_each       = local.caches
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
}
module "container" {
  source         = "../../modules/azure/container"
  for_each       = local.containers
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
  image          = each.value.image
  port           = try(each.value.port, 80)
  public         = try(each.value.public, false)
  grants = merge(
    { for n in try(each.value.buckets, []) : "bucket-${n}" => module.bucket[n].grant },
    { for n in try(each.value.queues, []) : "queue-${n}" => module.queue[n].grant },
    { for n in try(each.value.secrets, []) : "secret-${n}" => module.secret[n].grant },
    { for n in try(each.value.registries, []) : "registry-${n}" => module.registry[n].grant },
  )
}
module "kubernetes" {
  source         = "../../modules/azure/kubernetes"
  for_each       = local.clusters
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
  size           = try(each.value.size, "Standard_B2s_v2")
  nodes          = try(each.value.nodes, 2)
}
module "table_access" {
  source         = "../../modules/azure/table_access"
  for_each       = local.tables
  resource_group = azurerm_resource_group.this.name
  account_id     = module.table[each.key].id
  account_name   = module.table[each.key].name
  principals = merge(
    { for k, v in local.vms : "vm-${k}" => module.vm[k].principal_id if contains(v.tables, each.key) },
    { for k, v in local.containers : "run-${k}" => module.container[k].principal_id if contains(v.tables, each.key) },
  )
}
module "database" {
  source         = "../../modules/azure/database"
  for_each       = local.databases
  name           = "${local.project}-${each.key}"
  resource_group = azurerm_resource_group.this.name
  location       = azurerm_resource_group.this.location
  size           = try(each.value.size, "B_Standard_B1ms")
  client_ips     = { for k, v in local.vms : k => module.vm[k].public_ip if contains(try(v.databases, []), each.key) }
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
          databases  = ["size"]
          secrets    = []
          registries = []
          tables     = []
          caches     = []
          containers = ["image", "port", "public", "buckets", "queues", "secrets", "registries", "connect"]
          kubernetes = ["size", "nodes"]
          } : [
          for n, item in try(local.c[section], {}) : [for k in keys(item) : contains(allowed, k)]
        ]
      ]))
      error_message = "Unknown setting in the azure section of infra.yaml."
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
      error_message = "A connect entry in the azure section is unsupported or names a missing resource. Use kind.name: true."
    }
  }
}
