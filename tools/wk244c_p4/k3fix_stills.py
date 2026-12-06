"""WK-244c kit 3 AD fix pass (docs/audit/2026-12-06_wk244c_kit3_ad_shipped.md) in-game stills on a GB_WK244C=1 game (port argv[1],
default 9105), LONG HAUL, staged on a paused tree with p1v3_proof.py's STAGE.
  F1: charge, all 10 goats both teams (5 kits), LONG HAUL 0.60 + 5x nearest crops, and zoom 0.92 + 3x  -> k3fix/F1_charge/
  F3: idle_r dmg0 / 1 / 2, CANDY + COBALT (IMP / BUTCH both teams), 5x crops + measured pack colour     -> k3fix/F3_dmg/
  F3N: the same on MINEFIELD (night)                                                                       -> k3fix/F3_dmg_night/
Usage: python tools/wk244c_p4/k3fix_stills.py [port] [F1|F3|F3N|all]"""
import json, time, sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 9105
WHAT = sys.argv[2] if len(sys.argv) > 2 else 'all'
src = open(os.path.join(HERE, 'p1v3_proof.py')).read().split('for ki, kit in enumerate(KITS):')[0]
assert src.count('D(9103)') == 1
src = src.replace('D(9103)', 'D(%d)' % PORT)
# the rim state rides the log too (F1: use_flame on the charge pose)
assert src.count('p.wk244c_pack_state(), ') == 1
src = src.replace('p.wk244c_pack_state(), ', 'p.wk244c_pack_state().merged({"rim": p.wk244c_rim_state()}), ')
# dmg0 must also run _update_visual (p2_dmg.py note)
src = src.replace('	if dmg > 0 or flash:', '	if true:')
ns = {'__name__': 'k3fix', '__file__': os.path.join(HERE, 'p1v3_proof.py')}
exec(src, ns)
d, LAUNCH, shot, SHIPPED, NAMES, log = ns['d'], ns['LAUNCH'], ns['shot'], ns['SHIPPED'], ns['NAMES'], ns['log']
BASE = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/k3fix'


def run(kits, outdir, fn):
    ns['OUT'] = BASE + '/' + outdir
    os.makedirs(ns['OUT'], exist_ok=True)
    del log[:]
    for ki, kit in enumerate(kits):
        d.ev(LAUNCH % json.dumps(kit))
        time.sleep(10)
        d.ev('get_tree().paused = true\nreturn true')
        tag = 'k%d_%s' % (ki + 1, '_'.join(NAMES[g[0]] + ('R' if g[1] == 0 else 'B') for g in kit))
        fn(ki, tag, kit)
        d.ev('get_tree().paused = false\nreturn true')
    d.ev('SportsMode.wk244c_qa_kits = []\nreturn true')
    json.dump(log, open(ns['OUT'] + '/states.json', 'w'), indent=0, default=str)


if WHAT in ('F1', 'all'):
    KITS = [
        [['wine', 0], ['yellow', 0], ['pink', 1], ['orange', 1]],
        [['pink', 0], ['orange', 0], ['wine', 1], ['yellow', 1]],
        [['indigo', 0], ['pine', 0], ['blue', 1], ['aqua', 1]],
        [['blue', 0], ['aqua', 0], ['indigo', 1], ['pine', 1]],
        [['purple', 0], ['green', 0], ['purple', 1], ['green', 1]],
    ]

    def f1(ki, tag, kit):
        shot(tag + '_charge', kit, 'charge', SHIPPED)
        shot(tag + '_idle_r', kit, 'idle_r', SHIPPED)   # the flame mask unbinds on the idle swap
        if ki in (0, 2):
            shot(tag + '_charge_zoom092', kit, 'charge', SHIPPED, zoom=0.92, crop_z=3)
    run(KITS, 'F1_charge', f1)

if WHAT in ('F3', 'F3N', 'all'):
    KITS = [
        [['wine', 0], ['blue', 0], ['pink', 1], ['orange', 1]],     # IMP + BUTCH CANDY, POGO + BILLY COBALT
        [['yellow', 0], ['aqua', 0], ['wine', 1], ['blue', 1]],     # PUFF + CHIVO CANDY, IMP + BUTCH COBALT
    ]

    def f3(ki, tag, kit):
        for dmg in (0, 1, 2):
            shot('%s_idle_r_dmg%d' % (tag, dmg), kit, 'idle_r', SHIPPED, dmg=dmg)
    if WHAT in ('F3', 'all'):
        run(KITS, 'F3_dmg', f3)
    if WHAT in ('F3N', 'all'):
        ns['LAUNCH'] = LAUNCH = LAUNCH.replace('long_haul.json', 'minefield.json')
        run(KITS, 'F3_dmg_night', f3)
print('done')
