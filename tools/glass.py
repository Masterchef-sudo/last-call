# The glass on the screen: 21 pictures, empty to full, made from the rendered pint (assets/tex/beer_02.png).
# Nothing is drawn by hand: the empty glass is what the light on that render shows of the glass itself,
# the beer and the head are cut out of the same picture.      python3 tools/glass.py
from PIL import Image, ImageFilter
import numpy as np
src = np.array(Image.open("assets/tex/beer_02.png").convert("RGBA")).astype(np.float32) / 255.0
H, W = src.shape[:2]
RIM, LINE = 86, 162            # where the glass ends and where the beer meets its head
BOTTOM, FLOOR = 508, 470       # the glass ends, the beer ends (below is the thick bottom)
alpha = src[..., 3]
rgb = src[..., :3]
lum = rgb @ np.array([0.30, 0.59, 0.11], np.float32)

def span(y):
    x = np.where(alpha[y] > 0.5)[0]
    return (x[0], x[-1] + 1) if len(x) else (W // 2, W // 2 + 1)

# --- the empty glass: thin walls and the light on them
a_img = Image.fromarray((alpha * 255).astype(np.uint8))
edge = np.clip(alpha - np.array(a_img.filter(ImageFilter.MinFilter(9))).astype(np.float32) / 255.0, 0, 1)
low = np.array(Image.fromarray((lum * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7))).astype(np.float32) / 255.0
shine = np.clip((lum - low) * 3.2, 0, 1)
e_a = np.clip(0.10 + 0.75 * edge + 0.55 * shine, 0, 0.92) * alpha
e_rgb = np.ones((H, W, 3), np.float32) * np.array([0.80, 0.86, 0.86], np.float32)
e_rgb = np.clip(e_rgb * (0.72 + 0.55 * lum[..., None]), 0, 1)
empty = np.dstack([e_rgb, e_a])
# above the beer line the render shows the head: there the glass wall is taken from just below it
for y in range(RIM, LINE + 6):
    x0, x1 = span(y)
    from_y = LINE + 8 + (y - RIM)
    f0, f1 = span(from_y)
    strip = Image.fromarray((empty[from_y:from_y + 1, f0:f1] * 255).astype(np.uint8)).resize((x1 - x0, 1), Image.BILINEAR)
    empty[y] = 0
    empty[y, x0:x1] = np.array(strip)[0] / 255.0
empty[:RIM] = 0
x0, x1 = span(RIM)
empty[RIM:RIM + 4, x0:x1] = (0.92, 0.95, 0.94, 0.85)   # the lip
empty[BOTTOM:] = 0
empty[FLOOR:BOTTOM] = src[FLOOR:BOTTOM] * (0.75, 0.80, 0.82, 0.85)

def over(a, b):
    """b on top of a"""
    oa = b[..., 3:] + a[..., 3:] * (1 - b[..., 3:])
    oc = (b[..., :3] * b[..., 3:] + a[..., :3] * a[..., 3:] * (1 - b[..., 3:])) / np.maximum(oa, 1e-5)
    return np.dstack([oc, oa])

frames = []
N = 20
for i in range(N + 1):
    k = i / N
    if i == N:
        out = src.copy()           # full: the pint as it was rendered
    else:
        out = empty.copy()
        if i:
            ys = int(round(FLOOR - k * (FLOOR - LINE)))
            beer = np.zeros_like(src)
            beer[ys:FLOOR] = src[ys:FLOOR]
            out = over(out, beer)
            # the head sits on the beer, as wide as the glass is there
            tall = int(round(16 + 56 * k))
            head = src[40:LINE + 2]     # with its uneven top
            s0, s1 = span(LINE)
            x0, x1 = span(ys)
            cut = Image.fromarray((head[:, s0:s1] * 255).astype(np.uint8)).resize((x1 - x0, tall), Image.LANCZOS)
            top = np.zeros_like(src)
            top[ys - tall:ys, x0:x1] = np.array(cut) / 255.0
            out = over(out, top)
    im = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))
    frames.append(im.crop((27, 34, 273, 512)).resize((96, 187), Image.LANCZOS))
sheet = Image.new("RGBA", (96 * len(frames), 187))
for i, f in enumerate(frames):
    sheet.paste(f, (96 * i, 0))
sheet.save("assets/tex/glass_fill.png", optimize=True)
print("assets/tex/glass_fill.png", sheet.size)
