#!/bin/sh
# Restore the OpenCode skills from the repo lockfile.
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)

command -v npx >/dev/null 2>&1 || {
  echo "npx is required. Run 'mise install', then re-run." >&2
  exit 1
}

mkdir -p "$HOME/.agents"
cp "$ROOT/skills-lock.json" "$HOME/.agents/.skill-lock.json"
npx -y skills@1.10.1 update -g -y

# Impeccable's docs hardcode a project-relative path; use the skill's own dir.
D="$HOME/.agents/skills/impeccable"
[ -d "$D" ] || exit 0
find "$D" -type f \( -name '*.md' -o -name '*.toml' \) | while IFS= read -r f; do
  sed -e 's|\.opencode/skills/impeccable/scripts|<skill-base-dir>/scripts|g' \
      -e 's|\.agents/skills/impeccable/scripts|<skill-base-dir>/scripts|g' \
      "$f" >"$f.tmp" && mv "$f.tmp" "$f"
done
