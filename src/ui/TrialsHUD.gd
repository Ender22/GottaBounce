extends CanvasLayer
## TRIALS HUD (docs/specs/v10_trials_completion_model.md §4). Built from TrialsHUD.tscn + theme.tres.
## v10 (binary completion, no clock): the hero readout is the HOME/COMPLETION tracker — a "n of N HOME"
## count plus ONE skin-colored pip per participant that fills/locks when that player is `done`. There is
## NO timer, medal, par, best-time, or fall/penalty readout anywhere (all stripped). A per-type neutral
## secondary readout (SURVIVE progress via the pip fill, DESTROY "BLOCKS n", PUZZLE "BALL -> GOAL",
## COLLECT "TOKENS n/m", PRECISION "PADS n/m") gives the win rule at a glance. The fuel gauge is kept.
##
## Fills the SAME method surface PartyMatch calls on a HUD (setup / reset_scores / hide_center / set_dead
## / show_center / animate_scores / show_top / show_match_end / show_match_buttons) so the runner drives it
## unchanged; the score-oriented ones are no-ops. Live readouts poll the runner + active TrialsMode.
##
## WK-139 (UX4-07 / UX4-06): at MATCH_END the combat HUD steps aside — the corner PlayerCards, the objective panel and
## the top banner hide behind TRIALS COMPLETE! (WK-42 did this for the Brawl Victory) and come back when the next
## stage begins (PLAY AGAIN calls hide_center). The end row shares the Victory screens' button kit and its
## "A Select · B Quit" glyph footer (MatchHints, a shared HintStrip: pad glyphs when a pad is joined, CC-1.6).
##
## WK-142 (UX4-08): the match end is now the TrialsVictory celebration (crest, CIRCUIT CLEAR!, the cheering Herd,
## default focus NEXT CIRCUIT: <NAME>). show_match_end presents it instead of the cream MatchPanel; its choices come
## back through _on_victory_choice: rematch / setup / menu go to the runner exactly as the old row did
## (match_button_pressed), NEXT sets MatchConfig.circuit_id to the next course set and reloads the match scene
## under a cream iris (same players, devices and goats — MatchConfig + the InputRouter join registry carry over).
## The MatchPanel row below stays as the fallback if the celebration scene can't load.

## Emitted when the player activates a match-end row button (id from the spec fed to show_match_buttons).
signal match_button_pressed(id)

const POP_IN := 0.15
const POP_OUT := 0.2
const FocusRow := preload("res://src/ui/FocusRow.gd")
const MATCH_SCENE := "res://scenes/Arena.tscn"   # WK-142: NEXT CIRCUIT reloads the match with the next course set
const MAX_PIPS := 4
# Per-player fuel cards (owner 2026-07-19): co-op trials must show fuel PER PLAYER, same as brawl/sports —
# not one shared centre bar. Corner-anchored PlayerCards (identity + fuel gauge; score pips already removed).
const PLAYER_CARD := preload("res://scenes/ui/PlayerCard.tscn")
const CARD_W := 240.0
const CARD_H := 100.0
const PIP_DONE := Color(1.0, 0.86, 0.3, 1.0)   # gold lock when a pip is complete (over the skin fill)
const MATCH_BTN_MIN := Vector2(380, 90)   # WK-14/WK-42: fits the focused (primary, 46 px) label, so a focus move never resizes the row
# WK-87 (CD1-03): the objective panel must NEVER sit over the camera-framed goal. TrialsMode's
# camera_focus_points() pulls the goal into the frame, so the ring tends to land at a frame EDGE - often
# top-centre, exactly where this panel used to be pinned. The panel now picks, every frame, the
# cheapest of four slots (top-centre, top band beside the P1 card, top band beside the P2 card,
# bottom-centre) scored by overlap with the goals' on-screen footprints (hard), the live controls
# legend / goal chip (hard while shown), the players (soft) and a small preference order.
const SLOT_CARD_GAP := 24.0          # gap between a corner PlayerCard and a top-band slot
# WK-216 (CC-8.6): the screen-edge inset of every slot is the shared TV safe line, Tuning.tv_safe_inset (77 x 43 px at 1080p),
# the same line the corner cards sit on (PlayerCard.place_in_corner), so the panel docks and the cards move together.
const GOAL_FOOT_MIN := 150.0         # world half-extent around a focus point (GoalGate ring r~148)
const GOAL_CLEAR := 28.0             # extra screen-px clearance around a goal footprint
const PLAYER_FOOT := 80.0            # world half-extent of a player (soft cost: don't cover them either)
const COST_GOAL := 20.0              # per px^2 of goal overlap
const COST_LEGEND := 8.0             # per px^2 of overlap with the visible controls legend / goal chip
const COST_PLAYER := 1.0             # per px^2 of player overlap
const COST_RANK := 1500.0            # per preference rank step (top-centre first)
const SLOT_SWITCH_MARGIN := 3000.0   # a new slot must beat the current one by this much (no flip-flop)
const SLOT_DWELL := 0.15             # ...continuously for this long (s) before the panel moves
const SLOT_SLIDE_RATE := 14.0        # 1/s exponential slide toward the chosen slot (snaps on first show)

var _runner   # PartyMatch (untyped so mode/state member access is dynamic — no runner class edit)
var _center_tw: Tween
var _top_tw: Tween
var _skin_colors: Array = []   # per-participant skin color (from setup), drives the pip fill

@onready var _home_panel: PanelContainer = $Root/HomePanel
@onready var _home_label: Label = $Root/HomePanel/HomeBox/HomeLabel
@onready var _sub_label: Label = $Root/HomePanel/HomeBox/SubLabel
@onready var _pips_row: HBoxContainer = $Root/HomePanel/HomeBox/PipsRow
# WK-29: a course hint that names a button ("HOLD  A / SPACE  —  FLY UP") renders as text + the device's glyph chip
@onready var _hint_row: HBoxContainer = $Root/HomePanel/HomeBox/HintRow
@onready var _hint_pre: Label = $Root/HomePanel/HomeBox/HintRow/HintPre
@onready var _hint_glyph: PadGlyph = $Root/HomePanel/HomeBox/HintRow/HintGlyph
@onready var _hint_slash: Label = $Root/HomePanel/HomeBox/HintRow/HintSlash
@onready var _hint_glyph2: PadGlyph = $Root/HomePanel/HomeBox/HintRow/HintGlyph2
@onready var _hint_post: Label = $Root/HomePanel/HomeBox/HintRow/HintPost
var _hint_key := ""            # WK-29: hint text + device kind the glyph row was last built for
var _hint_re: RegEx = null
@onready var _fuel_wrap: Control = $Root/FuelWrap
@onready var _root: Control = $Root

@onready var _center_box: VBoxContainer = $Root/CenterC/CenterBox
@onready var _center_text: Label = $Root/CenterC/CenterBox/CenterText
@onready var _center_sub: Label = $Root/CenterC/CenterBox/CenterSub
@onready var _center_prompt: Label = $Root/CenterC/CenterBox/CenterPrompt
@onready var _top_label: Label = $Root/TopBand/TopCenter/TopBanner
@onready var _match_panel: PanelContainer = $Root/CenterC/MatchPanel
@onready var _match_box: VBoxContainer = $Root/CenterC/MatchPanel/MatchBox
@onready var _match_text: Label = $Root/CenterC/MatchPanel/MatchBox/MatchText
@onready var _match_sub: Label = $Root/CenterC/MatchPanel/MatchBox/MatchSub
@onready var _match_hints: HBoxContainer = $Root/CenterC/MatchPanel/MatchBox/MatchHints   # WK-139

# --- match-end focus button row (VictoryScreen focus model, mirrored) ---
var _match_btns: Array = []       # [Button] left->right; last = the safe menu_back target
var _match_focus := 0
var _match_armed := false
var _gate: MenuInputGate
var _match_pulse: Tween
var _match_row: HBoxContainer = null
var _end_hidden := false          # WK-139: the combat HUD is hidden behind the match-end panel
var _victory = null              # WK-142 (untyped: TrialsVictory members are dynamic): the TrialsVictory celebration (lazy)
# WK-229: the celebration used to cold-load on the SOLVED -> CIRCUIT CLEAR frame (scene ~100 ms, crest ~45 ms, rays ~23 ms,
# +7.4 MB; a 115-363 ms frame). It is now warmed DURING the circuit: background-thread loads a moment after the HUD comes
# up, then one hidden instance. present() then only fills it.
const VICTORY_SCENE := "res://scenes/ui/TrialsVictory.tscn"
const VICTORY_RAYS := "res://assets/ui/victory_rays.png"   # = TrialsVictory.RAYS_PATH
const VICTORY_WARM_DELAY := 1.0   # s after the HUD is up (clear of the scene-load frames) before the background loads start
var _warm_t := 0.0
var _warm_state := 0              # 0 waiting · 1 threaded loads in flight · 2 instance built (done)
var _warm_paths: Array[String] = []
var _warm_keep: Array = []        # the warmed scene / crest / rays / match-end audio, held for the scene's life

var _pips: Array = []   # [{root: Panel, fill: Panel}]
var _cards: Array = []  # per-player PlayerCard corner cards (fuel gauges)

# WK-87 objective-panel placement state
var _slot := -1                 # current slot index (-1 = not placed yet -> snap on first show)
var _slot_want := -1            # candidate that is currently beating _slot
var _slot_want_t := 0.0         # how long it has been beating it
var _panel_was_visible := false

func _ready() -> void:
	_runner = get_parent()
	_call.setup(self, _runner)   # WK-248
	# WK-11 (CC-10.2 / CC-3.3): the REMATCH row only takes FRESH presses from JOINED devices, >= 1.0 s
	# after the match-end panel appears (opened in show_match_end).
	_gate = MenuInputGate.new()
	_gate.name = "InputGate"
	add_child(_gate)
	_gate.verb.connect(_on_match_verb)
	for i in range(MAX_PIPS):
		var root: Panel = _pips_row.get_node("Pip%d" % i)
		var fill: Panel = root.get_node("Fill")
		root.add_theme_stylebox_override("panel", _pip_bg_style())
		fill.add_theme_stylebox_override("panel", _pip_fill_style(Color.WHITE))
		root.visible = false
		_pips.append({"root": root, "fill": fill})

func _pip_bg_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.231373, 0.141176, 0.105882, 0.22)   # WK-35: light chocolate well on the cream plate
	sb.set_border_width_all(4)
	sb.border_color = Color(0.231373, 0.141176, 0.105882, 1.0)
	sb.set_corner_radius_all(15)
	return sb

func _pip_fill_style(c: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(11)
	return sb

# ------------------------------------------------------------------ runner-called HUD surface
func setup(players: Array, colors: Array, skins: Array) -> void:
	_skin_colors = colors.duplicate()
	# PER-PLAYER fuel: one corner PlayerCard per participant, replacing the single shared bar. Solo -> one
	# card top-left; co-op -> the same 4-corner layout brawl/sports use, so 2P trials reads identically.
	if is_instance_valid(_fuel_wrap):
		_fuel_wrap.visible = false
	for c in _cards:
		if is_instance_valid(c):
			c.queue_free()
	_cards.clear()
	for i in range(mini(players.size(), 4)):
		var card: Control = PLAYER_CARD.instantiate()
		_root.add_child(card)
		card.place_in_corner(i)   # WK-216: corner i, outer edges on the CC-8.6 safe line (shared with MatchHUD)
		var col: Color = colors[i] if i < colors.size() else Color.WHITE
		var skin: String = str(skins[i]) if i < skins.size() else "pink"
		card.setup(i, col, skin)
		_cards.append(card)

## WK-10/WK-88 (CC-8.5): per-card NAME from PartyMatch.player_names() ("P3") + optional sub-tags from
## player_subtags() (the goat name — Trials is humans-only).
func set_labels(labels: Array, subs: Array = []) -> void:
	for i in range(mini(labels.size(), _cards.size())):
		if is_instance_valid(_cards[i]) and _cards[i].has_method("set_label"):
			_cards[i].set_label(str(labels[i]), str(subs[i]) if i < subs.size() else "")

func reset_scores() -> void:
	pass   # no score pips in TRIALS

func set_dead(_i: int, _dead: bool) -> void:
	pass   # a fall is a weightless respawn, not a death card

func animate_scores(_new_scores: Array) -> void:
	pass   # no score pips in TRIALS

# ------------------------------------------------------------------ live readouts
func _process(delta: float) -> void:
	if _warm_state < 2:
		_warm_victory(delta)   # WK-229
	if _runner == null:
		return
	var mode = _runner._mode
	if mode == null:
		return
	if _end_hidden:
		return   # WK-139: nothing re-shows the objective panel behind TRIALS COMPLETE!
	if Tuning.trials_panel_stage_pop and _stage_boundary_tick(mode, delta):   # WK-202 ux Fix 1
		_update_fuel()
		return
	var otype := "REACH_GOAL"
	if mode.has_method("objective_type"):
		otype = str(mode.objective_type())
	_shown_otype = otype   # WK-202
	var n := _update_home(mode, otype)
	_update_sub(mode, otype)
	_update_fuel()
	# SOLO (owner 2026-07-17: a permanent "GO" is not a HUD element): the home tracker and its pip
	# are hidden — the panel carries only the course hint, and vanishes entirely when there is none.
	_sub_label.visible = _sub_label.text != ""
	_home_panel.visible = n > 1 or _sub_label.text != "" or _hint_row.visible
	if _home_panel.visible and (_sub_label.text != "" or _hint_row.visible):   # WK-147: one goal surface
		var lg = _runner.get("_legend")
		if lg != null and is_instance_valid(lg) and lg.has_method("retire_goal"):
			lg.retire_goal()   # the panel carries the instruction -> the legend's gold chip steps aside
	if _stage_fx != "":
		return   # WK-202: the stage-change pop / pulse owns the dock until it ends
	_place_home_panel(mode, delta)

# ------------------------------------------------------------------ WK-202 ux Fix 1: stage-change pop
# docs/audit/2026-11-20_wk202_ux.md Fix 1. The HUD lives across stages, so the panel used to stay up from STAGE_END
# through SCOREBOARD (where the WK-101 prebuild already swaps in the NEXT course's hint) and then dwell + slide ~1000 px
# to the new course's dock during the intro. Now: STAGE_END / SCOREBOARD freeze the dock and the text (the HOME pips
# still fill in place). On the new stage the panel holds for Tuning.trials_panel_stage_settle_s (the old level's goal
# nodes are queue_free'd, so the camera target is only right a tick later), then places once against the new camera
# target: dock changed -> pop out at the old dock (old text) and pop in at the new dock (new text); same dock -> the
# text swaps under a small pulse. The dwell + slide stays the in-play path only (WK-158).
var _shown_stage := -1             # runner.stage_index the panel's text + dock belong to
var _shown_otype := "REACH_GOAL"   # objective type of that stage (the frozen pips read it)
var _shown_hint := ""              # hint string last applied to the panel ("" = none)
var _stage_fx := ""                # "" | "settle" | "out" | "in" | "pulse"
var _stage_fx_t := 0.0
var _stage_tw: Tween = null
var _pending_slot := -1
var pops := 0                      # QA: stage-change pops / pulses run (gbplay eval)
var _play_dimmed := false          # WK-202 ux Fix 2: the dock is blocked in play -> the panel is dimmed, not moved
var last_pick: Dictionary = {}     # WK-234b QA: the last stage-change dock pick {slot, costs, stage, terms} (gbplay eval)
var _last_terms: Dictionary = {}   # WK-234b QA: the rect lists the last _slot_costs call scored

## True when the boundary logic owns this frame (caller skips the normal content + placement pass).
func _stage_boundary_tick(mode, delta: float) -> bool:
	var st: String = str(_runner.get("state"))
	var sidx: int = int(_runner.get("stage_index"))
	if st == "STAGE_END" or st == "SCOREBOARD":
		if _home_panel.visible and _stage_fx == "":
			_update_home(mode, _shown_otype)   # the tracker fills its gold pips in place; nothing else moves
		return true
	if _shown_stage < 0:
		_shown_stage = sidx
	elif sidx != _shown_stage and _stage_fx == "":
		_shown_stage = sidx
		_stage_fx = "settle"
		_stage_fx_t = 0.0
	if _stage_fx == "settle":
		_stage_fx_t += delta
		if _stage_fx_t >= Tuning.trials_panel_stage_settle_s:
			_stage_boundary(mode)
		return true
	return _stage_fx == "out"

func _participants(mode) -> int:
	return int(mode.participant_count(_runner)) if mode.has_method("participant_count") else 0

func _content_snapshot() -> Dictionary:
	return {"sub": _sub_label.text, "hint": _shown_hint, "hint_vis": _hint_row.visible}

func _restore_content(s: Dictionary) -> void:
	_sub_label.text = str(s["sub"])
	_sub_label.visible = _sub_label.text != ""
	_shown_hint = str(s["hint"])
	if bool(s["hint_vis"]):
		_hint_key = ""
		_glyph_hint(_shown_hint)
	else:
		_hint_row.visible = false

## Apply the new stage's text, measure, pick the dock once (no hysteresis), and run the pop / pulse.
func _stage_boundary(mode) -> void:
	var was_vis: bool = _home_panel.visible
	var snap := _content_snapshot()
	var old_slot := _slot
	var otype := str(mode.objective_type()) if mode.has_method("objective_type") else "REACH_GOAL"
	_shown_otype = otype
	_update_sub(mode, otype)
	var new_vis: bool = _participants(mode) > 1 or _sub_label.text != "" or _hint_row.visible
	if was_vis or new_vis:
		pops += 1
	if not new_vis:
		if was_vis:
			_restore_content(snap)
			_pop_out(func() -> void:
				_home_panel.visible = false
				_reset_panel_fx()
				_panel_was_visible = false)
		else:
			_stage_fx = ""
		return
	var sz: Vector2 = _home_panel.get_combined_minimum_size()
	var best: int = _best_slot(mode, sz)
	if not was_vis:
		_show_at_slot(mode, best)
		_pop_in()
	elif best == old_slot:
		_show_at_slot(mode, best)
		_pulse()
	else:
		_restore_content(snap)
		_pending_slot = best
		_pop_out(func() -> void:
			_show_at_slot(mode, _pending_slot)
			_pop_in())

## Fill the panel with the CURRENT stage's text and put it at slot `idx` (no slide).
func _show_at_slot(mode, idx: int) -> void:
	var otype: String = _shown_otype
	_update_home(mode, otype)
	_update_sub(mode, otype)
	_sub_label.visible = _sub_label.text != ""
	_home_panel.visible = true
	var sz: Vector2 = _home_panel.get_combined_minimum_size()
	_home_panel.size = sz
	var slots := _slot_rects(sz)
	idx = clampi(idx, 0, slots.size() - 1)
	_slot = idx
	_slot_want = -1
	_home_panel.position = (slots[idx] as Rect2).position
	_panel_was_visible = true

func _kill_stage_tw() -> void:
	if _stage_tw != null and _stage_tw.is_valid():
		_stage_tw.kill()
	_stage_tw = null

func _reset_panel_fx() -> void:
	_kill_stage_tw()
	_play_dimmed = false
	_stage_fx = ""
	_home_panel.scale = Vector2.ONE
	_home_panel.modulate.a = 1.0

func _pop_out(done: Callable) -> void:
	_kill_stage_tw()
	_stage_fx = "out"
	_home_panel.pivot_offset = _home_panel.size * 0.5
	var t: float = Tuning.trials_panel_pop_out_s
	_stage_tw = create_tween()
	_stage_tw.tween_property(_home_panel, "scale", Vector2.ONE * Tuning.trials_panel_pop_out_scale, t) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_stage_tw.parallel().tween_property(_home_panel, "modulate:a", 0.0, t).set_ease(Tween.EASE_IN)
	_stage_tw.tween_callback(done)

func _pop_in() -> void:
	_kill_stage_tw()
	_stage_fx = "in"
	_home_panel.pivot_offset = _home_panel.size * 0.5
	_home_panel.scale = Vector2.ONE * Tuning.trials_panel_pop_in_scale
	_home_panel.modulate.a = 0.0
	var t: float = Tuning.trials_panel_pop_in_s
	var peak: float = Tuning.trials_panel_pop_in_peak
	_stage_tw = create_tween()
	_stage_tw.tween_property(_home_panel, "scale", Vector2.ONE * peak, t * 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_stage_tw.parallel().tween_property(_home_panel, "modulate:a", 1.0, t * 0.65)
	_stage_tw.tween_property(_home_panel, "scale", Vector2.ONE, t * 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_stage_tw.tween_callback(_reset_panel_fx)

func _pulse() -> void:
	_kill_stage_tw()
	_stage_fx = "pulse"
	_home_panel.pivot_offset = _home_panel.size * 0.5
	_home_panel.modulate.a = 1.0
	var h: float = Tuning.trials_panel_pulse_s * 0.5
	_stage_tw = create_tween()
	_stage_tw.tween_property(_home_panel, "scale", Vector2.ONE * Tuning.trials_panel_pulse_scale, h).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_stage_tw.tween_property(_home_panel, "scale", Vector2.ONE, h).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_stage_tw.tween_callback(_reset_panel_fx)

# ------------------------------------------------------------------ WK-87 objective-panel placement
## Candidate slot rects for a panel of size `sz` in the HUD's screen space. Order = preference rank.
## WK-202 (CD7-02): on a vertical course (goal rings across the top, goats on a deck at the bottom) all four WK-87
## slots were bad and bottom-centre won because players were only a soft cost, so the panel sat on the goat. With
## Tuning.trials_panel_more_slots the top-right slot uses the empty corner when there is no P2 card, and four more
## docks follow: bottom-left / bottom-right (the corner, or beside a P3 / P4 card) and mid-left / mid-right.
func _slot_rects(sz: Vector2) -> Array:
	var vs: Vector2 = _root.size
	var m: Vector2 = Tuning.tv_safe_inset(vs)   # WK-216: slot edge inset = the cards' safe line (was 24 px on both axes)
	var inner_l: float = m.x + CARD_W + SLOT_CARD_GAP
	var inner_r: float = vs.x - m.x - CARD_W - SLOT_CARD_GAP - sz.x
	var edge_r: float = vs.x - m.x - sz.x
	var more: bool = Tuning.trials_panel_more_slots
	var top_r: float = edge_r if more and not _card_at(1) else inner_r   # WK-202
	var out: Array = [
		Rect2(Vector2((vs.x - sz.x) * 0.5, m.y), sz),                        # 0 top-centre (classic)
		Rect2(Vector2(inner_l, m.y), sz),                                    # 1 top band, beside the P1 card
		Rect2(Vector2(maxf(top_r, inner_l), m.y), sz),                       # 2 top band, beside the P2 card (or its empty corner)
		Rect2(Vector2((vs.x - sz.x) * 0.5, vs.y - m.y - sz.y), sz),          # 3 bottom-centre
	]
	if more:   # WK-202
		var bot_y: float = vs.y - m.y - sz.y   # WK-216
		var mid_y := (vs.y - sz.y) * 0.5
		var bl: float = inner_l if _card_at(2) else m.x   # WK-216
		var br: float = inner_r if _card_at(3) else edge_r
		out.append(Rect2(Vector2(bl, bot_y), sz))                 # 4 bottom-left (corner, or beside the P3 card)
		out.append(Rect2(Vector2(maxf(br, bl), bot_y), sz))       # 5 bottom-right (corner, or beside the P4 card)
		out.append(Rect2(Vector2(m.x, mid_y), sz))                # 6 mid-left edge (WK-216: on the safe line)
		out.append(Rect2(Vector2(maxf(edge_r, m.x), mid_y), sz))  # 7 mid-right edge (WK-216)
	return out

## WK-202: is a PlayerCard shown in corner `c` (0 TL / 1 TR / 2 BL / 3 BR; card i sits in corner i)?
func _card_at(c: int) -> bool:
	return c < _cards.size() and is_instance_valid(_cards[c]) and (_cards[c] as Control).visible

## WK-202: screen rects of the visible corner PlayerCards (a slot must never cover one).
func _card_rects() -> Array:
	var out: Array = []
	for c in _cards:
		if is_instance_valid(c) and (c as Control).is_visible_in_tree():
			out.append((c as Control).get_global_rect())
	return out

## WK-202: world -> screen transform the panel is placed against. With Tuning.trials_panel_cam_target it is the frame the
## dynamic CameraController is easing TOWARD (_target_pos / _target_zoom), so the panel picks its final dock once at the
## stage intro instead of sweeping across the screen (top-right -> bottom-left -> mid-left) while the camera zooms out
## through 3-2-1. Falls back to the live canvas transform.
func _place_xf() -> Transform2D:
	var live: Transform2D = get_viewport().get_canvas_transform()
	if not Tuning.trials_panel_cam_target:
		return live
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null or not bool(cam.get("dynamic")) or cam.get("_target_zoom") == null:
		return live
	var z: float = float(cam.get("_target_zoom"))
	var tp: Vector2 = cam.get("_target_pos")
	if z <= 0.0:
		return live
	var half: Vector2 = get_viewport().get_visible_rect().size * 0.5
	return Transform2D(0.0, Vector2(z, z), 0.0, half - tp * z)

## WK-252: where player i respawns now (its latched Trials checkpoint, else the start-gate seat).
func _wk252_spawn(i: int) -> Vector2:
	var md = _runner.get("_mode")
	if md != null and md.has_method("respawn_position"):
		var rp: Variant = md.respawn_position(_runner, i)
		if rp is Vector2:
			return rp
	return _runner._spawn_at(i)

## WK-202 (CD7-02): screen footprint of each participant's spawn - the goat, its P# tag and the start deck under it.
## World rect around PartyMatch._spawn_at(i) (the point the runner spawns / respawns player i at), sized by the
## Tuning.trials_panel_spawn_* block, plus a screen-px band above for the tag and a clearance on every side; and the
## whole start deck under that spawn (_deck_world_rect), so a wide floor's unused end is not covered either.
func _spawn_screen_rects(only_hot: bool = false) -> Array:
	var out: Array = []
	if not Tuning.trials_panel_spawn_avoid or _runner == null or not _runner.has_method("_spawn_at"):
		return out
	var xf: Transform2D = _place_xf()   # WK-202: the camera's settle frame, not its mid-zoom frame
	var hw: float = Tuning.trials_panel_spawn_half_w
	var cl: float = Tuning.trials_panel_spawn_clear
	var players: Array = _runner.players
	var dcl: float = Tuning.trials_panel_deck_clear
	for i in range(players.size()):
		if only_hot:   # WK-202 ux Fix 2: only a goat that is dead (respawn pending) or spawn-protected
			var p = players[i]
			if not is_instance_valid(p) or not (p.is_dead() or float(p.get("_spawn_protect")) > 0.0):
				continue
			# WK-234b: a protected goat that has already flown off its spawn (every goat, the first 1.3 s of a stage) leaves
			# nothing there to keep clear; without this a bottom dock blinked dim as the camera climbed off the start deck.
			var near: float = Tuning.trials_panel_hot_spawn_near
			if near > 0.0 and not p.is_dead() and (p.global_position as Vector2).distance_to(_wk252_spawn(i)) > near:
				continue
		var sp: Vector2 = _wk252_spawn(i) if only_hot else _runner._spawn_at(i)   # WK-252: a respawn lands on its checkpoint
		var a: Vector2 = xf * (sp + Vector2(-hw, -Tuning.trials_panel_spawn_up))
		var b: Vector2 = xf * (sp + Vector2(hw, Tuning.trials_panel_spawn_down))
		var r := Rect2(a, b - a).abs().grow_individual(cl, cl + Tuning.trials_panel_spawn_tag_px, cl, cl)
		var deck: Rect2 = _deck_world_rect(sp)
		var deck_r := Rect2()
		if deck.has_area():
			var da: Vector2 = xf * deck.position
			var db: Vector2 = xf * deck.end
			deck_r = Rect2(da, db - da).abs().grow(dcl)
			# WK-234b: the footprint's fixed spawn_down reached ~20 px of empty sky BELOW the start deck (4P SKY LADDER: a
			# bottom dock under the deck then dimmed through the 1.3 s spawn protection); with the deck found, stop at its edge.
			if Tuning.trials_panel_spawn_clip_deck and r.end.y > deck_r.end.y:
				r.size.y = maxf(deck_r.end.y - r.position.y, 0.0)
		out.append(r)
		if deck_r.has_area():
			out.append(deck_r)
	return out

## WK-202: world rect of the start deck under spawn `sp` - the first LAYER_SURFACES body a ray straight down
## (Tuning.trials_panel_deck_probe) hits, measured from its rectangle collision shape. Rect2() when there is none.
func _deck_world_rect(sp: Vector2) -> Rect2:
	var probe: float = Tuning.trials_panel_deck_probe
	if probe <= 0.0 or not (_runner is Node2D):
		return Rect2()
	var space: PhysicsDirectSpaceState2D = (_runner as Node2D).get_world_2d().direct_space_state
	if space == null:
		return Rect2()
	var q := PhysicsRayQueryParameters2D.create(sp, sp + Vector2(0.0, probe), LevelLoader.LAYER_SURFACES)
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return Rect2()
	var body: Object = hit.get("collider")
	if not (body is Node):
		return Rect2()
	for c in (body as Node).get_children():
		if c is CollisionShape2D and (c as CollisionShape2D).shape is RectangleShape2D:
			var cs := c as CollisionShape2D
			var half: Vector2 = (cs.shape as RectangleShape2D).size * 0.5
			var gx: Transform2D = cs.global_transform
			var p0: Vector2 = gx * (-half)
			var p1: Vector2 = gx * half
			return Rect2(p0, p1 - p0).abs()
	return Rect2()

## On-screen footprints of every camera-framed objective (TrialsMode.camera_focus_points - the same
## seam the camera uses), widened to the goal node's own w/h when one sits on the point.
func goal_screen_rects(mode = null) -> Array:
	var split: Array = _focus_rects_split(mode)
	return (split[0] as Array) + (split[1] as Array)

## WK-158 (CD4-07c): [goals, movers]. A focus point with a goal node sitting on it (goal_gate / goal_zone / trials_target)
## is a GOAL; one without (the PHYSICS_PUZZLE ball) is a MOVER. The ball used to cost like a goal, so a ball flight
## under the top-centre panel threw it to the top-left mid-course and back. Movers now cost Tuning.trials_panel_mover_cost
## per px^2 (0 = ignored); goals keep COST_GOAL.
func _focus_rects_split(mode = null, clear: float = GOAL_CLEAR) -> Array:
	if mode == null and _runner != null:
		mode = _runner._mode
	var out: Array = []
	var movers: Array = []
	if mode == null or not mode.has_method("camera_focus_points"):
		return [out, movers]
	var pts: Array = mode.camera_focus_points(_runner)
	if pts.is_empty():
		return [out, movers]
	var xf: Transform2D = _place_xf()   # WK-202: the camera's settle frame, not its mid-zoom frame
	var zoom: float = xf.get_scale().x
	var sized: Array = []
	for grp in ["goal_gate", "goal_zone", "trials_target"]:
		for g in get_tree().get_nodes_in_group(grp):
			if g is Node2D and ("w" in g) and ("h" in g):
				sized.append(g)
	for fp in pts:
		var wp: Vector2 = fp
		var half := Vector2(GOAL_FOOT_MIN, GOAL_FOOT_MIN)
		var on_goal := false   # WK-158
		for g in sized:
			if is_instance_valid(g) and (g as Node2D).global_position.distance_to(wp) < 1.0:
				half = half.max(Vector2(float(g.w), float(g.h)) * 0.5)
				on_goal = true
		var c: Vector2 = xf * wp
		var hs: Vector2 = half * zoom + Vector2(clear, clear)
		if on_goal or not Tuning.trials_panel_split_movers:
			out.append(Rect2(c - hs, hs * 2.0))
		else:
			movers.append(Rect2(c - hs, hs * 2.0))   # WK-158
	return [out, movers]

func _player_screen_rects() -> Array:
	var out: Array = []
	var xf: Transform2D = _place_xf()   # WK-202: the camera's settle frame, not its mid-zoom frame
	var hs: Vector2 = Vector2(PLAYER_FOOT, PLAYER_FOOT) * xf.get_scale().x
	for p in _runner.players:
		if is_instance_valid(p) and not p.is_dead():
			out.append(Rect2((xf * (p.global_position as Vector2)) - hs, hs * 2.0))
	return out

## Visible rects of the stage-1 controls legend + WK-15 goal chip (PartyMatch._legend), while shown.
func _legend_rects() -> Array:
	var out: Array = []
	var lg = _runner.get("_legend")
	if lg == null or not is_instance_valid(lg) or not lg.visible:
		return out
	var lroot: Control = lg.get_node_or_null("Root")
	if lroot == null:
		return out
	for c in lroot.get_children():
		if c is Control and (c as Control).is_visible_in_tree() and (c as Control).modulate.a > 0.05:
			out.append((c as Control).get_global_rect())
	return out

static func _overlap(r: Rect2, list: Array) -> float:
	var a := 0.0
	for o in list:
		var ix: Rect2 = r.intersection(o as Rect2)
		a += ix.get_area()
	return a

func _slot_cost(r: Rect2, rank: int, goals: Array, legend: Array, plrs: Array, movers: Array = [],
		spawns: Array = [], cards: Array = [], surfs: Array = [], lanes: Array = []) -> float:
	return COST_GOAL * _overlap(r, goals) + COST_LEGEND * _overlap(r, legend) \
		+ COST_PLAYER * _overlap(r, plrs) + COST_RANK * float(rank) \
		+ Tuning.trials_panel_mover_cost * _overlap(r, movers) \
		+ Tuning.trials_panel_spawn_cost * _overlap(r, spawns) \
		+ Tuning.trials_panel_card_cost * _overlap(r, cards) \
		+ Tuning.trials_panel_surface_cost * _overlap(r, surfs) \
		+ Tuning.trials_panel_lane_cost * _overlap(r, lanes)   # WK-158 movers, WK-202 spawns + cards, WK-234b surfaces + lanes

## Cost of every slot in `slots` (same order) for the current frame.
func _slot_costs(mode, slots: Array) -> Array:
	var split: Array = _focus_rects_split(mode)   # WK-158: goals hard, the ball (a mover) at its own weight
	var goals: Array = split[0]
	var movers: Array = split[1]
	goals.append_array(_wk210b_marker_rects())   # WK-210b: an off-screen goal's edge marker counts like the goal itself
	var legend := _legend_rects()
	var plrs := _player_screen_rects()
	var spawns := _spawn_screen_rects()   # WK-202
	var cards := _card_rects()            # WK-202
	var surfs := _surface_screen_rects()  # WK-234b
	var lanes := _lane_screen_rects(mode) # WK-234b
	_last_terms = {"goals": goals, "legend": legend, "plrs": plrs, "spawns": spawns, "cards": cards, "surfs": surfs, "lanes": lanes}   # WK-234b QA
	var costs: Array = []
	for i in range(slots.size()):
		costs.append(_slot_cost(slots[i], i, goals, legend, plrs, movers, spawns, cards, surfs, lanes))
	return costs

## WK-234b (docs/audit/2026-11-21_wk232a_ux.md item 3): screen rects, in the settle frame (_place_xf), of the course
## surfaces in view - every LAYER_SURFACES body's rectangle shapes, grown by Tuning.trials_panel_surface_clear - so a dock
## never hides a pad (FS9 THE CLIMB 2P: slot 1 covered ~18 px of every left-column pad as the camera climbed). The start
## decks are left out while WK-202's spawn cost (20 / px^2) already covers them.
func _surface_screen_rects() -> Array:
	var out: Array = []
	if not Tuning.trials_panel_surface_avoid or not (_runner is Node2D) or _root == null:
		return out
	var space: PhysicsDirectSpaceState2D = (_runner as Node2D).get_world_2d().direct_space_state
	if space == null:
		return out
	var xf: Transform2D = _place_xf()
	var inv: Transform2D = xf.affine_inverse()
	var vs: Vector2 = _root.size
	var w0: Vector2 = inv * Vector2.ZERO
	var w1: Vector2 = inv * vs
	var wr := Rect2(w0, w1 - w0).abs()
	if not wr.has_area():
		return out
	var box := RectangleShape2D.new()
	box.size = wr.size
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = box
	q.transform = Transform2D(0.0, wr.get_center())
	q.collision_mask = LevelLoader.LAYER_SURFACES
	q.collide_with_bodies = true
	q.collide_with_areas = false
	var hits: Array = space.intersect_shape(q, Tuning.trials_panel_surface_max)
	var decks: Array = []
	if Tuning.trials_panel_spawn_avoid and _runner.has_method("_spawn_at"):
		for i in range((_runner.players as Array).size()):
			var d: Rect2 = _deck_world_rect(_runner._spawn_at(i))
			if d.has_area():
				decks.append(d)
	var seen := {}
	var cl: float = Tuning.trials_panel_surface_clear
	for h in hits:
		var body: Object = (h as Dictionary).get("collider")
		if not (body is Node) or seen.has(body):
			continue
		seen[body] = true
		if _freeing(body as Node):
			continue   # the previous course's bodies are queue_free'd but still in the physics space at the stage-change pick
		for c in (body as Node).get_children():
			if not (c is CollisionShape2D) or (c as CollisionShape2D).disabled or not ((c as CollisionShape2D).shape is RectangleShape2D):
				continue
			var cs := c as CollisionShape2D
			var half: Vector2 = (cs.shape as RectangleShape2D).size * 0.5
			var gx: Transform2D = cs.global_transform
			var p0: Vector2 = gx * (-half)
			var p1: Vector2 = gx * half
			var wrect := Rect2(p0, p1 - p0).abs()
			var is_deck := false
			for d in decks:
				if (d as Rect2).is_equal_approx(wrect):
					is_deck = true
					break
			if is_deck:
				continue
			var sa: Vector2 = xf * wrect.position
			var sb: Vector2 = xf * wrect.end
			out.append(Rect2(sa, sb - sa).abs().grow(cl))
	return out

## WK-234b: true when `n` or an ancestor is queued for deletion (PartyMatch._load_stage frees the old level's top nodes).
static func _freeing(n: Node) -> bool:
	while n != null:
		if n.is_queued_for_deletion():
			return true
		n = n.get_parent()
	return false

## WK-234b: REACH_GOAL climb lanes in the settle frame. The seats heading for the same goal ring (the nearest to each spawn)
## share ONE lane: a straight band from the seats' centre to that ring, Tuning.trials_panel_lane_half_w (world) wider than the
## seat row on each side, + trials_panel_lane_clear screen px. Tiled along its major axis into non-overlapping rects (so a
## diagonal lane is a staircase, not its bounding box), clipped to the screen. 4P SKY LADDER: four vertical lanes, one per ring.
func _lane_screen_rects(mode) -> Array:
	var out: Array = []
	if not Tuning.trials_panel_lane_avoid or _runner == null or not _runner.has_method("_spawn_at") or _root == null:
		return out
	if mode == null or not mode.has_method("objective_type") or str(mode.objective_type()) != "REACH_GOAL":
		return out
	var rings: Array = []
	for g in get_tree().get_nodes_in_group("goal_gate"):
		if g is Node2D and not _freeing(g as Node):
			rings.append((g as Node2D).global_position)
	if rings.is_empty():
		return out
	var groups := {}   # ring index -> [seat spawn points]
	for i in range((_runner.players as Array).size()):
		var sp: Vector2 = _runner._spawn_at(i)
		var best := 0
		for k in range(rings.size()):
			if sp.distance_squared_to(rings[k]) < sp.distance_squared_to(rings[best]):
				best = k
		if not groups.has(best):
			groups[best] = []
		(groups[best] as Array).append(sp)
	var xf: Transform2D = _place_xf()
	var zoom: float = xf.get_scale().x
	var screen := Rect2(Vector2.ZERO, _root.size)
	for k in groups:
		var seats: Array = groups[k]
		var mid := Vector2.ZERO
		for s in seats:
			mid += s as Vector2
		mid /= float(seats.size())
		var ring: Vector2 = rings[k]
		var perp: Vector2 = (ring - mid).normalized().orthogonal()
		var spread := 0.0   # the seat row's half-extent ACROSS the lane (a row heading up widens it; heading sideways it does not)
		for s in seats:
			spread = maxf(spread, absf(((s as Vector2) - mid).dot(perp)))
		var a: Vector2 = xf * mid
		var b: Vector2 = xf * ring
		var d: Vector2 = b - a
		var hs: float = (Tuning.trials_panel_lane_half_w + spread) * zoom + Tuning.trials_panel_lane_clear
		var vertical: bool = absf(d.y) >= absf(d.x)
		var major: float = absf(d.y) if vertical else absf(d.x)
		if major < 1.0:
			continue
		var n: int = maxi(1, ceili(major / maxf(hs * 2.0, 8.0)))
		var step: float = major / float(n)
		for t in range(n):
			var c: Vector2 = a + d * ((float(t) + 0.5) / float(n))
			var r := Rect2(c - Vector2(hs, step * 0.5), Vector2(hs * 2.0, step)) if vertical \
				else Rect2(c - Vector2(step * 0.5, hs), Vector2(step, hs * 2.0))
			var clip: Rect2 = r.intersection(screen)
			if clip.has_area():
				out.append(clip)
	return out

## WK-210b: screen rects of the off-screen goal markers (Root/GoalMarkers, scenes/ui/GoalMarkers.tscn) - [] if absent.
func _wk210b_marker_rects() -> Array:
	var gm: Node = _root.get_node_or_null("GoalMarkers") if _root != null else null
	return gm.planned_rects() if gm != null and gm.has_method("planned_rects") else []

## WK-202 ux Fix 2 (WK-158 re-proof): during play (COMBAT / SUDDEN_DEATH) the dock NEVER moves. The camera re-framing
## as the goats climb used to promote the panel to a better-ranked slot (2P FLIGHT SCHOOL 2 + 3, ~1.3 s in) or push it
## off the goal when the camera centres on the arriving goats (2P FLIGHT SCHOOL 1: the ring slides under top-centre).
## With Tuning.trials_panel_play_sticky the dock holds and, while it is BLOCKED - the bare goal (no GOAL_CLEAR pad)
## or the spawn of a goat that is dead or spawn-protected (a respawn) is under it - the panel dims to
## trials_panel_play_dim_alpha (the WK-156 legend-chip grammar) so the goal / goat reads through. Cards never move
## during play, so they are not part of the test. Intro / countdown keep the full cost + hysteresis path.
func _play_sticky() -> bool:
	if not Tuning.trials_panel_play_sticky or _runner == null:
		return false
	var st: String = str(_runner.get("state"))
	return st == "COMBAT" or st == "SUDDEN_DEATH"

## `held` = the panel is already dimmed: it stays dimmed until the overlap is fully gone (no flicker on the edge).
func _slot_blocked(mode, r: Rect2, held: bool = false) -> bool:
	var lim: float = 0.0 if held else Tuning.trials_panel_play_block_px2
	var raw: Array = _focus_rects_split(mode, 0.0)[0]
	if _overlap(r, raw) > lim:
		return true
	return _overlap(r, _respawn_screen_rects()) > lim

## Spawn footprints (goat + tag + deck, as _spawn_screen_rects) of the players who are dead (a respawn is pending) or
## spawn-protected (just respawned) - the only spawns that matter mid-course.
func _respawn_screen_rects() -> Array:
	return _spawn_screen_rects(true)

## WK-202: the cheapest slot for a panel of size `sz`, no hysteresis (the stage-change pick).
func _best_slot(mode, sz: Vector2) -> int:
	var costs: Array = _slot_costs(mode, _slot_rects(sz))
	var best := 0
	for i in range(costs.size()):
		if float(costs[i]) < float(costs[best]):
			best = i
	last_pick = {"slot": best, "costs": costs, "stage": _shown_stage, "terms": _last_terms}   # WK-234b QA read surface
	return best

func _place_home_panel(mode, delta: float) -> void:
	if not _home_panel.visible:
		_panel_was_visible = false
		return
	var sz: Vector2 = _home_panel.get_combined_minimum_size()
	_home_panel.size = sz
	var slots := _slot_rects(sz)
	if _slot >= slots.size():
		_slot = -1   # WK-202: the slot list shrank (trials_panel_more_slots flipped live) -> re-snap
	var snap := not _panel_was_visible or _slot < 0
	# WK-234b: the sticky in-play branch never reads the costs (the surface query + lanes are per-frame work) -> skip them
	var costs: Array = [] if (not snap and _play_sticky()) else _slot_costs(mode, slots)
	var best := 0
	var best_cost := INF
	for i in range(costs.size()):
		if float(costs[i]) < best_cost:
			best_cost = float(costs[i])
			best = i
	_panel_was_visible = true
	if snap:
		_slot = best
		_slot_want = -1
	elif _play_sticky():
		_slot_want = -1   # WK-202 ux Fix 2: in play the dock never moves; a blocked dock dims instead (below)
		_play_dimmed = _slot_blocked(mode, slots[_slot], _play_dimmed)
	elif best != _slot and best_cost < float(costs[_slot]) - SLOT_SWITCH_MARGIN:
		if _slot_want != best:
			_slot_want = best
			_slot_want_t = 0.0
		_slot_want_t += delta
		if _slot_want_t >= SLOT_DWELL:
			_slot = best
			_slot_want = -1
	else:
		_slot_want = -1
	if not _play_sticky():
		_play_dimmed = false
	var want_a: float = Tuning.trials_panel_play_dim_alpha if _play_dimmed else 1.0   # WK-202 ux Fix 2
	_home_panel.modulate.a = move_toward(_home_panel.modulate.a, want_a,
		delta * (1.0 - Tuning.trials_panel_play_dim_alpha) / maxf(Tuning.trials_panel_play_dim_fade_s, 0.01))
	var target: Vector2 = (slots[_slot] as Rect2).position
	if snap:
		_home_panel.position = target
	else:
		_home_panel.position = _home_panel.position.lerp(target, 1.0 - exp(-SLOT_SLIDE_RATE * delta))

## QA read surface (gbplay eval / scratch tests): panel rect, chosen slot, goal footprints.
func objective_panel_debug() -> Dictionary:
	return {"panel": _home_panel.get_global_rect(), "visible": _home_panel.is_visible_in_tree(),
		"slot": _slot, "goals": goal_screen_rects(), "spawns": _spawn_screen_rects(), "cards": _card_rects(), "fx": _stage_fx, "dimmed": _play_dimmed, "alpha": _home_panel.modulate.a,
		"surfaces": _surface_screen_rects(), "lanes": _lane_screen_rects(_runner._mode if _runner != null else null)}   # WK-202, WK-234b

## The HOME tracker: "n of N HOME" + one skin-colored pip per participant, filled by player_done
## (or SURVIVE progress) — MULTIPLAYER ONLY (owner 2026-07-17: solo showed a permanent "GO", which
## is a countdown word, not a HUD element; solo gets no tracker at all). Returns participant count.
func _update_home(mode, otype: String) -> int:
	var n := 0
	if mode.has_method("participant_count"):
		n = int(mode.participant_count(_runner))
	var home := 0
	if mode.has_method("home_count"):
		home = int(mode.home_count(_runner))
	var solo := n <= 1
	_home_label.visible = not solo
	if not solo:
		_home_label.text = "%d of %d  HOME" % [home, n]
	for i in range(MAX_PIPS):
		var pip: Dictionary = _pips[i]
		var root: Panel = pip["root"]
		if solo or i >= n:
			root.visible = false
			continue
		root.visible = true
		var ratio := 0.0
		var done := false
		if mode.has_method("player_done"):
			done = bool(mode.player_done(_runner, i))
		if otype == "SURVIVE" and mode.has_method("survive_ratio"):
			ratio = float(mode.survive_ratio(_runner, i))
		else:
			ratio = 1.0 if done else 0.0
		_paint_pip(pip, i, ratio, done)
	return n

## Paint one pip: a skin-colored fill rising from the bottom by `ratio`; a full/done pip locks to gold.
func _paint_pip(pip: Dictionary, idx: int, ratio: float, done: bool) -> void:
	var root: Panel = pip["root"]
	var fill: Panel = pip["fill"]
	var pad := 6.0
	var sz: Vector2 = root.size
	var iw: float = maxf(0.0, sz.x - pad * 2.0)
	var ih: float = maxf(0.0, sz.y - pad * 2.0)
	var fh: float = ih * clampf(ratio, 0.0, 1.0)
	fill.position = Vector2(pad, pad + (ih - fh))
	fill.size = Vector2(iw, fh)
	var col: Color = _skin_color(idx)
	var sb := fill.get_theme_stylebox("panel")
	if sb is StyleBoxFlat:
		(sb as StyleBoxFlat).bg_color = PIP_DONE if done else col

func _skin_color(idx: int) -> Color:
	if idx >= 0 and idx < _skin_colors.size():
		var c = _skin_colors[idx]
		if c is Color:
			return c
	return Color(0.29, 0.83, 0.95, 1.0)

## WK-29 (CC-1.6 / WK-29 accept "Trials no longer says HOLD A / SPACE"): course hints written with a dual button
## token ("A / SPACE", "X / K", authored in the course JSON) show the button as the ONE glyph component instead,
## in the shared device kind: pad glyph for pads, the key cap (PadGlyph.KEYS_PLAY) for keyboard only, both on a
## mixed couch. Returns false (plain text) when the hint names no button.
func _glyph_hint(h: String) -> bool:
	if _hint_re == null:
		_hint_re = RegEx.new()
		_hint_re.compile("^(.*?)\\b([ABXY]) / [A-Z]+\\b(.*)$")
	var kind: String = PadGlyph.shared_kind()
	var key := h + "|" + kind
	if key == _hint_key:
		return _hint_row.visible
	_hint_key = key
	var m: RegExMatch = _hint_re.search(h)
	if m == null:
		_hint_row.visible = false
		return false
	var spec: Array = PadGlyph.shared_spec(m.get_string(2), "play", true)
	_hint_pre.text = m.get_string(1).strip_edges()
	_hint_pre.visible = _hint_pre.text != ""
	_hint_glyph.setup(str(spec[0]))
	_hint_slash.visible = spec.size() > 1
	_hint_glyph2.visible = spec.size() > 1
	if spec.size() > 1:
		_hint_glyph2.setup(str(spec[1]))
	_hint_post.text = m.get_string(3).strip_edges()
	_hint_post.visible = _hint_post.text != ""
	_hint_row.visible = true
	return true

## Per-type neutral secondary readout — never a clock, never a score. A course-authored HINT line
## (owner 2026-07-16 tutorials) takes the slot when present.
func _update_sub(mode, otype: String) -> void:
	if mode.has_method("hint") and str(mode.hint()) != "":
		var h := str(mode.hint())
		_shown_hint = h   # WK-202
		if _glyph_hint(h):
			_sub_label.text = ""
		else:
			_hint_row.visible = false
			_sub_label.text = h
		return
	_shown_hint = ""   # WK-202
	_hint_row.visible = false
	match otype:
		"SURVIVE":
			_sub_label.text = "SURVIVE %.0fs" % float(mode.survive_target()) if mode.has_method("survive_target") else "SURVIVE"
		"DESTROY_ALL":
			_sub_label.text = "BLOCKS %d" % int(mode.blocks_remaining(_runner)) if mode.has_method("blocks_remaining") else "SMASH ALL"
		"PHYSICS_PUZZLE":
			_sub_label.text = "BALL -> GOAL"
		"COLLECT_ALL":
			if mode.has_method("tokens_total"):
				_sub_label.text = "TOKENS %d / %d" % [int(mode.tokens_collected(_runner)), int(mode.tokens_total())]
			else:
				_sub_label.text = "COLLECT ALL"
		"PRECISION_LAND":
			if mode.has_method("pads_total"):
				_sub_label.text = "PADS %d / %d" % [int(mode.pads_landed(_runner)), int(mode.pads_total())]
			else:
				_sub_label.text = "SOFT-LAND ALL"
		_:
			_sub_label.text = ""   # REACH_GOAL: the home tracker alone

func _update_fuel() -> void:
	# drive each participant's corner card from their own player (per-player fuel, not one shared bar)
	var players: Array = _runner.players
	for i in range(_cards.size()):
		var card: Control = _cards[i]
		if not is_instance_valid(card):
			continue
		if i < players.size() and is_instance_valid(players[i]):
			var p = players[i]
			card.set_fuel(p.get_fuel_ratio(), p.fuel_locked)
			card.set_powerup(p.held_powerup)

# ------------------------------------------------------------------ CENTER banner (frozen / pre-round)
func show_center(text: String, color: Color, hold: float, sub := "") -> void:
	if Tuning.wk248_on and _runner != null and _wk248_routes(text):   # WK-248: 3 / 2 / 1 + BOUNCE! go to the Call Spot
		if _center_tw != null and _center_tw.is_valid():   # WK-248
			_center_tw.kill()   # WK-248
		_center_box.visible = false   # WK-248 (not hide_center: that also runs the PLAY AGAIN restore)
		if text == "BOUNCE!":   # WK-248
			_call.show_call(text, color)   # WK-248
		else:   # WK-248
			_call.show_digit(text)   # WK-248
		return   # WK-248
	_center_prompt.visible = false
	_center_text.text = text
	_center_text.add_theme_color_override("font_color", color)
	_center_sub.text = sub
	_center_sub.visible = sub != ""
	if _center_tw != null and _center_tw.is_valid():
		_center_tw.kill()
	_center_box.visible = true
	_center_box.modulate.a = 1.0
	_center_box.reset_size()
	_center_box.pivot_offset = _center_box.size * 0.5
	_center_box.scale = Vector2(0.3, 0.3)
	_center_tw = create_tween()
	_center_tw.tween_property(_center_box, "scale", Vector2.ONE, POP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hold >= 0.0:
		_center_tw.tween_interval(hold)
		_center_tw.tween_property(_center_box, "modulate:a", 0.0, POP_OUT)
		_center_tw.parallel().tween_property(_center_box, "scale", Vector2(1.25, 1.25), POP_OUT)
		_center_tw.tween_callback(hide_center)

func hide_center() -> void:
	if _center_tw != null and _center_tw.is_valid():
		_center_tw.kill()
	_center_box.visible = false
	_center_box.modulate.a = 1.0
	_center_box.scale = Vector2.ONE
	_center_prompt.visible = false
	_match_panel.visible = false
	_match_hints.visible = false
	if _victory != null and _victory.is_live():
		_victory.dismiss()   # WK-142: PLAY AGAIN starts a new stage
	if not _goats_hidden.is_empty():
		_hide_world_goats(false)   # WK-158
	if _end_hidden:
		_set_end_hidden(false)   # WK-139: a new stage (PLAY AGAIN) brings the combat HUD back

## WK-139 (UX4-07): hide / restore the combat HUD around the match-end panel. The objective panel is re-evaluated by
## _process on the next frame once restored.
func _set_end_hidden(on: bool) -> void:
	_end_hidden = on
	for c in _cards:
		if is_instance_valid(c):
			(c as Control).visible = not on
	if on:
		_reset_panel_fx()      # WK-202: no pop survives into the end screen
		_shown_stage = -1      # WK-202: PLAY AGAIN's first stage places fresh (snap), not as a stage change
		_home_panel.visible = false
		_top_label.visible = false
		_panel_was_visible = false

# ------------------------------------------------------------------ MATCH END (set summary panel)
func show_match_end(text: String, color: Color, subline: String) -> void:
	hide_center()
	_set_end_hidden(true)   # WK-139
	_clear_match_buttons()
	if _present_victory():   # WK-142: the celebration replaces the cream panel
		return
	_gate.open()   # the end screen "appears" now: presses must begin after this and the row arms >= 1.0 s later
	_match_text.text = text
	_match_text.add_theme_color_override("font_color", color)
	_match_sub.text = subline   # WK-35: cream ToyPanel keeps its chocolate rim (no navy, no recoloured rim)
	_match_panel.visible = true
	_match_panel.modulate.a = 1.0
	_match_panel.reset_size()
	_match_panel.pivot_offset = _match_panel.size * 0.5
	_match_panel.scale = Vector2(0.3, 0.3)
	var tw := create_tween()
	tw.tween_property(_match_panel, "scale", Vector2.ONE, POP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ MATCH END button row (VictoryScreen bar)
## Build a real focusable button row inside the MatchPanel — the actionable end-state, NOT a caption.
## specs = [{ "text": String, "id": StringName }, ...]; first button takes default focus (the primary
## style follows focus, WK-14), the LAST button is the safe menu_back target. Mirrors VictoryScreen's focus juice exactly.
## PartyMatch calls this once, after its PROMPT_GUARD arm lock, and wires match_button_pressed.
func show_match_buttons(specs: Array) -> void:
	if _victory != null and _victory.is_live():
		_victory.allow_row()   # WK-142: the celebration owns the row (its NEXT / PLAY AGAIN / SETUP / QUIT)
		return
	_clear_match_buttons()
	_match_focus = 0
	_match_armed = false
	for i in range(specs.size()):
		var spec: Dictionary = specs[i]
		var b := Button.new()
		b.text = str(spec.get("text", ""))
		b.focus_mode = Control.FOCUS_NONE   # manual focus (VictoryScreen model) — no built-in nav
		b.custom_minimum_size = MATCH_BTN_MIN
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.theme_type_variation = &"ShellBtn"   # WK-14: FocusRow swaps the focused one to primary
		b.set_meta("id", spec.get("id", &""))
		var idx := i
		b.pressed.connect(func() -> void:
			if _match_armed and _gate.mouse_may_act():
				_activate_match(idx))
		_match_row.add_child(b)
		_match_btns.append(b)
	await get_tree().process_frame
	if _match_row == null:
		return
	for b: Button in _match_btns:
		b.pivot_offset = b.size * 0.5
	_match_row.modulate.a = 0.0
	_match_hints.visible = true   # WK-139: "A Select · B Quit" appears with the row it describes
	_match_hints.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_match_row, "modulate:a", 1.0, 0.2)
	tw.parallel().tween_property(_match_hints, "modulate:a", 1.0, 0.2)
	_arm_match()

func _clear_match_buttons() -> void:
	_match_armed = false
	if _match_pulse != null and _match_pulse.is_valid():
		_match_pulse.kill()
	if _match_row != null and is_instance_valid(_match_row):
		_match_row.queue_free()
	_match_btns.clear()
	_match_row = HBoxContainer.new()
	_match_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_match_row.add_theme_constant_override("separation", 30)
	_match_box.add_child(_match_row)
	_match_box.move_child(_match_row, _match_hints.get_index())   # WK-139: the glyph footer stays under the row

func _arm_match() -> void:
	_match_armed = true
	_set_match_focus(0)

## Gate verb (armed + fresh + joined device). The row may still be fading in; it acts once built + armed.
func _on_match_verb(v: String, _key: String) -> void:
	if not _match_armed or _match_btns.is_empty():
		return
	match v:
		"left":
			_set_match_focus((_match_focus + _match_btns.size() - 1) % _match_btns.size())
		"right":
			_set_match_focus((_match_focus + 1) % _match_btns.size())
		"accept":
			_activate_match(_match_focus)
		"back":
			# first back = focus the safe QUIT option (last); second back = take it (VictoryScreen rule)
			var qi := _match_btns.size() - 1
			if _match_focus == qi:
				_activate_match(qi)
			else:
				_set_match_focus(qi)

func _set_match_focus(i: int) -> void:
	_match_focus = i
	_match_pulse = FocusRow.row(self, _match_btns, i, _match_pulse)   # WK-14: shared focus look (CC-5.1)

func _activate_match(i: int) -> void:
	if not _match_armed or i < 0 or i >= _match_btns.size():
		return
	_match_armed = false   # one activation per row life — repeated accepts can't double-fire
	AudioManager.play_ui("ui_confirm")   # WK-45
	if _match_btns[i].get_meta("id") == &"menu":
		GameConfig.quit_to_modes = true   # WK-144: QUIT TO MENU lands on mode select, lobby cleared
	match_button_pressed.emit(_match_btns[i].get_meta("id"))

# ------------------------------------------------------------------ WK-142 TRIALS celebration

## Build the celebration's data from the runner + TrialsMode and present it. False if it could not load.
func _present_victory() -> bool:
	_finish_warm()   # WK-229: normally a no-op (warmed long ago); a very short circuit finishes the loads here
	_warm_state = 2
	if not _ensure_victory():
		return false
	var mode = _runner._mode if _runner != null else null
	var sid: String = str(mode.set_id) if mode != null and "set_id" in mode else "campaign"
	var circ: Dictionary = TrialsMode.circuit_info(sid)
	if circ.is_empty():
		circ = {"id": sid, "name": "TRIALS", "color": Color("#ffd23f"), "courses": 0, "crest": ""}
	if mode != null and mode.has_method("course_count"):
		circ["courses"] = int(mode.course_count())
	var nid: String = TrialsMode.next_circuit_id(sid)
	var goats: Array = []
	var players: Array = _runner.players if _runner != null else []
	for i in range(players.size()):
		var p = players[i]
		if not is_instance_valid(p):
			continue
		goats.append({
			"idx": i,
			"name": str(_runner.player_name(i)) if _runner.has_method("player_name") else "P%d" % (i + 1),
			"sub": str(_runner.player_subtag(i)) if _runner.has_method("player_subtag") else "",
			"color": _runner.player_color(i) if _runner.has_method("player_color") else _skin_color(i),
			"skin": str(p.skin),
		})
	_victory.present({"circuit": circ, "next": TrialsMode.circuit_info(nid) if nid != "" else {}, "goats": goats})
	_hide_world_goats(true)   # WK-158
	return true

## The (hidden) celebration instance, built once per scene. False if the scene could not load.
func _ensure_victory() -> bool:
	if _victory != null:
		return true
	var ps: PackedScene = load(VICTORY_SCENE) as PackedScene
	if ps == null:
		return false
	_victory = ps.instantiate()
	add_child(_victory)
	_victory.choice.connect(_on_victory_choice)
	return true

## WK-229: warm the celebration during the circuit (the WK-101 keepalive idea): the scene, this circuit's crest and the
## rays load on a background thread, then the hidden instance is built on one quiet frame.
func _warm_victory(delta: float) -> void:
	if _warm_state == 0:
		_warm_t += delta
		if _warm_t < VICTORY_WARM_DELAY or _runner == null or _runner.get("_mode") == null:
			return
		var mode = _runner._mode
		var sid: String = str(mode.set_id) if "set_id" in mode else "campaign"
		var crest: String = str(TrialsMode.circuit_info(sid).get("crest", ""))
		# + the match-end audio PartyMatch fires on the same frame (EventBus.match_won: the win sting + the scoreboard loop);
		# AudioManager keeps them for the session once played, so this only matters for a session's first match end.
		var warm: Array = [VICTORY_SCENE, crest, VICTORY_RAYS, AudioManager.music_scoreboard_path()]   # AUD-1 (was MUSIC_SCOREBOARD: the active set's file)
		warm.append_array(AudioManager.SFX.get("match_win", []))
		for path: String in warm:
			if path == "" or not ResourceLoader.exists(path):
				continue
			if ResourceLoader.load_threaded_request(path) == OK:
				_warm_paths.append(path)
		_warm_state = 1
		return
	if _warm_state == 1:
		for path in _warm_paths:
			if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				return
		_finish_warm()
		_ensure_victory()
		_warm_state = 2

## Collect every threaded load (blocks only if one is still in flight) and keep the results alive.
func _finish_warm() -> void:
	for path in _warm_paths:
		var r: Resource = ResourceLoader.load_threaded_get(path)
		if r != null:
			_warm_keep.append(r)
	_warm_paths.clear()

## WK-158 (CD4-07e): the frozen in-world goat sat right behind the celebration goat (the punch-zoom frames it at screen
## centre, where the Herd hops), reading as a double through the 0.8 scrim. The world goats hide while the celebration is
## up and come back on PLAY AGAIN (hide_center); NEXT / SETUP / QUIT leave the scene anyway.
var _goats_hidden: Array = []   # WK-158: the players this HUD hid

func _hide_world_goats(on: bool) -> void:
	if on:
		if not Tuning.trials_victory_hide_goats or _runner == null:
			return
		for p in _runner.players:
			if is_instance_valid(p) and (p as Node2D).visible:
				(p as Node2D).visible = false
				_goats_hidden.append(p)
		return
	for p in _goats_hidden:
		if is_instance_valid(p):
			(p as Node2D).visible = true
	_goats_hidden.clear()

## The celebration's button: NEXT is handled here (scene reload with the next course set); the other three go to the
## runner through the same signal the old row used.
func _on_victory_choice(id: StringName) -> void:
	if id == &"next":
		var nid: String = str(_victory.next_id())
		var cfg: MatchConfig = GameConfig.match_config
		if nid == "" or cfg == null:
			return
		cfg.arena_mode = MatchConfig.ArenaMode.CIRCUIT
		cfg.circuit_id = StringName(nid)
		cfg.single_arena_path = ""
		GameConfig.remember_arena()   # WK-217b: circuit select's LAST PLAYED follows NEXT CIRCUIT
		_victory.cover_then(func() -> void: get_tree().change_scene_to_file(MATCH_SCENE))
		return
	if id == &"menu":
		GameConfig.quit_to_modes = true   # WK-144
	match_button_pressed.emit(id)

## QA (gbplay eval): the live TrialsVictory, or null.
func victory():
	return _victory

# ------------------------------------------------------------------ TOP banner (transient — part of the surface)
func show_top(text: String, color: Color, hold: float) -> void:
	_top_label.text = text
	_top_label.add_theme_color_override("font_color", color)
	_top_label.visible = true
	_top_label.modulate.a = 1.0
	_top_label.reset_size()
	_top_label.pivot_offset = _top_label.size * 0.5
	_top_label.scale = Vector2(0.3, 0.3)
	if _top_tw != null and _top_tw.is_valid():
		_top_tw.kill()
	_top_tw = create_tween()
	_top_tw.tween_property(_top_label, "scale", Vector2.ONE, POP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_top_tw.tween_interval(hold)
	_top_tw.tween_property(_top_label, "modulate:a", 0.0, POP_OUT)
	_top_tw.tween_callback(func() -> void: _top_label.visible = false)

# ------------------------------------------------------------------ WK-248 the Call Spot's HUD inputs (spec §3.7)
@onready var _call = $Root/CallSpot   # WK-248: KickoffCall.gd

func _wk248_routes(text: String) -> bool:   # WK-248
	return text == "BOUNCE!" or (str(_runner.get("state")) == "COUNTDOWN" and text.is_valid_int())   # WK-248

## WK-248 (KickoffCall input): legal = the TV safe rect, blocks = the corner cards + the objective panel + a showing legend's chips.
func wk248_layout() -> Dictionary:   # WK-248
	var vs: Vector2 = get_viewport().get_visible_rect().size   # WK-248
	var inset: Vector2 = Tuning.tv_safe_inset(vs)   # WK-248
	var blocks: Array = _card_rects()   # WK-248
	if _home_panel != null and _home_panel.is_visible_in_tree():   # WK-248
		blocks.append(_home_panel.get_global_rect())   # WK-248
	var lg: Variant = _runner.get("_legend") if _runner != null else null   # WK-248
	if lg is Node and is_instance_valid(lg) and (lg as CanvasLayer).visible and lg.has_method("wk243_block_rects"):   # WK-248
		blocks.append_array(lg.wk243_block_rects())   # WK-248
	return {"legal": Rect2(inset, vs - inset * 2.0), "blocks": blocks, "x": vs.x * 0.5,   # WK-248
		"rail": Rect2(vs.x * 0.5 - 203.5, inset.y, 407.0, 92.0)}   # WK-248

func wk248_call_word() -> String:   # WK-248
	return "BOUNCE!"   # WK-248

func wk248_format() -> String:   # WK-248
	var ps: Variant = _runner.get("players") if _runner != null else null   # WK-248
	return "trials%d" % ((ps as Array).size() if ps is Array else 0)   # WK-248

func wk248_hud_rects() -> Array:   # WK-248
	var out: Array = []   # WK-248
	if _center_box.visible:   # WK-248
		out.append(["CenterBox", _center_box.get_global_transform() * Rect2(Vector2.ZERO, _center_box.size), _center_box.modulate.a])   # WK-248
	var lg: Variant = _runner.get("_legend") if _runner != null else null   # WK-248
	if lg is Node and is_instance_valid(lg) and lg.has_method("wk248_chip_rects"):   # WK-248
		out.append_array(lg.wk248_chip_rects())   # WK-248
	return out   # WK-248

func wk248_kz() -> Dictionary:   # WK-248
	return _call.wk248_kz()   # WK-248

var wk248_log: Array:   # WK-248
	get:
		return _call.wk248_log if _call != null else []
