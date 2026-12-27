"""Language-aware editor commands shared by toolbar and keyboard actions."""

from src.editor.lexer import language_name


def line_comment(path: String) -> String:
    var lang = language_name(path)
    if lang == "SQL":
        return "--"
    if (
        lang == "JavaScript" or lang == "TypeScript" or lang == "C"
        or lang == "C++" or lang == "Objective-C" or lang == "CUDA"
    ):
        return "//"
    if lang == "INI":
        return ";"
    if lang == "JSON" or lang == "Markdown" or lang == "Plain Text":
        return ""
    return "#"


def parse_location(text: String) -> Tuple[Int, Int]:
    """Parse 1-based line[:column]. Zeroes mean invalid input."""
    var line = 0
    var value = 0
    for cp in text.codepoints():
        var c = Int(cp)
        if c == 58 and line == 0 and value > 0:
            line = value
            value = 0
        elif c >= 48 and c <= 57:
            value = value * 10 + c - 48
            if value > 2147483647:
                return (0, 0)
        else:
            return (0, 0)
    if value == 0:
        return (0, 0)
    if line == 0:
        return (value, 1)
    return (line, value)
