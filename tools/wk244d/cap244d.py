"""WK-244d pre-blind captures. usage: python cap244d.py <port> <phase> [...]
Every paused frame is captured twice (mark OFF, then mark ON via PlayerPips.wk244d_set) with the eval state of each.
Output: tools/out/wk/WK-244d/build_<phase>_<tag>_{off,on}.png + .json"""
import sys, os, time, json, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv244d import G, OUT, COURTS, Z

V1 = 'Tuning.tag_v3_mode = 0' + chr(10) + 'Tuning.tag_v2_on = false'
ZD = [['purple', 0], ['blue', 0], ['green', 1], ['orange', 1]]
PORT = int(sys.argv[1])
PHASE = sys.argv[2]
g = G(PORT)


def pair(name, first_on=False):
    """capture the current (paused) frame OFF and ON; leaves the mark in the state it found it."""
    res = {}
    order = [True, False] if first_on else [False, True]
    for on in order:
        g.mark(on)
        time.sleep(0.35)
        res['on' if on else 'off'] = g.pips()
        g.shot('build_%s_%s.png' % (name, 'on' if on else 'off'))
    g.mark(order[0])
    json.dump(res, open(OUT + '/build_%s.json' % name, 'w'), indent=1)
    rows_off = res['off']['rows']
    rows_on = res['on']['rows']
    same = all(a['lrect'] == b['lrect'] and a['trect'] == b['trect'] and a['cap'] == b['cap'] and a['pos'] == b['pos']
               for a, b in zip(rows_off, rows_on))
    print('  %s M1 rects same=%s  %s' % (name, same, [(r['tag'], r['team'], r['cap'], r['a'], r.get('mark', {}).get('vis'),
                                                       r.get('mark', {}).get('alpha')) for r in rows_on]), flush=True)
    return res


def live(court, kits=None, sd=244000, humans=0, bots=4, team_ids=None, extra='', mark=False):
    g.mark(mark)
    mode, path = COURTS[court]
    g.launch(mode, path, kits=kits, humans=humans, bots=bots, team_ids=team_ids, sd=sd, extra=extra)
    time.sleep(1.0)
    ok = g.wait_state('COMBAT', 30)
    return ok


def centres(p):
    out = []
    for r in p['rows']:
        if not r['vis']:
            continue
        x, y, w, h = r['trect']
        out.append((r['pos'][0] + (x + w / 2) * 1.0, r['pos'][1] + (y + h / 2) * 1.0, r))
    return out


def phase_courts():
    """M1 / M2 / alpha / cap side: 4 courts x sets Z, Zd, 2 frames each, all-CPU, settled 0.70."""
    k = 0
    for court in ['long_haul', 'the_box', 'beach', 'minefield']:
        for sname, kits in [('Z', Z), ('Zd', ZD)]:
            k += 1
            print('==', court, sname, flush=True)
            if not live(court, kits=kits, sd=244100 + k):
                print('  no COMBAT', flush=True)
                continue
            g.settle(15)
            for f in range(2):
                time.sleep(2.5 if f == 0 else 4.0)
                g.pause(True)
                time.sleep(0.4)
                pair('m12_%s_%s_f%d' % (court, sname, f))
                g.pause(False)


def phase_humans():
    """P# + NAME CPU on both teams, spawn full + settled, day + night. M4."""
    for court in ['long_haul', 'minefield']:
        print('==', court, flush=True)
        g.mark(True)
        mode, path = COURTS[court]
        g.launch(mode, path, humans=2, bots=2, team_ids=[0, 1], sd=244201)
        # spawn full: first frame with every visible pip at a >= 0.99
        t0 = time.time()
        got = False
        while time.time() - t0 < 20:
            p = g.pips()
            if p and p['rows'] and sum(1 for r in p['rows'] if r['vis']) >= 4 and all(r['a'] >= 0.99 for r in p['rows'] if r['vis']):
                g.pause(True)
                time.sleep(0.3)
                pair('m4_spawn_full_%s' % court, first_on=True)
                g.pause(False)
                got = True
                break
            time.sleep(0.1)
        print('  spawn full', got, flush=True)
        g.wait_state('COMBAT', 30)
        g.settle(15)
        time.sleep(1.0)
        g.pause(True)
        time.sleep(0.3)
        pair('m4_settled_humans_%s' % court, first_on=True)
        g.pause(False)


def phase_scrum():
    """ux 8.2 4a: 2v2 scrum, all four tags within ~160 px incl. one WK-150 overlap pair at 0.40, day + night."""
    for court, kits, sd in [('long_haul', Z, 244301), ('minefield', ZD, 244302)]:
        print('==', court, flush=True)
        live(court, kits=kits, sd=sd, mark=True)
        g.settle(15)
        t0 = time.time()
        best = None
        n = 0
        while time.time() - t0 < 150:
            p = g.pips()
            cs = centres(p) if p else []
            if len(cs) == 4:
                span = max(math.hypot(a[0] - b[0], a[1] - b[1]) for a in cs for b in cs)
                dim = [r for _, _, r in cs if r['a'] < 0.5]
                if span <= 200 and dim:
                    g.pause(True)
                    time.sleep(0.3)
                    p2 = g.pips()
                    cs2 = centres(p2)
                    span2 = max(math.hypot(a[0] - b[0], a[1] - b[1]) for a in cs2 for b in cs2) if len(cs2) == 4 else 999
                    dim2 = [r['a'] for _, _, r in cs2 if r['a'] < 0.5]
                    print('  candidate span %.0f dim %s' % (span2, dim2), flush=True)
                    if len(cs2) == 4 and dim2 and min(dim2) <= 0.41:
                        pair('m4_scrum_%s_%d' % (court, n), first_on=True)
                        n += 1
                        g.pause(False)
                        if n >= 2:
                            break
                        time.sleep(2.0)
                        continue
                    g.pause(False)
            time.sleep(0.12)
        print('  scrum frames', n, flush=True)


def phase_scrum_forced():
    """fallback for 4a: teleport the four goats into a tight 2v2 knot near mid-court (bots keep playing), then wait for the WK-150
    dim (0.12 s fade) and pause."""
    for court, kits, sd in [('long_haul', Z, 244311), ('minefield', ZD, 244312)]:
        print('==', court, flush=True)
        live(court, kits=kits, sd=sd, mark=True)
        g.settle(15)
        for n in range(3):
            g.ev('''var m = get_tree().current_scene
var cam = get_viewport().get_camera_2d()
var c = cam.get_screen_center_position() + Vector2(0, 120)
var offs = [Vector2(-70, 0), Vector2(-20, -30), Vector2(30, 0), Vector2(80, -30)]
var k = 0
for p in m.players:
	p.global_position = c + offs[k]
	p.velocity = Vector2.ZERO
	k += 1
return true''')
            time.sleep(0.25)
            g.pause(True)
            time.sleep(0.3)
            p = g.pips()
            cs = centres(p)
            span = max(math.hypot(a[0] - b[0], a[1] - b[1]) for a in cs for b in cs) if len(cs) >= 2 else -1
            print('  forced span %.0f alphas %s' % (span, [r['a'] for _, _, r in cs]), flush=True)
            pair('m4_scrumf_%s_%d' % (court, n), first_on=True)
            g.pause(False)
            time.sleep(3.0)


def phase_names():
    """widest sports CPU tag in the cast (tab width), then a BLUE CPU wearing it."""
    w = g.ev('''var out = {}
var sc = load("res://scenes/ui/PlayerPip.tscn")
for s in PlayerIdentity.roster_skins():
	var p = sc.instantiate()
	get_tree().root.add_child(p)
	p.set_team(1, SportsMode.TEAM_COLORS[1])
	p.setup(PlayerIdentity.name_for_skin(s), PlayerIdentity.color_for_skin(s), true, "CPU")
	out[str(s)] = [p.get_node("Tab/Box/Label").text, p.tab_width()]
	p.queue_free()
return out''')
    print(w, flush=True)
    return w


def phase_longname(skin, court='long_haul', sd=244401):
    print('== longname', skin, court, flush=True)
    others = [s for s in ['pink', 'wine', 'orange', 'yellow', 'green', 'aqua'] if s != skin]
    kits = [[others[0], 0], [others[1], 0], [skin, 1], [others[2], 1]]
    live(court, kits=kits, sd=sd, mark=True)
    g.settle(15)
    time.sleep(1.5)
    g.pause(True)
    time.sleep(0.3)
    pair('m4_longname_%s_%s' % (skin, court), first_on=True)
    g.pause(False)


def phase_v3():
    """WK-245v3 pinned flags: a flag with a stem, and a ceiling orbit (tail on a side edge) for both teams."""
    for court, kits, sd in [('long_haul', Z, 244501), ('minefield', ZD, 244502)]:
        print('== v3', court, flush=True)
        live(court, kits=kits, sd=sd, mark=True, extra='Tuning.tag_v3_mode = 1\nTuning.tag_v2_on = false')
        g.settle(15, want=1.0)
        t0 = time.time()
        got = 0
        while time.time() - t0 < 90 and got < 1:
            q = g.ev('''var m = get_tree().current_scene
var out = []
for r in m._pips.tag_qa():
	if r.has("stem") and float(r["stem"]) > 4.0:
		out.append([r["i"], r["stem"]])
return out''')
            if q:
                g.pause(True)
                time.sleep(0.3)
                print('  stem', q, flush=True)
                pair('m4_v3stem_%s' % court, first_on=True)
                g.pause(False)
                got += 1
            time.sleep(0.15)
        print('  stem frames', got, flush=True)
        # ceiling orbit: lift goats near the ceiling (one per team) and wait for the tail to leave a side edge
        for tries in range(6):
            g.ev('''var m = get_tree().current_scene
var cam = get_viewport().get_camera_2d()
var z = cam.zoom.x
var top = cam.get_screen_center_position().y - get_viewport().get_visible_rect().size.y * 0.5 / z
var cx = cam.get_screen_center_position().x
var k = 0
for p in m.players:
	if k == 0 or k == 2:
		p.global_position = Vector2(cx + (k - 1) * 260.0 / z, top + 60.0 / z)
		p.velocity = Vector2.ZERO
	k += 1
return true''')
            time.sleep(0.35)
            side = g.ev('''var m = get_tree().current_scene
var out = []
for i in range(m._pips._pips.size()):
	var p = m._pips._pips[i]
	if not p.visible:
		continue
	var r = p.get_node("TeamRim").get_rect()
	var tb = p.tail_base()
	if absf(tb.x - r.position.x) < 1.0:
		out.append([i, p.team(), "L"])
	elif absf(tb.x - r.end.x) < 1.0:
		out.append([i, p.team(), "R"])
return out''')
            print('  orbit try', tries, side, flush=True)
            if side:
                g.pause(True)
                time.sleep(0.3)
                pair('m4_v3orbit_%s_%d' % (court, tries), first_on=True)
                g.pause(False)
                home = [s for s in side if (s[1] == 0 and s[2] == 'L') or (s[1] == 1 and s[2] == 'R')]
                if home:
                    print('  HOME-side orbit', home, flush=True)
                    break
            time.sleep(1.0)


def phase_flip():
    """v1 flipped layout: a goat near the top of the screen -> its tag hangs below."""
    for court, kits, sd in [('long_haul', Z, 244601), ('minefield', ZD, 244602)]:
        print('== flip', court, flush=True)
        live(court, kits=kits, sd=sd, mark=True, extra=V1)
        g.settle(15)
        for tries in range(6):
            g.ev('''var m = get_tree().current_scene
var cam = get_viewport().get_camera_2d()
var z = cam.zoom.x
var top = cam.get_screen_center_position().y - get_viewport().get_visible_rect().size.y * 0.5 / z
var cx = cam.get_screen_center_position().x
var k = 0
for p in m.players:
	if k == 1 or k == 3:
		p.global_position = Vector2(cx + (k - 2) * 300.0 / z, top + 50.0 / z)
		p.velocity = Vector2.ZERO
	k += 1
return true''')
            time.sleep(0.3)
            fl = g.ev('''var m = get_tree().current_scene
var out = []
for i in range(m._pips._pips.size()):
	var p = m._pips._pips[i]
	if p.visible and p.get("_flipped"):
		out.append([i, p.team()])
return out''')
            print('  flip try', tries, fl, flush=True)
            if fl and len(set(t for _, t in fl)) == 2:
                g.pause(True)
                time.sleep(0.3)
                pair('m4_flip_%s' % court, first_on=True)
                g.pause(False)
                break
            if fl and tries >= 4:
                g.pause(True)
                time.sleep(0.3)
                pair('m4_flip_%s' % court, first_on=True)
                g.pause(False)
                break
            time.sleep(0.8)


def phase_ghostscale():
    """ghost-pip scale (0.9333) + the pop() overshoot (1.15), forced on live sports pips of a paused frame (sports has no ghosts)."""
    for court, kits, sd in [('long_haul', Z, 244701), ('minefield', ZD, 244702)]:
        print('== scale', court, flush=True)
        live(court, kits=kits, sd=sd, mark=True, extra=V1)
        g.settle(15)
        time.sleep(1.0)
        g.pause(True)
        time.sleep(0.3)
        g.ev('''var m = get_tree().current_scene
var k = 0
for p in m._pips._pips:
	p.scale = Vector2.ONE * (Tuning.ghost_pip_scale if k % 2 == 0 else 1.15)
	k += 1
return true''')
        time.sleep(0.3)
        pair('m4_scale_%s' % court, first_on=True)
        g.pause(False)


def phase_burst():
    """moving tags, mark ON: 12 frames at ~0.08 s (keyline shimmer check on a moving tag)."""
    live('long_haul', kits=Z, sd=244801, mark=True)
    g.settle(15)
    time.sleep(1.0)
    rows = []
    for k in range(12):
        rows.append(g.pips())
        g.shot('build_m4_burst_%02d.png' % k)
        time.sleep(0.05)
    json.dump(rows, open(OUT + '/build_m4_burst.json', 'w'), indent=1)


def phase_modes():
    """no mark outside sports: Brawl + Trials with the switch ON."""
    for mode, extra in [('brawl', 'cfg.arena_mode = MatchConfig.ArenaMode.SINGLE\ncfg.single_arena_path = "res://levels/atoll.json"'),
                        ('trials', '')]:
        print('==', mode, flush=True)
        g.mark(True)
        g.ev('''SportsMode.wk244c_qa_kits = []
GameConfig.reset_to_defaults()
var cfg = GameConfig.match_config
cfg.mode_id = &"%s"
cfg.human_count = 1
cfg.bot_count = 3
%s
get_tree().paused = false
get_tree().change_scene_to_file("res://scenes/Arena.tscn")
return true''' % (mode, extra))
        time.sleep(2.0)
        g.wait_state('COMBAT', 30)
        time.sleep(0.8)   # intro tags visible
        for f in range(2):
            g.pause(True)
            time.sleep(0.3)
            st = g.ev('''var m = get_tree().current_scene
var out = {"mode": str(m._config.mode_id), "flag": Tuning.wk244d_team_mark, "marks": m._pips.wk244d_marks(), "pips": []}
for p in m._pips._pips:
	out["pips"].append({"tag": p.get_node("Tab/Box/Label").text, "vis": p.visible, "a": p.modulate.a, "team": p.team(),
		"mark_vis": p.get_node("TeamMark").visible, "mark_in_tree": p.get_node("TeamMark").is_visible_in_tree(), "rim": p.get_node("TeamRim").visible})
return out''')
            print(' ', json.dumps(st), flush=True)
            json.dump(st, open(OUT + '/build_m4_nomark_%s_f%d.json' % (mode, f), 'w'), indent=1)
            g.shot('build_m4_nomark_%s_f%d.png' % (mode, f))
            g.pause(False)
            time.sleep(3.0)


def phase_perf():
    """frame time, mark ON vs OFF, same paused sports frame (4 marks drawn), alternating 6 x 3 s windows."""
    live('long_haul', kits=Z, sd=244901, mark=False)
    g.settle(15)
    g.pause(True)
    g.ev('''RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
return true''')
    res = {'on': [], 'off': []}
    for rep in range(6):
        for on in ([False, True] if rep % 2 == 0 else [True, False]):
            g.mark(on)
            time.sleep(0.6)
            vals = []
            for s in range(15):
                v = g.ev('''var rid = get_viewport().get_viewport_rid()
return [RenderingServer.viewport_get_measured_render_time_cpu(rid) + RenderingServer.get_frame_setup_time_cpu(), RenderingServer.viewport_get_measured_render_time_gpu(rid), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0]''')
                vals.append(v)
                time.sleep(0.15)
            res['on' if on else 'off'].append(vals)
    json.dump(res, open(OUT + '/build_m4_perf.json', 'w'), indent=1)
    import statistics as stt
    for k in ('off', 'on'):
        flat = [v for blk in res[k] for v in blk]
        print(k, 'cpu render+setup ms med %.3f' % stt.median(x[0] for x in flat), 'gpu ms med %.3f' % stt.median(x[1] for x in flat),
              'process ms med %.3f' % stt.median(x[2] for x in flat), flush=True)
    g.pause(False)


if __name__ == '__main__':
    fn = globals()['phase_' + PHASE]
    fn(*sys.argv[3:])
