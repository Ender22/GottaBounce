"""WK-244c round-3 blind set 3v2 (brief docs/briefs/wk244c_team_jetpack_2026-11-22.md 5.2; protocol as blind3 / round 2), from a fresh
live capture made by p4fix_capture.py (the blind3 capture_b.py lineage: same courts LONG HAUL / THE BOX / BEACH / MINEFIELD, sets
C / M / Z / Zd, scrum + tumble + charge, tags-OFF paused frames at 1920x1080) on the final masks (c51bb4d) + the dmg tint (6aad7f0).
Image pipeline = blind3's build_blind.py: 960x540 LANCZOS, five folders (Machado 2009 severity 1.0 matrices, grey = Rec.709 luminance),
JPEG q93, salted-hash ids (no court / coding in the name).
Out (no answers in the blind folder):
  tools/out/wk/WK-244c/blind3v2/tags_off/{normal,grey,deutan,protan,tritan}/<id>.jpg
  tools/out/wk/WK-244c/blind3v2/PROBES.json   id -> goat probe points [[x, y], ...] in 960x540 px, sorted left->right (no team, no name)
  tools/out/wk/WK-244c/blind3v2/README.txt    the neutral task text (5.2: no stripes / colours mentioned)
  tools/out/wk/WK-244c/blind3v2_keys/KEY.json id -> frame, court, coding, kind, side_separable, forced, seed, goats [{x, y, name, team,
                                              thick_side, pack_group, pose, hit, hitstun}] (same order as PROBES)
  tools/out/wk/WK-244c/blind3v2_keys/KEY.csv  one row per goat: id, frame, court, coding, kind, x960, y540, goat, team, pack_group, pose,
                                              side_separable, forced, hitstun (1 / 0)
side_separable (per frame) = the two teams are split by court side: every RED probe left of every BLUE probe, or the reverse (the
scorers' 'nonsep' = not split). pack_group = the team's jetpack (CANDY = RED, COBALT = BLUE; the grey grouping key).
Usage: python build_blind3v2.py [--raw b_raw8_blind]"""
import json, os, hashlib, csv, sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cvd import M as CVD_M  # noqa  (Machado 2009 severity 1.0, the WK-241g matrices)

ROOT = 'D:/Projects/GottaBounce'
RAW = ROOT + '/tools/out/wk/WK-244c_data/' + (sys.argv[sys.argv.index('--raw') + 1] if '--raw' in sys.argv else 'b_raw8_blind')
OUT = ROOT + '/tools/out/wk/WK-244c/blind3v2'
KEYD = ROOT + '/tools/out/wk/WK-244c/blind3v2_keys'
SALT = 'wk244c-blind3v2-2026-12-06'
VIS = ['normal', 'grey', 'deutan', 'protan', 'tritan']


def lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def delin(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def sim(img, v):
    a = np.asarray(img, dtype=np.float64)[..., :3] / 255.0
    if v == 'normal':
        return img
    l = lin(a)
    if v == 'grey':
        y = l @ np.array([0.2126, 0.7152, 0.0722])
        o = np.stack([y, y, y], -1)
    else:
        o = l @ CVD_M[v].T
    return Image.fromarray((delin(o) * 255.0 + 0.5).astype(np.uint8))


README_LINES = [
    'Blind team-read set 3v2. Do NOT open ../blind3v2_keys.',
    'Each image is one frame of a 2-versus-2 match at couch scale (960x540). There are two teams. Name tags are hidden.',
    'PROBES.json lists, per image id, the screen points (x, y in 960x540 px, left to right) where a goat is.',
    'Folders tags_off/normal, deutan, protan, tritan (vision simulations, Machado 2009 severity 1.0): one look, no zoom, for each',
    'probe point say which side that goat is on: RED or BLUE. Answer JSON: {"<id>": ["RED", "BLUE", ...]} in PROBES order.',
    'Folder tags_off/grey (Rec.709 luminance): which goats wear the same jetpack? Answer A or B per goat (scored as a grouping).',
    'Answer every probe; "?" only if you truly cannot tell.',
    'Note: the scoreboard reads "TO 99" in these captures (a capture setting); ignore it.',
]


def main():
    meta = json.load(open(RAW + '/meta.json'))
    for v in VIS:
        os.makedirs('%s/tags_off/%s' % (OUT, v), exist_ok=True)
    os.makedirs(KEYD, exist_ok=True)
    probes, key, rows = {}, {}, []
    counts = {v: 0 for v in VIS}
    for base, m in sorted(meta.items()):
        src = '%s/%s_off.png' % (RAW, base)
        if not os.path.exists(src):
            continue
        fid = hashlib.sha1((SALT + base).encode()).hexdigest()[:8]
        goats = []
        for g in m['goats']:
            x, y = g['sx'] / 2.0, g['sy'] / 2.0
            if not g.get('vis', True) or x < 0 or y < 0 or x > 960 or y > 540:
                continue
            red = int(g['team']) == 0
            goats.append({'x': round(x), 'y': round(y), 'name': g['name'], 'team': 'RED' if red else 'BLUE',
                          'thick_side': 'LEFT' if red else 'RIGHT', 'pack_group': 'CANDY' if red else 'COBALT',
                          'pose': g.get('pose', ''), 'hit': bool(g.get('hit', False)), 'hitstun': bool(g.get('hit', False))})
        if not goats:
            continue
        goats.sort(key=lambda q: (q['x'], q['y']))
        rx = [q['x'] for q in goats if q['team'] == 'RED']
        bx = [q['x'] for q in goats if q['team'] == 'BLUE']
        sep = bool(rx and bx and (max(rx) < min(bx) or max(bx) < min(rx)))
        forced = bool(m.get('forced', False))
        probes[fid] = [[q['x'], q['y']] for q in goats]
        key[fid] = {'frame': base, 'court': m['court'], 'coding': m['coding'], 'kind': m['kind'], 'side_separable': sep,
                    'forced': forced, 'seed': m.get('seed'), 'goats': goats}
        for q in goats:
            rows.append([fid, base, m['court'], m['coding'], m['kind'], q['x'], q['y'], q['name'], q['team'], q['pack_group'], q['pose'],
                         int(sep), int(forced), int(q['hitstun'])])
        im = Image.open(src).convert('RGB').resize((960, 540), Image.LANCZOS)
        for v in VIS:
            sim(im, v).save('%s/tags_off/%s/%s.jpg' % (OUT, v, fid), quality=93)
            counts[v] += 1
    json.dump(probes, open(OUT + '/PROBES.json', 'w'), indent=0)
    json.dump(key, open(KEYD + '/KEY.json', 'w'), indent=1)
    with open(KEYD + '/KEY.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'frame', 'court', 'coding', 'kind', 'x960', 'y540', 'goat', 'team', 'pack_group', 'pose', 'side_separable',
                    'forced', 'hitstun'])
        w.writerows(rows)
    open(OUT + '/README.txt', 'w').write(chr(10).join(README_LINES) + chr(10))
    nonsep = sum(1 for r in rows if r[11] == 0)
    print('frames', len(key), 'goat probes', len(rows), 'nonsep probes', nonsep, 'per folder', counts)


if __name__ == '__main__':
    main()
