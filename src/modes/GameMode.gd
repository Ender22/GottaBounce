class_name GameMode
extends RefCounted
## The mode seam (v1_frontend_shell §3). PartyMatch stays the RUNNER (state machine, camera, spawning
## mechanics, HUD host, juice, sudden-death plumbing); a GameMode answers only the decision points a
## second mode would fill differently. PartyMatch instantiates the mode from GameConfig.mode_id via a
## tiny registry and calls it at the seams below. Every method takes the runner (the PartyMatch
## instance) so the mode reads live state through the existing QA contract (players, scores,
## lives_left, bounds, round_stats, ...).
##
## Param name is `runner` (not `match`) because `match` is a reserved GDScript keyword.
##
## BrawlMode is the first (and Phase-1 only) implementation — a verbatim extraction of today's inlined
## PartyMatch rules. See §3.4 for how a hypothetical Gauntlet/Survival mode fills the SAME interface
## with zero runner rewrites.

# --- identity / presentation ---
func id() -> StringName:
	return &""

func display_name() -> String:
	return ""

func hud_scene() -> PackedScene:
	return null

# --- match setup ---
## Read config into the runner: match target/lives, and build the level sequence
## (RANDOM_ALL -> shuffle-bag of the pool; SINGLE -> the single arena).
func configure(_runner, _config: MatchConfig) -> void:
	pass

## Per-slot spawn descriptors: [{human:bool, skin:String, character:String, bot_level:int,
## seed_damage:int, team:int}]. BRAWL: humans then bots.
func spawn_plan(_runner, _config: MatchConfig) -> Array:
	return []

# --- stage lifecycle (called by the runner's state machine at its existing decision points) ---
func next_level_path(_runner) -> String:
	return ""

func is_stage_over(_runner) -> bool:
	return false

## Additive seam (v3_content_plan B.2, TRIALS): when true, the runner polls is_stage_over() EVERY
## combat frame and ends the stage the instant it returns true (a goal reached WITHOUT a death). BRAWL
## leaves this false — its stage end stays death-driven through is_stage_over in _decide_stage_end, so
## this poll is a no-op for BRAWL (C7 parity). A non-kill-race mode overrides it to true.
func polls_goal() -> bool:
	return false

## Additive seam (v4_gauntlet): descriptors for bots to spawn AT THE START of the stage about to begin
## (runner.stage_index). Lets a mode swap its bot roster PER STAGE (GAUNTLET waves). BRAWL/TRIALS return
## [] -> the runner skips the whole block -> byte-for-byte parity (C7). Same descriptor shape as spawn_plan.
func wave_spawn_plan(_runner) -> Array:
	return []

## Additive seam (v5_sports): called at the TAIL of PartyMatch._begin_stage(), after players are placed
## and the wave_spawn_plan block, so a mode can spawn/re-center a stage-scoped PROP (SPORTS re-spawns the
## Ball at kickoff). BRAWL/TRIALS/GAUNTLET inherit this no-op -> byte-for-byte parity (the identical
## argument that protects C7 for wave_spawn_plan). SPORTS is the only override.
func on_stage_ready(_runner) -> void:
	pass

## Called by PartyMatch._bounce_go the instant the stage leaves COUNTDOWN and enters COMBAT (the "GO!").
## Lets a mode kick off a stage-scoped action that must wait for the starting gun (DROPSHOT serves the
## held ball toward the last scorer here). Default no-op -> every other mode is byte-for-byte unchanged.
func on_combat_start(_runner) -> void:
	pass

## WK-248 seam (UI shows state, never owns it): the ball paths the NEXT on_combat_start can produce, predicted untouched from the
## held kickoff ball for `horizon_s` and sampled every `step_s` (world px, one PackedVector2Array per path). The kickoff HUD keeps its
## call off these. Default [] = no ball (Brawl / Trials: the HUD uses spawn blooms instead).
func kickoff_ball_paths(_runner, _horizon_s: float, _step_s: float) -> Array:   # WK-248
	return []

## Additive seam (WK-124): seconds the runner holds the STAGE_END freeze before it moves on. Default =
## Tuning.round_end_freeze (owner-ruled) -> BRAWL/TRIALS/GAUNTLET byte-for-byte. SPORTS returns its own
## goal freeze (the goal banner rides on over the kickoff reset instead).
func stage_end_freeze(_runner) -> float:
	return Tuning.round_end_freeze

## Additive seam (WK-124): seconds between STAGE_INTRO pop-ins (the intro lasts players x this). Default =
## Tuning.intro_pop_stagger -> every other mode unchanged. SPORTS fits all pop-ins into a fixed window so a
## 2v2 restart is no longer than a 1v1.
func intro_pop_stagger(_runner) -> float:
	return Tuning.intro_pop_stagger

## Between-stage SCORE SCREEN opt-in (owner 2026-07-16). When true, the runner inserts a SCOREBOARD
## state after the STAGE_END freeze (skippable, auto-advancing) before loading the next level.
## Default false -> TRIALS/SPORTS keep their exact current stage flow (byte-for-byte parity).
func wants_scoreboard() -> bool:
	return false

## Scoring hook applied on every death. BRAWL: +1 credited kill / -1 self-fall floored at 0.
func on_kill(_runner, _killer_idx: int, _victim_idx: int, _cause) -> void:
	pass

## The match winner's player index, or -1 if the match is not over. BRAWL: strict leader >= target.
func match_winner(_runner) -> int:
	return -1

## {text, color[, subline]} for the stage-end banner (e.g. "COURSE CLEAR!"). No `subline` -> the runner's
## stage deltas line. BRAWL leads with the stage's KOs and puts the survivor in the subline (WK-15 / D-04).
func stage_end_banner(_runner) -> Dictionary:
	return {}

## {text, color, subline} for the match-end banner (e.g. "P1 WINS THE MATCH!").
func match_end_banner(_runner) -> Dictionary:
	return {}

# --- teaching seams (WK-15 / CC-11.1 / audit D-13): presentation descriptors, read once per stage-1 intro ---
## The one-line rule ("SMASH 'EM OFF-SCREEN · FIRST TO 10 KOs"). BRAWL prints it on the stage-1 intro card;
## modes without an intro card show it as the gold goal chip above the controls legend. "" = no rule line.
## Called AFTER next_level_path() for the stage, so a per-course objective (TRIALS) is already known.
func goal_line(_runner) -> String:
	return ""

## The verbs the stage-1 controls legend teaches, in order. Ids ControlsLegend understands:
## "move" / "fly" / "super" / "powerup" / "pause". Default = no powerups (Sports courts / Trials courses spawn
## none by authoring); BRAWL adds "powerup".
func legend_verbs() -> Array:
	return ["move", "fly", "super", "pause"]

## Additive seam (owner 2026-07-18, SPORTS 2v2): a mode may override WHERE player `idx` respawns
## mid-stage (the multi-life _respawn_after_death path). Returns a world Vector2 or null -> the
## runner's default _spawn_at(i) (BRAWL/TRIALS byte-for-byte). SPORTS returns a spawn on the
## player's TEAM side so a mid-rally respawn never drops a defender into the enemy half.
func respawn_position(_runner, _idx: int) -> Variant:
	return null

# --- bot / camera seams (v5_sports bot-play fix) ---
## Additive seam: a mode may override WHERE a bot wants to go this reaction tick, returning a world
## Vector2 objective the bot steers/boosts toward using its EXISTING movement logic. Default null ->
## InputBot falls through to its unchanged nearest_opponent hunt path (BRAWL/TRIALS/GAUNTLET behave
## byte-for-byte as before). SPORTS returns a strike point on the ball (fly there, bump it goalward).
func bot_objective(_runner, _bot_player) -> Variant:
	return null

## Additive seam: a mode may return a FIXED world-space Rect2 the shared camera should frame (fit the
## whole rect on screen) instead of the default player-cluster framing. Default null -> _update_camera
## uses its existing cluster logic UNCHANGED (BRAWL/others byte-for-byte). SPORTS returns the court rect
## so both goal mouths + the ball stay on screen throughout a rally.
func camera_framing(_runner) -> Variant:
	return null

## Additive seam (owner 2026-07-19 trials camera): a mode may return extra world Vector2 points the
## default cluster framing must ALSO keep on screen (e.g. a trial's goal, so the player can SEE where
## to send the ball). Points are clamped to camera_bounds like player positions. Default [] ->
## _update_camera frames players only, byte-for-byte as before.
func camera_focus_points(_runner) -> Array:
	return []

## WK-205b additive QA seam: called once per COMBAT physics tick (PartyMatch._tick_combat), before any stage-end
## decision. SPORTS: telemetry only (Dropshot side probe). TRIALS (WK-252): latches per-goat checkpoints, which only move
## where a fallen goat respawns. Default: nothing.
func combat_tick(_runner) -> void:
	pass

## WK-205b additive QA seam: a mode may add keys to the stage's round_stats record just before PartyMatch appends it
## (stage end and match end finalize). Default: nothing (BRAWL/TRIALS rows unchanged).
func finalize_stage_stats(_runner, _rec: Dictionary) -> void:
	pass
