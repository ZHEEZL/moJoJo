"""Discover Mojo tests, run TestSuite and preserve the original target for reruns."""

from std.collections import List
from src.compiler.run_config import TestSummary, TestCaseResult, parse_test_output
from src.compiler.runner import quote
from src.core.paths import dir_name, file_name, join, path_eq, stem, ext_lower
from src.core.util import substr, str_find, starts_with, bytes_to_string, split_lines, str_strip
from src.editor.lexer import lex, ST_STRING, ST_COMMENT
from src.language.index import Symbol, SYM_FUNC, index_text
from src.language.scopes import valid_name
from src.platform import host


def is_test_function(sym: Symbol) -> Bool:
    if sym.kind != SYM_FUNC or sym.depth != 0 or not starts_with(sym.name, "test_"):
        return False
    var sig = sym.signature.replace(" ", "").replace("\t", "")
    return str_find(sig, sym.name + "()") >= 0 and str_find(sig, "->") < 0


def _suite_entry(code: String, main_line: Int) -> Bool:
    # Importing TestSuite in an ordinary program must never cause its main
    # to run during project discovery. Inspect the masked main body only.
    var lines = split_lines(code)
    var constructs = False
    var runs = False
    for i in range(main_line - 1, len(lines)):
        ref line = lines[i]
        if str_strip(line).byte_length() == 0:
            continue
        if i >= main_line and not line.startswith(" ") and not line.startswith("\t"):
            break
        var compact = line.replace(" ", "").replace("\t", "")
        if str_find(compact, "TestSuite(") >= 0 or str_find(compact, "TestSuite.discover_tests") >= 0:
            constructs = True
        if str_find(compact, ".run(") >= 0:
            runs = True
    return constructs and runs


struct TestSession(Movable):
    var path: String
    var cwd: String
    var args: String
    var release: Bool
    var temp: String
    var functions: List[Symbol]
    var standard: Bool
    var source: String
    var summary: TestSummary
    var selected: Int
    var scroll: Int
    var failures_only: Bool
    var stopped: Bool
    var failed_args: String

    def __init__(out self):
        self.path = ""
        self.cwd = ""
        self.source = ""
        self.args = ""
        self.release = False
        self.temp = ""
        self.functions = List[Symbol]()
        self.standard = False
        self.summary = TestSummary(0, 0, List[TestCaseResult]())
        self.selected = -1
        self.scroll = 0
        self.failures_only = False
        self.stopped = False
        self.failed_args = ""

    def discover(mut self, path: String, text: String):
        self.path = path
        self.source = text
        self.functions = List[Symbol]()
        self.standard = False
        if ext_lower(path) != ".mojo":
            return
        # Blank comments and strings before indexing. In particular, a closing
        # triple quote in an assigned literal must not hide the rest of the file.
        var tokens = lex(text)
        var has_suite = False
        var main_line = 0
        var code = List[Byte](length=text.byte_length(), fill=32)
        var offset = 0
        for i in range(len(tokens.starts)):
            var a = Int(tokens.starts[i])
            var b = a + Int(tokens.lengths[i])
            if tokens.styles[i] == ST_STRING or tokens.styles[i] == ST_COMMENT:
                while offset < b:
                    var ch = text.unsafe_ptr()[unsafe_offset=offset]
                    if offset < a or ch == 10 or ch == 13:
                        code[offset] = ch
                    offset += 1
            elif b - a == 9 and substr(text, a, b) == "TestSuite":
                has_suite = True
        for i in range(offset, text.byte_length()):
            code[i] = text.unsafe_ptr()[unsafe_offset=i]
        var masked = bytes_to_string(code)
        var symbols = index_text(masked, path)
        for sym in symbols:
            if sym.kind == SYM_FUNC and sym.depth == 0 and sym.name == "main":
                main_line = sym.line
            if is_test_function(sym) and valid_name(sym.name) and self.line_for(sym.name) == 0:
                self.functions.append(sym.copy())
        self.standard = has_suite and main_line > 0 and _suite_entry(masked, main_line)

    def line_for(self, name: String) -> Int:
        for sym in self.functions:
            if sym.name == name:
                return sym.line
        return 0

    def harness(self) -> String:
        var module = stem(file_name(self.path))
        if not valid_name(module) or len(self.functions) == 0:
            return ""
        var code = "from std.testing import TestSuite\nfrom " + module + " import (\n"
        for sym in self.functions:
            code += "    " + sym.name + ",\n"
        code += ")\n\ndef main() raises:\n    var suite = TestSuite()\n"
        for sym in self.functions:
            code += "    suite.test[" + sym.name + "]()\n"
        return code + "    suite^.run()\n"

    def prepare(mut self, sdk: String, root: String) -> String:
        var source = self.path
        if not self.standard:
            var code = self.harness()
            if code.byte_length() == 0:
                return ""
            self.temp = host.temp_source()
            if self.temp.byte_length() == 0 or not host.fs_write(self.temp, code):
                self.cleanup()
                return ""
            source = self.temp
        var cmd = "chcp 65001>nul & " + quote(sdk) + " run " + ("-O3" if self.release else "-O0")
        cmd += " --diagnostic-format json"
        var folder = dir_name(self.path)
        if folder.byte_length() > 0:
            cmd += " -I " + quote(join(folder, "."))
        if root.byte_length() > 0 and not path_eq(folder, root):
            cmd += " -I " + quote(join(root, "."))
        cmd += " " + quote(source)
        if self.args.byte_length() > 0:
            cmd += " " + self.args
        return cmd

    def cleanup(mut self):
        if self.temp.byte_length() > 0:
            _ = host.fs_remove(self.temp)
            self.temp = ""

    def finish(mut self, output: String):
        self.cleanup()
        self.summary = parse_test_output(output)
        self.selected = -1
        self.scroll = 0
        for i in range(len(self.summary.cases)):
            ref result = self.summary.cases[i]
            if result.line > 0:
                # Strip the SDK's location before resolving relative paths or
                # dot components. The UI renders its own clickable source link.
                var prefix = "At " + result.path + ":" + String(result.line) + ":" + String(result.column) + ": "
                if result.detail.startswith(prefix):
                    var detail = substr(result.detail, prefix.byte_length(), result.detail.byte_length())
                    result.detail = detail^
            if result.line == 0:
                result.line = self.line_for(result.name)
                result.column = 1
                result.path = self.path
            elif not (result.path.byte_length() > 1 and Int(result.path.unsafe_ptr()[unsafe_offset=1]) == 58) and not result.path.startswith("\\\\"):
                result.path = join(self.cwd, result.path)
            if result.path != self.path and host.fs_same_path(result.path, self.path):
                result.path = self.path
            if self.selected < 0 and not result.passed and not result.skipped:
                self.selected = i
        self.failed_args = self.only_args()

    def only_args(self, idx: Int = -1) -> String:
        var args = ""
        for i in range(len(self.summary.cases)):
            ref result = self.summary.cases[i]
            if (idx >= 0 and idx != i) or (idx < 0 and (result.skipped or result.passed)):
                continue
            # Never interpolate arbitrary output from a test into the command.
            if valid_name(result.name) and self.line_for(result.name) > 0:
                args += " " + quote(result.name)
        if args.byte_length() == 0:
            return ""
        return "--only" + args
