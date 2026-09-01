# Workflow Rules (L2 Default)

L2 is the default workflow for normal feature work.

## Scope

- Use L2 for normal feature development.
- Keep project rules in this file as the single workflow rule entry.

## L2-Specific Execution Rules

- Task sizing target: each task modifies <= 4 files.
- Task sizing target: each task <= 400 lines of code.
- If a task exceeds target, split first; if cannot split, add a one-line reason in `tasks.md`.
- Keep task checkboxes in sync with completed work.
- If `Reference code paths` are provided, treat them as first search scope.

## Repository Layout

- Use current repository layout as source of truth.
- Do not force `src/` if project uses other directories.
- Use real file paths from current repository.

## Quality

- Follow project architecture.
- Keep changes small, simple, and readable.
- Follow the L2 testing phase policy below; do not force one test file per
  implementation task.

## Design Generation

- When generating or updating `design.md`, check the raw request against the
  structured requirements and design sections.
- Keep the `Requirements` section as WHAT only: gameplay rules, constraints,
  behavior-level acceptance criteria, and numerical field meanings. Put HOW in
  design sections; do not put function names, code paths, storage fields, or
  implementation formulas into `Requirements`.
- Report omissions, contradictions, ambiguous points, and repository mismatches
  before finalizing tasks.
- Do not silently resolve conflicts or invent missing requirements. Record only
  unresolved items as `TODO`.
- Put unresolved items into `Constraints` or `Open Questions`; keep `design.md`
  as the current final plan.

## Feature Preflight

- Before implementation, assess whether the request, design requirements, and
  tasks are consistent, executable, and compatible with the current repository.
- If requirements or documents are missing, conflicting, incomplete, or blocked
  by repository mismatch, report the blocker first.
- Do not invent missing requirements or start editing code until blockers are
  resolved.
- Do not invent requirements not defined in project PRD, architecture, or
  feature design.
- `Raw Input` means original product/planning text, possibly rough or
  unstructured.
- If a feature design contains `Raw Input`, extract only supported requirements
  into structured sections before writing tasks. Keep uncertainty as `TODO` and
  do not turn assumptions into facts.

## Task Execution

- By default, implement only the next unfinished task: a task is an
  independently verifiable logical delivery unit, not a chat turn or patch
  batch.
- Complete one task per run, then stop.
- Keep `tasks.md` as the final executable plan without change history:
  same-scope fixes and omissions revise the existing entry; append only for
  independent scope, business/risk boundary, or post-delivery defects.
- If the user explicitly requests "complete all tasks", implement tasks
  sequentially in order until all tasks are done or blocked.
- In complete-all mode, update task checkboxes continuously.
- Stop immediately on blocker or validation failure.

## Validation

- During core implementation tasks, run lightweight validation only: import
  checks, syntax checks, and minimal invocation/smoke checks.
- After core implementation is complete, create or update one unified unit-test
  task from the actual implementation, covering business behavior boundaries.
- After the unified unit-test task is complete, run full regression.
- High-risk logic is an exception: rewards, idempotency, data migration, and
  similar critical behavior may receive focused tests immediately during
  implementation.
- If validation fails, stop and report failing checks.
- Do not require one test file per task.

## Documentation Budget

- Keep `design.md` and `tasks.md` concise.
- Do not hard-fail on document length.
- If content is long, output executable content first, then provide a compact
  summary of key decisions, boundaries, and acceptance criteria.

## Code Search

- Prefer targeted search via `Reference code paths` and `rg`.
- Avoid full-repo `find -exec` scans unless user explicitly requests broad
  scanning.

## Data Compatibility

- New feature development does not consider old data compatibility by default.
  Do not add migration or compatibility logic for historical data that does not
  exist. If development or testing needs it, reset related local/test data.
- For changes to already released features, configurations, fields, or behavior,
  assess historical persisted data compatibility, migration, and risk.
- Do not clean production or real user data unless explicitly authorized.

## Numerical Configuration Ownership

- Do not modify numerical-design-owned code or configuration, including
  probability or weight tables, reward values, scoring parameters, and tuning
  algorithms.
- If numerical code or configuration is missing or incomplete, report the exact
  omission and its impact only. Do not guess values, copy nearby configuration,
  or implement the missing numerical change.
- Leave the affected task pending for the numerical-design owner.

## Code Comments

- Add comments for critical code paths, business rules, edge cases,
  non-obvious decisions, state transitions, and failure handling.
- Avoid trivial comments that only restate what the code already says.

## Remote Safety

Remote servers are read-only by default. Do not edit files or restart services
unless explicitly requested.
