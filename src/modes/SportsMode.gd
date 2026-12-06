class_name SportsMode
extends GameMode
## SPORTS (docs/specs/v5_sports_mode.md) — the fourth GameMode. Two teams knock a big bouncy BALL into
## the enemy GOAL; first team to N goals wins. It is the movement game with the KILL replaced by the
## GOAL: fly/bounce/smash to move the BALL, not to kill. Players NEVER die (lives forced high -> instant
## respawn, the TRIALS/GAUNTLET pattern; no elimination, no sudden death). A goal = a runner STAGE
## (reuse STAGE_END -> kickoff, exactly as GAUNTLET maps a wave and TRIALS a course).
##
## Fills the SAME seam methods as BRAWL/TRIALS/GAUNTLET. The ONLY new runner capability is the additive
## on_stage_ready() hook (spec §4.1), which (re)spawns the Ball at centre + snaps teams to their ends
## each kickoff. No fenced Tuning constant is read or written (the field-gravity READ the Ball does is
## the same read StormBall/Player already do). All ball physics/drive constants are mode-owned on Ball.gd.

const HUD_SCENE := preload("res://scenes/ui/SportsHUD.tscn")
const BALL_SCRIPT := preload("res://src/entities/Ball.gd")
const DEFAULT_ARENA := "res://levels/sports_court.json"
# The court-set library (v8_sports_courts.md §4). Mirrors circuits.json: SportsMode reads it to
# resolve a court SELECTION (a court id, a rotate-set ref, or a direct path) into the arena path,
# preserving the CD #7 fallback (any unresolved/locked/missing -> DEFAULT_ARENA, never a crash).
const COURT_SET_PATH := "res://levels/sports_courts.json"

# team presentation (matches GoalZone.TEAM_COLORS)
const TEAM_NAMES := ["RED", "BLUE"]
const TEAM_COLORS := [Color("#ff4b6a"), Color("#3fa9ff")]
# team colorway skins (spec §4: warm = team 0, cool = team 1) so teammates read as one side.
# WK-27: this is ALSO the Herd Lobby's sports roster — RED = POGO (pink) / BILLY (orange), BLUE = BUTCH
# (blue) / ZIGGY (green); VEX / PUFF are not offered in Sports. Picking the goat picks the team.
# BLUE was BUTCH / VEX until the WK-27 rendered check: VEX's sprite is magenta (~hue 300) and read as POGO's
# pink at couch distance, so a BLUE VEX looked like a RED player. Green keeps every cross-team pair >= 90deg
# apart in hue (DECISIONS 2026-11-14 "Sports team colourways").
const TEAM_SKINS := [["pink", "orange"], ["blue", "green"]]

# --- mode-owned state (spec §4) ---
var _team_scores: Array = [0, 0]
var _teams: Array = []                 # index -> team (0/1), built in spawn_plan (plan[i] -> player i)
var _goal_cap: int = 6                  # fallback; the live cap is set in configure() from Tuning.sports_goal_target
var _arena_path: String = DEFAULT_ARENA
var _last_scoring_team: int = -1
var _last_scored_stage: int = -1       # idempotency guard: increment at most once per stage

var _ball: Ball = null                 # the live stage ball (freed + re-created each kickoff)
var _court_set_cache: Dictionary = {}  # parsed sports_courts.json (lazy; {by_id, default_path, rotate})

# --- WK-104 (SP-05) fair kickoff formation, read from the court JSON's optional top-level "kickoff" block:
#   "kickoff": { "ball": {"x","y"}, "slots_1v1": [{"x","y"}], "slots_2v2": [{"x","y"}, {"x","y"}] }
# Slots are TEAM 0's (LEFT) spots; team 1 is mirrored about ball.x, so the two teams are symmetric by
# construction. Every slot is authored at the SAME distance from the ball (checked at load), so no seat —
# human or CPU — starts closer. Within a team, seats rotate through the slots by stage parity. Courts with no
# block keep the legacy spawn placement + centre ball (still ghosted until GO, SP-02). Soccer only. ---
var _kickoff: Dictionary = {}          # {ball: Vector2, slots: {1: [Vector2], 2: [Vector2, Vector2]}} or {}
var _camera_frame: Variant = null      # WK-251: the court JSON's optional "camera_frame" Rect2 (world px), null = frame the bounds

# --- WK-106 (SP-03) goal credit: built once per goal in stage_end_banner, read by the HUD/banner. ---
var _last_goal: Dictionary = {}        # {team, scorer_idx, own_goal, assist_idx, scorer_name, assist_name, count}
var _goal_count: int = 0               # goals this match (HUD flash/pop keys off goal_scored, this is QA)

# --- WK-111 (SP-09) match stats for the sports end screen (SportsVictory). Per player index:
#   {goals, assists, own_goals, saves, touches, power}. Fed by Ball.touched (touches / power hits / saves) and the
#   WK-106 credit in stage_end_banner (goals / assists / own goals). Reset per match in configure(). ---
# SAVE (soccer only): a defender's touch on a ball that was a real shot at their own goal (moving at it >= the
# keeper's shot speed, inside the cone, arriving within STAT_SAVE_TIME) that the touch turned away. A save is taken
# back if that team concedes within STAT_SAVE_REVOKE s of ball time (it went in anyway). Mode-owned stat
# classification, like the bot geometry above — not player feel.
const STAT_SAVE_SPEED := 550.0         # = BOT_KEEPER_SHOT_SPEED: px/s toward the goal that makes it a shot
const STAT_SAVE_TIME := 1.6            # = BOT_KEEPER_SHOT_TIME: would reach the goal within this many seconds
const STAT_SAVE_CONE_DEG := 28.0       # the shot's heading is within this of the line to the goal centre
const STAT_SAVE_KEEP := 0.4            # after the touch the ball keeps < this fraction of its goalward speed...
const STAT_SAVE_REVOKE := 1.0          # ...and the team does not concede within this many s (ball clock)
# MVP = the best rating on the WINNING team (Rocket League convention). Points per stat:
const MVP_POINTS := {"goals": 100, "assists": 50, "saves": 50, "power": 10, "touches": 2, "own_goals": -30}
# Match-end framing of the winning team (end-of-match presentation only, not the in-play court camera).
const END_FRAME_PAD := Vector2(560.0, 420.0)   # world px of room around the winners' bounding box (each side x2)
const END_FRAME_MAX_ZOOM := 0.92               # never tighter than the arena zoom ceiling (SP-09: zoom <= 0.92)
var _pstats: Dictionary = {}           # player index -> stat dict (see _ps)
var _stage_touches: int = 0            # live touches this stage (rally length)
var _longest_rally: Dictionary = {}    # {secs, touches} of the longest goal-ending rally, {} before the first goal
var _last_save: Dictionary = {}        # {idx, t} of this stage's latest save (revoked on a quick concede)
# WK-192 (CD6-08): the end card must add up. Ball.touch_log keeps only the last TOUCH_LOG_MAX (12) touches, and a goat
# hugging the ball books one every BALL_TOUCH_CD (0.12 s), so a defender juggling for ~1.5 s pushed the scoring team's
# last touch off the log and the point went to nobody (CD6 point 5: scorer -1 although both teams had touched). Each
# team's latest toucher this stage is now kept here (no cap) and backs the credit. Points still credited to no player
# of the scoring team (soccer own goals; a rally the scoring team never touched) are counted per team and shown as an
# explicit OPPONENT ERRORS row on the card, so each team's POINTS / GOALS column always sums to its score.
var _team_last_touch: Array = [-1, -1] # WK-192: player index of each team's latest live touch this stage (-1 none)
var _uncredited: Array = [0, 0]        # WK-192: per team, points awarded that no player of that team was credited with
const UNCREDITED_LABEL := "OPPONENT ERRORS"   # WK-192: the end card's row for _uncredited (both sports)

# --- WK-131 KICKOFF GATES (docs/specs/wk131_kickoff_rule_2026-11-15.md §8). Tuning.sports_kickoff_rule: 0 = legacy (no gate
# node is ever made: byte-identical kickoff), 1 = GATES (open at Tuning.sports_gate_open_s of live ball), 2 = LIVE BALL (open
# when both teams have touched, or at Tuning.sports_live_fallback_s). Soccer courts only (Dropshot's serve is PROTECT). ---
const KICKOFF_GATE_SCENE := preload("res://scenes/entities/KickoffGate.tscn")   # WK-131
const GATE_RULE_ROW := "GOALS OPEN %s SECONDS AFTER KICK OFF"   # WK-131 H6: the stage-1 gold rule row until the first open
const GATE_OPEN_STICKER := "GOALS OPEN!"                        # WK-131: stage-1 open sticker (rides the same gold row)
const GATE_STICKER_S := 0.7                                     # WK-131: s the sticker holds before the row's normal copy
var _gates: Array = []                 # WK-131: this stage's KickoffGate nodes (freed with the level)
var _gate_rule: int = 0                # WK-131: the rule latched at stage start (arms switch only between stages)
var _ko_first_touch_t: float = -1.0    # WK-131 H3: ball clock of this stage's first live touch
var _ko_teams_touched: Array = [false, false]   # WK-131 H3
var _ko_gate_hits: int = 0             # WK-131: closed-gate contacts this stage (>= fx speed)
var _ko_gate_speeds: Array = []        # WK-131
var _ko_open_t: float = -1.0           # WK-131: ball clock of the open (-1 while closed / no gates)
var _ko_armed_t: float = -1.0          # WK-131: rule 2: ball clock when both teams had touched
var _ko_spit: bool = false             # WK-131
var _ko_runner = null                  # WK-131: the runner (stage-1 rule-row swap at the open)
var _gate_b2: bool = false             # WK-201b: B2 whistle-then-first-touch latched at stage start (rule 1 + Tuning.sports_gate_open_mode 1)
var _ko_unlock_s: float = INF          # WK-201b: ball clock of the whistle (the bars unlock; a touch from here lifts them)
var _ko_lift_cause: String = ""        # WK-201b QA: "touch" | "fallback" ("" before the lift / not B2); WK-201c adds "safety"
var _gate_hit: bool = false            # WK-201c: HIT TO OPEN latched at stage start (rule 1 + Tuning.sports_gate_open_mode 2 or 3)
var _gate_htf: bool = false            # WK-201c: mode 3 (HTF): the far-ball lift may fire from T + sports_gate_touch_fallback_s
var _ko_whistle_t: float = -1.0        # WK-201c: ball clock of the whistle TICK (the first tick >= T; = A0's open tick)
var _ko_lift_idx: int = -1             # WK-201c QA: player index of the lifting touch (-1 = not a touch lift / none yet)
var _wk135_fuel_t: Dictionary = {}     # WK-135 S1: player instance id -> ball clock of its last PAYING touch (per stage)

# --- WK-116 PRESSURE NETS (docs/specs/wk116_long_rally_2026-11-15.md). Tuning.sports_pressure_rule: 0 = OFF (no node is ever made:
# byte-identical), 1 = long rallies widen both goal mouths at t1 / t2 of live ball. Soccer courts only (Dropshot / Trials / Brawl
# never read it). One PressureNets node per stage on the level root: the next kickoff's reload frees it with the moved posts, so
# every kickoff starts with base mouths and no phase timing changes. ---
const PRESSURE_SCRIPT := preload("res://src/systems/PressureNets.gd")   # WK-116
var _pressure: Node = null             # WK-116: this stage's PressureNets (null when the rule is off / not soccer)
var _pressure_override: float = -1.0   # WK-116: court JSON "pressure_max_grow_px" (-1 = Tuning fractions only)
var _pressure_rules_on: bool = true    # WK-116: the lobby RULES row "PRESSURE NETS" (MatchConfig.pressure_nets; a null config = ON)

# --- WK-249 THE KICK (docs/specs/wk249_kickoff_variety_2026-12-06.md §2 Rule A / §6). Tuning.wk249_kick_rule: 0 = legacy kickoff  # WK-249
# exactly (no KICK path runs; only the QA row below is filled), 1 = the conceding team's striker starts forward on a LEVEL / HIGH /  # WK-249
# LOW spot and the ball pops softly at GO. Soccer only. Stage 1 and the cap-1 decider stay the mirrored SHOWDOWN. Never gates scoring.  # WK-249
var _wk249_bag: Array = []             # WK-249: formation indices left in this match's shuffle bag
var _wk249_last: int = -1              # WK-249: the last formation drawn (a refill's first draw may not repeat it)
var _wk249_receives: Array = [0, 0]    # WK-249: KICKs each team has received this match (2v2 striker rotation)
var _wk249_stage: Dictionary = {}      # WK-249 QA: this stage's kickoff row (filled ON and OFF; never read by decisions except "kick")
var _wk249_log: Array = []             # WK-249 QA: every stage row this match (the same dicts; wk249_state())
var _wk249_q: PhysicsShapeQueryParameters2D = null   # WK-249: cached validator probe (radius set per query)
var _wk249_prev_log: Array = []        # WK-249 QA: the previous match's rows (archived by configure; wk249_state()["prev_log"])
var _wk249_kick_geo: Dictionary = {}   # WK-249 fix pass: the CPU kick taker's per-stage court read (goal rects, platform rects, bounds)

# --- SPORT VARIANT (owner 2026-07-18 item 5, DROPSHOT) ---
# The court JSON declares its sport via a top-level "sport" field ("soccer" default | "dropshot").
# DROPSHOT = volleyball-like: floaty beach ball (Ball.configure_dropshot), a solid centre NET wall
# (authored as a bumper platform in the court JSON), a ball-only destructible DROP_TILE floor, and
# hidden under-floor goal_zone strips — the ball breaking through YOUR half's floor = the OTHER
# team's point (standard volleyball concede). Everything else (teams, kickoff-per-stage, goal cap,
# HUD chip, camera court-fit) is the same SportsMode machinery — no PartyMatch fork.
var _sport: String = "soccer"

# --- bot-objective geometry (mode-owned, NOT fenced player-feel Tuning — this is WHERE to go, the
# bot's existing movement/boost carries it there). To hit the ball toward the ENEMY goal a bot must
# contact it from the side AWAY from that goal, so it flies to a point behind the ball; once basically
# on the ball it aims THROUGH it toward the goal (a boosting/super/hitstun contact = a power shot). ---
const BOT_APPROACH_OFFSET := 150.0     # how far BEHIND the ball (away from enemy goal) the strike point sits
const BOT_ON_BALL_DIST := 240.0        # within this of the ball -> stop lining up, drive THROUGH it goalward
const BOT_DRIVE_THROUGH := 220.0       # how far PAST the ball (toward goal) to aim when driving through

# --- team-play geometry (bot ball-crowding fix 2026-07-19): ONLY the teammate nearest the ball chases
# it; the rest hold a goal-side COVER position so a team never stacks two bodies on one ball (which read
# as one blob fighting itself). Also mode-owned WHERE-to-go, not fenced feel. ---
const SUPPORT_HOLD_FRAC := 0.42        # supporter sits this fraction from OWN goal toward the ball (goal-side cover)
const SUPPORT_SPREAD := 240.0          # lateral offset per extra supporter so multiple supporters don't stack
const SUPPORT_COURT_MARGIN := 170.0    # keep the cover point this far inside the court walls

# --- WK-108 (WK-98 SP-06) bot roles. Mode-owned WHERE-to-go geometry like the blocks above (not player feel). ---
# (a) ROUTE AROUND THE BALL: a chaser on the WRONG side of the ball (between it and the enemy goal) used to fly
#     straight at the strike point behind the ball -- through the ball, shoving it toward its own goal (CPU own
#     goals). If that straight line passes within BOT_AVOID_CLEAR_MULT x (ball + body radius) of the ball, it
#     flies a waypoint beside the ball first (over the top unless the ceiling is close), and only commits to the
#     strike point once the line is clear.
const BOT_AVOID_CLEAR_MULT := 1.6      # clearance = this x (ball radius + body radius) (SP-06 proposal)
const BOT_BODY_RADIUS := 44.0          # Player.BODY_RADIUS at size 1.0 (the standard goat)
const BOT_AVOID_ORBIT_MULT := 1.8      # orbit radius = clearance x this (wide: a bot re-plans only every reaction tick)
const BOT_AVOID_STEP_DEG := 55.0       # each orbit waypoint is this far round from my current bearing
const BOT_BALL_LEAD := 0.3             # s: the line-up also keeps clear of the ball's position this far ahead (a bot
                                       # re-plans only every reaction tick, and a cleared ball covers ~300 px in that)
# TRACK BACK: a wrong-side chaser whose ball is heading for its own goal does not chase it from behind (that is how
# almost every CPU own goal happened: 20 of 24 in a THE BOX A/B were wrong-side chasers flying at their own goal).
# It races goal-side ABOVE the ball's line instead, then clears from in front of the goal.
const BOT_TRACKBACK_SPEED := 300.0     # ball speed toward my goal (px/s) that triggers the track-back
const BOT_TRACKBACK_FRAC := 0.35       # target: this fraction from my goal mouth toward the ball...
const BOT_TRACKBACK_UP := 240.0        # ...raised this far above the ball's line
const BOT_CEILING_CLEAR := 170.0       # never route / hold a target closer than this under the court ceiling
# (b) KEEPER: a supporter (rank >= 1) keeps goal while the ball is in its own third or a shot is coming at its
#     goal, holding the goal-mouth centre (inside the court) and challenging only inside BOT_KEEPER_CHALLENGE.
const BOT_KEEPER_THIRD := 0.34         # "own third" = ball within this fraction of the goal-to-goal axis
const BOT_KEEPER_CHALLENGE := 400.0    # keeper leaves the mouth to clear a ball this close to it
const BOT_KEEPER_SHOT_SPEED := 550.0   # ball speed TOWARD my goal (px/s) that counts as an incoming shot...
const BOT_KEEPER_SHOT_TIME := 1.6      # ...if it would reach the goal line within this many seconds
const BOT_KICKOFF_KEEP_S := 3.0        # for this long after GO the supporter drops into goal (one chases the
                                       # kickoff, one keeps: WK-104 measured 22-26 % of goals inside 4 s of GO)
# WK-131 (H5): with KICKOFF GATES (rule 1) the goal can't be scored before the open, so the supporter keeps goal over
# [open - BOT_GATE_RETURN_LEAD_S, open + BOT_GATE_KEEP_AFTER_S] instead (the cover point ~466 px from the mouth takes ~0.6 s
# at 800 px/s, plus a ~0.2 s re-plan). Mode-owned bot timing, not player feel (spec §7).
const BOT_GATE_RETURN_LEAD_S := 0.8    # WK-131
const BOT_GATE_KEEP_AFTER_S := 1.0     # WK-131
# (c) CROSS (L4+ only): with the ball in the attacking half, an L4+ supporter makes a run to the far post; the
#     chaser, lined up behind the ball, crosses to it (aims through the ball at the teammate) when the teammate
#     is nearer the enemy goal, roughly goalward of the ball, and no opponent is within BOT_CROSS_MARK_DIST of it.
const BOT_CROSS_MIN_LEVEL := 4
const BOT_CROSS_RUN_FRAC := 0.5        # attacking half: ball past this fraction of the axis
const BOT_CROSS_POST_BACK := 420.0     # far-post run point: this far in front of the enemy goal mouth...
const BOT_CROSS_POST_UP := 260.0       # ...and this far above it (goal mouths sit above the floor)
const BOT_CROSS_MARK_DIST := 320.0     # a teammate with an opponent this close is "marked" (no cross)
const BOT_CROSS_GOALWARD := 0.2        # cross only if (ball->teammate) . (ball->goal) >= this (never back-pass)
# A/B regression switch (default ON): OFF = the pre-WK-108 sports bots (straight-line strike point, cover point
# only, no cross). gbplay eval: SportsMode.wk108_bots = false
static var wk108_bots := true
# The "mode-aware danger" half (InputBot drops its out-of-arena look-ahead in courts, adds a ceiling guard, and
# targets are clamped under the ceiling). DEFAULT OFF BY MEASUREMENT (WK-108, 32 soccer runs x 240 s each way):
# it did not lower stuck/min (43.2 on vs 42.5 off; 36.7 pre-WK-108) and raised underside bounces 57 -> 71/min
# (boosted 18 -> 33). Kickoff-goal and own-goal gains come from the roles above, not from this. Kept for re-test.
static var wk108_enclosed := false
# --- WK-108b sports bots round 2 (BACKLOG WK-108b + CD3-03). Every behaviour change sits behind a Tuning "# WK-108b" switch
# (all OFF = the WK-108/WK-131 bots exactly). wk108b_arm(true) flips the whole ON arm (A/B helper; also env GB_WK108B=1 at
# configure, so a WK-93 recording or a headless batch can run the ON arm without touching Tuning.gd).  # WK-108b
#   K1 wk108b_sticky_keeper: one sticky KEEPER per team (hysteresis) - the rank-by-distance swap no longer turns the keeper  # WK-108b
#      into the chaser the moment it challenges, and the outfield bot stays the chaser while a keeper is designated.  # WK-108b
#   K2 wk108b_fast_replan: InputBot re-plans the sports objective every wk108b_replan_s while the ball is fast / near.  # WK-108b
#   K3 wk108b_strike_guard: GOAL-MOUTH CLEAR RULE - a bot in its own half never drives into the ball toward its own goal  # WK-108b
#      (per-frame reflex in InputBot via bot_strike_guard: swerve to the ball's far-from-goal side and brake).  # WK-108b
#   K4 wk108b_mouth_spacing: no goal-mouth stacking (the chaser's track-back stops short of a home keeper).  # WK-108b
#   K5 wk108b_dropshot_side: Dropshot bots never target a point past the net and brake before it.  # WK-108b
var _wk108b_keeper: Array = [-1, -1]     # team -> sticky keeper player idx (-1 none)  # WK-108b
var _wk108b_calm_t: Array = [-1.0, -1.0] # team -> round_clock when its keeper threat ended (-1 = threatened / none)  # WK-108b
var wk108b_role: Dictionary = {}         # idx -> last objective role (QA telemetry only, never read by decisions)  # WK-108b
var wk108b_guard_n: Dictionary = {}      # idx -> frames the strike guard / net brake steered (QA telemetry)  # WK-108b
var wk164_flips_held: Dictionary = {}   # idx -> trips where the fresh swerve side differed from the held one (QA telemetry)  # WK-164
var _wk205_probe: Dictionary = {}       # WK-205b: this stage's Dropshot side probe (round_stats["wk205_side"]; QA telemetry only)
var _wk205_in: Dictionary = {}          # WK-205b: idx -> on the enemy half last frame (crossing edge count)
var _wk205_stage: int = -1              # WK-205b: stage the probe belongs to (a new stage starts a NEW dict)
var _wk205c_free: Dictionary = {}       # WK-205c T2: idx -> _wk205_chaser_free last COMBAT frame (CPU seats; written only with the rule ON)
var _wk205c_flip_f: Dictionary = {}     # WK-205c T2: idx -> physics frame of a free flip not yet answered by a re-plan (rule ON + T2 only)
var _wk205c_r0: Dictionary = {}         # WK-205c probe: idx -> rank 0 last COMBAT frame (QA telemetry only)
var _wk205c_r0_f: Dictionary = {}       # WK-205c probe: idx -> physics frame this seat last became rank 0 (QA telemetry only)
var wk205c_tgt: Dictionary = {}         # WK-205c probe: idx -> last Dropshot objective target (QA telemetry only, never read by decisions)
var wk205c_s1_n: Dictionary = {}        # WK-205c S1: idx -> plans whose strike / line-up point S1 clamped (QA telemetry only)
var _wk164_side: Dictionary = {}        # idx -> held K3 swerve side (+1 / -1 x the perpendicular)  # WK-164
var _wk164_pick_f: Dictionary = {}      # idx -> physics frame the held side was picked  # WK-164
var _wk230_idle_t: float = 0.0          # WK-230: s the ball has stayed inside Tuning.wk230_idle_radius of _wk230_anchor, untouched, no hang
var _wk230_anchor: Vector2 = Vector2.INF   # WK-230: ball position when the current idle window began (INF = none)
var _wk230_fetcher: Array = [-1, -1]   # WK-230: team -> player idx fetching the dead ball (-1 none; only while the rule is ON)
var _wk230_fetch_t0: Array = [0.0, 0.0] # WK-230: team -> _wk230_idle_t when its current fetcher got the job
var _wk230_direct: Array = [false, false]   # WK-230: team -> its fetcher's current leg is a clear straight line (InputBot skips its feeler steer)
var _wk230_q: PhysicsShapeQueryParameters2D = null   # WK-230: cached goat-sized probe for the contact-side test
var _wk230_cast: PhysicsShapeQueryParameters2D = null   # WK-230: cached goat-sized shape cast for the path test
var wk230_eps: int = 0                  # WK-230 QA: idle episodes that reached wk230_idle_s this stage (counted ON and OFF)
var wk230_fetch_ticks: int = 0          # WK-230 QA: objective decisions taken by a fetcher this stage
var wk230_last_target: Vector2 = Vector2.INF   # WK-230 QA: the fetcher's last target (telemetry only)
var _wk230b_pts: PackedVector2Array = PackedVector2Array()   # WK-230b: ball positions over the trailing settle window (since the last touch / hang)
var _wk230b_ts: PackedFloat32Array = PackedFloat32Array()    # WK-230b: their window-clock stamps (s)
var _wk230b_clock: float = 0.0          # WK-230b: s of window clock since the last reset (touch, hang, dead ball, new stage)
var _wk230b_settled: bool = false       # WK-230b: the ball reads settled this tick (computed ON and OFF; acted on only ON)
var _wk230b_centroid: Vector2 = Vector2.INF   # WK-230b: mean ball position over the settle window (the orbit centre)
var wk230b_settle_eps: int = 0          # WK-230b QA: settled episodes this stage (rising edges; counted ON and OFF)
var wk230b_strike_ticks: int = 0        # WK-230b QA: pounce commits this stage (0 with the rule OFF; name kept from v1 for the A/B rig)
const WK230B_APPROACH := 1   # WK-230b claim states (0 = no claim)
const WK230B_PERCH := 2      # WK-230b
const WK230B_POUNCE := 3     # WK-230b
const WK230B_RECOVER := 4    # WK-230b
const WK230B_FETCH := 5      # WK-230b: not a surface-resting ball with headroom -> the WK-230 fetch geometry (via _wk230_fetcher)
const WK230B_ROLE := ["", "claim_approach", "claim_perch", "claim_pounce", "claim_recover", "fetch"]   # WK-230b telemetry
var _wk230b_claim: Array = [-1, -1]     # WK-230b: team -> claimer player idx (-1 none; only while the rule is ON)
var _wk230b_cs: Array = [0, 0]          # WK-230b: team -> claim state (WK230B_*)
var _wk230b_cd: Array = [{}, {}]        # WK-230b: team -> claim data (timers, perch kind, commit heading / point / error, whiffs)
var _wk230b_plan: Array = [{}, {}]      # WK-230b: team -> this tick's flight plan for its claimer (InputBot reads it via wk230b_plan)
var _wk230b_off_t: float = 0.0          # WK-230b: s neither claim trigger (settled / WK-230 idle >= wk230_idle_s) has held
var _wk230b_clk: float = 0.0            # WK-230b: claim clock (s of COMBAT physics ticks this stage)
var wk230b_claims: int = 0              # WK-230b QA: claims started this stage
var wk230b_pounce_hits: int = 0         # WK-230b QA: pounces that touched the ball
var wk230b_whiffs: int = 0              # WK-230b QA: pounces that did not
var wk230b_log: Array = []              # WK-230b QA: claim / commit / hit / whiff / end events this stage (capped; ON only)
var _wk230b_late: Dictionary = {}       # WK-230b QA: idx -> commit clock of a pounce cut short by someone else's touch (its own touch
                                        # within wk230b_pounce_max_s still counts as converted: F8)

# --- DROPSHOT serve geometry (owner 2026-07-19): after each point the ball waits FROZEN in the middle,
# above the net, then on GO launches toward the team that scored last (pressure to make the first touch). ---
const DROPSHOT_SERVE_HEIGHT_FRAC := 0.34   # serve-point Y as a fraction of bounds height (top gap, above the net)
const DROPSHOT_SERVE_SPEED_X := 620.0      # horizontal serve speed toward the last scorer's half
const DROPSHOT_SERVE_SPEED_DOWN := 240.0   # gentle downward arc so the floaty ball descends onto that half

# --- identity / presentation ---
# The SPORTS machinery backs THREE top-level mode cards (owner 2026-07-19 split): "rocketball" (the
# soccer sport) and "dropshot" (the volleyball sport) are separate CHOOSE YOUR GAME entries, plus the
# legacy "sports" id (kept for back-compat / any old deep-link). All three run this same SportsMode; the
# COURT determines the physics (_read_sport off the JSON), the MODE id determines menu filtering + labels.
const MODE_KEYS: Array[StringName] = [&"sports", &"rocketball", &"dropshot"]
var _mode_key: StringName = &"sports"

## True if this mode_id is one of the SPORTS-family cards (used wherever code special-cased == &"sports").
static func is_sports_mode(mid: StringName) -> bool:
	return mid == &"sports" or mid == &"rocketball" or mid == &"dropshot"

## Which SPORT a mode card locks to: rocketball -> soccer, dropshot -> dropshot, legacy sports -> "" (mixed,
## no filter). Used by the court-select to show only the matching courts.
static func sport_for_mode(mid: StringName) -> String:
	match mid:
		&"rocketball": return "soccer"
		&"dropshot": return "dropshot"
		_: return ""

## WK-27: which team a goat colourway belongs to (TEAM_SKINS is the ONE mapping). -1 = not a sports goat.
static func team_for_skin(skin: String) -> int:
	for t in range(TEAM_SKINS.size()):
		if (TEAM_SKINS[t] as Array).has(skin):
			return t
	return -1

## WK-244c: the team of player `p` in its match: the mode's spawn-order _teams (the truth once the goat no longer IS the team),
## falling back to the WK-27 colourway map. With the WK-244c switch OFF this is exactly team_for_skin (byte-identical).  # WK-244c
static func team_of_player(p) -> int:  # WK-244c
	if p == null or not is_instance_valid(p):  # WK-244c
		return -1  # WK-244c
	if Tuning.wk244c_on:  # WK-244c
		var r = p.get("identity_resolver")  # WK-244c
		if r != null and is_instance_valid(r):  # WK-244c
			var m = r.get("_mode")  # WK-244c
			var pl = r.get("players")  # WK-244c
			if m != null and pl is Array:  # WK-244c
				var ts = m.get("_teams")  # WK-244c
				var i: int = (pl as Array).find(p)  # WK-244c
				if ts is Array and i >= 0 and i < (ts as Array).size():  # WK-244c
					return int((ts as Array)[i])  # WK-244c
	return team_for_skin(str(p.skin))  # WK-244c

## WK-27 team fill: the ONE rule both the Herd Lobby's CPU preview and spawn_plan use, so the lobby shows
## exactly the CPUs the match spawns. `human_skins` / `human_teams` are per human (already validated),
## `total` is the even seat count (2 = 1V1, 4 = 2V2). Returns [{team, skin, bot_level}] in spawn order
## (RED's CPUs, then BLUE's). Each team's empty seats take that team's UNUSED colourway; the k-th CPU on
## RED and the k-th CPU on BLUE draw the same level (bot-level mirroring, the 2026-07-19 fairness fix).
## WK-244c: with the switch on, CPU goats follow spec wk244 §5 instead (wk244c_team_fill, seeded by `seed` = the cpu_seed).
static func team_fill(human_skins: Array, human_teams: Array, total: int, bot_difficulty: int, seed: int = 0) -> Array:
	if Tuning.wk244c_on:  # WK-244c
		return wk244c_team_fill(human_skins, human_teams, total, bot_difficulty, seed)  # WK-244c
	var seats: int = maxi(1, total / 2)
	var levels: Array = Tuning.bot_levels
	var out: Array = []
	for t in range(TEAM_SKINS.size()):
		var used: Array = []
		var n: int = 0
		for h in range(mini(human_skins.size(), human_teams.size())):
			if int(human_teams[h]) == t:
				n += 1
				used.append(str(human_skins[h]))
		var pool: Array = []
		for sk in (TEAM_SKINS[t] as Array):
			if not used.has(sk):
				pool.append(sk)
		if pool.is_empty():
			pool = (TEAM_SKINS[t] as Array).duplicate()
		for k in range(maxi(0, seats - n)):
			var lvl: int = clampi(bot_difficulty, 1, 5) if bot_difficulty > 0 else int(levels[k % levels.size()])
			out.append({"team": t, "skin": str(pool[k % pool.size()]), "bot_level": lvl})
	return out

## WK-244c (spec wk244 §5 + WK-241g G-09): the CPU fill with all 10 goats in sports. Same seats, order and bot levels as
## team_fill (RED's CPUs, then BLUE's; the k-th CPU on each team draws the same level); goats from wk244c_cpu_goats.  # WK-244c
static func wk244c_team_fill(human_skins: Array, human_teams: Array, total: int, bot_difficulty: int, seed: int) -> Array:  # WK-244c
	var seats: int = maxi(1, total / 2)  # WK-244c
	var levels: Array = Tuning.bot_levels  # WK-244c
	var need: Array = [seats, seats]  # WK-244c
	for h in range(mini(human_skins.size(), human_teams.size())):  # WK-244c
		var t: int = clampi(int(human_teams[h]), 0, 1)  # WK-244c
		need[t] = maxi(0, int(need[t]) - 1)  # WK-244c
	var goats: Array = wk244c_cpu_goats(human_skins, human_teams, int(need[0]), int(need[1]), seed)  # WK-244c
	var out: Array = []  # WK-244c
	for t in range(2):  # WK-244c
		var mine: Array = goats[t]  # WK-244c
		for k in range(mine.size()):  # WK-244c
			var lvl: int = clampi(bot_difficulty, 1, 5) if bot_difficulty > 0 else int(levels[k % levels.size()])  # WK-244c
			out.append({"team": t, "skin": str(mine[k]), "bot_level": lvl})  # WK-244c
	return out  # WK-244c

## WK-244c (spec wk244 §5): which goats `n_red` / `n_blue` CPUs wear, given the humans' goats and teams. ONE pure function (the
## lobby tray and spawn_plan both reach it through team_fill, so the tray never lies). Order = the WK-241b seeded shuffle of the
## roster (BrawlMode.bot_skins' order, `seed` = GameConfig.cpu_seed) minus every human goat and every CPU goat already placed.
## CPUs are placed alternately (RED 1, BLUE 1, RED 2, ...). For each, the first goat in seeded order that passes:
##   1. its team's temperature pool (Tuning.wk244_red_pool / wk244_blue_pool) AND >= wk244_cpu_min_de from every human goat and
##      every goat already on the other team, dE = the MINIMUM over normal / deutan / protan vision (WK-241g G-09);
##   2. its pool AND >= wk244_cpu_min_de (normal vision) from every human goat (the spec's §8 A8 bar: the G-09 colourblind min is
##      unreachable for a 2-CPU RED next to a human CHIVO, whose deutan / protan near-twins are POGO / PUFF / BILLY);
##   3. its pool, ignoring dE;
##   4. any free goat (VEX only ever lands here), the one with the largest min dE to the other team.
## Returns [red_skins, blue_skins].  # WK-244c
static func wk244c_cpu_goats(human_skins: Array, human_teams: Array, n_red: int, n_blue: int, seed: int) -> Array:  # WK-244c
	var order: Array = PlayerIdentity.roster_skins()  # WK-244c
	var rng := RandomNumberGenerator.new()  # WK-244c
	rng.seed = seed  # WK-244c
	for i in range(order.size() - 1, 0, -1):  # WK-244c: the same Fisher-Yates as BrawlMode.bot_skins
		var j: int = rng.randi_range(0, i)  # WK-244c
		var tmp: Variant = order[i]  # WK-244c
		order[i] = order[j]  # WK-244c
		order[j] = tmp  # WK-244c
	var used: Array = []  # WK-244c
	var on_team: Array = [[], []]  # WK-244c: goats (human + CPU) on each team so far
	for h in range(mini(human_skins.size(), human_teams.size())):  # WK-244c
		used.append(str(human_skins[h]))  # WK-244c
		(on_team[clampi(int(human_teams[h]), 0, 1)] as Array).append(str(human_skins[h]))  # WK-244c
	var out: Array = [[], []]  # WK-244c
	var want: Array = [maxi(0, n_red), maxi(0, n_blue)]  # WK-244c
	var guard: int = 0  # WK-244c
	while int(want[0]) + int(want[1]) > 0 and guard < 16:  # WK-244c
		for t in range(2):  # WK-244c
			if int(want[t]) <= 0:  # WK-244c
				continue  # WK-244c
			var g: String = _wk244c_pick(order, used, human_skins, on_team[1 - t], t)  # WK-244c
			used.append(g)  # WK-244c
			(on_team[t] as Array).append(g)  # WK-244c
			(out[t] as Array).append(g)  # WK-244c
			want[t] = int(want[t]) - 1  # WK-244c
		guard += 1  # WK-244c
	return out  # WK-244c

static func _wk244c_pick(order: Array, used: Array, humans: Array, other: Array, t: int) -> String:  # WK-244c
	var temp: Array = Tuning.wk244_red_pool if t == 0 else Tuning.wk244_blue_pool  # WK-244c
	var free: Array = []  # WK-244c
	for sk in order:  # WK-244c
		if not used.has(str(sk)):  # WK-244c
			free.append(str(sk))  # WK-244c
	if free.is_empty():  # WK-244c: unreachable (<= 4 fighters < 10 goats); defensive
		return str(order[0]) if not order.is_empty() else "pink"  # WK-244c
	var thr: float = Tuning.wk244_cpu_min_de  # WK-244c
	for sk in free:  # WK-244c: step 1
		if temp.has(sk) and _wk244c_min_de(str(sk), humans + other, true) >= thr:  # WK-244c
			return str(sk)  # WK-244c
	for sk in free:  # WK-244c: step 2
		if temp.has(sk) and _wk244c_min_de(str(sk), humans, false) >= thr:  # WK-244c
			return str(sk)  # WK-244c
	for sk in free:  # WK-244c: step 3
		if temp.has(sk):  # WK-244c
			return str(sk)  # WK-244c
	var best: String = str(free[0])  # WK-244c: step 4
	var best_de: float = -1.0  # WK-244c
	for sk in free:  # WK-244c
		var d: float = _wk244c_min_de(str(sk), other, true)  # WK-244c
		if d > best_de:  # WK-244c
			best_de = d  # WK-244c
			best = str(sk)  # WK-244c
	return best  # WK-244c

## WK-244c: min CIEDE2000 from goat `sk` to every goat in `others` (1e9 when empty); `cvd` = the min over normal / deutan / protan
## (Machado 2009 severity 1.0 in linear sRGB: the WK-241g matrices), else normal vision only.  # WK-244c
static func _wk244c_min_de(sk: String, others: Array, cvd: bool) -> float:  # WK-244c
	var c: Color = PlayerIdentity.color_for_skin(sk)  # WK-244c
	var m: float = 1e9  # WK-244c
	for o in others:  # WK-244c
		var oc: Color = PlayerIdentity.color_for_skin(str(o))  # WK-244c
		var d: float = PlayerIdentity.delta_e(c, oc)  # WK-244c
		if cvd:  # WK-244c
			d = minf(d, PlayerIdentity.delta_e(_wk244c_cvd(c, 0), _wk244c_cvd(oc, 0)))  # WK-244c: deutan
			d = minf(d, PlayerIdentity.delta_e(_wk244c_cvd(c, 1), _wk244c_cvd(oc, 1)))  # WK-244c: protan
		m = minf(m, d)  # WK-244c
	return m  # WK-244c

## WK-244c: Machado 2009 severity 1.0 (row-major 3x3), deutan then protan (WK-241g scripts/cvd.py).  # WK-244c
const WK244C_CVD := [  # WK-244c
	[0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881],  # WK-244c
	[0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998],  # WK-244c
]  # WK-244c

static func _wk244c_cvd(c: Color, kind: int) -> Color:  # WK-244c
	var m: Array = WK244C_CVD[kind]  # WK-244c
	var l: Color = c.srgb_to_linear()  # WK-244c
	var r: float = float(m[0]) * l.r + float(m[1]) * l.g + float(m[2]) * l.b  # WK-244c
	var g: float = float(m[3]) * l.r + float(m[4]) * l.g + float(m[5]) * l.b  # WK-244c
	var b: float = float(m[6]) * l.r + float(m[7]) * l.g + float(m[8]) * l.b  # WK-244c
	return Color(clampf(r, 0.0, 1.0), clampf(g, 0.0, 1.0), clampf(b, 0.0, 1.0), 1.0).linear_to_srgb()  # WK-244c

func id() -> StringName:
	return _mode_key

func display_name() -> String:
	match _mode_key:
		&"rocketball": return "ROCKETBALL"
		&"dropshot": return "DROPSHOT"
		_: return "SPORTS"

func hud_scene() -> PackedScene:
	return HUD_SCENE

## The runner polls is_stage_over() every combat frame and ends the stage on a goal — no death required
## (the SAME hook TRIALS/GAUNTLET flip; BRAWL stays false -> C7 parity).
func polls_goal() -> bool:
	return true

# --- match setup ---
## Force the runner's own economy inert so it NEVER eliminates or ends on a kill-race (TRIALS/GAUNTLET
## pattern): high lives -> any rare out-of-bounds is an instant respawn; huge kill target -> a stray
## on_kill can never trip the kill-race end. The goal cap is Tuning.sports_goal_target — SPLIT from the
## shared config.kills_to_win knob so Sports pacing (~6 goals) is independent of the OWNER-SET BRAWL kill
## target (10). WK-110: the RULES "GOALS" / "POINTS" row overrides it (MatchConfig.sports_goal_cap). Idempotent.
func configure(runner, config: MatchConfig) -> void:
	runner.lives_per_player = 99
	runner.match_target_kills = 999999
	_goal_cap = config.sports_goal_cap() if config != null else maxi(1, Tuning.sports_goal_target)   # WK-110: RULES GOALS / POINTS
	if config != null and config.mode_id in MODE_KEYS:
		_mode_key = config.mode_id
	# Defensive arena resolution (CD robustness fix): SPORTS is an ENCLOSED-court mode; if it ever loads a
	# non-enclosed / missing level the ball falls through the world forever. Default to the sports court
	# whenever the configured path is empty, whitespace, or points at a file that does not exist.
	var want: String = str(config.single_arena_path).strip_edges() if config != null else ""
	_arena_path = _resolve_court(want)
	_sport = _read_sport(_arena_path)
	_kickoff = _read_kickoff(_arena_path) if _sport == "soccer" else {}
	_camera_frame = _read_camera_frame(_arena_path)   # WK-251: optional per-court camera frame (LONG HAUL), else null
	_pressure_override = _read_pressure_override(_arena_path) if _sport == "soccer" else -1.0   # WK-116
	_pressure_rules_on = config == null or int(config.pressure_nets) != 0   # WK-116: RULES "PRESSURE NETS" ON / OFF
	_team_scores = [0, 0]
	_last_scoring_team = -1
	_last_scored_stage = -1
	_last_goal = {}
	_goal_count = 0
	_pstats = {}           # WK-111: fresh stat sheet each match (a rematch re-runs configure)
	_longest_rally = {}
	_stage_touches = 0
	_last_save = {}
	_team_last_touch = [-1, -1]   # WK-192
	_uncredited = [0, 0]          # WK-192
	_gates = []   # WK-131
	_ko_runner = null   # WK-131
	_wk249_bag = []   # WK-249 H1: a rematch re-runs configure (fresh bag, receive counts; _last_scoring_team reset above)
	_wk249_last = -1   # WK-249
	_wk249_receives = [0, 0]   # WK-249
	_wk249_stage = {}   # WK-249
	if not _wk249_log.is_empty():   # WK-249 fix pass (F-gate hook note): the finished match's rows stay readable after a rematch
		_wk249_prev_log = _wk249_log   # WK-249: wk249_state()["prev_log"] (the live log is never cleared before this configure)
	_wk249_log = []   # WK-249
	_wk249_kick_geo = {}   # WK-249 fix pass: the CPU kick taker's per-stage court read
	var w249_env: String = OS.get_environment("GB_WK249").strip_edges()   # WK-249: arm proof in run logs (the WK-116 pattern)
	if w249_env != "" or int(Tuning.wk249_kick_rule) != 0:   # WK-249: a plain rule-0 run prints nothing (HEAD output)
		print("WK-249: GB_WK249=%s -> kick_rule=%d" % [w249_env, int(Tuning.wk249_kick_rule)])   # WK-249
	var pn_env: String = OS.get_environment("GB_WK116")   # WK-116 QA arm: "0" | "1" | "1,t1,t2,warn" (unset = Tuning)
	if pn_env != "":   # WK-116
		var pp: PackedStringArray = pn_env.split(",")   # WK-116
		Tuning.sports_pressure_rule = int(pp[0])   # WK-116
		if pp.size() >= 4:   # WK-116
			Tuning.sports_pressure_t1_s = float(pp[1])   # WK-116
			Tuning.sports_pressure_t2_s = float(pp[2])   # WK-116
			Tuning.sports_pressure_warn_s = float(pp[3])   # WK-116
		print("WK-116: GB_WK116=%s -> rule=%d t1=%.2f t2=%.2f warn=%.2f" % [pn_env, Tuning.sports_pressure_rule,
			Tuning.sports_pressure_t1_s, Tuning.sports_pressure_t2_s, Tuning.sports_pressure_warn_s])   # WK-116
	var arm_env: String = OS.get_environment("GB_WK108B")   # WK-108b: dev/QA arm override ("1" ON arm, "0" all OFF, unset = Tuning)
	if arm_env == "1" or arm_env == "0":   # WK-108b
		wk108b_arm(arm_env == "1")   # WK-108b
		print("WK-108b: GB_WK108B=%s -> sticky=%s replan=%s guard=%s spacing=%s dropshot_side=%s gate_lead=%s" % [arm_env,
			Tuning.wk108b_sticky_keeper, Tuning.wk108b_fast_replan, Tuning.wk108b_strike_guard, Tuning.wk108b_mouth_spacing,
			Tuning.wk108b_dropshot_side, Tuning.wk108b_gate_return_lead])   # WK-108b: proves the arm in run logs

## WK-108b A/B helper: flip every WK-108b switch (true = the ON arm with its test values, false = today's bots exactly).  # WK-108b
static func wk108b_arm(on: bool) -> void:
	Tuning.wk108b_sticky_keeper = on
	Tuning.wk108b_fast_replan = on
	Tuning.wk108b_strike_guard = on
	Tuning.wk108b_mouth_spacing = on
	Tuning.wk108b_dropshot_side = on
	Tuning.wk108b_gate_return_lead = Tuning.wk108b_gate_return_lead_on if on else 0.0

## Resolve a court SELECTION to an arena PATH via the court-set (v8_sports_courts.md §4.2), keeping the
## CD #7 robustness fallback: SPORTS is an ENCLOSED-court mode, so ANY unresolved / locked / missing
## selection resolves to the default court (never a crash, never the ball-through-world bug). Accepts,
## in priority order: (1) "" -> the set's default court; (2) "<anything>#key" -> a random UNLOCKED
## member of that rotate_set (§4.2 rotate flow); (3) a known court ID from sports_courts.json (if
## unlocked + its file exists); (4) a direct res:// path to an existing file (the ArenaSelect flow).
func _resolve_court(want: String) -> String:
	var set_data := _load_court_set()
	var default_path: String = str(set_data.get("default_path", DEFAULT_ARENA))
	if want == "":
		return default_path
	if want.contains("#"):
		var pick := _pick_from_rotate(set_data, want.get_slice("#", 1))
		return pick if pick != "" else default_path
	var by_id: Dictionary = set_data.get("by_id", {})
	if by_id.has(want):
		var c: Dictionary = by_id[want]
		if _court_unlocked(str(c.get("id", want))):
			var p := str(c.get("path", ""))
			if p != "" and FileAccess.file_exists(p):
				return p
		return default_path
	if FileAccess.file_exists(want):
		return want
	return default_path

## The court's SPORT ("soccer" | "dropshot") from its level JSON's top-level "sport" field.
## Absent / unreadable -> "soccer" (every pre-DROPSHOT court is a soccer court, zero migration).
func _read_sport(path: String) -> String:
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			return str((parsed as Dictionary).get("sport", "soccer"))
	return "soccer"

## WK-104: parse the court's optional "kickoff" block (see _kickoff). Returns {} when absent/malformed so the
## legacy placement runs. Warns (never fails) if a court's slots are not equidistant from the ball — the
## fairness contract the formation exists for.
func _read_kickoff(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var k: Variant = (parsed as Dictionary).get("kickoff", null)
	if typeof(k) != TYPE_DICTIONARY:
		return {}
	var kd := k as Dictionary
	var bv: Variant = kd.get("ball", null)
	if typeof(bv) != TYPE_DICTIONARY:
		return {}
	var ball := Vector2(float((bv as Dictionary).get("x", 0.0)), float((bv as Dictionary).get("y", 0.0)))
	var slots := {}
	for n in [1, 2]:
		var raw: Variant = kd.get("slots_%dv%d" % [n, n], null)
		if typeof(raw) != TYPE_ARRAY or (raw as Array).size() < n:
			continue
		var arr: Array = []
		for s in (raw as Array):
			if typeof(s) == TYPE_DICTIONARY:
				arr.append(Vector2(float((s as Dictionary).get("x", 0.0)), float((s as Dictionary).get("y", 0.0))))
		if arr.size() < n:
			continue
		var d0: float = (arr[0] as Vector2).distance_to(ball)
		for v in arr:
			if absf((v as Vector2).distance_to(ball) - d0) > 4.0:
				push_warning("SportsMode: %s kickoff slots_%dv%d are not equidistant from the ball (%.0f vs %.0f px)" \
					% [path, n, n, (v as Vector2).distance_to(ball), d0])
		slots[n] = arr
	var kick_slots := {}   # WK-249 H2: optional "kick_slots": {level|high|low: {x, y}} (team-0 positions; inert while the rule is 0)
	var ksr: Variant = kd.get("kick_slots", null)   # WK-249
	if typeof(ksr) == TYPE_DICTIONARY:   # WK-249
		for key in (ksr as Dictionary).keys():   # WK-249
			var sv: Variant = (ksr as Dictionary)[key]   # WK-249
			if typeof(sv) == TYPE_DICTIONARY:   # WK-249
				kick_slots[str(key)] = Vector2(float((sv as Dictionary).get("x", 0.0)), float((sv as Dictionary).get("y", 0.0)))   # WK-249
	return {"ball": ball, "slots": slots, "kick_slots": kick_slots}   # WK-249: + kick_slots

## Parse + cache sports_courts.json into {by_id: {id->court dict}, default_path, rotate: {key->[ids]}}.
## Absent / malformed file -> a safe stub whose default_path is DEFAULT_ARENA (back-compat).
func _load_court_set() -> Dictionary:
	if not _court_set_cache.is_empty():
		return _court_set_cache
	var out := {"by_id": {}, "default_path": DEFAULT_ARENA, "rotate": {}}
	if FileAccess.file_exists(COURT_SET_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(COURT_SET_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			var d := parsed as Dictionary
			var by_id := {}
			var courts: Variant = d.get("courts", [])
			if typeof(courts) == TYPE_ARRAY:
				for c in (courts as Array):
					if typeof(c) == TYPE_DICTIONARY and str((c as Dictionary).get("id", "")) != "":
						by_id[str((c as Dictionary)["id"])] = c
			out["by_id"] = by_id
			var dc := str(d.get("default_court", ""))
			if by_id.has(dc):
				out["default_path"] = str((by_id[dc] as Dictionary).get("path", DEFAULT_ARENA))
			var rot: Variant = d.get("rotate_sets", {})
			if typeof(rot) == TYPE_DICTIONARY:
				out["rotate"] = rot
	_court_set_cache = out
	return out

## Random UNLOCKED court path from a rotate_set (§4.2). "" if the key is unknown or every member is
## locked / missing (caller falls back to the default court).
func _pick_from_rotate(set_data: Dictionary, key: String) -> String:
	var rot: Dictionary = set_data.get("rotate", {})
	if not rot.has(key) or typeof(rot[key]) != TYPE_ARRAY:
		return ""
	var by_id: Dictionary = set_data.get("by_id", {})
	var pool: Array = []
	for cid in (rot[key] as Array):
		var s := str(cid)
		if by_id.has(s) and _court_unlocked(s):
			var p := str((by_id[s] as Dictionary).get("path", ""))
			if p != "" and FileAccess.file_exists(p):
				pool.append(p)
	if pool.is_empty():
		return ""
	return str(pool[randi() % pool.size()])

## Unlock gate (§4.3), delegated to Settings.is_court_unlocked (the v6 progression tie-in). Defaults
## OPEN if the API is absent so selection never hard-locks in an odd build state.
func _court_unlocked(court_id: String) -> bool:
	if Settings != null and Settings.has_method("is_court_unlocked"):
		return bool(Settings.is_court_unlocked(court_id))
	return true

## Humans first, then bots, clamped to an EVEN total >= 2 (spec §1; clamp + log, never crash). Build
## _teams in the SAME order the runner spawns (plan[i] -> player i). Each descriptor sets `team`.
## WK-27: when the Herd Lobby wrote MatchConfig.team_ids, each human plays on the team their goat picked,
## WEARING that goat (no repaint), and CPUs fill each team's empty seats (_team_plan). Otherwise (cold boot,
## QA harness, recorder) the legacy rule: split the roster in half and repaint team colourway skins.
## WK-244c QA fixture (spec wk244 §8 B1 capture sets / C1): when non-empty, spawn_plan seats exactly these goats, all CPUs:
## one [skin, team] per seat in spawn order (e.g. [["blue", 0], ["aqua", 0], ["pink", 1], ["wine", 1]] = set Z). Written only by
## RecordBoot (kits=) or a QA eval; the game never sets it.  # WK-244c
static var wk244c_qa_kits: Array = []  # WK-244c

func _wk244c_qa_plan(config: MatchConfig) -> Array:  # WK-244c
	_teams = []  # WK-244c
	var out: Array = []  # WK-244c
	var within: Array = [0, 0]  # WK-244c
	for k in wk244c_qa_kits:  # WK-244c
		var t: int = clampi(int((k as Array)[1]), 0, 1)  # WK-244c
		var lvl: int = clampi(config.bot_difficulty, 1, 5) if config.bot_difficulty > 0 else int(Tuning.bot_levels[int(within[t]) % Tuning.bot_levels.size()])  # WK-244c
		within[t] = int(within[t]) + 1  # WK-244c
		_teams.append(t)  # WK-244c
		out.append({"human": false, "skin": str((k as Array)[0]), "character": "bouncer", "bot_level": lvl, "seed_damage": 0, "team": t})  # WK-244c; WK-32a cosmetic
	return out  # WK-244c

func spawn_plan(_runner, config: MatchConfig) -> Array:
	if not wk244c_qa_kits.is_empty():  # WK-244c QA fixture
		return _wk244c_qa_plan(config)  # WK-244c
	# WK-02 roster cap: clamp BEFORE the even-split math so teams stay balanced (an odd total <= 3 rounds
	# up to <= 4, so the even clamp below can never exceed MatchConfig.MAX_FIGHTERS).
	var humans: int = clampi(config.human_count, 0, MatchConfig.MAX_FIGHTERS)
	var bots: int = clampi(config.bot_count, 0, MatchConfig.MAX_FIGHTERS - humans)
	var total: int = humans + bots
	if total < 2:
		bots += (2 - total)
		total = humans + bots
	if total % 2 == 1:
		# clamp to the nearest even total: drop a bot if we can, else add one (can't drop a human)
		if bots > 0:
			bots -= 1
		else:
			bots += 1
		total = humans + bots
		push_warning("SportsMode: odd team total -> clamped to even (%d humans + %d bots = %d)" % [humans, bots, total])
	if humans > 0 and config.team_ids.size() >= humans:
		return _team_plan(config, humans, total)
	var half: int = total / 2
	_teams = []
	var out: Array = []
	for i in range(total):
		var team: int = 0 if i < half else 1
		_teams.append(team)
		var within: int = i if team == 0 else i - half
		var skin: String = TEAM_SKINS[team][within % TEAM_SKINS[team].size()]
		var is_human: bool = i < humans
		var lvl: int = 0
		if not is_human:
			# Skill BALANCE across teams (fairness fix): index the mixed bot-level rotation by the
			# player's WITHIN-team slot, not the global bot sequence. This makes the k-th bot on team 0
			# and the k-th bot on team 1 draw the SAME level, so bot-vs-bot teams are skill-mirrored. The
			# old (i - humans) sequence handed the whole second half (always team 1) the higher levels
			# (e.g. the L4 menace), a per-team skill edge to BLUE on top of the geometry bias.
			lvl = clampi(config.bot_difficulty, 1, 5) if config.bot_difficulty > 0 else Tuning.bot_levels[within % Tuning.bot_levels.size()]
		out.append({
			"human": is_human, "skin": skin, "character": config.character_for(i),
			"bot_level": lvl, "seed_damage": 0, "team": team,
		})
	return out

## WK-27 lobby-driven plan: humans keep their slot order (the runner maps plan[h] -> human device h), each on
## MatchConfig.team_ids[h] in their picked goat; then team_fill's CPUs. Defensive against a config the lobby
## would never write: an overfilled team first grows the format (<= MAX_FIGHTERS), then moves its highest
## humans across; a skin that isn't one of the team's colourways (or is a teammate's) becomes an unused one.
func _team_plan(config: MatchConfig, humans: int, total: int) -> Array:
	var teams: Array = []
	var skins: Array = []
	var count: Array = [0, 0]
	for h in range(humans):
		var t: int = clampi(config.team_for(h), 0, 1)
		teams.append(t)
		skins.append(config.skin_for(h))
		count[t] = int(count[t]) + 1
	var need: int = 2 * maxi(int(count[0]), int(count[1]))
	if need > total:
		total = mini(need, MatchConfig.MAX_FIGHTERS)
		push_warning("SportsMode: lobby teams %s overfill the format -> %d seats" % [str(teams), total])
	var seats: int = total / 2
	for t in range(2):
		while int(count[t]) > seats:
			for h in range(humans - 1, -1, -1):
				if int(teams[h]) == t:
					teams[h] = 1 - t
					count[t] = int(count[t]) - 1
					count[1 - t] = int(count[1 - t]) + 1
					push_warning("SportsMode: human %d moved to %s (team over capacity)" % [h, TEAM_NAMES[1 - t]])
					break
	for h in range(humans):
		var t: int = int(teams[h])
		var clash: bool = false
		for o in range(h):
			if int(teams[o]) == t and str(skins[o]) == str(skins[h]):
				clash = true
		if Tuning.wk244c_on:  # WK-244c: the goat is not the team; a human keeps any goat (a duplicate takes the first free one)
			var dup: bool = false  # WK-244c
			for o2 in range(h):  # WK-244c: goats are exclusive across BOTH teams (CC-4.2)
				if str(skins[o2]) == str(skins[h]):  # WK-244c
					dup = true  # WK-244c
			if not dup and PlayerIdentity.has_skin(str(skins[h])):  # WK-244c
				continue  # WK-244c
			for c244 in PlayerIdentity.roster_skins():  # WK-244c
				if not skins.has(str(c244)):  # WK-244c
					skins[h] = str(c244)  # WK-244c
					break  # WK-244c
			continue  # WK-244c
		if team_for_skin(str(skins[h])) == t and not clash:
			continue
		for c in (TEAM_SKINS[t] as Array):
			var taken: bool = false
			for o in range(humans):
				if o != h and int(teams[o]) == t and str(skins[o]) == str(c):
					taken = true
			if not taken:
				skins[h] = str(c)
				break
		if team_for_skin(str(skins[h])) != t:
			skins[h] = str((TEAM_SKINS[t] as Array)[0])
	_teams = []
	var out: Array = []
	for h in range(humans):
		_teams.append(int(teams[h]))
		out.append({"human": true, "skin": str(skins[h]), "character": config.character_for(h),
			"bot_level": 0, "seed_damage": 0, "team": int(teams[h])})
	var fill: Array = team_fill(skins, teams, total, config.bot_difficulty, config.cpu_skin_seed)   # WK-244c: + the tray's seed
	for b in range(fill.size()):
		var d: Dictionary = fill[b]
		_teams.append(int(d["team"]))
		out.append({"human": false, "skin": str(d["skin"]), "character": config.character_for(humans + b),
			"bot_level": int(d["bot_level"]), "seed_damage": 0, "team": int(d["team"])})
	return out

# --- stage lifecycle ---
## The single sports arena every stage (GAUNTLET's single-arena pattern). Each stage IS one point; the
## arena reloads -> fresh goal zones + kickoff for free.
func next_level_path(_runner) -> String:
	return _arena_path

## THE ONE NEW HOOK (spec §4.1). Called at the tail of _begin_stage after players are placed: free any
## prior ball, (re)spawn the Ball at arena centre, and snap teams to their mirrored ends.
func on_stage_ready(runner) -> void:
	_wk273_mirror_hammer(runner)   # WK-273: alternate the hammer's GO pose by kickoff (before anything reads the head)
	_wk249_begin_stage(runner)   # WK-249 QA: this stage's kickoff row (before the placement fills it)
	_place_teams(runner)
	_spawn_ball(runner)
	if is_instance_valid(_ball):   # WK-249 QA
		_wk249_stage["ball_spot"] = _ball.global_position   # WK-249
	# WK-111: per-stage rally counters + the touch feed for the end-screen stats
	_stage_touches = 0
	_last_save = {}
	_team_last_touch = [-1, -1]   # WK-192: every point is a fresh rally
	_wk135_fuel_t = {}   # WK-135 S1: new ball, new clock
	if is_instance_valid(_ball):
		_ball.touched.connect(_on_ball_touched.bind(runner))
	_spawn_kickoff_gates(runner)   # WK-131 H1
	_spawn_pressure(runner)   # WK-116
	_wk108b_keeper = [-1, -1]   # WK-108b: roles are per stage (every goal is a fresh kickoff)
	_wk108b_calm_t = [-1.0, -1.0]   # WK-108b
	_wk230_idle_t = 0.0   # WK-230
	_wk230_anchor = Vector2.INF   # WK-230
	_wk230_fetcher = [-1, -1]   # WK-230
	wk230_eps = 0   # WK-230
	wk230_fetch_ticks = 0   # WK-230
	_wk230b_reset()   # WK-230b
	_wk230b_clear_claims(runner, "")   # WK-230b
	_wk230b_clk = 0.0   # WK-230b
	_wk230b_off_t = 0.0   # WK-230b
	wk230b_settle_eps = 0   # WK-230b
	wk230b_strike_ticks = 0   # WK-230b
	wk230b_claims = 0   # WK-230b
	wk230b_pounce_hits = 0   # WK-230b
	wk230b_whiffs = 0   # WK-230b
	wk230b_log = []   # WK-230b
	_wk230b_late = {}   # WK-230b

## WK-273 (spec docs/specs/wk112_sports_hazards_call_2026-12-07.md '§ Ladder exhausted ruling' 1): the court is rebuilt every
## kickoff and the hammer clock reads the same value at every GO, so the head always opened on one side. Kickoff k (0-based =
## stage_index - 1; a REMATCH restarts at 0) runs phase p0 + 0.5 * (k mod 2). _osc(u + 0.5) = -_osc(u) exactly, so with the
## pivot on the court's centre axis and base_deg 0 that is an exact mirror about the axis in position and velocity. Only a
## LONE on-axis hammer is mirrored; two hammers or an off-axis one are left untouched with a warning (a mirror needs a partner).
func _wk273_mirror_hammer(runner) -> void:   # WK-273
	if not Tuning.wk273_hammer_mirror:   # WK-273
		return   # WK-273
	var root: Variant = runner.get("_level_root")   # WK-273
	if not (root is Node):   # WK-273
		return   # WK-273
	var hammers: Array = []   # WK-273
	for c in (root as Node).get_children():   # WK-273: the old court is only queued for deletion this tick
		if c is SpinningHammer and not (c as Node).is_queued_for_deletion():   # WK-273
			hammers.append(c)   # WK-273
	if hammers.is_empty():   # WK-273
		return   # WK-273
	var b: Rect2 = runner.bounds   # WK-273
	var cx: float = b.get_center().x   # WK-273
	if hammers.size() != 1:   # WK-273
		push_warning("WK-273: %d hammers on %s - GO-pose mirror not applied (lone centre-axis hammer only)" % [hammers.size(), _arena_path])   # WK-273
		return   # WK-273
	var h: SpinningHammer = hammers[0]   # WK-273
	if absf(h.pivot.x - cx) > Tuning.wk273_axis_tol_px or absf(h.base_rad) > 0.0001:   # WK-273
		push_warning("WK-273: hammer pivot x %.1f / base %.1f deg is off the centre axis x %.1f on %s - GO-pose mirror not applied" \
				% [h.pivot.x, rad_to_deg(h.base_rad), cx, _arena_path])   # WK-273
		return   # WK-273
	var k: int = maxi(0, int(runner.stage_index) - 1)   # WK-273
	if k % 2 == 1:   # WK-273
		h.set_phase(h.phase + 0.5)   # WK-273

## GO! (dropshot only): unfreeze the ball held above the net and serve it toward the LAST SCORER's half,
## so the team that just scored must make the first touch (owner 2026-07-19 pressure inversion). Before
## the first point (no scorer) the side alternates by stage parity so neither team owns the opener.
## ROCKETBALL (WK-104 SP-02/SP-05): the ghosted kickoff ball goes live on GO with the ref-drop release —
## an upward toss (random in Tuning.sports_kickoff_toss_min..max, no sideways bias) and gravity scaled by
## sports_kickoff_hang_gravity until the first touch, so both teams converge on a contested ball.
func on_combat_start(runner) -> void:
	if not is_instance_valid(_ball):
		return
	# WK-248: the release comes from kickoff_release() - the SAME function the kickoff-HUD prediction (kickoff_ball_paths) reads, so the
	# prediction cannot drift from the real toss / serve. Branches unchanged: WK-249 KICK pop | WK-104 ref-drop toss | Dropshot serve
	# (side rule _dropshot_serve_side). A toss is one randf_range between the two extremes, exactly as before (same RNG draw).
	var rel: Dictionary = kickoff_release(runner)   # WK-248
	var vels: Array = rel["vels"]   # WK-248
	var v: Vector2 = vels[0]   # WK-248: the Dropshot serve (one vector)
	if vels.size() >= 2:   # WK-248: Rocketball toss straight up, random in [min, max]
		v = Vector2(0.0, -randf_range(-(vels[0] as Vector2).y, -(vels[1] as Vector2).y))   # WK-248
	# go_live = unfreeze + accept touches (SP-02); hang = gravity fraction until the first touch (the Dropshot serve: off)
	_ball.go_live(v, float(rel["hang_gravity"]), float(rel["hang_s"]))   # WK-248
	if _sport != "dropshot":   # WK-248
		if bool(_wk249_stage.get("kick", false)):   # WK-249 QA: the KICK pop speed
			_wk249_stage["toss"] = -v.y   # WK-249
		_start_kickoff_gates()   # WK-131 H2 (rule 0 = no gates)

## WK-124: the goal freeze (Tuning.sports_goal_freeze). The match-winning goal keeps the full round_end_freeze
## (nothing restarts after it, so it costs no restart time). match_winner() is live here: the runner asks while in
## STAGE_END, after stage_end_banner() has already counted the goal.
func stage_end_freeze(runner) -> float:
	if match_winner(runner) >= 0:
		return Tuning.round_end_freeze
	return Tuning.sports_goal_freeze

## WK-124: every kickoff pop-in fits in Tuning.sports_intro_pop_window (2v2 pops 0.1 s apart, 1v1 keeps 0.2 s),
## so a 2v2 restart is no longer than a 1v1's.
func intro_pop_stagger(runner) -> float:
	var n: int = maxi(1, int(runner.players.size()))
	return minf(Tuning.intro_pop_stagger, Tuning.sports_intro_pop_window / float(n))

## WK-124: seconds from the goal (STAGE_END entry) to the first countdown beat = the goal freeze + the pop-in. The
## SportsHUD holds the goal banner across this whole span, so it overlaps the kickoff reset and leaves on the "3".
func goal_banner_span(runner) -> float:
	return stage_end_freeze(runner) + intro_pop_stagger(runner) * float(int(runner.players.size()))

## DROPSHOT serve point: dead-centre of the court, up in the top gap ABOVE the net peak (owner 2026-07-19).
func _dropshot_serve_point(runner) -> Vector2:
	var b: Rect2 = runner.bounds
	return Vector2(b.get_center().x, b.position.y + b.size.y * DROPSHOT_SERVE_HEIGHT_FRAC)

## True when any goal_zone in the group has latched `scored` (a ball crossed a goal line). NOT
## last-one-standing; a smash/knockback never satisfies this.
func is_stage_over(runner) -> bool:
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if z.scored:
			return true
	return false

## No team scoring, no elimination side-effect. A "kill" here is a rare out-of-bounds knock; the runner
## already respawns it (high lives). SPORTS leaves runner.scores all-zero (no kill-race).
func on_kill(_runner, _killer_idx: int, _victim_idx: int, _cause) -> void:
	pass

## A representative player index of the team that reached _goal_cap with a strict lead, else -1. Guarded
## to the STAGE_END freeze (the cap is evaluated after a goal ends the stage) so a mid-play poll can
## never declare a premature win (the GAUNTLET victory-guard pattern).
func match_winner(runner) -> int:
	if str(runner.state) != "STAGE_END":
		return -1
	var win_team: int = -1
	if int(_team_scores[0]) >= _goal_cap and int(_team_scores[0]) > int(_team_scores[1]):
		win_team = 0
	elif int(_team_scores[1]) >= _goal_cap and int(_team_scores[1]) > int(_team_scores[0]):
		win_team = 1
	if win_team < 0:
		return -1
	for i in range(_teams.size()):
		if int(_teams[i]) == win_team:
			return i
	return -1

## Read the latched goal_zone -> scoring team = the OTHER team; increment _team_scores ONCE here
## (idempotent per stage via _last_scored_stage), credit the goal (WK-106) and emit THE goal event
## (EventBus.goal_scored — audio/juice/HUD hook it). Returns the ONE goal banner (WK-16): headline
## "GOAL!" / "OWN GOAL!" / "POINT!" + a scorer line, all in the awarded team's colour. The score itself
## is the HUD chip (it pops on the goal), so the banner no longer repeats "RED n — m BLUE".
func stage_end_banner(runner) -> Dictionary:
	var defending: int = _latched_defending_team(runner)
	var scoring: int = 1 - defending if defending >= 0 else _last_scoring_team
	if scoring < 0:
		scoring = 0
	if int(runner.stage_index) != _last_scored_stage:
		_last_scored_stage = int(runner.stage_index)
		_team_scores[scoring] = int(_team_scores[scoring]) + 1
		_last_scoring_team = scoring
		_goal_count += 1
		_last_goal = _credit_goal(runner, scoring)
		_wk249_on_goal(scoring)   # WK-249 QA: the stage row's goal (ball_t, team, own goal, instant)
		_record_goal_stats(scoring)   # WK-111
		_wk205_mark_point(runner, scoring)   # WK-205b QA: invasion point (writes into this stage's round_stats row)
		var scorer = null
		var si: int = int(_last_goal["scorer_idx"])
		if si >= 0 and si < runner.players.size() and is_instance_valid(runner.players[si]):
			scorer = runner.players[si]
		EventBus.goal_scored.emit(scoring, scorer, bool(_last_goal["own_goal"]))
	return {"text": _goal_headline(), "color": TEAM_COLORS[scoring], "subline": _goal_subline()}

## WK-106 (SP-03) goal credit from Ball.touch_log (live touches only). Rocket League / FIFA convention:
##  * the scoring team's LAST TOUCHER scores — even when a defender touched it after (a block, a failed save,
##    a deflection, or a stale touch the ball wandered in from);
##  * OWN GOAL (soccer only) is reserved for a defender CLEARLY putting it in: their last touch came within
##    Tuning.sports_own_goal_window of the goal, ADDED >= sports_own_goal_push px/s toward their own goal, and no
##    attacker touched it in the sports_deflect_window before (else it is that attacker's deflected shot);
##  * nobody on the scoring team touched it and it is not an own goal -> a team goal (scorer -1).
## DROPSHOT: the point goes to the scoring team's last toucher (a failed save is never an "own goal").
## ASSIST (not on own goals): the touch just before the scorer's final run of touches, if it is a different
## teammate within Tuning.sports_assist_window of that run (an opponent touch in between = no assist).
func _credit_goal(runner, scoring: int) -> Dictionary:
	var out := {"team": scoring, "scorer_idx": -1, "own_goal": false, "assist_idx": -1,
		"scorer_name": "", "assist_name": "", "count": _goal_count}
	var tlog: Array = _ball.touch_log() if is_instance_valid(_ball) else []
	var goal_t: float = _ball.ball_clock() if is_instance_valid(_ball) else 0.0
	# the scoring team's most recent touch (the default scorer) and the very last touch overall
	var att: int = -1
	var last: int = -1
	for i in range(tlog.size() - 1, -1, -1):
		var ti: int = _touch_idx(runner, tlog[i])
		if ti < 0:
			continue
		if last < 0:
			last = i
		if int(_teams[ti]) == scoring:
			att = i
			break
	if _sport != "dropshot" and last >= 0 and last != att and _is_own_goal_touch(runner, tlog, last, att, goal_t, scoring):
		out["scorer_idx"] = _touch_idx(runner, tlog[last])
		out["own_goal"] = true
	elif att >= 0:
		out["scorer_idx"] = _touch_idx(runner, tlog[att])
		var si: int = int(out["scorer_idx"])
		var run_t: float = float((tlog[att] as Dictionary)["t"])
		var j: int = att
		while j >= 0 and _touch_idx(runner, tlog[j]) == si:
			run_t = float((tlog[j] as Dictionary)["t"])
			j -= 1
		if j >= 0:
			var aj: int = _touch_idx(runner, tlog[j])
			if aj >= 0 and aj != si and int(_teams[aj]) == scoring 					and run_t - float((tlog[j] as Dictionary)["t"]) <= Tuning.sports_assist_window:
				out["assist_idx"] = aj
	elif scoring >= 0 and scoring < 2 and int(_team_last_touch[scoring]) >= 0:
		# WK-192: the scoring team DID touch it this rally, but that touch fell off the 12-entry log (the other team
		# juggled it since) -> the same rule, from the uncapped per-team record. No assist (that window is long gone).
		out["scorer_idx"] = int(_team_last_touch[scoring])
		out["credit_fallback"] = true   # QA
	out["ball_t"] = _latched_ball_t(runner, goal_t)   # WK-131 H4: GoalZone.scored_ball_t (primary kickoff clock)
	if _pressure != null and is_instance_valid(_pressure):   # WK-116: per-rally A/B log (absent when the rule is off)
		out["pressure_step"] = int(_pressure.get("step"))
	if int(out["scorer_idx"]) >= 0:
		out["scorer_name"] = str(runner.player_name(int(out["scorer_idx"])))
	if int(out["assist_idx"]) >= 0:
		out["assist_name"] = str(runner.player_name(int(out["assist_idx"])))
	return out

## WK-106: did the defender's touch tlog[last] clearly put the ball in? (see _credit_goal). `att` = index of the
## scoring team's latest touch (-1 none). Goalward = toward the conceding team's own goal from the ball's spot.
func _is_own_goal_touch(runner, tlog: Array, last: int, att: int, goal_t: float, scoring: int) -> bool:
	var e: Dictionary = tlog[last]
	var t: float = float(e.get("t", 0.0))
	if goal_t - t > Tuning.sports_own_goal_window:
		return false   # a stale touch the ball wandered in from — not "putting it in"
	if att >= 0 and t - float((tlog[att] as Dictionary).get("t", -1e9)) <= Tuning.sports_deflect_window:
		return false   # a deflection of an attacker's shot -> the shooter's goal
	var own_goal_pos: Vector2 = _own_goal_center(runner, 1 - scoring)
	if own_goal_pos == Vector2.INF:
		return true
	var pos: Vector2 = e.get("pos", own_goal_pos)
	var dir: Vector2 = (own_goal_pos - pos).normalized()
	var vin: Vector2 = e.get("vin", Vector2.ZERO)
	var vout: Vector2 = e.get("vout", Vector2.ZERO)
	return (vout - vin).dot(dir) >= Tuning.sports_own_goal_push

## Player index of a touch-log entry (-1 if the player is gone or has no team).
func _touch_idx(runner, entry: Variant) -> int:
	if typeof(entry) != TYPE_DICTIONARY:
		return -1
	var p = (entry as Dictionary).get("p", null)
	if p == null or not is_instance_valid(p):
		return -1
	var idx: int = runner.players.find(p)
	return idx if idx >= 0 and idx < _teams.size() else -1

## The goal banner headline (WK-106): "OWN GOAL!" on a soccer own goal, else the sport's goal word.
func _goal_headline() -> String:
	if bool(_last_goal.get("own_goal", false)):
		return "OWN GOAL!"
	return goal_word()

## The goal banner's one scorer line (WK-88 names: humans "P#", CPUs by goat name):
##   "P1 SCORES!  ·  ASSIST VEX"  |  own goal: "BUTCH SCORES FOR RED!"  |  nobody touched it: "RED SCORES!"
func _goal_subline() -> String:
	var team: int = int(_last_goal.get("team", 0))
	var who: String = str(_last_goal.get("scorer_name", ""))
	if who == "":
		return "%s SCORES!" % TEAM_NAMES[team]
	if bool(_last_goal.get("own_goal", false)):
		return "%s SCORES FOR %s!" % [who, TEAM_NAMES[team]]
	var line := "%s SCORES!" % who
	var assist: String = str(_last_goal.get("assist_name", ""))
	if assist != "":
		line += "  ·  ASSIST %s" % assist
	return line

## WK-106: the last goal's credit (see _credit_goal) — {} before the first goal. HUD / QA read this.
func last_goal() -> Dictionary:
	return _last_goal

func goal_count() -> int:
	return _goal_count

# ------------------------------------------------------------------ WK-131 KICKOFF GATES (spec §4 / §8)

## True when this match's court gets kickoff gates (soccer + a non-zero rule). Rule 0 never builds a gate node.
func _gates_rule_on() -> bool:
	return _sport == "soccer" and int(Tuning.sports_kickoff_rule) != 0

## H6: "GOALS OPEN 3 SECONDS AFTER KICK OFF" (the number from Tuning, never hard-coded).
func _gate_rule_row() -> String:
	var s: float = Tuning.sports_gate_open_s if int(Tuning.sports_kickoff_rule) != 2 else Tuning.sports_live_fallback_s
	var num: String = str(int(s)) if is_equal_approx(s, roundf(s)) else ("%.1f" % s)
	return GATE_RULE_ROW % num

## H1 (on_stage_ready): one CLOSED gate per goal_zone, the latch gated until it opens. Also resets this stage's kickoff stats.
func _spawn_kickoff_gates(runner) -> void:
	_gates = []
	_gate_rule = int(Tuning.sports_kickoff_rule) if _gates_rule_on() else 0
	_ko_first_touch_t = -1.0
	_ko_teams_touched = [false, false]
	_ko_gate_hits = 0
	_ko_gate_speeds = []
	_ko_open_t = -1.0
	_ko_armed_t = -1.0
	_ko_spit = false
	_ko_runner = runner
	_gate_b2 = _gate_rule == 1 and int(Tuning.sports_gate_open_mode) == 1   # WK-201
	_ko_unlock_s = INF   # WK-201
	_ko_lift_cause = ""   # WK-201
	var om: int = int(Tuning.sports_gate_open_mode)   # WK-201c
	_gate_hit = _gate_rule == 1 and (om == 2 or om == 3)   # WK-201c
	_gate_htf = _gate_hit and om == 3   # WK-201c
	_ko_whistle_t = -1.0   # WK-201c
	_ko_lift_idx = -1   # WK-201c
	if _gate_rule == 0:
		return
	var lead := true
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if not is_instance_valid(z) or (z as Node).is_queued_for_deletion() or str(z.get("style")) == "hidden":
			continue
		var g: Node2D = KICKOFF_GATE_SCENE.instantiate() as Node2D
		runner._level_root.add_child(g)   # after the zones -> drawn over the cage frame at the same z; freed with the level
		g.call("setup", z, lead)
		lead = false
		z.call("set_gated", true)
		g.connect("hit", _on_gate_hit)
		g.connect("opened", _on_gate_opened)
		g.connect("unlocked", _on_gate_unlocked)   # WK-201c
		_gates.append(g)

## H2 (on_combat_start, after go_live): the gates run on the ball's live clock.
func _start_kickoff_gates() -> void:
	if _gates.is_empty() or not is_instance_valid(_ball):
		return
	var t: float = Tuning.sports_gate_open_s if _gate_rule == 1 else Tuning.sports_live_fallback_s
	if _gate_b2:   # WK-201 B2: unlock at t, lift on the first touch or t + fallback
		_ko_unlock_s = t
		for g in _gates:
			if is_instance_valid(g):
				g.call("start", _ball, t, maxf(0.0, Tuning.sports_gate_touch_fallback_s))
		return
	if _gate_hit:   # WK-201c HIT TO OPEN: whistle at t, lift on the first touch or the far-ball check (lead gate ticks it)
		_ko_unlock_s = t
		var first := true
		for g in _gates:
			if is_instance_valid(g):
				g.call("start", _ball, t, -1.0, true)
				if first:
					g.call("set_lift_check", _wk201c_lift_check)
					first = false
		return
	for g in _gates:
		if is_instance_valid(g):
			g.call("start", _ball, t)

## H3 (_on_ball_touched): first-touch time + teams touched; rule 2 opens the gates once BOTH teams have touched.
func _kickoff_touch(team: int, idx: int = -1) -> void:
	if not is_instance_valid(_ball):
		return
	if not _ball.live:   # WK-249 v2 E fix (R4.1): the reload-frame ghost touch (the previous stage's ball, this stage's still ghosted)
		return   # never latches _ko_first_touch_t at 0.00 (the guard _wk249_touch has had since BUG-4). Gates are off at rule 0
	if _ko_first_touch_t < 0.0:
		_ko_first_touch_t = _ball.ball_clock()
	if team >= 0 and team < 2:
		_ko_teams_touched[team] = true
	# WK-201 B2: the first goat touch at or after the whistle lifts both gates (a defender's clear counts: the clear is play)
	# WK-201c HIT TO OPEN: same test, same tick (spec §9.3 step 4)
	if (_gate_b2 or _gate_hit) and _ko_lift_cause == "" and _ball.ball_clock() >= _ko_unlock_s - 0.0001:
		_ko_lift_cause = "touch"
		_ko_lift_idx = idx   # WK-201c
		for g in _gates:
			if is_instance_valid(g):
				g.call("lift_now", "touch")
	if _gate_rule == 2 and _ko_open_t < 0.0 and _ko_armed_t < 0.0 and bool(_ko_teams_touched[0]) and bool(_ko_teams_touched[1]):
		_ko_armed_t = _ball.ball_clock()
		for g in _gates:
			if is_instance_valid(g):
				g.call("open_now")

## WK-201c: the whistle tick (the first gate's unlock); gates_open_in() counts from it, exactly as A0 counts from its open tick.
func _on_gate_unlocked() -> void:
	if _ko_whistle_t < 0.0 and is_instance_valid(_ball):
		_ko_whistle_t = _ball.ball_clock()

## WK-201c far-ball lift (spec §9.3 step 5 / §9.4), ticked by the lead gate each physics tick while it waits (ball clock `c`).
## HT (mode 2): from the whistle + sports_gate_safety_s. HTF (mode 3): from the whistle + sports_gate_touch_fallback_s. Either
## way it lifts only on a tick where the ball centre is >= sports_gate_doorstep_px from BOTH mouth planes (along each mouth
## normal). Cause "fallback" before the safety time (HTF only), "safety" from it. No spit, no hit-stop (nobody hit it).
func _wk201c_lift_check(c: float) -> void:
	if not _gate_hit or _ko_lift_cause != "" or not is_instance_valid(_ball) or _ko_unlock_s == INF:
		return
	var safety_t: float = _ko_unlock_s + maxf(0.0, Tuning.sports_gate_safety_s)
	var from_t: float = _ko_unlock_s + maxf(0.0, Tuning.sports_gate_touch_fallback_s) if _gate_htf else safety_t
	if c < from_t - 0.0001:
		return
	var bp: Vector2 = (_ball as Node2D).global_position
	for g in _gates:
		if is_instance_valid(g) and float(g.call("mouth_distance", bp)) < Tuning.sports_gate_doorstep_px:
			return
	var cause: String = "safety" if c >= safety_t - 0.0001 else "fallback"
	_ko_lift_cause = cause
	_ko_lift_idx = -1
	for g in _gates:
		if is_instance_valid(g):
			g.call("lift_now", cause)

func _on_gate_hit(speed) -> void:
	_ko_gate_hits += 1
	_ko_gate_speeds.append(snappedf(float(speed), 1.0))

## First gate open of the stage: record it; on match stage 1 the gold rule row flips to the sticker, then its normal copy.
func _on_gate_opened(spit) -> void:
	if bool(spit):
		_ko_spit = true
	if _gate_b2 and _ko_lift_cause == "":   # WK-201: no touch set it first, so this lift is the fallback
		_ko_lift_cause = "fallback"
	if _ko_open_t >= 0.0:
		return
	_ko_open_t = _ball.ball_clock() if is_instance_valid(_ball) else 0.0
	var runner = _ko_runner
	if runner == null or not is_instance_valid(runner) or int(runner.stage_index) != 1:
		return
	var legend = runner.get("_legend")
	if legend == null or not is_instance_valid(legend) or not legend.has_method("set_goal_text"):
		return
	legend.call("set_goal_text", GATE_OPEN_STICKER, true)
	var stage: int = int(runner.stage_index)
	runner.get_tree().create_timer(GATE_STICKER_S, false).timeout.connect(func() -> void:
		if is_instance_valid(runner) and int(runner.stage_index) == stage and is_instance_valid(legend):
			legend.call("set_goal_text", _goal_line_normal(), false))

## H5: ball-clock seconds until the gates open (negative = seconds since they opened); INF when this stage has no gates
## or the clock has not started (pre-GO counts from the scheduled time).
func gates_open_in() -> float:
	if _gates.is_empty() or not is_instance_valid(_ball):
		return INF
	var t: float = _ball.ball_clock()
	if _gate_hit:   # WK-201c (spec §9.3 "Bots"): the whistle all stage long, so the WK-131 keeper window is A0's
		return (_ko_whistle_t if _ko_whistle_t >= 0.0 else Tuning.sports_gate_open_s) - t
	if _ko_open_t >= 0.0:
		return _ko_open_t - t
	var g = _gates[0]
	if not is_instance_valid(g):
		return INF
	var sched: float = float(g.call("scheduled_open"))
	if sched == INF:
		sched = Tuning.sports_gate_open_s if _gate_rule == 1 else Tuning.sports_live_fallback_s
		if _gate_b2:   # WK-201 B2: the latest possible lift (spec 6.5)
			sched += maxf(0.0, Tuning.sports_gate_touch_fallback_s)
	return sched - t

## H4 (QA, spec §5.3): this stage's kickoff numbers. first_touch_t / gates_open_t / armed_t are ball-clock seconds
## (-1 = not happened); gate_hits = closed-gate contacts >= Tuning.sports_gate_fx_min_speed; spit = a resting ball was popped.
func kickoff_stats() -> Dictionary:
	var d := {"rule": _gate_rule, "first_touch_t": _ko_first_touch_t, "gate_hits": _ko_gate_hits,
		"gate_hit_speeds": _ko_gate_speeds.duplicate(), "gates_open_t": _ko_open_t, "armed_t": _ko_armed_t,
		"spit": _ko_spit, "teams_touched": _ko_teams_touched.duplicate()}
	if _gate_b2:   # WK-201 QA: B2 only (the timed rule's dict is unchanged). unlock_t = the whistle; lift = touch | fallback
		d["unlock_t"] = _ko_unlock_s if _ko_unlock_s != INF else -1.0
		d["lift"] = _ko_lift_cause
	if _gate_hit:   # WK-201c QA (modes 2 / 3 only): lift = touch | safety | fallback; lift_idx = the lifting toucher (-1 otherwise)
		d["unlock_t"] = _ko_unlock_s if _ko_unlock_s != INF else -1.0
		d["whistle_t"] = _ko_whistle_t
		d["lift"] = _ko_lift_cause
		d["lift_idx"] = _ko_lift_idx
		d["open_mode"] = 3 if _gate_htf else 2
	_wk249_stats_into(d)   # WK-249 H6 QA (both arms): kick_mode, receiving / conceding team, striker, first-touch team / power, other_first_t
	return d

## H4: the latched zone's ball clock at the latch (GoalZone.scored_ball_t), else the ball clock now.
func _latched_ball_t(runner, fallback: float) -> float:
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if bool(z.get("scored")):
			var bt: Variant = z.get("scored_ball_t")
			if bt != null and float(bt) >= 0.0:
				return float(bt)
	return fallback

# ------------------------------------------------------------------ WK-249 THE KICK (spec docs/specs/wk249_kickoff_variety_2026-12-06.md)

## WK-249 (on_stage_ready, ON and OFF; QA only): a fresh kickoff row for this stage, appended to the match log. kick_mode starts
## "off" (rule 0 / not soccer) or "legacy" (rule ON + soccer: kept when the court has no kickoff block or a team has no slot set);
## _place_kickoff_formation turns it into "showdown" or the formation id. Vectors not known yet are null.
func _wk249_begin_stage(runner) -> void:   # WK-249
	var on: bool = int(Tuning.wk249_kick_rule) != 0 and _sport == "soccer"   # WK-249
	_wk249_stage = {"stage": int(runner.stage_index), "rule": int(Tuning.wk249_kick_rule), "kick": false,   # WK-249
		"kick_mode": "legacy" if on else "off", "drawn": "", "fallback": "", "receiving_team": -1,
		"conceding_team": (1 - _last_scoring_team) if _last_scoring_team >= 0 else -1, "striker_idx": -1,
		"striker_pos": null, "striker_home": null, "striker_r": 0.0, "ball_spot": null, "d_px": 0.0, "validator_steps": 0,
		"toss": -1.0, "first_touch_t": -1.0, "first_touch_team": -1, "first_touch_idx": -1, "first_touch_power": false,
		"first_touch_ball_y": -1.0, "other_first_t": -1.0, "pileup": false, "goal_ball_t": -1.0, "scoring_team": -1,
		"own_goal": false, "instant_goal": false, "receiving_scored": false,
		"first_touch_pos": null, "other_first_pos": null, "other_first_idx": -1, "clatter": false, "ft_frame": -1,   # WK-249 v2 R4 (K1')
		"wall_resolved": false, "wall_team": -1, "wall_idx": -1, "wall_none": "", "wall_spot": null, "wall_pos": null,   # WK-249 v2 THE WALL
		"wall_steps": 0, "wall_fallback": false, "wall_end_t": -1.0, "wall_end_reason": "", "wall_dist_at_first_touch": -1.0,   # WK-249 v2
		"wall_seen_frame": -1, "wall_seen_t": -1.0, "wall_release_frame": -1, "wall_release_t": -1.0, "wall_uses": 0}   # WK-249 v2 G7
	_wk249_log.append(_wk249_stage)   # WK-249: the same dict (later writes land in the log too)

## WK-249 H3: is this stage a KICK? Rule ON + soccer, not stage 1 (wk249_showdown_opening), not the cap-1 / cap-1 decider
## (wk249_showdown_decider), and a team has conceded. A SHOWDOWN keeps the WK-104 placement + legacy toss exactly.
func _wk249_kick_wanted(runner) -> bool:   # WK-249
	if int(Tuning.wk249_kick_rule) == 0 or _sport != "soccer":   # WK-249: rule 0 leaves here, before anything else runs
		return false
	var showdown: bool = _last_scoring_team < 0   # WK-249: nobody has conceded yet -> no receiving team
	if Tuning.wk249_showdown_opening and int(runner.stage_index) == 1:   # WK-249
		showdown = true
	if Tuning.wk249_showdown_decider and _goal_cap >= 2 and int(_team_scores[0]) == _goal_cap - 1 \
			and int(_team_scores[1]) == _goal_cap - 1:   # WK-249: "next goal wins" is a pure contest
		showdown = true
	if showdown:
		_wk249_stage["kick_mode"] = "showdown"   # WK-249
		return false
	return true

## WK-249 H3: after the WK-104 authored placement, move the receiving (conceding) team's striker to the drawn formation spot, and on
## HIGH / LOW its second goat to the authored slot farther from that spot (LEVEL keeps the parity rotation). `count` = goats per team.
func _wk249_place_kick(runner, count: Array) -> void:   # WK-249
	var t: int = 1 - _last_scoring_team   # WK-249: the conceding team (own goal: the team whose net was crossed)
	var slots: Dictionary = _kickoff["slots"]
	var seats: Array = []   # player indices of team t, in seat order
	for i in range(mini(runner.players.size(), _teams.size())):
		if int(_teams[i]) == t and is_instance_valid(runner.players[i]):
			seats.append(i)
	if seats.is_empty() or not slots.has(int(count[t])):
		_wk249_stage["kick_mode"] = "showdown"   # WK-249: no receiving goat / slot set -> the mirrored race
		return
	var ball: Vector2 = _kickoff["ball"]
	var arr: Array = slots[int(count[t])]
	var d: float = (arr[0] as Vector2).distance_to(ball)   # WK-249: D = this team size's authored slot distance (1v1 / 2v2)
	var si: int = int(seats[int(_wk249_receives[t]) % seats.size()])   # WK-249: seats alternate by the team's receive count
	var striker = runner.players[si]
	var home: Vector2 = (striker as Node2D).global_position   # WK-249: its authored slot (the WK-104 loop just put it there)
	var rv: Variant = striker.get("_radius")
	var r: float = float(rv) if rv != null else BOT_BODY_RADIUS
	var fi: int = _wk249_draw()
	var res: Dictionary = _wk249_resolve(runner, _wk249_spot(fi, t, ball, d), home, r, ball)
	var used: int = fi
	var fallback: String = ""
	if not bool(res["ok"]) and fi != 0:   # WK-249: validator found nothing -> LEVEL (index 0)
		res = _wk249_resolve(runner, _wk249_spot(0, t, ball, d), home, r, ball)
		used = 0
		fallback = "level"
	if not bool(res["ok"]):   # WK-249: ... then the authored slot (G6 counts this warning)
		res = {"pos": home, "steps": int(res["steps"]), "ok": false}
		fallback = "slot"
		push_warning("WK-249: no clear kick spot %s %s" % [_arena_path, _wk249_id(fi)])
	var pos: Vector2 = res["pos"]
	striker.global_position = pos
	striker.velocity = Vector2.ZERO
	var used_id: String = _wk249_id(used)
	if seats.size() >= 2 and used_id != "level":   # WK-249: HIGH -> the mate takes the low slot, LOW -> the high slot
		var far: Vector2 = home
		var best: float = -1.0
		for s in arr:
			var v: Vector2 = s
			if t == 1:
				v.x = 2.0 * ball.x - v.x   # mirror (as the WK-104 loop does)
			if v.distance_to(pos) > best:
				best = v.distance_to(pos)
				far = v
		var mate = runner.players[int(seats[(seats.find(si) + 1) % seats.size()])]
		mate.global_position = far
		mate.velocity = Vector2.ZERO
	_wk249_receives[t] = int(_wk249_receives[t]) + 1
	_wk249_stage["kick"] = true
	_wk249_stage["kick_mode"] = used_id
	_wk249_stage["drawn"] = _wk249_id(fi)
	_wk249_stage["fallback"] = fallback
	_wk249_stage["receiving_team"] = t
	_wk249_stage["striker_idx"] = si
	_wk249_stage["striker_pos"] = pos
	_wk249_stage["striker_home"] = home
	_wk249_stage["striker_r"] = r
	_wk249_stage["d_px"] = d
	_wk249_stage["validator_steps"] = int(res["steps"])
	print("WK-249: stage %d KICK %s (drawn %s%s) team %d striker %d at (%.0f, %.0f) steps %d" % [int(runner.stage_index), used_id,
		_wk249_id(fi), (" fallback " + fallback) if fallback != "" else "", t, si, pos.x, pos.y, int(res["steps"])])   # WK-249 smoke line

## WK-249: formation index -> its id ("level" / "high" / "low").
func _wk249_id(fi: int) -> String:   # WK-249
	if fi >= 0 and fi < Tuning.wk249_formation_ids.size():
		return str(Tuning.wk249_formation_ids[fi])
	return str(fi)

## WK-249: the formation spot for team t: the court's kickoff.kick_slots override, else ball + wk249_formations[fi] x D (team-0
## orientation); team 1 is mirrored about the ball's x.
func _wk249_spot(fi: int, t: int, ball: Vector2, d: float) -> Vector2:   # WK-249
	var ks: Dictionary = _kickoff.get("kick_slots", {})
	var id: String = _wk249_id(fi)
	var v: Vector2
	if ks.has(id):
		v = ks[id]
	else:
		v = ball + Tuning.wk249_formations[fi] * d
	if t == 1:
		v.x = 2.0 * ball.x - v.x
	return v

## WK-249: one shuffle bag per match over the formations (global RNG = the match RNG, as the kickoff toss). A refill's first draw never
## repeats the last formation, so no look appears twice in a row and every bag of 3 shows all three.
func _wk249_draw() -> int:   # WK-249
	var n: int = Tuning.wk249_formations.size()
	if n <= 0:
		return 0
	if _wk249_bag.is_empty():
		var bag: Array = []
		for i in range(n):
			bag.append(i)
		for i in range(n - 1, 0, -1):   # Fisher-Yates
			var j: int = randi() % (i + 1)
			var tmp: Variant = bag[i]
			bag[i] = bag[j]
			bag[j] = tmp
		if n > 1 and int(bag[0]) == _wk249_last:
			var k: int = 1 + randi() % (n - 1)
			var tmp2: Variant = bag[0]
			bag[0] = bag[k]
			bag[k] = tmp2
		_wk249_bag = bag
	var fi: int = int(_wk249_bag.pop_front())
	_wk249_last = fi
	return fi

## WK-249 validator: `spot` if it passes, else step Tuning.wk249_step_px at a time along the line to `home` (the striker's authored
## slot) until a step passes. {pos, steps, ok}; ok false = no step passed (pos = spot).
func _wk249_resolve(runner, spot: Vector2, home: Vector2, r: float, ball: Vector2) -> Dictionary:   # WK-249
	if _wk249_ok(runner, spot, r, ball):
		return {"pos": spot, "steps": 0, "ok": true}
	var step: float = maxf(1.0, Tuning.wk249_step_px)
	var dist: float = spot.distance_to(home)
	var dir: Vector2 = (home - spot) / dist if dist > 0.001 else Vector2.ZERO
	var k: int = 1
	while float(k) * step < dist:
		var p: Vector2 = spot + dir * step * float(k)
		if _wk249_ok(runner, p, r, ball):
			return {"pos": p, "steps": k, "ok": true}
		k += 1
	return {"pos": spot, "steps": k - 1, "ok": false}

## WK-249 validator test: the striker's centre is >= wk249_min_ball_gap_px from the ball, and its circle (r + wk249_clear_px) touches
## no surface. Two checks, either fails the spot: the level's authored platform rects (deterministic, independent of physics-space
## timing at placement) and a MASK_SURFACES shape query (back posts / anything built outside "platforms"), ignoring the previous
## stage's level nodes that are queued for free but still in the space this frame.
func _wk249_ok(runner, pos: Vector2, r: float, ball: Vector2) -> bool:   # WK-249
	if pos.distance_to(ball) < Tuning.wk249_min_ball_gap_px:
		return false
	var rr: float = r + maxf(0.0, Tuning.wk249_clear_px)
	var rects: Variant = runner.get("_platform_rects")
	if rects is Array:
		for rc in (rects as Array):
			if not (rc is Rect2):
				continue
			var rect: Rect2 = rc
			var c := Vector2(clampf(pos.x, rect.position.x, rect.end.x), clampf(pos.y, rect.position.y, rect.end.y))
			if c.distance_to(pos) < rr:
				return false
	if _wk249_q == null:
		_wk249_q = PhysicsShapeQueryParameters2D.new()
		_wk249_q.shape = CircleShape2D.new()
		_wk249_q.collision_mask = Player.MASK_SURFACES
	(_wk249_q.shape as CircleShape2D).radius = rr
	_wk249_q.transform = Transform2D(0.0, pos)
	var hits: Array = runner.get_world_2d().direct_space_state.intersect_shape(_wk249_q, 16)
	for h in hits:
		var col: Variant = (h as Dictionary).get("collider")
		if col is Node and not _wk249_stale(runner, col as Node):
			return false
	return true

## WK-249: true when `n` belongs to the previous stage's level (it or an ancestor under _level_root is queued for free).
func _wk249_stale(runner, n: Node) -> bool:   # WK-249
	var root: Variant = runner.get("_level_root")
	var cur: Node = n
	while cur != null and cur != root:
		if cur.is_queued_for_deletion():
			return true
		cur = cur.get_parent()
	return false

## WK-249 H5 (_on_ball_touched, ON and OFF; QA only): the first toucher's team / index / power flag / ball y, and the ball clock of the
## other team's first touch (-1 = none yet); pileup = that came within Tuning.wk249_pileup_s of the first touch (K1).
func _wk249_touch(team: int, idx: int, power: bool) -> void:   # WK-249
	if _wk249_stage.is_empty() or not is_instance_valid(_ball):
		return
	if not _ball.live:   # WK-249 fix pass (F-gate BUG-4): this stage's ball is still ghosted (pre-GO), so the touch came from the
		return   # previous stage's ball (freed with the old level, still overlapping a goat on the reload frame): never this kick's touch
	var t: float = _ball.ball_clock()
	var ft: int = int(_wk249_stage["first_touch_team"])
	if ft < 0:
		_wk249_stage["first_touch_t"] = t
		_wk249_stage["first_touch_team"] = team
		_wk249_stage["first_touch_idx"] = idx
		_wk249_stage["first_touch_power"] = power
		_wk249_stage["first_touch_ball_y"] = _ball.global_position.y
		_wk249_stage["first_touch_pos"] = _ball.global_position   # WK-249 v2 R4 (K1': ball centre at the first touch)
		_wk249_stage["ft_frame"] = Engine.get_physics_frames()   # WK-249 v2 G7
		_wk249_wall_on_first_touch(t)   # WK-249 v2: ends a live wall order (bookkeeping only; nothing when no wall CPU this stage)
	elif team != ft and float(_wk249_stage["other_first_t"]) < 0.0:
		_wk249_stage["other_first_t"] = t
		_wk249_stage["pileup"] = t - float(_wk249_stage["first_touch_t"]) <= Tuning.wk249_pileup_s
		_wk249_stage["other_first_pos"] = _ball.global_position   # WK-249 v2 R4
		_wk249_stage["other_first_idx"] = idx   # WK-249 v2 R13 (the wall-block share)
		var fp: Variant = _wk249_stage["first_touch_pos"]   # WK-249 v2 K1': same ball, same moment = a clatter (a block meets a struck ball downfield)
		_wk249_stage["clatter"] = bool(_wk249_stage["pileup"]) and fp is Vector2 \
			and (fp as Vector2).distance_to(_ball.global_position) < Tuning.wk249_clatter_px   # WK-249 v2

## WK-249 QA (stage_end_banner, once per goal, ON and OFF): the goal on this stage's row (ball_t = the WK-131 latch clock).
func _wk249_on_goal(scoring: int) -> void:   # WK-249
	if _wk249_stage.is_empty():
		return
	var bt: float = float(_last_goal.get("ball_t", -1.0))
	_wk249_stage["goal_ball_t"] = bt
	_wk249_stage["scoring_team"] = scoring
	_wk249_stage["own_goal"] = bool(_last_goal.get("own_goal", false))
	_wk249_stage["instant_goal"] = bt >= 0.0 and bt < Tuning.wk249_instant_goal_s
	_wk249_stage["receiving_scored"] = bool(_wk249_stage["kick"]) and scoring == int(_wk249_stage["receiving_team"])

## WK-249 H6: the spec §4.2 per-stage counters, copied into kickoff_stats() (the WK-218b recorder writes it as ks / ks_close).
func _wk249_stats_into(d: Dictionary) -> void:   # WK-249
	for k in ["kick_mode", "drawn", "fallback", "receiving_team", "conceding_team", "striker_idx", "striker_pos", "ball_spot",
			"validator_steps", "first_touch_team", "first_touch_power", "first_touch_ball_y", "other_first_t", "pileup",
			"first_touch_pos", "other_first_pos", "other_first_idx", "clatter", "wall_idx", "wall_pos", "wall_steps", "wall_fallback",
			"wall_end_t", "wall_end_reason", "wall_dist_at_first_touch", "wall_team", "wall_none", "wall_spot", "ft_frame",
			"wall_seen_frame", "wall_seen_t", "wall_release_frame", "wall_release_t", "wall_uses"]:   # WK-249 v2 R4 (both arms)
		d[k] = _wk249_stage.get(k, null)
	if int(_wk249_stage.get("wall_idx", -1)) >= 0:   # WK-249 v2: a wall that ran past wk249_bot_wall_max_s untouched reads "timeout"
		_wk249_wall_timeout_check()   # WK-249 v2 (bookkeeping only)
		d["wall_end_t"] = _wk249_stage["wall_end_t"]   # WK-249 v2
		d["wall_end_reason"] = _wk249_stage["wall_end_reason"]   # WK-249 v2

## WK-249 H7: read by SportsHUD at countdown start (the kick word is ship work with WK-248). mode = "off" | "legacy" | "showdown" |
## "level" | "high" | "low"; receiving_team = the kicking team on a KICK, else -1.
func kick_info() -> Dictionary:   # WK-249
	return {"mode": str(_wk249_stage.get("kick_mode", "off")), "receiving_team": int(_wk249_stage.get("receiving_team", -1)),
		"striker_idx": int(_wk249_stage.get("striker_idx", -1))}   # WK-249 fix pass: + the striker seat

## WK-249 fix pass (F-gate BUG-1; read by InputBot every physics frame): the CPU KICK TAKER's inputs, {} unless this stage is a KICK
## (only ever with Tuning.wk249_kick_rule ON), Tuning.wk249_bot_kick, `bot_player` is its striker, the ball is live and untouched and
## its clock is under Tuning.wk249_bot_kick_s. {stage, t (ball clock), ball, vel, g (the ball's gravity now, hang included), g_full
## (after a touch), br (ball radius), goal (enemy goal centre), goal_r / own_r (the enemy / own goal zone rects: a ball centre inside
## = a goal), rects (the court's platform rects), court (bounds)}. Where the bot flies is InputBot's (_wk249_kick); this only reads.
func wk249_kick_plan(runner, bot_player) -> Dictionary:   # WK-249
	if not bool(_wk249_stage.get("kick", false)) or not Tuning.wk249_bot_kick or not is_instance_valid(_ball) or not _ball.live:
		return {}
	if float(_wk249_stage["first_touch_t"]) >= 0.0 or runner.players.find(bot_player) != int(_wk249_stage["striker_idx"]):
		return {}
	var t: float = _ball.ball_clock()
	if t > Tuning.wk249_bot_kick_s:
		return {}
	var idx: int = int(_wk249_stage["striker_idx"])
	if idx < 0 or idx >= _teams.size():
		return {}
	var team: int = int(_teams[idx])
	var st: int = int(runner.stage_index)
	if int(_wk249_kick_geo.get("stage", -1)) != st or int(_wk249_kick_geo.get("team", -1)) != team:   # once per stage: the court
		_wk249_kick_geo = {"stage": st, "team": team, "goal": Vector2.INF, "goal_r": Rect2(), "own_r": Rect2(),
			"rects": runner.get("_platform_rects") if runner.get("_platform_rects") is Array else [], "court": runner.bounds}
		for z in runner.get_tree().get_nodes_in_group("goal_zone"):
			var zr := Rect2((z as Node2D).global_position - Vector2(float(z.w), float(z.h)) * 0.5, Vector2(float(z.w), float(z.h)))
			if int(z.team) != team:
				_wk249_kick_geo["goal"] = (z as Node2D).global_position
				_wk249_kick_geo["goal_r"] = zr
			else:
				_wk249_kick_geo["own_r"] = zr
	if _wk249_kick_geo["goal"] == Vector2.INF:
		return {}
	var bp: Vector2 = _ball.global_position
	var hang: bool = float(_ball.get("_hang_t")) >= 0.0
	var gf: Vector2 = GravityField.get_gravity_at(bp) * float(_ball.gravity_mult)
	return {"stage": st, "t": t, "ball": bp, "vel": _ball.linear_velocity, "g": gf * (float(_ball.get("_hang_mult")) if hang else 1.0),
		"g_full": gf, "br": float(_ball.radius), "max_speed": float(_ball.max_speed), "goal": _wk249_kick_geo["goal"],
		"goal_r": _wk249_kick_geo["goal_r"], "own_r": _wk249_kick_geo["own_r"], "rects": _wk249_kick_geo["rects"],
		"court": _wk249_kick_geo["court"]}

# ------------------------------------------------------------------ WK-249 v2 THE WALL (spec §A/B part 1 designer ruling R3)

## WK-249 v2: is THE WALL possible this stage? Rule ON, wk249_bot_wall ON, Rocketball, a KICK stage (never SHOWDOWN / OFF / legacy).
func _wk249_wall_on() -> bool:   # WK-249
	return int(Tuning.wk249_kick_rule) != 0 and int(Tuning.wk249_bot_wall) != 0 and _sport == "soccer" \
		and bool(_wk249_stage.get("kick", false)) and is_instance_valid(_ball)

## WK-249 v2 (R3.1, once per KICK stage, on the first bot query, i.e. during the countdown with every goat on its placed slot): the
## SCORING team's CPU that takes the chaser role at GO walls. The chaser = the brain's own rule: rank 0 by ball distance among the
## team (humans counted), the WK-108b sticky keeper left out (non-sticky: its rank > 0 mates keep goal in the kickoff window). A human
## chaser or no member -> nobody walls. P_wall = the court's kick_slots.wall (team-0 orientation, mirrored) else O + wall_px x
## unit(M - O), O = ball spot lifted wk249_bot_wall_lift_px, M = the team's own mouth centre; validated like a striker spot (stepping
## toward the CPU's slot). No clear point -> no wall + the G6 warning.
func _wk249_wall_resolve(runner) -> void:   # WK-249
	if bool(_wk249_stage["wall_resolved"]):
		return
	_wk249_stage["wall_resolved"] = true
	var t: int = 1 - int(_wk249_stage["receiving_team"])   # the scoring team defends this KICK
	_wk249_stage["wall_team"] = t
	if t < 0 or t > 1:
		_wk249_stage["wall_none"] = "no_team"
		return
	var ball_pos: Vector2 = _ball.global_position
	var sticky: bool = Tuning.wk108b_sticky_keeper and wk108_bots and _sport == "soccer"
	if sticky:
		_wk108b_keeper_update(runner, t, ball_pos)   # the same update the brain runs on this frame (positions are frozen pre-GO)
	var chaser: int = -1
	for j in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[j]
		if int(_teams[j]) != t or not is_instance_valid(p) or p.is_dead():
			continue
		if sticky and int(_wk108b_keeper[t]) == j:
			continue
		var rk: int = _wk108b_rank(runner, j, t, ball_pos) if sticky else _ball_chase_rank(runner, j, t, ball_pos)
		if rk == 0:
			chaser = j
			break
	if chaser < 0:
		_wk249_stage["wall_none"] = "no_chaser"
		return
	if not _wk108b_is_bot(runner.players[chaser]):
		_wk249_stage["wall_none"] = "human_chaser"
		return
	var cpu = runner.players[chaser]
	var home: Vector2 = (cpu as Node2D).global_position   # its placed slot (the validator steps toward it, as for strikers)
	var rv: Variant = cpu.get("_radius")
	var r: float = float(rv) if rv != null else BOT_BODY_RADIUS
	var spot_v: Variant = _wk249_stage.get("ball_spot", null)
	var spot: Vector2 = (spot_v as Vector2) if spot_v is Vector2 else (_kickoff["ball"] as Vector2)
	var ks: Dictionary = _kickoff.get("kick_slots", {})
	var pw := Vector2.INF
	if ks.has("wall"):
		pw = ks["wall"]
		if t == 1:
			pw.x = 2.0 * spot.x - pw.x
	else:
		var m: Vector2 = _wk249_mouth(runner, t, spot)
		var o: Vector2 = spot + Vector2(0.0, -Tuning.wk249_bot_wall_lift_px)
		if m != Vector2.INF and (m - o).length() > 1.0:
			pw = o + (m - o).normalized() * Tuning.wk249_bot_wall_px
	var res: Dictionary = _wk249_resolve(runner, pw, home, r, spot) if pw != Vector2.INF else {"pos": home, "steps": 0, "ok": false}
	_wk249_stage["wall_spot"] = pw if pw != Vector2.INF else null
	_wk249_stage["wall_steps"] = int(res["steps"])
	if not bool(res["ok"]):
		_wk249_stage["wall_fallback"] = true
		_wk249_stage["wall_none"] = "no_point"
		push_warning("WK-249: no clear wall point %s" % _arena_path)
		print("WK-249: stage %d WALL none (no clear wall point) team %d cpu %d" % [int(runner.stage_index), t, chaser])
		return
	_wk249_stage["wall_idx"] = chaser
	_wk249_stage["wall_pos"] = res["pos"]
	var wp: Vector2 = res["pos"]
	print("WK-249: stage %d WALL team %d cpu %d at (%.0f, %.0f) steps %d" % [int(runner.stage_index), t, chaser, wp.x, wp.y,
		int(res["steps"])])   # WK-249 v2 smoke line

## WK-249 v2: team t's own mouth centre (net_mouth_x, else the zone edge on the court side; y = mid of net top / bottom, else the
## zone centre), or INF. The previous level's zones (queued for free on the reload frame) are skipped.
func _wk249_mouth(runner, t: int, ball: Vector2) -> Vector2:   # WK-249
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if int(z.team) != t or _wk249_stale(runner, z as Node):
			continue
		var zp: Vector2 = (z as Node2D).global_position
		var md: float = signf(ball.x - zp.x) if absf(ball.x - zp.x) > 0.5 else 1.0
		var mx: float = float(z.get("net_mouth_x"))
		if is_nan(mx):
			mx = zp.x + md * float(z.w) * 0.5
		var ty: float = float(z.get("net_top_y"))
		var by: float = float(z.get("net_bottom_y"))
		var y: float = (ty + by) * 0.5 if not is_nan(ty) and not is_nan(by) else zp.y
		return Vector2(mx, y)
	return Vector2.INF

## WK-249 v2 (R3.3): is the wall order live for `bot_player`? From the countdown (pre-polled like every CPU) until the first touch by
## anyone or wk249_bot_wall_max_s of ball clock after GO. InputBot asks every frame and re-decides on the frame the answer changes, so
## the order never outlives the touch by more than a frame (G7). Rule 0: false before any bookkeeping (the OFF arm is untouched).
func wk249_wall_active(runner, bot_player) -> bool:   # WK-249
	if not _wk249_wall_on():
		return false
	_wk249_wall_resolve(runner)
	var idx: int = int(_wk249_stage["wall_idx"])
	if idx < 0 or runner.players.find(bot_player) != idx:
		return false
	var live: bool = str(_wk249_stage["wall_end_reason"]) == "" and float(_wk249_stage["first_touch_t"]) < 0.0
	if live:
		_wk249_wall_timeout_check()
		live = str(_wk249_stage["wall_end_reason"]) == ""
	var t: float = _ball.ball_clock() if _ball.live else 0.0
	if live:
		_wk249_stage["wall_seen_frame"] = Engine.get_physics_frames()
		_wk249_stage["wall_seen_t"] = t
	elif int(_wk249_stage["wall_release_frame"]) < 0:   # the wall CPU's first frame without the order (its brain re-decides now)
		_wk249_stage["wall_release_frame"] = Engine.get_physics_frames()
		_wk249_stage["wall_release_t"] = t
	return live

## WK-249 v2: P_wall while the order is live for `bot_player` (bot_objective's first look), else null.
func _wk249_wall_objective(runner, bot_player) -> Variant:   # WK-249
	if not _wk249_wall_on() or not wk249_wall_active(runner, bot_player):
		return null
	var idx: int = int(_wk249_stage["wall_idx"])
	wk108b_role[idx] = "wall"   # QA telemetry (the recorder's per-touch role)
	_wk249_stage["wall_uses"] = int(_wk249_stage["wall_uses"]) + 1
	return _wk249_stage["wall_pos"]

## WK-249 v2: the order's timeout (ball clock >= wk249_bot_wall_max_s after GO, untouched). Bookkeeping only.
func _wk249_wall_timeout_check() -> void:   # WK-249
	if str(_wk249_stage.get("wall_end_reason", "")) != "" or float(_wk249_stage["first_touch_t"]) >= 0.0:
		return
	if is_instance_valid(_ball) and _ball.live and _ball.ball_clock() >= Tuning.wk249_bot_wall_max_s:
		_wk249_stage["wall_end_t"] = Tuning.wk249_bot_wall_max_s
		_wk249_stage["wall_end_reason"] = "timeout"

## WK-249 v2 (_wk249_touch, the stage's first live touch at ball clock t): end a live wall order ("touch"; "timeout" if it had already
## run out) and log the wall CPU's distance to P_wall (R13). Nothing when this stage has no wall CPU.
func _wk249_wall_on_first_touch(t: float) -> void:   # WK-249
	var idx: int = int(_wk249_stage.get("wall_idx", -1))
	if idx < 0:
		return
	if str(_wk249_stage["wall_end_reason"]) == "":
		var late: bool = t >= Tuning.wk249_bot_wall_max_s
		_wk249_stage["wall_end_t"] = Tuning.wk249_bot_wall_max_s if late else t
		_wk249_stage["wall_end_reason"] = "timeout" if late else "touch"
	var runner = _ko_runner
	if runner != null and is_instance_valid(runner) and idx < runner.players.size() and is_instance_valid(runner.players[idx]):
		_wk249_stage["wall_dist_at_first_touch"] = snappedf((runner.players[idx] as Node2D).global_position.distance_to(
			_wk249_stage["wall_pos"] as Vector2), 0.1)

## WK-249 QA hook (gbplay eval / A/B rig): the switch, this stage's row, every row this match, and a running summary over stages >= 2
## (spec §4.1 drops stage 1 from every bar). Copies; nothing here is read by decisions.
func wk249_state() -> Dictionary:   # WK-249
	var cur: Array = _wk249_rows(_wk249_log)   # WK-249 fix pass: [rows, summary] (shared with the archived match below)
	var prev: Array = _wk249_rows(_wk249_prev_log)   # WK-249 fix pass
	return {"rule": int(Tuning.wk249_kick_rule), "stage": _wk249_stage.duplicate(), "log": cur[0], "summary": cur[1],
		"bag": _wk249_bag.duplicate(), "last": _wk249_id(_wk249_last) if _wk249_last >= 0 else "",
		"receives": _wk249_receives.duplicate(), "prev_log": prev[0], "prev_summary": prev[1]}   # WK-249 fix pass: + the previous match

## WK-249 QA: copies of `log`'s rows and their summary over stages >= 2 ([rows, summary]).
func _wk249_rows(log: Array) -> Array:   # WK-249
	var rows: Array = []
	var sm := {"stages": 0, "kicks": 0, "touched": 0, "pileups": 0, "goals": 0, "instant_goals": 0, "kick_goals": 0,
		"receiving_scored": 0, "fallbacks": 0, "by_mode": {}, "clatters": 0, "walls": 0, "wall_fallbacks": 0, "wall_touch": 0,
		"wall_timeout": 0, "wall_none": {}}   # WK-249 v2
	for r in log:
		var row: Dictionary = (r as Dictionary).duplicate()
		rows.append(row)
		if int(row["stage"]) < 2:
			continue
		sm["stages"] = int(sm["stages"]) + 1
		var bm: Dictionary = sm["by_mode"]
		bm[str(row["kick_mode"])] = int(bm.get(str(row["kick_mode"]), 0)) + 1
		if bool(row["kick"]):
			sm["kicks"] = int(sm["kicks"]) + 1
			if str(row["fallback"]) != "":
				sm["fallbacks"] = int(sm["fallbacks"]) + 1
		if int(row["first_touch_team"]) >= 0:
			sm["touched"] = int(sm["touched"]) + 1
			if bool(row["pileup"]):
				sm["pileups"] = int(sm["pileups"]) + 1
			if bool(row.get("clatter", false)):   # WK-249 v2 K1'
				sm["clatters"] = int(sm["clatters"]) + 1
		if int(row.get("wall_idx", -1)) >= 0:   # WK-249 v2 THE WALL
			sm["walls"] = int(sm["walls"]) + 1
			var why: String = str(row.get("wall_end_reason", ""))
			if why == "touch" or why == "timeout":
				sm["wall_" + why] = int(sm["wall_" + why]) + 1
		if bool(row.get("wall_fallback", false)):   # WK-249 v2 G6
			sm["wall_fallbacks"] = int(sm["wall_fallbacks"]) + 1
		if str(row.get("wall_none", "")) != "":   # WK-249 v2: why a KICK had no wall (no_chaser / human_chaser / no_point)
			var wn: Dictionary = sm["wall_none"]
			wn[str(row["wall_none"])] = int(wn.get(str(row["wall_none"]), 0)) + 1
		if int(row["scoring_team"]) >= 0:
			sm["goals"] = int(sm["goals"]) + 1
			if bool(row["instant_goal"]):
				sm["instant_goals"] = int(sm["instant_goals"]) + 1
			if bool(row["kick"]):
				sm["kick_goals"] = int(sm["kick_goals"]) + 1
				if bool(row["receiving_scored"]):
					sm["receiving_scored"] = int(sm["receiving_scored"]) + 1
	return [rows, sm]

# ------------------------------------------------------------------ WK-116 PRESSURE NETS (spec §4 / §10.1)

## on_stage_ready: one PressureNets per soccer stage while Tuning.sports_pressure_rule != 0 and the RULES row is ON (latched
## per stage, like the gates).
func _pressure_on() -> bool:   # WK-116
	return _sport == "soccer" and int(Tuning.sports_pressure_rule) != 0 and _pressure_rules_on

func _spawn_pressure(runner) -> void:
	_pressure = null
	if not _pressure_on() or not is_instance_valid(_ball):   # WK-116
		return
	var pn: Node2D = PRESSURE_SCRIPT.new() as Node2D
	pn.name = "PressureNets"
	runner._level_root.add_child(pn)   # freed with the level on the next kickoff reload (= the reset)
	pn.call("setup", runner, self, _ball, _pressure_override)
	_pressure = pn

## Court JSON "pressure_max_grow_px" (spec §4.3.3): optional cap on a mouth's total growth. -1 = absent.
func _read_pressure_override(path: String) -> float:
	if not FileAccess.file_exists(path):
		return -1.0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return -1.0
	return float((parsed as Dictionary).get("pressure_max_grow_px", -1.0))

## QA (spec §11): this stage's pressure telemetry, {"rule": 0} when the rule is off / not soccer.
func pressure_stats() -> Dictionary:
	if _pressure == null or not is_instance_valid(_pressure):
		return {"rule": 0}
	return _pressure.call("stats")

# ------------------------------------------------------------------ WK-111 (SP-09) match stats + end framing

## The stat dict of player `idx` (created on first use).
func _ps(idx: int) -> Dictionary:
	if not _pstats.has(idx):
		_pstats[idx] = {"goals": 0, "assists": 0, "own_goals": 0, "saves": 0, "touches": 0, "power": 0}
	return _pstats[idx]

## Ball.touched feed (bound with the runner in on_stage_ready): touches, power hits, saves.
func _on_ball_touched(p, is_power, runner) -> void:
	if runner == null or not is_instance_valid(runner):
		return
	var idx: int = runner.players.find(p)
	if idx < 0 or idx >= _teams.size():
		return
	var s := _ps(idx)
	s["touches"] = int(s["touches"]) + 1
	var tt: int = int(_teams[idx])   # WK-192
	if tt >= 0 and tt < 2:
		_team_last_touch[tt] = idx
	if bool(is_power):
		s["power"] = int(s["power"]) + 1
	_stage_touches += 1
	_wk135_touch_refuel(p)   # WK-135 S1
	_kickoff_touch(int(_teams[idx]), idx)   # WK-131 H3 (WK-201c: + the toucher for lift_idx)
	_wk249_touch(int(_teams[idx]), idx, bool(is_power))   # WK-249 H5 QA: first-touch team / power, the other team's first touch
	_wk230_idle_t = 0.0   # WK-230: any goat touch makes the ball live again
	_wk230b_touch(runner, idx)   # WK-230b: a touch ends every claim (a pounce that lands is logged as a hit)
	_wk230b_reset()   # WK-230b: a touched ball is live; the settle window starts again
	_wk230_anchor = Vector2.INF   # WK-230
	_wk230_fetcher = [-1, -1]   # WK-230
	if _sport != "soccer" or not is_instance_valid(_ball):
		return
	var tl: Array = _ball.touch_log()
	if tl.is_empty():
		return
	var e: Dictionary = tl.back()
	if _is_save(runner, e, int(_teams[idx])):
		s["saves"] = int(s["saves"]) + 1
		_last_save = {"idx": idx, "t": float(e.get("t", 0.0))}

## WK-135 S1/S3 (spec wk135 §4.3): an accepted live touch refuels the toucher by Tuning.ball_touch_fuel() through
## Player.grant_fuel (stun gate + telemetry live there), at most once per player per Tuning.sports_touch_fuel_cd of ball
## clock. A stunned touch pays nothing and does not start the cooldown. The ball clock restarts each stage, so is the map.  # WK-135
func _wk135_touch_refuel(p) -> void:  # WK-135
	var amt: float = Tuning.ball_touch_fuel()  # WK-135
	if amt <= 0.0 or not is_instance_valid(_ball) or not (p is Player):  # WK-135
		return  # WK-135
	var now: float = _ball.ball_clock()  # WK-135
	var pid: int = p.get_instance_id()  # WK-135
	if _wk135_fuel_t.has(pid) and now - float(_wk135_fuel_t[pid]) < Tuning.sports_touch_fuel_cd - 0.0001:  # WK-135
		p.wk135_count("ball_fuel_blocked_cd")  # WK-135
		return  # WK-135
	var stunned: bool = p.in_hitstun()  # WK-135 S2: a dry touch (grant_fuel pays 0 and counts it) consumes no cooldown
	p.grant_fuel(amt, &"ball")  # WK-135
	if not stunned:  # WK-135
		_wk135_fuel_t[pid] = now  # WK-135

## WK-111 save rule (see STAT_SAVE_*): the ball was a shot at `team`'s own goal and this touch turned it away.
func _is_save(runner, e: Dictionary, team: int) -> bool:
	var g: Vector2 = _own_goal_center(runner, team)
	if g == Vector2.INF:
		return false
	var pos: Vector2 = e.get("pos", g)
	var vin: Vector2 = e.get("vin", Vector2.ZERO)
	var vout: Vector2 = e.get("vout", Vector2.ZERO)
	var d: Vector2 = g - pos
	var dist: float = d.length()
	if dist < 1.0:
		return false
	var dir: Vector2 = d / dist
	var tin: float = vin.dot(dir)
	if tin < STAT_SAVE_SPEED or dist / tin > STAT_SAVE_TIME:
		return false
	var cone: float = deg_to_rad(STAT_SAVE_CONE_DEG)
	if absf(vin.angle_to(d)) > cone:
		return false
	return vout.dot(dir) < tin * STAT_SAVE_KEEP or absf(vout.angle_to(d)) > cone

## WK-111: book the goal just credited by _credit_goal (goals / assists / own goals), the rally, and revoke a save
## the conceding team made moments before it went in anyway.
func _record_goal_stats(scoring: int) -> void:
	var si: int = int(_last_goal.get("scorer_idx", -1))
	if si >= 0:
		var s := _ps(si)
		if bool(_last_goal.get("own_goal", false)):
			s["own_goals"] = int(s["own_goals"]) + 1
		else:
			s["goals"] = int(s["goals"]) + 1
	if (si < 0 or bool(_last_goal.get("own_goal", false))) and scoring >= 0 and scoring < 2:
		_uncredited[scoring] = int(_uncredited[scoring]) + 1   # WK-192: the card's OPPONENT ERRORS row
	var ai: int = int(_last_goal.get("assist_idx", -1))
	if ai >= 0:
		var a := _ps(ai)
		a["assists"] = int(a["assists"]) + 1
	var goal_t: float = _ball.ball_clock() if is_instance_valid(_ball) else 0.0
	if not _last_save.is_empty():
		var sv: int = int(_last_save["idx"])
		if sv < _teams.size() and int(_teams[sv]) == 1 - scoring \
				and goal_t - float(_last_save["t"]) <= STAT_SAVE_REVOKE:
			var ss := _ps(sv)
			ss["saves"] = maxi(0, int(ss["saves"]) - 1)
		_last_save = {}
	if _longest_rally.is_empty() or goal_t > float(_longest_rally["secs"]):
		_longest_rally = {"secs": goal_t, "touches": _stage_touches}

## WK-111 rating behind the MVP pick (MVP_POINTS).
func _rating(s: Dictionary) -> int:
	var r := 0
	for k in MVP_POINTS.keys():
		r += int(s.get(k, 0)) * int(MVP_POINTS[k])
	return r

## The winning team (0/1) by score; -1 while level (only meaningful at MATCH_END).
func winning_team() -> int:
	if int(_team_scores[0]) == int(_team_scores[1]):
		return -1
	return 0 if int(_team_scores[0]) > int(_team_scores[1]) else 1

## WK-111: everything the sports end screen shows. One row per player:
##   {idx, team, name, sub, color, skin, human, goals, assists, own_goals, saves, touches, power, rating}
## mvp = player index of the best rating on the winning team (ties: more goals, then lower index); -1 if none.
## longest_rally = {secs, touches} ({} if no goal). winning_goal = the last goal's credit (WK-106 _last_goal).
## uncredited = [a, b] (WK-192): per team, score - the team's credited goals (opponent own goals, untouched rallies).
func match_stats(runner) -> Dictionary:
	var win: int = winning_team()
	var rows: Array = []
	var mvp: int = -1
	var mvp_r: int = -2147483647
	var mvp_g: int = -1
	for i in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[i]
		var s: Dictionary = _ps(i).duplicate()
		s["idx"] = i
		s["team"] = int(_teams[i])
		s["name"] = str(runner.player_name(i))
		s["sub"] = str(runner.player_subtag(i))
		s["color"] = runner.player_color(i)
		s["skin"] = str(p.skin) if is_instance_valid(p) else str(TEAM_SKINS[int(_teams[i])][0])
		s["human"] = bool(runner.is_human_player(i))
		s["rating"] = _rating(s)
		rows.append(s)
		if int(_teams[i]) == win:
			var r: int = int(s["rating"])
			var g: int = int(s["goals"])
			if r > mvp_r or (r == mvp_r and g > mvp_g):
				mvp = i
				mvp_r = r
				mvp_g = g
	# WK-192: each team's points no player of theirs was credited with. Derived from the score itself (score minus the
	# team's credited goals) so the card sums by construction; the booked count must agree (a mismatch = a credit bug).
	var unc: Array = [0, 0]
	for t in range(2):
		var credited := 0
		for r in rows:
			if int((r as Dictionary)["team"]) == t:
				credited += int((r as Dictionary)["goals"])
		unc[t] = maxi(0, int(_team_scores[t]) - credited)
		if int(unc[t]) != int(_uncredited[t]):
			push_warning("WK-192: team %d uncredited %d != booked %d (score %d, credited %d)" % [t, int(unc[t]),
				int(_uncredited[t]), int(_team_scores[t]), credited])
	return {
		"sport": _sport,
		"mode_name": display_name(),
		"scores": [int(_team_scores[0]), int(_team_scores[1])],
		"win_team": win,
		"team_names": TEAM_NAMES.duplicate(),
		"team_colors": TEAM_COLORS.duplicate(),
		"rows": rows,
		"mvp": mvp,
		"longest_rally": _longest_rally.duplicate(),
		"winning_goal": _last_goal.duplicate(),
		"goal_word": goal_word(),
		"uncredited": unc,                       # WK-192: [team0, team1] -> the OPPONENT ERRORS rows
		"uncredited_label": UNCREDITED_LABEL,    # WK-192
	}

## WK-111 (SP-09): match-end presentation in the world. Frames the WINNING TEAM (bounding box of its goats + pad,
## zoom <= END_FRAME_MAX_ZOOM, the view clamped inside the court so it never shows void) instead of the runner's
## 1.1 punch-zoom on one representative goat (which landed on goal pillars / void), and every winner does the win
## pop (the runner only pops the representative). Called by SportsHUD.show_match_end, right after the runner's own
## punch-zoom set_frame — this replaces that target. Returns the frame {center, zoom} ({} if nothing to frame).
func present_match_end(runner) -> Dictionary:
	var win: int = winning_team()
	if win < 0:
		return {}
	var box := Rect2()
	var have := false
	var rep: int = _teams.find(win)   # the runner already popped this one (match_winner's first-of-team rule)
	for i in range(mini(runner.players.size(), _teams.size())):
		if int(_teams[i]) != win:
			continue
		var p = runner.players[i]
		if not is_instance_valid(p) or p.is_dead():
			continue
		if i != rep and p.has_method("play_win_pop"):
			p.play_win_pop()
		var at: Vector2 = p.global_position
		if have:
			box = box.expand(at)
		else:
			box = Rect2(at, Vector2.ZERO)
			have = true
	if not have:
		return {}
	# clamp inside the painted court (the level's play rect), not runner.bounds: bounds runs past the court art into
	# the enclosed-drum housing, so a bounds-clamped frame on a corner winner showed that flat void (Dropshot beach)
	var b: Rect2 = runner.bounds
	var sr: Variant = runner.get("_stage_rect")
	if sr is Rect2 and (sr as Rect2).size.x > 1.0 and (sr as Rect2).size.y > 1.0:
		b = sr
	var want: Rect2 = box.grow_individual(END_FRAME_PAD.x, END_FRAME_PAD.y, END_FRAME_PAD.x, END_FRAME_PAD.y)
	# floor = the zoom at which the view just COVERS the court on both axes (so no void either way)
	var cover_z: float = maxf(1920.0 / maxf(b.size.x, 1.0), 1080.0 / maxf(b.size.y, 1.0))
	var z: float = minf(1920.0 / maxf(want.size.x, 1.0), 1080.0 / maxf(want.size.y, 1.0))
	z = clampf(z, minf(cover_z, END_FRAME_MAX_ZOOM), END_FRAME_MAX_ZOOM)
	var half := Vector2(960.0, 540.0) / z
	var c: Vector2 = want.get_center()
	c.x = b.get_center().x if half.x * 2.0 >= b.size.x else clampf(c.x, b.position.x + half.x, b.end.x - half.x)
	c.y = b.get_center().y if half.y * 2.0 >= b.size.y else clampf(c.y, b.position.y + half.y, b.end.y - half.y)
	if runner.get("_camera") != null:
		runner._camera.set_frame(c, z)
	return {"center": c, "zoom": z}

## WK-15 (CC-11.1 / D-13): the stage-1 goal chip above the controls legend — the sport's one-line rule.
func goal_line(runner) -> String:
	if _sport == "dropshot":
		return "SMASH IT INTO THEIR FLOOR  ·  DON'T LET IT DROP  ·  FIRST TO %d" % _goal_cap   # WK-205b: invade copy (spec §5.1)
	if _gates_rule_on() and runner != null and int(runner.stage_index) == 1:   # WK-131 H6: stage 1 teaches the gates
		return _gate_rule_row()
	return _goal_line_normal()

func _goal_line_normal() -> String:
	return "HEADBUTT THE BALL INTO THEIR GOAL  ·  FIRST TO %d" % _goal_cap

## The score exclamation ("GOAL!" for soccer, "POINT!" for DROPSHOT). Read by the HUD flash too.
func goal_word() -> String:
	return "POINT!" if _sport == "dropshot" else "GOAL!"

## Bot SPORTS objective (the load-bearing fix): steer the bot to a point that lets it hit the BALL
## toward its ENEMY goal. Approach the ball from the side AWAY from the enemy goal; once basically on
## the ball, aim THROUGH it toward the goal so the boosting contact drives it goalward. Returns a world
## Vector2 the bot flies to via its existing movement, or null (no ball yet) -> bot uses its default path.
func bot_objective(runner, bot_player) -> Variant:
	var wall: Variant = _wk249_wall_objective(runner, bot_player)   # WK-249 v2 THE WALL (null at once unless rule ON + wall + a KICK stage
	if wall is Vector2:   # and I am its wall CPU with the order live): fly to P_wall with the normal movement / pathing
		return wall   # WK-249 v2 (validated point: no ceiling re-clamp)
	var target: Variant = _bot_objective_raw(runner, bot_player)
	var wk230_f: bool = _wk230_fetch_team(runner, bot_player) >= 0 or _wk230b_claim_team(runner, bot_player) >= 0   # WK-230 (WK-230b: + a claimer)
	if wk108_bots and wk108_enclosed and target is Vector2 and not wk230_f:   # WK-230: a fetch goes to the ball, wherever it rests (WK-230b: so does a claim)
		target = _below_ceiling(runner, target)
	if Tuning.wk108b_dropshot_side and _sport == "dropshot" and target is Vector2 \
			and not _wk205_chaser_free(runner, bot_player):   # WK-108b K5 (WK-205b: not for the rank-0 chaser)
		target = _wk108b_dropshot_target(runner, bot_player, target)   # WK-108b
	elif Tuning.wk205_chaser_crosses and Tuning.wk205c_s1_enemy_strike and _sport == "dropshot" and target is Vector2:   # WK-205c S1
		target = _wk205c_s1_target(runner, bot_player, target)   # WK-205c S1: a free goat lines up over THEIR floor, not its own
	if _sport == "dropshot":   # WK-205c probe (QA telemetry; T2 lag: this call IS the objective re-plan)
		_wk205c_planned(runner, bot_player, target)   # WK-205c
	return target

## WK-108: never send a bot to a point tucked under the court ceiling or a mid-court block: probe up from the
## target and keep it BOT_CEILING_CLEAR below the first surface (the ball can sit up there; the bot waits under it).
func _below_ceiling(runner, p: Vector2) -> Vector2:
	var q := PhysicsRayQueryParameters2D.create(p, p + Vector2.UP * BOT_CEILING_CLEAR, Player.MASK_SURFACES)
	var hit: Dictionary = runner.get_world_2d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return p
	return Vector2(p.x, maxf(p.y, (hit["position"] as Vector2).y + BOT_CEILING_CLEAR))

func _bot_objective_raw(runner, bot_player) -> Variant:
	if not is_instance_valid(_ball):
		return null
	var idx: int = runner.players.find(bot_player)
	if idx < 0 or idx >= _teams.size():
		return null
	var my_team: int = int(_teams[idx])
	var enemy_goal: Vector2 = _enemy_goal_center(runner, my_team)
	if enemy_goal == Vector2.INF:
		return null
	var ball_pos: Vector2 = _ball.global_position
	# TEAM PLAY (crowding fix): only the teammate NEAREST the ball chases it; supporters hold a goal-side
	# cover point on their own half. Rank counts human teammates too (distance-to-ball, index tiebreak),
	# so a bot yields the ball to a nearer human instead of piling on.
	# WK-108b K1: one sticky keeper per team. The designated keeper keeps goal whatever its ball distance; its teammate
	# ranks as if the keeper were not there (so it stays the chaser instead of both swapping on every challenge).
	if my_team >= 0 and my_team < 2 and int(_wk230b_claim[my_team]) == idx and int(_wk230b_cs[my_team]) != WK230B_FETCH:   # WK-230b: my
		wk108b_role[idx] = WK230B_ROLE[int(_wk230b_cs[my_team])]   # WK-230b: team's claim on a surface-resting ball (perch and pounce;
		return (_wk230b_plan[my_team] as Dictionary).get("p", ball_pos)   # WK-230b: InputBot flies the plan per frame)
	if my_team >= 0 and my_team < 2 and int(_wk230_fetcher[my_team]) == idx:   # WK-230: I am my team's dead-ball fetcher (rule ON only)
		wk108b_role[idx] = "fetch"   # WK-230
		wk230_fetch_ticks += 1   # WK-230
		wk230_last_target = _wk230_fetch_target(runner, my_team, bot_player, ball_pos)   # WK-230
		return wk230_last_target   # WK-230
	var wk230_mate: bool = my_team >= 0 and my_team < 2 and (int(_wk230_fetcher[my_team]) >= 0 or int(_wk230b_claim[my_team]) >= 0)   # WK-230 (not me: that returned above; WK-230b: + a claim)
	var sticky: bool = Tuning.wk108b_sticky_keeper and wk108_bots and _sport == "soccer"   # WK-108b
	if sticky and _wk108b_keeper_update(runner, my_team, ball_pos) == idx:   # WK-108b
		return _wk108b_keeper_target(runner, idx, my_team, bot_player, ball_pos)   # WK-108b
	var rank: int = _wk108b_rank(runner, idx, my_team, ball_pos) if sticky else _ball_chase_rank(runner, idx, my_team, ball_pos)   # WK-108b
	if wk230_mate:   # WK-230: my teammate is fetching the dead ball -> I support (never two of a team on it)
		rank = maxi(rank, 1)   # WK-230
	var level: int = _bot_level(bot_player)
	if rank > 0:
		# WK-108 (b) keeper / (c) far-post run; otherwise the PROTECTED goal-side cover point (SUPPORT_HOLD_FRAC)
		if wk108_bots and _sport == "soccer":
			var keep: Variant = _keeper_point(runner, my_team, bot_player, ball_pos)
			if keep is Vector2:
				wk108b_role[idx] = "keeper"   # WK-108b telemetry
				return keep
			if level >= BOT_CROSS_MIN_LEVEL:
				var run: Variant = _cross_run_point(runner, my_team, ball_pos)
				if run is Vector2:
					wk108b_role[idx] = "cross_run"   # WK-108b telemetry
					return run
		wk108b_role[idx] = "cover"   # WK-108b telemetry
		return _support_point(runner, my_team, ball_pos, rank)
	var to_goal: Vector2 = enemy_goal - ball_pos
	if to_goal.length() < 1.0:
		return ball_pos
	to_goal = to_goal.normalized()
	# The strike point behind the ball, on the side AWAY from the enemy goal.
	var behind: Vector2 = ball_pos - to_goal * BOT_APPROACH_OFFSET
	# Only DRIVE THROUGH when we are BOTH close AND actually behind the ball (on the away-from-goal
	# side): from_ball . (-to_goal) > 0 means the ball lies between us and the goal, so pushing through
	# it sends it goalward. This is the "earned goal" gate — a bot that is beside/in front of the ball
	# (within BOT_ON_BALL_DIST but on the wrong side) no longer swipes it sideways ("drift"); it first
	# flies to `behind` to line the shot up, then drives through. Symmetric for both teams.
	var from_ball: Vector2 = bot_player.global_position - ball_pos
	var close: bool = bot_player.global_position.distance_to(ball_pos) < BOT_ON_BALL_DIST
	var behind_ball: bool = from_ball.dot(-to_goal) > 0.0
	if close and behind_ball:
		# WK-108 (c): an L4+ chaser lined up behind the ball crosses to an unmarked teammate nearer the goal
		if wk108_bots and _sport == "soccer" and level >= BOT_CROSS_MIN_LEVEL:
			var mate: Variant = _cross_target(runner, idx, my_team, ball_pos, enemy_goal)
			if mate is Vector2:
				wk108b_role[idx] = "cross"   # WK-108b telemetry
				return ball_pos + ((mate as Vector2) - ball_pos).normalized() * BOT_DRIVE_THROUGH
		wk108b_role[idx] = "strike"   # WK-108b telemetry
		return ball_pos + to_goal * BOT_DRIVE_THROUGH
	# WK-108 (a): never fly THROUGH the ball to reach the strike point behind it
	if not wk108_bots:
		wk108b_role[idx] = "line_up"   # WK-108b telemetry
		return behind
	if _sport == "soccer" and not behind_ball:
		var back: Variant = _trackback_point(runner, my_team, ball_pos)
		if back is Vector2:
			if sticky and Tuning.wk108b_mouth_spacing:   # WK-108b K4
				back = _wk108b_space_from_keeper(runner, idx, my_team, back as Vector2)   # WK-108b
			wk108b_role[idx] = "trackback"   # WK-108b telemetry
			return _avoid_ball_waypoint(runner, bot_player.global_position, ball_pos, back, to_goal)
	wk108b_role[idx] = "line_up"   # WK-108b telemetry
	return _avoid_ball_waypoint(runner, bot_player.global_position, ball_pos, behind, to_goal)

## WK-108 (a): if the straight line from `me_pos` to `strike` passes within the clearance of the ball, return a
## waypoint beside the ball (perpendicular to the ball->goal line, over the top unless the ceiling is too close),
## else `strike`. Re-evaluated every bot decision, so the bot commits to `strike` the moment the line is clear.
func _avoid_ball_waypoint(runner, me_pos: Vector2, ball_pos: Vector2, strike: Vector2, to_goal: Vector2, lead: bool = true) -> Vector2:   # WK-230b: + lead
	var br: float = (_ball.radius if is_instance_valid(_ball) else Ball.BALL_RADIUS)
	var clear: float = BOT_AVOID_CLEAR_MULT * (br + BOT_BODY_RADIUS)
	# the ball keeps moving between my decisions: keep clear of where it IS and where it WILL BE, orbit the latter
	var pred: Vector2 = ball_pos + (_ball.linear_velocity if is_instance_valid(_ball) and lead else Vector2.ZERO) * BOT_BALL_LEAD   # WK-230b: lead false = no lead
	if _dist_to_segment(ball_pos, me_pos, strike) >= clear and _dist_to_segment(pred, me_pos, strike) >= clear:
		return strike
	ball_pos = pred
	# ORBIT the ball: step around a circle of radius clear*BOT_AVOID_ORBIT_MULT from my current bearing toward the
	# strike side, going over the top (unless the ceiling is too close), BOT_AVOID_STEP_DEG at a time. Each step's
	# chord stays outside the ball, so the line-up flight never touches it (a straight perpendicular waypoint
	# still clipped it: 13 of 19 own goals in a THE BOX A/B came from wrong-side chasers).
	var r: float = clear * BOT_AVOID_ORBIT_MULT
	var court: Rect2 = runner.bounds.grow(-BOT_CEILING_CLEAR)
	var a_me: float = (me_pos - ball_pos).angle()
	var a_to: float = (-to_goal).angle()
	var diff: float = wrapf(a_to - a_me, -PI, PI)
	var top_ok: bool = ball_pos.y - r >= court.position.y
	# the two ways round: +diff (short) or the long way; pick the one that passes over the top when allowed
	var mid_short: Vector2 = Vector2.from_angle(a_me + diff * 0.5)
	var dir_sign: float = signf(diff) if diff != 0.0 else 1.0
	if top_ok and mid_short.y > 0.0:
		dir_sign = -dir_sign       # the short way goes underneath: go round the top instead
	elif not top_ok and mid_short.y < 0.0:
		dir_sign = -dir_sign       # no room over the top: go underneath
	var step: float = deg_to_rad(BOT_AVOID_STEP_DEG)
	var wp: Vector2 = ball_pos + Vector2.from_angle(a_me + dir_sign * step) * r
	return Vector2(clampf(wp.x, court.position.x, court.end.x), clampf(wp.y, court.position.y, court.end.y))

## WK-108 track-back: if the ball is running at my goal, a goal-side point above its line (else null).
func _trackback_point(runner, my_team: int, ball_pos: Vector2) -> Variant:
	var own_goal: Vector2 = _own_goal_center(runner, my_team)
	if own_goal == Vector2.INF or not is_instance_valid(_ball):
		return null
	var to_own: Vector2 = own_goal - ball_pos
	if to_own.length() < 1.0 or _ball.linear_velocity.dot(to_own.normalized()) < BOT_TRACKBACK_SPEED:
		return null
	var box: Rect2 = runner.bounds.grow(-BOT_CEILING_CLEAR)
	var mouth := Vector2(clampf(own_goal.x, box.position.x, box.end.x), clampf(own_goal.y, box.position.y, box.end.y))
	var p: Vector2 = mouth.lerp(ball_pos, BOT_TRACKBACK_FRAC) + Vector2.UP * BOT_TRACKBACK_UP
	return Vector2(clampf(p.x, box.position.x, box.end.x), clampf(p.y, box.position.y, box.end.y))

static func _dist_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)

## WK-108 (b): the keeper hold / challenge point for a supporter, or null when the ball is not threatening.
## Threat = the ball inside my own third, or moving at my goal fast enough to reach it within the shot time.
func _keeper_point(runner, my_team: int, bot_player, ball_pos: Vector2) -> Variant:
	var own_goal: Vector2 = _own_goal_center(runner, my_team)
	var enemy_goal: Vector2 = _enemy_goal_center(runner, my_team)
	if own_goal == Vector2.INF or enemy_goal == Vector2.INF:
		return null
	var axis: float = enemy_goal.x - own_goal.x
	if absf(axis) < 1.0:
		return null
	var frac: float = (ball_pos.x - own_goal.x) / axis
	var bv: Vector2 = _ball.linear_velocity if is_instance_valid(_ball) else Vector2.ZERO
	var toward: float = -bv.x * signf(axis)                 # ball speed toward MY goal line
	var shot: bool = toward >= BOT_KEEPER_SHOT_SPEED and (ball_pos.x - own_goal.x) * signf(axis) / toward <= BOT_KEEPER_SHOT_TIME
	var kickoff: bool = float(runner.round_clock) < BOT_KICKOFF_KEEP_S
	if _gate_rule == 1 and not _gates.is_empty():   # WK-131 H5: keep goal around the open, not the (unscorable) first 3 s
		var open_in: float = gates_open_in()
		kickoff = open_in <= _wk108b_gate_lead() and open_in >= -BOT_GATE_KEEP_AFTER_S   # WK-108b K1b: lead knob (0 = 0.8 s)
	if frac > BOT_KEEPER_THIRD and not shot and not kickoff:
		return null
	var box: Rect2 = runner.bounds.grow(-SUPPORT_COURT_MARGIN)
	var mouth := Vector2(clampf(own_goal.x, box.position.x, box.end.x), clampf(own_goal.y, box.position.y, box.end.y))
	if ball_pos.distance_to(mouth) <= _wk108b_challenge() and not _wk230b_mate_claims(runner, my_team, bot_player):   # WK-108b K1: knob while sticky (else BOT_KEEPER_CHALLENGE) (WK-230b: not while a teammate claims the ball)
		# challenge: clear it AWAY from my goal (we come from the goal side, so driving through pushes it out)
		var away: Vector2 = (ball_pos - own_goal).normalized()
		return ball_pos + away * BOT_DRIVE_THROUGH
	if shot:
		# put the body on the ball's line, between it and the mouth
		return mouth.lerp(ball_pos, 0.25)
	return mouth

## WK-108 (c): an L4+ supporter's far-post run while the ball is in the attacking half (else null).
func _cross_run_point(runner, my_team: int, ball_pos: Vector2) -> Variant:
	var own_goal: Vector2 = _own_goal_center(runner, my_team)
	var enemy_goal: Vector2 = _enemy_goal_center(runner, my_team)
	if own_goal == Vector2.INF or enemy_goal == Vector2.INF:
		return null
	var axis: float = enemy_goal.x - own_goal.x
	if absf(axis) < 1.0 or (ball_pos.x - own_goal.x) / axis < BOT_CROSS_RUN_FRAC:
		return null
	var p: Vector2 = enemy_goal + Vector2(-signf(axis) * BOT_CROSS_POST_BACK, -BOT_CROSS_POST_UP)
	var box: Rect2 = runner.bounds.grow(-BOT_CEILING_CLEAR)
	return Vector2(clampf(p.x, box.position.x, box.end.x), clampf(p.y, box.position.y, box.end.y))

## WK-108 (c): the position of a teammate worth crossing to (nearer the enemy goal than the ball, goalward of it,
## unmarked), or null.
func _cross_target(runner, idx: int, my_team: int, ball_pos: Vector2, enemy_goal: Vector2) -> Variant:
	var to_goal: Vector2 = (enemy_goal - ball_pos).normalized()
	var ball_gd: float = ball_pos.distance_to(enemy_goal)
	for j in range(runner.players.size()):
		if j == idx or j >= _teams.size() or int(_teams[j]) != my_team:
			continue
		var m = runner.players[j]
		if not is_instance_valid(m) or m.is_dead():
			continue
		var mp: Vector2 = m.global_position
		if mp.distance_to(enemy_goal) >= ball_gd - 150.0:
			continue
		if (mp - ball_pos).normalized().dot(to_goal) < BOT_CROSS_GOALWARD:
			continue
		var marked := false
		for k in range(runner.players.size()):
			if k >= _teams.size() or int(_teams[k]) == my_team:
				continue
			var o = runner.players[k]
			if is_instance_valid(o) and not o.is_dead() and o.global_position.distance_to(mp) < BOT_CROSS_MARK_DIST:
				marked = true
				break
		if not marked:
			return mp
	return null

## The bot level of a player's InputBot provider (3 if unknown / human).
func _bot_level(p) -> int:
	if p == null or not is_instance_valid(p) or p.provider == null or not ("level" in p.provider):
		return 3
	return int(p.provider.level)

# ------------------------------------------------------------------ WK-108b sports bots round 2 (bot hooks only)

## WK-108b K1b: s before the gate open the kickoff keeper heads home (Tuning.wk108b_gate_return_lead; 0 = WK-131's 0.8 s).
func _wk108b_gate_lead() -> float:
	return Tuning.wk108b_gate_return_lead if Tuning.wk108b_gate_return_lead > 0.0 else BOT_GATE_RETURN_LEAD_S

## WK-108b K1: the keeper's challenge radius (Tuning.wk108b_keeper_challenge while the sticky keeper is on).
func _wk108b_challenge() -> float:
	if Tuning.wk108b_sticky_keeper and Tuning.wk108b_keeper_challenge > 0.0:
		return Tuning.wk108b_keeper_challenge
	return BOT_KEEPER_CHALLENGE

## WK-108b: the keeper's hold point (own goal centre clamped inside the court; same point _keeper_point holds).
func _wk108b_mouth(runner, team: int) -> Vector2:
	var own_goal: Vector2 = _own_goal_center(runner, team)
	if own_goal == Vector2.INF:
		return Vector2.INF
	var box: Rect2 = runner.bounds.grow(-SUPPORT_COURT_MARGIN)
	return Vector2(clampf(own_goal.x, box.position.x, box.end.x), clampf(own_goal.y, box.position.y, box.end.y))

## WK-108b: a player driven by a bot brain (humans never get a keeper designation forced on them).
func _wk108b_is_bot(p) -> bool:
	return p != null and is_instance_valid(p) and p.provider != null and p.provider.has_method("_mode_objective")

## WK-108b: is `team`'s goal under threat (the _keeper_point test: ball in own third (+ hyst), shot incoming, kickoff window)?
func _wk108b_threat(runner, team: int, ball_pos: Vector2, hyst: float) -> bool:
	var own_goal: Vector2 = _own_goal_center(runner, team)
	var enemy_goal: Vector2 = _enemy_goal_center(runner, team)
	if own_goal == Vector2.INF or enemy_goal == Vector2.INF:
		return false
	var axis: float = enemy_goal.x - own_goal.x
	if absf(axis) < 1.0:
		return false
	var frac: float = (ball_pos.x - own_goal.x) / axis
	if frac <= BOT_KEEPER_THIRD + hyst:
		return true
	var bv: Vector2 = _ball.linear_velocity if is_instance_valid(_ball) else Vector2.ZERO
	var toward: float = -bv.x * signf(axis)
	if frac <= Tuning.wk108b_keeper_early_frac and toward >= Tuning.wk108b_keeper_early_speed:
		return true   # early: the ball is in my half and coming my way -> get home before it reaches the third
	if toward >= BOT_KEEPER_SHOT_SPEED and (ball_pos.x - own_goal.x) * signf(axis) / toward <= BOT_KEEPER_SHOT_TIME:
		return true
	if _gate_rule == 1 and not _gates.is_empty():
		var open_in: float = gates_open_in()
		return open_in <= _wk108b_gate_lead() and open_in >= -BOT_GATE_KEEP_AFTER_S
	return float(runner.round_clock) < BOT_KICKOFF_KEEP_S

## WK-108b K1: update and return `team`'s sticky keeper (-1 none). Designated when a threat starts; released only after the
## threat has been gone Tuning.wk108b_keeper_release_s (third test widened by wk108b_keeper_third_hyst while held), or when
## the keeper dies / strays past wk108b_keeper_stray_px from its mouth.
func _wk108b_keeper_update(runner, team: int, ball_pos: Vector2) -> int:
	var k: int = int(_wk108b_keeper[team])
	var mouth: Vector2 = _wk108b_mouth(runner, team)
	if mouth == Vector2.INF:
		return -1
	if k >= 0:
		var kp = runner.players[k] if k < runner.players.size() else null
		if not _wk108b_is_bot(kp) or kp.is_dead() or int(_teams[k]) != team \
				or (kp as Node2D).global_position.distance_to(mouth) > Tuning.wk108b_keeper_stray_px:
			k = -1
	var threat: bool = _wk108b_threat(runner, team, ball_pos, Tuning.wk108b_keeper_third_hyst if k >= 0 else 0.0)
	if threat:
		_wk108b_calm_t[team] = -1.0
		if k < 0:
			k = _wk108b_pick_keeper(runner, team, mouth, ball_pos)
	elif k >= 0:
		var now: float = float(runner.round_clock)
		if float(_wk108b_calm_t[team]) < 0.0:
			_wk108b_calm_t[team] = now
		elif now - float(_wk108b_calm_t[team]) >= Tuning.wk108b_keeper_release_s:
			k = -1
	_wk108b_keeper[team] = k
	return k

## WK-108b K1: who keeps. All-bot team: the bot nearest its own mouth (usually goal-side, so nobody flies back past the
## ball). Team with a human: the bot keeps only while a human teammate is nearer the ball (the human is the chaser).
## A one-goat team never has a keeper (it must chase).
func _wk108b_pick_keeper(runner, team: int, mouth: Vector2, ball_pos: Vector2) -> int:
	var bots: Array = []
	var members := 0
	var has_human := false
	for j in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[j]
		if int(_teams[j]) != team or not is_instance_valid(p) or p.is_dead():
			continue
		members += 1
		if _wk108b_is_bot(p) and (p as Node2D).global_position.distance_to(mouth) <= Tuning.wk108b_keeper_stray_px:
			bots.append(j)   # a bot already beyond the stray radius is never designated (no 1500 px treks; WK-108 rank logic covers)
		else:
			has_human = true
	if members < 2 or bots.is_empty():
		return -1
	if has_human:
		for b in bots:
			if _ball_chase_rank(runner, int(b), team, ball_pos) > 0:
				return int(b)
		return -1
	var best := -1
	var best_d := INF
	for b in bots:
		var d: float = (runner.players[int(b)] as Node2D).global_position.distance_to(mouth)
		if d < best_d:
			best_d = d
			best = int(b)
	return best

## WK-108b K1: the designated keeper's target. A live threat -> the WK-108 keeper point (hold / block the shot line /
## challenge inside BOT_KEEPER_CHALLENGE); inside the release hysteresis -> hold the mouth. A keeper upfield of the ball
## (the ball between it and its goal) never flies through the ball: it orbits round to the goal side first.
func _wk108b_keeper_target(runner, idx: int, team: int, bot_player, ball_pos: Vector2) -> Vector2:
	var mouth: Vector2 = _wk108b_mouth(runner, team)
	var keep: Variant = _keeper_point(runner, team, bot_player, ball_pos)
	var t: Vector2 = (keep as Vector2) if keep is Vector2 else mouth
	wk108b_role[idx] = "keeper_s" if keep is Vector2 else "keeper_hold"
	var own_goal: Vector2 = _own_goal_center(runner, team)
	var enemy_goal: Vector2 = _enemy_goal_center(runner, team)
	var s: float = signf(enemy_goal.x - own_goal.x)
	var me_pos: Vector2 = (bot_player as Node2D).global_position
	if (me_pos.x - ball_pos.x) * s > BOT_BODY_RADIUS * 0.5:   # wrong side of the ball
		var to_goal: Vector2 = (enemy_goal - ball_pos).normalized()
		wk108b_role[idx] = "keeper_route"
		return _avoid_ball_waypoint(runner, me_pos, ball_pos, mouth, to_goal)
	return t

## WK-108b K1: chase rank with the team's sticky keeper left out (the outfield goat stays the chaser).
func _wk108b_rank(runner, idx: int, team: int, ball_pos: Vector2) -> int:
	var r: int = _ball_chase_rank(runner, idx, team, ball_pos)
	var k: int = int(_wk108b_keeper[team])
	if k < 0 or k == idx or k >= runner.players.size():
		return r
	var kp = runner.players[k]
	var mine = runner.players[idx]
	if not is_instance_valid(kp) or kp.is_dead() or not is_instance_valid(mine):
		return r
	var kd: float = (kp as Node2D).global_position.distance_to(ball_pos)
	var md: float = (mine as Node2D).global_position.distance_to(ball_pos)
	if kd < md or (kd == md and k < idx):
		r -= 1
	return maxi(r, 0)

## WK-108b K4: the chaser's track-back point stays at least Tuning.wk108b_mouth_gap from the mouth while its keeper is home
## (two goats of one team in one goal mouth + an attacker = the THE BOX stack).
func _wk108b_space_from_keeper(runner, idx: int, team: int, back: Vector2) -> Vector2:
	var k: int = int(_wk108b_keeper[team])
	if k < 0 or k == idx or k >= runner.players.size() or not is_instance_valid(runner.players[k]):
		return back
	var mouth: Vector2 = _wk108b_mouth(runner, team)
	var gap: float = Tuning.wk108b_mouth_gap
	if mouth == Vector2.INF or (runner.players[k] as Node2D).global_position.distance_to(mouth) > gap:
		return back   # keeper not home: the track-back is the only cover
	var d: Vector2 = back - mouth
	if d.length() >= gap:
		return back
	var s: float = signf(_enemy_goal_center(runner, team).x - mouth.x)
	var dir: Vector2 = d.normalized() if d.length() > 1.0 else Vector2(s, -0.6).normalized()
	if dir.x * s < 0.3:
		dir = Vector2(s, minf(dir.y, -0.2)).normalized()   # out of the mouth, toward the field
	var p: Vector2 = mouth + dir * gap
	var box: Rect2 = runner.bounds.grow(-BOT_CEILING_CLEAR)
	return Vector2(clampf(p.x, box.position.x, box.end.x), clampf(p.y, box.position.y, box.end.y))

# ------------------------------------------------------------------ WK-230 dead-ball fetch (spec docs/specs/wk230_dead_ball_fetch_2026-11-21.md)

## WK-230 (per COMBAT physics tick, soccer): the dead-ball timer. It counts while no goat touches the ball, no kickoff hang runs and the
## ball stays within Tuning.wk230_idle_radius of where the window began; leaving that circle starts a new window there. Past
## Tuning.wk230_idle_s, with the rule ON, each team picks its fetcher. The timer and wk230_eps also run with the rule OFF (read-only QA).
func _wk230_tick(runner) -> void:
	if _sport != "soccer" or not is_instance_valid(_ball):
		return
	var bp: Vector2 = _ball.global_position
	if not _ball.live or float(_ball._hang_t) >= 0.0 or _wk230_anchor == Vector2.INF or bp.distance_to(_wk230_anchor) > Tuning.wk230_idle_radius:
		_wk230_anchor = bp
		_wk230_idle_t = 0.0
		_wk230_fetcher = [-1, -1]
		return
	var was: bool = _wk230_idle_t >= Tuning.wk230_idle_s
	_wk230_idle_t += runner.get_physics_process_delta_time()
	if _wk230_idle_t < Tuning.wk230_idle_s:
		return
	if not was:
		wk230_eps += 1
	if Tuning.wk230b_settled_strike:   # WK-230b: the 1.5 s window only feeds the team claim (no second pick, no snap)
		return   # WK-230b
	for t in range(2):
		_wk230_fetcher[t] = _wk230_pick(runner, t) if Tuning.wk230_dead_ball_fetch else -1

## WK-230: who fetches for `team`. Each team's living CPU nearest the ball (a CPU under Tuning.wk230_lowfuel counts as
## wk230_lowfuel_px farther), so at most one goat per team and never two teammates. The pick is sticky: it is re-made only when a goat
## touches the ball (the window resets), the fetcher dies, or every Tuning.wk230_fetch_turn_s without a touch (then the fetcher keeps
## the job unless its teammate is now nearer: handing a refuelled fetcher's job to a goat 1,400 px away restarted the climb).
## Humans never get the role.
func _wk230_pick(runner, team: int) -> int:
	var cur: int = int(_wk230_fetcher[team])
	if cur >= 0 and cur < runner.players.size() and _wk108b_is_bot(runner.players[cur]) and not runner.players[cur].is_dead() \
			and _wk230_idle_t - float(_wk230_fetch_t0[team]) < Tuning.wk230_fetch_turn_s:
		return cur
	var bp: Vector2 = _ball.global_position
	var best := -1
	var best_d := INF
	for j in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[j]
		if int(_teams[j]) != team or not _wk108b_is_bot(p) or p.is_dead():
			continue
		var d: float = (p as Node2D).global_position.distance_to(bp)
		if float(p.fuel) < Tuning.wk230_lowfuel:
			d += Tuning.wk230_lowfuel_px   # a dry goat dives to refuel first: prefer one that can fly now
		if d < best_d:
			best_d = d
			best = j
	_wk230_fetch_t0[team] = _wk230_idle_t
	_wk230_direct[team] = false
	return best

## WK-230: `bot_player`'s team if it is that team's fetcher right now, else -1.
func _wk230_fetch_team(runner, bot_player) -> int:
	var idx: int = runner.players.find(bot_player)
	if idx < 0 or idx >= _teams.size():
		return -1
	var t: int = int(_teams[idx])
	return t if t >= 0 and t < 2 and int(_wk230_fetcher[t]) == idx else -1

## WK-230 (InputBot hook, per poll): 0 = `bot_player` is not the dead-ball fetcher (always with the rule OFF), 1 = fetching (no brawl
## look-aheads), 2 = its current fetch leg is a clear straight line (also no wall / floor feeler steer).
func wk230_fetch_state(runner, bot_player) -> int:
	if _sport != "soccer":
		return 0
	var t: int = _wk230_fetch_team(runner, bot_player)
	if t < 0:
		return 0
	return 2 if bool(_wk230_direct[t]) else 1

## WK-230 (InputBot hook): distance from `bot_player` to the ball (INF without a ball).
func wk230_ball_dist(bot_player) -> float:
	if not is_instance_valid(_ball) or not is_instance_valid(bot_player):
		return INF
	return (bot_player as Node2D).global_position.distance_to(_ball.global_position)

## WK-230 (InputBot hook): ball position minus `bot_player`'s (ZERO without a ball).
func wk230_ball_rel(bot_player) -> Vector2:
	if not is_instance_valid(_ball) or not is_instance_valid(bot_player):
		return Vector2.ZERO
	return _ball.global_position - (bot_player as Node2D).global_position

## WK-230: may a fetcher tap the ball at the enemy goal? Yes with no gates, once the gates are open, or under a hit-to-open rule
## (B2 / HT / HTF) from the whistle on (that touch is what lifts them). Before that a closed gate would only block the shot.
func _wk230_shot_legal() -> bool:
	if _gates.is_empty():
		return true
	if _gate_b2 or _gate_hit:
		return _ko_lift_cause != "" or _ball.ball_clock() >= _ko_unlock_s - 0.0001
	return gates_open_in() <= 0.0

## WK-230: the fetcher's target. Straight through the ball from where I am, unless that push goes at my own goal (the K3 guard's cone,
## so the guard never fights the fetch), into a closed gate, or the line to the contact point is blocked (a ball resting on a block).
## Then set up on the preferred side first: in my half the clear (away from my goal), in theirs a shot (or, gates closed, back to the
## court centre), turned until a goat fits behind it (no hitting a floor ball from underneath). The set-up point stands
## Tuning.wk230_standoff_px off the contact point; if the line to it would clip the ball, orbit round at that radius.
func _wk230_fetch_target(runner, team: int, bot_player, bp: Vector2) -> Vector2:
	var me_p: Vector2 = (bot_player as Node2D).global_position
	var vel: Vector2 = (bot_player as CharacterBody2D).velocity
	var own: Vector2 = _own_goal_center(runner, team)
	var enemy: Vector2 = _enemy_goal_center(runner, team)
	_wk230_direct[team] = false
	if own == Vector2.INF or enemy == Vector2.INF:
		return bp
	var reach: float = _ball.radius + BOT_BODY_RADIUS
	var rel: Vector2 = me_p - bp
	var dist: float = rel.length()
	var legal: bool = _wk230_shot_legal()
	var to_own: Vector2 = (own - bp).normalized()
	var to_enemy: Vector2 = (enemy - bp).normalized()
	if dist >= 1.0:
		var d: Vector2 = -rel / dist
		var push_ok: bool = d.dot(to_own) < Tuning.wk108b_guard_cos and (legal or d.dot(to_enemy) < 0.7)
		if push_ok and (dist <= reach + 8.0 or _wk230_path_clear(runner, me_p, bp - d * reach)):
			_wk230_direct[team] = true   # the body's path to the contact point is clear: InputBot holds the line (no feeler steer)
			return _wk230_arrive(me_p, vel, bp, dist, maxf(Tuning.wk230_drive_min_speed, 0.0), BOT_DRIVE_THROUGH)
	var want: Vector2
	if bp.distance_to(own) <= bp.distance_to(enemy):
		want = -to_own
	elif legal:
		want = to_enemy
	else:
		want = (runner.bounds.get_center() - bp).normalized()
	if want == Vector2.ZERO:
		want = Vector2.UP
	want = _wk230_free_side(runner, bp, want)
	var ro: float = reach + Tuning.wk230_standoff_px
	var wp: Vector2 = bp - want * ro
	if dist >= 1.0 and _dist_to_segment(bp, me_p, wp) < reach + 16.0:
		var a_me: float = rel.angle()
		var diff: float = wrapf((-want).angle() - a_me, -PI, PI)
		var s1: float = signf(diff) if diff != 0.0 else 1.0
		var step: float = deg_to_rad(Tuning.wk230_orbit_step_deg)
		for sgn: float in [s1, -s1]:
			var o: Vector2 = bp + Vector2.from_angle(a_me + sgn * step) * ro
			if _wk230_fits(runner, o):
				wp = o
				break
	var wd: float = me_p.distance_to(wp)
	_wk230_direct[team] = wd < 1.0 or _wk230_path_clear(runner, me_p, wp)   # clear leg -> no feeler steer (it read the wall next to a slot)
	return _wk230_arrive(me_p, vel, wp, wd, 0.0, 0.0)

## WK-230: a target point that makes the thrust cancel my velocity error: wanted velocity = toward `p` at clamp(dist x
## Tuning.wk230_arrive_gain, min_speed, wk230_drive_speed), thrust along (wanted - current). `through` > 0 keeps the target that far
## beyond `p` when no correction is needed. (A goat still carrying 1000 px/s from its last bounce otherwise sails past the ball.)
func _wk230_arrive(me_p: Vector2, vel: Vector2, p: Vector2, dist: float, min_speed: float, through: float) -> Vector2:
	if dist < 1.0:
		return p
	var dirv: Vector2 = (p - me_p) / dist
	var spd: float = clampf(dist * Tuning.wk230_arrive_gain, min_speed, Tuning.wk230_drive_speed)
	var corr: Vector2 = dirv * spd - vel
	if corr.length() < 1.0:
		return p + dirv * through
	return me_p + corr.normalized() * maxf(dist + through, 200.0)

## WK-230: `want` turned by the smallest multiple of Tuning.wk230_side_step_deg (up to wk230_side_steps each way) that leaves room for a
## goat at the contact point and at the set-up point behind it; then contact point only; else `want` unchanged.
func _wk230_free_side(runner, bp: Vector2, want: Vector2) -> Vector2:
	var reach: float = _ball.radius + BOT_BODY_RADIUS + 8.0
	var ro: float = _ball.radius + BOT_BODY_RADIUS + Tuning.wk230_standoff_px
	for pass_i in range(2):
		for k in range(Tuning.wk230_side_steps * 2 + 1):
			var step: int = ((k + 1) >> 1) * (1 if k % 2 == 1 else -1)   # 0, +1, -1, +2, -2, ...
			var w: Vector2 = want.rotated(deg_to_rad(Tuning.wk230_side_step_deg) * float(step))
			if _wk230_fits(runner, bp - w * reach) and (pass_i == 1 or _wk230_fits(runner, bp - w * ro)):
				return w
	return want

## WK-230: does a goat body fit at `p` (no surface overlapping a BOT_BODY_RADIUS circle)?
func _wk230_fits(runner, p: Vector2) -> bool:
	if _wk230_q == null:
		var sh := CircleShape2D.new()
		sh.radius = BOT_BODY_RADIUS
		_wk230_q = PhysicsShapeQueryParameters2D.new()
		_wk230_q.shape = sh
		_wk230_q.collision_mask = Player.MASK_SURFACES
	_wk230_q.transform = Transform2D(0.0, p)
	return runner.get_world_2d().direct_space_state.intersect_shape(_wk230_q, 1).is_empty()

## WK-230: can a goat body (radius BOT_BODY_RADIUS - 6) travel the straight line a -> b without touching a surface? (shape cast: a
## centre-line ray missed the block corners and the ceiling next to a ball resting in a slot)
func _wk230_path_clear(runner, a: Vector2, b: Vector2) -> bool:
	if _wk230_cast == null:
		var sh := CircleShape2D.new()
		sh.radius = BOT_BODY_RADIUS - 6.0
		_wk230_cast = PhysicsShapeQueryParameters2D.new()
		_wk230_cast.shape = sh
		_wk230_cast.collision_mask = Player.MASK_SURFACES
	_wk230_cast.transform = Transform2D(0.0, a)
	_wk230_cast.motion = b - a
	var space: PhysicsDirectSpaceState2D = runner.get_world_2d().direct_space_state
	if not space.intersect_shape(_wk230_cast, 1).is_empty():
		return false
	var r: PackedFloat32Array = space.cast_motion(_wk230_cast)
	return r.size() < 1 or r[0] >= 1.0

# ------------------------------------------------------------------ WK-230b settled-ball strike (spec docs/specs/wk230_dead_ball_fetch_2026-11-21.md section 7)

## WK-230b (per COMBAT physics tick, soccer; runs ON and OFF and only reads positions): the settle window. It holds the ball positions
## of the trailing Tuning.wk230b_settle_window_s since the last touch / kickoff hang / dead ball; the ball is SETTLED when the window is
## full and that path fits a box with a diagonal of at most Tuning.wk230b_settle_extent_px. A sliding window, not the WK-230 anchor:
## drifting does not restart a long wait. wk230b_settle_eps counts settled episodes (rising edges) per stage.
func _wk230b_tick(runner) -> void:
	if _sport != "soccer" or not is_instance_valid(_ball):
		return
	if not _ball.live or float(_ball._hang_t) >= 0.0:
		_wk230b_reset()
		return
	var bp: Vector2 = _ball.global_position
	var w: float = Tuning.wk230b_settle_window_s
	_wk230b_clock += runner.get_physics_process_delta_time()
	_wk230b_pts.append(bp)
	_wk230b_ts.append(_wk230b_clock)
	while _wk230b_ts.size() > 1 and _wk230b_clock - _wk230b_ts[0] > w + 0.0001:
		_wk230b_pts.remove_at(0)
		_wk230b_ts.remove_at(0)
	var was: bool = _wk230b_settled
	_wk230b_settled = false
	if _wk230b_clock >= w - 0.0001:
		var lo: Vector2 = bp
		var hi: Vector2 = bp
		var sum := Vector2.ZERO
		for p: Vector2 in _wk230b_pts:
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
			sum += p
		if (hi - lo).length() <= Tuning.wk230b_settle_extent_px:
			_wk230b_settled = true
			_wk230b_centroid = sum / float(_wk230b_pts.size())
	if _wk230b_settled and not was:
		wk230b_settle_eps += 1

## WK-230b: empty the settle window (a touch, a kickoff hang, a dead ball, a new stage).
func _wk230b_reset() -> void:
	_wk230b_pts.clear()
	_wk230b_ts.clear()
	_wk230b_clock = 0.0
	_wk230b_settled = false
	_wk230b_centroid = Vector2.INF

## WK-230b v2 "perch and pounce" (spec section 7.8; replaces the v1 settled strike). Per COMBAT physics tick, soccer, rule ON only.
## ONE CLAIM PER TEAM on a dead ball. Triggers: the ball reads settled (window above) or the WK-230 idle window reaches
## Tuning.wk230_idle_s; both feed the same claim, so the 1.5 s mark never re-picks or snaps. No claim until _wk230_shot_legal().
## The claim ends on a touch, on Tuning.wk230b_unsettle_s with neither trigger, the claimer's death, wk230b_whiffs_max missed
## pounces (then the teammate gets it if there is one), or wk230b_claim_timeout_s without a pounce; then it is re-picked.
## Surface-resting ball with headroom: APPROACH -> PERCH -> POUNCE (-> RECOVER on a whiff); anything else: the WK-230 fetch
## geometry, flown through _wk230_fetcher (the WK-230 InputBot hooks and fetch target, unchanged).
func _wk230b_claim_tick(runner) -> void:
	if not Tuning.wk230b_settled_strike or _sport != "soccer" or not is_instance_valid(_ball):
		return
	var dt: float = runner.get_physics_process_delta_time()
	_wk230b_clk += dt
	var trig: bool = bool(_ball.live) and float(_ball._hang_t) < 0.0 \
			and (_wk230b_settled or _wk230_idle_t >= Tuning.wk230_idle_s) and _wk230_shot_legal()
	_wk230b_off_t = 0.0 if trig else _wk230b_off_t + dt
	for t in range(2):
		var cur: int = int(_wk230b_claim[t])
		var excl := -1
		if cur >= 0:
			var why: String = _wk230b_end_why(runner, t, cur)
			if why != "":
				if why == "whiffs":
					excl = cur   # a third try is someone else's turn
				_wk230b_end(runner, t, why)
		if int(_wk230b_claim[t]) < 0 and trig:
			var j: int = _wk230b_pick(runner, t, excl)
			if j < 0 and excl >= 0:
				j = _wk230b_pick(runner, t, -1)   # no other CPU on the team: the same goat goes again
			if j >= 0:
				_wk230b_start(runner, t, j)
		if int(_wk230b_claim[t]) >= 0:
			_wk230b_step(runner, t)
		else:
			_wk230b_plan[t] = {}
		_wk230_fetcher[t] = int(_wk230b_claim[t]) if int(_wk230b_cs[t]) == WK230B_FETCH else -1

## WK-230b: why `team`'s claim by `cur` ends this tick ("" = it holds).
func _wk230b_end_why(runner, team: int, cur: int) -> String:
	if _wk230b_off_t >= Tuning.wk230b_unsettle_s:
		return "unsettled"
	if cur >= runner.players.size() or not _wk108b_is_bot(runner.players[cur]) or runner.players[cur].is_dead():
		return "dead"
	var cd: Dictionary = _wk230b_cd[team]
	if int(cd.get("wh", 0)) >= Tuning.wk230b_whiffs_max:
		return "whiffs"
	var cs: int = int(_wk230b_cs[team])
	if cs != WK230B_POUNCE and cs != WK230B_RECOVER and _wk230b_clk - float(cd.get("t0", 0.0)) >= Tuning.wk230b_claim_timeout_s:
		return "timeout"
	return ""

## WK-230b: `team`'s claimer: its living CPU nearest the ball (a CPU under Tuning.wk230b_claim_fuel_min ranks wk230_lowfuel_px
## farther: the claim prefers a goat that can finish the move), never `excl`. A living human teammate nearer the ball than that CPU
## plays it himself: the team's CPUs yield (-1).
func _wk230b_pick(runner, team: int, excl: int) -> int:
	var bp: Vector2 = _ball.global_position
	var best := -1
	var best_d := INF
	var best_raw := INF
	var human_d := INF
	for j in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[j]
		if int(_teams[j]) != team or not is_instance_valid(p) or p.is_dead():
			continue
		var d: float = (p as Node2D).global_position.distance_to(bp)
		if not _wk108b_is_bot(p):
			human_d = minf(human_d, d)
			continue
		if j == excl:
			continue
		var dr: float = d
		if float(p.fuel) < Tuning.wk230b_claim_fuel_min:
			d += Tuning.wk230_lowfuel_px
		if d < best_d:
			best_d = d
			best = j
			best_raw = dr
	if best >= 0 and human_d < best_raw:
		return -1
	return best

## WK-230b: `j` claims for `team`: APPROACH, fresh timers, a level hold rolled; every CPU of the team re-decides now (the teammate
## drops a ball-going role the same tick: F4).
func _wk230b_start(runner, team: int, j: int) -> void:
	_wk230b_claim[team] = j
	_wk230b_cs[team] = WK230B_APPROACH
	_wk230b_cd[team] = {"t0": _wk230b_clk, "wh": 0, "st_t": _wk230b_clk, "in_t": -1.0, "perch_t": -1.0,
		"hold": _wk230b_roll_hold(runner.players[j]), "kind": 0, "off": Vector2.ZERO}
	_wk230_direct[team] = false
	wk230b_claims += 1
	_wk230b_note({"ev": "claim", "i": j, "tm": team, "fu": int(runner.players[j].fuel)})
	_wk230b_poke(runner, team)

## WK-230b: end `team`'s claim (logged with `why`); the team's CPUs re-decide now.
func _wk230b_end(runner, team: int, why: String) -> void:
	_wk230b_note({"ev": "end", "i": int(_wk230b_claim[team]), "tm": team, "why": why, "cs": int(_wk230b_cs[team])})
	_wk230b_claim[team] = -1
	_wk230b_cs[team] = 0
	_wk230b_cd[team] = {}
	_wk230b_plan[team] = {}
	_wk230_fetcher[team] = -1
	_wk230b_poke(runner, team)

## WK-230b: drop every claim (`why` "" = silent, for a new stage).
func _wk230b_clear_claims(runner, why: String) -> void:
	for t in range(2):
		if int(_wk230b_claim[t]) >= 0 and why != "":
			_wk230b_end(runner, t, why)
	_wk230b_claim = [-1, -1]
	_wk230b_cs = [0, 0]
	_wk230b_cd = [{}, {}]
	_wk230b_plan = [{}, {}]

## WK-230b (from _on_ball_touched): a touch ends both claims; a pounce that lands is a hit (QA).
func _wk230b_touch(runner, idx: int) -> void:
	if not Tuning.wk230b_settled_strike:
		return
	var tt: int = int(_teams[idx])
	var mine: bool = tt >= 0 and tt < 2 and int(_wk230b_claim[tt]) == idx
	var pounce: bool = mine and int(_wk230b_cs[tt]) == WK230B_POUNCE
	if pounce:
		wk230b_pounce_hits += 1
	if not pounce and _wk230b_late.has(idx) and _wk230b_clk - float(_wk230b_late[idx]) <= Tuning.wk230b_pounce_max_s:
		_wk230b_note({"ev": "late_touch", "i": idx, "tm": tt, "dt": _wk230b_clk - float(_wk230b_late[idx])})
	_wk230b_late = {}
	for t2 in range(2):
		var c2: int = int(_wk230b_claim[t2])
		if c2 >= 0 and c2 != idx and int(_wk230b_cs[t2]) == WK230B_POUNCE:
			_wk230b_late[c2] = float((_wk230b_cd[t2] as Dictionary).get("c_t", _wk230b_clk))
	if int(_wk230b_claim[0]) >= 0 or int(_wk230b_claim[1]) >= 0:
		var cdt: float = _wk230b_clk - float((_wk230b_cd[tt] as Dictionary).get("c_t", _wk230b_clk)) if pounce else -1.0
		_wk230b_note({"ev": "touch", "i": idx, "tm": tt, "pounce": pounce, "cs": int(_wk230b_cs[tt]) if mine else 0, "dt": cdt})
	_wk230b_clear_claims(runner, "touch")

## WK-230b: every CPU of `team` re-decides on its next poll (InputBot.wk230b_replan_now).
func _wk230b_poke(runner, team: int) -> void:
	for j in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[j]
		if int(_teams[j]) == team and _wk108b_is_bot(p) and p.provider.has_method("wk230b_replan_now"):
			p.provider.wk230b_replan_now()

## WK-230b QA: append an event (stamped with the claim clock) to wk230b_log, capped.
func _wk230b_note(e: Dictionary) -> void:
	if wk230b_log.size() >= 600:
		return
	e["t"] = snappedf(_wk230b_clk, 0.001)
	wk230b_log.append(e)

## WK-230b: this attempt's perch hold: Tuning.wk230b_perch_hold by level, +- wk230b_hold_jitter, capped at wk230b_perch_cap_s.
func _wk230b_roll_hold(p) -> float:
	var arr: Array[float] = Tuning.wk230b_perch_hold
	var lv: int = _bot_level(p)
	var h: float = arr[clampi(lv - 1, 0, arr.size() - 1)] if not arr.is_empty() else 0.2
	return clampf(h + randf_range(-Tuning.wk230b_hold_jitter, Tuning.wk230b_hold_jitter), 0.0, Tuning.wk230b_perch_cap_s)

## WK-230b: the DRIFT-LED ball for a goat at `me_p`. The settle window's centroid (no hop jitter), moved along the window's
## horizontal drift (second-half mean minus first-half mean over half the window: smooth, unlike the instantaneous velocity) to
## "now" (half the window ahead of the centroid) and on by the time to contact (distance / wk230b_lead_speed, capped), with a
## rolling ball's deceleration (wk230b_drift_decel) so a slowing ball is not led past where it stops. A resting ball has no
## vertical drift: y stays the centroid's.
func _wk230b_ref(me_p: Vector2) -> Vector2:
	var n: int = _wk230b_pts.size()
	if n < 4:
		return _ball.global_position
	var h: int = n / 2
	var s0 := Vector2.ZERO
	var s1 := Vector2.ZERO
	for k in range(n):
		if k < h:
			s0 += _wk230b_pts[k]
		else:
			s1 += _wk230b_pts[k]
	var c: Vector2 = (s0 + s1) / float(n)
	var span: float = float(_wk230b_ts[n - 1] - _wk230b_ts[0])
	if span < 0.1:
		return c
	var vx: float = ((s1 / float(n - h)).x - (s0 / float(h)).x) / (span * 0.5)
	var tl: float = clampf(me_p.distance_to(c) / Tuning.wk230b_lead_speed, 0.0, Tuning.wk230b_lead_max_s)
	var a: float = maxf(Tuning.wk230b_drift_decel, 1.0)
	var sp: float = absf(vx)
	var fut: float = sp * tl - 0.5 * a * tl * tl if sp > a * tl else sp * sp / (2.0 * a)
	return Vector2(c.x + vx * span * 0.5 + signf(vx) * fut, c.y)

## WK-230b: +1 / -1, the x direction from `ref` to `team`'s target goal.
func _wk230b_goal_side(runner, team: int, ref: Vector2) -> float:
	var eg: Vector2 = _enemy_goal_center(runner, team)
	if eg == Vector2.INF or absf(eg.x - ref.x) < 1.0:
		return 1.0 if team == 0 else -1.0
	return signf(eg.x - ref.x)

## WK-230b: where to perch for `team` over the ball at `ref`. {"kind": 0 normal | 1 steep | 2 none (-> WK-230 fetch), "P"}.
## Surface-resting = a surface within ball radius + wk230b_rest_gap below the window's lowest point; headroom = ceiling at least
## wk230b_perch_h_min + wk230b_ceiling_room above the ball. Low ceiling: perch_h shrinks, dx widens (pounce >= wk230b_pounce_min_len).
## A wall within dx + wk230b_wall_gap on the behind side (or no room for a goat there): the steep perch (~80 deg).
func _wk230b_geom(runner, team: int, ref: Vector2) -> Dictionary:
	var space: PhysicsDirectSpaceState2D = runner.get_world_2d().direct_space_state
	var br: float = _ball.radius
	var low: float = ref.y
	for q: Vector2 in _wk230b_pts:
		low = maxf(low, q.y)
	var qd := PhysicsRayQueryParameters2D.create(Vector2(ref.x, low), Vector2(ref.x, low + br + Tuning.wk230b_rest_gap), Player.MASK_SURFACES)
	if space.intersect_ray(qd).is_empty():
		return {"kind": 2}
	var room: float = Tuning.wk230b_perch_h + Tuning.wk230b_ceiling_room
	var qu := PhysicsRayQueryParameters2D.create(ref, ref + Vector2.UP * room, Player.MASK_SURFACES)
	var hu: Dictionary = space.intersect_ray(qu)
	var ch: float = room if hu.is_empty() else ref.y - (hu["position"] as Vector2).y
	if ch < Tuning.wk230b_perch_h_min + Tuning.wk230b_ceiling_room:
		return {"kind": 2}
	var h: float = minf(Tuning.wk230b_perch_h, ch - Tuning.wk230b_ceiling_room)
	var dx: float = maxf(Tuning.wk230b_perch_dx, sqrt(maxf(0.0, Tuning.wk230b_pounce_min_len * Tuning.wk230b_pounce_min_len - h * h)))
	var b: float = -_wk230b_goal_side(runner, team, ref)
	var reach: float = br + BOT_BODY_RADIUS
	var qw := PhysicsRayQueryParameters2D.create(ref, ref + Vector2(b * (dx + Tuning.wk230b_wall_gap), 0.0), Player.MASK_SURFACES)
	if space.intersect_ray(qw).is_empty():
		var p0: Vector2 = ref + Vector2(b * dx, -h)
		if _wk230b_perch_ok(runner, p0, ref, reach):
			return {"kind": 0, "P": p0}
	var p1: Vector2 = ref + Vector2(b * minf(Tuning.wk230b_steep_dx, h * 0.18), -h)
	if _wk230b_perch_ok(runner, p1, ref, reach):
		return {"kind": 1, "P": p1}
	return {"kind": 2}

## WK-230b: a goat fits at the perch `p` and its body can dive from there to the contact point on the ball at `ref`.
func _wk230b_perch_ok(runner, p: Vector2, ref: Vector2, reach: float) -> bool:
	if not runner.bounds.has_point(p) or not _wk230_fits(runner, p):
		return false
	return _wk230_path_clear(runner, p, ref - (ref - p).normalized() * reach)

## WK-230b: is a push along `d` legal for a pounce? Horizontal part toward the target goal (`s`), and wk230b_cone_lo..hi deg below
## horizontal (steep perch, `kind` 1: wk230b_cone_hi..wk230b_cone_steep_hi). An own-goal component is impossible by construction.
func _wk230b_cone_ok(d: Vector2, s: float, kind: int) -> bool:
	if d.length() < 1.0:
		return false
	var u: Vector2 = d.normalized()
	if u.x * s < -0.02:
		return false
	var elev: float = rad_to_deg(atan2(u.y, absf(u.x)))
	if kind == 1:
		return elev >= Tuning.wk230b_cone_hi and elev <= Tuning.wk230b_cone_steep_hi
	return elev >= Tuning.wk230b_cone_lo and elev <= Tuning.wk230b_cone_hi

## WK-230b: the APPROACH waypoint to the perch `pp`: straight there when the line keeps the WK-108 clearance from the ball, else
## the WK-108 over-the-top orbit round the drift-led ball (never through it). Within wk230b_near_px of the ball it never targets a
## point below the perch height (a floor-level target bounced goats off the trampoline next to the ball: 7.7.3 cause 2).
func _wk230b_waypoint(runner, me_p: Vector2, ref: Vector2, pp: Vector2) -> Vector2:
	var clear: float = BOT_AVOID_CLEAR_MULT * (_ball.radius + BOT_BODY_RADIUS)
	var wp: Vector2 = pp
	if _dist_to_segment(ref, me_p, pp) < clear and ref.distance_to(pp) >= 1.0:
		wp = _avoid_ball_waypoint(runner, me_p, ref, pp, (ref - pp).normalized(), false)
	if me_p.distance_to(ref) <= Tuning.wk230b_near_px:
		wp.y = minf(wp.y, pp.y)
	return wp

## WK-230b: set `team`'s claim state (timer + telemetry role).
func _wk230b_set(team: int, cs: int) -> void:
	_wk230b_cs[team] = cs
	(_wk230b_cd[team] as Dictionary)["st_t"] = _wk230b_clk
	wk108b_role[int(_wk230b_claim[team])] = WK230B_ROLE[cs]

## WK-230b: one tick of `team`'s claim state machine; leaves the claimer's flight plan in _wk230b_plan[team] ({} = fetch geometry).
func _wk230b_step(runner, team: int) -> void:
	var j: int = int(_wk230b_claim[team])
	var p = runner.players[j]
	var me_p: Vector2 = (p as Node2D).global_position
	var vel: Vector2 = (p as CharacterBody2D).velocity
	var cd: Dictionary = _wk230b_cd[team]
	var cs: int = int(_wk230b_cs[team])
	var ref: Vector2 = _wk230b_ref(me_p)
	var s: float = _wk230b_goal_side(runner, team, ref)
	var now: float = _wk230b_clk
	var reach: float = _ball.radius + BOT_BODY_RADIUS
	if cs == WK230B_APPROACH or cs == WK230B_FETCH or cs == WK230B_RECOVER:   # where to perch (fixed once perched / pouncing)
		var g: Dictionary = _wk230b_geom(runner, team, ref)
		if int(g["kind"]) == 2:
			if cs != WK230B_FETCH:
				_wk230b_set(team, WK230B_FETCH)
				_wk230_direct[team] = false
			_wk230b_plan[team] = {}
			return
		if cs == WK230B_FETCH:
			cs = WK230B_APPROACH
			_wk230b_set(team, cs)
			cd["in_t"] = -1.0
		cd["kind"] = int(g["kind"])
		cd["off"] = (g["P"] as Vector2) - ref
	var kind: int = int(cd["kind"])
	var pp: Vector2 = ref + (cd["off"] as Vector2)
	var rside: float = signf(me_p.x - ref.x) if absf(me_p.x - ref.x) > reach else -s   # a refuel bounce lands beside the ball on MY side
	var rx: float = ref.x + rside * maxf(Tuning.wk230b_refuel_dx, reach + 60.0)   # (crossing over it on a dry tank burnt the last fuel)
	wk108b_role[j] = WK230B_ROLE[cs]
	if cs == WK230B_RECOVER:
		var age: float = now - float(cd["st_t"])
		if age < Tuning.wk230b_recover_s and not (age >= 0.1 and vel.y < -50.0):
			_wk230b_plan[team] = {"st": WK230B_RECOVER, "p": me_p, "P": pp, "rx": rx}
			return
		cs = WK230B_APPROACH   # bounced (or coasted long enough): fly back up to the perch
		_wk230b_set(team, cs)
		cd["in_t"] = -1.0
		cd["hold"] = _wk230b_roll_hold(p)
	if cs == WK230B_POUNCE:
		var c0: Vector2 = cd["c0"]
		var h0: Vector2 = cd["h0"]
		var bp: Vector2 = _ball.global_position
		var hd: Vector2 = h0
		if bp.distance_to(c0) >= 1.0:
			hd = (bp - c0).normalized().rotated(float(cd["err"]))   # re-aim at the ball now, same one-off error, from the commit point
		var turn: float = absf(h0.angle_to(hd))
		if turn > deg_to_rad(Tuning.wk230b_pounce_turn_max_deg) or now - float(cd["c_t"]) >= Tuning.wk230b_pounce_max_s:
			cd["wh"] = int(cd["wh"]) + 1
			wk230b_whiffs += 1
			_wk230b_note({"ev": "whiff", "i": j, "tm": team, "why": "turn" if turn > deg_to_rad(Tuning.wk230b_pounce_turn_max_deg) else "time"})
			_wk230b_set(team, WK230B_RECOVER)
			_wk230b_plan[team] = {"st": WK230B_RECOVER, "p": me_p, "P": pp, "rx": rx}
			return
		_wk230b_plan[team] = {"st": WK230B_POUNCE, "p": bp + hd * BOT_DRIVE_THROUGH, "head": hd, "P": pp, "clear": true, "rx": rx}
		return
	var to_b: Vector2 = ref - me_p
	var db: float = to_b.length()
	var spd: float = vel.length()
	var dive_ok: bool = _wk230b_cone_ok(to_b, s, kind) and (db <= reach + 8.0 or _wk230_path_clear(runner, me_p, ref - to_b / maxf(db, 1.0) * reach))
	if cs == WK230B_APPROACH and _wk230b_momentum(p, me_p, vel, to_b, db, reach, s, kind):
		_wk230b_commit(runner, team, j, me_p, vel, ref, "momentum")   # already diving at it, too fast and too close to turn: the strike
		return
	if cs == WK230B_APPROACH:
		if db <= Tuning.wk230b_pounce_range_px and spd > 1.0 and spd < Tuning.wk230b_shortcut_vmax \
				and vel.dot(to_b / maxf(db, 1.0)) >= Tuning.wk230b_shortcut_align * spd and dive_ok:
			_wk230b_commit(runner, team, j, me_p, vel, ref, "shortcut")   # already lined up: no wind-up needed
			return
		if me_p.distance_to(pp) <= Tuning.wk230b_perch_radius:
			if float(cd["in_t"]) < 0.0:
				cd["in_t"] = now
			if spd < Tuning.wk230b_perch_speed:
				cs = WK230B_PERCH
				_wk230b_set(team, cs)
				cd["perch_t"] = now
		if cs == WK230B_APPROACH and float(cd["in_t"]) >= 0.0 and now - float(cd["in_t"]) >= Tuning.wk230b_perch_force_s and dive_ok:
			_wk230b_commit(runner, team, j, me_p, vel, ref, "forced")   # never slowed enough: pounce from wherever it is
			return
	if cs == WK230B_PERCH:
		var held: float = now - float(cd["perch_t"])
		if held >= minf(float(cd["hold"]), Tuning.wk230b_perch_cap_s):
			if dive_ok:
				_wk230b_commit(runner, team, j, me_p, vel, ref, "perch")
				return
			if held >= Tuning.wk230b_perch_cap_s:   # anti-camp: no dive from here -> a fresh approach to the perch
				cs = WK230B_APPROACH
				_wk230b_set(team, cs)
				cd["in_t"] = -1.0
				cd["hold"] = _wk230b_roll_hold(p)
		if cs == WK230B_PERCH:
			_wk230b_plan[team] = {"st": WK230B_PERCH, "p": pp, "P": pp, "clear": true, "rx": rx}
			return
	var wp: Vector2 = _wk230b_waypoint(runner, me_p, ref, pp)
	var pl: Dictionary = {"st": WK230B_APPROACH, "p": wp, "P": pp, "clear": _wk230_path_clear(runner, me_p, wp), "rx": rx}
	if float(p.fuel) < Tuning.wk230b_approach_fuel_floor:   # class A: the refuel bounce is flown by the claim controller, round the ball
		var rp: Vector2 = _wk230b_refuel_point(runner, ref, rx)
		var clear: float = BOT_AVOID_CLEAR_MULT * (_ball.radius + BOT_BODY_RADIUS)
		var fin: bool = _dist_to_segment(ref, me_p, rp) >= clear or ref.distance_to(rp) < 1.0
		pl["rp"] = rp if fin else _avoid_ball_waypoint(runner, me_p, ref, rp, (ref - rp).normalized(), false)
		pl["rfin"] = fin
	_wk230b_plan[team] = pl

## WK-230b class C: is `p` (a claimer approaching at `vel`) already diving at the ball? Closing faster than Tuning.wk230b_momentum_v,
## its velocity line meets the ball (perpendicular miss < ball radius + body), its velocity lies in the pounce cone (a dive from above
## and behind toward the target goal, never a floor-level skid or an own-goal push) and contact is less than one of its own reaction
## ticks away: no decision could brake or turn it, so that flight is its strike.
func _wk230b_momentum(p, me_p: Vector2, vel: Vector2, to_b: Vector2, db: float, reach: float, s: float, kind: int) -> bool:
	if db < 1.0:
		return false
	var u: Vector2 = to_b / db
	var vc: float = vel.dot(u)
	if vc < Tuning.wk230b_momentum_v or not _wk230b_cone_ok(vel, s, kind):
		return false
	if absf(vel.normalized().cross(to_b)) >= reach:
		return false
	var rt: float = 0.28
	var pr = p.provider
	if pr != null and ("profile" in pr) and pr.profile != null:
		rt = float(pr.profile.reaction_time)
	return maxf(0.0, db - reach) / vc <= rt

## WK-230b class A: the floor point a low-fuel claimer bounces off to refuel: `rx` (behind the ball) on the first surface below the
## ball's height there (else just under the ball's level).
func _wk230b_refuel_point(runner, ref: Vector2, rx: float) -> Vector2:
	var a := Vector2(rx, ref.y - 120.0)
	var q := PhysicsRayQueryParameters2D.create(a, a + Vector2.DOWN * 600.0, Player.MASK_SURFACES)
	var hit: Dictionary = runner.get_world_2d().direct_space_state.intersect_ray(q)
	return (hit["position"] as Vector2) if not hit.is_empty() else Vector2(rx, ref.y + _ball.radius)

## WK-230b: commit `j`'s pounce from `me_p` at the drift-led ball `ref`: heading locked, the level aim error rolled ONCE. A "momentum"
## commit (class C) keeps the heading it is already flying (its error is in that flight; no second roll).
func _wk230b_commit(runner, team: int, j: int, me_p: Vector2, vel: Vector2, ref: Vector2, how: String) -> void:
	var cd: Dictionary = _wk230b_cd[team]
	var pr = runner.players[j].provider
	var ae: float = 0.3
	if pr != null and ("profile" in pr) and pr.profile != null:
		ae = float(pr.profile.aim_error)
	var err: float = randf_range(-ae, ae) if how != "momentum" else 0.0
	var h0: Vector2 = (ref - me_p).normalized().rotated(err) if how != "momentum" else vel.normalized()
	if how == "momentum":
		err = (ref - me_p).normalized().angle_to(h0)   # the re-aim keeps the flown line (same one-off offset from the commit point)
	cd["err"] = err
	cd["c0"] = me_p
	cd["h0"] = h0
	cd["c_t"] = _wk230b_clk
	cd["t0"] = _wk230b_clk   # the 3 s timeout counts from the last pounce
	_wk230b_set(team, WK230B_POUNCE)
	wk230b_strike_ticks += 1
	_wk230b_note({"ev": "commit", "i": j, "tm": team, "how": how, "spd": snappedf(vel.length(), 0.1), "err": snappedf(err, 0.001),
		"kind": int(cd["kind"])})
	_wk230b_plan[team] = {"st": WK230B_POUNCE, "p": ref + h0 * BOT_DRIVE_THROUGH, "head": h0, "P": me_p, "clear": true, "rx": me_p.x}

## WK-230b: `bot_player`'s team if it holds that team's claim right now, else -1 (always -1 with the rule OFF).
func _wk230b_claim_team(runner, bot_player) -> int:
	if not Tuning.wk230b_settled_strike:
		return -1
	var idx: int = runner.players.find(bot_player)
	if idx < 0 or idx >= _teams.size():
		return -1
	var t: int = int(_teams[idx])
	return t if t >= 0 and t < 2 and int(_wk230b_claim[t]) == idx else -1

## WK-230b: does a teammate of `bot_player` hold `team`'s claim? (Its keeper then holds the mouth instead of challenging.)
func _wk230b_mate_claims(runner, team: int, bot_player) -> bool:
	if not Tuning.wk230b_settled_strike or team < 0 or team > 1:
		return false
	var c: int = int(_wk230b_claim[team])
	return c >= 0 and c != runner.players.find(bot_player)

## WK-230b (InputBot hook, refuel dive): while a claim exists, a goat that is not a claimer dives to refuel beside the ball, at least
## ball radius + body + Tuning.wk230b_keepout_px from it on its own side, so a supporter's refuel bounce is not the touch that
## restarts the ball. `x` unchanged with the rule OFF / no claim / a claimer.
func wk230b_refuel_x(runner, bot_player, x: float) -> float:
	if not Tuning.wk230b_settled_strike or _sport != "soccer" or not is_instance_valid(_ball) 			or (int(_wk230b_claim[0]) < 0 and int(_wk230b_claim[1]) < 0) or _wk230b_claim_team(runner, bot_player) >= 0:
		return x
	var bx: float = _ball.global_position.x
	var keep: float = _ball.radius + BOT_BODY_RADIUS + Tuning.wk230b_keepout_px
	if absf(x - bx) >= keep:
		return x
	var side: float = signf((bot_player as Node2D).global_position.x - bx)
	return bx + (side if side != 0.0 else 1.0) * keep

## WK-230b (InputBot hook, per frame): my claim's flight plan this tick, or {} (no claim, a fetch-geometry claim, or the rule OFF).
## "st" 1 APPROACH / 2 PERCH / 3 POUNCE / 4 RECOVER, "p" the point to fly to, "head" (POUNCE) the locked heading, "clear" the leg
## was shape-cast clear (no feeler steer), "rx" the x for a refuel bounce.
func wk230b_plan(runner, bot_player) -> Dictionary:
	var t: int = _wk230b_claim_team(runner, bot_player)
	if t < 0 or _sport != "soccer" or int(_wk230b_cs[t]) == WK230B_FETCH:
		return {}
	return _wk230b_plan[t]

## WK-230b QA (recorders / probes, read-only): settled now, the averaged position, this stage's counters.
func wk230b_qa() -> Dictionary:
	return {"settled": _wk230b_settled, "centroid": _wk230b_centroid, "eps": wk230b_settle_eps, "strike_ticks": wk230b_strike_ticks,
		"claim": _wk230b_claim.duplicate(), "cs": _wk230b_cs.duplicate(), "claims": wk230b_claims, "hits": wk230b_pounce_hits,
		"whiffs": wk230b_whiffs, "log_n": wk230b_log.size(), "off_t": _wk230b_off_t, "clk": _wk230b_clk,
		"plan": [(_wk230b_plan[0] as Dictionary).duplicate(), (_wk230b_plan[1] as Dictionary).duplicate()]}

## WK-108b K2 (InputBot hook): s between sports-objective re-plans for this bot right now, or INF (normal reaction tick).
## Fast or near ball -> Tuning.wk108b_replan_s (a 0.28 s L3 tick let a cleared ball move ~300 px between plans).
func bot_replan_interval(_runner, bot_player) -> float:
	if is_instance_valid(_ball) and _wk230_fetch_team(_runner, bot_player) >= 0:   # WK-230: a fetcher re-plans this often (K2 on or off,
		return Tuning.wk108b_replan_s   # anywhere): on the L3 reaction tick its arrive aim was held ~0.3-0.6 s = 400-840 px at bounce speeds)
	if is_instance_valid(_ball) and _wk230b_claim_team(_runner, bot_player) >= 0:   # WK-230b: a claimer re-plans this often too
		return Tuning.wk108b_replan_s   # WK-230b
	if Tuning.wk205_chaser_crosses and Tuning.wk205c_flip_replan and _sport == "dropshot" \
			and _wk205c_flip_f.has(_runner.players.find(bot_player)):   # WK-205c T2: a free flip re-plans within wk205c_flip_replan_s
		return Tuning.wk205c_flip_replan_s   # WK-205c
	if not Tuning.wk108b_fast_replan or not is_instance_valid(_ball) or not is_instance_valid(bot_player):
		return INF
	if _ball.linear_velocity.length() >= Tuning.wk108b_replan_ball_speed \
			or (bot_player as Node2D).global_position.distance_to(_ball.global_position) <= Tuning.wk108b_replan_near_px:
		return Tuning.wk108b_replan_s
	return INF

## WK-108b K3 / K5 (InputBot per-frame reflex): a replacement flight aim, or Vector2.ZERO (no change).
## K3 GOAL-MOUTH CLEAR RULE (soccer): with the ball in my own half (wk108b_guard_frac of the axis), if I'm about to hit it
## (closing, contact within wk108b_guard_horizon_s) from a side that would push it toward MY goal (contact normal within
## the wk108b_guard_cos cone of ball->own goal), swerve to the ball's side nearest my goal and brake: a graze then pushes
## it away from the goal, and the next plan lines up from the goal side. K5 (dropshot): brake before the net, fly home if across.
func bot_strike_guard(runner, bot_player, recovering := false) -> Vector2:
	if not wk108_bots or not is_instance_valid(_ball) or not is_instance_valid(bot_player):
		return Vector2.ZERO
	var idx: int = runner.players.find(bot_player)
	if idx < 0 or idx >= _teams.size():
		return Vector2.ZERO
	var team: int = int(_teams[idx])
	var p: Vector2 = (bot_player as Node2D).global_position
	var v: Vector2 = bot_player.velocity
	if _sport == "dropshot":
		# recovery keeps full authority near the floor (a broken tile is real void); higher up it still brakes for the net
		if not Tuning.wk108b_dropshot_side or (recovering and p.y > runner.bounds.end.y - Tuning.wk108b_net_recover_clear):
			return Vector2.ZERO
		if _wk205_chaser_free(runner, bot_player):   # WK-205b: the rank-0 chaser follows the ball across (no net brake)
			return Vector2.ZERO
		if recovering and Tuning.wk205_chaser_crosses and Tuning.wk205c_recover_authority \
				and _wk205c_across(runner, team, p):   # WK-205c R1: across the net a recovery keeps the stick (lands on the
			return Vector2.ZERO   # nearest floor, legal under INVADE; the normal path brings it home with the ceiling guard on)
		var nb: Vector2 = _wk108b_net_brake(runner, team, p, v)
		if nb != Vector2.ZERO:
			wk108b_guard_n[idx] = int(wk108b_guard_n.get(idx, 0)) + 1
		return nb
	if not Tuning.wk108b_strike_guard:
		return Vector2.ZERO
	var own_goal: Vector2 = _own_goal_center(runner, team)
	var enemy_goal: Vector2 = _enemy_goal_center(runner, team)
	if own_goal == Vector2.INF or enemy_goal == Vector2.INF:
		return Vector2.ZERO
	var bp: Vector2 = _ball.global_position
	var axis: float = enemy_goal.x - own_goal.x
	if absf(axis) < 1.0 or (bp.x - own_goal.x) / axis > Tuning.wk108b_guard_frac:
		return Vector2.ZERO
	var rel: Vector2 = bp - p
	var dist: float = rel.length()
	if dist < 1.0:
		return Vector2.ZERO
	var n: Vector2 = rel / dist
	var to_own: Vector2 = (own_goal - bp).normalized()
	# WK-164: a swerve side picked < wk164_guard_hold_s ago is HELD (physics frames: deterministic in recordings / headless)
	var hold_s: float = Tuning.wk164_guard_hold_s   # WK-164
	var now_f: int = Engine.get_physics_frames()   # WK-164
	var held: bool = hold_s > 0.0 and _wk164_pick_f.has(idx) \
		and float(now_f - int(_wk164_pick_f[idx])) < hold_s * float(Engine.physics_ticks_per_second)   # WK-164
	var closing: float = (v - _ball.linear_velocity).dot(n)
	var trip: bool = n.dot(to_own) >= Tuning.wk108b_guard_cos and closing > 60.0 \
		and dist - (_ball.radius + BOT_BODY_RADIUS) <= closing * Tuning.wk108b_guard_horizon_s   # WK-164: was 3 early returns
	if not trip:   # WK-164: never hold a RELEASED guard (steering the escape on after release: 1.7x sharp turns, 2.7x guard frames,
		return Vector2.ZERO   # tools/out/wk/wk167/probe164.json)
	var perp := Vector2(-n.y, n.x)
	var side: float = 1.0 if perp.dot(to_own) >= 0.0 else -1.0   # WK-164 (same pick as before: the ball's own-goal side)
	if held:   # WK-164
		if float(_wk164_side[idx]) != side:   # WK-164
			wk164_flips_held[idx] = int(wk164_flips_held.get(idx, 0)) + 1   # WK-164: a flip the hold suppressed
		side = float(_wk164_side[idx])   # WK-164
	elif hold_s > 0.0:   # WK-164: a fresh pick starts a new hold
		_wk164_side[idx] = side   # WK-164
		_wk164_pick_f[idx] = now_f   # WK-164
	perp *= side   # WK-164
	wk108b_guard_n[idx] = int(wk108b_guard_n.get(idx, 0)) + 1
	# the brake share grows with closing speed (a 1500 px/s bounce-charged goat can't swerve clear, it has to stop)
	return (perp - n * Tuning.wk108b_guard_brake * maxf(1.0, closing / Tuning.normal_boost_max_speed)).normalized()

## WK-108b K5: the Dropshot net line = midway between the two floor goal strips (INF if not two zones).
func _wk108b_net_x(runner) -> float:
	var xs: Array = []
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		xs.append((z as Node2D).global_position.x)
	if xs.size() < 2:
		return INF
	return (float(xs[0]) + float(xs[1])) * 0.5

## WK-108b K5: which way my half lies from the net (-1 left, +1 right, 0 unknown).
func _wk108b_side(runner, team: int, net_x: float) -> float:
	var own_goal: Vector2 = _own_goal_center(runner, team)
	if own_goal == Vector2.INF or net_x == INF:
		return 0.0
	return -1.0 if own_goal.x < net_x else 1.0

## WK-108b K5: keep a Dropshot bot's target on its own side of the net (>= wk108b_net_margin from the line). With the ball
## over the net, the chaser waits at a ready spot wk108b_ready_back into its half at the ball's height (clamped).
func _wk108b_dropshot_target(runner, bot_player, target: Vector2) -> Vector2:
	var idx: int = runner.players.find(bot_player)
	if idx < 0 or idx >= _teams.size() or not is_instance_valid(_ball):
		return target
	var team: int = int(_teams[idx])
	var net_x: float = _wk108b_net_x(runner)
	var side: float = _wk108b_side(runner, team, net_x)
	if side == 0.0:
		return target
	var bp: Vector2 = _ball.global_position
	var t: Vector2 = target
	if (bp.x - net_x) * side <= 0.0:
		var b: Rect2 = runner.bounds
		if _ball_chase_rank(runner, idx, team, bp) == 0:   # front court: ready at the net side, at the ball's height
			t = Vector2(net_x + side * Tuning.wk108b_ready_back, clampf(bp.y, b.position.y + 260.0, b.end.y - 320.0))
			wk108b_role[idx] = "ready"
		elif Tuning.wk205_chaser_crosses and Tuning.wk205c_front_post:   # WK-205c T1: the supporter holds a net-front post (the
			var lo: float = b.position.y + Tuning.wk205c_post_top   # chaser crossed; a rank flip is a 300 px hop, not a 1.5 s flight)
			var hi: float = maxf(lo, b.end.y - Tuning.wk205c_post_floor_up)   # WK-205c
			t = Vector2(net_x + side * Tuning.wk205c_front_post_back, clampf(bp.y, lo, hi))   # WK-205c
			wk108b_role[idx] = "front"   # WK-205c
		else:   # back court: the supporter covers deep (the two never share the front-court spot)
			var own_goal: Vector2 = _own_goal_center(runner, team)
			t = Vector2(own_goal.x + side * Tuning.wk108b_back_court, b.end.y - Tuning.wk108b_back_court_up)
			wk108b_role[idx] = "back"
	var limit: float = net_x + side * Tuning.wk108b_net_margin
	if (t.x - limit) * side < 0.0:
		t.x = limit
	return t

## WK-108b K5: brake before the net (thrust home, a little up) when the stopping distance would carry me past
## wk108b_net_margin/2; if already across, fly home up and over.
func _wk108b_net_brake(runner, team: int, p: Vector2, v: Vector2) -> Vector2:
	var net_x: float = _wk108b_net_x(runner)
	var side: float = _wk108b_side(runner, team, net_x)
	if side == 0.0:
		return Vector2.ZERO
	var d: float = (p.x - net_x) * side
	if d < 0.0:
		if Tuning.wk205_chaser_crosses and Tuning.wk205c_home_gate:   # WK-205c R2: fly home to a gate above the net top (never the sky)
			var gate := Vector2(net_x + side * Tuning.wk108b_net_margin, runner.bounds.end.y - Tuning.wk205c_home_gate_up)   # WK-205c
			if p.y <= gate.y:   # already above the gate: level, slight descent  # WK-205c
				return Vector2(side, 0.15).normalized()   # WK-205c
			return (gate - p).normalized()   # WK-205c
		return Vector2(side, -0.6).normalized()
	var toward: float = -v.x * side
	if toward > 120.0 and d < Tuning.wk108b_net_margin * 0.5 + toward * Tuning.wk108b_net_brake_s:
		return Vector2(side, -0.35).normalized()
	return Vector2.ZERO

## WK-205b (spec docs/specs/wk205_dropshot_halves_2026-11-20.md §5.2): Dropshot is an INVADE game. With
## Tuning.wk205_chaser_crosses the team's rank-0 goat (nearest the ball, humans counted) is exempt from K5: no target
## clamp at the net, no net brake. Rank >= 1 goats keep K5 (the home guard). false = K5 exactly as shipped.
func _wk205_chaser_free(runner, bot_player) -> bool:
	if not Tuning.wk205_chaser_crosses or _sport != "dropshot" or not is_instance_valid(_ball):
		return false
	var idx: int = runner.players.find(bot_player)
	if idx < 0 or idx >= _teams.size():
		return false
	var team: int = int(_teams[idx])
	var bp: Vector2 = _ball.global_position
	if _ball_chase_rank(runner, idx, team, bp) == 0:
		return true
	if not Tuning.wk205c_free_hold:   # WK-205c T3 (below): hold freedom while contesting across
		return false
	return _wk205c_hold(runner, idx, team, bp)   # WK-205c

## WK-205c T3 (spec docs/specs/wk205c_dropshot_invade_v2_2026-11-22.md §5.5): a non-rank-0 goat stays free while it AND the ball
## are on the enemy half and its ball distance is within Tuning.wk205c_free_hold_px of its nearest living teammate's (the band
## where two contesting goats flicker rank). Rank itself is untouched (the frozen B2 probe reads _ball_chase_rank).
func _wk205c_hold(runner, idx: int, team: int, bp: Vector2) -> bool:
	var net_x: float = _wk108b_net_x(runner)
	var side: float = _wk108b_side(runner, team, net_x)
	var mine = runner.players[idx]
	if side == 0.0 or not is_instance_valid(mine):
		return false
	var mp: Vector2 = (mine as Node2D).global_position
	if (mp.x - net_x) * side >= 0.0 or (bp.x - net_x) * side >= 0.0:
		return false
	var nearest: float = INF
	for j in range(mini(runner.players.size(), _teams.size())):
		if j == idx or int(_teams[j]) != team:
			continue
		var q = runner.players[j]
		if not is_instance_valid(q) or q.is_dead():
			continue
		nearest = minf(nearest, (q as Node2D).global_position.distance_to(bp))
	return nearest < INF and mp.distance_to(bp) <= nearest + Tuning.wk205c_free_hold_px

## WK-205c S1 (spec docs/specs/wk205c_dropshot_invade_v2_2026-11-22.md §9 lever map, picked by the §9.1 pilot): with the ball on  # WK-205c S1
## my enemy half, a FREE goat's strike / line-up point (role strike | line_up) is clamped >= Tuning.wk108b_net_margin into the enemy  # WK-205c S1
## half (the mirror of K5's own-half clamp). The line-up point 150 px behind a near-net ball, or its orbit waypoint, sat on the own  # WK-205c S1
## half in 51 % of the pilot's miss frames, so a fresh chaser lined up at home instead of crossing. Ball on my half: unchanged.  # WK-205c S1
func _wk205c_s1_target(runner, bot_player, target: Vector2) -> Vector2:   # WK-205c S1
	var idx: int = runner.players.find(bot_player)   # WK-205c S1
	if idx < 0 or idx >= _teams.size() or not is_instance_valid(_ball) or not _wk205_chaser_free(runner, bot_player):   # WK-205c S1
		return target   # WK-205c S1
	var role: String = str(wk108b_role.get(idx, ""))   # WK-205c S1: set by this same plan (_bot_objective_raw)
	if role != "line_up" and role != "strike":   # WK-205c S1: a T3-held rank >= 1 goat keeps its cover point
		return target   # WK-205c S1
	var net_x: float = _wk108b_net_x(runner)   # WK-205c S1
	var side: float = _wk108b_side(runner, int(_teams[idx]), net_x)   # WK-205c S1
	if side == 0.0 or (_ball.global_position.x - net_x) * side >= 0.0:   # WK-205c S1: ball on my half (or on the line): as before
		return target   # WK-205c S1
	var limit: float = net_x - side * Tuning.wk108b_net_margin   # WK-205c S1
	if (target.x - limit) * side > 0.0:   # WK-205c S1
		wk205c_s1_n[idx] = int(wk205c_s1_n.get(idx, 0)) + 1   # WK-205c S1: QA count of clamped plans (never read by a decision)
		return Vector2(limit, target.y)   # WK-205c S1
	return target   # WK-205c S1

## WK-205c R1: is this point on the enemy half of the Dropshot net for `team`?
func _wk205c_across(runner, team: int, p: Vector2) -> bool:
	var net_x: float = _wk108b_net_x(runner)
	var side: float = _wk108b_side(runner, team, net_x)
	return side != 0.0 and (p.x - net_x) * side < 0.0

## WK-205c: bot_objective (Dropshot) just planned `target` for this bot. QA telemetry (the last target, read by the miss probe)
## and the T2 flip lag: a pending free flip is answered by this re-plan (frames from the flip into the probe seat).
func _wk205c_planned(runner, bot_player, target: Variant) -> void:
	var idx: int = runner.players.find(bot_player)
	if idx < 0:
		return
	if target is Vector2:
		wk205c_tgt[idx] = target
	if not _wk205c_flip_f.has(idx):
		return
	var lag: int = Engine.get_physics_frames() - int(_wk205c_flip_f[idx])
	_wk205c_flip_f.erase(idx)
	if _wk205_probe.is_empty() or _wk205_stage != int(runner.stage_index):
		return
	var seats: Array = _wk205_probe["seats"]
	if idx < seats.size():
		var sd: Dictionary = seats[idx]
		sd["flip_lag_frames_sum"] = int(sd["flip_lag_frames_sum"]) + lag
		sd["flip_lag_n"] = int(sd["flip_lag_n"]) + 1
		sd["flip_lag_max"] = maxi(int(sd["flip_lag_max"]), lag)

## WK-205c T2 (rule ON only): per COMBAT frame, track each living goat's _wk205_chaser_free; a change is a flip (counted in the
## probe seat) and, with wk205c_flip_replan, marks the seat for a re-plan (bot_replan_interval answers wk205c_flip_replan_s until
## bot_objective runs; only an InputBot asks, so a human seat's mark is inert). Every seat, not just probe "cpu" ones: a recorder /
## harness may drive a human-flagged seat with an InputBot. A dead goat reads as not free (a respawn into freedom is a flip).
func _wk205c_flip_tick(runner, seats: Array) -> void:
	var now: int = Engine.get_physics_frames()
	for s in seats:
		var sd: Dictionary = s
		var i: int = int(sd["i"])
		var p = runner.players[i] if i < runner.players.size() else null
		if not is_instance_valid(p) or p.is_dead():
			_wk205c_free[i] = false
			_wk205c_flip_f.erase(i)
			continue
		var f: bool = _wk205_chaser_free(runner, p)
		if _wk205c_free.has(i) and bool(_wk205c_free[i]) != f:
			sd["free_flips"] = int(sd["free_flips"]) + 1
			if Tuning.wk205c_flip_replan and not _wk205c_flip_f.has(i):
				_wk205c_flip_f[i] = now
		_wk205c_free[i] = f

## WK-205c miss-reason probe (spec §5.6; QA telemetry only, never read by a decision): a CPU frame that is rank 0 with the ball on
## its enemy half while the goat is NOT there. Buckets the brain path, objective role, freedom, rank-0 age, a dead teammate and
## whether the last planned target is on the own half.
func _wk205c_miss(runner, sd: Dictionary, i: int, t: int, side: float, net_x: float) -> void:
	sd["miss_n"] = int(sd["miss_n"]) + 1
	var p = runner.players[i]
	var prov = p.provider if "provider" in p else null
	var pa: String = str(prov.get("_wk161_path")) if prov != null and "_wk161_path" in prov else "none"
	_wk205c_bump(sd["miss_path"], pa)
	_wk205c_bump(sd["miss_role"], str(wk108b_role.get(i, "")))
	_wk205c_bump(sd["miss_free"], "1" if _wk205_chaser_free(runner, p) else "0")
	var age_ms: float = float(Engine.get_physics_frames() - int(_wk205c_r0_f.get(i, Engine.get_physics_frames()))) \
		* 1000.0 / float(Engine.physics_ticks_per_second)
	_wk205c_bump(sd["miss_age"], "lt250" if age_ms < 250.0 else ("lt1000" if age_ms < 1000.0 else "ge1000"))
	var mate_dead := false
	for j in range(mini(runner.players.size(), _teams.size())):
		if j != i and int(_teams[j]) == t:
			var q = runner.players[j]
			if not is_instance_valid(q) or q.is_dead():
				mate_dead = true
	_wk205c_bump(sd["miss_mate_dead"], "1" if mate_dead else "0")
	if wk205c_tgt.has(i):
		var home: bool = ((wk205c_tgt[i] as Vector2).x - net_x) * side > 0.0
		_wk205c_bump(sd["miss_tgt_home"], "1" if home else "0")
		if home and pa == "plan":   # joint bucket for the §9 S1 lever ("miss_tgt_home >= 30 % with miss_path.plan")
			sd["miss_plan_tgt_home"] = int(sd["miss_plan_tgt_home"]) + 1
	else:
		_wk205c_bump(sd["miss_tgt_home"], "na")

func _wk205c_bump(d: Dictionary, k: String) -> void:
	d[k] = int(d.get(k, 0)) + 1

## WK-205b side probe (spec §5.3 / §10), per COMBAT physics tick (GameMode.combat_tick). Dropshot only. Net line =
## _wk108b_net_x (midpoint of the two floor goal strips, read from the goal_zone group directly: the strips are style
## "hidden"). Per seat: alive frames, frames on the enemy half, F_follow numerator/denominator (rank 0 + ball on the
## enemy half), crossings into the enemy half (all / unforced = not in hitstun, not in a super, fuel > 0) and the
## round_clock of the first unforced one. Per team: frames with the ball on its own half / of those, frames with no
## living goat of the team on that half (H_empty). QA telemetry only: never read by a decision.
func combat_tick(runner) -> void:
	_wk230_tick(runner)   # WK-230: dead-ball timer (soccer; acts only with Tuning.wk230_dead_ball_fetch)
	_wk230b_tick(runner)   # WK-230b: settle window (soccer; read-only, acted on only with Tuning.wk230b_settled_strike)
	_wk230b_claim_tick(runner)   # WK-230b: one claim per team (perch and pounce); returns at once with the rule OFF
	if _sport != "dropshot" or not is_instance_valid(_ball):
		return
	var net_x: float = _wk108b_net_x(runner)
	if net_x == INF:
		return
	if int(runner.stage_index) != _wk205_stage or _wk205_probe.is_empty():
		_wk205_stage = int(runner.stage_index)
		_wk205_in = {}
		_wk205c_free = {}   # WK-205c: a new stage starts flip tracking and rank-0 ages fresh
		_wk205c_flip_f = {}   # WK-205c
		_wk205c_r0 = {}   # WK-205c
		var seats: Array = []
		for i in range(mini(runner.players.size(), _teams.size())):
			seats.append({"i": i, "team": int(_teams[i]), "cpu": not bool(runner.is_human_player(i)), "alive": 0, "enemy": 0,
				"r0_ball_enemy": 0, "r0_ball_enemy_in": 0, "crosses": 0, "unforced_crosses": 0, "first_unforced_rc": -1.0,
				"miss_n": 0, "miss_path": {}, "miss_role": {}, "miss_free": {}, "miss_age": {}, "miss_mate_dead": {}, "miss_tgt_home": {},
				"miss_plan_tgt_home": 0, "free_flips": 0, "flip_lag_frames_sum": 0, "flip_lag_n": 0, "flip_lag_max": 0})   # WK-205c probe (spec §5.6)
		var teams: Array = []
		for t in range(2):
			var cpu_only := true
			for s in seats:
				if int((s as Dictionary)["team"]) == t and not bool((s as Dictionary)["cpu"]):
					cpu_only = false
			teams.append({"own_ball": 0, "own_empty": 0, "cpu_only": cpu_only})
		_wk205_probe = {"net_x": snappedf(net_x, 0.1), "frames": 0, "seats": seats, "teams": teams,
			"chaser_crosses": Tuning.wk205_chaser_crosses, "k5": Tuning.wk108b_dropshot_side}
	_wk205_probe["frames"] = int(_wk205_probe["frames"]) + 1
	if Tuning.wk205_chaser_crosses:   # WK-205c T2: free-flip tracking (rule ON only; OFF writes nothing)
		_wk205c_flip_tick(runner, _wk205_probe["seats"])   # WK-205c
	var bp: Vector2 = _ball.global_position
	var sides: Array = [_wk108b_side(runner, 0, net_x), _wk108b_side(runner, 1, net_x)]
	var home_occ: Array = [false, false]
	var seats2: Array = _wk205_probe["seats"]
	for s in seats2:
		var sd: Dictionary = s
		var i: int = int(sd["i"])
		var p = runner.players[i] if i < runner.players.size() else null
		if not is_instance_valid(p) or p.is_dead():
			_wk205_in[i] = false
			_wk205c_r0[i] = false   # WK-205c probe: a respawn starts a new rank-0 age
			continue
		var t: int = int(sd["team"])
		var side: float = float(sides[t])
		if side == 0.0:
			continue
		sd["alive"] = int(sd["alive"]) + 1
		var on_enemy: bool = ((p as Node2D).global_position.x - net_x) * side < 0.0
		if on_enemy:
			sd["enemy"] = int(sd["enemy"]) + 1
			if not bool(_wk205_in.get(i, false)):
				sd["crosses"] = int(sd["crosses"]) + 1
				if not p.in_hitstun() and not p.is_super_active() and float(p.fuel) > 0.0:
					sd["unforced_crosses"] = int(sd["unforced_crosses"]) + 1
					if float(sd["first_unforced_rc"]) < 0.0:
						sd["first_unforced_rc"] = snappedf(float(runner.round_clock), 0.01)
		else:
			home_occ[t] = true
		_wk205_in[i] = on_enemy
		var r0: bool = _ball_chase_rank(runner, i, t, bp) == 0   # WK-205c probe: rank every frame (rank-0 age); same test as before
		if r0 and not bool(_wk205c_r0.get(i, false)):   # WK-205c
			_wk205c_r0_f[i] = Engine.get_physics_frames()   # WK-205c
		_wk205c_r0[i] = r0   # WK-205c
		if (bp.x - net_x) * side < 0.0 and r0:
			sd["r0_ball_enemy"] = int(sd["r0_ball_enemy"]) + 1
			if on_enemy:
				sd["r0_ball_enemy_in"] = int(sd["r0_ball_enemy_in"]) + 1
			elif bool(sd["cpu"]):   # WK-205c: a "miss" (spec §5.6)
				_wk205c_miss(runner, sd, i, t, side, net_x)   # WK-205c
	var teams2: Array = _wk205_probe["teams"]
	for t in range(2):
		var side: float = float(sides[t])
		if side != 0.0 and (bp.x - net_x) * side > 0.0:
			var td: Dictionary = teams2[t]
			td["own_ball"] = int(td["own_ball"]) + 1
			if not bool(home_occ[t]):
				td["own_empty"] = int(td["own_empty"]) + 1

## WK-205b: snapshot the side probe into the stage's round_stats row (GameMode seam, PartyMatch stage finalize). The row
## holds the SAME dict, so _wk205_mark_point (stage_end_banner, called right after the finalize) still lands in it.
func finalize_stage_stats(runner, rec: Dictionary) -> void:
	if _sport != "dropshot" or _wk205_probe.is_empty() or _wk205_stage != int(runner.stage_index):
		return
	rec["wk205_side"] = _wk205_probe
	_wk205_probe = {}

## WK-205b report-only metric: an INVASION point = the scoring team's last touch was on the conceding team's half.
func _wk205_mark_point(runner, scoring: int) -> void:
	if _sport != "dropshot" or not is_instance_valid(_ball) or runner.round_stats.is_empty():
		return
	var row: Dictionary = runner.round_stats[runner.round_stats.size() - 1]
	if int(row.get("stage_index", -1)) != int(runner.stage_index) or not row.has("wk205_side"):
		return
	var pr: Dictionary = row["wk205_side"]
	pr["scoring_team"] = scoring
	var net_x: float = float(pr["net_x"])
	var tlog: Array = _ball.touch_log()
	for k in range(tlog.size() - 1, -1, -1):
		var ti: int = _touch_idx(runner, tlog[k])
		if ti >= 0 and int(_teams[ti]) == scoring:
			var ax: float = ((tlog[k] as Dictionary)["pos"] as Vector2).x
			var side: float = _wk108b_side(runner, scoring, net_x)
			pr["att_idx"] = ti
			pr["att_x"] = snappedf(ax, 0.1)
			pr["invade"] = side != 0.0 and (ax - net_x) * side < 0.0
			return
	pr["invade"] = false   # no scoring-team touch on the log (untouched rally / opponent error)

## WK-108: SPORTS courts are ENCLOSED (walls + ceiling stop you): InputBot must not read "about to fly out of
## the arena" as danger here (it U-turned bots at every wall: the sports stuck loops), and it keeps its flight
## under the ceiling instead. Holes in a Dropshot floor are still real void (InputBot keeps that check).
func bot_enclosed_court() -> bool:
	return wk108_bots and wk108_enclosed

## Frame the WHOLE court so both goal mouths + the ball stay on screen through a rally. Returns the
## full arena bounds (the enclosed court): it always contains both goal zones and the ball, so the
## shared camera fits a FIXED extent instead of chasing the player cluster (which let the ball/goals
## drift off-frame). BRAWL/others return null -> the default cluster framing is UNCHANGED.
## WK-251: a court may author a "camera_frame" rect that is framed INSTEAD of its bounds (same fixed camera, same
## smoothing, same fit-to-1920x1080 zoom). LONG HAUL uses it to lift its ceiling face out of the top HUD strip.
func camera_framing(runner) -> Variant:
	if Tuning.wk251_court_camera_frame and _camera_frame is Rect2:   # WK-251
		return _camera_frame   # WK-251
	return runner.bounds

## WK-251: parse the court's optional top-level "camera_frame": {left, top, right, bottom} (world px, same shape as
## "bounds"). Returns a Rect2, or null when absent / malformed / empty (-> camera_framing frames runner.bounds as before).
## Authoring rule: keep its SIZE equal to the bounds' size so the court-fit zoom is unchanged and only the centre moves.
func _read_camera_frame(path: String) -> Variant:   # WK-251
	if not FileAccess.file_exists(path):   # WK-251
		return null   # WK-251
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))   # WK-251
	if typeof(parsed) != TYPE_DICTIONARY:   # WK-251
		return null   # WK-251
	var cf: Variant = (parsed as Dictionary).get("camera_frame", null)   # WK-251
	if typeof(cf) != TYPE_DICTIONARY:   # WK-251
		return null   # WK-251
	var d := cf as Dictionary   # WK-251
	if not (d.has("left") and d.has("top") and d.has("right") and d.has("bottom")):   # WK-251
		push_warning("SportsMode: %s camera_frame needs left/top/right/bottom - ignored" % path)   # WK-251
		return null   # WK-251
	var r := Rect2(float(d["left"]), float(d["top"]), float(d["right"]) - float(d["left"]), float(d["bottom"]) - float(d["top"]))   # WK-251
	if r.size.x <= 1.0 or r.size.y <= 1.0:   # WK-251
		push_warning("SportsMode: %s camera_frame is empty - ignored" % path)   # WK-251
		return null   # WK-251
	return r   # WK-251

## The world-centre of the goal_zone whose DEFENDING team is NOT `my_team` (the goal the bot attacks),
## or Vector2.INF if none is found.
func _enemy_goal_center(runner, my_team: int) -> Vector2:
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if int(z.team) != my_team:
			return z.global_position
	return Vector2.INF

## The world-centre of MY team's goal (the one this team defends), or Vector2.INF if none.
func _own_goal_center(runner, my_team: int) -> Vector2:
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if int(z.team) == my_team:
			return z.global_position
	return Vector2.INF

## How many of this bot's living teammates are CLOSER to the ball than it is (distance, index tiebreak).
## 0 == this bot is the designated ball-chaser; >0 == a supporter (holds a cover position instead of
## crowding the ball). Human teammates are counted, so a bot defers the ball to a nearer human.
func _ball_chase_rank(runner, idx: int, my_team: int, ball_pos: Vector2) -> int:
	var mine = runner.players[idx]
	if not is_instance_valid(mine):
		return 0
	var my_d: float = mine.global_position.distance_to(ball_pos)
	var rank := 0
	for j in range(runner.players.size()):
		if j == idx or j >= _teams.size() or int(_teams[j]) != my_team:
			continue
		var p = runner.players[j]
		if not is_instance_valid(p) or p.is_dead():
			continue
		var jd: float = p.global_position.distance_to(ball_pos)
		if jd < my_d or (jd == my_d and j < idx):
			rank += 1
	return rank

## A supporter's hold point: goal-side of the ball on this team's own half (ready to intercept a return),
## laterally spread by rank so multiple supporters don't stack, clamped inside the court walls.
func _support_point(runner, my_team: int, ball_pos: Vector2, rank: int) -> Vector2:
	var own_goal: Vector2 = _own_goal_center(runner, my_team)
	if own_goal == Vector2.INF:
		own_goal = runner.bounds.get_center()
	var cover: Vector2 = own_goal.lerp(ball_pos, SUPPORT_HOLD_FRAC)   # PROTECTED (WK-98 §2)
	var axis: Vector2 = ball_pos - own_goal
	if axis.length() > 1.0:
		var perp := Vector2(-axis.y, axis.x).normalized()
		var side: float = 1.0 if (rank % 2 == 1) else -1.0
		var mag: float = float((rank + 1) / 2) * SUPPORT_SPREAD
		cover += perp * side * mag
	var box: Rect2 = runner.bounds.grow(-SUPPORT_COURT_MARGIN)
	return box.get_center() if box.size.x <= 0.0 else Vector2(
		clampf(cover.x, box.position.x, box.end.x),
		clampf(cover.y, box.position.y, box.end.y))

func match_end_banner(_runner) -> Dictionary:
	var win_team: int = 0 if int(_team_scores[0]) > int(_team_scores[1]) else 1
	return {"text": "%s WINS!" % TEAM_NAMES[win_team], "color": TEAM_COLORS[win_team],
		"subline": "RED %d — %d BLUE" % [int(_team_scores[0]), int(_team_scores[1])]}

# --- HUD read helpers (SportsHUD polls these via runner._mode each frame) ---
func team_scores() -> Array:
	return _team_scores

func goal_cap() -> int:
	return _goal_cap

## WK-110 (SP-08): the kickoff tension call for the CURRENT score, read by SportsHUD when each countdown starts ({} = none).
## MATCH POINT = exactly one team is one goal (point) from the cap. GOLDEN GOAL = both are: a cap-1 tie, so the next goal wins
## the match. First-to-N has no clock, so there is no overtime phase; the name marks the next-goal-wins kickoff.  # WK-110
func tension_banner() -> Dictionary:   # WK-110
	if _goal_cap < 2 or _team_scores.size() < 2:   # WK-110: a 1-goal cap would call every 0-0 kickoff "golden"
		return {}
	var unit: String = "POINT" if _sport == "dropshot" else "GOAL"   # WK-110: Dropshot scores points (goal_word)
	var near: Array = []   # WK-110
	for t in range(2):   # WK-110
		if int(_team_scores[t]) == _goal_cap - 1:
			near.append(t)
	if near.size() == 2:   # WK-110
		return {"kind": "golden_goal", "team": -1, "title": "GOLDEN %s" % unit, "sub": "NEXT %s WINS" % unit}
	if near.size() == 1:   # WK-110
		var t: int = int(near[0])
		return {"kind": "match_point", "team": t, "title": "MATCH POINT", "team_name": str(TEAM_NAMES[t]),
			"color": TEAM_COLORS[t], "sub": "NEXT %s %s WINS" % [TEAM_NAMES[t], unit]}
	return {}

func last_scoring_team() -> int:
	return _last_scoring_team

func team_name(t: int) -> String:
	return TEAM_NAMES[t % TEAM_NAMES.size()]

func team_color(t: int) -> Color:
	return TEAM_COLORS[t % TEAM_COLORS.size()]

# --- internals ---
## Which team's goal was crossed (the DEFENDING team of the latched zone), or -1 if none latched.
func _latched_defending_team(runner) -> int:
	for z in runner.get_tree().get_nodes_in_group("goal_zone"):
		if z.scored:
			return int(z.team)
	return -1

## (Re)spawn the persistent stage Ball at arena centre. Frees any prior ball defensively (the previous
## one was already queued for free when _load_stage cleared _level_root). Added under _level_root so it
## is torn down automatically on the next stage reload.
func _spawn_ball(runner) -> void:
	if is_instance_valid(_ball):
		_ball.queue_free()
	_ball = BALL_SCRIPT.new()
	if _sport == "dropshot":
		_ball.configure_dropshot()   # floaty beach ball (Tuning dropshot_* block) — set BEFORE add_child
	elif _sport == "soccer":  # WK-109: only the Rocketball ball gets the power-shot tiers (Dropshot / Trials never)
		_ball.wk109_on = Tuning.wk109_power_shot  # WK-109
	runner._level_root.add_child(_ball)
	_ball.linear_velocity = Vector2.ZERO
	if _sport == "dropshot":
		# DROPSHOT (owner 2026-07-19): the ball waits in the MIDDLE, ABOVE the net, FROZEN through the
		# countdown; on GO (on_combat_start) it launches toward the team that scored last, so the pressure
		# to make the first touch is on the scorers.
		_ball.global_position = _dropshot_serve_point(runner)
	elif not _kickoff.is_empty():
		_ball.global_position = _kickoff["ball"]   # WK-104: the court's authored kickoff spot
	else:
		_ball.global_position = _kickoff_center(runner)
	# WK-104 (SP-02): GHOSTED until GO in EVERY sport — frozen (no fall/drift through the intro) and not live
	# (ignores player overlaps + hazard punts). on_combat_start -> Ball.go_live releases it.
	_ball.freeze = true
	_ball.live = false

## Snap each player to a mirrored end by team: team 0 -> the LEFT spawns, team 1 -> the RIGHT spawns.
## The runner's _spawn_at uses a fixed spawns[i % n] mapping that CANNOT satisfy both 1v1 and 2v2 team
## sides at once, so the team-aware placement is done here (spec §1 "both teams spawn at mirrored ends").
func _place_teams(runner) -> void:
	if _place_kickoff_formation(runner):
		return
	var spawns: Array = runner._spawns.duplicate()
	if spawns.size() < 2 or _teams.is_empty():
		return
	spawns.sort_custom(func(a, b): return a.x < b.x)
	var left_i: int = 0
	var right_i: int = spawns.size() - 1
	for i in range(runner.players.size()):
		var p = runner.players[i]
		if not is_instance_valid(p):
			continue
		var team: int = int(_teams[i]) if i < _teams.size() else (0 if i < runner.players.size() / 2 else 1)
		var pos: Vector2
		if team == 0:
			pos = spawns[left_i % spawns.size()]
			left_i += 1
		else:
			pos = spawns[maxi(0, right_i) % spawns.size()]
			right_i -= 1
		p.global_position = pos
		if p.has_method("respawn"):
			p.velocity = Vector2.ZERO

## WK-104 (SP-05) fair kickoff: place each team on the court's authored kickoff slots (team 0 as authored,
## team 1 mirrored about the ball's x), all equidistant from the ball. Seats rotate through their team's
## slots by stage parity so nobody owns a slot. False (legacy placement runs) when the court has no block or
## a team's size has no slot set (e.g. a defensive 3v3 overfill).
func _place_kickoff_formation(runner) -> bool:
	if _kickoff.is_empty() or _teams.is_empty():
		return false
	var count: Array = [0, 0]
	for i in range(mini(runner.players.size(), _teams.size())):
		count[int(_teams[i])] = int(count[int(_teams[i])]) + 1
	var slots: Dictionary = _kickoff["slots"]
	for t in range(2):
		if int(count[t]) > 0 and not slots.has(int(count[t])):
			return false
	var ball: Vector2 = _kickoff["ball"]
	var within: Array = [0, 0]
	for i in range(mini(runner.players.size(), _teams.size())):
		var p = runner.players[i]
		if not is_instance_valid(p):
			continue
		var t: int = int(_teams[i])
		var arr: Array = slots[int(count[t])]
		var pos: Vector2 = arr[(int(within[t]) + int(runner.stage_index)) % arr.size()]
		within[t] = int(within[t]) + 1
		if t == 1:
			pos.x = 2.0 * ball.x - pos.x   # mirror: symmetric by construction
		p.global_position = pos
		p.velocity = Vector2.ZERO
	if _wk249_kick_wanted(runner):   # WK-249 H3: THE KICK (false at once while Tuning.wk249_kick_rule == 0)
		_wk249_place_kick(runner, count)   # WK-249
	return true

## Kickoff centre: the middle of the pitch. Uses bounds centre X (symmetric court) and the stage-rect
## centre Y (mid-air over the bouncy floor) so the ball falls onto the floor and bounces = constant motion.
## DROPSHOT (owner item 5): the centre is the NET — the SERVE drops the ball onto one half instead.
## Serve flow (spec'd here): the team that CONCEDED the last point receives (they get first touch,
## volleyball serve-receive); before the first point the serve alternates by stage parity so neither
## side owns the opener. Offset = dropshot_serve_offset_frac of the court width from centre.
func _kickoff_center(runner) -> Vector2:
	var b: Rect2 = runner.bounds
	var sr: Rect2 = runner._stage_rect
	var x: float = b.get_center().x
	if _sport == "dropshot":
		var receive_team: int = 1 - _last_scoring_team if _last_scoring_team >= 0 else int(runner.stage_index) % 2
		var side: float = -1.0 if receive_team == 0 else 1.0   # team 0 = LEFT half, team 1 = RIGHT half
		x += side * b.size.x * Tuning.dropshot_serve_offset_frac
	return Vector2(x, sr.get_center().y)

## Mid-rally respawn on the player's TEAM side (owner item 3 — the runner's default _spawn_at(i) is
## index-cyclic and can drop a RED defender at a BLUE-side spawn in 2v2/DROPSHOT hole-falls). Mirrors
## _place_teams: sorted-by-x spawns; team 0 takes from the LEFT end, team 1 from the RIGHT, indexed
## by the player's within-team slot. null (no spawns/teams) -> runner default.
func respawn_position(runner, idx: int) -> Variant:
	if idx < 0 or idx >= _teams.size():
		return null
	var spawns: Array = runner._spawns.duplicate()
	if spawns.size() < 2:
		return null
	spawns.sort_custom(func(a, b): return a.x < b.x)
	var team: int = int(_teams[idx])
	var within: int = 0
	for i in range(idx):
		if int(_teams[i]) == team:
			within += 1
	if team == 0:
		return spawns[within % spawns.size()]
	return spawns[maxi(0, spawns.size() - 1 - (within % spawns.size()))]

# ------------------------------------------------------------------ WK-248 kickoff-zone seam (docs/specs/wk248_kickoff_hud_2026-12-06.md §7.2)
# The kickoff HUD (src/ui/KickoffZone.gd) keeps the countdown digits / KICK OFF! / SERVE! off the ball's predicted path. The UI only
# READS these: the prediction is built from the SAME release on_combat_start gives the ball (kickoff_release), never a copy of it.

## WK-248: the release the NEXT on_combat_start gives the held ball, from the same constants and branch order: {vels: [Vector2] (the
## extremes of the random toss; one vector for the Dropshot serve), hang_gravity, hang_s}. Branches = on_combat_start's: Dropshot serve
## (side rule _dropshot_serve_side) / WK-249 KICK pop (_wk249_stage.kick, only ever true with Tuning.wk249_kick_rule ON) / the
## WK-104 ref-drop toss.
func kickoff_release(runner) -> Dictionary:   # WK-248
	if _sport == "dropshot":   # WK-248
		var side: float = _dropshot_serve_side(runner)   # WK-248
		return {"vels": [Vector2(side * DROPSHOT_SERVE_SPEED_X, DROPSHOT_SERVE_SPEED_DOWN)], "hang_gravity": 1.0, "hang_s": 0.0}   # WK-248
	if bool(_wk249_stage.get("kick", false)):   # WK-248: the WK-249 KICK pop (on_combat_start's first branch)
		return {"vels": [Vector2(0.0, -minf(Tuning.wk249_toss_min, Tuning.wk249_toss_max)), Vector2(0.0, -maxf(Tuning.wk249_toss_min, Tuning.wk249_toss_max))],   # WK-248
			"hang_gravity": Tuning.wk249_hang_gravity, "hang_s": Tuning.wk249_hang_s}   # WK-248
	return {"vels": [Vector2(0.0, -minf(Tuning.sports_kickoff_toss_min, Tuning.sports_kickoff_toss_max)),   # WK-248
		Vector2(0.0, -maxf(Tuning.sports_kickoff_toss_min, Tuning.sports_kickoff_toss_max))],   # WK-248
		"hang_gravity": Tuning.sports_kickoff_hang_gravity, "hang_s": Tuning.sports_kickoff_hang_s}   # WK-248

## WK-248: the Dropshot serve side (-1 = toward the LEFT half, +1 = RIGHT): the LAST SCORER's half; before the first point by stage
## parity (owner 2026-07-19 pressure inversion). The serve and the kickoff-zone prediction share this rule.
func _dropshot_serve_side(runner) -> float:   # WK-248
	var serve_team: int = _last_scoring_team if _last_scoring_team >= 0 else int(runner.stage_index) % 2   # WK-248
	return -1.0 if serve_team == 0 else 1.0   # WK-248: team 0 defends the LEFT half, team 1 the RIGHT

## WK-248 (GameMode seam): every path kickoff_release can give the held ball, simulated UNTOUCHED (no touch is assumed: the untouched
## drop is real) at the physics rate and sampled every `step_s` for `horizon_s`. Gravity = the field gravity at the ball x the ball's
## gravity_mult x the hang fraction (until hang_s), the ball's max-speed cap and the project linear damp; surfaces (the ball's own
## collision mask) stop and bounce it (restitution), so the toss is clamped at the ceiling face exactly as the real ball is.
func kickoff_ball_paths(runner, horizon_s: float, step_s: float) -> Array:   # WK-248
	var out: Array = []   # WK-248
	if not is_instance_valid(_ball) or not _ball.is_inside_tree():   # WK-248
		return out   # WK-248
	var rel: Dictionary = kickoff_release(runner)   # WK-248
	var space: PhysicsDirectSpaceState2D = _ball.get_world_2d().direct_space_state   # WK-248
	var q := PhysicsShapeQueryParameters2D.new()   # WK-248
	var cs := CircleShape2D.new()   # WK-248
	cs.radius = float(_ball.radius)   # WK-248
	q.shape = cs   # WK-248
	q.collision_mask = _ball.collision_mask   # WK-248
	q.exclude = [_ball.get_rid()]   # WK-248
	var hz: float = float(maxi(1, Engine.physics_ticks_per_second))   # WK-248
	var dt: float = 1.0 / hz   # WK-248
	var damp: float = float(ProjectSettings.get_setting("physics/2d/default_linear_damp", 0.1))   # WK-248
	if _ball.linear_damp_mode == RigidBody2D.DAMP_MODE_REPLACE:   # WK-248
		damp = _ball.linear_damp   # WK-248
	else:   # WK-248
		damp += _ball.linear_damp   # WK-248
	var n: int = int(ceil(horizon_s / dt))   # WK-248
	var every: int = maxi(1, int(round(step_s / dt)))   # WK-248
	for v0 in (rel["vels"] as Array):   # WK-248
		var p: Vector2 = _ball.global_position   # WK-248
		var v: Vector2 = v0   # WK-248
		var pts := PackedVector2Array([p])   # WK-248
		for k in range(1, n + 1):   # WK-248
			var t: float = float(k) * dt   # WK-248
			var hang: bool = float(rel["hang_s"]) > 0.0 and t <= float(rel["hang_s"])   # WK-248
			var gm: float = float(_ball.gravity_mult) * (float(rel["hang_gravity"]) if hang else 1.0)   # WK-248
			v += GravityField.get_gravity_at(p) * gm * dt   # WK-248
			v = v.limit_length(float(_ball.max_speed))   # WK-248
			v *= maxf(0.0, 1.0 - damp * dt)   # WK-248
			var motion: Vector2 = v * dt   # WK-248
			q.transform = Transform2D(0.0, p)   # WK-248
			q.motion = motion   # WK-248
			var hit: PackedFloat32Array = space.cast_motion(q)   # WK-248: [safe, unsafe] fractions (1, 1 = clear)
			if hit.size() >= 2 and hit[0] < 1.0:   # WK-248: a surface: stop on it and bounce
				var nrm := Vector2.ZERO   # WK-248
				q.transform = Transform2D(0.0, p + motion * hit[1])   # WK-248
				q.motion = Vector2.ZERO   # WK-248
				var info: Dictionary = space.get_rest_info(q)   # WK-248
				if not info.is_empty():   # WK-248
					nrm = info["normal"]   # WK-248
				p += motion * hit[0]   # WK-248
				if nrm != Vector2.ZERO:   # WK-248
					v = v.bounce(nrm) * float(_ball.restitution)   # WK-248
				else:   # WK-248
					v = Vector2.ZERO   # WK-248
			else:   # WK-248
				p += motion   # WK-248
			if k % every == 0:   # WK-248
				pts.append(p)   # WK-248
		out.append(pts)   # WK-248
	return out   # WK-248
