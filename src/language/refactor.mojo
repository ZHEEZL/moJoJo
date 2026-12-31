"""PyCharm-grade Mojo Refactoring, Code Generation (Alt+Insert), Surround With (Ctrl+Alt+T), and Editor Text Transforms."""

from std.collections import List
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, str_find_from, trim_cr, spaces

# --- Generate... (Alt+Insert) option IDs ------------------------------------
comptime GEN_INIT = 1
comptime GEN_COPYINIT = 2
comptime GEN_MOVEINIT = 3
comptime GEN_WRITE_TO = 4
comptime GEN_EQ = 5
comptime GEN_STR = 6
comptime GEN_MAIN = 10
comptime GEN_TEST = 11
comptime GEN_STRUCT = 12

# --- Surround With... (Ctrl+Alt+T) option IDs -------------------------------
comptime SUR_IF = 1
comptime SUR_IF_ELSE = 2
comptime SUR_FOR = 3
comptime SUR_WHILE = 4
comptime SUR_TRY = 5
comptime SUR_TRY_FINALLY = 6
comptime SUR_WITH = 7

# --- Refactor This... (Ctrl+Alt+Shift+T) option IDs -------------------------
comptime REF_RENAME = 1
comptime REF_EXTRACT_VAR = 2
comptime REF_EXTRACT_COMPTIME = 3
comptime REF_EXTRACT_FUNC = 4
comptime REF_INLINE_VAR = 5


@fieldwise_init
struct StructField(Movable, Copyable, ImplicitlyCopyable):
    var name: String
    var typ: String


@fieldwise_init
struct GenerateOption(Movable, Copyable, ImplicitlyCopyable):
    var id: Int
    var title: String
    var subtitle: String


@fieldwise_init
struct SurroundOption(Movable, Copyable, ImplicitlyCopyable):
    var id: Int
    var key: String
    var title: String
    var subtitle: String


@fieldwise_init
struct RefactorOption(Movable, Copyable, ImplicitlyCopyable):
    var id: Int
    var title: String
    var shortcut: String
    var subtitle: String


def _is_ident(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _indent_of(line: String) -> Int:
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


def _join(lines: List[String]) -> String:
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    return out^


def _line_offset(text: String, line0: Int) -> Int:
    var pos = 0
    var cur = 0
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    while pos < n and cur < line0:
        if Int(p[unsafe_offset=pos]) == 10:
            cur += 1
        pos += 1
    return pos


def _line_of_offset(text: String, offset: Int) -> Int:
    var ln = 0
    var lim = min(max(0, offset), text.byte_length())
    var p = text.unsafe_ptr()
    for i in range(lim):
        if Int(p[unsafe_offset=i]) == 10:
            ln += 1
    return ln


def _strip_comment(line: String) -> String:
    var n = line.byte_length()
    var p = line.unsafe_ptr()
    var in_dq = False
    var in_sq = False
    for i in range(n):
        var c = Int(p[unsafe_offset=i])
        if not in_sq and c == 34 and (i == 0 or Int(p[unsafe_offset=i - 1]) != 92):
            in_dq = not in_dq
        elif not in_dq and c == 39 and (i == 0 or Int(p[unsafe_offset=i - 1]) != 92):
            in_sq = not in_sq
        elif not in_dq and not in_sq and c == 35:
            return str_strip(substr(line, 0, i))
    return str_strip(line)


# ---------------------------------------------------------------------------
# 1. Enclosing Mojo Struct Parser & Code Generation (Alt+Insert)
# ---------------------------------------------------------------------------

def parse_enclosing_struct(
    text: String, line1: Int
) -> Tuple[String, Int, Int, List[StructField]]:
    """Find the Mojo `struct` enclosing 1-based `line1`.
    Returns `(struct_name, header_line0, insert_line0, fields)`.
    Empty struct_name means caret is not inside a struct.
    """
    var fields = List[StructField]()
    var lines = split_lines(text)
    var n = len(lines)
    if line1 < 1 or line1 > n:
        return ("", -1, -1, fields^)
    var idx0 = line1 - 1

    # Walk upward to find a `struct Name...:` header that encloses idx0.
    var hdr = -1
    var hdr_ind = -1
    var k = idx0
    while k >= 0:
        var raw = trim_cr(lines[k])
        var t = str_strip(raw)
        if t.byte_length() == 0 or starts_with(t, "#"):
            k -= 1
            continue
        var ind = _indent_of(raw)
        if starts_with(t, "struct "):
            # Either caret is on the struct line itself, or deeper/inside its body
            if k == idx0 or ind < _indent_of(trim_cr(lines[idx0])) or str_strip(trim_cr(lines[idx0])).byte_length() == 0:
                hdr = k
                hdr_ind = ind
                break
        if ind == 0 and (starts_with(t, "def ") or starts_with(t, "fn ") or starts_with(t, "trait ")):
            break
        k -= 1

    if hdr < 0:
        return ("", -1, -1, fields^)

    # Verify caret isn't past the end of the struct body
    var body_end = hdr
    var j = hdr + 1
    while j < n:
        var raw = trim_cr(lines[j])
        var t = str_strip(raw)
        if t.byte_length() == 0 or starts_with(t, "#"):
            j += 1
            continue
        var ind = _indent_of(raw)
        if ind <= hdr_ind:
            break
        body_end = j
        j += 1
    if idx0 > body_end + 1:
        return ("", -1, -1, fields^)

    # Extract struct name
    var ht = str_strip(trim_cr(lines[hdr]))
    var rest = str_strip(substr(ht, 7, ht.byte_length()))
    var ne = 0
    while ne < rest.byte_length() and _is_ident(Int(rest.unsafe_ptr()[unsafe_offset=ne])):
        ne += 1
    var sname = substr(rest, 0, ne)
    if sname.byte_length() == 0:
        return ("", -1, -1, fields^)

    # Parse direct `var name: Type` fields inside struct body (at hdr_ind + 4 or first body indent)
    var field_ind = -1
    var last_field_line = hdr
    for m in range(hdr + 1, body_end + 1):
        var raw = trim_cr(lines[m])
        var t = _strip_comment(raw)
        if t.byte_length() == 0:
            continue
        var ind = _indent_of(raw)
        if field_ind < 0:
            field_ind = ind
        if ind != field_ind:
            continue
        if starts_with(t, "var "):
            var after_var = str_strip(substr(t, 4, t.byte_length()))
            var col = str_find(after_var, ":")
            if col > 0:
                var fname = str_strip(substr(after_var, 0, col))
                var ftype = str_strip(substr(after_var, col + 1, after_var.byte_length()))
                var eq = str_find(ftype, "=")
                if eq >= 0:
                    ftype = str_strip(substr(ftype, 0, eq))
                if fname.byte_length() > 0 and ftype.byte_length() > 0:
                    fields.append(StructField(fname, ftype))
                    last_field_line = m

    var ins = max(idx0, last_field_line)
    if ins > body_end:
        ins = body_end
    return (sname, hdr, ins, fields^)


def _struct_has_method(lines: List[String], hdr: Int, method_name: String) -> Bool:
    var hdr_ind = _indent_of(trim_cr(lines[hdr]))
    var n = len(lines)
    for k in range(hdr + 1, n):
        var raw = trim_cr(lines[k])
        var t = str_strip(raw)
        if t.byte_length() == 0 or starts_with(t, "#"):
            continue
        if _indent_of(raw) <= hdr_ind:
            break
        if starts_with(t, "def " + method_name + "(") or starts_with(t, "def " + method_name + "[") or starts_with(t, "fn " + method_name + "("):
            return True
    return False


def collect_generate_options(text: String, line1: Int) -> List[GenerateOption]:
    """Collect PyCharm Alt+Insert Generate... options for the caret position."""
    var out = List[GenerateOption]()
    var lines = split_lines(text)
    var st = parse_enclosing_struct(text, line1)
    var sname = st[0]
    var hdr = st[1]
    var fields = st[3].copy()

    if sname.byte_length() > 0 and hdr >= 0:
        if not _struct_has_method(lines, hdr, "__init__"):
            out.append(GenerateOption(GEN_INIT, "Constructor (__init__)", "Generate def __init__(out self, ...) from struct fields"))
        out.append(GenerateOption(GEN_COPYINIT, "Copy Constructor (copy: Self)", "Generate Mojo 1.4 def __init__(out self, *, copy: Self)"))
        out.append(GenerateOption(GEN_MOVEINIT, "Move Constructor (deinit take: Self)", "Generate Mojo 1.4 def __init__(out self, *, deinit take: Self)"))
        if not _struct_has_method(lines, hdr, "write_to"):
            out.append(GenerateOption(GEN_WRITE_TO, "Writable (write_to)", "Generate def write_to[W: Writer] formatting all fields"))
        if not _struct_has_method(lines, hdr, "__eq__"):
            out.append(GenerateOption(GEN_EQ, "Equality (__eq__)", "Generate def __eq__(self, other: Self) -> Bool"))
        if not _struct_has_method(lines, hdr, "__str__"):
            out.append(GenerateOption(GEN_STR, "String Representation (__str__)", "Generate def __str__(self) -> String"))

    out.append(GenerateOption(GEN_STRUCT, "New Struct (@fieldwise_init)", "Insert @fieldwise_init struct with Copyable, Movable traits"))
    out.append(GenerateOption(GEN_TEST, "Unit Test Function (def test_*)", "Insert a Mojo test function for TestSuite"))
    out.append(GenerateOption(GEN_MAIN, "Entry Point (def main)", "Insert def main(): entry point"))
    return out^


def apply_generate_option(text: String, line1: Int, opt_id: Int) -> Tuple[String, Int]:
    """Generate Mojo code for `opt_id` and return `(new_text, target_line1)`."""
    var lines = split_lines(text)
    if len(lines) == 0:
        lines.append("")
    var st = parse_enclosing_struct(text, line1)
    var sname = st[0]
    var hdr = st[1]
    var ins = st[2]
    var fields = st[3].copy()

    var block = String()
    var ins_after = max(0, min(line1 - 1, len(lines) - 1))

    if opt_id >= GEN_INIT and opt_id <= GEN_STR and sname.byte_length() > 0 and hdr >= 0:
        var pad = spaces(_indent_of(trim_cr(lines[hdr])) + 4)
        var pad2 = pad + "    "
        ins_after = ins
        if opt_id == GEN_INIT:
            var sig = pad + "def __init__(out self"
            for i in range(len(fields)):
                sig += ", " + fields[i].name + ": " + fields[i].typ
            sig += "):"
            block = "\n" + sig
            if len(fields) == 0:
                block += "\n" + pad2 + "pass"
            else:
                for i in range(len(fields)):
                    block += "\n" + pad2 + "self." + fields[i].name + " = " + fields[i].name
        elif opt_id == GEN_COPYINIT:
            block = "\n" + pad + "def __init__(out self, *, copy: Self):"
            if len(fields) == 0:
                block += "\n" + pad2 + "pass"
            else:
                for i in range(len(fields)):
                    block += "\n" + pad2 + "self." + fields[i].name + " = copy." + fields[i].name + ".copy()"
        elif opt_id == GEN_MOVEINIT:
            block = "\n" + pad + "def __init__(out self, *, deinit take: Self):"
            if len(fields) == 0:
                block += "\n" + pad2 + "pass"
            else:
                for i in range(len(fields)):
                    block += "\n" + pad2 + "self." + fields[i].name + " = take." + fields[i].name + "^"
        elif opt_id == GEN_WRITE_TO:
            block = "\n" + pad + "def write_to[W: Writer](self, mut writer: W):"
            block += "\n" + pad2 + "writer.write(\"" + sname + "(\""
            for i in range(len(fields)):
                var sep = ", " if i > 0 else ""
                block += ", \"" + sep + fields[i].name + "=\", self." + fields[i].name
            block += ", \")\")"
        elif opt_id == GEN_EQ:
            block = "\n" + pad + "def __eq__(self, other: Self) -> Bool:"
            if len(fields) == 0:
                block += "\n" + pad2 + "return True"
            else:
                var expr = String()
                for i in range(len(fields)):
                    if i > 0:
                        expr += " and "
                    expr += "self." + fields[i].name + " == other." + fields[i].name
                block += "\n" + pad2 + "return " + expr
        elif opt_id == GEN_STR:
            block = "\n" + pad + "def __str__(self) -> String:"
            if len(fields) == 0:
                block += "\n" + pad2 + "return \"" + sname + "()\""
            else:
                var expr = "\"" + sname + "(\""
                for i in range(len(fields)):
                    var sep = ", " if i > 0 else ""
                    expr += " + \"" + sep + fields[i].name + "=\" + String(self." + fields[i].name + ")"
                expr += " + \")\""
                block += "\n" + pad2 + "return " + expr
    elif opt_id == GEN_STRUCT:
        block = (
            "\n@fieldwise_init\n"
            "struct NewStruct(Copyable, Movable):\n"
            "    var value: Int"
        )
    elif opt_id == GEN_TEST:
        block = (
            "\ndef test_example() raises:\n"
            "    var result = 1 + 1\n"
            "    if result != 2:\n"
            "        raise Error(\"assertion failed\")"
        )
    elif opt_id == GEN_MAIN:
        block = (
            "\ndef main():\n"
            "    print(\"Hello from Mojo!\")"
        )
    else:
        return (text, line1)

    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
        if i == ins_after:
            out += "\n" + block
    return (out^, ins_after + 3)


# ---------------------------------------------------------------------------
# 2. Surround With... (Ctrl+Alt+T)
# ---------------------------------------------------------------------------

def collect_surround_options() -> List[SurroundOption]:
    var out = List[SurroundOption]()
    out.append(SurroundOption(SUR_IF, "1", "if ...:", "Wrap selection in conditional if block"))
    out.append(SurroundOption(SUR_IF_ELSE, "2", "if ...: / else:", "Wrap selection in if / else branches"))
    out.append(SurroundOption(SUR_FOR, "3", "for i in range(...):", "Wrap selection in counted for loop"))
    out.append(SurroundOption(SUR_WHILE, "4", "while ...:", "Wrap selection in while loop"))
    out.append(SurroundOption(SUR_TRY, "5", "try: / except e:", "Wrap selection in error handling block"))
    out.append(SurroundOption(SUR_TRY_FINALLY, "6", "try: / except / finally:", "Wrap selection in try / except / finally block"))
    out.append(SurroundOption(SUR_WITH, "7", "with ...:", "Wrap selection in context manager block"))
    return out^


def surround_lines(text: String, start_line1: Int, end_line1: Int, opt_id: Int) -> Tuple[String, Int]:
    """Surround 1-based inclusive line range `[start_line1, end_line1]` with control structure."""
    var lines = split_lines(text)
    var n = len(lines)
    if n == 0:
        return (text, 1)
    var s = max(0, min(start_line1 - 1, n - 1))
    var e = max(s, min(end_line1 - 1, n - 1))

    # Find minimum non-empty indentation in [s, e]
    var base_ind = -1
    for i in range(s, e + 1):
        var r = trim_cr(lines[i])
        if str_strip(r).byte_length() > 0:
            var ind = _indent_of(r)
            if base_ind < 0 or ind < base_ind:
                base_ind = ind
    if base_ind < 0:
        base_ind = 0
    var pad = spaces(base_ind)

    var body = String()
    for i in range(s, e + 1):
        if i > s:
            body += "\n"
        var r = trim_cr(lines[i])
        if str_strip(r).byte_length() == 0:
            body += ""
        else:
            body += "    " + r

    var wrapped = String()
    if opt_id == SUR_IF:
        wrapped = pad + "if True:\n" + body
    elif opt_id == SUR_IF_ELSE:
        wrapped = pad + "if True:\n" + body + "\n" + pad + "else:\n" + pad + "    pass"
    elif opt_id == SUR_FOR:
        wrapped = pad + "for i in range(10):\n" + body
    elif opt_id == SUR_WHILE:
        wrapped = pad + "while True:\n" + body
    elif opt_id == SUR_TRY:
        wrapped = pad + "try:\n" + body + "\n" + pad + "except e:\n" + pad + "    print(e)"
    elif opt_id == SUR_TRY_FINALLY:
        wrapped = pad + "try:\n" + body + "\n" + pad + "except e:\n" + pad + "    print(e)\n" + pad + "finally:\n" + pad + "    pass"
    elif opt_id == SUR_WITH:
        wrapped = pad + "with ctx:\n" + body
    else:
        return (text, start_line1)

    var out = String()
    for i in range(s):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    if s > 0:
        out += "\n"
    out += wrapped
    for i in range(e + 1, n):
        out += "\n" + trim_cr(lines[i])
    return (out^, s + 1)


# ---------------------------------------------------------------------------
# 3. Refactoring Engine (Extract Variable / Comptime / Function, Inline Var)
# ---------------------------------------------------------------------------

def collect_refactor_options(has_selection: Bool, on_var_decl: Bool) -> List[RefactorOption]:
    var out = List[RefactorOption]()
    out.append(RefactorOption(REF_RENAME, "Rename...", "Shift+F6", "Rename symbol safely across all .mojo project files"))
    if has_selection:
        out.append(RefactorOption(REF_EXTRACT_VAR, "Extract Variable...", "Ctrl+Alt+V", "Introduce local var for selected expression"))
        out.append(RefactorOption(REF_EXTRACT_COMPTIME, "Extract Constant (comptime)...", "Ctrl+Alt+C", "Introduce compile-time constant for selected expression"))
        out.append(RefactorOption(REF_EXTRACT_FUNC, "Extract Function...", "Ctrl+Alt+M", "Move selected code into a new Mojo function"))
    if on_var_decl:
        out.append(RefactorOption(REF_INLINE_VAR, "Inline Variable", "Ctrl+Alt+N", "Replace usages of local variable with its initializer"))
    return out^


def is_mojo_var_decl_line(text: String, line1: Int) -> Bool:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return False
    var t = _strip_comment(trim_cr(lines[line1 - 1]))
    return starts_with(t, "var ") and str_find(t, "=") > 4


def extract_variable(text: String, sel_start: Int, sel_end: Int, var_name: String) -> Tuple[String, Int]:
    """Extract selected expression `[sel_start, sel_end)` into `var <var_name> = <expr>` on line above."""
    var n = text.byte_length()
    var s = max(0, min(sel_start, n))
    var e = max(s, min(sel_end, n))
    var expr = str_strip(substr(text, s, e))
    var name = str_strip(var_name)
    if expr.byte_length() == 0 or name.byte_length() == 0 or str_find(expr, "\n") >= 0:
        return (text, s)
    var ln0 = _line_of_offset(text, s)
    var line_start = _line_offset(text, ln0)
    # Determine indentation of line ln0
    var lines = split_lines(text)
    var pad = spaces(_indent_of(trim_cr(lines[ln0]))) if ln0 < len(lines) else ""
    var decl = pad + "var " + name + " = " + expr + "\n"
    var before = substr(text, 0, line_start)
    var mid_pre = substr(text, line_start, s)
    var after = substr(text, e, n)
    var out = before + decl + mid_pre + name + after
    var new_caret = line_start + decl.byte_length() + (s - line_start) + name.byte_length()
    return (out^, new_caret)


def extract_comptime(text: String, sel_start: Int, sel_end: Int, const_name: String) -> Tuple[String, Int]:
    """Extract selected expression `[sel_start, sel_end)` into top-level `comptime <NAME> = <expr>`."""
    var n = text.byte_length()
    var s = max(0, min(sel_start, n))
    var e = max(s, min(sel_end, n))
    var expr = str_strip(substr(text, s, e))
    var name = str_strip(const_name)
    if expr.byte_length() == 0 or name.byte_length() == 0 or str_find(expr, "\n") >= 0:
        return (text, s)

    # Replace selection first
    var replaced = substr(text, 0, s) + name + substr(text, e, n)
    var lines = split_lines(replaced)
    # Find insertion line: after module docstring and top-level imports / comptime declarations
    var ins = 0
    var k = 0
    while k < len(lines):
        var raw = trim_cr(lines[k])
        var t = str_strip(raw)
        if t.byte_length() == 0 or starts_with(t, "#"):
            k += 1
            continue
        if k == 0 and (starts_with(t, "\"\"\"") or starts_with(t, "'''")):
            var delim = "\"\"\"" if starts_with(t, "\"\"\"") else "'''"
            k += 1
            if str_find(substr(t, 3, t.byte_length()), delim) < 0:
                while k < len(lines) and str_find(trim_cr(lines[k]), delim) < 0:
                    k += 1
                k += 1
            ins = k
            continue
        if _indent_of(raw) == 0 and (starts_with(t, "from ") or starts_with(t, "import ") or starts_with(t, "comptime ")):
            ins = k + 1
            k += 1
            continue
        break

    var out = String()
    for i in range(ins):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    if ins > 0:
        out += "\n"
    out += "comptime " + name + " = " + expr
    for i in range(ins, len(lines)):
        out += "\n" + trim_cr(lines[i])
    return (out^, _line_offset(out, ins))


def _is_mojo_kw(w: String) -> Bool:
    return (
        w == "var" or w == "def" or w == "fn" or w == "if" or w == "elif" or w == "else"
        or w == "for" or w == "in" or w == "while" or w == "return" or w == "pass"
        or w == "break" or w == "continue" or w == "and" or w == "or" or w == "not"
        or w == "True" or w == "False" or w == "None" or w == "try" or w == "except"
        or w == "finally" or w == "raise" or w == "with" or w == "as" or w == "struct"
        or w == "trait" or w == "import" or w == "from" or w == "comptime" or w == "self"
        or w == "mut" or w == "out" or w == "owned" or w == "print" or w == "len"
        or w == "range" or w == "Int" or w == "Float64" or w == "Float32" or w == "String"
        or w == "Bool" or w == "UInt" or w == "List" or w == "Dict" or w == "Error"
    )


def _extract_identifiers(code: String) -> List[String]:
    var out = List[String]()
    var n = code.byte_length()
    var p = code.unsafe_ptr()
    var i = 0
    var in_dq = False
    var in_sq = False
    while i < n:
        var c = Int(p[unsafe_offset=i])
        if not in_sq and c == 34 and (i == 0 or Int(p[unsafe_offset=i - 1]) != 92):
            in_dq = not in_dq
            i += 1
            continue
        if not in_dq and c == 39 and (i == 0 or Int(p[unsafe_offset=i - 1]) != 92):
            in_sq = not in_sq
            i += 1
            continue
        if in_dq or in_sq:
            i += 1
            continue
        if c == 35:  # '#' comment
            while i < n and Int(p[unsafe_offset=i]) != 10:
                i += 1
            continue
        if (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95:
            var s = i
            while i < n and _is_ident(Int(p[unsafe_offset=i])):
                i += 1
            # Skip attribute access `.foo` and function calls `foo(`
            var is_attr = s > 0 and Int(p[unsafe_offset=s - 1]) == 46
            var is_call = i < n and Int(p[unsafe_offset=i]) == 40
            if not is_attr and not is_call:
                var w = substr(code, s, i)
                if not _is_mojo_kw(w):
                    var dup = False
                    for k in range(len(out)):
                        if out[k] == w:
                            dup = True
                            break
                    if not dup:
                        out.append(w)
            continue
        i += 1
    return out^


def extract_function(text: String, sel_start: Int, sel_end: Int, fn_name: String) -> Tuple[String, Int]:
    """Extract selected line range into a new `def <fn_name>(...):` right above the enclosing function."""
    var n = text.byte_length()
    var name = str_strip(fn_name)
    if n == 0 or name.byte_length() == 0 or sel_end <= sel_start:
        return (text, sel_start)
    var s_ln = _line_of_offset(text, sel_start)
    var e_ln = _line_of_offset(text, max(sel_start, sel_end - 1))
    var lines = split_lines(text)
    if s_ln < 0 or e_ln >= len(lines):
        return (text, sel_start)

    # Determine base indent of selection
    var base_ind = -1
    var sel_block = String()
    for i in range(s_ln, e_ln + 1):
        var r = trim_cr(lines[i])
        if str_strip(r).byte_length() > 0:
            var ind = _indent_of(r)
            if base_ind < 0 or ind < base_ind:
                base_ind = ind
        if i > s_ln:
            sel_block += "\n"
        sel_block += r
    if base_ind < 0:
        base_ind = 0

    # Find enclosing top-level `def` / `fn` to insert the extracted function right above it
    var enc_def = -1
    var k = s_ln - 1
    while k >= 0:
        var r = trim_cr(lines[k])
        var t = str_strip(r)
        if _indent_of(r) < base_ind and (starts_with(t, "def ") or starts_with(t, "fn ")):
            enc_def = k
            break
        k -= 1
    var fn_ind = _indent_of(trim_cr(lines[enc_def])) if enc_def >= 0 else 0
    var fn_pad = spaces(fn_ind)

    # Detect free variables referenced in selection that were declared earlier in enclosing function
    var used = _extract_identifiers(sel_block)
    var pre_code = String()
    var pre_start = enc_def if enc_def >= 0 else 0
    for i in range(pre_start, s_ln):
        pre_code += trim_cr(lines[i]) + "\n"
    var params = List[String]()
    for u in used:
        if str_find(pre_code, u) >= 0 and str_find(sel_block, "var " + u) < 0:
            params.append(u)

    var p_str = String()
    for i in range(len(params)):
        if i > 0:
            p_str += ", "
        p_str += params[i]

    var new_fn = fn_pad + "def " + name + "(" + p_str + "):\n"
    for i in range(s_ln, e_ln + 1):
        var r = trim_cr(lines[i])
        if str_strip(r).byte_length() == 0:
            new_fn += "\n"
        else:
            var trimmed_r = substr(r, min(base_ind, r.byte_length()), r.byte_length())
            new_fn += fn_pad + "    " + trimmed_r + "\n"

    var call_line = spaces(base_ind) + name + "(" + p_str + ")"
    var ins_at = enc_def if enc_def >= 0 else s_ln

    var out_lines = List[String]()
    for i in range(len(lines)):
        if i == ins_at:
            out_lines.append(new_fn)
        if i == s_ln:
            out_lines.append(call_line)
        elif i > s_ln and i <= e_ln:
            continue
        else:
            out_lines.append(trim_cr(lines[i]))
    var out = _join(out_lines)
    return (out^, _line_offset(out, ins_at))


def _replace_word_in_line(line: String, word: String, replacement: String) -> Tuple[String, Int]:
    var n = line.byte_length()
    var m = word.byte_length()
    if m == 0 or n < m:
        return (line, 0)
    var p = line.unsafe_ptr()
    var out = String()
    var last = 0
    var cnt = 0
    var i = 0
    var in_dq = False
    var in_sq = False
    while i < n:
        var c = Int(p[unsafe_offset=i])
        if not in_sq and c == 34 and (i == 0 or Int(p[unsafe_offset=i - 1]) != 92):
            in_dq = not in_dq
            i += 1
            continue
        if not in_dq and c == 39 and (i == 0 or Int(p[unsafe_offset=i - 1]) != 92):
            in_sq = not in_sq
            i += 1
            continue
        if in_dq or in_sq:
            i += 1
            continue
        if c == 35:
            break
        if i + m <= n and substr(line, i, i + m) == word:
            var left_ok = (i == 0) or (not _is_ident(Int(p[unsafe_offset=i - 1])) and Int(p[unsafe_offset=i - 1]) != 46)
            var right_ok = (i + m == n) or (not _is_ident(Int(p[unsafe_offset=i + m])))
            if left_ok and right_ok:
                out += substr(line, last, i) + replacement
                last = i + m
                cnt += 1
                i += m
                continue
        i += 1
    if cnt == 0:
        return (line, 0)
    out += substr(line, last, n)
    return (out^, cnt)


def inline_variable(text: String, line1: Int) -> Tuple[String, Int]:
    """Inline `var x = <expr>` on 1-based `line1` across remaining lines in the same scope."""
    var lines = split_lines(text)
    var n = len(lines)
    if line1 < 1 or line1 > n:
        return (text, 0)
    var idx0 = line1 - 1
    var raw = trim_cr(lines[idx0])
    var decl_ind = _indent_of(raw)
    var t = _strip_comment(raw)
    if not starts_with(t, "var "):
        return (text, 0)
    var rest = str_strip(substr(t, 4, t.byte_length()))
    var eq = str_find(rest, "=")
    if eq <= 0:
        return (text, 0)
    var lhs = str_strip(substr(rest, 0, eq))
    var colon = str_find(lhs, ":")
    var vname = str_strip(substr(lhs, 0, colon)) if colon > 0 else lhs
    var rhs = str_strip(substr(rest, eq + 1, rest.byte_length()))
    if vname.byte_length() == 0 or rhs.byte_length() == 0:
        return (text, 0)

    # Wrap compound expressions containing operators in parentheses for safety
    var needs_parens = (
        str_find(rhs, " + ") >= 0
        or str_find(rhs, " - ") >= 0
        or str_find(rhs, " * ") >= 0
        or str_find(rhs, " / ") >= 0
        or str_find(rhs, " and ") >= 0
        or str_find(rhs, " or ") >= 0
    )
    var rep = ("(" + rhs + ")") if needs_parens else rhs

    var total_rep = 0
    var out_lines = List[String]()
    for i in range(idx0):
        out_lines.append(trim_cr(lines[i]))
    var in_scope = True
    for i in range(idx0 + 1, n):
        var r = trim_cr(lines[i])
        var rt = str_strip(r)
        if in_scope and rt.byte_length() > 0 and not starts_with(rt, "#"):
            if _indent_of(r) < decl_ind:
                in_scope = False
            elif _indent_of(r) == decl_ind and (starts_with(rt, "def ") or starts_with(rt, "fn ") or starts_with(rt, "struct ")):
                in_scope = False
        if in_scope:
            var res = _replace_word_in_line(r, vname, rep)
            total_rep += res[1]
            out_lines.append(res[0])
        else:
            out_lines.append(r)
    if total_rep == 0:
        return (text, 0)
    return (_join(out_lines), total_rep)


# ---------------------------------------------------------------------------
# 4. PyCharm Editor Text Transforms (Join Lines, Toggle Case, Sort, Block Comment)
# ---------------------------------------------------------------------------

def join_lines_range(text: String, start_line1: Int, end_line1: Int) -> String:
    """PyCharm Ctrl+Shift+J smart Join Lines."""
    var lines = split_lines(text)
    var n = len(lines)
    if n < 2:
        return text
    var s = max(0, min(start_line1 - 1, n - 1))
    var e = max(s, min(end_line1 - 1, n - 1))
    if e == s and s + 1 < n:
        e = s + 1
    if e <= s:
        return text
    var joined = trim_cr(lines[s])
    for i in range(s + 1, e + 1):
        var part = str_strip(trim_cr(lines[i]))
        if part.byte_length() == 0:
            continue
        if joined.byte_length() > 0 and Int(joined.unsafe_ptr()[unsafe_offset=joined.byte_length() - 1]) != 32:
            joined += " "
        joined += part
    var out = List[String]()
    for i in range(s):
        out.append(trim_cr(lines[i]))
    out.append(joined)
    for i in range(e + 1, n):
        out.append(trim_cr(lines[i]))
    return _join(out)


def toggle_case_text(sel: String) -> String:
    """PyCharm Ctrl+Shift+U Toggle Case (to UPPER if any lowercase ASCII, else to lower)."""
    var has_lower = False
    var p = sel.unsafe_ptr()
    for i in range(sel.byte_length()):
        var c = Int(p[unsafe_offset=i])
        if c >= 97 and c <= 122:
            has_lower = True
            break
    if has_lower:
        return sel.upper()
    return sel.lower()


def sort_lines_range(
    text: String, start_line1: Int, end_line1: Int, reverse: Bool = False, unique: Bool = False
) -> String:
    var lines = split_lines(text)
    var n = len(lines)
    if n < 2:
        return text
    var s = max(0, min(start_line1 - 1, n - 1))
    var e = max(s, min(end_line1 - 1, n - 1))
    if e <= s:
        s = 0
        e = n - 1
    var slice = List[String]()
    for i in range(s, e + 1):
        slice.append(trim_cr(lines[i]))
    var m = len(slice)
    for i in range(m):
        for j in range(i + 1, m):
            var swap = (slice[j] > slice[i]) if reverse else (slice[j] < slice[i])
            if swap:
                var tmp = slice[i]
                slice[i] = slice[j]
                slice[j] = tmp
    var final_slice = List[String]()
    for i in range(m):
        if unique and len(final_slice) > 0 and final_slice[len(final_slice) - 1] == slice[i]:
            continue
        final_slice.append(slice[i])
    var out = List[String]()
    for i in range(s):
        out.append(trim_cr(lines[i]))
    for i in range(len(final_slice)):
        out.append(final_slice[i])
    for i in range(e + 1, n):
        out.append(trim_cr(lines[i]))
    return _join(out)


def toggle_block_comment_range(text: String, start_line1: Int, end_line1: Int, is_c: Bool) -> String:
    """PyCharm Ctrl+Shift+/ Block Comment for C/C++ (`/* ... */`) or Mojo/Python (`# ` block)."""
    var lines = split_lines(text)
    var n = len(lines)
    if n == 0:
        return text
    var s = max(0, min(start_line1 - 1, n - 1))
    var e = max(s, min(end_line1 - 1, n - 1))
    if is_c:
        var first = str_strip(trim_cr(lines[s]))
        var last = str_strip(trim_cr(lines[e]))
        if starts_with(first, "/*") and last.byte_length() >= 2 and substr(last, last.byte_length() - 2, last.byte_length()) == "*/":
            # Unwrap /* ... */
            var fl = trim_cr(lines[s])
            var fi = str_find(fl, "/*")
            if fi >= 0:
                var after = fi + 2
                if after < fl.byte_length() and Int(fl.unsafe_ptr()[unsafe_offset=after]) == 32:
                    after += 1
                lines[s] = substr(fl, 0, fi) + substr(fl, after, fl.byte_length())
            var ll = trim_cr(lines[e])
            var li = str_find(ll, "*/")
            if li >= 0:
                var before = li
                if before > 0 and Int(ll.unsafe_ptr()[unsafe_offset=before - 1]) == 32:
                    before -= 1
                lines[e] = substr(ll, 0, before) + substr(ll, li + 2, ll.byte_length())
            return _join(lines)
        lines[s] = "/* " + trim_cr(lines[s])
        lines[e] = trim_cr(lines[e]) + " */"
        return _join(lines)

    # Mojo/Python: toggle `# ` on all non-empty lines in range
    var all_commented = True
    for i in range(s, e + 1):
        var t = str_strip(trim_cr(lines[i]))
        if t.byte_length() > 0 and not starts_with(t, "#"):
            all_commented = False
            break
    for i in range(s, e + 1):
        var r = trim_cr(lines[i])
        var t = str_strip(r)
        if t.byte_length() == 0:
            continue
        var ind = _indent_of(r)
        if all_commented:
            if starts_with(t, "# "):
                lines[i] = spaces(ind) + substr(t, 2, t.byte_length())
            elif starts_with(t, "#"):
                lines[i] = spaces(ind) + substr(t, 1, t.byte_length())
        else:
            lines[i] = spaces(ind) + "# " + t
    return _join(lines)
