"""WK-244d blind capture (option review docs/audit/2026-12-06_wk244c_option_review.md §4.4; DECISIONS 2026-12-06 "WK-244c OPTION REVIEW
RULED"). Same lineage as tools/wk244c_p4/p4fix_capture.py (courts LONG HAUL / THE BOX / BEACH / MINEFIELD, sets C / M / Z / Zd,
scrum + tumble + charge, forced hitstun tumble after 100 s when bots trade no hits) on a live 1920x1080 game with GB_WK244C=1 (kit 3).
TAGS LIVE AS SHIPPED (real alpha, placement, overlaps; tag_v2 / v3 off). Each paused frame is captured twice, back to back:
  <base>_arm0.png  TEAM MARK off (PlayerPips.wk244d_set(false)) = today's cap,
  <base>_armM.png  TEAM MARK on  (PlayerPips.wk244d_set(true)).
Fresh seed block: seed(SEED_BASE + combo index) before each launch (default 90000 -> 90000..90015).
usage: python blind_capture.py <port> [court] [coding] [--seed-base 90000] [--raw blind_raw]
Out: tools/out/wk/WK-244d_data/<raw>/<base>_{arm0,armM}.png + meta.json (per frame: court, coding, kind, seed, forced, goats, tags)."""
import sys, os, time, json, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import gbplay  # noqa

ARGS = sys.argv[1:]
PORT = int(ARGS[0])
RAWNAME = ARGS[ARGS.index('--raw') + 1] if '--raw' in ARGS else 'blind_raw'
SEED_BASE = int(ARGS[ARGS.index('--seed-base') + 1]) if '--seed-base' in ARGS else 90000
POS = [a for i, a in enumerate(ARGS[1:], 1) if not a.startswith('--') and ARGS[i - 1] not in ('--raw', '--seed-base')]
RAW = 'D:/Projects/GottaBounce/tools/out/wk/WK-244d_data/' + RAWNAME
os.makedirs(RAW, exist_ok=True)
META = RAW + '/meta.json'
LOG = RAW + '/capture_log.txt'

COURTS = [
    ('long_haul', 'rocketball', 'res://levels/sports/long_haul.json'),
    ('the_box', 'rocketball', 'res://levels/sports/the_box.json'),
    ('beach', 'dropshot', 'res://levels/sports/dropshot_beach.json'),
    ('minefield', 'rocketball', 'res://levels/sports/minefield.json'),
]
Z = [['blue', 0], ['aqua', 0], ['pink', 1], ['wine', 1]]          # spec set Z
ZD = [['purple', 0], ['blue', 0], ['green', 1], ['orange', 1]]    # WK-241g G-08 set Zd
CODINGS = {   # the blind3 / blind3v2 line-ups (p4fix_capture.py)
    'long_haul': {'C': [['wine', 0], ['pink', 0], ['indigo', 1], ['blue', 1]], 'M': [['pink', 0], ['pine', 0], ['wine', 1], ['aqua', 1]], 'Z': Z, 'Zd': ZD},
    'the_box': {'C': [['orange', 0], ['wine', 0], ['indigo', 1], ['aqua', 1]], 'M': [['indigo', 0], ['yellow', 0], ['wine', 1], ['green', 1]], 'Z': Z, 'Zd': ZD},
    'beach': {'C': [['pink', 0], ['orange', 0], ['blue', 1], ['green', 1]], 'M': [['wine', 0], ['aqua', 0], ['indigo', 1], ['orange', 1]], 'Z': Z, 'Zd': ZD},
    'minefield': {'C': [['wine', 0], ['yellow', 0], ['indigo', 1], ['pine', 1]], 'M': [['indigo', 0], ['orange', 0], ['wine', 1], ['blue', 1]], 'Z': Z, 'Zd': ZD},
}
WANT = {'scrum': 10, 'tumble': 2, 'charge': 2}

c = gbplay.GameClient(port=PORT)
meta = json.load(open(META)) if os.path.exists(META) else {}
logf = open(LOG, 'a')


def ev(code):
    r = c.send('eval', {'code': code})
    return r.get('result')


def P(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    logf.write(s + '\n')
    logf.flush()


STATE = '''var m = get_tree().current_scene
if m == null or not ("players" in m):
	return null
var cam = get_viewport().get_camera_2d()
var out = {"state": str(m.state), "zoom": cam.zoom.x if cam != null else 1.0, "goats": []}
var gi = 0
for p in m.players:
	if not is_instance_valid(p):
		continue
	var sp = p.get_global_transform_with_canvas().origin
	out["goats"].append({"gi": gi, "skin": p.skin, "name": PlayerIdentity.name_for_skin(p.skin), "team": SportsMode.team_of_player(p),
		"wx": p.global_position.x, "wy": p.global_position.y, "sx": sp.x, "sy": sp.y,
		"vis": p.is_visible_in_tree() and p.modulate.a > 0.05, "hit": p.in_hitstun(), "pose": str(p._pose)})
	gi += 1
return out'''

TAGS = '''var m = get_tree().current_scene
var out = []
var mk = m._pips.wk244d_marks()
var ds = m._pips.debug_state()
for i in range(ds.size()):
	var e = mk[i] if i < mk.size() else {}
	out.append({"i": i, "tag": ds[i]["tag"], "team": ds[i]["team"], "tag_vis": ds[i]["visible"], "tag_a": ds[i]["alpha"],
		"mark_vis": e.get("visible", false), "mark_a": e.get("alpha", 0.0), "cap": e.get("cap_side", 0)})
return out'''

MARK = '''var m = get_tree().current_scene
m._pips.wk244d_set(%s)
return Tuning.wk244d_team_mark'''


def launch(mode, path, kits, sd):
    ev('seed(%d)\nreturn true' % sd)
    ev('''Tuning.tag_v3_mode = 0
Tuning.tag_v2_on = false
Tuning.wk244d_team_mark = false
SportsMode.wk244c_qa_kits = %s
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
return true''' % (json.dumps(kits), mode, path))


def scrum(gs):
    v = [g for g in gs if g['vis']]
    best = 1e9
    for i in range(len(v)):
        for j in range(i + 1, len(v)):
            best = min(best, math.hypot(v[i]['wx'] - v[j]['wx'], v[i]['wy'] - v[j]['wy']))
    return best


CUR_SEED = [-1]


def capture(court, coding, kind, n, st):
    base = '%s_%s_%s%02d' % (court, coding, kind[0], n)
    ev('get_tree().paused = true\nreturn true')
    time.sleep(0.15)
    st2 = ev(STATE) or st
    shots = {}
    tags = {}
    for arm, on in (('arm0', 'false'), ('armM', 'true')):
        flag = ev(MARK % on)
        time.sleep(0.2)
        tags[arm] = ev(TAGS)
        c.screenshot('%s/%s_%s.png' % (RAW, base, arm))
        shots[arm] = flag
    ev(MARK % 'false')
    ev('get_tree().paused = false\nreturn true')
    meta[base] = {'kit': ev('return [Tuning.wk244_team_kit, Tuning.wk244c_on, Tuning.tag_v3_mode, Tuning.tag_v2_on]'),
                  'forced': bool(st.get('forced', False)), 'court': court, 'coding': coding, 'kind': kind, 'zoom': st2.get('zoom'),
                  'seed': CUR_SEED[0], 'mark_flag': shots, 'goats': st2['goats'], 'tags': tags}
    json.dump(meta, open(META, 'w'), indent=0)
    P('  captured', base, 'scrum %.0f' % scrum(st2['goats']), [(g['name'], g['team'], g['hit'], g['pose']) for g in st2['goats']],
      'marks', [(t['tag'], t['mark_vis'], t['mark_a']) for t in tags['armM']])


def run_combo(court, mode, path, coding, kits, sd, budget=170.0):
    have = {k: len([1 for b, m in meta.items() if m['court'] == court and m['coding'] == coding and m['kind'] == k]) for k in WANT}
    if all(have[k] >= WANT[k] for k in WANT):
        P('skip (done)', court, coding)
        return
    P('==', court, coding, kits, 'seed', sd, 'have', have)
    launch(mode, path, kits, sd)
    CUR_SEED[0] = sd
    time.sleep(1.0)
    st = None
    t0 = time.time()
    while time.time() - t0 < 30:
        st = ev(STATE)
        if st and st['state'] == 'COMBAT':
            break
        time.sleep(0.5)
    time.sleep(2.0)   # past the kickoff pop: tags settle as shipped
    last = {k: 0.0 for k in WANT}
    t0 = time.time()
    while time.time() - t0 < budget and not all(have[k] >= WANT[k] for k in WANT):
        st = ev(STATE)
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
        if kind is None and have['tumble'] < WANT['tumble'] and now - t0 > 100 and now - last['tumble'] > 2.0 \
                and sum(1 for g in gs if g['vis']) == 4:
            k = have['tumble'] % 4   # bots rarely trade hits in sports: force a hitstun tumble (frame marked forced)
            ev('var p = get_tree().current_scene.players[%d]\np._stun_timer = 0.9\np._spin_vel = 9.0\nreturn true' % k)
            time.sleep(0.35)
            st = ev(STATE) or st
            kind = 'tumble'
            st['forced'] = True
        if kind is None:
            time.sleep(0.08)
            continue
        capture(court, coding, kind, have[kind], st)
        have[kind] += 1
        last[kind] = time.time()
    P('  done', court, coding, have, '%.0f s' % (time.time() - t0))


cf = POS[0] if len(POS) > 0 else ''
kf = POS[1] if len(POS) > 1 else ''
ci = 0
for court, mode, path in COURTS:
    for coding, kits in CODINGS[court].items():
        if (not cf or court == cf) and (not kf or coding == kf):
            run_combo(court, mode, path, coding, kits, SEED_BASE + ci)
        ci += 1
ev('SportsMode.wk244c_qa_kits = []\nTuning.wk244d_team_mark = false\nreturn true')
P('ALL DONE', len(meta))
