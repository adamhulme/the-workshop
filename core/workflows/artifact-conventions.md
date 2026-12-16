# Artifact conventions

Portability: `portable`

## Purpose

Preserve durable context without turning the repository into an append-only record of routine work. The goal is future retrieval and enforcement, not the number of artifacts produced.

## Placement hierarchy

1. Put exact behaviour and schemas in code, API contracts, or migrations.
2. Put objective invariants in code plus the narrowest useful test, lint, hook, or CI check.
3. Put active work and deferred actions in the issue tracker.
4. Keep task-local plans, review details, and tentative ideas in runtime state, PRs, or chat.
5. Update an existing solution, research entry, or instruction file when it is already the authority.
6. Create a new artifact only for distinct context that must outlive the thread and is likely to be reused.

## Canonical paths

- `docs/research/` — reusable source material and non-obvious evidence.
- `docs/research/interviews/` — structured interview or observation notes.
- `docs/research/context/` — durable product, market, technical, or external context.
- `docs/brainstorms/` — durable ideation for genuine design uncertainty.
- `docs/plans/` — approved implementation plans that must outlive the thread.
- `docs/solutions/` — durable decision, execution, and outcome records.
- `docs/changelog.md` — release narrative synthesized from merged work.
- `todos/` — temporary intake awaiting issue-tracker routing or a user decision.

## Persistence test

Persist only when at least one condition holds:

- context must survive a handoff, deferral, operational gate, or later session;
- the work contains a durable decision or meaningful non-obvious evidence;
- future work would otherwise have to rediscover a reusable pattern;
- a user explicitly requested the artifact.

Routine single-PR features and bug fixes completed and verified in the current thread do not need a plan, solution, or research document — the PR description and git history are the record. A new document must have a purpose not served by an existing authority.

## Lifecycle and retention

- Plan statuses: `draft`, `approved`, `in-progress`, `completed`, `superseded`, `cancelled`.
- Solution statuses: `decided`, `in-progress`, `outcome`.
- Use frontmatter for lifecycle metadata and keep it machine-readable; explanatory prose belongs in the document body.
- Replace stale active guidance instead of appending corrections. Git preserves prior states.
- Remove resolved TODO intake after disposition. The issue tracker, PRs, commits, tests, and solution outcomes preserve the useful record.
- Cross-link only canonical artifacts that actually informed or hand off to one another.
- Runtime adapters point to this workflow rather than redefining it.
