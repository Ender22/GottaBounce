extends CanvasLayer
## WK-53b + WK-26 living-goat cues. Presentation only (INV-12): subscribes to EventBus / polls the runner read-only,
## never feeds back into the sim. PartyMatch adds one per match on CanvasLayer 2 (with the ghost words: above the pips
## (1) / chevrons (0), below the KO blast (5) and the HUD (10)).
##
##  * WK-53b TAUNT. EventBus.living_taunt(player) (Player: intent.taunt edge, pad Y / keyboard J) -> the per-player rate
##    limit the ghosts use (Tuning.ghost_bleat_min_interval, <= ghost_bleat_max_per_s in any second) -> a "BAAA!"
##    WordBurst in the goat's colour at Tuning.living_word_alpha (it keeps clear of the other living goats and every
##    identity pip, and never prints on the HUD centre banner) -> EventBus.bleated(idx, false), which AudioManager
##    turns into the hero's bleat. This node is the living-bleat EMITTER (the EventBus.bleated contract: the emitter
##    draws the word). Bots never set intent.taunt, so they stay silent.
##  * WK-26 TARGET "!". While a goat holds super AIM (live combat only), the FIRST opponent along its aim ray, within
##    Tuning.super_aim_target_corridor px of the ray and <= Tuning.super_aim_target_range px ahead, gets a "!" bubble in
##    the AIMER's colour beside its head (on the side facing the aimer). Re-evaluated every rendered frame from
##    get_super_aim_dir(), so it follows the aim the moment the ray crosses a goat. Teammates (sports) never get one.
##    Off-screen targets get none (the edge chevron is the cue); a bubble that would touch the centre banner hides.
##    WK-204 (CD7-04): ONE "!" per TARGETED goat, not per aimer: 2+ aimers on one goat share it (aimer-colour pips on its
##    rim), it is 0.8 x the WK-26 size with a cream sticker rim and sits above the head / tag (else beside, else below), never on a
##    goat or a tag; it prefers slots clear of hazard_body movers (soft cost, never a reason to drop below the goat).
##  * WK-20e TRUCE PADLOCK. EventBus.super_lock_pressed(player) (Player: a fresh super press dropped by the Brawl spawn truce /
##    R4 re-arm gate) -> a SuperLockBadge (gate padlock) beside that goat's head, re-popped on every dropped press. It stays
##    while the button is held (+ Tuning.super_lock_badge_hold after a tap) and disappears the frame the lock ends.
##    WK-154: a SPAWN-TRUCE lock (timed: the blink) wears the kickoff gate's draining ring over the goat's remaining spawn
##    protection and, with Tuning.super_lock_ring_hold, stays from the first dropped press until the ring empties, then plays
##    the open-padlock beat (badge "opens" instead of vanishing). The untimed R4 re-arm gate keeps the WK-20e behaviour.

const WORD_SCENE := preload("res://scenes/ui/WordBurst.tscn")
const BANG_SCENE := preload("res://scenes/ui/TargetBang.tscn")
const LOCK_SCENE := preload("res://scenes/ui/SuperLockBadge.tscn")   # WK-20e
const LIVE_STATES := ["COMBAT", "SUDDEN_DEATH"]

var _match                    # PartyMatch (read-only)
var _taunt_hist := {}         # player idx -> [ms of recent SHOWN taunts]
var _bangs := {}              # WK-204: TARGET player idx -> its TargetBang node (one "!" per marked goat)
var _aim_tgt := {}            # WK-204: aimer player idx -> the target idx it marks (hysteresis + target_log)
var _marker_qa: Array = []    # WK-204: this frame's "!" rows (marker_qa())
var _locks := {}              # WK-20e: player idx -> SuperLockBadge node
var _lock_hold := {}          # WK-20e: player idx -> s the badge may still stay after its last dropped press (tap hold; real-delta clock)
var _lock_timed := {}         # WK-154: player idx -> true while its badge shows a timed (spawn-truce) lock until the unlock

# QA (gbplay eval)
var taunts_seen := 0          # every living_taunt received
var taunts_shown := 0         # taunts that passed the rate limit (word drawn + bleated emitted)
var target_log: Array = []    # last 64 target changes: {ms, frame, aimer, target} (target -1 = cleared)
var lock_presses_seen := 0    # WK-20e: every super_lock_pressed received
var lock_log: Array = []      # WK-20e: last 32 badge events {ms, frame, idx, ev: "pop" / "hide"}

func setup(match_ref) -> void:
	_match = match_ref
	EventBus.living_taunt.connect(_on_living_taunt)
	EventBus.super_lock_pressed.connect(_on_super_lock_pressed)   # WK-20e

func _exit_tree() -> void:
	if EventBus.living_taunt.is_connected(_on_living_taunt):
		EventBus.living_taunt.disconnect(_on_living_taunt)
	if EventBus.super_lock_pressed.is_connected(_on_super_lock_pressed):   # WK-20e
		EventBus.super_lock_pressed.disconnect(_on_super_lock_pressed)

# ------------------------------------------------------------------ WK-53b taunt

func _on_living_taunt(player) -> void:
	taunts_seen += 1
	if _match == null or not is_instance_valid(player) or player.is_dead():
		return
	var idx: int = (_match.players as Array).find(player)
	if idx < 0:
		return
	var now: int = Time.get_ticks_msec()
	var hist: Array = (_taunt_hist.get(idx, []) as Array).filter(func(t) -> bool: return now - int(t) < 1000)
	if not hist.is_empty() and float(now - int(hist.back())) / 1000.0 < Tuning.ghost_bleat_min_interval:
		_taunt_hist[idx] = hist
		return
	if hist.size() >= Tuning.ghost_bleat_max_per_s:
		_taunt_hist[idx] = hist
		return
	hist.append(now)
	_taunt_hist[idx] = hist
	taunts_shown += 1
	var cam = _match.get("_camera")
	if cam != null and is_instance_valid(cam):
		var w = WORD_SCENE.instantiate()
		add_child(w)
		w.present(player, cam, _match.player_color(idx), Tuning.living_word_alpha, _word_avoid_rects.bind(player),
			_banner_rects)
		w.source_idx = idx
	EventBus.bleated.emit(idx, false)   # AudioManager: bleat_<hero> (its own rate limit is the same numbers)

## Keep-clear rects (canvas px) for a living "BAAA!": every OTHER living goat's body + every visible identity pip.
func _word_avoid_rects(bleater) -> Array:
	var out: Array = []
	var cam = _match.get("_camera") if _match != null else null
	if cam == null or not is_instance_valid(cam):
		return out
	for p in _match.players:
		if p == bleater or not is_instance_valid(p) or p.is_dead() or not p.is_visible_in_tree():
			continue
		var sp: Vector2 = _to_screen(p.global_position, cam)
		var h: float = _radius_of(p) * maxf(cam.zoom.x, 0.01) * 1.35 + 10.0
		out.append(Rect2(sp - Vector2(h, h), Vector2(h, h) * 2.0))
	var pips = _match.get("_pips")
	if pips != null and is_instance_valid(pips) and "_pips" in pips:
		for pip in pips._pips:
			if is_instance_valid(pip) and pip.visible and pip.has_method("tab_width") and pip.has_method("pip_height"):
				var hw: float = float(pip.tab_width()) * 0.5 + 4.0
				var ph: float = float(pip.pip_height())
				out.append(Rect2(pip.position.x - hw, pip.position.y - ph, hw * 2.0, ph * 2.0))
	return out

## The HUD centre banner as a HARD keep-out (the CD2-06 / WK-41 one-overlay rule ghost words follow).
func _banner_rects() -> Array:
	var pips = _match.get("_pips") if _match != null else null
	if pips == null or not is_instance_valid(pips) or not pips.has_method("_banner_rect"):
		return []
	var r: Rect2 = pips._banner_rect()
	return [r] if r.has_area() else []

# ------------------------------------------------------------------ WK-20e truce padlock

func _on_super_lock_pressed(player) -> void:
	lock_presses_seen += 1
	if _match == null or not is_instance_valid(player) or player.is_dead():
		return
	var idx: int = (_match.players as Array).find(player)
	if idx < 0:
		return
	_lock_hold[idx] = Tuning.super_lock_badge_hold
	_lock_timed[idx] = _truce_left(player) > 0.0   # WK-154
	var b = _locks.get(idx)
	if b == null or not is_instance_valid(b):
		b = LOCK_SCENE.instantiate()
		b.visible = false
		add_child(b)
		b.setup(idx)
		_locks[idx] = b
	b.pop()
	_log_lock(idx, "pop")

## QA: player idx -> true for every padlock on screen right now.
func lock_state() -> Dictionary:
	var out := {}
	for i in _locks:
		var b = _locks[i]
		if is_instance_valid(b) and b.visible:
			out[i] = true
	return out

## Per frame: a badge shows while its goat is still locked AND (the press is held OR the tap hold runs). Beside the head on
## the side AWAY from the aim (the greyed arrow points along the aim), flipped if it would leave the screen.
func _update_locks(live: bool, cam, players: Array, vp: Vector2, rdelta: float) -> void:
	for i in _locks.keys():
		var b = _locks[i]
		if b == null or not is_instance_valid(b):
			_locks.erase(i)
			continue
		var p = players[i] if int(i) < players.size() else null
		var hold: float = float(_lock_hold.get(i, 0.0))
		_lock_hold[i] = maxf(0.0, hold - rdelta)
		var alive: bool = live and p != null and is_instance_valid(p) and not p.is_dead() and p.is_visible_in_tree()
		var timed: bool = bool(_lock_timed.get(i, false))   # WK-154
		var tleft: float = _truce_left(p) if alive else 0.0   # WK-154
		var locked: bool = alive and p.super_arm_locked()
		var on: bool = locked and (p.is_super_held() or hold > 0.0 or (timed and Tuning.super_lock_ring_hold and tleft > 0.0))
		# WK-154: a timed badge on screen whose lock just lifted plays the open beat instead of vanishing
		var opening: bool = alive and b.visible and (b.opening or (timed and not locked and Tuning.super_lock_open_time > 0.0))
		if opening and not b.opening:
			b.start_open()
			_log_lock(int(i), "open")
		if opening and b.open_done():
			opening = false
		if not on and not opening:
			if b.visible:
				b.visible = false
				_log_lock(int(i), "hide")
			_lock_timed[i] = false
			continue
		if not opening:
			b.set_ring(tleft / Player.SPAWN_PROTECT_TIME if timed and tleft > 0.0 else -1.0)   # WK-154
		var z: float = maxf(cam.zoom.x, 0.01)
		var centre: Vector2 = _to_screen(p.global_position, cam)
		var r: float = _radius_of(p) * z
		var half: Vector2 = b.half_size()
		var aim: Vector2 = p.get_aim() if p.has_method("get_aim") else Vector2.UP
		var side: float = -1.0 if aim.x > 0.2 else 1.0
		var pos: Vector2 = centre + Vector2(side * (r * 0.85 + half.x + 6.0), -(r * 0.85 + 2.0))
		if pos.x + half.x > vp.x - 8.0 or pos.x - half.x < 8.0:
			pos.x = centre.x - side * (r * 0.85 + half.x + 6.0)
		pos.y = maxf(pos.y, half.y + 8.0)
		b.place(pos, rdelta)
		b.visible = true

## WK-154: s of spawn truce left on `p` (0 = its super is not truce-locked; the R4 re-arm gate is untimed).
func _truce_left(p) -> float:
	if p == null or not is_instance_valid(p) or not Tuning.brawl_spawn_super_lock:
		return 0.0
	return maxf(0.0, float(p.spawn_protect_left()))

func _log_lock(idx: int, ev: String) -> void:
	lock_log.append({"ms": Time.get_ticks_msec(), "frame": Engine.get_process_frames(), "idx": idx, "ev": ev})
	if lock_log.size() > 32:
		lock_log.pop_front()

# ------------------------------------------------------------------ WK-26 target "!" (WK-204: one per target goat)

## The goat `aimer`'s super is aimed at right now (first opponent along the ray inside the corridor), or null.
## The goat already marked keeps its "!" out to Tuning.super_aim_target_keep x the corridor / range (hysteresis: a goat
## skimming the corridor edge must not strobe the bubble on and off).
func aim_target(aimer):
	if _match == null or not is_instance_valid(aimer) or aimer.is_dead() or not aimer.is_super_aiming():
		return null
	var d: Vector2 = aimer.get_super_aim_dir()
	if d.length() < 0.001:
		return null
	d = d.normalized()
	var players: Array = _match.players
	var ai: int = players.find(aimer)
	var o: Vector2 = aimer.global_position
	var cur: int = int(_aim_tgt.get(ai, -1))   # WK-204: the goat this aimer marks (its "!" may be shared)
	var best = null
	var best_t := INF
	for qi in range(players.size()):
		var q = players[qi]
		if q == aimer or not is_instance_valid(q) or q.is_dead() or not q.is_visible_in_tree():
			continue
		if _same_team(ai, qi):
			continue
		var rel: Vector2 = q.global_position - o
		var t: float = rel.dot(d)
		var keep: float = Tuning.super_aim_target_keep if qi == cur else 1.0
		if t <= 0.0 or t > Tuning.super_aim_target_range * keep:
			continue
		if absf(rel.cross(d)) > Tuning.super_aim_target_corridor * keep:
			continue
		if t < best_t:
			best_t = t
			best = q
	return best

func _same_team(a: int, b: int) -> bool:
	var mode = _match.get("_mode")
	if mode == null:
		return false
	var teams: Variant = mode.get("_teams")
	if not (teams is Array):
		return false
	var ta: Array = teams
	return a >= 0 and b >= 0 and a < ta.size() and b < ta.size() and int(ta[a]) == int(ta[b])

## QA: {aimer idx: target idx} for every aimer whose target shows a "!" right now (WK-204: aimers share one per target).
func bang_state() -> Dictionary:
	var out := {}
	for ti in _bangs:
		var b = _bangs[ti]
		if is_instance_valid(b) and b.visible:
			for ai in b.aimers:
				out[ai] = b.target_idx
	return out

## QA (WK-204): one row per "!" drawn this frame: {t: target, a: [aimers, fuse furthest first], slot, rect (canvas px),
## body: the largest share 0..1 of any goat's body square (radius x zoom) the bubble covers, tag: px^2 over identity tags,
## hz: px^2 over hazard_body movers, free: how many slots were hard-clear (0 = a crowd left no clean spot)}.
func marker_qa() -> Array:
	return _marker_qa

func _process(delta: float) -> void:
	if _match == null or not is_instance_valid(_match):
		return
	var rdelta: float = minf(delta / maxf(Engine.time_scale, 0.05), 0.05)   # hit-stop must not freeze the throb
	var cam = _match.get("_camera")
	var live: bool = LIVE_STATES.has(str(_match.state)) and cam != null and is_instance_valid(cam)
	var players: Array = _match.players
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_update_locks(live, cam, players, vp, rdelta)   # WK-20e
	_update_bangs(live, cam, players, vp, rdelta)   # WK-26 / WK-204

## WK-204 slots: where the bubble sits relative to its goat. ABOVE_* hang over the head (over the goat's tag when it shows
## above), SIDE_* beside the head clear of the body, BELOW_* under the goat (tail up). _R = the bubble is right of the goat.
enum { ABOVE_R, ABOVE_L, SIDE_R, SIDE_L, BELOW_R, BELOW_L }

## Per frame: group the aimers by the goat they mark, then ONE "!" per marked goat (WK-204). Placement takes the first
## slot (preference: above, leaning to the lead aimer's side; beside; below) that touches no goat body, no identity tag,
## no other "!", no HUD card and stays on screen; the current slot is kept while it stays clear (no hopping) and slot
## changes glide. A slot on the centre banner never wins; if every slot does, the "!" hides that frame.
func _update_bangs(live: bool, cam, players: Array, vp: Vector2, rdelta: float) -> void:
	_marker_qa = []
	var groups := {}   # target idx -> [[fuse, aimer idx], ...]
	for ai in range(players.size()):
		var aimer = players[ai]
		var tgt = aim_target(aimer) if live else null
		var ti: int = players.find(tgt) if tgt != null else -1
		if ti != int(_aim_tgt.get(ai, -1)):
			_log_target(ai, ti)
		if ti < 0:
			_aim_tgt.erase(ai)
			continue
		_aim_tgt[ai] = ti
		var at: Variant = aimer.get("_sb_aim_t")
		var fuse: float = clampf((float(at) if at != null else 0.0) / maxf(Tuning.super_aim_max, 0.01), 0.0, 1.0)
		if not groups.has(ti):
			groups[ti] = []
		(groups[ti] as Array).append([fuse, ai])
	for ai in _aim_tgt.keys():   # goats that left the roster
		if int(ai) >= players.size():
			_aim_tgt.erase(ai)
	for ti in _bangs.keys():
		var ob = _bangs[ti]
		if ob == null or not is_instance_valid(ob):
			_bangs.erase(ti)
		elif ob.visible and (not groups.has(ti) or int(ti) >= players.size()):
			ob.visible = false
	if groups.is_empty():
		return
	var z: float = maxf(cam.zoom.x, 0.01)
	var inset: float = PartyMatch.CAM_OFFSCREEN_INSET
	var frame := Rect2(Vector2(inset, inset), vp - Vector2(inset * 2.0, inset * 2.0))
	var banners: Array = _banner_rects()
	var bodies := {}   # player idx -> keep-out rect of each living goat (radius x zoom x 1.1 + pad)
	var cores := {}    # player idx -> the tight body square (QA cover share)
	for pi in range(players.size()):
		var pp = players[pi]
		if is_instance_valid(pp) and not pp.is_dead() and pp.is_visible_in_tree():
			var pc: Vector2 = _to_screen(pp.global_position, cam)
			var pr: float = _radius_of(pp) * z
			bodies[pi] = body_keepout(pc, pr)   # WK-220: the same rect PlayerPips keeps the identity tags off
			cores[pi] = body_core(pc, pr)
	var tags := {}     # player idx -> its identity tag rect this frame (living or ghost; WK-150 spaces them, the "!" keeps off)
	var cards: Array = []
	var pips = _match.get("_pips")
	if pips != null and is_instance_valid(pips) and "_pips" in pips:
		var arr: Array = pips._pips
		for k in range(arr.size()):
			var pip = arr[k]
			if is_instance_valid(pip) and pip.visible and pip.modulate.a > 0.05 and pip.has_method("local_rect"):
				var lr: Rect2 = pip.local_rect()
				tags[k] = Rect2(pip.position + lr.position, lr.size)
		if pips.has_method("_card_rects"):
			cards = pips._card_rects()
	var safe: Vector2 = Tuning.tv_safe_inset(vp)   # WK-204 + CC-8.6 (WK-216): the TV safe line is the screen edge for a "!"
	var hazards: Array = _hazard_rects(cam, z)   # WK-204 art Fix #6: soft keep-out (the thing that kills you stays visible)
	var placed: Array = []   # "!" rects already placed this frame
	var keys: Array = groups.keys()
	keys.sort()
	for ti in keys:
		var tgt = players[ti]
		var g: Array = groups[ti]
		g.sort_custom(func(a, b) -> bool: return float(a[0]) > float(b[0]) or (float(a[0]) == float(b[0]) and int(a[1]) < int(b[1])))
		var ids: Array = []
		var cols: Array = []
		for e in g:
			ids.append(int(e[1]))
			cols.append(_match.player_color(int(e[1])))
		var b = _bangs.get(ti)
		if b == null or not is_instance_valid(b):
			b = BANG_SCENE.instantiate()
			b.visible = false
			add_child(b)
			b.setup(ti)
			_bangs[ti] = b
		var centre: Vector2 = _to_screen(tgt.global_position, cam)
		if not frame.has_point(centre):
			b.visible = false   # off-screen: the edge chevron is the cue
			continue
		var was_shown: bool = b.visible
		if not was_shown:
			b.appear()
		b.set_aimers(ids, cols, 0)
		var lead = players[int(ids[0])]
		var right: bool = lead.global_position.x >= tgt.global_position.x   # lean toward the lead aimer
		var slots: Dictionary = _bang_slots(b, ti, centre, _radius_of(tgt) * z, tags)
		var order: Array = [ABOVE_R, ABOVE_L, SIDE_R, SIDE_L, BELOW_R, BELOW_L] if right \
			else [ABOVE_L, ABOVE_R, SIDE_L, SIDE_R, BELOW_L, BELOW_R]
		var lr: Rect2 = b.local_rect()   # bubble + rim + pip tray around the bubble centre (canvas px)
		var scores := {}
		var soft := {}
		var soft_top := 0.0   # the worst hazard cost of the non-BELOW slots
		for k in order:
			var c: Vector2 = slots[k]["c"]
			var me := Rect2(c + lr.position, lr.size)
			var hz := 0.0
			for hr in hazards:
				hz += me.intersection(hr as Rect2).get_area() * Tuning.super_aim_bang_hazard_cost
			soft[k] = hz
			if k != BELOW_R and k != BELOW_L:
				soft_top = maxf(soft_top, hz)
			var sc := 0.0
			for pi in bodies:
				sc += me.intersection(bodies[pi] as Rect2).get_area()
			for k2 in tags:
				sc += me.intersection(tags[k2] as Rect2).get_area()
			for pr2 in placed:
				sc += me.intersection(pr2 as Rect2).get_area()
			for cr in cards:
				sc += me.intersection(cr as Rect2).get_area()
			if me.position.x < safe.x or me.end.x > vp.x - safe.x or me.position.y < safe.y or me.end.y > vp.y - safe.y:
				sc += 1.0e5   # would cross the TV safe line (CC-8.6)
			for br in banners:
				if me.intersects(br as Rect2):
					sc += 1.0e7   # never on the centre banner
			scores[k] = sc
		# hazards are a SOFT cost: they pick between slots that are otherwise alike, and a BELOW slot carries the worst
		# non-BELOW hazard cost on top of its own, so the "!" never drops under a goat just to dodge a ball
		var hard: Dictionary = scores.duplicate()   # goats / tags / markers / cards / screen / banner only
		for k in order:
			scores[k] = float(scores[k]) + float(soft[k]) + (soft_top if (k == BELOW_R or k == BELOW_L) else 0.0)
		var slot: int = -1
		var best_sc := INF
		for k in order:
			if float(scores[k]) < best_sc - 0.5:
				best_sc = float(scores[k])
				slot = k
		if was_shown and scores.has(b.slot):
			# keep the slot (no hopping) while it is HARD-clear and about as good as the best, or while no slot is hard-clear
			# and it is about as bad as the best; a hazard cost never keeps a "!" on a goat
			var cur_h: float = float(hard[b.slot])
			var best_h: float = float(hard[slot])
			var below_cur: bool = b.slot == BELOW_R or b.slot == BELOW_L
			var up_free: bool = slot != BELOW_R and slot != BELOW_L and best_h <= 0.0   # below is the last resort: climb back
			var keep: bool = (cur_h <= 0.0 and float(scores[b.slot]) <= best_sc + 120.0) or (best_h > 0.0 and cur_h <= best_h + 120.0)
			if keep and not (below_cur and up_free):
				slot = b.slot
		if float(hard[slot]) >= 1.0e7:
			b.visible = false   # one overlay at a time: every slot touches the centre banner
			continue
		b.slot = slot
		var want: Vector2 = (slots[slot]["c"] as Vector2) - centre
		if not was_shown or Tuning.super_aim_bang_slot_hz <= 0.0:
			b.offset = want
		else:
			var glide: Vector2 = (b.offset as Vector2).lerp(want, 1.0 - exp(-Tuning.super_aim_bang_slot_hz * rdelta))
			var gr := Rect2(centre + glide + lr.position, lr.size)
			var crosses := false
			for pi in bodies:
				if gr.intersects(bodies[pi] as Rect2):
					crosses = true
					break
			# a glide that would drag the bubble across a goat (e.g. below -> above) snaps instead
			b.offset = want if crosses else glide
		var pos: Vector2 = centre + b.offset
		pos = Vector2(clampf(pos.x, safe.x - lr.position.x, vp.x - safe.x - lr.end.x),
			clampf(pos.y, safe.y - lr.position.y, vp.y - safe.y - lr.end.y))   # last resort: stay inside the safe line
		var me_fin := Rect2(pos + lr.position, lr.size)
		placed.append(me_fin)
		b.place(pos, bool(slots[slot]["fh"]), bool(slots[slot]["fv"]), float((g[0] as Array)[0]), rdelta)
		b.visible = true
		var cover := 0.0
		for pi in cores:
			var core: Rect2 = cores[pi]
			cover = maxf(cover, me_fin.intersection(core).get_area() / maxf(core.get_area(), 1.0))
		var tag_px := 0.0
		for k3 in tags:
			tag_px += me_fin.intersection(tags[k3] as Rect2).get_area()
		var hz_px := 0.0
		for hr2 in hazards:
			hz_px += me_fin.intersection(hr2 as Rect2).get_area()
		_marker_qa.append({"t": int(ti), "a": ids, "slot": slot, "rect": me_fin, "body": snappedf(cover, 0.001),
			"tag": snappedf(tag_px, 1.0), "hz": snappedf(hz_px, 1.0),
			"free": hard.values().filter(func(v) -> bool: return float(v) <= 0.0).size()})   # hard-clear slots this frame

## WK-204: the candidate bubble centres (+ tail flips) around goat `ti` (screen centre `c`, body radius `rr` px).
func _bang_slots(b, ti: int, c: Vector2, rr: float, tags: Dictionary) -> Dictionary:
	var lr: Rect2 = b.local_rect()   # footprint around the bubble centre (the pip tray hangs below the bubble)
	var gap: float = Tuning.super_aim_bang_gap
	var bh: float = rr * 1.1 + Tuning.super_aim_bang_body_pad
	var top: float = c.y - bh
	var bottom: float = c.y + bh
	if tags.has(ti):   # stack over (or under) the goat's own identity tag, never on it
		var tr: Rect2 = tags[ti]
		if tr.get_center().y < c.y:
			top = minf(top, tr.position.y)
		else:
			bottom = maxf(bottom, tr.end.y)
	var tip_dn: Vector2 = b.tail_tip(false, false)   # unflipped tail: down-left of the centre
	var lean: float = absf(tip_dn.x)                  # shift so the tail points at the head
	var side_y: float = c.y - rr * 0.6
	return {
		ABOVE_R: {"c": Vector2(c.x + lean, top - gap - lr.end.y), "fh": false, "fv": false},
		ABOVE_L: {"c": Vector2(c.x - lean, top - gap - lr.end.y), "fh": true, "fv": false},
		SIDE_R: {"c": Vector2(c.x + bh + gap - lr.position.x, side_y), "fh": false, "fv": false},
		SIDE_L: {"c": Vector2(c.x - bh - gap - lr.end.x, side_y), "fh": true, "fv": false},
		BELOW_R: {"c": Vector2(c.x + lean, bottom + gap - lr.position.y), "fh": false, "fv": true},
		BELOW_L: {"c": Vector2(c.x - lean, bottom + gap - lr.position.y), "fh": true, "fv": true},
	}

## WK-204 art Fix #6: screen rects (canvas px) of every visible lethal / smashing mover (group "hazard_body": wrecking-ball
## pendulums + sweeps, spinning hammers, crushers; each exposes hazard_keepout() -> world-space Rect2s).
func _hazard_rects(cam, z: float) -> Array:
	var out: Array = []
	for h in get_tree().get_nodes_in_group("hazard_body"):
		if not is_instance_valid(h) or not h.has_method("hazard_keepout") or not (h as CanvasItem).is_visible_in_tree():
			continue
		for wr in h.hazard_keepout():
			var r: Rect2 = wr
			out.append(Rect2(_to_screen(r.position, cam), r.size * z))
	return out

func _log_target(aimer: int, target: int) -> void:
	target_log.append({"ms": Time.get_ticks_msec(), "frame": Engine.get_process_frames(), "aimer": aimer,
		"target": target})
	if target_log.size() > 64:
		target_log.pop_front()

# ------------------------------------------------------------------ helpers

## WK-204 / WK-220: a living goat's keep-out rect in canvas px (screen centre `c`, body radius x zoom `rr`): the body
## square x 1.1 + Tuning.super_aim_bang_body_pad (horns + jetpack stick out). The "!" markers and the identity tags
## (PlayerPips) share it.
static func body_keepout(c: Vector2, rr: float) -> Rect2:
	var hh: float = rr * 1.1 + Tuning.super_aim_bang_body_pad
	return Rect2(c - Vector2(hh, hh), Vector2(hh, hh) * 2.0)

## WK-204 / WK-220: the tight body square (QA cover share: marker_qa "body", tag_qa "c").
static func body_core(c: Vector2, rr: float) -> Rect2:
	return Rect2(c - Vector2(rr, rr), Vector2(rr, rr) * 2.0)

func _to_screen(world: Vector2, cam) -> Vector2:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	return (world - cam.get_screen_center_position()) * cam.zoom.x + vp * 0.5

func _radius_of(p) -> float:
	var rv: Variant = p.get("_radius")
	return float(rv) if rv != null else 44.0
