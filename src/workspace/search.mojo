"""Project-wide text search, find usages, and safe Mojo symbol rename."""

from std.collections import Dict, List
from src.editor.lexer import NameScan, lex_names
from src.language.scopes import Scopes, analyze, local_scopes, ARG_LABEL
from src.platform import host
from src.language.modules import ModuleMap
from src.core.util import strip_bom, substr, split_lines, str_strip, str_find, str_find_from, trim_cr
from src.core.paths import join, ext_lower, path_eq

comptime MAX_FILES = 4000
comptime MAX_MATCHES = 500
comptime MAX_FILE_BYTES = 2 * 1024 * 1024


@fieldwise_init
struct Match(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int      # 1-based
    var col: Int       # 1-based (byte column)
    var text: String


def _skip_dir(name: String) -> Bool:
    if name.byte_length() == 0:
        return True
    if Int(name.unsafe_ptr()[0]) == 46:
        return True
    return name == "build" or name == "__pycache__" or name == "node_modules" or name == ".git"


def _skip_file(name: String) -> Bool:
    if name.byte_length() == 0:
        return True
    if Int(name.unsafe_ptr()[0]) == 46:
        return True
    var ext = ext_lower(name)
    if ext == ".exe" or ext == ".dll" or ext == ".lib" or ext == ".obj" or ext == ".pdb":
        return True
    if ext == ".png" or ext == ".jpg" or ext == ".ico" or ext == ".zip" or ext == ".mojoc":
        return True
    return False


def _collect(mut files: List[String], dir: String, depth: Int, mojo_only: Bool = False) -> None:
    if depth > 8 or len(files) >= MAX_FILES:
        return
    var raw = host.fs_list(dir)
    if raw.byte_length() == 0:
        return
    var lines = split_lines(raw)
    for k in range(len(lines)):
        var line = trim_cr(lines[k])
        if line.byte_length() < 3:
            continue
        var kind = Int(line.unsafe_ptr()[0])
        var name = substr(line, 2, line.byte_length())
        var full = join(dir, name)
        if kind == 68:
            if not _skip_dir(name):
                _collect(files, full, depth + 1, mojo_only)
        else:
            if mojo_only:
                if ext_lower(name) == ".mojo":
                    files.append(full)
            elif not _skip_file(name):
                files.append(full)
        if len(files) >= MAX_FILES:
            return


def collect_project_files(root: String, limit: Int = 2000) -> List[String]:
    """Return list of readable project files for Search Everywhere."""
    var files = List[String]()
    if root.byte_length() == 0:
        return files^
    _collect(files, root, 0, False)
    while len(files) > limit:
        _ = files.pop()
    return files^


def _ci_find(hay: String, needle_lower: String) -> Int:
    var n = hay.byte_length()
    var m = needle_lower.byte_length()
    if m == 0:
        return 0
    if m > n:
        return -1
    return str_find(hay.lower(), needle_lower)


def _match_file_mask(path: String, mask_in: String) -> Bool:
    var mask = str_strip(mask_in).lower()
    if mask.byte_length() == 0 or mask == "*" or mask == "*.*":
        return True
    var pl = path.lower()
    # Support comma/semicolon-separated patterns like `*.mojo, *.cpp`
    var s = 0
    for i in range(mask.byte_length() + 1):
        var at_end = (i == mask.byte_length())
        var c = Int(mask.unsafe_ptr()[unsafe_offset=i]) if not at_end else 44
        if at_end or c == 44 or c == 59:
            var pat = str_strip(substr(mask, s, i))
            if pat.byte_length() > 0:
                if pat.startswith("*"):
                    var suf = substr(pat, 1, pat.byte_length())
                    if pl.byte_length() >= suf.byte_length() and substr(pl, pl.byte_length() - suf.byte_length(), pl.byte_length()) == suf:
                        return True
                elif str_find(pl, pat) >= 0:
                    return True
            s = i + 1
    return False


def search_project_ex(
    root: String, query: String, case_sensitive: Bool, whole_word: Bool, file_mask: String
) -> List[Match]:
    """PyCharm Find in Files search with Match Case, Whole Words, and File Mask (`*.mojo`)."""
    var out = List[Match]()
    var q = query if case_sensitive else query.lower()
    if q.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0, False)
    var qlen = q.byte_length()
    for fi in range(len(files)):
        if len(out) >= MAX_MATCHES:
            break
        var path = files[fi]
        if not _match_file_mask(path, file_mask):
            continue
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        if host.fs_is_binary(path) != 0:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var lines = split_lines(text)
        for li in range(len(lines)):
            if len(out) >= MAX_MATCHES:
                break
            var line = trim_cr(lines[li])
            var hay = line if case_sensitive else line.lower()
            var pos = 0
            while pos < hay.byte_length():
                var idx = str_find_from(hay, q, pos)
                if idx < 0:
                    break
                var ok = True
                if whole_word:
                    if idx > 0 and _ident_byte(Int(hay.unsafe_ptr()[unsafe_offset=idx - 1])):
                        ok = False
                    if idx + qlen < hay.byte_length() and _ident_byte(Int(hay.unsafe_ptr()[unsafe_offset=idx + qlen])):
                        ok = False
                if ok:
                    out.append(Match(path, li + 1, idx + 1, line))
                    break
                pos = idx + max(1, qlen)
    return out^


def replace_in_project(
    root: String,
    query: String,
    replacement: String,
    case_sensitive: Bool,
    whole_word: Bool,
    file_mask: String,
) -> Tuple[Int, Int]:
    """PyCharm Replace in Files: returns `(replacements_count, files_modified)`."""
    var q = query if case_sensitive else query.lower()
    var qlen = q.byte_length()
    if qlen == 0 or root.byte_length() == 0:
        return (0, 0)
    var files = List[String]()
    _collect(files, root, 0, False)
    var total = 0
    var fmod = 0
    for fi in range(len(files)):
        var path = files[fi]
        if not _match_file_mask(path, file_mask):
            continue
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        if host.fs_is_binary(path) != 0:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var hay = text if case_sensitive else text.lower()
        var out = String()
        var last = 0
        var pos = 0
        var fcnt = 0
        while pos < hay.byte_length():
            var idx = str_find_from(hay, q, pos)
            if idx < 0:
                break
            var ok = True
            if whole_word:
                if idx > 0 and _ident_byte(Int(hay.unsafe_ptr()[unsafe_offset=idx - 1])):
                    ok = False
                if idx + qlen < hay.byte_length() and _ident_byte(Int(hay.unsafe_ptr()[unsafe_offset=idx + qlen])):
                    ok = False
            if ok:
                out += substr(text, last, idx) + replacement
                last = idx + qlen
                pos = last
                fcnt += 1
            else:
                pos = idx + 1
        if fcnt > 0:
            out += substr(text, last, text.byte_length())
            if host.fs_write(path, out):
                total += fcnt
                fmod += 1
    return (total, fmod)


def search_project(root: String, query: String, case_sensitive: Bool) -> List[Match]:
    var out = List[Match]()
    var q = query if case_sensitive else query.lower()
    if q.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0, False)
    for fi in range(len(files)):
        if len(out) >= MAX_MATCHES:
            break
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var lines = split_lines(text)
        for li in range(len(lines)):
            if len(out) >= MAX_MATCHES:
                break
            var line = trim_cr(lines[li])
            var idx = str_find(line, q) if case_sensitive else _ci_find(line, q)
            if idx >= 0:
                out.append(Match(path, li + 1, idx + 1, line))
    return out^


def _ident_byte(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _append_matches(mut out: List[Match], path: String, text: String, positions: List[Int]):
    var pos = 0
    var start = 0
    var line = 1
    var end = -1
    var preview = String()
    for hit in positions:
        if len(out) >= MAX_MATCHES:
            break
        while pos < hit:
            if Int(text.unsafe_ptr()[pos]) == 10:
                line += 1
                start = pos + 1
            pos += 1
        if end < hit:
            end = str_find_from(text, "\n", hit)
            if end < 0:
                end = text.byte_length()
            preview = trim_cr(substr(text, start, end))
        out.append(Match(path, line, hit - start + 1, preview))


def local_usages(path: String, text: String, scopes: Scopes, idx: Int) -> List[Match]:
    var out = List[Match]()
    _append_matches(out, path, text, scopes.positions(idx, False))
    return out^


def find_usages(root: String, word: String, buffers: Dict[String, String] = Dict[String, String](), target: String = "") -> List[Match]:
    """Use code references only. Buffer keys are normalized Windows paths."""
    var out = List[Match]()
    if word.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0, True)
    for path in files:
        if len(out) >= MAX_MATCHES:
            break
        var key = path.lower().replace("/", "\\")
        var text: String
        if key in buffers:
            text = buffers.get(key, "")
        else:
            var size = host.fs_size(path)
            if size <= 0 or size > MAX_FILE_BYTES:
                continue
            text = strip_bom(host.fs_read(path))
        if text.byte_length() == 0 or text.byte_length() > MAX_FILE_BYTES or str_find(text, word) < 0:
            continue
        var scan = NameScan(True)
        var lx = lex_names(text, scan)
        var scopes = analyze(text, lx)
        var modules = ModuleMap(root, path)
        _ = modules.collect(scopes, scan, word, target)
        _append_matches(out, path, text, scan.positions)
    return out^


def _rename_text_code_only(
    text: String, old_word: String, new_word: String, apply: Bool, root: String, path: String, target: String
) -> Tuple[Int, String]:
    """Restrict project renames to code outside local bindings."""
    if old_word.byte_length() == 0 or str_find(text, old_word) < 0:
        return (0, text if apply else String())
    var tree = local_scopes(text)
    var modules = ModuleMap(root, path)
    var count = 0
    var last = 0
    var out = String()
    for hit in tree.names:
        if hit.name != old_word or hit.binding >= 0 or hit.binding == ARG_LABEL:
            continue
        if target.byte_length() > 0:
            var origin = modules.origin(tree, hit)
            if origin.byte_length() > 0 and not path_eq(origin, target):
                continue
        count += 1
        if apply:
            out += substr(text, last, hit.start)
            out += new_word
            last = hit.start + old_word.byte_length()
    if apply:
        out += substr(text, last, text.byte_length())
    return (count, out^)


def count_rename_in_project(root: String, old_word: String, target: String = "") -> Tuple[Int, Int]:
    """Return (occurrences, files_affected) for a code-only whole-word rename preview."""
    if old_word.byte_length() == 0 or root.byte_length() == 0:
        return (0, 0)
    var files = List[String]()
    _collect(files, root, 0, True)
    var total = 0
    var file_cnt = 0
    for fi in range(len(files)):
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        if host.fs_is_binary(path) != 0:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var r = _rename_text_code_only(text, old_word, old_word, False, root, path, target)
        if r[0] > 0:
            total += r[0]
            file_cnt += 1
    return (total, file_cnt)


def rename_in_project(root: String, old_word: String, new_word: String, target: String = "") -> Int:
    """Whole-word rename scoped safely to .mojo source files, skipping strings and comments."""
    if old_word.byte_length() == 0 or new_word.byte_length() == 0:
        return 0
    if root.byte_length() == 0:
        return 0
    var files = List[String]()
    _collect(files, root, 0, True)
    var total = 0
    for fi in range(len(files)):
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        if host.fs_is_binary(path) != 0:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var r = _rename_text_code_only(text, old_word, new_word, True, root, path, target)
        if r[0] > 0:
            total += r[0]
            _ = host.fs_write(path, r[1])
    return total
