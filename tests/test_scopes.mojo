"""Mojo visibility boundaries in live editor text."""

from src.language.scopes import local_scopes, valid_name, MEMBER, ARG_LABEL
from src.editor.lexer import NameScan, lex_names
from src.core.util import str_find
from src.workspace.search import local_usages, find_usages, count_rename_in_project, rename_in_project
from src.language.modules import ModuleMap, original_name
from src.core.paths import join, path_eq
from src.platform import host
from std.collections import Dict
from src.language.index import UsageIndex, word_at


def check(value: Bool, what: String) raises:
    if not value:
        raise Error(what)


def test_imports() raises:
    var root = join(host.fs_temp_dir(), "mojojo_sources_" + String(host.time_ms()))
    check(host.fs_mkdirs(root), "temp module folder")
    var client = join(root, "client.mojo")
    var alpha = join(root, "alpha.mojo")
    var beta = join(root, "beta.mojo")
    var type_code = "struct Point:\n    pass\ndef make():\n    print(Point())\n"
    var source = (
        "from alpha import (\n    Point as Vec,\n)\n"
        "import beta as b\n"
        "def main():\n    print(Vec(), b.Point())\n"
        "def other(Vec: Int):\n    print(Vec)\n"
    )
    check(host.fs_write(client, source) and host.fs_write(alpha, type_code) and host.fs_write(beta, type_code), "test modules")
    var tree = local_scopes(source)
    var modules = ModuleMap(root, client)
    var v = tree.at(str_find(source, "Vec()"))
    var b = tree.at(str_find(source, "b.Point") + 2)
    check(original_name(tree, tree.names[v]) == "Point", "alias origin")
    check(path_eq(modules.origin(tree, tree.names[v]), alpha), "alias file")
    check(path_eq(modules.origin(tree, tree.names[b]), beta), "qualified file")
    check(len(tree.positions(tree.names[v].binding)) == 2, "alias rename skips parameter")
    var counts = UsageIndex()
    counts.root = root
    _ = counts.update(client, source)
    _ = counts.update(alpha, type_code)
    _ = counts.update(beta, type_code)
    check(counts.count("Point", alpha) == 3 and counts.count("Point", beta) == 2, "per-module reference counts")
    var buffers = Dict[String, String]()
    var matches = find_usages(root, "Point", buffers, alpha)
    check(len(matches) == 3, "alias and import and constructor")
    var seen = False
    for hit in matches:
        if path_eq(hit.path, client) and hit.line == 6 and hit.col == 11:
            seen = True
        check(not path_eq(hit.path, beta), "different module excluded")
    check(seen, "alias byte column")
    check(count_rename_in_project(root, "Point", alpha)[0] == 3, "rename preview excludes alias and other module")
    check(rename_in_project(root, "Point", "Vector", alpha) == 3, "targeted rename")
    check(host.fs_read(client) == source.replace("Point as Vec", "Vector as Vec"), "keep alias unchanged")
    check(host.fs_read(beta) == type_code, "other type untouched")
    _ = host.fs_remove(client)
    _ = host.fs_remove(alpha)
    _ = host.fs_remove(beta)
    _ = host.fs_remove_dir(root)


def main() raises:
    test_imports()
    var code = (
        "def first(\r\n"
        "    mut item: List[Tuple[Int, Int]],\r\n"
        "    other: Int = 1,\r\n"
        "):\r\n"
        "    var total = item[0]\r\n"
        "    if other:\r\n"
        "        var item = item[1]\r\n"
        "        print(item, obj.item, item=item)\r\n"
        "    for item in item:\r\n"
        "        print(item)\r\n"
        "    print(item, total, \"item\") # item\r\n"
        "    print(\"\"\"item\r\n"
        "def second(item: Int):\"\"\")\r\n"
        "def second(item: Int):\r\n"
        "    print(item)\r\n"
        "print(item)\r\n"
    )
    var tree = local_scopes(code)
    check(len(tree.locals) == 6, "declarations " + String(len(tree.locals)))
    check(tree.locals[0].signature == "item: List[Tuple[Int, Int]]", "signature")
    check(tree.locals[1].signature == "other: Int", "default value")
    var param = tree.local_at(str_find(code, "item[0]"))
    check(param == 0 and tree.locals[param].line == 2, "parameter")
    check(tree.local_at(str_find(code, "item[1]")) == param, "outer in initializer")
    check(tree.local_at(str_find(code, ".item") + 1) == MEMBER, "member name")
    check(tree.local_at(str_find(code, "item=item")) == ARG_LABEL, "keyword label")
    check(tree.local_at(str_find(code, "item=item") + 5) == 3, "keyword value")
    check(tree.local_at(str_find(code, "item in")) == 4, "loop binding")
    check(tree.local_at(str_find(code, "in item") + 3) == param, "outer iterable")
    check(tree.local_at(str_find(code, "item, total")) == param, "after loop")
    check(tree.at(str_find(code, "# item") + 2) == -1, "comment")
    check(tree.at(str_find(code, "\"item\"") + 1) == -1, "string")
    check(len(tree.positions(param, False)) == 4, "four parameter usages")
    check(len(tree.positions(3, False)) == 2, "two shadow usages")
    check(len(tree.positions(4, False)) == 1, "one loop usage")
    check(len(tree.positions(5, False)) == 1, "one other function usage")
    check(tree.conflicts(param, "other") and tree.conflicts(param, "total"), "capture")
    check(not tree.conflicts(param, "renamed"), "no conflict")
    check(not valid_name("def") and not valid_name("0foo") and not valid_name("a-b"), "invalid names")
    var scan = NameScan()
    _ = lex_names(code, scan)
    var file_map = ModuleMap("", "a.mojo")
    _ = file_map.collect(tree, scan, "item")
    check(len(scan.positions) == 2, "only member and module-level call")
    var text = "fn outer():\n\tvar имя = 0\n\tfn inner():\n\t\tprint(имя)\n\tprint(имя)"
    var nested = local_scopes(text)
    check(len(nested.positions(0, False)) == 2, "UTF-8, tabs and nested function")
    check(nested.local_at(text.byte_length() - 1) == 0, "caret at end of identifier")
    var hits = local_usages("a.mojo", code, tree, 3)
    check(len(hits) == 2 and hits[0].line == 8 and hits[0].col == 15 and hits[1].col == 36, "match locations")
    check(word_at(text, text.byte_length() - 1) == "имя", "Unicode word")
    var usage = UsageIndex()
    _ = usage.update("a.mojo", code)
    check(usage.count("item") == 2 and usage.count("total") == 0, "global count")
    var tuple_src = (
        "def f[T: AnyType](x: T):\n"
        "    var (left, right) = pair(x)\n"
        "    with open(left) as stream:\n"
        "        print(stream, right)\n"
        "    print(stream)\n"
        "    comptime for i in range(2):\n"
        "        print(i)\n"
    )
    var tuples = local_scopes(tuple_src)
    check(len(tuples.locals) == 6, "generic, tuple, context and loop")
    for idx in range(6):
        check(len(tuples.positions(idx, False)) == 1, "reference " + tuples.locals[idx].name)
    check(tuples.local_at(str_find(tuple_src, "stream)")) < 0, "context scope")
    print("PASS local Mojo scopes, parameters, loops, UTF-8 and shadowing")
