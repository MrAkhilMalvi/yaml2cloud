locals {
  # Attachments can be lists (buckets: [a]) or switches (connect: { buckets.a: true }).
  kinds = ["buckets", "caches", "databases", "queues", "registries", "secrets", "tables", "topics"]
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
  functions = { for n, v in try(local.c.functions, {}) : n => merge(v, {
    for kind in local.kinds : kind => distinct(concat(try(v[kind], []), [
      for k, on in try(v.connect, {}) : trimprefix(k, "${kind}.") if startswith(k, "${kind}.") && on
    ]))
  }) }
  root           = yamldecode(file("${path.module}/../../infra.yaml"))
  c              = local.root.aws
  project        = local.root.project
  buckets        = try(local.c.buckets, {})
  queues         = try(local.c.queues, {})
  databases      = try(local.c.databases, {})
  tables         = try(local.c.tables, {})
  secrets        = try(local.c.secrets, {})
  registries     = try(local.c.registries, {})
  topics         = try(local.c.topics, {})
  caches         = try(local.c.caches, {})
  clusters       = try(local.c.kubernetes, {})
  sites          = try(local.c.static_sites, {})
  apis           = try(local.c.apis, {})
  load_balancers = try(local.c.load_balancers, {})
}

module "network" {
  source = "../../modules/aws/network"
  name   = local.project
  cidr   = try(local.c.cidr, "10.10.0.0/16")
}
module "bucket" {
  source     = "../../modules/aws/bucket"
  for_each   = local.buckets
  name       = "${local.project}-${each.key}"
  versioning = try(each.value.versioning, false)
}
module "queue" {
  source            = "../../modules/aws/queue"
  for_each          = local.queues
  name              = "${local.project}-${each.key}"
  retention_seconds = try(each.value.retention_seconds, 345600)
}
module "table" {
  source   = "../../modules/aws/table"
  for_each = local.tables
  name     = "${local.project}-${each.key}"
  hash_key = each.value.hash_key
}
module "database" {
  source     = "../../modules/aws/database"
  for_each   = local.databases
  name       = "${local.project}-${each.key}"
  engine     = each.value.engine
  size       = each.value.size
  storage_gb = try(each.value.storage_gb, 20)
  protect    = try(each.value.protect, false)
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids
}
module "database_access" {
  source   = "../../modules/aws/database_access"
  for_each = local.databases
  db_sg_id = module.database[each.key].sg_id
  port     = { postgres = 5432, mysql = 3306 }[each.value.engine]
  client_sg_ids = merge(
    { for k, v in local.vms : "vm-${k}" => module.vm[k].sg_id if contains(try(v.databases, []), each.key) },
    { for k, v in local.containers : "run-${k}" => module.container[k].sg_id if contains(try(v.databases, []), each.key) },
  )
}
module "vm" {
  source       = "../../modules/aws/vm"
  for_each     = local.vms
  name         = "${local.project}-${each.key}"
  size         = each.value.size
  public_ports = try(each.value.public_ports, [])
  vpc_id       = module.network.vpc_id
  subnet_id    = module.network.subnet_ids[0]
  # Attachments: every name listed on the VM becomes a permission.
  statements = concat(
    flatten([for n in try(each.value.buckets, []) : module.bucket[n].statements]),
    flatten([for n in try(each.value.queues, []) : module.queue[n].statements]),
    flatten([for n in try(each.value.tables, []) : module.table[n].statements]),
    flatten([for n in try(each.value.secrets, []) : module.secret[n].statements]),
    flatten([for n in try(each.value.topics, []) : module.topic[n].statements]),
    flatten([for n in try(each.value.registries, []) : module.registry[n].statements]),
    flatten([for n in try(each.value.databases, []) : module.database[n].statements]),
  )
}
module "function" {
  source      = "../../modules/aws/function"
  for_each    = local.functions
  name        = "${local.project}-${each.key}"
  source_dir  = "${path.module}/../../${each.value.source}"
  handler     = try(each.value.handler, "index.handler")
  runtime     = try(each.value.runtime, "python3.13")
  environment = try(each.value.environment, {})
  statements = concat(
    flatten([for n in try(each.value.buckets, []) : module.bucket[n].statements]),
    flatten([for n in try(each.value.queues, []) : module.queue[n].statements]),
    flatten([for n in try(each.value.tables, []) : module.table[n].statements]),
    flatten([for n in try(each.value.secrets, []) : module.secret[n].statements]),
    flatten([for n in try(each.value.topics, []) : module.topic[n].statements]),
    flatten([for n in try(each.value.registries, []) : module.registry[n].statements]),
    flatten([for n in try(each.value.secrets, []) : module.secret[n].statements]),
    flatten([for n in try(each.value.topics, []) : module.topic[n].statements]),
  )
}
module "secret" {
  source   = "../../modules/aws/secret"
  for_each = local.secrets
  name     = "${local.project}-${each.key}"
}
module "registry" {
  source   = "../../modules/aws/registry"
  for_each = local.registries
  name     = "${local.project}-${each.key}"
}
module "topic" {
  source     = "../../modules/aws/topic"
  for_each   = local.topics
  name       = "${local.project}-${each.key}"
  queue_arns = { for n in try(each.value.queues, []) : n => module.queue[n].arn }
  queue_urls = { for n in try(each.value.queues, []) : n => module.queue[n].url }
}
module "cache" {
  source     = "../../modules/aws/cache"
  for_each   = local.caches
  name       = "${local.project}-${each.key}"
  size       = try(each.value.size, "cache.t4g.micro")
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids
}
module "cache_access" {
  source   = "../../modules/aws/database_access"
  for_each = local.caches
  db_sg_id = module.cache[each.key].sg_id
  port     = 6379
  client_sg_ids = merge(
    { for k, v in local.vms : "vm-${k}" => module.vm[k].sg_id if contains(try(v.caches, []), each.key) },
    { for k, v in local.containers : "run-${k}" => module.container[k].sg_id if contains(try(v.caches, []), each.key) },
  )
}
module "container" {
  source      = "../../modules/aws/container"
  for_each    = local.containers
  name        = "${local.project}-${each.key}"
  image       = each.value.image
  port        = try(each.value.port, 80)
  public      = try(each.value.public, false)
  cpu         = try(each.value.cpu, 256)
  memory      = try(each.value.memory, 512)
  desired     = try(each.value.desired, 1)
  environment = try(each.value.environment, {})
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.subnet_ids
  statements = concat(
    flatten([for n in try(each.value.buckets, []) : module.bucket[n].statements]),
    flatten([for n in try(each.value.queues, []) : module.queue[n].statements]),
    flatten([for n in try(each.value.tables, []) : module.table[n].statements]),
    flatten([for n in try(each.value.secrets, []) : module.secret[n].statements]),
    flatten([for n in try(each.value.topics, []) : module.topic[n].statements]),
    flatten([for n in try(each.value.registries, []) : module.registry[n].statements]),
    flatten([for n in try(each.value.databases, []) : module.database[n].statements]),
  )
}
module "kubernetes" {
  source     = "../../modules/aws/kubernetes"
  for_each   = local.clusters
  name       = "${local.project}-${each.key}"
  size       = try(each.value.size, "t3.medium")
  nodes      = try(each.value.nodes, 2)
  subnet_ids = module.network.subnet_ids
}
module "static_site" {
  source   = "../../modules/aws/static_site"
  for_each = local.sites
  name     = "${local.project}-${each.key}"
}
module "api" {
  source        = "../../modules/aws/api"
  for_each      = local.apis
  name          = "${local.project}-${each.key}"
  function_name = module.function[each.value.function].name
  function_arn  = module.function[each.value.function].arn
}
module "load_balancer" {
  source      = "../../modules/aws/load_balancer"
  for_each    = local.load_balancers
  name        = "${local.project}-${each.key}"
  port        = try(each.value.port, 80)
  target_port = try(each.value.target_port, 80)
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.subnet_ids
  targets     = { for n in each.value.vms : n => { id = module.vm[n].id, sg_id = module.vm[n].sg_id } }
}

# Fail on a spelling mistake in infra.yaml instead of silently ignoring it.
resource "terraform_data" "check_yaml" {
  lifecycle {
    precondition {
      condition = alltrue(flatten([
        for section, allowed in {
          vms            = ["size", "public_ports", "buckets", "queues", "tables", "databases", "secrets", "topics", "registries", "caches", "connect"]
          buckets        = ["versioning"]
          queues         = ["retention_seconds"]
          tables         = ["hash_key"]
          databases      = ["engine", "size", "storage_gb", "protect"]
          functions      = ["source", "handler", "runtime", "environment", "buckets", "queues", "tables", "secrets", "topics", "connect"]
          load_balancers = ["port", "target_port", "vms"]
          secrets        = []
          registries     = []
          topics         = ["queues"]
          caches         = ["size"]
          containers     = ["image", "port", "public", "cpu", "memory", "desired", "environment", "buckets", "queues", "tables", "secrets", "topics", "registries", "databases", "caches", "connect"]
          kubernetes     = ["size", "nodes"]
          static_sites   = []
          apis           = ["function"]
          } : [
          for n, item in try(local.c[section], {}) : [for k in keys(item) : contains(allowed, k)]
        ]
      ]))
      error_message = "Unknown setting in the aws section of infra.yaml."
    }
  }
}

output "vm_public_ips" {
  value = { for k, m in module.vm : k => m.public_ip }
}
output "load_balancers" {
  value = { for k, m in module.load_balancer : k => m.dns_name }
}
output "databases" {
  value = { for k, m in module.database : k => m.endpoint }
}
output "static_sites" {
  value = { for k, m in module.static_site : k => { url = m.url, bucket = m.bucket } }
}
output "apis" {
  value = { for k, m in module.api : k => m.url }
}

# A switch that is true but not supported, or names a missing resource, stops the plan.
resource "terraform_data" "check_connect" {
  lifecycle {
    precondition {
      condition = alltrue(flatten([
        for section, kinds in {
          vms        = ["buckets", "queues", "topics", "tables", "secrets", "registries", "databases", "caches"]
          containers = ["buckets", "queues", "topics", "tables", "secrets", "registries", "databases", "caches"]
          functions  = ["buckets", "queues", "tables", "secrets", "topics"]
          } : [
          for n, item in try(local.c[section], {}) : [
            for k, on in try(item.connect, {}) :
            contains(kinds, split(".", k)[0]) && can(local.c[split(".", k)[0]][split(".", k)[1]])
          ]
        ]
      ]))
      error_message = "A connect entry in the aws section is unsupported or names a missing resource. Use kind.name: true."
    }
  }
}
