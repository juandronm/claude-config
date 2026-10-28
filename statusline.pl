#!/usr/bin/env perl
# Claude Code status line. Works on Windows (Git Bash perl), macOS and Linux.
# Reads the status JSON on stdin and prints one line:
#   (venv) PS <dir>> | Model | branch | 5h:12% (14:16), 7d:40% (Sun 11:16)
use strict;
use warnings;
use JSON::PP;
use POSIX qw(strftime);

binmode STDOUT, ':encoding(UTF-8)';

my $raw = do { local $/; <STDIN> } // '';
my $j = eval { JSON::PP->new->utf8->decode($raw) } or exit 0;

my $e      = "\e";
my $cyan   = "$e\[36m";
my $green  = "$e\[32m";
my $orange = "$e\[38;5;208m";
my $red    = "$e\[31m";
my $reset  = "$e\[0m";

my $dir = ($j->{workspace} // {})->{current_dir} // $j->{cwd} // '';

# --- prompt: "(venv) PS <dir>>" on Windows, "<dir> $" elsewhere
my $prefix = '';
if (my $venv = $ENV{VIRTUAL_ENV}) {
    (my $name = $venv) =~ s{.*[\\/]}{};
    if (open my $fh, '<', "$venv/pyvenv.cfg") {
        while (<$fh>) {
            if (/^\s*prompt\s*=\s*(.+?)\s*$/) { ($name = $1) =~ s/^['"]|['"]$//g; last }
        }
        close $fh;
    }
    $prefix = "($name) ";
}
my $windows = ($ENV{OS} // '') eq 'Windows_NT' || $^O =~ /MSWin|msys|cygwin/;
my @parts = ($windows ? "${prefix}PS $dir>" : "$prefix$dir \$");

# --- model
my $model = ($j->{model} // {})->{display_name};
push @parts, "$cyan$model$reset" if $model;

# --- git branch
if ($dir ne '' && -d $dir) {
    my $q = $dir; $q =~ s/'/'\\''/g;
    my $branch = `git --no-optional-locks -C '$q' branch --show-current 2>/dev/null`;
    chomp $branch if defined $branch;
    push @parts, "$green$branch$reset" if $? == 0 && $branch;
}

# --- rate limits: orange, reset time in red
sub reset_time {
    my ($v) = @_;
    return undef unless defined $v && $v ne '';
    my $epoch;
    if ($v =~ /^\d+(\.\d+)?$/) {
        $epoch = $v > 1e12 ? $v / 1000 : $v;
    } elsif ($v =~ /^(\d{4})-(\d\d)-(\d\d)[T ](\d\d):(\d\d):(\d\d)(?:\.\d+)?(Z|[+-]\d\d:?\d\d)?$/) {
        require Time::Local;
        $epoch = Time::Local::timegm($6, $5, $4, $3, $2 - 1, $1);
        my $tz = $7 // 'Z';
        if ($tz =~ /^([+-])(\d\d):?(\d\d)$/) {
            $epoch -= ($1 eq '+' ? 1 : -1) * ($2 * 3600 + $3 * 60);
        }
    } else {
        return undef;
    }
    return int $epoch;
}

sub limit {
    my ($label, $l, $fmt) = @_;
    return () unless ref $l eq 'HASH' && defined $l->{used_percentage};
    my $text = sprintf "%s%s:%.0f%%", $orange, $label, $l->{used_percentage};
    if (defined(my $t = reset_time($l->{resets_at}))) {
        $text .= " ($red" . strftime($fmt, localtime $t) . "$orange)";
    }
    return $text;
}

my $rl = $j->{rate_limits} // {};
my @lim = (limit('5h', $rl->{five_hour}, '%H:%M'), limit('7d', $rl->{seven_day}, '%a %H:%M'));
push @parts, join("$orange, ", @lim) . $reset if @lim;

print join(' | ', @parts);
