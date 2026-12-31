"""Mojo syntax lexer used to highlight the active editor buffer.

Style ids (mapped to colors by src/editor/scintilla.mojo):
0 default, 1 keyword, 2 type, 3 string, 4 comment, 5 operator,
6 function definition, 7 decorator, 8 self, 9 number.
"""

from std.collections import List, Set
from src.core.util import substr, split_lines
from src.core.paths import ext_lower

comptime ST_DEFAULT = 0
comptime ST_KEYWORD = 1
comptime ST_TYPE = 2
comptime ST_STRING = 3
comptime ST_COMMENT = 4
comptime ST_OPERATOR = 5
comptime ST_FUNC = 6
comptime ST_DECORATOR = 7
comptime ST_SELF = 8
comptime ST_NUMBER = 9


@fieldwise_init
struct LexResult(Movable, Copyable):
    var starts: List[Int32]
    var lengths: List[Int32]
    var styles: List[Int32]
    var line_count: Int


comptime FOLD_BASE = 0x400
comptime FOLD_HEADER = 0x2000


def _indent_of(line: String) -> Int:
    var n = line.byte_length()
    var i = 0
    var col = 0
    while i < n:
        var c = Int(line.unsafe_ptr()[i])
        if c == 32:
            col += 1
        elif c == 9:
            col += 4
        else:
            break
        i += 1
    return col


def compute_fold_levels(text: String) -> Tuple[List[Int32], List[Int32]]:
    """Indentation-based folding: header when next non-blank line indents deeper."""
    var lines = split_lines(text)
    var n = len(lines)
    var nums = List[Int32]()
    var levels = List[Int32]()
    var indents = List[Int32]()
    var blank = List[Bool]()
    for k in range(n):
        var ln = lines[k]
        if ln.byte_length() > 0 and Int(ln.unsafe_ptr()[ln.byte_length() - 1]) == 13:
            ln = substr(ln, 0, ln.byte_length() - 1)
        var ind = _indent_of(ln)
        indents.append(Int32(ind))
        blank.append(ind >= ln.byte_length())
    var stack = List[Int32]()
    for k in range(n):
        var v = FOLD_BASE + len(stack)
        if not blank[k]:
            var ind = Int(indents[k])
            while len(stack) > 0 and Int(stack[len(stack) - 1]) >= ind:
                _ = stack.pop()
            v = FOLD_BASE + len(stack)
            var m = k + 1
            while m < n and blank[m]:
                m += 1
            if m < n and Int(indents[m]) > ind:
                v = v | FOLD_HEADER
                stack.append(Int32(ind))
        nums.append(Int32(k))
        levels.append(Int32(v))
    return (nums^, levels^)


def _add(
    mut starts: List[Int32],
    mut lengths: List[Int32],
    mut styles: List[Int32],
    start: Int,
    length: Int,
    style: Int,
) -> None:
    if length <= 0 or style == ST_DEFAULT:
        return
    var n = len(starts)
    if n > 0 and Int(styles[n - 1]) == style and Int(starts[n - 1]) + Int(lengths[n - 1]) == start:
        lengths[n - 1] = lengths[n - 1] + Int32(length)
        return
    starts.append(Int32(start))
    lengths.append(Int32(length))
    styles.append(Int32(style))


def _is_digit(c: Int) -> Bool:
    return c >= 48 and c <= 57


def _is_alpha(c: Int) -> Bool:
    return (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _is_alnum(c: Int) -> Bool:
    return _is_alpha(c) or _is_digit(c)


def _is_operator(c: Int) -> Bool:
    if c == 43 or c == 45 or c == 42 or c == 47 or c == 37:
        return True
    if c == 61 or c == 60 or c == 62 or c == 33:
        return True
    if c == 38 or c == 124 or c == 94 or c == 126:
        return True
    if c == 63 or c == 58:
        return True
    return False


def _expect_for(word: String) -> Int:
    if word == "def" or word == "fn":
        return 1
    if word == "struct" or word == "trait" or word == "alias" or word == "enum":
        return 2
    return 0


def is_mojo_keyword(word: String) -> Bool:
    if word == "def" or word == "fn" or word == "struct" or word == "trait" or word == "enum":
        return True
    if word == "alias" or word == "var" or word == "let" or word == "ref" or word == "read":
        return True
    if word == "mut" or word == "owned" or word == "out" or word == "inout" or word == "borrowed":
        return True
    if word == "raises" or word == "raise" or word == "return" or word == "if" or word == "elif":
        return True
    if word == "else" or word == "for" or word == "while" or word == "in" or word == "break":
        return True
    if word == "continue" or word == "pass" or word == "import" or word == "from" or word == "as":
        return True
    if word == "try" or word == "except" or word == "finally" or word == "with" or word == "comptime":
        return True
    if word == "async" or word == "await" or word == "yield" or word == "and" or word == "or":
        return True
    if word == "not" or word == "is" or word == "True" or word == "False" or word == "None":
        return True
    if word == "where" or word == "requires" or word == "parallelize" or word == "capturing":
        return True
    if word == "match" or word == "case" or word == "deinit" or word == "copy":
        return True
    return False


def _is_builtin_type(word: String) -> Bool:
    if word == "Int" or word == "Int8" or word == "Int16" or word == "Int32" or word == "Int64":
        return True
    if word == "UInt" or word == "UInt8" or word == "UInt16" or word == "UInt32" or word == "UInt64":
        return True
    if word == "Float16" or word == "Float32" or word == "Float64" or word == "Bool":
        return True
    if word == "String" or word == "StringSlice" or word == "StringRef" or word == "List":
        return True
    if word == "Dict" or word == "Set" or word == "Optional" or word == "Tuple":
        return True
    if word == "Pointer" or word == "UnsafePointer" or word == "Span" or word == "SIMD":
        return True
    if word == "DType" or word == "Error" or word == "NoneType" or word == "AnyType":
        return True
    if word == "Coroutine" or word == "PythonObject" or word == "Byte" or word == "Bytes":
        return True
    if word == "Copyable" or word == "Movable" or word == "ImplicitlyCopyable" or word == "Stringable":
        return True
    if word == "Writable" or word == "TrivialRegisterPassable" or word == "Sized":
        return True
    return False


def _is_str_prefix(c: Int) -> Bool:
    return c == 102 or c == 70 or c == 114 or c == 82 or c == 98 or c == 66 or c == 117 or c == 85


struct NameScan(Movable):
    """Byte offsets of code references before scope and import resolution."""
    var enabled: Bool
    var positions: List[Int]

    def __init__(out self, enabled: Bool = True):
        self.enabled = enabled
        self.positions = List[Int]()


def lex(text: String) -> LexResult:
    var names = NameScan(False)
    return lex_names(text, names)


def lex_names(text: String, mut names: NameScan) -> LexResult:
    var starts = List[Int32]()
    var lengths = List[Int32]()
    var styles = List[Int32]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_count = 1
    var at_line_start = True
    var expect = 0
    var binding = False

    while i < n:
        var c = Int(p[i])
        if c == 10:
            line_count += 1
            at_line_start = True
            expect = 0
            binding = False
            i += 1
            continue
        if c == 32 or c == 9 or c == 13:
            i += 1
            continue
        if c == 35:  # comment
            var j = i
            while j < n and Int(p[j]) != 10:
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_COMMENT)
            i = j
            at_line_start = False
            expect = 0
            binding = False
            continue
        # Prefixed string literals: f"...", r"...", b"...", fr"..."
        var str_off = 0
        if _is_str_prefix(c) and i + 1 < n:
            var n1 = Int(p[i + 1])
            if n1 == 34 or n1 == 39:
                str_off = 1
            elif _is_str_prefix(n1) and i + 2 < n and (Int(p[i + 2]) == 34 or Int(p[i + 2]) == 39):
                str_off = 2
        if c == 34 or c == 39 or str_off > 0:
            var qs = i + str_off
            var quote = Int(p[qs])
            var triple = qs + 2 < n and Int(p[qs + 1]) == quote and Int(p[qs + 2]) == quote
            var j = qs + (3 if triple else 1)
            var closed = False
            while j < n and not closed:
                var d = Int(p[j])
                if d == 92 and j + 1 < n:
                    j += 2
                    continue
                if triple:
                    if d == quote and j + 2 < n and Int(p[j + 1]) == quote and Int(p[j + 2]) == quote:
                        j += 3
                        closed = True
                    else:
                        if d == 10:
                            line_count += 1
                        j += 1
                else:
                    if d == quote:
                        j += 1
                        closed = True
                    elif d == 10:
                        closed = True
                    else:
                        j += 1
            _add(starts, lengths, styles, i, j - i, ST_STRING)
            i = j
            at_line_start = False
            expect = 0
            binding = False
            continue
        if _is_digit(c):
            var j = i + 1
            while j < n:
                var d = Int(p[j])
                if _is_alnum(d) or d == 46 or d == 95:
                    j += 1
                elif (d == 43 or d == 45) and j > i and (Int(p[j - 1]) == 101 or Int(p[j - 1]) == 69):
                    j += 1
                else:
                    break
            _add(starts, lengths, styles, i, j - i, ST_NUMBER)
            i = j
            at_line_start = False
            expect = 0
            binding = False
            continue
        if c == 64 and at_line_start:  # decorator
            var j = i + 1
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) == 46):
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_DECORATOR)
            i = j
            at_line_start = False
            expect = 0
            binding = False
            continue
        if _is_alpha(c) or c >= 128:
            var j = i
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) >= 128):
                j += 1
            var word = substr(text, i, j)
            var style = ST_DEFAULT
            var next_expect = 0
            if expect == 1:
                style = ST_FUNC
            elif expect == 2:
                style = ST_TYPE
            elif word == "self" or word == "Self":
                style = ST_SELF
            elif is_mojo_keyword(word):
                style = ST_KEYWORD
                next_expect = _expect_for(word)
            elif _is_builtin_type(word):
                style = ST_TYPE
            else:
                var first = Int(p[i])
                if first >= 65 and first <= 90:
                    style = ST_TYPE
            _add(starts, lengths, styles, i, j - i, style)
            if names.enabled:
                # The lexer already skipped strings, comments and literal prefixes.
                # Import targets count as references. Binding names do not.
                if expect == 0 and not binding and style != ST_KEYWORD:
                    names.positions.append(i)
                binding = word == "var" or word == "let" or word == "as" or word == "for"
            expect = next_expect
            i = j
            at_line_start = False
            continue
        if _is_operator(c):
            var j = i + 1
            if j < n and _is_operator(Int(p[j])):
                if Int(p[j]) != 58 and c != 58:
                    j += 1
            _add(starts, lengths, styles, i, j - i, ST_OPERATOR)
            i = j
            at_line_start = False
            expect = 0
            binding = False
            continue
        at_line_start = False
        expect = 0
        i += 1

    return LexResult(starts^, lengths^, styles^, line_count)


def _is_cpp_keyword(word: String) -> Bool:
    if word == "if" or word == "else" or word == "for" or word == "while" or word == "do":
        return True
    if word == "switch" or word == "case" or word == "default" or word == "break" or word == "continue":
        return True
    if word == "return" or word == "struct" or word == "class" or word == "enum" or word == "namespace":
        return True
    if word == "static" or word == "const" or word == "constexpr" or word == "inline" or word == "extern":
        return True
    if word == "auto" or word == "void" or word == "bool" or word == "int" or word == "float":
        return True
    if word == "double" or word == "char" or word == "long" or word == "short" or word == "unsigned":
        return True
    if word == "signed" or word == "true" or word == "false" or word == "nullptr" or word == "sizeof":
        return True
    if word == "new" or word == "delete" or word == "try" or word == "catch" or word == "throw":
        return True
    if word == "using" or word == "typedef" or word == "template" or word == "typename" or word == "public":
        return True
    if word == "private" or word == "protected" or word == "virtual" or word == "override" or word == "volatile":
        return True
    return False


def _word_set(words: String) -> Set[String]:
    var result = Set[String]()
    for word in words.split(" "):
        result.add(String(word))
    return result^


def _lex_code(text: String, language: String) -> LexResult:
    """Share the byte scanner for C-family code, JS/TS and SQL."""
    var sql = language == "SQL"
    var script = language == "JavaScript" or language == "TypeScript"
    var cpp = not script and not sql
    var keywords = Set[String]()
    var types = Set[String]()
    if script:
        var words = String(
            "as async await break case catch class const continue debugger default delete do "
            "else export extends false finally for from function get if import in instanceof "
            "let new null of return set static super switch throw true try typeof undefined "
            "var void while with yield"
        )
        if language == "TypeScript":
            words += (
                " abstract asserts constructor declare enum implements infer interface is keyof "
                "module namespace override private protected public readonly satisfies type unique"
            )
            types = _word_set("any bigint boolean never number object string symbol unknown")
        keywords = _word_set(words)
    elif sql:
        keywords = _word_set(
            "add all alter and any as asc begin between by cascade case cast check column commit "
            "conflict constraint create cross database default delete desc distinct do drop else "
            "end except exists false fetch first following foreign from full function grant group "
            "having if in index inner insert intersect into is join key left like limit natural "
            "not null nulls offset on or order outer over partition preceding primary procedure "
            "recursive references replace returning revoke right rollback rows schema select set "
            "table then transaction true truncate union unique update using values view when where "
            "window with"
        )
        types = _word_set(
            "bigint bit blob bool boolean char date datetime decimal double float int integer json "
            "jsonb numeric nvarchar real serial smallint text time timestamp uuid varchar"
        )
    var starts = List[Int32]()
    var lengths = List[Int32]()
    var styles = List[Int32]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_count = 1
    var at_line_start = True
    while i < n:
        var c = Int(p[i])
        if c == 10:
            line_count += 1
            at_line_start = True
            i += 1
            continue
        if c == 32 or c == 9 or c == 13:
            i += 1
            continue
        # SQL uses -- for comments. In JS and C++, -- is a decrement.
        var marker = 45 if sql else 47
        if c == marker and i + 1 < n and Int(p[i + 1]) == marker:
            var j = i + 2
            while j < n and Int(p[j]) != 10:
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_COMMENT)
            i = j
            at_line_start = False
            continue
        # /* block comment */
        if c == 47 and i + 1 < n and Int(p[i + 1]) == 42:
            var j = i + 2
            while j < n:
                if Int(p[j]) == 10:
                    line_count += 1
                if Int(p[j]) == 42 and j + 1 < n and Int(p[j + 1]) == 47:
                    j += 2
                    break
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_COMMENT)
            i = j
            at_line_start = False
            continue
        # #preprocessor directive
        if cpp and c == 35 and at_line_start:
            var j = i + 1
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) == 32 or Int(p[j]) == 9):
                if j > i + 1 and (Int(p[j]) == 32 or Int(p[j]) == 9):
                    break
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_DECORATOR)
            i = j
            at_line_start = False
            continue
        # String or char literal (with optional L"..." prefix)
        var qoff = 0
        if cpp and (c == 76 or c == 117 or c == 85) and i + 1 < n and (Int(p[i + 1]) == 34 or Int(p[i + 1]) == 39):
            qoff = 1
        if c == 34 or c == 39 or qoff > 0 or (not cpp and c == 96):
            var q = Int(p[i + qoff])
            var j = i + qoff + 1
            while j < n:
                var d = Int(p[j])
                if not sql and d == 92 and j + 1 < n:
                    if Int(p[j + 1]) == 10:
                        line_count += 1
                    j += 2
                    continue
                if d == q:
                    j += 1
                    if sql and j < n and Int(p[j]) == q:  # doubled quote
                        j += 1
                        continue
                    break
                if d == 10:
                    if not sql and q != 96:  # JS template literals span lines
                        break
                    line_count += 1
                j += 1
            var style = ST_TYPE if sql and q != 39 else ST_STRING
            _add(starts, lengths, styles, i, j - i, style)
            i = j
            at_line_start = False
            continue
        if _is_digit(c) or (c == 46 and i + 1 < n and _is_digit(Int(p[i + 1]))):
            var j = i + 1
            while j < n:
                var d = Int(p[j])
                if _is_alnum(d) or d == 46:
                    j += 1
                elif (d == 43 or d == 45) and (Int(p[j - 1]) == 101 or Int(p[j - 1]) == 69):
                    j += 1
                else:
                    break
            _add(starts, lengths, styles, i, j - i, ST_NUMBER)
            i = j
            at_line_start = False
            continue
        if script and c == 64:  # @decorator
            var j = i + 1
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) >= 128 or Int(p[j]) == 46):
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_DECORATOR)
            i = j
            at_line_start = False
            continue
        if _is_alpha(c) or c >= 128 or (script and c == 36):
            var j = i
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) >= 128 or (not cpp and Int(p[j]) == 36)):
                j += 1
            var w = substr(text, i, j)
            if sql:
                w = w.lower()
            var style = ST_DEFAULT
            if (_is_cpp_keyword(w) if cpp else w in keywords):
                style = ST_KEYWORD
            elif not sql and w == "this":
                style = ST_SELF
            elif cpp and (w == "std" or w == "size_t" or w == "uint64_t" or w == "uint32_t" or w == "int32_t" or w == "int64_t"):
                style = ST_TYPE
            elif not cpp and w in types:
                style = ST_TYPE
            else:
                var k = j
                while k < n and (Int(p[k]) == 32 or Int(p[k]) == 9):
                    k += 1
                if k < n and Int(p[k]) == 40:
                    style = ST_FUNC
                elif not sql and Int(p[i]) >= 65 and Int(p[i]) <= 90:
                    style = ST_TYPE
            _add(starts, lengths, styles, i, j - i, style)
            i = j
            at_line_start = False
            continue
        if not cpp and _is_operator(c):
            _add(starts, lengths, styles, i, 1, ST_OPERATOR)
        at_line_start = False
        i += 1
    return LexResult(starts^, lengths^, styles^, line_count)


def _lex_json(text: String) -> LexResult:
    var starts = List[Int32]()
    var lengths = List[Int32]()
    var styles = List[Int32]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_count = 1
    while i < n:
        var c = Int(p[i])
        if c == 10:
            line_count += 1
            i += 1
            continue
        if c == 34:
            var j = i + 1
            while j < n:
                var d = Int(p[j])
                if d == 92 and j + 1 < n:
                    j += 2
                    continue
                if d == 34:
                    j += 1
                    break
                if d == 10:
                    break
                j += 1
            var k = j
            while k < n and (Int(p[k]) == 32 or Int(p[k]) == 9):
                k += 1
            var is_key = k < n and Int(p[k]) == 58
            _add(starts, lengths, styles, i, j - i, ST_TYPE if is_key else ST_STRING)
            i = j
            continue
        if _is_digit(c) or (c == 45 and i + 1 < n and _is_digit(Int(p[i + 1]))):
            var j = i + 1
            while j < n and (_is_digit(Int(p[j])) or Int(p[j]) == 46 or Int(p[j]) == 101 or Int(p[j]) == 69 or Int(p[j]) == 43 or Int(p[j]) == 45):
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_NUMBER)
            i = j
            continue
        if _is_alpha(c):
            var j = i
            while j < n and _is_alpha(Int(p[j])):
                j += 1
            var w = substr(text, i, j)
            if w == "true" or w == "false" or w == "null":
                _add(starts, lengths, styles, i, j - i, ST_KEYWORD)
            i = j
            continue
        i += 1
    return LexResult(starts^, lengths^, styles^, line_count)


def _lex_markdown(text: String) -> LexResult:
    var starts = List[Int32]()
    var lengths = List[Int32]()
    var styles = List[Int32]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_count = 1
    var in_fence = False
    while i < n:
        var ls = i
        var le = i
        while le < n and Int(p[le]) != 10:
            le += 1
        var line_len = le - ls
        if line_len >= 3 and Int(p[ls]) == 96 and Int(p[ls + 1]) == 96 and Int(p[ls + 2]) == 96:
            _add(starts, lengths, styles, ls, line_len, ST_DECORATOR)
            in_fence = not in_fence
        elif in_fence:
            _add(starts, lengths, styles, ls, line_len, ST_STRING)
        elif line_len > 0 and Int(p[ls]) == 35:  # Heading # ...
            _add(starts, lengths, styles, ls, line_len, ST_FUNC)
        elif line_len > 0 and Int(p[ls]) == 62:  # Blockquote > ...
            _add(starts, lengths, styles, ls, line_len, ST_COMMENT)
        else:
            # Inline `code` spans and **bold**
            var k = ls
            while k < le:
                var ck = Int(p[k])
                if ck == 96:  # backtick
                    var m = k + 1
                    while m < le and Int(p[m]) != 96:
                        m += 1
                    if m < le:
                        _add(starts, lengths, styles, k, m - k + 1, ST_STRING)
                        k = m + 1
                        continue
                elif ck == 42 and k + 1 < le and Int(p[k + 1]) == 42:
                    var m = k + 2
                    while m + 1 < le and not (Int(p[m]) == 42 and Int(p[m + 1]) == 42):
                        m += 1
                    if m + 1 < le:
                        _add(starts, lengths, styles, k, m - k + 2, ST_KEYWORD)
                        k = m + 2
                        continue
                k += 1
        if le < n and Int(p[le]) == 10:
            line_count += 1
            i = le + 1
        else:
            i = le
    return LexResult(starts^, lengths^, styles^, line_count)


def _lex_config_or_script(text: String) -> LexResult:
    var starts = List[Int32]()
    var lengths = List[Int32]()
    var styles = List[Int32]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_count = 1
    var at_line_start = True
    while i < n:
        var c = Int(p[i])
        if c == 10:
            line_count += 1
            at_line_start = True
            i += 1
            continue
        if c == 32 or c == 9 or c == 13:
            i += 1
            continue
        if c == 35:  # comment
            var j = i
            while j < n and Int(p[j]) != 10:
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_COMMENT)
            i = j
            at_line_start = False
            continue
        if c == 91 and at_line_start:  # [section]
            var j = i + 1
            while j < n and Int(p[j]) != 93 and Int(p[j]) != 10:
                j += 1
            if j < n and Int(p[j]) == 93:
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_DECORATOR)
            i = j
            at_line_start = False
            continue
        if c == 34 or c == 39:
            var j = i + 1
            while j < n:
                var d = Int(p[j])
                if d == 92 and j + 1 < n:
                    j += 2
                    continue
                if d == c:
                    j += 1
                    break
                if d == 10:
                    break
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_STRING)
            i = j
            at_line_start = False
            continue
        if c == 36:  # $var in PowerShell / shell
            var j = i + 1
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) == 58):
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_SELF)
            i = j
            at_line_start = False
            continue
        if at_line_start and _is_alpha(c):
            var j = i
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) == 45 or Int(p[j]) == 46):
                j += 1
            var k = j
            while k < n and (Int(p[k]) == 32 or Int(p[k]) == 9):
                k += 1
            if k < n and (Int(p[k]) == 61 or Int(p[k]) == 58):
                _add(starts, lengths, styles, i, j - i, ST_TYPE)
                i = j
                at_line_start = False
                continue
        if _is_digit(c):
            var j = i + 1
            while j < n and (_is_digit(Int(p[j])) or Int(p[j]) == 46):
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_NUMBER)
            i = j
            at_line_start = False
            continue
        at_line_start = False
        i += 1
    return LexResult(starts^, lengths^, styles^, line_count)


def language_name(path: String) -> String:
    """Canonical language for both the status bar and syntax highlighting."""
    var ext = ext_lower(path)
    if path.byte_length() == 0 or ext == ".mojo" or ext == ".🔥":
        return "Mojo"
    if ext == ".py" or ext == ".pyi":
        return "Python"
    if ext == ".js" or ext == ".jsx" or ext == ".mjs" or ext == ".cjs":
        return "JavaScript"
    if ext == ".ts" or ext == ".tsx" or ext == ".mts" or ext == ".cts":
        return "TypeScript"
    if ext == ".sql" or ext == ".psql":
        return "SQL"
    if ext == ".c":
        return "C"
    if ext == ".cu" or ext == ".cuh":
        return "CUDA"
    if ext == ".m" or ext == ".mm":
        return "Objective-C"
    if (
        ext == ".cpp" or ext == ".cc" or ext == ".cxx" or ext == ".c++"
        or ext == ".h" or ext == ".hpp" or ext == ".hh" or ext == ".hxx" or ext == ".h++"
        or ext == ".ipp" or ext == ".inl" or ext == ".tpp"
    ):
        return "C++"
    if ext == ".json":
        return "JSON"
    if ext == ".md" or ext == ".markdown":
        return "Markdown"
    if ext == ".ps1":
        return "PowerShell"
    if ext == ".sh":
        return "Shell"
    if ext == ".cfg" or ext == ".ini":
        return "INI"
    if ext == ".toml":
        return "TOML"
    if ext == ".yml" or ext == ".yaml":
        return "YAML"
    return "Plain Text"


def lex_for_file(text: String, path: String) -> LexResult:
    var language = language_name(path)
    if language == "Mojo" or language == "Python":
        return lex(text)
    if language == "JSON":
        return _lex_json(text)
    if language == "Markdown":
        return _lex_markdown(text)
    if language == "PowerShell" or language == "Shell" or language == "INI" or language == "TOML" or language == "YAML":
        return _lex_config_or_script(text)
    if language != "Plain Text":
        return _lex_code(text, language)
    # Plain text: no syntax tokens, only line count
    var line_count = 1
    for i in range(text.byte_length()):
        if Int(text.unsafe_ptr()[i]) == 10:
            line_count += 1
    return LexResult(List[Int32](), List[Int32](), List[Int32](), line_count)
