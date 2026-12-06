"""WK-244d pre-blind measures on build_*.json + _off/_on.png pairs.
Per visible mark: M1 rect lock (eval), cap side, placement (glyph centre fitted to the ON-OFF diff), the §4.3 alpha-lift pixel check
(core = cream x a + under x (1 - a), under = the OFF frame), M2 contrast (median core vs median keyline, Rec.709 relative luminance).
usage: python measure244d.py [glob] -> prints a table + writes build_measure.json"""
import sys, os, glob, json, math
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244d'
CREAM = np.array([255, 241, 220], float)
CHOC = np.array([59, 36, 27], float)
SS = 16
GLYPH_S = 24.0 / 23.0   # orchestrator ruling 2026-12-06: 28 px mark (tools/art_team_marks.py)


def lin(c):
    c = np.asarray(c, float) / 255.0
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def lum(c):
    l = lin(c)
    return 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]


def contrast(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def masks(glyph, cx, cy, k, x0, y0, w, h):
    """coverage of core / outer over the screen box (x0, y0, w, h) for a glyph centred at (cx, cy), scale k."""
    im = Image.new('L', (w * SS, h * SS), 0)
    d = ImageDraw.Draw(im)
    kk = k * SS
    ks = kk * GLYPH_S   # the AD's core geometry is scaled by GLYPH_S (core 23 -> 24 px); the keyline stays 2.0 px

    def P(x, y):
        return ((cx - x0) * SS + x * ks, (cy - y0) * SS + y * ks)

    if glyph == 'diamond':
        d.polygon([P(0, -11.5), P(8.5, 0), P(0, 11.5), P(-8.5, 0)], fill=255)
    else:
        for (x, y) in [(0.0, -6.0), (-4.0, 1.0), (4.0, 1.0)]:
            a, b = P(x - 5.5, y - 5.5), P(x + 5.5, y + 5.5)
            d.ellipse([a, b], fill=255)
        d.polygon([P(-1.5, 0), P(1.5, 0), P(5, 11.5), P(-5, 11.5)], fill=255)
        d.polygon([P(-3, -2), P(3, -2), P(3, 2), P(-3, 2)], fill=255)
    core = np.asarray(im) > 127
    outer = ndimage.distance_transform_edt(~core) <= 2.0 * kk

    def down(m):
        return m.astype(float).reshape(h, SS, w, SS).mean(axis=(1, 3))
    return down(core), down(outer)


def measure_pair(base):
    js = json.load(open(base + '.json'))
    on_im = np.asarray(Image.open(base + '_on.png').convert('RGB')).astype(float)
    off_im = np.asarray(Image.open(base + '_off.png').convert('RGB')).astype(float)
    diff = np.abs(on_im - off_im).sum(axis=2)
    H, W = diff.shape
    rows_on, rows_off = js['on']['rows'], js['off']['rows']
    out = []
    allmask = np.zeros((H, W), bool)
    for ro, rf in zip(rows_on, rows_off):
        m1 = ro['lrect'] == rf['lrect'] and ro['trect'] == rf['trect'] and ro['pos'] == rf['pos'] and ro['cap'] == rf['cap']
        mk = ro.get('mark')
        row = {'tag': ro['tag'], 'sub': ro['sub'], 'team': ro['team'], 'cap': ro['cap'], 'm1': m1, 'pip_a': ro['a'], 'vis': ro['vis'],
               'cap_ok': ro['cap'] == (-1 if ro['team'] == 0 else 1)}
        if not mk or not mk['vis'] or not ro['vis']:
            row['mark'] = False
            out.append(row)
            continue
        row['mark'] = True
        row['glyph'] = mk['glyph']
        row['alpha'] = mk['alpha']
        gx, gy, gw, gh = mk['g']
        k = ro['scale']
        rx, ry, rw, rh = mk['rect']
        x0, y0 = int(math.floor(rx)) - 3, int(math.floor(ry)) - 3
        w, h = int(math.ceil(rw)) + 7, int(math.ceil(rh)) + 7
        x0 = max(0, x0); y0 = max(0, y0)
        w = min(w, W - x0); h = min(h, H - y0)
        allmask[y0:y0 + h, x0:x0 + w] = True
        obs = diff[y0:y0 + h, x0:x0 + w] > 10
        best = None
        cx0, cy0 = gx + gw / 2.0, gy + gh / 2.0
        for dx in (-1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0):
            for dy in (-1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0):
                c, o = masks(mk['glyph'], cx0 + dx, cy0 + dy, k, x0, y0, w, h)
                pred = o > 0.5
                iou = (pred & obs).sum() / max((pred | obs).sum(), 1)
                if best is None or iou > best[0]:
                    best = (iou, dx, dy, c, o)
        iou, dx, dy, c, o = best
        cx, cy = cx0 + dx, cy0 + dy
        row['fit'] = [round(cx, 2), round(cy, 2), round(iou, 3)]
        rimx, rimy, rimw, rimh = mk['rim']
        row['rim_h'] = rimh / k
        row['inset'] = round(((cx - rimx) if ro['team'] == 0 else (rimx + rimw - cx)) / k, 2)
        row['vcentre'] = round((cy - (rimy + rimh / 2.0)) / k, 2)
        row['glyph_h_px'] = round(28 * k, 2)
        on = on_im[y0:y0 + h, x0:x0 + w]
        off = off_im[y0:y0 + h, x0:x0 + w]
        cm = c >= 0.999
        km = (o >= 0.999) & (c <= 0.001)
        row['n_core'], row['n_key'] = int(cm.sum()), int(km.sum())
        if cm.sum() < 5 or km.sum() < 3:
            row['m2'] = None
            out.append(row)
            continue
        core_med = np.median(on[cm], axis=0)
        key_med = np.median(on[km], axis=0)
        row['core_rgb'] = [int(v) for v in core_med]
        row['key_rgb'] = [int(v) for v in key_med]
        row['m2'] = round(float(contrast(core_med, key_med)), 2)
        a = mk['alpha']
        pa = ro['a']
        pred_a = CREAM * a + off[cm] * (1 - a)
        pred_p = CREAM * pa + off[cm] * (1 - pa)
        row['lift_err'] = round(float(np.abs(on[cm] - pred_a).mean()), 2)        # vs the lifted alpha
        row['nolift_err'] = round(float(np.abs(on[cm] - pred_p).mean()), 2)      # vs the pip alpha (no lift)
        # alpha solved per pixel from the brightest-differing channel (cream vs under)
        num = (on[cm] - off[cm]).sum(axis=1)
        den = (CREAM - off[cm]).sum(axis=1)
        okd = np.abs(den) > 60
        row['alpha_solved'] = round(float(np.median(num[okd] / den[okd])), 3) if okd.sum() > 3 else None
        under_med = np.median(off[cm], axis=0)
        row['under_rgb'] = [int(v) for v in under_med]
        out.append(row)
    stray = int(((diff > 10) & ~allmask).sum())
    return out, stray


def main():
    pat = sys.argv[1] if len(sys.argv) > 1 else 'build_*.json'
    res = {}
    for jf in sorted(glob.glob(os.path.join(OUT, pat))):
        base = jf[:-5]
        if not (os.path.exists(base + '_on.png') and os.path.exists(base + '_off.png')):
            continue
        try:
            rows, stray = measure_pair(base)
        except Exception as e:  # noqa
            print(os.path.basename(base), 'ERR', e)
            continue
        res[os.path.basename(base)] = {'rows': rows, 'stray_px': stray}
        print(os.path.basename(base), 'stray_px_outside_marks', stray)
        for r in rows:
            if not r['mark']:
                print('   %-6s t%d cap%+d m1=%s vis=%s a=%.2f  (no mark drawn)' % (r['tag'], r['team'], r['cap'], r['m1'], r['vis'], r['pip_a']))
                continue
            print('   %-6s t%d %-7s cap%+d ok=%s m1=%s a=%.2f mark=%.3f solved=%s liftErr=%.1f noLiftErr=%.1f M2=%s core=%s key=%s inset=%.2f vC=%.2f rimH=%.0f iou=%.2f' % (
                r['tag'], r['team'], r['glyph'], r['cap'], r['cap_ok'], r['m1'], r['pip_a'], r['alpha'], r.get('alpha_solved'),
                r.get('lift_err', -1), r.get('nolift_err', -1), r.get('m2'), r.get('core_rgb'), r.get('key_rgb'), r['inset'], r['vcentre'],
                r['rim_h'], r['fit'][2]))
    json.dump(res, open(os.path.join(OUT, 'build_measure%s.json' % ('' if len(sys.argv) < 3 else '_' + sys.argv[2])), 'w'), indent=1)


if __name__ == '__main__':
    main()
