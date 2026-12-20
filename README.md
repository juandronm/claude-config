# claude-config

My Claude Code setup (status line, settings, plugins, skills, CLAUDE.md), portable across Windows, macOS and Linux.

```
(homeops) PS C:\...\homeops> | Opus | main | 5h:12% (14:16), 7d:40% (Sun 11:16)
```

- Prompt style: `PS <dir>>` on Windows (`<dir> $` elsewhere), `(venv)` when a venv is active
- Model in cyan, git branch in green
- Usage limits in orange, reset times in red (local time)

## What is in here

| Path | Goes to |
|------|---------|
| `statusline.pl`, `claude/statusline.ps1` | `~/.claude/` |
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` (old one backed up to `.bak`) |
| `claude/skills/` (graphify) | `~/.claude/skills/` |
| `plugins/green-grove` (local plugin) | `~/claude-plugins/` |
| `claude/settings.json` | merged into `~/.claude/settings.json` (backup in `settings.json.bak`) |

The settings carry the plugin marketplaces (`extraKnownMarketplaces`) and the
enabled plugins (`enabledPlugins`), so plugins are not copied: Claude Code
re-downloads them after a restart. Settings that exist only on the new machine
are kept; keys from this repo win.

Not synced on purpose: credentials, history, per-project memory,
`settings.local.json` and the `autoMode` block (machine and repo specific).

After installing:

- `caveman` comes from the Anthropic plugin directory: if it does not appear,
  reinstall it with `/plugin`.
- The graphify skill needs its Python package: `pip install graphifyy==0.9.99`.
- `ralph-loop` needs `jq` to loop: `winget install jqlang.jq`, `brew install jq`,
  or your Linux package manager.

Needs: `git`, `bash`, `perl` with the `JSON::PP` module (core Perl module).

## Install on Windows

Git for Windows already includes `bash` and `perl`. Open **Git Bash** and run:

```bash
git clone https://github.com/juandronm/claude-config.git ~/claude-config
bash ~/claude-config/install.sh
```

## Install on macOS

macOS ships `bash` and `perl`. If `git` is missing, macOS offers to install it
(or run `xcode-select --install`). In **Terminal**:

```bash
git clone https://github.com/juandronm/claude-config.git ~/claude-config
bash ~/claude-config/install.sh
```

## Install on Linux

Make sure `git` and full Perl are installed (minimal images often have only
`perl-base`, which lacks `JSON::PP`):

```bash
# Debian / Ubuntu
sudo apt install -y git perl

# Fedora / RHEL
sudo dnf install -y git perl-JSON-PP

# Arch
sudo pacman -S --needed git perl
```

Then:

```bash
git clone https://github.com/juandronm/claude-config.git ~/claude-config
bash ~/claude-config/install.sh
```

## Check it works

The installer ends with a sample line. If it shows text and colours, restart
Claude Code and the status line appears at the bottom. Quick manual test:

```bash
echo '{"model":{"display_name":"Opus"},"workspace":{"current_dir":"'"$PWD"'"}}' \
  | perl ~/.claude/statusline.pl; echo
```

**Undo:** `cp ~/.claude/settings.json.bak ~/.claude/settings.json`

## Update

After changing your setup, copy the changed files from `~/.claude/` into this
repo (same paths as the table above), commit, push. On other devices:

```bash
cd ~/claude-config && git pull && bash install.sh
```
