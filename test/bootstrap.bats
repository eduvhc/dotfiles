#!/usr/bin/env bats
# The bootstrap task graph must run the PATH fix.

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  T="$BATS_TEST_TMPDIR/mise"
  mkdir -p "$T/tasks"
  cp "$ROOT/config.toml" "$T/"
  cp -r "$ROOT/tasks/." "$T/tasks/"
}

@test "bootstrap depends on the path task" {
  run env MISE_GLOBAL_CONFIG_FILE="$T/config.toml" MISE_CONFIG_DIR="$T" \
    mise tasks info bootstrap
  [ "$status" -eq 0 ]
  [[ "$output" == *"Depends on:"*"path"* ]]
}
