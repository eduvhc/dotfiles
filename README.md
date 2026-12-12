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

Needs `curl` and `git`. Re-running is safe: every step checks before it acts.
Adoption stops if `~/.config/mise` already holds a config or another repo; move it aside first.

## What lands on the machine

**Tools** installed by mise:

<!-- tools:begin -->
- `node` — latest
- `rust` — stable
- `gh` — latest
- `opencode` — latest
- `ripgrep` — latest
- `jq` — latest
- `bats` — latest
<!-- tools:end -->

`zed` and `claude` come from their vendor installers, not mise. On Debian/Ubuntu,
`build-essential` comes from apt so the Rust toolchain can link.

**Shell** — mise activation for `bash` and `zsh`, so every shell picks the right versions.

**OpenCode** — config with guarded permissions; `service.json` stays local.

**Skills** — restored at pinned commits into `~/.agents/skills`:

<!-- skills:begin -->
- **cloudflare/security-audit-skill** · `b76cf16` · 1
  `security-audit`
- **mattpocock/skills** · `26fa27a` · 27
  `ask-matt` `code-review` `codebase-design` `diagnosing-bugs` `domain-modeling` `grill-me`
  `grill-with-docs` `grilling` `handoff` `implement` `implement-spec`
  `improve-codebase-architecture` `pr` `prototype` `research` `retro`
  `setup-matt-pocock-skills` `tdd` `teach` `to-questionnaire` `to-spec` `to-tickets`
  `triage` `wait-what` `wayfinder` `wizard` `writing-for-agents`
- **obra/superpowers** · `22f0b46` · 15
  `brainstorming` `diagnosing-superpowers` `dispatching-parallel-agents` `executing-plans`
  `finishing-a-development-branch` `receiving-code-review` `requesting-code-review`
  `subagent-driven-development` `systematic-debugging` `test-driven-development`
  `using-git-worktrees` `using-superpowers` `verification-before-completion` `writing-plans`
  `writing-skills`
- **pbakaus/impeccable** · `8693e5f` · 1
  `impeccable`
<!-- skills:end -->

## How it works

```
startup.sh  ─▶  mise  ─▶  [tools]  ─▶  bootstrap  ─▶  zed · claude · skills · hooks
```

`mise bootstrap` is the engine. `config.toml` only declares tools and tasks;
every task is an executable file in `tasks/`, so no shell lives in the config.

## Make it yours

A tool mise can install — any backend works (`github:`, `npm:`, `cargo:`, ...):

```toml
[tools]
node = "24"
rust = "stable"
# ...
```

A tool that ships its own installer — drop a file in `tasks/`, then list its
name in `depends`:

```sh
# tasks/foo
#!/bin/sh
#MISE description="Install foo"
command -v foo || curl -fsSL https://example.com/install.sh | sh
```

```toml
[tasks.bootstrap]
depends = ["path", "zed", "claude", "skills", "hooks"]
```

A skill — install with the CLI, then commit the lock:

```sh
npx skills add <owner/repo> -g -a opencode --copy
cp ~/.agents/.skill-lock.json ~/.config/mise/skills-lock.json
```

Bootstrap copies `skills-lock.json` over `~/.agents/.skill-lock.json`, so skills
installed outside the repo are not tracked.

## Layout

```
config.toml          tools, dotfiles, bootstrap graph
skills-lock.json     skills, one pinned commit each
tasks/               one file per task: path, zed, claude, hooks, skills, readme, test
test/                bats regression tests + README generator check
startup.sh           new-machine entry point
opencode/            OpenCode config
.github/             CI: tests and README check on Linux and macOS
.githooks/           pre-commit: runs the tests and keeps this README in sync
```

`mise run readme` regenerates the tool and skill lists; the pre-commit hook runs
the tests and this command for you, then stages the result.

## After the first run

```sh
opencode        # /connect to a provider
claude          # sign in
exec $SHELL     # load mise activation
```

---

<sub>MIT · re-apply any time with `mise bootstrap`</sub>
