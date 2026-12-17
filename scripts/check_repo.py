#!/usr/bin/env python3
"""Validate YAML examples, shell scripts, Markdown links/assets, and repo hygiene."""

import glob
import json
import os
import re
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

ALLOWED = {
    "aws": {
        "vms": ["size", "public_ports", "buckets", "queues", "tables", "databases", "secrets", "topics", "registries", "caches", "connect"],
        "buckets": ["versioning"],
        "queues": ["retention_seconds"],
        "tables": ["hash_key"],
        "databases": ["engine", "size", "storage_gb", "protect"],
        "functions": ["source", "handler", "runtime", "environment", "buckets", "queues", "tables", "secrets", "topics", "connect"],
        "load_balancers": ["port", "target_port", "vms"],
        "secrets": [],
        "registries": [],
        "topics": ["queues"],
        "caches": ["size"],
        "containers": ["image", "port", "public", "cpu", "memory", "desired", "environment", "buckets", "queues", "tables", "secrets", "topics", "registries", "databases", "caches", "connect"],
        "kubernetes": ["size", "nodes"],
        "static_sites": [],
        "apis": ["function"],
    },
    "azure": {
        "vms": ["size", "public_ports", "buckets", "queues", "databases", "secrets", "registries", "connect"],
        "buckets": [],
        "queues": [],
        "databases": ["size"],
        "secrets": [],
        "registries": [],
        "tables": [],
        "caches": [],
        "containers": ["image", "port", "public", "buckets", "queues", "secrets", "registries", "connect"],
        "kubernetes": ["size", "nodes"],
    },
    "gcp": {
        "vms": ["size", "public_ports", "buckets", "queues", "databases", "secrets", "registries", "connect"],
        "buckets": [],
        "queues": [],
        "databases": ["size", "protect"],
        "secrets": [],
        "registries": [],
        "tables": [],
        "caches": ["size_gb"],
        "containers": ["image", "port", "public", "buckets", "queues", "secrets", "registries", "connect"],
        "kubernetes": ["size", "nodes"],
    },
    "oci": {
        "vms": ["shape", "ocpus", "memory_gb", "public_ports"],
        "buckets": [],
    },
}

CONNECT_KINDS = {
    "aws": {
        "vms": ["buckets", "queues", "topics", "tables", "secrets", "registries", "databases", "caches"],
        "containers": ["buckets", "queues", "topics", "tables", "secrets", "registries", "databases", "caches"],
        "functions": ["buckets", "queues", "tables", "secrets", "topics"],
    },
    "azure": {
        "vms": ["buckets", "queues", "secrets", "registries", "databases", "tables"],
        "containers": ["buckets", "queues", "secrets", "registries", "tables"],
    },
    "gcp": {
        "vms": ["buckets", "queues", "secrets", "registries", "databases", "tables"],
        "containers": ["buckets", "queues", "secrets", "registries", "tables"],
    },
}


def load_yaml(path):
    try:
        import yaml  # type: ignore
        with open(path, "r", encoding="utf-8") as f:
            return yaml.safe_load(f)
    except ImportError:
        out = subprocess.check_output(
            ["ruby", "-ryaml", "-rjson", "-e", "puts JSON.generate(YAML.safe_load(File.read(ARGV[0])))", path],
            text=True,
        )
        return json.loads(out)


def check_shell_scripts():
    errors = []
    for rel in ("run.sh", "scripts/validate.sh"):
        full = os.path.join(ROOT, rel)
        if not os.path.isfile(full):
            errors.append(f"Missing shell script: {rel}")
            continue
        if not os.access(full, os.X_OK):
            errors.append(f"Shell script is not executable: {rel}")
        res = subprocess.run(["bash", "-n", full], capture_output=True, text=True)
        if res.returncode != 0:
            errors.append(f"bash -n failed for {rel}: {res.stderr.strip()}")
    return errors


def check_yaml_files():
    errors = []
    yaml_files = [os.path.join(ROOT, "infra.yaml")] + sorted(glob.glob(os.path.join(ROOT, "examples", "*.yaml")))
    for path in yaml_files:
        rel = os.path.relpath(path, ROOT)
        try:
            data = load_yaml(path)
        except Exception as exc:
            errors.append(f"{rel}: invalid YAML ({exc})")
            continue
        if not isinstance(data, dict) or not data.get("project"):
            errors.append(f"{rel}: missing required top-level 'project' key")
            continue
        for cloud in ("aws", "azure", "gcp", "oci"):
            if cloud not in data:
                continue
            c = data[cloud]
            if not isinstance(c, dict):
                errors.append(f"{rel}: '{cloud}' must be a mapping")
                continue
            for section, allowed_keys in ALLOWED[cloud].items():
                items = c.get(section) or {}
                if not isinstance(items, dict):
                    errors.append(f"{rel}: {cloud}.{section} must be a mapping")
                    continue
                for name, item in items.items():
                    if not isinstance(item, dict):
                        errors.append(f"{rel}: {cloud}.{section}.{name} must be a mapping")
                        continue
                    for k in item.keys():
                        if k not in allowed_keys:
                            errors.append(f"{rel}: {cloud}.{section}.{name} has unknown key '{k}'")
            for section, kinds in CONNECT_KINDS.get(cloud, {}).items():
                for name, item in (c.get(section) or {}).items():
                    for ck in (item.get("connect") or {}).keys():
                        if "." not in ck:
                            errors.append(f"{rel}: {cloud}.{section}.{name} invalid connect key '{ck}' (expected kind.name)")
                            continue
                        kind, target = ck.split(".", 1)
                        if kind not in kinds:
                            errors.append(f"{rel}: {cloud}.{section}.{name} unsupported connect kind '{kind}'")
                        if target not in (c.get(kind) or {}):
                            errors.append(f"{rel}: {cloud}.{section}.{name} missing connect target '{ck}'")
        if "aws" in data and isinstance(data["aws"], dict):
            for fn_name, fn in (data["aws"].get("functions") or {}).items():
                src = fn.get("source")
                if src and not os.path.isdir(os.path.join(ROOT, src)):
                    errors.append(f"{rel}: aws.functions.{fn_name} missing source dir '{src}'")

    # Also syntax-check GitHub workflow YAML files
    for wf in sorted(glob.glob(os.path.join(ROOT, ".github", "workflows", "*.yml"))):
        try:
            load_yaml(wf)
        except Exception as exc:
            errors.append(f"{os.path.relpath(wf, ROOT)}: invalid workflow YAML ({exc})")
    return errors, len(yaml_files)


def check_markdown_links():
    errors = []
    md_files = (
        [os.path.join(ROOT, f) for f in ("README.md", "CONTRIBUTING.md", "CHANGELOG.md")]
        + sorted(glob.glob(os.path.join(ROOT, "docs", "*.md")))
        + sorted(glob.glob(os.path.join(ROOT, "examples", "*.md")))
    )
    link_re = re.compile(r"!\[[^\]]*\]\(([^)]+)\)|\[[^\]]+\]\(([^)]+)\)")
    code_fence_re = re.compile(r"```.*?```", re.DOTALL)
    for md in md_files:
        if not os.path.isfile(md):
            continue
        rel = os.path.relpath(md, ROOT)
        with open(md, "r", encoding="utf-8") as f:
            content = code_fence_re.sub("", f.read())
        base_dir = os.path.dirname(md)
        for m in link_re.finditer(content):
            target = (m.group(1) or m.group(2)).strip()
            if not target or target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            target_path = target.split("#", 1)[0]
            resolved = os.path.normpath(os.path.join(base_dir, target_path))
            if not os.path.exists(resolved):
                errors.append(f"{rel}: broken link target '{target}'")
    return errors, len(md_files)


def check_hygiene():
    errors = []
    for root_dir, dirs, files in os.walk(ROOT):
        if "/.git" in root_dir or root_dir.endswith("/.git"):
            continue
        for d in dirs:
            if d == ".terraform":
                errors.append(f"Committed .terraform directory: {os.path.relpath(os.path.join(root_dir, d), ROOT)}")
        for fn in files:
            full = os.path.join(root_dir, fn)
            rel = os.path.relpath(full, ROOT)
            if fn.endswith((".tfstate", ".tfstate.backup")):
                errors.append(f"Committed state file: {rel}")
            if fn.endswith((".md", ".sh", ".yml", ".yaml", ".tf")):
                with open(full, "r", encoding="utf-8", errors="ignore") as f:
                    if "multicloud-yaml-terraform" in f.read():
                        errors.append(f"Stale repository name 'multicloud-yaml-terraform' in {rel}")
    return errors


def main():
    all_errors = []
    all_errors.extend(check_shell_scripts())
    yaml_errors, yaml_count = check_yaml_files()
    all_errors.extend(yaml_errors)
    md_errors, md_count = check_markdown_links()
    all_errors.extend(md_errors)
    all_errors.extend(check_hygiene())

    if all_errors:
        for err in all_errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1

    print(f"OK: validated {yaml_count} YAML configs, {md_count} Markdown files, shell scripts, and repo hygiene.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
