#!/usr/bin/env bash
# Generic workshop verification script template.
# Copy to scripts/verify-workshop.sh in a project using the-workshop.
#
# Usage:
#   ./scripts/verify-workshop.sh            # validate current changes and workshop structure
#   ./scripts/verify-workshop.sh <base-ref> # validate artifacts changed since <base-ref>

set -u

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "error: run verify-workshop.sh inside a git repository" >&2
  exit 1
}

cd "$repo_root" || exit 1

errors=0
checked_artifacts=0
checked_files=$'\n'

fail() {
  echo "error: $*" >&2
  errors=$((errors + 1))
}

require_file() {
  if [[ ! -f "$1" ]]; then
    fail "missing required file: $1"
  fi
}

# Pure-bash YAML frontmatter status reader (zero external forks).
frontmatter_status() {
  local line first=1
  while IFS= read -r line; do
    line=${line%$'\r'}
    if ((first)); then
      [[ "$line" == "---" ]] || return 0
      first=0
      continue
    fi
    [[ "$line" == "---" ]] && return 0
    if [[ "$line" == status:* ]]; then
      line=${line#status:}
      line=${line#"${line%%[![:space:]]*}"}
      line=${line%"${line##*[![:space:]]}"}
      printf '%s\n' "$line"
      return 0
    fi
  done < "$1"
}

status_allowed() {
  local kind=$1
  local status=$2

  case "$kind:$status" in
    plan:draft|plan:approved|plan:in-progress|plan:completed|plan:superseded|plan:cancelled)
      return 0
      ;;
    solution:decided|solution:in-progress|solution:outcome)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

check_artifact() {
  local file=$1
  local kind=
  local status=

  [[ -f "$file" ]] || return

  if [[ "$checked_files" == *$'\n'"$file"$'\n'* ]]; then
    return
  fi

  case "$file" in
    docs/plans/*.md) kind=plan ;;
    docs/solutions/*.md) kind=solution ;;
    *) return ;;
  esac

  checked_files="${checked_files}${file}"$'\n'
  checked_artifacts=$((checked_artifacts + 1))
  status=$(frontmatter_status "$file")
  if [[ -z "$status" ]]; then
    fail "$file has no frontmatter status"
  elif ! status_allowed "$kind" "$status"; then
    fail "$file has non-canonical $kind status: $status"
  fi
}

check_relative_links() {
  local file=$1
  local file_dir=
  local match=
  local target=

  [[ -f "$file" ]] || return
  case "$file" in *.md) ;; *) return ;; esac

  file_dir=$(dirname "$file")
  while IFS= read -r match; do
    target=${match#*](}
    target=${target%)}
    target=${target#<}
    target=${target%>}
    target=${target%%#*}
    target=${target%%[[:space:]]*}

    case "$target" in
      ""|\#*|/*|*://*|mailto:*|app://*) continue ;;
    esac

    if [[ ! -e "$file_dir/$target" ]]; then
      fail "$file links to missing relative target: $target"
    fi
  done < <(grep -oE '\]\(<[^>]+>\)|\]\([^)]+\)' "$file" 2>/dev/null || true)
}

changed_files() {
  local base_ref=${1:-}
  local has_head=0

  if git rev-parse --verify --quiet HEAD >/dev/null; then
    has_head=1
  fi

  if [[ "$has_head" -eq 1 && -n "$base_ref" ]] && git rev-parse --verify --quiet "$base_ref^{commit}" >/dev/null; then
    git diff --name-only --diff-filter=ACMR "$base_ref" HEAD
    git diff --name-only --diff-filter=ACMR HEAD
    git diff --cached --name-only --diff-filter=ACMR
    git ls-files --others --exclude-standard
  elif [[ "$has_head" -eq 1 ]]; then
    git diff --name-only --diff-filter=ACMR HEAD
    git diff --cached --name-only --diff-filter=ACMR
    git ls-files --others --exclude-standard

    if git diff --quiet HEAD && git diff --cached --quiet &&
       [[ -z $(git ls-files --others --exclude-standard) ]]; then
      git diff-tree --no-commit-id --name-only -r HEAD
    fi
  else
    git diff --cached --name-only --diff-filter=ACMR
    git ls-files --others --exclude-standard
  fi
}

# Validate project-scoped workshop installation and adapter pointers when present.
if [[ -f .codex/the-workshop/WORKSHOP.md ]]; then
  for required_file in \
    .codex/the-workshop/WORKSHOP.md \
    .codex/the-workshop/core/workflows/artifact-conventions.md \
    .codex/the-workshop/core/workflows/compound-engineering.md \
    .codex/the-workshop/core/workflows/solution.md; do
    require_file "$required_file"
  done

  if [[ -f AGENTS.md ]] && ! grep -qF '.codex/the-workshop/WORKSHOP.md' AGENTS.md; then
    fail "AGENTS.md must point to .codex/the-workshop/WORKSHOP.md"
  fi

  if [[ -f CLAUDE.md ]] && ! grep -qF '.codex/the-workshop/WORKSHOP.md' CLAUDE.md; then
    fail "CLAUDE.md must point to .codex/the-workshop/WORKSHOP.md"
  fi
fi

# Validate optional project-rules split pointers when present.
if [[ -f .codex/project-rules.md ]]; then
  if [[ -f AGENTS.md ]] && ! grep -qF '.codex/project-rules.md' AGENTS.md; then
    fail "AGENTS.md must point to .codex/project-rules.md"
  fi

  if [[ -f CLAUDE.md ]] && ! grep -qF '.codex/project-rules.md' CLAUDE.md; then
    fail "CLAUDE.md must point to .codex/project-rules.md"
  fi
fi

# Validate active TODO intake stays small and free of resolved checklists.
if [[ -f todos/TODOS.md ]]; then
  todo_lines=$(wc -l < todos/TODOS.md)
  todo_lines=${todo_lines//[[:space:]]/}
  if ((todo_lines >= 200)); then
    fail "todos/TODOS.md is $todo_lines lines; active intake must stay under 200"
  fi

  if grep -qE '^[[:space:]]*- \[[xX]\]' todos/TODOS.md; then
    fail "resolved checklist entries do not belong in todos/TODOS.md"
  fi
fi

# Validate all existing solutions plus all changed plans/solutions and links.
if [[ -d docs/solutions ]]; then
  for solution_file in docs/solutions/*.md; do
    [[ -f "$solution_file" ]] || continue
    check_artifact "$solution_file"
  done
fi

while IFS= read -r file; do
  [[ -n "$file" ]] || continue
  check_artifact "$file"
  check_relative_links "$file"
done < <(changed_files "${1:-}" | LC_ALL=C sort -u)

# Whitespace checks across tracked diffs (ignoring submodule dirt) and untracked text files.
whitespace_errors=0
if [[ -n ${1:-} ]] && git rev-parse --verify --quiet "${1}^{commit}" >/dev/null &&
   git rev-parse --verify --quiet HEAD >/dev/null; then
  git diff --check --ignore-submodules=all "${1}" HEAD || whitespace_errors=1
fi
git diff --check --ignore-submodules=all || whitespace_errors=1
git diff --cached --check --ignore-submodules=all || whitespace_errors=1

while IFS= read -r file; do
  [[ -f "$file" ]] || continue
  case "$file" in
    *.md|*.sh|*.py|*.yml|*.yaml|*.json|*.txt) ;;
    *) continue ;;
  esac
  # -I skips binary files even if a file carries a text extension.
  if grep -InE '[[:blank:]]$' "$file"; then
    whitespace_errors=1
  fi
done < <(git ls-files --others --exclude-standard)

if ((whitespace_errors > 0)); then
  fail "changed files contain whitespace errors"
fi

if ((errors > 0)); then
  echo "workshop verification failed: $errors error(s), $checked_artifacts artifact(s) checked" >&2
  exit 1
fi

echo "workshop verification passed: canonical structure valid, $checked_artifacts artifact(s) checked"
