extends Control
## One identity pip (BACKLOG WK-10 · audit C-09 / R-05 / R-17 · COUCH_CONVENTIONS CC-8.3): a small rounded
## tab with a speech-bubble pointer, positioned by PlayerPips at the goat's head. Origin = the pointer TIP.
##   human: "P3" (lobby label) on a tab filled with the goat's colour, chocolate outline, white type.
##          WK-265 (c): in SPORTS team dress a human's tab is cream with a chocolate P# instead (Tuning.wk265_sports_tag_cream).
##   CPU:   its NAME ("VEX", CC-8.5 — the same word the HUD card and banners use) in the goat's colour, with a
##          small cream "CPU" sub-tag under it, on a dark chocolate tab with a goat-colour rim (reads "not a
##          person" at a glance while keeping the one-player-one-colour rule). Shown during the stage intro only.
## Built from PlayerPip.tscn + theme.tres (PlayerPip / PlayerPipLabel variations); only the per-player
## colour is applied here.
## WK-119 (UX4-09 / CC-8.3) SPORTS team dress, via set_team(): the tab sits inside a TEAM-colour rim (TeamRim, own
## chocolate outline) with a wider CAP on the team's home side, left for RED, right for BLUE, the same sides as the
## score chip's halves and the nets. The cap is the colour-blind-safe cue: teammates' tags lean the same way. The
## tail turns team colour. A CPU's sports tag is one row ("ZIGGY CPU": goat-colour NAME + small cream "CPU") on the
## dark plate with a chocolate border, so it is the same height as a human's P# pip.
## WK-245 (name tags v2, docs/specs/name_tags_v2_2026-11-21.md §4.1 / §6): under Tuning.tag_v2_on the tag never flips. PlayerPips
## poses it with set_v2_pose(offset, tip): the tab (and team rim) sit at the home layout + `offset` (local px), and the tail is a
## triangle from the tab edge nearest `tip` to `tip` (the head anchor, or the head-side point in a ceiling orbit). Origin = the
## home tip. The team cap side is still set by team only (G-10).
## WK-245v3 (name tags v3 "pinned flags", spec §9.2): set_v3(true) = the same pose, but the tail is capped at
## Tuning.tag_v3_tail_len_px (12) from the tab edge toward `tip` (the goat's pin head); any longer gap is the stem, which PlayerPips
## draws (with the pin) on its under-layer from tail_base() to the pin. Origin = the pin top (the home tip).
## WK-244d TEAM MARK (art brief docs/briefs/wk244d_team_mark_2026-12-06.md, ux sign-off §8): under Tuning.wk244d_team_mark a sports tag
## wears a cream card-suit sticker on its home-side cap (RED diamond on the left cap, BLUE club on the right), centred
## Tuning.wk244d_mark_inset_px in from the rim's outer home edge. TeamMark is the LAST child (over Fill: a ceiling-orbit tail leaves from
## behind the sticker). It sits wholly inside TeamRim, so local_rect() / tab_rect() / cap_side() never read it (M1 rect lock).
## assets/shaders/team_mark.gdshader lifts its alpha to min(1, pip alpha x floor / pip_idle_alpha) (0.85 on a settled 0.70 tag).

const TAB_BOTTOM := -12.0      # y of the tab's bottom edge (the pointer hangs below it to the origin)
const CHOCO := Color(0.231373, 0.141176, 0.105882, 1.0)
const CPU_BG := Color(0.231373, 0.141176, 0.105882, 0.94)
const MARK_TEX: Array[Texture2D] = [preload("res://assets/ui/icons/team_mark_red.png"), preload("res://assets/ui/icons/team_mark_blue.png")]   # WK-244d: 0 RED diamond, 1 BLUE club
const MARK_GLYPH: Array[String] = ["diamond", "club"]   # WK-244d: QA names, same order
const MARK_TEX_SCALE := 0.25   # WK-244d: the glyph PNGs are drawn at 4x (tools/art_team_marks.py)
const LABEL_FLOOR_SHADER := preload("res://assets/shaders/team_mark.gdshader")   # WK-265 (c'): the cream tag's P# alpha floor (the mark's shader)
const MARK_GLYPH_PX: Array[Vector2] = [Vector2(21.739, 28.0), Vector2(23.826, 28.0)]   # WK-244d QA: each glyph's outer box (keyline incl.) at 1080, centred in its rect

@onready var _tab: PanelContainer = $Tab
@onready var _label: Label = $Tab/Box/Label
@onready var _sub: Label = $Tab/Box/Sub
@onready var _pointer: Polygon2D = $Pointer
@onready var _fill: Polygon2D = $Fill
@onready var _rim: Panel = $TeamRim
@onready var _box: BoxContainer = $Tab/Box
@onready var _mark: TextureRect = $TeamMark   # WK-244d

var _flipped := false
var _pop_tw: Tween
var _team := -1                # WK-119: -1 = no team dress (Brawl / Trials); 0 = RED (cap left), 1 = BLUE (cap right)
var _team_color := Color.WHITE
var _v2 := false               # WK-245: posed by set_v2_pose (never flipped; tail rebuilt to any tab edge)
var _v2_off := Vector2.ZERO    # WK-245: tab offset from its home layout (local px)
var _v2_tip := Vector2.ZERO    # WK-245: tail tip (local px; the origin = the head anchor at home)
var _tail_box := Rect2(-12.0, -14.0, 24.0, 18.0)   # WK-245: bbox of the drawn tail outline (local px)
var _v2_stem := false          # WK-245 fallback "lift": the tail is a thin stem (6 px chocolate, 2 px core) to the head
var _v3 := false               # WK-245v3: pinned-flag dress (tail capped at tag_v3_tail_len_px; PlayerPips draws stem + pin)
var _tail_base := Vector2.ZERO # WK-245v3: the tail base centre on the tab edge (local px, unscaled): the stem starts here
var _tail_gap := 0.0           # WK-245v3: tab edge -> tip distance (px); > tag_v3_tail_len_px = a stem is drawn

## text = the fighter's NAME (PartyMatch.player_name). sub = small second line ("" = none; CPUs pass "CPU").
func setup(text: String, color: Color, cpu: bool, sub: String = "") -> void:
	_label.text = text
	_sub.text = sub
	_sub.visible = sub != ""
	# WK-265 (c): a HUMAN sports tag's tab is cream with a chocolate P# (theme PlayerPipTeam / PlayerPipTeamLabel) inside the team rim.
	# Same border widths / radius / margins / font size as PlayerPip, so the M1 rect lock holds. CPU and Brawl / Trials tags unchanged.
	var cream: bool = not cpu and _team >= 0 and Tuning.wk265_sports_tag_cream  # WK-265
	_tab.theme_type_variation = &"PlayerPipTeam" if cream else &"PlayerPip"  # WK-265
	_label.theme_type_variation = &"PlayerPipTeamLabel" if cream else &"PlayerPipLabel"  # WK-265
	_label.material = null  # WK-265 (c'): only the cream human P# carries the alpha floor (a recycled pip never keeps it)
	if cream:  # WK-265: the theme variation carries the fill, border and type; no code colours on the tab or label
		var lm := ShaderMaterial.new()  # WK-265 (c'): P# alpha = min(1, pip alpha x floor / pip_idle_alpha): 1.0 pop, 0.85 settled, 0.49 overlapped
		lm.shader = LABEL_FLOOR_SHADER  # WK-265
		lm.set_shader_parameter("alpha_lift", Tuning.wk265_tag_label_alpha_floor / maxf(Tuning.pip_idle_alpha, 0.01))  # WK-265
		_label.material = lm  # WK-265
		_tab.remove_theme_stylebox_override("panel")  # WK-265
		_label.remove_theme_color_override("font_color")  # WK-265
		_pointer.color = CHOCO  # WK-265: WK-119 values (chocolate tail outline, team-colour fill)
		_fill.color = _team_color  # WK-265
		_box.vertical = true  # WK-265: a human tag is never the one-row CPU layout
		_box.add_theme_constant_override("separation", -8)  # WK-265
		_layout()  # WK-265
		return  # WK-265
	var sb: StyleBoxFlat = (_tab.get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	if cpu:
		sb.bg_color = CPU_BG
		sb.border_color = color
		_label.add_theme_color_override("font_color", PlayerIdentity.text_on_dark(color))   # WK-241e: deep goats lifted to read on the plate
		_pointer.color = color
		_fill.color = CPU_BG
	else:
		sb.bg_color = color
		_pointer.color = CHOCO
		_fill.color = color
	if _team >= 0:
		# WK-119: the team rim carries the team; the tab keeps the goat colour (identity) inside a chocolate border
		sb.border_color = CHOCO
		_pointer.color = CHOCO
		_fill.color = _team_color
	_tab.add_theme_stylebox_override("panel", sb)
	# WK-119: a CPU's sports tag is ONE row (NAME + small CPU), sized like a human pip; elsewhere the sub stacks
	_box.vertical = not (_team >= 0 and cpu)
	_box.add_theme_constant_override("separation", Tuning.sports_pip_cpu_gap if not _box.vertical else -8)
	_layout()

## WK-119: dress this pip for a sports team (team -1 = undress). Call BEFORE setup(), which applies the team colours.
func set_team(team: int, team_color: Color) -> void:
	_team = team
	_team_color = team_color
	_rim.visible = team >= 0
	if team >= 0:
		var sb: StyleBoxFlat = (_rim.get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
		sb.bg_color = team_color
		_rim.add_theme_stylebox_override("panel", sb)
		var tex: Texture2D = MARK_TEX[team % MARK_TEX.size()]   # WK-244d
		_mark.texture = tex   # WK-244d
		_mark.size = tex.get_size() * MARK_TEX_SCALE   # WK-244d: 23 x 30 (RED) / 25 x 30 (BLUE): the 28 px glyph + its padding (whole-px landing)
		var mat: ShaderMaterial = _mark.material as ShaderMaterial   # WK-244d
		if mat != null:   # WK-244d
			mat.set_shader_parameter("alpha_lift", Tuning.wk244d_mark_alpha_floor / maxf(Tuning.pip_idle_alpha, 0.01))   # WK-244d
	refresh_team_mark()   # WK-244d

## WK-244d: show / hide the TEAM MARK from the live switch (no cached copy: PlayerPips re-calls this when the switch changes).
## Brawl / Trials pips stay _team < 0, so they never wear one.
func refresh_team_mark() -> void:
	_mark.visible = _team >= 0 and Tuning.wk244d_team_mark

## WK-244d QA: the mark node (PlayerPips.wk244d_marks reads its drawn rect, visibility and glyph).
func team_mark() -> TextureRect:
	return _mark

## WK-244d QA: the glyph's outer box (keyline included) at 1080 px, unscaled; ZERO with no team dress.
func team_mark_glyph_px() -> Vector2:
	return MARK_GLYPH_PX[_team % MARK_GLYPH_PX.size()] if _team >= 0 else Vector2.ZERO

## WK-244d QA: "diamond" / "club", or "" with no team dress.
func team_mark_glyph() -> String:
	return MARK_GLYPH[_team % MARK_GLYPH.size()] if _team >= 0 else ""

func team() -> int:
	return _team

## Total height above (or below, when flipped) the origin, for the top-of-screen flip test.
func pip_height() -> float:
	if _team >= 0:
		return _rim.size.y - TAB_BOTTOM
	return _tab.size.y - TAB_BOTTOM

func tab_width() -> float:
	if _team >= 0:
		return _rim.size.x
	return _tab.size.x

## WK-119: the pip's drawn rect relative to its origin (the pointer tip), rim included — for keep-out tests.
func local_rect() -> Rect2:
	var r: Rect2 = _rim.get_rect() if _team >= 0 else _tab.get_rect()
	if _v2:   # WK-245: the posed tab + the tail outline's own box
		return Rect2(r.position * scale, r.size * scale).merge(Rect2(_tail_box.position * scale, _tail_box.size * scale))
	return Rect2(r.position * scale, r.size * scale).merge(Rect2(Vector2(-12.0, -4.0) * scale, Vector2(24.0, 8.0) * scale))

## WK-245: the drawn tab rect (team rim included, no tail) relative to the origin, at the current scale.
func tab_rect() -> Rect2:
	var r: Rect2 = _rim.get_rect() if _team >= 0 else _tab.get_rect()
	return Rect2(r.position * scale, r.size * scale)

## WK-245: the tab's own height (rim included, no tail), unscaled: the "h" of the v2 relocation metric.
func tab_height() -> float:
	return _rim.size.y if _team >= 0 else _tab.size.y

## WK-245 QA (M10): which side the team cap is drawn on: -1 left, +1 right, 0 no team dress.
func cap_side() -> int:
	if _team < 0:
		return 0
	var d: float = (_tab.position.x + _tab.size.x * 0.5) - (_rim.position.x + _rim.size.x * 0.5)
	return -1 if d > 0.5 else (1 if d < -0.5 else 0)

## WK-245: switch the v2 pose on / off (off = the flip layout exactly as before).
func set_v2(on: bool) -> void:
	if on == _v2:
		return
	_v2 = on
	_v2_off = Vector2.ZERO
	_v2_tip = Vector2.ZERO
	if on:
		_flipped = false
	_layout()

## WK-245v3: pinned-flag dress on / off (implies the v2 pose).
func set_v3(on: bool) -> void:
	if on == _v3:
		return
	_v3 = on
	if on:
		set_v2(true)
	_layout()

func is_v3() -> bool:
	return _v3

## WK-245v3: the tail base centre (local px, unscaled) and the stem length (px past the capped tail; 0 at home).
func tail_base() -> Vector2:
	return _tail_base

func stem_len() -> float:
	return maxf(_tail_gap - Tuning.tag_v3_tail_len_px, 0.0) if _v3 else 0.0

## WK-245: pose the tab at its home layout + `off` and point the tail at `tip` (both local px, unscaled); `stem` = the lift
## fallback's stem instead of the triangle.
func set_v2_pose(off: Vector2, tip: Vector2, stem: bool = false) -> void:
	off = off.round()
	tip = tip.round()
	if off == _v2_off and tip == _v2_tip and stem == _v2_stem:
		return
	_v2_off = off
	_v2_tip = tip
	_v2_stem = stem
	_layout()

## Flipped = the pip hangs BELOW the anchor, pointer up (goat near the top edge of the screen).
func set_flipped(f: bool) -> void:
	if f == _flipped:
		return
	_flipped = f
	_layout()

## Spawn / pop-in punch (same feel as the old NameTag pop).
func pop() -> void:
	if _pop_tw != null and _pop_tw.is_valid():
		_pop_tw.kill()
	scale = Vector2.ZERO
	_pop_tw = create_tween()
	_pop_tw.tween_property(self, "scale", Vector2(1.15, 1.15), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tw.tween_property(self, "scale", Vector2.ONE, 0.08)

func _layout() -> void:
	var sz: Vector2 = _tab.get_combined_minimum_size()
	_tab.size = sz
	var s: float = -1.0 if _flipped else 1.0
	_pointer.scale.y = s
	_fill.scale.y = s
	if not _v2 and (_pointer.polygon.size() != 3 or _pointer.polygon[2] != Vector2(0.0, 4.0)):   # WK-245: v2 off again -> the authored pointer
		_pointer.polygon = PackedVector2Array([Vector2(-12.0, -14.0), Vector2(12.0, -14.0), Vector2(0.0, 4.0)])
		_fill.polygon = PackedVector2Array([Vector2(-7.0, -17.0), Vector2(7.0, -17.0), Vector2(0.0, -3.0)])
	if _team >= 0:
		# WK-119: rim = tab grown by sports_pip_rim_px, plus sports_pip_cap_px more on the home side; the WHOLE rim is
		# centred on the pointer and its outer edge sits where the tab's edge used to (the tail hangs off the rim).
		var rim: float = Tuning.sports_pip_rim_px
		var cap: float = Tuning.sports_pip_cap_px
		var rsz := Vector2(sz.x + rim * 2.0 + cap, sz.y + rim * 2.0)
		_rim.size = rsz
		var rx: float = -rsz.x * 0.5
		_rim.position = Vector2(rx, -TAB_BOTTOM) if _flipped else Vector2(rx, TAB_BOTTOM - rsz.y)
		var tx: float = rx + rim + (cap if _team == 0 else 0.0)
		_tab.position = Vector2(tx, _rim.position.y + rim)
		if _v2:   # WK-245
			_rim.position += _v2_off
			_tab.position += _v2_off
			_v2_tail(_rim.get_rect())
		_place_team_mark()   # WK-244d: from the final rim rect (v2 / v3 offset and the flip ride along)
		return
	if _flipped:
		_tab.position = Vector2(-sz.x * 0.5, -TAB_BOTTOM)
	else:
		_tab.position = Vector2(-sz.x * 0.5, TAB_BOTTOM - sz.y)
	if _v2:   # WK-245
		_tab.position += _v2_off
		_v2_tail(_tab.get_rect())

## WK-244d (brief §3.2): centre the mark wk244d_mark_inset_px in from the rim's outer HOME edge (RED left, BLUE right), at the rim's
## vertical centre. Reads _rim only; nothing reads the mark back.
func _place_team_mark() -> void:
	var ins: float = Tuning.wk244d_mark_inset_px
	var cx: float = _rim.position.x + ins if _team == 0 else _rim.position.x + _rim.size.x - ins
	var c := Vector2(cx, _rim.position.y + _rim.size.y * 0.5)
	_mark.position = c - _mark.size * 0.5

## WK-245 (spec §4.1 rule 5): the tail = a 24 px-base triangle from the tab edge nearest the tip to the tip. Its base centre is
## the point of that edge closest to the tip, kept Tuning.tag_v2_tail_inset_px from the corners. Same proportions as the
## authored pointer (outline base 2 px inside the edge, apex 4 px past the tip; fill base 5 px inside, 14 px wide, apex 3 px
## short), so at home (tip straight below the tab centre) it is the old pointer exactly.
func _v2_tail(r: Rect2) -> void:
	_pointer.scale = Vector2.ONE
	_fill.scale = Vector2.ONE
	var t: Vector2 = _v2_tip
	var dxo: float = maxf(maxf(r.position.x - t.x, t.x - r.end.x), 0.0)
	var dyo: float = maxf(maxf(r.position.y - t.y, t.y - r.end.y), 0.0)
	var ins: float = Tuning.tag_v2_tail_inset_px
	var e: Vector2
	var n: Vector2
	if dyo >= dxo:   # the tip is below (or above) the tab: bottom / top edge
		var below: bool = t.y >= r.get_center().y
		var ex: float = clampf(t.x, r.position.x + ins, r.end.x - ins) if r.size.x > ins * 2.0 else r.get_center().x
		e = Vector2(ex, r.end.y if below else r.position.y)
		n = Vector2(0.0, 1.0 if below else -1.0)
	else:   # beside the tab (ceiling orbit): left / right edge
		var right: bool = t.x >= r.get_center().x
		var ey: float = clampf(t.y, r.position.y + ins, r.end.y - ins) if r.size.y > ins * 2.0 else r.get_center().y
		e = Vector2(r.end.x if right else r.position.x, ey)
		n = Vector2(1.0 if right else -1.0, 0.0)
	var tg := Vector2(-n.y, n.x)
	var dv: Vector2 = t - e
	var d: Vector2 = dv.normalized() if dv.length() > 1.0 else n
	var apex: Vector2 = t + d * 4.0
	_tail_base = e
	_tail_gap = dv.length()
	if _v3:   # WK-245v3: the tail stops tag_v3_tail_len_px from the edge (at home = the authored pointer to the pin top); the rest is the stem
		var tl: float = minf(dv.length(), Tuning.tag_v3_tail_len_px)
		var t3: Vector2 = e + d * tl
		apex = t3 + d * 4.0
		_pointer.polygon = PackedVector2Array([e - n * 2.0 - tg * 12.0, e - n * 2.0 + tg * 12.0, apex])
		_fill.polygon = PackedVector2Array([e - n * 5.0 - tg * 7.0, e - n * 5.0 + tg * 7.0, t3 - d * 3.0])
	elif _v2_stem and dv.length() > 16.0:   # lift fallback: 6 px chocolate stem with a 2 px core, tab edge -> head anchor
		var sn := Vector2(-d.y, d.x)
		var s0: Vector2 = e - n * 2.0
		_pointer.polygon = PackedVector2Array([s0 - sn * 3.0, s0 + sn * 3.0, t + sn * 3.0, t - sn * 3.0])
		_fill.polygon = PackedVector2Array([s0 - n * 3.0 - sn * 1.0, s0 - n * 3.0 + sn * 1.0, t - d * 2.0 + sn * 1.0, t - d * 2.0 - sn * 1.0])
	else:
		_pointer.polygon = PackedVector2Array([e - n * 2.0 - tg * 12.0, e - n * 2.0 + tg * 12.0, apex])
		_fill.polygon = PackedVector2Array([e - n * 5.0 - tg * 7.0, e - n * 5.0 + tg * 7.0, t - d * 3.0])
	var bx := Rect2(apex, Vector2.ZERO)
	for q in _pointer.polygon:
		bx = bx.expand(q)
	_tail_box = bx
