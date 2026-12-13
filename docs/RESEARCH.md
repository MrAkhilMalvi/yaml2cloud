# Research

## Is "every service, every combination" possible?
Not as a finished product. AWS, Azure and GCP each have a very large number of services, each with its
own settings, and they change often. A **catalog** that grows one tested module at a time is possible.

## Limits of Terraform that shape the design
- Provider blocks cannot be created with `count` or `for_each`, so they cannot be generated from YAML.
  https://support.hashicorp.com/hc/en-us/articles/6304194229267
- A configured cloud provider may ask for credentials even when you create nothing in it.
  So each cloud has its own stack and state, and `run.sh` picks them from the YAML.
- Clouds differ. One generic "database" block for all three would hide important settings,
  so each cloud has its own section.

## Similar tools to study
Terragrunt, Atmos, Crossplane, Pulumi, and the public module registry. Your angle: beginner friendly,
one short YAML file, attachments written as simple names.
