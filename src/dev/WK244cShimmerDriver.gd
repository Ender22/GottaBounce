extends Node
## WK-244c F2 shimmer capture driver (see WK244cShimmerBoot.gd). Runs after the players each physics frame (priority 100) and
## places IMP on a scripted path, so what is drawn is exactly the path; IMP's own provider holds boost with the aim of the path
## (flame + facing from the game's own code). Timeline (s from GO): 0-1.0 fly right at SPEED px/s; 1.0 the aim flips left (the one
## facing flip); 1.35 a tumble (hitstun + TUMBLE_SPEED spin, no boost while stunned); quits at END. Writes
## tools/out/rec/WK-244c_F2_shimmer/driver.json: {"t0_frame": movie frame index of t = 0, "frames": [[frame, t, x, y, facing,
## pose, rot]]}.

const SPEED := 160.0
const TURN_T := 1.0
const TUMBLE_T := 1.35
const END_T := 2.25
const OUT := "res://tools/out/rec/WK-244c_F2_shimmer/driver.json"

var _imp: Node2D = null
var _butch: Node2D = null
var _t := -1.0
var _t0_frame := -1
var _p0 := Vector2.ZERO
var _b0 := Vector2.ZERO
var _log: Array = []
var _tumbled := false


class ScriptedIntent extends RefCounted:
	var drv: Node
	func poll() -> InputIntent:
		var it := InputIntent.new()
		var t: float = drv.get("_t")
		if t < 0.0:
			return it
		it.boost = true
		it.aim = Vector2(0.45 if t < TURN_T else -0.45, -0.89)
		return it


func _ready() -> void:
	process_physics_priority = 100


func _physics_process(delta: float) -> void:
	var m: Node = get_tree().current_scene
	if m == null or m.get("players") == null:
		return
	if _imp == null:
		for p in m.get("players"):
			if is_instance_valid(p) and str(p.get("skin")) == "wine":
				_imp = p
			elif is_instance_valid(p) and str(p.get("skin")) == "blue":
				_butch = p
		if _imp == null:
			return
	if _t < 0.0:
		if bool(_imp.get("frozen")):
			return
		_t = 0.0
		_t0_frame = Engine.get_frames_drawn()
		var cam: Camera2D = get_viewport().get_camera_2d()
		var c: Vector2 = cam.get_screen_center_position() if cam != null else _imp.global_position
		_p0 = c + Vector2(-260.0, -120.0)
		_b0 = c + Vector2(260.0, -60.0)
		var si := ScriptedIntent.new()
		si.drv = self
		_imp.call("set_provider", si)
		if _butch != null:
			_butch.set("frozen", true)   # the COBALT reference: idle pose, still (its paint is the unmoving baseline)
	else:
		_t += delta
	var t: float = _t
	var x: float = SPEED * t if t < TURN_T else SPEED * TURN_T - SPEED * (t - TURN_T)
	var vx: float = SPEED if t < TURN_T else -SPEED
	var pos: Vector2 = _p0 + Vector2(x, 14.0 * sin(TAU * t / 1.6))
	_imp.global_position = pos
	_imp.set("velocity", Vector2(vx, 14.0 * TAU / 1.6 * cos(TAU * t / 1.6)))
	_imp.set("_spawn_protect", 0.0)
	_imp.set("fuel", Tuning.fuel_max)   # never runs dry mid-window (no WK-48 sputter)
	if _butch != null:
		_butch.global_position = _b0
	if t >= TUMBLE_T and not _tumbled:
		_tumbled = true
		_imp.set("_stun_timer", 0.55)
		_imp.set("_spin_vel", Player.TUMBLE_SPEED)
	var spr: Node2D = _imp.get("_body")
	_log.append([Engine.get_frames_drawn(), snappedf(t, 0.0001), snappedf(pos.x, 0.01), snappedf(pos.y, 0.01), _imp.get("_facing"),
		str(_imp.get("_pose")), snappedf(spr.rotation if spr != null else 0.0, 0.0001)])
	if t >= END_T:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
		var f := FileAccess.open(OUT, FileAccess.WRITE)
		f.store_string(JSON.stringify({"t0_frame": _t0_frame, "frames": _log}))
		f.close()
		get_tree().quit()
