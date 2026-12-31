"""Mojo source breakpoints, paused frames, locals and side-effect-free watches."""

from std.collections import List
from src.platform import host
from src.core.paths import join, path_eq
from src.core.util import split_lines, str_strip, substr, str_find
from src.settings.settings import workspace_key
from src.language.scopes import identifier_byte

comptime RESUME = 1
comptime OVER = 2
comptime INTO = 3
comptime OUT = 4
comptime FRAME = 5
comptime STOP = 6


@fieldwise_init
struct Breakpoint(Copyable, Movable, ImplicitlyCopyable):
    var path: String
    var line: Int
    var enabled: Bool
    var suspend: Bool
    var temporary: Bool
    var rule: String
    var log: String
    var marker: Int


def point(path: String, line: Int) -> Breakpoint:
    return Breakpoint(path, line, True, True, False, "", "", -1)


def find_point(points: List[Breakpoint], path: String, line: Int) -> Int:
    for i in range(len(points)):
        if line == points[i].line and (path_eq(path, points[i].path) or host.fs_same_path(path, points[i].path)):
            return i
    return -1


@fieldwise_init
struct Frame(Copyable, Movable, ImplicitlyCopyable):
    var path: String
    var line: Int
    var name: String


@fieldwise_init
struct Local(Copyable, Movable, ImplicitlyCopyable):
    var name: String
    var kind: String
    var value: String


def _number(s: String) -> Int:
    try:
        return Int(s)
    except:
        return -1


def _lookup(locals: List[Local], name: String) -> String:
    for item in locals:
        if item.name == name:
            return item.value
    return ""


@fieldwise_init
struct WatchParser(Movable):
    var text: String
    var pos: Int

    def peek(mut self) -> Int:
        while self.pos < self.text.byte_length():
            var c = Int(self.text.unsafe_ptr()[unsafe_offset=self.pos])
            if c != 32 and c != 9:
                return c
            self.pos += 1
        return 0

    def word(mut self, name: String) -> Bool:
        var end = self.pos + name.byte_length()
        if substr(self.text, self.pos, end) != name:
            return False
        return end == self.text.byte_length() or not identifier_byte(Int(self.text.unsafe_ptr()[unsafe_offset=end]))

    def expression(mut self, locals: List[Local], level: Int = 0, syntax: Bool = False) raises -> Int:
        var c = self.peek()
        var result: Int
        if c == 40:
            self.pos += 1
            result = self.expression(locals, 0, syntax)
            if self.peek() != 41:
                raise Error(")")
            self.pos += 1
        elif c == 45 or c == 43:
            self.pos += 1
            result = self.expression(locals, 6, syntax)
            if c == 45:
                result = -result
        elif self.word("not"):
            self.pos += 3
            result = 1 if self.expression(locals, 2, syntax) == 0 else 0
        else:
            var start = self.pos
            while self.pos < self.text.byte_length() and identifier_byte(Int(self.text.unsafe_ptr()[unsafe_offset=self.pos])):
                self.pos += 1
            if start == self.pos:
                raise Error("operand")
            var token = substr(self.text, start, self.pos)
            if c >= 48 and c <= 57:
                result = Int(token)
            elif token == "True" or token == "False":
                result = 1 if token == "True" else 0
            elif token == "or" or token == "and":
                raise Error("operand")
            elif syntax:
                result = 1
            else:
                var value = _lookup(locals, token)
                if value == "True" or value == "False":
                    result = 1 if value == "True" else 0
                else:
                    result = Int(value)
        var compared = False
        while True:
            var op = self.peek()
            var priority = 0
            var size = 1
            if op == 42 or op == 37:
                priority = 5
            elif op == 43 or op == 45:
                priority = 4
            elif op == 60 or op == 62 or op == 61 or op == 33:
                priority = 3
                if self.pos + 1 < self.text.byte_length() and Int(self.text.unsafe_ptr()[unsafe_offset=self.pos + 1]) == 61:
                    size = 2
                elif op == 61 or op == 33:
                    raise Error("comparison")
            elif op == 97 and self.word("and"):
                priority = 2
                size = 3
            elif op == 111 and self.word("or"):
                priority = 1
                size = 2
            if priority <= level:
                break
            self.pos += size
            var skip = syntax or (op == 97 and result == 0) or (op == 111 and result != 0)
            var other = self.expression(locals, priority, skip)
            if priority == 3:
                if compared:
                    raise Error("chained comparison")
                compared = True
                var yes = False
                if op == 60:
                    yes = result <= other if size == 2 else result < other
                elif op == 62:
                    yes = result >= other if size == 2 else result > other
                elif op == 61:
                    yes = result == other
                else:
                    yes = result != other
                result = 1 if yes else 0
            elif op == 97:
                result = 1 if result != 0 and other != 0 else 0
            elif op == 111:
                result = 1 if result != 0 or other != 0 else 0
            elif op == 42:
                result *= other
            elif op == 37:
                if syntax:
                    result = 1
                elif other == 0:
                    raise Error("modulo zero")
                elif other == -1:
                    result = 0
                else:
                    result %= other
            elif op == 43:
                result += other
            else:
                result -= other
        return result


def valid_expr(expr: String) -> Bool:
    if expr.byte_length() > 128 or str_find(expr, "\n") >= 0 or str_find(expr, "\r") >= 0 or str_find(expr, "\t") >= 0:
        return False
    var parser = WatchParser(expr, 0)
    try:
        _ = parser.expression(List[Local](), 0, True)
        return parser.peek() == 0 and parser.pos == expr.byte_length()
    except:
        return False


def condition(locals: List[Local], expr: String) -> Int:
    if expr.byte_length() == 0:
        return 1
    if expr.byte_length() > 128:
        return -1
    var parser = WatchParser(expr, 0)
    try:
        var result = parser.expression(locals)
        if parser.peek() == 0 and parser.pos == expr.byte_length():
            return 1 if result != 0 else 0
    except:
        pass
    return -1


def evaluate(locals: List[Local], expr: String) -> String:
    if expr.byte_length() == 0 or expr.byte_length() > 128:
        return "?"
    var value = _lookup(locals, expr)
    if value.byte_length() > 0:
        return value
    var parser = WatchParser(expr, 0)
    try:
        var result = parser.expression(locals)
        if parser.peek() == 0:
            return String(result)
    except:
        pass
    return "?"


struct Debugger(Movable):
    var points: List[Breakpoint]
    var frames: List[Frame]
    var locals: List[Local]
    var watches: List[String]
    var buffer: List[Byte]
    var muted: Bool
    var hit: Bool
    var config: String
    var folder: String
    var paused: Bool
    var selected: Int
    var frame_scroll: Int
    var var_scroll: Int
    var cancelled: Bool
    var message: String

    def __init__(out self):
        self.points = List[Breakpoint]()
        self.frames = List[Frame]()
        self.locals = List[Local]()
        self.watches = List[String]()
        self.buffer = List[Byte]()
        self.muted = False
        self.hit = False
        self.config = ""
        self.folder = ""
        self.paused = False
        self.selected = 0
        self.frame_scroll = 0
        self.var_scroll = 0
        self.cancelled = False
        self.message = ""

    def reset_frame(mut self):
        self.paused = False
        self.hit = False
        self.selected = 0
        self.frames = List[Frame]()
        self.locals = List[Local]()
        self.var_scroll = 0
        self.frame_scroll = 0

    def load(mut self, root: String):
        self.reset_frame()
        self.message = ""
        self.points = List[Breakpoint]()
        self.watches = List[String]()
        self.muted = False
        self.hit = False
        self.config = ""
        if root.byte_length() == 0:
            return
        self.config = join(host.fs_config_dir(), "debug-" + workspace_key(root) + ".cfg")
        if not host.fs_exists(self.config) or host.fs_size(self.config) > 262144:
            return
        var lines = split_lines(host.fs_read(self.config))
        for line in lines:
            var pos = str_find(line, "\t")
            if pos <= 0:
                continue
            var key = substr(line, 0, pos)
            var data = substr(line, pos + 1, line.byte_length())
            if key == "W":
                if data.byte_length() > 0 and data.byte_length() <= 128:
                    self.watches.append(data.copy())
            elif _number(key) > 0 and data.byte_length() > 0:
                self.points.append(point(data, _number(key)))
            elif key == "B":
                var fields = split_lines(data.replace("\t", "\n"))
                if len(fields) != 5 or _number(fields[0]) <= 0 or fields[4].byte_length() == 0:
                    continue
                var flags = _number(fields[1])
                if flags < 0 or flags > 7 or fields[2].byte_length() > 128 or fields[3].byte_length() > 128:
                    continue
                self.points.append(Breakpoint(fields[4], _number(fields[0]), (flags & 1) != 0, (flags & 2) != 0, (flags & 4) != 0, fields[2], fields[3], -1))

    def specs(self) -> String:
        var out = ""
        if not self.muted:
            for p in self.points:
                if p.enabled:
                    out += String(p.line) + "\t" + p.path + "\n"
        return out

    def save(self):
        if self.config.byte_length() == 0:
            return
        var content = ""
        for p in self.points:
            var flags = (1 if p.enabled else 0) + (2 if p.suspend else 0) + (4 if p.temporary else 0)
            content += "B\t" + String(p.line) + "\t" + String(flags) + "\t" + p.rule + "\t" + p.log + "\t" + p.path + "\n"
        for watch in self.watches:
            content += "W\t" + watch + "\n"
        _ = host.fs_write(self.config, content)

    def toggle_point(mut self, path: String, line: Int, logging: Bool = False, expr: String = ""):
        var index = find_point(self.points, path, line)
        if index >= 0:
            _ = self.points.pop(index)
        else:
            var bp = point(path, line)
            if logging:
                bp.suspend = False
                if valid_expr(expr):
                    bp.log = expr.copy()
            self.points.append(bp^)
        self.save()

    def on_hit(mut self) -> Tuple[Bool, String, Bool]:
        # Return whether to suspend, a console message and whether to resync.
        if not self.hit or not self.paused:
            return (True, "", False)
        var frame = self.frames[0].copy()
        var index = find_point(self.points, frame.path, frame.line)
        if index < 0 or self.muted or not self.points[index].enabled:
            return (False, "", False)
        var bp = self.points[index].copy()
        var status = condition(self.locals, bp.rule)
        if status < 0:
            return (True, "?", False)
        if status == 0:
            return (False, "", False)
        var log = ""
        if not bp.suspend or bp.log.byte_length() > 0:
            log = "[" + bp.path + ":" + String(bp.line) + "]"
            if bp.log.byte_length() > 0:
                log += " " + bp.log + " = " + evaluate(self.locals, bp.log)
            log += "\n"
        if bp.temporary:
            _ = self.points.pop(index)
            self.save()
        return (bp.suspend, log, bp.temporary)

    def toggle_watch(mut self, expr: String):
        var name = str_strip(expr)
        if name.byte_length() == 0 or name.byte_length() > 128 or str_find(name, "\n") >= 0 or str_find(name, "\r") >= 0:
            return
        for i in range(len(self.watches)):
            if self.watches[i] == name:
                _ = self.watches.pop(i)
                self.save()
                return
        self.watches.append(name.copy())
        self.var_scroll = 0
        self.save()

    def snapshot(mut self, text: String):
        self.reset_frame()
        var rows = split_lines(text)
        for line in rows:
            var parts = split_lines(line.replace("\t", "\n"))
            if line == "H":
                self.hit = True
            elif len(parts) == 2 and parts[0] == "P":
                self.selected = _number(parts[1])
            elif len(parts) == 4 and parts[0] == "F":
                self.frames.append(Frame(parts[3], _number(parts[1]), parts[2]))
            elif len(parts) == 4 and parts[0] == "V":
                self.locals.append(Local(parts[1], parts[2], parts[3]))
        self.paused = self.selected >= 0 and self.selected < len(self.frames)

    def cleanup(mut self):
        # Only remove the files this session builds or stages.
        if self.folder.byte_length() == 0:
            return
        _ = host.debug_cleanup(self.folder)
        self.folder = ""
