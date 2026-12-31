"""PyCharm-style Mojo Live Templates (Tab expansion) & Smart Postfix Completion (.print, .if, .for, .not, .ret, .var)."""

from std.collections import List
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr, spaces
from src.language.index import Symbol, SYM_ALIAS


@fieldwise_init
struct LiveTemplate(Movable, Copyable, ImplicitlyCopyable):
    var abbr: String
    var desc: String
    var body: String
    var caret_back: Int   # bytes back from end of expanded body to place caret


def mojo_live_templates() -> List[LiveTemplate]:
    """Built-in PyCharm-style Live Templates tailored for Mojo 1.4."""
    var out = List[LiveTemplate]()
    out.append(LiveTemplate("main", "Mojo main() entry point", "def main():\n    pass", 4))
    out.append(LiveTemplate("fori", "Indexed for-range loop", "for i in range(10):\n    pass", 4))
    out.append(LiveTemplate("for", "For-each iteration loop", "for item in items:\n    pass", 4))
    out.append(LiveTemplate("def", "Mojo function definition", "def func() -> None:\n    pass", 4))
    out.append(LiveTemplate("defr", "Raising Mojo function", "def func() raises -> None:\n    pass", 4))
    out.append(LiveTemplate("struct", "Mojo @fieldwise_init struct", "@fieldwise_init\nstruct Name(Copyable, Movable):\n    var value: Int", 0))
    out.append(LiveTemplate("trait", "Mojo trait definition", "trait MyTrait:\n    def apply(self) -> None:\n        ...", 0))
    out.append(LiveTemplate("test", "Mojo unit test function", "def test_case() raises:\n    pass", 4))
    out.append(LiveTemplate("try", "Try / except error block", "try:\n    pass\nexcept e:\n    print(e)", 26))
    out.append(LiveTemplate("bench", "High-resolution perf_counter_ns timer", "var t0 = perf_counter_ns()\n# work\nvar elapsed_ms = Float64(perf_counter_ns() - t0) / 1_000_000.0\nprint(\"elapsed ms =\", elapsed_ms)", 0))
    out.append(LiveTemplate("simd", "Mojo SIMD vector declaration", "var vec = SIMD[DType.float64, 4](0.0)", 1))
    out.append(LiveTemplate("with", "Context manager block", "with ctx:\n    pass", 4))
    return out^


def live_template_symbols(prefix: String) -> List[Symbol]:
    """Return matching Live Templates as completion Symbol items."""
    var out = List[Symbol]()
    var pref = prefix.lower()
    var tpls = mojo_live_templates()
    for i in range(len(tpls)):
        var tp = tpls[i].copy()
        if pref.byte_length() == 0 or starts_with(tp.abbr.lower(), pref):
            out.append(Symbol(tp.abbr, SYM_ALIAS, "Live Template", 0, tp.abbr + "  [Template]", tp.desc + "\n\n" + tp.body, 0))
    return out^


def find_live_template(abbr: String) -> LiveTemplate:
    var tpls = mojo_live_templates()
    for i in range(len(tpls)):
        if tpls[i].abbr == abbr:
            return tpls[i].copy()
    return LiveTemplate("", "", "", 0)


def _is_id(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _indent_count(line: String) -> Int:
    var col = 0
    var p = line.unsafe_ptr()
    for i in range(line.byte_length()):
        var c = Int(p[unsafe_offset=i])
        if c == 32:
            col += 1
        elif c == 9:
            col += 4
        else:
            break
    return col


def _reindent_body(body: String, pad: String) -> String:
    var lines = split_lines(body)
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n" + pad
        out += trim_cr(lines[i])
    return out^


def expand_live_template_at(text: String, caret_pos: Int) -> Tuple[Bool, String, Int]:
    """If caret is right after a standalone Live Template abbreviation on its line, expand it."""
    var n = text.byte_length()
    if caret_pos <= 0 or caret_pos > n:
        return (False, text, caret_pos)
    var p = text.unsafe_ptr()
    # Find start of current line
    var line_s = caret_pos
    while line_s > 0 and Int(p[unsafe_offset=line_s - 1]) != 10:
        line_s -= 1
    var before_caret = substr(text, line_s, caret_pos)
    var abbr = str_strip(before_caret)
    if abbr.byte_length() == 0:
        return (False, text, caret_pos)
    # Only expand when abbreviation is the ONLY token before caret on this line
    var tpl = find_live_template(abbr)
    if tpl.abbr.byte_length() == 0:
        return (False, text, caret_pos)
    var pad = spaces(_indent_count(before_caret))
    var expanded = pad + _reindent_body(tpl.body, pad)
    var out = substr(text, 0, line_s) + expanded + substr(text, caret_pos, n)
    var new_caret = line_s + max(0, expanded.byte_length() - tpl.caret_back)
    return (True, out^, new_caret)


def expand_postfix_at(text: String, caret_pos: Int) -> Tuple[Bool, String, Int]:
    """PyCharm Smart Postfix Completion: `<expr>.print`, `.not`, `.if`, `.for`, `.ret`, `.var`, `.len`, `.str`."""
    var n = text.byte_length()
    if caret_pos <= 2 or caret_pos > n:
        return (False, text, caret_pos)
    var p = text.unsafe_ptr()
    # Extract identifier right before caret (the postfix keyword)
    var kw_s = caret_pos
    while kw_s > 0 and _is_id(Int(p[unsafe_offset=kw_s - 1])):
        kw_s -= 1
    if kw_s == caret_pos or kw_s <= 1 or Int(p[unsafe_offset=kw_s - 1]) != 46:
        return (False, text, caret_pos)
    var kw = substr(text, kw_s, caret_pos)
    var valid = (
        kw == "print" or kw == "not" or kw == "if" or kw == "for"
        or kw == "ret" or kw == "var" or kw == "len" or kw == "str"
    )
    if not valid:
        return (False, text, caret_pos)

    # Extract target expression before '.' on the same line
    var dot = kw_s - 1
    var line_s = dot
    while line_s > 0 and Int(p[unsafe_offset=line_s - 1]) != 10:
        line_s -= 1
    var pad = spaces(_indent_count(substr(text, line_s, dot)))
    var expr_s = line_s + pad.byte_length()
    var full_prefix = str_strip(substr(text, expr_s, dot))
    if full_prefix.byte_length() == 0:
        return (False, text, caret_pos)

    # For expression-level postfixes (.not, .len, .str), allow inside larger statement (e.g. `return x.str`)
    var is_stmt_postfix = kw == "print" or kw == "if" or kw == "for" or kw == "ret" or kw == "var"
    var target_s = expr_s
    var expr = full_prefix
    if not is_stmt_postfix:
        # Walk back over single balanced expression token right before '.'
        var scan = dot - 1
        var depth = 0
        while scan >= expr_s:
            var c = Int(p[unsafe_offset=scan])
            if c == 41 or c == 93:
                depth += 1
            elif c == 40 or c == 91:
                if depth == 0:
                    break
                depth -= 1
            elif depth == 0 and (c == 32 or c == 9 or c == 44 or c == 61 or c == 58):
                break
            scan -= 1
        target_s = scan + 1
        expr = str_strip(substr(text, target_s, dot))
        if expr.byte_length() == 0:
            return (False, text, caret_pos)

    var rep = String()
    var caret_back = 0
    if kw == "print":
        rep = "print(" + expr + ")"
    elif kw == "not":
        rep = "not " + expr
    elif kw == "if":
        rep = "if " + expr + ":\n" + pad + "    "
    elif kw == "for":
        rep = "for item in " + expr + ":\n" + pad + "    "
    elif kw == "ret":
        rep = "return " + expr
    elif kw == "var":
        rep = "var value = " + expr
    elif kw == "len":
        rep = "len(" + expr + ")"
    elif kw == "str":
        rep = "String(" + expr + ")"

    var out = substr(text, 0, target_s) + rep + substr(text, caret_pos, n)
    var new_caret = target_s + max(0, rep.byte_length() - caret_back)
    return (True, out^, new_caret)
