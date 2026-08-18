#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

require_file() {
  local file="$1"
  if [ ! -f "$file" ]; then
    echo "Missing required file: $file"
    failures=$((failures + 1))
  fi
}

contains_text() {
  local file="$1"
  local pattern="$2"
  if command -v rg >/dev/null 2>&1; then
    rg -qF "$pattern" "$file"
  else
    grep -qF "$pattern" "$file"
  fi
}

require_contains() {
  local file="$1"
  local pattern="$2"
  if ! contains_text "$file" "$pattern"; then
    echo "Missing expected text in $file"
    echo "Expected: $pattern"
    failures=$((failures + 1))
  fi
}

forbid_contains() {
  local file="$1"
  local pattern="$2"
  if contains_text "$file" "$pattern"; then
    echo "Found forbidden text in $file"
    echo "Forbidden: $pattern"
    failures=$((failures + 1))
  fi
}

check_level_rules() {
  local level="$1"
  local rules_file="$REPO_ROOT/templates/workflows/$level/RULES.md"
  local expected_delta=""

  if [ "$level" = "l2" ]; then
    expected_delta="Use L2 for normal feature development."
  else
    expected_delta="Use L3 for large, architecture-impacting changes."
  fi

  require_contains "$rules_file" "$expected_delta"
  require_contains "$rules_file" "## Feature Preflight"
  require_contains "$rules_file" "## Design Generation"
  require_contains "$rules_file" "Keep the \`Requirements\` section as WHAT only"
  require_contains "$rules_file" "do not put function names, code paths, storage fields"
  require_contains "$rules_file" "## Task Execution"
  require_contains "$rules_file" "## Validation"
  require_contains "$rules_file" "## Documentation Budget"
  require_contains "$rules_file" "## Code Search"
  require_contains "$rules_file" "## Data Compatibility"
  require_contains "$rules_file" "## Numerical Configuration Ownership"
  require_contains "$rules_file" "## Code Comments"
  require_contains "$rules_file" "## Remote Safety"

  if [ "$level" = "l2" ]; then
    require_contains "$rules_file" "lightweight validation only"
    require_contains "$rules_file" "import"
    require_contains "$rules_file" "syntax"
    require_contains "$rules_file" "minimal invocation"
    require_contains "$rules_file" "unified unit-test task"
    require_contains "$rules_file" "business behavior boundaries"
    require_contains "$rules_file" "full regression"
    require_contains "$rules_file" "rewards, idempotency, data migration"
    require_contains "$rules_file" "Do not require one test file per task."
    require_contains "$rules_file" 'Keep `tasks.md` as the final executable plan'
    require_contains "$rules_file" "do not append a new task for"
    require_contains "$rules_file" "new scope, new business boundary, independent"
    require_contains "$rules_file" "defects found after regression"
  fi

  while IFS= read -r forbidden; do
    if [ -n "$forbidden" ]; then
      forbid_contains "$rules_file" "$forbidden"
    fi
  done <<'EOF'
Workflow initialization policy:
Command execution and verification policy:
Workflow auto-selection policy:
Validation policy (default round-based):
Documentation budget policy (soft constraint):
Code search policy:
EOF
}

check_l1_rules() {
  local rules_file="$REPO_ROOT/templates/workflows/l1/RULES.md"
  require_file "$rules_file"
  require_contains "$rules_file" "# Workflow Rules (L1)"
  require_contains "$rules_file" "Workflow mode: L1 Quick Task."
  require_contains "$rules_file" "## Feature Preflight"
  require_contains "$rules_file" "## Task Execution"
  require_contains "$rules_file" "## Validation"
  require_contains "$rules_file" "## Documentation Budget"
  require_contains "$rules_file" "## Code Search"
  require_contains "$rules_file" "## Data Compatibility"
  require_contains "$rules_file" "## Numerical Configuration Ownership"
  require_contains "$rules_file" "## Code Comments"
  require_contains "$rules_file" "## Remote Safety"
}

check_templates() {
  local l2_design="$REPO_ROOT/templates/workflows/l2/features/_template/design.md"
  local l3_design="$REPO_ROOT/templates/workflows/l3/features/_template/design.md"
  local l2_tasks="$REPO_ROOT/templates/workflows/l2/features/_template/tasks.md"
  local l3_tasks="$REPO_ROOT/templates/workflows/l3/features/_template/tasks.md"
  local agent_context_line="Read and follow: .workflow/RULES.md, .workflow/docs/ARCHITECTURE.md."

  require_contains "$l2_design" "$agent_context_line"
  require_contains "$l3_design" "$agent_context_line"
  require_contains "$l2_design" "Keep this section as WHAT only"
  require_contains "$l3_design" "Keep this section as WHAT only"

  require_contains "$l2_tasks" "files:"
  require_contains "$l2_tasks" 'Follow `.workflow/RULES.md`.'
  require_contains "$l2_tasks" "tests:"
  require_contains "$l3_tasks" "files:"
  require_contains "$l3_tasks" 'Follow `.workflow/RULES.md`.'
  require_contains "$l3_tasks" "tests:"
}

check_wf_init_contract() {
  local wf_init_file="$REPO_ROOT/scripts/wf-init.sh"
  require_contains "$wf_init_file" "Project AGENTS.md"
  require_contains "$wf_init_file" ".workflow/docs/PRD.md"
  require_contains "$wf_init_file" ".workflow/docs/ARCHITECTURE.md"
  require_contains "$wf_init_file" "Only when user explicitly triggers feature workflow execution"
  require_contains "$wf_init_file" ".workflow/features/*/design.md"
  require_contains "$wf_init_file" ".workflow/features/*/tasks.md"
}

check_wf_sync_rules_contract() {
  local wf_sync_file="$REPO_ROOT/scripts/wf-sync-rules.sh"
  require_file "$wf_sync_file"
  require_contains "$wf_sync_file" ".workflow-level"
  require_contains "$wf_sync_file" 'templates/workflows/$level/RULES.md'
  require_contains "$wf_sync_file" 'backup="$target_rules.bak.$(date +%Y%m%d%H%M%S)"'
  require_contains "$wf_sync_file" "Only RULES.md is updated"
}

check_required_layout() {
  require_file "$REPO_ROOT/templates/workflows/l1/README.md"
  require_file "$REPO_ROOT/templates/workflows/l1/RULES.md"
  require_file "$REPO_ROOT/templates/workflows/l2/README.md"
  require_file "$REPO_ROOT/templates/workflows/l3/README.md"

  require_file "$REPO_ROOT/templates/workflows/l2/docs/PRD.md"
  require_file "$REPO_ROOT/templates/workflows/l2/docs/ARCHITECTURE.md"
  require_file "$REPO_ROOT/templates/workflows/l3/docs/PRD.md"
  require_file "$REPO_ROOT/templates/workflows/l3/docs/ARCHITECTURE.md"

  require_file "$REPO_ROOT/templates/workflows/l2/features/_template/design.md"
  require_file "$REPO_ROOT/templates/workflows/l2/features/_template/tasks.md"
  require_file "$REPO_ROOT/templates/workflows/l3/features/_template/design.md"
  require_file "$REPO_ROOT/templates/workflows/l3/features/_template/tasks.md"

  require_file "$REPO_ROOT/templates/workflows/l2/scripts/create-feature.sh"
  require_file "$REPO_ROOT/templates/workflows/l3/scripts/create-feature.sh"
  require_file "$REPO_ROOT/scripts/wf-sync-rules.sh"
}

check_l1_rules
check_level_rules "l2"
check_level_rules "l3"
check_templates
check_wf_init_contract
check_wf_sync_rules_contract
check_required_layout

if [ "$failures" -ne 0 ]; then
  echo "Workflow drift check failed with $failures issue(s)."
  exit 1
fi

echo "Workflow drift check passed."
