#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  wf-init l1 --confirm [--target target_dir]
  wf-init l2 --confirm <feature-name> [--target target_dir]
  wf-init l3 --confirm <feature-name> [--target target_dir]

Initializes repository with workflow template files.
Behavior is non-destructive: existing files are not overwritten.
Default target_dir is "$PWD/.workflow".
Writes/updates <target_dir>/.workflow-level.
If target_dir basename is ".workflow", creates project-root AGENTS.md
when missing (non-destructive).
For l2/l3, feature-name is required and creates the named feature directory
when it does not already exist.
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

if [ "$#" -eq 1 ] && { [ "$1" = "--help" ] || [ "$1" = "-h" ]; }; then
  usage
  exit 0
fi

if [ "$#" -lt 2 ]; then
  usage
  exit 1
fi

level="$1"
shift

confirm="false"
target_dir=""
feature_name=""
positional=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    --confirm)
      confirm="true"
      ;;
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
    --help|-h)
      usage
      exit 0
      ;;
    *)
      positional+=("$1")
      ;;
  esac
  shift
done

case "$level" in
  l1|l2|l3) ;;
  *)
    echo "Invalid workflow level: $level"
    usage
    exit 1
    ;;
esac

if [ "$confirm" != "true" ]; then
  echo "Missing required flag: --confirm"
  usage
  exit 1
fi

case "$level" in
  l1)
    if [ "${#positional[@]}" -gt 1 ]; then
      echo "Unexpected arguments: ${positional[*]}"
      usage
      exit 1
    fi
    if [ "${#positional[@]}" -eq 1 ]; then
      if [ -n "$target_dir" ]; then
        echo "Target directory specified twice"
        usage
        exit 1
      fi
      target_dir="${positional[0]}"
    fi
    ;;
  l2|l3)
    if [ "${#positional[@]}" -eq 0 ]; then
      echo "Missing required feature name for $level"
      usage
      exit 1
    fi
    if [ "${#positional[@]}" -gt 2 ]; then
      echo "Unexpected arguments: ${positional[*]:2}"
      usage
      exit 1
    fi
    feature_name="${positional[0]}"
    if [ "${#positional[@]}" -eq 2 ]; then
      if [ -n "$target_dir" ]; then
        echo "Target directory specified twice"
        usage
        exit 1
      fi
      target_dir="${positional[1]}"
    fi
    ;;
esac

script_dir="$(resolve_script_dir)"
if [ -n "${AI_DEV_HOME:-}" ]; then
  toolkit_root="$(cd "$AI_DEV_HOME" && pwd)"
else
  toolkit_root="$(cd "$script_dir/.." && pwd)"
fi
template_dir="$toolkit_root/templates/workflows/$level"
live_guardrails="$toolkit_root/templates/workflows/common/GUARDRAILS.md"
repo_dir="$(pwd)"

if [ -z "$target_dir" ]; then
  target_dir="$repo_dir/.workflow"
fi

if [ ! -d "$template_dir" ]; then
  echo "Missing template directory: $template_dir"
  exit 1
fi

if [ ! -f "$live_guardrails" ]; then
  echo "Missing live guardrails file: $live_guardrails"
  exit 1
fi

created=0
skipped=0
guardrails_status="not-applicable"
project_agents_status="not-applicable"
auto_feature_status="not-applicable"

slugify() {
  local s="$1"
  s="$(printf '%s' "$s" | tr '[:upper:]' '[:lower:]')"
  s="$(printf '%s' "$s" | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//; s/-{2,}/-/g')"
  printf '%s' "$s"
}

while IFS= read -r src; do
  rel="${src#"$template_dir"/}"
  dst="$target_dir/$rel"

  mkdir -p "$(dirname "$dst")"

  if [ -e "$dst" ]; then
    skipped=$((skipped + 1))
    continue
  fi

  cp "$src" "$dst"
  created=$((created + 1))
done < <(find "$template_dir" -type f)

printf '%s\n' "$level" > "$target_dir/.workflow-level"

guardrails_file="$target_dir/GUARDRAILS.md"
if [ -e "$guardrails_file" ]; then
  skipped=$((skipped + 1))
  guardrails_status="skipped-existing ($guardrails_file)"
else
  cat >"$guardrails_file" <<EOF
# Live Project Guardrails

Read and follow the live guardrails file:

$live_guardrails

If this file is inaccessible, stop and report it. Do not continue with stale or guessed rules.
EOF
  created=$((created + 1))
  guardrails_status="created ($guardrails_file -> $live_guardrails)"
fi

if [ "$(basename "$target_dir")" = ".workflow" ]; then
  project_root="$(cd "$target_dir/.." && pwd)"
  project_agents_file="$project_root/AGENTS.md"
  if [ -e "$project_agents_file" ]; then
    project_agents_status="skipped-existing ($project_agents_file)"
  else
    cat > "$project_agents_file" <<'EOF'
# Project Agent Entry

Before implementation, read and follow:

1. `.workflow/RULES.md`
2. `.workflow/GUARDRAILS.md`
3. `.workflow/docs/PRD.md`
4. `.workflow/docs/ARCHITECTURE.md`

Only when user explicitly triggers feature workflow execution,
then read:

5. `.workflow/features/*/design.md`
6. `.workflow/features/*/tasks.md`
EOF
    project_agents_status="created ($project_agents_file)"
  fi
fi

if [ "$level" = "l2" ] || [ "$level" = "l3" ]; then
  feature_root="$target_dir/features"
  feature_script="$target_dir/scripts/create-feature.sh"
  feature_slug="$(slugify "$feature_name")"

  if [ ! -d "$feature_root" ]; then
    auto_feature_status="skipped-missing-features-dir ($feature_root)"
  elif [ -z "$feature_slug" ]; then
    auto_feature_status="failed-invalid-feature-name ($feature_name)"
  elif find "$feature_root" -maxdepth 1 -type d -name "[0-9][0-9][0-9]-$feature_slug" | grep -q .; then
    auto_feature_status="skipped-existing-feature (name=$feature_slug)"
  elif [ -f "$feature_script" ]; then
    if bash "$feature_script" "$feature_name" >/dev/null 2>&1; then
      auto_feature_status="created (name=$feature_slug)"
    else
      auto_feature_status="failed ($feature_script)"
    fi
  else
    auto_feature_status="skipped-missing-script ($feature_script)"
  fi
fi

echo "Workflow initialized: $level"
echo "Target directory: $target_dir"
echo "Created files: $created"
echo "Skipped existing files: $skipped"
echo ".workflow-level updated to: $level (in $target_dir)"
echo "Guardrails pointer: $guardrails_status"
echo "Project AGENTS.md: $project_agents_status"
echo "Feature directory: $auto_feature_status"
