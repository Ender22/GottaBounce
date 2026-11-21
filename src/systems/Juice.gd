class_name Juice
extends Node
## Presentation layer (INV-12): subscribes to events and adds shake / hitstop / rumble / flash.
## Owns no sim state. FEEL §5.
##
## v0 port note: particle textures + ring/flash sprites are not ported yet (art pipeline later) —
## bursts use textureless particles (scaled up to stay visible); texture-only effects are skipped
## via the ResourceLoader.exists guards. WK-44: shake follows Options SCREEN SHAKE, rumble Options RUMBLE + per-player pads.

var _camera: CameraController
var _in_hitstop := false
# WK-90 real-time hit-stop state (see _hitstop / _process)
var _hs_t0: float = 0.0          # _real_now() at the hit
var _hs_dur: float = 0.0
var _hs_recover: float = 0.0
var _hs_frozen: float = 1.0
var _last_real: float = 0.0
var _frame_real: float = 1.0 / 60.0   # last frame's unscaled step = the prediction for the next frame
# The engine's UNSCALED clock: a process-always, ignore-time-scale SceneTreeTimer read every frame (elapsed = span -
# time_left). It is the same clock the old hit-stop timers counted on — real time in play, the fixed step under
# Movie Maker (--fixed-fps recordings), still ticking while paused — but read continuously instead of on timeout.
const _CLOCK_SPAN := 1000000.0
var _clock: SceneTreeTimer = null
var _clock_base: float = 0.0
## WK-90 QA trace of the last hit-stop (strength, frozen_ts, dur, recover, t0_usec / end_usec wall clock) — gbplay eval.
var last_hitstop: Dictionary = {}

func _enter_tree() -> void:
	# the hit-stop curve must keep running while the tree is paused (the old real-time timers were process_always)
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _clock == null:   # (re)created on every tree entry: _exit_tree releases it
		_clock_base = _last_real
		_clock = get_tree().create_timer(_CLOCK_SPAN, true, false, true)

func _real_now() -> float:
	if _clock == null:
		return 0.0
	if _clock.time_left < 3600.0 and not _in_hitstop:   # ~11 days of uptime: roll over to a fresh timer
		_clock_base += _CLOCK_SPAN - _clock.time_left
		_clock = get_tree().create_timer(_CLOCK_SPAN, true, false, true)
	return _clock_base + (_CLOCK_SPAN - _clock.time_left)

func setup(cam: CameraController) -> void:
	_camera = cam
	EventBus.smashed.connect(_on_smashed)
	EventBus.bounced_juicy.connect(_on_bounced)
	EventBus.super_boosted.connect(_on_super)
	EventBus.exploded.connect(_on_exploded)
	EventBus.hazard_shoved.connect(_on_hazard_shoved)
	KillPipeline.killed.connect(_on_killed)
	EventBus.ball_struck.connect(_on_ball_struck)   # WK-105 sports strike juice
	EventBus.wall_refund_cue.connect(_on_wall_refund_cue)   # WK-175c blocked-wall dud puff
	EventBus.super_refused.connect(_on_super_refused)   # WK-232b refused-super dud puff + red engine-lamp blink

## WK-105 (SP-01): only the POWER SHOT (super-active / hitstun striker) gets a hit-stop beat (~60 ms at
## strength 0.45 via the shared _hitstop curve), a light camera kick and a rumble tap — normal touches
## stay fluid (the ball's own squash/flash/sparks carry them). WK-90: the curve is now real-time at any fps.
func _on_ball_struck(_ball, _player, _impact, is_power) -> void:
	if not bool(is_power):
		return
	_hitstop(0.45)
	_shake(0.3)
	_rumble(0.6, 0.5, 0.12, [_player])

func _on_exploded(center, radius) -> void:
	_shake(0.9)   # Heavy (FEEL §4.1)
	_rumble(1.0, 0.9, 0.18, _humans_near(center, float(radius) * Tuning.rumble_blast_reach))
	_hitstop(0.9)
	_shockwave(center, radius)

## Moving-hazard SHOVE (v1_moving_hazard §1.4.4): a chunky metallic impact puff + light shake,
## DISTINCT from a smash — no death burst, no hitstun jetstream. Reads as "I got bumped, not smashed."
func _on_hazard_shoved(player, dir, magnitude) -> void:
	if player == null or not is_instance_valid(player):
		return
	var t := clampf(magnitude / Tuning.soft_bump_max, 0.0, 1.0)
	_shake(lerpf(0.12, 0.34, t))            # softer than a smash's 0.55
	_rumble(0.25 * t, 0.5 * t, 0.10, [player])
	_shove_puff(player.global_position, dir, t)

## Metallic clang puff kicked along the shove direction (reuses the _dust_puff pattern, steel-tinted).
func _shove_puff(pos: Vector2, dir: Vector2, t: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.35
	p.spread = 42.0
	p.direction = dir.normalized() if dir.length() > 0.01 else Vector2.UP
	p.gravity = Vector2(0, 500)
	p.initial_velocity_min = 160.0
	p.initial_velocity_max = 160.0 + 420.0 * t
	p.scale_amount_min = 2.2
	p.scale_amount_max = 4.2
	if ResourceLoader.exists(SPARK_TEX):
		p.texture = load(SPARK_TEX)
		p.scale_amount_min = 0.2
		p.scale_amount_max = 0.4
	var grad := Gradient.new()
	grad.set_color(0, Color(0.95, 0.9, 0.7, 0.85))   # warm metallic spark
	grad.set_color(1, Color(0.6, 0.6, 0.66, 0.0))
	p.color_ramp = grad
	scene.add_child(p)
	scene.get_tree().create_timer(0.8).timeout.connect(p.queue_free)

func _on_smashed(attacker, victim, impulse) -> void:
	_shake(0.55)
	if victim != null and is_instance_valid(victim) and victim.has_method("flash"):
		victim.flash()
	_rumble(0.9, 0.8, 0.10, [victim])   # WK-44 (CC-3.6): the victim feels the hit; the attacker a lighter tap
	var am: float = Tuning.rumble_attacker_mult
	_rumble(0.9 * am, 0.8 * am, 0.10, [attacker] if attacker != victim else [])
	_hitstop(clampf(impulse.length() / Tuning.super_boost_impulse_full, 0.0, 1.0))
	# WK-24 (D-06): the impact burst wears the ATTACKER's identity colour. `attacker` here is already the
	# CREDITED one (Player emits smashed with attacker_for_credit: chain hits = the launcher).
	if victim != null and is_instance_valid(victim):
		var dir: Vector2 = impulse.normalized() if impulse.length() > 0.01 else Vector2.UP
		var z: float = _camera.zoom.x if (_camera != null and _camera.zoom.x > 0.001) else 1.0
		var back: float = Player.BODY_RADIUS + Tuning.hit_burst_offset * Tuning.hit_burst_screen_px / z
		_hit_burst(victim.global_position - dir * back, dir, _identity_color(attacker))

const KO_CORE_TEX := "res://assets/fx/ko_blast_core.png"
const FX_TINT_SHADER := "res://assets/shaders/fx_tint.gdshader"
var _fx_tint_mat: ShaderMaterial = null

## Identity colour of a fighter (WK-08 player_color via Player.identity_color), white when unknown.
func _identity_color(p) -> Color:
	if p != null and is_instance_valid(p) and p.has_method("identity_color"):
		var c: Color = p.identity_color()
		return c
	return Color.WHITE

## Shared gradient-map tint material (fx_tint.gdshader): colour = the sprite's self_modulate.
func _tint_material() -> ShaderMaterial:
	if _fx_tint_mat == null and ResourceLoader.exists(FX_TINT_SHADER):
		_fx_tint_mat = ShaderMaterial.new()
		_fx_tint_mat.shader = load(FX_TINT_SHADER)
	return _fx_tint_mat

## WK-24 impact burst: a chunky toybox starburst (the KO-blast core art, small) + a spray of sparks along
## the launch, both in the attacker's colour. Sized in SCREEN px (world = px / zoom) so it reads at every
## gameplay zoom. The starburst runs on the REAL clock (rendered QA: a hit-stop-held burst sat on top of
## the victim); the sparks stay on scaled time so the freeze still holds a spray.
func _hit_burst(pos: Vector2, dir: Vector2, col: Color) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var z: float = _camera.zoom.x if (_camera != null and _camera.zoom.x > 0.001) else 1.0
	# sparks: attacker-coloured, sprayed along the impulse (normal blend keeps the hue honest)
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.z_index = 10
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = maxi(1, Tuning.hit_burst_sparks)
	p.lifetime = 0.35
	p.direction = dir
	p.spread = 55.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = Tuning.hit_burst_spark_speed * 0.4
	p.initial_velocity_max = Tuning.hit_burst_spark_speed
	p.damping_min = 900.0
	p.damping_max = 1600.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	if ResourceLoader.exists(SPARK_TEX):
		p.texture = load(SPARK_TEX)
		p.scale_amount_min = 0.35
		p.scale_amount_max = 0.7
	var bright: Color = col.lerp(Color.WHITE, 0.25)
	var grad := Gradient.new()
	grad.set_color(0, Color(bright.r, bright.g, bright.b, 1.0))
	grad.set_color(1, Color(col.r, col.g, col.b, 0.0))
	p.color_ramp = grad
	scene.add_child(p)
	scene.get_tree().create_timer(0.9).timeout.connect(p.queue_free)
	# starburst (tinted greyscale art)
	if not ResourceLoader.exists(KO_CORE_TEX):
		return
	var tex: Texture2D = load(KO_CORE_TEX)
	var s := Sprite2D.new()
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.material = _tint_material()
	s.self_modulate = col
	s.global_position = pos
	s.rotation = randf_range(-0.35, 0.35)
	s.z_index = 11
	var k: float = Tuning.hit_burst_screen_px / maxf(1.0, float(tex.get_width())) / z
	s.scale = Vector2.ONE * k * 0.5
	scene.add_child(s)
	var t: float = maxf(0.05, Tuning.hit_burst_time)
	var tw := s.create_tween().set_ignore_time_scale(true)
	tw.tween_property(s, "scale", Vector2.ONE * k * 1.1, t * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "scale", Vector2.ONE * k * 0.9, t * 0.7)
	tw.parallel().tween_property(s, "modulate:a", 0.0, t * 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(s.queue_free)

## Bounce juice: shake + (on big launches) a light rumble + a small dust puff at the contact point,
## all scaled by how hard you launched off the surface.
func _on_bounced(body, launch_speed, contact_point) -> void:
	var t := clampf(launch_speed / 1240.0, 0.0, 1.0)   # 1240 ~= spring-tier launch
	_shake(lerpf(0.08, 0.3, t))
	# WK-166: was t > 0.25 (310 px/s) - an idle goat's floor bounce (758-929 px/s) buzzed its pad ~once a second
	# (395 bounce pulses vs 16 smash pulses for one pad, WK-160 audit), numbing the smash / super pulses. Only
	# spring-tier launches rumble now; smash / super / blast rumble are untouched.
	if float(launch_speed) >= Tuning.wk166_bounce_rumble_min_speed:
		_rumble(0.3 * t, 0.5 * t, 0.08, [body])
	_dust_puff(contact_point, t)

## Cheap one-shot grey-white dust kick at a bounce contact (reuses the _death_burst pattern).
func _dust_puff(pos: Vector2, t: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 10
	p.lifetime = 0.4
	p.spread = 70.0
	p.direction = Vector2.UP            # kick up/outward away from the ground
	p.gravity = Vector2(0, 600)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 90.0 + 260.0 * t
	p.scale_amount_min = 2.0            # textureless in v0: scaled up from sprite-based 0.18/0.34
	p.scale_amount_max = 3.6
	if ResourceLoader.exists(SPARK_TEX):
		p.texture = load(SPARK_TEX)
		p.scale_amount_min = 0.18
		p.scale_amount_max = 0.34
	var grad := Gradient.new()
	grad.set_color(0, Color(0.92, 0.92, 0.95, 0.7))
	grad.set_color(1, Color(0.75, 0.76, 0.8, 0.0))
	p.color_ramp = grad
	scene.add_child(p)
	scene.get_tree().create_timer(0.8).timeout.connect(p.queue_free)

## WK-175c (CD6 WK-175 FIX 1). PAID wall contact: a short fire burst out of the goat's jetpack nozzle (the flare; Player also
## swells + over-brightens its live flame and lights a nozzle glow). BLOCKED: the jetpack COUGHS a light-grey smoke sputter out
## of the nozzle (the mirror of the paid flare, where the player is looking) + a small charcoal soft-smoke dud puff at the contact
## that squirts out along the wall and sags under gravity (a fizzle) - darker, bigger and slower than the white bounce sparks.
func _on_wall_refund_cue(player, paid, _amount, contact_point, normal) -> void:   # WK-175c
	if not Tuning.wk175c_cues_on:
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	if bool(paid):
		if player != null and is_instance_valid(player):
			_wk175c_flare_burst(scene, player, _wk175c_zoom_k())
		return
	var zk: float = _wk175c_zoom_k()   # WK-175e: sizes tuned for brawl zoom, smaller in tight shots
	if player != null and is_instance_valid(player):
		_wk175c_sputter(scene, player, zk)
	var n: Vector2 = normal if normal is Vector2 else Vector2.UP
	# WK-175e two-tone: half the blobs dark, half pale (one mid grey vanished into Pinball Pit's sepia sky), drawn ABOVE the goat
	var half: int = maxi(1, int(Tuning.wk175c_puff_amount * 0.5))
	for c0 in [Tuning.wk175c_puff_dark, Tuning.wk175c_puff_pale]:
		_wk175c_puff(scene, contact_point + n * 6.0, n, c0, half, zk)

## WK-175c/e: one tone of the blocked-wall dud puff (soft smoke squirting off the wall in a half-disk, sagging: a fizzle).
func _wk175c_puff(scene: Node, pos: Vector2, n: Vector2, c0: Color, amount: int, zk: float) -> void:   # WK-175c
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.z_index = 12   # WK-175e: ABOVE the goats (the CD lost it under the squash)
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.lifetime = Tuning.wk175c_puff_s
	p.spread = 90.0   # a half-disk off the wall: blobs squirt out along the face, above and below the goat
	p.direction = n
	p.gravity = Vector2(0, 300)
	p.initial_velocity_min = Tuning.wk175c_puff_speed * 0.5
	p.initial_velocity_max = Tuning.wk175c_puff_speed
	p.damping_min = 80.0
	p.damping_max = 160.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 4.6
	if ResourceLoader.exists(GLOW_TEX_175C):
		p.texture = load(GLOW_TEX_175C)
		p.scale_amount_min = Tuning.wk175c_puff_scale * zk * 0.7
		p.scale_amount_max = Tuning.wk175c_puff_scale * zk
	var grad := Gradient.new()   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])   # WK-235
	grad.colors = PackedColorArray([c0, Color(c0.r, c0.g, c0.b, c0.a * 0.8), Color(c0.r, c0.g, c0.b, 0.0)])   # WK-235
	p.color_ramp = grad
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.6))
	grow.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = grow
	scene.add_child(p)
	scene.get_tree().create_timer(Tuning.wk175c_puff_s + 0.4).timeout.connect(p.queue_free)

## WK-175e: wall-cue VFX size factor at the live camera zoom (1 at brawl zoom, smaller in tight shots).
func _wk175c_zoom_k() -> float:   # WK-175c
	var cam := get_viewport().get_camera_2d()
	return Tuning.wk175c_zoom_k(cam.zoom.x if cam != null else Tuning.wk175c_zoom_ref)

const GLOW_TEX_175C := "res://assets/fx/puff_soft.png"   # WK-175c soft smoke blob (the tok puff + sputter; GhostGoat SOFT_TEX)

## WK-175c: the blocked-wall jetpack cough - a few light-grey smoke blobs out of the nozzle (opposite the aim) that drift up.
func _wk175c_sputter(scene: Node, player, zk: float = 1.0) -> void:   # WK-175c
	var aim := Vector2.UP
	if player.has_method("get_aim"):
		aim = player.get_aim()
	if aim.length() < 0.1:
		aim = Vector2.UP
	var back: Vector2 = -aim.normalized()
	var p := CPUParticles2D.new()
	p.global_position = (player as Node2D).global_position + back * 46.0
	p.z_index = 9
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.8
	p.amount = maxi(1, Tuning.wk175c_sputter_amount)
	p.lifetime = Tuning.wk175c_puff_s
	p.spread = 35.0
	p.direction = back
	p.gravity = Vector2(0, -120)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 160.0
	p.damping_min = 120.0
	p.damping_max = 220.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 4.6
	if ResourceLoader.exists(GLOW_TEX_175C):
		p.texture = load(GLOW_TEX_175C)
		p.scale_amount_min = Tuning.wk175c_sputter_scale * zk * 0.6
		p.scale_amount_max = Tuning.wk175c_sputter_scale * zk
	var c0: Color = Tuning.wk175c_sputter_color
	var grad := Gradient.new()   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])   # WK-235
	grad.colors = PackedColorArray([c0, Color(c0.r * 0.9, c0.g * 0.9, c0.b * 0.9, c0.a * 0.6),   # WK-235
		Color(c0.r * 0.8, c0.g * 0.8, c0.b * 0.8, 0.0)])   # WK-235
	p.color_ramp = grad
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.5))
	grow.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = grow
	scene.add_child(p)
	scene.get_tree().create_timer(Tuning.wk175c_puff_s + 0.4).timeout.connect(p.queue_free)

## WK-232b (spec docs/specs/wk232b_refused_super_cue_2026-11-21.md §3 + art-director fixes docs/audit/2026-11-21_wk232b_wk233_art.md §1):
## a refused super press CHOKES the jetpack. (1) A lumpy dark DUD PUFF out of the flame's nozzle (Tuning.wk232b_nozzle_px opposite the
## live thrust direction), drawn BEHIND the body: a child of the goat at index 0, z 0, particles in world space (local_coords false) so
## they hang and droop (wk232b_ring_gravity) where the engine choked; no ignition spark (nothing lit). (2) A double red engine-lamp
## blink ON the nozzle (additive, z 9, over the body; wk232b_glow_blinks pulses over wk232b_glow_s): the rhythm separates it from red team
## colour. The nope-shake is Player-side. Sized by the WK-175e zoom factor. Nodes WK232bPuff / WK232bGlow (QA counts).
func _on_super_refused(player, _airborne) -> void:   # WK-232b
	if not Tuning.wk232b_on or not Tuning.wk232b_vfx_on:
		return
	if player == null or not is_instance_valid(player) or not (player is Node2D):
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	var thrust := Vector2.UP
	if player.has_method("wk232b_thrust_dir"):
		thrust = player.wk232b_thrust_dir()
	elif player.has_method("get_aim"):
		thrust = player.get_aim()
	if thrust.length() < 0.1:
		thrust = Vector2.UP
	var back: Vector2 = -thrust.normalized()
	var noz: Vector2 = back * Tuning.wk232b_nozzle_px   # local to the goat (Player itself is never rotated / scaled - its _body is)
	var zk: float = _wk175c_zoom_k()
	# 1. dud puff: behind the body, world-space particles
	var p := CPUParticles2D.new()
	p.name = "WK232bPuff"
	p.local_coords = false
	p.position = noz
	p.z_index = 0
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = maxi(1, Tuning.wk232b_ring_amount)
	p.lifetime = Tuning.wk232b_ring_s
	p.spread = 180.0   # all round the nozzle; heavy damping + small blobs = a lumpy puff, not a clean ring (a ring reads as "fired")
	p.direction = back
	p.gravity = Vector2(0, Tuning.wk232b_ring_gravity)   # droops: a fizzle
	p.initial_velocity_min = Tuning.wk232b_ring_speed * 0.8
	p.initial_velocity_max = Tuning.wk232b_ring_speed
	p.damping_min = 260.0
	p.damping_max = 320.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.0
	if ResourceLoader.exists(GLOW_TEX_175C):
		p.texture = load(GLOW_TEX_175C)
		p.scale_amount_min = Tuning.wk232b_ring_scale * zk * 0.7
		p.scale_amount_max = Tuning.wk232b_ring_scale * zk
	var c0: Color = Tuning.wk232b_ring_color
	var grad := Gradient.new()
	# set all three stops at once: add_point() re-sorts, so a later set_color(1, ...) hits the MID stop and the default end stays
	# opaque WHITE (the v1 puff ended its life as a white blob)
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	grad.colors = PackedColorArray([c0, Color(c0.r, c0.g, c0.b, c0.a * 0.75), Color(c0.r, c0.g, c0.b, 0.0)])
	p.color_ramp = grad
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.6))
	grow.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = grow
	(player as Node).add_child(p)
	(player as Node).move_child(p, 0)   # first child = drawn before the body sprite
	scene.get_tree().create_timer(Tuning.wk232b_ring_s + 0.4).timeout.connect(p.queue_free)
	# 2. red engine-lamp blink (child of the goat at its nozzle, over the body)
	if ResourceLoader.exists(WK232B_GLOW_TEX):
		var g := Sprite2D.new()
		g.name = "WK232bGlow"
		g.texture = load(WK232B_GLOW_TEX)
		g.position = noz
		g.z_index = 9
		g.scale = Vector2.ONE * Tuning.wk232b_glow_scale * zk
		var gc: Color = Tuning.wk232b_glow_color
		g.modulate = gc
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		g.material = m
		(player as Node).add_child(g)
		var tw := g.create_tween()
		var off := Color(gc.r, gc.g, gc.b, 0.0)
		var n: int = maxi(1, Tuning.wk232b_glow_blinks)
		var total: float = maxf(Tuning.wk232b_glow_s, 0.01)
		if n == 1:
			tw.tween_property(g, "modulate", off, total)   # one fade (pre-AD behaviour)
		else:
			# on 0.05 / off 0.04 / ... / on 0.05 / fade 0.04 at glow_s 0.18 and 2 blinks; scaled to glow_s for other counts
			var k: float = total / (0.09 * float(n))
			for i in range(n):
				tw.tween_callback(func() -> void: g.modulate = gc)
				tw.tween_interval(0.05 * k)
				if i < n - 1:
					tw.tween_callback(func() -> void: g.modulate = off)
					tw.tween_interval(0.04 * k)
				else:
					tw.tween_property(g, "modulate", off, 0.04 * k)
		tw.tween_callback(g.queue_free)

const WK232B_GLOW_TEX := "res://assets/particles/glow_01.png"   # WK-232b nozzle blink (Player's GLOW_TEX, the WK-175c flare glow)

## WK-239: build the ADDITIVE hot-core twin of a warm emitter `src` (Tuning block WK-239). Same emitter settings (direction, spread, speeds,
## texture, one-shot / explosiveness), but it lives only `core_s`, shows the opening `core_s / src.lifetime` slice of src's ramp and size curve
## (fading to 0 alpha), at src's emission rate x wk239_core_density. The caller sets src.material = null (MIX) and adds the core AFTER src so
## it draws on top. Player re-syncs it each frame (wk239_retarget_core when src's ramp / lifetime changes).  # WK-239
static func wk239_make_core(src: CPUParticles2D, core_s: float) -> CPUParticles2D:   # WK-239
	var c := src.duplicate() as CPUParticles2D   # WK-239
	var life: float = maxf(src.lifetime, 0.01)   # WK-239
	c.lifetime = clampf(core_s, 0.02, life)   # WK-239
	c.amount = maxi(1, int(round(float(src.amount) * c.lifetime / life * Tuning.wk239_core_density)))   # WK-239
	var m := CanvasItemMaterial.new()   # WK-239
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD   # WK-239: the glow lives here only
	c.material = m   # WK-239
	wk239_retarget_core(c, src)   # WK-239
	return c   # WK-239

## WK-239: (re)derive the core's ramp + size curve from src's current ramp / curve / lifetime (cheap; call on change only).  # WK-239
static func wk239_retarget_core(c: CPUParticles2D, src: CPUParticles2D) -> void:   # WK-239
	var f: float = clampf(c.lifetime / maxf(src.lifetime, 0.01), 0.0, 1.0)   # WK-239: the slice of src's life the core shows
	var g: Gradient = src.color_ramp   # WK-239
	if g != null:   # WK-239
		var c0: Color = g.sample(0.0)   # WK-239
		var c1: Color = g.sample(f)   # WK-239
		var cg := Gradient.new()   # WK-239: all stops at once (WK-235: add_point() re-sorts)
		cg.offsets = PackedFloat32Array([0.0, 1.0])   # WK-239
		cg.colors = PackedColorArray([Color(c0.r, c0.g, c0.b, c0.a * Tuning.wk239_core_alpha), Color(c1.r, c1.g, c1.b, 0.0)])   # WK-239
		c.color_ramp = cg   # WK-239
	var cv: Curve = src.scale_amount_curve   # WK-239
	if cv != null:   # WK-239: e.g. the fire's 1 -> 0.15 shrink would otherwise run its whole course inside the 0.1 s core
		var sc := Curve.new()   # WK-239
		sc.add_point(Vector2(0.0, cv.sample(0.0)))   # WK-239
		sc.add_point(Vector2(1.0, cv.sample(f)))   # WK-239
		c.scale_amount_curve = sc   # WK-239

## WK-239: split a one-shot warm emitter (not yet in the tree) into a MIX tail (p itself) + an additive core child. No-op when wk239_on is off.  # WK-239
func _wk239_split(p: CPUParticles2D, core_s: float) -> void:   # WK-239
	if not Tuning.wk239_on:   # WK-239
		return   # WK-239
	var c := wk239_make_core(p, core_s)   # WK-239
	c.name = "WK239Core"   # WK-239
	c.position = Vector2.ZERO   # WK-239: a child at the parent's origin (world-space particles: local_coords stays false)
	c.z_index = 0   # WK-239: relative -> same z as the tail; drawn after it (child)
	p.material = null   # WK-239: the tail is normal (MIX) blend
	p.add_child(c)   # WK-239

## WK-175c: the paying-wall flare burst - a quick tongue of warm fire out of the nozzle (opposite the aim). WK-239: MIX tail + additive hot core.
func _wk175c_flare_burst(scene: Node, player, zk: float = 1.0) -> void:   # WK-175c
	var aim := Vector2.UP
	if player.has_method("get_aim"):
		aim = player.get_aim()
	if aim.length() < 0.1:
		aim = Vector2.UP
	var back: Vector2 = -aim.normalized()
	var p := CPUParticles2D.new()
	p.global_position = (player as Node2D).global_position + back * 40.0
	p.z_index = 9
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = maxi(1, Tuning.wk175c_burst_amount)
	p.lifetime = Tuning.wk175c_flare_s
	p.spread = 24.0
	p.direction = back
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = Tuning.wk175c_burst_speed * 0.45
	p.initial_velocity_max = Tuning.wk175c_burst_speed
	p.damping_min = 500.0
	p.damping_max = 900.0
	p.scale_amount_min = 2.4
	p.scale_amount_max = 4.0
	if ResourceLoader.exists(FIRE_TEX):
		p.texture = load(FIRE_TEX)
		p.scale_amount_min = 0.45 * zk / 0.75   # WK-175e: 0.6-1.07 at brawl zoom (the burst grew with the glow)
		p.scale_amount_max = 0.8 * zk / 0.75
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.3, 1.0])   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.colors = PackedColorArray([Color(1.0, 1.0, 0.85, 1.0), Color(1.0, 0.8, 0.25, 1.0), Color(1.0, 0.35, 0.05, 0.0)])   # WK-235
	p.color_ramp = grad
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 1.0))
	grow.add_point(Vector2(1.0, 0.2))
	p.scale_amount_curve = grow
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = m
	_wk239_split(p, Tuning.wk239_core_s)   # WK-239: MIX tail + additive hot core (additive alone clipped to lemon on day skies)
	scene.add_child(p)
	scene.get_tree().create_timer(0.7).timeout.connect(p.queue_free)

func _on_super(player) -> void:
	_shake(0.7)
	_rumble(1.0, 0.95, 0.25, [player])
	_hitstop(0.7)
	if player != null and is_instance_valid(player):
		var aim := Vector2.UP
		if player.has_method("get_aim"):
			aim = player.get_aim()
		_super_blast(player.global_position, aim)

const FIRE_TEX := "res://assets/particles/fire_01.png"
const MUZZLE_TEX := "res://assets/particles/muzzle_01.png"

## Big violent kick when a fighter super-boosts: a fire cone blasting out the back + a flash + ring.
func _super_blast(pos: Vector2, aim: Vector2) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var back: Vector2 = -aim                       # exhaust shoots opposite travel
	var nozzle: Vector2 = pos + back * 34.0
	# fire cone
	var p := CPUParticles2D.new()
	p.global_position = nozzle
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 64                       # §4-P2: bolder than the §1 boost tongue — a one-shot cannon
	p.lifetime = 0.5
	p.direction = back
	p.spread = 34.0                     # tighter -> reads as a violent directional JET, not a puff
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 620.0
	p.initial_velocity_max = 1250.0
	p.damping_min = 400.0
	p.damping_max = 900.0
	p.scale_amount_min = 4.0            # textureless in v0: scaled up from sprite-based 0.45/0.9
	p.scale_amount_max = 8.0
	if ResourceLoader.exists(FIRE_TEX):
		p.texture = load(FIRE_TEX)
		p.scale_amount_min = 0.45
		p.scale_amount_max = 0.9
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.colors = PackedColorArray([Color(1.0, 1.0, 0.85, 1.0), Color(1.0, 0.65, 0.15, 1.0), Color(0.95, 0.25, 0.05, 0.0)])   # WK-235
	p.color_ramp = grad
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = mat
	_wk239_split(p, Tuning.wk239_core_super_s)   # WK-239: MIX ember cone + additive hot core (additive alone clipped to lemon on day skies)
	scene.add_child(p)
	scene.get_tree().create_timer(1.0).timeout.connect(p.queue_free)
	# bright muzzle flash at the nozzle (texture-only effect — returns with art)
	var flash_tex := MUZZLE_TEX if ResourceLoader.exists(MUZZLE_TEX) else FIRE_TEX
	if ResourceLoader.exists(flash_tex):
		var fl := Sprite2D.new()
		fl.texture = load(flash_tex)
		fl.global_position = nozzle
		fl.rotation = back.angle()
		fl.modulate = Color(1.0, 0.95, 0.7, 1.0)
		var fm := CanvasItemMaterial.new()
		fm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		fl.material = fm
		fl.scale = Vector2(0.6, 0.6)
		scene.add_child(fl)
		var tw := fl.create_tween().set_parallel(true)
		tw.tween_property(fl, "scale", Vector2(2.4, 1.8), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(fl, "modulate:a", 0.0, 0.22)
		tw.chain().tween_callback(fl.queue_free)
	# shockwave ring at the body (texture-only effect — returns with art)
	if ResourceLoader.exists(RING_TEX):
		var ring := Sprite2D.new()
		ring.texture = load(RING_TEX)
		ring.global_position = pos
		ring.modulate = Color(1.0, 0.9, 0.6, 0.85)
		var rm := CanvasItemMaterial.new()
		rm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		ring.material = rm
		ring.scale = Vector2(0.25, 0.25)
		scene.add_child(ring)
		var tw2 := ring.create_tween().set_parallel(true)
		tw2.tween_property(ring, "scale", Vector2(3.2, 3.2), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw2.tween_property(ring, "modulate:a", 0.0, 0.32)
		tw2.chain().tween_callback(ring.queue_free)

const SPARK_TEX := "res://assets/particles/spark_01.png"
const RING_TEX := "res://assets/particles/light_01.png"

func _on_killed(victim, _cause, _attacker) -> void:
	# WK-121: SPORTS is a no-death mode (99 lives, instant respawn). A goat dropping through a Dropshot hole
	# / out of the court is a comedic beat, not a KO: no KO hit-stop (it froze the shared ball for everyone
	# on every hole fall), no Smash death blast, just a light camera tick + a sand "drop" puff at the hole.
	# An in-court hazard KO there keeps the burst with a light freeze until WK-112 turns hazards into stuns.
	if _sports_active():
		if _out_of_court(victim):
			_shake(0.12)
			_rumble(0.3, 0.0, 0.08, [victim])
			if victim != null and is_instance_valid(victim):
				_drop_puff(victim, _identity_color(victim))
			return
		_shake(0.4)
		_hitstop(0.3)
		if victim != null and is_instance_valid(victim):
			_death_burst(victim.global_position)
		return
	_shake(0.7)
	_rumble(1.0, 0.9, 0.18, [victim])
	_hitstop(1.0)
	if victim != null and is_instance_valid(victim):
		# v11 KO-POP flair: your own death burst in your equipped palette (P1-only; {} = stock)
		var fl: Dictionary = {}
		if victim.has_method("flair_ko_pop"):
			fl = victim.flair_ko_pop()
		_death_burst(victim.global_position, fl)

func _sports_active() -> bool:
	return not get_tree().get_nodes_in_group("sports_ball").is_empty()

## True when the victim left the running match's court bounds (fell through a hole / knocked out).
func _out_of_court(victim) -> bool:
	if victim == null or not is_instance_valid(victim) or not (victim is Node2D):
		return true
	var scene := get_tree().current_scene
	if scene == null or not ("bounds" in scene):
		return true
	var b: Rect2 = scene.bounds
	return not b.has_point((victim as Node2D).global_position)

## WK-121 sports "drop" puff: sand dust kicked UP out of the hole the goat fell through, plus a few specks in
## the goat's colour so you can tell WHO dropped. No ring, no star burst, no freeze. The kill fires at the
## bounds bottom (below the drawn court), so the puff is placed on the FLOOR LINE: the nearest Dropshot tile
## row's y (holes are missing tiles), else just inside the bounds. Sizes are world px at the whole-court zoom
## (~0.4), so they read at couch distance.
func _drop_puff(victim, col: Color) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var pos: Vector2 = (victim as Node2D).global_position
	if "bounds" in scene:
		var b: Rect2 = scene.bounds
		pos = Vector2(clampf(pos.x, b.position.x + 40.0, b.end.x - 40.0), minf(pos.y, b.end.y - 60.0))
	var best := INF
	for t in get_tree().get_nodes_in_group("drop_tile"):
		var d: float = absf((t as Node2D).global_position.x - pos.x)
		if d < best:
			best = d
			pos.y = (t as Node2D).global_position.y
	for layer in range(2):
		var p := CPUParticles2D.new()
		p.global_position = pos
		p.emitting = true
		p.one_shot = true
		p.explosiveness = 0.9
		p.amount = 22 if layer == 0 else 10
		p.lifetime = 0.7 if layer == 0 else 0.55
		p.direction = Vector2.UP
		p.spread = 28.0 if layer == 0 else 40.0
		p.gravity = Vector2(0, 1100)
		p.initial_velocity_min = 380.0
		p.initial_velocity_max = 980.0 if layer == 0 else 760.0
		p.damping_min = 40.0
		p.damping_max = 120.0
		p.scale_amount_min = 14.0 if layer == 0 else 8.0
		p.scale_amount_max = 28.0 if layer == 0 else 14.0
		var grad := Gradient.new()
		if layer == 0:
			grad.set_color(0, Color(0.98, 0.92, 0.74, 0.95))   # sand (the Dropshot tile colour)
			grad.set_color(1, Color(0.85, 0.74, 0.52, 0.0))
		else:
			grad.set_color(0, Color(col.r, col.g, col.b, 1.0))
			grad.set_color(1, Color(col.r, col.g, col.b, 0.0))
		p.color_ramp = grad
		p.z_index = 45
		scene.add_child(p)
		scene.get_tree().create_timer(1.0).timeout.connect(p.queue_free)

## Smash-Bros-style blast at the spot a fighter died. `flair` (v11 §3) may swap the spark PALETTE
## (gradient stops + optional hue spread) — count/velocity/gravity/ring stay stock (cosmetic-only).
func _death_burst(pos: Vector2, flair: Dictionary = {}) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	# radial sparks
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 40
	p.lifetime = 0.6
	p.spread = 180.0
	p.direction = Vector2.UP
	p.gravity = Vector2(0, 900)
	p.initial_velocity_min = 320.0
	p.initial_velocity_max = 820.0
	p.scale_amount_min = 2.6            # textureless in v0: scaled up from sprite-based 0.3/0.6
	p.scale_amount_max = 5.2
	if ResourceLoader.exists(SPARK_TEX):
		p.texture = load(SPARK_TEX)
		p.scale_amount_min = 0.3
		p.scale_amount_max = 0.6
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.colors = PackedColorArray([Color(1.0, 1.0, 0.7, 1.0), Color(1.0, 0.6, 0.15, 1.0), Color(1.0, 0.3, 0.1, 0.0)])   # WK-235
	# v11 flair palette override (gradient stops + hue spread are the ONLY deltas)
	var fparams: Dictionary = flair.get("params", {}) if not flair.is_empty() else {}
	var fstops: Array = fparams.get("stops", [])
	if fstops.size() >= 3:
		grad = Gradient.new()
		grad.set_color(0, _flair_stop(fstops[0]))
		grad.set_color(1, _flair_stop(fstops[2]))
		grad.add_point(0.4, _flair_stop(fstops[1]))
		var hv := absf(float(fparams.get("hue_variation", 0.0)))
		if hv > 0.0:
			p.hue_variation_min = -hv
			p.hue_variation_max = hv
	p.color_ramp = grad
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = m
	scene.add_child(p)
	# expanding shockwave ring (texture-only effect — returns with art)
	if ResourceLoader.exists(RING_TEX):
		var ring := Sprite2D.new()
		ring.texture = load(RING_TEX)
		ring.global_position = pos
		ring.modulate = Color(1.0, 0.95, 0.7, 0.9)
		var rm := CanvasItemMaterial.new()
		rm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		ring.material = rm
		ring.scale = Vector2(0.3, 0.3)
		scene.add_child(ring)
		var tw := ring.create_tween().set_parallel(true)
		tw.tween_property(ring, "scale", Vector2(5.0, 5.0), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(ring, "modulate:a", 0.0, 0.45)
		tw.chain().tween_callback(ring.queue_free)
	# clean up the particles after they finish
	var t := scene.get_tree().create_timer(1.2)
	t.timeout.connect(p.queue_free)

## Parse a flair.json RGBA stop ([r,g,b,a]) into a Color; malformed -> white (never crash on data).
func _flair_stop(v: Variant) -> Color:
	var arr: Array = v if v is Array else []
	if arr.size() < 4:
		return Color.WHITE
	return Color(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))

## WK-44: Options SCREEN SHAKE scales every trauma add (OFF = none at all, LOW = Tuning.screen_shake_low_mult).
func _shake(amt: float) -> void:
	var a: float = amt * Settings.shake_mult()
	if _camera and a > 0.0:
		_camera.add_trauma(a)

## WK-44 (CC-3.6): rumble goes only to the pads of the players it concerns (`who`), never every connected pad, and
## not at all when Options RUMBLE is off (InputRouter.rumble gates it). Bots in `who` are skipped.
func _rumble(weak: float, strong: float, dur: float, who: Array = []) -> void:
	for p in who:
		InputRouter.rumble_player(p, weak, strong, dur)

## Human players within `reach` px of `center` (an explosion's rumble targets).
func _humans_near(center: Vector2, reach: float) -> Array:
	var out: Array = []
	for p in get_tree().get_nodes_in_group("human"):
		if p is Node2D and (p as Node2D).global_position.distance_to(center) <= reach:
			out.append(p)
	return out

## WK-90: hit-stop is driven per frame from _process (PROCESS_MODE_ALWAYS) on the engine's unscaled clock, not by
## waiting on SceneTree timers. Godot reads Engine.time_scale once per rendered frame, so timer-switched hit-stop was
## quantised to whole frames (and a timer created mid-frame gets a free first tick): at 30 fps a 61 ms freeze lasted
## 1 frame (33 ms) and the 120 ms ease-out stretched to 200 ms. Now each frame's time_scale is the AVERAGE of the
## designed curve over that frame's (predicted) real interval, so the slow-motion a hit buys is the same at 30/60/120
## fps: freeze at hitstop_timescale_* for hitstop_duration_* real s, then 1/3 and 2/3 of the way back for
## hitstop_recover/3 each, then a final hitstop_recover/3 at full speed during which no new hit-stop starts (the old
## re-trigger guard).
func _hitstop(strength: float = 0.5) -> void:
	if _in_hitstop:
		return
	_in_hitstop = true
	strength = clampf(strength, 0.0, 1.0)
	_hs_frozen = lerpf(Tuning.hitstop_timescale_light, Tuning.hitstop_timescale_heavy, strength)   # lighter hits freeze less deep
	_hs_dur = lerpf(Tuning.hitstop_duration_light, Tuning.hitstop_duration_heavy, strength)
	_hs_recover = Tuning.hitstop_recover
	_hs_t0 = _real_now()
	last_hitstop = {"strength": strength, "frozen_ts": _hs_frozen, "dur": _hs_dur, "recover": _hs_recover,
		"t0_usec": Time.get_ticks_usec(), "end_usec": -1}
	# applies from the next frame; this frame's _process refines it if it has not run yet (physics-time hits)
	Engine.time_scale = _hs_curve_avg(0.0, _frame_real)

func _process(_delta: float) -> void:
	var now := _real_now()
	# last frame's unscaled step = the prediction for the next one (steady under vsync / max_fps / fixed-fps)
	_frame_real = clampf(now - _last_real, 0.001, 1.0 / 15.0)
	_last_real = now
	if not _in_hitstop:
		return
	var t := now - _hs_t0
	if t + _frame_real * 0.5 >= _hs_dur + _hs_recover:   # end on the frame boundary nearest the designed end
		Engine.time_scale = 1.0
		_in_hitstop = false
		last_hitstop["end_usec"] = Time.get_ticks_usec()
		return
	Engine.time_scale = _hs_curve_avg(t, t + _frame_real)

## Mean time_scale of the designed hit-stop curve over real seconds [a, b] since the hit (piecewise constant:
## frozen until _hs_dur, then 1/3 and 2/3 of the way back for _hs_recover/3 each, then 1.0).
func _hs_curve_avg(a: float, b: float) -> float:
	if b <= a:
		return 1.0
	var step := _hs_recover / 3.0
	var edges: Array[float] = [_hs_dur, _hs_dur + step, _hs_dur + 2.0 * step, INF]
	var vals: Array[float] = [_hs_frozen, lerpf(_hs_frozen, 1.0, 1.0 / 3.0), lerpf(_hs_frozen, 1.0, 2.0 / 3.0), 1.0]
	var acc := 0.0
	var lo := a
	for i in range(edges.size()):
		var hi: float = minf(edges[i], b)
		if hi > lo:
			acc += (hi - lo) * vals[i]
			lo = hi
	return acc / (b - a)

func _exit_tree() -> void:
	# Defensive: if this Juice is freed mid-hitstop (e.g. scene change), never leave the whole game in slow-mo.
	Engine.time_scale = 1.0
	_in_hitstop = false
	if _clock != null:
		_clock.time_left = 0.0   # let the clock timer expire next frame instead of lingering in the tree
		_clock = null


## Visible expanding blast ring sized to the real impulse radius, so explosions / boss attacks are
## telegraphed on screen instead of being invisible knockback. (Texture-only — returns with art.)
func _shockwave(center: Vector2, radius: float) -> void:
	var scene := get_tree().current_scene
	if scene == null or not ResourceLoader.exists(RING_TEX):
		return
	var tex: Texture2D = load(RING_TEX)
	var ring := Sprite2D.new()
	ring.texture = tex
	ring.global_position = center
	ring.modulate = Color(1.0, 0.45, 0.25, 0.9)
	var cmat := CanvasItemMaterial.new()
	cmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ring.material = cmat
	var target := (radius + radius) / maxf(1.0, float(tex.get_width()))
	ring.scale = Vector2(target, target) * 0.25
	scene.add_child(ring)
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(target, target), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "modulate:a", 0.0, 0.4)
	tw.chain().tween_callback(ring.queue_free)
