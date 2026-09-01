# wf-init Playbook

Use this playbook when the user explicitly requests workflow initialization.

## Execute and Verify

1. Resolve `wf-init` from `PATH`; fallback to
   `~/claude-model/bin/wf-init`.
2. Execute the requested command:
   - L1: `wf-init l1 --confirm`
   - L2/L3: `wf-init lX --confirm <feature-name>`
   - Add `--target <target-dir>` only when the user provides a target.
3. Never emulate initialization with manual file writes.
4. Verify the marker:
   - Default: `$PWD/.workflow/.workflow-level`
   - Explicit target: `<target-dir>/.workflow-level`
5. Report real command output and stop on execution or verification failure.

## Next Input

After successful initialization, provide one concise, language-matched template.

### L1

- Task: `<small change>`

### L2

- Reason: `<why this is feature work>`
- Task: `<feature objective>`
- Acceptance criteria: `<1-3 behavior checks>`
- Reference code paths: `<directories or files>`
- Raw requirements: `<product or planning text>`

### L3

- Reason: `<why this is system-level work>`
- Goal: `<system objective>`
- Scope and constraints: `<key boundaries>`
