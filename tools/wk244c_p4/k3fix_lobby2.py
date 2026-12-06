"""WK-244c kit 3 bust / tray pass, part 2 (after k3fix_lobby.py): P2 backs out (3-CPU tray), P1 to PUFF; stills -> k3fix/lobby/"""
import sys, os, time, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
import importlib.util
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 9105
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3fix/lobby'
d = D(PORT)
spec = importlib.util.spec_from_file_location('l1', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'k3fix_lobby.py'))
src = open(spec.origin).read().split('# title -> ROCKETBALL')[0].replace('d = D(PORT)', 'd = DD')
ns = {'DD': d, '__file__': spec.origin}
exec(src, ns)
d.pad(0, 'B', 1.0)      # P2 backs out (leaves the seat)
d.key('UP', 0.4)        # P1 back to the GOAT row
for _ in range(2):      # BILLY -> ... -> PUFF: LEFT x2 (billy, vex, puff)
    d.key('LEFT', 0.4)
s = ns['state']()
print(json.dumps(s))
ns['shot']('L05_puff_3cpu_tray.png')
json.dump(s, open(OUT + '/lobby_state_puff_3cpu.json', 'w'), indent=1)
