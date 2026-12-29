#!/usr/bin/env bats

setup() {
  repo=$BATS_TEST_DIRNAME/..
  export HOME="$BATS_TEST_TMPDIR/home dir"
  unset CLAUDE_CONFIG_DIR CODEX_HOME
  mkdir -p "$HOME"
}

@test "installs for every tool by default" {
  run sh "$repo/install.sh"
  [ "$status" -eq 0 ]
  cmp "$repo/steering.md" "$HOME/.claude/CLAUDE.md"
  cmp "$repo/steering.md" "$HOME/.codex/AGENTS.md"
  cmp "$repo/steering.md" "$HOME/.kiro/steering/agent-steering.md"
  cmp "$repo/steering.md" "$HOME/.gemini/config/AGENTS.md"
}

@test "installs only the selected tool" {
  run sh "$repo/install.sh" codex
  [ "$status" -eq 0 ]
  [ -f "$HOME/.codex/AGENTS.md" ]
  [ ! -e "$HOME/.claude" ]
  [ ! -e "$HOME/.kiro" ]
  [ ! -e "$HOME/.gemini" ]
}

@test "backs up different content once" {
  mkdir -p "$HOME/.claude"
  echo original >"$HOME/.claude/CLAUDE.md"
  sh "$repo/install.sh" claude
  run sh "$repo/install.sh" claude
  [ "$output" = "claude: up to date" ]
  set -- "$HOME"/.claude/CLAUDE.md.*.bak
  [ $# -eq 1 ]
  [ "$(cat "$1")" = original ]
}

@test "honours configuration directory overrides" {
  export CLAUDE_CONFIG_DIR="$BATS_TEST_TMPDIR/claude" CODEX_HOME="$BATS_TEST_TMPDIR/codex"
  run sh "$repo/install.sh" claude codex
  [ "$status" -eq 0 ]
  [ -f "$CLAUDE_CONFIG_DIR/CLAUDE.md" ]
  [ -f "$CODEX_HOME/AGENTS.md" ]
}

@test "rejects an unknown tool without installing anything" {
  run sh "$repo/install.sh" claude unknown
  [ "$status" -eq 2 ]
  [ ! -e "$HOME/.claude" ]
}
