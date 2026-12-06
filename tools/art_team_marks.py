"""WK-244d TEAM MARK glyphs (art brief docs/briefs/wk244d_team_mark_2026-12-06.md §3.3 / §4.1).

RED wears a DIAMOND, BLUE wears a CLUB: a cream core (#FFF1DC) inside a 2 px chocolate keyline (#3B241B, a round dilation of the
core). Geometry in px at 1080 (the pip's local px), glyph centre = (0, 0), y down - the AD's mock script
tools/out/wk/WK-244d/glyph_mock/scripts/glyphs.py (render('diamond_n') / render('club')), whose core is 23 px tall.

HEIGHT (orchestrator ruling 2026-12-06, after the build measured the HEAD rim at 46 px, not the brief's 44): the mark is 28 px tall =
70 % of the measured 40 px cap interior (the frozen ">= 70 % of the cap's height" reading). The AD's core shapes are scaled uniformly by
CORE_H / 23 (24 / 23); the keyline stays 2.0 px, the colours and the 13.5 px centre inset are unchanged. Outer boxes: diamond
21.74 x 28, club 23.83 x 28.

Output (drawn in game at 0.25x by a TextureRect with LINEAR_WITH_MIPMAPS; the .import has mipmaps on):
  assets/ui/icons/team_mark_red.png   92 x 120 texels -> a 23 x 30 px rect at 1080
  assets/ui/icons/team_mark_blue.png  100 x 120 texels -> a 25 x 30 px rect at 1080
The rect sizes keep it on whole pixels (the project snaps Control positions): odd width centred 13.5 px in from the rim's home edge ->
whole-pixel x; even height centred on the 46 px rim -> whole-pixel y, and the 28 px glyph then spans rim rows 9..37 exactly.
Keyline AA by supersampling: SS 8 per 4x texel (32 samples per 1080 px per axis), box-filtered.

usage: python tools/art_team_marks.py
"""
import os

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "ui", "icons")

X = 4                       # texture px per 1080 px
SS = 8                      # supersamples per texture px
CREAM = (255, 241, 220)     # #FFF1DC (the CANDY cream)
CHOC = (59, 36, 27)         # #3B241B (the house chocolate)
KEY = 2.0                   # keyline, 1080 px
AD_CORE_H = 23.0            # the AD's core height (brief §3.3)
CORE_H = 24.0               # built core height, 1080 px (outer 28 = 70 % of the 40 px cap interior)
S = CORE_H / AD_CORE_H      # uniform scale of the AD's core geometry
TEX_H = 30 * X              # texture height (texels): a 30 px rect

GLYPHS = {
    "red": ("diamond", 23 * X),    # texture width (texels): a 23 px rect
    "blue": ("club", 25 * X),      # a 25 px rect
}


def _core(kind: str, tw: int) -> np.ndarray:
    """Boolean core mask at SS-res over the (tw x TEX_H) texture; glyph centre at the texture centre."""
    th = TEX_H
    k = X * SS * S                                # supersample px per AD unit
    im = Image.new("L", (tw * SS, th * SS), 0)
    d = ImageDraw.Draw(im)
    cx, cy = tw * SS / 2.0, th * SS / 2.0

    def poly(pts):
        d.polygon([(cx + x * k, cy + y * k) for x, y in pts], fill=255)

    def disc(x, y, r):
        d.ellipse([cx + (x - r) * k, cy + (y - r) * k, cx + (x + r) * k, cy + (y + r) * k], fill=255)

    h2 = AD_CORE_H / 2.0
    if kind == "diamond":       # rhombus 17 x 23 AD units (the narrow 'diamond_n'; the wide 19 px one failed distinctness, brief §2)
        poly([(0.0, -h2), (8.5, 0.0), (0.0, h2), (-8.5, 0.0)])
    elif kind == "club":        # three discs r 5.5 + a neck rect + a flared stem: 19 x 23 AD units
        for (x, y) in [(0.0, -6.0), (-4.0, 1.0), (4.0, 1.0)]:
            disc(x, y, 5.5)
        poly([(-1.5, 0.0), (1.5, 0.0), (5.0, h2), (-5.0, h2)])
        poly([(-3.0, -2.0), (3.0, -2.0), (3.0, 2.0), (-3.0, 2.0)])
    else:
        raise ValueError(kind)
    return np.asarray(im) > 127, (tw, th)


def render(kind: str, tw: int) -> Image.Image:
    core, (tw, th) = _core(kind, tw)
    r = KEY * X * SS
    outer = ndimage.distance_transform_edt(~core) <= r       # exact round dilation by the keyline (2.0 px, not scaled)

    def down(m: np.ndarray) -> np.ndarray:
        return m.astype(np.float64).reshape(th, SS, tw, SS).mean(axis=(1, 3))

    a_out = down(outer)
    a_core = down(core)
    share = np.where(a_out > 0.0, a_core / np.maximum(a_out, 1e-9), 0.0)[..., None]
    cream = np.array(CREAM, dtype=np.float64)
    choc = np.array(CHOC, dtype=np.float64)
    rgb = choc * (1.0 - share) + cream * share               # straight alpha; fully clear texels keep the chocolate (no fringe)
    rgba = np.dstack([np.clip(np.round(rgb), 0, 255), np.clip(np.round(a_out * 255.0), 0, 255)]).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def main() -> None:
    for team, (kind, tw) in GLYPHS.items():
        im = render(kind, tw)
        path = os.path.join(OUT_DIR, f"team_mark_{team}.png")
        im.save(path)
        a = np.asarray(im)[..., 3]
        ys, xs = np.where(a > 5)
        print(f"{path}: {im.size[0]}x{im.size[1]}  glyph bbox {xs.max() - xs.min() + 1}x{ys.max() - ys.min() + 1} tex px"
              f" = {(xs.max() - xs.min() + 1) / X:.2f}x{(ys.max() - ys.min() + 1) / X:.2f} @1080  (rows {ys.min()}..{ys.max()})")


if __name__ == "__main__":
    main()
