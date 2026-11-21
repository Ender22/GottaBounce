extends Control
## The living title backdrop (visual_brief §1 / frontend_ux_spec §2.1). The SAME grassy-sky art drifts
## behind every shell screen (sub-screens drop their own scrim on top) so the world is never frozen:
## a slow Ken-Burns on the art + six goats of the Herd bobbing/drifting/sway-squashing at different depths.
## Pure presentation (no widgets) so building it in code is fine.
## WK-241b (herd_lobby_10 §8 title rule): the six bobber SLOTS keep the owner-approved 3 + 3 composition; WHICH goats fill
## them is a per-boot seeded pick from the whole roster (cast()), so goats 7-10 get title time too. Constraints: at least
## Tuning.herd_title_min_new of the new goats (roster positions 7+) every boot, and no two goats in one column closer
## than Tuning.herd_title_column_de (CIEDE2000). The cast is static for the boot, so every Backdrop instance (shell,
## standalone lobby) shows the same goats and the herd never swaps under the player mid-session.

const BG_PATH := "res://assets/ui/title_bg.png"
const SPRITE_DIR := "res://assets/characters/bouncer_%s_idle.png"

# per-bobber SLOT: center (design-space 1920x1080), box size, depth alpha, flip (face LEFT).
# OWNER 2026-07-19 layout: the Herd flanks the title — 3 BIG on each SIDE, both columns facing
# INWARD toward the logo/menu (native art faces RIGHT, so the right column flips). Sizes step up
# top->bottom on each side so the columns read as a crowd with depth, not a grid.
# WK-241b: the skin per slot comes from cast() (slots 0-2 = left column, 3-5 = right column).
const BOBBERS := [
	# left column — faces right (native)
	{"pos": Vector2(250, 230), "box": 240.0, "a": 0.85},
	{"pos": Vector2(310, 540), "box": 290.0, "a": 0.93},
	{"pos": Vector2(240, 855), "box": 340.0, "a": 1.0},
	# right column — flipped to face left (inward)
	{"pos": Vector2(1670, 230), "box": 240.0, "a": 0.85, "flip": true},
	{"pos": Vector2(1610, 540), "box": 290.0, "a": 0.93, "flip": true},
	{"pos": Vector2(1680, 855), "box": 340.0, "a": 1.0,  "flip": true},
]
const COLUMN := 3          # slots per column
const SHIPPED_SIX := 6     # roster positions 1-6 are the original herd; 7+ are "new" (WK-241b)
const CAST_TRIES := 400

static var _cast: Array = []   # WK-241b: this boot's six skins, slot order (eval-readable via cast())

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_bg()
	var skins: Array = cast()
	for i in range(BOBBERS.size()):
		var b: Dictionary = (BOBBERS[i] as Dictionary).duplicate()
		b["skin"] = skins[i % skins.size()]
		_build_bobber(b)

## WK-241b: this boot's title cast (six skins, slots 0-2 left column / 3-5 right). Picked once per process.
static func cast() -> Array:
	if _cast.is_empty():
		_cast = _pick_cast()
	return _cast

static func _pick_cast() -> Array:
	var roster: Array = PlayerIdentity.roster_skins()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var n: int = mini(BOBBERS.size(), roster.size())
	var best: Array = []
	var best_score := -INF
	for _t in range(CAST_TRIES):
		var news: Array = roster.slice(SHIPPED_SIX)
		var olds: Array = roster.slice(0, SHIPPED_SIX)
		_shuffle(news, rng)
		_shuffle(olds, rng)
		var k: int = mini(news.size(), Tuning.herd_title_min_new)
		var pick: Array = news.slice(0, k)
		var rest: Array = news.slice(k) + olds
		_shuffle(rest, rng)
		pick.append_array(rest.slice(0, n - pick.size()))
		_shuffle(pick, rng)
		var score: float = _min_column_de(pick)
		if score >= Tuning.herd_title_column_de:
			return pick
		if score > best_score:
			best_score = score
			best = pick
	return best

## Smallest CIEDE2000 between two goats sharing a column (the title rule wants >= Tuning.herd_title_column_de).
static func _min_column_de(pick: Array) -> float:
	var m := INF
	for i in range(pick.size()):
		for j in range(i + 1, pick.size()):
			if (i < COLUMN) != (j < COLUMN):
				continue
			m = minf(m, PlayerIdentity.delta_e(PlayerIdentity.color_for_skin(str(pick[i])), PlayerIdentity.color_for_skin(str(pick[j]))))
	return m

static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = a[i]
		a[i] = a[j]
		a[j] = tmp

func _build_bg() -> void:
	var bg := TextureRect.new()
	bg.name = "BG"
	if ResourceLoader.exists(BG_PATH):
		bg.texture = load(BG_PATH)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	await get_tree().process_frame
	bg.pivot_offset = bg.size * 0.5
	bg.scale = Vector2(1.02, 1.02)
	var t := bg.create_tween().set_loops()
	t.tween_property(bg, "scale", Vector2(1.08, 1.08), 12.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(bg, "scale", Vector2(1.02, 1.02), 12.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _build_bobber(b: Dictionary) -> void:
	var skin: String = str(b["skin"])
	var path: String = SPRITE_DIR % PlayerIdentity.art_skin(skin)   # WK-241b: QA placeholders borrow an existing goat's art
	if not ResourceLoader.exists(path):
		return
	var box: float = float(b["box"])
	var tr := TextureRect.new()
	tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.custom_minimum_size = Vector2(box, box)
	tr.size = Vector2(box, box)
	tr.flip_h = bool(b.get("flip", false))
	var pos: Vector2 = b["pos"]
	tr.position = pos - Vector2(box, box) * 0.5
	tr.pivot_offset = Vector2(box, box) * 0.5
	var qc: Color = PlayerIdentity.qa_tint(skin)   # WK-241b: white for every real goat (QA placeholders tint their borrowed art)
	tr.modulate = Color(qc.r, qc.g, qc.b, float(b["a"]))
	add_child(tr)

	var rest_y := tr.position.y
	var rest_x := tr.position.x
	var bob := randf_range(1.6, 2.4)
	var amp := randf_range(11.0, 16.0)
	# vertical bob
	var ty := tr.create_tween().set_loops()
	ty.tween_property(tr, "position:y", rest_y - amp, bob * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ty.tween_property(tr, "position:y", rest_y + amp, bob * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# squash/stretch synced to the bob (tall at top, wide at bottom) — bounce identity on a still png
	var ts := tr.create_tween().set_loops()
	ts.tween_property(tr, "scale", Vector2(0.96, 1.06), bob * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ts.tween_property(tr, "scale", Vector2(1.06, 0.94), bob * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# slow horizontal drift
	var drift := randf_range(28.0, 46.0)
	var tx := tr.create_tween().set_loops()
	tx.tween_property(tr, "position:x", rest_x - drift, randf_range(4.5, 7.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tx.tween_property(tr, "position:x", rest_x + drift, randf_range(4.5, 7.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# gentle sway
	var tr2 := tr.create_tween().set_loops()
	tr2.tween_property(tr, "rotation", deg_to_rad(3.0), randf_range(2.4, 3.4)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tr2.tween_property(tr, "rotation", deg_to_rad(-3.0), randf_range(2.4, 3.4)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
