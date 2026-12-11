#!/bin/sh
# Install OpenCode skills from the sources pinned in ../skills.txt.
# Re-running skips skills that are already installed.
# shortcut: skills removed from skills.txt stay on disk; run
# `npx skills remove -g -s <name>` when that matters.
set -eu

CLI=skills@1.10.1
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
DEST="$HOME/.agents/skills"

command -v npx >/dev/null 2>&1 || {
  echo "npx is required. Run 'mise install' (or install Node), then re-run." >&2
  exit 1
}

echo "==> Installing skills into $DEST"
while read -r src rest; do
  case "$src" in ''|\#*) continue ;; esac
  set -- -g -a opencode --copy -y -q
  for name in $rest; do set -- "$@" -s "$name"; done
  echo "  $src"
  npx -y "$CLI" add "$src" "$@" </dev/null
done <"$ROOT/skills.txt"

# Impeccable's docs hardcode a project path; point them at the skill's own dir.
if [ -d "$DEST/impeccable" ]; then
  find "$DEST/impeccable" -type f \( -name '*.md' -o -name '*.toml' \) | while IFS= read -r f; do
    sed -e 's|\.opencode/skills/impeccable/scripts|<skill-base-dir>/scripts|g' \
      -e 's|\.agents/skills/impeccable/scripts|<skill-base-dir>/scripts|g' \
      "$f" >"$f.tmp" && mv "$f.tmp" "$f"
  done
  chmod +x "$DEST/impeccable/scripts/impeccable"
fi

echo "==> $(find "$DEST" -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ') skills in $DEST"
