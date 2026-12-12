#!/usr/bin/env bats
# Regression: WSL starts bash as a login shell, so `mise activate` runs before
# ~/.local/bin (where mise lives) is on PATH.

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  H="$BATS_TEST_TMPDIR/home"
  mkdir -p "$H/.local/bin" "$H/shims"
  # Fake mise: activation puts fake tool shims on PATH, like the real thing.
  cat >"$H/.local/bin/mise" <<'EOF'
#!/bin/sh
printf 'export PATH="%s:$PATH"\n' "$HOME/shims"
EOF
  printf '#!/bin/sh\nexit 0\n' >"$H/shims/dotfiles-probe"
  chmod +x "$H/.local/bin/mise" "$H/shims/dotfiles-probe"
  cat >"$H/.bash_profile" <<'EOF'
# >>> mise:activate >>> managed by mise — do not edit between markers
eval "$(mise activate bash --shims)"
# <<< mise:activate <<<
EOF
  cp "$H/.bash_profile" "$H/.zprofile"
}

login_node() {
  env -i HOME="$H" TERM=dumb \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    bash -lc 'command -v dotfiles-probe'
}

@test "login shell finds tools because tasks/path put ~/.local/bin on PATH" {
  # Reproduce the WSL failure first: without the export, activation never runs.
  run login_node
  [ "$status" -ne 0 ]

  HOME="$H" "$ROOT/tasks/path"

  run login_node
  [ "$status" -eq 0 ]
  [ "$output" = "$H/shims/dotfiles-probe" ]
}

@test "re-running tasks/path keeps exactly one PATH line" {
  HOME="$H" "$ROOT/tasks/path"
  HOME="$H" "$ROOT/tasks/path"

  [ "$(grep -cF 'export PATH="$HOME/.local/bin' "$H/.bash_profile")" -eq 1 ]
  [ "$(grep -cF 'export PATH="$HOME/.local/bin' "$H/.zprofile")" -eq 1 ]

  run login_node
  [ "$status" -eq 0 ]
}

@test "keeps a symlinked profile a symlink" {
  rm -f "$H/.bash_profile" "$H/.zprofile"
  target="$BATS_TEST_TMPDIR/profile"
  printf '%s\n' 'eval "$(mise activate bash --shims)"' >"$target"
  ln -s "$target" "$H/.bash_profile"

  HOME="$H" "$ROOT/tasks/path"

  [ -L "$H/.bash_profile" ]
  [ "$(head -n 1 "$target")" = 'export PATH="$HOME/.local/bin:$PATH"' ]
  run login_node
  [ "$status" -eq 0 ]
}

@test "adds the line when the user export comes after the marker" {
  cat >"$H/.bash_profile" <<'EOF'
eval "$(mise activate bash --shims)"
export PATH="$HOME/.local/bin:$PATH"
EOF

  HOME="$H" "$ROOT/tasks/path"

  [ "$(head -n 1 "$H/.bash_profile")" = 'export PATH="$HOME/.local/bin:$PATH"' ]
  run login_node
  [ "$status" -eq 0 ]
}

@test "a commented-out export does not count as already fixed" {
  cat >"$H/.bash_profile" <<'EOF'
# export PATH="$HOME/.local/bin:$PATH"
eval "$(mise activate bash --shims)"
EOF

  HOME="$H" "$ROOT/tasks/path"

  [ "$(head -n 1 "$H/.bash_profile")" = 'export PATH="$HOME/.local/bin:$PATH"' ]
  run login_node
  [ "$status" -eq 0 ]
}

@test "an active export before activation is not duplicated" {
  cat >"$H/.bash_profile" <<'EOF'
# shellcheck shell=sh
export PATH="$HOME/.local/bin:$PATH"
eval "$(mise activate bash --shims)"
EOF

  HOME="$H" "$ROOT/tasks/path"

  [ "$(head -n 1 "$H/.bash_profile")" = '# shellcheck shell=sh' ]
  [ "$(grep -cF 'export PATH="$HOME/.local/bin' "$H/.bash_profile")" -eq 1 ]
  run login_node
  [ "$status" -eq 0 ]
}
