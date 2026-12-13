#!/usr/bin/env bash
# Usage: ./run.sh plan | apply | destroy
set -euo pipefail
cd "$(dirname "$0")"
TF="${TF:-terraform}"
action="${1:-plan}"
case "$action" in plan|apply|destroy) ;; *) echo "Usage: $0 plan|apply|destroy"; exit 1 ;; esac
for cloud in aws azure gcp oci; do
  # A cloud runs only if its section is present (not commented) in infra.yaml.
  grep -q "^${cloud}:" infra.yaml || continue
  echo "=== $cloud: $action ==="
  "$TF" -chdir="stacks/$cloud" init -input=false
  "$TF" -chdir="stacks/$cloud" "$action"
done
