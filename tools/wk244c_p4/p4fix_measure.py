"""WK-244c P4 separability floor, brief 5.1 method: packs located with the SHIPPED masks (as jetpack_mock/mock.py pack_stats).

Per goat (capture b_raw6_p4fix, meta from p4fix_capture.py): its own pose mask (assets/characters/masks/bouncer_<art>_<pose>_pack.png)
is projected into the 1080p frame through the body sprite's recorded canvas transform (centered sprite + offset; texel nearest at
the pixel centre). A pixel counts for that goat only if its own mask covers it and NO occluder does: the sprite of any goat drawn
ABOVE it (players are Arena siblings at z 0, later in the players list = on top, as mock.py's draw order; texture alpha >= 0.5,
projected the same way) grown by that goat's rim extent, and any visible per-goat ring line (fuse ring,
backing, last-touch ring; own included); and anything NON-goat drawn over it (ball, Juice puffs / sparks, HUD): px where the
tags-OFF frame differs (max channel > 24) from the GOATS-ONLY twin of the same paused frame. Occlusion excludes, never credits. At 960x540 a pixel is the goat's pack if >= 60 % of it
is (mock.py to960). Score = L* mean + L* std over those pixels of the tags-OFF frame (960 LANCZOS), normal / grey / deutan / protan
/ tritan. gap = worst CANDY - best COBALT per pose; floor: > 0 for idle and squash in all five (charge reported). Rows with < 8 px
skipped (as the previous P4 script).

Locator self-check (uses the PACK-OFF twin only as a check, never to locate): per goat, share of its credited 1080p px that the
shader actually changed (off vs nopack, of the px the shader may repaint: max(rgb) of the unpainted twin >= line_v) = hit rate; and
changed px NOT credited to any goat and not occluded = orphan px (a pack the locator misses / a neighbour mis-credit).
P4' (DECISIONS 2026-12-06 'WK-244c P4 RULED', set before the b_raw7 capture): the same score and floor over goats NOT in hit flash
(body self_modulate r > 1.5 = the x2.6 white flash) and packs with >= 40 credited px at 960x540; smaller packs are reported (count +
their gap), not scored; charge reported.
Usage: python p4fix_measure.py [--raw <folder under WK-244c_data>] [--out <json name>] [--overlay N [frame ...]]   (debug overlays of the N most crowded frames -> tools/out/wk/WK-244c/p4fix_overlay/)"""
import json, sys, os, math
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
from skimage.color import rgb2lab
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cvd import M as CVD_M

ROOT = 'D:/Projects/GottaBounce'
RAW = ROOT + '/tools/out/wk/WK-244c_data/' + (sys.argv[sys.argv.index('--raw') + 1] if '--raw' in sys.argv else 'b_raw6_p4fix')
OUTJ = ROOT + '/tools/out/wk/WK-244c_data/' + (sys.argv[sys.argv.index('--out') + 1] if '--out' in sys.argv else 'p4_p4fix.json')
P4P_MIN_PX = 40      # P4': packs smaller than this (credited px at 960x540) are reported, not scored
P4P_FLASH_R = 1.5    # P4': body self_modulate r above this = hit flash (x2.6)
OVL = ROOT + '/tools/out/wk/WK-244c/p4fix_overlay' + ('' if RAW.endswith('b_raw6_p4fix') else '_' + os.path.basename(RAW))   # per capture set
VIS = ['normal', 'grey', 'deutan', 'protan', 'tritan']
LINE_V = 0.30
_cache = {}


def res(p):
    return ROOT + '/' + p.replace('res://', '')


def load_l(path, alpha=False):
    k = (path, alpha)
    if k not in _cache:
        im = Image.open(res(path))
        _cache[k] = (np.asarray(im.convert('RGBA'))[..., 3] >= 128) if alpha else (np.asarray(im.convert('L')) >= 128)
    return _cache[k]


def lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def delin(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def sim(a, v):
    if v == 'normal':
        return a
    l = lin(a)
    if v == 'grey':
        y = l @ np.array([0.2126, 0.7152, 0.0722])
        return delin(np.stack([y, y, y], -1))
    return delin(l @ CVD_M[v].T)


def project(g, tex_bool, H, W):
    """nearest-sample a texture-space bool map through the goat's sprite canvas transform -> (H, W) bool"""
    a, b, c, d, ox, oy = g['xf']
    tw, th = g['tex_wh']
    offx, offy = g['offset']
    assert g.get('centered', True) and not g.get('region') and not g.get('flip_h') and not g.get('flip_v'), g['name']
    # local rect corners -> screen bbox
    xs, ys = [], []
    for lx in (offx - tw / 2, offx + tw / 2):
        for ly in (offy - th / 2, offy + th / 2):
            xs.append(a * lx + c * ly + ox)
            ys.append(b * lx + d * ly + oy)
    x0, x1 = max(0, int(math.floor(min(xs))) - 1), min(W, int(math.ceil(max(xs))) + 1)
    y0, y1 = max(0, int(math.floor(min(ys))) - 1), min(H, int(math.ceil(max(ys))) + 1)
    out = np.zeros((H, W), bool)
    if x1 <= x0 or y1 <= y0:
        return out
    det = a * d - b * c
    if abs(det) < 1e-12:
        return out
    gx, gy = np.meshgrid(np.arange(x0, x1) + 0.5 - ox, np.arange(y0, y1) + 0.5 - oy)
    lx = (d * gx - c * gy) / det
    ly = (-b * gx + a * gy) / det
    u = np.floor(lx - offx + tw / 2).astype(int)
    v = np.floor(ly - offy + th / 2).astype(int)
    ok = (u >= 0) & (u < tw) & (v >= 0) & (v < th)
    sub = np.zeros(u.shape, bool)
    sub[ok] = tex_bool[v[ok], u[ok]]
    out[y0:y1, x0:x1] = sub
    return out


def disk(r):
    r = int(math.ceil(r))
    yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
    return (xx * xx + yy * yy) <= r * r


def lines_mask(goats, H, W):
    img = Image.new('L', (W, H), 0)
    dr = ImageDraw.Draw(img)
    for g in goats:
        for ln in g.get('lines', []):
            pts = [tuple(p) for p in ln['pts']]
            if ln.get('closed'):
                pts.append(pts[0])
            dr.line(pts, fill=255, width=max(1, int(math.ceil(ln['w'])) + 2))
    return np.asarray(img) >= 128


def locate(m, H, W, nongoat=None):
    """-> goats, {gi: credited}, {gi: own mask projected}, {gi: own mask px excluded (goat / ring occluder)}, ring lines,
    {gi: own credited px excluded as covered by something non-goat (frame != goats-only twin)}"""
    goats = [g for g in m['goats'] if g.get('vis', True) and g.get('tex')]
    own, alpha = {}, {}
    for g in goats:
        alpha[g['gi']] = project(g, load_l(g['tex'], alpha=True), H, W)
        own[g['gi']] = project(g, load_l(g['mask']), H, W) if g.get('mask') else np.zeros((H, W), bool)
    lm = lines_mask(goats, H, W)
    cred, occ_by = {}, {}
    for g in goats:
        occ = lm.copy()
        for o in goats:
            if o['gi'] <= g['gi']:   # draw order: goats are Arena siblings at z 0 in players order, a later one draws on top
                continue
            fo = alpha[o['gi']]
            if o.get('rim_vis', True) and fo.any():
                ys, xs = np.nonzero(fo)
                r = int(math.ceil(o.get('rim_ext', 12.0)))
                y0, y1, x0, x1 = max(0, ys.min() - r - 1), min(H, ys.max() + r + 2), max(0, xs.min() - r - 1), min(W, xs.max() + r + 2)
                sub = ndi.binary_dilation(fo[y0:y1, x0:x1], structure=disk(r))
                fo = fo.copy()
                fo[y0:y1, x0:x1] |= sub
            occ |= fo
        cred[g['gi']] = own[g['gi']] & ~occ
        occ_by[g['gi']] = own[g['gi']] & occ
    fx = {}
    for g in goats:
        f = np.zeros((H, W), bool)
        if nongoat is not None:
            f = cred[g['gi']] & nongoat
            cred[g['gi']] = cred[g['gi']] & ~f
        fx[g['gi']] = f
    return goats, cred, own, occ_by, lm, fx


def main():
    nov = 0
    if '--overlay' in sys.argv:
        nov = int(sys.argv[sys.argv.index('--overlay') + 1])
    meta = json.load(open(RAW + '/meta.json'))
    rows, checks = [], []
    crowd = []
    for base, m in sorted(meta.items()):
        try:
            A = Image.open('%s/%s_off.png' % (RAW, base)).convert('RGB')
            B = Image.open('%s/%s_nopack.png' % (RAW, base)).convert('RGB')
        except FileNotFoundError:
            continue
        W, H = A.size
        a8 = np.asarray(A).astype(np.int16)
        b8 = np.asarray(B).astype(np.int16)
        changed = np.abs(a8 - b8).max(-1) > 24
        G = np.asarray(Image.open('%s/%s_goats.png' % (RAW, base)).convert('RGB')).astype(np.int16)
        nongoat = np.abs(a8 - G).max(-1) > 24
        goats, cred, own, occ_by, lm, fx = locate(m, H, W, nongoat)
        eligible = (b8.max(-1) / 255.0) >= LINE_V
        anyc = np.zeros((H, W), bool)
        for g in goats:
            anyc |= cred[g['gi']]
        anyocc = np.zeros((H, W), bool)
        for g in goats:
            anyocc |= occ_by[g['gi']]
        for g in goats:
            anyocc |= fx[g['gi']]
        orphan = changed & ~anyc & ~anyocc & ~lm & ~nongoat
        orphan = ndi.binary_opening(orphan, iterations=1)   # 1-px AA crumbs at sprite edges
        a960 = np.asarray(A.resize((960, 540), Image.LANCZOS)).astype(np.float64) / 255
        Ls = {v: rgb2lab(sim(a960, v))[..., 0] for v in VIS}
        dmin = 1e9
        for i in range(len(goats)):
            for j in range(i + 1, len(goats)):
                dmin = min(dmin, math.hypot(goats[i]['sx'] - goats[j]['sx'], goats[i]['sy'] - goats[j]['sy']))
        crowd.append((dmin, base))
        for g in goats:
            c = cred[g['gi']]
            el = c & eligible
            hit = float((changed & el).sum()) / max(1, int(el.sum()))
            checks.append({'frame': base, 'name': g['name'], 'team': int(g['team']), 'pose': g['pose'], 'own_px': int(own[g['gi']].sum()),
                           'cred_px': int(c.sum()), 'occluded_px': int(occ_by[g['gi']].sum()), 'fx_px': int(fx[g['gi']].sum()), 'hit_rate': round(hit, 3),
                           'dmg': bool(g.get('dmg_overlay')), 'self_mod_r': g.get('self_mod', [1, 1, 1])[0]})
            cov = np.asarray(Image.fromarray((c * 255).astype(np.uint8)).resize((960, 540), Image.BOX)).astype(float) / 255
            mk = cov >= 0.6
            if mk.sum() < 8:
                continue
            pose = 'tumble' if g.get('hit') else str(g.get('pose', 'idle'))
            for v in VIS:
                vals = Ls[v][mk]
                rows.append({'frame': base, 'court': m['court'], 'name': g['name'], 'team': int(g['team']), 'pose': pose, 'vis': v,
                             'n': int(mk.sum()), 'score': float(vals.mean() + vals.std()),
                             'flash': float(g.get('self_mod', [1, 1, 1])[0]) > P4P_FLASH_R})
        checks.append({'frame': base, 'orphan_px': int(orphan.sum())})
    out = {}
    for pose in ('idle', 'squash', 'charge', 'tumble'):
        for v in VIS:
            c = [r['score'] for r in rows if r['pose'] == pose and r['vis'] == v and r['team'] == 0]
            b = [r['score'] for r in rows if r['pose'] == pose and r['vis'] == v and r['team'] == 1]
            if c and b:
                out['%s_%s' % (pose, v)] = {'gap': round(min(c) - max(b), 1), 'candy_min': round(min(c), 1), 'cobalt_max': round(max(b), 1),
                                            'n': [len(c), len(b)], 'p5_gap': round(float(np.percentile(c, 5) - np.percentile(b, 95)), 1)}
    gc = [k for k in checks if 'hit_rate' in k and k['cred_px'] >= 200]
    hr = sorted(k['hit_rate'] for k in gc)
    orph = [k for k in checks if 'orphan_px' in k]
    # P4' (prospective, DECISIONS 2026-12-06): not in hit flash, >= P4P_MIN_PX credited px at 960
    p4p, p4p_small = {}, {}
    for pose in ('idle', 'squash', 'charge'):
        for v in VIS:
            sel = [r for r in rows if r['pose'] == pose and r['vis'] == v and not r['flash']]
            big = [r for r in sel if r['n'] >= P4P_MIN_PX]
            small = [r for r in sel if r['n'] < P4P_MIN_PX]
            c = [r['score'] for r in big if r['team'] == 0]
            b = [r['score'] for r in big if r['team'] == 1]
            if c and b:
                p4p['%s_%s' % (pose, v)] = {'gap': round(min(c) - max(b), 1), 'candy_min': round(min(c), 1), 'cobalt_max': round(max(b), 1),
                                           'n': [len(c), len(b)]}
            cs = [r['score'] for r in small if r['team'] == 0]
            bs = [r['score'] for r in small if r['team'] == 1]
            p4p_small['%s_%s' % (pose, v)] = {'n': [len(cs), len(bs)], 'gap': round(min(cs) - max(bs), 1) if cs and bs else None}
    nflash = len({(r['frame'], r['name']) for r in rows if r['flash']})
    json.dump({'summary': out, 'p4prime': p4p, 'p4prime_small_reported': p4p_small, 'p4prime_flash_goat_frames': nflash,
               'rows': rows, 'checks': checks}, open(OUTJ, 'w'))
    print("P4' (no hit flash, >= %d px at 960; floor gap > 0 idle + squash all five; charge reported). flash goat-frames excluded: %d" % (P4P_MIN_PX, nflash))
    for k, v in p4p.items():
        print("  P4'", k, v, ' small (reported):', p4p_small[k])
    fl = [k for k in p4p if k.split('_')[0] in ('idle', 'squash')]
    print("P4' VERDICT:", 'PASS' if fl and all(p4p[k]['gap'] > 0 for k in fl) and len(fl) == 10 else 'FAIL')
    for k, v in out.items():
        print(k, v)
    print('LOCATOR hit rate (goats with >= 200 credited px, n=%d): min %.3f p5 %.3f median %.3f' % (
        len(hr), hr[0], hr[int(0.05 * len(hr))], hr[len(hr) // 2]))
    print('  lowest:', [(k['frame'], k['name'], k['pose'], k['hit_rate'], k['cred_px'], 'dmg' if k['dmg'] else '', round(k['self_mod_r'], 2))
                        for k in sorted(gc, key=lambda k: k['hit_rate'])[:6]])
    op = sorted(o['orphan_px'] for o in orph)
    print('ORPHAN changed px per frame: median %d max %d; worst' % (op[len(op) // 2], op[-1]),
          [(o['frame'], o['orphan_px']) for o in sorted(orph, key=lambda o: -o['orphan_px'])[:5]])
    for pose in ('idle', 'squash'):
        for v in ('normal', 'protan'):
            bc = sorted([r for r in rows if r['pose'] == pose and r['vis'] == v and r['team'] == 0], key=lambda r: r['score'])[:3]
            bb = sorted([r for r in rows if r['pose'] == pose and r['vis'] == v and r['team'] == 1], key=lambda r: -r['score'])[:3]
            print(pose, v, 'lowest CANDY', [(r['frame'], r['name'], round(r['score'], 1), r['n']) for r in bc],
                  'highest COBALT', [(r['frame'], r['name'], round(r['score'], 1), r['n']) for r in bb])
    if nov:
        os.makedirs(OVL, exist_ok=True)
        sel = [b for _, b in sorted(crowd)[:nov]]
        extra = []
        for a in sys.argv[sys.argv.index('--overlay') + 2:]:
            if a.startswith('--'):
                break
            extra.append(a)
        for base in sel + extra:
            overlay(base, meta[base])
        print('overlays ->', OVL, sel + extra)


COL = [(255, 40, 40), (40, 220, 255), (255, 230, 0), (60, 255, 60)]


def overlay(base, m):
    """per goat: [frame crop | credited px in the goat colour, MAGENTA = excluded by a goat / ring occluder, WHITE = excluded as FX /
    ball / HUD occluded (frame != goats-only twin)], 3x nearest; each tile also shows the OTHER goats' credited px in their colours (a neighbour mis-credit would show)"""
    A = Image.open('%s/%s_off.png' % (RAW, base)).convert('RGB')
    B = Image.open('%s/%s_nopack.png' % (RAW, base)).convert('RGB')
    W, H = A.size
    G = Image.open('%s/%s_goats.png' % (RAW, base)).convert('RGB')
    nongoat = np.abs(np.asarray(A).astype(np.int16) - np.asarray(G).astype(np.int16)).max(-1) > 24
    goats, cred, own, occ_by, lm, fx = locate(m, H, W, nongoat)
    arr = np.asarray(A).astype(float)
    ov = arr * 0.4
    for k, g in enumerate(goats):
        col = np.array(COL[k % 4], float)
        c = cred[g['gi']]
        ov[c] = arr[c] * 0.3 + col * 0.7
        ov[occ_by[g['gi']]] = (255, 0, 255)
        ov[fx[g['gi']]] = (255, 255, 255)
    ov = Image.fromarray(np.clip(ov, 0, 255).astype(np.uint8))
    tiles = []
    for k, g in enumerate(goats):
        x, y = int(g['sx']), int(g['sy'])
        box = (x - 75, y - 60, x + 75, y + 55)
        t = Image.new('RGB', (2 * 450 + 6, 345 + 18), (0, 0, 0))
        t.paste(A.crop(box).resize((450, 345), Image.NEAREST), (0, 18))
        t.paste(ov.crop(box).resize((450, 345), Image.NEAREST), (456, 18))
        ImageDraw.Draw(t).text((4, 3), '%s %s %s%s  credited %d  goat/ring-occluded %d  fx-occluded %d' % (
            g['name'], 'RED' if g['team'] == 0 else 'BLUE', g['pose'], ' HIT' if g.get('hit') else '', cred[g['gi']].sum(),
            occ_by[g['gi']].sum(), fx[g['gi']].sum()), fill=COL[k % 4])
        tiles.append(t)
    sheet = Image.new('RGB', (tiles[0].size[0], sum(t.size[1] + 6 for t in tiles) + 22), (0, 0, 0))
    ImageDraw.Draw(sheet).text((4, 4), base + '   left: frame (tags off)   right: credited pack px (goat colour); MAGENTA goat/ring occluded; '
                               'WHITE non-goat occluded (fx / ball / HUD)', fill=(255, 255, 255))
    yy = 22
    for t in tiles:
        sheet.paste(t, (0, yy))
        yy += t.size[1] + 6
    sheet.save('%s/%s_overlay.png' % (OVL, base))


if __name__ == '__main__':
    main()
