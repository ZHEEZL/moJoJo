"""Windows keyboard bindings shared by the editor, menus and Settings."""

from std.collections import List
from src.core.util import split_lines, str_find, str_strip, substr, utf8_append
from src.platform import host
from src.ui import model as m
from src.ui.tool_windows import tool_shortcuts
from src.language.palette import SEARCH_ACTIONS, SEARCH_TYPES, SEARCH_FILES, SEARCH_SYMBOLS


def chord(vk: Int, mods: Int) -> Int:
    return mods * 256 + vk if 0 < vk < 256 and 0 <= mods <= 7 else 0


def _name(vk: Int) -> String:
    if 65 <= vk <= 90 or 48 <= vk <= 57:
        return utf8_append("", vk)
    if 112 <= vk <= 123:
        return "F" + String(vk - 111)
    if vk == 9:
        return "Tab"
    if vk == 13:
        return "Enter"
    if vk == 27:
        return "Esc"
    if vk == 32:
        return "Space"
    if vk == 33:
        return "PageUp"
    if vk == 34:
        return "PageDown"
    if vk == 37:
        return "Left"
    if vk == 38:
        return "Up"
    if vk == 39:
        return "Right"
    if vk == 40:
        return "Down"
    if vk == 45:
        return "Insert"
    if vk == 107:
        return "Num+"
    if vk == 109:
        return "Num-"
    if vk == 186:
        return ";"
    if vk == 187:
        return "+"
    if vk == 188:
        return ","
    if vk == 189:
        return "-"
    if vk == 190:
        return "."
    if vk == 191:
        return "/"
    if vk == 192:
        return "`"
    if vk == 219:
        return "["
    if vk == 220:
        return "\\"
    if vk == 221:
        return "]"
    if vk == 222:
        return "'"
    return ""


def key_label(code: Int) -> String:
    var mods = code // 256
    var result = String("")
    if (mods & 2) != 0:
        result += "Ctrl+"
    if (mods & 4) != 0:
        result += "Alt+"
    if (mods & 1) != 0:
        result += "Shift+"
    return result + _name(code % 256)


def allowed_key(code: Int) -> Bool:
    if code <= 0 or code >= 2048:
        return False
    var vk = code % 256
    var mods = code // 256
    if 112 <= vk <= 123:
        return not (vk == host.VK_F4 and (mods & host.MOD_ALT) != 0)
    if vk == host.VK_ESCAPE:
        return mods == host.MOD_SHIFT
    if vk == host.VK_RETURN:
        return mods != 0
    if vk == host.VK_TAB or vk == host.VK_PRIOR or vk == host.VK_NEXT:
        return mods == 2 or mods == 3
    if vk == host.VK_INSERT or 37 <= vk <= 40:
        return (mods & host.MOD_ALT) != 0
    if mods == host.MOD_CTRL and (vk == 65 or vk == 67 or vk == 86 or vk == 88):
        return False
    if mods == host.MOD_ALT and vk == host.VK_SPACE:
        return False
    return mods >= 2 and _name(vk).byte_length() > 0


@fieldwise_init
struct Binding(Copyable, Movable, ImplicitlyCopyable):
    var action: Int
    var arg: Int
    var label: String
    var base: Int
    var key: Int

    def id(self) -> String:
        # Keep aliases distinct and independent of row order or locale.
        return String(self.action) + "." + String(self.arg) + "." + String(self.base)


struct Keymap(Copyable, Movable):
    var items: List[Binding]

    def __init__(out self):
        self.items = List[Binding]()
        # Modifiers use the host mask (Shift=1, Ctrl=2, Alt=4).
        self.add(m.A_PALETTE_OPEN, SEARCH_ACTIONS, "Find Action", 65, 3)
        self.add(m.A_PALETTE_OPEN, SEARCH_TYPES, "Go to Type", 78, 2)
        self.add(m.A_PALETTE_OPEN, SEARCH_FILES, "Go to File", 78, 3)
        self.add(m.A_PALETTE_OPEN, SEARCH_SYMBOLS, "Go to Symbol", 78, 7)
        self.add(m.A_RECENT_FILES, 0, "Recent Files...", 69, 2)
        self.add(m.A_STRUCT_POPUP, 0, "File Structure Popup", host.VK_F12, 2)
        self.add(m.A_GOTO_DEF, 0, "Go to Declaration", 66, 2)
        self.add(m.A_GOTO_DEF, 0, "Go to Declaration", host.VK_F12, 0)
        self.add(m.A_FIND_USAGES, 0, "Find Usages", host.VK_F7, 4)
        self.add(m.A_FIND_USAGES, 0, "Find Usages", host.VK_F12, 1)
        self.add(m.A_GOTO_OPEN, 0, "Go to Line...", 71, 2)
        self.add(m.A_NAV_BACK, 0, "Navigate Back", host.VK_LEFT, 6)
        self.add(m.A_NAV_FORWARD, 0, "Navigate Forward", host.VK_RIGHT, 6)
        self.add(m.A_BOOKMARK_TOGGLE, 0, "Toggle Bookmark", host.VK_F11, 0)
        self.add(m.A_BOOKMARK_POPUP, 0, "Show Bookmarks...", host.VK_F11, 1)
        self.add(m.A_FIND_OPEN, 0, "Find in File...", 70, 2)
        self.add(m.A_FIND_REPLACE, 0, "Replace in File...", 82, 2)
        self.add(m.A_FIND_REPLACE, 0, "Replace in File...", 72, 2)
        self.add(m.A_FIND_NEXT, 0, "Find Next", host.VK_F3, 0)
        self.add(m.A_FIND_PREV, 0, "Find Previous", host.VK_F3, 1)
        self.add(m.A_FIF_OPEN, 0, "Find in Files (Project)...", 70, 3)
        self.add(m.A_FIF_OPEN, 1, "Replace in Files (Project)...", 82, 3)
        self.add(m.A_RUN, 0, "Run Current File", host.VK_F10, 1)
        self.add(m.A_RUN, 0, "Run Current File", host.VK_F5, 0)
        self.add(m.A_STOP, 0, "Stop Running Process", host.VK_F2, 2)
        self.add(m.A_STOP, 0, "Stop Running Process", host.VK_F9, 0)
        self.add(m.A_BUILD, 0, "Build Executable", host.VK_F9, 2)
        self.add(m.A_RUN_EXE, 0, "Run Built Executable", host.VK_F6, 0)
        self.add(m.A_DEBUG_START, 0, "Debug Current File", host.VK_F9, 1)
        self.add(m.A_VIEW_BREAKPOINTS, 0, "View Breakpoints", host.VK_F8, 3)
        self.add(m.A_MUTE_BREAKPOINTS, 0, "Mute Breakpoints", 0, 0)
        self.add(m.A_BP_EDIT, 0, "Edit Breakpoint", 0, 0)
        self.add(m.A_BREAKPOINT, 0, "Toggle Line Breakpoint", host.VK_F8, 2)
        self.add(m.A_DEBUG_RESUME, 0, "Resume Program", 0, 0)
        self.add(m.A_STEP_OVER, 0, "Step Over", host.VK_F8, 0)
        self.add(m.A_STEP_INTO, 0, "Step Into", host.VK_F7, 0)
        self.add(m.A_STEP_OUT, 0, "Step Out", host.VK_F8, 1)
        self.add(m.A_DEBUG_WATCH, 0, "Toggle Watch", host.VK_F8, 4)
        self.add(m.A_RUN_TESTS, 0, "Run Mojo Tests", 0, 0)
        self.add(m.A_TEST_HISTORY, 0, "Show Test History", 0, 0)
        self.add(m.A_TEST_PROJECT, 0, "Run All Project Tests", 0, 0)
        self.add(m.A_TEST_FAILED, 0, "Rerun Failed", 0, 0)
        self.add(m.A_RUN_CFG_EDIT, 0, "Edit Run Configurations...", 0, 0)
        self.add(m.A_NEW, 0, "New File", host.VK_INSERT, 6)
        self.add(m.A_SCRATCH_NEW, 0, "New Scratch File (Mojo)", host.VK_INSERT, 7)
        self.add(m.A_OPEN_FILE, 0, "Open File...", 79, 2)
        self.add(m.A_OPEN_FOLDER, 0, "Open Folder...", 0, 0)
        self.add(m.A_SAVE, 0, "Save File", 83, 2)
        self.add(m.A_SAVE_AS, 0, "Save As...", 83, 3)
        self.add(m.A_CLOSE_TAB, 0, "Close Tab", host.VK_F4, 2)
        self.add(m.A_REOPEN_TAB, 0, "Reopen Closed Tab", 84, 3)
        self.add(m.A_CYCLE_TAB, 1, "Next Tab", host.VK_TAB, 2)
        self.add(m.A_CYCLE_TAB, 1, "Next Tab", host.VK_NEXT, 2)
        self.add(m.A_CYCLE_TAB, 2, "Previous Tab", host.VK_TAB, 3)
        self.add(m.A_CYCLE_TAB, 2, "Previous Tab", host.VK_PRIOR, 2)
        self.add(m.A_SPLIT_RIGHT, -1, "Split Right", 0, 0)
        self.add(m.A_SPLIT_DOWN, -1, "Split Down", 0, 0)
        self.add(m.A_FOCUS_PANE, 0, "Go to Next Splitter", 0, 0)
        self.add(m.A_UNSPLIT, 0, "Unsplit", 0, 0)
        self.add(m.A_EXTEND_SELECTION, 0, "Extend Selection", 87, 2)
        self.add(m.A_SHRINK_SELECTION, 0, "Shrink Selection", 87, 3)
        self.add(m.A_COLUMN_MODE, 0, "Column Selection Mode", host.VK_INSERT, 5)
        self.add(m.A_LINE_END_CARETS, 0, "Add Carets to Ends of Selected Lines", 71, 5)
        self.add(m.A_MC_ADD_NEXT, 0, "Add Selection for Next Occurrence", 74, 4)
        self.add(m.A_MC_DROP_LAST, 0, "Unselect Occurrence", 74, 5)
        self.add(m.A_MC_SELECT_ALL, 0, "Select All Occurrences", 74, 7)
        self.add(m.A_UNDO, 0, "Undo", 90, 2)
        self.add(m.A_REDO, 0, "Redo", 89, 2)
        self.add(m.A_REDO, 0, "Redo", 90, 3)
        self.add(m.A_CLIPBOARD_OPEN, 0, "Paste from Clipboard History...", 86, 3)
        self.add(m.A_DUP_LINE, 0, "Duplicate Line", 68, 2)
        self.add(m.A_DEL_LINE, 0, "Delete Line", 75, 3)
        self.add(m.A_MOVE_UP, 0, "Move Line Up", host.VK_UP, 4)
        self.add(m.A_MOVE_DOWN, 0, "Move Line Down", host.VK_DOWN, 4)
        self.add(m.A_JOIN_LINES, 0, "Join Lines", 74, 3)
        self.add(m.A_TOGGLE_CASE, 0, "Toggle Case", 85, 3)
        self.add(m.A_START_LINE_ABOVE, 0, "Start New Line Above", host.VK_RETURN, 6)
        self.add(m.A_START_LINE_BELOW, 0, "Start New Line Below", host.VK_RETURN, 1)
        self.add(m.A_COMMENT_LINE, 0, "Toggle Line Comment", host.VK_OEM_2, 2)
        self.add(m.A_BLOCK_COMMENT, 0, "Toggle Block Comment", host.VK_OEM_2, 3)
        self.add(m.A_COMPLETE_OPEN, 0, "Code Completion", host.VK_SPACE, 2)
        self.add(m.A_PARAM_INFO, 0, "Parameter Info", 80, 2)
        self.add(m.A_HOVER_DOC, 0, "Quick Documentation", 81, 2)
        self.add(m.A_HOVER_DOC, 0, "Quick Documentation", 75, 2)
        self.add(m.A_QUICK_DEF_OPEN, 0, "Quick Definition", 73, 3)
        self.add(m.A_GENERATE_OPEN, 0, "Generate Code (Alt+Insert)...", host.VK_INSERT, 4)
        self.add(m.A_SURROUND_OPEN, 0, "Surround With...", 84, 6)
        self.add(m.A_REFACTOR_OPEN, 0, "Refactor This...", 84, 7)
        self.add(m.A_RENAME_OPEN, 0, "Rename Symbol", host.VK_F6, 1)
        self.add(m.A_RENAME_OPEN, 0, "Rename Symbol", host.VK_F2, 0)
        self.add(m.A_EXTRACT_VAR, 0, "Extract Variable...", 86, 6)
        self.add(m.A_EXTRACT_COMPTIME, 0, "Extract Constant (comptime)...", 67, 6)
        self.add(m.A_EXTRACT_FUNC, 0, "Extract Function...", 77, 6)
        self.add(m.A_INLINE_VAR, 0, "Inline Variable", 78, 6)
        self.add(m.A_FORMAT_DOC, 0, "Format Code", 76, 6)
        self.add(m.A_OPTIMIZE_IMPORTS, 0, "Optimize & Sort Imports", 79, 6)
        self.add(m.A_QUICK_FIX, 0, "Show Context Actions / Quick Fix", host.VK_RETURN, 4)
        self.add(m.A_QUICK_FIX, 0, "Show Context Actions / Quick Fix", host.VK_OEM_PERIOD, 2)
        self.add(m.A_GIT_PULL, 0, "Update Project (Pull)", 84, 2)
        self.add(m.A_TOGGLE_PANEL, 0, "Toggle Bottom Panel", 74, 2)
        self.add(m.A_FONT_UP, 0, "Increase Font Size", host.VK_OEM_PLUS, 2)
        self.add(m.A_FONT_UP, 0, "Increase Font Size", 107, 2)
        self.add(m.A_FONT_DOWN, 0, "Decrease Font Size", host.VK_OEM_MINUS, 2)
        self.add(m.A_FONT_DOWN, 0, "Decrease Font Size", 109, 2)
        self.add(m.A_FONT_RESET, 0, "Reset Font Size", 48, 2)
        self.add(m.A_SETTINGS, 0, "Settings...", 83, 6)
        self.add(m.A_SETTINGS, 0, "Settings...", host.VK_OEM_COMMA, 2)
        self.add(m.A_ABOUT, 0, "About moJoJo", host.VK_F1, 0)
        for tool in tool_shortcuts():
            self.add(tool.action, tool.arg, tool.label, tool.vk, tool.mods)

    def add(mut self, action: Int, arg: Int, label: String, vk: Int, mods: Int):
        var code = chord(vk, mods)
        self.items.append(Binding(action, arg, label, code, code))

    def install(self):
        host.keymap_set(0)
        for item in self.items:
            # Consume disabled defaults too, so Scintilla cannot reuse them.
            if item.base > 0:
                host.keymap_set(item.base)
            if item.key > 0 and item.key != item.base:
                host.keymap_set(item.key)

    def owner(self, code: Int) -> Int:
        if code > 0:
            for i in range(len(self.items)):
                if self.items[i].key == code:
                    return i
        return -1

    def command(self, vk: Int, mods: Int) -> Tuple[Int, Int]:
        var i = self.owner(chord(vk, mods))
        if i >= 0:
            return (self.items[i].action, self.items[i].arg)
        return (0, 0)

    def display(self, action: Int, arg: Int, fallback: String) -> String:
        var found = False
        var result = String("")
        for item in self.items:
            if item.action == action and item.arg == arg:
                found = True
                if item.key != 0:
                    if result.byte_length() > 0:
                        result += " / "
                    result += key_label(item.key)
        return result if found else fallback

    def assign(mut self, index: Int, code: Int, reassign: Bool = False) -> Bool:
        if index < 0 or index >= len(self.items) or (code != 0 and not allowed_key(code)):
            return False
        var other = self.owner(code)
        if other >= 0 and other != index:
            if not reassign:
                return False
            self.items[other].key = 0
        self.items[index].key = code
        return True

    def serialize(self) -> String:
        var result = String("keymap-v1\n")
        for item in self.items:
            if item.key != item.base:
                result += item.id() + "=" + String(item.key) + "\n"
        return result^

    def restore(mut self, data: String) -> Bool:
        # Validate the final table, so swaps and reassignments load in any order.
        if data.byte_length() > 16384:
            return False
        var lines = split_lines(data)
        if len(lines) == 0 or str_strip(lines[0]) != "keymap-v1":
            return False
        var seen = List[Bool](length=len(self.items), fill=False)
        var keys = List[Int]()
        for item in self.items:
            keys.append(item.base)
        for n in range(1, len(lines)):
            var line = str_strip(lines[n])
            if line.byte_length() == 0:
                continue
            var sep = str_find(line, "=")
            if sep <= 0:
                return False
            var name = substr(line, 0, sep)
            var code: Int
            try:
                code = Int(substr(line, sep + 1, line.byte_length()))
            except e:
                return False
            if code != 0 and not allowed_key(code):
                return False
            var known = False
            for i in range(len(self.items)):
                if self.items[i].id() == name:
                    if seen[i]:
                        return False
                    seen[i] = True
                    keys[i] = code
                    known = True
                    break
            if not known:
                return False
        for i in range(len(keys)):
            if keys[i] != 0:
                for j in range(i):
                    if keys[j] == keys[i]:
                        return False
        for i in range(len(keys)):
            self.items[i].key = keys[i]
        return True
