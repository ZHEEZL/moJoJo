"""Round-trip, comparison, bounded local storage and workspace isolation."""
from std.testing import assert_true, assert_equal
from src.compiler.test_batch import TestBatch
from src.compiler.test_history import (
    encode_report, decode_report, compare_reports, list_history, save_report,
    read_report, clear_history, HISTORY_LIMIT,
)
from src.core.paths import join
from src.core.util import str_find, substr
from src.platform import host


def sample(root: String, after: Bool) -> TestBatch:
    var batch = TestBatch()
    batch.root = root
    batch.scan_root = root
    batch.add(join(root, "a\\test_math.mojo"), "--only private-args", root, False)
    batch.add(join(root, "б\\test_math.mojo"), "", root, False)
    var src = "def test_add() raises:\n    pass  # private-code\n"
    batch.current.discover(batch.plan[0].path.copy(), src)
    batch.finish("pass [ 0.001 ] test_add\nskip [ 0.002 ] test_other\n" if after else "fail [ 0.004 ] test_add\nfail [ 0.1 ] test_other\n", 1 if not after else 0, "", "", 0, 0)
    batch.current.discover(batch.plan[1].path.copy(), src)
    batch.finish("[FAIL] test_add\n" if after else "[PASS] test_add\n", 1 if after else 0, "", "", 0, 0)
    return batch^


def main() raises:
    var id = host.history_stamp()
    assert_equal(id.byte_length(), 51)
    var root = "C:\\History test\\" + substr(id, 0, 31)
    var prev = sample(root, False)
    var run = sample(root, True)
    var detail = "ошибка\t100%09\r\nleft: 4\nright: 8"
    run.summary.cases[2].detail = detail
    var ts = "2026-12-31 13:02:10"
    var data = encode_report(run, ts)
    assert_true(str_find(data, "private-code") < 0 and str_find(data, "private-args") < 0)
    var restored = decode_report(data, root)
    assert_true(restored.archived and not restored.can_retry)
    assert_equal(restored.selected, 2)
    assert_equal(restored.summary.cases[2].detail, detail)
    assert_equal(restored.summary.cases[2].line, 1)
    assert_equal(restored.summary.cases[0].duration, "0.001")
    assert_equal(len(restored.rows), 5)
    var retry = restored.retry()
    assert_true(not retry.has_next())
    var broken = decode_report(substr(data, 0, data.byte_length() - 7), root)
    assert_true(not broken.archived)
    var foreign = decode_report(data, root + "2")
    assert_true(not foreign.archived)
    prev.stamp = ts
    compare_reports(restored, prev)
    assert_equal(restored.compared, 2)
    assert_equal(restored.fixes, 1)
    assert_equal(restored.regressions, 1)
    assert_equal(restored.changes[0], 1)
    assert_equal(restored.changes[1], 0)
    assert_equal(restored.changes[2], -1)
    restored.toggle_filter(True)
    assert_equal(len(restored.rows), 4)
    assert_equal(restored.rows[1], 0)
    assert_equal(restored.rows[3], 2)
    restored.toggle_filter(False)
    assert_true(not restored.changes_only)
    assert_equal(len(restored.rows), 2)
    restored.toggle_filter(True)
    prev.summary.cases[1].name = "test_add"
    compare_reports(restored, prev)
    assert_true(not restored.changes_only)
    restored.toggle_filter(True)
    assert_equal(len(restored.rows), 2)
    assert_equal(restored.rows[0], -2)
    assert_equal(restored.compared, 1)
    assert_equal(restored.fixes, 0)
    assert_true(not save_report(restored))
    for i in range(HISTORY_LIMIT + 2):
        run.summary.cases[2].detail = String(i)
        assert_true(save_report(run))
    run.stopped = True
    assert_true(not save_report(run))
    var history = list_history(root)
    assert_equal(len(history), HISTORY_LIMIT)
    assert_equal(len(list_history(root + "2")), 0)
    var latest = read_report(history[0].path, root)
    assert_equal(latest.summary.cases[2].detail, String(HISTORY_LIMIT + 1))
    assert_true(clear_history(root))
    assert_equal(len(list_history(root)), 0)
    print("PASS read-only report, escaped text, comparison, 10-run limit, workspace isolation and cleanup")
