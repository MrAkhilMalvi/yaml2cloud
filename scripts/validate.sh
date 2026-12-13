#!/usr/bin/env bash
# Validates every stack with examples/full.yaml. Creates nothing in any cloud.
set -euo pipefail
TF="${TF:-terraform}"
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -r "$root/modules" "$root/stacks" "$root/functions" "$tmp/"
ssh-keygen -q -t rsa -b 2048 -N '' -f "$tmp/key"
sed "s|ssh-rsa AAAA\.\.\.|$(cut -d' ' -f1,2 "$tmp/key.pub")|" "$root/examples/full.yaml" > "$tmp/infra.yaml"
for cloud in aws azure gcp oci; do
  echo "=== $cloud ==="
  "$TF" -chdir="$tmp/stacks/$cloud" init -backend=false -input=false >/dev/null
  "$TF" -chdir="$tmp/stacks/$cloud" validate
done
