"""Session-only history shared by the Find and Replace field implementations."""

from std.collections import List


struct FindHistory(Copyable, Movable):
    var items: List[String]
    var index: Int
    var draft: String

    def __init__(out self):
        self.items = List[String]()
        self.index = -1
        self.draft = ""

    def remember(mut self, value: String):
        self.index = -1
        if value.byte_length() == 0 or value.byte_length() > 4096:
            return
        var recent = List[String]()
        recent.append(value.copy())
        for item in self.items:
            if item != value and len(recent) < 30:
                recent.append(item.copy())
        self.items = recent^

    def browse(mut self, current: String, older: Bool) -> String:
        if self.index >= 0 and self.items[self.index] != current:
            self.index = -1
        if self.index < 0:
            self.draft = current
        if older:
            self.index = min(len(self.items) - 1, self.index + 1)
        else:
            self.index = max(-1, self.index - 1)
        if self.index < 0:
            return self.draft.copy()
        return self.items[self.index].copy()


def missing_group(pattern: String, replacement: String) -> Int:
    """Check numbered references against Scintilla's parenthesized groups."""
    var count = 0
    var i = 0
    var in_class = False
    var class_start = -1
    while i < pattern.byte_length():
        var c = Int(pattern.unsafe_ptr()[unsafe_offset=i])
        if c == 92:  # escaped metacharacter
            i += 1
        elif in_class:
            if c == 93 and i > class_start:
                in_class = False
        elif c == 91:
            in_class = True
            class_start = i + 1
            if class_start < pattern.byte_length() and Int(pattern.unsafe_ptr()[unsafe_offset=class_start]) == 94:
                class_start += 1
        elif c == 40:
            count += 1
        i += 1
    i = 0
    while i + 1 < replacement.byte_length():
        var c = Int(replacement.unsafe_ptr()[unsafe_offset=i])
        if c == 36 or c == 92:
            var following = Int(replacement.unsafe_ptr()[unsafe_offset=i + 1])
            if 48 <= following <= 57 and following - 48 > count:
                return following - 48
            if c == 92 or following == 36 or 48 <= following <= 57:
                i += 1
        i += 1
    return 0
