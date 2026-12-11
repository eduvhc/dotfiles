#!/bin/sh
# Idempotent machine setup (cloud-init style). Re-running skips finished steps.
set -eu

say() { printf '\n==> %s\n' "$*"; }

# Download and run a script with curl or wget.
fetch_run() { # url shell
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" | "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$1" | "$2"
  else
    echo "Need curl or wget." >&2
    exit 1
  fi
}

# 1. mise is the bootstrap engine; install it only when missing.
if ! command -v mise >/dev/null 2>&1; then
  say "Installing mise"
  fetch_run https://mise.run sh
fi
export PATH="$HOME/.local/bin:$PATH"

command -v git >/dev/null 2>&1 || {
  echo "git is required. Install it, then re-run this script." >&2
  exit 1
}

# Keep a copy of files this repo replaces on the first run.
for f in "$HOME/.config/opencode/opencode.json" "$HOME/.config/opencode/AGENTS.md"; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then
    say "Backing up $f"
    cp "$f" "$f.bak"
  fi
done

# 2. Adopt this repo as the global mise config, or update an existing checkout.
REPO="${DOTFILES_REPO:-}"
if [ -z "$REPO" ] && [ -d "$(dirname "$0")/.git" ]; then
  REPO=$(git -C "$(dirname "$0")" remote get-url origin 2>/dev/null || true)
fi

if [ -d "$HOME/.config/mise/.git" ]; then
  if git -C "$HOME/.config/mise" remote get-url origin >/dev/null 2>&1; then
    say "Updating machine config"
    mise bootstrap --update --yes --force-dotfiles
  else
    say "Applying machine config"
    mise bootstrap --yes --force-dotfiles
  fi
else
  [ -n "$REPO" ] || {
    echo "Set DOTFILES_REPO=owner/repo (or run from the repo clone)." >&2
    exit 1
  }
  say "Adopting machine config from $REPO"
  mise bootstrap --adopt "$REPO" --yes --force-dotfiles
fi

# 3. Sign in and set the git identity, so `gh repo create` works right away.
if command -v gh >/dev/null 2>&1 && ! gh auth status >/dev/null 2>&1; then
  if [ -r /dev/tty ] && [ -t 1 ]; then
    say "Signing in to GitHub"
    gh auth login </dev/tty
  else
    echo
    echo "GitHub is not signed in. Run 'gh auth login', then re-run this script."
  fi
fi

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  name=$(gh api user --jq '.name // .login' 2>/dev/null || true)
  email=$(gh api user --jq '.email // empty' 2>/dev/null || true)
  if [ -z "$email" ]; then
    id=$(gh api user --jq '.id' 2>/dev/null || true)
    login=$(gh api user --jq '.login' 2>/dev/null || true)
    [ -n "$id" ] && [ -n "$login" ] && email="$id+$login@users.noreply.github.com"
  fi
  if [ -z "$(git config --global user.name 2>/dev/null || true)" ] && [ -n "$name" ]; then
    git config --global user.name "$name"
  fi
  if [ -z "$(git config --global user.email 2>/dev/null || true)" ] && [ -n "$email" ]; then
    git config --global user.email "$email"
  fi
fi

# 4. Report the steps that need a human.
say "Done"
cat <<'EOF'
Next:
  opencode        # then /connect
  claude          # sign in
Open a new shell so mise activation and PATH changes apply.
EOF
