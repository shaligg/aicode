# Global AI Rules

When working in a repository read documentation in this order:

1. .workflow/RULES.md
2. .workflow/GUARDRAILS.md
3. .workflow/docs/PRD.md
4. .workflow/docs/ARCHITECTURE.md

Rules:

Do not prepend any fixed verification phrase at session start.

Boundary-first policy:

- Prefer guardrails over adding new behavior.
- Apply explicit prohibitions first, then optional enhancements.

Rule vs skill:

- Rules define non-negotiable boundaries.
- Skill docs define operational playbooks and prompt templates.
- When rules and skills conflict, rules win.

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

wf-init operational details:

- Detailed command resolution and marker verification steps live in:
  - `methodology/skills/wf-init-skill.md`
- Keep this boundary in rules:
  - never replace `wf-init` with manual file writes.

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

Post-init prompt templates:

- Template generation details live in:
  - `methodology/skills/post-init-template-skill.md`
- Rule boundary:
  - after successful init, provide concise next-step template immediately.
