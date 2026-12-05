# encoding: UTF-8
# Ikon toolbar gate valve (handwheel tampak atas): 24 & 32 px.
import os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "chiisa_gatevalve", "icons")

RIM = (52, 56, 60)
SPOKE = (70, 74, 78)
HUB = (176, 141, 87)


def draw(size, ss=8):
    n = size * ss
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    cx = cy = n / 2.0
    r_out = n * 0.46
    r_in = n * 0.31
    dr.ellipse([cx - r_out, cy - r_out, cx + r_out, cy + r_out], fill=RIM)
    dr.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], fill=(0, 0, 0, 0))
    import math
    w = n * 0.075
    for i in range(3):
        a = math.radians(90 + 120 * i)
        x = cx + math.cos(a) * (r_in * 0.92)
        y = cy - math.sin(a) * (r_in * 0.92)
        dr.line([cx, cy, x, y], fill=SPOKE, width=int(w))
    r_hub = n * 0.135
    dr.ellipse([cx - r_hub, cy - r_hub, cx + r_hub, cy + r_hub], fill=HUB)
    return img.resize((size, size), Image.LANCZOS)


os.makedirs(OUT, exist_ok=True)
for s in (24, 32):
    p = os.path.join(OUT, "gatevalve%d.png" % s)
    draw(s).save(p)
    print(p, os.path.getsize(p))
