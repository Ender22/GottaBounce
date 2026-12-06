"""WK-244c kit 3 bust / tray pass stills (AD gate): 2 seats (one RED, one BLUE) incl. BILLY + PUFF busts, the bust before and after
one TEAM flip, a 3-CPU sports tray. Port argv[1] (default 9105), game on the title, GB_WK244C=1. -> k3fix/lobby/"""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 9105
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3fix/lobby'
os.makedirs(OUT, exist_ok=True)
d = D(PORT)


def shot(n):
    time.sleep(0.6)
    d.c.screenshot(OUT + '/' + n)
    print('shot', n, flush=True)


def state():
    return d.ev('''var l = get_tree().current_scene._cur
var out = []
for i in range(4):
	var s = l.slots[i]
	if s["state"] == "EMPTY":
		out.append(null)
	else:
		out.append([l._heroes[int(s["goat"])]["id"], l.slot_team(i), l._slot_views[i].qa_bust_pack()])
var tray = []
for c in l._cpu_chips:
	if c.visible:
		var h = c.get_node("Box/Head")
		var m = h.material
		tray.append([str(h.texture.resource_path).get_file(), m != null, str(m.get_shader_parameter("pack_mask").resource_path).get_file() if m != null else ""])
return [out, tray]''')


def goat(i):
    return d.ev('var l = get_tree().current_scene._cur\nreturn l._heroes[int(l.slots[%d]["goat"])]["id"]' % i)


# title -> ROCKETBALL (keyboard joins as P1)
d.key('ENTER', 1.5)
d.key('RIGHT', 0.3)
d.key('ENTER', 3.0)
print('screen', d.cur())
# P1 (keyboard): go to BILLY (RIGHT x5 from POGO)
for _ in range(5):
    d.key('RIGHT', 0.35)
print('p1 goat', goat(0))
# P2 joins on pad 0 (A), goes to PUFF (RIGHT x3)
d.pad(0, 'A', 1.0)
for _ in range(3):
    d.stick(0, 0, 1.0, 0.1, 0.35)
print('p2 goat', goat(1) if d.seats()[1] else None)
s = state()
print(json.dumps(s))
shot('L01_two_seats_before_flip.png')
# P1 TEAM row: DOWN, then flip to the other team
t_before = d.ev('return get_tree().current_scene._cur.slot_team(0)')
d.key('DOWN', 0.4)
d.key('RIGHT' if t_before == 0 else 'LEFT', 0.15)
shot('L02_p1_mid_flip.png')
time.sleep(0.5)
s2 = state()
print(json.dumps(s2))
shot('L03_p1_after_flip.png')
json.dump({'before': s, 'after_flip': s2}, open(OUT + '/lobby_state.json', 'w'), indent=1)
print('done')
