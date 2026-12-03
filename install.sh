#!/usr/bin/env bash
# Install my Claude Code setup on this machine: status line, settings,
# plugins (marketplaces + enabled list), personal skills and CLAUDE.md.
#   git clone https://github.com/juandronm/claude-config.git ~/claude-config
#   bash ~/claude-config/install.sh
# Windows: run it in Git Bash. Needs perl (ships with Git for Windows, macOS, Linux).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude_dir="$HOME/.claude"
settings="$claude_dir/settings.json"

command -v perl >/dev/null || { echo "perl not found" >&2; exit 1; }
perl -MJSON::PP -e1 || { echo "perl JSON::PP module missing" >&2; exit 1; }

mkdir -p "$claude_dir/skills" "$HOME/claude-plugins"

cp "$here/statusline.pl" "$here/claude/statusline.ps1" "$claude_dir/"
chmod +x "$claude_dir/statusline.pl"
echo "Copied status line scripts -> $claude_dir/"

if [[ -f "$claude_dir/CLAUDE.md" ]] && ! cmp -s "$here/claude/CLAUDE.md" "$claude_dir/CLAUDE.md"; then
  cp "$claude_dir/CLAUDE.md" "$claude_dir/CLAUDE.md.bak"
  echo "Backed up CLAUDE.md -> CLAUDE.md.bak"
fi
cp "$here/claude/CLAUDE.md" "$claude_dir/CLAUDE.md"

cp -r "$here/claude/skills/." "$claude_dir/skills/"
echo "Copied skills -> $claude_dir/skills/"

cp -r "$here/plugins/." "$HOME/claude-plugins/"
echo "Copied local plugins -> $HOME/claude-plugins/"

if [[ -f "$settings" ]]; then
  cp "$settings" "$settings.bak"
  echo "Backed up settings.json -> settings.json.bak"
fi

# Repo settings win key by key; settings only on this machine are kept
perl -MJSON::PP -e '
  my ($repo, $path, $home) = @ARGV;
  my $json = JSON::PP->new->utf8->pretty->canonical;
  my $read = sub { open my $in, "<", $_[0] or die "read $_[0]: $!"; local $/; <$in> };
  my $cfg = -s $path ? $json->decode($read->($path)) : {};
  my $src = $read->($repo);
  $src =~ s/__HOME__/$home/g;
  my $new = $json->decode($src);
  $cfg->{$_} = $new->{$_} for keys %$new;
  open my $out, ">", $path or die "write $path: $!";
  print $out $json->encode($cfg);
' "$here/claude/settings.json" "$settings" "$(cygpath -m "$HOME" 2>/dev/null || echo "$HOME")"
echo "Merged settings into $settings"

# Self-test with sample input
sample='{"workspace":{"current_dir":"'"$here"'"},"model":{"display_name":"Opus"},"rate_limits":{"five_hour":{"used_percentage":12,"resets_at":'"$(( $(date +%s) + 3*3600 ))"'},"seven_day":{"used_percentage":40}}}'
echo "Sample output:"
echo "$sample" | perl "$claude_dir/statusline.pl"
echo
echo "Done. Restart Claude Code: it offers to install the listed plugin marketplaces and plugins."
