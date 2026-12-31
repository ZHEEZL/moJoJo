"""PyCharm-style Named Run/Test/Build Configurations & Mojo Test Results Parser."""

from std.collections import List
from src.platform import host
from src.core.paths import join, file_name
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr
from src.settings.settings import workspace_key
from src.compiler.runner import quote, run_file_command
from src.core.util import str_find_from, strip_ansi

comptime RC_RUN = 0     # mojo run <script> [args]
comptime RC_TEST = 1    # mojo run <suite> [--only names...]
comptime RC_BUILD = 2   # mojo build <script> -o <exe>


@fieldwise_init
struct RunConfig(Movable, Copyable, ImplicitlyCopyable):
    var name: String
    var kind: Int          # RC_RUN, RC_TEST, RC_BUILD
    var script_path: String
    var args: String
    var work_dir: String
    var release: Bool


@fieldwise_init
struct TestCaseResult(Movable, Copyable, ImplicitlyCopyable):
    var name: String
    var passed: Bool
    var detail: String
    var skipped: Bool
    var duration: String
    var path: String
    var line: Int
    var column: Int


@fieldwise_init
struct TestSummary(Movable, Copyable):
    var passed: Int
    var failed: Int
    var cases: List[TestCaseResult]

    def skipped(self) -> Int:
        return len(self.cases) - self.passed - self.failed


def default_run_configs() -> List[RunConfig]:
    var out = List[RunConfig]()
    out.append(RunConfig("Current File", RC_RUN, "", "", "", False))
    out.append(RunConfig("Current File (Release -O3)", RC_RUN, "", "", "", True))
    out.append(RunConfig("Mojo Tests (Current File)", RC_TEST, "", "", "", False))
    return out^


def _cfg_file_for_project(root: String) -> String:
    if root.byte_length() == 0:
        return ""
    var dir = join(host.fs_config_dir(), "workspaces")
    _ = host.fs_mkdirs(dir)
    return join(dir, workspace_key(root) + ".runs.cfg")


def _esc(s: String) -> String:
    return s.replace("|", " ").replace("\n", " ").replace("\r", "")


def save_run_configs(root: String, configs: List[RunConfig]) -> None:
    var p = _cfg_file_for_project(root)
    if p.byte_length() == 0:
        return
    var out = String()
    for i in range(len(configs)):
        var c = configs[i].copy()
        out += (
            _esc(c.name) + "|"
            + String(c.kind) + "|"
            + _esc(c.script_path) + "|"
            + _esc(c.args) + "|"
            + _esc(c.work_dir) + "|"
            + ("1" if c.release else "0") + "\n"
        )
    _ = host.fs_write(p, out)


def load_run_configs(root: String) -> List[RunConfig]:
    var p = _cfg_file_for_project(root)
    if p.byte_length() == 0 or not host.fs_exists(p):
        return default_run_configs()
    var raw = host.fs_read(p)
    if raw.byte_length() == 0:
        return default_run_configs()
    var out = List[RunConfig]()
    var lines = split_lines(raw)
    for k in range(len(lines)):
        var line = trim_cr(lines[k])
        if line.byte_length() == 0:
            continue
        var parts = List[String]()
        var s = 0
        for i in range(line.byte_length() + 1):
            if i == line.byte_length() or Int(line.unsafe_ptr()[unsafe_offset=i]) == 124:
                parts.append(substr(line, s, i))
                s = i + 1
        if len(parts) >= 6 and parts[0].byte_length() > 0:
            var kd = 0
            try:
                kd = Int(parts[1])
            except e:
                kd = 0
            out.append(RunConfig(parts[0], kd, parts[2], parts[3], parts[4], parts[5] == "1"))
    if len(out) == 0:
        return default_run_configs()
    return out^


def run_config_command(sdk_cmd: String, cfg: RunConfig, active_file: String) -> String:
    """Build exact Windows shell command line for a RunConfig."""
    var target = cfg.script_path if cfg.script_path.byte_length() > 0 else active_file
    var opt = "-O3" if cfg.release else "-O0"
    var extra = (" " + str_strip(cfg.args)) if str_strip(cfg.args).byte_length() > 0 else ""
    if cfg.kind == RC_TEST:
        return run_file_command(sdk_cmd, target, cfg.release) + extra
    if cfg.kind == RC_BUILD:
        var out_exe = target + ".exe"
        return (
            "chcp 65001>nul & " + quote(sdk_cmd) + " build " + quote(target)
            + " -o " + quote(out_exe) + " --diagnostic-format json " + opt + extra
        )
    return (
        "chcp 65001>nul & " + quote(sdk_cmd) + " run " + opt
        + " --diagnostic-format json " + quote(target) + extra
    )


def run_single_test_command(sdk_cmd: String, file_path: String, func_name: String) -> String:
    """TestSuite consumes the test names after the source file."""
    var filt = (" --only " + quote(func_name)) if func_name.byte_length() > 0 else ""
    return run_file_command(sdk_cmd, file_path) + filt


def _read_location(mut case_result: TestCaseResult, line: String):
    if not starts_with(line, "At ") or case_result.line > 0:
        return
    # Locate the extension first so a Windows drive letter is unambiguous.
    var pos = str_find(line, ".mojo:")
    if pos < 3:
        return
    var a = pos + 6
    var b = str_find_from(line, ":", a)
    if b < 0:
        return
    var end = str_find_from(line, ":", b + 1)
    if end < 0:
        return
    try:
        var row = Int(substr(line, a, b))
        var col = Int(substr(line, b + 1, end))
        if row > 0 and col > 0:
            case_result.path = substr(line, 3, pos + 5)
            case_result.line = row
            case_result.column = col
    except:
        return


def parse_test_output(output: String) -> TestSummary:
    """Read std.testing.TestSuite reports and older hand-written runners."""
    var cases = List[TestCaseResult]()
    var passed = 0
    var failed = 0
    var lines = split_lines(strip_ansi(output))
    var native_report = False
    var detail = -1
    for raw in lines:
        var t = str_strip(trim_cr(raw))
        if t.byte_length() == 0:
            continue
        if starts_with(t, "Running ") and str_find(t, " tests for ") > 0:
            # A test can print [PASS] etc. Prefer the actual suite report.
            if not native_report:
                native_report = True
                cases = List[TestCaseResult]()
                passed = 0
                failed = 0
            detail = -1
            continue
        if starts_with(t, "--------") or starts_with(t, "Summary ["):
            detail = -1
            continue
        var name = ""
        var ms = ""
        var ok = False
        var skip = False
        if starts_with(t, "pass [") or starts_with(t, "fail [") or starts_with(t, "skip ["):
            var end = str_find(t, "]")
            if end < 7:
                continue
            ms = str_strip(substr(t, 6, end))
            name = str_strip(substr(t, end + 1, t.byte_length()))
            ok = starts_with(t, "pass")
            skip = starts_with(t, "skip")
        elif not native_report and (
            starts_with(t, "[PASS] ") or starts_with(t, "[FAIL] ") or starts_with(t, "PASS ")
            or starts_with(t, "PASSED ") or starts_with(t, "FAIL ") or starts_with(t, "FAILED ")
        ):
            name = str_strip(substr(t, str_find(t, " ") + 1, t.byte_length()))
            ok = starts_with(t, "P") or starts_with(t, "[P")
        else:
            if detail >= 0 and cases[detail].detail.byte_length() < 8192:
                _read_location(cases[detail], t)
                cases[detail].detail += t + "\n"
            continue
        if name.byte_length() == 0:
            continue
        detail = -1
        if ok:
            passed += 1
        elif not skip:
            failed += 1
            detail = len(cases)
        cases.append(TestCaseResult(name, ok, "", skip, ms, "", 0, 0))
    return TestSummary(passed, failed, cases^)
