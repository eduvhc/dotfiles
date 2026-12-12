#!/bin/sh
# Install Zed with its vendor script unless it is already on PATH.
set -eu
PATH="$HOME/.local/bin:$PATH"
command -v zed >/dev/null 2>&1 || curl -fsSL https://zed.dev/install.sh | sh
