"""WK-244c round 3 (team jetpack, art brief docs/briefs/wk244c_team_jetpack_2026-11-22.md §4.1): per-pose JETPACK MASKS from the goat art.

Writes assets/characters/masks/bouncer_<skin>_<pose>_pack.png (8-bit greyscale, texture size, 255 = pack) for the 10 goats x idle /
squash / charge, masks/pack_median.json (median Rec.709 luma of each pack in sRGB, read by Player for the team_pack shader), the check
sheet tools/out/wk/WK-244c/pack_masks_check.png (10 x 3, mask tinted over the art), the SECOND check sheet pack_masks_check_v2.png
(only the px the shader repaints, leftover pack orange / chrome inside the pack outline in MAGENTA, paint on non-pack cells in RED) with
zoomed per-goat crops in tools/out/wk/WK-244c/pack_masks_check_v2/, and runs the SELF-CHECK (exit code 1 if any mask fails).

Rule v2 (P1 fix pass, AD grade docs/audit/2026-12-06_wk244c_p1_masks_ad.md). The art is cel-painted: every piece of hardware is a
CELL closed by the chocolate line art. So the mask is built from whole cells, never cut through one:
  1. SEED: the v1 rule (ported from the AD prototype tools/out/wk/WK-244c/jetpack_mock/packmask.py): pack colours = orange (hue 12-46,
     sat >= 0.70, v >= 0.45) or chrome (sat <= 0.16, v >= 0.30), alpha >= 0.5; connected components kept only in the pack zone (idle:
     centroid x < ball_cx - 0.55 R and max x < ball_cx - 0.05 R; squash / charge: centroid x < 0.48 W, max x < 0.62 W, centroid y <
     0.70 H); close r = 0.012 W, fill holes, clip to alpha; blobs >= 15 % orange AND >= 6 % chrome and >= 25 % of the largest.
     (v1's charge cut "nothing left of the leftmost chrome" is DROPPED: it ate the rear rings / caps; the contour test below separates
     the flame on its own.)
  2. CELLS: line art = alpha >= 0.5 and max(rgb) < LINE_V (the shader's own line test; charge also the flame-lit brown outline, hue
     <= 35 sat >= 0.55 v < WARM_LINE_V), dilated 1 px; cells = 4-connected regions of the rest. A cell's pack fraction pf = share of its px that are pack-coloured (orange hue 10-48 sat >= 0.55 v >= 0.40, sunlit
     amber hue 46-56 sat >= 0.85 v >= 0.80, neutral sat <= 0.20 v >= 0.30, or cool slate chrome shading hue 190-260 sat <= 0.45); core =
     share of vivid orange / amber / bright chrome / slate (>= 30 %); squash / charge warm cells must also be vivid (median sat >= 0.80)
     and bright (median v >= 0.70): that drops the tan hooves and the flame-lit brown outline.
  3. SELECT: cells with pf >= PF_MIN that the seed covers >= 30 %; then GROW: cells with pf >= PF_MIN reachable from the selection
     through line art only within GROW_W x W px (the next band / cap / nozzle across a thick line), inside the pack zone (max x <
     reach_x; squash / charge GROW_REACH x W, the head-end caps run past the seed's 0.62 W), never a cell larger than 6 % of the
     texture, repeated until stable; then a PIXEL grow (PIX_GROW x W) into strict pack colour touching a selected cell with no line
     between (a ring edge merged into a wool / body cell by the split). Cells with pf < PF_MIN are never painted (horns,
     wool, body, face mask). Charge: a cell must sit >= 90 % inside the goat's chocolate contour (the flame is outside it).
  4. SNAP: mask = selected cells + the 1 px fringe between them and their line + the line art between selected cells (closing limited
     to line px) + enclosed holes; the shader skips line px (max rgb < LINE_V) anyway.
  5. HAND FIXES (tools/art_pack_masks_fixes.json, texture px): "empty" ships an empty mask; "cut" polylines are drawn into the line art
     before segmentation (seals a gap where a pack cell runs into the body); "add_cell" / "drop_cell" points force a cell in / out;
     "drop_poly" polygons drop every cell mostly inside them; "add_cap" polygons add the non-flame px inside them (a flame-lit rear cap that sits outside the main contour; "cap_keep_orange": true
     also keeps the strict pack-orange rim flecks inside them); "add_poly" /
     "sub_poly" paint polygons last. Every fix is listed with the reason.

SELF-CHECK (AD acceptance: no orange or chrome left inside the pack's chocolate outline, dark line art excepted; no paint on flame,
body or horn), per mask:
  LEFT  = unmasked strict pack px (orange hue 12-46 sat >= 0.6 v >= 0.45, chrome sat <= 0.16 v >= 0.30) inside the pack envelope
          (mask closed by 0.03 W + filled, inside the goat contour) that are not part of a large non-pack cell (body / horn / wool);
          plus MISS = every px of a pack-coloured cell (150 px to 6 % of the texture, inside the contour, within 0.02 W of the mask) painted < 50 %;
          FAIL if any 8-connected blob >= LEFT_BLOB px.
  PAINT = repainted px (mask AND max(rgb) >= LINE_V) in a non-pack cell (pf < 0.45, core < 0.20 or dull; add_cell cells excepted)
          or outside the goat contour (+ add_cap caps); a small cell walled in by the pack (ring shading) is excepted; FAIL if any
          blob >= PAINT_BLOB.
  EMPTY masks: FAIL if the pack zone holds a pack-coloured cell >= 150 px that is >= 40 % bright chrome (a visible ring / cap).
  STRAY: painted islands under 8 % of the largest painted piece count as PAINT (eye whites, stitches, sparks).
PORTRAIT RULE (WK-244c kit 3 AD bust pass, docs/audit/2026-12-06_wk244c_kit3_ad_shipped.md 'bust / tray pack pass'): pose 'portrait'
= the lobby bust art assets/ui/portraits/portrait_<name>.png. Same colour / cell / grow / snap rule as idle (no vivid-only cell test, no
contour test, no y cut), pack zone = the cells behind the ball: seed centroid x < PORTRAIT_ZONE[0] x W, max x < PORTRAIT_ZONE[1] x W.
Writes assets/ui/portraits/masks/portrait_<name>_pack.png + masks/portrait_pack.json ({name: {pack_median, ball_frac}}; ball_frac =
the band unit D / texture width, court-matched: the idle sprite's D scaled by sqrt(bust pack area / idle pack area), so the D rule
0.09 / 0.13 x D puts as many stripes on a bust tank as on the same tank on court) and the check sheets tools/out/wk/WK-244c/portrait_masks_check.png (mask
tinted over the art) + portrait_masks_check_v2.png (self-check view). Hand fixes key 'portrait_<name>' in the same fixes file.
Usage: python tools/art_pack_masks.py [--force] [--only skin_pose,...]
       python tools/art_pack_masks.py --portraits
"""
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'assets', 'characters', 'masks')
FIXES = os.path.join(ROOT, 'tools', 'art_pack_masks_fixes.json')
OUTDIR = os.path.join(ROOT, 'tools', 'out', 'wk', 'WK-244c')
SHEET = os.path.join(OUTDIR, 'pack_masks_check.png')
SHEET2 = os.path.join(OUTDIR, 'pack_masks_check_v2.png')
CROPS2 = os.path.join(OUTDIR, 'pack_masks_check_v2')
SKINS = ['pink', 'orange', 'wine', 'yellow', 'purple', 'blue', 'green', 'aqua', 'pine', 'indigo']   # select-bar-ish order for the sheet
NAMES = {'pink': 'POGO', 'orange': 'BILLY', 'wine': 'IMP', 'yellow': 'PUFF', 'purple': 'VEX', 'blue': 'BUTCH', 'green': 'ZIGGY',
         'aqua': 'CHIVO', 'pine': 'GRIT', 'indigo': 'MOPE'}
POSES = ['idle', 'squash', 'charge']
FRAMING = {  # PlayerIdentity.SKIN_FRAMING: ball_center (frac of the texture), ball_frac (ball width / texture width)
    'pink': ((0.606, 0.488), 0.717), 'blue': ((0.630, 0.494), 0.688), 'green': ((0.627, 0.549), 0.727),
    'yellow': ((0.583, 0.499), 0.755), 'purple': ((0.629, 0.623), 0.655), 'orange': ((0.634, 0.562), 0.643),
    'indigo': ((0.595, 0.514), 0.700), 'wine': ((0.621, 0.520), 0.648), 'pine': ((0.610, 0.514), 0.688),
    'aqua': ((0.643, 0.510), 0.684)}
PORTRAITS = os.path.join(ROOT, 'assets', 'ui', 'portraits')
PORTRAIT_OUT = os.path.join(PORTRAITS, 'masks')
PORTRAIT_SHEET = os.path.join(OUTDIR, 'portrait_masks_check.png')
PORTRAIT_SHEET2 = os.path.join(OUTDIR, 'portrait_masks_check_v2.png')
PORTRAIT_ZONE = (0.40, 0.55)   # portrait pack zone: seed blob centroid x < 0.40 W, max x < 0.55 W (the pack sits behind the ball, left)
HAND_EDITED_FILES = []   # file names hand-painted in an editor after generation (never regenerated); none: fixes live in FIXES
WARM_LINE_V = 0.52       # charge only: flame-lit outline (hue <= 35, sat >= 0.55, darker than this) also counts as line art
LINE_V = 0.30            # = Tuning.wk244_pack_line_v (the shader keeps px darker than this)
PF_MIN = 0.60            # a cell is pack hardware if >= 60 % of it is pack-coloured
CORE_MIN = 0.30          # ... and >= 30 % of it vivid pack orange / bright chrome / cool chrome shading (drops hooves)
GROW_REACH = 0.70        # squash / charge: grown cells may reach this x W (seed zone stays at 0.62 W)
PIX_GROW = 0.012         # pixel grow into strict pack colour, x W px
GROW_W = 0.014           # grow across line art up to this x W px
LEFT_BLOB = 40           # self-check: an unpainted pack blob this big (tex px) fails
PAINT_BLOB = 40          # self-check: a painted non-pack blob this big fails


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
    if pose == 'portrait':
        return np.asarray(Image.open(os.path.join(PORTRAITS, 'portrait_%s.png' % NAMES[skin].lower())).convert('RGBA')).astype(np.float64) / 255
    return np.asarray(Image.open(os.path.join(ROOT, 'assets', 'characters', 'bouncer_%s_%s.png' % (skin, pose))).convert('RGBA')).astype(np.float64) / 255


def load_fixes():
    return json.load(open(FIXES)) if os.path.exists(FIXES) else {}


def close_fill(keep, solid, W):
    rad = max(3, int(round(0.012 * W)))
    st = ndi.generate_binary_structure(2, 1)
    m = ndi.binary_closing(keep, structure=st, iterations=rad)
    return ndi.binary_fill_holes(m) & solid


def zone(skin, pose, W):
    if pose == 'portrait':
        return PORTRAIT_ZONE[0] * W, PORTRAIT_ZONE[1] * W
    if pose == 'idle':
        (bcx, bcy), bf = FRAMING[skin]
        cx, R = bcx * W, bf * W * 0.5
        return cx - 0.55 * R, cx - 0.05 * R
    return 0.48 * W, 0.62 * W


def poly_mask(H, W, pts, width=0):
    img = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(img)
    pts = [tuple(p) for p in pts]
    if width:
        d.line(pts, fill=255, width=width)
    else:
        d.polygon(pts, fill=255)
    return np.asarray(img) >= 128


class Art:
    """Colour classes, line art, cells and per-cell stats of one texture (shared by the generator and the self-check)."""

    def __init__(self, skin, pose, fix):
        self.skin, self.pose = skin, pose
        self.im = im = load(skin, pose)
        self.H, self.W = H, W = im.shape[:2]
        self.a = im[..., 3]
        self.h, self.s, self.v = h, s, v = hsv(im)
        self.solid = solid = self.a >= 0.5
        self.orange_seed = (h >= 12) & (h <= 46) & (s >= 0.70) & (v >= 0.45)
        self.chrome_seed = (s <= 0.16) & (v >= 0.30)
        self.orange_strict = solid & (h >= 12) & (h <= 46) & (s >= 0.60) & (v >= 0.45)
        self.chrome_strict = solid & (s <= 0.16) & (v >= 0.30)
        # the head-end caps' sunlit top runs to a vivid yellow-orange (hue 46-56, sat >= 0.85): pack, not wool / horn / flame
        self.amber = amber = (h > 46) & (h <= 56) & (s >= 0.85) & (v >= 0.80)
        packc = ((h >= 10) & (h <= 48) & (s >= 0.55) & (v >= 0.40)) | ((s <= 0.20) & (v >= 0.30)) | \
                ((h >= 190) & (h <= 260) & (s <= 0.45) & (v >= 0.25)) | amber
        self.line = line = solid & (v < LINE_V)
        if pose == 'charge':
            # the flame lights the rear outline: chocolate turned brown-orange (still dark, saturated, warm); count it as line art so
            # the rear ring / cap is closed off from the flame
            line = line | (solid & (h <= 35) & (s >= 0.55) & (v < WARM_LINE_V))
            self.line = line
        for pl in fix.get('cut', []):
            line = line | poly_mask(H, W, pl[1:], width=int(pl[0]))
        self.line_cut = line
        self.lineD = lineD = ndi.binary_dilation(line, iterations=1)
        self.lab, self.n = lab, n = ndi.label(solid & ~lineD)
        idx = np.arange(n + 1)
        self.cnt = ndi.sum(np.ones((H, W)), lab, idx)
        self.pf = ndi.sum(packc & solid, lab, idx) / np.maximum(self.cnt, 1)
        self.pf[0] = 0
        # core = the vivid pack orange / bright chrome / cool chrome shading; hooves, horns and wool share pack-ish hues but not this
        core = self.orange_seed | self.chrome_seed | amber | ((h >= 190) & (h <= 260) & (s <= 0.45) & (v >= 0.25))
        self.core = ndi.sum(core & solid, lab, idx) / np.maximum(self.cnt, 1)
        self.core[0] = 0
        # squash / charge: a warm cell (< 20 % chrome) is pack paint only if it is vivid: median sat >= 0.80 (pack orange ~1.0; the tan
        # hooves under the pack 0.6-0.7); cool slate cells are the chrome's shading and stay in
        self.chf = ndi.sum(self.chrome_seed & solid, lab, idx) / np.maximum(self.cnt, 1)
        self.msat = np.asarray(ndi.median(s, lab, idx)) if n else np.zeros(1)
        self.mhue = np.asarray(ndi.median(h, lab, idx)) if n else np.zeros(1)
        # ... and bright: median v >= 0.70 (the flame-lit brown outline next to a rear ring is ~0.6)
        self.mval = np.asarray(ndi.median(v, lab, idx)) if n else np.zeros(1)
        self.dull = (self.chf < 0.20) & ((self.msat < 0.80) | (self.mval < 0.70)) & (self.mhue <= 70) & (pose not in ('idle', 'portrait'))
        self.dull[0] = False
        # the goat's chocolate contour (the flame trail and loose sparks sit outside it)
        self.inside = ndi.binary_fill_holes(ndi.binary_dilation(self.line, iterations=2))
        # hand-declared rear caps (AD: paint the cap up to where the flame starts): inside each polygon every px that is not flame
        # (flame = yellow hue 42-70 and bright, or pale / white-hot), opened 1 px, plus its enclosed holes (the rivet)
        self.caps = np.zeros((H, W), bool)
        flame = ((h > 42) & (h < 70) & (v > 0.6)) | ((s < 0.45) & (v > 0.8))
        for pl in fix.get('add_cap', []):
            pm = poly_mask(H, W, pl)
            cap = ndi.binary_opening(pm & ~flame & solid, iterations=1)
            if fix.get('cap_keep_orange'):
                # opt-in per entry: the cap's flame-lit rim flecks (strict pack orange, hue <= 46) stay in even where the flame test
                # (hue > 42) or the 1 px opening would drop them (MOPE charge, AD re-grade v2 F2)
                cap |= pm & self.orange_strict
            self.caps |= ndi.binary_fill_holes(cap | (pm & self.inside & solid)) & pm
        self.inside |= self.caps
        self.cin = ndi.sum(self.inside, lab, idx) / np.maximum(self.cnt, 1)
        sl = ndi.find_objects(lab)
        self.cmaxx = np.zeros(n + 1)
        self.cminy = np.zeros(n + 1)
        for i, o in enumerate(sl, start=1):
            if o is not None:
                self.cmaxx[i] = o[1].stop - 1
                self.cminy[i] = o[0].start

    def cell_at(self, x, y):
        """the cell under (x, y), or the nearest cell px within 6 px (points may land on a line)"""
        i = self.lab[y, x]
        if i:
            return i
        y0, y1, x0, x1 = max(0, y - 6), min(self.H, y + 7), max(0, x - 6), min(self.W, x + 7)
        sub = self.lab[y0:y1, x0:x1]
        ys, xs = np.nonzero(sub)
        if not len(ys):
            return 0
        k = np.argmin((ys + y0 - y) ** 2 + (xs + x0 - x) ** 2)
        return sub[ys[k], xs[k]]


def seed_mask(art):
    """the v1 rule (AD prototype port) without the charge chrome cut"""
    H, W, pose, skin = art.H, art.W, art.pose, art.skin
    cand = art.solid & (art.orange_seed | art.chrome_seed)
    zone_x, reach_x = zone(skin, pose, W)
    lab, n = ndi.label(cand)
    keep = np.zeros_like(cand)
    if n:
        sl = ndi.find_objects(lab)
        cnt = ndi.sum(np.ones((H, W)), lab, np.arange(1, n + 1))
        yy, xx = np.mgrid[0:H, 0:W]
        cx = ndi.sum(xx, lab, np.arange(1, n + 1)) / np.maximum(cnt, 1)
        cy = ndi.sum(yy, lab, np.arange(1, n + 1)) / np.maximum(cnt, 1)
        for i in range(n):
            if cnt[i] < 0.00015 * W * H or cx[i] > zone_x or sl[i][1].stop - 1 > reach_x:
                continue
            if pose not in ('idle', 'portrait') and cy[i] > 0.70 * H:
                continue
            keep |= lab == i + 1
    m = close_fill(keep, art.solid, W)
    if pose == 'charge':
        m &= ndi.binary_erosion(art.inside, iterations=1) | (art.line & m)
    lab2, n2 = ndi.label(m)
    good = []
    for i in range(1, n2 + 1):
        c = lab2 == i
        k = c.sum()
        if (c & art.orange_seed).sum() / k >= 0.15 and (c & art.chrome_seed).sum() / k >= 0.06:
            good.append((k, c))
    m = np.zeros_like(m)
    if good:
        big = max(g[0] for g in good)
        for k, c in good:
            if k >= 0.25 * big:
                m |= c
    return m


def pack_mask(skin, pose, fixes=None):
    key = '%s_%s' % (skin, pose)
    fix = (fixes if fixes is not None else load_fixes()).get(key, {})
    art = Art(skin, pose, fix)
    H, W = art.H, art.W
    if fix.get('empty'):
        return np.zeros((H, W), bool), art
    seed = seed_mask(art)
    if 'seed_poly' in fix:   # a hand seed region (replaces the v1 seed where the zone rule misses the pack)
        seed = np.zeros((H, W), bool)
        for pl in fix['seed_poly']:
            seed |= poly_mask(H, W, pl)
    lab, n = art.lab, art.n
    _, reach_x = zone(skin, pose, W)
    cov = ndi.sum(seed, lab, np.arange(n + 1)) / np.maximum(art.cnt, 1)
    if pose not in ('idle', 'portrait'):
        reach_x = GROW_REACH * W   # the head-end caps run past the seed's 0.62 W
    ok = (art.pf >= PF_MIN) & (art.core >= CORE_MIN) & ~art.dull & (art.cnt <= 0.06 * W * H) & (art.cmaxx <= reach_x)
    if pose == 'charge':
        ok &= art.cin >= 0.90
    ok[0] = False
    forced_out = set(art.cell_at(int(x), int(y)) for x, y in fix.get('drop_cell', []))
    forced_in = set(art.cell_at(int(x), int(y)) for x, y in fix.get('add_cell', []))
    for i in forced_out:
        ok[i] = False
    for pl in fix.get('drop_poly', []):   # every cell mostly inside the polygon is not pack (CHIVO's stitches)
        inp = ndi.sum(poly_mask(H, W, pl), lab, np.arange(n + 1)) / np.maximum(art.cnt, 1)
        ok &= ~(inp >= 0.5)
    sel = ok & (cov >= 0.30)
    for i in forced_in:
        if i:
            sel[i] = True
    lineany = art.lineD | art.line_cut
    g = max(3, int(round(GROW_W * W)))
    for _ in range(6):
        cur = sel[lab]
        reach = ndi.binary_dilation(cur, iterations=g, mask=cur | lineany)
        reach = ndi.binary_dilation(reach, iterations=1)
        touched = np.unique(lab[reach])
        new = [i for i in touched if i and ok[i] and not sel[i]]
        if not new:
            break
        sel[new] = True
    cur = sel[lab]
    # pixel grow: strict pack-coloured px touching a selected cell WITHOUT a line between (a ring edge or cap sliver that the cell
    # split merged into a neighbouring wool / body cell); lines are not pack-coloured, so this never crosses the outline
    strict = ((art.orange_strict & (art.v >= 0.70)) | art.chrome_strict) & ndi.binary_erosion(art.inside, iterations=1)
    cur = cur | ndi.binary_dilation(cur, iterations=max(3, int(round(PIX_GROW * W))), mask=cur | strict)
    # snap: the 1 px fringe, the line art between selected cells (closing limited to line px), enclosed holes
    m = cur | (ndi.binary_dilation(cur, iterations=2) & lineany)
    r = max(3, int(round(0.008 * W)))
    closed = ndi.binary_closing(m, iterations=r)
    m = m | (closed & lineany)
    filled = ndi.binary_fill_holes(m)
    holes = filled & ~m
    hl, hn = ndi.label(holes)
    for i in range(1, hn + 1):
        c = hl == i
        cells = np.unique(lab[c])
        bad = [k for k in cells if k and art.pf[k] < 0.45 and art.cnt[k] > 150]
        if not bad:
            m |= c
    m |= art.caps
    for pl in fix.get('add_poly', []):
        m |= poly_mask(H, W, pl)
    for pl in fix.get('sub_poly', []):
        m &= ~poly_mask(H, W, pl)
    return m & art.solid, art


def self_check(m, art, fix):
    """AD acceptance on one mask -> dict(ok, left, left_blob, paint, paint_blob, left_px mask, paint_px mask, note)"""
    H, W = art.H, art.W
    rep = m & (art.v >= LINE_V) & art.solid
    res = {'npx': int(m.sum()), 'rep': int(rep.sum())}
    if fix.get('empty'):
        # the pack would show as chrome-ring / cap cells in the pack zone (PUFF's wool and the hooves share the orange hue, so orange
        # alone can't tell): FAIL if any zone cell >= 150 px is pack-coloured and >= 40 % bright chrome
        zx, rx = zone(art.skin, art.pose, W)
        chf = ndi.sum(art.chrome_seed & art.solid, art.lab, np.arange(art.n + 1)) / np.maximum(art.cnt, 1)
        hits = [i for i in range(1, art.n + 1) if art.cnt[i] >= 150 and art.pf[i] >= PF_MIN and chf[i] >= 0.40 and art.cmaxx[i] <= rx]
        big = int(max([art.cnt[i] for i in hits])) if hits else 0
        res.update(ok=not hits and not m.any(), left=0, left_blob=big, paint=0, paint_blob=0, left_px=np.isin(art.lab, hits),
                   paint_px=np.zeros((H, W), bool), note='EMPTY (zone chrome cells %d, max %d px)' % (len(hits), big))
        return res
    lab = art.lab
    r = max(4, int(round(0.03 * W)))
    env = ndi.binary_fill_holes(ndi.binary_closing(ndi.binary_dilation(m, iterations=2), iterations=r)) & art.inside
    bigbad = (art.pf < 0.45) & (art.cnt > 2000)
    bigbad[0] = False
    left = env & ~m & (art.v >= LINE_V) & (art.orange_strict | art.chrome_strict) & ~bigbad[lab]
    # MISS: a whole pack-coloured cell (>= 150 px) inside the goat contour within 0.02 W of the mask but < 50 % painted
    near = ndi.distance_transform_edt(~m) <= 0.02 * W
    idx = np.arange(art.n + 1)
    cov = ndi.sum(m, lab, idx) / np.maximum(art.cnt, 1)
    nr = ndi.sum(near, lab, idx) / np.maximum(art.cnt, 1)
    dropped = np.zeros(art.n + 1, bool)
    for pl in fix.get('drop_poly', []):
        dropped |= ndi.sum(poly_mask(H, W, pl), lab, idx) / np.maximum(art.cnt, 1) >= 0.5
    miss = (art.pf >= 0.5) & (art.core >= 0.25) & ~art.dull & (art.cnt >= 150) & (art.cnt <= 0.06 * W * H) & (cov < 0.5) & (nr > 0) & (art.cin >= 0.5) & ~dropped
    miss[0] = False
    left |= miss[lab] & ~m & (art.v >= LINE_V)
    left &= ~art.line          # line art is excepted (charge: includes the flame-lit brown outline)
    if fix.get('drop_cell'):   # hand-declared NON-pack cells (listed with the reason in the fixes file) are not leftovers either
        left &= ~np.isin(lab, [art.cell_at(int(x), int(y)) for x, y in fix['drop_cell']])
    nonpack = (art.pf < 0.45) | (art.core < 0.20) | art.dull
    for x, y in fix.get('add_cell', []):   # hand-declared pack cells (listed with the reason in the fixes file)
        nonpack[art.cell_at(int(x), int(y))] = False
    nonpack[0] = False
    paint = rep & (nonpack[lab] | ~art.inside)
    # stray islands: a painted piece (closed by 0.012 W) under 8 % of the largest piece is not the pack (eye whites, stitches, sparks)
    cl = ndi.binary_closing(m, iterations=max(3, int(round(0.012 * W))))
    il, inn = ndi.label(cl | m)
    if inn > 1:
        isz = ndi.sum(m, il, np.arange(1, inn + 1))
        small = [k + 1 for k in range(inn) if isz[k] < 0.08 * isz.max()]
        paint |= rep & np.isin(il, small)
    # a small cell walled in by the pack (a ring's dark shading band: every px around it is mask or line art) is part of that hardware
    for k in np.unique(lab[paint]):
        if k and art.cnt[k] < 400:
            c = lab == k
            ring = ndi.binary_dilation(c, iterations=3) & ~c
            if (ring & ~(m | art.line)).sum() <= 0.05 * ring.sum():
                paint &= ~c
    paint &= lab > 0          # px on the line fringe belong to no cell: judged by the cells around them
    st8 = np.ones((3, 3))

    def blobmax(x):
        l, k = ndi.label(x, structure=st8)
        return int(max(ndi.sum(x, l, np.arange(1, k + 1)))) if k else 0
    lb, pb = blobmax(left), blobmax(paint)
    res.update(ok=lb < LEFT_BLOB and pb < PAINT_BLOB and m.any(), left=int(left.sum()), left_blob=lb, paint=int(paint.sum()),
               paint_blob=pb, left_px=left, paint_px=paint, note='')
    return res


def v2_view(art, m, chk):
    """only the px the shader repaints (team-green), the rest of the goat greyed; leftover pack px MAGENTA, paint on non-pack RED"""
    im, a = art.im, art.a
    bg = np.array([0.16, 0.16, 0.19])
    rgb = im[..., :3] * a[..., None] + bg * (1 - a[..., None])
    grey = rgb.mean(-1, keepdims=True) * 0.55 + bg * 0.45
    out = grey * a[..., None] + bg * (1 - a[..., None])
    line = art.solid & (art.v < LINE_V)
    out[line] = rgb[line]
    rep = m & (art.v >= LINE_V) & art.solid
    out[rep] = np.array([0.10, 0.85, 0.45]) * (0.55 + 0.45 * art.v[rep, None])
    lp = ndi.binary_dilation(chk['left_px'], iterations=2)
    pp = ndi.binary_dilation(chk['paint_px'], iterations=2)
    out[lp] = np.array([1.0, 0.0, 1.0])
    out[pp] = np.array([1.0, 0.1, 0.0])
    return Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))


def main():
    force = '--force' in sys.argv
    only = None
    if '--only' in sys.argv:
        only = set(sys.argv[sys.argv.index('--only') + 1].split(','))
    fixes = load_fixes()
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(CROPS2, exist_ok=True)
    mpath = os.path.join(OUT, 'pack_median.json')
    med = json.load(open(mpath)) if os.path.exists(mpath) else {}
    rows, rows2, report = [], [], []
    nfail = 0
    for pose in POSES:
        row, row2 = [], []
        for sk in SKINS:
            key = '%s_%s' % (sk, pose)
            fn = 'bouncer_%s_pack.png' % key
            path = os.path.join(OUT, fn)
            fix = fixes.get(key, {})
            if only is not None and key not in only:
                m = np.asarray(Image.open(path).convert('L')) >= 128
                art = Art(sk, pose, fix)
            elif fn in HAND_EDITED_FILES and os.path.exists(path) and not force:
                m = np.asarray(Image.open(path).convert('L')) >= 128
                art = Art(sk, pose, fix)
            else:
                m, art = pack_mask(sk, pose, fixes)
                Image.fromarray((m * 255).astype(np.uint8), 'L').save(path)
            im = art.im
            luma = im[..., 0] * 0.2126 + im[..., 1] * 0.7152 + im[..., 2] * 0.0722
            med[key] = round(float(np.median(luma[m])), 4) if m.any() else 0.5
            chk = self_check(m, art, fix)
            nfail += 0 if chk['ok'] else 1
            line = '%-14s %-6s %s  px %6d  repaint %6d  LEFT %5d (max blob %4d)  PAINT %5d (max blob %4d) %s' % (
                key, NAMES[sk], 'PASS' if chk['ok'] else 'FAIL', chk['npx'], chk['rep'], chk['left'], chk['left_blob'],
                chk['paint'], chk['paint_blob'], chk['note'])
            print(line)
            report.append(line)
            vis = (im[..., :3] * 255).astype(np.uint8).copy()
            vis[m] = (0.35 * vis[m] + 0.65 * np.array([0, 255, 120])).astype(np.uint8)
            t = Image.fromarray(vis).convert('RGBA')
            t.putalpha(Image.fromarray((im[..., 3] * 255).astype(np.uint8)))
            t.thumbnail((290, 210))
            row.append((sk, pose, int(m.sum()), t, chk))
            v2 = v2_view(art, m, chk)
            # zoomed crop: the pack's bounding box (or the zone for an empty mask) + margin, at native px x 2 (cap 900 wide)
            ys, xs = np.nonzero(m | chk['left_px'] | chk['paint_px'])
            if len(xs):
                x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
            else:
                x0, x1, y0, y1 = 0, int(0.62 * art.W), 0, art.H - 1
            pad = 24
            box = (max(0, x0 - pad), max(0, y0 - pad), min(art.W, x1 + pad), min(art.H, y1 + pad))
            cz = v2.crop(box)
            sc = min(2.0, 900.0 / cz.size[0])
            cz = cz.resize((int(cz.size[0] * sc), int(cz.size[1] * sc)), Image.NEAREST)
            ca = Image.fromarray((np.clip(im[..., :3] * art.a[..., None] + 0.16 * (1 - art.a[..., None]), 0, 1) * 255).astype(np.uint8)).crop(box)
            ca = ca.resize(cz.size, Image.LANCZOS)
            pair = Image.new('RGB', (cz.size[0] * 2 + 12, cz.size[1] + 22), (40, 40, 48))
            pair.paste(ca, (0, 22))
            pair.paste(cz, (cz.size[0] + 12, 22))
            ImageDraw.Draw(pair).text((6, 5), '%s %s %s  box x %d-%d y %d-%d  x%.2f   %s' % (
                NAMES[sk], key, 'PASS' if chk['ok'] else 'FAIL', box[0], box[2], box[1], box[3], sc,
                'magenta = pack orange/chrome left  red = paint on non-pack'), fill=(255, 240, 200))
            pair.save(os.path.join(CROPS2, '%s.png' % key))
            t2 = v2.copy()
            t2.thumbnail((290, 210))
            row2.append((sk, pose, t2, chk))
        rows.append(row)
        rows2.append(row2)
    json.dump(med, open(mpath, 'w'), indent=1, sort_keys=True)
    sheet = Image.new('RGBA', (10 * 300, 3 * 236), (70, 70, 80, 255))
    d = ImageDraw.Draw(sheet)
    for j, row in enumerate(rows):
        for i, (sk, pose, npx, t, chk) in enumerate(row):
            sheet.alpha_composite(t, (i * 300 + 5, j * 236 + 5))
            d.text((i * 300 + 8, j * 236 + 218), '%s %s  %s' % (sk, pose, 'EMPTY' if npx == 0 else '%d px' % npx), fill=(255, 244, 230, 255))
    sheet.save(SHEET)
    sheet2 = Image.new('RGB', (10 * 300, 3 * 236 + 30), (40, 40, 48))
    d2 = ImageDraw.Draw(sheet2)
    d2.text((8, 8), 'WK-244c pack masks v2: GREEN = px the shader repaints (mask AND max(rgb) >= %.2f); MAGENTA = pack orange / chrome '
                    'left inside the pack outline; RED = paint on a non-pack cell / flame. Self-check %d / 30 pass.' % (LINE_V, 30 - nfail),
            fill=(255, 240, 200))
    for j, row in enumerate(rows2):
        for i, (sk, pose, t, chk) in enumerate(row):
            sheet2.paste(t, (i * 300 + 5, 30 + j * 236 + 5))
            d2.text((i * 300 + 8, 30 + j * 236 + 218), '%s %s %s  L%d P%d %s' % (
                NAMES[sk], pose, 'PASS' if chk['ok'] else 'FAIL', chk['left_blob'], chk['paint_blob'],
                'EMPTY' if chk['npx'] == 0 else ''), fill=(140, 255, 160) if chk['ok'] else (255, 90, 90))
    sheet2.save(SHEET2)
    open(os.path.join(CROPS2, 'self_check.txt'), 'w').write('\n'.join(report) + '\nSELF-CHECK %d / 30 pass\n' % (30 - nfail))
    print('masks ->', OUT, '| sheets ->', SHEET, SHEET2, '| crops ->', CROPS2)
    print('SELF-CHECK %d / 30 pass' % (30 - nfail))
    if nfail and only is None:
        sys.exit(1)


def portrait_ball_frac(sk, art, m):
    """the bust's band unit D as a share of the portrait width, COURT-MATCHED: the idle sprite's D (FRAMING ball_frac x W) scaled by
    sqrt(portrait pack area / idle pack area), so a bust tank carries as many stripes as the same tank on court (a direct ball fit on
    the portraits is unreliable: the pack hides the ball's left edge and arms / horns / feet break the right and bottom)"""
    mi = np.asarray(Image.open(os.path.join(OUT, 'bouncer_%s_idle_pack.png' % sk)).convert('L')) >= 128
    if not mi.any() or not m.any():
        return 0.65
    d_idle = FRAMING[sk][1] * mi.shape[1]
    return float(d_idle * np.sqrt(m.sum() / mi.sum()) / art.W)


def portraits_main():
    fixes = load_fixes()
    os.makedirs(PORTRAIT_OUT, exist_ok=True)
    data, tiles, nfail = {}, [], 0
    for sk in SKINS:
        name = NAMES[sk].lower()
        key = 'portrait_%s' % name
        fix = fixes.get(key, {})
        m, art = pack_mask(sk, 'portrait', {sk + '_portrait': fix})
        Image.fromarray((m * 255).astype(np.uint8), 'L').save(os.path.join(PORTRAIT_OUT, 'portrait_%s_pack.png' % name))
        im = art.im
        luma = im[..., 0] * 0.2126 + im[..., 1] * 0.7152 + im[..., 2] * 0.0722
        bf = portrait_ball_frac(sk, art, m)
        data[name] = {'pack_median': round(float(np.median(luma[m])), 4) if m.any() else 0.5, 'ball_frac': round(bf, 4)}
        chk = self_check(m, art, fix)
        nfail += 0 if chk['ok'] else 1
        print('%-8s %-6s %s  px %6d  repaint %6d  LEFT %5d (max blob %4d)  PAINT %5d (max blob %4d)  ball_frac %.3f  median %.3f' % (
            key, NAMES[sk], 'PASS' if chk['ok'] else 'FAIL', chk['npx'], chk['rep'], chk['left'], chk['left_blob'], chk['paint'],
            chk['paint_blob'], bf, data[name]['pack_median']))
        bg = np.array([0.45, 0.62, 0.80])
        a = art.a[..., None]
        rgb = im[..., :3] * a + bg * (1 - a)
        rep = m & (art.v >= LINE_V) & art.solid
        rgb[rep] = rgb[rep] * 0.35 + np.array([0.0, 1.0, 0.47]) * 0.65
        t = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8))
        t.thumbnail((380, 380), Image.LANCZOS)
        v2 = v2_view(art, m, chk)
        v2.thumbnail((380, 380), Image.LANCZOS)
        tiles.append((sk, t, v2, chk))
    json.dump(data, open(os.path.join(PORTRAIT_OUT, 'portrait_pack.json'), 'w'), indent=1, sort_keys=True)
    for path, k in ((PORTRAIT_SHEET, 1), (PORTRAIT_SHEET2, 2)):
        sheet = Image.new('RGB', (5 * 390 + 10, 2 * 410 + 40), (40, 40, 48))
        d = ImageDraw.Draw(sheet)
        d.text((10, 10), ('WK-244c bust pack masks: GREEN = px the team_pack shader repaints on the lobby bust' if k == 1 else
                          'WK-244c bust pack masks v2: GREEN = repainted; MAGENTA = pack orange / chrome left; RED = paint on non-pack') +
               '   self-check %d / 10 pass' % (10 - nfail), fill=(255, 240, 200))
        for i, (sk, t, v2, chk) in enumerate(tiles):
            x, y = 10 + (i % 5) * 390, 40 + (i // 5) * 410
            sheet.paste(t if k == 1 else v2, (x, y))
            d.text((x + 4, y + 386), '%s %s  L%d P%d' % (NAMES[sk], 'PASS' if chk['ok'] else 'FAIL', chk['left_blob'], chk['paint_blob']),
                   fill=(140, 255, 160) if chk['ok'] else (255, 90, 90))
        sheet.save(path)
    print('portrait masks ->', PORTRAIT_OUT, '| sheets ->', PORTRAIT_SHEET, PORTRAIT_SHEET2)
    print('PORTRAIT SELF-CHECK %d / 10 pass' % (10 - nfail))
    if nfail:
        sys.exit(1)


if __name__ == '__main__':
    if '--portraits' in sys.argv:
        portraits_main()
    else:
        main()
