# agent-steering

Agent steering standards (Claude Code, Codex, Kiro and Antigravity) to avoid AI slop. One guidance file `steering.md` gets installed for all agents.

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
| Antigravity | `~/.gemini/config/AGENTS.md` |

`CLAUDE_CONFIG_DIR` and `CODEX_HOME` are respected. An existing file with different content is saved alongside as `.bak` first.
