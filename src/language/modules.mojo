"""Resolve imported Mojo declarations for navigation and reference searches."""

from std.collections import Dict, List
from src.core.paths import join, dir_name
from src.core.util import substr
from src.editor.lexer import NameScan
from src.language.scopes import Scopes, Occurrence, MEMBER, FREE_NAME, ARG_LABEL
from src.platform import host


def resolve_module(root: String, path: String, module: String) -> String:
    var base = dir_name(path)
    if base.byte_length() == 0:
        base = root
    var dots = 0
    while dots < module.byte_length() and Int(module.unsafe_ptr()[unsafe_offset=dots]) == 46:
        dots += 1
    for _ in range(1, dots):
        var parent = dir_name(base)
        if parent.byte_length() > 0:
            base = parent
    var rel = substr(module, dots, module.byte_length()).replace(".", "\\")
    if rel.byte_length() == 0:
        return base
    for folder in [base, root, dir_name(root)]:
        if folder.byte_length() == 0:
            continue
        var target = join(folder, rel)
        if host.fs_exists(target + ".mojo"):
            return target + ".mojo"
        if host.fs_is_dir(target):
            return target
        if dots > 0:
            break
    return ""


def source_module(tree: Scopes, hit: Occurrence) -> String:
    if hit.source < 0:
        return ""
    var item = tree.imports[hit.source].copy()
    if hit.binding == MEMBER and item.original.byte_length() > 0:
        return item.module + ("" if item.module.endswith(".") else ".") + item.original
    return item.module


def original_name(tree: Scopes, hit: Occurrence) -> String:
    if hit.source >= 0 and hit.binding != MEMBER:
        var name = tree.imports[hit.source].original
        if name.byte_length() > 0:
            return name
    return hit.name


struct ModuleMap(Movable):
    """Resolve each referenced module at most once per buffer pass."""
    var root: String
    var path: String
    var cache: Dict[String, String]

    def __init__(out self, root: String, path: String):
        self.root = root
        self.path = path
        self.cache = Dict[String, String]()

    def origin(mut self, tree: Scopes, hit: Occurrence) -> String:
        if hit.source >= 0:
            var module = source_module(tree, hit)
            if module not in self.cache:
                var resolved = resolve_module(self.root, self.path, module)
                if resolved.byte_length() > 0 and host.fs_is_dir(resolved):
                    resolved = join(resolved, "__init__.mojo")
                self.cache[module] = resolved
            return self.cache.get(module, "")
        if hit.binding == FREE_NAME and hit.name in tree.globals:
            return self.path
        return ""

    def collect(mut self, tree: Scopes, mut scan: NameScan, query: String = "", target: String = "") -> Dict[String, Int]:
        """Keep a total and a per-declaration count, or collect matching offsets."""
        var i = 0
        var results = List[Int]()
        var counts = Dict[String, Int]()
        for pos in scan.positions:
            while i < len(tree.names) and tree.names[i].start < pos:
                i += 1
            if i >= len(tree.names) or tree.names[i].start != pos:
                continue
            if tree.is_local(tree.names[i].binding) or tree.names[i].binding == ARG_LABEL:
                continue
            var hit = tree.names[i].copy()
            var name = original_name(tree, hit)
            if query.byte_length() > 0 and name != query:
                continue
            var origin = self.origin(tree, hit)
            if query.byte_length() > 0:
                if target.byte_length() == 0 or origin.byte_length() == 0 or target.lower() == origin.lower():
                    results.append(pos)
            else:
                counts[name] = counts.get(name, 0) + 1
                var key = origin.lower() + "|" + name
                counts[key] = counts.get(key, 0) + 1
        scan.positions = results^
        return counts^
