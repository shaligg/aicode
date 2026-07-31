# Workflow Rules (L1)

Workflow mode: L1 Quick Task.

## Scope

- Implement only the requested small change.
- Keep scope tight and avoid unrelated refactors.
- Do not create feature `design.md` / `tasks.md` by default.

## Execution

- Confirm task scope briefly before coding.
- Add tests when behavior changes.
- Stop after completion and summarize risk.

## Repository Layout

- Use current repository layout as source of truth.
- Do not force `src/`.
- Use actual paths from current repository.

## Feature Preflight

- Before implementation, assess whether the request is clear, executable, and
  compatible with the current repository.
- If the request is missing, conflicting, incomplete, or blocked by repository
  mismatch, report the blocker first.
- Do not invent missing requirements or start editing code until blockers are
  resolved.

## Task Execution

- Implement only the requested task.
- Stop immediately on blocker or validation failure.

## Validation

- Complete the requested change, then perform unified validation.
- Unified validation includes applicable tests, static checks, and critical-path
  self-check.
- If validation fails, stop and report failing checks.

## Documentation Budget

- Keep explanations concise.
- Do not create extra process documents for L1 unless explicitly requested.

## Code Search

- Prefer targeted search via provided reference paths and `rg`.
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
