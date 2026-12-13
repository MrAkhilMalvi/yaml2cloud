# Multi-cloud services and combinations

Clouds covered: **AWS, Azure, Google Cloud (GCP), Oracle Cloud (OCI)**. Date: December 2026.

This lists the main services used to build applications. It is **not every service** of every cloud, and names and availability change often. Check the official page before using a service. `—` means no close direct match listed here.

## Contents
1. Service catalog
2. Renamed or restricted services
3. How services connect (attachments)
4. Application combinations
5. Multi-cloud combinations
6. YAML design and build order

---

## 1. Service catalog

### Compute
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Virtual machine | EC2 | Virtual Machines | Compute Engine | Compute |
| Auto scaling | EC2 Auto Scaling | VM Scale Sets | Managed Instance Groups | Instance Pools |
| Simple VPS | Lightsail | — | — | — |
| Kubernetes | EKS | AKS | GKE | OKE |
| Containers without servers | ECS / Fargate | Container Apps, Container Instances | Cloud Run | Container Instances |
| Functions | Lambda | Functions | Cloud Run functions | OCI Functions |
| Web app platform | Elastic Beanstalk, Amplify | App Service, Static Web Apps | App Engine, Firebase Hosting | — |
| Batch | AWS Batch | Azure Batch | Batch | — |
| Image registry | ECR | Container Registry | Artifact Registry | Container Registry |

### Storage
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Object | S3 | Blob Storage | Cloud Storage | Object Storage |
| Block disk | EBS | Managed Disks | Persistent Disk, Hyperdisk | Block Volume |
| Shared files | EFS, FSx | Azure Files, NetApp Files | Filestore, NetApp Volumes | File Storage |
| Archive | S3 Glacier classes | Blob Archive | Archive class | Archive Storage |
| Backup | AWS Backup | Azure Backup | Backup and DR | Volume backups |

### Database and cache
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Managed Postgres / MySQL | RDS, Aurora | Database for PostgreSQL / MySQL | Cloud SQL, AlloyDB | OCI PostgreSQL, HeatWave MySQL |
| SQL Server / Oracle | RDS | Azure SQL | Cloud SQL (SQL Server) | Autonomous Database |
| Global SQL | Aurora DSQL, Aurora Global | SQL geo-replication | Spanner | Globally Distributed Database |
| Document / key-value | DynamoDB, DocumentDB | Cosmos DB | Firestore, Bigtable | NoSQL Database |
| Cache | ElastiCache, MemoryDB | Azure Managed Redis | Memorystore | OCI Cache |
| Graph | Neptune | Cosmos DB (Gremlin) | Spanner Graph | Oracle Database graph |
| Search | OpenSearch Service | AI Search | Agent Search | OCI Search with OpenSearch |

### Network and delivery
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Private network | VPC | Virtual Network | VPC | VCN |
| Outbound NAT | NAT Gateway | NAT Gateway | Cloud NAT | NAT Gateway |
| Load balancer | ALB, NLB, GWLB | Load Balancer, Application Gateway | Cloud Load Balancing | Load Balancer |
| DNS | Route 53 | Azure DNS | Cloud DNS | OCI DNS |
| CDN / global entry | CloudFront, Global Accelerator | Front Door | Cloud CDN | — |
| API gateway | API Gateway | API Management | API Gateway, Apigee | API Gateway |
| Private service access | PrivateLink | Private Link | Private Service Connect | Private Endpoint |
| Network hub | Transit Gateway, Cloud WAN | Virtual WAN | Network Connectivity Center | DRG |
| VPN | Site-to-Site VPN | VPN Gateway | Cloud VPN | Site-to-Site VPN |
| Dedicated link | Direct Connect | ExpressRoute | Cloud Interconnect | FastConnect |

### Messaging and integration
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Queue | SQS | Service Bus, Queue Storage | Pub/Sub, Cloud Tasks | Queue |
| Publish / subscribe | SNS | Service Bus topics | Pub/Sub | Notifications |
| Event routing | EventBridge | Event Grid | Eventarc | Events |
| Streaming | Kinesis, MSK | Event Hubs | Managed Service for Apache Kafka | Streaming |
| Workflow | Step Functions | Logic Apps | Workflows | — |
| Scheduler | EventBridge Scheduler | Logic Apps, Functions timer | Cloud Scheduler | Resource Scheduler |
| Email | SES | Communication Services | — | Email Delivery |

### Identity and security
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Access control | IAM | Entra ID, Azure RBAC | Cloud IAM | OCI IAM |
| App user login | Cognito | Entra External ID | Identity Platform | Identity Domains |
| Secrets | Secrets Manager, Parameter Store | Key Vault | Secret Manager | Vault |
| Encryption keys | KMS | Key Vault | Cloud KMS | Vault |
| TLS certificates | ACM | App Service / Front Door certificates, Key Vault | Certificate Manager | Certificates |
| Web firewall / DDoS | WAF, Shield | WAF, DDoS Protection | Cloud Armor | WAF |
| Threat and posture | GuardDuty, Security Hub | Defender for Cloud, Sentinel | Security Command Center | Cloud Guard |

### DevOps and operations
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| CI/CD | CodeBuild, CodePipeline, CodeDeploy | Azure DevOps | Cloud Build, Cloud Deploy | DevOps |
| Native IaC | CloudFormation, CDK | ARM, Bicep | Infrastructure Manager | Resource Manager |
| Metrics and logs | CloudWatch | Azure Monitor, Log Analytics | Cloud Monitoring, Logging | Monitoring, Logging |
| Tracing | X-Ray, CloudWatch | Application Insights | Cloud Trace | APM |
| Audit | CloudTrail | Activity Log | Cloud Audit Logs | Audit |
| Policy | Organizations SCPs, Config | Azure Policy | Organization Policy | Security Zones |
| Cost | Cost Explorer, Budgets | Cost Management | Cloud Billing budgets | Cost Analysis |

### Data, analytics, AI and IoT
| Need | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Warehouse | Redshift | Fabric, Synapse | BigQuery | Autonomous AI Lakehouse |
| ETL / pipelines | Glue | Data Factory | Dataflow, Data Fusion | Data Integration |
| Spark / Hadoop | EMR | Databricks, HDInsight | Dataproc | Data Flow |
| Query files | Athena | Synapse serverless | BigQuery external tables | — |
| BI | Quick Suite (QuickSight) | Power BI | Looker | Analytics Cloud |
| ML and models | SageMaker AI, Bedrock | Azure Machine Learning, Microsoft Foundry | Gemini Enterprise Agent Platform | OCI Data Science, Generative AI |
| Agents | Bedrock AgentCore | Foundry Agent Service | Agent Runtime | Generative AI Agents |
| Vision / speech / text | Rekognition, Transcribe, Polly, Textract | Foundry Tools | Vision, Speech, Document AI | Vision, Speech |
| IoT | IoT Core, Greengrass | IoT Hub, IoT Edge | — | — |
| Migration | Application Migration Service, DMS | Azure Migrate, DMS | Migrate to VMs, DMS | Cloud Migrations |
| Hybrid | Outposts | Azure Arc, Azure Local | GKE Enterprise, Distributed Cloud | Cloud@Customer |

---

## 2. Renamed or restricted (do not build new work on old names)
| Item | Note |
|---|---|
| Vertex AI | Now Gemini Enterprise Agent Platform |
| Azure AI Foundry | Now Microsoft Foundry |
| Azure Active Directory | Now Microsoft Entra ID |
| AWS App Runner | Closed to new customers (April 2026); use ECS |
| Amazon Kendra, Q Business, Bedrock Agents Classic | Closed to new customers (July 2026) |
| Azure Cache for Redis | Being retired; use Azure Managed Redis |
| Google Container Registry | Replaced by Artifact Registry |

---

## 3. How services connect (attachments)

A connection needs up to four things: **network path, permission, address/secret, encryption**.

| From → To | AWS | Azure | GCP |
|---|---|---|---|
| Compute → object storage | IAM role | Managed identity + role | Service account + IAM |
| Compute → SQL database | Security group + secret | Private endpoint / firewall + identity | Private IP or Auth Proxy + IAM |
| Compute → NoSQL | IAM role | Managed identity + data role | Service account role |
| Compute → cache | Security group + auth | Private endpoint + identity | Private network + auth |
| Compute → queue | IAM send/receive | Service Bus roles | Pub/Sub roles |
| Compute → secrets | Read one secret ARN | Key Vault role | Secret accessor |
| Load balancer → compute | Target group | Backend pool | Backend service |
| CDN → storage | Origin Access Control | Front Door origin | Backend bucket |
| Storage → function | S3 event | Event Grid trigger | Eventarc trigger |
| Queue → function | Event source mapping | Service Bus trigger | Pub/Sub trigger |
| DNS + certificate → entry | Route 53 + ACM | DNS + Front Door | Cloud DNS + Certificate Manager |
| Kubernetes pod → cloud API | EKS Pod Identity | Workload Identity | Workload Identity Federation |

### Which compute can use what
| Target | VM | Containers | Kubernetes | Functions |
|---|---|---|---|---|
| Object storage, queue, NoSQL, secrets | Yes | Yes | Yes | Yes |
| SQL database, cache | Yes | Yes | Yes | Yes, with private network setup and connection limits |
| Shared files | Yes | Depends on service | Yes | Limited |
| Block disk | Yes | Limited | Yes (volumes) | No |
| Behind load balancer | Yes | Yes | Yes | Depends on cloud |

---

## 4. Application combinations (patterns)
AWS names are shown; swap columns from section 1 for other clouds.

| Pattern | Services |
|---|---|
| Static website | S3 + CloudFront + Route 53 + ACM + WAF |
| Three-tier web | ALB + VM Auto Scaling + RDS + ElastiCache + S3 |
| Container API | ALB + ECS Fargate + Aurora + Secrets Manager + ECR |
| Serverless API | API Gateway + Lambda + DynamoDB + Cognito |
| Background jobs | API + SQS + workers + dead-letter queue |
| Event driven | S3 / EventBridge + Lambda + SNS + Step Functions |
| Microservices | EKS + Load Balancer + MSK + databases + tracing |
| Data platform | Kinesis + S3 + Glue + Athena / Redshift + BI |
| AI chat over documents | S3 + Bedrock Knowledge Bases + vector store + API |
| IoT | IoT Core + Kinesis + time-series store + dashboard |
| CI/CD | Git repo + build + registry + deploy + rollback |

Add to every production pattern: private subnets, least-privilege identity, encryption, backups, logs, alerts, budget.

---

## 5. Multi-cloud combinations

### All cloud sets (4 clouds = 11 combinations)
| Set | Typical use | Network link options |
|---|---|---|
| AWS + Azure | Apps on AWS, Microsoft login and office tools | VPN; partner or colocation link |
| AWS + GCP | Apps on AWS, analytics in BigQuery | VPN; AWS Interconnect multicloud / Cross-Cloud Interconnect |
| AWS + OCI | AWS apps with Oracle database | VPN; Oracle Database@AWS |
| Azure + GCP | Enterprise apps with Google data or AI | VPN; Cross-Cloud Interconnect |
| Azure + OCI | .NET apps with Oracle database | Oracle Interconnect for Azure; Oracle Database@Azure |
| GCP + OCI | GCP apps with Oracle database | Oracle Interconnect for Google Cloud; Oracle Database@Google Cloud |
| AWS + Azure + GCP | Large company, teams on different clouds | Central hub or full mesh VPN |
| AWS + Azure + OCI | Apps, identity and Oracle data split | Mix of the pair links |
| AWS + GCP + OCI | Apps, analytics and Oracle data split | Mix of the pair links |
| Azure + GCP + OCI | Enterprise apps, analytics and Oracle data | Mix of the pair links |
| All four | Only for strong business or legal reasons | Hub design, strict address plan |

Dedicated cross-cloud products exist only in some regions.

### Integration methods
| What | How |
|---|---|
| Network | VPN or dedicated link; address ranges must not overlap |
| Workload access | Workload identity federation (OIDC); avoid long-lived keys |
| Human login | One identity provider (for example Entra ID) with SSO |
| Events | HTTPS webhooks, Kafka replication, or a bridge worker between queues |
| Database | One main writer; replicas or change data capture elsewhere |
| Files | Scheduled or event-based copy between object stores |
| DNS failover | Health-checked DNS across clouds |
| Containers | Kubernetes on each cloud + GitOps (Argo CD or Flux) |
| Observability | OpenTelemetry into one tool |
| Infrastructure | Terraform or OpenTofu, one state per cloud or environment |

### Ready patterns
| Pattern | Design |
|---|---|
| Disaster recovery | Primary on AWS; copies of data and images on Azure; DNS failover |
| Active-active | Stateless apps on two clouds; hardest part is database writes |
| Best service per job | App on AWS, warehouse on GCP, login on Entra ID |
| Data residency | Keep each country’s data on an approved region or cloud |

Watch for: data transfer (egress) cost, latency, two sets of security rules, and more work for the team.

---

## 6. YAML design and build order (idea only)

Describe **resources** and **connections** separately, so combinations do not need separate code.

```yaml
resources:
  api:    { cloud: aws, type: container }
  db:     { cloud: aws, type: postgres }
  events: { cloud: gcp, type: warehouse }
connections:
  - { from: api, to: db, access: readwrite }
  - { from: api, to: events, access: write }
```

For each connection the code adds the network rule, permission and secret. Support only pairs you have tested, and reject the rest with a clear error.

| Phase | Add |
|---|---|
| 1 | Network, VM, object storage, SQL, secrets |
| 2 | Containers, load balancer, DNS, TLS, registry |
| 3 | Queue, events, functions, cache, NoSQL |
| 4 | Kubernetes, monitoring, CI/CD, WAF |
| 5 | Cross-cloud network and identity federation |
| 6 | Data, AI, IoT |
