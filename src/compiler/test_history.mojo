"""Bounded, read-only TestSuite reports in the local workspace profile."""

from std.collections import Dict, List
from src.compiler.run_config import TestCaseResult
from src.compiler.test_batch import TestBatch, TestGroup, TestRef
from src.core.paths import join, path_eq
from src.core.util import split_lines, substr
from src.platform import host
from src.settings.settings import workspace_key

comptime HISTORY_LIMIT = 10
comptime MAX_REPORT = 524288


def _field(s: String) -> String:
    return s.replace("%", "%25").replace("\t", "%09").replace("\n", "%0A").replace("\r", "%0D")


def _fields(line: String) -> List[String]:
    var parts = split_lines(line.replace("\t", "\n"))
    for i in range(len(parts)):
        var value = parts[i].replace("%0D", "\r").replace("%0A", "\n").replace("%09", "\t").replace("%25", "%")
        parts[i] = value^
    return parts^


def _number(text: String) -> Int:
    if text.byte_length() > 9:
        return -1
    try:
        return Int(text)
    except:
        return -1


def encode_report(batch: TestBatch, stamp: String) -> String:
    # Do not persist the source, launch commands, arguments or full stdout.
    if batch.stopped or batch.archived or len(batch.groups) == 0 or batch.has_next():
        return ""
    var data = "MJR1\t" + _field(batch.root) + "\t" + _field(batch.scan_root) + "\t" + stamp
    data += "\t" + String(batch.unreadable) + "\t" + String(len(batch.summary.cases)) + "\n"
    for i in range(len(batch.groups)):
        ref group = batch.groups[i]
        data += "F\t" + _field(group.target.path) + "\n"
        for j in range(group.first, group.end):
            ref item = batch.summary.cases[j]
            data += ("P" if item.passed else ("S" if item.skipped else "F!")) + "\t" + _field(item.name)
            data += "\t" + _field(item.duration) + "\t" + _field(item.path)
            data += "\t" + String(item.line) + "\t" + String(item.column) + "\t" + _field(item.detail) + "\n"
            if data.byte_length() > MAX_REPORT:
                return ""
    return data


def decode_report(data: String, root: String) -> TestBatch:
    var batch = TestBatch()
    if data.byte_length() == 0 or data.byte_length() > MAX_REPORT or not data.endswith("\n"):
        return batch^
    var lines = split_lines(data)
    var header = _fields(lines[0])
    if len(header) != 6 or header[0] != "MJR1" or not path_eq(header[1], root):
        return batch^
    batch.root = root
    batch.scan_root = header[2]
    batch.stamp = header[3]
    batch.unreadable = _number(header[4])
    if batch.unreadable < 0 or batch.stamp.byte_length() != 19:
        return TestBatch()
    var group = -1
    for i in range(1, len(lines) - 1):
        var fields = _fields(lines[i])
        var index = len(batch.summary.cases)
        if len(fields) == 2 and fields[0] == "F":
            if fields[1].byte_length() == 0 or (group >= 0 and batch.groups[group].first == index):
                return TestBatch()
            group += 1
            batch.add(fields[1], "", root, False)
            var title = batch.label(fields[1])
            batch.groups.append(TestGroup(batch.plan[group].copy(), title, index, index, 0, False, "", ""))
            continue
        if group < 0 or len(fields) != 7 or fields[1].byte_length() == 0:
            return TestBatch()
        var passed = fields[0] == "P"
        var skipped = fields[0] == "S"
        var line = _number(fields[4])
        var col = _number(fields[5])
        if line < 0 or col < 0 or (not passed and not skipped and fields[0] != "F!"):
            return TestBatch()
        if passed:
            batch.summary.passed += 1
        elif not skipped:
            batch.summary.failed += 1
            batch.groups[group].failed += 1
            batch.has_errors = True
            if batch.selected < 0:
                batch.selected = index
        batch.summary.cases.append(TestCaseResult(fields[1], passed, fields[6], skipped, fields[2], fields[3], line, col))
        batch.refs.append(TestRef(group, ""))
        batch.groups[group].end += 1
    if group < 0 or batch.groups[group].end == batch.groups[group].first or len(batch.summary.cases) != _number(header[5]):
        return TestBatch()
    batch.archived = True
    batch.rebuild_rows()
    return batch^


def _case_key(batch: TestBatch, i: Int) -> String:
    var path = batch.groups[batch.refs[i].group].target.path
    return path.replace("/", "\\").lower() + "\t" + batch.summary.cases[i].name


def compare_reports(mut current: TestBatch, previous: TestBatch):
    # Only compare tests executed in both runs. Missing, skipped and ambiguous
    # entries do not establish either a regression or a fix.
    var states = Dict[String, Int]()
    for i in range(len(previous.summary.cases)):
        ref item = previous.summary.cases[i]
        var key = _case_key(previous, i)
        var state = 0 if item.skipped else (1 if item.passed else -1)
        states[key] = 0 if key in states else state
    if current.changes_only:
        current.toggle_filter(True)
    current.regressions = 0
    current.fixes = 0
    current.compared = 0
    current.baseline = previous.stamp
    current.changes = List[Int](length=len(current.summary.cases), fill=0)
    var counts = Dict[String, Int]()
    for i in range(len(current.summary.cases)):
        var key = _case_key(current, i)
        counts[key] = counts.get(key, 0) + 1
    for i in range(len(current.summary.cases)):
        ref item = current.summary.cases[i]
        var key = _case_key(current, i)
        var before = states.get(key, 0)
        if item.skipped or before == 0 or counts.get(key, 0) != 1:
            continue
        current.compared += 1
        if item.passed and before < 0:
            current.changes[i] = 1
            current.fixes += 1
        elif not item.passed and before > 0:
            current.changes[i] = -1
            current.regressions += 1


@fieldwise_init
struct HistoryEntry(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var stamp: String
    var label: String
    var scope: String
    var passed: Int
    var failed: Int
    var skipped: Int


def history_folder(root: String) -> String:
    return join(join(host.fs_config_dir(), "test-history"), workspace_key(root))


def _report_paths(root: String) -> List[String]:
    var paths = List[String]()
    var folder = history_folder(root)
    if root.byte_length() == 0 or not host.fs_is_dir(folder):
        return paths^
    var listing = host.fs_list_local(folder)
    if not listing[0]:
        return paths^
    var lines = split_lines(listing[1])
    for i in range(len(lines) - 1, -1, -1):
        ref line = lines[i]
        if line.byte_length() != 37 or not line.startswith("F\t") or not line.endswith(".mjr"):
            continue
        var valid = True
        for j in range(2, 33):
            var c = Int(line.unsafe_ptr()[unsafe_offset=j])
            if (j == 22 and c != 45) or (j != 22 and (c < 48 or c > 57)):
                valid = False
                break
        if valid:
            paths.append(join(folder, substr(line, 2, line.byte_length())))
    return paths^


def save_report(batch: TestBatch) -> Bool:
    var stamp = host.history_stamp()
    if stamp.byte_length() != 51 or batch.root.byte_length() == 0:
        return False
    var data = encode_report(batch, substr(stamp, 32, 51))
    if data.byte_length() == 0:
        return False
    var folder = history_folder(batch.root)
    var path = join(folder, substr(stamp, 0, 31) + ".mjr")
    if not host.fs_mkdirs(folder) or not host.fs_write(path, data):
        return False
    var paths = _report_paths(batch.root)
    for i in range(HISTORY_LIMIT, len(paths)):
        _ = host.fs_remove(paths[i])
    return True


def read_report(path: String, root: String) -> TestBatch:
    if host.fs_size(path) > MAX_REPORT:
        return TestBatch()
    return decode_report(host.fs_read(path), root)


def list_history(root: String) -> List[HistoryEntry]:
    var entries = List[HistoryEntry]()
    var paths = _report_paths(root)
    for i in range(min(HISTORY_LIMIT, len(paths))):
        var batch = read_report(paths[i], root)
        if not batch.archived:
            continue
        var title = batch.groups[0].label.copy()
        if batch.scan_root.byte_length() > 0:
            title = "" if path_eq(batch.scan_root, root) else batch.label(batch.scan_root) + "\\"
        elif len(batch.groups) > 1:
            title += "  + " + String(len(batch.groups) - 1)
        # A caption such as "math.mojo + 2" need not uniquely identify a run.
        var scope = batch.scan_root
        if scope.byte_length() == 0:
            for target in batch.plan:
                scope += "\t" + target.path
        entries.append(HistoryEntry(paths[i], batch.stamp, title, workspace_key(scope), batch.summary.passed, batch.summary.failed, batch.summary.skipped()))
    return entries^


def clear_history(root: String) -> Bool:
    var ok = True
    var files = _report_paths(root)
    for f in files:
        if not host.fs_remove(f):
            ok = False
    return ok
