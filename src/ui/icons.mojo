"""Authentic JetBrains New UI (ExpUI) vector icon set (16x16 coordinate grid).

All paths are rendered via cached Direct2D ID2D1PathGeometry (CMD_SVG_PATH) on a
16x16 viewBox for pixel-sharp Bezier curves, evenodd cutouts, and consistent
ExpUI stroke weights in both Dark and Light themes.
"""

from src.graphics.canvas import Canvas, FONT_UI, CENTER, VCENTER

comptime ICON_FILES = 1
comptime ICON_SEARCH = 2
comptime ICON_RUN = 3
comptime ICON_STOP = 4
comptime ICON_BUILD = 5
comptime ICON_SAVE = 6
comptime ICON_GEAR = 7
comptime ICON_CLOSE = 8
comptime ICON_CHEV_RIGHT = 9
comptime ICON_CHEV_DOWN = 10
comptime ICON_CHEV_UP = 11
comptime ICON_FOLDER = 12
comptime ICON_FILE = 13
comptime ICON_PLUS = 14
comptime ICON_TERMINAL = 15
comptime ICON_WARNING = 16
comptime ICON_ERROR = 17
comptime ICON_REFRESH = 18
comptime ICON_SUN = 19
comptime ICON_SIDEBAR = 20
comptime ICON_PANEL = 21
comptime ICON_OPEN = 22
comptime ICON_NEW = 23
comptime ICON_CHECK = 24
comptime ICON_TRASH = 25
comptime ICON_MENU = 26
comptime ICON_GIT = 27
comptime ICON_STRUCTURE = 28
comptime ICON_SPLIT = 29
comptime ICON_MINIMAP = 30
comptime ICON_FORMAT = 31
comptime ICON_LLVM = 32
comptime ICON_MOJO = 33
comptime ICON_MIN = 34
comptime ICON_MAX = 35
comptime ICON_RESTORE = 36
comptime ICON_FOLDER_OPEN = 37
comptime ICON_RUN_EXE = 38
comptime ICON_MOON = 39
comptime ICON_CHEV_LEFT = 40
comptime ICON_COMMIT = 41
comptime ICON_CLEAR = 42
comptime ICON_FILE_JSON = 43
comptime ICON_FILE_MD = 44
comptime ICON_FILE_CFG = 45
comptime ICON_FILE_CSV = 46
comptime ICON_FILE_SCRIPT = 47
comptime ICON_FILE_CODE = 48
comptime ICON_RUN_HOLLOW = 49
comptime ICON_PROBLEMS = 50
comptime ICON_MORE_VERT = 51
comptime ICON_MORE_HORIZ = 52
comptime ICON_BELL = 53
comptime ICON_GIT_PULL = 54
comptime ICON_GIT_PUSH = 55
comptime ICON_TODO = 56
comptime ICON_BOOKMARKS = 57
comptime ICON_LIGHTBULB = 58
comptime ICON_QUICKFIX = 59
comptime ICON_REFACTOR = 60
comptime ICON_DOC = 61
comptime ICON_TARGET = 62
comptime ICON_COLLAPSE_ALL = 63
comptime ICON_PIN = 64
comptime ICON_TEST = 65
comptime ICON_RERUN = 66
comptime ICON_HISTORY = 67
comptime ICON_LIBRARY = 68
comptime ICON_UPDATE = 69
comptime ICON_DEBUG = 70
comptime ICON_BREAKPOINTS = 71
comptime ICON_MUTE_BP = 72


def _icon_alpha(color: UInt32, alpha: UInt32) -> UInt32:
    return (color & 0x00FFFFFF) | ((alpha & 0xFF) << 24)


def _is_dark(bg: UInt32) -> Bool:
    var r = (bg >> 16) & 0xFF
    var g = (bg >> 8) & 0xFF
    var b = bg & 0xFF
    return (r + g + b) < 384


def _svg_rect(
    c: Canvas,
    ox: Float32,
    oy: Float32,
    sc: Float32,
    rx: Float32,
    ry: Float32,
    rw: Float32,
    rh: Float32,
    color: UInt32,
    rad: Float32 = 0.0,
    stroke: Float32 = 0.0,
) -> None:
    c.rect_f(
        ox + rx * sc,
        oy + ry * sc,
        rw * sc,
        rh * sc,
        color,
        rad * sc,
        stroke * sc if stroke > 0.0 else Float32(0.0),
    )


def _svg_circle(
    c: Canvas,
    ox: Float32,
    oy: Float32,
    sc: Float32,
    px: Float32,
    py: Float32,
    r: Float32,
    color: UInt32,
    stroke: Float32 = 0.0,
) -> None:
    c.circle_f(
        ox + px * sc,
        oy + py * sc,
        r * sc,
        color,
        stroke * sc if stroke > 0.0 else Float32(0.0),
    )


def draw_icon(c: Canvas, icon: Int, cx: Int, cy: Int, size: Int, color: UInt32) -> None:
    var eff = max(8, size)
    # Chevrons in 16x16 ExpUI SVGs occupy ~44% of the box; keep small call sites legible.
    if icon == ICON_CHEV_RIGHT or icon == ICON_CHEV_LEFT or icon == ICON_CHEV_DOWN or icon == ICON_CHEV_UP:
        if eff < 14:
            eff = min(16, max(14, eff + 5))
    elif icon == ICON_CLOSE:
        if eff < 14:
            eff = min(14, eff + 2)
    elif icon == ICON_CHECK:
        if eff < 13:
            eff = min(14, eff + 2)
    elif icon == ICON_MAX or icon == ICON_RESTORE:
        if eff < 14:
            eff = min(15, eff + 3)

    var s = Float32(eff)
    var ox = Float32(cx - eff // 2)
    var oy = Float32(cy - eff // 2)
    var sc = s / Float32(16.0)
    # Keep 1.0-unit ExpUI strokes at least ~1.05 logical px even on 12-14px icons.
    var sw = max(Float32(1.0), Float32(16.4) / s)
    var dark = _is_dark(c.bg)

    if icon == ICON_RUN:
        # PyCharm ExpUI solid rounded play triangle
        var d = "M13.5 7.13397C14.1667 7.51888 14.1667 8.48112 13.5 8.86602L4.5 14.0622C3.83333 14.4471 3 13.966 3 13.1962L3 2.80385C3 2.03405 3.83333 1.55292 4.5 1.93782L13.5 7.13397Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, False)

    elif icon == ICON_RUN_HOLLOW:
        # PyCharm 2025 ExpUI Run button (expui/run/run.svg & run_dark.svg)
        var d = "M13.5 7.13397C14.1667 7.51888 14.1667 8.48112 13.5 8.86602L4.5 14.0622C3.83333 14.4471 3 13.966 3 13.1962L3 2.80385C3 2.03405 3.83333 1.55292 4.5 1.93782L13.5 7.13397Z"
        var g_ch = (color >> 8) & 0xFF
        var r_ch = (color >> 16) & 0xFF
        if g_ch > r_ch + 20:
            var fill_c: UInt32 = 0xFF253627 if dark else 0xFFF2FCF3
            c.svg_path(d, ox, oy, s, fill_c, 0.0, True, False)
        c.svg_path(d, ox, oy, s, color, sw * Float32(1.08), False, False)

    elif icon == ICON_RUN_EXE:
        # PyCharm 2025 ExpUI Run toolwindow icon (expui/toolwindows/run.svg)
        var d = "M13.5 7.13397C14.1667 7.51888 14.1667 8.48113 13.5 8.86603L4.5 14.0622C3.83333 14.4471 3 13.966 3 13.1962L3 2.80385C3 2.03405 3.83333 1.55292 4.5 1.93782L13.5 7.13397Z"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_STOP:
        # PyCharm 2025 ExpUI Stop button (expui/run/stop.svg & stop_dark.svg)
        var fill_c: UInt32 = 0xFF5E3838 if dark else 0xFFFFF7F7
        _svg_rect(c, ox, oy, sc, 2.5, 2.5, 11.0, 11.0, fill_c, 1.5, 0.0)
        _svg_rect(c, ox, oy, sc, 2.5, 2.5, 11.0, 11.0, color, 1.5, sw)

    elif icon == ICON_BUILD:
        # PyCharm 2025 ExpUI Build Hammer (expui/build/build.svg)
        var head = "M3.59961 1.5H1.59961V4.7H3.59961L4.39961 4.3H5.59961L6.59961 5.1H8.79961L10.3996 3.9C11.5996 3.9 12.3996 3.9 14.3996 5.3C13.1996 1.5 10.7996 1.5 9.59961 1.5H6.59961L5.59961 1.9H4.39961L3.59961 1.5Z"
        var handle = "M6 14.5H9.4V9.42628C9.4 8.74915 9.26246 8.07908 8.99573 7.4567L8.8 6.99999V5H6.6V6.99999L6.40427 7.4567C6.13754 8.07908 6 8.74915 6 9.42628V14.5Z"
        c.svg_path(head, ox, oy, s, color, sw, False, False)
        c.svg_path(handle, ox, oy, s, color, sw, False, False)

    elif icon == ICON_FILES:
        # PyCharm 2025 ExpUI Project toolwindow stripe icon (expui/toolwindows/project.svg - hollow)
        var d = "M8.15132 4.35836L8.29689 4.5H8.5H13C13.8284 4.5 14.5 5.17157 14.5 6V12.1333C14.5 12.919 13.9104 13.5 13.25 13.5H2.75C2.08955 13.5 1.5 12.919 1.5 12.1333V3.86667C1.5 3.08099 2.08955 2.5 2.75 2.5H6.03823C6.16847 2.5 6.29357 2.55082 6.38691 2.64164L8.15132 4.35836Z"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_FOLDER or icon == ICON_FOLDER_OPEN:
        # PyCharm 2025 ExpUI Project Tree folder (expui/nodes/folder.svg & folder_dark.svg)
        var d = "M8.10584 4.34613L8.25344 4.5H8.46667H13C13.8284 4.5 14.5 5.17157 14.5 6V12.1333C14.5 12.9529 13.932 13.5 13.3667 13.5H2.63333C2.06804 13.5 1.5 12.9529 1.5 12.1333V3.86667C1.5 3.04707 2.06804 2.5 2.63333 2.5H6.1217C6.25792 2.5 6.38824 2.55557 6.48253 2.65387L8.10584 4.34613Z"
        var dark_c: UInt32 = 0xFF4B4E54 if icon == ICON_FOLDER_OPEN else 0xFF43454A
        var light_c: UInt32 = 0xFFE2E5EC if icon == ICON_FOLDER_OPEN else 0xFFEBECF0
        var fill_c: UInt32 = dark_c if dark else light_c
        c.svg_path(d, ox, oy, s, fill_c, 0.0, True, False)
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_FILE:
        # PyCharm 2025 ExpUI generic file (expui/fileTypes/anyType.svg & anyType_dark.svg)
        var body = "M5 14C4.44772 14 4 13.5523 4 13V6H6.5C7.32843 6 8 5.32843 8 4.5V2H11C11.5523 2 12 2.44772 12 3V13C12 13.5523 11.5523 14 11 14H5ZM7 2.70711L4.70711 5H6.5C6.77614 5 7 4.77614 7 4.5V2.70711Z"
        var outline = "M11 1H7.91421C7.51639 1 7.13486 1.15803 6.85355 1.43934L3.43934 4.85355C3.15804 5.13486 3 5.51639 3 5.91421V13C3 14.1046 3.89543 15 5 15H11C12.1046 15 13 14.1046 13 13V3C13 1.89543 12.1046 1 11 1ZM4 13C4 13.5523 4.44772 14 5 14H11C11.5523 14 12 13.5523 12 13V3C12 2.44772 11.5523 2 11 2H8V4.5C8 5.32843 7.32843 6 6.5 6H4V13ZM4.70711 5L7 2.70711V4.5C7 4.77614 6.77614 5 6.5 5H4.70711Z"
        var fill_c: UInt32 = 0xFF43454A if dark else 0xFFEBECF0
        c.svg_path(body, ox, oy, s, fill_c, 0.0, True, False)
        c.svg_path(outline, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_MOJO:
        # ExpUI-style .mojo source badge (same proportions as PyCharm expui/fileTypes/yaml.svg)
        var fill_c: UInt32 = 0xFF3A241C if dark else 0xFFFFF1E8
        var rim_c: UInt32 = 0xFFF0783C if dark else 0xFFE65C1C
        var letter_c: UInt32 = 0xFFFF8A4C if dark else 0xFFE65C1C
        _svg_rect(c, ox, oy, sc, 2.0, 2.0, 12.0, 12.0, fill_c, 2.2, 0.0)
        _svg_rect(c, ox, oy, sc, 2.0, 2.0, 12.0, 12.0, rim_c, 2.2, sw)
        var m_glyph = "M4.5 11.2V4.8H6.05L8 8.15L9.95 4.8H11.5V11.2H10.15V7.05L8.48 9.9H7.52L5.85 7.05V11.2H4.5Z"
        c.svg_path(m_glyph, ox, oy, s, letter_c, 0.0, True, False)

    elif icon == ICON_SEARCH:
        # PyCharm 2025 ExpUI Search / Find (expui/general/search.svg)
        _svg_circle(c, ox, oy, sc, 7.0, 7.0, 4.5, color, sw)
        c.svg_path("M10.1992 10.2002L13.4992 13.4961", ox, oy, s, color, sw * Float32(1.05), False, False)

    elif icon == ICON_GEAR:
        # PyCharm 2025 ExpUI Settings Gear (expui/general/settings.svg)
        var d = "M3.22655 4.36961C2.92233 4.76924 2.66735 5.20781 2.47037 5.67626L3.30992 7.0943C3.6406 7.65283 3.6406 8.34718 3.30992 8.9057L2.47037 10.3237C2.66736 10.7922 2.92233 11.2308 3.22656 11.6304L4.87261 11.6124C5.52165 11.6053 6.12297 11.9524 6.44133 12.5181L7.24899 13.953C7.49593 13.984 7.74792 14 8.00408 14C8.2602 14 8.51214 13.984 8.75904 13.9531L9.56671 12.5181C9.88507 11.9524 10.4864 11.6053 11.1354 11.6124L12.7816 11.6304C13.0858 11.2308 13.3408 10.7923 13.5377 10.3239L12.6981 8.9057C12.3674 8.34718 12.3674 7.65283 12.6981 7.0943L13.5377 5.67613C13.3408 5.20773 13.0858 4.76921 12.7816 4.36961L11.1354 4.38764C10.4864 4.39475 9.88507 4.04758 9.56671 3.48194L8.75904 2.04693C8.51214 2.01599 8.2602 2 8.00408 2C7.74792 2 7.49594 2.016 7.24899 2.04695L6.44133 3.48194C6.12297 4.04758 5.52165 4.39475 4.87261 4.38764L3.22655 4.36961ZM10.655 8.00001C10.655 9.46412 9.46811 10.651 8.004 10.651C6.5399 10.651 5.353 9.46412 5.353 8.00001C5.353 6.53591 6.5399 5.34902 8.004 5.34902C9.46811 5.34902 10.655 6.53591 10.655 8.00001ZM4.88356 3.3877C5.16752 3.39081 5.4306 3.23892 5.56988 2.99146L6.43817 1.44875C6.54914 1.25159 6.7401 1.1101 6.96387 1.07676C7.30327 1.0262 7.65062 1 8.00408 1C8.3575 1 8.7048 1.02619 9.04414 1.07674C9.26792 1.11007 9.45889 1.25157 9.56986 1.44873L10.4382 2.99146C10.5774 3.23892 10.8405 3.39081 11.1245 3.3877L12.8938 3.36832C13.1196 3.36585 13.3372 3.46012 13.4781 3.63661C13.9099 4.17766 14.2632 4.78416 14.5207 5.43884C14.6034 5.6491 14.5763 5.88489 14.4612 6.07931L13.5586 7.60376C13.4139 7.84811 13.4139 8.15189 13.5586 8.39625L14.4612 9.92069C14.5763 10.1151 14.6034 10.3509 14.5207 10.5612C14.2632 11.2158 13.9099 11.8223 13.4781 12.3634C13.3372 12.5399 13.1196 12.6342 12.8938 12.6317L11.1245 12.6123C10.8405 12.6092 10.5774 12.7611 10.4382 13.0085L9.56986 14.5513C9.45889 14.7484 9.26792 14.8899 9.04414 14.9233C8.7048 14.9738 8.3575 15 8.00408 15C7.65062 15 7.30327 14.9738 6.96387 14.9232C6.7401 14.8899 6.54914 14.7484 6.43817 14.5512L5.56988 13.0085C5.4306 12.7611 5.16752 12.6092 4.88356 12.6123L3.1144 12.6317C2.8886 12.6342 2.67096 12.5399 2.5301 12.3634C2.09822 11.8223 1.74489 11.2158 1.48738 10.561C1.40469 10.3508 1.43184 10.115 1.54695 9.92057L2.44942 8.39625C2.5941 8.15189 2.5941 7.84811 2.44942 7.60376L1.54695 6.07944C1.43184 5.88502 1.40469 5.64924 1.48738 5.43898C1.74489 4.78425 2.09822 4.1777 2.53009 3.63661C2.67096 3.46012 2.8886 3.36585 3.1144 3.36832L4.88356 3.3877ZM9.655 8.00001C9.655 8.91183 8.91582 9.65101 8.004 9.65101C7.09218 9.65101 6.353 8.91183 6.353 8.00001C6.353 7.08819 7.09218 6.34902 8.004 6.34902C8.91582 6.34902 9.655 7.08819 9.655 8.00001Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_MENU:
        # PyCharm 2025 ExpUI Main Menu Hamburger (expui/general/menu.svg)
        _svg_rect(c, ox, oy, sc, 2.0, 3.0, 12.0, 1.05, color, 0.52, 0.0)
        _svg_rect(c, ox, oy, sc, 2.0, 7.5, 12.0, 1.05, color, 0.52, 0.0)
        _svg_rect(c, ox, oy, sc, 2.0, 12.0, 12.0, 1.05, color, 0.52, 0.0)

    elif icon == ICON_GIT:
        # PyCharm 2025 ExpUI VCS / Git Branch (expui/toolwindows/vcs.svg, centered on x=8.0)
        _svg_circle(c, ox, oy, sc, 5.0, 4.0, 2.0, color, sw)
        _svg_circle(c, ox, oy, sc, 11.0, 6.0, 2.0, color, sw)
        c.svg_path("M5.0 6.2V14.2M5.0 11.5H9.0C10.10457 11.5 11.0 10.6046 11.0 9.5V8.2", ox, oy, s, color, sw, False, False)

    elif icon == ICON_GIT_PULL:
        # PyCharm 2025 ExpUI Update Project / Pull (expui/vcs/update.svg)
        var d = "M12.8536 3.85355C13.0488 3.65829 13.0488 3.34171 12.8536 3.14645C12.6583 2.95118 12.3417 2.95118 12.1464 3.14645L4 11.2929V5.5C4 5.22386 3.77614 5 3.5 5C3.22386 5 3 5.22386 3 5.5V12.5C3 12.5683 3.01368 12.6333 3.03844 12.6926C3.06171 12.7484 3.09556 12.8009 3.13998 12.847C3.14425 12.8514 3.1486 12.8557 3.15303 12.86C3.24295 12.9467 3.36525 13 3.5 13H10.5C10.7761 13 11 12.7761 11 12.5C11 12.2239 10.7761 12 10.5 12H4.70711L12.8536 3.85355Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_GIT_PUSH:
        # PyCharm 2025 ExpUI Push (expui/vcs/push.svg)
        var d = "M3.14646 12.1464C2.9512 12.3417 2.9512 12.6583 3.14646 12.8536C3.34172 13.0488 3.6583 13.0488 3.85357 12.8536L12 4.70715V10.5C12 10.7761 12.2238 11 12.5 11C12.7761 11 13 10.7761 13 10.5V3.5C13 3.22386 12.7761 3 12.5 3H5.49997C5.22383 3 4.99997 3.22386 4.99997 3.5C4.99997 3.77614 5.22383 4 5.49997 4H11.2929L3.14646 12.1464Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_COMMIT:
        # PyCharm 2025 ExpUI Commit (expui/toolwindows/commit.svg)
        var d = "M8 10C9.10457 10 10 9.10457 10 8C10 6.89543 9.10457 6 8 6C6.89543 6 6 6.89543 6 8C6 9.10457 6.89543 10 8 10ZM10.9585 7.5C10.7205 6.08114 9.4865 5 8 5C6.5135 5 5.27952 6.08114 5.04148 7.5H0.5C0.223858 7.5 0 7.72386 0 8C0 8.27614 0.223858 8.5 0.5 8.5H5.04148C5.27952 9.91886 6.5135 11 8 11C9.4865 11 10.7205 9.91886 10.9585 8.5H15.5C15.7761 8.5 16 8.27614 16 8C16 7.72386 15.7761 7.5 15.5 7.5H10.9585Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_STRUCTURE:
        # PyCharm 2025 ExpUI Structure (expui/toolwindows/structure.svg)
        var d = "M3 1.5C3 1.22386 2.77614 1 2.5 1C2.22386 1 2 1.22386 2 1.5V14.5C2 14.7761 2.22386 15 2.5 15C2.77614 15 3 14.7761 3 14.5V12H5V13C5 14.1046 5.89543 15 7 15H12C13.1046 15 14 14.1046 14 13V11C14 9.89543 13.1046 9 12 9H7C5.89543 9 5 9.89543 5 11H3V4H5V5C5 6.10457 5.89543 7 7 7H12C13.1046 7 14 6.10457 14 5V3C14 1.89543 13.1046 1 12 1H7C5.89543 1 5 1.89543 5 3L3 3V1.5ZM6 5C6 5.55228 6.44772 6 7 6H12C12.5523 6 13 5.55228 13 5V3C13 2.44772 12.5523 2 12 2H7C6.44772 2 6 2.44772 6 3V5ZM6 13C6 13.5523 6.44772 14 7 14H12C12.5523 14 13 13.5523 13 13V11C13 10.4477 12.5523 10 12 10H7C6.44772 10 6 10.4477 6 11V13Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_TERMINAL:
        # PyCharm 2025 ExpUI Terminal (icons/expui/toolwindow/terminal.svg)
        _svg_rect(c, ox, oy, sc, 1.5, 2.5, 13.0, 11.0, color, 1.5, sw)
        c.svg_path("M4.4799 9.4799L6.4598 7.5L4.4799 5.5201M7.5 10.5H10.5", ox, oy, s, color, sw, False, False)

    elif icon == ICON_REFRESH:
        # PyCharm 2025 ExpUI Refresh (expui/general/refresh.svg)
        var d = "M2.5 9V8C2.5 4.96243 4.96243 2.5 8 2.5C9.10679 2.5 10.1372 2.82692 11 3.38947M5 12.6105C5.86278 13.1731 6.89321 13.5 8 13.5C11.0376 13.5 13.5 11.0376 13.5 8V7M0.6 7.5L2.5 9.4L4.4 7.5M11.6 8.5L13.5 6.6L15.4 8.5"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_CLOSE:
        # PyCharm 2025 ExpUI Close X (expui/general/close.svg)
        c.svg_path("M3.5 12.5L12.5 3.5M12.5 12.5L3.5 3.5", ox, oy, s, color, sw * Float32(1.05), False, False)

    elif icon == ICON_MIN:
        # PyCharm 2025 ExpUI Minimize / Hide Tool Window (expui/general/hide.svg)
        _svg_rect(c, ox, oy, sc, 2.5, 7.5, 11.0, 1.0, color, 0.5, 0.0)

    elif icon == ICON_MAX:
        # PyCharm 2025 ExpUI Window Maximize (expui/windows/maximize.svg)
        _svg_rect(c, ox, oy, sc, 3.5, 3.5, 9.0, 9.0, color, 0.5, sw)

    elif icon == ICON_RESTORE:
        # PyCharm 2025 ExpUI Window Restore (expui/windows/restore.svg)
        var d = "M5 3H13V11H10V10H12V4H6V6H5V3ZM11 5H3V13H11V5ZM10 6H4V12H10V6Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_CHEV_RIGHT:
        # PyCharm 2025 ExpUI Chevron Right (expui/general/chevronRight.svg)
        c.svg_path("M6 11.5L9.5 8L6 4.5", ox, oy, s, color, sw * Float32(1.12), False, False)

    elif icon == ICON_CHEV_LEFT:
        # PyCharm 2025 ExpUI Chevron Left (expui/general/chevronLeft.svg)
        c.svg_path("M9.5 11.5L6 8L9.5 4.5", ox, oy, s, color, sw * Float32(1.12), False, False)

    elif icon == ICON_CHEV_DOWN:
        # PyCharm 2025 ExpUI Chevron Down (expui/general/chevronDown.svg)
        c.svg_path("M11.5 6.25L8 9.75L4.5 6.25", ox, oy, s, color, sw * Float32(1.12), False, False)

    elif icon == ICON_CHEV_UP:
        # PyCharm 2025 ExpUI Chevron Up (expui/general/chevronUp.svg)
        c.svg_path("M4.5 9.75L8 6.25L11.5 9.75", ox, oy, s, color, sw * Float32(1.12), False, False)

    elif icon == ICON_PLUS:
        # PyCharm 2025 ExpUI Add / Plus (expui/general/add.svg centered at 8,8)
        var d = "M8 1.5C8.27614 1.5 8.5 1.72386 8.5 2V7.5H14C14.2761 7.5 14.5 7.72386 14.5 8C14.5 8.27614 14.2761 8.5 14 8.5H8.5V14C8.5 14.2761 8.27614 14.5 8 14.5C7.72386 14.5 7.5 14.2761 7.5 14V8.5H2C1.72386 8.5 1.5 8.27614 1.5 8C1.5 7.72386 1.72386 7.5 2 7.5H7.5V2C7.5 1.72386 7.72386 1.5 8 1.5Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_SAVE:
        # PyCharm 2025 ExpUI Save (expui/general/save.svg)
        var d = "M5.5 3V5.5H10.5V3M4.5 13V9.5H11.5V13M2.5 13.5V2.5H11.5L13.5 4.5V13.5H2.5Z"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_WARNING:
        # PyCharm 2025 ExpUI Warning status (expui/status/warning.svg & warning_dark.svg)
        var tri = "M1.27603 10.8634L6.3028 1.98903C7.04977 0.670323 8.94893 0.670326 9.69589 1.98903L14.7227 10.8634C15.516 12.2639 14.5047 14 12.8956 14H3.10308C1.494 14 0.482737 12.2639 1.27603 10.8634Z"
        var excl = "M9 5C9 4.44772 8.55228 4 8 4C7.44772 4 7 4.44772 7 5V7.5C7 8.05229 7.44772 8.5 8 8.5C8.55229 8.5 9 8.05228 9 7.5L9 5ZM8 12C8.55228 12 9 11.5523 9 11C9 10.4477 8.55228 10 8 10C7.44772 10 7 10.4477 7 11C7 11.5523 7.44772 12 8 12Z"
        c.svg_path(tri, ox, oy, s, color, 0.0, True, True)
        var fg: UInt32 = 0xFF3E301B if dark else 0xFFFFFFFF
        c.svg_path(excl, ox, oy, s, fg, 0.0, True, False)

    elif icon == ICON_ERROR:
        # PyCharm 2025 ExpUI Error status (expui/status/error.svg & error_dark.svg)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 7.0, color, 0.0)
        var excl = "M9 5C9 4.44772 8.55228 4 8 4C7.44772 4 7 4.44772 7 5V7.5C7 8.05229 7.44772 8.5 8 8.5C8.55229 8.5 9 8.05228 9 7.5L9 5ZM8 12C8.55228 12 9 11.5523 9 11C9 10.4477 8.55228 10 8 10C7.44772 10 7 10.4477 7 11C7 11.5523 7.44772 12 8 12Z"
        c.svg_path(excl, ox, oy, s, 0xFFFFFFFF, 0.0, True, False)

    elif icon == ICON_SUN:
        # PyCharm 2025 ExpUI Light Theme Sun (expui/meetNewUi/lightTheme.svg)
        var rays = "M8.5 1C8.5 0.723858 8.27614 0.5 8 0.5C7.72386 0.5 7.5 0.723858 7.5 1V3.02469C7.66445 3.00836 7.83125 3 8 3C8.16875 3 8.33555 3.00836 8.5 3.02469V1ZM3.40381 2.6967L4.83563 4.12853C4.57708 4.34011 4.34011 4.57708 4.12853 4.83563L2.6967 3.40381C2.50144 3.20854 2.50144 2.89196 2.6967 2.6967C2.89196 2.50144 3.20854 2.50144 3.40381 2.6967ZM3.02469 7.5H1C0.723858 7.5 0.5 7.72386 0.5 8C0.5 8.27614 0.723858 8.5 1 8.5H3.02469C3.00836 8.33555 3 8.16875 3 8C3 7.83125 3.00836 7.66445 3.02469 7.5ZM2.6967 12.5962L4.12853 11.1644C4.34011 11.4229 4.57708 11.6599 4.83563 11.8715L3.40381 13.3033C3.20854 13.4986 2.89196 13.4986 2.6967 13.3033C2.50144 13.108 2.50144 12.7915 2.6967 12.5962ZM7.5 12.9753V15C7.5 15.2761 7.72386 15.5 8 15.5C8.27614 15.5 8.5 15.2761 8.5 15V12.9753C8.33555 12.9916 8.16875 13 8 13C7.83125 13 7.66445 12.9916 7.5 12.9753ZM12.5962 13.3033L11.1644 11.8715C11.4229 11.6599 11.6599 11.4229 11.8715 11.1644L13.3033 12.5962C13.4986 12.7915 13.4986 13.108 13.3033 13.3033C13.108 13.4986 12.7915 13.4986 12.5962 13.3033ZM12.9753 8.5H15C15.2761 8.5 15.5 8.27614 15.5 8C15.5 7.72386 15.2761 7.5 15 7.5H12.9753C12.9916 7.66445 13 7.83125 13 8C13 8.16875 12.9916 8.33555 12.9753 8.5ZM13.3033 3.40381L11.8715 4.83563C11.6599 4.57708 11.4229 4.34011 11.1644 4.12853L12.5962 2.6967C12.7915 2.50144 13.108 2.50144 13.3033 2.6967C13.4986 2.89196 13.4986 3.20854 13.3033 3.40381Z"
        var ring = "M12 8C12 10.2091 10.2091 12 8 12C5.79086 12 4 10.2091 4 8C4 5.79086 5.79086 4 8 4C10.2091 4 12 5.79086 12 8ZM11 8C11 9.65685 9.65685 11 8 11C6.34315 11 5 9.65685 5 8C5 6.34315 6.34315 5 8 5C9.65685 5 11 6.34315 11 8Z"
        c.svg_path(rays, ox, oy, s, color, 0.0, True, False)
        c.svg_path(ring, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_MOON:
        # PyCharm 2025 ExpUI Dark Theme Moon (expui/meetNewUi/darkTheme.svg)
        var d = "M11.5 10.5C12.485 10.5 13.4152 10.2623 14.2356 9.84137C13.4417 12.5343 10.9502 14.5 8 14.5C4.41015 14.5 1.5 11.5899 1.5 8C1.5 5.04985 3.46572 2.55829 6.15863 1.76439C5.73766 2.58483 5.5 3.51498 5.5 4.5C5.5 7.81371 8.18629 10.5 11.5 10.5Z"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_SIDEBAR:
        # ExpUI layout window with left sidebar
        _svg_rect(c, ox, oy, sc, 2.0, 2.5, 12.0, 11.0, color, 1.5, sw)
        c.svg_path("M6 2.5V13.5", ox, oy, s, color, sw, False, False)

    elif icon == ICON_PANEL:
        # ExpUI layout window with bottom panel
        _svg_rect(c, ox, oy, sc, 2.0, 2.5, 12.0, 11.0, color, 1.5, sw)
        c.svg_path("M2 9.5H14", ox, oy, s, color, sw, False, False)

    elif icon == ICON_SPLIT:
        # PyCharm 2025 ExpUI Split Vertically (expui/general/splitVertically.svg)
        var d = "M8.5 3H12C12.5523 3 13 3.44772 13 4V12C13 12.5523 12.5523 13 12 13H8.5V3ZM7.5 2H8.5H12C13.1046 2 14 2.89543 14 4V12C14 13.1046 13.1046 14 12 14H8.5H7.5H4C2.89543 14 2 13.1046 2 12V4C2 2.89543 2.89543 2 4 2H7.5ZM7.5 13H4C3.44772 13 3 12.5523 3 12V4C3 3.44772 3.44772 3 4 3H7.5V13Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_MINIMAP:
        # PyCharm 2025 ExpUI Editor + Minimap Preview (expui/general/editorPreview.svg)
        _svg_rect(c, ox, oy, sc, 1.0, 3.0, 5.5, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 1.0, 6.0, 5.5, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 1.0, 9.0, 5.5, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 1.0, 12.0, 5.5, 1.0, color, 0.5, 0.0)
        c.svg_path("M8.5 4C8.5 3.17157 9.17157 2.5 10 2.5H13C13.8284 2.5 14.5 3.17157 14.5 4V12C14.5 12.8284 13.8284 13.5 13 13.5H10C9.17157 13.5 8.5 12.8284 8.5 12V4Z", ox, oy, s, color, sw, False, False)

    elif icon == ICON_FORMAT:
        # PyCharm 2025 ExpUI Reformat Code (expui/actions/reformatCode.svg & _dark.svg)
        _svg_rect(c, ox, oy, sc, 2.0, 3.0, 12.0, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 6.0, 6.0, 8.0, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 6.0, 9.0, 8.0, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 2.0, 12.0, 12.0, 1.0, color, 0.5, 0.0)
        var arr_c: UInt32 = 0xFF548AF7 if dark else 0xFF4682FA
        var arr = "M2.8 6.1C2.64849 5.98637 2.44579 5.96809 2.27639 6.05279C2.107 6.13749 2 6.31062 2 6.5V9.5C2 9.68939 2.107 9.86252 2.27639 9.94722C2.44579 10.0319 2.64849 10.0136 2.8 9.9L4.8 8.4C4.9259 8.30558 5 8.15738 5 8C5 7.84262 4.9259 7.69443 4.8 7.6L2.8 6.1Z"
        c.svg_path(arr, ox, oy, s, arr_c, 0.0, True, False)

    elif icon == ICON_LLVM:
        # ExpUI-style CPU / LLVM IR processor chip (16x16 1px rounded grid)
        _svg_rect(c, ox, oy, sc, 4.5, 4.5, 7.0, 7.0, color, 1.2, sw)
        _svg_rect(c, ox, oy, sc, 6.75, 6.75, 2.5, 2.5, color, 0.5, 0.0)
        var pins = "M6.5 2V4.5M9.5 2V4.5M6.5 11.5V14M9.5 11.5V14M2 6.5H4.5M2 9.5H4.5M11.5 6.5H14M11.5 9.5H14"
        c.svg_path(pins, ox, oy, s, color, sw, False, False)

    elif icon == ICON_OPEN:
        # PyCharm 2025 ExpUI Open Folder (expui/general/open.svg)
        var d = "M8.15132 4.35836L8.29689 4.5H8.5H13C13.8284 4.5 14.5 5.17157 14.5 6V12.1333C14.5 12.919 13.9104 13.5 13.25 13.5H2.75C2.08955 13.5 1.5 12.919 1.5 12.1333V3.86667C1.5 3.08099 2.08955 2.5 2.75 2.5H6.03823C6.16847 2.5 6.29357 2.55082 6.38691 2.64164L8.15132 4.35836Z"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_NEW:
        # PyCharm 2025 ExpUI New File (expui/actions/addFile.svg & _dark.svg)
        var page = "M3 13V5.82843C3 5.29799 3.21071 4.78929 3.58579 4.41421L6.41421 1.58579C6.78929 1.21071 7.29799 1 7.82843 1H11C12.1046 1 13 1.89543 13 3V8H12V3C12 2.44772 11.5523 2 11 2H8V4C8 5.10457 7.10457 6 6 6H4V13C4 13.5523 4.44772 14 5 14H8V15H5C3.89543 15 3 14.1046 3 13ZM4.41421 5L7 2.41421V4C7 4.55228 6.55228 5 6 5H4.41421Z"
        var plus = "M12.5 9C12.7761 9 13 9.22386 13 9.5V12H15.5C15.7761 12 16 12.2239 16 12.5C16 12.7761 15.7761 13 15.5 13H13V15.5C13 15.7761 12.7761 16 12.5 16C12.2239 16 12 15.7761 12 15.5V13H9.5C9.22386 13 9 12.7761 9 12.5C9 12.2239 9.22386 12 9.5 12H12V9.5C12 9.22386 12.2239 9 12.5 9Z"
        var plus_c: UInt32 = 0xFF548AF7 if dark else 0xFF3574F0
        c.svg_path(page, ox, oy, s, color, 0.0, True, True)
        c.svg_path(plus, ox, oy, s, plus_c, 0.0, True, True)

    elif icon == ICON_CHECK:
        # PyCharm 2025 ExpUI Checkmark (expui/general/greenCheckmark.svg)
        c.svg_path("M2.5 8.25L6 11.75L13.5 4.25", ox, oy, s, color, sw * Float32(1.42), False, False)

    elif icon == ICON_CLEAR:
        # PyCharm 2025 ExpUI Clear / Broom (expui/actions/clearCash.svg)
        var broom = "M8.93527 10.1424L7.63107 14.4897C4.33497 14.3053 1.69472 11.665 1.51029 8.36893L5.85762 7.06473L8.93527 10.1424ZM14.5 1.5L10 6M6.85742 6.35742L6.96289 6.25195C7.73307 5.48178 8.98178 5.48178 9.75195 6.25195C10.5221 7.02213 10.5221 8.27084 9.75195 9.04102L9.64648 9.14648"
        c.svg_path(broom, ox, oy, s, color, sw, False, False)

    elif icon == ICON_FILE_JSON:
        # PyCharm 2025 ExpUI JSON Braces (expui/fileTypes/json.svg & json_dark.svg)
        var j_col: UInt32 = 0xFFB589EC if dark else 0xFF834DF0
        var left_b = "M3.98755 9.77751C3.99755 9.39251 3.87005 9.08501 3.60505 8.85501C3.34005 8.62501 2.98255 8.51001 2.53255 8.51001H2V7.43001H2.53255C2.98255 7.43001 3.34005 7.31501 3.60505 7.08501C3.87005 6.85501 3.99755 6.54751 3.98755 6.16251L3.95755 4.58C3.94755 4.06 4.05505 3.605 4.28005 3.215C4.51005 2.825 4.83755 2.525 5.26255 2.315C5.68755 2.105 6.18755 2 6.76255 2H7.5V3.005H6.77005C6.25005 3.005 5.83755 3.15 5.53255 3.44C5.23255 3.725 5.08505 4.1125 5.09005 4.6025L5.12005 6.17001C5.13005 6.68001 4.99255 7.09751 4.70755 7.42251C4.42255 7.74251 4.03755 7.92001 3.55255 7.95501C4.03755 8.04501 4.42255 8.25501 4.70755 8.58501C4.99255 8.91001 5.13005 9.30501 5.12005 9.77001L5.09005 11.5475C5.08005 11.9875 5.21255 12.3375 5.48755 12.5975C5.76755 12.8625 6.14505 12.995 6.62005 12.995H7.5V14H6.61255C6.07755 14 5.60755 13.9 5.20255 13.7C4.80255 13.505 4.49255 13.2225 4.27255 12.8525C4.05755 12.4875 3.95255 12.06 3.95755 11.57L3.98755 9.77751Z"
        var right_b = "M12.0145 9.77751C12.0045 9.39251 12.132 9.08501 12.397 8.85501C12.662 8.62501 13.0195 8.51001 13.4695 8.51001H14V7.43001H13.4695C13.0195 7.43001 12.662 7.31501 12.397 7.08501C12.132 6.85501 12.0045 6.54751 12.0145 6.16251L12.0445 4.58C12.0545 4.06 11.9445 3.605 11.7145 3.215C11.4895 2.825 11.1645 2.525 10.7395 2.315C10.3145 2.105 9.81455 2 9.23955 2H8.5V3.005H9.23205C9.75205 3.005 10.162 3.15 10.462 3.44C10.767 3.725 10.917 4.1125 10.912 4.6025L10.882 6.17001C10.872 6.68001 11.0095 7.09751 11.2945 7.42251C11.5795 7.74251 11.9645 7.92001 12.4495 7.95501C11.9645 8.04501 11.5795 8.25501 11.2945 8.58501C11.0095 8.91001 10.872 9.30501 10.882 9.77001L10.912 11.5475C10.922 11.9875 10.787 12.3375 10.507 12.5975C10.232 12.8625 9.85705 12.995 9.38205 12.995H8.5V14H9.38955C9.92455 14 10.392 13.9 10.792 13.7C11.197 13.505 11.507 13.2225 11.722 12.8525C11.942 12.4875 12.0495 12.06 12.0445 11.57L12.0145 9.77751Z"
        c.svg_path(left_b, ox, oy, s, j_col, 0.0, True, False)
        c.svg_path(right_b, ox, oy, s, j_col, 0.0, True, False)

    elif icon == ICON_FILE_MD:
        # PyCharm 2025 ExpUI Markdown (icons/expui/markdown.svg & markdown_dark.svg)
        var md_c: UInt32 = 0xFF548AF7 if dark else 0xFF3574F0
        var arr = "M12.5929 9.9438L12.5929 4.70001L13.7929 4.70002L13.7929 9.94379L15.0763 8.66037L15.9248 9.5089L13.1929 12.2409L10.4609 9.5089L11.3095 8.66037L12.5929 9.9438Z"
        var m = "M0.5 4.70001H2.94558L4.65385 9.14463L4.76288 9.60155L4.85635 9.14463L6.51269 4.70001H8.98423V11.9692H7.14096V7.59732L7.17212 7.12482L5.34442 11.9692H4.08269L2.31212 7.17155L2.34327 7.59732V11.9692H0.5V4.70001Z"
        c.svg_path(arr, ox, oy, s, md_c, 0.0, True, True)
        c.svg_path(m, ox, oy, s, md_c, 0.0, True, False)

    elif icon == ICON_FILE_CFG:
        # PyCharm 2025 ExpUI Config file with blue gear badge (expui/fileTypes/config.svg & _dark.svg)
        var doc_fill: UInt32 = 0xFF43454A if dark else 0xFFEBECF0
        var doc_rim: UInt32 = 0xFFCED0D6 if dark else 0xFF6C707E
        var cog_fill: UInt32 = 0xFF25324D if dark else 0xFFEDF3FF
        var cog_rim: UInt32 = 0xFF548AF7 if dark else 0xFF3574F0
        var doc_bg = "M3 13V5.82843C3 5.29799 3.21071 4.78929 3.58579 4.41421L6.41421 1.58579C6.78929 1.21071 7.29799 1 7.82843 1H11C12.1046 1 13 1.89543 13 3V7.10002C12.6769 7.03443 12.3425 7 12 7C9.23858 7 7 9.23858 7 12C7 13.1256 7.37194 14.1643 7.99963 15H5C3.89543 15 3 14.1046 3 13Z"
        var doc_ol = "M3 13V5.82843C3 5.29799 3.21071 4.78929 3.58579 4.41421L6.41421 1.58579C6.78929 1.21071 7.29799 1 7.82843 1H11C12.1046 1 13 1.89543 13 3V7.10002C12.6769 7.03443 12.3425 7 12 7V3C12 2.44772 11.5523 2 11 2H8V4C8 5.10457 7.10457 6 6 6H4V13C4 13.5523 4.44772 14 5 14H7.41604C7.57202 14.357 7.76849 14.6923 7.99963 15H5C3.89543 15 3 14.1046 3 13ZM4.41421 5L7 2.41421V4C7 4.55228 6.55228 5 6 5H4.41421Z"
        var cog_bg = "M12.3086 15H11.6946L11.5668 14.6591C11.315 13.9878 10.6234 13.5885 9.91614 13.7061L9.55702 13.7659L9.25002 13.2341L9.48131 12.953C9.93681 12.3993 9.93681 11.6007 9.48131 11.047L9.25 10.7659L9.557 10.2341L9.91614 10.2939C10.6234 10.4115 11.315 10.0122 11.5668 9.34088L11.6946 9H12.3086L12.4364 9.34088C12.6882 10.0122 13.3798 10.4115 14.087 10.2939L14.4462 10.2341L14.7532 10.7659L14.5219 11.047C14.0664 11.6007 14.0664 12.3993 14.5219 12.953L14.7532 13.2341L14.4462 13.7659L14.087 13.7061C13.3798 13.5885 12.6882 13.9878 12.4364 14.6591L12.3086 15ZM13.0016 12C13.0016 12.5523 12.5539 13 12.0016 13C11.4494 13 11.0016 12.5523 11.0016 12C11.0016 11.4477 11.4494 11 12.0016 11C12.5539 11 13.0016 11.4477 13.0016 12Z"
        var cog_ol = "M13.1192 15.6756C13.046 15.8707 12.8594 16 12.651 16H11.344C11.1356 16 10.949 15.8707 10.8758 15.6756L10.6263 15.0102C10.5424 14.7865 10.3119 14.6534 10.0761 14.6926L9.37521 14.8092C9.16961 14.8434 8.96437 14.7464 8.86016 14.5659L8.20666 13.4341C8.10245 13.2536 8.12113 13.0273 8.25355 12.8664L8.70498 12.3177C8.85681 12.1331 8.85681 11.8669 8.70498 11.6824L8.25353 11.1336C8.12111 10.9727 8.10243 10.7464 8.20664 10.5659L8.86014 9.43405C8.96435 9.25355 9.1696 9.15663 9.37519 9.19083L10.0761 9.30742C10.3119 9.34664 10.5424 9.21353 10.6263 8.98976L10.8758 8.32444C10.949 8.12929 11.1356 8 11.344 8H12.651C12.8594 8 13.046 8.12929 13.1192 8.32444L13.3687 8.98976C13.4526 9.21353 13.6831 9.34664 13.9189 9.30742L14.6198 9.19083C14.8254 9.15663 15.0307 9.25355 15.1349 9.43405L15.7884 10.5659C15.8926 10.7464 15.8739 10.9727 15.7415 11.1336L15.29 11.6824C15.1382 11.8669 15.1382 12.1331 15.29 12.3177L15.7415 12.8664C15.8739 13.0273 15.8926 13.2536 15.7883 13.4341L15.1348 14.5659C15.0306 14.7464 14.8254 14.8434 14.6198 14.8092L13.9189 14.6926C13.6831 14.6534 13.4526 14.7865 13.3687 15.0102L13.1192 15.6756ZM11.6905 15H12.3045L12.4323 14.6591C12.6841 13.9878 13.3757 13.5885 14.0829 13.7061L14.4421 13.7659L14.7491 13.2341L14.5178 12.953C14.0623 12.3993 14.0623 11.6007 14.5178 11.047L14.7491 10.7659L14.4421 10.2341L14.0829 10.2939C13.3757 10.4115 12.6841 10.0122 12.4323 9.34088L12.3045 9H11.6905L11.5627 9.34088C11.3109 10.0122 10.6193 10.4115 9.91205 10.2939L9.55291 10.2341L9.24591 10.7659L9.47722 11.047C9.93273 11.6007 9.93273 12.3993 9.47722 12.953L9.24593 13.2341L9.55293 13.7659L9.91205 13.7061C10.6193 13.5885 11.3109 13.9878 11.5627 14.6591L11.6905 15Z"
        c.svg_path(doc_bg, ox, oy, s, doc_fill, 0.0, True, False)
        c.svg_path(doc_ol, ox, oy, s, doc_rim, 0.0, True, True)
        c.svg_path(cog_bg, ox, oy, s, cog_fill, 0.0, True, True)
        c.svg_path(cog_ol, ox, oy, s, cog_rim, 0.0, True, True)
        _svg_circle(c, ox, oy, sc, 12.0, 12.0, 1.0, cog_rim, 0.0)

    elif icon == ICON_FILE_CSV:
        # PyCharm 2025 ExpUI CSV file (expui/fileTypes/csv.svg & csv_dark.svg)
        var fill_c: UInt32 = 0xFF253627 if dark else 0xFFF2FCF3
        var rim_c: UInt32 = 0xFF57965C if dark else 0xFF208A3C
        _svg_rect(c, ox, oy, sc, 2.0, 2.0, 12.0, 12.0, fill_c, 2.0, 0.0)
        _svg_rect(c, ox, oy, sc, 2.0, 2.0, 12.0, 12.0, rim_c, 2.0, sw)
        c.svg_path("M5 5.5H11M5 8H11M5 10.5H9", ox, oy, s, rim_c, sw, False, False)

    elif icon == ICON_FILE_SCRIPT:
        # PyCharm 2025 ExpUI Shell Script file (expui/fileTypes/shell.svg & shell_dark.svg)
        var fill_c: UInt32 = 0xFF43454A if dark else 0xFFEBECF0
        var rim_c: UInt32 = 0xFFCED0D6 if dark else 0xFF6C707E
        _svg_rect(c, ox, oy, sc, 1.5, 2.5, 13.0, 11.0, fill_c, 1.5, 0.0)
        _svg_rect(c, ox, oy, sc, 1.5, 2.5, 13.0, 11.0, rim_c, 1.5, sw)
        c.svg_path("M4 6L6 8L4 10M7.5 10.5H11.5", ox, oy, s, rim_c, sw * Float32(1.15), False, False)

    elif icon == ICON_FILE_CODE:
        # PyCharm 2025 ExpUI Code / Markup file (expui/fileTypes/xml.svg & xml_dark.svg)
        var code_c: UInt32 = 0xFFC77D55 if dark else 0xFFE66D17
        var d = "M10.0775 2.44037C10.1656 2.12093 9.97809 1.79054 9.65866 1.70242C9.33922 1.6143 9.00882 1.80182 8.9207 2.12126L5.76529 13.5596C5.67717 13.8791 5.86469 14.2095 6.18412 14.2976C6.50356 14.3857 6.83396 14.1982 6.92208 13.8788L10.0775 2.44037ZM5.41281 4.66699C5.61982 4.92575 5.57786 5.30332 5.31911 5.51033L1.96049 8.19723L5.31911 10.8841C5.57786 11.0911 5.61982 11.4687 5.41281 11.7275C5.20581 11.9862 4.82823 12.0282 4.56947 11.8212L0.625202 8.66575L0.0395508 8.19723L0.625202 7.7287L4.56947 4.57329C4.82823 4.36628 5.20581 4.40823 5.41281 4.66699ZM10.5872 11.7275C10.3802 11.4687 10.4222 11.0911 10.6809 10.8841L14.0395 8.19725L10.6809 5.51035C10.4222 5.30334 10.3802 4.92577 10.5872 4.66701C10.7942 4.40825 11.1718 4.3663 11.4305 4.57331L15.3748 7.72872L15.9605 8.19725L15.3748 8.66577L11.4305 11.8212C11.1718 12.0282 10.7942 11.9862 10.5872 11.7275Z"
        c.svg_path(d, ox, oy, s, code_c, 0.0, True, True)

    elif icon == ICON_PROBLEMS:
        # PyCharm 2025 ExpUI Problems (expui/toolwindows/problems.svg)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 6.5, color, sw)
        c.svg_path("M8 4.6V8.4", ox, oy, s, color, sw * Float32(1.2), False, False)
        _svg_circle(c, ox, oy, sc, 8.0, 10.9, 0.78, color, 0.0)

    elif icon == ICON_MORE_VERT:
        # PyCharm 2025 ExpUI More Vertical (expui/general/moreVertical.svg)
        _svg_circle(c, ox, oy, sc, 8.0, 3.0, 1.1, color, 0.0)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 1.1, color, 0.0)
        _svg_circle(c, ox, oy, sc, 8.0, 13.0, 1.1, color, 0.0)

    elif icon == ICON_MORE_HORIZ:
        # PyCharm 2025 ExpUI More Horizontal (expui/general/moreHorizontal.svg)
        _svg_circle(c, ox, oy, sc, 3.0, 8.0, 1.1, color, 0.0)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 1.1, color, 0.0)
        _svg_circle(c, ox, oy, sc, 13.0, 8.0, 1.1, color, 0.0)

    elif icon == ICON_BELL:
        # PyCharm 2025 ExpUI Notifications Bell (expui/toolwindows/notifications.svg)
        var clapper = "M6.95674 14.4579H9.04941C8.99287 14.5871 8.91235 14.7059 8.81068 14.8076C8.59649 15.0218 8.30599 15.1421 8.00308 15.1421C7.70016 15.1421 7.40966 15.0218 7.19547 14.8076C7.0938 14.7059 7.01329 14.5871 6.95674 14.4579Z"
        var bell = "M3.9472 8.2236C3.98191 8.15418 3.99999 8.07762 3.99999 8V6C3.99999 4.29256 4.57108 3.18513 5.32407 2.50006C6.0881 1.80496 7.08663 1.50196 8.00113 1.50001H8.00892C8.92327 1.50196 9.91901 1.80486 10.6804 2.49958C11.431 3.1844 12 4.2919 12 6V8C12 8.07762 12.0181 8.15418 12.0528 8.2236L13.8492 11.8164C14.0062 12.1305 13.7779 12.5 13.4267 12.5H2.57326C2.22214 12.5 1.99376 12.1305 2.15079 11.8164L3.9472 8.2236Z"
        c.svg_path(clapper, ox, oy, s, color, sw * Float32(0.92), False, False)
        c.svg_path(bell, ox, oy, s, color, sw, False, False)

    elif icon == ICON_TRASH:
        # PyCharm 2025 ExpUI Delete / Trash (expui/general/delete.svg)
        var d = "M7 2H9C9.55228 2 10 2.44772 10 3H6C6 2.44772 6.44772 2 7 2ZM5 3C5 1.89543 5.89543 1 7 1H9C10.1046 1 11 1.89543 11 3H13C13.5523 3 14 3.44772 14 4V5V6H13V13C13 14.1046 12.1046 15 11 15H5C3.89543 15 3 14.1046 3 13V6H2V5V4C2 3.44772 2.44772 3 3 3H5ZM11 4H10H6H5H3V5H4H12H13V4H11ZM4 6H12V13C12 13.5523 11.5523 14 11 14H5C4.44772 14 4 13.5523 4 13V6ZM6.5 7C6.22386 7 6 7.22386 6 7.5V11.5C6 11.7761 6.22386 12 6.5 12C6.77614 12 7 11.7761 7 11.5V7.5C7 7.22386 6.77614 7 6.5 7ZM9 7.5C9 7.22386 9.22386 7 9.5 7C9.77614 7 10 7.22386 10 7.5V11.5C10 11.7761 9.77614 12 9.5 12C9.22386 12 9 11.7761 9 11.5V7.5Z"
        c.svg_path(d, ox, oy, s, color, 0.0, True, True)

    elif icon == ICON_TODO:
        # PyCharm 2025 ExpUI TODO toolwindow (expui/toolwindows/todo.svg)
        _svg_circle(c, ox, oy, sc, 2.7, 4.5, 0.78, color, 0.0)
        _svg_circle(c, ox, oy, sc, 2.7, 8.0, 0.78, color, 0.0)
        _svg_circle(c, ox, oy, sc, 2.7, 11.5, 0.78, color, 0.0)
        _svg_rect(c, ox, oy, sc, 5.0, 4.0, 9.0, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 5.0, 7.5, 9.0, 1.0, color, 0.5, 0.0)
        _svg_rect(c, ox, oy, sc, 5.0, 11.0, 9.0, 1.0, color, 0.5, 0.0)

    elif icon == ICON_BOOKMARKS:
        # PyCharm 2025 ExpUI Bookmarks toolwindow (expui/toolwindows/bookmarks.svg)
        var d = "M8.31216 11.5622L7.99943 11.3115L7.6867 11.5622L4.31273 14.2669C3.98543 14.5292 3.5 14.2962 3.5 13.8767V3.5C3.5 2.67157 4.17157 2 5 2H10.9989C11.8273 2 12.4989 2.67157 12.4989 3.5V13.8767C12.4989 14.2962 12.0134 14.5292 11.6861 14.2669L8.31216 11.5622Z"
        c.svg_path(d, ox, oy, s, color, sw, False, False)

    elif icon == ICON_LIGHTBULB:
        # PyCharm 2025 ExpUI Intention Lightbulb (16x16 smooth glass dome + base threads)
        var bulb = "M3.5 6.0C3.5 3.515 5.515 1.5 8.0 1.5C10.485 1.5 12.5 3.515 12.5 6.0C12.5 7.75 11.45 8.85 10.55 9.75C10.18 10.12 10.0 10.52 10.0 11.0H6.0C6.0 10.52 5.82 10.12 5.45 9.75C4.55 8.85 3.5 7.75 3.5 6.0Z"
        c.svg_path(bulb, ox, oy, s, _icon_alpha(color, 46), 0.0, True, False)
        c.svg_path(bulb, ox, oy, s, color, sw, False, False)
        c.svg_path("M6.0 12.8H10.0M6.8 14.6H9.2", ox, oy, s, color, sw, False, False)

    elif icon == ICON_QUICKFIX:
        # Crisp ExpUI Quick-Fix lightning bolt (16x16)
        var bolt = "M9.3 1.4L3.3 8.9H7.6L6.7 14.6L12.7 7.1H8.4L9.3 1.4Z"
        c.svg_path(bolt, ox, oy, s, _icon_alpha(color, 72), 0.0, True, False)
        c.svg_path(bolt, ox, oy, s, color, sw, False, False)

    elif icon == ICON_REFACTOR:
        # Crisp ExpUI bidirectional transform / refactor arrows (16x16)
        var arrows = "M2.8 5.4H12.8M10.1 2.7L12.8 5.4L10.1 8.1M13.2 10.6H3.2M5.9 7.9L3.2 10.6L5.9 13.3"
        c.svg_path(arrows, ox, oy, s, color, sw * Float32(1.05), False, False)

    elif icon == ICON_DOC:
        # Crisp ExpUI documentation / docstring card (16x16)
        _svg_rect(c, ox, oy, sc, 2.5, 1.8, 11.0, 12.4, _icon_alpha(color, 30), 1.8, 0.0)
        _svg_rect(c, ox, oy, sc, 2.5, 1.8, 11.0, 12.4, color, 1.8, sw)
        c.svg_path("M5.1 5.4H10.9M5.1 8.0H10.9M5.1 10.6H8.6", ox, oy, s, color, sw, False, False)

    elif icon == ICON_TARGET:
        # PyCharm ExpUI Select Opened File crosshair (expui/general/locate.svg)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 4.5, color, sw)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 1.2, color, 0.0)
        c.svg_path("M8 1.5V3.5M8 12.5V14.5M1.5 8H3.5M12.5 8H14.5", ox, oy, s, color, sw, False, False)

    elif icon == ICON_COLLAPSE_ALL:
        # PyCharm ExpUI Collapse All (expui/general/collapseAll.svg)
        c.svg_path("M5 3.5L8 6.5L11 3.5M5 12.5L8 9.5L11 12.5", ox, oy, s, color, sw * Float32(1.1), False, False)

    elif icon == ICON_PIN:
        # PyCharm ExpUI Pinned Tab pin icon (16x16)
        c.svg_path("M5.5 2.5H10.5L9.8 7.0L12.0 9.0H4.0L6.2 7.0L5.5 2.5Z", ox, oy, s, _icon_alpha(color, 60), 0.0, True, False)
        c.svg_path("M5.5 2.5H10.5L9.8 7.0L12.0 9.0H4.0L6.2 7.0L5.5 2.5ZM8.0 9.0V14.2", ox, oy, s, color, sw, False, False)

    elif icon == ICON_TEST:
        # PyCharm ExpUI Test Runner flask/beaker (16x16)
        c.svg_path("M6.0 2.0H10.0M6.8 2.0V6.2L3.2 12.6C2.8 13.3 3.3 14.2 4.1 14.2H11.9C12.7 14.2 13.2 13.3 12.8 12.6L9.2 6.2V2.0", ox, oy, s, color, sw, False, False)
        c.svg_path("M4.9 10.2H11.1", ox, oy, s, color, sw, False, False)

    elif icon == ICON_RERUN:
        # PyCharm ExpUI Rerun circular arrow + play triangle
        c.svg_path("M13.2 8.0C13.2 10.9 10.9 13.2 8.0 13.2C5.1 13.2 2.8 10.9 2.8 8.0C2.8 5.1 5.1 2.8 8.0 2.8C9.8 2.8 11.4 3.7 12.3 5.1M12.6 2.3V5.4H9.5", ox, oy, s, color, sw, False, False)

    elif icon == ICON_BREAKPOINTS:
        _svg_circle(c, ox, oy, sc, 4.0, 4.5, 2.1, color, sw)
        _svg_circle(c, ox, oy, sc, 4.0, 11.5, 2.1, color, sw)
        c.svg_path("M9 4.5H15M9 11.5H15", ox, oy, s, color, sw, False, False)
    elif icon == ICON_MUTE_BP:
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 5.2, color, sw)
        c.svg_path("M1 1L15 15", ox, oy, s, color, sw, False, False)
    elif icon == ICON_DEBUG:
        c.svg_path("M4 7Q4 4 8 4Q12 4 12 7V10Q12 14 8 14Q4 14 4 10ZM5 1L7 4M11 1L9 4M4 7H12M8 7V14M1 4L4 6M15 4L12 6M1 9H4M12 9H15M1 14L4 12M15 14L12 12", ox, oy, s, color, sw, False, False)
    elif icon == ICON_HISTORY:
        # PyCharm ExpUI Recent / History clock icon (16x16)
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 5.8, color, sw)
        c.svg_path("M8.0 4.8V8.2L10.6 9.8", ox, oy, s, color, sw, False, False)

    elif icon == ICON_LIBRARY:
        # PyCharm ExpUI External Libraries stacked books (16x16)
        _svg_rect(c, ox, oy, sc, 2.2, 2.5, 3.0, 11.0, color, 0.7, sw)
        _svg_rect(c, ox, oy, sc, 6.5, 2.5, 3.0, 11.0, color, 0.7, sw)
        _svg_rect(c, ox, oy, sc, 10.8, 2.5, 3.0, 11.0, color, 0.7, sw)

    elif icon == ICON_UPDATE:
        # PyCharm ExpUI IDE Update download-to-tray icon (16x16)
        c.svg_path("M8.0 2.2V10.4M4.8 7.4L8.0 10.6L11.2 7.4", ox, oy, s, color, sw, False, False)
        c.svg_path("M2.6 11.2V12.6C2.6 13.2 3.0 13.6 3.6 13.6H12.4C13.0 13.6 13.4 13.2 13.4 12.6V11.2", ox, oy, s, color, sw, False, False)

    else:
        _svg_circle(c, ox, oy, sc, 8.0, 8.0, 4.5, color, sw)


def logo(c: Canvas, cx: Int, cy: Int, size: Int) -> None:
    """Signature moJoJo squircle emblem in JetBrains product-icon style."""
    var half = size // 2
    var x = cx - half
    var y = cy - half
    var r = max(3, size // 4)
    c.grad_rect(x, y, size, size, 0xFFFF7234, 0xFF3574F0, r, False)
    var ip = max(2, Int(Float32(size) * 0.14))
    var iw = size - ip * 2
    c.rect(x + ip, y + ip, iw, iw, 0xFF18191D, max(2, r - 2))
    var s = Float32(size)
    var ox = Float32(x)
    var oy = Float32(y)
    # Crisp filled geometric 'M' + Mojo orange underline accent (JetBrains product badge style)
    var m_path = "M4.5 10.6V4.5H6.15L8 7.75L9.85 4.5H11.5V10.6H10.1V6.8L8.45 9.6H7.55L5.9 6.8V10.6H4.5Z"
    c.svg_path(m_path, ox, oy, s, 0xFFFFFFFF, 0.0, True, False)
    var sc = s / Float32(16.0)
    c.rect_f(ox + Float32(4.5) * sc, oy + Float32(11.7) * sc, Float32(4.2) * sc, Float32(1.1) * sc, 0xFFFF8244, Float32(0.55) * sc, 0.0)


def project_badge(c: Canvas, x: Int, y: Int, size: Int, initials: String, c0: UInt32, c1: UInt32) -> None:
    """PyCharm-style colored rounded square project avatar."""
    var r = max(4, size // 4)
    c.grad_rect(x, y, size, size, c0, c1, r, False)
    var fs = Float32(size) * Float32(0.46)
    c.text(initials, x, y, size, size, fs, 700, 0xFFFFFFFF, CENTER | VCENTER, FONT_UI)
