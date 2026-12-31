"""Persistent settings and session state stored under %APPDATA%\\moJoJo."""

from std.collections import List
from src.platform import host
from src.core.paths import join
from src.core.util import substr, str_find, str_strip, split_lines


@fieldwise_init
struct Settings(Movable, Copyable, ImplicitlyCopyable):
    var theme: Int
    var font_size: Int
    var editor_font: String
    var raw_output: Bool
    var sdk_path: String
    var last_project: String
    var sidebar_open: Bool
    var panel_open: Bool
    var bottom_tab: Int
    var config: Int
    var window_w: Int
    var window_h: Int
    var recent: String  # recent project folders, one per line, most recent first
    var accent: String  # custom accent colour "RRGGBB", empty = theme default
    var shell: Int      # 0 = cmd.exe, 1 = PowerShell
    var minimap: Bool   # show editor minimap
    var breadcrumbs: Bool  # show editor breadcrumbs bar
    var russian: Bool  # user-selected UI locale, independent of editor syntax
    var menu_bar: Bool  # show classic PyCharm main menu bar
    var soft_wrap: Bool  # soft-wrap long lines in editor
    var show_whitespaces: Bool  # show whitespace dots/arrows
    var show_indent_guides: Bool  # show vertical indentation guides
    var code_vision: Bool  # show inline usage count annotations
    var tab_width: Int  # indentation width (2 or 4 spaces)
    var auto_check_updates: Bool  # check GitHub Releases automatically
    var auto_download_updates: Bool  # download updates in background when detected
    var update_channel: Int  # 0 = Stable, 1 = Pre-release (EAP)
    var ignored_update: String  # skipped version string
    var last_update_check: Int  # UTC Unix seconds of last check
    var update_etag: String  # ETag cached from GitHub API


def default_settings() -> Settings:
    return Settings(
        theme=0,
        font_size=13,
        editor_font="JetBrains Mono",
        raw_output=False,
        sdk_path="",
        last_project="",
        sidebar_open=True,
        panel_open=False,
        bottom_tab=0,
        config=0,
        window_w=0,
        window_h=0,
        recent="",
        accent="",
        shell=1,
        minimap=False,
        breadcrumbs=True,
        russian=host.system_ui_russian(),
        menu_bar=False,
        soft_wrap=False,
        show_whitespaces=False,
        show_indent_guides=True,
        code_vision=True,
        tab_width=4,
        auto_check_updates=True,
        auto_download_updates=False,
        update_channel=0,
        ignored_update="",
        last_update_check=0,
        update_etag="",
    )


def settings_file() -> String:
    return join(host.fs_config_dir(), "settings.cfg")


def session_file() -> String:
    return join(host.fs_config_dir(), "session.cfg")


def updated_marker_file() -> String:
    return join(host.fs_config_dir(), "updated.txt")


def _to_int(s: String) -> Int:
    try:
        return Int(str_strip(s))
    except e:
        return 0


def load_settings() -> Settings:
    var s = default_settings()
    var text = host.fs_read(settings_file())
    if text.byte_length() == 0:
        return s
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = str_strip(lines[k])
        if line.byte_length() == 0:
            continue
        var eq = str_find(line, "=")
        if eq <= 0:
            continue
        var key = substr(line, 0, eq)
        var val = substr(line, eq + 1, line.byte_length())
        if key == "theme":
            s.theme = _to_int(val)
        elif key == "font_size":
            var fs = _to_int(val)
            if fs < 9:
                fs = 9
            if fs > 28:
                fs = 28
            s.font_size = fs
        elif key == "raw_output":
            s.raw_output = _to_int(val) != 0
        elif key == "editor_font":
            s.editor_font = val
        elif key == "sdk_path":
            s.sdk_path = val
        elif key == "last_project":
            s.last_project = val
        elif key == "sidebar":
            s.sidebar_open = _to_int(val) != 0
        elif key == "panel":
            s.panel_open = _to_int(val) != 0
        elif key == "bottom_tab":
            s.bottom_tab = _to_int(val)
        elif key == "config":
            s.config = _to_int(val)
        elif key == "window_w":
            s.window_w = _to_int(val)
        elif key == "window_h":
            s.window_h = _to_int(val)
        elif key == "recent":
            s.recent = val
        elif key == "accent":
            s.accent = val
        elif key == "shell":
            s.shell = 1 if _to_int(val) != 0 else 0
        elif key == "minimap":
            s.minimap = _to_int(val) != 0
        elif key == "breadcrumbs":
            s.breadcrumbs = _to_int(val) != 0
        elif key == "language" and (val == "en" or val == "ru"):
            s.russian = val == "ru"
        elif key == "menu_bar":
            s.menu_bar = _to_int(val) != 0
        elif key == "soft_wrap":
            s.soft_wrap = _to_int(val) != 0
        elif key == "show_whitespaces":
            s.show_whitespaces = _to_int(val) != 0
        elif key == "show_indent_guides":
            s.show_indent_guides = _to_int(val) != 0
        elif key == "code_vision":
            s.code_vision = _to_int(val) != 0
        elif key == "tab_width":
            var tw = _to_int(val)
            s.tab_width = 2 if tw == 2 else 4
        elif key == "auto_check_updates":
            s.auto_check_updates = _to_int(val) != 0
        elif key == "auto_download_updates":
            s.auto_download_updates = _to_int(val) != 0
        elif key == "update_channel":
            s.update_channel = 1 if _to_int(val) == 1 else 0
        elif key == "ignored_update":
            s.ignored_update = str_strip(val)
        elif key == "last_update_check":
            s.last_update_check = _to_int(val)
        elif key == "update_etag":
            s.update_etag = str_strip(val)
    return s


def recent_list(s: Settings) -> List[String]:
    # Stored as one line, entries separated by "|" (paths never contain it).
    var out = List[String]()
    if s.recent.byte_length() == 0:
        return out^
    var start = 0
    var n = s.recent.byte_length()
    for k in range(n + 1):
        if k == n or Int(s.recent.unsafe_ptr()[k]) == 124:
            var p = str_strip(substr(s.recent, start, k))
            if p.byte_length() > 0:
                out.append(p)
            start = k + 1
    return out^


def recent_add(mut s: Settings, path: String) -> None:
    # Most recent first, no duplicates (case-insensitive), capped at 10.
    var cur = recent_list(s)
    var out = List[String]()
    out.append(path)
    for k in range(len(cur)):
        if cur[k].lower() != path.lower():
            out.append(cur[k])
    while len(out) > 10:
        _ = out.pop()
    var joined = String()
    for k in range(len(out)):
        if k > 0:
            joined += "|"
        joined += out[k]
    s.recent = joined


def save_settings(s: Settings) -> None:
    var out = String()
    out += "language=" + ("ru" if s.russian else "en") + "\n"
    out += "theme=" + String(s.theme) + "\n"
    out += "font_size=" + String(s.font_size) + "\n"
    out += "raw_output=" + ("1" if s.raw_output else "0") + "\n"
    out += "editor_font=" + s.editor_font + "\n"
    out += "sdk_path=" + s.sdk_path + "\n"
    out += "last_project=" + s.last_project + "\n"
    out += "sidebar=" + (String(1) if s.sidebar_open else String(0)) + "\n"
    out += "panel=" + (String(1) if s.panel_open else String(0)) + "\n"
    out += "bottom_tab=" + String(s.bottom_tab) + "\n"
    out += "config=" + String(s.config) + "\n"
    out += "window_w=" + String(s.window_w) + "\n"
    out += "window_h=" + String(s.window_h) + "\n"
    out += "recent=" + s.recent + "\n"
    out += "accent=" + s.accent + "\n"
    out += "shell=" + String(s.shell) + "\n"
    out += "minimap=" + (String(1) if s.minimap else String(0)) + "\n"
    out += "breadcrumbs=" + (String(1) if s.breadcrumbs else String(0)) + "\n"
    out += "menu_bar=" + (String(1) if s.menu_bar else String(0)) + "\n"
    out += "soft_wrap=" + (String(1) if s.soft_wrap else String(0)) + "\n"
    out += "show_whitespaces=" + (String(1) if s.show_whitespaces else String(0)) + "\n"
    out += "show_indent_guides=" + (String(1) if s.show_indent_guides else String(0)) + "\n"
    out += "code_vision=" + (String(1) if s.code_vision else String(0)) + "\n"
    out += "tab_width=" + String(s.tab_width) + "\n"
    out += "auto_check_updates=" + (String(1) if s.auto_check_updates else String(0)) + "\n"
    out += "auto_download_updates=" + (String(1) if s.auto_download_updates else String(0)) + "\n"
    out += "update_channel=" + String(s.update_channel) + "\n"
    out += "ignored_update=" + s.ignored_update + "\n"
    out += "last_update_check=" + String(s.last_update_check) + "\n"
    out += "update_etag=" + s.update_etag + "\n"
    _ = host.fs_write(settings_file(), out)


@fieldwise_init
struct Session(Movable, Copyable):
    var project: String
    var tabs: List[String]
    var active: Int


def lock_file() -> String:
    return join(host.fs_config_dir(), "session.lock")


def recovery_dir() -> String:
    return join(host.fs_config_dir(), "recovery")


def recovery_file(index: Int) -> String:
    return join(recovery_dir(), "buf-" + String(index) + ".txt")


def recovery_meta() -> String:
    return join(recovery_dir(), "meta.txt")


def write_lock() -> None:
    # Written at startup and removed on a clean exit. If it is still there on
    # the next start, the previous run crashed and recovery/ may hold buffers.
    _ = host.fs_write(lock_file(), "running")


def clear_lock() -> None:
    _ = host.fs_remove(lock_file())


def crashed_last_run() -> Bool:
    return host.fs_exists(lock_file())


def save_recovery(buffers: List[String], paths: List[String]) -> None:
    # Persist unsaved buffers: buf-N.txt holds the text, meta.txt the origin.
    _ = host.fs_mkdirs(recovery_dir())
    var meta = String()
    for k in range(len(buffers)):
        var p = ""
        if k < len(paths):
            p = paths[k]
        meta += "buf " + String(k) + " " + p + "\n"
        _ = host.fs_write(recovery_file(k), buffers[k])
    _ = host.fs_write(recovery_meta(), meta)


def load_recovery() -> List[String]:
    # Returns recovered buffers as "path\ttext" pairs (path may be empty).
    var out = List[String]()
    var meta = host.fs_read(recovery_meta())
    if meta.byte_length() == 0:
        return out^
    var lines = split_lines(meta)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        if not line.startswith("buf "):
            continue
        var rest = substr(line, 4, line.byte_length())
        var sp = str_find(rest, " ")
        if sp <= 0:
            continue
        var idx = _to_int(substr(rest, 0, sp))
        var path = substr(rest, sp + 1, rest.byte_length())
        var text = host.fs_read(recovery_file(idx))
        if text.byte_length() > 0:
            out.append(path + "\t" + text)
    return out^


def clear_recovery() -> None:
    var meta = host.fs_read(recovery_meta())
    if meta.byte_length() > 0:
        var lines = split_lines(meta)
        for k in range(len(lines)):
            var line = lines[k]
            if line.startswith("buf "):
                var rest = substr(line, 4, line.byte_length())
                var sp = str_find(rest, " ")
                if sp > 0:
                    var idx = _to_int(substr(rest, 0, sp))
                    _ = host.fs_remove(recovery_file(idx))
    _ = host.fs_remove(recovery_meta())


def save_session(tabs: List[String], active: Int, project: String) -> None:
    var out = String()
    out += "project=" + project + "\n"
    out += "active=" + String(active) + "\n"
    for k in range(len(tabs)):
        out += "tab=" + tabs[k] + "\n"
    _ = host.fs_write(session_file(), out)


def load_session() -> Session:
    var sess = Session("", List[String](), 0)
    var text = host.fs_read(session_file())
    if text.byte_length() == 0:
        return sess^
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        if line.startswith("project="):
            sess.project = substr(line, 8, line.byte_length())
        elif line.startswith("active="):
            sess.active = _to_int(substr(line, 7, line.byte_length()))
        elif line.startswith("tab="):
            var p = substr(line, 4, line.byte_length())
            if host.fs_exists(p):
                sess.tabs.append(p)
    return sess^


# ---------------------------------------------------------------------------
# Per-project workspace state (PyCharm-style isolated tabs, cursors, tree, bookmarks)
# Stored under %APPDATA%\moJoJo\workspaces\<fnv64>.cfg (never pollutes repos).
# ---------------------------------------------------------------------------

@fieldwise_init
struct ProjectWorkspace(Movable, Copyable):
    var project: String
    var tabs: List[String]
    var tab_lines: List[Int]
    var tab_cols: List[Int]
    var tab_scrolls: List[Int]
    var active: Int
    var expanded: List[String]
    var bookmarks: List[String]  # "path|line|preview"
    var editor_state: List[String]


def empty_project_workspace(project: String = "") -> ProjectWorkspace:
    return ProjectWorkspace(
        project,
        List[String](),
        List[Int](),
        List[Int](),
        List[Int](),
        0,
        List[String](),
        List[String](),
        List[String](),
    )


def _norm_project_key(root: String) -> String:
    var s = str_strip(root).lower()
    var out = String()
    var n = s.byte_length()
    var p = s.unsafe_ptr()
    for i in range(n):
        var c = Int(p[i])
        if c == 47:
            out += "\\"
        else:
            out += substr(s, i, i + 1)
    while out.byte_length() > 3 and Int(out.unsafe_ptr()[out.byte_length() - 1]) == 92:
        out = substr(out, 0, out.byte_length() - 1)
    return out^


def workspace_key(project_root: String) -> String:
    """Deterministic 64-bit FNV-1a hex hash of normalized project root path."""
    var norm = _norm_project_key(project_root)
    var h: UInt64 = 14695981039346656037
    var p = norm.unsafe_ptr()
    for i in range(norm.byte_length()):
        h ^= UInt64(Int(p[i]) & 0xFF)
        h *= 1099511628211
    var hex = "0123456789abcdef"
    var out = String()
    for shift in range(15, -1, -1):
        var nib = Int((h >> UInt64(shift * 4)) & 0xF)
        out += substr(hex, nib, nib + 1)
    return out^


def workspaces_dir() -> String:
    return join(host.fs_config_dir(), "workspaces")


def workspace_file(project_root: String) -> String:
    return join(workspaces_dir(), workspace_key(project_root) + ".cfg")


def save_project_workspace(ws: ProjectWorkspace) -> None:
    if ws.project.byte_length() == 0:
        return
    _ = host.fs_mkdirs(workspaces_dir())
    var out = String()
    out += "project=" + ws.project + "\n"
    out += "active=" + String(ws.active) + "\n"
    for k in range(len(ws.tabs)):
        var ln = ws.tab_lines[k] if k < len(ws.tab_lines) else 1
        var cl = ws.tab_cols[k] if k < len(ws.tab_cols) else 1
        var sc = ws.tab_scrolls[k] if k < len(ws.tab_scrolls) else 0
        out += "tab=" + String(ln) + "|" + String(cl) + "|" + String(sc) + "|" + ws.tabs[k] + "\n"
    for k in range(len(ws.expanded)):
        if ws.expanded[k].byte_length() > 0:
            out += "exp=" + ws.expanded[k] + "\n"
    for k in range(len(ws.bookmarks)):
        if ws.bookmarks[k].byte_length() > 0:
            out += "bm=" + ws.bookmarks[k] + "\n"
    for record in ws.editor_state:
        out += "view=" + record + "\n"
    _ = host.fs_write(workspace_file(ws.project), out)


def load_project_workspace(project_root: String) -> ProjectWorkspace:
    var ws = empty_project_workspace(project_root)
    if project_root.byte_length() == 0:
        return ws^
    var text = host.fs_read(workspace_file(project_root))
    if text.byte_length() == 0:
        return ws^
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        if line.startswith("active="):
            ws.active = _to_int(substr(line, 7, line.byte_length()))
        elif line.startswith("tab="):
            var rest = substr(line, 4, line.byte_length())
            var p1 = str_find(rest, "|")
            if p1 > 0:
                var r1 = substr(rest, p1 + 1, rest.byte_length())
                var p2 = str_find(r1, "|")
                if p2 > 0:
                    var r2 = substr(r1, p2 + 1, r1.byte_length())
                    var p3 = str_find(r2, "|")
                    if p3 > 0:
                        var ln = max(1, _to_int(substr(rest, 0, p1)))
                        var cl = max(1, _to_int(substr(r1, 0, p2)))
                        var sc = max(0, _to_int(substr(r2, 0, p3)))
                        var path = substr(r2, p3 + 1, r2.byte_length())
                        if path.byte_length() > 0 and host.fs_exists(path):
                            ws.tabs.append(path)
                            ws.tab_lines.append(ln)
                            ws.tab_cols.append(cl)
                            ws.tab_scrolls.append(sc)
        elif line.startswith("view="):
            ws.editor_state.append(substr(line, 5, line.byte_length()))
        elif line.startswith("exp="):
            var ep = substr(line, 4, line.byte_length())
            if ep.byte_length() > 0 and host.fs_is_dir(ep):
                ws.expanded.append(ep)
        elif line.startswith("bm="):
            var bm = substr(line, 3, line.byte_length())
            if bm.byte_length() > 0:
                ws.bookmarks.append(bm)
    return ws^
