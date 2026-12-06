extends Node
## Settings autoload (v1_frontend_shell §4). Options persistence to user://settings.cfg (ConfigFile)
## + apply-on-boot to the AudioServer buses and the window mode. No UI here — this is the API the
## Options screen calls later. Changes are write-through (live apply + save; no "apply" button).
##
## Keys: section [audio] master/music/sfx (float 0.0..1.0); section [video] fullscreen (bool), screen_shake (int
## SHAKE_OFF/LOW/FULL); section [controls] rumble (bool). Defaults (file absent): volumes 1.0, fullscreen false,
## screen_shake FULL, rumble on (WK-44: the Options RUMBLE / SCREEN SHAKE rows; Juice + InputRouter read them).
## AUD-2: [audio] music_set "old" | "new" (the Options MUSIC SET row; absent = Tuning.music_set's default; env GB_MUSIC wins at boot).
## AUD-3: [audio] sfx_set "old" | "new" (the Options SFX SET row; absent = Tuning.sfx_set's default; env GB_SFX wins at boot).
##
## VOLUME MAPPING — deviation from spec §4.3 (reported): §4.3 says db = linear_to_db(v) with the
## premise "100% = 0 dB = unchanged from today". That premise is false for the Music bus, which is
## baked at -8 dB in default_bus_layout.tres. The literal formula would slam Music to 0 dB on boot
## (+8 dB louder than today) — violating the spec's OWN overriding non-negotiable that the default
## boot behave byte-for-byte identically to today. So each bus's designed baseline dB (captured once
## at boot) is the "100%" reference: db = baseline + linear_to_db(v), floored to silence below ~1%.
## For Master/SFX (baseline 0 dB) this is identical to §4.3; only Music (baseline -8 dB) differs, and
## only to PRESERVE today's mix. The linear 0..1 value is what gets stored, per §4.3.

const PATH := "user://settings.cfg"
const SILENCE_DB := -80.0
const BUSES := {"master": "Master", "music": "Music", "sfx": "SFX"}
# WK-163: extra buses that follow a slider (same baseline + linear_to_db(v) rule). The Stingers bus (KO / goal / match-win
# payoffs, routed past the SFX compressor) is SFX to the player, so the SFX slider drives it too.
const LINKED_BUSES := {"sfx": ["Stingers"]}

# --- UNLOCK PROGRESSION (v6_party_gimmicks_circuits.md §4) ---
# Retention layer: circuits unlock as you play. The unlock chain ORDER lives in circuits.json
# (top-level "order") so progression reads DATA, not a hardcoded chain. Trigger = mastery-first with a
# pity fallback: circuit N+1 unlocks when circuit N is WON, OR after UNLOCK_PITY_MATCHES plays of N
# (whichever first). The first FREE_CIRCUITS circuits in the chain are always unlocked (owner ruling
# 2026-07-16: at least 3 party circuits available at launch; only 4+ gate). BRAWL-only; other modes
# and the SINGLE/RANDOM sandbox never gate.
const CIRCUITS_PATH := "res://levels/circuits.json"
const UNLOCK_PITY_MATCHES := 3
const FREE_CIRCUITS := 3   # first N circuits in circuits.json "order" are launch-unlocked

# --- SPORTS court unlock (v8_sports_courts.md §4.3) --- Sports courts unlock through the SAME
# [progression] block. A court's "unlock" rule (from sports_courts.json) is one of: "always"; a
# cross-mode "circuit:<id>" (cleared BRAWL circuit -> reuses circuits_cleared); "sports_matches:N";
# or "sports_wins:N" (the marquee chaos-finale gate). Sports counters are Sports-specific so BRAWL
# play never unlocks a Sports court and vice-versa.
# WK-114 (SP-12a): a rule may list ALTERNATIVES joined by "|" ("sports_matches:3|circuit:scrapworks"):
# the court opens when ANY one is met, so a sports-only couch reaches it by sports play while the old
# Brawl-circuit path (and every save that already used it) keeps working. The FIRST alternative is the
# one the locked card shows. A newly opened court sets pending_court_unlock (the court-select banner).
const SPORTS_COURTS_PATH := "res://levels/sports_courts.json"
var _sports_court_rules: Dictionary = {}   # cached court_id -> unlock rule string

# --- v11 COSMETIC FLAIR (v11_cosmetic_unlock_track.md) --- One cumulative-KO ladder of pure-cosmetic
# items (levels/flair.json — DATA, tune there). Currency = total_kills, fed RAW CREDITED Brawl KOs at
# MATCH_END (PartyMatch._record_kill_bank -> record_brawl_kills; §5.1 corrections). The unlocked set
# is DERIVED (threshold <= total_kills), never stored. One device-wide equip slot for human P1.
const FLAIR_PATH := "res://levels/flair.json"
var _flair_cache: Array = []               # cached ordered item dicts from flair.json

var master: float = 1.0
var music: float = 1.0
var sfx: float = 1.0
var fullscreen: bool = false
# WK-44 (CC-3.6 / R-32 / C-30): Options RUMBLE toggle + SCREEN SHAKE OFF / LOW / FULL.
enum { SHAKE_OFF = 0, SHAKE_LOW = 1, SHAKE_FULL = 2 }
var rumble: bool = true
var screen_shake: int = SHAKE_FULL
# AUD-2: Options MUSIC SET row (CLASSIC = Tuning.music_set "old", NEW = "new"). Persisted as [audio] music_set. "" = never chosen
# (the file predates AUD-2, or the owner never touched the row): Tuning's authored default stands. Env GB_MUSIC=old|new wins at
# boot over the saved value (QA recordings); a change made in the Options row during the session applies live either way.
var music_set: String = ""
# AUD-3: Options SFX SET row (CLASSIC = Tuning.sfx_set "old", NEW = "new"), persisted as [audio] sfx_set; same rules as music_set
# ("" = never chosen -> Tuning's default; env GB_SFX=old|new wins at boot; a change in the row applies live).
var sfx_set: String = ""

# progression state (persisted in [progression])
var matches_played: int = 0
var matches_won: int = 0
var total_kills: int = 0
var sports_matches: int = 0     # Sports matches finished (any result) — "sports_matches:N" unlock gate
var sports_wins: int = 0        # Sports matches WON by a human — "sports_wins:N" unlock gate
var circuits_cleared: PackedStringArray = PackedStringArray()   # ids of circuits WON (mastery set)
var pending_unlock: String = ""                                 # one id to celebrate next ArenaSelect (consume-once)
var equipped_flair: String = ""                                 # v11: equipped flair item id ("" = stock look)
var pending_flair_unlock: String = ""                           # v11: one id to celebrate next Herd Lobby entry (consume-once)
var pending_court_unlock: String = ""                           # WK-114: court ids (CSV) owed a banner on the next court select that shows them
var _circuit_plays: Dictionary = {}                             # circuit_id -> matches played on it (pity path)
var _circuit_order: Array = []                                  # cached unlock chain from circuits.json

var _baseline_db: Dictionary = {}   # bus name -> designed baseline dB from the layout (100% reference)

func _ready() -> void:
	_capture_baselines()
	_load()
	_apply_all()

## Snapshot each bus's layout dB BEFORE we ever write to it, so 100% maps to today's mix.
func _capture_baselines() -> void:
	for key in BUSES:
		var bus_name: String = BUSES[key]
		var idx := AudioServer.get_bus_index(bus_name)
		_baseline_db[bus_name] = AudioServer.get_bus_volume_db(idx) if idx >= 0 else 0.0
	for key in LINKED_BUSES:   # WK-163
		for bus_name in LINKED_BUSES[key]:
			var li := AudioServer.get_bus_index(str(bus_name))
			_baseline_db[str(bus_name)] = AudioServer.get_bus_volume_db(li) if li >= 0 else 0.0

# ------------------------------------------------------------------- public API (Options screen)

func set_master(v: float) -> void:
	master = clampf(v, 0.0, 1.0)
	_apply_bus("master")
	_save()

func set_music(v: float) -> void:
	music = clampf(v, 0.0, 1.0)
	_apply_bus("music")
	_save()

func set_sfx(v: float) -> void:
	sfx = clampf(v, 0.0, 1.0)
	_apply_bus("sfx")
	_save()

func set_fullscreen(b: bool) -> void:
	fullscreen = b
	_apply_fullscreen()
	_save()

## WK-44: RUMBLE on/off. Off stops any pad that is still buzzing right away.
func set_rumble(b: bool) -> void:
	rumble = b
	if not b:
		for id in Input.get_connected_joypads():
			Input.stop_joy_vibration(id)
	_save()

## WK-44: SCREEN SHAKE level (SHAKE_OFF / SHAKE_LOW / SHAKE_FULL).
func set_screen_shake(level: int) -> void:
	screen_shake = clampi(level, SHAKE_OFF, SHAKE_FULL)
	_save()

## AUD-2: MUSIC SET row (CLASSIC / NEW). Applies live: Tuning.music_set + the music voice restarts its current slot in the
## chosen set (AudioManager.restart_music_slot). No-op when the set is already active.
func set_music_set(v: String) -> void:
	var nv: String = "new" if v == "new" else "old"
	music_set = nv
	_save()
	if Tuning.music_set == nv:
		return
	Tuning.music_set = nv
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("restart_music_slot"):
		am.call("restart_music_slot")

## AUD-3: SFX SET row (CLASSIC / NEW). Applies live: Tuning.sfx_set + AudioManager.apply_sfx_set (the next one-shot plays the chosen
## set; a running WK-116 crowd loop swaps file in place). No-op when the set is already active.
func set_sfx_set(v: String) -> void:
	var nv: String = "new" if v == "new" else "old"
	sfx_set = nv
	_save()
	if Tuning.sfx_set == nv:
		return
	Tuning.sfx_set = nv
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("apply_sfx_set"):
		am.call("apply_sfx_set")

## AUD-3: true when env GB_SFX pins the SFX set at boot (the saved [audio] sfx_set is then not applied).
func sfx_env_pinned() -> bool:
	var e: String = OS.get_environment("GB_SFX").strip_edges().to_lower()
	return e == "old" or e == "new"

## AUD-2: true when env GB_MUSIC pins the set at boot (the saved [audio] music_set is then not applied).
func music_env_pinned() -> bool:
	var e: String = OS.get_environment("GB_MUSIC").strip_edges().to_lower()
	return e == "old" or e == "new"

## WK-44: the multiplier Juice applies to every camera trauma add (0 = OFF, Tuning.screen_shake_low_mult = LOW).
func shake_mult() -> float:
	match screen_shake:
		SHAKE_OFF:
			return 0.0
		SHAKE_LOW:
			return Tuning.screen_shake_low_mult
	return 1.0

# ------------------------------------------------------------------- apply

func _apply_all() -> void:
	_apply_bus("master")
	_apply_bus("music")
	_apply_bus("sfx")
	_apply_fullscreen()

func _apply_bus(key: String) -> void:
	var bus_name: String = BUSES[key]
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var v: float = get(key)
	var baseline: float = _baseline_db.get(bus_name, 0.0)
	var db: float = SILENCE_DB if v <= 0.01 else baseline + linear_to_db(v)
	AudioServer.set_bus_volume_db(idx, db)
	for linked in LINKED_BUSES.get(key, []):   # WK-163
		var li := AudioServer.get_bus_index(str(linked))
		if li >= 0:
			var lb: float = _baseline_db.get(str(linked), 0.0)
			AudioServer.set_bus_volume_db(li, SILENCE_DB if v <= 0.01 else lb + linear_to_db(v))

func _apply_fullscreen() -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)

# ------------------------------------------------------------------- persistence

func _load() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(PATH)
	if err != OK:
		_save()   # first run — write defaults so the file exists
		return
	master = clampf(float(cfg.get_value("audio", "master", 1.0)), 0.0, 1.0)
	music = clampf(float(cfg.get_value("audio", "music", 1.0)), 0.0, 1.0)
	sfx = clampf(float(cfg.get_value("audio", "sfx", 1.0)), 0.0, 1.0)
	fullscreen = bool(cfg.get_value("video", "fullscreen", false))
	screen_shake = clampi(int(cfg.get_value("video", "screen_shake", SHAKE_FULL)), SHAKE_OFF, SHAKE_FULL)   # WK-44
	rumble = bool(cfg.get_value("controls", "rumble", true))   # WK-44
	var ms: String = str(cfg.get_value("audio", "music_set", "")).strip_edges().to_lower()   # AUD-2
	music_set = ms if ms == "old" or ms == "new" else ""   # AUD-2
	if music_set != "" and not music_env_pinned():   # AUD-2: env GB_MUSIC (read by Tuning._ready, an earlier autoload) wins
		Tuning.music_set = music_set   # AUD-2
	var ss: String = str(cfg.get_value("audio", "sfx_set", "")).strip_edges().to_lower()   # AUD-3
	sfx_set = ss if ss == "old" or ss == "new" else ""   # AUD-3
	if sfx_set != "" and not sfx_env_pinned():   # AUD-3: env GB_SFX (read by Tuning._ready, an earlier autoload) wins
		Tuning.sfx_set = sfx_set   # AUD-3
	matches_played = int(cfg.get_value("progression", "matches_played", 0))
	matches_won = int(cfg.get_value("progression", "matches_won", 0))
	total_kills = int(cfg.get_value("progression", "total_kills", 0))
	sports_matches = int(cfg.get_value("progression", "sports_matches", 0))
	sports_wins = int(cfg.get_value("progression", "sports_wins", 0))
	circuits_cleared = _split_csv(str(cfg.get_value("progression", "circuits_cleared", "")))
	_circuit_plays = _parse_plays(str(cfg.get_value("progression", "circuit_plays", "")))
	pending_unlock = str(cfg.get_value("progression", "pending_unlock", ""))
	equipped_flair = str(cfg.get_value("progression", "equipped_flair", ""))
	pending_flair_unlock = str(cfg.get_value("progression", "pending_flair_unlock", ""))
	pending_court_unlock = str(cfg.get_value("progression", "pending_court_unlock", ""))   # WK-114
	var owed := PackedStringArray()   # WK-114: a stale / unknown id never fires a banner (no rewrite needed: the next save drops it)
	for pc in pending_court_unlock.split(",", false):
		if _court_unlock_rule(pc) != "" and is_court_unlocked(pc):
			owed.append(pc)
	pending_court_unlock = ",".join(owed)
	_sanitize_progression()
	_sanitize_flair()

## Self-heal a corrupt/partial save so the cleared set is always a CONSISTENT PREFIX of the order chain
## (CD 2026-07-06 #3). A circuit can only legitimately be "cleared" if it was UNLOCKABLE when won: its
## predecessor must itself be legitimately cleared OR pity-played (>= UNLOCK_PITY_MATCHES). Walking the
## order once and dropping any cleared entry whose predecessor isn't legit trims dev-test artifacts (e.g.
## `scrapworks` cleared while `meadow_mile` was only played once) back to a valid state. Rewrites the save
## once if anything changed so the fix persists. Does NOT invent unlocks — it only removes impossible ones.
func _sanitize_progression() -> void:
	var order := _get_circuit_order()
	if order.is_empty() or circuits_cleared.is_empty():
		return
	var clean := PackedStringArray()
	for i in range(order.size()):
		var cid := str(order[i])
		if not circuits_cleared.has(cid):
			continue
		if i < FREE_CIRCUITS:
			clean.append(cid)   # launch-unlocked prefix is always unlockable
			continue
		var pred := str(order[i - 1])
		var pred_ok: bool = clean.has(pred) or int(_circuit_plays.get(pred, 0)) >= UNLOCK_PITY_MATCHES
		if pred_ok:
			clean.append(cid)
		# else: drop cid (and, because clean won't hold it, any successor that depended on it)
	if clean != circuits_cleared:
		push_warning("Settings: sanitized inconsistent circuits_cleared %s -> %s" % [circuits_cleared, clean])
		circuits_cleared = clean
		_save()

## v11 §5.3 flair self-heal (same discipline as _sanitize_progression; NEVER touches circuit fields):
## total_kills coerced >= 0; equipped_flair / pending_flair_unlock must each be a KNOWN id in flair.json
## whose threshold is already met, else reset to "" — log a warning + rewrite the save once.
func _sanitize_flair() -> void:
	var changed := false
	if total_kills < 0:
		push_warning("Settings: sanitized negative total_kills %d -> 0" % total_kills)
		total_kills = 0
		changed = true
	if equipped_flair != "" and not is_flair_unlocked(equipped_flair):
		push_warning("Settings: sanitized invalid equipped_flair '%s' -> ''" % equipped_flair)
		equipped_flair = ""
		changed = true
	if pending_flair_unlock != "" and not is_flair_unlocked(pending_flair_unlock):
		push_warning("Settings: sanitized invalid pending_flair_unlock '%s' -> ''" % pending_flair_unlock)
		pending_flair_unlock = ""
		changed = true
	if changed:
		_save()

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master)
	cfg.set_value("audio", "music", music)
	cfg.set_value("audio", "sfx", sfx)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("video", "screen_shake", screen_shake)   # WK-44
	cfg.set_value("controls", "rumble", rumble)            # WK-44
	if music_set != "":   # AUD-2: only once the row has been used (an untouched file keeps Tuning's default)
		cfg.set_value("audio", "music_set", music_set)   # AUD-2
	if sfx_set != "":   # AUD-3: only once the SFX SET row has been used
		cfg.set_value("audio", "sfx_set", sfx_set)   # AUD-3
	cfg.set_value("progression", "matches_played", matches_played)
	cfg.set_value("progression", "matches_won", matches_won)
	cfg.set_value("progression", "total_kills", total_kills)
	cfg.set_value("progression", "sports_matches", sports_matches)
	cfg.set_value("progression", "sports_wins", sports_wins)
	cfg.set_value("progression", "circuits_cleared", ",".join(circuits_cleared))
	cfg.set_value("progression", "circuit_plays", _plays_to_str())
	cfg.set_value("progression", "pending_unlock", pending_unlock)
	cfg.set_value("progression", "equipped_flair", equipped_flair)
	cfg.set_value("progression", "pending_flair_unlock", pending_flair_unlock)
	if pending_court_unlock != "":   # WK-114: only while a banner is owed (a save that never earned one is unchanged)
		cfg.set_value("progression", "pending_court_unlock", pending_court_unlock)
	cfg.save(PATH)

# ------------------------------------------------------------------- progression API (v6 §4)

## Record a finished CIRCUIT match (call at MATCH_END, BRAWL circuit matches only -- v6 §4.2).
## Bumps counters + per-circuit play count; a WIN adds the circuit to the mastery set. If the result
## newly unlocks a circuit, sets `pending_unlock` (the one-shot ArenaSelect celebration). Write-through.
## v11 §5.1(1): kill-banking is SPLIT out of this — total_kills is fed by record_brawl_kills for EVERY
## finished Brawl match (RANDOM/SINGLE/CIRCUIT); this keeps only the circuit mastery/pity recording.
func record_match_result(circuit_id: String, won: bool) -> void:
	var before := _unlocked_set()
	matches_played += 1
	if circuit_id != "":
		_circuit_plays[circuit_id] = int(_circuit_plays.get(circuit_id, 0)) + 1
	if won:
		matches_won += 1
		if circuit_id != "" and not circuits_cleared.has(circuit_id):
			circuits_cleared.append(circuit_id)
	# detect a newly-unlocked circuit (diff the derived unlocked-set before vs after)
	for cid in _unlocked_set():
		if not before.has(cid):
			pending_unlock = str(cid)
			break
	_save()

## True if a circuit is playable: the first FREE_CIRCUITS in the chain are always unlocked (owner
## ruling 2026-07-16); any later one is unlocked once its PREDECESSOR in the chain is WON (in
## circuits_cleared) OR played UNLOCK_PITY_MATCHES times.
## A circuit not present in the order chain is treated as ungated (true) -- SINGLE/RANDOM never call this.
##
## PREFIX-INTEGRITY GUARD (CD 2026-07-06 #3): the unlock walk is RECURSIVE — a circuit is unlocked only
## if its predecessor is ITSELF genuinely unlocked AND (cleared OR pity-played). This makes the unlocked
## region always a consistent PREFIX of the order chain, so a corrupt/partial save (e.g. `scrapworks`
## marked cleared while `meadow_mile` was never cleared/pity-played) can NEVER present a later circuit as
## open while an earlier one reads locked. Normal progression is unchanged: winning/pity the predecessor
## still unlocks the next circuit in order.
func is_circuit_unlocked(circuit_id: String) -> bool:
	var order := _get_circuit_order()
	var idx := order.find(circuit_id)
	if idx < FREE_CIRCUITS:
		return true   # launch-unlocked prefix (or not in the chain, find() = -1) -> ungated
	var pred := str(order[idx - 1])
	if not is_circuit_unlocked(pred):
		return false  # predecessor not genuinely reachable -> this one can't be either
	if circuits_cleared.has(pred):
		return true
	return int(_circuit_plays.get(pred, 0)) >= UNLOCK_PITY_MATCHES

## Return + clear the one-shot pending unlock (drives the ArenaSelect celebration). Empty if none.
func take_pending_unlock() -> String:
	var p := pending_unlock
	if p != "":
		pending_unlock = ""
		_save()
	return p

## The circuit that must be cleared/played to unlock `circuit_id` (its predecessor), or "" if none.
func unlock_predecessor(circuit_id: String) -> String:
	var order := _get_circuit_order()
	var idx := order.find(circuit_id)
	if idx <= 0:
		return ""
	return str(order[idx - 1])

## How many more plays of the predecessor until the pity path unlocks `circuit_id` (>=1), or 0.
func pity_matches_remaining(circuit_id: String) -> int:
	var pred := unlock_predecessor(circuit_id)
	if pred == "":
		return 0
	return maxi(0, UNLOCK_PITY_MATCHES - int(_circuit_plays.get(pred, 0)))

# ------------------------------------------------------------------- v11 FLAIR progression

## Bank RAW CREDITED Brawl KOs at MATCH_END (v11 §2.1/§5.1(2)). `k` = the sum of the runner's raw
## per-human-slot credited-kill tallies (self-falls never decrement it). If banking crosses >= 1
## threshold, pending_flair_unlock is set to the HIGHEST newly-crossed item (celebration fires once,
## §2.4). Write-through. Only PartyMatch._record_kill_bank (finished BRAWL matches) calls this.
func record_brawl_kills(k: int) -> void:
	if k <= 0:
		return
	var before := total_kills
	total_kills += k
	var best_id := ""
	var best_thr := -1
	for it in flair_items():
		var thr := int((it as Dictionary).get("threshold", 0))
		if thr > before and thr <= total_kills and thr > best_thr:
			best_thr = thr
			best_id = str((it as Dictionary).get("id", ""))
	if best_id != "":
		pending_flair_unlock = best_id
	_save()

## Cached ordered item list from flair.json (each entry {id, name, channel, threshold, params}).
func flair_items() -> Array:
	if not _flair_cache.is_empty():
		return _flair_cache
	if FileAccess.file_exists(FLAIR_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FLAIR_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			var items: Variant = (parsed as Dictionary).get("items", [])
			if typeof(items) == TYPE_ARRAY:
				for it in (items as Array):
					if typeof(it) == TYPE_DICTIONARY and str((it as Dictionary).get("id", "")) != "":
						_flair_cache.append(it as Dictionary)
	return _flair_cache

## The catalog entry for `id`, or {} if unknown.
func flair_item(id: String) -> Dictionary:
	for it in flair_items():
		if str((it as Dictionary).get("id", "")) == id:
			return it as Dictionary
	return {}

## Unlocked = DERIVED, never stored (v11 §2.1): known id AND threshold <= total_kills.
func is_flair_unlocked(id: String) -> bool:
	var it := flair_item(id)
	return not it.is_empty() and total_kills >= int(it.get("threshold", 0))

## The equipped item's full catalog entry, or {} (none equipped / no longer valid). The runner hands
## this to the human P1 Player at spawn (never in SPORTS — v11 §2.3).
func equipped_flair_item() -> Dictionary:
	if equipped_flair == "" or not is_flair_unlocked(equipped_flair):
		return {}
	return flair_item(equipped_flair)

## The next item still locked (lowest threshold > total_kills), or {} when the ladder is complete.
func next_locked_flair() -> Dictionary:
	var best: Dictionary = {}
	for it in flair_items():
		var thr := int((it as Dictionary).get("threshold", 0))
		if thr > total_kills and (best.is_empty() or thr < int(best.get("threshold", 0))):
			best = it as Dictionary
	return best

## Equip a flair item ("" = NONE / stock). Locked or unknown ids are refused (C9). Write-through.
func set_equipped_flair(id: String) -> void:
	if id != "" and not is_flair_unlocked(id):
		return
	equipped_flair = id
	_save()

## Return + clear the one-shot pending flair unlock (drives the Herd Lobby celebration —
## twin of take_pending_unlock). Empty if none.
func take_pending_flair_unlock() -> String:
	var p := pending_flair_unlock
	if p != "":
		pending_flair_unlock = ""
		_save()
	return p

# ------------------------------------------------------------------- SPORTS progression (v8 §4.3)

## Record a finished SPORTS match (call at MATCH_END, Sports mode only — PartyMatch._record_sports_
## progression). Bumps the Sports match counter; a HUMAN win also bumps the Sports-wins counter (the
## chaos-finale gate). Write-through. BRAWL/TRIALS/GAUNTLET never call this.
func record_sports_result(human_won: bool) -> void:
	var before := _unlocked_courts()   # WK-114: diff the open-court set so a newly opened court gets its banner
	sports_matches += 1
	if human_won:
		sports_wins += 1
	var owed := pending_court_unlock.split(",", false)
	for cid in _unlocked_courts():
		if not before.has(cid) and not owed.has(cid):
			owed.append(cid)   # every newly opened court, sports_courts.json order (twin of pending_unlock)
	pending_court_unlock = ",".join(owed)
	_save()

## WK-114: ids of every court whose unlock rule is currently met (sports_courts.json order).
func _unlocked_courts() -> PackedStringArray:
	_court_unlock_rule("")   # fills the rule cache
	var out := PackedStringArray()
	for cid in _sports_court_rules.keys():
		if is_court_unlocked(str(cid)):
			out.append(str(cid))
	return out

## WK-114: return + clear the owed court banners for the courts on THIS shelf (`on_shelf` ids); a court the shelf
## doesn't show (a ROCKETBALL court on DROPSHOT's court select) stays owed. Empty if none.
func take_pending_courts(on_shelf: PackedStringArray) -> PackedStringArray:
	var taken := PackedStringArray()
	var kept := PackedStringArray()
	for pc in pending_court_unlock.split(",", false):
		if on_shelf.has(pc):
			taken.append(pc)
		else:
			kept.append(pc)
	if not taken.is_empty():
		pending_court_unlock = ",".join(kept)
		_save()
	return taken

## True if a Sports court is playable (v8 §4.3). Reads the court's "unlock" rule from
## sports_courts.json: "always" (or absent/unknown court) -> open; "circuit:<id>" -> that BRAWL
## circuit is in circuits_cleared; "sports_matches:N" -> sports_matches >= N; "sports_wins:N" ->
## sports_wins >= N. An unrecognised rule defaults OPEN (never hard-lock in an odd data state).
## WK-114: "a|b|..." -> open if ANY alternative is met.
func is_court_unlocked(court_id: String) -> bool:
	var rule := _court_unlock_rule(court_id)
	if rule == "" or rule == "always":
		return true
	for alt in rule.split("|", false):
		if _court_rule_met(str(alt).strip_edges()):
			return true
	return false

## One unlock alternative (no "|"): "always" / "circuit:<id>" / "sports_matches:N" / "sports_wins:N".
func _court_rule_met(rule: String) -> bool:
	if rule == "" or rule == "always":
		return true
	var parts := rule.split(":")
	var kind := str(parts[0])
	var arg := str(parts[1]) if parts.size() > 1 else ""
	match kind:
		"circuit":
			return circuits_cleared.has(arg)
		"sports_matches":
			return sports_matches >= int(arg)
		"sports_wins":
			return sports_wins >= int(arg)
		_:
			return true

## The unlock-rule string for a court id from sports_courts.json (cached), or "" if the file/court is
## absent (treated as always-open by is_court_unlocked).
func _court_unlock_rule(court_id: String) -> String:
	if _sports_court_rules.is_empty() and FileAccess.file_exists(SPORTS_COURTS_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SPORTS_COURTS_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			var courts: Variant = (parsed as Dictionary).get("courts", [])
			if typeof(courts) == TYPE_ARRAY:
				for c in (courts as Array):
					if typeof(c) == TYPE_DICTIONARY:
						var cid := str((c as Dictionary).get("id", ""))
						if cid != "":
							_sports_court_rules[cid] = str((c as Dictionary).get("unlock", "always"))
	return str(_sports_court_rules.get(court_id, ""))

# ------------------------------------------------------------------- progression helpers

## Cached unlock chain from circuits.json top-level "order" (data-driven; no hardcoded chain).
func _get_circuit_order() -> Array:
	if not _circuit_order.is_empty():
		return _circuit_order
	if FileAccess.file_exists(CIRCUITS_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CIRCUITS_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			var o: Variant = (parsed as Dictionary).get("order", [])
			if typeof(o) == TYPE_ARRAY:
				for c in (o as Array):
					_circuit_order.append(str(c))
	return _circuit_order

## The set of currently-unlocked circuit ids (derived over the order chain), for unlock-diffing.
func _unlocked_set() -> Array:
	var out: Array = []
	for cid in _get_circuit_order():
		if is_circuit_unlocked(str(cid)):
			out.append(str(cid))
	return out

func _split_csv(s: String) -> PackedStringArray:
	var out := PackedStringArray()
	for part in s.split(",", false):
		var t := str(part).strip_edges()
		if t != "":
			out.append(t)
	return out

## Serialize the per-circuit play counts as "id:count,id:count".
func _plays_to_str() -> String:
	var parts: Array[String] = []
	for k in _circuit_plays.keys():
		parts.append("%s:%d" % [str(k), int(_circuit_plays[k])])
	return ",".join(parts)

func _parse_plays(s: String) -> Dictionary:
	var out: Dictionary = {}
	for part in s.split(",", false):
		var kv := str(part).split(":")
		if kv.size() == 2 and str(kv[0]).strip_edges() != "":
			out[str(kv[0]).strip_edges()] = int(str(kv[1]))
	return out
