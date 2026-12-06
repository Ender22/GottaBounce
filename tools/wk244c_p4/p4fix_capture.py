"""WK-244c P4 fix capture (brief 5.1: locate packs with the SHIPPED masks). Same 16 court x coding combos and frame kinds as
p1v3_capture_p4.py (live 1920x1080 game on 9103, GB_WK244C=1), and on the same paused frame as the screenshots it records per goat:
the body sprite's canvas transform (= screen px at 1080p), texture path / size, offset, the shipped pack mask path for the pose
texture, the rim extent in canvas px, and every visible per-goat Line2D (fuse ring, its backing, last-touch ring) as screen-space
polylines, so p4fix_measure.py can project each goat's own mask and exclude pixels any other goat's sprite / rim / ring covers.
A third GOATS-ONLY twin of the same paused frame (every non-goat canvas item, HUD layer and each goat's own particles / trails hidden;
the goats' body chain kept) lets the measure exclude pack px that anything non-goat (ball, Juice puffs / sparks, which keep animating
on the paused tree, HUD) draws over. Writes .../b_raw6_p4fix/<court>_<coding>_<kind><n>_{off,nopack,goats}.png + meta.json."""
import sys, time, json, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D

ARGS = [a for a in sys.argv[1:]]
RAWNAME = ARGS[ARGS.index('--raw') + 1] if '--raw' in ARGS else 'b_raw6_p4fix'
SEED_BASE = int(ARGS[ARGS.index('--seed-base') + 1]) if '--seed-base' in ARGS else -1   # >= 0: seed(SEED_BASE + combo index) before each launch
POS = [a for i, a in enumerate(ARGS) if not a.startswith('--') and (i == 0 or ARGS[i - 1] not in ('--raw', '--seed-base'))]
RAW = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c_data/' + RAWNAME
os.makedirs(RAW, exist_ok=True)
META = RAW + '/meta.json'

COURTS = [
    ('long_haul', 'rocketball', 'res://levels/sports/long_haul.json', 'day'),
    ('the_box', 'rocketball', 'res://levels/sports/the_box.json', 'interior'),
    ('beach', 'dropshot', 'res://levels/sports/dropshot_beach.json', 'sunset'),
    ('minefield', 'rocketball', 'res://levels/sports/minefield.json', 'night'),
]
Z = [['blue', 0], ['aqua', 0], ['pink', 1], ['wine', 1]]          # spec set Z: BUTCH + CHIVO RED vs POGO + IMP BLUE
ZD = [['purple', 0], ['blue', 0], ['green', 1], ['orange', 1]]    # WK-241g G-08: VEX + BUTCH RED vs ZIGGY + BILLY BLUE
CODINGS = {
    'long_haul': {'C': [['wine', 0], ['pink', 0], ['indigo', 1], ['blue', 1]], 'M': [['pink', 0], ['pine', 0], ['wine', 1], ['aqua', 1]], 'Z': Z, 'Zd': ZD},
    'the_box': {'C': [['orange', 0], ['wine', 0], ['indigo', 1], ['aqua', 1]], 'M': [['indigo', 0], ['yellow', 0], ['wine', 1], ['green', 1]], 'Z': Z, 'Zd': ZD},
    'beach': {'C': [['pink', 0], ['orange', 0], ['blue', 1], ['green', 1]], 'M': [['wine', 0], ['aqua', 0], ['indigo', 1], ['orange', 1]], 'Z': Z, 'Zd': ZD},
    'minefield': {'C': [['wine', 0], ['yellow', 0], ['indigo', 1], ['pine', 1]], 'M': [['indigo', 0], ['orange', 0], ['wine', 1], ['blue', 1]], 'Z': Z, 'Zd': ZD},
}
WANT = {'scrum': 10, 'tumble': 2, 'charge': 2}
MASK_FRAMES = 3

d = D(9103)
P = d.p
meta = json.load(open(META)) if os.path.exists(META) else {}


def launch(mode, path, kits, sd=-1):
    if sd >= 0:   # the global RNG (bots, spawns, FX) from a recorded seed: new seeds per capture set
        d.ev('seed(%d)\nreturn true' % sd)
    code = '''SportsMode.wk244c_qa_kits = %s
GameConfig.reset_to_defaults()
var cfg = GameConfig.match_config
cfg.mode_id = &"%s"
cfg.human_count = 1
cfg.bot_count = 3
cfg.arena_mode = MatchConfig.ArenaMode.SINGLE
cfg.single_arena_path = "%s"
cfg.goals_to_win = 99
get_tree().paused = false
get_tree().change_scene_to_file("res://scenes/Arena.tscn")
return true''' % (json.dumps(kits), mode, path)
    d.ev(code)


STATE = '''var m = get_tree().current_scene
if m == null or not ("players" in m):
	return null
var cam = get_viewport().get_camera_2d()
var out = {"state": str(m.state), "arena": str(m._config.single_arena_path), "zoom": cam.zoom.x if cam != null else 1.0, "goats": [],
	"vp": [get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y]}
var ext = Tuning.wk244_rim_px + maxf(Tuning.wk244_rim_home_px, Tuning.wk244_rim_px) + Tuning.wk244_rim_keyline_px + 3.0
var gi = 0
for p in m.players:
	if not is_instance_valid(p):
		continue
	var sp = p.get_global_transform_with_canvas().origin
	var t = p._sprite.get_global_transform_with_canvas()
	var tex = p._sprite.texture
	var ps = p.wk244c_pack_state()
	var lines = []
	for ln in [p._charge_ring, p._ring_bg, p._touch_ring, p._touch_ring_bg]:
		if ln != null and ln.is_visible_in_tree() and ln.points.size() > 1:
			var lt = ln.get_global_transform_with_canvas()
			var pts = []
			for q in ln.points:
				var s = lt * q
				pts.append([s.x, s.y])
			lines.append({"w": ln.width * lt.get_scale().x, "closed": ln.closed, "pts": pts})
	out["goats"].append({"gi": gi, "skin": p.skin, "name": PlayerIdentity.name_for_skin(p.skin), "team": SportsMode.team_of_player(p),
		"wx": p.global_position.x, "wy": p.global_position.y, "sx": sp.x, "sy": sp.y,
		"r": p._radius * 1.25 * (cam.zoom.x if cam != null else 1.0),
		"vis": p.is_visible_in_tree() and p.modulate.a > 0.05, "hit": p.in_hitstun(), "pose": str(p._pose),
		"rim": p.wk244c_rim_state().size() > 0, "rim_vis": p._wk244c_rim != null and p._wk244c_rim.is_visible_in_tree(), "rim_ext": ext,
		"xf": [t.x.x, t.x.y, t.y.x, t.y.y, t.origin.x, t.origin.y], "centered": p._sprite.centered,
		"region": p._sprite.region_enabled, "flip_h": p._sprite.flip_h, "flip_v": p._sprite.flip_v,
		"tex": tex.resource_path if tex != null else "", "tex_wh": [tex.get_width(), tex.get_height()] if tex != null else [0, 0],
		"offset": [p._sprite.offset.x, p._sprite.offset.y], "mask": str(ps.get("mask", "")), "kind": ps.get("kind", -1),
		"alpha": p.modulate.a * p._sprite.self_modulate.a, "self_mod": [p._sprite.self_modulate.r, p._sprite.self_modulate.g, p._sprite.self_modulate.b],
		"dmg_overlay": p._dmg_overlay != null and p._dmg_overlay.is_visible_in_tree(), "lines": lines})
	gi += 1
return out'''

SET_TAGS = '''var m = get_tree().current_scene
if m._pips != null:
	m._pips.visible = %s
var arcs = m.find_child("WK183FuelArcs", true, false)
if arcs != null:
	arcs.visible = %s
return true'''

SET_RIMS = '''for p in get_tree().current_scene.players:
	if is_instance_valid(p) and p._wk244c_rim != null:
		p._wk244c_rim.visible = %s
return true'''

SET_PACK = '''for p in get_tree().current_scene.players:
	if is_instance_valid(p) and p._wk244c_pack != null:
		p._sprite.material = p._wk244c_pack if %s else null
		var ovl = p.get("_wk244c_pack_ovl")
		p._dmg_overlay.material = (ovl if ovl != null else p._wk244c_pack) if %s else null
return true'''

HIDE_NONGOAT = '''var m = get_tree().current_scene
var hidden = []
for c in m.get_children():
	if c in m.players:
		for cc in c.get_children():
			if cc is CanvasItem and cc != c._body and cc.visible:
				cc.visible = false
				hidden.append(cc)
	elif (c is CanvasItem or c is CanvasLayer) and c.visible:
		c.visible = false
		hidden.append(c)
m.set_meta("qa_p4_hidden", hidden)
return hidden.size()'''

UNHIDE = '''var m = get_tree().current_scene
for c in m.get_meta("qa_p4_hidden", []):
	if is_instance_valid(c):
		c.visible = true
m.set_meta("qa_p4_hidden", [])
return true'''

SET_GOATS = '''for p in get_tree().current_scene.players:
	if is_instance_valid(p):
		p.visible = %s
return true'''


def scrum(gs):
    v = [g for g in gs if g['vis']]
    best = 1e9
    for i in range(len(v)):
        for j in range(i + 1, len(v)):
            best = min(best, math.hypot(v[i]['wx'] - v[j]['wx'], v[i]['wy'] - v[j]['wy']))
    return best


CUR_SEED = [-1]


def capture(court, coding, kind, n, st, masks):
    base = '%s_%s_%s%02d' % (court, coding, kind[0], n)
    d.ev('get_tree().paused = true\nreturn true')
    time.sleep(0.12)
    st2 = d.ev(STATE) or st
    d.ev(SET_TAGS % ('false', 'false'))   # lightness pass: tags-OFF frames only (DECISIONS 2026-11-22)
    time.sleep(0.12)
    d.c.screenshot('%s/%s_off.png' % (RAW, base))
    # round 3: a PACK-OFF twin of the same paused frame (body sprite + overlay without the team_pack material) locates every painted pack
    d.ev(SET_PACK % ('false', 'false'))
    time.sleep(0.12)
    d.c.screenshot('%s/%s_nopack.png' % (RAW, base))
    d.ev(SET_PACK % ('true', 'true'))
    time.sleep(0.12)
    d.ev(HIDE_NONGOAT)
    time.sleep(0.12)
    d.c.screenshot('%s/%s_goats.png' % (RAW, base))
    d.ev(UNHIDE)
    d.ev(SET_TAGS % ('true', 'true'))
    d.ev('get_tree().paused = false\nreturn true')
    meta[base] = {'kit': d.ev('return [Tuning.wk244_team_kit, Tuning.wk244_rim_lightness, Tuning.wk244c_pack_on()]'), 'forced': bool(st.get('forced', False)), 'court': court, 'coding': coding, 'kind': kind, 'masks': masks, 'zoom': st2.get('zoom'), 'seed': CUR_SEED[0], 'goats': st2['goats']}
    json.dump(meta, open(META, 'w'), indent=0)
    P('  captured', base, 'scrum %.0f' % scrum(st2['goats']), [(g['name'], g['team'], g['hit'], g['pose']) for g in st2['goats']])


def run_combo(court, mode, path, light, coding, kits, budget=170.0, sd=-1):
    have = {k: len([1 for b, m in meta.items() if m['court'] == court and m['coding'] == coding and m['kind'] == k]) for k in WANT}
    if all(have[k] >= WANT[k] for k in WANT):
        P('skip (done)', court, coding)
        return
    P('==', court, coding, kits, 'have', have)
    launch(mode, path, kits, sd)
    CUR_SEED[0] = sd
    t0 = time.time()
    while time.time() - t0 < 30:
        st = d.ev(STATE)
        if st and st['state'] == 'COMBAT':
            break
        time.sleep(0.5)
    P('  arena', st and st.get('arena'), 'state', st and st.get('state'), 'rims', [g['rim'] for g in st['goats']] if st else None)
    last = {k: 0.0 for k in WANT}
    t0 = time.time()
    while time.time() - t0 < budget and not all(have[k] >= WANT[k] for k in WANT):
        st = d.ev(STATE)
        if not st or st['state'] != 'COMBAT':
            time.sleep(0.3)
            continue
        gs = st['goats']
        now = time.time()
        kind = None
        if have['tumble'] < WANT['tumble'] and any(g['hit'] and g['vis'] for g in gs) and now - last['tumble'] > 2.0:
            kind = 'tumble'
        elif have['charge'] < WANT['charge'] and any(g['pose'] == 'charge' and g['vis'] for g in gs) and now - last['charge'] > 2.0:
            kind = 'charge'
        elif have['scrum'] < WANT['scrum'] and scrum(gs) < 200 and sum(1 for g in gs if g['vis']) == 4 and now - last['scrum'] > 1.6:
            kind = 'scrum'
        if kind is None and have['tumble'] < WANT['tumble'] and now - t0 > 100 and now - last['tumble'] > 2.0                 and sum(1 for g in gs if g['vis']) == 4:
            # bots rarely trade hits in sports: force a hitstun tumble on goat k (rotation only; the frame is marked forced)
            k = have['tumble'] % 4
            d.ev('var p = get_tree().current_scene.players[%d]\np._stun_timer = 0.9\np._spin_vel = 9.0\nreturn true' % k)
            time.sleep(0.35)
            st = d.ev(STATE) or st
            kind = 'tumble'
            st['forced'] = True
        if kind is None:
            time.sleep(0.08)
            continue
        masks = kind == 'scrum' and have['scrum'] < MASK_FRAMES
        capture(court, coding, kind, have[kind], st, masks)
        have[kind] += 1
        last[kind] = time.time()
    P('  done', court, coding, have, '%.0f s' % (time.time() - t0))


cf = POS[0] if len(POS) > 0 else ''
kf = POS[1] if len(POS) > 1 else ''
ci = 0
for court, mode, path, light in COURTS:
    if cf and court != cf:
        continue
    for coding, kits in CODINGS[court].items():
        if kf and coding != kf:
            continue
        run_combo(court, mode, path, light, coding, kits, sd=(SEED_BASE + ci) if SEED_BASE >= 0 else -1)
        ci += 1
d.ev('SportsMode.wk244c_qa_kits = []\nreturn true')
P('ALL DONE', len(meta))
d.save_log('capture_p4fix_log.txt')
