# Examples

Copy any example to `infra.yaml` at the repository root and preview the Terraform/OpenTofu plan:

```bash
cp examples/aws-web-app.yaml infra.yaml
./run.sh plan
```

| File | Scenario | Cloud(s) | Services Used |
|---|---|---|---|
| [aws-web-app.yaml](aws-web-app.yaml) | Classic 3-tier web app | AWS | ALB, 2× EC2 VMs, RDS PostgreSQL, ElastiCache Redis, S3 |
| [aws-container-api.yaml](aws-container-api.yaml) | Containerized microservice API | AWS | ECS Fargate, ECR, Secrets Manager, RDS PostgreSQL, Redis, S3 |
| [aws-serverless-api.yaml](aws-serverless-api.yaml) | Serverless HTTP API & async jobs | AWS | API Gateway, Lambda, DynamoDB, SQS, SNS, Secrets Manager, S3 |
| [aws-static-site.yaml](aws-static-site.yaml) | Static site + CDN + contact API | AWS | S3 + CloudFront, API Gateway, Lambda, DynamoDB |
| [aws-kubernetes.yaml](aws-kubernetes.yaml) | Managed Kubernetes platform | AWS | EKS cluster, ECR, S3, RDS PostgreSQL |
| [azure-container-backend.yaml](azure-container-backend.yaml) | Container API + worker VM | Azure | Container Apps, VM, Blob Storage, Service Bus, Key Vault, ACR, Table, PostgreSQL |
| [oci-vm-storage.yaml](oci-vm-storage.yaml) | Compute VM + object storage | OCI | VCN, Flex Compute VM, Object Storage |
| [multicloud-app-analytics.yaml](multicloud-app-analytics.yaml) | Multi-cloud SaaS + analytics collector | AWS + GCP | AWS ECS + RDS + S3 + Secrets; GCP Cloud Run + GCS + Pub/Sub + Table + Secrets |
| [full.yaml](full.yaml) | Complete schema reference | AWS, Azure, GCP, OCI | All supported resources across every cloud |

> [!NOTE]
> Placeholder IDs (such as `subscription_id`, `project_id`, `compartment_id`, and `ssh_public_key`) must be replaced with values from your own test account before running `apply`. Always run `./run.sh destroy` after testing to avoid ongoing cloud charges.
