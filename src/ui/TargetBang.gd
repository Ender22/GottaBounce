extends Control
## WK-26 "!" TARGET WARNING (audit D-07): a small shout-burst (the shared tintable assets/fx/word_burst.png, fx_tint in
## the AIMER's colour) with a cream "!" in Lilita One, hung by the head of the goat a super is aimed at. The burst's
## tail points at the head (flipped when the bubble sits on the left; flipped vertically when it hangs below). Screen
## space (LivingCues' CanvasLayer), so it never shrinks with the camera zoom. It pops in, then throbs faster as the
## aimer's 2 s fuse burns down.
## WK-204 (CD7-04): ONE marker per TARGETED goat. The bubble wears the colour of the aimer whose fuse is furthest along
## (the next super to land); from Tuning.super_aim_bang_pip_min aimers a row of chocolate-rimmed pips in every aimer's
## colour (oldest aim first) sits on its bottom rim, so "three goats are aiming at you" is one compact read, not three
## bubbles over the scrum. Base size = Tuning.super_aim_bang_scale x the WK-26 bubble.
## Presentation only: LivingCues owns grouping / placement / visibility every frame.

const POP_TIME := 0.12
const THROB_HZ_MIN := 3.0    # throb rate at aim entry ...
const THROB_HZ_MAX := 9.0    # ... and at the auto-fire cap
const THROB_AMP := 0.10      # +-10 % scale
const HALF := Vector2(44.5, 37.5)    # half-size of the bubble at scale 1 (word_burst.png 772 x 649 x 0.115)
const TAIL := Vector2(-27.0, 33.0)   # the tail tip relative to the bubble centre at scale 1, unflipped (points down-left)

@onready var _pivot: Control = $Pivot
@onready var _burst: Sprite2D = $Pivot/Burst
@onready var _pips: HBoxContainer = $Pivot/Pips

var aimer_idx := -1          # QA: the lead aimer (fuse furthest along) whose colour the bubble wears
var aimers: Array = []       # QA (WK-204): every aimer marking this goat, oldest aim first
var target_idx := -1         # QA: the goat it hangs over
var slot := -1               # LivingCues placement slot (sticky per target; see LivingCues._bang_slots)
var offset := Vector2.ZERO   # LivingCues: current (smoothed) offset of the bubble centre from the goat's screen centre
var _phase := 0.0
var _pop := 0.0              # 0..1 pop-in progress (restarts when the marker appears)

## WK-204: a marker belongs to one target goat for its whole life.
func setup(target: int) -> void:
	target_idx = target
	var d: float = Tuning.super_aim_bang_pip_px / maxf(Tuning.super_aim_bang_scale, 0.05)   # pivot units
	for c in _pips.get_children():
		(c as Control).custom_minimum_size = Vector2(d, d)
	_pips.offset_top = HALF.y - d * 0.75   # the pip row straddles the bubble's bottom rim
	_pips.offset_bottom = _pips.offset_top + d

## WK-204: (re)assign the aimers, ordered oldest aim first; `lead` = the one whose colour the bubble wears.
func set_aimers(ids: Array, colors: Array, lead: int) -> void:
	var grew: bool = visible and ids.size() > aimers.size()
	aimers = ids.duplicate()
	aimer_idx = int(ids[lead]) if lead >= 0 and lead < ids.size() else -1
	if lead >= 0 and lead < colors.size():
		_burst.self_modulate = colors[lead]
	var show_pips: bool = ids.size() >= Tuning.super_aim_bang_pip_min
	_pips.visible = show_pips
	var kids: Array = _pips.get_children()
	for k in range(kids.size()):
		var pip: Panel = kids[k]
		pip.visible = show_pips and k < colors.size()
		if pip.visible:
			var sb: StyleBoxFlat = pip.get_theme_stylebox("panel") as StyleBoxFlat
			if sb != null:
				sb.bg_color = colors[k]
	if grew:
		_pop = minf(_pop, Tuning.super_aim_bang_rejoin_pop)   # another aimer joined: re-pop so it reads as a fresh threat

## The marker just appeared: restart the pop so it reads as a new warning.
func appear() -> void:
	_pop = 0.0
	slot = -1

## flip_h = the bubble sits LEFT of the point it warns (tail must point down-right); flip_v = it hangs BELOW (tail up).
func place(screen_pos: Vector2, flip_h: bool, flip_v: bool, fuse: float, delta: float) -> void:
	position = screen_pos.round()
	_burst.flip_h = flip_h
	_burst.flip_v = flip_v
	_pop = minf(1.0, _pop + delta / POP_TIME)
	_phase += delta * TAU * lerpf(THROB_HZ_MIN, THROB_HZ_MAX, clampf(fuse, 0.0, 1.0))
	var pop_s: float = 0.3 + 0.7 * _ease_back(_pop)
	var s: float = Tuning.super_aim_bang_scale * pop_s * (1.0 + THROB_AMP * sin(_phase) * _pop)
	_pivot.scale = Vector2(s, s)

## Half-size (canvas px) of the bubble at rest, for keep-out checks (the throb adds up to THROB_AMP).
func half_size() -> Vector2:
	return HALF * Tuning.super_aim_bang_scale

## Tail tip (canvas px) relative to the bubble centre for the given flips.
func tail_tip(flip_h: bool, flip_v: bool) -> Vector2:
	var t: Vector2 = TAIL * Tuning.super_aim_bang_scale
	return Vector2(-t.x if flip_h else t.x, -t.y if flip_v else t.y)

func _ease_back(t: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var u := t - 1.0
	return 1.0 + c3 * u * u * u + c1 * u * u
