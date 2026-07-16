# Scripts Index

This file is the centralized index for scripts under `scripts/`.

## Usage Summary

| Script | Purpose | When to Use | Recommended |
|---|---|---|---|
| `preflight.sh` | Run local quality checks aligned with CI (`shell`, `markdown`, `gitleaks`). | Before commit/push to avoid CI red checks. | Yes |
| `check-rule-duplication.sh` | Verify tool-level global policies stay in `global-rules/00-global.md` and are not copied into L2/L3 `RULES.md`. | Before commit/PR, or in CI. | Yes |
| `check-workflow-drift.sh` | Verify workflow templates and level rules stay aligned (agent-context line, tasks fields, embedded guardrails, no tool-policy duplication in level rules). | Before commit/PR, or in CI. | Yes |
| `check-doc-links.sh` | Verify local markdown links in workflow/methodology/docs index files resolve to existing paths. | Before commit/PR, or in CI. | Yes |
| `install-global-rules.sh` | Sync repository `global-rules/*.md` into Claude rules directory, with timestamp backup of existing target files. | New machine setup or after rule updates. | Yes |
| `install-claude-codex.sh` | Bootstrap Claude Code install and generate `~/claude-model/bin/claude-codex` wrapper. | First-time setup only. | Conditional: only if you do not already manage `claude-codex` wrapper manually. |
| `install-wf-init.sh` | Install repo-local `wf-init.sh` and `wf-sync-rules.sh` commands, then write `AI_DEV_HOME` to the shell profile. | New machine setup, or after moving the `ai-dev` directory. | Yes |
| `wf-init.sh` | Repo-local workflow initializer: copy `templates/workflows/<level>` into target dir (default `$PWD/.workflow`), write workflow marker, create the named L2/L3 feature, and auto-create project-root `AGENTS.md` when target basename is `.workflow`. | Direct use (`bash scripts/wf-init.sh l2 --confirm <feature-name>`) or via installed `wf-init`. | Yes |
| `wf-sync-rules.sh` | Sync the latest `templates/workflows/<level>/RULES.md` into the current project's `.workflow/RULES.md`, backing up the old file. | When an existing project needs the latest workflow rules. | Yes |

## Current Machine Recommendation

On this machine, the command may already be installed at:

```bash
/Users/bigfish/claude-model/bin/wf-init
```

or simply:

```bash
wf-init
```

Run `install-wf-init.sh` again after moving this repository so `AI_DEV_HOME`
points to the current `ai-dev` directory.

## Quick Preflight

Run all local checks:

```bash
bash scripts/preflight.sh
```

Skip selected checks if needed:

```bash
bash scripts/preflight.sh --skip-gitleaks
```
