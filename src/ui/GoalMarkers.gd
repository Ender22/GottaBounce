extends Control
## WK-210b: OFF-SCREEN GOAL MARKERS (Trials). The WK-210 readability floor keeps the goat readable on tall courses, so a
## gold ring 4,700 px above the start deck is no longer in frame at the start (Super Shot / Sky Ladder / The Climb). This
## points at it: one small bubble per off-screen objective, pinned to the screen edge in its direction, in the WK-36
## off-screen-bubble language (cream window, chocolate outline, pointer nub whose tip aims at the goal's TRUE screen
## position) with a GOLD rim and a mini copy of the GoalGate ring inside, so it reads "the goal is that way".
##
## Which goals: REACH_GOAL -> for each participant not yet HOME, the nearest goal gate (Sky Ladder's four lane rings would
## otherwise put four bubbles on the top edge for one goat); PHYSICS_PUZZLE -> every goal zone; PRECISION_LAND -> every
## un-landed pad. Only goal nodes the mode's camera_focus_points() also names (the same seam the camera and the objective
## panel use). Placement = EdgeIndicators.pin (TV safe line, corner-card keep-outs) and EdgeIndicators.separate, then kept
## clear of the objective panel. A marker fades out over Tuning.wk210b_fade_px as its goal approaches the screen edge, so it
## is gone exactly when the ring scrolls in (no pop, no flicker, no hysteresis needed).
##
## Presentation only (INV-12): reads the runner, the goal nodes and the viewport canvas transform; writes nothing. Instanced
## by scenes/ui/TrialsHUD.tscn under Root (first child: the objective panel and banners draw over it). Code-drawn like
## EdgeIndicators (dynamic count / rotation); no redraw while nothing is off-screen. px sizes in Tuning (wk210b_*), 1080p.

const EI := preload("res://src/ui/EdgeIndicators.gd")
const OUTLINE := Color(0.231373, 0.141176, 0.105882, 1.0)   # theme.tres chocolate
const CREAM := Color(1.0, 0.968627, 0.921569, 1.0)          # theme cream
const SHADOW := Color(0.117647, 0.066667, 0.035294, 0.3)     # theme card drop shadow
const GOLD := Color(1.0, 0.82, 0.25, 1.0)                    # GoalGate gold
const GREEN := Color(0.30, 0.95, 0.50, 1.0)                  # GoalGate inner ring
const DARK := Color(0.12, 0.09, 0.07, 0.92)                  # GoalGate backing ring
const ARC_PTS := 41
const SHOW_STATES := ["STAGE_INTRO", "COUNTDOWN", "COMBAT", "SUDDEN_DEATH"]

## QA feed (gbplay eval `debug_state()`): this frame's markers.
var markers: Array = []
var _seen: Dictionary = {}   # goal instance id -> usec it appeared (pop-in clock)
var _drawn_last := false
var _stage := -1
var _stage_t := 0.0
var _planned: Array = []     # WK-210b: this frame's marker rects before panel clearance (TrialsHUD dock cost)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _runner():
	var h = owner if owner != null else get_parent()
	while h != null and not ("_runner" in h):
		h = h.get_parent()
	return h.get("_runner") if h != null else null

func _process(dt: float) -> void:
	markers = _layout(dt)
	var any: bool = not markers.is_empty()
	if any or _drawn_last:
		queue_redraw()
	_drawn_last = any

func debug_state() -> Array:
	var out: Array = []
	for m in markers:
		var c: Vector2 = m["c"]
		var sp: Vector2 = m["sp"]
		out.append({"edge": str(m["edge"]), "centre": [roundf(c.x), roundf(c.y)], "goal_screen": [roundf(sp.x), roundf(sp.y)],
			"radius": snappedf(float(m["r"]), 0.1), "alpha": snappedf(float(m["a"]), 0.01), "goal": str(m["name"])})
	return out

# ------------------------------------------------------------------------------------------------ layout

func _layout(dt: float) -> Array:
	var out: Array = []
	var run = _runner()
	if not Tuning.wk210b_goal_markers or run == null or not is_instance_valid(run) or not (str(run.get("state")) in SHOW_STATES):
		_seen.clear()
		_stage = -1
		return out
	var mode = run.get("_mode")
	if mode == null or not mode.has_method("camera_focus_points"):
		return out
	# a new stage: hold the markers for wk210b_intro_delay_s (the old course's goal nodes are freed a tick after the swap,
	# and the camera snaps on the intro frame), then pop them in
	var si: int = int(run.get("stage_index"))
	if si != _stage:
		_stage = si
		_stage_t = 0.0
		_seen.clear()
	_stage_t += dt
	_planned = []
	var goals: Array = _target_goals(run, mode)
	if goals.is_empty():
		_seen.clear()
		return out
	var vp: Vector2 = get_viewport_rect().size
	var k: float = vp.y / Tuning.bubble_ref_height
	var xf: Transform2D = get_viewport().get_canvas_transform()
	var z: float = xf.get_scale().x
	var view := Rect2(Vector2.ZERO, vp)
	var r: float = Tuning.wk210b_radius_px * k
	var now_us: int = Time.get_ticks_usec()
	var live: Dictionary = {}
	for g in goals:
		var gn := g as Node2D
		var sp: Vector2 = xf * gn.global_position
		var half: Vector2 = Vector2(float(g.get("w")) if g.get("w") != null else 300.0,
			float(g.get("h")) if g.get("h") != null else 300.0) * 0.5 * z
		var gr := Rect2(sp - half, half * 2.0)
		var d: float = _outside(gr, view)   # screen px between the goal footprint and the screen edge (0 = touching / in)
		if d <= 0.0:
			continue
		var a: float = clampf(d / maxf(Tuning.wk210b_fade_px * k, 1.0), 0.0, 1.0)
		var id: int = g.get_instance_id()
		live[id] = true
		if not _seen.has(id):
			_seen[id] = now_us
		var pop: float = EI.pop_scale(float(now_us - int(_seen[id])) / 1000000.0)
		var edge: String = EI.pick_edge(sp, vp)
		out.append({"sp": sp, "edge": edge, "r": r, "pop": pop, "a": a, "name": str(gn.name),
			"c": EI.pin(sp, vp, edge, r, k)})
	for id in _seen.keys():
		if not live.has(id):
			_seen.erase(id)
	EI.separate(out, vp, k)
	# planned spots (before any panel clearance): the objective panel's dock chooser costs them like goal footprints, so the
	# panel docks elsewhere and the marker keeps its true along-edge position (TrialsHUD._slot_costs)
	for m in out:
		var pc: Vector2 = m["c"]
		var pr: float = float(m["r"]) + Tuning.bubble_pointer_px * k
		_planned.append(Rect2(pc - Vector2(pr, pr), Vector2(pr, pr) * 2.0))
	if _stage_t < Tuning.wk210b_intro_delay_s:
		_seen.clear()
		return []   # planned (the panel docks around them on the intro frame) but not drawn yet
	_clear_panel(out, vp, k)   # fallback only: the panel is sticky during play / had no free dock
	return out

## WK-210b: the marker spots this frame before panel clearance (screen rects incl. the nub), also during the intro delay.
func planned_rects() -> Array:
	return _planned

## How far (screen px) rect `g` lies outside `view` along the axis it is most outside; 0 if it touches / overlaps it.
static func _outside(g: Rect2, view: Rect2) -> float:
	var dx: float = maxf(view.position.x - g.end.x, g.position.x - view.end.x)
	var dy: float = maxf(view.position.y - g.end.y, g.position.y - view.end.y)
	return maxf(maxf(dx, dy), 0.0)

## The goal nodes to mark this frame (see the header). Goal nodes queued for deletion (the old course) never count.
func _target_goals(run, mode) -> Array:
	var pts: Array = mode.camera_focus_points(run)
	if pts.is_empty():
		return []
	var named: Array = []
	for grp in ["goal_gate", "goal_zone", "trials_target"]:
		for g in get_tree().get_nodes_in_group(grp):
			if not (g is Node2D) or (g as Node).is_queued_for_deletion():
				continue
			for fp in pts:
				if (g as Node2D).global_position.distance_to(fp as Vector2) < 1.0:
					named.append(g)
					break
	var gates: Array = named.filter(func(g) -> bool: return (g as Node).is_in_group("goal_gate"))
	if gates.size() <= 1:
		return named
	# REACH_GOAL with several gates: the nearest gate to each participant still flying (dedup), so one goat gets one marker
	var out: Array = named.filter(func(g) -> bool: return not (g as Node).is_in_group("goal_gate"))
	for p in run.get("players"):
		if not is_instance_valid(p):
			continue
		var home := false
		for g in gates:
			if g.has_method("has_player") and g.has_player(p):
				home = true
				break
		if home:
			continue
		var best = null
		var bd := INF
		for g in gates:
			var dd: float = (g as Node2D).global_position.distance_squared_to(p.global_position)
			if dd < bd:
				bd = dd
				best = g
		if best != null and not out.has(best):
			out.append(best)
	return out

## Keep every marker clear of the visible objective panel: slide it along its edge to the nearer free side.
func _clear_panel(list: Array, vp: Vector2, k: float) -> void:
	var hud = owner
	if hud == null:
		return
	var panel = hud.get("_home_panel")
	if panel == null or not is_instance_valid(panel) or not (panel as Control).is_visible_in_tree():
		return
	var pr: Rect2 = (panel as Control).get_global_rect().grow(Tuning.wk210b_panel_gap_px * k)
	for m in list:
		var c: Vector2 = m["c"]
		var r: float = float(m["r"]) + Tuning.bubble_pointer_px * k
		if not pr.grow(r).has_point(c):
			continue
		var edge: String = str(m["edge"])
		var opts: Array = []
		if edge == "top" or edge == "bottom":
			opts = [Vector2(pr.position.x - r, c.y), Vector2(pr.end.x + r, c.y)]
		else:
			opts = [Vector2(c.x, pr.position.y - r), Vector2(c.x, pr.end.y + r)]
		opts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(c) < b.distance_squared_to(c))
		for o in opts:
			var pinned: Vector2 = EI.pin(o, vp, edge, float(m["r"]), k)
			if not pr.grow(r).has_point(pinned):
				m["c"] = pinned
				break

# ------------------------------------------------------------------------------------------------ drawing

func _draw() -> void:
	if markers.is_empty():
		return
	var k: float = get_viewport_rect().size.y / Tuning.bubble_ref_height
	var t: float = float(Time.get_ticks_msec()) / 1000.0
	for m in markers:
		_draw_marker(m, k, t)

func _draw_marker(m: Dictionary, k: float, t: float) -> void:
	var a: float = float(m["a"])
	var c: Vector2 = m["c"]
	var r: float = float(m["r"]) * float(m["pop"])
	var rs: float = r / maxf(Tuning.wk210b_radius_px * k, 0.001)
	var ow: float = Tuning.bubble_outline_px * k * rs
	var rim: float = Tuning.wk210b_rim_px * k * rs
	var sp: Vector2 = m["sp"]
	var dir: Vector2 = sp - c
	dir = dir.normalized() if dir.length() > 0.001 else Vector2.UP
	var a0: float = dir.angle()
	# the nub breathes toward the goal (eye-catch, small)
	var nudge: float = 1.0 + Tuning.wk210b_nub_pulse * (0.5 + 0.5 * sin(t * TAU * Tuning.wk210b_nub_pulse_hz))
	# 1) shadow + gold pointer nub (tip aims at the goal's true screen position)
	draw_circle(c + Vector2(0.0, 4.0 * k * rs), r + 1.0, Color(SHADOW, SHADOW.a * a))
	var tip: Vector2 = c + dir * (r + Tuning.bubble_pointer_px * k * rs * nudge)
	var perp: Vector2 = dir.orthogonal()
	var nub := PackedVector2Array([tip, c + dir * (r * 0.78) + perp * (r * 0.46), c + dir * (r * 0.78) - perp * (r * 0.46)])
	draw_colored_polygon(nub, Color(GOLD, a))
	var nub_loop := nub.duplicate()
	nub_loop.append(nub[0])
	draw_polyline(nub_loop, Color(OUTLINE, a), ow, true)
	# 2) cream window, chocolate band, gold rim
	var inner: float = r - ow - rim
	draw_circle(c, inner + 1.0, Color(CREAM, a))
	draw_arc(c, r - ow * 0.5, a0, a0 + TAU, ARC_PTS, Color(OUTLINE, a), ow, true)
	draw_arc(c, r - ow - rim * 0.5, a0, a0 + TAU, ARC_PTS, Color(GOLD, a), rim, true)
	draw_arc(c, r - ow - rim, a0, a0 + TAU, ARC_PTS, Color(OUTLINE, a * 0.8), maxf(1.5, ow * 0.5), true)
	# 3) mini goal ring (the GoalGate telegraph: dark backing, gold ring, green inner ring, chevron)
	var gr: float = inner * 0.62
	draw_arc(c, gr + gr * 0.09, 0.0, TAU, ARC_PTS, Color(DARK, a), gr * 0.24, true)
	draw_arc(c, gr, 0.0, TAU, ARC_PTS, Color(GOLD, a), gr * 0.15, true)
	draw_arc(c, gr * 0.62, 0.0, TAU, ARC_PTS, Color(GREEN, a), gr * 0.09, true)
	var ch: float = gr * 0.32
	draw_polyline(PackedVector2Array([c + Vector2(-ch, -ch * 0.4), c + Vector2(0.0, ch * 0.6), c + Vector2(ch, -ch * 0.4)]),
		Color(GOLD, a), maxf(2.0, gr * 0.09), true)
