"""Keyboard profile integrity, conflicts and persistence."""

from src.ui.keymap import Keymap, allowed_key, chord, key_label
from src.ui.model import A_EXTEND_SELECTION, A_SHRINK_SELECTION, A_RUN, A_SPLIT_RIGHT


def check(value: Bool, msg: String) raises:
    if not value:
        raise Error(msg)


def main() raises:
    var k = Keymap()
    for i in range(len(k.items)):
        var b = k.items[i].copy()
        if b.key != 0:
            check(allowed_key(b.key), b.label + " invalid default")
            check(k.owner(b.key) == i, b.label + " duplicate")
            check(key_label(b.key).byte_length() > 0, b.label)
    check(k.display(A_RUN, 0, "") == "Shift+F10 / F5", "aliases")
    check(k.command(87, 2)[0] == A_EXTEND_SELECTION, "extend")
    check(k.command(87, 3)[0] == A_SHRINK_SELECTION, "shrink")
    var i = k.owner(chord(87, 2))
    var j = k.owner(chord(87, 3))
    check(not k.assign(i, chord(87, 3)), "no implicit overwrite")
    check(not k.assign(i, chord(65, 0)), "typing")
    check(not k.assign(i, chord(67, 2)), "copy")
    check(not k.assign(i, chord(115, 4)), "OS close")
    check(k.assign(i, chord(87, 3), True), "explicit overwrite")
    check(k.items[j].key == 0, "other cleared")
    check(k.assign(j, chord(87, 2)), "swap")
    check(k.assign(k.owner(116), 0), "remove F5")
    check(k.display(A_RUN, 0, "F5") == "Shift+F10", "remove only one alias")
    for n in range(len(k.items)):
        if k.items[n].action == A_SPLIT_RIGHT:
            check(k.assign(n, chord(56, 3)), "unbound command")
    var loaded = Keymap()
    check(loaded.restore(k.serialize()), "round trip")
    check(loaded.command(56, 3)[0] == A_SPLIT_RIGHT, "new binding")
    check(loaded.serialize() == k.serialize(), "same overrides")
    check(not loaded.restore("keymap-v1\n" + k.items[i].id() + "=116\n"), "duplicate")
    check(not loaded.restore("keymap-v1\nbad=9999\n"), "out of range")
    check(not loaded.restore("keymap-v1\nbad=abc\n"), "non-number")
    check(not loaded.restore("keymap-v1\nmissing=116\n"), "unknown command")
    var line = k.items[i].id() + "=0\n"
    check(not loaded.restore("keymap-v1\n" + line + line), "duplicate row")
    check(loaded.serialize() == k.serialize(), "failed read is atomic")
    check(loaded.restore("keymap-v1\n"), "defaults")
    check(loaded.command(87, 2)[0] == A_EXTEND_SELECTION, "reset")
    print("Keymap OK", len(k.items), "bindings")
