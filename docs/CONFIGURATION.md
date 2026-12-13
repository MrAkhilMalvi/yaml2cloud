# Configuration guide
Each cloud section is optional. Items are written as `name: { settings }`.

## Cloud settings
| Cloud | Required | Optional |
|---|---|---|
| aws | `region` | `cidr` |
| azure | `subscription_id`, `region`, `ssh_public_key` | |
| gcp | `project_id`, `region` | |
| oci | `compartment_id`, `region`, `ssh_public_key` | |

## AWS
| Key | Settings (* required) |
|---|---|
| vms | `size`*, `public_ports` |
| containers | `image`*, `port`, `public`, `cpu`, `memory`, `desired`, `environment` |
| functions | `source`*, `handler`, `runtime`, `environment` |
| buckets | `versioning` |
| queues | `retention_seconds` |
| topics | `queues` |
| tables | `hash_key`* |
| databases | `engine`* (postgres, mysql), `size`*, `storage_gb`, `protect` |
| caches | `size` |
| apis | `function`* |
| load_balancers | `vms`*, `port`, `target_port` |
| kubernetes | `size`, `nodes` |
| secrets, registries, static_sites | none |

## Azure
VM: `size`*, `public_ports`. Container: `image`*, `port`, `public`. Database: `size`.
Kubernetes: `size`, `nodes`.

## GCP
VM: `size`*, `public_ports`. Container: `image`*, `port`, `public`. Database: `size`, `protect`.
Cache: `size_gb`. Kubernetes: `size`, `nodes`.

## OCI
VM: `shape`, `ocpus`, `memory_gb`, `public_ports`. Bucket: none.

## Connections
```yaml
connect:
  buckets.assets: true
  queues.jobs: false
```
| Cloud and workload | Supported kinds |
|---|---|
| AWS VM, container | buckets, queues, topics, tables, secrets, registries, databases, caches |
| AWS function | buckets, queues, tables, secrets, topics |
| Azure VM | buckets, queues, secrets, registries, databases, tables |
| Azure container | buckets, queues, secrets, registries, tables |
| GCP VM | buckets, queues, secrets, registries, databases, tables |
| GCP container | buckets, queues, secrets, registries, tables |

Lists (`buckets: [assets]`) also work. A name in a list stays attached even if its switch is `false`.
