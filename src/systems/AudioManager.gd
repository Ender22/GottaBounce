extends Node
## AudioManager (INV-12 presentation subscriber). The single owner of sound in GottaBounce:
## a pooled bank of AudioStreamPlayers for SFX (so overlapping hits don't cut each other), a
## looping jetpack-thrust voice, and a music voice. It NEVER calls into gameplay — it only
## SUBSCRIBES to EventBus / KillPipeline signals and reads state read-only. Autoloaded as
## `AudioManager` (below EventBus/KillPipeline/PowerupSystem, which it depends on).
##
## Buses (res://default_bus_layout.tres): Master -> Music, SFX, Stingers. SFX players route to "SFX",
## music/thrust as noted. WK-163: the payoffs (the KO explosion "ko_boom" - OWNER 2026-12-06, goal sax + crowd, match-win cheer) play
## on "Stingers" (own light limiter, NO SFX compressor) via play_sfx opts.bus, so the shared compressor stops flattening
## them against the bed. No class_name (autoload rule); entity types are duck-typed, never
## referenced by class_name at parse time.
##
## Event map lives in owner directive docs/feedback/owner_2026-07-04_arena_variety.md §2.

# --- event -> candidate stream paths (arrays = pick one at random for variation) ---
const SFX := {
	# WK-132: spring_short.ogg = spring.mp3 cut to 0.42 s (fade 0.24-0.42 s; the source rings 0.95 s down to -85 dB
	# and at ~19 bounces/s on Singularity those tails held 7-14 of the 14 voices)
	"bounce":            ["res://assets/sfx/spring_short.ogg", "res://assets/sfx/balloon_pop.mp3"],
	"smash":             ["res://assets/sfx/impact1.mp3", "res://assets/sfx/impact2.mp3", "res://assets/sfx/impact3.mp3"],
	"smash_heavy":       ["res://assets/sfx/slam_tight.ogg"],
	"super_fire":        ["res://assets/sfx/explosion_boss.mp3"],   # owner pick 2026-07-18 (was combo_bigRoar)
	# CD5-02: bright rocket-launch "FSHOOOM" front layer for the super (owner library fire_missile.mp3, leading silence trimmed;
	# 2-5 kHz only 13 dB under the mids vs -28 dB for explosion_boss). Plays on the Stingers bus over the rumble + slam.
	"super_launch":      ["res://assets/sfx/super_launch.ogg"],
	# OWNER 2026-12-06 ("the sound when people die sounds ridiculous, just an explosion sound would be better"): EVERY goat death is
	# now ONE toy explosion, both SFX sets. Replaces the brawl KO's ko_sting (crack + falling 20 st "vanish" sweep) + "death"
	# (mm_quickdie.mp3, a 2.0 s tonal ~420 Hz jingle with a 20 st glide = the "ridiculous" part) + the ring-out woosh, and the sports
	# in-court "death". A bright balloon-pop crack (0-40 ms, +5..+8 dB over the body above 2 kHz) on a pitched-up, sub-cut boom with
	# a crunch debris layer; 0.85-0.95 s, 0 voiced frames, no pitch glide. Deliberately unlike the bomb "explode" (explosion_01: a dark 126 Hz
	# whump, soft attack). Provenance, recipe + measurements: assets/sfx/LICENSES.md (OWNER goat-death explosion section).
	"ko_boom":           ["res://assets/sfx/ko_boom_01.ogg", "res://assets/sfx/ko_boom_02.ogg", "res://assets/sfx/ko_boom_03.ogg"],
	"death_whoosh":      ["res://assets/sfx/woosh.mp3"],   # WK-132 hazard_whoosh ambience only (no longer a KO layer: OWNER 2026-12-06)
	# OWNER 2026-12-06 ("goats getting hurt sound like a weird old man moaning"): was enemyHurt_01/02.mp3 (0.6 s growly vowel
	# moans, overlapping into a drone in a scramble). Now a non-vocal rubber "thwap" (0.16 s) / heavier "thwack" + body (0.26 s),
	# 0 voiced frames; provenance + measurements in assets/sfx/LICENSES.md (OWNER goat-hurt section). Same files in the NEW set.
	"damage_1":          ["res://assets/sfx/hurt_thwap_1a.ogg", "res://assets/sfx/hurt_thwap_1b.ogg"],
	"damage_2":          ["res://assets/sfx/hurt_thwap_2a.ogg", "res://assets/sfx/hurt_thwap_2b.ogg"],
	"heal":              ["res://assets/sfx/pickup_health.mp3"],
	"powerup_pickup":    ["res://assets/sfx/pickup_bubble.mp3"],
	"powerup_activate":  ["res://assets/sfx/pullOutItem.mp3"],
	"countdown":         ["res://assets/sfx/countdown_beep.mp3"],
	"countdown_final":   ["res://assets/sfx/countdown_beep_final.mp3"],
	"mine_beep":         ["res://assets/sfx/mine_beep.ogg"],   # WK-266b: Bomb.gd telegraph blip = countdown_beep's first 90 ms (Tuning.bomb_beep_key)
	"go":                ["res://assets/sfx/game_start.mp3"],
	"first_blood":       ["res://assets/sfx/awYeah.mp3"],
	"two_left":          ["res://assets/sfx/combo_preBreak.mp3"],
	"match_win":         ["res://assets/sfx/rewardCheer.mp3"],
	"ui_click":          ["res://assets/sfx/btnClick_Start.mp3"],
	"explode":           ["res://assets/sfx/explosion_01.mp3"],
	# --- SPORTS (WK-105 / SP-01). Kenney CC0 + owner library; provenance in assets/sfx/LICENSES.md ---
	"ball_hit":          ["res://assets/sfx/kenney_impactPunch_medium_000.ogg", "res://assets/sfx/kenney_impactPunch_medium_001.ogg",
	                      "res://assets/sfx/kenney_impactPunch_medium_002.ogg", "res://assets/sfx/kenney_impactPunch_medium_003.ogg",
	                      "res://assets/sfx/kenney_impactPunch_medium_004.ogg"],
	"ball_body":         ["res://assets/sfx/kenney_impactSoft_heavy_000.ogg", "res://assets/sfx/kenney_impactSoft_heavy_001.ogg"],
	"ball_power":        ["res://assets/sfx/kenney_impactPunch_heavy_000.ogg", "res://assets/sfx/kenney_impactPunch_heavy_002.ogg",
	                      "res://assets/sfx/kenney_impactPunch_heavy_004.ogg"],
	"goal_red":          ["res://assets/sfx/kenney_jingles_SAX02.ogg"],   # rising sax run: RED's goal
	"goal_blue":         ["res://assets/sfx/kenney_jingles_SAX10.ogg"],   # rising sax run: BLUE's goal
	"goal_crowd":        ["res://assets/sfx/rewardCheer.mp3"],
	"own_goal":          ["res://assets/sfx/kenney_jingles_SAX07.ogg"],   # descending wah-wah-waaah
	"own_goal_groan":    ["res://assets/sfx/awNo.mp3"],
	"sports_fall":       ["res://assets/sfx/lower.mp3"],                  # slide-whistle whoop down a hole
	"tile_crack":        ["res://assets/sfx/kenney_impactPlank_medium_000.ogg", "res://assets/sfx/kenney_impactPlank_medium_001.ogg",
	                      "res://assets/sfx/kenney_impactPlank_medium_002.ogg"],   # WK-121 Dropshot tile hit 1
	"tile_break":        ["res://assets/sfx/crunch.mp3"],                 # WK-121 Dropshot tile hit 2 (hole opens)
	"tile_break_body":   ["res://assets/sfx/kenney_impactWood_medium_000.ogg", "res://assets/sfx/kenney_impactWood_medium_001.ogg"],
	# --- WK-53 bleat / taunt: one freesound CC0 goat per hero (provenance in assets/sfx/LICENSES.md). Keys are
	# "bleat_<hero>" (living) / "bleat_ghost_<hero>" (ghost variant: band-limited + vibrato + echo baked in). ---
	"bleat_butch":       ["res://assets/sfx/bleat_butch.ogg"],
	"bleat_billy":       ["res://assets/sfx/bleat_billy.ogg"],
	"bleat_vex":         ["res://assets/sfx/bleat_vex.ogg"],
	"bleat_ziggy":       ["res://assets/sfx/bleat_ziggy.ogg"],
	"bleat_pogo":        ["res://assets/sfx/bleat_pogo.ogg"],
	"bleat_puff":        ["res://assets/sfx/bleat_puff.ogg"],
	"bleat_ghost_butch": ["res://assets/sfx/bleat_ghost_butch.ogg"],
	"bleat_ghost_billy": ["res://assets/sfx/bleat_ghost_billy.ogg"],
	"bleat_ghost_vex":   ["res://assets/sfx/bleat_ghost_vex.ogg"],
	"bleat_ghost_ziggy": ["res://assets/sfx/bleat_ghost_ziggy.ogg"],
	"bleat_ghost_pogo":  ["res://assets/sfx/bleat_ghost_pogo.ogg"],
	"bleat_ghost_puff":  ["res://assets/sfx/bleat_ghost_puff.ogg"],
	# WK-241f: the four new goats (ElevenLabs SFX v3, assets/sfx/LICENSES.md WK-241f rows; tools/audio/render_bleats_241f.sh).
	"bleat_mope":        ["res://assets/sfx/bleat_mope.ogg"],         # WK-241f
	"bleat_imp":         ["res://assets/sfx/bleat_imp.ogg"],          # WK-241f
	"bleat_grit":        ["res://assets/sfx/bleat_grit.ogg"],         # WK-241f
	"bleat_chivo":       ["res://assets/sfx/bleat_chivo.ogg"],        # WK-241f
	"bleat_ghost_mope":  ["res://assets/sfx/bleat_ghost_mope.ogg"],   # WK-241f
	"bleat_ghost_imp":   ["res://assets/sfx/bleat_ghost_imp.ogg"],    # WK-241f
	"bleat_ghost_grit":  ["res://assets/sfx/bleat_ghost_grit.ogg"],   # WK-241f
	"bleat_ghost_chivo": ["res://assets/sfx/bleat_ghost_chivo.ogg"],  # WK-241f
	# --- WK-26 super-aim wind-up: the owner's lower.mp3 slide whistle, tonal part reversed + stretched to the 2 s fuse
	# (a rising 250 Hz -> 1.2 kHz "fweeeep" that tops out at the auto-fire). Provenance in assets/sfx/LICENSES.md. ---
	"super_aim":         ["res://assets/sfx/super_aim.ogg"],
	# --- WK-131 Rocketball kickoff gates (brief docs/briefs/kickoff_gate_2026-11-15.md §11; provenance in LICENSES.md) ---
	# gate_clonk: hollow wood-block knock (Kenney impactWood, ~230 Hz body, pitched up into 250-400 Hz) + a quiet low spring
	# "boing" tail layered in _on_kickoff_gate_hit. gate_whine: the wind-up ratchet is TICKS (one per warning swing peak,
	# 3 -> 8 per s, emitted by the gate so sound and brightness lock) - a toy click, pitch rising. whistle_double: referee pea
	# whistle "TWEET-TWEET" derived from the owner's slide-whistle recording (lower.mp3). crowd_ooh: NO crowd "ooh" exists in
	# the library and audio is never downloaded -> silent placeholder until the sound-designer sources a CC0 one (WK-131b).
	"gate_clonk":        ["res://assets/sfx/kenney_impactWood_medium_000.ogg", "res://assets/sfx/kenney_impactWood_medium_001.ogg"],
	"gate_boing":        ["res://assets/sfx/spring_short.ogg"],
	"gate_whine":        ["res://assets/sfx/btnClick_Start.mp3"],
	"whistle_double":    ["res://assets/sfx/whistle_double.ogg"],
	"crowd_ooh":         [],
	# --- WK-20e spawn-truce dry click (spec wk20d §4.2): a super press the truce dropped. Kenney impactPlank crack (CC0,
	# already licensed for tile_crack; 40 ms, ~2.2 kHz) pitched up + quiet = a small dry "tk", not a menu click. ---
	"super_locked":      ["res://assets/sfx/kenney_impactPlank_medium_000.ogg", "res://assets/sfx/kenney_impactPlank_medium_001.ogg",
	                      "res://assets/sfx/kenney_impactPlank_medium_002.ogg"],   # WK-20e
	# --- WK-116 PRESSURE NETS (spec docs/specs/wk116_long_rally_2026-11-15.md §5; provenance in LICENSES.md). ka-CHUNK = a pitched-up
	# wood knock ("ka") then a low heavy punch ("CHUNK") 70 ms later (+ slam on step 2); OOOH = the goal crowd slowed. The murmur bed
	# and the clap-chant loops are derived from rewardCheer.mp3 / Kenney impactPlank (tools/audio/render_wk116_crowd.py). ---
	"pressure_ka":       ["res://assets/sfx/kenney_impactWood_medium_000.ogg", "res://assets/sfx/kenney_impactWood_medium_001.ogg"],
	"pressure_chunk":    ["res://assets/sfx/kenney_impactPunch_heavy_000.ogg", "res://assets/sfx/kenney_impactPunch_heavy_002.ogg",
	                      "res://assets/sfx/kenney_impactPunch_heavy_004.ogg"],
	"pressure_slam":     ["res://assets/sfx/slam_tight.ogg"],
	"pressure_ooh":      ["res://assets/sfx/rewardCheer.mp3"],
	# --- WK-169c SHOWDOWN stings (spec docs/specs/wk169c_showdown_polish_2026-11-16.md §2.2). Entry / steps reuse the WK-116 ka-CHUNK
	# pair ("the arena escalates, nothing ends"). The bell / collect / pfff are derived renders of files above
	# (tools/audio/render_wk169c_showdown.py; provenance in assets/sfx/LICENSES.md). ---
	"golden_bell":       ["res://assets/sfx/golden_bell.ogg"],      # WK-169c telegraph "ding-ding" (2 strikes, never a beep)
	"golden_collect":    ["res://assets/sfx/golden_collect.ogg"],   # WK-169c gold collect sting
	"golden_pfff":       ["res://assets/sfx/golden_pfff.ogg"],      # WK-169c tank-end deflate
	# WK-183 refuel "glug-ding" (sports fuel-arc refund tick): synthesized, tools/audio/render_wk183_refuel_ding.py (LICENSES.md)  # WK-183
	"refuel_ding":       ["res://assets/sfx/refuel_ding.ogg"],      # WK-183
	# WK-175c blocked-wall "tok": the Kenney impactWood knock (CC0, already licensed; LICENSES.md) pitched DOWN (Tuning.wk175c_tok_pitch)  # WK-175c
	# = a dull dead knock under the bright spring bounce. gate_clonk uses the same files pitched UP x1.25 (sports kickoff gates only).  # WK-175c
	"wall_tok":          ["res://assets/sfx/kenney_impactWood_medium_000.ogg", "res://assets/sfx/kenney_impactWood_medium_001.ogg"],   # WK-175c
	# WK-48 dry-tank sputter "pt-pt-pfff": the thrust loop (coke_blast, owner library) chopped + band-passed 260 Hz-1.1 kHz,  # WK-48
	# tools/audio/render_wk48_sputter.py (LICENSES.md). FILLER tier + its own caps (_on_jet_sputtered): it never steals a cue's voice.  # WK-48
	"jet_sputter":       ["res://assets/sfx/jet_sputter.ogg"],   # WK-48
	# WK-232b refused super press: the SAME file, played from its 3rd burst (Tuning.wk232b_sfx_from_s) and pitched down x0.78 = one low  # WK-232b
	# empty "phhh" (not the pt-pt-pfff triplet). NORMAL tier, SFX bus: it answers a button, never a stinger (_on_super_refused).  # WK-232b
	"super_refused":     ["res://assets/sfx/jet_sputter.ogg"],   # WK-232b
	# --- WK-45 distinct UI sounds (CC-9.1). Kenney Interface Sounds / Music Jingles (CC0), rendered by tools/audio/render_wk45_ui.py
	# (trim + peak -1 dBFS); provenance in assets/sfx/LICENSES.md. Play these through play_ui() (levels in UI_SFX below). ---  # WK-45
	"ui_move":           ["res://assets/sfx/kenney_ui_select_002.ogg"],        # WK-45 soft woody tock (focus / carousel step)
	"ui_confirm":        ["res://assets/sfx/kenney_ui_drop_002.ogg"],          # WK-45 water-drop pop
	"ui_back":           ["res://assets/sfx/kenney_ui_back_002.ogg"],          # WK-45 low boop
	"ui_deny":           ["res://assets/sfx/kenney_ui_error_007.ogg"],         # WK-45 86 Hz buzz
	"ui_join":           ["res://assets/sfx/kenney_ui_confirmation_001.ogg"],  # WK-45 rising 4-note chime, pitched by slot
	"ui_ready":          ["res://assets/sfx/ui_ready_stamp.ogg"],              # WK-45 stamp (+ the goat's bleat, play_ui opts.skin)
	"ui_all_ready":      ["res://assets/sfx/kenney_jingles_STEEL09.ogg"],      # WK-45 READY TO FIGHT! steel-drum sting
	"ui_hold_tick":      ["res://assets/sfx/kenney_ui_pluck_001.ogg"],         # WK-45 hold-to-confirm rising plucks
	"ui_value":          ["res://assets/sfx/kenney_ui_toggle_001.ogg"],        # WK-45 a value changed (stepper / toggle / CPUs / rule)
	"ui_card_flip":      ["res://assets/sfx/kenney_ui_open_002.ogg"],          # WK-45 RULES flip over (flip back: UI_FLIP_CLOSE)
	"ui_pause":          ["res://assets/sfx/kenney_ui_maximize_009.ogg"],      # WK-45 pause opens (glide up)
	"ui_resume":         ["res://assets/sfx/kenney_ui_minimize_009.ogg"],      # WK-45 pause closes (glide down)
	"ui_ping":           ["res://assets/sfx/ui_ping_note.ogg"],                # WK-200 lobby "that's me": the join chime's 1st note (tools/audio/render_wk200_ping.py)
}

# --- WK-53 bleat voice per goat skin (PlayerIdentity names). Six different goats (adult / buck / kid recordings)
# plus a per-hero pitch so no two heroes share a voice; db trims level-match the files by ear-proxy (active RMS).
const BLEAT_BY_SKIN := {
	"blue":   {"hero": "butch", "pitch": 0.90, "db": 0.0},    # BUTCH: deepest, sustained adult "MAAAH"
	"orange": {"hero": "billy", "pitch": 1.00, "db": 0.0},    # BILLY: adult with a goaty tremolo
	"purple": {"hero": "vex",   "pitch": 1.00, "db": 1.0},    # VEX: pulsed buck "meh-eh-eh"
	"green":  {"hero": "ziggy", "pitch": 0.95, "db": 0.0},    # ZIGGY: clean, nasal "meeeh"
	"pink":   {"hero": "pogo",  "pitch": 1.00, "db": 1.0},    # POGO: kid
	"yellow": {"hero": "puff",  "pitch": 1.08, "db": 2.0},    # PUFF: smallest, highest kid
	# WK-241f: the four new goats' own voices at pitch 1.0 (GRIT's -5 st is baked into the file). Like the six, ghosts get
	# BLEAT_GHOST_PITCH (+3 st) at playback. Trims MEASURED in game (Master-bus capture, K-weighted 400 ms max M, tools/out/wk/
	# WK-241e/241f_*): the six play at M -16.7..-13.9 (BUTCH -15.2); the suggested -1 / +1 / 0 / -1 left MOPE +2.5 and IMP +1.9 over
	# BUTCH and GRIT -2.1 under, so the trims below put all four inside the six's band.
	"indigo": {"hero": "mope",  "pitch": 1.00, "db": -2.5},   # MOPE: bored flat "meh." that cracks into a giggle  # WK-241f
	"wine":   {"hero": "imp",   "pitch": 1.00, "db": 0.0},    # IMP: staccato cackle "meh-heh-heh"  # WK-241f
	"pine":   {"hero": "grit",  "pitch": 1.00, "db": 1.5},    # GRIT: low gravel "BAH" (deepest voice, -5 st baked)  # WK-241f
	"aqua":   {"hero": "chivo", "pitch": 1.00, "db": -1.0},   # CHIVO: shouted hype "MAAAH!"  # WK-241f
}
const BLEAT_FALLBACK_ORDER := ["pogo", "butch", "ziggy", "puff", "vex", "billy"]   # unknown skin -> by player idx
const BLEAT_DB := -1.0            # WK-79b (was -4; SFX makeup +4 removed): living taunt, under a smash and the KO pop (+1), over the bed
const BLEAT_GHOST_DB := -4.0      # WK-79b (was -6): the dead are a seasoning, over the thrust loop (-12), under a KO pop
const BLEAT_GHOST_PITCH := 1.1892 # +3 semitones (spec wk37a §9 "ghostly variant")
const BLEAT_PITCH_VAR := 0.03     # small per-press spread so repeats aren't a machine-gun of one sample
const BLEAT_MAX_VOICES := 3       # global cap on simultaneous bleats (4 spamming ghosts can't starve the pool)
const MUSIC_GAMEPLAY := [
	"res://assets/music/gameplay_1.mp3", "res://assets/music/gameplay_2.mp3",
	"res://assets/music/gameplay_3.mp3", "res://assets/music/gameplay_4.mp3",
]
var music_track_override := -1   # WK-208 QA: >= 0 forces MUSIC_GAMEPLAY[i] (RecordBoot music=N); -1 = random
var music_track := -1            # WK-208 QA: index of the gameplay track last started
const MUSIC_SCOREBOARD := "res://assets/music/scoreboard.mp3"
const MUSIC_MENU := "res://assets/music/title.wav"
const MUSIC_MENU_DB := -4.0      # AUD-1: the old set's menu level (was the literal in play_menu_music); the new set uses its own trim
# AUD-1 QA (gbplay eval music_state()): what the music voice was last told to play
var music_set_used := ""         # AUD-1: Tuning.music_set at the last music start
var music_slot := ""             # AUD-1: "menu" / "brawl_N" / "gameplay" (old set, any mode) / "sports" / "trials" / "scoreboard" / "jingle_win"
var music_path := ""             # AUD-1: res:// path last started on the music voice
var music_is_new := false        # AUD-1: true = a new-set file (false = old file, incl. a new-set fallback)
var music_log: Array = []        # AUD-1: last 16 starts {ms, set, slot, path, new, db}
var _brawl_last := -1            # AUD-1: new set: brawl rotation slot last played (-1 = none yet this session)
var _music_queue: Dictionary = {}   # AUD-1: {slot, path, db} to start when the current one-shot (J1) ends; cleared by any play_music
var _match_ti := 0               # AUD-2: this match's old-set gameplay_N draw (restart_music_slot re-resolves a gameplay slot from it)
const THRUST_STREAM := "res://assets/sfx/coke_blast.mp3"   # owner pick 2026-07-18 (was fireLoop); looped jetpack voice

const POOL_SIZE := 14

# --- WK-132 voice priority. Each one-shot gets a tier; a full pool steals the LOWEST tier, oldest voice first.
#   0 FILLER   - bounces, hazard whooshes: capped at FILLER_MAX_VOICES, so >= 9 voices always stay for the rest
#   1 NORMAL   - damage, pickups, countdown, UI, ball touches, tile cracks (default)
#   2 PRIORITY - the verbs + payoffs: smash, KO, super, explode, goal, bleat, stingers. Never cut by a lower
#                tier. WK-246: when the whole pool rings PRIORITY / protected sounds, a new PRIORITY sound takes a
#                reserve voice (Tuning.wk246_prio_reserve_voices) instead of cutting one; only with the reserve
#                also full does it cut the oldest (counted in prio_cut_prio, must stay 0).
# `protect` (goal stingers) ranks above every tier: stolen only if the whole pool is protected.
const TIER_FILLER := 0
const TIER_NORMAL := 1
const TIER_PRIORITY := 2
const FILLER_MAX_VOICES := 5
const PRIORITY_SFX := {
	"super_launch": true,   # CD5-02
	"smash": true, "smash_heavy": true, "super_fire": true, "death_whoosh": true, "explode": true,
	"ko_boom": true,   # OWNER 2026-12-06: the one KO sound (was death + ko_sting, WK-163)
	"go": true, "first_blood": true, "two_left": true, "match_win": true,
	"goal_red": true, "goal_blue": true, "goal_crowd": true, "own_goal": true, "own_goal_groan": true,
	"ball_power": true, "sports_fall": true, "tile_break": true,
	"whistle_double": true,   # WK-131: the gates-open whistle is a payoff beat
	"pressure_ka": true, "pressure_chunk": true, "pressure_slam": true, "pressure_ooh": true,   # WK-116: escalation beats
	"golden_bell": true, "golden_collect": true,   # WK-169c: showdown payoff cues (Stingers)
}
const FILLER_SFX := {"bounce": true}
# Per-sound voice caps: past the cap the sound recycles its OWN oldest voice. "countdown" was also the Bomb.gd
# telegraph beep (4 -> 14 Hz, 0.22-0.32 s each): Everything Yard fired 556 in 89 s and held the pool at 14/14 for
# 85 of 1574 samples. The match 3-2-1 (1 Hz) never reaches the cap. WK-266b: mines play "mine_beep" (45-64 ms, never
# overlaps its own mine); its cap 3 only bites when 4+ mines beep inside the same ~50 ms.
const SFX_VOICE_CAP := {"countdown": 3, "mine_beep": 3, "super_aim": 3, "refuel_ding": 2, "wall_tok": 2, "super_refused": 2,   # WK-232b: super_refused <= 2
	"ui_move": 2, "ui_value": 2, "ui_hold_tick": 2, "ui_deny": 2, "ui_ping": 2}   # WK-45: held-nav repeat / mashing can't stack UI voices   # WK-175c: wall_tok <= 2   # WK-183: refuel_ding <= 2 (4 goats refuelling at once stay a tick, not a chord)   # WK-26: <= 3 wind-ups at once (a 4th recycles the oldest)
# WK-79b (was -7; audit docs/audit/2026-11-15_audio_measure.md §2): the one looped jetpack voice was 38-65 % of all combat
# sound, 5-9 dB over the music, masking bounce/KO/aim in 0.5-1.5 kHz. With the SFX makeup gone this is -9 dB effective.
const THRUST_ON_DB := -12.0
const THRUST_OFF_DB := -60.0
const THRUST_FADE := 10.0        # db/sec toward target

# --- WK-163 stinger bus + KO duck (audit docs/audit/2026-11-15_audio_measure.md, WK-79c + WK-163 sections). Payoff levels are set for the
# Stingers bus (0 dB, 40 Hz HPF, HardLimiter -3 dB, no compressor): on the old SFX path the compressor took 3-7 dB off a KO.
const STINGER_BUS := "Stingers"
# OWNER 2026-12-06: the KO is ONE sound, "ko_boom" (was ko_sting -2 + mm_quickdie +1 + ring-out woosh -3, all on Stingers). Level
# matched to the old CLASSIC KO IN ENGINE (Movie Maker capture of the real Stingers bus, settings master / sfx 0.95): old M -11.1 /
# TP -3.4; ko_boom_01/02/03 at +1.0: M -11.2 / -11.5 / -11.4, TP -3.4 / -3.7 / -3.8. The files are pre-limited for the Stingers
# shelf (it lifts the pop ~4 dB in peak), so the bus limiter only trims; above ~+1 dB it limits hard (+2: M -11.0, -2: M -12.5).
const KO_BOOM_DB := 1.0          # brawl / trials KO on Stingers (all causes, ring-out included)
const KO_BOOM_PITCH_VAR := 0.04  # +-0.7 st on top of the 3 alternates (0.85-0.95 s; bodies pitched x1.10 / x1.20 / x1.32)
const KO_BOOM_SPORTS_DB := -12.0 # sports in-court hazard KO, SFX bus: in engine M -27.0 vs the old mm_quickdie at -8 (M -25.8) - modest
const GOAL_SAX_DB := 5.0         # was +9 on SFX (~+3.5 effective after -2.5 bus and ~3 dB of compression)
const GOAL_CROWD_DB := -2.0      # was +2 on SFX (~-1.5 effective). At 0 its 3 s tail + the next "3" beep hit -1.95 dBFS in COUNTDOWN
const MATCH_WIN_DB := -1.0       # rewardCheer (file peak -2.8)
const KO_DUCK_DB := -4.0         # SFX bus "KODuck" Amplify (bed: bounces, thrust, aim, smashes) under a brawl KO
const KO_DUCK_ATTACK := 0.015    # s to reach KO_DUCK_DB
const KO_DUCK_HOLD := 0.3        # s held
const KO_DUCK_RELEASE := 0.25    # s back to 0 dB
# --- CD5-02 (audit docs/audit/2026-11-16_cd5_playthrough.md CD5-02 + audio audit CD5-02 section): cue < payoff ordering ---
# The countdown is a cue, not a payoff: in CD5 the GO peaked -14 LUFS M (+13..+17 LU over the quiet intro) vs KO +6.5. Beeps and GO
# sit ~5 dB lower now, still a tonal 2 kHz beep clearly over the intro music bed. The super gets a bright launch layer on Stingers
# (no SFX compressor, no KO duck) so the core move reads over the combat bed.
# default_bus_layout.tres (CD5-02): SFX bus -3.5 -> -4.5 dB (bed down under the Stingers payoffs; pass 1 measured -15.9 LUFS integrated)
# and a gentle high shelf (3 kHz, +2.5 dB SFX after the compressor / +3 dB Stingers before its limiter): CD5 combat centroid 893 Hz.
const COUNTDOWN_DB := -11.0      # CD5-02 (was -4)  countdown_beep, file peak -1.0 (pass 1 -9: beeps fell only ~3 dB in-band after the shelf)
const COUNTDOWN_FINAL_DB := -9.0 # CD5-02 (was -2)  countdown_beep_final, file peak -0.3
const GO_DB := -3.0              # CD5-02 (was +3)  game_start, file peak -4.9
const SUPER_LAUNCH_DB := -5.0    # CD5-02 super_launch on Stingers (file peak -0.8, rms 0-0.3 s -14 dBFS)
var ko_ducks := 0                # QA: KO ducks triggered
var _stinger_bus := "SFX"        # resolved in _ready (falls back to SFX if the layout has no Stingers bus)
var _duck_fx: AudioEffectAmplify = null
var _duck_t := -1.0              # s since the duck began (-1 = idle)
var _duck_db := KO_DUCK_DB       # WK-109: depth of the running duck (KO = KO_DUCK_DB; the power-shot cue's duck is shallower)
var _duck_hold := KO_DUCK_HOLD   # WK-109: hold of the running duck
var power_ducks := 0             # WK-109 QA: power-shot ducks triggered
var ball_power_stinger := 0      # WK-109 QA: power cues routed to the Stingers bus

var _cache := {}                 # path -> AudioStream (lazy loaded once)
var _pool: Array[AudioStreamPlayer] = []
var _reserve: Array[AudioStreamPlayer] = []   # WK-246: PRIORITY-only overflow voices (Tuning.wk246_prio_reserve_voices)
var _voices: Array[AudioStreamPlayer] = []    # WK-246: _pool + _reserve (every query / steal scan walks this)
var _next := 0
var _music: AudioStreamPlayer
var _thrust: AudioStreamPlayer
var _thrust_db := THRUST_OFF_DB

# QA counters (readable via gbplay eval — audio has no visual proof headless)
var sfx_fired := 0
var last_sfx := ""
var last_sfx_path := ""          # AUD-3 QA: res:// path of the last one-shot played
var sfx_new_plays := 0           # AUD-3 QA: one-shots that played a new-set (el_*) file
var _alt_cache := {}             # AUD-3: key -> resolved [[path, db], ...] under the new set (cleared by apply_sfx_set)
var _bed_off := 0.0              # AUD-3: dB offset of the WK-116 murmur loop's active file
var _chant_off := 0.0            # AUD-3: dB offset of the WK-116 clap-chant loop's active file
var thrust_active := false
var sfx_counts := {}             # event key -> times played (QA: sports evidence logs counts by type)
var ball_strikes_seen := 0       # every EventBus.ball_struck received (heard or rate-limited)
var ball_strikes_heard := 0      # strikes that produced a sound
var sfx_dropped := 0             # sounds skipped: every voice held a higher tier (or protected) sound
var prio_dropped := 0            # WK-132: PRIORITY sounds that got no voice at all (must stay 0)
var prio_cut_prio := 0           # WK-132: PRIORITY sounds that had to cut another ringing PRIORITY sound (must stay 0)
var steals := {}                 # WK-132 QA: "new_tier>old_tier" -> count of voice steals
var prio_reserve_used := 0       # WK-246 QA: PRIORITY sounds that took a reserve voice (the pool held only PRIORITY / protected sounds)
var prio_reserve_peak := 0       # WK-246 QA: most reserve voices ringing at once (must stay < Tuning.wk246_prio_reserve_voices)
var sfx_capped := 0             # WK-132 QA: sounds that recycled their own oldest voice (SFX_VOICE_CAP)
var filler_capped := 0           # WK-132 QA: filler sounds that recycled the oldest filler voice (cap reached)
var bleats_seen := 0             # WK-53: every EventBus.bleated received
var bleats_heard := 0            # bleats that produced a sound (rest = rate limit / voice cap / pool full)
var bleat_log: Array = []        # last 32 heard: {ms, idx, ghost, key, pitch} (QA via gbplay eval)
var _bleat_hist := {}            # "idx:ghost" -> [ms of recent heard bleats] (per-player rate limit)
# WK-26 super-aim wind-up: one voice per aiming goat, faded out the moment its aim ends (fire / cancel / KO / freeze).
const SUPER_AIM_DB := -2.0       # WK-79b (was -8: measured 1.8 dB UNDER the thrust bed, masked); over the thrust loop and the music bed
const SUPER_AIM_FADE := 0.05     # s fade-out when the aim ends (no click; the blast / smash covers it anyway)
var super_aims_seen := 0         # QA: every EventBus.super_aim_started received
var super_aims_heard := 0        # QA: wind-ups that got a voice
var _aim_voices := {}            # player instance id -> {"p": Player, "v": AudioStreamPlayer, "tag": String, "fade": bool}

# --- SPORTS mix / rate-limit (WK-105). Touch loudness rides the |delta-v| the touch gave the ball. ---
# Measured (2v2 L3 bots, 77 touches): |delta-v| min 342 / median 2237 / max 3872 — a touch that REVERSES
# a fast ball reads ~2x its exit speed, so the range spans to ~2x the cap; median lands mid-scale.
const BALL_IMPACT_LO := 800.0    # px/s -> soft tap (a nudge / dribble carry)
const BALL_IMPACT_HI := 3800.0   # px/s -> full thwack (a fast ball sent straight back)
const BALL_DB_SOFT := -12.0      # WK-79b (was -15): soft tap sits at / under the music bed
const BALL_DB_HARD := -1.0       # WK-79b (was -5): a full thwack sits level with bounces
const BALL_DB_POWER := 0.0       # WK-79b (was -1): power shot, file peak -1 dBFS -> lands at the limiter ceiling, not over it
const BALL_GAP_SOFT := 0.04      # min s between touch sounds: merges only true flams (two goats on the
                                 # ball in the same few ticks); Ball's per-player 0.12 s touch cd bounds a
                                 # dribble, and BALL_REPEAT_DUCK keeps a dribble/scrum under the mix
const BALL_GAP_HARD := 0.03      # a hard hit may follow quickly (a real second strike)
const BALL_REPEAT_WINDOW := 0.3  # a touch within this of the last heard one is a dribble/scrum ...
const BALL_REPEAT_DUCK := -5.0   # ... and is ducked so it never machine-guns over the mix
const BOUNCE_MIN_GAP := 0.04     # global floor between bounce sounds (s)
const BOUNCE_DB_SPORTS := -4.0   # WK-79b (was -8): bounce level in sports, 4 dB under brawl so the ball stays the hero
const BOUNCE_DB_BRAWL := 0.0     # WK-79b (was a hardcoded -4): the core verb measured 2.7 dB under the thrust bed
const BOUNCE_SOUND_MIN_SPEED := 250.0   # WK-132: px/s exit speed below which a contact may be resting jitter ...
const BOUNCE_ONSET_GAP := 0.15          # ... and is silent unless that goat was contact-free this long (a landing)
var bounce_micro_skipped := 0    # WK-132 QA: jitter contacts silenced
var _contact_last_t := {}        # player instance id -> clock (s) of its last surface_bounced
var _bounce_last_t := -10.0
var _ball_last_t := -10.0        # clock (s) of the last heard touch
var _ball_last_amt := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # sounds still fire while the game is paused / hitstop
	# SFX voice pool
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	for i in range(maxi(Tuning.wk246_prio_reserve_voices, 0)):   # WK-246: PRIORITY-only overflow voices
		var rp := AudioStreamPlayer.new()
		rp.bus = "SFX"
		add_child(rp)
		_reserve.append(rp)
	_voices.append_array(_pool)   # WK-246 (append_array keeps the typed array; `+` would hand back an untyped one)
	_voices.append_array(_reserve)   # WK-246
	# looping jetpack thrust voice (volume-driven; always "playing" the loop)
	_thrust = AudioStreamPlayer.new()
	_thrust.bus = "SFX"
	_thrust.volume_db = THRUST_OFF_DB
	var ts := _stream(THRUST_STREAM)
	if ts != null:
		if ts is AudioStreamMP3:
			ts.loop = true
		_thrust.stream = ts
	add_child(_thrust)
	if _thrust.stream != null:
		_thrust.play()
	# music voice
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_music.finished.connect(_on_music_finished)   # AUD-1: a one-shot jingle (J1) hands over to its queued loop
	# WK-163: stinger bus + the SFX-bus duck effect (both from default_bus_layout.tres; absent -> harmless no-ops)
	if AudioServer.get_bus_index(STINGER_BUS) >= 0:
		_stinger_bus = STINGER_BUS
	var sfx_idx := AudioServer.get_bus_index("SFX")
	if sfx_idx >= 0:
		for i in range(AudioServer.get_bus_effect_count(sfx_idx)):
			var fx := AudioServer.get_bus_effect(sfx_idx, i)
			if fx is AudioEffectAmplify:
				_duck_fx = fx
				_duck_fx.volume_db = 0.0
				break

	# --- subscribe (INV-12): sim emits, we react ---
	EventBus.surface_bounced.connect(_on_surface_bounced)
	EventBus.smashed.connect(_on_smashed)
	EventBus.super_boosted.connect(_on_super_boosted)
	EventBus.exploded.connect(_on_exploded)
	EventBus.powerup_used.connect(_on_powerup_used)
	EventBus.powerup_picked.connect(_on_powerup_picked)
	EventBus.player_damaged.connect(_on_player_damaged)
	EventBus.player_healed.connect(_on_player_healed)
	EventBus.countdown_tick.connect(_on_countdown_tick)
	EventBus.combat_started.connect(_on_combat_started)
	EventBus.match_started.connect(_on_match_started)
	EventBus.match_won.connect(_on_match_won)
	EventBus.unlock_celebrated.connect(_on_unlock_celebrated)   # WK-179
	EventBus.first_blood.connect(_on_first_blood)
	EventBus.two_left.connect(_on_two_left)
	EventBus.hazard_whoosh.connect(_on_hazard_whoosh)   # WK-96 pendulum pass
	EventBus.ball_struck.connect(_on_ball_struck)       # WK-105 sports ball touch
	EventBus.goal_scored.connect(_on_goal_scored)       # WK-105 goal/point stinger (WK-106 signal)
	EventBus.drop_tile_hit.connect(_on_drop_tile_hit)   # WK-121 Dropshot tile crack / break
	EventBus.bleated.connect(_on_bleated)               # WK-53 ghost bleat + WK-53b living taunt (LivingCues emits)
	EventBus.super_aim_started.connect(_on_super_aim_started)   # WK-26 super-aim wind-up
	EventBus.kickoff_gate_hit.connect(_on_kickoff_gate_hit)     # WK-131 gate clonk (+ ooh)
	EventBus.kickoff_gates_open.connect(_on_kickoff_gates_open) # WK-131 double whistle
	EventBus.kickoff_gate_dropped.connect(_on_kickoff_gate_dropped)   # WK-131 stage-intro drop-in clonk
	EventBus.kickoff_gate_tick.connect(_on_kickoff_gate_tick)   # WK-131 warning wind-up ticks
	EventBus.super_lock_pressed.connect(_on_super_lock_pressed)   # WK-20e spawn-truce dry click
	EventBus.sports_pressure.connect(_on_sports_pressure)   # WK-116 pressure nets (bed swell, ka-CHUNK, clap-chant)
	EventBus.sports_tension.connect(_on_sports_tension)   # WK-110 MATCH POINT / GOLDEN GOAL kickoff cue
	EventBus.refuel_ticked.connect(_on_refuel_ticked)     # WK-183 sports fuel-arc refuel ding
	EventBus.wall_refund_cue.connect(_on_wall_refund_cue)   # WK-175c wall ding / tok (WR walls)
	EventBus.jet_sputtered.connect(_on_jet_sputtered)   # WK-48 dry-tank cough
	EventBus.super_refused.connect(_on_super_refused)   # WK-232b refused super press cough
	EventBus.wall_refund_cue.connect(_wk232b_note_tok)  # WK-232b QA: near_tok count (cue + tok of one goat within 0.3 s)
	EventBus.wall_refund_cue.connect(_wk48_note_cue)    # WK-48: the goat's ding / tok owns the next wk48_sfx_cue_holdoff_s
	EventBus.refuel_ticked.connect(_wk48_note_cue_tick) # WK-48: same for the sports fuel-arc ding
	EventBus.showdown_entered.connect(_on_showdown_entered)   # WK-169c hush + ka-CHUNK
	EventBus.showdown_step.connect(_on_showdown_step)         # WK-169c LPF step + CHUNK
	EventBus.showdown_exited.connect(_on_showdown_exited)     # WK-169c hush release
	EventBus.golden_telegraph.connect(_on_golden_telegraph)   # WK-169c ding-ding
	EventBus.golden_collected.connect(_on_golden_collected)   # WK-169c gold collect sting
	EventBus.golden_tank_ended.connect(_on_golden_tank_ended) # WK-169c pfff
	EventBus.powerup_denied.connect(_on_powerup_denied)       # WK-169c held-UB deny click
	KillPipeline.killed.connect(_on_killed)

# --------------------------------------------------------------------- core play API

## Fire a one-shot SFX by event key. opts: {pitch: float, pitch_var: float, volume_db: float,
## path: String (force a specific stream), protect: bool (WK-105: never voice-stolen while playing), bus: String (WK-163;
## default "SFX" - payoffs pass the resolved stinger bus),
## tier: int (WK-132 override; default from PRIORITY_SFX / FILLER_SFX / "bleat_*", else NORMAL), tag: String (QA),
## from: float (WK-232b: start position in s; default 0.0)}.
func play_sfx(name: String, opts: Dictionary = {}) -> void:
	var path: String = str(opts.get("path", ""))
	var alt_db := 0.0      # AUD-3: the new file's level offset (0 on the old set)
	var alt_pitch := 1.0   # AUD-3
	var stream: AudioStream = null
	if path == "":
		var alts: Array = _sfx_alts(name)   # AUD-3: new SFX set -> this key's el_* alternates (empty = old set / key not replaced)
		if not alts.is_empty():
			var e: Array = alts[_pick_no_repeat("new:" + name, alts.size())]   # WK-258 (was randi() % size)
			path = str(e[0])
			alt_db = float(e[1])
			alt_pitch = float(Tuning.aud3_new_sfx_pitch.get(name, 1.0))
			stream = _stream(path)
			sfx_new_plays += 1   # AUD-3 QA
		else:
			var paths: Array = SFX.get(name, [])
			if paths.is_empty():
				return
			path = str(paths[_pick_no_repeat(name, paths.size())])   # WK-258 (was randi() % size)
	if stream == null:
		stream = _stream(path)
	if stream == null:
		return
	var tier: int = int(opts.get("tier", _tier_of(name)))
	var pl: AudioStreamPlayer = null
	if SFX_VOICE_CAP.has(name) and voices_named(name) >= int(SFX_VOICE_CAP[name]):
		pl = _oldest_named(name)
		if pl != null:
			sfx_capped += 1
	if pl == null:
		pl = _voice_for(tier)
	if pl == null:
		sfx_dropped += 1
		if tier >= TIER_PRIORITY:
			prio_dropped += 1
		return
	pl.set_meta("protect", bool(opts.get("protect", false)))
	pl.set_meta("tag", str(opts.get("tag", "")))
	pl.set_meta("tier", tier)
	pl.set_meta("t0", Time.get_ticks_usec())
	pl.set_meta("sfx", name)
	pl.stream = stream
	pl.bus = str(opts.get("bus", "SFX"))   # WK-163: pooled voices are shared, so every play sets its bus
	var pitch: float = float(opts.get("pitch", 1.0)) * alt_pitch   # AUD-3: alt_pitch 1.0 except a new file's correction
	var pvar: float = float(opts.get("pitch_var", 0.06))
	pl.pitch_scale = clampf(pitch + randf_range(-pvar, pvar), 0.4, 2.5)
	pl.volume_db = float(opts.get("volume_db", 0.0)) + alt_db   # AUD-3: + the new file's level offset (Tuning.aud3_new_sfx)
	pl.play(float(opts.get("from", 0.0)))   # WK-232b: `from` opt (start position, s); 0.0 = every other call unchanged
	sfx_fired += 1
	last_sfx = name
	last_sfx_path = path   # AUD-3 QA
	sfx_counts[name] = int(sfx_counts.get(name, 0)) + 1
	sfx_log.append([sfx_fired, Time.get_ticks_msec(), name, path, str(opts.get("tag", ""))])   # WK-258 QA
	if sfx_log.size() > SFX_LOG_MAX:   # WK-258
		sfx_log.pop_front()   # WK-258

# --------------------------------------------------------------------- WK-258 no-repeat variant picker
const SFX_LOG_MAX := 256         # WK-258 QA: sfx_log length
var sfx_log: Array = []          # WK-258 QA: last SFX_LOG_MAX one-shots [seq (= sfx_fired), ms, key, path, tag] (gbplay eval)
var _pick_last := {}             # WK-258: "key" (old set) / "new:key" (new set) -> index of the file it played last
## WK-258: index of the file `slot` plays next out of n: never the one it played last (n >= 2), uniform over the others. One
## randi() per call exactly as the old `randi() % n` (the global RNG stream is unchanged). A forced opts.path skips the picker.
func _pick_no_repeat(slot: String, n: int) -> int:   # WK-258
	var r: int = randi()
	if n <= 1:
		return 0
	var last: int = int(_pick_last.get(slot, -1))
	var i: int = r % n
	if last >= 0 and last < n:
		i = r % (n - 1)
		if i >= last:
			i += 1
	_pick_last[slot] = i
	return i

func _tier_of(name: String) -> int:
	if PRIORITY_SFX.has(name) or name.begins_with("bleat_"):
		return TIER_PRIORITY
	if FILLER_SFX.has(name):
		return TIER_FILLER
	return TIER_NORMAL

## Effective rank of a ringing voice for stealing: its tier, or 3 if protected (goal stingers / crowd).
func _rank(p: AudioStreamPlayer) -> int:
	if bool(p.get_meta("protect", false)):
		return TIER_PRIORITY + 1
	return int(p.get_meta("tier", TIER_NORMAL))

## WK-132 voice allocation. Filler past its cap recycles its own oldest voice; otherwise a free voice; otherwise
## steal the lowest-rank, oldest ringing voice whose rank <= the new sound's tier. WK-246: a PRIORITY sound that finds
## only PRIORITY / protected voices takes a free reserve voice; only if the reserve is full too does it cut the oldest
## (counted in prio_cut_prio); lower tiers are dropped instead. Lower tiers never see the reserve.
func _voice_for(tier: int) -> AudioStreamPlayer:
	if tier <= TIER_FILLER and voices_tier(TIER_FILLER) >= FILLER_MAX_VOICES:
		var old := _oldest(TIER_FILLER, TIER_FILLER)
		if old != null:
			filler_capped += 1
			return old
	for i in range(_pool.size()):
		var idx := (_next + i) % _pool.size()
		if not _pool[idx].playing:
			_next = (idx + 1) % _pool.size()
			return _pool[idx]
	for r in range(TIER_FILLER, tier + 1):
		if r >= TIER_PRIORITY:   # WK-246: before cutting a ringing PRIORITY sound, use a reserve voice
			var rv := _free_reserve()
			if rv != null:
				return rv
		var v := _oldest(r, r)
		if v != null:
			var k := "%d>%d" % [tier, r]
			steals[k] = int(steals.get(k, 0)) + 1
			if r >= TIER_PRIORITY:
				prio_cut_prio += 1
			return v
	if tier >= TIER_PRIORITY:
		var rv2 := _free_reserve()   # WK-246: the pool is all protected
		if rv2 != null:
			return rv2
		prio_cut_prio += 1
		return _oldest(TIER_FILLER, TIER_PRIORITY + 1)
	return null

## WK-246: a free PRIORITY reserve voice (counted), or null when every reserve voice rings.
func _free_reserve() -> AudioStreamPlayer:
	var free: AudioStreamPlayer = null
	var busy := 0
	for p in _reserve:
		if p.playing:
			busy += 1
		elif free == null:
			free = p
	if free != null:
		prio_reserve_used += 1
		prio_reserve_peak = maxi(prio_reserve_peak, busy + 1)
	return free

## Oldest ringing voice whose rank is in [lo, hi], or null.
func _oldest(lo: int, hi: int) -> AudioStreamPlayer:
	var best: AudioStreamPlayer = null
	var best_t := 0
	for p in _voices:
		if not p.playing:
			continue
		var r := _rank(p)
		if r < lo or r > hi:
			continue
		var t: int = int(p.get_meta("t0", 0))
		if best == null or t < best_t:
			best = p
			best_t = t
	return best

func voices_named(sfx: String) -> int:
	var n := 0
	for p in _voices:
		if p.playing and str(p.get_meta("sfx", "")) == sfx:
			n += 1
	return n

func _oldest_named(sfx: String) -> AudioStreamPlayer:
	var best: AudioStreamPlayer = null
	var best_t := 0
	for p in _voices:
		if p.playing and str(p.get_meta("sfx", "")) == sfx and not bool(p.get_meta("protect", false)):
			var t: int = int(p.get_meta("t0", 0))
			if best == null or t < best_t:
				best = p
				best_t = t
	return best

## Voices currently ringing at exactly this tier (protected voices excluded).
func voices_tier(tier: int) -> int:
	var n := 0
	for p in _voices:
		if p.playing and _rank(p) == tier:
			n += 1
	return n

## Voices currently playing a sound fired with opts.tag == tag.
func voices_tagged(tag: String) -> int:
	var n := 0
	for p in _voices:
		if p.playing and str(p.get_meta("tag", "")) == tag:
			n += 1
	return n

## QA (gbplay eval): what every voice is ringing right now, as "sfx/tier".
func voice_snapshot() -> Array:
	var out: Array = []
	for p in _voices:
		if p.playing:
			out.append("%s/%d" % [str(p.get_meta("sfx", "?")), _rank(p)])
	return out

func _stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	if s == null:
		push_warning("AudioManager: missing audio '%s'" % path)
	_cache[path] = s
	return s

# --------------------------------------------------------------------- AUD-3 SFX set (old / new)

## AUD-3: the [path, dB] alternates `key` plays under the active SFX set. Old set, a key with no new file, or a key whose new files
## all fail to load -> [] (play_sfx then uses SFX[key], silently: the AUD-1 fallback rule). Resolved once per key per set.
func _sfx_alts(key: String) -> Array:
	if Tuning.sfx_set != "new":
		return []
	if _alt_cache.has(key):
		return _alt_cache[key]
	var out: Array = []
	for e in (Tuning.aud3_new_sfx.get(key, []) as Array):
		var ea: Array = e
		if ea.size() >= 2 and _stream(str(ea[0])) != null:
			out.append([str(ea[0]), float(ea[1])])
	_alt_cache[key] = out
	return out

## AUD-3: true when the new set replaces `key` (some new file loaded).
func sfx_key_is_new(key: String) -> bool:
	return not _sfx_alts(key).is_empty()

## AUD-3: [path, dB offset] for a WK-116 pressure loop ("bed" / "chant") under the active set (old = PRESSURE_*_STREAM, 0 dB).
func _pressure_loop_src(kind: String) -> Array:
	var old_path: String = PRESSURE_BED_STREAM if kind == "bed" else PRESSURE_CHANT_STREAM
	if Tuning.sfx_set == "new":
		var e: Array = Tuning.aud3_new_loops.get(kind, []) as Array
		if e.size() >= 2 and _stream(str(e[0])) != null:
			return [str(e[0]), float(e[1])]
	return [old_path, 0.0]

## AUD-3: the Options SOUNDS row (Settings.set_sfx_set) changed Tuning.sfx_set. One-shots pick the set on their next play; the
## WK-116 crowd loops swap file in place (same playback position mod the new length, so a running swell keeps going).
func apply_sfx_set() -> void:
	_alt_cache.clear()
	for kind in ["bed", "chant"]:
		var pl: AudioStreamPlayer = _pressure_bed if kind == "bed" else _pressure_chant
		if pl == null:
			continue
		var src: Array = _pressure_loop_src(kind)
		if kind == "bed":
			_bed_off = float(src[1])
		else:
			_chant_off = float(src[1])
		var st := _stream(str(src[0]))
		if st == null or pl.stream == st:
			continue
		if st is AudioStreamOggVorbis:
			(st as AudioStreamOggVorbis).loop = true
		var paused: bool = pl.stream_paused   # the pause-hosted Options row flips this with the loop paused (playing == false then)
		var was: bool = pl.playing or paused
		var pos: float = pl.get_playback_position() if was else 0.0
		pl.stream = st
		if was:
			pl.play(fmod(pos, maxf(st.get_length(), 0.01)))
			pl.stream_paused = paused

## AUD-3 QA (gbplay eval): the active SFX set and what it resolves to.
func sfx_state() -> Dictionary:
	var keys: Dictionary = {}
	for k in Tuning.aud3_new_sfx.keys():
		keys[k] = _sfx_alts(str(k)).size()
	return {"set": Tuning.sfx_set, "keys_new": keys, "new_plays": sfx_new_plays, "last_sfx": last_sfx, "last_path": last_sfx_path,
		"bed": _pressure_loop_src("bed"), "chant": _pressure_loop_src("chant"), "ko_key": "ko_boom", "ko_key_new": sfx_key_is_new("ko_boom")}   # OWNER 2026-12-06

# --------------------------------------------------------------------- music

func play_music(path: String, loop := true, db := 0.0) -> void:
	_music_queue = {}   # AUD-1: any explicit music start cancels a pending jingle hand-over
	var s := _stream(path)
	if s == null:
		return
	if s is AudioStreamMP3:
		s.loop = loop
	elif s is AudioStreamOggVorbis:   # AUD-1: the ElevenLabs set ships as Ogg Vorbis (seamless loop, no MP3 encoder padding)
		(s as AudioStreamOggVorbis).loop = loop   # AUD-1
	elif s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
		if loop and int(s.loop_end) <= 0:
			# imported WAVs ship loop_end=0 — LOOP_FORWARD then wraps at sample 0 and playback dies
			# instantly (found live: title.wav went silent). Loop the whole sample.
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
	_music.stream = s
	_music.volume_db = db
	_music.play()

## Menu/title theme (owner 2026-07-17: "trials music stops and home screen music starts").
## ShellRoot calls this on every landing — cold boot AND every quit-to-menu (both change_scene back
## to ShellRoot) — so gameplay music never leaks into the front-end. No-op if already playing it,
## so in-shell navigation never restarts the track.
func play_menu_music() -> void:
	var m: Dictionary = _music_pick("menu", MUSIC_MENU, MUSIC_MENU_DB)   # AUD-1: old title.wav or the new set's M1
	var s := _stream(str(m["path"]))
	if s != null and _music.stream == s and _music.playing:
		return
	_music_start(m)   # AUD-1 (was play_music(MUSIC_MENU, true, -4.0))

## AUD-1: resolve a music slot for the active Tuning.music_set -> {slot, path, db, new}. Set "new" and the slot's file exists
## (imported): that file at its Tuning.aud1_new_music_db trim (default 0 dB). Otherwise (old set, a missing new file, or a slot
## with no new entry): `old_path` at `old_db`, i.e. exactly what the old set plays there. Silent: no warning for a missing new file.
func _music_pick(slot: String, old_path: String, old_db: float) -> Dictionary:
	if Tuning.music_set == "new":
		var np: String = str(Tuning.aud1_new_music.get(slot, ""))
		if np != "" and ResourceLoader.exists(np):
			return {"slot": slot, "path": np, "db": float(Tuning.aud1_new_music_db.get(slot, 0.0)), "new": true}
	return {"slot": slot, "path": old_path, "db": old_db, "new": false}

## AUD-1: start a resolved slot on the music voice (looping unless `loop` is false) + the QA record.
func _music_start(m: Dictionary, loop := true) -> void:
	var path: String = str(m["path"])
	if path == "":
		return
	play_music(path, loop, float(m["db"]))
	music_set_used = Tuning.music_set
	music_slot = str(m["slot"])
	music_path = path
	music_is_new = bool(m["new"])
	music_log.append({"ms": Time.get_ticks_msec(), "set": music_set_used, "slot": music_slot, "path": path, "new": music_is_new,
		"db": float(m["db"])})
	if music_log.size() > 16:
		music_log.pop_front()

## AUD-1: the one-shot on the music voice ended -> start its queued loop (J1 -> M7). Looping streams never emit finished.
func _on_music_finished() -> void:
	if _music_queue.is_empty():
		return
	var q: Dictionary = _music_queue
	_music_start(q)   # play_music clears _music_queue

## AUD-2: the Options MUSIC row (CLASSIC / NEW) changed Tuning.music_set -> restart whatever slot the music voice is in, resolved
## for the new set, from the top. menu -> M1 / title.wav. A gameplay slot keeps its match identity: old "gameplay" (gameplay_N)
## -> new "brawl_i" = the session's brawl rotation slot (brawl_0 if the new set has not played a brawl yet: an owner flipping NEW
## mid-match hears M2, not a fallback); any new gameplay slot -> old = this match's old-set draw (gameplay_N, what CLASSIC plays
## here); sports / trials -> M5 / M6 or that draw. Victory (scoreboard / J1) -> the scoreboard loop (no jingle replay).
## Nothing playing yet ("" slot) -> no-op.
func restart_music_slot() -> void:
	var slot: String = music_slot
	if slot == "":
		return
	if slot == "menu":
		_music_start(_music_pick("menu", MUSIC_MENU, MUSIC_MENU_DB))
		return
	if slot == "scoreboard" or slot == "jingle_win":
		_music_start(_music_pick("scoreboard", MUSIC_SCOREBOARD, 0.0))
		return
	var ti: int = clampi(_match_ti, 0, MUSIC_GAMEPLAY.size() - 1)   # this match's old-set draw
	var fam: String = _music_family()
	var m: Dictionary
	if Tuning.music_set != "new":
		m = {"slot": "gameplay", "path": MUSIC_GAMEPLAY[ti], "db": _wk208_trim(ti), "new": false}
	elif fam == "sports" or fam == "trials":
		m = _music_pick(fam, MUSIC_GAMEPLAY[ti], _wk208_trim(ti))
	else:
		var bi: int = maxi(_brawl_last, 0)   # old -> new: this session's rotation slot (brawl_0 if none yet)
		if slot.begins_with("brawl_"):
			bi = int(slot.substr(6))
		_brawl_last = bi
		var fb: int = clampi(int(Tuning.aud1_brawl_fallback[bi]) if bi < Tuning.aud1_brawl_fallback.size() else 0, 0,
			MUSIC_GAMEPLAY.size() - 1)
		m = _music_pick("brawl_%d" % bi, MUSIC_GAMEPLAY[fb], _wk208_trim(fb))
		if not bool(m["new"]):
			ti = fb
	music_track = -1 if bool(m["new"]) else ti
	_music_start(m)

## AUD-1: the res:// path the scoreboard / victory slot plays under the active set (TrialsHUD warms it before the victory screen).
func music_scoreboard_path() -> String:
	return str(_music_pick("scoreboard", MUSIC_SCOREBOARD, 0.0)["path"])

## AUD-1 QA (gbplay eval): the music voice right now.
func music_state() -> Dictionary:
	var st: AudioStream = _music.stream
	return {"set": Tuning.music_set, "slot": music_slot, "path": st.resource_path if st != null else "", "new": music_is_new,
		"playing": _music.playing, "pos": snappedf(_music.get_playback_position(), 0.01),
		"len": snappedf(st.get_length(), 0.01) if st != null else 0.0, "db": _music.volume_db,
		"loop": bool(st.get("loop")) if st != null and "loop" in st else (st != null and st is AudioStreamWAV
			and int((st as AudioStreamWAV).loop_mode) != AudioStreamWAV.LOOP_DISABLED),
		"queued": str(_music_queue.get("path", ""))}

# --------------------------------------------------------------------- WK-45 UI sounds (CC-9.1)
## One distinct sound per UI meaning (CC-9.1: "one pitch-shifted click for everything does not meet this"). Levels: `db` is the
## voice volume_db on the SFX bus, set from tools/audio/render_wk45_ui.py's K-weighted 50 ms loudness max ("LKblip", in-file) so
## each lands at its target in-file level = LKblip + db (the SFX bus then takes the same -4.5 dB off all of them). Targets keep
## the old ui_click hierarchy (old in-file: move -22.8, hold tick -20.8, back / deny -14.8, confirm -10.8, join -16.2, all-ready
## "go" -17.5) with the lobby payoffs (join / ready / all-ready) lifted into the -11..-13 band. Menu bed: title.wav -11.8 LUFS
## at -4 dB on the Music bus (-9) = ~-25 LUFS at master vs a confirm at ~-17 LK. Constants live here (not Tuning.gd: WK-45).
const UI_SFX := {   # WK-45
	"ui_move":      {"db": -6.5,  "pvar": 0.02},   # select_002   LKblip -16.4 -> -22.9 (old -22.8): the quietest, fires most
	"ui_hold_tick": {"db": -4.0,  "pvar": 0.0},    # pluck_001    -16.8 -> -20.8 (old -20.8); callers pass the rising pitch
	"ui_value":     {"db": -10.0, "pvar": 0.03},   # toggle_001    -8.3 -> -18.3 (old stepper -10.8 / lobby -16.8)
	"ui_back":      {"db": 0.0,   "pvar": 0.02},   # back_002     -15.6 -> -15.6 (old -14.8)
	"ui_deny":      {"db": -6.0,  "pvar": 0.0},    # error_007     -9.0 -> -15.0 (old -14.8)
	"ui_confirm":   {"db": 2.0,   "pvar": 0.02},   # drop_002     -14.5 -> -12.5 (old -10.8; the pop is all attack, reads louder)
	"ui_join":      {"db": -6.0,  "pvar": 0.0},    # confirmation_001 -7.1 -> -13.1 at P1 (old -16.2), x UI_JOIN_PITCH per slot
	"ui_ready":     {"db": -1.5,  "pvar": 0.03},   # ui_ready_stamp -10.7 -> -12.2; the goat's bleat UI_READY_BLEAT_DB under it
	"ui_all_ready": {"db": 0.0,   "pvar": 0.0},    # STEEL09      -10.9 -> -10.9 (old "go" -17.5): the lobby's payoff
	"ui_card_flip": {"db": -10.0, "pvar": 0.03},   # open_002      -6.2 -> -16.2; flip back = close_002 + UI_FLIP_CLOSE_DB
	"ui_pause":     {"db": -7.5,  "pvar": 0.0},    # maximize_009  -6.6 -> -14.1
	"ui_resume":    {"db": -8.5,  "pvar": 0.0},    # minimize_009  -6.5 -> -15.0
	"ui_ping":      {"db": -12.5, "pvar": 0.0},    # WK-200 ui_ping_note -7.4 -> -19.9 at P1, x UI_JOIN_PITCH per slot (the seat's key)
}
const UI_JOIN_PITCH := [1.0, 1.1225, 1.2599, 1.4983]   # WK-45: P1..P4 = 0 / +2 / +4 / +7 semitones (a rising major chime)
const UI_FLIP_CLOSE := "res://assets/sfx/kenney_ui_close_002.ogg"   # WK-45
const UI_FLIP_CLOSE_DB := 3.5      # WK-45: close_002 LKblip -9.8 vs open_002 -6.2 -> the flip back lands at the same -16.2
const UI_READY_BLEAT_DB := -5.0    # WK-45: lobby READY bleat (bleat files ~-11 LKblip) ~-16 + the hero trim, under the stamp
const UI_BLEAT_GAP := 0.3          # WK-45: s between lobby bleats of one goat (READY / un-READY mashing stays one bleat)
const UI_BLEAT_MAX_VOICES := 2     # WK-45
var ui_log: Array = []             # WK-45 QA: last 32 heard UI sounds {ms, id, pitch, db, bleat}
var last_ui_bleat := ""            # WK-45 QA: the last lobby READY bleat key ("" = none yet)
var _ui_bleat_last := {}           # WK-45: skin -> ms of its last lobby bleat

## WK-45: play UI sound `id` (a UI_SFX key) at its table level. opts: pitch (multiplies), db (added), slot (ui_join / ui_ping (WK-200):
## P-slot 0..3 -> UI_JOIN_PITCH), skin (ui_ready: that goat's WK-53 bleat layered under the stamp), close (ui_card_flip: the flip-back swoosh).
func play_ui(id: String, opts: Dictionary = {}) -> void:
	var d: Dictionary = UI_SFX.get(id, {})
	var pitch: float = float(opts.get("pitch", 1.0))
	var vdb: float = float(d.get("db", 0.0)) + float(opts.get("db", 0.0))
	var o := {"pitch_var": float(d.get("pvar", 0.02)), "tag": "ui"}
	if opts.has("slot"):
		pitch *= float(UI_JOIN_PITCH[clampi(int(opts["slot"]), 0, UI_JOIN_PITCH.size() - 1)])
	if id == "ui_card_flip" and bool(opts.get("close", false)):
		o["path"] = UI_FLIP_CLOSE
		vdb += UI_FLIP_CLOSE_DB
	var bleat := ""
	if opts.has("skin"):
		bleat = _ui_bleat(str(opts["skin"]))   # first, so last_sfx ends on the UI id
	o["pitch"] = pitch
	o["volume_db"] = vdb
	play_sfx(id, o)
	ui_log.append({"ms": Time.get_ticks_msec(), "id": id, "pitch": snappedf(pitch, 0.001), "db": vdb, "bleat": bleat})
	if ui_log.size() > 32:
		ui_log.pop_front()

## WK-45 (CC-9.1 "ready = stamp plus goat bleat"): the skin's WK-53 bleat voice, rate-limited per goat. Returns the key played or "".
func _ui_bleat(skin: String) -> String:
	if not BLEAT_BY_SKIN.has(skin):
		return ""
	var now: int = Time.get_ticks_msec()
	if now - int(_ui_bleat_last.get(skin, -100000)) < int(UI_BLEAT_GAP * 1000.0) or voices_tagged("ui_bleat") >= UI_BLEAT_MAX_VOICES:
		return ""
	_ui_bleat_last[skin] = now
	var v: Dictionary = BLEAT_BY_SKIN[skin]
	var key: String = "bleat_" + str(v["hero"])
	play_sfx(key, {"pitch": float(v["pitch"]), "pitch_var": BLEAT_PITCH_VAR, "volume_db": UI_READY_BLEAT_DB + float(v["db"]),
		"tag": "ui_bleat"})
	last_ui_bleat = key
	return key

# --------------------------------------------------------------------- signal handlers

func _on_surface_bounced(surface, player, _normal, _contact) -> void:
	# WK-132: resting-contact jitter is not a bounce. surface_bounced fires EVERY physics tick while a goat rests on
	# a surface: Singularity pinned all four goats to the core bumper (~100 events/s at 38-95 px/s exit speed) and a
	# Rocketball court logged 2427 events in 30 s, 91 % under 250 px/s (median 6). Real bounces (Grassy Expanse,
	# 107 sampled) leave at >= 783 px/s. A slow contact sounds only as the ONSET of a contact (a landing): the
	# same goat must have been contact-free for BOUNCE_ONSET_GAP s; continuous slow contact stays silent.
	if player != null and is_instance_valid(player) and "velocity" in player:
		var pid: int = player.get_instance_id()
		var tnow: float = Time.get_ticks_msec() / 1000.0
		var last_c: float = float(_contact_last_t.get(pid, -10.0))
		_contact_last_t[pid] = tnow
		if (player.velocity as Vector2).length() < BOUNCE_SOUND_MIN_SPEED and tnow - last_c < BOUNCE_ONSET_GAP:
			bounce_micro_skipped += 1
			return
	# per-tier pitch: taller-tier surfaces read lower/bigger, small tiers ping higher (spec §2 nice-to-have)
	var pitch := 1.0
	if surface != null and is_instance_valid(surface):
		if surface.has_meta("bounce_tier_height"):
			var h: float = float(surface.get_meta("bounce_tier_height"))
			var ref: float = maxf(Tuning.bounce_height_trampoline, 1.0)
			pitch = clampf(sqrt(ref / maxf(h, 1.0)), 0.8, 1.35)
		elif surface.has_meta("bumper"):
			pitch = 1.25   # bumpers ping bright
	# WK-105 mix: bounces fire ~18/s with 4 goats on a sports court (2219 in a 120 s Dropshot) and stacked
	# the master over 0 dB; a 40 ms global floor merges same-instant multi-goat hits, and in SPORTS the
	# bounce sits 4 dB lower so the BALL touch is the hero sound there.
	var now: float = Time.get_ticks_msec() / 1000.0
	if now - _bounce_last_t < BOUNCE_MIN_GAP:
		return
	_bounce_last_t = now
	var db: float = BOUNCE_DB_SPORTS if _sports_active() else BOUNCE_DB_BRAWL   # WK-79b
	if _sports_active() and sfx_key_is_new("bounce"):   # AUD-4: the new el_bounce takes crowd 1.0-1.6 kHz on a court
		db += Tuning.aud4_new_bounce_sports_db   # AUD-4
	play_sfx("bounce", {"pitch": pitch, "pitch_var": 0.08, "volume_db": db, "tag": "bounce"})

func _on_smashed(_attacker, _victim, impulse) -> void:
	# volume scaled by hit solidity (impulse magnitude vs a full super blast)
	var t := clampf(impulse.length() / maxf(Tuning.super_boost_impulse_full, 1.0), 0.0, 1.0)
	# WK-79c (was -10..+2): a ring-out KO lands < 1 s after the heavy smash that caused it, and the smash (up to +2,
	# ~-12 dBFS RMS) out-shouted the KO pop (+1, ~-17) -> KO rise only +2.8/+3.2 LU. Smash tops out at -1 now; the KO leads.
	var db := lerpf(-12.0, -1.0, t)
	if t > 0.6:
		play_sfx("smash_heavy", {"volume_db": db, "pitch_var": 0.05})
	else:
		play_sfx("smash", {"volume_db": db, "pitch": 1.05, "pitch_var": 0.1})

## WK-96: a low, quiet whoosh as a pendulum ball sweeps through the bottom of its arc — only when the
## ball is on screen (three pendulums off-camera must not drone).
func _on_hazard_whoosh(_hazard, pos, _speed) -> void:
	var vp := get_viewport()
	if vp == null:
		return
	var sp: Vector2 = vp.get_canvas_transform() * (pos as Vector2)
	if not vp.get_visible_rect().grow(120.0).has_point(sp):
		return
	play_sfx("death_whoosh", {"volume_db": -15.0, "pitch": 0.62, "pitch_var": 0.05, "tier": TIER_FILLER})   # WK-132 ambience

func _on_super_boosted(_player) -> void:
	# WK-79b: explosion_boss is 74 % 20-60 Hz at -6 dBFS RMS; at -2 dB it ducked the whole SFX bus ~5 dB for 2.8 s and
	# read < 2 LU on a TV. Rumble tail down to -10 (peaks under the WK-79c -6 dB compressor threshold) + an interim mid "crack" layer
	# from the owner's slam.mp3 pitched down (distinct from smash_heavy at 1.0) until a real crack is sourced (audit S-1).
	play_sfx("super_fire", {"volume_db": -10.0, "pitch_var": 0.08})
	play_sfx("super_fire", {"path": "res://assets/sfx/slam_tight.ogg", "volume_db": -5.0, "pitch": 0.8, "pitch_var": 0.05})   # WK-79c (was -3): 17/20 supers hit the limiter
	# CD5-02: rumble + slam are both dark (centroid 66 / ~230 Hz), so K-weighted loudness barely moved (rise min -3.6 LU in CD5) and a super
	# fired inside a KO duck lost 4 dB more. The bright launch layer rides Stingers, past the SFX compressor and the duck.
	play_sfx("super_launch", {"volume_db": SUPER_LAUNCH_DB, "pitch_var": 0.05, "bus": _stinger_bus})   # CD5-02

func _on_exploded(_center, _radius) -> void:
	play_sfx("explode", {"volume_db": 0.0})

func _on_powerup_used(_player, _id) -> void:
	play_sfx("powerup_activate", {"volume_db": -2.0})

func _on_powerup_picked(_player, _id) -> void:
	play_sfx("powerup_pickup", {"volume_db": -3.0})

func _on_player_damaged(_player, level) -> void:
	# OWNER 2026-12-06: +-3 % pitch (was the +-6 % default) on 2 alternates per level: repeats vary without the hit going rubbery-voiced
	if int(level) >= 2:
		play_sfx("damage_2", {"volume_db": -3.0, "pitch_var": 0.03})
	else:
		play_sfx("damage_1", {"volume_db": -4.0, "pitch_var": 0.03})

func _on_player_healed(_player) -> void:
	play_sfx("heal", {"volume_db": -5.0})

func _on_countdown_tick(n) -> void:
	if int(n) <= 1:
		play_sfx("countdown_final", {"volume_db": COUNTDOWN_FINAL_DB})   # CD5-02 (was -2)
	else:
		play_sfx("countdown", {"volume_db": COUNTDOWN_DB})   # CD5-02 (was -4)

func _on_combat_started() -> void:
	# WK-79c had lifted GO 0 -> +3; CD5-02: that made GO the loudest jump of a stage (above the KO). Now under KO/goal/super.
	play_sfx("go", {"volume_db": GO_DB})   # CD5-02 (was +3)

func _on_match_started() -> void:
	_contact_last_t.clear()
	if _hush_on:   # WK-169c: a fresh match never inherits a showdown hush
		_hush_releasing = true   # WK-169c
		_hush_to(0.0, HUSH_OPEN_HZ, 0.0)   # WK-169c
	var ti: int = randi() % MUSIC_GAMEPLAY.size()   # WK-208: always drawn, so a forced track never shifts the global RNG
	if music_track_override >= 0:   # WK-208 QA (RecordBoot music=N)
		ti = clampi(music_track_override, 0, MUSIC_GAMEPLAY.size() - 1)
	_match_ti = ti   # AUD-2
	var old: Dictionary = {"slot": "gameplay", "path": MUSIC_GAMEPLAY[ti], "db": _wk208_trim(ti), "new": false}   # AUD-1: the old set's pick
	if Tuning.music_set != "new":   # AUD-1: old set = unchanged (one random gameplay_N for every mode)
		music_track = ti   # WK-208
		_music_start(old)   # WK-208 trim (was 0.0 for every track)  # AUD-1
		return
	var m: Dictionary   # AUD-1: new set - pick by mode (audit §3 hand-offs); every missing file falls back to the old file of its slot
	match _music_family():
		"sports":
			m = _music_pick("sports", MUSIC_GAMEPLAY[ti], _wk208_trim(ti))   # AUD-1 M5 (fallback: the old random pick)
		"trials":
			m = _music_pick("trials", MUSIC_GAMEPLAY[ti], _wk208_trim(ti))   # AUD-1 M6 (fallback: the old random pick)
		_:
			# AUD-1 brawl rotation M2 -> M3 -> M4 -> M2 ...: the next slot each brawl match (never the same slot twice in a row). The track
			# runs on through every stage (WK-21/41: only match_started picks music). RecordBoot music=N forces slot N-1 (clamped).
			var n: int = maxi(Tuning.aud1_brawl_fallback.size(), 1)
			var bi: int = (_brawl_last + 1) % n
			if music_track_override >= 0:
				bi = clampi(music_track_override, 0, n - 1)
			_brawl_last = bi
			var fb: int = clampi(int(Tuning.aud1_brawl_fallback[bi]) if bi < Tuning.aud1_brawl_fallback.size() else 0, 0,
				MUSIC_GAMEPLAY.size() - 1)
			m = _music_pick("brawl_%d" % bi, MUSIC_GAMEPLAY[fb], _wk208_trim(fb))
			if not bool(m["new"]):
				ti = fb
	music_track = -1 if bool(m["new"]) else ti   # WK-208 QA: the gameplay_N index that plays, -1 = a new-set file  # AUD-1
	_music_start(m)   # AUD-1

## WK-208 trim of MUSIC_GAMEPLAY[i] (0 dB past the table's end).
func _wk208_trim(i: int) -> float:   # AUD-1 (was inline in _on_match_started)
	var trims: Array = Tuning.wk208_music_track_db   # WK-208: per-track level match
	return float(trims[i]) if i >= 0 and i < trims.size() else 0.0

## AUD-1: the running match's music family from GameConfig.match_config.mode_id: "sports" (sports / rocketball / dropshot - mirrors
## SportsMode.is_sports_mode, no class_name ref from an autoload), "trials", else "brawl".
func _music_family() -> String:
	var cfg = GameConfig.match_config
	var mid: String = str(cfg.mode_id) if cfg != null else "brawl"
	if mid in ["sports", "rocketball", "dropshot"]:
		return "sports"
	if mid == "trials":
		return "trials"
	return "brawl"

func _on_match_won(_widx) -> void:
	play_sfx("match_win", {"volume_db": MATCH_WIN_DB, "bus": _stinger_bus})   # WK-163 (was 0 on SFX)
	var sb: Dictionary = _music_pick("scoreboard", MUSIC_SCOREBOARD, 0.0)   # AUD-1: old scoreboard.mp3 or M7
	var j1: Dictionary = _music_pick("jingle_win", "", 0.0)   # AUD-1: J1 only in the new set (old: no jingle, the loop starts at once)
	if bool(j1["new"]):
		_music_start(j1, false)   # AUD-1: the fanfare one-shot on the music voice ...
		_music_queue = sb         # AUD-1: ... then the victory loop starts at its end (_on_music_finished)
	else:
		_music_start(sb)   # AUD-1 (was play_music(MUSIC_SCOREBOARD, true, 0.0))

## WK-179 (soak F1): the lobby NEW FLAIR card and the arena-select CIRCUIT UNLOCKED banner reuse the win fanfare sample but
## NOT match_won (that also swaps the music to the scoreboard loop, which then played in the front end until the next match).
func _on_unlock_celebrated(_kind) -> void:
	var j2: Dictionary = _music_pick("jingle_unlock", "", 0.0)   # AUD-1: J2 in the new set (if it exists), else the old cheer
	var o: Dictionary = {"volume_db": Tuning.wk179_unlock_sting_db + float(j2["db"]), "bus": _stinger_bus, "tag": "unlock_sting"}
	if bool(j2["new"]):
		o["path"] = str(j2["path"])   # AUD-1: same key / level slot, the new file (music never changes - WK-179)
		o["pitch_var"] = 0.0          # AUD-1: a pitched jingle stays in M1's key
	play_sfx("match_win", o)

## WK-163: FIRST BLOOD / TWO LEFT land on the same tick as a KO, so on the SFX bus the KO duck ate 4 dB of them. Moved to the
## Stingers bus at their old absolute level (was -1 / -2 on SFX: -2.5 bus, ~1 dB compression on the TWO LEFT peak).
func _on_first_blood(_ai) -> void:
	play_sfx("first_blood", {"volume_db": -3.5, "bus": _stinger_bus})   # WK-163

func _on_two_left() -> void:
	play_sfx("two_left", {"volume_db": -5.5, "bus": _stinger_bus})   # WK-163

func _on_killed(victim, cause, _attacker) -> void:
	# SPORTS (WK-105): nobody "dies" in sports. A goat that drops out of the court (a Dropshot hole, a
	# rare knock out of bounds) gets the comedic slide-whistle whoop, never the brawl death sting. An
	# in-bounds hazard KO there keeps a quieter death pop until WK-112 turns hazards into stuns.
	if _sports_active():
		if _out_of_court(victim):
			play_sfx("sports_fall", {"volume_db": -4.0, "pitch_var": 0.08})
		else:
			play_sfx("ko_boom", {"volume_db": KO_BOOM_SPORTS_DB, "pitch_var": KO_BOOM_PITCH_VAR, "tag": "sports_ko"})   # OWNER 2026-12-06 (was "death" -8)
		return
	# OWNER 2026-12-06: every brawl / trials KO (any cause, ring-out included) = ONE explosion on the Stingers bus (past the SFX
	# compressor, WK-163); the SFX bed ducks KO_DUCK_DB for ~0.3 s underneath. Same files in both SFX sets.
	play_sfx("ko_boom", {"volume_db": KO_BOOM_DB, "pitch_var": KO_BOOM_PITCH_VAR, "bus": _stinger_bus, "tag": "ko_" + str(cause)})
	_start_ko_duck()   # WK-163

# --------------------------------------------------------------------- sports (WK-105 / SP-01)

## Ball touch: one "thwock" per accepted strike, pitch DOWN + volume UP with impact (soft tap = bright
## and quiet, hard hit = deep and loud), a small random pitch spread, a low body thump layered on hard
## hits, and a distinct heavier hit on the power shot. Rate-limited: a soft touch inside the gap after
## the last heard touch is swallowed unless it is clearly harder (dribbles never machine-gun).
func _on_ball_struck(_ball, _player, impact, is_power) -> void:
	ball_strikes_seen += 1
	var t: float = clampf(inverse_lerp(BALL_IMPACT_LO, BALL_IMPACT_HI, float(impact)), 0.0, 1.0)
	var now: float = Time.get_ticks_msec() / 1000.0
	var gap: float = lerpf(BALL_GAP_SOFT, BALL_GAP_HARD, t)
	var since: float = now - _ball_last_t
	if not bool(is_power) and since < gap and t < _ball_last_amt + 0.25:
		return
	var duck: float = BALL_REPEAT_DUCK * (1.0 - t) if since < BALL_REPEAT_WINDOW else 0.0
	_ball_last_t = now
	_ball_last_amt = t
	ball_strikes_heard += 1
	if bool(is_power):
		# WK-109: a WK-109 ball (soccer, switch ON) only reports POWER for a real power shot, so its cue rides the Stingers bus
		# (past the SFX compressor, the WK-163 KO pattern) over a short SFX-bed duck. OFF / other balls: today's SFX routing.
		var wk109: bool = _ball != null and is_instance_valid(_ball) and _ball.get("wk109_on") == true  # WK-109
		var pbus: String = _stinger_bus if wk109 else "SFX"  # WK-109
		play_sfx("ball_power", {"volume_db": BALL_DB_POWER, "pitch": 0.92, "pitch_var": 0.05, "bus": pbus})  # WK-109 (bus)
		play_sfx("ball_body", {"volume_db": -6.0, "pitch": 0.9, "pitch_var": 0.04, "bus": pbus})  # WK-109 (bus)
		if wk109:  # WK-109
			ball_power_stinger += 1  # WK-109
			_start_power_duck()  # WK-109
		return
	play_sfx("ball_hit", {"volume_db": lerpf(BALL_DB_SOFT, BALL_DB_HARD, t) + duck,
		"pitch": lerpf(1.3, 0.92, t), "pitch_var": 0.06})
	if t > 0.55:
		# sub-heavy layer (~110 Hz centroid): kept low, it eats master headroom invisibly
		play_sfx("ball_body", {"volume_db": lerpf(-16.0, -9.0, (t - 0.55) / 0.45), "pitch_var": 0.05})

## Goal / point (EventBus.goal_scored, WK-106: emitted once per goal at STAGE_END entry, the tick the
## latched goal_zone is polled). team = the team AWARDED the goal. Each team has its own rising sax run +
## the crowd + a net-bulge thump; an OWN GOAL (soccer only, SportsMode's credit) gets the descending
## wah-wah + an "aww no" + a muted crowd instead. Dropshot points never arrive as own goals.
func _on_goal_scored(team, _scorer, own_goal) -> void:
	last_goal_own = bool(own_goal)
	if bool(own_goal):
		play_sfx("own_goal", {"volume_db": 4.0, "pitch_var": 0.0, "protect": true})
		play_sfx("own_goal_groan", {"volume_db": -9.0, "pitch_var": 0.04, "protect": true})
		play_sfx("goal_crowd", {"volume_db": -9.0, "pitch": 0.85, "pitch_var": 0.0, "protect": true})
		return
	# WK-79c (was +4): removing the SFX makeup cost the stinger 4 dB net (point rise +5.2 -> +3.7 LU); file peak -10 -> -3
	# WK-163: sax + crowd on the Stingers bus (was +9 / +2 on SFX, flattened by its compressor: goal rise +5.3 LU)
	play_sfx("goal_red" if int(team) == 0 else "goal_blue", {"volume_db": GOAL_SAX_DB, "pitch_var": 0.0, "protect": true,
		"bus": _stinger_bus})
	play_sfx("goal_crowd", {"volume_db": GOAL_CROWD_DB, "pitch_var": 0.03, "protect": true, "bus": _stinger_bus})
	play_sfx("ball_body", {"volume_db": -5.0, "pitch": 0.8, "pitch_var": 0.0})   # net-bulge thump

var last_goal_own := false       # QA: was the most recent voiced goal an own goal

## WK-121 Dropshot floor tiles: hit 1 = a dry crack (bright, quiet - it lands on top of the ball's own
## floor bounce), hit 2 = a gritty crunch + low knock as the hole opens (the warning that a point is coming).
func _on_drop_tile_hit(_tile, broken) -> void:
	if bool(broken):
		play_sfx("tile_break", {"volume_db": -4.0, "pitch": 0.95, "pitch_var": 0.06})
		play_sfx("tile_break_body", {"volume_db": -8.0, "pitch": 0.9, "pitch_var": 0.05})
	else:
		play_sfx("tile_crack", {"volume_db": -6.0, "pitch": 1.5, "pitch_var": 0.08})   # WK-79b (was -9 / 1.15: 170 Hz centroid, buried)

## WK-53 bleat / taunt (EventBus.bleated). Each hero has its own goat; a ghost plays the ghost variant +3 st.
## Rate limit per player (same numbers as the ghost spec: one per ghost_bleat_min_interval, <= ghost_bleat_max_per_s
## in any second) + a global cap of BLEAT_MAX_VOICES live bleats; bleats are PRIORITY tier (WK-132: they
## steal filler / normal voices, never another priority sound unless the pool is all priority).
## Wall-clock based, so it also holds on the ScoreScreen / while paused.
func _on_bleated(player_idx, ghost) -> void:
	bleats_seen += 1
	var idx: int = int(player_idx)
	var is_ghost: bool = bool(ghost)
	var now: int = Time.get_ticks_msec()
	var hist: Array = (_bleat_hist.get(idx, []) as Array).filter(func(t) -> bool: return now - int(t) < 1000)
	if not hist.is_empty() and float(now - int(hist.back())) / 1000.0 < Tuning.ghost_bleat_min_interval:
		_bleat_hist[idx] = hist
		return
	if hist.size() >= Tuning.ghost_bleat_max_per_s:
		_bleat_hist[idx] = hist
		return
	if voices_tagged("bleat") >= BLEAT_MAX_VOICES:
		return
	var v: Dictionary = _bleat_voice(idx)
	var key: String = ("bleat_ghost_" if is_ghost else "bleat_") + str(v["hero"])
	var pitch: float = float(v["pitch"]) * (BLEAT_GHOST_PITCH if is_ghost else 1.0)
	var db: float = (BLEAT_GHOST_DB if is_ghost else BLEAT_DB) + float(v["db"])
	var before := sfx_fired
	play_sfx(key, {"pitch": pitch, "pitch_var": BLEAT_PITCH_VAR, "volume_db": db, "tag": "bleat"})
	if sfx_fired == before:
		return   # pool full (or file missing): dropped, not counted against the rate limit
	hist.append(now)
	_bleat_hist[idx] = hist
	bleats_heard += 1
	bleat_log.append({"ms": now, "idx": idx, "ghost": is_ghost, "key": key, "pitch": snappedf(pitch, 0.001)})
	if bleat_log.size() > 32:
		bleat_log.pop_front()

## The bleating player's hero voice: their worn skin (living Player, else their GhostGoat), else a stable pick by idx.
func _bleat_voice(idx: int) -> Dictionary:
	var skin := ""
	var scene := get_tree().current_scene
	if scene != null and "players" in scene:
		var ps: Array = scene.players
		if idx >= 0 and idx < ps.size() and is_instance_valid(ps[idx]) and "skin" in ps[idx]:
			skin = str(ps[idx].skin)
	if skin == "" and scene != null and scene.has_method("ghost_director"):
		var gd = scene.ghost_director()
		if gd != null and gd.has_method("ghost_for"):
			var g = gd.ghost_for(idx)
			if g != null and "skin" in g:
				skin = str(g.skin)
	if BLEAT_BY_SKIN.has(skin):
		return BLEAT_BY_SKIN[skin]
	return {"hero": BLEAT_FALLBACK_ORDER[posmod(idx, BLEAT_FALLBACK_ORDER.size())], "pitch": 1.0, "db": 0.0}

# --------------------------------------------------------------------- WK-20e spawn-truce dry click
var super_locks_seen := 0        # QA: every EventBus.super_lock_pressed received  # WK-20e
var super_locks_heard := 0       # QA: clicks actually played (rest = the per-goat gap)  # WK-20e
var _lock_click_last := {}       # player instance id -> ms of its last click  # WK-20e

## WK-20e: a super press was dropped by the spawn truce (or the R4 re-arm gate) -> one soft dry click, rate-limited per goat.
func _on_super_lock_pressed(player) -> void:
	super_locks_seen += 1
	if player == null or not is_instance_valid(player):
		return
	var id: int = player.get_instance_id()
	var now: int = Time.get_ticks_msec()
	if now - int(_lock_click_last.get(id, -100000)) < int(Tuning.super_lock_click_gap * 1000.0):
		return
	_lock_click_last[id] = now
	play_sfx("super_locked", {"volume_db": Tuning.super_lock_click_db, "pitch": Tuning.super_lock_click_pitch,
		"pitch_var": 0.04, "tag": "super_locked:%d" % id})
	super_locks_heard += 1

## WK-26: a goat entered super AIM -> the rising wind-up, held only while that aim lasts (_tick_aim_voices fades it).
func _on_super_aim_started(player) -> void:
	super_aims_seen += 1
	if player == null or not is_instance_valid(player):
		return
	var id: int = player.get_instance_id()
	_release_aim_voice(id)   # never two wind-ups for one goat
	var tag := "super_aim:%d" % id
	var before := sfx_fired
	play_sfx("super_aim", {"volume_db": SUPER_AIM_DB, "pitch_var": 0.0, "tag": tag})
	if sfx_fired == before:
		return
	for v in _voices:   # WK-246 (super_aim is NORMAL tier, never a reserve voice; scan both anyway)
		if v.playing and str(v.get_meta("tag", "")) == tag:
			_aim_voices[id] = {"p": player, "v": v, "tag": tag, "fade": false}
			super_aims_heard += 1
			break

func _tick_aim_voices(delta: float) -> void:
	if _aim_voices.is_empty():
		return
	var paused: bool = get_tree().paused
	for id in _aim_voices.keys():
		var e: Dictionary = _aim_voices[id]
		var v: AudioStreamPlayer = e["v"]
		if not v.playing or str(v.get_meta("tag", "")) != str(e["tag"]):
			_aim_voices.erase(id)   # finished (the 2 s cap) or its voice was recycled
			continue
		var p = e["p"]
		var holding: bool = is_instance_valid(p) and not p.is_dead() and p.is_super_aiming() 			and not bool(p.get("frozen")) and not paused
		if holding and not bool(e["fade"]):
			continue
		e["fade"] = true
		v.volume_db -= 40.0 * delta / SUPER_AIM_FADE
		if v.volume_db <= SUPER_AIM_DB - 40.0:
			_release_aim_voice(id)

func _release_aim_voice(id: int) -> void:
	if not _aim_voices.has(id):
		return
	var e: Dictionary = _aim_voices[id]
	var v: AudioStreamPlayer = e["v"]
	if v.playing and str(v.get_meta("tag", "")) == str(e["tag"]):
		v.stop()
		v.set_meta("tag", "")
	_aim_voices.erase(id)

# --------------------------------------------------------------------- WK-131 kickoff gates

const GATE_CLONK_BASE_PITCH := 1.25   # lifts the ~230 Hz wood knock into the brief's 250-400 Hz body (x 0.9-1.15 by speed)
const GATE_CLONK_DB_SOFT := -12.0
const GATE_CLONK_DB_HARD := -3.0      # under a power shot (-1), over a soft ball tap
const GATE_CLONK_GAP := 0.08          # s: a ball pinned on the gate re-contacting can't machine-gun the clonk
const GATE_OOH_GAP := 1.5             # s rate limit on the crowd ooh (brief §11)
const GATE_TICK_DB := -9.0
const GATE_WHISTLE_DB := -2.0         # WK-79b (was 0: file peak -1.4 sat at the limiter): loudest gate cue, under the goal stinger (+4)
var gate_clonks := 0                  # QA counters (audio has no visual proof)
var gate_oohs_wanted := 0             # hard hits that WANT the ooh (silent until a crowd_ooh asset exists)
var gate_ticks := 0
var gate_whistles := 0
var gate_whistle_ms := -1             # Time.get_ticks_msec() of the last whistle (QA: lines up with the open)
var _gate_clonk_last := -10.0
var _gate_ooh_last := -10.0

## A ball clonked off a closed kickoff gate: hollow knock pitched and scaled by impact speed, a quiet rubbery boing tail,
## and (>= Tuning.sports_gate_ooh_speed) the crowd ooh. No hit-stop, no shake: it is a block, not a goal.
func _on_kickoff_gate_hit(_team, speed) -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	var v: float = float(speed)
	if now - _gate_clonk_last >= GATE_CLONK_GAP:
		_gate_clonk_last = now
		var t: float = clampf(inverse_lerp(Tuning.sports_gate_fx_min_speed, 2400.0, v), 0.0, 1.0)
		play_sfx("gate_clonk", {"volume_db": lerpf(GATE_CLONK_DB_SOFT, GATE_CLONK_DB_HARD, t),
			"pitch": GATE_CLONK_BASE_PITCH * lerpf(1.15, 0.9, t), "pitch_var": 0.03})
		play_sfx("gate_boing", {"volume_db": lerpf(-22.0, -15.0, t), "pitch": 0.72, "pitch_var": 0.04, "tier": TIER_FILLER})
		gate_clonks += 1
	if v >= Tuning.sports_gate_ooh_speed and now - _gate_ooh_last >= GATE_OOH_GAP:
		_gate_ooh_last = now
		gate_oohs_wanted += 1
		play_sfx("crowd_ooh", {"volume_db": -8.0, "pitch_var": 0.03})   # old set: no-op (no asset); AUD-3 new set: el_crowd_ooh

func _on_kickoff_gates_open() -> void:
	play_sfx("whistle_double", {"volume_db": GATE_WHISTLE_DB, "pitch_var": 0.0})
	play_sfx("gate_whine", {"volume_db": GATE_TICK_DB + 3.0, "pitch": 1.6, "pitch_var": 0.0})   # the ratchet's final click on T
	gate_whistles += 1
	gate_whistle_ms = Time.get_ticks_msec()

func _on_kickoff_gate_dropped() -> void:
	play_sfx("gate_clonk", {"volume_db": -8.0, "pitch": GATE_CLONK_BASE_PITCH * 1.2, "pitch_var": 0.02})

func _on_kickoff_gate_tick(n) -> void:
	gate_ticks += 1
	play_sfx("gate_whine", {"volume_db": GATE_TICK_DB, "pitch": minf(1.0 + 0.12 * float(n), 1.5), "pitch_var": 0.0})

# --------------------------------------------------------------------- WK-116 pressure nets

const PRESSURE_BED_STREAM := "res://assets/sfx/crowd_murmur_loop.ogg"
const PRESSURE_CHANT_STREAM := "res://assets/sfx/crowd_clap_loop.ogg"
const PRESSURE_OFF_DB := -60.0
const PRESSURE_BED_IN_RATE := 60.0     # dB/s: the bed's first fade-in from silence to Tuning.sports_pressure_bed_db_lo
const PRESSURE_CHANT_IN_S := 0.4       # s the chant takes to fade in at step 2
const PRESSURE_CHUNK_DELAY := 0.07     # s between the "ka" and the "CHUNK"
const PRESSURE_MOUTH_STAGGER := 0.035  # s between the two mouths' ka-CHUNKs (one per mouth, thicker than one)
var pressure_events: Array = []        # QA: every EventBus.sports_pressure step received this session
var _pressure_bed: AudioStreamPlayer = null
var _pressure_chant: AudioStreamPlayer = null
var _bed_db := PRESSURE_OFF_DB
var _bed_goal := PRESSURE_OFF_DB       # where the bed is heading
var _bed_rate := 0.0                   # dB/s toward _bed_goal
var _bed_next := PRESSURE_OFF_DB       # second leg (the +6 dB swell) after the fade-in reaches bed_db_lo
var _bed_next_rate := 0.0
var _chant_db := PRESSURE_OFF_DB
var _chant_goal := PRESSURE_OFF_DB
var _chant_rate := 0.0

func _pressure_loop(path: String) -> AudioStreamPlayer:
	var pl := AudioStreamPlayer.new()
	pl.bus = "SFX"
	pl.volume_db = PRESSURE_OFF_DB
	var st := _stream(path)
	if st != null:
		if st is AudioStreamOggVorbis:
			(st as AudioStreamOggVorbis).loop = true
		pl.stream = st
	add_child(pl)
	return pl

## step 0 anticipation: the murmur bed fades in, then swells +6 dB over warn_s. 1: ka-CHUNK per mouth + crowd OOOH. 2: heavier
## ka-CHUNK per mouth + the clap-chant loop (until the goal). -1: bed + chant fade out (the goal roar takes over).
func _on_sports_pressure(step) -> void:
	var st: int = int(step)
	pressure_events.append(st)
	if _pressure_bed == null:
		var sb: Array = _pressure_loop_src("bed")       # AUD-3: the active set's murmur file + its dB offset
		var sc: Array = _pressure_loop_src("chant")     # AUD-3
		_pressure_bed = _pressure_loop(str(sb[0]))      # AUD-3 (was PRESSURE_BED_STREAM)
		_pressure_chant = _pressure_loop(str(sc[0]))    # AUD-3 (was PRESSURE_CHANT_STREAM)
		_bed_off = float(sb[1])                         # AUD-3
		_chant_off = float(sc[1])                       # AUD-3
	var lo: float = Tuning.sports_pressure_bed_db_lo
	var hi: float = Tuning.sports_pressure_bed_db_hi
	match st:
		0:
			_bed_start(lo, PRESSURE_BED_IN_RATE)
			_bed_next = hi
			_bed_next_rate = absf(hi - lo) / maxf(Tuning.sports_pressure_warn_s, 0.05)
		1, 2:
			if _bed_goal < hi - 0.01 and _bed_next < hi - 0.01:   # the anticipation was skipped (warn 0): straight to the swell level
				_bed_start(hi, PRESSURE_BED_IN_RATE)
			var heavy: bool = st == 2
			_pressure_clunk(heavy, 0.0)
			_pressure_clunk(heavy, PRESSURE_MOUTH_STAGGER)
			if not heavy:
				play_sfx("pressure_ooh", {"volume_db": Tuning.sports_pressure_ooh_db, "pitch": 0.74, "pitch_var": 0.02})
			else:
				if _pressure_chant != null and _pressure_chant.stream != null:
					if not _pressure_chant.playing:
						_chant_db = PRESSURE_OFF_DB
						_pressure_chant.volume_db = _chant_db
						_pressure_chant.play()
					_chant_goal = Tuning.sports_pressure_chant_db
					_chant_rate = absf(_chant_goal - PRESSURE_OFF_DB) / PRESSURE_CHANT_IN_S
		-1:
			var fo: float = maxf(Tuning.sports_pressure_fade_out_s, 0.01)
			_bed_goal = PRESSURE_OFF_DB
			_bed_rate = absf(_bed_db - PRESSURE_OFF_DB) / fo
			_bed_next = PRESSURE_OFF_DB
			_bed_next_rate = 0.0
			_chant_goal = PRESSURE_OFF_DB
			_chant_rate = absf(_chant_db - PRESSURE_OFF_DB) / fo

func _bed_start(goal: float, rate: float) -> void:
	if _pressure_bed == null or _pressure_bed.stream == null:
		return
	if not _pressure_bed.playing:
		_bed_db = PRESSURE_OFF_DB
		_pressure_bed.volume_db = _bed_db
		_pressure_bed.play()
	_bed_goal = goal
	_bed_rate = rate
	_bed_next = goal
	_bed_next_rate = 0.0

## One mouth's two-hit mechanical ka-CHUNK (step 2: lower, +3 dB, with a slam under the CHUNK).
func _pressure_clunk(heavy: bool, delay: float) -> void:
	var db: float = Tuning.sports_pressure_clunk_db + (3.0 if heavy else 0.0)
	var ka := func() -> void:
		play_sfx("pressure_ka", {"volume_db": db - 3.0, "pitch": 1.25 if heavy else 1.5, "pitch_var": 0.04})
	var chunk := func() -> void:
		play_sfx("pressure_chunk", {"volume_db": db, "pitch": 0.62 if heavy else 0.78, "pitch_var": 0.03})
		if heavy:
			play_sfx("pressure_slam", {"volume_db": db - 5.0, "pitch": 0.7, "pitch_var": 0.03})
	if delay <= 0.0:
		ka.call()
	else:
		get_tree().create_timer(delay).timeout.connect(ka)
	get_tree().create_timer(delay + PRESSURE_CHUNK_DELAY).timeout.connect(chunk)

## Volume legs + pause: the loops pause with the game (this node always processes, so they are paused by hand).
func _tick_pressure_loops(delta: float) -> void:
	if _pressure_bed == null:
		return
	var paused: bool = get_tree().paused
	for pl in [_pressure_bed, _pressure_chant]:
		if pl != null and (pl.playing or pl.stream_paused):   # a paused player reports playing == false
			pl.stream_paused = paused
	if paused:
		return
	_bed_db = move_toward(_bed_db, _bed_goal, _bed_rate * delta)
	if is_equal_approx(_bed_db, _bed_goal) and _bed_next != _bed_goal:
		_bed_goal = _bed_next
		_bed_rate = _bed_next_rate
	_pressure_bed.volume_db = _bed_db + _bed_off   # AUD-3: + the active file's offset
	if _bed_db <= PRESSURE_OFF_DB + 0.01 and _bed_goal <= PRESSURE_OFF_DB and _pressure_bed.playing:
		_pressure_bed.stop()
	_chant_db = move_toward(_chant_db, _chant_goal, _chant_rate * delta)
	_pressure_chant.volume_db = _chant_db + _chant_off   # AUD-3
	if _chant_db <= PRESSURE_OFF_DB + 0.01 and _chant_goal <= PRESSURE_OFF_DB and _pressure_chant.playing:
		_pressure_chant.stop()

# --------------------------------------------------------------------- WK-110 sports tension

var tension_cues: Array = []   # WK-110 QA: kinds received this session
## WK-110 (SP-08): the kickoff MATCH POINT / GOLDEN GOAL plate's cue, existing assets only, on the Stingers bus (WK-163 payoff
## routing). MATCH POINT = the combo_preBreak tension sting (two_left) + the WK-105 goal crowd slowed into a low swell. GOLDEN GOAL
## = the referee double whistle (WK-131) + the sting a step lower + a louder crowd swell. It lands on the countdown "3" beep.
func _on_sports_tension(kind) -> void:   # WK-110
	tension_cues.append(str(kind))
	if str(kind) == "golden_goal":
		play_sfx("whistle_double", {"volume_db": Tuning.wk110_gg_whistle_db, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk110"})
		play_sfx("two_left", {"volume_db": Tuning.wk110_gg_sting_db, "pitch": 0.84, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk110"})
		play_sfx("goal_crowd", {"volume_db": Tuning.wk110_crowd_db + 4.0, "pitch": 0.8, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk110"})
	else:
		play_sfx("two_left", {"volume_db": Tuning.wk110_mp_sting_db, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk110"})
		play_sfx("goal_crowd", {"volume_db": Tuning.wk110_crowd_db, "pitch": 0.74, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk110"})

# --------------------------------------------------------------------- WK-183 refuel ding

var refuel_ticks_seen := 0     # WK-183 QA: every EventBus.refuel_ticked received
var refuel_dings := 0          # WK-183 QA: dings played (the rest were inside the per-goat gap)
var refuel_log: Array = []     # WK-183 QA: last 32 heard {ms, player, amount, st}
var _refuel_last := {}         # WK-183: player instance id -> msec of its last heard ding
var refuel_dings_low := 0      # WK-183b QA: dings from a tank under Tuning.wk183b_low_ratio (never gated past the WK-183 gap)
var refuel_skips := {"gap": 0, "topup_small": 0, "topup_gap": 0}   # WK-183b QA: why the other ticks stayed silent
## WK-183 (UX FIX 5): the sports fuel arc's refund tick fired (a goat's tank rose this frame). One short glug-ding on the SFX bed,
## ~10 dB under a ball touch, pitch +0 .. +wk183_ding_st_max semitones with the fuel gained, at most one per wk183_ding_gap_s
## per goat (real time). Only SportsFuelArc emits, so brawl never hears it. WK-183b: top-ups of a tank already at / over
## Tuning.wk183b_low_ratio are thinned (min amount + a longer per-goat gap); the WK-175c wall path below gates only a sports CPU top-up.
func _on_refuel_ticked(player, amount) -> void:   # WK-183
	refuel_ticks_seen += 1
	if not Tuning.wk183_ding_on or player == null or not is_instance_valid(player):
		return
	var now: int = Time.get_ticks_msec()
	var id: int = (player as Object).get_instance_id()
	var since: int = now - int(_refuel_last.get(id, -100000))
	if since < int(Tuning.wk183_ding_gap_s * 1000.0):
		refuel_skips["gap"] = int(refuel_skips["gap"]) + 1   # WK-183b QA
		return
	# WK-183b (CD12-03): a top-up of a tank already at / over wk183b_low_ratio dings only if it adds >= wk183b_topup_min_amt AND
	# this goat's last ding is >= wk183b_topup_gap_s old. A LOW refuel (empty -> full, low -> ok) always dings (gap above only).
	var fv: Variant = player.get("fuel")
	var from_ratio: float = clampf((float(fv) - float(amount)) / maxf(Tuning.fuel_max, 0.001), 0.0, 1.0) if fv != null else 0.0
	var low: bool = from_ratio < Tuning.wk183b_low_ratio
	if Tuning.wk183b_on and not low:
		if float(amount) < Tuning.wk183b_topup_min_amt:
			refuel_skips["topup_small"] = int(refuel_skips["topup_small"]) + 1   # WK-183b QA
			return
		if since < int(Tuning.wk183b_topup_gap_s * 1000.0):
			refuel_skips["topup_gap"] = int(refuel_skips["topup_gap"]) + 1   # WK-183b QA
			return
	_refuel_last[id] = now
	var u: float = clampf(inverse_lerp(Tuning.wk183_ding_amt_lo, Tuning.wk183_ding_amt_hi, float(amount)), 0.0, 1.0)
	var st: float = u * Tuning.wk183_ding_st_max
	var db: float = Tuning.wk183_ding_db if (player as Node).is_in_group("human") else Tuning.wk183_ding_cpu_db   # WK-183 re-grade: CPUs 6 dB down
	play_sfx("refuel_ding", {"volume_db": db, "pitch": pow(2.0, st / 12.0), "pitch_var": 0.0, "tag": "wk183"})
	refuel_dings += 1
	if low:
		refuel_dings_low += 1   # WK-183b QA
	refuel_log.append({"ms": now, "player": str(player.name), "amount": snappedf(float(amount), 0.1), "st": snappedf(st, 0.01), "db": db,
		"from": snappedf(from_ratio, 0.01), "low": low})   # WK-183b: + the tank ratio before the refund
	if refuel_log.size() > 32:
		refuel_log.pop_front()

# --------------------------------------------------------------------- WK-175c wall refund ding / tok

var wall_dings := 0            # WK-175c QA: paying-wall dings played
var wall_dings_shared := 0     # WK-175c QA: paying-wall cues whose ding was already heard (the WK-183 arc ticked first, same goat < gap)
var wall_toks := 0             # WK-175c QA: blocked-wall toks played
var wall_dings_183b_skipped := 0   # WK-183b QA: sports CPU paying-wall top-up dings dropped (_wk183b_wall_topup_skip)
var wall_cue_log: Array = []   # WK-175c QA: last 64 {ms, player, paid, amount, db, cpu}
## WK-175c (CD6 WK-175 FIX 1): Player emitted EventBus.wall_refund_cue (WR live, WALL-class contact, already rate-limited per goat).
## PAID -> the WK-183 refuel ding, through the SAME per-goat throttle (_refuel_last): in sports the fuel arc's refund tick fires
## later in the same frame and is swallowed there, so a paying wall dings exactly once. BLOCKED -> "wall_tok" (dull knock).
## CPU-owned goats play both 6 dB under a human (Tuning.wk175c_*_cpu_db). WK-183b: a SPORTS CPU goat's paying-wall top-up ding
## follows the arc's top-up rule (_wk183b_wall_topup_skip); brawl / trials and every human goat are unchanged.
func _on_wall_refund_cue(player, paid, amount, _contact, _normal) -> void:   # WK-175c
	if not Tuning.wk175c_cues_on or player == null or not is_instance_valid(player):
		return
	var human: bool = (player as Node).is_in_group("human")
	var now: int = Time.get_ticks_msec()
	var db: float
	if bool(paid):
		var id: int = (player as Object).get_instance_id()
		var since: int = now - int(_refuel_last.get(id, -100000))   # WK-183b
		if since < int(Tuning.wk183_ding_gap_s * 1000.0):
			wall_dings_shared += 1   # this goat's ding is already ringing (one path, never a double ding)
			db = 0.0
		elif _wk183b_wall_topup_skip(player, float(amount), since, human):   # WK-183b: a SPORTS CPU goat's top-up (brawl never)
			wall_dings_183b_skipped += 1   # WK-183b QA
			db = 0.0
		else:
			_refuel_last[id] = now
			var u: float = clampf(inverse_lerp(Tuning.wk183_ding_amt_lo, Tuning.wk183_ding_amt_hi, float(amount)), 0.0, 1.0)
			db = Tuning.wk175c_ding_db if human else Tuning.wk175c_ding_cpu_db
			play_sfx("refuel_ding", {"volume_db": db, "pitch": pow(2.0, u * Tuning.wk183_ding_st_max / 12.0), "pitch_var": 0.0, "tag": "wk175c"})
			wall_dings += 1
	else:
		db = Tuning.wk175c_tok_db if human else Tuning.wk175c_tok_cpu_db
		play_sfx("wall_tok", {"volume_db": db, "pitch": Tuning.wk175c_tok_pitch, "pitch_var": 0.04, "tag": "wk175c"})
		wall_toks += 1
	wall_cue_log.append({"ms": now, "player": str((player as Node).name), "paid": bool(paid), "amount": snappedf(float(amount), 0.1), "db": db, "cpu": not human})
	if wall_cue_log.size() > 64:
		wall_cue_log.pop_front()

## WK-183b: true = drop this paying-wall ding. Only a CPU goat that has a sports fuel arc (meta "wk183_arc": sports only, so brawl /
## trials and every human goat keep the WK-175c ding exactly), and only a TOP-UP: tank at / over wk183b_low_ratio before the refund
## and (amount < wk183b_topup_min_amt or this goat's last ding < wk183b_topup_gap_s ago). The tok and the flare are untouched.
func _wk183b_wall_topup_skip(player, amount: float, since_ms: int, human: bool) -> bool:   # WK-183b
	if not Tuning.wk183b_on or not Tuning.wk183b_wall_cpu_on or human or not (player as Object).has_meta("wk183_arc"):
		return false
	var fv: Variant = player.get("fuel")
	if fv == null:
		return false
	if (float(fv) - amount) / maxf(Tuning.fuel_max, 0.001) < Tuning.wk183b_low_ratio:
		return false
	return amount < Tuning.wk183b_topup_min_amt or since_ms < int(Tuning.wk183b_topup_gap_s * 1000.0)

# --------------------------------------------------------------------- WK-48 dry-tank sputter

var wk48_coughs_seen := 0      # WK-48 QA: every EventBus.jet_sputtered received
var wk48_coughs_heard := 0     # WK-48 QA: coughs that played
var wk48_skips := {"gap": 0, "cpu_shared": 0, "holdoff": 0, "voices": 0, "off": 0}   # WK-48 QA: why the rest stayed silent
var wk48_log: Array = []       # WK-48 QA: last 32 heard {ms, player, dry, db, cpu}
var _wk48_last := {}           # WK-48: player instance id -> msec of its last heard cough
var _wk48_cpu_last := -100000  # WK-48: msec of the last heard CPU cough (any CPU)
var _wk48_cue_last := {}       # WK-48: player instance id -> msec of its last wall cue / refuel tick
var _wk48_clock := 0.0         # WK-48: s, advanced in _process by delta / time_scale (= real time live; game time under Movie Maker, so
                               # a WK-93 recording hears the live cadence, not a 4x denser one)
func _wk48_ms() -> int:   # WK-48
	return int(_wk48_clock * 1000.0)
func _wk48_note_cue(player, _paid, _amount, _contact, _normal) -> void:   # WK-48
	if player != null and is_instance_valid(player):
		_wk48_cue_last[(player as Object).get_instance_id()] = _wk48_ms()
func _wk48_note_cue_tick(player, _amount) -> void:   # WK-48
	if player != null and is_instance_valid(player):
		_wk48_cue_last[(player as Object).get_instance_id()] = _wk48_ms()
## WK-48: Player coughed (thrusting below the super minimum, or holding boost dry). One quiet "jet_sputter" through four gates, in order:
## the goat's own ding / tok in the last wk48_sfx_cue_holdoff_s (the cue owns the moment), a per-goat gap (human / CPU), a shared CPU gap
## (bots never chatter as a chorus), and wk48_sfx_max_voices ringing coughs (dropped, never stolen). FILLER tier: it can only take a
## free voice or another filler's, so it never cuts a ding, tok, KO or any cue.
func _on_jet_sputtered(player, dry) -> void:   # WK-48
	wk48_coughs_seen += 1
	if not Tuning.wk48_sfx_on or player == null or not is_instance_valid(player):
		wk48_skips["off"] = int(wk48_skips["off"]) + 1
		return
	var human: bool = (player as Node).is_in_group("human")
	var id: int = (player as Object).get_instance_id()
	var now: int = _wk48_ms()
	var hold_ms: int = int(Tuning.wk48_sfx_cue_holdoff_s * 1000.0)
	if now - int(_wk48_cue_last.get(id, -100000)) < hold_ms:
		wk48_skips["holdoff"] = int(wk48_skips["holdoff"]) + 1
		return
	var gap_s: float = Tuning.wk48_sfx_gap_s if human else Tuning.wk48_sfx_cpu_gap_s
	if now - int(_wk48_last.get(id, -100000)) < int(gap_s * 1000.0):
		wk48_skips["gap"] = int(wk48_skips["gap"]) + 1
		return
	if not human and now - _wk48_cpu_last < int(Tuning.wk48_sfx_cpu_shared_gap_s * 1000.0):
		wk48_skips["cpu_shared"] = int(wk48_skips["cpu_shared"]) + 1
		return
	if voices_named("jet_sputter") >= Tuning.wk48_sfx_max_voices:
		wk48_skips["voices"] = int(wk48_skips["voices"]) + 1
		return
	var db: float = Tuning.wk48_sfx_db if human else Tuning.wk48_sfx_cpu_db
	play_sfx("jet_sputter", {"volume_db": db, "pitch": Tuning.wk48_sfx_dry_pitch if bool(dry) else 1.0, "pitch_var": 0.05,
		"tier": TIER_FILLER, "tag": "wk48"})
	_wk48_last[id] = now
	if not human:
		_wk48_cpu_last = now
	wk48_coughs_heard += 1
	wk48_log.append({"ms": now, "player": str((player as Node).name), "dry": bool(dry), "db": db, "cpu": not human})
	if wk48_log.size() > 32:
		wk48_log.pop_front()

# --------------------------------------------------------------------- WK-232b refused super press

var wk232b_seen := 0           # WK-232b QA: every EventBus.super_refused received
var wk232b_heard := 0          # WK-232b QA: cues that played
var wk232b_skips := {"off": 0, "cpu_shared": 0, "voices": 0}   # WK-232b QA: why the rest stayed silent
var wk232b_near_tok := 0       # WK-232b QA: a cue and a wall tok of the same goat within 0.3 s of each other (both play)
var wk232b_log: Array = []     # WK-232b QA: last 32 heard {ms, player, air, db, cpu}
var _wk232b_cpu_last := -100000   # WK-232b: _wk48_ms of the last heard CPU cue (any CPU)
var _wk232b_last := {}         # WK-232b: player instance id -> _wk48_ms of its last heard cue (near_tok)
var _wk232b_tok_last := {}     # WK-232b: player instance id -> _wk48_ms of its last wall tok (near_tok)
const WK232B_NEAR_TOK_MS := 300   # WK-232b QA window (spec: "a tok from the same goat within 0.3 s")
## WK-232b: Player resolved a refused super press (already per-goat gapped). One "super_refused" cough through three gates: the sound
## switch, a shared CPU gap (bots never chorus), and wk232b_sfx_max_voices ringing cues (dropped, never stolen). SFX bus, never the
## Stingers. Then the goat's own WK-48 sputter holds off for wk48_sfx_cue_holdoff_s, so the cough stands alone in a short hush. No hold-off
## against the tok: the cue answers the player's own button.
func _on_super_refused(player, airborne) -> void:   # WK-232b
	wk232b_seen += 1
	if not Tuning.wk232b_sfx_on or player == null or not is_instance_valid(player):
		wk232b_skips["off"] = int(wk232b_skips["off"]) + 1
		return
	var human: bool = (player as Node).is_in_group("human")
	var id: int = (player as Object).get_instance_id()
	var now: int = _wk48_ms()
	if not human and now - _wk232b_cpu_last < int(Tuning.wk232b_sfx_cpu_shared_gap_s * 1000.0):
		wk232b_skips["cpu_shared"] = int(wk232b_skips["cpu_shared"]) + 1
		return
	if voices_named("super_refused") >= Tuning.wk232b_sfx_max_voices:
		wk232b_skips["voices"] = int(wk232b_skips["voices"]) + 1
		return
	var db: float = Tuning.wk232b_sfx_db if human else Tuning.wk232b_sfx_cpu_db
	play_sfx("super_refused", {"volume_db": db, "pitch": Tuning.wk232b_sfx_pitch, "pitch_var": Tuning.wk232b_sfx_pitch_var,
		"from": Tuning.wk232b_sfx_from_s, "tag": "wk232b"})
	_wk48_cue_last[id] = now   # WK-232b: reuse the WK-48 hold-off - no sputter cough from this goat for wk48_sfx_cue_holdoff_s
	_wk232b_last[id] = now
	if not human:
		_wk232b_cpu_last = now
	if now - int(_wk232b_tok_last.get(id, -100000)) <= WK232B_NEAR_TOK_MS:
		wk232b_near_tok += 1
	wk232b_heard += 1
	wk232b_log.append({"ms": now, "player": str((player as Node).name), "air": bool(airborne), "db": db, "cpu": not human})
	if wk232b_log.size() > 32:
		wk232b_log.pop_front()

## WK-232b QA: remember each goat's blocked-wall tok (near_tok: a tok within 0.3 s AFTER that goat's cue also counts).
func _wk232b_note_tok(player, paid, _amount, _contact, _normal) -> void:   # WK-232b
	if bool(paid) or player == null or not is_instance_valid(player):
		return
	var id: int = (player as Object).get_instance_id()
	var now: int = _wk48_ms()
	_wk232b_tok_last[id] = now
	if now - int(_wk232b_last.get(id, -100000)) <= WK232B_NEAR_TOK_MS:
		wk232b_near_tok += 1

func _sports_active() -> bool:
	return not get_tree().get_nodes_in_group("sports_ball").is_empty()

## True when the victim is outside the running match's court bounds (fell through a hole / knocked out).
func _out_of_court(victim) -> bool:
	if victim == null or not is_instance_valid(victim) or not (victim is Node2D):
		return true
	var scene := get_tree().current_scene
	if scene == null or not ("bounds" in scene):
		return true
	var b: Rect2 = scene.bounds
	return not b.has_point((victim as Node2D).global_position)

# --------------------------------------------------------------------- thrust loop (read-only poll)

## WK-163: duck the SFX bed (bounces, thrust, aim, smashes) under a KO via the SFX bus "KODuck" Amplify effect. Not the bus
## volume: Settings owns that (slider). A KO during a duck restarts the hold from the current level (no snap to 0 dB).
func _start_ko_duck() -> void:
	if _duck_fx == null:
		return
	ko_ducks += 1
	_duck_db = KO_DUCK_DB  # WK-109 (the duck shape is now per trigger)
	_duck_hold = KO_DUCK_HOLD  # WK-109
	var cur: float = _duck_fx.volume_db
	# re-enter the attack ramp at the point matching the current level so a re-trigger never jumps up
	_duck_t = KO_DUCK_ATTACK * clampf(cur / KO_DUCK_DB, 0.0, 1.0)

## WK-109 (spec §3.3): a short, shallow SFX-bed duck under the power-shot cue (Tuning.wk109_power_duck_db for wk109_power_duck_s,
## same attack / release as the KO duck). Never shortens or shallows a deeper duck that is still running (a KO's).  # WK-109
func _start_power_duck() -> void:  # WK-109
	if _duck_fx == null:  # WK-109
		return  # WK-109
	var depth: float = minf(Tuning.wk109_power_duck_db, -0.01)  # WK-109
	if _duck_t >= 0.0 and _duck_db < depth:  # WK-109: a deeper (KO) duck owns the bed
		return  # WK-109
	power_ducks += 1  # WK-109
	_duck_db = depth  # WK-109
	_duck_hold = Tuning.wk109_power_duck_s  # WK-109
	_duck_t = KO_DUCK_ATTACK * clampf(_duck_fx.volume_db / depth, 0.0, 1.0)  # WK-109

func _tick_ko_duck(delta: float) -> void:
	if _duck_fx == null or _duck_t < 0.0:
		return
	# real time: hit-stop / KO slow-mo scale delta (Juice sets Engine.time_scale), the duck must not stretch with it
	_duck_t += delta / maxf(Engine.time_scale, 0.05)
	var d: float
	if _duck_t < KO_DUCK_ATTACK:  # WK-109: _duck_db / _duck_hold (= the KO constants unless a power duck runs)
		d = _duck_db * _duck_t / KO_DUCK_ATTACK  # WK-109
	elif _duck_t < KO_DUCK_ATTACK + _duck_hold:  # WK-109
		d = _duck_db  # WK-109
	elif _duck_t < KO_DUCK_ATTACK + _duck_hold + KO_DUCK_RELEASE:  # WK-109
		d = _duck_db * (1.0 - (_duck_t - KO_DUCK_ATTACK - _duck_hold) / KO_DUCK_RELEASE)  # WK-109
	else:
		d = 0.0
		_duck_t = -1.0
	_duck_fx.volume_db = d

func _process(delta: float) -> void:
	_tick_ko_duck(delta)   # WK-163
	_tick_hush(delta)   # WK-169c
	_tick_aim_voices(delta)   # WK-26
	_tick_pressure_loops(delta)   # WK-116
	_wk48_clock += delta / maxf(Engine.time_scale, 0.05)   # WK-48
	var want := _any_boosting()
	thrust_active = want
	var target := THRUST_ON_DB if want else THRUST_OFF_DB
	_thrust_db = move_toward(_thrust_db, target, THRUST_FADE * 60.0 * delta)
	if _thrust != null:
		_thrust.volume_db = _thrust_db

func _any_boosting() -> bool:
	var scene := get_tree().current_scene
	if scene == null or not ("players" in scene):
		return false
	for p in scene.players:
		# WK-79b: a frozen goat (intro pop-in, countdown, STAGE_END, KO freeze) keeps _boosting_now latched while it holds
		# boost - the drone ran through every goal celebration + countdown after stage 1 (audit §2). Frozen = silent.
		if is_instance_valid(p) and p.has_method("is_boosting") and p.has_method("is_dead") \
				and not p.is_dead() and not bool(p.get("frozen")) and p.is_boosting():
			return true
	return false

# --------------------------------------------------------------------- WK-169c SHOWDOWN hush + stings

## The hush is a FILTER, not a new layer (spec §2.2: no drum stem exists and a pulse would read as a clock): a Music-bus duck
## (Tuning.showdown_music_duck_db) plus a low-pass stepping 20 kHz -> showdown_music_lpf_hz[step-1] ("behind glass"), so the SFX bed
## sits on top. Both effects are ADDED to the Music bus on the first showdown_entered and BYPASSED again once released, so with the
## showdown OFF (or before the first showdown) the Music bus is exactly the default_bus_layout.tres one. Real time (KO slow-mo
## must not stretch the release).
const HUSH_OPEN_HZ := 20000.0
var wk169c_cues: Array = []        # QA: [ms, cue] for every showdown cue played (last 64)
var _hush_lpf: AudioEffectLowPassFilter = null
var _hush_amp: AudioEffectAmplify = null
var _hush_on := false              # effects enabled (a showdown is running or releasing)
var _hush_db0 := 0.0               # segment start / goal / duration / elapsed (dB linear, cutoff in log2)
var _hush_db1 := 0.0
var _hush_hz0 := HUSH_OPEN_HZ
var _hush_hz1 := HUSH_OPEN_HZ
var _hush_dur := 0.0
var _hush_t := 0.0
var _hush_releasing := false

func _wk169c_log(cue: String) -> void:
	wk169c_cues.append([Time.get_ticks_msec(), cue])
	if wk169c_cues.size() > 64:
		wk169c_cues.pop_front()

## Find or add (once) the two Music-bus effects; returns false when there is no Music bus.
func _hush_fx() -> bool:
	if _hush_lpf != null and _hush_amp != null:
		return true
	var mi := AudioServer.get_bus_index("Music")
	if mi < 0:
		return false
	_hush_lpf = AudioEffectLowPassFilter.new()
	_hush_lpf.resource_name = "ShowdownLPF"
	_hush_lpf.cutoff_hz = HUSH_OPEN_HZ
	_hush_amp = AudioEffectAmplify.new()
	_hush_amp.resource_name = "ShowdownDuck"
	_hush_amp.volume_db = 0.0
	AudioServer.add_bus_effect(mi, _hush_lpf)
	AudioServer.add_bus_effect(mi, _hush_amp)
	_hush_enable(false)
	return true

func _hush_enable(on: bool) -> void:
	_hush_on = on
	var mi := AudioServer.get_bus_index("Music")
	if mi < 0:
		return
	for i in range(AudioServer.get_bus_effect_count(mi)):
		var fx := AudioServer.get_bus_effect(mi, i)
		if fx == _hush_lpf or fx == _hush_amp:
			AudioServer.set_bus_effect_enabled(mi, i, on)

func _hush_to(db: float, hz: float, dur: float) -> void:
	if not _hush_fx():
		return
	if not _hush_on:
		_hush_lpf.cutoff_hz = HUSH_OPEN_HZ
		_hush_amp.volume_db = 0.0
		_hush_enable(true)
	_hush_db0 = _hush_amp.volume_db
	_hush_hz0 = _hush_lpf.cutoff_hz
	_hush_db1 = db
	_hush_hz1 = clampf(hz, 600.0, HUSH_OPEN_HZ)   # never below 600 Hz (bass-only mud reads as a bug)
	_hush_dur = maxf(dur, 0.0)
	_hush_t = 0.0
	if _hush_dur <= 0.0:
		_hush_apply(1.0)

func _hush_apply(u: float) -> void:
	var k: float = clampf(u, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)   # smoothstep
	_hush_amp.volume_db = lerpf(_hush_db0, _hush_db1, k)
	_hush_lpf.cutoff_hz = pow(2.0, lerpf(log(_hush_hz0) / log(2.0), log(_hush_hz1) / log(2.0), k))
	if u >= 1.0 and _hush_releasing:
		_hush_releasing = false
		_hush_enable(false)   # released: bypassed (OFF parity)

func _tick_hush(delta: float) -> void:
	if not _hush_on or _hush_lpf == null:
		return
	if _hush_t >= _hush_dur and not _hush_releasing:
		return
	_hush_t += delta / maxf(Engine.time_scale, 0.05)
	_hush_apply(_hush_t / maxf(_hush_dur, 0.0001))

func _hush_hz_for(step: int) -> float:
	var arr: Array = Tuning.showdown_music_lpf_hz
	if arr.is_empty():
		return HUSH_OPEN_HZ
	return float(arr[clampi(step - 1, 0, arr.size() - 1)])

func _on_showdown_entered(_fighters) -> void:
	_hush_releasing = false
	_hush_to(Tuning.showdown_music_duck_db, _hush_hz_for(1), Tuning.showdown_music_ease_in)
	# ka-CHUNK (the WK-116 pressure-nets pair, one mouth): "the arena escalates, nothing ends"
	var db: float = Tuning.showdown_sting_db
	play_sfx("pressure_ka", {"volume_db": db - 3.0, "pitch": 1.5, "pitch_var": 0.03, "bus": _stinger_bus, "tag": "wk169c"})
	get_tree().create_timer(PRESSURE_CHUNK_DELAY).timeout.connect(func() -> void:
		play_sfx("pressure_chunk", {"volume_db": db, "pitch": 0.78, "pitch_var": 0.02, "bus": _stinger_bus, "tag": "wk169c"}))
	_wk169c_log("entry")

func _on_showdown_step(step) -> void:
	var st: int = int(step)
	if st <= 1:
		return   # step 1 = the entry (handled above)
	_hush_releasing = false
	_hush_to(Tuning.showdown_music_duck_db, _hush_hz_for(st), Tuning.showdown_music_step_glide)
	# a single CHUNK, 3 dB under the entry pair; a touch lower each step so no two steps repeat (nothing to count)
	play_sfx("pressure_chunk", {"volume_db": Tuning.showdown_step_sting_db, "pitch": 0.78 - 0.05 * float(st - 1),
		"pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk169c"})
	_wk169c_log("step%d" % st)

func _on_showdown_exited(reason) -> void:
	var eased: bool = str(reason) == "stage_end"   # "sd" (sudden death) / "abort" (match freed mid-showdown): at once
	_hush_releasing = true
	_hush_to(0.0, HUSH_OPEN_HZ, Tuning.showdown_music_ease_out if eased else 0.0)
	_wk169c_log("exit_" + str(reason))

func _on_golden_telegraph(_pos) -> void:
	play_sfx("golden_bell", {"volume_db": Tuning.showdown_bell_db, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk169c"})
	_wk169c_log("bell")

func _on_golden_collected(_player) -> void:
	play_sfx("golden_collect", {"volume_db": Tuning.showdown_collect_db, "pitch_var": 0.0, "bus": _stinger_bus, "tag": "wk169c"})
	_wk169c_log("collect")

func _on_golden_tank_ended(player) -> void:
	if player == null or not is_instance_valid(player) or not player.has_method("is_dead") or player.is_dead():
		return   # a death has its own KO cues; the deflate is for a tank that ran out
	play_sfx("golden_pfff", {"volume_db": Tuning.showdown_pfff_db, "pitch_var": 0.03, "tag": "wk169c"})
	_wk169c_log("pfff")

## WK-169c §2.8 (c): the held Unlimited Boost refused during a golden tank -> the WK-20e dry click (same per-goat gap).
func _on_powerup_denied(player, _id) -> void:
	if player == null or not is_instance_valid(player):
		return
	var id: int = player.get_instance_id()
	var now: int = Time.get_ticks_msec()
	if now - int(_lock_click_last.get(id, -100000)) < int(Tuning.super_lock_click_gap * 1000.0):
		return
	_lock_click_last[id] = now
	play_sfx("super_locked", {"volume_db": Tuning.super_lock_click_db, "pitch": Tuning.super_lock_click_pitch,
		"pitch_var": 0.04, "tag": "super_locked:%d" % id})
	_wk169c_log("deny")

## QA (gbplay eval): the Music-bus hush right now.
func wk169c_hush_state() -> Dictionary:
	return {"on": _hush_on, "db": snappedf(_hush_amp.volume_db, 0.01) if _hush_amp != null else 0.0,
		"hz": snappedf(_hush_lpf.cutoff_hz, 1.0) if _hush_lpf != null else HUSH_OPEN_HZ, "releasing": _hush_releasing,
		"music_effects": AudioServer.get_bus_effect_count(AudioServer.get_bus_index("Music"))}
