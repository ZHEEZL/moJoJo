from std.testing import assert_true, assert_false, assert_equal
from src.compiler.runner import JOB_RUN_FILE, start_job_direct, start_job, poll_job, kill_job, run_file_command, debug_build_command
from src.platform import host
from src.core.util import str_find


def main() raises:
    assert_true(str_find(run_file_command("mojo.cmd", "main.mojo"), " run -O0 ") >= 0)
    assert_true(str_find(run_file_command("mojo.cmd", "main.mojo", True), " run -O3 ") >= 0)
    var debug = debug_build_command("mojo.cmd", "some path\\main.mojo", "debug build\\mojojo_debug.exe")
    assert_true(str_find(debug, " build \"some path\\main.mojo\"") > 0)
    assert_true(str_find(debug, " -o \"debug build\\mojojo_debug.exe\"") > 0)
    assert_true(str_find(debug, "-O0 -g2 -Xlinker /DEBUG") > 0)
    var cwd = host.fs_temp_dir()
    var job = start_job(JOB_RUN_FILE, "test", "echo first & ping -n 2 127.0.0.1 >nul & echo last & exit /b 7", cwd)
    var live = False
    while not job.done:
        _ = poll_job(job)
        if not job.done and str_find(job.output, "first") >= 0 and str_find(job.output, "last") < 0:
            live = True
        assert_true(host.time_ms() - job.started_ms < 10000)
    assert_true(live)
    assert_equal(job.exit_code, 7)
    assert_true(str_find(job.output, "last") >= 0)
    assert_false(poll_job(job))
    var flood = start_job(JOB_RUN_FILE, "flood", "(for /L %i in (1,1,16000) do @echo abcdefghijklmnopqrstuvwxyz) & echo final-marker", cwd)
    while not flood.done:
        _ = poll_job(flood)
        assert_true(flood.output.byte_length() <= 262144)
        assert_true(host.time_ms() - flood.started_ms < 15000)
    assert_equal(flood.exit_code, 0)
    assert_true(str_find(flood.output, "final-marker") >= 0)
    var slow = start_job(JOB_RUN_FILE, "stop", "ping -n 30 127.0.0.1", cwd)
    assert_true(slow.running)
    kill_job(slow)
    while not slow.done:
        _ = poll_job(slow)
        assert_true(host.time_ms() - slow.started_ms < 5000)
    assert_true(slow.exit_code != 0)
    # Native startup is asynchronous. A missing executable must reach a
    # terminal state and leave the process slot reusable.
    for _ in range(10):
        var missing = start_job_direct(JOB_RUN_FILE, "missing", cwd + "mojojo-missing-test.exe", "", cwd)
        var started = host.time_ms()
        while not missing.done:
            _ = poll_job(missing)
            assert_true(host.time_ms() - started < 5000)
        assert_equal(missing.exit_code, -1)
        assert_true(str_find(missing.output, "failed to start") >= 0)
    print("Runner tests passed")
