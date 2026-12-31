<p align="center">
  <img src="docs/brand/mojojo.svg" width="100%" alt="moJoJo — Mojo IDE for Windows x64">
</p>

<p align="center">
  Write Mojo, run tests, and debug native Windows programs. Built in <strong>Mojo</strong> with a C++ host.
</p>

<p align="center">
  <a href="https://github.com/ZHEEZL/moJoJo/releases/latest/download/moJoJoSetup.exe"><img src="docs/brand/download.svg" width="280" alt="Download moJoJoSetup.exe for Windows x64"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> &nbsp;·&nbsp;
  <a href="https://github.com/ZHEEZL/moJoJo/releases/latest">Release notes</a> &nbsp;·&nbsp;
  <a href="docs/guide.md">User guide</a> &nbsp;·&nbsp;
  <a href="docs/guide.md#build-from-source">Build from source</a> &nbsp;·&nbsp;
  <a href="README.ru.md"><strong>Русский</strong></a>
</p>

[![moJoJo in Midnight theme, paused in distance_squared with the call stack, local variables and a watch evaluating xx + yy to 25](docs/screenshots/debug-en.png)](docs/screenshots/debug-en.png)

## Quick start

1. **Install the IDE.** Run [moJoJoSetup.exe](https://github.com/ZHEEZL/moJoJo/releases/latest/download/moJoJoSetup.exe). It includes the MSI. Close moJoJo before upgrading. Your settings and projects stay in place.
2. **Install the compiler.** Download [MojoSetup.exe from the Windows port of Mojo](https://github.com/ZHEEZL/mojo/releases/tag/windows-v1.4.10). If detection fails, open **Settings → Mojo Interpreter** and select `mojo.cmd`.
3. **Run a file.** Open a folder, save the example below as `main.mojo` and press <kbd>F5</kbd>. The Run panel should show `Squared distance: 25`.

<details>
<summary>Portable ZIP, MSI and checksums</summary>

The [release page](https://github.com/ZHEEZL/moJoJo/releases/latest) offers a ZIP for use without installation and a standalone MSI for deployment. Choose one package. The Windows builds are unsigned. Compare the output of `Get-FileHash .\moJoJoSetup.exe -Algorithm SHA256` with the EXE entry in `SHA256SUMS.txt`.

</details>

### Try the debugger

```mojo
def distance_squared(x: Int, y: Int) -> Int:
    var xx = x * x
    var yy = y * y
    var squared = xx + yy
    return squared

def main():
    var x = 3
    var y = 4
    var result = distance_squared(x, y)
    print("Squared distance:", result)
```

Place the caret on `var squared = xx + yy`, press <kbd>Ctrl</kbd> + <kbd>F8</kbd> to set a breakpoint, then <kbd>Shift</kbd> + <kbd>F9</kbd> to debug. Select `xx + yy` and press <kbd>Alt</kbd> + <kbd>F8</kbd>. The watch shows **25** before the assignment runs. Press <kbd>F8</kbd> to step over it or <kbd>F9</kbd> to resume.

## Inside the IDE

| Workflow | Try it |
| :--- | :--- |
| [Search Everywhere](docs/guide.md#keyboard-shortcuts) | Press **Shift twice** and type `main.mojo:4:5` to jump to a line and column. Search includes unsaved edits. |
| [Editing](docs/guide.md#editor-tabs-and-split-views) | Split a file across two panes, add carets with **Alt+J**, or expand a selection with **Ctrl+W**. |
| [Mojo code insight](docs/guide.md#finding-references-in-mojo) | Complete imports and members, follow declarations with **Ctrl+B**, and rename a local with **Shift+F6**. |
| [Debugging](docs/guide.md#debugging-mojo-on-windows-x64) | Pause on a condition, log a value without stopping or select a stack frame to inspect its locals. |
| [Project tests](docs/guide.md#running-mojo-tests) | Run a file, folder or project. Jump to a failed assertion, rerun failures and compare saved reports. |
| [Git and tools](docs/guide.md#git-and-tools) | Review a diff, commit selected files, open PowerShell or inspect the LLVM IR and assembly for a build. |
| [Customization](docs/guide.md#settings-and-keymaps) | Switch between English and Russian, preview fonts, remap shortcuts and choose from nine themes. |

<details>
<summary><strong>Screenshot gallery</strong> · Completion, Git, plugins and SynthWave ’84</summary>

| Code completion and quick docs | Commit panel and Git log |
| :---: | :---: |
| [![Suggestions for std.os with inline documentation](docs/screenshots/ide-autocomplete.png)](docs/screenshots/ide-autocomplete.png) | [![Commit checklist, branch graph and changed files](docs/screenshots/ide-git.png)](docs/screenshots/ide-git.png) |
| **Plugin marketplace** | **SynthWave ’84** |
| [![Plugin settings and marketplace](docs/screenshots/settings-plugins.png)](docs/screenshots/settings-plugins.png) | [![Mojo editor with the SynthWave theme](docs/screenshots/ide-synthwave.png)](docs/screenshots/ide-synthwave.png) |

</details>

## Under the hood

Mojo handles the editor logic, project index, UI and compiler integration. A C++ host connects them to Win32, Direct2D, Scintilla and the Windows debugger. Code analysis uses the built-in index. [See current limits](docs/guide.md#current-limits) for import resolution, debugging and SDK support.

[Build and test](docs/guide.md#build-from-source) · [Write a plugin](docs/guide.md#plugins) · [Roadmap](ROADMAP.md) · [Report an issue](https://github.com/ZHEEZL/moJoJo/issues)

[![Windows CI](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml/badge.svg)](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml)
[![GitHub release](https://img.shields.io/github/v/release/ZHEEZL/moJoJo?color=4379d8&label=release)](https://github.com/ZHEEZL/moJoJo/releases/latest)
[![MIT license](https://img.shields.io/badge/license-MIT-35795c)](LICENSE)

[MIT](LICENSE) · [Scintilla license](third_party/scintilla/License.txt) · [JetBrains Mono license](assets/fonts/OFL.txt)

moJoJo is an independent project with a PyCharm-inspired interface. It is unaffiliated with JetBrains and Modular.
