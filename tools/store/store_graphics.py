"""Builds the Google Play graphics in docs/store/ from app screenshots.

Usage (from the repository root, Pillow installed):

    python tools/store/store_graphics.py <screens-dir>

<screens-dir> holds one folder per language (en, tr, es, de, fr, pt, it, id) with emulator screenshots
(1080x2400): welcome.png, interests.png, styles.png, today.png, home.png and
lock.png, each with that language's app and wallpaper. Take them with SystemUI
demo mode on (clock 12:00, full battery and signal, no notification icons).
The wallpapers come from docs/store/wallpapers/<language>/, rendered by
`flutter test --tags golden --update-goldens`.

The phone screenshots are 1080x1920 (9:16): Google Play allows a long side
of at most twice the short side. Every phone is shown whole (asserted); only
the decorative circles run off the edge. The look follows the app theme: cream
paper with a print grain, ink borders, pink hard shadows, Bricolage
Grotesque and JetBrains Mono.
"""

import random
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FONTS = ROOT / 'tools' / 'fonts' / 'src'  # full fonts (assets/fonts are subset)
WALLPAPERS = ROOT / 'docs' / 'store' / 'wallpapers'
OUT = ROOT / 'docs' / 'store'

PAPER = (242, 237, 228)
INK = (26, 26, 26)
INK_SOFT = (87, 83, 74)
PINK = (255, 92, 138)
BLUE = (61, 125, 216)
YELLOW = (255, 210, 63)

# Store screenshot size (9:16) and the margin phones keep from the bottom.
W, H = 1080, 1920
BOTTOM = 56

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
    'es': {
        'slogan': 'Una hoja nueva en tu pantalla cada día.',
        'today': ('Una palabra nueva cada día', 'Con su significado y un ejemplo, a tu nivel.'),
        'styles': ('50 estilos distintos', 'En 10 familias. Elige uno o déjate sorprender.'),
        'interests': ('20 intereses', 'Idiomas, software, cultura e ideas.'),
        'welcome': ('Sin internet, sin rastreo', 'Sin anuncios ni cuenta. Todo se queda en tu teléfono.'),
        'screens': ('Pantalla de bloqueo y de inicio', 'El texto no tapa el reloj ni los iconos.'),
        'surprise': ('Una sorpresa cada día', 'Cada mañana un estilo distinto de tus familias favoritas.'),
        'tagline': '50 ESTILOS · 20 INTERESES · SIN CONEXIÓN',
    },
    'de': {
        'slogan': 'Jeden Tag ein neues Blatt auf deinem Bildschirm.',
        'today': ('Jeden Tag ein neues Wort', 'Mit Bedeutung und Beispielsatz, passend zu deinem Niveau.'),
        'styles': ('50 verschiedene Stile', 'In 10 Familien. Wähle einen oder lass dich überraschen.'),
        'interests': ('20 Interessen', 'Sprachen, Software, Wissen und Ideen.'),
        'welcome': ('Kein Internet, kein Tracking', 'Keine Werbung, kein Konto. Alles bleibt auf deinem Handy.'),
        'screens': ('Sperr- und Startbildschirm', 'Der Text verdeckt weder Uhr noch Symbole.'),
        'surprise': ('Jeden Tag eine Überraschung', 'Jeden Morgen ein anderer Stil aus deinen Lieblingsfamilien.'),
        'tagline': '50 STILE · 20 INTERESSEN · OFFLINE',
    },
    'fr': {
        'slogan': 'Une nouvelle feuille sur votre écran chaque jour.',
        'today': ('Un nouveau mot chaque jour', 'Avec sa définition et un exemple, à votre niveau.'),
        'styles': ('50 styles différents', 'En 10 familles. Choisissez-en un ou laissez-vous surprendre.'),
        'interests': ("20 centres d'intérêt", 'Langues, logiciel, culture et idées.'),
        'welcome': ('Ni internet, ni pistage', 'Ni pub, ni compte. Tout reste sur votre téléphone.'),
        'screens': ("Écran de verrouillage et d'accueil", "Le texte évite l'horloge et les icônes."),
        'surprise': ('Une surprise chaque jour', 'Chaque matin, un style différent parmi vos familles préférées.'),
        'tagline': '50 STYLES · 20 THÈMES · HORS LIGNE',
    },
    'pt': {
        'slogan': 'Uma folha nova na sua tela todo dia.',
        'today': ('Uma palavra nova por dia', 'Com significado e exemplo, no seu nível.'),
        'styles': ('50 estilos diferentes', 'Em 10 famílias. Escolha um ou deixe surpreender.'),
        'interests': ('20 interesses', 'Idiomas, software, conhecimento e ideias.'),
        'welcome': ('Sem internet, sem rastreamento', 'Sem anúncios, sem conta. Tudo fica no seu celular.'),
        'screens': ('Tela de bloqueio e tela inicial', 'O texto não cobre o relógio nem os ícones.'),
        'surprise': ('Uma surpresa todo dia', 'A cada manhã um estilo diferente das famílias que você gosta.'),
        'tagline': '50 ESTILOS · 20 INTERESSES · OFFLINE',
    },
    'it': {
        'slogan': 'Un foglio nuovo sul tuo schermo ogni giorno.',
        'today': ('Una parola nuova ogni giorno', 'Con significato ed esempio, al tuo livello.'),
        'styles': ('50 stili diversi', 'In 10 famiglie. Scegline uno o lasciati sorprendere.'),
        'interests': ('20 interessi', 'Lingue, software, cultura e idee.'),
        'welcome': ('Niente internet, niente tracciamento', 'Niente pubblicità né account. Tutto resta sul telefono.'),
        'screens': ('Schermata di blocco e home', "Il testo non copre l'orologio né le icone."),
        'surprise': ('Una sorpresa ogni giorno', 'Ogni mattina uno stile diverso dalle tue famiglie preferite.'),
        'tagline': '50 STILI · 20 INTERESSI · OFFLINE',
    },
    'id': {
        'slogan': 'Lembar baru di layarmu setiap hari.',
        'today': ('Kata baru setiap hari', 'Lengkap dengan arti dan contoh, sesuai tingkatmu.'),
        'styles': ('50 gaya berbeda', 'Dalam 10 kelompok. Pilih satu atau biarkan jadi kejutan.'),
        'interests': ('20 minat', 'Bahasa, perangkat lunak, pengetahuan, dan gagasan.'),
        'welcome': ('Tanpa internet, tanpa pelacakan', 'Tanpa iklan, tanpa akun. Semua tetap di ponselmu.'),
        'screens': ('Layar kunci dan layar utama', 'Teks tidak menutupi jam dan ikon.'),
        'surprise': ('Kejutan setiap hari', 'Setiap pagi gaya berbeda dari kelompok yang kamu suka.'),
        'tagline': '50 GAYA · 20 MINAT · OFFLINE',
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


def rotated(img, angle):
    return img.rotate(angle, resample=Image.BICUBIC, expand=True) if angle else img


def place(canvas, img, xy, whole=True):
    """Pastes img. With whole (screenshots) it must lie wholly on the canvas;
    the feature graphic lets its phones run off the edge on purpose."""
    x, y = xy
    assert not whole or x >= 0 and y >= 0 and x + img.width <= canvas.width and y + img.height <= canvas.height,         f'phone at {(x, y, img.width, img.height)} runs off {canvas.size}'
    canvas.paste(img, xy, img)


def phone_for_height(shot, height, radius, border, shadow, angle=0, max_width=W):
    """The largest framed phone whose rotated bounds fit in max_width x height."""
    shot = Image.open(shot)
    width = min(round(height * shot.width / shot.height), max_width)
    while True:
        p = rotated(phone(shot, width, radius, border, shadow), angle)
        if p.height <= height and p.width <= max_width:
            return p
        width -= 4


def header(im, lang, key, width):
    title, sub = TEXT[lang][key]
    d = ImageDraw.Draw(im)
    d.text((72, 96), 'DAYLEAF', font=mono(30, 700), fill=INK)
    f = sans(88)
    y = misprint(im, (72, 176), wrap(d, title, f, 800), f, 96, 5)
    fs = sans(38, 450)
    sub_lines = wrap(d, sub, fs, width - 144)
    for i, line in enumerate(sub_lines):
        d.text((72, y + 18 + i * 50), line, font=fs, fill=INK_SOFT)
    return y + 18 + 50 * len(sub_lines)


def canvas():
    return circles(paper(W, H), W + 130, -50, 210)


def screen_promo(lang, key, shot):
    im = canvas()
    top = header(im, lang, key, W) + 48
    p = phone_for_height(shot, H - BOTTOM - top, 44, 8, 16)
    place(im, p, ((W - p.width) // 2 + 4, top))
    return im


def pair_promo(lang, key, shots):
    im = canvas()
    top = header(im, lang, key, W) + 56
    room = H - BOTTOM - top
    # Side by side, each whole: the lock screen clock must stay visible.
    half = (W - 48) // 2
    a = phone_for_height(shots[0], room - 30, 34, 7, 14, 3, half)
    b = phone_for_height(shots[1], room - 30, 34, 7, 14, -3, half)
    gap = (W - a.width - b.width) // 3
    y = top + (room - max(a.height + 30, b.height)) // 2
    place(im, a, (gap, y + 30))
    place(im, b, (W - gap - b.width, y))
    return im


def fan_promo(lang, key, wallpapers):
    """Wallpapers side by side; when they do not fit, they overlap evenly."""
    im = canvas()
    top = header(im, lang, key, W) + 56
    room = H - BOTTOM - top
    # A light overlap: each phone at most 40% of the width.
    phones = [(phone_for_height(WALLPAPERS / lang / f'{name}.png', room - drop, 28, 7, 12, angle,
                                round(W * 0.4)), drop)
              for name, angle, drop in wallpapers]
    free = W - sum(p.width for p, _ in phones)
    gap = free / (len(phones) + 1) if free >= 0 else free / (len(phones) - 1)
    x = max(gap, 0)
    y = top + (room - max(p.height + drop for p, drop in phones)) // 2
    for p, drop in phones:
        place(im, p, (round(x), y + drop))
        x += p.width + gap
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
    tagline = {'en': '50 STYLES · 20 INTERESTS · OFFLINE',
               'tr': '50 STİL · 20 İLGİ ALANI · ÇEVRİMDIŞI'}.get(lang) or TEXT[lang]['tagline']
    d.text((60, 400), tagline, font=mono(17, 700), fill=INK_SOFT)
    for name, angle, x, y in [('riso_pink_blue', 8, 530, 80), ('terminal_amber', -2, 680, 46),
                              ('calendar_classic', -9, 830, 86)]:
        p = rotated(phone(Image.open(WALLPAPERS / lang / f'{name}.png'), 160, 18, 4, 7), angle)
        place(im, p, (x, y), whole=False)
    return im


def main(screens):
    screens = Path(screens)
    for lang in TEXT:
        out = OUT / 'screenshots' / lang
        out.mkdir(parents=True, exist_ok=True)
        src = screens / lang
        items = [
            ('1-today', screen_promo(lang, 'today', src / 'today.png')),
            ('2-styles', screen_promo(lang, 'styles', src / 'styles.png')),
            ('3-interests', screen_promo(lang, 'interests', src / 'interests.png')),
            ('4-private', screen_promo(lang, 'welcome', src / 'welcome.png')),
            ('5-screens', pair_promo(lang, 'screens', [src / 'lock.png', src / 'home.png'])),
            ('6-surprise', fan_promo(lang, 'surprise', [
                ('bauhaus_classic', 6, 90), ('notebook_lined', -1, 0), ('waves_sunset', -7, 100)])),
        ]
        for name, img in items:
            assert img.size == (W, H), name
            path = out / f'{name}.png'
            img.convert('RGB').save(path, optimize=True)
            assert path.stat().st_size < 8 * 1024 * 1024, f'{path} is 8 MB or more'
        feature(lang).convert('RGB').save(OUT / f'feature-graphic-{lang}.png', optimize=True)
    print('done')


if __name__ == '__main__':
    main(sys.argv[1])
