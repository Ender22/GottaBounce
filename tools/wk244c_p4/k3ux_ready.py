"""WK-244c UX U3 / U5 stills: all-READY band in the current lobby (P2 joins on pad 0; both ready), keyboard-only footer still first.
argv: port, tag. Lobby must be open with P1 on the keyboard. -> tools/out/wk/WK-244c/k3ux/"""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
PORT, TAG = int(sys.argv[1]), sys.argv[2]
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3ux'
d = D(PORT)
d.c.screenshot('%s/%s_kb_footer.png' % (OUT, TAG))   # U5: keyboard-only couch
d.pad(0, 'A', 1.2)       # P2 joins
d.pad(0, 'A', 0.8)       # P2 READY
d.key('ENTER', 1.2)      # P1 READY -> all READY band
d.c.screenshot('%s/%s_all_ready.png' % (OUT, TAG))
r = d.ev('''var l = get_tree().current_scene._cur
var out = []
for i in range(2):
	var v = l._slot_views[i]
	out.append([v._band_lifted, v._blurb.modulate.a, v._team_row.modulate.a, v._team_row.visible, v._flair_row.modulate.a, v._flair_row.visible])
return out''')
print(TAG, 'band / blurb a / team row a, vis / flair row a, vis:', json.dumps(r), flush=True)
d.key('ESC', 1.0)        # P1 un-READY -> band down
r2 = d.ev('''var l = get_tree().current_scene._cur
var v = l._slot_views[0]
return [v._band_lifted, v._blurb.modulate.a, v._team_row.modulate.a, v._flair_row.modulate.a]''')
print(TAG, 'after un-ready P1:', json.dumps(r2), flush=True)
d.c.screenshot('%s/%s_band_down.png' % (OUT, TAG))
