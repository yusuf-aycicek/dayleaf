"""Checks the Google Play graphics in docs/store/ for every language.

Usage (from the repository root, Pillow installed):

    python tools/store/check_store_graphics.py

Every language needs six phone screenshots of 1080x1920 and a feature
graphic of 1024x500, each a PNG under 8 MB without transparency. Exits with
1 and lists the problems when something is missing or wrong.
"""

import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
STORE = ROOT / 'docs' / 'store'
LANGS = ['en', 'tr', 'es', 'de', 'fr', 'pt', 'it', 'id']
SCREENS = ['1-today', '2-styles', '3-interests', '4-private', '5-screens', '6-surprise']


def check(path, size, problems):
    if not path.exists():
        problems.append(f'{path.relative_to(ROOT)}: missing')
        return
    with Image.open(path) as im:
        if im.format != 'PNG':
            problems.append(f'{path.relative_to(ROOT)}: {im.format}, not PNG')
        if im.size != size:
            problems.append(f'{path.relative_to(ROOT)}: {im.size[0]}x{im.size[1]}, want {size[0]}x{size[1]}')
        if im.mode not in ('RGB', 'L'):
            problems.append(f'{path.relative_to(ROOT)}: mode {im.mode}, want RGB without alpha')
    if path.stat().st_size >= 8 * 1024 * 1024:
        problems.append(f'{path.relative_to(ROOT)}: 8 MB or more')


def main():
    problems = []
    count = 0
    for lang in LANGS:
        for name in SCREENS:
            check(STORE / 'screenshots' / lang / f'{name}.png', (1080, 1920), problems)
            count += 1
        check(STORE / f'feature-graphic-{lang}.png', (1024, 500), problems)
        count += 1
    for p in problems:
        print(p)
    print(f'{count} files checked, {len(problems)} problems')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
