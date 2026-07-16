#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: wf-sync-rules [--target workflow_dir] [--dry-run]

Sync the latest workflow RULES.md from ai-dev templates into the current
project's .workflow/RULES.md.

Default workflow_dir is "$PWD/.workflow".
Only RULES.md is updated. Feature docs, project docs, and code are untouched.
EOF
}

resolve_script_dir() {
  local src="${BASH_SOURCE[0]}"
  while [ -h "$src" ]; do
    local dir
    dir="$(cd -P "$(dirname "$src")" && pwd)"
    src="$(readlink "$src")"
    if [[ "$src" != /* ]]; then
      src="$dir/$src"
    fi
  done
  cd -P "$(dirname "$src")" && pwd
}

target_dir=""
dry_run=false

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      shift
      if [ "$#" -eq 0 ]; then
        echo "Missing value for --target"
        usage
        exit 1
      fi
      target_dir="$1"
      ;;
    --target=*)
      target_dir="${1#--target=}"
      ;;
    --dry-run)
      dry_run=true
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unexpected argument: $1"
      usage
      exit 1
      ;;
  esac
  shift
done

script_dir="$(resolve_script_dir)"
if [ -n "${AI_DEV_HOME:-}" ]; then
  toolkit_root="$(cd "$AI_DEV_HOME" && pwd)"
else
  toolkit_root="$(cd "$script_dir/.." && pwd)"
fi

if [ -z "$target_dir" ]; then
  target_dir="$(pwd)/.workflow"
fi

level_file="$target_dir/.workflow-level"
target_rules="$target_dir/RULES.md"

if [ ! -f "$level_file" ]; then
  echo "Missing workflow marker: $level_file"
  exit 1
fi

level="$(tr -d '[:space:]' <"$level_file")"
case "$level" in
  l1|l2|l3) ;;
  *)
    echo "Invalid workflow level in $level_file: $level"
    exit 1
    ;;
esac

source_rules="$toolkit_root/templates/workflows/$level/RULES.md"
if [ ! -f "$source_rules" ]; then
  echo "Missing source rules: $source_rules"
  exit 1
fi

if [ ! -d "$target_dir" ]; then
  echo "Missing workflow directory: $target_dir"
  exit 1
fi

if [ "$dry_run" = true ]; then
  echo "Would sync:"
  echo "  Source: $source_rules"
  echo "  Target: $target_rules"
  exit 0
fi

if [ -f "$target_rules" ]; then
  backup="$target_rules.bak.$(date +%Y%m%d%H%M%S)"
  cp "$target_rules" "$backup"
  echo "Backed up existing rules to: $backup"
fi

cp "$source_rules" "$target_rules"

echo "Synced workflow rules."
echo "Level: $level"
echo "Source: $source_rules"
echo "Target: $target_rules"
