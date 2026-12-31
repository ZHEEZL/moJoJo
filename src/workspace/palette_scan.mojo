"""Search Everywhere overlays for unsaved buffers and incremental text results."""

from std.collections import Dict, List
from src.core.util import substr, str_find, str_find_from, str_strip
from src.core.paths import file_name, path_eq
from src.language.index import index_text, Symbol
from src.platform import host
from src.workspace.search import MAX_FILE_BYTES
from src.ui.model import PaletteItem, Tab


def palette_symbols(symbols: List[Symbol], tabs: List[Tab]) -> List[Symbol]:
    """Overlay editor buffers without changing the saved project index."""
    var out = List[Symbol]()
    var paths = Dict[String, Bool]()
    for tab in tabs:
        if tab.name.lower().endswith(".mojo") and tab.path.byte_length() > 0:
            paths[tab.path.lower().replace("/", "\\")] = True
            var current = index_text(tab.text, tab.path)
            for sym in current:
                out.append(sym.copy())
    for sym in symbols:
        if sym.path.lower().replace("/", "\\") not in paths:
            out.append(sym.copy())
    return out^


def add_text_hits(
    mut items: List[PaletteItem], text: String, path: String, name: String,
    tab: Int, needle: String, limit: Int
) -> None:
    """One result per matching line. Never use case-folded offsets for navigation."""
    if needle.byte_length() == 0:
        return
    var pos = 0
    var line = 1
    while pos < text.byte_length() and len(items) < limit:
        var end = str_find_from(text, "\n", pos)
        if end < 0:
            end = text.byte_length()
        var row = substr(text, pos, end)
        if str_find(row.lower(), needle) >= 0:
            items.append(PaletteItem(5, str_strip(row), name + ":" + String(line), "", 0, tab, path, line, 0))
        pos = end + 1
        line += 1


struct TextScan(Movable):
    var cursor: Int
    var due: Int
    var needle: String

    def __init__(out self):
        self.cursor = -1
        self.due = 0
        self.needle = ""

    def start(mut self, query: String):
        self.needle = query.lower()
        self.cursor = 0 if self.needle.byte_length() > 0 else -1
        self.due = host.time_ms() + 140

    def poll(mut self, mut items: List[PaletteItem], tabs: List[Tab], files: List[String]) -> Bool:
        # Scan open buffers first, then a short slice of the disk index per frame.
        var now = host.time_ms()
        if self.cursor < 0 or now < self.due:
            return False
        var before = len(items)
        var total = len(tabs) + len(files)
        while self.cursor < total and len(items) < 100:
            var i = self.cursor
            self.cursor += 1
            if i < len(tabs):
                add_text_hits(items, tabs[i].text, tabs[i].path, tabs[i].name, i, self.needle, 100)
            else:
                var path = files[i - len(tabs)]
                var opened = False
                for tab in tabs:
                    if path_eq(path, tab.path):
                        opened = True
                        break
                if not opened:
                    var size = host.fs_size(path)
                    if size > 0 and size <= MAX_FILE_BYTES and host.fs_is_binary(path) == 0:
                        add_text_hits(items, host.fs_read(path), path, file_name(path), -1, self.needle, 100)
            if host.time_ms() - now >= 6:
                break
        if self.cursor >= total or len(items) >= 100:
            self.cursor = -1
        return self.cursor < 0 or len(items) != before
