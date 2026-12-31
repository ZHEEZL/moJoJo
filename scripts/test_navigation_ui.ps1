# Interactive Windows smoke test. Uses real keystrokes in a temporary project and profile.
param([string]$Executable = (Join-Path $PSScriptRoot '..\build\bin\moJoJo.exe'), [switch]$EditorOnly, [switch]$CaretsOnly, [switch]$FindOnly, [switch]$KeymapOnly, [switch]$ScopesOnly, [switch]$ImportsOnly, [switch]$TestsOnly, [switch]$ProjectTestsOnly, [switch]$HistoryOnly, [switch]$DebugOnly, [switch]$BreakpointsOnly, [string]$TestScreenshot)
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot ("..\build\smoke-" + [Guid]::NewGuid().ToString('N'))
$demo = Join-Path $root 'Orion'
$profilePath = Join-Path $root 'profile'
$dump = Join-Path $root 'hits.txt'
New-Item -ItemType Directory -Force $demo, "$profilePath\moJoJo" | Out-Null
git init --quiet $demo
if ($LASTEXITCODE -ne 0) { throw 'Unable to initialize the test repository' }
Set-Content -Path "$profilePath\moJoJo\settings.cfg" -Value @("language=ru","auto_check_updates=0","auto_download_updates=0") -Encoding ASCII
Set-Content -Path "$demo\main.mojo" -Encoding ASCII -Value @'
from geometry import Point

def main():
    var point = Point(4, 8)
    print("Coordinates", point.x, point.y)
'@
Set-Content -Path "$demo\geometry.mojo" -Encoding ASCII -Value @'
@fieldwise_init
struct Point:
    var x: Int
    var y: Int

    def area(self) -> Int:
        return self.x * self.y

trait Shape:
    def area(self) -> Int: ...
'@

if ($ProjectTestsOnly) {
    # A regular application that imports TestSuite must not be executed as a test.
    Set-Content -LiteralPath "$demo\utility.mojo" -Encoding ASCII -Value @"
from std.testing import TestSuite

def main():
    print("Not a test: TestSuite().run()")
"@
    $math = @"
from std.testing import assert_equal

def test_addition() raises:
    assert_equal(1 + 2, EXPECTED)

def test_distance() raises:
    assert_equal(5 - 2, DISTANCE)
"@
    foreach ($folder in 'cartesian','polar','build','node_modules','.cache') {
        New-Item -ItemType Directory -Path "$demo\$folder" | Out-Null
        $src = if ($folder -eq 'cartesian') { $math.Replace('EXPECTED','3').Replace('DISTANCE','7') }
               else { $math.Replace('EXPECTED','8').Replace('DISTANCE','3') }
        Set-Content -LiteralPath "$demo\$folder\test_math.mojo" -Value $src -Encoding ASCII
    }
}

if ($TestsOnly -or $HistoryOnly) {
    Set-Content -Path "$demo\main.mojo" -Encoding ASCII -Value @'
from std.testing import assert_equal, TestSuite

def test_addition() raises:
    assert_equal(1 + 1, 2)

def test_distance() raises:
    assert_equal(2 + 1, 4)

def test_scale() raises:
    assert_equal(2 * 4, 8)

def main() raises:
    TestSuite.discover_tests[__functions_in_module()]().run()
'@
    Set-Content -Path "$demo\geometry.mojo" -Encoding ASCII -Value @'
from std.testing import assert_equal

def test_area() raises:
    assert_equal(2 * 3, 6)

def test_origin():
    print("origin")
'@
}

if ($ImportsOnly) {
    $module = "struct Point:" + [Environment]::NewLine + "    pass" + [Environment]::NewLine
    Set-Content -LiteralPath "$demo\alpha.mojo" -Encoding ASCII -Value ($module + "def make(): print(Point())")
    Set-Content -LiteralPath "$demo\beta.mojo" -Encoding ASCII -Value $module
    $imports = @"
from alpha import (
    Point as Vec,
)
import beta as b
def main():
    print(Vec(), b.Point())
def other(Vec: Int):
    print(Vec)
"@
    [IO.File]::WriteAllText("$demo\main.mojo", $imports, [Text.UTF8Encoding]::new($false))
}

if ($ScopesOnly) {
    $scopeSample = @"
def first(item: String):
    var total = item
    if True:
        var item = item
        print(item)
    print(item, total)
    print("item") # item

def other(item: Int):
    print(item)
"@
    [IO.File]::WriteAllText("$demo\main.mojo", $scopeSample, [Text.UTF8Encoding]::new($false))
}

if ($CaretsOnly -or $FindOnly) {
    $sample = "alpha alphabet alpha Alpha alpha`r`nxy`r`nabcdef`r`nимя имя_2 имя`r`n" + ('item ' * 300)
    [IO.File]::WriteAllText("$demo\main.mojo", $sample, [Text.UTF8Encoding]::new($false))
}

if ($BreakpointsOnly) {
    Set-Content -Path "$demo\main.mojo" -Encoding ASCII -Value @'
def main():
    var value = 0
    while value < 6:
        value += 1
        var doubled = value * 2
        print(doubled)
'@
}

if ($DebugOnly) {
    Set-Content -Path "$demo\main.mojo" -Encoding ASCII -Value @'
def total(left: Int, right: Int) -> Int:
    var sum = left + right
    var scale = 2
    var result = sum * scale
    return result

def main():
    var seed = 13
    var answer = total(seed, 8)
    print(answer)
'@
}

function Send-EditorKeys([string]$Keys) {
    & "$PSScriptRoot\sendinput.ps1" -ProcessId $app.Id -Sequence $Keys -DelayMs 115
    Start-Sleep -Milliseconds 180
}

function Assert-WindowState([string]$Pattern, [bool]$Expected = $true) {
    $deadline = (Get-Date).AddSeconds(5)
    do {
        if (Test-Path -LiteralPath $dump) {
            $lines = Get-Content -LiteralPath $dump
            if ($lines -match '^editor ' -and [bool]($lines -match $Pattern) -eq $Expected) { return }
        }
        Start-Sleep -Milliseconds 80
    } while ((Get-Date) -lt $deadline)
    throw "Expected $Pattern = $Expected. Inspect $dump"
}

function Assert-EditorCaret([string]$File, [int]$Line, [int]$Column, [int]$Selected = 0) {
    $app.Refresh()
    if (-not $app.MainWindowTitle.StartsWith($File)) { throw "Expected $File, found $($app.MainWindowTitle)" }
    $views = & "$PSScriptRoot\sci_text.ps1" -ProcessId $app.Id
    $h = [IntPtr]([long]([regex]::Match(($views -join ''), 'hwnd=(\d+)').Groups[1].Value))
    if ($h -eq [IntPtr]::Zero) { throw 'No editor handle' }
    $start = [long][SciDumpText]::Send($h, 2143, 0, 0)
    $end = [long][SciDumpText]::Send($h, 2145, 0, 0)
    $ln = [long][SciDumpText]::Send($h, 2166, [IntPtr]$start, 0) + 1
    $col = [long][SciDumpText]::Send($h, 2129, [IntPtr]$start, 0) + 1
    if ($Line -ne $ln -or $Column -ne $col -or $Selected -ne ($end - $start)) {
        throw "$File expected $Line,$Column selection $Selected. Got $ln,$col selection $($end - $start)"
    }
    Write-Output "PASS $File at $Line,$Column selection $Selected"
}

function Assert-TabTitle([string]$File, [bool]$Dirty = $false) {
    $app.Refresh()
    $prefix = if ($Dirty) { "$File * -" } else { "$File -" }
    if (-not $app.MainWindowTitle.StartsWith($prefix)) {
        throw "Expected $prefix, got $($app.MainWindowTitle). See $dump"
    }
}

function Get-VisibleEditors {
    return & "$PSScriptRoot\sci_text.ps1" -ProcessId $app.Id
}

function Restart-Editor([switch]$ChangeFile, [switch]$ChangeTests, [switch]$DebugLoop) {
    if (-not $app.CloseMainWindow() -or -not $app.WaitForExit(6000)) { throw 'Editor did not exit' }
    Clear-Content -LiteralPath $dump
    if ($DebugLoop) {
        # Long enough for a live update, with a finite end even on test failure.
        Set-Content -LiteralPath "$demo\main.mojo" -Encoding ASCII -Value @(
            'def main():', '    var value = 0', '    while value < 10000000000:',
            '        value += 1', '    print(value)'
        )
    }
    if ($ChangeTests) {
        $file = "$demo\main.mojo"
        $source = [IO.File]::ReadAllText($file).Replace('1 + 1, 2', '1 + 1, 9').Replace('2 + 1, 4', '2 + 1, 3')
        [IO.File]::WriteAllText($file, $source)
    }
    if ($ChangeFile) {
        Set-Content -LiteralPath "$demo\geometry.mojo" -Encoding ASCII -Value "struct Changed:`r`n    pass"
    }
    try {
        $env:APPDATA = $profilePath
        $env:MOJOJO_UI_DUMP = $dump
        $env:MOJOJO_SKIP_UPDATE_CHECK = '1'
        $script:app = Start-Process -FilePath $Executable -ArgumentList ('"{0}"' -f $demo) -PassThru
    } finally {
        $env:APPDATA = $oldProfile
        $env:MOJOJO_UI_DUMP = $oldDump
        $env:MOJOJO_SKIP_UPDATE_CHECK = $oldSkipUpdate
    }
    Assert-WindowState '^editor '
    Start-Sleep -Milliseconds 400
}

function Get-SampleEditor([string]$Pattern) {
    $matchesFound = @(Get-VisibleEditors | Where-Object { $_ -match $Pattern })
    if ($matchesFound.Count -ne 1) { throw "Expected a single visible editor for $Pattern" }
    return [IntPtr]([long]([regex]::Match($matchesFound[0], 'hwnd=(\d+)').Groups[1].Value))
}

function Assert-Selections([IntPtr]$Editor, [int]$Primary, [string]$Expected) {
    $num = [int][SciDumpText]::Send($Editor, 2570, 0, 0)
    $main = [int][SciDumpText]::Send($Editor, 2575, 0, 0)
    $spans = @(for ($i = 0; $i -lt $num; $i++) {
        $anchor = [int][SciDumpText]::Send($Editor, 2579, [IntPtr]$i, 0)
        $caret = [int][SciDumpText]::Send($Editor, 2577, [IntPtr]$i, 0)
        "$anchor-$caret"
    })
    $actual = $spans -join ','
    if ($actual -ne $Expected -or $main -ne $Primary) {
        throw "Expected $Expected primary $Primary, got $actual primary $main"
    }
}

function Drag-Editor([IntPtr]$Editor, [int]$Start, [int]$End, [switch]$Alt) {
    $half = [int]([long][SciDumpText]::Send($Editor, 2279, 0, 0) / 2)
    $x1 = [int][SciDumpText]::Send($Editor, 2164, 0, [IntPtr]$Start)
    $y1 = [int][SciDumpText]::Send($Editor, 2165, 0, [IntPtr]$Start) + $half
    $x2 = [int][SciDumpText]::Send($Editor, 2164, 0, [IntPtr]$End)
    $y2 = [int][SciDumpText]::Send($Editor, 2165, 0, [IntPtr]$End) + $half
    & "$PSScriptRoot\drag_hit.ps1" -ProcessId $app.Id -Editor $Editor -Alt:$Alt -X1 $x1 -Y1 $y1 -X2 $x2 -Y2 $y2 -Steps 3
    Start-Sleep -Milliseconds 250
}

function Invoke-SampleClick([int]$X, [int]$Y, [switch]$Popup) {
    # Send to the sample's own handle so pointer movement or another window
    # cannot redirect a click during a long test run.
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class SampleClick {
    [DllImport("user32.dll")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
    [DllImport("user32.dll")] static extern uint GetDpiForWindow(IntPtr hwnd);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint pid);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr hwnd, uint msg, IntPtr wp, IntPtr lp);
    public static void Click(IntPtr hwnd, uint process, int x, int y, bool popup) {
        uint pid;
        if (popup) {
            hwnd = IntPtr.Zero;
            while ((hwnd = FindWindowEx(IntPtr.Zero, hwnd, "moJoJoPopupWindow", null)) != IntPtr.Zero) {
                GetWindowThreadProcessId(hwnd, out pid);
                if (pid == process && IsWindowVisible(hwnd)) break;
            }
        }
        GetWindowThreadProcessId(hwnd, out pid);
        if (hwnd == IntPtr.Zero || pid != process) throw new Exception("Sample window unavailable");
        var context = SetThreadDpiAwarenessContext(new IntPtr(-4));
        try {
            double scale = GetDpiForWindow(hwnd) / 96.0;
            var pos = new IntPtr(((int)Math.Round(y*scale) << 16) | (int)Math.Round(x*scale));
            PostMessageW(hwnd, 0x200, IntPtr.Zero, pos);
            PostMessageW(hwnd, 0x201, new IntPtr(1), pos);
            PostMessageW(hwnd, 0x202, IntPtr.Zero, pos);
        } finally { SetThreadDpiAwarenessContext(context); }
    }
}
"@
    if (-not $Popup -and [McInput]::GetForegroundWindow() -ne $app.MainWindowHandle) {
        # The native popup intentionally stays hidden for inactive applications.
        & "$PSScriptRoot\sendinput.ps1" -ProcessId $app.Id -Sequence ''
    }
    [SampleClick]::Click($app.MainWindowHandle, $app.Id, $X, $Y, [bool]$Popup)
    Start-Sleep -Milliseconds 300
}

function Click-Action([int]$Action, [int]$Argument = -1, [switch]$RightButton) {
    $pattern = if ($Argument -lt 0) { "^$Action " } else { "^$Action $Argument " }
    Assert-WindowState $pattern
    $hit = ((Get-Content $dump | Where-Object { $_ -match $pattern } | Select-Object -First 1) -split ' ')
    $x = [int]$hit[2] + [int]([int]$hit[4] / 2)
    $y = [int]$hit[3] + [int]([int]$hit[5] / 2)
    if ($HistoryOnly -or $DebugOnly -or $BreakpointsOnly) { Invoke-SampleClick $x $y; return }
    & "$PSScriptRoot\\drag_hit.ps1" -ProcessId $app.Id -X1 $x -X2 $x -Y1 $y -Y2 $y -Steps 1 -RightButton:$RightButton
    Start-Sleep -Milliseconds 300
}

function Click-PopupAction([int]$Action, [int]$Argument = -1) {
    $pattern = if ($Argument -lt 0) { "^p $Action " } else { "^p $Action $Argument " }
    Assert-WindowState $pattern
    $lines = Get-Content $dump
    $popup = (($lines -match '^popup ')[0] -split ' ')
    $hit = (($lines -match $pattern)[0] -split ' ')
    if ($HistoryOnly -or $BreakpointsOnly) {
        Invoke-SampleClick ([int]$hit[3] + [int]([int]$hit[5] / 2)) ([int]$hit[4] + [int]([int]$hit[6] / 2)) -Popup
        return
    }
    $x = [int]$popup[2] + [int]$hit[3] + [int]([int]$hit[5] / 2)
    $y = [int]$popup[3] + [int]$hit[4] + [int]([int]$hit[6] / 2)
    & "$PSScriptRoot\drag_hit.ps1" -ProcessId $app.Id -X1 $x -X2 $x -Y1 $y -Y2 $y -Steps 1
    Start-Sleep -Milliseconds 250
}

function Enter-ProfilePath([string]$File) {
    # Native common file dialog belongs to the disposable app. Never type into another window.
    $until = (Get-Date).AddSeconds(5)
    do {
        $window = [McInput]::GetForegroundWindow()
        [uint32]$owner = 0
        [void][McInput]::GetWindowThreadProcessId($window, [ref]$owner)
        if ($owner -eq $app.Id -and $window -ne $app.MainWindowHandle) { break }
        Start-Sleep -Milliseconds 100
    } while ((Get-Date) -lt $until)
    Start-Sleep -Milliseconds 400
    if ($owner -ne $app.Id -or $window -eq $app.MainWindowHandle -or [McInput]::GetForegroundWindow() -ne $window) {
        throw 'Expected a file dialog in the test IDE'
    }
    [McInput]::Chord([byte[]]@(17), 65)
    foreach ($ch in $File.ToCharArray()) {
        if ([McInput]::GetForegroundWindow() -ne $window) { throw 'File dialog lost focus' }
        [McInput]::TypeChar($ch)
        Start-Sleep -Milliseconds 8
    }
    Start-Sleep -Milliseconds 180
    [McInput]::Key(13, $false)
    [McInput]::Key(13, $true)
    Start-Sleep -Milliseconds 750
    if ([McInput]::GetForegroundWindow() -eq $window) { throw 'File dialog did not accept test path' }
}

function Assert-ScopeHighlights([int[]]$Expected) {
    $h = Get-SampleEditor 'def first'
    # SCI_INDICATORVALUEAT, INDIC_HIGHLIGHT. The fixture contains only ASCII.
    $hits = [regex]::Matches($scopeSample, 'item')
    for ($i = 0; $i -lt $hits.Count; $i++) {
        $lit = [long][SciDumpText]::Send($h, 2507, 2, [IntPtr]$hits[$i].Index) -ne 0
        if ($lit -ne ($i -in $Expected)) { throw "Wrong highlight at occurrence $i, expected $Expected" }
    }
}

function Wait-TestReport([string]$Counts) {
    $limit = (Get-Date).AddSeconds(90)
    do {
        if ($app.HasExited) { throw 'IDE exited while running tests' }
        $report = @(Get-Content -LiteralPath $dump | Where-Object { $_ -match '^tests finished ' })
        if ($report.Count) {
            if ($report[0] -ne "tests finished $Counts") { throw "Expected $Counts. Got $report. Inspect $dump" }
            # Read hit targets only after the sample has its normal window size.
            [void][McInput]::ShowWindow($app.MainWindowHandle, 9)
            Assert-WindowState '^editor '
            Write-Output "PASS $report"
            return
        }
        Start-Sleep -Milliseconds 120
    } while ((Get-Date) -lt $limit)
    throw "No test report. Inspect $dump"
}

function Wait-DebugPause {
    $deadline = (Get-Date).AddSeconds(60)
    do {
        if ($app.HasExited) { throw 'Editor exited during debug' }
        $lines = Get-Content -LiteralPath $dump
        if ($lines -match '^debug paused 0 ') { return }
        if ($lines -match '^debug idle 0 .+') { break }
        Start-Sleep -Milliseconds 100
    } while ((Get-Date) -lt $deadline)
    throw "No breakpoint hit. Inspect $dump"
}

function Assert-DebugCleanup([int]$OwnerId = $app.Id) {
    $suffix = '-{0:D10}' -f $OwnerId
    $sessionDirs = Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter "mojojo-debug-*$suffix"
    if ($sessionDirs) { throw "Debug session files left in $($sessionDirs.FullName)" }
}

function Open-LineProperties([int]$Line) {
    $h = Get-SampleEditor 'var doubled'
    $pos = [SciDumpText]::Send($h, 2167, [IntPtr]($Line - 1), 0)
    $y = [int][SciDumpText]::Send($h, 2165, 0, $pos) + 5
    $width = 1
    foreach ($m in 0..4) { $width += [int][SciDumpText]::Send($h,2243,[IntPtr]$m,0) }
    $hit = [SciDumpText]::Send($h,2022,[IntPtr]$width,[IntPtr]$y)
    $found = 1 + [int][SciDumpText]::Send($h,2166,$hit,0)
    if ($found -ne $Line) { throw "Gutter hit $found instead of $Line" }
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class SampleGutter {
    [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
    [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr hwnd, uint msg, IntPtr wp, IntPtr lp);
}
"@
    $old = [SampleGutter]::SetThreadDpiAwarenessContext([IntPtr](-4))
    try {
        [void][SampleGutter]::PostMessageW($h, 0x205, 0, [IntPtr](($y -shl 16) + 5))
    } finally {
        [void][SampleGutter]::SetThreadDpiAwarenessContext($old)
    }
    Assert-WindowState '^p 438 '
}

function Test-Breakpoints {
    Send-EditorKeys 'ctrl+home|down|down|down|down|ctrl+f8|ctrl+shift+f8'
    Assert-WindowState '^manager 0 0 1 '
    Click-PopupAction 438
    Send-EditorKeys 'text:value = 3|enter'
    Assert-WindowState '^manager 0 31 1 .+'
    Send-EditorKeys 'ctrl+a|text:value == 3'
    Click-PopupAction 437
    Click-PopupAction 442
    Assert-WindowState '^bp 5 on pause once value == 3\|$'
    Send-EditorKeys 'ctrl+home|enter'
    Assert-WindowState '^bp 6 on pause once value == 3\|$'
    Send-EditorKeys 'ctrl+z'
    Assert-WindowState '^bp 5 on pause once value == 3\|$'
    Open-LineProperties 6
    Send-EditorKeys 'text:value % 2 == 1|tab|text:doubled'
    Click-PopupAction 436
    Send-EditorKeys 'enter'
    Assert-WindowState '^bp 6 on log keep value % 2 == 1\|doubled$'
    Send-EditorKeys 'ctrl+shift+f8'
    Click-PopupAction 434 1
    if ($TestScreenshot) {
        Start-Sleep -Milliseconds 250
        & "$PSScriptRoot\screenshot.ps1" -ProcessId $app.Id -Out $TestScreenshot
    }
    Click-PopupAction 435 1
    Send-EditorKeys 'enter'
    Assert-WindowState '^bp 6 off log keep '
    Restart-Editor
    Assert-WindowState '^bp 6 off log keep '
    Send-EditorKeys 'ctrl+shift+f8'
    Click-PopupAction 435 1
    Click-PopupAction 441
    Assert-EditorCaret 'main.mojo' 6 1
    Send-EditorKeys 'shift+f9'
    Wait-DebugPause
    Assert-WindowState '^frame 5 '
    Assert-WindowState '^local value 3$'
    Assert-WindowState '^points 1$'
    Assert-WindowState '^debug-output .*doubled = 2'
    Click-Action 433
    Assert-WindowState '^muted$'
    Click-Action 433
    Assert-WindowState '^muted$' $false
    Send-EditorKeys 'ctrl+home|down|down|down'
    Assert-EditorCaret 'main.mojo' 4 1
    Send-EditorKeys 'ctrl+f8'
    Assert-WindowState '^bp 4 on pause keep '
    Send-EditorKeys 'f9'
    Assert-WindowState '^frame 4 '
    Assert-WindowState '^local value 3$'
    Assert-WindowState '^debug-output .*doubled = 6'
    Send-EditorKeys 'ctrl+shift+f8|delete|enter'
    Assert-WindowState '^points 1$'
    Send-EditorKeys 'f9'
    Assert-WindowState '^debug idle 0 .* 0$'
    Assert-WindowState '^debug-output .*doubled = 10'
    Assert-WindowState '^debug-output .*doubled = (4|8|12)(\s|$)' $false
    Assert-DebugCleanup
    Send-EditorKeys 'ctrl+shift+f8|delete|enter'
    Assert-WindowState '^points 0$'
    Restart-Editor -DebugLoop
    Send-EditorKeys 'ctrl+home|down|down|down|shift+f9'
    $suffix = '-{0:D10}' -f $app.Id
    $deadline = (Get-Date).AddSeconds(60)
    do {
        $child = Get-Process -Name mojojo_debug -ErrorAction SilentlyContinue | Where-Object {
            $_.Path -like "*\mojojo-debug-*$suffix\mojojo_debug.exe"
        }
        if ($child) { break }
        if ($app.HasExited -or (Get-Content $dump) -match '^debug idle 0 .+') { throw "Debug loop did not launch. Inspect $dump" }
        Start-Sleep -Milliseconds 100
    } while ((Get-Date) -lt $deadline)
    if (-not $child) { throw 'No running Mojo program' }
    Start-Sleep -Milliseconds 500
    Send-EditorKeys 'ctrl+f8'
    Wait-DebugPause
    Assert-WindowState '^frame 4 '
    Assert-WindowState '^local value [1-9][0-9]+$'
    Send-EditorKeys 'ctrl+f2'
    Assert-WindowState '^debug idle '
    Assert-DebugCleanup
    Write-Output 'PASS edits, undo, conditional pauses, logpoints, remove once hit, syntax errors, mute, persistence, gutter, navigation and live changes'
}

function Test-Debugger {
    Send-EditorKeys 'ctrl+home|down|down|down|ctrl+f8'
    Assert-WindowState '^points 1$'
    Restart-Editor
    Assert-WindowState '^points 1$'
    Send-EditorKeys 'shift+f9'
    Wait-DebugPause
    Assert-WindowState '^frame 4 '
    Assert-WindowState '^local sum 21$'
    Assert-EditorCaret 'main.mojo' 4 1
    $editor = Get-SampleEditor 'def total'
    $marks = [long][SciDumpText]::Send($editor, 2046, [IntPtr]3, 0)
    if (($marks -band 1792) -ne 1792) { throw "Expected breakpoint, highlight and instruction arrow, got $marks" }
    Click-Action 428 1
    Assert-WindowState '^debug paused 1 '
    Assert-WindowState '^local seed 13$'
    Click-Action 428 0
    Assert-WindowState '^local sum 21$'
    Send-EditorKeys 'end|ctrl+left|alt+f8'
    Assert-WindowState '^watch scale 2$'
    $lineStart = [long][SciDumpText]::Send($editor, 2167, [IntPtr]3, 0)
    [void][SciDumpText]::Send($editor, 2160, [IntPtr]($lineStart + 17), [IntPtr]($lineStart + 28))
    Send-EditorKeys 'alt+f8'
    Assert-WindowState '^watch sum \* scale 42$'
    if ($TestScreenshot) {
        Start-Sleep -Milliseconds 350
        & "$PSScriptRoot\screenshot.ps1" -ProcessId $app.Id -Out $TestScreenshot
    }
    Send-EditorKeys 'f8'
    Assert-WindowState '^frame 5 '
    Assert-WindowState '^local result 42$'
    Assert-EditorCaret 'main.mojo' 5 1
    Send-EditorKeys 'f9'
    Assert-WindowState '^debug idle 0 .* 0$'
    Assert-WindowState '^debug-output 42$'
    Click-Action 33 1
    Assert-WindowState '^429 0 ' $false
    Assert-DebugCleanup
    Send-EditorKeys 'ctrl+home|down|down|down|ctrl+f8|down|down|down|down|down|ctrl+f8|shift+f9'
    Wait-DebugPause
    Assert-EditorCaret 'main.mojo' 9 1
    Send-EditorKeys 'f7'
    Assert-WindowState '^frame [12] total$'
    Send-EditorKeys 'shift+f8'
    Assert-WindowState '^local seed 13$'
    Send-EditorKeys 'ctrl+f2'
    Assert-WindowState '^debug idle '
    Assert-DebugCleanup
    Restart-Editor
    Send-EditorKeys 'shift+f9'
    Wait-DebugPause
    Assert-WindowState '^watch sum \* scale \?$'
    Assert-EditorCaret 'main.mojo' 9 1
    $previous = $app.Id
    Restart-Editor
    Assert-DebugCleanup $previous
    Write-Output 'PASS breakpoint persistence, source navigation, frames, locals, watches, step over/into/out, console, resume, stop and cleanup'
}

function Test-History {
    Send-EditorKeys 'ctrl+shift+a|text:Run Mojo Tests|enter'
    Assert-WindowState '^tests running '
    $size = (Get-Content $dump -First 1)
    [void][McInput]::ShowWindow($app.MainWindowHandle, 6)
    Start-Sleep -Milliseconds 500
    if ((Get-Content $dump -First 1) -ne $size) { throw 'Minimized run lost its layout' }
    Wait-TestReport '2 1 0 1'
    Restart-Editor -ChangeTests
    Assert-TabTitle 'main.mojo'
    Send-EditorKeys 'ctrl+shift+a|text:Run Mojo Tests|enter'
    Assert-WindowState '^tests running '
    Wait-TestReport '2 1 0 0'
    $reports = @(Get-ChildItem "$profilePath\moJoJo\test-history" -Filter *.mjr -Recurse)
    if ($reports.Count -ne 2) { throw "Expected two reports, got $($reports.Count)" }
    Click-Action 403
    Assert-WindowState '^p 404 1 '
    Click-PopupAction 404
    Assert-WindowState '^history 3 1 1$'
    Assert-WindowState '^394 ' $false
    Assert-WindowState '^395 ' $false
    Assert-WindowState '^398 ' $false
    Click-Action 409
    Assert-WindowState '^393 0 '
    Assert-WindowState '^393 1 '
    Assert-WindowState '^393 2 ' $false
    Click-Action 396
    Assert-WindowState '^393 1 ' $false
    Click-Action 396
    Assert-WindowState '^393 2 '
    Write-Output 'PASS changes-only filter, failed-only filter and minimized layout'
    Click-Action 408
    Assert-WindowState '^history ' $false
    Assert-WindowState '^394 '
    Assert-WindowState '^395 '
    Write-Output 'PASS report comparison, read-only archive, back to live results'
    Restart-Editor
    Send-EditorKeys 'ctrl+shift+a|text:Show Test History|enter'
    Assert-WindowState '^p 404 0 '
    Assert-WindowState '^p 404 1 '
    Assert-WindowState '^p 407 '
    Click-PopupAction 404
    Assert-WindowState '^history 3 1 1$'
    Click-Action 393 0
    Assert-EditorCaret 'main.mojo' 4 17
    if ($TestScreenshot) {
        Start-Sleep -Seconds 2
        & "$PSScriptRoot\screenshot.ps1" -ProcessId $app.Id -Out $TestScreenshot
    }
    Click-Action 405
    Assert-WindowState '^p 406 0 ' $false
    Assert-WindowState '^p 406 1 '
    Click-PopupAction 406
    Assert-WindowState '^history 3 1 1$'
    Click-Action 403
    Assert-WindowState '^p 404 1 '
    Click-PopupAction 404 1
    Assert-WindowState '^history 0 0 0$'
    Assert-WindowState '^tests finished 2 1 0 1$'
    Click-Action 393 1
    Assert-EditorCaret 'main.mojo' 7 17
    if (@(Get-ChildItem "$profilePath\moJoJo\test-history" -Filter *.mjr -Recurse).Count -ne 2) { throw 'Viewing history saved another report' }
    Write-Output 'PASS workspace restart, manual baseline, older assertion location and no duplicate reports'
}

function Test-ProjectRunner {
    Send-EditorKeys 'ctrl+shift+a|text:Run All Project Tests|enter'
    Assert-WindowState '^tests running '
    Wait-TestReport '2 2 0 1'
    Assert-WindowState '^suites 2 2 0'
    Assert-WindowState '^401 1 '
    Click-Action 393 1
    Assert-EditorCaret 'test_math.mojo' 7 17
    $first = Get-SampleEditor '5 - 2, 7'
    if (([long][SciDumpText]::Send($first, 2046, 5, 0) -band 64) -eq 0) { throw 'Missing failure marker after opening file' }
    if ([long][SciDumpText]::Send($first, 2152, 0, 0) -ne 0) { throw 'Short test file scrolled past declaration' }
    if ($TestScreenshot) {
        Start-Sleep -Seconds 6
        & "$PSScriptRoot\screenshot.ps1" -ProcessId $app.Id -Out $TestScreenshot
    }
    Click-Action 401 0
    Assert-WindowState '^398 0 ' $false
    Click-Action 393 2
    Assert-EditorCaret 'test_math.mojo' 4 17
    $second = Get-SampleEditor '1 \+ 2, 8'
    if ($first -eq $second) { throw 'Duplicate test files opened in the same editor' }
    Click-Action 401 0
    Click-Action 396
    Assert-WindowState '^398 3 ' $false
    Assert-WindowState '^398 1 '
    Assert-WindowState '^398 2 '
    Click-Action 393 2
    Assert-EditorCaret 'test_math.mojo' 4 17
    Send-EditorKeys 'end|left|backspace|text:3|esc'
    Assert-TabTitle 'test_math.mojo' $true
    Click-Action 394
    Assert-WindowState '^tests running '
    Wait-TestReport '1 1 2 1'
    Assert-WindowState '^suites 2 2 0'
    if ((Get-Content "$demo\polar\test_math.mojo" -Raw) -notmatch '1 \+ 2, 3') { throw 'Wrong duplicate saved' }
    if ((Get-Content "$demo\cartesian\test_math.mojo" -Raw) -notmatch '5 - 2, 7') { throw 'Unrelated suite changed' }
    Write-Output 'PASS project discovery, exclusions, file groups, navigation, duplicate names and per-file retry'
    if (-not (Select-String -LiteralPath $dump -Pattern '^398 3 ' -Quiet)) { Click-Action 401 0 }
    Click-Action 398 3
    Assert-WindowState '^tests running '
    Wait-TestReport '1 0 1 -1'
    Assert-WindowState '^suites 1 1 0'
    Click-Action 393 1
    if ((Get-SampleEditor '5 - 2, 3') -ne $second) { throw 'Single test rerun used wrong file' }
    Set-Content -LiteralPath "$demo\invalid.mojo" -Value "def test_invalid() raises:`n    var n: Int = unknown_symbol" -Encoding ASCII
    Send-EditorKeys 'ctrl+shift+a|text:Run All Project Tests|enter'
    Assert-WindowState '^tests running '
    Wait-TestReport '3 2 0 0'
    Assert-WindowState '^suites 3 3 0'
    Click-Action 393 0
    Assert-TabTitle 'invalid.mojo'
    Write-Output 'PASS failed compilation shown, subsequent suites still run'
    Click-Action 395
    Assert-WindowState '^tests running '
    Send-EditorKeys 'vk:120'
    Assert-WindowState '^tests stopped '
    Start-Sleep -Seconds 2
    Assert-WindowState '^tests stopped '
    Write-Output 'PASS stop cancels pending project tests'
    # cartesian is the first visible directory. The broken root suite and polar are outside its scope.
    Click-Action 32 0 -RightButton
    Click-PopupAction 400
    Assert-WindowState '^tests running '
    Wait-TestReport '1 1 0 1'
    Assert-WindowState '^suites 1 1 0'
    Click-Action 402 0
    Assert-WindowState '^tests running '
    Wait-TestReport '1 1 0 1'
    Assert-WindowState '^401 0 ' $false
    Write-Output 'PASS folder scope and file rerun'
}

function Test-MojoRunner {
    Send-EditorKeys 'ctrl+shift+a|text:Run Mojo Tests|enter'
    Assert-WindowState '^tests running '
    Wait-TestReport '2 1 0 1'
    Assert-WindowState '^393 2 '
    $h = Get-SampleEditor 'test_distance'
    if (([long][SciDumpText]::Send($h, 2046, 5, 0) -band 64) -eq 0) { throw 'Missing failure marker' }
    if ($TestScreenshot) {
        Start-Sleep -Seconds 6
        & "$PSScriptRoot\screenshot.ps1" -ProcessId $app.Id -Out $TestScreenshot
    }
    Click-Action 396
    Assert-WindowState '^393 0 ' $false
    Assert-WindowState '^393 2 ' $false
    Click-Action 393 1
    Assert-EditorCaret 'main.mojo' 7 17
    if ($h -ne (Get-SampleEditor 'test_distance')) { throw 'Assertion opened a duplicate editor for the same file' }
    Click-Action 397
    Assert-WindowState '^tests finished 2 1 0 -1'
    Send-EditorKeys 'ctrl+shift+n|text:geometry.mojo|enter'
    Assert-TabTitle 'geometry.mojo'
    Click-Action 394
    Assert-WindowState '^tests running '
    Wait-TestReport '0 1 2 1'
    Click-Action 393 1
    Assert-EditorCaret 'main.mojo' 7 17
    Send-EditorKeys 'end|left|backspace|text:3|esc'
    Assert-TabTitle 'main.mojo' $true
    Click-Action 394
    Assert-WindowState '^tests running '
    Wait-TestReport '1 0 2 -1'
    Assert-WindowState '^394 ' $false
    if (([long][SciDumpText]::Send($h, 2046, 5, 0) -band 64) -ne 0) { throw 'Stale failure marker' }
    if (([long][SciDumpText]::Send($h, 2046, 2, 0) -band 128) -eq 0) { throw 'Missing skipped marker' }
    Assert-TabTitle 'main.mojo'
    if ((Get-Content "$demo\main.mojo" -Raw) -notmatch '2 \+ 1, 3') { throw 'Rerun did not save the fix' }
    Click-Action 398 0
    Assert-WindowState '^tests running '
    Wait-TestReport '1 0 2 -1'
    Click-Action 393 0
    Assert-EditorCaret 'main.mojo' 3 1
    Write-Output 'PASS native suite, failures only, assertion navigation, original target, save fix and rerun'
    Send-EditorKeys 'ctrl+shift+n|text:geometry.mojo|enter|ctrl+shift+a|text:Run Mojo Tests|enter'
    Assert-WindowState '^tests running '
    Wait-TestReport '2 0 0 -1'
    Click-Action 393 1
    Assert-EditorCaret 'geometry.mojo' 6 1
    Click-Action 395
    Assert-WindowState '^tests running '
    Send-EditorKeys 'vk:120'
    Assert-WindowState '^tests stopped '
    Write-Output 'PASS temporary suite without main, rerun and stop'
}

function Test-Imports {
    Send-EditorKeys 'ctrl+shift+n|text:main.mojo:6:12|enter|alt+f7'
    Assert-WindowState '^138 2 '
    Assert-WindowState '^138 3 ' $false
    Send-EditorKeys 'shift+esc|ctrl+b'
    Assert-EditorCaret 'alpha.mojo' 1 1
    Send-EditorKeys 'ctrl+shift+n|text:main.mojo:6:21|enter|ctrl+b'
    Assert-EditorCaret 'beta.mojo' 1 1
    Send-EditorKeys 'end|left|left|alt+f7'
    Assert-WindowState '^138 0 '
    Assert-WindowState '^138 1 ' $false
    Send-EditorKeys 'shift+esc|ctrl+shift+n|text:main.mojo:6:12|enter|f2'
    Assert-WindowState '^popup 9 '
    Send-EditorKeys 'ctrl+a|text:AliasPoint|enter'
    Assert-WindowState '^popup ' $false
    Assert-TabTitle 'main.mojo' $true
    $view = Get-VisibleEditors
    if ($view -notmatch 'Point as AliasPoint' -or $view -notmatch 'print\(AliasPoint\(\), b.Point\(\)\)' -or
        $view -notmatch 'other\(Vec: Int\)' -or [regex]::Matches($view, 'AliasPoint').Count -ne 2) {
        throw "Import alias rename changed unrelated references $view"
    }
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    if ([IO.File]::ReadAllText("$demo\main.mojo") -ne $imports) { throw 'Alias rename wrote changes to disk' }
    Write-Output 'PASS module aliases, multiline imports, targeted usages, alias-only rename and undo'
}

function Test-Scopes {
    Send-EditorKeys 'ctrl+shift+n|text:main.mojo:4:14|enter'
    Assert-ScopeHighlights @(2,4)
    Send-EditorKeys 'ctrl+home|down|end|ctrl+b'
    Assert-EditorCaret 'main.mojo' 1 11
    Assert-ScopeHighlights @(0,1,3,5)
    Send-EditorKeys 'alt+f7'
    Assert-WindowState '^138 2 '
    Assert-WindowState '^138 3 ' $false
    Click-Action 138
    Assert-EditorCaret 'main.mojo' 2 17
    Send-EditorKeys 'shift+esc|ctrl+home|down|down|down|down|end|left|ctrl+shift+i'
    Assert-WindowState '^popup 27 '
    Send-EditorKeys 'enter'
    Assert-EditorCaret 'main.mojo' 4 13
    Assert-ScopeHighlights @(2,4)
    Send-EditorKeys 'alt+f7'
    Assert-WindowState '^138 0 '
    Assert-WindowState '^138 1 ' $false
    Send-EditorKeys 'shift+esc|f2|ctrl+a|text:total|enter'
    Assert-WindowState '^popup 9 '
    Send-EditorKeys 'ctrl+a|text:if|enter'
    Assert-WindowState '^popup 9 '
    Send-EditorKeys 'ctrl+a|text:innerValue|enter'
    Assert-WindowState '^popup ' $false
    Assert-TabTitle 'main.mojo' $true
    $edited = Get-VisibleEditors
    if ($edited -notmatch 'var innerValue = item' -or $edited -notmatch 'print\(innerValue\)' -or
        [regex]::Matches($edited, 'innerValue').Count -ne 2) { throw "Wrong local rename $edited" }
    if ([IO.File]::ReadAllText("$demo\main.mojo") -ne $scopeSample) { throw 'Local rename wrote to disk' }
    Send-EditorKeys 'ctrl+home|down|down|down|down|end|left|ctrl+b'
    Assert-EditorCaret 'main.mojo' 4 13
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    if ((Get-VisibleEditors) -match 'innerValue') { throw 'Local rename needed more than one undo' }
    Write-Output 'PASS Ctrl+B, Quick Definition, shadowed references, collision checks and local undo'
    Send-EditorKeys 'ctrl+home|down|end|f2|ctrl+a|text:outerValue|enter'
    Assert-WindowState '^popup ' $false
    $edited = Get-VisibleEditors
    if ([regex]::Matches($edited, 'outerValue').Count -ne 4 -or $edited -notmatch 'var item = outerValue' -or
        $edited -notmatch 'other\(item: Int\)' -or $edited -notmatch '"item"\) # item') { throw "Wrong parameter rename $edited" }
    Send-EditorKeys 'ctrl+z|ctrl+home|down|end|text: # item|esc|ctrl+home|down|end|alt+f7'
    Assert-WindowState '^138 0 ' $false
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    Write-Output 'PASS parameter rename skips sibling, shadow, comments and strings'
    Send-EditorKeys 'ctrl+alt+insert|text:def demo(name: String):|esc|enter|text:print(name)|esc|end|left|ctrl+b'
    Assert-EditorCaret 'untitled-1.mojo' 1 10
    Send-EditorKeys 'alt+f7'
    Assert-WindowState '^138 0 '
    Assert-WindowState '^138 1 ' $false
    Click-Action 138
    Assert-EditorCaret 'untitled-1.mojo' 2 11
    Send-EditorKeys 'shift+esc|ctrl+shift+i'
    Assert-WindowState '^popup 27 '
    Send-EditorKeys 'enter'
    Assert-EditorCaret 'untitled-1.mojo' 1 10
    Send-EditorKeys 'ctrl+a|delete|ctrl+z'
    $undos = 8
    $app.Refresh()
    while ($app.MainWindowTitle.StartsWith('untitled-1.mojo *')) {
        Send-EditorKeys 'ctrl+z'
        $app.Refresh()
        if (--$undos -lt 0) { throw 'Unable to undo temporary test file' }
    }
    Write-Output 'PASS untitled buffer navigation and references'
}

function Test-Keymap {
    $cfg = Join-Path $profilePath 'moJoJo\keymap.cfg'
    Send-EditorKeys 'ctrl+home|ctrl+shift+a|text:/keymap|enter'
    Assert-WindowState '^p 388 '
    Send-EditorKeys 'text:Extend Selection|enter|ctrl+s'
    Assert-WindowState '^p 386 1 '
    Send-EditorKeys 'esc|ctrl+f|enter|ctrl+shift+8'
    Assert-WindowState '^p 386 0 '
    Send-EditorKeys 'enter|esc'
    Assert-WindowState '^popup ' $false
    if (Test-Path -LiteralPath $cfg) { throw 'Cancelled binding was persisted' }
    Send-EditorKeys 'ctrl+w'
    Assert-EditorCaret 'main.mojo' 1 1 4
    Send-EditorKeys 'ctrl+home|ctrl+alt+s|text:Ctrl+W'
    Click-PopupAction 381
    Send-EditorKeys 'ctrl+shift+8|enter|enter'
    Assert-WindowState '^popup ' $false
    if (-not (Test-Path -LiteralPath $cfg)) { throw 'Shortcut file was not written' }
    Send-EditorKeys 'ctrl+home|ctrl+w'
    Assert-EditorCaret 'main.mojo' 1 1
    Send-EditorKeys 'ctrl+shift+8'
    Assert-EditorCaret 'main.mojo' 1 1 4
    Restart-Editor
    Send-EditorKeys 'ctrl+home|ctrl+shift+8'
    Assert-EditorCaret 'main.mojo' 1 1 4
    Send-EditorKeys 'ctrl+home|ctrl+shift+a|text:/keymap|enter'
    $backup = Join-Path (Resolve-Path $root).Path 'shortcuts.cfg'
    Click-PopupAction 391
    Enter-ProfilePath $backup
    if ((Get-Content $backup -Raw) -ne (Get-Content $cfg -Raw)) { throw 'Wrong exported shortcuts' }
    Click-PopupAction 389
    Send-EditorKeys 'ctrl+shift+8'
    Assert-WindowState '^p 381 0 '
    Assert-WindowState '^p 381 1 ' $false
    Click-PopupAction 384
    Click-PopupAction 91
    Send-EditorKeys 'esc|ctrl+w'
    Assert-EditorCaret 'main.mojo' 1 1 4
    Assert-TabTitle 'main.mojo'
    if ((Get-Content $cfg -Raw).Trim() -ne 'keymap-v1') { throw 'Reset did not restore defaults' }
    Send-EditorKeys 'ctrl+home|ctrl+alt+s'
    Click-PopupAction 390
    Enter-ProfilePath $backup
    Click-PopupAction 98
    Send-EditorKeys 'ctrl+shift+8'
    Assert-EditorCaret 'main.mojo' 1 1 4
    Send-EditorKeys 'ctrl+home|ctrl+alt+s|text:Extend Selection|enter|ctrl+shift+w'
    Assert-WindowState '^p 386 1 '
    Click-PopupAction 386
    Click-PopupAction 98
    Send-EditorKeys 'ctrl+shift+w'
    Assert-EditorCaret 'main.mojo' 1 1 4
    Send-EditorKeys 'ctrl+home|ctrl+alt+s'
    Click-PopupAction 385
    Click-PopupAction 98
    Send-EditorKeys 'ctrl+w|ctrl+shift+w'
    Assert-EditorCaret 'main.mojo' 1 1
    Assert-TabTitle 'main.mojo'
    Write-Output 'PASS Keymap search, conflict, cancel, assign, restart, reset, export, import and reassign'
}

function Test-FindCarets {
    $h = Get-SampleEditor 'alphabet'
    Send-EditorKeys 'ctrl+home|alt+j|ctrl+f'
    Assert-WindowState '^378 '
    Assert-WindowState '^379 '
    foreach ($pos in 0,6,15,21,27) {
        if ([long][SciDumpText]::Send($h, 2507, 3, [IntPtr]$pos) -eq 0) { throw "Find missed highlight at $pos" }
    }
    Send-EditorKeys 'ctrl+alt+shift+j'
    Assert-WindowState '^115 ' $false
    if ([long][SciDumpText]::Send($h, 2507, 3, 15) -ne 0) { throw 'Stale Find highlights' }
    Assert-Selections $h 4 '0-5,6-11,15-20,21-26,27-32'
    Send-EditorKeys 'esc|ctrl+home|ctrl+f|alt+w|ctrl+alt+shift+j'
    Assert-Selections $h 3 '0-5,15-20,21-26,27-32'
    Send-EditorKeys 'esc|ctrl+home|ctrl+f|alt+c'
    Click-Action 379
    Assert-Selections $h 2 '0-5,15-20,27-32'
    Write-Output 'PASS prefilled Ctrl+F, all matches, whole words, case, keyboard and mouse'

    Send-EditorKeys 'esc|ctrl+home|ctrl+f|ctrl+a|text:имя|ctrl+alt+shift+j'
    Assert-Selections $h 1 '46-52,62-68'
    Send-EditorKeys 'esc|ctrl+home|ctrl+f|alt+w|alt+x|ctrl+a|text:a.ph[a]|ctrl+alt+shift+j'
    Assert-Selections $h 3 '0-5,6-11,15-20,27-32'
    Write-Output 'PASS Unicode word boundary and regular-expression selection'

    Send-EditorKeys 'esc|ctrl+home|ctrl+r|ctrl+a|text:^|tab|text:>>'
    Click-Action 119
    $view = Get-VisibleEditors
    if ([regex]::Matches($view, '>>').Count -ne 5 -or $view -notmatch '>>имя') {
        throw "Bad line-start replacement. $($view.Substring(0,120))"
    }
    Send-EditorKeys 'esc|ctrl+z'
    Assert-TabTitle 'main.mojo'
    if ((Get-VisibleEditors) -match '>>') { throw 'Undo after Replace All left changes' }
    Send-EditorKeys 'ctrl+h'
    Assert-WindowState '^119 '
    Send-EditorKeys 'esc'
    Write-Output 'PASS Ctrl+R, Ctrl+H, zero-width regex Replace All and single-step undo'

    # The selection is captured before incremental Find moves the caret.
    [void][SciDumpText]::Send($h, 2160, 20, 6)
    Send-EditorKeys 'ctrl+f|alt+s|ctrl+a|text:alpha'
    Assert-Selections $h 0 '6-11'
    if ([long][SciDumpText]::Send($h, 2507, 2, 0) -ne 0) { throw 'Word highlights during Find' }
    foreach ($pos in 0,27) {
        if ([long][SciDumpText]::Send($h, 2507, 3, [IntPtr]$pos) -ne 0) { throw "Outside match at $pos" }
    }
    Send-EditorKeys 'shift+enter'
    Assert-Selections $h 0 '15-20'
    Send-EditorKeys 'enter'
    Assert-Selections $h 0 '6-11'
    Click-Action 392
    if ([long][SciDumpText]::Send($h, 2507, 3, 27) -eq 0) { throw 'Missing whole-file result' }
    Click-Action 392
    Send-EditorKeys 'ctrl+alt+shift+j'
    Assert-Selections $h 1 '6-11,15-20'
    if ([long][SciDumpText]::Send($h, 2507, 4, 15) -ne 0) { throw 'Selection marks survived Esc' }
    Write-Output 'PASS selection bounds, reverse wrap, mouse toggle and select all'

    Send-EditorKeys 'esc'
    [void][SciDumpText]::Send($h, 2160, 6, 20)
    Send-EditorKeys 'ctrl+r|alt+s|ctrl+a|text:(al)(pha)|tab|text:$2_$1_$$|enter'
    Assert-Selections $h 0 '18-23'
    Click-Action 119
    $view = Get-VisibleEditors
    if ($view -cnotmatch 'alpha pha_al_\$bet pha_al_\$ Alpha alpha') {
        throw "Incorrect group replacement. $($view.Substring(0,110))"
    }
    if ([long][SciDumpText]::Send($h, 2507, 4, 25) -eq 0 -or [long][SciDumpText]::Send($h, 2507, 4, 26) -ne 0) {
        throw 'Find scope did not grow with replacement'
    }
    Send-EditorKeys 'esc|ctrl+z|ctrl+z'
    Assert-TabTitle 'main.mojo'
    Write-Output 'PASS $$, $1 and $2 in Replace and Replace All, growth, undo'

    [void][SciDumpText]::Send($h, 2160, 38, 61)
    Send-EditorKeys 'ctrl+r|ctrl+a|text:(имя)|tab|text:$2|enter'
    Assert-WindowState '^118 ' $false
    Assert-WindowState '^119 ' $false
    Assert-TabTitle 'main.mojo'
    if ((Get-VisibleEditors) -cnotmatch 'имя имя_2 имя') { throw 'Invalid group changed the file' }
    Write-Output 'PASS missing capture blocks both buttons and Enter'
    Send-EditorKeys 'ctrl+a|text:[$0]'
    Assert-WindowState '^119 '
    Click-Action 119
    $view = Get-VisibleEditors
    if ($view -cnotmatch '\[имя\] \[имя\]_2 имя') { throw "Bad Unicode replacement. $($view.Substring(0,120))" }
    Send-EditorKeys 'esc|ctrl+z|ctrl+home|ctrl+r|ctrl+a|text:xy|alt+down'
    Assert-Selections $h 0 '46-52'
    Send-EditorKeys 'alt+up'
    Assert-Selections $h 0 '34-36'
    Send-EditorKeys 'tab|text:zzz|alt+down|enter'
    $view = Get-VisibleEditors
    if ($view -cnotmatch '\[xy\]') { throw "Bad replacement history. $($view.Substring(0,120))" }
    Send-EditorKeys 'esc|ctrl+z'
    Assert-TabTitle 'main.mojo'
    Write-Output 'PASS multiline Unicode range and independent query and replacement history'

    [void][SciDumpText]::Send($h, 2160, 6, 20)
    Send-EditorKeys 'ctrl+r|alt+x|alt+s|ctrl+a|text:alpha|tab|text:$1'
    Click-Action 119
    $view = Get-VisibleEditors
    if ($view -cnotmatch 'alpha \$1bet \$1 Alpha alpha') { throw "Bad literal replacement. $($view.Substring(0,120))" }
    Send-EditorKeys 'esc|ctrl+z'
    Assert-TabTitle 'main.mojo'
    Write-Output 'PASS literal dollar text and shrinking selection'
}

function Test-CaretCommands {
    $h = Get-SampleEditor 'alphabet'
    Send-EditorKeys 'ctrl+home|alt+j'
    Assert-Selections $h 0 '0-5'
    Send-EditorKeys 'alt+j'
    Assert-Selections $h 1 '0-5,15-20'
    Send-EditorKeys 'f3'
    Assert-Selections $h 1 '0-5,27-32'
    Send-EditorKeys 'shift+f3'
    Assert-Selections $h 1 '0-5,15-20'
    Send-EditorKeys 'alt+j'
    Assert-Selections $h 2 '0-5,15-20,27-32'
    Send-EditorKeys 'alt+shift+j'
    Assert-Selections $h 1 '0-5,15-20'
    Send-EditorKeys 'ctrl+home|down|down|down|ctrl+alt+shift+j'
    Assert-Selections $h 1 '46-52,62-68'
    Send-EditorKeys 'esc'
    Assert-Selections $h 0 '68-68'
    Send-EditorKeys 'ctrl+end|left|left|ctrl+alt+shift+j'
    if ([long][SciDumpText]::Send($h, 2570, 0, 0) -ne 300) { throw 'Not all matches selected' }
    Send-EditorKeys 'text:9'
    $view = Get-VisibleEditors
    if ([regex]::Matches($view, '9 ').Count -ne 300 -or $view -match 'item ') { throw 'Incomplete multi-edit' }
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    if ([regex]::Matches((Get-VisibleEditors), 'item ').Count -ne 300) { throw 'Multi-edit undo failed' }
    Write-Output 'PASS occurrences, F3 skip/return, Cyrillic, whole words, 300 replacements and one Undo'

    [void][SciDumpText]::Send($h, 2160, 0, 46)
    Send-EditorKeys 'alt+shift+g'
    Assert-Selections $h 2 '32-32,36-36,44-44'
    Send-EditorKeys 'esc'
    Assert-Selections $h 0 '44-44'
    [void][SciDumpText]::Send($h, 2160, 4, 4)
    Send-EditorKeys 'ctrl|ctrl+down'
    Assert-Selections $h 1 '4-4,36-36'
    Send-EditorKeys 'ctrl+shift+a|text:Clone Caret Below|enter'
    Assert-Selections $h 2 '4-4,36-36,42-42'
    Send-EditorKeys 'ctrl|ctrl+up'
    Assert-Selections $h 1 '4-4,36-36'
    Send-EditorKeys 'esc'
    Write-Output 'PASS line ends, double Ctrl, clone action and short lines'

    [void][SciDumpText]::Send($h, 2160, 4, 4)
    Send-EditorKeys 'alt+shift+insert'
    Assert-WindowState '^374 0 '
    Send-EditorKeys 'shift+down|shift+down'
    if ([long][SciDumpText]::Send($h, 2570, 0, 0) -ne 3) { throw 'Not a 3-line rectangle' }
    if ([long][SciDumpText]::Send($h, 2581, 1, 0) -ne 2) {
        foreach ($op in @(2597,2589,2591,2593,2595,2577,2579,2581,2583,2129)) {
            $values = @(0,1,2 | ForEach-Object { [long][SciDumpText]::Send($h, $op, [IntPtr]$_, 0) })
            Write-Output "SCI $op = $values"
        }
        throw 'Missing virtual space on short line'
    }
    Send-EditorKeys 'text:9'
    $view = Get-VisibleEditors
    if ($view -notmatch 'alph9a' -or $view -notmatch 'xy  9' -or $view -notmatch 'abcd9ef') { throw "Bad column edit: $($view.Substring(0,120))" }
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    Send-EditorKeys 'ctrl+shift+n|text:geometry.mojo|enter'
    Assert-TabTitle 'geometry.mojo'
    Assert-WindowState '^374 0 ' $false
    Send-EditorKeys 'ctrl+tab'
    Assert-WindowState '^374 0 '
    Send-EditorKeys 'ctrl+home|ctrl+shift+end'
    if ([long][SciDumpText]::Send($h, 2570, 0, 0) -ne 5) { throw 'Document rectangle missed lines' }
    Send-EditorKeys 'esc|alt+shift+insert'
    Assert-WindowState '^374 0 ' $false
    Write-Output 'PASS per-tab column mode, rectangular typing, virtual spaces, undo and full-file selection'

    Send-EditorKeys 'ctrl+home'
    Drag-Editor $h 17 17 -Alt
    Assert-Selections $h 1 '0-0,17-17'
    Drag-Editor $h 17 17 -Alt
    Assert-Selections $h 0 '0-0'
    Drag-Editor $h 15 20 -Alt
    Assert-Selections $h 1 '0-0,15-20'
    Send-EditorKeys 'esc|alt+shift+insert'
    Drag-Editor $h 1 42
    Assert-Selections $h 2 '1-4,35-36,39-42'
    Send-EditorKeys 'esc|alt+shift+insert'
    Write-Output 'PASS Alt+click add/remove, Alt+drag and mouse column selection'
}

function Test-EditorViews {
    # Give both files independent undo stacks. Verify real text and save points.
    Send-EditorKeys 'ctrl+end|text:#11|esc|ctrl+shift+n|text:geometry.mojo|enter'
    Assert-TabTitle 'geometry.mojo'
    Send-EditorKeys 'ctrl+end|text:#22|esc|ctrl+tab'
    Assert-TabTitle 'main.mojo' $true
    $mainView = Get-VisibleEditors
    if ($mainView -notmatch '#11') { throw "Missing edit in main. $mainView" }
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    if ((Get-VisibleEditors) -match '#11') { throw 'Undo missed main' }
    Send-EditorKeys 'ctrl+tab'
    Assert-TabTitle 'geometry.mojo' $true
    if ((Get-VisibleEditors) -notmatch '#22') { throw 'Other document was changed' }
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'geometry.mojo'
    Send-EditorKeys 'ctrl+tab|ctrl+shift+z'
    Assert-TabTitle 'main.mojo' $true
    Send-EditorKeys 'ctrl+z|ctrl+home|shift+right|shift+right'
    Assert-EditorCaret 'main.mojo' 1 1 2
    $h = [IntPtr]([long]([regex]::Match((Get-VisibleEditors), 'hwnd=(\d+)').Groups[1].Value))
    # Fold def main, add a secondary caret, and switch tabs twice.
    [void][SciDumpText]::Send($h, 2231, 2, 0)
    [void][SciDumpText]::Send($h, 2573, 10, 10)
    [void][SciDumpText]::Send($h, 2574, 0, 0)
    Send-EditorKeys 'ctrl+tab|ctrl+tab'
    if ((Get-VisibleEditors) -notmatch "hwnd=$h ") { throw 'Document was recreated' }
    if ([long][SciDumpText]::Send($h, 2230, 2, 0) -ne 0) { throw 'Fold lost' }
    if ([long][SciDumpText]::Send($h, 2570, 0, 0) -ne 2) { throw 'Selection count lost' }
    if ([long][SciDumpText]::Send($h, 2575, 0, 0) -ne 0) { throw 'Main selection lost' }
    [void][SciDumpText]::Send($h, 2231, 2, 0)
    [void][SciDumpText]::Send($h, 2160, 0, 0)
    Write-Output 'PASS tab undo/redo, save points, folding and multiple carets'

    # Start in reverse document order in the two arguments of Point(4, 8).
    $buf = [IO.File]::ReadAllText("$demo\main.mojo")
    $a = $buf.IndexOf('4, 8')
    $b = $a + 3
    [void][SciDumpText]::Send($h, 2160, [IntPtr]$b, [IntPtr]$b)
    [void][SciDumpText]::Send($h, 2573, [IntPtr]$a, [IntPtr]$a)
    Assert-Selections $h 1 "$b-$b,$a-$a"
    Send-EditorKeys 'ctrl+w'
    Assert-Selections $h 0 "$a-$($a+1),$b-$($b+1)"
    Send-EditorKeys 'ctrl+w'
    Assert-Selections $h 0 "$a-$($b+1)"
    Send-EditorKeys 'ctrl+w'
    Assert-Selections $h 0 "$($a-1)-$($b+2)"
    Send-EditorKeys 'ctrl+shift+w|ctrl+shift+w'
    Assert-Selections $h 0 "$a-$($a+1),$b-$($b+1)"
    Send-EditorKeys 'ctrl+shift+w'
    Assert-Selections $h 1 "$b-$b,$a-$a"
    [void][SciDumpText]::Send($h, 2160, 0, 0)
    Write-Output 'PASS Ctrl+W and Ctrl+Shift+W merge and restore both carets in original order'
    Send-EditorKeys 'ctrl+shift+a|text:Split Right|enter'
    Assert-WindowState '^pane '
    Send-EditorKeys 'ctrl+end|text:#33|esc'
    $views = @(Get-VisibleEditors)
    if ($views.Count -ne 2 -or @($views -match '#33').Count -ne 2) { throw "Shared views diverged $views" }
    Send-EditorKeys 'ctrl+tab'
    Assert-TabTitle 'geometry.mojo'
    $views = @(Get-VisibleEditors)
    if ($views.Count -ne 2 -or @($views -match '#33').Count -ne 1 -or @($views -match 'trait Shape').Count -ne 1) {
        throw "Expected two different documents. $views"
    }
    $divider = ((Get-Content $dump | Where-Object { $_ -match '^372 ' }) -split ' ')
    if ([int]$divider[4] -ne 5) { throw 'Not a vertical divider' }
    $x = [int]$divider[2] + 2
    $y = [int]$divider[3] + 35
    & "$PSScriptRoot\drag_hit.ps1" -ProcessId $app.Id -X1 $x -Y1 $y -X2 ($x + 60) -Y2 $y
    Start-Sleep -Milliseconds 250
    $moved = ((Get-Content $dump | Where-Object { $_ -match '^372 ' }) -split ' ')
    if ([int]$moved[2] -lt ($x + 40)) { throw 'Divider did not move' }
    $pane = ((Get-Content $dump | Where-Object { $_ -match '^pane ' }) -split ' ')
    $x = [int]$pane[1] + 120
    $y = [int]$pane[2] + 16
    & "$PSScriptRoot\drag_hit.ps1" -ProcessId $app.Id -X1 $x -Y1 $y -X2 $x -Y2 $y -Steps 1
    Start-Sleep -Milliseconds 300
    Assert-TabTitle 'main.mojo' $true
    Send-EditorKeys 'ctrl+z'
    Assert-TabTitle 'main.mojo'
    Send-EditorKeys 'ctrl+shift+a|text:Go to Next Splitter|enter'
    Assert-TabTitle 'geometry.mojo'
    Send-EditorKeys 'ctrl+shift+a|text:Pin / Unpin Active Tab|enter|ctrl+home|shift+right|shift+right'
    $g = Get-SampleEditor 'trait Shape'
    [void][SciDumpText]::Send($g, 2231, 1, 0)
    [void][SciDumpText]::Send($g, 2573, 10, 10)
    [void][SciDumpText]::Send($g, 2574, 0, 0)
    Restart-Editor
    Assert-WindowState '^pane '
    Assert-TabTitle 'geometry.mojo'
    $cfg = Get-Content "$profilePath\moJoJo\workspaces\*.cfg"
    if (-not ($cfg -match '^view=active\|.*geometry\.mojo\|1\|1\|\d+,')) { throw "Pin or group lost. $cfg" }
    $restored = ((Get-Content $dump | Where-Object { $_ -match '^372 ' }) -split ' ')
    if ([Math]::Abs([int]$restored[2] - [int]$moved[2]) -gt 3) { throw "Divider lost. $cfg" }
    $g = Get-SampleEditor 'trait Shape'
    $null = Get-SampleEditor 'def main'
    if ([long][SciDumpText]::Send($g, 2230, 1, 0) -ne 0) { throw "Fold not restored. $cfg" }
    if ([long][SciDumpText]::Send($g, 2570, 0, 0) -ne 2) { throw "Selection count not restored. $cfg" }
    if ([long][SciDumpText]::Send($g, 2575, 0, 0) -ne 0) { throw 'Primary selection not restored' }
    if ([long][SciDumpText]::Send($g, 2145, 0, 0) -ne 2) { throw 'Selection range not restored' }
    Write-Output 'PASS project restart, focused pane, split ratio, pinned tab, folds and carets'
    Send-EditorKeys 'ctrl+shift+a|text:Unsplit|enter'
    Assert-WindowState '^pane ' $false
    if (@(Get-VisibleEditors).Count -ne 1) { throw 'A pane remained visible' }
    Send-EditorKeys 'ctrl+shift+a|text:Split Down|enter|ctrl+tab'
    Assert-WindowState '^372 0 \d+ \d+ \d+ 5$'
    Assert-TabTitle 'main.mojo'
    Send-EditorKeys 'ctrl+f4'
    Assert-WindowState '^pane ' $false
    Assert-TabTitle 'geometry.mojo'
    Write-Output 'PASS shared document, two independent files, drag, focus, split down and close'

    Send-EditorKeys 'ctrl+home|right|ctrl+shift+a|text:Split Down|enter|ctrl+home|right|right|right'
    Assert-WindowState '^pane '
    Restart-Editor
    Assert-WindowState '^372 0 \d+ \d+ \d+ 5$'
    $carets = @(foreach ($v in Get-VisibleEditors) {
        $h = [IntPtr]([long]([regex]::Match($v, 'hwnd=(\d+)').Groups[1].Value))
        [long][SciDumpText]::Send($h, 2008, 0, 0)
    })
    if (($carets | Sort-Object) -join ',' -ne '1,3') { throw "Independent positions lost. $carets" }
    Send-EditorKeys 'ctrl+f4'
    Assert-WindowState '^pane ' $false
    Assert-EditorCaret 'geometry.mojo' 1 2
    Write-Output 'PASS same-file restart, two view positions and closing one copy'
    Send-EditorKeys 'ctrl+home|shift+right|shift+right'
    Restart-Editor -ChangeFile
    $null = Get-SampleEditor 'struct Changed'
    Assert-EditorCaret 'geometry.mojo' 1 3
    Write-Output 'PASS disk changes invalidate saved selections'
}

$oldProfile = $env:APPDATA
$oldDump = $env:MOJOJO_UI_DUMP
$oldSkipUpdate = $env:MOJOJO_SKIP_UPDATE_CHECK
try {
    $env:APPDATA = $profilePath
    $env:MOJOJO_UI_DUMP = $dump
    $env:MOJOJO_SKIP_UPDATE_CHECK = '1'
    $app = Start-Process -FilePath $Executable -ArgumentList ('"{0}" "{0}\main.mojo"' -f $demo) -PassThru
} finally {
    $env:APPDATA = $oldProfile
    $env:MOJOJO_UI_DUMP = $oldDump
    $env:MOJOJO_SKIP_UPDATE_CHECK = $oldSkipUpdate
}
try {
    Assert-WindowState '^editor '
    Start-Sleep -Milliseconds 400
    if ($BreakpointsOnly) { Test-Breakpoints; return }
    if ($DebugOnly) { Test-Debugger; return }
    if ($HistoryOnly) { Test-History; return }
    if ($ProjectTestsOnly) { Test-ProjectRunner; return }
    if ($TestsOnly) { Test-MojoRunner; return }
    if ($KeymapOnly) { Test-Keymap; return }
    if ($ImportsOnly) { Test-Imports; return }
    if ($ScopesOnly) { Test-Scopes; return }
    if ($FindOnly) { Test-FindCarets; return }
    if ($CaretsOnly) { Test-CaretCommands; return }
    if ($EditorOnly) { Test-EditorViews; return }
    Send-EditorKeys 'ctrl+alt+insert'
    Assert-EditorCaret 'untitled-1.mojo' 1 1
    Send-EditorKeys 'ctrl+f4'
    Assert-EditorCaret 'main.mojo' 1 1
    Send-EditorKeys 'ctrl+n'
    Assert-WindowState '^popup 11 '
    Assert-WindowState '^p 168 1 '
    Assert-WindowState '^p 168 2 ' $false
    Send-EditorKeys 'enter'
    Assert-EditorCaret 'geometry.mojo' 2 1
    Send-EditorKeys 'ctrl+shift+n|text:main.mojo:4:9|enter'
    Assert-EditorCaret 'main.mojo' 4 9
    Send-EditorKeys 'ctrl+shift+n|text:main.mojo:4:23|enter|ctrl+w'
    Assert-EditorCaret 'main.mojo' 4 23 1
    Send-EditorKeys 'ctrl+w'
    Assert-EditorCaret 'main.mojo' 4 23 4
    Send-EditorKeys 'ctrl+w|ctrl+w'
    Assert-EditorCaret 'main.mojo' 4 17 11
    Send-EditorKeys 'ctrl+shift+w|ctrl+shift+w|ctrl+shift+w|ctrl+shift+w'
    Assert-EditorCaret 'main.mojo' 4 23
    Send-EditorKeys 'ctrl+alt+shift+n|text:area|enter'
    Assert-EditorCaret 'geometry.mojo' 6 1
    Send-EditorKeys 'ctrl+shift+a|tab|text:Coordinates'
    Assert-WindowState '^p 168 0 '
    Send-EditorKeys 'enter'
    Assert-EditorCaret 'main.mojo' 5 12 11
    Send-EditorKeys 'ctrl+shift+a|text:/font|enter'
    Assert-WindowState '^popup 3 '
    Send-EditorKeys 'esc|alt+4'
    Assert-WindowState '^101 '
    Assert-WindowState '^100 '
    Send-EditorKeys 'ctrl+shift+f12'
    Assert-WindowState '^10[01] ' $false
    Send-EditorKeys 'ctrl+shift+f12'
    Assert-WindowState '^100 '
    Assert-WindowState '^101 '
    Send-EditorKeys 'shift+esc'
    Assert-WindowState '^101 ' $false
    Send-EditorKeys 'alt+1'
    Assert-WindowState '^100 ' $false
    Send-EditorKeys 'alt+1'
    Assert-WindowState '^100 '
    Send-EditorKeys 'alt+7'
    Assert-WindowState '^26 '
    Send-EditorKeys 'alt+0'
    Assert-WindowState '^173 '
    Send-EditorKeys 'alt+1|alt+6'
    Assert-WindowState '^355 '
    Send-EditorKeys 'alt+3'
    Assert-WindowState '^135 '
    Send-EditorKeys 'alt+9'
    Assert-WindowState '^222 '
    Send-EditorKeys 'alt+f12'
    Assert-WindowState '^141 '
    Send-EditorKeys 'alt+f12'
    Assert-WindowState '^101 ' $false
    Send-EditorKeys 'shift|shift'
    Assert-WindowState '^popup 11 '
    Assert-WindowState '^p 168 1 '
    Send-EditorKeys 'esc'
    Send-EditorKeys 'ctrl+shift+n|text:main.mojo:4:18|enter|ctrl+q'
    Assert-WindowState '^popup 8 '
    Send-EditorKeys 'esc|ctrl+b'
    Assert-EditorCaret 'geometry.mojo' 2 1
    Write-Output 'PASS Search Everywhere, tool windows, documentation and declaration'
    $geo = Get-SampleEditor 'trait Shape'
    # SCI_EOLANNOTATIONGETTEXT with a null output buffer returns its byte length.
    # Two leading spaces, a digit, one space and 13 Cyrillic letters in UTF-8.
    $countBytes = [long][SciDumpText]::Send($geo, 2741, 1, 0)
    if ($countBytes -ne 30) { throw "Expected a numeric Code Vision hint, got $countBytes bytes" }
    Send-EditorKeys 'end|left|left|alt+f7'
    Assert-WindowState '^138 1 '
    Assert-WindowState '^138 2 ' $false
    Send-EditorKeys 'shift+esc|ctrl+tab'
    Assert-TabTitle 'main.mojo'
    Send-EditorKeys 'ctrl+end|text:Point|esc|space|text:#Point|esc'
    Assert-TabTitle 'main.mojo' $true
    Send-EditorKeys 'ctrl+tab'
    Assert-TabTitle 'geometry.mojo'
    Send-EditorKeys 'ctrl+home|down|end|left|left|alt+f7'
    Assert-WindowState '^138 2 '
    Assert-WindowState '^138 3 ' $false
    Send-EditorKeys 'shift+esc|ctrl+tab|ctrl+s'
    Assert-TabTitle 'main.mojo'
    Write-Output 'PASS Find Usages counts imports, calls and unsaved references, skipping comments and declarations'
} catch {
    if ($TestScreenshot -and -not $app.HasExited) {
        & "$PSScriptRoot\screenshot.ps1" -ProcessId $app.Id -Out "$TestScreenshot.failed.png"
    }
    throw
} finally {
    if (-not $app.HasExited) {
        [void]$app.CloseMainWindow()
        if (-not $app.WaitForExit(3000)) {
            # The disposable sample can have pending edits if an assertion fails.
            $app.Kill()
        }
    }
}
