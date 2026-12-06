extends Control
## WK-248 THE CALL SPOT (docs/specs/wk248_kickoff_hud_2026-12-06.md §3.1-§3.4, §7.4). Script on Root/CallSpot in SportsHUD.tscn /
## MatchHUD.tscn / TrialsHUD.tscn. The countdown digits "3 / 2 / 1" and the round-start call (KICK OFF! / SERVE! / BOUNCE!) are drawn
## here, at ONE centre chosen once per kickoff (on the first COUNTDOWN frame) clear of the predicted Kickoff Zone (KickoffZone.gd). The
## spot never moves during the countdown or the call. The call lives 0.60 s: pop -> trampoline squash -> hold -> shrink-away exit that
## drifts AWAY from the KZ (never grows into the lanes). A live guard starts a fast exit if the real ball / a goat reaches the reserved
## rect. No room anywhere -> the RAIL STAMP (a 64 px call on a ToyHudPlate over the score chip / top rail).
##
## The owning HUD provides: wk248_layout() -> {legal: Rect2, blocks: Array[Rect2], rail: Rect2, x: float},
## wk248_call_word() -> String, wk248_hud_rects() -> [[name, Rect2, alpha]] (the OTHER kickoff-HUD rects, for the QA readout),
## wk248_format() -> String. QA: wk248_log (last 32 kickoffs, spec §7.4), wk248_kz().

const KZ := preload("res://src/ui/KickoffZone.gd")
const LOG_MAX := 32
const DIGIT_POP_FROM := 0.3   # unchanged countdown motion (scale 0.3 -> 1.0, 0.15 s, TRANS_BACK / EASE_OUT)
const DIGIT_POP_S := 0.15

var wk248_log: Array = []      # QA: one entry per kickoff (the same dict is filled live through the window)
var entry: Dictionary = {}     # this kickoff's entry
var kz: Dictionary = {}        # this kickoff's KZ (canvas px)
var spot: Dictionary = {}      # {centre, scale, kind, rect, below}
var _hud: Node = null
var _runner = null
var _need := true              # a fresh kickoff: prepare on the next COUNTDOWN frame
var _tw: Tween = null
var _target: Control = null    # the node the motion animates: CallLabel, or RailPlate for the stamp
var _call_on := false          # the call (not a digit) is on screen
var _exiting := false
var _go := false               # GO has happened this kickoff
var _go_t := 0.0               # game s since GO (summed process delta)
var _cd_t := 0.0               # game s since the kickoff was prepared (COUNTDOWN start)
var _window := false           # the QA overlap window is open
var _size1 := Vector2.ZERO     # the call word's label size at scale 1.0
var _pop_phase := false        # QA: the call's pop phase (its overshoot is logged)
var _rail_hide: Control = null   # the HUD's chip CONTENT the rail stamp covers (hidden while the stamp is up; Fix 4)
var _fast_out := false         # the guard's fast exit is running (no second trip)
var _guard_prev: Dictionary = {}   # live circle key -> its canvas centre last frame (the guard's velocity)
var _beat := false             # QA: the first countdown beat (the "3") has been shown; the kickoff rule's window starts here

@onready var _label: Label = $CallLabel
@onready var _plate: PanelContainer = $RailPlate
@onready var _rail_label: Label = $RailPlate/RailLabel

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.visible = false
	_plate.visible = false

func setup(hud: Node, runner) -> void:
	_hud = hud
	_runner = runner

## A REMATCH / scene reset: nothing on screen, the next countdown prepares a fresh kickoff.
func reset_match() -> void:
	hide_now()
	_need = true
	_window = false

## QA (spec §7.4 / A2): the KZ of the current kickoff.
func wk248_kz() -> Dictionary:
	return kz

## True while the call or a digit is on screen.
func showing() -> bool:
	return _target != null and _target.visible and _target.modulate.a > 0.0

## WK-226b feed (MatchHUD, spec §3.7): the KZ shapes' rects from COUNTDOWN start until GO + 1.0, else [].
func kz_block_rects() -> Array:
	if kz.is_empty() or _need:
		return []
	if _go and _go_t > 1.0:
		return []
	return KZ.shape_rects(kz)

# ------------------------------------------------------------------ the kickoff

## Compute the KZ + the Call Spot for this kickoff (once; the first COUNTDOWN frame or the "3", whichever runs first).
func ensure_prepared() -> void:
	if _need and _runner != null and str(_runner.get("state")) == "COUNTDOWN":
		_prepare()

func _prepare() -> void:
	_need = false
	hide_now()
	var lay: Dictionary = _hud.call("wk248_layout")
	_rail_hide = lay.get("rail_hide", null) as Control
	kz = KZ.build(_runner, Tuning.wk248_kz_horizon_s, get_viewport())
	var word: String = str(_hud.call("wk248_call_word"))
	_size1 = _measure(word, 1.0)
	var vs: Vector2 = get_viewport_rect().size
	var lx: float = float(lay.get("x", vs.x * 0.5))
	spot = KZ.find_spot(kz, _size1, lay.get("blocks", []), lay.get("legal", Rect2(Vector2.ZERO, vs)), lx, vs.y * 0.5,
		lay.get("rail", Rect2()))
	position = spot["centre"]
	_go = false
	_go_t = 0.0
	_cd_t = 0.0
	_call_on = false
	_exiting = false
	_fast_out = false
	_window = true
	_beat = false
	var bb: Rect2 = kz.get("bounds", Rect2())
	entry = {"stage": int(_runner.get("stage_index")), "court": str(_runner.get("level_name")),
		"format": str(_hud.call("wk248_format")) if _hud.has_method("wk248_format") else "",
		"kind": str(spot["kind"]), "centre": [snappedf((spot["centre"] as Vector2).x, 0.1), snappedf((spot["centre"] as Vector2).y, 0.1)],
		"scale": float(spot["scale"]), "word": word, "size1": [snappedf(_size1.x, 0.1), snappedf(_size1.y, 0.1)],
		"rect": _r4(spot["rect"]), "kz_bounds": _r4(bb), "kz_n": [(kz["circles"] as Array).size(), (kz["capsules"] as Array).size()],
		"guard_trips": 0, "go_msec": -1, "first_touch_t": -1.0, "wing": {}, "frames": 0, "overlap_frames": 0,
		"max_overlap_px2": 0.0, "worst": {}, "digit_centres": [], "call_centre": [], "call_vis_s": -1.0, "pop_peak": 0.0,
		"scale_max": [0.0, 0.0], "window_s": -1.0, "window_end": ""}
	wk248_log.append(entry)
	while wk248_log.size() > LOG_MAX:
		wk248_log.pop_front()
	if Tuning.wk248_qa_print:   # WK-262 (Soak #4 N1): QA-armed runs only; the record above is always kept
		print("WK-248: stage %d %s call spot %s (%.0f, %.0f) s %.2f kz y %.0f-%.0f" % [int(entry["stage"]), entry["court"],
			entry["kind"], (spot["centre"] as Vector2).x, (spot["centre"] as Vector2).y, float(spot["scale"]), bb.position.y, bb.end.y])

static func _r4(r: Rect2) -> Array:
	return [snappedf(r.position.x, 0.1), snappedf(r.position.y, 0.1), snappedf(r.end.x, 0.1), snappedf(r.end.y, 0.1)]

## The call label's size for `word` at candidate scale `s` (font size, not node scale: the text stays crisp).
func _measure(word: String, s: float) -> Vector2:
	_style_label(word, s)
	return _label.get_minimum_size()

func _style_label(text: String, s: float) -> void:
	_label.text = text
	_label.add_theme_font_size_override("font_size", int(round(float(Tuning.wk248_call_px) * s)))
	_label.add_theme_constant_override("outline_size", int(round(float(Tuning.wk248_call_outline_px) * s)))

## Put `text` at the spot (CallLabel, or the rail stamp) and return the node to animate.
func _apply_text(text: String, color: Color) -> Control:
	if spot.is_empty():
		spot = {"centre": get_viewport_rect().size * 0.5, "scale": 1.0, "kind": "low", "rect": Rect2(), "below": true}
	position = spot["centre"]
	if str(spot["kind"]) == "rail":
		_label.visible = false
		var rr: Rect2 = spot["rect"]
		_rail_label.text = text
		_rail_label.add_theme_font_size_override("font_size", Tuning.wk248_rail_stamp_px)
		_rail_label.add_theme_color_override("font_color", color)
		_plate.position = -rr.size * 0.5
		_plate.size = rr.size
		_plate.pivot_offset = rr.size * 0.5
		_plate.visible = true
		_target = _plate
		if _rail_hide != null and is_instance_valid(_rail_hide):
			_rail_hide.modulate.a = 0.0   # no chip glyph ghosts through the stamp plate
	else:
		_plate.visible = false
		_style_label(text, float(spot["scale"]))
		_label.add_theme_color_override("font_color", color)
		_label.reset_size()
		var sz: Vector2 = _label.get_minimum_size()
		_label.size = sz
		_label.position = -sz * 0.5
		_label.pivot_offset = sz * 0.5
		_label.visible = true
		_target = _label
	_target.modulate = Color(1, 1, 1, 1)
	return _target

## A countdown digit (white): unchanged motion, held until the next beat replaces it.
func show_digit(text: String, color: Color = Color.WHITE) -> void:   # WK-249: + color (a THE KICK stage tints the 3-2-1 in the kicking team's colour)
	ensure_prepared()
	_kill_tw()
	_call_on = false
	_exiting = false
	_fast_out = false
	var t: Control = _apply_text(text, color)   # WK-249 (was Color.WHITE; every other caller still passes the default)
	_beat = true
	t.scale = Vector2.ONE * DIGIT_POP_FROM
	_tw = create_tween()
	_tw.tween_property(t, "scale", Vector2.ONE, DIGIT_POP_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not entry.is_empty():
		(entry["digit_centres"] as Array).append([snappedf(position.x, 0.1), snappedf(position.y, 0.1), text])

## The round-start call (gold KICK OFF! / SERVE! / BOUNCE!) at GO: 0.60 s, §3.2.
func show_call(text: String, color: Color) -> void:
	ensure_prepared()
	_kill_tw()
	var t: Control = _apply_text(text, color)
	_beat = true
	_guard_prev = {}
	_call_on = true
	_exiting = false
	_fast_out = false
	_go = true
	_go_t = 0.0
	if not entry.is_empty():
		entry["go_msec"] = Time.get_ticks_msec()
		entry["call_centre"] = [snappedf(position.x, 0.1), snappedf(position.y, 0.1), text]
	t.scale = Vector2.ONE * Tuning.wk248_call_pop_from
	_pop_phase = true
	_tw = create_tween()
	_tw.tween_property(t, "scale", Vector2.ONE, Tuning.wk248_call_pop_s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tw.tween_callback(func() -> void:
		_pop_phase = false
		t.scale = Tuning.wk248_call_squash)   # the landing squash: the word lands like a goat on a trampoline
	_tw.tween_property(t, "scale", Vector2.ONE, Tuning.wk248_call_squash_s).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tw.tween_interval(Tuning.wk248_call_hold_s)
	_tw.tween_callback(_begin_exit)

## Exit: scale 1.0 -> 0.75, alpha 1 -> 0, drift 30 px AWAY from the KZ (down for a low spot, up for a high one; the stamp stays put).
func _begin_exit() -> void:
	if _target == null:
		return
	_exiting = true
	var t: Control = _target
	var dir: float = 0.0
	if str(spot.get("kind", "")) != "rail":
		dir = 1.0 if bool(spot.get("below", true)) else -1.0
	_kill_tw()
	_tw = create_tween().set_parallel(true)
	var tt: float = Tuning.wk248_call_out_s
	_tw.tween_property(t, "scale", Vector2.ONE * Tuning.wk248_call_out_scale, tt).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tw.tween_property(t, "modulate:a", 0.0, tt).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tw.tween_property(t, "position:y", t.position.y + dir * Tuning.wk248_call_out_drift_px, tt).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tw.chain().tween_callback(_finish_call)

## Live guard (§3.4): the fast exit (alpha -> 0 in wk248_guard_out_s, no drift). Counted in guard_trips.
func _guard_trip(what: String, gap_px: float = -1.0) -> void:
	if _target == null:
		return
	_exiting = true
	_fast_out = true
	_kill_tw()
	# WK-248d: the fast exit is the normal exit's shape, compressed - shrink to wk248_call_out_scale and fade TOGETHER over
	# wk248_guard_out_s (no drift: the word leaves where it is). A bare alpha fade read as a cut (UX re-grade a7d554d).
	var tt: float = Tuning.wk248_guard_out_s
	_tw = create_tween().set_parallel(true)
	_tw.tween_property(_target, "scale", Vector2.ONE * Tuning.wk248_call_out_scale, tt).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)   # WK-248d: EASE_OUT (UX b7123ed)
	_tw.tween_property(_target, "modulate:a", 0.0, tt).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)   # WK-248d: EASE_OUT (UX b7123ed)
	_tw.chain().tween_callback(_finish_call)
	if not entry.is_empty():
		entry["guard_trips"] = int(entry["guard_trips"]) + 1
		entry["guard_what"] = what
		entry["guard_t"] = snappedf(_go_t, 0.001)
		entry["guard_min_dist_px"] = snappedf(gap_px, 0.1)   # circle edge -> drawn glyph rect gap at the trip (now, not projected)
	if Tuning.wk248_qa_print:   # WK-262 (Soak #4 N1): QA-armed runs only; entry keeps guard_trips / guard_* either way
		print("WK-248: guard trip (%s) at GO+%.2f gap %.1f px" % [what, _go_t, gap_px])

func _finish_call() -> void:
	if not entry.is_empty() and _call_on:
		entry["call_vis_s"] = snappedf(_go_t, 0.001)
	_call_on = false
	_exiting = false
	_fast_out = false
	_pop_phase = false
	if _target != null:
		_target.visible = false
		_target.modulate.a = 1.0
		_target.scale = Vector2.ONE
	_show_rail_content()

func _show_rail_content() -> void:
	if _rail_hide != null and is_instance_valid(_rail_hide):
		_rail_hide.modulate.a = 1.0

func hide_now() -> void:
	_kill_tw()
	_call_on = false
	_exiting = false
	_fast_out = false
	_pop_phase = false
	_label.visible = false
	_plate.visible = false
	_label.scale = Vector2.ONE
	_plate.scale = Vector2.ONE
	_show_rail_content()

func _kill_tw() -> void:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_tw = null

# ------------------------------------------------------------------ per frame: guard + QA window

func _process(delta: float) -> void:
	if _runner == null or not is_instance_valid(_runner):
		return
	var st: String = str(_runner.get("state"))
	if st == "COUNTDOWN":
		if _need:
			_prepare()
	elif st != "COMBAT" and st != "SUDDEN_DEATH":
		if st == "STAGE_END" and _target != null and _target.visible:
			hide_now()   # a goal inside the call: the goal banner owns the screen
		if _window:
			_close_window("state " + st)
		_need = true
	if _need:
		return
	_cd_t += delta
	if _go:
		_go_t += delta
	if _call_on and _target != null and _target.visible:
		var sc: Vector2 = _target.scale
		if not entry.is_empty():
			var mx: Array = entry["scale_max"]
			entry["scale_max"] = [maxf(float(mx[0]), sc.x), maxf(float(mx[1]), sc.y)]
			if _pop_phase:
				entry["pop_peak"] = maxf(float(entry["pop_peak"]), maxf(sc.x, sc.y))
		if not _fast_out and str(spot.get("kind", "")) != "rail":   # §3.4: from GO until the exit has finished (a normal exit can be cut short)
			_guard()
	if _window and _beat:   # the kickoff rule runs from the first countdown beat (the GOAL! banner leaves on that same "3")
		_qa_sample()

## Live guard, time-to-contact (UX grade 98405a4 Fix 1): against the call's DRAWN glyph rect (call_rect(): the pop / squash scale
## included), each live circle is swept from its centre p to p + v x wk248_guard_lead_s (v = last frame's canvas velocity; none on a
## circle's first frame) with radius r + wk248_guard_margin_px. A hit = the word could no longer finish its fast fade before contact.
func _guard() -> void:
	var cr: Array = call_rect()
	if cr.is_empty():
		return
	var rr: Rect2 = cr[1]
	var m: float = Tuning.wk248_guard_margin_px
	var dt: float = get_process_delta_time()
	var seen: Dictionary = {}
	for c in _live_circles():
		var v: Array = c
		var p: Vector2 = v[0]
		var key: String = str(v[2])
		seen[key] = p
		var lead: Vector2 = p
		if _guard_prev.has(key) and dt > 0.0:
			lead = p + (p - (_guard_prev[key] as Vector2)) / dt * Tuning.wk248_guard_lead_s
		var gap: float = KZ.segment_rect_dist(p, lead, rr) - float(v[1])
		if gap < m:
			_guard_prev = seen
			_guard_trip(key, KZ.segment_rect_dist(p, p, rr) - float(v[1]))
			return
	_guard_prev = seen

## The live ball circle (r x 1.0) and goat circles (body r x 1.15), canvas px: [[centre, r, what]].
func _live_circles() -> Array:
	var out: Array = []
	for b in get_tree().get_nodes_in_group("sports_ball"):
		if b is Node2D and is_instance_valid(b) and (b as Node2D).is_visible_in_tree():
			var xf: Transform2D = (b as Node2D).get_global_transform_with_canvas()
			var bv: Variant = b.get("radius")
			out.append([xf.origin, (float(bv) if bv != null else 60.0) * xf.get_scale().x, "ball"])
	var pv: Variant = _runner.get("players")
	if pv is Array:
		var i: int = 0
		for p in (pv as Array):
			if p is Node2D and is_instance_valid(p) and (p as Node2D).is_visible_in_tree() \
					and not (p.has_method("is_dead") and bool(p.call("is_dead"))):
				var gx: Transform2D = (p as Node2D).get_global_transform_with_canvas()
				var rv: Variant = p.get("_radius")
				out.append([gx.origin, (float(rv) if rv != null else 44.0) * 1.15 * gx.get_scale().x, "goat%d" % i])
			i += 1
	return out

## The call / digit's on-screen rect (its transform includes the pop / squash / exit scale) and effective alpha.
func call_rect() -> Array:
	if _target == null or not _target.is_visible_in_tree():
		return []
	var r: Rect2 = _target.get_global_transform() * Rect2(Vector2.ZERO, _target.size)
	return ["CallSpot/" + str(_target.name), r, _target.modulate.a * modulate.a]

func _qa_sample() -> void:
	if entry.is_empty():
		return
	var mode: Variant = _runner.get("_mode")
	var ft: float = -1.0
	if mode != null and (mode as Object).has_method("kickoff_stats"):
		ft = float((mode.kickoff_stats() as Dictionary).get("first_touch_t", -1.0))
	if _go and ft >= 0.0:
		entry["first_touch_t"] = ft
	entry["frames"] = int(entry["frames"]) + 1
	var rects: Array = []
	var own: Array = call_rect()
	if not own.is_empty():
		rects.append(own)
	if _hud != null and _hud.has_method("wk248_hud_rects"):
		rects.append_array(_hud.call("wk248_hud_rects"))
	var circles: Array = _live_circles()
	var hit := false
	var frame_max: float = 0.0
	var worst: Dictionary = {}
	for rv in rects:
		var rr: Array = rv
		if float(rr[2]) <= Tuning.wk248_qa_alpha:
			continue
		for cv in circles:
			var c: Array = cv
			var a: float = KZ.circle_rect_area(c[0], float(c[1]), rr[1])
			if a > 0.0:
				hit = true
				if a > frame_max:
					frame_max = a
					worst = {"t": snappedf(_go_t if _go else _cd_t - Tuning.countdown_beat * 3.0, 0.001), "go": _go,
						"hud_node": str(rr[0]), "what": str(c[2]), "px2": snappedf(a, 0.1)}
	if hit:
		entry["overlap_frames"] = int(entry["overlap_frames"]) + 1
		if frame_max > float(entry["max_overlap_px2"]):
			entry["max_overlap_px2"] = snappedf(frame_max, 0.1)
			entry["worst"] = worst
	# window end (§7.4): first touch + 1.0 s (sports), GO + 1.0 s (no ball), hard cap
	if _go:
		var has_ball: bool = bool(kz.get("ball", false))
		if not has_ball and _go_t >= Tuning.wk248_qa_post_touch_s:
			_close_window("go+post")
		elif has_ball and ft >= 0.0 and _go_t >= ft + Tuning.wk248_qa_post_touch_s:
			_close_window("touch+post")
		elif _go_t >= Tuning.wk248_qa_cap_s:
			_close_window("cap")

func _close_window(why: String) -> void:
	_window = false
	if not entry.is_empty():
		entry["window_s"] = snappedf(_go_t, 0.001)
		entry["window_end"] = why

## QA: the game s since GO of the current kickoff (-1 before GO).
func go_t() -> float:
	return _go_t if _go else -1.0

func window_open() -> bool:
	return _window
