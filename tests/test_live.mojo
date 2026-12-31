from std.testing import assert_equal, assert_true
from src.compiler.live import LiveCheck, quick_errors
from src.compiler.sdk import detect_sdk
from src.compiler.diagnostics import Diag, diagnostic_label, format_output
from src.editor.lexer import lex
from src.language.stdlib_db import type_member_symbols, stdlib_modules, scoped_type, resolve_hover_symbol, smart_completions
from src.language.scopes import local_scopes
from src.language.index import Symbol, index_text
from src.core.util import str_find
from src.ui.i18n import russian_catalog
from src.platform import host
from src.core.paths import file_name
from std.collections import List


def main() raises:
    assert_equal(diagnostic_label("cannot implicitly convert 'Float64' value to 'Int'", True), "Нельзя неявно преобразовать 'Float64' в 'Int'")
    assert_equal(diagnostic_label("'String' value has no attribute 'oops'", True), "У типа 'String' нет атрибута 'oops'")
    var catalog = russian_catalog()
    var members = type_member_symbols("String")
    for item in members:
        assert_true(item.doc in catalog)
        if item.name == "replace":
            assert_equal(catalog[item.doc], "Заменяет все вхождения подстроки old на new.")
    var modules = stdlib_modules()
    for item in modules:
        assert_true(item.doc in catalog)
    var head = 'def main():\n    var s = String("hello")\n'
    var bad = head + "    s = s.replace()\n"
    var good = head + '    s = s.replace("x", "y")\n    print(s)\n'
    var fast = quick_errors(bad, "", lex(bad))
    assert_equal(len(fast), 1)
    assert_equal(fast[0].line, 3)
    assert_equal(fast[0].col, 11)
    assert_equal(diagnostic_label(fast[0].message, True), "В вызове 'replace' не указан обязательный аргумент 'old'")
    assert_equal(diagnostic_label(fast[0].message, False), fast[0].message)
    var ok = good + '    # s.replace()\n    print("s.replace()")\n    print(s.lower())\n'
    assert_equal(len(quick_errors(ok, "", lex(ok))), 0)
    var shadow = (
        "def one(value: String):\n"
        "    if True:\n"
        "        var value = List[Int]()\n"
        "        var hidden = 1\n"
        "        print(value)\n"
        "    value.replace()\n"
        "def two(value: Int):\n"
        "    value.replace()\n"
    )
    var tree = local_scopes(shadow)
    var inner = str_find(shadow, "value)")
    var outer = str_find(shadow, "value.replace")
    assert_equal(scoped_type(tree, "value", inner), "List")
    assert_equal(scoped_type(tree, "value", outer), "String")
    assert_equal(scoped_type(tree, "value", shadow.byte_length() - 2), "Int")
    var issues = quick_errors(shadow, "", lex(shadow))
    assert_equal(len(issues), 1)
    assert_equal(issues[0].line, 6)
    var outline = index_text(shadow, "one.mojo")
    var syms = List[Symbol]()
    var project = List[String]()
    var hover = resolve_hover_symbol(shadow, inner, "one.mojo", "", syms, outline, 5)
    assert_equal(hover[1].line, 3)
    var opts = smart_completions(shadow, outer, "one.mojo", "", project, syms, outline, 6, 30)
    assert_equal(opts[0][0].name, "value")
    assert_equal(opts[0][0].signature, "value: String")
    for option in opts[0]:
        assert_true(option.name != "hidden")
    var sdk = detect_sdk("")
    assert_true(sdk.found)
    var check = LiveCheck()
    var diags = List[Diag]()
    var root = host.fs_temp_dir()
    var path = root + "unsaved.mojo"
    for text in [bad, good, head + "    print(missing)\n"]:
        check.schedule(path, text)
        check.due = 1
        var start = host.time_ms()
        _ = check.poll(sdk, root, diags)
        var temp = check.temp
        assert_true(host.fs_exists(temp))
        while not check.poll(sdk, root, diags):
            if check.job.done:
                print(check.job.cmdline, check.job.output)
                raise Error("No matching diagnostics")
            assert_true(host.time_ms() - start < 35000)
            _ = host.pump(15)
        assert_true(not host.fs_exists(temp) and not host.fs_exists(temp + ".ll"))
        if text == bad:
            var links = List[Diag]()
            var rows = List[Int]()
            var output = format_output("hello\n" + check.job.output + "done", root, True, links, rows)
            assert_equal(output[0], "hello")
            assert_equal(rows[0], 1)
            assert_equal(links[0].line, 3)
            assert_equal(output[1], "Ошибка  " + file_name(temp) + ":3:11")
            assert_equal(output[2], "  В вызове 'replace' не указан обязательный аргумент 'old'")
            assert_equal(output[3], "    s = s.replace()")
            # SDKs with installed sources can add a jump to the real declaration.
            assert_equal(output[len(output) - 1], "done")
            for row in output:
                assert_true(not row.startswith('{"'))
        if text == good:
            for d in diags:
                assert_true(d.severity != 0)
        else:
            assert_true(len(diags) > 0)
            assert_equal(diags[0].path, path)
            assert_equal(diags[0].line, 3)
            assert_equal(diags[0].col, 11)
    check.schedule(path, bad)
    check.due = 1
    _ = check.poll(sdk, root, diags)
    var old = check.temp
    check.schedule(path, good)
    while not check.job.done:
        assert_true(not check.poll(sdk, root, diags))
        assert_true(host.time_ms() - check.job.started_ms < 5000)
    assert_true(not host.fs_exists(old))
    check.close()
    print("Live diagnostics and Russian docs passed")
