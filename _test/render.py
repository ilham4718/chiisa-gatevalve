# encoding: UTF-8
# Pratinjau OBJ hasil export_obj.rb (painter's algorithm, tanpa OpenGL).
import os
import sys
import glob
import math
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")

COLORS = {
    "body": (0x9A, 0x9E, 0xA2), "flange_in": (0x8A, 0x8E, 0x92),
    "flange_out": (0x8A, 0x8E, 0x92), "bonnet": (0x9A, 0x9E, 0xA2),
    "bonnet_flange": (0x8A, 0x8E, 0x92), "gland": (0x8A, 0x8E, 0x92),
    "stem": (0xD2, 0xD7, 0xDC), "disc": (0xD2, 0xD7, 0xDC),
    "handwheel": (0x60, 0x64, 0x68), "stem_nut": (0xB8, 0x93, 0x5C),
    "bolts": (0xAA, 0xAF, 0xB4),
}


def load_obj(path):
    verts, faces, owner = [], [], []
    gname = None
    with open(path, encoding="ascii") as fh:
        for line in fh:
            if line.startswith("g "):
                gname = line[2:].strip()
            elif line.startswith("v "):
                verts.append([float(x) for x in line[2:].split()])
            elif line.startswith("f "):
                idx = [int(x.split("/")[0]) - 1 for x in line[2:].split()]
                faces.append(idx)
                owner.append(gname)
    return np.array(verts), faces, owner


def render(path, yaw=35, pitch=16, W=360, H=400, ss=3, label=None):
    V, F, owner = load_obj(path)
    img = Image.new("RGB", (W * ss, H * ss), (250, 249, 247))
    dr = ImageDraw.Draw(img)
    ay, ap = math.radians(yaw), math.radians(pitch)
    cy, sy = math.cos(ay), math.sin(ay)
    cp, sp = math.cos(ap), math.sin(ap)

    def xf(p):
        x, y, z = p
        x1 = x * cy - y * sy
        y1 = x * sy + y * cy
        y2 = y1 * cp - z * sp
        z2 = y1 * sp + z * cp
        return x1, z2, y2

    P = np.array([xf(p) for p in V])
    xs, ys = P[:, 0], P[:, 1]
    pad = 0.06
    sc = min((W * ss * (1 - 2 * pad)) / (xs.max() - xs.min() + 1e-9),
             (H * ss * (1 - 2 * pad)) / (ys.max() - ys.min() + 1e-9))
    ox = W * ss / 2 - (xs.min() + xs.max()) / 2 * sc
    oy = H * ss / 2 + (ys.min() + ys.max()) / 2 * sc
    light = np.array([-0.35, -0.55, 0.76])
    light = light / np.linalg.norm(light)

    tris = []
    for i, fc in enumerate(F):
        for k in range(1, len(fc) - 1):
            tris.append((fc[0], fc[k], fc[k + 1], owner[i]))
    order = sorted(range(len(tris)),
                   key=lambda t: -(P[tris[t][0]][2] + P[tris[t][1]][2] +
                                   P[tris[t][2]][2]) / 3.0)
    for t in order:
        a, b, c, gn = tris[t]
        n = np.cross(V[b] - V[a], V[c] - V[a])
        ln = np.linalg.norm(n)
        if ln < 1e-9:
            continue
        nc = np.array(xf(n / ln))
        if nc[2] >= 0.0:
            continue
        sh = 0.55 + 0.45 * max(0.0, float(np.dot(nc / (np.linalg.norm(nc) + 1e-9), light)))
        base = np.array(COLORS.get(gn, (128, 128, 128)), dtype=float)
        col = tuple(int(max(0, min(255, v * sh))) for v in base)
        dr.polygon([(ox + P[i][0] * sc, oy - P[i][1] * sc) for i in (a, b, c)],
                   fill=col)
    im = img.resize((W, H), Image.LANCZOS)
    d2 = ImageDraw.Draw(im)
    text = label or os.path.basename(path).replace("gv_dn", "DN").replace(".obj", "")
    d2.text((8, 6), text, fill=(60, 60, 60))
    return im


def sheet(files, cols=5, W=360, H=400, out="preview_all.png"):
    rows = (len(files) + cols - 1) // cols
    img = Image.new("RGB", (W * cols, H * rows), (250, 249, 247))
    for i, f in enumerate(files):
        img.paste(render(f, W=W, H=H), ((i % cols) * W, (i // cols) * H))
    p = os.path.join(OUT, out)
    img.save(p)
    print(p, img.size)


if __name__ == "__main__":
    files = sorted(glob.glob(os.path.join(OUT, "gv_dn*.obj")),
                   key=lambda p: int(''.join(c for c in os.path.basename(p) if c.isdigit())))
    if len(sys.argv) > 1:
        dn = sys.argv[1]
        f = os.path.join(OUT, "gv_dn%03d.obj" % int(dn))
        views = [(35, 16), (0, 4), (90, 12)]
        imgs = [render(f, y, p, W=520, H=600, label="DN%s yaw=%d" % (dn, y))
                for y, p in views]
        out = Image.new("RGB", (520 * len(imgs), 600), (250, 249, 247))
        for i, im in enumerate(imgs):
            out.paste(im, (i * 520, 0))
        path = os.path.join(OUT, "preview_dn%s.png" % dn)
        out.save(path)
        print(path, out.size)
    else:
        sheet(files)
