# yaml2cloud (Multi-Cloud YAML Terraform)

**Describe your infrastructure in one YAML file. Deploy it to AWS, Azure, Google Cloud or Oracle Cloud.**

![version](https://img.shields.io/badge/version-1.0.0-blue) ![status](https://img.shields.io/badge/status-early%20release%20(untested%20on%20live%20clouds)-orange) ![license](https://img.shields.io/badge/license-MIT-green)

Created by **Akhil Malviya** ([@MrAkhilMalvi](https://github.com/MrAkhilMalvi))

> [!WARNING]
> **v1.0.0 is an early, pre-production release.** It has passed syntax checks and mock validation with OpenTofu/Terraform, **but has not yet been deployed to live AWS, Azure, GCP, or OCI accounts**. Do not treat it as production-ready—test in a dedicated sandbox account, inspect every `plan`, and `destroy` resources when done.

## Demo

![yaml2cloud demo showing infra.yaml and ./run.sh plan output](docs/assets/demo.gif)

## Why
- Edit values, not Terraform code
- One module per service, easy to read and extend
- Turn connections on with `true`; the code creates the permissions and network rules
- Separate state for each cloud

## Architecture

![yaml2cloud Architecture](docs/assets/architecture.png)

`run.sh` reads `infra.yaml` and runs Terraform/OpenTofu only for the clouds defined in your file. Each cloud stack (`stacks/<cloud>/`) parses the YAML with `yamldecode()`, validates keys and `connect` targets with `check_yaml` / `check_connect` preconditions, instantiates modular resources from `modules/<cloud>/`, and stores state independently. See [Architecture](docs/ARCHITECTURE.md) for details.

## What you can build
- A VM with private file storage
- A web app with a database, cache and load balancer (AWS)
- A container API with secrets
- A serverless function with an HTTP API (AWS)
- A static website with a CDN (AWS)
- Queue based background jobs
- A Kubernetes cluster

## Services
| Service | YAML key | AWS | Azure | GCP | OCI |
|---|---|:-:|:-:|:-:|:-:|
| Virtual machine | `vms` | ✅ | ✅ | ✅ | ✅ |
| Object storage | `buckets` | ✅ | ✅ | ✅ | ✅ |
| Queue | `queues` | ✅ | ✅ | ✅ | |
| PostgreSQL | `databases` | ✅ | ✅ | ✅ | |
| Secret store | `secrets` | ✅ | ✅ | ✅ | |
| Image registry | `registries` | ✅ | ✅ | ✅ | |
| NoSQL | `tables` | ✅ | ✅ | ✅ | |
| Cache | `caches` | ✅ | ✅ | ✅ | |
| Containers | `containers` | ✅ | ✅ | ✅ | |
| Kubernetes | `kubernetes` | ✅ | ✅ | ✅ | |
| MySQL, topic, function, API, load balancer, static site | see guide | ✅ | | | |

A network is created automatically in every cloud.

## Quick start
### 1. Install
- [Terraform](https://developer.hashicorp.com/terraform/install) 1.9+ or [OpenTofu](https://opentofu.org/docs/intro/install/)
- Bash (Windows: Git Bash or WSL)
- The CLI of your cloud

### 2. Get the code
```bash
git clone https://github.com/MrAkhilMalvi/yaml2cloud.git
cd yaml2cloud
```

### 3. Log in
| Cloud | Command |
|---|---|
| AWS | `aws configure` |
| Azure | `az login` |
| GCP | `gcloud auth application-default login` |
| OCI | `oci setup config` |

GCP also needs the APIs of the services you use to be enabled in your project.

### 4. Edit `infra.yaml`
```yaml
project: demo
aws:
  region: ap-south-1
  buckets:
    assets: {}
  vms:
    web:
      size: t3.micro
      connect:
        buckets.assets: true
```
Use a short `project` name: lowercase letters, numbers and hyphens.

### 5. Plan, apply, destroy
```bash
chmod +x run.sh
./run.sh plan      # preview
./run.sh apply     # create (asks for "yes")
./run.sh destroy   # remove
```
With OpenTofu: `TF=tofu ./run.sh plan`

**Cloud resources cost money.** Destroy test resources when done.

## Real-world examples

Copy any file from [`examples/`](examples/README.md) to `infra.yaml` and run `./run.sh plan`:

| Example | Scenario | Cloud(s) |
|---|---|---|
| [`examples/aws-web-app.yaml`](examples/aws-web-app.yaml) | Load-balanced 3-tier web app (ALB + 2 VMs + RDS + Redis + S3) | AWS |
| [`examples/aws-container-api.yaml`](examples/aws-container-api.yaml) | ECS Fargate API + ECR + Secrets Manager + RDS + Redis + S3 | AWS |
| [`examples/aws-serverless-api.yaml`](examples/aws-serverless-api.yaml) | API Gateway + Lambda + DynamoDB + SQS + SNS + S3 | AWS |
| [`examples/aws-static-site.yaml`](examples/aws-static-site.yaml) | S3 + CloudFront static site + serverless contact API | AWS |
| [`examples/aws-kubernetes.yaml`](examples/aws-kubernetes.yaml) | EKS cluster + ECR + S3 + RDS PostgreSQL | AWS |
| [`examples/azure-container-backend.yaml`](examples/azure-container-backend.yaml) | Container Apps API + worker VM + PostgreSQL + Key Vault + ACR | Azure |
| [`examples/oci-vm-storage.yaml`](examples/oci-vm-storage.yaml) | OCI VCN + Flex Compute VM + Object Storage | OCI |
| [`examples/multicloud-app-analytics.yaml`](examples/multicloud-app-analytics.yaml) | Primary API on AWS + analytics collector on GCP | AWS + GCP |
| [`examples/full.yaml`](examples/full.yaml) | Complete schema reference across all four clouds | AWS, Azure, GCP, OCI |

## Local validation & developer onboarding

Before pushing changes or trying a new `infra.yaml`, run the repository checks locally:

```bash
terraform fmt -check -recursive   # verify HCL formatting
python3 scripts/check_repo.py    # validate YAML examples, shell scripts, and doc links
./scripts/validate.sh            # run terraform init/validate across all 4 cloud stacks
```

See [Contributing](CONTRIBUTING.md) for the directory map, OpenTofu instructions (`TF=tofu`), and PR checklist.

## Documentation
| Document | Content |
|---|---|
| [Configuration](docs/CONFIGURATION.md) | Every YAML key and connection |
| [Architecture](docs/ARCHITECTURE.md) | How it works, how to add a service |
| [Examples](examples/README.md) | Real-world multi-service templates |
| [Service catalog](docs/SERVICES.md) | Reference list of cloud services (more than the code covers) |
| [Roadmap](docs/ROADMAP.md) | What comes next |
| [Contributing](CONTRIBUTING.md) | How to help |

## Status & Limitations of v1
- **Verification status:** Formatted with `terraform fmt` and mock-validated with OpenTofu; **live `apply`/`destroy` deployments against real AWS, Azure, GCP, and OCI test accounts have not been run yet** (tracked for `v1.1` in [Roadmap](docs/ROADMAP.md)).
- Not every service or service-to-service connection is supported
- No cross-cloud networking or identity federation
- Oracle resources are not connected to each other
- State is local; configure a remote backend before team or production use
- Connections give access; your application must still read endpoints and secrets
- Not production hardened: public subnets, single instances, limited backups and monitoring

## Security
Never commit state files or credentials. Azure and GCP database passwords are stored in state.
Report security problems privately to the maintainer, not in a public issue.

## License
MIT © 2026 Akhil Malviya
