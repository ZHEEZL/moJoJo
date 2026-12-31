"""Workspace snapshots. Save view metadata only, never text or native handles."""

from std.collections import List
from src.platform import host
from src.core.paths import path_eq
from src.editor import scintilla as sci
from src.ui.model import Tab


def capture_view(mtime: Int) -> String:
    if mtime <= 0 or sci.is_modified():
        return ""
    var count = sci.get_selections()
    if count < 1 or count > 1024:
        return ""
    var out = String(mtime) + "," + String(sci.text_length())
    out += "," + String(sci.get_top_line()) + "," + String(host.sci_send(sci.SCI_GETXOFFSET, 0, 0))
    out += "," + String(sci.get_main_selection()) + "," + String(count)
    for i in range(count):
        out += "," + String(host.sci_send(sci.SCI_GETSELECTIONNCARET, i, 0))
        out += "," + String(host.sci_send(sci.SCI_GETSELECTIONNANCHOR, i, 0))
    var line = 0
    var lines = sci.get_line_count()
    for _ in range(4096):
        var folded = host.sci_send(sci.SCI_CONTRACTEDFOLDNEXT, line, 0)
        if folded < line or folded >= lines:
            break
        out += "," + String(folded)
        line = folded + 1
    return out^


def restore_view(encoded: String, mtime: Int) -> Bool:
    if mtime <= 0 or encoded.byte_length() == 0 or encoded.byte_length() > 131072:
        return False
    var values = List[Int]()
    try:
        for field in encoded.split(","):
            var value = Int(String(field))
            if value < 0:
                return False
            values.append(value)
    except _:
        return False
    if len(values) < 8 or values[0] != mtime or values[1] != sci.text_length():
        return False
    var count = values[5]
    if count < 1 or count > 1024 or values[4] >= count or len(values) < 6 + count * 2:
        return False
    if values[2] > 2147483647 or values[3] > 2147483647:
        return False
    for i in range(6, 6 + 2 * count):
        var pos = values[i]
        if pos > values[1] or (pos < values[1] and (sci.char_at(pos) & 192) == 128):
            return False
    var lines = sci.get_line_count()
    for i in range(len(values) - 1, 5 + count * 2, -1):
        var line = values[i]
        if line < lines and (host.sci_send(sci.SCI_GETFOLDLEVEL, line, 0) & 0x2000) != 0:
            _ = host.sci_send(sci.SCI_FOLDLINE, line, 0)
    sci.set_sel(values[7], values[6])
    for i in range(1, count):
        sci.add_selection(values[6 + i * 2], values[7 + i * 2])
    _ = host.sci_send(sci.SCI_SETMAINSELECTION, values[4], 0)
    host.sci_set_scroll(values[2], values[3])
    return True


@fieldwise_init
struct SavedPanes(Movable):
    var active: Int
    var other: Int
    var down: Bool
    var second: Bool
    var ratio: Int
    var other_view: String


def decode_layout(records: List[String], mut tabs: List[Tab], fallback: Int) -> SavedPanes:
    # Associate entries by path so deleted files cannot shift another file's state.
    var panes = SavedPanes(fallback, -1, False, False, 500, "")
    var focused = False
    for record in records:
        var parts = record.split("|")
        if len(parts) != 5:
            continue
        var path = String(parts[1])
        for i in range(len(tabs)):
            if not path_eq(path, tabs[i].path):
                continue
            if String(parts[0]) == "tab" or String(parts[0]) == "active":
                tabs[i].pinned = String(parts[2]) == "1"
                tabs[i].second = String(parts[3]) == "1"
                tabs[i].saved_view = String(parts[4])
                if String(parts[0]) == "active":
                    panes.active = i
                    focused = True
            elif String(parts[0]) == "pane":
                try:
                    var flags = Int(String(parts[2]))
                    panes.down = (flags & 1) != 0
                    panes.second = (flags & 2) != 0
                    panes.ratio = max(100, min(900, Int(String(parts[3]))))
                    panes.other_view = String(parts[4])
                    panes.other = i
                except _:
                    panes.other = -1
            break
    if not focused:
        panes.other = -1
    return panes^
