"""Builds the Google Play graphics in docs/store/ from app screenshots.

Usage (from the repository root, Pillow installed):

    python tools/store/store_graphics.py <screens-dir>

<screens-dir> holds en/ and tr/ folders with emulator screenshots
(1080x2400): welcome.png, interests.png, styles.png, today.png, plus
home.png and lock.png in en/ (the launcher and lock screen look the same in
both languages). The wallpapers come from docs/store/wallpapers/<language>/,
rendered by `flutter test --tags golden --update-goldens`. The look follows the app theme: cream
paper with a print grain, ink borders, pink hard shadows, Bricolage
Grotesque and JetBrains Mono.
"""

import random
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FONTS = ROOT / 'assets' / 'fonts'
WALLPAPERS = ROOT / 'docs' / 'store' / 'wallpapers'
OUT = ROOT / 'docs' / 'store'

PAPER = (242, 237, 228)
INK = (26, 26, 26)
INK_SOFT = (87, 83, 74)
PINK = (255, 92, 138)
BLUE = (61, 125, 216)
YELLOW = (255, 210, 63)

TEXT = {
    'en': {
        'slogan': 'A new leaf on your screen every day.',
        'today': ('A new word every day', 'With its meaning and an example, at your level.'),
        'styles': ('50 different styles', 'In 10 families. Pick one or let it surprise you.'),
        'interests': ('20 interests', 'Languages, software, knowledge and ideas.'),
        'welcome': ('No internet, no tracking', 'No ads, no account. Everything stays on your phone.'),
        'screens': ('Lock screen and home screen', 'Text stays clear of the clock and the icons.'),
        'surprise': ('A surprise every day', 'A different style each morning, from the families you like.'),
    },
    'tr': {
        'slogan': 'Her gün ekranında yeni bir yaprak.',
        'today': ('Her gün yeni bir kelime', 'Seviyene uygun, anlamı ve örnek cümlesiyle.'),
        'styles': ('50 farklı stil', '10 ailede. Birini seç ya da sürprize bırak.'),
        'interests': ('20 ilgi alanı', 'Diller, yazılım, bilgi ve düşünce.'),
        'welcome': ('İnternet yok, takip yok', 'Reklam yok, hesap yok. Her şey telefonunda kalır.'),
        'screens': ('Kilit ekranı ve ana ekran', 'Yazı saatin ve simgelerin üstüne gelmez.'),
        'surprise': ('Her gün sürpriz', 'Sevdiğin ailelerden her sabah farklı bir stil.'),
    },
}


def sans(size, weight=800):
    f = ImageFont.truetype(str(FONTS / 'BricolageGrotesque-Variable.ttf'), size)
    # Axes: optical size, weight, width.
    f.set_variation_by_axes([96 if size >= 60 else 24, weight, 100])
    return f


def mono(size, weight=600):
    f = ImageFont.truetype(str(FONTS / 'JetBrainsMono-Variable.ttf'), size)
    f.set_variation_by_axes([weight])
    return f


def paper(w, h, seed=20261130):
    """Cream paper with the app's print grain and two overflowing circles."""
    im = Image.new('RGB', (w, h), PAPER)
    rnd = random.Random(seed)
    px = im.load()
    for _ in range(w * h // 7):
        x, y = rnd.randrange(w), rnd.randrange(h)
        r, g, b = px[x, y]
        px[x, y] = (int(r * 0.93), int(g * 0.93), int(b * 0.92))
    return im


def circles(im, cx, cy, r):
    layer = Image.new('RGB', im.size, (255, 255, 255))
    d = ImageDraw.Draw(layer)
    d.ellipse((cx - r * 1.05 - r, cy - r, cx - r * 0.05, cy + r), fill=PINK)
    pink = ImageChops.multiply(im, layer)
    layer2 = Image.new('RGB', im.size, (255, 255, 255))
    ImageDraw.Draw(layer2).ellipse(
        (cx - r * 0.35 - r * 0.9, cy + r * 0.35 - r * 0.9,
         cx - r * 0.35 + r * 0.9, cy + r * 0.35 + r * 0.9), fill=BLUE)
    return ImageChops.multiply(pink, layer2)


def wrap(draw, text, font, width):
    lines, line = [], ''
    for word in text.split():
        trial = (line + ' ' + word).strip()
        if draw.textlength(trial, font=font) <= width or not line:
            line = trial
        else:
            lines.append(line)
            line = word
    lines.append(line)
    return lines


def misprint(im, xy, lines, font, gap, offset):
    """Ink text with a pink copy shifted right and down."""
    d = ImageDraw.Draw(im)
    x, y = xy
    for i, line in enumerate(lines):
        d.text((x + offset, y + i * gap + offset), line, font=font, fill=PINK)
    for i, line in enumerate(lines):
        d.text((x, y + i * gap), line, font=font, fill=INK)
    return y + len(lines) * gap


def phone(shot, width, radius, border, shadow):
    """A screenshot in a phone frame: ink border, pink hard shadow."""
    h = round(shot.height * width / shot.width)
    shot = shot.convert('RGB').resize((width, h), Image.LANCZOS)
    total = (width + 2 * border + shadow, h + 2 * border + shadow)
    out = Image.new('RGBA', total, (0, 0, 0, 0))
    d = ImageDraw.Draw(out)
    outer = (0, 0, width + 2 * border - 1, h + 2 * border - 1)
    d.rounded_rectangle([shadow, shadow, outer[2] + shadow, outer[3] + shadow], radius + border, fill=PINK)
    d.rounded_rectangle(outer, radius + border, fill=INK)
    mask = Image.new('L', (width, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, width - 1, h - 1), radius, fill=255)
    out.paste(shot, (border, border), mask)
    return out


def place(canvas, img, xy, angle=0):
    if angle:
        img = img.rotate(angle, resample=Image.BICUBIC, expand=True)
    canvas.paste(img, xy, img)


def header(im, lang, key, width):
    title, sub = TEXT[lang][key]
    d = ImageDraw.Draw(im)
    d.text((80, 150), 'DAYLEAF', font=mono(34, 700), fill=INK)
    f = sans(104)
    y = misprint(im, (80, 300), wrap(d, title, f, 760), f, 112, 6)
    fs = sans(44, 450)
    for i, line in enumerate(wrap(d, sub, fs, width - 160)):
        d.text((80, y + 26 + i * 58), line, font=fs, fill=INK_SOFT)
    return y + 26 + 58 * len(wrap(d, sub, fs, width - 160))


def screen_promo(lang, key, shot):
    im = circles(paper(1080, 2400), 1080 + 150, -60, 250)
    top = header(im, lang, key, 1080)
    p = phone(Image.open(shot), 800, 56, 9, 18)
    place(im, p, ((1080 - p.width) // 2 + 6, max(top + 70, 760)))
    return im


def pair_promo(lang, key, shots):
    im = circles(paper(1080, 2400), 1080 + 150, -60, 250)
    top = header(im, lang, key, 1080)
    a = phone(Image.open(shots[0]), 560, 40, 8, 16)
    b = phone(Image.open(shots[1]), 560, 40, 8, 16)
    y = max(top + 120, 820)
    place(im, a, (-30, y + 40), 5)
    place(im, b, (480, y - 10), -4)
    return im


def fan_promo(lang, key, wallpapers):
    im = circles(paper(1080, 2400), 1080 + 150, -60, 250)
    top = header(im, lang, key, 1080)
    y = max(top + 140, 860)
    for i, (name, angle, x, dy) in enumerate(wallpapers):
        p = phone(Image.open(WALLPAPERS / lang / f'{name}.png'), 360, 32, 8, 14)
        place(im, p, (x, y + dy), angle)
    return im


def feature(lang):
    w, h = 1024, 500
    im = circles(paper(w, h, 7), w + 40, -40, 220)
    d = ImageDraw.Draw(im)
    f = sans(118)
    misprint(im, (56, 120), ['Dayleaf'], f, 120, 5)
    fs = sans(34, 500)
    for i, line in enumerate(wrap(d, TEXT[lang]['slogan'], fs, 430)):
        d.text((60, 268 + i * 44), line, font=fs, fill=INK)
    d.text((60, 400), '50 STYLES · 20 INTERESTS · OFFLINE' if lang == 'en'
           else '50 STİL · 20 İLGİ ALANI · ÇEVRİMDIŞI', font=mono(17, 700), fill=INK_SOFT)
    for name, angle, x, y in [('riso_pink_blue', 8, 530, 80), ('terminal_amber', -2, 680, 46),
                              ('calendar_classic', -9, 830, 86)]:
        p = phone(Image.open(WALLPAPERS / lang / f'{name}.png'), 160, 18, 4, 7)
        place(im, p, (x, y), angle)
    return im


def main(screens):
    screens = Path(screens)
    for lang in ['en', 'tr']:
        out = OUT / 'screenshots' / lang
        out.mkdir(parents=True, exist_ok=True)
        src = screens / lang
        items = [
            ('1-today', screen_promo(lang, 'today', src / 'today.png')),
            ('2-styles', screen_promo(lang, 'styles', src / 'styles.png')),
            ('3-interests', screen_promo(lang, 'interests', src / 'interests.png')),
            ('4-private', screen_promo(lang, 'welcome', src / 'welcome.png')),
            ('5-screens', pair_promo(lang, 'screens', [screens / 'en' / 'lock.png', screens / 'en' / 'home.png'])),
            ('6-surprise', fan_promo(lang, 'surprise', [
                ('bauhaus_classic', 7, 40, 140), ('notebook_lined', -1, 350, 40), ('waves_sunset', -8, 650, 150)])),
        ]
        for name, img in items:
            assert img.size == (1080, 2400), name
            img.convert('RGB').save(out / f'{name}.png', optimize=True)
        feature(lang).convert('RGB').save(OUT / f'feature-graphic-{lang}.png', optimize=True)
    print('done')


if __name__ == '__main__':
    main(sys.argv[1])
