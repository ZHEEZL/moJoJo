"""UI model types, PyCharm New UI layout metrics, and action ids."""

from std.collections import List

# --- PyCharm 2025.2.4 New UI exact layout metrics (logical px) -------------
comptime HEADER_H = 38
comptime STRIPE_W = 40
comptime RIGHT_STRIPE_W = 40
comptime ISLAND_GAP = 0
comptime ISLAND_R = 0
comptime TABBAR_H = 38
comptime BREADCRUMB_H = 24
comptime PANEL_HEAD_H = 34
comptime SB_H = 28
comptime BODY_TOP = 38
comptime TREE_ROW_H = 25
comptime DIAG_ROW_H = 26

# --- popup surface kinds ---------------------------------------------------
comptime POPUP_MENU = 1
comptime POPUP_CONFIG = 2
comptime POPUP_SETTINGS = 3
comptime POPUP_ABOUT = 4
comptime POPUP_GOTO = 5
comptime POPUP_CLONE = 6
comptime POPUP_COMPLETE = 7
comptime POPUP_HOVER = 8
comptime POPUP_RENAME = 9
comptime POPUP_SIG = 10
comptime POPUP_PALETTE = 11
comptime POPUP_PROJECTS = 12
comptime POPUP_THEME = 13
comptime POPUP_GIT_BRANCHES = 14
comptime POPUP_STRUCTURE = 15
comptime POPUP_INTENTIONS = 16
comptime POPUP_BOOKMARKS = 17
comptime POPUP_FILE_INPUT = 18
comptime POPUP_DIFF = 19
comptime POPUP_OPEN_PROJECT = 20
comptime POPUP_RECENT_FILES = 21
comptime POPUP_GENERATE = 22
comptime POPUP_SURROUND = 23
comptime POPUP_REFACTOR = 24
comptime POPUP_CLIPBOARD = 25
comptime POPUP_FIND_IN_FILES = 26
comptime POPUP_QUICK_DEF = 27
comptime POPUP_RUN_CONFIG = 28
comptime POPUP_NOTIFICATIONS = 29
comptime POPUP_EXTRACT_INPUT = 30
comptime POPUP_UPDATE = 31
comptime POPUP_BREAKPOINTS = 32

# --- left/right tool window modes -----------------------------------------
comptime LEFT_PROJECT = 0
comptime LEFT_STRUCTURE = 1
comptime LEFT_GIT = 2

# --- bottom tool window tabs ----------------------------------------------
comptime BOT_PROBLEMS = 0
comptime BOT_RUN = 1
comptime BOT_TERMINAL = 2
comptime BOT_SEARCH = 3
comptime BOT_GIT = 4
comptime BOT_EMIT = 5
comptime BOT_TODO = 6
comptime BOT_DEBUG = 7

# --- actions ---------------------------------------------------------------
comptime A_NONE = 0
comptime A_MENU_FILE = 1
comptime A_MENU_EDIT = 2
comptime A_MENU_VIEW = 3
comptime A_MENU_NAVIGATE = 4
comptime A_MENU_CODE = 5
comptime A_MENU_REFACTOR = 6
comptime A_MENU_RUN = 7
comptime A_MENU_TOOLS = 8
comptime A_MENU_GIT = 9
comptime A_MENU_WINDOW = 10
comptime A_MENU_HELP = 11

comptime A_RUN = 15
comptime A_BUILD = 16
comptime A_STOP = 17
comptime A_RUN_EXE = 18
comptime A_CONFIG_COMBO = 19
comptime A_CONFIG_SET = 14

comptime A_ACT_FILES = 20
comptime A_ACT_RUN = 21
comptime A_ACT_SETTINGS = 22
comptime A_OPEN_FOLDER = 23
comptime A_REFRESH_TREE = 24
comptime A_LEFT_TAB = 25
comptime A_STRUCT_PICK = 26
comptime A_TOGGLE_RIGHT = 27

comptime A_TAB = 30
comptime A_TAB_CLOSE = 31
comptime A_TREE = 32
comptime A_PANEL_TAB = 33
comptime A_PANEL_CLOSE = 34
comptime A_DIAG = 35
comptime A_TAB_SCROLL_L = 36
comptime A_TAB_SCROLL_R = 37
comptime A_BREADCRUMB = 38

comptime A_START_OPEN = 40
comptime A_START_NEW = 41
comptime A_START_FOLDER = 42

comptime A_NEW = 50
comptime A_OPEN_FILE = 51
comptime A_SAVE = 52
comptime A_SAVE_AS = 53
comptime A_CLOSE_TAB = 54
comptime A_EXIT = 55
comptime A_UNDO = 56
comptime A_REDO = 57
comptime A_CUT = 58
comptime A_COPY = 59
comptime A_PASTE = 60
comptime A_SELECT_ALL = 61
comptime A_TOGGLE_SIDEBAR = 62
comptime A_TOGGLE_PANEL = 63
comptime A_TOGGLE_THEME = 64
comptime A_FONT_UP = 65
comptime A_FONT_DOWN = 66
comptime A_FONT_RESET = 67
comptime A_ABOUT = 68
comptime A_GITHUB = 69
comptime A_SETTINGS = 70
comptime A_TOGGLE_BREADCRUMB = 71

comptime A_DLG_CLOSE = 80
comptime A_DLG_THEME_NEXT = 81
comptime A_DLG_ACCENT_FIELD = 82
comptime A_DLG_ACCENT_APPLY = 83
comptime A_DLG_ACCENT_RESET = 84
comptime A_DLG_FONT_MINUS = 85
comptime A_DLG_FONT_PLUS = 86
comptime A_DLG_BROWSE_SDK = 87
comptime A_DLG_AUTODETECT = 88
comptime A_DLG_CONFIG_DEBUG = 89
comptime A_DLG_CONFIG_RELEASE = 90
comptime A_DLG_APPLY = 91
comptime A_DLG_FIELD_SDK = 92
comptime A_DLG_FIELD_FONT = 93
comptime A_DLG_ABOUT_CLOSE = 94
comptime A_DLG_FONT_RESET = 95
comptime A_SET_CAT = 96
comptime A_ACCENT_PRESET = 97
comptime A_DLG_OK = 98
comptime A_DLG_SHELL = 99

comptime A_DRAG_SIDEBAR = 100
comptime A_DRAG_PANEL = 101
comptime A_VSCROLL_THUMB = 102
comptime A_VSCROLL_TRACK = 103
comptime A_HSCROLL_THUMB = 104
comptime A_HSCROLL_TRACK = 105

comptime A_FIND_OPEN = 110
comptime A_FIND_REPLACE = 111
comptime A_FIND_NEXT = 112
comptime A_FIND_PREV = 113
comptime A_FIND_CLOSE = 114
comptime A_FIND_FIELD = 115
comptime A_REPL_FIELD = 116
comptime A_FIND_CASE = 117
comptime A_REPLACE_ONE = 118
comptime A_REPLACE_ALL = 119
comptime A_FIND_REGEX = 120
comptime A_GOTO_OPEN = 121
comptime A_GOTO_FIELD = 122
comptime A_GOTO_APPLY = 123
comptime A_GOTO_CLOSE = 124
comptime A_EOL_TOGGLE = 125
comptime A_TOGGLE_SPLIT = 126
comptime A_TOGGLE_MINIMAP = 127
comptime A_START_RECENT = 128
comptime A_START_TEMPLATE = 129
comptime A_START_CLONE = 130
comptime A_START_SDK = 131
comptime A_CLONE_FIELD = 132
comptime A_CLONE_APPLY = 133
comptime A_CLONE_CLOSE = 134
comptime A_SEARCH_FIELD = 135
comptime A_SEARCH_RUN = 136
comptime A_SEARCH_CASE = 137
comptime A_SEARCH_HIT = 138
comptime A_SEARCH_CLEAR = 139
comptime A_TERM_START = 140
comptime A_TERM_FIELD = 141
comptime A_COMPLETE_OPEN = 142
comptime A_COMPLETE_PICK = 143
comptime A_GOTO_DEF = 144
comptime A_HOVER_DOC = 145
comptime A_FIND_USAGES = 146
comptime A_RENAME_OPEN = 147
comptime A_RENAME_FIELD = 148
comptime A_RENAME_APPLY = 149
comptime A_RENAME_CLOSE = 150
comptime A_FORMAT_DOC = 151
comptime A_QUICK_FIX = 152

# --- new v1.0 release actions ---------------------------------------------
comptime A_WIN_MIN = 160
comptime A_WIN_MAX = 161
comptime A_WIN_CLOSE = 162
comptime A_HAMBURGER = 163
comptime A_PROJECT_POPUP = 164
comptime A_GIT_WIDGET = 165
comptime A_PALETTE_OPEN = 166
comptime A_PALETTE_FIELD = 167
comptime A_PALETTE_PICK = 168
comptime A_GIT_REFRESH = 169
comptime A_GIT_FILE = 170
comptime A_GIT_STAGE_ALL = 171
comptime A_GIT_COMMIT = 172
comptime A_GIT_MSG_FIELD = 173
comptime A_EMIT_LLVM = 174
comptime A_EMIT_ASM = 175
comptime A_EMIT_REFRESH = 176
comptime A_EMIT_OPEN = 177
comptime A_TERM_CLEAR = 178
comptime A_TERM_RESTART = 179
comptime A_TERM_SHELL = 180
comptime A_OUTPUT_CLEAR = 181
comptime A_WEL_TAB = 182
comptime A_WEL_FILTER = 183
comptime A_WEL_RECENT_DEL = 184
comptime A_COMMENT_LINE = 185
comptime A_DUP_LINE = 186
comptime A_DEL_LINE = 187
comptime A_MOVE_UP = 188
comptime A_MOVE_DOWN = 189
comptime A_STATUS_PROBLEMS = 190
comptime A_RETURN_WELCOME = 191
comptime A_PROJ_PICK_RECENT = 192
comptime A_DLG_CANCEL = 193
comptime A_THEME_POPUP = 194
comptime A_NEXT_DIAG = 195
comptime A_PREV_DIAG = 196
comptime A_PROJECT_VIEW_POPUP = 197
comptime A_EXT_LIBS = 198
comptime A_TOGGLE_MENU_BAR = 199
comptime A_SET_SEARCH = 200
comptime A_PLUG_TAB = 201
comptime A_PLUG_SELECT = 202
comptime A_PLUG_INSTALL = 203
comptime A_PLUG_TOGGLE = 204
comptime A_PLUG_REMOVE = 205
comptime A_PLUG_RELOAD = 206
comptime A_PLUG_OPEN_DIR = 207
comptime A_PLUG_RUN = 208
comptime A_OPEN_PLUGINS = 209
comptime A_FOLD_ALL = 210
comptime A_UNFOLD_ALL = 211
comptime A_RELOAD_DISK = 212
comptime A_INSTALL_MOJO = 213
comptime A_GIT_CHECK = 214
comptime A_GIT_CHECK_ALL = 215
comptime A_GIT_AMEND = 216
comptime A_GIT_COMMIT_PUSH = 217
comptime A_GIT_PUSH = 218
comptime A_GIT_PULL = 219
comptime A_GIT_ROLLBACK = 220
comptime A_GIT_LOG_SELECT = 221
comptime A_GIT_LOG_FILTER = 222
comptime A_GIT_BRANCH_PICK = 223
comptime A_GIT_COMMIT_FILE = 224
comptime A_GIT_LOCAL_TOGGLE = 225
comptime A_GIT_REMOTE_TOGGLE = 226
comptime A_GIT_POPUP_OPEN = 227
comptime A_GIT_POPUP_SEARCH = 228
comptime A_GIT_POPUP_NEW_BRANCH = 229
comptime A_GIT_POPUP_CHECKOUT_REF = 230
comptime A_GIT_POPUP_LOCAL_TOGGLE = 231
comptime A_GIT_POPUP_REMOTE_TOGGLE = 232
comptime A_GIT_CHECKOUT_LOCAL = 233
comptime A_GIT_CHECKOUT_REMOTE = 234
comptime A_GIT_POPUP_SUBMIT = 235
comptime A_GIT_POPUP_BACK = 236
comptime A_GIT_FETCH = 237
comptime A_GIT_OPEN_COMMIT = 238
comptime A_NAV_BACK = 240
comptime A_NAV_FORWARD = 241
comptime A_STRUCT_POPUP = 242
comptime A_STRUCT_POPUP_PICK = 243
comptime A_INTENTION_PICK = 244
comptime A_OPTIMIZE_IMPORTS = 245
comptime A_BOOKMARK_TOGGLE = 246
comptime A_BOOKMARK_POPUP = 247
comptime A_BOOKMARK_PICK = 248
comptime A_BOOKMARK_DEL = 249
comptime A_MC_ADD_NEXT = 250
comptime A_MC_DROP_LAST = 251
comptime A_MC_SELECT_ALL = 252
comptime A_TODO_REFRESH = 253
comptime A_TODO_FILTER = 254
comptime A_TODO_PICK = 255
comptime A_PALETTE_SCOPE = 256
comptime A_TREE_NEW_FILE = 257
comptime A_TREE_NEW_DIR = 258
comptime A_TREE_RENAME = 259
comptime A_TREE_DELETE = 260
comptime A_TREE_COPY_PATH = 261
comptime A_TREE_REVEAL = 262
comptime A_FILE_INPUT_APPLY = 263
comptime A_FILE_INPUT_CLOSE = 264
comptime A_FILE_INPUT_FIELD = 265
comptime A_TAB_CLOSE_OTHERS = 266
comptime A_TAB_CLOSE_ALL = 267
comptime A_TAB_COPY_PATH = 268
comptime A_TAB_REVEAL = 269
comptime A_GIT_SHOW_DIFF = 270
comptime A_DIFF_CLOSE = 271
comptime A_OPEN_PROJ_THIS = 272
comptime A_OPEN_PROJ_NEW = 273
comptime A_OPEN_PROJ_CANCEL = 274
comptime A_UI_LANGUAGE = 275
comptime A_OUTPUT_RAW = 276
comptime A_OUTPUT_LOCATION = 277
comptime A_FONT_PICK = 278
comptime A_FONT_SCROLL = 279
comptime A_FONT_SIZE = 280
comptime A_FONT_CLEAR = 281
comptime A_SET_SEARCH_CLEAR = 282
comptime A_SET_GROUP_TOGGLE = 283
comptime A_TREE_ROOT_TOGGLE = 284
comptime A_GIT_CHANGES_TOGGLE = 285

# --- PyCharm 1-to-1 parity actions ----------------------------------------
comptime A_RECENT_FILES = 290
comptime A_RECENT_PICK_TOOL = 291
comptime A_RECENT_PICK_FILE = 292
comptime A_GENERATE_OPEN = 293
comptime A_GENERATE_PICK = 294
comptime A_SURROUND_OPEN = 295
comptime A_SURROUND_PICK = 296
comptime A_REFACTOR_OPEN = 297
comptime A_REFACTOR_PICK = 298
comptime A_EXTRACT_VAR = 299
comptime A_EXTRACT_COMPTIME = 300
comptime A_EXTRACT_FUNC = 301
comptime A_INLINE_VAR = 302
comptime A_EXTRACT_FIELD = 303
comptime A_EXTRACT_APPLY = 304
comptime A_EXTRACT_CLOSE = 305
comptime A_CLIPBOARD_OPEN = 306
comptime A_CLIPBOARD_PICK = 307
comptime A_FIF_OPEN = 308
comptime A_FIF_FIELD_Q = 309
comptime A_FIF_FIELD_R = 310
comptime A_FIF_FIELD_MASK = 311
comptime A_FIF_CASE = 312
comptime A_FIF_WHOLE = 313
comptime A_FIF_REPLACE_MODE = 314
comptime A_FIF_PICK = 315
comptime A_FIF_OPEN_WIN = 316
comptime A_FIF_REPLACE_ALL = 317
comptime A_FIF_CLOSE = 318
comptime A_QUICK_DEF_OPEN = 319
comptime A_QUICK_DEF_GOTO = 320
comptime A_RUN_CFG_EDIT = 321
comptime A_RUN_CFG_SELECT = 322
comptime A_RUN_CFG_ADD = 323
comptime A_RUN_CFG_DEL = 324
comptime A_RUN_CFG_FIELD = 325
comptime A_RUN_CFG_KIND = 326
comptime A_RUN_CFG_OPT = 327
comptime A_RUN_CFG_SAVE = 328
comptime A_RUN_CFG_CLOSE = 329
comptime A_RUN_TESTS = 330
comptime A_NOTIF_OPEN = 331
comptime A_NOTIF_CLEAR = 332
comptime A_TOAST_DISMISS = 333
comptime A_HOVER_QUICKFIX = 334
comptime A_JOIN_LINES = 335
comptime A_TOGGLE_CASE = 336
comptime A_SORT_LINES = 337
comptime A_BLOCK_COMMENT = 338
comptime A_START_LINE_BELOW = 339
comptime A_START_LINE_ABOVE = 340
comptime A_TOGGLE_WRAP = 341
comptime A_TOGGLE_WS = 342
comptime A_TOGGLE_GUIDES = 343
comptime A_TOGGLE_CODE_VISION = 344
comptime A_TAB_WIDTH_TOGGLE = 345
comptime A_TAB_PIN = 346
comptime A_TAB_CLOSE_RIGHT = 347
comptime A_TAB_CLOSE_UNMOD = 348
comptime A_REOPEN_TAB = 349
comptime A_TREE_LOCATE = 350
comptime A_TREE_COLLAPSE_ALL = 351
comptime A_EXT_LIB_TOGGLE = 352
comptime A_EXT_LIB_OPEN = 353
comptime A_SCRATCH_NEW = 354
comptime A_PROB_SCOPE = 355
comptime A_PROB_FILTER = 356
comptime A_STRUCT_SORT = 357
comptime A_PARAM_INFO = 358
comptime A_BREADCRUMB_CLICK = 359
comptime A_TEMPLATE_INSERT = 360
comptime A_TERM_NEW_TAB = 361
comptime A_TERM_PICK_TAB = 362
comptime A_TERM_CLOSE_TAB = 363
comptime A_LIVE_TPL_SELECT = 364
comptime A_HIDE_ALL_TOOLS = 365
comptime A_HIDE_ACTIVE_TOOL = 366
comptime A_EXTEND_SELECTION = 367
comptime A_SHRINK_SELECTION = 368
comptime A_SPLIT_RIGHT = 369
comptime A_SPLIT_DOWN = 370
comptime A_FOCUS_PANE = 371
comptime A_DRAG_SPLIT = 372
comptime A_UNSPLIT = 373
comptime A_COLUMN_MODE = 374
comptime A_CLONE_ABOVE = 375
comptime A_CLONE_BELOW = 376
comptime A_LINE_END_CARETS = 377
comptime A_FIND_WORD = 378
comptime A_FIND_SELECT_ALL = 379
comptime A_CYCLE_TAB = 380
comptime A_KEY_ROW = 381
comptime A_KEY_EDIT = 382
comptime A_KEY_CLEAR = 383
comptime A_KEY_RESET = 384
comptime A_KEY_RESET_ALL = 385
comptime A_KEY_ACCEPT = 386
comptime A_KEY_CANCEL = 387
comptime A_KEY_FILTER = 388
comptime A_KEY_LOOKUP = 389
comptime A_KEY_IMPORT = 390
comptime A_KEY_EXPORT = 391
comptime A_FIND_SELECTION = 392
comptime A_TEST_RESULT = 393
comptime A_TEST_FAILED = 394
comptime A_TEST_REPEAT = 395
comptime A_TEST_FILTER = 396
comptime A_TEST_CONSOLE = 397
comptime A_TEST_SINGLE = 398
comptime A_TEST_PROJECT = 399
comptime A_TEST_TREE = 400
comptime A_TEST_GROUP = 401
comptime A_TEST_FILE = 402
comptime A_TEST_HISTORY = 403
comptime A_TEST_RESTORE = 404
comptime A_TEST_COMPARE = 405
comptime A_TEST_BASELINE = 406
comptime A_TEST_CLEAR_HISTORY = 407
comptime A_TEST_LIVE = 408
comptime A_TEST_CHANGES = 409
comptime A_UPDATE_CHECK = 410
comptime A_UPDATE_OPEN = 411
comptime A_UPDATE_START = 412
comptime A_UPDATE_RESTART = 413
comptime A_UPDATE_LATER = 414
comptime A_UPDATE_IGNORE = 415
comptime A_UPDATE_CANCEL = 416
comptime A_UPDATE_OPEN_GH = 417
comptime A_UPDATE_TOGGLE_AUTO = 418
comptime A_UPDATE_TOGGLE_BG = 419
comptime A_UPDATE_CHANNEL = 420
comptime A_UPDATE_CLEAR_IGNORED = 421
comptime A_DEBUG_START = 422
comptime A_BREAKPOINT = 423
comptime A_DEBUG_RESUME = 424
comptime A_STEP_OVER = 425
comptime A_STEP_INTO = 426
comptime A_STEP_OUT = 427
comptime A_DEBUG_FRAME = 428
comptime A_DEBUG_WATCH = 429
comptime A_DEBUG_LOCAL = 430
comptime A_DEBUG_UNWATCH = 431
comptime A_VIEW_BREAKPOINTS = 432
comptime A_MUTE_BREAKPOINTS = 433
comptime A_BP_PICK = 434
comptime A_BP_ENABLED = 435
comptime A_BP_SUSPEND = 436
comptime A_BP_TEMP = 437
comptime A_BP_CONDITION = 438
comptime A_BP_LOG = 439
comptime A_BP_REMOVE = 440
comptime A_BP_JUMP = 441
comptime A_BP_SAVE = 442
comptime A_BP_ADD = 443
comptime A_BP_EDIT = 444


@fieldwise_init
struct Tab(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var name: String
    var text: String
    var dirty: Bool
    var line: Int
    var col: Int
    var pos: Int
    var top_line: Int
    var untitled: Bool
    var eol: Int   # 0 = CRLF, 2 = LF
    var mtime: Int
    var pinned: Bool
    var read_only: Bool
    var editor_id: Int  # native view ID, 0 until first activation
    var style_version: Int
    var saved_view: String
    var second: Bool


@fieldwise_init
struct NotifItem(Movable, Copyable, ImplicitlyCopyable):
    var title: String
    var detail: String
    var kind: Int      # 0 = info, 1 = success, 2 = warning, 3 = error
    var time_str: String
    var action: Int    # optional click action (e.g. A_UPDATE_OPEN), 0 = none


@fieldwise_init
struct Hit(Movable, Copyable, ImplicitlyCopyable):
    var x: Int
    var y: Int
    var w: Int
    var h: Int
    var action: Int
    var arg: Int


@fieldwise_init
struct PopupItem(Movable, Copyable, ImplicitlyCopyable):
    var label: String
    var shortcut: String
    var action: Int
    var arg: Int
    var enabled: Bool
    var kind: Int  # 0 = item, 1 = sep, 2 = check/config, 3 = header/section


@fieldwise_init
struct PaletteItem(Movable, Copyable, ImplicitlyCopyable):
    var kind: Int     # 0 action, 1 file, 2 symbol, 3 tab, 4 recent file, 5 text match
    var title: String
    var subtitle: String
    var shortcut: String
    var action: Int
    var arg: Int
    var path: String
    var line: Int
    var score: Int


@fieldwise_init
struct NavSpot(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int     # 1-based
    var col: Int      # 1-based


@fieldwise_init
struct Bookmark(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int     # 1-based
    var preview: String


def menu_item(label: String, shortcut: String, action: Int) -> PopupItem:
    return PopupItem(label, shortcut, action, 0, True, 0)


def menu_sep() -> PopupItem:
    return PopupItem("", "", A_NONE, 0, False, 1)
