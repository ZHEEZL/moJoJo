"""Non-executing diagnostics for the editor's current in-memory Mojo buffer."""

from std.collections import List
from src.compiler.diagnostics import Diag, parse_diagnostics, SEV_ERROR
from src.compiler.runner import Job, empty_job, start_job_direct, start_job, kill_job, poll_job, quote, JOB_CHECK
from src.compiler.sdk import Sdk
from src.core.paths import join, dir_name, path_eq, ext_lower
from src.core.util import str_find, str_find_from, substr
from src.editor.lexer import LexResult, ST_STRING, ST_COMMENT
from src.language.stdlib_db import scoped_type, type_member_symbols
from src.language.scopes import Scopes, analyze
from src.platform import host


def _identifier(c: Int) -> Bool:
    return c == 95 or (48 <= c <= 57) or (65 <= c <= 90) or (97 <= c <= 122)


def quick_errors(text: String, path: String, lx: LexResult) -> List[Diag]:
    if text.byte_length() > 65536 or str_find(text, "()") < 0:
        return List[Diag]()
    return scoped_errors(text, path, lx, analyze(text, lx))


def scoped_errors(text: String, path: String, lx: LexResult, tree: Scopes) -> List[Diag]:
    # Only inspect actual operators, never examples in strings or comments.
    var result = List[Diag]()
    var p = text.unsafe_ptr()
    var line = 1
    var base = 0
    var cursor = 0
    var checked = 0
    if text.byte_length() > 65536 or str_find(text, "()") < 0:
        return result^
    var i = 0
    var dot = -1
    while True:
        dot = str_find_from(text, ".", dot + 1)
        if dot < 0:
            break
        while i < len(lx.styles) and Int(lx.starts[i]) + Int(lx.lengths[i]) <= dot:
            i += 1
        if i < len(lx.styles) and Int(lx.starts[i]) <= dot:
            if Int(lx.styles[i]) == ST_STRING or Int(lx.styles[i]) == ST_COMMENT:
                continue
        var left = dot
        while left > 0 and _identifier(Int(p[unsafe_offset=left - 1])):
            left -= 1
        if left == dot or (left > 0 and Int(p[unsafe_offset=left - 1]) == 46):
            continue
        var end = dot + 1
        while end < text.byte_length() and _identifier(Int(p[unsafe_offset=end])):
            end += 1
        if end + 1 >= text.byte_length() or substr(text, end, end + 2) != "()":
            continue
        var method = substr(text, dot + 1, end)
        # Limit the speculative pass. The compiler checks every call afterwards.
        if checked >= 12:
            break
        checked += 1
        while cursor < dot:
            if Int(p[unsafe_offset=cursor]) == 10:
                line += 1
                base = cursor + 1
            cursor += 1
        var ty = scoped_type(tree, substr(text, left, dot), left)
        var members = type_member_symbols(ty)
        for member in members:
            if member.name != method:
                continue
            var sig = member.signature
            var comma = str_find(sig, "self, ")
            var close = str_find(sig, ")")
            if comma < 0 or close <= comma + 6:
                break
            var args = substr(sig, comma + 6, close)
            var sep = str_find(args, ",")
            var first = substr(args, 0, sep) if sep >= 0 else args
            var colon = str_find(first, ":")
            if colon > 0 and str_find(first, "=") < 0 and not first.startswith("*"):
                var msg = "invalid call to '" + method + "': missing required argument: '" + substr(first, 0, colon) + "'"
                result.append(Diag(path, line, dot + 2 - base, SEV_ERROR, msg, "", 0, 0, 0, 0))
            break
    return result^


struct LiveCheck(Movable, Copyable):
    var job: Job
    var path: String
    var text: String
    var temp: String
    var due: Int
    var stale: Bool

    def __init__(out self):
        self.job = empty_job()
        self.path = ""
        self.text = ""
        self.temp = ""
        self.due = 0
        self.stale = False

    def cancel(mut self):
        self.due = 0
        if not self.job.done and not self.stale:
            self.stale = True
            kill_job(self.job)

    def schedule(mut self, path: String, text: String, enabled: Bool = True):
        self.cancel()
        self.path = path
        self.text = text
        if enabled and text.byte_length() > 0:
            self.due = host.time_ms() + 1000

    def cleanup(mut self):
        if self.temp.byte_length() > 0:
            _ = host.fs_remove(self.temp)
            _ = host.fs_remove(self.temp + ".ll")
            self.temp = ""

    def close(mut self):
        self.cancel()
        if not self.job.done:
            host.proc_close(self.job.id)
            self.job = empty_job()
        self.cleanup()

    def poll(mut self, sdk: Sdk, root: String, mut diags: List[Diag]) -> Bool:
        if not self.job.done:
            if host.time_ms() - self.job.started_ms > 30000 and not self.stale:
                self.cancel()
            if not poll_job(self.job):
                return False
            var source = self.temp
            self.cleanup()
            if self.stale:
                return False
            var parsed = parse_diagnostics(self.job.output, self.job.cwd)
            var current = List[Diag]()
            for d in parsed:
                if path_eq(d.path, source) and d.severity <= 1:
                    var item = d.copy()
                    item.path = self.path
                    current.append(item^)
            # Toolchain errors with no source location must not erase local hints.
            if len(current) == 0 and self.job.exit_code != 0:
                return False
            diags = current^
            return True
        if self.due == 0 or host.time_ms() < self.due or not sdk.found:
            return False
        self.due = 0
        self.stale = False
        self.temp = host.temp_source()
        if self.temp.byte_length() == 0:
            return False
        if not host.fs_write(self.temp, self.text):
            self.cleanup()
            return False
        var folder = dir_name(self.path)
        var cwd = root if root.byte_length() > 0 else host.fs_temp_dir()
        var args = "build --emit llvm -O0 --diagnostic-format json "
        if folder.byte_length() > 0:
            args += "-I " + quote(join(folder, ".")) + " "
        if root.byte_length() > 0 and not path_eq(root, folder):
            args += "-I " + quote(join(root, ".")) + " "
        var native = join(sdk.native_dir, "mojo.exe")
        var exe = sdk.mojo_cmd
        if sdk.native_dir.byte_length() > 0 and host.fs_exists(native) and host.fs_exists(join(sdk.native_dir, "std.mojoc")):
            exe = native
            args += "-I " + quote(sdk.native_dir) + " "
        args += quote(self.temp) + " -o " + quote(self.temp + ".ll")
        if ext_lower(exe) == ".exe":
            self.job = start_job_direct(JOB_CHECK, "", exe, args, cwd)
        else:
            self.job = start_job(JOB_CHECK, "", quote(exe) + " " + args, cwd)
        if self.job.done:
            self.cleanup()
        return False
