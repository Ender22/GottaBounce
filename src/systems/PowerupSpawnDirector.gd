class_name PowerupSpawnDirector
extends Node
## Powerup spawn pacing (spec §4). First telegraph pu_first_spawn after "BOUNCE!"; each later
## telegraph starts pu_spawn_interval after the previous BUBBLE went live. Field cap
## pu_max_on_field (skips its beat at cap; uncollected bubbles never despawn). Placement:
## random `powerup_spawner` point from the level JSON, never the same point back-to-back.
## Drop roll: PowerupSystem weights, never the same id twice in a row. Sudden death stops
## spawning and pops live bubbles; ROUND_END clears the whole field.
## Owned by the match mode: reset() at round start, on_sudden_death(), clear_field().

const BUBBLE_PATH := "res://src/entities/PowerupBubble.gd"
const SPARKLE_TEX := "res://assets/fx/star_sparkle.png"
const CAP_RETRY := 0.5   # s between cap re-checks once a beat has been skipped

var arena = null            # match mode: reads arena.state ("COMBAT" gates the clock)
var points: Array = []      # Vector2 spawner positions from the level JSON
var _timer := 0.0           # time until the next telegraph starts
var _stopped := true        # true outside COMBAT / after sudden death
var _last_point := -1
var _last_id := ""
var _telegraph: CPUParticles2D = null
var _telegraph_t := 0.0
var _pending_point := -1
# WK-169c §2.8 (b): a golden drop CLAIMS its fair point. While claimed, no regular telegraph / pick lands within the claim radius.
var _claim_pos := Vector2.INF      # WK-169c: the golden telegraph / bubble point (INF = no claim)
var _claim_r := 0.0                # WK-169c
var wk169c_claim_pops := 0         # WK-169c QA: regular bubbles upgrade-popped by a claim
var wk169c_claim_cancels := 0      # WK-169c QA: regular telegraphs cancelled by a claim
var wk169c_claimed_picks := 0      # WK-169c QA: regular telegraphs that landed on a claimed point (must stay 0)
var wk169c_claim_waits := 0        # WK-169c QA: beats skipped because every spawner was claimed
# WK-263 (docs/specs/wk263_powerup_inview_2026-12-06.md): the in-view pick / hold behind Tuning.wk263_inview_on, plus the §8 telemetry
# in BOTH arms (read-only: no RNG, no state the OFF pick reads). Per stage -> round_stats.wk263 (PartyMatch calls wk263_finalize).
signal wk263_event(kind: String, d: Dictionary)   # WK-263 QA: pu_tel / pu_live / pu_end / pu_hold (MatchRecorder logs them as events)
var wk263_new_points: Array = []   # WK-263: this level's "wk263_only" spawners (LevelLoader), excluded from the paired "today" set
var _wk263: Dictionary = {}        # WK-263: this stage's telemetry record ({} until the first COMBAT tick / beat)
var _wk263_done: Array = []        # WK-263: finished stage records of this match (wk263_qa run totals)
var _wk263_clock := 0.0            # WK-263: the director's COMBAT clock (physics delta: pause / hit-stop aware)
var _wk263_hold_since := -1.0      # WK-263: clock at this beat's first view hold (-1 = not holding)
var _wk263_beat: Dictionary = {}   # WK-263: the beat record of the telegraph in progress
var _wk263_kind := ""              # WK-263: the ON pick's kind (inview / noview)
var _wk263_ev: Dictionary = {}     # WK-263: the last E1-E4 evaluation (_wk263_eval)

func setup(arena_ref, spawn_points: Array) -> void:
	arena = arena_ref
	points = spawn_points
	if points.is_empty():
		push_warning("PowerupSpawnDirector: level has no powerup_spawner objects — spawning disabled")

## CD1-01: the runner calls this on EVERY stage load with that level's `powerup_spawner` points (setup()
## only ever saw the boot placeholder level, so every mode used to spawn at islands_void's points).
## Zero points = spawning disabled for this stage — the AUTHORED off-switch for SPORTS courts and TRIALS
## courses (docs/specs/v5_sports_mode.md §5 "zero powerup_spawners ... TRIALS' trick"), not an error.
func set_points(spawn_points: Array) -> void:
	_wk263_hold_end("set_points")   # WK-263
	points = spawn_points.duplicate()
	_last_point = -1
	release_claim()   # WK-169c
	_cancel_telegraph()
	if points.is_empty():
		_stopped = true

## Round start (called at BOUNCE!): fresh clock, spawning armed.
func reset() -> void:
	_wk263_hold_end("reset")   # WK-263
	_wk263_clock = 0.0   # WK-263
	_wk263 = {}   # WK-263: a fresh stage record (the previous one went to round_stats via wk263_finalize)
	_timer = Tuning.pu_first_spawn
	_stopped = points.is_empty()
	_cancel_telegraph()

## Sudden death (spec §4): spawner off, live bubbles pop, mid-telegraph spawns cancelled.
func on_sudden_death() -> void:
	_wk263_hold_end("sd")   # WK-263
	_stopped = true
	_cancel_telegraph()
	for b in get_tree().get_nodes_in_group("pu_bubble"):
		if b.has_method("pop"):
			b.pop()

## ROUND_END sweep is PowerupSystem.round_sweep() (frees group pu_field); we just disarm.
func stop() -> void:
	_wk263_hold_end("stop")   # WK-263
	_stopped = true
	_cancel_telegraph()

func _physics_process(delta: float) -> void:
	if _stopped or arena == null or str(arena.state) != "COMBAT":
		return
	_wk263_tick(delta)   # WK-263 telemetry (both arms): clock, seen telegraph seconds, at-cap off-frame seconds
	# telegraph in progress → bubble goes live when it finishes
	if _telegraph != null:
		_telegraph_t -= delta
		if _telegraph_t <= 0.0:
			_spawn_bubble()
		return
	_timer -= delta
	if _timer > 0.0:
		return
	if _bubble_count() >= Tuning.pu_max_on_field:
		_timer = CAP_RETRY   # at cap: skip the beat, re-check shortly (spec §4)
		return
	_start_telegraph()

func _bubble_count() -> int:
	var n := 0
	for b in get_tree().get_nodes_in_group("pu_bubble"):
		if is_instance_valid(b) and not b.is_queued_for_deletion():
			n += 1
	return n

## 1.0s of converging sparkles at the spawn point — the starting gun for the scramble (spec §2).
func _start_telegraph() -> void:
	_pending_point = _pick_point()
	if _pending_point == -2:   # WK-169c: every spawner is claimed by the golden drop -> wait (no refund / catch-up)
		_pending_point = -1   # WK-169c
		_timer = CAP_RETRY   # WK-169c
		wk169c_claim_waits += 1   # WK-169c
		return   # WK-169c
	if _pending_point == -3:   # WK-263: no spawner passes E1-E4 -> hold the beat (never an off-frame fallback, no catch-up)
		_pending_point = -1   # WK-263
		_timer = Tuning.wk263_hold_retry_s   # WK-263
		_wk263_hold_check()   # WK-263
		return   # WK-263
	if _pending_point < 0:
		_stopped = true
		return
	if _claimed(points[_pending_point]):   # WK-169c QA tripwire (never expected)
		wk169c_claimed_picks += 1   # WK-169c
	_wk263_on_pick(_pending_point)   # WK-263 telemetry: the beat record (both arms)
	var pos: Vector2 = points[_pending_point]
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.emitting = true
	p.amount = 30
	p.lifetime = 0.45
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE_SURFACE
	p.emission_sphere_radius = 150.0
	p.direction = Vector2.ZERO
	p.spread = 0.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.0
	p.radial_accel_min = -1500.0
	p.radial_accel_max = -2100.0
	if ResourceLoader.exists(SPARKLE_TEX):
		p.texture = load(SPARKLE_TEX)
		p.scale_amount_min = 0.16
		p.scale_amount_max = 0.3
	else:
		p.scale_amount_min = 2.0
		p.scale_amount_max = 3.4
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.colors = PackedColorArray([Color(1.0, 0.95, 0.55, 0.0), Color(1.0, 0.92, 0.5, 1.0), Color(1.0, 1.0, 0.9, 1.0)])   # WK-235
	p.color_ramp = grad
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = m
	p.add_to_group("pu_field")
	p.z_index = 11
	arena.add_child(p)
	_telegraph = p
	_telegraph_t = Tuning.pu_spawn_telegraph

func _spawn_bubble() -> void:
	var pos: Vector2 = points[_pending_point]
	_last_point = _pending_point
	var wk263_rec: Dictionary = _wk263_live_rec(pos)   # WK-263 telemetry (before the cancel clears the beat)
	_cancel_telegraph()
	var id: String = PowerupSystem.roll_id(_last_id)   # anti-repeat (spec §4)
	_last_id = id
	var bubble = load(BUBBLE_PATH).new()
	bubble.id = id
	bubble.position = pos
	if not wk263_rec.is_empty():   # WK-263: the bubble keeps its record (life / off-frame seconds, end) and runs the retirement clock
		bubble.wk263_rec = wk263_rec   # WK-263
		bubble.wk263_end = _wk263_bubble_end   # WK-263
	arena.add_child(bubble)
	# next telegraph starts pu_spawn_interval after THIS bubble went live (spec §4)
	_timer = Tuning.pu_spawn_interval

func _cancel_telegraph() -> void:
	if not _wk263_beat.is_empty() and not bool(_wk263_beat.get("live", false)):   # WK-263: a telegraph that never went live
		_wk263_beat["cancel"] = true   # WK-263
	_wk263_beat = {}   # WK-263
	if _telegraph != null and is_instance_valid(_telegraph):
		_telegraph.queue_free()
	_telegraph = null
	_pending_point = -1

## Random spawner point, excluding the most recently used one (unless there's only one).
## WK-169c: with a golden claim live, claimed points are excluded; -2 = every point is claimed (the caller waits).
## WK-263: switch ON -> the E1-E4 in-view pick (-3 = hold). OFF -> _pick_today, HEAD's pick byte for byte.
func _pick_point() -> int:
	if Tuning.wk263_inview_on:   # WK-263
		return _wk263_pick()   # WK-263
	return _pick_today()   # WK-263 (HEAD's body, moved verbatim)

func _pick_today() -> int:   # WK-263: HEAD's _pick_point body, unchanged
	if points.is_empty():
		return -1
	if _claim_pos != Vector2.INF:   # WK-169c: only when a claim is live (no claim = the exact pre-169c pick below)
		var free: Array = []   # WK-169c
		for i in range(points.size()):   # WK-169c
			if not _claimed(points[i]):   # WK-169c
				free.append(i)   # WK-169c
		if free.is_empty():   # WK-169c
			return -2   # WK-169c
		if free.size() > 1:   # WK-169c: never the same point back-to-back (as below)
			free.erase(_last_point)   # WK-169c
		return int(free[randi() % free.size()])   # WK-169c
	if points.size() == 1:
		return 0
	var idx := randi() % points.size()
	while idx == _last_point:
		idx = randi() % points.size()
	return idx

## WK-169c §2.8 (b): the golden drop claims `pos` at its telegraph start. Regular bubbles within `r` upgrade-pop (gold burst, no
## grant), a regular telegraph pending within `r` is cancelled and the director re-arms after CAP_RETRY. Returns the pops.
func claim_point(pos: Vector2, r: float) -> int:   # WK-169c
	_claim_pos = pos   # WK-169c
	_claim_r = r   # WK-169c
	var n := 0   # WK-169c
	for b in get_tree().get_nodes_in_group("pu_bubble"):   # WK-169c
		if is_instance_valid(b) and not b.is_queued_for_deletion() and (b as Node2D).global_position.distance_to(pos) <= r:   # WK-169c
			if b.has_method("upgrade_pop"):   # WK-169c
				b.upgrade_pop()   # WK-169c
				n += 1   # WK-169c
	wk169c_claim_pops += n   # WK-169c
	if _telegraph != null and _pending_point >= 0 and _pending_point < points.size() and _claimed(points[_pending_point]):   # WK-169c
		_cancel_telegraph()   # WK-169c
		_timer = CAP_RETRY   # WK-169c: re-arm shortly and pick again (the claimed point is excluded)
		wk169c_claim_cancels += 1   # WK-169c
	return n   # WK-169c

## WK-169c: the golden telegraph / bubble left its point (collected, popped, cancelled, showdown over).
func release_claim() -> void:   # WK-169c
	_claim_pos = Vector2.INF   # WK-169c
	_claim_r = 0.0   # WK-169c

func _claimed(p: Vector2) -> bool:   # WK-169c
	return _claim_pos != Vector2.INF and p.distance_to(_claim_pos) <= _claim_r   # WK-169c

# ------------------------------------------------------------------ WK-263 in-view pick + telemetry

## WK-263: the camera's visible world rect (what the player sees). The ONE shared helper: ShowdownDirector._view_rect and
## PowerupBubble's retirement clock read the frame through it (viewport size / zoom around the screen centre).
static func view_rect_of(cam: Camera2D, vp: Vector2) -> Rect2:   # WK-263
	var z: float = maxf(cam.zoom.x, 0.01)   # WK-263
	var half: Vector2 = vp / (2.0 * z)   # WK-263
	return Rect2(cam.get_screen_center_position() - half, half * 2.0)   # WK-263

## WK-263 E4: does world point `p`, seen through view rect `vr`, sit inside a HUD corner card zone (1080p reference, scaled by the
## viewport: x < card_zone_w or x > 1920 - w, AND y < card_zone_h or y > 1080 - h)?
static func in_card_zone(p: Vector2, vr: Rect2) -> bool:   # WK-263
	if vr.size.x <= 0.0 or vr.size.y <= 0.0:   # WK-263
		return false   # WK-263
	var x: float = (p.x - vr.position.x) / vr.size.x * 1920.0   # WK-263
	var y: float = (p.y - vr.position.y) / vr.size.y * 1080.0   # WK-263
	var w: float = Tuning.wk263_card_zone_w_px   # WK-263
	var h: float = Tuning.wk263_card_zone_h_px   # WK-263
	return (x < w or x > 1920.0 - w) and (y < h or y > 1080.0 - h)   # WK-263

## WK-263: the live camera's frame as {ok, rect, z}; ok false = no camera / zero-size view (spec §4.1).
func _wk263_view() -> Dictionary:   # WK-263
	var cam = arena.get("_camera") if arena != null else null   # WK-263: runner._camera, as ShowdownDirector._view_rect
	if cam == null or not is_instance_valid(cam) or not (cam is Camera2D):   # WK-263
		return {"ok": false, "rect": Rect2(), "z": 1.0}   # WK-263
	var vp: Vector2 = get_viewport().get_visible_rect().size   # WK-263
	var vr: Rect2 = view_rect_of(cam as Camera2D, vp)   # WK-263
	if vr.size.x <= 0.0 or vr.size.y <= 0.0:   # WK-263
		return {"ok": false, "rect": Rect2(), "z": 1.0}   # WK-263
	return {"ok": true, "rect": vr, "z": maxf((cam as Camera2D).zoom.x, 0.01)}   # WK-263

## WK-263: per-spawner E1-E4 flags right now (+ last / new). Read-only (no RNG): the OFF arm logs it too.
func _wk263_eval() -> Dictionary:   # WK-263
	var v: Dictionary = _wk263_view()   # WK-263
	var ok: bool = v["ok"]   # WK-263
	var vr: Rect2 = v["rect"]   # WK-263
	var z: float = v["z"]   # WK-263
	var inset: Rect2 = vr.grow(-Tuning.wk263_view_inset_px / z) if ok else Rect2()   # WK-263: E3, exactly as ShowdownDirector.fair_point
	var live: Array = []   # WK-263: live regular bubbles' positions (E2)
	for b in get_tree().get_nodes_in_group("pu_bubble"):   # WK-263
		if is_instance_valid(b) and not b.is_queued_for_deletion():   # WK-263
			live.append((b as Node2D).global_position)   # WK-263
	var sp: Array = []   # WK-263
	for i in range(points.size()):   # WK-263
		var p: Vector2 = points[i]   # WK-263
		var occ := false   # WK-263
		for q in live:   # WK-263
			if p.distance_to(q) < Tuning.wk263_occupied_px:   # WK-263
				occ = true   # WK-263
				break   # WK-263
		var inv: bool = ok and inset.size.x > 0.0 and inset.size.y > 0.0 and inset.has_point(p)   # WK-263
		sp.append({"i": i, "x": roundi(p.x), "y": roundi(p.y), "inview": inv, "card": ok and in_card_zone(p, vr), "occupied": occ,   # WK-263
			"claimed": _claimed(p), "last": i == _last_point, "new": _wk263_is_new(p)})   # WK-263
	return {"ok": ok, "rect": vr, "z": z, "sp": sp}   # WK-263

func _wk263_is_new(p: Vector2) -> bool:   # WK-263: one of this level's "wk263_only" spawners (identified by coordinates)
	for q in wk263_new_points:   # WK-263
		if p.distance_to(q) < 1.0:   # WK-263
			return true   # WK-263
	return false   # WK-263

## WK-263 v2 (spec § v2 V3, switch ON): uniform over the E1-E4 survivors, the last point INCLUDED (E5 + its 3 s relax deleted);
## -2 = every spawner claimed (WK-169c wait, unchanged); -3 = hold (no visible, card-clear, unclaimed, empty spot).
func _wk263_pick() -> int:   # WK-263
	if points.is_empty():   # WK-263
		return -1   # WK-263
	_wk263_ev = _wk263_eval()   # WK-263
	if not bool(_wk263_ev["ok"]):   # WK-263 §4.1: no camera / zero-size view -> today's rule exactly (E1 + not-last), logged "noview"
		_wk263_kind = "noview"   # WK-263
		return _pick_today()   # WK-263
	var e14: Array = []   # WK-263: E1-E4 survivors
	var any_free := false   # WK-263
	for row in _wk263_ev["sp"]:   # WK-263
		if bool(row["claimed"]):   # WK-263: E1
			continue   # WK-263
		any_free = true   # WK-263
		if not bool(row["occupied"]) and bool(row["inview"]) and not bool(row["card"]):   # WK-263: E2, E3, E4
			e14.append(int(row["i"]))   # WK-263
	if not any_free:   # WK-263 §4.4: every spawner claimed -> the WK-169c wait, unchanged
		return -2   # WK-263
	_wk263_kind = "inview"   # WK-263
	if e14.is_empty():   # WK-263 v2: nowhere visible to spawn -> hold (never an off-frame fallback)
		return -3   # WK-263
	return int(e14[randi() % e14.size()])   # WK-263 v2: uniform, repeats of the last point allowed (E2 stops stacking)

## WK-263: seconds the current beat has been held (0 = not holding).
func _wk263_held() -> float:   # WK-263
	return _wk263_clock - _wk263_hold_since if _wk263_hold_since >= 0.0 else 0.0   # WK-263

## WK-263: a -3 hold re-check (the first of a beat opens the hold).
func _wk263_hold_check() -> void:   # WK-263
	var r: Dictionary = _wk263_rec()   # WK-263
	r["hold_checks"] = int(r["hold_checks"]) + 1   # WK-263
	if _wk263_hold_since < 0.0:   # WK-263
		_wk263_hold_since = _wk263_clock   # WK-263
		r["holds"] = int(r["holds"]) + 1   # WK-263
		wk263_event.emit("pu_hold", {"t": snappedf(_wk263_clock, 0.001)})   # WK-263

## WK-263: close the open hold (if any) into the totals; returns its seconds.
func _wk263_hold_close() -> float:   # WK-263
	var held: float = _wk263_held()   # WK-263
	if _wk263_hold_since >= 0.0:   # WK-263
		var r: Dictionary = _wk263_rec()   # WK-263
		r["hold_s"] = float(r["hold_s"]) + held   # WK-263
		r["hold_max_s"] = maxf(float(r["hold_max_s"]), held)   # WK-263
		_wk263_hold_since = -1.0   # WK-263
	return held   # WK-263

## WK-263: a hold that ended without a pick (sudden death, stage end, a new level) is still a logged beat ("hold end").
func _wk263_hold_end(why: String) -> void:   # WK-263
	if _wk263_hold_since < 0.0:   # WK-263
		return   # WK-263
	var held: float = _wk263_hold_close()   # WK-263
	(_wk263_rec()["beats"] as Array).append({"t": snappedf(_wk263_clock, 0.001), "pick": -1, "kind": "hold_end", "why": why,   # WK-263
		"held_s": snappedf(held, 0.001)})   # WK-263

func _wk263_rec() -> Dictionary:   # WK-263: this stage's record (lazily opened)
	if _wk263.is_empty():   # WK-263
		var np: Array = []   # WK-263
		for q in wk263_new_points:   # WK-263
			np.append([roundi((q as Vector2).x), roundi((q as Vector2).y)])   # WK-263
		_wk263 = {"on": Tuning.wk263_inview_on, "far_in_off": Tuning.wk263_far_in_off,   # WK-263
			"arena": str(arena.get("level_name")) if arena != null else "", "n": _wk263_n(), "n_points": points.size(), "new_points": np,   # WK-263
			"beats": [], "bubbles": [], "picks": 0, "holds": 0, "hold_checks": 0, "hold_s": 0.0, "hold_max_s": 0.0,   # WK-263
			"noview": 0, "stacked": 0, "cap_off_s": 0.0, "combat_s": 0.0}   # WK-263
	return _wk263   # WK-263

func _wk263_n() -> int:   # WK-263: seats in the match (N)
	var pl = arena.get("players") if arena != null else null   # WK-263
	return (pl as Array).size() if pl is Array else 0   # WK-263

## WK-263: living goats as [[idx, pos], ...] (in bounds or recovering off-screen; ghosts are not players).
func _wk263_goats() -> Array:   # WK-263
	var out: Array = []   # WK-263
	var pl = arena.get("players") if arena != null else null   # WK-263
	if not (pl is Array):   # WK-263
		return out   # WK-263
	for i in range((pl as Array).size()):   # WK-263
		var p = pl[i]   # WK-263
		if is_instance_valid(p) and not p.is_dead():   # WK-263
			out.append([i, (p as Node2D).global_position])   # WK-263
	return out   # WK-263

## WK-263 §8: [d1, d2] = the two nearest living goats' distances to p ([] with fewer than 2 living goats).
func _wk263_d12(p: Vector2, gs: Array) -> Array:   # WK-263
	if gs.size() < 2:   # WK-263
		return []   # WK-263
	var ds: Array = []   # WK-263
	for g in gs:   # WK-263
		ds.append(p.distance_to(g[1]))   # WK-263
	ds.sort()   # WK-263
	return [float(ds[0]), float(ds[1])]   # WK-263

## WK-263 §8 "decided" (WK-226 §3.1 race model over the nearest two living goats): d2 > max(d1, 800) + 300.
func _wk263_decided(d12: Array) -> bool:   # WK-263
	return float(d12[1]) > maxf(float(d12[0]), Tuning.wk263_dec_reach_px) + Tuning.wk263_dec_margin_px   # WK-263

## WK-263: mean decided indicator over the spawner indices `idx` (null: empty set or fewer than 2 living goats).
func _wk263_mean_dec(idx: Array, gs: Array) -> Variant:   # WK-263
	if idx.is_empty() or gs.size() < 2:   # WK-263
		return null   # WK-263
	var n := 0   # WK-263
	for i in idx:   # WK-263
		if _wk263_decided(_wk263_d12(points[int(i)], gs)):   # WK-263
			n += 1   # WK-263
	return snappedf(float(n) / float(idx.size()), 0.0001)   # WK-263

## WK-263 §8: the beat record at telegraph start (both arms). The paired expectations: e_today_dec over HEAD's candidate set (all
## minus claimed minus last, without this level's WK-263 points), e_rule_dec over the E1-E4 set (v2: the last point included, both
## arms), e_today_off = the share of HEAD's set failing E3 or E4.
func _wk263_on_pick(idx: int) -> void:   # WK-263
	var on: bool = Tuning.wk263_inview_on   # WK-263
	var ev: Dictionary = _wk263_ev if on and not _wk263_ev.is_empty() else _wk263_eval()   # WK-263
	_wk263_ev = {}   # WK-263
	var kind: String = _wk263_kind if on else "today"   # WK-263
	_wk263_kind = ""   # WK-263
	var held: float = _wk263_hold_close()   # WK-263
	var r: Dictionary = _wk263_rec()   # WK-263
	r["picks"] = int(r["picks"]) + 1   # WK-263
	if kind == "noview":   # WK-263
		r["noview"] = int(r["noview"]) + 1   # WK-263
	var ok: bool = ev["ok"]   # WK-263
	var vr: Rect2 = ev["rect"]   # WK-263
	var sp: Array = ev["sp"]   # WK-263
	var gs: Array = _wk263_goats()   # WK-263
	var today: Array = []   # WK-263: HEAD's candidate set
	var rule: Array = []   # WK-263: the E1-E4 set (ON: what the pick drew from; OFF: the v2 set it would have drawn from)
	var n_off := 0   # WK-263
	for row in sp:   # WK-263
		var i: int = int(row["i"])   # WK-263
		if bool(row["claimed"]):   # WK-263
			continue   # WK-263
		if not bool(row["new"]):   # WK-263
			today.append(i)   # WK-263
		if not bool(row["occupied"]) and bool(row["inview"]) and not bool(row["card"]):   # WK-263
			rule.append(i)   # WK-263
	if today.size() > 1:   # WK-263
		today.erase(_last_point)   # WK-263
	for i in today:   # WK-263
		var row: Dictionary = sp[int(i)]   # WK-263
		if not bool(row["inview"]) or bool(row["card"]):   # WK-263
			n_off += 1   # WK-263
	var pos: Vector2 = points[idx]   # WK-263
	var d12: Array = _wk263_d12(pos, gs)   # WK-263
	var goats: Array = []   # WK-263
	var gi: Array = []   # WK-263
	var tel_d := {}   # WK-263: living goat idx -> its distance to the point at t_tel (F3: the collector's)
	for g in gs:   # WK-263
		var gp: Vector2 = g[1]   # WK-263
		goats.append([roundi(gp.x), roundi(gp.y)])   # WK-263
		gi.append(int(g[0]))   # WK-263
		tel_d[str(g[0])] = snappedf(gp.distance_to(pos), 0.1)   # WK-263
	var pr: Dictionary = sp[idx]   # WK-263
	var beat := {"t": snappedf(_wk263_clock, 0.001), "rc": snappedf(float(arena.get("round_clock")), 0.001) if arena != null else 0.0,   # WK-263
		"arena": str(r["arena"]), "n": _wk263_n(), "alive": gs.size(), "goats": goats, "gi": gi,   # WK-263
		"view": [roundi(vr.position.x), roundi(vr.position.y), roundi(vr.size.x), roundi(vr.size.y)] if ok else null,   # WK-263
		"zoom": snappedf(float(ev["z"]), 0.0001) if ok else null, "sp": sp, "pick": idx, "kind": kind, "held_s": snappedf(held, 0.001),   # WK-263
		"p_inview": bool(pr["inview"]), "p_card": bool(pr["card"]), "p_new": bool(pr["new"]),   # WK-263: P1a reads these
		"d1": snappedf(float(d12[0]), 0.1) if not d12.is_empty() else null, "d2": snappedf(float(d12[1]), 0.1) if not d12.is_empty() else null,   # WK-263
		"dec_pick": (1 if _wk263_decided(d12) else 0) if not d12.is_empty() else null,   # WK-263
		"e_today_dec": _wk263_mean_dec(today, gs), "e_rule_dec": _wk263_mean_dec(rule, gs) if kind != "noview" else null,   # WK-263
		"e_today_off": snappedf(float(n_off) / float(today.size()), 0.0001) if ok and not today.is_empty() else null,   # WK-263
		"n_today": today.size(), "n_rule": rule.size() if kind != "noview" else null, "seen_tel_s": 0.0, "tel_d": tel_d}   # WK-263
	(r["beats"] as Array).append(beat)   # WK-263
	_wk263_beat = beat   # WK-263
	wk263_event.emit("pu_tel", {"i": idx, "x": roundi(pos.x), "y": roundi(pos.y), "kind": kind, "inview": beat["p_inview"],   # WK-263
		"card": beat["p_card"], "held_s": beat["held_s"]})   # WK-263

## WK-263: the bubble record as the telegraph goes live ({} if no beat was logged). Counts a stacked spawn (OFF measured, ON 0).
func _wk263_live_rec(pos: Vector2) -> Dictionary:   # WK-263
	var beat: Dictionary = _wk263_beat   # WK-263
	if beat.is_empty():   # WK-263
		return {}   # WK-263
	beat["live"] = true   # WK-263
	var r: Dictionary = _wk263_rec()   # WK-263
	var stacked := false   # WK-263
	for b in get_tree().get_nodes_in_group("pu_bubble"):   # WK-263
		if is_instance_valid(b) and not b.is_queued_for_deletion() and pos.distance_to((b as Node2D).global_position) < Tuning.wk263_occupied_px:   # WK-263
			stacked = true   # WK-263
			break   # WK-263
	if stacked:   # WK-263
		r["stacked"] = int(r["stacked"]) + 1   # WK-263
	var v: Dictionary = _wk263_view()   # WK-263
	var on_live: Variant = (v["rect"] as Rect2).grow(PowerupBubble.RADIUS).has_point(pos) if bool(v["ok"]) else null   # WK-263
	var rec := {"i": int(beat["pick"]), "x": roundi(pos.x), "y": roundi(pos.y), "kind": beat["kind"], "t_tel": beat["t"],   # WK-263
		"t_live": snappedf(_wk263_clock, 0.001), "seen_tel_s": snappedf(float(beat["seen_tel_s"]), 0.001), "onscreen_live": on_live,   # WK-263
		"life_s": 0.0, "offframe_s": 0.0, "dead_s": 0.0, "coll_off": false, "end": "", "collector": -1, "coll_d_tel": null, "tel_d": beat["tel_d"], "stacked": stacked,   # WK-263
		"new": beat["p_new"]}   # WK-263
	(r["bubbles"] as Array).append(rec)   # WK-263
	wk263_event.emit("pu_live", {"i": rec["i"], "x": rec["x"], "y": rec["y"], "onscreen": on_live, "seen_tel_s": rec["seen_tel_s"]})   # WK-263
	return rec   # WK-263

## WK-263: PowerupBubble callback - how a regular bubble ended (collected / retired_offframe / sd_pop / claim_pop / round_end).
func _wk263_bubble_end(b, end: String, who) -> void:   # WK-263
	if b == null or not is_instance_valid(b):   # WK-263
		return   # WK-263
	var rec: Dictionary = b.wk263_rec   # WK-263
	if rec.is_empty() or str(rec.get("end", "")) != "":   # WK-263
		return   # WK-263
	rec["end"] = end   # WK-263
	rec["t_end"] = snappedf(_wk263_clock, 0.001)   # WK-263
	if who != null and is_instance_valid(who) and arena != null:   # WK-263
		var ci: int = (arena.get("players") as Array).find(who)   # WK-263
		rec["collector"] = ci   # WK-263
		var td: Dictionary = rec.get("tel_d", {})   # WK-263
		if td.has(str(ci)):   # WK-263
			rec["coll_d_tel"] = td[str(ci)]   # WK-263
	wk263_event.emit("pu_end", {"i": rec["i"], "end": end, "life_s": snappedf(float(rec["life_s"]), 0.001),   # WK-263
		"offframe_s": snappedf(float(rec["offframe_s"]), 0.001), "dead_s": snappedf(float(rec.get("dead_s", 0.0)), 0.001),   # WK-263 v2
		"coll_off": rec.get("coll_off", false), "collector": rec["collector"]})   # WK-263 v2

## WK-263 per COMBAT tick (both arms, read-only): the clock, seen telegraph seconds (inside the view inset wk263_seen_inset_px and
## outside E4), seconds at cap with >= 1 fully off-frame regular bubble.
func _wk263_tick(delta: float) -> void:   # WK-263
	_wk263_clock += delta   # WK-263
	var r: Dictionary = _wk263_rec()   # WK-263
	r["combat_s"] = float(r["combat_s"]) + delta   # WK-263
	if _telegraph != null and not _wk263_beat.is_empty() and _pending_point >= 0 and _pending_point < points.size():   # WK-263
		var v: Dictionary = _wk263_view()   # WK-263
		if bool(v["ok"]):   # WK-263
			var p: Vector2 = points[_pending_point]   # WK-263
			var vr: Rect2 = v["rect"]   # WK-263
			if vr.grow(-Tuning.wk263_seen_inset_px / float(v["z"])).has_point(p) and not in_card_zone(p, vr):   # WK-263
				_wk263_beat["seen_tel_s"] = float(_wk263_beat["seen_tel_s"]) + delta   # WK-263
	var n := 0   # WK-263
	var off := false   # WK-263
	for b in get_tree().get_nodes_in_group("pu_bubble"):   # WK-263
		if is_instance_valid(b) and not b.is_queued_for_deletion():   # WK-263
			n += 1   # WK-263
			if bool(b.get("wk263_off")):   # WK-263
				off = true   # WK-263
	if n >= Tuning.pu_max_on_field and off:   # WK-263
		r["cap_off_s"] = float(r["cap_off_s"]) + delta   # WK-263

## WK-263: PartyMatch calls this as a stage record is finalized -> stats["wk263"] (a deep copy; open holds / bubbles closed).
func wk263_finalize(stats: Dictionary) -> void:   # WK-263
	_wk263_hold_end("stage_end")   # WK-263
	var r: Dictionary = _wk263_rec()   # WK-263
	if not _wk263_beat.is_empty() and not bool(_wk263_beat.get("live", false)):   # WK-263: a telegraph cut by the stage end
		_wk263_beat["cancel"] = true   # WK-263
	for rec in r["bubbles"]:   # WK-263
		if str(rec["end"]) == "":   # WK-263: still live at the stage end (the field sweep frees it next)
			rec["end"] = "round_end"   # WK-263
			rec["t_end"] = snappedf(_wk263_clock, 0.001)   # WK-263
	var cp: Dictionary = r.duplicate(true)   # WK-263
	stats["wk263"] = cp   # WK-263
	_wk263_done.append(cp)   # WK-263
	_wk263 = {}   # WK-263

## WK-263 QA: this stage's record so far (MatchRecorder: the in-flight stage's round_stats.wk263).
func wk263_stage() -> Dictionary:   # WK-263
	return _wk263.duplicate(true)   # WK-263

## WK-263 QA (gbplay eval / MatchRecorder): totals for this stage and the whole match so far + the live state.
##   python tools/gbplay.py --port P eval "return get_tree().current_scene._pu_director.wk263_qa()"
func wk263_qa() -> Dictionary:   # WK-263
	var cur: Dictionary = _wk263.duplicate(true)   # WK-263
	var all: Array = _wk263_done.duplicate()   # WK-263
	if not cur.is_empty():   # WK-263
		all.append(cur)   # WK-263
	var live: Array = []   # WK-263
	for b in get_tree().get_nodes_in_group("pu_bubble"):   # WK-263
		if is_instance_valid(b) and not b.is_queued_for_deletion():   # WK-263
			var rr: Dictionary = b.get("wk263_rec") if b.get("wk263_rec") != null else {}   # WK-263
			live.append({"x": roundi((b as Node2D).global_position.x), "y": roundi((b as Node2D).global_position.y), "off": bool(b.get("wk263_off")),   # WK-263
				"clk": snappedf(float(b.get("_wk263_clk")), 0.001), "life_s": snappedf(float(rr.get("life_s", 0.0)), 0.001),   # WK-263
				"offframe_s": snappedf(float(rr.get("offframe_s", 0.0)), 0.001), "dead_s": snappedf(float(rr.get("dead_s", 0.0)), 0.001)})   # WK-263
	var bt: Array = cur.get("beats", [])   # WK-263
	var v: Dictionary = _wk263_view()   # WK-263
	var vr: Rect2 = v["rect"]   # WK-263
	return {"on": Tuning.wk263_inview_on, "far_in_off": Tuning.wk263_far_in_off, "clock": snappedf(_wk263_clock, 0.001),   # WK-263
		"telegraph": _pending_point if _telegraph != null else -1, "held_now_s": snappedf(_wk263_held(), 0.001), "timer": snappedf(_timer, 0.001),   # WK-263
		"view": [roundi(vr.position.x), roundi(vr.position.y), roundi(vr.size.x), roundi(vr.size.y)], "zoom": snappedf(float(v["z"]), 0.0001),   # WK-263
		"points": points.map(func(q: Vector2) -> Array: return [roundi(q.x), roundi(q.y)]), "new_points": wk263_new_points.size(),   # WK-263
		"stage": _wk263_summary([cur] if not cur.is_empty() else []), "run": _wk263_summary(all), "live": live,   # WK-263
		"last_beats": bt.slice(maxi(0, bt.size() - 6))}   # WK-263

## WK-263: roll-up of stage records (holds, picks with the paired race values, stacked, seen / unseen telegraphs, bubble
## on-screen / off-frame / dead seconds, off-frame grabs, ends, same-spot repeats).
func _wk263_summary(recs: Array) -> Dictionary:   # WK-263
	var s := {"stages": recs.size(), "picks": 0, "holds": 0, "hold_checks": 0, "hold_s": 0.0, "hold_max_s": 0.0, "noview": 0,   # WK-263
		"stacked": 0, "cap_off_s": 0.0, "combat_s": 0.0, "tel_cancel": 0, "p1a_fail": 0, "bubbles": 0, "tel_seen": 0, "tel_unseen": 0,   # WK-263
		"live_s": 0.0, "onscreen_s": 0.0, "offframe_s": 0.0, "dead_s": 0.0, "coll_off": 0, "repeats": 0, "held_3s": 0, "ends": {}, "dec_pick": 0, "dec_n": 0, "e_today_dec": 0.0, "e_rule_dec": 0.0,   # WK-263
		"paired_n": 0, "e_today_off": 0.0, "off_n": 0}   # WK-263
	for r in recs:   # WK-263
		for k in ["picks", "holds", "hold_checks", "noview", "stacked"]:   # WK-263
			s[k] = int(s[k]) + int(r.get(k, 0))   # WK-263
		for k in ["hold_s", "cap_off_s", "combat_s"]:   # WK-263
			s[k] = float(s[k]) + float(r.get(k, 0.0))   # WK-263
		s["hold_max_s"] = maxf(float(s["hold_max_s"]), float(r.get("hold_max_s", 0.0)))   # WK-263
		for bt in r.get("beats", []):   # WK-263
			if float(bt.get("held_s", 0.0)) >= 3.0:   # WK-263 v2 S2: a beat held >= 3 s (a pick, or a hold cut by SD / stage end)
				s["held_3s"] = int(s["held_3s"]) + 1   # WK-263 v2
			if int(bt.get("pick", -1)) < 0:   # WK-263
				continue   # WK-263
			if bool(bt.get("cancel", false)):   # WK-263
				s["tel_cancel"] = int(s["tel_cancel"]) + 1   # WK-263
			for row in bt.get("sp", []):   # WK-263 v2 R10: a pick of the last point used (same-spot repeat)
				if int(row.get("i", -9)) == int(bt["pick"]) and bool(row.get("last", false)):   # WK-263 v2
					s["repeats"] = int(s["repeats"]) + 1   # WK-263 v2
			if str(bt.get("kind", "")) != "noview" and (not bool(bt.get("p_inview", true)) or bool(bt.get("p_card", false))):   # WK-263
				s["p1a_fail"] = int(s["p1a_fail"]) + 1   # WK-263: a pick failing E3 / E4 at telegraph start (ON must be 0; OFF = today's off-frame picks)
			if bt.get("dec_pick") != null:   # WK-263
				s["dec_pick"] = int(s["dec_pick"]) + int(bt["dec_pick"])   # WK-263
				s["dec_n"] = int(s["dec_n"]) + 1   # WK-263
			if bt.get("e_today_dec") != null and bt.get("e_rule_dec") != null:   # WK-263
				s["e_today_dec"] = float(s["e_today_dec"]) + float(bt["e_today_dec"])   # WK-263
				s["e_rule_dec"] = float(s["e_rule_dec"]) + float(bt["e_rule_dec"])   # WK-263
				s["paired_n"] = int(s["paired_n"]) + 1   # WK-263
			if bt.get("e_today_off") != null:   # WK-263
				s["e_today_off"] = float(s["e_today_off"]) + float(bt["e_today_off"])   # WK-263
				s["off_n"] = int(s["off_n"]) + 1   # WK-263
		for b in r.get("bubbles", []):   # WK-263
			s["bubbles"] = int(s["bubbles"]) + 1   # WK-263
			if float(b.get("seen_tel_s", 0.0)) >= 0.5:   # WK-263 (P1b)
				s["tel_seen"] = int(s["tel_seen"]) + 1   # WK-263
			else:   # WK-263
				s["tel_unseen"] = int(s["tel_unseen"]) + 1   # WK-263
			s["live_s"] = float(s["live_s"]) + float(b.get("life_s", 0.0))   # WK-263
			s["offframe_s"] = float(s["offframe_s"]) + float(b.get("offframe_s", 0.0))   # WK-263
			s["dead_s"] = float(s["dead_s"]) + float(b.get("dead_s", 0.0))   # WK-263 v2 P2b
			if bool(b.get("coll_off", false)):   # WK-263 v2 R9
				s["coll_off"] = int(s["coll_off"]) + 1   # WK-263 v2
			s["onscreen_s"] = float(s["onscreen_s"]) + float(b.get("life_s", 0.0)) - float(b.get("offframe_s", 0.0))   # WK-263
			var e: String = str(b.get("end", ""))   # WK-263
			var ends: Dictionary = s["ends"]   # WK-263
			ends[e if e != "" else "live"] = int(ends.get(e if e != "" else "live", 0)) + 1   # WK-263
	if int(s["paired_n"]) > 0:   # WK-263: means
		s["e_today_dec"] = snappedf(float(s["e_today_dec"]) / float(s["paired_n"]), 0.0001)   # WK-263
		s["e_rule_dec"] = snappedf(float(s["e_rule_dec"]) / float(s["paired_n"]), 0.0001)   # WK-263
	if int(s["off_n"]) > 0:   # WK-263
		s["e_today_off"] = snappedf(float(s["e_today_off"]) / float(s["off_n"]), 0.0001)   # WK-263
	for k in ["hold_s", "hold_max_s", "cap_off_s", "combat_s", "live_s", "onscreen_s", "offframe_s", "dead_s"]:   # WK-263
		s[k] = snappedf(float(s[k]), 0.001)   # WK-263
	return s   # WK-263
