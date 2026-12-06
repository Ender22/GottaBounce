"""WK-244c kit 3 UX fix re-check (docs/audit/2026-12-06_wk244c_kit3_ux.md, U1 + U2): slowed flip bursts, the UX's method: P1 on the
TEAM row, Engine.time_scale = 0.04, one press, 26 back-to-back screenshots; per frame log knob x / style / word, kit_team, the shown
team, the BustWell hop scale, the plate, the bust pack + rim team and the bar token dress. Then all-READY stills (U3). Port argv[1].
Start: game on the title, GB_WK244C=1. -> tools/out/wk/WK-244c/k3ux/"""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
from PIL import Image, ImageDraw
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 9105
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3ux'
os.makedirs(OUT, exist_ok=True)
d = D(PORT)
PROBE = '''var l = get_tree().current_scene._cur
var v = l._slot_views[0]
var q = v.qa_kit()
var tok = l._bar._toks[0]
var rm = v._bust_rim.material
return [q["team"], q["look_team"], q["knob_x"], q["knob_style"], q["knob_word"], q["well_scale"].x, q["well_scale"].y, q["plate"],
	v.qa_bust_pack().get("team", -9), rm.get_shader_parameter("home_sign"), tok.dress_team, tok.scale.x, v._team_track.size.x]'''


def burst(tag, key):
    d.ev('Engine.time_scale = 0.04\nreturn true')
    rows = []
    d.c.send('key_press', {'key': key})
    for k in range(26):
        f = '%s/%s_%02d.png' % (OUT, tag, k)
        d.c.screenshot(f)
        rows.append(d.ev(PROBE))
    d.ev('Engine.time_scale = 1.0\nreturn true')
    time.sleep(0.6)
    rows.append(d.ev(PROBE))
    json.dump(rows, open('%s/%s_log.json' % (OUT, tag), 'w'), indent=0)
    # strip: panel crop (x 70-500, y 250-790) + the bar token row, every frame
    tiles = []
    for k in range(26):
        im = Image.open('%s/%s_%02d.png' % (OUT, tag, k)).convert('RGB')
        p = im.crop((70, 250, 500, 790))
        r = rows[k]
        dr = ImageDraw.Draw(p)
        dr.rectangle([0, 0, 430, 30], fill=(20, 16, 14))
        dr.text((4, 2), '%02d team %s look %s knob %.0f %s %s' % (k, r[0], r[1], r[2], r[3][8:], r[4]), fill=(255, 240, 120))
        dr.text((4, 16), 'well %.3f,%.3f pack %s rim %s tok %s %.2f' % (r[5], r[6], r[8], r[9], r[10], r[11]), fill=(255, 240, 120))
        tiles.append(p)
    W, H = tiles[0].size
    sh = Image.new('RGB', (9 * W, 3 * H), (0, 0, 0))
    for k, t in enumerate(tiles):
        sh.paste(t, ((k % 9) * W, (k // 9) * H))
    sh.save('%s/%s_strip.png' % (OUT, tag))
    # token strip: the select bar (y 125-245) every frame
    toks = [Image.open('%s/%s_%02d.png' % (OUT, tag, k)).convert('RGB').crop((200, 120, 1720, 250)).resize((760, 65)) for k in range(26)]
    ts = Image.new('RGB', (760 * 2, 65 * 13), (0, 0, 0))
    for k, t in enumerate(toks):
        ts.paste(t, ((k // 13) * 760, (k % 13) * 65))
    ts.save('%s/%s_tokens.png' % (OUT, tag))
    bad = []
    for k, r in enumerate(rows[:26]):
        mid = r[12] * 0.25
        knob_blue = 'Blue' in r[3]
        # carriers that should agree: knob style, plate, pack, rim, token dress
        teams = {0 if not knob_blue else 1, 0 if 'Red' in r[7] else 1, r[8], 0 if r[9] < 0 else 1, r[10]}
        right = r[2] > mid
        if len(teams) > 1 or (knob_blue != right):
            bad.append(k)
    print(tag, 'frames where carriers disagree / knob colour on the wrong side:', bad, flush=True)
    return rows


d.key('ENTER', 1.5)
d.key('RIGHT', 0.3)
d.key('ENTER', 3.0)
print('screen', d.cur(), flush=True)
d.key('DOWN', 0.5)   # P1 (keyboard) to the TEAM row
t0 = d.ev('return get_tree().current_scene._cur.slot_team(0)')
print('start team', t0, flush=True)
first = 'RIGHT' if t0 == 0 else 'LEFT'
second = 'LEFT' if first == 'RIGHT' else 'RIGHT'
burst('B1_%s' % ('red_to_blue' if t0 == 0 else 'blue_to_red'), first)
burst('B2_%s' % ('blue_to_red' if t0 == 0 else 'red_to_blue'), second)
print('done', flush=True)
