"""Cancellable project discovery and file-scoped Mojo TestSuite execution."""

from std.collections import List
from src.compiler.run_config import TestCaseResult, TestSummary
from src.compiler.test_session import TestSession
from src.core.paths import dir_name, file_name, ext_lower, join, path_eq
from src.core.util import split_lines, str_find, strip_bom, substr, trim_cr
from src.platform import host
from src.workspace.project import is_hidden_entry
from src.workspace.search import MAX_FILE_BYTES


@fieldwise_init
struct TestTarget(Copyable, Movable):
    var path: String
    var args: String
    var cwd: String
    var release: Bool


@fieldwise_init
struct TestGroup(Movable):
    var target: TestTarget
    var label: String
    var first: Int
    var end: Int
    var failed: Int
    var collapsed: Bool
    var rerun: String
    var source: String


@fieldwise_init
struct TestRef(Movable, Copyable, ImplicitlyCopyable):
    var group: Int
    var args: String


struct TestBatch(Movable):
    var root: String
    var scan_root: String
    var folders: List[String]
    var candidates: List[String]
    var cursor: Int
    var scanning: Bool
    var unreadable: Int
    var plan: List[TestTarget]
    var current: TestSession
    var groups: List[TestGroup]
    var summary: TestSummary
    var refs: List[TestRef]
    var rows: List[Int]
    var selected: Int
    var scroll: Int
    var failures_only: Bool
    var stopped: Bool
    var console: String
    var has_errors: Bool
    var can_retry: Bool
    var archived: Bool
    var changes_only: Bool
    var stamp: String
    var baseline: String
    var changes: List[Int]
    var fixes: Int
    var regressions: Int
    var compared: Int

    def __init__(out self):
        self.root = ""
        self.scan_root = ""
        self.folders = List[String]()
        self.candidates = List[String]()
        self.cursor = 0
        self.scanning = False
        self.unreadable = 0
        self.plan = List[TestTarget]()
        self.current = TestSession()
        self.groups = List[TestGroup]()
        self.summary = TestSummary(0, 0, List[TestCaseResult]())
        self.refs = List[TestRef]()
        self.rows = List[Int]()
        self.selected = -1
        self.scroll = 0
        self.failures_only = False
        self.stopped = False
        self.console = ""
        self.has_errors = False
        self.can_retry = False
        self.archived = False
        self.changes_only = False
        self.stamp = ""
        self.baseline = ""
        self.changes = List[Int]()
        self.fixes = 0
        self.regressions = 0
        self.compared = 0

    def add(mut self, path: String, args: String, cwd: String, release: Bool):
        self.plan.append(TestTarget(path, args, cwd, release))

    def scan(mut self, folder: String):
        self.scan_root = folder
        self.folders.append(folder.copy())
        self.scanning = True

    def _list_folder(mut self, folder: String):
        var listing = host.fs_list_local(folder)
        if not listing[0]:
            self.unreadable += 1
            return
        var entries = split_lines(listing[1])
        # Directories use a stack. Visit sibling folders in the same order as Project.
        for i in range(len(entries) - 1, -1, -1):
            var line = trim_cr(entries[i])
            if line.byte_length() < 3:
                continue
            var name = substr(line, 2, line.byte_length())
            if is_hidden_entry(name.lower()):
                continue
            if line.startswith("D\t"):
                self.folders.append(join(folder, name))
        for line in entries:
            if line.startswith("F\t"):
                var name = trim_cr(substr(line, 2, line.byte_length()))
                if not is_hidden_entry(name) and ext_lower(name) == ".mojo":
                    self.candidates.append(join(folder, name))

    def poll_discovery(mut self, budget_ms: Int = 6):
        """Yield after a few milliseconds so Stop can cancel before any test runs."""
        var start = host.time_ms()
        while self.scanning and not self.stopped:
            if self.cursor < len(self.candidates):
                var path = self.candidates[self.cursor].copy()
                self.cursor += 1
                var size = host.fs_size(path)
                if size > MAX_FILE_BYTES or size < 0:
                    self.unreadable += 1
                elif size > 0 and host.fs_is_binary(path) == 0:
                    var src = strip_bom(host.fs_read(path))
                    if str_find(src, "test_") >= 0 or str_find(src, "TestSuite") >= 0:
                        var file = TestSession()
                        file.discover(path, src)
                        if len(file.functions) > 0 or file.standard:
                            self.add(path, "", self.root.copy(), False)
            elif len(self.folders) > 0:
                var folder = self.folders.pop()
                self._list_folder(folder)
            else:
                self.scanning = False
                self.candidates = List[String]()
            if host.time_ms() - start >= budget_ms:
                break

    def grouped(self) -> Bool:
        return self.scan_root.byte_length() > 0 or len(self.plan) > 1

    def under(self, folder: String, path: String) -> Bool:
        if folder.byte_length() == 0:
            return False
        var n = folder.byte_length()
        if path.byte_length() <= n or not path_eq(substr(path, 0, n), folder):
            return False
        var c = Int(path.unsafe_ptr()[unsafe_offset=n])
        return c == 92 or c == 47 or folder.endswith("\\") or folder.endswith("/")

    def label(self, path: String) -> String:
        if self.under(self.root, path):
            var prefix = self.root if self.root.endswith("\\") or self.root.endswith("/") else self.root + "\\"
            return substr(path, prefix.byte_length(), path.byte_length())
        return file_name(path)

    def prepare(mut self, sdk: String) -> String:
        var index = len(self.groups)
        self.current = TestSession()
        self.current.cwd = self.plan[index].cwd
        self.current.args = self.plan[index].args
        self.current.release = self.plan[index].release
        var path = self.plan[index].path.copy()
        self.current.discover(path, strip_bom(host.fs_read(path)))
        if not self.current.standard and len(self.current.functions) == 0:
            return ""
        return self.current.prepare(sdk, self.root)

    def cleanup(mut self):
        self.current.cleanup()

    def has_next(self) -> Bool:
        return not self.stopped and len(self.groups) < len(self.plan)

    def finish(mut self, output: String, code: Int, error: String, error_path: String, line: Int, col: Int):
        self.current.finish(output)
        if self.stopped:
            return
        var group = len(self.groups)
        var target = self.plan[group].copy()
        var title = self.label(target.path)
        var first = len(self.summary.cases)
        var failed = self.current.summary.failed
        var retry = self.current.failed_args.copy()
        for i in range(len(self.current.summary.cases)):
            var item = self.current.summary.cases[i].copy()
            var args = ""
            if self.current.line_for(item.name) > 0:
                args = "--only \"" + item.name + "\""
            self.refs.append(TestRef(group, args))
            self.summary.cases.append(item)
        self.summary.passed += self.current.summary.passed
        if len(self.current.summary.cases) == 0 or (code != 0 and failed == 0):
            # Represent a compiler/launcher failure as a selectable file error.
            # Never claim a clean run when no TestSuite report was received.
            var path = error_path if error_path.byte_length() > 0 else target.path
            self.summary.cases.append(TestCaseResult(file_name(target.path), False, error, False, "", path, line, col))
            self.refs.append(TestRef(group, ""))
            failed += 1
            retry = target.args
        self.summary.failed += failed
        self.has_errors = self.has_errors or failed > 0 or code != 0
        if failed > 0:
            self.can_retry = True
            if self.selected < 0:
                self.selected = first + max(0, self.current.selected)
        self.groups.append(TestGroup(target^, title, first, len(self.summary.cases), failed, False, retry, self.current.source))
        if self.grouped():
            self.console += "\n--- " + title + " ---\n" + output + "\n"
            if self.console.byte_length() > 262144:
                var end = self.console.byte_length()
                var start = end - 196608
                while start < end and (Int(self.console.unsafe_ptr()[unsafe_offset=start]) & 192) == 128:
                    start += 1
                self.console = "[moJoJo] ...\n" + substr(self.console, start, end)
        self.rebuild_rows()

    def rebuild_rows(mut self):
        # Negative rows encode a collapsible file header. Positive/zero rows
        # index the combined summary and stay stable as the filter changes.
        self.rows = List[Int]()
        for i in range(len(self.groups)):
            ref group = self.groups[i]
            if self.failures_only and group.failed == 0:
                continue
            if self.changes_only:
                var changed = False
                for j in range(group.first, group.end):
                    if j < len(self.changes) and self.changes[j] != 0:
                        changed = True
                        break
                if not changed:
                    continue
            if self.grouped():
                self.rows.append(-1 - i)
                if group.collapsed:
                    continue
            for k in range(group.first, group.end):
                if self.failures_only and (self.summary.cases[k].passed or self.summary.cases[k].skipped):
                    continue
                if self.changes_only and (k >= len(self.changes) or self.changes[k] == 0):
                    continue
                self.rows.append(k)

    def toggle_filter(mut self, changes: Bool):
        self.changes_only = changes and not self.changes_only
        self.failures_only = not changes and not self.failures_only
        self.scroll = 0
        self.rebuild_rows()
        if self.archived and (self.changes_only or self.failures_only):
            var first = -1
            for row in self.rows:
                if row == self.selected and row >= 0:
                    return
                if row >= 0 and first < 0:
                    first = row
            self.selected = first

    def toggle_group(mut self, group: Int):
        if group >= 0 and group < len(self.groups):
            self.groups[group].collapsed = not self.groups[group].collapsed
            self.rebuild_rows()

    def group_for(self, path: String, source: String) -> Int:
        for i in range(len(self.groups)):
            if path_eq(self.groups[i].target.path, path) and self.groups[i].source == source:
                return i
        return -1

    def retry(self, failed_only: Bool = False, case_index: Int = -1, file_index: Int = -1) -> Self:
        var next = Self()
        if self.archived:
            return next^
        next.root = self.root
        if case_index >= 0:
            if case_index < len(self.refs) and self.refs[case_index].args.byte_length() > 0:
                var target = self.groups[self.refs[case_index].group].target.copy()
                target.args = self.refs[case_index].args
                next.plan.append(target^)
        elif file_index >= 0:
            if file_index < len(self.groups):
                var target = self.groups[file_index].target.copy()
                target.args = ""
                next.plan.append(target^)
        elif failed_only:
            for i in range(len(self.groups)):
                ref group = self.groups[i]
                if group.failed > 0:
                    var target = group.target.copy()
                    # If a file failed to compile, retry its original invocation.
                    if group.rerun.byte_length() > 0:
                        target.args = group.rerun
                    next.plan.append(target^)
        elif self.scan_root.byte_length() > 0:
            next.scan(self.scan_root)
        else:
            next.plan = self.plan.copy()
        return next^
