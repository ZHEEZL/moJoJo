"""Scintilla editor configuration and text access for moJoJo."""

from std.collections import List
from src.platform import host
from src.ui.theme import Theme
from src.editor.lexer import LexResult

comptime SCI_GETLENGTH = 2006
comptime SCI_GETCURRENTPOS = 2008
comptime SCI_REDO = 2011
comptime SCI_SELECTALL = 2013
comptime SCI_SETSAVEPOINT = 2014
comptime SCI_SETUNDOSAVEPOINT = 2791
comptime SCI_GOTOPOS = 2025
comptime SCI_SETTABWIDTH = 2036
comptime SCI_SETCODEPAGE = 2037
comptime SCI_STYLECLEARALL = 2050
comptime SCI_SETCARETFORE = 2069
comptime SCI_SETSELBACK = 2068
comptime SCI_SETSELFORE = 2067
comptime SCI_BEGINUNDOACTION = 2078
comptime SCI_ENDUNDOACTION = 2079
comptime SCI_SETCARETLINEVISIBLE = 2096
comptime SCI_SETCARETLINEBACK = 2098
comptime SCI_SETCARETLINEVISIBLEALWAYS = 2655
comptime SCI_GETMODIFY = 2159
comptime SCI_SETSEL = 2160
comptime SCI_EMPTYUNDOBUFFER = 2175
comptime SCI_UNDO = 2176
comptime SCI_CUT = 2177
comptime SCI_COPY = 2178
comptime SCI_PASTE = 2179
comptime SCI_CLEAR = 2180
comptime SCI_SETUSETABS = 2124
comptime SCI_GETLINECOUNT = 2154
comptime SCI_COUNTCHARACTERS = 2633
comptime SCI_FINDCOLUMN = 2456
comptime SCI_SETMARGINLEFT = 2155
comptime SCI_SETMARGINRIGHT = 2157
comptime SCI_SETMARGINTYPEN = 2240
comptime SCI_SETMARGINWIDTHN = 2242
comptime SCI_SETMARGINCURSORN = 2248
comptime SC_CURSORARROW = 2
comptime SCI_SETWRAPMODE = 2268
comptime SCI_GETFIRSTVISIBLELINE = 2152
comptime SCI_SETFIRSTVISIBLELINE = 2613
comptime SCI_LINESONSCREEN = 2370
comptime SCI_SETINDENTATIONGUIDES = 2132
comptime SCI_SETHIGHLIGHTGUIDE = 2134
comptime SCI_SETEDGECOLUMN = 2361
comptime SCI_SETEDGEMODE = 2363
comptime SCI_SETEDGECOLOUR = 2365
comptime SCI_SETEXTRAASCENT = 2525
comptime SCI_SETEXTRADESCENT = 2527
comptime SCI_SETENDATLASTLINE = 2277
comptime SCI_SETSCROLLWIDTHTRACKING = 2516
comptime SCI_DELETERANGE = 2645

# folding / braces / multiple selection / line endings
comptime SCI_SETFOLDLEVEL = 2222
comptime SCI_SETFOLDFLAGS = 2233
comptime SCI_TOGGLEFOLD = 2231
comptime SCI_FOLDALL = 2662
comptime SC_FOLDACTION_CONTRACT = 0
comptime SC_FOLDACTION_EXPAND = 1
comptime SCI_GETFOLDLEVEL = 2223
comptime SCI_FOLDLINE = 2237
comptime SCI_CONTRACTEDFOLDNEXT = 2618
comptime SCI_GETXOFFSET = 2398
comptime SCI_SETMARGINMASKN = 2244
comptime SCI_SETMARGINSENSITIVEN = 2246
comptime SCI_SETVIEWWS = 2021
comptime SCI_SETWHITESPACEFORE = 2084
comptime SCWS_INVISIBLE = 0
comptime SCWS_VISIBLEALWAYS = 1
comptime SC_WRAP_NONE = 0
comptime SC_WRAP_WORD = 1
comptime SCI_SETMARGINBACKN = 2250
comptime SCI_SETMARGINS = 2252
comptime SCI_SETFOLDMARGINCOLOUR = 2290
comptime SCI_SETFOLDMARGINHICOLOUR = 2291
comptime SCI_MARKERDEFINE = 2040
comptime SCI_MARKERSETFORE = 2041
comptime SCI_MARKERSETBACK = 2042
comptime SCI_MARKERADD = 2043
comptime SCI_MARKERDELETE = 2044
comptime SCI_MARKERDELETEALL = 2045
comptime SCI_MARKERLINEFROMHANDLE = 2017
comptime SCI_MARKERGET = 2046
comptime SCI_EOLANNOTATIONSETVISIBLE = 2745
comptime EOLANNOTATION_STANDARD = 1
comptime SC_MARK_SHORTARROW = 4
comptime SC_MARK_BOOKMARK = 31
comptime SC_MARK_BAR = 33
comptime MARK_RUN = 1
comptime MARK_BOOKMARK = 2
comptime MARK_GIT_ADD = 3
comptime MARK_GIT_MOD = 4
comptime MARK_GIT_DEL = 5
comptime MARK_TEST_FAIL = 6
comptime MARK_TEST_SKIP = 7
comptime MARK_BREAK = 8
comptime MARK_PAUSED = 9
comptime MARK_INSTRUCTION = 10
comptime MARK_MUTED = 11
comptime MARK_LOG = 12
comptime MARK_RULE = 13
comptime SC_MARK_CIRCLEPLUS = 18
comptime SC_MARK_ROUNDRECT = 1
comptime SC_MARK_CIRCLE = 0
comptime SC_MARK_BACKGROUND = 22
comptime SCI_GETSELECTIONS = 2570
comptime SCI_ADDSELECTION = 2573
comptime SCI_SELECTIONISRECTANGLE = 2372
comptime SCI_SETMAINSELECTION = 2574
comptime SCI_SCROLLCARET = 2169
comptime SCI_POSITIONAFTER = 2418
comptime SCI_GETCOLUMN = 2129
comptime SCI_SETVIRTUALSPACEOPTIONS = 2596
comptime SCI_GETVIRTUALSPACEOPTIONS = 2597
comptime SCI_SETSELECTIONNCARETVIRTUALSPACE = 2580
comptime SCI_SETSELECTIONNANCHORVIRTUALSPACE = 2582
comptime SCI_GETSELECTIONNCARETVIRTUALSPACE = 2581
comptime SCI_GETMAINSELECTION = 2575
comptime SCI_GETSELECTIONNCARET = 2577
comptime SCI_GETSELECTIONNANCHOR = 2579
comptime SCI_GETSELECTIONNSTART = 2585
comptime SCI_GETSELECTIONNEND = 2587
comptime SCI_DROPSELECTIONN = 2671
comptime SCI_BRACEHIGHLIGHT = 2351
comptime SCI_BRACEBADLIGHT = 2352
comptime SCI_BRACEMATCH = 2353
comptime SCI_SETTABINDENTS = 2260
comptime SCI_SETBACKSPACEUNINDENTS = 2262
comptime SCI_SETMULTIPLESELECTION = 2563
comptime SCI_SETADDITIONALSELECTIONTYPING = 2565
comptime SCI_SETMULTIPASTE = 2614
comptime SCI_SETCARETWIDTH = 2188
comptime SCI_SETREADONLY = 2171
comptime SCI_SETHSCROLLBAR = 2130
comptime SCI_SETVSCROLLBAR = 2280
comptime SCI_SETSCROLLWIDTH = 2274
comptime SCI_SETZOOM = 2373
comptime SCI_REPLACESEL = 2170
comptime SCI_GETLINEINDENTATION = 2127
comptime SCI_GETLINEINDENTPOSITION = 2128
comptime SCI_GETCURLINE = 2027
comptime SCI_POSITIONFROMLINE = 2167
comptime SCI_GETANCHOR = 2009
comptime SCI_GETEOLMODE = 2030
comptime SCI_SETEOLMODE = 2031
comptime SCI_CONVERTEOLS = 2029
comptime SCI_LINEFROMPOSITION = 2166
comptime SCI_GETLINEENDPOSITION = 2136
comptime SCI_GETCHARAT = 2007
comptime SCI_INSERTTEXT = 2003
comptime SCI_SETEMPTYSELECTION = 2556
comptime SCI_GETSELECTIONSTART = 2143
comptime SCI_GETSELECTIONEND = 2145
comptime SCI_INDICSETSTYLE = 2080
comptime SCI_INDICSETFORE = 2082
comptime SCI_INDICSETALPHA = 2523
comptime SCI_INDICSETUNDER = 2510
comptime SCI_INDICSETOUTLINEALPHA = 2558
comptime SCI_SETMOUSEDWELLTIME = 2264
comptime SCI_SETINDICATORCURRENT = 2500
comptime SCI_INDICATORFILLRANGE = 2504
comptime SCI_INDICATORCLEARRANGE = 2505
comptime INDIC_SQUIGGLE = 1
comptime INDIC_STRAIGHTBOX = 8
comptime INDIC_ERROR = 0
comptime INDIC_WARNING = 1
comptime INDIC_HIGHLIGHT = 2
comptime INDIC_FIND = 3
comptime INDIC_FIND_SCOPE = 4

comptime SC_MARGIN_SYMBOL = 0
comptime SC_MARGIN_COLOUR = 6
comptime SC_MASK_FOLDERS = 0xFE000000
comptime SC_MARKNUM_FOLDEREND = 25
comptime SC_MARKNUM_FOLDEROPENMID = 26
comptime SC_MARKNUM_FOLDERMIDTAIL = 27
comptime SC_MARKNUM_FOLDERTAIL = 28
comptime SC_MARKNUM_FOLDERSUB = 29
comptime SC_MARKNUM_FOLDER = 30
comptime SC_MARKNUM_FOLDEROPEN = 31
comptime SC_MARK_EMPTY = 5
comptime SC_MARK_ARROW = 2
comptime SC_MARK_ARROWDOWN = 6
comptime SC_MARK_VLINE = 9
comptime SC_MARK_CHARACTER = 10000
comptime SC_IV_LOOKBOTH = 3
comptime EDGE_LINE = 1

comptime STYLE_DEFAULT = 32
comptime STYLE_LINENUMBER = 33
comptime STYLE_BRACELIGHT = 34
comptime STYLE_BRACEBAD = 35
comptime STYLE_INDENTGUIDE = 37
comptime STYLE_FOLDMARGIN = 39
comptime STYLE_EOL_ANNOT = 40


def _ref(c: UInt32) -> Int:
    return Int(((c & 0xFF) << 16) | (c & 0xFF00) | ((c >> 16) & 0xFF))


def configure(th: Theme, font: String, size_px: Float32, scale: Float32) -> None:
    host.sci_set_dark(th.is_dark)
    host.sci_send(SCI_SETHSCROLLBAR, 0, 0)
    host.sci_send(SCI_SETVSCROLLBAR, 0, 0)
    host.sci_send(SCI_SETSCROLLWIDTH, 100, 0)
    host.sci_send(SCI_SETSCROLLWIDTHTRACKING, 1, 0)
    host.sci_send(SCI_SETENDATLASTLINE, 0, 0)

    host.sci_style_set(STYLE_DEFAULT, th.editor_fg, th.editor_bg, False, False, False, font, size_px)
    host.sci_send(SCI_STYLECLEARALL, 0, 0)

    host.sci_style_set(1, th.syn_keyword, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(2, th.syn_type, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(3, th.syn_string, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(4, th.syn_comment, th.editor_bg, False, True, False, font, size_px)
    host.sci_style_set(5, th.syn_operator, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(6, th.syn_func, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(7, th.syn_decorator, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(8, th.syn_self, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(9, th.syn_number, th.editor_bg, False, False, False, font, size_px)

    var small = size_px - Float32(1.0)
    if small < Float32(9.0):
        small = Float32(9.0)
    host.sci_style_set(STYLE_LINENUMBER, th.gutter_fg, th.gutter_bg, False, False, False, font, small)
    host.sci_style_set(STYLE_INDENTGUIDE, th.border_soft, th.editor_bg, False, False, False, font, size_px)

    # Airy PyCharm-style line spacing and subtle left/right editor padding
    host.sci_send(SCI_SETEXTRAASCENT, Int(Float32(2) * scale), 0)
    host.sci_send(SCI_SETEXTRADESCENT, Int(Float32(2) * scale), 0)
    host.sci_send(SCI_SETMARGINLEFT, 0, Int(Float32(10) * scale))
    host.sci_send(SCI_SETMARGINRIGHT, 0, Int(Float32(10) * scale))

    # Scintilla defaults to a reversed arrow in the gutter. Leave text and
    # selection cursor handling to the editor and use the system arrow here.
    host.sci_send(SCI_SETMARGINS, 5, 0)
    for margin in range(5):
        host.sci_send(SCI_SETMARGINCURSORN, margin, SC_CURSORARROW)

    # Margin 0: line numbers (matches editor bg seamlessly like PyCharm New UI)
    host.sci_send(SCI_SETMARGINTYPEN, 0, 1)  # SC_MARGIN_NUMBER
    host.sci_send(SCI_SETMARGINWIDTHN, 0, Int(Float32(42) * scale))

    # Margin 1: PyCharm-style clickable green Run gutter arrow & gold Bookmark marker
    host.sci_send(SCI_SETMARGINTYPEN, 1, SC_MARGIN_SYMBOL)
    host.sci_send(SCI_SETMARGINMASKN, 1, (1 << MARK_RUN) | (1 << MARK_BOOKMARK) | (1 << MARK_TEST_FAIL) | (1 << MARK_TEST_SKIP) | (1 << MARK_INSTRUCTION))
    host.sci_send(SCI_SETMARGINWIDTHN, 1, Int(Float32(16) * scale))
    host.sci_send(SCI_SETMARGINSENSITIVEN, 1, 1)
    host.sci_send(SCI_SETMARGINBACKN, 1, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERDEFINE, MARK_RUN, SC_MARK_SHORTARROW)
    host.sci_send(SCI_MARKERSETFORE, MARK_RUN, _ref(th.run_green))
    host.sci_send(SCI_MARKERSETBACK, MARK_RUN, _ref(th.run_green))
    host.sci_send(SCI_MARKERDEFINE, MARK_TEST_FAIL, SC_MARK_SHORTARROW)
    host.sci_send(SCI_MARKERSETFORE, MARK_TEST_FAIL, _ref(th.error))
    host.sci_send(SCI_MARKERSETBACK, MARK_TEST_FAIL, _ref(th.error))
    host.sci_send(SCI_MARKERDEFINE, MARK_TEST_SKIP, SC_MARK_SHORTARROW)
    host.sci_send(SCI_MARKERSETFORE, MARK_TEST_SKIP, _ref(th.text_dim))
    host.sci_send(SCI_MARKERSETBACK, MARK_TEST_SKIP, _ref(th.text_dim))
    host.sci_send(SCI_MARKERDEFINE, MARK_BOOKMARK, SC_MARK_BOOKMARK)
    host.sci_send(SCI_MARKERSETFORE, MARK_BOOKMARK, _ref(th.warning))
    host.sci_send(SCI_MARKERSETBACK, MARK_BOOKMARK, _ref(th.warning))

    # PyCharm Code Vision EOL annotation style
    var annot_sz = size_px - Float32(1.5)
    if annot_sz < Float32(9.0):
        annot_sz = Float32(9.0)
    host.sci_style_set(STYLE_EOL_ANNOT, th.text_dim, th.editor_bg, False, True, False, font, annot_sz)
    host.sci_send(SCI_EOLANNOTATIONSETVISIBLE, EOLANNOTATION_STANDARD, 0)

    # Margin 2: thin PyCharm-style chevron fold markers (no chunky boxes)
    host.sci_send(SCI_SETMARGINTYPEN, 2, SC_MARGIN_COLOUR)
    host.sci_send(SCI_SETMARGINMASKN, 2, SC_MASK_FOLDERS)
    host.sci_send(SCI_SETMARGINWIDTHN, 2, Int(Float32(15) * scale))
    host.sci_send(SCI_SETMARGINSENSITIVEN, 2, 1)
    host.sci_send(SCI_SETMARGINBACKN, 2, _ref(th.gutter_bg))
    host.sci_send(SCI_SETFOLDMARGINCOLOUR, 1, _ref(th.gutter_bg))
    host.sci_send(SCI_SETFOLDMARGINHICOLOUR, 1, _ref(th.gutter_bg))

    # Margin 3: PyCharm VCS Git Diff Gutter Stripes (green=add, blue=mod, red=del)
    host.sci_send(SCI_SETMARGINTYPEN, 3, SC_MARGIN_SYMBOL)
    host.sci_send(SCI_SETMARGINMASKN, 3, (1 << MARK_GIT_ADD) | (1 << MARK_GIT_MOD) | (1 << MARK_GIT_DEL))
    host.sci_send(SCI_SETMARGINWIDTHN, 3, Int(Float32(4) * scale))
    host.sci_send(SCI_SETMARGINSENSITIVEN, 3, 1)
    host.sci_send(SCI_SETMARGINBACKN, 3, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERDEFINE, MARK_GIT_ADD, SC_MARK_BAR)
    host.sci_send(SCI_MARKERSETFORE, MARK_GIT_ADD, _ref(th.success))
    host.sci_send(SCI_MARKERSETBACK, MARK_GIT_ADD, _ref(th.success))
    host.sci_send(SCI_MARKERDEFINE, MARK_GIT_MOD, SC_MARK_BAR)
    host.sci_send(SCI_MARKERSETFORE, MARK_GIT_MOD, _ref(th.accent))
    host.sci_send(SCI_MARKERSETBACK, MARK_GIT_MOD, _ref(th.accent))
    host.sci_send(SCI_MARKERDEFINE, MARK_GIT_DEL, SC_MARK_BAR)
    host.sci_send(SCI_MARKERSETFORE, MARK_GIT_DEL, _ref(th.error))
    host.sci_send(SCI_MARKERSETBACK, MARK_GIT_DEL, _ref(th.error))

    # Keep breakpoint clicks separate from run actions and fold toggles.
    host.sci_send(SCI_SETMARGINTYPEN, 4, SC_MARGIN_SYMBOL)
    host.sci_send(SCI_SETMARGINMASKN, 4, (1 << MARK_BREAK) | (1 << MARK_MUTED) | (1 << MARK_LOG) | (1 << MARK_RULE))
    host.sci_send(SCI_SETMARGINWIDTHN, 4, Int(Float32(14) * scale))
    host.sci_send(SCI_SETMARGINSENSITIVEN, 4, 1)
    host.sci_send(SCI_MARKERDEFINE, MARK_BREAK, SC_MARK_CIRCLE)
    host.sci_send(SCI_MARKERSETFORE, MARK_BREAK, _ref(th.stop_red))
    host.sci_send(SCI_MARKERSETBACK, MARK_BREAK, _ref(th.stop_red))
    host.sci_send(SCI_MARKERDEFINE, MARK_MUTED, SC_MARK_CIRCLE)
    host.sci_send(SCI_MARKERSETFORE, MARK_MUTED, _ref(th.text_dim))
    host.sci_send(SCI_MARKERSETBACK, MARK_MUTED, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERDEFINE, MARK_LOG, SC_MARK_ROUNDRECT)
    host.sci_send(SCI_MARKERSETFORE, MARK_LOG, _ref(th.accent))
    host.sci_send(SCI_MARKERSETBACK, MARK_LOG, _ref(th.accent))
    host.sci_send(SCI_MARKERDEFINE, MARK_RULE, SC_MARK_CIRCLEPLUS)
    host.sci_send(SCI_MARKERSETFORE, MARK_RULE, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETBACK, MARK_RULE, _ref(th.stop_red))
    host.sci_send(SCI_MARKERDEFINE, MARK_INSTRUCTION, SC_MARK_SHORTARROW)
    host.sci_send(SCI_MARKERSETFORE, MARK_INSTRUCTION, _ref(th.accent))
    host.sci_send(SCI_MARKERSETBACK, MARK_INSTRUCTION, _ref(th.accent))
    host.sci_send(SCI_MARKERDEFINE, MARK_PAUSED, SC_MARK_BACKGROUND)
    host.sci_send(SCI_MARKERSETBACK, MARK_PAUSED, _ref(th.accent_tint))

    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDER, SC_MARK_CHARACTER + 62)       # '>'
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDEROPEN, SC_MARK_CHARACTER + 118)  # 'v'
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDERSUB, SC_MARK_EMPTY)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDERTAIL, SC_MARK_EMPTY)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDERMIDTAIL, SC_MARK_EMPTY)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDEREND, SC_MARK_CHARACTER + 62)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDEROPENMID, SC_MARK_CHARACTER + 118)
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDER, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDER, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDEROPEN, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDEROPEN, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDEREND, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDEREND, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDEROPENMID, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDEROPENMID, _ref(th.gutter_bg))
    host.sci_send(SCI_SETFOLDFLAGS, 0, 0)

    # Indentation guides & subtle right margin guide (100 cols like PyCharm)
    host.sci_send(SCI_SETINDENTATIONGUIDES, SC_IV_LOOKBOTH, 0)
    host.sci_send(SCI_SETEDGEMODE, EDGE_LINE, 0)
    host.sci_send(SCI_SETEDGECOLUMN, 100, 0)
    host.sci_send(SCI_SETEDGECOLOUR, _ref(th.border_soft), 0)

    # Brace highlight styles (JetBrains-style tinted box highlight)
    host.sci_style_set(STYLE_BRACELIGHT, th.accent, th.select_bg, True, False, False, font, size_px)
    host.sci_style_set(STYLE_BRACEBAD, th.error, th.editor_bg, True, False, True, font, size_px)

    host.sci_send(SCI_SETTABWIDTH, 4, 0)
    host.sci_send(SCI_SETUSETABS, 0, 0)
    host.sci_send(SCI_SETTABINDENTS, 1, 0)
    host.sci_send(SCI_SETBACKSPACEUNINDENTS, 1, 0)
    host.sci_send(SCI_SETWRAPMODE, 0, 0)
    host.sci_send(SCI_SETCARETFORE, _ref(th.caret), 0)
    host.sci_send(SCI_SETCARETWIDTH, 2, 0)
    host.sci_send(SCI_SETSELBACK, 1, _ref(th.select_bg))
    host.sci_send(SCI_SETCARETLINEVISIBLE, 1, 0)
    host.sci_send(SCI_SETCARETLINEVISIBLEALWAYS, 1, 0)
    host.sci_send(SCI_SETCARETLINEBACK, _ref(th.cur_line), 0)

    host.sci_send(SCI_SETMULTIPLESELECTION, 1, 0)
    host.sci_send(SCI_SETADDITIONALSELECTIONTYPING, 1, 0)
    host.sci_send(SCI_SETMULTIPASTE, 1, 0)
    host.sci_send(SCI_SETMOUSEDWELLTIME, 700, 0)


def configure_minimap(th: Theme, font: String) -> None:
    var tiny = Float32(3.0)
    host.sci_set_dark(th.is_dark)
    host.sci_send(SCI_SETHSCROLLBAR, 0, 0)
    host.sci_send(SCI_SETVSCROLLBAR, 0, 0)
    host.sci_style_set(STYLE_DEFAULT, th.editor_fg, th.editor_bg, False, False, False, font, tiny)
    host.sci_send(SCI_STYLECLEARALL, 0, 0)
    host.sci_style_set(1, th.syn_keyword, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(2, th.syn_type, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(3, th.syn_string, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(4, th.syn_comment, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(5, th.syn_operator, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(6, th.syn_func, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(7, th.syn_decorator, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(8, th.syn_self, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(9, th.syn_number, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(STYLE_LINENUMBER, th.gutter_fg, th.gutter_bg, False, False, False, font, tiny)
    host.sci_send(SCI_SETMARGINWIDTHN, 0, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 1, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 2, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 3, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 4, 0)
    host.sci_send(SCI_EOLANNOTATIONSETVISIBLE, 0, 0)
    host.sci_send(SCI_SETWRAPMODE, 0, 0)
    host.sci_send(SCI_SETCARETLINEVISIBLE, 0, 0)
    host.sci_send(SCI_SETCARETWIDTH, 0, 0)


def set_text(text: String) -> None:
    host.sci_set_text(text)
    host.sci_send(SCI_EMPTYUNDOBUFFER, 0, 0)
    host.sci_send(SCI_SETSAVEPOINT, 0, 0)


def get_text() -> String:
    var n = Int(host.sci_send(SCI_GETLENGTH, 0, 0))
    var buf = List[Byte](length=n + 16, fill=0)
    return host.sci_get_text(buf)


def get_line(line0: Int) -> String:
    var buf = List[Byte](length=8192, fill=0)
    return host.sci_get_line(line0, buf)


def get_line_count() -> Int:
    return Int(host.sci_send(SCI_GETLINECOUNT, 0, 0))


def lines_on_screen() -> Int:
    return max(1, Int(host.sci_send(SCI_LINESONSCREEN, 0, 0)))


def text_length() -> Int:
    return Int(host.sci_send(SCI_GETLENGTH, 0, 0))


def is_modified() -> Bool:
    return host.sci_send(SCI_GETMODIFY, 0, 0) != 0


def mark_saved() -> None:
    host.sci_send(SCI_SETSAVEPOINT, 0, 0)


def apply_lex(res: LexResult) -> None:
    host.sci_apply_styles(res.starts, res.lengths, res.styles, len(res.starts))


def goto_pos(pos: Int) -> None:
    host.sci_send(SCI_GOTOPOS, pos, 0)


def goto_line_col(line1: Int, col1: Int) -> None:
    var ln = max(1, line1)
    var cl = max(1, col1)
    host.sci_goto(ln - 1, cl - 1)


def get_top_line() -> Int:
    return Int(host.sci_send(SCI_GETFIRSTVISIBLELINE, 0, 0))


def set_top_line(line: Int) -> None:
    host.sci_send(SCI_SETFIRSTVISIBLELINE, max(0, line), 0)


def get_pos() -> Int:
    return Int(host.sci_send(SCI_GETCURRENTPOS, 0, 0))


def undo() -> None:
    _ = host.sci_send(SCI_UNDO, 0, 0)


def redo() -> None:
    _ = host.sci_send(SCI_REDO, 0, 0)


def cut() -> None:
    _ = host.sci_send(SCI_CUT, 0, 0)


def copy() -> None:
    _ = host.sci_send(SCI_COPY, 0, 0)


def paste() -> None:
    _ = host.sci_send(SCI_PASTE, 0, 0)


def clear_sel() -> None:
    _ = host.sci_send(SCI_CLEAR, 0, 0)


def select_all() -> None:
    _ = host.sci_send(SCI_SELECTALL, 0, 0)


def set_save_marker() -> None:
    _ = host.sci_send(SCI_SETSAVEPOINT, 0, 0)


def set_fold_levels(lines: List[Int32], levels: List[Int32], count: Int) -> None:
    host.sci_set_fold_levels(lines, levels, count)


def brace_highlight(pos1: Int, pos2: Int) -> None:
    _ = host.sci_send(SCI_BRACEHIGHLIGHT, pos1, pos2)


def brace_clear() -> None:
    _ = host.sci_send(SCI_BRACEHIGHLIGHT, -1, -1)


def brace_bad_light(pos: Int) -> None:
    _ = host.sci_send(SCI_BRACEBADLIGHT, pos, 0)


def brace_match(pos: Int) -> Int:
    return Int(host.sci_send(SCI_BRACEMATCH, pos, 0))


def toggle_fold(line0: Int) -> None:
    _ = host.sci_send(SCI_TOGGLEFOLD, line0, 0)


def get_eol_mode() -> Int:
    return Int(host.sci_send(SCI_GETEOLMODE, 0, 0))


def set_eol_mode(mode: Int) -> None:
    _ = host.sci_send(SCI_SETEOLMODE, mode, 0)


def line_from_position(pos: Int) -> Int:
    return Int(host.sci_send(SCI_LINEFROMPOSITION, pos, 0))


def count_characters(start: Int, end: Int) -> Int:
    return host.sci_send(SCI_COUNTCHARACTERS, start, end)


def find_column(line0: Int, col0: Int) -> Int:
    return host.sci_send(SCI_FINDCOLUMN, line0, col0)


def line_end_position(line0: Int) -> Int:
    return Int(host.sci_send(SCI_GETLINEENDPOSITION, line0, 0))


def char_at(pos: Int) -> Int:
    return Int(host.sci_send(SCI_GETCHARAT, pos, 0))


def insert_at_caret(text: String) -> None:
    host.sci_add_text(text)


def replace_sel(text: String) -> None:
    host.sci_replace_sel(text)


def get_anchor() -> Int:
    return Int(host.sci_send(SCI_GETANCHOR, 0, 0))


def line_indent(line0: Int) -> Int:
    return Int(host.sci_send(SCI_GETLINEINDENTATION, line0, 0))


def line_indent_position(line0: Int) -> Int:
    return Int(host.sci_send(SCI_GETLINEINDENTPOSITION, line0, 0))


def position_from_line(line0: Int) -> Int:
    return Int(host.sci_send(SCI_POSITIONFROMLINE, line0, 0))


def set_sel(start: Int, end: Int) -> None:
    _ = host.sci_send(SCI_SETSEL, start, end)


def get_sel_start() -> Int:
    return Int(host.sci_send(SCI_GETSELECTIONSTART, 0, 0))


def get_sel_end() -> Int:
    return Int(host.sci_send(SCI_GETSELECTIONEND, 0, 0))


def begin_undo() -> None:
    _ = host.sci_send(SCI_BEGINUNDOACTION, 0, 0)


def end_undo() -> None:
    _ = host.sci_send(SCI_ENDUNDOACTION, 0, 0)


def delete_range(start: Int, length: Int) -> None:
    if length > 0:
        _ = host.sci_send(SCI_DELETERANGE, start, length)


def configure_diagnostics(th: Theme) -> None:
    host.sci_send(SCI_INDICSETSTYLE, INDIC_ERROR, INDIC_SQUIGGLE)
    host.sci_send(SCI_INDICSETFORE, INDIC_ERROR, _ref(th.error))
    host.sci_send(SCI_INDICSETSTYLE, INDIC_WARNING, INDIC_SQUIGGLE)
    host.sci_send(SCI_INDICSETFORE, INDIC_WARNING, _ref(th.warning))
    host.sci_send(SCI_INDICSETSTYLE, INDIC_HIGHLIGHT, INDIC_STRAIGHTBOX)
    host.sci_send(SCI_INDICSETFORE, INDIC_HIGHLIGHT, _ref(th.accent))
    host.sci_send(SCI_INDICSETALPHA, INDIC_HIGHLIGHT, 42)
    host.sci_send(SCI_INDICSETOUTLINEALPHA, INDIC_HIGHLIGHT, 105)
    host.sci_send(SCI_INDICSETUNDER, INDIC_HIGHLIGHT, 1)
    host.sci_send(SCI_INDICSETSTYLE, INDIC_FIND, INDIC_STRAIGHTBOX)
    host.sci_send(SCI_INDICSETFORE, INDIC_FIND, _ref(th.warning))
    host.sci_send(SCI_INDICSETALPHA, INDIC_FIND, 65)
    host.sci_send(SCI_INDICSETOUTLINEALPHA, INDIC_FIND, 130)
    host.sci_send(SCI_INDICSETUNDER, INDIC_FIND, 1)
    host.sci_send(SCI_INDICSETSTYLE, INDIC_FIND_SCOPE, INDIC_STRAIGHTBOX)
    host.sci_send(SCI_INDICSETFORE, INDIC_FIND_SCOPE, _ref(th.accent))
    host.sci_send(SCI_INDICSETALPHA, INDIC_FIND_SCOPE, 28)
    host.sci_send(SCI_INDICSETOUTLINEALPHA, INDIC_FIND_SCOPE, 70)
    host.sci_send(SCI_INDICSETUNDER, INDIC_FIND_SCOPE, 1)


def clear_find_marks():
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_FIND, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, text_length())
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_FIND_SCOPE, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, text_length())


def mark_find_scope(start: Int, end: Int):
    if end > start:
        host.sci_send(SCI_SETINDICATORCURRENT, INDIC_FIND_SCOPE, 0)
        host.sci_send(SCI_INDICATORFILLRANGE, start, end - start)


def mark_find(start: Int, end: Int):
    if end > start:
        host.sci_send(SCI_SETINDICATORCURRENT, INDIC_FIND, 0)
        host.sci_send(SCI_INDICATORFILLRANGE, start, end - start)


def clear_highlights(length: Int) -> None:
    if length <= 0:
        return
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_HIGHLIGHT, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, length)


def mark_highlight(start: Int, length: Int) -> None:
    if length <= 0 or start < 0:
        return
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_HIGHLIGHT, 0)
    host.sci_send(SCI_INDICATORFILLRANGE, start, length)


def clear_diagnostics(length: Int) -> None:
    if length <= 0:
        return
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_ERROR, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, length)
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_WARNING, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, length)


def mark_diagnostic(start: Int, length: Int, severity: Int) -> None:
    if length <= 0 or start < 0:
        return
    var ind = INDIC_ERROR if severity == 0 else INDIC_WARNING
    host.sci_send(SCI_SETINDICATORCURRENT, ind, 0)
    host.sci_send(SCI_INDICATORFILLRANGE, start, length)


def clear_run_markers() -> None:
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_RUN, 0)
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_TEST_FAIL, 0)
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_TEST_SKIP, 0)


def add_run_marker(line0: Int, marker: Int = MARK_RUN) -> None:
    if line0 >= 0:
        _ = host.sci_send(SCI_MARKERADD, line0, marker)


def clear_eol_annots() -> None:
    host.sci_eol_annot_clear()


def set_eol_annot(line0: Int, text: String) -> None:
    if line0 >= 0 and text.byte_length() > 0:
        host.sci_eol_annot(line0, text, STYLE_EOL_ANNOT)


def fold_all(expand: Bool) -> None:
    _ = host.sci_send(SCI_FOLDALL, SC_FOLDACTION_EXPAND if expand else SC_FOLDACTION_CONTRACT, 0)


def clear_git_markers() -> None:
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_GIT_ADD, 0)
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_GIT_MOD, 0)
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_GIT_DEL, 0)


def add_git_marker(line0: Int, kind: Int) -> None:
    if line0 < 0:
        return
    var m = MARK_GIT_ADD
    if kind == 2:
        m = MARK_GIT_MOD
    elif kind == 3:
        m = MARK_GIT_DEL
    _ = host.sci_send(SCI_MARKERADD, line0, m)


def clear_bookmark_markers() -> None:
    _ = host.sci_send(SCI_MARKERDELETEALL, MARK_BOOKMARK, 0)


def add_bookmark_marker(line0: Int) -> None:
    if line0 >= 0:
        _ = host.sci_send(SCI_MARKERADD, line0, MARK_BOOKMARK)


def has_run_marker(line0: Int) -> Bool:
    if line0 < 0:
        return False
    return (Int(host.sci_send(SCI_MARKERGET, line0, 0)) & ((1 << MARK_RUN) | (1 << MARK_TEST_FAIL) | (1 << MARK_TEST_SKIP))) != 0


def get_selections() -> Int:
    return max(1, Int(host.sci_send(SCI_GETSELECTIONS, 0, 0)))


def get_main_selection() -> Int:
    return max(0, Int(host.sci_send(SCI_GETMAINSELECTION, 0, 0)))


def add_selection(caret: Int, anchor: Int) -> None:
    _ = host.sci_send(SCI_ADDSELECTION, caret, anchor)


def drop_selection(idx: Int) -> None:
    if idx >= 0:
        _ = host.sci_send(SCI_DROPSELECTIONN, idx, 0)


def get_sel_n_start(idx: Int) -> Int:
    return Int(host.sci_send(SCI_GETSELECTIONNSTART, idx, 0))


def get_sel_n_end(idx: Int) -> Int:
    return Int(host.sci_send(SCI_GETSELECTIONNEND, idx, 0))


def set_soft_wrap(enabled: Bool) -> None:
    _ = host.sci_send(SCI_SETWRAPMODE, SC_WRAP_WORD if enabled else SC_WRAP_NONE, 0)


def set_view_whitespace(enabled: Bool, fg: UInt32) -> None:
    _ = host.sci_send(SCI_SETWHITESPACEFORE, 1, _ref(fg))
    _ = host.sci_send(SCI_SETVIEWWS, SCWS_VISIBLEALWAYS if enabled else SCWS_INVISIBLE, 0)


def set_indent_guides(enabled: Bool) -> None:
    _ = host.sci_send(SCI_SETINDENTATIONGUIDES, SC_IV_LOOKBOTH if enabled else 0, 0)


def set_tab_width(width: Int) -> None:
    _ = host.sci_send(SCI_SETTABWIDTH, 2 if width == 2 else 4, 0)


def set_read_only(ro: Bool) -> None:
    _ = host.sci_send(SCI_SETREADONLY, 1 if ro else 0, 0)
