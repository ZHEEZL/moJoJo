param(
    [string]$Version = '1.1.0',
    [string]$Wix = 'wix.exe',
    [string]$OutputDir = 'build\release'
)
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $payload = Join-Path $OutputDir "moJoJo-$Version-win-x64"
    $msi = Join-Path $OutputDir "moJoJo-$Version-Setup-x64.msi"
    $zip = Join-Path $OutputDir "moJoJo-$Version-win-x64.zip"
    if (!(Test-Path -LiteralPath $zip)) { throw "Run scripts\package_release.ps1 -Version $Version first" }
    & $Wix build packaging\moJoJo.wxs -arch x64 -d "Version=$Version" -d "Payload=$payload" -pdbtype none -o $msi
    if ($LASTEXITCODE) { throw 'MSI build failed' }
    Get-FileHash -Algorithm SHA256 -LiteralPath $msi,$zip | ForEach-Object {
        $_.Hash.ToLowerInvariant() + '  ' + (Split-Path -Leaf $_.Path)
    } | Set-Content -Encoding ascii (Join-Path $OutputDir 'SHA256SUMS.txt')
} finally { Pop-Location }
