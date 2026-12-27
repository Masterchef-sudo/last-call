"""Cuts an empty enamel plate for the menu out of the CLOSED sign (assets/tex/sign.png)."""
from PIL import Image, ImageOps
s = Image.open('assets/tex/sign.png').convert('RGBA')
W, H, C = 1696, 352, 96
sw, sh = s.size
def tile(im, w, h):
    o = Image.new('RGBA', (w, h)); y = j = 0
    while y < h:
        x = i = 0
        while x < w:
            t = im
            if i % 2: t = ImageOps.mirror(t)
            if j % 2: t = ImageOps.flip(t)
            o.paste(t, (x, y)); x += im.width; i += 1
        y += im.height; j += 1
    return o
p = tile(s.crop((C, 425, 285, 562)), W, H)
bottom = s.crop((C, sh - C, sw - C, sh))
p.paste(tile(bottom, W - 2 * C, C), (C, H - C))
p.paste(ImageOps.flip(tile(ImageOps.mirror(bottom), W - 2 * C, C)), (C, 0))
side = s.crop((0, 425, C, 562))
p.paste(tile(side, C, H - 2 * C), (0, C))
p.paste(ImageOps.mirror(tile(ImageOps.flip(side), C, H - 2 * C)), (W - C, C))
bl, br = s.crop((0, sh - C, C, sh)), s.crop((sw - C, sh - C, sw, sh))
p.paste(bl, (0, H - C)); p.paste(br, (W - C, H - C))
p.paste(ImageOps.flip(bl), (0, 0)); p.paste(ImageOps.flip(br), (W - C, 0))
p.resize((W // 2, H // 2), Image.LANCZOS).save('assets/tex/plate.png')
