extends Control
## WK-241b: the Herd Lobby SELECT BAR (docs/specs/herd_lobby_10_2026-11-21.md §0 / §5.1 / §6). One row of goat
## medallions (any roster size: the lobby instances one per goat from the roster DATA) plus one seat token per joined
## player, riding under the medallion that player is on: a browsing token hops medallion to medallion as its player
## cycles, a locked token stamps into the chocolate "taken" look. The MK8 / Smash read ("the whole herd, plus where
## everyone is") with the per-seat carousel input model unchanged.
##
## VIEW ONLY. It keeps no game state: the lobby pushes every seat (state, goat, colour, P-label) through set_seat()
## and this decides the motion from the change (+ the lobby's `how` hint). Tokens are positioned from each
## medallion's laid-out rect wherever it lives (the Row, or a SPORTS team plate inside it), after the Row has sorted,
## and stay hidden until reveal() (end of the entrance stagger), so the first frame never shows tokens at x = 0.

const S_EMPTY := "EMPTY"
const S_PICKING := "PICKING"
const S_READY := "READY"
const S_DISC := "DISCONNECTED"
const MAX_SEATS := 4

@onready var _tray: Panel = $Tray
@onready var _row: HBoxContainer = $Row
@onready var _tokens_root: Control = $Tokens
@onready var _toks: Array = [$Tokens/Tok1, $Tokens/Tok2, $Tokens/Tok3, $Tokens/Tok4]

var _medals: Array = []      # goat index -> RosterMedallion
var _seats: Array = []       # seat -> {state, goat, color, label}: what the lobby wants shown
var _shown: Array = []       # seat -> {state, goat}: what the token shows now
var _pending: Dictionary = {}   # seat -> how ("rest" | "hop" | "pop" | "auto")
var _flush_queued := false
var _revealed := false
var _dressed := false        # WK-244c: sports with the WK-244c switch: tokens wear the team dress, laid out by dressed width

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(MAX_SEATS):
		_seats.append({"state": S_EMPTY, "goat": -1, "color": Color.WHITE, "label": "P%d" % (i + 1), "team": -1})
		_shown.append({"state": S_EMPTY, "goat": -1})
		var t: Control = _toks[i]
		t.set("base_y", Tuning.herd_bar_token_top)
		t.visible = false
	_tray.visible = false
	_row.sort_children.connect(func() -> void:
		call_deferred("_relayout"))

## The container the lobby adds the medallions to (team plates RedGroup / TeamVs / BlueGroup live in it too).
func row() -> HBoxContainer:
	return _row

## Medallions indexed by goat (the lobby instanced them from the roster data and added them to row()).
func setup(medals: Array) -> void:
	_medals = medals
	call_deferred("_relayout")

## Push one seat. state = EMPTY / PICKING / READY / DISCONNECTED; how = "rest" (no motion: restored lobby, first
## frame), "hop" (step), "pop" (wrap, random spin, far jump) or "auto" (motion picked from the change: join, leave,
## lock stamp, un-ready, disconnect, reclaim, re-centre).
func set_seat(seat: int, state: String, goat: int, color: Color, label: String, how: String = "auto", team: int = -1) -> void:
	if seat < 0 or seat >= MAX_SEATS:
		return
	_seats[seat] = {"state": state, "goat": goat, "color": color, "label": label, "team": team}   # WK-244c: + team (dress)
	var prev: String = str(_pending.get(seat, ""))
	if prev == "" or prev == "auto" or how != "auto":
		_pending[seat] = how
	if not _flush_queued:
		_flush_queued = true
		call_deferred("_flush")

## A HELD direction hit the end of the row: that seat's token nudges toward it (quiet, no sound).
func end_nudge(seat: int, dir: int) -> void:
	if seat < 0 or seat >= MAX_SEATS or not _revealed:
		return
	var t: Control = _toks[seat]
	if t.visible and str(_shown[seat]["state"]) != S_EMPTY:
		t.call("nudge", dir)

## Apply every pending seat now (no deferral).
func layout_now() -> void:
	_relayout()
	_flush()

## WK-244c (ux Fix 4): dressed tokens (sports, switch on). The token row moves up wk244_token_row_lift_px so the dress clears the
## panel P-badge.
func set_dressed(on: bool) -> void:
	_dressed = on
	for t in _toks:
		(t as Control).set("base_y", Tuning.herd_bar_token_top - (Tuning.wk244_token_row_lift_px if on else 0.0))
		if not on:
			(t as Object).call("set_dress", -1)

## Hide every token until reveal() (the lobby calls this on enter, before its entrance stagger).
func hide_tokens() -> void:
	_revealed = false
	for t in _toks:
		(t as Control).visible = false

## The entrance stagger ended: tokens appear AT REST on their medallions (no hop, no pop).
func reveal() -> void:
	_revealed = true
	_relayout()
	for i in range(MAX_SEATS):
		_pending[i] = "rest"
	_flush()

## QA (eval): the seats as shown, plus each token's rest x / visibility.
func qa_tokens() -> Array:
	var out: Array = []
	for i in range(MAX_SEATS):
		var t: Control = _toks[i]
		out.append({"state": _shown[i]["state"], "goat": _shown[i]["goat"], "visible": t.visible,
			"look": t.get("look"), "x": t.position.x, "target_x": t.get("target_x"), "scale": t.scale.x})
	return out

# ------------------------------------------------------------------ layout
## Centre of goat `g`'s medallion in this bar's space, from the LAID-OUT rects (positions summed up the parent chain,
## so the entrance stagger's scale and the wiggle's rotation never shift a token). NAN.x = not placeable.
func medal_center(g: int) -> Vector2:
	if g < 0 or g >= _medals.size():
		return Vector2(NAN, NAN)
	var m: Control = _medals[g]
	if not is_instance_valid(m) or not m.is_visible_in_tree():
		return Vector2(NAN, NAN)
	var p: Vector2 = m.position + m.size * 0.5
	var n: Node = m.get_parent()
	while n != null and n != self:
		if n is Control:
			p += (n as Control).position
		n = n.get_parent()
	if n == null:
		return Vector2(NAN, NAN)
	return p

## Token rest x (left edge) per seat: the tokens on one medallion are centred under it in seat order (P1 left), each
## SeatToken min width with Tuning.herd_bar_token_gap between. NAN = not placeable (EMPTY / medallion not laid out).
func _targets() -> Array:
	var out: Array = []
	for i in range(MAX_SEATS):
		out.append(NAN)
	var by_goat: Dictionary = {}
	for i in range(MAX_SEATS):
		if str(_seats[i]["state"]) == S_EMPTY:
			continue
		var g: int = int(_seats[i]["goat"])
		if not by_goat.has(g):
			by_goat[g] = []
		(by_goat[g] as Array).append(i)
	for g in by_goat.keys():
		var c: Vector2 = medal_center(int(g))
		if is_nan(c.x):
			continue
		var seats: Array = by_goat[g]
		var w: float = (_toks[0] as Control).custom_minimum_size.x
		var dw: float = w + (Tuning.wk244_token_dress_px + Tuning.wk244_token_dress_home_px if _dressed else 0.0)   # WK-244c: dressed width
		var total: float = dw * seats.size() + Tuning.herd_bar_token_gap * (seats.size() - 1)
		var left: float = c.x - total * 0.5
		for k in range(seats.size()):
			var lead: float = 0.0   # WK-244c: the pill sits inside its dress (home side wider)
			if _dressed:
				lead = Tuning.wk244_token_dress_home_px if int(_seats[int(seats[k])].get("team", 0)) == 0 else Tuning.wk244_token_dress_px
			out[int(seats[k])] = left + k * (dw + Tuning.herd_bar_token_gap) + lead
	return out

## The tray hugs the visible medallion row (any roster size). Hidden in SPORTS (the team plates are the grouping).
func _relayout() -> void:
	var r := Rect2()
	var any := false
	var plates := false
	for c in _row.get_children():
		var cc := c as Control
		if cc == null or not cc.visible:
			continue
		if not _medals.has(cc):
			plates = true
			continue
		var rect := Rect2(_row.position + cc.position, cc.size)
		r = rect if not any else r.merge(rect)
		any = true
	_tray.visible = Tuning.herd_bar_tray_on and any and not plates
	if _tray.visible:
		var pad: float = Tuning.herd_bar_tray_pad
		_tray.position = r.position - Vector2(pad, pad)
		_tray.size = r.size + Vector2(pad, pad) * 2.0
	if not _revealed:
		return
	# a re-sort moved medallions under resting tokens: re-place them (no motion)
	var tg: Array = _targets()
	for i in range(MAX_SEATS):
		var t: Control = _toks[i]
		if t.visible and not is_nan(float(tg[i])) and absf(float(t.get("target_x")) - float(tg[i])) > 0.5:
			t.call("place", float(tg[i]))

# ------------------------------------------------------------------ apply
func _look_for(state: String) -> String:
	match state:
		S_READY:
			return "locked"
		S_DISC:
			return "disc"
	return "browse"

func _flush() -> void:
	_flush_queued = false
	if _pending.is_empty():
		return
	var tg: Array = _targets()
	for i in range(MAX_SEATS):
		if not _pending.has(i):
			continue
		var how: String = str(_pending[i])
		var want: Dictionary = _seats[i]
		var had: Dictionary = _shown[i]
		var tok: Control = _toks[i]
		var st: String = str(want["state"])
		var hst: String = str(had["state"])
		if st == S_EMPTY:
			if hst != S_EMPTY and _revealed and how != "rest" and tok.visible:
				tok.call("leave")
			else:
				tok.visible = false
			_shown[i] = {"state": S_EMPTY, "goat": -1}
			continue
		var x: float = float(tg[i])
		if _dressed:   # WK-244c: dress first (the look picks the no-shadow pill when dressed)
			tok.call("set_dress", int(want.get("team", -1)))
		tok.call("set_look", _look_for(st), want["color"], str(want["label"]))
		if not _revealed or is_nan(x):
			tok.visible = false
			if not is_nan(x):
				tok.set("target_x", x)
			_shown[i] = {"state": st, "goat": int(want["goat"])}
			continue
		if how == "rest":
			tok.call("place", x)
		elif hst == S_EMPTY:
			tok.call("join_at", x)
		else:
			if not tok.visible:
				tok.call("place", x)
			elif int(had["goat"]) != int(want["goat"]):
				var mv: String = how
				if mv != "hop" and mv != "pop":
					mv = "hop" if _adjacent(int(had["goat"]), int(want["goat"])) else "pop"
				tok.call("hop_to" if mv == "hop" else "pop_to", x)
			elif absf(float(tok.get("target_x")) - x) > 0.5:
				tok.call("slide_to", x)
			if how == "team":   # WK-244c: a team flip / move restyles the token and pops it
				tok.call("team_pop")
			if st != hst:
				if st == S_READY and hst == S_PICKING:
					tok.call("stamp")
				elif st == S_PICKING and hst == S_READY:
					tok.call("unstamp")
				elif hst == S_DISC:
					tok.call("bump")
		_shown[i] = {"state": st, "goat": int(want["goat"])}
		# tokens sharing a medallion re-centre: the OTHER seats on the old / new goat glide to their new slots
	for j in range(MAX_SEATS):
		if _pending.has(j) or str(_shown[j]["state"]) == S_EMPTY or not _revealed:
			continue
		var tj: Control = _toks[j]
		var xj: float = float(tg[j])
		if tj.visible and not is_nan(xj) and absf(float(tj.get("target_x")) - xj) > 0.5:
			tj.call("slide_to", xj)
	var animate: bool = _revealed and not _all_rest()
	_pending.clear()
	_refresh_lifts(animate)

func _all_rest() -> bool:
	for k in _pending.keys():
		if str(_pending[k]) != "rest":
			return false
	return true

## Two goats sit next to each other on the bar (one medallion pitch apart, laid out).
func _adjacent(a: int, b: int) -> bool:
	var ca: Vector2 = medal_center(a)
	var cb: Vector2 = medal_center(b)
	if is_nan(ca.x) or is_nan(cb.x):
		return false
	var pitch: float = 0.0
	if not _medals.is_empty():
		pitch = (_medals[0] as Control).size.x + float(_row.get_theme_constant("separation"))
	return absf(ca.x - cb.x) <= pitch * 1.5

## A medallion is "browsed" (lifted + ring) while a PICKING seat's token is under it; a locked one never lifts.
func _refresh_lifts(animate: bool) -> void:
	for g in range(_medals.size()):
		var on := false
		for i in range(MAX_SEATS):
			if str(_seats[i]["state"]) == S_PICKING and int(_seats[i]["goat"]) == g:
				on = true
				break
		(_medals[g] as Object).call("set_browsed", on, animate)
