"""Syntax dispatch and UTF-8 token spans for JavaScript, TypeScript and SQL."""

from std.collections import List
from src.core.util import substr, str_find
from src.editor.selection import SelectionRange, SelectionFrame, SelectionHistory
from src.editor.multicursor import Occurrences
from src.editor.commands import line_comment, parse_location
from src.editor.lexer import (
    LexResult, language_name, lex_for_file, ST_COMMENT, ST_DECORATOR, ST_FUNC,
    ST_KEYWORD, ST_NUMBER, ST_OPERATOR, ST_SELF, ST_STRING, ST_TYPE,
)


def check(ok: Bool, message: String) raises:
    if not ok:
        raise Error(message)


def expect_token(text: String, result: LexResult, token: String, style: Int) raises:
    for i in range(len(result.starts)):
        var start = Int(result.starts[i])
        var end = start + Int(result.lengths[i])
        if Int(result.styles[i]) == style and substr(text, start, end) == token:
            return
    raise Error("Missing token: " + token + " (style " + String(style) + ")")


def selection_steps(text: String, path: String, anchor: Int, caret: Int) -> List[SelectionRange]:
    var one = SelectionHistory()
    var spans: List[SelectionRange] = [SelectionRange(anchor, caret)]
    one.begin(text, path, SelectionFrame(spans^, 0))
    return one.chains[0].copy()


def test_selection() raises:
    var text = "def f():\r\n    var answer = math.calc(x, nested(42), \")\")\r\n    return answer\r\n\r\ndef g(): ...\r\n"
    var pos = str_find(text, "42") + 1
    var history = SelectionHistory()
    var initial: List[SelectionRange] = [SelectionRange(pos, pos)]
    history.begin(text, "main.mojo", SelectionFrame(initial^, 0))
    var expected: List[String] = ["42", "(42)", "nested(42)", "x, nested(42), \")\"", "(x, nested(42), \")\")", "math.calc(x, nested(42), \")\")"]
    for token in expected:
        history.move(False)
        var step = history.current.ranges[0]
        check(substr(text, step.anchor, step.caret) == token, "expand to " + token)
    for _ in range(len(expected)):
        history.move(True)
    check(history.current.ranges[0].anchor == pos and history.current.ranges[0].caret == pos, "shrink to original caret")
    var last = len(history.chains[0]) - 1
    check(history.chains[0][last].caret == text.byte_length(), "expand to document")
    check(history.chains[0][last - 1].caret == str_find(text, "\r\n\r\n") + 2, "expand to enclosing function")
    var utf = "print(\"привет мир\") # (ignored)"
    var start = str_find(utf, "мир")
    var spans = selection_steps(utf, "test.mojo", start, start)
    check(substr(utf, spans[1].anchor, spans[1].caret) == "мир", "Unicode word")
    check(substr(utf, spans[2].anchor, spans[2].caret) == "привет мир", "string contents")
    check(substr(utf, spans[3].anchor, spans[3].caret) == "\"привет мир\"", "string quotes")
    var reversed = selection_steps(utf, "test.mojo", start + 6, start)
    check(reversed[0].caret == start and reversed[0].anchor == start + 6, "reverse selection")
    check(len(selection_steps("", "x.mojo", 0, 0)) == 1, "empty document")
    print("PASS: expand/shrink selection, nested calls, Unicode, CRLF and strings")

    var args = "call(alpha, beta)\r\n"
    var original: List[SelectionRange] = [SelectionRange(13, 13), SelectionRange(6, 5)]
    var frame = SelectionFrame(original^, 0)
    history.begin(args, "test.mojo", frame)
    history.move(False)
    var first = history.current.copy()
    check(len(first.ranges) == 2 and first.primary == 1, "unsorted carets retain their primary")
    check(first.ranges[0].anchor == 10 and first.ranges[0].caret == 5, "backward selection stays reversed")
    check(first.ranges[1].anchor == 12 and first.ranges[1].caret == 16, "independent second word")
    history.move(False)
    check(len(history.current.ranges) == 1 and history.current.primary == 0, "shared argument list coalesces")
    check(history.current.ranges[0].anchor == 5 and history.current.ranges[0].caret == 16, "merged argument list")
    history.move(True)
    check(history.current.matches(first), "shrink restores two words")
    history.move(True)
    check(history.current.matches(frame), "shrink restores original order and direction")
    var many = List[SelectionRange]()
    var lines = String()
    for _ in range(500):
        many.append(SelectionRange(lines.byte_length(), lines.byte_length()))
        lines += "abcd()\n"
    history.begin(lines, "many.mojo", SelectionFrame(many^, 211))
    history.move(False)
    check(len(history.current.ranges) == 500 and history.current.primary == 211, "500 independent words")
    history.move(False)
    history.move(False)
    check(len(history.current.ranges) == 500, "adjacent line selections stay separate")
    print("PASS: multi-caret expansion, merges, reverse selections and primary restoration")


def test_occurrences() raises:
    var text = "имя имя_2 предимя имя() Имя"
    var last = str_find(text, "имя()")
    var ru = Occurrences(text, last + 2, last + 2)
    check(ru.needle == "имя" and ru.next_match(text) == 0, "Cyrillic word wraps to first match")
    check(ru.next_match(text) == -1, "ignore substrings and different case")
    var part = Occurrences("Point Pointed", 1, 4)
    check(part.next_match("Point Pointed") == 7, "explicit partial word selection")
    var overlap = Occurrences("aaaaa", 1, 4)
    check(overlap.next_match("aaaaa") == -1, "skip overlapping matches")
    var large = String()
    for _ in range(300):
        large += "v "
    var all = Occurrences(large, 0, 0)
    var hits = 1
    while all.next_match(large) >= 0:
        hits += 1
    check(hits == 300, "no 200-occurrence limit")
    print("PASS: Unicode occurrence selection, wrapping, whole words, overlap and 300 matches")


def main() raises:
    test_occurrences()
    test_selection()
    check(language_name("") == "Mojo", "untitled language")
    check(language_name("main.🔥") == "Mojo", "fire extension")
    check(language_name("test.pyi") == "Python", "Python stubs")
    check(language_name("src.ts/README") == "Plain Text", "dots in directory names")
    check(language_name("config.YML") == "YAML", "YAML status")
    check(language_name("index.JSX") == "JavaScript", "JSX status")
    check(language_name("lib.cjs") == "JavaScript", "CommonJS status")
    check(language_name("lib.mts") == "TypeScript", "TS module status")
    check(language_name("lib.cts") == "TypeScript", "TS CommonJS status")
    check(language_name("db.psql") == "SQL", "PostgreSQL status")

    check(line_comment("demo.cxx") == "//", "C++ comment")
    check(line_comment("test.TSX") == "//", "TypeScript comment")
    check(line_comment("file.mjs") == "//", "JavaScript comment")
    check(line_comment("query.sql") == "--", "SQL comment")
    check(line_comment("config.ini") == ";", "INI comment")
    check(line_comment("") == "#", "untitled Mojo comment")
    check(line_comment("log.json") == "", "no invalid JSON comments")
    check(line_comment("notes.md") == "", "don't turn Markdown into headings")
    var single = parse_location("24")
    var pair = parse_location("17:12")
    check(single[0] == 24 and single[1] == 1, "line number")
    check(pair[0] == 17 and pair[1] == 12, "one-based line and column")
    check(parse_location("1:")[0] == 0, "missing column")
    check(parse_location("1:0")[0] == 0, "zero column")
    check(parse_location("0:5")[0] == 0, "zero line")
    check(parse_location("1:2:3")[0] == 0, "too many columns")
    check(parse_location("2147483648")[0] == 0, "overflow")
    check(parse_location("2а")[0] == 0, "non-ASCII input")

    var js = (
        "export async function $имя() {\r\n"
        "  // ignored\n  const n = 1.5e-2;\n"
        "  return `line\n// ${this.value}`;\n}\n"
        "this.x--;"
    )
    var a = lex_for_file(js, "src/app.MJS")
    check(a.line_count == 7, "JS line count including multiline template")
    expect_token(js, a, "async", ST_KEYWORD)
    expect_token(js, a, "$имя", ST_FUNC)
    expect_token(js, a, "// ignored", ST_COMMENT)
    expect_token(js, a, "1.5e-2", ST_NUMBER)
    expect_token(js, a, "`line\n// ${this.value}`", ST_STRING)
    expect_token(js, a, "this", ST_SELF)
    expect_token(js, a, "--", ST_OPERATOR)

    var ts = "@sealed\ninterface User { readonly id: number; name: string }\n/* unfinished\n"
    var b = lex_for_file(ts, "src/model.tsx")
    check(b.line_count == 4, "incomplete block comment at EOF")
    expect_token(ts, b, "@sealed", ST_DECORATOR)
    expect_token(ts, b, "interface", ST_KEYWORD)
    expect_token(ts, b, "User", ST_TYPE)
    expect_token(ts, b, "readonly", ST_KEYWORD)
    expect_token(ts, b, "number", ST_TYPE)
    expect_token(ts, b, "/* unfinished\n", ST_COMMENT)
    check(len(lex_for_file("interface readonly number", "app.js").starts) == 0, "TS words do not bleed into JS")

    var sql = (
        "/* a\nb */ CREATE TABLE t (\"select\" INTEGER);\n"
        "SeLeCt COUNT(*), 'it''s -- text' FROM t -- комментарий\n"
        "WHERE id >= 10;\n"
    )
    var c = lex_for_file(sql, "db.SQL")
    check(c.line_count == 5, "SQL line count")
    expect_token(sql, c, "/* a\nb */", ST_COMMENT)
    expect_token(sql, c, "\"select\"", ST_TYPE)
    expect_token(sql, c, "INTEGER", ST_TYPE)
    expect_token(sql, c, "SeLeCt", ST_KEYWORD)
    expect_token(sql, c, "COUNT", ST_FUNC)
    expect_token(sql, c, "'it''s -- text'", ST_STRING)
    expect_token(sql, c, "-- комментарий", ST_COMMENT)
    expect_token(sql, c, ">=", ST_OPERATOR)
    expect_token(sql, c, "10", ST_NUMBER)
    check(len(lex_for_file("selective foo$from", "db.sql").starts) == 0, "whole SQL identifiers")

    var cpp = "#include <cstdio>\nconst char *name = \"foo\"; // ok\n"
    var d = lex_for_file(cpp, "existing.cpp")
    expect_token(cpp, d, "#include", ST_DECORATOR)
    expect_token(cpp, d, "const", ST_KEYWORD)
    expect_token(cpp, d, "\"foo\"", ST_STRING)
    expect_token(cpp, d, "// ok", ST_COMMENT)
    check(len(lex_for_file(js, "readme.txt").starts) == 0, "plain text remains unstyled")
    print("PASS: syntax dispatch, JavaScript, TypeScript, SQL, C++ and plain text")
