# L2 Feature Task Template

Default workflow for feature development.

Flow:

1. The first feature directory is created by:
   `wf-init l2 --confirm <feature-name>`
2. For additional feature docs, run:
   `bash .workflow/scripts/create-feature.sh <name>`
3. Fill `design.md` Requirements section (`Raw Input` optional).
4. Complete design sections in `design.md`.
5. Create `tasks.md`.
6. Default: implement next unfinished task.
7. Explicit user request can switch to complete-all mode.
