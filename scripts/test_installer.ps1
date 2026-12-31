# Run only on the disposable GitHub-hosted Windows release worker.
param([Parameter(Mandatory=$true)][string]$Version)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:SETUP_TEST_RUNNER -ne 'github-hosted') { throw 'Requires a clean GitHub-hosted Windows runner.' }
$root = Split-Path -Parent $PSScriptRoot
$rel = Join-Path $root 'build\release'
$folder = Join-Path $env:LOCALAPPDATA 'Programs\moJoJo'
$desktop = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'moJoJo.lnk'
$start = Join-Path ([Environment]::GetFolderPath('Programs')) 'moJoJo.lnk'
if ((Test-Path $folder) -or (Test-Path $desktop) -or (Test-Path 'HKCU:\Software\ZHEEZL\moJoJo')) { throw 'A previous installation exists.' }
$setup = Join-Path $rel 'moJoJoSetup.exe'
$msi = Join-Path $rel "moJoJo-$Version-Setup-x64.msi"
$zip = Join-Path $rel "moJoJo-$Version-win-x64.zip"
$unpacked = Join-Path $env:RUNNER_TEMP 'portable-check'
Expand-Archive -LiteralPath $zip -DestinationPath $unpacked
$install = Start-Process -FilePath $setup -ArgumentList '/quiet /desktop' -PassThru -Wait -WindowStyle Hidden
if ($install.ExitCode -ne 0) { throw "Setup returned $($install.ExitCode)" }
$app = $null
try {
    foreach ($link in $desktop,$start) {
        if (!(Test-Path -LiteralPath $link)) { throw "Missing shortcut $link" }
    }
    foreach ($file in Get-ChildItem $unpacked -File -Recurse) {
        $relative = [IO.Path]::GetRelativePath($unpacked,$file.FullName)
        $installed = Join-Path $folder $relative
        if ((Get-FileHash -LiteralPath $installed).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) { throw "Payload mismatch in $relative" }
    }
    $env:MOJOJO_SKIP_UPDATE_CHECK = '1'
    $example = Join-Path $env:RUNNER_TEMP 'cursor-sample'
    New-Item -ItemType Directory -Path $example | Out-Null
    Set-Content -LiteralPath "$example\main.mojo" -Value "def main():`n    print(42)" -Encoding ascii
    $app = Start-Process -FilePath "$folder\moJoJo.exe" -ArgumentList ('"{0}" "{0}\main.mojo"' -f $example) -PassThru -WindowStyle Hidden
    $deadline = (Get-Date).AddSeconds(30)
    do {
        Start-Sleep -Milliseconds 500
        $app.Refresh()
        if ($app.HasExited) { throw 'The installed IDE exited during startup' }
        if ($app.MainWindowHandle -ne 0 -and $app.MainWindowTitle.StartsWith('main.mojo')) { break }
    } while ((Get-Date) -lt $deadline)
    & "$PSScriptRoot\test_margin_cursor.ps1" -ProcessId $app.Id
} finally {
    if ($app -and !$app.HasExited) {
        [void]$app.CloseMainWindow()
        if (!$app.WaitForExit(10000)) { $app.Kill(); $app.WaitForExit() }
    }
    $remove = Start-Process -FilePath "$env:WINDIR\System32\msiexec.exe" -ArgumentList ('/x "{0}" /qn /norestart' -f $msi) -PassThru -Wait -WindowStyle Hidden
    if ($remove.ExitCode -or (Test-Path "$folder\moJoJo.exe") -or (Test-Path $desktop) -or (Test-Path $start)) { throw "Uninstall failed ($($remove.ExitCode))" }
}
Write-Host 'Verified EXE installation, MSI removal, both shortcuts, ZIP payload, IDE startup and all five gutter cursors.'
