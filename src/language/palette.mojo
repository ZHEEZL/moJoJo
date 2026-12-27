"""Search Everywhere / Command Palette item builder and fuzzy ranker."""

from std.collections import Dict, List
from src.core.util import fuzzy_match
from src.core.paths import file_name
from src.language.index import Symbol, SYM_STRUCT, SYM_VAR, SYM_ALIAS
from src.ui.i18n import russian_catalog
from src.ui.model import (
    PaletteItem,
    Tab,
    A_RUN,
    A_BUILD,
    A_RUN_EXE,
    A_STOP,
    A_FORMAT_DOC,
    A_GOTO_OPEN,
    A_FIND_OPEN,
    A_FIND_REPLACE,
    A_SEARCH_FIELD,
    A_FIND_USAGES,
    A_RENAME_OPEN,
    A_QUICK_FIX,
    A_TOGGLE_SPLIT,
    A_TOGGLE_MINIMAP,
    A_TOGGLE_BREADCRUMB,
    A_TOGGLE_SIDEBAR,
    A_TOGGLE_PANEL,
    A_TOGGLE_THEME,
    A_EMIT_LLVM,
    A_EMIT_ASM,
    A_GIT_REFRESH,
    A_TERM_START,
    A_SETTINGS,
    A_UI_LANGUAGE,
    A_ABOUT,
    A_OPEN_PLUGINS,
    A_TOGGLE_MENU_BAR,
    A_INSTALL_MOJO,
    A_NEW,
    A_OPEN_FILE,
    A_OPEN_FOLDER,
    A_SAVE,
    A_SAVE_AS,
    A_COMMENT_LINE,
    A_DUP_LINE,
    A_DEL_LINE,
    A_RETURN_WELCOME,
    A_NAV_BACK,
    A_NAV_FORWARD,
    A_STRUCT_POPUP,
    A_OPTIMIZE_IMPORTS,
    A_BOOKMARK_TOGGLE,
    A_BOOKMARK_POPUP,
    A_MC_ADD_NEXT,
    A_MC_SELECT_ALL,
    A_TODO_REFRESH,
    A_GIT_SHOW_DIFF,
    A_TREE_NEW_FILE,
    A_TREE_NEW_DIR,
)


def _try_add(
    mut out: List[PaletteItem],
    query: String,
    translations: Dict[String, String],
    russian: Bool,
    kind: Int,
    title: String,
    subtitle: String,
    shortcut: String,
    action: Int,
    arg: Int,
    path: String,
    line: Int,
) -> None:
    # Only built-in labels have aliases. User paths, tab names and source
    # identifiers remain literal even when they coincide with a UI string.
    var title_ru = String()
    var subtitle_ru = String()
    var s = fuzzy_match(title, query)
    if kind == 0:
        title_ru = translations.get(title, title)
        s = max(s, fuzzy_match(title_ru, query))
    if kind == 0 or kind == 3:
        subtitle_ru = translations.get(subtitle, subtitle)
    if s == 0 and subtitle.byte_length() > 0:
        var s2 = fuzzy_match(subtitle, query)
        if subtitle_ru.byte_length() > 0:
            s2 = max(s2, fuzzy_match(subtitle_ru, query))
        if s2 > 0:
            s = max(1, s2 // 2)
    if s <= 0:
        return
    # Slight priority boost for open tabs and actions on empty query
    if query.byte_length() == 0:
        if kind == 0:
            s = 500
        elif kind == 3:
            s = 700
        elif kind == 1:
            s = 300
        else:
            s = 200
    out.append(PaletteItem(
        kind,
        title_ru if russian and kind == 0 else title,
        subtitle_ru if russian and (kind == 0 or kind == 3) else subtitle,
        shortcut, action, arg, path, line, s,
    ))


def _sort_top(mut items: List[PaletteItem], limit: Int) -> List[PaletteItem]:
    var out = List[PaletteItem]()
    var n = len(items)
    var used = List[Bool](length=n, fill=False)
    var take = min(limit, n)
    for _ in range(take):
        var best = -1
        var best_score = -1
        for k in range(n):
            if not used[k] and items[k].score > best_score:
                best_score = items[k].score
                best = k
        if best < 0:
            break
        used[best] = True
        out.append(items[best].copy())
    return out^


def build_palette(
    query: String,
    tabs: List[Tab],
    files: List[String],
    symbols: List[Symbol],
    has_tab: Bool,
    job_running: Bool,
    limit: Int = 14,
    scope: Int = 0,
    russian: Bool = False,
    translations: Dict[String, String] = russian_catalog(),
) -> List[PaletteItem]:
    """Build fuzzy-ranked Search Everywhere items.
    scope: 0=All, 1=Files, 2=Symbols, 3=Actions. Pass the application catalog
    when refreshing the palette to avoid rebuilding it on every keystroke.
    """
    var cands = List[PaletteItem]()

    # Open tabs (included in All and Files)
    if scope == 0 or scope == 1:
        for k in range(len(tabs)):
            _try_add(cands, query, translations, russian, 3, tabs[k].name, "Open tab", "", 0, k, tabs[k].path, 1)

    # Actions (included in All and Actions)
    if scope == 0 or scope == 3:
        _try_add(cands, query, translations, russian, 0, "Run Current File", "Run", "F5", A_RUN, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Build Executable", "Build", "Ctrl+B", A_BUILD, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Run Built Executable", "Run", "F6", A_RUN_EXE, 0, "", 0)
        if job_running:
            _try_add(cands, query, translations, russian, 0, "Stop Running Process", "Run", "F9", A_STOP, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Emit LLVM IR", "Compiler", "", A_EMIT_LLVM, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Emit Assembly (ASM)", "Compiler", "", A_EMIT_ASM, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "New File", "File", "Ctrl+N", A_NEW, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "New Project File...", "File", "", A_TREE_NEW_FILE, -1, "", 0)
        _try_add(cands, query, translations, russian, 0, "New Directory...", "File", "", A_TREE_NEW_DIR, -1, "", 0)
        _try_add(cands, query, translations, russian, 0, "Open File...", "File", "Ctrl+O", A_OPEN_FILE, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Open Folder...", "File", "", A_OPEN_FOLDER, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Navigate Back", "Navigate", "Ctrl+Alt+Left", A_NAV_BACK, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Navigate Forward", "Navigate", "Ctrl+Alt+Right", A_NAV_FORWARD, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Show Bookmarks...", "Navigate", "Shift+F11", A_BOOKMARK_POPUP, 0, "", 0)
        if has_tab:
            _try_add(cands, query, translations, russian, 0, "File Structure Popup", "Navigate", "Ctrl+F12", A_STRUCT_POPUP, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Toggle Bookmark", "Navigate", "F11", A_BOOKMARK_TOGGLE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Save File", "File", "Ctrl+S", A_SAVE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Save As...", "File", "Ctrl+Shift+S", A_SAVE_AS, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Format Code", "Code", "Ctrl+Alt+L", A_FORMAT_DOC, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Optimize & Sort Imports", "Code", "Ctrl+Alt+O", A_OPTIMIZE_IMPORTS, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Toggle Line Comment", "Code", "Ctrl+/", A_COMMENT_LINE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Duplicate Line", "Edit", "Ctrl+D", A_DUP_LINE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Delete Line", "Edit", "Ctrl+Shift+K", A_DEL_LINE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Add Selection for Next Occurrence", "Edit", "Alt+J", A_MC_ADD_NEXT, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Select All Occurrences", "Edit", "Ctrl+Alt+Shift+J", A_MC_SELECT_ALL, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Rename Symbol", "Refactor", "F2", A_RENAME_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Find Usages", "Navigate", "Shift+F12", A_FIND_USAGES, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Show Context Actions / Quick Fix", "Code", "Alt+Enter", A_QUICK_FIX, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Go to Line...", "Navigate", "Ctrl+G", A_GOTO_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Find in File...", "Edit", "Ctrl+F", A_FIND_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Replace in File...", "Edit", "Ctrl+H", A_FIND_REPLACE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Show Git Diff for Active File", "Git", "", A_GIT_SHOW_DIFF, -1, "", 0)
        _try_add(cands, query, translations, russian, 0, "Find in Files (Project)", "Search", "Ctrl+Shift+F", A_SEARCH_FIELD, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Scan Project TODOs", "View", "", A_TODO_REFRESH, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Split Editor Vertically", "View", "", A_TOGGLE_SPLIT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Minimap", "View", "", A_TOGGLE_MINIMAP, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Breadcrumbs", "View", "", A_TOGGLE_BREADCRUMB, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Tool Window Sidebar", "View", "", A_TOGGLE_SIDEBAR, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Bottom Panel", "View", "Ctrl+J", A_TOGGLE_PANEL, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Switch Theme (Dark / Light)", "View", "", A_TOGGLE_THEME, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Main Menu Bar", "View", "", A_TOGGLE_MENU_BAR, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Open Terminal", "Tools", "", A_TERM_START, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Manage Plugins (Marketplace & Installed)...", "Plugins", "", A_OPEN_PLUGINS, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Install Mojo SDK Automatically...", "SDK", "", A_INSTALL_MOJO, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Refresh Git Status", "Git", "", A_GIT_REFRESH, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Settings...", "IDE", "Ctrl+Alt+S", A_SETTINGS, 0, "", 0)
        _try_add(
            cands, query, translations, russian, 0,
            "Switch to English" if russian else "Switch to Russian",
            "Interface language", "", A_UI_LANGUAGE, 0 if russian else 1, "", 0,
        )
        _try_add(cands, query, translations, russian, 0, "Welcome Screen", "File", "", A_RETURN_WELCOME, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "About moJoJo", "Help", "F1", A_ABOUT, 0, "", 0)

    # Project files (always shown in Files scope, or when query is typed in All scope)
    if scope == 1 or (scope == 0 and query.byte_length() > 0):
        for k in range(len(files)):
            var p = files[k]
            _try_add(cands, query, translations, russian, 1, file_name(p), p, "", 0, k, p, 1)

    # Symbols (always shown in Symbols scope, or when query is typed in All scope)
    if scope == 2 or (scope == 0 and query.byte_length() > 0):
        for k in range(len(symbols)):
            var sym = symbols[k].copy()
            var klabel = "def"
            if sym.kind == SYM_STRUCT:
                klabel = "struct"
            elif sym.kind == SYM_VAR:
                klabel = "var"
            elif sym.kind == SYM_ALIAS:
                klabel = "alias"
            _try_add(
                cands,
                query,
                translations,
                russian,
                2,
                sym.name,
                klabel + " — " + file_name(sym.path) + ":" + String(sym.line),
                "",
                0,
                k,
                sym.path,
                sym.line,
            )

    return _sort_top(cands, limit)
