# dotfiles

One command from a new macOS or Linux machine to this setup. Idempotent: every
step checks before it changes anything.

## What it does

- Installs [mise](https://mise.jdx.dev) if it is missing.
- Adopts this repo as the global mise config (`~/.config/mise`).
- Installs Node 24, Rust, gh, OpenCode, ripgrep, and jq with mise.
- Installs Zed and Claude Code with their vendor installers when absent.
- Signs in to GitHub and sets the git identity when they are missing.
- Restores the OpenCode skills at pinned commits from `skills-lock.json`.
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

## Skills

[`skills`](https://skills.sh) owns the install; this repo only carries its
lockfile. `mise run skills` copies `skills-lock.json` to
`~/.agents/.skill-lock.json` and runs `skills update -g`, which restores every
skill at the pinned commit into `~/.agents/skills` (where OpenCode finds it).

Add or update skills with the CLI, then store the new lockfile:

```sh
npx skills add <owner/repo> -g -a opencode --copy
cp ~/.agents/.skill-lock.json ~/.config/mise/skills-lock.json
```

Commit `skills-lock.json`. `skills update -g` alone never moves a pinned
commit; re-add the source to pick up new upstream changes.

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
skills-lock.json         skills to restore, one pinned commit per skill
opencode/                OpenCode config
```

`service.json` (the OpenCode server password) is generated on each machine and
is never committed.
