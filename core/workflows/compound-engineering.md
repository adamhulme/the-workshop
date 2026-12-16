# Compound engineering workflow

Portability: `portable`

## Purpose

Close meaningful work by promoting lessons into the smallest authoritative and, where possible, executable home while keeping active knowledge surfaces current.

## Compound check

1. Identify what changed, what surprised the work, and any reusable correction.
2. Encode objective prevention in code, the narrowest useful test, lint, hook, or CI check.
3. Otherwise update the smallest existing authority from the knowledge-placement hierarchy in `artifact-conventions.md`.
4. Create a new solution or research artifact only when the persistence test is met. Do not create documents merely because a feature or review occurred.
5. Route deferred actionable work to the issue tracker. Use `todos/` only as temporary intake when the issue tracker is unavailable or a user decision is pending.
6. Replace stale active guidance and remove disposed TODO intake; rely on git, PRs, and the issue tracker for history.
7. Cross-link only the canonical artifacts needed for a real handoff.
8. Run repository verification (tests, linters, and `scripts/verify-workshop.sh` when present).

## Shipping

When work ships:

- transition a warranted solution from `in-progress` to `outcome` and record what actually happened, including abandonment or deviations;
- mark a warranted plan `completed`, `superseded`, or `cancelled` as evidence supports;
- update and transition the corresponding issue-tracker item with commits and delivery state;
- remove or route related TODO intake;
- update shared canon (`WORKSHOP.md`) or project instructions only for a stable convention future work must load.

## Handoff

Report objective verification, remaining human or operational validation, and the least-certain judgment as separate statements.
