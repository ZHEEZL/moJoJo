"""Live PyCharm-style VCS Git Gutter diff marker engine and file status helper."""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr
from src.core.paths import path_eq
from src.git.repo import GitState, git_exe_path, win_quote_arg

comptime GUTTER_ADD = 1
comptime GUTTER_MOD = 2
comptime GUTTER_DEL = 3


@fieldwise_init
struct GutterMark(Movable, Copyable, ImplicitlyCopyable):
    var line0: Int   # 0-based editor line index
    var kind: Int    # GUTTER_ADD, GUTTER_MOD, GUTTER_DEL


def _parse_int_safe(s: String) -> Int:
    try:
        return Int(str_strip(s))
    except e:
        return -1


def _parse_range(tok: String) -> Tuple[Int, Int]:
    """Parse `start` or `start,count` from a unified diff hunk range."""
    var comma = str_find(tok, ",")
    if comma < 0:
        var st = _parse_int_safe(tok)
        return (st, 1)
    var st = _parse_int_safe(substr(tok, 0, comma))
    var cnt = _parse_int_safe(substr(tok, comma + 1, tok.byte_length()))
    return (st, cnt)


def parse_unified_diff_hunks(diff_text: String) -> List[GutterMark]:
    """Parse `git diff -U0` hunk headers (`@@ -a,b +c,d @@`) into 0-based line gutter marks."""
    var out = List[GutterMark]()
    if diff_text.byte_length() == 0:
        return out^
    var lines = split_lines(diff_text)
    for k in range(len(lines)):
        var ln = trim_cr(lines[k])
        if not starts_with(ln, "@@ -"):
            continue
        var end_at = str_find(substr(ln, 3, ln.byte_length()), " @@")
        if end_at < 0:
            continue
        var hdr = substr(ln, 4, 3 + end_at)  # e.g. "12,3 +12,5"
        var sp = str_find(hdr, " +")
        if sp <= 0:
            continue
        var old_tok = substr(hdr, 0, sp)
        var new_tok = substr(hdr, sp + 2, hdr.byte_length())
        var old_r = _parse_range(old_tok)
        var new_r = _parse_range(new_tok)
        var old_cnt = old_r[1]
        var new_start = new_r[0]
        var new_cnt = new_r[1]
        if new_start < 0 or old_cnt < 0 or new_cnt < 0:
            continue
        if old_cnt == 0 and new_cnt > 0:
            for i in range(min(new_cnt, 2000)):
                out.append(GutterMark(max(0, new_start - 1 + i), GUTTER_ADD))
        elif new_cnt == 0 and old_cnt > 0:
            out.append(GutterMark(max(0, new_start - 1), GUTTER_DEL))
        elif old_cnt > 0 and new_cnt > 0:
            for i in range(min(new_cnt, 2000)):
                out.append(GutterMark(max(0, new_start - 1 + i), GUTTER_MOD))
    return out^


def _rel_from_root(repo_root: String, full_path: String) -> String:
    var r = repo_root
    var rn = r.byte_length()
    while rn > 0 and (Int(r.unsafe_ptr()[rn - 1]) == 92 or Int(r.unsafe_ptr()[rn - 1]) == 47):
        rn -= 1
    r = substr(r, 0, rn)
    if rn == 0 or full_path.byte_length() <= rn + 1:
        return String()
    var pref = substr(full_path, 0, rn)
    if not path_eq(pref, r):
        return String()
    var sep = Int(full_path.unsafe_ptr()[rn])
    if sep != 92 and sep != 47:
        return String()
    var rel = substr(full_path, rn + 1, full_path.byte_length())
    # Convert backslashes to forward slashes for git pathspec consistency
    var out = String()
    for i in range(rel.byte_length()):
        if Int(rel.unsafe_ptr()[i]) == 92:
            out += "/"
        else:
            out += substr(rel, i, i + 1)
    return out^


def compute_git_gutter(repo_root: String, file_path: String) -> List[GutterMark]:
    """Compute live added/modified/deleted gutter marks against HEAD for an open file."""
    var empty = List[GutterMark]()
    if repo_root.byte_length() == 0 or file_path.byte_length() == 0:
        return empty^
    var rel = _rel_from_root(repo_root, file_path)
    if rel.byte_length() == 0:
        return empty^
    var gexe = git_exe_path()
    if gexe.byte_length() == 0:
        return empty^
    var args = "-c core.quotepath=false -c core.safecrlf=false diff -U0 --no-color HEAD -- " + win_quote_arg(rel)
    var r = host.proc_run_direct(gexe, args, repo_root, 2000)
    if r[0] != 0 or r[1].byte_length() == 0:
        return empty^
    return parse_unified_diff_hunks(r[1])


def git_status_for_path(git: GitState, full_path: String) -> String:
    """Return Git status code ('M', 'A', '?', 'D', 'R') for a project tree path, or ''."""
    if not git.is_repo or git.repo_root.byte_length() == 0 or full_path.byte_length() == 0:
        return String()
    var rel = _rel_from_root(git.repo_root, full_path)
    if rel.byte_length() == 0:
        return String()
    for k in range(len(git.files)):
        if path_eq(git.files[k].path, rel):
            return git.files[k].code
    return String()
