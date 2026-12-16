# Runtime compatibility matrix

| Workflow | Current file | Class | Codex strategy |
|----------|--------------|-------|----------------|
| Init workshop | `commands/init-workshop.md` | adapter-required | Keep artifact rules shared; add Codex installer/instructions adapter. |
| Compound engineering | `commands/compound-engineering.md` | portable | Share compound check and placement rules; write Codex skill directly from core spec. |
| Plan | `commands/plan.md` | adapter-required | Share plan contract; Codex uses native planning/checkpoints. |
| Solution | `commands/solution.md` | portable | Share lifecycle; write Codex skill directly from core spec. |
| Research | `commands/research.md` | adapter-required | Share artifact format; map connectors per runtime. |
| Sanitise | `commands/sanitise.md` | adapter-required | Generalize denylist path, then add runtime wrapper. |
| Brainstorm | `commands/brainstorm.md` | portable | Codex skill can use same four-lens contract. |
| Triage | `commands/triage.md` | adapter-required | Share inbox ranking; map issue-tracker/PR connectors per runtime. |
| Changelog | `commands/changelog.md` | portable | Codex skill can use same git/PR synthesis contract. |
| Plan eng review | `commands/plan-eng-review.md` | adapter-required | Share review criteria; Codex should not use Codex as outside voice by default. |
| Plan design review | `commands/plan-design-review.md` | adapter-required | Share scoring dimensions; map variants/subtasks per runtime. |
| Review PR | `commands/review-pr.md` | native-rewrite | Build Codex-native reviewer orchestration. |
| Browse | `commands/browse.md` | adapter-required | Share safety and artifact rules; map browser tools/storage per runtime. |
| Auto do | `commands/auto-do.md` | native-rewrite | Build Codex-native autonomous runner. |
| Grunt | `commands/grunt.md` | adapter-required | Re-express as runtime-specific response style toggle. |
