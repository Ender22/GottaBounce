extends Control
## WK-241b (herd_lobby_10 §5.2 / §6): one joined seat's marker on the Herd Lobby SELECT BAR. It rides under the
## medallion that seat is on. Three looks, all theme variations (the fill is one bg_color override):
##   browse  SeatToken        goat-colour pill + 4 px chocolate rim + an up notch (same look as the panel's P-badge)
##   locked  SeatTokenLocked  chocolate pill, cream rim, white P#, no notch (stamped: the goat is taken)
##   disc    SeatTokenDisc    grey pill, cream P#, no notch, 0.85 alpha (the pad dropped; the panel carries the alarm)
## The token always carries the P#, and notch / no notch carries browse vs lock: never colour alone.
## View only: SelectBar decides WHICH motion; this script only knows how to do each one. Every motion kills and
## replaces the running one (held repeats retarget, never queue).

@onready var _pill: PanelContainer = $Pill
@onready var _label: Label = $Pill/Label
@onready var _notch: Control = $Notch
@onready var _dress: Panel = $Dress   # WK-244c (ux Fix 4): the team dress behind the pill (sports, switch on)

var look := ""            # "browse" | "locked" | "disc" ("" = never styled)
var dress_team := -1      # WK-244c: 0 RED / 1 BLUE dress (home side thicker), -1 = undressed
var _notch_rest := Vector2(-9.0, 4.0)   # WK-244c: the notch's authored offset_top / offset_bottom
var target_x := 0.0       # rest x (left edge) the token is at / heading to
var base_y := 0.0         # rest y (top edge)
var _fill := Color.WHITE
var _pop_dest := 0.0
var _popping := false
var _x_tw: Tween
var _y_tw: Tween
var _s_tw: Tween

func set_look(l: String, fill: Color, text: String) -> void:
	look = l
	_fill = fill
	_label.text = text
	_notch.visible = l == "browse"
	modulate.a = 0.85 if l == "disc" else 1.0
	var dressed: bool = dress_team >= 0   # WK-244c: the shadow moves to the dress (no double shadow)
	match l:
		"locked":
			_pill.theme_type_variation = &"SeatTokenLockedDressed" if dressed else &"SeatTokenLocked"
			_label.theme_type_variation = &"SeatTokenLabel"
		"disc":
			_pill.theme_type_variation = &"SeatTokenDisc"
			_label.theme_type_variation = &"SeatTokenLabelDisc"
		_:
			_pill.theme_type_variation = &"SeatTokenDressed" if dressed else &"SeatToken"
			_label.theme_type_variation = &"SeatTokenLabel"
	_pill.remove_theme_stylebox_override("panel")
	if l == "browse" or l == "disc":
		var base: StyleBox = _pill.get_theme_stylebox("panel")
		if base is StyleBoxFlat:
			var sb: StyleBoxFlat = (base as StyleBoxFlat).duplicate()
			if l == "browse":
				sb.bg_color = fill
			else:
				var t: Color = Tuning.lobby_disc_bust_tint
				sb.bg_color = Color(t.r, t.g, t.b, 1.0)   # the token's own 0.85 alpha carries the fade
			_pill.add_theme_stylebox_override("panel", sb)
	(_notch as Object).set("fill", fill)

# ------------------------------------------------------------------ motions
func _kill(t: Tween) -> void:
	if t != null and t.is_valid():
		t.kill()

## A pop that was cut short lands where it was going (a wrap must never turn into a streak across the bar).
func _settle_pop() -> void:
	if _popping:
		_popping = false
		position.x = _pop_dest

func _kill_all() -> void:
	_kill(_x_tw)
	_kill(_y_tw)
	_kill(_s_tw)
	_settle_pop()

## No motion: restored lobby, first frame, the reveal after the entrance stagger.
func place(x: float) -> void:
	_kill_all()
	target_x = x
	position = Vector2(x, base_y)
	scale = Vector2.ONE
	visible = true

## Adjacent step: x glides (QUAD out) while y arcs up and lands with TRANS_BACK, so the token hops.
func hop_to(x: float) -> void:
	_kill(_x_tw)
	_kill(_y_tw)
	_settle_pop()
	if scale != Vector2.ONE:
		_kill(_s_tw)
		scale = Vector2.ONE
	target_x = x
	_x_tw = create_tween()
	_x_tw.tween_property(self, "position:x", x, Tuning.herd_bar_hop_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_y_tw = create_tween()
	_y_tw.tween_property(self, "position:y", base_y - Tuning.herd_bar_hop_arc_px, Tuning.herd_bar_hop_up_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_y_tw.tween_property(self, "position:y", base_y, Tuning.herd_bar_hop_down_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Re-centre under the same medallion (another token joined / left it): a short glide, no arc.
func slide_to(x: float) -> void:
	if _popping:
		_pop_dest = x
		target_x = x
		return
	_kill(_x_tw)
	target_x = x
	_x_tw = create_tween()
	_x_tw.tween_property(self, "position:x", x, Tuning.herd_bar_hop_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Wrap / random spin / any far jump: shrink away here, grow in there (never streak 1400 px across the bar).
func pop_to(x: float) -> void:
	_kill_all()
	position.y = base_y
	target_x = x
	_pop_dest = x
	_popping = true
	_s_tw = create_tween()
	_s_tw.tween_property(self, "scale", Vector2.ZERO, Tuning.herd_bar_pop_out_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_s_tw.tween_callback(func() -> void:
		_popping = false
		position.x = _pop_dest)
	_s_tw.tween_property(self, "scale", Vector2.ONE * Tuning.herd_bar_pop_peak, Tuning.herd_bar_pop_in_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_s_tw.tween_property(self, "scale", Vector2.ONE, Tuning.herd_bar_pop_settle_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Join: pops in under the default goat (0 -> peak -> 1.0 over herd_bar_join_t), timed with the panel's join bounce.
func join_at(x: float) -> void:
	_kill_all()
	target_x = x
	position = Vector2(x, base_y)
	visible = true
	scale = Vector2.ZERO
	_s_tw = create_tween()
	_s_tw.tween_property(self, "scale", Vector2.ONE * Tuning.herd_bar_pop_peak, Tuning.herd_bar_join_t * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_s_tw.tween_property(self, "scale", Vector2.ONE, Tuning.herd_bar_join_t * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Leave: scales to 0 (EASE_IN) and hides.
func leave() -> void:
	_kill_all()
	_s_tw = create_tween()
	_s_tw.tween_property(self, "scale", Vector2.ZERO, Tuning.herd_bar_leave_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_s_tw.tween_callback(func() -> void:
		visible = false
		scale = Vector2.ONE)

## Lock: the restyled (locked) token stamps down from herd_bar_stamp_from.
func stamp() -> void:
	_scale_from(Tuning.herd_bar_stamp_from, Tuning.herd_bar_stamp_t, Tween.TRANS_BACK)

## Un-ready: the restyled (browse) token settles up from herd_bar_unready_from.
func unstamp() -> void:
	_scale_from(Tuning.herd_bar_unready_from, Tuning.herd_bar_unready_t, Tween.TRANS_QUAD)

## Reclaimed after a disconnect: back to its look with a pop.
func bump() -> void:
	_kill(_s_tw)
	_s_tw = create_tween()
	_s_tw.tween_property(self, "scale", Vector2.ONE * Tuning.herd_bar_pop_peak, Tuning.herd_bar_pop_in_t * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_s_tw.tween_property(self, "scale", Vector2.ONE, Tuning.herd_bar_pop_settle_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _scale_from(from: float, t: float, trans: int) -> void:
	_kill(_s_tw)
	_settle_pop()
	scale = Vector2.ONE * from
	_s_tw = create_tween()
	_s_tw.tween_property(self, "scale", Vector2.ONE, t).set_trans(trans).set_ease(Tween.EASE_OUT)

## A HELD direction hit the end of the row (no wrap on a repeat, WK-46): a quiet 6 px push in the held direction and
## back, so the stop never reads as a dead stick (CC-5.2). "Release and press again to wrap."
func nudge(dir: int) -> void:
	_kill(_x_tw)   # usually cuts the last hop's glide short: carry on from where the token is (no snap)
	_settle_pop()
	_x_tw = create_tween()
	_x_tw.tween_property(self, "position:x", target_x + Tuning.herd_bar_nudge_px * float(signi(dir)), Tuning.herd_bar_nudge_out_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_x_tw.tween_property(self, "position:x", target_x, Tuning.herd_bar_nudge_back_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## WK-244c (ux annex Fix 4): wear team `team`'s dress behind the pill: + 5 px top / bottom / away and + 15 px on the home side (RED
## left, BLUE right) = 70 x 54; team fill, 2 px chocolate. The notch sits on the dress top. -1 = undressed (Brawl / Trials / OFF).
func set_dress(team: int) -> void:  # WK-244c
	dress_team = clampi(team, -1, 1)  # WK-244c
	_dress.visible = dress_team >= 0  # WK-244c
	var d: float = Tuning.wk244_token_dress_px  # WK-244c
	var h: float = Tuning.wk244_token_dress_home_px  # WK-244c
	if dress_team >= 0:  # WK-244c
		_dress.theme_type_variation = &"SeatTokenTeamRed" if dress_team == 0 else &"SeatTokenTeamBlue"  # WK-244c
		_dress.offset_left = -(h if dress_team == 0 else d)  # WK-244c
		_dress.offset_right = size.x + (d if dress_team == 0 else h)  # WK-244c
		_dress.offset_top = -d  # WK-244c
		_dress.offset_bottom = size.y + d  # WK-244c
	_notch.offset_top = _notch_rest.x - (d if dress_team >= 0 else 0.0)  # WK-244c
	_notch.offset_bottom = _notch_rest.y - (d if dress_team >= 0 else 0.0)  # WK-244c
	if look != "":  # WK-244c: re-apply the pill look (dressed pills drop their shadow)
		set_look(look, _fill, _label.text)  # WK-244c

## WK-244c (Fix 7): a team flip restyles the token and pops it to herd_bar_pop_peak.  # WK-244c
func team_pop() -> void:  # WK-244c
	bump()  # WK-244c
