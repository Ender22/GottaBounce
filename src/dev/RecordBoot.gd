extends Node
## WK-93 match-recording boot (dev tool; launched by tools/record_match.ps1 under Godot Movie Maker).
## Reads `key=value` user args (everything after `--` on the Godot command line), writes the
## GameConfig.match_config for a scripted match, installs the persistent MatchRecorder on the root
## (survives the scene change, logs per-frame player data + events to tools/out/rec/<name>/data.json),
## then changes scene to the match (Arena.tscn). Movie Maker (--write-movie --fixed-fps) renders every
## frame at a deterministic timestep regardless of machine FPS, so the PNGs are a true frame-by-frame record.
##
## Args (all optional):
##   name=<dir>            output folder under tools/out/rec/            (default rec_<unix time>)
##   mode=brawl|rocketball|dropshot|trials                                (default brawl)
##   arena=<level name or res:// path>                                   (default: the mode's rotation)
##   levels=3,3,3,3        bot level per slot; slot 0 (the human seat) becomes a bot too (default 3,3,3,3)
##   seconds=20            seconds of COMBAT to record before quitting   (default 20)
##   seed=<int>            global RNG seed (same seed + same build = comparable before/after)
##   aim_legacy=1          InputBot.aim_sweep_enabled = false (pre-WK-94 aim, for BEFORE recordings)
##   hazard_legacy=1       MovingHazard.legacy_motion = true (pre-WK-96 pendulum, for BEFORE recordings)
##   pendulum_test=<N>     QA fixture: drop a player into a pendulum's path N times (WK-96 contact check)
##   stamp=0               hide the small REC frame/time stamp (default shown)
##   skins=pink | a,b,c,d  WK-245v3 QA mirror rig: every seat (one value) or seat k wears that skin (PartyMatch.wk245_qa_skins;
##                         set after the mode's spawn plan, so teams / bots are unchanged). Name tags v3 spec 9.5 blind find test.
##   ghosts=on|baa|off     WK-37 RULES option (default on = MatchConfig default)
##   lives=<n>             lives per player (default 1)
##   eliminate=0,1         WK-37 QA fixture: ring out these seats 1.5 s into every stage (ghost recordings)
##   circuit=<id>          WK-20e: play a levels/circuits.json circuit in order (e.g. meadow_mile); ignored if arena= is set
##   lock_press=0,1        WK-20e QA fixture: these seats also press super while spawn-protected (hold 0.15-0.55 s, tap at
##                         0.80 s of the blink), so the Brawl spawn-truce padlock + dry click show in the recording
##   ball_shot=x,y,vx,vy   WK-159 QA fixture: 1.0 s into each stage's COMBAT, freeze the goats and fire the ball (Trials puzzle
##                         ball / sports ball) from world (x, y) at (vx, vy); data.json gets a per-frame "ball_track"
##   aim_scrum=1           WK-204 QA fixture: 2.5 s into each stage's COMBAT the other goats ring seat 0 and hold super aimed
##                         at it (staggered), so the recording shows 3 aimers on one target (the merged "!" + pips)
##   keep_human=1          WK-220 QA: seat 0 stays in the "human" group (bot-driven) so its persistent "P1" tag shows all match
##   keep_humans=N         WK-245 QA: seats 0..N-1 are in the "human" group (bot-driven), so P1..PN tags show all match (N=1 = keep_human)
##   kits=skin:team,...    WK-244c QA fixture (sports): seat exactly these goats on these teams, all CPUs, spawn order (e.g.
##                         kits=blue:0,aqua:0,pink:1,wine:1 = spec wk244 set Z). Pair with env GB_WK244C=1 for the team rim.
##   climb=1               WK-210 QA fixture: seat 0 is a ClimbBot that flies at the Trials goal (fly to 30 % tank, then super)
##   course=<k>            WK-210 QA fixture: a Trials recording starts on course index k of the circuit
##   dry_press=1           WK-232b QA fixture: seat 0 is a DryPressBot (Trials: scripted dry super presses A-E on SKY LADDER;
##                         Brawl: every 4 s airborne, fuel set to 5 + a 0.06 s super tap, else the InputBot)

const MATCH_SCENE := "res://scenes/Arena.tscn"
const RECORDER_SCENE := "res://scenes/dev/MatchRecorder.tscn"

static func parse_args() -> Dictionary:
	var d := {}
	for a in OS.get_cmdline_user_args():
		var s := str(a)
		var eq := s.find("=")
		if eq > 0:
			d[s.substr(0, eq).strip_edges()] = s.substr(eq + 1).strip_edges()
	return d

func _ready() -> void:
	var args := parse_args()
	var name_s: String = str(args.get("name", "rec_%d" % int(Time.get_unix_time_from_system())))
	var levels: Array = []
	for t in str(args.get("levels", "3,3,3,3")).split(",", false):
		levels.append(clampi(int(t), 1, 5))
	if levels.is_empty():
		levels = [3, 3, 3, 3]
	levels.resize(mini(levels.size(), MatchConfig.MAX_FIGHTERS))
	if args.has("seed"):
		seed(int(args["seed"]))
	if args.has("music"):   # WK-208 QA: music=1..4 forces gameplay_N (the track draw still consumes the global RNG, so the RNG sequence matches an unforced run)
		AudioManager.music_track_override = clampi(int(args["music"]), 1, 4) - 1
	if str(args.get("music_trim", "1")) == "0":   # WK-208 QA: music_trim=0 = the pre-WK-208 0 dB on every track (A/B baseline)
		Tuning.wk208_music_track_db = [0.0, 0.0, 0.0, 0.0]
	InputBot.aim_sweep_enabled = str(args.get("aim_legacy", "0")) != "1"
	MovingHazard.legacy_motion = str(args.get("hazard_legacy", "0")) == "1"

	SportsMode.wk244c_qa_kits = []  # WK-244c
	for kt in str(args.get("kits", "")).split(",", false):  # WK-244c
		var kp: PackedStringArray = kt.split(":")  # WK-244c
		if kp.size() == 2:  # WK-244c
			SportsMode.wk244c_qa_kits.append([kp[0].strip_edges(), int(kp[1])])  # WK-244c
	GameConfig.reset_to_defaults()
	var cfg: MatchConfig = GameConfig.match_config
	cfg.mode_id = StringName(str(args.get("mode", "brawl")))
	cfg.human_count = 1                     # MatchConfig floor; the recorder swaps this seat to a bot
	cfg.bot_count = levels.size() - 1
	cfg.kills_to_win = 99                   # never end the match mid-recording
	var gm: String = str(args.get("ghosts", "on")).to_lower()
	cfg.ghosts = MatchConfig.Ghosts.OFF if gm == "off" else (MatchConfig.Ghosts.BAA_ONLY if gm == "baa" else MatchConfig.Ghosts.ON)
	cfg.lives_per_player = clampi(int(args.get("lives", "1")), 1, 3)
	var arena: String = str(args.get("arena", ""))
	if arena != "":
		if not arena.begins_with("res://"):
			arena = "res://levels/%s.json" % arena.trim_suffix(".json")
		cfg.arena_mode = MatchConfig.ArenaMode.SINGLE
		cfg.single_arena_path = arena
	elif str(args.get("circuit", "")) != "":   # WK-20e
		cfg.arena_mode = MatchConfig.ArenaMode.CIRCUIT
		cfg.circuit_id = StringName(str(args["circuit"]))

	var sk_over: Array = Array(str(args.get("skins", "")).split(",", false))   # WK-245v3 QA mirror rig
	if sk_over.size() == 1:   # WK-245v3: one skin = every seat
		for _k in range(MatchConfig.MAX_FIGHTERS - 1):
			sk_over.append(sk_over[0])
	PartyMatch.wk245_qa_skins = sk_over   # WK-245v3

	var rec: Node = load(RECORDER_SCENE).instantiate()
	rec.name = "MatchRecorder"
	rec.set("cfg", {
		"name": name_s, "mode": str(cfg.mode_id), "arena": arena, "levels": levels,
		"seconds": float(args.get("seconds", "20")),
		"cap_frames": int(args.get("cap_frames", "0")),   # WK-249 (BUG-5): the --quit-after cap; the recorder finishes just before it
		"aim_legacy": not InputBot.aim_sweep_enabled, "hazard_legacy": MovingHazard.legacy_motion,
		"pendulum_test": int(args.get("pendulum_test", "0")), "stamp": str(args.get("stamp", "1")) != "0",
		"seed": int(args.get("seed", "-1")),
		"ghosts": gm,
		"eliminate": Array(str(args.get("eliminate", "")).split(",", false)).map(func(x): return int(x)),
		"lock_press": Array(str(args.get("lock_press", "")).split(",", false)).map(func(x): return int(x)),   # WK-20e
		"circuit": str(args.get("circuit", "")),   # WK-20e
		"ball_shot": Array(str(args.get("ball_shot", "")).split(",", false)).map(func(x): return float(x)),   # WK-159
		"aim_scrum": int(args.get("aim_scrum", "0")),   # WK-204
		"keep_human": str(args.get("keep_human", "0")) == "1",   # WK-220
		"keep_humans": int(args.get("keep_humans", "0")),   # WK-245
		"climb": str(args.get("climb", "0")) == "1",   # WK-210
		"course": int(args.get("course", "-1")),   # WK-210
		"dry_press": str(args.get("dry_press", "0")) == "1",   # WK-232b
		"skins_override": sk_over,   # WK-245v3
	})
	get_tree().root.add_child.call_deferred(rec)
	get_tree().change_scene_to_file.call_deferred(MATCH_SCENE)
