extends Control
## Herd Lobby SELECT BAR medallion (audit §E.9 row 2 · WK-241b herd_lobby_10 §5.3): one goat in its colour plate.
## LOCKED (some human READY on it) = desaturated + the green check; BROWSED (a PICKING seat's token is under it) =
## lifted to Tuning.herd_bar_lift + the cream MedallionFocus ring. Wiggles when a cycling player skips it because
## it is taken (E.10). The P# lives on the SelectBar's seat tokens now (the old B1-B4 badges are gone, so a P#
## never shows twice). View only — the lobby / SelectBar drive it.

const DESAT_SHADER := preload("res://assets/shaders/ui_desaturate.gdshader")
## WK-18 / lobby review L6: a LOCKED ("taken") medallion desaturates to 0.6 and dims a touch, and wears the
## MenuCard green check (drawn PadGlyph) top-right.
const TAKEN_SATURATION := 0.6
const TAKEN_VALUE := 0.85

@onready var _body: Control = $Body
@onready var _plate: Panel = $Body/Plate
@onready var _art: TextureRect = $Body/Art
@onready var _check: Control = $Body/Check

var goat_index := 0
var _color := Color.WHITE
var _taken := false
var _browsed := false
var _desat: ShaderMaterial = null
var _desat_k := 0.0   # 0 = full colour, 1 = taken look
var _lift_tw: Tween
var _desat_tw: Tween
var _check_tw: Tween

func _ready() -> void:
	# one material per medallion (its uniforms differ per goat); body + plate + shine + art share it via the root.
	# The check keeps its own (default) material: it stays green on a desaturated plate.
	_desat = ShaderMaterial.new()
	_desat.shader = DESAT_SHADER
	material = _desat
	for n: CanvasItem in [_body, _plate, $Body/Plate/Shine, _art]:
		n.use_parent_material = true
	_set_desat(0.0)

func _set_desat(k: float) -> void:
	_desat_k = k
	_desat.set_shader_parameter("saturation", lerpf(1.0, TAKEN_SATURATION, k))
	_desat.set_shader_parameter("value", lerpf(1.0, TAKEN_VALUE, k))

func setup(idx: int, color: Color, tex: Texture2D) -> void:
	goat_index = idx
	_color = color
	_art.texture = tex
	_apply_plate()

## The plate's look comes from the theme (Medallion / MedallionFocus variation); the goat fill is the single
## bg_color override on top of whichever variation is active (spec §5.3).
func _apply_plate() -> void:
	_plate.theme_type_variation = &"MedallionFocus" if _browsed else &"Medallion"
	_plate.remove_theme_stylebox_override("panel")
	var base: StyleBox = _plate.get_theme_stylebox("panel")
	if base is StyleBoxFlat:
		var sb: StyleBoxFlat = (base as StyleBoxFlat).duplicate()
		sb.bg_color = _color
		_plate.add_theme_stylebox_override("panel", sb)

func is_taken() -> bool:
	return _taken

## Which P-slots (0-based) have this goat LOCKED. Any = desaturate (0.12 s) + the check stamps 1.6 -> 1.0; none =
## colour returns and the check fades (0.10 s). `animate` false = snap (restored lobby, first frame).
func set_locked_by(slots: Array, animate := true) -> void:
	var any: bool = not slots.is_empty()
	if any == _taken:
		return
	_taken = any
	if _desat_tw != null and _desat_tw.is_valid():
		_desat_tw.kill()
	if _check_tw != null and _check_tw.is_valid():
		_check_tw.kill()
	if any and _browsed:
		set_browsed(false, animate)   # a locked medallion never lifts
	if not animate:
		_set_desat(1.0 if any else 0.0)
		_check.visible = any
		_check.scale = Vector2.ONE
		_check.modulate.a = 1.0
		return
	_desat_tw = create_tween()
	_desat_tw.tween_method(_set_desat, _desat_k, 1.0 if any else 0.0, Tuning.herd_bar_desat_t)
	if any:
		_check.visible = true
		_check.modulate.a = 1.0
		_check.scale = Vector2.ONE * Tuning.herd_bar_stamp_from
		_check_tw = _check.create_tween()
		_check_tw.tween_property(_check, "scale", Vector2.ONE, Tuning.herd_bar_stamp_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_check_tw = _check.create_tween()
		_check_tw.tween_property(_check, "modulate:a", 0.0, Tuning.herd_bar_check_fade_t)
		_check_tw.tween_callback(func() -> void:
			_check.visible = false
			_check.modulate.a = 1.0)

## A PICKING seat's token is under this medallion: lift 1.0 -> herd_bar_lift (TRANS_BACK) + the cream ring; off =
## drop back (TRANS_QUAD). The lift scales the Body, so the entrance stagger (root scale) and the wiggle (root
## rotation) never fight it. A locked medallion never lifts.
func set_browsed(on: bool, animate := true) -> void:
	if on and _taken:
		on = false
	if on == _browsed:
		return
	_browsed = on
	_apply_plate()
	if _lift_tw != null and _lift_tw.is_valid():
		_lift_tw.kill()
	var to: Vector2 = Vector2.ONE * (Tuning.herd_bar_lift if on else 1.0)
	if not animate:
		_body.scale = to
		return
	_lift_tw = _body.create_tween()
	if on:
		_lift_tw.tween_property(_body, "scale", to, Tuning.herd_bar_lift_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_lift_tw.tween_property(_body, "scale", to, Tuning.herd_bar_drop_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func is_browsed() -> bool:
	return _browsed

func wiggle() -> void:
	MenuFX.reject_shake(self)
