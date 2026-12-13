# Architecture
```mermaid
flowchart TD
  Y[infra.yaml] --> R[run.sh]
  R --> A[stacks/aws] --> AS[(AWS state)]
  R --> Z[stacks/azure] --> ZS[(Azure state)]
  R --> G[stacks/gcp] --> GS[(GCP state)]
```

## Flow of values
`infra.yaml` -> `yamldecode` in the stack -> `for_each` over each section -> one module call per item.

## Attachments
Target modules output what is needed (AWS IAM statements, Azure role grant; GCP modules take members).
The stack joins the names listed on a VM. `database_access` is separate to avoid dependency cycles.

## Add a new service
1. New folder in `modules/<cloud>/<service>`.
2. Add its YAML section, a `module` block with `for_each`, and its allowed keys in `check_yaml`.
3. Output its permission so a VM can attach it.
4. Validate, plan, then apply and destroy in a test account.
