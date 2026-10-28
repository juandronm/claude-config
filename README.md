# claude-config

My Claude Code status line, portable across Windows, macOS and Linux.

```
(homeops) PS C:\...\homeops> | Opus | main | 5h:12% (14:16), 7d:40% (Sun 11:16)
```

- Prompt style: `PS <dir>>` on Windows (`<dir> $` elsewhere), `(venv)` when a venv is active
- Model in cyan, git branch in green
- Usage limits in orange, reset times in red (local time)

## What the installer does

`install.sh` copies `statusline.pl` to `~/.claude/`, backs up
`~/.claude/settings.json` to `settings.json.bak`, sets only the `statusLine`
key (all other settings are kept), and prints a sample line.

Needs: `git`, `bash`, `perl` with the `JSON::PP` module (core Perl module).

> This repo is **private**, so cloning asks you to sign in. Easiest way:
> install the GitHub CLI and run `gh auth login` first, then use
> `gh repo clone juandronm/claude-config ~/claude-config` instead of `git clone`.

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

Edit `statusline.pl` here, commit, push. On other devices:

```bash
cd ~/claude-config && git pull && bash install.sh
```
