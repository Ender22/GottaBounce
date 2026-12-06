extends CanvasLayer
## Match HUD (spec §3): the four corner cards (identity + 2x5 score pips + fuel bar) and the
## two-position banner system. Built from MatchHUD.tscn + assets/ui/theme.tres (Glossy Toybox:
## chunky rounded cards, chocolate outlines, oversized type — never OS-default widgets).
##
## Prime directive (Pillar 5): no persistent pixels inside the middle 60% x 60% of the screen.
## CENTER banners are only shown while gameplay is frozen / pre-round; TOP-BAND banners are the
## transient mid-combat announcer (FIRST BLOOD / TWO LEFT / SUDDEN DEATH / MATCH POINT).

const POP_IN := 0.15    # banner pop-in (spec §3)
const POP_OUT := 0.2    # banner pop-out
const TOP_QUEUE_MAX := 2

var _players: Array = []
var _cards: Array = []
var _center_tw: Tween
var _top_tw: Tween
var _top_queue: Array = []
var _top_busy := false
var _runner = null   # WK-31: the PartyMatch that owns this HUD (lives_left / lives_per_player are polled, never written)
var _sd_framed: Array = []   # WK-169c: card indices wearing the SHOWDOWN gold frame right now

@onready var _center_box: VBoxContainer = $Root/CenterC/CenterBox
@onready var _center_text: Label = $Root/CenterC/CenterBox/CenterText
@onready var _center_sub: Label = $Root/CenterC/CenterBox/CenterSub
@onready var _center_prompt: Label = $Root/CenterC/CenterBox/CenterPrompt
@onready var _top_label: Label = $Root/TopBand/TopCenter/TopBanner
@onready var _top_center: Control = $Root/TopBand/TopCenter   # WK-226b: slid sideways / lower to dodge a goat
var _wk226b_c0 := Vector2.INF   # WK-226b: TopCenter's authored position (captured on first use)
var _wk226b_off := Vector2.ZERO   # WK-226b: current dodge offset (screen px)
var _wk226b_was_vis := false   # WK-226b: the banner was on screen last frame (a new banner snaps, a running one glides)
var wk226b_log: Array = []   # WK-226b QA: [{text, off, dim}] per banner while dodged (gbplay eval reads it)
@onready var _match_panel: PanelContainer = $Root/CenterC/MatchPanel
@onready var _match_text: Label = $Root/CenterC/MatchPanel/MatchBox/MatchText
@onready var _match_sub: Label = $Root/CenterC/MatchPanel/MatchBox/MatchSub
@onready var _pops = $Root/CreditPops   # WK-25 KOCreditPop.gd (last child of Root: drawn over the cards)
@onready var _call = $Root/CallSpot   # WK-248: KickoffCall.gd - the countdown + BOUNCE! at the per-kickoff Call Spot (Tuning.wk248_on)

func setup(players: Array, colors: Array, skins: Array) -> void:
	_players = players
	_cards = [$Root/Card0, $Root/Card1, $Root/Card2, $Root/Card3]
	_runner = get_parent()   # WK-31 (PartyMatch adds the HUD as its child before calling setup)
	_call.setup(self, _runner)   # WK-248
	# WK-02: one card per REAL fighter; corners with no player are hidden (no ghost "P1" cards, and
	# no out-of-bounds colors[i]/skins[i] read when fewer than 4 fight). The roster cap
	# (MatchConfig.MAX_FIGHTERS == 4 == corner count) guarantees a 5th card is never needed.
	for i in range(_cards.size()):
		var used: bool = i < players.size()
		_cards[i].visible = used
		if used:
			var col: Color = colors[i] if i < colors.size() else Color.WHITE
			var skin: String = str(skins[i]) if i < skins.size() else "pink"
			_cards[i].setup(i, col, skin)
			_cards[i].set_corner(i < 2, i % 2 == 0)   # WK-31: tabs hang off the centre-facing edge
			_cards[i].place_in_corner(i)   # WK-216: outer edges on the CC-8.6 TV safe line (card i sits in corner i)
	# WK-169c §2.3: the gold card frame listens to the showdown (presentation only; the signals never fire with the showdown OFF)
	if not EventBus.showdown_entered.is_connected(_on_showdown_entered):  # WK-169c
		EventBus.showdown_entered.connect(_on_showdown_entered)  # WK-169c
		EventBus.showdown_step.connect(_on_showdown_step)  # WK-169c
		EventBus.showdown_exited.connect(_on_showdown_exited)  # WK-169c
		EventBus.powerup_denied.connect(_on_powerup_denied)  # WK-169c

## WK-10/WK-88 (CC-8.5): per-card NAME from PartyMatch.player_names() ("P3" / "VEX") + optional sub-tags
## from player_subtags() (goat name / "CPU").
func set_labels(labels: Array, subs: Array = []) -> void:
	for i in range(mini(labels.size(), _cards.size())):
		_cards[i].set_label(str(labels[i]), str(subs[i]) if i < subs.size() else "")

func _process(_delta: float) -> void:
	# fuel gauges + held-powerup icons track the players live (v0 spec §3 / v1_powerups §2)
	var stock_total: int = _stock_total()   # WK-31
	var wk173_goats: Array = _wk173_goat_rects() if Tuning.wk173_tab_goat_dim else []   # WK-173
	var lives: Variant = _runner.get("lives_left") if _runner != null and is_instance_valid(_runner) else null   # WK-31
	for i in range(mini(_players.size(), _cards.size())):
		var p = _players[i]
		if is_instance_valid(p):
			_cards[i].set_fuel(p.get_fuel_ratio(), p.fuel_locked)
			if p.has_method("relight_bill_state"):   # WK-99 (CD3-04b): flash the chunk a billed re-light took
				var wk99_bill: Vector2 = p.relight_bill_state()   # WK-99
				_cards[i].set_relight_bill(wk99_bill.x, wk99_bill.y)   # WK-99
			_cards[i].set_powerup(p.held_powerup)
			# WK-31 danger: the goat's transient damage_level (0/1/2) + how much of the heal countdown is left. A dead
			# goat (between a stock loss and its respawn, or eliminated) shows no danger: respawn heals it to 0 anyway.
			var dead: bool = p.is_dead()
			var lv: int = 0 if dead else int(p.damage_level)
			var heal: float = clampf(float(p.heal_time_left()) / maxf(0.01, Tuning.dmg_heal_time), 0.0, 1.0)
			_cards[i].set_danger(lv, heal)
			var left: int = int((lives as Array)[i]) if lives is Array and i < (lives as Array).size() else 0
			_cards[i].set_stocks(stock_total, left)
		_cards[i].wk173_dim_tabs(wk173_goats, _delta)   # WK-173: sticker / stock tab fade while a goat is under them
	for fi in _sd_framed:   # WK-169c: the holder glint tracks the golden tank frame by frame (read-only poll)
		var fp = _players[fi] if fi < _players.size() else null  # WK-169c
		_cards[fi].set_showdown_holder(is_instance_valid(fp) and PowerupSystem.golden_tank_active(fp))  # WK-169c
	if Tuning.wk226b_banner_dodge:   # WK-226b (3)
		_wk226b_dodge_top(_delta)   # WK-226b

## WK-226b (3): the top-band banner (SHOWDOWN!, TWO LEFT!, ...) never hides an on-screen goat. If its rect (+ wk226b_banner_pad)
## covers a living goat's body it slides sideways (nearest clear spot, same side as it already sits, between the two top cards and
## the screen edges), else sits lower (up to wk226b_banner_max_dy), else dims to wk226b_banner_dim_a. A new banner snaps to its spot;
## a running one glides (wk226b_banner_rate). Off-screen goats are ignored (they are not hidden).
func _wk226b_dodge_top(delta: float) -> void:   # WK-226b
	if _wk226b_c0 == Vector2.INF:   # WK-226b
		_wk226b_c0 = _top_center.position   # WK-226b
	var vis: bool = _top_label.visible   # WK-226b
	var target := Vector2.ZERO   # WK-226b
	var dim := false   # WK-226b
	if vis:   # WK-226b
		var pad: float = Tuning.wk226b_banner_pad   # WK-226b
		var r0 := Rect2(_top_center.get_parent().get_global_rect().position + _wk226b_c0 + _top_label.position, _top_label.size)   # WK-226b
		r0 = r0.grow_individual(r0.size.x * 0.1 + pad, r0.size.y * 0.1 + pad, r0.size.x * 0.1 + pad, r0.size.y * 0.1 + pad)   # WK-226b: the pop-out scales to 1.2 about the centre
		var vw: float = get_viewport().get_visible_rect().size.x   # WK-226b
		var goats: Array = []   # WK-226b: the WK-173 body rects (radius x 1.15) grown to the drawn goat (horns, jetpack, rings ~ x 1.7)
		for g in _wk173_goat_rects():   # WK-226b
			goats.append((g as Rect2).grow((g as Rect2).size.x * 0.25))   # WK-226b
		var blocks: Array = []   # WK-226b: the top cards (corners 0 / 1)
		for i in [0, 1]:   # WK-226b
			var cr: Rect2 = card_rect(i)   # WK-226b
			if cr.size.x > 0.0:   # WK-226b
				blocks.append(cr)   # WK-226b
		if Tuning.wk248_on:   # WK-248 §3.7: from COUNTDOWN until GO + 1.0 the spawn blooms are blocks too (same slide / lower / dim dodge)
			blocks.append_array(_call.kz_block_rects())   # WK-248
		var clear := func(off: Vector2) -> bool:   # WK-226b
			var r: Rect2 = Rect2(r0.position + off, r0.size)   # WK-226b
			if r.position.x < 0.0 or r.end.x > vw:   # WK-226b
				return false   # WK-226b
			for g in goats:   # WK-226b
				if r.intersects(g):   # WK-226b
					return false   # WK-226b
			for c in blocks:   # WK-226b
				if r.intersects(c):   # WK-226b
					return false   # WK-226b
			return true   # WK-226b
		if not clear.call(Vector2.ZERO):   # WK-226b
			var side: float = signf(_wk226b_off.x) if _wk226b_was_vis and absf(_wk226b_off.x) > 1.0 else 0.0   # WK-226b: keep the side
			if side == 0.0:   # WK-226b: away from the blocking goat(s)
				var gx := 0.0   # WK-226b
				for g in goats:   # WK-226b
					if (g as Rect2).intersects(r0):   # WK-226b
						gx += (g as Rect2).get_center().x - r0.get_center().x   # WK-226b
				side = -1.0 if gx > 0.0 else 1.0   # WK-226b
			var step: float = maxf(Tuning.wk226b_banner_step, 4.0)   # WK-226b
			var found := false   # WK-226b
			var kept: bool = _wk226b_was_vis and absf(_wk226b_off.x) > 1.0   # WK-226b: a running banner keeps its side while it has room
			var order: Array = [[side], [-side]] if kept else [[side, -side]]   # WK-226b: else nearest first on either side
			for sides in order:   # WK-226b
				for k in range(1, int(vw / step) + 1):   # WK-226b
					for s in sides:   # WK-226b
						var o: Vector2 = Vector2(float(s) * step * float(k), 0.0)   # WK-226b
						if clear.call(o):   # WK-226b
							target = o   # WK-226b
							found = true   # WK-226b
							break   # WK-226b
					if found:   # WK-226b
						break   # WK-226b
				if found:   # WK-226b
					break   # WK-226b
			if not found:   # WK-226b: sit lower
				for k in range(1, int(Tuning.wk226b_banner_max_dy / step) + 1):   # WK-226b
					var o := Vector2(0.0, step * float(k))   # WK-226b
					if clear.call(o):   # WK-226b
						target = o   # WK-226b
						found = true   # WK-226b
						break   # WK-226b
			if not found:   # WK-226b: nowhere clear -> stay put and dim
				target = _wk226b_off if _wk226b_was_vis else Vector2.ZERO   # WK-226b
				dim = true   # WK-226b
			if target != Vector2.ZERO or dim:   # WK-226b QA log
				wk226b_log.append({"text": _top_label.text, "off": [snappedf(target.x, 1.0), snappedf(target.y, 1.0)], "dim": dim})   # WK-226b
				if wk226b_log.size() > 64:   # WK-226b
					wk226b_log.pop_front()   # WK-226b
	if vis and not _wk226b_was_vis:   # WK-226b: a new banner pops in at its spot
		_wk226b_off = target   # WK-226b
	else:   # WK-226b
		_wk226b_off = _wk226b_off.lerp(target, 1.0 - exp(-Tuning.wk226b_banner_rate * delta))   # WK-226b
	if not vis:   # WK-226b
		_wk226b_off = Vector2.ZERO   # WK-226b
	_top_center.position = _wk226b_c0 + _wk226b_off   # WK-226b
	_top_label.self_modulate.a = Tuning.wk226b_banner_dim_a if dim else 1.0   # WK-226b
	_wk226b_was_vis = vis   # WK-226b

func _exit_tree() -> void:  # WK-169c
	for pair in [[EventBus.showdown_entered, _on_showdown_entered], [EventBus.showdown_step, _on_showdown_step],  # WK-169c
			[EventBus.showdown_exited, _on_showdown_exited], [EventBus.powerup_denied, _on_powerup_denied]]:  # WK-169c
		if (pair[0] as Signal).is_connected(pair[1]):  # WK-169c
			(pair[0] as Signal).disconnect(pair[1])  # WK-169c

## WK-169c §2.3: exactly the two fighters' cards get the gold frame (ghost cards never).
func _on_showdown_entered(fighters) -> void:  # WK-169c
	_sd_framed.clear()  # WK-169c
	for f in fighters:  # WK-169c
		var i: int = int(f)  # WK-169c
		if i >= 0 and i < _cards.size() and _cards[i].visible:  # WK-169c
			_cards[i].set_showdown_frame(true)  # WK-169c
			_sd_framed.append(i)  # WK-169c

func _on_showdown_step(step) -> void:  # WK-169c
	if int(step) <= 1:  # WK-169c: step 1 is the entry pop
		return  # WK-169c
	for i in _sd_framed:  # WK-169c
		_cards[i].showdown_frame_pulse()  # WK-169c

func _on_showdown_exited(_reason) -> void:  # WK-169c
	for i in _sd_framed:  # WK-169c
		_cards[i].set_showdown_frame(false)  # WK-169c
	_sd_framed.clear()  # WK-169c

## WK-169c §2.8 (c): the held slot on the card shakes for 0.3 s when a held Unlimited Boost is refused mid golden tank.
func _on_powerup_denied(player, _id) -> void:  # WK-169c
	var i: int = _players.find(player)  # WK-169c
	if i < 0 or i >= _cards.size():  # WK-169c
		return  # WK-169c
	var slot: Control = _cards[i].get_node_or_null("Margin/VBox/IdentityRow/PowerupSlot")  # WK-169c
	if slot == null or not slot.visible:  # WK-169c
		return  # WK-169c
	slot.pivot_offset = slot.size * 0.5  # WK-169c
	var tw := slot.create_tween()  # WK-169c: rotation wobble (the slot sits in an HBox, so no position shake)
	for k in range(6):  # WK-169c
		tw.tween_property(slot, "rotation", deg_to_rad(14.0 if k % 2 == 0 else -14.0) * (1.0 - float(k) / 6.0), 0.05)  # WK-169c
	tw.tween_property(slot, "rotation", 0.0, 0.0)  # WK-169c

## WK-169c QA: card indices wearing the gold frame.
func wk169c_framed() -> Array:  # WK-169c
	return _sd_framed.duplicate()  # WK-169c

## WK-173 (CD5-06): screen rects of every living goat (body radius x 1.15 for horns / jet flame), same rule as WK-156's legend.
func _wk173_goat_rects() -> Array:  # WK-173
	var out: Array = []  # WK-173
	for p in _players:  # WK-173
		if not (p is Node2D) or not is_instance_valid(p) or not (p as Node2D).is_visible_in_tree():  # WK-173
			continue  # WK-173
		if p.has_method("is_dead") and bool(p.call("is_dead")):  # WK-173
			continue  # WK-173
		var xf: Transform2D = (p as Node2D).get_global_transform_with_canvas()  # WK-173
		var rv: Variant = p.get("_radius")  # WK-173
		var rr: float = (float(rv) if rv != null else 44.0) * 1.15 * xf.get_scale().x  # WK-173
		out.append(Rect2(xf.origin - Vector2(rr, rr), Vector2(rr, rr) * 2.0))  # WK-173
	return out  # WK-173

## WK-31: RULES LIVES when the stock row should show (>= hud_stocks_min_lives and <= hud_stocks_max_lives), else 0.
func _stock_total() -> int:
	if _runner == null or not is_instance_valid(_runner):
		return 0
	var lpp: int = int(_runner.get("lives_per_player")) if _runner.get("lives_per_player") != null else 1
	return lpp if lpp >= Tuning.hud_stocks_min_lives and lpp <= Tuning.hud_stocks_max_lives else 0

func set_dead(i: int, dead: bool) -> void:
	if i >= 0 and i < _cards.size():
		_cards[i].set_dead(dead)

## WK-37 ghost goats: card i shows the ghost head (+ the puff ring when `ring`). Off = back to the skull/alive look via
## set_dead. Presentation only (GhostDirector calls these).
func set_ghost(i: int, on: bool, ring: bool) -> void:
	if i >= 0 and i < _cards.size() and _cards[i].has_method("set_ghost"):
		_cards[i].set_ghost(on, ring)

func set_ghost_ring(i: int, frac: float, hushed: bool, spent: bool) -> void:
	if i >= 0 and i < _cards.size() and _cards[i].has_method("set_ghost_ring"):
		_cards[i].set_ghost_ring(frac, hushed, spent)

## WK-37: card i's screen rect (the ghost legend sits beside it). Empty Rect2 for an unused corner.
func card_rect(i: int) -> Rect2:
	if i >= 0 and i < _cards.size() and _cards[i].visible:
		return _cards[i].hud_rect()   # WK-31: includes a visible stock tab / danger sticker
	return Rect2()

func reset_scores() -> void:
	for c in _cards:
		c.set_score(0)
		c.set_dead(false)
	if _pops != null:
		_pops.clear()

## WK-25 KO credit pop (audit D-02): a transient "+1" / "OOPS!" / "−1" chip that flies from the KO edge blast into
## card `card_idx` (killer for "+1", victim otherwise). kind: "plus" | "oops" | "minus". loc =
## KOEdgeBlast.locate(victim). Shows the CHANGE only, never a total (owner 2026-07-16: no persistent combat score).
func credit_pop(card_idx: int, kind: String, text: String, color: Color, loc: Dictionary, meta: Dictionary = {}) -> void:
	if _pops == null or card_idx < 0 or card_idx >= _cards.size() or not _cards[card_idx].visible:
		return
	var m := meta.duplicate()
	m["card"] = card_idx
	_pops.pop(kind, _cards[card_idx], text, color, loc, m)

## QA: the credit-pop log (KOCreditPop.pops) — gbplay eval reads this.
func credit_pops() -> Array:
	return _pops.pops if _pops != null else []

## ROUND_END: every card animates its pips toward the new truth, tick-tick (spec §1).
func animate_scores(new_scores: Array) -> void:
	for i in range(mini(new_scores.size(), _cards.size())):
		_cards[i].animate_score(int(new_scores[i]))

## CENTER banner (allowed only while frozen / pre-round). hold < 0 = sticky (MATCH_END).
func show_center(text: String, color: Color, hold: float, sub := "") -> void:
	if Tuning.wk248_on and _runner != null and is_instance_valid(_runner) and _wk248_routes(text):   # WK-248: 3 / 2 / 1 + BOUNCE!
		hide_center()   # WK-248: whatever the CenterBox held (TIEBREAKER!) is replaced, as the "3" used to replace it
		if text == "BOUNCE!":   # WK-248
			_call.show_call(text, PlayerIdentity.text_on_dark(color))   # WK-248
		else:   # WK-248
			_call.show_digit(text)   # WK-248
		return   # WK-248
	_center_prompt.visible = false
	_center_text.text = text
	_center_text.add_theme_color_override("font_color", PlayerIdentity.text_on_dark(color))   # WK-241e F1: goat-colour fill inside the chocolate outline (no plate); the deep goats are lifted, every other banner colour is already >= the floor
	_center_sub.text = sub
	_center_sub.visible = sub != ""
	if _center_tw != null and _center_tw.is_valid():
		_center_tw.kill()
	_center_box.visible = true
	_center_box.modulate.a = 1.0
	_center_box.reset_size()
	_center_box.pivot_offset = _center_box.size * 0.5
	_center_box.scale = Vector2(0.3, 0.3)
	_center_tw = create_tween()
	_center_tw.tween_property(_center_box, "scale", Vector2.ONE, POP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hold >= 0.0:
		_center_tw.tween_interval(hold)
		_center_tw.tween_property(_center_box, "modulate:a", 0.0, POP_OUT)
		_center_tw.parallel().tween_property(_center_box, "scale", Vector2(1.25, 1.25), POP_OUT)
		_center_tw.tween_callback(hide_center)

func hide_center() -> void:
	if _center_tw != null and _center_tw.is_valid():
		_center_tw.kill()
	_center_box.visible = false
	_center_box.modulate.a = 1.0
	_center_box.scale = Vector2.ONE
	_center_prompt.visible = false
	_match_panel.visible = false

## MATCH_END (lethality spec §7): banner + scoreline on the chunky backing panel
## (MatchPanel in MatchHUD.tscn, MatchEndPanel theme variation) — legible over ANY frozen chaos.
## BRAWL routes match-end to VictoryScreen (with real focusable buttons); this panel is the
## Sports/Trials backing that PartyMatch tops with show_match_buttons.
## The panel outline takes the winner's color.
func show_match_end(text: String, color: Color, scoreline: String) -> void:
	hide_center()
	_match_text.text = text
	_match_text.add_theme_color_override("font_color", PlayerIdentity.text_on_dark(color))   # WK-241e F1 (the panel border keeps the true colour)
	_match_sub.text = scoreline
	var sb := _match_panel.get_theme_stylebox("panel")
	if sb is StyleBoxFlat:
		var sb2: StyleBoxFlat = sb.duplicate()
		sb2.border_color = color
		_match_panel.add_theme_stylebox_override("panel", sb2)
	_match_panel.visible = true
	_match_panel.modulate.a = 1.0
	_match_panel.reset_size()
	_match_panel.pivot_offset = _match_panel.size * 0.5
	_match_panel.scale = Vector2(0.3, 0.3)
	var tw := create_tween()
	tw.tween_property(_match_panel, "scale", Vector2.ONE, POP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## TOP-BAND banner (upper 15%, mid-combat — never blocks the fight). One at a time; later
## banners queue (max 2, oldest dropped — spec §3).
func show_top(text: String, color: Color, hold: float) -> void:
	if _top_busy:
		if _top_queue.size() >= TOP_QUEUE_MAX:
			_top_queue.pop_front()
		_top_queue.append([text, color, hold])
		return
	_run_top(text, color, hold)

func _run_top(text: String, color: Color, hold: float) -> void:
	_top_busy = true
	_top_label.text = text
	_top_label.add_theme_color_override("font_color", PlayerIdentity.text_on_dark(color, Tuning.herd_arena_text_min_l))   # WK-241e F1: FIRST BLOOD! etc. drawn straight over the arena; MOPE indigo was unreadable on the night nebula
	_top_label.visible = true
	_top_label.modulate.a = 1.0
	_top_label.reset_size()
	_top_label.pivot_offset = _top_label.size * 0.5
	_top_label.scale = Vector2(0.3, 0.3)
	if _top_tw != null and _top_tw.is_valid():
		_top_tw.kill()
	_top_tw = create_tween()
	_top_tw.tween_property(_top_label, "scale", Vector2.ONE, POP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_top_tw.tween_interval(hold)
	_top_tw.tween_property(_top_label, "modulate:a", 0.0, POP_OUT)
	_top_tw.parallel().tween_property(_top_label, "scale", Vector2(1.2, 1.2), POP_OUT)
	_top_tw.tween_callback(_top_done)

## WK-41: the stage is over — drop any in-flight / queued top-band announcer line (TWO LEFT!, FIRST BLOOD!) so it
## never sits on top of the STAGE_END banner or leaks into the score screen. Called only on the BRAWL ceremony path.
func clear_top() -> void:
	if _top_tw != null and _top_tw.is_valid():
		_top_tw.kill()
	_top_queue.clear()
	_top_label.visible = false
	_top_busy = false

## QA overlay audit (WK-41): is a banner actually on screen this frame?
func center_showing() -> bool:
	return _center_box.visible and _center_box.modulate.a > 0.02

func top_showing() -> bool:
	return _top_label.visible and _top_label.modulate.a > 0.02

func _top_done() -> void:
	_top_label.visible = false
	_top_busy = false
	if _top_queue.size() > 0:
		var next: Array = _top_queue.pop_front()
		_run_top(next[0], next[1], next[2])

# ------------------------------------------------------------------ WK-248 the Call Spot's HUD inputs (spec §3.7)
## WK-248: the countdown digits (state COUNTDOWN) and the BOUNCE! call go to the Call Spot; every other centre banner keeps CenterBox.
func _wk248_routes(text: String) -> bool:   # WK-248
	return text == "BOUNCE!" or (str(_runner.get("state")) == "COUNTDOWN" and text.is_valid_int())   # WK-248

## WK-248 (KickoffCall input): legal = the TV safe rect, blocks = the corner cards (+ a showing legend's chips), x = the screen centre,
## rail = the top-centre band between the top cards (the stamp fallback; never fires on a shipped arena).
func wk248_layout() -> Dictionary:   # WK-248
	var vs: Vector2 = get_viewport().get_visible_rect().size   # WK-248
	var inset: Vector2 = Tuning.tv_safe_inset(vs)   # WK-248
	var blocks: Array = []   # WK-248
	for i in range(4):   # WK-248
		var cr: Rect2 = card_rect(i)   # WK-248
		if cr.size.x > 0.0:   # WK-248
			blocks.append(cr)   # WK-248
	var lg: Variant = _runner.get("_legend") if _runner != null else null   # WK-248
	if lg is Node and is_instance_valid(lg) and (lg as CanvasLayer).visible and lg.has_method("wk243_block_rects"):   # WK-248
		blocks.append_array(lg.wk243_block_rects())   # WK-248
	return {"legal": Rect2(inset, vs - inset * 2.0), "blocks": blocks, "x": vs.x * 0.5,   # WK-248
		"rail": Rect2(vs.x * 0.5 - 203.5, inset.y, 407.0, 92.0)}   # WK-248

func wk248_call_word() -> String:   # WK-248
	return "BOUNCE!"   # WK-248

func wk248_format() -> String:   # WK-248
	return "ffa%d" % _players.size()   # WK-248

## WK-248 QA: the other kickoff-HUD rects this frame ([name, Rect2, effective alpha]): the top banner, the legend chips, CenterBox.
func wk248_hud_rects() -> Array:   # WK-248
	var out: Array = []   # WK-248
	if _top_label.visible:   # WK-248
		out.append(["TopBanner", _top_label.get_global_transform() * Rect2(Vector2.ZERO, _top_label.size), _top_label.modulate.a * _top_label.self_modulate.a])   # WK-248
	if _center_box.visible:   # WK-248 (the OFF arm's countdown / BOUNCE!)
		out.append(["CenterBox", _center_box.get_global_transform() * Rect2(Vector2.ZERO, _center_box.size), _center_box.modulate.a])   # WK-248
	var lg: Variant = _runner.get("_legend") if _runner != null else null   # WK-248
	if lg is Node and is_instance_valid(lg) and lg.has_method("wk248_chip_rects"):   # WK-248
		out.append_array(lg.wk248_chip_rects())   # WK-248
	return out   # WK-248

## WK-248 QA readout (spec §7.4).
func wk248_kz() -> Dictionary:   # WK-248
	return _call.wk248_kz()   # WK-248

var wk248_log: Array:   # WK-248
	get:
		return _call.wk248_log if _call != null else []
