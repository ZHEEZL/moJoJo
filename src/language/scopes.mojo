"""Mojo local bindings and their references, indexed by UTF-8 byte offset.

Logical statements span bracketed continuations. Indented suites own bindings,
so a declaration can hide an outer name without changing its other uses.
"""

from std.collections import Dict, List
from src.core.util import str_strip, substr
from src.editor.lexer import (
    LexResult, lex, is_mojo_keyword, ST_COMMENT, ST_STRING, ST_NUMBER,
)

comptime LOCAL_VAR = 1
comptime LOCAL_PARAM = 2
comptime LOCAL_LOOP = 3
comptime LOCAL_IMPORT = 4
comptime FREE_NAME = -1
comptime MEMBER = -2
comptime ARG_LABEL = -3


def _first(c: Int) -> Bool:
    return c == 95 or 65 <= c <= 90 or 97 <= c <= 122 or c >= 128


def identifier_byte(c: Int) -> Bool:
    return _first(c) or 48 <= c <= 57


def valid_name(word: String) -> Bool:
    if word.byte_length() == 0 or is_mojo_keyword(word) or word == "_" or word == "self" or word == "Self":
        return False
    if not _first(Int(word.unsafe_ptr()[unsafe_offset=0])):
        return False
    for i in range(1, word.byte_length()):
        if not identifier_byte(Int(word.unsafe_ptr()[unsafe_offset=i])):
            return False
    return True


@fieldwise_init
struct _Token(Copyable, Movable, ImplicitlyCopyable):
    var label: String
    var start: Int
    var line: Int
    var depth: Int
    var name: Bool


@fieldwise_init
struct _Block(Copyable, Movable, ImplicitlyCopyable):
    var indent: Int
    var inside_fn: Bool
    var end: Int


@fieldwise_init
struct Local(Copyable, Movable, ImplicitlyCopyable):
    var name: String
    var start: Int
    var line: Int
    var kind: Int
    var signature: String
    var visible: Int
    var block: Int
    var previous: Int


@fieldwise_init
struct Occurrence(Copyable, Movable, ImplicitlyCopyable):
    var name: String
    var start: Int
    var line: Int
    var binding: Int
    var source: Int


@fieldwise_init
struct SourceImport(Copyable, Movable, ImplicitlyCopyable):
    var module: String
    var original: String
    var alias: String
    var start: Int
    var block: Int
    var previous: Int


struct Scopes(Movable):
    var locals: List[Local]
    var names: List[Occurrence]
    var blocks: List[_Block]
    var heads: Dict[String, Int]
    var imports: List[SourceImport]
    var aliases: Dict[String, Int]
    var globals: Dict[String, Int]

    def __init__(out self):
        self.locals = List[Local]()
        self.names = List[Occurrence]()
        self.blocks = List[_Block]()
        self.heads = Dict[String, Int]()
        self.imports = List[SourceImport]()
        self.aliases = Dict[String, Int]()
        self.globals = Dict[String, Int]()

    def lookup(self, name: String, pos: Int) -> Int:
        var idx = self.heads.get(name, -1)
        while idx >= 0:
            if self.locals[idx].visible <= pos < self.blocks[self.locals[idx].block].end:
                return idx
            idx = self.locals[idx].previous
        return FREE_NAME

    def at(self, pos: Int) -> Int:
        """Index into names. Accept a caret just after a word."""
        var lo = 0
        var hi = len(self.names)
        while lo < hi:
            var mid = (lo + hi) // 2
            if self.names[mid].start <= pos:
                lo = mid + 1
            else:
                hi = mid
        var i = lo - 1
        if i >= 0 and pos <= self.names[i].start + self.names[i].name.byte_length():
            return i
        return -1

    def local_at(self, pos: Int) -> Int:
        var i = self.at(pos)
        return self.names[i].binding if i >= 0 else -1

    def is_local(self, idx: Int) -> Bool:
        return idx >= 0 and self.locals[idx].kind != LOCAL_IMPORT

    def positions(self, idx: Int, include_declaration: Bool = True) -> List[Int]:
        var out = List[Int]()
        if idx >= 0:
            for hit in self.names:
                if hit.binding == idx and (include_declaration or hit.start != self.locals[idx].start):
                    out.append(hit.start)
        return out^

    def conflicts(self, idx: Int, proposed: String) -> Bool:
        """Reject both redeclaration and capture of an existing free reference."""
        if idx < 0 or not valid_name(proposed):
            return True
        var start = self.locals[idx].start
        var stop = self.blocks[self.locals[idx].block].end
        if self.lookup(proposed, start) >= 0:
            return True
        for hit in self.names:
            if hit.start >= stop:
                break
            if hit.start >= start and hit.name == proposed and hit.binding >= FREE_NAME:
                return True
        return False

    def _declare(mut self, tok: _Token, kind: Int, block: Int, visible: Int, signature: String) -> Int:
        var index = len(self.locals)
        var prev = self.heads.get(tok.label, -1)
        self.locals.append(Local(tok.label, tok.start, tok.line, kind, signature, visible, block, prev))
        self.heads[tok.label] = index
        return index

    def _import_at(self, name: String, pos: Int) -> Int:
        var idx = self.aliases.get(name, -1)
        while idx >= 0:
            if self.imports[idx].start <= pos < self.blocks[self.imports[idx].block].end:
                return idx
            idx = self.imports[idx].previous
        return -1

    def _record_imports(mut self, tokens: List[_Token], block: Int):
        # Tokens already omit comments and join bracketed physical lines.
        var n = len(tokens)
        var module = String()
        var i = 1
        var direct = tokens[0].label == "from"
        if direct:
            while i < n and tokens[i].label != "import":
                module += tokens[i].label
                i += 1
            i += 1
        while i < n:
            if not tokens[i].name:
                i += 1
                continue
            var pos = tokens[i].start
            var alias = tokens[i].label
            var original = alias if direct else String()
            if not direct:
                module = alias
                while i + 2 < n and tokens[i + 1].label == "." and tokens[i + 2].name:
                    i += 2
                    alias = tokens[i].label
                    module += "." + alias
            i += 1
            if i + 1 < n and tokens[i].label == "as":
                alias = tokens[i + 1].label
                i += 2
            var previous = self.aliases.get(alias, -1)
            self.aliases[alias] = len(self.imports)
            self.imports.append(SourceImport(module, original, alias, pos, block, previous))

    def _statement(mut self, text: String, tokens: List[_Token], mut stack: List[Int], indent: Int, end: Int):
        var n = len(tokens)
        if n == 0:
            return
        while len(stack) > 1 and indent <= self.blocks[stack[len(stack) - 1]].indent:
            var done = stack.pop()
            self.blocks[done].end = tokens[0].start
        var parent = stack[len(stack) - 1]
        var offset = 0
        if n > 1 and (tokens[0].label == "async" or (tokens[0].label == "comptime" and (
            tokens[1].label == "for" or tokens[1].label == "var" or tokens[1].label == "if"
        ))):
            offset = 1
        var first = tokens[offset].label
        var function_header = first == "def" or first == "fn"
        var loop = first == "for"
        var colon = -1
        for j in range(n):
            if tokens[j].depth == 0 and tokens[j].label == ":":
                colon = j
                break
        var block = parent
        if colon >= 0 and (function_header or loop or colon == n - 1):
            block = len(self.blocks)
            self.blocks.append(_Block(indent, function_header or self.blocks[parent].inside_fn, text.byte_length() + 1))
            stack.append(block)
        var importing = first == "from" or first == "import"
        var source_idx = len(self.imports)
        if importing:
            self._record_imports(tokens, parent)
        if parent == 0 and n > offset + 1 and (function_header or first == "struct" or first == "trait" or first == "alias" or first == "enum" or first == "var"):
            self.globals[tokens[offset + 1].label] = tokens[offset + 1].start
        var in_params = False
        var params_done = False
        var expect_param = False
        var targets = self.blocks[parent].inside_fn and (first == "var" or first == "let" or first == "ref" or first == "comptime")
        var loop_target = loop
        for j in range(n):
            var t = tokens[j].copy()
            var prev = tokens[j - 1].label if j > 0 else String()
            var nxt = tokens[j + 1].label if j + 1 < n else String()
            if targets and (t.label == "=" or t.label == ":"):
                targets = False
            if function_header and not params_done and j > offset + 1 and t.depth == 0 and (t.label == "(" or t.label == "[") and (colon < 0 or j < colon):
                in_params = True
                expect_param = True
            if t.depth == 1 and in_params:
                if t.label == ")" or t.label == "]":
                    params_done = t.label == ")"
                    in_params = False
                elif t.label == ",":
                    expect_param = True
            if t.label == "in" and t.depth == 0:
                loop_target = False
            if not t.name:
                continue
            if t.label == "self" and in_params:
                expect_param = False
            if not valid_name(t.label):
                continue
            var owner = FREE_NAME
            if prev == ".":
                owner = MEMBER
            elif in_params and t.depth == 1 and expect_param and block != parent:
                expect_param = False
                var k = j + 1
                while k < n and not (tokens[k].depth == 1 and (
                    tokens[k].label == "," or tokens[k].label == ")" or tokens[k].label == "]" or tokens[k].label == "="
                )):
                    k += 1
                var sig_end = tokens[k].start if k < n else end
                var signature = str_strip(substr(text, t.start, sig_end)) if sig_end - t.start <= 512 else t.label
                owner = self._declare(t, LOCAL_PARAM, block, sig_end, signature)
            elif loop_target and j > offset and block != parent:
                owner = self._declare(t, LOCAL_LOOP, block, tokens[colon].start + 1, "for " + t.label)
            elif prev == "as" and (first == "with" or first == "except") and block != parent:
                owner = self._declare(t, LOCAL_VAR, block, tokens[colon].start + 1, "as " + t.label)
            elif targets and (j == offset + 1 or prev == "(" or prev == ","):
                # The initializer still sees the outer binding.
                var signature = str_strip(substr(text, tokens[0].start, end)) if end - tokens[0].start <= 512 else "var " + t.label
                if prev == "(" or prev == ",":
                    signature = "var " + t.label
                owner = self._declare(t, LOCAL_VAR, parent, end, signature)
            elif t.depth > 0 and nxt == "=" and (prev == "(" or prev == "," or prev == "[") and (j + 2 >= n or tokens[j + 2].label != "="):
                owner = ARG_LABEL
            elif not (j == offset + 1 and (function_header or first == "struct" or first == "trait" or first == "alias")):
                owner = self.lookup(t.label, t.start)
            var source = -1
            if importing:
                owner = FREE_NAME
                if source_idx < len(self.imports) and t.start == self.imports[source_idx].start:
                    source = source_idx
                    source_idx += 1
                elif prev == "as":
                    source = self._import_at(t.label, t.start)
                    if source >= 0:
                        owner = self._declare(t, LOCAL_IMPORT, parent, end, "import " + self.imports[source].module + " as " + t.label)
            elif owner == FREE_NAME or (owner >= 0 and self.locals[owner].kind == LOCAL_IMPORT):
                source = self._import_at(t.label, t.start)
            elif owner == MEMBER and j >= 2 and tokens[j - 2].name:
                var qualifier = tokens[j - 2].label
                if not self.is_local(self.lookup(qualifier, t.start)):
                    source = self._import_at(qualifier, t.start)
            self.names.append(Occurrence(t.label, t.start, t.line, owner, source))


def analyze(text: String, lx: LexResult) -> Scopes:
    """Use the editor's literal/comment spans so text inside strings is opaque."""
    var tree = Scopes()
    var n = text.byte_length()
    tree.blocks.append(_Block(-1, False, n + 1))
    var stack = List[Int]()
    stack.append(0)
    var tokens = List[_Token]()
    var p = text.unsafe_ptr()
    var i = 0
    var span = 0
    var line = 1
    var depth = 0
    var indent = 0
    while i < n:
        var c = Int(p[unsafe_offset=i])
        if c == 10 or (c == 59 and depth == 0):
            if depth == 0:
                tree._statement(text, tokens, stack, indent, i)
                tokens = List[_Token]()
                if c == 10:
                    indent = 0
            if c == 10:
                line += 1
            i += 1
            continue
        if c == 32 or c == 9 or c == 13:
            if len(tokens) == 0 and c != 13:
                indent += 4 if c == 9 else 1
            i += 1
            continue
        while span < len(lx.starts) and Int(lx.starts[span]) < i:
            span += 1
        if span < len(lx.starts) and Int(lx.starts[span]) == i:
            var style = Int(lx.styles[span])
            if style == ST_COMMENT or style == ST_STRING or style == ST_NUMBER:
                var limit = i + Int(lx.lengths[span])
                if style != ST_COMMENT:
                    tokens.append(_Token("", i, line, depth, False))
                while i < limit:
                    if Int(p[unsafe_offset=i]) == 10:
                        line += 1
                    i += 1
                continue
        var start = i
        var name = _first(c)
        i += 1
        if name:
            while i < n and identifier_byte(Int(p[unsafe_offset=i])):
                i += 1
        tokens.append(_Token(substr(text, start, i), start, line, depth, name))
        if c == 40 or c == 91 or c == 123:
            depth += 1
        elif c == 41 or c == 93 or c == 125:
            depth = max(0, depth - 1)
    tree._statement(text, tokens, stack, indent, n)
    return tree^


def local_scopes(text: String) -> Scopes:
    return analyze(text, lex(text))
