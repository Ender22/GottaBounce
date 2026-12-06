class_name BrawlMode
extends GameMode
## BRAWL — the first (Phase-1 only) GameMode: a VERBATIM extraction of today's inlined PartyMatch
## rules (v1_frontend_shell §3.3). "Move, don't change" — every method returns exactly what the
## corresponding runner code did before the seam existed. Parity is proven by C7.
##
## Rules: last-one-flying stages, CUMULATIVE kill-race to `kills_to_win` with a strict lead, +1 per
## credited kill; a self-KO costs MatchConfig.self_ko_penalty (WK-20c: 0 by default = Ra, "OOPS!"; the RULES
## toggle "SELF-KO −1" restores -1 floored at 0). Level rotation = a shuffle-bag over the arena pool
## (RANDOM_ALL) or a fixed single arena (SINGLE). Sudden-death plumbing stays in the runner.
## CD4-01: with Tuning.circuit_session_deck on, circuits and RANDOM ROTATION draw from SESSION decks held in
## GameConfig.circuit_decks (every arena once before any repeat, continuing across REMATCH / new matches).

const HUD_SCENE := preload("res://scenes/ui/MatchHUD.tscn")

# shuffle-bag level rotation (moved verbatim from PartyMatch._reset_bag/_next_level_path)
var _pool: Array = []
var _bag: Array = []
var _last_level_path := ""

# CIRCUIT rotation (Phase 3, v3_content_plan PART A): when true, `_pool` plays in AUTHORED order and
# loops (via `_ordered_idx`) instead of using the shuffle-bag. RANDOM_ALL / SINGLE keep _ordered=false.
const CIRCUITS_PATH := "res://levels/circuits.json"
var _ordered := false
var _ordered_idx := 0

# CD4-01 SESSION DECKS (Tuning.circuit_session_deck; decks live in GameConfig.circuit_decks so they outlive the
# match scene). Ordered circuits + RANDOM ROTATION draw each STAGE from a session deck (_deck_key); draw circuits
# (pool + draw_count) take each PLAY's subset from a session bag (_draw_spec). Empty key / {} = legacy path.  # CD4-01
var _deck_key := ""              # CD4-01 "circuit:<id>" | "random" | "" (legacy / SINGLE)
var _draw_spec: Dictionary = {}  # CD4-01 {"id", "count", "items": [{id, tier}]} for a shuffle-draw circuit
# WK-172 (CD5-05): arenas drawn from the session deck in THIS match (oldest first), reset in configure(). A deck that
# runs dry mid-match builds its successor with these (plus the session's last Tuning.wk172_deck_recent_n draws, kept
# in the deck's "hist") at the BACK of their MILD / WILD half, so the rest of the match sees fresh arenas.  # WK-172
var _wk172_played: Array = []    # WK-172

# --- identity / presentation ---
func id() -> StringName:
	return &"brawl"

func display_name() -> String:
	return "BRAWL"

func hud_scene() -> PackedScene:
	return HUD_SCENE

## BRAWL shows the between-stage score screen (owner 2026-07-16 — Duck Game/TowerFall pattern).
func wants_scoreboard() -> bool:
	return true

# --- match setup ---
func configure(runner, config: MatchConfig) -> void:
	# read config into the runner (defaults reproduce Tuning.match_target_kills / lives_per_player)
	runner.match_target_kills = config.kills_to_win
	runner.lives_per_player = config.lives_per_player
	runner.self_ko_penalty = maxi(0, config.self_ko_penalty)   # WK-20c (Ra): 0 = self-KO costs nothing
	# build the level sequence: CIRCUIT -> authored ordered list; SINGLE -> one arena;
	# RANDOM_ALL (default) -> the whole pool (shuffle-bag). Only CIRCUIT is _ordered.
	_ordered = false
	_ordered_idx = 0
	_deck_key = ""      # CD4-01
	_draw_spec = {}     # CD4-01
	_wk172_played = []  # WK-172: a new match (incl. REMATCH / RESTART) starts a fresh played list
	if config.arena_mode == MatchConfig.ArenaMode.CIRCUIT:
		var circuit := _resolve_circuit(str(config.circuit_id))
		if not circuit.is_empty():
			_pool = circuit
			_ordered = true
			if Tuning.circuit_session_deck:   # CD4-01
				_draw_spec = _cd4_draw_spec(str(config.circuit_id))
				if _draw_spec.is_empty():
					_deck_key = "circuit:" + str(config.circuit_id)   # ordered circuit: per-stage session deck
		else:
			push_warning("BrawlMode: unknown/empty circuit_id '%s' -> falling back to RANDOM_ALL" % str(config.circuit_id))
			_pool = runner.LEVEL_POOL.duplicate()
	elif config.arena_mode == MatchConfig.ArenaMode.SINGLE and str(config.single_arena_path) != "":
		_pool = [config.single_arena_path]
	else:
		_pool = runner.LEVEL_POOL.duplicate()
		if Tuning.circuit_session_deck:   # CD4-01: RANDOM ROTATION's bag persists across matches too
			_deck_key = "random"
	_reset_bag()

## Resolve a circuit_id to an ordered Array of res:// level paths from levels/circuits.json.
## Two rotation shapes (v6 §3.2/§3.3):
##   RANDOM DRAW -- if the entry has a non-empty `pool` (array of {id,tier} or bare ids) AND a
##     `draw_count` > 0 (and draw_mode != "ordered"): shuffle the pool, slice min(draw_count, size),
##     then sort the slice ASCENDING by tier so the drawn subset ramps mild -> wild. A DIFFERENT
##     subset (and micro-arc) each call -- this is what makes "a new peak every round".
##   ORDERED loop -- else fall back to the plain `levels` array in authored order (the shipped
##     format; back-compat, the base circuits are untouched).
## Returns [] on any failure (missing file / bad JSON / unknown id / empty) so configure() can fall
## back to RANDOM_ALL without crashing (spec A.2#3).
func _resolve_circuit(circuit_id: String) -> Array:
	var entry := _load_circuit_entry(circuit_id)
	if entry.is_empty():
		return []
	# --- RANDOM DRAW path (pool + draw_count) ---
	var pool_raw: Variant = entry.get("pool", [])
	var draw_count: int = int(entry.get("draw_count", 0))
	var draw_mode := str(entry.get("draw_mode", "shuffle"))
	if typeof(pool_raw) == TYPE_ARRAY and (pool_raw as Array).size() > 0 and draw_count > 0:
		var items: Array = []
		for it in (pool_raw as Array):
			var d := _id_tier(it)
			if str(d["id"]) != "":
				items.append(d)
		if not items.is_empty():
			if draw_mode != "ordered":
				items.shuffle()
			var n: int = mini(draw_count, items.size())
			items = items.slice(0, n)
			# mild -> wild micro-arc: order the drawn slice by tier (random order kept WITHIN a tier)
			items.sort_custom(func(a, b): return int(a["tier"]) < int(b["tier"]))
			var out: Array = []
			for d in items:
				out.append("res://levels/%s.json" % str(d["id"]))
			return out
	# --- ORDERED loop path (plain `levels` array; shipped format) ---
	var ids: Variant = entry.get("levels", [])
	if typeof(ids) != TYPE_ARRAY:
		return []
	var out2: Array = []
	for it in (ids as Array):
		var d := _id_tier(it)
		if str(d["id"]) != "":
			out2.append("res://levels/%s.json" % str(d["id"]))
	return out2

## Read the raw circuit entry dict from levels/circuits.json (or {} on any failure).
func _load_circuit_entry(circuit_id: String) -> Dictionary:
	if circuit_id == "":
		return {}
	if not FileAccess.file_exists(CIRCUITS_PATH):
		push_warning("BrawlMode: %s not found" % CIRCUITS_PATH)
		return {}
	var txt := FileAccess.get_file_as_string(CIRCUITS_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("BrawlMode: %s is not a JSON object" % CIRCUITS_PATH)
		return {}
	var circuits: Variant = (parsed as Dictionary).get("circuits", {})
	if typeof(circuits) != TYPE_DICTIONARY or not (circuits as Dictionary).has(circuit_id):
		return {}
	var entry: Variant = (circuits as Dictionary)[circuit_id]
	if typeof(entry) != TYPE_DICTIONARY:
		return {}
	return entry as Dictionary

## Normalize a pool/levels item (a bare "id" string OR a {"id","tier"} dict) to {id, tier}.
func _id_tier(item: Variant) -> Dictionary:
	if typeof(item) == TYPE_DICTIONARY:
		return {"id": str((item as Dictionary).get("id", "")), "tier": int((item as Dictionary).get("tier", 1))}
	return {"id": str(item), "tier": 1}

## Per-slot descriptors: humans first, then bots (today's spawn order). Human skin/character indexed
## from the config (their Herd Lobby picks); BOT skins come from bot_skins() (WK-241b: the ONE rule the lobby's CPU
## tray previews too, seeded by config.cpu_skin_seed; owner 2026-07-16: a bot must NEVER wear a human's colour).
## Bot level = Tuning.bot_levels rotation when difficulty 0, else fixed.
func spawn_plan(_runner, config: MatchConfig) -> Array:
	var out: Array = []
	var human_skins: Array = []   # skins a bot may NEVER take
	for i in range(config.human_count):
		var hs := config.skin_for(i)
		human_skins.append(hs)
		out.append({
			"human": true, "skin": hs, "character": config.character_for(i),
			"bot_level": 0, "seed_damage": 0, "team": 0,
		})
	var bot_sk: Array = bot_skins(human_skins, config.bot_count, config.cpu_skin_seed)   # WK-241b
	for b in range(config.bot_count):
		var lvl: int
		if config.bot_difficulty == 0:
			lvl = Tuning.bot_levels[b % Tuning.bot_levels.size()]   # today's mixed [2,3,4] rotation
		else:
			lvl = clampi(config.bot_difficulty, 1, 5)               # fixed level for all bots (§2.3)
		out.append({
			"human": false, "skin": str(bot_sk[b]), "character": "bouncer",   # WK-32a cosmetic
			"bot_level": lvl, "seed_damage": 0, "team": 0,
		})
	return out

## WK-241b (herd_lobby_10 §8 CPU rule): the goats `n` CPUs wear, for these human picks. ONE pure function, called by
## spawn_plan AND the Herd Lobby's CPU tray (so the tray never lies). Order = a `seed`ed shuffle of the whole roster
## (PlayerIdentity.roster_skins), minus the humans' skins; skins within Tuning.herd_cpu_contrast_de (CIEDE2000) of a
## human pick move behind every farther one (a human POGO doesn't face a CPU VEX while a teal goat is free); take
## the first n. Adding a CPU appends one goat, removing one drops the last, the others never reshuffle; a human taking
## a CPU's goat moves that CPU to the next goat in its order. The seed is session game state (GameConfig.cpu_seed,
## rerolled on a forward lobby entry only), so the same rivals come back through REMATCH / CHANGE SETUP.
static func bot_skins(human_skins: Array, n: int, seed: int) -> Array:
	var pool: Array = PlayerIdentity.roster_skins()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var far: Array = []
	var near: Array = []
	for sk in pool:
		if human_skins.has(sk):
			continue
		var c: Color = PlayerIdentity.color_for_skin(str(sk))
		var close := false
		for hs in human_skins:
			if PlayerIdentity.delta_e(c, PlayerIdentity.color_for_skin(str(hs))) < Tuning.herd_cpu_contrast_de:
				close = true
				break
		(near if close else far).append(sk)
	var order: Array = far + near
	var out: Array = []
	for k in range(maxi(0, n)):
		if order.is_empty():
			out.append(str(pool[0]) if not pool.is_empty() else "pink")   # unreachable (4 fighters < roster) - defensive
		else:
			out.append(str(order[k % order.size()]))   # > free skins: a bot repeats a bot, never a human
	return out

# --- stage lifecycle ---

func _reset_bag() -> void:
	_bag = _pool.duplicate()
	_bag.shuffle()

## Draw the next level from the shuffle-bag; reshuffle when empty, avoiding an immediate repeat when
## the pool has >=2 entries. A 1-entry pool (SINGLE) returns that level every time (no rotation).
func next_level_path(_runner) -> String:
	# CD4-01: session deck (ordered circuits / RANDOM ROTATION) -- every arena once before any repeats, across matches.
	if _deck_key != "" and not _pool.is_empty():
		var dp: String = _cd4_deck_next()
		_last_level_path = dp
		return dp
	# CIRCUIT: draw sequentially in authored order, looping when the list is exhausted (spec A.2#3).
	if _ordered:
		if not _draw_spec.is_empty() and _ordered_idx == 0:   # CD4-01: this play's subset from the session bag
			var drawn: Array = _cd4_session_draw()
			if not drawn.is_empty():
				_pool = drawn
		if _pool.is_empty():
			return ""
		var p: String = str(_pool[_ordered_idx % _pool.size()])
		_ordered_idx += 1
		_last_level_path = p
		return p
	if _bag.is_empty():
		_reset_bag()
		if _pool.size() >= 2 and _bag.size() > 1 and str(_bag[0]) == _last_level_path:
			_bag.append(_bag.pop_front())
	var path: String = str(_bag.pop_front())
	_last_level_path = path
	return path

# ------------------------------------------------------------------- CD4-01 session decks
## Pop the next arena from this key's session deck (GameConfig.circuit_decks), building a new deck when it is empty.  # CD4-01
func _cd4_deck_next() -> String:
	var store: Dictionary = GameConfig.circuit_decks
	var st: Dictionary = store.get(_deck_key, {})
	var deck: Array = st.get("deck", [])
	# drop anything no longer in the pool (defensive: circuits.json edited mid-session)
	deck = deck.filter(func(p): return _pool.has(p))
	var hist: Array = st.get("hist", [])   # WK-172: the session's most recent draws for this key (oldest first)
	if deck.is_empty():
		var built: int = int(st.get("decks", 0))
		deck = _cd4_build_deck(built == 0, str(st.get("last", "")), _wk172_recent(hist))
		st["decks"] = built + 1
	var path: String = str(deck.pop_front())
	st["deck"] = deck
	st["last"] = path
	if Tuning.wk172_deck_avoid_recent:   # WK-172
		_wk172_played.append(path)
		hist.append(path)
		while hist.size() > maxi(0, Tuning.wk172_deck_recent_n):
			hist.pop_front()
		st["hist"] = hist
	store[_deck_key] = st
	return path

## WK-172: the arenas a fresh deck should hold back, as {path: tier}: tier 1 = among the session's last
## wk172_deck_recent_n draws (covers a REMATCH whose first stage reshuffles), tier 2 = drawn in THIS match (held
## furthest back). {} when the knob is off.  # WK-172
func _wk172_recent(hist: Array) -> Dictionary:
	var out: Dictionary = {}
	if not Tuning.wk172_deck_avoid_recent:
		return out
	for p in hist:
		out[p] = 1
	for p in _wk172_played:
		out[p] = 2
	return out

## WK-172: `arr` (already shuffled) reordered in DRAW order: fresh arenas, then tier 1 (last match's tail), then tier 2
## (this match), each group keeping its shuffled order. (A strict recency sort was tried: it copied the old deck's tail
## order into every new deck, so the same 5-7 arena run recurred deck after deck.)  # WK-172
func _wk172_hold_back(arr: Array, recent: Dictionary) -> Array:
	var groups: Array = [[], [], []]
	for p in arr:
		(groups[int(recent.get(p, 0))] as Array).append(p)
	return groups[0] + groups[1] + groups[2]

## One full pass over _pool. Ordered circuits (key "circuit:"): the session's FIRST deck opens on authored arena 1
## (Tuning.circuit_deck_opener); the rest alternates a shuffled MILD half (authored first half) with a shuffled WILD
## half (Tuning.circuit_deck_interleave), so gentle and wild stages trade off and every match reaches the wild tail.
## RANDOM ROTATION: a plain shuffle. Never the same arena twice in a row across a deck boundary.  # CD4-01
## WK-172: `recent` arenas are held back to the end of their half (interleaved) / of the shuffle.  # WK-172
func _cd4_build_deck(first_ever: bool, last: String, recent: Dictionary = {}) -> Array:
	var src: Array = _pool.duplicate()
	var n: int = src.size()
	if n <= 1:
		return src
	var circuit := _deck_key.begins_with("circuit:")
	var out: Array = []
	if circuit and first_ever and Tuning.circuit_deck_opener:
		out.append(src[0])
	if circuit and Tuning.circuit_deck_interleave and n >= 4:
		var half: int = int(ceil(float(n) / 2.0))
		var mild: Array = src.slice(0, half)
		var wild: Array = src.slice(half)
		for p in out:
			mild.erase(p)
		mild.shuffle()
		wild.shuffle()
		if not recent.is_empty():   # WK-172: halves are drawn from the BACK, so reverse the draw order
			mild = _wk172_hold_back(mild, recent)
			mild.reverse()
			wild = _wk172_hold_back(wild, recent)
			wild.reverse()
		var take_wild: bool = not out.is_empty()   # the opener is mild, so a wild one follows it
		while not (mild.is_empty() and wild.is_empty()):
			var use_wild: bool = (take_wild and not wild.is_empty()) or mild.is_empty()
			out.append(wild.pop_back() if use_wild else mild.pop_back())
			take_wild = not use_wild
	else:
		var rest: Array = src.duplicate()
		for p in out:
			rest.erase(p)
		rest.shuffle()
		if not recent.is_empty():   # WK-172
			rest = _wk172_hold_back(rest, recent)
		out.append_array(rest)
	if last != "" and str(out[0]) == last:
		var j: int = 2 if out.size() >= 3 else 1   # slot 2 = same half when interleaved
		var t: Variant = out[0]
		out[0] = out[j]
		out[j] = t
	return out

## {"id", "count", "items"} for a shuffle-DRAW circuit (pool + draw_count, draw_mode != "ordered"), else {}.  # CD4-01
func _cd4_draw_spec(circuit_id: String) -> Dictionary:
	var entry := _load_circuit_entry(circuit_id)
	var pool_raw: Variant = entry.get("pool", [])
	var count: int = int(entry.get("draw_count", 0))
	if typeof(pool_raw) != TYPE_ARRAY or (pool_raw as Array).is_empty() or count <= 0:
		return {}
	if str(entry.get("draw_mode", "shuffle")) == "ordered":
		return {}
	var items: Array = []
	for it in (pool_raw as Array):
		var d := _id_tier(it)
		if str(d["id"]) != "":
			items.append(d)
	if items.is_empty():
		return {}
	return {"id": circuit_id, "count": count, "items": items}

## This play's subset for a draw circuit: take draw_count ids from the circuit's session bag (refilled with a fresh
## shuffle when it runs dry, minus anything already picked this play), then tier-sort mild -> wild as before.  # CD4-01
func _cd4_session_draw() -> Array:
	var key := "draw:" + str(_draw_spec["id"])
	var items: Array = _draw_spec["items"]
	var tier_of: Dictionary = {}
	for d in items:
		tier_of[str(d["id"])] = int(d["tier"])
	var n: int = mini(int(_draw_spec["count"]), items.size())
	var store: Dictionary = GameConfig.circuit_decks
	var st: Dictionary = store.get(key, {})
	var bag: Array = st.get("deck", [])
	bag = bag.filter(func(i): return tier_of.has(str(i)))
	var picked: Array = []
	while picked.size() < n:
		if bag.is_empty():
			bag = tier_of.keys()
			bag.shuffle()
			bag = bag.filter(func(i): return not picked.has(i))
			st["decks"] = int(st.get("decks", 0)) + 1
			if bag.is_empty():
				break
		picked.append(bag.pop_front())
	st["deck"] = bag
	store[key] = st
	picked.sort_custom(func(a, b): return int(tier_of[str(a)]) < int(tier_of[str(b)]))
	var out: Array = []
	for i in picked:
		out.append("res://levels/%s.json" % str(i))
	return out

## BRAWL: a stage is over when <= 1 player is not-eliminated (last-one-standing).
func is_stage_over(runner) -> bool:
	return runner._not_eliminated_count() <= 1

## Scoring: +1 credited kill. A SELF-KO (no credited attacker: self-fall, hazard, whiffed super) costs
## runner.self_ko_penalty points floored at 0 — 0 by default (WK-20c / DECISIONS 2026-11-14 ruling Ra: score =
## credited KOs; the lost stage/life is the cost), 1 with the RULES toggle "SELF-KO −1". Either way the
## self-KO is counted in runner._stage_self_kos so the stage-end line can say "OOPS!" when it cost nothing.
func on_kill(runner, killer_idx: int, victim_idx: int, _cause) -> void:
	if killer_idx >= 0 and killer_idx != victim_idx:
		runner.scores[killer_idx] = int(runner.scores[killer_idx]) + 1
		runner._stage_deltas[killer_idx] = int(runner._stage_deltas[killer_idx]) + 1
		# v11 §5.1(2): RAW credited-kill tally for the cosmetic-flair bank. Incremented exactly where
		# credit fires, NEVER decremented — the suicide branch below adjusts score only.
		if killer_idx < runner.raw_kills.size():
			runner.raw_kills[killer_idx] = int(runner.raw_kills[killer_idx]) + 1
		return
	# self-KO
	if victim_idx < runner._stage_self_kos.size():
		runner._stage_self_kos[victim_idx] = int(runner._stage_self_kos[victim_idx]) + 1
	var pen: int = mini(int(runner.self_ko_penalty), int(runner.scores[victim_idx]))   # floored at 0
	if pen > 0:
		runner.scores[victim_idx] = int(runner.scores[victim_idx]) - pen
		runner._stage_deltas[victim_idx] = int(runner._stage_deltas[victim_idx]) - pen

## The single leader at >= kills_to_win, or -1 (today's _match_over_leader, strict-lead rule).
func match_winner(runner) -> int:
	var mx := -1
	var leaders := 0
	var widx := -1
	for i in range(runner.scores.size()):
		var s := int(runner.scores[i])
		if s > mx:
			mx = s
			leaders = 1
			widx = i
		elif s == mx:
			leaders += 1
	if mx >= runner.match_target_kills and leaders == 1:
		return widx
	return -1

## WK-15 / audit D-04: BRAWL scores KOs, never survival, so the stage banner LEADS with the stage's KOs
## ("VEX +2!") and the survivor is only a subline fact ("P1 +1  ·  VEX +2   ·   P1 SURVIVED"). Names follow
## the CC-8.5 naming rule (runner.player_name: humans "P#", CPUs their goat name), in their goat colour.
func stage_end_banner(runner) -> Dictionary:
	var best := 0
	var leaders: Array = []
	for i in range(runner.players.size()):
		var d: int = runner.stage_display_delta(i)
		if d > best:
			best = d
			leaders = [i]
		elif d == best and d > 0:
			leaders.append(i)
	var text := "NO KOs!"
	var col := Color.WHITE
	if leaders.size() == 1:
		text = "%s +%d!" % [runner.player_name(int(leaders[0])), best]
		col = runner.player_color(int(leaders[0]))
	elif leaders.size() == 2:
		text = "%s & %s +%d!" % [runner.player_name(int(leaders[0])), runner.player_name(int(leaders[1])), best]
	elif leaders.size() > 2:
		text = "KOs ALL ROUND!"
	var parts: Array[String] = []
	var tally: String = runner._deltas_line()
	if tally != "":
		parts.append(tally)
	if runner._stage_winner >= 0:
		parts.append("%s SURVIVED" % runner.player_name(runner._stage_winner))
	else:
		parts.append("NOBODY SURVIVED")
	return {"text": text, "color": col, "subline": "   ·   ".join(parts)}

## WK-15 (D-04 / D-13): the rule, stated where a first-timer looks — the stage-1 intro card.
## WK-20c: the non-default "SELF-KO −1" rule is stated here too, so nobody is surprised by the subtraction.
func goal_line(runner) -> String:
	var line := "SMASH 'EM OFF-SCREEN  ·  FIRST TO %d KOs" % int(runner.match_target_kills)
	if int(runner.self_ko_penalty) > 0:
		line += "  ·  SELF-KO −%d" % int(runner.self_ko_penalty)
	return line

## BRAWL arenas spawn powerups, so its legend teaches the B button too.
func legend_verbs() -> Array:
	return ["move", "fly", "super", "powerup", "pause"]

func match_end_banner(runner) -> Dictionary:
	var widx: int = runner._match_winner
	return {"text": "%s WINS THE MATCH!" % runner.player_name(widx),
		"color": runner.player_color(widx), "subline": runner._scoreline()}
