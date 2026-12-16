# the-workshop

> My personal touch on Compound Engineering — shared workshop conventions plus lean Claude Code and Codex adapters so every meaningful task leaves the system easier to change correctly.

## What this is

An opinionated, harness-aware playbook for [Compound Engineering](https://every.to/guides/compound-engineering) (**Plan → Work → Review → Compound**). Durable doctrine lives once in runtime-neutral [`WORKSHOP.md`](WORKSHOP.md) and [`core/`](core/), with Claude Code adapters in `commands/`, `agents/`, and `hooks/`, Codex adapters in `codex/skills/` and `codex/agents/`, and reusable helper scripts in `templates/`.

Compounding does not mean writing a document for every pull request. Routine single-PR features and bug fixes get no `docs/plans/` file and no `docs/solutions/` file — the PR description and git history are the record. Lessons are promoted to code, tests, linters, or the smallest existing authority first; new docs are written only when they have durable reuse beyond the current thread.

## What this isn't

- A lowest-common-denominator prompt dump. The core doctrine is shared, but each runtime keeps native adapters instead of pretending Claude and Codex have identical mechanics.
- An exhaustive framework. It ships what's lived-in and prunes ceremony that doesn't earn its keep.
- A community project. It's a personal canon. Fork freely.

## Install

Clone the repo and run the installer:

```bash
git clone https://github.com/adamhulme/the-workshop.git
cd the-workshop
./install.sh                         # Claude user scope → ~/.claude/{commands,agents,hooks,templates}/
./install.sh --project               # Claude project scope → ./.claude/{commands,agents,hooks,templates}/
./install.sh --with-codex-plugin     # Claude user scope + OpenAI's Codex companion plugin
./install.sh --project --with-codex-plugin # project-scoped Claude tools + plugin
./install.sh --codex                 # Codex user scope → ~/.codex/the-workshop/
./install.sh --project --codex       # Codex project scope → ./.codex/the-workshop/
./install.sh --both                  # install both runtime adapters
```

Requires `bash` and `git`. On Windows, run from Git Bash or WSL. `--with-codex-plugin` additionally requires the `claude` CLI; the plugin itself requires Node.js 18.18+ and a local Codex login. Restart Claude Code after installing the Claude adapter — commands appear in your `/` autocomplete; agents become dispatchable via the Agent tool. After the plugin install, run `/reload-plugins` and `/codex:setup`. Point Codex sessions at the installed `WORKSHOP.md`, `skills/`, `agents/`, and `core/` directories for the Codex adapter.

`install.sh` writes a manifest (`.workshop-manifest`) and a version file (`.workshop-version`) into each runtime install target so that `update.sh` can later diff cleanly against upstream and prune files that runtime adapter has removed.

`--with-codex-plugin` is an explicit trust decision: it registers the official `openai/codex-plugin-cc` marketplace and tracks its latest published plugin version rather than pinning a commit. The installer verifies the marketplace source before installing or updating. To remove the external state later, use the same scope you installed with:

```bash
claude plugin uninstall codex@openai-codex --scope user      # or: project
claude plugin marketplace remove openai-codex --scope user   # or: project
```

Reverting this repository does not uninstall an already-registered Claude plugin or marketplace.

## Runtime support model

| Layer | Path | Purpose | Runtime coupling |
|-------|------|---------|------------------|
| Shared canon | [`core/`](core/) and [`WORKSHOP.md`](WORKSHOP.md) | Compounding rules, artifact conventions, workflow contracts, and reviewer rubrics | Runtime-neutral |
| Claude adapter | [`commands/`](commands/), [`agents/`](agents/), [`hooks/`](hooks/), [`CLAUDE.md`](CLAUDE.md) | Claude Code slash commands, agent frontmatter, hooks, and `.claude` install layout | Claude-native |
| Codex adapter | [`codex/skills/`](codex/skills/), [`codex/agents/`](codex/agents/) | Codex-friendly task playbooks and reviewer roles derived from the shared canon | Codex-native |
| Project templates | [`templates/`](templates/) | Copy-ready helper scripts such as `templates/verify-workshop.sh` | Shell-portable |

The migration strategy is deliberately hybrid: shared ideas live once in `core/` and `WORKSHOP.md`, while orchestration-heavy workflows get native Claude and Codex adapters. Avoid adding new cross-runtime doctrine directly to `commands/` or `codex/`; put it in `core/` or `WORKSHOP.md` first, then adapt it.

## Project-rules split pattern

When a project uses more than one agent harness (Claude Code + Codex), keep three layers cleanly separated so rules never drift across `CLAUDE.md` and `AGENTS.md`:

```text
project/
├── .codex/
│   ├── the-workshop/WORKSHOP.md   # shared cross-project canon (installed via --project --codex / --both)
│   └── project-rules.md           # repository-specific rules, boundaries, commands, invariants
├── CLAUDE.md                      # thin Claude Code adapter → points at WORKSHOP.md + project-rules.md
├── AGENTS.md                      # thin Codex adapter → points at WORKSHOP.md + project-rules.md
└── scripts/
    └── verify-workshop.sh         # copied from templates/verify-workshop.sh
```

- **`WORKSHOP.md`** owns cross-project doctrine (knowledge placement, lean doc bar, controlled statuses, complexity budget, structured handoff).
- **`.codex/project-rules.md`** owns repository-specific engineering rules, verification commands, feature-flag/deploy guardrails, and repo invariants — written once.
- **`CLAUDE.md` and `AGENTS.md`** stay thin adapters that load both shared files and add only harness-specific mechanics (tool hints, hook config, slash-command entry points).
- **`scripts/verify-workshop.sh`** enforces the structure mechanically in local runs and CI (controlled plan/solution frontmatter statuses, `todos/TODOS.md` < 200 lines and no resolved `- [x]` checkboxes, relative markdown links, adapter pointers, and whitespace with `--ignore-submodules=all` and binary-file skipping).

`/init-workshop` offers this split interactively and copies `templates/verify-workshop.sh` into `scripts/verify-workshop.sh`.

## Optional integrations

The workshop runs without any of these. Each one unlocks a specific capability — the affected skills degrade gracefully (with a one-line note) when the integration isn't present.

| Integration | What unlocks | Used by |
|-------------|--------------|---------|
| [**OpenAI Codex plugin for Claude Code**](https://github.com/openai/codex-plugin-cc) | Native `/codex:*` commands, background jobs, session transfer, and a managed Codex rescue agent. Install with `./install.sh --with-codex-plugin`. | Preferred Codex path for `/plan-eng-review`, `/plan-design-review`, `/review-pr`, and `/auto-do` |
| [**Codex CLI**](https://github.com/openai/codex) on `PATH` | Direct cross-model fallback when the Claude plugin is not installed. | `/plan-eng-review`, `/plan-design-review`, `/review-pr`, `/auto-do` |
| [**Atlassian MCP**](https://www.atlassian.com/platform/remote-mcp-server) (or another issue-tracker MCP) | Pull tickets/pages directly into research and sweep your assigned queue. Skills prompt for paste-in fallback if missing. | `/research`, `/triage` |
| **`gh` CLI** authenticated | Read PR titles/bodies and unresolved review threads on the current branch. Skills skip the relevant pass if missing. | `/triage` (PR-comment sweep), `/changelog` (PR enrichment), `/review-pr`, `/auto-do` |
| [**Playwright CLI / MCP**](https://github.com/microsoft/playwright-mcp) | Drive a visible browser to verify changes or walk a user flow. Without it, `/browse` prints a setup snippet and exits. | `/browse` (headed sessions, `--setup` for credential storage state) |

None are hard dependencies. For Claude-side Codex work, the workshop prefers the official plugin's `codex:codex-rescue` agent, then the direct Codex CLI, then a clearly labelled Claude `general-purpose` fallback. Plugin setup/auth failures are surfaced instead of silently changing models. Codex adapter files map the same workflow intent onto whatever connectors are available in a Codex session.

## Starter guide — your first run

A short tour of the compounding loop in a project you actually work on. Enter at the lightest stage justified by uncertainty — routine single-PR changes don't need a plan or solution doc.

### 1. Bootstrap the layout

In a Claude Code session, in the project root:

```
/init-workshop
```

Asks before each addition. Creates `docs/research/{interviews,context}/`, `docs/brainstorms/`, `docs/plans/`, `docs/solutions/`, `docs/changelog.md`, and `todos/TODOS.md`, optionally sets up the `.codex/project-rules.md` split with thin `CLAUDE.md` and `AGENTS.md` adapters, and copies `templates/verify-workshop.sh` to `scripts/verify-workshop.sh`.

### 2. Capture reusable context (when it will be reused)

Pull in a real input — a ticket, a doc URL, a file, or pasted notes when prompted:

```
/research PROJ-1234
/research https://example.com/article
/research                    # empty → paste text inline
```

Lands at `docs/research/context/<slug>.md` (or `interviews/<participant-slug>.md` with `--type=interview`) as structured `### Insight:` blocks.

### 3. Plan non-trivial work

For multi-PR, cross-repo, or genuinely design-uncertain work:

```
/plan Add a queue-depth metric to the worker dashboard
```

Drafts a plan in plan-mode-like behaviour, asks clarifying questions, persists to `docs/plans/<slug>.md` on approval (`status: approved`), and back-links relevant `docs/research/` files. Pair with `/plan-eng-review` or `/plan-design-review` before writing code.

### 4. Capture durable decisions and close the loop

For a durable architectural decision, non-obvious invariant, or incident lesson:

```
/solution queue-depth-metric
```

Walks one file through controlled stages: `decided` → `in-progress` → `outcome`.

When finishing or shipping any meaningful task — whether or not it warranted a doc — run:

```
/compound-engineering
```

Promotes objective lessons into tests/lint/CI, updates the smallest existing authority, routes deferred work to your issue tracker, removes resolved TODO intake, runs `./scripts/verify-workshop.sh`, and produces a structured handoff (objectively verified / human validation owed / least-certain judgment).

### 5. Synthesise release narrative

After PRs have merged into `main`:

```
/changelog
```

Reads recent merges from `git log`, enriches each with PR bodies (via `gh`) and any matching `docs/plans/<slug>.md`, and writes a release-shaped narrative under a dated heading in `docs/changelog.md`.

### Where to go next

- **Stuck on what to do next?** `/triage` sweeps `todos/`, unresolved PR review threads on the current branch, and (if configured) your issue-tracker queue, ranking the top three moves.
- **Thorny multi-perspective decision?** `/brainstorm <topic>` runs four fixed lenses (user, ops, scope, risk) grounded in `docs/research/` and surfaces tensions explicitly.
- **About to flip a private repo public?** `/sanitise` runs a denylist + LLM pass for client/internal references, auto-fixes known matches, prompts on novel ones, and audits the run.
- **Reviewing a PR?** `/review-pr <n>` runs Codex and reviewer agents in parallel, addresses must-fix items in one auto-pushed fix-up commit, and runs one Codex re-review. Hard cap at 2 rounds.
- **Verifying a UI flow in a real browser?** `/browse <url> <scenario>` drives a headed browser, captures screenshots, and records the session under `docs/research/interviews/<slug>.md`. Use `/browse --setup <login-url>` once for auth-gated apps.
- **Running a known-shape task end-to-end?** `/auto-do <task>` chains `/plan` → `/plan-eng-review` (and `/plan-design-review` when UI scope is touched) → implementation → `/solution` → PR creation → `/browse` (when applicable) → `/review-pr` with a logged auto-decision policy. Never merges.
- **Cutting output tokens in interactive sessions?** `/grunt` toggles terse output mode.

The agents (`code-archaeologist`, `decision-distiller`, `pr-reviewer`, `security-reviewer`, `performance-reviewer`, `compound-reviewer`) are dispatchable via the Agent tool whenever you want a focused independent pass.

## Updating

Pull the latest skills with `update.sh`:

```bash
./update.sh                # auto-detects user vs project from the manifest
./update.sh --user
./update.sh --project
./update.sh --with-codex-plugin # also install/update the Claude Code Codex plugin
```

Or via curl-pipe-bash from anywhere:

```bash
curl -fsSL https://raw.githubusercontent.com/adamhulme/the-workshop/main/update.sh | bash
```

What it does:

- **Always shallow-clones the latest `main` from origin** into a temp dir before installing — even when run from a local clone. A stale checkout never reinstalls itself. (If you want to install from a local checkout, run `install.sh` directly.)
- Overwrites installed skill files (silent overwrite — if you've edited a skill locally, fork it before updating).
- Diffs the previous manifest against the new one and **prunes** any file that was installed by an earlier release but is no longer shipped. Manifest entries are validated against the expected shape for the runtime being updated — `commands/*.md`/`agents/*.md`/`hooks/*.sh`/`templates/*.{sh,md}` for Claude, `skills/**/*.md`/`agents/**/*.md`/`core/**/*.md`/`templates/*.{sh,md}`/`WORKSHOP.md` for Codex — before any `rm`, rejecting `.`/`..` path segments and symlink escapes so a tampered manifest cannot delete files outside the install target. Files the workshop never installed are left alone.
- Reports the version transition (`Update complete: 0.4.0 → 0.5.0 (user scope, claude).`).

See [CHANGELOG.md](CHANGELOG.md) for what changed in each release. The current version is in [VERSION](VERSION).

## The folder convention

Adopt this layout in any project where you want the workshop's discipline:

```text
project/
├── CLAUDE.md                 # thin Claude adapter (or standalone instructions)
├── AGENTS.md                 # thin Codex adapter (optional multi-runtime split)
├── .codex/
│   ├── project-rules.md      # shared repo-specific rules (optional split)
│   └── the-workshop/         # project-scoped Codex + shared canon install
├── scripts/
│   └── verify-workshop.sh    # copied from templates/verify-workshop.sh
├── docs/                     # durable artifacts only, sorted by type
│   ├── research/             # reusable source material
│   │   ├── interviews/       # structured interview or browser-session notes
│   │   └── context/          # product, market, technical context
│   ├── brainstorms/          # durable ideation for genuine design uncertainty
│   ├── plans/                # multi-PR / cross-repo / uncertain plans
│   ├── solutions/            # durable decisions, invariants, incident lessons
│   └── changelog.md          # /changelog output
└── todos/
    └── TODOS.md              # short-lived intake (<200 lines, no resolved - [x])
```

**Controlled lifecycle values:**

- `docs/plans/*.md`: `draft`, `approved`, `in-progress`, `completed`, `superseded`, `cancelled`
- `docs/solutions/*.md`: `decided`, `in-progress`, `outcome`

**The lean doc bar.** Routine single-PR features and bug fixes get no `docs/plans/` file and no `docs/solutions/` file — the PR description and git history are the record. Enter the research → brainstorm → plan → solution pipeline at the lightest stage justified by uncertainty and persistence needs.

## Recommended formats

### Customer interviews → `docs/research/interviews/<participant-id>.md`

Long-form interview transcripts get converted (manually, or via [`/research`](commands/research.md)) into a structured AI-friendly format:

````markdown
---
participant: Marketing Manager, B2B SaaS
date: 2026-01-15
focus: Dashboard usage patterns
---

## Key Insights

### Insight: Morning dashboard ritual
**Quote**: "First thing every morning, I check for red flags."
**Implication**: Dashboard needs to surface problems quickly.
**Confidence**: 4/5 participants
````

Why this shape: future skills (synthesis, brainstorming) can scan many interviews and pull structured `### Insight:` blocks without parsing prose. Frontmatter makes filtering by participant or focus area trivial.

## Claude skills shipped

| Command | What it does |
|---------|--------------|
| [`/init-workshop`](commands/init-workshop.md) | Set up the workshop's folder convention, optional `.codex/project-rules.md` split, and `scripts/verify-workshop.sh`, asking before each addition. |
| [`/compound-engineering`](commands/compound-engineering.md) | Close meaningful work: promote objective lessons to code/tests/lint, update the smallest existing authority, route deferred work to the issue tracker, prune stale guidance, and emit a structured handoff. |
| [`/plan`](commands/plan.md) | Develop a plan in plan-mode-like behaviour, then persist approved multi-PR or uncertain plans to `docs/plans/<slug>.md` with frontmatter and back-links. |
| [`/plan-eng-review`](commands/plan-eng-review.md) | Engineering-manager-mode plan critique covering scope, architecture, code quality, tests, and performance — with an optional independent Codex second opinion through the official plugin or CLI fallback. |
| [`/plan-design-review`](commands/plan-design-review.md) | Designer's-eye plan critique scoring eight design dimensions 0–10, surfacing gaps and AI-slop patterns — with an optional adversarial Codex outside voice through the official plugin or CLI fallback. |
| [`/solution`](commands/solution.md) | Capture or advance a durable solution doc through `decided` → `in-progress` → `outcome`. One file per piece of work, status tracked in frontmatter. |
| [`/research`](commands/research.md) | Pull reusable source material from an issue tracker, docs URL, file, or pasted text into structured `### Insight:` blocks under `docs/research/`. |
| [`/brainstorm`](commands/brainstorm.md) | Multi-perspective ideation across four fixed lenses (user, ops, scope, risk). Pulls relevant `docs/research/` files first; surfaces tensions explicitly. |
| [`/review-pr`](commands/review-pr.md) | Bounded 2-round PR review loop. Codex (official plugin preferred, CLI fallback) and reviewer agents run in parallel, fix-ups auto-push, findings post to the PR. Hard cap at 2 rounds. |
| [`/browse`](commands/browse.md) | Drive a visible browser to verify a UI change or walk a flow; capture screenshots and structured notes under `docs/research/interviews/`. `--setup` persists auth storage state. |
| [`/triage`](commands/triage.md) | Sweep `todos/`, unresolved PR comments, and (if configured) your issue-tracker queue. Categorise, rank by leverage, surface the top three moves. |
| [`/changelog`](commands/changelog.md) | Synthesise an engaging changelog from recent merges to `main`. Writes to `docs/changelog.md`. |
| [`/sanitise`](commands/sanitise.md) | Pre-publish gate. Hybrid denylist + LLM scan for client/internal references; auto-fixes known matches, prompts on novel ones, audits to `docs/solutions/`. |
| [`/grunt`](commands/grunt.md) | Toggle terse output mode to cut ~60–80% of output tokens while preserving technical accuracy. |
| [`/auto-do`](commands/auto-do.md) | Autonomous single-task runner chaining `/plan` → `/plan-eng-review` (+ `/plan-design-review` when UI is touched) → implementation → `/solution` → PR creation → `/browse` → `/review-pr` with a logged auto-decision policy. Never merges. |

## Claude agents shipped

| Agent | What it does |
|-------|--------------|
| [`code-archaeologist`](agents/code-archaeologist.md) | Read-only investigator tracing where a feature or symbol is defined, called, depended on, and what caveats exist. |
| [`decision-distiller`](agents/decision-distiller.md) | Distils multi-thread discussion (PR threads, notes, tickets, transcripts) into cited ADR-shaped markdown with preserved dissent. |
| [`pr-reviewer`](agents/pr-reviewer.md) | Independent diff reviewer using a fixed five-dimension rubric (correctness, scope drift, test coverage, risk-to-revert, follow-up cleanup). |
| [`security-reviewer`](agents/security-reviewer.md) | Focused security diff reviewer for auth, injection, secrets, path traversal, crypto, and dependency risk. |
| [`performance-reviewer`](agents/performance-reviewer.md) | Focused performance diff reviewer for queries, caching, algorithmic complexity, memory, and render/API hot paths. |
| [`compound-reviewer`](agents/compound-reviewer.md) | Compounding diff reviewer checking whether meaningful work closes the learning loop without unnecessary doc bloat. |

## Codex adapter shipped

| Codex path | What it adapts |
|------------|----------------|
| [`codex/skills/compound-engineering.md`](codex/skills/compound-engineering.md) | Compound check, placement hierarchy, stale-guidance pruning, and structured handoff. |
| [`codex/skills/plan.md`](codex/skills/plan.md) | Runtime-neutral planning without Claude plan-mode or `AskUserQuestion` mechanics. |
| [`codex/skills/solution.md`](codex/skills/solution.md) | Solution lifecycle capture under `docs/solutions/`. |
| [`codex/skills/research.md`](codex/skills/research.md) | Structured research notes with Codex-available connectors or paste fallback. |
| [`codex/skills/review-pr.md`](codex/skills/review-pr.md) | Codex-native PR review using the shared rubrics. |
| [`codex/skills/auto-do.md`](codex/skills/auto-do.md) | Codex-native autonomous task runner contract. |
| [`codex/skills/browser-verification.md`](codex/skills/browser-verification.md) | Codex-native visible-browser verification and research capture. |
| [`codex/skills/brainstorm.md`](codex/skills/brainstorm.md) | Four-lens ideation, grounded in `docs/research/`. |
| [`codex/skills/changelog.md`](codex/skills/changelog.md) | Changelog synthesis from recent merges. |
| [`codex/skills/sanitise.md`](codex/skills/sanitise.md) | Pre-publish denylist + LLM scan for client/internal references. |
| [`codex/skills/triage.md`](codex/skills/triage.md) | Inbox sweep (`todos/`, PR comments, issue tracker) ranked by leverage. |
| [`codex/agents/`](codex/agents/) | Codex reviewer and investigator roles backed by `core/rubrics/`. |

## Compatibility matrix

See [`core/workflows/compatibility-matrix.md`](core/workflows/compatibility-matrix.md) for the per-workflow migration class: `portable`, `adapter-required`, or `native-rewrite`.

## Credit and departure

The seed comes from Every's [Compound Engineering guide](https://every.to/guides/compound-engineering). What's kept:

- Every meaningful task should leave the system easier to change correctly.
- The system gets better over time because lessons compound into tests, code, and tight authorities.
- Engineering is partly building your own tools — not just shipping features.

What's different here:

- **Executable prevention beats doc bloat.** Objective rules belong in tests, linters, and verification scripts — not prose. Routine PRs leave zero ceremony docs.
- **Harness-opinionated, not harness-confused.** Shared doctrine is runtime-neutral, while Claude and Codex keep native adapters for their different execution models.
- **Inputs get equal treatment.** A dedicated `docs/research/` subtree for reusable source material — interviews, product context — with a structured format.
- **Ships as runnable code.** Every recommendation maps to a file you can install and verify.

## License

MIT. See [LICENSE](LICENSE).
