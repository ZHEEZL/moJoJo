param(
    [string]$Version = '',
    [string]$Wix = 'wix.exe',
    [string]$OutputDir = 'build\release'
)
$ErrorActionPreference = 'Stop'
$versionScript = Join-Path $PSScriptRoot 'version.ps1'
if ($Version) {
    $Version = & $versionScript -Version $Version
} else {
    $Version = & $versionScript
}
$msiVersion = & $versionScript -Version $Version -Msi
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $payload = Join-Path $OutputDir "moJoJo-$Version-win-x64"
    $msi = Join-Path $OutputDir "moJoJo-$Version-Setup-x64.msi"
    $zip = Join-Path $OutputDir "moJoJo-$Version-win-x64.zip"
    if (!(Test-Path -LiteralPath $zip)) { throw "Run scripts\package_release.ps1 -Version $Version first" }
    & $Wix build packaging\moJoJo.wxs -arch x64 -d "Version=$msiVersion" -d "DisplayVersion=$Version" -d "Payload=$payload" -pdbtype none -o $msi
    if ($LASTEXITCODE) { throw 'MSI build failed' }
    $setup = Join-Path $OutputDir 'moJoJoSetup.exe'
    $fx = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
    $assembly = Join-Path $OutputDir "SetupVersion.cs"
    $versionInfo = [version]$Version
    "[assembly:System.Reflection.AssemblyVersion(""$versionInfo.0"")]" | Set-Content -Encoding ascii -LiteralPath $assembly
    $compilerArgs = @(
        '/nologo','/codepage:65001','/platform:x64','/optimize+','/target:winexe',"/out:$setup",
        '/win32icon:assets\mojojo.ico',"/lib:$fx\WPF",
        '/reference:WindowsBase.dll,PresentationCore.dll,PresentationFramework.dll,System.Xaml.dll,System.Windows.Forms.dll',
        '/resource:packaging\Setup.xaml,Setup.xaml','/resource:assets\mojojo-preview.png,logo.png',
        "/resource:$msi,payload.msi", $assembly, 'packaging\Setup.cs'
    )
    & "$fx\csc.exe" @compilerArgs
    if ($LASTEXITCODE) { throw 'Setup build failed' }
    Get-FileHash -Algorithm SHA256 -LiteralPath $setup,$msi,$zip | ForEach-Object {
        $_.Hash.ToLowerInvariant() + '  ' + (Split-Path -Leaf $_.Path)
    } | Set-Content -Encoding ascii (Join-Path $OutputDir 'SHA256SUMS.txt')
} finally { Pop-Location }
