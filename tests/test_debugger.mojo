"""Mojo debug snapshot decoding, watches, and per-project breakpoints."""
from std.testing import assert_equal, assert_true
from src.compiler.debugger import Debugger, evaluate, condition, valid_expr
from src.platform import host
from src.core.paths import join
from src.core.util import substr


def main() raises:
    var d = Debugger()
    var path = "C:\\Test Project\\main.mojo"
    var root = "C:\\test-debugger-" + host.history_stamp()
    d.load(root)
    d.toggle_point(path, 7)
    d.toggle_point(path, 4)
    d.toggle_point(path, 7)
    d.toggle_watch("left + right * 2")
    d.toggle_watch("unused")
    d.toggle_watch("unused")
    var b = Debugger()
    b.load(root)
    assert_equal(len(b.points), 1)
    assert_equal(b.points[0].line, 4)
    assert_equal(len(b.watches), 1)
    b.snapshot("P\t1\nF\t4\ttotal\tmain.mojo\nF\t9\tmain\tmain.mojo\nV\tleft\tInt\t13\nV\tright\tInt\t8\n")
    assert_true(b.paused)
    assert_equal(b.frames[b.selected].name, "main")
    assert_equal(evaluate(b.locals, b.watches[0]), "29")
    assert_equal(evaluate(b.locals, "(left + right) * 2"), "42")
    assert_equal(evaluate(b.locals, "-left+right"), "-5")
    assert_equal(evaluate(b.locals, "missing"), "?")
    assert_equal(evaluate(b.locals, "foo()"), "?")
    assert_equal(evaluate(b.locals, "left=0"), "?")
    assert_equal(evaluate(b.locals, "left"), "13")
    assert_equal(condition(b.locals, "left % 2 == 1 and right >= 8"), 1)
    assert_equal(condition(b.locals, "(left - right) * 2 < 9 or right != 8"), 0)
    assert_equal(condition(b.locals, "left == 0 and missing > 1"), 0)
    assert_equal(condition(b.locals, "not (left == 12)"), 1)
    assert_equal(condition(b.locals, "unknown"), -1)
    assert_equal(condition(b.locals, "left % 0"), -1)
    assert_true(not valid_expr("x = 1"))
    assert_true(not valid_expr("x < 2 < 3"))
    assert_true(not valid_expr("f()"))
    assert_true(valid_expr("i >= 2 and i % 2 == 0"))
    b.points[0].rule = "n == 3"
    b.points[0].log = "n * 2"
    b.points[0].temporary = True
    b.points[0].suspend = False
    b.save()
    d.load(root)
    assert_equal(d.points[0].rule, "n == 3")
    d.muted = True
    assert_equal(d.specs(), "")
    d.muted = False
    assert_equal(d.specs(), "4\t" + path + "\n")
    var head = "P\t0\nF\t4\ttotal\t" + path + "\n"
    d.snapshot(head + "H\n")
    assert_equal(d.on_hit()[1], "?")
    d.snapshot(head + "V\tn\tInt\t2\nH\n")
    assert_true(not d.on_hit()[0])
    assert_equal(len(d.points), 1)
    d.snapshot(head + "V\tn\tInt\t3\n")
    assert_true(d.on_hit()[0])
    d.snapshot(head + "V\tn\tInt\t3\nH\n")
    var decision = d.on_hit()
    assert_true(not decision[0] and decision[2])
    assert_equal(decision[1], "[" + path + ":4] n * 2 = 6\n")
    d.load(root)
    assert_equal(len(d.points), 0)
    assert_true(host.fs_write(d.config, "7\t" + path + "\n"))
    d.load(root)
    assert_equal(d.specs(), "7\t" + path + "\n")
    b.snapshot("P\t900\nF\t2\tbad\tmain.mojo\n")
    assert_true(not b.paused)
    assert_true(host.fs_remove(d.config))
    var folder = join(host.fs_temp_dir(), "mojojo-debug-test-" + substr(host.history_stamp(), 0, 31))
    assert_true(host.debug_mkdir(folder))
    assert_true(not host.debug_mkdir(folder))
    var marker = join(folder, "keep.txt")
    var artifact = join(folder, "mojojo_debug.pdb")
    assert_true(host.fs_write(marker, "keep me"))
    assert_true(host.fs_write(artifact, "sample"))
    assert_true(not host.debug_cleanup(folder))
    assert_true(not host.fs_exists(artifact))
    assert_equal(host.fs_read(marker), "keep me")
    assert_true(host.fs_remove(marker))
    assert_true(host.fs_remove_dir(folder))
    print("PASS debugger frames, watch evaluation and breakpoint persistence")
