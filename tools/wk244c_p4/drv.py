"""WK-244c rendered QA driver (pass the port: D(9103)). Helpers over tools/gbplay.py's GameClient."""
import sys, time, json, os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import gbplay  # noqa

OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c'
os.makedirs(OUT, exist_ok=True)
BTN = {'A': 0, 'B': 1, 'X': 2, 'Y': 3, 'BACK': 4, 'START': 6, 'UP': 11, 'DOWN': 12, 'LEFT': 13, 'RIGHT': 14}


class D:
    def __init__(self, port=9102):
        self.c = gbplay.GameClient(port=port)
        self.log = []

    def ev(self, code):
        r = self.c.send('eval', {'code': code})
        return r.get('result')

    def key(self, k, wait=0.25):
        self.c.send('key_press', {'key': k})
        time.sleep(wait)

    def hold_key(self, k, secs):
        self.c.send('key_hold', {'key': k})
        time.sleep(secs)
        self.c.send('key_release', {'key': k})

    def pad(self, dev, b, wait=0.25, hold=0.06):
        idx = BTN[b]
        self.c.send('gamepad', {'type': 'button', 'index': idx, 'value': 1.0, 'device': dev})
        time.sleep(hold)
        self.c.send('gamepad', {'type': 'button', 'index': idx, 'value': 0.0, 'device': dev})
        time.sleep(wait)

    def pad_hold(self, dev, b, secs):
        idx = BTN[b]
        self.c.send('gamepad', {'type': 'button', 'index': idx, 'value': 1.0, 'device': dev})
        time.sleep(secs)
        self.c.send('gamepad', {'type': 'button', 'index': idx, 'value': 0.0, 'device': dev})

    def stick(self, dev, axis, val, secs=0.1, wait=0.25):
        self.c.send('gamepad', {'type': 'axis', 'index': axis, 'value': val, 'device': dev})
        time.sleep(secs)
        self.c.send('gamepad', {'type': 'axis', 'index': axis, 'value': 0.0, 'device': dev})
        time.sleep(wait)

    def shot(self, name):
        p = OUT + '/' + name
        self.c.screenshot(p)
        return p

    def cur(self):
        return self.ev("var sh = get_tree().current_scene\nif sh.get('_cur') != null:\n\treturn sh._cur.name\nreturn sh.name")

    def seats(self):
        return self.ev('''var l = get_tree().current_scene._cur
var out = []
for i in range(4):
	var s = l.slots[i]
	if s["state"] == "EMPTY":
		out.append(null)
	else:
		out.append([s["state"], s["device"], l._heroes[int(s["goat"])]["id"], l.slot_team(i), l._slot_views[i].qa_kit() if l._slot_views[i].has_method("qa_kit") else {}])
return out''')

    def ui_log(self, n=8):
        return self.ev('var a = AudioManager.get("ui_log")\nif a == null:\n\treturn null\nreturn a.slice(maxi(0, a.size() - %d))' % n)

    def p(self, *a):
        s = ' '.join(str(x) for x in a)
        print(s, flush=True)
        self.log.append(s)

    def save_log(self, name):
        open(OUT + '/' + name, 'w').write('\n'.join(self.log) + '\n')
