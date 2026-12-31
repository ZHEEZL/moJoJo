"""Shared shortcuts for window dispatch, Search Everywhere and Settings."""

from std.collections import List
from src.platform import host
from src.ui.model import (
    A_LEFT_TAB, A_PANEL_TAB, A_HIDE_ALL_TOOLS, A_HIDE_ACTIVE_TOOL,
    LEFT_PROJECT, LEFT_GIT, LEFT_STRUCTURE,
    BOT_SEARCH, BOT_RUN, BOT_PROBLEMS, BOT_GIT, BOT_TERMINAL,
)


@fieldwise_init
struct ToolShortcut(Copyable, Movable, ImplicitlyCopyable):
    var label: String
    var keys: String
    var vk: Int
    var mods: Int
    var action: Int
    var arg: Int


def tool_shortcuts() -> List[ToolShortcut]:
    return [
        ToolShortcut("Project", "Alt+1", 49, host.MOD_ALT, A_LEFT_TAB, LEFT_PROJECT),
        ToolShortcut("Commit", "Alt+0", 48, host.MOD_ALT, A_LEFT_TAB, LEFT_GIT),
        ToolShortcut("Structure", "Alt+7", 55, host.MOD_ALT, A_LEFT_TAB, LEFT_STRUCTURE),
        ToolShortcut("Find", "Alt+3", 51, host.MOD_ALT, A_PANEL_TAB, BOT_SEARCH),
        ToolShortcut("Run", "Alt+4", 52, host.MOD_ALT, A_PANEL_TAB, BOT_RUN),
        ToolShortcut("Problems", "Alt+6", 54, host.MOD_ALT, A_PANEL_TAB, BOT_PROBLEMS),
        ToolShortcut("Git", "Alt+9", 57, host.MOD_ALT, A_PANEL_TAB, BOT_GIT),
        ToolShortcut("Terminal", "Alt+F12", host.VK_F12, host.MOD_ALT, A_PANEL_TAB, BOT_TERMINAL),
        ToolShortcut("Hide Active Tool Window", "Shift+Esc", host.VK_ESCAPE, host.MOD_SHIFT, A_HIDE_ACTIVE_TOOL, 0),
        ToolShortcut("Hide / Restore All Tool Windows", "Ctrl+Shift+F12", host.VK_F12, host.MOD_CTRL | host.MOD_SHIFT, A_HIDE_ALL_TOOLS, 0),
    ]


def tool_command(vk: Int, mods: Int) -> Tuple[Int, Int]:
    if mods == host.MOD_ALT or (mods == host.MOD_SHIFT and vk == host.VK_ESCAPE) or vk == host.VK_F12:
        for item in tool_shortcuts():
            if item.vk == vk and item.mods == mods:
                return (item.action, item.arg)
    return (0, 0)


@fieldwise_init
struct ToolLayout(Copyable, Movable, ImplicitlyCopyable):
    var sidebar: Bool
    var panel: Bool
    var last_side: Bool

    def remember(mut self, side: Bool, bottom: Bool):
        if side or bottom:
            self.sidebar = side
            self.panel = bottom

    def hide_side(self, side: Bool, bottom: Bool) -> Bool:
        return side and (not bottom or self.last_side)
