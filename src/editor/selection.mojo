"""Expand a Scintilla selection through nested source ranges, using UTF-8 byte offsets."""

from std.collections import List
from src.editor.lexer import lex_for_file, ST_COMMENT, ST_STRING
from src.core.util import str_find_from


@fieldwise_init
struct SelectionRange(Copyable, Movable, ImplicitlyCopyable):
    var anchor: Int
    var caret: Int

    def contains(self, a: Int, b: Int) -> Bool:
        return min(self.anchor, self.caret) <= a and max(self.anchor, self.caret) >= b


def _word(c: Int) -> Bool:
    return c == 95 or c >= 128 or 48 <= c <= 57 or 65 <= c <= 90 or 97 <= c <= 122


def _name_start(text: String, end: Int) -> Int:
    var start = end
    while start > 0:
        var c = Int(text.unsafe_ptr()[unsafe_offset=start - 1])
        if not _word(c) and c != 46:
            break
        start -= 1
    return start


def _offer(mut ranges: List[SelectionRange], lo: Int, hi: Int, a: Int, b: Int):
    if a > lo or b < hi or (a == lo and b == hi):
        return
    # Keep only nested candidates. An inner pair of brackets can precede
    # an already recorded string or line when the caret rests on a delimiter.
    var pos = len(ranges)
    while pos > 0 and ranges[pos - 1].contains(a, b):
        if ranges[pos - 1].anchor == a and ranges[pos - 1].caret == b:
            return
        pos -= 1
    var item = SelectionRange(a, b)
    if pos == 0 or item.contains(ranges[pos - 1].anchor, ranges[pos - 1].caret):
        ranges.insert(pos, item)


@fieldwise_init
struct SelectionFrame(Movable, Copyable):
    var ranges: List[SelectionRange]
    var primary: Int

    def matches(self, other: SelectionFrame) -> Bool:
        if self.primary != other.primary or len(self.ranges) != len(other.ranges):
            return False
        for k in range(len(self.ranges)):
            if self.ranges[k].anchor != other.ranges[k].anchor or self.ranges[k].caret != other.ranges[k].caret:
                return False
        return True


struct SelectionHistory(Movable):
    # Each caret has its own chain of enclosing spans. Only the visible set
    # is merged, so shrinking a shared outer range recovers all inner carets.
    var chains: List[List[SelectionRange]]
    var order: List[Int]
    var levels: List[Int]
    var limit: Int
    var origin: Int
    var current: SelectionFrame

    def __init__(out self):
        self.chains = List[List[SelectionRange]]()
        self.order = List[Int]()
        self.levels = List[Int]()
        self.limit = 0
        self.origin = 0
        self.current = SelectionFrame(List[SelectionRange](), 0)

    def _start(self, idx: Int) -> Int:
        var first = self.chains[idx][0]
        return min(first.anchor, first.caret)

    def _lower_bound(self, a: Int) -> Int:
        var left = 0
        var right = len(self.order)
        while left < right:
            var mid = left + (right - left) // 2
            if self._start(self.order[mid]) < a:
                left = mid + 1
            else:
                right = mid
        return left

    def offer(mut self, a: Int, b: Int):
        # Only inspect carets that could be enclosed by this span.
        for k in range(self._lower_bound(a), len(self.order)):
            var idx = self.order[k]
            var lo = self._start(idx)
            if lo > b:
                break
            var initial = self.chains[idx][0]
            var hi = max(initial.anchor, initial.caret)
            _offer(self.chains[idx], lo, hi, a, b)

    def begin(mut self, text: String, path: String, initial: SelectionFrame):
        self = SelectionHistory()
        if initial.primary < 0 or initial.primary >= len(initial.ranges):
            return
        for k in range(len(initial.ranges)):
            var item = initial.ranges[k]
            var lo = min(item.anchor, item.caret)
            var hi = max(item.anchor, item.caret)
            if lo < 0 or hi > text.byte_length():
                self = SelectionHistory()
                return
            var steps = List[SelectionRange]()
            steps.append(item)
            _word_ranges(steps, text, lo, hi)
            self.chains.append(steps^)
            if len(self.order) == 0 or self._start(self.order[len(self.order) - 1]) <= lo:
                self.order.append(k)
            else:
                var pos = self._lower_bound(lo)
                self.order.insert(pos, k)
        _source_ranges(self, text, path)
        _line_ranges(self, text)
        self.offer(0, text.byte_length())
        for k in range(len(self.chains)):
            self.limit = max(self.limit, len(self.chains[k]) - 1)
        self.origin = initial.primary
        self.current = initial.copy()
        self.levels.append(0)

    def _frame(self, depth: Int) -> SelectionFrame:
        var visible = List[SelectionRange]()
        var primary = -1
        var origin = self.origin
        if depth == 0:
            for k in range(len(self.chains)):
                visible.append(self.chains[k][0])
            return SelectionFrame(visible^, origin)
        for idx in self.order:
            var span = self.chains[idx][min(depth, len(self.chains[idx]) - 1)]
            var lo = min(span.anchor, span.caret)
            var hi = max(span.anchor, span.caret)
            var chosen = idx == origin
            var backward = self.chains[idx][0].anchor > self.chains[idx][0].caret
            while len(visible) > 0:
                var prev = visible[len(visible) - 1]
                if max(prev.anchor, prev.caret) <= lo and min(prev.anchor, prev.caret) < lo:
                    break
                if primary == len(visible) - 1:
                    chosen = True
                    backward = prev.anchor > prev.caret
                _ = visible.pop()
                lo = min(lo, min(prev.anchor, prev.caret))
                hi = max(hi, max(prev.anchor, prev.caret))
            if chosen:
                primary = len(visible)
            visible.append(SelectionRange(hi, lo) if backward else SelectionRange(lo, hi))
        return SelectionFrame(visible^, primary)

    def move(mut self, shrink: Bool):
        if len(self.levels) == 0:
            return
        if shrink:
            if len(self.levels) > 1:
                _ = self.levels.pop()
                self.current = self._frame(self.levels[len(self.levels) - 1])
            return
        for depth in range(self.levels[len(self.levels) - 1] + 1, self.limit + 1):
            var candidate = self._frame(depth)
            if not self.current.matches(candidate):
                self.current = candidate^
                self.levels.append(depth)
                return


def _word_ranges(mut ranges: List[SelectionRange], text: String, lo: Int, hi: Int):
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var a = lo
    var b = lo
    while a > 0 and _word(Int(p[unsafe_offset=a - 1])):
        a -= 1
    while b < n and _word(Int(p[unsafe_offset=b])):
        b += 1
    _offer(ranges, lo, hi, a, b)
    if a != b:
        a = _name_start(text, a)
        while b < n and (_word(Int(p[unsafe_offset=b])) or p[unsafe_offset=b] == 46):
            b += 1
        _offer(ranges, lo, hi, a, b)


def _source_ranges(mut history: SelectionHistory, text: String, path: String):
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var lexed = lex_for_file(text, path)
    var opens = List[Int]()
    var token = 0
    var i = 0
    while i < n:
        if token < len(lexed.starts) and Int(lexed.starts[token]) == i:
            var style = Int(lexed.styles[token])
            var end = i + Int(lexed.lengths[token])
            token += 1
            if style == ST_STRING or style == ST_COMMENT:
                if style == ST_STRING and end > i + 1 and p[unsafe_offset=i] == p[unsafe_offset=end - 1]:
                    var quotes = 1
                    if end >= i + 6 and p[unsafe_offset=i] == p[unsafe_offset=i + 1] and p[unsafe_offset=i] == p[unsafe_offset=i + 2]:
                        quotes = 3
                    history.offer(i + quotes, end - quotes)
                history.offer(i, end)
                i = end
                continue
        var c = Int(p[unsafe_offset=i])
        if c == 40 or c == 91 or c == 123:
            opens.append(i)
        elif (c == 41 or c == 93 or c == 125) and len(opens) > 0:
            var left = opens.pop()
            if Int(p[unsafe_offset=left]) == c - (1 if c == 41 else 2):
                history.offer(left + 1, i)
                history.offer(left, i + 1)
                history.offer(_name_start(text, left), i + 1)
        i += 1


def _line_ranges(mut history: SelectionHistory, text: String):
    var headers = List[Int]()
    var indents = List[Int]()
    var start = 0
    var previous_end = 0
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    while start < n:
        var end = str_find_from(text, "\n", start)
        if end < 0:
            end = n
        var a = start
        var b = end
        var indent = 0
        while a < b and (p[unsafe_offset=a] == 32 or p[unsafe_offset=a] == 9):
            indent += 4 if p[unsafe_offset=a] == 9 else 1
            a += 1
        while b > a and p[unsafe_offset=b - 1] <= 32:
            b -= 1
        history.offer(a, b)
        history.offer(start, min(n, end + 1))
        if b > a:
            while len(headers) > 0 and indents[len(indents) - 1] >= indent:
                _ = indents.pop()
                history.offer(headers.pop(), previous_end)
            headers.append(start)
            indents.append(indent)
            previous_end = min(n, end + 1)
        start = end + 1
    while len(headers) > 0:
        history.offer(headers.pop(), previous_end)
