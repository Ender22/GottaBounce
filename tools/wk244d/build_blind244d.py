"""WK-244d blind set builder (option review docs/audit/2026-12-06_wk244c_option_review.md §4.4). Image pipeline and key schema = the
WK-244c blind3v2 builder (tools/wk244c_p4/build_blind3v2.py): 960x540 LANCZOS, Machado 2009 severity 1.0 / Rec.709 grey, JPEG q93,
salted-hash ids. From blind_capture.py's paired frames:
  arm 0 = tags as shipped today (cap only)   -> folders normal, grey
  arm M = tags + TEAM MARK                    -> folders normal, grey, deutan, protan, tritan        (7 folders in all)
Each arm uses its OWN salt, so the same paused frame has unrelated ids in the two arms (a tester cannot pair them).
Out (no answers in the blind folders):
  tools/out/wk/WK-244d/blind/<arm>/tags_on/<vision>/<id>.jpg
  tools/out/wk/WK-244d/blind/<arm>/PROBES.json   id -> goat probe points [[x, y], ...] in 960x540 px, left -> right
  tools/out/wk/WK-244d/blind/<arm>/README.txt    the neutral task text
  tools/out/wk/WK-244d/blind_keys/<arm>/KEY.json id -> frame, court, coding, kind, side_separable, forced, seed, goats [{x, y, name, team,
                                                 thick_side, pack_group, pose, hit, hitstun, tag_vis, tag_a, mark_vis, mark_a}]
  tools/out/wk/WK-244d/blind_keys/<arm>/KEY.csv  one row per goat (blind3v2 columns + tag_vis, tag_a, mark_vis, mark_a)
  tools/out/wk/WK-244d/blind_keys/PAIRS.json     frame -> {arm0: id, armM: id} (scorer only)
usage: python build_blind244d.py [--raw blind_raw]"""
import json, os, hashlib, csv, sys
import numpy as np
from PIL import Image

ROOT = 'D:/Projects/GottaBounce'
sys.path.insert(0, ROOT + '/tools/wk244c_p4')
from cvd import M as CVD_M  # noqa  (Machado 2009 severity 1.0, the WK-241g matrices)

RAW = ROOT + '/tools/out/wk/WK-244d_data/' + (sys.argv[sys.argv.index('--raw') + 1] if '--raw' in sys.argv else 'blind_raw')
OUT = ROOT + '/tools/out/wk/WK-244d/blind'
KEYD = ROOT + '/tools/out/wk/WK-244d/blind_keys'
ARMS = {'arm0': ['normal', 'grey'], 'armM': ['normal', 'grey', 'deutan', 'protan', 'tritan']}
SALT = {'arm0': 'wk244d-blind-arm0-2026-12-06-q7', 'armM': 'wk244d-blind-armM-2026-12-06-z3'}


def lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def delin(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def sim(img, v):
    if v == 'normal':
        return img
    a = np.asarray(img, dtype=np.float64)[..., :3] / 255.0
    l = lin(a)
    if v == 'grey':
        y = l @ np.array([0.2126, 0.7152, 0.0722])
        o = np.stack([y, y, y], -1)
    else:
        o = l @ CVD_M[v].T
    return Image.fromarray((delin(o) * 255.0 + 0.5).astype(np.uint8))


def readme(arm):
    colour = [v for v in ARMS[arm] if v != 'grey']
    lines = [
        'Blind team-read set. Do NOT open the keys folder.',
        'Each image is one frame of a 2-versus-2 match at couch scale (960x540). There are two teams.',
        'PROBES.json lists, per image id, the screen points (x, y in 960x540 px, left to right) where a goat is.',
    ]
    if colour == ['normal']:
        lines.append('Folder tags_on/normal: one look, no zoom, for each probe point say which team that goat is on: RED or BLUE.')
    else:
        lines.append('Folders tags_on/%s (vision simulations, Machado 2009 severity 1.0): one look, no zoom, for each probe point say'
                     % ', '.join(colour))
        lines.append('which team that goat is on: RED or BLUE.')
    lines += [
        'Answer JSON: {"<id>": ["RED", "BLUE", ...]} in PROBES order.',
        'Folder tags_on/grey (Rec.709 luminance), one look, no zoom: Which goats are on the same team? Answer A or B per goat (scored as a',
        'grouping). Answer JSON: {"<id>": ["A", "B", ...]} in PROBES order.',
        'Answer every probe; "?" only if you truly cannot tell.',
        'Note: the scoreboard reads "TO 99" in these captures (a capture setting); ignore it.',
    ]
    return chr(10).join(lines) + chr(10)


def main():
    meta = json.load(open(RAW + '/meta.json'))
    pairs = {}
    summary = {}
    for arm, vis in ARMS.items():
        for v in vis:
            os.makedirs('%s/%s/tags_on/%s' % (OUT, arm, v), exist_ok=True)
        os.makedirs('%s/%s' % (KEYD, arm), exist_ok=True)
        probes, key, rows = {}, {}, []
        counts = {v: 0 for v in vis}
        for base, m in sorted(meta.items()):
            src = '%s/%s_%s.png' % (RAW, base, arm)
            if not os.path.exists(src):
                continue
            fid = hashlib.sha1((SALT[arm] + base).encode()).hexdigest()[:8]
            tags = {int(t['i']): t for t in (m.get('tags', {}).get(arm) or [])}
            goats = []
            for g in m['goats']:
                x, y = g['sx'] / 2.0, g['sy'] / 2.0
                if not g.get('vis', True) or x < 0 or y < 0 or x > 960 or y > 540:
                    continue
                red = int(g['team']) == 0
                t = tags.get(int(g['gi']), {})
                goats.append({'x': round(x), 'y': round(y), 'name': g['name'], 'team': 'RED' if red else 'BLUE',
                              'thick_side': 'LEFT' if red else 'RIGHT', 'pack_group': 'CANDY' if red else 'COBALT',
                              'pose': g.get('pose', ''), 'hit': bool(g.get('hit', False)), 'hitstun': bool(g.get('hit', False)),
                              'tag_vis': bool(t.get('tag_vis', False)), 'tag_a': t.get('tag_a'),
                              'mark_vis': bool(t.get('mark_vis', False)), 'mark_a': t.get('mark_a')})
            if not goats:
                continue
            goats.sort(key=lambda q: (q['x'], q['y']))
            rx = [q['x'] for q in goats if q['team'] == 'RED']
            bx = [q['x'] for q in goats if q['team'] == 'BLUE']
            sep = bool(rx and bx and (max(rx) < min(bx) or max(bx) < min(rx)))
            forced = bool(m.get('forced', False))
            probes[fid] = [[q['x'], q['y']] for q in goats]
            key[fid] = {'frame': base, 'arm': arm, 'court': m['court'], 'coding': m['coding'], 'kind': m['kind'], 'side_separable': sep,
                        'forced': forced, 'seed': m.get('seed'), 'goats': goats}
            pairs.setdefault(base, {})[arm] = fid
            for q in goats:
                rows.append([fid, base, m['court'], m['coding'], m['kind'], q['x'], q['y'], q['name'], q['team'], q['pack_group'],
                             q['pose'], int(sep), int(forced), int(q['hitstun']), int(q['tag_vis']), q['tag_a'], int(q['mark_vis']),
                             q['mark_a']])
            im = Image.open(src).convert('RGB').resize((960, 540), Image.LANCZOS)
            for v in vis:
                sim(im, v).save('%s/%s/tags_on/%s/%s.jpg' % (OUT, arm, v, fid), quality=93)
                counts[v] += 1
        json.dump(probes, open('%s/%s/PROBES.json' % (OUT, arm), 'w'), indent=0)
        json.dump(key, open('%s/%s/KEY.json' % (KEYD, arm), 'w'), indent=1)
        with open('%s/%s/KEY.csv' % (KEYD, arm), 'w', newline='') as f:
            w = csv.writer(f)
            w.writerow(['id', 'frame', 'court', 'coding', 'kind', 'x960', 'y540', 'goat', 'team', 'pack_group', 'pose', 'side_separable',
                        'forced', 'hitstun', 'tag_vis', 'tag_a', 'mark_vis', 'mark_a'])
            w.writerows(rows)
        open('%s/%s/README.txt' % (OUT, arm), 'w').write(readme(arm))
        nonsep = sum(1 for r in rows if r[11] == 0)
        summary[arm] = {'frames': len(key), 'probes': len(rows), 'nonsep_probes': nonsep, 'per_folder': counts,
                        'per_court': {c: sum(1 for k in key.values() if k['court'] == c) for c in ['long_haul', 'the_box', 'beach', 'minefield']},
                        'per_kind': {c: sum(1 for k in key.values() if k['kind'] == c) for c in ['scrum', 'tumble', 'charge']},
                        'forced_frames': sum(1 for k in key.values() if k['forced'])}
        print(arm, json.dumps(summary[arm]))
    json.dump(pairs, open(KEYD + '/PAIRS.json', 'w'), indent=1)
    json.dump(summary, open(KEYD + '/SUMMARY.json', 'w'), indent=1)


if __name__ == '__main__':
    main()
