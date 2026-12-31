
<div align="center">

# moJoJo

**Native Mojo IDE for Windows x64 — crafted in Mojo with a PyCharm New UI experience**

[![CI](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml/badge.svg)](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/ZHEEZL/moJoJo?color=3574F0&label=Release)](https://github.com/ZHEEZL/moJoJo/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%20x64-0078D6?logo=windows)](https://github.com/ZHEEZL/moJoJo/releases)
[![License](https://img.shields.io/badge/License-MIT-2F9E5B)](LICENSE)
[![Renderer](https://img.shields.io/badge/UI-Direct2D%20%2B%20Scintilla%205.7-2F9E5B)](#architecture)

<br/>

![moJoJo Main IDE — PyCharm Dark Theme](docs/screenshots/ide-dark.png)

</div>

---

## Language and editor support

**Русский интерфейс** можно включить на стартовом экране или в верхней части окна настроек (`Ctrl+Alt+S`). Для быстрого переключения нажмите `Ctrl+Shift+A`, введите **язык** и выберите команду. Выбор сохраняется сразу. Команды можно искать по-русски и по-английски.

Choose **English** or **Русский** on the welcome screen or in the Settings header. The initial language follows the Windows display language for Russian and defaults to English otherwise. The choice takes effect immediately and is stored in `%APPDATA%\moJoJo\settings.cfg` as `language=en` or `language=ru`. Press `Ctrl+Shift+A` and search for **language** to switch from the keyboard. Try **Save File** or **Сохранить файл** with either language selected. Source code, file names, plugin content and output from external tools keep their original text.

The editor shows the detected language in the status bar when space permits. It highlights JavaScript, TypeScript and SQL in addition to the existing Mojo, Python, C-family, Markdown, JSON and configuration file modes. JSX and TSX use the corresponding script lexer. Build, run and formatting commands target Mojo.

- `Ctrl+/` toggles line comments after indentation using `//` for JavaScript, TypeScript and C-family files, `--` for SQL, `;` for INI and `#` for Mojo, Python and shell scripts. Markdown, JSON and plain text are left unchanged.
- `Ctrl+G` accepts a one-based line or a line and column such as `12:8`. The editor accounts for tabs and UTF-8 characters.

## Highlights

- **PyCharm New UI Layout & Typography**
  - Frameless Windows 11 custom window with native snap/resize, integrated `38px` Main Header (Hamburger-expandable inline Menu Bar, Project Switcher, Git Branch widget, Run/Build/Stop cluster, Search Everywhere, Settings), `40px` left/right tool window stripes, flat editor tabs with dirty indicator + close button and Inspection Widget, and `28px` Status Bar with live breadcrumbs and Quick Theme Chooser.
  - Bundled **JetBrains Mono** (`Regular`, `Medium`, `Bold`, `Italic` under SIL OFL 1.1) loaded privately at runtime — no system font installation required.
- **Smart Mojo Editor & Context-Aware Code Intelligence**
  - **Live Autocomplete with Quick-Doc Previews**: context-aware suggestions for `from` / `import`, `from <pkg> import`, imported modules (`import std.os` → `std.os.` / `os.`), `self.` struct members, and locally type-inferred builtin methods (`String`, `List`, `Dict`, `Set`, `Optional`, `Path`, `Python`, `UnsafePointer`, `DType`, etc.).
  - **PyCharm Smart Editing**: smart `Enter` auto-indent after `:`/`(`/ `[`/`{`, automatic dedent on `else:`/`elif:`/`except:`/`finally:` and after `return`/`break`/`continue`, smart bracket/quote pairing & Smart Overtype, `Ctrl+Z`/`Ctrl+Y`/`Ctrl+Shift+Z` with instant re-highlighting, dark themed right-click editor context menu, Code Vision usage counts, clickable Run gutter arrow on `main()`, occurrence highlighting, and `Alt+Up`/`Alt+Down` line movement.
  - **Safe File & Refactoring Operations**: atomic file writes (`temp` + `FlushFileBuffers` + `MoveFileExW`), external disk modification conflict prompt on `Ctrl+S`, UTF-16 & NUL-byte binary file protection, lossless 2-space/4-space whitespace formatter (`Ctrl+Alt+L`), and `F2` Rename with one-step local undo or confirmation before project-wide edits.
- **PyCharm Commit Sidebar & 3-Pane Git Log**
  - Left **Commit** sidebar with per-file checkboxes (preserved across refreshes), inline commit message box, Amend toggle, Diff preview, and Rollback.
  - Bottom 3-pane **Git Log** (Branches tree, Commit graph + refs/author/date table, and Changed Files pane).
  - Hardened Git backend: invokes `git.exe` directly via `CreateProcessW` (never `cmd.exe`, immune to CWD `git.bat`/`git.exe` hijacking), uses `-c core.quotepath=false status --porcelain -z` for spaces & non-ASCII/Cyrillic paths, commits only checked files via `git commit --only -F <temp> -- <paths...>`, and runs `push`/`pull` asynchronously without freezing the UI.
- **PyCharm Settings Dialog & Plugin System**
  - Searchable Settings (`Ctrl+Alt+S` / `Ctrl+,`) with **Appearance**, **Keymap**, **Editor › General / Font**, **Plugins (Marketplace & Installed)**, **Mojo Interpreter**, **Terminal**, and **Git**.
  - Built-in **Plugin Marketplace** + disk-backed plugins (`%APPDATA%\moJoJo\plugins\` and `<project>\.mojojo\plugins\`). Project-local plugins cannot override built-in/user plugin IDs and require explicit confirmation before executing shell commands.
- **Integrated Toolchain & Developer Workflow**
  - **Settings → Keymap** lists 108 keyboard entries. Search in English or Russian, or press Ctrl+Shift+F on this page and type a shortcut to find its current owner. Select a row, press a new combination and confirm with Enter. Check any conflict before choosing Reassign. Aliases such as F5 and Shift+F10 are editable separately.
  - Apply or OK saves changes to `%APPDATA%\moJoJo\keymap.cfg`. Cancel drops unapplied changes. Export writes a copy of the draft, and Import loads a moJoJo profile for review before applying. Use Reset to restore a single binding or Reset All for the Windows defaults.
  - Settings → Editor → Font lists installed fonts, supports search and previews the selected family and size before applying.
  - Live Mojo diagnostics check the active buffer after one second of inactivity using a temporary copy and the detected SDK. The check does not run the program or save edits. Built-in hover and completion descriptions follow the UI language.
  - Click a compiler diagnostic in Run to jump to its source. Use Settings → Mojo Interpreter → Raw output to inspect the original command and compiler JSON.
  - F5 runs with `-O0` by default and `-O3` in Release. The Run panel shows elapsed time and keeps the latest 192–256 KiB of program output. F9 stops the process.
  - Asynchronous `mojo run` / `mojo build` (Debug `-O0 -g1` & Release `-O3`) with live JSON compiler diagnostics & quick fixes.
  - Built-in **LLVM IR / Assembly (ASM)** compiler inspector.
  - Integrated **Windows ConPTY Terminal** (PowerShell & `cmd.exe`).
  - **9 Built-in Themes**: `Dark`, `Light`, `Darcula`, `Midnight`, `Nord`, `Material Oceanic`, `Material Darker`, `Palenight`, and `SynthWave '84`, plus custom hex accent colors.

---

## Screenshots

<table>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/ide-autocomplete.png" alt="Smart Autocomplete with Quick-Doc" />
      <p align="center"><b>Live <code>std.os.</code> Completion & Quick-Doc Descriptions</b></p>
    </td>
    <td width="50%">
      <img src="docs/screenshots/settings-plugins.png" alt="PyCharm Settings & Plugin Marketplace" />
      <p align="center"><b>PyCharm Settings & Real Plugin Marketplace</b></p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/ide-git.png" alt="PyCharm Commit Sidebar & 3-Pane Git Log" />
      <p align="center"><b>PyCharm Commit Sidebar & 3-Pane Git Log</b></p>
    </td>
    <td width="50%">
      <img src="docs/screenshots/ide-synthwave.png" alt="SynthWave '84 Theme" />
      <p align="center"><b>Instant Theme Switching — SynthWave '84</b></p>
    </td>
  </tr>
</table>

---

## Mojo Toolchain Note (Important)

> **Official Modular Mojo vs. Native Windows Port**
>
> Modular's official Mojo releases (currently `1.2.x` via Pixi) officially target **Linux** and **macOS** (and Windows via **WSL2**); Modular has not yet published a release date for an official native Windows x64 compiler.
>
> - **Compiling `moJoJo.exe` itself** requires a **native Windows x64 Mojo compiler** (built from an experimental/custom Windows port of Mojo) passed via `-MojoCmd`, `MOJO_CMD`, or `PATH`.
> - **Running your own `.mojo` scripts via WSL2**: if you don't have a native Windows Mojo compiler, `Tools → Install Mojo SDK Automatically...` (`scripts/install_mojo.ps1`) installs official Modular Mojo inside **WSL2 + Pixi** and creates a `mojo.cmd` shim so you can run Linux Mojo scripts from inside `moJoJo`. Note that the WSL2 shim invokes the **Linux** Mojo compiler and therefore produces Linux ELF binaries — it cannot compile Windows `.exe` executables or rebuild `moJoJo.exe`.

---

## Quick Start

### 1. Releases
Download [moJoJoSetup.exe](https://github.com/ZHEEZL/moJoJo/releases/latest/download/moJoJoSetup.exe) for Windows x64. Close the installed IDE before upgrading. The wizard installs for the current user and offers an optional desktop shortcut. Projects and settings survive uninstall.

[Скачать установщик для Windows x64](https://github.com/ZHEEZL/moJoJo/releases/latest/download/moJoJoSetup.exe). Перед обновлением закройте установленную IDE. Мастер поддерживает русский и английский языки.

[GitHub Releases](https://github.com/ZHEEZL/moJoJo/releases/latest) also includes a standalone MSI, a portable ZIP and SHA-256 checksums. The packages are unsigned. Install the [Windows Mojo SDK](https://github.com/ZHEEZL/mojo/releases/tag/windows-v1.4.10) separately to compile and run programs.

### 2. Build from Source (Windows x64)
Requirements:
- Visual Studio 2022 / Build Tools with **Desktop development with C++ (x64)**
- A **native Windows x64 Mojo compiler** (`mojo.cmd` in `PATH`, `MOJO_CMD`, `MOJO_HOME`, or passed via `-MojoCmd`)

```powershell
# Build native host only (mojojo_host.dll — works without Mojo SDK)
.\build.ps1 -HostOnly

# Build native host (mojojo_host.dll) + moJoJo.exe into build\bin\
.\build.ps1 -MojoCmd C:\path\to\mojo.cmd

# Optimized Release build (-O3)
.\build.ps1 -Release -MojoCmd C:\path\to\mojo.cmd

# Verify the Scintilla constants against Scintilla.h
powershell -ExecutionPolicy Bypass -File scripts\verify_scintilla_consts.ps1

# Builds use YYYY.MM.N naming (4-digit year, 2-digit month, 1-based sequence within the month).
# Print current version, or advance it for the current month:
.\scripts\version.ps1
.\scripts\version.ps1 -Bump

# Package portable ZIP + SHA256SUMS.txt into build\release\ (defaults to current version; pass -Version 2026.12.1 or -Next to override)
.\scripts\package_release.ps1
# Build the per-user MSI and EXE wizard with WiX Toolset 5 and .NET Framework 4.8
.\scripts\build_installer.ps1
```

---

## Plugin System

`moJoJo` loads plugins from:
- `%APPDATA%\moJoJo\plugins\<plugin-id>\plugin.cfg` (user-wide)
- `<project>\.mojojo\plugins\<plugin-id>\plugin.cfg` (project-local — cannot override built-in/user plugin IDs; command plugins are disabled by default and prompt before execution)

Install curated starter plugins in one click from **Settings (`Ctrl+Alt+S`) → Plugins → Marketplace**, or create your own plugin:

```ini
id=my-mojo-helper
name=My Mojo Helper
version=1.0.0
author=Your Name
category=Code Generation
description=Inserts a fast Mojo main() boilerplate with timing.
kind=snippet
enabled=1
action_label=Insert Timed main()
action_cmd=from std.time import perf_counter_ns\n\ndef main():\n    var t0 = perf_counter_ns()\n    print("done in", perf_counter_ns() - t0, "ns")\n
accent_hex=3574F0
```

Supported `kind` values:
| Kind | Behavior |
| --- | --- |
| `snippet` | Inserts decoded `action_cmd` text at the active editor caret (undoable). |
| `command` | Runs `action_cmd` in the project directory and streams output in the **Run** tool window. |
| `theme` | Applies the `RRGGBB` accent color in `action_cmd` / `accent_hex`. |

---

## Editor tabs and split views

Open Find Action with `Ctrl+Shift+A` and choose **Split Right** or **Split Down**. Both views initially show the same document. Edit from either side or open another file in the focused pane. Drag the divider to resize the panes. Click the other editor or use **Go to Next Splitter** to change focus. **Unsplit** returns to one pane and keeps the files open.

Use `Alt+J` to add the next occurrence to a selection, `Alt+Shift+J` to remove one, or `Ctrl+Alt+Shift+J` to select occurrences throughout a file. Press `Ctrl+W` to expand each selection through words, arguments, calls and surrounding blocks. When ranges overlap they merge. `Ctrl+Shift+W` reverses the steps and restores the original carets. Rectangular selections are excluded.

With several matches selected, use `F3` to skip the current match or `Shift+F3` to return to the previous one. `Esc` keeps the primary caret. To place carets manually, `Alt+click` to add or remove a caret and `Alt+drag` to select another range. Press Ctrl twice and hold it on the second press while using Up or Down to clone a caret. `Alt+Shift+G` puts a caret at each selected line end. The occurrence and line-end commands support up to 1,000 carets.

`Alt+Shift+Insert` toggles column selection in the current editor. Hold Shift and use the arrows, or drag a rectangle. Typing beyond a short line fills the gap with spaces. Click the Column indicator in the status bar to exit. This mode resets when you close the tab.

Each open document retains its own undo history while you switch tabs. Reopening a project restores up to 24 file tabs, pins, the focused pane and the divider position. Saved files with matching modification times and lengths also restore selections, scroll offsets and folded lines. Undo history lasts only while a document remains open.

## Debugging Mojo on Windows x64

Open a saved Mojo entry point and click the narrow gutter next to the code or press `Ctrl+F8` on an executable statement. Choose **Run → Debug Current File** (`Shift+F9`). The IDE builds a temporary executable and PDB with `-O0 -g2 -Xlinker /DEBUG` and launches it through Windows DbgEng. The configured SDK must support this build. Breakpoints bind to matching source paths and lines. You can add, remove or mute them while the program is running or paused. Restart the session to compile changes to the source.

Right-click the gutter to edit a breakpoint or press `Ctrl+Shift+F8` to manage the project’s breakpoints. Check **Remove once hit** to remove a breakpoint the first time its condition succeeds. Use **Suspend** to pause, or clear it to log and continue. Shift-click the breakpoint gutter to create a logpoint directly. With a supported expression selected, the log includes its value. The two buttons after the watch control open the breakpoint manager and mute all breakpoints. Muting leaves individual settings intact. While editing outside a debug session, breakpoints follow their lines when you insert or remove lines above them.

Conditions such as `i % 2 == 0 and total >= 10` read scalar locals. They support integer arithmetic, comparisons, parentheses and `and`, `or`, `not`. A nonzero result counts as true. An unavailable operand pauses execution and shows an error. Log expressions use the same evaluator. Calls and assignments are unsupported. Each hit needs a debugger event, so conditional breakpoints and logpoints can slow a tight loop.

When execution pauses, click a stack frame to open its source and inspect its locals. Step over with `F8`, into with `F7`, out with `Shift+F8`, resume with `F9` or stop with `Ctrl+F2`. Click a local to pin it, or select an expression in the editor and press `Alt+F8`. Click a pinned watch to remove it. Breakpoints and watches persist per project.

Watches read scalar locals and support integer addition, subtraction, multiplication and parentheses. A question mark indicates an unavailable value or unsupported expression. The highlighted instruction has yet to run. The compiler can expose uninitialized locals and internal stack frames. Click **Console** in the Debug panel to view standard output and errors in Run. Debug sessions use a closed input stream.

## Running Mojo tests

Use **Run → Run Mojo Tests** or search for **Run Mojo Tests** in Find Action. Click the gutter arrow by a top-level `test_*` function for a single test. moJoJo saves the target file and runs the configured Mojo SDK with `mojo run`. For automatic discovery of a suite entry point, create the `TestSuite` or call `TestSuite.discover_tests` and invoke `.run()` directly inside `main`. Standard `std.testing.TestSuite` programs can use `--only` and `--skip` in the test configuration. For a file without a suite entry point, moJoJo creates a temporary runner that imports the discovered functions. The file must have an importable module name. Discovery currently targets single-line declarations of top-level functions taking no arguments.

Choose **Run → Run All Project Tests** or press `Ctrl+Shift+A` and search for that action. To limit discovery, right-click a folder in Project and choose **Run Tests in Folder**. moJoJo saves open, modified Mojo files in the selected scope, then scans the folder recursively. Discovery skips dot-prefixed entries, `build`, `node_modules`, `__pycache__`, Windows reparse points, binary files and sources larger than 2 MiB. Suites run one file at a time. A compiler error appears as a separate failure and the next file still runs.

The Run window groups project results by relative file path. Click a group to collapse it or use its arrow to run the entire file. The Run window lists results and milliseconds. Click a failed row or its source link to jump to the assertion. A test with no reported assertion location opens at its declaration. **Failed Only** filters the list. **Rerun Failed** retries failures in their original files, even when other files contain functions with identical names. If compilation failed, it retries that file's original command. Click the arrow on a result to run just that test. **Test output** shows the full console within the Run window scrollback limit. The SDK reports unselected tests as skipped. Press `F9` to stop discovery, the current run and any queued files.

### Test history and comparison

Use **Run → Show Test History**, the clock in the Run window or `Ctrl+Shift+A` to open a saved report. The newest run appears first. A report automatically compares with the previous run of the same file, set of files or folder. Use **Compare with...** to choose a different baseline. **Changes Only** isolates new failures and fixes. A comparison counts only unique file and test name pairs executed in both runs. Skipped tests do not count as fixes. Click a result to open its recorded line in the current source. **Back to current results** restores the live panel.

moJoJo keeps the last ten completed reports per project under `%APPDATA%\moJoJo\test-history`. They contain paths, names, source locations, timing and failure details, which can include printed values. Reports omit source files, command lines and full console output. Cancelled runs and reports larger than 512 KiB are not saved. Use **Clear Test History...** in the history menu to remove this project's saved reports.

## Finding and replacing text

`Ctrl+F` fills the search field with the selected text or the word under the caret. Use `Alt+C` for case, `Alt+W` for whole words and `Alt+X` for regular expressions. Press `Ctrl+Alt+Shift+J` or click **Select All** to turn the matches into editable selections. `Ctrl+R` opens Replace. The earlier `Ctrl+H` shortcut also works. The **Replace All** button replaces matches in one undo step.

Select a block spanning multiple lines before opening Find or Replace to limit the search to that block. Use **In Selection** or `Alt+S` to toggle the original range, including a single-line selection. The blue range follows edits. The match counter, navigation, **Select All** and replacements use that same range. Switch tabs or close Find to release it.

Press `Alt+Down` in either field for older values and `Alt+Up` for newer ones, including your unfinished draft. Each field keeps its last 30 distinct nonempty values up to 4096 bytes for the current session.

With regex enabled, use parentheses for numbered groups. For example, search for `item[.]([xy])` and replace with `point.$1` to change `item.x` to `point.x`. Use `$0` for the whole match, `$1` through `$9` for groups, and `$$` for a dollar sign. Short replacements show a preview. Referencing a missing numbered group disables both replacement buttons. Patterns use Scintilla's built-in regex syntax with POSIX parentheses. Named captures and multi-line patterns are unsupported.

## Finding references in Mojo

Press **Ctrl+B** to go to a declaration, **Ctrl+Shift+I** for a preview, or **Alt+F7** to list references. For local variables, loop targets and parameters, moJoJo follows the binding in the active buffer, even in an untitled tab. It distinguishes shadowed names in nested blocks and sibling functions. The caret highlight, completion list and quick member checks use the same visibility rules.

**Shift+F6** or **F2** renames a local declaration and its references in one undo step. The dialog reports conflicts before changing the editor. Save the file to persist the edit. Renaming a parameter updates only the function itself. Review named arguments at call sites separately.

For explicit project imports, moJoJo follows the source module, including multiline imports and aliases such as `from geometry import Point as Vec` and `import geometry as g`. Use Ctrl+B on `Vec` or `g.Point` to open the declaration. Rename an explicit alias to update its uses in the current editor without changing the exported type.

Project Find Usages reads edited tabs before their saved files. It lists individual occurrences, including multiple calls on one line. Code Vision and project search count imports and skip local bindings, declaration names, strings and comments. Project rename previews the number of replacements and writes matching files on disk after confirmation.

The analyzer uses tokens and indentation. When the source module cannot be determined, project search and rename fall back to spelling. Wildcard imports, re-exports, overloads and unrelated members with the same name can produce incomplete or unrelated results. Code Vision indexes up to 400 files and 4,000 declarations. Project Find Usages searches up to 4,000 Mojo files and displays up to 500 matches. Both skip files larger than 2 MiB for project reference counts.

## Keyboard Shortcuts

Press Shift twice to see recent files in the current project session. Tab and Shift+Tab move between All, Types, Files, Symbols, Actions and Text. Use `main.mojo:12:8` to jump to a line and column, or `/font` and `/шрифт` to open the font settings. Text search checks open buffers before indexed files and shows up to 100 matching lines. Search Everywhere skips binary files and disk files over 2 MiB. For case-sensitive queries, whole words or masks, use Find in Files.

For an interactive Windows check after building, run `.\scripts\test_navigation_ui.ps1` in PowerShell 7. It brings a separate moJoJo window to the foreground and sends keystrokes to a sample project under `build/` with its own profile. Run the same script with `-EditorOnly` for split editing and workspace restoration, `-CaretsOnly` for keyboard and mouse multi-caret editing, `-FindOnly` for the in-file search bar, `-KeymapOnly` for keyboard settings and profile transfers, `-ScopesOnly` for local visibility and refactoring, `-ImportsOnly` for aliases and duplicate type names across modules, `-TestsOnly` to execute a real Mojo test suite and repeat its failures, or `-ProjectTestsOnly` for multi-file discovery, navigation, retries and cancellation. Use `-HistoryOnly` to check saved reports, comparison and restart. Use `-DebugOnly` for a real source debugging session with a PDB-capable Windows Mojo SDK. Use `-BreakpointsOnly` to exercise conditions, logpoints, one-shot breakpoints and live updates. All three test runner checks require a configured SDK with `std.testing.TestSuite`.

| Action | Shortcut |
| --- | --- |
| Search Everywhere / Find Action | `Shift` twice / `Ctrl+Shift+A` |
| Go to Type / File / Symbol | `Ctrl+N` / `Ctrl+Shift+N` / `Ctrl+Alt+Shift+N` |
| New File / Recent Files | `Ctrl+Alt+Insert` / `Ctrl+E` |
| Project / Commit / Structure | `Alt+1` / `Alt+0` / `Alt+7` |
| Find / Run / Problems / Git / Terminal | `Alt+3` / `Alt+4` / `Alt+6` / `Alt+9` / `Alt+F12` |
| Hide active tool window / Hide or restore all | `Shift+Esc` / `Ctrl+Shift+F12` or double-click an editor tab |
| Settings | `Ctrl+Alt+S` / `Ctrl+,` |
| Run Current File / Stop | `F5` / `F9` |
| View Breakpoints | `Ctrl+Shift+F8` |
| Toggle Line Breakpoint / Debug Current File | `Ctrl+F8` / `Shift+F9` |
| Step Over / Into / Out | `F8` / `F7` / `Shift+F8` |
| Resume while paused / Stop | `F9` / `Ctrl+F2` |
| Toggle Watch | `Alt+F8` |
| Build Executable / Run Built EXE | `Ctrl+F9` / `F6` |
| Code Completion | `Ctrl+Space` |
| Quick Documentation | `Ctrl+Q` (or mouse hover) |
| Go to Declaration / Find Usages | `Ctrl+B` / `Alt+F7` (also `F12` / `Shift+F12`) |
| Rename Symbol | `Shift+F6` / `F2` |
| Reformat Code | `Ctrl+Alt+L` |
| Context Actions / Quick Fix | `Alt+Enter` |
| Select next / Unselect last / Select all occurrences | `Alt+J` / `Alt+Shift+J` / `Ctrl+Alt+Shift+J` |
| Toggle column selection / Add carets at line ends | `Alt+Shift+Insert` / `Alt+Shift+G` |
| Extend / Shrink Selection | `Ctrl+W` / `Ctrl+Shift+W` |
| Close Tab / Reopen Closed Tab | `Ctrl+F4` / `Ctrl+Shift+T` |
| Toggle Line Comment | `Ctrl+/` |
| Move Line Up / Down | `Alt+Up` / `Alt+Down` |
| Duplicate / Delete Line | `Ctrl+D` / `Ctrl+Shift+K` |
| Undo / Redo | `Ctrl+Z` / `Ctrl+Y` (`Ctrl+Shift+Z`) |
| Find / Replace / Find in Files | `Ctrl+F` / `Ctrl+R` / `Ctrl+Shift+F` |
| Go to Line or Line:Column / Toggle Bottom Panel | `Ctrl+G` / `Ctrl+J` |

---

## Architecture

`moJoJo` keeps the native C++ layer minimal and implements the IDE itself in **Mojo**:

```text
native/
  mc_internal.h      Shared host state (heap-allocated display lists)
  mc_gfx.cpp         Win32 frameless window, Direct2D/DirectWrite display list replay, owned popups
  mc_sys.cpp         Scintilla 5.7 bridge, ConPTY terminal, direct process spawning, atomic I/O, dialogs
src/
  ui/                UI, English/Russian labels, menus, settings, welcome screen, themes, icons
  editor/            File-type lexers, language-aware commands, fold calculator, Scintilla 5.7 bindings
  language/          Mojo stdlib DB (34 modules), smart completion, hover resolver, formatter, palette
  plugins/           Plugin manifest loader, Marketplace catalog, sandboxed project-plugin checks
  compiler/          SDK auto-detection, async runner, JSON diagnostic parser, LLVM/ASM emit
  git/               Direct git.exe backend (--porcelain -z, partial --only commits, diff, log, async push/pull)
  workspace/         Project tree, project-wide search, usages & code-only cross-file rename
```

---

## CI/CD & GitHub Releases

Two GitHub Actions workflows live in `.github/workflows/`:

- **[`ci.yml`](.github/workflows/ci.yml)** — runs on every push/PR to `main` on `windows-latest`: verifies the Scintilla constants against upstream `Scintilla.h`, validates all PowerShell scripts, builds `mojojo_host.dll`, and additionally compiles `moJoJo.exe` if the `MOJO_SDK_URL` secret is configured.
- **[`release.yml`](.github/workflows/release.yml)** builds the full IDE on Windows from a calendar version tag such as `v2026.12.2` or a manual run. It verifies the pinned SDK checksum, installs the EXE, compares the installation with the ZIP, tests the editor cursor and uninstalls the MSI before publishing.

---

## Known Limitations

- **Debugger** requires Windows x64 and local PDBs. Nested object inspection, interactive input and profiling remain open.
- **LSP client** is currently implemented as a fast built-in Mojo indexer + stdlib database rather than spawning an external `mojo-lsp-server`.
- **Native Windows Mojo compiler** is not yet officially released by Modular; compiling `moJoJo.exe` from source currently requires a native Windows Mojo build.

---

## License & Attribution

- `moJoJo` source code is licensed under the **MIT License** ([`LICENSE`](LICENSE)).
- Bundles **Scintilla 5.7** under the Scintilla license ([`third_party/scintilla/License.txt`](third_party/scintilla/License.txt)).
- Bundles **JetBrains Mono** under the **SIL Open Font License 1.1** ([`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)).
- *Disclaimer: `moJoJo` is an independent open-source project and is not affiliated with, endorsed by, or sponsored by JetBrains s.r.o. or Modular Inc. PyCharm and JetBrains are trademarks of JetBrains s.r.o.; Mojo is a trademark of Modular Inc.*
