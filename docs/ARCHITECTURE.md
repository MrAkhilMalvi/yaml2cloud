# Architecture

![yaml2cloud Architecture](assets/architecture.png)

```mermaid
flowchart LR
  Y["infra.yaml<br/>Single YAML config"] --> R["run.sh<br/>(terraform / tofu)"]

  R -->|"^aws:"| A["stacks/aws<br/>yamldecode + check_yaml + check_connect"]
  R -->|"^azure:"| Z["stacks/azure<br/>yamldecode + check_yaml + check_connect"]
  R -->|"^gcp:"| G["stacks/gcp<br/>yamldecode + check_yaml + check_connect"]
  R -->|"^oci:"| O["stacks/oci<br/>yamldecode + for_each"]

  A --> AM["modules/aws/*<br/>network, vm, bucket, db, ecs, lambda..."] --> AS[("stacks/aws/terraform.tfstate")]
  Z --> ZM["modules/azure/*<br/>network, vm, storage, db, container..."] --> ZS[("stacks/azure/terraform.tfstate")]
  G --> GM["modules/gcp/*<br/>network, vm, gcs, sql, cloud run..."] --> GS[("stacks/gcp/terraform.tfstate")]
  O --> OM["modules/oci/*<br/>vcn, compute vm, object storage"] --> OS[("stacks/oci/terraform.tfstate")]
```

## Flow of values
1. **`infra.yaml`** defines `project` and optional top-level cloud sections (`aws`, `azure`, `gcp`, `oci`).
2. **`run.sh`** checks which cloud keys exist in `infra.yaml` and runs `init` + `plan` / `apply` / `destroy` only for those stacks (`TF=tofu ./run.sh plan` uses OpenTofu).
3. Each **`stacks/<cloud>/main.tf`** parses `infra.yaml` with `yamldecode()`, validates keys and `connect` references via `check_yaml` / `check_connect` preconditions, and instantiates service modules with `for_each`.
4. Each cloud maintains its **own isolated Terraform state** so credentials or state issues in one cloud do not affect the others.

## Attachments (`connect`)
Target modules output what is needed for least-privilege access (AWS IAM statements, Azure role grants, or GCP IAM member bindings).
- The stack resolves `connect` switches (e.g., `buckets.assets: true`) and list attachments (e.g., `buckets: [assets]`) on compute workloads (`vms`, `containers`, `functions`).
- Security group / firewall rules for databases and caches are handled in separate access modules (such as `database_access` and `cache_access` on AWS, or `table_access` on Azure) to avoid dependency cycles.

## Add a new service
1. Create a new module folder in `modules/<cloud>/<service>`.
2. Add its YAML section, a `module` block with `for_each`, and its allowed keys in `check_yaml` (and `check_connect` if workloads can connect to it).
3. Output its permission object/statement so compute workloads can attach it.
4. Run `terraform fmt -recursive` and `./scripts/validate.sh`, then test `apply` and `destroy` in a sandbox cloud account.
