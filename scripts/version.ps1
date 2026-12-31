# moJoJo build version helper (YYYY.MM.N — 4-digit year, 2-digit month, 1-based monthly sequence).
# Examples:
#   .\scripts\version.ps1                   -> prints current APP_VERSION from src\ui\app.mojo (e.g. 2026.12.1)
#   .\scripts\version.ps1 -Msi              -> prints MSI-safe ProductVersion (e.g. 26.12.1)
#   .\scripts\version.ps1 -Version 2026.12.2 -> validates YYYY.MM.N and prints it
#   .\scripts\version.ps1 -Next             -> prints next unreleased YYYY.MM.N for current month from git tags
#   .\scripts\version.ps1 -Bump             -> increments APP_VERSION in src\ui\app.mojo for current month
#   .\scripts\version.ps1 -Set 2026.12.2    -> validates and writes APP_VERSION in src\ui\app.mojo
param(
    [string]$Version = '',
    [switch]$Next,
    [switch]$Bump,
    [string]$Set = '',
    [switch]$Msi,
    [string]$Month = ''
)
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$appFile = Join-Path $root 'src\ui\app.mojo'
$versionPattern = '^20(\d{2})\.(0[1-9]|1[0-2])\.([1-9]\d*)$'
$monthPattern = '^20\d{2}\.(0[1-9]|1[0-2])$'

function Test-VersionFormat([string]$Value) {
    $v = $Value.Trim()
    if ($v -notmatch $versionPattern) {
        throw "Invalid version '$Value'. Expected YYYY.MM.N (e.g. 2026.12.1): 4-digit year 20xx, 2-digit month 01-12, and build number starting at 1."
    }
    return $v
}

function ConvertTo-MsiVersion([string]$Value) {
    $v = Test-VersionFormat $Value
    $m = [regex]::Match($v, $versionPattern)
    $yearOffset = [int]$m.Groups[1].Value
    $monthNum = [int]$m.Groups[2].Value
    $seqNum = [int]$m.Groups[3].Value
    if ($seqNum -gt 65535) {
        throw "Version sequence '$seqNum' in '$v' exceeds Windows Installer ProductVersion limit (65535)."
    }
    return "$yearOffset.$monthNum.$seqNum"
}

function Get-RepoVersion {
    if (-not (Test-Path -LiteralPath $appFile)) {
        throw "Could not find $appFile"
    }
    $text = [System.IO.File]::ReadAllText($appFile)
    $m = [regex]::Match($text, 'comptime\s+APP_VERSION\s*=\s*(?:get_defined_string\[\s*"APP_VERSION"\s*,\s*"([^"]+)"\s*\]\(\)|"([^"]+)")')
    if (-not $m.Success) {
        throw "Could not find comptime APP_VERSION in $appFile"
    }
    $found = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
    return Test-VersionFormat $found
}

function Set-RepoVersion([string]$NewVersion) {
    $v = Test-VersionFormat $NewVersion
    $text = [System.IO.File]::ReadAllText($appFile)
    $rx = [regex]'comptime\s+APP_VERSION\s*=\s*(?:get_defined_string\[\s*"APP_VERSION"\s*,\s*"[^"]+"\s*\]\(\)|"[^"]+")'
    if (-not $rx.IsMatch($text)) {
        throw "Could not find comptime APP_VERSION in $appFile"
    }
    $replacement = 'comptime APP_VERSION = get_defined_string["APP_VERSION", "' + $v + '"]()'
    $updated = $rx.Replace($text, $replacement, 1)
    [System.IO.File]::WriteAllText($appFile, $updated, (New-Object System.Text.UTF8Encoding($false)))
    return $v
}

function Get-MonthPrefix([string]$OverrideMonth) {
    if ($OverrideMonth) {
        $ym = $OverrideMonth.Trim()
        if ($ym -notmatch $monthPattern) {
            throw "Invalid month '$OverrideMonth'. Expected YYYY.MM (e.g. 2026.12)."
        }
        return $ym
    }
    return (Get-Date).ToString('yyyy.MM')
}

function Get-MaxMonthSequence([string]$YearMonth, [bool]$IncludeRepoVersion) {
    $maxN = 0
    $tagRx = '^v?' + [regex]::Escape($YearMonth) + '\.([1-9]\d*)$'
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $prev = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        $tags = & git -C $root tag -l 2>$null
        $gitOk = ($LASTEXITCODE -eq 0)
        $ErrorActionPreference = $prev
        if ($gitOk -and $tags) {
            foreach ($t in $tags) {
                $tm = [regex]::Match($t.Trim(), $tagRx)
                if ($tm.Success) {
                    $n = [int]$tm.Groups[1].Value
                    if ($n -gt $maxN) { $maxN = $n }
                }
            }
        }
    }
    if ($IncludeRepoVersion) {
        $cur = Get-RepoVersion
        $cm = [regex]::Match($cur, '^' + [regex]::Escape($YearMonth) + '\.([1-9]\d*)$')
        if ($cm.Success) {
            $n = [int]$cm.Groups[1].Value
            if ($n -gt $maxN) { $maxN = $n }
        }
    }
    return $maxN
}

$modes = 0
if ($Version) { $modes++ }
if ($Next) { $modes++ }
if ($Bump) { $modes++ }
if ($Set) { $modes++ }
if ($modes -gt 1) {
    throw 'Specify at most one of -Version, -Next, -Bump, or -Set.'
}

if ($Version) {
    $resolved = Test-VersionFormat $Version
} elseif ($Next) {
    $ym = Get-MonthPrefix $Month
    $seq = (Get-MaxMonthSequence $ym $false) + 1
    $resolved = Test-VersionFormat "$ym.$seq"
} elseif ($Bump) {
    $ym = Get-MonthPrefix $Month
    $seq = (Get-MaxMonthSequence $ym $true) + 1
    $resolved = Set-RepoVersion "$ym.$seq"
} elseif ($Set) {
    $resolved = Set-RepoVersion $Set
} else {
    $resolved = Get-RepoVersion
}

if ($Msi) {
    Write-Output (ConvertTo-MsiVersion $resolved)
} else {
    Write-Output $resolved
}
