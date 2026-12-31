"""PyCharm-style multi-cursor occurrence selection (Alt+J / Alt+Shift+J / Ctrl+Alt+Shift+J)."""

from std.collections import List
from src.editor import scintilla
from src.platform import host
from src.core.util import substr, str_find_from


comptime MAX_CARETS = 1000


def _is_id(c: Int) -> Bool:
    return 48 <= c <= 57 or 65 <= c <= 90 or 97 <= c <= 122 or c == 95 or c >= 128


struct Occurrences(Movable):
    """Search after a selection, wrap once and never overlap the source range."""
    var start: Int
    var end: Int
    var needle: String
    var whole: Bool
    var pos: Int
    var wrapped: Bool

    def __init__(out self, text: String, start: Int, end: Int):
        var n = text.byte_length()
        var p = text.unsafe_ptr()
        var a = min(max(0, start), n)
        var b = min(max(a, end), n)
        if a == b:
            while a > 0 and _is_id(Int(p[unsafe_offset=a - 1])):
                a -= 1
            while b < n and _is_id(Int(p[unsafe_offset=b])):
                b += 1
        self.start = a
        self.end = b
        self.needle = substr(text, a, b)
        self.whole = (a == 0 or not _is_id(Int(p[unsafe_offset=a - 1]))) and (b == n or not _is_id(Int(p[unsafe_offset=b])))
        for i in range(a, b):
            if not _is_id(Int(p[unsafe_offset=i])):
                self.whole = False
                break
        self.pos = b
        self.wrapped = False

    def next_match(mut self, text: String) -> Int:
        var width = self.needle.byte_length()
        if width == 0:
            return -1
        var p = text.unsafe_ptr()
        var n = text.byte_length()
        while True:
            var limit = self.start if self.wrapped else n
            var at = str_find_from(text, self.needle, self.pos)
            if at < 0 or at + width > limit:
                if self.wrapped:
                    return -1
                self.pos = 0
                self.wrapped = True
                continue
            self.pos = at + width
            if self.whole:
                if at > 0 and _is_id(Int(p[unsafe_offset=at - 1])):
                    continue
                if self.pos < n and _is_id(Int(p[unsafe_offset=self.pos])):
                    continue
            return at


def _overlaps(start: Int, end: Int, count: Int) -> Bool:
    for i in range(count):
        if scintilla.get_sel_n_start(i) < end and scintilla.get_sel_n_end(i) > start:
            return True
    return False


def add_next_occurrence(text: String) -> Int:
    var main_i = scintilla.get_main_selection()
    var a = scintilla.get_sel_n_start(main_i)
    var b = scintilla.get_sel_n_end(main_i)
    var search = Occurrences(text, a, b)
    if search.start == search.end:
        return 0
    if a == b:
        scintilla.set_sel(search.start, search.end)
        return 1
    var count = scintilla.get_selections()
    if count >= MAX_CARETS:
        return count
    var at = search.next_match(text)
    while at >= 0:
        var end = at + search.needle.byte_length()
        if not _overlaps(at, end, count):
            scintilla.add_selection(end, at)
            _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)
            break
        at = search.next_match(text)
    return scintilla.get_selections()


def drop_last_occurrence() -> Int:
    var count = scintilla.get_selections()
    if count > 1:
        scintilla.drop_selection(count - 1)
        _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)
    return scintilla.get_selections()


def select_all_occurrences(text: String) -> Int:
    var main_i = scintilla.get_main_selection()
    var search = Occurrences(text, scintilla.get_sel_n_start(main_i), scintilla.get_sel_n_end(main_i))
    if search.start == search.end:
        return 0
    scintilla.set_sel(search.start, search.end)
    var at = search.next_match(text)
    while at >= 0 and scintilla.get_selections() < MAX_CARETS:
        scintilla.add_selection(at + search.needle.byte_length(), at)
        at = search.next_match(text)
    return scintilla.get_selections()


def skip_occurrence(text: String, previous: Bool) -> Bool:
    var count = scintilla.get_selections()
    var main = scintilla.get_main_selection()
    var a = scintilla.get_sel_n_start(main)
    var b = scintilla.get_sel_n_end(main)
    if count < 2 or a == b:
        return False
    var search = Occurrences(text, a, b)
    for i in range(count):
        if substr(text, scintilla.get_sel_n_start(i), scintilla.get_sel_n_end(i)) != search.needle:
            return False
    var at = search.next_match(text)
    var target = -1
    while at >= 0:
        if not _overlaps(at, at + b - a, count):
            target = at
            if not previous:
                break
        at = search.next_match(text)
    if target >= 0:
        scintilla.drop_selection(main)
        scintilla.add_selection(target + b - a, target)
        _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)
    return True


def column_mode() -> Bool:
    return (host.sci_send(scintilla.SCI_GETVIRTUALSPACEOPTIONS, 0, 0) & 2) != 0


def toggle_column_mode():
    var enabled = column_mode()
    if enabled:
        # Convert a rectangle to ordinary per-line selections while its
        # virtual positions are still valid. Leave other views untouched.
        var anchors = List[Int]()
        var carets = List[Int]()
        var primary = scintilla.get_main_selection()
        for i in range(scintilla.get_selections()):
            anchors.append(Int(host.sci_send(scintilla.SCI_GETSELECTIONNANCHOR, i, 0)))
            carets.append(Int(host.sci_send(scintilla.SCI_GETSELECTIONNCARET, i, 0)))
        scintilla.set_sel(anchors[0], carets[0])
        for i in range(1, len(anchors)):
            scintilla.add_selection(carets[i], anchors[i])
        _ = host.sci_send(scintilla.SCI_SETMAINSELECTION, primary, 0)
    _ = host.sci_send(scintilla.SCI_SETVIRTUALSPACEOPTIONS, 0 if enabled else 3, 0)


def clone_caret(delta: Int):
    var count = scintilla.get_selections()
    if count >= MAX_CARETS:
        return
    var main = scintilla.get_main_selection()
    var pos = scintilla.get_pos()
    var target = scintilla.line_from_position(pos) + delta
    if target < 0 or target >= scintilla.get_line_count():
        return
    var col = Int(host.sci_send(scintilla.SCI_GETCOLUMN, pos, 0))
    col += Int(host.sci_send(scintilla.SCI_GETSELECTIONNCARETVIRTUALSPACE, main, 0))
    if pos == scintilla.line_end_position(target - delta) and count > 1:
        var first = Int(host.sci_send(scintilla.SCI_GETSELECTIONNCARET, 0, 0))
        col = max(col, Int(host.sci_send(scintilla.SCI_GETCOLUMN, first, 0)))
    var at = scintilla.find_column(target, col)
    for i in range(count):
        if scintilla.get_sel_n_start(i) <= at <= scintilla.get_sel_n_end(i):
            if i == count - 2 and main == count - 1:
                scintilla.drop_selection(main)
                _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)
            return
    scintilla.add_selection(at, at)
    if column_mode():
        var spaces = max(0, col - Int(host.sci_send(scintilla.SCI_GETCOLUMN, at, 0)))
        var idx = scintilla.get_main_selection()
        _ = host.sci_send(scintilla.SCI_SETSELECTIONNCARETVIRTUALSPACE, idx, spaces)
        _ = host.sci_send(scintilla.SCI_SETSELECTIONNANCHORVIRTUALSPACE, idx, spaces)
    _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)


def carets_at_line_ends():
    var lines = List[Int]()
    for i in range(scintilla.get_selections()):
        var start = scintilla.get_sel_n_start(i)
        var end = scintilla.get_sel_n_end(i)
        var first = scintilla.line_from_position(start)
        var last = scintilla.line_from_position(end)
        if end > start and end == scintilla.position_from_line(last):
            last -= 1
        for line in range(first, last + 1):
            if len(lines) >= MAX_CARETS:
                break
            if line not in lines:
                lines.append(line)
    if len(lines) == 0:
        return
    var pos = scintilla.line_end_position(lines[0])
    scintilla.set_sel(pos, pos)
    for i in range(1, len(lines)):
        pos = scintilla.line_end_position(lines[i])
        scintilla.add_selection(pos, pos)
    _ = host.sci_send(scintilla.SCI_SCROLLCARET, 0, 0)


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
