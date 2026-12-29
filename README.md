# agent-steering

Shared coding standards for Claude Code, Codex and Kiro. Edit `steering.md`, then install it into your user profile.

```powershell
.\install.ps1
```

```sh
./install.sh
```

To install for some tools only: `.\install.ps1 -Tool claude, kiro` or `./install.sh claude kiro`.

| Tool | Installed as |
| --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` |
| Kiro | `~/.kiro/steering/agent-steering.md` |

`CLAUDE_CONFIG_DIR` and `CODEX_HOME` are respected. An existing file with different content is saved alongside as `.bak` first.
