extends HBoxContainer
## WK-217 (WK-193b): one seat of the mode-select "still seated" strip, read left to right: the P# identity pill
## (CC-8.3 / CC-8.5: the same pill the lobby and the score screen wear), the goat head on a disc tinted with the seat
## colour, and the seat's device icon (pad / keyboard). View only: SeatedStrip fills it from GameConfig.lobby.

const ToyKit := preload("res://src/ui/ToyKit.gd")

@onready var _disc: Panel = $Head/Disc
@onready var _portrait: TextureRect = $Head/Portrait
@onready var _pill: PanelContainer = $PPill
@onready var _plabel: Label = $PPill/PLabel
@onready var _device: Control = $Device

## `label` = the seat's P#, `color` = the goat's identity colour, `gone` = its pad is unplugged (the seat dims; the
## next lobby restores it DISCONNECTED, WK-166).
func show_seat(label: int, color: Color, tex: Texture2D, device_key: String, gone: bool) -> void:
	ToyKit.id_pill(_pill, _plabel, "P%d" % label, color)
	var base: StyleBox = _disc.get_theme_stylebox("panel")
	if base is StyleBoxFlat:
		var sb: StyleBoxFlat = (base as StyleBoxFlat).duplicate()
		sb.bg_color = color.lightened(0.55)
		_disc.add_theme_stylebox_override("panel", sb)
	_portrait.texture = tex
	_device.call("setup", "kb" if device_key == "kb" else "pad")
	modulate.a = 0.45 if gone else 1.0
	visible = true
