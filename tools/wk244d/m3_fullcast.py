"""WK-244d M3 full-cast capture + sheets (ux brief §10.4): all 10 goats x RED / BLUE x CPU tag / human pip = 40 tags, TEAM MARK on,
settled 0.70, paused 1080 frames on LONG HAUL (day) and MINEFIELD (night).
usage: python m3_fullcast.py <port> capture | sheet
Out (tools/out/wk/WK-244d/): m3/<court>_<cpu|hum>_<k>.png + .json (raw frames), m3_tags/<court>_<GOAT>_<RED|BLUE>_<cpu|human>_x3.png
(1080 crop x3), m3_fullcast_sheet_960.png / m3_fullcast_sheet_960_grey.png (the 960 LANCZOS frame cropped per tag, 1x) and
m3_fullcast_sheet_960_x3.png / _grey_x3.png (the same at x3 for review)."""
import sys, os, time, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv244d import G, OUT, COURTS

L = ['pink', 'orange', 'wine', 'yellow', 'blue', 'green', 'aqua', 'pine', 'indigo', 'purple']
NAMES = {'pink': 'POGO', 'orange': 'BILLY', 'wine': 'IMP', 'yellow': 'PUFF', 'blue': 'BUTCH', 'green': 'ZIGGY', 'aqua': 'CHIVO',
         'pine': 'GRIT', 'indigo': 'MOPE', 'purple': 'VEX'}
RAW = OUT + '/m3'
TAGS = OUT + '/m3_tags'


def matches():
    """5 line-ups: every goat once on RED and once on BLUE, never both sides in one match."""
    out = []
    for k in range(5):
        red = [L[2 * k], L[2 * k + 1]]
        blue = [L[(2 * k + 4) % 10], L[(2 * k + 5) % 10]]
        out.append((red, blue))
    return out


def good(p):
    rows = [r for r in p['rows']]
    if len(rows) != 4 or not all(r['vis'] and abs(r['a'] - 0.70) < 0.005 and r.get('mark', {}).get('vis') for r in rows):
        return False
    rects = []
    for r in rows:
        x, y, w, h = r['mark']['rim']
        if y < 175 or y + h > 1060 or x < 10 or x + w > 1910:   # clear of the top HUD (score bug / hint chips) and the frame edge
            return False
        rects.append((x - 4, y - 4, x + w + 4, y + h + 4))
    for i in range(4):
        for j in range(i + 1, 4):
            a, b = rects[i], rects[j]
            if a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]:
                return False
    return True


def capture(port):
    g = G(port)
    os.makedirs(RAW, exist_ok=True)
    g.ev('Tuning.tag_v3_mode = 0\nTuning.tag_v2_on = false\nreturn true')
    for court in ['long_haul', 'minefield']:
        mode, path = COURTS[court]
        for kind in ['cpu', 'hum']:
            for k, (red, blue) in enumerate(matches()):
                name = '%s_%s_%d' % (court, kind, k)
                if os.path.exists('%s/%s.json' % (RAW, name)):
                    continue
                g.mark(True)
                if kind == 'cpu':
                    g.launch(mode, path, kits=[[red[0], 0], [red[1], 0], [blue[0], 1], [blue[1], 1]], sd=244600 + k)
                else:
                    g.launch(mode, path, humans=4, bots=0, team_ids=[0, 0, 1, 1], sd=244650 + k,
                             extra='cfg.skin_ids = PackedStringArray(%s)' % json.dumps(red + blue))
                time.sleep(1.0)
                g.wait_state('COMBAT', 30)
                g.settle(15)
                t0 = time.time()
                got = False
                best = None
                while time.time() - t0 < 60:
                    p = g.pips()
                    if p and good(p):
                        g.pause(True)
                        time.sleep(0.35)
                        p2 = g.pips()
                        if good(p2):
                            st = g.ev('''var m = get_tree().current_scene
var out = []
for i in range(m.players.size()):
	out.append([i, m.players[i].skin, SportsMode.team_of_player(m.players[i]), m.is_human_player(i)])
return out''')
                            g.shot('%s/%s.png' % (RAW, name))
                            json.dump({'pips': p2, 'players': st, 'red': red, 'blue': blue, 'kind': kind, 'court': court},
                                      open('%s/%s.json' % (RAW, name), 'w'), indent=1)
                            got = True
                            g.pause(False)
                            break
                        g.pause(False)
                    time.sleep(0.2)
                print(name, 'captured' if got else 'MISSED', red, blue, flush=True)
    g.mark(False)


def grey(im):
    a = np.asarray(im.convert('RGB')).astype(float) / 255.0
    l = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    y = 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]
    s = np.where(y <= 0.0031308, y * 12.92, 1.055 * y ** (1 / 2.4) - 0.055)
    g = (np.clip(s, 0, 1) * 255 + 0.5).astype(np.uint8)
    return Image.fromarray(np.dstack([g, g, g]))


def sheet():
    os.makedirs(TAGS, exist_ok=True)
    cells = {}   # (court, skin, team, kind) -> (crop1080, crop960, crop960grey)
    for fn in sorted(os.listdir(RAW)):
        if not fn.endswith('.json'):
            continue
        j = json.load(open(RAW + '/' + fn))
        im = Image.open(RAW + '/' + fn[:-5] + '.png').convert('RGB')
        im960 = im.resize((960, 540), Image.LANCZOS)
        g960 = grey(im960)
        players = {int(q[0]): q for q in j['players']}
        for r in j['pips']['rows']:
            skin = str(players[r['i']][1])
            team = int(r['team'])
            x, y, w, h = r['mark']['rim']
            box = (int(x) - 8, int(y) - 8, int(x + w) + 8, int(y + h) + 8)
            c1080 = im.crop(box)
            b2 = (box[0] // 2, box[1] // 2, (box[2] + 1) // 2, (box[3] + 1) // 2)
            cells[(j['court'], skin, team, j['kind'])] = (c1080, im960.crop(b2), g960.crop(b2), r['tag'])
            kn = 'cpu' if j['kind'] == 'cpu' else 'human'
            c1080.resize((c1080.width * 3, c1080.height * 3), Image.NEAREST).save(
                '%s/%s_%s_%s_%s_x3.png' % (TAGS, j['court'], NAMES[skin], 'RED' if team == 0 else 'BLUE', kn))
    print('cells', len(cells), 'of 80')
    try:
        font = ImageFont.truetype('arial.ttf', 12)
    except OSError:
        font = ImageFont.load_default()
    cols = [(0, 'cpu'), (1, 'cpu'), (0, 'hum'), (1, 'hum')]
    for court in ['long_haul', 'minefield']:
        pass
    CW, CH, LW = 112, 34, 52   # 960-px cell (tags are <= ~100 x 31 at 960)
    courts = ['long_haul', 'minefield']
    for variant, idx in [('', 1), ('_grey', 2)]:
        W = LW + len(courts) * len(cols) * CW + 12
        H = 28 + len(L) * CH
        s = Image.new('RGB', (W, H), (24, 24, 24))
        d = ImageDraw.Draw(s)
        for ci, court in enumerate(courts):
            for k, (team, kind) in enumerate(cols):
                x = LW + (ci * len(cols) + k) * CW + (ci * 12)
                d.text((x + 2, 2), '%s' % ('DAY' if court == 'long_haul' else 'NIGHT'), fill=(200, 200, 200), font=font)
                d.text((x + 2, 14), '%s %s' % ('RED' if team == 0 else 'BLUE', 'CPU' if kind == 'cpu' else 'HUMAN'), fill=(200, 200, 200), font=font)
        for ri, skin in enumerate(L):
            y = 28 + ri * CH
            d.text((4, y + 10), NAMES[skin], fill=(220, 220, 220), font=font)
            for ci, court in enumerate(courts):
                for k, (team, kind) in enumerate(cols):
                    x = LW + (ci * len(cols) + k) * CW + (ci * 12)
                    c = cells.get((court, skin, team, kind))
                    if c is None:
                        d.text((x + 4, y + 10), 'MISSING', fill=(255, 80, 80), font=font)
                        continue
                    t = c[idx]
                    s.paste(t, (x, y))
        s.save(OUT + '/m3_fullcast_sheet_960%s.png' % variant)
        s.resize((s.width * 3, s.height * 3), Image.NEAREST).save(OUT + '/m3_fullcast_sheet_960%s_x3.png' % variant)
    # per-court halves at x3 (readable in one view)
    for variant in ['', '_grey']:
        s = Image.open(OUT + '/m3_fullcast_sheet_960%s_x3.png' % variant)
        half = (LW + len(cols) * CW) * 3
        s.crop((0, 0, half, s.height)).save(OUT + '/m3_fullcast_sheet_960%s_x3_day.png' % variant)
        right = s.crop((half + 36, 0, s.width, s.height))
        lab = s.crop((0, 0, LW * 3, s.height))
        n = Image.new('RGB', (lab.width + right.width, s.height))
        n.paste(lab, (0, 0))
        n.paste(right, (lab.width, 0))
        n.save(OUT + '/m3_fullcast_sheet_960%s_x3_night.png' % variant)


if __name__ == '__main__':
    if sys.argv[2] == 'capture':
        capture(int(sys.argv[1]))
    else:
        sheet()
