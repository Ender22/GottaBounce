extends Node2D
## WK-131 "NOT YET!" pop (brief §6.3 item 4): a cream Lilita One word with a 6 wpx chocolate outline after a small closed
## padlock glyph (the gate badge at 30 wpx), spawned in WORLD space by KickoffGate when the ball clonks off a closed gate.
## It sits court-side of the gate and above the contact point (never over the ball; z 39 under the ball's 40).
## Motion: scale 0.6 -> 1.15 -> 1.0 in 0.12 s, rise 30 wpx, hold, gone by 0.6 s. Presentation only.

const GLYPH_WPX := 30.0
const GAP := 8.0
const POP_T := 0.12
const RISE := 30.0
const LIFE := 0.6
const FADE := 0.16
const CAP_RATIO := 0.70             # Lilita One cap height / font size (34 wpx caps -> ~49 px font)

@onready var _box: Node2D = $Box
@onready var _lock: Sprite2D = $Box/Lock
@onready var _label: Label = $Box/Label

var _total := 0.0                   # WK-231: content width (glyph + gap + word), wpx
var _content_h := 0.0               # WK-231: content height, wpx
var _guard := false                 # WK-231: keep_readable() armed (the OPEN! call only; NOT YET! is unchanged)
var _base := Vector2.ZERO           # WK-231: placed position before the safe-line shift
var _goat_a := 1.0                  # WK-231: goat-overlap fade (applied to the Box, so the life fade on self composes)

## `at` = the pop's inner edge point (court side of the gate), `md` = +1 grows to the right, -1 to the left.
## WK-155: optional `glyph` (default the closed padlock), `cap_wpx` (default Tuning.sports_gate_pop_wpx) and `life`
## (default LIFE) so the gate's OPEN! call reuses this pop with the open padlock, bigger and held longer.
func present(at: Vector2, md: float, text: String, glyph: Texture2D = null, cap_wpx: float = -1.0, life: float = -1.0) -> void:
	_label.text = text
	if glyph != null:
		_lock.texture = glyph
	var cap: float = cap_wpx if cap_wpx > 0.0 else Tuning.sports_gate_pop_wpx
	var life_s: float = maxf(life, FADE + POP_T) if life > 0.0 else LIFE
	var glyph_wpx: float = GLYPH_WPX * cap / Tuning.sports_gate_pop_wpx
	var ls: LabelSettings = _label.label_settings
	if ls != null:
		ls = ls.duplicate() as LabelSettings   # the scene's LabelSettings is shared by every pop instance
		ls.font_size = int(round(cap / CAP_RATIO))
		_label.label_settings = ls
	_label.reset_size()
	var lsz: Vector2 = _label.get_minimum_size()
	_label.size = lsz
	_lock.scale = Vector2.ONE * (glyph_wpx / float(_lock.texture.get_width()))
	var total: float = glyph_wpx + GAP + lsz.x
	_total = total   # WK-231
	_content_h = maxf(lsz.y, glyph_wpx)   # WK-231
	# content laid out left -> right, centred on the box origin
	_lock.position = Vector2(-total * 0.5 + glyph_wpx * 0.5, 0.0)
	_label.position = Vector2(-total * 0.5 + glyph_wpx + GAP, -lsz.y * 0.5)
	global_position = Vector2(at.x + md * total * 0.5, at.y)
	_base = global_position   # WK-231
	_box.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(_box, "scale", Vector2(1.15, 1.15), POP_T * 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_box, "scale", Vector2.ONE, POP_T * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	var tr := create_tween()
	tr.tween_property(_box, "position:y", -RISE, life_s - FADE).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var tf := create_tween()
	tf.tween_interval(life_s - FADE)
	tf.tween_property(self, "modulate:a", 0.0, FADE)
	tf.tween_callback(queue_free)

## WK-231: move the placed pop vertically so its content's bottom edge sits at world y `bottom_y` (call right after present()).
func sit_bottom_at(bottom_y: float) -> void:
	global_position.y = bottom_y - _content_h * 0.5
	_base = global_position

## WK-231: arm the OPEN! call's readability guards for its life: fade to Tuning.wk231_goat_fade_alpha while a living goat's
## body overlaps the word (Tuning.wk231_goat_fade) and stay inside the TV safe line incl. the rise (Tuning.wk231_safe_clamp).
func keep_readable() -> void:
	_guard = Tuning.wk231_goat_fade or Tuning.wk231_safe_clamp
	if _guard:
		_process(0.0)

func _process(delta: float) -> void:
	if not _guard:
		return
	if Tuning.wk231_safe_clamp:
		_clamp_safe()
	if Tuning.wk231_goat_fade:
		var want: float = Tuning.wk231_goat_fade_alpha if _goat_over() else 1.0
		var rd: float = delta / maxf(Engine.time_scale, 0.05)   # hit-stop must not freeze the fade
		_goat_a = move_toward(_goat_a, want, rd / maxf(Tuning.wk231_goat_fade_s, 0.001) * absf(1.0 - Tuning.wk231_goat_fade_alpha)) if delta > 0.0 else want
		_box.modulate.a = _goat_a

## WK-231: the word's world rect right now (rise included, pop scale ignored: it settles to 1 in 0.12 s).
func _content_rect() -> Rect2:
	var c: Vector2 = global_position + _box.position
	return Rect2(c - Vector2(_total, _content_h) * 0.5, Vector2(_total, _content_h))

## WK-231: does any living goat's body (radius x 1.1, the body art) or its NAME TAG come within Tuning.wk231_fade_pad_wpx of the
## word? (ux Fix 1: a goat hovering at the top of the mouth carries its tag exactly where the word sits.) The tags are the rects
## PlayerPips actually drew (tag_qa, screen px, read-only; the word is NOT an obstacle for the tag avoider); without PlayerPips a
## tag strip above each goat (wk231_tag_half_w_wpx x wk231_tag_reach_wpx) stands in.
func _goat_over() -> bool:
	var r: Rect2 = _content_rect().grow(Tuning.wk231_fade_pad_wpx)
	var tags: Array = _drawn_tags_world()
	for p in get_tree().get_nodes_in_group("players"):
		if not (p is Node2D) or not is_instance_valid(p) or not (p as Node2D).is_visible_in_tree():
			continue
		if p.has_method("is_dead") and bool(p.call("is_dead")):
			continue
		var rv: Variant = p.get("_radius")
		var rr: float = (float(rv) if rv != null else 44.0) * 1.1
		var c: Vector2 = (p as Node2D).global_position
		var q := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
		if q.distance_to(c) < rr:
			return true
		if tags.is_empty() and r.intersects(Rect2(c.x - Tuning.wk231_tag_half_w_wpx, c.y - rr - Tuning.wk231_tag_reach_wpx,
				Tuning.wk231_tag_half_w_wpx * 2.0, Tuning.wk231_tag_reach_wpx)):
			return true   # fallback tag strip (no PlayerPips rects)
	for t in tags:
		if r.intersects(t as Rect2):
			return true
	return false

## WK-231: the living name tags PlayerPips drew last frame (PlayerPips.tag_qa "r", screen px) in this layer's world space.
## Empty when there is no PlayerPips (the caller falls back to the tag strip).
func _drawn_tags_world() -> Array:
	var out: Array = []
	var scene: Node = get_tree().current_scene
	var pp: Variant = scene.get("_pips") if scene != null else null
	if pp == null or not is_instance_valid(pp) or not (pp as Object).has_method("tag_qa"):
		return out
	var inv: Transform2D = (get_global_transform_with_canvas() * global_transform.affine_inverse()).affine_inverse()   # screen -> world
	for row in (pp as Object).call("tag_qa"):
		var sr: Rect2 = row["r"]
		var a: Vector2 = inv * sr.position
		var b: Vector2 = inv * sr.end
		out.append(Rect2(a, Vector2.ZERO).expand(b))
	return out

## WK-231: shift the pop so the word, over its WHOLE rise, stays inside Tuning.tv_safe_inset (screen px -> world via the canvas
## transform of this world-following layer).
func _clamp_safe() -> void:
	var xf: Transform2D = get_global_transform_with_canvas() * global_transform.affine_inverse()   # world -> screen px
	var k: float = xf.get_scale().x
	if k <= 0.0001:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var safe: Vector2 = Tuning.tv_safe_inset(vp)
	var r := Rect2(_base - Vector2(_total, _content_h) * 0.5 - Vector2(0.0, RISE), Vector2(_total, _content_h + RISE))
	var s0: Vector2 = xf * r.position
	var s1: Vector2 = xf * r.end
	var d := Vector2.ZERO
	if s0.x < safe.x:
		d.x = safe.x - s0.x
	elif s1.x > vp.x - safe.x:
		d.x = (vp.x - safe.x) - s1.x
	if s0.y < safe.y:
		d.y = safe.y - s0.y
	elif s1.y > vp.y - safe.y:
		d.y = (vp.y - safe.y) - s1.y
	global_position = _base + d / k
