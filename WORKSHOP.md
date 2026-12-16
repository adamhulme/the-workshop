# Workshop shared instructions

This file is the runtime-neutral workshop canon. Runtime adapters (`CLAUDE.md`, `AGENTS.md`, and any future harness instructions) should point here and add only mechanics specific to their harness; they must not redefine these conventions.

## Compound engineering

Use **Plan → Work → Review → Compound**. After meaningful work or a reusable correction, leave the system easier to change correctly. Compounding does not imply writing a document: promote the lesson to the smallest existing authoritative place, prefer executable prevention for objective rules, and replace stale guidance.

### Knowledge placement

| Knowledge | Canonical home |
| --- | --- |
| Exact behaviour, constants, schemas, or mechanics | Source code, API contract, or migration |
| Enforceable invariant or recurring defect | Code and the narrowest useful test, lint, or CI check |
| Work status or deferred action | Issue tracker |
| Task-local plan, review detail, or tentative idea | Runtime plan state, PR, or chat |
| Durable decision, rationale, and outcome | Existing `docs/solutions/` entry |
| Reusable external evidence | Existing indexed `docs/research/` entry |
| Stable cross-project convention | This shared canon |
| Stable repository-specific constraint | Project rules / repository agent instructions |
| Undisposed finding when its canonical system is unavailable | Short-lived `todos/` intake |

Apply this order:

1. Encode an objective lesson in code, a test, lint, or automation when possible.
2. Otherwise update the smallest existing authority that future work will load.
3. Create a new artifact only when it has a distinct durable purpose and likely reuse beyond the current task.
4. Replace or remove stale active guidance. Git and the issue tracker retain history; active instructions and queues should describe current truth.
5. Cross-link canonical artifacts at real handoff boundaries. Do not create an artifact merely to complete the pipeline or make a graph denser.

## Artifact conventions

Detailed rules live in `core/workflows/artifact-conventions.md`. Canonical paths:

- `docs/research/` for reusable source material.
- `docs/brainstorms/` for durable ideation with genuine design uncertainty.
- `docs/plans/` for approved plans that must outlive the current thread.
- `docs/solutions/` for durable decision, execution, and outcome records.
- `docs/changelog.md` for release narrative.
- `todos/` for temporary intake awaiting disposition, never a historical backlog.

The research → brainstorm → plan → solution pipeline is optional. Enter at the lightest stage justified by uncertainty and persistence needs. **Routine single-PR features and bug fixes get no `docs/plans/` file and no `docs/solutions/` file** — the PR description and git history are the record. Create a plan only for multi-PR, cross-repo, or genuinely design-uncertain work; create a solution doc only for a durable architectural decision, non-obvious invariant, or incident lesson that future work would get wrong without reading it.

Use controlled lifecycle values:

- Plans: `draft`, `approved`, `in-progress`, `completed`, `superseded`, `cancelled`.
- Solutions: `decided`, `in-progress`, `outcome`.

`outcome` covers shipped and abandoned work; record the actual result in the Outcome section. The issue tracker remains canonical for whether follow-up work is active.

## Review findings

- Fix accepted findings in the current change when in scope, and add executable prevention when the defect class can recur.
- Put genuinely deferred actionable work in the issue tracker with enough context to execute.
- Keep resolved discussion in the PR, commits, tests, and issue tracker history; do not copy it into an active TODO ledger.
- Use `todos/` only when the issue tracker is unavailable or a finding awaits a user decision. Give each intake item an owner and next disposition, then remove it once routed.

## Context loading

Search before reading. Load only artifacts relevant to the current domain and task; do not sweep every workshop directory by default. Prefer references and file paths over pasted prose. Add a new skill only after a multi-step procedure has recurred and benefits from just-in-time loading.

## Runtime adapters

- Claude Code adapter: `commands/`, `agents/`, `hooks/`, `CLAUDE.md`, `.claude/` install targets.
- Codex adapter: `codex/skills/`, `codex/agents/`, `AGENTS.md`, `.codex/the-workshop/` install targets.
- Project-specific rules (optional split): `.codex/project-rules.md` loaded by thin `CLAUDE.md` and `AGENTS.md` adapters so repository constraints live in one place.
- Shared canon and workflows: this file and `core/`.

## Coding philosophy

This is the canonical text. Runtime adapters (`CLAUDE.md`, `AGENTS.md`, or `.codex/project-rules.md`) should point here or mirror it verbatim — keep them in sync when editing here.

- **Simplest fit wins.** Match the solution to current scope; no premature abstractions and no design for hypothetical futures.
- **Complexity is a ratcheted budget.** New or materially changed functions should have cyclomatic complexity at or below 10 unless a narrower repository rule is stricter. Existing violation counts may be baselined, but must not grow; reduce the baseline when touched code becomes simpler and do not worsen a baselined function. Do not game the metric by moving the same decisions into arbitrary helpers, wrappers, or dispatch layers that preserve the reader's mental load.
- **Readability over cleverness.** Names explain what; comments explain why.
- **Edit before adding.** Prefer improving an existing authority over creating a new file or layer.
- **Stay in scope.** One idea per change; route unrelated findings without bundling them.
- **Ask explicitly at meaningful decision points.** Use each runtime's structured-question mechanism rather than a trailing prose `(y/n)` prompt; do not add approval gates for routine, reversible implementation mechanics.
- **Validate real boundaries.** Avoid defensive machinery for impossible internal cases; validate user input and external boundaries, not internal callers.

## Handoff

Every implementation handoff states separately:

1. what was objectively verified;
2. what still requires human, visual, operational, or production validation;
3. the least-certain judgment in the result.

Run the repository's verification command and perform the compound check before shipping or handing off.

## Learned principles

Principles and prevention strategies extracted from shipped work, broadly reusable across runtimes. Runtime-specific lessons may remain in the corresponding adapter instructions instead.

- **Zero-dependency hooks.** Hook scripts that ship to arbitrary environments must parse with bash builtins only (`grep`/`sed`/parameter expansion). External tools (`jq`, `python`, `node`) may not exist on the target system. *(from docs/solutions/token-efficiency.md, 2026-05-07)*
- **Layered reduction beats single-mechanism.** Multiple complementary mechanisms at different activation costs (always-on directives, opt-in modes, automated enforcement) compound better than one aggressive approach. Each layer catches what the others miss. *(from docs/solutions/token-efficiency.md, 2026-05-07)*
- **Label every provider fallback.** When dispatching to an external model, use an explicit fallback ladder and identify which rung produced the output. Never silently replace a cross-model review with the current model; the audit trail is part of the result. *(from docs/solutions/codex-plugin-integration.md, 2026-07-12)*

<!-- Add new principles above this line. -->
