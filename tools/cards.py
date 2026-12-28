"""Builds assets/tex/cards.png, the blackjack deck: 13 columns (A..K) by 5 rows (clubs, diamonds, hearts, spades, back).
Faces: Byron Knoll's vector playing cards (public domain), https://github.com/notpeter/Vector-Playing-Cards
  git clone --depth 1 https://github.com/notpeter/Vector-Playing-Cards, then: python3 tools/cards.py Vector-Playing-Cards/cards-svg
Back: the tarot back already in the game. The faces are tinted a little, like old paper. Needs rsvg-convert."""
import io, os, subprocess, sys
from PIL import Image, ImageChops, ImageDraw

W, H = 200, 290
PAPER = (240, 231, 208)
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = sys.argv[1]
atlas = Image.new("RGBA", (W * 13, H * 5), (0, 0, 0, 0))

def place(card, col, row):
    atlas.paste(card, (col * W, row * H))

def round_mask():
    m = Image.new("L", (W * 4, H * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle((8, 8, W * 4 - 9, H * 4 - 9), radius=44, fill=255)
    return m.resize((W, H), Image.LANCZOS)

mask = round_mask()
for row, suit in enumerate("CDHS"):
    for col, rank in enumerate(["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]):
        png = subprocess.run(["rsvg-convert", "-w", str(W - 4), "-h", str(H - 4), os.path.join(src, rank + suit + ".svg")], capture_output=True, check=True).stdout
        face = Image.open(io.BytesIO(png)).convert("RGBA")
        card = Image.new("RGBA", (W, H), (255, 255, 255, 255))
        card.alpha_composite(face, (2, 2))
        card = ImageChops.multiply(card.convert("RGB"), Image.new("RGB", (W, H), PAPER)).convert("RGBA")
        card.putalpha(mask)
        place(card, col, row)
back = Image.open(os.path.join(root, "assets/tarot/back.jpg")).convert("RGB")
# keep its frame: squeeze the sides of the picture to the shape of a playing card
back = back.resize((W, H), Image.LANCZOS).convert("RGBA")
back.putalpha(mask)
place(back, 0, 4)
out = os.path.join(root, "assets/tex/cards.png")
atlas.save(out)
print(out, atlas.size, os.path.getsize(out) // 1024, "KB")
