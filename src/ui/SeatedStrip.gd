extends PanelContainer
## WK-217 (WK-193b, WK-203 spec §9): mode select's "still seated" strip. After QUIT TO MENU (or hold-B out of a lobby)
## the herd survives (CC-4.7): this shows who is still sitting on the couch, one SeatChip per seated P# in slot order
## (goat head in the seat colour + P# pill + device icon), so the couch SEES its setup was kept before the next lobby
## proves it. Hidden when nobody is seated (cold boot, or after the title cleared the herd).
## Reads GameConfig.lobby only (the single source, spec §1); never writes it.

const HerdLobbyScript := preload("res://src/ui/HerdLobby.gd")   # heroes() (goat index -> portrait id + skin) + PORTRAIT

@onready var _seats: Array = [$Row/Seat1, $Row/Seat2, $Row/Seat3, $Row/Seat4]
## thin chocolate rules between seats (Div k sits before seat k+1), so a seat's device icon never reads as the next
## seat's (the strip has to stay compact: 4 seats sit beside the mixed-couch hint row at 1080p)
@onready var _divs: Array = [$Row/Div1, $Row/Div2, $Row/Div3]

## QA readout (eval): [{"label": P#, "device": key, "goat": index, "gone": bool}] in the order shown.
var seated: Array = []

func _ready() -> void:
	refresh()
	# a pad unplugged / replugged while mode select is up dims / restores its seat
	InputRouter.device_lost.connect(_on_device_changed)
	InputRouter.device_found.connect(_on_device_changed)

func _on_device_changed(_key: String) -> void:
	refresh()

func refresh() -> void:
	seated = []
	var lobby: Array = GameConfig.lobby
	var heroes: Array = HerdLobbyScript.heroes()   # WK-241b: the roster is size-driven
	for i in range(mini(lobby.size(), 4)):
		var v: Variant = lobby[i]
		if typeof(v) != TYPE_DICTIONARY:
			continue
		var s: Dictionary = v as Dictionary
		var state: String = str(s.get("state", ""))
		var dev: String = str(s.get("device", ""))
		if dev == "" or not (state == "PICKING" or state == "READY" or state == "DISCONNECTED"):
			continue
		var g: int = int(s.get("goat", 0))
		if g < 0 or g >= heroes.size():
			g = 0
		seated.append({"label": i + 1, "device": dev, "goat": g, "gone": _pad_gone(dev) or state == "DISCONNECTED"})
	for j in range(_seats.size()):
		var view: Control = _seats[j]
		if j >= seated.size():
			view.visible = false
			continue
		var e: Dictionary = seated[j]
		var hero: Dictionary = heroes[int(e["goat"])]
		var skin: String = str(hero["skin"])
		view.call("show_seat", int(e["label"]), PlayerIdentity.color_for_skin(skin), _portrait(hero),
			str(e["device"]), bool(e["gone"]))
	for k in range(_divs.size()):
		(_divs[k] as Control).visible = k + 1 < seated.size()
	visible = not seated.is_empty()

func _portrait(hero: Dictionary) -> Texture2D:
	var p: String = HerdLobbyScript.PORTRAIT % str(hero["id"])
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	var sp: String = HerdLobbyScript.SPRITE % PlayerIdentity.art_skin(str(hero["skin"]))   # WK-241b
	return load(sp) as Texture2D if ResourceLoader.exists(sp) else null

## Same rule as HerdLobby._pad_gone (WK-166): a pad seat whose pad was lost and not heard from since.
func _pad_gone(dev: String) -> bool:
	if not InputRouter.is_pad(dev):
		return false
	var watch: Node = InputRouter.get_node_or_null("DeviceWatch")
	return watch != null and watch.has_method("is_gone") and bool(watch.call("is_gone", dev))
