$raw = [Console]::In.ReadToEnd()
try { $j = $raw | ConvertFrom-Json } catch { exit 0 }

$esc = [char]27
$dir = $j.workspace.current_dir
if (-not $dir) { $dir = $j.cwd }

# Prompt style: (venv) PS <path>>
$prefix = ''
if ($env:VIRTUAL_ENV) {
    $name = Split-Path -Leaf $env:VIRTUAL_ENV
    $cfg = Join-Path $env:VIRTUAL_ENV 'pyvenv.cfg'
    if (Test-Path -LiteralPath $cfg) {
        $m = Select-String -LiteralPath $cfg -Pattern '^\s*prompt\s*=\s*(.+)$' | Select-Object -First 1
        if ($m) { $name = $m.Matches[0].Groups[1].Value.Trim().Trim("'").Trim('"') }
    }
    $prefix = "($name) "
}
$out = "$prefix" + "PS $dir>"

# Model
if ($j.model.display_name) { $out += " | $esc[36m$($j.model.display_name)$esc[0m" }

# Git branch
if ($dir -and (Test-Path -LiteralPath $dir)) {
    $br = & git --no-optional-locks -C $dir branch --show-current 2>$null
    if ($LASTEXITCODE -eq 0 -and $br) { $out += " | $esc[32m$br$esc[0m" }
}

# Rate limits: orange text, reset time in red
$orange = "$esc[38;5;208m"; $red = "$esc[31m"; $reset = "$esc[0m"

# resets_at may be epoch seconds, epoch ms or an ISO string; returns local time or $null
function Get-ResetTime($value) {
    if ($null -eq $value -or $value -eq '') { return $null }
    try {
        if ($value -is [string] -and $value -notmatch '^\d+$') { return ([datetimeoffset]::Parse($value)).LocalDateTime }
        $n = [double]$value
        if ($n -gt 1e12) { $n = $n / 1000 }
        return ([datetimeoffset]::FromUnixTimeSeconds([long]$n)).LocalDateTime
    } catch { return $null }
}

function Format-Limit($label, $limit, $timeFormat) {
    if ($null -eq $limit.used_percentage) { return $null }
    $text = "$orange${label}:{0:N0}%" -f [double]$limit.used_percentage
    $when = Get-ResetTime $limit.resets_at
    if ($when) { $text += " ($red$($when.ToString($timeFormat))$orange)" }
    return $text
}

$lim = @(
    (Format-Limit '5h' $j.rate_limits.five_hour 'HH:mm'),
    (Format-Limit '7d' $j.rate_limits.seven_day 'ddd HH:mm')
) | Where-Object { $_ }
if ($lim.Count) { $out += " | " + ($lim -join "$orange, ") + $reset }

[Console]::Out.Write($out)
