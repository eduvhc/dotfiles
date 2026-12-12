#!/bin/sh
# Install Claude Code with its vendor script unless it is already on PATH.
set -eu
PATH="$HOME/.local/bin:$PATH"
command -v claude >/dev/null 2>&1 || curl -fsSL https://claude.ai/install.sh | bash
