"""WK-244c kit 3 end-card pass still: 2v2 Rocketball LONG HAUL (IMP + BILLY RED, PUFF + BUTCH BLUE, GB_WK244C=1), then the sports
HUD's own _show_victory(mode) with the score set to RED 3 - 1 BLUE and the runner state set to MATCH_END (presented directly: the
real _enter_match_end would call Settings.record_sports_result, which writes the user's settings file).
Port argv[1] (default 9105). -> k3fix/endcard/"""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 9105
# argv[2] = kits (skin:team,...; default the IMP / BILLY vs PUFF / BUTCH set), argv[3] = winner 0 RED / 1 BLUE, argv[4] = file tag
KITS = [[k.split(':')[0], int(k.split(':')[1])] for k in (sys.argv[2] if len(sys.argv) > 2 else 'wine:0,orange:0,yellow:1,blue:1').split(',')]
WIN = int(sys.argv[3]) if len(sys.argv) > 3 else 0
TAG = sys.argv[4] if len(sys.argv) > 4 else 'E01'
SCORE = [3, 1] if WIN == 0 else [1, 3]
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3fix/endcard'
os.makedirs(OUT, exist_ok=True)
d = D(PORT)
d.ev('''SportsMode.wk244c_qa_kits = %s
GameConfig.reset_to_defaults()
var cfg = GameConfig.match_config
cfg.mode_id = &"rocketball"
cfg.human_count = 1
cfg.bot_count = 3
cfg.arena_mode = MatchConfig.ArenaMode.SINGLE
cfg.single_arena_path = "res://levels/sports/long_haul.json"
cfg.goals_to_win = 99
get_tree().paused = false
get_tree().change_scene_to_file("res://scenes/Arena.tscn")
return true''' % json.dumps(KITS))
time.sleep(14)
r = d.ev('''var m = get_tree().current_scene
var mode = m._mode
var hud = m.get_node("SportsHUD")
mode._team_scores = %s
m.state = "MATCH_END"
hud._show_victory(mode)
return true''' % json.dumps(SCORE))
print(r)
time.sleep(5)
r = d.ev('''var v = get_tree().current_scene.get_node("SportsHUD")._victory
var out = []
for s in v._slots:
	var b = s["bust"]
	var rim = b.get_node_or_null("BustRim")
	out.append(["bust", str(b.texture.resource_path).get_file(), b.material != null, rim != null and rim.visible, b.flip_h])
for row in v._rows:
	var h = row.get_node_or_null("RowBox/Head")
	if h != null:
		out.append(["row", str(h.texture.resource_path).get_file() if h.texture else "", h.material != null])
return out''')
print(json.dumps(r))
d.c.screenshot(OUT + '/%s_endcard.png' % TAG)
json.dump(r, open(OUT + '/%s_endcard_state.json' % TAG, 'w'), indent=1)
d.ev('SportsMode.wk244c_qa_kits = []\nreturn true')
