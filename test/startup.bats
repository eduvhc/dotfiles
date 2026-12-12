#!/usr/bin/env bats
# startup.sh orchestration: adoption guard, update, and tools installed by bootstrap.

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  H="$BATS_TEST_TMPDIR/home"
  mkdir -p "$H/.local/bin"
  # Fake mise: records its argv, and answers shim activation like the real one.
  cat >"$H/.local/bin/mise" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >>"$MISE_CALLS"
case "$*" in
  "activate bash --shims") printf 'export PATH="%s/shims:$PATH"\n' "${MISE_DATA_DIR:-$HOME/.local/share/mise}" ;;
esac
EOF
  chmod +x "$H/.local/bin/mise"
  export MISE_CALLS="$BATS_TEST_TMPDIR/mise.calls"
  : >"$MISE_CALLS"
}

run_startup() {
  run env -i HOME="$H" TERM=dumb MISE_CALLS="$MISE_CALLS" \
    MISE_DATA_DIR="${MISE_DATA_DIR:-}" \
    DOTFILES_REPO=eduvhc/dotfiles \
    PATH="$H/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
    sh "$ROOT/startup.sh"
}

@test "fresh run configures git from the gh that bootstrap installed" {
  # gh only lands on PATH as a mise shim, after `mise bootstrap` created it.
  export MISE_DATA_DIR="$BATS_TEST_TMPDIR/data"
  mkdir -p "$MISE_DATA_DIR/shims"
  cat >"$MISE_DATA_DIR/shims/gh" <<'EOF'
#!/bin/sh
case "$*" in
  *"auth status"*) exit 0 ;;
  *".name // .login"*) echo "Test User" ;;
  *".email // empty"*) echo "test@example.com" ;;
  *) exit 0 ;;
esac
EOF
  chmod +x "$MISE_DATA_DIR/shims/gh"

  run_startup
  [ "$status" -eq 0 ]
  grep -q '^bootstrap --adopt eduvhc/dotfiles' "$MISE_CALLS"
  [ "$(HOME="$H" git config --global --get user.name)" = "Test User" ]
  [ "$(HOME="$H" git config --global --get user.email)" = "test@example.com" ]
}

@test "refuses a checkout from a different repo" {
  mkdir -p "$H/.config/mise"
  git -C "$H/.config/mise" init -q
  git -C "$H/.config/mise" remote add origin https://github.com/someone/else.git

  run_startup
  [ "$status" -eq 1 ]
  [[ "$output" == *"not eduvhc/dotfiles"* ]]
  [ ! -s "$MISE_CALLS" ]
}

@test "re-run updates a matching checkout" {
  mkdir -p "$H/.config/mise"
  git -C "$H/.config/mise" init -q
  git -C "$H/.config/mise" remote add origin https://github.com/eduvhc/dotfiles.git

  run_startup
  [ "$status" -eq 0 ]
  grep -q '^bootstrap --update' "$MISE_CALLS"
}
