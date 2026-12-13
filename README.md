# Multi-Cloud YAML Terraform

**Describe your infrastructure in one YAML file. Deploy it to AWS, Azure, Google Cloud or Oracle Cloud.**

![version](https://img.shields.io/badge/version-1.0.0-blue) ![license](https://img.shields.io/badge/license-MIT-green)

Created by **Akhil Malviya** ([@MrAkhilMalvi](https://github.com/MrAkhilMalvi))

> **v1.0.0 is an early release.** It passed mock tests with OpenTofu, but has not been deployed to real
> cloud accounts. Try it in a test account and read every plan.

## Why
- Edit values, not Terraform code
- One module per service, easy to read and extend
- Turn connections on with `true`; the code creates the permissions
- Separate state for each cloud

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
git clone https://github.com/MrAkhilMalvi/multicloud-yaml-terraform.git
cd multicloud-yaml-terraform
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

## Documentation
| Document | Content |
|---|---|
| [Configuration](docs/CONFIGURATION.md) | Every YAML key and connection |
| [Architecture](docs/ARCHITECTURE.md) | How it works, how to add a service |
| [Service catalog](docs/SERVICES.md) | Reference list of cloud services (more than the code covers) |
| [Roadmap](docs/ROADMAP.md) | What comes next |
| [Contributing](CONTRIBUTING.md) | How to help |

## Limitations of v1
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
[MIT](LICENSE) © 2026 Akhil Malviya
