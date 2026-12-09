#!/usr/bin/env python3
"""Generator ikon ilustrasi Sholatyuknak (gaya kartun lembut untuk anak).

Menghasilkan PNG 256x256 transparan di assets/icons/.
Objek digambar tanpa latar; latar tile dibuat oleh Flutter.
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

S = 512          # kanvas kerja
OUT = Path(__file__).resolve().parent.parent / 'assets/icons'
OUT.mkdir(parents=True, exist_ok=True)

# Palet
CREAM = (255, 250, 240, 255)
OUTLINE = (58, 88, 78, 255)
MINT = (126, 219, 190, 255)
MINT_D = (74, 190, 156, 255)
GREEN_D = (46, 140, 110, 255)
SUN = (255, 214, 92, 255)
SUN_D = (247, 176, 40, 255)
PEACH = (255, 186, 122, 255)
ROSE = (255, 158, 178, 255)
SKY = (133, 200, 245, 255)
LILAC = (178, 160, 236, 255)
MOON = (255, 226, 128, 255)
WHITE = (255, 255, 255, 255)
INK = (58, 88, 78, 255)


def canvas():
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def face(d, cx, cy, s=1.0, color=INK):
    """Dua mata + senyum."""
    r = 9 * s
    d.ellipse([cx - 30 * s - r, cy - r, cx - 30 * s + r, cy + r], fill=color)
    d.ellipse([cx + 30 * s - r, cy - r, cx + 30 * s + r, cy + r], fill=color)
    d.arc([cx - 26 * s, cy - 12 * s, cx + 26 * s, cy + 30 * s],
          20, 160, fill=color, width=int(7 * s))


def star(d, cx, cy, r, fill, outline=None, w=8):
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.46
        pts.append((cx + rr * math.cos(ang), cy + rr * math.sin(ang)))
    d.polygon(pts, fill=fill, outline=outline, width=w)


def sun(d, cx, cy, r, rays=True, color=SUN, ray_color=SUN_D):
    if rays:
        for i in range(10):
            a = i * (2 * math.pi / 10)
            x1, y1 = cx + math.cos(a) * (r + 16), cy + math.sin(a) * (r + 16)
            x2, y2 = cx + math.cos(a) * (r + 52), cy + math.sin(a) * (r + 52)
            d.line([x1, y1, x2, y2], fill=ray_color, width=22)
            d.ellipse([x2 - 11, y2 - 11, x2 + 11, y2 + 11], fill=ray_color)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color, outline=SUN_D, width=7)


def crescent(d, cx, cy, r, fill=MOON, cut=0.62, bg=(0, 0, 0, 0)):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=fill)
    off = r * cut
    d.ellipse([cx - r + off, cy - r * 1.02, cx + r + off, cy + r * 1.02], fill=bg)


def mosque(d, cx, base, w, body=(255, 252, 240, 255), outline=GREEN_D, accent=MINT_D):
    dw = w * 0.5
    d.rounded_rectangle([cx - dw, base - w * 0.62, cx + dw, base],
                        radius=26, fill=body, outline=outline, width=8)
    d.pieslice([cx - dw, base - w * 1.02, cx + dw, base - w * 0.16],
               180, 360, fill=body, outline=outline, width=8)
    mw = w * 0.13
    for sx in (-1, 1):
        mx = cx + sx * w * 0.62
        d.rounded_rectangle([mx - mw / 2, base - w * 0.86, mx + mw / 2, base],
                            radius=10, fill=body, outline=outline, width=8)
        d.pieslice([mx - mw * 0.85, base - w * 1.05, mx + mw * 0.85, base - w * 0.72],
                   180, 360, fill=accent, outline=outline, width=8)
    d.pieslice([cx - w * 0.2, base - w * 1.16, cx + w * 0.2, base - w * 0.86],
               180, 360, fill=accent, outline=outline, width=8)
    d.rounded_rectangle([cx - w * 0.12, base - w * 0.34, cx + w * 0.12, base],
                        radius=22, fill=accent, outline=outline, width=7)


def calendar(d, cx, cy, w, h, fill=WHITE, outline=SKY, accent=(255, 138, 154, 255)):
    d.rounded_rectangle([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2],
                        radius=30, fill=fill, outline=outline, width=9)
    d.rounded_rectangle([cx - w / 2, cy - h / 2, cx + w / 2, cy - h / 2 + 62],
                        radius=24, fill=accent, outline=outline, width=9)
    for sx in (-1, 1):
        x = cx + sx * w * 0.26
        d.rounded_rectangle([x - 11, cy - h / 2 - 26, x + 11, cy - h / 2 + 26],
                            radius=11, fill=outline)
    for row in range(2):
        for col in range(3):
            px = cx - w * 0.26 + col * w * 0.26
            py = cy + 6 + row * h * 0.24
            d.rounded_rectangle([px - 14, py - 14, px + 14, py + 14],
                                radius=7, fill=(190, 232, 250, 255))


def star_badge(d, cx, cy, r, ring=(255, 240, 176, 255)):
    star(d, cx, cy, r * 1.32, ring)
    star(d, cx, cy, r, MOON, outline=SUN_D, w=9)
    face(d, cx, cy + r * 0.08, 0.9)


def medal(d, cx, cy, r, ribbon=(255, 150, 170, 255), inner=MOON):
    for sx in (-1, 1):
        d.polygon([(cx + sx * r * 0.55, cy + r * 0.2),
                   (cx + sx * r * 1.0, cy + r * 1.5),
                   (cx + sx * r * 0.2, cy + r * 1.45)], fill=ribbon)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 246, 214, 255),
              outline=SUN_D, width=8)
    d.ellipse([cx - r * 0.78, cy - r * 0.78, cx + r * 0.78, cy + r * 0.78],
              fill=inner)


def lantern(d, cx, cy, s=1.0):
    d.line([cx, cy - 150 * s, cx, cy - 120 * s], fill=OUTLINE, width=10)
    d.rounded_rectangle([cx - 70 * s, cy - 120 * s, cx + 70 * s, cy - 96 * s],
                        radius=12, fill=MOON, outline=OUTLINE, width=7)
    d.pieslice([cx - 78 * s, cy - 96 * s, cx + 78 * s, cy + 96 * s],
               180, 360, fill=(255, 236, 170, 255), outline=OUTLINE, width=7)
    d.ellipse([cx - 78 * s, cy - 40 * s, cx + 78 * s, cy + 150 * s],
              fill=(255, 226, 140, 255), outline=OUTLINE, width=7)
    for dx in (-52, 0, 52):
        d.line([cx + dx * s, cy - 30 * s, cx + dx * s, cy + 120 * s],
               fill=(240, 190, 90, 255), width=7)
    d.rounded_rectangle([cx - 60 * s, cy + 118 * s, cx + 60 * s, cy + 146 * s],
                        radius=10, fill=MOON, outline=OUTLINE, width=7)


def book(d, cx, cy, w=190, h=150):
    d.rounded_rectangle([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2],
                        radius=22, fill=(255, 252, 240, 255),
                        outline=(150, 120, 220, 255), width=9)
    d.line([cx, cy - h / 2 + 10, cx, cy + h / 2 - 10],
           fill=(150, 120, 220, 255), width=9)
    for i, off in enumerate((-0.3, 0.0, 0.3)):
        y = cy + off * h * 0.7
        d.line([cx - w * 0.36, y, cx - w * 0.08, y], fill=(196, 180, 240, 255), width=9)
        d.line([cx + w * 0.08, y, cx + w * 0.36, y], fill=(196, 180, 240, 255), width=9)


def glass(d, cx, cy):
    d.rounded_rectangle([cx - 62, cy - 90, cx + 62, cy + 100], radius=26,
                        fill=(214, 240, 255, 255), outline=(96, 160, 210, 255), width=9)
    d.rounded_rectangle([cx - 48, cy - 24, cx + 48, cy + 88], radius=18,
                        fill=(126, 200, 245, 255))


def dates_bowl(d, cx, cy):
    for dx, dy, col in [(-38, -34, (150, 96, 60, 255)), (10, -46, (176, 116, 74, 255)),
                        (46, -20, (140, 88, 54, 255)), (-6, -8, (162, 104, 66, 255))]:
        d.ellipse([cx + dx - 26, cy + dy - 26, cx + dx + 26, cy + dy + 26],
                  fill=col, outline=(104, 62, 38, 255), width=6)
    d.pieslice([cx - 96, cy - 30, cx + 96, cy + 130], 0, 180,
               fill=(232, 176, 120, 255), outline=(150, 100, 60, 255), width=9)


def drum(d, cx, cy):
    d.rounded_rectangle([cx - 130, cy - 52, cx + 130, cy + 92], radius=26,
                        fill=(214, 140, 90, 255), outline=(130, 72, 40, 255), width=9)
    d.ellipse([cx - 132, cy - 74, cx + 132, cy - 18],
              fill=(248, 232, 204, 255), outline=(130, 72, 40, 255), width=9)
    d.ellipse([cx - 132, cy + 62, cx + 132, cy + 118],
              fill=(198, 126, 78, 255), outline=(130, 72, 40, 255), width=9)


def mat(d, cx, cy):
    d.rounded_rectangle([cx - 120, cy - 150, cx + 120, cy + 150], radius=32,
                        fill=(140, 214, 184, 255), outline=(46, 140, 110, 255), width=9)
    d.rounded_rectangle([cx - 86, cy - 112, cx + 86, cy + 112], radius=24,
                        fill=(196, 236, 220, 255))
    d.line([cx - 62, cy + 6, cx - 16, cy + 64], fill=(46, 140, 110, 255), width=26)
    d.line([cx - 16, cy + 64, cx + 66, cy - 54], fill=(46, 140, 110, 255), width=26)


def gear(d, cx, cy, r=120):
    for i in range(8):
        a = i * math.pi / 4
        x, y = cx + math.cos(a) * (r + 22), cy + math.sin(a) * (r + 22)
        d.rounded_rectangle([x - 34, y - 34, x + 34, y + 34], radius=16, fill=(196, 210, 224, 255))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(214, 226, 238, 255),
              outline=(150, 170, 190, 255), width=9)
    d.ellipse([cx - r * 0.52, cy - r * 0.52, cx + r * 0.52, cy + r * 0.52],
              fill=(243, 248, 252, 255))


def boy(d, cx, cy):
    d.ellipse([cx - 120, cy - 150, cx + 120, cy + 130], fill=(255, 224, 196, 255),
              outline=(210, 160, 120, 255), width=8)
    d.pieslice([cx - 132, cy - 176, cx + 132, cy + 60], 180, 360, fill=(150, 206, 180, 255),
               outline=(96, 160, 136, 255), width=8)
    d.rounded_rectangle([cx - 26, cy - 40, cx + 26, cy - 20], radius=12, fill=(255, 214, 178, 255))
    face(d, cx, cy - 10, 1.0)


def snack_star(d, cx, cy, r=110):
    star_badge(d, cx, cy, r)


def trophy(d, cx, cy):
    d.rounded_rectangle([cx - 90, cy - 120, cx + 90, cy + 20], radius=34,
                        fill=MOON, outline=SUN_D, width=9)
    d.rectangle([cx - 22, cy + 20, cx + 22, cy + 92], fill=MOON, outline=SUN_D, width=9)
    d.rounded_rectangle([cx - 76, cy + 88, cx + 76, cy + 128], radius=18,
                        fill=SUN, outline=SUN_D, width=9)
    for sx in (-1, 1):
        d.arc([cx + sx * 90 - 60, cy - 110, cx + sx * 90 + 60, cy + 10],
              90 if sx < 0 else 270, 270 if sx < 0 else 450, fill=SUN_D, width=16)


def save(name, img):
    img = img.resize((256, 256), Image.LANCZOS)
    img.save(OUT / f'{name}.png')
    print('ok', name)


def clean():
    return canvas()


# ---------- ikon navigasi ----------
img, d = clean()
d.polygon([(256, 92), (108, 226), (404, 226)], fill=(255, 154, 132, 255),
          outline=(198, 100, 82, 255), width=9)
d.rounded_rectangle([150, 218, 362, 404], radius=18, fill=(255, 246, 232, 255),
                    outline=(198, 120, 92, 255), width=9)
d.rounded_rectangle([222, 300, 292, 404], radius=16, fill=(150, 206, 180, 255),
                    outline=(96, 160, 136, 255), width=8)
d.ellipse([300, 150, 366, 216], fill=(255, 158, 178, 255))
save('nav_home', img)

img, d = clean()
calendar(d, 246, 268, 300, 300, outline=(96, 160, 210, 255))
d.ellipse([300, 262, 428, 390], fill=WHITE, outline=(96, 160, 210, 255), width=9)
d.line([356, 326, 356, 262], fill=(96, 160, 210, 255), width=11)
d.line([356, 326, 396, 300], fill=(96, 160, 210, 255), width=11)
mosque(d, 168, 200, 120)
save('nav_schedule', img)

img, d = clean()
d.ellipse([96, 96, 420, 420], fill=(120, 186, 240, 255))
crescent(d, 246, 246, 132, fill=MOON, cut=0.55, bg=(120, 186, 240, 255))
star(d, 372, 150, 42, MOON, outline=SUN_D, w=7)
save('nav_fasting', img)

img, d = clean()
star_badge(d, 256, 260, 132)
save('nav_stars', img)

img, d = clean()
boy(d, 256, 300)
save('nav_profile', img)

img, d = clean()
gear(d, 256, 256)
star(d, 256, 256, 66, MOON, outline=SUN_D, w=8)
save('nav_settings', img)

# ---------- waktu sholat ----------
img, d = clean()
lantern(d, 256, 258, 1.0)
save('prayer_imsak', img)

img, d = clean()
d.ellipse([40, 300, 472, 620], fill=(120, 196, 160, 255))
d.ellipse([80, 340, 432, 640], fill=(88, 178, 140, 255))
sun(d, 256, 250, 108)
face(d, 256, 258, 1.0)
save('prayer_fajr', img)

img, d = clean()
sun(d, 256, 262, 118)
face(d, 256, 268, 1.05)
for x, y, r in [(120, 360, 66), (392, 350, 58)]:
    d.ellipse([x - r, y - r, x + r, y + r], fill=WHITE)
    d.ellipse([x - r - 34, y - r * 0.7, x - 6, y + r * 0.7], fill=WHITE)
    d.ellipse([x - 10, y - r * 0.9, x + r + 20, y + r * 0.6], fill=WHITE)
save('prayer_sunrise', img)

img, d = clean()
sun(d, 150, 180, 84, rays=True)
mosque(d, 300, 420, 250)
save('prayer_dhuhr', img)

img, d = clean()
d.ellipse([0, 250, 512, 700], fill=(250, 200, 150, 255))
sun(d, 300, 250, 96)
mosque(d, 210, 430, 230, body=(252, 232, 208, 255), outline=(196, 128, 84, 255),
       accent=(240, 180, 130, 255))
save('prayer_asr', img)

img, d = clean()
d.ellipse([0, 240, 512, 720], fill=(255, 190, 150, 255))
crescent(d, 300, 250, 96, fill=MOON, cut=0.6, bg=(255, 190, 150, 255))
d.ellipse([40, 380, 512, 640], fill=(240, 150, 130, 255))
save('prayer_maghrib', img)

img, d = clean()
d.ellipse([56, 56, 456, 456], fill=(72, 84, 150, 255))
crescent(d, 240, 250, 112, fill=MOON, cut=0.55, bg=(72, 84, 150, 255))
star(d, 356, 168, 40, MOON)
save('prayer_isha', img)

# ---------- aktivitas & puasa ----------
img, d = clean()
mat(d, 256, 258)
save('act_prayed', img)

img, d = clean()
sun(d, 256, 258, 118)
face(d, 256, 258, 1.05)
medal(d, 366, 366, 66, ribbon=(255, 176, 120, 255), inner=SUN)
save('act_full_fast', img)

img, d = clean()
d.ellipse([40, 40, 260, 260], fill=SUN)
face(d, 150, 150, 0.9)
d.ellipse([250, 250, 470, 470], fill=(196, 214, 246, 255))
crescent(d, 360, 360, 96, fill=MOON, cut=0.55, bg=(196, 214, 246, 255))
face(d, 360, 370, 0.7)
save('act_half_fast', img)

img, d = clean()
drum(d, 256, 268)
save('act_sahur', img)

img, d = clean()
glass(d, 180, 250)
dates_bowl(d, 340, 320)
save('act_iftar', img)

img, d = clean()
book(d, 256, 268)
save('act_doa', img)

# ---------- lencana ----------
img, d = clean()
star_badge(d, 256, 250, 130)
d.rounded_rectangle([150, 348, 362, 412], radius=20, fill=ROSE, outline=(198, 96, 118, 255), width=8)
save('badge_first_star', img)

img, d = clean()
medal(d, 256, 232, 118, ribbon=(120, 206, 176, 255), inner=(255, 252, 240, 255))
mosque(d, 256, 300, 130)
save('badge_fajr', img)

img, d = clean()
medal(d, 256, 232, 118, ribbon=(140, 186, 240, 255), inner=(226, 240, 255, 255))
crescent(d, 256, 236, 62, fill=MOON, cut=0.55, bg=(226, 240, 255, 255))
save('badge_fasting', img)

img, d = clean()
medal(d, 256, 226, 118, ribbon=(255, 150, 170, 255), inner=(255, 238, 242, 255))
calendar(d, 250, 226, 118, 118, outline=(214, 120, 140, 255))
trophy(d, 366, 360)
save('badge_week', img)

img, d = clean()
medal(d, 256, 232, 120, ribbon=(180, 160, 236, 255), inner=(244, 238, 255, 255))
lantern(d, 256, 250, 0.52)
save('badge_ramadan', img)

img, d = clean()
star_badge(d, 256, 250, 130)
save('badge_gold', img)

print('selesai', len(list(OUT.glob('*.png'))), 'ikon')
