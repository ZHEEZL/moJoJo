"""Search Everywhere / Command Palette item builder and fuzzy ranker."""

from std.collections import Dict, List
from src.core.util import fuzzy_match, substr, str_find_from, str_strip
from src.editor.commands import parse_location
from src.core.paths import file_name, path_eq
from src.language.index import Symbol, SYM_STRUCT, SYM_VAR, SYM_ALIAS
from src.ui.i18n import russian_catalog
from src.ui.tool_windows import tool_shortcuts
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
    A_GOTO_DEF,
    A_HOVER_DOC,
    A_RENAME_OPEN,
    A_QUICK_FIX,
    A_SPLIT_RIGHT,
    A_SPLIT_DOWN,
    A_FOCUS_PANE,
    A_UNSPLIT,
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
    A_PALETTE_OPEN,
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
    A_EXTEND_SELECTION,
    A_SHRINK_SELECTION,
    A_CLOSE_TAB,
    A_DEL_LINE,
    A_RETURN_WELCOME,
    A_NAV_BACK,
    A_NAV_FORWARD,
    A_STRUCT_POPUP,
    A_OPTIMIZE_IMPORTS,
    A_BOOKMARK_TOGGLE,
    A_BOOKMARK_POPUP,
    A_MC_ADD_NEXT,
    A_COLUMN_MODE, A_CLONE_ABOVE, A_CLONE_BELOW, A_LINE_END_CARETS,
    A_MC_SELECT_ALL, A_MC_DROP_LAST,
    A_TODO_REFRESH,
    A_GIT_SHOW_DIFF,
    A_TREE_NEW_FILE,
    A_TREE_NEW_DIR,
    A_RECENT_FILES,
    A_GENERATE_OPEN,
    A_SURROUND_OPEN,
    A_REFACTOR_OPEN,
    A_EXTRACT_VAR,
    A_EXTRACT_COMPTIME,
    A_EXTRACT_FUNC,
    A_INLINE_VAR,
    A_CLIPBOARD_OPEN,
    A_FIF_OPEN,
    A_QUICK_DEF_OPEN,
    A_RUN_CFG_EDIT,
    A_DEBUG_START,
    A_BREAKPOINT,
    A_VIEW_BREAKPOINTS,
    A_MUTE_BREAKPOINTS,
    A_BP_EDIT,
    A_DEBUG_RESUME,
    A_STEP_OVER,
    A_STEP_INTO,
    A_STEP_OUT,
    A_DEBUG_WATCH,
    A_RUN_TESTS,
    A_TEST_PROJECT,
    A_TEST_HISTORY,
    A_TEST_FAILED,
    A_NOTIF_OPEN,
    A_JOIN_LINES,
    A_TOGGLE_CASE,
    A_SORT_LINES,
    A_BLOCK_COMMENT,
    A_TOGGLE_WRAP,
    A_TOGGLE_WS,
    A_TOGGLE_GUIDES,
    A_TOGGLE_CODE_VISION,
    A_TAB_PIN,
    A_REOPEN_TAB,
    A_TREE_LOCATE,
    A_SCRATCH_NEW,
    A_UPDATE_CHECK,
)


comptime SEARCH_ALL = 0
comptime SEARCH_FILES = 1
comptime SEARCH_SYMBOLS = 2
comptime SEARCH_ACTIONS = 3
comptime SEARCH_TYPES = 4
comptime SEARCH_TEXT = 5


def search_scopes() -> List[Int]:
    return [SEARCH_ALL, SEARCH_TYPES, SEARCH_FILES, SEARCH_SYMBOLS, SEARCH_ACTIONS, SEARCH_TEXT]


def search_shortcut(vk: Int, ctrl: Bool, shift: Bool, alt: Bool) -> Int:
    if ctrl and vk == 78:
        if shift:
            return SEARCH_SYMBOLS if alt else SEARCH_FILES
        if not alt:
            return SEARCH_TYPES
    if ctrl and shift and not alt and vk == 65:
        return SEARCH_ACTIONS
    return -1


def next_scope(scope: Int, backwards: Bool) -> Int:
    var scopes = search_scopes()
    for i in range(len(scopes)):
        if scopes[i] == scope:
            return scopes[(i + (len(scopes) - 1 if backwards else 1)) % len(scopes)]
    return SEARCH_ALL


def settings_pages() -> List[String]:
    return ["Appearance", "Keymap", "General", "Font", "Plugins", "Mojo Interpreter", "Terminal", "Git", "Live Templates", "Updates"]


def file_location(query: String) -> Tuple[String, Int, Int]:
    # Preserve the drive letter of an absolute Windows path.
    var drive = query.byte_length() > 2 and query.unsafe_ptr()[unsafe_offset=1] == 58 and (
        query.unsafe_ptr()[unsafe_offset=2] == 92 or query.unsafe_ptr()[unsafe_offset=2] == 47
    )
    var pos = str_find_from(query, ":", 2 if drive else 1)
    if pos > 0:
        var loc = parse_location(substr(query, pos + 1, query.byte_length()))
        if loc[0] > 0:
            return (substr(query, 0, pos), loc[0], loc[1])
    return (query, 0, 0)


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
    if kind == 0 or kind == 3 or kind == 4:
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
        subtitle_ru if russian and (kind == 0 or kind == 3 or kind == 4) else subtitle,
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
    recent: List[String] = List[String](),
) -> List[PaletteItem]:
    """Build fuzzy-ranked Search Everywhere items.
    Keep the scope IDs stable for callers. Use search_scopes for display order.
    """
    var cands = List[PaletteItem]()
    if (scope == SEARCH_ALL or scope == SEARCH_ACTIONS) and query.startswith("/"):
        var pages = settings_pages()
        var needle = str_strip(substr(query, 1, query.byte_length()))
        for i in range(len(pages)):
            _try_add(cands, needle, translations, russian, 0, pages[i], "Settings", "", A_SETTINGS, i + 1, "", 0)
        return _sort_top(cands, limit)

    var loc = file_location(query)
    var seen = Dict[String, Bool]()
    if scope == SEARCH_ALL or scope == SEARCH_FILES:
        for k in range(len(tabs)):
            var path = tabs[k].path
            if path.byte_length() > 0:
                seen[path.lower().replace("/", "\\")] = True
            var before = len(cands)
            _try_add(cands, loc[0], translations, russian, 3, tabs[k].name, "Open tab", "", 0, k, path, loc[1])
            if len(cands) == before and path.byte_length() > 0:
                _try_add(cands, loc[0], translations, russian, 3, tabs[k].name, path, "", 0, k, path, loc[1])
            if len(cands) > before and query.byte_length() == 0:
                for j in range(len(recent)):
                    if path_eq(path, recent[j]):
                        cands[before].score = 1000 - j
                        break
        if scope == SEARCH_ALL and query.byte_length() == 0:
            for j in range(len(recent)):
                var path = recent[j]
                var key = path.lower().replace("/", "\\")
                if key not in seen:
                    seen[key] = True
                    _try_add(cands, "", translations, russian, 4, file_name(path), "Recent Files", "", 0, 0, path, 0)
                    cands[len(cands) - 1].score = 1000 - j
            if len(cands) > 0:
                return _sort_top(cands, limit)

    # Actions (included in All and Actions)
    if scope == SEARCH_ALL or scope == SEARCH_ACTIONS:
        _try_add(cands, query, translations, russian, 0, "Run Current File", "Run", "F5", A_RUN, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Debug Current File", "Run", "Shift+F9", A_DEBUG_START, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "View Breakpoints", "Run", "Ctrl+Shift+F8", A_VIEW_BREAKPOINTS, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Mute Breakpoints", "Run", "", A_MUTE_BREAKPOINTS, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Edit Breakpoint", "Run", "", A_BP_EDIT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Line Breakpoint", "Run", "Ctrl+F8", A_BREAKPOINT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Resume Program", "Run", "F9", A_DEBUG_RESUME, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Step Over", "Run", "F8", A_STEP_OVER, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Step Into", "Run", "F7", A_STEP_INTO, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Step Out", "Run", "Shift+F8", A_STEP_OUT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Watch", "Run", "Alt+F8", A_DEBUG_WATCH, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Run Mojo Tests", "Run", "", A_RUN_TESTS, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Show Test History", "Run", "", A_TEST_HISTORY, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Run All Project Tests", "Run", "", A_TEST_PROJECT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Rerun Failed", "Run", "", A_TEST_FAILED, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Edit Run Configurations...", "Run", "", A_RUN_CFG_EDIT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Build Executable", "Build", "Ctrl+F9", A_BUILD, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Run Built Executable", "Run", "F6", A_RUN_EXE, 0, "", 0)
        if job_running:
            _try_add(cands, query, translations, russian, 0, "Stop Running Process", "Run", "F9", A_STOP, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Emit LLVM IR", "Compiler", "", A_EMIT_LLVM, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Emit Assembly (ASM)", "Compiler", "", A_EMIT_ASM, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "New File", "File", "Ctrl+Alt+Insert", A_NEW, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "New Scratch File (Mojo)", "File", "Ctrl+Alt+Shift+Insert", A_SCRATCH_NEW, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "New Project File...", "File", "", A_TREE_NEW_FILE, -1, "", 0)
        _try_add(cands, query, translations, russian, 0, "New Directory...", "File", "", A_TREE_NEW_DIR, -1, "", 0)
        _try_add(cands, query, translations, russian, 0, "Open File...", "File", "Ctrl+O", A_OPEN_FILE, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Open Folder...", "File", "", A_OPEN_FOLDER, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Go to Type", "Navigate", "Ctrl+N", A_PALETTE_OPEN, SEARCH_TYPES, "", 0)
        _try_add(cands, query, translations, russian, 0, "Go to File", "Navigate", "Ctrl+Shift+N", A_PALETTE_OPEN, SEARCH_FILES, "", 0)
        _try_add(cands, query, translations, russian, 0, "Go to Symbol", "Navigate", "Ctrl+Alt+Shift+N", A_PALETTE_OPEN, SEARCH_SYMBOLS, "", 0)
        _try_add(cands, query, translations, russian, 0, "Recent Files...", "Navigate", "Ctrl+E", A_RECENT_FILES, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Reopen Closed Tab", "Window", "Ctrl+Shift+T", A_REOPEN_TAB, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Select Opened File in Project", "Navigate", "", A_TREE_LOCATE, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Navigate Back", "Navigate", "Ctrl+Alt+Left", A_NAV_BACK, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Navigate Forward", "Navigate", "Ctrl+Alt+Right", A_NAV_FORWARD, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Show Bookmarks...", "Navigate", "Shift+F11", A_BOOKMARK_POPUP, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Notifications / Event Log", "View", "", A_NOTIF_OPEN, 0, "", 0)
        if has_tab:
            _try_add(cands, query, translations, russian, 0, "Generate Code (Alt+Insert)...", "Code", "Alt+Insert", A_GENERATE_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Surround With...", "Code", "Ctrl+Alt+T", A_SURROUND_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Refactor This...", "Refactor", "Ctrl+Alt+Shift+T", A_REFACTOR_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Extract Variable...", "Refactor", "Ctrl+Alt+V", A_EXTRACT_VAR, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Extract Constant (comptime)...", "Refactor", "Ctrl+Alt+C", A_EXTRACT_COMPTIME, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Extract Function...", "Refactor", "Ctrl+Alt+M", A_EXTRACT_FUNC, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Inline Variable", "Refactor", "Ctrl+Alt+N", A_INLINE_VAR, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Paste from Clipboard History...", "Edit", "Ctrl+Shift+V", A_CLIPBOARD_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Quick Definition", "View", "Ctrl+Shift+I", A_QUICK_DEF_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Join Lines", "Edit", "Ctrl+Shift+J", A_JOIN_LINES, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Toggle Case", "Edit", "Ctrl+Shift+U", A_TOGGLE_CASE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Sort Lines", "Edit", "", A_SORT_LINES, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Toggle Block Comment", "Code", "Ctrl+Shift+/", A_BLOCK_COMMENT, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Pin / Unpin Active Tab", "Window", "", A_TAB_PIN, -1, "", 0)
            _try_add(cands, query, translations, russian, 0, "File Structure Popup", "Navigate", "Ctrl+F12", A_STRUCT_POPUP, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Toggle Bookmark", "Navigate", "F11", A_BOOKMARK_TOGGLE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Save File", "File", "Ctrl+S", A_SAVE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Save As...", "File", "Ctrl+Shift+S", A_SAVE_AS, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Format Code", "Code", "Ctrl+Alt+L", A_FORMAT_DOC, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Optimize & Sort Imports", "Code", "Ctrl+Alt+O", A_OPTIMIZE_IMPORTS, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Toggle Line Comment", "Code", "Ctrl+/", A_COMMENT_LINE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Extend Selection", "Edit", "Ctrl+W", A_EXTEND_SELECTION, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Shrink Selection", "Edit", "Ctrl+Shift+W", A_SHRINK_SELECTION, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Close Tab", "Window", "Ctrl+F4", A_CLOSE_TAB, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Duplicate Line", "Edit", "Ctrl+D", A_DUP_LINE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Delete Line", "Edit", "Ctrl+Shift+K", A_DEL_LINE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Column Selection Mode", "Edit", "Alt+Shift+Insert", A_COLUMN_MODE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Clone Caret Above", "Edit", "", A_CLONE_ABOVE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Clone Caret Below", "Edit", "", A_CLONE_BELOW, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Add Carets to Ends of Selected Lines", "Edit", "Alt+Shift+G", A_LINE_END_CARETS, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Unselect Occurrence", "Edit", "Alt+Shift+J", A_MC_DROP_LAST, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Add Selection for Next Occurrence", "Edit", "Alt+J", A_MC_ADD_NEXT, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Select All Occurrences", "Edit", "Ctrl+Alt+Shift+J", A_MC_SELECT_ALL, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Rename Symbol", "Refactor", "Shift+F6 / F2", A_RENAME_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Go to Declaration", "Navigate", "Ctrl+B", A_GOTO_DEF, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Quick Documentation", "View", "Ctrl+Q", A_HOVER_DOC, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Find Usages", "Navigate", "Alt+F7", A_FIND_USAGES, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Show Context Actions / Quick Fix", "Code", "Alt+Enter", A_QUICK_FIX, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Go to Line...", "Navigate", "Ctrl+G", A_GOTO_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Find in File...", "Edit", "Ctrl+F", A_FIND_OPEN, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Replace in File...", "Edit", "Ctrl+R", A_FIND_REPLACE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Show Git Diff for Active File", "Git", "", A_GIT_SHOW_DIFF, -1, "", 0)
        _try_add(cands, query, translations, russian, 0, "Find in Files (Project)...", "Search", "Ctrl+Shift+F", A_FIF_OPEN, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Replace in Files (Project)...", "Search", "Ctrl+Shift+R", A_FIF_OPEN, 1, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Soft-Wrap Lines", "View", "", A_TOGGLE_WRAP, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Show Whitespaces", "View", "", A_TOGGLE_WS, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Indent Guides", "View", "", A_TOGGLE_GUIDES, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Code Vision Hints", "View", "", A_TOGGLE_CODE_VISION, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Scan Project TODOs", "View", "", A_TODO_REFRESH, 0, "", 0)
        if has_tab:
            _try_add(cands, query, translations, russian, 0, "Split Right", "View", "", A_SPLIT_RIGHT, -1, "", 0)
            _try_add(cands, query, translations, russian, 0, "Split Down", "View", "", A_SPLIT_DOWN, -1, "", 0)
            _try_add(cands, query, translations, russian, 0, "Go to Next Splitter", "View", "", A_FOCUS_PANE, 0, "", 0)
            _try_add(cands, query, translations, russian, 0, "Unsplit", "View", "", A_UNSPLIT, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Minimap", "View", "", A_TOGGLE_MINIMAP, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "Toggle Breadcrumbs", "View", "", A_TOGGLE_BREADCRUMB, 0, "", 0)
        for shortcut in tool_shortcuts():
            _try_add(cands, query, translations, russian, 0, shortcut.label, "Tool Windows", shortcut.keys, shortcut.action, shortcut.arg, "", 0)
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
        _try_add(cands, query, translations, russian, 0, "Check for Updates...", "Help", "", A_UPDATE_CHECK, 0, "", 0)
        _try_add(cands, query, translations, russian, 0, "About moJoJo", "Help", "F1", A_ABOUT, 0, "", 0)

    # Project files (always shown in Files scope, or when query is typed in All scope)
    if scope == SEARCH_FILES or (scope == SEARCH_ALL and query.byte_length() > 0):
        for k in range(len(files)):
            var p = files[k]
            if p.lower().replace("/", "\\") not in seen:
                _try_add(cands, loc[0], translations, russian, 1, file_name(p), p, "", 0, k, p, loc[1])

    # Symbols (always shown in Symbols scope, or when query is typed in All scope)
    if scope == SEARCH_SYMBOLS or scope == SEARCH_TYPES or (scope == SEARCH_ALL and query.byte_length() > 0):
        for k in range(len(symbols)):
            if scope == SEARCH_TYPES and symbols[k].kind != SYM_STRUCT:
                continue
            var sym = symbols[k].copy()
            var klabel = "def"
            if sym.kind == SYM_STRUCT:
                klabel = "struct"
                if sym.signature.startswith("trait "):
                    klabel = "trait"
                elif sym.signature.startswith("enum "):
                    klabel = "enum"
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
