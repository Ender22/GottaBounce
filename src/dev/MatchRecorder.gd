extends Node
## WK-93 per-frame match logger (dev tool). Installed on the scene-tree ROOT by RecordBoot so it survives
## the change into the match scene. Read-only toward the sim except: (a) it swaps every seat to an InputBot
## at the levels given (incl. the human seat 0), (b) the optional pendulum_test QA fixture teleports a
## player into a pendulum's path. Writes tools/out/rec/<name>/data.json:
##   {meta, combat_frame, frames:[{f, t, st, p:[{i,l,x,y,sx,sy,vx,vy,a,sa,stun,dead,fuel}]}],
##    aim_windows:[{who,lvl,f0,f1,ticks,max_step_deg,mean_step_deg,sweep_deg,cap_deg_tick,fired,path_deg}],
##    events:[{f,t,type,...}], hazards:[{name,kind,contact_mode,contacts,fast_contacts,smashes,shoves,immune,log}]}
## f = Engine.get_frames_drawn() at sample time == the Movie Maker frame index (frame%08d.png) — the
## stamp label prints the same number into the image so alignment can be checked by eye.
## WK-164 (sports): frames[].sb = ball {x,y,sx,sy}; p[].ro / p[].pa = the bot's last objective role (SportsMode.wk108b_role) and
## brain path (InputBot._wk161_path: plan / recover / refuel / aim / hunt); events touch / goal / under (CPU underside contact) /
## stuck (rising edge of the bot's motion-health stuck flag, live play only) / stuck_locked (WK-236: the same edge while the
## goat is frozen or the match is not in COMBAT / SUDDEN_DEATH, e.g. held in its kickoff slot during COUNTDOWN).
## sx/sy are WINDOW pixel coordinates (what the PNG shows), a = aim angle in degrees (super-aim arrow while
## aiming, else the last stick aim), sa = super-aiming.

var cfg: Dictionary = {}

var _scene: Node = null
var _hooked := false
var _frames: Array = []
var _events: Array = []
var _aim_windows: Array = []
var _aim_open := {}            # player idx -> {who,lvl,f0,ticks,prev,steps:[],path:[]}
var _combat_frame := -1
var _combat_time := 0.0
var _game_t := 0.0
var _capped := false           # WK-249 (BUG-5): finished on the frame cap, before `seconds` of COMBAT (meta.capped)
var _combat_acc := 0.0         # seconds spent in COMBAT / SUDDEN_DEATH (the `seconds` budget)
var _done := false
var _hazards: Array = []
var _pt_left := 0
var _pt_next := 0.0
var _pt_pending: Array = []    # {victim, hazard, smashes_before, deadline, f}
var _out_dir := ""
var _elim_stage := -1          # WK-37 QA fixture: stage index the `eliminate` seats were last knocked out in
var _elim_t := 0.0
var _shot_stage := -1          # WK-159 QA fixture: stage index the `ball_shot` last fired in
var _shot_t := 0.0             # WK-159
var _ball_track: Array = []    # WK-159: [{f, t, st, x, y, in, scored}] while the fixture is on
var _scrum_stage := -1         # WK-204 QA fixture: stage index the `aim_scrum` last ran in
var _scrum_t := 0.0            # WK-204
var _sp_ball: Node2D = null    # WK-164: the sports ball whose `touched` we listen to
var _sp_stuck := {}            # WK-164: player idx -> last seen InputBot._mh_in_stuck
var _course_jumped := false    # WK-210: the `course=` fixture ran

@onready var _stamp: Label = $Stamp/Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_out_dir = ProjectSettings.globalize_path("res://tools/out/rec/%s" % str(cfg.get("name", "rec")))
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var gdi := ProjectSettings.globalize_path("res://tools/out/rec/.gdignore")
	if not FileAccess.file_exists(gdi):
		var fi := FileAccess.open(gdi, FileAccess.WRITE)
		if fi != null:
			fi.close()
	_pt_left = int(cfg.get("pendulum_test", 0))
	$Stamp.visible = bool(cfg.get("stamp", true))

func _hook(cs: Node) -> void:
	_scene = cs
	_hooked = true
	var levels: Array = cfg.get("levels", [3, 3, 3, 3])
	var players: Array = cs.get("players")
	for i in range(players.size()):
		var p = players[i]
		var lvl: int = int(levels[i]) if i < levels.size() else 3
		if bool(cfg.get("climb", false)) and i == 0:   # WK-210 QA fixture: seat 0 flies at the Trials goal
			p.set_provider(ClimbBot.new(p, cs, lvl))
		elif bool(cfg.get("dry_press", false)) and i == 0:   # WK-232b QA fixture: seat 0 presses super on a dry tank
			var dp := DryPressBot.new(p, cs, lvl)
			dp.rec = self
			p.set_provider(dp)
		elif (cfg.get("lock_press", []) as Array).has(i):   # WK-20e QA fixture: super presses during the spawn blink
			p.set_provider(LockPressBot.new(p, cs, lvl))
		elif int(cfg.get("aim_scrum", 0)) > 0 and i > 0:   # WK-204 QA fixture: 3 aimers on seat 0
			var sb := ScrumBot.new(p, cs, lvl)
			sb.rec = self
			p.set_provider(sb)
		else:
			p.set_provider(InputBot.new(p, cs, lvl))
		var kh: int = maxi(int(cfg.get("keep_humans", 0)), 1 if bool(cfg.get("keep_human", false)) else 0)   # WK-245
		if p.is_in_group("human") and i >= kh:   # WK-220: keep_human=1 keeps seat 0's P1 tag; WK-245: keep_humans=N keeps seats 0..N-1
			p.remove_from_group("human")
		elif i < kh and not p.is_in_group("human"):   # WK-245: seats 1..N-1 join the "human" group (bot-driven P2..PN tags)
			p.add_to_group("human")
	var sk: Array = []   # WK-245 QA: each seat's goat skin (blind find-test answer key)
	for p2 in players:
		sk.append(str(p2.get("skin")) if is_instance_valid(p2) else "")
	cfg["skins"] = sk   # WK-245
	var pp0 = cs.get("_pips")   # WK-245: the tags were dressed before the seats changed group -> re-dress them (P# vs NAME CPU)
	if int(cfg.get("keep_humans", 0)) > 1 and pp0 != null and is_instance_valid(pp0) and "_owners" in pp0:   # WK-245
		pp0.set("_owners", [])   # WK-245: PlayerPips._sync_roster rebuilds every tag next frame
	EventBus.super_fired.connect(_on_super_fired)
	EventBus.smashed.connect(_on_smashed)
	EventBus.hazard_shoved.connect(_on_hazard_shoved)
	KillPipeline.killed.connect(_on_killed)
	if not EventBus.bleated.is_connected(_on_bleated):
		EventBus.bleated.connect(_on_bleated)
	if not EventBus.super_lock_pressed.is_connected(_on_super_lock_pressed):   # WK-20e
		EventBus.super_lock_pressed.connect(_on_super_lock_pressed)
	if not EventBus.wall_refund_cue.is_connected(_on_wall_refund_cue):   # WK-175c
		EventBus.wall_refund_cue.connect(_on_wall_refund_cue)   # WK-175c: ding / tok cue rate per recording
	if not EventBus.jet_sputtered.is_connected(_on_jet_sputtered):   # WK-48
		EventBus.jet_sputtered.connect(_on_jet_sputtered)   # WK-48: every cough + whether AudioManager played it
	if not EventBus.super_refused.is_connected(_on_super_refused):   # WK-232b
		EventBus.super_refused.connect(_on_super_refused)   # WK-232b: every refused-press cue + whether AudioManager played it
	if not EventBus.super_aim_started.is_connected(_on_wk232b_arm):   # WK-232b
		EventBus.super_aim_started.connect(_on_wk232b_arm)   # WK-232b: late_rescue (an arm within 0.5 s after the goat's own cue)
	if not EventBus.goal_scored.is_connected(_on_goal_scored):   # WK-164
		EventBus.goal_scored.connect(_on_goal_scored)   # WK-164: own goals + who touched last (role / path)
	if not EventBus.surface_bounced.is_connected(_on_surface_bounced):   # WK-164
		EventBus.surface_bounced.connect(_on_surface_bounced)   # WK-164: CPU underside contacts
	_collect_hazards(cs)
	var pd = cs.get("_pu_director")   # WK-263: regular power-up beats as events (pu_tel / pu_live / pu_end / pu_hold, with the frame f)
	if pd != null and is_instance_valid(pd) and pd.has_signal("wk263_event") and not pd.wk263_event.is_connected(_on_wk263_event):   # WK-263
		pd.wk263_event.connect(_on_wk263_event)   # WK-263
	# WK-210 QA fixture `course=<k>`: a Trials recording starts on course index k of the circuit (restarts the stage flow once).
	var ck: int = int(cfg.get("course", -1))   # WK-210
	if ck >= 0 and not _course_jumped and cs.get("_mode") != null and cs._mode.id() == &"trials":   # WK-210
		_course_jumped = true   # WK-210
		cs._mode._course_idx = ck   # WK-210
		cs._prebuilt = {}   # WK-210
		cs._begin_stage()   # WK-210
		_ev("course_jump", {"course": ck, "level": str(cs.get("level_name"))})   # WK-210

func _collect_hazards(n: Node) -> void:
	for c in n.get_children():
		if c is MovingHazard and not _hazards.has(c):
			_hazards.append(c)
			c.tree_exiting.connect(_snapshot_hazard.bind(c))
		_collect_hazards(c)

## Keep a freed hazard's QA counters (stage rotation frees the level between stages).
var _hz_done: Array = []
func _snapshot_hazard(h) -> void:
	if is_instance_valid(h):
		_hz_done.append(_hz_row(h))

func _retire_hazards() -> void:
	_hazards = _hazards.filter(func(h) -> bool: return is_instance_valid(h))

func _hz_row(h) -> Dictionary:
	return {"name": str(h.name), "kind": h.kind, "contact_mode": h.contact_mode,
		"contacts": h.qa_contacts, "fast_contacts": h.qa_fast_contacts, "smashes": h.qa_smashes,
		"shoves": h.qa_shoves, "immune": h.qa_immune, "log": h.qa_log}

func _process(delta: float) -> void:
	if _done:
		return
	var cs := get_tree().current_scene
	if cs == null or not ("players" in cs):
		return
	if not _hooked or cs != _scene:
		_hazards.clear()
		_hook(cs)
	var players: Array = cs.get("players")
	if players.is_empty():
		return
	_game_t += delta
	var st: String = str(cs.get("state"))
	if _combat_frame < 0 and st == "COMBAT":
		_combat_frame = Engine.get_frames_drawn()
		_combat_time = _game_t
		_pt_next = _game_t + 1.5
		_ev("combat_start", {})
	var alive_hz: Array = _hazards.filter(func(h) -> bool: return is_instance_valid(h))
	if alive_hz.size() != _hazards.size() or _hazards.is_empty():
		_retire_hazards()
		_collect_hazards(cs)   # stage rotation rebuilt the level
	_sample(players, st)
	if _stamp.visible:
		_stamp.text = "REC f%d  t%.2fs  %s" % [Engine.get_frames_drawn(), _game_t, st]
	if st == "COMBAT" or st == "SUDDEN_DEATH":
		_combat_acc += delta
	if _combat_frame >= 0:
		_tick_pendulum_test(players)
		_tick_eliminate(st)
		_tick_ball_shot(st)   # WK-159
		_tick_aim_scrum(st)   # WK-204
		if _combat_acc >= float(cfg.get("seconds", 20.0)):
			_finish()
	if not _done and int(cfg.get("cap_frames", 0)) > 0 and Engine.get_process_frames() >= int(cfg.get("cap_frames", 0)) - 3:
		_capped = true   # WK-249 (F-gate BUG-5): --quit-after is about to end the run short of `seconds`: write data.json anyway
		_finish()

func _physics_process(_delta: float) -> void:
	if _done or not _hooked or _scene == null or not is_instance_valid(_scene):
		return
	var players: Array = _scene.get("players")
	var levels: Array = cfg.get("levels", [])
	for i in range(players.size()):
		var p = players[i]
		if not is_instance_valid(p):
			continue
		var aiming: bool = p.is_super_aiming()
		if aiming:
			var ang: float = p.get_super_aim_dir().angle()
			if not _aim_open.has(i):
				_aim_open[i] = {"who": i, "lvl": int(levels[i]) if i < levels.size() else 3,
					"f0": Engine.get_frames_drawn(), "ticks": 0, "prev": ang, "steps": [], "path": [rad_to_deg(ang)],
					"start": ang}
			else:
				var w: Dictionary = _aim_open[i]
				var step: float = absf(angle_difference(float(w["prev"]), ang))
				(w["steps"] as Array).append(step)
				(w["path"] as Array).append(rad_to_deg(ang))
				w["prev"] = ang
				w["ticks"] = int(w["ticks"]) + 1
		elif _aim_open.has(i):
			_close_aim(i, p)
	# pendulum_test resolution (did the dropped player get smashed?)
	for e in _pt_pending.duplicate():
		var hz = e["hazard"]
		if not is_instance_valid(hz):
			_pt_pending.erase(e)
			continue
		if int(hz.qa_smashes) > int(e["smashes_before"]) or _game_t >= float(e["deadline"]):
			var ok: bool = int(hz.qa_smashes) > int(e["smashes_before"])
			_ev("pendulum_test_result", {"victim": e["victim"], "smashed": ok, "dropped_f": e["f"]})
			_pt_pending.erase(e)

func _close_aim(i: int, p) -> void:
	var w: Dictionary = _aim_open[i]
	_aim_open.erase(i)
	var steps: Array = w["steps"]
	var mx := 0.0
	var sum := 0.0
	for s in steps:
		mx = maxf(mx, float(s))
		sum += float(s)
	var lvl: int = int(w["lvl"])
	var rates: Array = Tuning.bot_aim_turn_rate
	var cap_tick: float = float(rates[clampi(lvl - 1, 0, rates.size() - 1)]) / float(Engine.physics_ticks_per_second)
	_aim_windows.append({
		"who": int(w["who"]), "lvl": lvl, "f0": int(w["f0"]), "f1": Engine.get_frames_drawn(),
		"ticks": int(w["ticks"]), "max_step_deg": rad_to_deg(mx),
		"mean_step_deg": rad_to_deg(sum / maxf(1.0, float(steps.size()))),
		"sweep_deg": rad_to_deg(absf(angle_difference(float(w["start"]), float(w["prev"])))),
		"cap_deg_tick": rad_to_deg(cap_tick),
		"fired": is_instance_valid(p) and not p.is_dead(),
		"path_deg": w["path"],
	})

func _sample(players: Array, st: String) -> void:
	var vp := get_viewport()
	var fin: Transform2D = vp.get_final_transform()
	var levels: Array = cfg.get("levels", [])
	var rows: Array = []
	for i in range(players.size()):
		var p = players[i]
		if not is_instance_valid(p):
			continue
		var scr: Vector2 = fin * p.get_global_transform_with_canvas().origin
		var aiming: bool = p.is_super_aiming()
		var aim: Vector2 = p.get_super_aim_dir() if aiming else p.get("_last_aim")
		rows.append({
			"i": i, "l": int(levels[i]) if i < levels.size() else 0,
			"x": snappedf(p.global_position.x, 0.1), "y": snappedf(p.global_position.y, 0.1),
			"sx": snappedf(scr.x, 0.1), "sy": snappedf(scr.y, 0.1),
			"vx": snappedf(p.velocity.x, 0.1), "vy": snappedf(p.velocity.y, 0.1),
			"a": snappedf(rad_to_deg(aim.angle()), 0.01), "sa": aiming,
			"stun": float(p.get("_stun_timer")) > 0.0, "dead": p.is_dead(),
			"fuel": snappedf(float(p.fuel), 0.1), "vis": p.visible,
			"b": p.is_boosting(), "sup": p.is_super_active(),   # WK-95: boost vs super state per goat
		})
	var hz: Array = []
	for h in _hazards:
		if is_instance_valid(h):
			var bp: Vector2 = h.ball_pos_at(h.qa_clock())
			var hs: Vector2 = fin * (h.get_global_transform_with_canvas() * bp)
			hz.append({"sx": snappedf(hs.x, 0.1), "sy": snappedf(hs.y, 0.1), "v": snappedf(h.ball_speed(), 1.0)})
	# WK-37 ghost goats: per-frame ghost + cloud rows (empty when GHOSTS OFF).
	var gh: Array = []
	var cl: Array = []
	var gd = _scene.get("_ghost_dir") if _scene != null and is_instance_valid(_scene) else null
	if gd != null and is_instance_valid(gd):
		for gi in gd.ghosts.keys():
			var g = gd.ghost_for(int(gi))
			if g == null:
				continue
			var gs: Vector2 = fin * g.get_global_transform_with_canvas().origin
			gh.append({"i": int(gi), "x": snappedf(g.global_position.x, 0.1), "y": snappedf(g.global_position.y, 0.1),
				"sx": snappedf(gs.x, 0.1), "sy": snappedf(gs.y, 0.1), "a": snappedf(g.ghost_alpha_now(), 0.01),
				"ready": gd.puff_ready(g), "frozen": g.frozen})
		for c in gd.clouds:
			if is_instance_valid(c):
				var cs: Vector2 = fin * c.get_global_transform_with_canvas().origin
				cl.append({"o": int(c.owner_idx), "ph": str(c.phase), "sx": snappedf(cs.x, 0.1), "sy": snappedf(cs.y, 0.1),
					"t": snappedf(float(c.t), 0.001)})
	# WK-204: every super-aim "!" drawn this frame: target, aimers, canvas rect, body cover share (0..1), px^2 over tags
	var tb: Array = []
	var lc = _scene.get_node_or_null("LivingCues") if _scene != null and is_instance_valid(_scene) else null
	if lc != null and lc.has_method("marker_qa"):
		for m in lc.marker_qa():
			var r: Rect2 = m["rect"]
			tb.append({"t": m["t"], "a": m["a"], "slot": m["slot"], "body": m["body"], "tag": m["tag"], "hz": m.get("hz", 0.0), "free": m.get("free", -1),
				"r": [snappedf(r.position.x, 0.1), snappedf(r.position.y, 0.1), snappedf(r.size.x, 0.1), snappedf(r.size.y, 0.1)]})
	# WK-220: every living identity tag drawn this frame: idx, side (1 = below its goat), cover share of another goat's body
	# square (0..1), px^2 over other goats' body keep-outs, moved (changed side since the last frame), alpha
	var tg: Array = []
	var pp = _scene.get("_pips") if _scene != null and is_instance_valid(_scene) else null
	if pp != null and is_instance_valid(pp) and pp.has_method("tag_qa"):
		for t in pp.tag_qa():
			tg.append({"i": t["i"], "s": 1 if bool(t["s"]) else 0, "c": t["c"], "px": t["px"], "mv": 1 if bool(t["mv"]) else 0,
				"a": t["a"], "arc": t.get("arc", 0.0), "bl": t.get("bl", 0.0), "w": t.get("w", 0),   # WK-186: px^2 over other goats' arcs / the ball
				"r": _rect_row(t.get("r", Rect2())), "o": t.get("o", [0.0, 0.0]), "h": t.get("h", 0.0), "cv": t.get("cv", 0),   # WK-245: drawn rect (viewport px), v2 offset / tab h /
				"sf": t.get("sf", 0), "bu": t.get("bu", 0), "th": t.get("th", 0.0), "tm": t.get("tm", -1), "cp": t.get("cp", 0), "lv": t.get("lv", -1.0),   # WK-245: cover / soft / buried / orbit deg / team / cap side
				"pl": t.get("pl", 0), "row": t.get("row", -1), "stem": t.get("stem", 0.0), "pin": _rect_row(t.get("pin", Rect2())), "hid": t.get("hid", 0),
				"oc": t.get("oc", 0.0), "bp": t.get("bp", 0)})   # WK-245v3: PILED / header row / stem px / pin rect / overflow-hidden / own-core share / below pin
	var fr := {"f": Engine.get_frames_drawn(), "t": snappedf(_game_t, 0.001), "st": st, "p": rows, "hz": hz,
		"gh": gh, "cl": cl, "tb": tb, "tg": tg}
	var cam := vp.get_camera_2d()   # WK-210: camera centre + zoom per frame (motion checks: step / zoom-rate / pumping)
	if cam != null:   # WK-210
		fr["cam"] = [snappedf(cam.position.x, 0.1), snappedf(cam.position.y, 0.1), snappedf(cam.zoom.x, 0.0001)]   # WK-210
	_sample_sports(players, rows, fr, fin)   # WK-164
	_frames.append(fr)

## WK-245: a tag_qa rect as [x, y, w, h] (viewport px, 1080p reference) for the recorder's "tg" rows.
func _rect_row(rv: Variant) -> Array:
	if not (rv is Rect2):
		return []
	var r: Rect2 = rv
	return [snappedf(r.position.x, 0.1), snappedf(r.position.y, 0.1), snappedf(r.size.x, 0.1), snappedf(r.size.y, 0.1)]

## WK-164: sports rows (no-op outside SportsMode): ball per frame, each bot's role + brain path, stuck rising edges, and
## the ball's `touched` hook (re-bound when a new ball spawns each stage).
func _sample_sports(players: Array, rows: Array, fr: Dictionary, fin: Transform2D) -> void:
	var md = _scene.get("_mode") if _scene != null and is_instance_valid(_scene) else null
	if md == null or not ("_ball" in md) or not ("wk108b_role" in md):
		return
	var b = md.get("_ball")
	if b != null and is_instance_valid(b):
		var bs: Vector2 = fin * (b as Node2D).get_global_transform_with_canvas().origin
		fr["sb"] = {"x": snappedf((b as Node2D).global_position.x, 0.1), "y": snappedf((b as Node2D).global_position.y, 0.1),
			"sx": snappedf(bs.x, 0.1), "sy": snappedf(bs.y, 0.1)}
		if b != _sp_ball and b.has_signal("touched"):
			_sp_ball = b
			b.touched.connect(_on_ball_touched)
	for r in rows:
		var i: int = int(r["i"])
		var prov = players[i].provider if i < players.size() and is_instance_valid(players[i]) else null
		if prov == null or not ("_wk161_path" in prov):
			continue
		r["ro"] = str(md.wk108b_role.get(i, ""))
		r["pa"] = str(prov.get("_wk161_path"))
		var stk: bool = bool(prov.get("_mh_in_stuck"))
		if stk and not bool(_sp_stuck.get(i, false)):
			# WK-236: a suspended goat (Player.frozen: intro pop-in, COUNTDOWN, goal / KO freeze, SD revive) is still polled
			# for its pre-aim, so it reads "boosting, not moving" without being able to move. Those edges are logged as
			# stuck_locked, never stuck: the per-stage counter (round_stats.motion_health.stuck_episodes) only spans GO ->
			# STAGE_END entry, and "stuck" events must count the same thing (tools/wk236_stuck_audit.py).
			var locked: bool = bool(players[i].frozen) or not (str(fr.get("st", "")) in ["COMBAT", "SUDDEN_DEATH"])
			_ev("stuck_locked" if locked else "stuck", {"who": i, "ro": r["ro"], "pa": r["pa"], "x": r["x"], "y": r["y"]})
		_sp_stuck[i] = stk

func _sp_role(i: int) -> Array:
	var md = _scene.get("_mode") if _scene != null and is_instance_valid(_scene) else null
	var players: Array = _scene.get("players") if _scene != null and is_instance_valid(_scene) else []
	var prov = players[i].provider if i >= 0 and i < players.size() and is_instance_valid(players[i]) else null
	var ro: String = str(md.wk108b_role.get(i, "")) if md != null and "wk108b_role" in md else ""
	var pa: String = str(prov.get("_wk161_path")) if prov != null and "_wk161_path" in prov else ""
	return [ro, pa]

func _on_ball_touched(player, is_power) -> void:   # WK-164
	var i: int = _idx(player)
	if i < 0 or _sp_ball == null or not is_instance_valid(_sp_ball):
		return
	var tl: Array = _sp_ball.touch_log()
	var e: Dictionary = tl[tl.size() - 1] if tl.size() > 0 else {}
	var vin: Vector2 = e.get("vin", Vector2.ZERO)
	var vout: Vector2 = e.get("vout", Vector2.ZERO)
	var rp := _sp_role(i)
	_ev("touch", {"who": i, "ro": rp[0], "pa": rp[1], "power": bool(is_power), "spd": snappedf((player.velocity as Vector2).length(), 1.0),
		"boost": player.is_boosting(), "bx": snappedf(_sp_ball.global_position.x, 0.1), "by": snappedf(_sp_ball.global_position.y, 0.1),
		"vin": [snappedf(vin.x, 0.1), snappedf(vin.y, 0.1)], "vout": [snappedf(vout.x, 0.1), snappedf(vout.y, 0.1)],
		"bt": snappedf(float(_sp_ball.ball_clock()), 0.001)})

func _on_goal_scored(team, scorer, own_goal) -> void:   # WK-164
	var md = _scene.get("_mode") if _scene != null and is_instance_valid(_scene) else null
	var lg: Dictionary = md.last_goal() if md != null and md.has_method("last_goal") else {}
	var si: int = int(lg.get("scorer_idx", -1))
	var rp := _sp_role(si)
	_ev("goal", {"team": int(team), "scorer": si, "own_goal": bool(own_goal), "ball_t": snappedf(float(lg.get("ball_t", -1.0)), 0.001),
		"ro": rp[0], "pa": rp[1]})

func _on_surface_bounced(_surface, player, normal, contact) -> void:   # WK-164: CPU contacts from below (underside)
	var i: int = _idx(player)
	if i < 0 or player.provider == null or not ("_wk161_path" in player.provider) or not (normal is Vector2) or (normal as Vector2).y <= 0.5:
		return
	if _sp_ball == null:   # sports only (the ball hook binds on the first sports frame)
		return
	var rp := _sp_role(i)
	_ev("under", {"who": i, "ro": rp[0], "pa": rp[1], "x": snappedf((contact as Vector2).x, 0.1), "y": snappedf((contact as Vector2).y, 0.1),
		"boost": player.is_boosting()})

## QA fixture (WK-96): when a pendulum is ~0.12 s from passing the low part of its arc at speed, drop a
## living, un-stunned player exactly where the ball will be, velocity zeroed. The ball should SMASH them.
func _tick_pendulum_test(players: Array) -> void:
	if _pt_left <= 0 or _game_t < _pt_next or _hazards.is_empty() or str(_scene.get("state")) != "COMBAT":
		return
	for h in _hazards:
		if not is_instance_valid(h) or str(h.kind) != "pendulum":
			continue
		var lead := 0.12
		var t: float = h.qa_clock()
		var future: Vector2 = h.ball_pos_at(t + lead)
		var bottom: Vector2 = h.pivot + Vector2(0.0, h.arm_len)
		var a_now: Vector2 = h.ball_pos_at(t)
		var a_next: Vector2 = h.ball_pos_at(t + lead + 0.01)
		var spd: float = (a_next - future).length() / 0.01
		if future.distance_to(bottom) > h.arm_len * 0.35 or spd < Tuning.pendulum_smash_min_speed * 2.0:
			continue
		if a_now.distance_to(future) < 40.0:
			continue
		var victim = null
		for p in players:
			if is_instance_valid(p) and not p.is_dead() and p.visible and float(p.get("_stun_timer")) <= 0.0 \
					and float(p.get("_spawn_protect")) <= 0.0 and not p.invincible:
				victim = p
				break
		if victim == null:
			return
		victim.global_position = future
		victim.velocity = Vector2.ZERO
		_pt_pending.append({"victim": players.find(victim), "hazard": h, "smashes_before": int(h.qa_smashes),
			"deadline": _game_t + 0.6, "f": Engine.get_frames_drawn()})
		_ev("pendulum_test_drop", {"victim": players.find(victim), "hazard": str(h.name),
			"ball_speed_at_contact": snappedf(spd, 1.0)})
		_pt_left -= 1
		_pt_next = _game_t + 2.4
		return

## WK-37 QA fixture (`eliminate=0,1`): 1.5 s into every stage's COMBAT, ring out those seats (their last life) so the
## recording shows ghosts + 2 living goats. Kill credit stays whatever the sim says (usually none = a self-KO).
func _tick_eliminate(st: String) -> void:
	var seats: Array = cfg.get("eliminate", [])
	if seats.is_empty() or st != "COMBAT":
		_elim_t = 0.0
		return
	var si: int = int(_scene.get("stage_index"))
	if si == _elim_stage:
		return
	_elim_t += get_process_delta_time()
	if _elim_t < 1.5:
		return
	_elim_stage = si
	var players: Array = _scene.get("players")
	for k in seats:
		var i := int(k)
		if i >= 0 and i < players.size() and is_instance_valid(players[i]) and not players[i].is_dead():
			players[i].kill(&"ring_out", null)
	_ev("eliminate_fixture", {"seats": seats})

## WK-159 QA fixture (`ball_shot=x,y,vx,vy`): 1.0 s into every stage's COMBAT, freeze the goats and fire the ball from world
## (x, y) at (vx, vy) (PhysicsServer2D state: a RigidBody2D position written from outside is overwritten next step). While the
## fixture is on, every frame logs the ball + whether its centre is inside the goal zone rect + the zone latch.
func _tick_ball_shot(st: String) -> void:
	var shot: Array = cfg.get("ball_shot", [])
	if shot.size() < 4:
		return
	var b: Node2D = get_tree().get_first_node_in_group("sports_ball") as Node2D
	var z: Node2D = get_tree().get_first_node_in_group("goal_zone") as Node2D
	if b != null and z != null:
		var rel: Vector2 = b.global_position - z.global_position
		var inside: bool = absf(rel.x) <= float(z.get("w")) * 0.5 and absf(rel.y) <= float(z.get("h")) * 0.5
		_ball_track.append({"f": Engine.get_frames_drawn(), "t": snappedf(_game_t, 0.001), "st": st,
			"x": snappedf(b.global_position.x, 0.1), "y": snappedf(b.global_position.y, 0.1), "in": inside,
			"scored": bool(z.get("scored"))})
	if st != "COMBAT":
		_shot_t = 0.0
		return
	var si: int = int(_scene.get("stage_index"))
	if si == _shot_stage or b == null or not (b is RigidBody2D):
		return
	for p in (_scene.get("players") as Array):
		if is_instance_valid(p):
			p.frozen = true
	_shot_t += get_process_delta_time()
	if _shot_t < 1.0:
		return
	_shot_stage = si
	var rid: RID = (b as RigidBody2D).get_rid()
	PhysicsServer2D.body_set_state(rid, PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, Vector2(float(shot[0]), float(shot[1]))))
	PhysicsServer2D.body_set_state(rid, PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2(float(shot[2]), float(shot[3])))
	_ev("ball_shot_fixture", {"shot": shot, "stage": si})

## WK-204 QA fixture (`aim_scrum=1`): 2.5 s into every stage's COMBAT (spawn truce over),
## pull every other living goat into a tight ring around seat 0 and make each one HOLD super aimed at it (staggered
## 0 / 0.15 / 0.3 s, 1.6 s each, then release = fire; fuel topped up so a dry bot can arm), so the recording shows 3 aimers on one target in a scrum.
const SCRUM_RING := [Vector2(-170.0, -30.0), Vector2(170.0, -50.0), Vector2(50.0, -190.0)]
func _tick_aim_scrum(st: String) -> void:
	if int(cfg.get("aim_scrum", 0)) <= 0 or st != "COMBAT":
		_scrum_t = 0.0
		return
	var si: int = int(_scene.get("stage_index"))
	if si == _scrum_stage:
		return
	_scrum_t += get_process_delta_time()
	if _scrum_t < 2.5:
		return
	var players: Array = _scene.get("players")
	if players.is_empty() or not is_instance_valid(players[0]) or players[0].is_dead():
		return
	_scrum_stage = si
	var tgt = players[0]
	var k := 0
	var seats: Array = []
	for i in range(1, players.size()):
		var p = players[i]
		if not is_instance_valid(p) or p.is_dead() or k >= SCRUM_RING.size():
			continue
		p.global_position = tgt.global_position + SCRUM_RING[k]
		p.velocity = Vector2.ZERO
		p.fuel = maxf(float(p.fuel), 60.0)   # a dry bot cannot arm a super (super_boost_min_fuel)
		if p.provider is ScrumBot:
			(p.provider as ScrumBot).arm(tgt, _game_t + 0.15 * k, _game_t + 0.15 * k + 1.6)
		seats.append(i)
		k += 1
	_ev("aim_scrum_fixture", {"stage": si, "target": 0, "aimers": seats})

## WK-204 QA fixture bot (`aim_scrum=1` seats 1..3): the normal InputBot, plus a super HOLD aimed straight at the scrum
## target between hold_from and hold_to (recorder game time). Outside that window it is exactly the InputBot.
class ScrumBot extends InputBot:
	var rec = null
	var target = null
	var hold_from := INF
	var hold_to := -INF
	func arm(t, from_t: float, to_t: float) -> void:
		target = t
		hold_from = from_t
		hold_to = to_t
	func poll() -> InputIntent:
		var it: InputIntent = super.poll()
		var now: float = float(rec.get("_game_t")) if rec != null else 0.0
		if now >= hold_from and now < hold_to and target != null and is_instance_valid(target) and not target.is_dead() \
				and me != null and is_instance_valid(me) and not me.is_dead():
			it.super_hold = true
			it.boost = false
			it.aim = (target.global_position - me.global_position).normalized()
		return it

## WK-20e: a super press dropped by the spawn truce (the padlock + dry click fire on this event).
func _on_super_lock_pressed(player) -> void:
	var prot: float = float(player.spawn_protect_left()) if is_instance_valid(player) else -1.0
	_ev("super_lock_pressed", {"who": _idx(player), "protect_left": snappedf(prot, 0.001)})

## WK-20e QA fixture bot (`lock_press=` seats): the normal InputBot, plus a super HOLD 0.15-0.55 s into each spawn blink and a
## 0.06 s TAP at 0.80 s, i.e. two presses the Brawl spawn truce drops (badge held, then the tap hold). Outside the blink it is
## exactly the InputBot.
class LockPressBot extends InputBot:
	func poll() -> InputIntent:
		var it: InputIntent = super.poll()
		if me != null and is_instance_valid(me) and not me.is_dead():
			var left: float = me.spawn_protect_left()
			if left > 0.0:
				var age: float = Player.SPAWN_PROTECT_TIME - left
				if (age > 0.15 and age < 0.55) or (age > 0.80 and age < 0.86):
					it.super_hold = true
		return it

## WK-210 QA fixture bot (`climb=1`, seat 0): flies at the nearest Trials goal gate the way FLIGHT SCHOOL teaches (hold fly
## toward it until the tank is down to 30 %, then hold the super 0.3 s and release), so a recording shows the camera following a
## real climb. Not a brawl bot: it never fights (Trials has no opponents).
class ClimbBot extends InputBot:
	var _sup_ticks := -1
	var _armed := true   # one super per tank: re-armed once a bounce refills past 60
	func poll() -> InputIntent:
		var it := InputIntent.new()
		if me == null or not is_instance_valid(me) or me.is_dead():
			return it
		var goal := Vector2.INF
		for g in me.get_tree().get_nodes_in_group("goal_gate"):
			var gp: Vector2 = (g as Node2D).global_position
			if goal == Vector2.INF or absf(gp.x - me.global_position.x) < absf(goal.x - me.global_position.x):
				goal = gp
		if goal == Vector2.INF:
			return it
		var to: Vector2 = goal - me.global_position
		var aim: Vector2 = to.normalized()
		if to.y < -300.0:
			aim = Vector2(clampf(to.x / 600.0, -0.4, 0.4), -1.0).normalized()   # climbing: mostly up, drift into the lane
		it.aim = aim
		if _sup_ticks >= 0:
			_sup_ticks += 1
			it.super_hold = _sup_ticks < int(0.3 * Engine.physics_ticks_per_second)
			if not it.super_hold:
				_sup_ticks = -1
			return it
		var f: float = float(me.fuel)
		if f > 60.0:
			_armed = true
		if _armed and f <= 30.0 and f >= Tuning.super_boost_min_fuel and to.length() > 400.0:
			_sup_ticks = 0
			_armed = false
			it.super_hold = true
		elif f > 30.0:
			it.boost = true
		return it

## WK-232b QA fixture bot (`dry_press=1`, seat 0; spec docs/specs/wk232b_refused_super_cue_2026-11-21.md §5). Every fixture press logs a
## `dry_press` event {phase, fuel, air, x, y} at its edge (the OFF arm has no cue events, so the sound windows key off these).
## TRIALS (SKY LADDER), a loop of 4 flights from the spring deck, tank topped up at each climb start:
##   A+B: hold FLY straight up; at fuel < 8 tap X 0.06 s still holding FLY (CD9's press); at 0 keep FLY held dry, tap X at +0.8 s.
##   C:   fly up to empty, release, hold X 0.5 s in free fall.     D: fly up to empty, release, 5 taps of 0.06 s in 1.0 s.
##   E:   on the deck, when falling and < 60 px over it: fuel = 4, tap X 0.06 s (the floor bounce refuels, the buffer arms: rescued).
## BRAWL: every 4 s, once seat 0 has had no contact for >= 0.3 s (and is free: not aiming / stunned / in a super): fuel = 5, tap X
## 0.06 s; otherwise exactly the InputBot. Use with -KeepHuman so seat 0 plays at the human level.
class DryPressBot extends InputBot:
	var rec = null
	var _t := 0.0             # s of polls (physics time)
	var _phase := "start"     # trials state
	var _ph_t := 0.0          # s in the current state
	var _tap_left := 0.0      # s of super_hold left on the current tap / hold
	var _flight := 0          # 0 = A+B, 1 = C, 2 = D, 3 = E (cycles)
	var _b_t := -1.0          # s since the tank hit 0 in flight A+B (-1 = not yet)
	var _taps := 0
	var _a_done := false
	var _b_done := false
	var _next_brawl := 4.0
	func _log(phase: String) -> void:
		if rec != null and me != null and is_instance_valid(me):
			var air: bool = (me._wk135_clock - me._last_contact_t) > Tuning.wk232b_air_contact_s
			rec._ev("dry_press", {"who": 0, "phase": phase, "fuel": snappedf(float(me.fuel), 0.1), "air": air,
				"x": roundi(me.global_position.x), "y": roundi(me.global_position.y)})
	func _deck_gap() -> float:
		var space := me.get_world_2d().direct_space_state
		var q := PhysicsRayQueryParameters2D.create(me.global_position, me.global_position + Vector2(0, 400))
		q.exclude = [me.get_rid()]
		var hit: Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			return INF
		return float((hit["position"] as Vector2).y - me.global_position.y) - float(me._radius)
	func _free() -> bool:
		return not me.is_super_aiming() and not me.is_super_active() and me._stun_timer <= 0.0 and not me.frozen
	func poll() -> InputIntent:
		var dt: float = me.get_physics_process_delta_time() if me != null and is_instance_valid(me) else 0.0
		_t += dt
		var trials: bool = me != null and is_instance_valid(me) and me._wk175c_mode() == &"trials"
		if not trials:
			return _poll_brawl(dt)
		return _poll_trials(dt)
	func _poll_brawl(dt: float) -> InputIntent:
		var it: InputIntent = super.poll()
		if me == null or not is_instance_valid(me) or me.is_dead():
			_tap_left = 0.0
			return it
		if _tap_left > 0.0:
			_tap_left -= dt
			it.super_hold = true
			return it
		if _t >= _next_brawl and _free() and not it.super_hold and (me._wk135_clock - me._last_contact_t) >= 0.3:
			_next_brawl = _t + 4.0
			me.fuel = 5.0
			_log("brawl")
			_tap_left = 0.06 - dt
			it.super_hold = true
		return it
	func _poll_trials(dt: float) -> InputIntent:
		var it := InputIntent.new()
		if me == null or not is_instance_valid(me) or me.is_dead() or me.frozen:
			return it
		_ph_t += dt
		var f: float = float(me.fuel)
		match _phase:
			"start":   # settle on the deck first
				if _ph_t >= 1.5:
					_go("climb")
			"climb":
				if _ph_t <= dt * 1.5:
					me.fuel = Tuning.fuel_max
					f = Tuning.fuel_max
					_a_done = false
					_b_done = false
					_b_t = -1.0
				it.aim = Vector2.UP
				it.boost = true
				if _flight == 0:
					if not _a_done and f < 8.0 and f > 0.0:
						_a_done = true
						_log("A")
						_tap_left = 0.06
					if f <= 0.0 and _b_t < 0.0:
						_b_t = 0.0
					if _b_t >= 0.0:
						_b_t += dt
						if not _b_done and _b_t >= 0.8:
							_b_done = true
							_log("B")
							_tap_left = 0.06
					if _b_done and _tap_left <= 0.0:
						_go("land")
				elif f <= 0.0:
					_go("fall")
			"fall":   # tank empty, FLY released
				if _flight == 1:
					if _ph_t >= 0.15 and _taps == 0:
						_taps = 1
						_log("C")
						_tap_left = 0.5
					if _taps == 1 and _tap_left <= 0.0:
						_go("land")
				else:
					var k: int = int(floor(maxf(0.0, _ph_t - 0.15) / 0.2))
					if _ph_t >= 0.15 and k < 5 and k >= _taps and _tap_left <= 0.0:
						_taps = k + 1
						_log("D%d" % _taps)
						_tap_left = 0.06
					if _taps >= 5 and _tap_left <= 0.0:
						_go("land")
			"land":   # back on the deck and bouncing (the spring floor refuels)
				if (me._wk135_clock - me._last_contact_t) < 0.05 and _ph_t >= 0.5:
					_go("settle")
			"settle":
				if _ph_t >= 1.0:
					_flight = (_flight + 1) % 4
					_go("e" if _flight == 3 else "climb")
			"e":
				if _tap_left <= 0.0 and _free() and float(me.velocity.y) > 50.0 and _deck_gap() < 60.0 and _ph_t >= 0.3:
					me.fuel = 4.0
					_log("E")
					_tap_left = 0.06
					_go("e_wait")
				elif _ph_t >= 6.0:
					_flight = 0
					_go("climb")
			"e_wait":   # the rescued super flies; wait for it to land again
				if _ph_t >= 1.0 and not me.is_super_aiming() and (me._wk135_clock - me._last_contact_t) < 0.05:
					_go("settle2")
			"settle2":
				if _ph_t >= 1.0:
					_flight = 0
					_go("climb")
		if _tap_left > 0.0:
			_tap_left -= dt
			it.super_hold = true
		return it
	func _go(ph: String) -> void:
		_phase = ph
		_ph_t = 0.0
		if ph == "fall" or ph == "climb":
			_taps = 0

func _ev(type: String, d: Dictionary) -> void:
	d["type"] = type
	d["f"] = Engine.get_frames_drawn()
	d["t"] = snappedf(_game_t, 0.001)
	_events.append(d)

func _idx(p) -> int:
	if _scene == null or not is_instance_valid(_scene):
		return -1
	return (_scene.get("players") as Array).find(p)

func _on_super_fired(player, fuel_at_fire, aim_time, auto_fired) -> void:
	var d := {"who": _idx(player), "fuel": fuel_at_fire, "aim_time": snappedf(float(aim_time), 0.001),
		"auto": auto_fired}
	# WK-95: copy the PartyMatch §8.1 classification (purpose_bot + geo_class) of this super, if recorded
	if _scene != null and is_instance_valid(_scene) and "_cur_stats" in _scene:
		var cs: Dictionary = _scene.get("_cur_stats")
		var fired: Array = cs.get("supers_fired", [])
		if not fired.is_empty() and int((fired.back() as Dictionary).get("who", -2)) == int(d["who"]):
			var r: Dictionary = fired.back()
			d["purpose"] = r.get("purpose_bot")
			d["geo"] = r.get("geo_class", "")
	_ev("super_fired", d)

func _on_smashed(attacker, victim, impulse) -> void:
	_ev("smashed", {"attacker": _idx(attacker) if attacker != null else -1, "victim": _idx(victim),
		"impulse": snappedf((impulse as Vector2).length(), 1.0), "hazard": attacker == null})

func _on_hazard_shoved(player, _dir, magnitude) -> void:
	_ev("hazard_shoved", {"who": _idx(player), "push": snappedf(float(magnitude), 1.0)})

func _on_bleated(idx, ghost) -> void:
	_ev("bleated", {"who": int(idx), "ghost": bool(ghost)})

## WK-175c: a wall refund cue (Player already rate-limited it; brawl plays every one, sports may fold a ding into the arc's).  # WK-175c
func _on_wall_refund_cue(player, paid, amount, contact_point, _normal) -> void:   # WK-175c
	_ev("wall_cue", {"who": _idx(player), "paid": bool(paid), "amount": snappedf(float(amount), 0.1),
		"x": roundi((contact_point as Vector2).x), "y": roundi((contact_point as Vector2).y)})

## WK-48: a dry-tank cough. AudioManager (autoload, connected first) has already judged it, so a rise in its heard counter = played.  # WK-48
var _wk48_heard_seen := 0   # WK-48
func _on_jet_sputtered(player, dry) -> void:   # WK-48
	var heard_now: int = int(AudioManager.get("wk48_coughs_heard"))   # WK-48
	_ev("sputter", {"who": _idx(player), "dry": bool(dry), "heard": heard_now > _wk48_heard_seen})   # WK-48
	_wk48_heard_seen = heard_now   # WK-48

## WK-232b: a refused super press resolved (cue). AudioManager (autoload, connected first) has already judged it: a rise in its heard
## counter = played. fuel = the goat's tank at the cue.  # WK-232b
var _wk232b_heard_seen := 0   # WK-232b
var _wk232b_cue_t := {}       # WK-232b: player idx -> recorder _game_t of its last cue (late_rescue)
func _on_super_refused(player, airborne) -> void:   # WK-232b
	var heard_now: int = int(AudioManager.get("wk232b_heard"))   # WK-232b
	var fu: float = float(player.fuel) if is_instance_valid(player) else -1.0   # WK-232b
	var i: int = _idx(player)   # WK-232b
	_ev("super_refused", {"who": i, "air": bool(airborne), "fuel": snappedf(fu, 0.1), "heard": heard_now > _wk232b_heard_seen})   # WK-232b
	_wk232b_heard_seen = heard_now   # WK-232b
	_wk232b_cue_t[i] = _game_t   # WK-232b
func _on_wk232b_arm(player) -> void:   # WK-232b
	var i: int = _idx(player)   # WK-232b
	if _wk232b_cue_t.has(i) and _game_t - float(_wk232b_cue_t[i]) <= 0.5:   # WK-232b
		_ev("late_rescue", {"who": i, "after_s": snappedf(_game_t - float(_wk232b_cue_t[i]), 0.001)})   # WK-232b

func _on_wk263_event(kind: String, d: Dictionary) -> void:   # WK-263
	_ev(kind, d.duplicate())   # WK-263

func _on_killed(victim, cause, attacker) -> void:
	_ev("killed", {"victim": _idx(victim), "cause": str(cause), "attacker": _idx(attacker) if attacker != null else -1})

func _wk263_qa_json() -> Dictionary:   # WK-263
	if _scene == null or not is_instance_valid(_scene) or not ("_pu_director" in _scene):   # WK-263
		return {}   # WK-263
	var pd = _scene.get("_pu_director")   # WK-263
	if pd == null or not is_instance_valid(pd) or not pd.has_method("wk263_qa"):   # WK-263
		return {}   # WK-263
	return JSON.parse_string(JSON.stringify(pd.wk263_qa()))   # WK-263

## WK-95: the PartyMatch round_stats QA feed (finished stages + the in-flight one), JSON-safe.
func _round_stats_json() -> Array:
	if _scene == null or not is_instance_valid(_scene) or not ("round_stats" in _scene):
		return []
	var out: Array = (_scene.get("round_stats") as Array).duplicate(true)
	var cur: Dictionary = _scene.get("_cur_stats") if "_cur_stats" in _scene else {}
	if not cur.is_empty():
		var c: Dictionary = cur.duplicate(true)
		c["length_s"] = float(_scene.get("round_clock"))
		c["in_flight"] = true
		var pd = _scene.get("_pu_director") if "_pu_director" in _scene else null   # WK-263: the in-flight stage's record
		if pd != null and is_instance_valid(pd) and pd.has_method("wk263_stage"):   # WK-263
			c["wk263"] = pd.wk263_stage()   # WK-263
		out.append(c)
	return JSON.parse_string(JSON.stringify(out))

func _finish() -> void:
	_done = true
	if _scene != null and is_instance_valid(_scene):
		var players: Array = _scene.get("players")
		for i in _aim_open.keys():
			_close_aim(int(i), players[int(i)] if int(i) < players.size() else null)
	var hz: Array = _hz_done.duplicate()
	for h in _hazards:
		if is_instance_valid(h):
			hz.append(_hz_row(h))
	var out := {
		"meta": cfg.merged({"godot": Engine.get_version_info().get("string", ""),
			"physics_tps": Engine.physics_ticks_per_second, "movie_path": Engine.get_write_movie_path(),
			"win_w": get_window().size.x, "win_h": get_window().size.y, "combat_seconds": _combat_acc, "capped": _capped, "level": str(_scene.get("level_name")) if _scene else ""}),
		"combat_frame": _combat_frame, "frames": _frames, "aim_windows": _aim_windows, "events": _events,
		"hazards": hz,
		"round_stats": _round_stats_json(),
		"wk263": _wk263_qa_json(),   # WK-263: the director's match roll-up (holds, picks, seen / unseen, on-screen seconds)
		"ball_track": _ball_track,   # WK-159 (empty unless ball_shot=)
		"audio": {"sfx_set": Tuning.sfx_set, "sfx_fired": int(AudioManager.get("sfx_fired")),   # WK-246: voice-pool health
			"sfx_dropped": int(AudioManager.get("sfx_dropped")), "prio_dropped": int(AudioManager.get("prio_dropped")),   # WK-246
			"prio_cut_prio": int(AudioManager.get("prio_cut_prio")), "steals": AudioManager.get("steals"),   # WK-246
			"prio_reserve_used": int(AudioManager.get("prio_reserve_used")), "prio_reserve_peak": int(AudioManager.get("prio_reserve_peak"))},   # WK-246
	}
	var f := FileAccess.open(_out_dir.path_join("data.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out))
		f.close()
	print("[MatchRecorder] wrote %s (%d frames, %d aim windows, %d events)" % [
		_out_dir.path_join("data.json"), _frames.size(), _aim_windows.size(), _events.size()])
	get_tree().quit()
