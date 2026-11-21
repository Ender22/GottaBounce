extends Control
## WK-241b (herd_lobby_10 §5.2): the up-pointing notch on a browsing SeatToken — a 16 x 9 triangle in the pill's
## fill that points at the medallion the player is on. Drawn the way Chevron.gd draws (pure _draw, no art). Its base
## runs `base_overlap` px down into the pill so the fill covers the pill's top border and the two read as one shape;
## only the two slanted edges get the chocolate rim.

const CHOCO := Color(0.231373, 0.141176, 0.105882)

@export var fill := Color(1, 0.372549, 0.658824, 1):
	set(v):
		fill = v
		queue_redraw()
@export var tip_h := 9.0         # px the notch rises above the pill top
@export var base_overlap := 4.0  # px the base sinks into the pill (covers its 4 px border)
@export var rim := 3.0

func _draw() -> void:
	var w: float = size.x
	var apex := Vector2(w * 0.5, 0.0)
	var bl := Vector2(0.0, tip_h + base_overlap)
	var br := Vector2(w, tip_h + base_overlap)
	draw_colored_polygon(PackedVector2Array([apex, br, bl]), fill)
	# rim only on the slanted edges, stopping at the pill's top edge
	var k: float = tip_h / (tip_h + base_overlap)
	draw_polyline(PackedVector2Array([apex.lerp(bl, k), apex, apex.lerp(br, k)]), CHOCO, rim, true)
