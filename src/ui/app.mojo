"""moJoJo — native Mojo IDE redesigned after JetBrains PyCharm New UI (Islands)."""

from std.collections import Dict, List
from std.sys.defines import get_defined_string
from src.ui.i18n import russian_catalog, usage_count
from src.platform import host
from src.ui.theme import (
    Theme,
    THEME_ISLANDS_DARK,
    THEME_ISLANDS_LIGHT,
    make_theme,
    apply_accent,
    parse_hex_color,
    theme_count,
    theme_name,
)
from src.ui.model import (
    HEADER_H,
    STRIPE_W,
    RIGHT_STRIPE_W,
    ISLAND_GAP,
    ISLAND_R,
    TABBAR_H,
    BREADCRUMB_H,
    PANEL_HEAD_H,
    SB_H,
    TREE_ROW_H,
    DIAG_ROW_H,
    POPUP_MENU,
    POPUP_CONFIG,
    POPUP_SETTINGS,
    POPUP_ABOUT,
    POPUP_GOTO,
    POPUP_CLONE,
    POPUP_COMPLETE,
    POPUP_HOVER,
    POPUP_RENAME,
    POPUP_SIG,
    POPUP_PALETTE,
    POPUP_PROJECTS,
    POPUP_THEME,
    POPUP_GIT_BRANCHES,
    POPUP_STRUCTURE,
    POPUP_INTENTIONS,
    POPUP_BOOKMARKS,
    POPUP_FILE_INPUT,
    POPUP_DIFF,
    POPUP_OPEN_PROJECT,
    POPUP_RECENT_FILES,
    POPUP_GENERATE,
    POPUP_SURROUND,
    POPUP_REFACTOR,
    POPUP_CLIPBOARD,
    POPUP_FIND_IN_FILES,
    POPUP_QUICK_DEF,
    POPUP_RUN_CONFIG,
    POPUP_NOTIFICATIONS,
    POPUP_EXTRACT_INPUT,
    POPUP_UPDATE,
    POPUP_BREAKPOINTS,
    LEFT_PROJECT,
    LEFT_STRUCTURE,
    LEFT_GIT,
    BOT_PROBLEMS,
    BOT_RUN,
    BOT_TERMINAL,
    BOT_SEARCH,
    BOT_GIT,
    BOT_EMIT,
    BOT_TODO,
    BOT_DEBUG,
    A_NONE,
    A_MENU_FILE,
    A_MENU_EDIT,
    A_MENU_VIEW,
    A_MENU_NAVIGATE,
    A_MENU_CODE,
    A_MENU_REFACTOR,
    A_MENU_RUN,
    A_MENU_TOOLS,
    A_MENU_GIT,
    A_MENU_WINDOW,
    A_MENU_HELP,
    A_RUN,
    A_BUILD,
    A_STOP,
    A_RUN_EXE,
    A_CONFIG_COMBO,
    A_CONFIG_SET,
    A_ACT_SETTINGS,
    A_OPEN_FOLDER,
    A_REFRESH_TREE,
    A_LEFT_TAB,
    A_STRUCT_PICK,
    A_TAB,
    A_TAB_CLOSE,
    A_TAB_SCROLL_L,
    A_TAB_SCROLL_R,
    A_BREADCRUMB,
    A_TREE,
    A_PANEL_TAB,
    A_PANEL_CLOSE,
    A_DIAG,
    A_START_OPEN,
    A_START_NEW,
    A_START_FOLDER,
    A_START_RECENT,
    A_START_TEMPLATE,
    A_START_CLONE,
    A_START_SDK,
    A_NEW,
    A_OPEN_FILE,
    A_SAVE,
    A_SAVE_AS,
    A_CLOSE_TAB,
    A_EXIT,
    A_UNDO,
    A_REDO,
    A_CUT,
    A_COPY,
    A_PASTE,
    A_SELECT_ALL,
    A_TOGGLE_SIDEBAR,
    A_HIDE_ALL_TOOLS,
    A_HIDE_ACTIVE_TOOL,
    A_TOGGLE_PANEL,
    A_TOGGLE_THEME,
    A_TOGGLE_BREADCRUMB,
    A_FONT_UP,
    A_FONT_DOWN,
    A_FONT_RESET,
    A_ABOUT,
    A_GITHUB,
    A_SETTINGS,
    A_DLG_CLOSE,
    A_DLG_CANCEL,
    A_DLG_OK,
    A_DLG_THEME_NEXT,
    A_DLG_ACCENT_FIELD,
    A_DLG_ACCENT_APPLY,
    A_DLG_ACCENT_RESET,
    A_DLG_FONT_MINUS,
    A_DLG_FONT_PLUS,
    A_DLG_FONT_RESET,
    A_DLG_BROWSE_SDK,
    A_DLG_AUTODETECT,
    A_DLG_CONFIG_DEBUG,
    A_DLG_CONFIG_RELEASE,
    A_DLG_APPLY,
    A_DLG_FIELD_SDK,
    A_DLG_FIELD_FONT,
    A_DLG_ABOUT_CLOSE,
    A_SET_CAT,
    A_CYCLE_TAB, A_KEY_ROW, A_KEY_EDIT, A_KEY_CLEAR, A_KEY_RESET,
    A_KEY_RESET_ALL, A_KEY_ACCEPT, A_KEY_CANCEL, A_KEY_FILTER,
    A_KEY_LOOKUP, A_KEY_IMPORT, A_KEY_EXPORT,
    A_ACCENT_PRESET,
    A_DLG_SHELL,
    A_DRAG_SIDEBAR,
    A_DRAG_PANEL,
    A_VSCROLL_THUMB,
    A_VSCROLL_TRACK,
    A_HSCROLL_THUMB,
    A_HSCROLL_TRACK,
    A_FIND_OPEN,
    A_FIND_REPLACE,
    A_FIND_NEXT,
    A_FIND_PREV,
    A_FIND_CLOSE,
    A_FIND_FIELD,
    A_REPL_FIELD,
    A_FIND_CASE,
    A_FIND_WORD,
    A_FIND_SELECT_ALL,
    A_FIND_SELECTION,
    A_REPLACE_ONE,
    A_REPLACE_ALL,
    A_FIND_REGEX,
    A_GOTO_OPEN,
    A_GOTO_FIELD,
    A_GOTO_APPLY,
    A_GOTO_CLOSE,
    A_EOL_TOGGLE,
    A_TOGGLE_SPLIT,
    A_SPLIT_RIGHT,
    A_SPLIT_DOWN,
    A_FOCUS_PANE,
    A_DRAG_SPLIT,
    A_UNSPLIT,
    A_TOGGLE_MINIMAP,
    A_CLONE_FIELD,
    A_CLONE_APPLY,
    A_CLONE_CLOSE,
    A_SEARCH_FIELD,
    A_SEARCH_RUN,
    A_SEARCH_CASE,
    A_SEARCH_HIT,
    A_SEARCH_CLEAR,
    A_TERM_START,
    A_TERM_FIELD,
    A_TERM_CLEAR,
    A_TERM_RESTART,
    A_TERM_SHELL,
    A_OUTPUT_CLEAR,
    A_OUTPUT_RAW,
    A_FONT_PICK,
    A_FONT_SCROLL,
    A_FONT_SIZE,
    A_FONT_CLEAR,
    A_OUTPUT_LOCATION,
    A_COMPLETE_OPEN,
    A_COMPLETE_PICK,
    A_GOTO_DEF,
    A_HOVER_DOC,
    A_FIND_USAGES,
    A_RENAME_OPEN,
    A_RENAME_FIELD,
    A_RENAME_APPLY,
    A_RENAME_CLOSE,
    A_FORMAT_DOC,
    A_QUICK_FIX,
    A_WIN_MIN,
    A_WIN_MAX,
    A_WIN_CLOSE,
    A_HAMBURGER,
    A_PROJECT_POPUP,
    A_GIT_WIDGET,
    A_PALETTE_OPEN,
    A_PALETTE_FIELD,
    A_PALETTE_PICK,
    A_GIT_REFRESH,
    A_GIT_FILE,
    A_GIT_STAGE_ALL,
    A_GIT_COMMIT,
    A_GIT_MSG_FIELD,
    A_EMIT_LLVM,
    A_EMIT_ASM,
    A_EMIT_REFRESH,
    A_EMIT_OPEN,
    A_WEL_TAB,
    A_WEL_FILTER,
    A_WEL_RECENT_DEL,
    A_COMMENT_LINE,
    A_DUP_LINE,
    A_EXTEND_SELECTION,
    A_SHRINK_SELECTION,
    A_DEL_LINE,
    A_MOVE_UP,
    A_MOVE_DOWN,
    A_STATUS_PROBLEMS,
    A_RETURN_WELCOME,
    A_PROJ_PICK_RECENT,
    A_THEME_POPUP,
    A_NEXT_DIAG,
    A_PREV_DIAG,
    A_PROJECT_VIEW_POPUP,
    A_EXT_LIBS,
    A_TOGGLE_MENU_BAR,
    A_SET_SEARCH,
    A_SET_SEARCH_CLEAR,
    A_SET_GROUP_TOGGLE,
    A_TREE_ROOT_TOGGLE,
    A_GIT_CHANGES_TOGGLE,
    A_PLUG_TAB,
    A_PLUG_SELECT,
    A_PLUG_INSTALL,
    A_PLUG_TOGGLE,
    A_PLUG_REMOVE,
    A_PLUG_RELOAD,
    A_PLUG_OPEN_DIR,
    A_PLUG_RUN,
    A_OPEN_PLUGINS,
    A_FOLD_ALL,
    A_UNFOLD_ALL,
    A_RELOAD_DISK,
    A_INSTALL_MOJO,
    A_GIT_CHECK,
    A_GIT_CHECK_ALL,
    A_GIT_AMEND,
    A_GIT_COMMIT_PUSH,
    A_GIT_PUSH,
    A_GIT_PULL,
    A_GIT_ROLLBACK,
    A_GIT_LOG_SELECT,
    A_GIT_LOG_FILTER,
    A_GIT_BRANCH_PICK,
    A_GIT_COMMIT_FILE,
    A_GIT_LOCAL_TOGGLE,
    A_GIT_REMOTE_TOGGLE,
    A_GIT_POPUP_OPEN,
    A_GIT_POPUP_SEARCH,
    A_GIT_POPUP_NEW_BRANCH,
    A_GIT_POPUP_CHECKOUT_REF,
    A_GIT_POPUP_LOCAL_TOGGLE,
    A_GIT_POPUP_REMOTE_TOGGLE,
    A_GIT_CHECKOUT_LOCAL,
    A_GIT_CHECKOUT_REMOTE,
    A_GIT_POPUP_SUBMIT,
    A_GIT_POPUP_BACK,
    A_GIT_FETCH,
    A_GIT_OPEN_COMMIT,
    A_NAV_BACK,
    A_NAV_FORWARD,
    A_STRUCT_POPUP,
    A_STRUCT_POPUP_PICK,
    A_INTENTION_PICK,
    A_OPTIMIZE_IMPORTS,
    A_BOOKMARK_TOGGLE,
    A_BOOKMARK_POPUP,
    A_BOOKMARK_PICK,
    A_BOOKMARK_DEL,
    A_MC_ADD_NEXT,
    A_COLUMN_MODE, A_CLONE_ABOVE, A_CLONE_BELOW, A_LINE_END_CARETS,
    A_MC_DROP_LAST,
    A_MC_SELECT_ALL,
    A_TODO_REFRESH,
    A_TODO_FILTER,
    A_TODO_PICK,
    A_PALETTE_SCOPE,
    A_TREE_NEW_FILE,
    A_TREE_NEW_DIR,
    A_TREE_RENAME,
    A_TREE_DELETE,
    A_TREE_COPY_PATH,
    A_TREE_REVEAL,
    A_FILE_INPUT_APPLY,
    A_FILE_INPUT_CLOSE,
    A_FILE_INPUT_FIELD,
    A_TAB_CLOSE_OTHERS,
    A_TAB_CLOSE_ALL,
    A_TAB_COPY_PATH,
    A_TAB_REVEAL,
    A_GIT_SHOW_DIFF,
    A_DIFF_CLOSE,
    A_OPEN_PROJ_THIS,
    A_OPEN_PROJ_NEW,
    A_OPEN_PROJ_CANCEL,
    A_UI_LANGUAGE,
    A_RECENT_FILES,
    A_RECENT_PICK_TOOL,
    A_RECENT_PICK_FILE,
    A_GENERATE_OPEN,
    A_GENERATE_PICK,
    A_SURROUND_OPEN,
    A_SURROUND_PICK,
    A_REFACTOR_OPEN,
    A_REFACTOR_PICK,
    A_EXTRACT_VAR,
    A_EXTRACT_COMPTIME,
    A_EXTRACT_FUNC,
    A_INLINE_VAR,
    A_EXTRACT_FIELD,
    A_EXTRACT_APPLY,
    A_EXTRACT_CLOSE,
    A_CLIPBOARD_OPEN,
    A_CLIPBOARD_PICK,
    A_FIF_OPEN,
    A_FIF_FIELD_Q,
    A_FIF_FIELD_R,
    A_FIF_FIELD_MASK,
    A_FIF_CASE,
    A_FIF_WHOLE,
    A_FIF_REPLACE_MODE,
    A_FIF_PICK,
    A_FIF_OPEN_WIN,
    A_FIF_REPLACE_ALL,
    A_FIF_CLOSE,
    A_QUICK_DEF_OPEN,
    A_QUICK_DEF_GOTO,
    A_RUN_CFG_EDIT,
    A_RUN_CFG_SELECT,
    A_RUN_CFG_ADD,
    A_RUN_CFG_DEL,
    A_RUN_CFG_FIELD,
    A_RUN_CFG_KIND,
    A_RUN_CFG_OPT,
    A_RUN_CFG_SAVE,
    A_RUN_CFG_CLOSE,
    A_DEBUG_START,
    A_BREAKPOINT,
    A_VIEW_BREAKPOINTS,
    A_MUTE_BREAKPOINTS,
    A_BP_PICK,
    A_BP_ENABLED,
    A_BP_SUSPEND,
    A_BP_TEMP,
    A_BP_CONDITION,
    A_BP_LOG,
    A_BP_REMOVE,
    A_BP_JUMP,
    A_BP_SAVE,
    A_BP_ADD,
    A_BP_EDIT,
    A_DEBUG_RESUME,
    A_STEP_OVER,
    A_STEP_INTO,
    A_STEP_OUT,
    A_DEBUG_FRAME,
    A_DEBUG_WATCH,
    A_DEBUG_LOCAL,
    A_DEBUG_UNWATCH,
    A_RUN_TESTS,
    A_TEST_RESULT,
    A_TEST_FAILED,
    A_TEST_REPEAT,
    A_TEST_FILTER,
    A_TEST_CONSOLE,
    A_TEST_SINGLE,
    A_TEST_PROJECT,
    A_TEST_TREE,
    A_TEST_GROUP,
    A_TEST_FILE,
    A_TEST_HISTORY,
    A_TEST_RESTORE,
    A_TEST_COMPARE,
    A_TEST_BASELINE,
    A_TEST_CLEAR_HISTORY,
    A_TEST_LIVE,
    A_TEST_CHANGES,
    A_UPDATE_CHECK,
    A_UPDATE_OPEN,
    A_UPDATE_START,
    A_UPDATE_RESTART,
    A_UPDATE_LATER,
    A_UPDATE_IGNORE,
    A_UPDATE_CANCEL,
    A_UPDATE_OPEN_GH,
    A_UPDATE_TOGGLE_AUTO,
    A_UPDATE_TOGGLE_BG,
    A_UPDATE_CHANNEL,
    A_UPDATE_CLEAR_IGNORED,
    A_NOTIF_OPEN,
    A_NOTIF_CLEAR,
    A_TOAST_DISMISS,
    A_HOVER_QUICKFIX,
    A_JOIN_LINES,
    A_TOGGLE_CASE,
    A_SORT_LINES,
    A_BLOCK_COMMENT,
    A_START_LINE_BELOW,
    A_START_LINE_ABOVE,
    A_TOGGLE_WRAP,
    A_TOGGLE_WS,
    A_TOGGLE_GUIDES,
    A_TOGGLE_CODE_VISION,
    A_TAB_WIDTH_TOGGLE,
    A_TAB_PIN,
    A_TAB_CLOSE_RIGHT,
    A_TAB_CLOSE_UNMOD,
    A_REOPEN_TAB,
    A_TREE_LOCATE,
    A_TREE_COLLAPSE_ALL,
    A_EXT_LIB_TOGGLE,
    A_EXT_LIB_OPEN,
    A_SCRATCH_NEW,
    A_PROB_SCOPE,
    A_PROB_FILTER,
    A_STRUCT_SORT,
    A_PARAM_INFO,
    A_BREADCRUMB_CLICK,
    A_TEMPLATE_INSERT,
    A_TERM_NEW_TAB,
    A_TERM_PICK_TAB,
    A_TERM_CLOSE_TAB,
    A_LIVE_TPL_SELECT,
    Tab,
    NotifItem,
    Hit,
    PopupItem,
    PaletteItem,
    NavSpot,
    Bookmark,
    menu_item,
    menu_sep,
)
from src.graphics.canvas import (
    Canvas,
    FONT_UI,
    FONT_MONO,
    FONT_PREVIEW,
    LEFT,
    CENTER,
    RIGHT,
    VCENTER,
    WRAP,
    ELLIPSIS,
)
from src.ui import icons
from src.editor import scintilla
from src.editor.workspace_view import capture_view, restore_view, decode_layout
from src.editor.commands import line_comment, parse_location
from src.editor.find_history import FindHistory, missing_group
from src.editor.selection import SelectionHistory, SelectionFrame, SelectionRange
from src.editor.lexer import lex, lex_for_file, language_name, compute_fold_levels
from src.editor.git_gutter import (
    GutterMark,
    GUTTER_ADD,
    GUTTER_MOD,
    GUTTER_DEL,
    compute_git_gutter,
    git_status_for_path,
)
from src.editor.multicursor import (
    carets_at_line_ends, clone_caret, column_mode, toggle_column_mode, skip_occurrence, MAX_CARETS,
    add_next_occurrence,
    drop_last_occurrence,
    select_all_occurrences,
    selection_status_text,
)
from src.core.paths import dir_name, file_name, join, stem, ext_lower, path_eq
from src.core.util import (
    split_lines,
    substr,
    str_find,
    str_find_from,
    str_strip,
    str_ends_with,
    starts_with,
    utf8_append,
    utf8_pop,
    strip_bom,
    strip_ansi,
    trim_cr,
    with_alpha,
    spaces,
    bytes_to_string,
    project_initials,
    project_badge_colors,
)
from src.settings.settings import (
    Settings,
    ProjectWorkspace,
    load_settings,
    save_settings,
    load_session,
    save_session,
    save_project_workspace,
    load_project_workspace,
    workspace_file,
    recent_list,
    recent_add,
    write_lock,
    clear_lock,
    crashed_last_run,
    save_recovery,
    load_recovery,
    clear_recovery,
    updated_marker_file,
)
from src.core.update import (
    UpdateManager,
    UPD_IDLE,
    UPD_CHECKING,
    UPD_AVAILABLE,
    UPD_DOWNLOADING_SUMS,
    UPD_DOWNLOADING,
    UPD_READY,
    UPD_ERROR,
    UPD_CH_STABLE,
    UPD_CH_EAP,
    UEV_NONE,
    UEV_PROGRESS,
    UEV_AVAILABLE,
    UEV_UP_TO_DATE,
    UEV_READY,
    UEV_READY_RESTART,
    UEV_ERROR,
    AUTO_CHECK_INTERVAL_SEC,
    RELEASES_WEB_URL,
    format_bytes,
    format_release_notes_lines,
    is_dev_build_dir,
    launch_detached_updater,
)
from src.workspace.project import Project, TreeRow
from src.workspace.search import (
    Match,
    search_project,
    search_project_ex,
    replace_in_project,
    find_usages, local_usages,
    count_rename_in_project,
    rename_in_project,
    collect_project_files,
)
from src.core.ansi import AnsiSpan, ansi_palette_color, clean_ansi_keep_sgr, parse_ansi_line
from src.language.refactor import (
    GenerateOption,
    SurroundOption,
    RefactorOption,
    REF_RENAME,
    REF_EXTRACT_VAR,
    REF_EXTRACT_COMPTIME,
    REF_EXTRACT_FUNC,
    REF_INLINE_VAR,
    collect_generate_options,
    apply_generate_option,
    collect_surround_options,
    surround_lines,
    collect_refactor_options,
    is_mojo_var_decl_line,
    extract_variable,
    extract_comptime,
    extract_function,
    inline_variable,
    join_lines_range,
    toggle_case_text,
    sort_lines_range,
    toggle_block_comment_range,
)
from src.language.templates import (
    LiveTemplate,
    mojo_live_templates,
    live_template_symbols,
    find_live_template,
    expand_live_template_at,
    expand_postfix_at,
)
from src.compiler.test_session import is_test_function
from src.compiler.test_batch import TestBatch
from src.compiler.test_history import HistoryEntry, save_report, read_report, list_history, compare_reports, clear_history
from src.compiler.run_config import (
    RunConfig,
    RC_RUN,
    RC_TEST,
    RC_BUILD,
    default_run_configs,
    load_run_configs,
    save_run_configs,
    run_config_command,
)
from src.workspace.todo import TodoItem, scan_project_todos, scan_todos_in_text
from src.language.intentions import (
    Intention,
    INT_FIXIT,
    INT_AUTO_IMPORT,
    INT_TOGGLE_DEF_FN,
    INT_ADD_DOCSTRING,
    INT_OPTIMIZE_IMPORTS,
    INT_WRAP_TRY,
    INT_QUICK_REPLACE_LINE,
    INT_MOJO_INVERT_IF,
    INT_MOJO_ADD_TYPE,
    INT_MOJO_ADD_RETURN_NONE,
    INT_C_AUTO_INCLUDE,
    INT_C_ADD_PRAGMA_ONCE,
    INT_C_ADD_HEADER_GUARD,
    INT_C_CONVERT_GUARD,
    INT_C_WRAP_EXTERN_C,
    INT_C_TOGGLE_INCLUDE_STYLE,
    INT_C_ADD_DOXYGEN,
    INT_C_USE_NULLPTR,
    INT_C_INVERT_IF,
    INT_C_WRAP_TRY,
    INT_C_WRAP_IF,
    INT_C_WRAP_IFDEF,
    INT_C_SPLIT_DECL,
    INT_C_GEN_BODY,
    INT_C_OPTIMIZE_INCLUDES,
    is_c_family_path,
    is_quickfix_intention,
    intention_subtitle_is_code,
    collect_intentions,
    insert_import_line,
    optimize_imports_for_file,
    toggle_def_fn_line,
    add_docstring_below,
    wrap_line_try_except,
    apply_replace_line_payload,
    invert_mojo_if_line,
    add_mojo_var_type_line,
    add_mojo_return_none_line,
    insert_c_include,
    add_c_pragma_once,
    add_c_header_guard,
    convert_pragma_once_to_guard,
    wrap_c_extern_c,
    toggle_c_include_style,
    add_c_doxygen_above,
    replace_c_null_with_nullptr,
    invert_c_if_line,
    wrap_c_line_try_catch,
    wrap_c_line_if,
    wrap_c_line_ifdef,
    split_c_decl_line,
    generate_c_func_body,
)
from src.language.index import (
    Symbol,
    SYM_FUNC,
    SYM_STRUCT,
    SYM_VAR,
    SYM_ALIAS,
    SYM_MODULE,
    index_project_with_usages,
    UsageIndex,
    index_text,
    find_symbol,
    enclosing_symbol,
    completions,
    word_at,
)
from src.language.stdlib_db import smart_completions, resolve_hover_symbol, stdlib_modules, render_stdlib_stub
from src.language.format import format_mojo
from src.language.imports import import_diagnostics
from src.language.palette import (
    build_palette, file_location, search_scopes, next_scope, settings_pages,
    SEARCH_ALL, SEARCH_TYPES, SEARCH_FILES, SEARCH_SYMBOLS, SEARCH_ACTIONS, SEARCH_TEXT,
)
from src.workspace.palette_scan import TextScan, palette_symbols
from src.ui.tool_windows import ToolLayout
from src.ui.keymap import Keymap, chord, key_label, allowed_key
from src.language.modules import ModuleMap, original_name
from src.language.scopes import Scopes, analyze, local_scopes, valid_name, LOCAL_PARAM, LOCAL_IMPORT, ARG_LABEL
from src.plugins.manager import (
    PluginInfo,
    discover_plugins,
    install_plugin,
    set_plugin_enabled,
    uninstall_plugin,
    user_plugins_dir,
    decode_plugin_escapes,
)
from src.git.repo import (
    GitState,
    GitFile,
    GitCommit,
    empty_git,
    git_exe_path,
    win_quote_arg,
    refresh_git,
    refresh_git_preserving,
    git_local_upstream,
    git_commit_files,
    git_diff,
    git_commit_diff,
    git_stage_all,
    git_rollback_file,
    git_commit_checked,
    git_commit,
    git_checkout_branch,
    git_create_branch,
    git_checkout_remote,
    git_push,
    git_pull,
)
from src.git.graph import GraphRow, MAX_GRAPH_LANES, compute_commit_graph
from src.compiler.sdk import Sdk, detect_sdk
from src.compiler.live import LiveCheck, scoped_errors
from src.compiler import debugger
from src.compiler.runner import (
    JOB_DEBUG_BUILD,
    JOB_DEBUG,
    debug_build_command,
    trim_console,
    Job,
    empty_job,
    start_job,
    start_job_direct,
    poll_job,
    kill_job,
    run_file_command,
    build_command,
    emit_command,
    clone_command,
    install_sdk_command,
    copy_runtime_dlls,
    quote,
    JOB_NONE,
    JOB_RUN_FILE,
    JOB_TEST,
    JOB_BUILD,
    JOB_RUN_EXE,
    JOB_CLONE,
    JOB_EMIT,
    JOB_INSTALL_SDK,
    JOB_GIT_OP,
)
from src.compiler.diagnostics import (
    Diag,
    parse_diagnostics,
    diagnostic_label,
    format_output,
    count_errors,
    count_warnings,
)

comptime APP_VERSION = get_defined_string["APP_VERSION", "2026.12.2"]()
comptime VSCROLL_W = 14
comptime HSCROLL_H = 10


def find_hit(hits: List[Hit], x: Int, y: Int) -> Int:
    var i = len(hits) - 1
    while i >= 0:
        if x >= hits[i].x and x < hits[i].x + hits[i].w and y >= hits[i].y and y < hits[i].y + hits[i].h:
            return i
        i -= 1
    return -1


def detect_eol(text: String) -> Int:
    var n = text.byte_length()
    var i = 0
    while i < n:
        if Int(text.unsafe_ptr()[i]) == 10:
            if i > 0 and Int(text.unsafe_ptr()[i - 1]) == 13:
                return 0
            return 2
        i += 1
    return 0


def eol_label(mode: Int) -> String:
    return "LF" if mode == 2 else "CRLF"


def clamp_int(v: Int, lo: Int, hi: Int) -> Int:
    if v < lo:
        return lo
    if v > hi:
        return hi
    return v


def _clipboard_single_line() -> String:
    var buf = List[Byte](length=8192, fill=0)
    var raw = host.clipboard_get(buf)
    if raw.byte_length() == 0:
        return ""
    var out = List[Byte]()
    var n = raw.byte_length()
    var p = raw.unsafe_ptr()
    for i in range(n):
        var c = Int(p[i])
        if c == 13 or c == 10:
            break
        if c >= 32 and c != 127:
            out.append(Byte(c))
    return bytes_to_string(out)


def config_label(cfg: Int) -> String:
    return "Release" if cfg != 0 else "Debug"


def _file_icon(name: String) -> Int:
    var ext = ext_lower(name)
    if ext == ".mojo":
        return icons.ICON_MOJO
    if ext == ".json":
        return icons.ICON_FILE_JSON
    if ext == ".md" or ext == ".txt":
        return icons.ICON_FILE_MD
    if ext == ".csv" or ext == ".tsv":
        return icons.ICON_FILE_CSV
    if ext == ".toml" or ext == ".cfg" or ext == ".ini" or ext == ".yaml" or ext == ".yml" or ext == ".lock":
        return icons.ICON_FILE_CFG
    if ext == ".ps1" or ext == ".sh" or ext == ".bat" or ext == ".cmd":
        return icons.ICON_FILE_SCRIPT
    if (
        ext == ".cpp" or ext == ".c" or ext == ".cc" or ext == ".cxx" or ext == ".c++"
        or ext == ".h" or ext == ".hpp" or ext == ".hh" or ext == ".hxx" or ext == ".h++"
        or ext == ".ipp" or ext == ".inl" or ext == ".tpp" or ext == ".cu" or ext == ".cuh"
        or ext == ".m" or ext == ".mm"
        or ext == ".py" or ext == ".js" or ext == ".ts" or ext == ".rs"
    ):
        return icons.ICON_FILE_CODE
    return icons.ICON_FILE


def _is_id_char(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _accent_preset_hex(idx: Int) -> String:
    if idx == 1:
        return "FF7549"
    if idx == 2:
        return "2F9E5B"
    if idx == 3:
        return "8B5CF6"
    if idx == 4:
        return "E11D48"
    return "3574F0"


def _load_app_icon() -> None:
    var exe_dir = host.get_exe_dir()
    var c1 = join(exe_dir, "mojojo.ico")
    var c2 = join(exe_dir, "assets\\mojojo.ico")
    var c3 = "assets\\mojojo.ico"
    if host.fs_exists(c1):
        _ = host.load_icon(c1)
    elif host.fs_exists(c2):
        _ = host.load_icon(c2)
    elif host.fs_exists(c3):
        _ = host.load_icon(c3)


struct App(Movable):
    var settings: Settings
    var translations: Dict[String, String]
    var theme: Theme
    var sdk: Sdk
    var project: Project
    var tabs: List[Tab]
    var active: Int
    var selection_history: SelectionHistory
    var live: LiveCheck
    var diags: List[Diag]
    var import_diags: List[Diag]
    var job: Job
    var last_exe: String
    var pending_exe: String
    var hits: List[Hit]
    var popup_hits: List[Hit]
    var hot: Int
    var popup_hot: Int
    var mx: Int
    var my: Int
    var popup_mx: Int
    var popup_my: Int
    var w: Int
    var h: Int
    var dirty: Bool
    var title: String
    var sidebar_open: Bool
    var tool_layout: ToolLayout
    var sidebar_w: Int
    var left_tab: Int
    var panel_open: Bool
    var panel_h: Int
    var panel_h_cur: Int
    var bottom_tab: Int
    var menu_strip_open: Bool
    var drag: Int        # 0 none, 1 sidebar, 2 panel, 3 vscroll, 4 hscroll
    var drag_x: Int
    var drag_y: Int
    var drag_val: Int
    var popup_kind: Int
    var popup_x: Int
    var popup_y: Int
    var popup_w: Int
    var popup_h: Int
    var popup_items: List[PopupItem]
    var menu_which: Int
    var settings_cat: Int
    var field_focus: Int
    var edit_sdk: String
    var edit_font: String
    var edit_size: Int
    var font_search: String
    var font_names: List[String]
    var font_matches: List[Int]
    var font_scroll: Int
    var edit_accent: String
    var quit_requested: Bool
    var frame_no: Int
    var sci_x: Int
    var sci_y: Int
    var sci_w: Int
    var sci_h: Int
    var sci_visible: Bool
    var want_sci_focus: Bool
    var dump_path: String
    var status_msg: String
    var dpi: Int
    var animating: Bool
    # Scroll state for lists & editor custom scrollbars
    var tree_scroll: Int
    var struct_scroll: Int
    var diag_scroll: Int
    var output_scroll: Int
    var output_stick: Bool
    var edit_raw_output: Bool
    var output_links: List[Diag]
    var tab_scroll: Int
    var tab_scroll_ensure: Bool
    var vscroll_first: Int
    var vscroll_on_scr: Int
    var vscroll_total: Int
    var hscroll_xoff: Int
    var hscroll_width: Int
    var hscroll_vw: Int
    var vthumb_y: Int
    var vthumb_h: Int
    var vtrack_y: Int
    var vtrack_h: Int
    var hthumb_x: Int
    var hthumb_w: Int
    var htrack_x: Int
    var htrack_w: Int
    # Find / replace
    var find_open: Bool
    var find_replace: Bool
    var find_text: String
    var repl_text: String
    var find_focus: Int
    var find_case: Bool
    var find_word: Bool
    var find_highlight: Bool
    var find_regex: Bool
    var find_in_selection: Bool
    var find_preview: String
    var find_preview_for: String
    var find_bad_group: Int
    var find_history: FindHistory
    var repl_history: FindHistory
    var find_msg: String
    var find_match_idx: Int
    var find_match_total: Int
    var find_match_capped: Bool
    var goto_text: String
    var goto_msg: String
    var clone_text: String
    var clone_msg: String
    var clone_busy: Bool
    var clone_target: String
    var pending_open_project: String
    # Tab drag
    var tab_drag_idx: Int
    var tab_drag_x: Int
    var tab_drag_active: Bool
    var tab_drag_tw: Int
    # Background polls
    var ext_check_ms: Int
    var recovery_ms: Int
    var git_check_ms: Int
    # Code intelligence
    var symbols: List[Symbol]
    var usage: UsageIndex
    var outline: List[Symbol]
    var project_files: List[String]
    var index_root: String
    var complete_items: List[Symbol]
    var complete_prefix: String
    var complete_start: Int
    var complete_ctx: Int
    var hover_sym: Symbol
    var hover_mod: String
    var hover_from_mouse: Bool
    var hover_in_popup: Bool
    var hover_hide_at_ms: Int
    var hover_anchor_x: Int
    var hover_anchor_y: Int
    var last_hl_word: String
    var last_hl_binding: Int
    var active_scopes: Scopes
    var sig_sym: Symbol
    var sig_arg: Int
    var autoclose_busy: Bool
    var need_relex: Bool
    # Split & minimap
    var style_version: Int
    var split_id: Int
    var split_second: Bool
    var split_down: Bool
    var split_ratio: Int
    var split_extent: Int
    var split_on: Bool
    var split_x: Int
    var split_y: Int
    var split_w: Int
    var split_h: Int
    var split_visible: Bool
    var minimap_on: Bool
    var minimap_x: Int
    var minimap_y: Int
    var minimap_w: Int
    var minimap_h: Int
    var minimap_visible: Bool
    # Welcome window
    var welcome_on: Bool
    var welcome_w: Int
    var welcome_h: Int
    var welcome_hits: List[Hit]
    var welcome_hot: Int
    var welcome_mx: Int
    var welcome_my: Int
    var welcome_drawing: Bool
    var welcome_tab: Int
    var welcome_filter: String
    var welcome_filter_focus: Bool
    # Search in project
    var search_text: String
    var search_case: Bool
    var search_focus: Bool
    var search_msg: String
    var search_matches: List[Match]
    var search_scroll: Int
    # Rename
    var rename_text: String
    var rename_old: String
    var rename_local: Int
    var rename_count: Int
    var rename_kind: Int
    var rename_target: String
    var rename_msg: String
    # Terminal
    var term_on: Bool
    var term_focus: Bool
    var term_out: String
    var term_raw: String
    var term_input: String
    var term_scroll: Int
    var term_stick: Bool
    var term_history: List[String]
    var term_hist_idx: Int
    var term_cols: Int
    var term_rows: Int
    # Search Everywhere palette
    var palette_query: String
    var palette_items: List[PaletteItem]
    # Git Commit sidebar & PyCharm Git Log panel
    var git: GitState
    var git_sel: Int
    var git_diff_text: String
    var git_msg_text: String
    var git_msg_focus: Bool
    var git_scroll: Int
    var git_diff_scroll: Int
    var git_amend: Bool
    var git_log_sel: Int
    var git_log_scroll: Int
    var git_log_filter: String
    var git_log_filter_focus: Bool
    var git_branch_filter: String
    var git_local_open: Bool
    var git_remote_open: Bool
    var git_commit_changed: List[GitFile]
    var git_commit_files_scroll: Int
    var git_popup_query: String
    var git_popup_mode: Int       # 0 = list/search, 1 = new branch, 2 = checkout tag/rev
    var git_popup_input: String
    var git_popup_msg: String
    var git_popup_scroll: Int
    var git_popup_local_open: Bool
    var git_popup_remote_open: Bool
    # LLVM IR / ASM viewer
    var emit_is_asm: Bool
    var emit_text: String
    var emit_path: String
    var emit_status: String
    var emit_scroll: Int
    # Plugin system & PyCharm Settings search
    var plugins: List[PluginInfo]
    var plugin_tab: Int     # 0 = Marketplace, 1 = Installed
    var plugin_sel: Int
    var plugin_scroll: Int
    var keymap: Keymap
    var key_draft: Keymap
    var key_filter: String
    var key_exact: Int
    var key_rows: List[Int]
    var key_row: Int
    var key_capture: Bool
    var key_pending: Int
    var key_error: String
    var keymap_scroll: Int
    var settings_groups_mask: Int
    var project_root_open: Bool
    var git_changes_open: Bool
    var settings_search: String
    var palette_scroll: Int
    var struct_popup_scroll: Int
    var complete_scroll: Int
    var bookmark_scroll: Int
    var welcome_scroll: Int
    var menu_switched_ms: Int
    # PyCharm v1.1 features: Nav history, Git gutter, Bookmarks, TODOs, Structure popup, Intentions, File ops, Diff
    var nav_back: List[NavSpot]
    var nav_fwd: List[NavSpot]
    var git_gutter: List[GutterMark]
    var bookmarks: List[Bookmark]
    var todos: List[TodoItem]
    var todo_scroll: Int
    var todo_filter: Int          # 0 = All, 1 = Current file, 2 = FIXME/BUG
    var palette_scope: Int
    var palette_scan: TextScan
    var palette_symbols: List[Symbol]
    var palette_select_all: Bool
    var struct_query: String
    var struct_filtered: List[Int]
    var intentions: List[Intention]
    var intentions_scroll: Int
    var intentions_diag_msg: String
    var intentions_diag_sev: Int
    var ctx_tree_idx: Int
    var ctx_tab_idx: Int
    var file_input_mode: Int      # 1 = New File, 2 = New Dir, 3 = Rename
    var file_input_base: String
    var file_input_text: String
    var file_input_msg: String
    var diff_title: String
    var diff_content: String
    var diff_scroll: Int
    # PyCharm 1-to-1 parity state
    var recent_files: List[String]
    var closed_tabs: List[String]
    var recent_query: String
    var recent_scroll: Int
    var gen_opts: List[GenerateOption]
    var sur_opts: List[SurroundOption]
    var ref_opts: List[RefactorOption]
    var extract_mode: Int          # 1 = var, 2 = comptime, 3 = func
    var extract_name: String
    var extract_sel_s: Int
    var extract_sel_e: Int
    var extract_msg: String
    var clip_history: List[String]
    var clip_last_seen: String
    var clip_poll_ms: Int
    var fif_query: String
    var fif_replace: String
    var fif_mask: String
    var fif_case: Bool
    var fif_whole: Bool
    var fif_replace_mode: Bool
    var fif_focus: Int             # 1 = query, 2 = replace, 3 = mask
    var fif_matches: List[Match]
    var fif_scroll: Int
    var fif_sel: Int
    var fif_msg: String
    var qdef_title: String
    var qdef_path: String
    var qdef_line: Int
    var qdef_lines: List[String]
    var hover_qf: Intention
    var hover_has_qf: Bool
    var hover_qf_line: Int
    var run_configs: List[RunConfig]
    var run_cfg_idx: Int
    var rc_edit_sel: Int
    var rc_edit_focus: Int         # 1 = name, 2 = script, 3 = args, 4 = workdir
    var bp_draft: List[debugger.Breakpoint]
    var bp_index: Int
    var bp_scroll: Int
    var bp_replace: Bool
    var bp_error: String
    var debug: debugger.Debugger
    var tests: TestBatch
    var test_history: List[HistoryEntry]
    var archive_path: String
    var parked_tests: List[TestBatch]
    var parked_job: Job
    var notifs: List[NotifItem]
    var notif_unread: Int
    var toast_title: String
    var toast_detail: String
    var toast_kind: Int
    var toast_until_ms: Int
    var toast_action: Int
    var toast_action_label: String
    var toast_sec_action: Int
    var toast_sec_label: String
    var updater: UpdateManager
    var update_notes_scroll: Int
    var update_boot_due_ms: Int
    var prob_scope: Int            # 0 = Current File, 1 = All Open / Project
    var prob_show_err: Bool
    var prob_show_warn: Bool
    var ext_libs_open: Bool
    var struct_alpha: Bool
    var live_tpl_sel: Int
    var term_sgr: String
    var term_tabs: List[String]
    var term_tab_idx: Int

    def __init__(out self, st: Settings, sdk: Sdk):
        var tkind = clamp_int(st.theme, 0, theme_count() - 1)
        self.settings = st.copy()
        self.translations = russian_catalog()
        self.settings.theme = tkind
        self.theme = make_theme(tkind)
        if st.accent.byte_length() > 0:
            self.theme = apply_accent(self.theme, st.accent)
        self.sdk = sdk.copy()
        self.project = Project("", List[String](), List[TreeRow]())
        self.tabs = List[Tab]()
        self.active = -1
        self.selection_history = SelectionHistory()
        self.live = LiveCheck()
        self.diags = List[Diag]()
        self.import_diags = List[Diag]()
        self.job = empty_job()
        self.last_exe = ""
        self.pending_exe = ""
        self.hits = List[Hit]()
        self.popup_hits = List[Hit]()
        self.hot = -1
        self.popup_hot = -1
        self.mx = -1
        self.my = -1
        self.popup_mx = -1
        self.popup_my = -1
        self.w = 1280
        self.h = 800
        self.dirty = True
        self.title = ""
        self.sidebar_open = st.sidebar_open
        self.tool_layout = ToolLayout(True, False, False)
        self.sidebar_w = 248
        self.left_tab = LEFT_PROJECT
        self.panel_open = st.panel_open
        self.panel_h = 244
        self.panel_h_cur = 0
        self.bottom_tab = clamp_int(st.bottom_tab, 0, BOT_DEBUG)
        self.menu_strip_open = st.menu_bar
        self.drag = 0
        self.drag_x = 0
        self.drag_y = 0
        self.drag_val = 0
        self.popup_kind = 0
        self.popup_x = 0
        self.popup_y = 0
        self.popup_w = 0
        self.popup_h = 0
        self.popup_items = List[PopupItem]()
        self.menu_which = -1
        self.settings_cat = 0
        self.field_focus = 0
        self.edit_sdk = ""
        self.edit_font = ""
        self.edit_raw_output = False
        self.edit_size = 13
        self.font_search = ""
        self.font_names = List[String]()
        self.font_matches = List[Int]()
        self.font_scroll = 0
        self.edit_accent = ""
        self.quit_requested = False
        self.frame_no = 0
        self.sci_x = -1
        self.sci_y = -1
        self.sci_w = -1
        self.sci_h = -1
        self.sci_visible = False
        self.want_sci_focus = False
        self.dump_path = host.getenv("MOJOJO_UI_DUMP")
        self.status_msg = ""
        self.dpi = 0
        self.animating = False
        self.tree_scroll = 0
        self.struct_scroll = 0
        self.diag_scroll = 0
        self.output_links = List[Diag]()
        self.output_scroll = 0
        self.output_stick = True
        self.tab_scroll = 0
        self.tab_scroll_ensure = True
        self.vscroll_first = 0
        self.vscroll_on_scr = 1
        self.vscroll_total = 1
        self.hscroll_xoff = 0
        self.hscroll_width = 1
        self.hscroll_vw = 1
        self.vthumb_y = 0
        self.vthumb_h = 20
        self.vtrack_y = 0
        self.vtrack_h = 100
        self.hthumb_x = 0
        self.hthumb_w = 20
        self.htrack_x = 0
        self.htrack_w = 100
        self.find_open = False
        self.find_replace = False
        self.find_text = ""
        self.repl_text = ""
        self.find_focus = 0
        self.find_case = False
        self.find_word = False
        self.find_highlight = False
        self.find_regex = False
        self.find_in_selection = False
        self.find_history = FindHistory()
        self.find_preview = ""
        self.find_preview_for = ""
        self.find_bad_group = 0
        self.repl_history = FindHistory()
        self.find_msg = ""
        self.find_match_idx = 0
        self.find_match_total = 0
        self.find_match_capped = False
        self.goto_text = ""
        self.goto_msg = ""
        self.clone_text = ""
        self.clone_msg = ""
        self.clone_busy = False
        self.clone_target = ""
        self.pending_open_project = ""
        self.tab_drag_idx = -1
        self.tab_drag_x = 0
        self.tab_drag_active = False
        self.tab_drag_tw = 160
        self.ext_check_ms = 0
        self.recovery_ms = 0
        self.git_check_ms = 0
        self.symbols = List[Symbol]()
        self.usage = UsageIndex()
        self.outline = List[Symbol]()
        self.project_files = List[String]()
        self.index_root = ""
        self.complete_items = List[Symbol]()
        self.complete_prefix = ""
        self.complete_start = 0
        self.complete_ctx = 0
        self.hover_sym = Symbol("", 0, "", 0, "", "", 0)
        self.hover_mod = ""
        self.hover_from_mouse = False
        self.hover_in_popup = False
        self.hover_hide_at_ms = 0
        self.hover_anchor_x = 0
        self.hover_anchor_y = 0
        self.last_hl_word = ""
        self.last_hl_binding = -1
        self.active_scopes = Scopes()
        self.sig_sym = Symbol("", 0, "", 0, "", "", 0)
        self.sig_arg = 0
        self.autoclose_busy = False
        self.need_relex = False
        self.style_version = 0
        self.split_id = 0
        self.split_second = False
        self.split_down = False
        self.split_ratio = 500
        self.split_extent = 1
        self.split_on = False
        self.split_x = -1
        self.split_y = -1
        self.split_w = -1
        self.split_h = -1
        self.split_visible = False
        self.minimap_on = st.minimap
        self.minimap_x = -1
        self.minimap_y = -1
        self.minimap_w = -1
        self.minimap_h = -1
        self.minimap_visible = False
        self.welcome_on = False
        self.welcome_w = 0
        self.welcome_h = 0
        self.welcome_hits = List[Hit]()
        self.welcome_hot = -1
        self.welcome_mx = -1
        self.welcome_my = -1
        self.welcome_drawing = False
        self.welcome_tab = 0
        self.welcome_filter = ""
        self.welcome_filter_focus = False
        self.search_text = ""
        self.search_case = False
        self.search_focus = False
        self.search_msg = ""
        self.search_matches = List[Match]()
        self.search_scroll = 0
        self.rename_text = ""
        self.rename_old = ""
        self.rename_local = -1
        self.rename_count = 0
        self.rename_kind = 0
        self.rename_target = ""
        self.rename_msg = ""
        self.term_on = False
        self.term_focus = False
        self.term_out = ""
        self.term_raw = ""
        self.term_input = ""
        self.term_scroll = 0
        self.term_stick = True
        self.term_history = List[String]()
        self.term_hist_idx = -1
        self.term_cols = 100
        self.term_rows = 24
        self.palette_query = ""
        self.palette_items = List[PaletteItem]()
        self.git = empty_git()
        self.git_sel = -1
        self.git_diff_text = ""
        self.git_msg_text = ""
        self.git_msg_focus = False
        self.git_scroll = 0
        self.git_diff_scroll = 0
        self.git_amend = False
        self.git_log_sel = -1
        self.git_log_scroll = 0
        self.git_log_filter = ""
        self.git_log_filter_focus = False
        self.git_branch_filter = ""
        self.git_local_open = True
        self.git_remote_open = True
        self.git_commit_changed = List[GitFile]()
        self.git_commit_files_scroll = 0
        self.git_popup_query = ""
        self.git_popup_mode = 0
        self.git_popup_input = ""
        self.git_popup_msg = ""
        self.git_popup_scroll = 0
        self.git_popup_local_open = True
        self.git_popup_remote_open = True
        self.emit_is_asm = False
        self.emit_text = ""
        self.emit_path = ""
        self.emit_status = ""
        self.emit_scroll = 0
        self.plugins = discover_plugins("")
        self.plugin_tab = 0
        self.plugin_sel = 0
        self.plugin_scroll = 0
        self.keymap = Keymap()
        _ = self.keymap.restore(host.fs_read(join(host.fs_config_dir(), "keymap.cfg")))
        self.keymap.install()
        self.key_draft = self.keymap.copy()
        self.key_filter = ""
        self.key_exact = 0
        self.key_rows = List[Int]()
        self.key_row = 0
        self.key_capture = False
        self.key_pending = 0
        self.key_error = ""
        self.keymap_scroll = 0
        self.settings_groups_mask = 31
        self.project_root_open = True
        self.git_changes_open = True
        self.settings_search = ""
        self.palette_scroll = 0
        self.struct_popup_scroll = 0
        self.complete_scroll = 0
        self.bookmark_scroll = 0
        self.welcome_scroll = 0
        self.menu_switched_ms = 0
        self.nav_back = List[NavSpot]()
        self.nav_fwd = List[NavSpot]()
        self.git_gutter = List[GutterMark]()
        self.bookmarks = List[Bookmark]()
        self.todos = List[TodoItem]()
        self.todo_scroll = 0
        self.todo_filter = 0
        self.palette_scope = SEARCH_ALL
        self.palette_scan = TextScan()
        self.palette_symbols = List[Symbol]()
        self.palette_select_all = False
        self.struct_query = ""
        self.struct_filtered = List[Int]()
        self.intentions = List[Intention]()
        self.intentions_scroll = 0
        self.intentions_diag_msg = ""
        self.intentions_diag_sev = -1
        self.ctx_tree_idx = -1
        self.ctx_tab_idx = -1
        self.file_input_mode = 0
        self.file_input_base = ""
        self.file_input_text = ""
        self.file_input_msg = ""
        self.diff_title = ""
        self.diff_content = ""
        self.diff_scroll = 0
        self.recent_files = List[String]()
        self.closed_tabs = List[String]()
        self.recent_query = ""
        self.recent_scroll = 0
        self.gen_opts = List[GenerateOption]()
        self.sur_opts = List[SurroundOption]()
        self.ref_opts = List[RefactorOption]()
        self.extract_mode = 0
        self.extract_name = ""
        self.extract_sel_s = 0
        self.extract_sel_e = 0
        self.extract_msg = ""
        self.clip_history = List[String]()
        self.clip_last_seen = ""
        self.clip_poll_ms = 0
        self.fif_query = ""
        self.fif_replace = ""
        self.fif_mask = ""
        self.fif_case = False
        self.fif_whole = False
        self.fif_replace_mode = False
        self.fif_focus = 1
        self.fif_matches = List[Match]()
        self.fif_scroll = 0
        self.fif_sel = 0
        self.fif_msg = ""
        self.qdef_title = ""
        self.qdef_path = ""
        self.qdef_line = 0
        self.qdef_lines = List[String]()
        self.hover_qf = Intention("", "", 0, "", -1)
        self.hover_has_qf = False
        self.hover_qf_line = 0
        self.run_configs = default_run_configs()
        self.run_cfg_idx = 0
        self.rc_edit_sel = 0
        self.rc_edit_focus = 0
        self.bp_draft = List[debugger.Breakpoint]()
        self.bp_index = -1
        self.bp_scroll = 0
        self.bp_replace = False
        self.bp_error = ""
        self.debug = debugger.Debugger()
        self.tests = TestBatch()
        self.test_history = List[HistoryEntry]()
        self.archive_path = ""
        self.parked_tests = List[TestBatch]()
        self.parked_job = empty_job()
        self.notifs = List[NotifItem]()
        self.notif_unread = 0
        self.toast_title = ""
        self.toast_detail = ""
        self.toast_kind = 0
        self.toast_until_ms = 0
        self.toast_action = 0
        self.toast_action_label = ""
        self.toast_sec_action = 0
        self.toast_sec_label = ""
        self.updater = UpdateManager()
        self.update_notes_scroll = 0
        self.update_boot_due_ms = 0
        self.prob_scope = 0
        self.prob_show_err = True
        self.prob_show_warn = True
        self.ext_libs_open = False
        self.struct_alpha = False
        self.live_tpl_sel = 0
        self.term_sgr = ""
        self.term_tabs = List[String]()
        self.term_tabs.append("Local")
        self.term_tab_idx = 0

    # ------------------------------------------------------------------ state

    def _tr(self, label: String) -> String:
        if self.settings.russian:
            return self.translations.get(label, label)
        return label

    def _set_ui_language(mut self, russian: Bool) -> None:
        if self.settings.russian == russian:
            return
        self.settings.russian = russian
        save_settings(self.settings)
        host.set_ui_language(russian, self._tr("Welcome to moJoJo"))
        self.status_msg = self._tr("UI language changed")
        self.find_msg = ""
        self.search_msg = ""
        if self.has_tab() and self.sci_visible:
            self._refresh_code_vision(scintilla.get_text())
        if self.welcome_on:
            self._draw_welcome()
        if self.popup_kind == POPUP_SETTINGS:
            self.draw_popup()
        self.dirty = True

    def has_tab(self) -> Bool:
        return self.active >= 0 and self.active < len(self.tabs)

    def job_active(self) -> Bool:
        return self.job.kind != JOB_NONE and not self.job.done

    def _sync_frame_colors(self) -> None:
        host.set_dark_title(self.theme.is_dark)
        host.set_frame_colors(self.theme.bg, self.theme.border, self.theme.text)

    def _update_title(mut self) -> None:
        var t = "moJoJo"
        if self.has_tab():
            var tag = self.tabs[self.active].name
            if self.tabs[self.active].dirty:
                tag += " *"
            if self.project.root.byte_length() > 0:
                t = tag + " - " + self.project.name() + " - moJoJo"
            else:
                t = tag + " - moJoJo"
        elif self.project.root.byte_length() > 0:
            t = self.project.name() + " - moJoJo"
        if t != self.title:
            self.title = t
            host.set_title(t)

    def _save_session_state(self) -> None:
        var paths = List[String]()
        var lines = List[Int]()
        var cols = List[Int]()
        var scrolls = List[Int]()
        var act = 0
        var live_ln = 1
        var live_cl = 1
        var live_sc = 0
        if self.has_tab() and self.sci_visible:
            var b = List[Int32](length=4, fill=0)
            host.sci_get_caret(b)
            live_ln = max(1, Int(b[0]))
            live_cl = max(1, Int(b[1]))
            live_sc = max(0, scintilla.get_top_line())
        for k in range(len(self.tabs)):
            if self.tabs[k].path.byte_length() > 0:
                if k == self.active:
                    act = len(paths)
                    lines.append(live_ln if self.sci_visible else max(1, self.tabs[k].line))
                    cols.append(live_cl if self.sci_visible else max(1, self.tabs[k].col))
                    scrolls.append(live_sc if self.sci_visible else max(0, self.tabs[k].top_line))
                else:
                    lines.append(max(1, self.tabs[k].line))
                    cols.append(max(1, self.tabs[k].col))
                    scrolls.append(max(0, self.tabs[k].top_line))
                paths.append(self.tabs[k].path)
        if len(paths) == 0:
            act = 0
        save_session(paths, act, self.project.root)
        if self.project.root.byte_length() > 0:
            var bms = List[String]()
            for k in range(len(self.bookmarks)):
                var bm = self.bookmarks[k].copy()
                if bm.path.byte_length() > 0:
                    bms.append(bm.path + "|" + String(bm.line) + "|" + bm.preview)
            var state = List[String]()
            var other = self._other_tab()
            for k in range(len(self.tabs)):
                if self.tabs[k].path.byte_length() == 0:
                    continue
                var encoded = self.tabs[k].saved_view
                if k == self.active:
                    encoded = capture_view(self.tabs[k].mtime)
                if self.tabs[k].dirty or encoded.byte_length() == 0:
                    encoded = "-"
                var kind = String("active|") if k == self.active else String("tab|")
                state.append(kind + self.tabs[k].path + ("|1" if self.tabs[k].pinned else "|0") + ("|1|" if self.tabs[k].second else "|0|") + encoded)
            if other >= 0 and self.has_tab() and self.tabs[other].path.byte_length() > 0 and self.tabs[self.active].path.byte_length() > 0:
                host.sci_target(1)
                var other_view = capture_view(self.tabs[other].mtime)
                host.sci_target(0)
                if other_view.byte_length() == 0:
                    other_view = "-"
                var flags = (1 if self.split_down else 0) + (2 if self.split_second else 0)
                state.append("pane|" + self.tabs[other].path + "|" + String(flags) + "|" + String(self.split_ratio) + "|" + other_view)
            var ws = ProjectWorkspace(
                self.project.root,
                paths^,
                lines^,
                cols^,
                scrolls^,
                act,
                self.project.expanded.copy(),
                bms^,
                state^,
            )
            save_project_workspace(ws)

    def _poll_caret(mut self) -> None:
        if not self.has_tab():
            return
        var b = List[Int32](length=4, fill=0)
        host.sci_get_caret(b)
        self.tabs[self.active].line = Int(b[0])
        self.tabs[self.active].col = Int(b[1])
        if self.tabs[self.active].pos != Int(b[2]):
            self.tabs[self.active].pos = Int(b[2])
            # Programmatic jumps also poll immediately, before the next tick.
            self._update_braces()
            self._update_word_highlights()

    def _poll_scroll(mut self) -> Bool:
        if not self.sci_visible:
            return False
        host.sci_target(0)
        var s = List[Int32](length=6, fill=0)
        host.sci_scroll_info(s)
        var changed = (
            Int(s[0]) != self.vscroll_first
            or Int(s[1]) != self.vscroll_on_scr
            or Int(s[2]) != self.vscroll_total
            or Int(s[3]) != self.hscroll_xoff
            or Int(s[4]) != self.hscroll_width
            or Int(s[5]) != self.hscroll_vw
        )
        self.vscroll_first = Int(s[0])
        self.vscroll_on_scr = max(1, Int(s[1]))
        self.vscroll_total = max(1, Int(s[2]))
        self.hscroll_xoff = max(0, Int(s[3]))
        self.hscroll_width = max(1, Int(s[4]))
        self.hscroll_vw = max(1, Int(s[5]))
        return changed

    def _has_language_tools(self) -> Bool:
        if not self.has_tab():
            return False
        var lang = language_name(self.tabs[self.active].path)
        return lang == "Mojo" or lang == "Python"

    def _refresh_outline(mut self) -> None:
        if not self._has_language_tools():
            self.outline = List[Symbol]()
            return
        var txt = scintilla.get_text()
        self.outline = index_text(txt, self.tabs[self.active].path)

    def refresh_lex(mut self) -> None:
        if not self.has_tab():
            return
        host.sci_target(0)
        # Undo, redo and direct commands can refresh before SCN_MODIFIED is drained.
        # Read moved handles before replacing the gutter marks.
        if len(self.debug.points) > 0:
            self._follow_breakpoints()
        var txt = scintilla.get_text()
        var path = self.tabs[self.active].path
        var indexed = ext_lower(path) == ".mojo"
        var lx = self.usage.update_scoped(path, txt, self.active_scopes) if indexed else lex_for_file(txt, path)
        if not indexed:
            self.active_scopes = analyze(txt, lx) if language_name(path) == "Mojo" and txt.byte_length() <= 2097152 else Scopes()
        scintilla.apply_lex(lx)
        # Invalidate the binding as well as its spelling on every reparse.
        if txt.byte_length() <= 80000:
            scintilla.clear_highlights(txt.byte_length())
            self.last_hl_word = ""
        self._update_word_highlights()
        var folds = compute_fold_levels(txt)
        scintilla.set_fold_levels(folds[0], folds[1], len(folds[0]))
        if self._has_language_tools():
            self.outline = index_text(txt, path)
        else:
            self.outline = List[Symbol]()
        self._refresh_code_vision(txt)
        self._update_braces()
        # Styles and fold levels belong to the document. Independent panes
        # have their own documents and shared views already see these changes.
        if self.live.path != path or self.live.text != txt:
            var mojo = language_name(path) == "Mojo"
            self.live.schedule(path, txt, mojo)
            var had_marks = len(self.diags) > 0 or len(self.import_diags) > 0
            self.diags = List[Diag]()
            self.import_diags = List[Diag]()
            if mojo:
                self.diags = scoped_errors(txt, path, lx, self.active_scopes)
            if had_marks or len(self.diags) > 0:
                self._apply_diag_marks(False)
        # Keep TODO tab & badge synchronized live with in-memory edits (including untitled tabs)
        var tkey = self._tab_todo_key(self.active)
        if tkey.byte_length() > 0:
            self._sync_tab_todos_in_memory(tkey, txt)
        if self.find_open and self.find_text.byte_length() > 0:
            self._find_refresh_counts(scintilla.get_sel_start(), scintilla.get_sel_end())

    def _push_nav(mut self) -> None:
        if not self.has_tab():
            return
        var p = self.tabs[self.active].path
        if p.byte_length() == 0:
            return
        self._poll_caret()
        var ln = max(1, self.tabs[self.active].line)
        var cl = max(1, self.tabs[self.active].col)
        if len(self.nav_back) > 0:
            var top = self.nav_back[len(self.nav_back) - 1].copy()
            if path_eq(top.path, p) and abs(top.line - ln) <= 2:
                return
        self.nav_back.append(NavSpot(p, ln, cl))
        if len(self.nav_back) > 64:
            var keep = List[NavSpot]()
            for k in range(1, len(self.nav_back)):
                keep.append(self.nav_back[k].copy())
            self.nav_back = keep^
        self.nav_fwd = List[NavSpot]()

    def _nav_go_back(mut self) -> None:
        if len(self.nav_back) == 0:
            self.status_msg = self._tr("Navigation history empty")
            self.dirty = True
            return
        if self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
            self._poll_caret()
            self.nav_fwd.append(
                NavSpot(self.tabs[self.active].path, max(1, self.tabs[self.active].line), max(1, self.tabs[self.active].col))
            )
        var spot = self.nav_back.pop()
        if host.fs_exists(spot.path):
            self.open_path(spot.path)
            host.sci_goto(max(0, spot.line - 1), max(0, spot.col - 1))
            host.sci_focus()
            self.status_msg = self._tr("Back -> ") + file_name(spot.path) + ":" + String(spot.line)
            self.dirty = True

    def _nav_go_forward(mut self) -> None:
        if len(self.nav_fwd) == 0:
            self.status_msg = self._tr("No forward navigation target")
            self.dirty = True
            return
        if self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
            self._poll_caret()
            self.nav_back.append(
                NavSpot(self.tabs[self.active].path, max(1, self.tabs[self.active].line), max(1, self.tabs[self.active].col))
            )
        var spot = self.nav_fwd.pop()
        if host.fs_exists(spot.path):
            self.open_path(spot.path)
            host.sci_goto(max(0, spot.line - 1), max(0, spot.col - 1))
            host.sci_focus()
            self.status_msg = self._tr("Forward -> ") + file_name(spot.path) + ":" + String(spot.line)
            self.dirty = True

    def _refresh_git_gutter(mut self) -> None:
        self.git_gutter = List[GutterMark]()
        if not self.has_tab():
            return
        host.sci_target(0)
        scintilla.clear_git_markers()
        if not self.git.is_repo or self.git.repo_root.byte_length() == 0:
            return
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            return
        self.git_gutter = compute_git_gutter(self.git.repo_root, path)
        for i in range(len(self.git_gutter)):
            scintilla.add_git_marker(self.git_gutter[i].line0, self.git_gutter[i].kind)

    def _apply_bookmark_markers(self) -> None:
        if not self.has_tab():
            return
        host.sci_target(0)
        scintilla.clear_bookmark_markers()
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            return
        for i in range(len(self.bookmarks)):
            if path_eq(self.bookmarks[i].path, path):
                scintilla.add_bookmark_marker(max(0, self.bookmarks[i].line - 1))

    def _toggle_bookmark_at(mut self, line1: Int) -> None:
        if not self.has_tab():
            return
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            self.status_msg = self._tr("Save file before adding bookmarks")
            self.dirty = True
            return
        var found = -1
        for i in range(len(self.bookmarks)):
            if path_eq(self.bookmarks[i].path, path) and self.bookmarks[i].line == line1:
                found = i
                break
        if found >= 0:
            var rest = List[Bookmark]()
            for i in range(len(self.bookmarks)):
                if i != found:
                    rest.append(self.bookmarks[i].copy())
            self.bookmarks = rest^
            self.status_msg = self._tr("Removed bookmark at line ") + String(line1)
        else:
            var prev = str_strip(trim_cr(scintilla.get_line(max(0, line1 - 1))))
            if prev.byte_length() > 80:
                prev = substr(prev, 0, 77) + "..."
            self.bookmarks.append(Bookmark(path, line1, prev))
            self.status_msg = self._tr("Added bookmark at ") + file_name(path) + ":" + String(line1)
        self._apply_bookmark_markers()
        self.dirty = True

    def _open_bookmarks_popup(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_kind = POPUP_BOOKMARKS
        self.popup_hot = 0 if len(self.bookmarks) > 0 else -1
        self.bookmark_scroll = 0
        self.popup_w = min(520, max(360, self.w - 80))
        self.popup_h = clamp_int(56 + max(1, min(len(self.bookmarks), 10)) * 32, 128, 396)
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 14, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _tab_todo_key(self, idx: Int) -> String:
        if idx < 0 or idx >= len(self.tabs):
            return ""
        if self.tabs[idx].path.byte_length() > 0:
            return self.tabs[idx].path
        return "untitled:" + self.tabs[idx].name

    def _sync_tab_todos_in_memory(mut self, key: String, text: String) -> None:
        if key.byte_length() == 0:
            return
        var items = List[TodoItem]()
        for item in self.todos:
            if not path_eq(item.path, key):
                items.append(item.copy())
        var found = scan_todos_in_text(key, text)
        for item in found:
            if len(items) >= 300:
                break
            items.append(item.copy())
        self.todos = items^

    def _refresh_todos(mut self) -> None:
        var root = self._project_root()
        var items = scan_project_todos(root, 300) if root.byte_length() > 0 else List[TodoItem]()
        # Overlay live in-memory buffers (unsaved edits, untitled tabs, standalone files)
        for k in range(len(self.tabs)):
            var key = self._tab_todo_key(k)
            if key.byte_length() == 0:
                continue
            var buf_txt = scintilla.get_text() if (k == self.active and self.sci_visible) else self.tabs[k].text
            var filtered = List[TodoItem]()
            for item in items:
                if not path_eq(item.path, key):
                    filtered.append(item.copy())
            var live_tds = scan_todos_in_text(key, buf_txt)
            for item in live_tds:
                if len(filtered) >= 300:
                    break
                filtered.append(item.copy())
            items = filtered^
        self.todos = items^
        self.todo_scroll = 0

    def _open_structure_popup(mut self) -> None:
        if not self.has_tab():
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self._refresh_outline()
        self.struct_query = ""
        self._structure_refilter()
        self.popup_kind = POPUP_STRUCTURE
        self.popup_hot = 0 if len(self.struct_filtered) > 0 else -1
        self.struct_popup_scroll = 0
        self.popup_w = min(480, max(340, self.w - 80))
        self.popup_h = clamp_int(94 + max(1, min(len(self.struct_filtered), 12)) * 26, 150, 412)
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 14, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _structure_refilter(mut self) -> None:
        var out = List[Int]()
        var ql = str_strip(self.struct_query).lower()
        for k in range(len(self.outline)):
            if ql.byte_length() == 0 or str_find(self.outline[k].name.lower(), ql) >= 0:
                out.append(k)
        self.struct_filtered = out^
        self.popup_hot = 0 if len(self.struct_filtered) > 0 else -1
        self.struct_popup_scroll = 0

    def _structure_pick(mut self, filt_idx: Int) -> None:
        if filt_idx < 0 or filt_idx >= len(self.struct_filtered):
            self.close_popup()
            return
        var oi = self.struct_filtered[filt_idx]
        if oi >= 0 and oi < len(self.outline):
            var sym = self.outline[oi].copy()
            self.close_popup()
            self._push_nav()
            host.sci_goto_line(sym.line)
            host.sci_focus()
            self._poll_caret()
            self.status_msg = self._tr("Structure -> ") + sym.name + self._tr(" (line ") + String(sym.line) + ")"
            self.dirty = True

    def _open_diff_viewer(mut self, title: String, content: String) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.diff_title = title
        self.diff_content = content if content.byte_length() > 0 else self._tr("[No diff changes to display]")
        self.diff_scroll = 0
        self.popup_kind = POPUP_DIFF
        self.popup_hot = -1
        self.popup_w = clamp_int(self.w - 96, 560, 960)
        self.popup_h = clamp_int(self.h - 110, 360, 660)
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 8, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _open_file_input(mut self, mode: Int, base_path: String, init_text: String = "") -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.file_input_mode = mode
        self.file_input_base = base_path
        self.file_input_text = init_text
        self.file_input_msg = ""
        self.popup_kind = POPUP_FILE_INPUT
        self.popup_hot = -1
        self.popup_w = 400
        self.popup_h = 166
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 20, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_file_input(mut self) -> None:
        var name = str_strip(self.file_input_text)
        if name.byte_length() == 0:
            self.file_input_msg = self._tr("Enter a name")
            self.draw_popup()
            return
        if str_find(name, "\\") >= 0 or str_find(name, "/") >= 0 or str_find(name, ":") >= 0:
            self.file_input_msg = self._tr("Name must not contain path separators")
            self.draw_popup()
            return
        if self.file_input_mode == 1:  # New File
            var dst = join(self.file_input_base, name)
            if host.fs_exists(dst):
                self.file_input_msg = self._tr("Already exists: ") + name
                self.draw_popup()
                return
            var init_src = ""
            if ext_lower(name) == ".mojo":
                init_src = "\"\"\"" + stem(name) + " module.\"\"\"\n\n"
            if not host.fs_write(dst, init_src):
                self.file_input_msg = self._tr("Could not create file")
                self.draw_popup()
                return
            self.close_popup()
            self.project.refresh()
            self._reindex()
            self._refresh_git_now()
            self.open_path(dst)
            self.status_msg = self._tr("Created ") + name
            self.dirty = True
        elif self.file_input_mode == 2:  # New Directory
            var dst = join(self.file_input_base, name)
            if host.fs_exists(dst):
                self.file_input_msg = self._tr("Directory already exists")
                self.draw_popup()
                return
            if not host.fs_mkdirs(dst):
                self.file_input_msg = self._tr("Could not create directory")
                self.draw_popup()
                return
            self.close_popup()
            self.project.refresh()
            self.status_msg = self._tr("Created directory ") + name
            self.dirty = True
        elif self.file_input_mode == 3:  # Rename File / Folder
            var old_p = self.file_input_base
            var parent = dir_name(old_p)
            var new_p = join(parent, name)
            if path_eq(old_p, new_p):
                self.close_popup()
                return
            if host.fs_exists(new_p):
                self.file_input_msg = self._tr("Target already exists: ") + name
                self.draw_popup()
                return
            if not host.fs_rename(old_p, new_p):
                self.file_input_msg = self._tr("Rename failed (file may be in use)")
                self.draw_popup()
                return
            for k in range(len(self.tabs)):
                if path_eq(self.tabs[k].path, old_p):
                    self.tabs[k].path = new_p
                    self.tabs[k].name = file_name(new_p)
            var moved = False
            for k in range(len(self.debug.points)):
                var bp_path = self.debug.points[k].path.copy()
                if path_eq(bp_path, old_p):
                    self.debug.points[k].path = new_p
                    moved = True
                elif bp_path.byte_length() > old_p.byte_length() and path_eq(substr(bp_path, 0, old_p.byte_length() + 1), old_p + "\\"):
                    self.debug.points[k].path = new_p + substr(bp_path, old_p.byte_length(), bp_path.byte_length())
                    moved = True
            if moved:
                self.debug.save()
            for k in range(len(self.bookmarks)):
                if path_eq(self.bookmarks[k].path, old_p):
                    self.bookmarks[k].path = new_p
            self.close_popup()
            self.project.refresh()
            self._reindex()
            if self.has_tab() and path_eq(self.tabs[self.active].path, new_p):
                self.refresh_lex()
                self._apply_diag_marks()
            self._refresh_git_now()
            self._update_title()
            self._save_session_state()
            self.status_msg = self._tr("Renamed to ") + name
            self.dirty = True

    def _delete_tree_target(mut self, target_path: String, is_dir: Bool) -> None:
        if target_path.byte_length() == 0:
            return
        var kind_lbl = self._tr("folder and ALL its contents") if is_dir else self._tr("file")
        var ok = host.confirm(
            self._tr("Delete ") + (self._tr("Directory") if is_dir else self._tr("File")),
            self._tr("Permanently delete ") + kind_lbl + "?\n\n" + target_path,
        )
        if ok != 1:
            return
        # Close any open tab pointing at this file
        for k in range(len(self.tabs) - 1, -1, -1):
            if path_eq(self.tabs[k].path, target_path):
                self.tabs[k].dirty = False
                self.close_tab(k)
        var removed = host.fs_remove_dir(target_path) if is_dir else host.fs_remove(target_path)
        if removed:
            self.project.refresh()
            self._reindex()
            self._refresh_git_now()
            self.status_msg = self._tr("Deleted ") + file_name(target_path)
        else:
            self.status_msg = self._tr("Could not delete ") + file_name(target_path)
        self.dirty = True

    def _refresh_code_vision(mut self, txt: String) -> None:
        host.sci_target(0)
        if not self.has_tab():
            return
        self._redraw_debug_marks()
        self._annotate_references(self.tabs[self.active].path, txt, self.outline)
        var other = self._other_tab()
        if other >= 0 and other != self.active and ext_lower(self.tabs[other].path) == ".mojo":
            var outline = index_text(self.tabs[other].text, self.tabs[other].path)
            host.sci_target(1)
            self._annotate_references(self.tabs[other].path, self.tabs[other].text, outline)
            host.sci_target(0)

    def _annotate_references(self, path: String, txt: String, outline: List[Symbol]):
        scintilla.clear_run_markers()
        scintilla.clear_eol_annots()
        if ext_lower(path) != ".mojo":
            return
        var suite = self.tests.group_for(path, txt)
        var do_cv = self.settings.code_vision and len(outline) <= 100 and txt.byte_length() <= 60000
        for i in range(len(outline)):
            var sym = outline[i].copy()
            if sym.kind == SYM_FUNC and sym.depth == 0 and (sym.name == "main" or is_test_function(sym)):
                var marker = scintilla.MARK_RUN
                if suite >= 0 and sym.name != "main":
                    for j in range(self.tests.groups[suite].first, self.tests.groups[suite].end):
                        ref item = self.tests.summary.cases[j]
                        if item.name == sym.name:
                            if item.skipped:
                                marker = scintilla.MARK_TEST_SKIP
                            elif not item.passed:
                                marker = scintilla.MARK_TEST_FAIL
                            break
                scintilla.add_run_marker(sym.line - 1, marker)
            if do_cv and sym.depth == 0 and (sym.kind == SYM_FUNC or sym.kind == SYM_STRUCT):
                if sym.kind == SYM_FUNC and (sym.name == "main" or starts_with(sym.name, "test_")):
                    continue
                var occ = self.usage.count(sym.name, sym.path)
                if self.usage.partial and occ == 0:
                    continue
                if occ == 0:
                    scintilla.set_eol_annot(sym.line - 1, self._tr("  no usages"))
                else:
                    scintilla.set_eol_annot(sym.line - 1, "  " + usage_count(occ, self.settings.russian))

    def _jump_diag(mut self, delta: Int) -> None:
        var all_d = self._all_diags()
        if len(all_d) == 0:
            self.status_msg = self._tr("No problems")
            self.dirty = True
            return
        var cur_path = self.tabs[self.active].path if self.has_tab() else ""
        var cur_line = self.tabs[self.active].line if self.has_tab() else 0
        var chosen = -1
        if delta >= 0:
            for i in range(len(all_d)):
                var d = all_d[i].copy()
                if cur_path.byte_length() > 0 and path_eq(d.path, cur_path) and d.line > cur_line:
                    chosen = i
                    break
            if chosen < 0:
                for i in range(len(all_d)):
                    var d = all_d[i].copy()
                    if cur_path.byte_length() > 0 and path_eq(d.path, cur_path):
                        chosen = i
                        break
            if chosen < 0:
                chosen = 0
        else:
            for i in range(len(all_d) - 1, -1, -1):
                var d = all_d[i].copy()
                if cur_path.byte_length() > 0 and path_eq(d.path, cur_path) and d.line < cur_line:
                    chosen = i
                    break
            if chosen < 0:
                for i in range(len(all_d) - 1, -1, -1):
                    var d = all_d[i].copy()
                    if cur_path.byte_length() > 0 and path_eq(d.path, cur_path):
                        chosen = i
                        break
            if chosen < 0:
                chosen = len(all_d) - 1
        self._dispatch(A_DIAG, chosen)

    def _all_diags(self) -> List[Diag]:
        var out = List[Diag]()
        for i in range(len(self.diags)):
            # A declaration note is context for an error, not another problem.
            if self.diags[i].severity < 2:
                out.append(self.diags[i].copy())
        for i in range(len(self.import_diags)):
            out.append(self.import_diags[i].copy())
        return out^

    def _refresh_import_diags(mut self) -> None:
        if not self._has_language_tools():
            self.import_diags = List[Diag]()
            return
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            self.import_diags = List[Diag]()
            return
        var root = self.project.root
        if root.byte_length() == 0:
            root = dir_name(path)
        self.import_diags = import_diagnostics(root, path, scintilla.get_text())

    def _apply_diag_marks(mut self, imports: Bool = True) -> None:
        if not self.has_tab():
            return
        host.sci_target(0)
        if imports:
            self._refresh_import_diags()
        var total = scintilla.text_length()
        scintilla.clear_diagnostics(total)
        var path = self.tabs[self.active].path
        var lines = scintilla.get_line_count()
        var all = self._all_diags()
        var buffer = scintilla.get_text() if len(all) > 0 else ""
        for i in range(len(all)):
            var d = all[i].copy()
            if not path_eq(d.path, path) or d.line < 1 or d.line > lines:
                continue
            var start = scintilla.position_from_line(d.line - 1)
            var end = scintilla.line_end_position(d.line - 1)
            var s = start + max(0, d.col - 1)
            if s >= end:
                s = max(start, end - 1)
            var length = min(end - s, 1)
            if length > 0:
                var word = word_at(buffer, s)
                length = min(end - s, max(1, word.byte_length()))
            if length > 0:
                scintilla.mark_diagnostic(s, length, d.severity)

    def _configure_view(self):
        scintilla.configure(self.theme, self.settings.editor_font, Float32(self.settings.font_size), host.get_dpi_scale())
        scintilla.configure_diagnostics(self.theme)
        scintilla.set_soft_wrap(self.settings.soft_wrap)
        scintilla.set_view_whitespace(self.settings.show_whitespaces, self.theme.text_dim)
        scintilla.set_indent_guides(self.settings.show_indent_guides)
        scintilla.set_tab_width(self.settings.tab_width)

    def reconfigure_editor(mut self) -> None:
        self.style_version += 1
        host.sci_target(0)
        self._configure_view()
        if self.has_tab():
            self.tabs[self.active].style_version = self.style_version
        if host.sci_split_exists():
            host.sci_target(1)
            self._configure_view()
            var other = self._other_tab()
            if other >= 0:
                self.tabs[other].style_version = self.style_version
        if host.sci_minimap_exists():
            host.sci_target(2)
            scintilla.configure_minimap(self.theme, self.settings.editor_font)
        host.sci_target(0)
        if self.has_tab():
            scintilla.set_read_only(self.tabs[self.active].read_only)
            self.refresh_lex()
            self._apply_diag_marks()
        self.dirty = True

    def _apply_theme(mut self) -> None:
        self.settings.theme = clamp_int(self.settings.theme, 0, theme_count() - 1)
        self.theme = make_theme(self.settings.theme)
        if self.settings.accent.byte_length() > 0:
            self.theme = apply_accent(self.theme, self.settings.accent)
        self._sync_frame_colors()
        self.reconfigure_editor()
        if self.welcome_on:
            self._draw_welcome()

    def _change_font(mut self, delta: Int) -> None:
        var fs = clamp_int(self.settings.font_size + delta, 9, 28)
        if fs != self.settings.font_size:
            self.settings.font_size = fs
            self.edit_size = fs
            self.reconfigure_editor()
            save_settings(self.settings)
            self.status_msg = self._tr("Font size: ") + String(fs) + " px"
            self.dirty = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            if self.welcome_on:
                self._draw_welcome()

    # ------------------------------------------------- editor intelligence

    def _strip_line_comment(self, line: String) -> String:
        var n = line.byte_length()
        var in_q = 0
        var esc = False
        for i in range(n):
            var c = Int(line.unsafe_ptr()[i])
            if in_q != 0:
                if esc:
                    esc = False
                elif c == 92:
                    esc = True
                elif c == in_q:
                    in_q = 0
            else:
                if c == 34 or c == 39:
                    in_q = c
                elif c == 35:  # '#'
                    return str_strip(substr(line, 0, i))
        return str_strip(line)

    def _autoclose_after_char(mut self, pos: Int, typed_ch: Int) -> None:
        if not self.has_tab():
            return
        if typed_ch == 13:
            return
        var ch = typed_ch if typed_ch > 0 else scintilla.char_at(pos)
        var nxt = scintilla.char_at(pos + 1)
        var prev_ch = scintilla.char_at(pos - 1) if pos > 0 else 0

        # 1) PyCharm Smart Overtype: typing closing bracket/quote when already right before it
        if (ch == 41 or ch == 93 or ch == 125 or ch == 34 or ch == 39) and nxt == ch:
            if not ((ch == 34 or ch == 39) and prev_ch == ch):
                self.autoclose_busy = True
                scintilla.delete_range(pos + 1, 1)
                scintilla.set_sel(pos + 1, pos + 1)
                self.autoclose_busy = False
                return

        # 2) Auto-close brackets & quotes
        var close = ""
        if ch == 40:
            close = ")"
        elif ch == 91:
            close = "]"
        elif ch == 123:
            close = "}"
        elif ch == 34 or ch == 39:
            var prev_ok = not _is_id_char(prev_ch) and prev_ch != ch
            var nxt_ok = nxt == 0 or nxt == 10 or nxt == 13 or nxt == 32 or nxt == 9 or nxt == 41 or nxt == 93 or nxt == 125 or nxt == 44 or nxt == 58
            if prev_ok and nxt_ok:
                close = "\"" if ch == 34 else "'"
        if close.byte_length() > 0:
            self.autoclose_busy = True
            scintilla.set_sel(pos + 1, pos + 1)
            scintilla.insert_at_caret(close)
            scintilla.set_sel(pos + 1, pos + 1)
            self.autoclose_busy = False
            return

        # 3) PyCharm Smart Auto-Dedent when finishing `else:`, `elif ...:`, `except:`, `finally:`, `case ...:`
        if ch == 58 and self._has_language_tools():
            var cur_ln = scintilla.line_from_position(pos)
            var cur_ind = scintilla.line_indent(cur_ln)
            if cur_ind >= 4:
                var cur_code = self._strip_line_comment(trim_cr(scintilla.get_line(cur_ln)))
                var is_dedent_kw = (
                    cur_code == "else:"
                    or cur_code == "except:"
                    or cur_code == "finally:"
                    or starts_with(cur_code, "elif ")
                    or starts_with(cur_code, "except ")
                    or starts_with(cur_code, "case ")
                )
                if is_dedent_kw:
                    var pl = cur_ln - 1
                    while pl >= 0 and str_strip(trim_cr(scintilla.get_line(pl))).byte_length() == 0:
                        pl -= 1
                    if pl >= 0 and scintilla.line_indent(pl) >= cur_ind:
                        var lstart = scintilla.position_from_line(cur_ln)
                        self.autoclose_busy = True
                        scintilla.delete_range(lstart, 4)
                        self.autoclose_busy = False
            return

        # 4) PyCharm Smart Auto-Indent on Enter (handles `def foo():` -> +4, normal -> keep, `return` -> -4, `()` split)
        if ch == 10:
            var after = scintilla.get_pos()
            var new_line = scintilla.line_from_position(after)
            var prev_line = new_line - 1
            if prev_line < 0:
                return
            var prev_raw = trim_cr(scintilla.get_line(prev_line))
            # Strip trailing LF if present
            if prev_raw.byte_length() > 0 and Int(prev_raw.unsafe_ptr()[prev_raw.byte_length() - 1]) == 10:
                prev_raw = substr(prev_raw, 0, prev_raw.byte_length() - 1)
            var ind = scintilla.line_indent(prev_line)
            var after_ch = scintilla.char_at(after)
            if after_ch == 41 or after_ch == 93 or after_ch == 125:
                var eol = "\r\n" if scintilla.get_eol_mode() == 0 else "\n"
                var outer = spaces(ind)
                var inner = spaces(ind + 4)
                self.autoclose_busy = True
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(eol + outer)
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(inner)
                self.autoclose_busy = False
                return
            var code_part = self._strip_line_comment(prev_raw) if self._has_language_tools() else str_strip(prev_raw)
            var target_ind = ind
            if code_part.byte_length() > 0:
                var last_c = Int(code_part.unsafe_ptr()[code_part.byte_length() - 1])
                if (last_c == 58 and self._has_language_tools()) or last_c == 40 or last_c == 91 or last_c == 123:
                    target_ind = ind + 4
                elif ind >= 4 and self._has_language_tools() and (
                    code_part == "return"
                    or starts_with(code_part, "return ")
                    or code_part == "break"
                    or code_part == "continue"
                    or code_part == "pass"
                    or code_part == "raise"
                    or starts_with(code_part, "raise ")
                ):
                    target_ind = ind - 4
            var cur_new_ind = scintilla.line_indent(new_line)
            if target_ind > cur_new_ind:
                self.autoclose_busy = True
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(spaces(target_ind - cur_new_ind))
                self.autoclose_busy = False

    def _update_braces(self) -> None:
        # FIXED: Scintilla SCI_BRACEHIGHLIGHT takes (pos1, pos2), and must be cleared off brackets!
        if not self.has_tab():
            return
        var pos = scintilla.get_pos()
        var n = scintilla.text_length()
        if n <= 0:
            scintilla.brace_clear()
            return
        var ch = scintilla.char_at(pos)
        if ch == 40 or ch == 41 or ch == 91 or ch == 93 or ch == 123 or ch == 125:
            var m = scintilla.brace_match(pos)
            if m >= 0:
                scintilla.brace_highlight(pos, m)
            else:
                scintilla.brace_bad_light(pos)
            return
        if pos > 0:
            var prev = scintilla.char_at(pos - 1)
            if prev == 40 or prev == 41 or prev == 91 or prev == 93 or prev == 123 or prev == 125:
                var m2 = scintilla.brace_match(pos - 1)
                if m2 >= 0:
                    scintilla.brace_highlight(pos - 1, m2)
                else:
                    scintilla.brace_bad_light(pos - 1)
                return
        scintilla.brace_clear()

    def _update_word_highlights(mut self) -> None:
        """PyCharm-style soft highlight of all occurrences of the identifier under caret."""
        if not self.has_tab():
            return
        var n = scintilla.text_length()
        if self.find_open or n <= 0 or n > 80000:
            if self.last_hl_word.byte_length() > 0:
                scintilla.clear_highlights(n)
                self.last_hl_word = ""
            return
        var pos = scintilla.get_pos()
        if language_name(self.tabs[self.active].path) == "Mojo":
            var idx = self.active_scopes.at(pos)
            if idx < 0 or self.active_scopes.names[idx].binding == ARG_LABEL:
                if self.last_hl_word.byte_length() > 0:
                    scintilla.clear_highlights(n)
                    self.last_hl_word = ""
                return
            var current = self.active_scopes.names[idx].copy()
            if current.name == self.last_hl_word and self.last_hl_binding == current.binding:
                return
            self.last_hl_word = current.name
            self.last_hl_binding = current.binding
            scintilla.clear_highlights(n)
            var count = 0
            for hit in self.active_scopes.names:
                if hit.binding == current.binding and hit.name == current.name:
                    scintilla.mark_highlight(hit.start, current.name.byte_length())
                    count += 1
                    if count == 200:
                        break
            return
        var text = scintilla.get_text()
        var word = word_at(text, pos)
        if word.byte_length() < 2:
            if self.last_hl_word.byte_length() > 0:
                scintilla.clear_highlights(n)
                self.last_hl_word = ""
            return
        if word == self.last_hl_word:
            return
        self.last_hl_word = word
        scintilla.clear_highlights(n)
        var wn = word.byte_length()
        var tn = text.byte_length()
        var p = text.unsafe_ptr()
        var w = word.unsafe_ptr()
        var first = w[0]
        var i = 0
        var lim = tn - wn
        var hits = 0
        while i <= lim and hits < 200:
            if p[i] == first:
                var ok = True
                for j in range(1, wn):
                    if p[i + j] != w[j]:
                        ok = False
                        break
                if ok:
                    var lb = i == 0 or not _is_id_char(Int(p[i - 1]))
                    var rb = (i + wn == tn) or not _is_id_char(Int(p[i + wn]))
                    if lb and rb:
                        scintilla.mark_highlight(i, wn)
                        hits += 1
                        i += wn
                        continue
            i += 1

    def _toggle_line_comment(mut self) -> None:
        if not self.has_tab():
            return
        var marker = line_comment(self.tabs[self.active].path)
        if marker.byte_length() == 0:
            self.status_msg = self._tr("No line comments for this file type")
            self.dirty = True
            return
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        var l0 = scintilla.line_from_position(s)
        var l1 = scintilla.line_from_position(max(s, e - 1))
        var all_commented = True
        var nonempty = False
        for ln in range(l0, l1 + 1):
            var st = str_strip(scintilla.get_line(ln))
            if st.byte_length() > 0:
                nonempty = True
                if not starts_with(st, marker):
                    all_commented = False
                    break
        if not nonempty:
            return
        scintilla.begin_undo()
        for ln in range(l0, l1 + 1):
            var at = scintilla.line_indent_position(ln)
            if at >= scintilla.line_end_position(ln):
                continue
            if all_commented:
                var size = marker.byte_length()
                if scintilla.char_at(at + size) == 32:
                    size += 1
                scintilla.delete_range(at, size)
            else:
                scintilla.set_sel(at, at)
                scintilla.insert_at_caret(marker + " ")
        if l1 > l0:
            scintilla.set_sel(scintilla.position_from_line(l0), scintilla.line_end_position(l1))
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _change_selection(mut self, shrink: Bool):
        if not self.has_tab() or host.sci_send(scintilla.SCI_SELECTIONISRECTANGLE, 0, 0) != 0:
            return
        var ranges = List[SelectionRange]()
        for i in range(scintilla.get_selections()):
            var anchor = Int(host.sci_send(scintilla.SCI_GETSELECTIONNANCHOR, i, 0))
            var caret = Int(host.sci_send(scintilla.SCI_GETSELECTIONNCARET, i, 0))
            ranges.append(SelectionRange(anchor, caret))
        var frame = SelectionFrame(ranges^, scintilla.get_main_selection())
        if not self.selection_history.current.matches(frame):
            if shrink:
                self.selection_history = SelectionHistory()
                for k in range(len(frame.ranges)):
                    frame.ranges[k].anchor = frame.ranges[k].caret
                self._apply_selection(frame)
                return
            self.selection_history.begin(scintilla.get_text(), self.tabs[self.active].path, frame)
        self.selection_history.move(shrink)
        self._apply_selection(self.selection_history.current.copy())

    def _apply_selection(mut self, frame: SelectionFrame):
        if len(frame.ranges) == 0:
            return
        scintilla.set_sel(frame.ranges[0].anchor, frame.ranges[0].caret)
        for i in range(1, len(frame.ranges)):
            scintilla.add_selection(frame.ranges[i].caret, frame.ranges[i].anchor)
        _ = host.sci_send(scintilla.SCI_SETMAINSELECTION, frame.primary, 0)
        self._poll_caret()
        self.dirty = True

    def _duplicate_line(mut self) -> None:
        if not self.has_tab():
            return
        var ln = scintilla.line_from_position(scintilla.get_pos())
        var txt = scintilla.get_line(ln)
        var clean = trim_cr(txt)
        while clean.byte_length() > 0 and Int(clean.unsafe_ptr()[clean.byte_length() - 1]) == 10:
            clean = substr(clean, 0, clean.byte_length() - 1)
        clean = trim_cr(clean)
        var eol = "\r\n" if scintilla.get_eol_mode() == 0 else "\n"
        var endp = scintilla.line_end_position(ln)
        scintilla.begin_undo()
        scintilla.set_sel(endp, endp)
        scintilla.replace_sel(eol + clean)
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _delete_line(mut self) -> None:
        if not self.has_tab():
            return
        var ln = scintilla.line_from_position(scintilla.get_pos())
        var start = scintilla.position_from_line(ln)
        var total = scintilla.get_line_count()
        var end = scintilla.position_from_line(ln + 1) if ln + 1 < total else scintilla.line_end_position(ln)
        if ln == total - 1 and ln > 0:
            start = scintilla.line_end_position(ln - 1)
        scintilla.begin_undo()
        scintilla.delete_range(start, end - start)
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _move_line(mut self, delta: Int) -> None:
        if not self.has_tab():
            return
        var ln = scintilla.line_from_position(scintilla.get_pos())
        var total = scintilla.get_line_count()
        var target = ln + delta
        if target < 0 or target >= total:
            return
        var a = min(ln, target)
        var b = max(ln, target)
        var la = trim_cr(scintilla.get_line(a))
        if la.byte_length() > 0 and Int(la.unsafe_ptr()[la.byte_length() - 1]) == 10:
            la = substr(la, 0, la.byte_length() - 1)
        var lb = trim_cr(scintilla.get_line(b))
        if lb.byte_length() > 0 and Int(lb.unsafe_ptr()[lb.byte_length() - 1]) == 10:
            lb = substr(lb, 0, lb.byte_length() - 1)
        var eol = "\r\n" if scintilla.get_eol_mode() == 0 else "\n"
        var sa = scintilla.position_from_line(a)
        var eb = scintilla.line_end_position(b)
        scintilla.begin_undo()
        scintilla.set_sel(sa, eb)
        scintilla.replace_sel(lb + eol + la)
        scintilla.end_undo()
        var new_start = scintilla.position_from_line(target)
        scintilla.goto_pos(new_start)
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _caret_popup_pos(self, pw: Int, ph: Int) -> Tuple[Int, Int]:
        var xy = List[Int32](length=2, fill=0)
        host.sci_target(0)
        host.sci_caret_xy(xy)
        var px = self.sci_x + Int(xy[0])
        var py = self.sci_y + Int(xy[1]) + max(18, self.settings.font_size + 7)
        if px + pw > self.w - 12:
            px = self.w - pw - 12
        if py + ph > self.h - SB_H - 8:
            py = self.sci_y + Int(xy[1]) - ph - 4
        if px < 8:
            px = 8
        if py < HEADER_H + 4:
            py = HEADER_H + 4
        return (px, py)

    # ------------------------------------------------------------ find/replace

    def _find_bounds(self) -> Tuple[Int, Int]:
        var size = scintilla.text_length()
        if self.find_in_selection:
            var span = host.sci_find_range()
            return (max(0, min(span[0], size)), max(0, min(span[1], size)))
        return (0, size)

    def _find_toggle_selection(mut self):
        if not self.has_tab():
            return
        if not self.find_in_selection and host.sci_find_range()[0] < 0:
            var a = scintilla.get_sel_start()
            var b = scintilla.get_sel_end()
            if a == b or scintilla.get_selections() != 1:
                self.find_msg = self._tr("Select text in the editor first")
                self.dirty = True
                return
            host.sci_set_find_range(a, b)
        self.find_in_selection = not self.find_in_selection
        self._find_incremental()

    def _find_flags(self) -> Int:
        # FIXED: SCFIND_MATCHCASE = 0x4 (ON means match case!), SCFIND_REGEXP = 0x200000.
        var f = 0
        if self.find_word:
            f |= 2
        if self.find_case:
            f |= 4
        if self.find_regex:
            f |= 0x600000  # SCFIND_REGEXP | SCFIND_POSIX for (group) syntax
        return f

    def _after_match(self, start: Int, end: Int) -> Int:
        if end > start:
            return end
        return max(end + 1, Int(host.sci_send(scintilla.SCI_POSITIONAFTER, end, 0)))

    def _find_select_all(mut self):
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        var bounds = self._find_bounds()
        var total = bounds[1]
        var pair = List[Int32](length=2, fill=0)
        var flags = self._find_flags()
        var scan = bounds[0]
        var count = 0
        while scan <= total and count < MAX_CARETS:
            if not host.sci_search(self.find_text, flags, scan, total, pair):
                break
            var a = Int(pair[0])
            var b = Int(pair[1])
            if count == 0:
                scintilla.set_sel(a, b)
            else:
                scintilla.add_selection(b, a)
            count += 1
            scan = self._after_match(a, b)
        if count > 0:
            var capped = count == MAX_CARETS and self.find_match_total > count
            self._find_close_bar()
            self.selection_history = SelectionHistory()
            self.status_msg = self._tr("Caret limit reached") if capped else selection_status_text(self._tr(" carets"), self._tr(" chars"))
            _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)
            self._poll_caret()
        else:
            self.find_msg = self._tr("No matches")
        self.dirty = True

    def _find_update_preview(mut self):
        self.find_preview_for = self.repl_text
        self.find_preview = ""
        self.find_bad_group = 0
        if not self.find_open or not self.find_replace or not self.find_regex:
            return
        self.find_bad_group = missing_group(self.find_text, self.repl_text)
        if self.find_bad_group > 0 or self.find_match_total <= 0 or self.repl_text.byte_length() == 0:
            return
        var span = self._find_bounds()
        var pos = scintilla.get_sel_start() if self.find_match_idx > 0 else span[0]
        var pair = List[Int32](length=2, fill=0)
        if host.sci_search(self.find_text, self._find_flags(), pos, span[1], pair):
            self.find_preview = host.sci_preview(self.repl_text)

    def _find_refresh_counts(mut self, sel_start: Int, sel_end: Int) -> None:
        self.find_preview = ""
        self.find_bad_group = 0
        if self.has_tab() and self.find_open:
            scintilla.clear_find_marks()
            if self.find_in_selection:
                var span = self._find_bounds()
                scintilla.mark_find_scope(span[0], span[1])
        self.find_match_idx = 0
        self.find_match_total = 0
        self.find_match_capped = False
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        host.sci_target(0)
        var bounds = self._find_bounds()
        var total = bounds[1]
        if total <= bounds[0]:
            return
        var flags = self._find_flags()
        var needle = self.find_text.copy()
        var pair = List[Int32](length=2, fill=0)
        var scan = bounds[0]
        var count = 0
        var cur_idx = 0
        var max_scan = 5000
        while scan <= total:
            if not host.sci_search(needle, flags, scan, total, pair):
                break
            var ms = Int(pair[0])
            var me = Int(pair[1])
            count += 1
            if self.find_open:
                scintilla.mark_find(ms, me)
            if ms == sel_start and me == sel_end:
                cur_idx = count
            elif cur_idx == 0 and ms == sel_start:
                cur_idx = count
            if count >= max_scan:
                self.find_match_capped = True
                break
            scan = self._after_match(ms, me)
        self.find_match_total = count
        self.find_match_idx = cur_idx
        self._find_update_preview()

    def _find_open_bar(mut self, replace: Bool) -> None:
        if not self.has_tab():
            self.status_msg = self._tr("Open a file first")
            self.dirty = True
            return
        var a = scintilla.get_sel_start()
        var b = scintilla.get_sel_end()
        if not self.find_open:
            self.find_in_selection = False
            host.sci_set_find_range(-1, -1)
            if a < b and scintilla.get_selections() == 1:
                host.sci_set_find_range(a, b)
                self.find_in_selection = scintilla.line_from_position(a) != scintilla.line_from_position(b)
        if not self.find_open and a < b and b - a <= 4096 and scintilla.get_selections() == 1:
            var selected = substr(scintilla.get_text(), a, b)
            if str_find(selected, "\n") < 0 and str_find(selected, "\r") < 0:
                self.find_text = selected
        elif not self.find_open and a == b:
            var word = word_at(scintilla.get_text(), a)
            if word.byte_length() > 0:
                self.find_text = word
        self.find_highlight = self.find_text.byte_length() > 0
        self.find_open = True
        self._update_word_highlights()
        self.find_replace = replace
        self.find_focus = 1
        self.find_msg = ""
        self._find_refresh_counts(scintilla.get_sel_start(), scintilla.get_sel_end())
        host.focus_main()
        self.dirty = True

    def _find_close_bar(mut self) -> None:
        self.find_history.remember(self.find_text)
        self.find_in_selection = False
        host.sci_set_find_range(-1, -1)
        if self.has_tab():
            scintilla.clear_find_marks()
        self.find_open = False
        self.find_focus = 0
        self.find_msg = ""
        self.find_match_idx = 0
        self.find_match_total = 0
        self.find_match_capped = False
        self._update_word_highlights()
        if self.sci_visible:
            host.sci_focus()
        self.dirty = True

    def _find_next(mut self, forward: Bool) -> None:
        if not self.has_tab() or self.find_text.byte_length() == 0:
            if self.has_tab():
                scintilla.clear_find_marks()
            self.find_match_idx = 0
            self.find_match_total = 0
            self.find_match_capped = False
            return
        var bounds = self._find_bounds()
        var total = bounds[1]
        var caret = List[Int32](length=4, fill=0)
        host.sci_get_caret(caret)
        self.find_history.remember(self.find_text)
        var pos = Int(caret[2])
        var sel_s = scintilla.get_sel_start()
        var sel_e = scintilla.get_sel_end()
        var pair = List[Int32](length=2, fill=0)
        var flags = self._find_flags()
        var needle = self.find_text.copy()
        var found = False
        if forward:
            var start = max(bounds[0], max(pos, sel_e))
            if sel_s == sel_e and self.find_match_idx > 0:
                start = self._after_match(start, start)
            found = start <= total and host.sci_search(needle, flags, start, total, pair)
            if not found and start > bounds[0]:
                found = host.sci_search(needle, flags, bounds[0], total, pair)
        else:
            var lim = min(pos, sel_s)
            # Find the last earlier match, wrapping to the final one if needed.
            var scan = bounds[0]
            var last_s = -1
            var last_e = -1
            while scan <= total and host.sci_search(needle, flags, scan, total, pair):
                var a = Int(pair[0])
                var b = Int(pair[1])
                if a >= lim and last_s >= 0 and last_s < lim:
                    break
                last_s = a
                last_e = b
                scan = self._after_match(a, b)
            if last_s >= 0:
                pair[0] = Int32(last_s)
                pair[1] = Int32(last_e)
                found = True
        if found:
            var ms = Int(pair[0])
            var me = Int(pair[1])
            _ = host.sci_send(2234, scintilla.line_from_position(ms), 0)  # SCI_ENSUREVISIBLEENFORCEPOLICY
            _ = host.sci_send(2160, ms, me)
            _ = host.sci_send(2169, 0, 0)
            self.find_msg = ""
            self._find_refresh_counts(ms, me)
        else:
            self._find_refresh_counts(-1, -1)
            self.find_msg = self._tr("No matches")
        self.dirty = True

    def _find_incremental(mut self) -> None:
        if not self.has_tab():
            return
        if self.find_text.byte_length() == 0:
            self.find_msg = ""
            self._find_refresh_counts(-1, -1)
            self.dirty = True
            return
        var bounds = self._find_bounds()
        var total = bounds[1]
        var caret = List[Int32](length=4, fill=0)
        host.sci_get_caret(caret)
        var start = max(bounds[0], min(Int(caret[2]), scintilla.get_sel_start()))
        var pair = List[Int32](length=2, fill=0)
        var flags = self._find_flags()
        var needle = self.find_text.copy()
        var found = host.sci_search(needle, flags, start, total, pair)
        if not found and start > bounds[0]:
            found = host.sci_search(needle, flags, bounds[0], total, pair)
        if found:
            var ms = Int(pair[0])
            var me = Int(pair[1])
            _ = host.sci_send(2234, scintilla.line_from_position(ms), 0)
            _ = host.sci_send(2160, ms, me)
            _ = host.sci_send(2169, 0, 0)
            self.find_msg = ""
            self._find_refresh_counts(ms, me)
        else:
            self._find_refresh_counts(-1, -1)
            self.find_msg = self._tr("No matches")
        self.dirty = True

    def _can_replace(mut self) -> Bool:
        if not self.has_tab() or self.find_text.byte_length() == 0 or self.tabs[self.active].read_only:
            return False
        if self.find_preview_for != self.repl_text:
            self._find_update_preview()
        if self.find_bad_group > 0:
            return False
        var span = self._find_bounds()
        return not self.find_in_selection or span[0] < span[1]

    def _replace_one(mut self) -> None:
        if not self._can_replace():
            return
        self.find_history.remember(self.find_text)
        self.repl_history.remember(self.repl_text)
        var pair = List[Int32](length=3, fill=0)
        var bounds = self._find_bounds()
        var total = bounds[1]
        var pos = min(total, max(bounds[0], scintilla.get_sel_start()))
        var flags = self._find_flags()
        var hit = host.sci_replace_one(self.find_text, self.repl_text, flags, pos, total, pair)
        if not hit and pos > bounds[0]:
            hit = host.sci_replace_one(self.find_text, self.repl_text, flags, bounds[0], total, pair)
        if hit:
            var after_p = Int(pair[1])
            _ = host.sci_send(2160, after_p, after_p)
            self.find_msg = ""
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            self._update_title()
            # Advance to next remaining match so counter & selection stay live
            var np = List[Int32](length=2, fill=0)
            var ntotal = self._find_bounds()[1]
            if pair[0] == pair[2]:
                after_p = self._after_match(after_p, after_p)
            var nfound = host.sci_search(self.find_text, flags, after_p, ntotal, np)
            if not nfound and after_p > bounds[0]:
                nfound = host.sci_search(self.find_text, flags, bounds[0], ntotal, np)
            if nfound:
                _ = host.sci_send(2160, Int(np[0]), Int(np[1]))
                _ = host.sci_send(2169, 0, 0)
                self._find_refresh_counts(Int(np[0]), Int(np[1]))
            else:
                self._find_refresh_counts(after_p, after_p)
        else:
            self.find_match_idx = 0
            self.find_match_total = 0
            self.find_match_capped = False
            self.find_msg = self._tr("No matches")
        self.dirty = True

    def _replace_all(mut self) -> None:
        if not self._can_replace():
            return
        var cnt = List[Int32](length=1, fill=0)
        var bounds = self._find_bounds()
        self.find_history.remember(self.find_text)
        self.repl_history.remember(self.repl_text)
        _ = host.sci_replace_all(self.find_text, self.repl_text, self._find_flags(), bounds[0], bounds[1], cnt)
        var n = Int(cnt[0])
        self.find_msg = self._tr("Replaced ") + String(n)
        if n > 0:
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            self._update_title()
        self._find_refresh_counts(scintilla.get_sel_start(), scintilla.get_sel_end())
        self.dirty = True

    def _abs_path(self, path: String) -> String:
        var n = path.byte_length()
        if n == 0:
            return path
        if n >= 2 and Int(path.unsafe_ptr()[1]) == 58:
            return path
        if n >= 2 and Int(path.unsafe_ptr()[0]) == 92 and Int(path.unsafe_ptr()[1]) == 92:
            return path
        return join(host.get_cwd(), path)

    def _refresh_git_now(mut self) -> None:
        if self.project.root.byte_length() == 0:
            self.git = empty_git()
            self.git_commit_changed = List[GitFile]()
            return
        # Preserve user checkbox selections across refreshes.
        var fresh = refresh_git_preserving(self.project.root, self.git_branch_filter, self.git)
        self.git = fresh^
        self.git_check_ms = host.time_ms()
        if self.git_sel >= len(self.git.files):
            self.git_sel = len(self.git.files) - 1
        if self.git_sel >= 0:
            self.git_diff_text = git_diff(self.project.root, self.git.files[self.git_sel].path)
        else:
            self.git_diff_text = ""
        if self.git_log_sel < 0 and len(self.git.commits) > 0:
            self.git_log_sel = 0
        if self.git_log_sel >= len(self.git.commits):
            self.git_log_sel = len(self.git.commits) - 1
        if self.git_log_sel >= 0 and self.git_log_sel < len(self.git.commits):
            self.git_commit_changed = git_commit_files(self.project.root, self.git.commits[self.git_log_sel].hash)
        else:
            self.git_commit_changed = List[GitFile]()
        self._refresh_git_gutter()

    def _confirm_save_dirty_tabs(mut self, verb: String) -> Bool:
        if self.has_tab() and self.sci_visible:
            self.tabs[self.active].text = scintilla.get_text()
        for k in range(len(self.tabs)):
            if self.tabs[k].dirty:
                var r = host.confirm(
                    self._tr("Unsaved changes"),
                    self._tr("Save changes to \"") + self.tabs[k].name + self._tr("\" before ") + verb + "?",
                )
                if r < 0:
                    return False
                if r == 1:
                    if self.active != k:
                        self.activate(k)
                    if self.tabs[k].untitled or self.tabs[k].path.byte_length() == 0:
                        if not self.save_as_active():
                            return False
                    else:
                        if not self.save_active():
                            return False
        return True

    def _restore_project_workspace(mut self, root: String, open_main_if_empty: Bool = False) -> None:
        var has_saved_ws = host.fs_exists(workspace_file(root))
        var ws = load_project_workspace(root)
        self.project = Project(root, ws.expanded.copy(), List[TreeRow]())
        self.debug.load(root)
        self.project.refresh()
        self.tree_scroll = 0
        self.settings.last_project = root
        recent_add(self.settings, root)
        save_settings(self.settings)
        self.sidebar_open = True
        if self.welcome_on:
            self._hide_welcome()
        self._reindex()
        self._refresh_git_now()
        self._refresh_todos()
        self.plugins = discover_plugins(root)

        # Restore per-project bookmarks
        self.bookmarks = List[Bookmark]()
        for k in range(len(ws.bookmarks)):
            var rec = ws.bookmarks[k]
            var p1 = str_find(rec, "|")
            if p1 > 0:
                var rest = substr(rec, p1 + 1, rec.byte_length())
                var p2 = str_find(rest, "|")
                if p2 > 0:
                    var bp = substr(rec, 0, p1)
                    var bl = 1
                    try:
                        bl = max(1, Int(str_strip(substr(rest, 0, p2))))
                    except _:
                        bl = 1
                    var pv = substr(rest, p2 + 1, rest.byte_length())
                    if host.fs_exists(bp):
                        self.bookmarks.append(Bookmark(bp, bl, pv))

        # Restore per-project open tabs + exact caret/scroll positions
        var restored_active = ws.active
        for k in range(len(ws.tabs)):
            if len(self.tabs) >= 24:
                break
            var tidx = self._load_file_tab(ws.tabs[k])
            if tidx >= 0:
                var ln = ws.tab_lines[k] if k < len(ws.tab_lines) else 1
                var cl = ws.tab_cols[k] if k < len(ws.tab_cols) else 1
                var sc = ws.tab_scrolls[k] if k < len(ws.tab_scrolls) else 0
                self.tabs[tidx].line = ln
                self.tabs[tidx].col = cl
                self.tabs[tidx].top_line = sc

        # Seamless one-time migration from legacy session.cfg if no per-project workspace file exists yet
        if not has_saved_ws and len(self.tabs) == 0:
            var sess = load_session()
            if sess.project.byte_length() > 0 and path_eq(sess.project, root) and len(sess.tabs) > 0:
                for k in range(len(sess.tabs)):
                    if len(self.tabs) >= 24:
                        break
                    _ = self._load_file_tab(sess.tabs[k])
                restored_active = sess.active

        if len(self.tabs) > 0:
            var a = clamp_int(restored_active, 0, len(self.tabs) - 1)
            var panes = decode_layout(ws.editor_state, self.tabs, a)
            self.active = -1
            if panes.other >= 0:
                var active_view = self.tabs[panes.active].saved_view
                self.tabs[panes.other].saved_view = panes.other_view
                self.activate(panes.other)
                self._split_editor(panes.active, panes.down)
                if self.split_on:
                    self.split_second = panes.second
                    self.split_ratio = panes.ratio
                    self.tabs[panes.other].second = not panes.second
                    self.tabs[panes.active].second = panes.second
                    if panes.other == panes.active:
                        _ = restore_view(active_view, self.tabs[panes.active].mtime)
                        self._poll_caret()
                else:
                    self.activate(panes.active)
            else:
                self.activate(panes.active)
        elif open_main_if_empty and not has_saved_ws:
            var m = join(root, "main.mojo")
            if host.fs_exists(m):
                self.open_path(m)

        self._update_title()
        self._save_session_state()
        self.status_msg = self._tr("Opened ") + self.project.name()
        self.dirty = True

    def _switch_project(mut self, root: String, open_main_if_empty: Bool = False) -> Bool:
        """PyCharm-style project switch: save current workspace, clear old tabs/state, restore target workspace."""
        var r = self._abs_path(root)
        if r.byte_length() == 0 or not host.fs_is_dir(r):
            return False
        if self.project.root.byte_length() > 0 and path_eq(self.project.root, r):
            if self.welcome_on:
                self._hide_welcome()
            self.project.refresh()
            self.status_msg = self._tr("Already in ") + self.project.name()
            self.dirty = True
            return True

        # 1) Prompt to save any dirty buffers before leaving current project
        if len(self.tabs) > 0:
            if not self._confirm_save_dirty_tabs(self._tr("switching projects")):
                return False

        # 2) Persist outgoing project's workspace (tabs, cursors, tree, bookmarks)
        if self.project.root.byte_length() > 0:
            self._save_session_state()
        clear_recovery()

        # 3) Cleanly tear down all live state belonging to the previous project
        if self.popup_kind > 0:
            self.close_popup()
        if self.sci_visible:
            host.sci_show(False)
            self.sci_visible = False
        if self.split_visible:
            host.sci_split_show(False)
            self.split_visible = False
        if self.minimap_visible:
            host.sci_minimap_show(False)
            self.minimap_visible = False
        self._release_editors()
        self.closed_tabs = List[String]()
        self.want_sci_focus = False
        self.tabs = List[Tab]()
        self.active = -1
        self.tab_scroll = 0
        self.tab_scroll_ensure = False
        self.find_open = False
        self.find_in_selection = False
        host.sci_set_find_range(-1, -1)
        self.find_focus = 0
        self.find_msg = ""
        self.last_hl_word = ""
        self.symbols = List[Symbol]()
        self.usage = UsageIndex()
        self.outline = List[Symbol]()
        self.project_files = List[String]()
        self.index_root = ""
        self.nav_back = List[NavSpot]()
        self.nav_fwd = List[NavSpot]()
        self.git_gutter = List[GutterMark]()
        self.bookmarks = List[Bookmark]()
        self.recent_files = List[String]()
        self._close_debug()
        self._reset_test_history_view()
        if self.job.kind == JOB_TEST:
            if self.job_active() and self.job.id > 0:
                kill_job(self.job)
                host.proc_close(self.job.id)
            self.tests.cleanup()
            self.tests = TestBatch()
            self.job = empty_job()
        self.live.close()
        self.live = LiveCheck()
        self.diags = List[Diag]()
        self.import_diags = List[Diag]()
        self.todos = List[TodoItem]()
        self.search_matches = List[Match]()
        self.search_scroll = 0
        self.tree_scroll = 0
        self.struct_scroll = 0
        self.diag_scroll = 0
        self.todo_scroll = 0
        self.git_msg_text = ""
        self.git_msg_focus = False
        self.git_diff_text = ""
        self.git_log_filter = ""
        self.git_log_filter_focus = False
        self.git_branch_filter = ""
        self.git_commit_changed = List[GitFile]()
        self.git_sel = -1
        self.git_log_sel = -1
        self.git_scroll = 0
        self.git_log_scroll = 0
        self.git_amend = False
        self.emit_text = ""
        self.emit_path = ""
        self.emit_status = ""
        if self.term_on:
            host.term_stop()
            self.term_on = False
            self.term_out = ""
            self.term_sgr = ""
            self.term_input = ""
        if not self.job_active():
            self.job.output = ""
            self.last_exe = ""

        # 4) Load target project + restore its saved workspace & Run Configurations
        self.run_configs = load_run_configs(r)
        self.run_cfg_idx = clamp_int(self.settings.config, 0, max(0, len(self.run_configs) - 1))
        self._restore_project_workspace(r, open_main_if_empty)
        return True

    def _open_project_choice_popup(mut self, target_root: String) -> None:
        """PyCharm 'Open Project' modal: This Window | New Window | Cancel."""
        if self.popup_kind > 0:
            host.popup_hide()
        self.pending_open_project = self._abs_path(target_root)
        self.popup_kind = POPUP_OPEN_PROJECT
        self.popup_hot = -1
        self.popup_w = 456
        self.popup_h = 176
        self.popup_x = max(12, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 24, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _request_open_project(mut self, root: String, ask_window: Bool = True) -> None:
        var r = self._abs_path(root)
        if r.byte_length() == 0 or not host.fs_is_dir(r):
            host.msgbox(self._tr("Open Project"), self._tr("Folder no longer exists:\n") + root)
            return
        if self.project.root.byte_length() > 0 and path_eq(self.project.root, r):
            if self.welcome_on:
                self._hide_welcome()
            self.project.refresh()
            self.status_msg = self._tr("Already in ") + self.project.name()
            self.dirty = True
            return
        if ask_window and not self.welcome_on and self.project.root.byte_length() > 0:
            self._open_project_choice_popup(r)
        else:
            _ = self._switch_project(r, True)

    def _set_project(mut self, root: String) -> None:
        _ = self._switch_project(root, False)

    def _reindex(mut self) -> None:
        var root = self.project.root
        if root.byte_length() == 0 and self.has_tab():
            root = dir_name(self.tabs[self.active].path)
        if root.byte_length() == 0:
            self.symbols = List[Symbol]()
            self.usage = UsageIndex()
            self.project_files = List[String]()
            self.index_root = ""
            return
        self.symbols = index_project_with_usages(root, self.usage)
        for k in range(len(self.tabs)):
            if self.tabs[k].dirty and ext_lower(self.tabs[k].path) == ".mojo":
                var text = scintilla.get_text() if k == self.active else self.tabs[k].text
                _ = self.usage.update(self.tabs[k].path, text)
        self.project_files = collect_project_files(root, 1200)
        self.index_root = root

    # ---------------------------------------------------- code intelligence

    def _complete_run(mut self, manual: Bool) -> None:
        if not self._has_language_tools():
            if manual and self.has_tab():
                self.status_msg = self._tr("No language tools for this file type")
                self.dirty = True
            return
        if manual and self.index_root.byte_length() == 0:
            self._reindex()
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        var caret_ln = scintilla.line_from_position(pos) + 1
        var res = smart_completions(
            text,
            pos,
            self.tabs[self.active].path,
            self.project.root,
            self.project_files,
            self.symbols,
            self.outline,
            caret_ln,
            30,
        )
        var items = res[0].copy()
        var rep_start = res[1]
        var ctx = res[2]
        var pref = substr(text, rep_start, pos)
        # Inject PyCharm Live Templates (ctx == 0) & Smart Postfix completions (ctx == 3)
        if ctx == 0:
            var tpls = live_template_symbols(pref)
            for ti in range(len(tpls)):
                if len(items) < 30:
                    items.append(tpls[ti].copy())
        elif ctx == 3:
            var pf = List[String]()
            pf.append("print")
            pf.append("not")
            pf.append("if")
            pf.append("for")
            pf.append("ret")
            pf.append("var")
            pf.append("len")
            pf.append("str")
            var pl = pref.lower()
            for pi in range(len(pf)):
                var k = pf[pi]
                if pl.byte_length() == 0 or starts_with(k, pl):
                    if len(items) < 30:
                        items.append(Symbol(k, SYM_ALIAS, "Postfix", 0, "." + k + "  [Postfix]", "Postfix expansion: expr." + k, 0))
        if len(items) == 0:
            if self.popup_kind == POPUP_COMPLETE:
                self.close_popup()
            elif manual:
                self.status_msg = self._tr("No completions")
                self.dirty = True
            return
        # Avoid popping up redundantly when exact single match is already fully typed
        if not manual and len(items) == 1 and items[0].name == pref and items[0].path != "Live Template" and items[0].path != "Postfix":
            if self.popup_kind == POPUP_COMPLETE:
                self.close_popup()
            return
        var nitems = len(items)
        self.complete_items = items^
        self.complete_prefix = pref
        self.complete_start = rep_start
        self.complete_ctx = ctx
        self.complete_scroll = 0
        self.popup_hot = 0
        self.popup_kind = POPUP_COMPLETE
        self.popup_w = 530
        var list_rows = min(nitems, 9)
        self.popup_h = 8 + list_rows * 24 + 86
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        # Mode 2: Scintilla keeps typing focus while Up/Down/Tab/Enter/Esc control the popup!
        host.popup_show_mode(self.popup_x, self.popup_y, self.popup_w, self.popup_h, 2)
        self.draw_popup()
        self.dirty = True

    def _complete_open(mut self) -> None:
        self._complete_run(True)

    def _complete_auto_after_char(mut self, pos: Int, typed_ch: Int) -> None:
        if not self.has_tab() or self.popup_kind == POPUP_SIG or typed_ch == 13:
            return
        var ch = typed_ch if typed_ch > 0 else scintilla.char_at(pos)
        var cur = scintilla.get_pos()
        var text = scintilla.get_text()
        var ls = cur
        while ls > 0 and Int(text.unsafe_ptr()[ls - 1]) != 10 and Int(text.unsafe_ptr()[ls - 1]) != 13:
            ls -= 1
        var before = substr(text, ls, cur)
        var li = 0
        while li < before.byte_length() and (Int(before.unsafe_ptr()[li]) == 32 or Int(before.unsafe_ptr()[li]) == 9):
            li += 1
        var trimmed = substr(before, li, before.byte_length())
        # 1) Space right after `from` / `import` / `from X import`
        if ch == 32:
            if trimmed == "from " or trimmed == "import " or (starts_with(trimmed, "from ") and trimmed.endswith(" import ")):
                self._complete_run(False)
                return
            if self.popup_kind == POPUP_COMPLETE:
                self.close_popup()
            return
        # 2) Comma inside `from X import a, `
        if ch == 44 and starts_with(trimmed, "from ") and str_find(trimmed, " import ") > 0:
            self._complete_run(False)
            return
        # 3) Dot completion (`std.`, `host.`, `self.`, `s.`, `theme.`)
        if ch == 46:
            if pos > 0 and _is_id_char(scintilla.char_at(pos - 1)):
                self._complete_run(False)
            return
        # 4) Typing identifier chars: live-filter if open, or auto-open at >= 2 chars (or 1 char inside import/dot)
        if _is_id_char(ch):
            if self.popup_kind == POPUP_COMPLETE:
                self._complete_run(False)
                return
            var id_s = cur
            while id_s > ls and _is_id_char(Int(text.unsafe_ptr()[id_s - 1])):
                id_s -= 1
            var typed_len = cur - id_s
            var in_imp = starts_with(trimmed, "from ") or starts_with(trimmed, "import ")
            var after_dot = id_s > ls and Int(text.unsafe_ptr()[id_s - 1]) == 46
            if typed_len >= 2 or in_imp or after_dot:
                self._complete_run(False)
            return
        if self.popup_kind == POPUP_COMPLETE:
            self.close_popup()

    def _complete_move(mut self, delta: Int) -> None:
        var n = len(self.complete_items)
        if n == 0:
            return
        var i = self.popup_hot + delta
        if i < 0:
            i = n - 1
        elif i >= n:
            i = 0
        self.popup_hot = i
        var vis = max(1, (self.popup_h - 84 - 8) // 24)
        if self.popup_hot < self.complete_scroll:
            self.complete_scroll = self.popup_hot
        elif self.popup_hot >= self.complete_scroll + vis:
            self.complete_scroll = self.popup_hot - vis + 1
        self.draw_popup()

    def _complete_pick(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.complete_items):
            self.close_popup()
            return
        var picked = self.complete_items[idx].copy()
        var nm = picked.name
        var pos = scintilla.get_pos()
        self.close_popup()
        # Handle Live Template or Smart Postfix expansion
        if picked.path == "Live Template" or picked.path == "Postfix":
            self.autoclose_busy = True
            scintilla.set_sel(self.complete_start, pos)
            scintilla.replace_sel(nm)
            self.autoclose_busy = False
            var cur_txt = scintilla.get_text()
            var cur_p = scintilla.get_pos()
            var exp = expand_postfix_at(cur_txt, cur_p) if picked.path == "Postfix" else expand_live_template_at(cur_txt, cur_p)
            if exp[0]:
                self._replace_entire_buffer(exp[1], self._tr("Expanded template: ") + nm)
                scintilla.goto_pos(exp[2])
            else:
                self.refresh_lex()
                self.dirty = True
            return
        # Auto-insert `()` when completing a function/method in code context (PyCharm behavior)
        var ins = nm
        var back_inside = False
        if picked.kind == SYM_FUNC and (self.complete_ctx == 0 or self.complete_ctx == 3):
            var next_ch = scintilla.char_at(pos)
            if next_ch != 40:
                ins = nm + "()"
                if str_find(picked.signature, "()") < 0:
                    back_inside = True
        self.autoclose_busy = True
        scintilla.set_sel(self.complete_start, pos)
        scintilla.replace_sel(ins)
        if back_inside:
            scintilla.goto_pos(self.complete_start + nm.byte_length() + 1)
        self.autoclose_busy = False
        self.refresh_lex()
        if back_inside:
            self._sig_after_char(scintilla.get_pos())
        self.dirty = True

    def _goto_definition(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        var tree = local_scopes(text)
        var index = tree.local_at(pos)
        if tree.is_local(index):
            var decl = tree.locals[index].copy()
            self._push_nav()
            host.sci_goto(decl.line - 1, decl.start - scintilla.position_from_line(decl.line - 1))
            host.sci_focus()
            self.status_msg = self._tr("Definition: ") + decl.name + " -> " + self.tabs[self.active].name + ":" + String(decl.line)
            self.dirty = True
            return
        if len(self.symbols) == 0:
            self._reindex()
        var caret_ln = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(
            text, pos, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, caret_ln
        )
        var sym = resolved[1].copy()
        if sym.name.byte_length() == 0 or sym.line <= 0 or not host.fs_exists(sym.path):
            var word = word_at(text, pos)
            self.status_msg = self._tr("Definition not found: ") + word
            self.dirty = True
            return
        self._push_nav()
        self.open_path(sym.path)
        host.sci_goto(max(0, sym.line - 1), 0)
        host.sci_focus()
        self.status_msg = self._tr("Definition: ") + sym.name + " -> " + file_name(sym.path) + ":" + String(sym.line)
        self.dirty = True

    def _show_hover_at(mut self, pos: Int, screen_x: Int, screen_y: Int, from_mouse: Bool) -> None:
        if not self.has_tab():
            return
        if from_mouse and self.popup_kind != 0 and self.popup_kind != POPUP_HOVER:
            return
        var text = scintilla.get_text()
        if pos < 0 or pos >= text.byte_length():
            return
        var ln1 = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(
            text, pos, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, ln1
        )
        var mod_lbl = resolved[0]
        var sym = resolved[1].copy()
        if sym.line == 0:
            sym.doc = self._tr(sym.doc)
        var line_start = scintilla.position_from_line(ln1 - 1)
        var problems = self._all_diags()
        self.hover_has_qf = False
        self.hover_qf = Intention("", "", 0, "", -1)
        self.hover_qf_line = ln1
        for d in problems:
            if d.line != ln1 or not path_eq(d.path, self.tabs[self.active].path):
                continue
            var start = line_start + max(0, d.col - 1)
            if pos < start or pos >= start + max(1, word_at(text, start).byte_length()):
                continue
            var label = self._tr("Error") if d.severity == 0 else self._tr("Warning")
            if sym.name.byte_length() == 0:
                mod_lbl = label
                sym.name = word_at(text, pos)
                if sym.name.byte_length() == 0:
                    sym.name = label
            var detail = diagnostic_label(d.message, self.settings.russian)
            sym.doc = label + " · " + detail + ("\n" + sym.doc if sym.doc.byte_length() > 0 else "")
            # Attach primary Quick Fix directly to PyCharm Hover Card!
            var h_acts = collect_intentions(text, self.tabs[self.active].path, pos, ln1, problems)
            for ha in h_acts:
                if is_quickfix_intention(ha):
                    var qf = ha.copy()
                    qf.title = self._translate_intention_title(qf.title, qf.kind, qf.payload)
                    self.hover_qf = qf^
                    self.hover_has_qf = True
                    break
            break
        if sym.name.byte_length() == 0:
            if not from_mouse:
                var word = word_at(text, pos)
                self.status_msg = self._tr("No documentation for \"") + word + "\""
                self.dirty = True
            return
        self.hover_mod = self._tr(mod_lbl) if sym.line == 0 else mod_lbl
        self.hover_sym = sym.copy()
        self.hover_from_mouse = from_mouse
        self.hover_in_popup = False
        self.hover_hide_at_ms = 0
        self.hover_anchor_x = screen_x
        self.hover_anchor_y = screen_y
        self.popup_kind = POPUP_HOVER
        var sig_w = max(340, min(580, max(sym.signature.byte_length() * 8 + 96, 430)))
        var doc_len = self.hover_sym.doc.byte_length()
        var doc_lines = 0
        if doc_len > 0:
            var paragraphs = split_lines(self.hover_sym.doc)
            for paragraph in paragraphs:
                doc_lines += max(1, (len(paragraph.codepoints()) + 52) // 53)
            doc_lines = min(6, doc_lines)
        var qf_bar_h = 34 if self.hover_has_qf else 0
        self.popup_w = sig_w
        self.popup_h = ((82 + doc_lines * 18) if doc_len > 0 else 76) + qf_bar_h
        if from_mouse:
            var px = clamp_int(self.sci_x + screen_x - 16, 8, max(8, self.w - self.popup_w - 12))
            var py = self.sci_y + screen_y + 22
            if py + self.popup_h > self.h - SB_H - 8:
                py = max(HEADER_H + 4, self.sci_y + screen_y - self.popup_h - 10)
            self.popup_x = px
            self.popup_y = py
        else:
            var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
            self.popup_x = xy[0]
            self.popup_y = xy[1]
        host.popup_show_mode(self.popup_x, self.popup_y, self.popup_w, self.popup_h, 0)
        self.draw_popup()
        self.dirty = True

    def _hover_doc(mut self) -> None:
        if not self.has_tab():
            return
        self._show_hover_at(scintilla.get_pos(), 0, 0, False)

    def _replace_entire_buffer(mut self, new_text: String, status: String) -> None:
        if not self.has_tab():
            return
        if new_text == scintilla.get_text():
            self.status_msg = self._tr("No changes needed")
            self.dirty = True
            return
        var pos = scintilla.get_pos()
        var total = scintilla.text_length()
        scintilla.begin_undo()
        scintilla.set_sel(0, total)
        scintilla.replace_sel(new_text)
        scintilla.end_undo()
        scintilla.goto_pos(min(pos, new_text.byte_length()))
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = new_text
        self.refresh_lex()
        self._apply_diag_marks()
        self._update_title()
        self.status_msg = status
        self.dirty = True

    def _optimize_imports(mut self) -> None:
        if not self.has_tab():
            return
        var cur = scintilla.get_text()
        var path = self.tabs[self.active].path
        var is_c = is_c_family_path(path)
        var opt = optimize_imports_for_file(cur, path)
        if opt == cur:
            self.status_msg = self._tr("Includes already optimized") if is_c else self._tr("Imports already optimized")
            self.dirty = True
            return
        var lbl = self._tr("Optimized includes in ") if is_c else self._tr("Optimized imports in ")
        self._replace_entire_buffer(opt, lbl + self.tabs[self.active].name)

    def _apply_intention(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.intentions) or not self.has_tab():
            self.close_popup()
            return
        var it = self.intentions[idx].copy()
        self.close_popup()
        var text = scintilla.get_text()
        var caret_line = scintilla.line_from_position(scintilla.get_pos()) + 1
        if it.kind == INT_FIXIT:
            var all_d = self._all_diags()
            if it.diag_idx < 0 or it.diag_idx >= len(all_d):
                return
            var d = all_d[it.diag_idx].copy()
            var lines = split_lines(text)
            if d.fix_line < 1 or d.fix_line > len(lines) or d.fix_end_line < d.fix_line:
                self.status_msg = self._tr("Quick fix out of range")
                self.dirty = True
                return
            var start = 0
            for li in range(d.fix_line - 1):
                start += lines[li].byte_length() + 1
            start += max(0, d.fix_col - 1)
            var end = 0
            for li in range(d.fix_end_line - 1):
                end += lines[li].byte_length() + 1
            end += max(0, d.fix_end_col - 1)
            if end < start:
                end = start
            if end > text.byte_length():
                end = text.byte_length()
            var out = substr(text, 0, start) + d.fix_text + substr(text, end, text.byte_length())
            scintilla.begin_undo()
            scintilla.set_sel(start, end)
            scintilla.replace_sel(d.fix_text)
            scintilla.end_undo()
            scintilla.goto_pos(start + d.fix_text.byte_length())
            self.tabs[self.active].dirty = True
            self.tabs[self.active].text = out
            self.refresh_lex()
            self.diags = List[Diag]()
            self._apply_diag_marks()
            self._update_title()
            self.status_msg = self._tr("Applied quick fix: ") + d.fix_text
            self.dirty = True
        elif it.kind == INT_QUICK_REPLACE_LINE:
            var out = apply_replace_line_payload(text, it.payload)
            self._replace_entire_buffer(out, it.title)
        elif it.kind == INT_MOJO_INVERT_IF:
            var out = invert_mojo_if_line(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Inverted if condition"))
        elif it.kind == INT_MOJO_ADD_TYPE:
            var out = add_mojo_var_type_line(text, caret_line, it.payload)
            self._replace_entire_buffer(out, it.title)
        elif it.kind == INT_MOJO_ADD_RETURN_NONE:
            var out = add_mojo_return_none_line(text, caret_line)
            self._replace_entire_buffer(out, it.title)
        elif it.kind == INT_AUTO_IMPORT:
            var out = insert_import_line(text, it.payload)
            self._replace_entire_buffer(out, self._tr("Added: ") + it.payload)
        elif it.kind == INT_TOGGLE_DEF_FN:
            var out = toggle_def_fn_line(text, caret_line)
            self._replace_entire_buffer(out, it.title)
        elif it.kind == INT_ADD_DOCSTRING:
            var out = add_docstring_below(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Inserted docstring stub"))
        elif it.kind == INT_WRAP_TRY:
            var out = wrap_line_try_except(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Surrounded with try / except"))
        elif it.kind == INT_OPTIMIZE_IMPORTS or it.kind == INT_C_OPTIMIZE_INCLUDES:
            self._optimize_imports()
        elif it.kind == INT_C_AUTO_INCLUDE:
            var out = insert_c_include(text, it.payload)
            self._replace_entire_buffer(out, self._tr("Added: ") + it.payload)
        elif it.kind == INT_C_ADD_PRAGMA_ONCE:
            var out = add_c_pragma_once(text)
            self._replace_entire_buffer(out, self._tr("Added #pragma once"))
        elif it.kind == INT_C_ADD_HEADER_GUARD:
            var out = add_c_header_guard(text, it.payload)
            self._replace_entire_buffer(out, self._tr("Add #ifndef guard: ") + it.payload)
        elif it.kind == INT_C_CONVERT_GUARD:
            var out = convert_pragma_once_to_guard(text, caret_line, it.payload)
            self._replace_entire_buffer(out, self._tr("Converted to #ifndef ") + it.payload)
        elif it.kind == INT_C_WRAP_EXTERN_C:
            var out = wrap_c_extern_c(text)
            self._replace_entire_buffer(out, self._tr("Wrapped declarations in extern \"C\""))
        elif it.kind == INT_C_TOGGLE_INCLUDE_STYLE:
            var out = toggle_c_include_style(text, caret_line)
            self._replace_entire_buffer(out, it.title)
        elif it.kind == INT_C_ADD_DOXYGEN:
            var out = add_c_doxygen_above(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Inserted Doxygen comment"))
        elif it.kind == INT_C_USE_NULLPTR:
            var out = replace_c_null_with_nullptr(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Replaced NULL with nullptr"))
        elif it.kind == INT_C_INVERT_IF:
            var out = invert_c_if_line(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Inverted if condition"))
        elif it.kind == INT_C_GEN_BODY:
            var out = generate_c_func_body(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Created function body"))
        elif it.kind == INT_C_SPLIT_DECL:
            var out = split_c_decl_line(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Split declaration and assignment"))
        elif it.kind == INT_C_WRAP_TRY:
            var out = wrap_c_line_try_catch(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Surrounded with try / catch"))
        elif it.kind == INT_C_WRAP_IF:
            var out = wrap_c_line_if(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Surrounded with if block"))
        elif it.kind == INT_C_WRAP_IFDEF:
            var out = wrap_c_line_ifdef(text, caret_line)
            self._replace_entire_buffer(out, self._tr("Surrounded with #ifdef"))

    def _translate_intention_title(self, title: String, kind: Int, payload: String) -> String:
        if not self.settings.russian:
            return title
        if kind == INT_FIXIT:
            return self._tr("Quick Fix: ") + payload
        if starts_with(title, "Change type '"):
            var mid = str_find(title, "' to '")
            if mid > 13:
                return self._tr("Change type '") + substr(title, 13, mid) + self._tr("' to '") + substr(title, mid + 6, title.byte_length())
        if starts_with(title, "Change return type '"):
            var mid = str_find(title, "' to '")
            if mid > 20:
                return self._tr("Change return type '") + substr(title, 20, mid) + self._tr("' to '") + substr(title, mid + 6, title.byte_length())
        if starts_with(title, "Convert value with '"):
            return self._tr("Convert value with '") + substr(title, 20, title.byte_length())
        if starts_with(title, "Add 'raises' to '"):
            return self._tr("Add 'raises' to '") + substr(title, 17, title.byte_length())
        if starts_with(title, "Make parameter '") and str_find(title, "' mutable (mut)") > 16:
            var mid = str_find(title, "' mutable (mut)")
            return self._tr("Make parameter '") + substr(title, 16, mid) + self._tr("' mutable (mut)")
        if starts_with(title, "Add explicit type '"):
            return self._tr("Add explicit type '") + substr(title, 19, title.byte_length())
        if kind == INT_AUTO_IMPORT and starts_with(title, "Import '"):
            return self._tr("Import '") + substr(title, 8, title.byte_length())
        if kind == INT_C_AUTO_INCLUDE and starts_with(title, "Include header for '"):
            return self._tr("Include header for '") + substr(title, 20, title.byte_length())
        if kind == INT_C_TOGGLE_INCLUDE_STYLE and starts_with(title, "Convert to #include "):
            return self._tr("Convert to #include ") + substr(title, 20, title.byte_length())
        return self._tr(title)

    def _quick_fix(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        var caret_line = scintilla.line_from_position(pos) + 1
        var path = self.tabs[self.active].path
        var all_d = self._all_diags()
        var acts = collect_intentions(text, path, pos, caret_line, all_d)
        if len(acts) == 0:
            self.status_msg = self._tr("No context actions available on line ") + String(caret_line)
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        # Capture highest-severity diagnostic on this line for the compact context banner
        self.intentions_diag_msg = ""
        self.intentions_diag_sev = -1
        for i in range(len(all_d)):
            var d = all_d[i].copy()
            if path.byte_length() > 0 and not path_eq(d.path, path):
                continue
            if d.line == caret_line or (d.fix_line == caret_line and d.fix_line > 0):
                if self.intentions_diag_sev < 0 or d.severity < self.intentions_diag_sev:
                    self.intentions_diag_sev = d.severity
                    self.intentions_diag_msg = diagnostic_label(d.message, self.settings.russian)
        # Translate titles & prose subtitles once cleanly (keep code previews verbatim)
        var qf_cnt = 0
        var mc = Canvas(1, self.theme)
        var max_w = mc.text_w(self._tr("Enter apply  ·  ↑↓ select  ·  Esc close"), 10.5, 400) + 28
        for i in range(len(acts)):
            if is_quickfix_intention(acts[i]):
                qf_cnt += 1
            acts[i].title = self._translate_intention_title(acts[i].title, acts[i].kind, acts[i].payload)
            if acts[i].kind == INT_FIXIT:
                acts[i].subtitle = diagnostic_label(acts[i].subtitle, self.settings.russian)
            elif self.settings.russian and not intention_subtitle_is_code(acts[i]):
                acts[i].subtitle = self._tr(acts[i].subtitle)
            var tw = mc.text_w(acts[i].title, 12.5, 600) + 92
            var sub_fam = FONT_MONO if intention_subtitle_is_code(acts[i]) else FONT_UI
            var sw = mc.text_w(acts[i].subtitle, 11.0, 400, sub_fam) + 74
            if tw > max_w:
                max_w = tw
            if sw > max_w:
                max_w = sw
        if self.intentions_diag_msg.byte_length() > 0:
            var dw = mc.text_w(self.intentions_diag_msg, 11.0, 500) + 46
            if dw > max_w:
                max_w = dw
        self.intentions = acts^
        self.intentions_scroll = 0
        self.popup_kind = POPUP_INTENTIONS
        self.popup_hot = 0
        var has_banner = self.intentions_diag_msg.byte_length() > 0
        var has_both = qf_cnt > 0 and qf_cnt < len(self.intentions)
        var vis_cnt = min(len(self.intentions), 7)
        var hdr_h = 34
        var banner_h = 28 if has_banner else 0
        var sec_h = 28 if has_both else 0
        var foot_h = 26
        self.popup_w = clamp_int(max_w, 370, min(540, max(370, self.w - 32)))
        self.popup_h = min(hdr_h + banner_h + 6 + vis_cnt * 42 + sec_h + 6 + foot_h, max(168, self.h - HEADER_H - SB_H - 24))
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _format_document(mut self) -> None:
        if not self.has_tab():
            return
        if language_name(self.tabs[self.active].path) != "Mojo":
            self.status_msg = self._tr("Formatting is available for Mojo files")
            self.dirty = True
            return
        var text = scintilla.get_text()
        var fmt = format_mojo(text)
        if fmt == text:
            self.status_msg = self._tr("Code already formatted")
            self.dirty = True
            return
        var pos = scintilla.get_pos()
        var total = scintilla.text_length()
        scintilla.begin_undo()
        scintilla.set_sel(0, total)
        scintilla.replace_sel(fmt)
        scintilla.end_undo()
        scintilla.goto_pos(min(pos, fmt.byte_length()))
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = fmt
        self.refresh_lex()
        self._update_title()
        self.status_msg = self._tr("Formatted ") + self.tabs[self.active].name
        self.dirty = True

    # ------------------------------------------------- PyCharm 1-to-1 features

    def _push_notif(
        mut self,
        title: String,
        detail: String,
        kind: Int = 0,
        show_toast: Bool = True,
        action: Int = 0,
        act_label: String = "",
        sec_action: Int = 0,
        sec_label: String = "",
        duration_ms: Int = 3800,
    ) -> None:
        var sec = (host.time_ms() // 1000) % 86400
        var mm = (sec // 60) % 60
        var ss = sec % 60
        var ts = ("0" if mm < 10 else "") + String(mm) + ":" + ("0" if ss < 10 else "") + String(ss)
        var next = List[NotifItem]()
        next.append(NotifItem(title, detail, kind, ts, action))
        for i in range(min(len(self.notifs), 39)):
            next.append(self.notifs[i].copy())
        self.notifs = next^
        self.notif_unread += 1
        if show_toast:
            self.toast_title = title
            self.toast_detail = detail
            self.toast_kind = kind
            self.toast_action = action
            self.toast_action_label = act_label
            self.toast_sec_action = sec_action
            self.toast_sec_label = sec_label
            self.toast_until_ms = host.time_ms() + duration_ms
        self.dirty = True

    def _check_updated_marker(mut self) -> None:
        var mpath = updated_marker_file()
        if not host.fs_exists(mpath):
            return
        var txt = str_strip(host.fs_read(mpath))
        _ = host.fs_remove(mpath)
        var sep = str_find(txt, "|")
        var old_v = substr(txt, 0, sep) if sep > 0 else ""
        var detail = (old_v + " → " + APP_VERSION) if old_v.byte_length() > 0 else self._tr("Up to date")
        self._push_notif(self._tr("moJoJo updated to ") + APP_VERSION, detail, 1, True, 0, "", 0, "", 7000)

    def _schedule_boot_update_check(mut self) -> None:
        if host.getenv("MOJOJO_SKIP_UPDATE_CHECK") == "1":
            return
        if not self.settings.auto_check_updates:
            return
        var has_override = str_strip(host.getenv("MOJOJO_UPDATE_API")).byte_length() > 0
        var now = host.unix_time()
        if has_override or self.settings.last_update_check <= 0 or (now - self.settings.last_update_check) >= AUTO_CHECK_INTERVAL_SEC:
            self.update_boot_due_ms = host.time_ms() + 1800

    def _start_update_check(mut self, manual: Bool) -> None:
        if self.updater.is_busy():
            if manual and self.updater.has_update():
                self._open_update_dialog()
            return
        var ok = self.updater.start_check(APP_VERSION, self.settings.update_channel, self.settings.update_etag, manual)
        if manual:
            if ok:
                self.status_msg = self._tr("Checking for updates...")
            else:
                self._push_notif(self._tr("Update check failed"), self._tr(self.updater.error_msg), 3, True)
            if self.popup_kind == POPUP_SETTINGS or self.popup_kind == POPUP_UPDATE:
                self.draw_popup()
            self.dirty = True

    def _open_update_dialog(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.toast_until_ms = 0
        self.popup_hot = -1
        self.popup_kind = POPUP_UPDATE
        self.update_notes_scroll = 0
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_w = clamp_int(560, 440, max(440, sw - 48))
        self.popup_h = clamp_int(440, 340, max(340, sh - 48))
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
        if not self.welcome_on:
            host.focus_main()
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def _apply_update_and_restart(mut self) -> None:
        if self.updater.state != UPD_READY or not host.fs_exists(self.updater.package_path):
            _ = self.updater.start_download(APP_VERSION, True)
            if self.popup_kind == POPUP_UPDATE:
                self.draw_popup()
            self.dirty = True
            return
        var exe_dir = host.get_exe_dir()
        if is_dev_build_dir(exe_dir):
            var ans = host.confirm(
                self._tr("Development build detected"),
                self._tr("You are running moJoJo from a build/bin development folder.\n\nReplace files in build/bin with the GitHub release anyway?"),
            )
            if ans != 1:
                return
        var mode = "msi" if self.updater.use_msi else "zip"
        var pkg = self.updater.package_path
        var new_ver = self.updater.release.version
        self._request_quit()
        if not self.quit_requested:
            return
        if not launch_detached_updater(mode, pkg, exe_dir, updated_marker_file(), APP_VERSION, new_ver):
            self.quit_requested = False
            write_lock()
            self.updater.state = UPD_ERROR
            self.updater.error_msg = "Failed to launch updater process."
            self._open_update_dialog()

    def _poll_updater(mut self) -> None:
        if self.update_boot_due_ms > 0 and host.time_ms() >= self.update_boot_due_ms:
            self.update_boot_due_ms = 0
            self._start_update_check(False)
        var ev = self.updater.poll(APP_VERSION, self.settings.ignored_update, self.settings.auto_download_updates)
        if ev == UEV_NONE:
            return
        if ev == UEV_PROGRESS:
            if self.popup_kind == POPUP_UPDATE:
                self.draw_popup()
            self.dirty = True
            return
        if ev == UEV_AVAILABLE:
            self.settings.last_update_check = host.unix_time()
            if self.updater.etag.byte_length() > 0:
                self.settings.update_etag = self.updater.etag
            save_settings(self.settings)
            var detail = self._tr("Version ") + self.updater.release.version + self._tr(" is available")
            self._push_notif(
                self._tr("moJoJo Update Available"),
                detail,
                0,
                not self.updater.manual_check,
                A_UPDATE_OPEN,
                self._tr("Update..."),
                A_UPDATE_IGNORE,
                self._tr("Ignore"),
                12000,
            )
            self.status_msg = detail
            if self.updater.manual_check:
                self._open_update_dialog()
            elif self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            if self.welcome_on:
                self._draw_welcome()
            self.dirty = True
            return
        if ev == UEV_UP_TO_DATE:
            self.settings.last_update_check = host.unix_time()
            if self.updater.etag.byte_length() > 0:
                self.settings.update_etag = self.updater.etag
            save_settings(self.settings)
            if self.updater.manual_check:
                var up_msg = self._tr("You already have the latest version of moJoJo.")
                self.status_msg = up_msg
                self._push_notif(self._tr("Updates"), up_msg, 1, True)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
            return
        if ev == UEV_READY:
            var rdet = "moJoJo " + self.updater.release.version + " — " + self._tr("Ready to restart and install")
            self._push_notif(
                self._tr("Update Ready to Install"),
                rdet,
                1,
                True,
                A_UPDATE_RESTART,
                self._tr("Restart Now"),
                A_UPDATE_OPEN,
                self._tr("Update..."),
                15000,
            )
            if self.popup_kind == POPUP_UPDATE or self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            if self.welcome_on:
                self._draw_welcome()
            self.dirty = True
            return
        if ev == UEV_READY_RESTART:
            self._apply_update_and_restart()
            return
        if ev == UEV_ERROR:
            if self.updater.manual_check or self.popup_kind == POPUP_UPDATE or self.popup_kind == POPUP_SETTINGS:
                var emsg = self._tr(self.updater.error_msg)
                self.status_msg = emsg
                self._push_notif(self._tr("Update failed"), emsg, 3, True, A_UPDATE_OPEN if self.updater.release.version.byte_length() > 0 else 0, self._tr("Update..."))
                if self.popup_kind == POPUP_UPDATE or self.popup_kind == POPUP_SETTINGS:
                    self.draw_popup()
                self.dirty = True

    def _push_recent_file(mut self, path: String) -> None:
        if path.byte_length() == 0:
            return
        var next = List[String]()
        next.append(path)
        for i in range(len(self.recent_files)):
            if not path_eq(self.recent_files[i], path) and len(next) < 25:
                next.append(self.recent_files[i])
        self.recent_files = next^

    def _poll_clipboard(mut self) -> None:
        var now = host.time_ms()
        if now - self.clip_poll_ms < 500:
            return
        self.clip_poll_ms = now
        var cbuf = List[Byte](length=16384, fill=0)
        var cur = host.clipboard_get(cbuf)
        if cur.byte_length() == 0 or cur.byte_length() > 16384 or cur == self.clip_last_seen:
            return
        self.clip_last_seen = cur
        var next = List[String]()
        next.append(cur)
        for i in range(len(self.clip_history)):
            if self.clip_history[i] != cur and len(next) < 15:
                next.append(self.clip_history[i])
        self.clip_history = next^

    def _recent_filtered_files(self) -> List[String]:
        var out = List[String]()
        var q = str_strip(self.recent_query).lower()
        for i in range(len(self.recent_files)):
            var p = self.recent_files[i]
            if not host.fs_exists(p):
                continue
            if q.byte_length() > 0 and str_find(file_name(p).lower(), q) < 0 and str_find(p.lower(), q) < 0:
                continue
            out.append(p)
        for i in range(len(self.tabs)):
            var p = self.tabs[i].path
            if p.byte_length() == 0:
                continue
            var dup = False
            for j in range(len(out)):
                if path_eq(out[j], p):
                    dup = True
                    break
            if not dup:
                if q.byte_length() == 0 or str_find(file_name(p).lower(), q) >= 0:
                    out.append(p)
        return out^

    def _open_recent_files(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.recent_query = ""
        self.recent_scroll = 0
        self.popup_kind = POPUP_RECENT_FILES
        self.popup_hot = 0
        self.popup_w = clamp_int(620, 460, max(460, self.w - 64))
        self.popup_h = clamp_int(400, 300, max(300, self.h - 100))
        self.popup_x = max(12, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 22, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _open_generate(mut self) -> None:
        if not self.has_tab():
            return
        if self.tabs[self.active].read_only:
            self.status_msg = self._tr("File is read-only")
            self.dirty = True
            return
        var text = scintilla.get_text()
        var line1 = scintilla.line_from_position(scintilla.get_pos()) + 1
        var opts = collect_generate_options(text, line1)
        if len(opts) == 0:
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.gen_opts = opts^
        self.popup_kind = POPUP_GENERATE
        self.popup_hot = 0
        self.popup_w = 496
        self.popup_h = 38 + min(len(self.gen_opts), 9) * 38 + 28
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_generate(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.gen_opts) or not self.has_tab():
            self.close_popup()
            return
        var opt = self.gen_opts[idx].copy()
        self.close_popup()
        var text = scintilla.get_text()
        var line1 = scintilla.line_from_position(scintilla.get_pos()) + 1
        var res = apply_generate_option(text, line1, opt.id)
        self._replace_entire_buffer(res[0], self._tr("Generated: ") + self._tr(opt.title))
        host.sci_goto(max(0, res[1] - 1), 0)
        host.sci_focus()

    def _open_surround(mut self) -> None:
        if not self.has_tab():
            return
        if self.tabs[self.active].read_only:
            self.status_msg = self._tr("File is read-only")
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.sur_opts = collect_surround_options()
        self.popup_kind = POPUP_SURROUND
        self.popup_hot = 0
        self.popup_w = 400
        self.popup_h = 38 + len(self.sur_opts) * 36 + 26
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_surround(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.sur_opts) or not self.has_tab():
            self.close_popup()
            return
        var opt = self.sur_opts[idx].copy()
        self.close_popup()
        var text = scintilla.get_text()
        var s_pos = scintilla.get_sel_start()
        var e_pos = scintilla.get_sel_end()
        var s_ln = scintilla.line_from_position(s_pos) + 1
        var e_ln = scintilla.line_from_position(max(s_pos, e_pos - 1) if e_pos > s_pos else s_pos) + 1
        var res = surround_lines(text, s_ln, e_ln, opt.id)
        self._replace_entire_buffer(res[0], self._tr("Surrounded with ") + opt.title)
        host.sci_goto(max(0, res[1] - 1), 0)
        host.sci_focus()

    def _open_refactor(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var s_pos = scintilla.get_sel_start()
        var e_pos = scintilla.get_sel_end()
        var line1 = scintilla.line_from_position(scintilla.get_pos()) + 1
        var opts = collect_refactor_options(e_pos > s_pos, is_mojo_var_decl_line(text, line1))
        if self.popup_kind > 0:
            host.popup_hide()
        for i in range(len(opts)):
            var rid = opts[i].id
            var action = A_RENAME_OPEN
            if rid == REF_EXTRACT_VAR:
                action = A_EXTRACT_VAR
            elif rid == REF_EXTRACT_COMPTIME:
                action = A_EXTRACT_COMPTIME
            elif rid == REF_EXTRACT_FUNC:
                action = A_EXTRACT_FUNC
            elif rid == REF_INLINE_VAR:
                action = A_INLINE_VAR
            opts[i].shortcut = self.keymap.display(action, 0, opts[i].shortcut)
        self.ref_opts = opts^
        self.popup_kind = POPUP_REFACTOR
        self.popup_hot = 0
        self.popup_w = 450
        self.popup_h = 38 + len(self.ref_opts) * 40 + 26
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _open_extract_input(mut self, mode: Int) -> None:
        if not self.has_tab():
            return
        if self.tabs[self.active].read_only:
            self.status_msg = self._tr("File is read-only")
            self.dirty = True
            return
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        if e <= s:
            self.status_msg = self._tr("Select an expression or lines to extract first")
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.extract_mode = mode
        self.extract_sel_s = s
        self.extract_sel_e = e
        self.extract_msg = ""
        self.extract_name = "value" if mode == 1 else ("CONST_VAL" if mode == 2 else "extracted_helper")
        self.popup_kind = POPUP_EXTRACT_INPUT
        self.popup_hot = -1
        self.popup_w = 420
        self.popup_h = 166
        self.popup_x = max(12, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 24, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_extract(mut self) -> None:
        if not self.has_tab():
            self.close_popup()
            return
        var name = str_strip(self.extract_name)
        if name.byte_length() == 0:
            self.extract_msg = self._tr("Enter a valid Mojo identifier")
            self.draw_popup()
            return
        var text = scintilla.get_text()
        var mode = self.extract_mode
        var s = self.extract_sel_s
        var e = self.extract_sel_e
        self.close_popup()
        var res = (text, s)
        var msg = ""
        if mode == 1:
            res = extract_variable(text, s, e, name)
            msg = self._tr("Extracted variable '") + name + "'"
        elif mode == 2:
            res = extract_comptime(text, s, e, name)
            msg = self._tr("Extracted comptime '") + name + "'"
        else:
            res = extract_function(text, s, e, name)
            msg = self._tr("Extracted function '") + name + "'"
        if res[0] == text:
            self.status_msg = self._tr("Cannot extract current selection")
            self.dirty = True
            return
        self._replace_entire_buffer(res[0], msg)
        scintilla.goto_pos(res[1])
        host.sci_focus()

    def _apply_inline_var(mut self) -> None:
        if not self.has_tab():
            return
        if self.tabs[self.active].read_only:
            self.status_msg = self._tr("File is read-only")
            self.dirty = True
            return
        var text = scintilla.get_text()
        var line1 = scintilla.line_from_position(scintilla.get_pos()) + 1
        var res = inline_variable(text, line1)
        if res[1] <= 0:
            self.status_msg = self._tr("Place caret on a local var declaration with usages to inline")
            self.dirty = True
            return
        self._replace_entire_buffer(res[0], self._tr("Inlined variable (") + String(res[1]) + self._tr(" usage(s))"))
        host.sci_focus()

    def _open_clipboard_history(mut self) -> None:
        self._poll_clipboard()
        if len(self.clip_history) == 0:
            var cbuf = List[Byte](length=16384, fill=0)
            var cur = host.clipboard_get(cbuf)
            if cur.byte_length() > 0:
                self.clip_history.append(cur)
        if len(self.clip_history) == 0:
            self.status_msg = self._tr("Clipboard history is empty")
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_kind = POPUP_CLIPBOARD
        self.popup_hot = 0
        self.popup_w = clamp_int(560, 420, max(420, self.w - 64))
        self.popup_h = clamp_int(380, 260, max(260, self.h - 100))
        self.popup_x = max(12, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 22, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_clipboard_pick(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.clip_history):
            self.close_popup()
            return
        var txt = self.clip_history[idx]
        self.close_popup()
        if self.has_tab() and not self.tabs[self.active].read_only:
            scintilla.begin_undo()
            scintilla.replace_sel(txt)
            scintilla.end_undo()
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            host.sci_focus()
            self.dirty = True

    def _open_find_in_files(mut self, replace_mode: Bool) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.fif_replace_mode = replace_mode
        if self.has_tab():
            var s = scintilla.get_sel_start()
            var e = scintilla.get_sel_end()
            if e > s and (e - s) < 120:
                var txt = scintilla.get_text()
                var sel = substr(txt, s, e)
                if str_find(sel, "\n") < 0:
                    self.fif_query = sel
        self.fif_focus = 1
        self.fif_scroll = 0
        self.fif_sel = 0
        self.fif_msg = ""
        self._fif_run()
        self.popup_kind = POPUP_FIND_IN_FILES
        self.popup_hot = -1
        self.popup_w = clamp_int(760, 560, max(560, self.w - 48))
        self.popup_h = clamp_int(520, 380, max(380, self.h - 64))
        self.popup_x = max(12, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 16, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _fif_run(mut self) -> None:
        var root = self._project_root()
        if root.byte_length() == 0 or self.fif_query.byte_length() == 0:
            self.fif_matches = List[Match]()
            self.fif_sel = 0
            self.fif_scroll = 0
            return
        self.fif_matches = search_project_ex(root, self.fif_query, self.fif_case, self.fif_whole, self.fif_mask)
        self.fif_sel = 0
        self.fif_scroll = 0

    def _fif_replace_all(mut self) -> None:
        var root = self._project_root()
        if root.byte_length() == 0 or self.fif_query.byte_length() == 0:
            return
        var res = replace_in_project(root, self.fif_query, self.fif_replace, self.fif_case, self.fif_whole, self.fif_mask)
        self.fif_msg = self._tr("Replaced ") + String(res[0]) + self._tr(" in ") + String(res[1]) + self._tr(" file(s)")
        self._reload_clean_tabs_after_git()
        self._fif_run()
        var fmsg = self.fif_msg
        self._push_notif(self._tr("Replace in Files"), fmsg, 1, True)
        self.draw_popup()

    def _open_quick_def(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        if len(self.symbols) == 0:
            self._reindex()
        var ln1 = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(text, pos, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, ln1)
        var sym = resolved[1].copy()
        if sym.name.byte_length() == 0:
            self.status_msg = self._tr("Definition not found: ") + word_at(text, pos)
            self.dirty = True
            return
        var preview = List[String]()
        var in_buffer = path_eq(sym.path, self.tabs[self.active].path)
        if sym.line > 0 and (in_buffer or host.fs_exists(sym.path)):
            var src = text if in_buffer else host.fs_read(sym.path)
            var lines = split_lines(src)
            var s0 = max(0, sym.line - 1)
            var e0 = min(len(lines), s0 + 18)
            for k in range(s0, e0):
                preview.append(trim_cr(lines[k]))
            var origin = self.tabs[self.active].name if in_buffer else file_name(sym.path)
            self.qdef_title = sym.name + "  —  " + origin + ":" + String(sym.line)
            self.qdef_path = self._tab_todo_key(self.active) if in_buffer else sym.path
            self.qdef_line = sym.line
        else:
            preview.append(sym.signature if sym.signature.byte_length() > 0 else sym.name)
            if sym.doc.byte_length() > 0:
                preview.append("    \"\"\"" + self._tr(sym.doc) + "\"\"\"")
            self.qdef_title = sym.name + "  —  " + resolved[0]
            self.qdef_path = ""
            self.qdef_line = 0
        if self.popup_kind > 0:
            host.popup_hide()
        self.qdef_lines = preview^
        self.popup_kind = POPUP_QUICK_DEF
        self.popup_hot = -1
        self.popup_w = clamp_int(600, 420, max(420, self.w - 64))
        self.popup_h = clamp_int(44 + len(self.qdef_lines) * 18 + 34, 150, min(420, self.h - 80))
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _open_run_config_dialog(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        if len(self.run_configs) == 0:
            self.run_configs = default_run_configs()
        self.rc_edit_sel = clamp_int(self.run_cfg_idx, 0, len(self.run_configs) - 1)
        self.rc_edit_focus = 0
        self.popup_kind = POPUP_RUN_CONFIG
        self.popup_hot = -1
        self.popup_w = clamp_int(700, 560, max(560, self.w - 64))
        self.popup_h = clamp_int(450, 380, max(380, self.h - 80))
        self.popup_x = max(12, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 18, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _run_mojo_tests(mut self, filter_fn: String = "") -> None:
        var args = "--only " + quote(filter_fn) if filter_fn.byte_length() > 0 else ""
        self._start_tests("", args, "", False)

    def _start_tests(mut self, target: String, args: String, work_dir: String, release: Bool):
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        if not self._check_sdk():
            return
        var path = ""
        if target.byte_length() == 0:
            if not self._ensure_saved():
                return
            path = self.tabs[self.active].path
        else:
            path = self._test_path(target)
        var cwd = self._test_path(work_dir) if work_dir.byte_length() > 0 else self.project.root
        if cwd.byte_length() == 0:
            cwd = dir_name(path)
        var batch = TestBatch()
        batch.root = self.project.root
        batch.add(path, args, cwd, release)
        self._begin_tests(batch^)

    def _run_project_tests(mut self, folder: String):
        if self.job_active() or not self._check_sdk():
            return
        if folder.byte_length() == 0 or not host.fs_is_dir(folder):
            self.status_msg = self._tr("Open a project to run all tests")
            self.dirty = True
            return
        var batch = TestBatch()
        batch.root = self.project.root if self.project.root.byte_length() > 0 else folder
        batch.scan(folder)
        self._begin_tests(batch^)

    def _begin_tests(mut self, var batch: TestBatch):
        # Save only named Mojo files in the requested scope. Switch back to
        # the caller's editor so rerunning from another tab preserves focus.
        var original = self.active
        for i in range(len(self.tabs)):
            if not self.tabs[i].dirty or self.tabs[i].untitled or self.tabs[i].read_only:
                continue
            var path = self.tabs[i].path.copy()
            if ext_lower(path) != ".mojo":
                continue
            var include = batch.under(batch.scan_root, path)
            for item in batch.plan:
                if path_eq(path, item.path) or host.fs_same_path(path, item.path):
                    include = True
                    break
            if include:
                self.activate(i)
                if self.active != i or not self._ensure_saved():
                    return
        if self.active != original and original >= 0:
            self.activate(original)
        self.live.close()
        self._reset_test_history_view()
        self.tests = batch^
        self._queue_test()
        if self.has_tab():
            self._refresh_code_vision(scintilla.get_text())
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._show_run_panel()
        self.animating = True
        host.set_animating(True)
        self.dirty = True

    def _queue_test(mut self):
        # A pending job has no child process. The next event-loop turn
        # discovers a slice of files or launches exactly one test suite.
        self.job = empty_job()
        self.job.kind = JOB_TEST
        self.job.done = False
        self.job.started_ms = host.time_ms()
        self.job.label = self._tr("Discovering tests") if self.tests.scanning else self._tr("Run Mojo Tests")
        self.status_msg = self.job.label

    def _advance_tests(mut self):
        if self.tests.scanning:
            self.tests.poll_discovery()
            self.job.label = self._tr("Discovering tests") + "   " + String(self.tests.cursor)
            self.dirty = True
            if self.tests.scanning and not self.tests.stopped:
                return
        if not self.tests.has_next():
            self._complete_tests()
            return
        var idx = len(self.tests.groups)
        var path = self.tests.plan[idx].path.copy()
        var label = self._tr("Testing ") + self.tests.label(path)
        if self.tests.grouped():
            var prefix = String(idx + 1) + "/" + String(len(self.tests.plan)) + "   "
            label = prefix + label.copy()
        var cmd = self.tests.prepare(self.sdk.mojo_cmd)
        if cmd.byte_length() == 0:
            var failed = empty_job()
            failed.kind = JOB_TEST
            failed.done = True
            failed.exit_code = -1
            failed.cwd = self.tests.current.cwd
            failed.output = self._tr("Cannot prepare the test suite")
            if not host.fs_exists(path):
                failed.output = self._tr("Cannot open ") + path
            elif len(self.tests.current.functions) == 0:
                failed.output = self._tr("No test functions found")
            self.job = failed^
        else:
            self.job = start_job(JOB_TEST, label, cmd, self.tests.current.cwd)
        self.status_msg = label
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def _record_test(mut self):
        var diags = parse_diagnostics(self.job.output, self.job.cwd)
        var error = self._tr("No test report received")
        var path = ""
        var line = 0
        var col = 0
        if self.job.output.byte_length() > 0 and self.job.cmdline.byte_length() == 0:
            error = self.job.output
        for d in diags:
            if d.path.byte_length() == 0 or d.line <= 0:
                continue
            var item = d.copy()
            if path_eq(item.path, self.tests.current.temp):
                item.path = self.tests.current.path
                item.line = 1
                item.col = 1
            if item.severity == 0 and line == 0:
                error = diagnostic_label(item.message, self.settings.russian)
                path = item.path
                line = item.line
                col = item.col
            self.diags.append(item)
        self.tests.finish(self.job.output, self.job.exit_code, error, path, line, col)
        if self.has_tab():
            self._refresh_code_vision(scintilla.get_text())
            self._apply_diag_marks()
        if self.tests.has_next():
            self._queue_test()
            self.dirty = True
        else:
            self._complete_tests()

    def _complete_tests(mut self):
        self.tests.cleanup()
        self.job.done = True
        self.job.running = False
        self.job.id = 0
        if self.tests.grouped():
            self.job.output = self.tests.console
        var msg = self._test_counts()
        var title = self._tr("Tests finished")
        var ok = not self.tests.has_errors and self.tests.unreadable == 0
        if self.tests.stopped:
            msg = self._tr("Stopped")
            self.job.output += self._tr("\n[moJoJo] Stopped by user\n")
        else:
            if len(self.tests.summary.cases) == 0:
                msg = self._tr("No test functions found")
                self.job.output = msg
                ok = False
            if self.tests.unreadable > 0:
                msg += "   " + self._tr("Not scanned") + " " + String(self.tests.unreadable)
                self.job.output += "\n" + msg + "\n"
            if len(self.tests.groups) > 0 and self.tests.root.byte_length() > 0:
                if not save_report(self.tests):
                    msg += "   " + self._tr("Could not save test history")
            self._push_notif(title, msg, 1 if ok else 3, True)
        self.job.exit_code = 0 if ok and not self.tests.stopped else 1
        self.status_msg = msg
        self.output_scroll = 0
        self.output_stick = self.tests.selected < 0
        self.animating = False
        host.set_animating(False)
        self.dirty = True

    def _reset_test_history_view(mut self):
        self.test_history = List[HistoryEntry]()
        self.parked_tests = List[TestBatch]()
        self.parked_job = empty_job()
        self.archive_path = ""

    def _history_menu(mut self, compare: Bool):
        if self.job_active() or (compare and not self.tests.archived):
            return
        if self.job.kind != JOB_TEST and self.tests.archived:
            # Another Run/Build command superseded the displayed snapshot.
            self.tests = TestBatch()
            self._reset_test_history_view()
        self.test_history = list_history(self.project.root)
        var items = List[PopupItem]()
        var title = self._tr("Compare with...") if compare else self._tr("Show Test History")
        items.append(PopupItem(title, "", A_NONE, 0, False, 3))
        var height = 34
        if not compare and self.tests.archived and len(self.parked_tests) > 0:
            items.append(PopupItem(self._tr("Back to current results"), "", A_TEST_LIVE, 0, True, 0))
            height += 26
        for i in range(len(self.test_history)):
            ref entry = self.test_history[i]
            if compare and entry.path == self.archive_path:
                continue
            var caption = entry.label if entry.label.byte_length() > 0 else self._tr("Entire project")
            items.append(PopupItem(caption, entry.stamp, A_TEST_BASELINE if compare else A_TEST_RESTORE, i, True, 4))
            height += 38
        if len(items) == 1:
            items.append(PopupItem(self._tr("No saved test results"), "", A_NONE, 0, False, 0))
            height += 26
        if not compare and len(self.test_history) > 0:
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Clear Test History..."), "", A_TEST_CLEAR_HISTORY, 0, True, 0))
            height += 35
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_items = items^
        self.popup_kind = POPUP_MENU
        self.menu_which = 23
        self.menu_switched_ms = host.time_ms()
        self.popup_w = min(416, self.w - 16)
        self.popup_h = height
        self.popup_x = max(8, self.w - self.popup_w - 56) if compare else STRIPE_W + 32
        self.popup_y = max(8, self.h - max(120, self.panel_h_cur) - height + 36)
        self.popup_hot = -1
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, height)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _show_report(mut self, index: Int, compare: Bool):
        if self.job_active() or index < 0 or index >= len(self.test_history):
            return
        var path = self.test_history[index].path.copy()
        var report = read_report(path, self.project.root)
        if not report.archived:
            self.status_msg = self._tr("Test report is missing or invalid")
            self.dirty = True
            return
        if compare:
            if not self.tests.archived or path == self.archive_path:
                return
            compare_reports(self.tests, report)
        else:
            # Compare to the previous run for this scope by default. A user
            # can pick a different baseline, including a filtered retry.
            for i in range(index + 1, len(self.test_history)):
                if self.test_history[i].scope == self.test_history[index].scope:
                    var before = read_report(self.test_history[i].path, self.project.root)
                    if before.archived:
                        compare_reports(report, before)
                        break
            if not self.tests.archived:
                self.parked_job = self.job.copy()
                self.parked_tests.append(self.tests^)
                self.tests = report^
            else:
                self.tests = report^
            self.archive_path = path
            self.job = empty_job()
            self.job.kind = JOB_TEST
            self.job.label = self._tr("Saved results")
            self.job.exit_code = 1 if self.tests.has_errors or self.tests.unreadable > 0 else 0
            if self.tests.selected < 0:
                self.tests.selected = 0
        self._show_run_panel()
        self.output_scroll = 0
        self.output_stick = False
        self.job.output = self._tr("Saved results") + "   " + self.tests.stamp + "\n" + self._test_counts()
        self.status_msg = self._tr("Saved results") + "   " + self.tests.stamp
        self.dirty = True

    def _leave_report(mut self):
        if not self.tests.archived or self.job_active():
            return
        if len(self.parked_tests) > 0:
            self.tests = self.parked_tests.pop()
            self.job = self.parked_job.copy()
        else:
            self.tests = TestBatch()
            self.job = empty_job()
        self._reset_test_history_view()
        self.output_scroll = 0
        self.output_stick = self.tests.selected < 0
        self.status_msg = self.job.label
        if self.has_tab():
            self._refresh_code_vision(scintilla.get_text())
        self.dirty = True

    def _test_path(self, path: String) -> String:
        if path.byte_length() > 1 and (Int(path.unsafe_ptr()[unsafe_offset=1]) == 58 or path.startswith("\\\\")):
            return path
        return join(self.project.root, path) if self.project.root.byte_length() > 0 else self._abs_path(path)

    def _repeat_tests(mut self, action: Int, idx: Int):
        if self.job_active():
            return
        if action == A_TEST_FAILED and (self.job.kind != JOB_TEST or not self.tests.can_retry):
            self.status_msg = self._tr("No failed tests to rerun")
            self.dirty = True
            return
        if self.job.kind != JOB_TEST:
            return
        var batch = self.tests.retry(action == A_TEST_FAILED, idx if action == A_TEST_SINGLE else -1, idx if action == A_TEST_FILE else -1)
        if (batch.scanning or batch.has_next()) and self._check_sdk():
            self._begin_tests(batch^)

    def _select_test(mut self, idx: Int):
        if idx < 0 or idx >= len(self.tests.summary.cases):
            return
        self.tests.selected = idx
        self.output_scroll = 0
        self.output_stick = False
        self.dirty = True
        var result = self.tests.summary.cases[idx].copy()
        if result.line <= 0 or ext_lower(result.path) != ".mojo" or not host.fs_exists(result.path):
            return
        self._push_nav()
        self.open_path(result.path)
        if self.has_tab() and host.fs_same_path(self.tabs[self.active].path, result.path):
            host.sci_goto(result.line - 1, max(0, result.column - 1))
            self._poll_caret()
            host.sci_focus()

    def _run_active_config(mut self) -> None:
        if len(self.run_configs) == 0 or self.run_cfg_idx < 0 or self.run_cfg_idx >= len(self.run_configs):
            self.run_current()
            return
        var cfg = self.run_configs[self.run_cfg_idx].copy()
        if cfg.kind == RC_TEST:
            self._start_tests(cfg.script_path, cfg.args, cfg.work_dir, cfg.release)
            return
        if cfg.kind == RC_BUILD and cfg.script_path.byte_length() == 0 and cfg.args.byte_length() == 0:
            self.build_current()
            return
        if cfg.kind == RC_RUN and cfg.script_path.byte_length() == 0 and cfg.args.byte_length() == 0 and cfg.work_dir.byte_length() == 0:
            self.settings.config = 1 if cfg.release else 0
            self.run_current()
            return
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        if not self._check_sdk():
            return
        var active_p = ""
        if cfg.script_path.byte_length() == 0:
            if not self._ensure_saved():
                return
            active_p = self.tabs[self.active].path
        elif self.has_tab() and self.tabs[self.active].dirty:
            _ = self.save_active(True)
        var target = cfg.script_path if cfg.script_path.byte_length() > 0 else active_p
        var cwd = cfg.work_dir if cfg.work_dir.byte_length() > 0 else (self.project.root if self.project.root.byte_length() > 0 else dir_name(target))
        if cwd.byte_length() == 0:
            cwd = host.fs_config_dir()
        self.live.close()
        var jkind = JOB_BUILD if cfg.kind == RC_BUILD else JOB_RUN_FILE
        self.job = start_job(jkind, cfg.name, run_config_command(self.sdk.mojo_cmd, cfg, active_p), cwd)
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = cfg.name + "..."
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def _open_notifications(mut self) -> None:
        if self.popup_kind == POPUP_NOTIFICATIONS:
            self.close_popup()
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.notif_unread = 0
        self.toast_until_ms = 0
        self.popup_kind = POPUP_NOTIFICATIONS
        self.popup_hot = -1
        self.popup_w = 380
        self.popup_h = clamp_int(44 + max(1, min(len(self.notifs), 8)) * 46 + 16, 130, min(460, self.h - 90))
        self.popup_x = max(8, self.w - RIGHT_STRIPE_W - self.popup_w - 6)
        self.popup_y = HEADER_H + 6
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _new_scratch_file(mut self) -> None:
        var sdir = join(host.fs_config_dir(), "scratches")
        _ = host.fs_mkdirs(sdir)
        var n = 1
        while host.fs_exists(join(sdir, "scratch_" + String(n) + ".mojo")) and n < 999:
            n += 1
        var sp = join(sdir, "scratch_" + String(n) + ".mojo")
        var init_code = "# Scratch Mojo file (press F5 to run)\n\ndef main():\n    print(\"Hello from scratch!\")\n"
        if host.fs_write(sp, init_code):
            self.open_path(sp)
            self._push_notif(self._tr("New Scratch File"), file_name(sp), 0, True)

    def _open_stdlib_module_tab(mut self, mod_name: String) -> None:
        var title = mod_name + ".mojo"
        for k in range(len(self.tabs)):
            if self.tabs[k].read_only and self.tabs[k].name == title:
                self.activate(k)
                return
        var stub = render_stdlib_stub(mod_name)
        self.tabs.append(Tab("", title, stub, False, 1, 1, 0, 0, True, 2, 0, False, True, 0, 0, "", False))
        self.activate(len(self.tabs) - 1)
        self.status_msg = self._tr("External Library (read-only): ") + mod_name
        self.dirty = True

    def _tree_locate_active(mut self) -> None:
        if not self.has_tab() or self.tabs[self.active].path.byte_length() == 0 or self.project.root.byte_length() == 0:
            return
        self.sidebar_open = True
        self.left_tab = LEFT_PROJECT
        self.project_root_open = True
        var target = self.tabs[self.active].path
        var changed = True
        for _ in range(8):
            if not changed:
                break
            changed = False
            for k in range(len(self.project.rows)):
                var r = self.project.rows[k].copy()
                if r.is_dir and not r.expanded:
                    if target.byte_length() > r.path.byte_length() and path_eq(substr(target, 0, r.path.byte_length()), r.path):
                        _ = self.project.toggle(r.path, True)
                        changed = True
                        break
        for k in range(len(self.project.rows)):
            if not self.project.rows[k].is_dir and path_eq(self.project.rows[k].path, target):
                self.tree_scroll = max(0, k - 4)
                break
        self.dirty = True

    def _tree_collapse_all(mut self) -> None:
        self.project.expanded = List[String]()
        self.project.refresh()
        self.tree_scroll = 0
        self.dirty = True

    def _join_lines(mut self) -> None:
        if not self.has_tab() or self.tabs[self.active].read_only:
            return
        var text = scintilla.get_text()
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        var sl = scintilla.line_from_position(s) + 1
        var el = scintilla.line_from_position(max(s, e - 1) if e > s else s) + 1
        var out = join_lines_range(text, sl, el)
        self._replace_entire_buffer(out, self._tr("Joined lines"))

    def _toggle_case(mut self) -> None:
        if not self.has_tab() or self.tabs[self.active].read_only:
            return
        var text = scintilla.get_text()
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        if e <= s:
            var w = word_at(text, s)
            if w.byte_length() == 0:
                return
            var ls = s
            while ls > 0 and _is_id_char(Int(text.unsafe_ptr()[ls - 1])):
                ls -= 1
            s = ls
            e = ls + w.byte_length()
        var sel = substr(text, s, e)
        var flipped = toggle_case_text(sel)
        scintilla.begin_undo()
        scintilla.set_sel(s, e)
        scintilla.replace_sel(flipped)
        scintilla.set_sel(s, s + flipped.byte_length())
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self.dirty = True

    def _sort_lines(mut self) -> None:
        if not self.has_tab() or self.tabs[self.active].read_only:
            return
        var text = scintilla.get_text()
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        var sl = scintilla.line_from_position(s) + 1
        var el = scintilla.line_from_position(max(s, e - 1) if e > s else s) + 1
        var out = sort_lines_range(text, sl, el, False, False)
        self._replace_entire_buffer(out, self._tr("Sorted lines"))

    def _toggle_block_comment(mut self) -> None:
        if not self.has_tab() or self.tabs[self.active].read_only:
            return
        var text = scintilla.get_text()
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        var sl = scintilla.line_from_position(s) + 1
        var el = scintilla.line_from_position(max(s, e - 1) if e > s else s) + 1
        var out = toggle_block_comment_range(text, sl, el, is_c_family_path(self.tabs[self.active].path))
        self._replace_entire_buffer(out, self._tr("Toggled block comment"))

    def _start_new_line(mut self, below: Bool) -> None:
        if not self.has_tab() or self.tabs[self.active].read_only:
            return
        var ln0 = scintilla.line_from_position(scintilla.get_pos())
        var ind = scintilla.line_indent(ln0)
        var nl = "\r\n" if self.tabs[self.active].eol == 0 else "\n"
        scintilla.begin_undo()
        if below:
            var end_p = scintilla.line_end_position(ln0)
            var ins = nl + spaces(ind)
            scintilla.set_sel(end_p, end_p)
            scintilla.replace_sel(ins)
            scintilla.goto_pos(end_p + ins.byte_length())
        else:
            var start_p = scintilla.position_from_line(ln0)
            var ins = spaces(ind) + nl
            scintilla.set_sel(start_p, start_p)
            scintilla.replace_sel(ins)
            scintilla.goto_pos(start_p + ind)
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        host.sci_focus()
        self.dirty = True

    def _reopen_closed_tab(mut self) -> None:
        while len(self.closed_tabs) > 0:
            var p = self.closed_tabs.pop()
            if host.fs_exists(p):
                self.open_path(p)
                self.status_msg = self._tr("Reopened ") + file_name(p)
                self.dirty = True
                return
        self.status_msg = self._tr("No recently closed tabs")
        self.dirty = True

    def _toggle_pin_tab(mut self, idx: Int) -> None:
        var ti = idx if idx >= 0 else self.active
        if ti < 0 or ti >= len(self.tabs):
            return
        self.tabs[ti].pinned = not self.tabs[ti].pinned
        var pinned = List[Tab]()
        var normal = List[Tab]()
        var act_path = self.tabs[self.active].path if self.has_tab() else ""
        var act_name = self.tabs[self.active].name if self.has_tab() else ""
        for k in range(len(self.tabs)):
            if self.tabs[k].pinned:
                pinned.append(self.tabs[k].copy())
            else:
                normal.append(self.tabs[k].copy())
        var merged = List[Tab]()
        for k in range(len(pinned)):
            merged.append(pinned[k].copy())
        for k in range(len(normal)):
            merged.append(normal[k].copy())
        self.tabs = merged^
        for k in range(len(self.tabs)):
            if (act_path.byte_length() > 0 and path_eq(self.tabs[k].path, act_path)) or (act_path.byte_length() == 0 and self.tabs[k].name == act_name):
                self.active = k
                break
        self._save_session_state()
        self.dirty = True

    def _close_tabs_right(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.tabs):
            return
        for k in range(len(self.tabs) - 1, idx, -1):
            if not self.tabs[k].pinned:
                self.close_tab(k)

    def _close_unmodified_tabs(mut self) -> None:
        for k in range(len(self.tabs) - 1, -1, -1):
            if not self.tabs[k].dirty and not self.tabs[k].pinned:
                self.close_tab(k)

    def _sig_arg_index(self, text: String, pos: Int) -> Int:
        var depth = 0
        var commas = 0
        var i = pos - 1
        while i >= 0:
            var c = Int(text.unsafe_ptr()[i])
            if c == 41:
                depth += 1
            elif c == 40:
                if depth == 0:
                    break
                depth -= 1
            elif c == 44 and depth == 0:
                commas += 1
            i -= 1
        return commas

    def _sig_after_char(mut self, pos: Int) -> None:
        var ch = scintilla.char_at(pos)
        if self.popup_kind == POPUP_SIG:
            if ch == 41 or ch == 10 or ch == 13:
                self.close_popup()
                return
            if ch == 44:
                self.sig_arg = self._sig_arg_index(scintilla.get_text(), scintilla.get_pos())
                self.draw_popup()
                return
        if ch != 40:
            return
        var text = scintilla.get_text()
        var i = pos - 1
        while i >= 0 and Int(text.unsafe_ptr()[i]) == 32:
            i -= 1
        var e = i + 1
        while i >= 0:
            var c = Int(text.unsafe_ptr()[i])
            var ok = (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95
            if not ok:
                break
            i -= 1
        if e - (i + 1) <= 0:
            return
        var name = substr(text, i + 1, e)
        var ln1 = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(
            text, e - 1, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, ln1
        )
        var sym = resolved[1].copy()
        if sym.name.byte_length() == 0 or sym.kind != SYM_FUNC:
            return
        self.sig_sym = sym.copy()
        self.sig_arg = 0
        self.popup_kind = POPUP_SIG
        self.popup_w = max(320, min(540, sym.signature.byte_length() * 8 + 48))
        self.popup_h = 54
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        # Mode 0: non-capturing popup so typing keeps flowing directly to Scintilla!
        host.popup_show_mode(self.popup_x, self.popup_y, self.popup_w, self.popup_h, 0)
        self.draw_popup()
        self.dirty = True

    def _project_root(self) -> String:
        var root = self.project.root
        if not self.has_tab():
            return root
        var p = self.tabs[self.active].path
        if p.byte_length() == 0:
            return root
        if root.byte_length() == 0:
            return dir_name(p)
        var low_r = root.lower()
        var low_p = p.lower()
        if low_p.byte_length() >= low_r.byte_length() and substr(low_p, 0, low_r.byte_length()) == low_r:
            return root
        return dir_name(p)

    def _find_usages(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var tree = local_scopes(text)
        var current = tree.at(scintilla.get_pos())
        if current < 0 or tree.names[current].binding == ARG_LABEL:
            self.status_msg = self._tr("No symbol under the caret")
            self.dirty = True
            return
        var word = tree.names[current].name
        var idx = tree.names[current].binding
        if tree.is_local(idx):
            self.search_matches = local_usages(self._tab_todo_key(self.active), text, tree, idx)
        else:
            var root = self._project_root()
            if root.byte_length() == 0:
                self.status_msg = self._tr("Open a folder to find usages")
                self.dirty = True
                return
            var buffers = Dict[String, String]()
            for k in range(len(self.tabs)):
                if self.tabs[k].dirty and ext_lower(self.tabs[k].path) == ".mojo":
                    var key = self.tabs[k].path.lower().replace("/", "\\")
                    buffers[key] = text if k == self.active else self.tabs[k].text
            var modules = ModuleMap(root, self.tabs[self.active].path)
            var target = modules.origin(tree, tree.names[current])
            word = original_name(tree, tree.names[current])
            self.search_matches = find_usages(root, word, buffers, target)
        self.search_scroll = 0
        self.search_text = word
        self.search_msg = (
            word + " — " + usage_count(len(self.search_matches), self.settings.russian)
            if len(self.search_matches) > 0
            else self._tr("No usages for \"") + word + "\""
        )
        self.panel_open = True
        self.bottom_tab = BOT_SEARCH
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_SEARCH
        self.search_focus = False
        self.status_msg = self.search_msg
        self.dirty = True

    def _open_rename(mut self) -> None:
        if not self.has_tab() or self.tabs[self.active].read_only:
            return
        var text = scintilla.get_text()
        var tree = local_scopes(text)
        var current = tree.at(scintilla.get_pos())
        if current < 0 or tree.names[current].binding == ARG_LABEL:
            self.status_msg = self._tr("No symbol under the caret")
            self.dirty = True
            return
        var word = tree.names[current].name
        var idx = tree.names[current].binding
        self.rename_local = tree.locals[idx].start if idx >= 0 else -1
        self.rename_count = len(tree.positions(idx)) if idx >= 0 else 0
        self.rename_kind = tree.locals[idx].kind if idx >= 0 else 0
        var modules = ModuleMap(self._project_root(), self.tabs[self.active].path)
        self.rename_target = modules.origin(tree, tree.names[current])
        if self.popup_kind > 0:
            host.popup_hide()
        self.rename_old = word
        self.rename_text = word
        self.rename_msg = ""
        self.popup_hot = -1
        self.popup_kind = POPUP_RENAME
        self.popup_w = 380
        self.popup_h = 158
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _rename_local(mut self, new_word: String):
        var text = scintilla.get_text()
        var tree = local_scopes(text)
        var idx = tree.local_at(self.rename_local)
        if idx < 0 or tree.locals[idx].name != self.rename_old or tree.locals[idx].start != self.rename_local:
            self.rename_msg = self._tr("Declaration changed. Reopen Rename.")
            self.draw_popup()
            return
        if tree.conflicts(idx, new_word):
            self.rename_msg = self._tr("Name already in use in this scope")
            self.draw_popup()
            return
        var points = tree.positions(idx)
        var size = self.rename_old.byte_length()
        var delta = new_word.byte_length() - size
        var caret = scintilla.get_pos()
        var target = caret
        self.close_popup()
        scintilla.begin_undo()
        for i in range(len(points) - 1, -1, -1):
            var start = points[i]
            if caret >= start + size:
                target += delta
            elif caret >= start:
                target = start
            scintilla.set_sel(start, start + size)
            scintilla.replace_sel(new_word)
        scintilla.end_undo()
        scintilla.goto_pos(target)
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = scintilla.get_text()
        self.refresh_lex()
        self._update_title()
        self._poll_caret()
        host.sci_focus()
        self.status_msg = self._tr("Renamed ") + self.rename_old + " -> " + new_word + " (" + String(len(points)) + self._tr(" occurrence(s))")
        self.dirty = True

    def _apply_rename(mut self) -> None:
        var new_word = str_strip(self.rename_text)
        if new_word.byte_length() == 0:
            self.rename_msg = self._tr("Enter a new name")
            self.draw_popup()
            return
        if new_word == self.rename_old:
            self.close_popup()
            return
        if not valid_name(new_word):
            self.rename_msg = self._tr("Enter a valid Mojo identifier")
            self.draw_popup()
            return
        if self.rename_local >= 0:
            self._rename_local(new_word)
            return
        var root = self._project_root()
        if root.byte_length() == 0:
            self.rename_msg = self._tr("Open a folder to rename")
            self.draw_popup()
            return
        var preview = count_rename_in_project(root, self.rename_old, self.rename_target)
        if preview[0] == 0:
            self.rename_msg = self._tr("No code occurrences of '") + self.rename_old + self._tr("' found")
            self.draw_popup()
            return
        var ok_ren = host.confirm(
            self._tr("Confirm Rename"),
            self._tr("Replace ")
            + String(preview[0])
            + self._tr(" code occurrence(s) of '")
            + self.rename_old
            + self._tr("' with '")
            + new_word
            + self._tr("' across ")
            + String(preview[1])
            + self._tr(" .mojo file(s)?\n\n(String literals and # comments are skipped.)"),
        )
        if ok_ren != 1:
            self.status_msg = self._tr("Rename cancelled")
            self.dirty = True
            return
        var n = rename_in_project(root, self.rename_old, new_word, self.rename_target)
        self.close_popup()
        for k in range(len(self.tabs)):
            var p = self.tabs[k].path
            if p.byte_length() > 0 and ext_lower(p) == ".mojo" and not self.tabs[k].dirty and host.fs_exists(p):
                if host.fs_is_binary(p) == 0:
                    self._sync_clean_tab(k, strip_bom(host.fs_read(p)), host.fs_mtime(p))
        self._reindex()
        self.status_msg = self._tr("Renamed ") + self.rename_old + " -> " + new_word + " (" + String(n) + self._tr(" occurrence(s))")
        self.dirty = True

    # ---------------------------------------------------- search everywhere

    def _open_palette(mut self, scope: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        if len(self.project_files) == 0 and self.project.root.byte_length() > 0:
            self._reindex()
        self.palette_query = ""
        self.palette_scope = scope
        self.palette_scroll = 0
        self.palette_select_all = False
        if self.has_tab():
            self.tabs[self.active].text = scintilla.get_text()
        self.palette_symbols = palette_symbols(self.symbols, self.tabs)
        self._palette_refresh_data()
        self.popup_kind = POPUP_PALETTE
        self.popup_hot = 0 if len(self.palette_items) > 0 else -1
        self.popup_w = min(690, max(420, self.w - 48))
        self.popup_h = self._palette_height()
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 14, (self.h - 485) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _palette_height(self) -> Int:
        return min(max(180, self.h - 84), 88 + 29 * clamp_int(len(self.palette_items), 2, 14))

    def _palette_refresh_data(mut self) -> None:
        var items = build_palette(
            self.palette_query,
            self.tabs,
            self.project_files,
            self.palette_symbols,
            self.has_tab(),
            self.job_active(),
            100,
            self.palette_scope,
            self.settings.russian,
            self.translations,
            self.recent_files,
        )
        var all_scope = self.palette_scope == SEARCH_ALL
        var settings = self.palette_query.startswith("/")
        if not settings and (self.palette_scope == SEARCH_ACTIONS or (all_scope and self.palette_query.byte_length() > 0)):
            var ql = self.palette_query.lower()
            for k in range(len(self.plugins)):
                var pl = self.plugins[k].copy()
                if not pl.installed or not pl.enabled or pl.action_label.byte_length() == 0:
                    continue
                var albl = self._tr(pl.action_label)
                if ql.byte_length() == 0 or str_find(pl.action_label.lower(), ql) >= 0 or str_find(albl.lower(), ql) >= 0 or str_find(pl.name.lower(), ql) >= 0:
                    if len(items) < 100:
                        items.append(PaletteItem(0, albl, self._tr("Plugin: ") + pl.name, "", A_PLUG_RUN, k, "", 0, 400))
        for i in range(len(items)):
            if items[i].kind == 0:
                items[i].shortcut = self.keymap.display(items[i].action, items[i].arg, items[i].shortcut)
        self.palette_items = items^
        var fallback = all_scope and not settings and len(self.palette_items) < 5 and self.palette_query.count_codepoints() >= 3
        self.palette_scan.start(self.palette_query if self.palette_scope == SEARCH_TEXT or fallback else "")

    def _palette_refresh(mut self) -> None:
        self._palette_refresh_data()
        self.palette_scroll = 0
        self.popup_hot = 0 if len(self.palette_items) > 0 else -1
        self.draw_popup()

    def _palette_pick(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.palette_items):
            return
        var it = self.palette_items[idx].copy()
        var query = self.palette_query
        self.close_popup()
        if it.kind == 0:
            self._dispatch(it.action, it.arg)
            return
        self._push_nav()
        if it.kind == 3 or (it.kind == 5 and it.arg >= 0):
            self.activate(it.arg)
        elif it.path.byte_length() > 0:
            self.open_path(it.path)
        if not self.has_tab() or not path_eq(self.tabs[self.active].path, it.path):
            return
        if it.line > 0:
            var line = min(it.line, scintilla.get_line_count()) - 1
            var col = file_location(query)[2] if it.kind == 1 or it.kind == 3 else 1
            host.sci_goto(max(0, line), max(0, col - 1))
            if it.kind == 5:
                var pair = List[Int32](length=2, fill=0)
                if host.sci_search(query, 0, scintilla.position_from_line(line), scintilla.line_end_position(line), pair):
                    scintilla.set_sel(Int(pair[0]), Int(pair[1]))
            self._poll_caret()
        host.sci_focus()
        self.dirty = True

    # ------------------------------------------------------------ emit IR/ASM

    def _start_emit(mut self, is_asm: Bool) -> None:
        if self.job_active():
            self.status_msg = self._tr("Wait for current task to finish (F9 to stop)")
            self.dirty = True
            return
        if not self._check_sdk():
            return
        if not self._ensure_saved():
            return
        self.emit_is_asm = is_asm
        var path = self.tabs[self.active].path
        var tmp = host.fs_temp_dir()
        var out_ext = ".s" if is_asm else ".ll"
        var out_path = join(tmp, "mojojo_emit_" + stem(file_name(path)) + out_ext)
        self.emit_path = out_path
        self.emit_status = self._tr("Compiling ") + (self._tr("Assembly") if is_asm else "LLVM IR") + "..."
        self.emit_scroll = 0
        var cmd = emit_command(self.sdk.mojo_cmd, path, out_path, is_asm)
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        self.job = start_job(JOB_EMIT, self._tr("Emit ") + ("ASM" if is_asm else "LLVM IR"), cmd, cwd)
        self.panel_open = True
        self.bottom_tab = BOT_EMIT
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_EMIT
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    # --------------------------------------------------------- project/files

    def _create_project(mut self, template: Int) -> None:
        var buf = List[Byte](length=4096, fill=0)
        var parent = host.dialog_pick_folder(self._tr("Choose a parent folder for the new project"), self.settings.last_project, buf)
        if parent.byte_length() == 0:
            return
        var name = "hello-mojo"
        if template == 1:
            name = "bench-mojo"
        elif template == 2:
            name = "pkg-mojo"
        var root = join(parent, name)
        if not host.fs_mkdirs(root):
            host.msgbox(self._tr("New project"), self._tr("Could not create:\n") + root)
            return
        var main_src = String()
        if template == 0:
            main_src = "def main():\n    print(\"Hello, Mojo!\")\n"
        elif template == 1:
            main_src = (
                "from std.time import perf_counter_ns\n\n\n"
                + "def main():\n"
                + "    var t0 = perf_counter_ns()\n"
                + "    var total = 0\n"
                + "    for i in range(1_000_000):\n"
                + "        total += i\n"
                + "    var dt = perf_counter_ns() - t0\n"
                + "    print(\"sum =\", total)\n"
                + "    print(\"elapsed ms =\", dt / 1_000_000)\n"
            )
        else:
            main_src = (
                "from .lib import add\n\n\n"
                + "def main():\n"
                + "    print(\"2 + 3 =\", add(2, 3))\n"
            )
            _ = host.fs_write(join(root, "lib.mojo"), "def add(a: Int, b: Int) -> Int:\n    return a + b\n")
        _ = host.fs_write(join(root, "main.mojo"), main_src)
        self._set_project(root)
        self.open_path(join(root, "main.mojo"))
        self.status_msg = self._tr("Created project ") + name

    def _open_recent(mut self, path: String, ask_window: Bool = True) -> None:
        self._request_open_project(path, ask_window)

    def _remove_recent(mut self, idx: Int) -> None:
        var rec = recent_list(self.settings)
        if idx < 0 or idx >= len(rec):
            return
        var joined = String()
        var first = True
        for k in range(len(rec)):
            if k == idx:
                continue
            if not first:
                joined += "|"
            joined += rec[k]
            first = False
        self.settings.recent = joined
        save_settings(self.settings)
        if self.welcome_on:
            self._draw_welcome()

    def _open_clone(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.clone_text = ""
        self.clone_msg = ""
        self.clone_busy = False
        self.popup_hot = -1
        self.popup_kind = POPUP_CLONE
        self.popup_w = 460
        self.popup_h = 166
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_clone(mut self) -> None:
        var url = str_strip(self.clone_text)
        if url.byte_length() == 0:
            self.clone_msg = self._tr("Enter a repository URL")
            self.draw_popup()
            return
        if self.job_active():
            self.clone_msg = self._tr("A process is already running")
            self.draw_popup()
            return
        var tail = url
        var slash = -1
        for k in range(tail.byte_length()):
            if Int(tail.unsafe_ptr()[k]) == 47 or Int(tail.unsafe_ptr()[k]) == 92:
                slash = k
        if slash >= 0:
            tail = substr(tail, slash + 1, tail.byte_length())
        if str_ends_with(tail.lower(), ".git"):
            tail = substr(tail, 0, tail.byte_length() - 4)
        if tail.byte_length() == 0:
            tail = "repo"
        var base = self.settings.last_project
        if base.byte_length() == 0 or not host.fs_is_dir(base):
            base = host.fs_config_dir()
        var target = join(base, tail)
        if host.fs_exists(target):
            self.clone_msg = self._tr("Folder already exists: ") + target
            self.draw_popup()
            return
        var gexe = git_exe_path()
        if gexe.byte_length() == 0:
            self.clone_msg = self._tr("git.exe not found in PATH")
            self.draw_popup()
            return
        self.clone_target = target
        self.clone_busy = True
        self.clone_msg = self._tr("Cloning into ") + target + "..."
        self.job = start_job_direct(
            JOB_CLONE,
            self._tr("Cloning ") + tail,
            gexe,
            "clone -- " + win_quote_arg(url) + " " + win_quote_arg(target),
            base,
        )
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.draw_popup()
        if self.job.done:
            self._on_job_finished()

    def _open_sdk_setup(mut self) -> None:
        self.settings_cat = 5
        self.open_settings_dialog()
        self.field_focus = 1
        self.draw_popup()

    def _open_plugins_settings(mut self) -> None:
        self.plugins = discover_plugins(self.project.root)
        self.settings_cat = 4
        self.open_settings_dialog()
        self.draw_popup()

    def _run_plugin_action(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.plugins):
            return
        var pl = self.plugins[idx].copy()
        if not pl.installed or not pl.enabled:
            self.status_msg = self._tr("Plugin disabled: ") + pl.name
            self.dirty = True
            return
        if pl.kind == "snippet":
            if not self.has_tab():
                self.new_untitled()
            var code = decode_plugin_escapes(pl.action_cmd)
            scintilla.begin_undo()
            scintilla.insert_at_caret(code)
            scintilla.end_undo()
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            self._update_title()
            host.sci_focus()
            self.status_msg = self._tr("Plugin [") + pl.name + self._tr("]: inserted snippet")
            self.dirty = True
        elif pl.kind == "theme":
            var hx = str_strip(pl.action_cmd)
            if hx.byte_length() == 0:
                hx = pl.accent_hex
            if hx.byte_length() > 0 and parse_hex_color(hx) != 0:
                self.settings.accent = hx
                self.edit_accent = hx
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = self._tr("Plugin [") + pl.name + self._tr("]: applied accent #") + hx
                self.dirty = True
        else:
            if self.job_active():
                self.status_msg = self._tr("Wait for running process (F9 to stop)")
                self.dirty = True
                return
            var cmd = decode_plugin_escapes(pl.action_cmd)
            if cmd.byte_length() == 0:
                return
            if pl.from_project:
                var trust = host.confirm(
                    self._tr("Untrusted Project Plugin"),
                    self._tr("This plugin comes from the project folder (.mojojo/plugins) and wants to run:\n\n")
                    + cmd
                    + self._tr("\n\nDo you trust this project and want to execute this command?"),
                )
                if trust != 1:
                    self.status_msg = self._tr("Cancelled project plugin: ") + pl.name
                    self.dirty = True
                    return
            var cwd = self.project.root if self.project.root.byte_length() > 0 else host.fs_config_dir()
            self.job = start_job(JOB_RUN_EXE, self._tr("Plugin: ") + pl.name, "chcp 65001>nul & " + cmd, cwd)
            self._show_run_panel()
            self.animating = self.job_active()
            host.set_animating(self.animating)
            self.status_msg = self._tr("Plugin [") + pl.name + self._tr("] running...")
            self.dirty = True
            if self.job.done:
                self._on_job_finished()

    def _load_file_tab(mut self, path: String) -> Int:
        var full = self._abs_path(path)
        for k in range(len(self.tabs)):
            if path_eq(self.tabs[k].path, full) or host.fs_same_path(self.tabs[k].path, full):
                return k
        if not host.fs_exists(full):
            return -1
        var bin_kind = host.fs_is_binary(full)
        if bin_kind == 2:
            host.msgbox(
                self._tr("Unsupported file encoding"),
                self._tr("Cannot open UTF-16 encoded file:\n")
                + full
                + self._tr("\n\nConvert the file to UTF-8 first to avoid truncation or data loss."),
            )
            return -1
        if bin_kind == 1:
            host.msgbox(
                self._tr("Binary file detected"),
                self._tr("Cannot open file containing NUL bytes:\n")
                + full
                + self._tr("\n\nOpening binary files in the text editor is blocked to protect the file."),
            )
            return -1
        var text = strip_bom(host.fs_read(full))
        self.tabs.append(Tab(full, file_name(full), text, False, 1, 1, 0, 0, False, detect_eol(text), host.fs_mtime(full), False, False, 0, 0, "", False))
        return len(self.tabs) - 1

    def open_path(mut self, path: String) -> None:
        var idx = self._load_file_tab(path)
        if idx < 0:
            self.status_msg = self._tr("Cannot open ") + path
            self.dirty = True
            return
        self.activate(idx)
        self.status_msg = ""
        self._save_session_state()
        if self.welcome_on:
            self._hide_welcome()

    def _deactivate_active(mut self) -> None:
        if not self.has_tab():
            return
        self._poll_caret()
        if self.find_open:
            if self.find_in_selection:
                self._find_close_bar()
            else:
                host.sci_set_find_range(-1, -1)
                scintilla.clear_find_marks()
        self.tabs[self.active].saved_view = capture_view(self.tabs[self.active].mtime)
        if scintilla.is_modified():
            self.tabs[self.active].dirty = True
        self.tabs[self.active].text = scintilla.get_text()
        self.tabs[self.active].top_line = scintilla.get_top_line()

    def _other_tab(self) -> Int:
        if self.split_id != 0:
            for i in range(len(self.tabs)):
                if self.tabs[i].editor_id == self.split_id:
                    return i
        return -1

    def _unsplit(mut self):
        host.sci_unsplit()
        for k in range(len(self.tabs)):
            self.tabs[k].second = False
        self.split_on = False
        self.split_visible = False
        self.split_id = 0
        self.split_second = False
        self.split_x = -1
        self.want_sci_focus = self.has_tab()
        self.dirty = True

    def _release_editors(mut self):
        self._unsplit()
        for tab in self.tabs:
            if tab.editor_id != 0:
                host.sci_release(tab.editor_id)
        self.sci_visible = False
        self.sci_x = -1
        self.want_sci_focus = False

    def _focus_other(mut self):
        var other = self._other_tab()
        if not self.has_tab() or other < 0:
            return
        self._deactivate_active()
        self.split_id = self.tabs[self.active].editor_id
        host.sci_swap()
        self.sci_visible = False
        self.split_visible = False
        self.split_second = not self.split_second
        self.split_x = -1
        self.sci_x = -1
        self._finish_activation(other, False)

    def _split_editor(mut self, idx: Int, down: Bool):
        if not self.has_tab():
            return
        if self.split_on:
            self._unsplit()
        if not host.sci_split_create():
            return
        self.split_on = True
        self.split_down = down
        self.split_id = self.tabs[self.active].editor_id
        self.split_ratio = 500
        host.sci_target(1)
        self._configure_view()
        host.sci_target(0)
        self._focus_other()
        if idx >= 0 and idx != self.active:
            self.activate(idx)
        self.dirty = True

    def activate(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.tabs):
            return
        if idx == self.active:
            host.sci_focus()
            return
        if self.split_on and idx == self._other_tab():
            self._focus_other()
            return
        if self.has_tab():
            self._deactivate_active()
        var fresh = self.tabs[idx].editor_id == 0
        var eid = host.sci_activate(self.tabs[idx].editor_id)
        if eid == 0:
            self.status_msg = self._tr("Cannot open ") + self.tabs[idx].name
            self.dirty = True
            return
        if self.split_on and self.has_tab() and self.active == self._other_tab():
            self.tabs[self.active].second = not self.split_second
        self.tabs[idx].second = self.split_second
        self.tabs[idx].editor_id = eid
        self.sci_visible = False
        self.sci_x = -1
        self._finish_activation(idx, fresh)

    def _finish_activation(mut self, idx: Int, fresh: Bool):
        self.active = idx
        self.selection_history = SelectionHistory()
        self.tab_scroll_ensure = True
        host.sci_target(0)
        if fresh or self.tabs[idx].style_version != self.style_version:
            self._configure_view()
            self.tabs[idx].style_version = self.style_version
        if fresh:
            for k in range(len(self.debug.points)):
                if path_eq(self.debug.points[k].path, self.tabs[idx].path):
                    self.debug.points[k].marker = -1
            scintilla.set_read_only(False)
            scintilla.set_text(self.tabs[idx].text)
            scintilla.set_eol_mode(self.tabs[idx].eol)
            scintilla.set_read_only(self.tabs[idx].read_only)
            if self.tabs[idx].dirty:
                _ = host.sci_send(scintilla.SCI_SETUNDOSAVEPOINT, -1, 0)
        if self.tabs[idx].path.byte_length() > 0:
            var rpath = self.tabs[idx].path
            self._push_recent_file(rpath)
        self.last_hl_word = ""
        self.refresh_lex()
        self._apply_diag_marks()
        self._refresh_git_gutter()
        self._apply_bookmark_markers()
        if fresh and not restore_view(self.tabs[idx].saved_view, self.tabs[idx].mtime):
            var ln = clamp_int(self.tabs[idx].line - 1, 0, max(0, scintilla.get_line_count() - 1))
            var col = clamp_int(self.tabs[idx].col - 1, 0, 2147483647)
            scintilla.goto_pos(scintilla.find_column(ln, col))
            scintilla.set_top_line(self.tabs[idx].top_line)
        self._poll_caret()
        self._update_word_highlights()
        self.want_sci_focus = True
        self._update_title()
        self.dirty = True

    def new_untitled(mut self) -> None:
        var n = 1
        while True:
            var candidate = "untitled-" + String(n) + ".mojo"
            var clash = False
            for k in range(len(self.tabs)):
                if self.tabs[k].name == candidate and self.tabs[k].path.byte_length() == 0:
                    clash = True
                    break
            if not clash:
                break
            n += 1
        var name = "untitled-" + String(n) + ".mojo"
        self.tabs.append(Tab("", name, "", False, 1, 1, 0, 0, True, 0, 0, False, False, 0, 0, "", False))
        self.activate(len(self.tabs) - 1)
        self.status_msg = self._tr("New file ") + name
        if self.welcome_on:
            self._hide_welcome()
        self.dirty = True

    def _index_saved_source(mut self, path: String, text: String) -> None:
        # Run/Build only changed this buffer. Git refreshes when its panel opens.
        var symbols = List[Symbol]()
        for sym in self.symbols:
            if not path_eq(sym.path, path):
                symbols.append(sym.copy())
        if ext_lower(path) == ".mojo":
            var current = index_text(text, path)
            for sym in current:
                symbols.append(sym.copy())
        self.symbols = symbols^
        self._sync_tab_todos_in_memory(path, text)

    def save_active(mut self, for_launch: Bool = False) -> Bool:
        if not self.has_tab():
            return True
        var idx = self.active
        if self.tabs[idx].path.byte_length() == 0:
            return self.save_as_active(for_launch)
        var path = self.tabs[idx].path
        var disk_mt = host.fs_mtime(path)
        if disk_mt != 0 and self.tabs[idx].mtime != 0 and disk_mt != self.tabs[idx].mtime:
            var cr = host.confirm(
                self._tr("File changed on disk"),
                "\""
                + self.tabs[idx].name
                + self._tr("\" was modified outside moJoJo.\n\n")
                + self._tr("Yes = Overwrite disk file with your changes\n")
                + self._tr("No = Reload from disk (discarding unsaved changes)\n")
                + self._tr("Cancel = Abort save"),
            )
            if cr < 0:
                self.status_msg = self._tr("Save cancelled")
                self.dirty = True
                return False
            if cr == 0:
                var bin_kind = host.fs_is_binary(path)
                if bin_kind != 0:
                    host.msgbox(self._tr("Cannot reload"), self._tr("File on disk is now binary or UTF-16:\n") + path)
                    return False
                var fresh = strip_bom(host.fs_read(path))
                self.tabs[idx].text = fresh
                self.tabs[idx].mtime = disk_mt
                self.tabs[idx].dirty = False
                scintilla.set_text(fresh)
                self.refresh_lex()
                self._update_title()
                self.status_msg = self._tr("Reloaded ") + self.tabs[idx].name + self._tr(" from disk")
                self.dirty = True
                return False
        var text = scintilla.get_text()
        self.tabs[idx].eol = scintilla.get_eol_mode()
        if host.fs_write(self.tabs[idx].path, text):
            scintilla.mark_saved()
            self.tabs[idx].mtime = host.fs_mtime(self.tabs[idx].path)
            self.tabs[idx].text = text
            self.tabs[idx].dirty = False
            self.status_msg = self._tr("Saved ") + self.tabs[idx].name
            self._update_title()
            self._save_session_state()
            if for_launch:
                self._index_saved_source(path, text)
            else:
                self._reindex()
                self._refresh_git_now()
                self._refresh_todos()
            self._apply_diag_marks()
            self.dirty = True
            return True
        host.msgbox(self._tr("Save failed"), self._tr("Could not write:\n") + self.tabs[idx].path)
        self.status_msg = self._tr("Save failed")
        self.dirty = True
        return False

    def save_as_active(mut self, for_launch: Bool = False) -> Bool:
        if not self.has_tab():
            return False
        var idx = self.active
        var init_dir = self.project.root
        if init_dir.byte_length() == 0 and self.tabs[idx].path.byte_length() > 0:
            init_dir = dir_name(self.tabs[idx].path)
        var buf = List[Byte](length=4096, fill=0)
        var p = host.dialog_save_file(self._tr("Save As"), init_dir, self.tabs[idx].name, buf)
        if p.byte_length() == 0:
            return False
        if str_find(file_name(p), ".") < 0:
            p += ".mojo"
        var text = scintilla.get_text()
        if not host.fs_write(p, text):
            host.msgbox(self._tr("Save failed"), self._tr("Could not write:\n") + p)
            return False
        scintilla.mark_saved()
        self.tabs[idx].path = p
        self.tabs[idx].name = file_name(p)
        self.tabs[idx].text = text
        self.tabs[idx].dirty = False
        self.tabs[idx].untitled = False
        self.tabs[idx].eol = scintilla.get_eol_mode()
        self.tabs[idx].mtime = host.fs_mtime(p)
        self.refresh_lex()
        self.status_msg = self._tr("Saved ") + self.tabs[idx].name
        if self.project.root.byte_length() > 0:
            self.project.refresh()
        if for_launch:
            self._index_saved_source(p, text)
        else:
            self._reindex()
            self._refresh_git_now()
            self._refresh_todos()
        self._apply_diag_marks()
        self._update_title()
        self._save_session_state()
        self.dirty = True
        return True

    def open_file_dialog(mut self) -> None:
        var init_dir = self.project.root
        if init_dir.byte_length() == 0 and self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
            init_dir = dir_name(self.tabs[self.active].path)
        var buf = List[Byte](length=4096, fill=0)
        var p = host.dialog_open_file(self._tr("Open File"), init_dir, buf)
        if p.byte_length() > 0:
            self.open_path(p)

    def open_folder_dialog(mut self, ask_window: Bool = True) -> None:
        var buf = List[Byte](length=4096, fill=0)
        var p = host.dialog_pick_folder(self._tr("Open Project Folder"), self.project.root, buf)
        if p.byte_length() > 0:
            self._request_open_project(p, ask_window)

    def close_tab(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.tabs):
            return
        if self.tabs[idx].dirty:
            var r = host.confirm(
                self._tr("Unsaved changes"),
                self._tr("Save changes to \"") + self.tabs[idx].name + self._tr("\" before closing?"),
            )
            if r < 0:
                return
            if r == 1:
                if self.active != idx:
                    self.activate(idx)
                if self.tabs[idx].untitled or self.tabs[idx].path.byte_length() == 0:
                    if not self.save_as_active():
                        return
                else:
                    if not self.save_active():
                        return
        if idx == self.active and self.find_open:
            self._find_close_bar()
        # On closing one pane, keep the other visible even when the tab strip
        # order changed (pinning, dragging, or opening a file in the other pane).
        var retain = -1
        if self.split_on and (idx == self.active or idx == self._other_tab()):
            if idx == self.active and idx != self._other_tab():
                retain = self._other_tab()
                if retain > idx:
                    retain -= 1
            self._unsplit()
        if self.tabs[idx].editor_id != 0:
            host.sci_release(self.tabs[idx].editor_id)
        var closed_key = self._tab_todo_key(idx)
        var closed_path = self.tabs[idx].path
        var closed_was_untitled = self.tabs[idx].path.byte_length() == 0
        var closed_was_dirty = self.tabs[idx].dirty
        if closed_path.byte_length() > 0 and host.fs_exists(closed_path):
            self.closed_tabs.append(closed_path)
            if len(self.closed_tabs) > 25:
                var trim_c = List[String]()
                for ck in range(1, len(self.closed_tabs)):
                    trim_c.append(self.closed_tabs[ck])
                self.closed_tabs = trim_c^
        var prev_act = self.active
        var closing_active = (idx == prev_act)
        var nt = List[Tab]()
        for k in range(len(self.tabs)):
            if k != idx:
                nt.append(self.tabs[k].copy())
        self.tabs = nt^
        if closed_was_untitled:
            self._sync_tab_todos_in_memory(closed_key, "")
        elif closed_was_dirty and host.fs_exists(closed_key):
            var disk = host.fs_read(closed_key)
            self._sync_tab_todos_in_memory(closed_key, disk)
            if ext_lower(closed_path) == ".mojo":
                _ = self.usage.update(closed_path, disk)

        if not closing_active and prev_act >= 0:
            # Active tab was NOT closed: keep its live Scintilla buffer and undo stack untouched!
            self.active = prev_act - 1 if idx < prev_act else prev_act
            if closed_was_dirty:
                self._refresh_code_vision(scintilla.get_text())
            self._update_title()
            self._save_session_state()
            self.dirty = True
            return
        self.active = -1
        if len(self.tabs) == 0:
            self.live.close()
            self.live = LiveCheck()
            if self.sci_visible:
                host.sci_show(False)
                self.sci_visible = False
            if self.split_visible:
                host.sci_split_show(False)
                self.split_visible = False
            if self.minimap_visible:
                host.sci_minimap_show(False)
                self.minimap_visible = False
            self.want_sci_focus = False
            self._update_title()
            self._save_session_state()
            if self.project.root.byte_length() == 0:
                self._show_welcome()
            self.dirty = True
            return
        var na = retain if retain >= 0 else idx
        if na >= len(self.tabs):
            na = len(self.tabs) - 1
        self.activate(na)
        self._update_title()
        self._save_session_state()
        self.dirty = True

    def _autosave_recovery(mut self) -> None:
        var now = host.time_ms()
        if now - self.recovery_ms < 3000:
            return
        self.recovery_ms = now
        var bufs = List[String]()
        var paths = List[String]()
        for k in range(len(self.tabs)):
            if self.tabs[k].dirty:
                var text = self.tabs[k].text
                if k == self.active and self.has_tab():
                    text = scintilla.get_text()
                bufs.append(text)
                paths.append(self.tabs[k].path)
        if len(bufs) > 0:
            save_recovery(bufs, paths)
        else:
            clear_recovery()

    def _recover_after_crash(mut self) -> None:
        var rec = load_recovery()
        if len(rec) == 0:
            return
        var restored = 0
        for k in range(len(rec)):
            var item = rec[k]
            var tab = str_find(item, "\t")
            if tab < 0:
                continue
            var path = substr(item, 0, tab)
            var text = substr(item, tab + 1, item.byte_length())
            var idx = -1
            if path.byte_length() > 0 and host.fs_exists(path):
                idx = self._load_file_tab(path)
            if idx < 0:
                var name = "recovered-" + String(k + 1) + ".mojo"
                self.tabs.append(Tab("", name, text, True, 1, 1, 0, 0, True, 0, 0, False, False, 0, 0, "", False))
                idx = len(self.tabs) - 1
            else:
                if self.tabs[idx].editor_id != 0:
                    host.sci_release(self.tabs[idx].editor_id)
                    self.tabs[idx].editor_id = 0
                self.tabs[idx].text = text
                self.tabs[idx].dirty = True
            restored += 1
        if restored > 0:
            self.active = -1
            self.activate(0)
            self.status_msg = self._tr("Recovered ") + String(restored) + self._tr(" unsaved buffer(s)")
            self.dirty = True

    def _restore_session(mut self) -> None:
        var sess = load_session()
        var root = sess.project
        if not host.fs_is_dir(root):
            root = self.settings.last_project
        if host.fs_is_dir(root):
            self._restore_project_workspace(root, False)
            return
        for k in range(len(sess.tabs)):
            if len(self.tabs) >= 24:
                break
            _ = self._load_file_tab(sess.tabs[k])
        if len(self.tabs) > 0:
            var a = clamp_int(sess.active, 0, len(self.tabs) - 1)
            self.active = -1
            self.activate(a)
        self._update_title()

    def _has_cli_targets(self) -> Bool:
        var n = host.arg_count()
        var buf = List[Byte](length=2048, fill=0)
        for i in range(1, n):
            var a = host.arg(i, buf)
            if a.byte_length() == 0 or a.startswith("--"):
                continue
            if host.fs_is_dir(a) or host.fs_exists(a):
                return True
        return False

    def _open_cli(mut self) -> Bool:
        var n = host.arg_count()
        var buf = List[Byte](length=2048, fill=0)
        var opened = 0
        for i in range(1, n):
            var a = host.arg(i, buf)
            if a.byte_length() == 0 or a.startswith("--"):
                continue
            if host.fs_is_dir(a):
                _ = self._switch_project(a, True)
                opened += 1
            elif host.fs_exists(a):
                self.open_path(a)
                opened += 1
        if opened > 0:
            self.dirty = True
            return True
        return False

    # ------------------------------------------------------------------ jobs

    def _sync_breakpoints(mut self):
        self.debug.save()
        if self.job.kind == JOB_DEBUG and self.job_active():
            host.debug_points(self.debug.specs())
        elif not self.job_active():
            self.debug.message = ""
        self._redraw_debug_marks()

    def _bp_pick(mut self, index: Int, focus: Int = 0):
        self.bp_index = min(len(self.bp_draft) - 1, max(0, index))
        self.field_focus = focus
        self.bp_replace = False
        self.bp_error = ""
        var visible = max(1, (self.popup_h - 138) // 32)
        self.bp_scroll = max(0, min(self.bp_index, max(self.bp_scroll, self.bp_index - visible + 1)))

    def _bp_target(mut self, line: Int, create: Bool):
        if self.has_tab():
            var path = self.tabs[self.active].path.copy()
            var ln = line if line > 0 else scintilla.line_from_position(scintilla.get_pos()) + 1
            var index = debugger.find_point(self.bp_draft, path, ln)
            if index < 0 and create and ext_lower(path) == ".mojo":
                index = len(self.bp_draft)
                self.bp_draft.append(debugger.point(path, ln))
            self._bp_pick(index, 31 if create and index >= 0 else 0)
        else:
            self._bp_pick(0)

    def _open_breakpoints(mut self, line: Int = 0, create: Bool = False):
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_kind = POPUP_BREAKPOINTS
        self.popup_hot = -1
        self.popup_w = clamp_int(self.w - 60, 610, 786)
        self.popup_h = clamp_int(self.h - 90, 408, 480)
        self.popup_x = max(8, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 6, (self.h - self.popup_h) // 3)
        self.bp_draft = self.debug.points.copy()
        self.bp_scroll = 0
        self._bp_target(line, create)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _bp_action(mut self, action: Int, arg: Int):
        if self.popup_kind != POPUP_BREAKPOINTS:
            return
        var i = self.bp_index
        self.bp_error = ""
        self.bp_replace = False
        if action == A_BP_ADD:
            self._bp_target(0, True)
        elif action == A_BP_PICK:
            self._bp_pick(arg)
        elif action == A_BP_SAVE or action == A_BP_JUMP:
            for k in range(len(self.bp_draft)):
                var rule = str_strip(self.bp_draft[k].rule)
                var log = str_strip(self.bp_draft[k].log)
                var bad_rule = rule.byte_length() > 0 and not debugger.valid_expr(rule)
                if bad_rule or (log.byte_length() > 0 and not debugger.valid_expr(log)):
                    self._bp_pick(k, 31 if bad_rule else 32)
                    self.bp_error = self._tr("Invalid expression")
                    self.draw_popup()
                    return
                self.bp_draft[k].rule = rule.copy()
                self.bp_draft[k].log = log.copy()
            self.debug.points = self.bp_draft.copy()
            self.close_popup()
            self._sync_breakpoints()
            if action == A_BP_JUMP and i >= 0 and i < len(self.debug.points):
                var bp = self.debug.points[i].copy()
                if host.fs_exists(bp.path):
                    self.open_path(bp.path)
                    host.sci_goto(bp.line - 1, 0)
                    self._poll_caret()
                else:
                    self.status_msg = self._tr("Cannot open ") + bp.path
            return
        elif i >= 0 and i < len(self.bp_draft):
            if action == A_BP_ENABLED and arg >= 0 and arg < len(self.bp_draft):
                self.bp_draft[arg].enabled = not self.bp_draft[arg].enabled
                self._bp_pick(arg)
            elif action == A_BP_SUSPEND:
                self.bp_draft[i].suspend = not self.bp_draft[i].suspend
                self.field_focus = 0
            elif action == A_BP_TEMP:
                self.bp_draft[i].temporary = not self.bp_draft[i].temporary
                self.field_focus = 0
            elif action == A_BP_CONDITION:
                self.field_focus = 31
            elif action == A_BP_LOG:
                self.field_focus = 32
            elif action == A_BP_REMOVE:
                _ = self.bp_draft.pop(i)
                self._bp_pick(i)
        self.draw_popup()

    def _bp_text(mut self, addition: String, back: Bool = False):
        var i = self.bp_index
        if i < 0 or i >= len(self.bp_draft) or (self.field_focus != 31 and self.field_focus != 32):
            return
        var old = self.bp_draft[i].rule if self.field_focus == 31 else self.bp_draft[i].log
        if self.bp_replace:
            old = ""
        var value = utf8_pop(old) if back else old + addition
        if value.byte_length() <= 128:
            if self.field_focus == 31:
                self.bp_draft[i].rule = value.copy()
            else:
                self.bp_draft[i].log = value.copy()
            self.bp_error = ""
            self.bp_replace = False
        else:
            self.bp_error = self._tr("Invalid expression")
        self.draw_popup()

    def _bp_key(mut self, vk: Int, mods: Int):
        var ctrl = (mods & host.MOD_CTRL) != 0
        if vk == host.VK_ESCAPE:
            self.close_popup()
        elif vk == host.VK_RETURN:
            self._bp_action(A_BP_SAVE, 0)
        elif vk == host.VK_INSERT and (mods & host.MOD_ALT) != 0:
            self._bp_action(A_BP_ADD, 0)
        elif vk == host.VK_UP or vk == host.VK_DOWN:
            self._bp_action(A_BP_PICK, self.bp_index + (1 if vk == host.VK_DOWN else -1))
        elif vk == host.VK_TAB:
            self._bp_action(A_BP_LOG if self.field_focus == 31 else A_BP_CONDITION, 0)
        elif self.field_focus == 31 or self.field_focus == 32:
            if ctrl and vk == 65:
                self.bp_replace = True
                self.draw_popup()
            elif ctrl and vk == 86:
                self._bp_text(_clipboard_single_line())
            elif vk == host.VK_BACK or (vk == host.VK_DELETE and self.bp_replace):
                self._bp_text("", True)
        elif vk == host.VK_DELETE:
            self._bp_action(A_BP_REMOVE, 0)
        elif vk == host.VK_SPACE:
            self._bp_action(A_BP_ENABLED, self.bp_index)

    def _follow_breakpoints(mut self):
        # Scintilla moves markers with the edited document, including undo.
        # A running program still refers to its original compiled source.
        if self.job_active() and (self.job.kind == JOB_DEBUG or self.job.kind == JOB_DEBUG_BUILD):
            return
        var changed = False
        for i in range(len(self.debug.points)):
            var marker = self.debug.points[i].marker
            if marker < 0 or not path_eq(self.debug.points[i].path, self.tabs[self.active].path):
                continue
            var line = host.sci_send(scintilla.SCI_MARKERLINEFROMHANDLE, marker, 0) + 1
            if line > 0 and line != self.debug.points[i].line:
                self.debug.points[i].line = line
                changed = True
        if changed:
            self.debug.save()

    def _debug_marks(mut self, path: String):
        _ = host.sci_send(scintilla.SCI_MARKERDELETEALL, scintilla.MARK_BREAK, 0)
        _ = host.sci_send(scintilla.SCI_MARKERDELETEALL, scintilla.MARK_PAUSED, 0)
        _ = host.sci_send(scintilla.SCI_MARKERDELETEALL, scintilla.MARK_INSTRUCTION, 0)
        _ = host.sci_send(scintilla.SCI_MARKERDELETEALL, scintilla.MARK_MUTED, 0)
        _ = host.sci_send(scintilla.SCI_MARKERDELETEALL, scintilla.MARK_LOG, 0)
        _ = host.sci_send(scintilla.SCI_MARKERDELETEALL, scintilla.MARK_RULE, 0)
        for i in range(len(self.debug.points)):
            var bp = self.debug.points[i].copy()
            if path_eq(path, bp.path):
                var mark = scintilla.MARK_BREAK
                if self.debug.muted or not bp.enabled:
                    mark = scintilla.MARK_MUTED
                elif not bp.suspend:
                    mark = scintilla.MARK_LOG
                elif bp.rule.byte_length() > 0:
                    mark = scintilla.MARK_RULE
                self.debug.points[i].marker = host.sci_send(scintilla.SCI_MARKERADD, bp.line - 1, mark)
        if self.debug.paused:
            var f = self.debug.frames[self.debug.selected]
            if f.line > 0 and (path_eq(path, f.path) or host.fs_same_path(path, f.path)):
                _ = host.sci_send(scintilla.SCI_MARKERADD, f.line - 1, scintilla.MARK_PAUSED)
                _ = host.sci_send(scintilla.SCI_MARKERADD, f.line - 1, scintilla.MARK_INSTRUCTION)

    def _redraw_debug_marks(mut self):
        host.sci_target(0)
        if self.has_tab():
            self._debug_marks(self.tabs[self.active].path.copy())
            var other = self._other_tab()
            if other >= 0 and other != self.active:
                host.sci_target(1)
                self._debug_marks(self.tabs[other].path.copy())
                host.sci_target(0)
        self.dirty = True

    def _toggle_breakpoint(mut self, line: Int, logging: Bool = False):
        if not self.has_tab() or line <= 0:
            return
        var path = self.tabs[self.active].path.copy()
        if ext_lower(path) != ".mojo":
            self.status_msg = self._tr("Open a Mojo file")
            self.dirty = True
            return
        var expr = ""
        if logging:
            var a = scintilla.get_sel_start()
            var b = scintilla.get_sel_end()
            if b > a and b - a <= 128:
                expr = str_strip(substr(scintilla.get_text(), a, b))
        self.debug.toggle_point(path, line, logging, expr)
        self._sync_breakpoints()

    def _toggle_watch(mut self):
        if not self.has_tab():
            return
        var a = scintilla.get_sel_start()
        var b = scintilla.get_sel_end()
        var text = scintilla.get_text()
        var expr = substr(text, a, b) if b > a else word_at(text, a)
        self.debug.toggle_watch(expr)
        self._show_debug_panel()

    def _show_debug_panel(mut self):
        self.panel_open = True
        self.bottom_tab = BOT_DEBUG
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_DEBUG
        self.dirty = True

    def _start_debug(mut self):
        if self.job_active():
            return
        if not self._check_sdk() or not self._ensure_saved():
            return
        self._show_debug_panel()
        var path = self.tabs[self.active].path.copy()
        if ext_lower(path) != ".mojo":
            self.debug.message = self._tr("Open a Mojo file")
            return
        var temp = host.fs_temp_dir()
        var stamp = substr(host.history_stamp(), 0, 31)
        var folder = join(temp, "mojojo-debug-" + stamp)
        if temp.byte_length() == 0 or stamp.byte_length() == 0 or not host.debug_mkdir(folder):
            self.debug.message = self._tr("Debugger unavailable")
            return
        self.debug.folder = folder.copy()
        self.debug.cancelled = False
        self.debug.reset_frame()
        self.debug.message = self._tr("Building for debug…")
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        var cmd = debug_build_command(self.sdk.mojo_cmd, path, join(folder, "mojojo_debug.exe"))
        self.live.close()
        self._reset_test_history_view()
        self.job = start_job(JOB_DEBUG_BUILD, self._tr("Debug") + " " + file_name(path), cmd, cwd)
        self.animating = self.job_active()
        host.set_animating(self.animating)
        if self.job.done:
            self._debug_built()

    def _close_debug(mut self):
        if self.job.kind != JOB_DEBUG and self.job.kind != JOB_DEBUG_BUILD:
            return
        if self.job_active() and self.job.id > 0:
            kill_job(self.job)
            host.proc_close(self.job.id)
        host.debug_close()
        self.debug.cleanup()
        self.debug.reset_frame()
        self.debug.message = ""
        self.job = empty_job()
        self.animating = False
        host.set_animating(False)

    def _debug_built(mut self):
        self.dirty = True
        if self.debug.cancelled:
            self.debug.message = self._tr("Stopped")
        elif self.job.exit_code != 0:
            self.debug.message = self._tr("Build failed")
            self.diags = parse_diagnostics(self.job.output, self.job.cwd)
            self._apply_diag_marks()
            self._show_run_panel()
        else:
            var exe = join(self.debug.folder, "mojojo_debug.exe")
            if copy_runtime_dlls(self.sdk.native_dir, self.debug.folder) == 0:
                _ = copy_runtime_dlls(host.get_exe_dir(), self.debug.folder)
            if host.debug_start(exe + "\n" + self.job.cwd + "\n" + self.debug.specs()):
                self.job.kind = JOB_DEBUG
                self.job.output = ""
                self.job.cmdline = exe.copy()
                self.output_stick = True
                self.output_scroll = 0
                self.job.running = True
                self.job.done = False
                self.debug.message = self._tr("Running…")
                return
            self.debug.message = self._tr("Debugger unavailable")
        self.debug.cleanup()
        self.status_msg = self.debug.message.copy()
        self.animating = False
        host.set_animating(False)

    def _debug_command(mut self, op: Int, frame: Int = 0):
        if self.job.kind != JOB_DEBUG or not self.job_active() or not self.debug.paused or self.debug.cancelled:
            return
        host.debug_command(op, frame)
        self.debug.paused = False
        self.debug.message = self._tr("Running…")
        self._redraw_debug_marks()

    def _poll_debug(mut self):
        var text = host.debug_poll(self.debug.buffer)
        var chunk = host.debug_output(self.debug.buffer)
        if chunk.byte_length() > 0:
            self.job.output += chunk
            trim_console(self.job)
            self.dirty = True
        if text.byte_length() == 0 or text == "R":
            return
        self.dirty = True
        if text.startswith("P\t"):
            if self.debug.cancelled:
                return
            self.debug.snapshot(text)
            if self.debug.paused:
                var decision = self.debug.on_hit()
                if decision[2]:
                    if self.popup_kind == POPUP_BREAKPOINTS:
                        self.close_popup()
                    self._sync_breakpoints()
                if decision[1].byte_length() > 0:
                    if decision[1] == "?":
                        self.job.output += self._tr("Cannot evaluate breakpoint condition") + "\n"
                    else:
                        self.job.output += decision[1]
                    trim_console(self.job)
                if not decision[0]:
                    self.debug.paused = False
                    host.debug_command(debugger.RESUME)
                    return
                var f = self.debug.frames[self.debug.selected].copy()
                self.debug.frame_scroll = max(0, self.debug.selected - 2)
                self.debug.message = self._tr("Paused") + "   " + file_name(f.path) + ":" + String(f.line)
                if decision[1] == "?":
                    self.debug.message = self._tr("Cannot evaluate breakpoint condition")
                if f.line > 0 and ext_lower(f.path) == ".mojo" and host.fs_exists(f.path):
                    for t in self.tabs:
                        if host.fs_same_path(t.path, f.path):
                            f.path = t.path.copy()
                            break
                    self.open_path(f.path)
                    host.sci_goto(f.line - 1, 0)
                    self._poll_caret()
                self._show_debug_panel()
                self._redraw_debug_marks()
                return
        host.debug_close()
        self.debug.reset_frame()
        self.debug.cleanup()
        self.job.running = False
        self.job.done = True
        self.job.exit_code = -1
        if text.startswith("D\t"):
            var code = substr(text, 2, text.byte_length())
            self.debug.message = self._tr("Exit code ") + code
            try:
                self.job.exit_code = Int(code)
            except:
                pass
        elif text == "S":
            self.debug.message = self._tr("Stopped")
        elif text == "B":
            self.debug.message = self._tr("No executable breakpoints")
        else:
            self.debug.message = self._tr("Debugger unavailable") + "  " + text
        self.status_msg = self.debug.message.copy()
        self.animating = False
        host.set_animating(False)
        self._redraw_debug_marks()

    def _on_job_finished(mut self) -> None:
        var kind = self.job.kind
        var code = self.job.exit_code
        if kind == JOB_DEBUG_BUILD:
            self._debug_built()
            return
        if kind == JOB_BUILD:
            if code == 0:
                self.last_exe = self.pending_exe
                var copied = copy_runtime_dlls(self.sdk.native_dir, dir_name(self.last_exe))
                self.job.output += (
                    self._tr("\n[moJoJo] Build succeeded -> ") + self.last_exe
                    + self._tr(" (runtime DLLs copied: ") + String(copied) + ")\n"
                )
                self.status_msg = self._tr("Build succeeded: ") + file_name(self.last_exe)
                self._push_notif(self._tr("Build succeeded"), file_name(self.last_exe), 1, True)
            else:
                self.job.output += self._tr("\n[moJoJo] Build failed (exit code ") + String(code) + ")\n"
                self.status_msg = self._tr("Build failed")
                var jlbl_b = self.job.label
                self._push_notif(self._tr("Build failed"), jlbl_b, 3, True)
            if self.live.due == 0:
                self.diags = parse_diagnostics(self.job.output, self.job.cwd)
                self._apply_diag_marks()
            self.output_stick = True
        elif kind == JOB_TEST:
            self._record_test()
            return
        elif kind == JOB_RUN_FILE:
            self.job.output += self._tr("\n[moJoJo] Process exited with code ") + String(code) + "\n"
            var run_diags = parse_diagnostics(self.job.output, self.job.cwd)
            var errs = count_errors(run_diags)
            if self.live.due == 0:
                self.diags = run_diags^
                self._apply_diag_marks()
            self.status_msg = (
                self._tr("Run failed with ") + String(errs) + self._tr(" error(s)") if errs > 0 else self._tr("Process exited (") + String(code) + ")"
            )
            self.output_stick = True
        elif kind == JOB_RUN_EXE:
            self.job.output += self._tr("\n[moJoJo] Built executable exited with code ") + String(code) + "\n"
            self.status_msg = self._tr("Built executable exited (") + String(code) + ")"
            self.output_stick = True
        elif kind == JOB_CLONE:
            self.clone_busy = False
            if code == 0 and host.fs_is_dir(self.clone_target):
                var target = self.clone_target
                self.close_popup()
                self._set_project(target)
                self.status_msg = self._tr("Cloned ") + file_name(target)
            else:
                self.clone_msg = self._tr("git clone failed (exit code ") + String(code) + ")"
                self.status_msg = self._tr("Clone failed")
                if self.popup_kind == POPUP_CLONE:
                    self.draw_popup()
        elif kind == JOB_EMIT:
            if code == 0 and host.fs_exists(self.emit_path):
                self.emit_text = host.fs_read(self.emit_path)
                self.emit_status = (self._tr("Assembly") if self.emit_is_asm else "LLVM IR") + self._tr(" ready — ") + String(len(split_lines(self.emit_text))) + self._tr(" lines")
                self.status_msg = self.emit_status
            else:
                self.emit_text = strip_ansi(self.job.output)
                self.emit_status = self._tr("Emit failed (exit code ") + String(code) + ")"
                self.status_msg = self.emit_status
        elif kind == JOB_INSTALL_SDK:
            self.sdk = detect_sdk(self.settings.sdk_path)
            if code == 0 and self.sdk.found:
                self.edit_sdk = self.sdk.mojo_cmd
                self.job.output += self._tr("\n[moJoJo] Mojo SDK installed and detected: ") + self.sdk.mojo_cmd + "\n"
                self.status_msg = self._tr("Mojo SDK installed and ready!")
            elif code == 0:
                self.job.output += self._tr("\n[moJoJo] Installer finished. Click Auto-detect in Settings if needed.\n")
                self.status_msg = self._tr("Mojo installer finished")
            else:
                self.job.output += self._tr("\n[moJoJo] Mojo installer exited with code ") + String(code) + "\n"
                self.status_msg = self._tr("Mojo SDK install needs attention (see Run panel)")
            self.output_stick = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif kind == JOB_GIT_OP:
            if code == 0:
                self.job.output += "\n[moJoJo] " + self.job.label + self._tr(" succeeded.\n")
                self.status_msg = self.job.label + self._tr(" succeeded")
                var jlbl_g1 = self.job.label
                self._push_notif(jlbl_g1, self._tr("Completed successfully"), 1, True)
            else:
                self.job.output += "\n[moJoJo] " + self.job.label + self._tr(" failed (exit code ") + String(code) + ")\n"
                self.status_msg = self.job.label + self._tr(" failed (see Run panel)")
                var jlbl_g2 = self.job.label
                self._push_notif(jlbl_g2, self._tr("Failed (exit code ") + String(code) + ")", 3, True)
            self.output_stick = True
            self._refresh_git_now()
        self.animating = False
        host.set_animating(False)
        self.dirty = True

    def _stop_job(mut self) -> None:
        if not self.job_active():
            self.status_msg = self._tr("Nothing is running")
            self.dirty = True
            return
        if self.job.kind == JOB_DEBUG:
            self.debug.cancelled = True
            host.debug_command(debugger.STOP)
            return
        if self.job.kind == JOB_DEBUG_BUILD:
            self.debug.cancelled = True
        if self.job.kind == JOB_TEST:
            self.tests.stopped = True
            if self.job.id == 0:
                self._complete_tests()
                return
        kill_job(self.job)
        self.job.output += self._tr("\n[moJoJo] Stopped by user\n")
        self.status_msg = self._tr("Stopped")
        self.dirty = True

    def _ensure_saved(mut self) -> Bool:
        if not self.has_tab():
            self.status_msg = self._tr("Open a file first")
            self.panel_open = True
            self.bottom_tab = BOT_RUN
            self.dirty = True
            return False
        if self.tabs[self.active].path.byte_length() == 0:
            if not self.save_as_active(True):
                return False
        elif self.tabs[self.active].dirty:
            if not self.save_active(True):
                return False
        return True

    def _start_git_op(mut self, label: String, args: String) -> None:
        if self.project.root.byte_length() == 0:
            self.status_msg = self._tr("No project open")
            self.dirty = True
            return
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        var gexe = git_exe_path()
        if gexe.byte_length() == 0:
            self.status_msg = self._tr("git.exe not found in PATH")
            self.dirty = True
            return
        var cwd = self.git.repo_root if self.git.repo_root.byte_length() > 0 else self.project.root
        self.job = start_job_direct(JOB_GIT_OP, label, gexe, args, cwd)
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = label + "..."
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def _start_install_mojo(mut self) -> None:
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        if self.popup_kind > 0:
            self.close_popup()
        if self.welcome_on:
            self._hide_welcome()
        var exe_dir = host.get_exe_dir()
        var s1 = join(exe_dir, "install_mojo.ps1")
        var s2 = join(join(exe_dir, "scripts"), "install_mojo.ps1")
        var s3 = join(self.project.root, "scripts\\install_mojo.ps1") if self.project.root.byte_length() > 0 else ""
        var s4 = "scripts\\install_mojo.ps1"
        var script = ""
        if host.fs_exists(s1):
            script = s1
        elif host.fs_exists(s2):
            script = s2
        elif s3.byte_length() > 0 and host.fs_exists(s3):
            script = s3
        elif host.fs_exists(s4):
            script = s4
        var cwd = self.project.root if self.project.root.byte_length() > 0 else host.fs_config_dir()
        self.job = start_job(JOB_INSTALL_SDK, self._tr("Installing Mojo SDK"), install_sdk_command(script), cwd)
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = self._tr("Installing Mojo SDK... (see Run panel)")
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def _check_sdk(mut self) -> Bool:
        if self.sdk.found and self.sdk.mojo_cmd.byte_length() > 0:
            return True
        self.status_msg = self._tr("Mojo SDK not found")
        var r = host.confirm(
            self._tr("Mojo SDK not found"),
            self._tr("Mojo was not found on this PC.\n\nYes = Install Mojo SDK automatically now\nNo = Configure existing SDK path in Settings\nCancel = Dismiss"),
        )
        if r == 1:
            self._start_install_mojo()
        elif r == 0:
            self._open_sdk_setup()
        return False

    def _show_run_panel(mut self) -> None:
        self.panel_open = True
        self.bottom_tab = BOT_RUN
        self.output_stick = True
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_RUN

    def run_current(mut self) -> None:
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        if not self._check_sdk() or not self._ensure_saved():
            return
        var path = self.tabs[self.active].path
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        if cwd.byte_length() == 0:
            cwd = host.fs_config_dir()
        self.live.close()
        self.job = start_job(JOB_RUN_FILE, self._tr("Running ") + file_name(path), run_file_command(self.sdk.mojo_cmd, path, self.settings.config != 0), cwd)
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = self._tr("Running ") + file_name(path)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def build_current(mut self) -> None:
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        if not self._check_sdk() or not self._ensure_saved():
            return
        var path = self.tabs[self.active].path
        var out_dir = join(self.project.root, "build") if self.project.root.byte_length() > 0 else join(dir_name(path), "build")
        var exe = join(out_dir, stem(file_name(path)) + ".exe")
        _ = host.fs_mkdirs(out_dir)
        var release = self.settings.config != 0
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        if cwd.byte_length() == 0:
            cwd = out_dir
        self.pending_exe = exe
        self.live.close()
        self.job = start_job(JOB_BUILD, self._tr("Building ") + file_name(path), build_command(self.sdk.mojo_cmd, path, exe, release), cwd)
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = self._tr("Building ") + file_name(path) + " (" + config_label(self.settings.config) + ")"
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def run_built(mut self) -> None:
        if self.job_active():
            self.status_msg = self._tr("A process is already running (F9 to stop)")
            self.dirty = True
            return
        var exe = self.last_exe
        if exe.byte_length() == 0 or not host.fs_exists(exe):
            self.status_msg = self._tr("No built executable yet — press Ctrl+F9 first")
            self.dirty = True
            return
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(exe)
        self.job = start_job(JOB_RUN_EXE, self._tr("Run ") + file_name(exe), "chcp 65001>nul & " + quote(exe), cwd)
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = self._tr("Running ") + file_name(exe)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    # --------------------------------------------------------------- popups

    def _filter_fonts(mut self, reveal: Bool = False) -> None:
        if len(self.font_names) == 0:
            self.font_names = split_lines(host.font_names())
        var q = str_strip(self.font_search).lower()
        self.font_matches = List[Int]()
        self.font_scroll = 0
        for i in range(len(self.font_names)):
            if self.font_names[i].byte_length() == 0:
                continue
            if q.byte_length() > 0 and str_find(self.font_names[i].lower(), q) < 0:
                continue
            if reveal and self.font_names[i] == self.edit_font:
                self.font_scroll = max(0, len(self.font_matches) - 1)
            self.font_matches.append(i)

    def open_settings_dialog(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.plugins = discover_plugins(self.project.root)
        self.edit_sdk = self.settings.sdk_path
        self.edit_font = self.settings.editor_font
        self.edit_size = self.settings.font_size
        self.edit_raw_output = self.settings.raw_output
        self.font_search = ""
        if self.settings_cat == 3:
            self._filter_fonts(True)
        self.edit_accent = self.settings.accent
        self.settings_search = ""
        self.key_draft = self.keymap.copy()
        self.key_filter = ""
        self.key_exact = 0
        self.key_row = 0
        self.key_capture = False
        self.key_error = ""
        self.keymap_scroll = 0
        self.plugin_scroll = 0
        self.field_focus = 5 if self.settings_cat == 1 else 0
        self.popup_hot = -1
        self.popup_kind = POPUP_SETTINGS
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_w = clamp_int(780, 620, max(620, sw - 48))
        self.popup_h = clamp_int(540, 440, max(440, sh - 48))
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
        host.focus_main()
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def open_about(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_hot = -1
        self.popup_kind = POPUP_ABOUT
        self.popup_w = 440
        self.popup_h = 264
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
        host.focus_main()
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def _apply_fields(mut self) -> Bool:
        var changed = False
        if self.popup_kind == POPUP_SETTINGS and self.keymap.serialize() != self.key_draft.serialize():
            if not host.fs_write(join(host.fs_config_dir(), "keymap.cfg"), self.key_draft.serialize()):
                self.settings_cat = 1
                self.key_error = self._tr("Could not save shortcuts")
                self.draw_popup()
                return False
            self.keymap = self.key_draft.copy()
            self.keymap.install()
            self.key_error = ""
            self.status_msg = self._tr("Settings saved")
            self.dirty = True
        var sdk_in = str_strip(self.edit_sdk)
        if sdk_in != self.settings.sdk_path:
            self.settings.sdk_path = sdk_in
            changed = True
        if self.edit_raw_output != self.settings.raw_output:
            self.settings.raw_output = self.edit_raw_output
            self.output_scroll = 0
            self.output_stick = self.edit_raw_output
            changed = True
        if self.settings.font_size != self.edit_size:
            self.settings.font_size = self.edit_size
            changed = True
        var f = str_strip(self.edit_font)
        if f.byte_length() > 0 and f != self.settings.editor_font:
            self.settings.editor_font = f
            changed = True
        var acc = str_strip(self.edit_accent)
        if acc != self.settings.accent:
            if acc.byte_length() == 0 or parse_hex_color(acc) != 0:
                self.settings.accent = acc
                self._apply_theme()
                changed = True
        if changed:
            self.sdk = detect_sdk(self.settings.sdk_path)
            self.reconfigure_editor()
            save_settings(self.settings)
            self.status_msg = self._tr("Settings saved")
            self.dirty = True
        return True

    def close_popup(mut self) -> None:
        if self.popup_kind == 0:
            return
        if self.popup_kind == POPUP_BREAKPOINTS:
            self.bp_draft = List[debugger.Breakpoint]()
            self.field_focus = 0
        if self.popup_kind == POPUP_SETTINGS:
            host.preview_font(self.settings.editor_font)
        if self.popup_kind == POPUP_PALETTE:
            self.palette_symbols = List[Symbol]()
            self.palette_items = List[PaletteItem]()
            self.palette_scan.start("")
        host.popup_hide()
        self.popup_kind = 0
        self.popup_hot = -1
        self.menu_which = -1
        self.pending_open_project = ""
        self.hover_from_mouse = False
        self.hover_in_popup = False
        self.hover_hide_at_ms = 0
        self.popup_items = List[PopupItem]()
        self.popup_hits = List[Hit]()
        if not self.welcome_on and self.sci_visible:
            host.sci_focus()
        else:
            host.focus_main()
        self.dirty = True

    # ----------------------------------------------------------------- menus

    def _menu_items(self, which: Int) -> List[PopupItem]:
        var items = List[PopupItem]()
        var ed = self.has_tab()
        if which == 0:  # File
            items.append(menu_item(self._tr("New File"), "Ctrl+Alt+Insert", A_NEW))
            items.append(menu_item(self._tr("New Scratch File (Mojo)"), "Ctrl+Alt+Shift+Insert", A_SCRATCH_NEW))
            items.append(menu_item(self._tr("Open File..."), "Ctrl+O", A_OPEN_FILE))
            items.append(menu_item(self._tr("Open Folder..."), "", A_OPEN_FOLDER))
            items.append(menu_item(self._tr("Recent Files..."), "Ctrl+E", A_RECENT_FILES))
            items.append(menu_item(self._tr("Clone Repository..."), "", A_START_CLONE))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Save All / Active"), "Ctrl+S", A_SAVE, 0, ed, 0))
            items.append(PopupItem(self._tr("Save As..."), "Ctrl+Shift+S", A_SAVE_AS, 0, ed, 0))
            items.append(PopupItem(self._tr("Reload from Disk"), "", A_RELOAD_DISK, 0, ed, 0))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Settings..."), "Ctrl+Alt+S", A_SETTINGS))
            items.append(menu_item(self._tr("Plugins..."), "", A_OPEN_PLUGINS))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Close Tab"), "Ctrl+F4", A_CLOSE_TAB, 0, ed, 0))
            items.append(menu_item(self._tr("Reopen Closed Tab"), "Ctrl+Shift+T", A_REOPEN_TAB))
            items.append(menu_item(self._tr("Close Project (Welcome)"), "", A_RETURN_WELCOME))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Exit"), "Alt+F4", A_EXIT))
        elif which == 1:  # Edit
            items.append(PopupItem(self._tr("Undo"), "Ctrl+Z", A_UNDO, 0, ed, 0))
            items.append(PopupItem(self._tr("Redo"), "Ctrl+Y", A_REDO, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Cut"), "Ctrl+X", A_CUT, 0, ed, 0))
            items.append(PopupItem(self._tr("Copy"), "Ctrl+C", A_COPY, 0, ed, 0))
            items.append(PopupItem(self._tr("Paste"), "Ctrl+V", A_PASTE, 0, ed, 0))
            items.append(PopupItem(self._tr("Paste from History..."), "Ctrl+Shift+V", A_CLIPBOARD_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Column Selection Mode"), "Alt+Shift+Insert", A_COLUMN_MODE, 0, ed, 1 if ed and column_mode() else 0))
            items.append(PopupItem(self._tr("Select All"), "Ctrl+A", A_SELECT_ALL, 0, ed, 0))
            items.append(PopupItem(self._tr("Extend Selection"), "Ctrl+W", A_EXTEND_SELECTION, 0, ed, 0))
            items.append(PopupItem(self._tr("Shrink Selection"), "Ctrl+Shift+W", A_SHRINK_SELECTION, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Add Carets to Ends of Selected Lines"), "Alt+Shift+G", A_LINE_END_CARETS, 0, ed, 0))
            items.append(PopupItem(self._tr("Add Selection for Next Occurrence"), "Alt+J", A_MC_ADD_NEXT, 0, ed, 0))
            items.append(PopupItem(self._tr("Unselect Occurrence"), "Alt+Shift+J", A_MC_DROP_LAST, 0, ed, 0))
            items.append(PopupItem(self._tr("Select All Occurrences"), "Ctrl+Alt+Shift+J", A_MC_SELECT_ALL, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Find..."), "Ctrl+F", A_FIND_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Replace..."), "Ctrl+R", A_FIND_REPLACE, 0, ed, 0))
            items.append(PopupItem(self._tr("Find in Files..."), "Ctrl+Shift+F", A_FIF_OPEN, 0, True, 0))
            items.append(PopupItem(self._tr("Replace in Files..."), "Ctrl+Shift+R", A_FIF_OPEN, 1, True, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Duplicate Line"), "Ctrl+D", A_DUP_LINE, 0, ed, 0))
            items.append(PopupItem(self._tr("Delete Line"), "Ctrl+Shift+K", A_DEL_LINE, 0, ed, 0))
            items.append(PopupItem(self._tr("Join Lines"), "Ctrl+Shift+J", A_JOIN_LINES, 0, ed, 0))
            items.append(PopupItem(self._tr("Toggle Case"), "Ctrl+Shift+U", A_TOGGLE_CASE, 0, ed, 0))
            items.append(PopupItem(self._tr("Sort Lines"), "", A_SORT_LINES, 0, ed, 0))
        elif which == 2:  # View
            items.append(menu_item(self._tr("Recent Files..."), "Ctrl+E", A_RECENT_FILES))
            items.append(PopupItem(self._tr("Quick Definition"), "Ctrl+Shift+I", A_QUICK_DEF_OPEN, 0, ed, 0))
            items.append(menu_item(self._tr("Notifications"), "", A_NOTIF_OPEN))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Hide Main Menu Bar") if self.menu_strip_open else self._tr("Show Main Menu Bar"), "", A_TOGGLE_MENU_BAR))
            items.append(menu_item(self._tr("Hide / Restore All Tool Windows"), "Ctrl+Shift+F12", A_HIDE_ALL_TOOLS))
            items.append(menu_item(self._tr("Hide Active Tool Window"), "Shift+Esc", A_HIDE_ACTIVE_TOOL))
            items.append(menu_item(self._tr("Hide Project Sidebar") if self.sidebar_open else self._tr("Show Project Sidebar"), "", A_TOGGLE_SIDEBAR))
            items.append(menu_item(self._tr("Hide Bottom Tool Window") if self.panel_open else self._tr("Show Bottom Tool Window"), "Ctrl+J", A_TOGGLE_PANEL))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Split Right"), "", A_SPLIT_RIGHT, -1, ed, 0))
            items.append(PopupItem(self._tr("Split Down"), "", A_SPLIT_DOWN, -1, ed, 0))
            if self.split_on:
                items.append(menu_item(self._tr("Go to Next Splitter"), "", A_FOCUS_PANE))
                items.append(menu_item(self._tr("Unsplit"), "", A_UNSPLIT))
            items.append(menu_item(self._tr("Soft-Wrap Lines"), "", A_TOGGLE_WRAP))
            items.append(menu_item(self._tr("Show Whitespaces"), "", A_TOGGLE_WS))
            items.append(menu_item(self._tr("Hide Minimap") if self.minimap_on else self._tr("Show Minimap"), "", A_TOGGLE_MINIMAP))
            items.append(menu_item(self._tr("Hide Breadcrumbs") if self.settings.breadcrumbs else self._tr("Show Breadcrumbs"), "", A_TOGGLE_BREADCRUMB))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Switch Theme (Dark / Light)"), "", A_TOGGLE_THEME))
            items.append(menu_item(self._tr("Increase Font Size"), "Ctrl+=", A_FONT_UP))
            items.append(menu_item(self._tr("Decrease Font Size"), "Ctrl+-", A_FONT_DOWN))
            items.append(menu_item(self._tr("Reset Font Size"), "Ctrl+0", A_FONT_RESET))
        elif which == 3:  # Navigate
            items.append(menu_item(self._tr("Search Everywhere..."), "Shift+Shift", A_PALETTE_OPEN))
            items.append(PopupItem(self._tr("Go to Type"), "Ctrl+N", A_PALETTE_OPEN, SEARCH_TYPES, True, 0))
            items.append(PopupItem(self._tr("Go to File"), "Ctrl+Shift+N", A_PALETTE_OPEN, SEARCH_FILES, True, 0))
            items.append(PopupItem(self._tr("Go to Symbol"), "Ctrl+Alt+Shift+N", A_PALETTE_OPEN, SEARCH_SYMBOLS, True, 0))
            items.append(PopupItem(self._tr("Find Action"), "Ctrl+Shift+A", A_PALETTE_OPEN, SEARCH_ACTIONS, True, 0))
            items.append(menu_item(self._tr("Recent Files..."), "Ctrl+E", A_RECENT_FILES))
            items.append(PopupItem(self._tr("File Structure Popup..."), "Ctrl+F12", A_STRUCT_POPUP, 0, ed, 0))
            items.append(PopupItem(self._tr("Go to Line..."), "Ctrl+G", A_GOTO_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Select Opened File in Project"), "", A_TREE_LOCATE, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Back"), "Ctrl+Alt+Left", A_NAV_BACK, 0, len(self.nav_back) > 0, 0))
            items.append(PopupItem(self._tr("Forward"), "Ctrl+Alt+Right", A_NAV_FORWARD, 0, len(self.nav_fwd) > 0, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Declaration or Usages"), "Ctrl+B", A_GOTO_DEF, 0, ed, 0))
            items.append(PopupItem(self._tr("Find Usages"), "Alt+F7", A_FIND_USAGES, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Toggle Bookmark"), "F11", A_BOOKMARK_TOGGLE, 0, ed, 0))
            items.append(PopupItem(self._tr("Show Bookmarks..."), "Shift+F11", A_BOOKMARK_POPUP, 0, True, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Next Problem / Error"), "", A_NEXT_DIAG, 0, ed, 0))
            items.append(PopupItem(self._tr("Previous Problem / Error"), "", A_PREV_DIAG, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("File Structure Sidebar"), "", A_LEFT_TAB, LEFT_STRUCTURE, True, 0))
            items.append(PopupItem(self._tr("TODO Tool Window"), "", A_PANEL_TAB, BOT_TODO, True, 0))
        elif which == 4:  # Code
            items.append(PopupItem(self._tr("Generate..."), "Alt+Insert", A_GENERATE_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Surround With..."), "Ctrl+Alt+T", A_SURROUND_OPEN, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Code Completion"), "Ctrl+Space", A_COMPLETE_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Parameter Info"), "Ctrl+P", A_PARAM_INFO, 0, ed, 0))
            items.append(PopupItem(self._tr("Quick Documentation"), "Ctrl+Q", A_HOVER_DOC, 0, ed, 0))
            items.append(PopupItem(self._tr("Show Context Actions"), "Alt+Enter", A_QUICK_FIX, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Reformat Code"), "Ctrl+Alt+L", A_FORMAT_DOC, 0, ed, 0))
            items.append(PopupItem(self._tr("Optimize & Sort Imports"), "Ctrl+Alt+O", A_OPTIMIZE_IMPORTS, 0, ed, 0))
            items.append(PopupItem(self._tr("Comment with Line Comment"), "Ctrl+/", A_COMMENT_LINE, 0, ed, 0))
            items.append(PopupItem(self._tr("Comment with Block Comment"), "Ctrl+Shift+/", A_BLOCK_COMMENT, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Move Line Up"), "Alt+Up", A_MOVE_UP, 0, ed, 0))
            items.append(PopupItem(self._tr("Move Line Down"), "Alt+Down", A_MOVE_DOWN, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Collapse All Folds"), "", A_FOLD_ALL, 0, ed, 0))
            items.append(PopupItem(self._tr("Expand All Folds"), "", A_UNFOLD_ALL, 0, ed, 0))
        elif which == 5:  # Refactor
            items.append(PopupItem(self._tr("Refactor This..."), "Ctrl+Alt+Shift+T", A_REFACTOR_OPEN, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Rename..."), "Shift+F6", A_RENAME_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Extract Variable..."), "Ctrl+Alt+V", A_EXTRACT_VAR, 0, ed, 0))
            items.append(PopupItem(self._tr("Extract Constant (comptime)..."), "Ctrl+Alt+C", A_EXTRACT_COMPTIME, 0, ed, 0))
            items.append(PopupItem(self._tr("Extract Function..."), "Ctrl+Alt+M", A_EXTRACT_FUNC, 0, ed, 0))
            items.append(PopupItem(self._tr("Inline Variable"), "Ctrl+Alt+N", A_INLINE_VAR, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Reformat File"), "Ctrl+Alt+L", A_FORMAT_DOC, 0, ed, 0))
            items.append(PopupItem(self._tr("Find Usages before Refactor"), "Alt+F7", A_FIND_USAGES, 0, ed, 0))
        elif which == 6:  # Run
            items.append(PopupItem(self._tr("Run"), "Shift+F10 / F5", A_RUN, 0, not self.job_active(), 0))
            items.append(PopupItem(self._tr("Debug Current File"), "Shift+F9", A_DEBUG_START, 0, ed and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Toggle Line Breakpoint"), "Ctrl+F8", A_BREAKPOINT, 0, ed, 0))
            items.append(PopupItem(self._tr("Edit Breakpoint"), "", A_BP_EDIT, 0, ed, 0))
            items.append(PopupItem(self._tr("View Breakpoints"), "Ctrl+Shift+F8", A_VIEW_BREAKPOINTS, 0, True, 0))
            items.append(PopupItem(self._tr("Unmute Breakpoints") if self.debug.muted else self._tr("Mute Breakpoints"), "", A_MUTE_BREAKPOINTS, 0, True, 0))
            items.append(PopupItem(self._tr("Resume Program"), "F9", A_DEBUG_RESUME, 0, self.debug.paused, 0))
            items.append(PopupItem(self._tr("Step Over"), "F8", A_STEP_OVER, 0, self.debug.paused, 0))
            items.append(PopupItem(self._tr("Step Into"), "F7", A_STEP_INTO, 0, self.debug.paused, 0))
            items.append(PopupItem(self._tr("Step Out"), "Shift+F8", A_STEP_OUT, 0, self.debug.paused, 0))
            items.append(PopupItem(self._tr("Toggle Watch"), "Alt+F8", A_DEBUG_WATCH, 0, ed, 0))
            items.append(PopupItem(self._tr("Run Mojo Tests"), "", A_RUN_TESTS, 0, ed and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Show Test History"), "", A_TEST_HISTORY, 0, not self.job_active(), 0))
            items.append(PopupItem(self._tr("Run All Project Tests"), "", A_TEST_PROJECT, 0, self.project.root.byte_length() > 0 and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Rerun Failed"), "", A_TEST_FAILED, 0, self.job.kind == JOB_TEST and self.tests.can_retry and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Edit Configurations..."), "", A_RUN_CFG_EDIT, 0, True, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Build Executable"), "Ctrl+F9", A_BUILD, 0, not self.job_active(), 0))
            items.append(PopupItem(self._tr("Run Built Executable"), "F6", A_RUN_EXE, 0, not self.job_active(), 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Emit LLVM IR"), "", A_EMIT_LLVM, 0, ed and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Emit Assembly (ASM)"), "", A_EMIT_ASM, 0, ed and not self.job_active(), 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Stop"), "Ctrl+F2" if self.debug.paused else "Ctrl+F2 / F9", A_STOP, 0, self.job_active(), 0))
        elif which == 7:  # Tools (includes live installed Plugins!)
            items.append(menu_item(self._tr("Plugins (Marketplace & Installed)..."), "", A_OPEN_PLUGINS))
            items.append(menu_item(self._tr("Open Plugins Folder"), "", A_PLUG_OPEN_DIR))
            items.append(menu_item(self._tr("Reload Plugins"), "", A_PLUG_RELOAD))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Open Integrated Terminal"), "", A_TERM_START))
            items.append(menu_item(self._tr("Configure Mojo SDK..."), "", A_EXT_LIBS))
            items.append(menu_item(self._tr("Install Mojo SDK Automatically..."), "", A_INSTALL_MOJO))
            var any_pl = False
            for k in range(len(self.plugins)):
                var pl = self.plugins[k].copy()
                if pl.installed and pl.enabled and pl.action_label.byte_length() > 0:
                    if not any_pl:
                        items.append(menu_sep())
                        items.append(PopupItem(self._tr("Installed Plugins"), "", A_NONE, -1, False, 3))
                        any_pl = True
                    items.append(PopupItem(self._tr(pl.action_label), self._tr(pl.kind), A_PLUG_RUN, k, True, 0))
        elif which == 8:  # Git
            items.append(PopupItem(self._tr("Branches..."), "", A_GIT_POPUP_OPEN, 180, self.git.is_repo, 0))
            items.append(PopupItem(self._tr("Commit..."), "", A_GIT_OPEN_COMMIT, 0, self.git.is_repo, 0))
            items.append(menu_item(self._tr("Open Git Log"), "", A_GIT_WIDGET))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Update Project (Pull)"), "Ctrl+T", A_GIT_PULL, 0, self.git.is_repo, 0))
            items.append(PopupItem(self._tr("Push..."), "", A_GIT_PUSH, 0, self.git.is_repo, 0))
            items.append(PopupItem(self._tr("Fetch"), "", A_GIT_FETCH, 0, self.git.is_repo, 0))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Refresh Git Status"), "", A_GIT_REFRESH))
            items.append(PopupItem(self._tr("Stage All Changes"), "", A_GIT_STAGE_ALL, 0, self.git.is_repo and len(self.git.files) > 0, 0))
            items.append(menu_item(self._tr("Clone Repository..."), "", A_START_CLONE))
        elif which == 9:  # Window
            items.append(PopupItem(self._tr("Split Right"), "", A_SPLIT_RIGHT, -1, ed, 0))
            items.append(PopupItem(self._tr("Split Down"), "", A_SPLIT_DOWN, -1, ed, 0))
            if self.split_on:
                items.append(menu_item(self._tr("Unsplit"), "", A_UNSPLIT))
            items.append(menu_item(self._tr("Toggle Project / Commit Sidebar"), "", A_TOGGLE_SIDEBAR))
            items.append(menu_item(self._tr("Toggle Bottom Tool Window"), "Ctrl+J", A_TOGGLE_PANEL))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Close Active Tab"), "Ctrl+F4", A_CLOSE_TAB))
            items.append(menu_item(self._tr("Return to Welcome Screen"), "", A_RETURN_WELCOME))
        elif which == 20:  # PyCharm Dark Editor Right-Click Context Menu!
            var fname = self.tabs[self.active].name if ed else self._tr("File")
            items.append(PopupItem(self._tr("Show Context Actions"), "Alt+Enter", A_QUICK_FIX, 0, ed, 0))
            items.append(PopupItem(self._tr("Generate..."), "Alt+Insert", A_GENERATE_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Surround With..."), "Ctrl+Alt+T", A_SURROUND_OPEN, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Cut"), "Ctrl+X", A_CUT, 0, ed, 0))
            items.append(PopupItem(self._tr("Copy"), "Ctrl+C", A_COPY, 0, ed, 0))
            items.append(PopupItem(self._tr("Paste"), "Ctrl+V", A_PASTE, 0, ed, 0))
            items.append(PopupItem(self._tr("Paste from History..."), "Ctrl+Shift+V", A_CLIPBOARD_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Column Selection Mode"), "Alt+Shift+Insert", A_COLUMN_MODE, 0, ed, 1 if ed and column_mode() else 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Find Usages"), "Alt+F7", A_FIND_USAGES, 0, ed, 0))
            items.append(PopupItem(self._tr("Go to Declaration"), "Ctrl+B", A_GOTO_DEF, 0, ed, 0))
            items.append(PopupItem(self._tr("Quick Definition"), "Ctrl+Shift+I", A_QUICK_DEF_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Quick Documentation"), "Ctrl+Q", A_HOVER_DOC, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Refactor This..."), "Ctrl+Alt+Shift+T", A_REFACTOR_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Rename..."), "Shift+F6", A_RENAME_OPEN, 0, ed, 0))
            items.append(PopupItem(self._tr("Reformat Code"), "Ctrl+Alt+L", A_FORMAT_DOC, 0, ed, 0))
            items.append(PopupItem(self._tr("Optimize Imports"), "Ctrl+Alt+O", A_OPTIMIZE_IMPORTS, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Run '") + fname + "'", "Shift+F10", A_RUN, 0, not self.job_active(), 0))
            items.append(PopupItem(self._tr("Debug Current File"), "Shift+F9", A_DEBUG_START, 0, ed and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Toggle Line Breakpoint"), "Ctrl+F8", A_BREAKPOINT, 0, ed, 0))
            items.append(PopupItem(self._tr("Edit Breakpoint"), "", A_BP_EDIT, 0, ed, 0))
            items.append(PopupItem(self._tr("Toggle Watch"), "Alt+F8", A_DEBUG_WATCH, 0, ed, 0))
            items.append(PopupItem(self._tr("Run Mojo Tests"), "", A_RUN_TESTS, 0, ed and not self.job_active(), 0))
            items.append(PopupItem(self._tr("Build Executable"), "Ctrl+F9", A_BUILD, 0, not self.job_active(), 0))
            items.append(PopupItem(self._tr("Git: Show Diff"), "", A_GIT_SHOW_DIFF, -1, self.git.is_repo and ed, 0))
        elif which == 21:  # PyCharm Project Tree Right-Click Context Menu!
            var has_row = self.ctx_tree_idx >= 0 and self.ctx_tree_idx < len(self.project.rows)
            items.append(PopupItem(self._tr("New File..."), "", A_TREE_NEW_FILE, self.ctx_tree_idx, self.project.root.byte_length() > 0, 0))
            items.append(PopupItem(self._tr("New Directory..."), "", A_TREE_NEW_DIR, self.ctx_tree_idx, self.project.root.byte_length() > 0, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Rename..."), "", A_TREE_RENAME, self.ctx_tree_idx, has_row, 0))
            items.append(PopupItem(self._tr("Delete..."), "", A_TREE_DELETE, self.ctx_tree_idx, has_row, 0))
            items.append(menu_sep())
            if has_row:
                var test_row = self.project.rows[self.ctx_tree_idx].copy()
                if test_row.is_dir or ext_lower(test_row.path) == ".mojo":
                    items.append(PopupItem(self._tr("Run Tests in Folder") if test_row.is_dir else self._tr("Run Mojo Tests"), "", A_TEST_TREE, self.ctx_tree_idx, not self.job_active(), 0))
                    items.append(menu_sep())
            items.append(PopupItem(self._tr("Copy Path"), "", A_TREE_COPY_PATH, self.ctx_tree_idx, has_row, 0))
            items.append(PopupItem(self._tr("Open in Explorer"), "", A_TREE_REVEAL, self.ctx_tree_idx, has_row, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Refresh Project Tree"), "", A_REFRESH_TREE, 0, True, 0))
        elif which == 22:  # PyCharm Editor Tab Right-Click Context Menu!
            var ti = self.ctx_tab_idx
            var ok_t = ti >= 0 and ti < len(self.tabs)
            var has_p = ok_t and self.tabs[ti].path.byte_length() > 0
            var pin_lbl = self._tr("Unpin Tab") if (ok_t and self.tabs[ti].pinned) else self._tr("Pin Tab")
            items.append(PopupItem(pin_lbl, "", A_TAB_PIN, ti, ok_t, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Close"), "Ctrl+F4", A_TAB_CLOSE, ti, ok_t, 0))
            items.append(PopupItem(self._tr("Close Other Tabs"), "", A_TAB_CLOSE_OTHERS, ti, len(self.tabs) > 1 and ok_t, 0))
            items.append(PopupItem(self._tr("Close Tabs to the Right"), "", A_TAB_CLOSE_RIGHT, ti, ok_t and ti < len(self.tabs) - 1, 0))
            items.append(PopupItem(self._tr("Close Unmodified Tabs"), "", A_TAB_CLOSE_UNMOD, 0, len(self.tabs) > 0, 0))
            items.append(PopupItem(self._tr("Close All Tabs"), "", A_TAB_CLOSE_ALL, 0, len(self.tabs) > 0, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Split Right"), "", A_SPLIT_RIGHT, ti, ok_t, 0))
            items.append(PopupItem(self._tr("Split Down"), "", A_SPLIT_DOWN, ti, ok_t, 0))
            if self.split_on:
                items.append(menu_item(self._tr("Unsplit"), "", A_UNSPLIT))
            items.append(PopupItem(self._tr("Show Git Diff"), "", A_GIT_SHOW_DIFF, -1, self.git.is_repo and has_p, 0))
            items.append(menu_sep())
            items.append(PopupItem(self._tr("Copy Path"), "", A_TAB_COPY_PATH, ti, has_p, 0))
            items.append(PopupItem(self._tr("Open in Explorer"), "", A_TAB_REVEAL, ti, has_p, 0))
        else:  # Help (10)
            items.append(menu_item(self._tr("Search Everywhere / Actions"), "Shift+Shift", A_PALETTE_OPEN))
            items.append(menu_item(self._tr("Settings / Keymap..."), "Ctrl+Alt+S", A_SETTINGS))
            items.append(menu_sep())
            items.append(menu_item(self._tr("Check for Updates..."), "", A_UPDATE_CHECK))
            items.append(menu_item(self._tr("moJoJo on GitHub"), "", A_GITHUB))
            items.append(menu_item(self._tr("About moJoJo"), "F1", A_ABOUT))
        for i in range(len(items)):
            items[i].shortcut = self.keymap.display(items[i].action, items[i].arg, items[i].shortcut)
        return items^

    def open_context_menu_kind(mut self, which: Int, x_in: Int, y_in: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = self._menu_items(which)
        var w = 248
        var h = 12
        var c = Canvas(0, self.theme)
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            elif items[k].kind == 3:
                h += 22
            else:
                h += 26
                var lw = c.text_w(items[k].label, 12.5, 400)
                var sw = c.text_w(items[k].shortcut, 11.5, 400) if items[k].shortcut.byte_length() > 0 else 0
                var need = lw + sw + (56 if sw > 0 else 36)
                if need > w:
                    w = need
        w = clamp_int(w, 200, max(200, self.w - 16))
        var x = clamp_int(x_in, 8, max(8, self.w - 8 - w))
        var y = y_in
        if y + h > self.h - 8:
            y = max(8, self.h - 8 - h)
        self.popup_items = items^
        self.popup_kind = POPUP_MENU
        self.menu_which = which
        self.menu_switched_ms = host.time_ms()
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def open_editor_context_menu(mut self, x_in: Int, y_in: Int) -> None:
        self.open_context_menu_kind(20, x_in, y_in)

    def open_menu(mut self, which: Int, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = self._menu_items(which)
        var w = 250
        var h = 12
        var c = Canvas(0, self.theme)
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            elif items[k].kind == 3:
                h += 22
            else:
                h += 26
                var lw = c.text_w(items[k].label, 12.5, 400)
                var sw = c.text_w(items[k].shortcut, 11.5, 400) if items[k].shortcut.byte_length() > 0 else 0
                var need = lw + sw + (56 if sw > 0 else 36)
                if need > w:
                    w = need
        w = clamp_int(w, 180, max(180, self.w - 16))
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = HEADER_H + 1
        if y + h > self.h - 8:
            y = max(8, self.h - 8 - h)
        self.popup_items = items^
        self.popup_kind = POPUP_MENU
        self.menu_which = which
        self.menu_switched_ms = host.time_ms()
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def open_projects_popup(mut self, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem(self._tr("Open..."), "", A_OPEN_FOLDER, 0, True, 0))
        items.append(PopupItem(self._tr("Clone Repository..."), "", A_START_CLONE, 0, True, 0))
        items.append(PopupItem(self._tr("Welcome Screen"), "", A_RETURN_WELCOME, 0, True, 0))
        var rec = recent_list(self.settings)
        if len(rec) > 0:
            items.append(menu_sep())
            items.append(PopupItem(self._tr("RECENT PROJECTS"), "", A_NONE, -1, False, 3))
            for k in range(min(len(rec), 8)):
                items.append(PopupItem(file_name(rec[k]), rec[k], A_PROJ_PICK_RECENT, k, True, 4))
        var w = 312
        var h = 12
        for k in range(len(items)):
            var kd = items[k].kind
            if kd == 1:
                h += 9
            elif kd == 3:
                h += 22
            elif kd == 4:
                h += 38
            else:
                h += 26
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = HEADER_H + 2
        self.popup_items = items^
        self.popup_kind = POPUP_PROJECTS
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def open_theme_popup(mut self, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem(self._tr("Dark Themes"), "", A_NONE, -1, False, 3))
        for ti in range(theme_count()):
            var t = make_theme(ti)
            if t.is_dark:
                items.append(PopupItem(t.name, "", A_DLG_THEME_NEXT, ti, True, 2))
        items.append(menu_sep())
        items.append(PopupItem(self._tr("Light Themes"), "", A_NONE, -1, False, 3))
        for ti in range(theme_count()):
            var t = make_theme(ti)
            if not t.is_dark:
                items.append(PopupItem(t.name, "", A_DLG_THEME_NEXT, ti, True, 2))
        var w = 236
        var h = 14
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            elif items[k].kind == 3:
                h += 22
            else:
                h += 26
        var x = clamp_int(anchor_x - w // 2, 8, max(8, self.w - 8 - w))
        var y = max(HEADER_H + 4, self.h - SB_H - h - 4)
        self.popup_items = items^
        self.popup_kind = POPUP_THEME
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def open_project_view_popup(mut self, anchor_x: Int, anchor_y: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem(self._tr("Project Files"), "", A_LEFT_TAB, LEFT_PROJECT, True, 2))
        items.append(PopupItem(self._tr("Commit"), "", A_LEFT_TAB, LEFT_GIT, True, 2))
        items.append(PopupItem(self._tr("Structure Outline"), "", A_LEFT_TAB, LEFT_STRUCTURE, True, 2))
        items.append(menu_sep())
        items.append(PopupItem(self._tr("Open Folder..."), "", A_OPEN_FOLDER, 0, True, 0))
        items.append(PopupItem(self._tr("Refresh Tree"), "", A_REFRESH_TREE, 0, True, 0))
        var w = 196
        var h = 12 + 5 * 26 + 9
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = clamp_int(anchor_y, HEADER_H + 4, max(HEADER_H + 4, self.h - h - 8))
        self.popup_items = items^
        self.popup_kind = POPUP_PROJECTS
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def open_config_popup(mut self, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        if len(self.run_configs) == 0:
            self.run_configs = default_run_configs()
        for ci in range(len(self.run_configs)):
            var cfg = self.run_configs[ci].copy()
            var tag = "Test" if cfg.kind == RC_TEST else ("Build" if cfg.kind == RC_BUILD else ("-O3" if cfg.release else "-O0"))
            items.append(PopupItem(self._tr(cfg.name), tag, A_CONFIG_SET, ci, True, 2))
        items.append(menu_sep())
        items.append(PopupItem(self._tr("Edit Configurations..."), "", A_RUN_CFG_EDIT, 0, True, 0))
        var w = 296
        var h = 12 + (len(self.run_configs) + 1) * 26 + 9
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = HEADER_H + 2
        self.popup_items = items^
        self.popup_kind = POPUP_CONFIG
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _menu_row_height(self, kind: Int) -> Int:
        if kind == 1:
            return 9
        if kind == 3:
            return 22
        return 38 if kind == 4 else 26

    def _menu_item_at(self, y: Int) -> Int:
        var yy = 6
        for k in range(len(self.popup_items)):
            var kd = self.popup_items[k].kind
            var height = self._menu_row_height(kd)
            if y >= yy and y < yy + height:
                return -1 if kd == 1 or kd == 3 else k
            yy += height
        return -1

    def _menu_move_sel(mut self, delta: Int) -> None:
        var n = len(self.popup_items)
        if n == 0:
            return
        var i = self.popup_hot
        for _ in range(n):
            i += delta
            if i < 0:
                i = n - 1
            if i >= n:
                i = 0
            if self.popup_items[i].kind != 1 and self.popup_items[i].kind != 3 and self.popup_items[i].enabled:
                self.popup_hot = i
                self.draw_popup()
                return

    # ------------------------------------------------------------ dispatch

    def _focus_editor(mut self):
        self.term_focus = False
        self.search_focus = False
        self.git_msg_focus = False
        self.git_log_filter_focus = False
        self.find_focus = 0
        if self.has_tab():
            host.sci_focus()
        self.dirty = True

    def _toggle_tools(mut self):
        if self.sidebar_open or self.panel_open:
            self.tool_layout.remember(self.sidebar_open, self.panel_open)
            self.sidebar_open = False
            self.panel_open = False
        else:
            self.sidebar_open = self.tool_layout.sidebar
            self.panel_open = self.tool_layout.panel
        self._focus_editor()

    def _dispatch(mut self, action: Int, arg: Int) -> None:
        if action >= A_MENU_FILE and action <= A_MENU_HELP:
            self.open_menu(action - A_MENU_FILE, arg)
            return
        if action == A_UI_LANGUAGE:
            self._set_ui_language(arg == 1)
        elif action == A_HAMBURGER or action == A_TOGGLE_MENU_BAR:
            self.menu_strip_open = not self.menu_strip_open
            self.settings.menu_bar = self.menu_strip_open
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_OPEN_PLUGINS:
            self._open_plugins_settings()
        elif action == A_SET_SEARCH:
            self.key_capture = False
            self.field_focus = 4
            self.draw_popup()
        elif action == A_SET_SEARCH_CLEAR:
            self.key_capture = False
            self.settings_search = ""
            self.keymap_scroll = 0
            self.plugin_scroll = 0
            self.field_focus = 4
            self.draw_popup()
        elif action == A_SET_GROUP_TOGGLE:
            if arg >= 0 and arg < 5:
                self.settings_groups_mask = self.settings_groups_mask ^ (1 << arg)
                self.draw_popup()
        elif action == A_TREE_ROOT_TOGGLE:
            self.project_root_open = not self.project_root_open
            self.dirty = True
        elif action == A_GIT_CHANGES_TOGGLE:
            self.git_changes_open = not self.git_changes_open
            self.dirty = True
        elif action == A_PLUG_TAB:
            self.plugin_tab = clamp_int(arg, 0, 1)
            self.plugin_sel = 0
            self.plugin_scroll = 0
            self.draw_popup()
        elif action == A_PLUG_SELECT:
            self.plugin_sel = arg
            self.draw_popup()
        elif action == A_PLUG_INSTALL:
            if arg >= 0 and arg < len(self.plugins):
                var pl = self.plugins[arg].copy()
                if install_plugin(pl):
                    self.plugins[arg] = pl.copy()
                    self.status_msg = self._tr("Installed plugin: ") + pl.name
                else:
                    self.status_msg = self._tr("Failed to install plugin: ") + pl.name
                self.draw_popup()
                self.dirty = True
        elif action == A_PLUG_TOGGLE:
            if arg >= 0 and arg < len(self.plugins):
                var pl = self.plugins[arg].copy()
                var nxt = not pl.enabled
                if set_plugin_enabled(pl, nxt):
                    self.plugins[arg] = pl.copy()
                    self.status_msg = (self._tr("Enabled plugin: ") if nxt else self._tr("Disabled plugin: ")) + pl.name
                self.draw_popup()
                self.dirty = True
        elif action == A_PLUG_REMOVE:
            if arg >= 0 and arg < len(self.plugins):
                var pl = self.plugins[arg].copy()
                if uninstall_plugin(pl):
                    self.plugins = discover_plugins(self.project.root)
                    self.status_msg = self._tr("Uninstalled plugin: ") + pl.name
                self.draw_popup()
                self.dirty = True
        elif action == A_PLUG_RELOAD:
            self.plugins = discover_plugins(self.project.root)
            self.status_msg = self._tr("Plugins reloaded (") + String(len(self.plugins)) + self._tr(" available)")
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_PLUG_OPEN_DIR:
            var pdir = user_plugins_dir()
            _ = host.fs_mkdirs(pdir)
            host.open_url(pdir)
        elif action == A_PLUG_RUN:
            if self.popup_kind == POPUP_SETTINGS:
                self.close_popup()
            self._run_plugin_action(arg)
        elif action == A_FOLD_ALL:
            if self.has_tab():
                scintilla.fold_all(False)
                self.dirty = True
        elif action == A_UNFOLD_ALL:
            if self.has_tab():
                scintilla.fold_all(True)
                self.dirty = True
        elif action == A_RELOAD_DISK:
            if self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
                var p = self.tabs[self.active].path
                if host.fs_exists(p):
                    var fresh = strip_bom(host.fs_read(p))
                    self.tabs[self.active].text = fresh
                    self.tabs[self.active].dirty = False
                    self.tabs[self.active].mtime = host.fs_mtime(p)
                    scintilla.set_text(fresh)
                    self.refresh_lex()
                    self._update_title()
                    self.status_msg = self._tr("Reloaded ") + self.tabs[self.active].name
                    self.dirty = True
        elif action == A_INSTALL_MOJO:
            self._start_install_mojo()
        elif action == A_WIN_MIN:
            host.minimize()
        elif action == A_WIN_MAX:
            if host.window_is_maximized():
                host.restore()
            else:
                host.maximize()
            self.dirty = True
        elif action == A_WIN_CLOSE:
            self._request_quit()
        elif action == A_PROJECT_POPUP:
            self.open_projects_popup(arg)
        elif action == A_THEME_POPUP:
            self.open_theme_popup(arg)
        elif action == A_PROJECT_VIEW_POPUP:
            self.open_project_view_popup(arg, HEADER_H + 38)
        elif action == A_NEXT_DIAG:
            self._jump_diag(1)
        elif action == A_PREV_DIAG:
            self._jump_diag(-1)
        elif action == A_EXT_LIBS:
            self.settings_cat = 5
            self.open_settings_dialog()
        elif action == A_PROJ_PICK_RECENT:
            var rec = recent_list(self.settings)
            if arg >= 0 and arg < len(rec):
                self._open_recent(rec[arg], True)
        elif action == A_OPEN_PROJ_THIS:
            var target = self.pending_open_project
            self.pending_open_project = ""
            self.close_popup()
            if target.byte_length() > 0:
                _ = self._switch_project(target, True)
        elif action == A_OPEN_PROJ_NEW:
            var target = self.pending_open_project
            self.pending_open_project = ""
            self.close_popup()
            if target.byte_length() > 0:
                if host.launch_new_window(target):
                    self.status_msg = self._tr("Opened ") + file_name(target) + self._tr(" in a new window")
                else:
                    self.status_msg = self._tr("Failed to launch new window")
                self.dirty = True
        elif action == A_OPEN_PROJ_CANCEL:
            self.pending_open_project = ""
            self.close_popup()
        elif action == A_GIT_WIDGET:
            self.panel_open = True
            self.bottom_tab = BOT_GIT
            self.settings.panel_open = True
            self.settings.bottom_tab = BOT_GIT
            self._refresh_git_now()
            self.dirty = True
        elif action == A_PALETTE_OPEN:
            self._open_palette(arg)
        elif action == A_PALETTE_PICK:
            self._palette_pick(arg)
        elif action == A_RETURN_WELCOME:
            self._show_welcome()
        elif action == A_RUN:
            self._run_active_config()
        elif action == A_BUILD:
            self.build_current()
        elif action == A_RUN_EXE:
            self.run_built()
        elif action == A_STOP:
            self._stop_job()
        elif action == A_CONFIG_COMBO:
            self.open_config_popup(arg)
        elif action == A_CONFIG_SET:
            self.run_cfg_idx = clamp_int(arg, 0, max(0, len(self.run_configs) - 1))
            if self.run_cfg_idx < len(self.run_configs):
                self.settings.config = 1 if self.run_configs[self.run_cfg_idx].release else 0
                self.status_msg = self._tr("Configuration: ") + self._tr(self.run_configs[self.run_cfg_idx].name)
            else:
                self.settings.config = arg
                self.status_msg = self._tr("Configuration: ") + config_label(arg)
            save_settings(self.settings)
            self.dirty = True
        elif action == A_HIDE_ALL_TOOLS:
            self._toggle_tools()
        elif action == A_HIDE_ACTIVE_TOOL:
            if self.tool_layout.hide_side(self.sidebar_open, self.panel_open):
                self._dispatch(A_LEFT_TAB, self.left_tab)
            elif self.panel_open:
                self._dispatch(A_PANEL_CLOSE, 0)
        elif action == A_LEFT_TAB:
            self._focus_editor()
            self.tool_layout.last_side = True
            if self.sidebar_open and self.left_tab == arg:
                self.sidebar_open = False
            else:
                self.sidebar_open = True
                self.left_tab = arg
                if arg == LEFT_STRUCTURE:
                    self._refresh_outline()
                elif arg == LEFT_GIT:
                    self._refresh_git_now()
            self.settings.sidebar_open = self.sidebar_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_STRUCT_PICK:
            if arg >= 0 and arg < len(self.outline):
                self._push_nav()
                host.sci_goto_line(self.outline[arg].line)
                host.sci_focus()
                self._poll_caret()
                self.dirty = True
        elif action == A_BREADCRUMB:
            if arg >= 0 and arg < len(self.outline):
                host.sci_goto_line(self.outline[arg].line)
                host.sci_focus()
                self._poll_caret()
                self.dirty = True
        elif action == A_ACT_SETTINGS:
            self.open_settings_dialog()
        elif action == A_OPEN_FOLDER:
            self.open_folder_dialog()
        elif action == A_REFRESH_TREE:
            self.project.refresh()
            self._reindex()
            if self.has_tab():
                self._refresh_code_vision(scintilla.get_text())
            self.status_msg = self._tr("Project refreshed")
            self.dirty = True
        elif action == A_TAB:
            if self.split_on and arg >= 0 and arg < len(self.tabs) and arg != self.active and self.tabs[arg].second != self.split_second:
                self._focus_other()
            self.activate(arg)
        elif action == A_TAB_CLOSE:
            self.close_tab(arg)
        elif action == A_TAB_SCROLL_L:
            self.tab_scroll = max(0, self.tab_scroll - 1)
            self.dirty = True
        elif action == A_TAB_SCROLL_R:
            self.tab_scroll = min(max(0, len(self.tabs) - 1), self.tab_scroll + 1)
            self.dirty = True
        elif action == A_TREE:
            if arg >= 0 and arg < len(self.project.rows):
                var row = self.project.rows[arg].copy()
                if row.is_dir:
                    _ = self.project.toggle(row.path, True)
                    self.dirty = True
                else:
                    self.open_path(row.path)
        elif action == A_PANEL_TAB:
            self._focus_editor()
            self.tool_layout.last_side = False
            if self.panel_open and self.bottom_tab == arg:
                self.panel_open = False
            else:
                self.panel_open = True
                self.bottom_tab = clamp_int(arg, 0, BOT_DEBUG)
                if self.bottom_tab == BOT_GIT:
                    self._refresh_git_now()
                elif self.bottom_tab == BOT_TERMINAL and not self.term_on:
                    self._term_start()
                elif self.bottom_tab == BOT_TODO:
                    self._refresh_todos()
            self.settings.panel_open = self.panel_open
            self.settings.bottom_tab = self.bottom_tab
            save_settings(self.settings)
            self.dirty = True
        elif action == A_PANEL_CLOSE:
            self._focus_editor()
            self.panel_open = False
            self.settings.panel_open = False
            save_settings(self.settings)
            self.dirty = True
        elif action == A_STATUS_PROBLEMS:
            self.panel_open = True
            self.bottom_tab = BOT_PROBLEMS
            self.dirty = True
        elif action == A_OUTPUT_RAW:
            self.edit_raw_output = arg != 0
            self.draw_popup()
        elif action == A_DIAG or action == A_OUTPUT_LOCATION:
            var all_click = self.output_links.copy() if action == A_OUTPUT_LOCATION else self._all_diags()
            if arg >= 0 and arg < len(all_click):
                var d = all_click[arg].copy()
                self._push_nav()
                if d.path.byte_length() > 0:
                    self.open_path(d.path)
                host.sci_goto(max(0, d.line - 1), max(0, d.col - 1))
                host.sci_focus()
                self.status_msg = self._tr("Jumped to ") + file_name(d.path) + ":" + String(d.line)
                self.dirty = True
        elif action == A_TEST_HISTORY or action == A_TEST_COMPARE:
            self._history_menu(action == A_TEST_COMPARE)
        elif action == A_TEST_RESTORE or action == A_TEST_BASELINE:
            self._show_report(arg, action == A_TEST_BASELINE)
        elif action == A_TEST_LIVE:
            self._leave_report()
        elif action == A_TEST_CLEAR_HISTORY:
            if not self.job_active() and host.confirm(self._tr("Show Test History"), self._tr("Delete saved test results for this project?")) == 1:
                self._leave_report()
                self.test_history = List[HistoryEntry]()
                if not clear_history(self.project.root):
                    self.status_msg = self._tr("Unable to clear test history")
                self.dirty = True
        elif action == A_TEST_PROJECT:
            var root = self.project.root.copy()
            self._run_project_tests(root)
        elif action == A_TEST_TREE:
            if 0 <= arg < len(self.project.rows):
                var row = self.project.rows[arg].copy()
                if row.is_dir:
                    self._run_project_tests(row.path)
                else:
                    self._start_tests(row.path, "", "", False)
        elif action == A_TEST_GROUP:
            self.tests.toggle_group(arg)
            self.dirty = True
        elif action == A_TEST_RESULT:
            self._select_test(arg)
        elif action == A_TEST_FAILED or action == A_TEST_REPEAT or action == A_TEST_SINGLE or action == A_TEST_FILE:
            self._repeat_tests(action, arg)
        elif action == A_TEST_FILTER or action == A_TEST_CHANGES:
            self.tests.toggle_filter(action == A_TEST_CHANGES)
            if self.tests.archived:
                self.output_scroll = 0
            self.dirty = True
        elif action == A_TEST_CONSOLE:
            self.tests.selected = -1
            self.output_stick = True
            self.dirty = True
        elif action == A_OUTPUT_CLEAR:
            if self.job.kind == JOB_TEST:
                if self.job_active():
                    return
                self._reset_test_history_view()
                self.job = empty_job()
                self.tests = TestBatch()
                if self.has_tab():
                    self._refresh_code_vision(scintilla.get_text())
            self.job.output = ""
            self.output_scroll = 0
            self.dirty = True
        elif action == A_START_OPEN:
            self.open_file_dialog()
        elif action == A_START_NEW:
            self.new_untitled()
        elif action == A_START_FOLDER:
            self.open_folder_dialog(False)
        elif action == A_NEW:
            self.new_untitled()
        elif action == A_OPEN_FILE:
            self.open_file_dialog()
        elif action == A_SAVE:
            _ = self.save_active()
        elif action == A_SAVE_AS:
            _ = self.save_as_active()
        elif action == A_CLOSE_TAB:
            if self.split_on and self.active == self._other_tab():
                self._focus_other()
                self._unsplit()
            else:
                self.close_tab(self.active)
        elif action == A_EXIT:
            self._request_quit()
        elif action == A_UNDO:
            if self.has_tab():
                host.sci_target(0)
                scintilla.undo()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_REDO:
            if self.has_tab():
                host.sci_target(0)
                scintilla.redo()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_CUT:
            if self.has_tab():
                host.sci_target(0)
                scintilla.cut()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_COPY:
            if self.has_tab():
                host.sci_target(0)
                scintilla.copy()
                host.sci_focus()
                self.dirty = True
        elif action == A_PASTE:
            if self.has_tab():
                host.sci_target(0)
                scintilla.paste()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_SELECT_ALL:
            if self.has_tab():
                scintilla.select_all()
                host.sci_focus()
                self.dirty = True
        elif action == A_COMMENT_LINE:
            self._toggle_line_comment()
        elif action == A_EXTEND_SELECTION or action == A_SHRINK_SELECTION:
            self._change_selection(action == A_SHRINK_SELECTION)
        elif action == A_DUP_LINE:
            self._duplicate_line()
        elif action == A_DEL_LINE:
            self._delete_line()
        elif action == A_TOGGLE_SIDEBAR:
            self._focus_editor()
            self.tool_layout.last_side = True
            self.sidebar_open = not self.sidebar_open
            self.settings.sidebar_open = self.sidebar_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_TOGGLE_PANEL:
            self._focus_editor()
            self.tool_layout.last_side = False
            self.panel_open = not self.panel_open
            self.settings.panel_open = self.panel_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_TOGGLE_BREADCRUMB:
            self.settings.breadcrumbs = not self.settings.breadcrumbs
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_TOGGLE_THEME:
            # FIXED: safe toggle between Islands Dark (0) and Islands Light (1)
            self.settings.theme = THEME_ISLANDS_LIGHT if self.theme.is_dark else THEME_ISLANDS_DARK
            self._apply_theme()
            save_settings(self.settings)
            self.status_msg = self._tr("Theme: ") + self.theme.name
            self.dirty = True
        elif action == A_FONT_UP:
            self._change_font(1)
        elif action == A_FONT_DOWN:
            self._change_font(-1)
        elif action == A_FONT_RESET:
            self._change_font(13 - self.settings.font_size)
        elif action == A_ABOUT:
            self.open_about()
        elif action == A_GITHUB:
            host.open_url("https://github.com/ZHEEZL/moJoJo")
        elif action == A_SETTINGS:
            if arg > 0 and arg <= len(settings_pages()):
                self.settings_cat = arg - 1
            self.open_settings_dialog()
        elif action == A_DLG_CLOSE or action == A_DLG_CANCEL:
            self.close_popup()
        elif action == A_DLG_OK:
            if self._apply_fields():
                self.close_popup()
        elif A_KEY_ROW <= action <= A_KEY_EXPORT:
            self._keymap_action(action, arg)
        elif action == A_SET_CAT:
            self.key_capture = False
            self.settings_cat = clamp_int(arg, 0, 8)
            if self.settings_cat == 1:
                self.keymap_scroll = 0
            elif self.settings_cat == 3:
                self._filter_fonts(True)
            elif self.settings_cat == 4:
                self.plugins = discover_plugins(self.project.root)
                self.plugin_scroll = 0
            self.field_focus = 5 if self.settings_cat == 1 else 0
            self.draw_popup()
        elif action == A_DLG_THEME_NEXT:
            if arg >= 0 and arg < theme_count():
                self.settings.theme = arg
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = self._tr("Theme: ") + theme_name(arg)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_ACCENT_PRESET:
            var hx = _accent_preset_hex(arg)
            self.edit_accent = "" if arg == 0 else hx
            self.settings.accent = "" if arg == 0 else hx
            self._apply_theme()
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_DLG_ACCENT_FIELD:
            self.field_focus = 3
            self.draw_popup()
        elif action == A_DLG_ACCENT_APPLY:
            var acc = str_strip(self.edit_accent)
            if acc.byte_length() == 0 or parse_hex_color(acc) != 0:
                self.settings.accent = acc
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = self._tr("Accent updated")
            else:
                self.status_msg = self._tr("Accent must be RRGGBB hex")
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_ACCENT_RESET:
            self.edit_accent = ""
            self.settings.accent = ""
            self._apply_theme()
            save_settings(self.settings)
            self.status_msg = self._tr("Accent reset")
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_FONT_MINUS or action == A_DLG_FONT_PLUS or action == A_FONT_SIZE:
            var delta = 1 if action == A_DLG_FONT_PLUS else -1
            if self.popup_kind == POPUP_SETTINGS:
                self.edit_size = arg if action == A_FONT_SIZE else clamp_int(self.edit_size + delta, 9, 28)
                self.draw_popup()
            else:
                self._change_font(delta)
        elif action == A_DLG_FONT_RESET:
            self.edit_font = "JetBrains Mono"
            self.edit_size = 13
            self.font_search = ""
            self._filter_fonts(True)
            self.draw_popup()
        elif action == A_FONT_PICK:
            if arg >= 0 and arg < len(self.font_names):
                self.edit_font = self.font_names[arg]
                self.draw_popup()
        elif action == A_FONT_CLEAR:
            self.field_focus = 2
            self.font_search = ""
            self._filter_fonts(True)
            self.draw_popup()
        elif action == A_FONT_SCROLL:
            self.font_scroll += arg
            self.draw_popup()
        elif action == A_DLG_SHELL:
            self.settings.shell = 1 if arg != 0 else 0
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_DLG_BROWSE_SDK:
            host.popup_hide()
            var init_dir = self.project.root if self.edit_sdk.byte_length() == 0 else dir_name(self.edit_sdk)
            var buf = List[Byte](length=4096, fill=0)
            var p = host.dialog_open_file(self._tr("Select mojo.cmd or mojo.exe"), init_dir, buf)
            if p.byte_length() > 0:
                self.edit_sdk = p
                self.field_focus = 1
            host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
            host.focus_main()
            self.draw_popup()
            self.dirty = True
        elif action == A_DLG_AUTODETECT:
            self.edit_sdk = ""
            self.settings.sdk_path = ""
            self.sdk = detect_sdk("")
            save_settings(self.settings)
            self.status_msg = self._tr("SDK auto-detect: ") + (self._tr("found") if self.sdk.found else self._tr("not found"))
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_CONFIG_DEBUG:
            self.settings.config = 0
            save_settings(self.settings)
            self.dirty = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_DLG_CONFIG_RELEASE:
            self.settings.config = 1
            save_settings(self.settings)
            self.dirty = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_DLG_APPLY:
            if not self._apply_fields():
                return
            self.status_msg = self._tr("Settings saved")
            self.draw_popup()
        elif action == A_DLG_FIELD_SDK:
            self.field_focus = 1
            self.draw_popup()
        elif action == A_DLG_FIELD_FONT:
            self.field_focus = 2
            self.draw_popup()
        elif action == A_DLG_ABOUT_CLOSE:
            self.close_popup()
        elif action == A_FIND_OPEN:
            self._find_open_bar(False)
        elif action == A_FIND_REPLACE:
            self._find_open_bar(True)
        elif action == A_FIND_NEXT:
            self._find_next(True)
        elif action == A_FIND_PREV:
            self._find_next(False)
        elif action == A_FIND_CLOSE:
            self._find_close_bar()
        elif action == A_FIND_FIELD:
            self.find_highlight = False
            self.find_focus = 1
            self.dirty = True
        elif action == A_REPL_FIELD:
            self.find_highlight = False
            self.find_focus = 2
            self.dirty = True
        elif action == A_FIND_SELECTION:
            self._find_toggle_selection()
        elif action == A_FIND_WORD:
            self.find_word = not self.find_word
            self._find_incremental()
        elif action == A_FIND_SELECT_ALL:
            self._find_select_all()
        elif action == A_FIND_CASE:
            self.find_case = not self.find_case
            self._find_incremental()
        elif action == A_REPLACE_ONE:
            self._replace_one()
        elif action == A_REPLACE_ALL:
            self._replace_all()
        elif action == A_FIND_REGEX:
            self.find_regex = not self.find_regex
            self._find_incremental()
        elif action == A_GOTO_OPEN:
            self._open_goto()
        elif action == A_GOTO_FIELD:
            self.goto_msg = ""
            self.draw_popup()
        elif action == A_GOTO_APPLY:
            self._apply_goto()
        elif action == A_GOTO_CLOSE:
            self.close_popup()
        elif action == A_EOL_TOGGLE:
            self._toggle_eol()
        elif action == A_FOCUS_PANE:
            self._focus_other()
        elif action == A_TOGGLE_SPLIT or action == A_SPLIT_RIGHT or action == A_SPLIT_DOWN or action == A_UNSPLIT:
            if action == A_UNSPLIT or (action == A_TOGGLE_SPLIT and self.split_on):
                if action == A_UNSPLIT and arg == 1:
                    self._focus_other()
                self._unsplit()
            elif self.has_tab():
                self._split_editor(-1 if action == A_TOGGLE_SPLIT else arg, action == A_SPLIT_DOWN)
            else:
                self.status_msg = self._tr("Open a file first")
                self.dirty = True
                return
            if self.popup_kind == POPUP_SETTINGS:
                self.want_sci_focus = False
            self.status_msg = self._tr("Split editor: on") if self.split_on else self._tr("Split editor: off")
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_TOGGLE_MINIMAP:
            self.minimap_on = not self.minimap_on
            self.settings.minimap = self.minimap_on
            save_settings(self.settings)
            self.status_msg = self._tr("Minimap: on") if self.minimap_on else self._tr("Minimap: off")
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_START_RECENT:
            var rec = recent_list(self.settings)
            if arg >= 0 and arg < len(rec):
                self._open_recent(rec[arg], False)
        elif action == A_WEL_RECENT_DEL:
            self._remove_recent(arg)
        elif action == A_WEL_TAB:
            self.welcome_tab = clamp_int(arg, 0, 3)
            self.welcome_filter_focus = False
            self._draw_welcome()
        elif action == A_WEL_FILTER:
            self.welcome_filter_focus = True
            self._draw_welcome()
        elif action == A_START_TEMPLATE:
            self._create_project(arg)
        elif action == A_START_CLONE:
            self._open_clone()
        elif action == A_START_SDK:
            self._open_sdk_setup()
        elif action == A_CLONE_FIELD:
            self.draw_popup()
        elif action == A_CLONE_APPLY:
            self._apply_clone()
        elif action == A_CLONE_CLOSE:
            self.close_popup()
        elif action == A_SEARCH_FIELD:
            # FIXED: open bottom panel & switch to Search tab!
            self.panel_open = True
            self.bottom_tab = BOT_SEARCH
            self.settings.panel_open = True
            self.settings.bottom_tab = BOT_SEARCH
            self.search_focus = True
            self.term_focus = False
            self.git_msg_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_SEARCH_RUN:
            self._run_search()
        elif action == A_SEARCH_CASE:
            self.search_case = not self.search_case
            self._run_search()
        elif action == A_SEARCH_CLEAR:
            self.search_text = ""
            self.search_matches = List[Match]()
            self.search_msg = ""
            self.search_scroll = 0
            self.dirty = True
        elif action == A_SEARCH_HIT:
            if arg >= 0 and arg < len(self.search_matches):
                var m = self.search_matches[arg].copy()
                self._push_nav()
                if m.path.startswith("untitled:"):
                    for k in range(len(self.tabs)):
                        if self._tab_todo_key(k) == m.path:
                            self.activate(k)
                            break
                    if not self.has_tab() or self._tab_todo_key(self.active) != m.path:
                        return
                elif not self.has_tab() or not path_eq(self.tabs[self.active].path, m.path):
                    self.open_path(m.path)
                    if not self.has_tab() or not path_eq(self.tabs[self.active].path, m.path):
                        return
                host.sci_goto(max(0, m.line - 1), max(0, m.col - 1))
                host.sci_focus()
                self.search_focus = False
                self.status_msg = file_name(m.path) + ":" + String(m.line)
                self.dirty = True
        elif action == A_TERM_START:
            self._term_start()
        elif action == A_TERM_FIELD:
            self.term_focus = True
            self.search_focus = False
            self.git_msg_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_TERM_CLEAR:
            self.term_out = ""
            self.term_sgr = ""
            self.term_raw = ""
            self.term_scroll = 0
            self.term_stick = True
            self.dirty = True
        elif action == A_TERM_RESTART:
            host.term_stop()
            self.term_on = False
            self._term_start()
        elif action == A_TERM_SHELL:
            self.settings.shell = 0 if self.settings.shell == 1 else 1
            save_settings(self.settings)
            if self.term_on:
                host.term_stop()
                self.term_on = False
            self._term_start()
        elif action == A_GIT_REFRESH:
            self._refresh_git_now()
            self.status_msg = self._tr("Git refreshed")
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_GIT_FILE:
            if arg >= 0 and arg < len(self.git.files):
                self.git_sel = arg
                self.git_diff_scroll = 0
                self.git_diff_text = git_diff(self.project.root, self.git.files[arg].path)
                var base_dir = self.git.repo_root if self.git.repo_root.byte_length() > 0 else self.project.root
                var fp = join(base_dir, self.git.files[arg].path)
                if host.fs_exists(fp):
                    self.open_path(fp)
                self.dirty = True
        elif action == A_GIT_CHECK:
            if arg >= 0 and arg < len(self.git.files):
                self.git.files[arg].checked = not self.git.files[arg].checked
                self.dirty = True
        elif action == A_GIT_CHECK_ALL:
            var all_on = True
            for k in range(len(self.git.files)):
                if not self.git.files[k].checked:
                    all_on = False
                    break
            for k in range(len(self.git.files)):
                self.git.files[k].checked = not all_on
            self.dirty = True
        elif action == A_GIT_AMEND:
            self.git_amend = not self.git_amend
            self.dirty = True
        elif action == A_GIT_STAGE_ALL:
            var r = git_stage_all(self.project.root)
            self.status_msg = r[1]
            self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_ROLLBACK:
            if self.git_sel >= 0 and self.git_sel < len(self.git.files):
                var rp = self.git.files[self.git_sel].path
                var okc = host.confirm(self._tr("Rollback Changes"), self._tr("Discard local changes to:\n") + rp + "?")
                if okc == 1:
                    var r = git_rollback_file(self.project.root, rp)
                    self.status_msg = r[1]
                    self._refresh_git_now()
                    self.dirty = True
            else:
                self.status_msg = self._tr("Select a modified file first")
                self.dirty = True
        elif action == A_GIT_COMMIT:
            var r = git_commit_checked(self.project.root, self.git.files, self.git_msg_text, self.git_amend)
            self.status_msg = r[1]
            if r[0]:
                self.git_msg_text = ""
                self.git_msg_focus = False
                self.git_amend = False
            self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_COMMIT_PUSH:
            var r = git_commit_checked(self.project.root, self.git.files, self.git_msg_text, self.git_amend)
            self.status_msg = r[1]
            if r[0]:
                self.git_msg_text = ""
                self.git_msg_focus = False
                self.git_amend = False
                self._refresh_git_now()
                self._start_git_op("Git Push", "push")
            else:
                self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_PUSH:
            self._start_git_op("Git Push", "push")
        elif action == A_GIT_PULL:
            self._start_git_op("Git Pull", "pull")
        elif action == A_GIT_MSG_FIELD:
            self.git_msg_focus = True
            self.git_log_filter_focus = False
            self.search_focus = False
            self.term_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_GIT_LOG_FILTER:
            self.git_log_filter_focus = True
            self.git_msg_focus = False
            self.search_focus = False
            self.term_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_GIT_LOG_SELECT:
            if arg >= 0 and arg < len(self.git.commits):
                self.git_log_sel = arg
                self.git_commit_files_scroll = 0
                self.git_commit_changed = git_commit_files(self.project.root, self.git.commits[arg].hash)
                self.dirty = True
        elif action == A_GIT_COMMIT_FILE:
            if arg >= 0 and arg < len(self.git_commit_changed):
                var base_dir = self.git.repo_root if self.git.repo_root.byte_length() > 0 else self.project.root
                var fp = join(base_dir, self.git_commit_changed[arg].path)
                if host.fs_exists(fp):
                    self.open_path(fp)
        elif action == A_GIT_POPUP_OPEN:
            self._open_git_branches_popup(arg, 0)
        elif action == A_GIT_POPUP_SEARCH:
            self.dirty = True
        elif action == A_GIT_POPUP_NEW_BRANCH:
            self.git_popup_mode = 1
            self.git_popup_input = ""
            self.git_popup_msg = ""
            self.draw_popup()
        elif action == A_GIT_POPUP_CHECKOUT_REF:
            self.git_popup_mode = 2
            self.git_popup_input = ""
            self.git_popup_msg = ""
            self.draw_popup()
        elif action == A_GIT_POPUP_BACK:
            self.git_popup_mode = 0
            self.git_popup_msg = ""
            self.draw_popup()
        elif action == A_GIT_POPUP_SUBMIT:
            self._git_popup_submit()
        elif action == A_GIT_POPUP_LOCAL_TOGGLE:
            self.git_popup_local_open = not self.git_popup_local_open
            self.draw_popup()
        elif action == A_GIT_POPUP_REMOTE_TOGGLE:
            self.git_popup_remote_open = not self.git_popup_remote_open
            self.draw_popup()
        elif action == A_GIT_CHECKOUT_LOCAL:
            if arg >= 0 and arg < len(self.git.local_branches):
                var bn = self.git.local_branches[arg]
                var r = git_checkout_branch(self.project.root, bn)
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
        elif action == A_GIT_CHECKOUT_REMOTE:
            if arg >= 0 and arg < len(self.git.remote_branches):
                var rbn = self.git.remote_branches[arg]
                var r = git_checkout_remote(self.project.root, rbn)
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
        elif action == A_GIT_FETCH:
            self.close_popup()
            self._start_git_op("Git Fetch", "fetch --all --prune")
        elif action == A_GIT_OPEN_COMMIT:
            self.close_popup()
            self.sidebar_open = True
            self.left_tab = LEFT_GIT
            self.settings.sidebar_open = True
            self.git_msg_focus = True
            self._refresh_git_now()
            host.focus_main()
            self.dirty = True
        elif action == A_GIT_BRANCH_PICK:
            if arg < 0:
                self.git_branch_filter = ""
            elif arg < len(self.git.local_branches):
                self.git_branch_filter = self.git.local_branches[arg]
            else:
                var ri = arg - len(self.git.local_branches)
                if ri >= 0 and ri < len(self.git.remote_branches):
                    self.git_branch_filter = self.git.remote_branches[ri]
            self.git_log_sel = -1
            self.git_log_scroll = 0
            self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_LOCAL_TOGGLE:
            self.git_local_open = not self.git_local_open
            self.dirty = True
        elif action == A_GIT_REMOTE_TOGGLE:
            self.git_remote_open = not self.git_remote_open
            self.dirty = True
        elif action == A_EMIT_LLVM:
            self._start_emit(False)
        elif action == A_EMIT_ASM:
            self._start_emit(True)
        elif action == A_EMIT_REFRESH:
            self._start_emit(self.emit_is_asm)
        elif action == A_EMIT_OPEN:
            if self.emit_path.byte_length() > 0 and host.fs_exists(self.emit_path):
                var ep = self.emit_path.copy()
                self.open_path(ep)
        elif action == A_COMPLETE_OPEN:
            self._complete_open()
        elif action == A_COMPLETE_PICK:
            self._complete_pick(arg)
        elif action == A_GOTO_DEF:
            self.close_popup()
            self._goto_definition()
        elif action == A_HOVER_DOC:
            self._hover_doc()
        elif action == A_MOVE_UP:
            self._move_line(-1)
        elif action == A_MOVE_DOWN:
            self._move_line(1)
        elif action == A_FIND_USAGES:
            self._find_usages()
        elif action == A_RENAME_OPEN:
            self._open_rename()
        elif action == A_RENAME_FIELD:
            self.dirty = True
        elif action == A_RENAME_APPLY:
            self._apply_rename()
        elif action == A_RENAME_CLOSE:
            self.close_popup()
        elif action == A_FORMAT_DOC:
            self._format_document()
        elif action == A_QUICK_FIX:
            self._quick_fix()
        elif action == A_NAV_BACK:
            self._nav_go_back()
        elif action == A_NAV_FORWARD:
            self._nav_go_forward()
        elif action == A_STRUCT_POPUP:
            self._open_structure_popup()
        elif action == A_STRUCT_POPUP_PICK:
            self._structure_pick(arg)
        elif action == A_INTENTION_PICK:
            self._apply_intention(arg)
        elif action == A_OPTIMIZE_IMPORTS:
            self._optimize_imports()
        elif action == A_BOOKMARK_TOGGLE:
            if self.has_tab():
                self._poll_caret()
                self._toggle_bookmark_at(max(1, self.tabs[self.active].line))
        elif action == A_BOOKMARK_POPUP:
            self._open_bookmarks_popup()
        elif action == A_BOOKMARK_PICK:
            if arg >= 0 and arg < len(self.bookmarks):
                var bm = self.bookmarks[arg].copy()
                self.close_popup()
                if host.fs_exists(bm.path):
                    self._push_nav()
                    self.open_path(bm.path)
                    host.sci_goto_line(bm.line)
                    host.sci_focus()
                    self.status_msg = self._tr("Bookmark -> ") + file_name(bm.path) + ":" + String(bm.line)
                    self.dirty = True
        elif action == A_BOOKMARK_DEL:
            if arg >= 0 and arg < len(self.bookmarks):
                var rest = List[Bookmark]()
                for k in range(len(self.bookmarks)):
                    if k != arg:
                        rest.append(self.bookmarks[k].copy())
                self.bookmarks = rest^
                self._apply_bookmark_markers()
                if self.popup_kind == POPUP_BOOKMARKS:
                    self.popup_hot = min(self.popup_hot, len(self.bookmarks) - 1)
                    self.draw_popup()
                self.dirty = True
        elif action == A_COLUMN_MODE or action == A_CLONE_ABOVE or action == A_CLONE_BELOW or action == A_LINE_END_CARETS:
            if self.has_tab():
                host.sci_target(0)
                self.selection_history = SelectionHistory()
                if action == A_COLUMN_MODE:
                    toggle_column_mode()
                elif action == A_LINE_END_CARETS:
                    carets_at_line_ends()
                else:
                    clone_caret(-1 if action == A_CLONE_ABOVE else 1)
                self._poll_caret()
                self.want_sci_focus = True
                self.dirty = True
        elif action == A_MC_ADD_NEXT:
            if self.has_tab():
                host.sci_target(0)
                var cnt = add_next_occurrence(scintilla.get_text())
                if cnt > 0:
                    self.status_msg = String(cnt) + self._tr(" occurrence(s) selected (Alt+J for next)")
                else:
                    self.status_msg = self._tr("No matching occurrence")
                host.sci_focus()
                self.dirty = True
        elif action == A_MC_DROP_LAST:
            if self.has_tab():
                host.sci_target(0)
                var cnt = drop_last_occurrence()
                self.status_msg = String(cnt) + self._tr(" caret(s) active")
                host.sci_focus()
                self.dirty = True
        elif action == A_MC_SELECT_ALL:
            if self.has_tab():
                host.sci_target(0)
                var cnt = select_all_occurrences(scintilla.get_text())
                self.status_msg = self._tr("Caret limit reached") if cnt >= MAX_CARETS else self._tr("Selected all ") + String(cnt) + self._tr(" occurrence(s)")
                host.sci_focus()
                self.dirty = True
        elif action == A_TODO_REFRESH:
            self._refresh_todos()
            self.panel_open = True
            self.bottom_tab = BOT_TODO
            self.settings.panel_open = True
            self.settings.bottom_tab = BOT_TODO
            self.status_msg = String(len(self.todos)) + self._tr(" TODO item(s) found")
            self.dirty = True
        elif action == A_TODO_FILTER:
            self.todo_filter = clamp_int(arg, 0, 2)
            self.todo_scroll = 0
            self.dirty = True
        elif action == A_TODO_PICK:
            if arg >= 0 and arg < len(self.todos):
                var td = self.todos[arg].copy()
                if starts_with(td.path, "untitled:"):
                    var uname = substr(td.path, 9, td.path.byte_length())
                    for k in range(len(self.tabs)):
                        if self.tabs[k].path.byte_length() == 0 and self.tabs[k].name == uname:
                            self.activate(k)
                            host.sci_goto(max(0, td.line - 1), max(0, td.col - 1))
                            host.sci_focus()
                            self.status_msg = td.tag + self._tr(" at ") + uname + ":" + String(td.line)
                            self.dirty = True
                            break
                elif host.fs_exists(td.path):
                    self._push_nav()
                    self.open_path(td.path)
                    host.sci_goto(max(0, td.line - 1), max(0, td.col - 1))
                    host.sci_focus()
                    self.status_msg = td.tag + self._tr(" at ") + file_name(td.path) + ":" + String(td.line)
                    self.dirty = True
        elif action == A_PALETTE_SCOPE:
            self.palette_scope = clamp_int(arg, SEARCH_ALL, SEARCH_TEXT)
            self._palette_refresh()
        elif action == A_TREE_NEW_FILE:
            var base_dir = self.project.root
            if arg >= 0 and arg < len(self.project.rows):
                var r = self.project.rows[arg].copy()
                base_dir = r.path if r.is_dir else dir_name(r.path)
            if base_dir.byte_length() > 0:
                self._open_file_input(1, base_dir, "")
        elif action == A_TREE_NEW_DIR:
            var base_dir = self.project.root
            if arg >= 0 and arg < len(self.project.rows):
                var r = self.project.rows[arg].copy()
                base_dir = r.path if r.is_dir else dir_name(r.path)
            if base_dir.byte_length() > 0:
                self._open_file_input(2, base_dir, "")
        elif action == A_TREE_RENAME:
            if arg >= 0 and arg < len(self.project.rows):
                var r = self.project.rows[arg].copy()
                self._open_file_input(3, r.path, r.name)
        elif action == A_TREE_DELETE:
            if arg >= 0 and arg < len(self.project.rows):
                var r = self.project.rows[arg].copy()
                self._delete_tree_target(r.path, r.is_dir)
        elif action == A_TREE_COPY_PATH:
            if arg >= 0 and arg < len(self.project.rows):
                host.clipboard_set(self.project.rows[arg].path)
                self.status_msg = self._tr("Copied path: ") + self.project.rows[arg].name
                self.dirty = True
        elif action == A_TREE_REVEAL:
            if arg >= 0 and arg < len(self.project.rows):
                host.reveal_in_explorer(self.project.rows[arg].path)
        elif action == A_FILE_INPUT_APPLY:
            self._apply_file_input()
        elif action == A_FILE_INPUT_CLOSE:
            self.close_popup()
        elif action == A_FILE_INPUT_FIELD:
            self.dirty = True
        elif action == A_TAB_CLOSE_OTHERS:
            if arg >= 0 and arg < len(self.tabs):
                var keep_path = self.tabs[arg].path
                var keep_name = self.tabs[arg].name
                for k in range(len(self.tabs) - 1, -1, -1):
                    if k == arg or self.tabs[k].pinned:
                        continue
                    var same = (keep_path.byte_length() > 0 and path_eq(self.tabs[k].path, keep_path)) or (keep_path.byte_length() == 0 and self.tabs[k].name == keep_name)
                    if not same:
                        self.close_tab(k)
        elif action == A_TAB_CLOSE_ALL:
            while len(self.tabs) > 0:
                var prev_n = len(self.tabs)
                self.close_tab(len(self.tabs) - 1)
                if len(self.tabs) == prev_n:
                    break
        elif action == A_TAB_PIN:
            self._toggle_pin_tab(arg)
        elif action == A_TAB_CLOSE_RIGHT:
            self._close_tabs_right(arg)
        elif action == A_TAB_CLOSE_UNMOD:
            self._close_unmodified_tabs()
        elif action == A_REOPEN_TAB:
            self._reopen_closed_tab()
        elif action == A_RECENT_FILES:
            self._open_recent_files()
        elif action == A_RECENT_PICK_TOOL:
            self.close_popup()
            if arg == 0:
                self.sidebar_open = True
                self.left_tab = LEFT_PROJECT
            elif arg == 1:
                self.sidebar_open = True
                self.left_tab = LEFT_GIT
                self._refresh_git_now()
            elif arg == 2:
                self.sidebar_open = True
                self.left_tab = LEFT_STRUCTURE
            elif arg == 3:
                self.panel_open = True
                self.bottom_tab = BOT_PROBLEMS
            elif arg == 4:
                self.panel_open = True
                self.bottom_tab = BOT_RUN
            elif arg == 5:
                self.panel_open = True
                self.bottom_tab = BOT_TERMINAL
                self._term_start()
            elif arg == 6:
                self.panel_open = True
                self.bottom_tab = BOT_GIT
                self._refresh_git_now()
            elif arg == 7:
                self.panel_open = True
                self.bottom_tab = BOT_TODO
                self._refresh_todos()
            elif arg == 8:
                self.panel_open = True
                self.bottom_tab = BOT_EMIT
            self.dirty = True
        elif action == A_RECENT_PICK_FILE:
            var flist = self._recent_filtered_files()
            self.close_popup()
            if arg >= 0 and arg < len(flist):
                self._push_nav()
                self.open_path(flist[arg])
                host.sci_focus()
        elif action == A_GENERATE_OPEN:
            self._open_generate()
        elif action == A_GENERATE_PICK:
            self._apply_generate(arg)
        elif action == A_SURROUND_OPEN:
            self._open_surround()
        elif action == A_SURROUND_PICK:
            self._apply_surround(arg)
        elif action == A_REFACTOR_OPEN:
            self._open_refactor()
        elif action == A_REFACTOR_PICK:
            if arg >= 0 and arg < len(self.ref_opts):
                var rid = self.ref_opts[arg].id
                self.close_popup()
                if rid == REF_RENAME:
                    self._open_rename()
                elif rid == REF_EXTRACT_VAR:
                    self._open_extract_input(1)
                elif rid == REF_EXTRACT_COMPTIME:
                    self._open_extract_input(2)
                elif rid == REF_EXTRACT_FUNC:
                    self._open_extract_input(3)
                elif rid == REF_INLINE_VAR:
                    self._apply_inline_var()
        elif action == A_EXTRACT_VAR:
            self._open_extract_input(1)
        elif action == A_EXTRACT_COMPTIME:
            self._open_extract_input(2)
        elif action == A_EXTRACT_FUNC:
            self._open_extract_input(3)
        elif action == A_INLINE_VAR:
            self._apply_inline_var()
        elif action == A_EXTRACT_FIELD:
            self.dirty = True
        elif action == A_EXTRACT_APPLY:
            self._apply_extract()
        elif action == A_EXTRACT_CLOSE:
            self.close_popup()
        elif action == A_CLIPBOARD_OPEN:
            self._open_clipboard_history()
        elif action == A_CLIPBOARD_PICK:
            self._apply_clipboard_pick(arg)
        elif action == A_FIF_OPEN:
            self._open_find_in_files(arg != 0)
        elif action == A_FIF_FIELD_Q:
            self.fif_focus = 1
            self.draw_popup()
        elif action == A_FIF_FIELD_R:
            self.fif_focus = 2
            self.draw_popup()
        elif action == A_FIF_FIELD_MASK:
            self.fif_focus = 3
            self.draw_popup()
        elif action == A_FIF_CASE:
            self.fif_case = not self.fif_case
            self._fif_run()
            self.draw_popup()
        elif action == A_FIF_WHOLE:
            self.fif_whole = not self.fif_whole
            self._fif_run()
            self.draw_popup()
        elif action == A_FIF_REPLACE_MODE:
            self.fif_replace_mode = not self.fif_replace_mode
            self.fif_focus = 2 if self.fif_replace_mode else 1
            self.draw_popup()
        elif action == A_FIF_PICK:
            if arg >= 0 and arg < len(self.fif_matches):
                if arg == self.fif_sel:
                    var m = self.fif_matches[arg].copy()
                    self.close_popup()
                    self._push_nav()
                    self.open_path(m.path)
                    host.sci_goto(max(0, m.line - 1), max(0, m.col - 1))
                    host.sci_focus()
                else:
                    self.fif_sel = arg
                    self.draw_popup()
        elif action == A_FIF_OPEN_WIN:
            self.search_text = self.fif_query
            self.search_case = self.fif_case
            self.search_matches = self.fif_matches.copy()
            self.search_scroll = 0
            self.search_msg = String(len(self.search_matches)) + self._tr(" match(es)")
            self.close_popup()
            self.panel_open = True
            self.bottom_tab = BOT_SEARCH
            self.dirty = True
        elif action == A_FIF_REPLACE_ALL:
            self._fif_replace_all()
        elif action == A_FIF_CLOSE:
            self.close_popup()
        elif action == A_QUICK_DEF_OPEN:
            self._open_quick_def()
        elif action == A_QUICK_DEF_GOTO:
            var qp = self.qdef_path
            var ql = self.qdef_line
            self.close_popup()
            if self.has_tab() and qp == self._tab_todo_key(self.active):
                self._goto_definition()
            elif qp.byte_length() > 0 and host.fs_exists(qp):
                self._push_nav()
                self.open_path(qp)
                host.sci_goto(max(0, ql - 1), 0)
                host.sci_focus()
        elif action == A_RUN_CFG_EDIT:
            self._open_run_config_dialog()
        elif action == A_RUN_CFG_SELECT:
            if arg >= 0 and arg < len(self.run_configs):
                self.rc_edit_sel = arg
                self.rc_edit_focus = 0
                self.draw_popup()
        elif action == A_RUN_CFG_ADD:
            var nc = RunConfig("Mojo Config " + String(len(self.run_configs) + 1), RC_RUN, "", "", "", False)
            self.run_configs.append(nc^)
            self.rc_edit_sel = len(self.run_configs) - 1
            self.rc_edit_focus = 1
            self.draw_popup()
        elif action == A_RUN_CFG_DEL:
            if len(self.run_configs) > 1 and self.rc_edit_sel >= 0 and self.rc_edit_sel < len(self.run_configs):
                var keep_rc = List[RunConfig]()
                for k in range(len(self.run_configs)):
                    if k != self.rc_edit_sel:
                        keep_rc.append(self.run_configs[k].copy())
                self.run_configs = keep_rc^
                self.rc_edit_sel = clamp_int(self.rc_edit_sel, 0, len(self.run_configs) - 1)
                self.run_cfg_idx = clamp_int(self.run_cfg_idx, 0, len(self.run_configs) - 1)
                self.draw_popup()
        elif action == A_RUN_CFG_FIELD:
            self.rc_edit_focus = clamp_int(arg, 1, 4)
            self.draw_popup()
        elif action == A_RUN_CFG_KIND:
            if self.rc_edit_sel >= 0 and self.rc_edit_sel < len(self.run_configs):
                self.run_configs[self.rc_edit_sel].kind = clamp_int(arg, 0, 2)
                self.draw_popup()
        elif action == A_RUN_CFG_OPT:
            if self.rc_edit_sel >= 0 and self.rc_edit_sel < len(self.run_configs):
                self.run_configs[self.rc_edit_sel].release = arg != 0
                self.draw_popup()
        elif action == A_RUN_CFG_SAVE:
            self.run_cfg_idx = clamp_int(self.rc_edit_sel, 0, max(0, len(self.run_configs) - 1))
            save_run_configs(self._project_root(), self.run_configs)
            self.close_popup()
            if self.run_cfg_idx < len(self.run_configs):
                self.status_msg = self._tr("Saved configuration: ") + self.run_configs[self.run_cfg_idx].name
            self.dirty = True
        elif action == A_RUN_CFG_CLOSE:
            self.close_popup()
        elif action == A_VIEW_BREAKPOINTS:
            self._open_breakpoints()
        elif action == A_BP_EDIT:
            self._open_breakpoints(0, True)
        elif action == A_MUTE_BREAKPOINTS:
            self._focus_editor()
            self.debug.muted = not self.debug.muted
            self._sync_breakpoints()
            self.status_msg = self._tr("Breakpoints muted") if self.debug.muted else self._tr("Breakpoints")
        elif action >= A_BP_PICK and action <= A_BP_ADD:
            self._bp_action(action, arg)
        elif action == A_DEBUG_START:
            self._start_debug()
        elif action == A_BREAKPOINT:
            self._toggle_breakpoint(scintilla.line_from_position(scintilla.get_pos()) + 1)
        elif action == A_DEBUG_RESUME:
            self._debug_command(debugger.RESUME)
        elif action == A_STEP_OVER:
            self._debug_command(debugger.OVER)
        elif action == A_STEP_INTO:
            self._debug_command(debugger.INTO)
        elif action == A_STEP_OUT:
            self._debug_command(debugger.OUT)
        elif action == A_DEBUG_FRAME:
            self._debug_command(debugger.FRAME, arg)
        elif action == A_DEBUG_WATCH:
            self._toggle_watch()
        elif action == A_DEBUG_LOCAL or action == A_DEBUG_UNWATCH:
            if action == A_DEBUG_LOCAL and arg >= 0 and arg < len(self.debug.locals):
                var name = self.debug.locals[arg].name.copy()
                self.debug.toggle_watch(name)
            elif action == A_DEBUG_UNWATCH and arg >= 0 and arg < len(self.debug.watches):
                var expr = self.debug.watches[arg].copy()
                self.debug.toggle_watch(expr)
            self.dirty = True
        elif action == A_RUN_TESTS:
            self._run_mojo_tests("")
        elif action == A_NOTIF_OPEN:
            self._open_notifications()
        elif action == A_NOTIF_CLEAR:
            self.notifs = List[NotifItem]()
            self.notif_unread = 0
            if self.popup_kind == POPUP_NOTIFICATIONS:
                self.draw_popup()
            self.dirty = True
        elif action == A_TOAST_DISMISS:
            self.toast_until_ms = 0
            self.dirty = True
        elif action == A_UPDATE_CHECK:
            if self.popup_kind == POPUP_ABOUT:
                self.close_popup()
            self._start_update_check(True)
        elif action == A_UPDATE_OPEN:
            self.toast_until_ms = 0
            if self.updater.release.version.byte_length() > 0 or self.updater.is_busy() or self.updater.state == UPD_ERROR:
                self._open_update_dialog()
            else:
                self._start_update_check(True)
        elif action == A_UPDATE_START:
            self.toast_until_ms = 0
            if self.updater.state == UPD_READY:
                self._apply_update_and_restart()
            else:
                if not self.updater.start_download(APP_VERSION, True):
                    self._push_notif(self._tr("Update failed"), self._tr(self.updater.error_msg), 3, True)
                if self.popup_kind == POPUP_UPDATE:
                    self.draw_popup()
                self.dirty = True
        elif action == A_UPDATE_RESTART:
            self.toast_until_ms = 0
            self._apply_update_and_restart()
        elif action == A_UPDATE_LATER:
            self.toast_until_ms = 0
            if self.popup_kind == POPUP_UPDATE:
                self.close_popup()
            self.dirty = True
        elif action == A_UPDATE_IGNORE:
            self.toast_until_ms = 0
            if self.updater.release.version.byte_length() > 0:
                self.settings.ignored_update = self.updater.release.version
                save_settings(self.settings)
                self.updater.cancel_download()
                self.updater.state = UPD_IDLE
            if self.popup_kind == POPUP_UPDATE:
                self.close_popup()
            elif self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            if self.welcome_on:
                self._draw_welcome()
            self.dirty = True
        elif action == A_UPDATE_CANCEL:
            self.updater.cancel_download()
            if self.popup_kind == POPUP_UPDATE:
                self.draw_popup()
            self.dirty = True
        elif action == A_UPDATE_OPEN_GH:
            var url = self.updater.release.html_url if self.updater.release.html_url.byte_length() > 0 else RELEASES_WEB_URL
            host.open_url(url)
        elif action == A_UPDATE_TOGGLE_AUTO:
            self.settings.auto_check_updates = not self.settings.auto_check_updates
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_UPDATE_TOGGLE_BG:
            self.settings.auto_download_updates = not self.settings.auto_download_updates
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_UPDATE_CHANNEL:
            var ch = UPD_CH_EAP if arg == UPD_CH_EAP else UPD_CH_STABLE
            if self.settings.update_channel != ch:
                self.settings.update_channel = ch
                self.settings.update_etag = ""
                save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_UPDATE_CLEAR_IGNORED:
            self.settings.ignored_update = ""
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_HOVER_QUICKFIX:
            if self.hover_has_qf and self.has_tab():
                var qf = self.hover_qf.copy()
                self.close_popup()
                var acts_single = List[Intention]()
                acts_single.append(qf^)
                self.intentions = acts_single^
                self._apply_intention(0)
        elif action == A_JOIN_LINES:
            self._join_lines()
        elif action == A_TOGGLE_CASE:
            self._toggle_case()
        elif action == A_SORT_LINES:
            self._sort_lines()
        elif action == A_BLOCK_COMMENT:
            self._toggle_block_comment()
        elif action == A_START_LINE_BELOW:
            self._start_new_line(True)
        elif action == A_START_LINE_ABOVE:
            self._start_new_line(False)
        elif action == A_TOGGLE_WRAP:
            self.settings.soft_wrap = not self.settings.soft_wrap
            save_settings(self.settings)
            self.reconfigure_editor()
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_TOGGLE_WS:
            self.settings.show_whitespaces = not self.settings.show_whitespaces
            save_settings(self.settings)
            self.reconfigure_editor()
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_TOGGLE_GUIDES:
            self.settings.show_indent_guides = not self.settings.show_indent_guides
            save_settings(self.settings)
            self.reconfigure_editor()
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_TOGGLE_CODE_VISION:
            self.settings.code_vision = not self.settings.code_vision
            save_settings(self.settings)
            if self.has_tab():
                self._refresh_code_vision(scintilla.get_text())
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_TAB_WIDTH_TOGGLE:
            self.settings.tab_width = 2 if self.settings.tab_width == 4 else 4
            save_settings(self.settings)
            self.reconfigure_editor()
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_TREE_LOCATE:
            self._tree_locate_active()
        elif action == A_TREE_COLLAPSE_ALL:
            self._tree_collapse_all()
        elif action == A_EXT_LIB_TOGGLE:
            self.ext_libs_open = not self.ext_libs_open
            self.dirty = True
        elif action == A_EXT_LIB_OPEN:
            var mods = stdlib_modules()
            if arg >= 0 and arg < len(mods):
                self._open_stdlib_module_tab(mods[arg].name)
        elif action == A_SCRATCH_NEW:
            self._new_scratch_file()
        elif action == A_PROB_SCOPE:
            self.prob_scope = clamp_int(arg, 0, 1)
            self.diag_scroll = 0
            self.dirty = True
        elif action == A_PROB_FILTER:
            if arg == 0:
                self.prob_show_err = not self.prob_show_err
            else:
                self.prob_show_warn = not self.prob_show_warn
            self.diag_scroll = 0
            self.dirty = True
        elif action == A_STRUCT_SORT:
            self.struct_alpha = not self.struct_alpha
            self.dirty = True
        elif action == A_PARAM_INFO:
            if self.has_tab():
                self._sig_after_char(scintilla.get_pos())
        elif action == A_BREADCRUMB_CLICK:
            if arg == 0:
                self._tree_locate_active()
            elif arg == 1:
                self._open_structure_popup()
            else:
                self._open_structure_popup()
        elif action == A_TERM_NEW_TAB:
            self.term_tabs.append("Local (" + String(len(self.term_tabs) + 1) + ")")
            self.term_tab_idx = len(self.term_tabs) - 1
            if self.term_on:
                host.term_stop()
                self.term_on = False
            self.term_out = ""
            self.term_sgr = ""
            self.term_raw = ""
            self._term_start()
        elif action == A_TERM_PICK_TAB:
            if arg >= 0 and arg < len(self.term_tabs):
                self.term_tab_idx = arg
                self.dirty = True
        elif action == A_TERM_CLOSE_TAB:
            if len(self.term_tabs) > 1 and arg >= 0 and arg < len(self.term_tabs):
                var keep_t = List[String]()
                for tk in range(len(self.term_tabs)):
                    if tk != arg:
                        keep_t.append(self.term_tabs[tk])
                self.term_tabs = keep_t^
                self.term_tab_idx = clamp_int(self.term_tab_idx, 0, len(self.term_tabs) - 1)
                self.dirty = True
        elif action == A_LIVE_TPL_SELECT:
            self.live_tpl_sel = max(0, arg)
            self.draw_popup()
        elif action == A_TEMPLATE_INSERT:
            var tpls = mojo_live_templates()
            if arg >= 0 and arg < len(tpls) and self.has_tab() and not self.tabs[self.active].read_only:
                var body = tpls[arg].body
                self.close_popup()
                scintilla.begin_undo()
                scintilla.replace_sel(body)
                scintilla.end_undo()
                self.tabs[self.active].dirty = True
                self.refresh_lex()
                host.sci_focus()
                self.dirty = True
        elif action == A_TAB_COPY_PATH:
            if arg >= 0 and arg < len(self.tabs) and self.tabs[arg].path.byte_length() > 0:
                host.clipboard_set(self.tabs[arg].path)
                self.status_msg = self._tr("Copied path: ") + self.tabs[arg].name
                self.dirty = True
        elif action == A_TAB_REVEAL:
            if arg >= 0 and arg < len(self.tabs) and self.tabs[arg].path.byte_length() > 0:
                host.reveal_in_explorer(self.tabs[arg].path)
        elif action == A_GIT_SHOW_DIFF:
            if arg == -2 and self.git_log_sel >= 0 and self.git_log_sel < len(self.git.commits):
                var cm = self.git.commits[self.git_log_sel].copy()
                var d = git_commit_diff(self.project.root, cm.hash, "")
                self._open_diff_viewer(self._tr("Commit ") + cm.short_hash + " — " + cm.subject, d)
            elif arg >= 0 and arg < len(self.git.files):
                var rel = self.git.files[arg].path
                var d = git_diff(self.project.root, rel)
                self._open_diff_viewer(self._tr("Diff — ") + rel, d)
            elif self.git_sel >= 0 and self.git_sel < len(self.git.files) and arg != -1:
                var rel = self.git.files[self.git_sel].path
                var d = git_diff(self.project.root, rel)
                self._open_diff_viewer(self._tr("Diff — ") + rel, d)
            elif self.has_tab() and self.tabs[self.active].path.byte_length() > 0 and self.git.is_repo:
                var p = self.tabs[self.active].path
                var rel = p
                var rlen = self.git.repo_root.byte_length()
                if rlen > 0 and p.byte_length() > rlen + 1 and path_eq(substr(p, 0, rlen), self.git.repo_root):
                    rel = substr(p, rlen + 1, p.byte_length())
                var d = git_diff(self.project.root, rel)
                self._open_diff_viewer(self._tr("Diff — ") + file_name(p), d)
            else:
                self.status_msg = self._tr("Select a modified file to view diff")
                self.dirty = True
        elif action == A_DIFF_CLOSE:
            self.close_popup()

    def _run_search(mut self) -> None:
        var q = str_strip(self.search_text)
        if q.byte_length() == 0:
            self.search_matches = List[Match]()
            self.search_msg = ""
            self.dirty = True
            return
        if self.project.root.byte_length() == 0:
            self.search_matches = List[Match]()
            self.search_msg = self._tr("Open a folder to search")
            self.dirty = True
            return
        self.search_matches = search_project(self.project.root, q, self.search_case)
        self.search_scroll = 0
        self.search_msg = (
            self._tr("No matches for \"") + q + "\""
            if len(self.search_matches) == 0
            else String(len(self.search_matches)) + self._tr(" match(es) in ") + self.project.name()
        )
        self.dirty = True

    def _toggle_eol(mut self) -> None:
        if not self.has_tab():
            return
        var nxt = 2 if self.tabs[self.active].eol == 0 else 0
        _ = host.sci_send(2029, nxt, 0)
        _ = host.sci_send(2031, nxt, 0)
        self.tabs[self.active].eol = nxt
        self.tabs[self.active].dirty = True
        self._update_title()
        self.status_msg = self._tr("Line endings: ") + eol_label(nxt)
        self.dirty = True

    def _open_goto(mut self) -> None:
        if not self.has_tab():
            self.status_msg = self._tr("Open a file first")
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.goto_text = ""
        self.goto_msg = ""
        self.popup_hot = -1
        self.popup_kind = POPUP_GOTO
        self.popup_w = 340
        self.popup_h = 138
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_goto(mut self) -> None:
        var loc = parse_location(str_strip(self.goto_text))
        if loc[0] == 0:
            self.goto_msg = self._tr("Use line or line:column")
            self.draw_popup()
            return
        var line = min(loc[0], scintilla.get_line_count())
        self._push_nav()
        self.close_popup()
        host.sci_goto(max(0, line - 1), max(0, loc[1] - 1))
        host.sci_focus()
        self._poll_caret()
        self.status_msg = self._tr("Line ") + String(line) + ":" + String(self.tabs[self.active].col)
        self.dirty = True

    def _request_quit(mut self) -> None:
        if self.popup_kind > 0:
            self.close_popup()
        var any_dirty = False
        for k in range(len(self.tabs)):
            if self.tabs[k].dirty:
                any_dirty = True
        if any_dirty:
            var r = host.confirm(
                self._tr("Unsaved changes"),
                self._tr("You have unsaved changes.\n\nYes = save all and exit\nNo = discard and exit\nCancel = keep working"),
            )
            if r < 0:
                return
            if r == 1:
                for k in range(len(self.tabs)):
                    if not self.tabs[k].dirty:
                        continue
                    if self.active != k:
                        self.activate(k)
                    if self.tabs[k].untitled or self.tabs[k].path.byte_length() == 0:
                        if not self.save_as_active():
                            return
                    else:
                        if not self.save_active():
                            return
        self.live.close()
        self.updater.close()
        self._close_debug()
        if self.job_active() and self.job.id > 0:
            kill_job(self.job)
            host.proc_close(self.job.id)
            self.job = empty_job()
        self.tests.cleanup()
        if self.term_on:
            host.term_stop()
            self.term_on = False
        self.settings.window_w = self.w
        self.settings.window_h = self.h
        self.settings.sidebar_open = self.sidebar_open
        self.settings.panel_open = self.panel_open
        self.settings.bottom_tab = self.bottom_tab
        save_settings(self.settings)
        self._save_session_state()
        self._release_editors()
        clear_recovery()
        clear_lock()
        self.quit_requested = True

    # --------------------------------------------------------------- input

    def _cursor_for_action(self, a: Int) -> Int:
        if a == A_DRAG_SPLIT:
            return host.CURSOR_SIZENS if self.split_down else host.CURSOR_SIZEWE
        if a == A_DRAG_SIDEBAR:
            return host.CURSOR_SIZEWE
        if a == A_DRAG_PANEL:
            return host.CURSOR_SIZENS
        if (
            a == A_FIND_FIELD
            or a == A_REPL_FIELD
            or a == A_SEARCH_FIELD
            or a == A_TERM_FIELD
            or a == A_GIT_MSG_FIELD
            or a == A_GIT_LOG_FILTER
            or a == A_WEL_FILTER
            or a == A_PALETTE_FIELD
            or a == A_GIT_POPUP_SEARCH
            or a == A_SET_SEARCH
            or a == A_DLG_ACCENT_FIELD
            or a == A_DLG_FIELD_SDK
            or a == A_DLG_FIELD_FONT
            or a == A_GOTO_FIELD
            or a == A_CLONE_FIELD
            or a == A_RENAME_FIELD
            or a == A_FILE_INPUT_FIELD
            or a == A_EXTRACT_FIELD
            or a == A_FIF_FIELD_Q
            or a == A_FIF_FIELD_R
            or a == A_FIF_FIELD_MASK
            or a == A_RUN_CFG_FIELD
        ):
            return host.CURSOR_IBEAM
        if a == A_GITHUB:
            return host.CURSOR_HAND
        return host.CURSOR_ARROW

    def _set_hover_cursor(self) -> None:
        if self.hot < 0 or self.hot >= len(self.hits):
            host.set_cursor(host.CURSOR_ARROW)
            return
        host.set_cursor(self._cursor_for_action(self.hits[self.hot].action))

    def _check_external_changes(mut self) -> None:
        var now = host.time_ms()
        if now - self.ext_check_ms < 1500:
            return
        self.ext_check_ms = now
        if not self.has_tab():
            return
        var idx = self.active
        var path = self.tabs[idx].path
        if path.byte_length() == 0:
            return
        var mt = host.fs_mtime(path)
        if mt == 0 or mt == self.tabs[idx].mtime:
            return
        if self.tabs[idx].dirty:
            self.status_msg = self.tabs[idx].name + self._tr(" changed on disk (unsaved edits kept — Ctrl+S to resolve)")
            self.dirty = True
            return
        self.tabs[idx].mtime = mt
        if host.fs_is_binary(path) != 0:
            self.status_msg = self._tr("Skipped reload of ") + self.tabs[idx].name + self._tr(" (binary or UTF-16)")
            self.dirty = True
            return
        self._sync_clean_tab(idx, strip_bom(host.fs_read(path)), mt)
        self.status_msg = self.tabs[idx].name + self._tr(" reloaded from disk")
        self.dirty = True

    def _tab_drag_begin(mut self, x: Int, idx: Int) -> None:
        self.tab_drag_idx = idx
        self.tab_drag_x = x
        self.tab_drag_active = True

    def _tab_drag_move(mut self) -> None:
        if not self.tab_drag_active or self.tab_drag_idx < 0:
            return
        var nt = len(self.tabs)
        if nt < 2:
            return
        var shift = (self.mx - self.tab_drag_x) // max(1, self.tab_drag_tw)
        if shift == 0:
            return
        var target = clamp_int(self.tab_drag_idx + shift, 0, nt - 1)
        if target == self.tab_drag_idx:
            return
        var moving = self.tabs[self.tab_drag_idx].copy()
        var rest = List[Tab]()
        for k in range(nt):
            if k != self.tab_drag_idx:
                rest.append(self.tabs[k].copy())
        var out = List[Tab]()
        for k in range(nt):
            if k == target:
                out.append(moving)
            elif k < target:
                out.append(rest[k].copy())
            else:
                out.append(rest[k - 1].copy())
        self.tabs = out^
        var act = self.active
        if act == self.tab_drag_idx:
            act = target
        elif self.tab_drag_idx < target and act > self.tab_drag_idx and act <= target:
            act -= 1
        elif self.tab_drag_idx > target and act >= target and act < self.tab_drag_idx:
            act += 1
        self.active = act
        self.tab_drag_idx = target
        self.tab_drag_x = self.mx
        self.dirty = True

    def _drag_move(mut self) -> None:
        if self.drag == 5:
            var delta = self.my - self.drag_y if self.split_down else self.mx - self.drag_x
            self.split_ratio = clamp_int(self.drag_val + delta * 1000 // max(1, self.split_extent), 100, 900)
            self.dirty = True
        elif self.drag == 1:
            var nw = clamp_int(self.drag_val + (self.mx - self.drag_x), 170, max(190, self.w - STRIPE_W - RIGHT_STRIPE_W - 360))
            if nw != self.sidebar_w:
                self.sidebar_w = nw
                self.dirty = True
        elif self.drag == 2:
            var body = self.h - SB_H - HEADER_H - ISLAND_GAP * 2
            var maxh = max(90, body - 160)
            var nh = clamp_int(self.drag_val - (self.my - self.drag_y), 90, maxh)
            if nh != self.panel_h:
                self.panel_h = nh
                self.dirty = True
        elif self.drag == 3:
            # Custom vertical scrollbar thumb drag
            var avail = max(1, self.vtrack_h - self.vthumb_h)
            var max_first = max(0, self.vscroll_total - 1)
            var dy = self.my - self.drag_y
            var nl = clamp_int(self.drag_val + (dy * max_first) // avail, 0, max_first)
            host.sci_target(0)
            host.sci_set_scroll(nl, -1)
            self.vscroll_first = nl
            self.dirty = True
        elif self.drag == 4:
            # Custom horizontal scrollbar thumb drag
            var avail = max(1, self.htrack_w - self.hthumb_w)
            var max_off = max(0, self.hscroll_width - self.hscroll_vw)
            var dx = self.mx - self.drag_x
            var nx = clamp_int(self.drag_val + (dx * max_off) // avail, 0, max_off)
            host.sci_target(0)
            host.sci_set_scroll(-1, nx)
            self.hscroll_xoff = nx
            self.dirty = True

    def _on_wheel(mut self, x: Int, y: Int, delta: Int) -> None:
        var step = -3 if delta > 0 else 3
        var body_top = HEADER_H
        var body_bottom = self.h - SB_H
        var ed_x = STRIPE_W + (self.sidebar_w if (self.sidebar_open and self.w >= 760) else 0)
        # Left tool window scroll
        if self.sidebar_open and x >= STRIPE_W and x < ed_x and y >= body_top and y < body_bottom:
            if self.left_tab == LEFT_PROJECT:
                self.tree_scroll = max(0, self.tree_scroll + step)
            elif self.left_tab == LEFT_GIT:
                self.git_scroll = max(0, self.git_scroll + step)
            else:
                self.struct_scroll = max(0, self.struct_scroll + step)
            self.dirty = True
            return
        # Bottom tool window scroll
        var panel_y = body_bottom - self.panel_h_cur
        if self.panel_open and x >= STRIPE_W and y >= panel_y and y < body_bottom:
            if self.bottom_tab == BOT_PROBLEMS:
                self.diag_scroll = max(0, self.diag_scroll + step)
            elif self.bottom_tab == BOT_DEBUG:
                if x < STRIPE_W + (self.w - STRIPE_W - RIGHT_STRIPE_W) * 36 // 100:
                    self.debug.frame_scroll = max(0, self.debug.frame_scroll + step)
                else:
                    self.debug.var_scroll = max(0, self.debug.var_scroll + step)
            elif self.bottom_tab == BOT_RUN:
                var tree_w = self._test_tree_width(self.w - STRIPE_W - RIGHT_STRIPE_W - 34)
                if self.job.kind == JOB_TEST and len(self.tests.summary.cases) > 0 and x < STRIPE_W + 34 + tree_w:
                    self.tests.scroll = max(0, self.tests.scroll + step)
                else:
                    self.output_stick = False
                    self.output_scroll = max(0, self.output_scroll + step)
            elif self.bottom_tab == BOT_TERMINAL:
                self.term_stick = False
                self.term_scroll = max(0, self.term_scroll + step)
            elif self.bottom_tab == BOT_SEARCH:
                self.search_scroll = max(0, self.search_scroll + step)
            elif self.bottom_tab == BOT_GIT:
                var ws_w = max(200, self.w - STRIPE_W - RIGHT_STRIPE_W)
                if x > STRIPE_W + ws_w - 280:
                    self.git_commit_files_scroll = max(0, self.git_commit_files_scroll + step)
                else:
                    self.git_log_scroll = max(0, self.git_log_scroll + step)
            elif self.bottom_tab == BOT_EMIT:
                self.emit_scroll = max(0, self.emit_scroll + step)
            elif self.bottom_tab == BOT_TODO:
                self.todo_scroll = max(0, self.todo_scroll + step)
            self.dirty = True

    def _main_mouse_down(mut self, x: Int, y: Int, btn: Int, clicks: Int) -> None:
        self.mx = x
        self.my = y
        if self.popup_kind == POPUP_COMPLETE or self.popup_kind == POPUP_HOVER or self.popup_kind == POPUP_SIG:
            self.close_popup()
        if btn == 2:
            # Middle-click on Editor Tab closes it (PyCharm standard)
            var midx = find_hit(self.hits, x, y)
            if midx >= 0 and (self.hits[midx].action == A_TAB or self.hits[midx].action == A_TAB_CLOSE):
                self.close_tab(self.hits[midx].arg)
            return
        if btn == 1:
            if self.has_tab() and x >= self.sci_x and x < self.sci_x + self.sci_w + VSCROLL_W and y >= self.sci_y and y < self.sci_y + self.sci_h:
                self.open_editor_context_menu(x, y)
                return
            var ridx = find_hit(self.hits, x, y)
            if ridx >= 0:
                var rh = self.hits[ridx].copy()
                if rh.action == A_TREE:
                    self.ctx_tree_idx = rh.arg
                    self.open_context_menu_kind(21, x, y)
                    return
                if rh.action == A_TAB or rh.action == A_TAB_CLOSE:
                    self.ctx_tab_idx = rh.arg
                    self.open_context_menu_kind(22, x, y)
                    return
            # Right-click empty space in Project tree sidebar -> New File / New Dir
            var ed_x = STRIPE_W + (self.sidebar_w if (self.sidebar_open and self.w >= 760) else 0)
            if self.sidebar_open and self.left_tab == LEFT_PROJECT and x >= STRIPE_W and x < ed_x and y >= HEADER_H + TABBAR_H:
                self.ctx_tree_idx = -1
                self.open_context_menu_kind(21, x, y)
            return
        if btn != 0:
            return
        var idx = find_hit(self.hits, x, y)
        if idx < 0:
            if self.find_focus != 0 or self.search_focus or self.term_focus or self.git_msg_focus or self.git_log_filter_focus:
                self.find_focus = 0
                self.search_focus = False
                self.term_focus = False
                self.git_msg_focus = False
                self.git_log_filter_focus = False
                self.dirty = True
            return
        var h = self.hits[idx].copy()
        if h.action == A_GIT_MSG_FIELD:
            self.tool_layout.last_side = True
        elif h.action == A_SEARCH_FIELD or h.action == A_TERM_FIELD or h.action == A_GIT_LOG_FILTER:
            self.tool_layout.last_side = False
        if h.action != A_SEARCH_FIELD and h.action != A_SEARCH_CASE and h.action != A_SEARCH_RUN and h.action != A_SEARCH_CLEAR and h.action != A_SEARCH_HIT:
            self.search_focus = False
        if h.action != A_TERM_FIELD and h.action != A_TERM_CLEAR and h.action != A_TERM_RESTART:
            self.term_focus = False
        if h.action != A_GIT_MSG_FIELD and h.action != A_GIT_COMMIT and h.action != A_GIT_COMMIT_PUSH and h.action != A_GIT_AMEND and h.action != A_GIT_STAGE_ALL:
            self.git_msg_focus = False
        if h.action != A_GIT_LOG_FILTER:
            self.git_log_filter_focus = False
        if h.action != A_FIND_FIELD and h.action != A_REPL_FIELD and h.action != A_FIND_CASE and h.action != A_FIND_WORD and h.action != A_FIND_SELECTION and h.action != A_FIND_SELECT_ALL and h.action != A_FIND_REGEX and h.action != A_FIND_NEXT and h.action != A_FIND_PREV and h.action != A_FIND_CLOSE and h.action != A_REPLACE_ONE and h.action != A_REPLACE_ALL:
            self.find_focus = 0
        if h.action == A_DRAG_SPLIT:
            self.drag = 5
            self.drag_x = x
            self.drag_y = y
            self.drag_val = self.split_ratio
            return
        if h.action == A_DRAG_SIDEBAR:
            self.drag = 1
            self.drag_x = x
            self.drag_val = self.sidebar_w
            return
        if h.action == A_DRAG_PANEL:
            self.drag = 2
            self.drag_y = y
            self.drag_val = self.panel_h_cur
            return
        if h.action == A_VSCROLL_THUMB:
            self.drag = 3
            self.drag_y = y
            self.drag_val = self.vscroll_first
            return
        if h.action == A_VSCROLL_TRACK:
            var frac = Float32(clamp_int(y - self.vtrack_y, 0, max(1, self.vtrack_h))) / Float32(max(1, self.vtrack_h))
            var nl = Int(frac * Float32(max(0, self.vscroll_total - 1)))
            host.sci_target(0)
            host.sci_set_scroll(nl, -1)
            self.vscroll_first = nl
            self.dirty = True
            return
        if h.action == A_HSCROLL_THUMB:
            self.drag = 4
            self.drag_x = x
            self.drag_val = self.hscroll_xoff
            return
        if h.action == A_HSCROLL_TRACK:
            var frac = Float32(clamp_int(x - self.htrack_x, 0, max(1, self.htrack_w))) / Float32(max(1, self.htrack_w))
            var nx = Int(frac * Float32(max(0, self.hscroll_width - self.hscroll_vw)))
            host.sci_target(0)
            host.sci_set_scroll(-1, nx)
            self.hscroll_xoff = nx
            self.dirty = True
            return
        if h.action == A_TAB:
            if clicks == 2:
                self._toggle_tools()
                return
            self._tab_drag_begin(x, h.arg)
            self._dispatch(h.action, h.arg)
            return
        if h.action != A_NONE:
            self._dispatch(h.action, h.arg)

    def _popup_mouse_move(mut self, x: Int, y: Int) -> None:
        self.popup_mx = x
        self.popup_my = y
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            host.set_cursor(host.CURSOR_ARROW)
            if self.popup_kind == POPUP_MENU and self.menu_strip_open and y < 0:
                var main_x = self.popup_x + x
                var main_y = self.popup_y + y
                var hi = find_hit(self.hits, main_x, main_y)
                if hi >= 0:
                    var act = self.hits[hi].action
                    if act >= A_MENU_FILE and act <= A_MENU_HELP:
                        var mw = act - A_MENU_FILE
                        if mw != self.menu_which:
                            self.open_menu(mw, self.hits[hi].arg)
                            return
            var idx = self._menu_item_at(y)
            if idx >= 0 and (self.popup_items[idx].kind == 1 or self.popup_items[idx].kind == 3 or not self.popup_items[idx].enabled):
                idx = -1
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()
        elif (
            self.popup_kind == POPUP_COMPLETE
            or self.popup_kind == POPUP_PALETTE
            or self.popup_kind == POPUP_STRUCTURE
            or self.popup_kind == POPUP_INTENTIONS
            or self.popup_kind == POPUP_BOOKMARKS
            or self.popup_kind == POPUP_GENERATE
            or self.popup_kind == POPUP_SURROUND
            or self.popup_kind == POPUP_REFACTOR
            or self.popup_kind == POPUP_CLIPBOARD
        ):
            var idx = find_hit(self.popup_hits, x, y)
            host.set_cursor(self._cursor_for_action(self.popup_hits[idx].action) if idx >= 0 else host.CURSOR_ARROW)
            if idx >= 0:
                var h = self.popup_hits[idx].copy()
                if (
                    h.action == A_COMPLETE_PICK
                    or h.action == A_PALETTE_PICK
                    or h.action == A_STRUCT_POPUP_PICK
                    or h.action == A_INTENTION_PICK
                    or h.action == A_BOOKMARK_PICK
                    or h.action == A_GENERATE_PICK
                    or h.action == A_SURROUND_PICK
                    or h.action == A_REFACTOR_PICK
                    or h.action == A_CLIPBOARD_PICK
                ) and h.arg != self.popup_hot:
                    self.popup_hot = h.arg
                    self.draw_popup()
        elif self.popup_kind == POPUP_HOVER:
            self.hover_in_popup = True
            self.hover_hide_at_ms = 0
            var idx = find_hit(self.popup_hits, x, y)
            host.set_cursor(host.CURSOR_HAND if idx >= 0 else host.CURSOR_ARROW)
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()
            return
        elif self.popup_kind == POPUP_SIG:
            host.set_cursor(host.CURSOR_ARROW)
            return
        elif self.popup_kind >= POPUP_SETTINGS:
            var idx = find_hit(self.popup_hits, x, y)
            host.set_cursor(self._cursor_for_action(self.popup_hits[idx].action) if idx >= 0 else host.CURSOR_ARROW)
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()
        else:
            host.set_cursor(host.CURSOR_ARROW)

    def _popup_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        if btn != 0 or self.popup_kind == 0:
            return
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            if x < 0 or y < 0 or x >= self.popup_w or y >= self.popup_h:
                if self.popup_kind == POPUP_MENU and self.menu_strip_open and y < 0:
                    var main_x = self.popup_x + x
                    var main_y = self.popup_y + y
                    var hi = find_hit(self.hits, main_x, main_y)
                    if hi >= 0:
                        var act = self.hits[hi].action
                        if act >= A_MENU_FILE and act <= A_MENU_HELP:
                            var mw = act - A_MENU_FILE
                            if mw != self.menu_which:
                                self.open_menu(mw, self.hits[hi].arg)
                                return
                            # If hover just switched to this menu, don't immediately slam it shut on click!
                            if host.time_ms() - self.menu_switched_ms < 450:
                                return
                self.close_popup()
                return
            var idx = self._menu_item_at(y)
            if idx >= 0 and self.popup_items[idx].enabled and self.popup_items[idx].kind != 1 and self.popup_items[idx].kind != 3:
                var act = self.popup_items[idx].action
                var arg = self.popup_items[idx].arg
                if self.popup_kind == POPUP_MENU and self.menu_which < 20 and self.menu_strip_open and not self.settings.menu_bar:
                    self.menu_strip_open = False
                self.close_popup()
                self._dispatch(act, arg)
            return
        if x < 0 or y < 0 or x >= self.popup_w or y >= self.popup_h:
            self.close_popup()
            return
        var idx = find_hit(self.popup_hits, x, y)
        if idx >= 0:
            var h = self.popup_hits[idx].copy()
            if h.action != A_NONE:
                self._dispatch(h.action, h.arg)

    def _dialog_key(mut self, vk: Int, mods: Int) -> None:
        var ctrl = (mods & host.MOD_CTRL) != 0
        if self.popup_kind == POPUP_GIT_BRANCHES:
            if ctrl and vk == 86:  # Ctrl+V
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    if self.git_popup_mode != 0:
                        self.git_popup_input += clip
                        self.git_popup_msg = ""
                    else:
                        self.git_popup_query += clip
                        self.git_popup_scroll = 0
                    self.draw_popup()
                return
            if ctrl and vk == 65:  # Ctrl+A clear
                if self.git_popup_mode != 0:
                    self.git_popup_input = ""
                    self.git_popup_msg = ""
                else:
                    self.git_popup_query = ""
                    self.git_popup_scroll = 0
                self.draw_popup()
                return
            if vk == host.VK_ESCAPE:
                if self.git_popup_mode != 0:
                    self.git_popup_mode = 0
                    self.git_popup_msg = ""
                    self.draw_popup()
                else:
                    self.close_popup()
            elif vk == host.VK_RETURN:
                if self.git_popup_mode != 0:
                    self._git_popup_submit()
                else:
                    # Pick first matching branch or action on Enter if query is non-empty
                    var q = str_strip(self.git_popup_query).lower()
                    if q.byte_length() > 0:
                        for i in range(len(self.git.local_branches)):
                            if str_find(self.git.local_branches[i].lower(), q) >= 0:
                                self._dispatch(A_GIT_CHECKOUT_LOCAL, i)
                                return
                        for i in range(len(self.git.remote_branches)):
                            if str_find(self.git.remote_branches[i].lower(), q) >= 0:
                                self._dispatch(A_GIT_CHECKOUT_REMOTE, i)
                                return
            elif vk == host.VK_BACK:
                if self.git_popup_mode != 0:
                    self.git_popup_input = utf8_pop(self.git_popup_input)
                    self.git_popup_msg = ""
                else:
                    self.git_popup_query = utf8_pop(self.git_popup_query)
                    self.git_popup_scroll = 0
                self.draw_popup()
            return
        if self.popup_kind == POPUP_ABOUT:
            if vk == host.VK_ESCAPE or vk == host.VK_RETURN or vk == host.VK_SPACE:
                self.close_popup()
            return
        if self.popup_kind == POPUP_UPDATE:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                self.update_notes_scroll = max(0, self.update_notes_scroll - 1)
                self.draw_popup()
            elif vk == host.VK_DOWN:
                self.update_notes_scroll += 1
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RECENT_FILES:
            var flist = self._recent_filtered_files()
            var n_rf = len(flist)
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.recent_query += clip
                    self.popup_hot = 0
                    self.recent_scroll = 0
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.recent_query = ""
                self.popup_hot = 0
                self.recent_scroll = 0
                self.draw_popup()
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP and n_rf > 0:
                self.popup_hot = (self.popup_hot - 1 + n_rf) % n_rf
                if self.popup_hot < self.recent_scroll:
                    self.recent_scroll = self.popup_hot
                self.draw_popup()
            elif vk == host.VK_DOWN and n_rf > 0:
                self.popup_hot = (self.popup_hot + 1) % n_rf
                if self.popup_hot >= self.recent_scroll + 10:
                    self.recent_scroll = max(0, self.popup_hot - 9)
                self.draw_popup()
            elif vk == host.VK_RETURN and n_rf > 0:
                self._dispatch(A_RECENT_PICK_FILE, clamp_int(self.popup_hot, 0, n_rf - 1))
            elif vk == host.VK_BACK:
                self.recent_query = utf8_pop(self.recent_query)
                self.popup_hot = 0
                self.recent_scroll = 0
                self.draw_popup()
            return
        if self.popup_kind == POPUP_GENERATE:
            var n_g = len(self.gen_opts)
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP and n_g > 0:
                self.popup_hot = (self.popup_hot - 1 + n_g) % n_g
                self.draw_popup()
            elif vk == host.VK_DOWN and n_g > 0:
                self.popup_hot = (self.popup_hot + 1) % n_g
                self.draw_popup()
            elif vk == host.VK_RETURN and n_g > 0:
                self._apply_generate(self.popup_hot)
            return
        if self.popup_kind == POPUP_SURROUND:
            var n_s = len(self.sur_opts)
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP and n_s > 0:
                self.popup_hot = (self.popup_hot - 1 + n_s) % n_s
                self.draw_popup()
            elif vk == host.VK_DOWN and n_s > 0:
                self.popup_hot = (self.popup_hot + 1) % n_s
                self.draw_popup()
            elif vk == host.VK_RETURN and n_s > 0:
                self._apply_surround(self.popup_hot)
            elif vk >= 49 and vk <= 55:
                var di = vk - 49
                if di < n_s:
                    self._apply_surround(di)
            return
        if self.popup_kind == POPUP_REFACTOR:
            var n_r = len(self.ref_opts)
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP and n_r > 0:
                self.popup_hot = (self.popup_hot - 1 + n_r) % n_r
                self.draw_popup()
            elif vk == host.VK_DOWN and n_r > 0:
                self.popup_hot = (self.popup_hot + 1) % n_r
                self.draw_popup()
            elif vk == host.VK_RETURN and n_r > 0:
                self._dispatch(A_REFACTOR_PICK, self.popup_hot)
            return
        if self.popup_kind == POPUP_EXTRACT_INPUT:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.extract_name += clip
                    self.extract_msg = ""
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.extract_name = ""
                self.extract_msg = ""
                self.draw_popup()
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_extract()
            elif vk == host.VK_BACK:
                self.extract_name = utf8_pop(self.extract_name)
                self.extract_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_CLIPBOARD:
            var n_c = len(self.clip_history)
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP and n_c > 0:
                self.popup_hot = (self.popup_hot - 1 + n_c) % n_c
                self.draw_popup()
            elif vk == host.VK_DOWN and n_c > 0:
                self.popup_hot = (self.popup_hot + 1) % n_c
                self.draw_popup()
            elif vk == host.VK_RETURN and n_c > 0:
                self._apply_clipboard_pick(self.popup_hot)
            return
        if self.popup_kind == POPUP_FIND_IN_FILES:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    if self.fif_focus == 1:
                        self.fif_query += clip
                        self._fif_run()
                    elif self.fif_focus == 2:
                        self.fif_replace += clip
                    elif self.fif_focus == 3:
                        self.fif_mask += clip
                        self._fif_run()
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                if self.fif_focus == 1:
                    self.fif_query = ""
                    self._fif_run()
                elif self.fif_focus == 2:
                    self.fif_replace = ""
                elif self.fif_focus == 3:
                    self.fif_mask = ""
                    self._fif_run()
                self.draw_popup()
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_TAB:
                if self.fif_replace_mode:
                    self.fif_focus = (self.fif_focus % 3) + 1
                else:
                    self.fif_focus = 3 if self.fif_focus == 1 else 1
                self.draw_popup()
            elif vk == host.VK_UP and len(self.fif_matches) > 0:
                self.fif_sel = (self.fif_sel - 1 + len(self.fif_matches)) % len(self.fif_matches)
                if self.fif_sel < self.fif_scroll:
                    self.fif_scroll = self.fif_sel
                self.draw_popup()
            elif vk == host.VK_DOWN and len(self.fif_matches) > 0:
                self.fif_sel = (self.fif_sel + 1) % len(self.fif_matches)
                if self.fif_sel >= self.fif_scroll + 8:
                    self.fif_scroll = max(0, self.fif_sel - 7)
                self.draw_popup()
            elif vk == host.VK_RETURN:
                if len(self.fif_matches) > 0 and self.fif_sel >= 0 and self.fif_sel < len(self.fif_matches):
                    var m = self.fif_matches[self.fif_sel].copy()
                    self.close_popup()
                    self._push_nav()
                    self.open_path(m.path)
                    host.sci_goto(max(0, m.line - 1), max(0, m.col - 1))
                    host.sci_focus()
                else:
                    self._fif_run()
                    self.draw_popup()
            elif vk == host.VK_BACK:
                if self.fif_focus == 1:
                    self.fif_query = utf8_pop(self.fif_query)
                    self._fif_run()
                elif self.fif_focus == 2:
                    self.fif_replace = utf8_pop(self.fif_replace)
                elif self.fif_focus == 3:
                    self.fif_mask = utf8_pop(self.fif_mask)
                    self._fif_run()
                self.draw_popup()
            return
        if self.popup_kind == POPUP_QUICK_DEF:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._dispatch(A_QUICK_DEF_GOTO, 0)
            return
        if self.popup_kind == POPUP_NOTIFICATIONS:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            return
        if self.popup_kind == POPUP_BREAKPOINTS:
            self._bp_key(vk, mods)
            return
        if self.popup_kind == POPUP_RUN_CONFIG:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._dispatch(A_RUN_CFG_SAVE, 0)
            elif vk == host.VK_TAB:
                self.rc_edit_focus = (self.rc_edit_focus % 4) + 1
                self.draw_popup()
            elif self.rc_edit_sel >= 0 and self.rc_edit_sel < len(self.run_configs):
                if ctrl and vk == 86:
                    var clip = _clipboard_single_line()
                    if clip.byte_length() > 0:
                        if self.rc_edit_focus == 1:
                            self.run_configs[self.rc_edit_sel].name += clip
                        elif self.rc_edit_focus == 2:
                            self.run_configs[self.rc_edit_sel].script_path += clip
                        elif self.rc_edit_focus == 3:
                            self.run_configs[self.rc_edit_sel].args += clip
                        elif self.rc_edit_focus == 4:
                            self.run_configs[self.rc_edit_sel].work_dir += clip
                        self.draw_popup()
                elif ctrl and vk == 65:
                    if self.rc_edit_focus == 1:
                        self.run_configs[self.rc_edit_sel].name = ""
                    elif self.rc_edit_focus == 2:
                        self.run_configs[self.rc_edit_sel].script_path = ""
                    elif self.rc_edit_focus == 3:
                        self.run_configs[self.rc_edit_sel].args = ""
                    elif self.rc_edit_focus == 4:
                        self.run_configs[self.rc_edit_sel].work_dir = ""
                    self.draw_popup()
                elif vk == host.VK_BACK:
                    if self.rc_edit_focus == 1:
                        self.run_configs[self.rc_edit_sel].name = utf8_pop(self.run_configs[self.rc_edit_sel].name)
                    elif self.rc_edit_focus == 2:
                        self.run_configs[self.rc_edit_sel].script_path = utf8_pop(self.run_configs[self.rc_edit_sel].script_path)
                    elif self.rc_edit_focus == 3:
                        self.run_configs[self.rc_edit_sel].args = utf8_pop(self.run_configs[self.rc_edit_sel].args)
                    elif self.rc_edit_focus == 4:
                        self.run_configs[self.rc_edit_sel].work_dir = utf8_pop(self.run_configs[self.rc_edit_sel].work_dir)
                    self.draw_popup()
            return
        if self.popup_kind == POPUP_PALETTE:
            var shift = (mods & host.MOD_SHIFT) != 0
            var binding = self.keymap.command(vk, mods)
            var scope = binding[1] if binding[0] == A_PALETTE_OPEN else -1
            if scope >= 0 or vk == host.VK_TAB:
                self.palette_scope = scope if scope >= 0 else next_scope(self.palette_scope, shift)
                self._palette_refresh()
            elif ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.palette_query = clip if self.palette_select_all else self.palette_query + clip
                    self.palette_select_all = False
                    self._palette_refresh()
            elif ctrl and vk == 65:
                self.palette_select_all = self.palette_query.byte_length() > 0
                self.draw_popup()
            elif vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._palette_pick(self.popup_hot)
            elif vk == host.VK_BACK or (vk == host.VK_DELETE and self.palette_select_all):
                self.palette_query = "" if self.palette_select_all else utf8_pop(self.palette_query)
                self.palette_select_all = False
                self._palette_refresh()
            elif len(self.palette_items) > 0:
                var count = len(self.palette_items)
                var page = max(1, (self.popup_h - 88) // 29)
                if vk == host.VK_HOME or (ctrl and vk == host.VK_UP):
                    self.popup_hot = 0
                elif vk == host.VK_END or (ctrl and vk == host.VK_DOWN):
                    self.popup_hot = count - 1
                elif vk == host.VK_UP or vk == host.VK_DOWN:
                    self.popup_hot = (self.popup_hot + (count - 1 if vk == host.VK_UP else 1)) % count
                elif vk == host.VK_PRIOR or vk == host.VK_NEXT:
                    self.popup_hot = clamp_int(self.popup_hot + (-page if vk == host.VK_PRIOR else page), 0, count - 1)
                else:
                    return
                self.palette_scroll = clamp_int(self.palette_scroll, max(0, self.popup_hot - page + 1), self.popup_hot)
                self.draw_popup()
            return
        if self.popup_kind == POPUP_STRUCTURE:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.struct_query += clip
                    self._structure_refilter()
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.struct_query = ""
                self._structure_refilter()
                self.draw_popup()
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                if len(self.struct_filtered) > 0:
                    self.popup_hot = (self.popup_hot - 1 + len(self.struct_filtered)) % len(self.struct_filtered)
                    var vis_s = max(1, (self.popup_h - 94) // 26)
                    if self.popup_hot < self.struct_popup_scroll:
                        self.struct_popup_scroll = self.popup_hot
                    elif self.popup_hot >= self.struct_popup_scroll + vis_s:
                        self.struct_popup_scroll = max(0, self.popup_hot - vis_s + 1)
                    self.draw_popup()
            elif vk == host.VK_DOWN:
                if len(self.struct_filtered) > 0:
                    self.popup_hot = (self.popup_hot + 1) % len(self.struct_filtered)
                    var vis_s = max(1, (self.popup_h - 94) // 26)
                    if self.popup_hot < self.struct_popup_scroll:
                        self.struct_popup_scroll = self.popup_hot
                    elif self.popup_hot >= self.struct_popup_scroll + vis_s:
                        self.struct_popup_scroll = max(0, self.popup_hot - vis_s + 1)
                    self.draw_popup()
            elif vk == host.VK_RETURN:
                self._structure_pick(self.popup_hot)
            elif vk == host.VK_BACK:
                self.struct_query = utf8_pop(self.struct_query)
                self._structure_refilter()
                self.draw_popup()
            return
        if self.popup_kind == POPUP_INTENTIONS:
            var n_int = len(self.intentions)
            var vis_i = min(n_int, 7)
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                if n_int > 0:
                    self.popup_hot = (self.popup_hot - 1 + n_int) % n_int
                    if self.popup_hot < self.intentions_scroll:
                        self.intentions_scroll = self.popup_hot
                    elif self.popup_hot >= self.intentions_scroll + vis_i:
                        self.intentions_scroll = max(0, self.popup_hot - vis_i + 1)
                    self.draw_popup()
            elif vk == host.VK_DOWN:
                if n_int > 0:
                    self.popup_hot = (self.popup_hot + 1) % n_int
                    if self.popup_hot < self.intentions_scroll:
                        self.intentions_scroll = self.popup_hot
                    elif self.popup_hot >= self.intentions_scroll + vis_i:
                        self.intentions_scroll = max(0, self.popup_hot - vis_i + 1)
                    self.draw_popup()
            elif vk == host.VK_HOME:
                if n_int > 0:
                    self.popup_hot = 0
                    self.intentions_scroll = 0
                    self.draw_popup()
            elif vk == host.VK_END:
                if n_int > 0:
                    self.popup_hot = n_int - 1
                    self.intentions_scroll = max(0, n_int - vis_i)
                    self.draw_popup()
            elif vk == host.VK_RETURN:
                self._apply_intention(self.popup_hot)
            return
        if self.popup_kind == POPUP_BOOKMARKS:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                if len(self.bookmarks) > 0:
                    self.popup_hot = (self.popup_hot - 1 + len(self.bookmarks)) % len(self.bookmarks)
                    var vis_b = max(1, (self.popup_h - 54) // 32)
                    if self.popup_hot < self.bookmark_scroll:
                        self.bookmark_scroll = self.popup_hot
                    elif self.popup_hot >= self.bookmark_scroll + vis_b:
                        self.bookmark_scroll = max(0, self.popup_hot - vis_b + 1)
                    self.draw_popup()
            elif vk == host.VK_DOWN:
                if len(self.bookmarks) > 0:
                    self.popup_hot = (self.popup_hot + 1) % len(self.bookmarks)
                    var vis_b = max(1, (self.popup_h - 54) // 32)
                    if self.popup_hot < self.bookmark_scroll:
                        self.bookmark_scroll = self.popup_hot
                    elif self.popup_hot >= self.bookmark_scroll + vis_b:
                        self.bookmark_scroll = max(0, self.popup_hot - vis_b + 1)
                    self.draw_popup()
            elif vk == host.VK_RETURN:
                self._dispatch(A_BOOKMARK_PICK, self.popup_hot)
            elif vk == host.VK_DELETE:
                self._dispatch(A_BOOKMARK_DEL, self.popup_hot)
            return
        if self.popup_kind == POPUP_FILE_INPUT:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.file_input_text += clip
                    self.file_input_msg = ""
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.file_input_text = ""
                self.file_input_msg = ""
                self.draw_popup()
                return
            if ctrl and vk == 67:
                host.clipboard_set(self.file_input_text)
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_file_input()
            elif vk == host.VK_BACK:
                self.file_input_text = utf8_pop(self.file_input_text)
                self.file_input_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_DIFF:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                self.diff_scroll = max(0, self.diff_scroll - 3)
                self.draw_popup()
            elif vk == host.VK_DOWN:
                self.diff_scroll += 3
                self.draw_popup()
            elif vk == host.VK_PRIOR:
                self.diff_scroll = max(0, self.diff_scroll - 16)
                self.draw_popup()
            elif vk == host.VK_NEXT:
                self.diff_scroll += 16
                self.draw_popup()
            return
        if self.popup_kind == POPUP_OPEN_PROJECT:
            if vk == host.VK_ESCAPE:
                self._dispatch(A_OPEN_PROJ_CANCEL, 0)
            elif vk == host.VK_RETURN:
                self._dispatch(A_OPEN_PROJ_THIS, 0)
            return
        if self.popup_kind == POPUP_GOTO:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                var changed_g = False
                for i in range(clip.byte_length()):
                    var b = Int(clip.unsafe_ptr()[i])
                    if (b >= 48 and b <= 57) or b == 58:
                        self.goto_text = utf8_append(self.goto_text, b)
                        changed_g = True
                if changed_g:
                    self.goto_msg = ""
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.goto_text = ""
                self.goto_msg = ""
                self.draw_popup()
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_goto()
            elif vk == host.VK_BACK:
                self.goto_text = utf8_pop(self.goto_text)
                self.goto_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_CLONE:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.clone_text += clip
                    self.clone_msg = ""
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.clone_text = ""
                self.clone_msg = ""
                self.draw_popup()
                return
            if ctrl and vk == 67:
                host.clipboard_set(self.clone_text)
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_clone()
            elif vk == host.VK_BACK:
                self.clone_text = utf8_pop(self.clone_text)
                self.clone_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RENAME:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.rename_text += clip
                    self.rename_msg = ""
                    self.draw_popup()
                return
            if ctrl and vk == 65:
                self.rename_text = ""
                self.rename_msg = ""
                self.draw_popup()
                return
            if ctrl and vk == 67:
                host.clipboard_set(self.rename_text)
                return
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_rename()
            elif vk == host.VK_BACK:
                self.rename_text = utf8_pop(self.rename_text)
                self.rename_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_SETTINGS:
            if self.settings_cat == 1 and self._keymap_key(vk, mods):
                return
            var ctrl = (mods & host.MOD_CTRL) != 0
            if ctrl and vk == 86 and self.field_focus != 0:  # Ctrl+V paste into Settings field
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    if self.field_focus == 1:
                        self.edit_sdk += clip
                    elif self.field_focus == 2:
                        self.font_search += clip
                        self._filter_fonts()
                    elif self.field_focus == 3:
                        self.edit_accent += clip
                    elif self.field_focus == 4:
                        self.settings_search += clip
                        self.keymap_scroll = 0
                        self.plugin_scroll = 0
                        self._settings_sync_cat_for_search()
                    self.draw_popup()
                return
            if ctrl and vk == 65 and self.field_focus != 0:  # Ctrl+A clear focused field
                if self.field_focus == 1:
                    self.edit_sdk = ""
                elif self.field_focus == 2:
                    self.font_search = ""
                    self._filter_fonts(True)
                elif self.field_focus == 3:
                    self.edit_accent = ""
                elif self.field_focus == 4:
                    self.settings_search = ""
                    self.keymap_scroll = 0
                    self.plugin_scroll = 0
                self.draw_popup()
                return
            if ctrl and vk == 67 and self.field_focus != 0:  # Ctrl+C copy focused field
                if self.field_focus == 1:
                    host.clipboard_set(self.edit_sdk)
                elif self.field_focus == 2:
                    host.clipboard_set(self.font_search)
                elif self.field_focus == 3:
                    host.clipboard_set(self.edit_accent)
                elif self.field_focus == 4:
                    host.clipboard_set(self.settings_search)
                return
            if self.settings_cat == 4 and (vk == host.VK_DOWN or vk == host.VK_UP):
                self.plugin_sel = max(0, self.plugin_sel + (1 if vk == host.VK_DOWN else -1))
                self.draw_popup()
                return
            if self.settings_cat == 3:
                if vk == host.VK_DOWN or vk == host.VK_UP:
                    if len(self.font_matches) > 0:
                        var idx = -1
                        for i in range(len(self.font_matches)):
                            if self.font_names[self.font_matches[i]] == self.edit_font:
                                idx = i
                                break
                        idx = clamp_int(idx + (1 if vk == host.VK_DOWN else -1), 0, len(self.font_matches) - 1)
                        self.font_scroll = clamp_int(self.font_scroll, idx - 5, idx)
                        self.edit_font = self.font_names[self.font_matches[idx]]
                        self.draw_popup()
                    return
                if vk == host.VK_RETURN and self.field_focus == 2 and self.font_search.byte_length() > 0:
                    if len(self.font_matches) > 0:
                        self.edit_font = self.font_names[self.font_matches[0]]
                        self.font_search = ""
                        self._filter_fonts(True)
                        self.draw_popup()
                    return
        if vk == host.VK_ESCAPE:
            self.close_popup()
        elif vk == host.VK_RETURN:
            if self._apply_fields():
                self.close_popup()
        elif vk == host.VK_TAB:
            # Cycle only focusable fields visible in the active Settings category
            var order = List[Int]()
            order.append(4)  # Settings Search box (always visible)
            if self.settings_cat == 1:
                order.append(5)
            elif self.settings_cat == 0:
                order.append(3)  # Accent hex input
            elif self.settings_cat == 3:
                order.append(2)  # Font search input
            elif self.settings_cat == 5:
                order.append(1)  # SDK path input
            var cur_i = -1
            for oi in range(len(order)):
                if order[oi] == self.field_focus:
                    cur_i = oi
                    break
            var backwards = (mods & host.MOD_SHIFT) != 0
            if cur_i < 0:
                self.field_focus = order[len(order) - 1] if backwards else order[0]
            else:
                var step = (len(order) - 1) if backwards else 1
                self.field_focus = order[(cur_i + step) % len(order)]
            self.draw_popup()
        elif vk == host.VK_BACK:
            if self.field_focus == 1:
                self.edit_sdk = utf8_pop(self.edit_sdk)
                self.draw_popup()
            elif self.field_focus == 2:
                self.font_search = utf8_pop(self.font_search)
                self._filter_fonts()
                self.draw_popup()
            elif self.field_focus == 3:
                self.edit_accent = utf8_pop(self.edit_accent)
                self.draw_popup()
            elif self.field_focus == 4:
                self.settings_search = utf8_pop(self.settings_search)
                self.keymap_scroll = 0
                self.plugin_scroll = 0
                self._settings_sync_cat_for_search()
                self.draw_popup()

    def _on_char(mut self, cp: Int) -> None:
        if self.welcome_on and self.popup_kind == 0 and self.welcome_filter_focus:
            if cp >= 32 and cp != 127:
                self.welcome_filter = utf8_append(self.welcome_filter, cp)
                self._draw_welcome()
            return
        if self.popup_kind == POPUP_GIT_BRANCHES:
            if cp >= 32 and cp != 127:
                if self.git_popup_mode != 0:
                    self.git_popup_input = utf8_append(self.git_popup_input, cp)
                    self.git_popup_msg = ""
                else:
                    self.git_popup_query = utf8_append(self.git_popup_query, cp)
                    self.git_popup_scroll = 0
                self.draw_popup()
            return
        if self.popup_kind == POPUP_PALETTE:
            if cp >= 32 and cp != 127:
                if self.palette_select_all:
                    self.palette_query = ""
                    self.palette_select_all = False
                self.palette_query = utf8_append(self.palette_query, cp)
                self._palette_refresh()
            return
        if self.popup_kind == POPUP_STRUCTURE:
            if cp >= 32 and cp != 127:
                self.struct_query = utf8_append(self.struct_query, cp)
                self._structure_refilter()
                self.draw_popup()
            return
        if self.popup_kind == POPUP_FILE_INPUT:
            if cp >= 32 and cp != 127:
                self.file_input_text = utf8_append(self.file_input_text, cp)
                self.file_input_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RECENT_FILES:
            if cp >= 32 and cp != 127:
                self.recent_query = utf8_append(self.recent_query, cp)
                self.popup_hot = 0
                self.recent_scroll = 0
                self.draw_popup()
            return
        if self.popup_kind == POPUP_EXTRACT_INPUT:
            if cp >= 32 and cp != 127:
                self.extract_name = utf8_append(self.extract_name, cp)
                self.extract_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_FIND_IN_FILES:
            if cp >= 32 and cp != 127:
                if self.fif_focus == 1:
                    self.fif_query = utf8_append(self.fif_query, cp)
                    self._fif_run()
                elif self.fif_focus == 2:
                    self.fif_replace = utf8_append(self.fif_replace, cp)
                elif self.fif_focus == 3:
                    self.fif_mask = utf8_append(self.fif_mask, cp)
                    self._fif_run()
                self.fif_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_BREAKPOINTS:
            if cp >= 32 and cp != 127:
                self._bp_text(utf8_append("", cp))
            return
        if self.popup_kind == POPUP_RUN_CONFIG and self.rc_edit_focus != 0:
            if cp >= 32 and cp != 127 and self.rc_edit_sel >= 0 and self.rc_edit_sel < len(self.run_configs):
                if self.rc_edit_focus == 1:
                    self.run_configs[self.rc_edit_sel].name = utf8_append(self.run_configs[self.rc_edit_sel].name, cp)
                elif self.rc_edit_focus == 2:
                    self.run_configs[self.rc_edit_sel].script_path = utf8_append(self.run_configs[self.rc_edit_sel].script_path, cp)
                elif self.rc_edit_focus == 3:
                    self.run_configs[self.rc_edit_sel].args = utf8_append(self.run_configs[self.rc_edit_sel].args, cp)
                elif self.rc_edit_focus == 4:
                    self.run_configs[self.rc_edit_sel].work_dir = utf8_append(self.run_configs[self.rc_edit_sel].work_dir, cp)
                self.draw_popup()
            return
        if self.popup_kind == 0 and self.term_focus and self.bottom_tab == BOT_TERMINAL:
            if cp >= 32 and cp != 127:
                self.term_input = utf8_append(self.term_input, cp)
                self.dirty = True
            return
        if self.popup_kind == 0 and self.git_msg_focus and (self.left_tab == LEFT_GIT or self.bottom_tab == BOT_GIT):
            if cp >= 32 and cp != 127:
                self.git_msg_text = utf8_append(self.git_msg_text, cp)
                self.dirty = True
            return
        if self.popup_kind == 0 and self.git_log_filter_focus and self.bottom_tab == BOT_GIT:
            if cp >= 32 and cp != 127:
                self.git_log_filter = utf8_append(self.git_log_filter, cp)
                self.git_log_scroll = 0
                self.dirty = True
            return
        if self.popup_kind == 0 and self.search_focus and self.bottom_tab == BOT_SEARCH:
            if cp >= 32 and cp != 127:
                self.search_text = utf8_append(self.search_text, cp)
                self.search_msg = ""
                self.dirty = True
            return
        if self.popup_kind == POPUP_CLONE:
            if cp >= 32 and cp != 127:
                self.clone_text = utf8_append(self.clone_text, cp)
                self.clone_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_GOTO:
            if (cp >= 48 and cp <= 57) or cp == 58:
                self.goto_text = utf8_append(self.goto_text, cp)
                self.goto_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RENAME:
            if cp >= 32 and cp != 127:
                self.rename_text = utf8_append(self.rename_text, cp)
                self.rename_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_SETTINGS and self.field_focus != 0:
            if cp >= 32 and cp != 127:
                if self.field_focus == 5:
                    self.key_exact = 0
                    self.key_filter = utf8_append(self.key_filter, cp)
                    self.keymap_scroll = 0
                    self.key_row = 0
                elif self.field_focus == 1:
                    self.edit_sdk = utf8_append(self.edit_sdk, cp)
                elif self.field_focus == 2:
                    self.font_search = utf8_append(self.font_search, cp)
                    self._filter_fonts()
                elif self.field_focus == 3:
                    self.edit_accent = utf8_append(self.edit_accent, cp)
                elif self.field_focus == 4:
                    self.settings_search = utf8_append(self.settings_search, cp)
                    self.keymap_scroll = 0
                    self.plugin_scroll = 0
                    self._settings_sync_cat_for_search()
                self.draw_popup()
        elif self.popup_kind == 0 and self.find_open and self.find_focus != 0:
            if cp >= 32 and cp != 127:
                if self.find_focus == 1:
                    self.find_text = utf8_append("" if self.find_highlight else self.find_text, cp)
                    self.find_highlight = False
                    self._find_incremental()
                else:
                    self.repl_text = utf8_append("" if self.find_highlight else self.repl_text, cp)
                    self.find_highlight = False
                    self.find_msg = ""
                    self.dirty = True

    def _find_key(mut self, vk: Int, mods: Int) -> Bool:
        if not self.find_open or self.popup_kind != 0:
            return False
        var ctrl = (mods & host.MOD_CTRL) != 0
        var alt = (mods & host.MOD_ALT) != 0
        if alt and not ctrl and vk == 83:  # Alt+S
            self._find_toggle_selection()
            return True
        if alt and not ctrl and (vk == host.VK_DOWN or vk == host.VK_UP):
            var older = vk == host.VK_DOWN
            if self.find_focus == 1:
                self.find_text = self.find_history.browse(self.find_text, older)
                self._find_incremental()
            else:
                self.repl_text = self.repl_history.browse(self.repl_text, older)
                self.find_msg = ""
            self.find_highlight = True
            self.dirty = True
            return True
        if alt and not ctrl and (vk == 67 or vk == 87 or vk == 88):
            self._dispatch(A_FIND_CASE if vk == 67 else (A_FIND_WORD if vk == 87 else A_FIND_REGEX), 0)
            return True
        var action = self.keymap.command(vk, mods)[0]
        if action == A_MC_SELECT_ALL:
            self._find_select_all()
            return True
        if ctrl and vk == 86:  # Ctrl+V paste
            var clip = _clipboard_single_line()
            if clip.byte_length() > 0:
                if self.find_focus == 1:
                    self.find_text = clip if self.find_highlight else self.find_text + clip
                    self._find_incremental()
                elif self.find_focus == 2:
                    self.repl_text = clip if self.find_highlight else self.repl_text + clip
                    self.find_msg = ""
                    self.dirty = True
                self.find_highlight = False
            return True
        if ctrl and vk == 65:
            self.find_highlight = True
            self.dirty = True
            return True
        if ctrl and vk == 67:  # Ctrl+C copy
            if self.find_focus == 1:
                host.clipboard_set(self.find_text)
            elif self.find_focus == 2:
                host.clipboard_set(self.repl_text)
            return True
        if vk == host.VK_ESCAPE:
            self._find_close_bar()
            return True
        if vk == host.VK_RETURN:
            if self.find_focus == 1:
                self._find_next((mods & host.MOD_SHIFT) == 0)
            elif self.find_focus == 2:
                self._replace_one()
            return True
        if vk == host.VK_BACK or (self.find_highlight and vk == 46):
            if self.find_focus == 1:
                self.find_text = "" if self.find_highlight else utf8_pop(self.find_text)
                self._find_incremental()
            elif self.find_focus == 2:
                self.repl_text = "" if self.find_highlight else utf8_pop(self.repl_text)
                self.find_msg = ""
                self.dirty = True
            self.find_highlight = False
            return True
        if vk == host.VK_TAB:
            self.find_highlight = True
            if self.find_replace:
                self.find_focus = 2 if self.find_focus == 1 else 1
            else:
                self.find_focus = 1
            self.dirty = True
            return True
        if action == A_FIND_NEXT or action == A_FIND_PREV:
            self._find_next(action == A_FIND_NEXT)
            return True
        return False

    def _on_key(mut self, vk: Int, mods: Int) -> None:
        if self.popup_kind == POPUP_COMPLETE:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                self._complete_move(-1)
            elif vk == host.VK_DOWN:
                self._complete_move(1)
            elif vk == host.VK_RETURN or vk == host.VK_TAB:
                self._complete_pick(self.popup_hot)
            return
        if self.popup_kind == POPUP_HOVER:
            self.close_popup()
            if vk == host.VK_ESCAPE:
                return
        if self.popup_kind == POPUP_SIG:
            self.close_popup()
            if vk == host.VK_ESCAPE:
                return
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                self._menu_move_sel(-1)
            elif vk == host.VK_DOWN:
                self._menu_move_sel(1)
            elif vk == host.VK_RETURN:
                if self.popup_hot >= 0 and self.popup_hot < len(self.popup_items):
                    if self.popup_items[self.popup_hot].enabled:
                        var act = self.popup_items[self.popup_hot].action
                        var arg = self.popup_items[self.popup_hot].arg
                        self.close_popup()
                        self._dispatch(act, arg)
            return
        if self.popup_kind >= POPUP_SETTINGS:
            self._dialog_key(vk, mods)
            return
        var ctrl = (mods & host.MOD_CTRL) != 0
        var cmd = self.keymap.command(vk, mods)
        if cmd[0] == A_STOP and vk == host.VK_F9 and self.debug.paused:
            self._debug_command(debugger.RESUME)
            return
        if not self.welcome_on:
            if cmd[0] == A_PANEL_TAB or cmd[0] == A_LEFT_TAB or cmd[0] == A_HIDE_ACTIVE_TOOL or cmd[0] == A_HIDE_ALL_TOOLS:
                self._dispatch(cmd[0], cmd[1])
                if cmd[0] == A_PANEL_TAB and self.panel_open:
                    if cmd[1] == BOT_TERMINAL:
                        self._dispatch(A_TERM_FIELD, 0)
                    elif cmd[1] == BOT_SEARCH:
                        self._dispatch(A_SEARCH_FIELD, 0)
                elif cmd[0] == A_LEFT_TAB and self.sidebar_open and cmd[1] == LEFT_GIT and self.git.is_repo:
                    self._dispatch(A_GIT_MSG_FIELD, 0)
                return
            if vk == host.VK_ESCAPE and (self.term_focus or self.search_focus or self.git_log_filter_focus or self.git_msg_focus):
                self._focus_editor()
                return
        if self.welcome_on and self.welcome_filter_focus:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.welcome_filter += clip
                    self.welcome_scroll = 0
                    self._draw_welcome()
                return
            if ctrl and vk == 65:
                self.welcome_filter = ""
                self.welcome_scroll = 0
                self._draw_welcome()
                return
            if vk == host.VK_ESCAPE:
                self.welcome_filter = ""
                self.welcome_filter_focus = False
                self.welcome_scroll = 0
                self._draw_welcome()
                return
            if vk == host.VK_BACK:
                self.welcome_filter = utf8_pop(self.welcome_filter)
                self.welcome_scroll = 0
                self._draw_welcome()
                return
        if self.term_focus and self.bottom_tab == BOT_TERMINAL:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.term_input += clip
                    self.dirty = True
                return
            if ctrl and vk == 65:
                self.term_input = ""
                self.dirty = True
                return
            if vk == host.VK_ESCAPE:
                self.term_focus = False
                self.dirty = True
                return
            if vk == host.VK_RETURN:
                self._term_send()
                return
            if vk == host.VK_BACK:
                self.term_input = utf8_pop(self.term_input)
                self.dirty = True
                return
            if vk == host.VK_UP:
                if len(self.term_history) > 0:
                    if self.term_hist_idx < 0:
                        self.term_hist_idx = len(self.term_history) - 1
                    elif self.term_hist_idx > 0:
                        self.term_hist_idx -= 1
                    self.term_input = self.term_history[self.term_hist_idx]
                    self.dirty = True
                return
            if vk == host.VK_DOWN:
                if self.term_hist_idx >= 0:
                    self.term_hist_idx += 1
                    if self.term_hist_idx >= len(self.term_history):
                        self.term_hist_idx = -1
                        self.term_input = ""
                    else:
                        self.term_input = self.term_history[self.term_hist_idx]
                    self.dirty = True
                return
            if ctrl and vk == 67:  # Ctrl+C interrupt
                if self.term_on:
                    _ = host.term_write("\x03")
                return
            if not ctrl:
                return
        if self.git_msg_focus and (self.left_tab == LEFT_GIT or self.bottom_tab == BOT_GIT):
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.git_msg_text += clip
                    self.dirty = True
                return
            if ctrl and vk == 65:
                self.git_msg_text = ""
                self.dirty = True
                return
            if ctrl and vk == 67:
                host.clipboard_set(self.git_msg_text)
                return
            if vk == host.VK_ESCAPE:
                self.git_msg_focus = False
                self.dirty = True
                return
            if vk == host.VK_RETURN:
                self._dispatch(A_GIT_COMMIT, 0)
                return
            if vk == host.VK_BACK:
                self.git_msg_text = utf8_pop(self.git_msg_text)
                self.dirty = True
                return
            if not ctrl:
                return
        if self.git_log_filter_focus and self.bottom_tab == BOT_GIT:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.git_log_filter += clip
                    self.git_log_scroll = 0
                    self.dirty = True
                return
            if ctrl and vk == 65:
                self.git_log_filter = ""
                self.git_log_scroll = 0
                self.dirty = True
                return
            if vk == host.VK_ESCAPE:
                self.git_log_filter = ""
                self.git_log_filter_focus = False
                self.dirty = True
                return
            if vk == host.VK_BACK:
                self.git_log_filter = utf8_pop(self.git_log_filter)
                self.git_log_scroll = 0
                self.dirty = True
                return
            if not ctrl:
                return
        if self.search_focus and self.bottom_tab == BOT_SEARCH:
            if ctrl and vk == 86:
                var clip = _clipboard_single_line()
                if clip.byte_length() > 0:
                    self.search_text += clip
                    self.search_msg = ""
                    self.dirty = True
                return
            if ctrl and vk == 65:
                self.search_text = ""
                self.search_msg = ""
                self.dirty = True
                return
            if ctrl and vk == 67:
                host.clipboard_set(self.search_text)
                return
            if vk == host.VK_ESCAPE:
                self.search_focus = False
                self.dirty = True
                return
            if vk == host.VK_RETURN:
                self._run_search()
                return
            if vk == host.VK_BACK:
                self.search_text = utf8_pop(self.search_text)
                self.search_msg = ""
                self.dirty = True
                return
            if not ctrl:
                return
        if self.find_open:
            if self.find_focus != 0:
                if self._find_key(vk, mods):
                    return
                if not ctrl:
                    return
            elif vk == host.VK_ESCAPE:
                self._find_close_bar()
                return
            elif cmd[0] == A_FIND_NEXT or cmd[0] == A_FIND_PREV:
                self._find_next(cmd[0] == A_FIND_NEXT)
                return

        var action = cmd[0]
        if vk == host.VK_DOUBLE_SHIFT:
            self._dispatch(A_PALETTE_OPEN, SEARCH_ALL)
        elif vk == host.VK_CLONE_ABOVE or vk == host.VK_CLONE_BELOW:
            self._dispatch(A_CLONE_ABOVE if vk == host.VK_CLONE_ABOVE else A_CLONE_BELOW, 0)
        elif action == A_CYCLE_TAB:
            var n = len(self.tabs)
            if n > 1:
                self.activate((self.active + (n - 1 if cmd[1] == 2 else 1)) % n)
        elif action == A_PARAM_INFO:
            self._dispatch(action, 0)
            if self.popup_kind != POPUP_SIG:
                self._dispatch(A_PALETTE_OPEN, SEARCH_FILES)
        elif action == A_INLINE_VAR:
            if self.has_tab() and is_mojo_var_decl_line(scintilla.get_text(), scintilla.line_from_position(scintilla.get_pos()) + 1):
                self._dispatch(action, 0)
            elif self.git.is_repo:
                self._open_git_branches_popup(180, 1)
        elif action == A_GIT_PULL and not self.git.is_repo:
            return
        elif (action == A_FIND_NEXT or action == A_FIND_PREV) and self.has_tab() and scintilla.get_selections() > 1 and skip_occurrence(scintilla.get_text(), action == A_FIND_PREV):
            self._poll_caret()
            self.dirty = True
        elif action != 0:
            self._dispatch(action, cmd[1])

    def _on_sci(mut self, code: Int, b: Int, c: Int, d: Int, sx: Int, sy: Int) -> None:
        if not self.has_tab():
            return
        if code == 2028 and self.split_on and b == self.split_id:  # SCN_FOCUSIN on the other view
            self._focus_other()
        elif code == host.SCIN_CHARADDED:
            if self.popup_kind == POPUP_HOVER:
                self.close_popup()
            self.tabs[self.active].dirty = True
            if not self.autoclose_busy and scintilla.get_selections() == 1:
                self._autoclose_after_char(b, c)
                if self._has_language_tools() and b + 1 >= scintilla.get_pos():
                    self._sig_after_char(b)
                    self._complete_auto_after_char(b, c)
            # SCIN_MODIFIED also fires for this character. Style once after
            # draining input so a burst never re-indexes the same buffer.
            self.need_relex = True
            self.dirty = True
        elif code == host.SCIN_DWELLSTART:
            if b >= 0 and self._has_language_tools():
                self._show_hover_at(b, sx, sy, True)
        elif code == host.SCIN_DWELLEND:
            if self.popup_kind == POPUP_HOVER and self.hover_from_mouse and not self.hover_in_popup:
                var dx = sx - self.hover_anchor_x
                var dy = sy - self.hover_anchor_y
                if dx < 0:
                    dx = -dx
                if dy < 0:
                    dy = -dy
                # Ignore tiny hand jitter over the same symbol; otherwise give 550ms grace to move into popup.
                if (sx > 0 or sy > 0) and dx <= 14 and dy <= 10:
                    pass
                elif self.hover_hide_at_ms == 0:
                    self.hover_hide_at_ms = host.time_ms() + 550
        elif code == host.SCIN_SAVEPOINTREACHED:
            self.tabs[self.active].dirty = False
            self._update_title()
            self.dirty = True
        elif code == host.SCIN_SAVEPOINTLEFT:
            self.tabs[self.active].dirty = True
            self._update_title()
            self.dirty = True
        elif code == host.SCIN_MODIFIED:
            if (c & 0x3) != 0:
                if d != 0 and len(self.debug.points) > 0:
                    self._follow_breakpoints()
                if len(self.selection_history.levels) > 0:
                    self.selection_history = SelectionHistory()
                self.tabs[self.active].dirty = scintilla.is_modified()
                self.need_relex = True
                if (c & 0x2) != 0 and self.popup_kind == POPUP_COMPLETE:
                    if scintilla.get_pos() < self.complete_start:
                        self.close_popup()
                    else:
                        self._complete_run(False)
                self._update_title()
                self.dirty = True
        elif code == host.SCIN_UPDATEUI:
            if self._poll_scroll():
                self.dirty = True
        elif code == host.SCIN_MARGINCLICK:
            if c == 4:
                if d == -1:
                    self._open_breakpoints(scintilla.line_from_position(b) + 1, True)
                else:
                    self._toggle_breakpoint(scintilla.line_from_position(b) + 1, (d & 1) != 0)
            elif c == 2:
                scintilla.toggle_fold(scintilla.line_from_position(b))
                self.dirty = True
            elif c == 1:
                var ln0 = scintilla.line_from_position(b)
                if scintilla.has_run_marker(ln0):
                    # Run just the selected top-level test through TestSuite.
                    var ran_test = False
                    for oi in range(len(self.outline)):
                        if self.outline[oi].line == ln0 + 1 and is_test_function(self.outline[oi]):
                            var tname = self.outline[oi].name
                            self._run_mojo_tests(tname)
                            ran_test = True
                            break
                    if not ran_test:
                        self.run_current()
                else:
                    self._toggle_bookmark_at(ln0 + 1)
            elif c == 3:
                # Clicking Git diff gutter stripe opens active file Git diff!
                self._dispatch(A_GIT_SHOW_DIFF, -1)
        elif code == host.SCIN_CTRL_CLICK:
            self._goto_definition()

    def _on_event(mut self, ev: List[Int32]) -> None:
        var t = Int(ev[0])
        if Int(ev[7]) == 2:
            if t == host.EV_MOUSE_MOVE:
                self.welcome_mx = Int(ev[1])
                self.welcome_my = Int(ev[2])
                var wi = find_hit(self.welcome_hits, self.welcome_mx, self.welcome_my)
                host.set_cursor(self._cursor_for_action(self.welcome_hits[wi].action) if wi >= 0 else host.CURSOR_ARROW)
                if wi != self.welcome_hot:
                    self.welcome_hot = wi
                    self._draw_welcome()
            elif t == host.EV_MOUSE_DOWN:
                self._welcome_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            elif t == host.EV_MOUSE_LEAVE:
                if self.welcome_hot >= 0:
                    self.welcome_hot = -1
                    host.set_cursor(host.CURSOR_ARROW)
                    self._draw_welcome()
            elif t == host.EV_MOUSE_WHEEL:
                if self.welcome_tab == 0:
                    self.welcome_scroll = max(0, self.welcome_scroll + (-2 if Int(ev[3]) > 0 else 2))
                    self._draw_welcome()
            elif t == host.EV_KEY_DOWN:
                self._on_key(Int(ev[3]), Int(ev[4]))
            elif t == host.EV_CHAR:
                self._on_char(Int(ev[3]))
            elif t == host.EV_RESIZE:
                self._draw_welcome()
            elif t == host.EV_QUIT:
                self._request_quit()
            return
        if t == host.EV_MOUSE_MOVE:
            if Int(ev[7]) == 1:
                self._popup_mouse_move(Int(ev[1]), Int(ev[2]))
            else:
                self.mx = Int(ev[1])
                self.my = Int(ev[2])
                if self.drag != 0:
                    self._drag_move()
                elif self.tab_drag_active:
                    self._tab_drag_move()
                else:
                    var idx = find_hit(self.hits, self.mx, self.my)
                    if idx != self.hot:
                        self.hot = idx
                        self.dirty = True
                    self._set_hover_cursor()
        elif t == host.EV_MOUSE_DOWN:
            if Int(ev[7]) == 1:
                self._popup_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            else:
                self._main_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]), Int(ev[4]))
        elif t == host.EV_MOUSE_UP:
            if self.drag != 0:
                self.drag = 0
                self.hot = find_hit(self.hits, self.mx, self.my)
                self._set_hover_cursor()
                self.dirty = True
            if self.tab_drag_active:
                self.tab_drag_active = False
                self.tab_drag_idx = -1
                self.hot = find_hit(self.hits, self.mx, self.my)
                self._set_hover_cursor()
                self.dirty = True
        elif t == host.EV_MOUSE_WHEEL:
            if Int(ev[7]) == 0:
                self._on_wheel(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_SETTINGS:
                var delta = Int(ev[3])
                if self.settings_cat == 1 and not self.key_capture:
                    self.keymap_scroll = max(0, self.keymap_scroll + (-3 if delta > 0 else 3))
                    self.draw_popup()
                elif self.settings_cat == 3:
                    self.font_scroll = max(0, self.font_scroll + (-3 if delta > 0 else 3))
                    self.draw_popup()
                elif self.settings_cat == 4:
                    self.plugin_scroll = max(0, self.plugin_scroll + (-2 if delta > 0 else 2))
                    self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_GIT_BRANCHES and self.git_popup_mode == 0:
                var delta = Int(ev[3])
                self.git_popup_scroll = max(0, self.git_popup_scroll + (-2 if delta > 0 else 2))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_DIFF:
                var delta = Int(ev[3])
                self.diff_scroll = max(0, self.diff_scroll + (-4 if delta > 0 else 4))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_PALETTE:
                var delta = Int(ev[3])
                self.palette_scroll = max(0, self.palette_scroll + (-3 if delta > 0 else 3))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_STRUCTURE:
                var delta = Int(ev[3])
                self.struct_popup_scroll = max(0, self.struct_popup_scroll + (-3 if delta > 0 else 3))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_COMPLETE:
                var delta = Int(ev[3])
                self.complete_scroll = max(0, self.complete_scroll + (-3 if delta > 0 else 3))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_BREAKPOINTS:
                self.bp_scroll = max(0, self.bp_scroll + (-3 if Int(ev[3]) > 0 else 3))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_BOOKMARKS:
                var delta = Int(ev[3])
                self.bookmark_scroll = max(0, self.bookmark_scroll + (-3 if delta > 0 else 3))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_INTENTIONS:
                var delta = Int(ev[3])
                self.intentions_scroll = clamp_int(
                    self.intentions_scroll + (-2 if delta > 0 else 2),
                    0,
                    max(0, len(self.intentions) - 7),
                )
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_FIND_IN_FILES:
                var delta = Int(ev[3])
                self.fif_scroll = clamp_int(
                    self.fif_scroll + (-3 if delta > 0 else 3),
                    0,
                    max(0, len(self.fif_matches) - 8),
                )
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_RECENT_FILES:
                var delta = Int(ev[3])
                self.recent_scroll = max(0, self.recent_scroll + (-2 if delta > 0 else 2))
                self.draw_popup()
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_UPDATE:
                var delta = Int(ev[3])
                self.update_notes_scroll = max(0, self.update_notes_scroll + (-3 if delta > 0 else 3))
                self.draw_popup()
        elif t == host.EV_MOUSE_LEAVE:
            if Int(ev[7]) == 1:
                self.popup_mx = -1
                self.popup_my = -1
                if self.popup_kind == POPUP_HOVER and self.hover_from_mouse:
                    self.hover_in_popup = False
                    self.hover_hide_at_ms = host.time_ms() + 350
                if self.popup_kind == POPUP_GIT_BRANCHES:
                    self.draw_popup()
                elif (
                    self.popup_kind == POPUP_MENU
                    or self.popup_kind == POPUP_CONFIG
                    or self.popup_kind == POPUP_PROJECTS
                    or self.popup_kind == POPUP_THEME
                    or self.popup_kind == POPUP_SETTINGS
                    or self.popup_kind == POPUP_HOVER
                ) and self.popup_hot >= 0:
                    self.popup_hot = -1
                    self.draw_popup()
            elif self.hot >= 0:
                self.hot = -1
                host.set_cursor(host.CURSOR_ARROW)
                self.dirty = True
        elif t == host.EV_KEY_DOWN:
            self._on_key(Int(ev[3]), Int(ev[4]))
        elif t == host.EV_CHAR:
            self._on_char(Int(ev[3]))
        elif t == host.EV_SCI:
            # Notifications generated during a command can arrive after a tab switch.
            if Int(ev[7]) < 0 and (not self.has_tab() or -Int(ev[7]) != self.tabs[self.active].editor_id):
                return
            self._on_sci(Int(ev[3]), Int(ev[4]), Int(ev[5]), Int(ev[6]), Int(ev[1]), Int(ev[2]))
        elif t == host.EV_TICK:
            if self.job_active():
                self.dirty = True
        elif t == host.EV_RESIZE:
            var nd = Int(ev[5])
            if nd != self.dpi and nd > 0:
                self.dpi = nd
                self.reconfigure_editor()
            self.dirty = True
        elif t == host.EV_FOCUS_IN or t == host.EV_FOCUS_OUT:
            if t == host.EV_FOCUS_OUT and self.find_focus != 0:
                self.find_focus = 0
            self.dirty = True
        elif t == host.EV_DEACTIVATE:
            if (
                self.popup_kind == POPUP_MENU
                or self.popup_kind == POPUP_CONFIG
                or self.popup_kind == POPUP_PROJECTS
                or self.popup_kind == POPUP_THEME
                or self.popup_kind == POPUP_GIT_BRANCHES
                or self.popup_kind == POPUP_COMPLETE
                or self.popup_kind == POPUP_HOVER
                or self.popup_kind == POPUP_SIG
                or self.popup_kind == POPUP_INTENTIONS
                or self.popup_kind == POPUP_STRUCTURE
                or self.popup_kind == POPUP_BOOKMARKS
                or self.popup_kind == POPUP_RECENT_FILES
                or self.popup_kind == POPUP_GENERATE
                or self.popup_kind == POPUP_SURROUND
                or self.popup_kind == POPUP_REFACTOR
                or self.popup_kind == POPUP_CLIPBOARD
                or self.popup_kind == POPUP_QUICK_DEF
                or self.popup_kind == POPUP_NOTIFICATIONS
            ):
                self.close_popup()
        elif t == host.EV_QUIT:
            self._request_quit()

    def loop(mut self) raises:
        var ev = List[Int32](length=8, fill=0)
        self.dirty = True
        while not self.quit_requested:
            _ = host.pump(16)
            while host.next_event(ev):
                self._on_event(ev)
            if self.quit_requested:
                break
            if self.job_active() and self.job.kind == JOB_DEBUG:
                self._poll_debug()
            elif self.job_active() and self.job.kind == JOB_TEST and self.job.id == 0:
                self._advance_tests()
            elif self.job_active():
                var before_len = self.job.output.byte_length()
                var finished = poll_job(self.job)
                if self.job.output.byte_length() != before_len:
                    self.dirty = True
                if finished:
                    self._on_job_finished()
            if self.has_tab() and not self.welcome_on:
                if self.need_relex:
                    self.need_relex = False
                    self.refresh_lex()
                if not self.job_active() and (not self.live.job.done or (self.sdk.found and self.live.due > 0 and host.time_ms() >= self.live.due)):
                    if self.live.poll(self.sdk, self._project_root(), self.diags):
                        self._apply_diag_marks()
                        self.dirty = True
                var pl = self.tabs[self.active].line
                var pc = self.tabs[self.active].col
                self._poll_caret()
                if self.tabs[self.active].line != pl or self.tabs[self.active].col != pc:
                    self.dirty = True
                if self._poll_scroll():
                    if self.popup_kind == POPUP_HOVER:
                        self.close_popup()
                    self.dirty = True
            if self.popup_kind == POPUP_HOVER and self.hover_hide_at_ms > 0 and not self.hover_in_popup:
                if host.time_ms() >= self.hover_hide_at_ms:
                    self.hover_hide_at_ms = 0
                    self.close_popup()
            self._check_external_changes()
            self._autosave_recovery()
            self._poll_clipboard()
            if self.popup_kind == POPUP_PALETTE:
                if self.palette_scan.poll(self.palette_items, self.tabs, self.project_files):
                    if self.popup_hot < 0 and len(self.palette_items) > 0:
                        self.popup_hot = 0
                    self.draw_popup()
            self._term_poll()
            self._poll_updater()
            if self.toast_until_ms > 0 and host.time_ms() >= self.toast_until_ms:
                self.toast_until_ms = 0
                self.dirty = True
            if self.dirty and not self.welcome_on:
                self.dirty = False
                self.draw()

    # -------------------------------------------------------- draw helpers

    def _cur_hov(self, x: Int, y: Int, w: Int, h: Int) -> Bool:
        if self.welcome_drawing:
            return self.welcome_mx >= x and self.welcome_mx < x + w and self.welcome_my >= y and self.welcome_my < y + h
        return self.mx >= x and self.mx < x + w and self.my >= y and self.my < y + h

    def _add_hit(mut self, x: Int, y: Int, w: Int, h: Int, action: Int, arg: Int) -> None:
        if self.welcome_drawing:
            self.welcome_hits.append(Hit(x, y, w, h, action, arg))
        else:
            self.hits.append(Hit(x, y, w, h, action, arg))

    def _island(self, c: Canvas, x: Int, y: Int, w: Int, h: Int, bg: UInt32) -> None:
        if w <= 0 or h <= 0:
            return
        c.rect(x, y, w, h, bg, ISLAND_R)
        c.outline(x, y, w, h, self.theme.border, ISLAND_R)

    def _btn(
        mut self,
        c: Canvas,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        action: Int,
        arg: Int,
        label: String,
        icon: Int,
        kind: Int,
        enabled: Bool,
    ) -> None:
        var th = self.theme.copy()
        var hov = self._cur_hov(x, y, w, h)
        if kind == 1:
            c.rect(x, y, w, h, th.accent if enabled else th.surface, 6)
            if enabled and hov:
                c.rect(x, y, w, h, 0x22FFFFFF, 6)
            var fg = th.accent_fg if enabled else th.text_dim
            if icon > 0:
                icons.draw_icon(c, icon, x + 15, y + h // 2, 15, fg)
                c.text(label, x + 28, y, w - 34, h, 12.5, 600, fg, LEFT | VCENTER | ELLIPSIS)
            else:
                c.text(label, x + 6, y, w - 12, h, 12.5, 600, fg, CENTER | VCENTER | ELLIPSIS)
        else:
            c.rect(x, y, w, h, th.hover if (enabled and hov) else th.surface, 6)
            c.outline(x, y, w, h, th.border, 6)
            var fg = th.text if enabled else th.text_dim
            if hov and enabled and kind == 3:
                fg = th.stop_red
            if icon > 0:
                icons.draw_icon(c, icon, x + 15, y + h // 2, 15, fg)
                c.text(label, x + 28, y, w - 34, h, 12.5, 500, fg, LEFT | VCENTER | ELLIPSIS)
            else:
                c.text(label, x + 6, y, w - 12, h, 12.5, 500, fg, CENTER | VCENTER | ELLIPSIS)
        if enabled:
            self._add_hit(x, y, w, h, action, arg)

    def _hdr_icon_btn(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, icon: Int, color: UInt32, action: Int, arg: Int, active: Bool = False
    ) -> None:
        var hov = self._cur_hov(x, y, w, h)
        if active:
            c.rect(x, y, w, h, self.theme.accent_tint, 6)
        elif hov:
            c.rect(x, y, w, h, self.theme.hover, 6)
        icons.draw_icon(c, icon, x + w // 2, y + h // 2, 16, color)
        self.hits.append(Hit(x, y, w, h, action, arg))
        host.header_exclude(x, y, w, h)

    def _place_sci(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        host.sci_target(0)
        if self.has_tab() and w > 24 and h > 24:
            if not self.sci_visible:
                host.sci_show(True)
                self.sci_visible = True
            if x != self.sci_x or y != self.sci_y or w != self.sci_w or h != self.sci_h:
                host.sci_set_rect(x, y, w, h)
                self.sci_x = x
                self.sci_y = y
                self.sci_w = w
                self.sci_h = h
            if self.want_sci_focus:
                self.want_sci_focus = False
                host.sci_focus()
        else:
            if self.sci_visible:
                host.sci_show(False)
                self.sci_visible = False

    def _place_minimap(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        if not self.minimap_on or not self.has_tab() or w < 30 or h < 40:
            if self.minimap_visible:
                host.sci_target(2)
                host.sci_minimap_show(False)
                host.sci_target(0)
                self.minimap_visible = False
            return
        if not host.sci_minimap_exists():
            if not host.sci_minimap_create():
                return
            host.sci_target(2)
            scintilla.configure_minimap(self.theme, self.settings.editor_font)
            host.sci_target(0)
        host.sci_target(2)
        if not self.minimap_visible:
            host.sci_minimap_show(True)
            self.minimap_visible = True
        if x != self.minimap_x or y != self.minimap_y or w != self.minimap_w or h != self.minimap_h:
            host.sci_minimap_rect(x, y, w, h)
            self.minimap_x = x
            self.minimap_y = y
            self.minimap_w = w
            self.minimap_h = h
        host.sci_target(0)

    def _place_split(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        if not self.split_on or not self.has_tab() or w < 40 or h < 40:
            if self.split_visible or self.split_on:
                host.sci_target(1)
                host.sci_split_show(False)
                host.sci_target(0)
                self.split_visible = False
            return
        if not host.sci_split_exists():
            return
        host.sci_target(1)
        if not self.split_visible:
            host.sci_split_show(True)
            self.split_visible = True
        if x != self.split_x or y != self.split_y or w != self.split_w or h != self.split_h:
            host.sci_split_rect(x, y, w, h)
            self.split_x = x
            self.split_y = y
            self.split_w = w
            self.split_h = h
        host.sci_target(0)

    def _draw_file_tab(mut self, c: Canvas, i: Int, tx: Int, tabbar_y: Int, tw: Int, is_act: Bool, focused: Bool, shared: Bool):
        var th = self.theme.copy()
        var tab = self.tabs[i].copy()
        var t_hov = self._cur_hov(tx, tabbar_y, tw, TABBAR_H - 1)
        var x_hov = self._cur_hov(tx + tw - 24, tabbar_y + 8, 20, 22)
        if is_act:
            c.rect(tx, tabbar_y, tw, TABBAR_H - 1, th.editor_bg, 0)
            c.rect(tx, tabbar_y + TABBAR_H - 3, tw, 3, th.accent if focused else th.border, 0)
        elif t_hov:
            c.rect(tx, tabbar_y, tw, TABBAR_H - 1, th.hover, 0)
        var pin_pad = 14 if tab.pinned else 0
        if tab.pinned:
            icons.draw_icon(c, icons.ICON_PIN, tx + 11, tabbar_y + TABBAR_H // 2, 11, th.accent)
        icons.draw_icon(c, _file_icon(tab.name), tx + 16 + pin_pad, tabbar_y + TABBAR_H // 2, 16, th.text_soft)
        var name_col = th.text if is_act else th.text_soft
        if tab.dirty:
            name_col = th.accent
        elif tab.read_only:
            name_col = th.text_dim
        elif self.git.is_repo and tab.path.byte_length() > 0:
            var tgst = git_status_for_path(self.git, tab.path)
            if tgst == "M" or tgst == "R":
                name_col = th.accent
            elif tgst == "A" or tgst == "?":
                name_col = th.success
        var name_max_w = max(24, tw - (66 if tab.dirty else 54) - pin_pad)
        c.text(tab.name, tx + 29 + pin_pad, tabbar_y, name_max_w, TABBAR_H, 12.0, 500 if is_act else 400, name_col, LEFT | VCENTER | ELLIPSIS)
        if tab.dirty:
            var dot_x = tx + 29 + pin_pad + min(c.text_w(tab.name, 12.0, 500 if is_act else 400) + 7, name_max_w + 5)
            c.circle(dot_x, tabbar_y + TABBAR_H // 2, 3, th.accent)
        if is_act or t_hov or tab.dirty:
            if x_hov:
                c.rect(tx + tw - 23, tabbar_y + 10, 18, 18, th.hover, 4)
            icons.draw_icon(c, icons.ICON_CLOSE, tx + tw - 14, tabbar_y + TABBAR_H // 2, 10, th.text if x_hov else th.text_soft)
        var action = A_FOCUS_PANE if is_act and not focused else A_TAB
        self.hits.append(Hit(tx, tabbar_y, max(1, tw - 25), TABBAR_H, action, i))
        var close = A_UNSPLIT if shared else A_TAB_CLOSE
        var arg = (1 if focused else 0) if shared else i
        self.hits.append(Hit(tx + tw - 25, tabbar_y + 6, 23, TABBAR_H - 12, close, arg))

    def _draw_pane_tabs(mut self, c: Canvas, x: Int, y: Int, w: Int, second: Bool, focused: Bool, selected: Int):
        var th = self.theme.copy()
        c.rect(x, y, w, TABBAR_H, th.bg)
        c.line(x, y + TABBAR_H - 1, x + w, y + TABBAR_H - 1, th.border)
        var group = List[Int]()
        var widths = List[Int]()
        var current = 0
        var total = 0
        for i in range(len(self.tabs)):
            if i != selected and self.tabs[i].second != second:
                continue
            if i == selected:
                current = len(group)
            group.append(i)
            var extra = (68 if self.tabs[i].dirty else 56) + (14 if self.tabs[i].pinned else 0)
            var tw = clamp_int(c.text_w(self.tabs[i].name, 12.0, 500) + extra, 96, 212)
            widths.append(tw)
            total += tw
        var room = max(80, w - 30)
        if total > room:
            room = max(80, room - 26)
            self._hdr_tab_icon(c, x + w - 54, y + 8, 22, 22, icons.ICON_CHEV_DOWN, th.text_soft, A_RECENT_FILES, 0, False)
        self._hdr_tab_icon(c, x + w - 28, y + 8, 22, 22, icons.ICON_CLOSE, th.text_soft, A_UNSPLIT, 1 if focused else 0, False)
        var start = current
        var needed = widths[current]
        while start > 0 and needed + widths[start - 1] <= room:
            start -= 1
            needed += widths[start]
        var tx = x
        for k in range(start, len(group)):
            var tw = min(widths[k], x + room - tx)
            if tw < 80:
                break
            var i = group[k]
            self._draw_file_tab(c, i, tx, y, tw, i == selected, focused, i == self.active and i == self._other_tab())
            tx += tw

    def _draw_panes(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, scroll_pad: Int):
        var th = self.theme.copy()
        var other = self._other_tab()
        if other < 0:
            return
        var down = self.split_down
        var gap = 5
        var extent = (h if down else w) - gap
        var minimum = min(extent // 2, 100 if down else 210)
        var first = clamp_int(extent * self.split_ratio // 1000, minimum, extent - minimum)
        self.split_extent = max(1, extent)
        var dx = x if down else x + first
        var dy = y + first if down else y
        var dw = w if down else gap
        var dh = gap if down else h
        c.rect(dx, dy, dw, dh, th.accent if self.drag == 5 or self._cur_hov(dx, dy, dw, dh) else th.border)
        self.hits.append(Hit(dx, dy, dw, dh, A_DRAG_SPLIT, 0))
        for side in range(2):
            var focused = (side == 1) == self.split_second
            var tab_idx = self.active if focused else other
            var part = first if side == 0 else extent - first
            var px = x if side == 0 or down else dx + gap
            var py = y if side == 0 or not down else dy + gap
            var pw = w if down else part
            var ph = part if down else h
            var title_h = TABBAR_H
            self._draw_pane_tabs(c, px, py, pw, side == 1, focused, tab_idx)
            if focused:
                self._place_sci(px, py + title_h, pw - VSCROLL_W, ph - title_h - scroll_pad)
                self._draw_custom_scrollbars(c, px, py + title_h, pw - VSCROLL_W, ph - title_h)
            else:
                self._place_split(px, py + title_h, pw, ph - title_h)

    def _write_ui_dump(self) -> None:
        var out = String()
        if self.welcome_on and self.welcome_w > 0:
            out += "welcome " + String(self.welcome_w) + " " + String(self.welcome_h) + "\n"
            for k in range(len(self.welcome_hits)):
                var h = self.welcome_hits[k].copy()
                out += String(h.action) + " " + String(h.arg) + " " + String(h.x) + " " + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
            _ = host.fs_write(self.dump_path, out)
            return
        out += "window " + String(self.w) + " " + String(self.h) + "\n"
        if self.sci_visible:
            out += "editor " + String(self.sci_x) + " " + String(self.sci_y) + " " + String(self.sci_w) + " " + String(self.sci_h) + "\n"
        if self.popup_kind == POPUP_BREAKPOINTS:
            out += "manager " + String(self.bp_index) + " " + String(self.field_focus) + " " + String(len(self.bp_draft)) + " " + self.bp_error + "\n"
        if len(self.debug.points) > 0 or self.bottom_tab == BOT_DEBUG:
            if self.debug.muted:
                out += "muted\n"
            for bp in self.debug.points:
                out += "bp " + String(bp.line) + " " + ("on" if bp.enabled else "off") + " " + ("pause" if bp.suspend else "log") + " " + ("once" if bp.temporary else "keep") + " " + bp.rule + "|" + bp.log + "\n"
            if self.job.kind == JOB_DEBUG and self.job.output.byte_length() > 0:
                out += "debug-output " + str_strip(self.job.output).replace("\r", "").replace("\n", " ") + "\n"
            out += "points " + String(len(self.debug.points)) + "\n"
            out += "debug " + ("paused" if self.debug.paused else ("running" if self.job_active() else "idle")) + " " + String(self.debug.selected) + " " + self.debug.message + "\n"
            if self.debug.paused:
                for f in self.debug.frames:
                    out += "frame " + String(f.line) + " " + f.name + "\n"
                for v in self.debug.locals:
                    out += "local " + v.name + " " + v.value + "\n"
                for watch in self.debug.watches:
                    out += "watch " + watch + " " + debugger.evaluate(self.debug.locals, watch) + "\n"
        if self.job.kind == JOB_TEST:
            out += "tests " + ("running" if self.job_active() else ("stopped" if self.tests.stopped else "finished"))
            out += " " + String(self.tests.summary.passed) + " " + String(self.tests.summary.failed)
            out += " " + String(self.tests.summary.skipped()) + " " + String(self.tests.selected) + "\n"
            if self.tests.archived:
                out += "history " + String(self.tests.compared) + " " + String(self.tests.fixes) + " " + String(self.tests.regressions) + "\n"
            out += "suites " + String(len(self.tests.groups)) + " " + String(len(self.tests.plan)) + " " + String(self.tests.unreadable) + "\n"
        if self.split_visible:
            out += "pane " + String(self.split_x) + " " + String(self.split_y) + " " + String(self.split_w) + " " + String(self.split_h) + "\n"
        for k in range(len(self.hits)):
            var h = self.hits[k].copy()
            out += String(h.action) + " " + String(h.arg) + " " + String(h.x) + " " + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
        if self.popup_kind > 0:
            out += "popup " + String(self.popup_kind) + " " + String(self.popup_x) + " " + String(self.popup_y) + " " + String(self.popup_w) + " " + String(self.popup_h) + "\n"
            if self.popup_kind == POPUP_MENU:
                var yy = 6
                for entry in self.popup_items:
                    var height = self._menu_row_height(entry.kind)
                    if entry.enabled and entry.kind != 1 and entry.kind != 3:
                        out += "p " + String(entry.action) + " " + String(entry.arg) + " 0 " + String(yy) + " " + String(self.popup_w) + " " + String(height) + "\n"
                    yy += height
            for k in range(len(self.popup_hits)):
                var h = self.popup_hits[k].copy()
                out += "p " + String(h.action) + " " + String(h.arg) + " " + String(h.x) + " " + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
        _ = host.fs_write(self.dump_path, out)

    def _find_field(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, action: Int, text: String, focused: Bool, placeholder: String
    ) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.editor_bg, 6)
        c.outline(x, y, w, h, th.accent if focused else th.border, 6)
        var highlighted = focused and self.find_highlight and (action == A_FIND_FIELD or action == A_REPL_FIELD) and text.byte_length() > 0
        if highlighted:
            c.rect(x + 8, y + 3, min(w - 16, c.text_w(text, 12.0, 400) + 2), h - 6, th.accent_tint, 2)
        if text.byte_length() == 0:
            c.text(placeholder, x + 9, y, w - 18, h, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(text, x + 9, y, w - 18, h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if focused and not highlighted and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 10, x + 9 + c.text_w(text, 12.0, 400) + 1)
            c.rect(cx, y + 5, 2, h - 10, th.accent, 1)
        self.hits.append(Hit(x, y, w, h, action, 0))

    def _draw_find_bar(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.panel_alt)
        c.line(x, y + h - 1, x + w, y + h - 1, th.border_soft)
        var row_h = 26
        var fy = y + 7
        var fx = x + 10
        var prev_lbl = self._tr("Prev")
        var next_lbl = self._tr("Next")
        var prev_w = max(56, c.text_w(prev_lbl, 12.0, 500) + 20)
        var next_w = max(56, c.text_w(next_lbl, 12.0, 500) + 20)
        var compact = w < 680
        if compact:
            prev_lbl = "↑"
            next_lbl = "↓"
            prev_w = 30
            next_w = 30
        var select_lbl = self._tr("Select All")
        var select_w = max(80, c.text_w(select_lbl, 12.0, 500) + 22)
        var scope_lbl = "[ ]" if compact else self._tr("In Selection")
        var scope_w = 34 if compact else c.text_w(scope_lbl, 12.5, 500) + 20
        var fw = min(280, max(55, w - prev_w - next_w - select_w - scope_w - 237))
        self._find_field(c, fx, fy, fw, row_h, A_FIND_FIELD, self.find_text.copy(), self.find_focus == 1, self._tr("Find in file"))
        fx += fw + 6
        var case_hov = self._cur_hov(fx, fy, 30, row_h)
        c.rect(fx, fy, 30, row_h, th.accent_tint if self.find_case else (th.hover if case_hov else th.surface), 5)
        c.outline(fx, fy, 30, row_h, th.accent if self.find_case else th.border, 5)
        c.text("Aa", fx, fy, 30, row_h, 11.5, 600, th.accent if self.find_case else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, 30, row_h, A_FIND_CASE, 0))
        fx += 36
        var word_hov = self._cur_hov(fx, fy, 30, row_h)
        c.rect(fx, fy, 30, row_h, th.accent_tint if self.find_word else (th.hover if word_hov else th.surface), 5)
        c.outline(fx, fy, 30, row_h, th.accent if self.find_word else th.border, 5)
        c.text("W", fx, fy, 30, row_h, 11.5, 600, th.accent if self.find_word else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, 30, row_h, A_FIND_WORD, 0))
        fx += 36
        var rx_hov = self._cur_hov(fx, fy, 30, row_h)
        c.rect(fx, fy, 30, row_h, th.accent_tint if self.find_regex else (th.hover if rx_hov else th.surface), 5)
        c.outline(fx, fy, 30, row_h, th.accent if self.find_regex else th.border, 5)
        c.text(".*", fx, fy, 30, row_h, 11.5, 600, th.accent if self.find_regex else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, 30, row_h, A_FIND_REGEX, 0))
        fx += 36
        self._btn(c, fx, fy, scope_w, row_h, A_FIND_SELECTION, 0, scope_lbl, 0, 1 if self.find_in_selection else 0, True)
        fx += scope_w + 6
        self._btn(c, fx, fy, prev_w, row_h, A_FIND_PREV, 0, prev_lbl, 0, 0, True)
        fx += prev_w + 4
        self._btn(c, fx, fy, next_w, row_h, A_FIND_NEXT, 0, next_lbl, 0, 0, True)
        fx += next_w + 4
        if fx + select_w < x + w - 34:
            self._btn(c, fx, fy, select_w, row_h, A_FIND_SELECT_ALL, 0, select_lbl, 0, 1, True)
            fx += select_w + 6
        if self.find_text.byte_length() > 0:
            var tot_str = String(self.find_match_total) + ("+" if self.find_match_capped else "")
            var cnt_txt = String(self.find_match_idx) + "/" + tot_str if self.find_match_total > 0 else "0/0"
            var cnt_col = th.text_soft if self.find_match_total > 0 else th.error
            var cnt_bg = with_alpha(th.accent if self.find_match_total > 0 else th.error, 28)
            var cnt_w = max(44, c.text_w(cnt_txt, 11.5, 600, FONT_MONO) + 16)
            if fx + cnt_w < x + w - 38:
                c.rect(fx, fy + 2, cnt_w, row_h - 4, cnt_bg, 5)
                c.text(cnt_txt, fx, fy + 2, cnt_w, row_h - 4, 11.5, 600, cnt_col, CENTER | VCENTER, FONT_MONO)
                fx += cnt_w + 8
        if self.find_msg.byte_length() > 0 and (self.find_match_total > 0 or self.find_msg != self._tr("No matches")):
            c.text(self.find_msg, fx, fy, max(40, x + w - 40 - fx), row_h, 11.5, 500, th.warning, LEFT | VCENTER | ELLIPSIS)
        elif self.find_text.byte_length() > 0 and self.find_match_total == 0:
            c.text(self._tr("No matches"), fx, fy, max(40, x + w - 40 - fx), row_h, 11.5, 500, th.error, LEFT | VCENTER | ELLIPSIS)
        var cbx = x + w - 32
        if self._cur_hov(cbx, fy, 24, row_h):
            c.rect(cbx, fy, 24, row_h, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, cbx + 12, fy + row_h // 2, 11, th.text_soft)
        self.hits.append(Hit(cbx, fy, 24, row_h, A_FIND_CLOSE, 0))
        if self.find_replace:
            var enabled = self._can_replace()
            var ry = fy + row_h + 4
            var rx = x + 10
            var rep_lbl = self._tr("Replace")
            var all_lbl = self._tr("Replace All")
            var rep_w = max(84, c.text_w(rep_lbl, 12.0, 500) + 22)
            var all_w = max(58, c.text_w(all_lbl, 12.0, 500) + 22)
            self._find_field(c, rx, ry, fw, row_h, A_REPL_FIELD, self.repl_text.copy(), self.find_focus == 2, self._tr("Replace with"))
            rx += fw + 6
            self._btn(c, rx, ry, rep_w, row_h, A_REPLACE_ONE, 0, rep_lbl, 0, 0, enabled)
            rx += rep_w + 4
            self._btn(c, rx, ry, all_w, row_h, A_REPLACE_ALL, 0, all_lbl, 0, 0, enabled)
            rx += all_w + 12
            if self.find_regex and x + w - rx > 70:
                var hint = self.find_preview.copy()
                if self.find_bad_group > 0:
                    hint = self._tr("Missing group") + " $" + String(self.find_bad_group)
                elif hint.byte_length() == 0:
                    hint = self._tr("Groups") + "  $0  $1 … $9"
                c.text(hint, rx, ry, x + w - rx - 8, row_h, 12.0, 400, th.error if self.find_bad_group > 0 else th.text_soft, LEFT | VCENTER | ELLIPSIS)

    def _draw_custom_scrollbars(mut self, c: Canvas, sx: Int, sy: Int, sw: Int, sh: Int) -> None:
        _ = self._poll_scroll()
        var th = self.theme.copy()
        # PyCharm-style 14px Vertical Scrollbar + Error Stripe rail flush against right stripe
        var tx = sx + sw
        var ty = sy + 4
        var track_h = max(24, sh - HSCROLL_H - 8)
        self.vtrack_y = ty
        self.vtrack_h = track_h
        c.rect(tx, ty - 4, VSCROLL_W, sh, th.editor_bg)
        if self.vscroll_total > self.vscroll_on_scr:
            var vis_ratio = Float32(self.vscroll_on_scr) / Float32(max(1, self.vscroll_total))
            var thumb_h = max(28, Int(vis_ratio * Float32(track_h)))
            var max_first = max(1, self.vscroll_total - 1)
            var pos_ratio = Float32(min(self.vscroll_first, max_first)) / Float32(max_first)
            var thumb_y = ty + Int(pos_ratio * Float32(max(0, track_h - thumb_h)))
            self.vthumb_y = thumb_y
            self.vthumb_h = thumb_h
            var hov = self._cur_hov(tx, thumb_y, VSCROLL_W, thumb_h) or self.drag == 3
            var tcol = with_alpha(th.accent if hov else th.text_soft, 180 if hov else 95)
            c.rect(tx + 4, thumb_y, 6, thumb_h, tcol, 3)
            self.hits.append(Hit(tx, ty, VSCROLL_W, track_h, A_VSCROLL_TRACK, 0))
            self.hits.append(Hit(tx, thumb_y, VSCROLL_W, thumb_h, A_VSCROLL_THUMB, 0))
        # Error, Git diff & Bookmark stripe markers drawn on top of track (matching PyCharm!)
        if self.has_tab() and self.vscroll_total > 0:
            var path = self.tabs[self.active].path
            # Subtle Git change marks on left edge of scrollbar track
            for i in range(len(self.git_gutter)):
                var gm = self.git_gutter[i].copy()
                var frac = Float32(min(gm.line0, self.vscroll_total - 1)) / Float32(max(1, self.vscroll_total))
                var gy = ty + Int(frac * Float32(track_h - 4))
                var gcol = th.success if gm.kind == GUTTER_ADD else (th.accent if gm.kind == GUTTER_MOD else th.error)
                c.rect(tx + 1, gy, 3, 2, with_alpha(gcol, 175), 0)
            # Bookmark markers (gold)
            for i in range(len(self.bookmarks)):
                if path_eq(self.bookmarks[i].path, path) and self.bookmarks[i].line >= 1:
                    var frac = Float32(min(self.bookmarks[i].line - 1, self.vscroll_total - 1)) / Float32(max(1, self.vscroll_total))
                    var by = ty + Int(frac * Float32(track_h - 4))
                    c.rect(tx + 1, by, VSCROLL_W - 2, 2, th.warning, 1)
            var all_d = self._all_diags()
            for i in range(len(all_d)):
                var d = all_d[i].copy()
                if path_eq(d.path, path) and d.line >= 1:
                    var frac = Float32(min(d.line - 1, self.vscroll_total - 1)) / Float32(max(1, self.vscroll_total))
                    var dy = ty + Int(frac * Float32(track_h - 4))
                    var dcol = th.error if d.severity == 0 else th.warning
                    c.rect(tx + 1, dy, VSCROLL_W - 2, 2, dcol, 1)

        # Horizontal scrollbar (only when text overflows viewport)
        var hy = sy + sh - HSCROLL_H
        var htrack_w = max(24, sw - 8)
        self.htrack_x = sx + 4
        self.htrack_w = htrack_w
        if self.hscroll_width > self.hscroll_vw + 8:
            c.rect(sx, hy, sw, HSCROLL_H, th.editor_bg)
            var h_ratio = Float32(self.hscroll_vw) / Float32(max(1, self.hscroll_width))
            var hw = max(28, Int(h_ratio * Float32(htrack_w)))
            var max_off = max(1, self.hscroll_width - self.hscroll_vw)
            var hp = Float32(min(self.hscroll_xoff, max_off)) / Float32(max_off)
            var hx = sx + 4 + Int(hp * Float32(max(0, htrack_w - hw)))
            self.hthumb_x = hx
            self.hthumb_w = hw
            var hhov = self._cur_hov(hx, hy, hw, HSCROLL_H) or self.drag == 4
            var hcol = with_alpha(th.accent if hhov else th.text_soft, 180 if hhov else 110)
            c.rect(hx, hy + (2 if hhov else 3), hw, (6 if hhov else 5), hcol, 3)
            self.hits.append(Hit(sx + 4, hy, htrack_w, HSCROLL_H, A_HSCROLL_TRACK, 0))
            self.hits.append(Hit(hx, hy, hw, HSCROLL_H, A_HSCROLL_THUMB, 0))

    # ------------------------------------------------------------ main draw

    def draw(mut self) -> None:
        var buf = List[Int32](length=2, fill=0)
        host.client_size(buf)
        self.w = Int(buf[0])
        self.h = Int(buf[1])
        if self.w <= 0 or self.h <= 0:
            return
        self.hits = List[Hit]()
        host.header_reset()
        host.set_header_bar(HEADER_H)
        var th = self.theme.copy()
        host.frame_begin(0)
        host.set_surface_bg(0, th.bg)
        var c = Canvas(0, th)
        c.rect(0, 0, self.w, self.h, th.bg)

        # --- 1) PyCharm 2025.2.4 Integrated Main Header (38px, crisp 1px bottom hairline)
        # Clicking Hamburger (≡) expands the Menu Bar INLINE inside this same 38px header!
        var hdr_cy = HEADER_H // 2
        var hx = 9
        icons.logo(c, hx + 11, hdr_cy, 22)
        if self.menu_strip_open:
            self.hits.append(Hit(hx, 4, 24, 30, A_HAMBURGER, 0))
            host.header_exclude(hx, 4, 24, 30)
        hx += 32

        # Right cluster: Native Win11 Caption buttons (46x38 flush right)
        var cap_w = 46
        var win_x = self.w - cap_w * 3
        var min_hov = self._cur_hov(win_x, 0, cap_w, HEADER_H)
        if min_hov:
            c.rect(win_x, 0, cap_w, HEADER_H, th.hover, 0)
        icons.draw_icon(c, icons.ICON_MIN, win_x + cap_w // 2, hdr_cy, 15, th.text_soft)
        self.hits.append(Hit(win_x, 0, cap_w, HEADER_H, A_WIN_MIN, 0))
        host.header_exclude(win_x, 0, cap_w, HEADER_H)

        var max_hov = self._cur_hov(win_x + cap_w, 0, cap_w, HEADER_H)
        if max_hov:
            c.rect(win_x + cap_w, 0, cap_w, HEADER_H, th.hover, 0)
        icons.draw_icon(
            c, icons.ICON_RESTORE if host.window_is_maximized() else icons.ICON_MAX,
            win_x + cap_w + cap_w // 2, hdr_cy, 15, th.text_soft
        )
        self.hits.append(Hit(win_x + cap_w, 0, cap_w, HEADER_H, A_WIN_MAX, 0))
        host.header_exclude(win_x + cap_w, 0, cap_w, HEADER_H)

        var cls_hov = self._cur_hov(win_x + cap_w * 2, 0, cap_w, HEADER_H)
        if cls_hov:
            c.rect(win_x + cap_w * 2, 0, cap_w, HEADER_H, 0xFFC42B1C, 0)
        icons.draw_icon(c, icons.ICON_CLOSE, win_x + cap_w * 2 + cap_w // 2, hdr_cy, 15, 0xFFFFFFFF if cls_hov else th.text_soft)
        self.hits.append(Hit(win_x + cap_w * 2, 0, cap_w, HEADER_H, A_WIN_CLOSE, 0))
        host.header_exclude(win_x + cap_w * 2, 0, cap_w, HEADER_H)

        # Header utility icons: Settings gear, Update badge (when available), Search Everywhere magnifying glass
        var rx = win_x - 36
        self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_GEAR, th.accent if self.popup_kind == POPUP_SETTINGS else th.text_soft, A_ACT_SETTINGS, 0, self.popup_kind == POPUP_SETTINGS)
        if self.updater.has_update():
            rx -= 34
            var u_ready = self.updater.state == UPD_READY
            var u_col = th.success if u_ready else th.accent
            self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_UPDATE, u_col, A_UPDATE_OPEN, 0, self.popup_kind == POPUP_UPDATE)
            c.circle(rx + 22, 10, 3, u_col)
        rx -= 34
        self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_SEARCH, th.accent if self.popup_kind == POPUP_PALETTE else th.text_soft, A_PALETTE_OPEN, 0, self.popup_kind == POPUP_PALETTE)
        rx -= 18

        if self.menu_strip_open:
            # PyCharm Inline Expanded Menu Bar + Run/Build cluster on right when space permits
            var mlabels = List[String]()
            mlabels.append(self._tr("File"))
            mlabels.append(self._tr("Edit"))
            mlabels.append(self._tr("View"))
            mlabels.append(self._tr("Navigate"))
            mlabels.append(self._tr("Code"))
            mlabels.append(self._tr("Refactor"))
            mlabels.append(self._tr("Run"))
            mlabels.append(self._tr("Tools"))
            mlabels.append("Git")
            mlabels.append(self._tr("Window"))
            mlabels.append(self._tr("Help"))
            var mx0 = hx + 2
            var max_mx = rx - 8
            for mi in range(len(mlabels)):
                var lw = c.text_w(mlabels[mi], 12.5, 400) + 18
                if mx0 + lw > max_mx:
                    break
                var is_open = self.popup_kind == POPUP_MENU and self.menu_which == mi
                var mhov = self._cur_hov(mx0, 5, lw, 28)
                if is_open:
                    c.rect(mx0, 5, lw, 28, th.active, 6)
                elif mhov:
                    c.rect(mx0, 5, lw, 28, th.hover, 6)
                c.text(mlabels[mi], mx0, 5, lw, 28, 12.5, 500 if is_open else 400, th.text if (is_open or mhov) else th.text_soft, CENTER | VCENTER)
                self.hits.append(Hit(mx0, 5, lw, 28, A_MENU_FILE + mi, mx0))
                host.header_exclude(mx0, 5, lw, 28)
                mx0 += lw + 2
            # Keep Run/Build/Stop/Config controls accessible even with persistent Menu Bar!
            var running = self.job_active()
            var cfg_txt = self._tr(self.run_configs[self.run_cfg_idx].name) if (self.run_cfg_idx >= 0 and self.run_cfg_idx < len(self.run_configs)) else (self._tr("Current File") if self.settings.config == 0 else "Release")
            var cfg_tw = min(140, c.text_w(cfg_txt, 12.0, 500))
            var cfg_w = cfg_tw + 26
            var need_run_w = 26 + (28 if running else 0) + 90 + 6 + cfg_w + (24 if running else 0)
            if rx - mx0 >= need_run_w + 16:
                rx -= 26
                self._hdr_icon_btn(c, rx, 5, 26, 28, icons.ICON_MORE_VERT, th.text_soft, A_MENU_RUN, rx - 180, False)
                if running:
                    rx -= 28
                    self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_STOP, th.stop_red, A_STOP, 0, False)
                rx -= 30
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_BUILD, th.text_soft if not running else th.text_dim, A_BUILD, 0, False)
                rx -= 30
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_DEBUG, th.run_green if not running else th.text_dim, A_DEBUG_START, 0, False)
                rx -= 30
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_RUN_HOLLOW, th.run_green if not running else th.text_dim, A_RUN, 0, False)
                rx -= 6
                var cfg_x = rx - cfg_w
                var chov = self._cur_hov(cfg_x, 5, cfg_w, 28)
                if chov or self.popup_kind == POPUP_CONFIG:
                    c.rect(cfg_x, 5, cfg_w, 28, th.hover, 6)
                c.text(cfg_txt, cfg_x + 8, 5, cfg_tw + 2, 28, 12.0, 500, th.text, LEFT | VCENTER)
                icons.draw_icon(c, icons.ICON_CHEV_DOWN, cfg_x + cfg_w - 10, hdr_cy, 9, th.text_soft)
                self.hits.append(Hit(cfg_x, 5, cfg_w, 28, A_CONFIG_COMBO, cfg_x))
                host.header_exclude(cfg_x, 5, cfg_w, 28)
                if running:
                    var sp_x = cfg_x - 20
                    var ang = Float32((self.frame_no * 18) % 360)
                    c.circle_f(Float32(sp_x), Float32(hdr_cy), Float32(6.0), with_alpha(th.accent, 65), Float32(1.8))
                    c.arc(sp_x, hdr_cy, 6, ang, Float32(250.0), th.accent, 2)
            elif rx - mx0 >= 96:
                if running:
                    rx -= 28
                    self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_STOP, th.stop_red, A_STOP, 0, False)
                rx -= 30
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_BUILD, th.text_soft if not running else th.text_dim, A_BUILD, 0, False)
                rx -= 30
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_RUN_HOLLOW, th.run_green if not running else th.text_dim, A_RUN, 0, False)
        else:
            # Compact PyCharm New UI Header: Hamburger -> Project Switcher -> Git Branch -> Run Cluster
            self._hdr_icon_btn(c, hx, 5, 28, 28, icons.ICON_MENU, th.text_soft, A_HAMBURGER, 0, False)
            hx += 34
            var pname = self.project.name() if self.project.root.byte_length() > 0 else self._tr("No Project")
            var ptw = min(180, c.text_w(pname, 12.5, 500))
            var pw = 30 + ptw + 20
            var phov = self._cur_hov(hx, 5, pw, 28)
            if phov or self.popup_kind == POPUP_PROJECTS:
                c.rect(hx, 5, pw, 28, th.hover, 6)
            var bcols = project_badge_colors(pname)
            icons.project_badge(c, hx + 6, 9, 20, project_initials(pname), bcols[0], bcols[1])
            c.text(pname, hx + 31, 5, ptw + 4, 28, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, hx + pw - 10, hdr_cy, 9, th.text_soft)
            self.hits.append(Hit(hx, 5, pw, 28, A_PROJECT_POPUP, hx))
            host.header_exclude(hx, 5, pw, 28)
            hx += pw + 4

            if self.git.is_repo:
                var bname = self.git.branch
                var btw = min(130, c.text_w(bname, 12.0, 400))
                var gw = 24 + btw + (12 if len(self.git.files) > 0 else 0) + 16
                if hx + gw < self.w - 360:
                    var ghov = self._cur_hov(hx, 5, gw, 28)
                    var gopen = self.popup_kind == POPUP_GIT_BRANCHES
                    if gopen:
                        c.rect(hx, 5, gw, 28, with_alpha(th.accent, 42), 6)
                        c.outline(hx, 5, gw, 28, with_alpha(th.accent, 110), 6)
                    elif ghov:
                        c.rect(hx, 5, gw, 28, th.hover, 6)
                    icons.draw_icon(c, icons.ICON_GIT, hx + 12, hdr_cy, 15, th.accent if gopen else th.text_soft)
                    c.text(bname, hx + 23, 5, btw + 2, 28, 12.0, 500 if gopen else 400, th.text, LEFT | VCENTER | ELLIPSIS)
                    if len(self.git.files) > 0:
                        c.circle(hx + 23 + btw + 6, hdr_cy, 2, th.accent)
                    icons.draw_icon(c, icons.ICON_CHEV_DOWN, hx + gw - 9, hdr_cy, 9, th.text_soft)
                    self.hits.append(Hit(hx, 5, gw, 28, A_GIT_POPUP_OPEN, hx))
                    host.header_exclude(hx, 5, gw, 28)

            # PyCharm 2025 Run Widget Cluster
            var running = self.job_active()
            rx -= 26
            self._hdr_icon_btn(c, rx, 5, 26, 28, icons.ICON_MORE_VERT, th.text_soft, A_MENU_RUN, rx - 180, False)
            if running:
                rx -= 28
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_STOP, th.stop_red, A_STOP, 0, False)
            rx -= 30
            self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_BUILD, th.text_soft if not running else th.text_dim, A_BUILD, 0, False)
            rx -= 30
            self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_RUN_HOLLOW, th.run_green if not running else th.text_dim, A_RUN, 0, False)
            rx -= 6
            var cfg_txt = self._tr(self.run_configs[self.run_cfg_idx].name) if (self.run_cfg_idx >= 0 and self.run_cfg_idx < len(self.run_configs)) else (self._tr("Current File") if self.settings.config == 0 else "Release")
            var cfg_tw = min(160, c.text_w(cfg_txt, 12.0, 500))
            var cfg_w = cfg_tw + 26
            var cfg_x = rx - cfg_w
            var chov = self._cur_hov(cfg_x, 5, cfg_w, 28)
            if chov or self.popup_kind == POPUP_CONFIG:
                c.rect(cfg_x, 5, cfg_w, 28, th.hover, 6)
            c.text(cfg_txt, cfg_x + 8, 5, cfg_tw + 2, 28, 12.0, 500, th.text, LEFT | VCENTER)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, cfg_x + cfg_w - 10, hdr_cy, 9, th.text_soft)
            self.hits.append(Hit(cfg_x, 5, cfg_w, 28, A_CONFIG_COMBO, cfg_x))
            host.header_exclude(cfg_x, 5, cfg_w, 28)

            if running:
                var sp_x = cfg_x - 20
                var ang = Float32((self.frame_no * 18) % 360)
                c.circle_f(Float32(sp_x), Float32(hdr_cy), Float32(6.0), with_alpha(th.accent, 65), Float32(1.8))
                c.arc(sp_x, hdr_cy, 6, ang, Float32(250.0), th.accent, 2)

        # Crisp 1px header bottom divider across entire window
        c.line(0, HEADER_H - 1, self.w, HEADER_H - 1, th.border)
        var top_y = HEADER_H

        # --- Seamless edge-to-edge workspace geometry (ZERO gaps / floating cards!)
        var body_top = top_y
        var body_bottom = self.h - SB_H
        if body_bottom < body_top + 80:
            body_bottom = body_top + 80
        var body_h = body_bottom - body_top

        # --- 2) Left Tool Window Stripe (40px wide, 1px right hairline)
        c.rect(0, body_top, STRIPE_W, body_h, th.bg)
        c.line(STRIPE_W - 1, body_top, STRIPE_W - 1, body_bottom, th.border)

        var eff_sidebar = self.sidebar_open and self.w >= 760
        var side_w = self.sidebar_w if eff_sidebar else 0
        if side_w > self.w - STRIPE_W - RIGHT_STRIPE_W - 280:
            side_w = max(150, self.w - STRIPE_W - RIGHT_STRIPE_W - 280)

        var all_top_d = self._all_diags()
        var err_cnt = count_errors(all_top_d)
        var warn_cnt = count_warnings(all_top_d)

        # Left Stripe TOP group (exact PyCharm 2025 order: Project, Commit, Git, Structure, More)
        var lt_icons = List[Int]()
        lt_icons.append(icons.ICON_FILES)
        lt_icons.append(icons.ICON_COMMIT)
        lt_icons.append(icons.ICON_GIT)
        lt_icons.append(icons.ICON_STRUCTURE)
        lt_icons.append(icons.ICON_MORE_HORIZ)
        for i in range(len(lt_icons)):
            var iy = body_top + 6 + i * 38
            var sel = (
                (i == 0 and eff_sidebar and self.left_tab == LEFT_PROJECT)
                or (i == 1 and eff_sidebar and self.left_tab == LEFT_GIT)
                or (i == 3 and eff_sidebar and self.left_tab == LEFT_STRUCTURE)
                or (i == 2 and self.panel_open and self.bottom_tab == BOT_GIT)
            )
            var hov = self._cur_hov(4, iy, 32, 32)
            if sel:
                c.rect(4, iy, 32, 32, th.active, 6)
            elif hov:
                c.rect(4, iy, 32, 32, th.hover, 6)
            icons.draw_icon(c, lt_icons[i], 20, iy + 16, 16, th.text if sel else th.text_soft)
            if (i == 1 or i == 2) and len(self.git.files) > 0:
                c.circle(31, iy + 7, 2, th.accent)
            if i == 0:
                self.hits.append(Hit(4, iy, 32, 32, A_LEFT_TAB, LEFT_PROJECT))
            elif i == 1:
                self.hits.append(Hit(4, iy, 32, 32, A_LEFT_TAB, LEFT_GIT))
            elif i == 2:
                self.hits.append(Hit(4, iy, 32, 32, A_PANEL_TAB, BOT_GIT))
            elif i == 3:
                self.hits.append(Hit(4, iy, 32, 32, A_LEFT_TAB, LEFT_STRUCTURE))
            else:
                self.hits.append(Hit(4, iy, 32, 32, A_MENU_VIEW, STRIPE_W + 4))

        # Tool windows anchored to the bottom left.
        var lb_icons = List[Int]()
        lb_icons.append(icons.ICON_TODO)
        lb_icons.append(icons.ICON_LLVM)
        lb_icons.append(icons.ICON_DEBUG)
        lb_icons.append(icons.ICON_RUN_EXE)
        lb_icons.append(icons.ICON_TERMINAL)
        lb_icons.append(icons.ICON_PROBLEMS)
        lb_icons.append(icons.ICON_SEARCH)
        var lb_tabs = List[Int]()
        lb_tabs.append(BOT_TODO)
        lb_tabs.append(BOT_EMIT)
        lb_tabs.append(BOT_DEBUG)
        lb_tabs.append(BOT_RUN)
        lb_tabs.append(BOT_TERMINAL)
        lb_tabs.append(BOT_PROBLEMS)
        lb_tabs.append(BOT_SEARCH)
        for i in range(len(lb_icons)):
            var iy = body_bottom - 38 - (len(lb_icons) - 1 - i) * 38
            if iy < body_top + 204:
                continue
            var bt = lb_tabs[i]
            var sel = self.panel_open and self.bottom_tab == bt
            var hov = self._cur_hov(4, iy, 32, 32)
            if sel:
                c.rect(4, iy, 32, 32, th.active, 6)
            elif hov:
                c.rect(4, iy, 32, 32, th.hover, 6)
            icons.draw_icon(c, lb_icons[i], 20, iy + 16, 16, th.text if sel else th.text_soft)
            if bt == BOT_PROBLEMS and (err_cnt > 0 or warn_cnt > 0):
                c.circle(31, iy + 7, 3, th.error if err_cnt > 0 else th.warning)
            elif bt == BOT_TODO and len(self.todos) > 0:
                c.circle(31, iy + 7, 2, th.warning)
            self.hits.append(Hit(4, iy, 32, 32, A_PANEL_TAB, bt))

        # --- 3) Right Tool Window Stripe (40px wide, 1px left hairline)
        var rs_x = self.w - RIGHT_STRIPE_W
        c.rect(rs_x, body_top, RIGHT_STRIPE_W, body_h, th.bg)
        c.line(rs_x, body_top, rs_x, body_bottom, th.border)
        var r_icons = List[Int]()
        r_icons.append(icons.ICON_BELL)
        r_icons.append(icons.ICON_BOOKMARKS)
        r_icons.append(icons.ICON_SPLIT)
        r_icons.append(icons.ICON_MINIMAP)
        r_icons.append(icons.ICON_FORMAT)
        var r_acts = List[Int]()
        r_acts.append(A_NOTIF_OPEN)
        r_acts.append(A_BOOKMARK_POPUP)
        r_acts.append(A_TOGGLE_SPLIT)
        r_acts.append(A_TOGGLE_MINIMAP)
        r_acts.append(A_FORMAT_DOC)
        for i in range(len(r_icons)):
            var iy = body_top + 6 + i * 38
            var sel = (
                (i == 0 and self.popup_kind == POPUP_NOTIFICATIONS)
                or (i == 1 and self.popup_kind == POPUP_BOOKMARKS)
                or (i == 2 and self.split_on)
                or (i == 3 and self.minimap_on)
            )
            var hov = self._cur_hov(rs_x + 4, iy, 32, 32)
            if sel:
                c.rect(rs_x + 4, iy, 32, 32, th.active, 6)
            elif hov:
                c.rect(rs_x + 4, iy, 32, 32, th.hover, 6)
            icons.draw_icon(c, r_icons[i], rs_x + 20, iy + 16, 16, th.text if sel else th.text_soft)
            if i == 0 and self.notif_unread > 0:
                c.circle(rs_x + 31, iy + 7, 3, th.accent)
            elif i == 1 and len(self.bookmarks) > 0:
                c.circle(rs_x + 31, iy + 7, 2, th.warning)
            self.hits.append(Hit(rs_x + 4, iy, 32, 32, r_acts[i], 0))

        # --- 4) Bottom Tool Window height (full width between stripes like PyCharm!)
        var ws_x = STRIPE_W
        var ws_w = max(160, rs_x - STRIPE_W)
        var ph = 0
        if self.panel_open:
            ph = clamp_int(self.panel_h, 90, max(90, body_h - 150))
        self.panel_h_cur = ph
        var panel_y = body_bottom - ph
        var upper_bottom = panel_y if self.panel_open else body_bottom
        var upper_h = max(60, upper_bottom - body_top)

        # --- 5) Left Tool Window: Project / Structure (flush, 38px header aligned with tabs!)
        var ed_x = STRIPE_W + (side_w if eff_sidebar else 0)
        var ed_right = rs_x
        var ed_w = max(160, ed_right - ed_x)

        if eff_sidebar and side_w > 0:
            var sx0 = STRIPE_W
            c.rect(sx0, body_top, side_w, upper_h, th.panel)
            c.line(sx0 + side_w - 1, body_top, sx0 + side_w - 1, upper_bottom, th.border)
            # 38px Header — aligns TO THE PIXEL with Editor Tab Bar!
            var stitle = self._tr("Project") if self.left_tab == LEFT_PROJECT else (self._tr("Commit") if self.left_tab == LEFT_GIT else self._tr("Structure"))
            var stw = c.text_w(stitle, 12.5, 600)
            var v_hov = self._cur_hov(sx0 + 10, body_top + 6, stw + 24, 26)
            if v_hov:
                c.rect(sx0 + 10, body_top + 6, stw + 24, 26, th.hover, 5)
            c.text(stitle, sx0 + 16, body_top, stw + 4, TABBAR_H, 12.5, 600, th.text, LEFT | VCENTER)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, sx0 + 16 + stw + 9, body_top + TABBAR_H // 2, 9, th.text_soft)
            self.hits.append(Hit(sx0 + 10, body_top + 6, stw + 24, 26, A_PROJECT_VIEW_POPUP, sx0 + 10))
            if self.left_tab == LEFT_PROJECT:
                var tbx = sx0 + side_w - 52
                if self.project.root.byte_length() > 0:
                    if self._cur_hov(tbx, body_top + 8, 22, 22):
                        c.rect(tbx, body_top + 8, 22, 22, th.hover, 5)
                    icons.draw_icon(c, icons.ICON_COLLAPSE_ALL, tbx + 11, body_top + 19, 14, th.text_soft)
                    self.hits.append(Hit(tbx, body_top + 8, 22, 22, A_TREE_COLLAPSE_ALL, 0))
                    tbx -= 24
                    if self._cur_hov(tbx, body_top + 8, 22, 22):
                        c.rect(tbx, body_top + 8, 22, 22, th.hover, 5)
                    icons.draw_icon(c, icons.ICON_TARGET, tbx + 11, body_top + 19, 14, th.text_soft)
                    self.hits.append(Hit(tbx, body_top + 8, 22, 22, A_TREE_LOCATE, 0))
                    tbx -= 24
                    if self._cur_hov(tbx, body_top + 8, 22, 22):
                        c.rect(tbx, body_top + 8, 22, 22, th.hover, 5)
                    icons.draw_icon(c, icons.ICON_PLUS, tbx + 11, body_top + 19, 14, th.text_soft)
                    self.hits.append(Hit(tbx, body_top + 8, 22, 22, A_TREE_NEW_FILE, -1))
                    tbx -= 24
                if self._cur_hov(tbx, body_top + 8, 22, 22):
                    c.rect(tbx, body_top + 8, 22, 22, th.hover, 5)
                icons.draw_icon(c, icons.ICON_REFRESH, tbx + 11, body_top + 19, 14, th.text_soft)
                self.hits.append(Hit(tbx, body_top + 8, 22, 22, A_REFRESH_TREE, 0))
            elif self.left_tab == LEFT_GIT:
                var rbx = sx0 + side_w - 52
                if self._cur_hov(rbx, body_top + 8, 22, 22):
                    c.rect(rbx, body_top + 8, 22, 22, th.hover, 5)
                icons.draw_icon(c, icons.ICON_REFRESH, rbx + 11, body_top + 19, 15, th.text_soft)
                self.hits.append(Hit(rbx, body_top + 8, 22, 22, A_GIT_REFRESH, 0))
            else:
                var sbx = sx0 + side_w - 56
                if self.struct_alpha:
                    c.rect(sbx, body_top + 8, 24, 22, th.active, 5)
                elif self._cur_hov(sbx, body_top + 8, 24, 22):
                    c.rect(sbx, body_top + 8, 24, 22, th.hover, 5)
                c.text("A-Z", sbx, body_top + 8, 24, 22, 9.5, 600, th.accent if self.struct_alpha else th.text_soft, CENTER | VCENTER)
                self.hits.append(Hit(sbx, body_top + 8, 24, 22, A_STRUCT_SORT, 0))
            var mbx = sx0 + side_w - 28
            if self._cur_hov(mbx, body_top + 8, 22, 22):
                c.rect(mbx, body_top + 8, 22, 22, th.hover, 5)
            icons.draw_icon(c, icons.ICON_MIN, mbx + 11, body_top + 19, 14, th.text_soft)
            self.hits.append(Hit(mbx, body_top + 8, 22, 22, A_TOGGLE_SIDEBAR, 0))
            c.line(sx0, body_top + TABBAR_H - 1, sx0 + side_w - 1, body_top + TABBAR_H - 1, th.border)

            c.clip(sx0, body_top + TABBAR_H, side_w - 1, upper_h - TABBAR_H)
            if self.left_tab == LEFT_PROJECT:
                if self.project.root.byte_length() == 0:
                    c.text(self._tr("No folder opened"), sx0 + 16, body_top + TABBAR_H + 14, side_w - 32, 20, 12.0, 500, th.text_soft, LEFT | VCENTER)
                    self._btn(c, sx0 + 16, body_top + TABBAR_H + 42, min(160, side_w - 32), 30, A_OPEN_FOLDER, 0, self._tr("Open Folder"), icons.ICON_FOLDER, 1, True)
                else:
                    # Exact PyCharm root row: full-width subtle highlight + 3px left accent indicator (clickable to collapse/expand!)
                    var root_y = body_top + TABBAR_H + 4
                    var root_hov = self._cur_hov(sx0, root_y, side_w - 1, TREE_ROW_H)
                    c.rect(sx0, root_y, side_w - 1, TREE_ROW_H, th.hover if root_hov else with_alpha(th.active, 85), 0)
                    c.rect(sx0, root_y, 3, TREE_ROW_H, th.accent, 0)
                    icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.project_root_open else icons.ICON_CHEV_RIGHT, sx0 + 14, root_y + TREE_ROW_H // 2, 9, th.text_soft)
                    icons.draw_icon(c, icons.ICON_FOLDER_OPEN if self.project_root_open else icons.ICON_FOLDER, sx0 + 29, root_y + TREE_ROW_H // 2, 16, th.text_soft)
                    var rname = self.project.name()
                    var rnw = c.text_w(rname, 12.5, 600)
                    c.text(rname, sx0 + 42, root_y, rnw + 4, TREE_ROW_H, 12.5, 600, th.text, LEFT | VCENTER)
                    var rpx = sx0 + 42 + rnw + 6
                    if rpx < sx0 + side_w - 20:
                        c.text(self.project.root, rpx, root_y, sx0 + side_w - 10 - rpx, TREE_ROW_H, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                    self.hits.append(Hit(sx0, root_y, side_w - 1, TREE_ROW_H, A_TREE_ROOT_TOGGLE, 0))
                    var active_path = self.tabs[self.active].path if self.has_tab() else ""
                    var rows_y = root_y + TREE_ROW_H + 2
                    var vis = max(1, (upper_bottom - rows_y - 30) // TREE_ROW_H)
                    var total = len(self.project.rows) if self.project_root_open else 0
                    self.tree_scroll = clamp_int(self.tree_scroll, 0, max(0, total - vis))
                    var last_ry = rows_y
                    for k in range(self.tree_scroll, min(total, self.tree_scroll + vis + 1)):
                        var ry = rows_y + (k - self.tree_scroll) * TREE_ROW_H
                        if ry + TREE_ROW_H > upper_bottom - 28:
                            break
                        last_ry = ry + TREE_ROW_H
                        var row = self.project.rows[k].copy()
                        var sel = active_path.byte_length() > 0 and path_eq(active_path, row.path) and not row.is_dir
                        var hov = self._cur_hov(sx0, ry, side_w - 1, TREE_ROW_H)
                        if sel:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.active, 0)
                        elif hov:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.hover, 0)
                        var ix0 = sx0 + 22 + row.depth * 18
                        if row.is_dir:
                            icons.draw_icon(c, icons.ICON_CHEV_DOWN if row.expanded else icons.ICON_CHEV_RIGHT, ix0 + 3, ry + TREE_ROW_H // 2, 9, th.text_dim)
                            icons.draw_icon(c, icons.ICON_FOLDER_OPEN if row.expanded else icons.ICON_FOLDER, ix0 + 18, ry + TREE_ROW_H // 2, 16, th.text_soft)
                        else:
                            icons.draw_icon(c, _file_icon(row.name), ix0 + 18, ry + TREE_ROW_H // 2, 16, th.text_soft)
                        var row_col = th.text if (row.is_dir or sel) else th.text_soft
                        if not row.is_dir and self.git.is_repo:
                            var gst = git_status_for_path(self.git, row.path)
                            if gst == "M" or gst == "R":
                                row_col = th.accent
                            elif gst == "A" or gst == "?":
                                row_col = th.success
                            elif gst == "D":
                                row_col = th.error
                        c.text(row.name, ix0 + 31, ry, max(20, side_w - (ix0 - sx0) - 38), TREE_ROW_H, 12.5, 500 if sel else 400, row_col, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(sx0, ry, side_w - 1, TREE_ROW_H, A_TREE, k))
                    if total > vis:
                        var sb_h = max(24, upper_bottom - 30 - rows_y)
                        var th_h = max(22, sb_h * vis // total)
                        var th_y = rows_y + (sb_h - th_h) * self.tree_scroll // max(1, total - vis)
                        c.rect(sx0 + side_w - 6, th_y, 3, th_h, with_alpha(th.text_dim, 120), 2)
                    # PyCharm-style Expandable External Libraries (browseable Mojo SDK stdlib stubs!)
                    var ext_y = min(last_ry + 4, upper_bottom - (180 if self.ext_libs_open else 26))
                    if ext_y >= rows_y:
                        var ehov = self._cur_hov(sx0, ext_y, side_w - 1, TREE_ROW_H)
                        if ehov:
                            c.rect(sx0, ext_y, side_w - 1, TREE_ROW_H, th.hover, 0)
                        icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.ext_libs_open else icons.ICON_CHEV_RIGHT, sx0 + 14, ext_y + TREE_ROW_H // 2, 9, th.text_dim)
                        icons.draw_icon(c, icons.ICON_LIBRARY, sx0 + 29, ext_y + TREE_ROW_H // 2, 14, th.accent if self.ext_libs_open else th.text_dim)
                        c.text(self._tr("External Libraries"), sx0 + 42, ext_y, max(20, side_w - 50), TREE_ROW_H, 12.0, 500 if self.ext_libs_open else 400, th.text_soft if self.ext_libs_open else th.text_dim, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(sx0, ext_y, side_w - 1, TREE_ROW_H, A_EXT_LIB_TOGGLE, 0))
                        if self.ext_libs_open:
                            var mods = stdlib_modules()
                            var my_l = ext_y + TREE_ROW_H
                            for mi in range(len(mods)):
                                if my_l + 22 > upper_bottom - 2:
                                    break
                                if mods[mi].name == "std":
                                    continue
                                var mhov = self._cur_hov(sx0, my_l, side_w - 1, 22)
                                if mhov:
                                    c.rect(sx0, my_l, side_w - 1, 22, th.hover, 0)
                                icons.draw_icon(c, icons.ICON_MOJO, sx0 + 34, my_l + 11, 13, th.text_soft)
                                c.text(mods[mi].name, sx0 + 46, my_l, max(20, side_w - 54), 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                                self.hits.append(Hit(sx0, my_l, side_w - 1, 22, A_EXT_LIB_OPEN, mi))
                                my_l += 22
            elif self.left_tab == LEFT_GIT:
                self._draw_commit_sidebar(c, sx0, body_top + TABBAR_H, side_w - 1, upper_h - TABBAR_H)
            else:
                # Structure outline (with optional A-Z sort & live active enclosing symbol highlight!)
                if len(self.outline) == 0:
                    c.text(self._tr("No symbols in active file"), sx0 + 16, body_top + TABBAR_H + 14, side_w - 32, 22, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                else:
                    var order = List[Int]()
                    for oi in range(len(self.outline)):
                        order.append(oi)
                    if self.struct_alpha:
                        for i in range(len(order)):
                            for j in range(i + 1, len(order)):
                                if self.outline[order[j]].name.lower() < self.outline[order[i]].name.lower():
                                    var tmp = order[i]
                                    order[i] = order[j]
                                    order[j] = tmp
                    var cur_ln = self.tabs[self.active].line if self.has_tab() else -1
                    var active_sym_idx = -1
                    for oi in range(len(self.outline)):
                        if self.outline[oi].line <= cur_ln:
                            active_sym_idx = oi
                    var rows_y = body_top + TABBAR_H + 4
                    var vis = max(1, (upper_bottom - rows_y - 6) // TREE_ROW_H)
                    var total = len(order)
                    self.struct_scroll = clamp_int(self.struct_scroll, 0, max(0, total - vis))
                    for k in range(self.struct_scroll, min(total, self.struct_scroll + vis + 1)):
                        var ry = rows_y + (k - self.struct_scroll) * TREE_ROW_H
                        if ry + TREE_ROW_H > upper_bottom - 4:
                            break
                        var oi = order[k]
                        var sym = self.outline[oi].copy()
                        var is_cur_s = oi == active_sym_idx
                        var hov = self._cur_hov(sx0, ry, side_w - 1, TREE_ROW_H)
                        if is_cur_s:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.active, 0)
                        elif hov:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.hover, 0)
                        var ix0 = sx0 + 14 + (0 if self.struct_alpha else sym.depth * 16)
                        var badge_s = "f"
                        var badge_c = th.syn_func
                        if sym.kind == SYM_STRUCT:
                            badge_s = "S"
                            badge_c = th.syn_type
                        elif sym.kind == SYM_VAR:
                            badge_s = "v"
                            badge_c = th.syn_self
                        elif sym.kind == SYM_ALIAS:
                            badge_s = "c"
                            badge_c = th.syn_decorator
                        c.rect(ix0, ry + 5, 14, 14, with_alpha(badge_c, 42), 4)
                        c.text(badge_s, ix0, ry + 5, 14, 14, 10.0, 700, badge_c, CENTER | VCENTER)
                        c.text(sym.name, ix0 + 20, ry, max(20, side_w - (ix0 - sx0) - 30), TREE_ROW_H, 12.0, 600 if is_cur_s else 400, th.text, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(sx0, ry, side_w - 1, TREE_ROW_H, A_STRUCT_PICK, oi))
            c.unclip()
            self.hits.append(Hit(sx0 + side_w - 6, body_top, 6, upper_h, A_DRAG_SIDEBAR, 0))

        # --- 6) Editor Pane (seamless edge-to-edge, auto-sized flat PyCharm tabs!)
        c.rect(ed_x, body_top, ed_w, upper_h, th.editor_bg)
        var tabbar_y = body_top
        var find_h = (70 if self.find_replace else 40) if (self.find_open and self.has_tab()) else 0
        var ed_sci_y = tabbar_y + TABBAR_H + find_h + (2 if find_h > 0 else 0)
        var ed_sci_h = max(0, upper_bottom - ed_sci_y)

        if len(self.tabs) == 0:
            self._place_sci(ed_x, ed_sci_y, ed_w, ed_sci_h)
            self._place_split(0, 0, 0, 0)
            self._place_minimap(0, 0, 0, 0)
            # PyCharm-style minimalist empty editor state
            var cy0 = body_top + max(40, (upper_h - 140) // 2)
            var cx0 = ed_x + max(24, (ed_w - 300) // 2)
            var hints_l = List[String]()
            hints_l.append(self._tr("Search Everywhere"))
            hints_l.append(self._tr("Go to File"))
            hints_l.append(self._tr("Find in Files"))
            hints_l.append(self._tr("New File"))
            var hints_k = List[String]()
            hints_k.append(self._tr("Double Shift"))
            hints_k.append(self.keymap.display(A_PALETTE_OPEN, SEARCH_FILES, ""))
            hints_k.append(self.keymap.display(A_FIF_OPEN, 0, ""))
            hints_k.append(self.keymap.display(A_NEW, 0, ""))
            for hi in range(len(hints_l)):
                var hy = cy0 + hi * 30
                c.text(hints_l[hi], cx0, hy, 168, 24, 12.5, 400, th.text_dim, RIGHT | VCENTER)
                c.text(hints_k[hi], cx0 + 184, hy, 120, 24, 12.0, 500, th.text_soft, LEFT | VCENTER, FONT_MONO)
        elif self.split_on and ed_sci_h >= (160 if self.split_down else 90) and ed_w >= (160 if self.split_down else 385):
            self._place_minimap(0, 0, 0, 0)
            if find_h > 0:
                self._draw_find_bar(c, ed_x, tabbar_y, ed_w, find_h)
            _ = self._poll_scroll()
            var pad = HSCROLL_H if self.hscroll_width > self.hscroll_vw + 8 else 0
            self._draw_panes(c, ed_x, ed_sci_y - TABBAR_H, ed_w, ed_sci_h + TABBAR_H, pad)
            if pad != (HSCROLL_H if self.hscroll_width > self.hscroll_vw + 8 else 0):
                self.dirty = True
        else:
            c.rect(ed_x, tabbar_y, ed_w, TABBAR_H, th.bg)
            c.line(ed_x, tabbar_y + TABBAR_H - 1, ed_x + ed_w, tabbar_y + TABBAR_H - 1, th.border)
            var insp_w = 104 if (err_cnt + warn_cnt > 0) else 28
            var right_tools_w = insp_w + 10
            var tab_area_w = max(80, ed_w - right_tools_w - 44)
            var nt = len(self.tabs)
            var twidths = List[Int]()
            var total_tw = 0
            for ti in range(nt):
                var nw = c.text_w(self.tabs[ti].name, 12.0, 500)
                var extra_w = (68 if self.tabs[ti].dirty else 56) + (14 if self.tabs[ti].pinned else 0)
                var cw_t = clamp_int(nw + extra_w, 96, 212)
                twidths.append(cw_t)
                total_tw += cw_t
            self.tab_scroll = clamp_int(self.tab_scroll, 0, max(0, nt - 1))
            if self.tab_scroll_ensure and self.active >= 0 and self.active < nt:
                self.tab_scroll_ensure = False
                if self.active < self.tab_scroll:
                    self.tab_scroll = self.active
                while self.tab_scroll < self.active:
                    var span_w = 0
                    for si in range(self.tab_scroll, self.active + 1):
                        span_w += twidths[si]
                    if span_w <= tab_area_w:
                        break
                    self.tab_scroll += 1
            self.tab_drag_tw = max(96, total_tw // max(1, nt))
            c.clip(ed_x, tabbar_y, tab_area_w, TABBAR_H)
            var tx = ed_x
            var overflow = total_tw > tab_area_w
            for i in range(self.tab_scroll, nt):
                var tw = twidths[i]
                if tx >= ed_x + tab_area_w:
                    break
                self._draw_file_tab(c, i, tx, tabbar_y, tw, i == self.active, True, False)
                tx += tw
            c.unclip()

            # Far right of Tab Bar: overflow arrows (when needed) + PyCharm Inspection Widget (✓ / ⚠ N ∧ ∨)
            var ix_w = ed_x + ed_w - insp_w - 8
            if overflow:
                self._hdr_tab_icon(c, ix_w - 46, tabbar_y + 8, 20, 22, icons.ICON_CHEV_LEFT, th.text_soft, A_TAB_SCROLL_L, 0, False)
                self._hdr_tab_icon(c, ix_w - 24, tabbar_y + 8, 20, 22, icons.ICON_CHEV_RIGHT, th.text_soft, A_TAB_SCROLL_R, 0, False)
            if err_cnt + warn_cnt > 0:
                var ipx = ix_w + 6
                if err_cnt > 0:
                    icons.draw_icon(c, icons.ICON_ERROR, ipx + 5, tabbar_y + TABBAR_H // 2, 13, th.error)
                    c.text(String(err_cnt), ipx + 14, tabbar_y, 16, TABBAR_H, 11.0, 600, th.error, LEFT | VCENTER)
                    ipx += 28
                if warn_cnt > 0:
                    icons.draw_icon(c, icons.ICON_WARNING, ipx + 5, tabbar_y + TABBAR_H // 2, 13, th.warning)
                    c.text(String(warn_cnt), ipx + 14, tabbar_y, 16, TABBAR_H, 11.0, 600, th.warning, LEFT | VCENTER)
                self.hits.append(Hit(ix_w, tabbar_y + 6, insp_w - 40, 26, A_STATUS_PROBLEMS, 0))
                self._hdr_tab_icon(c, ix_w + insp_w - 38, tabbar_y + 8, 18, 22, icons.ICON_CHEV_UP, th.text_soft, A_PREV_DIAG, 0, False)
                self._hdr_tab_icon(c, ix_w + insp_w - 19, tabbar_y + 8, 18, 22, icons.ICON_CHEV_DOWN, th.text_soft, A_NEXT_DIAG, 0, False)
            else:
                self._hdr_tab_icon(c, ix_w + 2, tabbar_y + 8, 22, 22, icons.ICON_CHECK, th.success, A_STATUS_PROBLEMS, 0, False)

            # Find/replace bar
            if find_h > 0:
                self._draw_find_bar(c, ed_x, tabbar_y + TABBAR_H, ed_w, find_h)

            # Editor Scintilla + custom 14px PyCharm overlay scrollbar & Error Stripe
            var inner_x = ed_x
            var inner_w = max(40, ed_w)
            var mm_w = 82 if (self.minimap_on and inner_w >= 540 and not self.split_on) else 0
            var main_pane_w = inner_w - mm_w - VSCROLL_W
            # Poll scroll info BEFORE placing Scintilla so horizontal scrollbar space is reserved immediately
            _ = self._poll_scroll()
            var sb_h_pad = HSCROLL_H if (self.hscroll_width > self.hscroll_vw + 8) else 0
            var sci_draw_h = max(20, ed_sci_h - sb_h_pad)
            self._place_sci(inner_x, ed_sci_y, main_pane_w, sci_draw_h)
            self._place_split(0, 0, 0, 0)
            self._draw_custom_scrollbars(c, inner_x, ed_sci_y, main_pane_w, ed_sci_h)
            # If polling after placement just revealed horizontal overflow (first frame on wide file), redraw once cleanly
            var sb_h_pad_after = HSCROLL_H if (self.hscroll_width > self.hscroll_vw + 8) else 0
            if sb_h_pad_after != sb_h_pad:
                self.dirty = True
            if mm_w > 0:
                c.line(inner_x + main_pane_w + VSCROLL_W, ed_sci_y, inner_x + main_pane_w + VSCROLL_W, ed_sci_y + ed_sci_h, th.border)
                self._place_minimap(inner_x + main_pane_w + VSCROLL_W + 1, ed_sci_y, mm_w - 1, ed_sci_h)
            else:
                self._place_minimap(0, 0, 0, 0)

        # --- 7) Bottom Tool Window (flush edge-to-edge full width between stripes!)
        if self.panel_open and ph > 0 and ws_w > 0:
            c.rect(ws_x, panel_y, ws_w, ph, th.panel)
            c.line(ws_x, panel_y, ws_x + ws_w, panel_y, th.border)
            c.line(ws_x, panel_y + PANEL_HEAD_H - 1, ws_x + ws_w, panel_y + PANEL_HEAD_H - 1, th.border)
            var pnames = List[String]()
            pnames.append(self._tr("Problems"))
            pnames.append(self._tr("Run"))
            pnames.append(self._tr("Terminal"))
            pnames.append(self._tr("Find"))
            pnames.append("Git")
            pnames.append("LLVM / ASM")
            pnames.append("TODO")
            pnames.append(self._tr("Debug"))
            var px0 = ws_x + 10
            for i in range(len(pnames)):
                var lw = c.text_w(pnames[i], 12.0, 600)
                var badge_str = ""
                var badge_col = th.accent
                var badge_w = 0
                if i == BOT_PROBLEMS and len(all_top_d) > 0:
                    badge_str = String(len(all_top_d))
                    badge_col = th.error if err_cnt > 0 else th.warning
                    badge_w = max(18, c.text_w(badge_str, 10.0, 700) + 8)
                elif i == BOT_GIT and len(self.git.files) > 0:
                    badge_str = String(len(self.git.files))
                    badge_col = th.accent
                    badge_w = max(18, c.text_w(badge_str, 10.0, 700) + 8)
                elif i == BOT_TODO and len(self.todos) > 0:
                    badge_str = String(len(self.todos))
                    badge_col = th.warning
                    badge_w = max(18, c.text_w(badge_str, 10.0, 700) + 8)
                var badge_extra = (badge_w + 6) if badge_w > 0 else 0
                var item_w = lw + 18 + badge_extra
                var hov = self._cur_hov(px0, panel_y + 1, item_w, PANEL_HEAD_H - 2)
                var is_act = self.bottom_tab == i
                var col = th.text if (is_act or hov) else th.text_soft
                c.text(pnames[i], px0 + 9, panel_y, lw + 2, PANEL_HEAD_H, 12.0, 600 if is_act else 400, col, LEFT | VCENTER)
                if badge_w > 0:
                    c.rect(px0 + 9 + lw + 5, panel_y + 9, badge_w, 15, with_alpha(badge_col, 48), 7)
                    c.text(badge_str, px0 + 9 + lw + 5, panel_y + 9, badge_w, 15, 10.0, 700, badge_col, CENTER | VCENTER)
                if is_act:
                    c.rect(px0 + 4, panel_y + PANEL_HEAD_H - 3, item_w - 8, 3, th.accent, 0)
                self.hits.append(Hit(px0, panel_y + 1, item_w, PANEL_HEAD_H - 2, A_PANEL_TAB, i))
                px0 += item_w + 4

            var pbx = ws_x + ws_w - 30
            if self._cur_hov(pbx, panel_y + 6, 22, 22):
                c.rect(pbx, panel_y + 6, 22, 22, th.hover, 5)
            icons.draw_icon(c, icons.ICON_MIN, pbx + 11, panel_y + 17, 14, th.text_soft)
            self.hits.append(Hit(pbx, panel_y + 6, 22, 22, A_PANEL_CLOSE, 0))
            if self.bottom_tab == BOT_RUN:
                self._hdr_tab_icon(c, pbx - 28, panel_y + 6, 22, 22, icons.ICON_TRASH, th.text_soft, A_OUTPUT_CLEAR, 0, False)

            var cy_p = panel_y + PANEL_HEAD_H
            var ch_p = max(10, ph - PANEL_HEAD_H)
            c.clip(ws_x, cy_p, ws_w, ch_p)
            if self.bottom_tab == BOT_PROBLEMS:
                self._draw_problems_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_DEBUG:
                self._draw_debug_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_RUN:
                self._draw_output_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_TERMINAL:
                self._draw_terminal_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_SEARCH:
                self._draw_search_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_GIT:
                self._draw_git_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_EMIT:
                self._draw_emit_panel(c, ws_x, cy_p, ws_w, ch_p)
            else:
                self._draw_todo_panel(c, ws_x, cy_p, ws_w, ch_p)
            c.unclip()

            # Generous invisible splitter hit zone on top divider (exposed below Scintilla)
            self.hits.append(Hit(ws_x, panel_y - 1, ws_w, 6, A_DRAG_PANEL, 0))

        # --- 8) PyCharm 2025.2.4 Status Bar (28px, 1px top hairline)
        var sy = self.h - SB_H
        c.rect(0, sy, self.w, SB_H, th.bg)
        c.line(0, sy, self.w, sy, th.border)
        var sb_cy = sy + SB_H // 2
        var sb_rx = self.w - 10

        # Far-right Problems '!' circle icon (exact match to PyCharm status bar!)
        sb_rx -= 22
        if self._cur_hov(sb_rx, sy + 3, 22, SB_H - 6):
            c.rect(sb_rx, sy + 3, 22, SB_H - 6, th.hover, 5)
        var sb_pcol = th.error if err_cnt > 0 else (th.warning if warn_cnt > 0 else th.text_soft)
        icons.draw_icon(c, icons.ICON_PROBLEMS, sb_rx + 11, sb_cy, 15, sb_pcol)
        self.hits.append(Hit(sb_rx, sy, 22, SB_H, A_STATUS_PROBLEMS, 0))
        sb_rx -= 10

        # SDK pill ("Mojo 1.4" / "Mojo SDK")
        var sdk_txt = ("Mojo 1.4" if self.sdk.runtime_found else "Mojo SDK") if self.sdk.found else self._tr("No SDK")
        var sdk_col = (th.text_soft if self.sdk.runtime_found else th.warning) if self.sdk.found else th.error
        var sdk_w = c.text_w(sdk_txt, 11.5, 400)
        sb_rx -= sdk_w
        if self._cur_hov(sb_rx - 6, sy + 3, sdk_w + 12, SB_H - 6):
            c.rect(sb_rx - 6, sy + 3, sdk_w + 12, SB_H - 6, th.hover, 5)
        c.text(sdk_txt, sb_rx, sy, sdk_w + 2, SB_H, 11.5, 400, sdk_col, LEFT | VCENTER)
        self.hits.append(Hit(sb_rx - 6, sy, sdk_w + 12, SB_H, A_EXT_LIBS, 0))
        sb_rx -= 18

        if self.has_tab() and self.w >= 900:
            var syntax = self._tr(language_name(self.tabs[self.active].path))
            var syntax_w = c.text_w(syntax, 11.5, 400)
            sb_rx -= syntax_w
            c.text(syntax, sb_rx, sy, syntax_w + 2, SB_H, 11.5, 500, th.text_soft, LEFT | VCENTER)
            sb_rx -= 16

        var ind_txt = String(self.settings.tab_width) + self._tr(" spaces")
        var ind_w = c.text_w(ind_txt, 11.5, 400)
        sb_rx -= ind_w
        if self._cur_hov(sb_rx - 5, sy + 3, ind_w + 10, SB_H - 6):
            c.rect(sb_rx - 5, sy + 3, ind_w + 10, SB_H - 6, th.hover, 5)
        c.text(ind_txt, sb_rx, sy, ind_w + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
        self.hits.append(Hit(sb_rx - 5, sy, ind_w + 10, SB_H, A_TAB_WIDTH_TOGGLE, 0))
        sb_rx -= 18

        # Quick Theme Chooser widget (accent dot + theme name — exact PyCharm Material bar match!)
        var t_txt = th.name
        var t_w = c.text_w(t_txt, 11.5, 400)
        sb_rx -= (t_w + 22)
        if self._cur_hov(sb_rx - 4, sy + 3, t_w + 26, SB_H - 6) or self.popup_kind == POPUP_THEME:
            c.rect(sb_rx - 4, sy + 3, t_w + 26, SB_H - 6, th.hover, 5)
        c.text(t_txt, sb_rx, sy, t_w + 2, SB_H, 11.5, 400, th.text, LEFT | VCENTER)
        c.circle(sb_rx + t_w + 12, sb_cy, 5, th.accent)
        self.hits.append(Hit(sb_rx - 4, sy, t_w + 26, SB_H, A_THEME_POPUP, sb_rx + t_w // 2))
        sb_rx -= 16

        if self.project.root.byte_length() > 0:
            var bpname = self.project.name()
            var bpw = min(96, c.text_w(bpname, 11.5, 400))
            sb_rx -= (bpw + 22)
            var bcols_sb = project_badge_colors(bpname)
            icons.project_badge(c, sb_rx, sy + 6, 16, project_initials(bpname), bcols_sb[0], bcols_sb[1])
            c.text(bpname, sb_rx + 21, sy, bpw + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            sb_rx -= 16

        var enc_w = c.text_w("UTF-8", 11.5, 400)
        sb_rx -= enc_w
        c.text("UTF-8", sb_rx, sy, enc_w + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
        sb_rx -= 16

        if self.updater.state == UPD_DOWNLOADING or self.updater.state == UPD_DOWNLOADING_SUMS:
            var pct = self.updater.progress_percent()
            var upd_sb = self._tr("Updating ") + self.updater.release.version + ": " + String(pct) + "%"
            var upd_w = c.text_w(upd_sb, 11.5, 500) + 14
            sb_rx -= upd_w
            if self._cur_hov(sb_rx - 4, sy + 3, upd_w + 8, SB_H - 6):
                c.rect(sb_rx - 4, sy + 3, upd_w + 8, SB_H - 6, th.hover, 5)
            c.text(upd_sb, sb_rx, sy, upd_w, SB_H, 11.5, 500, th.accent, LEFT | VCENTER)
            self.hits.append(Hit(sb_rx - 4, sy, upd_w + 8, SB_H, A_UPDATE_OPEN, 0))
            sb_rx -= 14

        if self.has_tab():
            var eol_txt = eol_label(self.tabs[self.active].eol)
            var eol_w = c.text_w(eol_txt, 11.5, 400)
            sb_rx -= eol_w
            if self._cur_hov(sb_rx - 5, sy + 3, eol_w + 10, SB_H - 6):
                c.rect(sb_rx - 5, sy + 3, eol_w + 10, SB_H - 6, th.hover, 5)
            c.text(eol_txt, sb_rx, sy, eol_w + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
            self.hits.append(Hit(sb_rx - 5, sy, eol_w + 10, SB_H, A_EOL_TOGGLE, 0))
            sb_rx -= 16

            if column_mode():
                var column_label = self._tr("Column")
                var label_w = c.text_w(column_label, 11.5, 500) + 12
                sb_rx -= label_w
                c.text(column_label, sb_rx, sy, label_w, SB_H, 11.5, 500, th.accent, LEFT | VCENTER)
                self.hits.append(Hit(sb_rx - 4, sy, label_w, SB_H, A_COLUMN_MODE, 0))
                sb_rx -= 8
            var sel_info = selection_status_text(self._tr(" carets"), self._tr(" chars"))
            var pos_txt = String(self.tabs[self.active].line) + ":" + String(self.tabs[self.active].col)
            if sel_info.byte_length() > 0:
                pos_txt += " (" + sel_info + ")"
            var pos_w = c.text_w(pos_txt, 11.5, 400)
            sb_rx -= pos_w
            if self._cur_hov(sb_rx - 5, sy + 3, pos_w + 10, SB_H - 6):
                c.rect(sb_rx - 5, sy + 3, pos_w + 10, SB_H - 6, th.hover, 5)
            c.text(pos_txt, sb_rx, sy, pos_w + 2, SB_H, 11.5, 400, th.text, LEFT | VCENTER)
            self.hits.append(Hit(sb_rx - 5, sy, pos_w + 10, SB_H, A_GOTO_OPEN, 0))
            sb_rx -= 18

        # Left status bar: exact PyCharm 2025 breadcrumbs (project › file › struct › fn)
        var lx = 12
        var max_lx = sb_rx - 8
        if self.has_tab() and self.settings.breadcrumbs:
            var pname_bc = self.project.name() if self.project.root.byte_length() > 0 else self._tr("Files")
            var bc0_x = lx
            icons.draw_icon(c, icons.ICON_FOLDER, lx + 6, sb_cy, 14, th.text_soft)
            lx += 17
            var btw1 = c.text_w(pname_bc, 11.5, 400)
            if lx + btw1 < max_lx:
                c.text(pname_bc, lx, sy, btw1 + 4, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
                self.hits.append(Hit(bc0_x, sy, lx + btw1 - bc0_x + 4, SB_H, A_BREADCRUMB_CLICK, 0))
                lx += btw1 + 6
            var fname = self.tabs[self.active].name
            var btw2 = c.text_w(fname, 11.5, 400)
            if lx + btw2 + 28 < max_lx:
                icons.draw_icon(c, icons.ICON_CHEV_RIGHT, lx + 2, sb_cy, 8, th.text_dim)
                lx += 11
                var bc1_x = lx
                icons.draw_icon(c, _file_icon(fname), lx + 6, sb_cy, 14, th.text_soft)
                lx += 17
                c.text(fname, lx, sy, btw2 + 4, SB_H, 11.5, 400, th.text, LEFT | VCENTER)
                self.hits.append(Hit(bc1_x, sy, lx + btw2 - bc1_x + 4, SB_H, A_BREADCRUMB_CLICK, 1))
                lx += btw2 + 6
            var enc = enclosing_symbol(self.outline, self.tabs[self.active].line)
            if enc[0].byte_length() > 0:
                var sw_b = c.text_w(enc[0], 11.5, 400)
                if lx + sw_b + 14 < max_lx:
                    icons.draw_icon(c, icons.ICON_CHEV_RIGHT, lx + 2, sb_cy, 8, th.text_dim)
                    lx += 10
                    c.text(enc[0], lx, sy, sw_b + 4, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
                    self.hits.append(Hit(lx, sy, sw_b + 4, SB_H, A_BREADCRUMB_CLICK, 2))
                    lx += sw_b + 6
            if enc[1].byte_length() > 0:
                var fw_b = c.text_w(enc[1] + "()", 11.5, 400)
                if lx + fw_b + 14 < max_lx:
                    icons.draw_icon(c, icons.ICON_CHEV_RIGHT, lx + 2, sb_cy, 8, th.text_dim)
                    lx += 10
                    c.text(enc[1] + "()", lx, sy, fw_b + 4, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
                    self.hits.append(Hit(lx, sy, fw_b + 4, SB_H, A_BREADCRUMB_CLICK, 2))
                    lx += fw_b + 10
        if self.status_msg.byte_length() > 0 and lx + 60 < max_lx:
            c.text(self.status_msg, lx + 12, sy, max_lx - lx - 12, SB_H, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

        # PyCharm-style Toast notification balloon in bottom-right corner (with optional inline action buttons)
        if self.toast_until_ms > 0 and host.time_ms() < self.toast_until_ms and self.w >= 460:
            var has_tact = self.toast_action != 0 and self.toast_action_label.byte_length() > 0
            var tw_t = min(360 if has_tact else 330, self.w - RIGHT_STRIPE_W - 24)
            var th_t = 86 if has_tact else 56
            var tx_t = self.w - RIGHT_STRIPE_W - tw_t - 12
            var ty_t = self.h - SB_H - th_t - 12
            var tcol = th.accent
            var tico = icons.ICON_BELL
            if self.toast_kind == 1:
                tcol = th.success
                tico = icons.ICON_CHECK
            elif self.toast_kind == 2:
                tcol = th.warning
                tico = icons.ICON_WARNING
            elif self.toast_kind == 3:
                tcol = th.error
                tico = icons.ICON_ERROR
            elif has_tact and self.toast_action == A_UPDATE_OPEN:
                tico = icons.ICON_UPDATE
            c.rect(tx_t, ty_t, tw_t, th_t, th.panel_alt, 8)
            c.outline(tx_t, ty_t, tw_t, th_t, th.border, 8)
            c.rect(tx_t + 1, ty_t + 8, 3, th_t - 16, tcol, 2)
            icons.draw_icon(c, tico, tx_t + 20, ty_t + 20, 14, tcol)
            c.text(self.toast_title, tx_t + 34, ty_t + 8, tw_t - 62, 18, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(self.toast_detail, tx_t + 34, ty_t + 28, tw_t - 48, 18, 11.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            icons.draw_icon(c, icons.ICON_CLOSE, tx_t + tw_t - 16, ty_t + 16, 10, th.text_dim)
            if has_tact:
                self.hits.append(Hit(tx_t, ty_t, tw_t - 28, 48, self.toast_action, 0))
                self.hits.append(Hit(tx_t + tw_t - 28, ty_t, 28, 28, A_TOAST_DISMISS, 0))
                var btn_y = ty_t + 52
                var t_lbl1 = self.toast_action_label.copy()
                var p_w = max(84, c.text_w(t_lbl1, 11.5, 600) + 20)
                self._btn(c, tx_t + 34, btn_y, p_w, 24, self.toast_action, 0, t_lbl1, 0, 1, True)
                if self.toast_sec_action != 0 and self.toast_sec_label.byte_length() > 0:
                    var t_lbl2 = self.toast_sec_label.copy()
                    var s_w = max(72, c.text_w(t_lbl2, 11.5, 500) + 20)
                    self._btn(c, tx_t + 34 + p_w + 8, btn_y, s_w, 24, self.toast_sec_action, 0, t_lbl2, 0, 0, True)
            else:
                self.hits.append(Hit(tx_t, ty_t, tw_t, th_t, A_TOAST_DISMISS, 0))

        host.frame_end(0)
        self.frame_no += 1
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    def _hdr_tab_icon(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, icon: Int, color: UInt32, action: Int, arg: Int, active: Bool
    ) -> None:
        if active:
            c.rect(x, y, w, h, self.theme.accent_tint, 5)
        elif self._cur_hov(x, y, w, h):
            c.rect(x, y, w, h, self.theme.hover, 5)
        icons.draw_icon(c, icon, x + w // 2, y + h // 2, 15, color)
        self.hits.append(Hit(x, y, w, h, action, arg))

    # ------------------------------------------------------- bottom panels

    def _draw_problems_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var all_p = self._all_diags()
        var cur_path = self.tabs[self.active].path if self.has_tab() else ""
        # PyCharm Problems top toolbar: subtle ExpUI scope tabs + error/warning icon filter chips
        var tb_h = 30
        var c_lbl = self._tr("Current File")
        var a_lbl = self._tr("All Files")
        var e_lbl = self._tr("Errors")
        var w_lbl = self._tr("Warnings")
        var cw = max(84, c.text_w(c_lbl, 11.5, 600) + 18)
        var aw = max(76, c.text_w(a_lbl, 11.5, 600) + 18)
        var ew = max(72, c.text_w(e_lbl, 11.5, 500) + 32)
        var ww = max(86, c.text_w(w_lbl, 11.5, 500) + 32)
        var bx = x + 12
        var chov = self._cur_hov(bx, y + 3, cw, 23)
        if self.prob_scope == 0:
            c.rect(bx, y + 3, cw, 23, th.accent_tint, 5)
            c.outline(bx, y + 3, cw, 23, with_alpha(th.accent, 110), 5)
        elif chov:
            c.rect(bx, y + 3, cw, 23, th.hover, 5)
        c.text(c_lbl, bx, y + 3, cw, 23, 11.5, 600 if self.prob_scope == 0 else 400, th.accent if self.prob_scope == 0 else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(bx, y + 3, cw, 23, A_PROB_SCOPE, 0))
        bx += cw + 6
        var ahov = self._cur_hov(bx, y + 3, aw, 23)
        if self.prob_scope == 1:
            c.rect(bx, y + 3, aw, 23, th.accent_tint, 5)
            c.outline(bx, y + 3, aw, 23, with_alpha(th.accent, 110), 5)
        elif ahov:
            c.rect(bx, y + 3, aw, 23, th.hover, 5)
        c.text(a_lbl, bx, y + 3, aw, 23, 11.5, 600 if self.prob_scope == 1 else 400, th.accent if self.prob_scope == 1 else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(bx, y + 3, aw, 23, A_PROB_SCOPE, 1))
        bx += aw + 10
        c.line(bx, y + 7, bx, y + 22, th.border_soft)
        bx += 10
        var ehov = self._cur_hov(bx, y + 3, ew, 23)
        if self.prob_show_err:
            c.rect(bx, y + 3, ew, 23, with_alpha(th.error, 26), 5)
            c.outline(bx, y + 3, ew, 23, with_alpha(th.error, 95), 5)
        elif ehov:
            c.rect(bx, y + 3, ew, 23, th.hover, 5)
        icons.draw_icon(c, icons.ICON_ERROR, bx + 12, y + 14, 12, th.error if self.prob_show_err else th.text_dim)
        c.text(e_lbl, bx + 22, y + 3, ew - 26, 23, 11.5, 500 if self.prob_show_err else 400, th.text if self.prob_show_err else th.text_dim, LEFT | VCENTER)
        self.hits.append(Hit(bx, y + 3, ew, 23, A_PROB_FILTER, 0))
        bx += ew + 6
        var whov = self._cur_hov(bx, y + 3, ww, 23)
        if self.prob_show_warn:
            c.rect(bx, y + 3, ww, 23, with_alpha(th.warning, 26), 5)
            c.outline(bx, y + 3, ww, 23, with_alpha(th.warning, 95), 5)
        elif whov:
            c.rect(bx, y + 3, ww, 23, th.hover, 5)
        icons.draw_icon(c, icons.ICON_WARNING, bx + 12, y + 14, 12, th.warning if self.prob_show_warn else th.text_dim)
        c.text(w_lbl, bx + 22, y + 3, ww - 26, 23, 11.5, 500 if self.prob_show_warn else 400, th.text if self.prob_show_warn else th.text_dim, LEFT | VCENTER)
        self.hits.append(Hit(bx, y + 3, ww, 23, A_PROB_FILTER, 1))
        c.line(x + 8, y + tb_h, x + w - 8, y + tb_h, th.border_soft)

        var idxs = List[Int]()
        for i in range(len(all_p)):
            var d = all_p[i].copy()
            if self.prob_scope == 0 and cur_path.byte_length() > 0 and not path_eq(d.path, cur_path):
                continue
            if d.severity == 0 and not self.prob_show_err:
                continue
            if d.severity != 0 and not self.prob_show_warn:
                continue
            idxs.append(i)

        var ly0 = y + tb_h + 2
        var lh = max(10, h - tb_h - 4)
        if len(idxs) == 0:
            c.text(self._tr("No problems detected in open files."), x + 16, ly0 + 10, w - 32, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            return
        var vis = max(1, lh // DIAG_ROW_H)
        self.diag_scroll = clamp_int(self.diag_scroll, 0, max(0, len(idxs) - vis))
        for ri in range(self.diag_scroll, min(len(idxs), self.diag_scroll + vis + 1)):
            var ry = ly0 + (ri - self.diag_scroll) * DIAG_ROW_H
            if ry + DIAG_ROW_H > y + h:
                break
            var i = idxs[ri]
            var d = all_p[i].copy()
            if self._cur_hov(x, ry, w, DIAG_ROW_H):
                c.rect(x + 6, ry + 1, w - 12, DIAG_ROW_H - 2, th.hover, 5)
            var ic_col = th.error if d.severity == 0 else th.warning
            icons.draw_icon(c, icons.ICON_ERROR if d.severity == 0 else icons.ICON_WARNING, x + 18, ry + DIAG_ROW_H // 2, 14, ic_col)
            var meta = file_name(d.path) + ":" + String(d.line) + ":" + String(d.col)
            var mw = min(c.text_w(meta, 11.5, 500) + 16, max(80, w // 3))
            c.text(meta, x + 34, ry, mw, DIAG_ROW_H, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            var fix_tag = self._tr(" [Quick Fix]") if d.fix_text.byte_length() > 0 else ""
            c.text(diagnostic_label(d.message, self.settings.russian) + fix_tag, x + 34 + mw, ry, max(20, w - 46 - mw), DIAG_ROW_H, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(x + 6, ry, w - 12, DIAG_ROW_H, A_DIAG, i))

    def _test_counts(self) -> String:
        var passed = String(self.tests.summary.passed)
        var failed = String(self.tests.summary.failed)
        var skipped = self.tests.summary.skipped()
        if self.settings.russian:
            var result = "Пройдено " + passed + "   Ошибок " + failed
            if skipped > 0:
                result += "   Пропущено " + String(skipped)
            return result
        var result = passed + " passed   " + failed + " failed"
        if skipped > 0:
            result += "   " + String(skipped) + " skipped"
        return result

    def _test_tree_width(self, w: Int) -> Int:
        return min(max(150, w // 3), min(360, w // 2))

    def _draw_test_results(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int):
        var th = self.theme.copy()
        var passed = self.tests.summary.passed
        var failed = self.tests.summary.failed
        var bar = th.error if failed > 0 or self.job.exit_code != 0 else (th.success if passed > 0 else th.text_soft)
        if self.job_active():
            bar = th.accent
        elif self.tests.stopped or self.tests.unreadable > 0:
            bar = th.warning
        var label = self._test_counts()
        if self.tests.archived:
            var date = self._tr("Saved results") + "   " + self.tests.stamp + "     "
            label = date + label.copy()
            if self.tests.unreadable > 0:
                label += "   " + self._tr("Not scanned") + " " + String(self.tests.unreadable)
        c.rect(x, y, w, 36, th.panel_alt)
        var progress = w
        if self.job_active() and len(self.tests.plan) > 0:
            progress = (w * len(self.tests.groups)) // len(self.tests.plan)
        c.rect(x, y + 34, progress, 2, bar)
        var edge = x + w - 8
        if self.tests.archived:
            var back = self._tr("Back to current results")
            var back_w = min(w // 3, c.text_w(back, 12.5, 500) + 22)
            edge -= back_w
            self._btn(c, edge, y + 4, back_w, 25, A_TEST_LIVE, 0, back, 0, 0, True)
            var compare = self._tr("Compare with...")
            var compare_w = c.text_w(compare, 12.5, 500) + 22
            if edge - x > compare_w + 100:
                edge -= compare_w + 6
                self._btn(c, edge, y + 4, compare_w, 25, A_TEST_COMPARE, 0, compare, 0, 1, len(self.test_history) > 1)
        elif failed > 0:
            var rerun = self._tr("Rerun Failed")
            var rw = c.text_w(rerun, 12.5, 600) + 38
            edge -= rw
            self._btn(c, edge, y + 4, rw, 25, A_TEST_FAILED, 0, rerun, icons.ICON_RERUN, 1, self.tests.can_retry and not self.job_active())
        if failed > 0:
            var toggle = self._tr("All Tests") if self.tests.failures_only else self._tr("Failed Only")
            var tw = c.text_w(toggle, 12.5, 500) + 22
            if edge - x > tw + 100:
                edge -= tw + 6
                self._btn(c, edge, y + 4, tw, 25, A_TEST_FILTER, 0, toggle, 0, 0, True)
        if self.tests.archived and self.tests.fixes + self.tests.regressions > 0:
            var changes = self._tr("All Tests") if self.tests.changes_only else self._tr("Changes Only")
            var sw = c.text_w(changes, 12.5, 500) + 22
            if edge - x > sw + 180:
                edge -= sw + 6
                self._btn(c, edge, y + 4, sw, 25, A_TEST_CHANGES, 0, changes, 0, 0, True)
        var console = self._tr("Test output")
        var cw = c.text_w(console, 12.5, 500) + 20
        if not self.tests.archived and edge - x > cw + 110:
            edge -= cw + 6
            self._btn(c, edge, y + 4, cw, 25, A_TEST_CONSOLE, 0, console, 0, 0, True)
        c.text(label, x + 12, y, max(10, edge - x - 20), 33, 12.5, 600, bar, LEFT | VCENTER | ELLIPSIS)
        var width = self._test_tree_width(w)
        c.rect(x, y + 36, width, max(0, h - 36), th.panel)
        c.line(x + width - 1, y + 36, x + width - 1, y + h, th.border)
        icons.draw_icon(c, icons.ICON_TEST, x + 16, y + 50, 14, th.accent)
        var heading = file_name(self.tests.plan[0].path)
        if self.tests.grouped():
            heading = self._tr("Test files") + "   " + String(len(self.tests.groups)) + "/" + String(len(self.tests.plan))
        if self.tests.stopped:
            heading += "   " + self._tr("Stopped")
        c.text(heading, x + 30, y + 37, width - 36, 26, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        self.hits.append(Hit(x, y + 36, width, 27, A_TEST_CONSOLE, 0))
        var rows = max(1, (h - 63) // 24)
        var count = len(self.tests.rows)
        self.tests.scroll = min(self.tests.scroll, max(0, count - rows))
        for row in range(self.tests.scroll, min(count, self.tests.scroll + rows)):
            var ry = y + 63 + (row - self.tests.scroll) * 24
            if ry + 24 > y + h:
                break
            var i = self.tests.rows[row]
            if i < 0:
                var group = -i - 1
                var title = self.tests.groups[group].label.copy()
                var expanded = not self.tests.groups[group].collapsed
                var file_failed = self.tests.groups[group].failed > 0
                var file_col = th.error if file_failed else th.text
                if self._cur_hov(x, ry, width, 24):
                    c.rect(x + 5, ry, width - 11, 23, th.hover, 4)
                icons.draw_icon(c, icons.ICON_CHEV_DOWN if expanded else icons.ICON_CHEV_RIGHT, x + 15, ry + 12, 11, th.text_dim)
                c.text(title, x + 27, ry, width - 62, 24, 12.0, 600, file_col, LEFT | VCENTER | ELLIPSIS)
                self.hits.append(Hit(x + 4, ry, width - 36, 24, A_TEST_GROUP, group))
                if not self.tests.archived and not self.job_active():
                    self._hdr_tab_icon(c, x + width - 30, ry + 1, 22, 22, icons.ICON_RERUN, th.run_green, A_TEST_FILE, group, False)
                continue
            var result = self.tests.summary.cases[i].copy()
            if self.tests.selected == i or self._cur_hov(x, ry, width, 24):
                c.rect(x + 5, ry, width - 11, 23, th.accent_tint if self.tests.selected == i else th.hover, 4)
            var col = th.success if result.passed else (th.text_dim if result.skipped else th.error)
            var icon = icons.ICON_CHECK if result.passed else (icons.ICON_MIN if result.skipped else icons.ICON_ERROR)
            icons.draw_icon(c, icon, x + 27, ry + 12, 13, col)
            var ms = result.duration + self._tr(" ms") if result.duration.byte_length() > 0 and not result.skipped else ""
            var dw = 70 if width >= 235 else 0
            var note_color = th.text_dim
            if i < len(self.tests.changes) and self.tests.changes[i] != 0:
                ms = self._tr("Now passing") if self.tests.changes[i] > 0 else self._tr("Now failing")
                note_color = col
                dw = 92 if width >= 235 else 0
            c.text(result.name, x + 40, ry, max(10, width - 75 - dw), 24, 12.0, 500, th.text_soft if result.skipped else th.text, LEFT | VCENTER | ELLIPSIS)
            if dw > 0:
                c.text(ms, x + width - 33 - dw, ry, dw, 24, 11.0, 500, note_color, RIGHT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(x + 4, ry, width - 36, 24, A_TEST_RESULT, i))
            if not self.job_active() and self.tests.refs[i].args.byte_length() > 0:
                self._hdr_tab_icon(c, x + width - 30, ry + 1, 22, 22, icons.ICON_RUN, th.run_green, A_TEST_SINGLE, i, False)

    def _bp_check(mut self, c: Canvas, x: Int, y: Int, w: Int, action: Int, arg: Int, label: String, checked: Bool):
        var th = self.theme.copy()
        if self.popup_hot == len(self.popup_hits):
            c.rect(x - 4, y, w, 26, th.hover, 4)
        c.rect(x, y + 6, 14, 14, th.accent if checked else th.editor_bg, 3)
        if checked:
            icons.draw_icon(c, icons.ICON_CHECK, x + 7, y + 13, 12, th.accent_fg)
        else:
            c.outline(x, y + 6, 14, 14, th.text_dim, 3)
        if label.byte_length() > 0:
            c.text(label, x + 22, y, w - 26, 26, 12.0, 500, th.text, LEFT | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(x - 4, y, w, 26, action, arg))

    def _draw_breakpoints(mut self, c: Canvas, pw: Int, ph: Int):
        var th = self.theme.copy()
        var divider = pw * 38 // 100
        var left = divider + 20
        var width = pw - left - 20
        var count = len(self.bp_draft)
        var footer = ph - 54
        c.rect(0, 0, pw, ph, th.panel, 9)
        c.rect(1, 42, divider - 1, footer - 42, th.bg)
        c.outline(0, 0, pw, ph, th.border, 9)
        c.line(0, 41, pw, 41, th.border)
        c.line(divider, 42, divider, footer, th.border)
        c.line(0, footer, pw, footer, th.border)
        c.circle(21, 21, 6, th.stop_red)
        c.text(self._tr("Breakpoints"), 36, 0, pw - 210, 42, 14.0, 600, th.text, LEFT | VCENTER)
        c.text("Ctrl+Shift+F8", pw - 142, 0, 100, 42, 12.0, 400, th.text_dim, LEFT | VCENTER)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 20, 20, 12, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 5, 32, 32, A_DLG_CANCEL, 0))
        self._pbtn(c, 10, 50, divider - 20, 26, A_BP_ADD, 0, "+   " + self._tr("Add at caret") + "   Alt+Insert", 0, False)
        var visible = max(1, (ph - 138) // 32)
        self.bp_scroll = clamp_int(self.bp_scroll, 0, max(0, count - visible))
        for i in range(self.bp_scroll, min(count, self.bp_scroll + visible)):
            var y = 82 + (i - self.bp_scroll) * 32
            var item = self.bp_draft[i]
            if i == self.bp_index or self.popup_hot == len(self.popup_hits) + 1:
                c.rect(6, y, divider - 12, 30, th.accent_tint if i == self.bp_index else th.hover, 5)
            self._bp_check(c, 16, y + 2, 22, A_BP_ENABLED, i, "", item.enabled)
            var color = th.stop_red if item.suspend else th.accent
            c.circle(46, y + 15, 5, color if item.enabled else th.text_dim)
            var name = file_name(item.path) + ":" + String(item.line)
            if item.rule.byte_length() > 0:
                name += "   " + item.rule
            c.text(name, 59, y, divider - 72, 30, 12.0, 500, th.text if item.enabled else th.text_dim, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(38, y, divider - 44, 30, A_BP_PICK, i))
        if count > visible:
            var track = visible * 32
            var size = max(18, track * visible // count)
            c.rect(divider - 5, 82 + (track - size) * self.bp_scroll // (count - visible), 3, size, th.text_dim, 2)
        var i = self.bp_index
        if i >= 0 and i < count:
            var item = self.bp_draft[i].copy()
            var title = self._tr("Breakpoint") if item.suspend else self._tr("Logpoint")
            c.text(title + "   " + file_name(item.path) + ":" + String(item.line), left, 50, width, 24, 13.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(dir_name(item.path), left, 75, width, 19, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
            self._bp_check(c, left, 100, 104, A_BP_ENABLED, i, self._tr("Enabled"), item.enabled)
            self._bp_check(c, left + 110, 100, width - 110, A_BP_SUSPEND, 0, self._tr("Suspend"), item.suspend)
            self._bp_check(c, left, 129, width, A_BP_TEMP, 0, self._tr("Remove once hit"), item.temporary)
            c.text(self._tr("Condition"), left, 160, width, 24, 12.0, 500, th.text, LEFT | VCENTER)
            self._field(c, left, 186, width, 30, A_BP_CONDITION, item.rule, 31, self._tr("Always"))
            c.text(self._tr("Log expression"), left, 224, width, 24, 12.0, 500, th.text, LEFT | VCENTER)
            self._field(c, left, 250, width, 30, A_BP_LOG, item.log, 32, self._tr("None") if item.suspend else self._tr("Log source location"))
            if self.bp_replace:
                c.rect(left + 5, 4 + (186 if self.field_focus == 31 else 250), width - 10, 22, UInt32(0x403577F0), 2)
            var err = self.bp_error.byte_length() > 0
            c.text(self.bp_error if err else self._tr("Local names, integers and comparisons"), left, 284, width, 24, 12.0, 400, th.error if err else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            c.text("i % 2 == 0 and total >= 10", left, 307, width, 23, 12.0, 400, th.text_dim, LEFT | VCENTER)
            self._pbtn(c, 12, footer + 12, 96, 30, A_BP_REMOVE, 0, self._tr("Remove"), 0, False)
            self._pbtn(c, 116, footer + 12, 142, 30, A_BP_JUMP, 0, self._tr("Go to Source"), 0, False)
        else:
            c.text(self._tr("No breakpoints"), left, ph // 2 - 34, width, 28, 14.0, 600, th.text, CENTER | VCENTER)
            c.text(self._tr("Set a line breakpoint with Ctrl+F8"), left, ph // 2, width, 28, 12.0, 400, th.text_soft, CENTER | VCENTER | ELLIPSIS)
        self._pbtn(c, pw - 204, footer + 12, 92, 30, A_DLG_CANCEL, 0, self._tr("Cancel"), 0, False)
        self._pbtn(c, pw - 104, footer + 12, 88, 30, A_BP_SAVE, 0, "OK", 1, False)

    def _draw_debug_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int):
        var th = self.theme.copy()
        var paused = self.debug.paused
        var busy = self.job_active() and (self.job.kind == JOB_DEBUG or self.job.kind == JOB_DEBUG_BUILD)
        var left = x + 7
        self._btn(c, left, y + 4, 90, 25, A_DEBUG_RESUME if busy else A_DEBUG_START, 0, "F9" if busy else "Shift+F9", icons.ICON_RUN_HOLLOW if busy else icons.ICON_DEBUG, 1, paused or not self.job_active())
        left += 96
        self._btn(c, left, y + 4, 30, 25, A_STOP, 0, "", icons.ICON_STOP, 0, busy)
        left += 36
        for i in range(3):
            var label = self._tr("Step Over") + "  F8" if i == 0 else (self._tr("Step Into") + "  F7" if i == 1 else self._tr("Step Out") + "  Shift+F8")
            if w < 820:
                label = "F8" if i == 0 else ("F7" if i == 1 else "Shift+F8")
            var width = c.text_w(label, 12.0, 500) + 24
            self._btn(c, left, y + 4, width, 25, A_STEP_OVER + i, 0, label, 0, 0, paused)
            left += width + 6
        self._btn(c, left, y + 4, 88, 25, A_DEBUG_WATCH, 0, "+  Alt+F8", 0, 0, self.has_tab())
        left += 94
        if w >= 640:
            self._btn(c, left, y + 4, 32, 25, A_VIEW_BREAKPOINTS, 0, "", icons.ICON_BREAKPOINTS, 0, True)
            self._btn(c, left + 38, y + 4, 32, 25, A_MUTE_BREAKPOINTS, 0, "", icons.ICON_MUTE_BP, 1 if self.debug.muted else 0, True)
            left += 80
        var message = self.debug.message.copy()
        if self.debug.muted:
            message = self._tr("Breakpoints muted") + "   " + self.debug.message
        if message.byte_length() == 0:
            message = self._tr("Set a line breakpoint with Ctrl+F8") if len(self.debug.points) == 0 else "Shift+F9"
        if w > 500:
            self._btn(c, x + w - 97, y + 4, 88, 25, A_PANEL_TAB, BOT_RUN, self._tr("Console"), 0, 0, self.job.kind == JOB_DEBUG or self.job.kind == JOB_DEBUG_BUILD)
        c.text(message, left, y, max(1, x + w - left - 104), 33, 12.0, 600, th.run_green if paused else th.text_soft, LEFT | VCENTER | ELLIPSIS)
        var width = w * 36 // 100
        var right = x + width + 1
        c.rect(x, y + 34, w, 1, th.border_soft, 0)
        c.rect(right - 1, y + 35, 1, max(1, h - 35), th.border_soft, 0)
        c.text(self._tr("Frames"), x + 12, y + 35, width - 16, 26, 12.0, 600, th.text, LEFT | VCENTER)
        c.text(self._tr("Variables") + "  /  " + self._tr("Watches"), right + 12, y + 35, w - width - 18, 26, 12.0, 600, th.text, LEFT | VCENTER)
        var rows = max(1, (h - 61) // 23)
        var frames = len(self.debug.frames) if paused else 0
        var watches = len(self.debug.watches)
        var count = watches + (len(self.debug.locals) if paused else 0)
        self.debug.frame_scroll = min(self.debug.frame_scroll, max(0, frames - rows))
        self.debug.var_scroll = min(self.debug.var_scroll, max(0, count - rows))
        if not paused:
            c.text(message, x + 12, y + 61, width - 20, 23, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        for i in range(self.debug.frame_scroll, min(frames, self.debug.frame_scroll + rows)):
            var ry = y + 61 + (i - self.debug.frame_scroll) * 23
            if i == self.debug.selected or self._cur_hov(x, ry, width, 23):
                c.rect(x + 4, ry, width - 8, 23, th.accent_tint if i == self.debug.selected else th.hover, 4)
            var f = self.debug.frames[i]
            var loc = file_name(f.path) + ":" + String(f.line) if f.line > 0 else ""
            var lw = min(width // 2, c.text_w(loc, 12.0, 400) + 8)
            c.text(f.name, x + 12, ry, width - lw - 24, 23, 12.0, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(loc, right - lw - 6, ry, lw, 23, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(x, ry, width, 23, A_DEBUG_FRAME, i))
        for i in range(self.debug.var_scroll, min(count, self.debug.var_scroll + rows)):
            var ry = y + 61 + (i - self.debug.var_scroll) * 23
            var pin = i < watches
            var index = i if pin else i - watches
            var name = self.debug.watches[i] if pin else self.debug.locals[index].name
            var value = ""
            if pin:
                value = debugger.evaluate(self.debug.locals, name) if paused else "…"
                name = "★  " + self.debug.watches[i]
            else:
                value = self.debug.locals[index].value
                name += "   " + self.debug.locals[index].kind
            var nw = min((w - width) // 2, c.text_w(name, 12.0, 500) + 12)
            if self._cur_hov(right, ry, w - width, 23):
                c.rect(right + 4, ry, w - width - 8, 23, th.hover, 4)
            c.text(name, right + 12, ry, nw, 23, 12.0, 500, th.accent if pin else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            c.text("=  " + value, right + 12 + nw, ry, w - width - nw - 18, 23, 12.0, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(right, ry, w - width, 23, A_DEBUG_UNWATCH if pin else A_DEBUG_LOCAL, index))

    def _draw_output_panel(mut self, c: Canvas, x: Int, var y: Int, w: Int, var h: Int) -> None:
        var th = self.theme.copy()
        # PyCharm Run/Test Tool Window Left Vertical Action Strip (32px wide)
        var strip_w = 34
        c.rect(x, y, strip_w, h, th.panel)
        c.line(x + strip_w - 1, y, x + strip_w - 1, y + h, th.border_soft)
        var running = self.job_active()
        var archive = self.job.kind == JOB_TEST and self.tests.archived
        if not archive:
            self._hdr_tab_icon(c, x + 5, y + 6, 24, 24, icons.ICON_RERUN, th.run_green if not running else th.text_dim, A_TEST_REPEAT if self.job.kind == JOB_TEST else A_RUN, 0, False)
        if h >= 142 or archive:
            self._hdr_tab_icon(c, x + 5, y + (6 if archive else 118), 24, 24, icons.ICON_HISTORY, th.accent if archive else th.text_soft, A_TEST_HISTORY, 0, archive)
        self._hdr_tab_icon(c, x + 5, y + 34, 24, 24, icons.ICON_STOP, th.stop_red if running else th.text_dim, A_STOP, 0, False)
        self._hdr_tab_icon(c, x + 5, y + 62, 24, 24, icons.ICON_TEST, th.accent if not running else th.text_dim, A_RUN_TESTS, 0, False)
        self._hdr_tab_icon(c, x + 5, y + 90, 24, 24, icons.ICON_TRASH, th.text_soft, A_OUTPUT_CLEAR, 0, False)
        var ox = x + strip_w
        var ow = max(60, w - strip_w)

        var selected_test = -1
        if self.job.kind == JOB_TEST and len(self.tests.summary.cases) > 0:
            self._draw_test_results(c, ox, y, ow, h)
            var tree_w = self._test_tree_width(ow)
            ox += tree_w
            ow -= tree_w
            y += 36
            h = max(10, h - 36)
            selected_test = self.tests.selected
            if archive and self.tests.baseline.byte_length() > 0:
                var change = self._tr("Compared") + " " + String(self.tests.compared) + "   ·   " + self.tests.baseline
                change += "      " + self._tr("Fixed tests") + " " + String(self.tests.fixes)
                change += "      " + self._tr("New failures") + " " + String(self.tests.regressions)
                c.rect(ox, y, ow, 26, th.panel_alt)
                c.text(change, ox + 12, y, ow - 24, 26, 12.0, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                y += 26
                h = max(1, h - 26)
        var disp = String()
        var compiler = self.job.kind == JOB_RUN_FILE or self.job.kind == JOB_BUILD or self.job.kind == JOB_DEBUG_BUILD or self.job.kind == JOB_TEST
        self.output_links = List[Diag]()
        var link_rows = List[Int]()
        if self.job.kind != JOB_NONE:
            if not compiler or self.settings.raw_output:
                disp = "$ " + self.job.cmdline + "\n\n"
            if self.job_active() and (self.job.running or self.job.kind == JOB_TEST):
                var tenths = (host.time_ms() - self.job.started_ms) // 100
                var progress = self.job.label + "   " + String(tenths // 10) + "." + String(tenths % 10) + (" s   ·   Ctrl+F2 " if self.job.kind == JOB_DEBUG else " s   ·   F9 ") + self._tr("Stop")
                c.text(progress, ox + 12, y + 3, ow - 24, 20, 12.0, 500, th.accent, LEFT | VCENTER)
                y += 24
                h = max(10, h - 24)
            if self.job_active() and self.job.kind == JOB_TEST and selected_test < 0:
                disp += strip_ansi(self.tests.console)
            disp += strip_ansi(self.job.output)
        if selected_test >= 0:
            var result = self.tests.summary.cases[selected_test].copy()
            var state = self._tr("Test passed") if result.passed else (self._tr("Test skipped") if result.skipped else self._tr("Test failed"))
            disp = result.name + "   " + state
            if result.duration.byte_length() > 0 and not result.skipped:
                disp += "   " + result.duration + self._tr(" ms")
            disp += "\n"
            var detail = result.detail.copy()
            if result.line > 0:
                var suffix = ":" + String(result.line) + ":" + String(result.column)
                disp += self.tests.label(result.path) + suffix + "\n"
            disp += detail
        if disp.byte_length() == 0 and self.job_active():
            return
        if disp.byte_length() == 0:
            c.text(self._tr("No output yet. Press F5 to run or Ctrl+F9 to build."), ox + 14, y + 12, ow - 28, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            return
        var lines = List[String]()
        if compiler and not self.settings.raw_output and (str_find(disp, '{"diagnostic":') >= 0 or str_find(disp, '{"kind":"error","message":') >= 0):
            lines = format_output(disp, self.job.cwd, self.settings.russian, self.output_links, link_rows)
        if len(lines) == 0:
            lines = split_lines(disp)
        var nl = len(lines)
        while nl > 0 and lines[nl - 1].byte_length() == 0:
            nl -= 1
        var line_h = 17
        var rows = max(1, (h - 10) // line_h)
        var max_scroll = max(0, nl - rows)
        if self.output_stick:
            self.output_scroll = 0 if len(link_rows) > 0 else max_scroll
        else:
            self.output_scroll = clamp_int(self.output_scroll, 0, max_scroll)
        var ly = y + 6
        var link = 0
        for i in range(self.output_scroll, min(nl, self.output_scroll + rows + 1)):
            var line = trim_cr(lines[i])
            var col = th.text
            while link < len(link_rows) and link_rows[link] < i:
                link += 1
            if link < len(link_rows) and link_rows[link] == i:
                var sev = self.output_links[link].severity
                col = th.error if sev == 0 else (th.warning if sev == 1 else th.text_soft)
                if self._cur_hov(ox + 6, ly, ow - 12, line_h):
                    c.rect(ox + 6, ly, ow - 12, line_h, th.hover, 4)
                self.hits.append(Hit(ox + 6, ly, ow - 12, line_h, A_OUTPUT_LOCATION, link))
            elif selected_test >= 0 and i == 1 and self.tests.summary.cases[selected_test].line > 0:
                col = th.accent
                self.hits.append(Hit(ox + 6, ly, ow - 12, line_h, A_TEST_RESULT, selected_test))
            elif selected_test >= 0 and i == 0:
                var selected = self.tests.summary.cases[selected_test].copy()
                col = th.success if selected.passed else (th.text_dim if selected.skipped else th.error)
            elif starts_with(str_strip(line), "[PASS]") or starts_with(str_strip(line), "PASS"):
                col = th.success
            elif starts_with(str_strip(line), "[FAIL]") or starts_with(str_strip(line), "FAIL") or str_find(line, "error:") >= 0 or str_find(line, "error[") >= 0:
                col = th.error
            elif str_find(line, "warning:") >= 0:
                col = th.warning
            elif line.startswith("[moJoJo]"):
                col = th.accent
            elif line.startswith("$ "):
                col = th.text_dim
            c.text(line, ox + 12, ly, ow - 24, line_h, 12.0, 400, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += line_h
            if ly > y + h:
                break

    def _draw_terminal_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var bar_h = 32
        var tbx = x + 10
        # PyCharm Multi-Tab Terminal header (`Local`, `+` New, Shell, Clear, Restart)
        for ti in range(len(self.term_tabs)):
            var tl = self.term_tabs[ti]
            var tw = max(62, c.text_w(tl, 11.5, 600) + (26 if len(self.term_tabs) > 1 else 16))
            var is_t = ti == self.term_tab_idx
            c.rect(tbx, y + 4, tw, 24, th.active if is_t else th.surface, 5)
            c.text(tl, tbx + 8, y + 4, tw - (20 if len(self.term_tabs) > 1 else 12), 24, 11.5, 600 if is_t else 400, th.text if is_t else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(tbx, y + 4, tw - (18 if len(self.term_tabs) > 1 else 0), 24, A_TERM_PICK_TAB, ti))
            if len(self.term_tabs) > 1:
                icons.draw_icon(c, icons.ICON_CLOSE, tbx + tw - 10, y + 16, 9, th.text_dim)
                self.hits.append(Hit(tbx + tw - 18, y + 4, 18, 24, A_TERM_CLOSE_TAB, ti))
            tbx += tw + 4
        if self._cur_hov(tbx, y + 4, 24, 24):
            c.rect(tbx, y + 4, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_PLUS, tbx + 12, y + 16, 13, th.text_soft)
        self.hits.append(Hit(tbx, y + 4, 24, 24, A_TERM_NEW_TAB, 0))
        tbx += 32

        var sh_lbl = "PowerShell" if self.settings.shell == 1 else "cmd.exe"
        var sw_lbl = sh_lbl
        var cl_lbl = self._tr("Clear")
        var rs_lbl = self._tr("Restart")
        var sw_w = max(84, c.text_w(sw_lbl, 11.5, 500) + 22)
        var cl_w = max(72, c.text_w(cl_lbl, 11.5, 500) + 20)
        var rs_w = max(82, c.text_w(rs_lbl, 11.5, 500) + 20)
        var rbx = x + w - 12 - rs_w
        self._btn(c, rbx, y + 4, rs_w, 24, A_TERM_RESTART, 0, rs_lbl, 0, 0, True)
        rbx -= cl_w + 6
        self._btn(c, rbx, y + 4, cl_w, 24, A_TERM_CLEAR, 0, cl_lbl, 0, 0, True)
        rbx -= sw_w + 6
        self._btn(c, rbx, y + 4, sw_w, 24, A_TERM_SHELL, 0, sw_lbl, 0, 0, True)
        c.line(x + 8, y + bar_h, x + w - 8, y + bar_h, th.border_soft)

        var ty = y + bar_h + 2
        var th_h = max(24, h - bar_h - 4)
        if not self.term_on:
            c.text(self._tr("Click here to start ") + sh_lbl + self._tr(" in project folder."), x + 16, ty + 10, w - 32, 22, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self.hits.append(Hit(x, ty, w, th_h, A_TERM_START, 0))
            return
        var line_h = 17
        var input_h = 26
        var out_h = max(16, th_h - input_h - 4)
        var approx_cols = max(30, (w - 28) // 7)
        var approx_rows = max(6, out_h // line_h)
        if approx_cols != self.term_cols or approx_rows != self.term_rows:
            self.term_cols = approx_cols
            self.term_rows = approx_rows
            host.term_resize(approx_cols, approx_rows)
        var src_buf = self.term_sgr if self.term_sgr.byte_length() > 0 else self.term_out
        var lines = split_lines(src_buf)
        var nl = len(lines)
        while nl > 0 and lines[nl - 1].byte_length() == 0:
            nl -= 1
        var rows = max(1, (out_h - 4) // line_h)
        var max_scroll = max(0, nl - rows)
        if self.term_stick:
            self.term_scroll = max_scroll
        else:
            self.term_scroll = clamp_int(self.term_scroll, 0, max_scroll)
        var ly = ty + 2
        var lim_x = Float32(x + w - 16)
        for i in range(self.term_scroll, min(nl, self.term_scroll + rows)):
            var spans = parse_ansi_line(trim_cr(lines[i]))
            var xf = Float32(x + 12)
            for si in range(len(spans)):
                if xf >= lim_x:
                    break
                var sp = spans[si].copy()
                var sc_col = ansi_palette_color(sp.fg, th.is_dark, th.text)
                var wgt = 600 if sp.bold else 400
                var tw_s = c.text_w_f(sp.text, 12.0, wgt, FONT_MONO)
                c.text_f(sp.text, xf, Float32(ly), min(tw_s + Float32(2.0), lim_x - xf), Float32(line_h), 12.0, wgt, sc_col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                xf += tw_s
            ly += line_h
        if nl > rows:
            var track_h = max(20, out_h - 8)
            var thumb_h = max(20, track_h * rows // nl)
            var thumb_y = ty + 4 + (track_h - thumb_h) * self.term_scroll // max(1, nl - rows)
            c.rect(x + w - 7, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 140), 2)
        var iy = y + h - input_h - 2
        c.rect(x + 8, iy, w - 16, input_h, th.editor_bg, 6)
        c.outline(x + 8, iy, w - 16, input_h, th.accent if self.term_focus else th.border, 6)
        var prompt = "> " + self.term_input
        c.text(prompt, x + 14, iy, w - 28, input_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.term_focus and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 16, x + 14 + c.text_w(prompt, 12.0, 400, FONT_MONO) + 1)
            c.rect(cx, iy + 6, 2, input_h - 12, th.accent, 1)
        self.hits.append(Hit(x + 8, iy, w - 16, input_h, A_TERM_FIELD, 0))

    def _term_poll(mut self) -> None:
        if not self.term_on:
            return
        var buf = List[Byte](length=16384, fill=0)
        var got = 0
        while True:
            var n = host.term_read(buf)
            if n <= 0:
                break
            got += n
            self.term_raw += String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))
            if got > 200000:
                break
        if got > 0:
            self.term_out = strip_ansi(self.term_raw)
            self.term_sgr = clean_ansi_keep_sgr(self.term_raw)
            if self.term_out.byte_length() > 160000:
                self.term_out = substr(self.term_out, self.term_out.byte_length() - 100000, self.term_out.byte_length())
            if self.term_sgr.byte_length() > 180000:
                self.term_sgr = substr(self.term_sgr, self.term_sgr.byte_length() - 110000, self.term_sgr.byte_length())
            if self.term_raw.byte_length() > 260000:
                self.term_raw = substr(self.term_raw, self.term_raw.byte_length() - 140000, self.term_raw.byte_length())
            self.term_stick = True
            self.dirty = True
        if not host.term_running():
            self.term_on = False
            self.term_out = self.term_out + self._tr("\n[terminal exited]\n")
            self.term_sgr = self.term_sgr + self._tr("\n[terminal exited]\n")
            self.dirty = True

    def _term_start(mut self) -> None:
        if self.term_on:
            return
        var cwd = self.project.root if self.project.root.byte_length() > 0 else host.fs_config_dir()
        if host.term_start_ex(cwd, self.term_cols, self.term_rows, self.settings.shell):
            self.term_on = True
            self.term_focus = True
            self.term_out = ""
            self.term_sgr = ""
            self.term_raw = ""
            self.term_input = ""
            self.term_stick = True
            host.focus_main()
            self.dirty = True
        else:
            self.term_out = self._tr("[moJoJo] ConPTY unavailable.\n")
            self.dirty = True

    def _term_send(mut self) -> None:
        if not self.term_on:
            self._term_start()
            return
        if self.term_input.byte_length() > 0:
            self.term_history.append(self.term_input)
            if len(self.term_history) > 100:
                var keep = List[String]()
                for k in range(1, len(self.term_history)):
                    keep.append(self.term_history[k])
                self.term_history = keep^
        self.term_hist_idx = -1
        _ = host.term_write(self.term_input + "\r")
        self.term_input = ""
        self.term_stick = True
        self.dirty = True

    def _draw_search_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var fy = y + 6
        var fx = x + 12
        var row_h = 26
        var sr_lbl = self._tr("Search")
        var cl_lbl = self._tr("Clear")
        var sr_w = max(68, c.text_w(sr_lbl, 12.0, 600) + 22)
        var cl_w = max(72, c.text_w(cl_lbl, 12.0, 500) + 22)
        var fw = min(300, max(120, w - sr_w - cl_w - 130))
        self._find_field(c, fx, fy, fw, row_h, A_SEARCH_FIELD, self.search_text.copy(), self.search_focus, self._tr("Find in project..."))
        var bx = fx + fw + 6
        var case_hov = self._cur_hov(bx, fy, 30, row_h)
        c.rect(bx, fy, 30, row_h, th.accent_tint if self.search_case else (th.hover if case_hov else th.surface), 5)
        c.outline(bx, fy, 30, row_h, th.accent if self.search_case else th.border, 5)
        c.text("Aa", bx, fy, 30, row_h, 11.5, 600, th.accent if self.search_case else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(bx, fy, 30, row_h, A_SEARCH_CASE, 0))
        bx += 36
        self._btn(c, bx, fy, sr_w, row_h, A_SEARCH_RUN, 0, sr_lbl, 0, 1, True)
        bx += sr_w + 6
        self._btn(c, bx, fy, cl_w, row_h, A_SEARCH_CLEAR, 0, cl_lbl, 0, 0, True)
        bx += cl_w + 8
        if self.search_msg.byte_length() > 0:
            c.text(self.search_msg, bx, fy, max(40, x + w - 14 - bx), row_h, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        var list_y = fy + row_h + 6
        var list_h = y + h - list_y - 4
        if list_h <= 0:
            return
        var line_h = 20
        var rows = max(1, list_h // line_h)
        var total = len(self.search_matches)
        if total > 0:
            self.search_scroll = clamp_int(self.search_scroll, 0, max(0, total - rows))
            var ly = list_y
            for i in range(self.search_scroll, min(total, self.search_scroll + rows)):
                var m = self.search_matches[i].copy()
                if self._cur_hov(x + 6, ly, w - 16, line_h):
                    c.rect(x + 6, ly, w - 16, line_h, th.hover, 4)
                var meta = file_name(m.path) + ":" + String(m.line)
                var mw2 = min(c.text_w(meta, 11.5, 500) + 14, max(80, w // 3))
                c.text(meta, x + 14, ly, mw2, line_h, 11.5, 500, th.accent, LEFT | VCENTER | ELLIPSIS)
                c.text(str_strip(m.text), x + 14 + mw2, ly, max(20, w - 28 - mw2), line_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                self.hits.append(Hit(x + 6, ly, w - 16, line_h, A_SEARCH_HIT, i))
                ly += line_h
            if total > rows:
                var thumb_h = max(20, list_h * rows // total)
                var thumb_y = list_y + (list_h - thumb_h) * self.search_scroll // max(1, total - rows)
                c.rect(x + w - 7, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 140), 2)

    def _draw_checkbox(mut self, c: Canvas, x: Int, y: Int, checked: Bool, action: Int, arg: Int) -> None:
        var th = self.theme.copy()
        c.rect(x, y, 14, 14, th.accent if checked else th.editor_bg, 3)
        c.outline(x, y, 14, 14, th.accent if checked else th.border, 3)
        if checked:
            icons.draw_icon(c, icons.ICON_CHECK, x + 7, y + 7, 9, th.accent_fg)
        self.hits.append(Hit(x - 2, y - 2, 18, 18, action, arg))

    def _draw_commit_sidebar(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        """PyCharm-identical Commit Left Tool Window (toolbar, Changes tree, Amend, Commit & Push)."""
        var th = self.theme.copy()
        if not self.git.is_repo:
            c.text(self._tr("Not a Git repository"), x + 14, y + 14, w - 28, 22, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self._btn(c, x + 14, y + 42, min(140, w - 28), 26, A_GIT_REFRESH, 0, self._tr("Refresh"), icons.ICON_REFRESH, 0, True)
            return

        # Mini toolbar row (Refresh, Rollback, Diff, Pull ↙, Push ↗)
        var tb_h = 30
        var slot = 22 if w < 190 else 26
        var diff_lbl = self._tr("Diff")
        var diff_w = min(w - 4 * slot - 10, c.text_w(diff_lbl, 12.5, 500) + 18)
        var diff_x = x + 5 + 2 * slot
        self._hdr_tab_icon(c, x + 4, y + 4, slot, 22, icons.ICON_REFRESH, th.text_soft, A_GIT_REFRESH, 0, False)
        self._hdr_tab_icon(c, x + 4 + slot, y + 4, slot, 22, icons.ICON_TRASH, th.text_soft, A_GIT_ROLLBACK, 0, False)
        self._btn(c, diff_x, y + 4, diff_w, 22, A_GIT_SHOW_DIFF, self.git_sel, diff_lbl, 0, 0, len(self.git.files) > 0)
        self._hdr_tab_icon(c, diff_x + diff_w + 1, y + 4, slot, 22, icons.ICON_GIT_PULL, th.accent, A_GIT_PULL, 0, False)
        self._hdr_tab_icon(c, diff_x + diff_w + 1 + slot, y + 4, slot, 22, icons.ICON_GIT_PUSH, th.run_green, A_GIT_PUSH, 0, False)
        c.line(x, y + tb_h, x + w, y + tb_h, th.border_soft)

        # Changes group header with select-all checkbox
        var grp_y = y + tb_h + 4
        var all_chk = len(self.git.files) > 0
        for k in range(len(self.git.files)):
            if not self.git.files[k].checked:
                all_chk = False
                break
        c.rect(x, grp_y, w, 24, with_alpha(th.active, 65), 0)
        c.rect(x, grp_y, 3, 24, th.accent, 0)
        icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.git_changes_open else icons.ICON_CHEV_RIGHT, x + 13, grp_y + 12, 8, th.text_soft)
        self.hits.append(Hit(x, grp_y, 20, 24, A_GIT_CHANGES_TOGGLE, 0))
        self._draw_checkbox(c, x + 22, grp_y + 5, all_chk, A_GIT_CHECK_ALL, 0)
        var changes_lbl = self._tr("Changes")
        var changes_w = c.text_w(changes_lbl, 12.0, 600) + 8
        c.text(changes_lbl, x + 42, grp_y, changes_w, 24, 12.0, 600, th.text, LEFT | VCENTER)
        var file_count = String(len(self.git.files))
        if w - changes_w >= 124:
            file_count = self._tr("Files: ") + String(len(self.git.files))
        c.text(file_count, x + 42 + changes_w, grp_y, max(20, w - changes_w - 48), 24, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        self.hits.append(Hit(x + 40, grp_y, max(20, w - 42), 24, A_GIT_CHANGES_TOGGLE, 0))

        # Bottom commit box geometry (~166px)
        var box_h = 166
        var box_y = y + h - box_h
        var list_y = grp_y + 26
        var list_h = max(24, box_y - list_y - 4)
        if not self.git_changes_open:
            pass
        elif len(self.git.files) == 0:
            c.text(self._tr("Working tree clean"), x + 18, list_y + 8, w - 32, 20, 12.0, 400, th.success, LEFT | VCENTER)
        else:
            var row_h = 24
            var vis = max(1, list_h // row_h)
            self.git_scroll = clamp_int(self.git_scroll, 0, max(0, len(self.git.files) - vis))
            for i in range(self.git_scroll, min(len(self.git.files), self.git_scroll + vis)):
                var ry = list_y + (i - self.git_scroll) * row_h
                var gf = self.git.files[i].copy()
                var sel = i == self.git_sel
                if sel:
                    c.rect(x, ry, w, row_h, th.active, 0)
                elif self._cur_hov(x, ry, w, row_h):
                    c.rect(x, ry, w, row_h, th.hover, 0)
                self._draw_checkbox(c, x + 22, ry + 5, gf.checked, A_GIT_CHECK, i)
                var fnm = file_name(gf.path)
                var fdir = dir_name(gf.path)
                icons.draw_icon(c, _file_icon(fnm), x + 48, ry + 12, 15, th.text_soft)
                var fc = th.accent
                if gf.code == "A" or gf.code == "?":
                    fc = th.success
                elif gf.code == "D":
                    fc = th.error
                var fnw = min(c.text_w(fnm, 12.0, 500), max(40, w - 70))
                c.text(fnm, x + 59, ry, fnw + 4, row_h, 12.0, 500, fc, LEFT | VCENTER | ELLIPSIS)
                if fdir.byte_length() > 0 and x + 65 + fnw < x + w - 12:
                    c.text(fdir, x + 65 + fnw, ry, max(10, x + w - (x + 65 + fnw) - 10), row_h, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                self.hits.append(Hit(x + 40, ry, max(20, w - 42), row_h, A_GIT_FILE, i))
            if len(self.git.files) > vis:
                var thumb_h = max(20, list_h * vis // len(self.git.files))
                var thumb_y = list_y + (list_h - thumb_h) * self.git_scroll // max(1, len(self.git.files) - vis)
                c.rect(x + w - 5, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 140), 2)

        # Lower Commit section (Amend checkbox + Commit message textarea + Commit / Commit and Push)
        c.line(x, box_y, x + w, box_y, th.border)
        self._draw_checkbox(c, x + 12, box_y + 10, self.git_amend, A_GIT_AMEND, 0)
        var amend_lbl = self._tr("Amend")
        var amend_w = min(w - 40, c.text_w(amend_lbl, 12.0, 400) + 6)
        c.text(amend_lbl, x + 32, box_y + 7, amend_w, 20, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        self.hits.append(Hit(x + 30, box_y + 7, amend_w, 20, A_GIT_AMEND, 0))

        # Multi-line style Commit Message box
        var my = box_y + 34
        var commit_lbl = self._tr("Commit")
        var push_lbl = self._tr("Commit & Push")
        var commit_min = c.text_w(commit_lbl, 12.5, 600) + 16
        var push_min = c.text_w(push_lbl, 12.5, 500) + 16
        var stack_buttons = w - 28 < commit_min + push_min
        var mh = 48 if stack_buttons else 82
        c.rect(x + 10, my, w - 20, mh, th.editor_bg, 6)
        c.outline(x + 10, my, w - 20, mh, th.accent if self.git_msg_focus else th.border, 6)
        if self.git_msg_text.byte_length() == 0:
            c.text(self._tr("Commit message..."), x + 18, my + 8, w - 36, mh - 16, 12.0, 400, th.text_dim, LEFT | WRAP)
        else:
            c.text(self.git_msg_text, x + 18, my + 8, w - 36, mh - 16, 12.0, 400, th.text, LEFT | WRAP)
        if self.git_msg_focus and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 18, x + 18 + c.text_w(self.git_msg_text, 12.0, 400) + 1)
            c.rect(cx, my + 10, 2, 16, th.accent, 1)
        self.hits.append(Hit(x + 10, my, w - 20, mh, A_GIT_MSG_FIELD, 0))

        # Commit & Commit and Push buttons (exact PyCharm Commit bar!)
        var by = my + mh + 10
        var has_chg = len(self.git.files) > 0 or self.git_amend
        var bw1 = w - 20 if stack_buttons else clamp_int((w - 28) * 38 // 100, commit_min, w - 28 - push_min)
        var bw2 = bw1 if stack_buttons else w - 28 - bw1
        var push_x = x + 10 if stack_buttons else x + 18 + bw1
        var push_y = by + 34 if stack_buttons else by
        self._btn(c, x + 10, by, bw1, 28, A_GIT_COMMIT, 0, commit_lbl, 0, 1, has_chg)
        self._btn(c, push_x, push_y, bw2, 28, A_GIT_COMMIT_PUSH, 0, push_lbl, 0, 0, has_chg)

    def _sync_clean_tab(mut self, idx: Int, fresh: String, mtime: Int):
        if self.tabs[idx].dirty:
            return
        self.tabs[idx].mtime = mtime
        if idx == self.active:
            if fresh == scintilla.get_text():
                return
        elif self.tabs[idx].text == fresh:
            return
        self.tabs[idx].text = fresh
        if idx != self.active and ext_lower(self.tabs[idx].path) == ".mojo":
            _ = self.usage.update(self.tabs[idx].path, fresh)
        self.tabs[idx].eol = detect_eol(fresh)
        if self.tabs[idx].editor_id == 0:
            return
        if idx != self.active and idx != self._other_tab():
            host.sci_release(self.tabs[idx].editor_id)
            self.tabs[idx].editor_id = 0
            return
        host.sci_target(0 if idx == self.active else 1)
        var pos = scintilla.get_pos()
        var top = scintilla.get_top_line()
        scintilla.set_text(fresh)
        scintilla.set_eol_mode(self.tabs[idx].eol)
        scintilla.goto_pos(min(pos, fresh.byte_length()))
        scintilla.set_top_line(top)
        if idx == self.active:
            self.selection_history = SelectionHistory()
            self.refresh_lex()
        else:
            scintilla.apply_lex(lex_for_file(fresh, self.tabs[idx].path))
            var folds = compute_fold_levels(fresh)
            scintilla.set_fold_levels(folds[0], folds[1], len(folds[0]))
        host.sci_target(0)

    def _reload_clean_tabs_after_git(mut self) -> None:
        for k in range(len(self.tabs)):
            var p = self.tabs[k].path
            if p.byte_length() > 0 and not self.tabs[k].dirty and host.fs_exists(p):
                if host.fs_is_binary(p) != 0:
                    continue
                self._sync_clean_tab(k, strip_bom(host.fs_read(p)), host.fs_mtime(p))

    def _open_git_branches_popup(mut self, anchor_x: Int, mode: Int = 0) -> None:
        if not self.git.is_repo:
            self._refresh_git_now()
            if not self.git.is_repo:
                self.status_msg = self._tr("Not a Git repository")
                self.dirty = True
                return
        if self.popup_kind == POPUP_GIT_BRANCHES and mode == 0:
            self.close_popup()
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self._refresh_git_now()
        self.git_popup_query = ""
        self.git_popup_mode = mode
        self.git_popup_input = ""
        self.git_popup_msg = ""
        self.git_popup_scroll = 0
        self.popup_kind = POPUP_GIT_BRANCHES
        self.popup_hot = -1
        self.popup_w = 348
        var max_h = min(468, max(240, self.h - HEADER_H - 44))
        if mode != 0:
            self.popup_h = min(232, max_h)
        else:
            var est_rows = 5 + 1 + len(self.git.local_branches)
            if len(self.git.remote_branches) > 0:
                est_rows += 1 + len(self.git.remote_branches)
            self.popup_h = clamp_int(38 + 28 + est_rows * 28, 220, max_h)
        var px = anchor_x if anchor_x > 0 else 180
        self.popup_x = clamp_int(px, 8, max(8, self.w - self.popup_w - 8))
        self.popup_y = HEADER_H + 2
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _git_popup_submit(mut self) -> None:
        var val = str_strip(self.git_popup_input)
        if val.byte_length() == 0:
            self.git_popup_msg = self._tr("Enter a name first")
            self.draw_popup()
            return
        if self.git_popup_mode == 1:
            var r = git_create_branch(self.project.root, val)
            if r[0]:
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
            else:
                self.git_popup_msg = r[1]
                self.draw_popup()
        elif self.git_popup_mode == 2:
            var r = git_checkout_branch(self.project.root, val)
            if r[0]:
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
            else:
                self.git_popup_msg = r[1]
                self.draw_popup()

    def _draw_git_branches_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        # Inline New Branch / Checkout Tag or Revision mode
        if self.git_popup_mode != 0:
            var back_hov = self.popup_mx >= 8 and self.popup_mx < 96 and self.popup_my >= 8 and self.popup_my < 32
            if back_hov:
                c.rect(8, 8, 86, 24, th.hover, 5)
            icons.draw_icon(c, icons.ICON_CHEV_LEFT, 18, 20, 9, th.text_soft)
            c.text(self._tr("Branches"), 28, 8, 64, 24, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self.popup_hits.append(Hit(8, 8, 86, 24, A_GIT_POPUP_BACK, 0))
            c.line(0, 38, pw, 38, th.border_soft)

            var heading = self._tr("New Branch") if self.git_popup_mode == 1 else self._tr("Checkout Tag or Revision")
            var ph_txt = "feature/my-branch" if self.git_popup_mode == 1 else self._tr("v1.0.0 or commit hash")
            var btn_txt = self._tr("Create") if self.git_popup_mode == 1 else self._tr("Checkout")
            c.text(heading, 16, 50, pw - 32, 22, 13.5, 600, th.text, LEFT | VCENTER)
            c.text(self._tr("From current HEAD (") + self.git.branch + ")", 16, 72, pw - 32, 18, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

            # Input box
            c.rect(16, 100, pw - 32, 32, th.surface, 6)
            c.outline(16, 100, pw - 32, 32, th.accent, 6)
            self.popup_hits.append(Hit(16, 100, pw - 32, 32, A_GIT_POPUP_SEARCH, 0))
            if self.git_popup_input.byte_length() > 0:
                c.text(self.git_popup_input, 26, 100, pw - 54, 32, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                var tw = min(pw - 60, c.text_w(self.git_popup_input, 12.5, 400, FONT_MONO))
                c.line(27 + tw, 107, 27 + tw, 125, th.accent, 2)
            else:
                c.text(ph_txt, 26, 100, pw - 54, 32, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                c.line(26, 107, 26, 125, th.accent, 2)

            if self.git_popup_msg.byte_length() > 0:
                c.text(self.git_popup_msg, 16, 140, pw - 32, 36, 11.5, 400, th.error, LEFT | WRAP)

            # Action buttons (dynamically sized for EN & RU)
            var ok_w = max(92, c.text_w(btn_txt, 12.0, 600) + 26)
            var can_lbl = self._tr("Cancel")
            var can_w = max(72, c.text_w(can_lbl, 12.0, 400) + 24)
            var bx1 = pw - 16 - ok_w
            var bx0 = bx1 - 8 - can_w
            var by = 186
            var h_ok = self.popup_mx >= bx1 and self.popup_mx < bx1 + ok_w and self.popup_my >= by and self.popup_my < by + 28
            c.rect(bx1, by, ok_w, 28, with_alpha(th.accent, 220) if h_ok else th.accent, 6)
            c.text(btn_txt, bx1 + 6, by, ok_w - 12, 28, 12.0, 600, 0xFFFFFFFF, CENTER | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(bx1, by, ok_w, 28, A_GIT_POPUP_SUBMIT, 0))

            var h_can = self.popup_mx >= bx0 and self.popup_mx < bx0 + can_w and self.popup_my >= by and self.popup_my < by + 28
            c.rect(bx0, by, can_w, 28, th.hover if h_can else th.surface, 6)
            c.outline(bx0, by, can_w, 28, th.border, 6)
            c.text(can_lbl, bx0 + 6, by, can_w - 12, 28, 12.0, 400, th.text_soft, CENTER | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(bx0, by, can_w, 28, A_GIT_POPUP_BACK, 0))
            return

        # --- Top Search Bar (PyCharm Git Branches Popup) ---
        var sbar_h = 38
        icons.draw_icon(c, icons.ICON_SEARCH, 19, 19, 15, th.text_dim)
        if self.git_popup_query.byte_length() > 0:
            c.text(self.git_popup_query, 34, 4, pw - 102, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            var qw = min(pw - 108, c.text_w(self.git_popup_query, 12.5, 400))
            c.line(35 + qw, 10, 35 + qw, 28, th.accent, 2)
        else:
            c.text(self._tr("Search branches and actions"), 34, 4, pw - 102, 30, 12.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(8, 4, pw - 74, 30, A_GIT_POPUP_SEARCH, 0))

        # Top-right Fetch & Settings icon buttons
        var fx = pw - 62
        if self.popup_mx >= fx and self.popup_mx < fx + 26 and self.popup_my >= 6 and self.popup_my < 32:
            c.rect(fx, 6, 26, 26, th.hover, 5)
        icons.draw_icon(c, icons.ICON_REFRESH, fx + 13, 19, 15, th.text_soft)
        self.popup_hits.append(Hit(fx, 6, 26, 26, A_GIT_FETCH, 0))

        var sx = pw - 33
        if self.popup_mx >= sx and self.popup_mx < sx + 26 and self.popup_my >= 6 and self.popup_my < 32:
            c.rect(sx, 6, 26, 26, th.hover, 5)
        icons.draw_icon(c, icons.ICON_GEAR, sx + 13, 19, 15, th.text_soft)
        self.popup_hits.append(Hit(sx, 6, 26, 26, A_SETTINGS, 0))
        c.line(0, sbar_h, pw, sbar_h, th.border_soft)

        # Build flat virtual rows for smooth scrolling
        var r_kind = List[Int]()
        var r_label = List[String]()
        var r_right = List[String]()
        var r_act = List[Int]()
        var r_arg = List[Int]()
        var r_icon = List[Int]()  # 1=pull, 2=commit, 3=push, 4=plus, 5=none, 6=head_tag, 7=branch

        var q = str_strip(self.git_popup_query).lower()
        var acts_added = 0
        var update_action = self._tr("Update Project...")
        if q.byte_length() == 0 or str_find("update project pull", q) >= 0 or str_find(update_action.lower(), q) >= 0:
            r_kind.append(0)
            r_label.append(update_action)
            r_right.append("Ctrl+T")
            r_act.append(A_GIT_PULL)
            r_arg.append(0)
            r_icon.append(1)
            acts_added += 1
        var commit_action = self._tr("Commit...")
        if q.byte_length() == 0 or str_find("commit", q) >= 0 or str_find(commit_action.lower(), q) >= 0:
            r_kind.append(0)
            r_label.append(commit_action)
            r_right.append("")
            r_act.append(A_GIT_OPEN_COMMIT)
            r_arg.append(0)
            r_icon.append(2)
            acts_added += 1
        var push_action = self._tr("Push...")
        if q.byte_length() == 0 or str_find("push", q) >= 0 or str_find(push_action.lower(), q) >= 0:
            r_kind.append(0)
            r_label.append(push_action)
            r_right.append("")
            r_act.append(A_GIT_PUSH)
            r_arg.append(0)
            r_icon.append(3)
            acts_added += 1
        if acts_added > 0 and q.byte_length() == 0:
            r_kind.append(1)
            r_label.append("")
            r_right.append("")
            r_act.append(A_NONE)
            r_arg.append(0)
            r_icon.append(0)
        var branch_action = self._tr("New Branch...")
        if q.byte_length() == 0 or str_find("new branch create", q) >= 0 or str_find(branch_action.lower(), q) >= 0:
            r_kind.append(0)
            r_label.append(branch_action)
            r_right.append("Ctrl+Alt+N")
            r_act.append(A_GIT_POPUP_NEW_BRANCH)
            r_arg.append(0)
            r_icon.append(4)
        var checkout_action = self._tr("Checkout Tag or Revision...")
        if q.byte_length() == 0 or str_find("checkout tag revision", q) >= 0 or str_find(checkout_action.lower(), q) >= 0:
            r_kind.append(0)
            r_label.append(checkout_action)
            r_right.append("")
            r_act.append(A_GIT_POPUP_CHECKOUT_REF)
            r_arg.append(0)
            r_icon.append(5)
        if q.byte_length() == 0:
            r_kind.append(1)
            r_label.append("")
            r_right.append("")
            r_act.append(A_NONE)
            r_arg.append(0)
            r_icon.append(0)

        # Local branches section
        r_kind.append(2)
        r_label.append(self._tr("Local"))
        r_right.append("1" if self.git_popup_local_open else "0")
        r_act.append(A_GIT_POPUP_LOCAL_TOGGLE)
        r_arg.append(0)
        r_icon.append(0)
        if self.git_popup_local_open or q.byte_length() > 0:
            for i in range(len(self.git.local_branches)):
                var bn = self.git.local_branches[i]
                if q.byte_length() > 0 and str_find(bn.lower(), q) < 0:
                    continue
                var is_cur = bn == self.git.branch
                r_kind.append(3)
                r_label.append(bn)
                r_right.append(git_local_upstream(bn, self.git.remote_branches))
                r_act.append(A_GIT_CHECKOUT_LOCAL)
                r_arg.append(i)
                r_icon.append(6 if is_cur else 7)

        # Remote branches section
        if len(self.git.remote_branches) > 0:
            r_kind.append(2)
            r_label.append(self._tr("Remote"))
            r_right.append("1" if self.git_popup_remote_open else "0")
            r_act.append(A_GIT_POPUP_REMOTE_TOGGLE)
            r_arg.append(0)
            r_icon.append(0)
            if self.git_popup_remote_open or q.byte_length() > 0:
                for i in range(len(self.git.remote_branches)):
                    var rbn = self.git.remote_branches[i]
                    if q.byte_length() > 0 and str_find(rbn.lower(), q) < 0:
                        continue
                    r_kind.append(4)
                    r_label.append(rbn)
                    r_right.append("")
                    r_act.append(A_GIT_CHECKOUT_REMOTE)
                    r_arg.append(i)
                    r_icon.append(7)

        # Render visible rows
        var list_y0 = sbar_h + 6
        var list_h = ph - list_y0 - 8
        var row_h = 28
        var max_vis = max(1, list_h // row_h)
        var total = len(r_kind)
        self.git_popup_scroll = clamp_int(self.git_popup_scroll, 0, max(0, total - max_vis))
        var yy = list_y0
        var end_i = min(total, self.git_popup_scroll + max_vis + 2)
        for ri in range(self.git_popup_scroll, end_i):
            var rk = r_kind[ri]
            var rh = 9 if rk == 1 else (24 if rk == 2 else row_h)
            if yy + rh > ph - 6:
                break
            if rk == 1:
                c.line(12, yy + 4, pw - 12, yy + 4, th.border_soft)
                yy += rh
                continue
            var hov = self.popup_mx >= 6 and self.popup_mx < pw - 10 and self.popup_my >= yy and self.popup_my < yy + rh
            if rk == 2:
                if hov:
                    c.rect(6, yy, pw - 16, rh, th.hover, 5)
                var is_open = r_right[ri] == "1"
                icons.draw_icon(c, icons.ICON_CHEV_DOWN if is_open else icons.ICON_CHEV_RIGHT, 18, yy + rh // 2, 8, th.text_dim)
                c.text(r_label[ri], 28, yy, pw - 44, rh, 11.5, 600, th.text_dim, LEFT | VCENTER)
                self.popup_hits.append(Hit(6, yy, pw - 16, rh, r_act[ri], r_arg[ri]))
            else:
                var is_cur_branch = r_icon[ri] == 6
                if hov:
                    c.rect(6, yy, pw - 16, rh, th.active, 6)
                elif is_cur_branch:
                    c.rect(6, yy, pw - 16, rh, with_alpha(th.accent, 22), 6)
                if is_cur_branch:
                    c.rect(10, yy + 5, 3, rh - 10, th.accent, 1)
                var ic = r_icon[ri]
                var icx = 26 if (rk == 3 or rk == 4) else 22
                var icy = yy + rh // 2
                if ic == 1:  # Update Project (PyCharm blue ↙ arrow)
                    icons.draw_icon(c, icons.ICON_GIT_PULL, icx, icy, 15, th.accent)
                elif ic == 2:  # Commit (○─ node)
                    icons.draw_icon(c, icons.ICON_COMMIT, icx, icy, 15, th.text_soft)
                elif ic == 3:  # Push (PyCharm green ↗ arrow)
                    icons.draw_icon(c, icons.ICON_GIT_PUSH, icx, icy, 15, th.run_green)
                elif ic == 4:  # New Branch (+)
                    icons.draw_icon(c, icons.ICON_PLUS, icx, icy, 15, th.text_soft)
                elif ic == 5:  # Checkout Tag or Revision
                    icons.draw_icon(c, icons.ICON_GIT, icx, icy, 14, th.text_soft)
                elif ic == 6:  # Active branch golden VCS icon
                    icons.draw_icon(c, icons.ICON_GIT, icx, icy, 15, 0xFFE5A93C)
                elif ic == 7:  # Branch icon
                    icons.draw_icon(c, icons.ICON_GIT, icx, icy, 15, th.text_soft)

                var tx = 40 if (rk == 3 or rk == 4) else 36
                var rt = r_right[ri]
                var rw_txt = 0
                if rt.byte_length() > 0:
                    rw_txt = min(132, c.text_w(rt, 11.5, 400) + 18)
                    var rx_txt = pw - 16 - rw_txt
                    c.text(rt, rx_txt, yy, rw_txt - (14 if is_cur_branch else 4), rh, 11.5, 400, th.text_dim, RIGHT | VCENTER | ELLIPSIS)
                if is_cur_branch:
                    icons.draw_icon(c, icons.ICON_CHECK, pw - 18, icy, 10, th.accent)
                c.text(
                    r_label[ri],
                    tx,
                    yy,
                    max(40, pw - tx - rw_txt - 22),
                    rh,
                    12.5,
                    600 if is_cur_branch else 400,
                    th.text,
                    LEFT | VCENTER | ELLIPSIS,
                )
                self.popup_hits.append(Hit(6, yy, pw - 16, rh, r_act[ri], r_arg[ri]))
            yy += rh

        # Scrollbar thumb when list overflows
        if total > max_vis:
            var track_h = ph - list_y0 - 10
            var thumb_h = max(24, (track_h * max_vis) // max(1, total))
            var thumb_y = list_y0 + ((track_h - thumb_h) * self.git_popup_scroll) // max(1, total - max_vis)
            c.rect(pw - 7, thumb_y, 4, thumb_h, with_alpha(th.text_dim, 110), 2)

    def _draw_git_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        """Exact 3-pane PyCharm Git Log: Branches | Searchable Commit Graph | Commit Changes & Details."""
        var th = self.theme.copy()
        if not self.git.is_repo:
            c.text(self._tr("Open a Git repository folder to inspect branches, commit graph, and history."), x + 16, y + 14, w - 32, 22, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._btn(c, x + 16, y + 44, 108, 26, A_GIT_REFRESH, 0, self._tr("Refresh"), icons.ICON_REFRESH, 0, True)
            return

        # --- Pane 1: Branches Tree (Left, 196px)
        var bw = 196 if w >= 720 else 150
        c.rect(x, y, bw, h, th.bg)
        c.line(x + bw, y, x + bw, y + h, th.border)
        var by = y + 8
        var head_sel = self.git_branch_filter.byte_length() == 0
        if head_sel:
            c.rect(x + 6, by, bw - 12, 22, th.active, 4)
        elif self._cur_hov(x + 6, by, bw - 12, 22):
            c.rect(x + 6, by, bw - 12, 22, th.hover, 4)
        c.text("HEAD (" + self.git.branch + ")", x + 14, by, bw - 24, 22, 11.5, 600 if head_sel else 400, th.text if head_sel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
        self.hits.append(Hit(x + 6, by, bw - 12, 22, A_GIT_BRANCH_PICK, -1))
        by += 26

        # Local branches group
        if self._cur_hov(x + 6, by, bw - 12, 22):
            c.rect(x + 6, by, bw - 12, 22, th.hover, 4)
        icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.git_local_open else icons.ICON_CHEV_RIGHT, x + 14, by + 11, 8, th.text_dim)
        c.text(self._tr("Local"), x + 24, by, bw - 34, 22, 11.5, 600, th.text_soft, LEFT | VCENTER)
        self.hits.append(Hit(x + 6, by, bw - 12, 22, A_GIT_LOCAL_TOGGLE, 0))
        by += 23
        if self.git_local_open:
            for i in range(len(self.git.local_branches)):
                if by + 22 > y + h - 28:
                    break
                var bn = self.git.local_branches[i]
                var bsel = self.git_branch_filter == bn
                if bsel:
                    c.rect(x + 12, by, bw - 18, 22, th.active, 4)
                elif self._cur_hov(x + 12, by, bw - 18, 22):
                    c.rect(x + 12, by, bw - 18, 22, th.hover, 4)
                icons.draw_icon(c, icons.ICON_GIT, x + 22, by + 11, 14, th.accent if bn == self.git.branch else th.text_dim)
                c.text(bn, x + 32, by, bw - 40, 22, 11.5, 500 if bsel else 400, th.text if bsel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                self.hits.append(Hit(x + 12, by, bw - 18, 22, A_GIT_BRANCH_PICK, i))
                by += 22

        # Remote branches group
        if by + 24 < y + h:
            by += 4
            if self._cur_hov(x + 6, by, bw - 12, 22):
                c.rect(x + 6, by, bw - 12, 22, th.hover, 4)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.git_remote_open else icons.ICON_CHEV_RIGHT, x + 14, by + 11, 8, th.text_dim)
            c.text(self._tr("Remote"), x + 24, by, bw - 34, 22, 11.5, 600, th.text_soft, LEFT | VCENTER)
            self.hits.append(Hit(x + 6, by, bw - 12, 22, A_GIT_REMOTE_TOGGLE, 0))
            by += 23
            if self.git_remote_open:
                var base_i = len(self.git.local_branches)
                for i in range(len(self.git.remote_branches)):
                    if by + 22 > y + h - 4:
                        break
                    var bn = self.git.remote_branches[i]
                    var bsel = self.git_branch_filter == bn
                    if bsel:
                        c.rect(x + 12, by, bw - 18, 22, th.active, 4)
                    elif self._cur_hov(x + 12, by, bw - 18, 22):
                        c.rect(x + 12, by, bw - 18, 22, th.hover, 4)
                    icons.draw_icon(c, icons.ICON_GIT, x + 22, by + 11, 14, th.text_dim)
                    c.text(bn, x + 32, by, bw - 40, 22, 11.5, 500 if bsel else 400, th.text if bsel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    self.hits.append(Hit(x + 12, by, bw - 18, 22, A_GIT_BRANCH_PICK, base_i + i))
                    by += 22

        # --- Pane 3 width (Right: Commit Changes + Details)
        var rw = 270 if w >= 780 else (210 if w >= 620 else 0)
        var cx = x + bw + 1
        var cw = max(160, w - bw - rw - 2)

        # --- Pane 2: Center Searchable Commit Graph Table
        var bar_h = 32
        c.rect(cx, y, cw, bar_h, th.panel)
        c.line(cx, y + bar_h, cx + cw, y + bar_h, th.border_soft)
        var pull_lbl = self._tr("Pull")
        var push_lbl = self._tr("Push")
        var pull_w = c.text_w(pull_lbl, 12.5, 500) + 42
        var push_w = c.text_w(push_lbl, 12.5, 500) + 42
        var compact = cw < 148 + pull_w + push_w
        var fw = min(220, cw - (104 if compact else 52 + pull_w + push_w))
        self._find_field(c, cx + 8, y + 4, fw, 24, A_GIT_LOG_FILTER, self.git_log_filter.copy(), self.git_log_filter_focus, self._tr("Text or hash..."))
        var bx = cx + 14 + fw
        self._hdr_tab_icon(c, bx, y + 5, 24, 22, icons.ICON_REFRESH, th.text_soft, A_GIT_REFRESH, 0, False)
        if compact:
            self._hdr_tab_icon(c, bx + 28, y + 5, 24, 22, icons.ICON_GIT_PULL, th.accent, A_GIT_PULL, 0, False)
            self._hdr_tab_icon(c, bx + 56, y + 5, 24, 22, icons.ICON_GIT_PUSH, th.run_green, A_GIT_PUSH, 0, False)
        else:
            self._btn(c, bx + 28, y + 4, pull_w, 24, A_GIT_PULL, 0, pull_lbl, icons.ICON_GIT_PULL, 0, True)
            self._btn(c, bx + 32 + pull_w, y + 4, push_w, 24, A_GIT_PUSH, 0, push_lbl, icons.ICON_GIT_PUSH, 0, True)

        # Filter commits by search text
        var fidxs = List[Int]()
        var fl = str_strip(self.git_log_filter).lower()
        for k in range(len(self.git.commits)):
            var cm = self.git.commits[k].copy()
            if fl.byte_length() > 0:
                if str_find(cm.subject.lower(), fl) < 0 and str_find(cm.hash.lower(), fl) < 0 and str_find(cm.author.lower(), fl) < 0 and str_find(cm.refs.lower(), fl) < 0:
                    continue
            fidxs.append(k)

        # Exact continuous multi-lane topology (fork convergence + merge curves, zero broken stubs!)
        var graph = compute_commit_graph(self.git.commits, fidxs)
        var max_lane = graph[0].max_lane if len(graph) > 0 else 0

        var ly0 = y + bar_h + 2
        var lh_area = max(20, h - bar_h - 4)
        var row_h = 24
        var vis = max(1, lh_area // row_h)
        self.git_log_scroll = clamp_int(self.git_log_scroll, 0, max(0, len(fidxs) - vis))
        var author_w = 92 if cw >= 460 else 0
        var date_w = 112 if cw >= 380 else 0
        var lane_step = 13
        var graph_w = 22 + max_lane * lane_step

        var lcols = List[UInt32]()
        lcols.append(0xFFE5A93C)  # Lane 0: PyCharm Gold
        lcols.append(0xFF4B9BFF)  # Lane 1: PyCharm Blue
        lcols.append(0xFF4CC38A)  # Lane 2: PyCharm Green
        lcols.append(0xFFA87FFB)  # Lane 3: PyCharm Purple
        lcols.append(0xFFE87967)  # Lane 4: PyCharm Coral
        lcols.append(0xFF38BDF8)  # Lane 5: PyCharm Cyan

        c.clip(cx, ly0, cw, lh_area)
        for vi in range(self.git_log_scroll, min(len(fidxs), self.git_log_scroll + vis)):
            var ci = fidxs[vi]
            var cm = self.git.commits[ci].copy()
            var gr = graph[vi].copy()
            var ry = ly0 + (vi - self.git_log_scroll) * row_h
            var is_sel = ci == self.git_log_sel
            if is_sel:
                c.rect(cx + 2, ry, cw - 4, row_h, th.active, 4)
            elif self._cur_hov(cx + 2, ry, cw - 4, row_h):
                c.rect(cx + 2, ry, cw - 4, row_h, th.hover, 4)

            # Exact PyCharm-style Multi-Lane Commit Graph
            var gy_mid = ry + row_h // 2
            var my_l = gr.lane
            var gx = cx + 12 + my_l * lane_step
            var my_col = lcols[my_l % 6]

            # 1) Pass-through lanes (straight full-row vertical lines)
            for l in range(max_lane + 1):
                if (gr.pass_mask & (1 << l)) != 0:
                    var lx = Float32(cx + 12 + l * lane_step)
                    c.line_f(lx, Float32(ry), lx, Float32(ry + row_h), lcols[l % 6], 2.0)

            # 2) Incoming line on own lane (continues smoothly even when scrolled!)
            if gr.in_self:
                c.line_f(Float32(gx), Float32(ry), Float32(gx), Float32(gy_mid), my_col, 2.0)

            # 3) Converging side lanes from top -> commit dot (smooth Bezier-like S-curve)
            for l in range(max_lane + 1):
                if (gr.conv_from_mask & (1 << l)) != 0:
                    var x0 = Float32(cx + 12 + l * lane_step)
                    var y0 = Float32(ry)
                    var x1 = Float32(gx)
                    var y1 = Float32(gy_mid)
                    var dx = x1 - x0
                    var dy = y1 - y0
                    var cv = List[Float32]()
                    cv.append(x0)
                    cv.append(y0)
                    cv.append(x0 + dx * Float32(0.12))
                    cv.append(y0 + dy * Float32(0.30))
                    cv.append(x0 + dx * Float32(0.50))
                    cv.append(y0 + dy * Float32(0.52))
                    cv.append(x0 + dx * Float32(0.88))
                    cv.append(y0 + dy * Float32(0.76))
                    cv.append(x1)
                    cv.append(y1)
                    c.poly(cv, lcols[l % 6], 2, False, False)

            # 4) Outgoing primary parent edge (vertical if same lane, smooth S-curve if joining left lane)
            if gr.p1_lane >= 0 and vi + 1 < len(fidxs):
                if gr.p1_lane == my_l:
                    c.line_f(Float32(gx), Float32(gy_mid), Float32(gx), Float32(ry + row_h), my_col, 2.0)
                else:
                    var x0 = Float32(gx)
                    var y0 = Float32(gy_mid)
                    var x1 = Float32(cx + 12 + gr.p1_lane * lane_step)
                    var y1 = Float32(ry + row_h)
                    var dx = x1 - x0
                    var dy = y1 - y0
                    var cv = List[Float32]()
                    cv.append(x0)
                    cv.append(y0)
                    cv.append(x0 + dx * Float32(0.12))
                    cv.append(y0 + dy * Float32(0.26))
                    cv.append(x0 + dx * Float32(0.50))
                    cv.append(y0 + dy * Float32(0.50))
                    cv.append(x0 + dx * Float32(0.88))
                    cv.append(y0 + dy * Float32(0.74))
                    cv.append(x1)
                    cv.append(y1)
                    c.poly(cv, my_col, 2, False, False)

            # 5) Outgoing merge parent edge (smooth S-curve to merged branch lane, zero extra stub!)
            if gr.p2_lane >= 0 and gr.p2_lane != my_l and vi + 1 < len(fidxs):
                var x0 = Float32(gx)
                var y0 = Float32(gy_mid)
                var x1 = Float32(cx + 12 + gr.p2_lane * lane_step)
                var y1 = Float32(ry + row_h)
                var dx = x1 - x0
                var dy = y1 - y0
                var mv = List[Float32]()
                mv.append(x0)
                mv.append(y0)
                mv.append(x0 + dx * Float32(0.12))
                mv.append(y0 + dy * Float32(0.26))
                mv.append(x0 + dx * Float32(0.50))
                mv.append(y0 + dy * Float32(0.50))
                mv.append(x0 + dx * Float32(0.88))
                mv.append(y0 + dy * Float32(0.74))
                mv.append(x1)
                mv.append(y1)
                c.poly(mv, lcols[gr.p2_lane % 6], 2, False, False)

            # 6) Commit node dot (always keeps branch lane color with crisp halo, matching PyCharm!)
            var halo = th.active if is_sel else th.panel
            if gr.is_merge:
                c.circle_f(Float32(gx), Float32(gy_mid), Float32(4.4), halo, 0.0)
                c.circle_f(Float32(gx), Float32(gy_mid), Float32(3.4), my_col, 1.9)
            else:
                c.circle_f(Float32(gx), Float32(gy_mid), Float32(4.2), halo, 0.0)
                c.circle_f(Float32(gx), Float32(gy_mid), Float32(3.2), my_col, 0.0)

            # PyCharm-style Left Ref Pills (individual colored badges BEFORE subject!)
            var cur_x = cx + graph_w + 4
            var right_cols = author_w + date_w + 14
            var max_subj_end = cx + cw - right_cols
            if cm.refs.byte_length() > 0 and max_subj_end - cur_x > 120:
                var rs = cm.refs
                var pos = 0
                var pills_drawn = 0
                while pos < rs.byte_length() and pills_drawn < 3:
                    var comma = str_find_from(rs, ",", pos)
                    var raw_tok = substr(rs, pos, comma) if comma >= 0 else substr(rs, pos, rs.byte_length())
                    pos = (comma + 1) if comma >= 0 else rs.byte_length()
                    var tok = str_strip(raw_tok)
                    if tok.byte_length() == 0 or str_find(tok, "/HEAD") >= 0:
                        continue
                    var is_head = starts_with(tok, "HEAD -> ")
                    var is_tag = starts_with(tok, "tag: ")
                    var is_rem = (not is_head) and (not is_tag) and str_find(tok, "/") > 0
                    var lbl = tok
                    if is_head:
                        lbl = substr(tok, 8, tok.byte_length())
                    elif is_tag:
                        lbl = substr(tok, 5, tok.byte_length())
                    var pw_pill = min(112, c.text_w(lbl, 10.5, 600)) + (20 if is_head else 12)
                    if cur_x + pw_pill > max_subj_end - 80:
                        break
                    var p_bg = with_alpha(th.accent, 36)
                    var p_bd = with_alpha(th.accent, 130)
                    var p_fg = th.text
                    if is_head:
                        p_bg = with_alpha(0xFFE5A93C, 42)
                        p_bd = with_alpha(0xFFE5A93C, 170)
                    elif is_rem:
                        p_bg = with_alpha(0xFF7C8CFF, 34)
                        p_bd = with_alpha(0xFF7C8CFF, 130)
                    elif is_tag:
                        p_bg = with_alpha(0xFF4CC38A, 34)
                        p_bd = with_alpha(0xFF4CC38A, 140)
                    c.rect(cur_x, ry + 4, pw_pill, 16, p_bg, 4)
                    c.outline(cur_x, ry + 4, pw_pill, 16, p_bd, 4)
                    if is_head:
                        c.rect(cur_x + 5, ry + 9, 6, 6, 0xFFE5A93C, 1)
                        c.text(lbl, cur_x + 14, ry + 4, pw_pill - 16, 16, 10.5, 600, p_fg, LEFT | VCENTER | ELLIPSIS)
                    else:
                        c.text(lbl, cur_x + 5, ry + 4, pw_pill - 10, 16, 10.5, 600, p_fg, CENTER | VCENTER | ELLIPSIS)
                    cur_x += pw_pill + 5
                    pills_drawn += 1

            c.text(cm.subject, cur_x, ry, max(24, max_subj_end - cur_x - 6), row_h, 12.0, 500 if is_sel else 400, th.text, LEFT | VCENTER | ELLIPSIS)
            if author_w > 0:
                c.text(cm.author, cx + cw - date_w - author_w - 8, ry, author_w, row_h, 11.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            if date_w > 0:
                c.text(cm.date, cx + cw - date_w - 6, ry, date_w, row_h, 11.0, 400, th.text_dim, RIGHT | VCENTER)
            self.hits.append(Hit(cx + 2, ry, cw - 4, row_h, A_GIT_LOG_SELECT, ci))
        c.unclip()

        # --- Pane 3: Right Changed Files + Commit Details
        if rw > 0:
            var rx = cx + cw + 1
            c.rect(rx, y, rw, h, th.panel)
            c.line(rx, y, rx, y + h, th.border)
            var detail_min = min(84, h // 2)
            var top_h = min((h * 58) // 100, max(54, h - detail_min))
            c.line(rx, y + top_h, rx + rw, y + top_h, th.border)
            if self.git_log_sel < 0 or self.git_log_sel >= len(self.git.commits):
                c.text(self._tr("Select a commit to view changes"), rx + 12, y, rw - 24, top_h, 12.0, 400, th.text_dim, CENTER | VCENTER | ELLIPSIS)
                c.text(self._tr("Commit details"), rx + 12, y + top_h, rw - 24, h - top_h, 12.0, 400, th.text_dim, CENTER | VCENTER)
            else:
                var sc = self.git.commits[self.git_log_sel].copy()
                # Top right: changed files in selected commit + Diff button
                var ncf = len(self.git_commit_changed)
                var diff_lbl = self._tr("Diff")
                var diff_w = c.text_w(diff_lbl, 12.5, 500) + 18
                c.text(self._tr("Changed files (") + String(ncf) + ")", rx + 12, y + 6, rw - diff_w - 28, 20, 11.5, 600, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                self._btn(c, rx + rw - diff_w - 10, y + 4, diff_w, 22, A_GIT_SHOW_DIFF, -2, diff_lbl, 0, 0, True)
                var cf_y = y + 28
                var cf_h = max(16, top_h - 32)
                var cf_vis = max(1, cf_h // 22)
                self.git_commit_files_scroll = clamp_int(self.git_commit_files_scroll, 0, max(0, ncf - cf_vis))
                var has_cf_sb = ncf > cf_vis
                var cf_row_w = rw - (14 if has_cf_sb else 8)
                for fi in range(self.git_commit_files_scroll, min(ncf, self.git_commit_files_scroll + cf_vis)):
                    var cf = self.git_commit_changed[fi].copy()
                    var fry = cf_y + (fi - self.git_commit_files_scroll) * 22
                    if self._cur_hov(rx + 4, fry, cf_row_w, 22):
                        c.rect(rx + 4, fry, cf_row_w, 22, th.hover, 4)
                    var ccol = th.accent
                    if cf.code == "A":
                        ccol = th.success
                    elif cf.code == "D":
                        ccol = th.error
                    c.text(cf.code, rx + 12, fry, 14, 22, 11.0, 700, ccol, LEFT | VCENTER)
                    var fnm = file_name(cf.path)
                    c.text(fnm, rx + 28, fry, max(20, cf_row_w - 30), 22, 11.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
                    self.hits.append(Hit(rx + 4, fry, cf_row_w, 22, A_GIT_COMMIT_FILE, fi))
                if has_cf_sb:
                    var thumb_h = max(18, cf_h * cf_vis // ncf)
                    var thumb_y = cf_y + (cf_h - thumb_h) * self.git_commit_files_scroll // max(1, ncf - cf_vis)
                    c.rect(rx + rw - 6, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 140), 2)
                # Bottom right: Commit metadata & subject (clipped cleanly so never overflows)
                var dy = y + top_h + 6
                var det_h = max(18, h - top_h - 10)
                c.clip(rx + 2, dy, rw - 4, det_h)
                var subj_h = 34 if det_h >= 74 else 20
                c.text(sc.subject, rx + 12, dy, rw - 24, subj_h, 12.0, 600, th.text, LEFT | (WRAP if subj_h >= 34 else VCENTER | ELLIPSIS))
                if det_h >= 40:
                    c.text(sc.short_hash + "  •  " + sc.author, rx + 12, dy + subj_h + 4, rw - 24, 18, 11.0, 400, th.accent, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                if det_h >= 60:
                    c.text(sc.date, rx + 12, dy + subj_h + 22, rw - 24, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                c.unclip()

    def _draw_emit_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var ll_w = max(80, c.text_w("LLVM IR", 12.0, 600) + 22)
        var as_w = max(68, c.text_w("ASM", 12.0, 600) + 22)
        var op_lbl = self._tr("Open in Editor")
        var op_w = max(124, c.text_w(op_lbl, 12.0, 500) + 24)
        var ex = x + 12
        self._btn(c, ex, y + 5, ll_w, 24, A_EMIT_LLVM, 0, "LLVM IR", 0, 1 if not self.emit_is_asm else 0, self.has_tab() and not self.job_active())
        ex += ll_w + 6
        self._btn(c, ex, y + 5, as_w, 24, A_EMIT_ASM, 0, "ASM", 0, 1 if self.emit_is_asm else 0, self.has_tab() and not self.job_active())
        ex += as_w + 6
        self._btn(c, ex, y + 5, op_w, 24, A_EMIT_OPEN, 0, op_lbl, 0, 0, self.emit_path.byte_length() > 0)
        ex += op_w + 12
        var status = self.emit_status if self.emit_status.byte_length() > 0 else self._tr("Press LLVM IR or ASM to compile the active file.")
        c.text(status, ex, y + 5, max(40, x + w - 12 - ex), 24, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        c.line(x + 8, y + 34, x + w - 8, y + 34, th.border_soft)
        if self.emit_text.byte_length() == 0:
            return
        var lines = split_lines(self.emit_text)
        var lh = 16
        var rows = max(1, (h - 40) // lh)
        self.emit_scroll = clamp_int(self.emit_scroll, 0, max(0, len(lines) - rows))
        var ly = y + 38
        for i in range(self.emit_scroll, min(len(lines), self.emit_scroll + rows)):
            var ln = trim_cr(lines[i])
            c.text(String(i + 1), x + 10, ly, 38, lh, 11.0, 400, th.text_dim, RIGHT | VCENTER, FONT_MONO)
            var col = th.text
            if starts_with(str_strip(ln), ";") or starts_with(str_strip(ln), "#"):
                col = th.syn_comment
            elif starts_with(ln, "define ") or starts_with(ln, "declare "):
                col = th.syn_func
            c.text(ln, x + 56, ly, w - 68, lh, 11.5, 400, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += lh

    def _draw_todo_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        """PyCharm TODO Tool Window: live filterable workspace + open-buffer TODO/FIXME/BUG/HACK list."""
        var th = self.theme.copy()
        var cur_key = self._tab_todo_key(self.active) if self.has_tab() else ""
        var all_lbl = self._tr("All")
        var cur_lbl = self._tr("Current File")
        var fix_lbl = "FIXME/BUG"
        var ref_lbl = self._tr("Refresh")
        var all_w = max(56, c.text_w(all_lbl, 12.0, 600) + 22)
        var cur_w = max(92, c.text_w(cur_lbl, 12.0, 600) + 22)
        var fix_w = max(90, c.text_w(fix_lbl, 12.0, 600) + 22)
        var ref_w = max(78, c.text_w(ref_lbl, 12.0, 500) + 22)
        var tbx = x + 12
        self._btn(c, tbx, y + 5, all_w, 24, A_TODO_FILTER, 0, all_lbl, 0, 1 if self.todo_filter == 0 else 0, True)
        tbx += all_w + 6
        self._btn(c, tbx, y + 5, cur_w, 24, A_TODO_FILTER, 1, cur_lbl, 0, 1 if self.todo_filter == 1 else 0, self.has_tab())
        tbx += cur_w + 6
        self._btn(c, tbx, y + 5, fix_w, 24, A_TODO_FILTER, 2, fix_lbl, 0, 1 if self.todo_filter == 2 else 0, True)
        tbx += fix_w + 6
        self._btn(c, tbx, y + 5, ref_w, 24, A_TODO_REFRESH, 0, ref_lbl, 0, 0, True)
        tbx += ref_w + 12
        c.line(x + 8, y + 34, x + w - 8, y + 34, th.border_soft)

        var idxs = List[Int]()
        for i in range(len(self.todos)):
            var td = self.todos[i].copy()
            if self.todo_filter == 1 and (cur_key.byte_length() == 0 or not path_eq(td.path, cur_key)):
                continue
            if self.todo_filter == 2 and td.tag != "FIXME" and td.tag != "BUG":
                continue
            idxs.append(i)

        c.text(self._tr("Items: ") + String(len(idxs)), tbx, y + 5, max(40, x + w - 12 - tbx), 24, 11.5, 400, th.text_dim, LEFT | VCENTER)
        if len(idxs) == 0:
            c.text(self._tr("No TODO / FIXME comments matching filter."), x + 16, y + 48, w - 32, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            return

        var row_h = 26
        var list_y = y + 38
        var list_h = max(24, h - 42)
        var vis = max(1, list_h // row_h)
        var total = len(idxs)
        var has_sb = total > vis
        self.todo_scroll = clamp_int(self.todo_scroll, 0, max(0, total - vis))

        # Compute uniform location column width across visible rows for crisp alignment
        var max_loc_w = 96
        for k in range(self.todo_scroll, min(total, self.todo_scroll + vis)):
            var td = self.todos[idxs[k]].copy()
            var disp_name = substr(td.path, 9, td.path.byte_length()) if starts_with(td.path, "untitled:") else file_name(td.path)
            var loc_s = disp_name + ":" + String(td.line)
            var w_loc = c.text_w(loc_s, 11.5, 500) + 16
            if w_loc > max_loc_w:
                max_loc_w = w_loc
        var loc_w = clamp_int(max_loc_w, 104, max(120, w // 3))
        var row_w = w - (18 if has_sb else 12)

        for k in range(self.todo_scroll, min(total, self.todo_scroll + vis)):
            var ry = list_y + (k - self.todo_scroll) * row_h
            var ti = idxs[k]
            var td = self.todos[ti].copy()
            if self._cur_hov(x + 6, ry, row_w, row_h):
                c.rect(x + 6, ry, row_w, row_h, th.hover, 4)
            var tcol = th.accent
            if td.tag == "FIXME" or td.tag == "BUG":
                tcol = th.error
            elif td.tag == "HACK":
                tcol = th.warning
            c.rect(x + 12, ry + 4, 52, 18, with_alpha(tcol, 44), 4)
            c.text(td.tag, x + 12, ry + 4, 52, 18, 10.0, 700, tcol, CENTER | VCENTER)
            var disp_name = substr(td.path, 9, td.path.byte_length()) if starts_with(td.path, "untitled:") else file_name(td.path)
            var loc = disp_name + ":" + String(td.line)
            c.text(loc, x + 74, ry, loc_w, row_h, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            # Strip redundant leading `TAG:` / `TAG - ` prefix when snippet repeats the pill tag
            var desc = td.text
            if starts_with(desc, td.tag):
                var rest = substr(desc, td.tag.byte_length(), desc.byte_length())
                if rest.byte_length() > 0:
                    var c0 = Int(rest.unsafe_ptr()[0])
                    if c0 == 58 or c0 == 45 or c0 == 32 or c0 == 9:  # ':', '-', ' ', '\t'
                        var clean = str_strip(substr(rest, 1, rest.byte_length()) if (c0 == 58 or c0 == 45) else rest)
                        if clean.byte_length() > 0:
                            desc = clean
            c.text(desc, x + 74 + loc_w, ry, max(20, row_w - 74 - loc_w), row_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            self.hits.append(Hit(x + 6, ry, row_w, row_h, A_TODO_PICK, ti))

        if has_sb:
            var thumb_h = max(22, list_h * vis // total)
            var thumb_y = list_y + (list_h - thumb_h) * self.todo_scroll // max(1, total - vis)
            c.rect(x + w - 8, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 145), 2)

    # ------------------------------------------------------------ popup UI

    def _pbtn(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, action: Int, arg: Int, label: String, kind: Int, selected: Bool
    ) -> None:
        var th = self.theme.copy()
        var idx = len(self.popup_hits)
        var hov = self.popup_hot == idx
        var pad = 6 if w >= 34 else 2
        var tw_box = max(4, w - pad * 2)
        if kind == 1 or selected:
            var bg = th.accent_tint if selected else th.accent
            c.rect(x, y, w, h, bg, 6)
            c.outline(x, y, w, h, th.accent, 6)
            if hov:
                c.rect(x, y, w, h, UInt32(0x22FFFFFF) if not selected else UInt32(0x18FFFFFF), 6)
            c.text(label, x + pad, y, tw_box, h, 12.0, 600 if selected else 500, th.accent if selected else th.accent_fg, CENTER | VCENTER | ELLIPSIS)
        else:
            c.rect(x, y, w, h, th.hover if hov else th.surface, 6)
            c.outline(x, y, w, h, th.border, 6)
            c.text(label, x + pad, y, tw_box, h, 12.0, 500, th.text, CENTER | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(x, y, w, h, action, arg))

    def _field(
        mut self,
        c: Canvas,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        action: Int,
        text: String,
        focus_id: Int,
        placeholder: String = "",
        right_pad: Int = 9,
    ) -> None:
        # Only show accent border on the ACTUALLY focused field, with inner padding & optional placeholder.
        var th = self.theme.copy()
        var idx = len(self.popup_hits)
        var hov = self.popup_hot == idx
        var focused = self.field_focus == focus_id
        c.rect(x, y, w, h, th.editor_bg, 6)
        c.outline(x, y, w, h, th.accent if focused else (th.text_dim if hov else th.border), 6)
        var inner_w = max(12, w - 9 - right_pad)
        if text.byte_length() == 0 and placeholder.byte_length() > 0:
            c.text(placeholder, x + 9, y, inner_w, h, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(text, x + 9, y, inner_w, h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if focused and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - right_pad - 2, x + 9 + c.text_w(text, 12.0, 400) + 1)
            c.rect(cx, y + 6, 2, h - 12, th.accent, 1)
        self.popup_hits.append(Hit(x, y, w, h, action, 0))

    def draw_popup(mut self) -> None:
        if self.popup_kind == 0:
            return
        var th = self.theme.copy()
        if self.popup_kind == POPUP_PALETTE:
            var height = self._palette_height()
            if height != self.popup_h:
                self.popup_h = height
                host.popup_show(self.popup_x, self.popup_y, self.popup_w, height)
        host.frame_begin(1)
        host.set_surface_bg(1, th.panel_alt)
        var c = Canvas(1, th)
        var pw = self.popup_w
        var ph = self.popup_h
        self.popup_hits = List[Hit]()
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            c.rect(0, 0, pw, ph, th.panel_alt, 8)
            c.outline(0, 0, pw, ph, th.border, 8)
            var yy = 6
            for k in range(len(self.popup_items)):
                var it = self.popup_items[k].copy()
                if it.kind == 1:
                    c.line(10, yy + 4, pw - 10, yy + 4, th.border_soft)
                    yy += 9
                elif it.kind == 3:
                    c.text(it.label, 14, yy + 2, pw - 24, 18, 10.5, 600, th.text_dim, LEFT | VCENTER)
                    yy += 22
                elif it.kind == 4 and (it.action == A_TEST_RESTORE or it.action == A_TEST_BASELINE):
                    ref entry = self.test_history[it.arg]
                    var active = entry.path == self.archive_path
                    if self.popup_hot == k or active:
                        c.rect(4, yy, pw - 8, 36, th.active if self.popup_hot == k else th.accent_tint, 5)
                    var bad = entry.failed > 0
                    icons.draw_icon(c, icons.ICON_ERROR if bad else icons.ICON_CHECK, 19, yy + 18, 14, th.error if bad else th.success)
                    c.text(it.label, 36, yy + 1, pw - 50, 18, 12.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
                    c.text(it.shortcut, 36, yy + 19, 154, 16, 11.5, 400, th.text_dim, LEFT | VCENTER)
                    var totals = String(entry.passed) + "  ✓     " + String(entry.failed) + "  ×     " + String(entry.skipped) + "  –"
                    c.text(totals, 190, yy + 19, pw - 206, 16, 11.5, 500, th.text_soft, RIGHT | VCENTER | ELLIPSIS)
                    yy += 38
                elif it.kind == 4 and self.popup_kind == POPUP_PROJECTS:
                    var is_cur = self.project.root.byte_length() > 0 and path_eq(it.shortcut, self.project.root)
                    if self.popup_hot == k and it.enabled:
                        c.rect(4, yy, pw - 8, 36, th.active, 6)
                    elif is_cur:
                        c.rect(4, yy, pw - 8, 36, with_alpha(th.accent, 22), 6)
                    var bcols = project_badge_colors(it.label)
                    icons.project_badge(c, 12, yy + 7, 22, project_initials(it.label), bcols[0], bcols[1])
                    var rw_p = pw - 68 if is_cur else pw - 52
                    c.text(it.label, 42, yy + 2, rw_p, 18, 12.5, 600 if is_cur else 500, th.text, LEFT | VCENTER | ELLIPSIS)
                    c.text(it.shortcut, 42, yy + 19, rw_p, 15, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                    if is_cur:
                        icons.draw_icon(c, icons.ICON_CHECK, pw - 18, yy + 18, 12, th.accent)
                    yy += 38
                else:
                    if self.popup_hot == k and it.enabled:
                        c.rect(4, yy, pw - 8, 26, th.active, 5)
                    if self.popup_kind == POPUP_THEME:
                        var tprev = make_theme(it.arg)
                        var checked = it.arg == self.settings.theme
                        c.rect(12, yy + 6, 14, 14, tprev.panel, 4)
                        c.outline(12, yy + 6, 14, 14, tprev.accent, 4)
                        c.rect(16, yy + 10, 6, 6, tprev.accent, 2)
                        c.text(it.label, 34, yy, pw - 58, 26, 12.0, 600 if checked else 400, th.text if checked else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                        if checked:
                            icons.draw_icon(c, icons.ICON_CHECK, pw - 16, yy + 13, 11, th.accent)
                    elif (self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS) and it.kind == 2:
                        var checked = (it.arg == self.settings.config) if self.popup_kind == POPUP_CONFIG else (it.arg == self.left_tab)
                        if checked:
                            icons.draw_icon(c, icons.ICON_CHECK, 18, yy + 13, 12, th.accent)
                        c.text(it.label, 32, yy, pw - 44, 26, 12.0, 600 if checked else 400, th.text if checked else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    else:
                        var sc_w = (c.text_w(it.shortcut, 11.5, 400) + 6) if it.shortcut.byte_length() > 0 else 0
                        var lbl_w = max(40, pw - 28 - (sc_w + 14 if sc_w > 0 else 0))
                        c.text(it.label, 14, yy, lbl_w, 26, 12.5, 400, th.text if it.enabled else th.text_dim, LEFT | VCENTER | ELLIPSIS)
                        if sc_w > 0:
                            c.text(it.shortcut, pw - 14 - sc_w, yy, sc_w, 26, 11.5, 400, th.text_soft if (self.popup_hot == k and it.enabled) else th.text_dim, RIGHT | VCENTER)
                    yy += 26
        elif self.popup_kind == POPUP_SETTINGS:
            self._draw_settings(c, pw, ph)
        elif self.popup_kind == POPUP_ABOUT:
            self._draw_about(c, pw, ph)
        elif self.popup_kind == POPUP_GOTO:
            self._draw_goto(c, pw, ph)
        elif self.popup_kind == POPUP_CLONE:
            self._draw_clone(c, pw, ph)
        elif self.popup_kind == POPUP_COMPLETE:
            self._draw_complete(c, pw, ph)
        elif self.popup_kind == POPUP_HOVER:
            self._draw_hover(c, pw, ph)
        elif self.popup_kind == POPUP_RENAME:
            self._draw_rename(c, pw, ph)
        elif self.popup_kind == POPUP_SIG:
            self._draw_sig(c, pw, ph)
        elif self.popup_kind == POPUP_PALETTE:
            self._draw_palette(c, pw, ph)
        elif self.popup_kind == POPUP_GIT_BRANCHES:
            self._draw_git_branches_popup(c, pw, ph)
        elif self.popup_kind == POPUP_STRUCTURE:
            self._draw_structure_popup(c, pw, ph)
        elif self.popup_kind == POPUP_INTENTIONS:
            self._draw_intentions_popup(c, pw, ph)
        elif self.popup_kind == POPUP_BOOKMARKS:
            self._draw_bookmarks_popup(c, pw, ph)
        elif self.popup_kind == POPUP_FILE_INPUT:
            self._draw_file_input_popup(c, pw, ph)
        elif self.popup_kind == POPUP_DIFF:
            self._draw_diff_popup(c, pw, ph)
        elif self.popup_kind == POPUP_OPEN_PROJECT:
            self._draw_open_project_popup(c, pw, ph)
        elif self.popup_kind == POPUP_RECENT_FILES:
            self._draw_recent_files_popup(c, pw, ph)
        elif self.popup_kind == POPUP_GENERATE:
            self._draw_generate_popup(c, pw, ph)
        elif self.popup_kind == POPUP_SURROUND:
            self._draw_surround_popup(c, pw, ph)
        elif self.popup_kind == POPUP_REFACTOR:
            self._draw_refactor_popup(c, pw, ph)
        elif self.popup_kind == POPUP_EXTRACT_INPUT:
            self._draw_extract_input_popup(c, pw, ph)
        elif self.popup_kind == POPUP_CLIPBOARD:
            self._draw_clipboard_popup(c, pw, ph)
        elif self.popup_kind == POPUP_FIND_IN_FILES:
            self._draw_find_in_files_popup(c, pw, ph)
        elif self.popup_kind == POPUP_QUICK_DEF:
            self._draw_quick_def_popup(c, pw, ph)
        elif self.popup_kind == POPUP_BREAKPOINTS:
            self._draw_breakpoints(c, pw, ph)
        elif self.popup_kind == POPUP_RUN_CONFIG:
            self._draw_run_config_popup(c, pw, ph)
        elif self.popup_kind == POPUP_NOTIFICATIONS:
            self._draw_notifications_popup(c, pw, ph)
        elif self.popup_kind == POPUP_UPDATE:
            self._draw_update_dialog(c, pw, ph)
        host.frame_end(1)
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    def _settings_sync_cat_for_search(mut self) -> None:
        var q = str_strip(self.settings_search).lower()
        if q.byte_length() == 0:
            return
        var labels = settings_pages()
        if self.settings_cat >= 0 and self.settings_cat < len(labels):
            if self._settings_cat_matches(labels[self.settings_cat], self.settings_cat, q):
                return
        for ci in range(len(labels)):
            if self._settings_cat_matches(labels[ci], ci, q):
                self.settings_cat = ci
                if ci == 1:
                    self.keymap_scroll = 0
                elif ci == 3:
                    self._filter_fonts(True)
                elif ci == 4:
                    self.plugin_scroll = 0
                return

    def _settings_cat_matches(self, label: String, cat_id: Int, q: String) -> Bool:
        if q.byte_length() == 0:
            return True
        var terms = label + " " + self.translations.get(label, label)
        if cat_id == 0:
            terms += " appearance theme accent color language menu bar breadcrumbs ui внешний вид тема акцент цвет язык меню путь"
        elif cat_id == 1:
            terms += " keymap shortcuts hotkeys keys сочетания клавиш горячие"
        elif cat_id == 2:
            terms += " general editor minimap split breadcrumbs smart keys wrap whitespace indent guides code vision tab общий редактор мини-карта разделение перенос пробелы отступы"
        elif cat_id == 3:
            terms += " font size family preview шрифт размер предпросмотр"
        elif cat_id == 4:
            terms += " plugins marketplace installed extensions плагины каталог установленные"
        elif cat_id == 5:
            terms += " interpreter sdk mojo build debug release output compiler json интерпретатор сборка вывод ошибки компилятор"
        elif cat_id == 6:
            terms += " terminal shell powershell cmd conpty терминал оболочка"
        elif cat_id == 7:
            terms += " git version control vcs branch commit контроль версий ветка"
        elif cat_id == 8:
            terms += " live templates snippets postfix completion abbr шаблоны кода сниппеты постфикс"
        elif cat_id == 9:
            terms += " updates auto check release channel eap github upgrade обновления автообновление канал проверка версия"
        return str_find(terms.lower(), q) >= 0

    def _draw_settings_tree_row(
        mut self,
        c: Canvas,
        y: Int,
        nav_w: Int,
        label: String,
        cat_id: Int,
        indent: Int,
        is_group: Bool,
        count: Int = 0,
        group_id: Int = -1,
        expanded: Bool = True,
    ) -> Int:
        var th = self.theme.copy()
        var q = str_strip(self.settings_search).lower()
        var title = self._tr(label)
        if count > 0:
            title += " (" + String(count) + ")"
        if q.byte_length() > 0 and not is_group:
            if not self._settings_cat_matches(label, cat_id, q):
                return y
        var row_h = 26
        var sel = (not is_group) and (self.settings_cat == cat_id)
        # Uniform PyCharm hierarchy aligned with the Search box (x=10 .. nav_w-10):
        #   - Chevron center & child tree guide both sit on the exact vertical axis x = 20
        #   - ALL Level-0 rows (groups AND standalone pages Keymap / Plugins) share text_x = 30, weight = 600, color = th.text
        #   - ALL Level-1 child rows share text_x = 42 with a subtle vertical guide line at x = 20
        var text_x = 30 + indent * 12
        var pill_x = 10
        var pill_w = nav_w - 20
        var hov = self.popup_hot == len(self.popup_hits)
        if not is_group:
            if sel:
                c.rect(pill_x, y, pill_w, row_h, th.active, 5)
                c.rect(pill_x, y + 5, 3, row_h - 10, th.accent, 1)
            elif hov:
                c.rect(pill_x, y, pill_w, row_h, th.hover, 5)
            if indent > 0:
                c.line(20, y, 20, y + row_h, with_alpha(th.border, 150), 1)
            var is_top = indent == 0
            var weight = 600 if (sel or is_top) else 400
            var col = th.text if (sel or is_top) else th.text_soft
            c.text(title, text_x, y, max(20, pill_x + pill_w - text_x - 8), row_h, 12.0, weight, col, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(pill_x, y, pill_w, row_h, A_SET_CAT, cat_id))
        else:
            if hov:
                c.rect(pill_x, y, pill_w, row_h, th.hover, 5)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN if expanded else icons.ICON_CHEV_RIGHT, 20, y + row_h // 2, 8, th.text_soft if hov else th.text_dim)
            c.text(title, text_x, y, max(20, pill_x + pill_w - text_x - 8), row_h, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
            if group_id >= 0:
                self.popup_hits.append(Hit(pill_x, y, pill_w, row_h, A_SET_GROUP_TOGGLE, group_id))
        return y + row_h

    def _draw_font_settings(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var list_w = max(200, w - 164)
        var sx = x + list_w + 16
        var sw_col = max(136, w - list_w - 16)
        var field_w = max(90, list_w - 64)
        var has_q = self.font_search.byte_length() > 0
        self._field(
            c,
            x,
            y,
            field_w,
            28,
            A_DLG_FIELD_FONT,
            self.font_search.copy(),
            2,
            self._tr("Search fonts"),
            30 if has_q else 9,
        )
        if has_q:
            self._pbtn(c, x + field_w - 25, y + 3, 22, 22, A_FONT_CLEAR, 0, "×", 0, False)
        self._pbtn(c, x + list_w - 58, y, 27, 28, A_FONT_SCROLL, -6, "↑", 0, False)
        self._pbtn(c, x + list_w - 27, y, 27, 28, A_FONT_SCROLL, 6, "↓", 0, False)

        var vis_rows = 6
        var row_h = 26
        var list_h = vis_rows * row_h + 8
        c.rect(x, y + 34, list_w, list_h, th.editor_bg, 6)
        c.outline(x, y + 34, list_w, list_h, th.border, 6)
        var total = len(self.font_matches)
        var has_sb = total > vis_rows
        self.font_scroll = clamp_int(self.font_scroll, 0, max(0, total - vis_rows))
        if total == 0:
            c.text(self._tr("No matching fonts"), x + 8, y + 34, list_w - 16, list_h, 12.0, 400, th.text_dim, CENTER | VCENTER)
        var item_w = list_w - (16 if has_sb else 8)
        for i in range(self.font_scroll, min(total, self.font_scroll + vis_rows)):
            var idx = self.font_matches[i]
            var name = self.font_names[idx]
            var ry = y + 38 + (i - self.font_scroll) * row_h
            var selected = name == self.edit_font
            if selected or self.popup_hot == len(self.popup_hits):
                c.rect(x + 4, ry, item_w, row_h - 1, th.accent_tint if selected else th.hover, 4)
            c.text(name, x + 12, ry, max(40, item_w - 30), row_h - 1, 12.0, 600 if selected else 400, th.accent if selected else th.text, LEFT | VCENTER | ELLIPSIS)
            if selected:
                c.text("✓", x + 4 + item_w - 22, ry, 18, row_h - 1, 12.0, 600, th.accent, CENTER | VCENTER)
            self.popup_hits.append(Hit(x + 4, ry, item_w, row_h - 1, A_FONT_PICK, idx))
        if has_sb:
            var track_h = list_h - 8
            var thumb = max(18, track_h * vis_rows // total)
            var ty_sb = y + 38 + (track_h - thumb) * self.font_scroll // max(1, total - vis_rows)
            c.rect(x + list_w - 7, ty_sb, 3, thumb, with_alpha(th.text_dim, 150), 2)

        c.text(self._tr("Size"), sx, y, sw_col, 24, 12.0, 600, th.text_soft, LEFT | VCENTER)
        self._pbtn(c, sx, y + 34, 34, 30, A_DLG_FONT_MINUS, 0, "−", 0, False)
        c.text(String(self.edit_size) + " px", sx + 36, y + 34, max(48, sw_col - 72), 30, 13.0, 600, th.text, CENTER | VCENTER)
        self._pbtn(c, sx + sw_col - 34, y + 34, 34, 30, A_DLG_FONT_PLUS, 0, "+", 0, False)
        var preset_w = (sw_col - 9) // 4
        for k in range(4):
            var value = 12 + k * 2
            self._pbtn(c, sx + (preset_w + 3) * k, y + 76, preset_w, 26, A_FONT_SIZE, value, String(value), 0, self.edit_size == value)
        self._pbtn(c, sx, y + 116, sw_col, 28, A_DLG_FONT_RESET, 0, self._tr("Default"), 0, False)

        var prev_lbl_y = y + 34 + list_h + 12
        c.text(self._tr("Live Preview"), x, prev_lbl_y, 160, 22, 11.5, 600, th.text_soft, LEFT | VCENTER)
        c.text(self.edit_font, x + 164, prev_lbl_y, max(40, w - 164), 22, 12.0, 500, th.accent, RIGHT | VCENTER | ELLIPSIS)
        var py = prev_lbl_y + 26
        var height = max(72, h - (py - y) - 10)
        c.rect(x, py, w, height, th.editor_bg, 7)
        c.outline(x, py, w, height, th.border, 7)
        host.preview_font(self.edit_font)
        var size = Float32(self.edit_size)
        var lh = self.edit_size + 9
        var gutter_w = max(26, c.text_w("10", max(Float32(9.0), size - Float32(1.0)), 400, FONT_PREVIEW) + 10)
        var code_x = x + gutter_w + 14
        var code_w = max(40, w - gutter_w - 22)
        c.line(x + gutter_w + 6, py + 6, x + gutter_w + 6, py + height - 6, th.border_soft)
        var sample = List[String]()
        sample.append("def main():")
        sample.append('    print("Привет, Mojo!")' if self.settings.russian else '    print("Hello, Mojo!")')
        sample.append("    # 0O  1Il  []  {}  ->")
        sample.append("    var count: Int = 42")
        c.clip(x + 2, py + 2, w - 4, height - 4)
        for i in range(len(sample)):
            var ly = py + 8 + i * lh
            if ly + lh > py + height - 2:
                break
            c.text(String(i + 1), x + 4, ly, gutter_w - 4, lh, max(Float32(9.0), size - Float32(1.0)), 400, th.gutter_fg, RIGHT | VCENTER, FONT_PREVIEW)
            self._draw_colored_sig(c, sample[i], code_x, ly, code_w, lh, size, FONT_PREVIEW)
        c.unclip()

    def _keymap_profile(mut self, exporting: Bool):
        var buf = List[Byte](length=4096, fill=0)
        var folder = host.fs_config_dir()
        host.popup_hide()
        if exporting:
            var path = host.dialog_save_file(self._tr("Export Keymap"), folder, "moJoJo-keymap.cfg", buf)
            if path.byte_length() > 0:
                if path_eq(path, join(folder, "keymap.cfg")):
                    self.key_error = self._tr("Choose a different export file")
                elif not host.fs_write(path, self.key_draft.serialize()):
                    self.key_error = self._tr("Could not save shortcuts")
        else:
            var path = host.dialog_open_file(self._tr("Import Keymap"), folder, buf)
            if path.byte_length() > 0:
                if host.fs_size(path) > 16384 or not self.key_draft.restore(host.fs_read(path)):
                    self.key_error = self._tr("Invalid shortcut profile")
                else:
                    self.key_filter = ""
                    self.key_exact = 0
                    self.key_row = 0
                    self.keymap_scroll = 0
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.dirty = True

    def _keymap_action(mut self, action: Int, arg: Int):
        self.key_error = ""
        self.field_focus = 0
        if action == A_KEY_IMPORT or action == A_KEY_EXPORT:
            self.key_capture = False
            self._keymap_profile(action == A_KEY_EXPORT)
        elif action == A_KEY_LOOKUP:
            self.field_focus = 6
            self.key_capture = False
        elif action == A_KEY_FILTER:
            self.field_focus = 5
            self.key_capture = False
        elif action == A_KEY_RESET_ALL:
            self.key_draft = Keymap()
            self.key_capture = False
        elif action == A_KEY_CANCEL:
            self.key_capture = False
        elif len(self.key_rows) > 0:
            if action == A_KEY_ROW:
                self.key_row = clamp_int(arg, 0, len(self.key_rows) - 1)
            var idx = self.key_rows[self.key_row]
            if self.key_exact > 0 and (action == A_KEY_CLEAR or action == A_KEY_RESET or action == A_KEY_ACCEPT):
                self.key_filter = self.key_draft.items[idx].label
                self.key_exact = 0
            if action == A_KEY_ROW or action == A_KEY_EDIT:
                self.key_pending = 0
                self.key_capture = True
            elif action == A_KEY_CLEAR:
                _ = self.key_draft.assign(idx, 0)
                self.key_capture = False
            elif action == A_KEY_RESET:
                var base = self.key_draft.items[idx].base
                self.key_capture = not self.key_draft.assign(idx, base)
                self.key_pending = base
            elif action == A_KEY_ACCEPT and self.key_pending > 0:
                self.key_capture = not self.key_draft.assign(idx, self.key_pending, True)
        self.draw_popup()

    def _keymap_key(mut self, vk: Int, mods: Int) -> Bool:
        if self.field_focus == 6:
            if vk == host.VK_ESCAPE and mods == 0:
                self.field_focus = 5
            elif vk == host.VK_SHIFT or vk == host.VK_CONTROL or vk == 18 or vk >= 256:
                return True
            else:
                self.key_exact = chord(vk, mods)
                self.key_filter = key_label(self.key_exact)
                self.keymap_scroll = 0
                self.key_row = 0
                self.field_focus = 0
            self.draw_popup()
            return True
        if self.key_capture:
            if vk == host.VK_SHIFT or vk == host.VK_CONTROL or vk == 18 or vk >= 256:
                return True
            if vk == host.VK_ESCAPE and mods == 0:
                self._keymap_action(A_KEY_CANCEL, 0)
            elif vk == host.VK_RETURN and mods == 0:
                self._keymap_action(A_KEY_ACCEPT, 0)
            elif vk == host.VK_BACK or vk == host.VK_DELETE:
                self._keymap_action(A_KEY_CLEAR, 0)
            else:
                var code = chord(vk, mods)
                self.key_pending = code if allowed_key(code) else -1
                self.draw_popup()
            return True
        if self.field_focus == 4:
            return False
        if mods == (host.MOD_CTRL | host.MOD_SHIFT) and vk == 70:
            self._keymap_action(A_KEY_LOOKUP, 0)
        elif vk == host.VK_RETURN and (self.field_focus == 5 or self.key_exact > 0) and mods == 0:
            self._keymap_action(A_KEY_EDIT, 0)
        elif vk == host.VK_DELETE:
            self._keymap_action(A_KEY_CLEAR, 0)
        elif mods == host.MOD_CTRL and vk == 70:
            self._keymap_action(A_KEY_FILTER, 0)
        elif vk == host.VK_UP or vk == host.VK_DOWN or vk == host.VK_PRIOR or vk == host.VK_NEXT:
            var step = 1 if vk == host.VK_DOWN else (-1 if vk == host.VK_UP else (6 if vk == host.VK_NEXT else -6))
            self.field_focus = 5
            self.key_row = clamp_int(self.key_row + step, 0, max(0, len(self.key_rows) - 1))
            var vis = max(1, (self.popup_h - 223) // 26)
            self.keymap_scroll = clamp_int(self.keymap_scroll, self.key_row - vis + 1, self.key_row)
            self.draw_popup()
        elif self.field_focus == 5 and (vk == host.VK_BACK or (mods == host.MOD_CTRL and (vk == 65 or vk == 86 or vk == 67))):
            if vk == 67:
                host.clipboard_set(self.key_filter)
                return True
            self.key_exact = 0
            if vk == host.VK_BACK:
                self.key_filter = utf8_pop(self.key_filter)
            elif vk == 65:
                self.key_filter = ""
            else:
                self.key_filter += _clipboard_single_line()
            self.keymap_scroll = 0
            self.key_row = 0
            self.draw_popup()
        else:
            return False
        return True

    def _draw_keymap(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int):
        var th = self.theme.copy()
        var q = str_strip(self.key_filter).lower()
        self.key_rows = List[Int]()
        for i in range(len(self.key_draft.items)):
            var item = self.key_draft.items[i].copy()
            if self.key_exact > 0:
                if item.key != self.key_exact:
                    continue
            elif q.byte_length() > 0:
                var terms = item.label + " " + self.translations.get(item.label, "") + " " + key_label(item.key) + " " + key_label(item.base)
                if str_find(terms.lower(), q) < 0:
                    continue
            self.key_rows.append(i)
        var n = len(self.key_rows)
        var vis = max(1, (h - 78) // 26)
        self.keymap_scroll = clamp_int(self.keymap_scroll, 0, max(0, n - vis))
        self.key_row = clamp_int(self.key_row, self.keymap_scroll, max(0, min(n, self.keymap_scroll + vis) - 1))
        if self.field_focus == 6:
            c.rect(x, y, w - 86, 28, th.editor_bg, 5)
            c.outline(x, y, w - 86, 28, th.accent, 5)
            c.text(self._tr("Press a shortcut to find its action"), x + 9, y, w - 104, 28, 12.0, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, x + w - 80, y, 80, 28, A_KEY_CANCEL, 0, self._tr("Cancel"), 0, False)
        elif self.key_capture and n > 0:
            var idx = self.key_rows[self.key_row]
            var pending = self.key_pending
            var other = self.key_draft.owner(pending)
            var conflict = other >= 0 and other != idx
            var prompt = self._tr("Press a shortcut")
            if pending > 0:
                prompt = key_label(pending)
            elif pending < 0:
                prompt = self._tr("Reserved or unsupported shortcut")
            c.rect(x, y, w - 200, 28, th.editor_bg, 5)
            c.outline(x, y, w - 200, 28, th.accent, 5)
            c.text(prompt, x + 8, y, w - 216, 28, 12.0, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            if pending > 0:
                self._pbtn(c, x + w - 194, y, 108, 28, A_KEY_ACCEPT, Int(conflict), self._tr("Reassign") if conflict else self._tr("Assign"), 1, False)
            self._pbtn(c, x + w - 80, y, 80, 28, A_KEY_CANCEL, 0, self._tr("Cancel"), 0, False)
            var msg = self._tr("Enter to assign, Esc to cancel")
            if conflict:
                msg = self._tr("Currently assigned to ") + self._tr(self.key_draft.items[other].label)
            c.text(msg, x, y + 32, w, 26, 12.0, 400, th.warning if conflict else th.text_soft, LEFT | VCENTER | ELLIPSIS)
        else:
            self._pbtn(c, x + w - 170, y - 40, 82, 25, A_KEY_IMPORT, 0, self._tr("Import"), 0, False)
            self._pbtn(c, x + w - 82, y - 40, 82, 25, A_KEY_EXPORT, 0, self._tr("Export"), 0, False)
            self._pbtn(c, x + w - 228, y, 104, 28, A_KEY_LOOKUP, 0, self._tr("By Shortcut"), 0, False)
            self._field(c, x, y, w - 234, 28, A_KEY_FILTER, self.key_filter.copy(), 5, self._tr("Find action or shortcut"))
            self._pbtn(c, x + w - 112, y, 112, 28, A_KEY_RESET_ALL, 0, self._tr("Reset All"), 0, False)
            if n > 0:
                self._pbtn(c, x, y + 36, 96, 25, A_KEY_EDIT, 0, self._tr("Edit Shortcut"), 0, False)
                self._pbtn(c, x + 102, y + 36, 84, 25, A_KEY_CLEAR, 0, self._tr("Remove"), 0, False)
                self._pbtn(c, x + 192, y + 36, 88, 25, A_KEY_RESET, 0, self._tr("Reset"), 0, False)
                c.text(String(n), x + 284, y + 36, w - 294, 25, 11.0, 400, th.text_dim, RIGHT | VCENTER)
            else:
                c.text(self._tr("No matching shortcuts"), x, y + 38, w, 24, 12.0, 400, th.text_dim, CENTER | VCENTER)
        if self.key_error.byte_length() > 0:
            c.rect(x, y, w - 234, 28, th.panel, 5)
            c.text(self.key_error, x + 4, y, w - 242, 28, 11.5, 400, th.error, LEFT | VCENTER | ELLIPSIS)
        var top = y + 70
        var rw = w - 9
        for r in range(self.keymap_scroll, min(n, self.keymap_scroll + vis)):
            var row_y = top + (r - self.keymap_scroll) * 26
            var b = self.key_draft.items[self.key_rows[r]].copy()
            var changed = b.key != b.base
            if self.key_row == r:
                c.rect(x, row_y, rw, 25, th.accent_tint, 4)
            elif self.popup_hot == len(self.popup_hits):
                c.rect(x, row_y, rw, 25, th.hover, 4)
            elif r % 2 == 0:
                c.rect(x, row_y, rw, 25, with_alpha(th.bg, 110), 4)
            var keys = key_label(b.key) if b.key != 0 else self._tr("Unassigned")
            var kw = c.text_w(keys, 11.0, 500, FONT_MONO) + 16
            var kx = x + rw - kw - 6
            if changed:
                c.rect(x, row_y + 4, 3, 17, th.accent, 1)
            c.text(self._tr(b.label), x + 9, row_y, rw - kw - 22, 25, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            c.rect(kx, row_y + 3, kw, 19, th.surface, 4)
            c.outline(kx, row_y + 3, kw, 19, th.accent if changed else th.border, 4)
            c.text(keys, kx, row_y + 3, kw, 19, 11.0, 500, th.accent if changed else th.text_soft, CENTER | VCENTER, FONT_MONO)
            self.popup_hits.append(Hit(x, row_y, rw, 25, A_KEY_ROW, r))
        if n > vis:
            var track = 26 * vis
            var thumb = max(22, track * vis // n)
            c.rect(x + w - 4, top + (track - thumb) * self.keymap_scroll // (n - vis), 3, thumb, with_alpha(th.text_dim, 150), 2)

    def _draw_settings(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        # Exact PyCharm 2025 Settings Dialog (searchable tree + breadcrumb + Plugins Marketplace!)
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        var hdr_h = 38
        var foot_h = 50
        var nav_w = 232
        # Top window title bar
        c.rect(1, 1, pw - 2, hdr_h, th.bg, 9)
        c.rect(1, hdr_h - 8, pw - 2, 9, th.bg, 0)
        c.line(1, hdr_h, pw - 1, hdr_h, th.border)
        c.text(self._tr("Settings"), 16, 1, 180, hdr_h, 13.5, 600, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 34, 7, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 22, 19, 11, th.text if hovx else th.text_soft)
        self.popup_hits.append(Hit(pw - 34, 7, 24, 24, A_DLG_CANCEL, 0))

        var ru_w = max(80, c.text_w("Русский", 12.0, 600) + 24)
        var en_w = max(80, c.text_w("English", 12.0, 600) + 24)
        var ru_x = pw - 44 - ru_w
        var en_x = ru_x - 6 - en_w
        var lang_lbl = self._tr("Interface language")
        var lang_w = min(en_x - 196, c.text_w(lang_lbl, 12.0, 400) + 8)
        if lang_w > 40:
            c.text(lang_lbl, en_x - 10 - lang_w, 1, lang_w, hdr_h, 12.0, 400, th.text_soft, RIGHT | VCENTER | ELLIPSIS)
        self._pbtn(c, en_x, 7, en_w, 25, A_UI_LANGUAGE, 0, "English", 0, not self.settings.russian)
        self._pbtn(c, ru_x, 7, ru_w, 25, A_UI_LANGUAGE, 1, "Русский", 0, self.settings.russian)

        # Left navigation rail (PyCharm searchable tree)
        var body_y = hdr_h + 1
        var body_h = ph - hdr_h - foot_h - 1
        c.rect(1, body_y, nav_w - 1, body_h, th.bg, 0)
        c.line(nav_w, body_y, nav_w, body_y + body_h, th.border)

        # PyCharm Search Settings box
        var sx = 10
        var sy = body_y + 10
        var sw = nav_w - 20
        var s_foc = self.field_focus == 4
        var has_sq = self.settings_search.byte_length() > 0
        var sq_rpad = 30 if has_sq else 10
        c.rect(sx, sy, sw, 28, th.editor_bg, 6)
        c.outline(sx, sy, sw, 28, th.accent if s_foc else th.border, 6)
        icons.draw_icon(c, icons.ICON_SEARCH, sx + 13, sy + 14, 12, th.text_dim)
        if not has_sq:
            c.text(self._tr("Search settings..."), sx + 26, sy, sw - 36, 28, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(self.settings_search, sx + 26, sy, max(20, sw - 26 - sq_rpad), 28, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if s_foc and (self.frame_no // 30) % 2 == 0:
            var cx = min(sx + sw - sq_rpad, sx + 26 + c.text_w(self.settings_search, 12.0, 400) + 1)
            c.rect(cx, sy + 6, 2, 16, th.accent, 1)
        self.popup_hits.append(Hit(sx, sy, sw - (26 if has_sq else 0), 28, A_SET_SEARCH, 0))
        if has_sq:
            self._pbtn(c, sx + sw - 25, sy + 3, 22, 22, A_SET_SEARCH_CLEAR, 0, "×", 0, False)

        # Count installed plugins for badge
        var inst_cnt = 0
        for pi in range(len(self.plugins)):
            if self.plugins[pi].installed:
                inst_cnt += 1

        var q = str_strip(self.settings_search).lower()
        var proj_lbl = self._tr("Project: ") + (self.project.name() if self.project.root.byte_length() > 0 else "moJoJo")
        var ty = sy + 38
        var ty_start = ty

        var m_app = self._settings_cat_matches("Appearance", 0, q)
        var m_upd = self._settings_cat_matches("Updates", 9, q)
        if q.byte_length() == 0 or m_app or m_upd or str_find(("Appearance & Behavior " + self._tr("Appearance & Behavior")).lower(), q) >= 0:
            var exp0 = q.byte_length() > 0 or (self.settings_groups_mask & 1) != 0
            ty = self._draw_settings_tree_row(c, ty, nav_w, "Appearance & Behavior", -1, 0, True, 0, 0, exp0)
            if exp0:
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Appearance", 0, 1, False)
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Updates", 9, 1, False)

        ty = self._draw_settings_tree_row(c, ty, nav_w, "Keymap", 1, 0, False)

        var m_gen = self._settings_cat_matches("General", 2, q)
        var m_fnt = self._settings_cat_matches("Font", 3, q)
        var m_tpl = self._settings_cat_matches("Live Templates", 8, q)
        if q.byte_length() == 0 or m_gen or m_fnt or m_tpl or str_find(("Editor " + self._tr("Editor")).lower(), q) >= 0:
            var exp1 = q.byte_length() > 0 or (self.settings_groups_mask & 2) != 0
            ty = self._draw_settings_tree_row(c, ty, nav_w, "Editor", -1, 0, True, 0, 1, exp1)
            if exp1:
                ty = self._draw_settings_tree_row(c, ty, nav_w, "General", 2, 1, False)
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Font", 3, 1, False)
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Live Templates", 8, 1, False)

        ty = self._draw_settings_tree_row(c, ty, nav_w, "Plugins", 4, 0, False, inst_cnt)

        var m_sdk = self._settings_cat_matches("Mojo Interpreter", 5, q)
        if q.byte_length() == 0 or m_sdk or str_find(proj_lbl.lower(), q) >= 0:
            var exp2 = q.byte_length() > 0 or (self.settings_groups_mask & 4) != 0
            ty = self._draw_settings_tree_row(c, ty, nav_w, proj_lbl, -1, 0, True, 0, 2, exp2)
            if exp2:
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Mojo Interpreter", 5, 1, False)

        var m_trm = self._settings_cat_matches("Terminal", 6, q)
        if q.byte_length() == 0 or m_trm or str_find(("Tools " + self._tr("Tools")).lower(), q) >= 0:
            var exp3 = q.byte_length() > 0 or (self.settings_groups_mask & 8) != 0
            ty = self._draw_settings_tree_row(c, ty, nav_w, "Tools", -1, 0, True, 0, 3, exp3)
            if exp3:
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Terminal", 6, 1, False)

        var m_git = self._settings_cat_matches("Git", 7, q)
        if q.byte_length() == 0 or m_git or str_find(("Version Control " + self._tr("Version Control")).lower(), q) >= 0:
            var exp4 = q.byte_length() > 0 or (self.settings_groups_mask & 16) != 0
            ty = self._draw_settings_tree_row(c, ty, nav_w, "Version Control", -1, 0, True, 0, 4, exp4)
            if exp4:
                ty = self._draw_settings_tree_row(c, ty, nav_w, "Git", 7, 1, False)

        if ty == ty_start:
            c.text(self._tr("No matching settings"), 14, ty + 12, nav_w - 28, 24, 12.0, 400, th.text_dim, CENTER | VCENTER | ELLIPSIS)

        # Right pane breadcrumb header (PyCharm style: Group > Page)
        var rx = nav_w + 22
        var rw = pw - rx - 22
        var crumb = self._tr("Appearance & Behavior  ›  Appearance")
        if self.settings_cat == 1:
            crumb = self._tr("Keymap")
        elif self.settings_cat == 2:
            crumb = self._tr("Editor  ›  General")
        elif self.settings_cat == 3:
            crumb = self._tr("Editor  ›  Font")
        elif self.settings_cat == 4:
            crumb = self._tr("Plugins")
        elif self.settings_cat == 5:
            crumb = proj_lbl + self._tr("  ›  Mojo Interpreter")
        elif self.settings_cat == 6:
            crumb = self._tr("Tools  ›  Terminal")
        elif self.settings_cat == 7:
            crumb = self._tr("Version Control  ›  Git")
        elif self.settings_cat == 8:
            crumb = self._tr("Editor  ›  Live Templates")
        elif self.settings_cat == 9:
            crumb = self._tr("Appearance & Behavior  ›  Updates")
        c.text(crumb, rx, body_y + 8, rw - (178 if self.settings_cat == 1 else 0), 26, 13.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        c.line(rx, body_y + 38, pw - 22, body_y + 38, th.border_soft)
        var cy0 = body_y + 48

        if self.settings_cat == 0:
            # Appearance & Behavior > Appearance
            c.text(self._tr("Theme"), rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var cols = 3
            var gap = 8
            var bw = max(110, (rw - gap * (cols - 1)) // cols)
            var tty = cy0 + 24
            for ti in range(theme_count()):
                var col_i = ti % cols
                var row_i = ti // cols
                var tx = rx + col_i * (bw + gap)
                var ty_btn = cy0 + 24 + row_i * 32
                tty = ty_btn
                self._pbtn(c, tx, ty_btn, bw, 26, A_DLG_THEME_NEXT, ti, theme_name(ti), 0, self.settings.theme == ti)
            var ay = tty + 40
            c.text(self._tr("Accent Color (RRGGBB)"), rx, ay, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var asy = ay + 24
            for pi in range(5):
                var px = rx + pi * 30
                var pc = parse_hex_color(_accent_preset_hex(pi))
                c.rect(px, asy + 3, 22, 22, pc, 6)
                c.outline(px, asy + 3, 22, 22, th.text if th.accent == pc else th.border, 6)
                self.popup_hits.append(Hit(px, asy + 3, 22, 22, A_ACCENT_PRESET, pi))
            var app_lbl = self._tr("Apply")
            var rst_lbl = self._tr("Reset")
            var app_w = max(84, c.text_w(app_lbl, 12.0, 500) + 26)
            var rst_w = max(78, c.text_w(rst_lbl, 12.0, 500) + 26)
            var fx_acc = rx + 158
            var fw_acc = max(92, rw - 158 - app_w - rst_w - 16)
            self._field(
                c,
                fx_acc,
                asy,
                fw_acc,
                28,
                A_DLG_ACCENT_FIELD,
                self.edit_accent.copy(),
                3,
                self._tr("Hex color, e.g. 3574F0"),
            )
            self._pbtn(c, fx_acc + fw_acc + 8, asy, app_w, 28, A_DLG_ACCENT_APPLY, 0, app_lbl, 0, False)
            self._pbtn(c, fx_acc + fw_acc + 8 + app_w + 8, asy, rst_w, 28, A_DLG_ACCENT_RESET, 0, rst_lbl, 0, False)

            var uy = asy + 44
            c.line(rx, uy - 10, rx + rw, uy - 10, th.border_soft)
            c.text(self._tr("UI Options"), rx, uy, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var shown_lbl = self._tr("Shown")
            var hidden_lbl = self._tr("Hidden")
            var tog_w = max(106, max(c.text_w(shown_lbl, 12.0, 600), c.text_w(hidden_lbl, 12.0, 600)) + 28)
            var tog_x = rx + rw - tog_w
            var lbl_w = max(120, rw - tog_w - 16)
            c.text(self._tr("Main Menu Bar (File, Edit, View, ...)"), rx, uy + 28, lbl_w, 28, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, uy + 28, tog_w, 28, A_TOGGLE_MENU_BAR, 0, shown_lbl if self.menu_strip_open else hidden_lbl, 0, self.menu_strip_open)
            c.text(self._tr("Status Bar Breadcrumbs"), rx, uy + 64, lbl_w, 28, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, uy + 64, tog_w, 28, A_TOGGLE_BREADCRUMB, 0, shown_lbl if self.settings.breadcrumbs else hidden_lbl, 0, self.settings.breadcrumbs)

        elif self.settings_cat == 1:
            self._draw_keymap(c, rx, cy0, rw, ph - foot_h - cy0 - 8)

        elif self.settings_cat == 2:
            # Editor > General (All 8 PyCharm editor toggles!)
            c.text(self._tr("Editor Display & Formatting"), rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var en_lbl = self._tr("Enabled")
            var dis_lbl = self._tr("Disabled")
            var sp_lbl = String(self.settings.tab_width) + self._tr(" spaces")
            var tog_w = max(112, max(max(c.text_w(en_lbl, 11.5, 600), c.text_w(dis_lbl, 11.5, 600)), c.text_w(sp_lbl, 11.5, 600)) + 26)
            var tog_x = rx + rw - tog_w
            var lbl_w = max(120, rw - tog_w - 14)
            var gy = cy0 + 24
            var gstep = 31
            c.text(self._tr("Soft-Wrap Long Lines"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_WRAP, 0, en_lbl if self.settings.soft_wrap else dis_lbl, 0, self.settings.soft_wrap)
            gy += gstep
            c.text(self._tr("Show Whitespaces"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_WS, 0, en_lbl if self.settings.show_whitespaces else dis_lbl, 0, self.settings.show_whitespaces)
            gy += gstep
            c.text(self._tr("Show Indent Guides"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_GUIDES, 0, en_lbl if self.settings.show_indent_guides else dis_lbl, 0, self.settings.show_indent_guides)
            gy += gstep
            c.text(self._tr("Show Code Vision Usage Hints"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_CODE_VISION, 0, en_lbl if self.settings.code_vision else dis_lbl, 0, self.settings.code_vision)
            gy += gstep
            c.text(self._tr("Indent Size (Spaces per Tab)"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TAB_WIDTH_TOGGLE, 0, sp_lbl, 0, True)
            gy += gstep + 4
            c.line(rx, gy - 3, rx + rw, gy - 3, th.border_soft)
            gy += 4
            c.text(self._tr("Show Editor Minimap"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_MINIMAP, 0, en_lbl if self.minimap_on else dis_lbl, 0, self.minimap_on)
            gy += gstep
            c.text(self._tr("Show Breadcrumbs in Status Bar"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_BREADCRUMB, 0, en_lbl if self.settings.breadcrumbs else dis_lbl, 0, self.settings.breadcrumbs)
            gy += gstep
            c.text(self._tr("Split Editor Vertically"), rx, gy, lbl_w, 25, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, gy, tog_w, 25, A_TOGGLE_SPLIT, 0, en_lbl if self.split_on else dis_lbl, 0, self.split_on)
            gy += gstep + 8
            var b_max_y = ph - foot_h - 10
            if gy + 36 < b_max_y:
                c.line(rx, gy - 4, rx + rw, gy - 4, th.border_soft)
                c.text(self._tr("Smart Keys: auto-indent, quote/bracket pairing, Tab Live Templates, and Postfix (.print, .if, .for, .not, .var)."), rx, gy + 4, rw - 6, max(24, b_max_y - gy - 4), 11.0, 400, th.text_dim, LEFT | WRAP)

        elif self.settings_cat == 3:
            self._draw_font_settings(c, rx, cy0, rw, ph - foot_h - cy0)
        elif self.settings_cat == 4:
            # Plugins (Exact PyCharm Marketplace | Installed split manager with scrolling & full i18n!)
            var tab_y = cy0 - 2
            var mkt_lbl = self._tr("Marketplace")
            var inst_tab_lbl = self._tr("Installed (") + String(inst_cnt) + ")"
            var rel_lbl = self._tr("Reload")
            var dir_lbl = self._tr("Open Folder")
            var mkt_w = max(92, c.text_w(mkt_lbl, 12.0, 600) + 24)
            var inst_w = max(106, c.text_w(inst_tab_lbl, 12.0, 600) + 24)
            var rel_w = max(76, c.text_w(rel_lbl, 12.0, 500) + 24)
            var dir_w = max(98, c.text_w(dir_lbl, 12.0, 500) + 24)
            self._pbtn(c, rx, tab_y, mkt_w, 28, A_PLUG_TAB, 0, mkt_lbl, 0, self.plugin_tab == 0)
            self._pbtn(c, rx + mkt_w + 6, tab_y, inst_w, 28, A_PLUG_TAB, 1, inst_tab_lbl, 0, self.plugin_tab == 1)
            self._pbtn(c, rx + rw - dir_w, tab_y, dir_w, 28, A_PLUG_OPEN_DIR, 0, dir_lbl, 0, False)
            self._pbtn(c, rx + rw - dir_w - 6 - rel_w, tab_y, rel_w, 28, A_PLUG_RELOAD, 0, rel_lbl, 0, False)

            var split_y = tab_y + 38
            var split_h = max(120, ph - foot_h - split_y - 12)
            var list_w = 200
            c.rect(rx, split_y, list_w, split_h, th.bg, 7)
            c.outline(rx, split_y, list_w, split_h, th.border, 7)

            # Build filtered plugin indices (match both English & translated strings)
            var idxs = List[Int]()
            var ql = str_strip(self.settings_search).lower()
            for k in range(len(self.plugins)):
                var pl = self.plugins[k].copy()
                if self.plugin_tab == 1 and not pl.installed:
                    continue
                if ql.byte_length() > 0:
                    var cat_t = self._tr(pl.category)
                    var desc_t = self._tr(pl.description)
                    if (
                        str_find(pl.name.lower(), ql) < 0
                        and str_find(pl.category.lower(), ql) < 0
                        and str_find(cat_t.lower(), ql) < 0
                        and str_find(pl.description.lower(), ql) < 0
                        and str_find(desc_t.lower(), ql) < 0
                    ):
                        continue
                idxs.append(k)

            if len(idxs) == 0:
                var msg = self._tr("No installed plugins yet.") if self.plugin_tab == 1 else self._tr("No matching plugins.")
                c.text(msg, rx + 12, split_y + 18, list_w - 24, 24, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                c.text(self._tr("Switch to Marketplace to install one."), rx + 12, split_y + 44, list_w - 24, 42, 11.0, 400, th.text_dim, LEFT | WRAP)
            else:
                self.plugin_sel = clamp_int(self.plugin_sel, 0, len(idxs) - 1)
                var row_h = 48
                var vis_p = max(1, (split_h - 8) // row_h)
                var has_psb = len(idxs) > vis_p
                self.plugin_scroll = clamp_int(self.plugin_scroll, 0, max(0, len(idxs) - vis_p))
                if self.plugin_sel < self.plugin_scroll:
                    self.plugin_scroll = self.plugin_sel
                elif self.plugin_sel >= self.plugin_scroll + vis_p:
                    self.plugin_scroll = self.plugin_sel - vis_p + 1
                var p_item_w = list_w - (14 if has_psb else 8)
                var ry = split_y + 4
                for li in range(self.plugin_scroll, min(len(idxs), self.plugin_scroll + vis_p)):
                    var pk = idxs[li]
                    var pl = self.plugins[pk].copy()
                    var is_sel = li == self.plugin_sel
                    var rhov = self.popup_hot == len(self.popup_hits)
                    if is_sel:
                        c.rect(rx + 4, ry, p_item_w, 46, th.active, 6)
                    elif rhov:
                        c.rect(rx + 4, ry, p_item_w, 46, th.hover, 6)
                    var ac = parse_hex_color(pl.accent_hex)
                    if ac == 0:
                        ac = th.accent
                    icons.project_badge(c, rx + 10, ry + 10, 26, project_initials(pl.name), ac, th.surface)
                    c.text(pl.name, rx + 42, ry + 5, max(40, p_item_w - 44), 18, 12.0, 600 if is_sel else 500, th.text, LEFT | VCENTER | ELLIPSIS)
                    var sub_lbl = self._tr(pl.category) + (self._tr("  •  Installed") if (pl.installed and pl.enabled) else (self._tr("  •  Disabled") if pl.installed else ""))
                    var sub_col = th.success if (pl.installed and pl.enabled) else (th.warning if pl.installed else (th.text_soft if is_sel else th.text_dim))
                    c.text(sub_lbl, rx + 42, ry + 24, max(40, p_item_w - 44), 16, 10.5, 400, sub_col, LEFT | VCENTER | ELLIPSIS)
                    self.popup_hits.append(Hit(rx + 4, ry, p_item_w, 46, A_PLUG_SELECT, li))
                    ry += row_h
                if has_psb:
                    var track_h = split_h - 10
                    var thumb_h = max(22, track_h * vis_p // len(idxs))
                    var thumb_y = split_y + 5 + (track_h - thumb_h) * self.plugin_scroll // max(1, len(idxs) - vis_p)
                    c.rect(rx + list_w - 7, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 150), 2)

                # Right plugin details card (PyCharm Marketplace detail view)
                var dx = rx + list_w + 12
                var dw = max(140, rw - list_w - 12)
                c.rect(dx, split_y, dw, split_h, th.bg, 7)
                c.outline(dx, split_y, dw, split_h, th.border, 7)
                var sel_k = idxs[self.plugin_sel]
                var sp = self.plugins[sel_k].copy()
                var sac = parse_hex_color(sp.accent_hex)
                if sac == 0:
                    sac = th.accent
                icons.project_badge(c, dx + 14, split_y + 14, 38, project_initials(sp.name), sac, th.surface)
                c.text(sp.name, dx + 62, split_y + 12, dw - 76, 22, 14.5, 700, th.text, LEFT | VCENTER | ELLIPSIS)
                c.text("v" + sp.version + "  •  " + self._tr(sp.author) + "  •  " + self._tr(sp.category), dx + 62, split_y + 34, dw - 72, 18, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

                # Action buttons row (Install / Disable / Enable / Run / Uninstall — dynamically sized!)
                var by = split_y + 62
                if not sp.installed:
                    var ilbl = self._tr("Install")
                    var iw = max(104, c.text_w(ilbl, 12.0, 500) + 28)
                    self._pbtn(c, dx + 14, by, iw, 28, A_PLUG_INSTALL, sel_k, ilbl, 1, False)
                else:
                    var tlbl = self._tr("Disable") if sp.enabled else self._tr("Enable")
                    var rlbl = self._tr("Run")
                    var ulbl = self._tr("Uninstall")
                    var tw_b = max(84, c.text_w(tlbl, 12.0, 500) + 22)
                    var rw_b = max(78, c.text_w(rlbl, 12.0, 500) + 22)
                    var uw_b = max(82, c.text_w(ulbl, 12.0, 500) + 22)
                    var bx_p = dx + 14
                    self._pbtn(c, bx_p, by, tw_b, 28, A_PLUG_TOGGLE, sel_k, tlbl, 0, False)
                    bx_p += tw_b + 6
                    if sp.enabled:
                        self._pbtn(c, bx_p, by, rw_b, 28, A_PLUG_RUN, sel_k, rlbl, 1, False)
                        bx_p += rw_b + 6
                    self._pbtn(c, bx_p, by, min(uw_b, max(60, dx + dw - 14 - bx_p)), 28, A_PLUG_REMOVE, sel_k, ulbl, 0, False)

                c.line(dx + 14, by + 40, dx + dw - 14, by + 40, th.border_soft)
                c.text(self._tr("Overview"), dx + 14, by + 48, dw - 28, 20, 12.0, 600, th.text, LEFT | VCENTER)
                c.text(self._tr(sp.description), dx + 14, by + 70, dw - 28, 74, 11.5, 400, th.text_soft, LEFT | WRAP)

                # Command / Action info box
                var box_y = by + 148
                var box_h = max(62, split_y + split_h - box_y - 12)
                c.rect(dx + 14, box_y, dw - 28, box_h, th.editor_bg, 6)
                c.outline(dx + 14, box_y, dw - 28, box_h, th.border_soft, 6)
                var k_lbl = self._tr(sp.kind)
                var kw_b = max(46, c.text_w(k_lbl, 10.0, 600) + 12)
                var act_line = self._tr("Action: ") + self._tr(sp.action_label)
                var act_w = max(60, dw - 52 - kw_b)
                var act_two = c.text_w(act_line, 11.0, 600) > act_w
                var act_h = 30 if act_two else 18
                c.text(act_line, dx + 22, box_y + 8, act_w, act_h, 11.0, 600, th.accent, LEFT | (WRAP if act_two else VCENTER | ELLIPSIS))
                c.rect(dx + dw - 22 - kw_b, box_y + 8, kw_b, 17, with_alpha(th.accent, 38), 4)
                c.text(k_lbl, dx + dw - 22 - kw_b, box_y + 8, kw_b, 17, 10.0, 600, th.accent, CENTER | VCENTER)
                var loc = sp.dir_path if sp.installed else self._tr("Will install to %APPDATA%\\moJoJo\\plugins\\") + sp.id
                var loc_y = box_y + 12 + act_h
                c.text(loc, dx + 22, loc_y, dw - 44, max(18, box_y + box_h - loc_y - 6), 10.5, 400, th.text_dim, LEFT | WRAP, FONT_MONO)

        elif self.settings_cat == 5:
            # Project > Mojo Interpreter
            c.text(self._tr("Build Configuration"), rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var half_cfg = (rw - 8) // 2
            self._pbtn(c, rx, cy0 + 26, half_cfg, 28, A_DLG_CONFIG_DEBUG, 0, "Debug (-O0 -g1)", 0, self.settings.config == 0)
            self._pbtn(c, rx + half_cfg + 8, cy0 + 26, rw - half_cfg - 8, 28, A_DLG_CONFIG_RELEASE, 0, "Release (-O3)", 0, self.settings.config == 1)
            c.text(self._tr("Mojo SDK Path (mojo.cmd)"), rx, cy0 + 70, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var brw_lbl = self._tr("Browse...")
            var brw_w = max(90, c.text_w(brw_lbl, 12.0, 500) + 26)
            self._field(
                c,
                rx,
                cy0 + 96,
                max(120, rw - brw_w - 8),
                28,
                A_DLG_FIELD_SDK,
                self.edit_sdk.copy(),
                1,
                self._tr("Path to mojo.cmd or mojo.exe"),
            )
            self._pbtn(c, rx + rw - brw_w, cy0 + 96, brw_w, 28, A_DLG_BROWSE_SDK, 0, brw_lbl, 0, False)
            var sc = th.success if (self.sdk.found and self.sdk.runtime_found) else (th.warning if self.sdk.found else th.error)
            var stxt = self._tr("Detected: ") + self.sdk.mojo_cmd if self.sdk.found else self._tr("Not found — set path or add to PATH")
            var auto_lbl = self._tr("Auto-detect")
            var auto_w = max(108, c.text_w(auto_lbl, 12.0, 500) + 26)
            c.circle(rx + 5, cy0 + 146, 4, sc)
            c.text(stxt, rx + 16, cy0 + 135, max(80, rw - auto_w - 26), 22, 11.5, 400, sc, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, rx + rw - auto_w, cy0 + 133, auto_w, 26, A_DLG_AUTODETECT, 0, auto_lbl, 0, False)
            c.line(rx, cy0 + 174, rx + rw, cy0 + 174, th.border_soft)
            var inst_sdk_lbl = self._tr("Install Mojo SDK")
            var inst_sdk_w = max(186, c.text_w(inst_sdk_lbl, 12.0, 500) + 28)
            self._pbtn(c, rx, cy0 + 186, min(rw, inst_sdk_w), 28, A_INSTALL_MOJO, 0, inst_sdk_lbl, 0, False)
            c.text(self._tr("Compiler output"), rx, cy0 + 228, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var half = (rw - 8) // 2
            self._pbtn(c, rx, cy0 + 254, half, 28, A_OUTPUT_RAW, 0, self._tr("Readable output"), 0, not self.edit_raw_output)
            self._pbtn(c, rx + half + 8, cy0 + 254, rw - half - 8, 28, A_OUTPUT_RAW, 1, self._tr("Raw output"), 0, self.edit_raw_output)
            if cy0 + 308 < ph - foot_h:
                var help = self._tr("Raw compiler log (JSON)") if self.edit_raw_output else self._tr("Show file, line and explanation")
                c.text(help, rx, cy0 + 288, rw, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)

        elif self.settings_cat == 6:
            # Tools > Terminal
            c.text(self._tr("Application Settings"), rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var sh_lbl = self._tr("Shell path")
            var sh_lw = max(92, c.text_w(sh_lbl, 12.0, 500) + 16)
            c.text(sh_lbl, rx, cy0 + 30, sh_lw, 28, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + sh_lw + 8, cy0 + 30, 118, 28, A_DLG_SHELL, 1, "PowerShell", 0, self.settings.shell == 1)
            self._pbtn(c, rx + sh_lw + 134, cy0 + 30, 102, 28, A_DLG_SHELL, 0, "cmd.exe", 0, self.settings.shell == 0)
            c.text(self._tr("Integrated terminal runs via Windows ConPTY in the active project root."), rx, cy0 + 74, rw, 40, 11.5, 400, th.text_dim, LEFT | WRAP)

        elif self.settings_cat == 8:
            # Editor > Live Templates (PyCharm Live Templates & Postfix Reference)
            c.text(self._tr("Type an abbreviation and press Tab to expand"), rx, cy0, rw, 20, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            var tpls = mojo_live_templates()
            var n_tp = len(tpls)
            self.live_tpl_sel = clamp_int(self.live_tpl_sel, 0, max(0, n_tp - 1))
            var sp_y = cy0 + 26
            var sp_h = max(140, ph - foot_h - sp_y - 12)
            var lw_tp = 196
            c.rect(rx, sp_y, lw_tp, sp_h, th.bg, 7)
            c.outline(rx, sp_y, lw_tp, sp_h, th.border, 7)
            var row_h = 26
            var vis_tp = max(1, (sp_h - 8) // row_h)
            var ry = sp_y + 4
            for ti in range(min(n_tp, vis_tp)):
                var tp = tpls[ti].copy()
                var sel = ti == self.live_tpl_sel
                var rhov = self.popup_hot == len(self.popup_hits)
                if sel:
                    c.rect(rx + 4, ry, lw_tp - 8, row_h - 1, th.active, 5)
                    c.rect(rx + 4, ry + 5, 3, row_h - 11, th.accent, 1)
                elif rhov:
                    c.rect(rx + 4, ry, lw_tp - 8, row_h - 1, th.hover, 5)
                var aw = max(46, c.text_w(tp.abbr, 11.5, 700, FONT_MONO) + 12)
                c.rect(rx + 11, ry + 4, aw, 17, with_alpha(th.accent, 36), 4)
                c.text(tp.abbr, rx + 11, ry + 4, aw, 17, 11.0, 700, th.accent, CENTER | VCENTER, FONT_MONO)
                c.text(self._tr(tp.desc), rx + 16 + aw, ry, max(20, lw_tp - 24 - aw), row_h - 1, 11.0, 500 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                self.popup_hits.append(Hit(rx + 4, ry, lw_tp - 8, row_h - 1, A_LIVE_TPL_SELECT, ti))
                ry += row_h
            # Right template detail & live syntax-colored preview
            var dx = rx + lw_tp + 12
            var dw = max(140, rw - lw_tp - 12)
            c.rect(dx, sp_y, dw, sp_h, th.bg, 7)
            c.outline(dx, sp_y, dw, sp_h, th.border, 7)
            if self.live_tpl_sel < n_tp:
                var cur = tpls[self.live_tpl_sel].copy()
                c.text(cur.abbr, dx + 14, sp_y + 10, dw - 110, 22, 14.0, 700, th.accent, LEFT | VCENTER, FONT_MONO)
                var ins_lbl = self._tr("Insert Template")
                var ins_w = max(108, c.text_w(ins_lbl, 11.5, 600) + 22)
                if self.has_tab() and not self.tabs[self.active].read_only:
                    self._pbtn(c, dx + dw - 12 - ins_w, sp_y + 10, ins_w, 26, A_TEMPLATE_INSERT, self.live_tpl_sel, ins_lbl, 1, False)
                c.text(self._tr(cur.desc), dx + 14, sp_y + 36, dw - 28, 20, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                c.text(self._tr("Template text:"), dx + 14, sp_y + 62, dw - 28, 18, 11.0, 600, th.text_dim, LEFT | VCENTER)
                var pbox_y = sp_y + 84
                var pbox_h = max(84, sp_h - 154)
                c.rect(dx + 14, pbox_y, dw - 28, pbox_h, th.editor_bg, 6)
                c.outline(dx + 14, pbox_y, dw - 28, pbox_h, th.border_soft, 6)
                var blines = split_lines(cur.body)
                c.clip(dx + 16, pbox_y + 2, dw - 32, pbox_h - 4)
                for li in range(len(blines)):
                    var ly = pbox_y + 8 + li * 18
                    if ly + 16 > pbox_y + pbox_h - 4:
                        break
                    self._draw_colored_sig(c, trim_cr(blines[li]), dx + 22, ly, dw - 44, 18, 11.5)
                c.unclip()
                var pf_y = pbox_y + pbox_h + 10
                if pf_y + 42 <= sp_y + sp_h - 6:
                    c.text(self._tr("Postfix Completion (dot + Tab):"), dx + 14, pf_y, dw - 28, 18, 11.0, 600, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    c.text(".print .if .for .not .ret .var .len .str", dx + 14, pf_y + 20, dw - 28, 20, 10.5, 500, th.accent, LEFT | VCENTER | ELLIPSIS, FONT_MONO)

        elif self.settings_cat == 9:
            # Appearance & Behavior > Updates (PyCharm style)
            var on_lbl = self._tr("Enabled")
            var off_lbl = self._tr("Disabled")
            var tog_w = max(106, max(c.text_w(on_lbl, 12.0, 600), c.text_w(off_lbl, 12.0, 600)) + 28)
            var tog_x = rx + rw - tog_w
            var lbl_w = max(140, rw - tog_w - 16)

            c.text(self._tr("Check for updates automatically"), rx, cy0, lbl_w, 28, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, cy0, tog_w, 28, A_UPDATE_TOGGLE_AUTO, 0, on_lbl if self.settings.auto_check_updates else off_lbl, 0, self.settings.auto_check_updates)

            c.text(self._tr("Download updates in background"), rx, cy0 + 38, lbl_w, 28, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, tog_x, cy0 + 38, tog_w, 28, A_UPDATE_TOGGLE_BG, 0, on_lbl if self.settings.auto_download_updates else off_lbl, 0, self.settings.auto_download_updates)

            c.text(self._tr("Update Channel"), rx, cy0 + 82, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var st_lbl = self._tr("Stable")
            var eap_lbl = self._tr("Pre-release (EAP)")
            var st_w = max(120, c.text_w(st_lbl, 12.0, 500) + 28)
            var eap_w = max(150, c.text_w(eap_lbl, 12.0, 500) + 28)
            self._pbtn(c, rx, cy0 + 106, st_w, 28, A_UPDATE_CHANNEL, UPD_CH_STABLE, st_lbl, 0, self.settings.update_channel == UPD_CH_STABLE)
            self._pbtn(c, rx + st_w + 10, cy0 + 106, eap_w, 28, A_UPDATE_CHANNEL, UPD_CH_EAP, eap_lbl, 0, self.settings.update_channel == UPD_CH_EAP)

            var sy_u = cy0 + 150
            c.line(rx, sy_u - 8, rx + rw, sy_u - 8, th.border_soft)
            c.text(self._tr("Current version:") + " " + APP_VERSION, rx, sy_u, rw, 22, 12.5, 600, th.text, LEFT | VCENTER)
            var u_stat = self._tr("Up to date")
            var u_col = th.text_soft
            if self.updater.state == UPD_CHECKING:
                u_stat = self._tr("Checking for updates...")
                u_col = th.accent
            elif self.updater.state == UPD_AVAILABLE:
                u_stat = self._tr("Version ") + self.updater.release.version + self._tr(" is available")
                u_col = th.accent
            elif self.updater.state == UPD_DOWNLOADING_SUMS:
                u_stat = self._tr("Downloading checksums...")
                u_col = th.accent
            elif self.updater.state == UPD_DOWNLOADING:
                u_stat = self._tr("Downloading update...") + " " + String(self.updater.progress_percent()) + "%"
                u_col = th.accent
            elif self.updater.state == UPD_READY:
                u_stat = self._tr("Verified (SHA-256) — ready to install")
                u_col = th.success
            elif self.updater.state == UPD_ERROR:
                u_stat = self._tr(self.updater.error_msg)
                u_col = th.error
            c.text(self._tr("Status") + ": " + u_stat, rx, sy_u + 26, rw, 22, 12.0, 400, u_col, LEFT | VCENTER | ELLIPSIS)

            var chk_lbl = self._tr("Checking for updates...") if self.updater.state == UPD_CHECKING else self._tr("Check Now")
            var chk_w = max(130, c.text_w(chk_lbl, 12.0, 600) + 28)
            self._pbtn(c, rx, sy_u + 58, min(rw, chk_w), 28, A_UPDATE_CHECK, 0, chk_lbl, 0, True)
            if self.updater.has_update():
                var opn_lbl = self._tr("Restart Now") if self.updater.state == UPD_READY else self._tr("Update...")
                var opn_w = max(120, c.text_w(opn_lbl, 12.0, 600) + 28)
                self._pbtn(c, rx + chk_w + 10, sy_u + 58, opn_w, 28, A_UPDATE_OPEN, 0, opn_lbl, 0, False)

            var iy_u = sy_u + 104
            c.line(rx, iy_u - 8, rx + rw, iy_u - 8, th.border_soft)
            var ign_txt = self.settings.ignored_update if self.settings.ignored_update.byte_length() > 0 else self._tr("None")
            c.text(self._tr("Ignored update") + ": " + ign_txt, rx, iy_u, max(120, rw - 110), 26, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            if self.settings.ignored_update.byte_length() > 0:
                var cl_lbl = self._tr("Clear")
                var cl_w = max(84, c.text_w(cl_lbl, 12.0, 500) + 24)
                self._pbtn(c, rx + rw - cl_w, iy_u, cl_w, 26, A_UPDATE_CLEAR_IGNORED, 0, cl_lbl, 0, False)

        else:
            # Version Control > Git
            c.text(self._tr("Git Integration"), rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var gstatus = (self._tr("Repository active — branch: ") + self.git.branch) if self.git.is_repo else self._tr("Current project is not a Git repository.")
            c.text(gstatus, rx, cy0 + 28, rw, 22, 12.0, 500, th.success if self.git.is_repo else th.text_dim, LEFT | VCENTER | ELLIPSIS)
            if self.git.is_repo:
                c.text(self._tr("Modified / untracked files: ") + String(len(self.git.files)), rx, cy0 + 54, rw, 20, 11.5, 400, th.text_soft, LEFT | VCENTER)
            var ref_lbl = self._tr("Refresh Status")
            var ref_w = max(132, c.text_w(ref_lbl, 12.0, 500) + 28)
            self._pbtn(c, rx, cy0 + 86, min(rw, ref_w), 28, A_GIT_REFRESH, 0, ref_lbl, 0, False)

        # PyCharm Footer (Cancel / Apply / OK — dynamically sized for EN & RU!)
        c.line(1, ph - foot_h, pw - 1, ph - foot_h, th.border)
        var ok_w = 82
        var ap_lbl = self._tr("Apply")
        var ca_lbl = self._tr("Cancel")
        var ap_w = max(84, c.text_w(ap_lbl, 12.0, 500) + 28)
        var ca_w = max(84, c.text_w(ca_lbl, 12.0, 500) + 28)
        var ok_x = pw - 18 - ok_w
        var ap_x = ok_x - 8 - ap_w
        var ca_x = ap_x - 8 - ca_w
        self._pbtn(c, ca_x, ph - 39, ca_w, 28, A_DLG_CANCEL, 0, ca_lbl, 0, False)
        self._pbtn(c, ap_x, ph - 39, ap_w, 28, A_DLG_APPLY, 0, ap_lbl, 0, False)
        self._pbtn(c, ok_x, ph - 39, ok_w, 28, A_DLG_OK, 0, "OK", 1, False)

    def _draw_palette(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var scopes = search_scopes()
        var snames = List[String]()
        snames.append(self._tr("All"))
        snames.append(self._tr("Files"))
        snames.append(self._tr("Symbols"))
        snames.append(self._tr("Actions"))
        snames.append(self._tr("Types"))
        snames.append(self._tr("Text"))
        var sx0 = 14
        for si in scopes:
            var sw_t = c.text_w(snames[si], 11.5, 600) + 18
            var act = self.palette_scope == si
            var shov = self.popup_mx >= sx0 and self.popup_mx < sx0 + sw_t and self.popup_my >= 8 and self.popup_my < 30
            if act:
                c.rect(sx0, 8, sw_t, 22, th.active, 5)
                c.rect(sx0 + 4, 28, sw_t - 8, 2, th.accent, 0)
            elif shov:
                c.rect(sx0, 8, sw_t, 22, th.hover, 5)
            c.text(snames[si], sx0, 8, sw_t, 22, 11.5, 600 if act else 400, th.text if act else th.text_soft, CENTER | VCENTER)
            self.popup_hits.append(Hit(sx0, 8, sw_t, 22, A_PALETTE_SCOPE, si))
            sx0 += sw_t + 4
        var hint = self._tr("Tab to switch")
        if self.palette_scan.cursor >= 0:
            hint = self._tr("Searching...")
        elif self.palette_scope == SEARCH_ALL and self.palette_query.byte_length() == 0 and len(self.recent_files) > 0:
            hint = self._tr("Recent Files")
        c.text(hint, sx0, 8, max(0, pw - sx0 - 16), 22, 11.0, 400, th.text_dim, RIGHT | VCENTER | ELLIPSIS)
        c.line(0, 35, pw, 35, th.border_soft)

        # Search input row
        self.popup_hits.append(Hit(12, 38, pw - 24, 36, A_PALETTE_FIELD, 0))
        icons.draw_icon(c, icons.ICON_SEARCH, 24, 56, 15, th.text_soft)
        if self.palette_query.byte_length() == 0:
            var placeholder = self._tr("Search files, symbols, and actions...")
            if self.palette_scope == SEARCH_TYPES:
                placeholder = self._tr("Search structs, traits and enums")
            elif self.palette_scope == SEARCH_FILES:
                placeholder = self._tr("File name or path, e.g. main.mojo:12:8")
            elif self.palette_scope == SEARCH_ACTIONS:
                placeholder = self._tr("Find an action or type / for settings")
            elif self.palette_scope == SEARCH_TEXT:
                placeholder = self._tr("Search text in project")
            elif self.palette_scope == SEARCH_SYMBOLS:
                placeholder = self._tr("Go to Symbol")
            c.text(placeholder, 44, 40, pw - 60, 32, 13.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            if self.palette_select_all:
                c.rect(43, 45, min(pw - 60, c.text_w(self.palette_query, 13.5, 400) + 4), 22, th.active, 2)
            c.text(self.palette_query, 44, 40, pw - 60, 32, 13.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if not self.palette_select_all and (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 20, 44 + c.text_w(self.palette_query, 13.5, 400) + 1)
            c.rect(cx, 47, 2, 18, th.accent, 1)
        c.line(0, 76, pw, 76, th.border_soft)
        var yy = 82
        if len(self.palette_items) == 0:
            if self.palette_scan.cursor >= 0 or (self.palette_scope == SEARCH_TEXT and self.palette_query.byte_length() == 0):
                return
            c.text(self._tr("No matching results"), 20, yy + 10, pw - 40, 24, 12.5, 400, th.text_dim, CENTER | VCENTER)
            return
        var total_p = len(self.palette_items)
        var vis_p = max(1, (ph - yy - 6) // 29)
        var has_sb = total_p > vis_p
        self.palette_scroll = clamp_int(self.palette_scroll, 0, max(0, total_p - vis_p))
        var row_w = pw - (22 if has_sb else 16)
        for k in range(self.palette_scroll, min(total_p, self.palette_scroll + vis_p)):
            var it = self.palette_items[k].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, row_w, 28, th.active, 6)
            var ic = icons.ICON_RUN
            var ic_col = th.accent
            if it.kind == 5:
                ic = icons.ICON_SEARCH
                ic_col = th.text_soft
            elif it.kind == 1 or it.kind == 3 or it.kind == 4:
                ic = _file_icon(it.title)
                ic_col = th.text_soft
            elif it.kind == 2:
                ic = icons.ICON_STRUCTURE
                ic_col = th.syn_func
            icons.draw_icon(c, ic, 24, yy + 14, 13, ic_col)
            var sc_w = (c.text_w(it.shortcut, 10.5, 400) + 12) if it.shortcut.byte_length() > 0 else 0
            var tw = c.text_w(it.title, 12.5, 500)
            var title_max = max(60, row_w - 44 - sc_w)
            if it.kind == 5:
                title_max = min(title_max, row_w * 2 // 3)
            c.text(it.title, 40, yy, min(tw + 6, title_max), 28, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            if it.subtitle.byte_length() > 0:
                var sx = 40 + min(tw + 14, title_max)
                var sub_max = row_w + 8 - sx - sc_w - 8
                if sub_max > 20:
                    c.text(it.subtitle, sx, yy, sub_max, 28, 11.0, 400, th.text_soft if sel else th.text_dim, LEFT | VCENTER | ELLIPSIS)
            if sc_w > 0:
                c.text(it.shortcut, 8 + row_w - sc_w - 4, yy, sc_w, 28, 10.5, 400, th.text_soft if sel else th.text_dim, RIGHT | VCENTER)
            self.popup_hits.append(Hit(8, yy, row_w, 28, A_PALETTE_PICK, k))
            yy += 29
        if has_sb:
            var track_h = max(24, ph - 88)
            var thumb_h = max(22, track_h * vis_p // total_p)
            var thumb_y = 82 + (track_h - thumb_h) * self.palette_scroll // max(1, total_p - vis_p)
            c.rect(pw - 8, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 150), 2)

    def _draw_structure_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm Ctrl+F12 Floating File Structure Popup."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var fname = self.tabs[self.active].name if self.has_tab() else self._tr("Structure")
        icons.draw_icon(c, icons.ICON_STRUCTURE, 22, 22, 14, th.accent)
        c.text(fname + self._tr("  —  File Structure"), 38, 8, pw - 110, 28, 13.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        c.text(self.keymap.display(A_STRUCT_POPUP, 0, ""), pw - 74, 8, 60, 28, 10.5, 400, th.text_dim, RIGHT | VCENTER)
        c.line(0, 40, pw, 40, th.border_soft)
        # Filter input bar
        c.rect(12, 48, pw - 24, 26, th.editor_bg, 6)
        c.outline(12, 48, pw - 24, 26, th.accent, 6)
        self.popup_hits.append(Hit(12, 48, pw - 24, 26, A_PALETTE_FIELD, 0))
        if self.struct_query.byte_length() == 0:
            c.text(self._tr("Type to filter symbols..."), 20, 48, pw - 40, 26, 12.0, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.struct_query, 20, 48, pw - 40, 26, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        var yy = 84
        if len(self.struct_filtered) == 0:
            c.text(self._tr("No matching symbols in file"), 20, yy + 16, pw - 40, 24, 12.0, 400, th.text_dim, CENTER | VCENTER)
            return
        var total_s = len(self.struct_filtered)
        var max_rows = max(1, (ph - yy - 10) // 26)
        var has_sb = total_s > max_rows
        self.struct_popup_scroll = clamp_int(self.struct_popup_scroll, 0, max(0, total_s - max_rows))
        var row_w = pw - (22 if has_sb else 16)
        for k in range(self.struct_popup_scroll, min(total_s, self.struct_popup_scroll + max_rows)):
            var sym = self.outline[self.struct_filtered[k]].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, row_w, 25, th.active, 5)
            var ix0 = 16 + sym.depth * 18
            var bs = "f"
            var bc = th.syn_func
            if sym.kind == SYM_STRUCT:
                bs = "S"
                bc = th.syn_type
            elif sym.kind == SYM_VAR:
                bs = "v"
                bc = th.syn_self
            elif sym.kind == SYM_ALIAS:
                bs = "c"
                bc = th.syn_decorator
            c.rect(ix0, yy + 5, 14, 14, with_alpha(bc, 48), 4)
            c.text(bs, ix0, yy + 5, 14, 14, 10.0, 700, bc, CENTER | VCENTER)
            c.text(sym.name, ix0 + 20, yy, max(40, row_w - ix0 - 66), 25, 12.0, 600 if sel else 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            c.text(":" + String(sym.line), 8 + row_w - 54, yy, 48, 25, 11.0, 400, th.text_soft if sel else th.text_dim, RIGHT | VCENTER, FONT_MONO)
            self.popup_hits.append(Hit(8, yy, row_w, 25, A_STRUCT_POPUP_PICK, k))
            yy += 26
        if has_sb:
            var track_h = max(24, ph - 94)
            var thumb_h = max(22, track_h * max_rows // total_s)
            var thumb_y = 84 + (track_h - thumb_h) * self.struct_popup_scroll // max(1, total_s - max_rows)
            c.rect(pw - 8, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 150), 2)

    def _draw_intentions_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 2025 ExpUI Alt+Enter Context Actions & Quick Fixes Popup."""
        var th = self.theme.copy()
        var total_i = len(self.intentions)
        var qf_cnt = 0
        for i in range(total_i):
            if is_quickfix_intention(self.intentions[i]):
                qf_cnt += 1
        var has_qf = qf_cnt > 0
        var has_both = qf_cnt > 0 and qf_cnt < total_i
        var has_banner = self.intentions_diag_msg.byte_length() > 0

        # Outer elevated card
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        # Header bar (34px)
        var hdr_h = 34
        c.rect(1, 1, pw - 2, hdr_h - 1, th.bg, 9)
        c.rect(1, hdr_h - 8, pw - 2, 8, th.bg)
        c.line(1, hdr_h, pw - 1, hdr_h, th.border_soft)
        var bulb_col = th.error if has_qf else th.warning
        icons.draw_icon(c, icons.ICON_LIGHTBULB, 21, hdr_h // 2, 15, bulb_col)
        var hdr_title = self._tr("Quick Fixes") if has_qf else self._tr("Context Actions")
        var key_lbl = "Alt+Enter"
        var kw = c.text_w(key_lbl, 10.0, 500, FONT_MONO) + 12
        var kx = pw - kw - 12
        c.text(hdr_title, 35, 1, max(40, kx - 42), hdr_h - 1, 12.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        c.rect(kx, 7, kw, 20, th.surface, 4)
        c.outline(kx, 7, kw, 20, th.border_soft, 4)
        c.text(key_lbl, kx, 7, kw, 20, 10.0, 500, th.text_dim, CENTER | VCENTER, FONT_MONO)

        # Optional compact diagnostic strip right below header
        var y_body = hdr_h + 1
        if has_banner:
            var dcol = th.error if self.intentions_diag_sev == 0 else th.warning
            c.rect(1, y_body, pw - 2, 27, with_alpha(dcol, 24))
            c.rect(1, y_body, 3, 27, dcol)
            var dico = icons.ICON_ERROR if self.intentions_diag_sev == 0 else icons.ICON_WARNING
            icons.draw_icon(c, dico, 18, y_body + 13, 12, dcol)
            c.text(self.intentions_diag_msg, 31, y_body, pw - 42, 27, 11.0, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            y_body += 27
            c.line(1, y_body, pw - 1, y_body, th.border_soft)
            y_body += 1

        # Bottom shortcut hint footer (26px)
        var foot_h = 26
        var y_foot = ph - foot_h
        c.rect(1, y_foot, pw - 2, foot_h - 1, th.bg, 9)
        c.rect(1, y_foot, pw - 2, 8, th.bg)
        c.line(1, y_foot, pw - 1, y_foot, th.border_soft)
        c.text(self._tr("Enter apply  ·  ↑↓ select  ·  Esc close"), 14, y_foot, pw - 28, foot_h, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

        # Scrollable actions list
        var list_top = y_body + 5
        var list_bot = y_foot - 5
        var vis_i = min(total_i, 7)
        var has_sb = total_i > vis_i
        self.intentions_scroll = clamp_int(self.intentions_scroll, 0, max(0, total_i - vis_i))
        var row_w = pw - (22 if has_sb else 14)
        var yy = list_top

        var end_k = min(total_i, self.intentions_scroll + vis_i)
        for k in range(self.intentions_scroll, end_k):
            if has_both and k == qf_cnt:
                if yy + 28 <= list_bot:
                    c.line(14, yy + 3, 7 + row_w - 7, yy + 3, th.border_soft)
                    c.text(self._tr("Context Actions"), 14, yy + 7, row_w - 14, 18, 10.5, 600, th.text_dim, LEFT | VCENTER)
                    yy += 26
            if yy + 36 > list_bot:
                break
            var it = self.intentions[k].copy()
            var sel = k == self.popup_hot
            var is_qf = is_quickfix_intention(it)
            var accent_c = th.error if is_qf else th.accent

            if sel:
                c.rect(7, yy, row_w, 40, th.active, 6)
                c.rect(7, yy + 7, 3, 26, accent_c, 2)

            # Choose authentic ExpUI vector icon & semantic tint
            var ico = icons.ICON_LIGHTBULB
            var icol = th.accent
            if it.kind == INT_AUTO_IMPORT or it.kind == INT_C_AUTO_INCLUDE:
                ico = icons.ICON_PLUS
                icol = th.success
            elif is_qf:
                ico = icons.ICON_QUICKFIX
                icol = th.error if self.intentions_diag_sev == 0 else th.warning
            elif it.kind == INT_ADD_DOCSTRING or it.kind == INT_C_ADD_DOXYGEN:
                ico = icons.ICON_DOC
                icol = th.accent
            elif it.kind == INT_OPTIMIZE_IMPORTS or it.kind == INT_C_OPTIMIZE_INCLUDES:
                ico = icons.ICON_FORMAT
                icol = th.accent
            elif (
                it.kind == INT_TOGGLE_DEF_FN
                or it.kind == INT_MOJO_INVERT_IF
                or it.kind == INT_MOJO_ADD_TYPE
                or it.kind == INT_MOJO_ADD_RETURN_NONE
                or it.kind == INT_QUICK_REPLACE_LINE
                or it.kind == INT_C_INVERT_IF
                or it.kind == INT_C_USE_NULLPTR
                or it.kind == INT_C_SPLIT_DECL
                or it.kind == INT_C_TOGGLE_INCLUDE_STYLE
                or it.kind == INT_C_CONVERT_GUARD
            ):
                ico = icons.ICON_REFACTOR
                icol = th.accent
            elif (
                it.kind == INT_WRAP_TRY
                or it.kind == INT_C_WRAP_TRY
                or it.kind == INT_C_WRAP_IF
                or it.kind == INT_C_WRAP_IFDEF
                or it.kind == INT_C_ADD_PRAGMA_ONCE
                or it.kind == INT_C_ADD_HEADER_GUARD
                or it.kind == INT_C_WRAP_EXTERN_C
                or it.kind == INT_C_GEN_BODY
            ):
                ico = icons.ICON_FILE_CODE
                icol = th.warning

            c.rect(16, yy + 8, 24, 24, with_alpha(icol, 34), 6)
            icons.draw_icon(c, ico, 28, yy + 20, 14, icol)

            var right_pad = 32 if sel else 12
            var txt_w = max(40, row_w - 42 - right_pad)
            c.text(it.title, 48, yy + 4, txt_w, 18, 12.5, 600 if sel else 500, th.text, LEFT | VCENTER | ELLIPSIS)
            var sub_fam = FONT_MONO if intention_subtitle_is_code(it) else FONT_UI
            c.text(it.subtitle, 48, yy + 21, txt_w, 15, 11.0, 400, th.text_soft if sel else th.text_dim, LEFT | VCENTER | ELLIPSIS, sub_fam)

            if sel:
                var ex = 7 + row_w - 26
                c.rect(ex, yy + 10, 20, 20, with_alpha(th.text, 22), 4)
                c.text("↵", ex, yy + 10, 20, 20, 11.5, 600, th.text_soft, CENTER | VCENTER)

            self.popup_hits.append(Hit(7, yy, row_w, 40, A_INTENTION_PICK, k))
            yy += 42

        if has_sb:
            var track_h = max(24, list_bot - list_top)
            var thumb_h = max(22, track_h * vis_i // total_i)
            var thumb_y = list_top + (track_h - thumb_h) * self.intentions_scroll // max(1, total_i - vis_i)
            c.rect(pw - 8, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 150), 2)

    def _draw_bookmarks_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm Shift+F11 Bookmarks Popup."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Bookmarks (") + String(len(self.bookmarks)) + ")", 18, 10, pw - 96, 26, 13.5, 700, th.text, LEFT | VCENTER)
        c.text(self._tr("F11 toggle"), pw - 110, 10, 94, 26, 11.0, 400, th.text_dim, RIGHT | VCENTER)
        c.line(0, 42, pw, 42, th.border_soft)
        if len(self.bookmarks) == 0:
            c.text(self._tr("No bookmarks yet. Press F11 or click editor gutter to add one."), 18, 60, pw - 36, 40, 12.0, 400, th.text_dim, CENTER | WRAP)
            return
        var yy = 48
        var total_b = len(self.bookmarks)
        var vis_b = max(1, (ph - 54) // 32)
        var has_sb = total_b > vis_b
        self.bookmark_scroll = clamp_int(self.bookmark_scroll, 0, max(0, total_b - vis_b))
        var row_w = pw - (22 if has_sb else 16)
        for k in range(self.bookmark_scroll, min(total_b, self.bookmark_scroll + vis_b)):
            var bm = self.bookmarks[k].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, row_w, 30, th.active, 6)
            c.rect(16, yy + 8, 8, 14, th.warning, 2)
            var loc = file_name(bm.path) + ":" + String(bm.line)
            var lw = min(c.text_w(loc, 12.0, 600) + 12, 180)
            c.text(loc, 32, yy, lw, 30, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(bm.preview, 32 + lw, yy, max(20, row_w - 58 - lw), 30, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            icons.draw_icon(c, icons.ICON_CLOSE, 8 + row_w - 14, yy + 15, 10, th.text_soft if sel else th.text_dim)
            self.popup_hits.append(Hit(8, yy, max(20, row_w - 28), 30, A_BOOKMARK_PICK, k))
            self.popup_hits.append(Hit(8 + row_w - 26, yy + 3, 24, 24, A_BOOKMARK_DEL, k))
            yy += 32
        if has_sb:
            var track_h = max(24, ph - 56)
            var thumb_h = max(22, track_h * vis_b // total_b)
            var thumb_y = 48 + (track_h - thumb_h) * self.bookmark_scroll // max(1, total_b - vis_b)
            c.rect(pw - 8, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 150), 2)

    def _draw_file_input_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm New File / New Directory / Rename modal dialog."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var title = self._tr("New File")
        var btn_lbl = self._tr("Create")
        if self.file_input_mode == 2:
            title = self._tr("New Directory")
        elif self.file_input_mode == 3:
            title = self._tr("Rename")
            btn_lbl = self._tr("Rename")
        c.text(title, 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_FILE_INPUT_CLOSE, 0))
        c.text(self.file_input_base, 20, 38, pw - 40, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        c.rect(20, 62, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 62, pw - 40, 30, th.accent, 6)
        var ph_txt = "module.mojo" if self.file_input_mode == 1 else ("folder_name" if self.file_input_mode == 2 else "new_name")
        if self.file_input_text.byte_length() == 0:
            c.text(ph_txt, 29, 62, pw - 58, 30, 12.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.file_input_text, 29, 62, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 28, 29 + c.text_w(self.file_input_text, 12.5, 400) + 1)
            c.rect(cx, 68, 2, 18, th.accent, 1)
        self.popup_hits.append(Hit(20, 62, pw - 40, 30, A_FILE_INPUT_FIELD, 0))
        if self.file_input_msg.byte_length() > 0:
            c.text(self.file_input_msg, 20, 98, pw - 40, 18, 11.0, 500, th.warning, LEFT | VCENTER)
        var fi_can = self._tr("Cancel")
        var fi_cw = max(84, c.text_w(fi_can, 12.0, 500) + 26)
        var fi_bw = max(92, c.text_w(btn_lbl, 12.0, 500) + 28)
        self._pbtn(c, 20, ph - 38, fi_cw, 26, A_FILE_INPUT_CLOSE, 0, fi_can, 0, False)
        self._pbtn(c, pw - 20 - fi_bw, ph - 38, fi_bw, 26, A_FILE_INPUT_APPLY, 0, btn_lbl, 1, False)

    def _draw_diff_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm-style Colorized Unified Git Diff Viewer Popup."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var hdr_h = 38
        c.rect(1, 1, pw - 2, hdr_h, th.bg, 9)
        c.line(1, hdr_h, pw - 1, hdr_h, th.border)
        icons.draw_icon(c, icons.ICON_GIT, 20, 20, 14, th.accent)
        c.text(self.diff_title, 36, 1, pw - 96, hdr_h, 13.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 34, 7, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 22, 19, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 34, 7, 24, 24, A_DIFF_CLOSE, 0))

        var lines = split_lines(self.diff_content)
        var lh = 18
        var body_y = hdr_h + 4
        var body_h = max(40, ph - hdr_h - 32)
        var rows = max(1, body_h // lh)
        self.diff_scroll = clamp_int(self.diff_scroll, 0, max(0, len(lines) - rows))
        c.clip(4, body_y, pw - 8, body_h)
        var ly = body_y
        for i in range(self.diff_scroll, min(len(lines), self.diff_scroll + rows)):
            var ln = trim_cr(lines[i])
            var col = th.editor_fg
            if starts_with(ln, "+") and not starts_with(ln, "+++"):
                c.rect(4, ly, pw - 8, lh, with_alpha(th.success, 34), 0)
                col = th.success
            elif starts_with(ln, "-") and not starts_with(ln, "---"):
                c.rect(4, ly, pw - 8, lh, with_alpha(th.error, 34), 0)
                col = th.error
            elif starts_with(ln, "@@"):
                c.rect(4, ly, pw - 8, lh, with_alpha(th.accent, 28), 0)
                col = th.accent
            elif starts_with(ln, "diff ") or starts_with(ln, "index ") or starts_with(ln, "---") or starts_with(ln, "+++"):
                col = th.text_soft
            c.text(String(i + 1), 8, ly, 36, lh, 10.5, 400, th.text_dim, RIGHT | VCENTER, FONT_MONO)
            c.text(ln, 52, ly, pw - 68, lh, 12.0, 400, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += lh
        c.unclip()
        if len(lines) > rows:
            var thumb_h = max(24, body_h * rows // len(lines))
            var thumb_y = body_y + (body_h - thumb_h) * self.diff_scroll // max(1, len(lines) - rows)
            c.rect(pw - 8, thumb_y, 4, thumb_h, with_alpha(th.text_dim, 150), 2)
        c.line(1, ph - 26, pw - 1, ph - 26, th.border_soft)
        c.text(self._tr("Scroll wheel or Up/Down/PgUp/PgDn to browse  •  ") + String(len(lines)) + self._tr(" lines  •  Esc to close"), 14, ph - 24, pw - 28, 22, 10.5, 400, th.text_dim, LEFT | VCENTER)

    def _draw_open_project_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Open Project' modal: This Window / New Window / Cancel."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Open Project"), 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_OPEN_PROJ_CANCEL, 0))
        c.line(1, 44, pw - 1, 44, th.border_soft)

        var pname = file_name(self.pending_open_project)
        if pname.byte_length() == 0:
            pname = self.pending_open_project
        var bcols = project_badge_colors(pname)
        icons.project_badge(c, 20, 60, 32, project_initials(pname), bcols[0], bcols[1])
        c.text(self._tr("How would you like to open '") + pname + "'?", 64, 57, pw - 82, 22, 13.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        c.text(self.pending_open_project, 64, 80, pw - 82, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)

        c.line(1, ph - 52, pw - 1, ph - 52, th.border_soft)
        var op_can = self._tr("Cancel")
        var op_new = self._tr("New Window")
        var op_this = self._tr("This Window")
        var op_cw = max(82, c.text_w(op_can, 12.0, 500) + 26)
        var op_nw = max(108, c.text_w(op_new, 12.0, 500) + 26)
        var op_tw = max(108, c.text_w(op_this, 12.0, 500) + 26)
        self._pbtn(c, 20, ph - 40, op_cw, 28, A_OPEN_PROJ_CANCEL, 0, op_can, 0, False)
        self._pbtn(c, pw - 20 - op_tw - 8 - op_nw, ph - 40, op_nw, 28, A_OPEN_PROJ_NEW, 0, op_new, 0, False)
        self._pbtn(c, pw - 20 - op_tw, ph - 40, op_tw, 28, A_OPEN_PROJ_THIS, 0, op_this, 1, False)

    def _draw_recent_files_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 2025 'Recent Files' (Ctrl+E): two-column Tool Windows + Files switcher with live filter."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        # Header
        c.text(self._tr("Recent Files"), 16, 10, 180, 24, 13.5, 700, th.text, LEFT | VCENTER)
        if self.recent_query.byte_length() > 0:
            var fw = min(pw - 230, max(120, c.text_w(self.recent_query, 12.0, 500) + 28))
            c.rect(pw - 18 - fw, 10, fw, 24, th.editor_bg, 6)
            c.outline(pw - 18 - fw, 10, fw, 24, th.accent, 6)
            icons.draw_icon(c, icons.ICON_SEARCH, pw - 18 - fw + 11, 22, 11, th.accent)
            c.text(self.recent_query, pw - 18 - fw + 22, 10, fw - 28, 24, 11.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(self._tr("Type to filter..."), pw - 190, 10, 174, 24, 11.0, 400, th.text_dim, RIGHT | VCENTER)
        c.line(1, 42, pw - 1, 42, th.border_soft)

        var body_y = 44
        var foot_h = 28
        var body_h = max(80, ph - body_y - foot_h)
        var col_l = 188
        c.line(col_l, body_y, col_l, body_y + body_h, th.border_soft)

        # Left column: PyCharm Tool Windows
        c.text(self._tr("Tool Windows"), 14, body_y + 6, col_l - 22, 18, 10.5, 600, th.text_dim, LEFT | VCENTER)
        var tools = List[String]()
        tools.append(self._tr("Project"))
        tools.append(self._tr("Commit"))
        tools.append(self._tr("Structure"))
        tools.append(self._tr("Problems"))
        tools.append(self._tr("Run"))
        tools.append(self._tr("Terminal"))
        tools.append(self._tr("Git"))
        tools.append(self._tr("TODO"))
        tools.append(self._tr("IR / ASM"))
        var tool_ics = List[Int]()
        tool_ics.append(icons.ICON_FOLDER)
        tool_ics.append(icons.ICON_GIT)
        tool_ics.append(icons.ICON_STRUCTURE)
        tool_ics.append(icons.ICON_PROBLEMS)
        tool_ics.append(icons.ICON_RUN)
        tool_ics.append(icons.ICON_TERMINAL)
        tool_ics.append(icons.ICON_GIT)
        tool_ics.append(icons.ICON_TODO)
        tool_ics.append(icons.ICON_LLVM)
        var ty = body_y + 28
        for ti in range(len(tools)):
            if ty + 24 > body_y + body_h - 4:
                break
            var hov = self.popup_mx >= 6 and self.popup_mx < col_l - 6 and self.popup_my >= ty and self.popup_my < ty + 24
            if hov:
                c.rect(6, ty, col_l - 12, 24, th.hover, 5)
            icons.draw_icon(c, tool_ics[ti], 20, ty + 12, 12, th.text_soft)
            c.text(tools[ti], 34, ty, col_l - 44, 24, 12.0, 500 if hov else 400, th.text if hov else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(6, ty, col_l - 12, 24, A_RECENT_PICK_TOOL, ti))
            ty += 25

        # Right column: Recent Files
        var rx = col_l + 10
        var rw = pw - rx - 10
        var flist = self._recent_filtered_files()
        c.text(self._tr("Files (") + String(len(flist)) + ")", rx + 4, body_y + 6, rw - 8, 18, 10.5, 600, th.text_dim, LEFT | VCENTER)
        var fy = body_y + 28
        var row_h = 26
        var vis_f = max(1, (body_h - 32) // row_h)
        if len(flist) == 0:
            c.text(self._tr("No recent files"), rx + 8, fy + 10, rw - 16, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
        else:
            self.popup_hot = clamp_int(self.popup_hot, 0, len(flist) - 1)
            self.recent_scroll = clamp_int(self.recent_scroll, 0, max(0, len(flist) - vis_f))
            if self.popup_hot < self.recent_scroll:
                self.recent_scroll = self.popup_hot
            elif self.popup_hot >= self.recent_scroll + vis_f:
                self.recent_scroll = self.popup_hot - vis_f + 1
            for fi in range(self.recent_scroll, min(len(flist), self.recent_scroll + vis_f)):
                var fp = flist[fi]
                var fnm = file_name(fp)
                var par = dir_name(fp)
                if self.project.root.byte_length() > 0 and starts_with(par.lower(), self.project.root.lower()):
                    var rel = substr(par, self.project.root.byte_length(), par.byte_length())
                    if starts_with(rel, "\\") or starts_with(rel, "/"):
                        rel = substr(rel, 1, rel.byte_length())
                    par = rel
                var sel = fi == self.popup_hot
                var rhov = self.popup_mx >= rx and self.popup_mx < rx + rw and self.popup_my >= fy and self.popup_my < fy + row_h
                if sel:
                    c.rect(rx, fy, rw, row_h - 1, th.active, 5)
                    c.rect(rx, fy + 5, 3, row_h - 11, th.accent, 1)
                elif rhov:
                    c.rect(rx, fy, rw, row_h - 1, th.hover, 5)
                icons.draw_icon(c, _file_icon(fnm), rx + 16, fy + row_h // 2, 13, th.accent if sel else th.text_soft)
                var nw = min(rw - 90, c.text_w(fnm, 12.0, 600 if sel else 500) + 6)
                c.text(fnm, rx + 28, fy, nw, row_h - 1, 12.0, 600 if sel else 500, th.text, LEFT | VCENTER | ELLIPSIS)
                if par.byte_length() > 0:
                    var px0 = rx + 28 + nw + 6
                    var pw0 = rx + rw - 8 - px0
                    if pw0 > 24:
                        c.text(par, px0, fy, pw0, row_h - 1, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                self.popup_hits.append(Hit(rx, fy, rw, row_h - 1, A_RECENT_PICK_FILE, fi))
                fy += row_h

        c.line(1, ph - foot_h, pw - 1, ph - foot_h, th.border_soft)
        c.text(self._tr("Enter to open  •  Up/Down to navigate  •  Type to filter  •  Esc to close"), 14, ph - foot_h + 2, pw - 28, foot_h - 4, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

    def _draw_generate_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Generate' (Alt+Insert) code generator popup."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.draw_icon(c, icons.ICON_LIGHTBULB, 22, 19, 13, th.accent)
        c.text(self._tr("Generate"), 36, 6, pw - 120, 26, 13.0, 700, th.text, LEFT | VCENTER)
        c.text("Alt+Insert", pw - 96, 6, 82, 26, 10.5, 500, th.text_dim, RIGHT | VCENTER, FONT_MONO)
        c.line(1, 36, pw - 1, 36, th.border_soft)

        var yy = 42
        var n_g = min(len(self.gen_opts), 9)
        for k in range(n_g):
            var opt = self.gen_opts[k].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, pw - 16, 36, th.active, 6)
                c.rect(8, yy + 7, 3, 22, th.accent, 1)
            c.rect(18, yy + 9, 18, 18, with_alpha(th.accent, 42 if sel else 24), 4)
            c.text(String(k + 1), 18, yy + 9, 18, 18, 10.5, 700, th.accent, CENTER | VCENTER, FONT_MONO)
            c.text(self._tr(opt.title), 44, yy + 2, pw - 60, 17, 12.0, 600 if sel else 500, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(self._tr(opt.subtitle), 44, yy + 19, pw - 60, 15, 10.5, 400, th.text_soft if sel else th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            self.popup_hits.append(Hit(8, yy, pw - 16, 36, A_GENERATE_PICK, k))
            yy += 38

        c.line(1, ph - 26, pw - 1, ph - 26, th.border_soft)
        c.text(self._tr("Enter or 1–9 to generate  •  Esc to cancel"), 14, ph - 24, pw - 28, 22, 10.5, 400, th.text_dim, LEFT | VCENTER)

    def _draw_surround_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Surround With' (Ctrl+Alt+T) popup."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Surround With"), 16, 6, pw - 130, 26, 13.0, 700, th.text, LEFT | VCENTER)
        c.text(self.keymap.display(A_SURROUND_OPEN, 0, ""), pw - 110, 6, 96, 26, 10.5, 500, th.text_dim, RIGHT | VCENTER, FONT_MONO)
        c.line(1, 36, pw - 1, 36, th.border_soft)

        var yy = 42
        for k in range(len(self.sur_opts)):
            var opt = self.sur_opts[k].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, pw - 16, 34, th.active, 6)
                c.rect(8, yy + 6, 3, 22, th.accent, 1)
            c.rect(18, yy + 8, 18, 18, with_alpha(th.accent, 42 if sel else 24), 4)
            c.text(opt.key, 18, yy + 8, 18, 18, 10.5, 700, th.accent, CENTER | VCENTER, FONT_MONO)
            c.text(opt.title, 44, yy + 2, pw - 60, 16, 12.0, 600 if sel else 500, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            c.text(self._tr(opt.subtitle), 44, yy + 18, pw - 60, 14, 10.5, 400, th.text_soft if sel else th.text_dim, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(8, yy, pw - 16, 34, A_SURROUND_PICK, k))
            yy += 36

        c.line(1, ph - 24, pw - 1, ph - 24, th.border_soft)
        c.text(self._tr("Press 1–7 or Enter to wrap selection  •  Esc to cancel"), 14, ph - 22, pw - 28, 20, 10.5, 400, th.text_dim, LEFT | VCENTER)

    def _draw_refactor_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Refactor This' (Ctrl+Alt+Shift+T) popup."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Refactor This"), 16, 6, pw - 150, 26, 13.0, 700, th.text, LEFT | VCENTER)
        c.text(self.keymap.display(A_REFACTOR_OPEN, 0, ""), pw - 144, 6, 130, 26, 10.5, 500, th.text_dim, RIGHT | VCENTER, FONT_MONO)
        c.line(1, 36, pw - 1, 36, th.border_soft)

        var yy = 42
        for k in range(len(self.ref_opts)):
            var opt = self.ref_opts[k].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, pw - 16, 38, th.active, 6)
                c.rect(8, yy + 7, 3, 24, th.accent, 1)
            var sc_w = c.text_w(opt.shortcut, 10.5, 500, FONT_MONO) + 14 if opt.shortcut.byte_length() > 0 else 0
            c.rect(18, yy + 10, 18, 18, with_alpha(th.accent, 40 if sel else 24), 4)
            c.text(String(k + 1), 18, yy + 10, 18, 18, 10.5, 700, th.accent, CENTER | VCENTER, FONT_MONO)
            var tw = max(80, pw - 62 - sc_w)
            c.text(self._tr(opt.title), 44, yy + 3, tw, 17, 12.0, 600 if sel else 500, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(self._tr(opt.subtitle), 44, yy + 20, tw, 15, 10.5, 400, th.text_soft if sel else th.text_dim, LEFT | VCENTER | ELLIPSIS)
            c.rect(pw - 16 - sc_w, yy + 10, sc_w, 18, th.surface, 4)
            c.outline(pw - 16 - sc_w, yy + 10, sc_w, 18, th.border, 4)
            c.text(opt.shortcut, pw - 16 - sc_w, yy + 10, sc_w, 18, 10.0, 500, th.text_soft, CENTER | VCENTER, FONT_MONO)
            self.popup_hits.append(Hit(8, yy, pw - 16, 38, A_REFACTOR_PICK, k))
            yy += 40

        c.line(1, ph - 24, pw - 1, ph - 24, th.border_soft)
        c.text(self._tr("Enter or 1–5 to refactor  •  Esc to cancel"), 14, ph - 22, pw - 28, 20, 10.5, 400, th.text_dim, LEFT | VCENTER)

    def _draw_extract_input_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm Extract Variable / Comptime / Function input dialog."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var title = self._tr("Extract Variable")
        var prompt = self._tr("Introduce new local `var` name:")
        if self.extract_mode == 2:
            title = self._tr("Extract Comptime Constant")
            prompt = self._tr("Introduce new `comptime` name:")
        elif self.extract_mode == 3:
            title = self._tr("Extract Function")
            prompt = self._tr("New Mojo function name:")
        c.text(title, 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_EXTRACT_CLOSE, 0))
        c.text(prompt, 20, 44, pw - 40, 18, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        c.rect(20, 68, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 68, pw - 40, 30, th.accent, 6)
        c.text(self.extract_name, 29, 68, pw - 58, 30, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 28, 29 + c.text_w(self.extract_name, 12.5, 500, FONT_MONO) + 1)
            c.rect(cx, 74, 2, 18, th.accent, 1)
        self.popup_hits.append(Hit(20, 68, pw - 40, 30, A_EXTRACT_FIELD, 0))
        if self.extract_msg.byte_length() > 0:
            c.text(self.extract_msg, 20, 104, pw - 40, 18, 11.0, 400, th.warning, LEFT | VCENTER | ELLIPSIS)
        var ex_can = self._tr("Cancel")
        var ex_ok = self._tr("Refactor")
        var ex_cw = max(84, c.text_w(ex_can, 12.0, 500) + 26)
        var ex_ow = max(96, c.text_w(ex_ok, 12.0, 500) + 28)
        self._pbtn(c, 20, ph - 38, ex_cw, 26, A_EXTRACT_CLOSE, 0, ex_can, 0, False)
        self._pbtn(c, pw - 20 - ex_ow, ph - 38, ex_ow, 26, A_EXTRACT_APPLY, 0, ex_ok, 1, False)

    def _draw_clipboard_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Choose Content to Paste' (Ctrl+Shift+V) clipboard ring."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.draw_icon(c, icons.ICON_HISTORY, 22, 20, 13, th.accent)
        c.text(self._tr("Choose Content to Paste"), 36, 8, pw - 140, 24, 13.0, 700, th.text, LEFT | VCENTER)
        c.text(self.keymap.display(A_CLIPBOARD_OPEN, 0, ""), pw - 110, 8, 96, 24, 10.5, 500, th.text_dim, RIGHT | VCENTER, FONT_MONO)
        c.line(1, 38, pw - 1, 38, th.border_soft)

        var prev_h = 122
        var foot_h = 44
        var list_y = 44
        var list_h = max(80, ph - list_y - prev_h - foot_h - 8)
        var n_c = len(self.clip_history)
        self.popup_hot = clamp_int(self.popup_hot, 0, max(0, n_c - 1))
        var row_h = 26
        var vis_c = max(1, list_h // row_h)
        var yy = list_y
        for ci in range(min(n_c, vis_c)):
            var raw = self.clip_history[ci]
            var one = str_strip(split_lines(raw)[0]) if raw.byte_length() > 0 else ""
            var nlines = len(split_lines(raw))
            var sel = ci == self.popup_hot
            if sel:
                c.rect(8, yy, pw - 16, row_h - 1, th.active, 5)
                c.rect(8, yy + 5, 3, row_h - 11, th.accent, 1)
            c.rect(16, yy + 4, 18, 17, with_alpha(th.accent, 36 if sel else 20), 4)
            c.text(String(ci + 1), 16, yy + 4, 18, 17, 10.0, 700, th.accent, CENTER | VCENTER, FONT_MONO)
            var badge = ("  [" + String(nlines) + "L]") if nlines > 1 else ""
            var bw = (c.text_w(badge, 10.5, 500, FONT_MONO) + 6) if nlines > 1 else 0
            c.text(one, 40, yy, max(60, pw - 56 - bw), row_h - 1, 11.5, 500 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            if nlines > 1:
                c.text(badge, pw - 14 - bw, yy, bw, row_h - 1, 10.0, 500, th.text_dim, RIGHT | VCENTER, FONT_MONO)
            self.popup_hits.append(Hit(8, yy, pw - 16, row_h - 1, A_CLIPBOARD_PICK, ci))
            yy += row_h

        # Preview box of highlighted clipboard entry
        var py = ph - foot_h - prev_h - 4
        c.line(1, py - 4, pw - 1, py - 4, th.border_soft)
        c.rect(12, py, pw - 24, prev_h, th.editor_bg, 6)
        c.outline(12, py, pw - 24, prev_h, th.border, 6)
        if self.popup_hot >= 0 and self.popup_hot < n_c:
            var plines = split_lines(self.clip_history[self.popup_hot])
            c.clip(14, py + 2, pw - 28, prev_h - 4)
            for li in range(min(len(plines), 6)):
                self._draw_colored_sig(c, trim_cr(plines[li]), 20, py + 6 + li * 18, pw - 40, 18, 11.0)
            c.unclip()

        var cb_can = self._tr("Cancel")
        var cb_ok = self._tr("Paste")
        var cb_cw = max(84, c.text_w(cb_can, 12.0, 500) + 26)
        var cb_ow = max(92, c.text_w(cb_ok, 12.0, 500) + 28)
        self._pbtn(c, 12, ph - 36, cb_cw, 26, A_DLG_CANCEL, 0, cb_can, 0, False)
        self._pbtn(c, pw - 12 - cb_ow, ph - 36, cb_ow, 26, A_CLIPBOARD_PICK, self.popup_hot, cb_ok, 1, False)

    def _draw_find_in_files_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Find in Files' / 'Replace in Files' (Ctrl+Shift+F / R) modal with live code preview!"""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        # Top header bar: Title + Mode toggle + Aa / W + File Mask + Close
        var title = self._tr("Replace in Files") if self.fif_replace_mode else self._tr("Find in Files")
        c.text(title, 16, 8, 170, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var rx_ctrl = pw - 38
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 34, 9, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 22, 21, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 34, 9, 24, 24, A_FIF_CLOSE, 0))

        # File mask field (`*.mojo`)
        var mask_w = 104
        rx_ctrl -= mask_w + 6
        c.rect(rx_ctrl, 9, mask_w, 24, th.editor_bg, 5)
        c.outline(rx_ctrl, 9, mask_w, 24, th.accent if self.fif_focus == 3 else th.border, 5)
        if self.fif_mask.byte_length() == 0:
            c.text("*.mojo", rx_ctrl + 8, 9, mask_w - 14, 24, 11.0, 400, th.text_dim, LEFT | VCENTER, FONT_MONO)
        else:
            c.text(self.fif_mask, rx_ctrl + 8, 9, mask_w - 14, 24, 11.0, 500, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.fif_focus == 3 and (self.frame_no // 30) % 2 == 0:
            var cxm = min(rx_ctrl + mask_w - 6, rx_ctrl + 8 + c.text_w(self.fif_mask, 11.0, 500, FONT_MONO) + 1)
            c.rect(cxm, 13, 2, 16, th.accent, 1)
        self.popup_hits.append(Hit(rx_ctrl, 9, mask_w, 24, A_FIF_FIELD_MASK, 0))
        var m_lbl = self._tr("File mask:")
        var mlw = c.text_w(m_lbl, 11.0, 400) + 6
        rx_ctrl -= mlw + 2
        c.text(m_lbl, rx_ctrl, 9, mlw, 24, 11.0, 400, th.text_dim, RIGHT | VCENTER)

        # Whole Words (W) & Match Case (Aa) pills
        rx_ctrl -= 32
        self._pbtn(c, rx_ctrl, 9, 26, 24, A_FIF_WHOLE, 0, "W", 0, self.fif_whole)
        rx_ctrl -= 32
        self._pbtn(c, rx_ctrl, 9, 28, 24, A_FIF_CASE, 0, "Aa", 0, self.fif_case)
        var repl_lbl = self._tr("Replace")
        var repl_tw = max(72, c.text_w(repl_lbl, 11.5, 500) + 18)
        rx_ctrl -= repl_tw + 8
        self._pbtn(c, rx_ctrl, 9, repl_tw, 24, A_FIF_REPLACE_MODE, 0, repl_lbl, 0, self.fif_replace_mode)
        c.line(1, 40, pw - 1, 40, th.border_soft)

        # Search input field
        var iy = 48
        c.rect(14, iy, pw - 28, 28, th.editor_bg, 6)
        c.outline(14, iy, pw - 28, 28, th.accent if self.fif_focus == 1 else th.border, 6)
        icons.draw_icon(c, icons.ICON_SEARCH, 27, iy + 14, 12, th.text_soft)
        if self.fif_query.byte_length() == 0:
            c.text(self._tr("Search in project files..."), 40, iy, pw - 64, 28, 12.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.fif_query, 40, iy, pw - 64, 28, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.fif_focus == 1 and (self.frame_no // 30) % 2 == 0:
            var cxq = min(pw - 22, 40 + c.text_w(self.fif_query, 12.5, 400, FONT_MONO) + 1)
            c.rect(cxq, iy + 6, 2, 16, th.accent, 1)
        self.popup_hits.append(Hit(14, iy, pw - 28, 28, A_FIF_FIELD_Q, 0))
        iy += 34

        if self.fif_replace_mode:
            var rall_lbl = self._tr("Replace All")
            var rall_w = max(96, c.text_w(rall_lbl, 11.5, 600) + 22)
            var rfw = max(120, pw - 36 - rall_w)
            c.rect(14, iy, rfw, 28, th.editor_bg, 6)
            c.outline(14, iy, rfw, 28, th.accent if self.fif_focus == 2 else th.border, 6)
            if self.fif_replace.byte_length() == 0:
                c.text(self._tr("Replace with..."), 24, iy, rfw - 18, 28, 12.5, 400, th.text_dim, LEFT | VCENTER)
            else:
                c.text(self.fif_replace, 24, iy, rfw - 18, 28, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            if self.fif_focus == 2 and (self.frame_no // 30) % 2 == 0:
                var cxr = min(14 + rfw - 6, 24 + c.text_w(self.fif_replace, 12.5, 400, FONT_MONO) + 1)
                c.rect(cxr, iy + 6, 2, 16, th.accent, 1)
            self.popup_hits.append(Hit(14, iy, rfw, 28, A_FIF_FIELD_R, 0))
            self._pbtn(c, 14 + rfw + 8, iy, rall_w, 28, A_FIF_REPLACE_ALL, 0, rall_lbl, 1, False)
            iy += 34

        # Summary strip
        var n_m = len(self.fif_matches)
        var stat = String(n_m) + self._tr(" match(es)")
        if self.fif_msg.byte_length() > 0:
            var stat_with_msg = self.fif_msg + "  •  " + stat
            stat = stat_with_msg
        c.text(stat, 16, iy, pw - 32, 18, 11.0, 500, th.accent if self.fif_msg.byte_length() > 0 else th.text_dim, LEFT | VCENTER | ELLIPSIS)
        iy += 22
        c.line(1, iy, pw - 1, iy, th.border_soft)

        # Split: middle matches list + bottom live code preview pane
        var foot_h = 38
        var prev_h = 156
        var list_y = iy + 4
        var list_h = max(72, ph - foot_h - prev_h - list_y - 8)
        var row_h = 24
        var vis_m = max(1, list_h // row_h)
        if n_m == 0:
            var empty_m = self._tr("Type to search across the project") if self.fif_query.byte_length() == 0 else self._tr("Nothing found")
            c.text(empty_m, 20, list_y + 18, pw - 40, 24, 12.0, 400, th.text_dim, CENTER | VCENTER)
        else:
            self.fif_sel = clamp_int(self.fif_sel, 0, n_m - 1)
            self.fif_scroll = clamp_int(self.fif_scroll, 0, max(0, n_m - vis_m))
            if self.fif_sel < self.fif_scroll:
                self.fif_scroll = self.fif_sel
            elif self.fif_sel >= self.fif_scroll + vis_m:
                self.fif_scroll = self.fif_sel - vis_m + 1
            var my0 = list_y
            for mi in range(self.fif_scroll, min(n_m, self.fif_scroll + vis_m)):
                var m = self.fif_matches[mi].copy()
                var sel = mi == self.fif_sel
                if sel:
                    c.rect(8, my0, pw - 16, row_h - 1, th.active, 5)
                    c.rect(8, my0 + 4, 3, row_h - 9, th.accent, 1)
                var fnm = file_name(m.path)
                var loc = fnm + ":" + String(m.line)
                var lw = min(210, c.text_w(loc, 11.0, 500, FONT_MONO) + 12)
                icons.draw_icon(c, _file_icon(fnm), 20, my0 + row_h // 2, 12, th.accent if sel else th.text_soft)
                c.text(str_strip(m.text), 34, my0, max(80, pw - 52 - lw), row_h - 1, 11.5, 500 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                c.text(loc, pw - 14 - lw, my0, lw, row_h - 1, 11.0, 500, th.text_dim, RIGHT | VCENTER | ELLIPSIS, FONT_MONO)
                self.popup_hits.append(Hit(8, my0, pw - 16, row_h - 1, A_FIF_PICK, mi))
                my0 += row_h

        # PyCharm Live Code Preview Pane (shows surrounding lines around selected match!)
        var py = ph - foot_h - prev_h
        c.line(1, py - 4, pw - 1, py - 4, th.border)
        c.rect(1, py - 3, pw - 2, prev_h + 2, th.editor_bg, 0)
        if n_m > 0 and self.fif_sel >= 0 and self.fif_sel < n_m:
            var sm = self.fif_matches[self.fif_sel].copy()
            var disp_path = sm.path
            var proot = self._project_root()
            if proot.byte_length() > 0 and starts_with(disp_path.lower(), proot.lower()):
                disp_path = substr(disp_path, proot.byte_length(), disp_path.byte_length())
                if starts_with(disp_path, "\\") or starts_with(disp_path, "/"):
                    disp_path = substr(disp_path, 1, disp_path.byte_length())
            c.rect(1, py - 3, pw - 2, 22, th.bg, 0)
            c.text(disp_path + ":" + String(sm.line), 14, py - 3, pw - 28, 22, 10.5, 600, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            c.line(1, py + 19, pw - 1, py + 19, th.border_soft)
            if host.fs_exists(sm.path):
                var ftxt = host.fs_read(sm.path)
                var flines = split_lines(ftxt)
                var s0 = max(0, sm.line - 3)
                var e0 = min(len(flines), s0 + 7)
                c.clip(4, py + 21, pw - 8, prev_h - 24)
                for li in range(s0, e0):
                    var ly = py + 23 + (li - s0) * 18
                    var is_hit = (li + 1) == sm.line
                    if is_hit:
                        c.rect(2, ly, pw - 4, 18, with_alpha(th.accent, 34), 0)
                    c.text(String(li + 1), 8, ly, 36, 18, 10.5, 600 if is_hit else 400, th.accent if is_hit else th.gutter_fg, RIGHT | VCENTER, FONT_MONO)
                    self._draw_colored_sig(c, trim_cr(flines[li]), 54, ly, pw - 66, 18, 11.5)
                c.unclip()

        # Footer
        c.line(1, ph - foot_h, pw - 1, ph - foot_h, th.border)
        var ow_lbl = self._tr("Open in Find Window")
        var ow_w = max(140, c.text_w(ow_lbl, 11.5, 600) + 24)
        c.text(self._tr("Enter to open  •  Up/Down to preview  •  Esc to close"), 14, ph - foot_h + 6, max(80, pw - ow_w - 36), 26, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        self._pbtn(c, pw - 14 - ow_w, ph - foot_h + 6, ow_w, 26, A_FIF_OPEN_WIN, 0, ow_lbl, 1, False)

    def _draw_quick_def_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Quick Definition' (Ctrl+Shift+I) floating source preview card."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self.qdef_title, 14, 8, pw - 140, 24, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.qdef_path.byte_length() > 0:
            var j_lbl = self._tr("Jump to Source")
            var jw = max(96, c.text_w(j_lbl, 11.0, 500) + 20)
            self._pbtn(c, pw - 12 - jw, 7, jw, 24, A_QUICK_DEF_GOTO, 0, j_lbl, 0, False)
        c.line(1, 36, pw - 1, 36, th.border_soft)
        c.rect(1, 37, pw - 2, ph - 64, th.editor_bg, 0)
        c.clip(4, 39, pw - 8, ph - 68)
        for li in range(len(self.qdef_lines)):
            var ly = 42 + li * 18
            if ly + 16 > ph - 28:
                break
            var ln_no = (self.qdef_line + li) if self.qdef_line > 0 else (li + 1)
            c.text(String(ln_no), 6, ly, 36, 18, 10.5, 400, th.gutter_fg, RIGHT | VCENTER, FONT_MONO)
            self._draw_colored_sig(c, self.qdef_lines[li], 50, ly, pw - 60, 18, 11.5)
        c.unclip()
        c.line(1, ph - 26, pw - 1, ph - 26, th.border_soft)
        c.text(self._tr("Enter to navigate  •  Esc to close"), 14, ph - 24, pw - 28, 22, 10.5, 400, th.text_dim, LEFT | VCENTER)

    def _draw_run_config_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm 'Run/Debug Configurations' split dialog."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var hdr_h = 40
        var foot_h = 48
        c.rect(1, 1, pw - 2, hdr_h, th.bg, 9)
        c.rect(1, hdr_h - 8, pw - 2, 9, th.bg, 0)
        c.line(1, hdr_h, pw - 1, hdr_h, th.border)
        c.text(self._tr("Run/Debug Configurations"), 16, 1, pw - 70, hdr_h, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 34, 8, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 22, 20, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 34, 8, 24, 24, A_RUN_CFG_CLOSE, 0))

        var body_y = hdr_h + 1
        var body_h = ph - hdr_h - foot_h - 1
        var nav_w = 212
        c.rect(1, body_y, nav_w - 1, body_h, th.bg, 0)
        c.line(nav_w, body_y, nav_w, body_y + body_h, th.border)

        # Toolbar above config list: + Add, - Delete
        self._pbtn(c, 10, body_y + 8, 28, 24, A_RUN_CFG_ADD, 0, "+", 0, False)
        self._pbtn(c, 42, body_y + 8, 28, 24, A_RUN_CFG_DEL, 0, "−", 0, False)
        c.line(1, body_y + 38, nav_w, body_y + 38, th.border_soft)

        var ly = body_y + 44
        self.rc_edit_sel = clamp_int(self.rc_edit_sel, 0, max(0, len(self.run_configs) - 1))
        for ci in range(len(self.run_configs)):
            var rc = self.run_configs[ci].copy()
            var sel = ci == self.rc_edit_sel
            if sel:
                c.rect(8, ly, nav_w - 16, 28, th.active, 5)
                c.rect(8, ly + 5, 3, 18, th.accent, 1)
            var ic = icons.ICON_TEST if rc.kind == RC_TEST else (icons.ICON_BUILD if rc.kind == RC_BUILD else icons.ICON_RUN)
            var ic_col = th.accent if rc.kind == RC_TEST else (th.warning if rc.kind == RC_BUILD else th.success)
            icons.draw_icon(c, ic, 22, ly + 14, 12, ic_col)
            c.text(rc.name, 34, ly, nav_w - 48, 28, 12.0, 600 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(8, ly, nav_w - 16, 28, A_RUN_CFG_SELECT, ci))
            ly += 30

        # Right pane: edit selected RunConfig
        var rx = nav_w + 18
        var rw = pw - rx - 18
        var fy = body_y + 14
        if self.rc_edit_sel < len(self.run_configs):
            var cur = self.run_configs[self.rc_edit_sel].copy()
            # Name
            c.text(self._tr("Name"), rx, fy, rw, 18, 11.5, 600, th.text_soft, LEFT | VCENTER)
            fy += 20
            c.rect(rx, fy, rw, 28, th.editor_bg, 6)
            c.outline(rx, fy, rw, 28, th.accent if self.rc_edit_focus == 1 else th.border, 6)
            c.text(cur.name, rx + 9, fy, rw - 18, 28, 12.0, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            if self.rc_edit_focus == 1 and (self.frame_no // 30) % 2 == 0:
                c.rect(min(rx + rw - 8, rx + 9 + c.text_w(cur.name, 12.0, 500) + 1), fy + 6, 2, 16, th.accent, 1)
            self.popup_hits.append(Hit(rx, fy, rw, 28, A_RUN_CFG_FIELD, 1))
            fy += 36

            # Kind & Optimization
            c.text(self._tr("Configuration Type & Mode"), rx, fy, rw, 18, 11.5, 600, th.text_soft, LEFT | VCENTER)
            fy += 22
            var kw = (rw - 12) // 3
            self._pbtn(c, rx, fy, kw, 26, A_RUN_CFG_KIND, RC_RUN, self._tr("Run File"), 0, cur.kind == RC_RUN)
            self._pbtn(c, rx + kw + 6, fy, kw, 26, A_RUN_CFG_KIND, RC_TEST, self._tr("Mojo Test"), 0, cur.kind == RC_TEST)
            self._pbtn(c, rx + (kw + 6) * 2, fy, rw - (kw + 6) * 2, 26, A_RUN_CFG_KIND, RC_BUILD, self._tr("Build Binary"), 0, cur.kind == RC_BUILD)
            fy += 32
            var hw = (rw - 8) // 2
            self._pbtn(c, rx, fy, hw, 26, A_RUN_CFG_OPT, 0, "Debug (-O0 -g1)", 0, not cur.release)
            self._pbtn(c, rx + hw + 8, fy, rw - hw - 8, 26, A_RUN_CFG_OPT, 1, "Release (-O3)", 0, cur.release)
            fy += 36

            # Script Path
            c.text(self._tr("Script path (leave blank for current file)"), rx, fy, rw, 18, 11.5, 600, th.text_soft, LEFT | VCENTER)
            fy += 20
            c.rect(rx, fy, rw, 28, th.editor_bg, 6)
            c.outline(rx, fy, rw, 28, th.accent if self.rc_edit_focus == 2 else th.border, 6)
            if cur.script_path.byte_length() == 0:
                c.text(self._tr("<Current active file>"), rx + 9, fy, rw - 18, 28, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            else:
                c.text(cur.script_path, rx + 9, fy, rw - 18, 28, 11.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            if self.rc_edit_focus == 2 and (self.frame_no // 30) % 2 == 0:
                c.rect(min(rx + rw - 8, rx + 9 + c.text_w(cur.script_path, 11.5, 400, FONT_MONO) + 1), fy + 6, 2, 16, th.accent, 1)
            self.popup_hits.append(Hit(rx, fy, rw, 28, A_RUN_CFG_FIELD, 2))
            fy += 36

            # Program Arguments
            c.text(self._tr("Parameters / Test filter"), rx, fy, rw, 18, 11.5, 600, th.text_soft, LEFT | VCENTER)
            fy += 20
            c.rect(rx, fy, rw, 28, th.editor_bg, 6)
            c.outline(rx, fy, rw, 28, th.accent if self.rc_edit_focus == 3 else th.border, 6)
            if cur.args.byte_length() == 0:
                c.text(self._tr("Optional CLI arguments..."), rx + 9, fy, rw - 18, 28, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            else:
                c.text(cur.args, rx + 9, fy, rw - 18, 28, 11.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            if self.rc_edit_focus == 3 and (self.frame_no // 30) % 2 == 0:
                c.rect(min(rx + rw - 8, rx + 9 + c.text_w(cur.args, 11.5, 400, FONT_MONO) + 1), fy + 6, 2, 16, th.accent, 1)
            self.popup_hits.append(Hit(rx, fy, rw, 28, A_RUN_CFG_FIELD, 3))
            fy += 36

            # Working Directory
            c.text(self._tr("Working directory (leave blank for project root)"), rx, fy, rw, 18, 11.5, 600, th.text_soft, LEFT | VCENTER)
            fy += 20
            c.rect(rx, fy, rw, 28, th.editor_bg, 6)
            c.outline(rx, fy, rw, 28, th.accent if self.rc_edit_focus == 4 else th.border, 6)
            if cur.work_dir.byte_length() == 0:
                c.text(self._tr("<Project root>"), rx + 9, fy, rw - 18, 28, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            else:
                c.text(cur.work_dir, rx + 9, fy, rw - 18, 28, 11.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            if self.rc_edit_focus == 4 and (self.frame_no // 30) % 2 == 0:
                c.rect(min(rx + rw - 8, rx + 9 + c.text_w(cur.work_dir, 11.5, 400, FONT_MONO) + 1), fy + 6, 2, 16, th.accent, 1)
            self.popup_hits.append(Hit(rx, fy, rw, 28, A_RUN_CFG_FIELD, 4))

        c.line(1, ph - foot_h, pw - 1, ph - foot_h, th.border)
        var rc_can = self._tr("Cancel")
        var rc_sav = self._tr("Save & Select")
        var rc_cw = max(84, c.text_w(rc_can, 12.0, 500) + 26)
        var rc_sw = max(124, c.text_w(rc_sav, 12.0, 600) + 28)
        self._pbtn(c, pw - 16 - rc_sw - 8 - rc_cw, ph - 38, rc_cw, 28, A_RUN_CFG_CLOSE, 0, rc_can, 0, False)
        self._pbtn(c, pw - 16 - rc_sw, ph - 38, rc_sw, 28, A_RUN_CFG_SAVE, 0, rc_sav, 1, False)

    def _draw_notifications_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm Right-Side Notifications Drawer."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.draw_icon(c, icons.ICON_BELL, 22, 20, 13, th.accent)
        c.text(self._tr("Notifications"), 36, 8, pw - 140, 24, 13.0, 700, th.text, LEFT | VCENTER)
        var clr_lbl = self._tr("Clear All")
        var clr_w = max(72, c.text_w(clr_lbl, 11.0, 500) + 18)
        if len(self.notifs) > 0:
            self._pbtn(c, pw - 38 - clr_w, 8, clr_w, 24, A_NOTIF_CLEAR, 0, clr_lbl, 0, False)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 32, 8, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 20, 20, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 32, 8, 24, 24, A_DLG_CANCEL, 0))
        c.line(1, 38, pw - 1, 38, th.border_soft)

        if len(self.notifs) == 0:
            c.text(self._tr("No notifications"), 16, 56, pw - 32, 24, 12.0, 400, th.text_dim, CENTER | VCENTER)
            return
        var yy = 46
        var shown = min(len(self.notifs), 8)
        for ni in range(shown):
            var nf = self.notifs[ni].copy()
            var dc = th.accent
            if nf.kind == 1:
                dc = th.success
            elif nf.kind == 2:
                dc = th.warning
            elif nf.kind == 3:
                dc = th.error
            var clickable = nf.action != 0
            var hov_n = clickable and self.popup_mx >= 10 and self.popup_mx < pw - 10 and self.popup_my >= yy and self.popup_my < yy + 42
            c.rect(10, yy, pw - 20, 42, th.hover if hov_n else th.bg, 6)
            c.outline(10, yy, pw - 20, 42, th.accent if hov_n else th.border_soft, 6)
            c.circle(22, yy + 14, 4, dc)
            c.text(nf.title, 34, yy + 4, pw - 54, 18, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
            if nf.detail.byte_length() > 0:
                c.text(nf.detail, 34, yy + 22, pw - 54, 16, 11.0, 400, th.accent if clickable else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            if clickable:
                self.popup_hits.append(Hit(10, yy, pw - 20, 42, nf.action, 0))
            yy += 46

    def _draw_update_dialog(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm-style IDE Update dialog with release notes, download progress & restart."""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        # Header
        icons.logo(c, 34, 34, 32)
        c.text(self._tr("moJoJo Update"), 58, 16, pw - 110, 22, 15.0, 700, th.text, LEFT | VCENTER | ELLIPSIS)
        var rel = self.updater.release.copy()
        var sub_hdr = (APP_VERSION + "  →  " + rel.version) if rel.version.byte_length() > 0 else (self._tr("Current version:") + " " + APP_VERSION)
        if rel.published_date.byte_length() > 0:
            sub_hdr += "   •   " + rel.published_date
        if rel.prerelease:
            sub_hdr += "   (" + self._tr("Pre-release") + ")"
        c.text(sub_hdr, 58, 38, pw - 110, 18, 11.5, 500, th.accent, LEFT | VCENTER | ELLIPSIS)

        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 14, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 26, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 14, 24, 24, A_UPDATE_LATER, 0))
        c.line(1, 64, pw - 1, 64, th.border_soft)

        # Section title + GitHub link
        c.text(self._tr("What's New"), 20, 74, pw - 220, 20, 12.5, 600, th.text, LEFT | VCENTER)
        var gh_lbl = self._tr("View release notes on GitHub")
        var gh_w = min(220, c.text_w(gh_lbl, 11.5, 500) + 12)
        var gh_x = pw - 20 - gh_w
        var gh_hov = self.popup_mx >= gh_x and self.popup_mx < gh_x + gh_w and self.popup_my >= 74 and self.popup_my < 94
        c.text(gh_lbl, gh_x, 74, gh_w, 20, 11.5, 500, th.accent if not gh_hov else th.text, RIGHT | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(gh_x, 74, gh_w, 20, A_UPDATE_OPEN_GH, 0))

        # Scrollable Release Notes box
        var foot_h = 54
        var status_h = 56
        var box_x = 20
        var box_y = 98
        var box_w = pw - 40
        var box_h = max(90, ph - box_y - foot_h - status_h - 12)
        c.rect(box_x, box_y, box_w, box_h, th.bg, 7)
        c.outline(box_x, box_y, box_w, box_h, th.border_soft, 7)

        var notes_src = rel.notes if rel.notes.byte_length() > 0 else self._tr("No release notes provided.")
        var chars_per_line = max(36, (box_w - 28) // 7)
        var nlines = format_release_notes_lines(notes_src, chars_per_line)
        var row_h = 20
        var vis_rows = max(1, (box_h - 14) // row_h)
        var max_scr = max(0, len(nlines) - vis_rows)
        self.update_notes_scroll = clamp_int(self.update_notes_scroll, 0, max_scr)

        c.clip(box_x + 4, box_y + 4, box_w - 8, box_h - 8)
        var ny = box_y + 8
        for li in range(self.update_notes_scroll, min(len(nlines), self.update_notes_scroll + vis_rows + 1)):
            var ln_txt = nlines[li]
            if ln_txt.byte_length() > 0:
                c.text(ln_txt, box_x + 12, ny, box_w - 28, row_h, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            ny += row_h
        c.unclip()
        if max_scr > 0:
            var sb_h = max(20, (box_h - 12) * vis_rows // len(nlines))
            var sb_y = box_y + 6 + (box_h - 12 - sb_h) * self.update_notes_scroll // max_scr
            c.rect(box_x + box_w - 6, sb_y, 3, sb_h, with_alpha(th.text_dim, 150), 2)

        # Status / Progress area
        var st_y = box_y + box_h + 10
        if self.updater.state == UPD_DOWNLOADING_SUMS or self.updater.state == UPD_DOWNLOADING:
            var pct = self.updater.progress_percent()
            var ptxt = self._tr("Downloading checksums...")
            if self.updater.state == UPD_DOWNLOADING:
                var tot_sz = self.updater.total if self.updater.total > 0 else self.updater.selected_asset_size()
                ptxt = self._tr("Downloading update...") + "  " + format_bytes(self.updater.downloaded)
                if tot_sz > 0:
                    ptxt += " / " + format_bytes(tot_sz) + " (" + String(pct) + "%)"
            c.text(ptxt, box_x, st_y, box_w, 20, 11.5, 500, th.accent, LEFT | VCENTER | ELLIPSIS)
            var bar_y = st_y + 24
            c.rect(box_x, bar_y, box_w, 8, th.surface, 4)
            var fill_w = (box_w * pct) // 100 if pct > 0 else min(box_w, 32)
            c.rect(box_x, bar_y, fill_w, 8, th.accent, 4)
        elif self.updater.state == UPD_READY:
            icons.draw_icon(c, icons.ICON_CHECK, box_x + 8, st_y + 16, 14, th.success)
            c.text(self._tr("Verified (SHA-256) — ready to install"), box_x + 22, st_y + 6, box_w - 22, 20, 12.0, 600, th.success, LEFT | VCENTER | ELLIPSIS)
        elif self.updater.state == UPD_ERROR:
            icons.draw_icon(c, icons.ICON_ERROR, box_x + 8, st_y + 16, 14, th.error)
            c.text(self._tr(self.updater.error_msg), box_x + 22, st_y + 4, box_w - 22, 34, 11.5, 500, th.error, LEFT | VCENTER | WRAP | ELLIPSIS)
        elif self.updater.state == UPD_CHECKING:
            c.text(self._tr("Checking for updates..."), box_x, st_y + 8, box_w, 20, 12.0, 500, th.accent, LEFT | VCENTER)
        else:
            var pkg_info = self.updater.selected_asset_name()
            var pkg_sz = self.updater.selected_asset_size()
            if pkg_sz > 0:
                pkg_info += "  (" + format_bytes(pkg_sz) + ")"
            c.text(pkg_info, box_x, st_y + 8, box_w, 20, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

        # Footer buttons
        c.line(1, ph - foot_h, pw - 1, ph - foot_h, th.border_soft)
        var by = ph - 40
        if rel.version.byte_length() > 0:
            var ign_lbl = self._tr("Ignore This Update")
            var ign_w = max(124, c.text_w(ign_lbl, 11.5, 500) + 22)
            self._pbtn(c, 20, by, ign_w, 28, A_UPDATE_IGNORE, 0, ign_lbl, 0, False)

        if self.updater.state == UPD_DOWNLOADING or self.updater.state == UPD_DOWNLOADING_SUMS:
            var lat_lbl = self._tr("Remind Me Later")
            var can_lbl = self._tr("Cancel")
            var lat_w = max(116, c.text_w(lat_lbl, 12.0, 500) + 24)
            var can_w = max(84, c.text_w(can_lbl, 12.0, 500) + 24)
            self._pbtn(c, pw - 20 - lat_w, by, lat_w, 28, A_UPDATE_LATER, 0, lat_lbl, 0, False)
            self._pbtn(c, pw - 20 - lat_w - 8 - can_w, by, can_w, 28, A_UPDATE_CANCEL, 0, can_lbl, 0, False)
        else:
            var pri_lbl = self._tr("Update and Restart")
            var pri_act = A_UPDATE_START
            if self.updater.state == UPD_READY:
                pri_lbl = self._tr("Restart Now")
                pri_act = A_UPDATE_RESTART
            elif self.updater.state == UPD_ERROR:
                pri_lbl = self._tr("Retry")
                pri_act = A_UPDATE_START if rel.version.byte_length() > 0 else A_UPDATE_CHECK
            var pri_w = max(144, c.text_w(pri_lbl, 12.0, 600) + 26)
            var lat_lbl = self._tr("Remind Me Later")
            var lat_w = max(116, c.text_w(lat_lbl, 12.0, 500) + 24)
            self._pbtn(c, pw - 20 - pri_w, by, pri_w, 28, pri_act, 0, pri_lbl, 1, False)
            self._pbtn(c, pw - 20 - pri_w - 8 - lat_w, by, lat_w, 28, A_UPDATE_LATER, 0, lat_lbl, 0, False)

    def _draw_goto(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Go to Line"), 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_GOTO_CLOSE, 0))
        c.rect(20, 46, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 46, pw - 40, 30, th.accent, 6)
        if self.goto_text.byte_length() == 0:
            c.text(self._tr("Line or line:column"), 29, 46, pw - 58, 30, 12.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.goto_text, 29, 46, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER)
        if (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 28, 29 + c.text_w(self.goto_text, 12.5, 400) + 1)
            c.rect(cx, 52, 2, 18, th.accent, 1)
        self.popup_hits.append(Hit(20, 46, pw - 40, 30, A_GOTO_FIELD, 0))
        var hint = self.goto_msg if self.goto_msg.byte_length() > 0 else (self._tr("Lines 1 – ") + String(scintilla.get_line_count()))
        c.text(hint, 20, 82, pw - 40, 18, 11.0, 400, th.warning if self.goto_msg.byte_length() > 0 else th.text_dim, LEFT | VCENTER)
        var gt_can = self._tr("Cancel")
        var gt_go = self._tr("Go")
        var gt_cw = max(84, c.text_w(gt_can, 12.0, 500) + 26)
        var gt_gw = max(84, c.text_w(gt_go, 12.0, 500) + 28)
        self._pbtn(c, 20, ph - 38, gt_cw, 26, A_GOTO_CLOSE, 0, gt_can, 0, False)
        self._pbtn(c, pw - 20 - gt_gw, ph - 38, gt_gw, 26, A_GOTO_APPLY, 0, gt_go, 1, False)

    def _draw_complete(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        var yy = 6
        var doc_h = 84
        var max_rows = max(1, (ph - doc_h - 8) // 24)
        var total_c = len(self.complete_items)
        var has_sb = total_c > max_rows
        self.complete_scroll = clamp_int(self.complete_scroll, 0, max(0, total_c - max_rows))
        var row_w = pw - (14 if has_sb else 8)
        for k in range(self.complete_scroll, min(total_c, self.complete_scroll + max_rows)):
            var s = self.complete_items[k].copy()
            var sel = self.popup_hot == k
            if sel:
                c.rect(4, yy, row_w, 24, th.active, 5)
            var ks = "f"
            var kc = th.syn_func
            if s.path == "Live Template":
                ks = "T"
                kc = th.accent
            elif s.path == "Postfix":
                ks = "P"
                kc = th.success
            elif s.kind == SYM_STRUCT:
                ks = "S"
                kc = th.syn_type
            elif s.kind == SYM_VAR:
                ks = "v"
                kc = th.syn_self
            elif s.kind == SYM_ALIAS:
                ks = "c"
                kc = th.syn_decorator
            elif s.kind == SYM_MODULE:
                ks = "m"
                kc = th.warning
            c.rect(10, yy + 5, 14, 14, with_alpha(kc, 48), 4)
            c.text(ks, 10, yy + 5, 14, 14, 10.0, 700, kc, CENTER | VCENTER)
            c.text(s.name, 30, yy, 180, 24, 12.0, 600 if sel else 500, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            var detail = s.signature if s.signature.byte_length() > 0 else s.path
            c.text(detail, 214, yy, max(20, 4 + row_w - 220), 24, 10.5, 400, th.text_soft if sel else th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            self.popup_hits.append(Hit(4, yy, row_w, 24, A_COMPLETE_PICK, k))
            yy += 24
        if has_sb:
            var track_h = max(20, ph - doc_h - 12)
            var thumb_h = max(20, track_h * max_rows // total_c)
            var thumb_y = 6 + (track_h - thumb_h) * self.complete_scroll // max(1, total_c - max_rows)
            c.rect(pw - 7, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 150), 2)
        # PyCharm Quick-Documentation preview for the highlighted package/function!
        var dy = ph - doc_h
        c.rect(1, dy, pw - 2, doc_h - 1, th.bg, 7)
        c.rect(1, dy, pw - 2, 8, th.bg, 0)
        c.line(1, dy, pw - 1, dy, th.border)
        if self.popup_hot >= 0 and self.popup_hot < len(self.complete_items):
            var sel = self.complete_items[self.popup_hot].copy()
            var ssig = sel.signature if sel.signature.byte_length() > 0 else sel.name
            self._draw_colored_sig(c, ssig, 12, dy + 6, pw - 24, 18, 11.0)
            var dtxt = self._tr(sel.doc) if sel.line == 0 else sel.doc
            if dtxt.byte_length() == 0:
                dtxt = self._tr("Defined in ") + sel.path
            c.text(dtxt, 12, dy + 25, pw - 24, 36, 11.0, 400, th.text_soft, LEFT | WRAP)
        c.line(10, ph - 21, pw - 10, ph - 21, th.border_soft)
        var ctx_lbl = self._tr("Tab / Enter to insert  •  Up/Down to browse docs  •  Esc to close")
        if self.complete_ctx == 1:
            ctx_lbl = self._tr("Mojo packages & modules  •  Tab / Enter to insert")
        elif self.complete_ctx == 2:
            ctx_lbl = self._tr("Package exports  •  Tab / Enter to insert")
        elif self.complete_ctx == 3:
            ctx_lbl = self._tr("Members & methods  •  Tab / Enter to insert")
        c.text(ctx_lbl, 12, ph - 19, pw - 24, 16, 10.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

    def _draw_sig(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        """PyCharm Parameter Info (Ctrl+P) with bold accented active-parameter pill!"""
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        var sig = self.sig_sym.signature
        var lp = str_find(sig, "(")
        var rp = str_find_from(sig, ")", lp + 1) if lp >= 0 else -1
        if lp >= 0 and rp > lp:
            var head = substr(sig, 0, lp + 1)
            var inner = substr(sig, lp + 1, rp)
            var tail = substr(sig, rp, sig.byte_length())
            var xf = Float32(12)
            var lim = Float32(pw - 12)
            var hw = c.text_w_f(head, 12.0, 500, FONT_MONO)
            c.text_f(head, xf, Float32(8), min(hw + Float32(2.0), max(Float32(1.0), lim - xf)), Float32(22), 12.0, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            xf += hw
            # Split top-level comma-separated parameters
            var p_idx = 0
            var ps = 0
            var depth = 0
            var n_in = inner.byte_length()
            var ip = inner.unsafe_ptr()
            for k in range(n_in + 1):
                var ch = Int(ip[unsafe_offset=k]) if k < n_in else 44
                if ch == 91 or ch == 40:
                    depth += 1
                elif ch == 93 or ch == 41:
                    depth = max(0, depth - 1)
                elif ch == 44 and depth == 0:
                    var part = substr(inner, ps, k)
                    var is_act = p_idx == self.sig_arg
                    var pw_t = c.text_w_f(part, 12.0, 700 if is_act else 400, FONT_MONO)
                    if is_act and xf < lim:
                        c.rect(Int(xf) - 2, 9, min(Int(pw_t) + 5, max(10, Int(lim - xf) + 2)), 20, with_alpha(th.accent, 36), 4)
                    if xf < lim:
                        c.text_f(part, xf, Float32(8), min(pw_t + Float32(2.0), max(Float32(1.0), lim - xf)), Float32(22), 12.0, 700 if is_act else 400, th.accent if is_act else th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                    xf += pw_t
                    if k < n_in and xf < lim:
                        var cw = c.text_w_f(",", 12.0, 400, FONT_MONO)
                        c.text_f(",", xf, Float32(8), cw + Float32(1.0), Float32(22), 12.0, 400, th.text_dim, LEFT | VCENTER, FONT_MONO)
                        xf += cw
                    ps = k + 1
                    p_idx += 1
            if xf < lim:
                c.text_f(tail, xf, Float32(8), max(Float32(1.0), lim - xf), Float32(22), 12.0, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        else:
            self._draw_colored_sig(c, sig, 12, 8, pw - 24, 22, 12.0)
        c.text(self._tr("arg ") + String(self.sig_arg + 1) + "  •  " + file_name(self.sig_sym.path) + ":" + String(self.sig_sym.line), 12, 30, pw - 24, 18, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

    def _draw_colored_sig(self, c: Canvas, sig: String, x0: Int, y: Int, max_w: Int, h: Int, size: Float32, family: Int = FONT_MONO) -> None:
        """Render a Mojo signature/line with PyCharm-style syntax coloring (keywords, strings, comments, numbers, types)."""
        var th = self.theme.copy()
        var xf = Float32(x0)
        var lim = Float32(x0 + max_w)
        var yf = Float32(y)
        var hf = Float32(h)
        var n = sig.byte_length()
        var p = sig.unsafe_ptr()
        var i = 0
        var expect_name = 0  # 1 = func, 2 = struct/type
        while i < n and xf < lim:
            var ch = Int(p[i])
            if ch == 35:  # '#' line comment to end
                var tok = substr(sig, i, n)
                c.text_f(tok, xf, yf, max(Float32(1.0), lim - xf), hf, size, 400, th.syn_comment, LEFT | VCENTER | ELLIPSIS, family)
                break
            elif ch == 34 or ch == 39:  # string literal
                var j = i + 1
                while j < n:
                    var cj = Int(p[j])
                    if cj == 92 and j + 1 < n:
                        j += 2
                        continue
                    j += 1
                    if cj == ch:
                        break
                var tok = substr(sig, i, j)
                var tw = c.text_w_f(tok, size, 400, family)
                c.text_f(tok, xf, yf, min(tw + Float32(2.0), lim - xf), hf, size, 400, th.syn_string, LEFT | VCENTER | ELLIPSIS, family)
                xf += tw
                i = j
            elif ch >= 48 and ch <= 57:  # number literal
                var j = i + 1
                while j < n:
                    var cj = Int(p[j])
                    if _is_id_char(cj) or cj == 46:
                        j += 1
                    else:
                        break
                var tok = substr(sig, i, j)
                var tw = c.text_w_f(tok, size, 400, family)
                c.text_f(tok, xf, yf, min(tw + Float32(2.0), lim - xf), hf, size, 400, th.syn_number, LEFT | VCENTER | ELLIPSIS, family)
                xf += tw
                i = j
            elif ch == 64 and i + 1 < n and _is_id_char(Int(p[i + 1])):  # @decorator
                var j = i + 2
                while j < n and _is_id_char(Int(p[j])):
                    j += 1
                var tok = substr(sig, i, j)
                var tw = c.text_w_f(tok, size, 500, family)
                c.text_f(tok, xf, yf, min(tw + Float32(2.0), lim - xf), hf, size, 500, th.syn_decorator, LEFT | VCENTER | ELLIPSIS, family)
                xf += tw
                i = j
            elif _is_id_char(ch):
                var j = i + 1
                while j < n and _is_id_char(Int(p[j])):
                    j += 1
                var tok = substr(sig, i, j)
                var col = th.text
                var weight = 400
                if (
                    tok == "def"
                    or tok == "fn"
                    or tok == "struct"
                    or tok == "trait"
                    or tok == "enum"
                    or tok == "comptime"
                    or tok == "alias"
                    or tok == "mut"
                    or tok == "var"
                    or tok == "let"
                    or tok == "raises"
                    or tok == "return"
                    or tok == "from"
                    or tok == "import"
                    or tok == "if"
                    or tok == "elif"
                    or tok == "else"
                    or tok == "for"
                    or tok == "in"
                    or tok == "while"
                    or tok == "None"
                    or tok == "True"
                    or tok == "False"
                    or tok == "package"
                    or tok == "module"
                ):
                    col = th.syn_keyword
                    weight = 600
                    if tok == "def" or tok == "fn":
                        expect_name = 1
                    elif tok == "struct" or tok == "trait" or tok == "enum":
                        expect_name = 2
                elif expect_name == 1:
                    col = th.syn_func
                    weight = 600
                    expect_name = 0
                elif expect_name == 2:
                    col = th.syn_type
                    weight = 600
                    expect_name = 0
                elif tok == "self":
                    col = th.syn_self
                elif ch >= 65 and ch <= 90:
                    col = th.syn_type
                var tw = c.text_w_f(tok, size, weight, family)
                c.text_f(tok, xf, yf, min(tw + Float32(2.0), lim - xf), hf, size, weight, col, LEFT | VCENTER | ELLIPSIS, family)
                xf += tw
                i = j
            else:
                var j = i + 1
                while j < n:
                    var cj = Int(p[j])
                    if _is_id_char(cj) or cj == 35 or cj == 34 or cj == 39 or cj == 64:
                        break
                    j += 1
                var tok = substr(sig, i, j)
                var tw = c.text_w_f(tok, size, 400, family)
                c.text_f(tok, xf, yf, min(tw + Float32(2.0), lim - xf), hf, size, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS, family)
                xf += tw
                i = j

    def _draw_hover(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        # Exact PyCharm Hover Quick-Doc Card: module row + syntax-colored signature + docstring!
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var mod_lbl = self.hover_mod if self.hover_mod.byte_length() > 0 else file_name(self.hover_sym.path)
        if mod_lbl.byte_length() == 0:
            mod_lbl = "mojo"
        icons.draw_icon(c, icons.ICON_FOLDER, 22, 22, 13, th.text_soft)
        var has_loc = self.hover_sym.line > 0 and host.fs_exists(self.hover_sym.path)
        var ltxt = (":" + String(self.hover_sym.line)) if has_loc else ""
        var lw = (c.text_w(ltxt, 11.0, 400, FONT_MONO) + 4) if has_loc else 0
        c.text(mod_lbl, 34, 11, max(40, pw - 52 - lw), 22, 12.0, 600, th.accent, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if has_loc:
            c.text(ltxt, pw - lw - 14, 11, lw, 22, 11.0, 400, th.text_dim, RIGHT | VCENTER, FONT_MONO)
        # Syntax-colored signature line (exact PyCharm style!)
        var sig = self.hover_sym.signature if self.hover_sym.signature.byte_length() > 0 else self.hover_sym.name
        self._draw_colored_sig(c, sig, 16, 40, pw - 68, 24, 12.5)
        # Quick jump-to-def button on right of card
        if self.hover_sym.line > 0 and host.fs_exists(self.hover_sym.path):
            var jhov = self.popup_hot == len(self.popup_hits)
            if jhov:
                c.rect(pw - 38, 38, 26, 26, th.hover, 6)
            icons.draw_icon(c, icons.ICON_CHEV_RIGHT, pw - 25, 51, 11, th.text_soft)
            self.popup_hits.append(Hit(pw - 38, 38, 26, 26, A_GOTO_DEF, 0))
        var doc_lim_h = ph - 84 - (34 if self.hover_has_qf else 0)
        if self.hover_sym.doc.byte_length() > 0:
            c.line(14, 70, pw - 14, 70, th.border_soft)
            c.text(self.hover_sym.doc, 16, 76, pw - 32, max(18, doc_lim_h), 11.5, 400, th.text_soft, LEFT | WRAP)
        if self.hover_has_qf:
            var qy = ph - 34
            c.rect(1, qy, pw - 2, 33, th.bg, 9)
            c.rect(1, qy, pw - 2, 10, th.bg, 0)
            c.line(1, qy, pw - 1, qy, th.border_soft)
            var qf_lbl = self._tr(self.hover_qf.title)
            var more_lbl = self._tr("More actions...")
            var more_w = c.text_w(more_lbl, 11.0, 500) + 16
            var qf_w = min(max(100, c.text_w(qf_lbl, 11.5, 600) + 34), max(100, pw - more_w - 28))
            var qhov = self.popup_hot == len(self.popup_hits)
            if qhov:
                c.rect(10, qy + 4, qf_w, 25, th.hover, 5)
            icons.draw_icon(c, icons.ICON_LIGHTBULB, 22, qy + 16, 12, th.warning)
            c.text(qf_lbl, 33, qy + 4, qf_w - 26, 25, 11.5, 600, th.accent, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(10, qy + 4, qf_w, 25, A_HOVER_QUICKFIX, 0))
            var mhov = self.popup_hot == len(self.popup_hits)
            if mhov:
                c.rect(pw - 10 - more_w, qy + 4, more_w, 25, th.hover, 5)
            c.text(more_lbl, pw - 10 - more_w, qy + 4, more_w, 25, 11.0, 500, th.text_soft, CENTER | VCENTER)
            self.popup_hits.append(Hit(pw - 10 - more_w, qy + 4, more_w, 25, A_QUICK_FIX, 0))

    def _draw_rename(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Rename Symbol"), 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_RENAME_CLOSE, 0))
        var prompt = self._tr("Rename \"") + self.rename_old + self._tr("\" in .mojo files:")
        if self.rename_local >= 0:
            var label = self._tr("Local variable")
            if self.rename_kind == LOCAL_PARAM:
                label = self._tr("Parameter in this function")
            elif self.rename_kind == LOCAL_IMPORT:
                label = self._tr("Import alias")
            prompt = label + "  " + self.rename_old + "  ·  " + usage_count(self.rename_count - 1, self.settings.russian)
        c.text(prompt, 20, 42, pw - 40, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        c.rect(20, 66, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 66, pw - 40, 30, th.accent, 6)
        c.text(self.rename_text, 29, 66, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 28, 29 + c.text_w(self.rename_text, 12.5, 400) + 1)
            c.rect(cx, 72, 2, 18, th.accent, 1)
        self.popup_hits.append(Hit(20, 66, pw - 40, 30, A_RENAME_FIELD, 0))
        if self.rename_msg.byte_length() > 0:
            c.text(self.rename_msg, 20, 102, pw - 40, 18, 11.0, 400, th.warning, LEFT | VCENTER | ELLIPSIS)
        elif self.rename_kind == LOCAL_PARAM:
            c.text(self._tr("Keyword arguments at call sites are unchanged"), 20, 102, pw - 40, 18, 11.0, 400, th.warning, LEFT | VCENTER | ELLIPSIS)
        var rn_can = self._tr("Cancel")
        var rn_ok = self._tr("Refactor")
        var rn_cw = max(84, c.text_w(rn_can, 12.0, 500) + 26)
        var rn_ow = max(96, c.text_w(rn_ok, 12.0, 500) + 28)
        self._pbtn(c, 20, ph - 38, rn_cw, 26, A_RENAME_CLOSE, 0, rn_can, 0, False)
        self._pbtn(c, pw - 20 - rn_ow, ph - 38, rn_ow, 26, A_RENAME_APPLY, 0, rn_ok, 1, False)

    def _draw_clone(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text(self._tr("Clone Git Repository"), 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_CLONE_CLOSE, 0))
        c.rect(20, 48, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 48, pw - 40, 30, th.accent, 6)
        if self.clone_text.byte_length() == 0:
            c.text("https://github.com/user/repo.git", 29, 48, pw - 58, 30, 12.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.clone_text, 29, 48, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(20, 48, pw - 40, 30, A_CLONE_FIELD, 0))
        var hint = self.clone_msg if self.clone_msg.byte_length() > 0 else self._tr("Clones into the last project folder.")
        c.text(hint, 20, 84, pw - 40, 18, 11.0, 400, th.accent if self.clone_busy else th.text_dim, LEFT | VCENTER | ELLIPSIS)
        var cl_can = self._tr("Cancel")
        var cl_ok = self._tr("Clone")
        var cl_cw = max(84, c.text_w(cl_can, 12.0, 500) + 26)
        var cl_ow = max(96, c.text_w(cl_ok, 12.0, 500) + 28)
        self._pbtn(c, 20, ph - 38, cl_cw, 26, A_CLONE_CLOSE, 0, cl_can, 0, False)
        self._pbtn(c, pw - 20 - cl_ow, ph - 38, cl_ow, 26, A_CLONE_APPLY, 0, cl_ok, 1, False)

    def _draw_about(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.logo(c, 48, 48, 48)
        c.text("moJoJo", 86, 22, pw - 110, 30, 22.0, 700, th.text, LEFT | VCENTER)
        c.text(self._tr("Version ") + APP_VERSION + self._tr("  (Release)"), 86, 52, pw - 110, 20, 12.0, 500, th.accent, LEFT | VCENTER)
        c.line(24, 92, pw - 24, 92, th.border_soft)
        c.text(self._tr("Native Mojo IDE for Windows x64."), 24, 106, pw - 48, 22, 12.5, 600, th.text, LEFT | VCENTER)
        c.text(self._tr("UI, editor glue, index, Git & palette written in Mojo."), 24, 130, pw - 48, 20, 12.0, 400, th.text_soft, LEFT | VCENTER)
        c.text(self._tr("Host: C++ Direct2D / DirectWrite / ConPTY / Scintilla 5.7"), 24, 152, pw - 48, 20, 11.5, 400, th.text_soft, LEFT | VCENTER)
        c.text(self._tr("Mojo 1.4  •  Scintilla BSD License"), 24, 178, pw - 48, 18, 11.0, 400, th.text_dim, LEFT | VCENTER)
        var ab_cls = self._tr("Close")
        var ab_upd = self._tr("Check for Updates...")
        var ab_cw = max(84, c.text_w(ab_cls, 12.0, 500) + 24)
        var ab_uw = max(136, c.text_w(ab_upd, 11.5, 500) + 20)
        self._pbtn(c, 24, ph - 46, 94, 30, A_GITHUB, 0, "GitHub", 0, False)
        self._pbtn(c, 126, ph - 46, min(ab_uw, pw - 158 - ab_cw), 30, A_UPDATE_CHECK, 0, ab_upd, 0, False)
        self._pbtn(c, pw - 24 - ab_cw, ph - 46, ab_cw, 30, A_DLG_ABOUT_CLOSE, 0, ab_cls, 1, False)

    # ------------------------------------------------------- welcome window

    def _show_welcome(mut self) -> None:
        if not self.welcome_on:
            if not host.welcome_create(self._tr("Welcome to moJoJo"), 860, 560):
                return
            _load_app_icon()
            self.welcome_on = True
        self._sync_frame_colors()
        host.welcome_show(True)
        host.main_show(False)
        self._draw_welcome()
        self.dirty = True

    def _hide_welcome(mut self) -> None:
        if self.welcome_on:
            host.welcome_show(False)
        self.welcome_on = False
        host.main_show(True)
        self.dirty = True

    def _welcome_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        if btn != 0:
            return
        var idx = find_hit(self.welcome_hits, x, y)
        if idx < 0:
            self.welcome_filter_focus = False
            self._draw_welcome()
            return
        var h = self.welcome_hits[idx].copy()
        if h.action != A_WEL_FILTER:
            self.welcome_filter_focus = False
        if h.action != A_NONE:
            self._dispatch(h.action, h.arg)

    def _draw_welcome(mut self) -> None:
        if not self.welcome_on:
            return
        var buf = List[Int32](length=2, fill=0)
        host.welcome_client_size(buf)
        self.welcome_w = Int(buf[0])
        self.welcome_h = Int(buf[1])
        if self.welcome_w <= 0 or self.welcome_h <= 0:
            return
        self.welcome_hits = List[Hit]()
        self.welcome_drawing = True
        var th = self.theme.copy()
        host.frame_begin(2)
        host.set_surface_bg(2, th.bg)
        var c = Canvas(2, th)
        var ww = self.welcome_w
        var wh = self.welcome_h
        c.rect(0, 0, ww, wh, th.panel)

        # Left sidebar (PyCharm Welcome Screen style!)
        var nav_w = 220
        c.rect(0, 0, nav_w, wh, th.bg)
        c.line(nav_w - 1, 0, nav_w - 1, wh, th.border_soft)
        icons.logo(c, 42, 42, 40)
        c.text("moJoJo", 72, 22, 130, 24, 17.0, 700, th.text, LEFT | VCENTER)
        c.text(APP_VERSION, 72, 46, 130, 16, 11.5, 400, th.text_dim, LEFT | VCENTER)

        var ntabs = List[String]()
        ntabs.append(self._tr("Projects"))
        ntabs.append(self._tr("New Project"))
        ntabs.append(self._tr("Customize"))
        ntabs.append(self._tr("About"))
        for i in range(len(ntabs)):
            var ny = 92 + i * 36
            var sel = self.welcome_tab == i
            var hov = self._cur_hov(12, ny, nav_w - 24, 30)
            if sel:
                c.rect(12, ny, nav_w - 24, 30, th.active, 7)
            elif hov:
                c.rect(12, ny, nav_w - 24, 30, th.hover, 7)
            c.text(ntabs[i], 24, ny, nav_w - 48, 30, 13.0, 600 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER)
            self._add_hit(12, ny, nav_w - 24, 30, A_WEL_TAB, i)

        # Update banner pill on welcome sidebar when a newer release is available
        if self.updater.has_update() and wh >= 380:
            var ub_y = wh - 114
            var ub_ready = self.updater.state == UPD_READY
            var ub_col = th.success if ub_ready else th.accent
            var ub_hov = self._cur_hov(12, ub_y, nav_w - 24, 28)
            c.rect(12, ub_y, nav_w - 24, 28, with_alpha(ub_col, 48 if ub_hov else 28), 7)
            c.outline(12, ub_y, nav_w - 24, 28, with_alpha(ub_col, 140), 7)
            icons.draw_icon(c, icons.ICON_UPDATE, 25, ub_y + 14, 13, ub_col)
            c.text(self._tr("Update ") + self.updater.release.version, 38, ub_y, nav_w - 54, 28, 11.5, 600, ub_col, LEFT | VCENTER | ELLIPSIS)
            self._add_hit(12, ub_y, nav_w - 24, 28, A_UPDATE_OPEN, 0)

        # Keep both language names readable regardless of the current locale.
        if wh >= 336:
            self._btn(c, 16, wh - 76, 90, 28, A_UI_LANGUAGE, 0, "English", 0, 0 if self.settings.russian else 1, True)
            self._btn(c, 114, wh - 76, 90, 28, A_UI_LANGUAGE, 1, "Русский", 0, 1 if self.settings.russian else 0, True)

        # Bottom SDK pill on welcome sidebar
        var sc = th.success if (self.sdk.found and self.sdk.runtime_found) else (th.warning if self.sdk.found else th.error)
        c.circle(24, wh - 24, 4, sc)
        c.text(self._tr("Mojo SDK ready") if self.sdk.found else self._tr("Mojo SDK missing"), 36, wh - 34, nav_w - 48, 20, 11.5, 500, sc, LEFT | VCENTER)
        self._add_hit(12, wh - 38, nav_w - 24, 28, A_START_SDK, 0)

        # Right content area
        var cx = nav_w + 28
        var cw = ww - cx - 28
        if self.welcome_tab == 0:
            # Top action row + filter box (dynamically sized for EN & RU)
            var nf_lbl = self._tr("New File")
            var op_lbl = self._tr("Open")
            var cl_lbl = self._tr("Clone")
            var nf_w = max(92, c.text_w(nf_lbl, 12.5, 600) + 24)
            var op_w = max(80, c.text_w(op_lbl, 12.5, 500) + 24)
            var cl_w = max(96, c.text_w(cl_lbl, 12.5, 500) + 24)
            var btns_w = nf_w + op_w + cl_w + 12
            var flt_w = max(120, cw - btns_w - 12)
            c.rect(cx, 26, flt_w, 30, th.bg, 7)
            c.outline(cx, 26, flt_w, 30, th.accent if self.welcome_filter_focus else th.border, 7)
            icons.draw_icon(c, icons.ICON_SEARCH, cx + 15, 41, 13, th.text_dim)
            if self.welcome_filter.byte_length() == 0:
                c.text(self._tr("Search projects"), cx + 30, 26, max(60, flt_w - 38), 30, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
            else:
                c.text(self.welcome_filter, cx + 30, 26, max(60, flt_w - 38), 30, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            self._add_hit(cx, 26, flt_w, 30, A_WEL_FILTER, 0)

            var bx = ww - 28 - btns_w
            self._btn(c, bx, 26, nf_w, 30, A_START_NEW, 0, nf_lbl, 0, 1, True)
            self._btn(c, bx + nf_w + 6, 26, op_w, 30, A_START_FOLDER, 0, op_lbl, 0, 0, True)
            self._btn(c, bx + nf_w + op_w + 12, 26, cl_w, 30, A_START_CLONE, 0, cl_lbl, 0, 0, True)

            c.line(cx, 72, ww - 28, 72, th.border_soft)
            var rec = recent_list(self.settings)
            var matched = List[Int]()
            var fl = self.welcome_filter.lower()
            for k in range(len(rec)):
                if fl.byte_length() > 0 and str_find(rec[k].lower(), fl) < 0:
                    continue
                matched.append(k)
            var list_y = 88
            var list_h = max(56, wh - list_y - 20)
            var vis_r = max(1, list_h // 56)
            var total_r = len(matched)
            var has_sb = total_r > vis_r
            self.welcome_scroll = clamp_int(self.welcome_scroll, 0, max(0, total_r - vis_r))
            var row_w = cw - (10 if has_sb else 0)
            var ry = list_y
            for mi in range(self.welcome_scroll, min(total_r, self.welcome_scroll + vis_r)):
                var k = matched[mi]
                var p = rec[k]
                var hov = self._cur_hov(cx, ry, row_w, 52)
                if hov:
                    c.rect(cx, ry, row_w, 52, th.hover, 8)
                var nm = file_name(p)
                var bcols = project_badge_colors(nm)
                icons.project_badge(c, cx + 10, ry + 10, 32, project_initials(nm), bcols[0], bcols[1])
                c.text(nm, cx + 54, ry + 6, row_w - 104, 22, 13.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
                c.text(p, cx + 54, ry + 26, row_w - 104, 18, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                if hov:
                    icons.draw_icon(c, icons.ICON_CLOSE, cx + row_w - 20, ry + 26, 11, th.text_soft)
                    self._add_hit(cx + row_w - 34, ry + 12, 28, 28, A_WEL_RECENT_DEL, k)
                self._add_hit(cx, ry, row_w - 36, 52, A_START_RECENT, k)
                ry += 56
            if has_sb:
                var thumb_h = max(24, list_h * vis_r // total_r)
                var thumb_y = list_y + (list_h - thumb_h) * self.welcome_scroll // max(1, total_r - vis_r)
                c.rect(cx + cw - 5, thumb_y, 3, thumb_h, with_alpha(th.text_dim, 145), 2)
            if total_r == 0:
                c.text(self._tr("No recent projects yet."), cx, 140, cw, 28, 14.0, 500, th.text_soft, CENTER | VCENTER)
                c.text(self._tr("Create a file, open a folder, or clone a Git repository to start."), cx, 168, cw, 22, 12.0, 400, th.text_dim, CENTER | VCENTER)
        elif self.welcome_tab == 1:
            c.text(self._tr("New Mojo Project"), cx, 26, cw, 30, 18.0, 700, th.text, LEFT | VCENTER)
            c.line(cx, 66, ww - 28, 66, th.border_soft)
            var tnames = List[String]()
            tnames.append(self._tr("Hello World"))
            tnames.append(self._tr("Benchmark"))
            tnames.append(self._tr("Package (lib + main)"))
            var tdescs = List[String]()
            tdescs.append(self._tr("Minimal Mojo executable entry point (main.mojo)."))
            tdescs.append(self._tr("High-resolution perf_counter_ns timing template."))
            tdescs.append(self._tr("Multi-file project demonstrating relative imports."))
            var ty = 86
            for i in range(3):
                var hov = self._cur_hov(cx, ty, cw, 68)
                c.rect(cx, ty, cw, 68, th.hover if hov else th.bg, 10)
                c.outline(cx, ty, cw, 68, th.accent if hov else th.border, 10)
                icons.project_badge(c, cx + 16, ty + 18, 32, "M", 0xFFFF7234, 0xFF3574F0)
                c.text(tnames[i], cx + 60, ty + 14, cw - 80, 22, 14.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
                c.text(tdescs[i], cx + 60, ty + 36, cw - 80, 18, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                self._add_hit(cx, ty, cw, 68, A_START_TEMPLATE, i)
                ty += 80
            var open_f_lbl = self._tr("Open Existing File...")
            var open_f_w = max(180, c.text_w(open_f_lbl, 12.5, 500) + 46)
            self._btn(c, cx, ty + 8, min(cw, open_f_w), 34, A_START_OPEN, 0, open_f_lbl, icons.ICON_OPEN, 0, True)
        elif self.welcome_tab == 2:
            c.text(self._tr("Customize"), cx, 26, cw, 30, 18.0, 700, th.text, LEFT | VCENTER)
            c.line(cx, 66, ww - 28, 66, th.border_soft)
            c.text(self._tr("Color Theme"), cx, 88, cw, 20, 13.0, 600, th.text, LEFT | VCENTER)
            var t_cols = 3
            var t_bw = max(120, (cw - 16) // t_cols)
            var ty = 116
            for ti in range(theme_count()):
                var tx = cx + (ti % t_cols) * (t_bw + 8)
                var row_y = 116 + (ti // t_cols) * 38
                ty = row_y
                self._btn(c, tx, row_y, t_bw, 30, A_DLG_THEME_NEXT, ti, theme_name(ti), 0, 1 if self.settings.theme == ti else 0, True)
            var fy = ty + 52
            var fs_lbl = self._tr("Editor Font Size")
            var fs_lw = max(140, c.text_w(fs_lbl, 13.0, 600) + 16)
            c.text(fs_lbl, cx, fy, fs_lw, 28, 13.0, 600, th.text, LEFT | VCENTER)
            self._btn(c, cx + fs_lw + 8, fy, 32, 28, A_DLG_FONT_MINUS, 0, "-", 0, 0, True)
            c.text(String(self.settings.font_size) + " px", cx + fs_lw + 46, fy, 64, 28, 13.0, 600, th.text, CENTER | VCENTER)
            self._btn(c, cx + fs_lw + 116, fy, 32, 28, A_DLG_FONT_PLUS, 0, "+", 0, 0, True)
            c.text("Mojo SDK", cx, fy + 52, cw, 20, 13.0, 600, th.text, LEFT | VCENTER)
            c.text(self.sdk.mojo_cmd if self.sdk.found else self._tr("Not configured"), cx, fy + 74, cw - 16, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            var cfg_sdk_lbl = self._tr("Configure SDK...")
            var inst_sdk_lbl = self._tr("Install Mojo SDK")
            var cfg_sdk_w = max(164, c.text_w(cfg_sdk_lbl, 12.5, 500) + 46)
            var inst_sdk_w = max(164, c.text_w(inst_sdk_lbl, 12.5, 600) + 46)
            self._btn(c, cx, fy + 106, cfg_sdk_w, 30, A_START_SDK, 0, cfg_sdk_lbl, icons.ICON_GEAR, 0, True)
            self._btn(c, cx + cfg_sdk_w + 10, fy + 106, inst_sdk_w, 30, A_INSTALL_MOJO, 0, inst_sdk_lbl, icons.ICON_RUN, 1, True)
        else:
            c.text(self._tr("About moJoJo"), cx, 26, cw, 30, 18.0, 700, th.text, LEFT | VCENTER)
            c.line(cx, 66, ww - 28, 66, th.border_soft)
            c.text("moJoJo " + APP_VERSION, cx, 92, cw, 26, 16.0, 700, th.text, LEFT | VCENTER)
            c.text(self._tr("A native Mojo IDE for Windows x64 inspired by PyCharm New UI."), cx, 122, cw, 22, 12.5, 400, th.text_soft, LEFT | VCENTER)
            c.text(self._tr("Built with Mojo 1.4, Direct2D, DirectWrite, ConPTY & Scintilla 5.7."), cx, 148, cw, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            var gh_lbl = self._tr("Open on GitHub")
            var gh_w = max(150, c.text_w(gh_lbl, 12.5, 500) + 28)
            self._btn(c, cx, 194, gh_w, 32, A_GITHUB, 0, gh_lbl, 0, 0, True)

        self.welcome_drawing = False
        host.frame_end(2)
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()


def run_app() raises:
    if not host.init():
        print("moJoJo: host initialization failed")
        return
    var st = load_settings()
    var ww = max(1280, st.window_w) if st.window_w >= 640 else 1320
    var wh = max(780, st.window_h) if st.window_h >= 460 else 840
    if not host.window_create("moJoJo", ww, wh):
        print("moJoJo: window creation failed")
        return
    host.set_min_size(760, 500)
    _load_app_icon()
    var app = App(st, detect_sdk(st.sdk_path))
    host.set_ui_language(st.russian, app._tr("Welcome to moJoJo"))
    app._sync_frame_colors()
    _ = host.sci_create()
    host.sci_show(False)
    app.reconfigure_editor()
    var cli_opened = False
    if app._has_cli_targets():
        cli_opened = app._open_cli()
    else:
        app._restore_session()
        if crashed_last_run():
            app._recover_after_crash()
    write_lock()
    app._check_updated_marker()
    app._schedule_boot_update_check()
    if len(app.tabs) == 0 and app.project.root.byte_length() == 0 and not cli_opened:
        app._show_welcome()
    else:
        host.main_show(True)
    app.loop()
