"""PyCharm-style multi-cursor occurrence selection (Alt+J / Alt+Shift+J / Ctrl+Alt+Shift+J)."""

from src.editor import scintilla
from src.core.util import substr, str_find_from


def _is_id(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _already_selected(start: Int, end: Int, count: Int) -> Bool:
    for i in range(count):
        var s = scintilla.get_sel_n_start(i)
        var e = scintilla.get_sel_n_end(i)
        if s == start and e == end:
            return True
    return False


def add_next_occurrence(text: String) -> Int:
    """PyCharm Alt+J: select word under caret, or add selection for next matching occurrence."""
    var n = text.byte_length()
    if n <= 0:
        return 0
    var main_i = scintilla.get_main_selection()
    var s0 = scintilla.get_sel_n_start(main_i)
    var e0 = scintilla.get_sel_n_end(main_i)

    # First press with empty selection: select whole identifier under caret
    if s0 == e0:
        var b = min(s0, n)
        while b > 0 and _is_id(Int(text.unsafe_ptr()[b - 1])):
            b -= 1
        var e = min(s0, n)
        while e < n and _is_id(Int(text.unsafe_ptr()[e])):
            e += 1
        if e > b:
            scintilla.set_sel(b, e)
            return 1
        return 0

    var needle = substr(text, s0, e0)
    var m = needle.byte_length()
    if m == 0:
        return 0
    var count = scintilla.get_selections()
    var last_end = scintilla.get_sel_n_end(max(0, count - 1))

    # Search forward from last selection, then wrap around from start of file
    var pos = last_end
    for _ in range(2):
        while pos + m <= n:
            var at = str_find_from(text, needle, pos)
            if at < 0:
                break
            if not _already_selected(at, at + m, count):
                scintilla.add_selection(at + m, at)
                return count + 1
            pos = at + 1
        pos = 0
    return count


def drop_last_occurrence() -> Int:
    """PyCharm Alt+Shift+J: unselect the most recently added occurrence."""
    var count = scintilla.get_selections()
    if count <= 1:
        return count
    scintilla.drop_selection(count - 1)
    return count - 1


def select_all_occurrences(text: String) -> Int:
    """PyCharm Ctrl+Alt+Shift+J: add cursors at all occurrences of current selection/word."""
    var c = add_next_occurrence(text)
    if c == 0:
        return 0
    var main_i = scintilla.get_main_selection()
    var s0 = scintilla.get_sel_n_start(main_i)
    var e0 = scintilla.get_sel_n_end(main_i)
    if e0 <= s0:
        return c
    var needle = substr(text, s0, e0)
    var m = needle.byte_length()
    var n = text.byte_length()
    var count = scintilla.get_selections()
    var pos = 0
    while pos + m <= n and count < 200:
        var at = str_find_from(text, needle, pos)
        if at < 0:
            break
        if not _already_selected(at, at + m, count):
            scintilla.add_selection(at + m, at)
            count += 1
        pos = at + max(1, m)
    return count


def selection_status_text(carets: String = " carets", chars: String = " chars") -> String:
    """PyCharm status bar indicator: '3 carets' or '12 chars' when active."""
    var count = scintilla.get_selections()
    if count > 1:
        return String(count) + carets
    var s = scintilla.get_sel_start()
    var e = scintilla.get_sel_end()
    if e > s:
        return String(scintilla.count_characters(s, e)) + chars
    return String()
