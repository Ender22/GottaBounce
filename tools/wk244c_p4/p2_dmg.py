"""WK-244c damage tint on the painted pack: stills at the LONG HAUL camera (9103, GB_WK244C=1, kit 3), CANDY + COBALT packs at dmg0 /
Lv1 / Lv2 (overlay alpha at the pulse PEAK = the strongest flush), both facings, full frames + 5x nearest crops ->
tools/out/wk/WK-244c/p2_dmg/. Staging = p1v3_proof.py (paused tree). Before-fix reference: p1v3_proof/k1_*_dmg*_x5.png."""
import json, time, sys, os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'p1v3_proof.py')).read()
ns = {'__name__': 'p2dmg', '__file__': os.path.join(os.path.dirname(os.path.abspath(__file__)), 'p1v3_proof.py')}
exec(src.split('for ki, kit in enumerate(KITS):')[0], ns)
ns['OUT'] = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/p2_dmg'
import os
os.makedirs(ns['OUT'], exist_ok=True)
# dmg0 must also run _update_visual (the paused tree never does), or a dmg0 still keeps the previous shot's overlay
assert ns['STAGE'].count('	if dmg > 0 or flash:') == 1
ns['STAGE'] = ns['STAGE'].replace('	if dmg > 0 or flash:', '	if true:')
d, LAUNCH, shot, SHIPPED, NAMES = ns['d'], ns['LAUNCH'], ns['shot'], ns['SHIPPED'], ns['NAMES']
KITS = [
    [['wine', 0], ['blue', 0], ['pink', 1], ['orange', 1]],     # IMP + BUTCH CANDY, POGO + BILLY COBALT
    [['yellow', 0], ['aqua', 0], ['wine', 1], ['blue', 1]],     # PUFF + CHIVO CANDY, IMP + BUTCH COBALT
]
for ki, kit in enumerate(KITS):
    d.ev(LAUNCH % json.dumps(kit))
    time.sleep(10)
    d.ev('get_tree().paused = true\nreturn true')
    tag = 'k%d_%s' % (ki + 1, '_'.join(NAMES[g[0]] + ('R' if g[1] == 0 else 'B') for g in kit))
    for face in ('idle_r', 'idle_l'):
        for dmg in (0, 1, 2):
            shot('%s_%s_dmg%d' % (tag, face, dmg), kit, face, SHIPPED, dmg=dmg)
    d.ev('get_tree().paused = false\nreturn true')
d.ev('SportsMode.wk244c_qa_kits = []\nreturn true')
print('done')
