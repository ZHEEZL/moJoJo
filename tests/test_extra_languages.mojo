"""Syntax dispatch and UTF-8 token spans for JavaScript, TypeScript and SQL."""

from src.core.util import substr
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


def main() raises:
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
