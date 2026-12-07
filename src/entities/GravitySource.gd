class_name GravitySource
extends Node2D
## RADIAL GRAVITY WELL (owner 2026-07-18: "start off orbiting a black hole… orbiting 2 moons") —
## fills the P8 gravity_source seam that GravityField/BounceResolver/Player were built against:
## inside `radius`, local gravity points at this node's center with CONSTANT magnitude `g`
## (readable orbits, never 1/r^2 chaos); outside, GravityField falls back to global down.
## Player body orientation (_down_angle), bounce math (BounceResolver takes the local g), the Ball
## and StormBall all query the field already — this node just registers itself.
##
## Optional parts, all data-driven:
##  - body_r > 0    : a ROUND planetoid bounce surface (StaticBody2D + circle collider) with the
##                    given `tier`. Carries meta "round" so the player's contact code keeps the TRUE
##                    radial normal instead of axis-snapping (axis-snap is for rect platforms).
##  - lethal_core_r : an instakill core (black hole event horizon) via the EXISTING Hazard path —
##                    the same kill pipeline as spikes/crusher (fence: no new death rules).
##  - visual        : "black_hole" (dark core + rotating accretion rings — hazard-family
##                    self-render, like Bomb/Crusher) | "moon" (cratered planetoid; ART-DEBT: a
##                    bespoke moon sprite is queued — assets/objects/moon.png is picked up
##                    automatically when it lands) | "none".
##
## {"type":"gravity_source","x","y","radius":1400,"g":1300,"body_r":0,"tier":"trampoline",
##  "lethal_core_r":0,"visual":"none"} — x,y = CENTER.

const LAYER_SURFACES := 1 << 2
const LAYER_HAZARDS := 1 << 3
const MOON_TEX_PATH := "res://assets/objects/moon.png"           # bespoke sprite (art pass 2026-07-18)
const BH_TEX_PATH := "res://assets/objects/black_hole.png"       # bespoke swirl sprite (same pass)
# WK-275 (brief docs/briefs/wk275_bhb_core_art_2026-12-07.md): a SOLID black-hole core is drawn as a black-hole
# TRAMPOLINE - the swirl inside a per-tier rim on the collider edge. Rim art is per tier (rim colour = the tier
# contract); a tier with no file keeps the pre-WK-275 draw (no tinted fallback: that would be a tier lie).
# All five paths are listed so ArenaRenderer's WK-101 prewarm picks up whichever exist.
const CORE_RIM_TEX_PATHS := {
	"trampoline": "res://assets/objects/core_rim_trampoline.png",
	"bumper": "res://assets/objects/core_rim_bumper.png",
	"marshmallow": "res://assets/objects/core_rim_marshmallow.png",
	"bubblegum": "res://assets/objects/core_rim_bubblegum.png",
	"spring": "res://assets/objects/core_rim_spring.png",
}
const HAZE_TEX_PATH := "res://assets/particles/glow_01.png"        # WK-275 outer haze
const SPARKLE_TEX_PATH := "res://assets/fx/star_sparkle.png"       # WK-275 infall sparkles

var radius: float = 1400.0
var g: float = 1300.0
var body_r: float = 0.0
var tier := "trampoline"
var lethal_core_r: float = 0.0
var visual := "none"

var _t := 0.0
var _moon_tex: Texture2D = null
var _bh_tex: Texture2D = null
# WK-275 rimmed solid core (presentation only)
var _rim_tex: Texture2D = null       # non-null = this core uses the rimmed look
var _haze_tex: Texture2D = null
var _sparkle_tex: Texture2D = null
var _pulse_age := INF                # s since the last rim pulse (INF = at rest)
var _last_pulse_ms := -100000

func setup_from_json(o: Dictionary) -> void:
	position = Vector2(float(o.get("x", 0.0)), float(o.get("y", 0.0)))
	radius = maxf(100.0, float(o.get("radius", 1400.0)))
	g = float(o.get("g", 1300.0))
	body_r = float(o.get("body_r", 0.0))
	tier = str(o.get("tier", "trampoline"))
	lethal_core_r = float(o.get("lethal_core_r", 0.0))
	visual = str(o.get("visual", "none"))

# --- the GravityField contract (queried every physics frame) ---
func contains(pos: Vector2) -> bool:
	return pos.distance_squared_to(global_position) <= radius * radius

func gravity_at(pos: Vector2) -> Vector2:
	var d := global_position - pos
	if d.length_squared() < 1.0:
		return Vector2.ZERO   # exactly at the center: no defined "down"
	return d.normalized() * g

func _ready() -> void:
	GravityField.register(self)
	# WK-97 (owner 2026-11-14: "all the player sprites were behind the black hole"): z 18 drew OVER the
	# players (z 0) and most props. The well is scenery — it sits just above the painted backdrop/void
	# (-100..-5) and under platforms (-1+), players (0), props/hazards (5..45) and Juice FX (10+).
	z_index = -2
	if ResourceLoader.exists(MOON_TEX_PATH):
		_moon_tex = load(MOON_TEX_PATH)
	if ResourceLoader.exists(BH_TEX_PATH):
		_bh_tex = load(BH_TEX_PATH)
	if body_r > 0.0:
		var body := StaticBody2D.new()
		body.collision_layer = LAYER_SURFACES
		body.collision_mask = 0
		if tier == "bumper":
			body.set_meta("bumper", true)
		else:
			body.set_meta("bounce_tier_height", Tuning.bounce_height_for(StringName(tier)))
		body.set_meta("round", true)   # keep the true radial contact normal (no axis-snap)
		var cs := CollisionShape2D.new()
		var c := CircleShape2D.new()
		c.radius = body_r
		cs.shape = c
		body.add_child(cs)
		add_child(body)
		# WK-275: solid black-hole core -> rimmed look when this tier's rim art exists. The meta only routes the
		# ArenaRenderer bounce FX (rim pulse + the island ring flash); the body's physics is untouched.
		if visual == "black_hole":
			var rim_path: String = str(CORE_RIM_TEX_PATHS.get(tier, "res://assets/objects/core_rim_%s.png" % tier))
			if ResourceLoader.exists(rim_path):
				_rim_tex = load(rim_path)
				if ResourceLoader.exists(HAZE_TEX_PATH):
					_haze_tex = load(HAZE_TEX_PATH)
				if ResourceLoader.exists(SPARKLE_TEX_PATH):
					_sparkle_tex = load(SPARKLE_TEX_PATH)
				body.set_meta("core_fx", self)
	if lethal_core_r > 0.0:
		var core := Hazard.new()   # existing instakill path (same as spikes) — no new death rules
		core.collision_layer = LAYER_HAZARDS
		core.set_meta("hazard", true)
		var hcs := CollisionShape2D.new()
		var hc := CircleShape2D.new()
		hc.radius = lethal_core_r
		hcs.shape = hc
		core.add_child(hcs)
		add_child(core)

func _exit_tree() -> void:
	GravityField.unregister(self)

func _physics_process(delta: float) -> void:
	_t += delta
	_pulse_age += delta
	if visual != "none":
		queue_redraw()

# ------------------------------------------------------------------ display
func _draw() -> void:
	match visual:
		"black_hole":
			_draw_black_hole()
		"moon":
			_draw_moon()

## WK-275: called by ArenaRenderer._on_surface_bounced for a goat bounce on this core's body (meta "core_fx").
## Starts the rim pulse; returns true when the caller should fire the island ring flash (false = throttled or
## not a rimmed core). Throttled like the islands so resting contact never flickers.
func on_core_bounce() -> bool:
	if _rim_tex == null:
		return false
	var now := Time.get_ticks_msec()
	if now - _last_pulse_ms < Tuning.wk275_pulse_throttle_ms:
		return false
	_last_pulse_ms = now
	_pulse_age = 0.0
	return true

## WK-275 rim pulse: uniform scale lo -> hi over pulse_in_s, hi -> 1.0 over pulse_out_s (standard mat pulse timing).
func _rim_pulse_scale() -> float:
	var a := _pulse_age
	if a < Tuning.wk275_pulse_in_s:
		return lerpf(Tuning.wk275_pulse_lo, Tuning.wk275_pulse_hi, a / Tuning.wk275_pulse_in_s)
	a -= Tuning.wk275_pulse_in_s
	if a < Tuning.wk275_pulse_out_s:
		return lerpf(Tuning.wk275_pulse_hi, 1.0, a / Tuning.wk275_pulse_out_s)
	return 1.0

## Black-hole self-render. Two looks:
##  - SOLID core with rim art (WK-275): a black-hole TRAMPOLINE - the swirl is the canvas INSIDE a tier rim
##    that sits on the collider edge; outside the rim only soft haze + infalling sparkles (nothing opaque),
##    so a goat resting on the core reads as standing ON the ring, never inside the hole.
##  - LETHAL core (or a solid core whose tier has no rim art): the hazard-family draw (Bomb/Crusher
##    precedent) - the event horizon must read as LETHAL: dark core, the big swirl around it, and a
##    faint field ring showing the gravity extent (telegraphy: you can SEE where the pull begins).
func _draw_black_hole() -> void:
	var core_r := maxf(lethal_core_r, 60.0)
	# faint field-extent ring (the "you are now orbiting" line)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, Color(0.62, 0.45, 1.0, 0.10), 8.0, true)
	if body_r > 0.0:
		core_r = body_r   # the visual core matches the actual event-horizon collider
	if body_r > 0.0 and _rim_tex != null:
		_draw_rimmed_core()
		return
	# bespoke swirl sprite (owner: no code-drawn planets) — slow pinwheel spin. LETHAL path only (and the
	# no-rim-art fallback): the sprite's dark core sits on the collider circle, the painted swirl extends beyond it.
	if _bh_tex != null:
		var d := core_r * 4.4
		draw_set_transform(Vector2.ZERO, _t * 0.5, Vector2.ONE)
		draw_texture_rect(_bh_tex, Rect2(Vector2(-d * 0.5, -d * 0.5), Vector2(d, d)), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var spx := Vector2.from_angle(_t * 2.3) * core_r * (1.9 - 0.5 * fmod(_t * 0.7, 1.0))
		draw_circle(spx, 6.0, Color(1.0, 0.9, 0.6, 0.8))
		return
	# outer glow
	for i in range(4):
		var k := 1.0 - float(i) / 4.0
		draw_circle(Vector2.ZERO, core_r * (2.2 - 0.3 * i), Color(0.35, 0.15, 0.6, 0.10 + 0.05 * k))
	# rotating accretion arcs (two counter-rotating hot rings)
	var a1 := _t * 1.7
	var a2 := -_t * 1.1
	draw_arc(Vector2.ZERO, core_r * 1.55, a1, a1 + TAU * 0.62, 48, Color(0.85, 0.55, 1.0, 0.85), 10.0, true)
	draw_arc(Vector2.ZERO, core_r * 1.25, a2, a2 + TAU * 0.5, 40, Color(1.0, 0.75, 0.35, 0.9), 8.0, true)
	# the hole: chocolate rim (touchable = outlined, and this one touches YOU) + true-black core
	draw_circle(Vector2.ZERO, core_r * 1.08, Color(0.231373, 0.141176, 0.105882, 1.0))
	draw_circle(Vector2.ZERO, core_r, Color(0.02, 0.01, 0.05, 1.0))
	# infalling sparkle (juice)
	var sp := Vector2.from_angle(_t * 2.3) * core_r * (1.9 - 0.5 * fmod(_t * 0.7, 1.0))
	draw_circle(sp, 6.0, Color(1.0, 0.9, 0.6, 0.8))

## WK-275 solid core, back to front (brief §3; every size a multiple of body_r, constants in Tuning wk275_*):
## haze -> underlay disc -> spinning swirl (aspect-correct, ends inside the rim) -> STATIC rim (lit top-left,
## never rotated; only the bounce pulse scales it) -> infall sparkles that vanish at the rim.
func _draw_rimmed_core() -> void:
	# 1. outer haze: soft light, never a surface
	if _haze_tex != null:
		var hd := body_r * Tuning.wk275_haze_d_mult
		draw_texture_rect(_haze_tex, Rect2(Vector2(-hd * 0.5, -hd * 0.5), Vector2(hd, hd)), false, Tuning.wk275_haze_color)
	# 2. underlay: backing for the swirl's lumpy alpha edge (always hidden under swirl + rim)
	draw_circle(Vector2.ZERO, body_r * Tuning.wk275_underlay_r_mult, Tuning.wk275_underlay_color)
	# 3. the swirl = the trampoline canvas, aspect-correct, spinning
	if _bh_tex != null:
		var sw := body_r * Tuning.wk275_swirl_w_mult
		var sh := sw * float(_bh_tex.get_height()) / float(maxi(1, _bh_tex.get_width()))
		draw_set_transform(Vector2.ZERO, _t * Tuning.wk275_swirl_spin, Vector2.ONE)
		draw_texture_rect(_bh_tex, Rect2(Vector2(-sw * 0.5, -sh * 0.5), Vector2(sw, sh)), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 3b. inner lip shadow (AD grade Fix 1): a static violet-black gradient annulus, clear at r0 -> lip_alpha at r1,
	# so the trampoline bed dips under the frame and the gold swirl never runs straight into the yellow canvas band.
	_draw_lip_shadow()
	# 4. the rim: static (no rotation), uniform bounce pulse only
	var outer := body_r * Tuning.wk275_rim_outer_mult * _rim_pulse_scale()
	var half := outer / maxf(0.5, Tuning.wk275_rim_tex_outer_frac)
	draw_texture_rect(_rim_tex, Rect2(Vector2(-half, -half), Vector2(half * 2.0, half * 2.0)), false)
	# 5. infall sparkles: spiral in from r0 to r1, staggered evenly in time and angle, fading out at the rim
	if _sparkle_tex == null or Tuning.wk275_sparkle_count <= 0:
		return
	var n := Tuning.wk275_sparkle_count
	var trip := maxf(0.05, Tuning.wk275_sparkle_trip_s)
	var ss := body_r * Tuning.wk275_sparkle_size_mult
	for i in range(n):
		var u := _t / trip + float(i) / float(n)
		var ph := fmod(u, 1.0)
		var cycle := floorf(u)
		# each new trip starts a golden angle further round, so the three spawn points never settle into a pattern
		var ang := TAU * float(i) / float(n) + cycle * 2.39996 + ph * Tuning.wk275_sparkle_turns * TAU
		var r := lerpf(body_r * Tuning.wk275_sparkle_r0_mult, body_r * Tuning.wk275_sparkle_r1_mult, ph)
		var al := 1.0
		if ph < Tuning.wk275_sparkle_fade_in_frac:
			al = ph / maxf(0.001, Tuning.wk275_sparkle_fade_in_frac)
		elif ph > 1.0 - Tuning.wk275_sparkle_fade_out_frac:
			al = (1.0 - ph) / maxf(0.001, Tuning.wk275_sparkle_fade_out_frac)
		var c: Color = Tuning.wk275_sparkle_color
		c.a *= clampf(al, 0.0, 1.0)
		var p := Vector2.from_angle(ang) * r
		draw_texture_rect(_sparkle_tex, Rect2(p - Vector2(ss, ss) * 0.5, Vector2(ss, ss)), false, c)

## WK-275 Fix 1: gradient annulus r0..r1 (per-vertex alpha 0 -> lip_alpha), one quad per segment.
func _draw_lip_shadow() -> void:
	var r0 := body_r * Tuning.wk275_lip_r0_mult
	var r1 := body_r * Tuning.wk275_lip_r1_mult
	var segs := maxi(8, Tuning.wk275_lip_segments)
	var c_in: Color = Tuning.wk275_underlay_color
	c_in.a = 0.0
	var c_out: Color = Tuning.wk275_underlay_color
	c_out.a = Tuning.wk275_lip_alpha
	var cols := PackedColorArray([c_in, c_out, c_out, c_in])
	for i in range(segs):
		var u0 := Vector2.from_angle(TAU * float(i) / float(segs))
		var u1 := Vector2.from_angle(TAU * float(i + 1) / float(segs))
		draw_polygon(PackedVector2Array([u0 * r0, u0 * r1, u1 * r1, u1 * r0]), cols)

## Planetoid render: bespoke sprite when it lands; until then a glossy toy moon — pale body,
## chocolate outline, three craters, top-left shine (Glossy Toybox lighting).
func _draw_moon() -> void:
	if body_r <= 0.0:
		return
	# faint field-extent ring
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, Color(0.7, 0.85, 1.0, 0.10), 8.0, true)
	if _moon_tex != null:
		var d := body_r * 2.08
		draw_texture_rect(_moon_tex, Rect2(Vector2(-d * 0.5, -d * 0.5), Vector2(d, d)), false)
		return
	draw_circle(Vector2.ZERO, body_r + 7.0, Color(0.231373, 0.141176, 0.105882, 1.0))   # outline
	draw_circle(Vector2.ZERO, body_r, Color(0.82, 0.84, 0.90, 1.0))                     # body
	draw_circle(Vector2(-body_r * 0.35, -body_r * 0.4), body_r * 0.28, Color(1.0, 1.0, 1.0, 0.55))  # shine
	for cr in [[0.3, 0.25, 0.16], [-0.15, 0.45, 0.11], [0.5, -0.2, 0.09]]:
		var cp := Vector2(body_r * cr[0], body_r * cr[1])
		draw_circle(cp, body_r * cr[2], Color(0.62, 0.65, 0.74, 1.0))
		draw_arc(cp, body_r * cr[2], 0.0, TAU, 24, Color(0.5, 0.52, 0.62, 0.8), 3.0, true)
