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


def _is_digit(c: Int) -> Bool:
    return c >= 48 and c <= 57


def _is_hex(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 70) or (c >= 97 and c <= 102)


def _match_explicit_tag_at(s: String, idx: Int, tag: String) -> Bool:
    """Match explicit markers like `TODO:`, `FIXME(name):`, `BUG(#123)` anywhere in comment text."""
    var n = s.byte_length()
    var m = tag.byte_length()
    if idx < 0 or idx + m >= n:
        return False
    var p = s.unsafe_ptr()
    if idx > 0:
        var prev = Int(p[idx - 1])
        if prev != 32 and prev != 9 and prev != 40 and prev != 91:  # ' ', '\t', '(', '['
            return False
    if substr(s, idx, idx + m) != tag:
        return False
    var nxt = Int(p[idx + m])
    if nxt == 58:  # ':'
        return True
    if nxt == 40:  # '(' -> require closing ')'
        var j = idx + m + 1
        while j < n and Int(p[j]) != 41:
            j += 1
        return j > idx + m + 1 and j < n
    return False


def _match_leading_bare_tag(trimmed: String, tag: String) -> Bool:
    """Match bare markers at the very start of a comment body (`# TODO fix X`, `# FIXME - Y`)."""
    var n = trimmed.byte_length()
    var m = tag.byte_length()
    if n <= m or substr(trimmed, 0, m) != tag:
        return False
    var p = trimmed.unsafe_ptr()
    var nxt = Int(p[m])
    if nxt != 32 and nxt != 9 and nxt != 45:  # ' ', '\t', '-'
        return False
    var j = m
    while j < n and (Int(p[j]) == 32 or Int(p[j]) == 9):
        j += 1
    if j < n and Int(p[j]) == 45:  # optional '-' separator
        j += 1
        while j < n and (Int(p[j]) == 32 or Int(p[j]) == 9):
            j += 1
    if j >= n:
        return False
    # Reject headings / lists like `# TODO / FIXME / BUG`
    if Int(p[j]) == 47:  # '/'
        return False
    return True


def _extract_todo_from_body(
    path: String, line_num: Int, body_start: Int, body: String, tags: List[String], mut out: List[TodoItem]
) -> None:
    var bn = body.byte_length()
    if bn == 0 or len(out) >= MAX_TODO_ITEMS:
        return
    var bp = body.unsafe_ptr()
    # Skip leading whitespace (and leading '*' on block-comment continuation lines)
    var lead = 0
    while lead < bn and (Int(bp[lead]) == 32 or Int(bp[lead]) == 9):
        lead += 1
    if lead < bn and Int(bp[lead]) == 42:  # '*'
        lead += 1
        while lead < bn and (Int(bp[lead]) == 32 or Int(bp[lead]) == 9):
            lead += 1
    if lead >= bn:
        return
    var trimmed = str_strip(substr(body, lead, bn))
    if trimmed.byte_length() == 0:
        return
    # 1. Prefer explicit `TAG:` / `TAG(owner)` anywhere in comment body
    var tn = trimmed.byte_length()
    for i in range(tn):
        for ti in range(len(tags)):
            if _match_explicit_tag_at(trimmed, i, tags[ti]):
                var snippet = str_strip(substr(trimmed, i, tn))
                out.append(TodoItem(path, line_num, body_start + lead + i + 1, tags[ti], snippet))
                return
    # 2. Otherwise accept bare `# TODO description` only at start of comment body
    for ti in range(len(tags)):
        if _match_leading_bare_tag(trimmed, tags[ti]):
            out.append(TodoItem(path, line_num, body_start + lead + 1, tags[ti], trimmed))
            return


def scan_todos_in_text(path: String, text: String) -> List[TodoItem]:
    """Scan an in-memory text buffer for TODO / FIXME / HACK / BUG comment markers.

    Ignores string literals (including multi-line triple-quoted docstrings) and scans
    `#`, `//`, and `/* ... */` comments without false-positiving on prose or headings.
    """
    var out = List[TodoItem]()
    if text.byte_length() == 0:
        return out^
    var tags = List[String]()
    tags.append("FIXME")
    tags.append("TODO")
    tags.append("BUG")
    tags.append("HACK")

    var lines = split_lines(text)
    var in_triple = 0
    var in_block_cmt = False
    for li in range(len(lines)):
        if len(out) >= MAX_TODO_ITEMS:
            break
        var line = trim_cr(lines[li])
        var n = line.byte_length()
        var p = line.unsafe_ptr()
        var in_q = 0
        var i = 0
        while i < n:
            if in_block_cmt:
                var end_i = i
                var closed = False
                while end_i + 1 < n:
                    if Int(p[end_i]) == 42 and Int(p[end_i + 1]) == 47:  # '*/'
                        closed = True
                        break
                    end_i += 1
                var seg_end = end_i if closed else n
                _extract_todo_from_body(path, li + 1, i, substr(line, i, seg_end), tags, out)
                if closed:
                    in_block_cmt = False
                    i = end_i + 2
                    continue
                break
            if in_triple != 0:
                var c = Int(p[i])
                if c == 92 and i + 1 < n:
                    i += 2
                    continue
                if c == in_triple and i + 2 < n and Int(p[i + 1]) == in_triple and Int(p[i + 2]) == in_triple:
                    in_triple = 0
                    i += 3
                    continue
                i += 1
                continue
            var c = Int(p[i])
            if in_q != 0:
                if c == 92 and i + 1 < n:
                    i += 2
                    continue
                if c == in_q:
                    in_q = 0
                i += 1
                continue
            if (c == 34 or c == 39) and i + 2 < n and Int(p[i + 1]) == c and Int(p[i + 2]) == c:
                in_triple = c
                i += 3
                continue
            if c == 34:
                in_q = 34
                i += 1
                continue
            if c == 39:
                # Ignore C++14 numeric digit separators like `1'000'000`
                if i > 0 and _is_digit(Int(p[i - 1])) and i + 1 < n and _is_hex(Int(p[i + 1])):
                    i += 1
                    continue
                in_q = 39
                i += 1
                continue
            if c == 35:  # '#'
                _extract_todo_from_body(path, li + 1, i + 1, substr(line, i + 1, n), tags, out)
                break
            if c == 47 and i + 1 < n and Int(p[i + 1]) == 47:  # '//'
                _extract_todo_from_body(path, li + 1, i + 2, substr(line, i + 2, n), tags, out)
                break
            if c == 47 and i + 1 < n and Int(p[i + 1]) == 42:  # '/*'
                in_block_cmt = True
                i += 2
                continue
            i += 1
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
