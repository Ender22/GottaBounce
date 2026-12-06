"""WK-244d TEAM MARK glyphs (art brief docs/briefs/wk244d_team_mark_2026-12-06.md §3.3 / §4.1).

RED wears a DIAMOND, BLUE wears a CLUB: a cream core (#FFF1DC) inside a 2 px chocolate keyline (#3B241B, a round dilation of the
core). Geometry in px at 1080 (the pip's local px), glyph centre = (0, 0), y down - ported 1:1 from the AD's mock script
tools/out/wk/WK-244d/glyph_mock/scripts/glyphs.py (render('diamond_n') / render('club')).

Output (drawn in game at 0.25x by a TextureRect with LINEAR_WITH_MIPMAPS; the .import has mipmaps on):
  assets/ui/icons/team_mark_red.png   diamond, outer 21 x 27 at 4x = 84 x 108, + transparent padding = 92 x 112
  assets/ui/icons/team_mark_blue.png  club,    outer 23 x 27 at 4x = 92 x 108, + transparent padding = 100 x 112
Padding (brief §4.1 "2 px"): 2 texels top / bottom (0.5 px at 1080) but 4 texels left / right (1 px at 1080), so the TeamMark rect
(23 x 28 / 25 x 28 at 1080) lands on whole pixels whenever the rim does (glyph x 3.0 in from the rim edge -> rect x 2.0; glyph y 8.5 ->
rect y 8.0). The project snaps Control positions to pixels, so a half-pixel rect would be moved 0.5 px off the brief's 13.5 inset.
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
PAD_X = 4                   # transparent texture px left / right (1 px at 1080: whole-pixel rect x)
PAD_Y = 2                   # transparent texture px top / bottom (0.5 px at 1080: whole-pixel rect y on a 44 px rim)
CREAM = (255, 241, 220)     # #FFF1DC (the CANDY cream)
CHOC = (59, 36, 27)         # #3B241B (the house chocolate)
KEY = 2.0                   # keyline, 1080 px
CORE_H = 23.0               # core height, 1080 px (outer 27)

GLYPHS = {
    "red": ("diamond", 21),    # outer width at 1080 px
    "blue": ("club", 23),
}


def _core(kind: str, w_out: int) -> np.ndarray:
    """Boolean core mask at SS-res for a (w_out x 27) outer box + padding; glyph centre at the box centre."""
    tw = w_out * X + PAD_X * 2
    th = int(round((CORE_H + KEY * 2) * X)) + PAD_Y * 2
    k = X * SS                                    # supersample px per 1080 px
    im = Image.new("L", (tw * SS, th * SS), 0)
    d = ImageDraw.Draw(im)
    cx, cy = tw * SS / 2.0, th * SS / 2.0

    def poly(pts):
        d.polygon([(cx + x * k, cy + y * k) for x, y in pts], fill=255)

    def disc(x, y, r):
        d.ellipse([cx + (x - r) * k, cy + (y - r) * k, cx + (x + r) * k, cy + (y + r) * k], fill=255)

    h2 = CORE_H / 2.0
    if kind == "diamond":       # rhombus 17 x 23 (the narrow 'diamond_n'; the wide 19 px one failed distinctness, brief §2)
        poly([(0.0, -h2), (8.5, 0.0), (0.0, h2), (-8.5, 0.0)])
    elif kind == "club":        # three discs r 5.5 + a neck rect + a flared stem: 19 x 23
        for (x, y) in [(0.0, -6.0), (-4.0, 1.0), (4.0, 1.0)]:
            disc(x, y, 5.5)
        poly([(-1.5, 0.0), (1.5, 0.0), (5.0, h2), (-5.0, h2)])
        poly([(-3.0, -2.0), (3.0, -2.0), (3.0, 2.0), (-3.0, 2.0)])
    else:
        raise ValueError(kind)
    return np.asarray(im) > 127, (tw, th)


def render(kind: str, w_out: int) -> Image.Image:
    core, (tw, th) = _core(kind, w_out)
    r = KEY * X * SS
    outer = ndimage.distance_transform_edt(~core) <= r       # exact round dilation by the keyline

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
    for team, (kind, w_out) in GLYPHS.items():
        im = render(kind, w_out)
        path = os.path.join(OUT_DIR, f"team_mark_{team}.png")
        im.save(path)
        a = np.asarray(im)[..., 3]
        ys, xs = np.where(a > 5)
        print(f"{path}: {im.size[0]}x{im.size[1]}  glyph bbox {xs.max() - xs.min() + 1}x{ys.max() - ys.min() + 1} tex px"
              f" = {(xs.max() - xs.min() + 1) / X:.2f}x{(ys.max() - ys.min() + 1) / X:.2f} @1080")


if __name__ == "__main__":
    main()
