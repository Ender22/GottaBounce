extends CanvasLayer
## FIRST-STAGE CONTROLS LEGEND (match_ceremony brief §2 · WK-15 · COUCH_CONVENTIONS CC-11.1). Cream chips —
## e.g. MOVE / FLY / SUPER SMASH / POWERUP / PAUSE — with drawn PadGlyph buttons, bottom-center, on stage 1
## of EVERY mode (was Brawl-only). The mode picks the verbs (GameMode.legend_verbs: Sports/Trials drop
## POWERUP — their maps spawn none). Modes with no stage intro card (Sports/Trials) also get a gold GOAL chip
## above the strip with their one-line rule (GameMode.goal_line: "HEADBUTT THE BALL INTO THEIR GOAL · FIRST
## TO 6", "FLY INTO THE GOLD RING"); BRAWL states its rule on the intro card instead.
## Rides the intro/countdown quiet time, holds 4s into COMBAT, then fades.
## Charm beat: pressing a listed button press-bounces its chip (the strip answers you).
## Early-out: the first use_powerup press in combat fades it immediately (lesson learned).
## WK-29 (CC-1.6): device-aware. Pad couch -> pad glyphs; keyboard only -> its key caps (WASD / SPACE / K / L / ESC);
## a mixed couch sees both twins on every chip ("A / SPACE"), because the legend teaches every player at once.
## Adds 0.0s to pacing.
## Chips are LegendChip.tscn instances (UI is .tscn + theme, CLAUDE.md); only text/glyph are set here.

const CHIP_SCENE := preload("res://scenes/ui/LegendChip.tscn")
const COMBAT_LINGER := 4.0
const FADE_TIME := 0.4
# verb id -> chip: label / gameplay action (for the press-bounce) / pad glyph
const VERBS := {
	"move": {"label": "MOVE", "action": "", "pad": "stick"},
	"fly": {"label": "FLY", "action": "boost", "pad": "A"},
	"super": {"label": "SUPER SMASH", "action": "super", "pad": "X"},
	"powerup": {"label": "POWERUP", "action": "use_powerup", "pad": "B"},
	# Start/Menu pauses — never B (COUCH_CONVENTIONS CC-1.1, audit C-01). No press-bounce: pressing it
	# pauses the tree, so the strip can't answer anyway.
	"pause": {"label": "PAUSE", "action": "", "pad": "START"},
}
const DEFAULT_VERBS := ["move", "fly", "super", "powerup", "pause"]
## WK-113 (SP-22): in sports the super does two jobs; the chip says both (a smash on a rival clears the keeper).
## WK-141 (UX4-10): short enough that the sports strip fits ONE row (was the 54-char "SUPER-SMASH THE BALL (POWER
## SHOT) OR A RIVAL (CLEAR THEM)", which forced a second row deep into the court).
const SPORTS_SUPER_LABEL := "SUPER-SMASH BALL OR RIVAL"

@onready var _strip: HBoxContainer = $Root/Strip
@onready var _strip2: HBoxContainer = $Root/Strip2   # WK-29: overflow row (mixed-couch twin glyphs widen the chips)
@onready var _goal_row: HBoxContainer = $Root/GoalRow
@onready var _goal_chip: PanelContainer = $Root/GoalRow/GoalChip
@onready var _goal_pill: PanelContainer = $Root/GoalRow/GoalChip/GoalPill   # WK-197: gold rule pill inside the cream plate
@onready var _goal_label: Label = $Root/GoalRow/GoalChip/GoalPill/GoalLabel
@onready var _root: Control = $Root   # WK-141: held transparent until the rows are laid out

var _combat := false
var _fade_t := -1.0
var _dying := false
var _chip_nodes: Array = []   # [{panel, action}]
var _move_chip: PanelContainer = null
var _super_chip: PanelContainer = null   # WK-29: the widest chip, moved to Strip2 when one row overflows

var _goal_offsets := Vector2.ZERO   # WK-29: the scene's GoalRow offset_top/bottom (a bottom-dock overflow lifts it)
var _sports := false                # WK-141: this present() is the top-docked sports legend
var _ball_hooked: Object = null     # WK-141: the sports ball whose first live touch dims the legend
var _touch_dimmed := false
var _gen := 0                       # WK-141: present() generation (a REMATCH re-present cancels a pending layout)
var _goal_retired := false          # WK-147: a HUD panel carries the instruction, so the gold goal chip stepped aside
var _popped := false                # WK-156: the staggered pop-in has finished (it owns each chip's alpha until then)
var _goat_dim: Dictionary = {}      # WK-156: chip instance id -> 0..1 "a goat is under this chip" dim
var _wk248_prev: Dictionary = {}    # WK-248 Fix 2: goat / ball instance id -> its canvas centre last frame (the lead velocity)
var _wk248_bottom := false          # WK-248 §3.6: this sports stage-1 legend docked at the BOTTOM (its top rows met the Kickoff Zone)
var _wk265_tag_dim: Dictionary = {}  # WK-265 (b): chip instance id -> 0..1 "a player TAG is under this chip" dim (target wk265_legend_tag_alpha)
var _wk265_vel: Dictionary = {}      # WK-265 (b): goat instance id -> its canvas velocity (px/s) from the WK-248 lead (the tag lead rides it)

func _ready() -> void:
	visible = false
	add_to_group("controls_legend")   # WK-243: KO credit chips spawn clear of the strip (wk243_block_rects)
	_goal_offsets = Vector2(_goal_row.offset_top, _goal_row.offset_bottom)

## verbs: GameMode.legend_verbs() ids in display order. goal: one-line rule for the gold chip ("" = no chip).
func present(verbs: Array = DEFAULT_VERBS, goal: String = "") -> void:
	visible = true
	_gen += 1
	var gen := _gen
	# WK-141 (UX4-11): nothing shows until the rows are fitted. The chips are added at full size this frame and only
	# measured next frame, so the one-row strip used to flash over the corner HUD cards before WK-29 reflowed it.
	_root.modulate.a = 0.0
	_combat = false
	_dying = false
	_fade_t = -1.0
	_strip.modulate.a = 1.0
	_strip2.modulate.a = 1.0
	_goal_row.modulate.a = 1.0
	_goal_retired = false   # WK-147
	_goal_chip.self_modulate.a = 1.0   # WK-197: undo a previous present's touch dim (REMATCH re-presents)
	_goal_pill.self_modulate.a = 1.0
	_popped = false   # WK-156
	_goat_dim.clear()   # WK-156
	_wk265_tag_dim.clear()   # WK-265
	_wk248_bottom = false   # WK-248
	var sports: bool = _is_sports()   # WK-113
	_sports = sports
	_touch_dimmed = false
	_ball_hooked = null
	if sports and not EventBus.goal_scored.is_connected(_on_goal_scored):
		EventBus.goal_scored.connect(_on_goal_scored)   # WK-141: the first goal removes the legend
	for c in _strip.get_children():
		c.queue_free()
	for c in _strip2.get_children():
		c.queue_free()
	_strip2.visible = false
	if not _is_sports():   # WK-29: undo a previous present's bottom-dock overflow lift (REMATCH re-presents)
		_goal_row.offset_top = _goal_offsets.x
		_goal_row.offset_bottom = _goal_offsets.y
	_chip_nodes.clear()
	_move_chip = null
	_super_chip = null
	for v in verbs:
		var key := str(v)
		if not VERBS.has(key):
			continue
		var spec: Dictionary = VERBS[key]
		var chip: PanelContainer = CHIP_SCENE.instantiate()
		var glyph: PadGlyph = chip.get_node("Box/Glyph")
		var gspec: Array = PadGlyph.shared_spec(str(spec["pad"]), "play", true)   # WK-29
		glyph.setup(str(gspec[0]))
		if gspec.size() > 1:
			(chip.get_node("Box/Glyph2") as PadGlyph).setup(str(gspec[1]))
			(chip.get_node("Box/Glyph2") as Control).visible = true
			(chip.get_node("Box/Slash") as Control).visible = true
		var label: String = str(spec["label"])
		if sports and key == "super":
			label = SPORTS_SUPER_LABEL   # WK-113
		(chip.get_node("Box/Label") as Label).text = label
		_strip.add_child(chip)
		_chip_nodes.append({"panel": chip, "action": str(spec["action"])})
		if key == "move":
			_move_chip = chip
		elif key == "super":
			_super_chip = chip
	_goal_label.text = goal
	_goal_row.visible = goal != ""
	if sports:
		_dock_top()   # WK-113
	# staggered left->right pop-in (house stagger 0.12); the goal chip lands first — the WHY before the HOW
	await get_tree().process_frame
	if not visible or gen != _gen:
		return
	_fit_rows(sports)   # WK-29
	if sports and Tuning.wk248_on and Tuning.wk248_legend_auto_dock:   # WK-248 §3.6: chosen once at stage load, no motion at GO
		await get_tree().process_frame   # WK-248: the strips sort their chips this frame (the layer stays transparent meanwhile)
		if not visible or gen != _gen:   # WK-248
			return   # WK-248
		_wk248_auto_dock()   # WK-248
	# WK-141: every chip starts the pop at alpha 0 BEFORE the layer is revealed, so the first visible frame is
	# already the final layout (nothing pops in at full size and then reflows)
	if _goal_row.visible:
		_goal_chip.modulate.a = 0.0
	for c in _chip_nodes:
		(c["panel"] as Control).modulate.a = 0.0
	_root.modulate.a = 1.0
	var pops: Array = []
	if _goal_row.visible:
		pops.append(_goal_chip)
	for c in _chip_nodes:
		pops.append(c["panel"])
	for i in range(pops.size()):
		var p: Control = pops[i]
		p.pivot_offset = p.size * 0.5
		p.scale = Vector2(0.3, 0.3)
		p.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(0.12 * float(i) + 0.01)
		tw.tween_property(p, "modulate:a", 1.0, 0.10)
		tw.parallel().tween_property(p, "scale", Vector2.ONE, 0.15) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if i == pops.size() - 1:
			tw.tween_callback(func() -> void:   # WK-156: from here the goat-overlap dim may drive chip alpha
				if gen == _gen:
					_popped = true)

## WK-113 (SP-11): sports play ON the floor (Dropshot's tiles crack there, Rocketball's ball rolls there), so the
## sports legend docks top-centre under the score bug instead of on the bottom edge: gold rule first, chips under it.
func _is_sports() -> bool:
	var cfg: MatchConfig = GameConfig.match_config
	return cfg != null and SportsMode.is_sports_mode(cfg.mode_id)

func _dock_top() -> void:
	var y: float = Tuning.tv_safe_inset(_strip.get_viewport_rect().size).y + Tuning.sports_legend_top   # WK-216: the rule ribbon's top tucks UNDER the score bug (layer 9 < HUD 10)
	if _goal_row.visible:
		_place_top(_goal_row, y, Tuning.sports_legend_goal_h)
		y += Tuning.sports_legend_goal_h + Tuning.sports_legend_rule_gap   # WK-216: tight rule -> chips gap (clear of the ceiling bumpers)
	else:
		y += Tuning.sports_legend_tuck_px   # WK-216: no ribbon -> the strip starts below the bug instead of under it
	_place_top(_strip, y, Tuning.sports_legend_strip_h)
	if _strip2.visible:
		y += Tuning.sports_legend_strip_h + Tuning.sports_legend_gap
		_place_top(_strip2, y, Tuning.sports_legend_strip_h)

## WK-29: a mixed couch doubles every chip's glyph ("A / SPACE"). If the one strip no longer fits the screen with
## Tuning.legend_edge_margin (top dock) / legend_bottom_edge_margin (bottom dock, clear of the corner HUD cards)
## either side, the SUPER chip (the widest, esp. the sports smash line) drops to a second
## row instead of shrinking the 28 px text (CC-8.1). Top dock: the row goes under the strip. Bottom dock: the
## strip stays on the bottom edge, the extra row sits above it and the goal chip moves up one row.
func _fit_rows(sports: bool) -> void:
	if _super_chip == null or not is_instance_valid(_super_chip):
		return
	var vw: float = _strip.get_viewport_rect().size.x
	# bottom dock shares its band with the bottom HUD corner cards, so it keeps a wider margin than the top dock
	var margin: float = Tuning.legend_edge_margin if sports else Tuning.tv_safe_inset(Vector2(vw, 0.0)).x + Tuning.legend_bottom_edge_margin   # WK-216: the cards sit on the safe line
	if _strip.get_combined_minimum_size().x <= vw - 2.0 * margin:
		return
	_strip.remove_child(_super_chip)
	_strip2.add_child(_super_chip)
	_strip2.visible = true
	if sports:
		_dock_top()
		return
	var step: float = Tuning.sports_legend_strip_h + Tuning.sports_legend_gap
	_strip2.offset_top = _strip.offset_top - step
	_strip2.offset_bottom = _strip.offset_bottom - step
	_goal_row.offset_top -= step
	_goal_row.offset_bottom -= step

func _place_top(c: Control, y: float, h: float) -> void:
	c.anchor_top = 0.0
	c.anchor_bottom = 0.0
	c.grow_vertical = Control.GROW_DIRECTION_END
	c.offset_top = y
	c.offset_bottom = y + h

## Called from PartyMatch._bounce_go(): start the 4s combat linger, then fade.
func on_combat_started() -> void:
	if not visible:
		return
	_combat = true
	_fade_t = COMBAT_LINGER

func _process(delta: float) -> void:
	if not visible or _dying:
		return
	if _sports and not _touch_dimmed:
		_hook_ball()   # WK-141
	if _popped and Tuning.legend_goat_dim:
		_dim_under_goats(delta)   # WK-156
	# press-bounce: the strip answers the buttons it teaches
	for c in _chip_nodes:
		var act: String = c["action"]
		if act != "" and Input.is_action_just_pressed(act):
			_bounce_chip(c["panel"])
			# early-out: powerup pressed during combat = lesson learned, strip leaves now
			if _combat and act == "use_powerup":
				_fade_out()
				return
	if _move_chip != null and (Input.is_action_just_pressed(&"move_left") or Input.is_action_just_pressed(&"move_right")):
		_bounce_chip(_move_chip)
	if _fade_t > 0.0:
		_fade_t -= delta
		if _fade_t <= 0.0:
			_fade_out()

## WK-156 (CD4-06): the legend is a CanvasLayer over the world, so a goat (or its tag) flying up into it was drawn UNDER
## the chips (Rocketball's kickoff toss sends goats straight into the top-docked band). Every chip (and the gold rule
## chip) that a living goat's body or its identity tag overlaps fades to Tuning.legend_goat_overlap_alpha and comes back
## when the goat leaves (hysteresis: a dimmed chip tests a wider rect). Per chip, so the rest of the strip stays readable.
## Multiplies on top of the row / layer alphas (fade-out, WK-141 touch dim), never fights them.
## WK-265 (b): with Tuning.wk265_legend_tag_yield the hit test is split. Goat bodies / the ball keep the WK-156 dim above (target
## legend_goat_overlap_alpha 0.15); a player TAG over a chip drives a second dim toward wk265_legend_tag_alpha (0.0: two text layers
## fight, so the chip goes fully out of the way). Tag dims in at the fast wk243_yield_fade, back at legend_goat_overlap_fade with the
## same hysteresis. The lower alpha wins. Inside the kickoff window each tag is also tested wk248_legend_lead_s ahead (its owner's lead).
func _dim_under_goats(delta: float) -> void:
	var tag_split: bool = Tuning.wk265_legend_tag_yield   # WK-265
	var keep: Array = _goat_rects(not tag_split)   # WK-265: tags tested on their own when split
	var wk248_win: bool = _wk248_kickoff_window()   # WK-248 Fix 2: predictive inside the kickoff window
	if wk248_win:   # WK-248
		keep.append_array(_wk248_lead_rects(delta))   # WK-248: + every goat / ball rect wk248_legend_lead_s ahead
	else:   # WK-248
		_wk248_prev.clear()   # WK-248
		_wk265_vel.clear()   # WK-265
	var tags: Array = _wk265_tag_rects(wk248_win) if tag_split else []   # WK-265
	var chips: Array = []
	for c in _chip_nodes:
		chips.append(c["panel"])
	if _goal_row.visible:
		chips.append(_goal_chip)
	var step: float = delta / maxf(Tuning.legend_goat_overlap_fade, 0.01)
	var credit: Array = _wk243_credit_rects()   # WK-243: KO credit chips ("+1" / "OOPS!") in flight / landed / falling
	var step_fast: float = delta / maxf(Tuning.wk243_yield_fade, 0.01)   # WK-243
	for ch in chips:
		var chip := ch as Control
		if chip == null or not is_instance_valid(chip) or not chip.is_visible_in_tree():
			continue
		var id: int = chip.get_instance_id()
		var d: float = float(_goat_dim.get(id, 0.0))
		var pad: float = Tuning.legend_goat_pad_px + (Tuning.legend_goat_hysteresis_px if d > 0.5 else 0.0)
		var r: Rect2 = chip.get_global_rect().grow(pad)
		var hit := false
		for k in keep:
			if r.intersects(k as Rect2):
				hit = true
				break
		var hit_credit := false   # WK-243
		for cr in credit:   # WK-243
			if r.intersects(cr as Rect2):   # WK-243
				hit_credit = true   # WK-243
				break   # WK-243
		var fast_in: bool = hit_credit or (wk248_win and hit and d < 1.0)   # WK-248 Fix 2: in the kickoff window a goat / ball dims in fast
		d = move_toward(d, 1.0 if (hit or hit_credit) else 0.0, step_fast if fast_in else step)   # WK-243: a chip in flight gets the fast dim
		_goat_dim[id] = d
		var a: float = lerpf(1.0, Tuning.legend_goat_overlap_alpha, d)
		if tag_split:   # WK-265 (b)
			var td: float = float(_wk265_tag_dim.get(id, 0.0))   # WK-265
			var tpad: float = Tuning.legend_goat_pad_px + (Tuning.legend_goat_hysteresis_px if td > 0.5 else 0.0)   # WK-265
			var tr: Rect2 = chip.get_global_rect().grow(tpad)   # WK-265
			var hit_tag := false   # WK-265
			for t in tags:   # WK-265
				if tr.intersects(t as Rect2):   # WK-265
					hit_tag = true   # WK-265
					break   # WK-265
			td = move_toward(td, 1.0 if hit_tag else 0.0, step_fast if hit_tag else step)   # WK-265: in fast (0.05 s), back at the goat-dim time
			_wk265_tag_dim[id] = td   # WK-265
			a = minf(a, lerpf(1.0, Tuning.wk265_legend_tag_alpha, td))   # WK-265: the lower alpha wins
		chip.modulate.a = a

## WK-156: screen rects of every living goat (body x 1.15 for horns / jet flame) and every visible identity tag.
## WK-197: plus every "sports_ball" (radius x 1.15). WK-265: `with_tags` false = bodies + ball only (the tags are tested on their own).
func _goat_rects(with_tags: bool = true) -> Array:
	var out: Array = []
	var m: Node = get_parent()
	if m == null:
		return out
	var players: Variant = m.get("players")
	if players is Array:
		for p in (players as Array):
			if not (p is Node2D) or not is_instance_valid(p) or not (p as Node2D).is_visible_in_tree():
				continue
			if p.has_method("is_dead") and bool(p.call("is_dead")):
				continue
			var xf: Transform2D = (p as Node2D).get_global_transform_with_canvas()
			var rv: Variant = p.get("_radius")
			var rr: float = (float(rv) if rv != null else 44.0) * 1.15 * xf.get_scale().x
			out.append(Rect2(xf.origin - Vector2(rr, rr), Vector2(rr, rr) * 2.0))
	# WK-197: the sports ball too. The legend text stays opaque after the touch dim, so a ball flying up under a chip or
	# the rule banner would be hidden behind it; that element fades out of the way like it does for a goat.
	for b in get_tree().get_nodes_in_group("sports_ball"):
		if not (b is Node2D) or not is_instance_valid(b) or not (b as Node2D).is_visible_in_tree():
			continue
		var bxf: Transform2D = (b as Node2D).get_global_transform_with_canvas()
		var bv: Variant = b.get("radius")
		var br: float = (float(bv) if bv != null else 60.0) * 1.15 * bxf.get_scale().x
		out.append(Rect2(bxf.origin - Vector2(br, br), Vector2(br, br) * 2.0))
	if not with_tags:   # WK-265
		return out   # WK-265
	var pips: Variant = m.get("_pips")
	if pips is Control and is_instance_valid(pips):
		for pip in (pips as Control).get_children():
			if pip is Control and (pip as Control).visible and (pip as Control).modulate.a > 0.05 \
					and pip.has_method("local_rect"):
				var lr: Rect2 = pip.call("local_rect")   # already x the pip's scale
				out.append(Rect2((pip as Control).position + lr.position, lr.size))
	return out

## WK-265 (b): every visible identity tag's screen rect (the same test as _goat_rects' pip part) and, with `lead` (inside the WK-248
## kickoff window), the same rect moved by its owner goat's displacement over wk248_legend_lead_s (the velocity the body lead computed).
func _wk265_tag_rects(lead: bool) -> Array:   # WK-265
	var out: Array = []   # WK-265
	var m: Node = get_parent()   # WK-265
	var pips: Variant = m.get("_pips") if m != null else null   # WK-265
	if not (pips is Control) or not is_instance_valid(pips):   # WK-265
		return out   # WK-265
	var list: Variant = (pips as Control).get("_pips")   # WK-265: PlayerPips' pip per player
	var owners: Variant = (pips as Control).get("_owners")   # WK-265: the goat per pip (same index)
	if not (list is Array):   # WK-265
		return out   # WK-265
	for i in range((list as Array).size()):   # WK-265
		var pip: Variant = (list as Array)[i]   # WK-265
		if not (pip is Control) or not is_instance_valid(pip) or not (pip as Control).visible or (pip as Control).modulate.a <= 0.05 \
				or not (pip as Control).has_method("local_rect"):   # WK-265
			continue   # WK-265
		var lr: Rect2 = pip.call("local_rect")   # WK-265: already x the pip's scale
		var r := Rect2((pip as Control).position + lr.position, lr.size)   # WK-265
		out.append(r)   # WK-265
		if not lead or not (owners is Array) or i >= (owners as Array).size():   # WK-265
			continue   # WK-265
		var o: Variant = (owners as Array)[i]   # WK-265
		if not (o is Object) or not is_instance_valid(o):   # WK-265
			continue   # WK-265
		var oid: int = (o as Object).get_instance_id()   # WK-265
		if _wk265_vel.has(oid):   # WK-265
			out.append(Rect2(r.position + (_wk265_vel[oid] as Vector2) * Tuning.wk248_legend_lead_s, r.size))   # WK-265
	return out   # WK-265

## WK-243: the live KO credit chips' screen rects, plus where each one in flight will be over the next
## Tuning.wk243_yield_lookahead s (so the yield has finished before the chip arrives).
func _wk243_credit_rects() -> Array:   # WK-243
	var out: Array = []   # WK-243
	if not Tuning.wk243_legend_yield:   # WK-243
		return out   # WK-243
	for cp in get_tree().get_nodes_in_group("ko_credit_pops"):   # WK-243
		if cp.has_method("wk243_live_rects"):   # WK-243
			out.append_array(cp.call("wk243_live_rects", Tuning.wk243_yield_lookahead))   # WK-243
	return out   # WK-243

## WK-243: the screen rects a KO credit chip must not pop in on (KOCreditPop._wk243_clear_legend): every chip of the strip(s) and
## the gold goal chip, at their LAYOUT rects (a press-bounce or the pop-in scale never moves the keep-out), while the
## legend is showing. Empty once it has faded.
func wk243_block_rects() -> Array:   # WK-243
	var out: Array = []   # WK-243
	if not visible or _root.modulate.a < 0.05:   # WK-243
		return out   # WK-243
	var panels: Array = []   # WK-243
	for c in _chip_nodes:   # WK-243
		panels.append(c["panel"])   # WK-243
	if _goal_row.visible:   # WK-243
		panels.append(_goal_chip)   # WK-243
	for pv in panels:   # WK-243
		var p := pv as Control   # WK-243
		if p == null or not is_instance_valid(p) or not p.is_visible_in_tree():   # WK-243
			continue   # WK-243
		var row := p.get_parent() as Control   # WK-243
		if row == null or row.modulate.a < 0.05:   # WK-243
			continue   # WK-243
		out.append(Rect2(row.global_position + p.position, p.size))   # WK-243
	return out   # WK-243

func _bounce_chip(p: PanelContainer) -> void:
	var tw := create_tween()
	tw.tween_property(p, "scale", Vector2(0.88, 0.88), 0.06)
	tw.tween_property(p, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## WK-141 (UX4-10): the sports legend sits in the court's top band, where the ball flies. The first live touch dims
## it to Tuning.sports_legend_touch_alpha (no longer a wall); the first goal removes it. The ball
## re-spawns every kickoff, so the hook re-finds it by group ("sports_ball") instead of holding a reference.
## WK-197: the dim fades the chip BACKINGS only (each chip's cream panel, via self_modulate), never the text or glyphs.
## Fading the whole layer blended chocolate text and its plate toward the painting together (3.7:1 khaki-on-khaki on
## the SUNSET BEACH sky, the chips worse). The rule banner's cream plate does NOT take the resting dim: a translucent
## cream ring over a near-black court (Center Pitch) reads as a grey band between its two chocolate rims. The banner
## still gets out of the way where it matters: it fades fully (text included) under a goat, a tag or the ball
## (_dim_under_goats) and leaves at the first goal.
func _hook_ball() -> void:
	if _ball_hooked != null and is_instance_valid(_ball_hooked):
		return
	var b: Node = get_tree().get_first_node_in_group("sports_ball")
	if b == null or not b.has_signal("touched"):
		return
	_ball_hooked = b
	b.connect("touched", _on_ball_touched, CONNECT_ONE_SHOT)

func _on_ball_touched(_p: Variant = null, _is_power: Variant = null) -> void:
	if _touch_dimmed or _dying or not visible:
		return
	_touch_dimmed = true
	var backs: Array = _backings()
	if backs.is_empty():
		return
	var tw := create_tween().set_parallel(true)
	for b in backs:
		tw.tween_property(b, "self_modulate:a", Tuning.sports_legend_touch_alpha, Tuning.sports_legend_touch_fade)

## WK-197: every backing panel the touch dim fades (the chip panels; the text / glyphs inside them keep full alpha).
func _backings() -> Array:
	var out: Array = []
	for c in _chip_nodes:
		var p: Variant = c["panel"]
		if p is Control and is_instance_valid(p):
			out.append(p)
	return out

func _on_goal_scored(_team: Variant = null, _scorer: Variant = null, _own: Variant = null) -> void:
	if _sports and visible and not _dying:
		_fade_out()

## WK-147 (UX4-24): ONE goal surface. A mode HUD that already carries the instruction (the Trials objective panel's
## course hint, "HOLD A / SPACE - FLY UP TO THE RING") retires the gold chip ("FLY INTO THE GOLD RING"): gone at once
## if it has not popped in yet, otherwise a FADE_TIME fade. The controls strip keeps its own timing. Idempotent.
func retire_goal() -> void:
	if _goal_retired or not visible or _dying or not _goal_row.visible:
		return
	_goal_retired = true
	if _root.modulate.a < 0.05 or _goal_chip.modulate.a < 0.5:
		_goal_row.visible = false
		return
	var tw := create_tween()
	tw.tween_property(_goal_row, "modulate:a", 0.0, FADE_TIME)
	tw.tween_callback(func() -> void: _goal_row.visible = false)

func goal_retired() -> bool:
	return _goal_retired

## WK-131 (spec §4.4 H6): the mode swaps the gold rule row's copy mid-legend (Rocketball stage 1: "GOALS OPEN 3 SECONDS
## AFTER KICK OFF" -> "GOALS OPEN!" at the open -> the normal rule). `pop` re-runs the chip's press-bounce. No-op once the
## legend has gone, been retired, or has no goal row.
func set_goal_text(text: String, pop: bool = false) -> void:   # WK-131
	if not visible or _dying or _goal_retired or not _goal_row.visible:
		return
	_goal_label.text = text
	if pop:
		_goal_chip.pivot_offset = _goal_chip.size * 0.5
		var tw := create_tween()
		tw.tween_property(_goal_chip, "scale", Vector2(1.12, 1.12), 0.07)
		tw.tween_property(_goal_chip, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## eval-readable (QA): the legend's effective alpha (layer x rows) = the TEXT alpha (WK-197: the touch dim no longer
## lowers it; see backing_alpha()).
func shown_alpha() -> float:
	return _root.modulate.a * _strip.modulate.a if visible else 0.0

## eval-readable (QA, WK-197): the chip backings' alpha (Tuning.sports_legend_touch_alpha after the first touch).
func backing_alpha() -> float:
	if not visible or _chip_nodes.is_empty():
		return 0.0
	var p: Variant = _chip_nodes[0]["panel"]
	return (p as Control).self_modulate.a * shown_alpha() if p is Control and is_instance_valid(p) else 0.0

func _fade_out() -> void:
	_dying = true
	var tw := create_tween()
	tw.tween_property(_strip, "modulate:a", 0.0, FADE_TIME)
	tw.parallel().tween_property(_strip2, "modulate:a", 0.0, FADE_TIME)
	tw.parallel().tween_property(_goal_row, "modulate:a", 0.0, FADE_TIME)
	tw.tween_callback(func() -> void: visible = false)

# ------------------------------------------------------------------ WK-248 stage-1 legend dock (docs/specs/wk248_kickoff_hud_2026-12-06.md §3.6)
## WK-248: test each top-docked chip's LAYOUT rect (not the full-width row) against the kickoff's predicted Kickoff Zone (the sports HUD's
## kickoff_zone_hits). Any hit -> dock at the bottom: strip on the safe line, the gold rule row right above it, a mixed-couch SUPER row
## above that. THE BOX flips (its toss apex is under the top dock); the other measured courts keep the top dock.
func _wk248_auto_dock() -> void:   # WK-248
	var m: Node = get_parent()   # WK-248
	var hud: Variant = m.get("_hud") if m != null else null   # WK-248
	if not (hud is Object) or not (hud as Object).has_method("kickoff_zone_hits"):   # WK-248
		return   # WK-248
	var hit := false   # WK-248
	for r in _wk248_layout_rects():   # WK-248
		if bool(hud.kickoff_zone_hits(r)):   # WK-248
			hit = true   # WK-248
			break   # WK-248
	if hit:   # WK-248
		_dock_bottom_sports()   # WK-248
	if Tuning.wk248_qa_print:   # WK-262 (Soak #4 N1): QA-armed runs only
		print("WK-248: stage-1 legend docked %s" % ("BOTTOM" if hit else "top"))   # WK-248

## WK-248: every chip's layout rect (strip, strip 2, the gold rule chip), whatever the layer's alpha.
func _wk248_layout_rects() -> Array:   # WK-248
	var out: Array = []   # WK-248
	var panels: Array = []   # WK-248
	for c in _chip_nodes:   # WK-248
		panels.append(c["panel"])   # WK-248
	if _goal_row.visible:   # WK-248
		panels.append(_goal_chip)   # WK-248
	for pv in panels:   # WK-248
		var p := pv as Control   # WK-248
		if p == null or not is_instance_valid(p) or not (p.get_parent() as Control).visible:   # WK-248
			continue   # WK-248
		var row := p.get_parent() as Control   # WK-248
		out.append(Rect2(row.global_position + p.position, p.size))   # WK-248
	return out   # WK-248

## WK-248: the bottom dock (sports has no corner cards, so the top dock's edge margins hold): strip bottom on the TV safe line, the rule
## row directly above it (gap sports_legend_rule_gap), a second strip above the rule row. Rows keep their order.
func _dock_bottom_sports() -> void:   # WK-248
	_wk248_bottom = true   # WK-248
	var vs: Vector2 = _strip.get_viewport_rect().size   # WK-248
	var y: float = vs.y - Tuning.tv_safe_inset(vs).y - Tuning.sports_legend_strip_h   # WK-248: strip y 973-1037 at 1080p
	_place_top(_strip, y, Tuning.sports_legend_strip_h)   # WK-248
	if _goal_row.visible:   # WK-248
		y -= Tuning.sports_legend_rule_gap + Tuning.sports_legend_goal_h   # WK-248: rule row 908-970
		_place_top(_goal_row, y, Tuning.sports_legend_goal_h)   # WK-248
	if _strip2.visible:   # WK-248
		y -= Tuning.sports_legend_gap + Tuning.sports_legend_strip_h   # WK-248
		_place_top(_strip2, y, Tuning.sports_legend_strip_h)   # WK-248

## WK-248 QA: true when this present() docked the sports legend at the bottom.
func wk248_docked_bottom() -> bool:   # WK-248
	return _wk248_bottom   # WK-248

## WK-248 QA readout: every visible chip's on-screen rect and effective alpha (layer x row x chip) as [name, Rect2, alpha].
func wk248_chip_rects() -> Array:   # WK-248
	var out: Array = []   # WK-248
	if not visible:   # WK-248
		return out   # WK-248
	var panels: Array = []   # WK-248
	for c in _chip_nodes:   # WK-248
		panels.append(c["panel"])   # WK-248
	if _goal_row.visible:   # WK-248
		panels.append(_goal_chip)   # WK-248
	for pv in panels:   # WK-248
		var p := pv as Control   # WK-248
		if p == null or not is_instance_valid(p) or not p.is_visible_in_tree():   # WK-248
			continue   # WK-248
		var row := p.get_parent() as Control   # WK-248
		var a: float = _root.modulate.a * row.modulate.a * p.modulate.a   # WK-248
		out.append(["Legend/" + str(row.name) + "/" + str(p.name), p.get_global_transform() * Rect2(Vector2.ZERO, p.size), a])   # WK-248
	return out   # WK-248

## WK-248 Fix 2 (UX grade 98405a4): the kickoff window = COUNTDOWN start -> first touch + wk248_qa_post_touch_s (Brawl: GO + it), read
## from the HUD's Call Spot (KickoffCall.window_open). Outside it the WK-156 dim is exactly as before.
func _wk248_kickoff_window() -> bool:   # WK-248
	if not Tuning.wk248_on:   # WK-248
		return false   # WK-248
	var m: Node = get_parent()   # WK-248
	var hud: Variant = m.get("_hud") if m != null else null   # WK-248
	if not (hud is Object) or not is_instance_valid(hud):   # WK-248
		return false   # WK-248
	var c: Variant = (hud as Object).get("_call")   # WK-248
	return c is Object and is_instance_valid(c) and (c as Object).has_method("window_open") and bool(c.window_open())   # WK-248

## WK-248 Fix 2: each living goat's (body x 1.15) and each ball's (r x 1.15) rect projected wk248_legend_lead_s ahead with last frame's
## canvas velocity (none on its first frame). Merged with the WK-156 "now" rects by the caller, so the chip dims before contact.
func _wk248_lead_rects(delta: float) -> Array:   # WK-248
	var out: Array = []   # WK-248
	var nodes: Array = []   # WK-248
	var m: Node = get_parent()   # WK-248
	var players: Variant = m.get("players") if m != null else null   # WK-248
	if players is Array:   # WK-248
		for p in (players as Array):   # WK-248
			if p is Node2D and is_instance_valid(p) and (p as Node2D).is_visible_in_tree() and not (p.has_method("is_dead") and bool(p.call("is_dead"))):   # WK-248
				var rv: Variant = p.get("_radius")   # WK-248
				nodes.append([p, (float(rv) if rv != null else 44.0) * 1.15])   # WK-248
	for b in get_tree().get_nodes_in_group("sports_ball"):   # WK-248
		if b is Node2D and is_instance_valid(b) and (b as Node2D).is_visible_in_tree():   # WK-248
			var bv: Variant = b.get("radius")   # WK-248
			nodes.append([b, (float(bv) if bv != null else 60.0) * 1.15])   # WK-248
	var seen: Dictionary = {}   # WK-248
	_wk265_vel.clear()   # WK-265
	for nv in nodes:   # WK-248
		var n: Node2D = nv[0]   # WK-248
		var xf: Transform2D = n.get_global_transform_with_canvas()   # WK-248
		var id: int = n.get_instance_id()   # WK-248
		seen[id] = xf.origin   # WK-248
		if not _wk248_prev.has(id) or delta <= 0.0:   # WK-248
			continue   # WK-248
		var vel: Vector2 = (xf.origin - (_wk248_prev[id] as Vector2)) / delta   # WK-265: kept for the tag lead
		_wk265_vel[id] = vel   # WK-265
		var at: Vector2 = xf.origin + vel * Tuning.wk248_legend_lead_s   # WK-248
		var rr: float = float(nv[1]) * xf.get_scale().x   # WK-248
		out.append(Rect2(at - Vector2(rr, rr), Vector2(rr, rr) * 2.0))   # WK-248
	_wk248_prev = seen   # WK-248
	return out   # WK-248
