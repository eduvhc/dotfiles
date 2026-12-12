<div align="center">

# dotfiles

**From a blank machine to a working one, in one command.**

[![macOS + Linux](https://img.shields.io/badge/macOS%20%7C%20Linux-black?style=flat-square)](#)
[![managed by mise](https://img.shields.io/badge/managed%20by-mise-6c5ce7?style=flat-square)](https://mise.jdx.dev)
[![MIT](https://img.shields.io/badge/license-MIT-2ea44f?style=flat-square)](LICENSE)

</div>

```sh
curl -fsSL https://raw.githubusercontent.com/eduvhc/dotfiles/main/startup.sh \
  | DOTFILES_REPO=eduvhc/dotfiles sh
```

Needs `curl` (or `wget`) and `git`. Re-running is safe: every step checks before it acts.

## What lands on the machine

| Layer | Included |
| :-- | :-- |
| **Tools** | Node 24 · Rust · gh · ripgrep · jq · OpenCode · Zed · Claude Code |
| **Shell** | mise activation for `bash` and `zsh` |
| **OpenCode** | config with guarded permissions; `service.json` stays local |
| **Skills** | 44 skills restored at pinned commits from `skills-lock.json` |

## How it works

```
startup.sh  ─▶  mise  ─▶  [tools]  ─▶  bootstrap  ─▶  zed · claude · skills
```

`mise bootstrap` is the engine. Declarative parts live in `config.toml`; anything
that needs a vendor installer is a named task guarded by `command -v`.

## Make it yours

A tool mise can install — any backend works (`github:`, `npm:`, `cargo:`, ...):

```toml
[tools]
node = "24"
rust = "stable"
# ...
```

A tool that ships its own installer — add a task and list it in `depends`:

```toml
[tasks.bootstrap]
depends = ["zed", "claude", "skills"]

[tasks.zed]
run = "command -v zed || curl -fsSL https://zed.dev/install.sh | sh"
```

A skill — install with the CLI, then commit the lock:

```sh
npx skills add <owner/repo> -g -a opencode --copy
cp ~/.agents/.skill-lock.json ~/.config/mise/skills-lock.json
```

## Layout

```
config.toml        tools, dotfiles, tasks
startup.sh         new-machine entry point
skills-lock.json   skills, one pinned commit each
opencode/          OpenCode config
```

## After the first run

```sh
opencode        # /connect to a provider
claude          # sign in
exec $SHELL     # load mise activation
```

---

<sub>MIT · re-apply any time with `mise bootstrap`</sub>
