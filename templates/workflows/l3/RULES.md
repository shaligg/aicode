# Workflow Rules (L3)

Workflow mode: L3 System Design.

## Scope

- Use L3 for large, architecture-impacting changes.
- Keep project rules in this file as the single workflow rule entry.

## Required Artifacts Before Coding

1. `.workflow/docs/PRD.md` updated
2. `.workflow/docs/ARCHITECTURE.md` updated
3. `.workflow/features/*/design.md` created
4. `.workflow/features/*/tasks.md` created

## L3-Specific Execution Rules

- Confirm large-scope objective first.
- Keep task status in sync with completed work.
- If `Reference code paths` are provided, treat them as first search scope.

## Repository Layout

- Use current repository layout as source of truth.
- Do not force `src/`.
- Use actual file paths from current repository.

## Quality and Risk

- Ensure architecture and PRD are consistent before implementation.
- Track migration and rollback risks in design/tasks where needed.

## Design Generation

- When generating or updating `design.md`, check the raw request against the
  structured requirements, PRD, architecture, and design sections.
- Keep the `Requirements` section as WHAT only: gameplay rules, constraints,
  behavior-level acceptance criteria, and numerical field meanings. Put HOW in
  design sections; do not put function names, code paths, storage fields, or
  implementation formulas into `Requirements`.
- Report omissions, contradictions, ambiguous points, and repository mismatches
  before finalizing tasks.
- Do not silently resolve conflicts or invent missing requirements. Record only
  unresolved items as `TODO`.
- Do not add a permanent check-report section to `design.md`; put unresolved
  items into `Risks` or `Open Questions`.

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

- By default, implement only the next unfinished task.
- Complete one task per run, then stop.
- If the user explicitly requests "complete all tasks", implement tasks
  sequentially in order until all tasks are done or blocked.
- In complete-all mode, update task checkboxes continuously.
- Stop immediately on blocker or validation failure.

## Validation

- Default: complete one run of task execution, then perform unified validation.
- Unified validation includes applicable tests, static checks, and critical-path
  self-check.
- If validation fails, stop and report failing checks.
- Per-task validation is optional and used only if user explicitly requests it.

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
