---
description: Set up the workshop's folder convention, shared project rules split, and verification script in a project, asking before each addition
---

Bootstrap a project to use the workshop's lean compounding layout: `docs/research/`, `docs/brainstorms/`, `docs/plans/`, `docs/solutions/`, `docs/changelog.md`, `todos/TODOS.md`, an optional `.codex/project-rules.md` split loaded by thin `CLAUDE.md` and `AGENTS.md` adapters, and `scripts/verify-workshop.sh`.

User arguments: $ARGUMENTS

## Steps

1. **Confirm git context.** Run `git rev-parse --show-toplevel` to find the repo root. If not in a git repo, respond: "Not in a git repository — /init-workshop bootstraps a project layout, which needs a repo root." Stop here. All subsequent paths are relative to the repo root.

2. **Ask before creating the docs subtree.** Prompt: `Create docs/research/{interviews,context}/, docs/brainstorms/, docs/plans/, docs/solutions/? (y/n)`. On `y`, run `mkdir -p` for each. Skip silently for any that already exist.

3. **Ask before creating `todos/TODOS.md`.** Prompt: `Create todos/TODOS.md for temporary intake awaiting disposition? (y/n)`. On `y`, `mkdir -p todos` and if `todos/TODOS.md` does not exist, create it with `# Active TODO intake` and a one-line note that resolved items belong in git/PRs/issue tracker rather than this file.

4. **Ask before creating `docs/changelog.md`.** Prompt: `Create docs/changelog.md (used by /changelog)? (y/n)`. On `y`, ensure the parent `docs/` directory exists first (`mkdir -p docs`) — this matters when the user declined the docs subtree in step 2 but still wants a changelog. Then write the file with a single line: `# Changelog`. If it already exists, skip silently.

5. **Choose instruction layout (project-rules split vs standalone `CLAUDE.md`).**
   Ask whether the project uses multiple agent harnesses (Claude Code + Codex) and wants the **project-rules split pattern**:
   - **Recommended for multi-runtime repos:** put repository-specific constraints once in `.codex/project-rules.md`, keep shared workshop canon in `.codex/the-workshop/WORKSHOP.md` (when installed with `--project --codex` / `--both`), and keep `CLAUDE.md` and `AGENTS.md` as thin runtime adapters that load both files instead of duplicating rules.
   - **Standalone Claude-only repos:** append the `## Workshop conventions` block directly to `CLAUDE.md`.

   **If the user chooses the project-rules split:**
   - If `.codex/project-rules.md` does not exist, create `.codex/project-rules.md` with a concise skeleton (`# Project rules` — repo commands, architectural boundaries, testing/verification rules, and learned invariants).
   - For both `CLAUDE.md` and `AGENTS.md`, ask before creating or updating. Each thin adapter should point to:
     1. `.codex/the-workshop/WORKSHOP.md` (if present, else note where shared workshop canon lives)
     2. `.codex/project-rules.md`
     and add only mechanics specific to that runtime harness.

   **If the user chooses standalone `CLAUDE.md`:**
   - If `CLAUDE.md` does not exist: prompt `No CLAUDE.md found — create one with the workshop conventions section? (y/n)`.
   - If `CLAUDE.md` exists and already contains a `## Workshop conventions` heading: prompt `CLAUDE.md already has a workshop section — overwrite it, skip, or append a dated note? (o/s/a)`.
   - Otherwise: prompt `Append a 'Workshop conventions' section to CLAUDE.md? (y/n)`.
   - On confirmation, write this section verbatim:

   ```markdown
   ## Workshop conventions

   This project uses [the workshop's](https://github.com/adamhulme/the-workshop) folder convention and **Plan → Work → Review → Compound** loop:

   - `docs/research/` — reusable source material (interviews, context, prior art). Use `/research`.
   - `docs/brainstorms/` — durable ideation for genuine design uncertainty. Use `/brainstorm`.
   - `docs/plans/` — approved plans that must outlive the current thread (`draft`, `approved`, `in-progress`, `completed`, `superseded`, `cancelled`). Use `/plan`.
   - `docs/solutions/` — durable decision, execution, and outcome records (`decided`, `in-progress`, `outcome`). Use `/solution`.
   - `docs/changelog.md` — synthesised release narrative. Use `/changelog`.
   - `todos/TODOS.md` — short-lived intake awaiting issue-tracker routing or a user decision, never a historical backlog. Use `/triage`.
   - Close meaningful work with `/compound-engineering`.

   Routine single-PR features and bug fixes get no `docs/plans/` file and no `docs/solutions/` file — the PR description and git history are the record.

   ## Learned principles

   Principles and prevention strategies extracted from shipped work. Each links to its source solution.

   <!-- Add new principles above this line. -->
   ```

6. **Ask before installing `scripts/verify-workshop.sh`.** Locate `templates/verify-workshop.sh` from `.claude/templates/verify-workshop.sh`, `~/.claude/templates/verify-workshop.sh`, `.codex/the-workshop/templates/verify-workshop.sh`, or `~/.codex/the-workshop/templates/verify-workshop.sh`. If found and `scripts/verify-workshop.sh` does not already exist, prompt: `Copy verify-workshop.sh to scripts/verify-workshop.sh to validate artifact statuses, TODO intake, and relative links? (y/n)`. On `y`, run `mkdir -p scripts`, copy the template, and `chmod +x scripts/verify-workshop.sh`.

7. **Report.** Print a summary of what was created, what was skipped, and the suggested next step: "Run `./scripts/verify-workshop.sh` (if installed), then try `/plan <task>` for non-trivial design work or `/compound-engineering` when closing a task."

## Degradations

- **Not in a git repo** → step 1 abort.
- **Instruction file unwritable (permission denied, etc)** → skip step 5 with a warning, finish the rest.
- **Template `verify-workshop.sh` not found in install paths** → skip step 6 with a note pointing to `templates/verify-workshop.sh` in the workshop repository.
- **User answers `n` to everything** → step 7 still runs, reports zero additions.
