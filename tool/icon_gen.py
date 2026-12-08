"""Media Tool app icon generator: a fanned stack of media cards on a dark radial
background, in the Royal palette.

Every output is drawn from the shapes at its own final size (supersampled,
then Lanczos-downscaled), so small sizes stay sharp instead of being averaged
down from one 1024 px image.

Usage:
  python3 tool/icon_gen.py sources assets/icon   # the 1024 px sources + splash images
  python3 tool/icon_gen.py platforms .           # overwrite every generated platform icon

Full sequence after a change: `sources`, then `dart run flutter_launcher_icons` and
`dart run flutter_native_splash:create`, then `platforms`. Needs Pillow and numpy.
"""

import math
import os
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

BLUE = (0x25, 0x63, 0xEB)
INDIGO = (0x5B, 0x4C, 0xEC)
PURPLE = (0x7C, 0x3A, 0xED)
WHITE = (0xFF, 0xFF, 0xFF)
BG_IN = np.array([0x22, 0x20, 0x58], dtype=float)
BG_OUT = np.array([0x0B, 0x0A, 0x16], dtype=float)

GAP = 5  # background gap around each card, in card units
# (centre x, centre y, width, height, degrees clockwise, colour, mark), in a 200-unit square.
CARDS = [
    (66, 92, 54, 68, -20, BLUE, 'play'),
    (134, 92, 54, 68, 20, PURPLE, 'note'),
    (100, 80, 54, 68, 0, INDIGO, 'photo'),
    (100, 126, 66, 58, 0, WHITE, 'download'),
]
MARK_AT = {'play': (-8, -12), 'note': (8, -12), 'photo': (0, -16), 'download': (0, 0)}
# The stack's visual centre in card units (its bounding box is a little above 100).
CENTRE_Y = 101

FULL_ZOOM = 1.08  # stack width ~73% of a full-bleed icon
SAFE_ZOOM = 0.75  # Android adaptive / Android 12 splash: inside the 66% safe circle

def background(size):
    """radial-gradient(circle at 30% 20%, #222058, #0B0A16 70%)."""
    ys, xs = (np.mgrid[0:size, 0:size].astype(float) + 0.5) / size
    far = math.hypot(1 - 0.3, 1 - 0.2)
    t = np.clip(np.hypot(xs - 0.3, ys - 0.2) / (0.7 * far), 0, 1)[..., None]
    rgb = np.clip(np.round(BG_IN * (1 - t) + BG_OUT * t), 0, 255).astype(np.uint8)
    return Image.fromarray(np.dstack([rgb, np.full((size, size), 255, np.uint8)]), 'RGBA')

def _mark(d, kind, cx, cy, u, color):
    def p(x, y):
        return (cx + x * u, cy + y * u)

    def poly(pts, w, closed=False):
        xy = [p(*q) for q in pts]
        if closed:
            d.polygon(xy, fill=color)
        for a, b in zip(xy, xy[1:] + (xy[:1] if closed else [])):
            d.line([a, b], fill=color, width=max(1, round(w * u)))
        for x, y in xy:
            r = w * u / 2
            d.ellipse([x - r, y - r, x + r, y + r], fill=color)

    def dot(x, y, r):
        x, y = p(x, y)
        d.ellipse([x - r * u, y - r * u, x + r * u, y + r * u], fill=color)

    match kind:
        case 'play':
            poly([(-6, -9), (9, 0), (-6, 9)], 5, closed=True)
        case 'note':
            poly([(4, 8), (4, -11), (12, -7)], 5)
            dot(-1, 8, 6)
        case 'photo':
            poly([(-11, 8), (-3, -3), (3, 4), (7, 0), (12, 8)], 4, closed=True)
            dot(6, -9, 4)
        case 'download':
            poly([(0, -13), (0, 9)], 8)
            poly([(-10, 0), (0, 10), (10, 0)], 8)

def _card(n, u, ox, oy, card, mono, grow):
    cx, cy, w, h, deg, color, mark = card
    px, py = ox + cx * u, oy + cy * u
    im = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    hw, hh = (w / 2 + grow) * u, (h / 2 + grow) * u
    fill = (0, 0, 0, 255) if mono or grow else color + (255,)
    ImageDraw.Draw(im).rounded_rectangle([px - hw, py - hh, px + hw, py + hh], radius=(12 + grow) * u, fill=fill)
    if deg:
        im = im.rotate(-deg, resample=Image.BICUBIC, center=(px, py))
    if not grow:
        ink = (0, 0, 0, 0) if mono else (INDIGO if color == WHITE else WHITE) + (255,)
        mx, my = MARK_AT[mark]
        r = math.radians(deg)  # marks stay upright on tilted cards
        rx, ry = mx * math.cos(r) - my * math.sin(r), mx * math.sin(r) + my * math.cos(r)
        _mark(ImageDraw.Draw(im), mark, px + rx * u, py + ry * u, u, ink)
    return im

def stack(size, zoom, mono=False, box=None):
    """The card stack on a transparent `size` canvas, centred in `box` (x, y, side)."""
    x0, y0, side = box or (0, 0, size)
    ss = max(4, min(16, 4096 // size))
    n = size * ss
    u = side * ss / 200 * zoom
    ox = x0 * ss + side * ss / 2 - 100 * u
    oy = y0 * ss + side * ss / 2 - CENTRE_Y * u
    acc = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    for card in CARDS:
        gap = _card(n, u, ox, oy, card, mono, GAP).getchannel('A')
        acc.putalpha(ImageChops.subtract(acc.getchannel('A'), gap))
        acc.alpha_composite(_card(n, u, ox, oy, card, mono, 0))
    return acc.resize((size, size), Image.LANCZOS)

def _rounded_mask(size, box, radius):
    ss = max(4, min(16, 4096 // size))
    m = Image.new('L', (size * ss, size * ss), 0)
    x, y, side = box
    ImageDraw.Draw(m).rounded_rectangle([x * ss, y * ss, (x + side) * ss, (y + side) * ss], radius=radius * ss, fill=255)
    return m.resize((size, size), Image.LANCZOS)

# ---- variants, each drawn at its final size ----

def full(size):
    """Full-bleed square (iOS, Android legacy, Windows): the OS rounds it."""
    im = background(size)
    im.alpha_composite(stack(size, FULL_ZOOM))
    return im

def adaptive_background(size):
    return background(size)

def adaptive_foreground(size):
    return stack(size, SAFE_ZOOM)

def adaptive_monochrome(size):
    return stack(size, SAFE_ZOOM, mono=True)

def macos(size):
    """Apple's grid: an 824/1024 rounded tile with a soft shadow."""
    k = size / 1024
    side, x, r = round(824 * k), round(100 * k), 185 * k
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    if size >= 64:
        shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        shadow.paste((0, 0, 0, 110), (0, 0), _rounded_mask(size, (x, x + round(12 * k), side), r))
        im.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(14 * k)))
    tile = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    tile.paste(background(side), (x, x))
    tile.alpha_composite(stack(size, FULL_ZOOM, box=(x, x, side)))
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(tile, (0, 0), _rounded_mask(size, (x, x, side), r))
    im.alpha_composite(out)
    return im

def splash(size=768):
    """Pre-Android 12 and iOS splash: a rounded tile on the splash colour."""
    side = round(size * 682 / 768)
    x = (size - side) // 2
    tile = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    tile.paste(background(side), (x, x))
    tile.alpha_composite(stack(size, FULL_ZOOM, box=(x, x, side)))
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(tile, (0, 0), _rounded_mask(size, (x, x, side), side * 0.225))
    return out

def splash_android12(size=1152):
    """Android 12+ splash: the system shows the centre 2/3 as a circle."""
    inner = size * 2 // 3
    x = (size - inner) // 2
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    im.paste(background(inner), (x, x))
    im.alpha_composite(stack(size, SAFE_ZOOM))
    ss = 4
    circle = Image.new('L', (size * ss, size * ss), 0)
    ImageDraw.Draw(circle).ellipse([x * ss, x * ss, (x + inner) * ss, (x + inner) * ss], fill=255)
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(im, (0, 0), circle.resize((size, size), Image.LANCZOS))
    return out

def sources(out):
    full(1024).convert('RGB').save(f'{out}/app_icon.png')
    adaptive_background(1024).convert('RGB').save(f'{out}/app_icon_background.png')
    adaptive_foreground(1024).save(f'{out}/app_icon_foreground.png')
    adaptive_monochrome(1024).save(f'{out}/app_icon_monochrome.png')
    macos(1024).save(f'{out}/app_icon_macos.png')
    splash().save(f'{out}/splash.png')
    splash_android12().save(f'{out}/splash_android12.png')

def platforms(root):
    """Redraw every icon flutter_launcher_icons generated, at its own size."""
    done = 0
    res = f'{root}/android/app/src/main/res'
    for folder in sorted(os.listdir(res)):
        for name, draw, rgb in [
            ('ic_launcher.png', full, True),
            ('ic_launcher_background.png', adaptive_background, True),
            ('ic_launcher_foreground.png', adaptive_foreground, False),
            ('ic_launcher_monochrome.png', adaptive_monochrome, False),
        ]:
            path = f'{res}/{folder}/{name}'
            if os.path.exists(path):
                size = Image.open(path).size[0]
                im = draw(size)
                (im.convert('RGB') if rgb else im).save(path)
                done += 1
    for folder, draw, rgb in [
        (f'{root}/ios/Runner/Assets.xcassets/AppIcon.appiconset', full, True),
        (f'{root}/macos/Runner/Assets.xcassets/AppIcon.appiconset', macos, False),
    ]:
        for name in sorted(os.listdir(folder)):
            if name.endswith('.png'):
                path = f'{folder}/{name}'
                size = Image.open(path).size[0]
                im = draw(size)
                (im.convert('RGB') if rgb else im).save(path)
                done += 1
    ico = f'{root}/windows/runner/resources/app_icon.ico'
    sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256]
    images = [full(s) for s in sizes]
    images[-1].save(ico, sizes=[(s, s) for s in sizes], append_images=images[:-1])
    done += 1
    print(f'redrew {done} files')

if __name__ == '__main__':
    {'sources': sources, 'platforms': platforms}[sys.argv[1]](sys.argv[2])
