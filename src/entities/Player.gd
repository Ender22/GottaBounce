class_name Player
extends CharacterBody2D
## The creature. P1 bounce · P2 jetpack/fuel/super-boost · P3 smash knockback + hitstun + death.
## Consumes an InputIntent provider (INV-8). Smashable/Killable via shared contracts.
##
## Visuals: bouncer character sprites (assets/characters/bouncer_<skin>_idle.png), facing flip,
## code squash/stretch + squash-pose swap on bounce, contact shadow, textureless exhaust.
## The physics below is the hard-won tuned core: ported unchanged.

const LAYER_PLAYERS := 1 << 0
const MASK_SURFACES := 1 << 2
const BODY_RADIUS := 44.0
const TUMBLE_SPEED := 9.4            # rad/s spin while stunned (~540 deg/s)

# --- VFX telegraphy (v1_vfx_telegraphy.md). Pure COMMUNICATION constants — they never touch the
# sim (movement/launch/hitstun/fuel are read-only here). Kept local like BODY_RADIUS/TUMBLE_SPEED
# (Tuning.gd is for FEEL constants; these are visual, matching the codebase's existing pattern). ---
const FIRE_TEX := "res://assets/particles/fire_01.png"     # boost flame core (soft warm blob)
const GLOW_TEX := "res://assets/particles/glow_01.png"     # super-charge gather halo
const STREAK_MIN_SPEED := 1000.0    # §2: only a real LAUNCH streaks (boost caps at 800; a smash exits >1300)
const STREAK_MAX_POINTS := 16       # ribbon history cap
const STREAK_SEG := 24.0            # min px between recorded ribbon points

var provider
var fuel: float
var _last_aim := Vector2.UP
var _supercharge_timer := 0.0
var _stun_timer := 0.0
var _spin_vel := 0.0            # hit-solidity tumble (kill-zone spec §3.2): angular_kick from a smash,
                               # applied to _body while stunned, decays over the hitstun window.
var _smash_cd := 0.0
var _shove_cd := 0.0           # rate-limits the mutual body-check push (spec §2.3)
var _dead := false
var _flash_timer := 0.0
var _squash_timer := 0.0
var _spawn_protect := 0.0      # brief post-respawn invulnerability (anti spawn-smash)
var _respawn_phys_frame := -1000   # WK-112 BUG-1: Engine physics frame of my last respawn() (see overlap_is_stale)
var _deform_cd := 0.0          # throttles the cosmetic surface squash (not the bounce itself)
const SPAWN_PROTECT_TIME := 1.3

# powerup state (docs/specs/v1_powerups.md) — set/cleared by PowerupSystem.
var held_powerup := ""       # one held slot (spec §2)
var active_powerup := ""     # QA hook (spec §2): id of the running timed effect
var powerup_time_left := 0.0 # QA hook: seconds left on active_powerup
var fuel_locked := false     # Unlimited Boost: fuel pinned at max
var invincible := false      # Star: zero impulse/hitstun from players
var contact_launch := false  # Star: any body contact launches the other player
var counter_active := false  # Counter Shield: live parry window
var bounce_mult := 1.0       # Mega Bounce
var wk169_launch_mult := 1.0  # WK-169 L3 ROWDY ARENA: x tier bounce launch speed, set ONLY by ShowdownDirector (1.0 = today)
var rainbow := false         # Star telegraphy: rainbow hue-cycle tint
var silhouette := false      # Black Hole telegraphy: silhouette-dark body
var channel_broken := false  # Black Hole: smashed mid-channel (cancelled, no fuel refill)
var speed_mult := 1.0        # per-match modifier (e.g. Double-Speed Boost)
var slow_factor := 1.0       # Slow-Mo powerup (deferred; others slowed)
var wings_flaps := 0         # Wings powerup (deferred; flap count remaining)
var _channel_timer := 0.0    # Black Hole channel
var _pulled := 0.0           # being pulled by a black hole right now (drift auto-brake off)
var _aim_active := false     # stick past deadzone this frame (Ring of Fire launch direction)
var _super_recent := 0.0     # super_active window: just fired a super (smash license, spec §2.1;
                             # also the deliberate-attack flag vs Black Hole channelers)
var _stunned_by = null       # who put me in the CURRENT hitstun (Player or null). Pairwise smash
                             # immunity: my stunned flying body is a weapon against everyone EXCEPT
                             # my stunner (never a free counter-smash back at them), and THEY get
                             # the kill credit for anyone my body hits. Cleared when hitstun ends.
var _boosting_now := false
var qa_grip_raised := 0      # WK-95 M7 debug counter: frames where the steering grip RAISED |v| (must stay 0)
# --- un-charged super boost v2 (lethality spec §1): press = AIM hover, release/2s = full blast ---
var _sb_aiming := false      # in the AIM state right now
var _sb_aim_t := 0.0         # seconds spent aiming (auto-fire at Tuning.super_aim_max)
var _sb_aim_dir := Vector2.UP  # last-stick aim during THIS aim window (never steered = straight up)
var _sb_lockout := 0.0       # refire lockout countdown (buffer-spam guard)
var _sb_buffer := 0.0        # buffered super press during hitstun (fires aim on first free frame)
var _sb_was_held := false
var _boost_was_held := false
var secs_since_input := 0.0  # idle-hunt bookkeeping (spec §3.2 rule 3): reset on boost/super input,
                             # ticked by the match mode during COMBAT only
const WINGS_FLAP_IMPULSE := 540.0
var _down_angle := PI * 0.5    # local-gravity direction angle (for body orientation, P8)
var last_attacker = null       # for kill credit (P9); cleared after a couple seconds
var skin := "pink"             # character sprite color (set by the mode before add_child)
## WK-244c: the sports team whose TEAM RIM this goat wears (-1 = none) and its colour. Set by PartyMatch before add_child, only
## in a sports mode with Tuning.wk244c_rim_on(). Presentation only: no collider, physics or feel change.  # WK-244c
var wk244c_team: int = -1  # WK-244c
var wk244c_team_color: Color = Color.WHITE  # WK-244c
var _wk244c_rim: Sprite2D = null  # WK-244c: behind the body sprite (its child, show_behind_parent), same texture in a grown quad
var _wk244c_tw: Tween = null  # WK-244c: the kickoff suit-up stroke
var _wk244c_flame: Texture2D = null  # WK-244c F1: this goat's charge flame mask (the rim's silhouette skips it in the charge pose)
var _wk244c_pack: ShaderMaterial = null  # WK-244c round 3: the team-jetpack material on the body sprite
var _wk244c_pack_ovl: ShaderMaterial = null  # WK-244c: its copy on the damage overlay (damage_overlay on: the pack keeps its team hue)
var _wk244c_pack_masks: Dictionary = {}  # WK-244c: pose texture -> [mask Texture2D, mask path, pack median luma]
var _wk244c_pack_tex: Texture2D = null  # WK-244c: the pose texture the pack uniforms were last set for
static var _wk244c_pack_median: Dictionary = {}  # WK-244c: masks/pack_median.json, loaded once
# v2 character feel deltas (docs/specs/v2_character_feel_deltas.md): the thin additive multiplier
# layer. Set by the mode BEFORE add_child so _ready() can size the collider from it. Defaults to a
# Standard (all-identity) profile so a Player built without one (dev/test) behaves exactly as today.
var profile: CharacterProfile = null
var _radius := BODY_RADIUS     # per-instance body radius = BODY_RADIUS * profile.eff_size() (collider == art)
var _attacker_timer := 0.0
var _attacker_age := 0.0        # v2_kill_shape §3: seconds since last_attacker was set. The record is
                                # RETAINED for kill_credit_window_ringout (6.0); kill() gates the credit
                                # by cause (ring_out uses 6.0, everything else the 4.0 standard).
# --- Damage system (kill-zone recovery spec v3 §12 — replaces the compounding sting) ---
var damage_level: int = 0          # §12.1: transient reeling state 0 (healthy) / 1 / 2. Caps at 2, heals
                                   # FULLY to 0 (never partial) after dmg_heal_time with no qualifying hit.
var _dmg_heal_t: float = 0.0       # §12.1/12.5: heal countdown; a qualifying hit re-arms it to dmg_heal_time.
var _last_sting_applied := 0.0     # §8 QA feed: the fuel the last qualifying sting actually drained
var _last_hazard_contact_msec: int = 0   # v1_moving_hazard §2: ticks_msec of the last hazard shove
                                         # (WY1 instrumentation — "void death within ~1.5s of a hazard").

# --- WK-128 fuel integrity (docs/specs/wk128_fuel_exploits_2026-11-14.md §4). Fuel-LEDGER state only — no physics.
# (a) relight bill R1-R5: an "episode" runs from a free light to the next paying contact / respawn / hitstun end /
# super fire. Inside it, every fresh press after the first pays drain x min(coast gap, Tuning.boost_relight_bill_max).
var _rl_lit := false          # this episode has already lit the jetpack (the next fresh press is billed)
var _rl_gap := 0.0            # s since boosting last stopped (physics time, R4)
var _rl_bill := 0.0           # fuel the last re-light actually paid (refunded by a paying contact within the grace, R3)
var _rl_bill_t := 0.0         # grace countdown for that refund
var _rl_ep_clock := 0.0       # QA P-a1: s since this episode's first light
var _rl_ep_spend := 0.0       # QA P-a1: fuel spent (thrust drain + bills) since this episode's first light
var _rl_ep_flagged := false
# (b) refund integrity F1-F6: faces that paid and have not yet re-armed. key -> {p: pay position, n: outward normal,
# e: re-arm distance, m: max excursion reached, r: round collider, c: round centre}. Faces start armed (absent).
var _faces: Dictionary = {}
var _last_pay_key := ""       # the most recent paying face (bot refuel-wait reads it via refund_rearm_pending)
var _bumper_pay_cd := 0.0     # Alt B (spec §10): s until a bumper may pay this player again (Tuning.bumper_refund_cooldown)
# Dribble detector (QA telemetry only, §7.4): >= DRIBBLE_CONTACTS consecutive contacts on one face with the body never
# getting a real bounce's height away in between. Uses FIXED spec thresholds (not the Tuning gate, which A/B can switch
# off) so the pathology is measured identically in both arms.
const DRIBBLE_CONTACTS := 3
const DRIBBLE_FRAC := 0.9
const DRIBBLE_MIN_PX := 60.0
const DRIBBLE_BUMPER_PX := 200.0
var _drb_key := ""
var _drb_n := 0
var _drb_p := Vector2.ZERO
var _drb_nrm := Vector2.UP
var _drb_e := 0.0
var _drb_r := false
var _drb_c := Vector2.ZERO
## §8 per-player telemetry (QA feed). Bots: reset per stage with InputBot.reset_motion_health and reported through
## motion_health() into round_stats.motion_health; anyone: read wk128_stats() via gbplay eval.
var wk128 := {}
# WK-135 (docs/specs/wk135_bumper_min_bounce_2026-11-15.md §5/§8) motion-health detectors, written into the same wk128
# dict so they reach round_stats. QA telemetry only; FIXED spec thresholds (not Tuning) so both A/B arms measure the same.
const REST_SPEED := 20.0        # rest_episodes: speed below this ...
const REST_TIME := 0.5          # ... for this long while touching a surface (an INV-11 pathology: must be 0)
const REST_TOUCH_GAP := 0.1     # "touching" = a resolved contact within this many s
const PIN_CONTACTS := 6         # bumper_pin_episodes: >= this many contacts with ONE bumper face ...
const PIN_WINDOW := 1.0         # ... within this many s
var _wk135_clock := 0.0         # physics s (detectors)
var _last_contact_t := -INF     # clock of the last resolved surface contact
var _rest_t := 0.0
var _in_rest := false
var _contact_times: Array = []  # clocks of contacts in the last 1 s (surface_contacts_per_s_max)
var _pin_key := ""
var _pin_times: Array = []
var _in_pin := false
# WK-135 phase 2 (spec §4.2 C1-C6). Face classes for bumper contacts + the C4 liveness valve. _faces entries also carry  # WK-135
# "t" (the _wk135_clock of the payout); a face whose payout is >= Tuning.refund_rearm_timeout old moves to _valve_armed  # WK-135
# (re-armed by TIME) and stays there until it pays again (counted as refunds_timeout_rearm) or re-arms by distance anyway.  # WK-135
const WK135_FLOOR := 0          # C1 face classes  # WK-135
const WK135_WALL := 1           # WK-135
const WK135_CEILING := 2        # WK-135
var _valve_armed: Dictionary = {}   # key -> the _faces record it left by timeout  # WK-135
var _wk135_valve_pay := false       # the contact being judged right now pays through the valve (read by _on_bounced)  # WK-135
var _valve_log: Array = []          # [clock, fuel] of recent valve payouts (qa_valve_over_natural, invariant #16)  # WK-135
var _valve_over := false            # WK-135
# WK-175 (docs/specs/wk175_refund_gates_retune_2026-11-16.md §4.5) telemetry. FIXED thresholds, measured identically in every arm.  # WK-175
const WK175_HUG_WINDOW := 1.0       # s: a WALL contact with another contact on the same face key this recently is a "hug"  # WK-175
const WK175_ZERO_FUEL := 1.0        # fuel below this counts toward zero_fuel_alive_max_s  # WK-175
var _wk175_wall_last: Dictionary = {}   # face key -> _wk135_clock of its last WALL-class contact (hug test)  # WK-175
var _wk175_pay_key := ""                # face key of the contact being paid right now (per-face valve log)  # WK-175
var _wk175_valve_face: Dictionary = {}  # face key -> {"log": [[clock, fuel]...], "over": bool} (invariant #16 per face)  # WK-175
var _wk175_zero_t := 0.0                # current unbroken alive streak at fuel < WK175_ZERO_FUEL  # WK-175
# WK-175c wall refund feedback (Tuning WK-175c block): EventBus.wall_refund_cue on a WALL-class gated contact while WR is live.  # WK-175c
var _wk175c_cls := -1                   # face class of the contact _wk128_contact_pays judged last (WK135_*)  # WK-175c
var _wk175c_family: StringName = &"?"   # mode family for the per-mode gate scope: brawl / trials / sports, "" = no mode, "?" = unresolved  # WK-175c
var _wk175c_pay_t := -100.0             # _wk135_clock of this goat's last emitted PAID cue (rate limit)  # WK-175c
var _wk175c_tok_t := -100.0             # _wk135_clock of this goat's last emitted tok cue (rate limit)  # WK-175c
var _wk175c_paid_key := ""              # WK-175e: face key of this goat's last PAYING wall contact (cue or not)  # WK-175c
var _wk175c_paid_clock := -100.0        # WK-175e: _wk135_clock of it (tok-after-pay suppression, same face only)  # WK-175c
var _wk175c_flare_t := 0.0              # s left on the paying-wall jetpack flare  # WK-175c
var _wk175c_glow: Sprite2D              # additive nozzle glow of the flare (null if GLOW_TEX absent)  # WK-175c
var wk175c_cues := {"ding": 0, "tok": 0, "rate_limited": 0, "tok_after_pay": 0}   # QA counters: cues emitted / swallowed by the per-goat gaps / WK-175e same-face tok-after-pay  # WK-175c
# WK-136 (CD3-04a) telemetry: a BILLED re-light's burn, so QA can count presses that ran dry under 0.1 s of thrust.  # WK-136
const WK136_MIN_BURN := 0.1     # s: spec threshold (12 ticks at 120 tps). FIXED, not Tuning, so both A/B arms measure the same  # WK-136
var _wk136_burn_t := -1.0       # s of thrust since the last billed re-light (-1 = not tracking)  # WK-136
# WK-48 dry-tank sputter (Tuning WK-48 block): cough clock + flame flicker + soot puff while boost is held below the super minimum.  # WK-48
const WK48_PUFF_TEX := "res://assets/fx/puff_soft.png"   # WK-48 (the WK-175c tok puff blob; soot-tinted here)
const WK48_PUFF_WINDOW := 0.07  # s the puff emitter stays open per cough (amount is sized so a window = ~Tuning.wk48_puff_amount blobs)  # WK-48
var _wk48_on := false           # sputtering this frame (boost held, fuel < super_boost_min_fuel, none of the exclusions)  # WK-48
var _wk48_dry := false          # the current cough cycle is a DRY one (empty tank: no thrust, no flame)  # WK-48
var _wk48_t := 0.0              # s left in the current cough cycle  # WK-48
var _wk48_cycle := 1.0          # s length of the current cough cycle (jittered)  # WK-48
var _wk48_puff_t := 0.0         # s the puff emitter stays open  # WK-48
var _wk48_puff: CPUParticles2D  # soot puff out of the nozzle, one short window per cough  # WK-48
var _wk240_puff_pale: CPUParticles2D = null   # WK-240: the pale half of the two-tone cough puff (null = WK-240 off)
var _wk48_rng := RandomNumberGenerator.new()   # WK-48: private jitter RNG, so the tell never shifts the global RNG the bots / sim draw from
var wk48_stats := {"coughs": 0, "dry_coughs": 0, "frames": 0}   # QA counters (gbplay eval): coughs emitted, of them dry, physics frames sputtering  # WK-48
# WK-232b refused-super cue (Tuning WK-232b block): a fresh dry super press is latched, then resolved once the buffer had its chance.  # WK-232b
var _wk232b_pend := false        # a refused fresh press is waiting to resolve (rescued / cancelled / emitted)  # WK-232b
var _wk232b_age := 0.0           # s since that press edge  # WK-232b
var _wk232b_gap_t := 0.0         # s left before this goat may cue again (Tuning.wk232b_gap_s)  # WK-232b
var _wk232b_shake_t := 0.0       # s left on the visual "nope" shake (sprite position only)  # WK-232b
var wk232b_stats := {"pressed_dry": 0, "rescued": 0, "cancelled": 0, "gapped": 0, "emitted": 0, "air": 0}   # QA counters (gbplay eval)  # WK-232b

## WK-48: true while this goat's jetpack is sputtering (the dry-tank tell is showing).  # WK-48
func is_sputtering() -> bool:  # WK-48
	return _wk48_on  # WK-48
# WK-20d R2-R4 (docs/specs/wk20d_brawl_pacing_2026-11-15.md §4.2-4.4). BRAWL-only rules, each OFF by default in Tuning.  # WK-20d
# Per-super window record, opened by _fire_super and judged when the super_active window (0.45 s) closes.  # WK-20d
var _wk20d_mode := -1           # 1 = BRAWL rules apply, 0 = not BRAWL, -1 = not resolved yet (GameMode seam via the runner)  # WK-20d
var _w_track := false           # a _fire_super window is open  # WK-20d
var _w_fuel_at_fire := 0.0      # fuel when that super fired  # WK-20d
var _w_contact := false         # any smash branch ran (incl. protected / Star / Counter targets, props) or a head-bounce  # WK-20d
var _w_landed := false          # a smash_landed was emitted for this super (victim actually took the hit)  # WK-20d
var _w_surface := false         # any surface contact since firing  # WK-20d
var _w_paid := false            # a paying contact since firing  # WK-20d
var _w_stunned := false         # in hitstun at any point in the window  # WK-20d
var _w_locked := false          # fuel_locked (Unlimited Boost) at any point in the window  # WK-20d
var _w_channel := false         # Black Hole channel at any point in the window  # WK-20d
var _wb_t := -1.0               # R3 whiff brake: s since the brake started (-1 = not braking)  # WK-20d
var _wb_v0 := 0.0               # R3: speed when the window closed  # WK-20d
var _wb_dir := Vector2.ZERO     # R3: travel direction at the window close (the brake never reverses it)  # WK-20d
var _wb_reached := false        # R3 QA: reached <= 750 px/s within 0.20 s of the window close  # WK-20d
var _wr_block := false          # R4 re-arm gate: a fumble reserve was granted; no super arms until the next paying contact  # WK-20d
var _wt_unlock_t := INF         # R2 QA: s since spawn protection ended (INF = never protected this life)  # WK-20d

func damage_launch_mult() -> float:
	# §12.3: victim's pre-hit launch multiplier (x1.0 / x1.33 / x1.66), indexed by damage_level.
	return Tuning.dmg_launch_mult[damage_level]

# --- character sprite constants (art brief: eyeballed in-game vs the 44px collider) ---
const SPRITE_BALL_FRAC := 0.66      # the round body is ~66% of the idle texture width (rest = jetpack)
# WK-241h: the IDLE pose now frames per goat from PlayerIdentity.SKIN_FRAMING (ball_center / ball_frac, measured per skin;
# the six spread too far for one constant). This shared value remains the CHARGE pose framing (unchanged) and the
# fallback for art without a row (PlayerIdentity.DEFAULT_FRAMING mirrors it).
const SPRITE_BALL_CENTER := Vector2(0.57, 0.51)   # ball center as a fraction of the texture  # WK-241h: charge pose + fallback
const SQUASH_SWAP_TIME := 0.12      # pink swaps to its squash pose for this long on bounce
const SHADOW_MAX_HEIGHT := 120.0    # contact shadow fades out above this height (art brief §3)

func is_boosting() -> bool:
	return _boosting_now

func get_aim() -> Vector2:
	return _last_aim

func is_super_aiming() -> bool:
	return _sb_aiming

## WK-232b (AD fix 1): the live THRUST direction the flame uses this frame (stick if held, else straight up). The flame's nozzle is
## at -this * 44 (_update_visual). get_aim() is the LAST stick aim, which differs from the flame when the stick is neutral.  # WK-232b
func wk232b_thrust_dir() -> Vector2:  # WK-232b
	return _last_aim if _aim_active else Vector2.UP  # WK-232b

## WK-20e (LivingCues padlock badge): the super button is held right now (last polled intent; false through hitstun).
func is_super_held() -> bool:  # WK-20e
	return _sb_was_held

func get_super_aim_dir() -> Vector2:
	return _sb_aim_dir

func is_super_active() -> bool:
	return _super_recent > 0.0

## Seconds left on the transient-damage heal countdown (v1_kill_economy §2c: the bot's flee-worth gate).
func heal_time_left() -> float:
	return _dmg_heal_t

func in_hitstun() -> bool:
	return _stun_timer > 0.0

## Seconds of post-(re)spawn invulnerability left (the blink). Every fighter blinks for the first
## SPAWN_PROTECT_TIME after BOUNCE. Bots read it (WK-127): a human sees the blink and won't super at it.
func spawn_protect_left() -> float:
	return _spawn_protect

var _body: Node2D                  # body root (squash/tumble applies here)
var _skin_flip: Node2D             # facing flip (scale.x = ±1), separate from squash scale
var _sprite: Sprite2D              # character sprite (idle / squash pose)
var _dmg_overlay: Sprite2D         # crimson damage flush (lerp-to-red overlay), normal/alpha blend
var _idle_tex: Texture2D
var _squash_tex: Texture2D         # squash pose (art pass #2; null = scale-squash only)
var _charge_tex: Texture2D         # horns-forward super-charge pose (art pass #2; null = idle)
var _charge_flight_t := 0.0        # keeps the charge pose through the super LAUNCH read (post-fire)
const CHARGE_FLIGHT_TIME := 0.35   # s of horns-first read after the super fires (visual only)
var _sprite_scale := 1.0
var _wk241h_frame: Dictionary = PlayerIdentity.DEFAULT_FRAMING   # WK-241h: this goat's idle framing (ball_center / ball_frac)
var _pose := &"idle"            # current sprite pose: idle | squash | charge
var _facing := 1
var _shadow: Polygon2D             # contact shadow ellipse (top_level, sits on the surface below)
var _anim_t := 0.0
var _fire: CPUParticles2D
var _smoke: CPUParticles2D
var _fire_grad_normal: Gradient        # stock orange exhaust ramp
var _wk239_core: CPUParticles2D = null   # WK-239: additive hot-core twin of _fire (then _fire itself draws MIX); null = WK-239 off
var _wk239_src_ramp: Gradient = null     # WK-239: _fire ramp the core was last derived from
var _wk239_src_life := -1.0              # WK-239: _fire lifetime the core was last derived from
var _fire_grad_cyan: Gradient          # Unlimited Boost: cyan afterburner (spec 3.2)
var _fire_cyan_now := false            # transition latch (lifetime writes restart the emitter)
var _streak: Line2D                # §2: knockback jetstream ribbon (top_level, world-space points)
var _streak_pts := PackedVector2Array()
# v11 cosmetic flair (v11_cosmetic_unlock_track.md §2.3): the equipped catalog entry for THIS entity
# ({} = stock). Set by the runner BEFORE add_child, for the human P1 only and never in SPORTS. Pure
# presentation — re-parameterizes existing VFX channels; reads/writes no physics or Tuning value.
var flair: Dictionary = {}
var _fire_grad_flair: Gradient = null   # neutral-state exhaust flair ramp (null = stock orange)
var _flair_rainbow := false             # streak marquee: hue-cycle the gradient COLORS only
var _flair_cycle_hz := 0.9
# WK-23/24 attribution presentation (audit D-06 / D-02 part 2). READS credit state (last_attacker /
# _stunned_by), never writes it. identity_resolver = the runner (PartyMatch: color_of_player(p) — which
# is player_color(i) — and is_off_stage(p)); null (dev/headless) falls back to the skin colour.
var identity_resolver = null
var show_last_touch := true             # runner sets false where kill credit is not the point (SPORTS)
var _touch_ring: Line2D                 # thin attacker-coloured ring: "whose kill this will be"
var _touch_ring_bg: Line2D              # dark chocolate backing (contrast on any backdrop)
var _touch_ring_r := -1.0               # radius the ring points were built for
var _streak_base_grad: Gradient         # stock (or flair) streak gradient — used when no attacker is known
var _streak_tint_grad: Gradient         # attacker-tinted streak gradient (rebuilt only on colour change)
var _streak_tint_col := Color(0, 0, 0, 0)
var _charge_glow: Sprite2D         # §3: super-charge gather halo (additive; null if GLOW_TEX absent)
var _arrow: Polygon2D
var _charge_ring: Line2D
var _ring_bg: Line2D               # dark backing ring under the fuse ring (contrast on any bg, §1.4)
var _hit_area: Area2D

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = LAYER_PLAYERS
	collision_mask = MASK_SURFACES
	add_to_group("impulsable")   # explosions can fling players (INV-3)
	add_to_group("players")      # powerups (slow-mo / black hole) act on the group
	fuel = Tuning.fuel_max

	# v2 feel deltas: resolve the profile (Standard fallback) and derive the per-instance radius.
	# size_scale scales the COLLIDER and the drawn ball TOGETHER (art bible: collider == art), so the
	# CircleShape2D radius always equals the drawn body radius at every size. Standard = 44.0 (x1.0).
	if profile == null:
		profile = CharacterProfiles.standard()
	_radius = BODY_RADIUS * profile.eff_size()

	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = _radius
	cs.shape = circle
	add_child(cs)

	# Contact shadow: soft ellipse on the surface below (top_level so it never rotates/squashes
	# with the body). Added first so everything else draws over it. Art brief §3 — do not skip.
	_shadow = Polygon2D.new()
	_shadow.top_level = true
	var spts := PackedVector2Array()
	for i in range(24):
		var a := TAU * (float(i) / 24.0)
		spts.append(Vector2(cos(a) * _radius * 1.35, sin(a) * _radius * 0.36))
	_shadow.polygon = spts
	_shadow.color = Color(0.118, 0.169, 0.251, 0.30)   # #1E2B40
	_shadow.visible = false
	add_child(_shadow)

	# Jetpack exhaust: smoke behind, fire in front. Both world-space so they trail behind movement.
	# (The jetpack itself is baked into the character sprite.)
	_smoke = _make_exhaust(false)
	add_child(_smoke)
	_fire = _make_exhaust(true)
	add_child(_fire)
	_fire_grad_normal = _fire.color_ramp
	if Tuning.wk239_on:   # WK-239: additive only for a short hot core, drawn over a MIX tail (additive clipped to lemon on day skies)
		_wk239_core = Juice.wk239_make_core(_fire, Tuning.wk239_core_s)   # WK-239
		_wk239_core.name = "WK239Core"   # WK-239
		_fire.material = null   # WK-239: the tail is normal (MIX) blend
		add_child(_wk239_core)   # WK-239: after _fire -> draws on top of it
		_wk239_src_ramp = _fire.color_ramp   # WK-239
		_wk239_src_life = _fire.lifetime   # WK-239
	var blobs48: float = float(Tuning.wk48_puff_amount) * (0.5 if Tuning.wk240_on else 1.0)   # WK-240: two tones share the blobs
	if Tuning.wk240_on:   # WK-240: the pale half, drawn UNDER the soot half (pale on top washed the dark soot out on day skies)
		_wk240_puff_pale = _wk48_make_puff(Tuning.wk48_puff_soot_pale, blobs48)   # WK-240
		add_child(_wk240_puff_pale)   # WK-240
	_wk48_puff = _wk48_make_puff(Tuning.wk48_puff_soot, blobs48)   # WK-48 dry-tank soot puff (over the flame)
	add_child(_wk48_puff)   # WK-48

	# §2 KNOCKBACK jetstream: a thick white cartoon speed-streak trailing a LAUNCHED (stunned +
	# fast) body from the impact point to its current position. Line2D ribbon in world space
	# (top_level) so it stays glued to the flight path; width/opacity scale with live speed and it
	# fades as the body slows. Added BEFORE _body so it draws under the character silhouette.
	_streak = Line2D.new()
	_streak.top_level = true
	_streak.joint_mode = Line2D.LINE_JOINT_ROUND
	_streak.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_streak.end_cap_mode = Line2D.LINE_CAP_ROUND
	_streak.default_color = Color(1.0, 1.0, 1.0, 1.0)
	var wc := Curve.new()
	wc.add_point(Vector2(0.0, 0.12))   # tail (oldest point) thin
	wc.add_point(Vector2(1.0, 1.0))    # head (at the body) full width
	_streak.width_curve = wc
	var sg := Gradient.new()
	# tail feathers to transparent, bright near the body. WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	sg.offsets = PackedFloat32Array([0.0, 0.55, 1.0])   # WK-235
	sg.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 0.0), Color(1.0, 1.0, 1.0, Tuning.streak_mid_alpha), Color(1.0, 1.0, 1.0, Tuning.streak_head_alpha)])   # WK-235: art-director 5823ab3 keeps the bold approved look (0.95 / 1.0)
	_streak.gradient = sg
	_streak.visible = false
	add_child(_streak)

	# §3 SUPER-CHARGE gather halo: a soft additive glow on the body that brightens & saturates
	# yellow->orange->red as the fuse burns. Guarded so a missing PNG just skips it (no crash).
	if ResourceLoader.exists(GLOW_TEX):
		_charge_glow = Sprite2D.new()
		_charge_glow.texture = load(GLOW_TEX)
		_charge_glow.visible = false
		var gm := CanvasItemMaterial.new()
		gm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_charge_glow.material = gm
		add_child(_charge_glow)
		_wk175c_glow = Sprite2D.new()   # WK-175c: paying-wall flare glow at the nozzle (same soft blob, additive)
		_wk175c_glow.texture = _charge_glow.texture   # WK-175c
		_wk175c_glow.visible = false   # WK-175c
		var gm2 := CanvasItemMaterial.new()   # WK-175c
		gm2.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD   # WK-175c
		_wk175c_glow.material = gm2   # WK-175c
		add_child(_wk175c_glow)   # WK-175c
	_fire_grad_cyan = Gradient.new()   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	_fire_grad_cyan.offsets = PackedFloat32Array([0.0, 0.3, 1.0])   # WK-235
	_fire_grad_cyan.colors = PackedColorArray([Color(0.6, 1.0, 1.0, 1.0), Color(0.05, 0.65, 1.0, 1.0), Color(0.0, 0.2, 0.9, 0.0)])   # WK-235

	# Character sprite: per-skin idle texture; pink also carries a squash pose for bounces.
	# Scaled so the round body reads ~2.2x the collider radius wide (art bleeds past physics —
	# toys are fluffy). Facing lives on its own node so squash scale and flip never fight.
	_body = Node2D.new()
	add_child(_body)
	_skin_flip = Node2D.new()
	_body.add_child(_skin_flip)
	var art := PlayerIdentity.art_skin(skin)   # WK-241b: QA placeholder goats borrow an existing goat's art (identity otherwise)
	var idle_path := "res://assets/characters/bouncer_%s_idle.png" % art
	_wk241h_frame = PlayerIdentity.framing_for(skin)   # WK-241h: per-goat ball centre / width share
	if not ResourceLoader.exists(idle_path):
		push_warning("Player: missing sprite " + idle_path + " — falling back to pink")
		idle_path = "res://assets/characters/bouncer_pink_idle.png"
		_wk241h_frame = PlayerIdentity.framing_for("pink")   # WK-241h: frame the art actually drawn
	_idle_tex = load(idle_path)
	var squash_path := "res://assets/characters/bouncer_%s_squash.png" % art
	if ResourceLoader.exists(squash_path):
		_squash_tex = load(squash_path)
	var charge_path := "res://assets/characters/bouncer_%s_charge.png" % art
	if ResourceLoader.exists(charge_path):
		_charge_tex = load(charge_path)
	_sprite = Sprite2D.new()
	var ball_frac: float = _wk241h_frame["ball_frac"]   # WK-241h  # WK-241i: per goat (outline edge = 1.08 R, PUFF 1.12)
	_sprite_scale = (2.2 * _radius) / (_idle_tex.get_width() * ball_frac)   # WK-241h
	_apply_idle_sprite()
	_skin_flip.add_child(_sprite)
	_wk244c_make_rim()  # WK-244c
	# Cross-skin damage flush (docs/briefs/damage_pulse_visual.md): a crimson overlay of the same
	# silhouette, drawn on top at normal (alpha) blend, lerps the body toward red on ANY skin.
	# Kept a pixel-exact copy of _sprite's draw params each frame in _update_visual.
	_dmg_overlay = Sprite2D.new()
	_dmg_overlay.texture = _idle_tex
	_dmg_overlay.visible = false
	_skin_flip.add_child(_dmg_overlay)  # added after _sprite -> draws above it
	_wk244c_make_pack()  # WK-244c round 3: the team jetpack (sports, kit 2 / 3 only)

	_arrow = Polygon2D.new()
	_arrow.polygon = PackedVector2Array([Vector2(0, -8), Vector2(0, 8), Vector2(22, 0)])
	_arrow.color = Color(1, 1, 1, 0.85)
	_arrow.visible = false
	add_child(_arrow)
	# Fuse ring readability (§1.4 + QA fix): dark backing ring first (draws under), bright fuse
	# ring on top. Widths are set per-frame in SCREEN px (divided by camera zoom) so the aim
	# state reads from across the couch at any gameplay zoom.
	_ring_bg = Line2D.new()
	_ring_bg.default_color = Color(0.07, 0.07, 0.12, 0.85)
	_ring_bg.visible = false
	_ring_bg.z_index = 4
	add_child(_ring_bg)
	_charge_ring = Line2D.new()
	_charge_ring.width = 7.0
	_charge_ring.visible = false
	_charge_ring.z_index = 5
	add_child(_charge_ring)
	# WK-24 last-touch ring (D-02 part 2): thin closed ring in the CREDITED attacker's colour while I am
	# in the credit window AND (in hitstun OR off-stage). Screen-px width like the fuse ring; sits just
	# under the fuse ring (z 3) so the super telegraph always wins.
	_touch_ring_bg = Line2D.new()
	_touch_ring_bg.closed = true
	_touch_ring_bg.default_color = Color(0.231373, 0.141176, 0.105882, 0.85)   # theme chocolate
	_touch_ring_bg.visible = false
	_touch_ring_bg.z_index = 3
	add_child(_touch_ring_bg)
	_touch_ring = Line2D.new()
	_touch_ring.closed = true
	_touch_ring.visible = false
	_touch_ring.z_index = 3
	add_child(_touch_ring)

	# Smash-detection area: detects other player bodies (layer 1).
	_hit_area = Area2D.new()
	_hit_area.collision_layer = 0
	_hit_area.collision_mask = LAYER_PLAYERS | (1 << 1)   # detect players + props
	var hcs := CollisionShape2D.new()
	var hc := CircleShape2D.new()
	hc.radius = _radius + 6.0
	hcs.shape = hc
	_hit_area.add_child(hcs)
	add_child(_hit_area)

	_apply_flair()   # v11: parameter-cosmetics on the VFX built above (no-op when flair == {})
	_streak_base_grad = _streak.gradient   # WK-24: restored whenever no attacker tint applies

## v11 cosmetic flair (§2.3 contract): STREAK keeps its exact width curve, alpha stops (0.0 tail /
## 0.95 mid / 1.0 head) and trigger conditions — gradient COLORS are the only delta. FLAME builds an
## alternate neutral-state ramp only (the super-charge fuse tint and Unlimited-Boost cyan keep absolute
## precedence in _update_visual). "kopop" is consumed by Juice via flair_ko_pop(); "title" renders only
## on the CharacterSelect banner. Zero gameplay delta by construction.
func _apply_flair() -> void:
	if flair.is_empty():
		return
	var params: Dictionary = flair.get("params", {})
	match str(flair.get("channel", "")):
		"streak":
			if bool(params.get("rainbow", false)):
				_flair_rainbow = true
				_flair_cycle_hz = float(params.get("cycle_hz", 0.9))
			elif _streak != null:
				var g := Gradient.new()
				g.set_color(0, _flair_col3(params.get("tail", []), 0.0))
				g.set_color(1, _flair_col3(params.get("head", []), 1.0))
				g.add_point(0.55, _flair_col3(params.get("mid", []), 0.95))
				_streak.gradient = g
		"flame":
			var stops: Array = params.get("stops", [])
			if stops.size() >= 3:
				_fire_grad_flair = Gradient.new()
				_fire_grad_flair.set_color(0, _flair_col4(stops[0]))
				_fire_grad_flair.set_color(1, _flair_col4(stops[2]))
				_fire_grad_flair.add_point(0.35, _flair_col4(stops[1]))
		_:
			pass

## The exhaust ramp for the NEUTRAL state (no charge fuse, no Unlimited Boost): flair or stock.
func _neutral_fire_grad() -> Gradient:
	return _fire_grad_flair if _fire_grad_flair != null else _fire_grad_normal

## KO-burst palette hook for Juice (v11): this entity's kopop flair entry, or {} for the stock blast.
func flair_ko_pop() -> Dictionary:
	return flair if str(flair.get("channel", "")) == "kopop" else {}

func _flair_col3(rgb: Variant, a: float) -> Color:
	var arr: Array = rgb if rgb is Array else []
	if arr.size() < 3:
		return Color(1.0, 1.0, 1.0, a)
	return Color(float(arr[0]), float(arr[1]), float(arr[2]), a)

func _flair_col4(v: Variant) -> Color:
	var arr: Array = v if v is Array else []
	if arr.size() < 4:
		return Color.WHITE
	return Color(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))

func _apply_idle_sprite() -> void:
	_sprite.texture = _idle_tex
	_sprite.scale = Vector2.ONE * _sprite_scale
	# offset so the BALL (not the texture rect) is centered on the collider
	var bc: Vector2 = _wk241h_frame["ball_center"]   # WK-241h: per-goat (PlayerIdentity.SKIN_FRAMING)
	_sprite.offset = Vector2((0.5 - bc.x) * _idle_tex.get_width(),
		(0.5 - bc.y) * _idle_tex.get_height())   # WK-241h

func _apply_squash_sprite() -> void:
	_sprite.texture = _squash_tex
	# match the idle pose's world width; sit the flattened blob low, against the surface
	var k := (_idle_tex.get_width() * _sprite_scale) / float(_squash_tex.get_width())
	_sprite.scale = Vector2.ONE * k
	var world_h := _squash_tex.get_height() * k
	_sprite.offset = Vector2(-0.05 * _squash_tex.get_width(),
		(_radius - world_h * 0.5) / k)

## Horns-forward super-charge pose (art pass #2): shown while aiming + through the launch read.
## Framed like the idle (ball centered on the collider), width-matched so the body size holds.
## WK-241h: keeps the shared SPRITE_BALL_CENTER (the charge art is a flattened horns-first dash, not a ball). Rendered
## stills: the nose reaches ~19 px past the collider front for ALL six (uniform, every charge texture spans the same
## world width), so it is not a per-goat problem; left unchanged (art call if the ram should not poke into walls).
func _apply_charge_sprite() -> void:
	_sprite.texture = _charge_tex
	var k := (_idle_tex.get_width() * _sprite_scale) / float(_charge_tex.get_width())
	_sprite.scale = Vector2.ONE * k
	_sprite.offset = Vector2((0.5 - SPRITE_BALL_CENTER.x) * _charge_tex.get_width(),
		(0.5 - SPRITE_BALL_CENTER.y) * _charge_tex.get_height())

func _make_exhaust(is_fire: bool) -> CPUParticles2D:
	# Textureless in v0 (default square particles, scaled small) — texture wiring returns with art.
	var p := CPUParticles2D.new()
	p.emitting = false
	p.local_coords = false           # particles stay in world → real trailing exhaust
	p.spread = 16.0
	p.direction = Vector2.DOWN       # updated each frame to -aim
	p.gravity = Vector2.ZERO
	var grad := Gradient.new()
	var grow := Curve.new()
	if is_fire:
		# Dense enough that the soft warm blobs OVERLAP into one continuous tongue of fire (§1) —
		# the "faint speckle" root cause was 30 textureless squares with air between them.
		p.amount = 46
		p.lifetime = 0.34
		p.initial_velocity_min = 200.0
		p.initial_velocity_max = 480.0
		p.damping_min = 300.0
		p.damping_max = 600.0
		p.scale_amount_min = 2.2            # textureless fallback (scaled-up squares)
		p.scale_amount_max = 4.0
		if ResourceLoader.exists(FIRE_TEX):
			p.texture = load(FIRE_TEX)
			p.scale_amount_min = 0.34       # 96px soft-blob PNG -> real ~40-60px flame licks
			p.scale_amount_max = 0.62
		grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])   # WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
		grad.colors = PackedColorArray([Color(1.0, 1.0, 0.75, 1.0), Color(1.0, 0.72, 0.15, 1.0), Color(0.95, 0.25, 0.05, 0.0)])   # WK-235
		grow.add_point(Vector2(0.0, 1.0)); grow.add_point(Vector2(1.0, 0.15))   # fire shrinks
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD       # glowing fire
		p.material = m
	else:
		p.amount = 18
		p.lifetime = 0.7
		p.initial_velocity_min = 120.0
		p.initial_velocity_max = 240.0
		p.damping_min = 120.0
		p.damping_max = 260.0
		p.scale_amount_min = 2.8
		p.scale_amount_max = 5.2
		grad.set_color(0, Color(0.7, 0.7, 0.72, 0.45))
		grad.set_color(1, Color(0.35, 0.35, 0.38, 0.0))
		grow.add_point(Vector2(0.0, 0.5)); grow.add_point(Vector2(1.0, 1.0))    # smoke billows
	p.color_ramp = grad
	p.scale_amount_curve = grow
	return p

## WK-239: mirror _fire's live state onto its additive hot core (emitting / nozzle / direction / size / tint / speed); re-derive the
## core's ramp when _fire's ramp (stock / cyan / flair) or lifetime (0.34 / 0.55 cyan) changed. The core's own lifetime never changes
## (a CPUParticles2D lifetime write restarts emission).  # WK-239
func _wk239_sync_core() -> void:   # WK-239
	if _wk239_core == null or _fire == null:   # WK-239
		return   # WK-239
	_wk239_core.emitting = _fire.emitting   # WK-239
	_wk239_core.position = _fire.position   # WK-239
	_wk239_core.direction = _fire.direction   # WK-239
	_wk239_core.scale = _fire.scale   # WK-239
	_wk239_core.modulate = _fire.modulate   # WK-239
	_wk239_core.initial_velocity_max = _fire.initial_velocity_max   # WK-239
	if _fire.color_ramp != _wk239_src_ramp or not is_equal_approx(_fire.lifetime, _wk239_src_life):   # WK-239
		_wk239_src_ramp = _fire.color_ramp   # WK-239
		_wk239_src_life = _fire.lifetime   # WK-239
		Juice.wk239_retarget_core(_wk239_core, _fire)   # WK-239

## WK-48: the dry-tank cough puff. Continuous emitter opened for WK48_PUFF_WINDOW per cough (toggling `emitting` keeps the previous
## cough's blobs alive; a one-shot restart() would cut them). World-space so the soot hangs where the goat coughed.  # WK-48
func _wk48_make_puff(soot: Color, blobs: float) -> CPUParticles2D:  # WK-48. WK-240: soot tone + blobs per window as args (two-tone)
	var p := CPUParticles2D.new()  # WK-48
	p.emitting = false  # WK-48
	p.local_coords = false  # WK-48
	p.lifetime = maxf(0.05, Tuning.wk48_puff_s)  # WK-48
	p.amount = maxi(2, int(ceil(blobs * p.lifetime / WK48_PUFF_WINDOW)))  # WK-48. WK-240: blobs = wk48_puff_amount (x 0.5 per tone)
	p.spread = 28.0  # WK-48
	p.direction = Vector2.DOWN  # WK-48: set per frame to -aim
	p.gravity = Vector2(0.0, -60.0)   # WK-48: soot drifts up a little
	p.initial_velocity_min = Tuning.wk48_puff_speed * 0.45  # WK-48
	p.initial_velocity_max = Tuning.wk48_puff_speed  # WK-48
	p.damping_min = 120.0  # WK-48
	p.damping_max = 240.0  # WK-48
	p.angle_min = -180.0  # WK-48
	p.angle_max = 180.0  # WK-48
	if ResourceLoader.exists(WK48_PUFF_TEX):  # WK-48
		p.texture = load(WK48_PUFF_TEX)  # WK-48
		p.scale_amount_min = Tuning.wk48_puff_scale * 0.6  # WK-48
		p.scale_amount_max = Tuning.wk48_puff_scale  # WK-48
	else:  # WK-48: textureless fallback
		p.scale_amount_min = 6.0  # WK-48
		p.scale_amount_max = 10.0  # WK-48
	var grad := Gradient.new()  # WK-48: ignition spark -> soot -> gone
	grad.offsets = PackedFloat32Array([0.0, 0.3, 1.0])  # WK-48: ~0.13 s of orange ignition first. WK-235: all stops at once (add_point() re-sorts, so a later set_color(1, ...) hit the MID stop and the end stayed opaque white)
	grad.colors = PackedColorArray([Tuning.wk48_puff_flash, soot, Color(soot.r, soot.g, soot.b, 0.0)])  # WK-235
	p.color_ramp = grad  # WK-48
	var grow := Curve.new()  # WK-48: small pop, billows a bit
	grow.add_point(Vector2(0.0, 0.45))  # WK-48
	grow.add_point(Vector2(1.0, 1.0))  # WK-48
	p.scale_amount_curve = grow  # WK-48
	return p  # WK-48

## WK-48: run the cough clock (physics tick, after `boosting` is known). want = boost held below the super minimum, outside every  # WK-48
## exclusion; each new cycle is a cough: puff window + EventBus.jet_sputtered (AudioManager rate-limits the sound). No sim writes.  # WK-48
func _wk48_tick(boost_held: bool, boosting: bool, stunned: bool, delta: float) -> void:  # WK-48
	var want: bool = Tuning.wk48_on and boost_held and not stunned and not _sb_aiming and not fuel_locked \
			and _super_recent <= 0.0 and fuel < Tuning.super_boost_min_fuel  # WK-48
	if not want:  # WK-48
		_wk48_on = false  # WK-48
		_wk48_t = 0.0  # WK-48
		return  # WK-48
	var dry: bool = not boosting   # WK-48: held with an empty tank (no thrust this frame)
	if not _wk48_on or _wk48_t <= 0.0:  # WK-48
		_wk48_on = true  # WK-48
		_wk48_dry = dry  # WK-48
		var per: float = Tuning.wk48_dry_period_s if dry else Tuning.wk48_period_s  # WK-48
		_wk48_cycle = maxf(0.03, per * (1.0 + _wk48_rng.randf_range(-Tuning.wk48_jitter, Tuning.wk48_jitter)))  # WK-48
		_wk48_t = _wk48_cycle  # WK-48
		_wk48_puff_t = WK48_PUFF_WINDOW  # WK-48
		wk48_stats["coughs"] = int(wk48_stats["coughs"]) + 1  # WK-48
		if dry:  # WK-48
			wk48_stats["dry_coughs"] = int(wk48_stats["dry_coughs"]) + 1  # WK-48
		EventBus.jet_sputtered.emit(self, dry)  # WK-48
	_wk48_t -= delta  # WK-48
	wk48_stats["frames"] = int(wk48_stats["frames"]) + 1  # WK-48

## WK-48: stop the tell at once (frozen / respawn).  # WK-48
func _wk48_stop() -> void:  # WK-48
	_wk48_on = false  # WK-48
	_wk48_t = 0.0  # WK-48
	_wk48_puff_t = 0.0  # WK-48
	if _wk48_puff:  # WK-48
		_wk48_puff.emitting = false  # WK-48
	if _wk240_puff_pale:  # WK-240
		_wk240_puff_pale.emitting = false  # WK-240

## WK-232b (spec docs/specs/wk232b_refused_super_cue_2026-11-21.md §1): latch a FRESH super press the tank refuses (fuel <  # WK-232b
## super_boost_min_fuel), then resolve it once the input buffer had its chance: armed meanwhile = rescued (silent); a lock / stun /  # WK-232b
## Unlimited Boost / channel = cancelled (another cue owns it); released with the buffer lapsed, or held wk232b_hold_resolve_s =  # WK-232b
## EventBus.super_refused (unless inside this goat's wk232b_gap_s). Reads sim state only; writes _wk232b_* and the QA stats.  # WK-232b
func _wk232b_tick(sh: bool, fresh: bool, locked: bool, stunned: bool, delta: float) -> void:  # WK-232b
	_wk232b_gap_t = maxf(0.0, _wk232b_gap_t - delta)  # WK-232b
	if not Tuning.wk232b_on:  # WK-232b
		_wk232b_pend = false  # WK-232b
		return  # WK-232b
	if _wk232b_pend:  # WK-232b
		if _sb_aiming:  # WK-232b: the buffer / a refuel armed it -> rescued, silent
			_wk232b_pend = false  # WK-232b
			wk232b_stats["rescued"] = int(wk232b_stats["rescued"]) + 1  # WK-232b
		elif locked or stunned or fuel_locked or _channel_timer > 0.0:  # WK-232b: another cue / state owns the moment
			_wk232b_pend = false  # WK-232b
			wk232b_stats["cancelled"] = int(wk232b_stats["cancelled"]) + 1  # WK-232b
		else:  # WK-232b
			_wk232b_age += delta  # WK-232b
			if (not sh and _sb_buffer <= 0.0) or _wk232b_age >= Tuning.wk232b_hold_resolve_s - 0.0001:  # WK-232b (float guard: 30 ticks = 0.25 s)
				_wk232b_pend = false  # WK-232b
				if _wk232b_gap_t > 0.0:  # WK-232b
					wk232b_stats["gapped"] = int(wk232b_stats["gapped"]) + 1  # WK-232b
				else:  # WK-232b
					_wk232b_emit()  # WK-232b
	elif fresh and not locked and not stunned and not _sb_aiming and not fuel_locked \
			and _sb_lockout <= 0.0 and _super_recent <= 0.0 and _channel_timer <= 0.0 \
			and fuel < Tuning.super_boost_min_fuel:  # WK-232b
		_wk232b_pend = true  # WK-232b
		_wk232b_age = 0.0  # WK-232b
		wk232b_stats["pressed_dry"] = int(wk232b_stats["pressed_dry"]) + 1  # WK-232b

## WK-232b: the refused press resolved unrescued: tell presentation (sound: AudioManager, ring + blink: Juice), start the goat's own  # WK-232b
## nope-shake, open the per-goat gap.  # WK-232b
func _wk232b_emit() -> void:  # WK-232b
	var airborne: bool = (_wk135_clock - _last_contact_t) > Tuning.wk232b_air_contact_s  # WK-232b: log tag only
	_wk232b_gap_t = Tuning.wk232b_gap_s  # WK-232b
	wk232b_stats["emitted"] = int(wk232b_stats["emitted"]) + 1  # WK-232b
	if airborne:  # WK-232b
		wk232b_stats["air"] = int(wk232b_stats["air"]) + 1  # WK-232b
	if Tuning.wk232b_vfx_on and Tuning.wk232b_shake_px > 0.0:  # WK-232b
		_wk232b_shake_t = Tuning.wk232b_shake_s  # WK-232b
	EventBus.super_refused.emit(self, airborne)  # WK-232b

func set_provider(p) -> void:
	provider = p

func get_fuel_ratio() -> float:
	return clampf(fuel / Tuning.fuel_max, 0.0, 1.0)

## WK-99 (CD3-04b): read-only HUD view of the last billed re-light (WK-128 R2): x = fuel it took, y = s left on its refund  # WK-99
## grace (jumps back to boost_relight_grace on every new bill, 0 once refunded / expired). No behaviour.  # WK-99
func relight_bill_state() -> Vector2:  # WK-99
	return Vector2(_rl_bill, _rl_bill_t)  # WK-99

func is_dead() -> bool:
	return _dead

## WK-112 BUG-1 (hazard re-KO on respawn). A dead goat's body stays in the physics space at its death spot, and an
## Area2D's overlap list is only rebuilt by the physics step. respawn() sets global_position, but for this KINEMATIC body
## the server applies the new transform only in the NEXT physics step, and the area drops the old pair one step after
## that. Measured (WK-112 FrameProbe, respawn from the PartyMatch timer at physics frame F): F+1 server transform still
## at the death spot + still listed; F+2 still listed (the hammer KO'd here, 700+ px away); F+3 gone. So a hazard that
## POLLS get_overlapping_bodies() (SpinningHammer, Bomb, FallingDebris, Crusher, Hazard's combat-start rescan) skips me
## while this is true (Hazard.overlap_can_kill). Not invulnerability: a goat that really respawns INTO a hazard only
## enters its list ~F+3 anyway (measured: respawned onto the hammer head -> KO'd at F+3), so it dies normally, at most
## one physics frame later than without this gate.
const OVERLAP_STALE_FRAMES := 2   # physics frames after respawn() an overlap list may still hold my pre-teleport pair
func overlap_is_stale() -> bool:
	return Engine.get_physics_frames() <= _respawn_phys_frame + OVERLAP_STALE_FRAMES

var frozen := false       # suspended: intro pop-in, countdown, sudden-death revive, KO freeze

func _physics_process(delta: float) -> void:
	if _dead:
		return
	if frozen:
		velocity = Vector2.ZERO
		if _fire: _fire.emitting = false
		if _wk239_core: _wk239_core.emitting = false   # WK-239
		if _smoke: _smoke.emitting = false
		_wk48_stop()   # WK-48
		_wk232b_pend = false   # WK-232b: a frozen goat's pending refused press is dropped, never cued
		_hide_touch_ring()   # WK-24: no last-touch ring through a KO freeze / intro / revive lock
		_frozen_preaim()
		return
	_smash_cd = maxf(0.0, _smash_cd - delta)
	_shove_cd = maxf(0.0, _shove_cd - delta)
	_super_recent = maxf(0.0, _super_recent - delta)
	_pulled = maxf(0.0, _pulled - delta)
	var wk20d_was_protected: bool = _spawn_protect > 0.0   # WK-20d R2 QA (unlock clock)
	_spawn_protect = maxf(0.0, _spawn_protect - delta)
	if wk20d_was_protected and _spawn_protect <= 0.0:   # WK-20d R2 QA
		_wt_unlock_t = 0.0   # WK-20d
	elif _wt_unlock_t < INF:   # WK-20d
		_wt_unlock_t += delta   # WK-20d
	_wk20d_window_tick()   # WK-20d R3/R4: judge the super_active window the frame it closes
	_deform_cd = maxf(0.0, _deform_cd - delta)
	_attacker_timer = maxf(0.0, _attacker_timer - delta)
	_attacker_age += delta
	if _attacker_timer <= 0.0:
		last_attacker = null
	# Damage heal (v3 §12.5): a damaged player heals FULLY to Lv0 after dmg_heal_time with no
	# qualifying hit. No partial step-down (never 2->1) — it drops straight to 0. Any qualifying
	# smash re-arms the full timer in receive_smash.
	if damage_level > 0:
		_dmg_heal_t = maxf(0.0, _dmg_heal_t - delta)
		if _dmg_heal_t <= 0.0:
			damage_level = 0
			EventBus.player_healed.emit(self)   # audio: recovery cue

	# Black Hole channel (spec 3.6): hover frozen (velocity zeroed, gravity off, input locked)
	# and pull all other players in-zone at a CONSTANT accel — readable, not 1/r^2. The pull is
	# weaker than normal_boost_accel, so a fueled player fights out by burning their tank.
	if _channel_timer > 0.0:
		_channel_timer -= delta
		velocity = Vector2.ZERO
		for o in get_tree().get_nodes_in_group("players"):
			if o == self or not is_instance_valid(o) or o.is_dead():
				continue
			var pull: Vector2 = global_position - o.global_position
			if pull.length() < Tuning.pu_black_hole_radius:
				o.velocity += pull.normalized() * Tuning.pu_black_hole_pull * delta
				o._pulled = 0.1   # dragged bodies don't auto-brake (drift) — boost still fights out
		_wk48_stop()   # WK-48: channelling = input locked, no tell
		if _wk232b_pend:   # WK-232b: the channel owns the moment (excluded): drop a pending refused press, never cue it
			_wk232b_pend = false   # WK-232b
			wk232b_stats["cancelled"] = int(wk232b_stats["cancelled"]) + 1   # WK-232b
		_update_visual(_last_aim, false, false, false, delta)
		return

	_sb_lockout = maxf(0.0, _sb_lockout - delta)
	_sb_buffer = maxf(0.0, _sb_buffer - delta)
	var intent: InputIntent = provider.poll() if provider != null else InputIntent.new()
	if intent.taunt and not _dead: EventBus.living_taunt.emit(self)   # WK-53b: LivingCues rate-limits + BAAA! + bleat
	var stunned := _stun_timer > 0.0
	var just_activated := intent.use_powerup
	if stunned:
		_stun_timer -= delta
		if _stun_timer <= 0.0:
			_stunned_by = null   # hitstun over: pairwise smash immunity / chain credit end with it
			_spin_vel = 0.0      # tumble ends with the stun (kill-zone spec §3.2)
			_wk128_reset_relight()   # WK-128 R1/E1: a smashed victim's first boost after hitstun is never billed
		# Buffered super press during hitstun (spec §1 edge case): remember it for input_buffer
		# so it fires the AIM state on the first free frame — the recovery gamble input.
		# (_sb_was_held reads false through a stun — the zeroed intent below keeps it false —
		# so a held button re-buffers every frame and press-edges fire on the first free frame.)
		if intent.super_hold and not _sb_was_held:
			_sb_buffer = Tuning.input_buffer
		intent = InputIntent.new()   # no control while stunned (FEEL §4.6)
	elif intent.use_powerup:
		PowerupSystem.try_use(self)   # never during hitstun (intent zeroed above) or dead (spec §2)
	if intent.boost or intent.super_hold:
		secs_since_input = 0.0       # idle-hunt tracking (spec §3.2 rule 3)

	var g := GravityField.get_gravity_at(global_position)
	_down_angle = g.angle()

	# Default thrust is straight UP (jetpack nozzle points down) whenever the stick is centered, so
	# holding boost with no direction always lifts you straight up — easy recovery.
	var aiming := intent.aim.length() > 0.001
	var aim_dir := intent.aim.normalized() if aiming else Vector2.UP
	_aim_active = aiming
	if aiming:
		_last_aim = aim_dir

	# --- Un-charged super boost (lethality spec §1): press = AIM, release / 2s cap = full blast ---
	var sh: bool = intent.super_hold
	# WK-20d R2 spawn truce / R4 re-arm gate: while locked a super press is DROPPED, never buffered (a fresh press is
	# needed after unlock). Both knobs OFF -> always false -> the lines below run exactly as before.  # WK-20d
	var wk20d_lock: bool = _wk20d_super_lock(sh)   # WK-20d
	# Chain buffer (QA fix): a super press/hold while blocked by the refire lockout — or by the
	# empty tank right after firing — is never eaten. It re-buffers every held frame (mirroring
	# the hitstun buffer above), so the next AIM starts automatically on the first legal frame:
	# fast super->bounce->super chains don't require a frame-perfect release + re-press.
	if not wk20d_lock and sh and not _sb_aiming and (_sb_lockout > 0.0 or fuel < Tuning.super_boost_min_fuel):   # WK-20d: not while locked
		_sb_buffer = Tuning.input_buffer
	var wk20d_fresh: bool = sh and not _sb_was_held   # WK-20d R2 QA (fresh press vs buffer)
	var want_aim: bool = not wk20d_lock and (wk20d_fresh or (_sb_buffer > 0.0 and not stunned))   # WK-20d: not while locked
	if want_aim and not _sb_aiming and _sb_lockout <= 0.0 and _channel_timer <= 0.0 \
			and fuel >= Tuning.super_boost_min_fuel:
		_wk20d_on_arm(wk20d_fresh)   # WK-20d QA counters (no behaviour)
		_sb_aiming = true
		_sb_aim_t = 0.0
		_sb_aim_dir = aim_dir if aiming else Vector2.UP   # never steered = straight up (the funny default)
		_sb_buffer = 0.0
		EventBus.super_aim_started.emit(self)   # WK-26: wind-up sound + "!" over the target (audio/UI subscribe)
		velocity *= Tuning.super_aim_velocity_keep   # NOT a brake (§1.3) — decay below is honest
	if _sb_aiming:
		_sb_aim_t += delta
		if aiming:
			_sb_aim_dir = aim_dir   # the stick steers the aim arrow
		# proportional decay toward a hover; no thrust, no drift, no fuel drain while aiming
		velocity *= maxf(0.0, 1.0 - Tuning.super_aim_damp * delta)
		if (not sh) or _sb_aim_t >= Tuning.super_aim_max:
			_fire_super(_sb_aim_t >= Tuning.super_aim_max)
	_sb_was_held = sh
	_wk232b_tick(sh, wk20d_fresh, wk20d_lock, stunned, delta)   # WK-232b refused-super cue (presentation only, reads sim state)

	var boosting := intent.boost and fuel > 0.0 and not _sb_aiming   # no normal thrust while aiming
	_boosting_now = boosting
	_wk48_tick(intent.boost, boosting, stunned, delta)   # WK-48 dry-tank sputter (presentation only)
	# gravity — floaty while aiming (§1.1); ~20% lighter while THRUSTING (owner 2026-07-16: upward
	# flight had too little authority, players defaulted to supers); full weight otherwise.
	var g_scale := 1.0
	if _sb_aiming:
		g_scale = Tuning.super_aim_gravity
	elif boosting:
		g_scale = Tuning.boost_gravity_scale
	velocity += g * g_scale * delta
	# Starting a fresh boost cuts momentum, so a tap of boost lets you reclaim control of your path.
	# WK-95 §3.2 (boost_enter_keep_directional): keep the speed you already have ALONG the thrust and cut
	# only the rest — bounce + boost-up keeps the bounce, banking with your momentum keeps it, while aiming
	# against/across your motion still brakes 75% (and a victim aiming back at the stage is chopped as before).
	if boosting and not _boost_was_held:
		_wk128_fresh_press()   # WK-128 R2: bill a mid-air re-light (fuel ledger only; the chop below is unchanged)
		if Tuning.boost_enter_keep_directional:
			var v_fwd := maxf(0.0, velocity.dot(aim_dir))
			var v_rest := velocity - aim_dir * v_fwd
			velocity = aim_dir * v_fwd + v_rest * Tuning.boost_enter_keep
		else:
			velocity *= Tuning.boost_enter_keep
	_boost_was_held = boosting
	if boosting:
		var mult := Tuning.supercharge_thrust_mult if _supercharge_timer > 0.0 else 1.0
		# Sustained thrust has a TERMINAL speed (FEEL §3.2). Only push until the velocity component
		# along the aim reaches that cap — so holding boost can't ramp you to the global ceiling.
		# Bounces and super-boost are exempt (they set velocity directly and can exceed it).
		# v2 feel: boost_power_mult scales normal_boost_max_speed AND normal_boost_accel together.
		# INV-1 held by clamp: 800 * 1.12 = 896 < smash_impact_min (900) — plain boost never smashes.
		var bp := profile.eff_boost_power()
		var thrust_cap := Tuning.normal_boost_max_speed * bp * mult * speed_mult
		var along := velocity.dot(aim_dir)
		if along < thrust_cap:
			var add := Tuning.normal_boost_accel * bp * mult * speed_mult * delta
			add = minf(add, thrust_cap - along)   # don't overshoot the terminal speed
			velocity += aim_dir * add
		if aiming:
			_boost_grip(aim_dir, g, delta)   # WK-95 §3.1 G4: grip only with the stick held (neutral = pure lift)
		if not fuel_locked:
			var f0 := fuel
			fuel = maxf(0.0, fuel - Tuning.normal_boost_drain() * delta)
			_wk128_add("boost_fuel_spent", f0 - fuel)
			_rl_ep_spend += f0 - fuel
		_wk128_add("boost_time", delta)
	elif not _sb_aiming and _pulled <= 0.0:
		# (skipped while black-hole-pulled: the auto-brake toward vx=0 would fight the pull)
		# v2 feel: air_control_mult scales air_drift_max_speed AND air_drift_accel together. Air drift
		# is "place your landing," never flight; even at 1.20 (408 px/s) it stays far below the 900 gate.
		var ac := profile.eff_air_control()
		if Tuning.drift_local(g):   # WK-256d: inside a well, steer/brake only the component perpendicular to LOCAL gravity
			var tt: Vector2 = Tuning.drift_tangent(g)   # WK-256d
			var vt: float = velocity.dot(tt)   # WK-256d
			var target_t: float = Tuning.air_drift_max_speed * ac * clampf(intent.aim.dot(tt), -1.0, 1.0)   # WK-256d: screen-relative stick on t
			velocity += tt * (move_toward(vt, target_t, Tuning.air_drift_accel * ac * delta) - vt)   # WK-256d: along-gravity part untouched
			Tuning.wk256d_local_frames += 1   # WK-256d telemetry (T-FLAT)
		else:   # HEAD (switch OFF, or local gravity is straight down): world-x, unchanged
			var target_x := Tuning.air_drift_max_speed * ac * clampf(intent.aim.x, -1.0, 1.0)
			velocity.x = move_toward(velocity.x, target_x, Tuning.air_drift_accel * ac * delta)

	# Wings: flap to fly (powerup) — active airborne, INV-11 OK
	if wings_flaps > 0 and intent.flap and not just_activated:
		var fdir := aim_dir if aiming else Vector2.UP
		velocity += fdir * WINGS_FLAP_IMPULSE
		wings_flaps -= 1

	_supercharge_timer = maxf(0.0, _supercharge_timer - delta)
	_wk128_tick(boosting, delta)
	_wk20d_brake_tick(delta)   # WK-20d R3: bleed a whiffed super toward super_whiff_brake_speed (no-op unless braking)

	# Global safety cap: prevents elastic-wall+boost runaway and high-speed escapes through geometry.
	velocity = velocity.limit_length(Tuning.max_speed)

	var pre_v := velocity
	if slow_factor < 1.0:
		velocity = pre_v * slow_factor   # Slow-Mo: move slower, keep real velocity for bounce math
	move_and_slide()
	if slow_factor < 1.0:
		velocity = pre_v
	_wk128_track_faces()   # F1: excursion off the faces that paid (re-arm before this frame's contacts are judged)
	_resolve_bounces(g, intent.boost, intent.aim)
	_handle_smashes()
	# Re-cap after bounce/smash resolution (a bounce adds launch speed on top of tangential).
	velocity = velocity.limit_length(Tuning.max_speed)
	_wk135_tick(delta)   # WK-135 §8 rest detector (telemetry only)
	_update_visual(aim_dir, boosting, aiming, stunned, delta)

## WK-95 §3.1 steering grip: while thrusting along `a`, the velocity component perpendicular to `a` decays
## at min(boost_grip_rate * |v_perp|, boost_grip_decel_max), never past zero (G1). Guards: G2 while rising
## (against LOCAL gravity) the grip never pushes downward, so bounce launches / supercharge lift survive;
## G3 it never raises |v| (no energy pump); G5 it is off above boost_grip_speed_max (supers, smash launches,
## supercharged springs belong to physics); off while black-hole-pulled (the pull stays meaningful).
## Callers guarantee: thrusting, stick held (G4), not aiming a super, not stunned/frozen/dead.
func _boost_grip(a: Vector2, g: Vector2, delta: float) -> void:
	if Tuning.boost_grip_rate <= 0.0 or _pulled > 0.0:
		return
	var speed := velocity.length()
	if speed > Tuning.boost_grip_speed_max or speed < 0.001:
		return
	var v_perp := velocity - a * velocity.dot(a)
	var vp := v_perp.length()
	if vp < 0.001:
		return
	var dec := minf(minf(Tuning.boost_grip_rate * vp, Tuning.boost_grip_decel_max) * delta, vp)   # G1: no overshoot
	var dv := -v_perp / vp * dec
	var up := -g.normalized() if g.length_squared() > 0.01 else Vector2.UP
	if velocity.dot(up) > 0.0:   # G2: rising -> drop any downward part of the grip's correction
		var dv_up := dv.dot(up)
		if dv_up < 0.0:
			dv -= up * dv_up
	var vdv := velocity.dot(dv)
	var dd := dv.length_squared()
	if dd > 0.0 and 2.0 * vdv + dd > 0.0:   # G3: |v + dv| > |v| -> scale dv down until it isn't
		dv *= clampf(-2.0 * vdv / dd, 0.0, 1.0) if vdv < 0.0 else 0.0
	velocity += dv
	if velocity.length() > speed + 0.01:
		qa_grip_raised += 1

## Fire the super (lethality spec §1.1): full power at ANY fuel >= min — the tank level never
## scales the launch. Dumps the whole tank (every super chain routes through a bounce), opens the
## super_active smash-license window, and starts the refire lockout.
func _fire_super(auto_fired: bool) -> void:
	var fuel_at_fire := fuel
	var aim_time := _sb_aim_t
	velocity += _sb_aim_dir * Tuning.super_boost_impulse_full * speed_mult
	fuel = 0.0                    # drain-all identity (§1.2); Unlimited Boost refills via fuel_locked
	_charge_flight_t = CHARGE_FLIGHT_TIME   # horns-first launch read (art pass #2, visual only)
	_sb_aiming = false
	_sb_aim_t = 0.0
	_super_recent = Tuning.super_active_time
	_sb_lockout = Tuning.pu_unlimited_super_lockout if fuel_locked else Tuning.super_refire_lockout
	_wk128_reset_relight()        # WK-128 R1: a super fire starts a new relight episode
	_wk20d_on_fire(fuel_at_fire)  # WK-20d R3/R4: open this super's whiff record (telemetry + OFF-by-default rules)
	EventBus.super_boosted.emit(self)
	EventBus.super_fired.emit(self, fuel_at_fire, aim_time, auto_fired)

## Suspension pre-aim (spec §1 COUNTDOWN): while frozen there is no physics, thrust, drift or fuel
## drain — but the stick still rotates the jetpack arrow so you can pre-aim the opening bounce.
## Deliberately never touches _body.scale: the intro pop-in / win-pop tweens own it while frozen.
func _frozen_preaim() -> void:
	var intent: InputIntent = provider.poll() if provider != null else InputIntent.new()
	var aiming := intent.aim.length() > 0.001
	if aiming:
		_last_aim = intent.aim.normalized()
		if absf(_last_aim.x) > 0.15:
			_facing = 1 if _last_aim.x > 0.0 else -1
			if _skin_flip:
				_skin_flip.scale.x = float(_facing)
	if _arrow:
		_arrow.visible = aiming
		if aiming:
			_arrow.color = Color(1, 1, 1, 0.85)
			_arrow.scale = Vector2.ONE
			_arrow.position = _last_aim * 70.0
			_arrow.rotation = _last_aim.angle()
	if _charge_ring:
		_charge_ring.visible = false
	if _ring_bg:
		_ring_bg.visible = false

## ROUND_INTRO pop-in: scale 0 -> 1.15 -> 1.0 (FEEL §5.3 energy). Runs while frozen, so nothing
## else writes _body.scale until the countdown unlocks.
func play_pop_in() -> void:
	if _body == null:
		return
	_body.scale = Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(_body, "scale", Vector2(1.15, 1.15), 0.17).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_body, "scale", Vector2.ONE, 0.08)
	_wk244c_suit_up()  # WK-244c: the rim strokes on inside the pop (adds 0 s to goal -> GO)

## MATCH_END winner celebration: the win pop (scale 1.3 -> 1.0, twice — FEEL §5.3).
func play_win_pop() -> void:
	if _body == null:
		return
	var tw := create_tween()
	for i in range(2):
		tw.tween_property(_body, "scale", Vector2(1.3, 1.3), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_body, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _resolve_bounces(g: Vector2, boost_held: bool, aim_in: Vector2 = Vector2.ZERO) -> void:
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider = col.get_collider()
		if collider == null:
			continue
		_wk20d_touched()   # WK-20d R3: any surface contact since firing disqualifies the whiff brake (and ends a brake)
		# RECT surfaces snap the contact normal to its dominant axis (stops glancing edge/corner
		# hits from launching you diagonally — a flat floor always bounces straight up). ROUND
		# surfaces (meta "round": GravitySource planetoids, owner 2026-07-18) keep the TRUE radial
		# normal — axis-snapping a sphere would quantize every bounce to 4 directions.
		var n := col.get_normal() if collider.has_meta("round") else _axis_snap(col.get_normal())
		if collider.has_meta("bounce_tier_height"):
			var tier_h: float = collider.get_meta("bounce_tier_height") * bounce_mult
			# v2 feel: bounce_apex_mult scales ONLY the target height passed to resolve() — NOT the
			# min_bounce floor (inside resolve, unscaled) and NOT the fuel-refund tier lookup below.
			var launch_h: float = tier_h * profile.eff_bounce_apex()
			var tier_in: float = maxf(0.0, -velocity.dot(n))   # WK-128: pre-resolve incoming normal speed (telemetry)
			velocity = BounceResolver.resolve(velocity, n, launch_h, g.length(), boost_held)
			if wk169_launch_mult != 1.0:   # WK-169 L3: scale the launch (normal) speed only; tangential, DI and refuel untouched
				var wk169_vn: float = velocity.dot(n)   # WK-169
				if wk169_vn > 0.0:   # WK-169
					velocity += n * wk169_vn * (wk169_launch_mult - 1.0)   # WK-169
			# Directional influence: holding a direction along the surface as you bounce nudges the
			# launch that way, so you can steer your arc (e.g. press right on a floor -> up-and-right).
			var tangent := Vector2(-n.y, n.x)
			velocity += tangent * aim_in.dot(tangent) * Tuning.bounce_di
			var launch_speed: float = maxf(0.0, velocity.dot(n))
			_wk135_contact(collider, n, false)   # WK-135 §8 telemetry
			_squash_surface(collider, n, col.get_position())
			EventBus.surface_bounced.emit(collider, self, n, col.get_position())   # tier mat FX
			_on_bounced(boost_held, Tuning.fuel_per_bounce * sqrt(tier_h / Tuning.bounce_height_trampoline), launch_speed, col.get_position(), n, collider, tier_in)
			return
		elif collider.has_meta("bumper"):
			var bump_in: float = maxf(0.0, -velocity.dot(n))   # WK-128 F2: pre-reflect incoming normal impact speed
			# WK-135 K1/K6: kick floor along the LOCAL gravity (INV-1); rebound_speed is read AFTER the floor
			velocity = BounceResolver.resolve_bumper(velocity, n, g.length())
			var rebound_speed: float = maxf(0.0, velocity.dot(n))
			if rebound_speed > bump_in * Tuning.bumper_restitution + 0.5:
				_wk128_add("bumper_kicks", 1.0)   # WK-135 §8: the kick floor raised this rebound
			_wk135_contact(collider, n, true)   # WK-135 §8 telemetry
			_squash_surface(collider, n, col.get_position())
			EventBus.surface_bounced.emit(collider, self, n, col.get_position())
			# Bumpers refund fuel too (QA fix): a dry rebound made the spec's miss -> wall-rebound
			# -> return-shot chain impossible. Same refuel/telegraphy path as tier bounces.
			# WK-128 F2: ...but only on a HARD hit (>= bumper_refund_min_speed — supers, launches, supercharged slams).
			_on_bounced(boost_held, Tuning.fuel_per_bumper, rebound_speed, col.get_position(), n, collider, bump_in)
			return

## Trampoline "give". For squishy pads, only the tiles near the contact dent in (with a falloff),
## so it ripples locally instead of the whole platform moving. Walls just do a whole-visual squash.
## Cosmetic only — never touches the collision shape. (v0: no per-tile visuals yet, so everything
## takes the whole-visual squash path via the "vis" meta.)
func _squash_surface(collider, n: Vector2, contact: Vector2) -> void:
	if _deform_cd > 0.0:
		return            # throttle: avoids a flood of tweens while resting on a surface
	_deform_cd = 0.14
	if collider.has_meta("tiles"):
		var tiles: Array = collider.get_meta("tiles")
		var radius := 170.0
		var flat_y := absf(n.y) >= absf(n.x)
		for t in tiles:
			if not is_instance_valid(t):
				continue
			var s: float = 1.0 - clampf(t.global_position.distance_to(contact) / radius, 0.0, 1.0)
			if s <= 0.01:
				continue
			var base: Vector2 = t.get_meta("base_scale")
			var home: Vector2 = t.get_meta("home")
			var sq := Vector2(1.0 + 0.22 * s, 1.0 - 0.34 * s) if flat_y else Vector2(1.0 - 0.34 * s, 1.0 + 0.22 * s)
			t.scale = base * sq
			t.position = home + (-n) * 18.0 * s
			var tw: Tween = t.create_tween()
			tw.set_parallel(true)
			tw.tween_property(t, "scale", base, 0.34).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(t, "position", home, 0.34).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		return
	if collider.has_meta("vis"):
		var vis = collider.get_meta("vis")
		if not is_instance_valid(vis):
			return
		var sq := Vector2(1.06, 0.9) if absf(n.y) >= absf(n.x) else Vector2(0.9, 1.06)
		vis.position = -n * 12.0
		vis.scale = sq
		var tw: Tween = vis.create_tween()
		tw.set_parallel(true)
		tw.tween_property(vis, "position", Vector2.ZERO, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(vis, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _axis_snap(n: Vector2) -> Vector2:
	if absf(n.x) >= absf(n.y):
		return Vector2(signf(n.x), 0.0)
	return Vector2(0.0, signf(n.y))

func _on_bounced(boost_held: bool, fuel_refund: float = Tuning.fuel_per_bounce, launch_speed: float = 0.0, contact: Vector2 = global_position, contact_normal: Vector2 = Vector2.UP, collider: Object = null, incoming_speed: float = -1.0) -> void:
	# v2.1 ruling (spec §2.3a): hitstun ends by TIME, never by touching a surface.
	# If opponent-inflicted hitstun is active on contact, this is a DRY REFLECT — the physical
	# bounce/ricochet still resolves upstream (BounceResolver), squash FX and the juicy-bounce
	# event still fire, but there is NO fuel refund and hitstun is NOT cleared here (it keeps
	# ticking down on its own clock in _physics_process). Neutral/self-triggered contact (includes
	# the owner's wall-return shot, which by construction never involves hitstun) is unchanged.
	#
	# Underside/ceiling guard (no-camp pillar): a head-bonk on an underside must NOT refund fuel or
	# supercharge — otherwise you could boost up into a ceiling, refund the fuel you spent, and
	# hover forever (the infinite-hover exploit). The physical reflect, squash FX, and bounced/
	# bounced_juicy events below still fire — you bonk your head and pay for it. GRAVITY-RELATIVE
	# (owner 2026-07-18 orbital fields): a ceiling is a surface whose normal points WITH local
	# gravity — on flat levels this is exactly the old `normal.y > 0.5`; on a moon the south pole
	# is a legitimate floor (normal opposes the local pull) and refunds like any floor.
	var g_dir := GravityField.get_gravity_at(contact).normalized()
	var is_underside: bool = contact_normal.dot(g_dir) > 0.5
	if _stun_timer <= 0.0 and not is_underside:
		# WK-128 F1-F3: a face pays once per REAL bounce (re-arm by distance) and bumpers only on hard hits. A
		# non-paying contact still bounces (physics upstream is unchanged) but refunds nothing and — F5 — opens no
		# supercharge thrust window. (F4: stunned / underside contacts never reach here, so they neither consume nor
		# reset arm or relight state.)
		var wk175c_paid := false   # WK-175c
		var wk175c_f0 := fuel   # WK-175c
		if _wk128_contact_pays(collider, contact_normal, launch_speed, incoming_speed, -g_dir):
			wk175c_paid = true   # WK-175c
			var f0 := fuel
			fuel = minf(Tuning.fuel_max, fuel + fuel_refund)
			_wk128_add("fuel_income", fuel - f0)
			if _wk135_valve_pay:   # WK-135 C4: this payout came through the liveness valve
				_wk135_log_valve(fuel - f0)   # WK-135
				_wk175_log_valve_face(_wk175_pay_key, fuel - f0)   # WK-175 §4.5: per-face invariant #16
			if boost_held:
				_supercharge_timer = Tuning.supercharge_window
			_wk128_paid()   # R3 waiver of a just-billed re-light, then R1 (next press free)
			_wk20d_paid()   # WK-20d R4: a paying contact lifts the re-arm gate (and voids this super's reserve)
		_wk175c_cue(wk175c_paid, fuel - wk175c_f0, contact, contact_normal, collider)   # WK-175c: wall ding / tok (WR walls only)
		_stun_timer = 0.0
		_stunned_by = null
	_squash_timer = 0.12
	EventBus.bounced.emit(self)
	EventBus.bounced_juicy.emit(self, launch_speed, contact)

# ---------------------------------------------------------------- WK-128 fuel integrity (fuel ledger only, no physics)

## WK-135 per-tick clock + rest detector (§5/§8): speed after this frame's resolution; "touching" = a resolved contact
## within REST_TOUCH_GAP. Telemetry only.
func _wk135_tick(delta: float) -> void:
	_wk135_clock += delta
	if not _dead and fuel < WK175_ZERO_FUEL:   # WK-175 §4.5: longest unbroken alive streak at ~0 fuel (wall-valve liveness watch)
		_wk175_zero_t += delta   # WK-175
		if _wk175_zero_t > float(wk128.get("zero_fuel_alive_max_s", 0.0)):   # WK-175
			wk128["zero_fuel_alive_max_s"] = _wk175_zero_t   # WK-175
	else:   # WK-175
		_wk175_zero_t = 0.0   # WK-175
	if _wk135_clock - _last_contact_t <= REST_TOUCH_GAP and velocity.length() < REST_SPEED:
		_rest_t += delta
		if _rest_t >= REST_TIME and not _in_rest:
			_in_rest = true
			_wk128_add("rest_episodes", 1.0)
	else:
		_rest_t = 0.0
		_in_rest = false

## WK-135 per-contact detectors: surface contacts in a 1 s window (max) and bumper pin episodes (>= PIN_CONTACTS with one
## bumper face within PIN_WINDOW). Telemetry only.
func _wk135_contact(collider: Object, n: Vector2, bumper: bool) -> void:
	_last_contact_t = _wk135_clock
	_contact_times.append(_wk135_clock)
	while not _contact_times.is_empty() and _wk135_clock - float(_contact_times[0]) > 1.0:
		_contact_times.pop_front()
	if float(_contact_times.size()) > float(wk128.get("surface_contacts_per_s_max", 0.0)):
		wk128["surface_contacts_per_s_max"] = float(_contact_times.size())
	if not bumper:
		return
	var key := _wk128_face_key(collider, n, collider != null and collider.has_meta("round"))
	if key != _pin_key:
		_pin_key = key
		_pin_times.clear()
		_in_pin = false
	_pin_times.append(_wk135_clock)
	while not _pin_times.is_empty() and _wk135_clock - float(_pin_times[0]) > PIN_WINDOW:
		_pin_times.pop_front()
	if _pin_times.size() >= PIN_CONTACTS:
		if not _in_pin:
			_in_pin = true
			_wk128_add("bumper_pin_episodes", 1.0)
	else:
		_in_pin = false

## WK-175c: this goat's mode family for the WK-175 per-mode scope (Tuning.wk175_gate_modes): &"brawl" / &"trials" / &"sports"  # WK-175c
## (any other GameMode id = a SportsMode court), &"" when there is no runner / mode (dev scenes: the master alone decides).  # WK-175c
## Cached once resolved (a goat never changes mode; the _wk20d_brawl pattern).  # WK-175c
func _wk175c_mode() -> StringName:  # WK-175c
	if _wk175c_family != &"?":  # WK-175c
		return _wk175c_family  # WK-175c
	var r = identity_resolver  # WK-175c
	if r == null or not is_instance_valid(r):  # WK-175c
		return &""  # WK-175c: not resolved yet (not cached)
	var m = r.get("_mode")  # WK-175c
	if m == null or not m.has_method("id"):  # WK-175c
		return &""  # WK-175c
	var mid: StringName = m.id()  # WK-175c
	if mid == &"":  # WK-175c
		return &""  # WK-175c
	_wk175c_family = mid if (mid == &"brawl" or mid == &"trials") else &"sports"  # WK-175c
	return _wk175c_family  # WK-175c

## WK-175e: wall-cue VFX size factor at the live camera zoom (Tuning.wk175c_zoom_k; 1 at brawl zoom, smaller in tight shots).  # WK-175c
func _wk175c_zoom_k() -> float:  # WK-175c
	var cam := get_viewport().get_camera_2d()  # WK-175c
	return Tuning.wk175c_zoom_k(cam.zoom.x if cam != null else Tuning.wk175c_zoom_ref)  # WK-175c

## WK-175c (CD6 WK-175 FIX 1): feedback for a WALL-class contact the refund gate just judged, only while WR (set 1) is live for  # WK-175c
## this goat's mode. Paid -> flare + EventBus.wall_refund_cue(paid true); blocked -> cue(paid false). Floors / ceilings / OFF /  # WK-175c
## WS / FULL never cue. Per-goat game-time gaps (Tuning.wk175c_ding_gap_s / wk175c_tok_gap_s) keep a hug from buzzing.  # WK-175c
func _wk175c_cue(paid: bool, amount: float, contact: Vector2, n: Vector2, collider: Object) -> void:  # WK-175c
	if not Tuning.wk175c_cues_on or collider == null or _wk175c_cls != WK135_WALL:  # WK-175c
		return  # WK-175c
	if Tuning.wk175_effective_set(_wk175c_mode()) != 1:  # WK-175c: WR only
		return  # WK-175c
	if paid:  # WK-175c
		_wk175c_paid_key = _wk175_pay_key   # WK-175e: remember the paying face even when the ding itself is rate-limited
		_wk175c_paid_clock = _wk135_clock   # WK-175e
		if _wk135_clock - _wk175c_pay_t < Tuning.wk175c_ding_gap_s:  # WK-175c
			wk175c_cues["rate_limited"] = int(wk175c_cues["rate_limited"]) + 1  # WK-175c
			return  # WK-175c
		_wk175c_pay_t = _wk135_clock  # WK-175c
		_wk175c_flare_t = Tuning.wk175c_flare_s  # WK-175c
		wk175c_cues["ding"] = int(wk175c_cues["ding"]) + 1  # WK-175c
	else:  # WK-175c
		if _wk175_pay_key == _wk175c_paid_key and _wk135_clock - _wk175c_paid_clock < Tuning.wk175c_tok_after_pay_s:  # WK-175e: the same bank
			wk175c_cues["tok_after_pay"] = int(wk175c_cues["tok_after_pay"]) + 1   # WK-175e (still blocked, just silent)
			return  # WK-175e
		if _wk135_clock - _wk175c_tok_t < Tuning.wk175c_tok_gap_s:  # WK-175c
			wk175c_cues["rate_limited"] = int(wk175c_cues["rate_limited"]) + 1  # WK-175c
			return  # WK-175c
		_wk175c_tok_t = _wk135_clock  # WK-175c
		wk175c_cues["tok"] = int(wk175c_cues["tok"]) + 1  # WK-175c
	EventBus.wall_refund_cue.emit(self, paid, amount, contact, n)  # WK-175c

## WK-135 C1: class of a bumper face from LOCAL gravity at the contact (`up` = -g_dir): FLOOR (n.up > bumper_floor_dot),  # WK-135
## CEILING (n.up < -0.5, the existing underside rule), else WALL. Round colliders (cores in their own well) are FLOOR.  # WK-135
func _wk135_face_class(n: Vector2, up: Vector2, rnd: bool) -> int:  # WK-135
	if rnd:  # WK-135
		return WK135_FLOOR  # WK-135
	var d: float = n.dot(up)  # WK-135
	if d > Tuning.bumper_floor_dot:  # WK-135
		return WK135_FLOOR  # WK-135
	if d < -0.5:  # WK-135
		return WK135_CEILING  # WK-135
	return WK135_WALL  # WK-135

## WK-135 §8 debug (invariant #16): valve income over a window of 2 x refund_rearm_timeout must stay <= 13.4 fuel/s.  # WK-135
## Counts each entry into an over-budget interval as qa_valve_over_natural (must stay 0).  # WK-135
func _wk135_log_valve(amount: float) -> void:  # WK-135
	var win: float = 2.0 * maxf(Tuning.refund_rearm_timeout, 0.01)  # WK-135
	_valve_log.append([_wk135_clock, amount])  # WK-135
	while not _valve_log.is_empty() and _wk135_clock - float(_valve_log[0][0]) >= win - 0.001:  # WK-135
		_valve_log.pop_front()  # WK-135
	var s := 0.0  # WK-135
	for e in _valve_log:  # WK-135
		s += float(e[1])  # WK-135
	var over: bool = s / win > 13.4  # WK-135
	if over and not _valve_over:  # WK-135
		_wk128_add("qa_valve_over_natural", 1.0)  # WK-135
	_valve_over = over  # WK-135

## WK-175 §4.5: the per-face version of the invariant #16 check above (qa_valve_over_natural_face). Telemetry only.  # WK-175
func _wk175_log_valve_face(key: String, amount: float) -> void:  # WK-175
	var win: float = 2.0 * maxf(Tuning.refund_rearm_timeout, 0.01)  # WK-175
	var rec: Dictionary = _wk175_valve_face.get(key, {"log": [], "over": false})  # WK-175
	var lg: Array = rec["log"]  # WK-175
	lg.append([_wk135_clock, amount])  # WK-175
	while not lg.is_empty() and _wk135_clock - float(lg[0][0]) >= win - 0.001:  # WK-175
		lg.pop_front()  # WK-175
	var s := 0.0  # WK-175
	for e in lg:  # WK-175
		s += float(e[1])  # WK-175
	var over: bool = s / win > 13.4  # WK-175
	if over and not bool(rec["over"]):  # WK-175
		_wk128_add("qa_valve_over_natural_face", 1.0)  # WK-175
	rec["over"] = over  # WK-175
	_wk175_valve_face[key] = rec  # WK-175

## WK-135: public counter hook so InputBot (BR-135) can log into this goat's wk128 dict (reaches round_stats per stage).  # WK-135
func wk135_count(k: String, v: float = 1.0) -> void:  # WK-135
	_wk128_add(k, v)  # WK-135

func _wk128_add(k: String, v: float) -> void:
	wk128[k] = float(wk128.get(k, 0.0)) + v

## §8 telemetry snapshot: boost_presses, relights_billed, relight_bill_fuel, relight_bills_waived, relight_waived_fuel,
## refunds_tier_floor / refunds_tier_wall / refunds_bumper, refunds_blocked_rearm, refunds_blocked_speed, nopay_contacts,
## dribble_episodes, fuel_income, boost_fuel_spent, air_time, boost_time, qa_bill_over_hold (P-a1: must stay 0).
func wk128_stats() -> Dictionary:
	var d := {}
	for k in wk128.keys():
		d[k] = snappedf(float(wk128[k]), 0.01)
	return d

func reset_wk128_stats() -> void:
	wk128.clear()

## R1: the next fresh press is free (paying contact, respawn, hitstun end, super fire).
func _wk128_reset_relight() -> void:
	_rl_lit = false
	_rl_gap = 0.0
	_rl_bill = 0.0
	_rl_bill_t = 0.0

## R2: called on the fresh-press frame (boosting and not _boost_was_held), before this frame's thrust drain. The first
## light of an episode is free; every later one pays drain x min(coast gap, boost_relight_bill_max). P-a1 by
## construction: a bill never exceeds what holding through the same gap would have drained.
func _wk128_fresh_press() -> void:
	_wk128_add("boost_presses", 1.0)
	if not _rl_lit:
		_rl_lit = true
		_rl_ep_clock = 0.0
		_rl_ep_spend = 0.0
		_rl_ep_flagged = false
	elif Tuning.boost_relight_bill_max > 0.0 and not fuel_locked:   # R5: no bill under Unlimited Boost
		var bill: float = Tuning.normal_boost_drain() * minf(_rl_gap, Tuning.boost_relight_bill_max)
		var f0 := fuel
		# WK-136 (CD3-04a): the bill always leaves >= boost_relight_min_thrust s of thrust (0.105 s = 3.0 fuel = 12.6 ticks);  # WK-136
		# 0.0 = OFF -> boost_relight_min_left (1.0, ~4 ticks) alone, exactly WK-128.  # WK-136
		var keep: float = maxf(Tuning.boost_relight_min_left, Tuning.normal_boost_drain() * Tuning.boost_relight_min_thrust)   # WK-136
		fuel = maxf(fuel - bill, minf(fuel, keep))   # E13: a sputter, never a dead button  # WK-136: keep (was boost_relight_min_left)
		var paid := f0 - fuel
		if paid > 0.0:
			_rl_bill = paid
			_rl_bill_t = Tuning.boost_relight_grace
			_rl_ep_spend += paid
			_wk128_add("relights_billed", 1.0)
			_wk128_add("relight_bill_fuel", paid)
			if fuel - keep < 0.001:   # WK-136 QA: this press was billed down to the floor
				_wk128_add("wk136_floored_relights", 1.0)   # WK-136
			_wk136_burn_t = 0.0   # WK-136 QA: time this billed burn  # WK-136
	_rl_gap = 0.0

## Per-tick ledger clocks (R4: the gap runs on physics time while not boosting; super-aim time counts).
func _wk128_tick(boosting: bool, delta: float) -> void:
	if _wk136_burn_t >= 0.0:   # WK-136 QA: a billed burn that ran the tank dry under WK136_MIN_BURN is a "dead button"
		if boosting:   # WK-136
			_wk136_burn_t += delta   # WK-136
		if fuel <= 0.0 or not boosting:   # WK-136: burn over (dry, or released by the player)
			if fuel <= 0.0 and _wk136_burn_t < WK136_MIN_BURN - 0.0001:   # WK-136
				_wk128_add("wk136_short_billed_burns", 1.0)   # WK-136 (Accept: must stay 0)
			_wk128_add("wk136_billed_burns_done", 1.0)   # WK-136
			wk128["wk136_last_burn_s"] = _wk136_burn_t   # WK-136
			_wk136_burn_t = -1.0   # WK-136
	if not boosting:
		_rl_gap += delta
	_rl_bill_t = maxf(0.0, _rl_bill_t - delta)
	_bumper_pay_cd = maxf(0.0, _bumper_pay_cd - delta)
	if _rl_lit:
		_rl_ep_clock += delta
		if not _rl_ep_flagged and _rl_ep_spend > Tuning.normal_boost_drain() * _rl_ep_clock + 0.01:
			_rl_ep_flagged = true
			_wk128_add("qa_bill_over_hold", 1.0)   # P-a1 violated (debug counter; must stay 0)
	_wk128_add("air_time", delta)

## R3 + R1 on a paying contact: refund a re-light billed within the grace (the supercharge "tap into the bounce"),
## then start a new episode.
func _wk128_paid() -> void:
	if _rl_bill_t > 0.0 and _rl_bill > 0.0:
		var f0 := fuel
		fuel = minf(Tuning.fuel_max, fuel + _rl_bill)
		_wk128_add("relight_bills_waived", 1.0)
		_wk128_add("relight_waived_fuel", fuel - f0)
	_wk128_reset_relight()

## F6 face key: (collider, axis-snapped normal) for rect bodies; (collider) for round ones.
func _wk128_face_key(collider: Object, n: Vector2, rnd: bool) -> String:
	if collider == null:
		return "~"
	if rnd:
		return str(collider.get_instance_id())
	return "%d:%d:%d" % [collider.get_instance_id(), roundi(n.x), roundi(n.y)]

## Distance the body centre has moved off a face since `p0`: along the outward normal for rect faces, as altitude
## along the local radial for round colliders (F1 — an orbit round a moon must re-arm).
func _wk128_excursion(p0: Vector2, n: Vector2, rnd: bool, c: Vector2) -> float:
	if rnd:
		return global_position.distance_to(c) - p0.distance_to(c)
	return (global_position - p0).dot(n)

func _wk128_launch_h(launch_speed: float) -> float:
	var gm: float = maxf(GravityField.get_gravity_at(global_position).length(), 1.0)
	return launch_speed * launch_speed / (2.0 * gm)

## F1 per tick: a face re-arms (drops out of _faces) once the body has been E away from it. Also advances the
## telemetry dribble detector.
func _wk128_track_faces() -> void:
	if not _faces.is_empty():
		var done: Array = []
		var timed: Array = []   # WK-135 C4
		var to: float = Tuning.refund_rearm_timeout   # WK-135 C4 (0 = OFF)
		for k in _faces:
			var f: Dictionary = _faces[k]
			if _wk128_excursion(f["p"], f["n"], f["r"], f["c"]) >= float(f["e"]):
				done.append(k)
			elif to > 0.0 and bool(f.get("v", true)) and _wk135_clock - float(f.get("t", _wk135_clock)) >= to:   # WK-135 C4: liveness valve. WK-175: only where the face's rules allow it ("v")
				timed.append(k)   # WK-135
		for k in done:
			_faces.erase(k)
		for k in timed:   # WK-135 C4: re-armed by TIME (still watched for a distance re-arm, see below)
			_valve_armed[k] = _faces[k]   # WK-135
			_faces.erase(k)   # WK-135
	if not _valve_armed.is_empty():   # WK-135 C4: a valve-armed face that ALSO reaches its distance is a natural re-arm
		var nat: Array = []   # WK-135
		for k in _valve_armed:   # WK-135
			var v: Dictionary = _valve_armed[k]   # WK-135
			if _wk128_excursion(v["p"], v["n"], v["r"], v["c"]) >= float(v["e"]):   # WK-135
				nat.append(k)   # WK-135
		for k in nat:   # WK-135
			_valve_armed.erase(k)   # WK-135
	if _drb_n > 0 and _wk128_excursion(_drb_p, _drb_nrm, _drb_r, _drb_c) >= _drb_e:
		_drb_n = 0

## F1/F2/F3 gate for a non-stunned, non-underside contact. True = this contact pays (and arms the face).
## `launch_speed` = post-bounce speed along the normal (tier faces: sets the launch height h_launch);
## `incoming` = pre-resolve speed into the face (bumpers: the F2 hard-hit test; < 0 = unknown, treated as hard).
func _wk128_contact_pays(collider: Object, n: Vector2, launch_speed: float, incoming: float, up: Vector2) -> bool:
	var bumper: bool = collider != null and collider.has_meta("bumper")
	var rnd: bool = collider != null and collider.has_meta("round")
	var c: Vector2 = (collider as Node2D).global_position if (rnd and collider is Node2D) else Vector2.ZERO
	var key := _wk128_face_key(collider, n, rnd)
	var h: float = _wk128_launch_h(launch_speed)
	_wk135_valve_pay = false   # WK-135 C4
	_wk175_pay_key = key   # WK-175 §4.5 (per-face valve log)
	# WK-175 G1: EVERY contact (tier faces too, was: bumpers only) is classed by local gravity: FLOOR (n.up > bumper_floor_dot,  # WK-175
	# round colliders always) or WALL; per contact. The rules for this class + the active gate set come from Tuning.gate_rules  # WK-175
	# (master off = all zero = every contact pays). WK-135 C2 (floor bumper faces under tier rules) lives in there for WS / FULL.  # WK-175
	var cls: int = _wk135_face_class(n, up, rnd)   # WK-175 (was: if bumper else -1)
	var deck: bool = collider != null and collider.has_meta("firm_hop")   # WK-175: tier-less moving deck (MovingPlatform WK-20e)
	var rules: Dictionary = Tuning.gate_rules(cls, bumper, deck, _wk175c_mode())   # WK-175. WK-175c: + this goat's mode (per-mode scope)
	_wk175c_cls = cls   # WK-175c
	# WK-175 §4.5 hug telemetry (every arm): a WALL contact with another contact on the same face key within WK175_HUG_WINDOW.  # WK-175
	var hug := false   # WK-175
	if collider != null and cls != WK135_FLOOR:   # WK-175
		hug = _wk175_wall_last.has(key) and _wk135_clock - float(_wk175_wall_last[key]) <= WK175_HUG_WINDOW   # WK-175
		_wk175_wall_last[key] = _wk135_clock   # WK-175
		if _wk175_wall_last.size() > 32:   # WK-175: forget faces untouched for longer than the window
			for k in _wk175_wall_last.keys():   # WK-175
				if _wk135_clock - float(_wk175_wall_last[k]) > WK175_HUG_WINDOW:   # WK-175
					_wk175_wall_last.erase(k)   # WK-175
		if hug:   # WK-175
			_wk128_add("wall_hug_contacts", 1.0)   # WK-175
	# dribble detector (telemetry): consecutive contacts on one face without a real bounce's height in between
	if key == _drb_key and _drb_n > 0:
		_drb_n += 1
		if _drb_n == DRIBBLE_CONTACTS:
			_wk128_add("dribble_episodes", 1.0)
	else:
		_drb_key = key
		_drb_n = 1
	_drb_p = global_position
	_drb_nrm = n
	_drb_e = DRIBBLE_BUMPER_PX if bumper else maxf(DRIBBLE_MIN_PX, DRIBBLE_FRAC * h)
	_drb_r = rnd
	_drb_c = c
	if collider != null and not bool(rules["gate"]):   # WK-175 G2: a WR / WS FLOOR face always pays and never reads, writes or
		_last_pay_key = key                              # re-bases arm state (bot refuel-wait: a floor key is never pending)  # WK-175
	elif collider != null:   # WK-175: the gated path (OFF / WR walls / WS walls / FULL)
		var min_speed: float = float(rules["min_speed"])   # WK-175 (was: gate_bumper_min_speed() on wall-rule faces)
		var cd: float = float(rules["cooldown"])   # WK-175 (was: gate_bumper_cooldown() on wall-rule faces)
		if min_speed > 0.0 and incoming >= 0.0 and incoming < min_speed:   # WK-135 C3: F2 scoped to wall rules. WK-175: per rules (WR walls: off)
			_wk128_add("refunds_blocked_speed", 1.0)   # F2: cruise-speed wall touch — a bounce, not a refuel
			_wk128_add("nopay_contacts", 1.0)
			return false
		if cd > 0.0 and _bumper_pay_cd > 0.0 and _super_recent <= 0.0:   # Alt B cap (one bumper refund per player per bumper_refund_cooldown); F3: supers skip it. WK-175: per rules
			_wk128_add("refunds_blocked_cooldown", 1.0)
			_wk128_add("nopay_contacts", 1.0)
			return false
		if _super_recent <= 0.0 and _faces.has(key):   # F1: this face already paid for this bounce (F3: supers skip)
			# Re-base a TIER face on this contact and THIS bounce's own launch height. Without it, a paying bounce that
			# was supercharged (x1.4 height) and then cut short (boosted back down / stomped) left E at 0.9 x 1.4 h, and
			# every later natural bounce (no boost held, e.g. at 0 fuel) fell short of it forever: bots sat at 0 fuel
			# for 280 s (WK-128 build finding; deviation from spec F1 "from the paying contact", flagged in the report).
			# A dribble still never re-arms: by definition it never reaches its own bounce's height.
			# WK-175 G3: WR wall faces (tier AND bumper) re-base too, so a hugger must leave E from the LATEST touch.  # WK-175
			if bool(rules["rebase"]):   # WK-175 (was: if tier_rules)
				var fb: Dictionary = _faces[key]
				fb["p"] = global_position
				fb["e"] = maxf(float(rules["e_min"]), float(rules["e_frac"]) * h)   # WK-175 (was: gate_rearm_min_px / gate_rearm_frac)
			_wk128_add("refunds_blocked_rearm", 1.0)
			_wk128_add("refunds_blocked_rearm_floor" if cls == WK135_FLOOR else "refunds_blocked_rearm_wall", 1.0)   # WK-175 §4.5
			_wk128_add("nopay_contacts", 1.0)
			return false
		var e: float = maxf(float(rules["e_min"]), float(rules["e_frac"]) * h)   # WK-175 (WK-135 C2/C3 tier vs bumper choice now in gate_rules)
		if _valve_armed.has(key):   # WK-135 C4: this face was re-armed by the liveness valve, not by distance
			_valve_armed.erase(key)   # WK-135
			if _super_recent <= 0.0:   # WK-135 (F3: a super pays regardless; not a valve payout)
				_wk135_valve_pay = true   # WK-135
				_wk128_add("refunds_timeout_rearm", 1.0)   # WK-135 §8
		if e > 0.0:
			_faces[key] = {"p": global_position, "n": n, "e": e, "r": rnd, "c": c, "t": _wk135_clock, "v": bool(rules["valve"])}   # WK-135: + "t" (C4). WK-175: + "v" (valve allowed)
		else:
			_faces.erase(key)   # re-arm OFF (A/B): every contact pays, as pre-WK-128
		_last_pay_key = key
		if cd > 0.0:   # WK-175 (was: if not tier_rules): the Alt B cap is a wall-rule lever
			_bumper_pay_cd = cd   # WK-175
	# (collider == null: a legacy caller with no face, e.g. a ghost cloud via GhostPuff — pays as before)
	if hug:   # WK-175 §4.5: the "wall-hug income" metric (D7 / E3)
		_wk128_add("refunds_wall_hug", 1.0)   # WK-175
	if bumper:
		_wk128_add("refunds_bumper", 1.0)
		_wk128_add("refunds_bumper_floor" if cls == WK135_FLOOR else "refunds_bumper_wall", 1.0)   # WK-135 §8
	elif n.dot(up) > 0.5:
		_wk128_add("refunds_tier_floor", 1.0)
	else:
		_wk128_add("refunds_tier_wall", 1.0)
	return true

## WK-135 S2: the ONE entry point for fuel granted by a mode OBJECT (sports ball touch), not a surface. Tagged by `source` for  # WK-135
## telemetry (refunds_<source>, <source>_fuel). Dry-reflect doctrine: nothing while in hitstun. Touches NO supercharge,  # WK-135
## relight (WK-128 R1) or face arm state. Returns the fuel actually added.  # WK-135
func grant_fuel(amount: float, source: StringName = &"object") -> float:  # WK-135
	if amount <= 0.0 or _dead:  # WK-135
		return 0.0  # WK-135
	if in_hitstun():  # WK-135 S2: a stunned toucher is a dry contact
		_wk128_add("%s_fuel_blocked_stun" % source, 1.0)  # WK-135
		return 0.0  # WK-135
	var f0 := fuel  # WK-135
	fuel = minf(Tuning.fuel_max, fuel + amount)  # WK-135
	_wk128_add("refunds_%s" % source, 1.0)  # WK-135 §8 (refunds_ball)
	_wk128_add("%s_fuel" % source, fuel - f0)  # WK-135
	return fuel - f0  # WK-135

## BR-128 hook for the bot refuel dive: true while I am still moving away from the face that last paid me and it has not
## re-armed (thrusting back into it now would only dribble — the contact would not pay). `into` (optional) = the
## direction the caller wants to thrust INTO a surface; then only a face roughly facing against it counts.
func refund_rearm_pending(into: Vector2 = Vector2.ZERO) -> bool:
	if _last_pay_key == "" or not _faces.has(_last_pay_key):
		return false
	var f: Dictionary = _faces[_last_pay_key]
	var n: Vector2 = f["n"]
	if bool(f["r"]):
		n = (global_position - (f["c"] as Vector2)).normalized()
	if into != Vector2.ZERO and n.dot(-into.normalized()) < 0.5:
		return false
	return velocity.dot(n) > 0.0

# ---------------------------------------------------------------- WK-20d R2-R4 (BRAWL pacing rungs, OFF by default)  # WK-20d
# docs/specs/wk20d_brawl_pacing_2026-11-15.md §4.2-4.4 / §6.2. Every rule is gated by its Tuning knob AND BRAWL (GameMode  # WK-20d
# seam: the runner's _mode.id()). Counters go into the per-player wk128 dict (wk20d_*); whiff/protected-fire telemetry is  # WK-20d
# logged in BRAWL whatever the knobs say (no behaviour), so the B0 arm has the same counters as the rung arms.  # WK-20d

## WK-20d: true when this goat plays under BRAWL rules (resolved once through the runner's GameMode; no runner = false).  # WK-20d
func _wk20d_brawl() -> bool:
	if _wk20d_mode < 0:
		var r = identity_resolver
		if r == null or not is_instance_valid(r):
			return false
		var m = r.get("_mode")
		if m == null or not m.has_method("id"):
			return false
		var mid: StringName = m.id()
		_wk20d_mode = 1 if mid == &"brawl" else 0
	return _wk20d_mode == 1

## WK-20d R2/R4: is a super press locked out right now? Counts a dropped fresh press and clears any buffered press.  # WK-20d
func _wk20d_super_lock(sh: bool) -> bool:
	var truce: bool = Tuning.brawl_spawn_super_lock and _spawn_protect > 0.0
	var gate: bool = Tuning.super_whiff_reserve > 0.0 and _wr_block
	if not (truce or gate) or not _wk20d_brawl():
		return false
	_sb_buffer = 0.0   # dropped, not buffered (spec §4.2): no super fires on the unlock frame without a fresh press
	if sh and not _sb_was_held and not _sb_aiming:
		_wk128_add("wk20d_truce_locked_presses" if truce else "wk20d_reserve_locked_presses", 1.0)
		if Tuning.super_lock_cue and not _dead:   # WK-20e: padlock badge (LivingCues) + dry click (AudioManager)
			EventBus.super_lock_pressed.emit(self)   # WK-20e
	return true

## WK-20d QA on every AIM start (no behaviour): R2 "0 arms within 0.05 s of unlock without a fresh press", R4 "0 arms
## while the re-arm gate is up". Both must stay 0.  # WK-20d
func _wk20d_on_arm(fresh: bool) -> void:
	if not _wk20d_brawl():
		return
	if Tuning.brawl_spawn_super_lock and not fresh and _wt_unlock_t < 0.05:
		_wk128_add("wk20d_truce_unlock_buffered_arms", 1.0)
	if _wr_block and Tuning.super_whiff_reserve > 0.0:
		_wk128_add("wk20d_reserve_gate_violations", 1.0)

## WK-20d: _fire_super opened a window. Telemetry: supers fired while spawn-protected (R2 must make it 0).  # WK-20d
func _wk20d_on_fire(fuel_at_fire: float) -> void:
	_wb_t = -1.0   # a new super ends any running brake
	if not _wk20d_brawl():
		_w_track = false
		return
	_wk128_add("wk20d_supers", 1.0)
	if _spawn_protect > 0.0:
		_wk128_add("wk20d_supers_fired_protected", 1.0)
	_w_track = true
	_w_fuel_at_fire = fuel_at_fire
	_w_contact = false
	_w_landed = false
	_w_surface = false
	_w_paid = false
	_w_stunned = _stun_timer > 0.0
	_w_locked = fuel_locked
	_w_channel = false

## WK-20d per-frame window bookkeeping; judges the whiff the frame super_active ends.  # WK-20d
func _wk20d_window_tick() -> void:
	if not _w_track:
		return
	if _stun_timer > 0.0: _w_stunned = true
	if fuel_locked: _w_locked = true
	if _channel_timer > 0.0: _w_channel = true
	if _super_recent > 0.0:
		return
	_w_track = false
	# R4 qualifying fumble: no landed smash (protected / Star / Counter contacts still qualify), no paying contact,
	# never in hitstun, not Unlimited Boost.
	var fumble: bool = not _w_landed and not _w_paid and not _w_stunned and not _w_locked
	# R3 qualifying whiff: no smash-branch contact at all, no surface contact, not stunned / Unlimited / pulled / channeling.
	var whiff: bool = not _w_contact and not _w_surface and not _w_stunned and not _w_locked \
			and _pulled <= 0.0 and not _w_channel
	if fumble:
		_wk128_add("wk20d_fumbles", 1.0)
	if whiff:
		_wk128_add("wk20d_whiffs", 1.0)
	# R3 whiff brake
	var sp: float = velocity.length()
	if whiff and Tuning.super_whiff_brake_speed > 0.0 and sp > Tuning.super_whiff_brake_speed:
		_wb_t = 0.0
		_wb_v0 = sp
		_wb_dir = velocity / sp
		_wb_reached = false
		_wk128_add("wk20d_whiff_brakes", 1.0)
		_wk128_add("wk20d_whiff_brake_v0_sum", sp)
	# R4 fumble reserve: min(reserve, fuel at fire), then the re-arm gate until the next paying contact
	if fumble and Tuning.super_whiff_reserve > 0.0:
		var res: float = minf(Tuning.super_whiff_reserve, _w_fuel_at_fire)
		var f0 := fuel
		fuel = minf(Tuning.fuel_max, fuel + res)
		_wr_block = true
		_wk128_add("wk20d_reserves", 1.0)
		_wk128_add("wk20d_reserve_fuel", fuel - f0)
		if res > _w_fuel_at_fire + 0.001:
			_wk128_add("wk20d_reserve_over_fire", 1.0)   # QA: must stay 0

## WK-20d R3: while braking, cap |v| on a linear schedule v0 -> super_whiff_brake_speed over super_whiff_brake_time.
## Scales only (never adds speed, never reverses direction); a contact / hitstun / Unlimited / pull ends it.  # WK-20d
func _wk20d_brake_tick(delta: float) -> void:
	if _wb_t < 0.0:
		return
	if _stun_timer > 0.0 or fuel_locked or _pulled > 0.0 or _channel_timer > 0.0:
		_wb_t = -1.0
		_wk128_add("wk20d_whiff_brake_aborted", 1.0)
		return
	_wb_t += delta
	var target: float = Tuning.super_whiff_brake_speed
	var dur: float = maxf(Tuning.super_whiff_brake_time, 0.0001)
	var k: float = clampf(_wb_t / dur, 0.0, 1.0)
	var cap: float = lerpf(_wb_v0, target, k)
	var sp: float = velocity.length()
	if sp > cap and sp > 0.001:
		velocity *= cap / sp
	if not _wb_reached and velocity.length() <= 750.0 and _wb_t <= 0.2 + 0.0001:
		_wb_reached = true
		_wk128_add("wk20d_whiff_brake_reached750", 1.0)
	if k >= 1.0:
		_wb_t = -1.0
		wk128["wk20d_last_brake_end_speed"] = velocity.length()

## WK-20d R3: a surface contact (any slide collision) disqualifies an open window and ends a running brake.  # WK-20d
func _wk20d_touched() -> void:
	_w_surface = true
	if _wb_t >= 0.0:
		_wb_t = -1.0
		_wk128_add("wk20d_whiff_brake_aborted", 1.0)

## WK-20d R4: a paying contact lifts the re-arm gate and voids the open window's reserve.  # WK-20d
func _wk20d_paid() -> void:
	_w_paid = true
	_wr_block = false

func _wk20d_reset() -> void:  # WK-20d
	_w_track = false
	_wb_t = -1.0
	_wr_block = false
	_wt_unlock_t = INF
	_wk136_burn_t = -1.0   # WK-136

## WK-20d (bot lane / HUD): true while a super press would be dropped (spawn truce or the fumble-reserve re-arm gate).  # WK-20d
func super_arm_locked() -> bool:
	return ((Tuning.brawl_spawn_super_lock and _spawn_protect > 0.0) \
			or (Tuning.super_whiff_reserve > 0.0 and _wr_block)) and _wk20d_brawl()

## WK-20d QA: true while the fumble-reserve re-arm gate is up.  # WK-20d
func whiff_reserve_gate() -> bool:
	return _wr_block

func _handle_smashes() -> void:
	var my_speed := velocity.length()
	for b in _hit_area.get_overlapping_bodies():
		if b == self or not is_instance_valid(b):
			continue
		var is_player: bool = b is Player
		if is_player and b.is_dead():
			continue
		# WK-210 (CD8-11): Trials is co-op - goats pass through each other (head-bounce / smash / shove are versus mechanics; on
		# SKY LADDER a partner climbing underneath was bounced back down again and again). Props (ball, crates) still collide.
		if is_player and Tuning.wk210_trials_coop_pass and _wk175c_mode() == &"trials":   # WK-210
			continue   # WK-210

		# Counter Shield (spec 3.4): ANY body contact during the live window counter-launches
		# the toucher — including Star holders (the timed parry is the one answer to Star).
		if counter_active and is_player and _smash_cd <= 0.0 and b._spawn_protect <= 0.0:
			var cdir := (b.global_position - global_position).normalized()
			if cdir == Vector2.ZERO:
				cdir = Vector2.UP
			if b.counter_active:
				# two live shields: comedy BOING — both knocked apart, no hitstun
				b.velocity = cdir * 700.0
				velocity = -cdir * 700.0
			else:
				b.receive_counter_launch(cdir * Tuning.pu_counter_reflect_impulse, self)
			_smash_cd = 0.3
			_w_contact = true   # WK-20d R3: a contact
			return
		# Star (contact_launch, spec 3.3): ANY contact flings the other player, regardless of speed.
		if contact_launch and is_player and _smash_cd <= 0.0:
			if b.contact_launch:
				_soft_separate(b)   # two Stars: mutual clang, no impulse to either (spec 3.3)
				continue
			var imp := (b.global_position - global_position).normalized() * Tuning.pu_star_contact_impulse
			b.receive_smash(imp, self)
			EventBus.smashed.emit(self, b, imp)
			_smash_cd = 0.3
			_w_contact = true   # WK-20d R3: a contact
			return
		if is_player:
			# Black Hole (spec 3.6/P6): bodies DRAGGED into a channeler crash and stack — they are
			# not attacks. Only deliberate propulsion (boosting / a fresh super) or storm balls
			# break the channel; ball hits and eval'd smashes route via receive_smash directly.
			if b.is_channeling() and not (_boosting_now or _super_recent > 0.0):
				_soft_separate(b)
				continue
			# Two-tier contact (lethality spec §2.1). SMASH iff:
			#   (I am a fired super OR a flying stunned body)   -- the smash license
			#   AND relative closing speed >= smash_impact_min   -- anti-graze safety gate
			#   AND I am the faster body                         -- tiebreak, no double-apply
			# Everything else is a SHOVE (§2.3): honest physics, no hitstun.
			# Pairwise immunity (QA critical fix): a stunned flying body is a weapon against
			# everyone EXCEPT its own stunner. Without this, every landed super was suicide —
			# the victim exits at cap while the attacker keeps smash_self_retain (10%), so the
			# victim's own out-flying body counter-smashed the attacker the very next frame.
			# B smashing C still works (Pillar 3 chains protected).
			var eligible: bool = _super_recent > 0.0 or (_stun_timer > 0.0 and b != _stunned_by)
			var rel: float = (velocity - b.velocity).length()
			if eligible and _smash_cd <= 0.0 and rel >= Tuning.smash_impact_min and (my_speed > b.velocity.length() or (is_equal_approx(my_speed, b.velocity.length()) and get_instance_id() < b.get_instance_id())):
				# Hit solidity (kill-zone recovery spec §3.1/§3.2): both are circle colliders, so the
				# line-of-centers IS the contact normal. s = how head-on the hit is (1=center, 0=graze).
				# Launch scales with s; the momentum not spent launching becomes comedic spin.
				_w_contact = true   # WK-20d R3: the smash branch ran (protected / Star / Counter targets included)
				var n := (b.global_position - global_position).normalized()
				var vdir := velocity.normalized()
				var s: float = clampf(vdir.dot(n), 0.0, 1.0)
				# v2 feel: knockback_dealt_mult scales the attacker's impulse BEFORE the smash_impulse_max
				# clamp (minf below), so top-end hits still clamp identically for everyone — the lever only
				# shapes SUB-CAP hits (chains/grazes = "hit solidity"). Cannot manufacture a bigger one-shot.
				var raw_impulse: float = (Tuning.smash_impulse_base + my_speed * Tuning.smash_impulse_from_attacker) * profile.eff_knockback_dealt()  # physical ceiling
				var launch_scale: float = Tuning.smash_launch_floor + (1.0 - Tuning.smash_launch_floor) * s  # baseline..cap (v2, no gate)
				var impulse_mag: float = minf(raw_impulse, Tuning.smash_impulse_max * launch_scale)   # baseline -> cap, never above physical
				# v3 §12.3: read the victim's PRE-HIT damage level (before receive_smash escalates it) and
				# multiply the launch AFTER the smash_impulse_max clamp, BEFORE the max_speed limit in
				# receive_smash. Lv0 x1.0 / Lv1 x1.33 / Lv2 x1.66 -> a Lv2 center hit (2200*1.66=3652)
				# is then clamped to max_speed (3000) by receive_smash. The ONLY sanctioned exceedance of 2200.
				var victim_dmg_level: int = b.damage_level
				# WK-127 (c): receive_smash ignores a Star / spawn-protected / Counter-Shield victim (no launch,
				# no sting, no hitstun), so such a contact is not a landed smash for the QA feed below.
				var victim_takes_hit: bool = not (b.invincible or b._spawn_protect > 0.0 or b.counter_active)
				impulse_mag *= b.damage_launch_mult()
				var impulse := vdir * impulse_mag   # launch direction unchanged (along attacker travel)
				var angular_kick: float = Tuning.smash_spin_max * (1.0 - s) * signf(vdir.cross(n))
				b.receive_smash(impulse, self, s, angular_kick)
				# Cancel most of your own momentum: you stop on impact rather than riding them off the edge.
				velocity *= Tuning.smash_self_retain
				# Chain-body credit (QA fix): when a stunned flying BODY smashes someone, the
				# kill/score/round_stats credit belongs to the LAUNCHER who smashed the body —
				# an uncontrolled projectile can't farm points. (Pairwise immunity in
				# receive_smash still keys off the physical body: b's stunner is `self`.)
				var attacker_for_credit: Player = self
				if _super_recent <= 0.0 and _stun_timer > 0.0 \
						and _stunned_by != null and is_instance_valid(_stunned_by):
					attacker_for_credit = _stunned_by
					b.credit_attacker(attacker_for_credit)
				EventBus.smashed.emit(attacker_for_credit, b, impulse)
				# Hit-solidity QA feed (kill-zone spec §8): one entry per qualifying smash.
				# launch_speed read AFTER receive_smash (victim velocity already includes the impulse).
				if victim_takes_hit and (launch_scale > 0.0 or impulse_mag >= Tuning.smash_sting_min_impulse):
					_w_landed = true   # WK-20d R4: a landed smash pays no fumble reserve
					EventBus.smash_landed.emit(attacker_for_credit, b, {
						"solidity": s,
						"launch_scale": launch_scale,
						"launch_speed": b.velocity.length(),
						"angle_deg": rad_to_deg(impulse.angle()),
						"by_super": _super_recent > 0.0,
						"victim_fuel_after": b.fuel,
						"starved": b.fuel < Tuning.super_boost_min_fuel,
						"spin": angular_kick,
						"victim_damage_level": victim_dmg_level,     # v3 §8/§12: victim's PRE-HIT damage level (0/1/2)
						"launch_mult": Tuning.dmg_launch_mult[victim_dmg_level],  # v3: the 1.0/1.33/1.66 applied
						"sting_applied": b._last_sting_applied,      # §8: fuel actually drained by the sting
					})
				_smash_cd = 0.3
				return
			else:
				# PLAYER HEAD-BOUNCE (owner 2026-07-16, Mario-coop style): falling onto another player
				# from above relaunches ME upward like a surface bounce; they take a squash + small
				# nudge. Non-smash path ONLY (license/gate above already returned), NEVER while stunned
				# (dry-reflect doctrine: hitstun ends by TIME — a head is a surface like any other),
				# NO fuel refund (a head is not a refuel station — no hover-farming an opponent).
				var to_b: Vector2 = (b.global_position - global_position).normalized()
				var closing_down: float = velocity.y - b.velocity.y
				if _stun_timer <= 0.0 and _shove_cd <= 0.0 and to_b.y > 0.7 \
						and closing_down >= Tuning.player_bounce_min_closing:
					velocity.y = -Tuning.player_bounce_speed   # keep horizontal momentum, Mario-style
					_squash_timer = 0.12
					_shove_cd = 0.3
					_w_contact = true   # WK-20d R3: a head-bounce relaunch is a contact (never brake after it)
					if not b.invincible and b._spawn_protect <= 0.0:
						b._squash_timer = 0.12
						b.velocity += to_b * Tuning.player_bounce_victim_push
						# same credit rule as the shove: a stomp that carries someone over the line
						if closing_down >= Tuning.shove_credit_min_rel:
							b.credit_attacker(self)
					EventBus.bounced.emit(self)
					EventBus.bounced_juicy.emit(self, Tuning.player_bounce_speed, b.global_position)
					return
				_soft_separate(b)
		else:
			# props (ball / crate / support): plain speed gate — a fast heavy ball doesn't need a
			# super license, it IS one (spec §2.1)
			if _smash_cd <= 0.0 and my_speed >= Tuning.smash_impact_min and b.has_method("receive_smash"):
				# Hit solidity (kill-zone recovery spec §3.1/§3.2) — same treatment in the prop branch.
				var n := (b.global_position - global_position).normalized()
				var vdir := velocity.normalized()
				var s: float = clampf(vdir.dot(n), 0.0, 1.0)
				# v2 feel: knockback_dealt_mult scales the attacker's impulse BEFORE the smash_impulse_max
				# clamp (minf below), so top-end hits still clamp identically for everyone — the lever only
				# shapes SUB-CAP hits (chains/grazes = "hit solidity"). Cannot manufacture a bigger one-shot.
				var raw_impulse: float = (Tuning.smash_impulse_base + my_speed * Tuning.smash_impulse_from_attacker) * profile.eff_knockback_dealt()  # physical ceiling
				var launch_scale: float = Tuning.smash_launch_floor + (1.0 - Tuning.smash_launch_floor) * s  # baseline..cap (v2, no gate)
				var impulse_mag: float = minf(raw_impulse, Tuning.smash_impulse_max * launch_scale)   # baseline -> cap, never above physical
				# v3 §12.3: launch multiplier by victim's pre-hit damage level. Props have no damage_level
				# (never escalate), so this is x1.0 for them; guarded so a future damageable prop composes.
				if b.has_method("damage_launch_mult"):
					impulse_mag *= b.damage_launch_mult()
				var impulse := vdir * impulse_mag
				var angular_kick: float = Tuning.smash_spin_max * (1.0 - s) * signf(vdir.cross(n))
				b.receive_smash(impulse, self, s, angular_kick)
				_smash_cd = 0.3
				_w_contact = true   # WK-20d R3: a prop smash (ball / crate) is a contact
				return

## The SHOVE (lethality spec §2.3): momentum-scaled body-check along the separation axis.
## Visible, positional, NO hitstun/sting — the victim keeps full control and can boost back.
## Applied to self each frame it triggers; the other player mirrors it in their own frame, so the
## push is mutual. Rate-limited (_shove_cd) so an overlap doesn't machine-gun kicks.
func _soft_separate(other) -> void:
	if _shove_cd > 0.0:
		return
	var d: Vector2 = global_position - other.global_position
	var dist: float = d.length()
	if dist <= 0.01:
		return
	var rel: float = (velocity - other.velocity).length()
	var push := clampf(rel * Tuning.soft_bump_scale, Tuning.soft_bump_min, Tuning.soft_bump_max)
	velocity += (d / dist) * push
	_shove_cd = 0.3
	# Body-check credit (§2.3): a shove that carries someone over the line must credit the
	# checker, not read as a suicide. Standard kill_credit_window via credit_attacker.
	if rel >= Tuning.shove_credit_min_rel and other is Player \
			and other._spawn_protect <= 0.0 and not other.invincible:
		other.credit_attacker(self)

## The HAZARD SHOVE (v1_moving_hazard.md §1.2): a kinematic moving-hazard's contact path. It is the
## SHOVE path exposed to a non-player mover — momentum along `dir`, clamped to the EXACT soft-bump
## band (identical clampf to _soft_separate), NO hitstun / NO sting / NO damage escalation / NO
## kill-credit change. The victim keeps FULL control and can boost-recover (the recovery gamble, C5,
## is preserved by construction — the hazard NEVER routes through receive_smash/kill).
##   `magnitude` = the relative contact speed |hazard_contact_velocity - player.velocity| (fast at the
##   pendulum bottom, ~0 at the apex), so a full-swing clip clamps to soft_bump_max and an apex graze
##   barely nudges — the arm's readable speed IS its readable threat.
##   `dir` = the hazard's motion direction (fling you the way it swings, toward the void it overhangs).
## Fence (§2 credit ruling): does NOT set/overwrite last_attacker — a hazard is not a Player, so a
## resulting ring-out resolves through the existing 6.0s last-attacker fallback (credited if a player
## tagged the victim, else an uncredited self-fall). This method never touches credit state.
func receive_shove(dir: Vector2, magnitude: float, _source) -> void:
	if _dead:
		return
	if invincible or _spawn_protect > 0.0:
		return   # Star / fresh-spawn: parity with receive_smash — take zero knockback
	if _shove_cd > 0.0:
		return   # reuse the existing per-victim shove rate-limit (0.3s) — no re-hit machine-gun
	var d := dir.normalized()
	if d == Vector2.ZERO:
		return
	# IDENTICAL clamp to _soft_separate (the fence: reuse soft_bump_*, redefine nothing).
	var push := clampf(magnitude * Tuning.soft_bump_scale, Tuning.soft_bump_min, Tuning.soft_bump_max)
	velocity = (velocity + d * push).limit_length(Tuning.max_speed)
	_shove_cd = 0.3
	# WY1 instrumentation (§2): stamp the contact time so round_stats can mark hazard-assisted falls.
	# NO hitstun, NO _stunned_by, NO sting, NO damage_level, NO last_attacker — deliberately absent.
	_last_hazard_contact_msec = Time.get_ticks_msec()
	EventBus.hazard_shoved.emit(self, d, push)

## WK-96 HAZARD SMASH (owner 2026-11-14: pendulums passed through players). A fast heavy mover (pendulum
## ball) hits like a smash: my velocity component INTO the ball is killed (heavy-body contact), `impulse`
## is added, and I'm guaranteed to leave along `normal` at >= `min_normal_speed` (so the ball can never be
## seen sliding through me). Applies hitstun (the standard impulse formula) + tumble + hit flash, cancels
## an in-progress super aim, breaks a Black Hole channel. Fence: NO fuel sting, NO damage escalation, NO
## kill credit — last_attacker is untouched, so a ring-out still credits whoever tagged me within the
## window; _stunned_by clears (as receive_smash does for a null attacker). Star / spawn-protect / a live
## Counter Shield take nothing. Returns true if the hit landed. Emits EventBus.smashed(null, self, impulse)
## so Juice/Audio play the full smash beat (all subscribers handle a null attacker).
func receive_hazard_smash(impulse: Vector2, normal: Vector2, min_normal_speed: float, spin: float) -> bool:
	if _dead or invincible or counter_active or _spawn_protect > 0.0:
		return false
	if _channel_timer > 0.0:
		_channel_timer = 0.0
		channel_broken = true
	cancel_super_aim()
	var n := normal.normalized()
	var inward := velocity.dot(n)
	if inward < 0.0:
		velocity -= n * inward
	velocity += impulse * profile.eff_knockback_taken()
	var vn := velocity.dot(n)
	if vn < min_normal_speed:
		velocity += n * (min_normal_speed - vn)
	velocity = velocity.limit_length(Tuning.max_speed)
	_stunned_by = null
	var st := Tuning.hitstun_base + impulse.length() * Tuning.hitstun_per_impulse
	_stun_timer = minf(st, Tuning.hitstun_max)
	_spin_vel = spin
	_flash_timer = 0.12
	_last_hazard_contact_msec = Time.get_ticks_msec()   # WY1 hazard-assisted-fall instrumentation
	EventBus.smashed.emit(null, self, impulse)
	return true

## WK-96: no-stun separation for a body the hazard ALREADY smashed this swing (re-hit gate): the ball
## accelerates out of a low-speed hit and can catch its victim again — keep me moving out along `normal`
## at >= `min_normal_speed` so it never visibly slides through me. No hitstun, no FX, no credit change.
func hazard_push_out(normal: Vector2, min_normal_speed: float) -> void:
	if _dead or invincible or _spawn_protect > 0.0:
		return
	var n := normal.normalized()
	var vn := velocity.dot(n)
	if vn < min_normal_speed:
		velocity = (velocity + n * (min_normal_speed - vn)).limit_length(Tuning.max_speed)

## Seconds since the last moving-hazard shove (v1_moving_hazard §2 WY1). Large when never shoved.
func hazard_contact_dt_s() -> float:
	if _last_hazard_contact_msec <= 0:
		return 9999.0
	return float(Time.get_ticks_msec() - _last_hazard_contact_msec) / 1000.0

func receive_smash(impulse: Vector2, attacker, s: float = 1.0, angular_kick: float = 0.0) -> void:
	if _dead:
		return
	if counter_active:
		# Counter Shield (spec 3.4): the parry — the attacker is counter-launched instead,
		# the holder takes ZERO impulse/stun. Beats Star (bypasses invincibility).
		if attacker != null and is_instance_valid(attacker) and attacker is Player and not attacker.is_dead():
			var dir: Vector2 = (attacker.global_position - global_position).normalized()
			if dir == Vector2.ZERO:
				dir = Vector2.UP
			if attacker.counter_active:
				# two live shields colliding: both knocked apart, no hitstun (comedy BOING)
				attacker.velocity = dir * 700.0
				velocity = -dir * 700.0
			else:
				attacker.receive_counter_launch(dir * Tuning.pu_counter_reflect_impulse, self)
		return
	if invincible or _spawn_protect > 0.0:
		return   # Star / fresh-spawn: take zero knockback, zero hitstun, zero sting
	if _channel_timer > 0.0:
		# Black Hole: any hit during the channel cancels it — no fuel refill (spec 3.6)
		_channel_timer = 0.0
		channel_broken = true
	# Smash sting (lethality spec §2.2): qualifying hits chunk the victim's tank BEFORE hitstun.
	# Dropping below super_boost_min_fuel starves the escape super — sting -> starve -> kill.
	# Kill-zone spec v2 §3.2: sting scales with SOLIDITY s (not launch_scale, whose 0.6 floor would
	# starve everyone). Gated on impulse >= smash_sting_min_impulse: a baseline graze (~1320 < 1500)
	# stings NOTHING; sting rises with s from s~=0.21 up; a dead-center hit (s=1) stings the full amount.
	# v3 §12: the ISOLATED sting (smash_sting_fuel * s) is UNCHANGED — the compounding multiplier is gone,
	# replaced by the damage system below. Grazes (below the gate) sting 0 (the glance-0 property holds).
	if impulse.length() >= Tuning.smash_sting_min_impulse and not fuel_locked:
		var sting: float = Tuning.smash_sting_fuel * s
		fuel = maxf(0.0, fuel - sting)
		_last_sting_applied = sting
	else:
		_last_sting_applied = 0.0
	# v3 §12.2: damage escalation on a QUALIFYING smash (same 1500 gate as the sting — glances don't
	# escalate). Increment damage_level (caps at 2) and re-arm the full 8s heal timer. The launch
	# multiplier was already read from the PRE-HIT level in _handle_smashes, so the hit that takes you
	# to Lv1 launches x1.0 and the hit received WHILE at Lv1 launches x1.33.
	if impulse.length() >= Tuning.smash_sting_min_impulse:
		damage_level = mini(damage_level + 1, 2)
		_dmg_heal_t = Tuning.dmg_heal_time
		EventBus.player_damaged.emit(self, damage_level)   # audio: Lv1 / Lv2 escalate cue
	# Smashed while aiming (spec §1.1): aim CANCELS, (stung) fuel retained, no super fires.
	cancel_super_aim()
	# v2 feel: knockback_taken_mult scales HOW FAR I fly, applied to the impulse BEFORE the max_speed
	# clamp. Deliberately NOT applied to the sting/hitstun reads above (those keep the unscaled impulse
	# — the lever is weight, not immunity). Floor 0.90 keeps a clean centered super still lethal (§1.1).
	velocity = (velocity + impulse * profile.eff_knockback_taken()).limit_length(Tuning.max_speed)
	if attacker != null and attacker is Player:
		last_attacker = attacker
		_attacker_timer = Tuning.kill_credit_window_ringout   # v2_kill_shape §3: retain 6.0; kill() gates by cause
		_attacker_age = 0.0
	# pairwise smash immunity: while THIS hitstun lasts, my flying body never smashes my stunner
	# back, and any smash my body lands is credited to them (chain launcher credit)
	_stunned_by = attacker if (attacker != null and attacker is Player) else null
	var st := Tuning.hitstun_base + impulse.length() * Tuning.hitstun_per_impulse
	_stun_timer = minf(st, Tuning.hitstun_max)
	_spin_vel = angular_kick   # kill-zone spec §3.2: the clip-spin readability signal
	_flash_timer = 0.12

## Counter Shield launch (spec 3.4): velocity REPLACED (arrive at 2800, leave at 1400) +
## standard hitstun. Bypasses Star invincibility — the one answer to the rare power.
## Kill credit goes to the shield holder (it's their attack).
func receive_counter_launch(impulse: Vector2, holder) -> void:
	if _dead or _spawn_protect > 0.0:
		return
	if _channel_timer > 0.0:
		_channel_timer = 0.0
		channel_broken = true
	# sting line applies here too — Counter reflect (1400) sits below it BY DATA (spec §2.2)
	if impulse.length() >= Tuning.smash_sting_min_impulse and not fuel_locked:
		fuel = maxf(0.0, fuel - Tuning.smash_sting_fuel)
	cancel_super_aim()   # it stuns: any hitstun-applying hit cancels an in-progress aim
	velocity = impulse.limit_length(Tuning.max_speed)
	if holder != null and holder is Player:
		last_attacker = holder
		_attacker_timer = Tuning.kill_credit_window_ringout   # v2_kill_shape §3: retain 6.0; kill() gates by cause
		_attacker_age = 0.0
	_stunned_by = holder if (holder != null and holder is Player) else null   # pairwise immunity
	var st := Tuning.hitstun_base + impulse.length() * Tuning.hitstun_per_impulse
	_stun_timer = minf(st, Tuning.hitstun_max)
	_flash_timer = 0.12
	EventBus.smashed.emit(holder, self, impulse)

## Ring of Fire kill credit (spec 3.7): a ring launch that carries someone out scores the owner.
func credit_attacker(attacker) -> void:
	if attacker != null and attacker != self and attacker is Player:
		last_attacker = attacker
		_attacker_timer = Tuning.kill_credit_window_ringout   # v2_kill_shape §3: retain 6.0; kill() gates by cause
		_attacker_age = 0.0

## WK-23/24: my identity colour — the runner's player_color(i) (WK-08: the colour of the goat skin I
## wear), or the skin colour directly when no runner is attached (dev / headless harness).
func identity_color() -> Color:
	if identity_resolver != null and is_instance_valid(identity_resolver) \
			and identity_resolver.has_method("color_of_player"):
		var c: Color = identity_resolver.color_of_player(self)
		return c
	return PlayerIdentity.color_for_skin(skin)

## WK-24: the Player who would be CREDITED if I were rung out right now (the same last_attacker record
## and ring-out window kill() uses; chain hits already hold the launcher via credit_attacker), or null.
## Presentation read only — never mutates credit state.
func credit_holder():
	if last_attacker == null or not is_instance_valid(last_attacker) or not (last_attacker is Player):
		return null
	if last_attacker == self or _attacker_age > Tuning.kill_credit_window_ringout:
		return null
	return last_attacker

func flash() -> void:
	_flash_timer = 0.12

func apply_impulse_vector(v: Vector2) -> void:
	# Impulsable (INV-3) — explosions etc. Star is knockback-immune; a live Counter Shield
	# blocks explosion knockback on the holder (spec 3.3/3.4). Hazards still instakill.
	if _dead or invincible or counter_active:
		return
	# Explosion sting (lethality §2.2): impulse arrives with linear falloff (Forces.gd), so the
	# threshold means only near-epicenter blasts starve fuel — bombs should scare people.
	if v.length() >= Tuning.smash_sting_min_impulse and _spawn_protect <= 0.0 and not fuel_locked:
		fuel = maxf(0.0, fuel - Tuning.smash_sting_fuel)
	velocity = (velocity + v).limit_length(Tuning.max_speed)

func force_super_boost() -> void:
	# Ring of Fire (spec 3.7): instant full-power super-boost — current aim if the stick is past
	# deadzone, else current velocity direction, else straight up. Full control kept (no hitstun),
	# actual fuel untouched; any in-progress aim is consumed/replaced. Fully consistent with the
	# un-charged model: every super is full power (lethality §1.5 edge cases).
	if _dead:
		return
	cancel_super_aim()
	var dir := Vector2.UP
	if _aim_active:
		dir = _last_aim
	elif velocity.length() > 40.0:
		dir = velocity.normalized()
	velocity = dir * Tuning.super_boost_impulse_full
	_super_recent = Tuning.super_active_time   # a ring launch is a super — smash license + channel-break
	_wk128_reset_relight()                     # WK-128 R1: a super (incl. a ring launch) starts a new relight episode
	_w_track = false                           # WK-20d: a ring launch drains no fuel -> never a whiff brake / fumble reserve
	_wb_t = -1.0                               # WK-20d
	EventBus.super_boosted.emit(self)

func cancel_super_aim() -> void:
	# cancel an in-progress super AIM, fuel retained (smashed mid-aim / Black Hole / Ring of Fire)
	_sb_aiming = false
	_sb_aim_t = 0.0

func start_channel(dur: float) -> void:
	# Black Hole
	if not _dead:
		_channel_timer = dur

func is_channeling() -> bool:
	return _channel_timer > 0.0

func reset_powerup_state() -> void:
	slow_factor = 1.0
	wings_flaps = 0
	_channel_timer = 0.0
	channel_broken = false
	rainbow = false
	silhouette = false

func kill(cause: StringName, attacker = null) -> void:
	if attacker == null and last_attacker != null and is_instance_valid(last_attacker):
		# v2_kill_shape §3: gate the retained last-attacker credit by cause. Ring-outs/pit falls get the
		# extended 6.0 window (captures the 3-5s failed-recovery arc); every other cause keeps the 4.0
		# standard. Beyond the window = genuine self-fall -> attacker stays null (§1b -1 self-floor holds).
		var window: float = Tuning.kill_credit_window_ringout if cause == &"ring_out" else Tuning.kill_credit_window
		if _attacker_age <= window:
			attacker = last_attacker   # knocked into a hazard / off the map = the smasher's kill
	KillPipeline.kill(self, cause, attacker)

## Seed a transient damage level (killrace §5: double-KO SD revives both pre-damaged at Lv2 so the
## first clean near-edge hit resolves the 1v1 — the damage system is the timer). Re-arms the heal.
func seed_damage(level: int) -> void:
	damage_level = clampi(level, 0, 2)
	_dmg_heal_t = Tuning.dmg_heal_time

func mark_dead() -> void:
	_dead = true
	visible = false
	_wk48_stop()   # WK-48: a dead goat never reads as sputtering
	_wk232b_pend = false   # WK-232b: a dead goat never coughs a refused press
	if _hit_area:
		_hit_area.monitoring = false
	_streak_pts.clear()               # §2: drop the jetstream ribbon on death (no stale trail)
	if _streak:
		_streak.visible = false
	_hide_touch_ring()

func respawn(pos: Vector2) -> void:
	_dead = false
	visible = true
	modulate.a = 1.0                # clear any mid-blink alpha from the previous life
	if _shadow:
		_shadow.visible = false     # top_level shadow: hide until physics places it fresh
	if _hit_area:
		_hit_area.monitoring = true
	global_position = pos
	_respawn_phys_frame = Engine.get_physics_frames()   # WK-112 BUG-1: hazard overlap lists are stale until re-stepped
	velocity = Vector2.ZERO
	fuel = Tuning.fuel_max
	_streak_pts.clear()               # §2: a fresh life starts with no jetstream ribbon
	if _streak:
		_streak.visible = false
	_stun_timer = 0.0
	_stunned_by = null
	_spin_vel = 0.0
	last_attacker = null            # a new life never owes kill credit to the old one
	_attacker_timer = 0.0
	_hide_touch_ring()              # WK-24: frozen pop-ins skip _update_visual — never carry a stale ring
	damage_level = 0                # v3 §12.5: a fresh life is always healthy (no carried damage)
	_dmg_heal_t = 0.0
	_last_sting_applied = 0.0
	_sb_aiming = false
	_sb_aim_t = 0.0
	_sb_aim_dir = Vector2.UP
	_sb_lockout = 0.0
	_sb_buffer = 0.0
	_wk232b_pend = false   # WK-232b: a fresh life has no pending refused press, gap or shake
	_wk232b_gap_t = 0.0   # WK-232b
	_wk232b_shake_t = 0.0   # WK-232b
	_sb_was_held = false
	_boost_was_held = false
	_wk128_reset_relight()          # WK-128 E2: respawn clears relight state and face memory
	_wk20d_reset()                  # WK-20d: a fresh life has no open whiff record, brake or re-arm gate
	_faces.clear()
	_valve_armed.clear()   # WK-135 E13: respawn clears arm memory and timeout clocks
	_valve_log.clear()   # WK-135
	_valve_over = false   # WK-135
	_wk175_wall_last.clear()   # WK-175 E12: respawn clears face memory (hug test, per-face valve log, zero-fuel streak)
	_wk175_valve_face.clear()   # WK-175
	_wk175_zero_t = 0.0   # WK-175
	_wk175c_flare_t = 0.0   # WK-175c
	_wk175c_pay_t = -100.0   # WK-175c
	_wk175c_tok_t = -100.0   # WK-175c
	_wk175c_paid_key = ""   # WK-175c
	_wk48_stop()   # WK-48
	_last_pay_key = ""
	_bumper_pay_cd = 0.0
	_drb_key = ""
	_drb_n = 0
	secs_since_input = 0.0
	_spawn_protect = SPAWN_PROTECT_TIME
	# clear powerup state (PowerupSystem's death sweep also runs; this covers round respawns)
	held_powerup = ""
	active_powerup = ""
	powerup_time_left = 0.0
	fuel_locked = false
	invincible = false
	contact_launch = false
	counter_active = false
	bounce_mult = 1.0
	rainbow = false
	silhouette = false
	channel_broken = false
	slow_factor = 1.0
	wings_flaps = 0
	_channel_timer = 0.0
	# Reset the animation/pose to idle (owner 2026-07-18: bouncers sometimes spawned squished). A
	# death mid-bounce (_squash_timer>0) or mid-charge leaves the squash/charge sprite + a deformed
	# _body.scale; _frozen_preaim (pop-in, SD revive) never rewrites these, so a frozen respawn holds
	# the stale pose until unfreeze. Clear them here so every spawn starts on the clean idle pose.
	_squash_timer = 0.0
	_charge_flight_t = 0.0
	_anim_t = 0.0
	_spin_vel = 0.0
	if _body:
		_body.rotation = 0.0
		_body.scale = Vector2.ONE
	if _sprite and _pose != &"idle":
		_pose = &"idle"
		_apply_idle_sprite()

func _update_visual(aim_dir: Vector2, boosting: bool, aiming: bool, stunned: bool, delta: float) -> void:
	# spawn-protection blink (whole creature). WK-196: sports courts floor the trough higher so goats stay trackable on light paintings
	var blink_floor: float = Tuning.wk196_sports_blink_floor if _wk175c_mode() == &"sports" else Tuning.wk196_blink_floor  # WK-196
	modulate.a = (blink_floor + (1.0 - blink_floor) * absf(sin(_spawn_protect * 22.0))) if _spawn_protect > 0.0 else 1.0  # WK-196
	_anim_t += delta
	if _body:
		if stunned:
			# Hit-solidity tumble (kill-zone spec §3.2): a solid launch barely spins (angular_kick~0,
			# fall back to the base tumble); a graze spins fast (angular_kick up to smash_spin_max).
			# Decays across the hitstun window so it reads as a settling clip, not a permanent whirl.
			if absf(_spin_vel) > 0.01:
				_body.rotation += _spin_vel * delta
				_spin_vel = move_toward(_spin_vel, 0.0, Tuning.smash_spin_max * delta / maxf(Tuning.hitstun_max, 0.01))
			else:
				_body.rotation += TUMBLE_SPEED * delta
		else:
			# orient feet toward local gravity (P8); plain down = upright
			_body.rotation = lerp_angle(_body.rotation, _down_angle - PI * 0.5, 0.25)
		# facing flips with aim (or, drifting, with velocity). Native art faces RIGHT.
		if aiming and absf(aim_dir.x) > 0.15:
			_facing = 1 if aim_dir.x > 0.0 else -1
		elif absf(velocity.x) > 60.0:
			_facing = 1 if velocity.x > 0.0 else -1
		if _skin_flip:
			_skin_flip.scale.x = float(_facing)
		# squash on bounce / stretch while rising (code-driven, FEEL §5.3 + art brief)
		var sx := 1.0
		var sy := 1.0
		# subtle grounded breathe while idle (kept under the bounce-squash multiply below)
		if not boosting and not stunned and not _sb_aiming:
			sy *= 1.0 + 0.02 * sin(_anim_t * 3.0)
		if _squash_timer > 0.0:
			_squash_timer = maxf(0.0, _squash_timer - delta)
			var t := _squash_timer / SQUASH_SWAP_TIME
			# Mega Bounce telegraphy (spec 3.1): squash 1.4x the normal deltas
			var amp := 1.4 if bounce_mult > 1.0 else 1.0
			sx *= lerpf(1.0, 1.0 + 0.25 * amp, t)
			sy *= lerpf(1.0, 1.0 - 0.25 * amp, t)
		else:
			var rise := clampf(-velocity.y / 1100.0, 0.0, 1.0)   # fast ascent = slight stretch
			sx *= lerpf(1.0, 0.9, rise)
			sy *= lerpf(1.0, 1.12, rise)
		if _sb_aiming:
			# §3 anticipatory pre-coil: squash the body slightly (cosmetic scale ONLY — the aim
			# hover physics in _physics_process is untouched) so a charging Bouncer reads as a
			# coiled spring winding up, not a floater.
			var coil := 0.05 + 0.06 * clampf(_sb_aim_t / Tuning.super_aim_max, 0.0, 1.0)
			sx *= 1.0 + coil
			sy *= 1.0 - coil
		_body.scale = Vector2(sx, sy)
		# pose swap (art pass #2): squash (bounce window) > charge (super aim + launch read) > idle.
		if _sprite:
			if _charge_flight_t > 0.0:
				_charge_flight_t = maxf(0.0, _charge_flight_t - delta)
			var want: StringName = &"idle"
			if _squash_timer > 0.0 and _squash_tex != null:
				want = &"squash"
			elif (_sb_aiming or _charge_flight_t > 0.0) and _charge_tex != null:
				want = &"charge"
			if want != _pose:
				_pose = want
				match want:
					&"squash":
						_apply_squash_sprite()
					&"charge":
						_apply_charge_sprite()
					_:
						_apply_idle_sprite()
			# WK-232b "nope" shake: a decaying horizontal sway of the body sprite POSITION (never .offset, which texture swaps
			# rewrite; never global_position / physics). The damage overlay copies _sprite.position below. Skipped while stunned.
			var shake_x: float = 0.0   # WK-232b
			if _wk232b_shake_t > 0.0:   # WK-232b
				_wk232b_shake_t = maxf(0.0, _wk232b_shake_t - delta)   # WK-232b
				if not stunned:   # WK-232b: the tumble owns the body
					var st232: float = Tuning.wk232b_shake_s - _wk232b_shake_t   # WK-232b: s since the cue
					shake_x = Tuning.wk232b_shake_px * sin(TAU * Tuning.wk232b_shake_hz * st232) \
							* (1.0 - st232 / maxf(Tuning.wk232b_shake_s, 0.001))   # WK-232b
			_sprite.position = Vector2(shake_x, 0.0)   # WK-232b
			_wk244c_sync_rim()  # WK-244c: follows the pose swap (texture / offset); flip, squash, tumble and shake ride the parent
			_wk244c_sync_pack()  # WK-244c round 3: pack mask + band widths for the pose texture
			# hit flash (FEEL §5.2) > Star rainbow (spec 3.3) > Black Hole silhouette (spec 3.6) >
			# damage flush (docs/briefs/damage_pulse_visual.md: crimson overlay lerps body toward red).
			if _flash_timer > 0.0:
				_flash_timer = maxf(0.0, _flash_timer - delta)
				_sprite.self_modulate = Color(2.6, 2.6, 2.6)
				_dmg_overlay.visible = false            # white hit-flash wins
			elif rainbow:
				_sprite.self_modulate = Color.from_hsv(fmod(_anim_t * 6.0, 1.0), 0.62, 1.0)  # 6 cycles/s
				_dmg_overlay.visible = false            # Star = invulnerable, never show "vulnerable" red
			elif silhouette:
				_sprite.self_modulate = Color(0.2, 0.13, 0.28)
				_dmg_overlay.visible = false            # Black Hole silhouette wins
			elif damage_level >= 1:
				_sprite.self_modulate = Color.WHITE
				# mirror the body's draw params so the overlay is a pixel-exact silhouette copy
				_dmg_overlay.texture = _sprite.texture   # follows idle<->squash swap
				_dmg_overlay.offset = _sprite.offset
				_dmg_overlay.scale = _sprite.scale
				_dmg_overlay.position = _sprite.position
				var a: float
				if damage_level == 1:
					a = Tuning.dmg_lv1_alpha_mid + Tuning.dmg_lv1_alpha_amp * sin(_anim_t * TAU * Tuning.dmg_pulse_slow_hz)
				else:
					a = Tuning.dmg_lv2_alpha_mid + Tuning.dmg_lv2_alpha_amp * sin(_anim_t * TAU * Tuning.dmg_pulse_fast_hz)
				_dmg_overlay.modulate = Color(Tuning.dmg_tint.r, Tuning.dmg_tint.g, Tuning.dmg_tint.b, a)
				_dmg_overlay.visible = true
			else:
				_sprite.self_modulate = Color.WHITE
				_dmg_overlay.visible = false
	_update_contact_shadow()
	_update_streak()
	# telegraphy (lethality §1.4): the ring is a 2s FUSE (fills toward auto-fire, yellow -> red),
	# the arrow shows the aim at full size from frame 1 (power never scales), exhaust revs up.
	var fuse := clampf(_sb_aim_t / Tuning.super_aim_max, 0.0, 1.0) if _sb_aiming else 0.0
	# §3 charge halo defaults hidden; the aiming branch below lights it up.
	if _charge_glow:
		_charge_glow.visible = _sb_aiming and not stunned
	if _fire:
		var nozzle := -aim_dir * 44.0
		var thrust_dir := -aim_dir
		if _sb_aiming:
			# Engines revving up (§3): the flame becomes a BUILDING glow that grows and tints toward
			# danger-red as the fuse burns — reads as gathering energy, not just exhaust. Direction is
			# out the nozzle, opposite where you'll launch. (Ring + arrow share this yellow->red ramp.)
			_fire.emitting = true
			_smoke.emitting = true
			_fire.position = -_sb_aim_dir * 44.0
			_smoke.position = -_sb_aim_dir * 44.0
			_fire.direction = -_sb_aim_dir
			_smoke.direction = -_sb_aim_dir
			var rev := 0.7 + 1.1 * fuse
			_fire.initial_velocity_max = 340.0 * rev
			_fire.scale = Vector2(rev, rev)
			_fire.modulate = Color(1.0, 0.95, 0.35).lerp(Color(1.0, 0.32, 0.12), fuse)
			# v11 telegraph precedence (§2.3): while charging, the fuse tint reads over the STOCK ramp
			# (cyan if Unlimited Boost) — cosmetic flame flair never colors the charge telegraph.
			# Change-guarded write: with no flair equipped the ramp is already stock -> zero delta.
			var aim_ramp: Gradient = _fire_grad_cyan if fuel_locked else _fire_grad_normal
			if _fire.color_ramp != aim_ramp:
				_fire.color_ramp = aim_ramp
			_smoke.scale = Vector2(1.0 + fuse, 1.0 + fuse)
			if _charge_glow:
				# grows + brightens + pulses faster as fire nears (§3-P2 the imminent-blast beat)
				var pulse := 0.6 + 0.4 * sin(_anim_t * TAU * lerpf(3.0, 9.0, fuse))
				_charge_glow.scale = Vector2.ONE * lerpf(1.2, 2.2, fuse)
				var gcol := Color(1.0, 0.92, 0.28).lerp(Color(1.0, 0.16, 0.05), fuse)
				_charge_glow.modulate = Color(gcol.r, gcol.g, gcol.b, lerpf(0.4, 0.95, fuse) * pulse)
		else:
			_fire.emitting = boosting
			_smoke.emitting = boosting
			_fire.position = nozzle
			_smoke.position = nozzle
			_fire.direction = thrust_dir
			_smoke.direction = thrust_dir
			_fire.modulate = Color(1, 1, 1, 1)   # clear the charge tint
			# supercharged thrust = bigger, faster fire
			var boost_amt := 1.6 if _supercharge_timer > 0.0 else 1.0
			# Unlimited Boost (spec 3.2): flame turns cyan, doubles in size, longer afterburner —
			# the "get away from that person" read. Only touch lifetime/ramp on the TRANSITION:
			# setting CPUParticles2D.lifetime restarts emission, so a per-frame write kills the flame.
			if fuel_locked != _fire_cyan_now:
				_fire_cyan_now = fuel_locked
				_fire.lifetime = 0.55 if fuel_locked else 0.34
			# v11 §2.3: cosmetic flame flair applies ONLY here, in the neutral state — the Unlimited
			# Boost cyan telegraph keeps absolute precedence. Change-guarded (ramp writes are cheap but
			# pointless per-frame); with no flair this reproduces the old cyan/normal swap exactly.
			var want_ramp: Gradient = _fire_grad_cyan if fuel_locked else _neutral_fire_grad()
			if _fire.color_ramp != want_ramp:
				_fire.color_ramp = want_ramp
			if fuel_locked:
				boost_amt *= 2.0
			# §1 magnitude read: the flame's length/size scales with the live THRUST FRACTION toward
			# the terminal boost speed — a fresh boost already reads clearly (P1), a hard/supercharged
			# one is visibly bigger & longer (P3); coasting emits nothing at all (P4, honest tell).
			var thrust_frac := clampf(velocity.dot(aim_dir) / Tuning.normal_boost_max_speed, 0.0, 1.0)
			var flame := boost_amt * (0.8 + 0.6 * thrust_frac)
			_fire.initial_velocity_max = 470.0 * flame
			_fire.scale = Vector2(flame, flame)
			_smoke.scale = Vector2.ONE * (0.8 + 0.35 * thrust_frac)
			if _wk48_on and boosting:   # WK-48: sputtering thrust = a weak, dull flame that cuts out at every cough
				var ph48: float = 1.0 - clampf(_wk48_t / maxf(_wk48_cycle, 0.001), 0.0, 1.0)   # WK-48: 0 at the cough
				_fire.emitting = ph48 >= 1.0 - Tuning.wk48_flame_on_frac   # WK-48: gap first, then the flame catches again
				_fire.scale *= Tuning.wk48_flame_scale   # WK-48
				_fire.modulate = Tuning.wk48_flame_tint   # WK-48
			if _wk175c_flare_t > 0.0:   # WK-175c: paying-wall flare (bigger + over-bright flame, decaying)
				var k175c: float = clampf(_wk175c_flare_t / maxf(Tuning.wk175c_flare_s, 0.001), 0.0, 1.0)   # WK-175c
				var fs175c: float = 1.0 + (Tuning.wk175c_flare_scale - 1.0) * _wk175c_zoom_k()   # WK-175e: zoom-aware
				_fire.scale *= lerpf(1.0, fs175c, k175c)   # WK-175c
				_fire.modulate = Color(1, 1, 1, 1).lerp(Tuning.wk175c_flare_tint, k175c)   # WK-175c
		_wk239_sync_core()   # WK-239: the hot core follows the flame's state
	_wk175c_flare_t = maxf(0.0, _wk175c_flare_t - delta)   # WK-175c
	if _wk48_puff:   # WK-48: the cough puff window (shows with the flame off too: the dry-tank cough)
		_wk48_puff.emitting = _wk48_puff_t > 0.0 and _wk48_on and not stunned   # WK-48
		if _wk48_puff.emitting:   # WK-48
			_wk48_puff.position = -aim_dir * 44.0   # WK-48: the flame's nozzle
			_wk48_puff.direction = -aim_dir   # WK-48
			_wk48_puff.scale = Vector2.ONE * _wk175c_zoom_k()   # WK-48: the WK-175e zoom factor (1 at brawl zoom, smaller in tight shots)
		if _wk240_puff_pale:   # WK-240: the pale half mirrors the soot half
			_wk240_puff_pale.emitting = _wk48_puff.emitting   # WK-240
			_wk240_puff_pale.position = _wk48_puff.position   # WK-240
			_wk240_puff_pale.direction = _wk48_puff.direction   # WK-240
			_wk240_puff_pale.scale = _wk48_puff.scale   # WK-240
		_wk48_puff_t = maxf(0.0, _wk48_puff_t - delta)   # WK-48
	if _wk175c_glow:   # WK-175c: the flare's nozzle glow (shows even when coasting, flame off)
		var kg: float = clampf(_wk175c_flare_t / maxf(Tuning.wk175c_flare_s, 0.001), 0.0, 1.0)   # WK-175c
		_wk175c_glow.visible = kg > 0.0 and not stunned   # WK-175c
		if _wk175c_glow.visible:   # WK-175c
			_wk175c_glow.position = -aim_dir * 44.0   # WK-175c: the flame's nozzle
			_wk175c_glow.scale = Vector2.ONE * Tuning.wk175c_glow_scale * _wk175c_zoom_k() * lerpf(0.6, 1.0, kg)   # WK-175c. WK-175e: zoom-aware
			var gc: Color = Tuning.wk175c_glow_color   # WK-175c
			_wk175c_glow.modulate = Color(gc.r, gc.g, gc.b, gc.a * kg)   # WK-175c
	if _arrow:
		# WK-20e (spec wk20d §4.2): a held super press the truce dropped shows the super-aim arrow LOCKED (greyed, same  # WK-20e
		# size and reach as a live aim); LivingCues adds the padlock badge beside the head.  # WK-20e
		var lock_arrow: bool = Tuning.super_lock_cue and _sb_was_held and not _sb_aiming and super_arm_locked()   # WK-20e
		var show_arrow := (aiming or _sb_aiming or lock_arrow) and not stunned   # WK-20e: + lock_arrow
		_arrow.visible = show_arrow
		if show_arrow:
			if lock_arrow:   # WK-20e
				_arrow.color = Tuning.super_lock_arrow_color   # WK-20e
				_arrow.scale = Vector2.ONE * 1.9   # WK-20e: the super-aim arrow's own size + reach (it clears the P# pip)
				_arrow.position = aim_dir * 165.0   # WK-20e
				_arrow.rotation = aim_dir.angle()   # WK-20e
			elif _sb_aiming:   # WK-20e: was `if`
				# full size from frame 1 — the arrow shows WHERE, the ring shows WHEN (§1.4)
				_arrow.color = Color(1.0, 0.9, 0.3).lerp(Color(1.0, 0.2, 0.1), fuse)
				_arrow.scale = Vector2.ONE * 1.9
				_arrow.position = _sb_aim_dir * 165.0
				_arrow.rotation = _sb_aim_dir.angle()
			else:
				_arrow.color = Color(1, 1, 1, 0.85)
				_arrow.scale = Vector2.ONE
				_arrow.position = aim_dir * 70.0
				_arrow.rotation = aim_dir.angle()
	if _charge_ring:
		if _sb_aiming:
			# the ring fills over super_aim_max: ring appearing = a blast within 2s (§1.4).
			# Readability (QA fix): constant SCREEN-space line width (world width = screen px /
			# camera zoom), a dark backing ring for contrast, and a minimum visible arc from
			# frame 1 — at gameplay zoom (0.4-0.9) the old 7px line was ~3px on screen.
			var cam := get_viewport().get_camera_2d()
			var inv_zoom: float = (1.0 / cam.zoom.x) if (cam != null and cam.zoom.x > 0.001) else 1.0
			_charge_ring.visible = true
			_charge_ring.width = Tuning.super_ring_screen_width * inv_zoom
			var ang := maxf(fuse, Tuning.super_ring_min_arc) * TAU
			var pts := PackedVector2Array()
			for i in range(29):
				var aa := -PI * 0.5 + ang * (float(i) / 28.0)
				pts.append(Vector2(cos(aa), sin(aa)) * (_radius + 16.0))
			_charge_ring.points = pts
			_charge_ring.default_color = Color(1.0, 0.95, 0.25).lerp(Color(1.0, 0.16, 0.05), fuse)
			if _ring_bg:
				_ring_bg.visible = true
				_ring_bg.width = (Tuning.super_ring_screen_width + Tuning.super_ring_outline_extra) * inv_zoom
				_ring_bg.points = pts
		else:
			_charge_ring.visible = false
			if _ring_bg:
				_ring_bg.visible = false
	_update_touch_ring(stunned)

## WK-24 last-touch ring (audit D-02 part 2): while a victim holds a live credit record (credit_holder)
## AND is in hitstun OR off-stage, draw a thin closed ring in the CREDITED attacker's colour — "whose kill
## this will be", no text. Screen-px width (divided by camera zoom) so it reads at every gameplay zoom.
## Off-stage comes from the runner (PartyMatch.is_off_stage); no runner = hitstun only.
func _update_touch_ring(stunned: bool) -> void:
	if _touch_ring == null:
		return
	var holder = credit_holder() if (show_last_touch and not _dead and not frozen) else null
	var show := false
	if holder != null:
		show = stunned or _runner_says_off_stage()
	if not show:
		_hide_touch_ring()
		return
	var r: float = _radius + Tuning.touch_ring_gap
	if not is_equal_approx(r, _touch_ring_r):
		_touch_ring_r = r
		var pts := PackedVector2Array()
		for i in range(32):
			var a := TAU * float(i) / 32.0
			pts.append(Vector2(cos(a), sin(a)) * r)
		_touch_ring.points = pts
		_touch_ring_bg.points = pts
	var cam := get_viewport().get_camera_2d()
	var inv_zoom: float = (1.0 / cam.zoom.x) if (cam != null and cam.zoom.x > 0.001) else 1.0
	var col: Color = holder.identity_color()
	_touch_ring.default_color = Color(col.r, col.g, col.b, Tuning.touch_ring_alpha)
	_touch_ring.width = Tuning.touch_ring_screen_width * inv_zoom
	_touch_ring_bg.width = (Tuning.touch_ring_screen_width + Tuning.touch_ring_outline_extra) * inv_zoom
	_touch_ring.visible = true
	_touch_ring_bg.visible = true

func _hide_touch_ring() -> void:
	if _touch_ring != null:
		_touch_ring.visible = false
	if _touch_ring_bg != null:
		_touch_ring_bg.visible = false

func _runner_says_off_stage() -> bool:
	if identity_resolver != null and is_instance_valid(identity_resolver) \
			and identity_resolver.has_method("is_off_stage"):
		var off: bool = identity_resolver.is_off_stage(self)
		return off
	return false

## WK-24: the colour source for my knockback streak — the credited attacker (chain hits = launcher),
## else the physical stunner, else null (stock / flair streak).
func _streak_attacker():
	var src = credit_holder()
	if src == null and _stunned_by != null and is_instance_valid(_stunned_by) and _stunned_by is Player:
		src = _stunned_by
	return src

## WK-24: tint the streak with the attacker's colour. HSV value floored at streak_tint_value_floor (the
## flair luminance rule — a tinted streak must still read as a hot "launch"), head stop lerped toward
## white so the ribbon stays brightest at the body. Alpha stops mirror stock (0 tail / mid / 0.95 head).
## Wins over a cosmetic streak flair: attribution (Pillar 5 readability) beats cosmetics.
func _apply_streak_tint(col: Color) -> void:
	if _streak_tint_grad == null or not col.is_equal_approx(_streak_tint_col):
		_streak_tint_col = col
		var c := Color.from_hsv(col.h, col.s, maxf(col.v, Tuning.streak_tint_value_floor))
		var head: Color = c.lerp(Color.WHITE, Tuning.streak_tint_head_white)
		var g := Gradient.new()
		g.set_color(0, Color(c.r, c.g, c.b, 0.0))
		g.set_color(1, Color(head.r, head.g, head.b, 0.95))
		g.add_point(0.55, Color(c.r, c.g, c.b, Tuning.streak_tint_mid_alpha))
		_streak_tint_grad = g
	if _streak.gradient != _streak_tint_grad:
		_streak.gradient = _streak_tint_grad

## §2 KNOCKBACK jetstream (v1_vfx_telegraphy.md): a thick white cartoon speed-streak that follows a
## LAUNCHED body from the impact point along its flight path. Gated on hitstun + high speed, so a
## SHOVE (no hitstun) leaves nothing (P2) and the streak tracks the body every frame (P3). Width and
## opacity scale with the LIVE speed fraction toward max_speed, so a near-cap super-smash reads as a
## cannon shot and it feathers away as the body slows. World-space (top_level) ribbon of recent
## positions. Reads Tuning.max_speed ONLY to scale itself — never writes any sim value (the FENCE).
func _update_streak() -> void:
	if _streak == null:
		return
	var speed := velocity.length()
	var active: bool = _stun_timer > 0.0 and speed > STREAK_MIN_SPEED and not _dead and not frozen
	if active:
		var gp := global_position
		if _streak_pts.is_empty() or _streak_pts[_streak_pts.size() - 1].distance_to(gp) > STREAK_SEG:
			_streak_pts.append(gp)
			while _streak_pts.size() > STREAK_MAX_POINTS:
				_streak_pts.remove_at(0)
		var frac: float = clampf(speed / Tuning.max_speed, 0.0, 1.0)
		# WK-24: an attributed launch wears the attacker's colour (D-06); otherwise stock / flair below.
		var tint_src = _streak_attacker()
		if tint_src != null:
			_apply_streak_tint(tint_src.identity_color())
		elif _streak_base_grad != null and _streak.gradient != _streak_base_grad:
			_streak.gradient = _streak_base_grad
		# v11 RAINBOW JETSTREAM (§3 marquee): hue-cycle the gradient COLORS only — same points/alphas/
		# width/trigger as stock. Luminance floor (§2.3): sat 0.6 / value 1.0 at every stop, so the
		# launch telegraph stays hot-bright at the ribbon head.
		if tint_src == null and _flair_rainbow and _streak.gradient != null and _streak.gradient.get_point_count() >= 3:
			var g := _streak.gradient
			var h := _anim_t * _flair_cycle_hz
			g.set_color(0, Color(Color.from_hsv(fmod(h + 0.30, 1.0), 0.6, 1.0), 0.0))
			g.set_color(1, Color(Color.from_hsv(fmod(h + 0.15, 1.0), 0.6, 1.0), Tuning.streak_mid_alpha))   # WK-235: same alphas as stock
			g.set_color(2, Color(Color.from_hsv(fmod(h, 1.0), 0.6, 1.0), Tuning.streak_head_alpha))
		_streak.points = _streak_pts
		_streak.width = lerpf(10.0, 48.0, frac)
		_streak.modulate.a = 1.0
		_streak.visible = _streak_pts.size() >= 2
	else:
		# drain the tail so a stopped/landed body's streak retracts instead of snapping off
		if not _streak_pts.is_empty():
			_streak_pts.remove_at(0)
			_streak.points = _streak_pts
			_streak.modulate.a = maxf(0.0, _streak.modulate.a - 0.15)
			_streak.visible = _streak_pts.size() >= 2 and _streak.modulate.a > 0.02
		else:
			_streak.visible = false

## Soft ellipse contact shadow on the surface below (art brief §3): anchors the toy to the set and
## helps players judge landings. Fades 30%->0% across the last SHADOW_MAX_HEIGHT px of height.
func _update_contact_shadow() -> void:
	if _shadow == null:
		return
	var space := get_world_2d().direct_space_state
	var from := global_position
	var to := from + Vector2(0.0, SHADOW_MAX_HEIGHT + _radius + 4.0)
	var q := PhysicsRayQueryParameters2D.create(from, to, MASK_SURFACES)
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		_shadow.visible = false
		return
	var height: float = maxf(0.0, (hit["position"].y - from.y) - _radius)
	var k := clampf(1.0 - height / SHADOW_MAX_HEIGHT, 0.0, 1.0)
	if k <= 0.02 or _dead:
		_shadow.visible = false
		return
	_shadow.visible = true
	_shadow.global_position = hit["position"] + Vector2(0.0, 3.0)
	_shadow.rotation = 0.0
	_shadow.scale = Vector2.ONE * lerpf(0.55, 1.0, k)
	_shadow.color.a = 0.30 * k

# ------------------------------------------------------------------ WK-244c team rim
## WK-244c (spec wk244 §3.1): build the TEAM RIM node when this goat is on a sports team with the rim switched on. A Sprite2D child
## of the body sprite drawn BEHIND it (show_behind_parent), so it inherits the flip, squash, tumble, shake and the whole-creature
## blink alpha (the sports blink floor keeps it >= wk196_sports_blink_floor), but never the body's self_modulate (hit flash,
## Star, Black Hole), so the team never vanishes. The shader paints only outside the silhouette.  # WK-244c
func _wk244c_make_rim() -> void:  # WK-244c
	if wk244c_team < 0 or _sprite == null or not Tuning.wk244c_rim_on():  # WK-244c
		return  # WK-244c
	_wk244c_rim = Sprite2D.new()  # WK-244c
	_wk244c_rim.name = "TeamRim"  # WK-244c
	_wk244c_rim.show_behind_parent = true  # WK-244c
	_wk244c_rim.region_enabled = true  # WK-244c: the grown quad (texture uv runs past 0..1; the shader reads that as empty)
	var mat := ShaderMaterial.new()  # WK-244c
	mat.shader = load("res://assets/shaders/team_rim.gdshader")  # WK-244c
	mat.set_shader_parameter("team_color", wk244c_team_color)  # WK-244c
	mat.set_shader_parameter("keyline_color", Tuning.wk244_rim_keyline_color)  # WK-244c
	mat.set_shader_parameter("rim_px", Tuning.wk244_rim_px)  # WK-244c
	mat.set_shader_parameter("keyline_px", Tuning.wk244_rim_keyline_px)  # WK-244c
	mat.set_shader_parameter("home_px", Tuning.wk244_rim_home_px)  # WK-244c
	mat.set_shader_parameter("home_spread_deg", Tuning.wk244_rim_home_spread_deg)  # WK-244c
	mat.set_shader_parameter("home_sign", -1.0 if wk244c_team == 0 else 1.0)  # WK-244c: RED home = left, BLUE = right
	mat.set_shader_parameter("alpha_cut", Tuning.wk244_rim_alpha_cut)  # WK-244c
	mat.set_shader_parameter("dirs", Tuning.wk244_rim_dirs)  # WK-244c
	mat.set_shader_parameter("march_px", Tuning.wk244_rim_march_px)  # WK-244c (C5 cost)
	mat.set_shader_parameter("reveal", 1.0)  # WK-244c
	var fpath := "res://assets/characters/masks/bouncer_%s_charge_flame.png" % PlayerIdentity.art_skin(skin)  # WK-244c F1
	if _charge_tex != null and ResourceLoader.exists(fpath):  # WK-244c F1: preloaded here, never inside a swap
		_wk244c_flame = load(fpath)  # WK-244c F1
	_wk244c_rim.material = mat  # WK-244c
	_sprite.add_child(_wk244c_rim)  # WK-244c
	_wk244c_sync_rim()  # WK-244c

## WK-244c: mirror the body sprite's texture / offset and grow the quad so the ring never clips at the trimmed PNG edge (horn tips,
## jetpack): the margin is the ring's widest canvas extent divided by the live canvas px per texture px (camera zoom x squash).  # WK-244c
func _wk244c_sync_rim() -> void:  # WK-244c
	if _wk244c_rim == null or _sprite == null or _sprite.texture == null:  # WK-244c
		return  # WK-244c
	var tex: Texture2D = _sprite.texture  # WK-244c
	if _wk244c_rim.texture != tex:  # WK-244c
		_wk244c_rim.texture = tex  # WK-244c
		var fmat := _wk244c_rim.material as ShaderMaterial  # WK-244c F1 (AD kit-3 grade): the charge flame is not silhouette
		if fmat != null:  # WK-244c F1: bound on the charge swap only, cleared on idle / squash
			var fl: bool = _wk244c_flame != null and tex == _charge_tex  # WK-244c F1
			fmat.set_shader_parameter("flame_mask", _wk244c_flame if fl else null)  # WK-244c F1
			fmat.set_shader_parameter("use_flame", fl)  # WK-244c F1
	var sz: Vector2 = tex.get_size()  # WK-244c
	var sc: Vector2 = _sprite.get_global_transform_with_canvas().get_scale()  # WK-244c
	var k: float = maxf(minf(absf(sc.x), absf(sc.y)), 0.001)  # WK-244c: canvas px per texture px
	var ext: float = Tuning.wk244_rim_px + maxf(Tuning.wk244_rim_home_px, Tuning.wk244_rim_px) + Tuning.wk244_rim_keyline_px + 3.0  # WK-244c
	var m: float = ceilf(ext / k)  # WK-244c
	var r := Rect2(-m, -m, sz.x + 2.0 * m, sz.y + 2.0 * m)  # WK-244c
	if _wk244c_rim.region_rect != r:  # WK-244c
		_wk244c_rim.region_rect = r  # WK-244c
	if _wk244c_rim.offset != _sprite.offset:  # WK-244c
		_wk244c_rim.offset = _sprite.offset  # WK-244c
		var mat := _wk244c_rim.material as ShaderMaterial  # WK-244c
		if mat != null:  # WK-244c
			mat.set_shader_parameter("center_uv", (sz * 0.5 - _sprite.offset) / sz)  # WK-244c: the collider centre in texture uv

## WK-244c: the "suit-up" stroke during the kickoff pop-in: the rim draws on around the silhouette from the home side, both ways
## at once, over Tuning.wk244_suitup_s (inside sports_intro_pop_window: adds 0 s to goal -> GO).  # WK-244c
func _wk244c_suit_up() -> void:  # WK-244c
	if _wk244c_rim == null:  # WK-244c
		return  # WK-244c
	var mat := _wk244c_rim.material as ShaderMaterial  # WK-244c
	if mat == null:  # WK-244c
		return  # WK-244c
	if _wk244c_tw != null and _wk244c_tw.is_valid():  # WK-244c
		_wk244c_tw.kill()  # WK-244c
	mat.set_shader_parameter("reveal", 0.0)  # WK-244c
	_wk244c_tw = create_tween()  # WK-244c
	_wk244c_tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("reveal", v), 0.0, 1.0, maxf(Tuning.wk244_suitup_s, 0.01)) 		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)  # WK-244c

## WK-244c round 3 (art brief wk244c_team_jetpack §4.3): paint the team jetpack. One ShaderMaterial on the body sprite AND the damage  # WK-244c
## overlay (so the crimson flush tints the painted pack, not the old orange one). Only for a goat with a sports team and kit 2 / 3:  # WK-244c
## no material on any goat outside sports or with kit 0 / 1. Masks are preloaded per pose here, never inside a swap.  # WK-244c
func _wk244c_make_pack() -> void:  # WK-244c
	if wk244c_team < 0 or _sprite == null or not Tuning.wk244c_pack_on():  # WK-244c
		return  # WK-244c
	if _wk244c_pack_median.is_empty():  # WK-244c
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/masks/pack_median.json"))  # WK-244c
		if js is Dictionary:  # WK-244c
			_wk244c_pack_median = js  # WK-244c
	var art := PlayerIdentity.art_skin(skin)  # WK-244c
	for pose in [["idle", _idle_tex], ["squash", _squash_tex], ["charge", _charge_tex]]:  # WK-244c
		var tex: Texture2D = pose[1]  # WK-244c
		var path := "res://assets/characters/masks/bouncer_%s_%s_pack.png" % [art, str(pose[0])]  # WK-244c
		if tex == null or not ResourceLoader.exists(path):  # WK-244c
			continue  # WK-244c
		var med: float = float(_wk244c_pack_median.get("%s_%s" % [art, str(pose[0])], 0.5))  # WK-244c
		_wk244c_pack_masks[tex] = [load(path), path, med]  # WK-244c
	if _wk244c_pack_masks.is_empty():  # WK-244c
		return  # WK-244c
	var red: bool = wk244c_team == 0  # WK-244c
	_wk244c_pack = ShaderMaterial.new()  # WK-244c
	_wk244c_pack.shader = load("res://assets/shaders/team_pack.gdshader")  # WK-244c
	_wk244c_pack.set_shader_parameter("kind", Tuning.wk244_pack_red_kind if red else Tuning.wk244_pack_blue_kind)  # WK-244c
	_wk244c_pack.set_shader_parameter("paint_a", Tuning.wk244_pack_red_a if red else Tuning.wk244_pack_blue_a)  # WK-244c
	_wk244c_pack.set_shader_parameter("paint_b", Tuning.wk244_pack_red_b if red else Tuning.wk244_pack_blue_b)  # WK-244c
	_wk244c_pack.set_shader_parameter("angle_deg", Tuning.wk244_pack_angle_deg)  # WK-244c
	_wk244c_pack.set_shader_parameter("shade_gain", Tuning.wk244_pack_shade_gain)  # WK-244c
	_wk244c_pack.set_shader_parameter("line_v", Tuning.wk244_pack_line_v)  # WK-244c
	_wk244c_pack.set_shader_parameter("gloss_mix", Tuning.wk244_pack_gloss_mix)  # WK-244c
	_sprite.material = _wk244c_pack  # WK-244c
	if _dmg_overlay != null:  # WK-244c: a copy (same paint / mask / bands, kept in step by _wk244c_sync_pack) in damage-overlay mode
		_wk244c_pack_ovl = _wk244c_pack.duplicate() as ShaderMaterial  # WK-244c
		_wk244c_pack_ovl.set_shader_parameter("damage_overlay", true)  # WK-244c
		_wk244c_pack_ovl.set_shader_parameter("dmg_pack_mix", Tuning.wk244c_pack_dmg_mix if red else Tuning.wk244c_pack_dmg_mix_blue)  # WK-244c (F3: BLUE pulls less)
		_dmg_overlay.material = _wk244c_pack_ovl  # WK-244c
	_wk244c_sync_pack()  # WK-244c

## WK-244c: point the pack uniforms at the current pose texture: its mask, its pack median luma and the band widths in TEXTURE px  # WK-244c
## (D_tex = ball_frac x texture width: every pose is drawn at the idle world width, so the stripes keep one world size).  # WK-244c
func _wk244c_sync_pack() -> void:  # WK-244c
	if _wk244c_pack == null or _sprite == null or _sprite.texture == _wk244c_pack_tex:  # WK-244c
		return  # WK-244c
	var tex: Texture2D = _sprite.texture  # WK-244c
	_wk244c_pack_tex = tex  # WK-244c
	var e: Array = _wk244c_pack_masks.get(tex, [])  # WK-244c
	var mats: Array[ShaderMaterial] = [_wk244c_pack]  # WK-244c: the body material and its damage-overlay copy stay in step
	if _wk244c_pack_ovl != null:  # WK-244c
		mats.append(_wk244c_pack_ovl)  # WK-244c
	if e.is_empty():  # WK-244c: no mask for this pose -> paint nothing
		for mat in mats:  # WK-244c
			mat.set_shader_parameter("pack_mask", null)  # WK-244c
		return  # WK-244c
	var d_tex: float = float(_wk241h_frame["ball_frac"]) * float(tex.get_width())  # WK-244c
	for mat in mats:  # WK-244c
		mat.set_shader_parameter("pack_mask", e[0])  # WK-244c
		mat.set_shader_parameter("pack_median_l", float(e[2]))  # WK-244c
		mat.set_shader_parameter("band_a_px", Tuning.wk244_pack_band_a_d * d_tex)  # WK-244c
		mat.set_shader_parameter("band_b_px", Tuning.wk244_pack_band_b_d * d_tex)  # WK-244c

## QA (eval, WK-244c round 3): this goat's team-jetpack state ({} = no pack).  # WK-244c
func wk244c_pack_state() -> Dictionary:  # WK-244c
	if _wk244c_pack == null:  # WK-244c
		return {}  # WK-244c
	var e: Array = _wk244c_pack_masks.get(_sprite.texture, [])  # WK-244c
	return {"team": wk244c_team, "kind": _wk244c_pack.get_shader_parameter("kind"), "pose": str(_pose),  # WK-244c
		"mask": str(e[1]) if not e.is_empty() else "", "band_a_px": _wk244c_pack.get_shader_parameter("band_a_px"),  # WK-244c
		"band_b_px": _wk244c_pack.get_shader_parameter("band_b_px"),  # WK-244c
		"on_overlay": _dmg_overlay != null and _wk244c_pack_ovl != null and _dmg_overlay.material == _wk244c_pack_ovl}  # WK-244c

## QA (eval, WK-244c): this goat's rim state ({} = no rim).  # WK-244c
func wk244c_rim_state() -> Dictionary:  # WK-244c
	if _wk244c_rim == null:  # WK-244c
		return {}  # WK-244c
	var mat := _wk244c_rim.material as ShaderMaterial  # WK-244c
	return {"team": wk244c_team, "visible": _wk244c_rim.is_visible_in_tree(), "region": _wk244c_rim.region_rect,  # WK-244c
		"reveal": mat.get_shader_parameter("reveal") if mat != null else -1.0,  # WK-244c
		"flame": mat.get_shader_parameter("use_flame") if mat != null else false}  # WK-244c F1
