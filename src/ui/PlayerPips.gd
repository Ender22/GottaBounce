extends Control
## Identity pips over every fighter (BACKLOG WK-10 · audit C-09 / R-05 / R-17 · COUCH_CONVENTIONS CC-8.3).
## Every goat shares one silhouette (WK-241b: 6 today, 10 when the new four land), so across a room you lose yourself; Smash's answer is a persistent P#
## pointer. Rules:
##   - HUMANS: a "P#" pip (lobby label, PartyMatch.player_tag) in the goat's colour, ALWAYS on while alive.
##     Full alpha through the intro + Tuning.pip_intro_linger into COMBAT, then fades to Tuning.pip_idle_alpha
##     (~70 %, never gone). Any (re)spawn puts it back at full alpha for Tuning.pip_full_hold.
##   - BOTS: their NAME ("VEX") + a small "CPU" sub-tag (CC-8.5), during the stage intro only, faded out with
##     the old name-tag timing. Humans keep the one-token "P#" pip (persistent, so it stays minimal).
##   - Off-screen goats get no pip (the EdgeIndicators chevron is the cue); a goat near the top edge gets
##     its pip flipped below it so it never leaves the screen.
##
##   - WK-119 (UX4-09) SPORTS: every tag wears its TEAM (PlayerPip.set_team: team-colour rim + a cap on the team's
##     home side, colour-blind-safe), and a bot's "ZIGGY CPU" tag stays the whole match (settles to
##     Tuning.sports_cpu_pip_alpha like a human's pip) instead of fading after the intro. Brawl / Trials unchanged.
##   - WK-146 (UX4-23): no tag (living or ghost) is drawn over a HUD corner card: it flips to the clear side of its
##     goat, else it is clamped out of the card rect (the edge-clamp rule, with the card as the edge).
##   - WK-147 (UX4-24): a living pip that would sit under an off-screen bubble flips below its goat (else hides).
##   - WK-150: living tags avoid each other (bunched sports goats): a tag overlapping one placed earlier this frame takes
##     the other side of its goat when that side is legal + clear, else dims behind; side changes are held (hysteresis).
##   - WK-220: the same side cost also counts OTHER living goats' bodies (the WK-204 "!" keep-out rect), so a tag never
##     sits on a goat flying over / under its owner; it takes the other side when that is clear (or <= half as blocked).
##     A body overlap never dims the tag (identity stays readable); tags snap between sides, so none slides across a goat.
##   - WK-223 (CD8-02): a minimum dwell on the DRAWN side. After ANY side change a tag keeps its side for Tuning.pip_tag_dwell_s,
##     whatever rule asked (avoid, return, escape, safe line flip, card). It leaves early only when its side became illegal (safe
##     line / card / bubble), or to escape covering > pip_tag_dwell_escape_cover of another goat's body after
##     pip_tag_dwell_escape_min_s on the side; an escaped tag cannot escape straight back inside its new dwell (no ping-pong).
##   - WK-186 SPORTS: OTHER goats' shown fuel arc bands (SportsFuelArc.band_rect_screen) and the ball (screen rect +
##     pip_tag_ball_margin_px) are SOFT obstacles, ranked below tags and bodies (which still decide every WK-150 / WK-220 move):
##     one held on a tag's side for Tuning.pip_tag_soft_linger_s moves it to a fully clear side, and the return waits for them
##     to clear (a passing ball / arc costs no flip). Ball on both sides -> the side away from the ball. A tag drawn over the
##     ball (passing, both sides blocked, or held by the WK-223 dwell) fades to pip_tag_ball_alpha.
##   - WK-186b (CD10-02): a SOFT move (arc / ball, incl. ball-away) holds its new side for Tuning.pip_tag_soft_hold_s: the WK-223
##     cover escape is off meanwhile (a goat arriving under a ball-dodged tag sent it straight back onto the ball 3-5 frames later:
##     the "blink"), and with pip_tag_soft_move_ahead the move only goes to a side no goat is heading into (WK-223 look-ahead).
##   - WK-245 NAME TAGS V2 (docs/specs/name_tags_v2_2026-11-21.md; Tuning.tag_v2_on, QA env GB_WK245 = 0 / 1 / lift): every rule
##     above (WK-146 flip, WK-150 / 220 / 223 / 186 / 186b side machinery) is replaced by ONE home above the head. Other goats, the
##     ball and fuel arcs change only the tag's ALPHA (COVER 0.35 / SOFT 0.6, enter / exit hysteresis); the only moves are a row
##     slide between tags (<= 48 px, 1-D cluster packing) and a ceiling orbit round the head (safe line / HUD cards / score bug),
##     both through a critically damped offset spring. Tags that still overlap after the slide: the lower priority one is buried
##     (0.4, behind). Credit (goal scorer / Brawl KO) and the return from an off-screen bubble make the tag LOUD. The old stack
##     stays reachable (tag_v2_on = false) for the A/B. Fallback "lift" (tag_v2_cover_mode 1): a covering tag rises on a stem.
##   - WK-245v3 NAME TAGS V3 "PINNED FLAGS" (spec §9; Tuning.tag_v3_mode, QA env GB_WK245 = 3 / hdr | ov): every living label is OPAQUE
##     and rides a 20 px pin head that sits on its goat's head (drawn with the stems on an under-layer, below every flag). HEADER (1):
##     a flag never sits on another goat or the ball - when one takes (or is about to take) the slot above the head the flag is PILED
##     and rises on a stem above the goats / ball in its slot (quick rise, soft return after the slot has been clear tag_v3_leave_s);
##     flags in one row slide apart (140 px when lifted), and a flag that still overlaps another rises one row (humans keep the
##     lowest rows; past tag_v3_row_max rows the lowest CPU flag hides, its pin stays). OVERLAY (2): the same opaque flag + pin,
##     overlap with goats / flags accepted (draw order: humans over CPUs, P1 on top); only the ball lifts a flag.
##     HUD keep-outs (cards, score bug, legend strip + gold rule row, top / centre banners) act as the ceiling (v2 orbit, capped so a
##     flag never drops below its pin) or push the flag sideways. v2 and the rule stack stay reachable for the A/B.
##
## Screen space under a CanvasLayer (constant ~30 px type at every camera zoom; immune to the body's
## tumble rotation / spawn-blink modulate). Pure presentation: polls the runner, never feeds back.

const PIP_SCENE := preload("res://scenes/ui/PlayerPip.tscn")
const PIP_SCRIPT := preload("res://src/ui/PlayerPip.gd")   # WK-245: TAB_BOTTOM (the tab's home layout)
const SPORTS_FUEL_ARC := preload("res://src/ui/SportsFuelArc.gd")   # WK-183: the sports fuel arc a below-flipped tag clears
const LIVING_CUES := preload("res://src/ui/LivingCues.gd")   # WK-220: body_keepout / body_core (the WK-204 "!" goat rects)
const SHOW_STATES := ["STAGE_INTRO", "COUNTDOWN", "COMBAT", "SUDDEN_DEATH", "STAGE_END", "MATCH_END"]
# WK-216 (CC-8.6): a tag flips below the goat when it would cross the TV safe line at the top (and only flips below when it
# stays above the bottom safe line); goats hugging a side edge keep their tag inside the side safe line. Was 6 px / the edge.
var _safe := Vector2(77.0, 43.0)   # Tuning.tv_safe_inset(viewport), refreshed every frame in _process  # WK-216

var _match                      # PartyMatch (read-only)
var _owners: Array = []         # Player per pip (roster snapshot; rebuilt if the roster changes)
var _pips: Array = []
var _shown: Array = []          # was the pip's goat alive+visible last frame (edge -> pop + full hold)
var _hold: Array = []           # s of full-alpha hold left (+ the fade tail), humans only
var _ghost_mode: Array = []     # WK-37d: pip currently dressed as a ghost tag (scale / z / sub-font)
var _ghost_flip: Array = []     # WK-37d: ghost tag hangs below its ghost (hysteresis: kept while it stays clear)
var _ghost_tag_rects: Array = [] # WK-37e: ghost tags already placed THIS frame (later tags keep clear of them)
var _teams: Array = []          # WK-119: team per pip (-1 = no team dress: Brawl / Trials)
var _avoid_flip: Array = []     # WK-146/147: pip flipped below its goat to clear a card / bubble (hysteresis)
var _cards_now: Array = []      # WK-146: this frame's HUD card keep-out rects (screen px)
var _bubbles_now: Array = []    # WK-147: this frame's off-screen bubbles [{c, r}] (screen px)
var _living_tag_rects: Array = [] # WK-150: living tags already placed THIS frame (later living tags keep clear of them)
var _tag_avoid: Array = []      # WK-150: tag moved to the other side of its goat to clear an earlier tag (hysteresis)
var _tag_hold: Array = []       # WK-150: s left before this tag may change side again
var _tag_dim: Array = []        # WK-150: 0..1 dim (could not clear an earlier tag on either side)
var _tag_clear: Array = []      # WK-220: s the preferred side of an avoiding tag has been continuously clear (return delay)
var _bodies_now := {}           # WK-220: player idx -> this frame's body keep-out rect (LivingCues.body_keepout, screen px)
var _cores_now := {}            # WK-220: player idx -> the tight body square (tag_qa cover share)
var _tag_qa: Array = []         # WK-220: this frame's living-tag rows (tag_qa())
var _qa_side := {}              # WK-220: player idx -> side its tag was drawn on last frame (absent = not drawn)
var _dw_side: Array = []        # WK-223: side the tag was last DRAWN on (-1 none yet / after death, 0 above, 1 below)
var _dw_t: Array = []           # WK-223: _clock at that side's last change
var _dw_esc: Array = []         # WK-223: the last change was a cover escape inside the dwell (no escaping straight back)
var _clock := 0.0               # WK-223: real-time clock for the side dwell (rdelta, capped per frame: hit-stop proof)
var _vel_now := {}              # WK-223: player idx -> this frame's screen velocity (px/s) (side look-ahead)
var _arcs_now := {}             # WK-186: player idx -> this frame's SHOWN fuel arc band rect (screen px; sports only)
var _ball_rect := Rect2()       # WK-186: this frame's ball screen rect (empty outside sports / no live ball)
var _ball_keep := Rect2()       # WK-186: _ball_rect grown by Tuning.pip_tag_ball_margin_px (the side-cost keep-out)
var _ball_vel := Vector2.ZERO   # WK-186: ball screen velocity (px/s) for the WK-223 return look-ahead
var _ball_dim: Array = []       # WK-186: 0..1 fade toward pip_tag_ball_alpha (tag drawn over the ball)
var _soft_t: Array = []        # WK-186: s the DRAWN side has continuously overlapped a soft obstacle (another goat's arc / the ball)
var _dw_soft: Array = []        # WK-186b: the drawn side's last change was a soft (arc / ball) move (held pip_tag_soft_hold_s)
var _soft_mv := false           # WK-186b: the avoid rule's decision for the tag being placed this frame is a soft move
var _why_now := {}              # WK-186 QA: player idx -> why the avoid rule changed side this frame (bits: 1 tag, 2 body, 4 arc, 8 ball on the side left; 16 return; 32 ball-away)
var tag_moves := 0              # WK-220 QA: side changes of a tag drawn on both frames (jitter = tag_moves / tag-seconds)
var _v2s: Array = []            # WK-245: per tag v2 state {o, ov, th, thv, live, dir, ldir, cv, cvt, cvk, sf, sft, sfk, bu, buk, loud, louda, hid, lift}
var _v2_order: Array = []       # WK-245: left-to-right tag order (player idx), kept unless two goats' x order reverses by > the dead-band
var _v2_kills: Array = []       # WK-245: PartyMatch.raw_kills seen last frame (a rise = a credited Brawl KO -> credit pop)
var _v3_under: Control = null   # WK-245v3: stems + pin heads, drawn below every living flag (spec §9.2 draw order)
var _v3_draws: Array = []       # WK-245v3: this frame's under-layer items [{pc: pin centre, a, col, s0, s1 (stem; s0 == s1 = none), core}]
var _v3_hud: Array = []         # WK-245v3: this frame's HUD keep-outs (cards, score bug, legend chips, top / centre banners), screen px

func setup(match_ref) -> void:
	_match = match_ref
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if (Tuning.tag_v2_on or Tuning.tag_v3_mode > 0) and not EventBus.goal_scored.is_connected(_v2_on_goal):   # WK-245: the goal scorer's credit pop
		EventBus.goal_scored.connect(_v2_on_goal)
	if Tuning.tag_v3_mode > 0 and _v3_under == null:   # WK-245v3: one drawing layer for every stem + pin (z 0: ghosts -1 < it < flags)
		_v3_under = Control.new()
		_v3_under.name = "V3Under"
		_v3_under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_v3_under.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_v3_under)
		_v3_under.draw.connect(_v3_draw_under)

## QA readout (gbplay eval): per-player {tag, visible, alpha, pos, font_px}.
func debug_state() -> Array:
	var out: Array = []
	for i in range(_pips.size()):
		var pip = _pips[i]
		out.append({"tag": pip.get_node("Tab/Box/Label").text, "sub": pip.get_node("Tab/Box/Sub").text,
			"visible": pip.visible, "alpha": snappedf(pip.modulate.a, 0.01), "pos": pip.position,
			"font_px": pip.get_node("Tab/Box/Label").get_theme_font_size("font_size"),
			"team": pip.team(), "tag_avoid": bool(_tag_avoid[i]) if i < _tag_avoid.size() else false,
			"tag_dim": snappedf(float(_tag_dim[i]), 0.01) if i < _tag_dim.size() else 0.0, "rect": Rect2(pip.position + pip.local_rect().position, pip.local_rect().size)})
	return out

func _sync_roster() -> void:
	var players: Array = _match.players
	var same: bool = players.size() == _owners.size()
	if same:
		for i in range(players.size()):
			if players[i] != _owners[i]:
				same = false
				break
	if same:
		return
	for pip in _pips:
		if is_instance_valid(pip):
			pip.queue_free()
	_pips.clear()
	_shown.clear()
	_hold.clear()
	_ghost_mode.clear()
	_ghost_flip.clear()
	_teams.clear()
	_avoid_flip.clear()
	_tag_avoid.clear()
	_tag_hold.clear()
	_tag_dim.clear()
	_tag_clear.clear()   # WK-220
	_dw_side.clear()   # WK-223
	_dw_t.clear()   # WK-223
	_dw_esc.clear()   # WK-223
	_dw_soft.clear()   # WK-186b
	_ball_dim.clear()   # WK-186
	_soft_t.clear()   # WK-186
	_v2s.clear()   # WK-245
	_v2_order.clear()   # WK-245
	_v2_kills.clear()   # WK-245
	_owners = players.duplicate()
	for i in range(players.size()):
		var pip = PIP_SCENE.instantiate()
		add_child(pip)
		var cpu: bool = not _match.is_human_player(i)
		var team: int = _team_of(i)
		if team >= 0:
			pip.set_team(team, SportsMode.TEAM_COLORS[team % SportsMode.TEAM_COLORS.size()])   # WK-119
		# WK-88 (CC-8.5): the NAME everywhere; only the CPU intro pip carries the sub-tag
		pip.setup(_match.player_name(i), _match.player_color(i), cpu, "CPU" if cpu else "")
		pip.set_v2(Tuning.tag_v2_on)   # WK-245
		pip.set_v3(Tuning.tag_v3_mode > 0)   # WK-245v3
		pip.visible = false
		_pips.append(pip)
		_shown.append(false)
		_hold.append(0.0)
		_ghost_mode.append(false)
		_ghost_flip.append(false)
		_teams.append(team)
		_avoid_flip.append(false)
		_tag_avoid.append(false)
		_tag_hold.append(0.0)
		_tag_dim.append(0.0)
		_tag_clear.append(0.0)   # WK-220
		_dw_side.append(-1)   # WK-223
		_dw_t.append(0.0)   # WK-223
		_dw_esc.append(false)   # WK-223
		_dw_soft.append(false)   # WK-186b
		_ball_dim.append(0.0)   # WK-186
		_soft_t.append(0.0)   # WK-186
		_v2s.append(_v2_fresh())   # WK-245
		_v2_kills.append(_v2_kill_count(i))   # WK-245

## WK-119: player i's sports team (0 RED / 1 BLUE), or -1 outside sports / with the team dress switched off.
## SportsMode._teams is the spawn-order truth; the goat's team colourway (TEAM_SKINS) is the fallback.
func _team_of(i: int) -> int:
	if not Tuning.sports_pip_team_dress:
		return -1
	var cfg = _match.get("_config")
	if cfg == null or not SportsMode.is_sports_mode(cfg.mode_id):
		return -1
	var mode = _match.get("_mode")
	if mode != null:
		var ts: Variant = mode.get("_teams")
		if ts is Array and i < (ts as Array).size():
			return int((ts as Array)[i])
	var p = _match.players[i]
	return SportsMode.team_for_skin(str(p.skin)) if is_instance_valid(p) else -1

func _process(delta: float) -> void:
	if _match == null or not is_instance_valid(_match):
		return
	_sync_roster()
	var rdelta: float = delta / maxf(Engine.time_scale, 0.05)   # hitstop must not stretch the hold
	# WK-223: the side timers (dwell clock, WK-150 hold, WK-220 return) step at most pip_tag_timer_max_step per frame. On the
	# frame a hit-stop starts, delta was scaled by the old time_scale but Juice has already set the new (~0.04) one, so rdelta
	# spikes to ~0.67 s and lapsed every side timer in ONE frame (the 1-frame flip-flops at hits).
	var tdelta: float = minf(rdelta, Tuning.pip_tag_timer_max_step)   # WK-223
	_clock += tdelta   # WK-223
	var st: String = str(_match.state)
	var cam = _match._camera
	var active: bool = SHOW_STATES.has(st) and cam != null and is_instance_valid(cam)
	var vic = _match.get("_victory")
	if vic != null and is_instance_valid(vic) and vic.visible:
		active = false   # the VictoryScreen ceremony owns the screen (no pip ghosts through its scrim)
	elif _hud_end_screen_up():
		active = false   # WK-157 (CD4-07d): same rule for the mode HUDs' end screens (SportsVictory / TrialsVictory)
	var vp: Vector2 = get_viewport_rect().size
	_safe = Tuning.tv_safe_inset(vp)   # WK-216
	# ONE cue at a time: the same frame EdgeIndicators uses. Goat centre inside it -> pip; outside -> chevron.
	var inset: float = PartyMatch.CAM_OFFSCREEN_INSET
	var frame := Rect2(Vector2(inset, inset), vp - Vector2(inset * 2.0, inset * 2.0))
	var cam_center: Vector2 = cam.get_screen_center_position() if active else Vector2.ZERO
	var z: float = cam.zoom.x if active else 1.0
	var since_go: float = float(Time.get_ticks_msec() - int(_match.combat_start_msec)) / 1000.0
	var intro: bool = st == "STAGE_INTRO" or st == "COUNTDOWN"
	var fight: bool = st == "COMBAT" or st == "SUDDEN_DEATH"
	# WK-35 / CD2-06: the STAGE_END banner ("P1 +1 · P2 +1 · P1 SURVIVED") owns its rect — a surviving goat's pip that
	# would sit on it is hidden (WK-41 one-overlay-at-a-time; the pip comes back once the banner pops out).
	var banner: Rect2 = _banner_rect() if active and st == "STAGE_END" else Rect2()
	_ghost_tag_rects.clear()
	_living_tag_rects.clear()   # WK-150
	_cards_now = _card_rects() if active else []       # WK-146
	_bubbles_now = _bubble_list() if active else []    # WK-147
	_tag_qa = []   # WK-220
	_bodies_now.clear()   # WK-220
	_cores_now.clear()   # WK-220
	_vel_now.clear()   # WK-223
	_arcs_now.clear()   # WK-186
	_ball_rect = Rect2()   # WK-186
	_ball_keep = Rect2()   # WK-186
	_why_now.clear()   # WK-186 QA
	if active:   # WK-220: every living goat's body keep-out this frame (a tag is scored against the OTHER goats' rects)
		for bi in range(_owners.size()):   # WK-220
			var bp = _owners[bi]   # WK-220
			if is_instance_valid(bp) and not bp.is_dead() and bp.is_visible_in_tree():   # WK-220
				var bc: Vector2 = (bp.global_position - cam_center) * z + vp * 0.5   # WK-220
				var brv: Variant = bp.get("_radius")   # WK-220
				var br: float = (float(brv) if brv != null else 44.0) * maxf(z, 0.01)   # WK-220
				_bodies_now[bi] = LIVING_CUES.body_keepout(bc, br)   # WK-220
				_cores_now[bi] = LIVING_CUES.body_core(bc, br)   # WK-220
				var bv: Variant = bp.get("velocity")   # WK-223
				_vel_now[bi] = (bv as Vector2) * z if bv is Vector2 else Vector2.ZERO   # WK-223
				var arc = SPORTS_FUEL_ARC.of(bp)   # WK-186: a SHOWN arc band occupies room (QA reads it with the avoid off too)
				if arc != null and float(arc.shown()) > Tuning.pip_tag_arc_min_alpha:   # WK-186
					_arcs_now[bi] = arc.band_rect_screen(bc, z)   # WK-186
		_ball_screen(cam_center, z, vp)   # WK-186
	if Tuning.tag_v3_mode > 0:   # WK-245v3: name tags v3 pinned flags (HEADER / OVERLAY)
		_v3_frame(tdelta, active, vp, frame, cam_center, z, since_go, intro, fight, banner)
		return
	if Tuning.tag_v2_on:   # WK-245: name tags v2 (head-locked; the rule stack below is the A/B OFF arm)

		_v2_frame(rdelta, tdelta, active, vp, frame, cam_center, z, since_go, intro, fight, banner)
		return
	for i in range(_pips.size()):
		var pip = _pips[i]
		var p = _owners[i]
		var alive: bool = active and is_instance_valid(p) and not p.is_dead() and p.is_visible_in_tree()
		if not alive:
			_shown[i] = false
			_tag_avoid[i] = false   # WK-150: a respawned goat's tag starts on its preferred side
			_tag_dim[i] = 0.0
			_tag_clear[i] = 0.0   # WK-220
			_dw_side[i] = -1   # WK-223: a respawned goat's tag is placed fresh (no dwell carried over)
			_soft_t[i] = 0.0   # WK-186
			# WK-37 / WK-37d (R3 identity): EVERY ghost carries its tag — "P#" for a human, NAME + "CPU" for a bot (the
			# WK-88 naming / WK-10 pip style) — dressed smaller + fainter than a living pip and drawn behind them:
			# ghost_pip_full_alpha for ghost_pip_full_time after it appears and whenever it moves again after
			# ghost_pip_idle_after s idle, otherwise ghost_pip_dim_alpha; placed so it never sits on a living goat.
			var g = _ghost_of(i) if active and fight else null
			if g != null and not g.frozen:
				_set_ghost_mode(i, pip, true)
				_place_ghost_pip(i, pip, g, cam_center, z, vp, frame)
			else:
				pip.visible = false
			continue
		_set_ghost_mode(i, pip, false)
		var human: bool = _match.is_human_player(i)
		# WK-119: a sports CPU's tag stays all match, held + settled like a human's pip
		var persist: bool = human or (int(_teams[i]) >= 0 and Tuning.sports_cpu_pip_persist)
		if not _shown[i]:
			_shown[i] = true
			_hold[i] = Tuning.pip_full_hold + Tuning.pip_fade
			pip.pop()
		_hold[i] = maxf(0.0, float(_hold[i]) - rdelta)
		var a: float = _alpha(persist, intro, fight, since_go, float(_hold[i]),
			Tuning.pip_idle_alpha if human else Tuning.sports_cpu_pip_alpha)
		if a <= 0.01:
			pip.visible = false
			continue
		var centre: Vector2 = (p.global_position - cam_center) * z + vp * 0.5
		if not frame.has_point(centre):
			pip.visible = false   # off-screen: the edge chevron is the cue
			continue
		var edge_ind = _match.get("_edge_indicators")   # WK-36: bubbled goats (incl. its hysteresis band) get no pip
		if edge_ind != null and is_instance_valid(edge_ind) and edge_ind.has_method("is_bubbled") and edge_ind.is_bubbled(p):
			pip.visible = false
			continue
		var rv: Variant = p.get("_radius")
		var r: float = float(rv) if rv != null else 44.0
		var lift: float = r * Tuning.pip_head_clearance
		var sp: Vector2 = (p.global_position + Vector2(0.0, -lift) - cam_center) * z + vp * 0.5 \
			- Vector2(0.0, Tuning.pip_screen_gap)
		var dn: Vector2 = (p.global_position + Vector2(0.0, lift) - cam_center) * z + vp * 0.5 \
			+ Vector2(0.0, Tuning.pip_screen_gap)
		var wk183_arc = SPORTS_FUEL_ARC.of(p) if Tuning.wk183_arc_on else null   # WK-183 (UX 6a)
		if wk183_arc != null:   # WK-183: a tag flipped below clears the fuel arc outer edge (visible or not: no jump on fade)
			dn.y = maxf(dn.y, centre.y + float(wk183_arc.outer_radius_screen(z)) + Tuning.wk183_tag_clear_px)   # WK-183
		var half_w: float = pip.tab_width() * 0.5 + 4.0
		sp.x = clampf(sp.x, _safe.x + half_w, vp.x - _safe.x - half_w)   # a goat hugging a side edge keeps its whole pip inside the safe line (WK-216)
		dn.x = sp.x
		var ph0: float = pip.pip_height()
		var flip: bool = sp.y - ph0 < _safe.y   # WK-216
		# WK-146 / WK-147: above the head under a HUD card or an off-screen bubble -> hang below the goat when that side
		# is clear (kept while the top side stays blocked, so it never flickers on the boundary)
		if not flip and dn.y + ph0 <= vp.y - _safe.y:   # WK-216
			var up_r := Rect2(Vector2(sp.x, sp.y) + _tag_rel(pip, false, 1.0).position, _tag_rel(pip, false, 1.0).size)
			var dn_r := Rect2(Vector2(dn.x, dn.y) + _tag_rel(pip, true, 1.0).position, _tag_rel(pip, true, 1.0).size)
			var grow: float = Tuning.pip_avoid_hysteresis_px if bool(_avoid_flip[i]) else 0.0
			flip = _blocked(up_r.grow(grow)) and not _blocked(dn_r)
			_avoid_flip[i] = flip
		else:
			_avoid_flip[i] = false
		# WK-150: living tags keep clear of the living tags placed EARLIER this frame (lower roster index places first and
		# keeps its spot, so humans win over CPUs). The preferred side (above, or the side the edge / card / bubble rules
		# picked) overlapping one -> the other side of the goat, if that side is allowed by those same rules and is clear;
		# neither -> stay and dim behind. Hysteresis: a switched tag keeps its side for pip_tag_hold s and only returns
		# once the preferred side clears by pip_tag_hysteresis_px.
		var pos_b: Vector2 = _carded(pip, dn if flip else sp, flip, vp)
		var avoiding := false
		var overlap := 0.0
		_tag_hold[i] = maxf(0.0, float(_tag_hold[i]) - tdelta)   # WK-223: was rdelta (hit-stop spike)
		var hold0: float = float(_tag_hold[i])   # WK-223: restored when the dwell vetoes this frame's switch
		_soft_mv = false   # WK-186b
		if Tuning.pip_tag_avoid:
			var pos_a: Vector2 = _carded(pip, sp if flip else dn, not flip, vp)
			var rel_b: Rect2 = _tag_rel(pip, flip, 1.0)
			var rel_a: Rect2 = _tag_rel(pip, not flip, 1.0)
			var r_b := Rect2(pos_b + rel_b.position, rel_b.size)
			var r_a := Rect2(pos_a + rel_a.position, rel_a.size)
			var alt_fits: bool = (sp.y - ph0 >= _safe.y) if flip else (dn.y + ph0 <= vp.y - _safe.y)   # WK-216
			var raw_a: Vector2 = sp if flip else dn
			var alt_ok: bool = alt_fits and not _blocked(Rect2(raw_a + rel_a.position, rel_a.size)) and not _blocked(r_a)
			var g: float = Tuning.pip_tag_gap
			# WK-220: a side's cost = px^2 over earlier tags (grown by the WK-150 gap) + px^2 over OTHER goats' bodies
			var hp: float = Tuning.pip_tag_hysteresis_px
			var was: bool = bool(_tag_avoid[i])
			# WK-186: soft obstacles (other goats' arcs, the ball) rank BELOW tags and bodies. Every tag / body move below is decided
			# on the hard cost alone, exactly as before WK-186 (a soft cost on the other side never keeps a tag on a goat). Soft costs
			# only (a) move a tag whose current side has held one for pip_tag_soft_linger_s to a side that is fully clear (a passing
			# ball / arc costs no flip; over the ball the tag fades instead) and (b) hold back the optional return to the preferred side.
			var soft_now: bool = _soft_cost(i, r_a if was else r_b, 0.0) > 0.0   # WK-186
			_soft_t[i] = float(_soft_t[i]) + tdelta if soft_now else 0.0   # WK-186
			var soft_cur: bool = float(_soft_t[i]) >= Tuning.pip_tag_soft_linger_s   # WK-186
			var o_b: float = _side_cost(i, r_b, g, 0.0, false, false)
			var o_a: float = _side_cost(i, r_a, g, 0.0, false, false) if alt_ok else INF
			avoiding = was and alt_ok   # the other side became illegal (edge / card / bubble) -> back now
			var hy: float = g + hp
			# WK-220: a partly blocked other side also wins when it is clearly better (bodies only; WK-150 tag-only rule kept)
			var much_better: bool = Tuning.pip_tag_body_avoid and o_a <= o_b * Tuning.pip_tag_body_switch
			# WK-220 return delay: an avoiding tag goes back only once its preferred side has been clear for pip_tag_body_return_s
			# WK-223 look-ahead: the RETURN (the one optional move) also needs the preferred side clear of every other goat's path
			# over the next pip_tag_lookahead_s, so a tag never goes back just as a goat flies in (avoid moves stay immediate)
			var pref_clear: bool = avoiding and _side_cost(i, r_b, hy, hp, true) <= 0.0
			_tag_clear[i] = float(_tag_clear[i]) + tdelta if pref_clear else 0.0   # WK-223: was rdelta
			var settled: bool = not Tuning.pip_tag_body_avoid or float(_tag_clear[i]) >= Tuning.pip_tag_body_return_s
			var soft_pick := false   # WK-186b: this frame's change (if any) was decided by a soft obstacle
			if float(_tag_hold[i]) <= 0.0:
				if avoiding:
					if (pref_clear and settled) or o_a > o_b:
						avoiding = false
					elif soft_cur and o_a <= 0.0 and o_b <= 0.0 and _soft_cost(i, r_b, 0.0) <= 0.0 and _soft_dest_ok(i, r_b):   # WK-186 (a) / WK-186b
						avoiding = false
						soft_pick = true   # WK-186b
				elif o_b > 0.0 and (o_a <= 0.0 or much_better):
					avoiding = true
				elif soft_cur and o_b <= 0.0 and o_a <= 0.0 and _soft_cost(i, r_a, 0.0) <= 0.0 and _soft_dest_ok(i, r_a):   # WK-186 (a) / WK-186b
					avoiding = true
					soft_pick = true   # WK-186b
			elif _side_cost(i, r_a if avoiding else r_b, 0.0, 0.0, false, false) > 0.0:
				# inside the hold the tag only moves to escape a REAL overlap (goats crossed vertically), and only to a side
				# that clears by the full hysteresis margin, so the escape can't bounce straight back
				if avoiding and _side_cost(i, r_b, hy, hp, false, false) <= 0.0:
					avoiding = false
				elif not avoiding and alt_ok and _side_cost(i, r_a, hy, hp, false, false) <= 0.0:
					avoiding = true
			# WK-186: the ball blocks BOTH sides (an illegal other side counts as blocked) -> the side away from the ball
			var ball_b: bool = Tuning.pip_tag_ball_avoid and _ball_keep.has_area() and r_b.intersects(_ball_keep)   # WK-186
			if ball_b and soft_cur and (not alt_ok or r_a.intersects(_ball_keep)):   # WK-186 (a passing ball: no flip)
				var bdy: float = _ball_keep.get_center().y - centre.y   # WK-186: a ball level with the goat keeps the side (no flip-flop)
				if not alt_ok or absf(bdy) >= Tuning.pip_tag_ball_away_dead_px:   # WK-186
					avoiding = alt_ok and ((bdy < 0.0) != flip)   # WK-186: ball above -> hang below
					_why_now[i] = 32   # WK-186 QA
					soft_pick = true   # WK-186b
			_soft_mv = soft_pick and avoiding != was   # WK-186b
			if avoiding != was:
				_tag_hold[i] = Tuning.pip_tag_hold
				_soft_t[i] = 0.0   # WK-186
				if not _why_now.has(i):   # WK-186 QA: what the side being left overlapped
					_why_now[i] = _why_bits(i, r_a if was else r_b, g) | (16 if was and not avoiding and pref_clear else 0)
			_tag_avoid[i] = avoiding
			overlap = _overlap_area(r_a if avoiding else r_b, _living_tag_rects)
			if avoiding:
				pos_b = pos_a
		var side: bool = flip != avoiding
		if Tuning.pip_tag_dwell_s > 0.0:   # WK-223: the drawn side keeps its dwell whatever rule asked for the change
			var want: bool = side
			side = _dwell(i, pip, want, sp, dn, ph0, vp)
			if side != want:
				_tag_avoid[i] = side != flip   # the avoid state follows the side actually drawn
				_tag_hold[i] = hold0
				pos_b = _carded(pip, dn if side else sp, side, vp)
				if Tuning.pip_tag_avoid:
					var rel_d: Rect2 = _tag_rel(pip, side, 1.0)
					overlap = _overlap_area(Rect2(pos_b + rel_d.position, rel_d.size), _living_tag_rects)
		sp = pos_b
		pip.set_flipped(side)
		var rel: Rect2 = _tag_rel(pip, side, 1.0)
		if not _bubbles_now.is_empty() and _hits_bubble(Rect2(sp + rel.position, rel.size)):
			pip.visible = false   # WK-147: neither side clears the bubble (one cue at a time)
			continue
		if banner.has_area():
			var ph: float = pip.pip_height()
			if banner.intersects(Rect2(sp.x - half_w, sp.y - ph, half_w * 2.0, ph * 2.0)):
				pip.visible = false   # CD2-06: never draw an identity pip over the stage-end banner text
				continue
		# WK-150: a tag that could not clear an earlier one fades to pip_tag_overlap_alpha and draws behind the living tags
		_tag_dim[i] = move_toward(float(_tag_dim[i]), 1.0 if overlap > 0.0 else 0.0, rdelta / maxf(Tuning.pip_tag_dim_fade, 0.01))
		a = lerpf(a, minf(a, Tuning.pip_tag_overlap_alpha), float(_tag_dim[i]))
		# WK-186: a tag drawn over the ball (both sides blocked, or the dwell held it there) fades to pip_tag_ball_alpha meanwhile
		var on_ball: bool = _ball_rect.has_area() and Rect2(sp + rel.position, rel.size).intersects(_ball_rect)   # WK-186
		_ball_dim[i] = move_toward(float(_ball_dim[i]), 1.0 if on_ball else 0.0, rdelta / maxf(Tuning.pip_tag_dim_fade, 0.01))   # WK-186
		a = lerpf(a, minf(a, Tuning.pip_tag_ball_alpha), float(_ball_dim[i]))   # WK-186
		pip.z_index = -1 if float(_tag_dim[i]) > 0.5 else 0
		if a >= Tuning.pip_tag_claim_alpha:
			_living_tag_rects.append(Rect2(sp + rel.position, rel.size))   # later living tags keep clear of this one
		pip.position = sp.round()
		pip.modulate.a = a
		pip.visible = true
		var drawn_r: Rect2 = pip.local_rect()   # WK-220: QA judges the DRAWN tag (rim + pointer, pop scale)
		_qa_row(i, Rect2(pip.position + drawn_r.position, drawn_r.size), side, a)   # WK-220
	var drawn := {}   # WK-220: tags not drawn this frame start fresh (a re-shown tag's side is not a "move")
	for row in _tag_qa:
		drawn[int(row["i"])] = bool(row["s"])
	_qa_side = drawn

## WK-223: the side player i's tag is drawn on this frame, given the side every earlier rule wants (`want`, true = below).
## Inside Tuning.pip_tag_dwell_s after its last change the tag keeps its side unless that side is illegal (safe line, or a
## card / bubble the wanted side clears), or it covers > pip_tag_dwell_escape_cover of another goat's body square after
## pip_tag_dwell_escape_min_s, the other side covers less, and the last change was not itself such an escape.
func _dwell(i: int, pip, want: bool, sp: Vector2, dn: Vector2, ph0: float, vp: Vector2) -> bool:
	var cur: int = int(_dw_side[i])
	if cur >= 0 and want != (cur == 1):
		var cb: bool = cur == 1
		var age: float = _clock - float(_dw_t[i])
		var esc := false
		var cur_ok: bool = _side_legal(pip, cb, sp, dn, ph0, vp)
		var want_ok: bool = _side_legal(pip, want, sp, dn, ph0, vp)
		if cur_ok and not want_ok:
			return cb   # never leave a legal side for a card / safe-line one: it would be forced straight back next frame
		# a forced move (the drawn side became illegal) needs a LEGAL side to go to: two bad sides never ping-pong
		var forced: bool = not cur_ok and want_ok
		if not forced and bool(_dw_soft[i]) and age < Tuning.pip_tag_soft_hold_s:
			return cb   # WK-186b: a soft (arc / ball) move holds its side, the cover escape included
		if not forced and age < Tuning.pip_tag_dwell_s:
			if bool(_dw_esc[i]) or age < Tuning.pip_tag_dwell_escape_min_s:
				return cb
			var c_cur: float = _cover(i, _side_rect(pip, cb, sp, dn, vp))
			if c_cur <= Tuning.pip_tag_dwell_escape_cover or _cover(i, _side_rect(pip, want, sp, dn, vp)) >= c_cur:
				return cb
			esc = true
		_dw_esc[i] = esc
	elif cur >= 0:
		return want
	else:
		_dw_esc[i] = false
	_dw_side[i] = 1 if want else 0
	_dw_t[i] = _clock
	_dw_soft[i] = _soft_mv and cur >= 0   # WK-186b
	return want

## WK-223: a side is legal when the tag fits inside the WK-216 safe lines there and no HUD card / off-screen bubble blocks it.
func _side_legal(pip, below: bool, sp: Vector2, dn: Vector2, ph0: float, vp: Vector2) -> bool:
	var fits: bool = (dn.y + ph0 <= vp.y - _safe.y) if below else (sp.y - ph0 >= _safe.y)
	var rel: Rect2 = _tag_rel(pip, below, 1.0)
	return fits and not _blocked(Rect2((dn if below else sp) + rel.position, rel.size))

## WK-223: player i's tag rect (screen px, card-clamped) on one side of its goat.
func _side_rect(pip, below: bool, sp: Vector2, dn: Vector2, vp: Vector2) -> Rect2:
	var rel: Rect2 = _tag_rel(pip, below, 1.0)
	return Rect2(_carded(pip, dn if below else sp, below, vp) + rel.position, rel.size)

## WK-223: the largest share 0..1 of any OTHER living goat's body square (LivingCues.body_core) that rect `r` covers.
func _cover(i: int, r: Rect2) -> float:
	var c := 0.0
	for k in _cores_now:
		if int(k) != i:
			var core: Rect2 = _cores_now[k]
			c = maxf(c, r.intersection(core).get_area() / maxf(core.get_area(), 1.0))
	return c

## QA (WK-220, gbplay eval / MatchRecorder "tg"): one row per living tag drawn this frame: {i: player idx, s: side (true =
## hangs below its goat), r: rect (screen px), c: the largest share 0..1 of any OTHER living goat's body square (radius x
## zoom) the tag covers, px: px^2 over other goats' body keep-out rects, mv: the tag changed side since last frame, a: alpha,
## arc: px^2 over other goats' shown fuel arc bands, bl: px^2 over the ball's rect, w: on a side change, why the avoid rule moved
## it (_why_now bits; 0 = another rule: safe line / card / bubble / dwell) (WK-186)}.
## `tag_moves` counts every mv (jitter = tag_moves / tag-seconds drawn).
func tag_qa() -> Array:
	return _tag_qa

## WK-244d QA (brief §4.5): one entry per pip {i, team, glyph ("diamond" / "club" / ""), visible (drawn this frame), rect (the TeamMark
## node's drawn screen rect, padding included), glyph_rect (the glyph's own outer box: 21.7 x 28 / 23.8 x 28 at scale 1), rim (the drawn
## TeamRim rect), pip_a (the tag's alpha), alpha (the mark's rendered alpha = min(1, pip_a x lift)), cap_side, scale}. [] outside sports.
func wk244d_marks() -> Array:
	var out: Array = []
	var cfg = _match.get("_config") if _match != null else null
	if cfg == null or not SportsMode.is_sports_mode(cfg.mode_id):
		return out
	var lift: float = Tuning.wk244d_mark_alpha_floor / maxf(Tuning.pip_idle_alpha, 0.01)
	for i in range(_pips.size()):
		var pip = _pips[i]
		if not is_instance_valid(pip):
			continue
		var mk: TextureRect = pip.team_mark()
		var r: Rect2 = mk.get_global_rect()
		var k: float = r.size.y / maxf(mk.size.y, 0.01)   # drawn px per pip-local px (pip scale x canvas)
		var gsz: Vector2 = (pip.team_mark_glyph_px() as Vector2) * k   # the glyph's outer box, centred in the rect (tools/art_team_marks.py)
		var rim: Control = pip.get_node("TeamRim")
		var pa: float = clampf(float(pip.modulate.a), 0.0, 1.0)
		out.append({"i": i, "team": int(pip.team()), "glyph": str(pip.team_mark_glyph()), "visible": mk.is_visible_in_tree(),
			"rect": r, "glyph_rect": Rect2(r.get_center() - gsz * 0.5, gsz), "rim": rim.get_global_rect(),
			"pip_a": snappedf(pa, 0.001), "alpha": snappedf(minf(1.0, pa * lift), 0.001) if mk.visible else 0.0,
			"cap_side": int(pip.cap_side()), "scale": snappedf(k, 0.001)})
	return out

## WK-244d QA: flip the TEAM MARK on / off live (blind-run arm 0 vs arm M on the same paused frame) and re-apply it to every live pip.
func wk244d_set(on: bool) -> void:
	Tuning.wk244d_team_mark = on
	for pip in _pips:
		if is_instance_valid(pip):
			pip.refresh_team_mark()

func _qa_row(i: int, r: Rect2, side: bool, a: float) -> Dictionary:
	var cover := 0.0
	var px := 0.0
	for k in _cores_now:
		if int(k) == i:
			continue
		var core: Rect2 = _cores_now[k]
		cover = maxf(cover, r.intersection(core).get_area() / maxf(core.get_area(), 1.0))
		px += r.intersection(_bodies_now[k] as Rect2).get_area()
	var arc_px := 0.0   # WK-186: px^2 over other goats' shown arc bands
	for k in _arcs_now:
		if int(k) != i:
			arc_px += r.intersection(_arcs_now[k] as Rect2).get_area()
	var ball_px: float = r.intersection(_ball_rect).get_area() if _ball_rect.has_area() else 0.0   # WK-186: px^2 over the ball
	var mv: bool = _qa_side.has(i) and bool(_qa_side[i]) != side
	if mv:
		tag_moves += 1
	var why: int = int(_why_now.get(i, 0)) if mv else 0   # WK-186 QA
	var row := {"i": i, "s": side, "r": r, "c": snappedf(cover, 0.001), "px": snappedf(px, 1.0), "mv": mv,
		"a": snappedf(a, 0.01), "arc": snappedf(arc_px, 1.0), "bl": snappedf(ball_px, 1.0), "w": why}   # WK-186: arc / bl / why
	if i < _pips.size():   # WK-245 QA (M10): team + the side its cap is drawn on (-1 left / 1 right / 0 none)
		row["tm"] = int(_teams[i])
		row["cp"] = int(_pips[i].cap_side())
	_tag_qa.append(row)
	return row

## WK-220: the cost of putting player i's tag at `r`: px^2 over the living tags placed earlier this frame (r grown by
## `tag_grow`) + Tuning.pip_tag_body_cost x px^2 over every OTHER living goat's body keep-out (r grown by `body_grow`).
## With pip_tag_body_avoid off this is exactly the WK-150 tag-only overlap.
## WK-223 `ahead` (the return test): each other goat's keep-out is swept (bounding box) from now to Tuning.pip_tag_lookahead_s
## ahead along its screen velocity relative to the tag's goat.
func _side_cost(i: int, r: Rect2, tag_grow: float, body_grow: float, ahead := false, soft := true) -> float:
	var c: float = _overlap_area(r.grow(tag_grow), _living_tag_rects)
	if Tuning.pip_tag_body_avoid:
		var rb: Rect2 = r.grow(body_grow)
		var la: float = Tuning.pip_tag_lookahead_s if ahead else 0.0
		var v_own: Vector2 = _vel_now.get(i, Vector2.ZERO)
		for k in _bodies_now:
			if int(k) != i:
				var kr: Rect2 = _bodies_now[k]
				if la > 0.0:
					var dv: Vector2 = (_vel_now.get(k, Vector2.ZERO) as Vector2) - v_own
					kr = kr.merge(Rect2(kr.position + dv * la, kr.size))   # WK-223: where it will be while the tag dwells
				c += rb.intersection(kr).get_area() * Tuning.pip_tag_body_cost
	if soft:   # WK-186
		c += _soft_cost(i, r.grow(body_grow), Tuning.pip_tag_lookahead_s if ahead else 0.0)
	return c

## WK-186: the soft part of the side cost at `rg`: other goats' SHOWN fuel arc bands (they ride their goat: same WK-223 look-ahead
## sweep over `la2` s) x pip_tag_arc_cost + the ball keep-out (also swept) x pip_tag_ball_cost.
func _soft_cost(i: int, rg: Rect2, la2: float) -> float:
	var c := 0.0
	var v_i: Vector2 = _vel_now.get(i, Vector2.ZERO)
	if Tuning.pip_tag_arc_avoid:
		for k in _arcs_now:
			if int(k) != i:
				var ar: Rect2 = _arcs_now[k]
				if la2 > 0.0:
					ar = ar.merge(Rect2(ar.position + ((_vel_now.get(k, Vector2.ZERO) as Vector2) - v_i) * la2, ar.size))
				c += rg.intersection(ar).get_area() * Tuning.pip_tag_arc_cost
	if Tuning.pip_tag_ball_avoid and _ball_keep.has_area():
		var bk: Rect2 = _ball_keep
		if la2 > 0.0:
			bk = bk.merge(Rect2(bk.position + (_ball_vel - v_i) * la2, bk.size))
		c += rg.intersection(bk).get_area() * Tuning.pip_tag_ball_cost
	return c

## WK-186b: may a soft (arc / ball) move take player i's tag to `r`? With Tuning.pip_tag_soft_move_ahead only when no other goat
## is heading into it over the WK-223 look-ahead (bodies swept by relative screen velocity): the move must be able to hold.
func _soft_dest_ok(i: int, r: Rect2) -> bool:
	return not Tuning.pip_tag_soft_move_ahead or _side_cost(i, r, 0.0, 0.0, true, false) <= 0.0

## WK-186 QA: what rect `r` (a side player i's tag is leaving) overlaps: 1 an earlier tag (+gap), 2 another goat's body keep-out,
## 4 another goat's shown arc band, 8 the ball keep-out.
func _why_bits(i: int, r: Rect2, g: float) -> int:
	var w: int = 1 if _overlap_area(r.grow(g), _living_tag_rects) > 0.0 else 0
	for k in _bodies_now:
		if int(k) != i and r.intersects(_bodies_now[k] as Rect2):
			w |= 2
	for k in _arcs_now:
		if int(k) != i and r.intersects(_arcs_now[k] as Rect2):
			w |= 4
	if _ball_keep.has_area() and r.intersects(_ball_keep):
		w |= 8
	return w

## WK-186: this frame's ball screen rect (+ the margin keep-out and its screen velocity). Sports only (the live stage ball).
func _ball_screen(cam_center: Vector2, z: float, vp: Vector2) -> void:
	var cfg = _match.get("_config")
	if cfg == null or not SportsMode.is_sports_mode(cfg.mode_id):
		return
	var mode = _match.get("_mode")
	if mode == null:
		return
	var b: Variant = mode.get("_ball")
	if b == null or not is_instance_valid(b) or not (b is Node2D) or not (b as Node2D).is_visible_in_tree():
		return
	var bn: Node2D = b
	var brv: Variant = bn.get("radius")
	var br: float = (float(brv) if brv != null else 60.0) * maxf(z, 0.01)
	var bc: Vector2 = (bn.global_position - cam_center) * z + vp * 0.5
	_ball_rect = Rect2(bc - Vector2(br, br), Vector2(br, br) * 2.0)
	_ball_keep = _ball_rect.grow(Tuning.pip_tag_ball_margin_px)
	var lv: Variant = bn.get("linear_velocity")
	_ball_vel = (lv as Vector2) * z if lv is Vector2 else Vector2.ZERO

## WK-157 (CD4-07d): Sports and Trials own their end screen inside the mode HUD (SportsHUD / TrialsHUD `_victory`, a
## higher CanvasLayer), not PartyMatch._victory, so a live "P1" tag kept drawing through the scrim above the stats panel.
func _hud_end_screen_up() -> bool:
	var hud = _match.get("_hud")
	if hud == null or not is_instance_valid(hud) or not (hud is Node):
		return false
	var hv: Variant = (hud as Node).get("_victory")
	if hv == null or not is_instance_valid(hv) or not (hv is CanvasLayer):
		return false
	return (hv as CanvasLayer).visible

## WK-35 / CD2-06: the HUD's live centre banner in screen space (every mode HUD has Root/CenterC/CenterBox), padded;
## an empty Rect2 when no banner is up.
func _banner_rect() -> Rect2:
	var hud = _match.get("_hud")
	if hud == null or not is_instance_valid(hud) or not (hud is Node):
		return Rect2()
	var box := (hud as Node).get_node_or_null("Root/CenterC/CenterBox") as Control
	if box == null or not box.is_visible_in_tree() or box.modulate.a < 0.05:
		return Rect2()
	return box.get_global_rect().grow(14.0)

## WK-37: the GhostDirector's ghost for player i (null when ghosts are OFF / none).
func _ghost_of(i: int):
	var gd = _match.get("_ghost_dir")
	if gd == null or not is_instance_valid(gd):
		return null
	return gd.ghost_for(i)

## WK-37d: dress / undress a pip as a ghost tag. Smaller = ghost_pip_scale (the 30 px label lands on the 28 px WK-18
## floor; the CPU sub-line is bumped 28 -> 30 first so it lands on 28 too); behind every living pip (z -1).
func _set_ghost_mode(i: int, pip, on: bool) -> void:
	if bool(_ghost_mode[i]) == on:
		if on:
			pip.scale = Vector2.ONE * Tuning.ghost_pip_scale
		return
	_ghost_mode[i] = on
	var sub := pip.get_node("Tab/Box/Sub") as Label
	var tw = pip.get("_pop_tw")
	if tw != null and (tw as Tween).is_valid():
		(tw as Tween).kill()
	# WK-37e (art grade 2026-11-15 FIX 1): a ghost tag is ALWAYS the human tag style — goat-colour fill, cream theme type +
	# outline, chocolate pointer, NAME only. The CPU dark plate + "CPU" line made a dead bot the most-labelled thing on
	# screen (and chocolate = alive/touchable, brief §0). Undress re-runs the normal setup, so the living CPU intro pip is
	# byte-for-byte unchanged. The CPU line is hidden on ghosts, so no sub-font bump is needed (label 30 x 0.9333 = 28 px).
	var cpu: bool = not _match.is_human_player(i)
	var label := pip.get_node("Tab/Box/Label") as Label
	(pip.get_node("Tab") as Control).remove_theme_stylebox_override("panel")
	label.remove_theme_color_override("font_color")
	sub.add_theme_font_size_override("font_size", 28)
	if on:
		pip.setup(_match.player_name(i), _match.player_color(i), false, "")
		pip.z_index = -1
		pip.scale = Vector2.ONE * Tuning.ghost_pip_scale
		pip.modulate.a = 0.0
		_ghost_flip[i] = false
	else:
		pip.setup(_match.player_name(i), _match.player_color(i), cpu, "CPU" if cpu else "")
		pip.z_index = 0
		pip.scale = Vector2.ONE
	pip.call_deferred("_layout")

## Living goats' keep-out rects in screen px: body (+ horns / flame) and the head zone where their own pip sits.
func _living_rects(cam_center: Vector2, z: float, vp: Vector2) -> Array:
	var out: Array = []
	for p in _match.players:
		if not is_instance_valid(p) or p.is_dead() or not p.is_visible_in_tree():
			continue
		var c: Vector2 = (p.global_position - cam_center) * z + vp * 0.5
		var rv: Variant = p.get("_radius")
		var h: float = (float(rv) if rv != null else 44.0) * z * 1.35 + 8.0
		out.append(Rect2(c.x - h, c.y - h - 56.0, h * 2.0, h * 2.0 + 56.0))
	return out

func _overlap_area(r: Rect2, rects: Array) -> float:
	var a := 0.0
	for o in rects:
		a += r.intersection(o as Rect2).get_area()
	return a

func _place_ghost_pip(i: int, pip, g, cam_center: Vector2, z: float, vp: Vector2, frame: Rect2) -> void:
	var centre: Vector2 = (g.global_position - cam_center) * z + vp * 0.5
	if not frame.has_point(centre):
		pip.visible = false
		return
	var full: bool = g.age < Tuning.ghost_pip_full_time or g.moved_after_idle > 0.0
	var a: float = Tuning.ghost_pip_full_alpha if full else Tuning.ghost_pip_dim_alpha
	var lift: float = 44.0 * Tuning.ghost_scale * Tuning.pip_head_clearance
	var k: float = Tuning.ghost_pip_scale
	var w: float = pip.tab_width() * k
	var h: float = pip.pip_height() * k
	var above: Vector2 = (g.global_position + Vector2(0.0, -lift) - cam_center) * z + vp * 0.5 - Vector2(0.0, Tuning.pip_screen_gap)
	var below: Vector2 = (g.global_position + Vector2(0.0, lift) - cam_center) * z + vp * 0.5 + Vector2(0.0, Tuning.pip_screen_gap)
	above.x = clampf(above.x, _safe.x + w * 0.5, vp.x - _safe.x - w * 0.5)   # WK-216: inside the side safe line
	below.x = above.x
	var r_up := Rect2(above.x - w * 0.5, above.y - h, w, h)
	var r_dn := Rect2(below.x - w * 0.5, below.y, w, h)
	var rects: Array = _living_rects(cam_center, z, vp) + _ghost_tag_rects + _cards_now   # WK-37e FIX 3 + WK-146 cards
	var o_up: float = _overlap_area(r_up, rects) if above.y - h >= _safe.y else INF   # WK-216
	var o_dn: float = _overlap_area(r_dn, rects) if below.y + h <= vp.y - _safe.y else INF   # WK-216
	# hysteresis: keep the current side while it is clear; otherwise take the clear side; otherwise the lesser overlap,
	# faded to ghost_pip_near_alpha (it never covers a living goat at a readable alpha)
	var flip: bool = bool(_ghost_flip[i])
	var o_cur: float = o_dn if flip else o_up
	var o_alt: float = o_up if flip else o_dn
	if o_cur > 0.0 and o_alt < o_cur:
		flip = not flip
	_ghost_flip[i] = flip
	var pos: Vector2 = below if flip else above
	var rel: Rect2 = _tag_rel(pip, flip, k)
	if not _cards_now.is_empty():
		pos = _clamp_out_of_cards(pos, rel, vp)   # WK-146: an edge-clamped ghost tag never sits on a HUD card
	var r_fin := Rect2(pos + rel.position, rel.size)
	# the near-fade is judged on the FINAL (card-clamped) rect against living goats + earlier tags only: a card is
	# handled by the clamp, so a tag that cleared it stays at its readable alpha (WK-146)
	if _overlap_area(r_fin, _living_rects(cam_center, z, vp) + _ghost_tag_rects) > 0.0:
		a = minf(a, Tuning.ghost_pip_near_alpha)
	# WK-37d + CD2-06: the HUD centre banner ("TWO LEFT!", "FIRST BLOOD", the stage-end line) owns its rect in ANY
	# state — a ghost tag (lower priority than a living pip) under it is hidden, not drawn through the banner text.
	var bn: Rect2 = _banner_rect()
	if bn.has_area() and bn.intersects(r_fin):
		pip.visible = false
		return
	# WK-37e FIX 2: while this ghost's own "BAAA!" word is up, its tag fades out (the owner-tinted burst carries identity
	# for its 0.7 s) and fades back with the same step when the word ends — no double text through the bubble.
	var gd = _match.get("_ghost_dir")
	if gd != null and is_instance_valid(gd) and gd.has_method("word_active") and gd.word_active(i):
		a = 0.0
	if a > 0.0:
		_ghost_tag_rects.append(r_fin)   # FIX 3: later tags keep clear (a faded tag claims no room)
	pip.set_flipped(flip)
	pip.position = pos.round()
	pip.modulate.a = move_toward(pip.modulate.a if pip.visible else 0.0, a, 0.08)
	pip.visible = true

## Alpha for one pip this frame. Persistent pips (humans; WK-119 sports CPUs) never drop below `idle`; other bots
## fade to 0 after the intro.
func _alpha(persist: bool, intro: bool, fight: bool, since_go: float, hold: float, idle: float) -> float:
	var settled: float = idle if persist else 0.0
	var base: float = settled
	if intro:
		base = 1.0
	elif fight:
		var k: float = clampf((since_go - Tuning.pip_intro_linger) / maxf(Tuning.pip_fade, 0.01), 0.0, 1.0)
		base = lerpf(1.0, settled, k)
	if not persist:
		return base
	var h: float = clampf(hold / maxf(Tuning.pip_fade, 0.01), 0.0, 1.0)
	return maxf(base, lerpf(idle, 1.0, h))

# ------------------------------------------------------------------ WK-146 / WK-147 keep-outs

## A tag's rect relative to its origin (the pointer tip) for a side, at scale k: above = hangs up, flipped = hangs down.
func _tag_rel(pip, flipped: bool, k: float) -> Rect2:
	var w: float = pip.tab_width() * k
	var h: float = pip.pip_height() * k
	return Rect2(-w * 0.5, 0.0 if flipped else -h, w, h)

## WK-146: the HUD's visible corner cards (MatchHUD / TrialsHUD `_cards`), grown by pip_card_gap. Sports has none.
func _card_rects() -> Array:
	var out: Array = []
	var hud = _match.get("_hud")
	if hud == null or not is_instance_valid(hud):
		return out
	var cards: Variant = hud.get("_cards")
	if not (cards is Array):
		return out
	for c in (cards as Array):
		if c is Control and is_instance_valid(c) and (c as Control).is_visible_in_tree():
			# WK-31: a MatchHUD card's rect includes its stock tab / danger sticker when they show
			var cr: Rect2 = (c as Control).call("hud_rect") if (c as Control).has_method("hud_rect") else (c as Control).get_global_rect()
			out.append(cr.grow(Tuning.pip_card_gap))
	return out

## WK-147: this frame's off-screen bubbles (EdgeIndicators) as screen circles, grown by pip_bubble_gap.
func _bubble_list() -> Array:
	var out: Array = []
	var ei = _match.get("_edge_indicators")
	if ei == null or not is_instance_valid(ei):
		return out
	var list: Variant = ei.get("bubbles")
	if not (list is Array):
		return out
	for b in (list as Array):
		if b is Dictionary:
			var bd: Dictionary = b
			out.append({"c": bd["c"], "r": float(bd["r"]) * float(bd.get("pop", 1.0)) + Tuning.pip_bubble_gap})
	return out

func _hits_bubble(r: Rect2) -> bool:
	for b in _bubbles_now:
		var c: Vector2 = b["c"]
		var q := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
		if q.distance_to(c) < float(b["r"]):
			return true
	return false

## WK-150: a living tag's origin for one side after the WK-146 card clamp (the card is one more screen edge).
func _carded(pip, origin: Vector2, flipped: bool, vp: Vector2) -> Vector2:
	if _cards_now.is_empty():
		return origin
	return _clamp_out_of_cards(origin, _tag_rel(pip, flipped, 1.0), vp)

func _blocked(r: Rect2) -> bool:
	for c in _cards_now:
		if r.intersects(c as Rect2):
			return true
	return _hits_bubble(r)

## WK-146: move a tag (origin `pos`, relative rect `rel`) out of every card it overlaps, by the shorter inward push
## (toward the screen centre, horizontal or vertical): the HUD card acts as one more screen edge.
func _clamp_out_of_cards(pos: Vector2, rel: Rect2, vp: Vector2) -> Vector2:
	for c in _cards_now:
		var cr: Rect2 = c
		var r := Rect2(pos + rel.position, rel.size)
		if not r.intersects(cr):
			continue
		var dx: float = (cr.end.x - r.position.x) if cr.get_center().x < vp.x * 0.5 else -(r.end.x - cr.position.x)
		var dy: float = (cr.end.y - r.position.y) if cr.get_center().y < vp.y * 0.5 else -(r.end.y - cr.position.y)
		if absf(dx) < absf(dy):
			pos.x += dx
		else:
			pos.y += dy
	return pos

# ------------------------------------------------------------------ WK-245 name tags v2 (head-locked)

func _v2_fresh() -> Dictionary:
	return {"o": Vector2.ZERO, "ov": Vector2.ZERO, "th": 0.0, "thv": 0.0, "live": false, "dir": 0, "ldir": 1,
		"cv": false, "cvt": 0.0, "cvk": 0.0, "sf": false, "sft": 0.0, "sfk": 0.0, "bu": false, "buk": 0.0,
		"loud": 0.0, "louda": 0.0, "hid": false, "lift": 0.0, "ad": -1.0}

## WK-245: player i's credited raw kills so far (Brawl KO credit; 0 elsewhere).
func _v2_kill_count(i: int) -> int:
	var rk: Variant = _match.get("raw_kills") if _match != null else null
	if rk is Array and i < (rk as Array).size():
		return int((rk as Array)[i])
	return 0

## WK-245 (spec §4.3 credit pop): the goal scorer (not an own goal) goes LOUD with the spawn pop.
func _v2_on_goal(_team: int, scorer, own_goal: bool) -> void:
	if own_goal or scorer == null or not is_instance_valid(scorer):
		return
	var i: int = _owners.find(scorer)
	if i >= 0:
		_v2_credit(i)

func _v2_credit(i: int) -> void:
	if i < 0 or i >= _v2s.size():
		return
	var st: Dictionary = _v2s[i]
	st["loud"] = Tuning.tag_v2_credit_s + Tuning.pip_fade
	if is_instance_valid(_pips[i]):
		_pips[i].pop()

## WK-245: one frame of v2 tags. Pass 1 = home + ceiling orbit target per drawn living tag; pass 2 = row slide (tag vs tag);
## pass 3 = spring, pose, alpha modifiers (COVER / SOFT / BURIED), QA row. Ghost tags: home + orbit + spring, near-living fade.
func _v2_frame(_rdelta: float, tdelta: float, active: bool, vp: Vector2, frame: Rect2, cam_center: Vector2, z: float,
		since_go: float, intro: bool, fight: bool, banner: Rect2) -> void:
	for ki in range(mini(_v2_kills.size(), _pips.size())):   # Brawl KO credit: PartyMatch.raw_kills rose
		var kc: int = _v2_kill_count(ki)
		if kc > int(_v2_kills[ki]):
			_v2_credit(ki)
		_v2_kills[ki] = kc
	var ceil_rects: Array = _v2_ceiling_rects(vp) if active else []
	var ents: Array = []
	for i in range(_pips.size()):
		var pip = _pips[i]
		var p = _owners[i]
		var st: Dictionary = _v2s[i]
		var alive: bool = active and is_instance_valid(p) and not p.is_dead() and p.is_visible_in_tree()
		if not alive:
			if bool(_shown[i]):   # the frame it died: a respawned goat's tag starts fresh at its target (no slide-in)
				_v2s[i] = _v2_fresh()
				st = _v2s[i]
			_shown[i] = false
			var g = _ghost_of(i) if active and fight else null
			if g != null and not g.frozen:
				_set_ghost_mode(i, pip, true)
				_v2_place_ghost(i, pip, g, cam_center, z, vp, frame, tdelta, ceil_rects)
			else:
				pip.visible = false
			continue
		_set_ghost_mode(i, pip, false)
		var human: bool = _match.is_human_player(i)
		var persist: bool = human or (int(_teams[i]) >= 0 and Tuning.sports_cpu_pip_persist)
		if not _shown[i]:
			_shown[i] = true
			_hold[i] = Tuning.pip_full_hold + Tuning.pip_fade
			pip.pop()
			st["live"] = false
			st["hid"] = false
		_hold[i] = maxf(0.0, float(_hold[i]) - tdelta)   # timers step <= pip_tag_timer_max_step per frame (a hit-stop's first rdelta spikes ~0.67 s)
		st["loud"] = maxf(0.0, float(st["loud"]) - tdelta)
		var centre: Vector2 = (p.global_position - cam_center) * z + vp * 0.5
		var edge_ind = _match.get("_edge_indicators")
		var bubbled: bool = edge_ind != null and is_instance_valid(edge_ind) and edge_ind.has_method("is_bubbled") and edge_ind.is_bubbled(p)
		if not frame.has_point(centre) or bubbled:
			pip.visible = false   # off-screen: the edge chevron / bubble is the cue (one cue at a time)
			st["hid"] = true
			st["live"] = false
			continue
		if bool(st["hid"]):   # back from an off-screen bubble: LOUD for tag_v2_reentry_s, no pop
			st["hid"] = false
			st["loud"] = maxf(float(st["loud"]), Tuning.tag_v2_reentry_s + Tuning.pip_fade)
		var a: float = _alpha(persist, intro, fight, since_go, float(_hold[i]),
			Tuning.pip_idle_alpha if human else Tuning.sports_cpu_pip_alpha)
		# LOUD boost (credit / re-entry): full alpha while loud > pip_fade, then the pip_fade tail; slewed (never a 1-frame jump)
		var boost: float = clampf(float(st["loud"]) / maxf(Tuning.pip_fade, 0.01), 0.0, 1.0)
		st["louda"] = move_toward(float(st["louda"]), boost, tdelta * Tuning.tag_v2_alpha_slew)
		a = maxf(a, float(st["louda"]))
		if a <= 0.01:
			pip.visible = false
			st["live"] = false
			continue
		var rv: Variant = p.get("_radius")
		var r_s: float = (float(rv) if rv != null else 44.0) * z
		var t0: Vector2 = centre - Vector2(0.0, r_s * Tuning.pip_head_clearance + Tuning.pip_screen_gap)
		var w: float = pip.tab_width()
		var th: float = pip.tab_height()
		var home_c: Vector2 = t0 + Vector2(0.0, PIP_SCRIPT.TAB_BOTTOM - th * 0.5)
		var orb: Array = _v2_orbit(st, centre, r_s, home_c, w, th, vp, ceil_rects)
		ents.append({"i": i, "c": centre, "t0": t0, "home": home_c, "tgt": orb[0], "theta": float(orb[1]), "w": w, "h": th,
			"human": human, "a": a, "r_s": r_s, "bu": false})
	_v2_rows(ents)
	for e in ents:
		_v2_draw(e, tdelta, vp, banner)

## WK-245 (spec §4.2.2): the tab-centre target on an ellipse round the goat centre `c`: θ = the smallest angle in [0°, 90°]
## whose tab top clears the ceiling C (TV safe line + every top HUD keep-out over the tab's x range). Direction = towards
## screen centre, latched while θ > 0 (released under tag_v2_orbit_release_deg). Returns [target centre, θ rad].
func _v2_orbit(st: Dictionary, c: Vector2, r_s: float, home_c: Vector2, w: float, th: float, vp: Vector2, ceil_rects: Array) -> Array:
	var ry: float = maxf(c.y - home_c.y, 1.0)
	var rx: float = r_s * 1.1 + Tuning.tag_v2_orbit_gap_px + w * 0.5
	var hx: float = clampf(home_c.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	var ceil_y: float = _v2_ceiling(hx - w * 0.5, hx + w * 0.5, vp, ceil_rects)
	var q: float = (c.y - th * 0.5 - ceil_y) / ry
	var theta: float = acos(clampf(q, 0.0, 1.0))
	var rel: float = deg_to_rad(Tuning.tag_v2_orbit_release_deg)
	var dir: int = int(st["dir"])
	if dir == 0 and theta > 0.0001:
		dir = 1 if c.x <= vp.x * 0.5 else -1
	elif dir != 0 and theta < rel:
		dir = 0
	st["dir"] = dir
	var d: int = dir if dir != 0 else (1 if c.x <= vp.x * 0.5 else -1)
	if theta > 0.0001:
		st["ldir"] = d
	var tc := Vector2(c.x + float(d) * rx * sin(theta), c.y - ry * cos(theta))
	if q < 0.0:
		tc.y = ceil_y + th * 0.5   # even 90° is above the ceiling: beside the goat, top on C
	if theta > 0.0001:
		# a wide tab's inner corner cuts into the head between 0° and 90° on the bare ellipse (a 171 px CPU tab at 56° covered
		# the head and swallowed its own tail): slide it out sideways until it clears the body art (1.1 r) + the orbit gap
		var rb: float = r_s * 1.1 + Tuning.tag_v2_orbit_gap_px
		var y0: float = tc.y - th * 0.5
		var y1: float = tc.y + th * 0.5
		var dy: float = 0.0 if (c.y >= y0 and c.y <= y1) else minf(absf(c.y - y0), absf(c.y - y1))
		if dy < rb:
			var bx: float = sqrt(rb * rb - dy * dy)
			if d < 0:
				tc.x = minf(tc.x, c.x - bx - w * 0.5)
			else:
				tc.x = maxf(tc.x, c.x + bx + w * 0.5)
	return [tc, theta]

## WK-245: top HUD keep-outs for the ceiling: the corner cards (already grown by pip_card_gap) + the sports score bug.
func _v2_ceiling_rects(vp: Vector2) -> Array:
	var out: Array = []
	for c in _cards_now:
		var cr: Rect2 = c
		if cr.get_center().y < vp.y * 0.5:
			out.append(cr)
	var hud = _match.get("_hud")
	if hud != null and is_instance_valid(hud) and hud is Node:
		var chip: Variant = (hud as Node).get("_chip")
		if chip is Control and is_instance_valid(chip) and (chip as Control).is_visible_in_tree():
			out.append((chip as Control).get_global_rect().grow(Tuning.pip_card_gap))
	return out

func _v2_ceiling(x0: float, x1: float, _vp: Vector2, ceil_rects: Array) -> float:
	var c: float = _safe.y
	for r in ceil_rects:
		var cr: Rect2 = r
		if cr.position.x < x1 and cr.end.x > x0:
			c = maxf(c, cr.end.y)
	return c

## WK-245 (spec §4.2.1): row slide. Tags whose target rects (grown by gap / 2) overlap in y by >= tag_v2_row_overlap_px share a
## row; in a row, keep the left-to-right order (dead-band) and pack: each cluster of touching tags is centred on the mean of its
## members' targets (min total displacement), each |dx| <= min(slide max, tab_w / 2 - tail inset). Still overlapping -> the
## lower-priority tag (CPU before human, higher seat before lower) is buried.
func _v2_rows(ents: Array) -> void:
	var n: int = ents.size()
	if n == 0:
		_v2_order.clear()
		return
	var by_i := {}
	for k in range(n):
		by_i[int(ents[k]["i"])] = k
	var order: Array = []
	for pi in _v2_order:
		if by_i.has(int(pi)):
			order.append(int(pi))
	for k in range(n):
		var pi2: int = int(ents[k]["i"])
		if not order.has(pi2):
			var x2: float = (ents[k]["c"] as Vector2).x
			var at: int = order.size()
			for j in range(order.size()):
				if (ents[by_i[order[j]]]["c"] as Vector2).x > x2:
					at = j
					break
			order.insert(at, pi2)
	var db: float = Tuning.tag_v2_order_deadband_px
	for _pass in range(order.size()):
		var swapped := false
		for j in range(order.size() - 1):
			var xa: float = (ents[by_i[order[j]]]["c"] as Vector2).x
			var xb: float = (ents[by_i[order[j + 1]]]["c"] as Vector2).x
			if xa - xb > db:
				var tmp: int = order[j]
				order[j] = order[j + 1]
				order[j + 1] = tmp
				swapped = true
		if not swapped:
			break
	_v2_order = order
	# rows: union-find on y overlap of the grown target rects
	var gap: float = Tuning.tag_v2_tag_gap_px
	var parent: Array = []
	for k in range(n):
		parent.append(k)
	var rects: Array = []
	for e in ents:
		rects.append(_v2_rect(e["tgt"], float(e["w"]), float(e["h"])).grow(gap * 0.5))
	for a in range(n):
		for b in range(a + 1, n):
			var ra: Rect2 = rects[a]
			var rb: Rect2 = rects[b]
			var oy: float = minf(ra.end.y, rb.end.y) - maxf(ra.position.y, rb.position.y)
			if oy >= Tuning.tag_v2_row_overlap_px:
				var pa: int = _uf_find(parent, a)
				var pb: int = _uf_find(parent, b)
				if pa != pb:
					parent[pb] = pa
	var rows := {}
	for pi3 in order:
		var k3: int = by_i[pi3]
		var root: int = _uf_find(parent, k3)
		if not rows.has(root):
			rows[root] = []
		(rows[root] as Array).append(k3)
	for root in rows:
		var mem: Array = rows[root]
		if mem.size() < 2:
			continue
		_v2_pack(ents, mem, gap)

func _uf_find(parent: Array, k: int) -> int:
	while int(parent[k]) != k:
		parent[k] = parent[int(parent[k])]
		k = int(parent[k])
	return k

func _v2_rect(c: Vector2, w: float, h: float) -> Rect2:
	return Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h))

## WK-245: 1-D cluster packing of one row (members in left-to-right order), then the slide limits, then burial.
func _v2_pack(ents: Array, mem: Array, gap: float) -> void:
	var blocks: Array = []   # {first, last, b (centre of the first member), sum, cnt}
	var s_off: Array = []    # each member's centre offset from the block's first member (set when merged)
	for m in range(mem.size()):
		s_off.append(0.0)
	for m in range(mem.size()):
		var e: Dictionary = ents[mem[m]]
		blocks.append({"first": m, "last": m, "sum": (e["tgt"] as Vector2).x, "cnt": 1})
		while blocks.size() >= 2:
			var cur: Dictionary = blocks[blocks.size() - 1]
			var prv: Dictionary = blocks[blocks.size() - 2]
			var prv_b: float = float(prv["sum"]) / float(prv["cnt"])
			var cur_b: float = float(cur["sum"]) / float(cur["cnt"])
			var prv_end: float = prv_b + float(s_off[int(prv["last"])]) + float(ents[mem[int(prv["last"])]]["w"]) * 0.5
			var cur_start: float = cur_b - float(ents[mem[int(cur["first"])]]["w"]) * 0.5
			if prv_end + gap <= cur_start:
				break
			# merge cur into prv: cur's members sit after prv's last, each at its packed offset
			var base: float = float(s_off[int(prv["last"])]) + float(ents[mem[int(prv["last"])]]["w"]) * 0.5 + gap \
				+ float(ents[mem[int(cur["first"])]]["w"]) * 0.5
			var add_sum := 0.0
			for q in range(int(cur["first"]), int(cur["last"]) + 1):
				s_off[q] = base + float(s_off[q])
				add_sum += (ents[mem[q]]["tgt"] as Vector2).x - float(s_off[q])
			prv["sum"] = float(prv["sum"]) + add_sum
			prv["cnt"] = int(prv["cnt"]) + int(cur["cnt"])
			prv["last"] = cur["last"]
			blocks.pop_back()
	for blk in blocks:
		var b0: float = float(blk["sum"]) / float(blk["cnt"])
		for q in range(int(blk["first"]), int(blk["last"]) + 1):
			var e2: Dictionary = ents[mem[q]]
			var tg: Vector2 = e2["tgt"]
			var lim: float = minf(Tuning.tag_v2_slide_max_px, maxf(float(e2["w"]) * 0.5 - Tuning.tag_v2_tail_inset_px, 0.0))
			var dx: float = clampf(b0 + float(s_off[q]) - tg.x, -lim, lim)
			e2["tgt"] = Vector2(tg.x + dx, tg.y)
	# cannot fit: bury the lower-priority tag of any still-overlapping pair
	for m1 in range(mem.size()):
		for m2 in range(m1 + 1, mem.size()):
			var ea: Dictionary = ents[mem[m1]]
			var eb: Dictionary = ents[mem[m2]]
			var ra: Rect2 = _v2_rect(ea["tgt"], float(ea["w"]), float(ea["h"]))
			var rb: Rect2 = _v2_rect(eb["tgt"], float(eb["w"]), float(eb["h"]))
			if ra.intersection(rb).get_area() > 0.0:
				var lo: Dictionary = eb if _v2_prio(ea) > _v2_prio(eb) else ea
				lo["bu"] = true

## WK-245: tag priority (higher wins a burial): human over CPU, then the lower seat.
func _v2_prio(e: Dictionary) -> int:
	return (1000 if bool(e["human"]) else 0) - int(e["i"])

## WK-245: critically damped step of x toward `target` (exact solution, no overshoot). Returns [x, v].
func _v2_crit(x: float, v: float, target: float, w: float, dt: float) -> Array:
	var e0: float = x - target
	var ex: float = exp(-w * dt)
	var cc: float = v + w * e0
	return [target + (e0 + cc * dt) * ex, (v - w * cc * dt) * ex]

## WK-245: x clamps of a target tab centre: inside the side safe lines; out of a bottom corner card towards screen centre.
func _v2_clamp_x(tc: Vector2, w: float, h: float, vp: Vector2) -> Vector2:
	tc.x = clampf(tc.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	for c in _cards_now:
		var cr: Rect2 = c
		if cr.get_center().y < vp.y * 0.5:
			continue
		if _v2_rect(tc, w, h).intersects(cr):
			tc.x = (cr.end.x + w * 0.5) if cr.get_center().x < vp.x * 0.5 else (cr.position.x - w * 0.5)
	return tc

## WK-245: spring the offset + orbit angle, pose the pip, apply the alpha modifiers, write the QA row.
func _v2_draw(e: Dictionary, tdelta: float, vp: Vector2, banner: Rect2) -> void:
	var i: int = int(e["i"])
	var pip = _pips[i]
	var st: Dictionary = _v2s[i]
	var w: float = float(e["w"])
	var th: float = float(e["h"])
	var home_c: Vector2 = e["home"]
	var c: Vector2 = e["c"]
	var r_s: float = float(e["r_s"])
	var tgt: Vector2 = _v2_clamp_x(e["tgt"], w, th, vp)
	# fallback "lift" (cover_mode 1): a COVER state judged on the un-lifted target raises it above the covered goat
	var lift_dim := false
	if Tuning.tag_v2_cover_mode == 1:
		var lr: Rect2 = _v2_rect(tgt, w, th)
		var cl: float = _cover(i, lr.merge(Rect2(e["t0"] - Vector2(12.0, 4.0), Vector2(24.0, 8.0))))
		_v2_cover_state(st, cl, tdelta)
		var need := 0.0
		if bool(st["cv"]):   # rise until the tab bottom is lift_gap above every covered goat's body keep-out
			for k in _cores_now:
				if int(k) == i or not _bodies_now.has(k):
					continue
				if lr.intersection(_cores_now[k] as Rect2).get_area() > 0.0:
					var ko: Rect2 = _bodies_now[k]
					need = maxf(need, lr.end.y - (ko.position.y - Tuning.tag_v2_lift_gap_px))
		if need > Tuning.tag_v2_lift_max_px:
			lift_dim = true
		st["lift"] = minf(maxf(need, 0.0), Tuning.tag_v2_lift_max_px)
		tgt.y -= float(st["lift"])
	var o_t: Vector2 = tgt - home_c
	var dt: float = minf(tdelta, Tuning.pip_tag_timer_max_step)
	var wsp: float = Tuning.tag_v2_spring_w
	if not bool(st["live"]):
		st["live"] = true
		st["o"] = o_t
		st["ov"] = Vector2.ZERO
		st["th"] = float(e["theta"])
		st["thv"] = 0.0
	else:
		var o: Vector2 = st["o"]
		var ov: Vector2 = st["ov"]
		var sx: Array = _v2_crit(o.x, ov.x, o_t.x, wsp, dt)
		var sy: Array = _v2_crit(o.y, ov.y, o_t.y, wsp, dt)
		st["o"] = Vector2(float(sx[0]), float(sy[0]))
		st["ov"] = Vector2(float(sx[1]), float(sy[1]))
		var sth: Array = _v2_crit(float(st["th"]), float(st["thv"]), float(e["theta"]), wsp, dt)
		st["th"] = float(sth[0])
		st["thv"] = float(sth[1])
	# the screen safe lines hold the DRAWN tab too (a spring lagging a fast goat never crosses them)
	var dc: Vector2 = home_c + (st["o"] as Vector2)
	dc.x = clampf(dc.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	dc.y = maxf(dc.y, _safe.y + th * 0.5)
	st["o"] = dc - home_c
	var o_d: Vector2 = st["o"]
	# tail tip: the head anchor at home; in orbit the head-side point (radius eases r·1.25 + gap -> r·1.1 + 4 by 90°)
	var ths: float = clampf(float(st["th"]), 0.0, PI * 0.5)
	var t0: Vector2 = e["t0"]
	var tip: Vector2 = t0
	if ths > 0.001:
		var r_home: float = c.y - t0.y
		var rad: float = lerpf(r_home, r_s * 1.1 + 4.0, ths / (PI * 0.5))
		tip = c + Vector2(float(st["ldir"]) * sin(ths), -cos(ths)) * rad
	var pos: Vector2 = t0.round()
	pip.position = pos
	pip.set_v2_pose(o_d, tip - pos, float(st["lift"]) > 0.5)
	var lr2: Rect2 = pip.local_rect()
	var drawn: Rect2 = Rect2(pos + lr2.position, lr2.size)
	if not _bubbles_now.is_empty() and _hits_bubble(drawn):
		pip.visible = false   # WK-147: an off-screen bubble owns its rect
		return
	if banner.has_area() and banner.intersects(drawn):
		pip.visible = false   # CD2-06: never over the stage-end banner text
		return
	# alpha modifiers (spec §4.4): judged on the DRAWN tab
	var a: float = float(e["a"])
	var cov: float = _cover(i, drawn)
	if Tuning.tag_v2_cover_mode != 1:
		_v2_cover_state(st, cov, tdelta)
	var arc_px := 0.0
	for k in _arcs_now:
		if int(k) != i:
			arc_px += drawn.intersection(_arcs_now[k] as Rect2).get_area()
	var soft_now: bool = (_ball_rect.has_area() and drawn.intersection(_ball_rect).get_area() > 0.0) or arc_px > Tuning.tag_v2_soft_arc_px2
	if soft_now:
		st["sf"] = true
		st["sft"] = 0.0
	elif bool(st["sf"]):
		if float(st["sft"]) >= Tuning.tag_v2_cover_exit_s:
			st["sf"] = false
		else:
			st["sft"] = float(st["sft"]) + tdelta
	st["bu"] = bool(e["bu"])
	var cv_on: bool = bool(st["cv"]) if Tuning.tag_v2_cover_mode != 1 else lift_dim
	st["cvk"] = _v2_dim_step(float(st["cvk"]), cv_on, a, Tuning.tag_v2_cover_alpha, tdelta)
	st["sfk"] = _v2_dim_step(float(st["sfk"]), bool(st["sf"]), a, Tuning.pip_tag_ball_alpha, tdelta)
	st["buk"] = move_toward(float(st["buk"]), 1.0 if bool(st["bu"]) else 0.0, tdelta / maxf(Tuning.pip_tag_dim_fade, 0.01))
	var a2: float = a
	a2 = lerpf(a2, minf(a2, Tuning.tag_v2_cover_alpha), float(st["cvk"]))
	a2 = lerpf(a2, minf(a2, Tuning.pip_tag_ball_alpha), float(st["sfk"]))
	a2 = lerpf(a2, minf(a2, Tuning.pip_tag_overlap_alpha), float(st["buk"]))
	# draw order (spec §4.5): buried behind; CPU tags; human tags on top, lower seat highest
	if float(st["buk"]) > 0.5:
		pip.z_index = -1
	elif bool(e["human"]):
		pip.z_index = 10 - mini(i, 9)
	else:
		pip.z_index = 0
	# no drawn tag ever changes alpha by >= 0.25 in one frame (spec M9): the final alpha is slew-limited (a fresh / re-shown tag
	# starts at its value; COVER / SOFT / BURIED fades are slower than this anyway)
	if pip.visible and float(st.get("ad", -1.0)) >= 0.0:
		a2 = move_toward(float(st["ad"]), a2, minf(tdelta * Tuning.tag_v2_alpha_slew, Tuning.tag_v2_alpha_step_max))
	st["ad"] = a2
	pip.modulate.a = a2
	pip.visible = true
	var row: Dictionary = _qa_row(i, drawn, false, a2)
	row["o"] = [snappedf(o_d.x, 0.1), snappedf(o_d.y, 0.1)]
	row["h"] = snappedf(th, 0.1)
	row["cv"] = 1 if cv_on else 0
	row["sf"] = 1 if bool(st["sf"]) else 0
	row["bu"] = 1 if bool(st["bu"]) else 0
	row["th"] = snappedf(rad_to_deg(ths), 0.1)
	row["lv"] = snappedf(a, 0.01)   # QA: the level alpha before COVER / SOFT / BURIED (M9 tells modifier jumps from the wall-clock intro fades)

## WK-245: COVER enter / exit hysteresis (enter c >= tag_v2_cover_enter; exit after c < tag_v2_cover_exit for tag_v2_cover_exit_s).
func _v2_cover_state(st: Dictionary, cov: float, tdelta: float) -> void:
	if not bool(st["cv"]):
		if cov >= Tuning.tag_v2_cover_enter:
			st["cv"] = true
			st["cvt"] = 0.0
	elif cov < Tuning.tag_v2_cover_exit:
		if float(st["cvt"]) >= Tuning.tag_v2_cover_exit_s:
			st["cv"] = false
		else:
			st["cvt"] = float(st["cvt"]) + tdelta
	else:
		st["cvt"] = 0.0

## WK-245: a COVER / SOFT dim factor 0..1. Its alpha speed is the one the spec's fade times give over the standard span
## (pip_idle_alpha -> tag_v2_cover_alpha in tag_v2_dim_down_s / _up_s), so a LOUD tag dims in a frame or two more instead of
## jumping >= 0.25 in one frame (spec M9).
func _v2_dim_step(k: float, on: bool, a: float, cap: float, dt: float) -> float:
	var span: float = maxf(a - cap, 0.0)
	var ref: float = maxf(Tuning.pip_idle_alpha - Tuning.tag_v2_cover_alpha, 0.01)
	var lim: float = 1.0 if span <= ref else ref / span
	if on:
		return move_toward(k, 1.0, dt / maxf(Tuning.tag_v2_dim_down_s, 0.01) * lim)
	return move_toward(k, 0.0, dt / maxf(Tuning.tag_v2_dim_up_s, 0.01) * lim)

## WK-245: a ghost tag under v2: same home + orbit + spring (no flip), the near-living fade, banner / BAAA rules unchanged.
func _v2_place_ghost(i: int, pip, g, cam_center: Vector2, z: float, vp: Vector2, frame: Rect2, tdelta: float, ceil_rects: Array) -> void:
	var centre: Vector2 = (g.global_position - cam_center) * z + vp * 0.5
	var st: Dictionary = _v2s[i]
	if not frame.has_point(centre):
		pip.visible = false
		st["live"] = false
		return
	var full: bool = g.age < Tuning.ghost_pip_full_time or g.moved_after_idle > 0.0
	var a: float = Tuning.ghost_pip_full_alpha if full else Tuning.ghost_pip_dim_alpha
	var k: float = Tuning.ghost_pip_scale
	var r_s: float = 44.0 * Tuning.ghost_scale * z
	var t0: Vector2 = centre - Vector2(0.0, r_s * Tuning.pip_head_clearance + Tuning.pip_screen_gap)
	var w: float = pip.tab_width() * k
	var th: float = pip.tab_height() * k
	var home_c: Vector2 = t0 + Vector2(0.0, (PIP_SCRIPT.TAB_BOTTOM - pip.tab_height() * 0.5) * k)
	var orb: Array = _v2_orbit(st, centre, r_s, home_c, w, th, vp, ceil_rects)
	var tgt: Vector2 = _v2_clamp_x(orb[0], w, th, vp)
	var o_t: Vector2 = tgt - home_c
	var dt: float = minf(tdelta, Tuning.pip_tag_timer_max_step)
	if not bool(st["live"]) or not pip.visible:
		st["live"] = true
		st["o"] = o_t
		st["ov"] = Vector2.ZERO
		st["th"] = float(orb[1])
		st["thv"] = 0.0
	else:
		var o: Vector2 = st["o"]
		var ov: Vector2 = st["ov"]
		var sx: Array = _v2_crit(o.x, ov.x, o_t.x, Tuning.tag_v2_spring_w, dt)
		var sy: Array = _v2_crit(o.y, ov.y, o_t.y, Tuning.tag_v2_spring_w, dt)
		st["o"] = Vector2(float(sx[0]), float(sy[0]))
		st["ov"] = Vector2(float(sx[1]), float(sy[1]))
		var sth: Array = _v2_crit(float(st["th"]), float(st["thv"]), float(orb[1]), Tuning.tag_v2_spring_w, dt)
		st["th"] = float(sth[0])
		st["thv"] = float(sth[1])
	var dc: Vector2 = home_c + (st["o"] as Vector2)
	dc.x = clampf(dc.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	dc.y = maxf(dc.y, _safe.y + th * 0.5)
	st["o"] = dc - home_c
	var ths: float = clampf(float(st["th"]), 0.0, PI * 0.5)
	var tip: Vector2 = t0
	if ths > 0.001:
		var rad: float = lerpf(centre.y - t0.y, r_s * 1.1 + 4.0, ths / (PI * 0.5))
		tip = centre + Vector2(float(st["ldir"]) * sin(ths), -cos(ths)) * rad
	var pos: Vector2 = t0.round()
	pip.position = pos
	pip.set_v2_pose((st["o"] as Vector2) / k, (tip - pos) / k, false)
	var lr: Rect2 = pip.local_rect()
	var r_fin := Rect2(pos + lr.position, lr.size)
	if _overlap_area(r_fin, _living_rects(cam_center, z, vp) + _ghost_tag_rects) > 0.0:
		a = minf(a, Tuning.ghost_pip_near_alpha)
	var bn: Rect2 = _banner_rect()
	if bn.has_area() and bn.intersects(r_fin):
		pip.visible = false
		return
	var gd = _match.get("_ghost_dir")
	if gd != null and is_instance_valid(gd) and gd.has_method("word_active") and gd.word_active(i):
		a = 0.0
	if a > 0.0:
		_ghost_tag_rects.append(r_fin)
	pip.modulate.a = move_toward(pip.modulate.a if pip.visible else 0.0, a, 0.08)
	pip.visible = true

# ------------------------------------------------------------------ WK-245v3 name tags v3 (pinned flags, spec §9)

## WK-245v3: one frame of v3 flags. Pass 1 = per living flag: level alpha (opaque), pin-top anchor, home + capped ceiling orbit.
## Pass 2 = PILED state (HEADER: other goats + the ball; OVERLAY: the ball only) and the wanted header lift. Pass 3 = row slide +
## overflow rows (HEADER), then the return hold (a lowered flag waits tag_v3_leave_s). Pass 4 = springs, pose, under-layer, QA.
func _v3_frame(tdelta: float, active: bool, vp: Vector2, frame: Rect2, cam_center: Vector2, z: float,
		since_go: float, intro: bool, fight: bool, banner: Rect2) -> void:
	for ki in range(mini(_v2_kills.size(), _pips.size())):   # Brawl KO credit: PartyMatch.raw_kills rose
		var kc: int = _v2_kill_count(ki)
		if kc > int(_v2_kills[ki]):
			_v2_credit(ki)
		_v2_kills[ki] = kc
	_v3_hud = _v3_hud_rects(vp, banner) if active else []
	_v3_draws = []
	var top_rects: Array = []   # ghost tags keep the v2 ceiling (top-half keep-outs)
	for hr in _v3_hud:
		if (hr as Rect2).get_center().y < vp.y * 0.5:
			top_rects.append(hr)
	var ents: Array = []
	for i in range(_pips.size()):
		var pip = _pips[i]
		var p = _owners[i]
		var st: Dictionary = _v2s[i]
		var alive: bool = active and is_instance_valid(p) and not p.is_dead() and p.is_visible_in_tree()
		if not alive:
			if bool(_shown[i]):   # the frame it died: a respawned goat's flag starts fresh at its target (no slide-in)
				_v2s[i] = _v2_fresh()
				st = _v2s[i]
			_shown[i] = false
			var g = _ghost_of(i) if active and fight else null
			if g != null and not g.frozen:
				_set_ghost_mode(i, pip, true)
				_v2_place_ghost(i, pip, g, cam_center, z, vp, frame, tdelta, top_rects)   # ghosts: v2 head-lock, no pin, no pile
			else:
				pip.visible = false
			continue
		_set_ghost_mode(i, pip, false)
		var human: bool = _match.is_human_player(i)
		var persist: bool = human or (int(_teams[i]) >= 0 and Tuning.sports_cpu_pip_persist)
		if not _shown[i]:
			_shown[i] = true
			_hold[i] = Tuning.pip_full_hold + Tuning.pip_fade
			pip.pop()
			st["live"] = false
			st["hid"] = false
		_hold[i] = maxf(0.0, float(_hold[i]) - tdelta)
		st["loud"] = maxf(0.0, float(st["loud"]) - tdelta)
		var centre: Vector2 = (p.global_position - cam_center) * z + vp * 0.5
		var edge_ind = _match.get("_edge_indicators")
		var bubbled: bool = edge_ind != null and is_instance_valid(edge_ind) and edge_ind.has_method("is_bubbled") and edge_ind.is_bubbled(p)
		if not frame.has_point(centre) or bubbled:
			pip.visible = false   # off-screen: the edge chevron / bubble is the cue (one cue at a time)
			st["hid"] = true
			st["live"] = false
			continue
		st["hid"] = false
		# opaque (spec §9.2): persistent flags (humans; sports CPUs) at tag_v3_alpha whenever drawn; a Brawl / Trials CPU keeps its intro
		# fade-out (a disappear transition) and its credit pop (LOUD) brings it back
		var a: float = Tuning.tag_v3_alpha
		if not persist:
			a = _alpha(false, intro, fight, since_go, 0.0, 0.0) * Tuning.tag_v3_alpha
			var boost: float = clampf(float(st["loud"]) / maxf(Tuning.pip_fade, 0.01), 0.0, 1.0)
			st["louda"] = move_toward(float(st["louda"]), boost, tdelta * Tuning.tag_v2_alpha_slew)
			a = maxf(a, float(st["louda"]) * Tuning.tag_v3_alpha)
		if a <= 0.01:
			pip.visible = false
			st["live"] = false
			continue
		var rv: Variant = p.get("_radius")
		var r_s: float = (float(rv) if rv != null else 44.0) * z
		# the pin head sits on the head clearance line; the flag's home tip (the pip origin) is the pin top
		var t0: Vector2 = centre - Vector2(0.0, r_s * Tuning.pip_head_clearance + Tuning.pip_screen_gap + Tuning.tag_v3_pin_px)
		var w: float = pip.tab_width()
		var th: float = pip.tab_height()
		var home_c: Vector2 = t0 + Vector2(0.0, PIP_SCRIPT.TAB_BOTTOM - th * 0.5)
		var orb: Array = _v3_orbit(st, centre, r_s, t0, home_c, w, th, vp)
		var tgt0: Vector2 = _v3_hud_push(orb[0], w, th, vp, centre)
		ents.append({"i": i, "c": centre, "t0": t0, "home": home_c, "tgt0": tgt0, "tgt": tgt0, "theta": float(orb[1]), "w": w, "h": th,
			"human": human, "a": a, "r_s": r_s, "pl": false, "want": 0.0, "bump": 0, "hid": false, "p": p})
	var obs: Array = _v3_obstacles()
	for e in ents:
		_v3_pile(e, obs, tdelta)
	_v3_solve(ents, obs, vp)
	_v3_hold(ents, obs, tdelta)
	for e in ents:
		_v3_draw(e, tdelta, vp, banner)
	if _v3_under != null:
		_v3_under.queue_redraw()

## WK-245v3: flag obstacles this frame: every living goat's body keep-out (with its screen velocity, k = player idx) and, in sports,
## the ball rect grown by tag_v3_ball_grow_px (k = -1). OVERLAY keeps the ball only (spec §9.3).
func _v3_obstacles() -> Array:
	var out: Array = []
	if Tuning.tag_v3_mode == 1:
		for k in _bodies_now:
			out.append({"k": int(k), "r": _bodies_now[k], "v": _vel_now.get(k, Vector2.ZERO)})
	if _ball_rect.has_area():
		out.append({"k": -1, "r": _ball_rect.grow(Tuning.tag_v3_ball_grow_px), "v": _ball_vel})
	return out

## WK-245v3 (spec §9.2 PILED): enter when the home rect grown by tag_v3_join_grow_px meets another goat / the ball now, or one closing
## on it over tag_v3_join_lookahead_s; leave once the home rect grown by tag_v3_leave_clear_px has met none (unswept) for
## tag_v3_leave_s. A PILED flag wants its tab bottom tag_v3_header_gap_px above the pile in its slot: the goats / ball (swept when
## closing) its home rect meets, then whatever the raised rect meets (<= 3 passes): e["want"] = that lift above home / orbit (>= 0).
func _v3_pile(e: Dictionary, obs: Array, tdelta: float) -> void:
	var i: int = int(e["i"])
	var st: Dictionary = _v2s[i]
	var w: float = float(e["w"])
	var th: float = float(e["h"])
	var tgt0: Vector2 = e["tgt0"]
	var hr: Rect2 = _v2_rect(tgt0, w, th)
	var join: Rect2 = hr.grow(Tuning.tag_v3_join_grow_px)
	var leave: Rect2 = hr.grow(Tuning.tag_v3_leave_clear_px)
	if bool(st.get("live", false)):   # the way back counts too: the column from the drawn flag down to home must be clear
		var dr: Rect2 = _v2_rect((e["home"] as Vector2) + (st["o"] as Vector2), w, th)
		leave = leave.merge(Rect2(hr.position.x, dr.position.y, w, maxf(hr.end.y - dr.position.y, 0.0)).grow(Tuning.tag_v3_leave_clear_px))
	var v_own: Vector2 = _vel_now.get(i, Vector2.ZERO)
	var la: float = Tuning.tag_v3_join_lookahead_s
	var hit := false
	var clear := true
	var cur: Array = []     # obstacle rects now
	var first: Array = []   # pass-1 rects: now, or swept over the look-ahead for one closing on the home slot
	for ob in obs:
		if int(ob["k"]) == i:
			continue
		var r: Rect2 = ob["r"]
		var dv: Vector2 = (ob["v"] as Vector2) - v_own
		var sr: Rect2 = r
		if dv.dot(hr.get_center() - r.get_center()) > 0.0:   # closing on the home slot: its path over the look-ahead counts
			var sv: Vector2 = dv * la
			sv.y = clampf(sv.y, -th, 0.0)   # sideways in full; rising from below <= one tab height ahead; one dropping onto the head is not
			# anticipated (the flag cannot get above a goat coming down through it: the header follows that goat's top once it is in the slot)
			sr = r.merge(Rect2(r.position + sv, r.size))
		cur.append(r)
		first.append(sr)
		if join.intersects(sr):
			hit = true
		if leave.intersects(r):
			clear = false
	if not bool(st.get("pl", false)):
		if hit:
			st["pl"] = true
			st["plt"] = 0.0
	elif clear:
		st["plt"] = float(st.get("plt", 0.0)) + tdelta
		if float(st["plt"]) >= Tuning.tag_v3_leave_s:
			st["pl"] = false
	else:
		st["plt"] = 0.0
	e["pl"] = bool(st.get("pl", false))
	if not bool(e["pl"]):
		return
	var x0: float = tgt0.x - w * 0.5
	var yb0: float = tgt0.y + th * 0.5
	var yb: float = yb0
	for k in range(3):   # the pile: the goats / ball in the slot, then whatever the raised tab meets, <= 3 passes
		var r: Rect2 = Rect2(x0, yb - th, w, th).grow(Tuning.tag_v3_join_grow_px if k == 0 else 0.0)
		var top := INF
		for sr2 in (first if k == 0 else cur):   # only the slot's first contact is anticipated; the pile above is where it is now
			if r.intersects(sr2 as Rect2):
				top = minf(top, (sr2 as Rect2).position.y)
		if top == INF:
			break
		yb = minf(yb, top - Tuning.tag_v3_header_gap_px)
	e["want"] = maxf(yb0 - yb, 0.0)

## WK-245v3: row slide + overflow rows. Targets = home / orbit minus the wanted lift; the v2 row solve runs with
## tag_v3_header_slide_max_px for lifted flags (v2 limit at home); a lifted flag the slide pushed onto a goat / the ball rises again
## (<= 3 passes; across the ceiling it goes beside the pile, towards screen centre). HEADER: a flag still overlapping a higher-priority
## flag rises one row (tab_h + tag_v3_row_gap_px) above it, up to tag_v3_row_max rows; past that a CPU flag hides (a human never does).
func _v3_solve(ents: Array, obs: Array, vp: Vector2) -> void:
	for e in ents:
		e["tgt"] = (e["tgt0"] as Vector2) - Vector2(0.0, float(e["want"]))
		e["bump"] = 0
		e["hid"] = false
	for _it in range(2 + Tuning.tag_v3_row_max * 2):
		var live: Array = []
		for e in ents:
			e["lim"] = Tuning.tag_v3_header_slide_max_px if (float(e["want"]) > 0.5 or int(e["bump"]) > 0) \
				else minf(Tuning.tag_v2_slide_max_px, maxf(float(e["w"]) * 0.5 - Tuning.tag_v2_tail_inset_px, 0.0))
			if not bool(e["hid"]):
				live.append(e)
		_v3_rows(live)
		for e in live:
			if Tuning.tag_v3_mode == 1 and (float(e["want"]) > 0.5 or int(e["bump"]) > 0):
				_v3_reraise(e, obs, vp)
			e["tgt"] = _v3_hud_push(e["tgt"], float(e["w"]), float(e["h"]), vp, e["c"])
		if Tuning.tag_v3_mode != 1:
			break   # OVERLAY: overlap between flags is resolved by draw order only
		var changed := false
		var gap: float = Tuning.tag_v2_tag_gap_px * 0.5
		for m1 in range(live.size()):
			for m2 in range(m1 + 1, live.size()):
				var ea: Dictionary = live[m1]
				var eb: Dictionary = live[m2]
				if bool(ea["hid"]) or bool(eb["hid"]):
					continue
				var ra: Rect2 = _v2_rect(ea["tgt"], float(ea["w"]), float(ea["h"])).grow(gap)
				var rb: Rect2 = _v2_rect(eb["tgt"], float(eb["w"]), float(eb["h"])).grow(gap)
				if ra.intersection(rb).get_area() <= 0.0:
					continue
				var hi: Dictionary = ea if _v2_prio(ea) > _v2_prio(eb) else eb
				var lo: Dictionary = eb if hi == ea else ea
				if int(lo["bump"]) < Tuning.tag_v3_row_max - 1:
					var hr: Rect2 = _v2_rect(hi["tgt"], float(hi["w"]), float(hi["h"]))
					var lt: Vector2 = lo["tgt"]
					lo["tgt"] = Vector2(lt.x, minf(lt.y, hr.position.y - Tuning.tag_v3_row_gap_px - float(lo["h"]) * 0.5))
					lo["bump"] = int(lo["bump"]) + 1
					changed = true
				elif not bool(lo["human"]):
					lo["hid"] = true
					changed = true
		if not changed:
			break

## WK-245v3: a lifted flag that meets a goat / the ball rises above it (<= 3 passes). Across the ceiling C(x) it sits on C beside the
## pile instead: slid towards screen centre (the latched orbit side) until clear, <= 320 px.
func _v3_reraise(e: Dictionary, obs: Array, vp: Vector2) -> void:
	var i: int = int(e["i"])
	var w: float = float(e["w"])
	var th: float = float(e["h"])
	var t: Vector2 = e["tgt"]
	for _pass in range(3):
		var r: Rect2 = _v2_rect(t, w, th)
		var top := INF
		for ob in obs:
			if int(ob["k"]) != i and r.intersects(ob["r"] as Rect2):
				top = minf(top, (ob["r"] as Rect2).position.y)
		if top == INF:
			break
		t.y = minf(t.y, top - Tuning.tag_v3_header_gap_px - th * 0.5)
	var c: Vector2 = e["c"]
	var cy: float = _v3_ceiling(t.x - w * 0.5, t.x + w * 0.5, c.y)
	if t.y - th * 0.5 < cy:
		t.y = cy + th * 0.5
		var d: float = 1.0 if c.x <= vp.x * 0.5 else -1.0
		var x0: float = t.x
		for k in range(41):
			var tx: float = x0 + d * 8.0 * float(k)
			var r2: Rect2 = _v2_rect(Vector2(tx, t.y), w, th)
			var ok := true
			for ob in obs:
				if int(ob["k"]) != i and r2.intersects(ob["r"] as Rect2):
					ok = false
					break
			if ok:
				t.x = tx
				break
	e["tgt"] = t

## WK-245v3: the return hold. The lift a flag ends up with (header + overflow rows) rises at once; a lower one is taken only after it
## has been wanted for tag_v3_leave_s continuously (the slot-clear wait, also for a header that dropped or an overflow row that
## emptied). A held flag that would now sit on another flag / goat / the ball is released at once (never covers to wait).
func _v3_hold(ents: Array, obs: Array, tdelta: float) -> void:
	for e in ents:
		var st: Dictionary = _v2s[int(e["i"])]
		var f: float = maxf((e["tgt0"] as Vector2).y - (e["tgt"] as Vector2).y, 0.0)
		var hl: float = float(st.get("hl", 0.0))
		if f >= hl - 0.5:
			st["hl"] = f
			st["hlt"] = 0.0
		else:
			st["hlt"] = float(st.get("hlt", 0.0)) + tdelta
			if float(st["hlt"]) >= Tuning.tag_v3_leave_s:
				st["hl"] = f
				st["hlt"] = 0.0
		e["held"] = float(st["hl"]) > f + 0.5
		if bool(e["held"]):
			var t: Vector2 = e["tgt"]
			e["tgt_w"] = t
			e["tgt"] = Vector2(t.x, (e["tgt0"] as Vector2).y - float(st["hl"]))
	for e in ents:
		if not bool(e["held"]) or bool(e["hid"]):
			continue
		var r: Rect2 = _v2_rect(e["tgt"], float(e["w"]), float(e["h"]))
		var bad := false
		for o in ents:
			if o != e and not bool(o["hid"]) and r.intersects(_v2_rect(o["tgt"], float(o["w"]), float(o["h"]))):
				bad = true
				break
		if not bad and Tuning.tag_v3_mode == 1:
			for ob in obs:
				if int(ob["k"]) != int(e["i"]) and r.intersects(ob["r"] as Rect2):
					bad = true
					break
		if bad:
			e["tgt"] = e["tgt_w"]
			e["held"] = false
			var st2: Dictionary = _v2s[int(e["i"])]
			st2["hl"] = maxf((e["tgt0"] as Vector2).y - (e["tgt"] as Vector2).y, 0.0)
			st2["hlt"] = 0.0

## WK-245v3: the v2 ceiling orbit (spec §4.2.2) with two changes: the ceiling counts only HUD keep-outs above the goat's centre (a
## mid-screen banner is not a ceiling for a goat above it), and the angle is capped so the tab top never drops below the pin top
## (spec §9.2: a flag never goes below its pin). Returns [target centre, θ rad].
func _v3_orbit(st: Dictionary, c: Vector2, r_s: float, t0: Vector2, home_c: Vector2, w: float, th: float, vp: Vector2) -> Array:
	var ry: float = maxf(c.y - home_c.y, 1.0)
	var rx: float = r_s * 1.1 + Tuning.tag_v2_orbit_gap_px + w * 0.5
	var hx: float = clampf(home_c.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	var ceil_y: float = _v3_ceiling(hx - w * 0.5, hx + w * 0.5, c.y)
	var q: float = (c.y - th * 0.5 - ceil_y) / ry
	var theta: float = acos(clampf(q, 0.0, 1.0))
	theta = minf(theta, acos(clampf((c.y - t0.y - th * 0.5) / ry, 0.0, 1.0)))
	var rel: float = deg_to_rad(Tuning.tag_v2_orbit_release_deg)
	var dir: int = int(st["dir"])
	if dir == 0 and theta > 0.0001:
		dir = 1 if c.x <= vp.x * 0.5 else -1
	elif dir != 0 and theta < rel:
		dir = 0
	st["dir"] = dir
	var d: int = dir if dir != 0 else (1 if c.x <= vp.x * 0.5 else -1)
	if theta > 0.0001:
		st["ldir"] = d
	var tc := Vector2(c.x + float(d) * rx * sin(theta), c.y - ry * cos(theta))
	if theta > 0.0001:   # a wide tab's inner corner must clear the head art (v2 fix)
		var rb: float = r_s * 1.1 + Tuning.tag_v2_orbit_gap_px
		var y0: float = tc.y - th * 0.5
		var y1: float = tc.y + th * 0.5
		var dy: float = 0.0 if (c.y >= y0 and c.y <= y1) else minf(absf(c.y - y0), absf(c.y - y1))
		if dy < rb:
			var bx: float = sqrt(rb * rb - dy * dy)
			if d < 0:
				tc.x = minf(tc.x, c.x - bx - w * 0.5)
			else:
				tc.x = maxf(tc.x, c.x + bx + w * 0.5)
		if tc.y + th * 0.5 > c.y - r_s and tc.y - th * 0.5 < c.y + r_s:   # and clear of the body core square's corners (QA M11)
			if d < 0:
				tc.x = minf(tc.x, c.x - r_s - 2.0 - w * 0.5)
			else:
				tc.x = maxf(tc.x, c.x + r_s + 2.0 + w * 0.5)
	return [tc, theta]

## WK-245v3: the ceiling over [x0, x1] for a goat whose centre is at y `cy`: the TV safe line and the bottom (+ gap) of every HUD
## keep-out above that goat's centre.
func _v3_ceiling(x0: float, x1: float, cy: float) -> float:
	var c: float = _safe.y
	for r in _v3_hud:
		var cr: Rect2 = r
		if cr.position.x < x1 and cr.end.x > x0 and cr.end.y <= cy:
			c = maxf(c, cr.end.y)
	return c

## WK-245v3: side safe lines, then a HUD corner card the tab still meets pushes it out towards screen centre (v2's card clamp: one
## fixed direction per card, so it never flips side). The other keep-outs (score bug, legend, banners) act through the ceiling only:
## pushing a flag sideways out of a 900 px legend strip threw it 200+ px and back as goats crossed the strip's middle.
func _v3_hud_push(tc: Vector2, w: float, h: float, vp: Vector2, _c: Vector2) -> Vector2:
	tc.x = clampf(tc.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	for cc in _cards_now:
		var cr: Rect2 = cc
		if _v2_rect(tc, w, h).intersects(cr):
			tc.x = (cr.end.x + w * 0.5) if cr.get_center().x < vp.x * 0.5 else (cr.position.x - w * 0.5)
	return tc

## WK-245v3 (spec §9.2 "Clear of the HUD"): this frame's HUD keep-outs, grown by pip_card_gap: the corner cards, the sports score bug,
## the top-band banner + tension plate, the centre banner box (not at STAGE_END, where a flag under it hides, unchanged) and the
## controls legend chips + gold rule row while they show.
func _v3_hud_rects(vp: Vector2, banner: Rect2) -> Array:
	var out: Array = _cards_now.duplicate()
	var g: float = Tuning.pip_card_gap
	var hud = _match.get("_hud")
	if hud != null and is_instance_valid(hud) and hud is Node:
		for nm in ["_chip", "_top_label", "_tension_plate"]:
			var n: Variant = (hud as Node).get(nm)
			if n is Control and is_instance_valid(n) and (n as Control).is_visible_in_tree() and (n as Control).modulate.a > 0.05:
				var rr: Rect2 = (n as Control).get_global_rect()
				if rr.has_area():
					out.append(rr.grow(g))
	if not banner.has_area():
		var bn: Rect2 = _banner_rect()
		if bn.has_area():
			out.append(bn)
	var lg = _match.get("_legend")
	if lg != null and is_instance_valid(lg) and lg.has_method("wk243_block_rects"):
		for lr in lg.wk243_block_rects():
			out.append((lr as Rect2).grow(g))
	var vr := Rect2(Vector2.ZERO, vp)
	var keep: Array = []
	for r in out:
		if (r as Rect2).intersects(vr):
			keep.append(r)
	return keep

## WK-245v3: springs (lateral tag_v2_spring_w; rising tag_v3_spring_up_w, falling tag_v3_spring_down_w), pose, under-layer item, QA.
func _v3_draw(e: Dictionary, tdelta: float, vp: Vector2, banner: Rect2) -> void:
	var i: int = int(e["i"])
	var pip = _pips[i]
	var st: Dictionary = _v2s[i]
	var w: float = float(e["w"])
	var th: float = float(e["h"])
	var home_c: Vector2 = e["home"]
	var t0: Vector2 = e["t0"]
	var c: Vector2 = e["c"]
	var r_s: float = float(e["r_s"])
	var a: float = float(e["a"])
	var pin_r: float = Tuning.tag_v3_pin_px * 0.5
	var pin_c: Vector2 = t0 + Vector2(0.0, pin_r)
	var p = e["p"]
	var body_a: float = clampf(float(p.modulate.a), 0.0, 1.0) if is_instance_valid(p) else 1.0   # the pin belongs to the body (spawn blink)
	var col: Color = _match.player_color(i)
	var core: Color = SportsMode.TEAM_COLORS[int(_teams[i]) % SportsMode.TEAM_COLORS.size()] if int(_teams[i]) >= 0 else col
	if bool(e["hid"]):   # overflow past tag_v3_row_max rows: this CPU flag hides, its pin stays
		pip.visible = false
		st["live"] = false
		_v3_draws.append({"pc": pin_c, "a": a * body_a, "col": col, "s0": pin_c, "s1": pin_c, "core": core})
		_tag_qa.append({"i": i, "s": false, "r": Rect2(), "c": 0.0, "px": 0.0, "mv": false, "a": 0.0, "hid": 1, "h": th, "pl": 1 if bool(e["pl"]) else 0,
			"pin": Rect2(pin_c - Vector2(pin_r, pin_r), Vector2(pin_r, pin_r) * 2.0), "tm": int(_teams[i]), "cp": int(pip.cap_side())})
		return
	var tgt: Vector2 = e["tgt"]
	var o_t: Vector2 = tgt - home_c
	var dt: float = minf(tdelta, Tuning.pip_tag_timer_max_step)
	if not bool(st["live"]) or not pip.visible:
		st["live"] = true
		st["o"] = o_t
		st["ov"] = Vector2.ZERO
	else:
		var o: Vector2 = st["o"]
		var ov: Vector2 = st["ov"]
		var sx: Array = _v2_crit(o.x, ov.x, o_t.x, Tuning.tag_v2_spring_w, dt)
		var wy: float = Tuning.tag_v3_spring_up_w if o_t.y < o.y else Tuning.tag_v3_spring_down_w
		var sy: Array = _v2_crit(o.y, ov.y, o_t.y, wy, dt)
		var o2 := Vector2(float(sx[0]), float(sy[0]))
		var ov2 := Vector2(float(sx[1]), float(sy[1]))
		# speed cap (spec §9.5 M9: no 1-frame move >= a tab height): a critically damped step peaks at ~0.37 x its size per 1 / ω, so a
		# 200 px rise at ω 30 would jump ~70 px in one 30 fps frame. Small steps keep the pure spring.
		var mx: float = th * Tuning.tag_v3_max_speed_tabs * dt
		if dt > 0.0 and (o2 - o).length() > mx:
			o2 = o + (o2 - o).normalized() * mx
			ov2 = (o2 - o) / dt
		st["o"] = o2
		st["ov"] = ov2
	# the screen edges hold the DRAWN tab too (a spring lagging a fast goat never crosses them); the top limit is the safe line, or
	# the pin top when the goat itself is above it (a flag never drops below its pin), never closer than 4 px to the screen top
	var dc: Vector2 = home_c + (st["o"] as Vector2)
	dc.x = clampf(dc.x, _safe.x + w * 0.5 + 4.0, vp.x - _safe.x - w * 0.5 - 4.0)
	dc.y = maxf(dc.y, maxf(minf(_safe.y, t0.y), 4.0) + th * 0.5)
	var core0: Rect2 = LIVING_CUES.body_core(c, r_s).grow(1.0)   # the drawn tab never covers its OWN goat (a lagging orbit could clip it)
	if _v2_rect(dc, w, th).intersects(core0) and dc.y + th * 0.5 > core0.position.y:
		var side: float = signf(tgt.x - c.x) if absf(tgt.x - c.x) > 0.5 else signf(dc.x - c.x)
		if side == 0.0:
			dc.y = minf(dc.y, core0.position.y - th * 0.5)
		elif side > 0.0:
			dc.x = maxf(dc.x, core0.end.x + w * 0.5)
		else:
			dc.x = minf(dc.x, core0.position.x - w * 0.5)
	st["o"] = dc - home_c
	var o_d: Vector2 = st["o"]
	var tip: Vector2 = pin_c + (dc - pin_c).normalized() * pin_r if dc.distance_to(pin_c) > pin_r + 1.0 else t0
	var pos: Vector2 = t0.round()
	pip.position = pos
	pip.set_v2_pose(o_d, tip - pos, false)
	var lr2: Rect2 = pip.local_rect()
	var drawn: Rect2 = Rect2(pos + lr2.position, lr2.size)
	if not _bubbles_now.is_empty() and _hits_bubble(drawn):
		pip.visible = false   # WK-147: an off-screen bubble owns its rect
		return
	if banner.has_area() and banner.intersects(drawn):
		pip.visible = false   # CD2-06: never over the stage-end banner text
		return
	if bool(e["human"]):
		pip.z_index = 11 - mini(i, 9)   # spec §9.2 draw order: human flags on top, P1 last; CPU flags; the under-layer (stems, pins) z 0
	else:
		pip.z_index = 1
	pip.modulate.a = a
	pip.visible = true
	var sl: float = float(pip.stem_len())
	var tb: Vector2 = pos + (pip.tail_base() as Vector2) * pip.scale
	_v3_draws.append({"pc": pin_c, "a": a * body_a, "col": col, "s0": tb if sl > 0.5 else pin_c, "s1": pin_c, "core": core})
	var row: Dictionary = _qa_row(i, drawn, false, a)
	row["o"] = [snappedf(o_d.x, 0.1), snappedf(o_d.y, 0.1)]
	row["h"] = snappedf(th, 0.1)
	row["cv"] = 0
	row["sf"] = 0
	row["bu"] = 0
	row["th"] = snappedf(rad_to_deg(float(e["theta"])), 0.1)
	row["lv"] = snappedf(a, 0.01)
	row["pl"] = 1 if bool(e["pl"]) else 0
	row["row"] = int(e["bump"]) if (int(e["bump"]) > 0 or float(e["want"]) > 0.5) else -1
	row["stem"] = snappedf(sl, 0.1)
	row["pin"] = Rect2(pin_c - Vector2(pin_r, pin_r), Vector2(pin_r, pin_r) * 2.0)
	row["hid"] = 0
	var tab: Rect2 = pip.tab_rect()
	var tab_s := Rect2(pos + tab.position, tab.size)
	var own: Rect2 = LIVING_CUES.body_core(c, r_s)
	row["oc"] = snappedf(tab_s.intersection(own).get_area() / maxf(own.get_area(), 1.0), 0.001)   # QA M11: share of its OWN goat's core under the tab
	row["bp"] = 1 if tab_s.position.y > t0.y + 1.0 else 0   # QA M11: the tab top below the pin top (a flag below its pin)

## WK-245v3: the under-layer: stems first (6 px chocolate + 2 px goat / team core, tail base -> pin centre), then the pin heads
## (20 px goat-colour disc, 3 px chocolate outline, a cream highlight arc at 10 o'clock). Alpha = the flag's x the body's blink.
func _v3_draw_under() -> void:
	var choco: Color = PIP_SCRIPT.CHOCO
	for d in _v3_draws:
		var s0: Vector2 = d["s0"]
		var s1: Vector2 = d["s1"]
		if s0.distance_to(s1) > 0.5:
			var a: float = float(d["a"])
			_v3_under.draw_line(s0, s1, Color(choco.r, choco.g, choco.b, a), Tuning.tag_v3_stem_px, true)
			var cc: Color = d["core"]
			_v3_under.draw_line(s0, s1, Color(cc.r, cc.g, cc.b, a), Tuning.tag_v3_stem_core_px, true)
	var cream := Color(1.0, 0.97, 0.9)
	for d in _v3_draws:
		var a2: float = float(d["a"])
		if a2 <= 0.01:
			continue
		var pc: Vector2 = d["pc"]
		var r: float = Tuning.tag_v3_pin_px * 0.5
		var col: Color = d["col"]
		_v3_under.draw_circle(pc, r, Color(choco.r, choco.g, choco.b, a2), true, -1.0, true)
		_v3_under.draw_circle(pc, maxf(r - Tuning.tag_v3_pin_outline_px, 1.0), Color(col.r, col.g, col.b, a2), true, -1.0, true)
		_v3_under.draw_arc(pc, maxf(r - Tuning.tag_v3_pin_outline_px - 2.5, 1.0), deg_to_rad(195.0), deg_to_rad(245.0), 8,
			Color(cream.r, cream.g, cream.b, a2 * 0.9), 2.0, true)

## WK-245v3: rows for v3 flags. Left-to-right order = the v2 order (goat x, kept unless reversed by > the dead-band). Rows = flags whose
## targets overlap in y by >= tag_v2_row_overlap_px. In a row, a lifted flag joins the row's top line (moves up to the highest member,
## never down; home flags stay home), then the members slide apart: pairwise projection, each pair's overlap split by how far each
## side can still move (|dx| <= its "lim": tag_v3_header_slide_max_px when lifted, the v2 tail-safe limit at home).
func _v3_rows(ents: Array) -> void:
	var n: int = ents.size()
	if n == 0:
		return
	var by_i := {}
	for k in range(n):
		by_i[int(ents[k]["i"])] = k
	var order: Array = []
	for pi in _v2_order:
		if by_i.has(int(pi)):
			order.append(int(pi))
	for k in range(n):
		var pi2: int = int(ents[k]["i"])
		if not order.has(pi2):
			var x2: float = (ents[k]["c"] as Vector2).x
			var at: int = order.size()
			for j in range(order.size()):
				if (ents[by_i[order[j]]]["c"] as Vector2).x > x2:
					at = j
					break
			order.insert(at, pi2)
	var db: float = Tuning.tag_v2_order_deadband_px
	for _pass in range(order.size()):
		var swapped := false
		for j in range(order.size() - 1):
			var xa: float = (ents[by_i[order[j]]]["c"] as Vector2).x
			var xb: float = (ents[by_i[order[j + 1]]]["c"] as Vector2).x
			if xa - xb > db:
				var tmp: int = order[j]
				order[j] = order[j + 1]
				order[j + 1] = tmp
				swapped = true
		if not swapped:
			break
	var keep: Array = []
	for pi4 in _v2_order:   # flags not drawn this frame keep their place in the remembered order
		if not by_i.has(int(pi4)):
			keep.append(int(pi4))
	_v2_order = order + keep
	var gap: float = Tuning.tag_v2_tag_gap_px
	var parent: Array = []
	for k in range(n):
		parent.append(k)
	for a in range(n):
		for b in range(a + 1, n):
			var ra: Rect2 = _v2_rect(ents[a]["tgt"], float(ents[a]["w"]), float(ents[a]["h"])).grow(gap * 0.5)
			var rb: Rect2 = _v2_rect(ents[b]["tgt"], float(ents[b]["w"]), float(ents[b]["h"])).grow(gap * 0.5)
			var oy: float = minf(ra.end.y, rb.end.y) - maxf(ra.position.y, rb.position.y)
			if oy >= Tuning.tag_v2_row_overlap_px:
				var pa: int = _uf_find(parent, a)
				var pb: int = _uf_find(parent, b)
				if pa != pb:
					parent[pb] = pa
	var rows := {}
	for pi3 in order:
		var k3: int = by_i[pi3]
		var root: int = _uf_find(parent, k3)
		if not rows.has(root):
			rows[root] = []
		(rows[root] as Array).append(k3)
	for root in rows:
		var mem: Array = rows[root]
		if mem.size() < 2:
			continue
		var top := INF
		for k4 in mem:
			top = minf(top, (ents[k4]["tgt"] as Vector2).y - float(ents[k4]["h"]) * 0.5)
		for k5 in mem:
			var e5: Dictionary = ents[k5]
			if float(e5["want"]) > 0.5 or int(e5["bump"]) > 0:
				var t5: Vector2 = e5["tgt"]
				e5["tgt"] = Vector2(t5.x, minf(t5.y, top + float(e5["h"]) * 0.5))
		var x0: Array = []
		var xs: Array = []
		for k6 in mem:
			x0.append((ents[k6]["tgt"] as Vector2).x)
			xs.append((ents[k6]["tgt"] as Vector2).x)
		for _it in range(12):
			var moved := false
			for j in range(mem.size() - 1):
				var ea: Dictionary = ents[mem[j]]
				var eb: Dictionary = ents[mem[j + 1]]
				var need: float = (float(xs[j]) + float(ea["w"]) * 0.5 + gap) - (float(xs[j + 1]) - float(eb["w"]) * 0.5)
				if need <= 0.01:
					continue
				var sl: float = maxf(float(xs[j]) - (float(x0[j]) - float(ea["lim"])), 0.0)
				var sr: float = maxf((float(x0[j + 1]) + float(eb["lim"])) - float(xs[j + 1]), 0.0)
				if sl + sr <= 0.01:
					continue
				var ml: float = minf(need * sl / (sl + sr), sl)
				var mr: float = minf(need - ml, sr)
				xs[j] = float(xs[j]) - ml
				xs[j + 1] = float(xs[j + 1]) + mr
				moved = true
			if not moved:
				break
		for q in range(mem.size()):
			var eq: Dictionary = ents[mem[q]]
			eq["tgt"] = Vector2(float(xs[q]), (eq["tgt"] as Vector2).y)
