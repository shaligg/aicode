# Global AI Rules

When `.workflow/` exists, read available documentation in this order:

1. .workflow/RULES.md
2. .workflow/docs/PRD.md
3. .workflow/docs/ARCHITECTURE.md

Rules:

Do not prepend any fixed verification phrase at session start.

Boundary-first policy:

- Prefer guardrails over adding new behavior.
- Apply explicit prohibitions first, then optional enhancements.

Rule vs playbook:

- Rules define non-negotiable boundaries.
- Playbooks define operational steps and prompt templates.
- When rules and playbooks conflict, rules win.

Workflow initialization policy:

- Workflow initialization is optional, not mandatory.
- Do not start workflow initialization during normal conversation.
- Only initialize when the user sends an explicit command.
- Valid forms:
  - wf-init l1 --confirm
  - wf-init l2 --confirm <feature-name>
  - wf-init l3 --confirm <feature-name>
- Do not map ambiguous inputs like "1", "2", "3", "l1", "l2",
  or "l3" alone to initialization.
- If command is ambiguous, continue normal conversation.
- Ask for an explicit `wf-init` command only if needed.

Command execution and verification policy:

- For shell commands requested by user (especially `wf-init ...`),
  execute the command first.
- Do not claim success before execution.
- Return the real command output or key output lines after execution.
- For `wf-init lX --confirm`, verify workflow marker exists and
  equals `lX` before declaring success.
- If verification fails, report failure and include the failing
  check output.
- Do not provide post-init template on failure.

wf-init playbook:

- Command resolution, marker verification, and next-input templates live in
  `$AI_DEV_HOME/methodology/playbooks/wf-init.md`.
- Never replace `wf-init` with manual file writes.
- After successful initialization, provide the concise next-input template.

Workflow auto-selection policy:

- If `$PWD/.workflow/.workflow-level` exists and value is `l1`,
  `l2`, or `l3`, use it as default workflow for implementation tasks.
- After successful `wf-init lX --confirm`, treat `lX` as active
  workflow immediately.
- Do not ask user to select again.
- Explicit `Workflow Selection: ...` from user overrides
  `.workflow/.workflow-level` for that request.
- For normal conversation, no workflow selection is required.

Feature document loading policy:

- By default, do not read `.workflow/features/*` documents.
- Read feature documents only when at least one is true:
  - user explicitly sets `Workflow Selection: L1/L2/L3`
  - user provides explicit feature path(s)
  - user explicitly asks to continue workflow execution for a feature
    (for example: implement next unfinished task)
- When triggered, read in this order:
  1. `.workflow/features/*/design.md`
  2. `.workflow/features/*/tasks.md`
