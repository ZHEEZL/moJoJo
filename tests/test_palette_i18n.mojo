"""Unicode and bilingual Search Everywhere regression tests."""

from std.collections import List
from std.testing import assert_equal, assert_true
from src.core.util import fuzzy_match, project_initials, utf8_pop
from src.language.index import Symbol, SYM_FUNC
from src.language.palette import build_palette
from src.ui.i18n import russian_catalog
from src.ui.model import A_SAVE, A_UI_LANGUAGE, Tab


def main() raises:
    assert_equal(utf8_pop("яё🔥"), "яё")
    assert_equal(utf8_pop("яё"), "я")
    assert_equal(project_initials("Мой проект"), "МП")
    assert_equal(project_initials("проект"), "ПР")
    assert_equal(project_initials("moJoJo"), "MJ")
    assert_true(fuzzy_match("Сохранить файл", "СХРФ") > 0)
    assert_true(fuzzy_match("Ёж", "ёж") > 0)
    # UTF-8 bytes for 'р' (D1 80) must not be composed from other letters.
    assert_equal(fuzzy_match("с一", "р"), 0)
    assert_equal(fuzzy_match("абв", "б"), fuzzy_match("abc", "b"))
    assert_equal(fuzzy_match("абв", "ав"), fuzzy_match("abc", "ac"))
    var tabs = List[Tab]()
    var files = List[String]()
    var symbols = List[Symbol]()
    var ru = russian_catalog()
    assert_equal(ru.get("Settings", ""), "Настройки")
    assert_equal(ru.get("Open File", ""), "Открыть файл")
    assert_equal(ru.get("Created ", ""), "Создан файл ")
    assert_equal(ru.get("Could not write:\n", ""), "Не удалось записать:\n")
    assert_equal(ru.get("untranslated", "untranslated"), "untranslated")
    var en_save = build_palette("СОХРАНИТЬ ФАЙЛ", tabs, files, symbols, True, False, 14, 3)
    assert_equal(en_save[0].action, A_SAVE)
    assert_equal(en_save[0].title, "Save File")
    var ru_save = build_palette("save file", tabs, files, symbols, True, False, 14, 3, True, ru)
    assert_equal(ru_save[0].action, A_SAVE)
    assert_equal(ru_save[0].title, "Сохранить файл")
    assert_equal(ru_save[0].shortcut, "Ctrl+S")
    var to_ru = build_palette("язык", tabs, files, symbols, False, False, 14, 3, False, ru)
    assert_equal(to_ru[0].action, A_UI_LANGUAGE)
    assert_equal(to_ru[0].arg, 1)
    var to_en = build_palette("language", tabs, files, symbols, False, False, 14, 3, True, ru)
    assert_equal(to_en[0].action, A_UI_LANGUAGE)
    assert_equal(to_en[0].arg, 0)

    # Names that coincide with translation keys still belong to the user.
    tabs.append(Tab("File", "File", "", False, 1, 1, 0, 0, False, 0, 0))
    files.append("Run")
    symbols.append(Symbol("Search", SYM_FUNC, "код.mojo", 1, "", "", 0))
    var fs = build_palette("", tabs, files, symbols, True, False, 14, 1, True, ru)
    assert_equal(fs[0].title, "File")
    assert_equal(fs[0].subtitle, ru.get("Open tab", "Open tab"))
    assert_equal(fs[1].title, "Run")
    assert_equal(fs[1].path, "Run")
    var syms = build_palette("search", tabs, files, symbols, True, False, 14, 2, True, ru)
    assert_equal(syms[0].title, "Search")
    assert_equal(syms[0].path, "код.mojo")
    print("Unicode search, project initials and bilingual palette passed")
