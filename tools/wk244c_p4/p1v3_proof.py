"""WK-244c P1 v3 in-game proof (masks c51bb4d) on 9103 (GB_WK244C=1, kit 3, LONG HAUL), staged on a paused tree.
AD list (docs/audit/2026-12-06_wk244c_p1_masks_ad.md 'What the in-game proof frames must show'):
 1 charge, all 10 goats, LONG HAUL + 5x crops (shipped CANDY / COBALT, plus two 4-paint passes: CANDY stripes, COBALT solid,
   QA-only chequer, QA-only alt stripes, rotated so every goat wears a pattern)
 2 squash CHIVO / BUTCH / GRIT / MOPE (shipped + chequer)   3 idle PUFF / BUTCH / IMP (all 10 shown)
 4 closest camera zoom 0.92: one charge + one squash frame   5 both facings + hit flash + damage Lv1 / Lv2 on one kit
Crops are NEAREST from the raw 1080p frame (pixel-honest). Writes tools/out/wk/WK-244c/p1v3_proof/."""
import time, json, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from drv import D
from PIL import Image, ImageDraw
OUT = 'D:/Projects/GottaBounce/tools/out/wk/WK-244c/p1v3_proof'
os.makedirs(OUT, exist_ok=True)
d = D(9103)
NAMES = {'pink': 'POGO', 'orange': 'BILLY', 'wine': 'IMP', 'yellow': 'PUFF', 'purple': 'VEX', 'blue': 'BUTCH', 'green': 'ZIGGY',
         'aqua': 'CHIVO', 'pine': 'GRIT', 'indigo': 'MOPE'}
LAUNCH = '''SportsMode.wk244c_qa_kits = %s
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
return true'''
# paints: None = shipped (team), else [kind, paint_a rgb, paint_b rgb, label]
CANDY = None
CHEQ = [2, [0.16, 0.52, 0.24], [1.0, 0.945, 0.863], 'QA CHEQUER']
ALT = [1, [0.42, 0.18, 0.66], [0.97, 0.97, 0.97], 'QA STRIPES']
STAGE = '''var m = get_tree().current_scene
if m._pips != null:
	m._pips.visible = false
var arcs = m.find_child("WK183FuelArcs", true, false)
if arcs != null:
	arcs.visible = false
var cam = get_viewport().get_camera_2d()
var zq = %s
if zq > 0.0:
	cam.zoom = Vector2(zq, zq)
	cam.force_update_scroll()
var c = cam.get_screen_center_position()
var st = "%s"
var paints = %s
var dmg = %d
var flash = %s
var out = []
var i = 0
for p in m.players:
	p.visible = true
	p.modulate.a = 1.0
	p._spawn_protect = 0.0
	p._flash_timer = 0.0
	p.damage_level = 0
	p.global_position = c + Vector2(-480.0 + 320.0 * i, -60.0) * (0.62 / cam.zoom.x)
	p._body.rotation = 0.0
	p._body.scale = Vector2.ONE
	p._sb_aiming = false
	p._charge_flight_t = 0.0
	p._squash_timer = 0.0
	p._facing = -1 if st == "idle_l" else 1
	p._skin_flip.scale.x = float(p._facing)
	if st == "squash":
		p._pose = &"squash"
		p._apply_squash_sprite()
	elif st == "charge":
		p._sb_aiming = true
		p._sb_aim_t = 0.9
		p._update_visual(Vector2.RIGHT, false, true, false, 0.0)
	else:
		p._pose = &"idle"
		p._apply_idle_sprite()
	if st != "charge":
		p._charge_ring.visible = false
		p._ring_bg.visible = false
	p._skin_flip.scale.x = float(p._facing)
	p._wk244c_sync_rim()
	p._wk244c_sync_pack()
	if p._wk244c_pack != null:
		var red = p.wk244c_team == 0
		var pt = paints[i]
		if pt == null:
			p._wk244c_pack.set_shader_parameter("kind", Tuning.wk244_pack_red_kind if red else Tuning.wk244_pack_blue_kind)
			p._wk244c_pack.set_shader_parameter("paint_a", Tuning.wk244_pack_red_a if red else Tuning.wk244_pack_blue_a)
			p._wk244c_pack.set_shader_parameter("paint_b", Tuning.wk244_pack_red_b if red else Tuning.wk244_pack_blue_b)
		else:
			p._wk244c_pack.set_shader_parameter("kind", int(pt[0]))
			p._wk244c_pack.set_shader_parameter("paint_a", Color(pt[1][0], pt[1][1], pt[1][2]))
			p._wk244c_pack.set_shader_parameter("paint_b", Color(pt[2][0], pt[2][1], pt[2][2]))
	if dmg > 0 or flash:
		p.damage_level = dmg
		p._flash_timer = 0.2 if flash else 0.0
		var hz = Tuning.dmg_pulse_slow_hz if dmg == 1 else Tuning.dmg_pulse_fast_hz
		p._anim_t = 0.25 / hz
		p._update_visual(Vector2.RIGHT, false, false, false, 0.0)
		p._skin_flip.scale.x = float(p._facing)
	var s = p.get_global_transform_with_canvas().origin
	out.append([p.skin, p.wk244c_team, s.x, s.y, p.wk244c_pack_state(), p._dmg_overlay.visible, p._sprite.self_modulate.r])
	i += 1
return [out, cam.zoom.x]'''

KITS = [
    [['wine', 0], ['yellow', 0], ['pink', 1], ['orange', 1]],
    [['pink', 0], ['orange', 0], ['wine', 1], ['yellow', 1]],
    [['indigo', 0], ['pine', 0], ['blue', 1], ['aqua', 1]],
    [['blue', 0], ['aqua', 0], ['indigo', 1], ['pine', 1]],
    [['purple', 0], ['green', 0], ['wine', 1], ['yellow', 1]],
]
SHIPPED = [None, None, None, None]
P4A = [None, CHEQ, None, ALT]     # CANDY, chequer, COBALT, alt stripes
P4B = [CHEQ, None, ALT, None]     # chequer, CANDY, alt stripes, COBALT
log = []
groups = {}


def pname(pt, team):
    if pt is None:
        return 'CANDY' if team == 0 else 'COBALT'
    return pt[3]


def shot(tag, kit, st, paints, zoom=0.0, dmg=0, flash=False, crop_z=5):
    r = d.ev(STAGE % (zoom, st, json.dumps(paints), dmg, 'true' if flash else 'false'))
    info, cz = r
    time.sleep(0.35)
    f = '%s/%s.png' % (OUT, tag)
    d.c.screenshot(f)
    im = Image.open(f).convert('RGB')
    k = cz / 0.62
    tiles = []
    for i, (sk, team, x, y, ps, dov, smr) in enumerate(info):
        hw, up, dn = int(70 * k), int(55 * k), int(40 * k)
        c = im.crop((int(x) - hw, int(y) - up, int(x) + hw, int(y) + dn))
        c = c.resize((c.size[0] * crop_z, c.size[1] * crop_z), Image.NEAREST)
        lab = '%s %s %s %s  %s%s' % (NAMES[sk], 'RED' if team == 0 else 'BLUE', pname(paints[i], team), st,
                                       'zoom %.2f ' % cz, ('dmg%d ' % dmg if dmg else '') + ('FLASH' if flash else ''))
        dr = ImageDraw.Draw(c)
        dr.rectangle([0, 0, 8 + 7 * len(lab), 16], fill=(20, 16, 14))
        dr.text((4, 3), lab, fill=(255, 240, 120))
        tiles.append(c)
        log.append({'tag': tag, 'skin': sk, 'name': NAMES[sk], 'team': team, 'state': st, 'paint': pname(paints[i], team),
                     'zoom': cz, 'dmg': dmg, 'flash': flash, 'overlay_visible': dov, 'self_mod_r': smr, 'pack': ps})
    w, h = tiles[0].size
    row = Image.new('RGB', (4 * w + 30, h), (0, 0, 0))
    for i, t in enumerate(tiles):
        row.paste(t, (i * (w + 10), 0))
    row.save('%s/%s_x%d.png' % (OUT, tag, crop_z))
    print(tag, 'zoom %.2f' % cz, [(NAMES[a[0]], a[1], round(a[2]), round(a[3]), a[4].get('kind'), a[5]) for a in info], flush=True)


for ki, kit in enumerate(KITS):
    d.ev(LAUNCH % json.dumps(kit))
    time.sleep(10)
    d.ev('get_tree().paused = true\nreturn true')
    tag = 'k%d_%s' % (ki + 1, '_'.join(NAMES[g[0]] + ('R' if g[1] == 0 else 'B') for g in kit))
    shot(tag + '_charge', kit, 'charge', SHIPPED)
    shot(tag + '_charge_4paintA', kit, 'charge', P4A)
    shot(tag + '_charge_4paintB', kit, 'charge', P4B)
    shot(tag + '_idle_r', kit, 'idle_r', SHIPPED)
    shot(tag + '_idle_l', kit, 'idle_l', SHIPPED)
    shot(tag + '_squash', kit, 'squash', SHIPPED)
    if ki in (2, 3):   # CHIVO / BUTCH / GRIT / MOPE squash under a pattern too
        shot(tag + '_squash_4paintA', kit, 'squash', P4A)
    if ki == 0:        # item 5: hit flash + damage Lv1 / Lv2 (IMP + PUFF CANDY, POGO + BILLY COBALT), both facings
        shot(tag + '_idle_r_flash', kit, 'idle_r', SHIPPED, flash=True)
        shot(tag + '_idle_r_dmg1', kit, 'idle_r', SHIPPED, dmg=1)
        shot(tag + '_idle_r_dmg2', kit, 'idle_r', SHIPPED, dmg=2)
        shot(tag + '_idle_l_dmg2', kit, 'idle_l', SHIPPED, dmg=2)
    if ki in (2, 3):   # item 4: closest camera, zoom 0.92 (BUTCH / MOPE / GRIT / CHIVO: three rear caps + new CHIVO squash)
        shot(tag + '_charge_zoom092', kit, 'charge', P4A if ki == 2 else SHIPPED, zoom=0.92, crop_z=3)
        shot(tag + '_squash_zoom092', kit, 'squash', SHIPPED, zoom=0.92, crop_z=3)
    d.ev('get_tree().paused = false\nreturn true')
d.ev('SportsMode.wk244c_qa_kits = []\nreturn true')
json.dump(log, open(OUT + '/p1v3_pack_states.json', 'w'), indent=0)
print('done', len(log))
