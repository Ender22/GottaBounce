extends Node2D
## WK-241h framing probe (dev only, injected via gbplay eval; tools/framing/shoot.sh drives it). Paused tree; one goat
## posed against the_ascent's bumper pillars (wall) or its (1100, 908) platform top (floor). The coordinates below are
## the_ascent's: shoot.sh loads that level first. Overlay = hitbox circle (cyan), centre cross, 1.1R design-ball circle
## (yellow), facing tick (magenta), wall/floor collision line (red). set_skin() takes ANY art name (bouncer_<art>_idle.png),
## so unwired goats can be measured; force_old = frame with PlayerIdentity.DEFAULT_FRAMING (the pre-WK-241h look).

var p: Node = null
var cam: Camera2D = null
var R := 44.0
var wall_x := 1600.0       # right pillar's LEFT face (a goat facing +1 hits it)
var wall_x2 := 0.0         # left pillar's RIGHT face (a goat facing -1 hits it)
var floor_y := 860.0       # top of the (1100, 908) 460x96 platform
var floor_x := 1100.0
var mid_y := 460.0         # pillar mid height
var show_overlay := true
var place := "wall"
var facing := 1
var zoom := 6.0
var force_old := false     # WK-241h A/B: frame with the pre-WK-241h shared values

func setup(z: float) -> String:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 100
	zoom = z
	get_tree().paused = true
	var ps: Array = get_tree().get_nodes_in_group("players")
	p = ps[0]
	p.visible = true
	for q in ps:
		if q != p:
			q.visible = false
	for c in get_tree().current_scene.get_children():
		if c is CanvasLayer:
			c.visible = false
	for c in p.get_children():
		if c != p._body:
			if c is CanvasItem:
				c.visible = false
	p._dmg_overlay.visible = false
	p.modulate = Color.WHITE
	p.self_modulate = Color.WHITE
	cam = get_viewport().get_camera_2d()
	R = p._radius
	return "ok R=%s skin=%s" % [R, p.skin]

func set_skin(s: String, art_override: String = "", r_override: float = -1.0) -> String:
	p.skin = s
	R = r_override if r_override > 0.0 else float(p._radius)   # WK-241i: frame against this goat's own collider (44 x size_scale)
	var art: String = art_override if art_override != "" else s
	p._idle_tex = load("res://assets/characters/bouncer_%s_idle.png" % art)
	var sq := "res://assets/characters/bouncer_%s_squash.png" % art
	p._squash_tex = load(sq) if ResourceLoader.exists(sq) else null
	var ch := "res://assets/characters/bouncer_%s_charge.png" % art
	p._charge_tex = load(ch) if ResourceLoader.exists(ch) else null
	var bf: float = p.SPRITE_BALL_FRAC
	if "_wk241h_frame" in p:   # WK-241h build: per-goat framing (or the old shared one when force_old)
		p._wk241h_frame = PlayerIdentity.DEFAULT_FRAMING if force_old else PlayerIdentity.framing_for(s)
		bf = float(p._wk241h_frame["ball_frac"])
	p._sprite_scale = (2.2 * R) / (p._idle_tex.get_width() * bf)
	return "ok %s %sx%s R=%s" % [s, p._idle_tex.get_width(), p._idle_tex.get_height(), R]

func pose(where: String, face: int, which: String = "idle") -> String:
	place = where
	facing = face
	match where:
		"wall":
			p.global_position = Vector2(wall_x - R, mid_y) if face > 0 else Vector2(wall_x2 + R, mid_y)
		"wallback":
			p.global_position = Vector2(wall_x - R, mid_y) if face < 0 else Vector2(wall_x2 + R, mid_y)
		"floor":
			p.global_position = Vector2(floor_x, floor_y - R)
	p._facing = face
	p._skin_flip.scale.x = float(face)
	p._body.scale = Vector2.ONE
	p._body.rotation = 0.0
	p._sprite.position = Vector2.ZERO
	p._sprite.self_modulate = Color.WHITE
	p._pose = StringName(which)
	match which:
		"squash":
			p._apply_squash_sprite()
		"charge":
			p._apply_charge_sprite()
		_:
			p._apply_idle_sprite()
	cam.position_smoothing_enabled = false
	cam.zoom = Vector2.ONE * zoom
	cam.global_position = p.global_position
	cam.offset = Vector2.ZERO
	cam.rotation = 0.0
	cam.force_update_scroll()
	global_position = Vector2.ZERO
	queue_redraw()
	return "ok"

func goat_visible(on: bool) -> void:
	p._skin_flip.visible = on

func overlay(on: bool) -> void:
	show_overlay = on
	queue_redraw()

## screen px of the hitbox centre in the captured image + px per world unit
func info() -> Array:
	var xf: Transform2D = get_viewport().get_final_transform() * p.get_global_transform_with_canvas()
	var sc: float = (get_viewport().get_final_transform() * get_viewport().get_canvas_transform()).get_scale().x
	return [xf.origin.x, xf.origin.y, sc, p.global_position.x, p.global_position.y, p._sprite.offset, p._sprite.scale, p._sprite.texture.get_size()]

func _draw() -> void:
	if not show_overlay or p == null:
		return
	var c: Vector2 = p.global_position
	var w := 2.2 / zoom
	draw_arc(c, R, 0.0, TAU, 128, Color(0, 1, 1, 0.95), w * 1.5)
	draw_arc(c, R * 1.1, 0.0, TAU, 128, Color(1, 1, 0, 0.8), w)
	draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), Color(0, 1, 1), w * 1.5)
	draw_line(c + Vector2(0, -6), c + Vector2(0, 6), Color(0, 1, 1), w * 1.5)
	# facing tick
	draw_line(c, c + Vector2(14 * facing, 0), Color(1, 0.3, 1), w * 2.0)
	var red := Color(1, 0.1, 0.1, 0.9)
	match place:
		"wall", "wallback":
			var wx: float = wall_x if c.x > 800.0 else wall_x2
			draw_line(Vector2(wx, c.y - 80), Vector2(wx, c.y + 80), red, w * 1.5)
		"floor":
			draw_line(Vector2(c.x - 80, floor_y), Vector2(c.x + 80, floor_y), red, w * 1.5)
