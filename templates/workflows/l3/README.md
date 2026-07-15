# L3 System Design Template

For large, architecture-impacting changes.

Flow:

1. The first feature directory is created by:
   `wf-init l3 --confirm <feature-name>`
2. For additional feature docs, run:
   `bash .workflow/scripts/create-feature.sh <name>`
3. Update PRD.
4. Update architecture.
5. Create feature design.
6. Create tasks.
7. Default: one task per run; complete-all only on explicit user request.
