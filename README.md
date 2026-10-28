# claude-config

My Claude Code status line, portable across Windows, macOS and Linux.

```
(homeops) PS C:\...\homeops> | Opus | main | 5h:12% (14:16), 7d:40% (Sun 11:16)
```

- Prompt style: `PS <dir>>` on Windows (`<dir> $` elsewhere), `(venv)` when a venv is active
- Model in cyan, git branch in green
- Usage limits in orange, reset times in red (local time)

## Install on a new device

```bash
git clone https://github.com/juandronm/claude-config.git ~/claude-config
bash ~/claude-config/install.sh
```

On Windows run it in **Git Bash**. It copies `statusline.pl` to `~/.claude/`,
backs up `~/.claude/settings.json` to `settings.json.bak`, sets only the
`statusLine` key, and prints a sample line.

## Update

Edit `statusline.pl` here, commit, push. On other devices: `git pull && bash install.sh`.
