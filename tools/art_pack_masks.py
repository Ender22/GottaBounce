"""WK-244c round 3 (team jetpack, art brief docs/briefs/wk244c_team_jetpack_2026-11-22.md §4.1): per-pose JETPACK MASKS from the goat art.

Writes assets/characters/masks/bouncer_<skin>_<pose>_pack.png (8-bit greyscale, texture size, 255 = pack) for the 10 goats x idle /
squash / charge, masks/pack_median.json (median Rec.709 luma of each pack in sRGB, read by Player for the team_pack shader) and the
check sheet tools/out/wk/WK-244c/pack_masks_check.png (10 x 3, mask tinted over the art) for the art-director sign-off.

Rule (ported from the AD prototype tools/out/wk/WK-244c/jetpack_mock/packmask.py):
  pack colours = orange (hue 12-46, sat >= 0.70, v >= 0.45) or chrome (sat <= 0.16, v >= 0.30), alpha >= 0.5; connected components kept
  only in the pack zone (idle: centroid x < ball_cx - 0.55 R and max x < ball_cx - 0.05 R; squash / charge: centroid x < 0.48 W, max x
  < 0.62 W, centroid y < 0.70 H); binary close r = 0.012 W, fill holes, clip to alpha; final blobs >= 15 % orange AND >= 6 % chrome and
  >= 25 % of the largest.
  CHARGE flame cut: nothing left of the leftmost kept chrome AND nothing outside the goat's chocolate contour (fill-holes of the dark line
  art). The contour term is a build fix: the flame's white-hot core counts as "chrome", so on BILLY / IMP / GRIT / MOPE the prototype's
  chrome cut sat inside the flame and the mask painted it.

HAND FIXES (the brief's list; this script writes them by its own fixed rules and never overwrites a mask listed in HAND_EDITED_FILES
below if that file has been hand-painted since; delete the file to regenerate):
  purple_charge  VEX charge: the zone rule misses most of the pack -> the pack colours inside a hand-picked box (x 355-745, y 240-432 of
                 the 1238 x 533 texture), closed + filled, minus VEX's purple body.
  yellow_squash, purple_squash, aqua_squash: EMPTY (the pack is hidden under the flattened body in this art; never paint body px).
Usage: python tools/art_pack_masks.py [--force]
"""
import sys, os, json
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'assets', 'characters', 'masks')
SHEET = os.path.join(ROOT, 'tools', 'out', 'wk', 'WK-244c', 'pack_masks_check.png')
SKINS = ['pink', 'orange', 'wine', 'yellow', 'purple', 'blue', 'green', 'aqua', 'pine', 'indigo']   # select-bar-ish order for the sheet
POSES = ['idle', 'squash', 'charge']
FRAMING = {  # PlayerIdentity.SKIN_FRAMING: ball_center (frac of the texture), ball_frac (ball width / texture width)
    'pink': ((0.606, 0.488), 0.717), 'blue': ((0.630, 0.494), 0.688), 'green': ((0.627, 0.549), 0.727),
    'yellow': ((0.583, 0.499), 0.755), 'purple': ((0.629, 0.623), 0.655), 'orange': ((0.634, 0.562), 0.643),
    'indigo': ((0.595, 0.514), 0.700), 'wine': ((0.621, 0.520), 0.648), 'pine': ((0.610, 0.514), 0.688),
    'aqua': ((0.643, 0.510), 0.684)}
EMPTY = {'yellow_squash', 'purple_squash', 'aqua_squash'}
HAND_BOX = {'purple_charge': (355, 240, 745, 432)}
HAND_EDITED_FILES = []   # file names hand-painted in an editor after generation (never regenerated); none so far


def hsv(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mx = a[..., :3].max(-1)
    mn = a[..., :3].min(-1)
    d = mx - mn
    s = np.where(mx > 0, d / np.maximum(mx, 1e-6), 0)
    m = d > 1e-6
    rc = np.where(m, (mx - r) / np.maximum(d, 1e-6), 0)
    gc = np.where(m, (mx - g) / np.maximum(d, 1e-6), 0)
    bc = np.where(m, (mx - b) / np.maximum(d, 1e-6), 0)
    h = np.where(r == mx, bc - gc, np.where(g == mx, 2.0 + rc - bc, 4.0 + gc - rc))
    h = (h / 6.0) % 1.0 * 360.0
    return h, s, mx


def load(skin, pose):
    return np.asarray(Image.open(os.path.join(ROOT, 'assets', 'characters', 'bouncer_%s_%s.png' % (skin, pose))).convert('RGBA')).astype(np.float64) / 255


def close_fill(keep, solid, W):
    rad = max(3, int(round(0.012 * W)))
    st = ndi.generate_binary_structure(2, 1)
    m = ndi.binary_closing(keep, structure=st, iterations=rad)
    return ndi.binary_fill_holes(m) & solid


def pack_mask(skin, pose):
    key = '%s_%s' % (skin, pose)
    im = load(skin, pose)
    H, W = im.shape[:2]
    if key in EMPTY:
        return np.zeros((H, W), bool), im
    a = im[..., 3]
    h, s, v = hsv(im)
    solid = a >= 0.5
    orange = (h >= 12) & (h <= 46) & (s >= 0.70) & (v >= 0.45)
    chrome = (s <= 0.16) & (v >= 0.30)
    cand = solid & (orange | chrome)
    yy, xx = np.mgrid[0:H, 0:W]
    if key in HAND_BOX:
        x0, y0, x1, y1 = HAND_BOX[key]
        box = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)
        body = (h >= 255) & (h <= 330) & (s >= 0.25)   # VEX's purple
        m = close_fill(cand & box, solid & box, W) & ~body
        m = ndi.binary_opening(m, iterations=2)
        lab, n = ndi.label(m)
        if n:
            sizes = ndi.sum(np.ones_like(m), lab, range(1, n + 1))
            big = max(sizes)
            m = np.isin(lab, [i + 1 for i, sz in enumerate(sizes) if sz >= 0.05 * big])
        return m, im
    if pose == 'idle':
        (bcx, bcy), bf = FRAMING[skin]
        cx, R = bcx * W, bf * W * 0.5
        zone_x, reach_x = cx - 0.55 * R, cx - 0.05 * R
    else:
        zone_x, reach_x = 0.48 * W, 0.62 * W
    lab, n = ndi.label(cand)
    keep = np.zeros_like(cand)
    for i in range(1, n + 1):
        c = lab == i
        if c.sum() < 0.00015 * W * H:
            continue
        ys, xs = np.nonzero(c)
        if xs.mean() > zone_x or xs.max() > reach_x:
            continue
        if pose != 'idle' and ys.mean() > 0.70 * H:
            continue
        keep |= c
    m = close_fill(keep, solid, W)
    if pose == 'charge':
        cut = 0
        ch = keep & chrome
        if ch.any():
            cut = np.nonzero(ch)[1].min() - 0.004 * W
        m &= xx >= cut
        # the flame is not inside the goat's chocolate contour: keep only pixels enclosed by the dark line art (the baked outline)
        line = solid & (v < 0.30)
        inside = ndi.binary_fill_holes(ndi.binary_dilation(line, iterations=2))
        m &= ndi.binary_erosion(inside, iterations=1) | (line & m)
    lab2, n2 = ndi.label(m)
    good = []
    for i in range(1, n2 + 1):
        c = lab2 == i
        cnt = c.sum()
        if (c & orange).sum() / cnt >= 0.15 and (c & chrome).sum() / cnt >= 0.06:
            good.append((cnt, c))
    m = np.zeros_like(m)
    if good:
        big = max(g[0] for g in good)
        for cnt, c in good:
            if cnt >= 0.25 * big:
                m |= c
    return m, im


def main():
    force = '--force' in sys.argv
    os.makedirs(OUT, exist_ok=True)
    med = {}
    rows = []
    for pose in POSES:
        row = []
        for sk in SKINS:
            fn = 'bouncer_%s_%s_pack.png' % (sk, pose)
            path = os.path.join(OUT, fn)
            im = load(sk, pose)
            if fn in HAND_EDITED_FILES and os.path.exists(path) and not force:
                m = np.asarray(Image.open(path).convert('L')) >= 128
            else:
                m, im = pack_mask(sk, pose)
                Image.fromarray((m * 255).astype(np.uint8), 'L').save(path)
            luma = im[..., 0] * 0.2126 + im[..., 1] * 0.7152 + im[..., 2] * 0.0722
            med['%s_%s' % (sk, pose)] = round(float(np.median(luma[m])), 4) if m.any() else 0.5
            vis = (im[..., :3] * 255).astype(np.uint8).copy()
            vis[m] = (0.35 * vis[m] + 0.65 * np.array([0, 255, 120])).astype(np.uint8)
            t = Image.fromarray(vis).convert('RGBA')
            t.putalpha(Image.fromarray((im[..., 3] * 255).astype(np.uint8)))
            t.thumbnail((290, 210))
            row.append((sk, pose, int(m.sum()), t))
        rows.append(row)
    json.dump(med, open(os.path.join(OUT, 'pack_median.json'), 'w'), indent=1, sort_keys=True)
    from PIL import ImageDraw
    sheet = Image.new('RGBA', (10 * 300, 3 * 236), (70, 70, 80, 255))
    d = ImageDraw.Draw(sheet)
    for j, row in enumerate(rows):
        for i, (sk, pose, npx, t) in enumerate(row):
            sheet.alpha_composite(t, (i * 300 + 5, j * 236 + 5))
            d.text((i * 300 + 8, j * 236 + 218), '%s %s  %s' % (sk, pose, 'EMPTY' if npx == 0 else '%d px' % npx), fill=(255, 244, 230, 255))
    os.makedirs(os.path.dirname(SHEET), exist_ok=True)
    sheet.save(SHEET)
    print('masks ->', OUT, '| sheet ->', SHEET)


if __name__ == '__main__':
    main()
