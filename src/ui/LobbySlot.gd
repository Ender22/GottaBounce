class_name LobbySlot
extends Control
## One Herd Lobby player panel (audit §E.9 panel internals, §E.10 motion; lobby review WK-81 + WK-07 RULES
## flip). A pure VIEW: HerdLobby owns the slot state machine (EMPTY / PICKING / READY / RULES-open) and calls
## these setters; nothing here reads input or takes focus (every control is focus NONE / mouse IGNORE — E.12).
##
## Faces: FRONT = goat picker (bust, name, blurb, flair row, status). BACK = the owner's RULES card (WK-07,
## docs/audit/2026-11-14_lobby_review.md "RULES PANEL"): the panel flips over and the rules live on its back.

const CHOCO := Color(0.231373, 0.141176, 0.105882)
const CREAM := Color(1.0, 0.968627, 0.921569)
const GOLD := Color("#ffd23f")
const ROW_Y0 := 72.0      # RULES back face: first rule row's top (rows are 72 px tall in LobbySlot.tscn)
const ROW_PITCH := 78.0   # 5 BRAWL rows (WK-20c) fit 72..456 above the DONE/UNDO footer at 462
# WK-37 (GHOSTS row): 6 rows use a compact layout — 60 px rows, 65 px pitch from y=68 -> last ends at 453 (< footer
# 462). Titles keep 28 px (WK-18 floor); the value pill is 48 px tall with 32 px text, and widens to fit "BAA ONLY".
const ROW6_Y0 := 68.0
const ROW6_PITCH := 65.0
const ROW6_H := 60.0
const PILL_RIGHT := 368.0      # pill right edge inside a row (LobbySlot.tscn)
const PILL_MIN_W := 140.0
const PILL_CHEV_ROOM := 64.0   # both chevrons (24 px each + gaps) inside the pill
const WELL := Color("#3b241b")          # WK-81 F4: EMPTY = dark slot well (Smash / MK8), not see-through glass

# WK-143 (UX4-20, WK-14 grammar "only the focused thing is green"): RULES value pills are neutral cream with chocolate
# type; only the focused row's pill turns the focus green (white type, chocolate outline) with its chevrons. Both
# styles are authored in LobbySlot.tscn (sub-resources "pill" / "pill_focus").
@export var pill_idle_style: StyleBox
@export var pill_focus_style: StyleBox

@onready var _plate: Panel = $Plate
@onready var _header: Control = $Header
@onready var _badge: Panel = $Header/PBadge
@onready var _plabel: Label = $Header/PBadge/PLabel
@onready var _dev_name: Label = $Header/DeviceName
@onready var _dev_icon: Control = $Header/DeviceIcon
@onready var _well: Control = $BustWell
@onready var _disc: Panel = $BustWell/Disc
@onready var _sil: TextureRect = $BustWell/Silhouette
@onready var _bust: TextureRect = $BustWell/Bust
@onready var _chev_l: Control = $BustWell/ChevL
@onready var _chev_r: Control = $BustWell/ChevR
@onready var _taken: Label = $TakenChip
@onready var _flash: Label = $FlashChip   # WK-145 (UX4-19): "P3 HAS THE RULES" sits under the name bar, never on the READY! stamp
@onready var _banner: Panel = $NameBanner
@onready var _name: Label = $NameBanner/Name
@onready var _blurb: Label = $Blurb
@onready var _ribbon: Panel = $TeamRibbon
@onready var _ribbon_text: Label = $TeamRibbon/TeamText
@onready var _flair_row: Panel = $FlairRow
@onready var _flair_val: Label = $FlairRow/FlairValue
@onready var _fchev_l: Control = $FlairRow/FChevL
@onready var _fchev_r: Control = $FlairRow/FChevR
@onready var _status: HBoxContainer = $Status
@onready var _wait_flash: Panel = $WaitFlash   # WK-83: gold plate behind the status bar ("we're waiting on you")
@onready var _status_glyph: Control = $Status/StatusGlyph
@onready var _status_text: Label = $Status/StatusText
@onready var _stamp: Label = $Stamp
@onready var _join: Control = $JoinPrompt
@onready var _join_box: Control = $JoinPrompt/JoinBox
@onready var _kb_hint: Control = $JoinPrompt/KbHint
@onready var _rules_face: Control = $RulesFace
@onready var _rules_icon: TextureRect = $RulesFace/ModeIcon
@onready var _rules_check: Control = $RulesFace/ReadyCheck
@onready var _rule_rows: Array = [$RulesFace/Row0, $RulesFace/Row1, $RulesFace/Row2, $RulesFace/Row3, $RulesFace/Row4, $RulesFace/Row5]
@onready var _rules_done_glyph: Control = $RulesFace/Footer/DoneGlyph
@onready var _rules_undo_glyph: Control = $RulesFace/Footer/UndoGlyph
# WK-28a (CC-3.5): the DISCONNECTED face — greyed bust, red chip, reconnect countdown, takeover prompt
@onready var _disc_face: Control = $DiscFace
# WK-244c (spec wk244 §2.3, ux annex Fix 2 / 3 / 7 / 8): the sports TEAM row (a RED | BLUE switch in FLAIR's rect), the bust rim
@onready var _team_row: Panel = $TeamRow  # WK-244c
@onready var _team_track: Panel = $TeamRow/Track  # WK-244c
@onready var _team_knob: Panel = $TeamRow/Track/Knob  # WK-244c
@onready var _team_knob_label: Label = $TeamRow/Track/Knob/KnobLabel  # WK-244c
@onready var _team_words: Array = [$TeamRow/Track/WordRed, $TeamRow/Track/WordBlue]  # WK-244c
@onready var _bust_rim: TextureRect = $BustWell/Bust/BustRim  # WK-244c
@onready var _disc_chip: Label = $DiscFace/DiscChip
@onready var _disc_hint: Label = $DiscFace/DiscHint
@onready var _take_glyph: Control = $DiscFace/TakeRow/TakeGlyph
@onready var _take_slash: Label = $DiscFace/TakeRow/TakeSlash
@onready var _take_glyph2: Control = $DiscFace/TakeRow/TakeGlyph2

var slot_index := 0
var _color := Color("#ff5fa8")
var _joined := false
var _ready_on := false
var _row := 0
var _on_back := false
var _bust_rest := Vector2.ZERO
var _join_rest_y := 0.0
const BAND_LIFT_TOP := 354.0   # WK-203 ux Fix 1: status chip top while the band is up (the tagline's top; clears the tilted band by >= 12 px at 1080p)
var _status_rest_y := 480.0    # WK-203: the status row's authored y (read in _ready)
var _band_lifted := false      # WK-203: eval-readable
var _band_tw: Tween
var _rest_x := 0.0
var _lifted := false
var _kb_wanted := false
var _taken_text := ""                  # the chip's standing text ("TAKEN BY P2" / "RED IS FULL"); "" = hidden
var _sports := false                    # WK-27: SPORTS layout (team ribbon under the name, no FLAIR row)
var _team := -1                         # WK-27: team of the goat shown (-1 = none / not sports)
var _rules_focus := -1
var _breathe: Tween
var _idle: Tween
var _swap: Tween
var _flip_tw: Tween
var _lift_tw: Tween
var _chev_tw: Tween
var _stamp_tw: Tween                    # one stamp tween at a time: a fast un-ready -> re-ready can't fade the new stamp
var _flash_gen := 0
var _device_key := ""
var device_label := ""                  # eval-readable ("KEYBOARD" / "XBOX" / "PLAYSTATION" / "SWITCH" / "GAMEPAD")
var disconnected := false               # WK-28a: eval-readable — the DISCONNECTED face is up
var _disc_tw: Tween
var _wk244c := false                    # WK-244c: sports with the WK-244c switch: TEAM row + team frame + bust rim (no ribbon)
var kit_team := -1                      # WK-244c: the team this panel wears (0 RED / 1 BLUE, -1 none). Eval-readable
var _look_team := -1                    # WK-244c ux U2: the team the panel SHOWS (frame / knob / rim / pack); catches kit_team on the swap beat
var _beat_pending := false              # WK-244c ux U2: a flip's swap beat has not fired yet
signal team_beat(slot: int)             # WK-244c ux U2: the one beat every team carrier changes on (the lobby re-dresses the bar token on it)
var _team_block := ""                   # WK-244c: "SWITCH TO RED" while this seat's team is READY-full ("" = not blocked)
var _knob_tw: Tween                     # WK-244c
var _word_tw: Tween                     # WK-244c
var _rim_tw: Tween                      # WK-244c
const TEAM_COLORS_244 := [Color("#ff4b6a"), Color("#3fa9ff")]   # WK-244c: = SportsMode.TEAM_COLORS (R1: the one team ink set)
const TEAM_NAMES_244 := ["RED", "BLUE"]  # WK-244c
const TeamPackPaint := preload("res://src/ui/TeamPackPaint.gd")  # WK-244c kit 3 bust pack pass
var _bust_skin := ""                    # WK-244c kit 3: the skin of the goat on the bust (the team pack mask key)

func _ready() -> void:
	if _bust_rim.material != null:   # WK-244c: the scene's rim material is one sub-resource shared by the 4 panels: own a copy
		_bust_rim.material = _bust_rim.material.duplicate()
	_bust_rest = _bust.position
	_blurb.set_meta("rest_top", _blurb.offset_top)
	_blurb.set_meta("rest_bottom", _blurb.offset_bottom)
	_join_rest_y = _join_box.position.y
	_status_rest_y = _status.position.y   # WK-203
	_rest_x = position.x
	for c in [_chev_l, _chev_r, _fchev_l, _fchev_r]:
		(c as Control).set_meta("rest_x", (c as Control).position.x)

## Identity: which P-number this panel is (slot 0 = P1). Called once by the lobby.
func setup_slot(idx: int, silhouette: Texture2D) -> void:
	slot_index = idx
	_plabel.text = "P%d" % (idx + 1)
	_sil.texture = silhouette
	_rest_x = position.x

## WK-27 (audit §E.6/§E.9 "SPORTS adds a team ribbon"): SPORTS panels show a RED/BLUE team ribbon under the
## goat's name, and drop the FLAIR row (flair is never worn in Sports — team-read is sacred, PartyMatch
## suppresses it), so the blurb slides down into the freed space. Called once by the lobby.
func set_sports_layout(on: bool, wk244c: bool = false) -> void:
	_sports = on
	_wk244c = on and wk244c  # WK-244c: the Brawl layout unchanged (bust / name / blurb / TEAM row / status), no ribbon
	var lowered: bool = on and not _wk244c  # WK-244c
	_blurb.offset_top = (408.0 if lowered else float(_blurb.get_meta("rest_top", 354.0)))
	_blurb.offset_bottom = (474.0 if lowered else float(_blurb.get_meta("rest_bottom", 418.0)))
	_apply_mode_rows(_joined and not _on_back)

# ------------------------------------------------------------------ states

## EMPTY: dark slot well, faint cream silhouette, breathing "PRESS (A) TO JOIN". `animate` = the leave
## motion (bust falls out, plate darkens).
func show_empty(kb_free: bool, animate: bool) -> void:
	_clear_disc()
	_hide_flash()   # WK-145
	_joined = false
	_ready_on = false
	_device_key = ""
	device_label = ""
	_kill(_idle)
	if _on_back:
		_set_face(false)
	_kb_wanted = kb_free
	_apply_kb_hint()
	_set_empty_plate()
	_set_badge(CREAM, CHOCO)
	if animate:
		var t := _bust.create_tween()
		t.set_parallel(true)
		t.tween_property(_bust, "position:y", _bust_rest.y + 260.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(_bust, "modulate:a", 0.0, 0.20)
		t.chain().tween_callback(_apply_empty_visibility)
	else:
		_apply_empty_visibility()

func _apply_empty_visibility() -> void:
	if _joined:
		return
	_bust.visible = false
	_bust.position = _bust_rest
	_bust.modulate.a = 1.0
	_sil.visible = true
	_disc.visible = false
	for n in [_chev_l, _chev_r, _taken, _banner, _blurb, _flair_row, _ribbon, _status, _stamp, _dev_name, _dev_icon, _team_row]:
		(n as Control).visible = false
	_bust_rim.visible = false  # WK-244c
	_paint_bust(false)  # WK-244c kit 3
	kit_team = -1  # WK-244c
	_look_team = -1  # WK-244c ux U2
	_beat_pending = false  # WK-244c ux U2
	_team_block = ""  # WK-244c
	_header.modulate.a = 1.0
	_join.visible = true
	_start_breathe()

## EMPTY -> PICKING: the join motion (panel 0.90 -> 1.06 -> 1.00, bust drops in, badge pops).
## WK-193: `animate` false = a restored seat that arrives with the screen (no join pop / bust drop / badge pop).
func show_join(device_key: String, hero: Dictionary, tex: Texture2D, animate := true) -> void:
	_clear_disc()
	_joined = true
	_ready_on = false
	if _on_back:
		_set_face(false)
	set_device(device_key)
	_kill(_breathe)
	_join.visible = false
	_sil.visible = false
	_header.modulate.a = 1.0
	for n in [_bust, _disc, _chev_l, _chev_r, _banner, _blurb, _flair_row, _status, _dev_name, _dev_icon]:
		(n as Control).visible = true
	_team = -1   # the ribbon pops only on a team CHANGE while cycling, not on the join itself
	_apply_mode_rows(true)
	for c in [_chev_l, _chev_r]:
		(c as Control).modulate.a = 1.0
	_stamp.visible = false
	_taken.visible = false
	_taken_text = ""
	_apply_hero(hero, tex)
	_set_status_picking()
	pivot_offset = size * 0.5
	if not animate:   # WK-193
		scale = Vector2.ONE
		_bust.position = _bust_rest
		_bust.modulate.a = 1.0
		_badge.scale = Vector2.ONE
		_start_idle()
		return
	scale = Vector2(0.90, 0.90)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.06, 1.06), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bust.position = _bust_rest + Vector2(0, -80)
	_bust.modulate.a = 0.0
	var tb := _bust.create_tween()
	tb.set_parallel(true)
	tb.tween_property(_bust, "position", _bust_rest, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tb.tween_property(_bust, "modulate:a", 1.0, 0.12)
	tb.chain().tween_callback(_start_idle)
	_badge.scale = Vector2(1.4, 1.4)
	var tp := _badge.create_tween()
	tp.tween_property(_badge, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Device header (WK-81 F3): the device FAMILY, never Godot's device number ("P2 · PAD 1" made players ask
## "which one am I?"). Keyboard = KEYBOARD; pads map Input.get_joy_name() to XBOX / PLAYSTATION / SWITCH,
## else GAMEPAD. Identity comes from the join rumble + the "that's me" ping, not from a number.
func set_device(device_key: String) -> void:
	_device_key = device_key
	var is_kb: bool = device_key == "kb"
	(_dev_icon as Object).call("setup", "kb" if is_kb else "pad")
	device_label = "KEYBOARD" if is_kb else pad_family(InputRouter.pad_id(device_key))
	_dev_name.text = device_label

static func pad_family(id: int) -> String:
	var n: String = Input.get_joy_name(id).to_lower() if id >= 0 else ""
	if n.contains("xbox") or n.contains("xinput") or n.contains("x-box"):
		return "XBOX"
	if n.contains("playstation") or n.contains("dualshock") or n.contains("dualsense") or n.contains("ps4") \
			or n.contains("ps5") or n.contains("sony"):
		return "PLAYSTATION"
	if n.contains("switch") or n.contains("nintendo") or n.contains("joy-con") or n.contains("pro controller"):
		return "SWITCH"
	return "GAMEPAD"

## Cycle the goat (E.10): whip the old bust out toward `dir`'s far side, bounce the new one in; the
## pressed chevron nudges; plate border + disc + banner recolour.
func show_goat(hero: Dictionary, tex: Texture2D, dir: int) -> void:
	if dir != 0:
		((_chev_r if dir > 0 else _chev_l) as Object).call("nudge")
	_kill(_idle)
	_kill(_swap)
	var off: float = -90.0 * float(dir if dir != 0 else 1)
	_swap = _bust.create_tween()
	_swap.set_parallel(true)
	_swap.tween_property(_bust, "position:x", _bust_rest.x + off, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_swap.tween_property(_bust, "rotation", deg_to_rad(-12.0 * float(dir if dir != 0 else 1)), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_swap.tween_property(_bust, "modulate:a", 0.0, 0.10)
	_swap.chain().tween_callback(func() -> void:
		_apply_hero(hero, tex)
		_bust.position = _bust_rest - Vector2(off, 0)
		_bust.rotation = 0.0
		_bust.scale = Vector2(0.7, 0.7)
		var ip := _bust.create_tween()
		_swap = ip   # a rapid next cycle kills the bounce-in too (no two tweens fighting over position)
		ip.set_parallel(true)
		ip.tween_property(_bust, "position", _bust_rest, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ip.tween_property(_bust, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ip.tween_property(_bust, "modulate:a", 1.0, 0.12)
		ip.chain().tween_callback(_start_idle))

func _apply_hero(hero: Dictionary, tex: Texture2D) -> void:
	_color = hero.get("color", _color)
	_bust.texture = tex
	_bust_skin = str(hero.get("skin", ""))  # WK-244c kit 3
	_name.text = str(hero.get("name", ""))
	_blurb.text = str(hero.get("blurb", ""))
	_set_banner(_color)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(_color.r, _color.g, _color.b, 0.28)
	ds.set_corner_radius_all(120)
	_disc.add_theme_stylebox_override("panel", ds)
	_set_badge(_color, Color.WHITE)
	_set_joined_plate()
	_apply_team(int(hero.get("team", -1)), str(hero.get("team_name", "")), hero.get("team_color", Color.WHITE))
	_layout_bust_rim()  # WK-244c

## WK-27 team ribbon: "RED TEAM" / "BLUE TEAM" on the team colour. Cycling across the RED/BLUE boundary pops
## it (1.25 -> 1.0, TRANS_BACK) so "you just switched sides" reads at a glance from the couch.
func _apply_team(team: int, team_name: String, team_color: Color) -> void:
	var changed: bool = team != _team and _team >= 0
	_team = team
	if team < 0:
		_ribbon.visible = false
		return
	_ribbon_text.text = "%s TEAM" % team_name
	var sb := StyleBoxFlat.new()
	var base: StyleBoxFlat = _ribbon.get_theme_stylebox("panel") as StyleBoxFlat
	if base != null:
		sb = base.duplicate() as StyleBoxFlat
	sb.bg_color = team_color
	_ribbon.add_theme_stylebox_override("panel", sb)
	_apply_mode_rows(_joined and not _on_back)
	if changed:
		_ribbon.pivot_offset = _ribbon.size * 0.5
		_ribbon.scale = Vector2(1.25, 1.25)
		var t := _ribbon.create_tween()
		t.tween_property(_ribbon, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Front-face rows that depend on the mode: FLAIR row (not in SPORTS) vs team ribbon (SPORTS only).
## WK-244c: the sports panel shows the TEAM row in FLAIR's rect and retires the ribbon (ux annex Fix 2).
func _apply_mode_rows(front: bool) -> void:
	_flair_row.visible = front and not _sports
	_ribbon.visible = front and _sports and _team >= 0 and not _wk244c
	_team_row.visible = front and _wk244c and kit_team >= 0  # WK-244c

## Which row the panel's stick drives: 0 = GOAT (chevrons bright), 1 = FLAIR (6 px gold ring on the row).
func set_row(row: int) -> void:
	_row = row
	var on_flair: bool = row == 1
	if _wk244c:  # WK-244c: the TEAM row takes FLAIR's focus look (ux annex §3 LobbyRow / LobbyRowFocus)
		_team_row.theme_type_variation = &"LobbyRowFocus" if on_flair else &"LobbyRow"
		_apply_chev_alpha(false)
		return
	var rs := StyleBoxFlat.new()
	rs.bg_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.30) if on_flair else Color(CHOCO.r, CHOCO.g, CHOCO.b, 0.08)
	rs.border_color = GOLD if on_flair else Color(CHOCO.r, CHOCO.g, CHOCO.b, 0.0)
	rs.set_border_width_all(6)
	rs.set_corner_radius_all(12)
	_flair_row.add_theme_stylebox_override("panel", rs)
	_apply_chev_alpha(false)
	_fchev_l.visible = on_flair
	_fchev_r.visible = on_flair

## WK-81 F5: flair label at a fixed 28 px (names come pre-shortened from flair.json "short"). WK-18: 28 is the
## CC-8.1 couch floor, so there is no shrink below it -- a new "short" name must fit 28 px (all 10 measured to fit).
func set_flair(text: String, locked: bool) -> void:
	_flair_val.text = text
	_flair_val.add_theme_color_override("font_color", Color(CHOCO.r, CHOCO.g, CHOCO.b, 0.45 if locked else 1.0))
	_flair_val.add_theme_font_size_override("font_size", 28)

func flair_nudge(dir: int) -> void:
	((_fchev_r if dir > 0 else _fchev_l) as Object).call("nudge")
	MenuFX.value_pop(_flair_val, 1.12)

## "TAKEN BY P2" chip over the bust when another human has LOCKED the goat this panel is showing.
func set_taken_by(label: int) -> void:
	set_taken_text("TAKEN BY P%d" % label if label > 0 else "")

## WK-27: the same chip with any blocking reason ("RED IS FULL" in SPORTS 1V1). "" = not blocked.
func set_taken_text(text: String) -> void:
	_taken_text = text
	_taken.visible = text != "" and not _on_back and not disconnected
	if text != "":
		_taken.text = text
	if disconnected:
		return   # WK-28a: the greyed bust stays grey
	_bust.modulate = Color(1, 1, 1, 0.55) if text != "" else Color.WHITE
	# WK-138 (UX4-17): a blocked goat can't be locked, so the panel prompt stops offering LOCK IN
	if _joined and not _ready_on:
		_set_status_picking()

## A short-lived chip in the TakenChip style ("P1 HAS THE RULES", 1.2 s). WK-145 (UX4-19): its own node anchored just
## below the name bar (over the blurb for the 1.2 s), so it never covers the presser's READY! stamp or TAKEN chip.
func flash_chip(text: String, secs: float) -> void:
	_flash_gen += 1
	var gen := _flash_gen
	_flash.text = text
	_flash.visible = not _on_back
	# centred on the blurb band (the blurb steps aside for the 1.2 s, so no half-covered words peek out); in SPORTS
	# the blurb sits lower, under the team ribbon, so the chip never covers the RED / BLUE ribbon either
	_flash.position.y = (_blurb.offset_top + _blurb.offset_bottom) * 0.5 - _flash.size.y * 0.5
	_flash.pivot_offset = _flash.size * 0.5
	_blurb.modulate.a = 0.0 if _flash.visible else 1.0
	MenuFX.value_pop(_flash, 1.12)
	get_tree().create_timer(secs).timeout.connect(func() -> void:
		if gen != _flash_gen or not is_instance_valid(self):
			return
		_flash.visible = false
		_blurb.modulate.a = _blurb_rest_alpha())

func _hide_flash() -> void:
	_flash_gen += 1
	_flash.visible = false
	_blurb.modulate.a = _blurb_rest_alpha()

## WK-203: the tagline stays faded while the band lift is on.
func _blurb_rest_alpha() -> float:
	return 0.0 if _band_lifted else 1.0

## PICKING <-> READY (E.10 lock / un-ready motion). WK-81 F7: READY fades the carousel chevrons out —
## the locked panel looks finished; un-ready fades them back.
func set_ready(on: bool, animate: bool) -> void:
	if on == _ready_on and animate:
		return
	_ready_on = on
	_fade_team_words(animate)  # WK-244c (Fix 7): READY fades the unchosen word 0.45 -> 0.20
	_kill(_stamp_tw)
	_apply_chev_alpha(animate)
	_rules_check.visible = on
	if on:
		_set_joined_plate()
		_set_status_ready()
		_stamp.visible = not _on_back
		if animate:
			_kill(_idle)
			var hop := _bust.create_tween()
			hop.tween_property(_bust, "position:y", _bust_rest.y - 50.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			hop.tween_property(_bust, "position:y", _bust_rest.y, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			hop.tween_callback(_start_idle)
			_stamp.modulate.a = 1.0
			_stamp.scale = Vector2(2.0, 2.0)
			_stamp.rotation = deg_to_rad(-14.0)
			var ts := _stamp.create_tween()
			_stamp_tw = ts
			ts.set_parallel(true)
			ts.tween_property(_stamp, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			ts.tween_property(_stamp, "rotation", deg_to_rad(-6.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			_stamp.scale = Vector2.ONE
			_stamp.rotation = deg_to_rad(-6.0)
			_stamp.modulate.a = 1.0
	else:
		_set_joined_plate()
		_set_status_picking()
		if animate and _stamp.visible:
			var tu := _stamp.create_tween()
			_stamp_tw = tu
			tu.set_parallel(true)
			tu.tween_property(_stamp, "scale", Vector2(0.8, 0.8), 0.12)
			tu.tween_property(_stamp, "modulate:a", 0.0, 0.12)
			tu.chain().tween_callback(func() -> void:
				if not _ready_on:
					_stamp.visible = false)
		else:
			_stamp.visible = false

func _apply_chev_alpha(animate: bool) -> void:
	var a: float = 0.0 if _ready_on else (0.35 if _row == 1 else 1.0)
	_kill(_chev_tw)
	if animate:
		_chev_tw = create_tween()
		_chev_tw.set_parallel(true)
		_chev_tw.tween_property(_chev_l, "modulate:a", a, 0.12)
		_chev_tw.tween_property(_chev_r, "modulate:a", a, 0.12)
	else:
		_chev_l.modulate.a = a
		_chev_r.modulate.a = a

## WK-81 F6: while the READY banner / amber hint crosses the panel bottoms, an EMPTY panel lifts its
## "PRESS A TO JOIN" 90 px above the band (and hides the KEYBOARD hint) so it is never sliced in half.
func set_join_lift(on: bool) -> void:
	if on == _lifted:
		return
	_lifted = on
	_kill(_lift_tw)
	_lift_tw = _join_box.create_tween()
	_lift_tw.tween_property(_join_box, "position:y", _join_rest_y - (90.0 if on else 0.0), 0.20) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_apply_kb_hint()

## WK-203 ux Fix 1: while READY TO FIGHT! crosses the panel bottoms it covers the status row, i.e. a READY player's
## only "B / ESC CHANGE" prompt. A READY panel then fades its tagline out (0.12 s) and lifts the status chip into the
## tagline's spot (fades in over 0.12 s from +0.06 s); off reverses it. SPORTS panels have no free row above the band
## (their tagline sits under the team ribbon, half behind the band), so there the TEAM ribbon steps aside for the chip
## and the sliced tagline fades too: the team still reads from the goat colourway and the RED / BLUE roster plates.
## `animate` false = at rest (the restored-READY entry, which rides the screen's own scale-in).
func set_band_lift(on: bool, animate: bool) -> void:
	if on == _band_lifted and animate:
		return
	_band_lifted = on
	_kill(_band_tw)
	var tags: Array = [_ribbon, _blurb] if (_sports and not _wk244c) else [_blurb]   # WK-244c: the frame + bust rim carry the team
	if _wk244c:   # WK-244c ux U3: the tilted READY band would slice the TEAM row (frame / rim / pack / halo carry the team meanwhile)
		tags.append(_team_row)
	elif not _sports:   # WK-244c ux U3: ... and Brawl's FLAIR row, the same slice
		tags.append(_flair_row)
	var y_to: float = BAND_LIFT_TOP if on else _status_rest_y
	if not animate:
		for tag in tags:
			(tag as Control).modulate.a = 0.0 if on else 1.0
		_status.position.y = y_to
		_status.modulate.a = 1.0
		return
	_band_tw = create_tween().set_parallel(true)
	for tag in tags:
		_band_tw.tween_property(tag, "modulate:a", 0.0 if on else 1.0, 0.12).set_ease(Tween.EASE_OUT)
	_band_tw.tween_property(_status, "modulate:a", 0.0, 0.06)
	_band_tw.tween_callback(func() -> void: _status.position.y = y_to).set_delay(0.06)
	_band_tw.tween_property(_status, "modulate:a", 1.0, 0.12).set_ease(Tween.EASE_OUT).set_delay(0.06)

func set_kb_hint(on: bool) -> void:
	_kb_wanted = on
	_apply_kb_hint()

func _apply_kb_hint() -> void:
	_kb_hint.visible = _kb_wanted and not _lifted

## Deny (E.10): reject shake on the whole panel.
func deny() -> void:
	MenuFX.reject_shake(self)

## WK-81 F3 "that's me" ping: a press with no other effect pulses this panel's header + P-badge
## (1.0 -> 1.05 -> 1.0, 0.14 s, TRANS_BACK) — the Overcooked / Duck Game "wiggle to find yourself".
func ping() -> void:
	_header.pivot_offset = _header.size * 0.5
	var t := _header.create_tween()
	t.tween_property(_header, "scale", Vector2(1.05, 1.05), 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_header, "scale", Vector2.ONE, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_badge.pivot_offset = _badge.size * 0.5
	MenuFX.value_pop(_badge, 1.15)

## "Who is holding things up" nudge (8 px, 0.12 s) — the RULES owner's flipped panel when someone presses GO.
func nudge() -> void:
	var t := create_tween()
	t.tween_property(self, "position:x", _rest_x + 8.0, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:x", _rest_x, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## WK-83 (lobby review L7) "who are we waiting on": a READY player pressed GO before everyone was ready. This
## panel nudges (8 px, 0.12 s) and its status bar flashes gold, so the couch sees who to hurry.
func waiting_flash() -> void:
	nudge()
	var row: Control = _disc_chip if disconnected else _status
	row.pivot_offset = row.size * 0.5
	var t := row.create_tween()
	t.tween_property(row, "scale", Vector2(1.12, 1.12), 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(row, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if disconnected:
		# cream countdown text on the dark well: a gold tint reads; fade back
		_disc_hint.modulate = Tuning.lobby_wait_flash_color
		_disc_hint.create_tween().tween_property(_disc_hint, "modulate", Color.WHITE, Tuning.lobby_wait_flash)
		return
	# chocolate text on cream: light the gold plate behind the status bar, then fade it out
	_wait_flash.modulate.a = 1.0
	var tf := _wait_flash.create_tween()
	tf.tween_property(_wait_flash, "modulate:a", 0.0, Tuning.lobby_wait_flash).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

# ------------------------------------------------------------------ DISCONNECTED (WK-28a, CC-3.5)

## The pad that drove this panel was unplugged. The seat keeps the goat, its colour and its name; the bust greys
## out, a red DISCONNECTED chip sits over it, and the bottom of the panel counts the grace window down
## ("PLUG IT BACK IN · 9") with a draining ring on the takeover glyph. `kb_free` adds the ENTER key cap when the
## keyboard is not seated (it can take over too). The lobby owns the timer and calls set_disc_remaining().
func show_disconnected(kb_free: bool, animate: bool = true) -> void:
	disconnected = true
	_hide_flash()   # WK-145
	_ready_on = false
	_kill(_flip_tw)
	_kill(_idle)
	_kill(_swap)
	_kill(_stamp_tw)
	scale = Vector2.ONE
	if _on_back:
		_set_face(false)   # an open RULES flip closes (the lobby keeps the values)
	_kill(_idle)
	for n in [_chev_l, _chev_r, _taken, _blurb, _flair_row, _ribbon, _status, _stamp, _join, _team_row]:
		(n as Control).visible = false
	_bust.visible = true
	_bust.position = _bust_rest
	_bust.rotation = 0.0
	_bust.scale = Vector2.ONE
	_bust.modulate = Tuning.lobby_disc_bust_tint
	_disc.visible = false
	_banner.visible = true
	_banner.modulate = Color(0.75, 0.75, 0.75, 1.0)
	_dev_name.visible = true
	_dev_icon.visible = true
	_dev_name.add_theme_color_override("font_color", Color(CREAM.r, CREAM.g, CREAM.b, 0.85))   # readable on the dark well
	_wait_flash.modulate.a = 0.0
	_set_disc_plate()
	set_disc_takeover(kb_free)
	_disc_face.visible = true
	if not animate:   # WK-166: restored on screen entry, no pop / shake
		_disc_chip.scale = Vector2.ONE
		return
	_disc_chip.scale = Vector2(1.4, 1.4)
	_disc_tw = _disc_chip.create_tween()
	_disc_tw.tween_property(_disc_chip, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	MenuFX.reject_shake(self)

## WK-166 (F1): a seat restored from lobby memory whose pad is still gone. Sets the seat's identity (device header,
## goat, colour) without the join motion, then shows the DISCONNECTED face directly.
func show_disconnected_seat(device_key: String, hero: Dictionary, tex: Texture2D, kb_free: bool) -> void:
	_clear_disc()
	_joined = true
	_ready_on = false
	if _on_back:
		_set_face(false)
	set_device(device_key)
	_kill(_breathe)
	_join.visible = false
	_sil.visible = false
	_header.modulate.a = 1.0
	_team = -1
	_taken_text = ""
	_apply_hero(hero, tex)
	scale = Vector2.ONE
	show_disconnected(kb_free, false)

## `frac` = share of the grace window left (1 -> 0), `secs` = whole seconds left (shown in the hint).
func set_disc_remaining(frac: float, secs: int) -> void:
	if not disconnected:
		return
	_take_glyph.set("ring", clampf(frac, 0.0, 1.0))
	_disc_hint.text = "PLUG IT BACK IN · %d" % maxi(secs, 0)

## Takeover glyphs: any pad's A, plus the keyboard's ENTER while the keyboard is free.
func set_disc_takeover(kb_free: bool) -> void:
	(_take_glyph as Object).call("setup", "A")
	_take_slash.visible = kb_free
	_take_glyph2.visible = kb_free

func _clear_disc() -> void:
	if not disconnected:
		return
	disconnected = false
	_kill(_disc_tw)
	_disc_face.visible = false
	_take_glyph.set("ring", 0.0)
	_bust.modulate = Color.WHITE
	_banner.modulate = Color.WHITE
	_dev_name.add_theme_color_override("font_color", Color(CHOCO.r, CHOCO.g, CHOCO.b, 0.85))   # the scene's colour
	_disc_hint.modulate = Color.WHITE

## DISCONNECTED plate: the EMPTY dark well (nobody is holding this seat's pad) rimmed in the goat's colour (the
## seat, goat and colour are still held).
func _set_disc_plate() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(WELL.r, WELL.g, WELL.b, Tuning.lobby_empty_well_alpha)
	sb.border_color = Color(_color.r, _color.g, _color.b, 0.85)
	sb.set_border_width_all(6)
	if _wk244c and _look_team >= 0:  # WK-244c (ux Fix 3): the held team frame at 0.45, same per-side widths (home thicker)
		var tc: Color = TEAM_COLORS_244[_look_team]
		sb.border_color = Color(tc.r, tc.g, tc.b, Tuning.wk244_lobby_frame_disc_alpha)
		var home_w: int = int(Tuning.wk244_lobby_frame_home_px)
		sb.border_width_left = home_w if _look_team == 0 else int(Tuning.wk244_lobby_frame_px)
		sb.border_width_right = home_w if _look_team == 1 else int(Tuning.wk244_lobby_frame_px)
	sb.set_corner_radius_all(22)
	sb.shadow_size = 0
	_plate.add_theme_stylebox_override("panel", sb)

func is_joined() -> bool:
	return _joined

func is_flipped() -> bool:
	return _on_back

# ------------------------------------------------------------------ RULES back face (WK-07)

## Flip to the RULES back face. `data` = {rows: [{title, label, locked}], focus: int, kb: bool, icon: Texture2D}.
func show_rules(data: Dictionary) -> void:
	_rules_focus = -1
	_rules_icon.texture = data.get("icon", null)
	(_rules_done_glyph as Object).call("setup", "key:ENTER" if bool(data.get("kb", false)) else "A")
	(_rules_undo_glyph as Object).call("setup", "key:ESC" if bool(data.get("kb", false)) else "B")
	_rules_check.visible = _ready_on
	var rows: Array = data.get("rows", [])
	var n: int = rows.size()
	for i in range(_rule_rows.size()):
		var row: Panel = _rule_rows[i]
		row.visible = i < n
		if i >= n:
			continue
		# BRAWL x5 rows (72 tall) from y=72, 78 apart -> last ends at 456, above the footer (462); WK-20c added
		# SELF-KO -1. SPORTS x2 keep the old 94 pitch, centred in the band (y = 174, 268); WK-116 Rocketball x3 (PRESSURE
		# NETS) keeps it too, centred on the same line (y = 127, 221, 315 -> last ends at 387).
		row.position.y = (ROW_Y0 + ROW_PITCH * i) if n > 3 else (257.0 - (94.0 * float(n - 1) + 72.0) * 0.5 + 94.0 * i)   # WK-116
		_layout_row(row, n >= 6)
		if n >= 6:
			row.position.y = ROW6_Y0 + ROW6_PITCH * i
	refresh_rules(data, -1, 0)
	_flip(true)

## Re-render the rows. `changed` = row whose value just moved (pill pop + chevron nudge), `dir` = which way.
func refresh_rules(data: Dictionary, changed: int, dir: int) -> void:
	var rows: Array = data.get("rows", [])
	var focus: int = int(data.get("focus", 0))
	for i in range(mini(rows.size(), _rule_rows.size())):
		var r: Dictionary = rows[i]
		var row: Panel = _rule_rows[i]
		(row.get_node("Title") as Label).text = str(r.get("title", ""))
		(row.get_node("Pill/Value") as Label).text = str(r.get("label", ""))
		_fit_pill(row)
		var on: bool = i == focus
		var locked: bool = bool(r.get("locked", false))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.30) if on else Color(CHOCO.r, CHOCO.g, CHOCO.b, 0.08)
		sb.border_color = GOLD
		sb.set_border_width_all(6 if on else 0)
		sb.set_corner_radius_all(16)
		row.add_theme_stylebox_override("panel", sb)
		_style_pill(row, on)   # WK-143: cream pill, green only on the focused row
		(row.get_node("Pill/ChevL") as Control).visible = on and not locked
		(row.get_node("Pill/ChevR") as Control).visible = on and not locked
		(row.get_node("Pill/Lock") as Control).visible = locked
		(row.get_node("Pill/Value") as Label).offset_left = 30.0 if locked else 0.0   # padlock sits in the pill's left edge
		if on and _rules_focus != i:
			var t := row.create_tween()
			t.tween_property(row, "scale", Vector2(1.04, 1.04), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		elif not on and _rules_focus == i:
			var t2 := row.create_tween()
			t2.tween_property(row, "scale", Vector2.ONE, 0.10)
		if i == changed:
			var pill: Control = row.get_node("Pill")
			var tp := pill.create_tween()
			tp.tween_property(pill, "scale", Vector2(1.18, 1.18), 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tp.tween_property(pill, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if dir != 0:
				(row.get_node("Pill/ChevR" if dir > 0 else "Pill/ChevL") as Object).call("nudge")
	_rules_focus = focus

## WK-143: idle pill = cream + chocolate type (a value, not a button); focused pill = focus green + white type with the
## chocolate outline, so exactly one green pill is on the card and it moves with focus.
func _style_pill(row: Panel, on: bool) -> void:
	var pill: Panel = row.get_node("Pill")
	var val: Label = pill.get_node("Value")
	var st: StyleBox = pill_focus_style if on else pill_idle_style
	if st != null:
		pill.add_theme_stylebox_override("panel", st)
	val.add_theme_color_override("font_color", Color.WHITE if on else CHOCO)
	val.add_theme_color_override("font_outline_color", CHOCO)
	val.add_theme_constant_override("outline_size", 6 if on else 0)

## WK-37: 6-row compact layout (true) or the authored 72 px rows (false). Title stays 28 px; value text 32 / 40 px.
func _layout_row(row: Panel, compact: bool) -> void:
	var h: float = ROW6_H if compact else 72.0
	row.size.y = h
	row.pivot_offset = Vector2(190.0, h * 0.5)
	var title: Label = row.get_node("Title")
	title.offset_bottom = h
	var pill: Panel = row.get_node("Pill")
	pill.offset_top = 6.0 if compact else 8.0
	pill.offset_bottom = h - 6.0 if compact else 64.0
	var ph: float = pill.offset_bottom - pill.offset_top
	(pill.get_node("Value") as Label).add_theme_font_size_override("font_size", 32 if compact else 40)
	for cn in ["ChevL", "ChevR"]:
		var c: Control = pill.get_node(cn)
		c.offset_top = (ph - 32.0) * 0.5
		c.offset_bottom = c.offset_top + 32.0
	var lk: Control = pill.get_node("Lock")
	lk.offset_top = (ph - 36.0) * 0.5
	lk.offset_bottom = lk.offset_top + 36.0

## WK-37: widen a value pill leftwards so a long label ("BAA ONLY") never runs under its chevrons; never narrower than
## the authored 140 px, never over the row title.
func _fit_pill(row: Panel) -> void:
	var pill: Panel = row.get_node("Pill")
	var val: Label = pill.get_node("Value")
	var f: Font = val.get_theme_font("font")
	var fs: int = val.get_theme_font_size("font_size")
	var tw: float = f.get_string_size(val.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if f != null else 20.0 * val.text.length()
	var title: Label = row.get_node("Title")
	var tf: Font = title.get_theme_font("font")
	var ttw: float = tf.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, title.get_theme_font_size("font_size")).x if tf != null else 120.0
	var max_w: float = PILL_RIGHT - (title.offset_left + ttw + 14.0)
	var w: float = clampf(ceilf(tw) + PILL_CHEV_ROOM, PILL_MIN_W, maxf(PILL_MIN_W, max_w))
	pill.offset_left = PILL_RIGHT - w
	pill.offset_right = PILL_RIGHT
	pill.pivot_offset = Vector2(w * 0.5, (pill.offset_bottom - pill.offset_top) * 0.5)
	var cr: Control = pill.get_node("ChevR")
	cr.offset_left = w - 28.0
	cr.offset_right = w - 4.0

## Shake a row's pill (bound reached / locked value, or UNDO rolling a change back).
func shake_rule(i: int) -> void:
	if i >= 0 and i < _rule_rows.size():
		MenuFX.reject_shake((_rule_rows[i] as Control).get_node("Pill") as Control)

## Flip back to the front. UNDO first shakes the rows that were rolled back, then flips.
func hide_rules(undo_rows: Array) -> void:
	if not _on_back:
		return
	if undo_rows.is_empty():
		_flip(false)
		return
	for i in undo_rows:
		shake_rule(int(i))
	get_tree().create_timer(0.22).timeout.connect(func() -> void:
		if is_instance_valid(self) and _on_back:
			_flip(false))

func _flip(to_back: bool) -> void:
	_kill(_flip_tw)
	pivot_offset = size * 0.5
	_flip_tw = create_tween()
	_flip_tw.tween_property(self, "scale:x", 0.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_flip_tw.tween_callback(func() -> void: _set_face(to_back))
	_flip_tw.tween_property(self, "scale:x", 1.06, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_flip_tw.tween_property(self, "scale:x", 1.0, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _set_face(back: bool) -> void:
	_on_back = back
	if back:
		_hide_flash()   # WK-145
	_rules_face.visible = back
	for n in [_well, _banner, _blurb, _flair_row, _status, _dev_name, _dev_icon]:
		(n as Control).visible = not back and _joined
	_apply_mode_rows(not back and _joined)
	_stamp.visible = not back and _ready_on
	_taken.visible = not back and _taken_text != ""
	_set_joined_plate()
	if back:
		# rows stagger in 0.04 s apart from y+14, alpha 0 -> 1 (0.14 s)
		var k := 0
		for row in _rule_rows:
			var r: Control = row
			if not r.visible:
				continue
			var y: float = r.position.y
			r.position.y = y + 14.0
			r.modulate.a = 0.0
			var t := r.create_tween()
			t.set_parallel(true)
			t.tween_property(r, "position:y", y, 0.14).set_delay(0.04 * k).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_property(r, "modulate:a", 1.0, 0.14).set_delay(0.04 * k)
			k += 1
	else:
		_start_idle()

# ------------------------------------------------------------------ internals
func _set_status_picking() -> void:
	(_status_glyph as Object).call("setup", "key:ENTER" if _device_key == "kb" else "A")
	# WK-138 (UX4-17): on a goat someone else locked (or a full SPORTS team) the prompt reads TAKEN / TEAM FULL,
	# greyed, with no glyph — LOCK IN would be refused, so it is not offered
	var blocked: bool = _taken_text != ""
	_status_glyph.visible = not blocked
	_status_text.text = "LOCK IN" if not blocked else ("TAKEN" if _taken_text.begins_with("TAKEN") else "TEAM FULL")
	_status_text.modulate.a = 0.5 if blocked else 1.0
	if not blocked and _team_block != "":  # WK-244c (ux Fix 1): the team is READY-full -> say what to do, with the move glyph
		(_status_glyph as Object).call("setup", "stick")
		_status_glyph.visible = true
		_status_text.text = _team_block
		_status_text.modulate.a = 1.0

func _set_status_ready() -> void:
	(_status_glyph as Object).call("setup", "key:ESC" if _device_key == "kb" else "B")
	_status_glyph.visible = true
	_status_text.text = "CHANGE"
	_status_text.modulate.a = 1.0

## Joined plate (front + back face share it): cream glass, goat-colour border; READY / RULES add the glow.
func _set_joined_plate() -> void:
	if not _joined or disconnected:
		return
	if _wk244c and _look_team >= 0:  # WK-244c (ux Fix 3): the frame is the team (home side thicker), the fill is the goat elsewhere
		_plate.remove_theme_stylebox_override("panel")
		var rdy: bool = _ready_on or _on_back
		_plate.theme_type_variation = StringName(("LobbyPlateRed" if _look_team == 0 else "LobbyPlateBlue") + ("Ready" if rdy else ""))
		return
	_plate.theme_type_variation = &""  # WK-244c
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(CREAM.r, CREAM.g, CREAM.b, 0.96 if (_ready_on or _on_back) else 0.92)
	sb.border_color = _color
	sb.set_border_width_all(6)
	sb.set_corner_radius_all(22)
	if _ready_on or _on_back:
		sb.shadow_color = Color(_color.r, _color.g, _color.b, 0.5)
		sb.shadow_size = 24
	else:
		sb.shadow_color = Color(0.12, 0.07, 0.05, 0.35)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0, 6)
	_plate.add_theme_stylebox_override("panel", sb)

## WK-81 F4: EMPTY = dark slot well (bg #3B241B, cream 0.35 / 4 px rim, no shadow) so the backdrop's
## painted goats never ghost through, and joined panels pop by contrast. Alpha is Tuning.lobby_empty_well_alpha:
## the review's 0.72 (and 0.86) still let the backdrop bobbers (BILLY behind P4) show at 1080p, so it is 0.94.
func _set_empty_plate() -> void:
	_plate.theme_type_variation = &""  # WK-244c
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(WELL.r, WELL.g, WELL.b, Tuning.lobby_empty_well_alpha)
	sb.border_color = Color(CREAM.r, CREAM.g, CREAM.b, 0.35)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(22)
	sb.shadow_size = 0
	_plate.add_theme_stylebox_override("panel", sb)

func _set_badge(bg: Color, fg: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = CHOCO
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(14)
	_badge.add_theme_stylebox_override("panel", sb)
	_plabel.add_theme_color_override("font_color", fg)
	_plabel.add_theme_constant_override("outline_size", 8 if fg == Color.WHITE else 0)

func _set_banner(c: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.border_color = CHOCO
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(16)
	_banner.add_theme_stylebox_override("panel", sb)

func _start_breathe() -> void:
	_kill(_breathe)
	_join_box.pivot_offset = _join_box.size * 0.5
	_breathe = _join_box.create_tween().set_loops()
	_breathe.tween_property(_join_box, "scale", Vector2(1.05, 1.05), 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breathe.tween_property(_join_box, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _start_idle() -> void:
	_kill(_idle)
	if not _joined or _on_back or disconnected:
		return
	_bust.pivot_offset = Vector2(_bust.size.x * 0.5, _bust.size.y * 0.85)
	_idle = _bust.create_tween().set_loops()
	_idle.tween_property(_bust, "scale", Vector2(0.97, 1.04), 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_idle.tween_property(_bust, "scale", Vector2(1.04, 0.97), 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _kill(t: Tween) -> void:
	if t != null and t.is_valid():
		t.kill()

# ------------------------------------------------------------------ WK-244c TEAM kit (sports, switch on)
## WK-244c (spec wk244 §2.3, ux annex Fix 2 / 3 / 6 / 7 / 8): wear team `team` (0 RED / 1 BLUE). `how`:
##   "rest" restored / first frame (knob, frame, rim at rest: no slide, pop or sound) · "join" first join (knob at its side, the
##   join bounce is the panel's) · "flip" the player flipped (knob slides 0.14 s; ux U2: when it crosses the track centre, at
##   wk244_team_knob_t x wk244_team_swap_frac, EVERY carrier changes on one beat: knob style + word, frame, bust rim, bust pack, the
##   suit-up hop (U1) and, via team_beat, the bar token) · "move" a FORMAT / entry move (= flip + the join bounce; the lobby adds the
##   MOVED TO chip and the sound). Nothing team-coloured changes at the press itself.
func set_team_kit(team: int, how: String = "rest") -> void:  # WK-244c
	if not _wk244c:  # WK-244c
		return  # WK-244c
	var prev: int = kit_team  # WK-244c
	kit_team = clampi(team, -1, 1)  # WK-244c
	_apply_mode_rows(_joined and not _on_back and not disconnected)  # WK-244c
	if kit_team < 0:  # WK-244c
		_look_team = -1  # WK-244c ux U2
		_beat_pending = false  # WK-244c ux U2
		_bust_rim.visible = false  # WK-244c
		_paint_bust(false)  # WK-244c kit 3
		team_beat.emit(slot_index)  # WK-244c ux U2
		return  # WK-244c
	var to_x: float = _knob_x(kit_team)  # WK-244c
	_kill(_knob_tw)  # WK-244c
	_beat_pending = false  # WK-244c ux U2: a re-flip retargets; its own beat (below) applies the newest team
	var slide: bool = (how == "flip" or how == "move") and prev >= 0 and prev != kit_team  # WK-244c
	if not slide:  # WK-244c
		_team_knob.position.x = to_x  # WK-244c
		_apply_kit_look()  # WK-244c
		team_beat.emit(slot_index)  # WK-244c ux U2
	else:  # WK-244c: kill-and-retarget from the current x (never queue)
		_beat_pending = true  # WK-244c ux U2
		_knob_tw = _team_knob.create_tween()  # WK-244c
		_knob_tw.tween_property(_team_knob, "position:x", to_x, Tuning.wk244_team_knob_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)  # WK-244c
		_knob_tw.parallel().tween_callback(_swap_beat).set_delay(Tuning.wk244_team_knob_t * Tuning.wk244_team_swap_frac)  # WK-244c ux U2: knob crosses centre
		_knob_tw.tween_callback(func() -> void:  # WK-244c
			MenuFX.value_pop(_team_knob_label, 1.12))  # WK-244c
	if how == "move":  # WK-244c (Fix 6): the panel's join bounce explains a change the player did not make
		pivot_offset = size * 0.5  # WK-244c
		scale = Vector2(0.94, 0.94)  # WK-244c
		var t := create_tween()  # WK-244c
		t.tween_property(self, "scale", Vector2(1.04, 1.04), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)  # WK-244c
		t.tween_property(self, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)  # WK-244c

## WK-244c ux U2: the one swap beat of a flip / move: every team carrier on this panel + the suit-up hop (U1) + the bar token (lobby,
## via team_beat). Idempotent: fires once per pending flip.  # WK-244c
func _swap_beat() -> void:  # WK-244c
	if not _beat_pending:  # WK-244c
		return  # WK-244c
	_beat_pending = false  # WK-244c
	_apply_kit_look()  # WK-244c
	_pop_rim()  # WK-244c (U1: now the whole-bust hop)
	team_beat.emit(slot_index)  # WK-244c

func _knob_x(team: int) -> float:  # WK-244c: RED = the left half, BLUE = the right half (the home sides)
	return 0.0 if team <= 0 else _team_track.size.x * 0.5  # WK-244c

## WK-244c: knob style + word, plate frame, bust rim colour / home side for kit_team.  # WK-244c
func _apply_kit_look() -> void:  # WK-244c
	if kit_team < 0:  # WK-244c
		return  # WK-244c
	_look_team = kit_team  # WK-244c ux U2: the panel now SHOWS the team
	_team_knob.theme_type_variation = &"TeamKnobRed" if kit_team == 0 else &"TeamKnobBlue"  # WK-244c
	_team_knob_label.text = TEAM_NAMES_244[kit_team]  # WK-244c
	for w in range(2):  # WK-244c: the chosen word sits under the knob
		(_team_words[w] as Control).visible = w != kit_team  # WK-244c
	_fade_team_words(false)  # WK-244c
	if disconnected:  # WK-244c
		_set_disc_plate()  # WK-244c
	else:  # WK-244c
		_set_joined_plate()  # WK-244c
	var mat := _bust_rim.material as ShaderMaterial  # WK-244c
	if mat != null:  # WK-244c
		mat.set_shader_parameter("team_color", Tuning.wk244_rim_color(kit_team, TEAM_COLORS_244[kit_team]))  # WK-244c: lightness-coded rim ink
		mat.set_shader_parameter("home_sign", -1.0 if kit_team == 0 else 1.0)  # WK-244c: screen-fixed (Fix 8)
	_layout_bust_rim()  # WK-244c

func _fade_team_words(animate: bool) -> void:  # WK-244c (Fix 7): READY -> the unchosen word 0.45 -> 0.20 (theme alpha x 0.44)
	var a: float = 0.44 if _ready_on else 1.0  # WK-244c
	_kill(_word_tw)  # WK-244c
	if not animate:  # WK-244c
		for w in _team_words:  # WK-244c
			(w as Control).modulate.a = a  # WK-244c
		return  # WK-244c
	_word_tw = create_tween().set_parallel(true)  # WK-244c
	for w in _team_words:  # WK-244c
		_word_tw.tween_property(w, "modulate:a", a, 0.12)  # WK-244c

## WK-244c ux U1 (docs/audit/2026-12-06_wk244c_kit3_ux.md): the "suit-up hop". The WHOLE bust (BustWell: disc + goat + pack + rim as one)
## hops, pivoted at the goat's feet (bottom-centre of the bust's drawn texture rect), never the rim alone (a scaled rim floats off a
## still goat). BustWell's scale is animated nowhere else (the idle breathe owns _bust's). Curve (wk244_suitup_pop_t 0.18 s):
## (pop, squash_y) at phase.x QUAD OUT -> rebound at phase.y SINE -> (1, 1) BACK OUT. Kill-and-retarget, never queued.  # WK-244c
func _pop_rim() -> void:  # WK-244c
	if not _bust_rim.visible:  # WK-244c
		return  # WK-244c
	_kill(_rim_tw)  # WK-244c
	var feet: Vector2 = _bust_rest + Vector2(_bust.size.x * 0.5, _bust.size.y)  # WK-244c: fallback = the bust rect's bottom-centre
	if _bust.texture != null:  # WK-244c: the keep-aspect drawn rect's bottom-centre
		var ts: Vector2 = _bust.texture.get_size()  # WK-244c
		var k: float = minf(_bust.size.x / maxf(ts.x, 1.0), _bust.size.y / maxf(ts.y, 1.0))  # WK-244c
		var dw: Vector2 = ts * k  # WK-244c
		feet = _bust_rest + Vector2(_bust.size.x * 0.5, (_bust.size.y + dw.y) * 0.5)  # WK-244c
	_well.pivot_offset = feet  # WK-244c
	var t1: float = Tuning.wk244_suitup_phase_s.x  # WK-244c
	var t2: float = maxf(Tuning.wk244_suitup_phase_s.y - t1, 0.01)  # WK-244c
	var t3: float = maxf(Tuning.wk244_suitup_pop_t - Tuning.wk244_suitup_phase_s.y, 0.01)  # WK-244c
	_rim_tw = _well.create_tween()  # WK-244c
	_rim_tw.tween_property(_well, "scale", Vector2(Tuning.wk244_suitup_pop, Tuning.wk244_suitup_squash_y), t1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)  # WK-244c
	_rim_tw.tween_property(_well, "scale", Tuning.wk244_suitup_rebound, t2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)  # WK-244c
	_rim_tw.tween_property(_well, "scale", Vector2.ONE, t3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)  # WK-244c

## WK-244c (ux Fix 8): the bust rim's rect = the bust's DRAWN texture rect (keep-aspect-centred) grown by the ring's widest extent,
## so horn tips never clip; uv_xform maps the grown rect back onto the texture. Re-run on every texture change.  # WK-244c
func _layout_bust_rim() -> void:  # WK-244c
	var on: bool = _wk244c and _look_team >= 0 and _joined and _bust.texture != null  # WK-244c (ux U2: the shown team)
	_bust_rim.visible = on  # WK-244c
	_paint_bust(on)  # WK-244c kit 3: the team pack on the bust follows every rim layout (goat change, team flip at mid-slide = the pop)
	if not on:  # WK-244c
		return  # WK-244c
	var tex: Texture2D = _bust.texture  # WK-244c
	_bust_rim.texture = tex  # WK-244c
	var ts: Vector2 = tex.get_size()  # WK-244c
	var bs: Vector2 = _bust.size  # WK-244c
	var k: float = minf(bs.x / maxf(ts.x, 1.0), bs.y / maxf(ts.y, 1.0))  # WK-244c
	var dw: Vector2 = ts * k  # WK-244c
	var pos: Vector2 = (bs - dw) * 0.5  # WK-244c
	var m: float = ceilf(Tuning.wk244_rim_ui_px + maxf(Tuning.wk244_rim_ui_home_px, Tuning.wk244_rim_ui_px) + Tuning.wk244_rim_ui_keyline_px + 3.0)  # WK-244c
	_bust_rim.position = pos - Vector2(m, m)  # WK-244c
	_bust_rim.size = dw + Vector2(2.0 * m, 2.0 * m)  # WK-244c
	var mat := _bust_rim.material as ShaderMaterial  # WK-244c
	if mat != null:  # WK-244c
		var g: Vector2 = dw + Vector2(2.0 * m, 2.0 * m)  # WK-244c
		mat.set_shader_parameter("uv_xform", Vector4(g.x / dw.x, g.y / dw.y, -m / dw.x, -m / dw.y))  # WK-244c
		mat.set_shader_parameter("rim_px", Tuning.wk244_rim_ui_px)  # WK-244c
		mat.set_shader_parameter("keyline_px", Tuning.wk244_rim_ui_keyline_px)  # WK-244c
		mat.set_shader_parameter("home_px", Tuning.wk244_rim_ui_home_px)  # WK-244c
		mat.set_shader_parameter("home_spread_deg", Tuning.wk244_rim_home_spread_deg)  # WK-244c
		mat.set_shader_parameter("keyline_color", Tuning.wk244_rim_keyline_color)  # WK-244c
		mat.set_shader_parameter("alpha_cut", Tuning.wk244_rim_alpha_cut)  # WK-244c (Fix 8: threshold the soft portrait halo at 0.5)
		mat.set_shader_parameter("dirs", Tuning.wk244_rim_dirs)  # WK-244c
		mat.set_shader_parameter("team_color", Tuning.wk244_rim_color(_look_team, TEAM_COLORS_244[_look_team]))  # WK-244c: lightness-coded rim ink
		mat.set_shader_parameter("home_sign", -1.0 if _look_team == 0 else 1.0)  # WK-244c

## WK-244c kit 3 (AD bust pass): the bust wears the team jetpack the goat wears on court (team_pack material on _bust, never on
## _bust_rim). `on` = the rim's own condition (sports + switch + a team + joined); off / Brawl / switch OFF -> no material.  # WK-244c
func _paint_bust(on: bool) -> void:  # WK-244c
	var mat: ShaderMaterial = TeamPackPaint.for_texture(_bust_skin, _look_team, _bust.texture) if on else null  # WK-244c
	_bust.material = mat  # WK-244c

## QA (eval, WK-244c kit 3): the bust's pack paint ({} = unpainted).  # WK-244c
func qa_bust_pack() -> Dictionary:  # WK-244c
	var mat := _bust.material as ShaderMaterial  # WK-244c
	if mat == null:  # WK-244c
		return {}  # WK-244c
	var mk: Texture2D = mat.get_shader_parameter("pack_mask")  # WK-244c
	return {"skin": _bust_skin, "team": _look_team, "kind": mat.get_shader_parameter("kind"),  # WK-244c
		"mask": mk.resource_path if mk != null else "", "band_a_px": mat.get_shader_parameter("band_a_px")}  # WK-244c

## WK-244c (Fix 7): a refused flip into a READY-full team: the knob travels 30 % of the way and springs back.  # WK-244c
func team_deny(dir: int) -> void:  # WK-244c
	if kit_team < 0:  # WK-244c
		return  # WK-244c
	_swap_beat()  # WK-244c ux U2: a press inside the 18 ms before the beat must not swallow it
	_kill(_knob_tw)  # WK-244c
	var home_x: float = _knob_x(kit_team)  # WK-244c
	_team_knob.position.x = home_x  # WK-244c
	var out_x: float = home_x + float(signi(dir)) * _team_track.size.x * 0.5 * Tuning.wk244_team_deny_frac  # WK-244c
	_knob_tw = _team_knob.create_tween()  # WK-244c
	_knob_tw.tween_property(_team_knob, "position:x", out_x, Tuning.wk244_team_deny_out_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)  # WK-244c
	_knob_tw.tween_property(_team_knob, "position:x", home_x, Tuning.wk244_team_deny_back_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)  # WK-244c
	deny()  # WK-244c

## WK-244c (Fix 7, CC-5.2): a press toward the team you are already on: the knob nudges into the track wall (never silently dead).
func team_nudge(dir: int) -> void:  # WK-244c
	if kit_team < 0:  # WK-244c
		return  # WK-244c
	_swap_beat()  # WK-244c ux U2: a press inside the 18 ms before the beat must not swallow it
	_kill(_knob_tw)  # WK-244c
	var home_x: float = _knob_x(kit_team)  # WK-244c
	_team_knob.position.x = home_x  # WK-244c
	_knob_tw = _team_knob.create_tween()  # WK-244c
	_knob_tw.tween_property(_team_knob, "position:x", home_x + float(signi(dir)) * Tuning.wk244_team_edge_nudge_px, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)  # WK-244c
	_knob_tw.tween_property(_team_knob, "position:x", home_x, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)  # WK-244c

## WK-244c (Fix 1): "SWITCH TO RED" on the status row while this seat's team has every seat held by READY humans ("" = clear).
func set_team_block(text: String) -> void:  # WK-244c
	if text == _team_block:  # WK-244c
		return  # WK-244c
	_team_block = text  # WK-244c
	if _joined and not _ready_on and not disconnected:  # WK-244c
		_set_status_picking()  # WK-244c

## QA (eval, WK-244c): the TEAM row / frame / rim as drawn.  # WK-244c
func qa_kit() -> Dictionary:  # WK-244c
	return {"team": kit_team, "row_visible": _team_row.visible, "knob_x": _team_knob.position.x,  # WK-244c
		"plate": str(_plate.theme_type_variation), "rim": _bust_rim.visible, "ribbon": _ribbon.visible,  # WK-244c
		"status": _status_text.text, "block": _team_block, "look_team": _look_team, "well_scale": _well.scale,  # WK-244c
		"knob_style": str(_team_knob.theme_type_variation), "knob_word": _team_knob_label.text}  # WK-244c ux U1 / U2
