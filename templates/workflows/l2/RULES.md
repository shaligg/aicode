# Workflow Rules (L2 Default)

L2 is the default workflow for normal feature work.

## Scope

- This file defines L2-specific deltas.
- Shared project guardrails live in `.workflow/GUARDRAILS.md`.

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
- Add tests when task requires tests or behavior changes.
