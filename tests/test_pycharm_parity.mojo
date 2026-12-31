"""Automated regression tests for moJoJo PyCharm 1-to-1 Parity features.

Covers:
- Code Generation (Alt+Insert): struct field parser, __init__, copyinit, moveinit, write_to, __eq__, __str__, struct, test, main
- Surround With (Ctrl+Alt+T): if, if/else, for, while, try/except, try/finally, with
- Refactoring Engine: Extract Variable, Extract Comptime, Extract Function (with free-var params), Inline Variable
- Editor Text Utilities: Join Lines, Toggle Case, Sort Lines, Block Comment (Mojo & C/C++)
- Live Templates & Smart Postfix Completion (.print, .not, .if, .for, .ret, .var, .len, .str)
- Run/Test/Build Configurations persistence, command builder, and Mojo test output parser
- ANSI SGR 16-color terminal parser & CSI 2J screen clear
- Project Find/Replace with Whole Words & File Masks (`*.mojo`)
- External Libraries stdlib stub rendering
"""

from std.collections import List
from src.platform import host
from src.editor.find_history import FindHistory, missing_group
from src.core.paths import join
from src.core.util import str_find, starts_with
from src.core.ansi import clean_ansi_keep_sgr, parse_ansi_line, ansi_palette_color
from src.language.refactor import (
    GEN_INIT,
    GEN_COPYINIT,
    GEN_MOVEINIT,
    GEN_WRITE_TO,
    GEN_EQ,
    GEN_STR,
    GEN_MAIN,
    GEN_TEST,
    GEN_STRUCT,
    SUR_IF,
    SUR_IF_ELSE,
    SUR_FOR,
    SUR_WHILE,
    SUR_TRY,
    SUR_TRY_FINALLY,
    SUR_WITH,
    parse_enclosing_struct,
    collect_generate_options,
    apply_generate_option,
    collect_surround_options,
    surround_lines,
    collect_refactor_options,
    is_mojo_var_decl_line,
    extract_variable,
    extract_comptime,
    extract_function,
    inline_variable,
    join_lines_range,
    toggle_case_text,
    sort_lines_range,
    toggle_block_comment_range,
)
from src.language.templates import (
    mojo_live_templates,
    live_template_symbols,
    expand_live_template_at,
    expand_postfix_at,
)
from src.compiler.run_config import (
    RunConfig,
    RC_RUN,
    RC_TEST,
    RC_BUILD,
    default_run_configs,
    save_run_configs,
    load_run_configs,
    run_config_command,
    run_single_test_command,
    parse_test_output,
)
from src.workspace.search import search_project_ex, replace_in_project
from src.language.stdlib_db import stdlib_modules, render_stdlib_stub


def fail(msg: String) raises:
    print("[FAIL]", msg)
    raise Error(msg)


def expect(cond: Bool, msg: String) raises:
    if not cond:
        fail(msg)


def test_generate() raises:
    var src = (
        "struct Point(Copyable, Movable):\n"
        "    var x: Int\n"
        "    var y: Float64 = 0.0\n"
    )
    var st = parse_enclosing_struct(src, 2)
    expect(st[0] == "Point", "parse_enclosing_struct should detect Point")
    expect(len(st[3]) == 2, "Point should have 2 fields")
    expect(st[3][0].name == "x" and st[3][0].typ == "Int", "field 0 should be x: Int")
    expect(st[3][1].name == "y" and st[3][1].typ == "Float64", "field 1 should be y: Float64")

    var opts = collect_generate_options(src, 2)
    expect(len(opts) >= 8, "inside struct should offer struct + global generate options")

    var r_init = apply_generate_option(src, 2, GEN_INIT)
    expect(str_find(r_init[0], "def __init__(out self, x: Int, y: Float64):") >= 0, "GEN_INIT sig")
    expect(str_find(r_init[0], "self.x = x") >= 0 and str_find(r_init[0], "self.y = y") >= 0, "GEN_INIT body")

    var r_copy = apply_generate_option(src, 2, GEN_COPYINIT)
    expect(str_find(r_copy[0], "def __init__(out self, *, copy: Self):") >= 0, "GEN_COPYINIT sig")
    expect(str_find(r_copy[0], "copy.x.copy()") >= 0, "GEN_COPYINIT body")

    var r_move = apply_generate_option(src, 2, GEN_MOVEINIT)
    expect(str_find(r_move[0], "def __init__(out self, *, deinit take: Self):") >= 0, "GEN_MOVEINIT sig")
    expect(str_find(r_move[0], "take.x^") >= 0, "GEN_MOVEINIT body")

    var r_wt = apply_generate_option(src, 2, GEN_WRITE_TO)
    expect(str_find(r_wt[0], "def write_to[W: Writer](self, mut writer: W):") >= 0, "GEN_WRITE_TO sig")
    expect(str_find(r_wt[0], "writer.write(\"Point(\"") >= 0, "GEN_WRITE_TO body")

    var r_eq = apply_generate_option(src, 2, GEN_EQ)
    expect(str_find(r_eq[0], "self.x == other.x and self.y == other.y") >= 0, "GEN_EQ body")

    var r_str = apply_generate_option(src, 2, GEN_STR)
    expect(str_find(r_str[0], "def __str__(self) -> String:") >= 0, "GEN_STR sig")

    var r_main = apply_generate_option("# empty", 1, GEN_MAIN)
    expect(str_find(r_main[0], "def main():") >= 0, "GEN_MAIN")
    var r_test = apply_generate_option("# empty", 1, GEN_TEST)
    expect(str_find(r_test[0], "def test_example() raises:") >= 0, "GEN_TEST")
    var r_struct = apply_generate_option("# empty", 1, GEN_STRUCT)
    expect(str_find(r_struct[0], "@fieldwise_init") >= 0, "GEN_STRUCT")
    print("[PASS] Generate (Alt+Insert)")


def test_surround() raises:
    var opts = collect_surround_options()
    expect(len(opts) == 7, "7 Surround With options")
    var src = "def f():\n    var a = 1\n    print(a)\n"
    var s_if = surround_lines(src, 2, 3, SUR_IF)
    expect(str_find(s_if[0], "    if True:\n        var a = 1\n        print(a)") >= 0, "SUR_IF")
    var s_ie = surround_lines(src, 2, 2, SUR_IF_ELSE)
    expect(str_find(s_ie[0], "    else:\n        pass") >= 0, "SUR_IF_ELSE")
    var s_for = surround_lines(src, 2, 2, SUR_FOR)
    expect(str_find(s_for[0], "    for i in range(10):\n        var a = 1") >= 0, "SUR_FOR")
    var s_wh = surround_lines(src, 2, 2, SUR_WHILE)
    expect(str_find(s_wh[0], "    while True:") >= 0, "SUR_WHILE")
    var s_try = surround_lines(src, 2, 3, SUR_TRY)
    expect(str_find(s_try[0], "    try:\n        var a = 1") >= 0 and str_find(s_try[0], "    except e:") >= 0, "SUR_TRY")
    var s_tf = surround_lines(src, 2, 2, SUR_TRY_FINALLY)
    expect(str_find(s_tf[0], "    finally:\n        pass") >= 0, "SUR_TRY_FINALLY")
    var s_with = surround_lines(src, 2, 2, SUR_WITH)
    expect(str_find(s_with[0], "    with ctx:") >= 0, "SUR_WITH")
    print("[PASS] Surround With (Ctrl+Alt+T)")


def test_refactor_and_text_utils() raises:
    var opts_all = collect_refactor_options(True, True)
    expect(len(opts_all) == 5, "all 5 refactor options when selection + var decl")
    var src = "def calc(a: Int, b: Int) -> Int:\n    var total = a + b * 2\n    return total\n"
    expect(is_mojo_var_decl_line(src, 2), "line 2 is var decl")
    expect(not is_mojo_var_decl_line(src, 3), "line 3 is not var decl")

    # Extract Variable on `b * 2`
    var es = str_find(src, "b * 2")
    var ev = extract_variable(src, es, es + 5, "scaled")
    expect(str_find(ev[0], "    var scaled = b * 2\n    var total = a + scaled") >= 0, "extract_variable")

    # Extract Comptime on `b * 2`
    var ec = extract_comptime(src, es, es + 5, "FACTOR")
    expect(str_find(ec[0], "comptime FACTOR = b * 2") >= 0, "extract_comptime")

    # Extract Function on line 2 (`    var total = a + b * 2`)
    var fs = str_find(src, "    var total")
    var fe = str_find(src, "\n    return")
    var ef = extract_function(src, fs, fe, "compute_total")
    expect(str_find(ef[0], "def compute_total(") >= 0, "extract_function defines helper")
    expect(str_find(ef[0], "compute_total(") >= 0, "extract_function inserts call")

    # Inline Variable on `var total = a + b * 2` (compound expression gets precedence parens)
    var iv = inline_variable(src, 2)
    expect(iv[1] == 1, "inline_variable replaces 1 usage")
    expect(str_find(iv[0], "return (a + b * 2)") >= 0, "inline_variable substitutes rhs with safe parens")
    expect(str_find(iv[0], "var total") < 0, "inline_variable removes decl")

    # Text transforms
    var jl = join_lines_range("    hello\n    world\n    next", 1, 2)
    expect(starts_with(jl, "    hello world\n"), "join_lines_range")
    expect(toggle_case_text("hello_world") == "HELLO_WORLD", "toggle_case lower->upper")
    expect(toggle_case_text("HELLO") == "hello", "toggle_case upper->lower")
    var sl = sort_lines_range("c\na\nb", 1, 3, False, False)
    expect(sl == "a\nb\nc", "sort_lines_range")
    var bc = toggle_block_comment_range("    x = 1\n    y = 2", 1, 2, False)
    expect(str_find(bc, "# ") >= 0, "toggle_block_comment mojo add")
    var bc2 = toggle_block_comment_range(bc, 1, 2, False)
    expect(bc2 == "    x = 1\n    y = 2", "toggle_block_comment mojo remove")
    var cbc = toggle_block_comment_range("int x = 1;\nint y = 2;", 1, 2, True)
    expect(starts_with(cbc, "/*") and str_find(cbc, "*/") >= 0, "toggle_block_comment C add")
    var cbc2 = toggle_block_comment_range(cbc, 1, 2, True)
    expect(cbc2 == "int x = 1;\nint y = 2;", "toggle_block_comment C remove")
    print("[PASS] Refactoring & Editor Text Utilities")


def test_templates_and_postfix() raises:
    var all_t = mojo_live_templates()
    expect(len(all_t) >= 12, "at least 12 Mojo Live Templates")
    var syms = live_template_symbols("fo")
    expect(len(syms) >= 2, "live_template_symbols('fo') matches for/fori")

    var e_main = expand_live_template_at("main", 4)
    expect(e_main[0] and str_find(e_main[1], "def main():") >= 0, "expand main template")
    var e_ind = expand_live_template_at("def f():\n    fori", 17)
    expect(e_ind[0] and str_find(e_ind[1], "    for i in range(10):\n        pass") >= 0, "expand indented fori template")

    # Postfix completions
    var p_pr = expand_postfix_at("    result.print", 16)
    expect(p_pr[0] and p_pr[1] == "    print(result)", "postfix .print")
    var p_not = expand_postfix_at("    ready.not", 13)
    expect(p_not[0] and p_not[1] == "    not ready", "postfix .not")
    var p_if = expand_postfix_at("    ok.if", 9)
    expect(p_if[0] and p_if[1] == "    if ok:\n        ", "postfix .if")
    var p_for = expand_postfix_at("    items.for", 13)
    expect(p_for[0] and str_find(p_for[1], "    for item in items:") >= 0, "postfix .for")
    var p_ret = expand_postfix_at("    val.ret", 11)
    expect(p_ret[0] and p_ret[1] == "    return val", "postfix .ret")
    var p_var = expand_postfix_at("    compute().var", 17)
    expect(p_var[0] and p_var[1] == "    var value = compute()", "postfix .var")
    var p_len = expand_postfix_at("    arr.len", 11)
    expect(p_len[0] and p_len[1] == "    len(arr)", "postfix .len")
    var p_str = expand_postfix_at("    num.str", 11)
    expect(p_str[0] and p_str[1] == "    String(num)", "postfix .str")
    print("[PASS] Live Templates & Smart Postfix Completion")


def test_run_configs_and_tests() raises:
    var defs = default_run_configs()
    expect(len(defs) == 3, "3 default run configs")

    var fake_root = join(host.fs_config_dir(), "_test_parity_rc")
    var cfgs = List[RunConfig]()
    cfgs.append(RunConfig("Fast Bench", RC_RUN, "bench.mojo", "--iters 100", "", True))
    cfgs.append(RunConfig("Unit Suite", RC_TEST, "tests\\t.mojo", "", "", False))
    cfgs.append(RunConfig("Release Exe", RC_BUILD, "app.mojo", "", "", True))
    save_run_configs(fake_root, cfgs)
    var loaded = load_run_configs(fake_root)
    expect(len(loaded) == 3, "loaded 3 persisted run configs")
    expect(loaded[0].name == "Fast Bench" and loaded[0].release and loaded[0].args == "--iters 100", "config 0 roundtrip")
    expect(loaded[1].kind == RC_TEST and loaded[1].script_path == "tests\\t.mojo", "config 1 roundtrip")
    expect(loaded[2].kind == RC_BUILD and loaded[2].release, "config 2 roundtrip")

    var cmd_run = run_config_command("mojo.cmd", loaded[0], "main.mojo")
    expect(str_find(cmd_run, "run -O3") >= 0 and str_find(cmd_run, "--iters 100") >= 0, "run_config_command RUN")
    var cmd_test = run_config_command("mojo.cmd", loaded[1], "main.mojo")
    expect(str_find(cmd_test, " run ") >= 0 and str_find(cmd_test, "t.mojo") >= 0, "run_config_command TEST")
    var cmd_single = run_single_test_command("mojo.cmd", "t.mojo", "test_add")
    expect(str_find(cmd_single, "--only") > str_find(cmd_single, "t.mojo") and str_find(cmd_single, "test_add") >= 0, "run_single_test_command")

    var parsed = parse_test_output("[PASS] test_alpha\n[FAIL] test_beta\nPASS test_gamma\n")
    expect(parsed.passed == 2 and parsed.failed == 1 and len(parsed.cases) == 3, "parse_test_output")
    print("[PASS] Run/Test Configurations & Test Output Parser")


def test_ansi_search_stdlib() raises:
    # ANSI SGR parser
    var esc = chr(27)
    var raw = "old\n" + esc + "[2J" + esc + "[32mOK" + esc + "[0m " + esc + "[1;31mERR" + esc + "[0m"
    var cleaned = clean_ansi_keep_sgr(raw)
    expect(str_find(cleaned, "old") < 0, "CSI 2J clears prior text")
    expect(str_find(cleaned, esc + "[32m") >= 0, "SGR color codes preserved")
    var spans = parse_ansi_line(cleaned)
    expect(len(spans) >= 3, "parse_ansi_line splits into colored spans")
    expect(spans[0].text == "OK" and spans[0].fg == 2 and not spans[0].bold, "green non-bold span")
    expect(spans[2].text == "ERR" and spans[2].fg == 1 and spans[2].bold, "bold red span")
    expect(ansi_palette_color(2, True, 0xFFFFFFFF) != ansi_palette_color(2, False, 0xFF000000), "dark vs light ANSI palettes")

    # search_project_ex & replace_in_project in temp sandbox
    var tmp_dir = join(host.fs_config_dir(), "_test_parity_fif")
    _ = host.fs_mkdirs(tmp_dir)
    var f1 = join(tmp_dir, "alpha.mojo")
    var f2 = join(tmp_dir, "notes.txt")
    _ = host.fs_write(f1, "var foo = 1\nvar foobar = 2\nprint(foo)\n")
    _ = host.fs_write(f2, "foo in text file\n")
    var m_whole = search_project_ex(tmp_dir, "foo", True, True, "*.mojo")
    expect(len(m_whole) == 2, "whole-word *.mojo search skips foobar and notes.txt")
    var rep = replace_in_project(tmp_dir, "foo", "baz", True, True, "*.mojo")
    expect(rep[0] == 2 and rep[1] == 1, "replace_in_project replaces 2 occurrences in 1 file")
    var after = host.fs_read(f1)
    expect(str_find(after, "var baz = 1") >= 0 and str_find(after, "var foobar = 2") >= 0, "foobar untouched by whole-word replace")
    var notes_after = host.fs_read(f2)
    expect(str_find(notes_after, "foo in text file") >= 0, "notes.txt untouched by *.mojo mask")
    _ = host.fs_remove_dir(tmp_dir)

    # External Libraries stdlib stub
    var mods = stdlib_modules()
    expect(len(mods) >= 5, "stdlib_modules returns modules")
    var stub = render_stdlib_stub("std.collections")
    expect(str_find(stub, "Mojo 1.4 Standard Library") >= 0 and str_find(stub, "std.collections") >= 0 and str_find(stub, "List") >= 0, "render_stdlib_stub")
    print("[PASS] ANSI Terminal, Project Find/Replace, External Libraries")


def test_find_history() raises:
    expect(missing_group("(a)(b)", "$2$1$0") == 0, "valid captures")
    expect(missing_group("[(]\\((abc)", "$2") == 2, "escaped and class parentheses")
    expect(missing_group("abc", "$$1 \\$2 $0") == 0, "escaped dollars")
    expect(missing_group("abc", "\\1") == 1, "backslash group")
    var history = FindHistory()
    expect(history.browse("draft", True) == "draft", "empty history preserves text")
    history.remember("имя")
    history.remember("value")
    history.remember("имя")
    expect(len(history.items) == 2, "no duplicate searches")
    expect(history.browse("draft", True) == "имя", "most recent query")
    expect(history.browse("имя", True) == "value", "older query")
    expect(history.browse("value", False) == "имя", "newer query")
    expect(history.browse("имя", False) == "draft", "restore draft")
    for i in range(40):
        history.remember(String(i))
    expect(len(history.items) == 30 and history.items[29] == "10", "bounded history")
    expect(history.browse("", True) == "39", "browse from empty field")
    expect(history.browse("edit", True) == "39", "edit resets history position")
    expect(history.browse("39", False) == "edit", "restore edited value")


def main() raises:
    test_find_history()
    test_generate()
    test_surround()
    test_refactor_and_text_utils()
    test_templates_and_postfix()
    test_run_configs_and_tests()
    test_ansi_search_stdlib()
    print("=== ALL PYCHARM PARITY TESTS PASSED ===")
