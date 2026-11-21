"""WK-241h: rendered silhouette (goat-on minus goat-off capture) -> world-px profiles relative to the hitbox centre,
in the goat's FACING frame (+fx = forward, +fy = down). Usage: measure.py <dir> <tag> [...]  (tag = pink_idle_wall_fR)"""
import sys, os, json, numpy as np
from PIL import Image
from scipy import ndimage as ndi


def silhouette(d, tag):
    on = np.asarray(Image.open(os.path.join(d, tag + "_on.png")).convert("RGB")).astype(int)
    off = np.asarray(Image.open(os.path.join(d, tag + "_off.png")).convert("RGB")).astype(int)
    m = np.abs(on - off).sum(-1) > 24
    m = ndi.binary_closing(m, iterations=2)
    m = ndi.binary_fill_holes(m)
    lab, n = ndi.label(m)
    sizes = ndi.sum(m, lab, range(1, n + 1))
    return lab == (np.argmax(sizes) + 1)


def load(d, tag):
    info = json.load(open(os.path.join(d, tag + ".json")))["result"]
    cx, cy, sc = info[0], info[1], info[2]
    face = 1 if tag.endswith("fR") else -1
    m = silhouette(d, tag)
    ys, xs = np.nonzero(m)
    fx = (xs - cx) / sc * face
    fy = (ys - cy) / sc
    return fx, fy, m, (cx, cy, sc, face)


def front_at(fx, fy, dy, band=1.0):
    s = np.abs(fy - dy) <= band
    return fx[s].max() if s.any() else np.nan


def back_at(fx, fy, dy, band=1.0):
    s = np.abs(fy - dy) <= band
    return fx[s].min() if s.any() else np.nan


def top_at(fx, fy, dx, band=1.0):
    s = np.abs(fx - dx) <= band
    return fy[s].min() if s.any() else np.nan


def bot_at(fx, fy, dx, band=1.0):
    s = np.abs(fx - dx) <= band
    return fy[s].max() if s.any() else np.nan


if __name__ == "__main__":
    d = sys.argv[1]
    for tag in sys.argv[2:]:
        fx, fy, m, (cx, cy, sc, face) = load(d, tag)
        print(f"== {tag}  extent fwd {fx.min():.1f}..{fx.max():.1f}  y {fy.min():.1f}..{fy.max():.1f}")
        print("  front(dy): " + " ".join(f"{dy:+d}:{front_at(fx, fy, dy):.1f}" for dy in range(-44, 45, 4)))
        print("  back (dy): " + " ".join(f"{dy:+d}:{back_at(fx, fy, dy):.1f}" for dy in range(-44, 45, 4)))
        print("  top  (dx): " + " ".join(f"{dx:+d}:{top_at(fx, fy, dx):.1f}" for dx in range(-44, 61, 4)))
        print("  bot  (dx): " + " ".join(f"{dx:+d}:{bot_at(fx, fy, dx):.1f}" for dx in range(-44, 61, 4)))
