extends RefCounted
## WK-248 (docs/specs/wk248_kickoff_hud_2026-12-06.md §2 / §3.3 / §7.1): the predicted KICKOFF ZONE and the Call Spot search.
## Pure static helpers (preload as a const, no class_name: the ToyKit pattern, so no class-cache rebuild).
##
## The KZ is computed once per kickoff in CANVAS px (the 1920x1080 base viewport; canvas_items stretch scales it to any window):
##   circles  = [Vector3(x, y, r)]          the ball's spawn + every sample of every predicted path (GameMode.kickoff_ball_paths),
##                                           r = ball r on screen + wk248_kz_pad_px; Brawl / Trials: one spawn bloom per goat
##   capsules = [[Vector2 a, Vector2 b, r]] each goat's charge lane, its spawn -> the ball spawn, r = body r x wk248_goat_draw_mult + pad
## It is a prediction used for PLACEMENT; the live guard and the QA readout use the real ball and goats.

## Build the KZ for the runner's current kickoff. `vp` = the viewport whose canvas transform maps world -> canvas px.
static func build(runner, horizon_s: float, vp: Viewport) -> Dictionary:
	var kz := {"circles": [], "capsules": [], "bounds": Rect2(), "ball": false}
	if runner == null or not is_instance_valid(runner) or vp == null:
		return kz
	var xf: Transform2D = vp.get_canvas_transform()
	var zoom: float = xf.get_scale().x
	var pad: float = Tuning.wk248_kz_pad_px
	var circles: Array = []
	var capsules: Array = []
	var mode: Variant = runner.get("_mode")
	var paths: Array = []
	if mode != null and (mode as Object).has_method("kickoff_ball_paths"):
		paths = mode.kickoff_ball_paths(runner, horizon_s, 1.0 / 30.0)
	var ball: Node2D = null
	if not paths.is_empty():
		ball = runner.get_tree().get_first_node_in_group("sports_ball") as Node2D
	var players: Array = []
	var pv: Variant = runner.get("players")
	if pv is Array:
		for p in (pv as Array):
			if p is Node2D and is_instance_valid(p):
				if p.has_method("is_dead") and bool(p.call("is_dead")):
					continue
				players.append(p)
	if ball != null and is_instance_valid(ball):
		kz["ball"] = true
		var bv: Variant = ball.get("radius")
		var br: float = (float(bv) if bv != null else 60.0) * zoom + pad
		var bs: Vector2 = xf * ball.global_position
		circles.append(Vector3(bs.x, bs.y, br))   # the countdown's ball
		for path in paths:
			for wp in (path as PackedVector2Array):
				var sp: Vector2 = xf * wp
				circles.append(Vector3(sp.x, sp.y, br))
		for p in players:
			var gs: Vector2 = xf * (p as Node2D).global_position
			var lr: float = _body_r(p) * zoom * Tuning.wk248_goat_draw_mult + pad
			capsules.append([gs, bs, lr])
			# gravity sag: a charging goat drops below its straight lane before its boost lifts it (measured on CENTER PITCH /
			# LONG HAUL / THE BOWL: the lower-slot goat sits 30-60 px under its lane at GO + 0.2 s). The lane is swept down to
			# the free-fall drop at wk248_lane_sag_s, in wk248_lane_sag_steps parallel copies (0 s = the straight lane only).
			# 1v1 dive cone (UX grade 98405a4 Fix 1 fallback): the lone CPU dives down-diagonally under the ball 0.2-0.4 s after GO, so a 1v1
			# lane also fans from the goat to points wk248_dive_drop_world below the ball (2 rays: half and full drop, along gravity).
			if players.size() == 2 and Tuning.wk248_dive_drop_world > 0.0:
				var gd: Vector2 = GravityField.get_gravity_at((p as Node2D).global_position).normalized()
				for f in [0.5, 1.0]:
					capsules.append([gs, bs + gd * Tuning.wk248_dive_drop_world * zoom * float(f), lr])
			var ts: float = Tuning.wk248_lane_sag_s
			if ts > 0.0:
				var g: Vector2 = GravityField.get_gravity_at((p as Node2D).global_position) * zoom
				var n: int = maxi(1, Tuning.wk248_lane_sag_steps)
				for i in range(1, n + 1):
					var off: Vector2 = g * 0.5 * pow(ts * float(i) / float(n), 2.0)
					capsules.append([gs + off, bs + off, lr])
	else:
		var grow: float = maxf(Tuning.wk248_brawl_grow_min_px, Tuning.wk248_brawl_grow_world * zoom)
		for p in players:
			var gs2: Vector2 = xf * (p as Node2D).global_position
			circles.append(Vector3(gs2.x, gs2.y, _body_r(p) * zoom * Tuning.wk248_goat_draw_mult + pad + grow))
	kz["circles"] = circles
	kz["capsules"] = capsules
	kz["bounds"] = bounds_of(kz)
	return kz

static func _body_r(p) -> float:
	var rv: Variant = p.get("_radius")
	return float(rv) if rv != null else 44.0

## The AABB of every KZ shape (empty Rect2 when the KZ is empty).
static func bounds_of(kz: Dictionary) -> Rect2:
	var have := false
	var r := Rect2()
	for c in (kz.get("circles", []) as Array):
		var v: Vector3 = c
		var cr := Rect2(v.x - v.z, v.y - v.z, v.z * 2.0, v.z * 2.0)
		r = cr if not have else r.merge(cr)
		have = true
	for cap in (kz.get("capsules", []) as Array):
		var a: Vector2 = cap[0]
		var b: Vector2 = cap[1]
		var rr: float = float(cap[2])
		var cr2 := Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (a - b).abs()).grow(rr)
		r = cr2 if not have else r.merge(cr2)
		have = true
	return r

## Every KZ shape's bounding rect (MatchHUD's WK-226b top-banner dodge takes these as extra blocks).
static func shape_rects(kz: Dictionary) -> Array:
	var out: Array = []
	for c in (kz.get("circles", []) as Array):
		var v: Vector3 = c
		out.append(Rect2(v.x - v.z, v.y - v.z, v.z * 2.0, v.z * 2.0))
	for cap in (kz.get("capsules", []) as Array):
		var a: Vector2 = cap[0]
		var b: Vector2 = cap[1]
		out.append(Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (a - b).abs()).grow(float(cap[2])))
	return out

## True when `rect` meets any KZ circle or capsule.
static func hits(kz: Dictionary, rect: Rect2) -> bool:
	if kz.is_empty():
		return false
	var bb: Rect2 = kz.get("bounds", Rect2())
	if bb.size == Vector2.ZERO or not bb.intersects(rect):
		return false
	for c in (kz.get("circles", []) as Array):
		var v: Vector3 = c
		if circle_hits_rect(Vector2(v.x, v.y), v.z, rect):
			return true
	for cap in (kz.get("capsules", []) as Array):
		if segment_rect_dist(cap[0], cap[1], rect) < float(cap[2]):
			return true
	return false

static func circle_hits_rect(c: Vector2, r: float, rect: Rect2) -> bool:
	var q := Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
	return q.distance_squared_to(c) < r * r

## Distance from segment a-b to the rect (0 when they touch or overlap).
static func segment_rect_dist(a: Vector2, b: Vector2, rect: Rect2) -> float:
	if rect.has_point(a) or rect.has_point(b):
		return 0.0
	var corners: Array = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for i in range(4):
		if Geometry2D.segment_intersects_segment(a, b, corners[i], corners[(i + 1) % 4]) != null:
			return 0.0
	var best: float = INF
	for p in [a, b]:
		var v: Vector2 = p
		var q := Vector2(clampf(v.x, rect.position.x, rect.end.x), clampf(v.y, rect.position.y, rect.end.y))
		best = minf(best, q.distance_to(v))
	for cv in corners:
		var c: Vector2 = cv
		best = minf(best, Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c))
	return best

## The reserved rect of a call at `centre`: the rest rect (`size` = the scale-1.0 label) x `s` x the reserve factor about the centre,
## plus the exit drift on the far side from the KZ (below = the drift goes down). The width factor also covers the landing squash
## (wk248_call_squash.x 1.12 > wk248_reserve_scale 1.10) so every animated frame fits inside it.
static func reserved_rect(centre: Vector2, size: Vector2, s: float, below: bool) -> Rect2:
	var fx: float = maxf(Tuning.wk248_reserve_scale, Tuning.wk248_call_squash.x)
	var fy: float = maxf(Tuning.wk248_reserve_scale, Tuning.wk248_call_squash.y)
	var w: float = size.x * s * fx
	var h: float = size.y * s * fy
	var r := Rect2(centre - Vector2(w, h) * 0.5, Vector2(w, h))
	var drift: float = Tuning.wk248_call_out_drift_px
	if below:
		r.size.y += drift
	else:
		r.position.y -= drift
		r.size.y += drift
	return r

## The Call Spot search (§3.3): x fixed (clamped so the rect stays legal), for each candidate scale test centres y = mid + 12 k,
## alternating DOWN first (0, +12, -12, +24, -24 ...) out to +- wk248_search_max_dy_px. The first reserved rect inside `legal`, clear
## of every `blocks` rect and of the KZ wins. {centre, scale, kind ("low" | "high" | "scaled" | "rail"), rect, below}.
## No fit -> kind "rail" (the caller draws the RAIL STAMP on `rail`).
static func find_spot(kz: Dictionary, size: Vector2, blocks: Array, legal: Rect2, x: float, mid_y: float, rail: Rect2) -> Dictionary:
	var bb: Rect2 = kz.get("bounds", Rect2())
	var kz_mid: float = bb.get_center().y if bb.size != Vector2.ZERO else -INF
	var step: float = maxf(1.0, Tuning.wk248_search_step_px)
	var n: int = int(Tuning.wk248_search_max_dy_px / step)
	for sv in Tuning.wk248_call_scales:
		var s: float = float(sv)
		for k in range(0, 2 * n + 1):
			var dy: float = 0.0
			if k > 0:
				dy = step * floorf(float(k + 1) * 0.5) * (1.0 if k % 2 == 1 else -1.0)
			var cy: float = mid_y + dy
			var below: bool = cy >= kz_mid
			var probe: Rect2 = reserved_rect(Vector2(x, cy), size, s, below)
			var cx: float = clampf(x, legal.position.x + probe.size.x * 0.5, legal.end.x - probe.size.x * 0.5)
			var r: Rect2 = reserved_rect(Vector2(cx, cy), size, s, below)
			if not legal.encloses(r):
				continue
			var blocked := false
			for b in blocks:
				var br: Rect2 = b
				if br.size.x > 0.0 and br.size.y > 0.0 and br.intersects(r):
					blocked = true
					break
			if blocked or hits(kz, r):
				continue
			var kind: String = "scaled" if s < 0.999 else ("low" if below else "high")
			return {"centre": Vector2(cx, cy), "scale": s, "kind": kind, "rect": r, "below": below}
	return {"centre": rail.get_center(), "scale": 1.0, "kind": "rail", "rect": rail, "below": false}

## Area (px^2) of a circle inside a rect (QA overlap readout; 32 vertical slices, exact enough for a 0 / not-0 gate).
static func circle_rect_area(c: Vector2, r: float, rect: Rect2) -> float:
	if r <= 0.0 or not circle_hits_rect(c, r, rect):
		return 0.0
	var x0: float = maxf(c.x - r, rect.position.x)
	var x1: float = minf(c.x + r, rect.end.x)
	if x1 <= x0:
		return 0.0
	var n: int = 32
	var w: float = (x1 - x0) / float(n)
	var area: float = 0.0
	for i in range(n):
		var x: float = x0 + (float(i) + 0.5) * w
		var dx: float = x - c.x
		var hh: float = r * r - dx * dx
		if hh <= 0.0:
			continue
		var h: float = sqrt(hh)
		var y0: float = maxf(c.y - h, rect.position.y)
		var y1: float = minf(c.y + h, rect.end.y)
		if y1 > y0:
			area += (y1 - y0) * w
	return area
