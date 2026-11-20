"""WK-66d: grade an opaque interior painting so it stays a BACKGROUND behind a sports court.

Usage: python tools/interior_grade.py IN OUT [--sat 0.8] [--zone-sat 0.65] [--zone-flat 0.6]
                                              [--zone-lift 0] [--floor-dark 0.0] [--blur 0]
                                              [--sink HFRAC,PX] [--soften Y0,Y1,R,K] [--hue-fix LO,HI,TO,SMAX,VMIN]
                                              [--court-dim X0,X1,X2,X3,K] [--cap-excess Y0,Y1,X0,X1,CAP,R]
                                              [--reflect X,SIG,Y0,Y1,HEX,ALPHA]

- --sat        global saturation multiplier.
- --zone-sat   extra saturation multiplier inside the play zone (feathered mask, painting y 18-78 %,
               x 8-92 %: where the ball and goats fly, measured from ArenaRenderer._court_frame_rect).
- --zone-flat  luminance contrast factor inside the zone (1 = unchanged, 0.6 = pull each pixel 40 %
               toward the zone's mean lightness): flattens hot spots (a sunset sun) without a hard edge.
- --zone-lift  add this to the zone's lightness (0..255 units, negative darkens).
- --floor-dark darken the bottom band (y >= 74 %) by this fraction so the cream drop tiles read.
- --blur       Gaussian radius (painting px) blended in by the zone mask: softens crisp painted
               edges (e.g. dome struts) that could read as a ledge behind the ball.
Steps run in this order: sink -> soften -> reflect -> saturation -> lightness -> blur -> court-dim -> cap-excess -> hue-fix.
- --sink HFRAC,PX   (WK-66d beach fix 2) "set" the sun: vertically remap the sky ABOVE the horizon row
               (HFRAC of the height) in a centre-x mask (feathered x 24-31 % / 69-76 %) so content moves PX
               pixels down at the horizon (top row fixed, linear stretch). Edge props (palms, clouds) untouched.
- --soften Y0,Y1,R,K (beach fix 3) inside a feathered band y Y0..Y1 (fractions), x 12-88 %: keep only K of the
               detail above a Gaussian(R) base (K 0.6 = cut glitter contrast 40 %).
- --reflect X,SIG,Y0,Y1,HEX,ALPHA (beach fix 2/3) paint a soft vertical sun-reflection column on the sea:
               Gaussian in x (centre X, sigma SIG, fractions), from the horizon Y0 fading out by Y1, blended
               toward colour HEX (e.g. F0A060) by up to ALPHA. Lifts the sea behind the net toward the sun's value.
- --hue-fix LO,HI,TO,SMAX,VMIN (beach fix 1) inside the zone, pixels with hue LO..HI deg (4 deg feather) and
               raw V >= 0.95 rotate to TO deg, saturation SET to SMAX, value floored at VMIN: a hot yellow sun
               becomes warm peach without going olive (cut chroma, not lightness).
- --court-dim X0,X1,X2,X3,K (reef polish) multiply saturation by K for x X0..X1 and X2..X3 (fractions,
               feathered 2 %), rows y 25-72 %, warm (0-65 deg) saturated (S > ~0.4) pixels only: tones down coral that
               reaches inside the court walls without boxing the water or sand.
- --cap-excess Y0,Y1,X0,X1,CAP,R (dome polish) in that box (fractions, feathered), soft-cap each pixel's
               luma excess over a Gaussian(R) background at CAP (0..255) by pulling it toward the blurred background
               COLOUR (keeps the scene tint; scaling toward black turned grey cores brown): dims hot lamp cores / a bright strut
               ring without touching the soft light cones.
Prints per-band saturation / lightness before and after, and the AD grade metrics (luma net band, behind-net
field at screen x 920-1000 y 560-900, sun sample at screen 960,600 for a 2800x1600 Dropshot court).
"""
import colorsys
import sys
import numpy as np
from PIL import Image, ImageFilter


def _arg(name, default):
    if name in sys.argv:
        return float(sys.argv[sys.argv.index(name) + 1])
    return default


def _list(name):
    if name in sys.argv:
        return [float(v) if i != 4 or name != "--reflect" else int(v, 16)
                for i, v in enumerate(sys.argv[sys.argv.index(name) + 1].split(","))]
    return None


def _smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def bands(img):
    hsv = np.asarray(img.convert("HSV"), dtype=np.float32)
    lab = np.asarray(img.convert("LAB"), dtype=np.float32)
    h, w = hsv.shape[:2]
    out = []
    for a, b in [(0.11, 0.21), (0.21, 0.53), (0.53, 0.75), (0.75, 0.89)]:
        y0, y1, x0, x1 = int(h * a), int(h * b), int(w * 0.15), int(w * 0.85)
        out.append(f"y{int(a*100)}-{int(b*100)}% sat {hsv[y0:y1, x0:x1, 1].mean():5.1f} "
                   f"L {lab[y0:y1, x0:x1, 0].mean()*100/255:5.1f} Lsd {lab[y0:y1, x0:x1, 0].std()*100/255:4.1f}")
    return out


def _screen_to_px(sx, sy, w, h):
    """Screen px (1920x1080 game view) -> painting px for a bounds 0..2800 x 0..1600 court (beach geometry):
    frame 3072 x 2005 world, painting scale-to-cover = 3072/w, centred on (1400, 800)."""
    sc = 3072.0 / w
    wx = sx * 2844.0 / 1920.0 - 22.0
    wy = sy * 1600.0 / 1080.0
    return (wx - (1400.0 - w * sc / 2)) / sc, (wy - (800.0 - h * sc / 2)) / sc


def metrics(img):
    w, h = img.size
    luma = np.asarray(img.convert("L"), dtype=np.float32)
    nb = luma[int(h * 0.53):int(h * 0.75), int(w * 0.45):int(w * 0.55)]
    x0, y0 = _screen_to_px(920, 560, w, h)
    x1, y1 = _screen_to_px(1000, 900, w, h)
    field = luma[int(y0):int(y1), int(x0):int(x1)]
    px, py = _screen_to_px(960, 600, w, h)
    r, g, b = img.getpixel((int(px), int(py)))
    hh, ss, vv = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
    return (f"AD metrics: net band luma {nb.mean():.1f} sd {nb.std():.1f} | behind-net field luma {field.mean():.1f} "
            f"| sun @screen(960,600) = #{r:02X}{g:02X}{b:02X} hue {hh*360:.0f} S {ss:.2f} V {vv:.2f}")


def _sink(img, hfrac, d):
    a = np.asarray(img, dtype=np.float32)
    h, w = a.shape[:2]
    hz = int(h * hfrac)
    ys = np.arange(hz, dtype=np.float32) * (hz - d) / hz          # source row for each dest row above horizon
    y0 = np.floor(ys).astype(int)
    t = (ys - y0)[:, None, None]
    sky = a[y0] * (1 - t) + a[np.minimum(y0 + 1, hz - 1)] * t
    xx = np.linspace(0, 1, w)[None, :, None]
    m = _smooth(xx, 0.24, 0.31) * (1 - _smooth(xx, 0.69, 0.76))
    a[:hz] = a[:hz] + m * (sky - a[:hz])
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def _soften(img, y0, y1, r, k):
    a = np.asarray(img, dtype=np.float32)
    h, w = a.shape[:2]
    base = np.asarray(img.filter(ImageFilter.GaussianBlur(r)), dtype=np.float32)
    yy = np.linspace(0, 1, h)[:, None, None]
    xx = np.linspace(0, 1, w)[None, :, None]
    m = (_smooth(yy, y0 - 0.015, y0 + 0.01) * (1 - _smooth(yy, y1 - 0.01, y1 + 0.015))
         * _smooth(xx, 0.06, 0.12) * (1 - _smooth(xx, 0.88, 0.94)))
    soft = base + k * (a - base)
    return Image.fromarray(np.clip(a + m * (soft - a), 0, 255).astype(np.uint8))


def _reflect(img, x, sig, y0, y1, hexcol, alpha):
    a = np.asarray(img, dtype=np.float32)
    h, w = a.shape[:2]
    col = np.array([(hexcol >> 16) & 255, (hexcol >> 8) & 255, hexcol & 255], dtype=np.float32)
    yy = np.linspace(0, 1, h)[:, None, None]
    xx = np.linspace(0, 1, w)[None, :, None]
    m = (np.exp(-0.5 * ((xx - x) / sig) ** 2) * _smooth(yy, y0, y0 + 0.006)
         * (1 - _smooth(yy, y0 + (y1 - y0) * 0.7, y1)) * alpha)
    return Image.fromarray(np.clip(a + m * (col - a), 0, 255).astype(np.uint8))


def main():
    src, dst = sys.argv[1], sys.argv[2]
    sat, zsat, zflat = _arg("--sat", 0.8), _arg("--zone-sat", 0.65), _arg("--zone-flat", 0.6)
    zlift, fdark = _arg("--zone-lift", 0.0), _arg("--floor-dark", 0.0)
    blur = _arg("--blur", 0.0)
    raw = Image.open(src).convert("RGB")
    img = raw
    sink, soften, huefix, cdim = _list("--sink"), _list("--soften"), _list("--hue-fix"), _list("--court-dim")
    if sink:
        img = _sink(img, sink[0], sink[1])
    if soften:
        img = _soften(img, *soften)
    refl = _list("--reflect")
    if refl:
        img = _reflect(img, *refl)
    pre = img
    h, w = img.size[1], img.size[0]
    yy = np.linspace(0, 1, h)[:, None]
    xx = np.linspace(0, 1, w)[None, :]
    zone = (_smooth(yy, 0.12, 0.24) * (1 - _smooth(yy, 0.70, 0.80))
            * _smooth(xx, 0.02, 0.14) * (1 - _smooth(xx, 0.86, 0.98)))
    floor = _smooth(yy, 0.70, 0.78) * np.ones_like(xx)

    hsv = np.asarray(img.convert("HSV"), dtype=np.float32)
    s = hsv[..., 1] * sat * (1 - zone * (1 - zsat))
    hsv[..., 1] = np.clip(s, 0, 255)
    img2 = Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB")

    lab = np.asarray(img2.convert("LAB"), dtype=np.float32)
    L = lab[..., 0]
    m = (L * zone).sum() / zone.sum()
    L = L + zone * ((m + (L - m) * zflat + zlift) - L)
    L = L * (1 - floor * fdark)
    lab[..., 0] = np.clip(L, 0, 255)
    out = Image.fromarray(lab.astype(np.uint8), "LAB").convert("RGB")
    if blur > 0:
        soft = np.asarray(out.filter(ImageFilter.GaussianBlur(blur)), dtype=np.float32)
        sharp = np.asarray(out, dtype=np.float32)
        out = Image.fromarray(np.clip(sharp + zone[..., None] * (soft - sharp), 0, 255).astype(np.uint8))
    if cdim:
        x0, x1, x2, x3, k = cdim
        hs = np.asarray(out.convert("HSV"), dtype=np.float32)
        cx = (_smooth(xx, x0 - 0.02, x0) * (1 - _smooth(xx, x1, x1 + 0.02))
              + _smooth(xx, x2 - 0.02, x2) * (1 - _smooth(xx, x3, x3 + 0.02)))
        hdeg = hs[..., 0] * 360.0 / 255.0
        warm = np.maximum(1 - _smooth(hdeg, 60, 70), _smooth(hdeg, 335, 345))   # coral reds/oranges/yellows only
        cm = (cx * _smooth(yy, 0.23, 0.27) * (1 - _smooth(yy, 0.70, 0.74))
              * warm * _smooth(hs[..., 1] / 255.0, 0.33, 0.45))                  # skip low-sat sand / water
        hs[..., 1] *= 1 - cm * (1 - k)
        out = Image.fromarray(np.clip(hs, 0, 255).astype(np.uint8), "HSV").convert("RGB")
    capx = _list("--cap-excess")
    if capx:
        y0, y1, x0, x1, cap, r = capx
        a = np.asarray(out, dtype=np.float32)
        luma = a @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
        bg = np.asarray(Image.fromarray(np.clip(luma, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r)),
                        dtype=np.float32)
        ex = luma - bg
        soft_ex = np.where(ex > cap * 0.6, cap * 0.6 + (cap * 0.4) * np.tanh((ex - cap * 0.6) / (cap * 0.4)), ex)
        bm = (_smooth(yy, y0 - 0.01, y0 + 0.01) * (1 - _smooth(yy, y1 - 0.01, y1 + 0.01))
              * _smooth(xx, x0 - 0.02, x0) * (1 - _smooth(xx, x1, x1 + 0.02)))
        bgc = np.asarray(out.filter(ImageFilter.GaussianBlur(r)), dtype=np.float32)
        t = np.where(ex > 1.0, soft_ex / np.maximum(ex, 1.0), 1.0)      # keep this share of the excess
        t = 1 + bm * (t - 1)
        out = Image.fromarray(np.clip(bgc + t[..., None] * (a - bgc), 0, 255).astype(np.uint8))
    if huefix:
        lo, hi, to, smax, vmin = huefix
        hs = np.asarray(out.convert("HSV"), dtype=np.float32)
        rv = np.asarray(pre.convert("HSV"), dtype=np.float32)
        hdeg = rv[..., 0] * 360.0 / 255.0                         # hue of the un-graded pixel
        wgt = (_smooth(hdeg, lo - 4, lo) * (1 - _smooth(hdeg, hi, hi + 4))
               * _smooth(rv[..., 2] / 255.0, 0.93, 0.97) * zone)
        hs[..., 0] = hs[..., 0] + wgt * (to * 255.0 / 360.0 - hs[..., 0])
        hs[..., 1] = hs[..., 1] + wgt * (smax * 255 - hs[..., 1])
        hs[..., 2] = hs[..., 2] + wgt * (np.maximum(hs[..., 2], vmin * 255) - hs[..., 2])
        out = Image.fromarray(np.clip(hs, 0, 255).astype(np.uint8), "HSV").convert("RGB")
    out.save(dst)
    for a, b in zip(bands(raw), bands(out)):
        print(f"{a}  ->  {b}")
    print(metrics(out))


if __name__ == "__main__":
    main()
