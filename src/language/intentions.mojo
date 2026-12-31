"""PyCharm / CLion-style Context Actions (`Alt+Enter`) & Optimize Imports/Includes (`Ctrl+Alt+O`).

Supports Mojo / Python as well as the full C / C++ / Header family
(`.c`, `.h`, `.cpp`, `.cc`, `.cxx`, `.c++`, `.hpp`, `.hh`, `.hxx`, `.h++`,
`.ipp`, `.inl`, `.tpp`, `.cu`, `.cuh`, `.m`, `.mm`).
"""

from std.collections import List
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr, spaces
from src.core.paths import path_eq, ext_lower, file_name
from src.compiler.diagnostics import Diag
from src.language.index import word_at


def ends_with(s: String, suf: String) -> Bool:
    var sn = s.byte_length()
    var fn_ = suf.byte_length()
    if fn_ > sn:
        return False
    return substr(s, sn - fn_, sn) == suf

# Mojo / shared intention kinds
comptime INT_FIXIT = 0
comptime INT_AUTO_IMPORT = 1
comptime INT_TOGGLE_DEF_FN = 2
comptime INT_ADD_DOCSTRING = 3
comptime INT_OPTIMIZE_IMPORTS = 4
comptime INT_WRAP_TRY = 5
comptime INT_QUICK_REPLACE_LINE = 6
comptime INT_MOJO_INVERT_IF = 7
comptime INT_MOJO_ADD_TYPE = 8
comptime INT_MOJO_ADD_RETURN_NONE = 9

# C / C++ / Header intention kinds
comptime INT_C_AUTO_INCLUDE = 10
comptime INT_C_ADD_PRAGMA_ONCE = 11
comptime INT_C_ADD_HEADER_GUARD = 12
comptime INT_C_CONVERT_GUARD = 13
comptime INT_C_WRAP_EXTERN_C = 14
comptime INT_C_TOGGLE_INCLUDE_STYLE = 15
comptime INT_C_ADD_DOXYGEN = 16
comptime INT_C_USE_NULLPTR = 17
comptime INT_C_INVERT_IF = 18
comptime INT_C_WRAP_TRY = 19
comptime INT_C_WRAP_IF = 20
comptime INT_C_WRAP_IFDEF = 21
comptime INT_C_SPLIT_DECL = 22
comptime INT_C_GEN_BODY = 23
comptime INT_C_OPTIMIZE_INCLUDES = 24


@fieldwise_init
struct Intention(Movable, Copyable, ImplicitlyCopyable):
    var title: String
    var subtitle: String
    var kind: Int
    var payload: String   # e.g. import/include statement, "<line1>|<new_line>", or fix text
    var diag_idx: Int     # index in diags when this action fixes a diagnostic (>= 0)


def is_quickfix_intention(it: Intention) -> Bool:
    """True when the intention directly fixes a compiler/static diagnostic."""
    return it.kind == INT_FIXIT or it.diag_idx >= 0


def intention_subtitle_is_code(it: Intention) -> Bool:
    """True when the subtitle carries code/diff preview rather than human prose."""
    if (
        it.kind == INT_AUTO_IMPORT
        or it.kind == INT_C_AUTO_INCLUDE
        or it.kind == INT_C_ADD_HEADER_GUARD
        or it.kind == INT_C_CONVERT_GUARD
        or it.kind == INT_MOJO_ADD_TYPE
    ):
        return True
    if it.kind == INT_QUICK_REPLACE_LINE:
        return (
            str_find(it.subtitle, " → ") >= 0
            or starts_with(it.subtitle, "def ")
            or starts_with(it.subtitle, "fn ")
            or starts_with(it.subtitle, "var ")
        )
    return False


# ---------------------------------------------------------------------------
# Language / file-type helpers
# ---------------------------------------------------------------------------

def is_c_family_path(path: String) -> Bool:
    if path.byte_length() == 0:
        return False
    var ext = ext_lower(path)
    return (
        ext == ".c"
        or ext == ".h"
        or ext == ".cpp"
        or ext == ".cc"
        or ext == ".cxx"
        or ext == ".c++"
        or ext == ".hpp"
        or ext == ".hh"
        or ext == ".hxx"
        or ext == ".h++"
        or ext == ".ipp"
        or ext == ".inl"
        or ext == ".tpp"
        or ext == ".cu"
        or ext == ".cuh"
        or ext == ".m"
        or ext == ".mm"
    )


def is_c_header_path(path: String) -> Bool:
    if path.byte_length() == 0:
        return False
    var ext = ext_lower(path)
    return (
        ext == ".h"
        or ext == ".hpp"
        or ext == ".hh"
        or ext == ".hxx"
        or ext == ".h++"
        or ext == ".ipp"
        or ext == ".inl"
        or ext == ".tpp"
        or ext == ".cuh"
    )


def is_pure_c_file(path: String, text: String) -> Bool:
    var ext = ext_lower(path)
    if ext == ".c" or ext == ".m":
        return True
    if ext == ".h":
        # Treat .h as C++ if it contains obvious C++ constructs; otherwise pure C.
        if (
            str_find(text, "std::") >= 0
            or str_find(text, "namespace ") >= 0
            or str_find(text, "class ") >= 0
            or str_find(text, "template<") >= 0
            or str_find(text, "template <") >= 0
            or str_find(text, "nullptr") >= 0
            or str_find(text, "constexpr") >= 0
            or str_find(text, "#include <vector>") >= 0
            or str_find(text, "#include <string>") >= 0
            or str_find(text, "#include <memory>") >= 0
            or str_find(text, "#include <cstdio>") >= 0
        ):
            return False
        return True
    return False


def _is_mojo_or_py_path(path: String) -> Bool:
    if path.byte_length() == 0:
        return True
    var ext = ext_lower(path)
    return ext == ".mojo" or ext == ".🔥" or ext == ".py" or ext == ".pyi"


def _is_ident_byte(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _indent_count(line: String) -> Int:
    var col = 0
    for i in range(line.byte_length()):
        var c = Int(line.unsafe_ptr()[i])
        if c == 32:
            col += 1
        elif c == 9:
            col += 4
        else:
            break
    return col


def _sort_strings(mut arr: List[String]) -> None:
    var n = len(arr)
    for i in range(n):
        for j in range(i + 1, n):
            if arr[j] < arr[i]:
                var tmp = arr[i]
                arr[i] = arr[j]
                arr[j] = tmp


def _join_lines(lines: List[String]) -> String:
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    return out^


# ---------------------------------------------------------------------------
# Mojo stdlib auto-import & helpers
# ---------------------------------------------------------------------------

def _stdlib_import_for_symbol(sym: String) -> String:
    """Return canonical Mojo 1.4 `from std.<mod> import <sym>` for well-known stdlib symbols."""
    if sym == "List" or sym == "Dict" or sym == "Set" or sym == "Deque" or sym == "Optional" or sym == "InlineArray" or sym == "BitSet" or sym == "Counter" or sym == "LinkedList":
        return "from std.collections import " + sym
    if sym == "UnsafePointer" or sym == "Span" or sym == "ArcPointer" or sym == "OwnedPointer" or sym == "memcpy" or sym == "memset_zero":
        return "from std.memory import " + sym
    if sym == "Path":
        return "from std.pathlib import Path"
    if sym == "Python" or sym == "PythonObject":
        return "from std.python import " + sym
    if sym == "perf_counter" or sym == "perf_counter_ns" or sym == "sleep":
        return "from std.time import " + sym
    if sym == "external_call" or sym == "DLHandle":
        return "from std.ffi import " + sym
    if sym == "sqrt" or sym == "sin" or sym == "cos" or sym == "tan" or sym == "atan2" or sym == "exp" or sym == "log" or sym == "log2" or sym == "floor" or sym == "ceil" or sym == "clamp":
        return "from std.math import " + sym
    if sym == "vectorize" or sym == "parallelize" or sym == "sort":
        return "from std.algorithm import " + sym
    if sym == "assert_equal" or sym == "assert_true" or sym == "assert_false" or sym == "assert_almost_equal" or sym == "assert_raises":
        return "from std.testing import " + sym
    if sym == "argv" or sym == "size_of" or sym == "simd_width_of" or sym == "num_logical_cores":
        return "from std.sys import " + sym
    if sym == "listdir" or sym == "mkdir" or sym == "makedirs" or sym == "getenv" or sym == "setenv" or sym == "remove":
        return "from std.os import " + sym
    if sym == "seed" or sym == "random_float64" or sym == "rand" or sym == "randn":
        return "from std.random import " + sym
    if sym == "pop_count" or sym == "count_leading_zeros" or sym == "byte_swap":
        return "from std.bit import " + sym
    if sym == "Atomic" or sym == "Consistency":
        return "from std.atomic import " + sym
    if sym == "b64encode" or sym == "b64decode":
        return "from std.base64 import " + sym
    if sym == "ComplexSIMD" or sym == "ComplexFloat32" or sym == "ComplexFloat64":
        return "from std.complex import " + sym
    if sym == "StaticTuple" or sym == "Variant" or sym == "IndexList":
        return "from std.utils import " + sym
    return String()


def _is_symbol_already_imported(text: String, sym: String) -> Bool:
    var lines = split_lines(text)
    for k in range(len(lines)):
        var t = str_strip(trim_cr(lines[k]))
        if starts_with(t, "from ") and str_find(t, " import ") > 0:
            if str_find(t, sym) >= 0:
                return True
        elif starts_with(t, "import ") and str_find(t, sym) >= 0:
            return True
    return False


def _has_docstring_below(lines: List[String], idx0: Int) -> Bool:
    var k = idx0 + 1
    while k < len(lines) and k <= idx0 + 2:
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0:
            k += 1
            continue
        return starts_with(t, "\"\"\"") or starts_with(t, "'''")
    return False


def _count_import_lines(lines: List[String]) -> Int:
    var c = 0
    for k in range(len(lines)):
        var t = str_strip(trim_cr(lines[k]))
        if starts_with(t, "from ") or starts_with(t, "import "):
            c += 1
    return c


# ---------------------------------------------------------------------------
# C / C++ standard library & Win32 auto-include lookup
# ---------------------------------------------------------------------------

def _c_header_for_symbol(sym: String, pure_c: Bool) -> String:
    """Return canonical `#include <...>` for well-known C / C++ / Win32 symbols."""
    # C standard library (chooses <xxx.h> in pure C, <cxxx> in C++)
    if (
        sym == "printf" or sym == "fprintf" or sym == "sprintf" or sym == "snprintf"
        or sym == "vsnprintf" or sym == "puts" or sym == "putchar" or sym == "scanf"
        or sym == "sscanf" or sym == "fopen" or sym == "fclose" or sym == "fread"
        or sym == "fwrite" or sym == "fseek" or sym == "ftell" or sym == "fflush"
        or sym == "fgets" or sym == "FILE" or sym == "EOF" or sym == "stderr"
        or sym == "stdout" or sym == "stdin" or sym == "perror"
    ):
        return "#include <stdio.h>" if pure_c else "#include <cstdio>"
    if (
        sym == "malloc" or sym == "calloc" or sym == "realloc" or sym == "free"
        or sym == "atoi" or sym == "atof" or sym == "atol" or sym == "strtol"
        or sym == "strtoul" or sym == "strtod" or sym == "exit" or sym == "abort"
        or sym == "getenv" or sym == "qsort" or sym == "bsearch" or sym == "rand"
        or sym == "srand" or sym == "EXIT_SUCCESS" or sym == "EXIT_FAILURE"
    ):
        return "#include <stdlib.h>" if pure_c else "#include <cstdlib>"
    if (
        sym == "memcpy" or sym == "memmove" or sym == "memset" or sym == "memcmp"
        or sym == "strlen" or sym == "strcpy" or sym == "strncpy" or sym == "strcat"
        or sym == "strncat" or sym == "strcmp" or sym == "strncmp" or sym == "strchr"
        or sym == "strrchr" or sym == "strstr" or sym == "strdup"
    ):
        return "#include <string.h>" if pure_c else "#include <cstring>"
    if (
        sym == "int8_t" or sym == "int16_t" or sym == "int32_t" or sym == "int64_t"
        or sym == "uint8_t" or sym == "uint16_t" or sym == "uint32_t" or sym == "uint64_t"
        or sym == "intptr_t" or sym == "uintptr_t" or sym == "INT32_MAX" or sym == "INT64_MAX"
        or sym == "UINT32_MAX" or sym == "UINT64_MAX"
    ):
        return "#include <stdint.h>" if pure_c else "#include <cstdint>"
    if sym == "size_t" or sym == "ptrdiff_t" or sym == "offsetof":
        return "#include <stddef.h>" if pure_c else "#include <cstddef>"
    if (
        sym == "sqrt" or sym == "sqrtf" or sym == "pow" or sym == "powf"
        or sym == "sin" or sym == "sinf" or sym == "cos" or sym == "cosf"
        or sym == "tan" or sym == "tanf" or sym == "atan2" or sym == "atan2f"
        or sym == "fabs" or sym == "fabsf" or sym == "floor" or sym == "floorf"
        or sym == "ceil" or sym == "ceilf" or sym == "round" or sym == "roundf"
        or sym == "lroundf" or sym == "exp" or sym == "log" or sym == "log10"
        or sym == "fmod" or sym == "hypot"
    ):
        return "#include <math.h>" if pure_c else "#include <cmath>"
    if sym == "assert":
        return "#include <assert.h>" if pure_c else "#include <cassert>"
    if (
        sym == "isalpha" or sym == "isdigit" or sym == "isalnum" or sym == "isspace"
        or sym == "isupper" or sym == "islower" or sym == "toupper" or sym == "tolower"
    ):
        return "#include <ctype.h>" if pure_c else "#include <cctype>"
    if sym == "time" or sym == "time_t" or sym == "clock" or sym == "localtime" or sym == "gmtime" or sym == "strftime" or sym == "difftime":
        return "#include <time.h>" if pure_c else "#include <ctime>"
    if sym == "errno":
        return "#include <errno.h>" if pure_c else "#include <cerrno>"
    if sym == "va_list" or sym == "va_start" or sym == "va_end" or sym == "va_arg":
        return "#include <stdarg.h>" if pure_c else "#include <cstdarg>"
    if pure_c and (sym == "bool" or sym == "true" or sym == "false"):
        return "#include <stdbool.h>"

    # Windows / Direct2D / DirectWrite / WRL headers
    if (
        sym == "HWND" or sym == "HINSTANCE" or sym == "HDC" or sym == "HICON"
        or sym == "HCURSOR" or sym == "HMODULE" or sym == "HANDLE" or sym == "DWORD"
        or sym == "UINT" or sym == "WPARAM" or sym == "LPARAM" or sym == "LRESULT"
        or sym == "RECT" or sym == "POINT" or sym == "MSG" or sym == "BOOL"
        or sym == "LPCWSTR" or sym == "LPWSTR" or sym == "CreateWindowExW"
        or sym == "SendMessageW" or sym == "PostMessageW" or sym == "GetClientRect"
        or sym == "GetWindowRect" or sym == "SetCursor" or sym == "LoadCursorW"
    ):
        return "#include <windows.h>"
    if (
        sym == "ID2D1Factory" or sym == "ID2D1HwndRenderTarget" or sym == "ID2D1PathGeometry"
        or sym == "ID2D1SolidColorBrush" or sym == "ID2D1StrokeStyle" or sym == "D2D1_COLOR_F"
    ):
        return "#include <d2d1.h>"
    if sym == "IDWriteFactory" or sym == "IDWriteTextFormat" or sym == "IDWriteTextLayout":
        return "#include <dwrite.h>"

    if pure_c:
        return String()

    # C++ STL headers
    if sym == "ComPtr":
        return "#include <wrl/client.h>"
    if sym == "vector":
        return "#include <vector>"
    if sym == "string" or sym == "wstring" or sym == "u16string" or sym == "u32string" or sym == "to_string" or sym == "getline" or sym == "stoi" or sym == "stod" or sym == "stol":
        return "#include <string>"
    if sym == "string_view" or sym == "wstring_view":
        return "#include <string_view>"
    if sym == "array":
        return "#include <array>"
    if sym == "deque":
        return "#include <deque>"
    if sym == "list":
        return "#include <list>"
    if sym == "map" or sym == "multimap":
        return "#include <map>"
    if sym == "set" or sym == "multiset":
        return "#include <set>"
    if sym == "unordered_map" or sym == "unordered_multimap":
        return "#include <unordered_map>"
    if sym == "unordered_set" or sym == "unordered_multiset":
        return "#include <unordered_set>"
    if sym == "unique_ptr" or sym == "shared_ptr" or sym == "weak_ptr" or sym == "make_unique" or sym == "make_shared" or sym == "enable_shared_from_this":
        return "#include <memory>"
    if sym == "optional" or sym == "nullopt" or sym == "make_optional":
        return "#include <optional>"
    if sym == "variant" or sym == "visit" or sym == "monostate" or sym == "holds_alternative":
        return "#include <variant>"
    if sym == "tuple" or sym == "make_tuple" or sym == "tie":
        return "#include <tuple>"
    if sym == "pair" or sym == "make_pair" or sym == "move" or sym == "forward" or sym == "exchange" or sym == "swap":
        return "#include <utility>"
    if (
        sym == "sort" or sym == "stable_sort" or sym == "find" or sym == "find_if"
        or sym == "min" or sym == "max" or sym == "clamp" or sym == "copy"
        or sym == "fill" or sym == "transform" or sym == "remove" or sym == "remove_if"
        or sym == "reverse" or sym == "lower_bound" or sym == "upper_bound"
        or sym == "binary_search" or sym == "for_each" or sym == "count" or sym == "count_if"
    ):
        return "#include <algorithm>"
    if sym == "accumulate" or sym == "iota" or sym == "gcd" or sym == "lcm" or sym == "reduce":
        return "#include <numeric>"
    if sym == "function" or sym == "bind" or sym == "ref" or sym == "cref" or sym == "hash":
        return "#include <functional>"
    if sym == "cout" or sym == "cerr" or sym == "cin" or sym == "clog" or sym == "endl":
        return "#include <iostream>"
    if sym == "ifstream" or sym == "ofstream" or sym == "fstream":
        return "#include <fstream>"
    if sym == "stringstream" or sym == "istringstream" or sym == "ostringstream":
        return "#include <sstream>"
    if sym == "directory_iterator" or sym == "create_directories":
        return "#include <filesystem>"
    if sym == "steady_clock" or sym == "system_clock" or sym == "high_resolution_clock" or sym == "milliseconds" or sym == "microseconds" or sym == "nanoseconds" or sym == "seconds":
        return "#include <chrono>"
    if sym == "thread" or sym == "jthread" or sym == "this_thread":
        return "#include <thread>"
    if sym == "mutex" or sym == "recursive_mutex" or sym == "lock_guard" or sym == "unique_lock" or sym == "scoped_lock" or sym == "call_once" or sym == "once_flag":
        return "#include <mutex>"
    if sym == "atomic" or sym == "atomic_bool" or sym == "atomic_int" or sym == "memory_order":
        return "#include <atomic>"
    if sym == "condition_variable":
        return "#include <condition_variable>"
    if sym == "future" or sym == "promise" or sym == "async" or sym == "packaged_task":
        return "#include <future>"
    if sym == "exception" or sym == "runtime_error" or sym == "logic_error" or sym == "invalid_argument" or sym == "out_of_range" or sym == "overflow_error":
        return "#include <stdexcept>"
    if sym == "numeric_limits":
        return "#include <limits>"
    if sym == "is_same" or sym == "enable_if" or sym == "decay" or sym == "remove_reference" or sym == "is_integral" or sym == "is_floating_point":
        return "#include <type_traits>"
    if sym == "regex" or sym == "smatch" or sym == "regex_match" or sym == "regex_search" or sym == "regex_replace":
        return "#include <regex>"
    if sym == "span":
        return "#include <span>"
    if sym == "format" or sym == "format_to":
        return "#include <format>"
    if sym == "bitset":
        return "#include <bitset>"
    if sym == "queue" or sym == "priority_queue":
        return "#include <queue>"
    if sym == "stack":
        return "#include <stack>"
    return String()


def _c_header_alt(hdr_tok: String) -> String:
    """Return C/C++ counterpart header token (e.g. `<cstdio>` <-> `<stdio.h>`)."""
    if hdr_tok == "<cstdio>":
        return "<stdio.h>"
    if hdr_tok == "<stdio.h>":
        return "<cstdio>"
    if hdr_tok == "<cstdlib>":
        return "<stdlib.h>"
    if hdr_tok == "<stdlib.h>":
        return "<cstdlib>"
    if hdr_tok == "<cstring>":
        return "<string.h>"
    if hdr_tok == "<string.h>":
        return "<cstring>"
    if hdr_tok == "<cstdint>":
        return "<stdint.h>"
    if hdr_tok == "<stdint.h>":
        return "<cstdint>"
    if hdr_tok == "<cstddef>":
        return "<stddef.h>"
    if hdr_tok == "<stddef.h>":
        return "<cstddef>"
    if hdr_tok == "<cmath>":
        return "<math.h>"
    if hdr_tok == "<math.h>":
        return "<cmath>"
    if hdr_tok == "<cassert>":
        return "<assert.h>"
    if hdr_tok == "<assert.h>":
        return "<cassert>"
    if hdr_tok == "<cctype>":
        return "<ctype.h>"
    if hdr_tok == "<ctype.h>":
        return "<cctype>"
    if hdr_tok == "<ctime>":
        return "<time.h>"
    if hdr_tok == "<time.h>":
        return "<ctime>"
    if hdr_tok == "<cerrno>":
        return "<errno.h>"
    if hdr_tok == "<errno.h>":
        return "<cerrno>"
    if hdr_tok == "<cstdarg>":
        return "<stdarg.h>"
    if hdr_tok == "<stdarg.h>":
        return "<cstdarg>"
    return String()


def _is_c_header_already_included(text: String, include_stmt: String) -> Bool:
    var sp = str_find(include_stmt, " ")
    if sp < 0:
        return False
    var tok = str_strip(substr(include_stmt, sp + 1, include_stmt.byte_length()))
    var alt = _c_header_alt(tok)
    var lines = split_lines(text)
    for i in range(len(lines)):
        var t = str_strip(trim_cr(lines[i]))
        if starts_with(t, "#include"):
            if str_find(t, tok) >= 0:
                return True
            if alt.byte_length() > 0 and str_find(t, alt) >= 0:
                return True
    return False


def _has_c_header_guard(lines: List[String]) -> Bool:
    var saw_ifndef = False
    for i in range(min(len(lines), 40)):
        var t = str_strip(trim_cr(lines[i]))
        if t.byte_length() == 0 or starts_with(t, "//") or starts_with(t, "/*") or starts_with(t, "*"):
            continue
        if starts_with(t, "#pragma once"):
            return True
        if starts_with(t, "#ifndef "):
            saw_ifndef = True
            continue
        if saw_ifndef and starts_with(t, "#define "):
            return True
        if not starts_with(t, "#"):
            break
    return False


def _count_c_includes(lines: List[String]) -> Int:
    var cnt = 0
    for i in range(len(lines)):
        var t = str_strip(trim_cr(lines[i]))
        if starts_with(t, "#include ") or starts_with(t, "#include<") or starts_with(t, "#include\""):
            cnt += 1
    return cnt


def _has_c_doc_above(lines: List[String], idx0: Int) -> Bool:
    var k = idx0 - 1
    while k >= 0 and k >= idx0 - 2:
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0:
            k -= 1
            continue
        return starts_with(t, "///") or starts_with(t, "/**") or ends_with(t, "*/")
    return False


def _contains_token_outside_str_comment(line: String, tok: String) -> Bool:
    var n = line.byte_length()
    var m = tok.byte_length()
    if m == 0 or n < m:
        return False
    var p = line.unsafe_ptr()
    var q = tok.unsafe_ptr()
    var in_str = False
    var in_chr = False
    var i = 0
    while i < n:
        var c = Int(p[i])
        if not in_str and not in_chr and c == 47 and i + 1 < n and Int(p[i + 1]) == 47:
            break  # // comment
        if not in_chr and c == 34:
            if not in_str:
                in_str = True
            elif i == 0 or Int(p[i - 1]) != 92:
                in_str = False
            i += 1
            continue
        if not in_str and c == 39:
            if not in_chr:
                in_chr = True
            elif i == 0 or Int(p[i - 1]) != 92:
                in_chr = False
            i += 1
            continue
        if not in_str and not in_chr and i + m <= n:
            var ok = True
            for j in range(m):
                if Int(p[i + j]) != Int(q[j]):
                    ok = False
                    break
            if ok:
                var left_ok = (i == 0) or (not _is_ident_byte(Int(p[i - 1])))
                var right_ok = (i + m == n) or (not _is_ident_byte(Int(p[i + m])))
                if left_ok and right_ok:
                    return True
        i += 1
    return False


def _strip_c_line_comment(line: String) -> String:
    var n = line.byte_length()
    var p = line.unsafe_ptr()
    var in_str = False
    var in_chr = False
    for i in range(n):
        var c = Int(p[i])
        if not in_str and not in_chr and c == 47 and i + 1 < n and Int(p[i + 1]) == 47:
            return str_strip(substr(line, 0, i))
        if not in_chr and c == 34 and (i == 0 or Int(p[i - 1]) != 92):
            in_str = not in_str
        elif not in_str and c == 39 and (i == 0 or Int(p[i - 1]) != 92):
            in_chr = not in_chr
    return str_strip(line)


def _is_c_if_line(t: String) -> Bool:
    var code = _strip_c_line_comment(t)
    var s = code
    if starts_with(s, "else "):
        s = str_strip(substr(s, 5, s.byte_length()))
    elif starts_with(s, "} else "):
        s = str_strip(substr(s, 7, s.byte_length()))
    if not (starts_with(s, "if (") or starts_with(s, "if(")):
        return False
    var lp = str_find(s, "(")
    if lp < 0:
        return False
    var depth = 0
    for i in range(lp, s.byte_length()):
        var c = Int(s.unsafe_ptr()[i])
        if c == 40:
            depth += 1
        elif c == 41:
            depth -= 1
            if depth == 0:
                return i > lp + 1
    return False


def _is_c_type_or_func_decl(t: String) -> Bool:
    var code = _strip_c_line_comment(t)
    if code.byte_length() == 0 or starts_with(code, "#") or starts_with(code, "//") or starts_with(code, "/*") or starts_with(code, "*") or starts_with(code, "}") or starts_with(code, "{"):
        return False
    if (
        starts_with(code, "struct ")
        or starts_with(code, "class ")
        or starts_with(code, "enum ")
        or starts_with(code, "union ")
        or starts_with(code, "template<")
        or starts_with(code, "template <")
    ):
        return True
    if (
        starts_with(code, "if ") or starts_with(code, "if(")
        or starts_with(code, "else")
        or starts_with(code, "for ") or starts_with(code, "for(")
        or starts_with(code, "while ") or starts_with(code, "while(")
        or starts_with(code, "switch ") or starts_with(code, "switch(")
        or starts_with(code, "catch ") or starts_with(code, "catch(")
        or starts_with(code, "return ") or starts_with(code, "return;")
        or starts_with(code, "case ") or starts_with(code, "default:")
        or starts_with(code, "delete ") or starts_with(code, "break") or starts_with(code, "continue")
    ):
        return False
    var lp = str_find(code, "(")
    var rp = str_find(code, ")")
    if lp <= 2 or rp < lp:
        return False
    var before = str_strip(substr(code, 0, lp))
    # Reject assignments, member calls, pointer calls
    if str_find(before, "=") >= 0 or str_find(before, ".") >= 0 or str_find(before, "->") >= 0:
        return False
    # Must have a type/qualifier separator (space, *, &, or >) before the function name
    var has_sep = (
        str_find(before, " ") >= 0
        or str_find(before, "*") >= 0
        or str_find(before, "&") >= 0
        or str_find(before, ">") >= 0
    )
    if not has_sep:
        return False
    # Ends with `{`, `)`, `;`, `const`, `noexcept`, `override`, `final`
    return ends_with(code, "{") or ends_with(code, ")") or ends_with(code, ";") or ends_with(code, "const") or ends_with(code, "noexcept") or ends_with(code, "override")


def _is_c_func_prototype(t: String) -> Bool:
    var code = _strip_c_line_comment(t)
    if not ends_with(code, ";"):
        return False
    if starts_with(code, "struct ") or starts_with(code, "class ") or starts_with(code, "enum ") or starts_with(code, "union ") or starts_with(code, "typedef ") or starts_with(code, "using "):
        return False
    if not _is_c_type_or_func_decl(code):
        return False
    var before_semi = str_strip(substr(code, 0, code.byte_length() - 1))
    return ends_with(before_semi, ")") or ends_with(before_semi, "const") or ends_with(before_semi, "noexcept")


def _can_split_c_decl(t: String) -> Bool:
    var code = _strip_c_line_comment(t)
    if code.byte_length() < 6 or not ends_with(code, ";"):
        return False
    if (
        starts_with(code, "#") or starts_with(code, "const ") or starts_with(code, "constexpr ")
        or starts_with(code, "static ") or starts_with(code, "extern ") or starts_with(code, "auto ")
        or starts_with(code, "typedef ") or starts_with(code, "using ") or starts_with(code, "return ")
        or starts_with(code, "if ") or starts_with(code, "if(") or starts_with(code, "for ")
        or starts_with(code, "for(") or starts_with(code, "while ") or starts_with(code, "while(")
        or starts_with(code, "struct ") or starts_with(code, "class ") or starts_with(code, "enum ")
    ):
        return False
    # Find first top-level '='
    var eq = -1
    var depth = 0
    var p = code.unsafe_ptr()
    var n = code.byte_length()
    for i in range(n):
        var c = Int(p[i])
        if c == 40 or c == 91 or c == 123 or c == 60:
            depth += 1
        elif c == 41 or c == 93 or c == 125 or c == 62:
            if depth > 0:
                depth -= 1
        elif depth == 0 and c == 61:
            var prev = Int(p[i - 1]) if i > 0 else 0
            var nxt = Int(p[i + 1]) if i + 1 < n else 0
            if nxt != 61 and prev != 61 and prev != 33 and prev != 60 and prev != 62 and prev != 43 and prev != 45 and prev != 42 and prev != 47 and prev != 37 and prev != 38 and prev != 124 and prev != 94:
                eq = i
                break
    if eq <= 2 or eq >= n - 2:
        return False
    var lhs = str_strip(substr(code, 0, eq))
    # Reject references (&), arrays ([), commas (multi-decl), member assignments (., ->)
    if str_find(lhs, "&") >= 0 or str_find(lhs, "[") >= 0 or str_find(lhs, ",") >= 0 or str_find(lhs, ".") >= 0 or str_find(lhs, "->") >= 0 or str_find(lhs, "(") >= 0:
        return False
    # Must have both type and variable name (space or `*` separating them)
    return str_find(lhs, " ") >= 0 or str_find(lhs, "*") >= 0


def _is_c_wrappable_stmt(t: String) -> Bool:
    var code = _strip_c_line_comment(t)
    if code.byte_length() == 0:
        return False
    if (
        starts_with(code, "#")
        or starts_with(code, "//")
        or starts_with(code, "/*")
        or starts_with(code, "*")
        or code == "{"
        or code == "}"
        or code == "};"
        or starts_with(code, "public:")
        or starts_with(code, "private:")
        or starts_with(code, "protected:")
        or starts_with(code, "case ")
        or starts_with(code, "default:")
        or starts_with(code, "struct ")
        or starts_with(code, "class ")
        or starts_with(code, "enum ")
        or starts_with(code, "namespace ")
        or starts_with(code, "template")
    ):
        return False
    return ends_with(code, ";")


# ---------------------------------------------------------------------------
# Collect context actions (dispatches Mojo/Python vs C/C++/Headers)
# ---------------------------------------------------------------------------

def _collect_c_intentions(
    text: String,
    path: String,
    caret_pos: Int,
    caret_line1: Int,
    diags: List[Diag],
) -> List[Intention]:
    var out = List[Intention]()
    var lines = split_lines(text)
    if caret_line1 < 1 or caret_line1 > len(lines):
        return out^

    var pure_c = is_pure_c_file(path, text)
    var is_hdr = is_c_header_path(path)
    var raw_line = trim_cr(lines[caret_line1 - 1])
    var t = str_strip(raw_line)

    # 1) Compiler fix-its on current line
    for i in range(len(diags)):
        var d = diags[i].copy()
        if path.byte_length() > 0 and path_eq(d.path, path) and d.fix_text.byte_length() > 0 and d.fix_line > 0:
            if d.line == caret_line1 or d.fix_line == caret_line1:
                out.append(Intention("Quick Fix: " + d.fix_text, d.message, INT_FIXIT, d.fix_text, i))

    # 2) Auto-include missing C / C++ / Win32 header for identifier under caret
    var word = word_at(text, caret_pos)
    if word.byte_length() > 0:
        var inc = _c_header_for_symbol(word, pure_c)
        if inc.byte_length() > 0 and not _is_c_header_already_included(text, inc):
            out.append(Intention("Include header for '" + word + "'", inc, INT_C_AUTO_INCLUDE, inc, -1))

    # 3) Toggle #include "..." <-> #include <...>
    if starts_with(t, "#include "):
        var rest = str_strip(substr(t, 9, t.byte_length()))
        if starts_with(rest, "\"") and ends_with(rest, "\"") and rest.byte_length() >= 3:
            var inner = substr(rest, 1, rest.byte_length() - 1)
            out.append(Intention("Convert to #include <" + inner + ">", "Switch quoted include to angle brackets", INT_C_TOGGLE_INCLUDE_STYLE, "<>", -1))
        elif starts_with(rest, "<") and ends_with(rest, ">") and rest.byte_length() >= 3:
            var inner = substr(rest, 1, rest.byte_length() - 1)
            out.append(Intention("Convert to #include \"" + inner + "\"", "Switch angle-bracket include to quotes", INT_C_TOGGLE_INCLUDE_STYLE, "\"\"", -1))

    # 4) Header guards & extern "C" for .h / .hpp / .hh / .hxx / .inl files
    if is_hdr:
        if starts_with(t, "#pragma once"):
            var macro = make_c_header_guard_name(path)
            out.append(Intention("Convert '#pragma once' to #ifndef guard", "#ifndef " + macro + " / #define " + macro, INT_C_CONVERT_GUARD, macro, -1))
        elif not _has_c_header_guard(lines):
            var macro = make_c_header_guard_name(path)
            out.append(Intention("Add '#pragma once'", "Add non-standard single-line header guard", INT_C_ADD_PRAGMA_ONCE, "", -1))
            out.append(Intention("Add #ifndef include guard", "#ifndef " + macro + " / #define " + macro, INT_C_ADD_HEADER_GUARD, macro, -1))
        if str_find(text, "extern \"C\"") < 0 and (caret_line1 <= 6 or _is_c_func_prototype(t)):
            out.append(Intention("Wrap header in extern \"C\"", "Add #ifdef __cplusplus extern \"C\" guard", INT_C_WRAP_EXTERN_C, "", -1))

    # 5) Replace NULL with nullptr (C++ / headers)
    if not pure_c and _contains_token_outside_str_comment(t, "NULL"):
        out.append(Intention("Replace 'NULL' with 'nullptr'", "Modernize null pointer literal (C++11+)", INT_C_USE_NULLPTR, "", -1))

    # 6) Invert if (...) condition
    if _is_c_if_line(t):
        out.append(Intention("Invert 'if' condition", "Negate condition in current if statement", INT_C_INVERT_IF, "", -1))

    # 7) Generate function body from prototype `ret fn(...);`
    if _is_c_func_prototype(t):
        out.append(Intention("Create function body", "Expand prototype declaration into { ... } definition", INT_C_GEN_BODY, "", -1))

    # 8) Insert Doxygen doc comment above function / struct / class / enum
    if _is_c_type_or_func_decl(t) and not _has_c_doc_above(lines, caret_line1 - 1):
        out.append(Intention("Generate Doxygen comment", "Insert /** @brief / @param / @return */ stub", INT_C_ADD_DOXYGEN, "", -1))

    # 9) Split declaration and assignment (`int x = f();` -> `int x;\nx = f();`)
    if _can_split_c_decl(t):
        out.append(Intention("Split into declaration and assignment", "Separate variable declaration from initialization", INT_C_SPLIT_DECL, "", -1))

    # 10) Surround statement with if / try-catch / #ifdef
    if _is_c_wrappable_stmt(t):
        out.append(Intention("Surround with if (...) { ... }", "Wrap statement in conditional block", INT_C_WRAP_IF, "", -1))
        if not pure_c:
            out.append(Intention("Surround with try / catch", "Wrap statement in C++ std::exception handler", INT_C_WRAP_TRY, "", -1))
        out.append(Intention("Surround with #ifdef ... #endif", "Wrap line in preprocessor guard", INT_C_WRAP_IFDEF, "", -1))

    # 11) Optimize & sort #include directives
    if _count_c_includes(lines) >= 2:
        out.append(Intention("Optimize & sort #include directives", "Deduplicate and group local / system includes (Ctrl+Alt+O)", INT_C_OPTIMIZE_INCLUDES, "", -1))

    return out^


# ---------------------------------------------------------------------------
# Smart Mojo diagnostic Quick-Fix synthesis & code helpers
# ---------------------------------------------------------------------------

def _has_title(items: List[Intention], title: String) -> Bool:
    for i in range(len(items)):
        if items[i].title == title:
            return True
    return False


def _extract_quoted_after(s: String, marker: String) -> String:
    var idx = str_find(s, marker)
    if idx < 0:
        return String()
    var pos = idx + marker.byte_length()
    var n = s.byte_length()
    var p = s.unsafe_ptr()
    while pos < n and Int(p[pos]) != 39:
        pos += 1
    if pos >= n:
        return String()
    var start = pos + 1
    var end = start
    while end < n and Int(p[end]) != 39:
        end += 1
    if end <= start or end >= n:
        return String()
    return substr(s, start, end)


def _extract_convert_types(msg: String) -> Tuple[String, String]:
    """Extract (from_type, to_type) from Mojo conversion error diagnostics."""
    var a = _extract_quoted_after(msg, "cannot implicitly convert ")
    if a.byte_length() > 0:
        var b = _extract_quoted_after(msg, " value to ")
        if b.byte_length() > 0:
            return (a, b)
    a = _extract_quoted_after(msg, "cannot convert ")
    if a.byte_length() > 0:
        var b = _extract_quoted_after(msg, " value to ")
        if b.byte_length() == 0:
            b = _extract_quoted_after(msg, " to ")
        if b.byte_length() > 0:
            return (a, b)
    a = _extract_quoted_after(msg, "cannot be converted from ")
    if a.byte_length() > 0:
        var b = _extract_quoted_after(msg, " to ")
        if b.byte_length() > 0:
            return (a, b)
    return (String(), String())


def _normalize_mojo_type(raw: String) -> String:
    if raw == "IntLiteral" or starts_with(raw, "IntLiteral["):
        return "Int"
    if raw == "FloatLiteral" or starts_with(raw, "FloatLiteral["):
        return "Float64"
    if raw == "StringLiteral" or starts_with(raw, "StringLiteral["):
        return "String"
    if raw == "SIMD[DType.float64, 1]":
        return "Float64"
    if raw == "SIMD[DType.float32, 1]":
        return "Float32"
    if raw == "SIMD[DType.int64, 1]":
        return "Int64"
    if raw == "SIMD[DType.int32, 1]":
        return "Int32"
    if raw == "SIMD[DType.uint64, 1]":
        return "UInt64"
    if raw == "SIMD[DType.uint32, 1]":
        return "UInt32"
    if raw == "SIMD[DType.bool, 1]":
        return "Bool"
    return raw


def _is_simple_ctor_type(ty: String) -> Bool:
    var n = ty.byte_length()
    if n == 0 or ty == "None" or ty == "AnyType" or ty == "Movable" or ty == "Copyable":
        return False
    var p = ty.unsafe_ptr()
    var c0 = Int(p[0])
    if not ((c0 >= 65 and c0 <= 90) or (c0 >= 97 and c0 <= 122) or c0 == 95):
        return False
    for i in range(1, n):
        if not _is_ident_byte(Int(p[i])):
            return False
    return True


def _split_mojo_comment(raw_line: String) -> Tuple[String, String]:
    """Split line into (code_part, comment_part) respecting string literals."""
    var n = raw_line.byte_length()
    var p = raw_line.unsafe_ptr()
    var in_dq = False
    var in_sq = False
    for i in range(n):
        var c = Int(p[i])
        if not in_sq and c == 34 and (i == 0 or Int(p[i - 1]) != 92):
            in_dq = not in_dq
        elif not in_dq and c == 39 and (i == 0 or Int(p[i - 1]) != 92):
            in_sq = not in_sq
        elif not in_dq and not in_sq and c == 35:
            return (substr(raw_line, 0, i), substr(raw_line, i, n))
    return (raw_line, String())


def _extract_expr_span_at(line: String, col0: Int) -> Tuple[Int, Int]:
    """Extract the expression span starting near 0-based `col0` on `line`."""
    var n = line.byte_length()
    if n == 0:
        return (-1, -1)
    var s = col0
    if s < 0:
        s = 0
    if s >= n:
        return (-1, -1)
    var p = line.unsafe_ptr()
    while s < n and (Int(p[s]) == 32 or Int(p[s]) == 9):
        s += 1
    if s >= n:
        return (-1, -1)
    var depth = 0
    var in_dq = False
    var in_sq = False
    var i = s
    while i < n:
        var c = Int(p[i])
        if in_dq:
            if c == 34 and (i == s or Int(p[i - 1]) != 92):
                in_dq = False
            i += 1
            continue
        if in_sq:
            if c == 39 and (i == s or Int(p[i - 1]) != 92):
                in_sq = False
            i += 1
            continue
        if c == 34:
            in_dq = True
            i += 1
            continue
        if c == 39:
            in_sq = True
            i += 1
            continue
        if c == 40 or c == 91 or c == 123:
            depth += 1
            i += 1
            continue
        if c == 41 or c == 93 or c == 125:
            if depth == 0:
                break
            depth -= 1
            i += 1
            continue
        if depth == 0 and (c == 44 or c == 58 or c == 35 or c == 59):
            break
        i += 1
    var e = i
    while e > s and (Int(p[e - 1]) == 32 or Int(p[e - 1]) == 9):
        e -= 1
    if e <= s:
        return (-1, -1)
    return (s, e)


def _replace_type_annot_before_eq(
    raw_line: String, col0: Int, old_ty: String, new_ty: String
) -> Tuple[String, String]:
    """On `iters: String = 1_000_000` or `var x: String = 42`, replace `: <old_ty>` with `: <new_ty>`."""
    var n = raw_line.byte_length()
    if n == 0 or old_ty.byte_length() == 0 or new_ty.byte_length() == 0 or old_ty == new_ty:
        return (String(), String())
    var p = raw_line.unsafe_ptr()
    var scan = col0
    if scan > n:
        scan = n
    # Walk backward from diagnostic column to find the '=' of this default/assignment.
    var eq = -1
    var depth = 0
    var i = scan - 1
    while i >= 0:
        var c = Int(p[i])
        if c == 41 or c == 93 or c == 125:
            depth += 1
        elif c == 40 or c == 91 or c == 123:
            if depth == 0:
                break
            depth -= 1
        elif depth == 0 and c == 44:
            break
        elif depth == 0 and c == 61:
            var prev = Int(p[i - 1]) if i > 0 else 0
            var nxt = Int(p[i + 1]) if i + 1 < n else 0
            if prev != 61 and nxt != 61 and prev != 33 and prev != 60 and prev != 62:
                eq = i
                break
        i -= 1
    if eq <= 1:
        return (String(), String())
    # Find start of parameter/var declaration segment before '=' (stopping at ',' or '(' or line start)
    var seg_start = eq - 1
    depth = 0
    while seg_start >= 0:
        var c = Int(p[seg_start])
        if c == 41 or c == 93 or c == 125:
            depth += 1
        elif c == 40 or c == 91 or c == 123:
            if depth == 0:
                seg_start += 1
                break
            depth -= 1
        elif depth == 0 and c == 44:
            seg_start += 1
            break
        seg_start -= 1
    if seg_start < 0:
        seg_start = 0
    # Find top-level ':' inside [seg_start, eq)
    var colon = -1
    depth = 0
    for k in range(seg_start, eq):
        var c = Int(p[k])
        if c == 40 or c == 91 or c == 123:
            depth += 1
        elif c == 41 or c == 93 or c == 125:
            if depth > 0:
                depth -= 1
        elif depth == 0 and c == 58:
            colon = k
            break
    if colon < seg_start:
        return (String(), String())
    var ty_s = colon + 1
    while ty_s < eq and (Int(p[ty_s]) == 32 or Int(p[ty_s]) == 9):
        ty_s += 1
    var ty_e = eq
    while ty_e > ty_s and (Int(p[ty_e - 1]) == 32 or Int(p[ty_e - 1]) == 9):
        ty_e -= 1
    if substr(raw_line, ty_s, ty_e) != old_ty:
        return (String(), String())
    var new_line = substr(raw_line, 0, ty_s) + new_ty + substr(raw_line, ty_e, n)
    var decl_lhs = str_strip(substr(raw_line, seg_start, colon))
    var preview = decl_lhs + ": " + old_ty + " → " + decl_lhs + ": " + new_ty
    return (new_line, preview)


def _find_enclosing_def_line(lines: List[String], idx0: Int) -> Int:
    """Return 0-based line index of enclosing `def`/`fn` header, or -1."""
    if idx0 < 0 or idx0 >= len(lines):
        return -1
    var cur_raw = trim_cr(lines[idx0])
    var cur_t = str_strip(cur_raw)
    if starts_with(cur_t, "def ") or starts_with(cur_t, "fn "):
        return idx0
    var cur_ind = _indent_count(cur_raw)
    var k = idx0 - 1
    while k >= 0:
        var r = trim_cr(lines[k])
        var t = str_strip(r)
        if t.byte_length() == 0 or starts_with(t, "#"):
            k -= 1
            continue
        var ind = _indent_count(r)
        if ind < cur_ind:
            if starts_with(t, "def ") or starts_with(t, "fn "):
                return k
            if starts_with(t, "struct ") or starts_with(t, "trait "):
                return -1
            cur_ind = ind
        k -= 1
    return -1


def _extract_mojo_def_name(raw_line: String) -> String:
    var t = str_strip(raw_line)
    var rest = String()
    if starts_with(t, "def "):
        rest = str_strip(substr(t, 4, t.byte_length()))
    elif starts_with(t, "fn "):
        rest = str_strip(substr(t, 3, t.byte_length()))
    else:
        return String()
    var end = 0
    while end < rest.byte_length() and _is_ident_byte(Int(rest.unsafe_ptr()[end])):
        end += 1
    return substr(rest, 0, end)


def _find_def_sig_tail(code: String) -> Tuple[Int, Int]:
    """Find (arrow_pos, colon_pos) at top level AFTER the parameter list `(...)` of a def/fn line."""
    var lp = str_find(code, "(")
    if lp < 0:
        return (-1, -1)
    var n = code.byte_length()
    var p = code.unsafe_ptr()
    var depth = 0
    var rp = -1
    var in_dq = False
    var in_sq = False
    for i in range(lp, n):
        var c = Int(p[i])
        if not in_sq and c == 34 and (i == lp or Int(p[i - 1]) != 92):
            in_dq = not in_dq
        elif not in_dq and c == 39 and (i == lp or Int(p[i - 1]) != 92):
            in_sq = not in_sq
        elif not in_dq and not in_sq:
            if c == 40 or c == 91:
                depth += 1
            elif c == 41 or c == 93:
                depth -= 1
                if depth == 0 and c == 41:
                    rp = i
                    break
    if rp < 0:
        return (-1, -1)
    var arrow = -1
    var colon = -1
    var bdepth = 0
    for i in range(rp + 1, n):
        var c = Int(p[i])
        if c == 40 or c == 91 or c == 123:
            bdepth += 1
        elif c == 41 or c == 93 or c == 125:
            if bdepth > 0:
                bdepth -= 1
        elif bdepth == 0:
            if arrow < 0 and c == 45 and i + 1 < n and Int(p[i + 1]) == 62:
                arrow = i
            elif c == 58:
                colon = i
                break
    return (arrow, colon)


def _def_has_raises(raw_line: String) -> Bool:
    var parts = _split_mojo_comment(raw_line)
    var code = parts[0]
    var tail = _find_def_sig_tail(code)
    var colon = tail[1]
    if colon < 0:
        return False
    var lp = str_find(code, "(")
    if lp < 0:
        return False
    var rp = -1
    var depth = 0
    for i in range(lp, colon):
        var c = Int(code.unsafe_ptr()[i])
        if c == 40 or c == 91:
            depth += 1
        elif c == 41 or c == 93:
            depth -= 1
            if depth == 0 and c == 41:
                rp = i
                break
    if rp < 0:
        return False
    var between = substr(code, rp + 1, tail[0] if tail[0] >= 0 else colon)
    return _contains_token_outside_str_comment(between, "raises")


def _add_raises_to_def_line(raw_line: String) -> String:
    if _def_has_raises(raw_line):
        return String()
    var parts = _split_mojo_comment(raw_line)
    var code = parts[0]
    var cmt = parts[1]
    var tail = _find_def_sig_tail(code)
    var arrow = tail[0]
    var colon = tail[1]
    if colon < 0:
        return String()
    var ins = arrow if arrow >= 0 else colon
    var left = substr(code, 0, ins)
    while left.byte_length() > 0 and Int(left.unsafe_ptr()[left.byte_length() - 1]) == 32:
        left = substr(left, 0, left.byte_length() - 1)
    var right = substr(code, ins, code.byte_length())
    var sep = " " if arrow >= 0 else ""
    return left + " raises" + sep + right + cmt


def _remove_raises_from_def_line(raw_line: String) -> String:
    if not _def_has_raises(raw_line):
        return String()
    var parts = _split_mojo_comment(raw_line)
    var code = parts[0]
    var cmt = parts[1]
    var tail = _find_def_sig_tail(code)
    var colon = tail[1]
    if colon < 0:
        return String()
    var idx = str_find(code, " raises")
    if idx < 0 or idx >= colon:
        return String()
    return substr(code, 0, idx) + substr(code, idx + 7, code.byte_length()) + cmt


def _replace_def_return_type(raw_line: String, old_ty: String, new_ty: String) -> Tuple[String, String]:
    if old_ty == new_ty or old_ty.byte_length() == 0 or new_ty.byte_length() == 0:
        return (String(), String())
    var parts = _split_mojo_comment(raw_line)
    var code = parts[0]
    var cmt = parts[1]
    var tail = _find_def_sig_tail(code)
    var arrow = tail[0]
    var colon = tail[1]
    if arrow < 0 or colon <= arrow + 2:
        return (String(), String())
    var s = arrow + 2
    var p = code.unsafe_ptr()
    while s < colon and (Int(p[s]) == 32 or Int(p[s]) == 9):
        s += 1
    var e = colon
    while e > s and (Int(p[e - 1]) == 32 or Int(p[e - 1]) == 9):
        e -= 1
    if substr(code, s, e) != old_ty:
        return (String(), String())
    var nl = substr(code, 0, s) + new_ty + substr(code, e, code.byte_length()) + cmt
    return (nl, "-> " + old_ty + " → -> " + new_ty)


def _add_return_none_to_def_line(raw_line: String) -> String:
    var nm = _extract_mojo_def_name(raw_line)
    if nm == "__init__" or nm == "__del__" or nm == "__copyinit__" or nm == "__moveinit__":
        return String()
    var parts = _split_mojo_comment(raw_line)
    var code = parts[0]
    var cmt = parts[1]
    var tail = _find_def_sig_tail(code)
    if tail[0] >= 0 or tail[1] < 0:
        return String()
    var colon = tail[1]
    var left = substr(code, 0, colon)
    while left.byte_length() > 0 and Int(left.unsafe_ptr()[left.byte_length() - 1]) == 32:
        left = substr(left, 0, left.byte_length() - 1)
    return left + " -> None" + substr(code, colon, code.byte_length()) + cmt


def _add_mut_to_param_in_def(raw_line: String, pname: String) -> String:
    """In `def bar(x: Int):`, change `x: Int` -> `mut x: Int`."""
    if pname.byte_length() == 0:
        return String()
    var lp = str_find(raw_line, "(")
    if lp < 0:
        return String()
    var n = raw_line.byte_length()
    var p = raw_line.unsafe_ptr()
    var depth = 0
    var rp = -1
    for i in range(lp, n):
        var c = Int(p[i])
        if c == 40 or c == 91:
            depth += 1
        elif c == 41 or c == 93:
            depth -= 1
            if depth == 0 and c == 41:
                rp = i
                break
    if rp <= lp + 1:
        return String()
    var seg_start = lp + 1
    depth = 0
    for i in range(lp + 1, rp + 1):
        var at_end = (i == rp)
        var c = Int(p[i]) if not at_end else 44
        if not at_end:
            if c == 40 or c == 91 or c == 123:
                depth += 1
            elif c == 41 or c == 93 or c == 125:
                if depth > 0:
                    depth -= 1
        if at_end or (depth == 0 and c == 44):
            var s = seg_start
            while s < i and (Int(p[s]) == 32 or Int(p[s]) == 9):
                s += 1
            var seg = str_strip(substr(raw_line, s, i))
            if (
                not starts_with(seg, "mut ")
                and not starts_with(seg, "out ")
                and not starts_with(seg, "var ")
                and not starts_with(seg, "owned ")
                and starts_with(seg, pname)
            ):
                var after_idx = pname.byte_length()
                if after_idx < seg.byte_length():
                    var ac = Int(seg.unsafe_ptr()[after_idx])
                    if ac == 58 or ac == 32 or ac == 61:
                        return substr(raw_line, 0, s) + "mut " + substr(raw_line, s, n)
            seg_start = i + 1
    return String()


def _add_missing_colon_line(raw_line: String) -> String:
    var parts = _split_mojo_comment(raw_line)
    var code = parts[0]
    var cmt = parts[1]
    var ce = code.byte_length()
    while ce > 0 and (Int(code.unsafe_ptr()[ce - 1]) == 32 or Int(code.unsafe_ptr()[ce - 1]) == 9):
        ce -= 1
    if ce == 0 or Int(code.unsafe_ptr()[ce - 1]) == 58:
        return String()
    var tail_sp = substr(code, ce, code.byte_length())
    return substr(code, 0, ce) + ":" + tail_sp + cmt


def _is_mojo_if_line(t: String) -> Bool:
    var code = str_strip(_split_mojo_comment(t)[0])
    if not ends_with(code, ":"):
        return False
    return (starts_with(code, "if ") and code.byte_length() > 4) or (starts_with(code, "elif ") and code.byte_length() > 6)


def _negate_mojo_expr(expr: String) -> String:
    var s = str_strip(expr)
    if s.byte_length() == 0:
        return s
    if starts_with(s, "not "):
        var rest = str_strip(substr(s, 4, s.byte_length()))
        if starts_with(rest, "(") and ends_with(rest, ")"):
            var depth = 0
            var wraps_all = True
            for i in range(rest.byte_length()):
                var c = Int(rest.unsafe_ptr()[i])
                if c == 40:
                    depth += 1
                elif c == 41:
                    depth -= 1
                    if depth == 0 and i < rest.byte_length() - 1:
                        wraps_all = False
                        break
            if wraps_all:
                return str_strip(substr(rest, 1, rest.byte_length() - 1))
        return rest
    # Top-level scan for `and`/`or` or single relational / membership operator
    var n = s.byte_length()
    var p = s.unsafe_ptr()
    var depth = 0
    var in_dq = False
    var in_sq = False
    var has_logic = False
    var op_pos = -1
    var op_len = 0
    var op_inv = String()
    for i in range(n):
        var c = Int(p[i])
        if not in_sq and c == 34 and (i == 0 or Int(p[i - 1]) != 92):
            in_dq = not in_dq
            continue
        if not in_dq and c == 39 and (i == 0 or Int(p[i - 1]) != 92):
            in_sq = not in_sq
            continue
        if in_dq or in_sq:
            continue
        if c == 40 or c == 91 or c == 123:
            depth += 1
        elif c == 41 or c == 93 or c == 125:
            if depth > 0:
                depth -= 1
        elif depth == 0:
            if i + 5 <= n and substr(s, i, i + 5) == " and ":
                has_logic = True
                break
            if i + 4 <= n and substr(s, i, i + 4) == " or ":
                has_logic = True
                break
            if op_pos < 0:
                var nxt = Int(p[i + 1]) if i + 1 < n else 0
                if c == 61 and nxt == 61:
                    op_pos = i
                    op_len = 2
                    op_inv = "!="
                elif c == 33 and nxt == 61:
                    op_pos = i
                    op_len = 2
                    op_inv = "=="
                elif c == 60 and nxt == 61:
                    op_pos = i
                    op_len = 2
                    op_inv = ">"
                elif c == 62 and nxt == 61:
                    op_pos = i
                    op_len = 2
                    op_inv = "<"
                elif c == 60 and nxt != 60:
                    op_pos = i
                    op_len = 1
                    op_inv = ">="
                elif c == 62 and nxt != 62:
                    op_pos = i
                    op_len = 1
                    op_inv = "<="
                elif i + 8 <= n and substr(s, i, i + 8) == " not in ":
                    op_pos = i
                    op_len = 8
                    op_inv = "in"
                elif i + 4 <= n and substr(s, i, i + 4) == " in ":
                    op_pos = i
                    op_len = 4
                    op_inv = "not in"
                elif i + 8 <= n and substr(s, i, i + 8) == " is not ":
                    op_pos = i
                    op_len = 8
                    op_inv = "is"
                elif i + 4 <= n and substr(s, i, i + 4) == " is ":
                    op_pos = i
                    op_len = 4
                    op_inv = "is not"
    if not has_logic and op_pos > 0:
        var lhs = str_strip(substr(s, 0, op_pos))
        var rhs = str_strip(substr(s, op_pos + op_len, n))
        return lhs + " " + op_inv + " " + rhs
    if has_logic:
        return "not (" + s + ")"
    return "not " + s


def _infer_mojo_var_type(raw_line: String) -> Tuple[String, String]:
    """For `var x = <literal/Type(...)>`, return (inferred_type, short_preview) if unambiguous."""
    var code = str_strip(_split_mojo_comment(raw_line)[0])
    if not starts_with(code, "var "):
        return (String(), String())
    var rest = str_strip(substr(code, 4, code.byte_length()))
    var eq = str_find(rest, "=")
    if eq <= 0:
        return (String(), String())
    var lhs = str_strip(substr(rest, 0, eq))
    # Already typed (`var x: Int = 0`) or tuple unpacking (`var a, b = ...`)
    if str_find(lhs, ":") >= 0 or str_find(lhs, ",") >= 0 or str_find(lhs, " ") >= 0:
        return (String(), String())
    var rhs = str_strip(substr(rest, eq + 1, rest.byte_length()))
    if rhs.byte_length() == 0:
        return (String(), String())
    var ty = String()
    if rhs == "True" or rhs == "False":
        ty = "Bool"
    elif (starts_with(rhs, "\"") and ends_with(rhs, "\"") and rhs.byte_length() >= 2) or (starts_with(rhs, "'") and ends_with(rhs, "'") and rhs.byte_length() >= 2):
        ty = "String"
    else:
        # Check pure integer or float literal (optional leading '-')
        var s0 = 1 if starts_with(rhs, "-") else 0
        if s0 < rhs.byte_length():
            var p = rhs.unsafe_ptr()
            var c0 = Int(p[s0])
            if c0 >= 48 and c0 <= 57:
                var is_int = True
                var is_flt = True
                var saw_dot = False
                var is_hex = s0 + 2 < rhs.byte_length() and c0 == 48 and (Int(p[s0 + 1]) == 120 or Int(p[s0 + 1]) == 88)
                for i in range(s0 + (2 if is_hex else 0), rhs.byte_length()):
                    var ch = Int(p[i])
                    if ch == 95:
                        continue
                    if is_hex:
                        var hx = (ch >= 48 and ch <= 57) or (ch >= 65 and ch <= 70) or (ch >= 97 and ch <= 102)
                        if not hx:
                            is_int = False
                            is_flt = False
                            break
                    elif ch >= 48 and ch <= 57:
                        continue
                    elif ch == 46 and not saw_dot:
                        saw_dot = True
                        is_int = False
                    else:
                        is_int = False
                        is_flt = False
                        break
                if is_int:
                    ty = "Int"
                elif is_flt and saw_dot:
                    ty = "Float64"
            elif c0 >= 65 and c0 <= 90 and s0 == 0:
                # Uppercase constructor call: `List[Int]()`, `Float64(...)`, `Path(...)`
                var lp = str_find(rhs, "(")
                if lp > 0 and ends_with(rhs, ")"):
                    var depth = 0
                    var balanced = True
                    for i in range(lp, rhs.byte_length()):
                        var ch = Int(p[i])
                        if ch == 40:
                            depth += 1
                        elif ch == 41:
                            depth -= 1
                            if depth == 0 and i < rhs.byte_length() - 1:
                                balanced = False
                                break
                    if balanced and depth == 0:
                        var cand = str_strip(substr(rhs, 0, lp))
                        if cand.byte_length() > 0 and str_find(cand, ".") < 0:
                            ty = cand
    if ty.byte_length() == 0:
        return (String(), String())
    return (ty, "var " + lhs + ": " + ty + " = " + rhs)


def collect_intentions(
    text: String,
    path: String,
    caret_pos: Int,
    caret_line1: Int,
    diags: List[Diag],
) -> List[Intention]:
    """Collect PyCharm / CLion Alt+Enter context actions for the current caret line."""
    if is_c_family_path(path):
        return _collect_c_intentions(text, path, caret_pos, caret_line1, diags)

    var out = List[Intention]()
    var lines = split_lines(text)
    if caret_line1 < 1 or caret_line1 > len(lines):
        return out^

    var raw_line = trim_cr(lines[caret_line1 - 1])
    var t = str_strip(raw_line)
    var is_mojo = _is_mojo_or_py_path(path)
    var saw_wrap_try_qf = False

    # 1) Compiler fix-its AND synthesized Mojo Quick Fixes on current line
    for i in range(len(diags)):
        var d = diags[i].copy()
        if path.byte_length() > 0 and not path_eq(d.path, path):
            continue
        var on_line = (d.line == caret_line1) or (d.fix_line == caret_line1 and d.fix_line > 0)
        if not on_line:
            continue
        if d.fix_text.byte_length() > 0 and d.fix_line > 0:
            var qtitle = "Quick Fix: " + d.fix_text
            if not _has_title(out, qtitle):
                out.append(Intention(qtitle, d.message, INT_FIXIT, d.fix_text, i))
            continue
        if not is_mojo:
            continue

        var msg = d.message

        # 1a) Type conversion mismatch: `cannot implicitly convert '<From>' value to '<To>'`
        var conv = _extract_convert_types(msg)
        if conv[0].byte_length() > 0 and conv[1].byte_length() > 0:
            var from_ty = _normalize_mojo_type(conv[0])
            var to_ty = conv[1]
            var col0 = max(0, d.col - 1)
            # Fix A: update parameter / variable type annotation `: <to_ty>` -> `: <from_ty>`
            var rep = _replace_type_annot_before_eq(raw_line, col0, to_ty, from_ty)
            if rep[0].byte_length() > 0:
                var qtitle = "Change type '" + to_ty + "' to '" + from_ty + "'"
                if not _has_title(out, qtitle):
                    out.append(Intention(qtitle, rep[1], INT_QUICK_REPLACE_LINE, String(caret_line1) + "|" + rep[0], i))
            # Fix A2: on `return <expr>`, update enclosing function's return type `-> <to_ty>` -> `-> <from_ty>`
            if starts_with(t, "return "):
                var def_idx = _find_enclosing_def_line(lines, caret_line1 - 1)
                if def_idx >= 0:
                    var rrep = _replace_def_return_type(trim_cr(lines[def_idx]), to_ty, from_ty)
                    if rrep[0].byte_length() > 0:
                        var qtitle = "Change return type '" + to_ty + "' to '" + from_ty + "'"
                        if not _has_title(out, qtitle):
                            out.append(Intention(qtitle, rrep[1], INT_QUICK_REPLACE_LINE, String(def_idx + 1) + "|" + rrep[0], i))
            # Fix B: wrap offending expression in target type constructor `<to_ty>(expr)`
            if _is_simple_ctor_type(to_ty):
                var sp = _extract_expr_span_at(raw_line, col0)
                if sp[0] >= 0 and sp[1] > sp[0]:
                    var expr = substr(raw_line, sp[0], sp[1])
                    if not starts_with(expr, to_ty + "("):
                        var wrapped = substr(raw_line, 0, sp[0]) + to_ty + "(" + expr + ")" + substr(raw_line, sp[1], raw_line.byte_length())
                        var qtitle = "Convert value with '" + to_ty + "(...)'"
                        if not _has_title(out, qtitle):
                            out.append(Intention(qtitle, expr + " → " + to_ty + "(" + expr + ")", INT_QUICK_REPLACE_LINE, String(caret_line1) + "|" + wrapped, i))

        # 1b) Unknown declaration -> high-priority stdlib Auto-Import Quick Fix
        if starts_with(msg, "use of unknown declaration "):
            var sym = _extract_quoted_after(msg, "use of unknown declaration ")
            if sym.byte_length() > 0:
                var imp = _stdlib_import_for_symbol(sym)
                if imp.byte_length() > 0 and not _is_symbol_already_imported(text, sym):
                    var qtitle = "Import '" + sym + "'"
                    if not _has_title(out, qtitle):
                        out.append(Intention(qtitle, imp, INT_AUTO_IMPORT, imp, i))

        # 1c) Unhandled raise -> Add `raises` to enclosing function + Surround with try/except
        if (
            str_find(msg, "declare 'raises'") >= 0
            or str_find(msg, "may raise") >= 0
            or str_find(msg, "cannot raise") >= 0
            or str_find(msg, "without 'raises'") >= 0
        ):
            var def_idx = _find_enclosing_def_line(lines, caret_line1 - 1)
            if def_idx >= 0:
                var def_raw = trim_cr(lines[def_idx])
                var with_raises = _add_raises_to_def_line(def_raw)
                if with_raises.byte_length() > 0:
                    var dname = _extract_mojo_def_name(def_raw)
                    var qtitle = ("Add 'raises' to '" + dname + "'") if dname.byte_length() > 0 else "Add 'raises' to function signature"
                    if not _has_title(out, qtitle):
                        out.append(Intention(qtitle, str_strip(with_raises), INT_QUICK_REPLACE_LINE, String(def_idx + 1) + "|" + with_raises, i))
            if not saw_wrap_try_qf and not starts_with(t, "def ") and not starts_with(t, "fn "):
                saw_wrap_try_qf = True
                out.append(Intention("Surround with try / except", "Catch raised error locally with try / except", INT_WRAP_TRY, "", i))

        # 1d) Mutability error -> Add `mut` to enclosing parameter or declare `var`
        if (
            str_find(msg, "must be mutable") >= 0
            or str_find(msg, "cannot mutate") >= 0
            or str_find(msg, "immutable") >= 0
        ):
            var col0 = max(0, d.col - 1)
            var sp = _extract_expr_span_at(raw_line, col0)
            var ident = String()
            if sp[0] >= 0:
                var ie = sp[0]
                while ie < raw_line.byte_length() and _is_ident_byte(Int(raw_line.unsafe_ptr()[ie])):
                    ie += 1
                if ie > sp[0]:
                    ident = substr(raw_line, sp[0], ie)
            if ident.byte_length() > 0:
                var def_idx = _find_enclosing_def_line(lines, caret_line1 - 1)
                if def_idx >= 0:
                    var mut_def = _add_mut_to_param_in_def(trim_cr(lines[def_idx]), ident)
                    if mut_def.byte_length() > 0:
                        var qtitle = "Make parameter '" + ident + "' mutable (mut)"
                        if not _has_title(out, qtitle):
                            out.append(Intention(qtitle, str_strip(mut_def), INT_QUICK_REPLACE_LINE, String(def_idx + 1) + "|" + mut_def, i))

        # 1e) Missing trailing colon (`expected ':'`)
        if str_find(msg, "expected ':'") >= 0:
            var with_col = _add_missing_colon_line(raw_line)
            if with_col.byte_length() > 0:
                var qtitle = "Add missing ':'"
                if not _has_title(out, qtitle):
                    out.append(Intention(qtitle, str_strip(with_col), INT_QUICK_REPLACE_LINE, String(caret_line1) + "|" + with_col, i))

    if not is_mojo:
        return out^

    # 2) Auto-import missing Mojo stdlib symbol under caret
    var word = word_at(text, caret_pos)
    if word.byte_length() > 0:
        var imp = _stdlib_import_for_symbol(word)
        if imp.byte_length() > 0 and not _is_symbol_already_imported(text, word):
            var ititle = "Import '" + word + "'"
            if not _has_title(out, ititle):
                out.append(Intention(ititle, imp, INT_AUTO_IMPORT, imp, -1))

    # 3) Mojo function / signature context actions
    if starts_with(t, "fn "):
        out.append(Intention("Convert 'fn' to 'def'", "Migrate removed Mojo fn syntax to def", INT_TOGGLE_DEF_FN, "def", -1))
    if starts_with(t, "def ") or starts_with(t, "fn "):
        if _def_has_raises(raw_line):
            var no_raises = _remove_raises_from_def_line(raw_line)
            if no_raises.byte_length() > 0:
                out.append(Intention("Remove 'raises' from function signature", "Mark function as non-raising", INT_QUICK_REPLACE_LINE, String(caret_line1) + "|" + no_raises, -1))
        else:
            var add_r = _add_raises_to_def_line(raw_line)
            if add_r.byte_length() > 0:
                out.append(Intention("Add 'raises' to function signature", "Allow function to propagate errors", INT_QUICK_REPLACE_LINE, String(caret_line1) + "|" + add_r, -1))
        if _add_return_none_to_def_line(raw_line).byte_length() > 0:
            out.append(Intention("Add return type '-> None'", "Explicitly annotate function as returning None", INT_MOJO_ADD_RETURN_NONE, "", -1))

    # 4) Add docstring stub for def / fn / struct / trait
    if (starts_with(t, "def ") or starts_with(t, "fn ") or starts_with(t, "struct ") or starts_with(t, "trait ")) and not _has_docstring_below(lines, caret_line1 - 1):
        out.append(Intention("Insert docstring stub", "Add triple-quoted documentation comment", INT_ADD_DOCSTRING, "", -1))

    # 5) Invert Mojo `if` / `elif` condition
    if _is_mojo_if_line(t):
        out.append(Intention("Invert 'if' condition", "Negate condition in current if statement", INT_MOJO_INVERT_IF, "", -1))

    # 6) Add explicit type annotation to `var x = <literal / Type(...)>`
    var inferred = _infer_mojo_var_type(raw_line)
    if inferred[0].byte_length() > 0:
        out.append(Intention("Add explicit type ': " + inferred[0] + "'", inferred[1], INT_MOJO_ADD_TYPE, inferred[0], -1))

    # 7) Surround statement with try / except
    if (
        not saw_wrap_try_qf
        and t.byte_length() > 0
        and not starts_with(t, "#")
        and not starts_with(t, "def ")
        and not starts_with(t, "fn ")
        and not starts_with(t, "struct ")
        and not starts_with(t, "trait ")
        and not starts_with(t, "from ")
        and not starts_with(t, "import ")
        and not starts_with(t, "else:")
        and not starts_with(t, "elif ")
        and not starts_with(t, "except")
        and not starts_with(t, "finally:")
        and t != "pass"
        and t != "break"
        and t != "continue"
    ):
        out.append(Intention("Surround with try / except", "Wrap current line in error handling block", INT_WRAP_TRY, "", -1))

    # 8) Optimize & sort imports (only when imports can actually be optimized or caret is on an import)
    if _count_import_lines(lines) >= 2 and (starts_with(t, "from ") or starts_with(t, "import ") or optimize_imports(text) != text):
        out.append(Intention("Optimize & sort imports", "Deduplicate and group stdlib / local imports (Ctrl+Alt+O)", INT_OPTIMIZE_IMPORTS, "", -1))

    return out^


# ---------------------------------------------------------------------------
# Mojo transformations
# ---------------------------------------------------------------------------

def insert_import_line(text: String, import_stmt: String) -> String:
    """Insert `from pkg import Sym` cleanly (merging into an existing single-line `from pkg import ...` if found)."""
    var lines = split_lines(text)
    var n = len(lines)

    # Try to merge into existing `from <mod> import <a, b>` line
    if starts_with(import_stmt, "from "):
        var imp_idx = str_find(import_stmt, " import ")
        if imp_idx > 5:
            var mod_prefix = substr(import_stmt, 0, imp_idx + 8)  # "from std.x import "
            var new_sym = str_strip(substr(import_stmt, imp_idx + 8, import_stmt.byte_length()))
            for k in range(n):
                var ln = trim_cr(lines[k])
                if starts_with(ln, mod_prefix) and str_find(ln, "(") < 0:
                    if str_find(ln, new_sym) >= 0:
                        return text
                    lines[k] = ln + ", " + new_sym
                    return _join_lines(lines)

    # Find insertion index: after optional module docstring and existing top-level imports
    var k = 0
    while k < n:
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0 or starts_with(t, "#"):
            k += 1
        else:
            break
    if k < n:
        var t = str_strip(trim_cr(lines[k]))
        if starts_with(t, "\"\"\"") or starts_with(t, "'''"):
            var delim = "\"\"\"" if starts_with(t, "\"\"\"") else "'''"
            var rest = substr(t, 3, t.byte_length())
            k += 1
            if str_find(rest, delim) < 0:
                while k < n:
                    if str_find(trim_cr(lines[k]), delim) >= 0:
                        k += 1
                        break
                    k += 1
    var ins = k
    var saw_import = False
    while k < n:
        var raw = trim_cr(lines[k])
        var t = str_strip(raw)
        if t.byte_length() == 0:
            k += 1
            continue
        if _indent_count(raw) == 0 and (starts_with(t, "from ") or starts_with(t, "import ")):
            saw_import = True
            ins = k + 1
            if str_find(t, "(") >= 0 and str_find(t, ")") < 0:
                k += 1
                while k < n and str_find(trim_cr(lines[k]), ")") < 0:
                    k += 1
                    ins = k + 1
            k += 1
        else:
            break

    var out = String()
    for j in range(ins):
        if j > 0:
            out += "\n"
        out += trim_cr(lines[j])
    if ins > 0:
        out += "\n"
    out += import_stmt
    if not saw_import and ins < n and str_strip(trim_cr(lines[ins])).byte_length() > 0:
        out += "\n"
    for j in range(ins, n):
        out += "\n" + trim_cr(lines[j])
    return out^


def optimize_imports(text: String) -> String:
    """Deduplicate and sort contiguous top-level single-line Mojo imports (std.* first, then local)."""
    var lines = split_lines(text)
    var n = len(lines)
    var first_imp = -1
    var last_imp = -1
    var k = 0
    while k < n:
        var raw = trim_cr(lines[k])
        var t = str_strip(raw)
        if t.byte_length() == 0 or starts_with(t, "#"):
            k += 1
            continue
        if first_imp < 0 and (starts_with(t, "\"\"\"") or starts_with(t, "'''")):
            var delim = "\"\"\"" if starts_with(t, "\"\"\"") else "'''"
            var rest = substr(t, 3, t.byte_length())
            k += 1
            if str_find(rest, delim) < 0:
                while k < n:
                    if str_find(trim_cr(lines[k]), delim) >= 0:
                        k += 1
                        break
                    k += 1
            continue
        if _indent_count(raw) == 0 and (starts_with(t, "from ") or starts_with(t, "import ")):
            if str_find(t, "(") >= 0 and str_find(t, ")") < 0:
                return text
            if first_imp < 0:
                first_imp = k
            last_imp = k
            k += 1
        else:
            if first_imp >= 0:
                break
            return text
    if first_imp < 0 or last_imp <= first_imp:
        return text

    var std_imps = List[String]()
    var local_imps = List[String]()
    var seen = List[String]()
    for i in range(first_imp, last_imp + 1):
        var t = str_strip(trim_cr(lines[i]))
        if t.byte_length() == 0:
            continue
        var dup = False
        for s in range(len(seen)):
            if seen[s] == t:
                dup = True
                break
        if dup:
            continue
        seen.append(t)
        if starts_with(t, "from std.") or starts_with(t, "import std.") or t == "import std":
            std_imps.append(t)
        else:
            local_imps.append(t)

    _sort_strings(std_imps)
    _sort_strings(local_imps)

    var out = String()
    for i in range(first_imp):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    if first_imp > 0:
        out += "\n"
    var wrote_any = False
    for i in range(len(std_imps)):
        if wrote_any:
            out += "\n"
        out += std_imps[i]
        wrote_any = True
    if len(std_imps) > 0 and len(local_imps) > 0:
        out += "\n"
    for i in range(len(local_imps)):
        if wrote_any:
            out += "\n"
        out += local_imps[i]
        wrote_any = True
    for i in range(last_imp + 1, n):
        out += "\n" + trim_cr(lines[i])
    return out^


def toggle_def_fn_line(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var t = str_strip(raw)
    if starts_with(t, "def "):
        lines[line1 - 1] = spaces(ind) + "fn " + substr(t, 4, t.byte_length())
    elif starts_with(t, "fn "):
        lines[line1 - 1] = spaces(ind) + "def " + substr(t, 3, t.byte_length())
    else:
        return text
    return _join_lines(lines)


def add_docstring_below(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var stub = spaces(ind + 4) + "\"\"\"TODO: describe.\"\"\""
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
        if i == line1 - 1:
            out += "\n" + stub
    return out^


def wrap_line_try_except(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var t = str_strip(raw)
    if t.byte_length() == 0:
        return text
    var blk = (
        spaces(ind) + "try:\n"
        + spaces(ind + 4) + t + "\n"
        + spaces(ind) + "except e:\n"
        + spaces(ind + 4) + "print(e)"
    )
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        if i == line1 - 1:
            out += blk
        else:
            out += trim_cr(lines[i])
    return out^


def apply_replace_line_payload(text: String, payload: String) -> String:
    """Apply a synthesized Quick-Fix payload encoded as `<line1>|<new_line>`."""
    var sep = str_find(payload, "|")
    if sep <= 0:
        return text
    var ln_str = substr(payload, 0, sep)
    var line1 = 0
    try:
        line1 = Int(ln_str)
    except e:
        return text
    var new_line = substr(payload, sep + 1, payload.byte_length())
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    lines[line1 - 1] = new_line
    return _join_lines(lines)


def invert_mojo_if_line(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var parts = _split_mojo_comment(str_strip(raw))
    var code = str_strip(parts[0])
    var cmt = parts[1]
    if not ends_with(code, ":"):
        return text
    var kw = String()
    var cond = String()
    if starts_with(code, "if "):
        kw = "if "
        cond = str_strip(substr(code, 3, code.byte_length() - 1))
    elif starts_with(code, "elif "):
        kw = "elif "
        cond = str_strip(substr(code, 5, code.byte_length() - 1))
    else:
        return text
    var inv = _negate_mojo_expr(cond)
    var tail = ("  " + cmt) if cmt.byte_length() > 0 else ""
    lines[line1 - 1] = spaces(ind) + kw + inv + ":" + tail
    return _join_lines(lines)


def add_mojo_var_type_line(text: String, line1: Int, ty: String) -> String:
    if ty.byte_length() == 0:
        return text
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var parts = _split_mojo_comment(str_strip(raw))
    var code = str_strip(parts[0])
    var cmt = parts[1]
    if not starts_with(code, "var "):
        return text
    var eq = str_find(code, "=")
    if eq <= 4:
        return text
    var lhs = str_strip(substr(code, 4, eq))
    if str_find(lhs, ":") >= 0:
        return text
    var rhs = str_strip(substr(code, eq + 1, code.byte_length()))
    var tail = ("  " + cmt) if cmt.byte_length() > 0 else ""
    lines[line1 - 1] = spaces(ind) + "var " + lhs + ": " + ty + " = " + rhs + tail
    return _join_lines(lines)


def add_mojo_return_none_line(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var updated = _add_return_none_to_def_line(trim_cr(lines[line1 - 1]))
    if updated.byte_length() == 0:
        return text
    lines[line1 - 1] = updated
    return _join_lines(lines)


# ---------------------------------------------------------------------------
# C / C++ / Header transformations
# ---------------------------------------------------------------------------

def make_c_header_guard_name(path: String) -> String:
    var nm = file_name(path)
    if nm.byte_length() == 0:
        return "HEADER_H"
    var out = String()
    var p = nm.unsafe_ptr()
    for i in range(nm.byte_length()):
        var c = Int(p[i])
        if c >= 97 and c <= 122:
            out += chr(c - 32)
        elif (c >= 65 and c <= 90) or (c >= 48 and c <= 57):
            if i == 0 and c >= 48 and c <= 57:
                out += "_"
            out += chr(c)
        else:
            out += "_"
    return out^


def _skip_c_preamble(lines: List[String]) -> Int:
    """Return first line index after leading comments, blank lines, #pragma once, header guard, and pre-include #defines."""
    var n = len(lines)
    var k = 0
    var in_block_comment = False
    while k < n:
        var t = str_strip(trim_cr(lines[k]))
        if in_block_comment:
            if str_find(t, "*/") >= 0:
                in_block_comment = False
            k += 1
            continue
        if t.byte_length() == 0 or starts_with(t, "//"):
            k += 1
            continue
        if starts_with(t, "/*"):
            if str_find(substr(t, 2, t.byte_length()), "*/") < 0:
                in_block_comment = True
            k += 1
            continue
        if starts_with(t, "#pragma once"):
            k += 1
            continue
        if starts_with(t, "#ifndef ") and k + 1 < n and starts_with(str_strip(trim_cr(lines[k + 1])), "#define "):
            k += 2
            continue
        if starts_with(t, "#define "):
            k += 1
            continue
        break
    return k


def insert_c_include(text: String, include_stmt: String) -> String:
    """Insert `#include <...>` cleanly right after existing #include directives (never above #pragma once or #defines)."""
    if _is_c_header_already_included(text, include_stmt):
        return text
    var lines = split_lines(text)
    var n = len(lines)
    var start = _skip_c_preamble(lines)
    var ins = start
    var saw_inc = False
    var k = start
    while k < n:
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0:
            k += 1
            continue
        if starts_with(t, "#include ") or starts_with(t, "#include<") or starts_with(t, "#include\""):
            saw_inc = True
            ins = k + 1
            k += 1
        else:
            break

    var out = String()
    for j in range(ins):
        if j > 0:
            out += "\n"
        out += trim_cr(lines[j])
    if ins > 0:
        out += "\n"
    out += include_stmt
    if not saw_inc and ins < n and str_strip(trim_cr(lines[ins])).byte_length() > 0:
        out += "\n"
    for j in range(ins, n):
        out += "\n" + trim_cr(lines[j])
    return out^


def add_c_pragma_once(text: String) -> String:
    var lines = split_lines(text)
    var n = len(lines)
    # Insert right after leading file header comments
    var k = 0
    var in_blk = False
    while k < n:
        var t = str_strip(trim_cr(lines[k]))
        if in_blk:
            if str_find(t, "*/") >= 0:
                in_blk = False
            k += 1
            continue
        if t.byte_length() == 0 or starts_with(t, "//"):
            k += 1
            continue
        if starts_with(t, "/*"):
            if str_find(substr(t, 2, t.byte_length()), "*/") < 0:
                in_blk = True
            k += 1
            continue
        break
    var out = String()
    for j in range(k):
        if j > 0:
            out += "\n"
        out += trim_cr(lines[j])
    if k > 0:
        out += "\n"
    out += "#pragma once"
    if k < n:
        if str_strip(trim_cr(lines[k])).byte_length() > 0:
            out += "\n"
        for j in range(k, n):
            out += "\n" + trim_cr(lines[j])
    return out^


def add_c_header_guard(text: String, macro: String) -> String:
    var lines = split_lines(text)
    var n = len(lines)
    var k = 0
    var in_blk = False
    while k < n:
        var t = str_strip(trim_cr(lines[k]))
        if in_blk:
            if str_find(t, "*/") >= 0:
                in_blk = False
            k += 1
            continue
        if t.byte_length() == 0 or starts_with(t, "//"):
            k += 1
            continue
        if starts_with(t, "/*"):
            if str_find(substr(t, 2, t.byte_length()), "*/") < 0:
                in_blk = True
            k += 1
            continue
        break
    var out = String()
    for j in range(k):
        if j > 0:
            out += "\n"
        out += trim_cr(lines[j])
    if k > 0:
        out += "\n"
    out += "#ifndef " + macro + "\n#define " + macro + "\n"
    for j in range(k, n):
        out += "\n" + trim_cr(lines[j])
    out += "\n\n#endif // " + macro
    return out^


def convert_pragma_once_to_guard(text: String, line1: Int, macro: String) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        if i == line1 - 1:
            out += "#ifndef " + macro + "\n#define " + macro
        else:
            out += trim_cr(lines[i])
    out += "\n\n#endif // " + macro
    return out^


def wrap_c_extern_c(text: String) -> String:
    var lines = split_lines(text)
    var n = len(lines)
    var start = _skip_c_preamble(lines)
    # Also skip top-level includes so extern "C" only wraps declarations
    var k = start
    while k < n:
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0 or starts_with(t, "#include"):
            k += 1
        else:
            break
    # Keep trailing #endif for include guard outside extern "C"
    var end_idx = n
    var scan = n - 1
    while scan >= k:
        var t = str_strip(trim_cr(lines[scan]))
        if t.byte_length() == 0:
            scan -= 1
            continue
        if starts_with(t, "#endif"):
            end_idx = scan
        break
    var out = String()
    for i in range(k):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    if k > 0:
        out += "\n"
    out += "#ifdef __cplusplus\nextern \"C\" {\n#endif\n"
    for i in range(k, end_idx):
        out += "\n" + trim_cr(lines[i])
    out += "\n\n#ifdef __cplusplus\n}\n#endif"
    for i in range(end_idx, n):
        out += "\n" + trim_cr(lines[i])
    return out^


def toggle_c_include_style(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var t = str_strip(raw)
    if not starts_with(t, "#include "):
        return text
    var rest = str_strip(substr(t, 9, t.byte_length()))
    if starts_with(rest, "\"") and ends_with(rest, "\"") and rest.byte_length() >= 3:
        var inner = substr(rest, 1, rest.byte_length() - 1)
        lines[line1 - 1] = spaces(ind) + "#include <" + inner + ">"
    elif starts_with(rest, "<") and ends_with(rest, ">") and rest.byte_length() >= 3:
        var inner = substr(rest, 1, rest.byte_length() - 1)
        lines[line1 - 1] = spaces(ind) + "#include \"" + inner + "\""
    else:
        return text
    return _join_lines(lines)


def replace_c_null_with_nullptr(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var ln = trim_cr(lines[line1 - 1])
    var n = ln.byte_length()
    var p = ln.unsafe_ptr()
    var out = String()
    var in_str = False
    var in_chr = False
    var i = 0
    while i < n:
        var c = Int(p[i])
        if not in_str and not in_chr and c == 47 and i + 1 < n and Int(p[i + 1]) == 47:
            out += substr(ln, i, n)
            break
        if not in_chr and c == 34 and (i == 0 or Int(p[i - 1]) != 92):
            in_str = not in_str
            out += substr(ln, i, i + 1)
            i += 1
            continue
        if not in_str and c == 39 and (i == 0 or Int(p[i - 1]) != 92):
            in_chr = not in_chr
            out += substr(ln, i, i + 1)
            i += 1
            continue
        if not in_str and not in_chr and i + 4 <= n and substr(ln, i, i + 4) == "NULL":
            var left_ok = (i == 0) or (not _is_ident_byte(Int(p[i - 1])))
            var right_ok = (i + 4 == n) or (not _is_ident_byte(Int(p[i + 4])))
            if left_ok and right_ok:
                out += "nullptr"
                i += 4
                continue
        out += substr(ln, i, i + 1)
        i += 1
    lines[line1 - 1] = out
    return _join_lines(lines)


def _negate_c_expr(expr: String) -> String:
    var s = str_strip(expr)
    if s.byte_length() == 0:
        return s
    # Strip single outer `!(...)` or `!ident`
    if starts_with(s, "!"):
        var rest = str_strip(substr(s, 1, s.byte_length()))
        if starts_with(rest, "(") and ends_with(rest, ")"):
            # Verify the opening '(' matches the final ')'
            var depth = 0
            var wraps_all = True
            for i in range(rest.byte_length()):
                var c = Int(rest.unsafe_ptr()[i])
                if c == 40:
                    depth += 1
                elif c == 41:
                    depth -= 1
                    if depth == 0 and i < rest.byte_length() - 1:
                        wraps_all = False
                        break
            if wraps_all:
                return str_strip(substr(rest, 1, rest.byte_length() - 1))
        var is_simple = True
        for i in range(rest.byte_length()):
            var c = Int(rest.unsafe_ptr()[i])
            if not _is_ident_byte(c) and c != 46 and c != 45 and c != 62:
                is_simple = False
                break
        if is_simple and rest.byte_length() > 0:
            return rest

    # Scan top-level (depth 0) for logical operators && / || or single relational op
    var n = s.byte_length()
    var p = s.unsafe_ptr()
    var depth = 0
    var has_logic = False
    var rel_pos = -1
    var rel_len = 0
    var rel_inv = String()
    for i in range(n):
        var c = Int(p[i])
        if c == 40 or c == 91:
            depth += 1
        elif c == 41 or c == 93:
            if depth > 0:
                depth -= 1
        elif depth == 0:
            var nxt = Int(p[i + 1]) if i + 1 < n else 0
            if (c == 38 and nxt == 38) or (c == 124 and nxt == 124):
                has_logic = True
                break
            if rel_pos < 0:
                if c == 61 and nxt == 61:
                    rel_pos = i
                    rel_len = 2
                    rel_inv = "!="
                elif c == 33 and nxt == 61:
                    rel_pos = i
                    rel_len = 2
                    rel_inv = "=="
                elif c == 60 and nxt == 61:
                    rel_pos = i
                    rel_len = 2
                    rel_inv = ">"
                elif c == 62 and nxt == 61:
                    rel_pos = i
                    rel_len = 2
                    rel_inv = "<"
                elif c == 60 and nxt != 60:
                    rel_pos = i
                    rel_len = 1
                    rel_inv = ">="
                elif c == 62 and nxt != 62 and (i == 0 or Int(p[i - 1]) != 45):
                    rel_pos = i
                    rel_len = 1
                    rel_inv = "<="
    if not has_logic and rel_pos > 0:
        var lhs = str_strip(substr(s, 0, rel_pos))
        var rhs = str_strip(substr(s, rel_pos + rel_len, n))
        return lhs + " " + rel_inv + " " + rhs

    var simple = True
    for i in range(n):
        var c = Int(p[i])
        if not _is_ident_byte(c) and c != 46 and c != 45 and c != 62:
            simple = False
            break
    if simple:
        return "!" + s
    return "!(" + s + ")"


def invert_c_if_line(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var lp = str_find(raw, "(")
    if lp < 0:
        return text
    var depth = 0
    var rp = -1
    for i in range(lp, raw.byte_length()):
        var c = Int(raw.unsafe_ptr()[i])
        if c == 40:
            depth += 1
        elif c == 41:
            depth -= 1
            if depth == 0:
                rp = i
                break
    if rp <= lp + 1:
        return text
    var cond = substr(raw, lp + 1, rp)
    var inv = _negate_c_expr(cond)
    lines[line1 - 1] = substr(raw, 0, lp + 1) + inv + substr(raw, rp, raw.byte_length())
    return _join_lines(lines)


def _extract_c_param_name(param: String) -> String:
    var s = str_strip(param)
    if s.byte_length() == 0 or s == "void" or s == "...":
        return String()
    # Strip default value `= ...`
    var eq = str_find(s, "=")
    if eq >= 0:
        s = str_strip(substr(s, 0, eq))
    # Strip array brackets `[...]`
    var br = str_find(s, "[")
    if br >= 0:
        s = str_strip(substr(s, 0, br))
    # Extract trailing identifier
    var n = s.byte_length()
    var end = n
    while end > 0 and not _is_ident_byte(Int(s.unsafe_ptr()[end - 1])):
        end -= 1
    var start = end
    while start > 0 and _is_ident_byte(Int(s.unsafe_ptr()[start - 1])):
        start -= 1
    if start == 0 or start >= end:
        return String()  # Single token without type (unnamed param like `int`)
    return substr(s, start, end)


def _extract_c_decl_name(code: String) -> String:
    var lp = str_find(code, "(")
    var head = str_strip(substr(code, 0, lp)) if lp > 0 else code
    var end = head.byte_length()
    while end > 0 and not _is_ident_byte(Int(head.unsafe_ptr()[end - 1])):
        end -= 1
    var start = end
    while start > 0 and _is_ident_byte(Int(head.unsafe_ptr()[start - 1])):
        start -= 1
    if start < end:
        return substr(head, start, end)
    return String()


def add_c_doxygen_above(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var pad = spaces(ind)
    var code = _strip_c_line_comment(raw)

    var name = _extract_c_decl_name(code)
    var brief = "TODO: describe " + name + "." if name.byte_length() > 0 else "TODO: describe."
    var doc = pad + "/**\n" + pad + " * @brief " + brief + "\n"

    var is_type = (
        starts_with(code, "struct ") or starts_with(code, "class ")
        or starts_with(code, "enum ") or starts_with(code, "union ")
    )
    var lp = str_find(code, "(")
    if not is_type and lp > 0:
        # Find matching ')'
        var depth = 0
        var rp = -1
        for i in range(lp, code.byte_length()):
            var c = Int(code.unsafe_ptr()[i])
            if c == 40:
                depth += 1
            elif c == 41:
                depth -= 1
                if depth == 0:
                    rp = i
                    break
        if rp > lp + 1:
            var plist = substr(code, lp + 1, rp)
            # Split by top-level ','
            var seg_start = 0
            var d = 0
            for i in range(plist.byte_length() + 1):
                var at_end = (i == plist.byte_length())
                var ch = Int(plist.unsafe_ptr()[i]) if not at_end else 44
                if not at_end:
                    if ch == 40 or ch == 60 or ch == 91:
                        d += 1
                    elif ch == 41 or ch == 62 or ch == 93:
                        if d > 0:
                            d -= 1
                if at_end or (d == 0 and ch == 44):
                    var pn = _extract_c_param_name(substr(plist, seg_start, i))
                    if pn.byte_length() > 0:
                        doc += pad + " * @param " + pn + "\n"
                    seg_start = i + 1
        var before = str_strip(substr(code, 0, lp))
        var is_void = (
            starts_with(before, "void ")
            or str_find(before, " void ") >= 0
        ) and str_find(before, "void*") < 0 and str_find(before, "void *") < 0
        if not is_void:
            doc += pad + " * @return\n"

    doc += pad + " */"
    var out = String()
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        if i == line1 - 1:
            out += doc + "\n" + trim_cr(lines[i])
        else:
            out += trim_cr(lines[i])
    return out^


def generate_c_func_body(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var code = _strip_c_line_comment(raw)
    if not ends_with(code, ";"):
        return text
    var sig = str_strip(substr(code, 0, code.byte_length() - 1))
    var pad = spaces(ind)
    lines[line1 - 1] = pad + sig + " {\n" + pad + "    // TODO: implement\n" + pad + "}"
    return _join_lines(lines)


def split_c_decl_line(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var pad = spaces(ind)
    var code = _strip_c_line_comment(raw)
    if not _can_split_c_decl(code):
        return text
    var eq = str_find(code, "=")
    if eq <= 2:
        return text
    var lhs = str_strip(substr(code, 0, eq))
    var rhs = str_strip(substr(code, eq + 1, code.byte_length() - 1))
    # Extract variable identifier at the end of lhs
    var n = lhs.byte_length()
    var s = n
    while s > 0 and _is_ident_byte(Int(lhs.unsafe_ptr()[s - 1])):
        s -= 1
    if s == 0 or s >= n:
        return text
    var var_name = substr(lhs, s, n)
    lines[line1 - 1] = pad + lhs + ";\n" + pad + var_name + " = " + rhs + ";"
    return _join_lines(lines)


def wrap_c_line_try_catch(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var pad = spaces(ind)
    var t = str_strip(raw)
    if t.byte_length() == 0:
        return text
    lines[line1 - 1] = (
        pad + "try {\n"
        + pad + "    " + t + "\n"
        + pad + "} catch (const std::exception& e) {\n"
        + pad + "    (void)e;\n"
        + pad + "}"
    )
    return _join_lines(lines)


def wrap_c_line_if(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var ind = _indent_count(raw)
    var pad = spaces(ind)
    var t = str_strip(raw)
    if t.byte_length() == 0:
        return text
    lines[line1 - 1] = (
        pad + "if (/* condition */) {\n"
        + pad + "    " + t + "\n"
        + pad + "}"
    )
    return _join_lines(lines)


def wrap_c_line_ifdef(text: String, line1: Int) -> String:
    var lines = split_lines(text)
    if line1 < 1 or line1 > len(lines):
        return text
    var raw = trim_cr(lines[line1 - 1])
    var t = trim_cr(raw)
    if str_strip(t).byte_length() == 0:
        return text
    lines[line1 - 1] = "#ifdef DEBUG\n" + t + "\n#endif"
    return _join_lines(lines)


def optimize_c_includes(text: String) -> String:
    """Deduplicate and sort contiguous top-level #include block (local \"...\" first, Windows core headers pinned, then <...>)."""
    var lines = split_lines(text)
    var n = len(lines)
    var start = _skip_c_preamble(lines)
    var first_inc = -1
    var last_inc = -1
    var k = start
    while k < n:
        var raw = trim_cr(lines[k])
        var t = str_strip(raw)
        if t.byte_length() == 0:
            k += 1
            continue
        if starts_with(t, "#include ") or starts_with(t, "#include<") or starts_with(t, "#include\""):
            if first_inc < 0:
                first_inc = k
            last_inc = k
            k += 1
        else:
            break
    if first_inc < 0 or last_inc <= first_inc:
        return text

    var local_incs = List[String]()
    var win_core = List[String]()
    var sys_incs = List[String]()
    var seen = List[String]()
    for i in range(first_inc, last_inc + 1):
        var t = str_strip(trim_cr(lines[i]))
        if t.byte_length() == 0:
            continue
        var dup = False
        for s in range(len(seen)):
            if seen[s] == t:
                dup = True
                break
        if dup:
            continue
        seen.append(t)
        if str_find(t, "\"") >= 0:
            local_incs.append(t)
        elif str_find(t.lower(), "<winsock2.h>") >= 0 or str_find(t.lower(), "<windows.h>") >= 0:
            win_core.append(t)
        else:
            sys_incs.append(t)

    _sort_strings(local_incs)
    _sort_strings(sys_incs)

    var out = String()
    for i in range(first_inc):
        if i > 0:
            out += "\n"
        out += trim_cr(lines[i])
    if first_inc > 0:
        out += "\n"
    var wrote_any = False
    for i in range(len(local_incs)):
        if wrote_any:
            out += "\n"
        out += local_incs[i]
        wrote_any = True
    if len(local_incs) > 0 and (len(win_core) > 0 or len(sys_incs) > 0):
        out += "\n"
    for i in range(len(win_core)):
        if wrote_any:
            out += "\n"
        out += win_core[i]
        wrote_any = True
    for i in range(len(sys_incs)):
        if wrote_any:
            out += "\n"
        out += sys_incs[i]
        wrote_any = True
    for i in range(last_inc + 1, n):
        out += "\n" + trim_cr(lines[i])
    return out^


def optimize_imports_for_file(text: String, path: String) -> String:
    """Dispatch Ctrl+Alt+O Optimize Imports / Includes by file type."""
    if is_c_family_path(path):
        return optimize_c_includes(text)
    if _is_mojo_or_py_path(path):
        return optimize_imports(text)
    return text
