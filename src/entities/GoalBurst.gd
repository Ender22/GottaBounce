extends Node2D
## WK-247 GOAL BURST (owner 2026-11-22: "have the ball explode into cool particle effects when a goal is scored").
## Spawned by Ball._wk247_on_goal (EventBus.goal_scored, once per goal / Dropshot point at STAGE_END entry) on the ball's
## parent at the ball's position; the ball hides its sprite for the rest of the stage. Visual + audio only: it never touches
## the ball node, the goal latch, touch_log or round_stats.
## Layers (scenes/fx/GoalBurst.tscn, back to front; AD grade docs/audit/2026-11-22_wk247_ad_grade.md fix 1): additive flash
## glow -> cream puff -> shockwave ring (ko_blast_ring) -> chunks of the ball's own sprite (2 x 2 cuts) -> team-colour glossy
## stars (ko_blast_star) -> additive white flash ring -> hot cartoon BOOM core (ko_blast_core, on top of the chunks and stars
## so they burst out from behind it) -> gold / white sparkles (additive, they linger).
## All feel numbers: Tuning WK-247 block. Main burst ~1 s, sparkles to ~1.5 s, node frees at Tuning.wk247_life_s.  # WK-247

const BALL_TEX: Texture2D = preload("res://assets/objects/ball.png")
const BALL_TEX_DIAM := 665.0            # = Ball.BALL_TEX_DIAM (circle body in image px)
const BEACH_TEX: Texture2D = preload("res://assets/objects/ball_beach.png")
const BEACH_TEX_DIAM := 705.0           # = Ball.BEACH_TEX_DIAM
const GOLD := Color(1.0, 0.80, 0.24)
const CREAM := Color(1.0, 0.96, 0.86)
const POP_SFX := "res://assets/sfx/balloon_pop.mp3"     # the ball popping (the "bounce" key's 2nd file)
const BOOM_SFX := "res://assets/sfx/explosion_01.mp3"    # a low boom (the "explode" key's file)

@onready var _glow: Sprite2D = $Glow
@onready var _puff: CPUParticles2D = $Puff
@onready var _ring: Sprite2D = $Ring
@onready var _flash_ring: Sprite2D = $FlashRing
@onready var _core: Sprite2D = $Core
@onready var _shards: CPUParticles2D = $Shards
@onready var _stars: CPUParticles2D = $Stars
@onready var _sparks: CPUParticles2D = $Sparks

var team: int = -1                      # QA: the awarded team this burst was coloured for
var fired_msec: int = -1                # QA: wall clock of fire()

## `at` = the ball's world position, `team_col` = the scoring (awarded) team's colour, `ball_r` = the ball's radius,
## `beach` = the Dropshot beach ball (its own sprite for the chunks).
func fire(at: Vector2, team_idx: int, team_col: Color, ball_r: float, beach: bool) -> void:
	team = team_idx
	fired_msec = Time.get_ticks_msec()
	global_position = _keep_in_view(at)
	z_as_relative = false
	z_index = Tuning.wk247_z
	_fire_glow(team_col)
	_fire_core(team_col)
	# AD fix 2: the cloud ring starts wider and stays opaque while it expands, then goes in the last 40 % (no outlined ghost)
	_fire_ring(_ring, Tuning.wk247_ring_px, Tuning.wk247_ring_s, team_col.lerp(Color.WHITE, Tuning.wk247_ring_white),
		Tuning.wk247_ring_start, 0.6, 0.4)
	_fire_ring(_flash_ring, Tuning.wk247_flash_ring_px, Tuning.wk247_flash_s, Color(1.0, 1.0, 1.0, 0.9), 0.25, 0.3, 0.7)
	_fire_shards(team_col, ball_r, beach)
	_fire_stars(team_col)
	_fire_sparks()
	_fire_puff()
	_kick_camera()
	_play_sfx()
	var life := create_tween()
	life.tween_interval(maxf(0.5, Tuning.wk247_life_s))
	life.tween_callback(queue_free)

## The burst centre stays Tuning.wk247_view_margin_px (1080p screen px) inside the visible view (canvas transform = the
## camera), so a Dropshot point (latched under the floor, near the screen bottom) bursts out of the floor, not off-screen.
func _keep_in_view(at: Vector2) -> Vector2:
	var vp := get_viewport()
	if vp == null:
		return at
	var ct: Transform2D = vp.get_canvas_transform()
	var vr: Rect2 = vp.get_visible_rect()
	var k: float = maxf(ct.get_scale().x, 0.001)
	var m: float = Tuning.wk247_view_margin_px * (vr.size.y / 1080.0) / k
	var r: Rect2 = ct.affine_inverse() * vr
	var p := at
	var mx: float = Tuning.wk247_view_margin_x_px * (vr.size.y / 1080.0) / k   # owner bug: sideways pull moved right-net bursts off the net
	if r.size.x > mx * 2.0:
		p.x = clampf(p.x, r.position.x + mx, r.end.x - mx)
	if r.size.y > m * 2.0:
		p.y = clampf(p.y, r.position.y + m, r.end.y - m)
	return p

# ------------------------------------------------------------------ sprite layers

func _tex_base(sp: Sprite2D, wpx: float) -> float:
	return wpx / maxf(float(maxi(sp.texture.get_width(), sp.texture.get_height())), 1.0)

func _fire_glow(col: Color) -> void:
	var base: float = _tex_base(_glow, Tuning.wk247_glow_px)
	var c: Color = col.lerp(Color.WHITE, 0.45)
	_glow.modulate = Color(c.r, c.g, c.b, 1.0)
	_glow.scale = Vector2.ONE * base * 0.5
	var t: float = maxf(Tuning.wk247_flash_s, 0.05)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_glow, "scale", Vector2.ONE * base, t * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_glow, "modulate:a", 0.0, t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _fire_core(col: Color) -> void:
	var base: float = _tex_base(_core, Tuning.wk247_core_px)
	_core.self_modulate = col.lerp(Tuning.wk247_core_hot, Tuning.wk247_core_white)   # AD fix 3: hot white, not beige
	_core.rotation = randf_range(-0.35, 0.35)
	_core.scale = Vector2.ONE * base * 0.35
	var t: float = maxf(Tuning.wk247_core_s, 0.25)
	# AD fix 3: pop 0.07, settle 0.08, hold, then pop OUT (scale -> 0, TRANS_BACK in) over the last 0.10 s; alpha stays 1
	# until the final 0.05 s (no translucent outlined starburst)
	var tw := create_tween()
	tw.tween_property(_core, "scale", Vector2.ONE * base * 1.15, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_core, "scale", Vector2.ONE * base, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(maxf(0.0, t - 0.25))
	tw.tween_property(_core, "scale", Vector2.ZERO, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	var fa := create_tween()
	fa.tween_interval(t - 0.05)
	fa.tween_property(_core, "modulate:a", 0.0, 0.05)

## `start` = first scale (x base); alpha holds 1 for `fade_delay` x life, then fades over `fade_len` x life.
func _fire_ring(sp: Sprite2D, wpx: float, life: float, col: Color, start: float, fade_delay: float, fade_len: float) -> void:
	var base: float = _tex_base(sp, wpx)
	sp.self_modulate = col
	sp.rotation = randf_range(0.0, TAU)
	sp.scale = Vector2.ONE * base * start
	var t: float = maxf(life, 0.1)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(sp, "scale", Vector2.ONE * base, t).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(sp, "modulate:a", 0.0, t * fade_len).set_delay(t * fade_delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

# ------------------------------------------------------------------ particle layers

## Chunks of the ball's own sprite: the CanvasItemMaterial cuts the texture into 2 x 2 frames (shell quarters, each with
## its rim); each chunk shows one
## (anim_offset random, anim_speed 0). wk247_shard_team_share of them are tinted the scoring team's colour.
func _fire_shards(col: Color, ball_r: float, beach: bool) -> void:
	var tex: Texture2D = BEACH_TEX if beach else BALL_TEX
	var diam: float = BEACH_TEX_DIAM if beach else BALL_TEX_DIAM
	var ball_scale: float = (2.0 * ball_r) / diam
	_shards.texture = tex
	_shards.amount = maxi(1, Tuning.wk247_shard_count)
	_shards.lifetime = maxf(0.2, Tuning.wk247_shard_life)
	_shards.initial_velocity_min = Tuning.wk247_shard_speed.x
	_shards.initial_velocity_max = Tuning.wk247_shard_speed.y
	_shards.gravity = Vector2(0.0, Tuning.wk247_shard_gravity)
	_shards.damping_min = Tuning.wk247_shard_damping.x
	_shards.damping_max = Tuning.wk247_shard_damping.y
	_shards.scale_amount_min = ball_scale * Tuning.wk247_shard_scale.x
	_shards.scale_amount_max = ball_scale * Tuning.wk247_shard_scale.y
	_shards.angular_velocity_min = -Tuning.wk247_shard_spin
	_shards.angular_velocity_max = Tuning.wk247_shard_spin
	_shards.emission_sphere_radius = ball_r * 0.5
	var share: float = clampf(Tuning.wk247_shard_team_share, 0.0, 1.0)
	_shards.color_initial_ramp = _palette([[Color.WHITE, 1.0 - share], [col, share * 0.65],
		[col.lerp(Color.WHITE, 0.35), share * 0.35]])
	_emit(_shards)

func _fire_stars(col: Color) -> void:
	var w: float = float(maxi(1, _stars.texture.get_width()))
	_stars.amount = maxi(1, Tuning.wk247_star_count)
	_stars.lifetime = maxf(0.2, Tuning.wk247_star_life)
	_stars.initial_velocity_min = Tuning.wk247_star_speed.x
	_stars.initial_velocity_max = Tuning.wk247_star_speed.y
	_stars.gravity = Vector2(0.0, Tuning.wk247_star_gravity)
	_stars.scale_amount_min = Tuning.wk247_star_px.x / w
	_stars.scale_amount_max = Tuning.wk247_star_px.y / w
	_stars.color_initial_ramp = _palette([[col, 0.7], [col.lerp(Color.WHITE, 0.3), 0.3]])
	_emit(_stars)

func _fire_sparks() -> void:
	var w: float = float(maxi(1, _sparks.texture.get_width()))
	_sparks.amount = maxi(1, Tuning.wk247_spark_count)
	_sparks.lifetime = maxf(0.2, Tuning.wk247_spark_life)
	_sparks.initial_velocity_min = Tuning.wk247_spark_speed.x
	_sparks.initial_velocity_max = Tuning.wk247_spark_speed.y
	_sparks.gravity = Vector2(0.0, Tuning.wk247_spark_gravity)
	_sparks.scale_amount_min = Tuning.wk247_spark_px.x / w
	_sparks.scale_amount_max = Tuning.wk247_spark_px.y / w
	_sparks.color_initial_ramp = _palette([[GOLD, 0.55], [Color.WHITE, 0.3], [GOLD.lerp(Color.WHITE, 0.5), 0.15]])
	_emit(_sparks)

func _fire_puff() -> void:
	_puff.amount = maxi(1, Tuning.wk247_puff_count)
	_puff.lifetime = maxf(0.2, Tuning.wk247_puff_life)
	_puff.scale_amount_min = Tuning.wk247_puff_scale.x
	_puff.scale_amount_max = Tuning.wk247_puff_scale.y
	_emit(_puff)

func _emit(p: CPUParticles2D) -> void:
	p.one_shot = true
	p.emitting = true
	p.restart()

## Per-particle colour picked from weighted stops (a constant-step initial ramp, so no muddy in-between blends).
## `stops` = [[Color, weight], ...].
func _palette(stops: Array) -> Gradient:
	var total: float = 0.0
	for s in stops:
		total += maxf(0.0, float(s[1]))
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	var acc: float = 0.0
	for s in stops:
		var wgt: float = maxf(0.0, float(s[1]))
		if wgt <= 0.0:
			continue
		offs.append(acc / maxf(total, 0.001))
		cols.append(s[0] as Color)
		acc += wgt
	if offs.is_empty():
		offs.append(0.0)
		cols.append(Color.WHITE)
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = offs
	g.colors = cols
	return g

# ------------------------------------------------------------------ camera + audio

func _kick_camera() -> void:
	var amt: float = Tuning.wk247_shake * Settings.shake_mult()
	if amt <= 0.0:
		return
	var vp := get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	if cam != null and cam.has_method("add_trauma"):
		cam.call("add_trauma", amt)

func _play_sfx() -> void:
	# own keys (by path) so the bounce / explode QA counters never see the goal burst; NORMAL tier: never cuts the
	# protected goal stinger / crowd
	AudioManager.play_sfx("wk247_pop", {"path": POP_SFX, "volume_db": Tuning.wk247_pop_db, "pitch": 0.9, "pitch_var": 0.05})
	AudioManager.play_sfx("wk247_boom", {"path": BOOM_SFX, "volume_db": Tuning.wk247_boom_db, "pitch": Tuning.wk247_boom_pitch,
		"pitch_var": 0.04})
