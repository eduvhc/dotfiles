# dotfiles

One command from a new macOS or Linux machine to this setup. Idempotent: every
step checks before it changes anything.

## What it does

- Installs [mise](https://mise.jdx.dev) if it is missing.
- Adopts this repo as the global mise config (`~/.config/mise`).
- Installs Node 24, Rust, gh, OpenCode, ripgrep, and jq with mise.
- Installs Zed and Claude Code with their vendor installers when absent.
- Signs in to GitHub and sets the git identity when they are missing.
- Fetches the OpenCode skills from upstream at pinned commits (see `skills.txt`).
- Symlinks the OpenCode config.

## New machine

```sh
curl -fsSL https://raw.githubusercontent.com/eduvhc/dotfiles/main/startup.sh \
  | DOTFILES_REPO=eduvhc/dotfiles sh
```

Or clone first:

```sh
git clone https://github.com/eduvhc/dotfiles.git ~/.config/mise
~/.config/mise/startup.sh
```

Then:

```sh
opencode        # /connect to a provider
claude          # sign in
exec $SHELL     # load mise activation
```

## Re-run / update

```sh
mise bootstrap --update --yes
```

Preview first with `mise bootstrap --dry-run`; check state with
`mise bootstrap status`.

## Adding skills

Edit `skills.txt`, one source per line:

```
<owner/repo>@<commit> [skill ...]
```

No skill names installs everything in the repo. Re-run
`./scripts/install-skills.sh` (or `mise bootstrap`) to apply. Removed entries
are not pruned; use `npx skills remove -g -s <name>` for that.

## Custom tools

Anything mise can install lives in `config.toml` under `[tools]`, using any
backend: `github:owner/repo`, `http:name` with a `url`, `npm:`, `pipx:`,
`cargo:`, and so on.

Tools that need a vendor installer are named tasks in `config.toml`:

```toml
[tasks.bootstrap]
depends = ["zed", "claude", "skills"]

[tasks.zed]
description = "Install Zed"
run = "command -v zed || curl -fsSL https://zed.dev/install.sh | sh"
```

Add a task and list it in `depends`. `mise bootstrap` runs them after
`[tools]`, `mise tasks` lists them, and `mise run zed` runs one directly.
`command -v` makes each task idempotent.

## Layout

```
config.toml              global mise config (tools, dotfiles, tasks)
startup.sh               new-machine entry point
skills.txt               skill sources, pinned commits, optional subset
opencode/                OpenCode config
scripts/install-skills.sh
```

`service.json` (the OpenCode server password) is generated on each machine and
is never committed.
