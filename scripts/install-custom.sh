#!/bin/sh
# Install the vendor tools listed in ../custom-tools.txt.
# Skips any whose command is already on PATH.
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)

fetch_run() { # url shell
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" | "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$1" | "$2"
  else
    echo "Need curl or wget." >&2
    exit 1
  fi
}

while read -r cmd url shell extra; do
  case "$cmd" in ''|\#*) continue ;; esac
  if [ -z "${url:-}" ] || [ -n "${extra:-}" ]; then
    echo "Bad custom-tools.txt line: $cmd $url $shell $extra" >&2
    exit 1
  fi
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "  $cmd: present"
    continue
  fi
  echo "  $cmd: installing"
  fetch_run "$url" "${shell:-sh}"
done <"$ROOT/custom-tools.txt"
