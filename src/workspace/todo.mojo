"""PyCharm-style TODO / FIXME / HACK / BUG scanner across the project workspace."""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, trim_cr
from src.workspace.search import collect_project_files

comptime MAX_TODO_ITEMS = 300
comptime MAX_TODO_FILE_BYTES = 1024 * 1024


@fieldwise_init
struct TodoItem(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int     # 1-based
    var col: Int      # 1-based
    var tag: String   # "TODO", "FIXME", "HACK", "BUG"
    var text: String  # Cleaned comment snippet


def _is_id(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _find_comment_start(line: String) -> Int:
    """Locate `#` or `//` comment start outside of single/double quoted strings."""
    var n = line.byte_length()
    var p = line.unsafe_ptr()
    var in_q = 0
    var i = 0
    while i < n:
        var c = Int(p[i])
        if in_q != 0:
            if c == 92 and i + 1 < n:
                i += 2
                continue
            if c == in_q:
                in_q = 0
            i += 1
            continue
        if c == 34 or c == 39:
            in_q = c
            i += 1
            continue
        if c == 35:  # '#'
            return i
        if c == 47 and i + 1 < n and Int(p[i + 1]) == 47:  # '//'
            return i
        i += 1
    return -1


def _match_tag_at(s: String, idx: Int, tag: String) -> Bool:
    var n = s.byte_length()
    var m = tag.byte_length()
    if idx < 0 or idx + m > n:
        return False
    if idx > 0 and _is_id(Int(s.unsafe_ptr()[idx - 1])):
        return False
    if substr(s, idx, idx + m) != tag:
        return False
    if idx + m == n:
        return True
    var nxt = Int(s.unsafe_ptr()[idx + m])
    return nxt == 58 or nxt == 32 or nxt == 9 or nxt == 40 or nxt == 45  # ':', ' ', '\t', '(', '-'


def scan_todos_in_text(path: String, text: String) -> List[TodoItem]:
    """Scan an in-memory text buffer for TODO / FIXME / HACK / BUG comment markers."""
    var out = List[TodoItem]()
    if text.byte_length() == 0:
        return out^
    var tags = List[String]()
    tags.append("FIXME")
    tags.append("TODO")
    tags.append("BUG")
    tags.append("HACK")

    var lines = split_lines(text)
    for li in range(len(lines)):
        if len(out) >= MAX_TODO_ITEMS:
            break
        var line = trim_cr(lines[li])
        var cs = _find_comment_start(line)
        if cs < 0:
            continue
        var cmt = substr(line, cs, line.byte_length())
        var cn = cmt.byte_length()
        var found_tag = ""
        var found_off = -1
        for i in range(cn):
            for ti in range(len(tags)):
                if _match_tag_at(cmt, i, tags[ti]):
                    found_tag = tags[ti]
                    found_off = i
                    break
            if found_off >= 0:
                break
        if found_off >= 0:
            var snippet = str_strip(substr(cmt, found_off, cn))
            out.append(TodoItem(path, li + 1, cs + found_off + 1, found_tag, snippet))
    return out^


def scan_project_todos(root: String, limit: Int = MAX_TODO_ITEMS) -> List[TodoItem]:
    """Scan all source files in `root` for TODO / FIXME / BUG / HACK annotations."""
    var out = List[TodoItem]()
    if root.byte_length() == 0:
        return out^
    var files = collect_project_files(root, 1200)
    for fi in range(len(files)):
        if len(out) >= limit:
            break
        var fp = files[fi]
        var sz = host.fs_size(fp)
        if sz <= 0 or sz > MAX_TODO_FILE_BYTES:
            continue
        var txt = host.fs_read(fp)
        if txt.byte_length() == 0:
            continue
        var items = scan_todos_in_text(fp, txt)
        for k in range(len(items)):
            if len(out) >= limit:
                break
            out.append(items[k].copy())
    return out^
