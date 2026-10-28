#!/usr/bin/env bash
# Install the Claude Code status line on this machine.
#   git clone https://github.com/juandronm/claude-config.git ~/claude-config
#   bash ~/claude-config/install.sh
# Windows: run it in Git Bash. Needs perl (ships with Git for Windows, macOS, Linux).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude_dir="$HOME/.claude"
settings="$claude_dir/settings.json"

command -v perl >/dev/null || { echo "perl not found" >&2; exit 1; }
perl -MJSON::PP -e1 || { echo "perl JSON::PP module missing" >&2; exit 1; }

mkdir -p "$claude_dir"
cp "$here/statusline.pl" "$claude_dir/statusline.pl"
chmod +x "$claude_dir/statusline.pl"
echo "Copied statusline.pl -> $claude_dir/"

if [[ -f "$settings" ]]; then
  cp "$settings" "$settings.bak"
  echo "Backed up settings.json -> settings.json.bak"
fi

# Set only the statusLine key; keep every other setting
perl -MJSON::PP -e '
  my $path = shift;
  my $json = JSON::PP->new->utf8->pretty->canonical;
  my $cfg = {};
  if (-s $path) {
    open my $in, "<", $path or die "read $path: $!";
    local $/; $cfg = $json->decode(<$in>);
  }
  $cfg->{statusLine} = {
    type    => "command",
    command => q{perl "$HOME/.claude/statusline.pl"},
  };
  open my $out, ">", $path or die "write $path: $!";
  print $out $json->encode($cfg);
' "$settings"
echo "statusLine set in $settings"

# Self-test with sample input
sample='{"workspace":{"current_dir":"'"$here"'"},"model":{"display_name":"Opus"},"rate_limits":{"five_hour":{"used_percentage":12,"resets_at":'"$(( $(date +%s) + 3*3600 ))"'},"seven_day":{"used_percentage":40}}}'
echo "Sample output:"
echo "$sample" | perl "$claude_dir/statusline.pl"
echo
echo "Done. Restart Claude Code if the status line does not update."
