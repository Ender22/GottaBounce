"""WK-244c kit 3 AD fix F1 (docs/audit/2026-12-06_wk244c_kit3_ad_shipped.md): per-goat CHARGE FLAME MASKS, so the team rim never
outlines the baked charge flame (a team-keylined comet = a powerup read, spec wk244 §3.1).

Writes assets/characters/masks/bouncer_<skin>_charge_flame.png (8-bit greyscale, texture size, 255 = flame) for the 10 goats and the
10-up check sheet tools/out/wk/WK-244c/flame_masks_check.png (flame mask tinted CYAN over the art on a sky backdrop; the RED line is
the silhouette edge the rim follows after the fix, i.e. alpha x (1 - flame) >= 0.5; MAGENTA = sweat drops / sparks right of the
nozzle that stay in the silhouette). team_rim.gdshader sil() returns alpha x (1 - flame) while Player binds the mask (charge pose only).

Rule (same conventions as tools/art_pack_masks.py, which this imports: its Art class gives the goat's chocolate contour
art.inside = fill_holes(dilate(line art, 2)), plus the hand-declared rear caps (add_cap) of tools/art_pack_masks_fixes.json):
  1. OUT = texture px with alpha >= OUT_A (the flame's body and its soft edge) OUTSIDE the goat's contour.
  2. NOZZLE x = the leftmost CHROME px of the shipped charge pack mask (bouncer_<skin>_charge_pack.png): everything on the flame
     side of it is exhaust (AD rule). The 8-connected components of OUT that reach left of NOZZLE x are flame, and so are the px of
     those components up to NOZZLE x + WRAP x W (the flame licks round the rear caps); a loose component starting right of NOZZLE x
     but before that reach is flame if its median colour is flame hue (AD: h 15-60 deg, s >= 0.45, v >= 0.6); everything else
     stays (BUTCH / PUFF sweat drops by the head).
  3. Dilated DILATE texel (AD: 1) so the flame's anti-aliased edge never leaves a 1 px sliver of silhouette, then never inside the
     contour eroded by 2 px (the rear cap / ring stroke keeps its own silhouette, so the rim stays closed round the pack rear).
  4. Hand fixes (tools/art_flame_masks_fixes.json, texture px): "add_poly" / "sub_poly" polygons, each with a "_why". None today.
Usage: python tools/art_flame_masks.py
"""
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art_pack_masks as apm  # noqa: E402

FIXES = os.path.join(apm.ROOT, 'tools', 'art_flame_masks_fixes.json')
SHEET = os.path.join(apm.OUTDIR, 'flame_masks_check.png')
OUT_A = 0.25      # alpha floor of the flame set (below it the px is outside the rim's silhouette anyway: alpha_cut 0.5)
WRAP = 0.08       # flame px right of the nozzle x kept up to this x W (licks round the rear caps)
DILATE = 1        # texel dilation (AD F1 rule)
KEEP_IN = 2       # never mask the contour eroded by this many px


def flame_mask(sk, fixes_pack, fixes_flame):
    key = '%s_charge' % sk
    art = apm.Art(sk, 'charge', fixes_pack.get(key, {}))
    pm = np.asarray(Image.open(os.path.join(apm.OUT, 'bouncer_%s_pack.png' % key)).convert('L')) >= 128
    H, W = art.H, art.W
    chrome = pm & art.chrome_strict
    xs = np.nonzero(chrome.any(0))[0]
    nozzle_x = int(xs.min()) if len(xs) else int(0.30 * W)
    out = (art.a >= OUT_A) & ~art.inside
    lab, n = ndi.label(out, structure=np.ones((3, 3)))
    sl = ndi.find_objects(lab)
    keep = np.zeros(n + 1, bool)
    reach = nozzle_x + int(round(WRAP * W))
    for i, o in enumerate(sl, start=1):
        if o is None:
            continue
        if o[1].start < nozzle_x:
            keep[i] = True
        elif o[1].start < reach:
            # a loose flame lick just past the nozzle (MOPE's spark over the upper rear ring): flame hue (AD rule h 15-60 deg,
            # s >= 0.45, v >= 0.6) by its median; sweat drops by the head start far past the reach anyway
            c = lab[o] == i
            hh, ss, vv = np.median(art.h[o][c]), np.median(art.s[o][c]), np.median(art.v[o][c])
            keep[i] = 15 <= hh <= 60 and ss >= 0.45 and vv >= 0.6
    m = keep[lab]
    m[:, min(W, nozzle_x + int(round(WRAP * W))):] = False
    stray = out & ~m   # px outside the contour that stay silhouette (sweat drops, or flame past the wrap reach)
    if DILATE:
        m = ndi.binary_dilation(m, iterations=DILATE)
    m &= ~ndi.binary_erosion(art.inside, iterations=KEEP_IN)
    fx = fixes_flame.get(key, {})
    for pl in fx.get('add_poly', []):
        m |= apm.poly_mask(H, W, pl)
    for pl in fx.get('sub_poly', []):
        m &= ~apm.poly_mask(H, W, pl)
    return m, art, nozzle_x, stray


def tile(sk, m, art, nozzle_x, stray):
    a = art.a
    bg = np.array([0.47, 0.72, 0.87])
    rgb = art.im[..., :3] * a[..., None] + bg * (1 - a[..., None])
    rgb[m] = rgb[m] * 0.45 + np.array([0.0, 0.95, 1.0]) * 0.55
    st = ndi.binary_dilation(stray & (a >= 0.5), iterations=1)
    rgb[st] = np.array([1.0, 0.0, 1.0])
    sil = (a * (1.0 - m)) >= 0.5
    edge = sil & ~ndi.binary_erosion(sil, iterations=2)
    rgb[edge] = np.array([0.95, 0.05, 0.10])
    im = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8))
    im.thumbnail((600, 250), Image.LANCZOS)
    return im


def main():
    fixes_pack = apm.load_fixes()
    fixes_flame = json.load(open(FIXES)) if os.path.exists(FIXES) else {}
    tiles = []
    for sk in apm.SKINS:
        m, art, nozzle_x, stray = flame_mask(sk, fixes_pack, fixes_flame)
        path = os.path.join(apm.OUT, 'bouncer_%s_charge_flame.png' % sk)
        Image.fromarray((m * 255).astype(np.uint8), 'L').save(path)
        solid_out = (art.a >= 0.5) & ~art.inside
        cov = (m & solid_out).sum() / max(1, ((solid_out) & (np.arange(art.W)[None, :] < nozzle_x)).sum())
        on_body = int((m & ndi.binary_erosion(art.inside, iterations=KEEP_IN)).sum())
        print('%-7s %-6s flame px %6d  nozzle x %4d  flame-side solid covered %.3f  stray solid px %5d  mask px inside contour-2 %d' % (
            sk, apm.NAMES[sk], int(m.sum()), nozzle_x, cov, int((stray & (art.a >= 0.5)).sum()), on_body))
        tiles.append((sk, tile(sk, m, art, nozzle_x, stray)))
    sheet = Image.new('RGB', (2 * 610 + 10, 5 * 280 + 40), (40, 40, 48))
    d = ImageDraw.Draw(sheet)
    d.text((10, 10), 'WK-244c F1 charge flame masks: CYAN = flame mask (rim silhouette ignores it); RED = silhouette edge the team rim '
                     'follows after the fix; MAGENTA = outside-contour px that stay (sweat drops)', fill=(255, 240, 200))
    for i, (sk, t) in enumerate(tiles):
        x, y = 10 + (i % 2) * 610, 40 + (i // 2) * 280
        sheet.paste(t, (x, y))
        d.text((x + 4, y + 254), '%s  bouncer_%s_charge_flame.png' % (apm.NAMES[sk], sk), fill=(255, 244, 230))
    sheet.save(SHEET)
    print('masks ->', apm.OUT, '| sheet ->', SHEET)


if __name__ == '__main__':
    main()
