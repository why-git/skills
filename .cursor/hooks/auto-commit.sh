#!/bin/bash
# Commit a dirty worktree when the agent stops.
# Cursor runs project hooks from the repository root.
# Do not print a followup_message; that would start another turn and loop.

cat >/dev/null

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi

if [[ -z "$(git status --porcelain)" ]]; then
  exit 0
fi

git add -A -- .

while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  base="${path##*/}"
  case "$base" in
    .env | .env.* | *.pem | *.key | credentials.json | credentials.*.json | id_rsa | id_ed25519 | *.p12 | *.pfx | *secret* | *credential*)
      git reset -q -- "$path" || true
      ;;
  esac
done < <(git diff --cached --name-only)

if git diff --cached --quiet; then
  exit 0
fi

git commit -m "chore: auto-commit agent changes ($(date '+%Y-%m-%d %H:%M'))" >&2 || true
exit 0
