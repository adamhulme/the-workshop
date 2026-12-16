## Workshop conventions

> `WORKSHOP.md` holds the canonical cross-runtime doctrine (mirrored below so it auto-loads for Claude Code) and `core/` holds the portable per-workflow contracts. This file remains the Claude Code adapter: keep Claude-specific mechanics here, and when editing shared doctrine, update `WORKSHOP.md` first.

This project uses [the workshop's](https://github.com/adamhulme/the-workshop) folder convention and **Plan → Work → Review → Compound** loop:

- `docs/research/` — reusable source material (interviews, context, prior art). Use `/research`.
- `docs/brainstorms/` — durable ideation for genuine design uncertainty. Use `/brainstorm`.
- `docs/plans/` — approved plans that must outlive the current thread (`draft`, `approved`, `in-progress`, `completed`, `superseded`, `cancelled`). Use `/plan`.
- `docs/solutions/` — durable decision, execution, and outcome records (`decided`, `in-progress`, `outcome`). Use `/solution`.
- `docs/changelog.md` — synthesised release narrative. Use `/changelog`.
- `todos/` — short-lived intake awaiting disposition, never a historical backlog. Use `/triage`.
- Close meaningful work with `/compound-engineering` to promote lessons into code/tests or the smallest existing authority and prune stale guidance.

**Lean doc bar.** Routine single-PR features and bug fixes get no `docs/plans/` file and no `docs/solutions/` file — the PR description and git history are the record. Create a plan only for multi-PR, cross-repo, or genuinely design-uncertain work; create a solution doc only for a durable architectural decision, non-obvious invariant, or incident lesson that future work would get wrong without reading it.

## Coding philosophy

Mirrors the canonical text in `WORKSHOP.md` so it loads automatically for Claude Code — keep both in sync when editing either.

The workshop ships opinionated tools, written in opinionated style. When writing or reviewing code in this repo:

- **Simplest fit wins.** Solutions match the scope. If three lines work, don't write thirty. No premature abstractions, no design for hypothetical futures. Three similar lines beat a clever generaliser.
- **Complexity is a ratcheted budget.** New or materially changed functions should have cyclomatic complexity at or below 10 unless a narrower repository rule is stricter. Existing violation counts may be baselined, but must not grow; reduce the baseline when touched code becomes simpler and do not worsen a baselined function. Do not game the metric by moving the same decisions into arbitrary helpers, wrappers, or dispatch layers that preserve the reader's mental load.
- **Readability over cleverness.** Names should make comments unnecessary. Comments are for **why** — hidden constraints, non-obvious decisions, surprising behaviour. Not for what the code does; well-named identifiers already say that. Don't reference the current task or commit ("added for the X flow") — that belongs in the PR description and rots over time.
- **Edit before adding.** Prefer modifying existing files over creating new ones. New files only when an existing one truly doesn't fit. Skills live as single Markdown files for a reason.
- **Stay in scope.** A bug fix is a bug fix; a new skill is a new skill. Don't bundle drive-by refactors. One idea per change. Route unrelated findings to the issue tracker (or temporary `todos/` intake) and move on.
- **Decision points use `AskUserQuestion`.** Trailing prose `(y/n)` prompts get buried under whatever the model just wrote. Surface gates as structured questions; users can type custom answers via the auto-provided "Other" option. Do not add approval gates for routine, reversible implementation mechanics.
- **Validate real boundaries.** No defensive error handling for cases that can't happen. No backwards-compat shims for code nothing depends on. Trust internal callers and framework guarantees; only validate at real boundaries (user input, external APIs).

## Handoff

Every implementation handoff states separately:

1. what was objectively verified;
2. what still requires human, visual, operational, or production validation;
3. the least-certain judgment in the result.

## Token efficiency

These directives reduce context window consumption without losing technical accuracy. Use `/grunt` to activate full terse mode.

- **Reference, don't paste.** Never quote code blocks back in responses — reference by `path:line` instead. The user has the file open; redundant quoting wastes context tokens.
- **Grep before you read.** Before reading an entire file, grep for the target symbol or pattern first, then read only the relevant line range with `offset`/`limit`. A 2000-line full read costs ~8K tokens; a 50-line targeted read costs ~200.
- **Trim tool output.** When running shell commands, pipe through `head`, `tail`, or `grep` to keep only what's needed. Prefer `git log --oneline` over `git log`, `find ... | head -20` over unbounded `find`.

## Learned principles

Mirrors `WORKSHOP.md`'s Learned principles — keep both in sync. Each links to its source solution. `/solution` and `/compound-engineering` prompt for extraction when a durable lesson emerges.

- **Zero-dependency hooks.** Hook scripts that ship to arbitrary environments must parse with bash builtins only (`grep`/`sed`/parameter expansion). External tools (`jq`, `python`, `node`) may not exist on the target system. *(from docs/solutions/token-efficiency.md, 2026-05-07)*
- **Layered reduction beats single-mechanism.** Multiple complementary mechanisms at different activation costs (always-on directives, opt-in modes, automated enforcement) compound better than one aggressive approach. Each layer catches what the others miss. *(from docs/solutions/token-efficiency.md, 2026-05-07)*
- **Label every provider fallback.** When dispatching to an external model, use an explicit fallback ladder and identify which rung produced the output. Never silently replace a cross-model review with the current model; the audit trail is part of the result. *(from docs/solutions/codex-plugin-integration.md, 2026-07-12)*

<!-- Add new principles above this line. -->
