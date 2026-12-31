"""Test discovery, real SDK report layout, rerun scopes and temporary suites."""

from std.testing import assert_true, assert_equal
from src.compiler.test_session import TestSession
from src.compiler.test_batch import TestBatch
from src.compiler.run_config import parse_test_output
from src.core.util import str_find
from src.platform import host


def test_batch() raises:
    var batch = TestBatch()
    batch.root = "C:\\Code"
    batch.add("C:\\Code\\a\\test_math.mojo", "", batch.root.copy(), False)
    batch.add("C:\\Code\\b\\test_math.mojo", "", batch.root.copy(), False)
    batch.add("C:\\Code\\broken.mojo", "", batch.root.copy(), False)
    assert_true(not batch.under(batch.root, "C:\\CodeBackup\\test.mojo"))
    assert_true(batch.under("C:\\", "C:\\Code\\test.mojo"))
    var text = "def test_add() raises:\n    pass\ndef test_sub() raises:\n    pass\n"
    batch.current.discover(batch.plan[0].path.copy(), text)
    batch.finish("[PASS] test_add\n[FAIL] test_sub\n", 1, "", "", 0, 0)
    assert_true(batch.has_next())
    batch.current.discover(batch.plan[1].path.copy(), text)
    batch.finish("[FAIL] test_add\n[PASS] test_sub\n", 1, "", "", 0, 0)
    batch.current.discover(batch.plan[2].path.copy(), text)
    batch.finish("error", 1, "compile failed", "C:\\Code\\broken.mojo", 3, 5)
    assert_equal(batch.summary.failed, 3)
    assert_equal(batch.summary.passed, 2)
    assert_equal(batch.summary.cases[4].line, 3)
    assert_equal(batch.groups[0].label, "a\\test_math.mojo")
    assert_equal(batch.groups[1].label, "b\\test_math.mojo")
    assert_equal(len(batch.rows), 8)
    batch.toggle_group(0)
    assert_equal(len(batch.rows), 6)
    batch.failures_only = True
    batch.rebuild_rows()
    assert_equal(len(batch.rows), 5)
    assert_equal(batch.rows[2], 2)
    var failed = batch.retry(True)
    assert_equal(len(failed.plan), 3)
    assert_equal(failed.plan[0].args, "--only \"test_sub\"")
    assert_equal(failed.plan[1].args, "--only \"test_add\"")
    assert_equal(failed.plan[2].args, "")
    var single = batch.retry(False, 2)
    assert_equal(len(single.plan), 1)
    assert_equal(single.plan[0].path, batch.plan[1].path)
    batch.groups[1].target.args = failed.plan[1].args
    var whole = batch.retry(False, -1, 1)
    assert_equal(len(whole.plan), 1)
    assert_equal(whole.plan[0].args, "")
    assert_true(not batch.has_next())
    failed.stopped = True
    assert_true(not failed.has_next())
    var scanner = TestBatch()
    scanner.root = host.get_cwd()
    scanner.scan(scanner.root + "\\tests")
    scanner.poll_discovery(0)
    assert_true(scanner.scanning)
    while scanner.scanning:
        scanner.poll_discovery()
    assert_true(len(scanner.plan) > 0)
    var repeat = scanner.retry()
    assert_true(repeat.scanning)
    print("PASS project discovery, file groups, compiler failure, selective rerun and stop")


def main() raises:
    test_batch()
    assert_true(host.fs_same_path("C:\\test\\src\\..\\main.mojo", "C:/test/Main.mojo"))
    assert_true(not host.fs_same_path("C:\\test\\main.mojo", "C:\\other\\main.mojo"))
    var run = TestSession()
    var path = "C:\\My Project\\test_math.mojo"
    var src = (
        "def test_one() raises:\n    pass\n"
        "def test_two():\n    pass\n"
        "def test_extra():\n    pass\n"
        "def test_params(a: Int): pass\n"
        "struct Example:\n    def test_method(self): pass\n"
        "var doc = \"\"\"\ndef test_fake():\n    pass\n\"\"\"\n"
        "# TestSuite\n"
    )
    run.discover(path, src)
    assert_equal(len(run.functions), 3)
    assert_true(not run.standard)
    assert_equal(run.line_for("test_two"), 3)
    assert_true(str_find(run.harness(), "suite.test[test_extra]()") > 0)
    run.args = "--only test_two"
    var cmd = run.prepare("mojo.cmd", "C:\\My Project")
    assert_true(str_find(cmd, " run -O0 ") > 0)
    assert_true(str_find(cmd, "--only test_two") > 0)
    var temp = run.temp
    assert_true(host.fs_exists(temp))
    var report = (
        "[PASS] unrelated output\n"
        "Running 3 tests for foo.mojo\r\n"
        "  pass [ 0.001 ] test_one\n"
        "  fail [ 2.197 ] test_two\n"
        "     At C:\\My Project\\.\\test_math.mojo:4:13: AssertionError: different values\n"
        "        left: 3\n        right: 4\n"
        "  skip [ 0.001 ] test_extra\n"
        "--------\nSummary [ 2.199 ] 3 tests run: 1 passed , 1 failed , 1 skipped\n"
    )
    run.finish(report)
    assert_true(not host.fs_exists(temp))
    assert_equal(run.summary.passed, 1)
    assert_equal(run.summary.failed, 1)
    assert_equal(run.summary.skipped(), 1)
    assert_equal(run.selected, 1)
    assert_equal(run.summary.cases[1].line, 4)
    assert_equal(run.summary.cases[1].column, 13)
    assert_equal(run.summary.cases[1].path, path)
    assert_true(run.summary.cases[1].detail.startswith("AssertionError: different values"))
    assert_equal(run.summary.cases[1].duration, "2.197")
    assert_equal(run.summary.cases[2].line, 5)
    assert_true(str_find(run.summary.cases[1].detail, "right: 4") > 0)
    assert_equal(run.only_args(), "--only \"test_two\"")
    assert_equal(run.only_args(2), "--only \"test_extra\"")
    run.discover(path, "from std.testing import TestSuite\ndef main():\n    print('TestSuite().run()')\ndef helper():\n    TestSuite().run()\n")
    assert_true(not run.standard)
    run.discover(path, "from std.testing import TestSuite\ndef main() raises:\n    var suite = TestSuite()\n    suite^.run()\n")
    assert_true(run.standard)
    run.discover(path, "from std.testing import TestSuite\n" + src + "def main() raises:\n    TestSuite.discover_tests[__functions_in_module()]().run()\n")
    assert_true(run.standard)
    cmd = run.prepare("mojo.cmd", "")
    assert_equal(run.temp, "")
    assert_true(str_find(cmd, path) > 0)
    run.finish("[FAIL] test_one\n[FAIL] bad & invalid\n[FAIL] test_two\n")
    assert_equal(run.only_args(), "--only \"test_one\" \"test_two\"")
    assert_equal(len(parse_test_output("compilation failed").cases), 0)
    print("PASS TestSuite discovery, skip, assertion location, reruns and cleanup")
