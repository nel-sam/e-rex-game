#!/usr/bin/env python3
"""Cut the supplied fonts down to the characters the app can display.

Run after changing any text:  .venv/bin/python tools/subset_fonts.py
Exits with an error if a displayed character is missing from a font.

Characters come from the data files, the ARB files and Dart string literals,
plus all kana, basic Latin and common Japanese punctuation.
"""
import json
import re
import sys
from pathlib import Path

from fontTools.subset import Options, Subsetter
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphComponent

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "handoff/assets/fonts"
OUTPUT = ROOT / "assets/fonts"
FONTS = ["MochiyPopOne-Regular.ttf", "ZenMaruGothic-Bold.ttf"]

# Wanted in every build, but allowed to be absent from a font.
BASE = {chr(c) for r in ((0x20, 0x7F), (0x3041, 0x3097), (0x3099, 0x3100)) for c in range(*r)}
BASE |= set("　、。・「」『』（）！？：…ー〜／％０１２３４５６７８９")

# Accented letters the fonts lack, built from their own letter and accent.
COMPOSED = {"ō": ("o", "¯"), "ū": ("u", "¯")}


def strings_in(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, list):
        for item in value:
            yield from strings_in(item)
    elif isinstance(value, dict):
        for item in value.values():
            yield from strings_in(item)


def displayed_characters():
    text = []
    for path in [*ROOT.glob("assets/data/*.json"), *ROOT.glob("lib/l10n/*.arb")]:
        text += strings_in(json.loads(path.read_text("utf-8")))
    for path in ROOT.glob("lib/**/*.dart"):
        if path.name.startswith("app_localizations"):
            continue
        code = re.sub(r"^\s*//.*$", "", path.read_text("utf-8"), flags=re.M)
        for match in re.finditer(r"'(?:[^'\\\n]|\\.)*'|\"(?:[^\"\\\n]|\\.)*\"", code):
            text.append(match.group())
    # ｜ and 《》 only mark furigana readings in the text files; never shown.
    return {c for c in "".join(text) if c.isprintable() and c not in "｜《》"}


def add_composed(font):
    """Add each letter in COMPOSED that the font does not have."""
    cmap = font.getBestCmap()
    glyf = font["glyf"]
    for char, (base_char, mark_char) in COMPOSED.items():
        if ord(char) in cmap or ord(base_char) not in cmap or ord(mark_char) not in cmap:
            continue
        base, mark = cmap[ord(base_char)], cmap[ord(mark_char)]
        base_box, mark_box = glyf[base], glyf[mark]
        gap = font["head"].unitsPerEm * 0.08
        dx = (base_box.xMin + base_box.xMax - mark_box.xMin - mark_box.xMax) / 2
        dy = base_box.yMax + gap - mark_box.yMin
        glyph = Glyph()
        glyph.numberOfContours = -1
        glyph.components = []
        for name, x, y in ((base, 0, 0), (mark, round(dx), round(dy))):
            part = GlyphComponent()
            part.glyphName, part.x, part.y, part.flags = name, x, y, 0x4
            glyph.components.append(part)
        name = "uni%04X" % ord(char)
        glyf[name] = glyph
        glyph.recalcBounds(glyf)
        font["hmtx"][name] = font["hmtx"][base]
        if "vmtx" in font:
            font["vmtx"][name] = font["vmtx"][base]
        for table in font["cmap"].tables:
            if table.isUnicode() and table.format != 14:
                table.cmap[ord(char)] = name


def main():
    needed = displayed_characters()
    OUTPUT.mkdir(parents=True, exist_ok=True)
    failed = False
    for name in FONTS:
        font = TTFont(SOURCE / name)
        add_composed(font)
        cmap = font.getBestCmap()
        missing = sorted(c for c in needed if ord(c) not in cmap)
        if missing:
            failed = True
            print(f"ERROR {name} has no glyph for: {' '.join(missing)}", file=sys.stderr)
            continue
        options = Options()
        options.hinting = False
        options.drop_tables += ["DSIG", "vhea", "vmtx", "BASE"]
        options.layout_features = ["kern", "palt", "ccmp", "mark"]
        options.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]
        subsetter = Subsetter(options)
        subsetter.populate(unicodes=[ord(c) for c in needed | BASE])
        subsetter.subset(font)
        font.save(OUTPUT / name)
        before, after = (p.stat().st_size / 1024 for p in (SOURCE / name, OUTPUT / name))
        print(f"{name}: {before:.0f} KB -> {after:.0f} KB, {len(font.getBestCmap())} characters")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
