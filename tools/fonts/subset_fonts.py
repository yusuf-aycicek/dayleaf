"""Builds the bundled fonts in assets/fonts from the originals in tools/fonts/src.

Each font is cut down to the characters the app can show:
  * fixed Unicode ranges (Latin for the 8 app languages, punctuation,
    arrows and math symbols the content may use, Greek letters);
  * plus every character found in the content, the style book and the
    UI strings, so a new character never goes missing silently.
Gentium Book Plus is the fallback for pronunciations, so it also keeps the
IPA blocks.

Variable fonts keep their "wght" axis (the app sets weights 400-800 through
it); every other axis (opsz, wdth, SOFT, WONK) is pinned to its default,
which is what the app renders today because it never sets those axes.

Usage:  python tools/fonts/subset_fonts.py          (rewrites assets/fonts)
        python tools/fonts/subset_fonts.py --check  (exit 1 if out of date)
"""

import glob
import io
import json
import os
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, 'tools', 'fonts', 'src')
OUT = os.path.join(ROOT, 'assets', 'fonts')

RANGES = [
    (0x0020, 0x007E),  # ASCII
    (0x00A0, 0x017F),  # Latin-1 Supplement, Latin Extended-A
    (0x0218, 0x021B),  # S/T with comma below
    (0x0300, 0x0308),  # common combining accents
    (0x0391, 0x03C9),  # Greek letters
    (0x2010, 0x2027),  # dashes, quotes, bullets, ellipsis
    (0x2030, 0x203A),  # per mille, primes, angle quotes
    (0x20AC, 0x20AC),  # euro
    (0x2122, 0x2122),  # trademark
    (0x2190, 0x2193),  # arrows
    (0x2200, 0x2265),  # math operators used by formulas
]
IPA_RANGES = [(0x0250, 0x02FF), (0x1D00, 0x1DBF)]

FALLBACK = 'GentiumBookPlus-Regular.ttf'


def scanned_text():
    """Every character of content, recipes and UI strings."""
    chars = set()
    paths = glob.glob(os.path.join(ROOT, 'assets', 'content', '*.json'))
    paths.append(os.path.join(ROOT, 'assets', 'styles', 'recipes.json'))
    for path in paths:
        with open(path, encoding='utf-8') as f:
            chars.update(f.read())
    for path in glob.glob(os.path.join(ROOT, 'lib', 'l10n', '*.arb')):
        with open(path, encoding='utf-8') as f:
            for key, value in json.load(f).items():
                if not key.startswith('@') and isinstance(value, str):
                    chars.update(value)
    return {ord(c) for c in chars if ord(c) >= 0x20}


def unicodes(fallback):
    codes = set()
    for lo, hi in RANGES + (IPA_RANGES if fallback else []):
        codes.update(range(lo, hi + 1))
    codes.update(scanned_text())
    return codes


def build(name):
    font = TTFont(os.path.join(SRC, name))
    options = subset.Options()
    options.layout_features = subset.Options().layout_features + ['tnum', 'lnum', 'case']
    options.name_IDs = ['*']
    options.name_languages = ['*']
    options.notdef_outline = True
    options.glyph_names = False
    options.hinting = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=unicodes(name == FALLBACK))
    subsetter.subset(font)
    if 'fvar' in font:
        pins = {a.axisTag: a.defaultValue for a in font['fvar'].axes if a.axisTag != 'wght'}
        if pins:
            font = instancer.instantiateVariableFont(font, pins)
    buf = io.BytesIO()
    font.recalcTimestamp = False  # same input, same bytes (for --check)
    font.save(buf)
    return buf.getvalue()


def main():
    check = '--check' in sys.argv
    stale = []
    total_in = total_out = 0
    for path in sorted(glob.glob(os.path.join(SRC, '*.ttf'))):
        name = os.path.basename(path)
        data = build(name)
        out = os.path.join(OUT, name)
        total_in += os.path.getsize(path)
        total_out += len(data)
        if check:
            if not os.path.exists(out) or open(out, 'rb').read() != data:
                stale.append(name)
            continue
        with open(out, 'wb') as f:
            f.write(data)
        print(f'{name}: {os.path.getsize(path) // 1024} KB -> {len(data) // 1024} KB')
    print(f'total: {total_in // 1024} KB -> {total_out // 1024} KB')
    if stale:
        print('out of date: ' + ', '.join(stale))
        sys.exit(1)


if __name__ == '__main__':
    main()
