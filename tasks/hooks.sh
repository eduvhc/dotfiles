#!/bin/sh
# Point this checkout at the repo's versioned git hooks.
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
[ -d "$ROOT/.git" ] || exit 0
git -C "$ROOT" config core.hooksPath .githooks
