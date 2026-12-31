"""Automated regression tests for moJoJo v1.1 PyCharm features & bug fixes:
- Multi-language syntax lexing (.mojo, .cpp, .json, .md, .cfg, .txt)
- Live Git gutter unified diff parser & live Git repo gutter marks
- TODO / FIXME / BUG / HACK workspace scanner
- PyCharm Context Actions (Alt+Enter): auto-import, optimize imports, def<->fn, docstring, wrap try/except
- Search Everywhere scope filtering (All / Files / Symbols / Actions)
- Native file rename & safe recursive directory delete
"""

from std.collections import Dict, List
from src.language.index import UsageIndex, index_project_with_usages
from src.workspace.search import find_usages
from src.platform import host
from src.core.paths import join
from src.core.util import str_find, str_strip, strip_ansi
from src.editor.lexer import lex_for_file, ST_KEYWORD, ST_COMMENT, ST_STRING, ST_TYPE, ST_FUNC, ST_DECORATOR
from src.editor.git_gutter import (
    GUTTER_ADD,
    GUTTER_MOD,
    GUTTER_DEL,
    parse_unified_diff_hunks,
    compute_git_gutter,
    git_status_for_path,
)
from src.git.repo import git_exe_path, refresh_git, git_commit_diff, GitCommit
from src.git.graph import compute_commit_graph
from src.workspace.todo import scan_todos_in_text, scan_project_todos
from src.language.intentions import (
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
    is_quickfix_intention,
    collect_intentions,
    insert_import_line,
    optimize_imports,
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
from src.compiler.diagnostics import Diag
from src.settings.settings import (
    ProjectWorkspace,
    workspace_key,
    workspace_file,
    save_project_workspace,
    load_project_workspace,
)
from src.language.palette import build_palette
from src.language.index import Symbol, SYM_FUNC
from src.ui.model import Tab


def fail(msg: String) raises:
    print("[FAIL]", msg)
    raise Error(msg)


def assert_true(cond: Bool, msg: String) raises:
    if not cond:
        fail(msg)
    print("[PASS]", msg)


def _run_git(gexe: String, args: String, cwd: String) raises -> String:
    var r = host.proc_run_direct(gexe, args, cwd, 5000)
    if r[0] != 0:
        fail("git " + args + " failed (" + String(r[0]) + "): " + r[1])
    return r[1]


def main() raises:
    # ------------------------------------------------------------------
    # 1. Multi-language lexer dispatch (fixes Mojo bleed on .txt/.md/.cpp/.json)
    # ------------------------------------------------------------------
    var txt_plain = "if this is in or not for from def struct"
    var lx_txt = lex_for_file(txt_plain, "notes.txt")
    assert_true(len(lx_txt.starts) == 0, "plain .txt emits zero syntax tokens (no Mojo bleed)")

    var lx_md = lex_for_file("# Heading\nSome `inline` text with **bold** and if/for words\n", "README.md")
    var md_has_heading = False
    var md_has_code = False
    for k in range(len(lx_md.styles)):
        if Int(lx_md.styles[k]) == ST_FUNC:
            md_has_heading = True
        if Int(lx_md.styles[k]) == ST_STRING:
            md_has_code = True
    assert_true(md_has_heading and md_has_code, ".md highlights headings and inline code cleanly")

    var lx_cpp = lex_for_file("#include <stdio.h>\n// cmt\nstatic int foo() { return 0; }\n", "mc.cpp")
    var cpp_has_inc = False
    var cpp_has_cmt = False
    var cpp_has_kw = False
    for k in range(len(lx_cpp.styles)):
        var st = Int(lx_cpp.styles[k])
        if st == ST_DECORATOR:
            cpp_has_inc = True
        elif st == ST_COMMENT:
            cpp_has_cmt = True
        elif st == ST_KEYWORD:
            cpp_has_kw = True
    assert_true(cpp_has_inc and cpp_has_cmt and cpp_has_kw, ".cpp highlights preprocessor, comments, and C++ keywords")

    var lx_json = lex_for_file("{\"name\": \"moJoJo\", \"ok\": true}\n", "pkg.json")
    var json_has_key = False
    var json_has_str = False
    var json_has_kw = False
    for k in range(len(lx_json.styles)):
        var st = Int(lx_json.styles[k])
        if st == ST_TYPE:
            json_has_key = True
        elif st == ST_STRING:
            json_has_str = True
        elif st == ST_KEYWORD:
            json_has_kw = True
    assert_true(json_has_key and json_has_str and json_has_kw, ".json distinguishes keys, strings, and booleans")

    # ------------------------------------------------------------------
    # 2. Git gutter unified diff parser + live repo diff markers & commit diff
    # ------------------------------------------------------------------
    var sample_diff = (
        "@@ -2,0 +3,2 @@\n"
        "+added1\n"
        "+added2\n"
        "@@ -6,1 +8,1 @@\n"
        "-old\n"
        "+new\n"
        "@@ -10,2 +11,0 @@\n"
        "-gone1\n"
        "-gone2\n"
    )
    var marks = parse_unified_diff_hunks(sample_diff)
    assert_true(len(marks) == 4, "parse_unified_diff_hunks parsed 2 added + 1 mod + 1 del marks")
    assert_true(marks[0].line0 == 2 and marks[0].kind == GUTTER_ADD, "added line 3 (0-based 2)")
    assert_true(marks[1].line0 == 3 and marks[1].kind == GUTTER_ADD, "added line 4 (0-based 3)")
    assert_true(marks[2].line0 == 7 and marks[2].kind == GUTTER_MOD, "modified line 8 (0-based 7)")
    assert_true(marks[3].line0 == 10 and marks[3].kind == GUTTER_DEL, "deleted anchor line 11 (0-based 10)")

    var base = join(host.fs_temp_dir(), "mojojo_v11_test_" + String(host.time_ms()))
    assert_true(host.fs_mkdirs(base), "created temp test dir")
    var gexe = git_exe_path()
    var repo = join(base, "repo")
    _ = host.fs_mkdirs(repo)
    _ = _run_git(gexe, "init", repo)
    _ = _run_git(gexe, "config user.name TestUser", repo)
    _ = _run_git(gexe, "config user.email test@example.com", repo)
    var main_p = join(repo, "app.mojo")
    _ = host.fs_write(main_p, "def main():\n    var a = 1\n    print(a)\n")
    _ = _run_git(gexe, "add app.mojo", repo)
    _ = _run_git(gexe, "commit -m init", repo)
    # Modify line 2 and add line 4
    _ = host.fs_write(main_p, "def main():\n    var a = 2\n    print(a)\n    print(99)\n")
    var live_marks = compute_git_gutter(repo, main_p)
    assert_true(len(live_marks) == 2, "live compute_git_gutter found 1 mod + 1 add against HEAD")
    assert_true(live_marks[0].line0 == 1 and live_marks[0].kind == GUTTER_MOD, "live gutter detected modified line 2")
    assert_true(live_marks[1].line0 == 3 and live_marks[1].kind == GUTTER_ADD, "live gutter detected added line 4")

    var gst = refresh_git(repo)
    assert_true(git_status_for_path(gst, main_p) == "M", "git_status_for_path returned 'M' for modified app.mojo")
    var cdiff = git_commit_diff(repo, gst.commits[0].hash)
    assert_true(str_find(cdiff, "+def main():") >= 0, "git_commit_diff returned commit patch")

    # ------------------------------------------------------------------
    # 3. TODO / FIXME / BUG / HACK scanner
    # ------------------------------------------------------------------
    var todo_src = (
        "var s = \"TODO inside string should be ignored\"\n"
        "# TODO: wire breakpoints\n"
        "var x = 1  # FIXME: handle overflow\n"
        "// BUG: null check needed\n"
        "# normal comment about todo list\n"
    )
    var tds = scan_todos_in_text("demo.mojo", todo_src)
    assert_true(len(tds) == 3, "scan_todos_in_text found exactly 3 comment markers (skipped string & lowercase)")
    assert_true(tds[0].tag == "TODO" and tds[0].line == 2, "detected TODO on line 2")
    assert_true(tds[1].tag == "FIXME" and tds[1].line == 3, "detected FIXME on line 3")
    assert_true(tds[2].tag == "BUG" and tds[2].line == 4, "detected BUG on line 4")

    _ = host.fs_write(join(repo, "notes.mojo"), "# TODO: project scan test\n")
    var proj_todos = scan_project_todos(repo)
    assert_true(len(proj_todos) >= 1 and proj_todos[0].tag == "TODO", "scan_project_todos found workspace TODO")

    # Regression: no false positives on prose/headings/triple-quoted docstrings; support block comments & bare leading TODO
    var tricky_src = (
        "\"\"\"\n"
        "# TODO: inside triple-quoted docstring must be ignored\n"
        "\"\"\"\n"
        "# 0 = All, 1 = Current file, 2 = FIXME/BUG\n"
        "# PyCharm 2025 ExpUI TODO toolwindow icon\n"
        "# 3. TODO / FIXME / BUG / HACK scanner\n"
        "# TODO / FIXME list heading\n"
        "# TODO bare leading comment works\n"
        "# TODO(alice): owner marker works\n"
        "/*\n"
        " * FIXME: block comment works\n"
        " */\n"
        "int x = 1'000'000; // HACK: digit separator does not swallow comment\n"
    )
    var tricky_tds = scan_todos_in_text("tricky.cpp", tricky_src)
    assert_true(len(tricky_tds) == 4, "tricky TODO scan found exactly 4 real markers with zero false positives")
    assert_true(tricky_tds[0].tag == "TODO" and tricky_tds[0].line == 8, "bare leading TODO matched on line 8")
    assert_true(tricky_tds[1].tag == "TODO" and tricky_tds[1].line == 9, "TODO(alice): matched on line 9")
    assert_true(tricky_tds[2].tag == "FIXME" and tricky_tds[2].line == 11, "/* FIXME: ... */ matched on line 11")
    assert_true(tricky_tds[3].tag == "HACK" and tricky_tds[3].line == 13, "HACK after C++14 digit separator matched on line 13")

    # Regression: strip_ansi clears buffer on CSI 2J / 3J and trims ConPTY startup blank lines
    var conpty_raw = "   \r\n\r\n\x1b[2J\x1b[H\r\n\r\nWindows PowerShell\r\nPS> "
    assert_true(strip_ansi(conpty_raw) == "Windows PowerShell\nPS> ", "strip_ansi cleans CSI 2J and ConPTY leading blank lines")

    # ------------------------------------------------------------------
    # 4. PyCharm Context Actions (Alt+Enter) & Optimize Imports (Ctrl+Alt+O)
    # ------------------------------------------------------------------
    var sample_mojo = (
        "\"\"\"Demo.\"\"\"\n\n"
        "from src.b import B\n"
        "from std.time import sleep\n"
        "from std.collections import Dict\n"
        "from std.time import sleep\n\n"
        "def run():\n"
        "    var xs = List[Int]()\n"
    )
    var list_pos = str_find(sample_mojo, "List")
    var ints = collect_intentions(sample_mojo, "demo.mojo", list_pos + 1, 9, List[Diag]())
    var has_auto_imp = False
    var has_wrap = False
    var has_opt = False
    for k in range(len(ints)):
        if ints[k].kind == INT_AUTO_IMPORT and ints[k].payload == "from std.collections import List":
            has_auto_imp = True
        if ints[k].kind == INT_WRAP_TRY:
            has_wrap = True
        if ints[k].kind == INT_OPTIMIZE_IMPORTS:
            has_opt = True
    assert_true(has_auto_imp, "collect_intentions suggested auto-import for std.collections.List")
    assert_true(has_wrap and has_opt, "collect_intentions offered wrap try/except and optimize imports")

    # Merge into existing `from std.collections import Dict`!
    var after_imp = insert_import_line(sample_mojo, "from std.collections import List")
    assert_true(str_find(after_imp, "from std.collections import Dict, List") >= 0, "insert_import_line merged List into existing std.collections import")

    # Optimize & sort imports (dedupes sleep, std.* before src.*)
    var opt = optimize_imports(sample_mojo)
    var i_col = str_find(opt, "from std.collections import Dict")
    var i_tim = str_find(opt, "from std.time import sleep")
    var i_loc = str_find(opt, "from src.b import B")
    assert_true(i_col >= 0 and i_tim > i_col and i_loc > i_tim, "optimize_imports sorted std.* before local imports")
    var second_sleep = str_find(opt, "sleep\nfrom std.time import sleep")
    assert_true(second_sleep < 0, "optimize_imports deduplicated repeated imports")

    var toggled = toggle_def_fn_line(sample_mojo, 8)
    assert_true(str_find(toggled, "fn run():") >= 0, "toggle_def_fn_line converted def -> fn")
    var with_doc = add_docstring_below(sample_mojo, 8)
    assert_true(str_find(with_doc, "def run():\n    \"\"\"TODO: describe.\"\"\"") >= 0, "add_docstring_below inserted indented docstring stub")
    var wrapped = wrap_line_try_except(sample_mojo, 9)
    assert_true(str_find(wrapped, "    try:\n        var xs = List[Int]()\n    except e:") >= 0, "wrap_line_try_except wrapped statement cleanly")

    # 4b. Synthesized Mojo Quick Fixes (type mismatch, missing raises, mutability, missing ':') + Mojo intentions
    var qf_src = (
        "def bench_loop(iters: String = 1_000_000):\n"
        "    var acc = 0\n"
        "    if acc == 0:\n"
        "        raise Error(\"boom\")\n"
        "    iters = 5\n"
        "def baz()\n"
        "    pass\n"
    )
    var qf_diags = List[Diag]()
    qf_diags.append(Diag("bench.mojo", 1, 32, 0, "cannot implicitly convert 'IntLiteral[1000000]' value to 'String'", "", 0, 0, 0, 0))
    qf_diags.append(Diag("bench.mojo", 4, 9, 0, "'raise' requires a surrounding 'try' block or the enclosing function to declare 'raises'", "", 0, 0, 0, 0))
    qf_diags.append(Diag("bench.mojo", 5, 5, 0, "expression must be mutable in assignment", "", 0, 0, 0, 0))
    qf_diags.append(Diag("bench.mojo", 6, 10, 0, "expected ':' in function definition", "", 0, 0, 0, 0))

    var tm_acts = collect_intentions(qf_src, "bench.mojo", 31, 1, qf_diags)
    var saw_chg_type = False
    var saw_wrap_ctor = False
    var saw_bad_def_to_fn = False
    for k in range(len(tm_acts)):
        if tm_acts[k].kind == INT_QUICK_REPLACE_LINE and tm_acts[k].title == "Change type 'String' to 'Int'":
            assert_true(is_quickfix_intention(tm_acts[k]), "type-change quick fix flagged as quickfix")
            var applied = apply_replace_line_payload(qf_src, tm_acts[k].payload)
            assert_true(str_find(applied, "def bench_loop(iters: Int = 1_000_000):") >= 0, "Change type quick fix replaced String with Int")
            saw_chg_type = True
        if tm_acts[k].kind == INT_QUICK_REPLACE_LINE and tm_acts[k].title == "Convert value with 'String(...)'":
            assert_true(is_quickfix_intention(tm_acts[k]), "ctor-wrap quick fix flagged as quickfix")
            var applied2 = apply_replace_line_payload(qf_src, tm_acts[k].payload)
            assert_true(str_find(applied2, "def bench_loop(iters: String = String(1_000_000)):") >= 0, "Convert value quick fix wrapped literal in String(...)")
            saw_wrap_ctor = True
        if tm_acts[k].kind == INT_TOGGLE_DEF_FN:
            saw_bad_def_to_fn = True
    assert_true(saw_chg_type and saw_wrap_ctor, "type mismatch synthesized both Change type and Convert value quick fixes")
    assert_true(not saw_bad_def_to_fn, "Mojo 1.4 def line does not suggest removed 'fn' syntax")

    # Missing `raises` on line 4
    var r_acts = collect_intentions(qf_src, "bench.mojo", str_find(qf_src, "raise"), 4, qf_diags)
    var saw_raises_qf = False
    for k in range(len(r_acts)):
        if r_acts[k].kind == INT_QUICK_REPLACE_LINE and str_find(r_acts[k].title, "Add 'raises'") >= 0:
            var r_applied = apply_replace_line_payload(qf_src, r_acts[k].payload)
            assert_true(str_find(r_applied, "def bench_loop(iters: String = 1_000_000) raises:") >= 0, "Add raises quick fix updated enclosing def header")
            saw_raises_qf = True
    assert_true(saw_raises_qf, "unhandled raise synthesized Add 'raises' quick fix")

    # Mutability error on line 5 (`iters = 5`)
    var m_acts = collect_intentions(qf_src, "bench.mojo", str_find(qf_src, "iters = 5"), 5, qf_diags)
    var saw_mut_qf = False
    for k in range(len(m_acts)):
        if m_acts[k].kind == INT_QUICK_REPLACE_LINE and str_find(m_acts[k].title, "mutable (mut)") >= 0:
            var m_applied = apply_replace_line_payload(qf_src, m_acts[k].payload)
            assert_true(str_find(m_applied, "def bench_loop(mut iters: String = 1_000_000):") >= 0, "mut quick fix added mut to enclosing parameter")
            saw_mut_qf = True
    assert_true(saw_mut_qf, "mutability error synthesized mut parameter quick fix")

    # Missing ':' on line 6 (`def baz()`)
    var col_acts = collect_intentions(qf_src, "bench.mojo", str_find(qf_src, "def baz()"), 6, qf_diags)
    var saw_colon_qf = False
    for k in range(len(col_acts)):
        if col_acts[k].kind == INT_QUICK_REPLACE_LINE and col_acts[k].title == "Add missing ':'":
            var c_applied = apply_replace_line_payload(qf_src, col_acts[k].payload)
            assert_true(str_find(c_applied, "def baz():") >= 0, "Add missing ':' quick fix appended colon")
            saw_colon_qf = True
    assert_true(saw_colon_qf, "missing colon error synthesized Add missing ':' quick fix")

    # Mojo intentions: explicit type on `var acc = 0`, invert `if acc == 0:`, add `-> None`
    var v_acts = collect_intentions(qf_src, "bench.mojo", str_find(qf_src, "var acc"), 2, List[Diag]())
    var saw_var_ty = False
    for k in range(len(v_acts)):
        if v_acts[k].kind == INT_MOJO_ADD_TYPE and v_acts[k].payload == "Int":
            saw_var_ty = True
    assert_true(saw_var_ty, "var acc = 0 offered explicit Int type intention")
    assert_true(str_find(add_mojo_var_type_line(qf_src, 2, "Int"), "    var acc: Int = 0") >= 0, "add_mojo_var_type_line added ': Int'")
    assert_true(str_find(invert_mojo_if_line(qf_src, 3), "    if acc != 0:") >= 0, "invert_mojo_if_line flipped == to !=")
    assert_true(str_find(add_mojo_return_none_line(qf_src, 1), "def bench_loop(iters: String = 1_000_000) -> None:") >= 0, "add_mojo_return_none_line added '-> None'")

    # ------------------------------------------------------------------
    # 5. Search Everywhere scope tabs
    # ------------------------------------------------------------------
    var files = List[String]()
    files.append("D:\\proj\\alpha.mojo")
    var syms = List[Symbol]()
    syms.append(Symbol("my_calc", SYM_FUNC, "D:\\proj\\alpha.mojo", 10, "def my_calc()", "", 0))
    var only_syms = build_palette("", List[Tab](), files, syms, True, False, 10, 2)
    assert_true(len(only_syms) == 1 and only_syms[0].kind == 2 and only_syms[0].title == "my_calc", "Search Everywhere Symbols scope returns symbols even on empty query")
    var only_files = build_palette("", List[Tab](), files, syms, True, False, 10, 1)
    assert_true(len(only_files) == 1 and only_files[0].kind == 1 and only_files[0].title == "alpha.mojo", "Search Everywhere Files scope returns files even on empty query")

    # ------------------------------------------------------------------
    # 6. Native FS rename & recursive directory delete
    # ------------------------------------------------------------------
    var sub = join(base, "folder_a")
    assert_true(host.fs_mkdirs(sub), "created folder_a")
    var f1 = join(sub, "old.mojo")
    var f2 = join(sub, "new.mojo")
    _ = host.fs_write(f1, "var k = 1\n")
    assert_true(host.fs_rename(f1, f2), "host.fs_rename renamed old.mojo -> new.mojo")
    assert_true(not host.fs_exists(f1) and host.fs_exists(f2), "renamed file exists at destination only")
    assert_true(host.fs_remove_dir(sub), "host.fs_remove_dir removed folder_a recursively")
    assert_true(not host.fs_exists(sub), "folder_a no longer exists after remove_dir")
    _ = host.fs_remove_dir(base)

    # ------------------------------------------------------------------
    # 7. Exact Multi-Lane Git Commit Graph (merge + fork convergence, zero stubs!)
    # ------------------------------------------------------------------
    # Topology matching user's Owu repo:
    #   c0 (master) -> c1 (merge of c3 [master] + c2 [feature]) -> c2 (feature -> c4) -> c3 (master -> c4) -> c4 (base -> c5) -> c5 (root)
    var g_commits = List[GitCommit]()
    g_commits.append(GitCommit("c0", "c0", "tip", "A", "now", "HEAD -> master", "c1", False))
    g_commits.append(GitCommit("c1", "c1", "Merge 0.0.2", "A", "now", "", "c3 c2", True))
    g_commits.append(GitCommit("c2", "c2", "feat commit", "A", "now", "0.0.2", "c4", False))
    g_commits.append(GitCommit("c3", "c3", "master commit", "A", "now", "", "c4", False))
    g_commits.append(GitCommit("c4", "c4", "base commit", "A", "now", "", "c5", False))
    g_commits.append(GitCommit("c5", "c5", "root", "A", "now", "", "", False))
    var g_idxs = List[Int]()
    for i in range(len(g_commits)):
        g_idxs.append(i)
    var gr = compute_commit_graph(g_commits, g_idxs)
    assert_true(len(gr) == 6, "compute_commit_graph produced 6 rows")
    # Merge row c1: on lane 0, p1_lane=0, p2_lane=1, pass_mask=0 (NO vertical stub on lane 1!)
    assert_true(gr[1].lane == 0 and gr[1].p1_lane == 0 and gr[1].p2_lane == 1 and gr[1].pass_mask == 0, "merge row has zero vertical stub on lane 1")
    # Feature row c2: on lane 1, in_self=True, pass_mask has lane 0, p1_lane=1 (since c4 not yet on lane 0)
    assert_true(gr[2].lane == 1 and gr[2].in_self and (gr[2].pass_mask & 1) != 0, "feature row passes lane 0 straight through")
    # Master row c3: stays on lane 0 (leftmost dominant!), does NOT jump to lane 1!
    assert_true(gr[3].lane == 0 and gr[3].p1_lane == 0 and (gr[3].pass_mask & 2) != 0, "master stays on lane 0 while lane 1 passes through")
    # Base row c4: on lane 0, conv_from_mask has lane 1 (blue lane curves cleanly into yellow dot!)
    assert_true(gr[4].lane == 0 and gr[4].in_self and (gr[4].conv_from_mask & 2) != 0, "base commit converges lane 1 smoothly into lane 0")
    # Root row c5: p1_lane == -1 (clean end)
    assert_true(gr[5].lane == 0 and gr[5].p1_lane == -1, "root commit ends cleanly")

    # Reverse ordering (c3 before c2): c2 curves directly into lane 0 at bottom of c2 row!
    var g2 = List[GitCommit]()
    g2.append(GitCommit("c1", "c1", "Merge", "A", "now", "", "c3 c2", True))
    g2.append(GitCommit("c3", "c3", "master commit", "A", "now", "", "c4", False))
    g2.append(GitCommit("c2", "c2", "feat commit", "A", "now", "", "c4", False))
    g2.append(GitCommit("c4", "c4", "base", "A", "now", "", "", False))
    var g2_idxs = List[Int]()
    for i in range(len(g2)):
        g2_idxs.append(i)
    var gr2 = compute_commit_graph(g2, g2_idxs)
    assert_true(gr2[2].lane == 1 and gr2[2].p1_lane == 0 and (gr2[2].pass_mask & 1) != 0, "side branch commit curves straight into existing lane 0 parent")

    # ------------------------------------------------------------------
    # 8. C / C++ / Header Context Actions (Alt+Enter) & Include Optimizer
    # ------------------------------------------------------------------
    var cpp_src = (
        "// Demo C++ file\n"
        "#include <string>\n"
        "#include \"local_b.h\"\n"
        "#include <windows.h>\n"
        "#include <string>\n"
        "#include \"local_a.h\"\n\n"
        "int compute(const char* name, int count) {\n"
        "    std::vector<int> xs;\n"
        "    if (name == NULL) {\n"
        "        int n = count + 1;\n"
        "        return n;\n"
        "    }\n"
        "    return 0;\n"
        "}\n"
    )
    var vec_pos = str_find(cpp_src, "vector")
    var cpp_acts = collect_intentions(cpp_src, "demo.cpp", vec_pos + 1, 9, List[Diag]())
    var saw_vec_inc = False
    var saw_cpp_try = False
    var saw_cpp_opt = False
    for k in range(len(cpp_acts)):
        if cpp_acts[k].kind == INT_C_AUTO_INCLUDE and cpp_acts[k].payload == "#include <vector>":
            saw_vec_inc = True
        if cpp_acts[k].kind == INT_C_WRAP_TRY:
            saw_cpp_try = True
        if cpp_acts[k].kind == INT_C_OPTIMIZE_INCLUDES:
            saw_cpp_opt = True
    assert_true(saw_vec_inc, "C++ collect_intentions suggested #include <vector>")
    assert_true(saw_cpp_try and saw_cpp_opt, "C++ collect_intentions offered try/catch and optimize #include")

    var cpp_inc = insert_c_include(cpp_src, "#include <vector>")
    assert_true(str_find(cpp_inc, "#include \"local_a.h\"\n#include <vector>") >= 0, "insert_c_include placed <vector> right after existing includes")

    var cpp_opt = optimize_imports_for_file(cpp_src, "demo.cpp")
    var p_la = str_find(cpp_opt, "#include \"local_a.h\"")
    var p_lb = str_find(cpp_opt, "#include \"local_b.h\"")
    var p_win = str_find(cpp_opt, "#include <windows.h>")
    var p_str = str_find(cpp_opt, "#include <string>")
    assert_true(p_la >= 0 and p_lb > p_la and p_win > p_lb and p_str > p_win, "optimize_c_includes sorted local headers, pinned <windows.h>, then system headers")
    assert_true(str_find(cpp_opt, "<string>\n#include <string>") < 0, "optimize_c_includes deduplicated repeated #include <string>")

    # NULL -> nullptr & invert if on line 10 (`if (name == NULL) {`)
    var if_acts = collect_intentions(cpp_src, "demo.cpp", str_find(cpp_src, "NULL") + 1, 10, List[Diag]())
    var saw_nullptr = False
    var saw_inv = False
    for k in range(len(if_acts)):
        if if_acts[k].kind == INT_C_USE_NULLPTR:
            saw_nullptr = True
        if if_acts[k].kind == INT_C_INVERT_IF:
            saw_inv = True
    assert_true(saw_nullptr and saw_inv, "C++ offered NULL->nullptr and invert if on line 10")
    assert_true(str_find(replace_c_null_with_nullptr(cpp_src, 10), "if (name == nullptr) {") >= 0, "replace_c_null_with_nullptr modernized NULL")
    assert_true(str_find(invert_c_if_line(cpp_src, 10), "if (name != NULL) {") >= 0, "invert_c_if_line flipped == to !=")

    # Doxygen generation on line 8 (`int compute(const char* name, int count) {`)
    var dox = add_c_doxygen_above(cpp_src, 8)
    assert_true(str_find(dox, "@brief TODO: describe compute.") >= 0 and str_find(dox, "@param name") >= 0 and str_find(dox, "@param count") >= 0 and str_find(dox, "@return") >= 0, "add_c_doxygen_above generated @brief, @param, and @return")

    # Split decl on line 11 (`int n = count + 1;`)
    var sp = split_c_decl_line(cpp_src, 11)
    assert_true(str_find(sp, "        int n;\n        n = count + 1;") >= 0, "split_c_decl_line separated declaration and assignment")

    # Toggle #include "..." <-> <...>
    assert_true(str_find(toggle_c_include_style(cpp_src, 3), "#include <local_b.h>") >= 0, "toggle_c_include_style switched quotes to angle brackets")
    assert_true(str_find(toggle_c_include_style(cpp_src, 2), "#include \"string\"") >= 0, "toggle_c_include_style switched angle brackets to quotes")

    # Pure C (.c): chooses <stdio.h>, NOT <cstdio>, and does NOT suggest C++ nullptr or try/catch
    var c_src = "int main(void) {\n    printf(\"hi\\n\");\n    return 0;\n}\n"
    var c_acts = collect_intentions(c_src, "hello.c", str_find(c_src, "printf") + 1, 2, List[Diag]())
    var saw_stdio_h = False
    var saw_c_try = False
    var saw_c_if = False
    var saw_c_ifdef = False
    for k in range(len(c_acts)):
        if c_acts[k].kind == INT_C_AUTO_INCLUDE and c_acts[k].payload == "#include <stdio.h>":
            saw_stdio_h = True
        if c_acts[k].kind == INT_C_WRAP_TRY:
            saw_c_try = True
        if c_acts[k].kind == INT_C_WRAP_IF:
            saw_c_if = True
        if c_acts[k].kind == INT_C_WRAP_IFDEF:
            saw_c_ifdef = True
    assert_true(saw_stdio_h and not saw_c_try and saw_c_if and saw_c_ifdef, "pure .c suggested <stdio.h>, if/ifdef wrappers, and no C++ try/catch")

    # Header (.h): offers #pragma once, #ifndef guard, extern "C", and Create function body
    var h_src = "int add_nums(int a, int b);\n"
    var h_acts = collect_intentions(h_src, "my_math.h", 4, 1, List[Diag]())
    var saw_po = False
    var saw_ig = False
    var saw_ec = False
    var saw_body = False
    for k in range(len(h_acts)):
        if h_acts[k].kind == INT_C_ADD_PRAGMA_ONCE:
            saw_po = True
        if h_acts[k].kind == INT_C_ADD_HEADER_GUARD and h_acts[k].payload == "MY_MATH_H":
            saw_ig = True
        if h_acts[k].kind == INT_C_WRAP_EXTERN_C:
            saw_ec = True
        if h_acts[k].kind == INT_C_GEN_BODY:
            saw_body = True
    assert_true(saw_po and saw_ig and saw_ec and saw_body, ".h offered #pragma once, #ifndef MY_MATH_H, extern \"C\", and Create function body")
    assert_true(str_find(add_c_pragma_once(h_src), "#pragma once\n\nint add_nums") >= 0, "add_c_pragma_once prepended #pragma once")
    var guarded = add_c_header_guard(h_src, "MY_MATH_H")
    assert_true(str_find(guarded, "#ifndef MY_MATH_H\n#define MY_MATH_H") >= 0 and str_find(guarded, "#endif // MY_MATH_H") >= 0, "add_c_header_guard wrapped header")
    assert_true(str_find(wrap_c_extern_c(guarded), "extern \"C\" {") >= 0, "wrap_c_extern_c added __cplusplus guard")
    assert_true(str_find(generate_c_func_body(h_src, 1), "int add_nums(int a, int b) {\n    // TODO: implement\n}") >= 0, "generate_c_func_body expanded prototype")

    # Non-code file (.md): zero Mojo/C context actions leak
    var md_acts = collect_intentions("# Heading\nsome prose\n", "README.md", 12, 2, List[Diag]())
    assert_true(len(md_acts) == 0, "markdown file receives zero Mojo/C context actions")

    # ------------------------------------------------------------------
    # 9. PyCharm-Style Per-Project Workspace Persistence & Tab Isolation
    # ------------------------------------------------------------------
    assert_true(
        workspace_key("D:\\Projects\\Alpha\\") == workspace_key("d:/projects/alpha"),
        "workspace_key normalizes case, slashes, and trailing separator",
    )
    var ws_base = join(host.fs_temp_dir(), "mojojo_ws_test_" + String(host.time_ms()))
    var proj_a = join(ws_base, "proj_a")
    var proj_b = join(ws_base, "proj_b")
    var sub_a = join(proj_a, "src")
    assert_true(host.fs_mkdirs(sub_a) and host.fs_mkdirs(proj_b), "created temp projects A and B")
    var fa1 = join(sub_a, "alpha.mojo")
    var fa2 = join(proj_a, "beta.mojo")
    var fb1 = join(proj_b, "beta.cpp")
    _ = host.fs_write(fa2, "struct Point:\n    pass\n# Point()\n")
    _ = host.fs_write(fa1, "from beta import Point\r\ndef main():\r\n    print(Point(), \"Point\") # Point()\r\n")
    var usage = UsageIndex()
    _ = index_project_with_usages(proj_a, usage)
    assert_true(usage.count("Point") == 2 and usage.count("main") == 0, "Code Vision includes imports and calls, excludes declarations, comments and strings")
    var found = find_usages(proj_a, "Point")
    assert_true(len(found) == 2 and found[1].line == 3 and found[1].col == 11, "Find Usages matches Code Vision with CRLF")
    var buffers = Dict[String, String]()
    buffers[fa1.lower()] = "def main():\n    Pointed()\n    Point(Point())\n    # Point\n"
    _ = usage.update(fa1, buffers.get(fa1.lower(), ""))
    var unsaved = find_usages(proj_a, "Point", buffers)
    assert_true(len(unsaved) == 2 and unsaved[0].line == 3 and unsaved[1].col == 11, "Find Usages overlays unsaved text, including two calls on the same line")
    buffers[fa1.lower()] = "from beta import Point\n" + "def f(Point: Int):\n    print(Point)\n" + "def g():\n    var Point = Point()\n    print(Point)\n"
    _ = usage.update(fa1, buffers.get(fa1.lower(), ""))
    var filtered = find_usages(proj_a, "Point", buffers)
    assert_true(usage.count("Point") == 2 and len(filtered) == 2 and filtered[1].line == 5 and filtered[1].col == 17, "project usages exclude shadowed names but include the constructor in the initializer")
    _ = usage.update(fa1, "var Point = 2\nprint(\"Point\")")
    assert_true(usage.count("Point") == 0, "Updating a file removes its old references")
    _ = host.fs_write(fb1, "int main() { return 0; }\n")

    var ta = List[String]()
    ta.append(fa1)
    ta.append(fa2)
    var tla = List[Int]()
    tla.append(12)
    tla.append(3)
    var tca = List[Int]()
    tca.append(5)
    tca.append(2)
    var tsa = List[Int]()
    tsa.append(4)
    tsa.append(0)
    var exp_a = List[String]()
    exp_a.append(sub_a)
    var bms_a = List[String]()
    bms_a.append(fa1 + "|2|pass")
    var views_a = List[String]()
    views_a.append("active|" + fa2 + "|1|0|-")
    save_project_workspace(ProjectWorkspace(proj_a, ta^, tla^, tca^, tsa^, 1, exp_a^, bms_a^, views_a^))

    var tb = List[String]()
    tb.append(fb1)
    var tlb = List[Int]()
    tlb.append(7)
    var tcb = List[Int]()
    tcb.append(4)
    var tsb = List[Int]()
    tsb.append(1)
    save_project_workspace(ProjectWorkspace(proj_b, tb^, tlb^, tcb^, tsb^, 0, List[String](), List[String](), List[String]()))

    var loaded_a = load_project_workspace(proj_a)
    var loaded_b = load_project_workspace(proj_b)
    assert_true(len(loaded_a.editor_state) == 1 and loaded_a.editor_state[0] == "active|" + fa2 + "|1|0|-", "Project A restored editor metadata")
    assert_true(len(loaded_b.editor_state) == 0, "Project B did not inherit Project A's view")
    assert_true(len(loaded_a.tabs) == 2 and loaded_a.active == 1, "Project A restored its 2 tabs and active index")
    assert_true(loaded_a.tabs[0] == fa1 and loaded_a.tab_lines[0] == 12 and loaded_a.tab_cols[0] == 5 and loaded_a.tab_scrolls[0] == 4, "Project A restored exact tab caret and scroll")
    assert_true(len(loaded_a.expanded) == 1 and loaded_a.expanded[0] == sub_a, "Project A restored expanded folders")
    assert_true(len(loaded_a.bookmarks) == 1 and str_find(loaded_a.bookmarks[0], "|2|pass") > 0, "Project A restored bookmarks")
    assert_true(len(loaded_b.tabs) == 1 and loaded_b.tabs[0] == fb1 and loaded_b.tab_lines[0] == 7, "Project B restored ONLY its own tab (zero leakage from Project A)")

    _ = host.fs_remove(workspace_file(proj_a))
    _ = host.fs_remove(workspace_file(proj_b))
    _ = host.fs_remove_dir(ws_base)

    print("ALL V1.1 PYCHARM FEATURE TESTS PASSED!")
