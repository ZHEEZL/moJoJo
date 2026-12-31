"""Asynchronous child-process jobs (mojo run / mojo build / built exe)."""

from std.collections import List
from src.platform import host
from src.core.util import substr

comptime JOB_NONE = 0
comptime JOB_RUN_FILE = 1
comptime JOB_BUILD = 2
comptime JOB_RUN_EXE = 3
comptime JOB_CLONE = 4
comptime JOB_EMIT = 5
comptime JOB_INSTALL_SDK = 6
comptime JOB_GIT_OP = 7
comptime JOB_CHECK = 8
comptime JOB_TEST = 9
comptime JOB_DEBUG_BUILD = 10
comptime JOB_DEBUG = 11


@fieldwise_init
struct Job(Movable, Copyable, ImplicitlyCopyable):
    var id: Int
    var kind: Int
    var label: String
    var output: String
    var running: Bool
    var done: Bool
    var exit_code: Int
    var started_ms: Int
    var cmdline: String
    var cwd: String


def empty_job() -> Job:
    return Job(0, JOB_NONE, "", "", False, True, 0, 0, "", "")


def start_job(kind: Int, label: String, cmdline: String, cwd: String) -> Job:
    var id = host.proc_start(cmdline, cwd)
    if id <= 0:
        return Job(0, kind, label, "[moJoJo] failed to start process\n", False, True, -1, 0, cmdline, cwd)
    return Job(id, kind, label, "", True, False, 0, host.time_ms(), cmdline, cwd)


def start_job_direct(kind: Int, label: String, exe: String, args: String, cwd: String) -> Job:
    var id = host.proc_start_direct(exe, args, cwd)
    var disp = quote(exe) + (" " + args if args.byte_length() > 0 else "")
    if id <= 0:
        return Job(0, kind, label, "[moJoJo] failed to start process: " + exe + "\n", False, True, -1, 0, disp, cwd)
    return Job(id, kind, label, "", True, False, 0, host.time_ms(), disp, cwd)


def poll_job(mut job: Job) -> Bool:
    # Returns True when the job just finished (done becomes True this poll).
    if job.done:
        return False
    # Check exit first, then drain the last bytes before closing the pipe.
    # Bound each turn so a continuous writer cannot starve window messages.
    var exited = host.proc_running(job.id) <= 0
    var buf = List[Byte](length=65536, fill=0)
    for _ in range(4):
        var n = host.proc_read(job.id, buf)
        if n <= 0:
            if exited:
                job.running = False
                job.exit_code = host.proc_exit_code(job.id)
                if job.exit_code == -1 and job.output.byte_length() == 0:
                    job.output = "[moJoJo] failed to start process: " + job.cmdline + "\n"
                host.proc_close(job.id)
                job.id = 0
                job.done = True
                return True
            break
        job.output += String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))
        if job.kind == JOB_RUN_FILE or job.kind == JOB_RUN_EXE or job.kind == JOB_TEST:
            trim_console(job)
    return False


def trim_console(mut job: Job):
    # The Run panel formats the scrollback on each redraw.
    var end = job.output.byte_length()
    if end > 262144:
        var start = end - 196608
        while start < end and (Int(job.output.unsafe_ptr()[unsafe_offset=start]) & 192) == 128:
            start += 1
        var tail = substr(job.output, start, end)
        job.output = "[moJoJo] ...\n" + tail


def kill_job(mut job: Job) -> None:
    if job.id > 0 and not job.done:
        host.proc_kill(job.id)
        job.running = False


def quote(s: String) -> String:
    return "\"" + s + "\""


def run_file_command(sdk_cmd: String, file_path: String, release: Bool = False) -> String:
    # JSON diagnostics: the parser reads file/line/column/message from them.
    # The flag must come BEFORE the file: after it, mojo run passes it to the
    # program as an argument.
    return (
        "chcp 65001>nul & " + quote(sdk_cmd) + " run " + ("-O3" if release else "-O0") + " --diagnostic-format json "
        + quote(file_path)
    )


def build_command(sdk_cmd: String, file_path: String, out_exe: String, release: Bool) -> String:
    var cmd = (
        "chcp 65001>nul & " + quote(sdk_cmd) + " build " + quote(file_path)
        + " -o " + quote(out_exe) + " --diagnostic-format json"
    )
    if release:
        cmd += " -O3"
    else:
        cmd += " -O0 -g1"
    return cmd


def debug_build_command(sdk_cmd: String, file_path: String, out_exe: String) -> String:
    return (
        "chcp 65001>nul & " + quote(sdk_cmd) + " build " + quote(file_path)
        + " -o " + quote(out_exe) + " --diagnostic-format json -O0 -g2 -Xlinker /DEBUG"
    )


def emit_command(sdk_cmd: String, file_path: String, out_path: String, is_asm: Bool) -> String:
    var mode = "asm" if is_asm else "llvm"
    return (
        "chcp 65001>nul & " + quote(sdk_cmd) + " build " + quote(file_path)
        + " --emit " + mode + " --diagnostic-format json -O2 -o " + quote(out_path)
    )


def clone_command(url: String, target: String) -> String:
    return "chcp 65001>nul & git clone -- " + quote(url) + " " + quote(target)


def install_sdk_command(script_path: String) -> String:
    if script_path.byte_length() > 0 and host.fs_exists(script_path):
        return (
            "chcp 65001>nul & powershell -NoProfile -ExecutionPolicy Bypass -File "
            + quote(script_path)
        )
    # Inline fallback when script file isn't adjacent to the executable
    return (
        "chcp 65001>nul & powershell -NoProfile -ExecutionPolicy Bypass -Command "
        + quote(
            "Write-Host '[moJoJo] Checking WSL2 + Pixi for Mojo SDK...'; "
            + "if (Get-Command wsl.exe -ErrorAction SilentlyContinue) { "
            + "wsl.exe -e bash -lc 'export PATH=$HOME/.pixi/bin:$PATH; command -v pixi || curl -fsSL https://pixi.sh/install.sh | sh; "
            + "mkdir -p ~/.mojojo-sdk && cd ~/.mojojo-sdk && ([ -f pixi.toml ] || pixi init . -c https://conda.modular.com/max -c conda-forge) && pixi add mojo && pixi run mojo --version' "
            + "} else { Write-Host 'WSL2 not found. Run: wsl --install -d Ubuntu'; exit 2 }"
        )
    )


def copy_runtime_dlls(native_dir: String, out_dir: String) -> Int:
    if native_dir.byte_length() == 0:
        return 0
    var names = List[String]()
    names.append("Compilation.dll")
    names.append("CompilerRT.dll")
    names.append("Globals.dll")
    names.append("LLVMSupport.dll")
    names.append("RuntimeGlobals.dll")
    var copied = 0
    for k in range(len(names)):
        var src = native_dir + "\\" + names[k]
        var dst = out_dir + "\\" + names[k]
        if host.fs_exists(src) and host.fs_copy(src, dst):
            copied += 1
    return copied
