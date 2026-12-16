---
description: Close meaningful work by promoting lessons into executable prevention or the smallest authoritative home, routing deferred work to your issue tracker, pruning stale guidance, and reporting verification and uncertainty
argument-hint: [optional scope or slug]
---

Shared contract: `core/workflows/compound-engineering.md`
Placement rules: `core/workflows/artifact-conventions.md`

Close meaningful work — or process a reusable correction — so the next task is easier to get right. Compounding does not imply writing a document: promote the lesson to the smallest authoritative and, where possible, executable home.

User arguments: $ARGUMENTS

## Steps

1. **Identify what changed and what surprised the work.** Review the diff, recent commits, review findings, or correction in `$ARGUMENTS`. Note any reusable lesson, defect class, or stale instruction exposed by the work.

2. **Prefer executable prevention first.** If the lesson is objective and enforceable, put it in code plus the narrowest useful test, lint rule, hook, or CI check instead of prose.

3. **Place remaining durable knowledge in the smallest existing authority:**
   - Exact behaviour, constants, or schemas → source code, API contract, or migration.
   - Work status or deferred action → your issue tracker.
   - Task-local plan, review detail, or tentative idea → runtime plan state, PR, or chat.
   - Durable decision, rationale, and outcome → existing `docs/solutions/` entry.
   - Reusable external evidence → existing indexed `docs/research/` entry.
   - Stable cross-project convention → `WORKSHOP.md`.
   - Stable repository-specific constraint → `.codex/project-rules.md`, `CLAUDE.md`, or `AGENTS.md`.

4. **Apply the persistence test before creating a new doc.** Routine single-PR features and bug fixes get no `docs/plans/` file and no `docs/solutions/` file — the PR description and git history are the record. Create a new artifact only when context must survive a handoff or deferral, captures a durable architectural decision or non-obvious invariant, prevents future rediscovery, or was explicitly requested.

5. **Route deferred work and prune stale surfaces.**
   - Move genuinely deferred actionable work to your issue tracker with enough context to execute.
   - Keep `todos/` strictly as short-lived intake when the issue tracker is unavailable or a user decision is pending; give each item an owner and next disposition, and delete resolved entries.
   - Replace stale active guidance in place rather than appending corrections.
   - Cross-link canonical artifacts only at real handoff boundaries.

6. **Apply shipping transitions (when work ships).**
   - Transition a warranted `docs/solutions/<slug>.md` from `in-progress` to `outcome`, recording what actually happened (including abandonment or deviations).
   - Mark a warranted `docs/plans/<slug>.md` as `completed`, `superseded`, or `cancelled`.
   - Update the corresponding issue-tracker item with commits and delivery state.
   - Confirm via `AskUserQuestion` before adding a new learned principle to shared instructions (`WORKSHOP.md`, `CLAUDE.md`, or `.codex/project-rules.md`).

7. **Verify.** Run the repository's verification commands (tests, linters, and `./scripts/verify-workshop.sh` when present).

8. **Handoff.** Report separately:
   1. **Objectively verified** — exact checks/tests run and their results.
   2. **Human / operational validation owed** — visual, manual, deployment, or production checks still needed.
   3. **Least-certain judgment** — the highest-uncertainty call or assumption in the result.

## Degradations

- **No issue tracker configured** → record deferred work in `todos/TODOS.md` with owner and next disposition, and flag that it should be routed once the tracker is available.
- **No `scripts/verify-workshop.sh`** → run the project's test and lint commands; mention `templates/verify-workshop.sh` if workshop structure checks would help.
- **No reusable lesson found** → state explicitly that nothing warranted promotion and skip doc creation.
