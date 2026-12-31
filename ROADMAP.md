# moJoJo Roadmap

## v1.0.0 — Release (Completed)
- [x] Frameless Win32 + Direct2D/DirectWrite PyCharm New UI shell (zero console window at startup)
- [x] Full PyCharm Main Menu Bar (`File`, `Edit`, `View`, `Navigate`, `Code`, `Refactor`, `Run`, `Tools`, `Git`, `Help`)
- [x] PyCharm-style Settings dialog (`Ctrl+Alt+S`) with searchable tree & live font preview
- [x] Real Plugin System (`plugin.cfg` manifests) with Marketplace & Installed manager
- [x] Mojo 1.4 editor intelligence: smart indent/dedent, smart brackets/quotes/overtype, `from`/`import` & `std.os.` completion with live package/function descriptions, hover Quick-Doc cards, Code Vision, word occurrence highlighting
- [x] Automatic 1-click Mojo SDK installer (`scripts/install_mojo.ps1`)
- [x] 9 built-in themes (Dark, Light, Darcula, Midnight, Nord, Material Oceanic/Darker, Palenight, SynthWave '84)
- [x] Integrated ConPTY Terminal, Git panel, LLVM IR / ASM viewer, Search Everywhere
- [x] Portable Windows x64 release packaging (`SHA256SUMS.txt`) & GitHub Actions CI/CD

## PyCharm workflows for Mojo on Windows

The target is a developer who can bring their PyCharm habits to a Mojo project. Track working scenarios in the built IDE, including keyboard handling with Scintilla focused, menu entries, English and Russian labels, cancellation and project switching. The reference is the Windows keymap and New UI in the [PyCharm documentation](https://www.jetbrains.com/help/pycharm/guided-tour-around-the-user-interface.html).

### Navigation and editing

- [x] [Search Everywhere](https://www.jetbrains.com/help/pycharm/searching-everywhere.html) with recent files, types, files, symbols, actions, text and shortcuts to settings. Search open Mojo buffers before disk content. Use the existing project index and its exclusions.
- [x] [Tool windows](https://www.jetbrains.com/help/pycharm/tool-windows.html) for Project, Commit, Find, Run, Problems, Structure, Git and Terminal. Hide and restore both docked panels together.
- [x] [Extend and shrink selection](https://www.jetbrains.com/help/pycharm/working-with-source-code.html) for one or more carets, including nested calls, quoted strings, lines and indented blocks. Closing a tab uses Ctrl+F4.
- [x] [Multiple carets and column selection](https://www.jetbrains.com/help/pycharm/multicursor.html) via keyboard, mouse and Find Action. Toggle virtual space per editor and select occurrences with skip and return.
- [x] [Find and replace in file](https://www.jetbrains.com/help/pycharm/finding-and-replacing-text-in-file.html) with editable match selections, case, whole-word and regex options. Replace line starts without repeating zero-length matches.
- [ ] Extend multiple-caret support to completion, templates, per-line clipboard distribution and virtual spaces in normal mode. Verify mixed indentation and large files.
- [x] Search and replace in one selection, browse separate session histories, preview short regex replacements and validate numbered group references.
- [ ] Add multi-line search fields, filters for comments and strings, a searchable history popup and named capture groups. Verify selection handling across multiple disjoint ranges.
- [x] Reopen two editor panes, file groups, pins, divider position, selections and folded lines per project. Invalidate saved ranges when a file changes on disk.
- [x] Use lexer-based project reference counts for Code Vision and Find Usages, including unsaved edits to existing Mojo files.
- [x] Resolve local declarations and references across nested blocks, parameters, loop targets and unsaved tabs. Use these bindings in navigation, completion, diagnostics, editor highlights and single-step undo for local rename.
- [x] Follow direct project imports and explicit aliases for declaration lookup, project usage counts and module-specific references. Keep alias edits local and undoable.
- [ ] Resolve project symbols in untitled buffers, dependencies and generated sources. Include directories and non-project results on demand. Support text search options, search previews, indexing cancellation and a performance test for large projects.
- [x] Retain undo, redo, multiple selections and folds when switching tabs. Split right or down with one shared document or two files and a draggable divider.
- [ ] Complete keyboard navigation within each tool window, move and detach panels, restore tool window layouts per project and support more than two editor groups.
- [ ] Use parsed Mojo syntax trees for selection when available. The current implementation uses lexer spans, delimiters and indentation.

- [x] [Keyboard shortcuts](https://www.jetbrains.com/help/pycharm/configuring-keyboard-and-mouse-shortcuts.html) for global actions, including search by name or keystroke, conflict resolution, individual resets and import or export of a moJoJo profile.
- [ ] Support multiple named keymaps, two-stroke and mouse shortcuts, adding additional bindings to any command, and assigning shortcuts from Find Action. Include contextual commands and plugin actions.

Run `scripts/test_navigation_ui.ps1` on an interactive Windows desktop after building. Run it again with `-EditorOnly` to check the editor and workspace, then with `-CaretsOnly` and `-FindOnly` for multiple selections and search. Use `-KeymapOnly` to test the keyboard settings and native import and export dialogs. Use `-ScopesOnly` to test local navigation, highlights, rename and untitled buffers. Use `-ImportsOnly` for duplicate type names and alias navigation. Use `-HistoryOnly` for report persistence, filtering and comparison. Use `-ProjectTestsOnly` to check recursive discovery, folder scope, same-name suites, compilation errors and stopping a queue. Use `-TestsOnly` with the installed Mojo SDK to verify discovery, failure navigation, selective reruns, saving edits and stopping a test. Each test uses a separate settings directory and a temporary Mojo project. Logic coverage is in `tests/test_palette_i18n.mojo`, `tests/test_extra_languages.mojo`, `tests/test_keymap.mojo`, `tests/test_scopes.mojo` and `tests/test_test_session.mojo`.

### Remaining areas

- [ ] Semantic editing. Extend scope analysis to implicit bindings and named arguments across call sites. Resolve wildcard imports, re-exports, overloads and generic types. Compare rename, usage search and extraction against projects with shadowed names and unsaved buffers. Verify diagnostics and fixes against the configured Mojo SDK.
- [x] Run tests in one Mojo file via the native SDK. Show TestSuite reports, source locations and timings. Rerun individual tests and failures from the results panel.
- [x] Discover Mojo tests in a project or folder. Group results by relative path, run one file at a time, continue after compilation failures, rerun failed tests in their original files and stop the queue.
- [x] Persist recent test reports per project, compare runs and filter status changes after restarting the IDE.
- [ ] Support parameterized tests, multiple suites per program and very large reports.
- [x] Windows source debugger for compiled Mojo programs with PDBs. Verify line breakpoints, step over, into and out, stack navigation, scalar locals, watches, integer expressions, console output and stop.
- [x] Manage project breakpoints with Ctrl+Shift+F8. Add or remove them while running, disable, mute, evaluate conditions, log scalar expressions and remove a breakpoint after a matching hit.
- [ ] Debugging and profiling. Add object inspection, exception controls, interactive input, CPU and allocation profiles.
- [ ] Project lifecycle. Create a project from a template, choose an SDK and environment, manage dependencies, reopen a workspace and recover local file revisions.
- [ ] Version control. Review diffs by hunk, handle merge conflicts, manage branches, review history and restore changes without touching unrelated edits.
- [ ] Extensions. Validate plugins against a versioned API.
- [ ] Additional IDE workflows. Track notebooks, data sources, web tooling, remote interpreters, containers and collaboration separately. Validate each against a working Mojo use case before marking it complete.

### Earlier backlog
- [ ] Optional `mojo-lsp-server` client bridge for full semantic type checking
- [ ] Evaluate LLDB or GDB support for targets without Windows PDBs.
- [ ] Remote community plugin registry index
