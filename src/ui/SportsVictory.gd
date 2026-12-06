extends CanvasLayer
## WK-111 (WK-98 SP-09) SPORTS END SCREEN — the Rocketball / Dropshot sibling of the Brawl VictoryScreen, built
## from the same parts so both modes read as one game: the scrim, the gold victory rays (team-tinted here), the
## goat bust slam + chocolate name ribbon, the MatchEndPanel tray with the row recipe, confetti (team palette),
## and the same REMATCH / CHANGE COURT / CHANGE SETUP / QUIT TO MENU focus row (WK-203: CHANGE COURT) behind a MenuInputGate (WK-11 / CC-10.2: fresh
## presses only, arm >= Tuning.end_screen_arm; an early accept fast-forwards the choreography and never arms).
## No hold-to-confirm: Pause is the only screen that holds (CC-7.1); here first B focuses QUIT, second B takes it.
##
## Layout (1080p): the WINNING TEAM's goats hop on the left over team-tinted rays, "RED WINS!" above them, an MVP
## chip on the MVP's bust; the right tray has the final score plate, a per-player stat table (winners first; the
## column leader in gold; zeros dimmed) and two match facts (longest rally, winning goal). Data comes from
## SportsMode.match_stats(); SportsHUD presents it at match end and relays the three signals.
##
## WK-35 Toybox panel kit B: the tray is the match flow's cream ToyPanel (no navy), headed by the final score as two
## team-colour halves (ToyIdPill fills, white type); rows are ToyRow wells — the winning team's in a team-tinted well,
## the MVP's in the gold ToyRowWinner well — with goat-colour identity pills (WK-34 F1), chocolate stat numbers and
## the column leader on a gold ToyStatLead pill (gold TEXT on cream would be ~1.1:1). Chocolate scrim; confetti and
## the focus-row pulse come from ToyKit (shared with the Brawl VictoryScreen).
##
## WK-139 (UX4-06/UX4-21): the Brawl / Sports / Trials end screens share one button kit (full-opacity cream unfocused
## buttons via FocusRow + the "A Select · B Quit" glyph footer). Polish: OWN GOALS is a one-line header, an own goal
## never gets the gold leader pill (it is not praise), BOTH teams' rows carry their team tint (the losers' lighter),
## and the live court behind is dimmed harder (Tuning.sports_victory_scrim_alpha; dark courts kept goats readable).
##
## WK-187 (CD6-05, CC-10.2): the Brawl VictoryScreen's mash guard - the row arms Tuning.end_screen_read_time after the
## screen settles (stat count-up + MVP stamp done, or a deliberate fast-forward), accept presses need the quiet gap
## (MenuInputGate.accept_quiet_gap: a mash neither fast-forwards nor takes REMATCH), and the hidden row + footer pop in
## as it arms (the visible "ready" beat).

signal rematch_pressed
signal arena_pressed   # WK-203: CHANGE COURT (straight to court select, lobby + READY untouched)
signal setup_pressed
signal menu_pressed

const ToyKit := preload("res://src/ui/ToyKit.gd")
const FocusRow := preload("res://src/ui/FocusRow.gd")   # WK-14: one focus look (CC-5.1)
const GoatFade := preload("res://src/ui/WorldGoatFade.gd")   # WK-187 ux FIX 4: the frozen world goats fade out
const TeamPackPaint := preload("res://src/ui/TeamPackPaint.gd")   # WK-244c kit 3: busts / row heads wear the team jetpack
const GOLD := Color("#ffd23f")
const CREAM := Color(1.0, 0.97, 0.9)
const TRAY_IN := 0.50 + 0.28   # s from present() to the tray landing (rows fade + count from then)
const ROW_STAGGER := 0.10
const COUNT_TIME := 0.45
const HOP_HEIGHT := 46.0       # px the celebrating busts jump
const RAYS_PATH := "res://assets/ui/victory_rays.png"
const ZERO_ALPHA := 0.4        # a 0 stat recedes so the real numbers pop
const BUST_REST_Y := 0.0       # the Bust's y inside its slot (scene offset_top)
const COL_MIN_W := 84.0        # stat column floor (px); a wider header widens its column (WK-139: 92 -> 84, OWN GOALS is one line)
# 2V2: two busts side by side; 1V1: one bigger bust. [position, scale] of the slots by winner count.
const SLOT_LAYOUT := {
	1: [[Vector2(205.0, 250.0), 1.18]],
	2: [[Vector2(30.0, 290.0), 1.0], [Vector2(450.0, 290.0), 1.0]],
}

@onready var _root: Control = $Root
@onready var _scrim: ColorRect = $Root/Scrim
@onready var _fx: Node2D = $Root/FX
@onready var _rays: TextureRect = $Root/Rays
@onready var _team: Control = $Root/Team
@onready var _slot_tpl: Control = $Root/Team/Slot0
@onready var _winner_l: Label = $Root/WinnerL
@onready var _tray: PanelContainer = $Root/TrayArea/TrayCenter/Tray
@onready var _half_a: PanelContainer = $Root/TrayArea/TrayCenter/Tray/Box/ScoreC/ScoreLine/HalfA
@onready var _half_b: PanelContainer = $Root/TrayArea/TrayCenter/Tray/Box/ScoreC/ScoreLine/HalfB
@onready var _name_a: Label = $Root/TrayArea/TrayCenter/Tray/Box/ScoreC/ScoreLine/HalfA/Box/NameA
@onready var _score_a: Label = $Root/TrayArea/TrayCenter/Tray/Box/ScoreC/ScoreLine/HalfA/Box/ScoreA
@onready var _score_b: Label = $Root/TrayArea/TrayCenter/Tray/Box/ScoreC/ScoreLine/HalfB/Box/ScoreB
@onready var _name_b: Label = $Root/TrayArea/TrayCenter/Tray/Box/ScoreC/ScoreLine/HalfB/Box/NameB
@onready var _headers: Array = [
	$Root/TrayArea/TrayCenter/Tray/Box/Header/HeadBox/H0, $Root/TrayArea/TrayCenter/Tray/Box/Header/HeadBox/H1,
	$Root/TrayArea/TrayCenter/Tray/Box/Header/HeadBox/H2, $Root/TrayArea/TrayCenter/Tray/Box/Header/HeadBox/H3,
	$Root/TrayArea/TrayCenter/Tray/Box/Header/HeadBox/H4]
@onready var _rows_box: VBoxContainer = $Root/TrayArea/TrayCenter/Tray/Box/Rows
@onready var _row_tpl: PanelContainer = $Root/TrayArea/TrayCenter/Tray/Box/Rows/RowTemplate
@onready var _team_row_tpl: PanelContainer = $Root/TrayArea/TrayCenter/Tray/Box/Rows/TeamRowTemplate   # WK-192
@onready var _rally_p: PanelContainer = $Root/TrayArea/TrayCenter/Tray/Box/Facts/RallyP
@onready var _rally_l: Label = $Root/TrayArea/TrayCenter/Tray/Box/Facts/RallyP/RallyL
@onready var _wingoal_p: PanelContainer = $Root/TrayArea/TrayCenter/Tray/Box/Facts/WinGoalP
@onready var _wingoal_l: Label = $Root/TrayArea/TrayCenter/Tray/Box/Facts/WinGoalP/WinGoalL
@onready var _prompts: VBoxContainer = $Root/PromptArea   # WK-139: the button row + its glyph footer fade as one
@onready var _btns: Array = [$Root/PromptArea/Prompts/BtnRematch, $Root/PromptArea/Prompts/BtnArena,   # WK-203
	$Root/PromptArea/Prompts/BtnSetup, $Root/PromptArea/Prompts/BtnQuit]

var _live := false
var _armed := false
var _t := 0.0
var _focus := 0
var _tweens: Array = []
var _slots: Array = []         # [{root, bust, shadow, name_l, mvp, rest_y}] for the winners on show
var _counts: Array = []        # [{label, to}] stat cells to count up (and land on fast-forward)
var _rows: Array = []          # built row PanelContainers (slide-in + fast-forward)
var _tray_rest_x := 0.0
var _pulse: Tween
var _ff_done := false
var _row_shown := false        # WK-187: the REMATCH row + footer popped in (the row goes live with it)
# WK-187: screen-time (_t) arm moment = settle + read time. The gate's real-time arm is a floor on top: a frame hitch
# advances wall clock but not the tweens, so the row must never go live before the tally has really played on screen.
var _arm_t := 0.0
var _settle_t := 0.0           # WK-187 ux FIX 3: screen time the choreography settles (natural end, or the fast-forward)
var _early_armed := false      # WK-187 ux FIX 3: a deliberate press already pulled the row in
var _click_msec := -100000     # WK-187 ux FIX 2: last row sound (one when the press and the pop coincide)
var clicks := 0                # QA: row sounds this screen played (early press + row live); WK-199: ui_card_flip, was ui_click
var _goat_fade: Node           # WK-187 ux FIX 4: WorldGoatFade
var _palette: Array = [GOLD]
var _col_w: Array = []         # per visible stat column width (px), header-driven
var qa_points: Array = []      # WK-192 QA: [{team, kind: "player"|"team", name, value}] = the POINTS / GOALS column as shown
var _gate: MenuInputGate

func _ready() -> void:
	visible = false
	_gate = MenuInputGate.new()
	_gate.name = "InputGate"
	add_child(_gate)
	_goat_fade = GoatFade.new()
	_goat_fade.name = "GoatFade"
	add_child(_goat_fade)
	_gate.verb.connect(_on_verb)
	_gate.early.connect(_on_early)
	_prompts.modulate.a = 0.0
	for i in range(_btns.size()):
		var idx := i
		(_btns[i] as Button).pressed.connect(func() -> void:
			if _armed and _gate.mouse_may_act():
				_activate(idx))
	_slot_tpl.visible = false
	_scrim.color.a = Tuning.sports_victory_scrim_alpha   # WK-139 (UX4-21)

func is_live() -> bool:
	return _live

## QA: true once the button row accepts presses.
func is_armed() -> bool:
	return _armed

## data = SportsMode.match_stats(): {sport, scores:[a,b], win_team, team_names, team_colors, rows:[{idx, team, name,
## sub, color, skin, human, goals, assists, own_goals, saves, touches, power, rating}], mvp, longest_rally:{secs,
## touches}, winning_goal:{scorer_name, assist_name, own_goal}, goal_word, uncredited:[a, b], uncredited_label}.
func present(data: Dictionary) -> void:
	visible = true
	_live = true
	_armed = false
	_ff_done = false
	_row_shown = false
	_t = 0.0
	_focus = 0
	_kill_tweens()
	_counts.clear()
	_rows.clear()
	var win: int = clampi(int(data.get("win_team", 0)), 0, 1)
	var names: Array = data.get("team_names", ["RED", "BLUE"])
	var cols: Array = data.get("team_colors", [Color("#ff4b6a"), Color("#3fa9ff")])
	var tcol: Color = cols[win]
	var lcol: Color = cols[1 - win]   # WK-139: the losing team keeps its own (lighter) tint
	var sport: String = str(data.get("sport", "soccer"))
	var rows: Array = data.get("rows", [])
	var mvp: int = int(data.get("mvp", -1))
	_palette = [tcol, tcol.lightened(0.35), tcol.lightened(0.6), GOLD, CREAM]
	# --- headline + team-tinted rays ---
	_winner_l.text = "%s WINS!" % str(names[win])
	_winner_l.add_theme_color_override("font_color", tcol.lerp(Color.WHITE, 0.08))
	if ResourceLoader.exists(RAYS_PATH):
		_rays.texture = load(RAYS_PATH)
	# team-colour rays via the scene's luminance-tint shader (a modulate turns gold x blue into olive)
	var rm := _rays.material as ShaderMaterial
	if rm != null:
		rm.set_shader_parameter("team", tcol)
	_rays.rotation = 0.0
	# --- the winning team's goats (MVP first) ---
	var winners: Array = []
	for r in rows:
		if int((r as Dictionary).get("team", -1)) == win:
			winners.append(r)
	winners.sort_custom(func(a, b) -> bool:
		var am: bool = int(a["idx"]) == mvp
		var bm: bool = int(b["idx"]) == mvp
		if am != bm:
			return am
		return int(a["rating"]) > int(b["rating"]))
	_build_slots(winners, mvp, tcol)
	# --- score header: [RED 6] — [4 BLUE] as two team-colour halves (WK-35: colour is the fill, white type) ---
	var sc: Array = data.get("scores", [0, 0])
	_name_a.text = str(names[0])
	_name_b.text = str(names[1])
	_score_a.text = str(int(sc[0]))
	_score_b.text = str(int(sc[1]))
	ToyKit.fill_panel(_half_a, cols[0])
	ToyKit.fill_panel(_half_b, cols[1])
	_score_a.add_theme_font_size_override("font_size", 72 if win == 0 else 56)
	_score_b.add_theme_font_size_override("font_size", 72 if win == 1 else 56)
	# --- stat table ---
	var team_size: int = maxi(winners.size(), rows.size() - winners.size())
	var columns: Array = _columns(sport, team_size, str(data.get("goal_word", "GOAL!")))
	_col_w.clear()
	for i in range(_headers.size()):
		var h: Label = _headers[i]
		h.visible = i < columns.size()
		if h.visible:
			h.text = str((columns[i] as Dictionary)["title"])
			# each column is as wide as its header (TOUCHES is wider than the cell floor), header + cells alike
			h.custom_minimum_size.x = 0.0
			_col_w.append(maxf(COL_MIN_W, ceilf(h.get_combined_minimum_size().x)))
			h.custom_minimum_size.x = float(_col_w[i])
	var leaders: Array = []
	for c in columns:
		var best := 0
		for r in rows:
			best = maxi(best, int((r as Dictionary).get(str((c as Dictionary)["key"]), 0)))
		leaders.append(best)
	for c in _rows_box.get_children():
		if c != _row_tpl and c != _team_row_tpl:
			c.queue_free()
	_team_row_tpl.visible = false
	qa_points.clear()
	var ordered: Array = rows.duplicate()
	ordered.sort_custom(func(a, b):
		var aw: int = int(int(a["team"]) == win)
		var bw: int = int(int(b["team"]) == win)
		if aw != bw:
			return aw > bw
		if int(a["rating"]) != int(b["rating"]):
			return int(a["rating"]) > int(b["rating"])
		return int(a["idx"]) < int(b["idx"]))
	# WK-192: each team's player rows, then (if any) its OPPONENT ERRORS row, so every team's POINTS / GOALS column sums
	# to its score (soccer own goals and rallies the scoring team never touched are nobody's goal on that team).
	var unc: Array = data.get("uncredited", [0, 0])
	var unc_label: String = str(data.get("uncredited_label", "OPPONENT ERRORS"))
	for team in [win, 1 - win]:
		for r in ordered:
			if int(r["team"]) != team:
				continue
			_rows.append(_build_row(r, columns, leaders, win, tcol, lcol, int(r["idx"]) == mvp))
			qa_points.append({"team": team, "kind": "player", "name": str(r.get("name", "")), "value": int(r.get("goals", 0))})
		var n_unc: int = int(unc[team]) if team < unc.size() else 0
		if n_unc > 0:
			_rows.append(_build_team_row(unc_label, n_unc, team == win, tcol if team == win else lcol))
			qa_points.append({"team": team, "kind": "team", "name": unc_label, "value": n_unc})
	# WK-187: arm read_time after the count-up + MVP stamp land (never before Tuning.end_screen_arm, C-14); a mash
	# can't fast-forward (quiet gap), a deliberate accept can - the read time then runs from that moment
	_gate.accept_quiet_gap = Tuning.end_screen_quiet_gap
	_gate.quiet_gap_verbs = PackedStringArray(["accept", "back"])   # ux FIX 1: a B mash can't run B, B into QUIT
	_early_armed = false
	clicks = 0
	_settle_t = settle_time(_rows.size())
	_arm_t = _settle_t + Tuning.end_screen_read_time
	# ux FIX 4: the frozen world goats (and their trails, pips, fuel arcs) fade out with the scrim
	var host: Node = get_parent()
	_goat_fade.fade_out(host.get("_runner") if host != null else null, Tuning.end_screen_goat_fade)
	_gate.open(maxf(Tuning.end_screen_arm, _arm_t))
	# --- match facts ---
	var rally: Dictionary = data.get("longest_rally", {})
	_rally_p.visible = not rally.is_empty()
	if _rally_p.visible:
		_rally_l.text = "LONGEST RALLY   %.1f s  ·  %d TOUCHES" % [float(rally.get("secs", 0.0)), int(rally.get("touches", 0))]
	var wg: Dictionary = data.get("winning_goal", {})
	var word: String = "WINNING POINT" if sport == "dropshot" else "WINNING GOAL"
	var who: String = str(wg.get("scorer_name", ""))
	if who == "":
		_wingoal_l.text = "%s   OPPONENT ERROR" % word   # WK-192: the same words as the row it is counted in
	elif bool(wg.get("own_goal", false)):
		_wingoal_l.text = "%s   OWN GOAL BY %s" % [word, who]
	else:
		var line := "%s   %s" % [word, who]
		if str(wg.get("assist_name", "")) != "":
			line += "  ·  ASSIST %s" % str(wg["assist_name"])
		_wingoal_l.text = line
	_wingoal_p.visible = not wg.is_empty()
	# --- start states ---
	_scrim.modulate.a = 0.0
	for n: Control in [_rays, _winner_l, _tray, _prompts]:
		n.modulate.a = 0.0
	_prompts.scale = Vector2.ONE
	_winner_l.scale = Vector2(0.3, 0.3)
	for s in _slots:
		var sl: Dictionary = s
		(sl["bust"] as Control).modulate.a = 0.0
		(sl["shadow"] as Control).modulate.a = 0.0
		(sl["bust"] as Control).position.y = float(sl["rest_y"]) + 300.0
		(sl["shadow"] as Control).position.y = float(sl["rest_y"]) + 310.0
		(sl["name_l"] as Control).modulate.a = 0.0
		(sl["name_l"] as Control).scale = Vector2(0.3, 0.3)
		(sl["mvp"] as Control).modulate.a = 0.0
	for row: Control in _rows:
		row.modulate.a = 0.0
	await get_tree().process_frame   # layout before slide offsets
	if not _live:
		return
	_tray_rest_x = _tray.position.x
	_tray.position.x = _tray_rest_x + 320.0
	for b: Button in _btns:
		b.pivot_offset = b.size * 0.5
	for s in _slots:
		var mv: Control = (s as Dictionary)["mvp"]
		mv.pivot_offset = mv.size * 0.5
	# --- choreography (VictoryScreen's beats; t=0 here is ~0.9 s after the winning goal) ---
	var sc_tw := _tw()
	sc_tw.tween_property(_scrim, "modulate:a", 1.0, 0.25)
	for i in range(_slots.size()):
		var sl: Dictionary = _slots[i]
		var bust: Control = sl["bust"]
		var shadow: Control = sl["shadow"]
		var rest: float = sl["rest_y"]
		var slam := _tw()
		slam.tween_interval(0.10 + 0.09 * float(i))
		if i == 0:
			slam.tween_callback(func() -> void:
				AudioManager.play_sfx("smash_heavy")
				AudioManager.play_sfx("goal_crowd")
				ToyKit.burst(_fx, Vector2(120, 100), 55.0, _palette)
				ToyKit.burst(_fx, Vector2(1800, 100), 125.0, _palette)
				_rays_spin())
		slam.tween_property(bust, "modulate:a", 1.0, 0.08)
		slam.parallel().tween_property(shadow, "modulate:a", 0.85, 0.08)
		slam.parallel().tween_property(bust, "position:y", rest, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		slam.parallel().tween_property(shadow, "position:y", rest + 10.0, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if i == 0:
			slam.parallel().tween_property(_rays, "modulate:a", 1.0, 0.35)
		slam.tween_property(bust, "scale", Vector2(1.08, 0.90), 0.08)
		slam.tween_property(bust, "scale", Vector2(0.96, 1.05), 0.06)
		slam.tween_property(bust, "scale", Vector2.ONE, 0.06)
		slam.tween_callback(_start_hop.bind(i))
		var nl := _tw()
		nl.tween_interval(0.40 + 0.09 * float(i))
		nl.tween_property(sl["name_l"], "modulate:a", 1.0, 0.10)
		nl.parallel().tween_property(sl["name_l"], "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var wl := _tw()
	wl.tween_interval(0.25)
	wl.tween_callback(func() -> void: AudioManager.play_ui("ui_ready"))   # WK-199: the result is stamped on (was ui_click)
	wl.tween_property(_winner_l, "modulate:a", 1.0, 0.10)
	wl.parallel().tween_property(_winner_l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tr := _tw()
	tr.tween_interval(0.50)
	tr.tween_property(_tray, "modulate:a", 1.0, 0.15)
	tr.parallel().tween_property(_tray, "position:x", _tray_rest_x, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tr.tween_callback(_animate_rows)
	# MVP stamp lands after the rows have counted up
	var mv_tw := _tw()
	mv_tw.tween_interval(0.80 + ROW_STAGGER * float(_rows.size()))
	mv_tw.tween_callback(_stamp_mvp)
	ToyKit.drizzle(_fx, _palette, 30)

## WK-187: s from present() until the choreography has settled = max(last stat count-up, MVP stamp landing).
func settle_time(n_rows: int) -> float:
	var n: int = maxi(n_rows, 1)
	var counts: float = TRAY_IN + float(n - 1) * ROW_STAGGER + 0.08 + COUNT_TIME
	var mvp: float = 0.80 + ROW_STAGGER * float(n) + 0.22
	return maxf(counts, mvp)

# ------------------------------------------------------------------ build

## The stat columns for this sport (<= 5, matching the scene's H0..H4 / S0..S4). 1V1 drops ASSISTS (no teammate).
func _columns(sport: String, team_size: int, goal_word: String) -> Array:
	var out: Array = []
	if sport == "dropshot":
		out.append({"key": "goals", "title": "POINTS"})
		if team_size > 1:
			out.append({"key": "assists", "title": "ASSISTS"})
		out.append({"key": "power", "title": "SPIKES"})
		out.append({"key": "touches", "title": "TOUCHES"})
		return out
	out.append({"key": "goals", "title": "GOALS" if goal_word == "GOAL!" else "POINTS"})
	if team_size > 1:
		out.append({"key": "assists", "title": "ASSISTS"})
	out.append({"key": "saves", "title": "SAVES"})
	out.append({"key": "touches", "title": "TOUCHES"})
	out.append({"key": "own_goals", "title": "OWN GOALS"})   # WK-139: one line (two lines made the header row uneven)
	return out

func _build_slots(winners: Array, mvp: int, tcol: Color) -> void:
	for s in _slots:
		var root: Control = (s as Dictionary)["root"]
		if root != _slot_tpl:
			root.queue_free()
	_slots.clear()
	_slot_tpl.visible = false
	var n: int = clampi(winners.size(), 1, 2)
	var layout: Array = SLOT_LAYOUT[n]
	for i in range(mini(winners.size(), 2)):
		var w: Dictionary = winners[i]
		var root: Control = _slot_tpl if i == 0 else _slot_tpl.duplicate()
		if i > 0:
			_team.add_child(root)
		root.visible = true
		root.position = layout[i][0]
		root.scale = Vector2.ONE * float(layout[i][1])
		var bust: TextureRect = root.get_node("Bust")
		var shadow: TextureRect = root.get_node("Shadow")
		var tex_path := "res://assets/characters/bouncer_%s_idle.png" % str(w.get("skin", "pink"))
		if ResourceLoader.exists(tex_path):
			var tex: Texture2D = load(tex_path)
			bust.texture = tex
			shadow.texture = tex
		# WK-244c kit 3 (AD end-card pass): the bust wears the team jetpack it wore on court (null = switch off / no mask). The
		# shadow is a silhouette: no material.
		bust.material = TeamPackPaint.for_texture(str(w.get("skin", "pink")), int(w.get("team", -1)), bust.texture)
		_wk244c_podium_rim(bust, int(w.get("team", -1)), i > 0)   # WK-244c kit 3 (CD gate D FIX-1): + the UI-scale team rim
		# the right-hand goat faces the left one (they celebrate together)
		bust.flip_h = i == 1
		shadow.flip_h = i == 1
		bust.scale = Vector2.ONE
		bust.position.y = BUST_REST_Y     # a dismissed screen may have frozen mid-hop
		shadow.position.y = BUST_REST_Y + 10.0
		var name_l: Control = root.get_node("NameL")
		var ribbon: PanelContainer = root.get_node("NameL/Ribbon")
		var nt: Label = root.get_node("NameL/Ribbon/Box/NameText")
		var st: Label = root.get_node("NameL/Ribbon/Box/SubText")
		var wcol: Color = w.get("color", tcol)
		# CC-8.5 NAME — WK-35: white on a goat-colour ribbon (kit F1 grammar)
		ToyKit.id_pill(ribbon, nt, str(w.get("name", "P1")), wcol)
		if Tuning.wk244c_on:   # WK-244c ux U4: the frame is the team, the fill is the goat (the lobby's dress rule) on the podium too
			_wk244c_team_border(ribbon, int(w.get("team", -1)), Tuning.wk244_victory_pill_frame_px, Tuning.wk244_victory_pill_frame_home_px)
		st.text = str(w.get("sub", ""))                            # + the small sub-tag
		st.visible = st.text != ""
		_wk244e_pill_keyline(root.get_node("NameL/Keyline") as Panel, ribbon, Tuning.wk244c_on and int(w.get("team", -1)) in [0, 1])  # WK-244e
		var mv: Control = root.get_node("Mvp")
		mv.visible = int(w.get("idx", -1)) == mvp
		_slots.append({"root": root, "bust": bust, "shadow": shadow, "name_l": name_l, "mvp": mv,
			"rest_y": BUST_REST_Y})

## WK-244c kit 3 (CD felt gate D FIX-1, spec wk244 §3.3): the podium goats wear the team rim (team_rim.gdshader on Bust/BustRim,
## drawn behind the bust) as well as the team pack, sized like LobbySlot._layout_bust_rim (the bust's drawn keep-aspect rect grown by
## the ring's widest extent; uv_xform maps it back). Rim off (switch OFF / kit without a rim / no team) -> hidden. `own_mat` = this slot
## is a duplicate of Slot0, whose material sub-resource it shares: take a private copy.  # WK-244c
func _wk244c_podium_rim(bust: TextureRect, team: int, own_mat: bool) -> void:  # WK-244c
	var rim: TextureRect = bust.get_node_or_null("BustRim") as TextureRect  # WK-244c
	if rim == null:  # WK-244c
		return  # WK-244c
	var on: bool = Tuning.wk244c_rim_on() and team >= 0 and team <= 1 and bust.texture != null  # WK-244c
	rim.visible = on  # WK-244c
	if not on:  # WK-244c
		return  # WK-244c
	if own_mat and rim.material != null and not rim.has_meta("own_mat"):  # WK-244c
		rim.material = rim.material.duplicate()  # WK-244c
		rim.set_meta("own_mat", true)  # WK-244c
	var tex: Texture2D = bust.texture  # WK-244c
	rim.texture = tex  # WK-244c
	rim.flip_h = bust.flip_h  # WK-244c: the silhouette mirrors with the bust (the crescent is screen-fixed in the shader)
	var ts: Vector2 = tex.get_size()  # WK-244c
	var bs: Vector2 = bust.size  # WK-244c
	var k: float = minf(bs.x / maxf(ts.x, 1.0), bs.y / maxf(ts.y, 1.0))  # WK-244c
	var dw: Vector2 = ts * k  # WK-244c
	var pos: Vector2 = (bs - dw) * 0.5  # WK-244c
	var m: float = ceilf(Tuning.wk244_rim_ui_px + maxf(Tuning.wk244_rim_ui_home_px, Tuning.wk244_rim_ui_px) + Tuning.wk244_rim_ui_keyline_px + 3.0)  # WK-244c
	rim.position = pos - Vector2(m, m)  # WK-244c
	rim.size = dw + Vector2(2.0 * m, 2.0 * m)  # WK-244c
	var mat := rim.material as ShaderMaterial  # WK-244c
	if mat == null:  # WK-244c
		return  # WK-244c
	var g: Vector2 = dw + Vector2(2.0 * m, 2.0 * m)  # WK-244c
	mat.set_shader_parameter("uv_xform", Vector4(g.x / dw.x, g.y / dw.y, -m / dw.x, -m / dw.y))  # WK-244c
	mat.set_shader_parameter("rim_px", Tuning.wk244_rim_ui_px)  # WK-244c
	mat.set_shader_parameter("keyline_px", Tuning.wk244_rim_ui_keyline_px)  # WK-244c
	mat.set_shader_parameter("home_px", Tuning.wk244_rim_ui_home_px)  # WK-244c
	mat.set_shader_parameter("home_spread_deg", Tuning.wk244_rim_home_spread_deg)  # WK-244c
	mat.set_shader_parameter("keyline_color", Tuning.wk244_rim_keyline_color)  # WK-244c
	mat.set_shader_parameter("alpha_cut", Tuning.wk244_rim_alpha_cut)  # WK-244c
	mat.set_shader_parameter("dirs", Tuning.wk244_rim_dirs)  # WK-244c
	mat.set_shader_parameter("team_color", Tuning.wk244_rim_color(team, SportsMode.TEAM_COLORS[team]))  # WK-244c
	mat.set_shader_parameter("home_sign", -1.0 if team == 0 else 1.0)  # WK-244c

## WK-244c ux U4: a team-colour border on a podium name pill (its fill stays the goat colour): `px` all round, `home_px` on the team's
## home side (RED left, BLUE right), the LobbyPlateRed / Blue widths at pill scale. Works on the pill's own override stylebox.
func _wk244c_team_border(pill: PanelContainer, team: int, px: float, home_px: float) -> void:
	if team < 0 or team > 1:
		return
	var sb := pill.get_theme_stylebox("panel") as StyleBoxFlat
	if sb == null:
		return
	sb = sb.duplicate() as StyleBoxFlat
	sb.border_color = SportsMode.TEAM_COLORS[team]
	sb.set_border_width_all(int(px))
	if team == 0:
		sb.border_width_left = int(home_px)
	else:
		sb.border_width_right = int(home_px)
	pill.add_theme_stylebox_override("panel", sb)

## WK-244e (ux U4b): the podium pill's outer keyline, the seat token's sandwich (chocolate 2 / team 5, home 10 / goat fill): NameL's
## Keyline panel (theme VictoryPillKeyline: no fill, a chocolate ring drawn in its expand margin) sits behind the Ribbon at the
## Ribbon's own size (CenterContainer centres both), so the team border never touches same-team rays. OFF / no team -> hidden.
func _wk244e_pill_keyline(keyline: Panel, ribbon: PanelContainer, on: bool) -> void:  # WK-244e
	if keyline == null:  # WK-244e
		return  # WK-244e
	keyline.visible = on  # WK-244e
	if not on:  # WK-244e
		return  # WK-244e
	var sb := keyline.get_theme_stylebox("panel") as StyleBoxFlat  # WK-244e
	if sb != null and not keyline.has_theme_stylebox_override("panel"):  # WK-244e: width from Tuning; ring radius = pill radius + width
		var k: int = int(Tuning.wk244_victory_pill_keyline_px)  # WK-244e
		var rsb := ribbon.get_theme_stylebox("panel") as StyleBoxFlat  # WK-244e
		sb = sb.duplicate() as StyleBoxFlat  # WK-244e
		sb.set_border_width_all(k)  # WK-244e
		sb.set_expand_margin_all(float(k))  # WK-244e
		if rsb != null:  # WK-244e
			sb.set_corner_radius_all(rsb.corner_radius_top_left + k)  # WK-244e
		keyline.add_theme_stylebox_override("panel", sb)  # WK-244e
	keyline.custom_minimum_size = ribbon.get_combined_minimum_size()  # WK-244e: the Ribbon's rect exactly (no layout change)

func _build_row(r: Dictionary, columns: Array, leaders: Array, win: int, tcol: Color, lcol: Color, is_mvp: bool) -> Control:
	var row: PanelContainer = _row_tpl.duplicate()
	row.visible = true
	var won: bool = int(r.get("team", -1)) == win
	if is_mvp or won:
		row.theme_type_variation = &"ToyRowWinner"     # WK-35: the MVP's gold well (chocolate rim)
	_rows_box.add_child(row)   # in the tree first: the themed stylebox only resolves under Root's theme
	if is_mvp and Tuning.wk244c_on:
		# WK-244c ux U4: the MVP row keeps its TEAM fill; MVP = the gold chip + a gold border on the row
		var mc: Color = tcol if won else lcol
		ToyKit.fill_panel(row, Color(mc.r, mc.g, mc.b, Tuning.sports_victory_win_tint_alpha if won else Tuning.sports_victory_lose_tint_alpha))
		var msb := row.get_theme_stylebox("panel") as StyleBoxFlat
		if msb != null:
			msb.border_color = GOLD
			msb.set_border_width_all(int(Tuning.wk244_victory_mvp_border_px))
	elif won and not is_mvp:
		# the rest of the winning team: the same rimmed well, tinted in the team colour
		ToyKit.fill_panel(row, Color(tcol.r, tcol.g, tcol.b, Tuning.sports_victory_win_tint_alpha))
	elif not won:
		# WK-139 (UX4-21): the losing team's plain well carries its own team colour too (lighter), so RED and BLUE
		# rows both read as teams; the winners stay a step ahead by the rim + stronger tint
		ToyKit.fill_panel(row, Color(lcol.r, lcol.g, lcol.b, Tuning.sports_victory_lose_tint_alpha))
	var head: TextureRect = row.get_node("RowBox/Head")
	var head_path := "res://assets/characters/bouncer_%s_idle.png" % str(r.get("skin", "pink"))
	if ResourceLoader.exists(head_path):
		head.texture = load(head_path)
	head.material = TeamPackPaint.for_texture(str(r.get("skin", "pink")), int(r.get("team", -1)), head.texture)   # WK-244c kit 3
	# WK-35: the WK-34 F1 identity pill (goat-colour fill, white type)
	ToyKit.id_pill(row.get_node("RowBox/NameBox/NamePill"), row.get_node("RowBox/NameBox/NamePill/PName"),
		str(r.get("name", "P1")), r.get("color", Color.WHITE))
	var sub_l: Label = row.get_node("RowBox/NameBox/PSub")
	sub_l.text = str(r.get("sub", ""))
	sub_l.visible = sub_l.text != ""
	var chip: Control = row.get_node("RowBox/MvpSlot/Chip")
	chip.modulate.a = 1.0 if is_mvp else 0.0     # keeps its width either way (column alignment)
	# the losing side reads a step back by its lighter tint (WK-139); a modulate dim would grey the cream
	for i in range(5):
		var cell: Label = row.get_node("RowBox/S%d" % i)
		cell.visible = i < columns.size()
		if not cell.visible:
			continue
		cell.custom_minimum_size.x = float(_col_w[i])
		var v: int = int(r.get(str((columns[i] as Dictionary)["key"]), 0))
		cell.text = "0"
		if v == 0:
			cell.modulate.a = ZERO_ALPHA
		elif v == int(leaders[i]) and str((columns[i] as Dictionary)["key"]) != "own_goals":
			cell.theme_type_variation = &"ToyStatLead"   # WK-35: the column leader on a gold pill (WK-139: never own goals)
		_counts.append({"label": cell, "to": v, "row": _rows.size()})
	return row

## WK-192: the team's slim OPPONENT ERRORS row (scene TeamRowTemplate): no goat, no MVP, never a leader pill; its one
## number sits in the POINTS / GOALS column and counts up with the rest. Tinted like its team's rows so it reads as theirs.
func _build_team_row(label: String, value: int, won: bool, col: Color) -> Control:
	var row: PanelContainer = _team_row_tpl.duplicate()
	row.visible = true
	_rows_box.add_child(row)
	var a: float = Tuning.sports_victory_win_tint_alpha if won else Tuning.sports_victory_lose_tint_alpha
	ToyKit.fill_panel(row, Color(col.r, col.g, col.b, a))
	(row.get_node("RowBox/Why") as Label).text = label
	var cell: Label = row.get_node("RowBox/S0")
	if _col_w.size() > 0:
		cell.custom_minimum_size.x = float(_col_w[0])
	cell.text = "0"
	_counts.append({"label": cell, "to": value, "row": _rows.size()})
	return row

# ------------------------------------------------------------------ animation pieces

func _animate_rows() -> void:
	# rows fade in one by one (no slide: a counting label re-sorts the VBox and would snap a sliding row)
	for i in range(_rows.size()):
		var row: Control = _rows[i]
		var tw := _tw()
		tw.tween_interval(float(i) * ROW_STAGGER + 0.01)
		tw.tween_property(row, "modulate:a", 1.0, 0.14)
	for c in _counts:
		var cd: Dictionary = c
		var lbl: Label = cd["label"]
		var to_v: int = int(cd["to"])
		if to_v == 0:
			continue
		var tw := _tw()
		tw.tween_interval(float(int(cd["row"])) * ROW_STAGGER + 0.08)
		tw.tween_method(func(v: float) -> void: lbl.text = str(int(round(v))), 0.0, float(to_v), COUNT_TIME)

func _stamp_mvp() -> void:
	for s in _slots:
		var mv: Control = (s as Dictionary)["mvp"]
		if not mv.visible:
			continue
		AudioManager.play_sfx("smash")
		mv.scale = Vector2(2.2, 2.2)
		var tw := _tw()
		tw.tween_property(mv, "modulate:a", 1.0, 0.06)
		tw.parallel().tween_property(mv, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## The celebrating hop: jump, land with a squash, breathe, repeat (the two goats are out of phase).
func _start_hop(i: int) -> void:
	if not _live or i >= _slots.size():
		return
	var sl: Dictionary = _slots[i]
	var bust: Control = sl["bust"]
	var shadow: Control = sl["shadow"]
	var rest: float = sl["rest_y"]
	var tw := _tw()
	tw.set_loops()
	tw.tween_interval(0.25 + 0.3 * float(i))
	tw.tween_property(bust, "scale", Vector2(1.06, 0.92), 0.08)
	tw.tween_property(bust, "position:y", rest - HOP_HEIGHT, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(bust, "scale", Vector2(0.96, 1.05), 0.12)
	tw.parallel().tween_property(shadow, "position:y", rest + 10.0 - HOP_HEIGHT, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(bust, "position:y", rest, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(shadow, "position:y", rest + 10.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(bust, "scale", Vector2.ONE, 0.22)
	tw.tween_property(bust, "scale", Vector2(1.08, 0.9), 0.06)
	tw.tween_property(bust, "scale", Vector2.ONE, 0.10)
	tw.tween_interval(0.35 - 0.3 * float(i))

func _rays_spin() -> void:
	if _rays.rotation != 0.0:
		return
	var tw := _tw()
	tw.set_loops()
	tw.tween_property(_rays, "rotation", TAU, 24.0).from(0.0)

func _tw() -> Tween:
	var t := create_tween()
	_tweens.append(t)
	return t

func _kill_tweens() -> void:
	for tw in _tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_tweens.clear()

# ------------------------------------------------------------------ input (VictoryScreen model)

func _process(delta: float) -> void:
	if not _live:
		return
	_t += delta
	var lead: float = Tuning.end_screen_live_pop
	if not _row_shown and _gate.secs_to_arm() <= lead and _t >= _arm_t - lead:
		_show_row()
	if not _armed and _gate.is_armed() and _t >= _arm_t:
		_arm()

## WK-187: the visible "ready" beat - the REMATCH row + glyph footer pop in so they are fully shown the moment the row
## arms (the focus spring + breath on REMATCH starts at the arm).
func _show_row() -> void:
	_row_shown = true
	_click()   # ux FIX 2: the row going live is heard, not only seen
	_prompts.pivot_offset = _prompts.size * 0.5
	_prompts.scale = Vector2.ONE * Tuning.end_screen_live_pop_from
	var tw := _tw()
	tw.tween_property(_prompts, "modulate:a", 1.0, Tuning.end_screen_live_pop * 0.6)
	tw.parallel().tween_property(_prompts, "scale", Vector2.ONE, Tuning.end_screen_live_pop).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Pre-arm press (fresh, joined device): accept FAST-FORWARDS the choreography — it never arms the row.
## WK-187 ux FIX 3: on the SETTLED screen (row still hidden) a deliberate accept brings the row in early instead.
func _on_early(v: String, _key: String) -> void:
	if not _live or _armed or v != "accept" or _t <= 0.05 or _row_shown:
		return
	if _ff_done or _t >= _settle_t:
		_early_arm()
	else:
		_fast_forward()

## WK-187 ux FIX 3: a deliberate press (it passed the quiet gap) once the results have played: click, and pull the row
## in now - but never before Tuning.end_screen_read_floor of settled reading. It never selects anything: the row still
## needs its own press once visible (CC-10.1). A mash never gets here (quiet gap), so it still never gets in.
func _early_arm() -> void:
	if _early_armed:
		return
	_early_armed = true
	_click()
	var wait: float = maxf(Tuning.end_screen_live_pop, _settle_t + Tuning.end_screen_read_floor - _t)
	_gate.rearm_from_now(wait)
	_arm_t = minf(_arm_t, _t + wait)

## WK-187 ux FIX 2: the row going live (or a deliberate early press pulling it in) is heard, once per 150 ms. WK-199: the
## WK-45 "a panel opens" swoosh (ui_card_flip open), not the old ui_click; never ui_move (that would be the phantom entry tock).
func _click() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _click_msec < 150:
		return
	_click_msec = now
	clicks += 1
	AudioManager.play_ui("ui_card_flip")   # WK-199 (was ui_click)

func _on_verb(v: String, _key: String) -> void:
	if not _live:
		return
	if not _armed:
		_on_early(v, _key)   # the gate's real-time arm can lead the screen's: treat it as a pre-arm press
		return
	match v:
		"left":
			_set_focus((_focus + _btns.size() - 1) % _btns.size())
		"right":
			_set_focus((_focus + 1) % _btns.size())
		"accept":
			_activate(_focus)
		"back":
			# first back = focus the safe QUIT option; second back = take it (CC-10.1)
			if _focus == _btns.size() - 1:
				_activate(_focus)
			else:
				_set_focus(_btns.size() - 1)

func _arm() -> void:
	_armed = true
	_set_focus(0, true)   # WK-199: the arm lands focus on REMATCH silently (the row pop already spoke; no phantom entry move)

## WK-199: a real focus change (left / right / first back) tocks ui_move; the arm's own focus landing is `quiet`.
func _set_focus(i: int, quiet := false) -> void:
	if not quiet and i != _focus:
		AudioManager.play_ui("ui_move")   # WK-199 (WK-45 id)
	_focus = i
	_pulse = FocusRow.row(self, _btns, i, _pulse)

## One activation per screen life: a second accept in the same frame (two pads) can't double-fire.
func _activate(i: int) -> void:
	if not _armed:
		return
	_armed = false
	AudioManager.play_ui("ui_confirm")   # WK-45
	match i:
		0: rematch_pressed.emit()
		1: arena_pressed.emit()   # WK-203
		2: setup_pressed.emit()
		3:
			GameConfig.quit_to_modes = true   # WK-144: QUIT TO MENU lands on mode select (WK-193: herd kept)
			menu_pressed.emit()

## Accept during the choreography: land every element instantly (never a black cut). WK-11: it does NOT arm the
## row. WK-187: the screen has settled now, so the row arms Tuning.end_screen_read_time from here (>= end_screen_arm
## overall) and stays hidden until then (it pops in on its own).
func _fast_forward() -> void:
	_ff_done = true
	_kill_tweens()
	_scrim.modulate.a = 1.0
	for n: Control in [_rays, _winner_l, _tray]:
		n.modulate.a = 1.0
	_winner_l.scale = Vector2.ONE
	_tray.position.x = _tray_rest_x
	for s in _slots:
		var sl: Dictionary = s
		(sl["bust"] as Control).modulate.a = 1.0
		(sl["shadow"] as Control).modulate.a = 0.85
		(sl["bust"] as Control).position.y = float(sl["rest_y"])
		(sl["shadow"] as Control).position.y = float(sl["rest_y"]) + 10.0
		(sl["bust"] as Control).scale = Vector2.ONE
		(sl["name_l"] as Control).modulate.a = 1.0
		(sl["name_l"] as Control).scale = Vector2.ONE
		(sl["mvp"] as Control).modulate.a = 1.0
		(sl["mvp"] as Control).scale = Vector2.ONE
	for row: Control in _rows:
		row.modulate.a = 1.0
	for c in _counts:
		((c as Dictionary)["label"] as Label).text = str(int((c as Dictionary)["to"]))
	_rays.rotation = 0.0
	_rays_spin()
	for i in range(_slots.size()):
		_start_hop(i)
	_gate.rearm_from_now(Tuning.end_screen_read_time)
	_arm_t = minf(_arm_t, _t + Tuning.end_screen_read_time)
	_settle_t = minf(_settle_t, _t)   # ux FIX 3: the screen settled now

func dismiss() -> void:
	_goat_fade.restore()   # ux FIX 4
	_live = false
	_armed = false
	_gate.close()
	_kill_tweens()
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	for c in _fx.get_children():
		c.queue_free()
	visible = false
