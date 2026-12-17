# Contributing

Thank you for helping improve `yaml2cloud`.

## Repository layout
- `infra.yaml` — active user configuration read by `run.sh` and `stacks/<cloud>/main.tf`
- `run.sh` — detects configured clouds in `infra.yaml` and runs `terraform` (or `TF=tofu`)
- `stacks/<cloud>/` — per-cloud Terraform root modules (`yamldecode`, `check_yaml`, `check_connect`, `for_each`)
- `modules/<cloud>/<service>/` — single-purpose service modules
- `examples/` — real-world `infra.yaml` templates
- `scripts/` — CI and local validation scripts (`validate.sh`, `check_repo.py`)
- `docs/` — architecture, configuration, roadmap, and visual assets

## Local development & checks
1. Fork the repository and create a feature branch.
2. Add or update one service or template at a time (see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)).
3. Run the local checks before opening a pull request:
   ```bash
   terraform fmt -check -recursive
   python3 scripts/check_repo.py
   ./scripts/validate.sh
   ```
   (Use `TF=tofu ./scripts/validate.sh` if developing with OpenTofu.)
4. If you change Terraform modules or stacks, test `apply` and `destroy` in your own sandbox account and state clearly in the PR what was tested (`mock`/`validate` vs. live cloud account).

## Safety rules
- Use least-privilege IAM/RBAC permissions in every `connect` integration.
- Never commit `.tfstate`, `.terraform/`, credentials, or real cloud IDs.
