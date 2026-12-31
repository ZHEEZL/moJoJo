"""Lightweight ANSI SGR color parser for rich colored Integrated Terminal output."""

from std.collections import List
from src.core.util import substr


@fieldwise_init
struct AnsiSpan(Movable, Copyable, ImplicitlyCopyable):
    var text: String
    var fg: Int       # -1 = default text color, 0..15 = ANSI 16-color index
    var bold: Bool


def ansi_palette_color(idx: Int, is_dark: Bool, default_fg: UInt32) -> UInt32:
    """JetBrains PyCharm New UI ANSI 16-color terminal palette."""
    if idx < 0 or idx > 15:
        return default_fg
    if is_dark:
        if idx == 0: return 0xFF4C5058
        if idx == 1: return 0xFFF75464
        if idx == 2: return 0xFF57965C
        if idx == 3: return 0xFFE5C07B
        if idx == 4: return 0xFF548AF7
        if idx == 5: return 0xFFC678DD
        if idx == 6: return 0xFF56B6C2
        if idx == 7: return 0xFFDFE1E5
        if idx == 8: return 0xFF6F737A
        if idx == 9: return 0xFFFF7A85
        if idx == 10: return 0xFF73BD79
        if idx == 11: return 0xFFF2D06B
        if idx == 12: return 0xFF78A9FF
        if idx == 13: return 0xFFD896F2
        if idx == 14: return 0xFF6ED5E3
        return 0xFFFFFFFF
    else:
        if idx == 0: return 0xFF1F2328
        if idx == 1: return 0xFFCF222E
        if idx == 2: return 0xFF1A7F37
        if idx == 3: return 0xFF9A6700
        if idx == 4: return 0xFF0969DA
        if idx == 5: return 0xFF8250DF
        if idx == 6: return 0xFF1B7C83
        if idx == 7: return 0xFF59636E
        if idx == 8: return 0xFF6E7781
        if idx == 9: return 0xFFA40E26
        if idx == 10: return 0xFF2DA44E
        if idx == 11: return 0xFFBF8700
        if idx == 12: return 0xFF218BFF
        if idx == 13: return 0xFFA475F9
        if idx == 14: return 0xFF3192AA
        return 0xFF000000


def clean_ansi_keep_sgr(raw: String) -> String:
    """Clean ConPTY cursor/erase sequences (including CSI 2J/3J) while preserving SGR color `\x1b[...m` codes."""
    var n = raw.byte_length()
    var p = raw.unsafe_ptr()
    var out = String()
    var i = 0
    while i < n:
        var c = Int(p[unsafe_offset=i])
        if c == 27 and i + 1 < n:
            var nx = Int(p[unsafe_offset=i + 1])
            if nx == 91:  # CSI ESC [ ...
                var j = i + 2
                while j < n:
                    var ch = Int(p[unsafe_offset=j])
                    if ch >= 64 and ch <= 126:
                        if ch == 109:  # 'm' -> SGR color sequence: KEEP!
                            out += substr(raw, i, j + 1)
                        elif ch == 74:  # 'J' -> erase screen
                            var params = substr(raw, i + 2, j)
                            if params == "2" or params == "3":
                                out = String()
                        j += 1
                        break
                    j += 1
                i = j
                continue
            elif nx == 93:  # OSC ESC ] ... BEL or ST
                i += 2
                while i < n:
                    var ch = Int(p[unsafe_offset=i])
                    if ch == 7:
                        i += 1
                        break
                    if ch == 27 and i + 1 < n and Int(p[unsafe_offset=i + 1]) == 92:
                        i += 2
                        break
                    i += 1
                continue
            i += 2
            continue
        if c == 13:
            i += 1
            continue
        out += substr(raw, i, i + 1)
        i += 1
    # Trim leading blank lines emitted by ConPTY initialization
    var start = 0
    var on = out.byte_length()
    var op = out.unsafe_ptr()
    while start < on:
        var ls = start
        while ls < on and (Int(op[unsafe_offset=ls]) == 32 or Int(op[unsafe_offset=ls]) == 9):
            ls += 1
        if ls < on and Int(op[unsafe_offset=ls]) == 10:
            start = ls + 1
        else:
            break
    if start > 0:
        return substr(out, start, on)
    return out^


def parse_ansi_line(line: String) -> List[AnsiSpan]:
    """Parse a single line with optional `\x1b[...m` SGR codes into colored AnsiSpan segments."""
    var spans = List[AnsiSpan]()
    var n = line.byte_length()
    var p = line.unsafe_ptr()
    var cur_fg = -1
    var cur_bold = False
    var seg_start = 0
    var i = 0
    while i < n:
        var c = Int(p[unsafe_offset=i])
        if c == 27 and i + 1 < n and Int(p[unsafe_offset=i + 1]) == 91:
            if i > seg_start:
                spans.append(AnsiSpan(substr(line, seg_start, i), cur_fg, cur_bold))
            var j = i + 2
            while j < n and not (Int(p[unsafe_offset=j]) >= 64 and Int(p[unsafe_offset=j]) <= 126):
                j += 1
            if j < n and Int(p[unsafe_offset=j]) == 109:
                # Parse semicolon-separated SGR numbers
                var params = substr(line, i + 2, j)
                if params.byte_length() == 0:
                    cur_fg = -1
                    cur_bold = False
                else:
                    var ps = 0
                    for k in range(params.byte_length() + 1):
                        if k == params.byte_length() or Int(params.unsafe_ptr()[unsafe_offset=k]) == 59:
                            var tok = substr(params, ps, k)
                            var code = -1
                            try:
                                code = Int(tok)
                            except e:
                                code = -1
                            if code == 0:
                                cur_fg = -1
                                cur_bold = False
                            elif code == 1:
                                cur_bold = True
                            elif code == 22:
                                cur_bold = False
                            elif code == 39:
                                cur_fg = -1
                            elif code >= 30 and code <= 37:
                                cur_fg = code - 30
                            elif code >= 90 and code <= 97:
                                cur_fg = 8 + (code - 90)
                            ps = k + 1
            i = j + 1 if j < n else n
            seg_start = i
            continue
        i += 1
    if seg_start < n:
        spans.append(AnsiSpan(substr(line, seg_start, n), cur_fg, cur_bold))
    return spans^
