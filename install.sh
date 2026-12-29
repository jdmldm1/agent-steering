#!/bin/sh
set -eu

source_file=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)/steering.md

destination_for() {
  case $1 in
    claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md" ;;
    codex) echo "${CODEX_HOME:-$HOME/.codex}/AGENTS.md" ;;
    kiro) echo "$HOME/.kiro/steering/agent-steering.md" ;;
    antigravity) echo "$HOME/.gemini/config/AGENTS.md" ;;
    *)
      echo "Usage: $0 [claude] [codex] [kiro] [antigravity]" >&2
      return 2
      ;;
  esac
}

install_steering() {
  destination=$(destination_for "$1")
  if cmp -s "$source_file" "$destination"; then
    echo "$1: up to date"
    return
  fi

  mkdir -p "$(dirname "$destination")"
  if [ -e "$destination" ]; then
    backup=$destination.$(date +%Y%m%d%H%M%S).$$.bak
    cp -p "$destination" "$backup"
    echo "$1: backed up to $backup"
  fi
  cp "$source_file" "$destination"
  echo "$1: installed $destination"
}

[ $# -gt 0 ] || set -- claude codex kiro antigravity

for tool in "$@"; do
  destination_for "$tool" >/dev/null
done

for tool in "$@"; do
  install_steering "$tool"
done
