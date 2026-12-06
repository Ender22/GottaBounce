"""WK-244d build checks driver (gameplay-programmer pre-blind checks). Live 1920x1080 game, GB_WK244C=1.
usage: python drv244d.py <port> <phase> [args]"""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import gbplay  # noqa

OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244d'
os.makedirs(OUT, exist_ok=True)

COURTS = {
    'long_haul': ('rocketball', 'res://levels/sports/long_haul.json'),
    'the_box': ('rocketball', 'res://levels/sports/the_box.json'),
    'beach': ('dropshot', 'res://levels/sports/dropshot_beach.json'),
    'minefield': ('rocketball', 'res://levels/sports/minefield.json'),
}
Z = [['blue', 0], ['aqua', 0], ['pink', 1], ['wine', 1]]


class G:
    def __init__(self, port):
        self.port = port
        self.c = gbplay.GameClient(port=port)

    def ev(self, code):
        r = self.c.send('eval', {'code': code})
        if not r.get('success', True) or ('error' in r and r['error']):
            print('EVAL ERR', r, file=sys.stderr)
        return r.get('result')

    def shot(self, name):
        p = name if os.path.isabs(name) else OUT + '/' + name
        self.c.screenshot(p)
        return p

    def launch(self, mode, path, kits=None, humans=0, bots=4, team_ids=None, sd=-1, extra=''):
        if sd >= 0:
            self.ev('seed(%d)\nreturn true' % sd)
        code = '''SportsMode.wk244c_qa_kits = %s
GameConfig.reset_to_defaults()
var cfg = GameConfig.match_config
cfg.mode_id = &"%s"
cfg.human_count = %d
cfg.bot_count = %d
%s
cfg.arena_mode = MatchConfig.ArenaMode.SINGLE
cfg.single_arena_path = "%s"
cfg.goals_to_win = 99
%s
get_tree().paused = false
get_tree().change_scene_to_file("res://scenes/Arena.tscn")
return true''' % (json.dumps(kits or []), mode, humans, bots,
                  ('cfg.team_ids = %s' % json.dumps(team_ids)) if team_ids is not None else '', path, extra)
        return self.ev(code)

    def state(self):
        return self.ev('''var m = get_tree().current_scene
if m == null or not ("players" in m):
	return null
return str(m.state)''')

    def wait_state(self, want='COMBAT', t=25.0):
        t0 = time.time()
        while time.time() - t0 < t:
            s = self.state()
            if s == want:
                return True
            time.sleep(0.3)
        return False

    def pause(self, on=True):
        self.ev('get_tree().paused = %s\nreturn true' % ('true' if on else 'false'))

    def pips(self):
        """per pip: tab/rim rects (screen), mark state."""
        return self.ev('''var m = get_tree().current_scene
var pp = m.get("_pips")
if pp == null:
	for n in m.find_children("*", "", true, false):
		if n.has_method("wk244d_marks"):
			pp = n
			break
if pp == null:
	return null
var out = []
var ds = pp.debug_state()
var mk = pp.wk244d_marks()
for i in range(ds.size()):
	var d = ds[i]
	var p = pp._pips[i]
	var lr = p.local_rect()
	var tr = p.tab_rect()
	var row = {"i": i, "tag": d["tag"], "sub": d["sub"], "vis": d["visible"], "a": d["alpha"], "team": d["team"],
		"pos": [p.position.x, p.position.y], "scale": p.scale.x,
		"lrect": [lr.position.x, lr.position.y, lr.size.x, lr.size.y], "trect": [tr.position.x, tr.position.y, tr.size.x, tr.size.y],
		"cap": p.cap_side(), "th": p.tab_height(), "ph": p.pip_height(), "z": p.z_index}
	if i < mk.size():
		var e = mk[i]
		var r = e["rect"]
		var g = e["glyph_rect"]
		var rr = e["rim"]
		row["mark"] = {"glyph": e["glyph"], "vis": e["visible"], "rect": [r.position.x, r.position.y, r.size.x, r.size.y],
			"g": [g.position.x, g.position.y, g.size.x, g.size.y], "rim": [rr.position.x, rr.position.y, rr.size.x, rr.size.y],
			"alpha": e["alpha"], "pip_a": e["pip_a"], "cap": e["cap_side"]}
	out.append(row)
return {"mode": str(m._config.mode_id), "marks_n": mk.size(), "rows": out}''')

    def mark(self, on):
        return self.ev('''var m = get_tree().current_scene
for n in m.find_children("*", "", true, false):
	if n.has_method("wk244d_set"):
		n.wk244d_set(%s)
		return true
Tuning.wk244d_team_mark = %s
return false''' % ((('true' if on else 'false'),) * 2))

    def settle(self, t=12.0, want=0.70):
        """wait until every visible pip sits at the settled alpha."""
        t0 = time.time()
        while time.time() - t0 < t:
            p = self.pips()
            if p and all((not r['vis']) or abs(r['a'] - want) < 0.005 for r in p['rows']) and any(r['vis'] for r in p['rows']):
                return p
            time.sleep(0.25)
        return self.pips()


if __name__ == '__main__':
    g = G(int(sys.argv[1]))
    print(json.dumps(g.pips(), indent=1))
