"""WK-244c AD F4 check (no change): is a kickoff gate pole drawn at kickoff on HEAD? Rocketball on MINEFIELD (port argv[1]); samples
the tree for KickoffGate nodes and screenshots the kickoff window (stage load -> GO -> +3.5 s), plus a goal -> re-kickoff."""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 9105
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3fix/F4_kickoff'
os.makedirs(OUT, exist_ok=True)
d = D(PORT)
d.ev('''SportsMode.wk244c_qa_kits = [["pine", 0], ["wine", 0], ["blue", 1], ["aqua", 1]]
GameConfig.reset_to_defaults()
var cfg = GameConfig.match_config
cfg.mode_id = &"rocketball"
cfg.human_count = 1
cfg.bot_count = 3
cfg.arena_mode = MatchConfig.ArenaMode.SINGLE
cfg.single_arena_path = "res://levels/sports/minefield.json"
cfg.goals_to_win = 99
get_tree().paused = false
get_tree().change_scene_to_file("res://scenes/Arena.tscn")
return true''')
PROBE = '''var n = 0
var vis = 0
for x in get_tree().root.find_children("*", "", true, false):
	var sc = x.get_script()
	if sc != null and str(sc.resource_path).ends_with("KickoffGate.gd"):
		n += 1
		if x is CanvasItem and x.is_visible_in_tree():
			vis += 1
return [Tuning.sports_kickoff_rule, n, vis, Engine.get_frames_drawn()]'''
log = []
t0 = time.time()
for i in range(14):
    r = d.ev(PROBE)
    f = '%s/kickoff_%02d.png' % (OUT, i)
    d.c.screenshot(f)
    log.append([round(time.time() - t0, 2), r, os.path.basename(f)])
    print(log[-1], flush=True)
    time.sleep(0.45)
json.dump(log, open(OUT + '/probe.json', 'w'))
d.ev('SportsMode.wk244c_qa_kits = []\nreturn true')
