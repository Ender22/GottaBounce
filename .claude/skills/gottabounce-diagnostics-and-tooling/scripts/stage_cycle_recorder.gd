extends Node
# WK-101 per-frame recorder + stage driver (derived from the diagnostics skill's frame_recorder.gd, WK-91).
# Records EVERY main-loop iteration; frames > 25 ms are logged with state / stage / level / state time.
# Driver (optional): forces a fixed level sequence and ends each COMBAT after `kill_after` s of round_clock by
# ring-out-killing goats one at a time (KillPipeline via Player.kill, no attacker) so 15 stages fit in ~180 s.
var t_prev_proc: int = 0
var t_pre_draw: int = 0
var t_post_draw: int = 0
var t_phys_first: int = -1
var t_phys_last_end: int = 0
var phys_steps: int = 0
var frames: Array = []
var hitches: Array = []
var recording: bool = false
var t_start: int = 0
var last_draw_ms: float = 0.0
var end_node: Node
var vp_rid: RID
var states: Dictionary = {}
var over33_by_state: Dictionary = {}
var over25_by_state: Dictionary = {}
var stage_intros: Array = []   # [{t, stage, level}] STAGE_INTRO entries seen while recording
var _last_state := ""
# driver
var drive := false
var kill_after := 4.0
var _kill_cd := 0.0
var _added: Array = []   # nodes that entered the tree since the last process frame (named on hitch frames)

func _on_node_added(n: Node) -> void:
	if _added.size() < 24:
		_added.append("%s:%s" % [n.get_class(), str(n.name)])

class EndMarker extends Node:
	var rec: Node
	func _physics_process(_d: float) -> void:
		rec.t_phys_last_end = Time.get_ticks_usec()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100000
	process_physics_priority = -100000
	end_node = EndMarker.new()
	end_node.rec = self
	end_node.process_mode = Node.PROCESS_MODE_ALWAYS
	end_node.process_physics_priority = 100000
	add_child(end_node)
	RenderingServer.frame_pre_draw.connect(_on_pre)
	RenderingServer.frame_post_draw.connect(_on_post)
	vp_rid = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp_rid, true)
	get_tree().node_added.connect(_on_node_added)

func start() -> void:
	frames.clear(); hitches.clear(); states.clear(); over33_by_state.clear(); over25_by_state.clear()
	stage_intros.clear()
	t_prev_proc = 0; recording = true; t_start = Time.get_ticks_usec()

func stop() -> void:
	recording = false

func set_sequence(paths: Array) -> void:
	var cs := get_tree().current_scene
	var m = cs.get("_mode")
	m._deck_key = ""
	m._ordered = false
	m._draw_spec = {}
	m._bag = paths.duplicate()
	m._pool = paths.duplicate()
	cs.match_target_kills = 999   # never end the match: the run is about stage transitions

func _on_pre() -> void:
	t_pre_draw = Time.get_ticks_usec()

func _on_post() -> void:
	t_post_draw = Time.get_ticks_usec()
	last_draw_ms = (t_post_draw - t_pre_draw) / 1000.0

func _physics_process(d: float) -> void:
	var now := Time.get_ticks_usec()
	if t_phys_first < 0:
		t_phys_first = now
	phys_steps += 1
	if drive:
		_drive(d)

func _drive(d: float) -> void:
	var cs := get_tree().current_scene
	if cs == null or cs.get("state") == null:
		return
	var st := str(cs.get("state"))
	if st != "COMBAT" and st != "SUDDEN_DEATH":
		_kill_cd = 0.0
		return
	if float(cs.get("round_clock")) < kill_after:
		return
	_kill_cd -= d
	if _kill_cd > 0.0:
		return
	_kill_cd = 0.3
	var alive: Array = []
	for p in cs.players:
		if is_instance_valid(p) and not p.is_dead():
			alive.append(p)
	if alive.size() > 1:
		alive[alive.size() - 1].kill(&"ring_out", null)

func _cur() -> Dictionary:
	var cs := get_tree().current_scene
	if cs == null:
		return {"state": "?"}
	var st: Variant = cs.get("state")
	return {"state": str(st) if st != null else str(cs.name), "stage": cs.get("stage_index"),
		"level": str(cs.get("level_name")), "state_t": snappedf(float(cs.get("_state_t")) if cs.get("_state_t") != null else -1.0, 0.001)}

func _process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if recording and t_prev_proc > 0:
		var dt := (now - t_prev_proc) / 1000.0
		var phys := 0.0
		if t_phys_first >= 0:
			phys = (t_phys_last_end - t_phys_first) / 1000.0
		var f := {
			"t": snappedf((now - t_start) / 1e6, 0.001),
			"dt": snappedf(dt, 0.01),
			"steps": phys_steps,
			"phys": snappedf(phys, 0.01),
			"draw": snappedf(last_draw_ms, 0.01),
			"gpu": snappedf(RenderingServer.viewport_get_measured_render_time_gpu(vp_rid), 0.01),
			"rcpu": snappedf(RenderingServer.viewport_get_measured_render_time_cpu(vp_rid), 0.01),
			"dc": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		}
		var c := _cur()
		var stn: String = c["state"]
		f["st"] = stn
		frames.append(f)
		states[stn] = int(states.get(stn, 0)) + 1
		if stn == "STAGE_INTRO" and _last_state != "STAGE_INTRO":
			stage_intros.append({"t": f["t"], "stage": c.get("stage"), "level": c.get("level")})
		_last_state = stn
		if dt > 25.0:
			over25_by_state[stn] = int(over25_by_state.get(stn, 0)) + 1
			var h := f.duplicate()
			h.merge(c, true)
			h["added"] = _added.duplicate()
			hitches.append(h)
		if dt > 33.0:
			over33_by_state[stn] = int(over33_by_state.get(stn, 0)) + 1
	t_prev_proc = now
	_added.clear()
	t_phys_first = -1
	phys_steps = 0

func summary() -> Dictionary:
	var dts: Array = []
	for f in frames:
		dts.append(f["dt"])
	dts.sort()
	var n := dts.size()
	var tot := 0.0
	for x in dts:
		tot += x
	var n33 := 0
	var n50 := 0
	var n100 := 0
	for x in dts:
		if x > 33.0: n33 += 1
		if x > 50.0: n50 += 1
		if x > 100.0: n100 += 1
	return {"frames": n, "secs": snappedf(tot / 1000.0, 0.01), "avg_fps": snappedf(n / max(tot / 1000.0, 0.001), 0.1),
		"median_dt": dts[n / 2] if n > 0 else 0.0, "p95_dt": dts[int(n * 0.95)] if n > 0 else 0.0,
		"p99_dt": dts[int(n * 0.99)] if n > 0 else 0.0, "max_dt": dts[n - 1] if n > 0 else 0.0,
		"n25": hitches.size(), "n33": n33, "n50": n50, "n100": n100,
		"over25_by_state": over25_by_state, "over33_by_state": over33_by_state, "states": states,
		"stage_intros": stage_intros.size(), "vsync": DisplayServer.window_get_vsync_mode(), "win": str(get_window().size)}

func dump(path: String) -> Dictionary:
	var cs := get_tree().current_scene
	var extra := {}
	if cs != null and cs.get("stage_load_log") != null:
		extra["stage_load_log"] = cs.stage_load_log
	var fa := FileAccess.open(path, FileAccess.WRITE)
	fa.store_string(JSON.stringify({"summary": summary(), "hitches": hitches, "stage_intros": stage_intros,
		"extra": extra, "frames": frames}))
	fa.close()
	return summary()
