# WK-205c: Dropshot invade v2. Why the CPU chaser doesn't follow through (B2), why it buzzes the ceiling (G1), the fix, and the re-run pre-registration (2026-11-22)

**Owner:** game-designer (diagnosis, fix, prereg) · **Builds:** gameplay-programmer · **Verifies:** qa-playtester (pilot, then headless A/B)
**Backlog:** WK-205c [P3][S]. **Parent:** WK-205b NOT SHIPPED (8b03a1a, DECISIONS 2026-11-22 "WK-205b DROPSHOT INVADE RULED").
**Inputs read:** VISION pillars, GAME_ESSENCE (fantasy-fit check), GAME_DESIGN §8.1 (bots follow human rules), FEEL_REFERENCE §3
(fuel, boost 650 px/s), `docs/specs/wk205_dropshot_halves_2026-11-20.md` §5-§14.9, `tools/out/wk/WK-205b_data/` (`summary.json`,
`stats_output.txt`, all 78 `raw/*.json`, `harness/WK205Rec.gd`, `harness/HumanSim3.gd`, `harness/wk205b_stats.py`),
`src/modes/SportsMode.gd` (K5 `_wk108b_dropshot_target` / `_wk108b_net_brake` / `bot_strike_guard`, `_wk205_chaser_free`,
`_ball_chase_rank`, `combat_tick` probe, `bot_replan_interval`), `src/core/InputBot.gd` (`poll` recovery path l.358-373 vs normal path
l.398-438, `_danger_recover`, `_in_danger`, `_ceiling_guard`, `_bang_escape`, refuel dive), `src/entities/DropTile.gd`,
`levels/sports/dropshot_{beach,reef,dome}.json`, `Tuning.gd` (K5 block, `wk108b_fast_replan`, `wk205_chaser_crosses`),
`BotProfile.gd` (reaction times).

---

## 0. What this document is, and what it is not

- **No game was run.** Every number below comes from the WK-205b batch data or the code, and the arithmetic is shown.
- **I had no shell, so I could not commit this file.** The director commits it (see the end of this document).
- The WK-205b bars are **not restated**. B1-B5, G1 and G3 keep their exact frozen lines, pooling and definitions (spec §14.3 / §14.4 /
  §14.8). The pre-registration in §10 changes only the build, the seeds and n, and gives the reason for each change.

---

## 1. Verdict, up front

| Failure | Mechanism | Evidence strength | Smallest fix | Reachable on paper? |
|---|---|---|---|---|
| **G1** underside x1.55-1.66 | K5's "fly home up and over" stick, `(side, -0.6)`, overrides a **danger recovery** for a goat that is across the net and is no longer rank 0. The recovery path has no `_ceiling_guard`, and the override also replaces `_bang_escape`, so the goat climbs at 31° into the 210 px ceiling bumper, again and again | **Strong.** 262 ON undersides carry that exact stick vector, against 29 in OFF and 1 in REF. 96 % of them are in the recovery path, and the recovery's own wanted aim (`caim`) points DOWN. These events alone account for 77-90 % of ON's excess. Without them, ON/OFF = **x1.02 / 1.02 / 1.07** | **R1** recovery keeps authority across the net + **R2** fly home to a gate above the net top, not at the sky | **Yes**, with margin |
| **B2** CPU follow 44-56 % vs HumanSim ~73 % | (a) **K5 residue on rank transients.** The CPU becomes rank 0 while parked at K5's deep back-court post (about 1 000 px of flight from the far side), with a decision tick of up to 0.38 s, and never gets across inside the window. This puts **14-20 % of the B2 denominator at 0 % follow** (REF: 4.6 %). (b) **Within points where it does engage, the CPU follows 55-67 %**, and the K5-free REF CPU does too (58-68 %). That shortfall is shared by every arm | (a) **Moderate-strong** for size, **weak** for what starts the transient. (b) **Undecided**: the data hold no per-frame path or role conditioned on "rank 0, ball across" | **T1** net-front supporter post + **T2** re-plan on a rank flip + **T3** rank hold while across | **No.** Every route to a paper best case leaves at least one court above 15 pts (§8). **STOP:** no A/B launch on this fix. Build it, run the pilot (§9), and let the attribution probe choose the (b) lever |

The build is cheap (one switch family, five behaviours, one QA probe) and ships nothing: `wk205_chaser_crosses` stays **false**. The
A/B in §10 is frozen now but **locked** until the §9 pilot gate is met.

---

## 2. Player fantasy and core verbs (unchanged from WK-205 §2)

*"The ball's on their side. I don't wait for it. I rocket over the net, get above it and hammer it through their floor."*
Verbs: **FLY** (over a 490 px net that a 270 px trampoline apex can't clear), **SUPER-SMASH** (rivals meet on both halves),
**RECOVER** (a hole in their floor is a free trip home, not a death). Two pathologies stop the CPUs selling this:
- **They don't commit.** A CPU teammate hangs back exactly when a person would go. It reads as passive.
- **They head-bang the ceiling.** A goat flying home climbs into the roof and buzzes along it for seconds (beach seed 2051 stage 6:
  BLUE seat 2 hits the ceiling 7 times in 3.4 s at x 339-1023). GAME_ESSENCE names this a FAIL even when every outcome passes.

Fantasy-fit after the fix: the chaser and the second goat both commit over the net top, and nobody climbs into the roof. The fix adds
no rule and no text. Pillar 2 check: the T1 post is a hover point 300 px from the net and costs fuel, so it is not a camp spot
(K5's rank-0 "ready" spot, shipped since WK-108b, works the same way).

---

## 3. G1 diagnosis: the underside rise is K5's fly-home stick inside a recovery

### 3.1 The route, from the code
1. Under ON, a goat crosses as its team's rank 0. It loses rank 0 while still across: the ball comes back, a teammate gets nearer, or
   the rank flickers. `_ball_chase_rank` is pure distance with **no hysteresis**.
2. Over the enemy floor it is often above a broken tile. `_over_void` ray-casts down for `MASK_SURFACES` (2 200 px), so a hole column is
   "void" at every height. `_in_danger` returns true, and InputBot takes the **recovery path** (`poll` l.359).
3. The recovery path calls `bot_strike_guard(recovering=true)`. Above `wk108b_net_recover_clear` (400 px off the bottom), K5 still has
   authority. For a non-free goat with `d < 0` (across), `_wk108b_net_brake` returns **`Vector2(side, -0.6).normalized()` =
   (±0.857, -0.514)**, "fly home up and over".
4. In the recovery path that vector **replaces the recovery aim and also the `_bang_escape` result** (l.361-366), and the path returns
   before `_ceiling_guard` (which only runs in the normal path, l.432). The goat climbs at 31° until the ceiling bumper (bottom
   y 210 on all three courts) bounces it down. It is still in danger and still across, so it does it again.
5. The OFF arm rarely has a non-free goat across. REF has no K5. So only ON's **mixed state** builds the loop, which matches the WK-205b
   report-only note (REF `bot` 0.76 / 0.87 / 2.54 per CPU-min).

### 3.2 The data (WK205Rec `under` rows; each row is a CPU contact with normal.y > 0.5 in COMBAT)
Check that the `under` rows are the G1 counter: REF `under` rows 7 / 23 / 7 (`bot`) and 4 / 8 / 4 (`hum`) against motion_health's
0.76x9 = 6.8, 2.54x9 = 22.9, 0.87x8 = 7.0, 1.32x3 = 4.0, 3.84x2 = 7.7, 2.48x2 = 5.0. They are the same events.

| | BEACH | REEF | DOME | All |
|---|---|---|---|---|
| Underside events, OFF (per CPU-min x CPU-min) | 2.21 x 71.11 = **157** | 2.15 x 81.79 = **176** | 2.73 x 60.15 = **164** | 497 |
| Underside events, ON | 3.67 x 67.00 = **246** | 3.33 x 74.49 = **248** | 4.43 x 54.63 = **242** | 736 |
| **Exact K5 fly-home stick `aim` (±0.9, -0.5)**, OFF | 11 | 6 | 12 | **29** |
| **Same, ON** (`bot` + `hum`) | 79 + 16 = **95** | 43 + 42 = **85** | 58 + 24 = **82** | **262** |
| Same, REF (6 runs) | 0 | 0 | 1 | **1** of 53 |
| ON events of that signature in the **recovery** path | 94 | 83 | 74 | **251 / 262 (96 %)** |
| ON excess over the OFF rate (ON − OFF rate x ON CPU-min) | 246 − 148 = 98 | 248 − 160 = 88 | 242 − 149 = 93 | |
| Share of the excess explained by the signature (signature − OFF signature rate x ON CPU-min) | 84.6 / 98 = **87 %** | 79.5 / 88 = **90 %** | 71.1 / 93 = **77 %** | |
| **ON without the signature events, per CPU-min, / OFF** | 151 / 67.0 = 2.25 → **x1.02** | 163 / 74.49 = 2.19 → **x1.02** | 160 / 54.63 = 2.93 → **x1.07** | |

Other details that point the same way:
- **`caim`** (the recovery's own cached aim) in those rows points down: (0.2, 1.0), (0.0, 1.0), (-0.1, 1.0). The goat wanted to drop
  onto a tile, and K5 sent it up.
- **Every** `hum` signature row is `(+0.9, -0.5)`, i.e. side +1. That is BLUE, the only team with a CPU in `hum`. Positions are on RED's
  half (REEF net x 1550: rows at x 484-1522).
- Roles are `cover` / `back` / `line_up`: decision-time roles of a goat that was the chaser and has just been demoted.
- On THE DOME, 3 rows have contact y 1240-1254 at the net x. That is the **underside of the raised moving net** (the 110 px slot): the
  same stick, flying home low.
- **Background check:** upward-diagonal stick values near the signature, e.g. (0.8, -0.6) or (1.0, -0.2), are **not**
  ON-specific: OFF 131 / 213 CPU-min = 0.62 per min, ON 105 / 196 = 0.54 per min.

**What the data cannot decide here:** whether removing the override creates replacement undersides somewhere else. The paper best
case (§8) assumes zero replacement. R2 is in the fix so that the normal-path fly-home cannot become the new source.

---

## 4. B2 diagnosis: what keeps the rank-0 CPU on its own half

### 4.1 What the B2 metric measures here
`r0_ball_enemy` counts frames where the seat is its team's nearest living goat to the ball (humans counted) **and** the ball is on
its enemy half. In `hum`, BLUE = HumanSim3 + CPU L2. HumanSim3's sports plan (`_plan_sports`) re-plans every 0.14-0.30 s, always
flies at a strike point 140 px behind the ball, and has **no side logic, no refuel dive and no danger recovery** (its recovery branch
is only reached outside sports). Whenever it is rank 0 it is already near the ball. The CPU is rank 0 with the ball across in only
16 % of its frames (12 442 / (11 CPU-min x 7 200) on BEACH). So **CPU rank-0 windows are mostly transients**, which the WK-205b smoke
already suspected (§14.7: stage 1, 65 frames).

### 4.2 The per-point probe data (round_stats `wk205_side`, CPU seat, `hum` ON, 6 seeds per court)
Each Dropshot point is one stage, so each row is one point.

| Bucket (share of the court's B2 denominator) | BEACH (den 12 442) | DOME (den 10 648) | REEF (den 13 882) | REF `hum` (K5 fully off, n = 1 per court, den 8 120) |
|---|---|---|---|---|
| **Z: points where the CPU never crossed at all** (`crosses` 0, `r0_ball_enemy` > 0): follow 0 % | 1 632 (**13.1 %**), windows 5-175 frames | 1 159 (**10.9 %**), up to 354 | 1 235 (**8.9 %**), up to 224 | 261 (3.2 %) |
| **X: crossed in the point, but never during a rank-0 window** (`r0_ball_enemy_in` 0) | 890 (**7.2 %**) | 329 (**3.1 %**) | 1 065 (**7.7 %**) | 112 (1.4 %) |
| **Z + X (0 % follow)** | **20.3 %** | **14.0 %** | **16.6 %** | **4.6 %** |
| Engaged follow (everything outside Z + X) | 5 491 / 9 920 = **55.4 %** | 5 541 / 9 160 = **60.5 %** | 7 723 / 11 582 = **66.7 %** | 67.6 / 61.7 / 57.9 % (BEACH / DOME / REEF) |
| Pooled CPU F (frozen B2 value) | 44.1 % | 52.0 % | 55.6 % | 65.3 / 61.4 / 51.3 % |
| Per-run CPU F (6 seeds), SD | 41.4 33.2 46.9 21.7 61.8 28.6, **SD 14.2** | 49.8 47.4 57.6 48.1 40.9 66.9, **SD 9.1** | 62.7 64.5 43.4 55.5 50.6 61.1, **SD 8.1** | — |

So there are **two separate deficits**:
- **(a) K5-specific: rank-0 windows the CPU never reaches.** It costs 14-20 % of the denominator, against 4.6 % in REF. Windows of 0.5-1.9 s
  (63-224 frames at 120 Hz) are consistent with the teammate's respawn gap (a dead HumanSim is not counted, so the CPU becomes rank 0
  by default) or with the teammate being knocked away. **The data cannot tell which.**
- **(b) Shared by every arm: within engaged points the CPU follows 55-67 %.** HumanSim follows ~73 %, and the K5-free REF CPU follows
  58-68 %. On BEACH, ON engaged (55 %) is well below REF engaged (68 %), which may be K5 rank-flicker. On DOME and REEF, ON ≈ REF. REF
  is n = 1 per court, so this split is weak.

### 4.3 The code mechanisms behind (a) (certain)
1. **Deep supporter post.** With the ball across, a rank ≥ 1 goat's K5 target is `own_goal.x + side·wk108b_back_court`,
   `bounds.bottom − wk108b_back_court_up`. On BEACH that is (2155, 1080) for BLUE, 755 px from the net line and 220 px below the net
   top (860). At FEEL §3.2's 650 px/s terminal boost, that is about 1.4-1.6 s of flight before the goat is across. That is longer than
   most Z windows.
2. **Asymmetric latency.** `wk108b_fast_replan` is **false** in shipping (K2 runs only in its own A/B arm). The objective target
   changes only on the reaction tick: L2 0.38 s, L3 0.28 s. Between ticks the bot flies `_cached_aim`. So a goat that gains rank 0 keeps
   flying to its last target (the deep post) for up to a tick. A goat that loses rank 0 while across is turned home **within one
   frame**, because the K5 net brake is a per-frame reflex. Rank flicker therefore biases a contested goat toward "go home".
3. **No rank hysteresis** (`_ball_chase_rank`): two teammates near the same ball swap rank every few frames.

### 4.4 Candidates for (b) that the data cannot rank
All three exist in every arm, and HumanSim3's sports plan has none of them:
- **Danger recovery over hole columns.** The recovery path takes 30-44 % of all CPU frames in Dropshot (e.g. `on.bot.beach.2051`
  24 558 of about 80 000 CPU frames; REF beach 28 253 of about 64 800). It flies to the nearest landing column, not the ball.
- **Refuel dives.** 15-21 % of the `hum` CPU's frames (`on.hum.reef.2051`: 2 672 / 12 849). The dive goes straight down at the current x,
  so a goat on its own half refuels at home while the ball is across.
- **Strike point on the own half.** `behind = ball − to_goal·150` lands on the CPU's own side for a ball within about 80 px of the net
  on the far side.

`roleshare` (CPU frames per role|path, per run) is **not conditioned on "rank 0 and ball across"**, so these cannot be attributed.
§5.6 adds the probe that can.

---

## 5. The fix (WK-205c build). All behind the existing switch family

All new behaviour acts **only when `Tuning.wk205_chaser_crosses` is true** and `_sport == "dropshot"`. With the switch false
(shipping, and the OFF arm), K5 is exactly as shipped. The sub-switches default to **true** so that one env flip (`GB_WK205=1`) is the
ON arm. A dev-only env `GB_WK205C=0` turns the c-parts off for debugging; it is not an A/B arm.
**Do not change `_ball_chase_rank`.** The frozen B2 probe uses it.

### 5.1 R1: recovery keeps authority across the net (G1)
In `bot_strike_guard`'s Dropshot branch: when `recovering` is true **and** the goat is across (`d < 0`), return `Vector2.ZERO`. The
recovery lands the goat on the nearest floor (legal under INVADE). The normal path brings it home afterwards with the ceiling guard
on. Below `wk108b_net_recover_clear`, recovery already had authority; the near-side brake while recovering is unchanged.
Switch: `wk205c_recover_authority: bool = true`.

### 5.2 R2: fly home to a gate, not at the sky (G1, normal path)
Replace the across-the-net stick `Vector2(side, -0.6)` with the direction to a **home gate** G = (`net_x + side·wk108b_net_margin`,
`bounds.bottom − wk205c_home_gate_up`). If the goat is already above G's height, use `(side, 0.15).normalized()` (level, slight descent).
The near-side brake `(side, -0.35)` is unchanged.
`wk205c_home_gate_up = 990.0` px. Rationale: bounds bottom is 1600 on all three courts, so G.y = 610. That is 140 px (88 px body +
52 px) above THE DOME's highest net top (860 − 110 = 750), and 400 px below the 210 ceiling, more than `bot_ceiling_margin` 120 plus the
0.35 s look-ahead of a ~650 px/s climb (≈ 230). A goat flying home never needs the ceiling, and it never passes under THE DOME's raised
net.

### 5.3 T1: net-front supporter post when the ball is across (B2 bucket a)
In `_wk108b_dropshot_target`, ball across, rank ≥ 1 branch: instead of the deep `back` post, target the front post
P = (`net_x + side·wk205c_front_post_back`, `clamp(ball.y, bounds.top + wk205c_post_top, bounds.bottom − wk205c_post_floor_up)`).
Role tag `front`.
- `wk205c_front_post_back = 300.0` px. At 650 px/s that is about 0.45 s to the net line, which fits inside the median Z window
  (~1.0 s, 89-196 frames). The old post (~755 px plus a 220 px climb) needs about 1.5 s. 300 also clears `wk108b_net_margin` (110)
  plus a 0.30 s `wk108b_net_brake_s` stopping run.
- `wk205c_post_top = 520.0` px. The ceiling bottom is 210, plus a 44 px body, `bot_ceiling_margin` 120 and about 0.35 s of drift
  (~146). The old K5 "ready" clamp (top + 260) sits 6 px from ceiling contact. Don't copy it.
- `wk205c_post_floor_up = 870.0` px → y ≤ 730, which is above every net top (THE DOME max 750), so a transient is a level hop, not a
  climb.

The supporter stays on its own half, so the home guard (B4) is kept. With the ball on the own half, nothing changes (K5 `cover`).

### 5.4 T2: re-plan on a free flip (B2 bucket a, latency)
When a CPU's `_wk205_chaser_free` result changes (false→true or true→false), its objective is re-planned within
`wk205c_flip_replan_s = 0.08` s. This is the same number as `wk108b_replan_s`, with the same reason: a 0.28-0.38 s tick lets a
~650 px/s goat fly 180-250 px the wrong way. Seam: `bot_replan_interval` (already polled through `_wk108b_replan`). Scope is Dropshot
and the switch only. K2 itself stays as shipped.

### 5.5 T3: hold freedom while contesting across (B2 flicker, and the G1 trigger)
`_wk205_chaser_free` also returns true when **all three** hold:
- the goat is on the enemy half;
- the ball is on the enemy half;
- `my_d ≤ (nearest living teammate's ball distance) + wk205c_free_hold_px`.

`wk205c_free_hold_px = 260.0`: an 88 px body plus a 168 px beach ball. Two goats contesting one ball sit inside that band, and that is
where the rank flickers. When the ball comes home, the hold ends at once, and the goat gets K5 with R1 / R2. Two goats of one team can
both be across while the ball is across. HumanSims do this already (OFF `hum` invasion points ~80 %).

### 5.6 The attribution probe (QA telemetry only, never read by a decision)
In `SportsMode.combat_tick`, for every frame that increments a CPU seat's `r0_ball_enemy` **without** `r0_ball_enemy_in` (a "miss"),
add these per-seat counters to `wk205_side.seats[]`:
- `miss_path{plan|recover|refuel|aim|hunt}`: the provider's `_wk161_path`;
- `miss_role{...}`: `wk108b_role[idx]`;
- `miss_free{0|1}`: `_wk205_chaser_free`;
- `miss_age{lt250|lt1000|ge1000}`: ms since this seat last became rank 0;
- `miss_mate_dead{0|1}`: is any teammate dead;
- `miss_tgt_home{0|1}`: is the bot's current objective target on its own half (read the cached objective; humans skip).

Also per seat: `free_flips` and `flip_lag_frames_sum` (frames from a free flip to the next objective re-plan). The stats script
prints these as report-only.

### 5.7 Tuning block (new constants)
| Constant | Value | Rationale |
|---|---|---|
| `wk205c_recover_authority` | true | R1 |
| `wk205c_home_gate_up` | 990.0 px | §5.2 |
| `wk205c_front_post_back` | 300.0 px | §5.3 |
| `wk205c_post_top` | 520.0 px | §5.3 |
| `wk205c_post_floor_up` | 870.0 px | §5.3 |
| `wk205c_flip_replan_s` | 0.08 s | §5.4 |
| `wk205c_free_hold_px` | 260.0 px | §5.5 |

---

## 6. Edge cases

- **1v1:** the lone CPU is always rank 0, so T1, T3 and R1 / R2 never apply. Behaviour is as in WK-205b.
- **Human + CPU team:** rank counts the human. When the human invades, the CPU holds the net-front post (T1). That is good couch team
  play: the human gets the floor, and the CPU covers a return at the net.
- **Hole under the gate route:** R1 owns recovery across, and a fall is a free respawn at home (DropTile header, owner ruling).
- **Stun / super / aim:** these paths already bypass K5. Unchanged.
- **THE DOME's moving net:** the gate and post heights are fixed below the highest net top. The player-only slot is still not a bot
  route.
- **Respawn while the ball is across:** the goat spawns home; if it is rank 0, T2 re-plans it at once.
- **Both BLUE goats across with the ball across (T3):** legal. When the ball comes back, the non-free one goes home via the gate. B4
  measures exactly this.
- **Pillar 2:** the T1 post is a jetpack hover (fuel drain, then a refuel bounce), the same as K5's rank-0 "ready" spot. Not a camp. If
  CD sees a goat holding the post for more than 5 s with fuel, file it with frames.

---

## 7. Rendered acceptance (QA drives these before any pilot; build `GB_WK205=1`, `tools/run_game.ps1` + `gbplay.py`)

| # | Setup (BEACH unless noted) | Pass |
|---|---|---|
| A1 (R1/R2) | `eval`: BLUE CPU (non-free) placed at (600, 900), ball held at (2000, 700) | within 2.5 s the goat is at x ≥ 1510; its min y over the flight is ≥ 400; 0 `under` contacts; LOOK: it goes over the net top, not along the ceiling |
| A2 (R1) | same, with tile x 512-734 broken under it | it recovers onto a RED tile or falls through (respawn); it never climbs at y < 400 while across |
| A3 (R2, THE DOME) | goat across at (600, 1100) with the net at max rise | goes home over the net top; 0 contacts at the net bottom (y 1240-1254) |
| A4 (T1) | 2v2 `bot`; ball served to RED's half | within 1.0 s of the ball crossing, BLUE's rank-1 goat is within 120 px of (1700, clamp(ball.y, 520, 730)) |
| A5 (T2) | `eval`: kill BLUE's chaser while the ball is across | the supporter's `flip_lag_frames` ≤ 10 and it is across within 1.2 s |
| A6 (T3) | two BLUE goats contesting a ball across, within 260 px of each other | 0 K5 guard frames (`wk108b_guard_n` flat) for either goat until the ball recrosses |
| A7 | one WK-93 recording per court, `hum`, 30 s | LOOKED at: CPU over the net top on transients, no ceiling buzz; `under` rows with across and non-free = 0 |

---

## 8. Paper check of every bar (before any run). B2 FAILS ON PAPER → STOP

**Definitions:**
- "Null arm" = ON with no true effect relative to OFF. For the effect bars (B1, B2, B5) the null must fail, and its fail-probability
  shows the bar discriminates.
- "Paper best" = the best case existing data support for the WK-205c build.
- SDs come from WK-205b's own numbers: §14.1 null resamples, and the per-run CPU F SDs in §4.2 (8.1-14.2 → pooled per-court SE ≈ 3.3-5.8
  at n = 6, 2.6-4.5 at n = 10). Arms are independent samples (the headless sim is not deterministic run to run).

| Bar (frozen line) | OFF (WK-205b, n = 6) | Null-arm P(fail) n = 6 / n = 10 | Paper best case (WK-205c) | P(fail) at paper best n = 6 / n = 10 |
|---|---|---|---|---|
| **B1** CPU S_seat `bot` 15-45 % each court | 0.5 / 0.6 / 1.2 % | ≈ 1.00 / 1.00 (discriminates) | 24-36 % (between ON 23-24 and REF 35-38) | ≈ 0 / ≈ 0 |
| **B2** gap ≤ 15 pts, CPU den ≥ 1 200, each court | CPU 6.1 / 8.2 / 1.6 vs Hum 75.9 / 72.0 / 73.9 | ≈ 1.00 (WK-205b ON level: gaps 28.7 / 17.1 / 21.1) | **(i) Z + X fully fixed at the engaged rate:** 55.4 / 60.5 / 66.7 → gaps **17.4** / 12.6 / 6.1 (BEACH fails). **(ii) K5-free = REF:** 65.3 / 61.4 / 51.3 → 7.5 / 11.7 / **21.5** (REEF fails). Pooled REF 4 895 / 8 120 = 60.3 % → gap 12.6 | **(i) or (ii): ≥ 0.9** (one court sits above the line). Cherry-picked best of (i) and (ii) per court 7.5 / 11.7 / 6.1: 0.32 / 0.25. **NOT REACHABLE ON PAPER** |
| **B3** 8-20 s and ON ≥ OFF − 4 s, per court + setup | `bot` 15.7 / 17.1 / 12.5; `hum` 14.2 / 13.3 / 12.8 | per cell 0.02-0.07 / 0.004-0.03; **any of 6 cells 0.11-0.35 / 0.03-0.16** | WK-205b ON effect: `bot` −2.6 / −1.1 / −2.8, `hum` −2.2 / +1.3 / −0.6 (pooled true ≈ −2.2 `bot`, −0.5 `hum`); REF did not shorten (`bot` 14.1 / 14.0 / 13.2) | at true −2.2 `bot`: 0.18-0.22 per `bot` cell; any cell **0.55-0.64 / 0.40-0.47**. DOME `bot` band (true ≈ 10.3 s): 0.07 / 0.03. **Largest non-B2 risk; independent of this fix** |
| **B4** H_empty `bot` ≤ 15 % | 0.1 / 0.1 / 0.2 % | ≈ 0 (a guard, not discriminating) | ON-like 2.6-4.2 %; worst REF-like 5.2 / 13.6 / 12.9 % (n = 1) | ON-like ≈ 0; REF-like 0.1-0.3 per court on REEF / DOME |
| **B5** ≥ 2/3 of `hum` ON matches AND ON > OFF | 1 / 18 | ≈ 1.00 | ≥ 14 / 18 (T1 / T2 only add crossings) | p = 0.78: P(≤ 11/18) ≈ **0.08** / P(≤ 19/30) ≈ **0.05** |
| **G1** stuck ON ≤ OFF x 1.25 | 10.28 / 10.26 / 11.56 | ≈ 0 / ≈ 0 | x0.88-0.94 (WK-205b) | ≈ 0 |
| **G1** underside ON ≤ OFF x 1.25 | 2.21 / 2.15 / 2.73 | 0.01-0.04 per court / 0.001-0.012 | **x1.02 / 1.02 / 1.07** (§3.2, zero replacement assumed) | per court 0.02-0.06 / 0.003-0.02 (BEACH, REEF), 0.05-0.11 / 0.02-0.06 (DOME); any court **0.09-0.21 / 0.03-0.10** |
| **G3** BLUE share pooled ≥ OFF − 10; each court ≥ OFF − 20 | 43.1 % (69 / 160); 38.2 / 39.3 / 53.1 | pooled 0.04 / 0.012; guard 0.02 per court / 0.004 | WK-205b ON 43.3 %; T1 moves the supporter forward (direction unknown) | ≈ null + T1 risk (unquantified) |

**Ruling: B2 cannot be reached on paper.** Both existing-data routes to a best case leave a court above 15 pts:
- route (i), fixing only the K5 bucket, leaves BEACH at 17.4;
- route (ii), the K5-free CPU, leaves REEF at 21.5.

Only a per-court cherry-pick of the two passes, and even that fails one court a third of the time at n = 6. To pass all three courts
with P ≥ 0.8, the CPU must follow at about **65 %+ on every court** (gap ≤ 15 − 1.46·SE ≈ 7.7 at SE 5). That is above the K5-free REF
CPU, which means fixing (b), and the data cannot yet say what (b) is.

**Therefore: no A/B launch on this build.** Build it (it is gated and ships nothing), pass §7, then run the §9 pilot. The pilot's
attribution decides the (b) lever. The A/B in §10 unlocks only on the pilot gate.

**Tripwire forecast (WK-205 §12, read pooled per court as the director ruled):** WK-205b ON invasion points were 67.0-68.9 % pooled.
More CPU follow-through should push them **over 70 %**, which opens the RL team-colour floor rule **as a candidate** (a backlog line;
not a ship blocker under the frozen rule). Rally-median < 8 s stays the second trigger.

---

## 9. Pilot P1 (NOT an A/B; no bar is read from it; its data are never pooled with §10)

- **Build:** HEAD at the WK-205c build commit (must contain 7f3ba42 kickoff-gate removal and d205db5 goal burst; Dropshot has no gates and
  the burst is visual-only, but the build is HEAD, never a WK-205b tree) + `scratch_test/` harness (WK-205b's, unchanged).
- **Runs:** ON only (`GB_WK205=1`). `hum`, seeds **2191, 2192** x 3 courts = 6. `bot`, seed 2191 x 3 courts = 3. 9 runs, 120 fixed fps,
  headless. Plus A7's recordings.
- **Unlock gate (frozen now):** pooled over the 6 `hum` runs, CPU F ≥ HumanSim F − **10**, AND G1 underside per CPU-min on the pilot
  `bot` runs ≤ 1.25 x the WK-205b OFF `bot` values (1.90 / 1.91 / 2.85).
  - Screening power (pooled SE ≈ 4.4): P(pass | true gap 7.7) ≈ 0.70; P(pass | 12.6, REF level) ≈ 0.28; P(pass | 17) ≈ 0.05.
  - Per-court values are reported, not gated (n = 2 per court is too noisy for a per-court gate).
- **Gate met:** launch §10 unchanged.
- **Gate missed:** read the miss attribution (§5.6, pooled CPU miss frames) and add **one** lever, the one matching the largest
  bucket. Then pilot again with seeds 2193-2194, under the same gate. Lever map, frozen now:

| Largest miss bucket | Lever (Tuning, same switch family, Dropshot, free goats only) |
|---|---|
| `miss_path.recover` ≥ 40 % | **H1** a hole column is danger only within `wk205c_hole_danger_h` = 400 px (= `wk108b_net_recover_clear`) above the floor top. Higher up, a free goat flies its plan (holes are lethal-free) |
| `miss_path.refuel` ≥ 30 % | **F1** a free goat's refuel dive targets the ball's x clamped ≥ `wk108b_net_margin` into the enemy half (the §2a finisher "refuel in transit" precedent: every refuel bounce advances the chase) |
| `miss_tgt_home` ≥ 30 % with `miss_path.plan` | **S1** a free goat's strike / line-up point is clamped ≥ `wk108b_net_margin` into the enemy half |
| `miss_age.lt1000` ≥ 50 % and `miss_mate_dead` ≥ 40 % | **T1b** `wk205c_front_post_back` 300 → 200 |

After two missed rounds, it goes to the director as a question, not a ruling. Is HumanSim3 (no refuel, no recovery in its sports plan)
a fair B2 reference for a CPU that follows GAME_DESIGN §8.1's fuel rules? This is flagged only. B2 stays as frozen.

### 9.1 Pilot results (2026-12-06). GATE MISSED on both lines; the §10 A/B stays LOCKED (not run)

- **Build:** BUILD 4b29eb1 (commit-tree of ed3fb3e + the WK-205b `scratch_test/` blobs), `git archive` to
  `tools/out/wk/WK-205c_data/build/proj`, `finish_copy.py` (487 blobs verified, 0 mismatches), editor parse pass on the copy (0 Parse
  Error / Failed to load / not declared). Sanity: `pilot_stats.py` on the WK-205b raw dir reproduces the spec (ON `hum` CPU F 44.1 /
  55.6 / 52.0, 262 K5-signature `under` rows).
- **Runs:** 9/9 as `harness/pilot_jobs.txt` (ON `GB_WK205=1`, every other GB_* unset; `hum` 2191 + 2192, `bot` 2191, x 3 courts; 120
  fixed fps, 2 lanes, 11:54-12:01). Health: 9 MATCH_END, 0 stalls, 0 SCRIPT ERROR, 0 re-runs. Raw `pilot_raw/`, read-out
  `pilot_summary.json` + `pilot_stats_output.txt`.
- **Gate (frozen §9; underside per court per DECISIONS 2026-11-22 "WK-205c PILOT UNDERSIDE GATE IS PER COURT"):**

| Gate line | BEACH | REEF | THE DOME | Pooled | Result |
|---|---|---|---|---|---|
| (1) `hum` CPU F ≥ HumanSim F − 10 (**gated pooled**, 6 runs) | 50.4 vs 73.2 (gap 22.8; den 3 243) | 41.6 vs 69.3 (gap 27.7; den 4 933) | 59.9 vs 76.8 (gap 17.0; den 4 182) | **50.1 vs 72.6, gap 22.5** (CPU den 12 358) | **FAIL** (need ≤ 10) |
| (2) `bot` underside per CPU-min ≤ 1.25 x WK-205b OFF `bot` (**gated per court**) | **2.388** (27 / 11.31 CPU-min) vs 2.375 **FAIL** | 0.945 (8 / 8.46) vs 2.387 pass | 2.600 (29 / 11.16) vs 3.563 pass | 2.07 vs 2.81 (printed, not gated) | **FAIL** (BEACH, by 0.15 of one bounce at n = 1) |
| **Gate met** | | | | | **NO → §10 not launched** |

  Per-court gap and per-run values are report-only (n = 2 per court). Per-run CPU F (`hum`): BEACH 53.8 / 48.5, REEF 34.9 / 48.8,
  DOME 56.7 / 63.6. Line (1) misses by 12.5 pts, so it alone locks the A/B; the BEACH underside miss is marginal and does not change
  that. Report-only: `bot` CPU F 60.3 / 63.6 / 59.7; `hum` CPU underside 2.11 / 3.28 / 3.35 per CPU-min.
- **Miss attribution (§5.6, pooled `hum` CPU seats, 6 169 miss frames):** path `plan` 69 % / `recover` 23 % / `refuel` 8 % / `aim`
  0 %; role `line_up` 81 % / `front` 13 % / `cover` 4 % / `strike` 2 %; free = 1 in 100 %; age < 250 ms 31 %, 250-1000 ms 58 %
  (lt1000 total 89 %), ≥ 1000 ms 11 %; mate dead 9 %; target on own half 51 %, `plan` AND target home 34 %.
- **Lever map (frozen):** H1 recover 23 % < 40 (no); F1 refuel 8 % < 30 (no); **S1 target home 51 % (34 % with path `plan`) ≥ 30
  (MATCHES)**; T1b age lt1000 89 % ≥ 50 but mate dead 9 % < 40 (no). The only matching bucket is **S1** (a free goat's strike /
  line-up point clamped ≥ `wk108b_net_margin` into the enemy half). Per §9 that is the one lever for the next pilot round (seeds
  2193-2194, same gate). It needs a build. This pilot does not make that build and does not rule it.
- **Miss probe on the T1 front-post question (DECISIONS 2026-11-22: post held 7 % in rendered checks):** the misses are not mainly at
  the T1 post. 81 % of miss frames are the free chaser itself in `line_up` on the `plan` path, inside 1 s of becoming rank 0, and half
  of those have its target on its own half. That is S1's bucket. `front` is the cached role in 13 % of miss frames (BEACH 7 %, REEF 15
  %, DOME 16 %): the goat became rank 0 while still on the T1 objective and had not re-planned yet. That ties to **T2 latency: 2 268
  free flips, 1 602 with a measured re-plan, mean lag 36.8 frames (0.31 s), max 1 023, against the §5.4 target of 0.08 s (9.6 frames)
  and A5's ≤ 10.** T2 is not meeting its own spec in the batch. This is reported, not ruled; the frozen lever map is unchanged by it.
  Recovery (the "post over a broken tile reads as danger" route) is 23 % of misses, under H1's 40 % line.
- **G1 routing (report-only):** `under` rows over all 9 runs: 99 (recover 69, aim 17, plan 11, refuel 2), across 26, **K5 fly-home
  signature 1** (WK-205b ON: 262 over 36 runs). R1 / R2 removed the diagnosed stick.

### 9.2 S1 build notes (2026-12-06, gameplay-programmer). The one lever for P2; P2 prepared, NOT run

- **What S1 is in code:** `SportsMode.bot_objective` (the planning seam lives there, not in InputBot), Dropshot only, acting only with
  `Tuning.wk205_chaser_crosses` true and the new part switch `Tuning.wk205c_s1_enemy_strike` (default **true** like every c-part, so
  `GB_WK205=1` alone is the P2 ON arm; dev env `GB_WK205C=0` turns it off with the rest). For a goat that `_wk205_chaser_free` calls
  free, whose plan this tick is `strike` or `line_up`, with the ball on its **enemy** half: the planned point's x is clamped to
  `net_x − side · wk108b_net_margin` (110 px into the enemy half), y unchanged. It is K5's own-half clamp mirrored. No new number.
  - **Ball-across condition (my reading, flagged):** §9's sentence says only "clamped into the enemy half". Read literally it would also
    clamp a free chaser whose ball is at **home**, so a rank-0 goat could never strike a ball on its own half. The §9.1 bucket that picked
    S1 is miss frames, and a miss frame by definition has the ball across. So S1 acts only with the ball across. Ball at home: as before.
  - **Roles:** only `strike` / `line_up` (the lever's "strike / line-up point"). A T3-held rank ≥ 1 goat (`cover`) and a goat whose last
    plan is still `front` (the T2-latency bucket, 13 % of P1 misses) are not touched.
  - **OFF path:** with `wk205_chaser_crosses` false (shipping, the OFF and REF arms) the new `elif` short-circuits on its first operand.
    S1 reads nothing and writes nothing, so K5 is byte for byte as shipped. QA counter `SportsMode.wk205c_s1_n` (clamped plans per seat,
    never read by a decision) is written only in the ON branch.
- **Rendered check (port 9105, `GB_WK205=1`, 4 x CPU L3 `bot` setup, goals to 99; one match per court, ~3 min with S1 OFF then ~3 min
  with S1 ON in the same match, toggled live; §5.6 probe summed over CPU seats).** These are not the P1 `hum` numbers (L2 CPU + 3
  HumanSims) and n = 1 per cell. They show S1 acts on its target; they are not a B2 read.

| Court | CPU follow OFF → ON | miss frames OFF / ON | target home in misses OFF → ON | `plan` & target home OFF → ON | S1 clamped plans |
|---|---|---|---|---|---|
| BEACH | 60.9 → 61.2 % | 8 145 / 6 729 | 39.0 → 27.4 % | 16.3 → 7.2 % | 53 |
| REEF | 61.6 → 59.6 % | 7 548 / 7 581 | 45.2 → 33.1 % | 12.1 → 5.6 % | 58 |
| THE DOME | 59.1 → 69.3 % | 7 630 / 5 932 | 44.4 → 38.9 % | 18.7 → 7.2 % | 78 |
| Pooled | 60.6 → 63.5 % | 23 323 / 20 242 | 42.8 → 32.9 % | 15.7 → 6.6 % | 189 |

  - **What the remaining home-target misses are:** the `plan`-and-home share falls to about 7 % on every court, so S1 removes most of its
    own bucket. The rest of the home-target misses are on the `recover` / `refuel` paths (the K5 or recovery target cached from an
    earlier plan), or on a goat whose cached role is still `front` / `cover`. Same-frame annotated stills show the second case: a goat is
    free with the ball across, but its last plan was `front` / `cover` (REEF snaps 4 and 8). That is the T2 re-plan lag: flip lag
    measured here 34-38 frames, P1 36.8, spec 9.6. It is still report-only, and S1 does not touch it.
  - **Stills, looked at** (`tools/out/wk/WK-205c_data/s1_rendered/`, `*_snap_k.png` are captured in the same frame as the per-seat
    dump): the S1 clamp itself on THE DOME (snaps 4 and 5): RED seat 0 is free and across at x 1543 / 1457, chasing a ball 100-120 px
    past the net, with its line-up point at exactly x 1360 = net 1250 + 110. It contests over BLUE's floor, not at the ceiling. REEF snap
    5: a free RED chaser on the `plan` path crosses over the net top toward a line-up point at x 2527. REEF 7 / BEACH 4: chasers across,
    under the ball. No ceiling buzz was seen in any still.
- **P2 (prepared, not run):** `tools/out/wk/WK-205c_data/pilot2/README.txt`. Same shape and gate as P1: ON only, `hum` seeds 2193 + 2194
  x 3 courts, `bot` 2193 x 3 courts = 9 runs, 120 fixed fps; build = commit-tree of the S1 commit + the WK-205b `scratch_test/` blobs.
  The build is HEAD at the S1 commit (as §9 asks), so it also carries everything committed since ed3fb3e (e.g. WK-248 HUD, WK-249 KICK
  code, which is OFF by default and soccer-only). The new env switches `GB_WK248` / `GB_WK249` / `GB_WK249_BOT` are unset in the job lines.

### 9.3 Pilot 2 results (2026-12-06). Line (1) MISSED again, line (2) passes on every court; the §10 A/B stays LOCKED (not run)

- **Build:** BUILD 3911b79 (commit-tree of 8b13212 = S1 + the WK-205b `scratch_test/` blobs, unchanged), `git archive` to
  `tools/out/wk/WK-205c_data/pilot2/build_p2/proj`, `finish_copy.py` (491 blobs verified, 0 mismatches). Sanity on this newer tree before
  the jobs, as the README asks: the editor parse pass found 0 Parse Error / hides a native / Failed to load script / not declared. The
  log ends on the same shader-compiler line as P1's parse log. Godot segfaulted on editor exit after the layout had loaded. A 30 s smoke of
  `hum` BEACH 2193 completed cleanly (`complete` true, no stall, 0 SCRIPT ERROR) with `wk205_side` in round_stats. WK205Boot / WK205Rec
  ran on the tree without errors. The smoke output was deleted.
- **Runs:** 9/9 as `pilot2/pilot2_jobs.txt` (ON `GB_WK205=1`, every other GB_* unset incl. `GB_WK205C` / `GB_WK248` / `GB_WK249` /
  `GB_WK249_BOT`; `hum` 2193 + 2194, `bot` 2193, x 3 courts; 120 fixed fps, 2 lanes, 14:42-14:51). Health: 9 complete, 0 stalls, 0
  SCRIPT ERROR, 0 re-runs. Raw `pilot2/raw/`, read-out `pilot2/pilot2_summary.json` + `pilot2/pilot2_stats_output.txt` (P1's
  `pilot_stats.py`, unchanged).
- **Gate (frozen §9, same as P1; underside per court per DECISIONS 2026-11-22):**

| Gate line | BEACH | REEF | THE DOME | Pooled | Result |
|---|---|---|---|---|---|
| (1) `hum` CPU F ≥ HumanSim F − 10 (**gated pooled**, 6 runs) | 58.2 vs 75.3 (gap 17.0; den 5 616) | 55.0 vs 66.6 (gap 11.7; den 6 325) | 42.5 vs 74.3 (gap 31.8; den 4 767) | **52.5 vs 71.9, gap 19.4** (CPU den 16 708) | **FAIL** (need ≤ 10) |
| (2) `bot` underside per CPU-min ≤ 1.25 x WK-205b OFF `bot` (**gated per court**) | 1.935 (18 / 9.30 CPU-min) vs 2.375 pass | 1.848 (17 / 9.20) vs 2.387 pass | 1.872 (15 / 8.01) vs 3.563 pass | 1.89 vs 2.74 (printed, not gated) | **PASS** |
| **Gate met** | | | | | **NO → §10 not launched** |

  Per-court gap and per-run values are report-only (n = 2 per court). Per-run CPU F (`hum`): BEACH 67.8 / 46.5, REEF 53.2 / 56.2, DOME
  43.8 / 40.5. Against P1, the pooled gap went from 22.5 to 19.4 (CPU F 50.1 → 52.5, HumanSim F 72.6 → 71.9). The seeds differ (2193-2194
  vs 2191-2192), and the build also carries the 71+ commits since ed3fb3e. So this delta is not S1's effect alone. Report-only: `bot`
  CPU F 70.9 / 57.2 / 62.3; `hum` CPU underside 2.91 / 3.09 / 3.31 per CPU-min.
- **Consequence (frozen §9):** this is the second missed round. Per §9, "after two missed rounds, it goes to the director as a question,
  not a ruling": is HumanSim3 (no refuel, no recovery in its sports plan) a fair B2 reference for a CPU that follows GAME_DESIGN §8.1's
  fuel rules? No second lever is added and no third pilot is run. B2 stays as frozen. §10 stays locked.
- **Report-only carries (README):**
  - **Miss attribution (§5.6, pooled `hum` CPU seats, 7 937 miss frames):** path `plan` 62 % / `recover` 24 % / `refuel` 13 % / `aim`
    1 %; role `line_up` 73 % / `front` 16 % / `cover` 7 % / `strike` 4 %; free = 1 in 100 %; age < 250 ms 32 %, 250-1000 ms 54 %
    (lt1000 total 86 %), ≥ 1000 ms 14 %; mate dead 16 %; target on own half **33 % (P1 51 %)**, `plan` AND target home **8 % (P1 34
    %)**. S1 removed most of its own bucket, as the §9.2 rendered check showed (about 7 %). For the record, no lever-map line matches now:
    H1 24 % < 40, F1 13 % < 30, S1 `plan` & home 8 % < 30, T1b mate dead 16 % < 40. The map is not applied, because §9 stops at two
    rounds.
  - **T2 flip lag:** 2 094 free flips, 1 449 with a measured re-plan, mean lag **38.6 frames** (P1 36.8), max 949, against the §5.4
    target of 9.6. It still misses its own spec. `front` as the cached role in miss frames rose 13 % → 16 %.
  - **`under` rows by path (all 9 runs):** 92 (recover 76, aim 7, plan 9, refuel 0), across 22, K5 fly-home signature 3 (P1: 99 / 69 /
    17 / 11 / 2, across 26, K5 1).
  - The WK-205b harness blobs do not record the S1 counter (`SportsMode.wk205c_s1_n`), so clamped-plan counts are not in this batch.

---

## 10. FROZEN PRE-REGISTRATION, WK-205c A/B (locked until the §9 gate is met; nothing here changes after the first job starts)

- **Bars:** B1-B5, G1, G3 **exactly** as WK-205b §14.3 / §14.4 / §14.8: same lines, same pooling (G1 setups pooled per court; G3 pooled +
  per-court −20 guard; B2 like for like with CPU den ≥ 1 200; B5 ≥ 2/3 of `hum` ON matches AND ON share > OFF share). Decision rule
  unchanged: ship `wk205_chaser_crosses = true` only if every bar passes on every court where it is per court.
- **Arms (env, every other GB_* unset):**
  - OFF `GB_WK205=0` (K5 as shipped; the WK-205c code is inert);
  - ON `GB_WK205=1` (chaser crosses + R1 / R2 / T1 / T2 / T3);
  - REF `GB_WK205=ref` (K5 fully off; report only).
- **Courts / setups / levels:** as WK-205b §14.2 (BEACH, REEF, THE DOME; `bot` 4 x L3; `hum` RED 2 x HumanSim3, BLUE HumanSim3 + CPU L2);
  match to 6.
- **n and seeds (differs from WK-205b, reason below):** **10 seeds, 2151-2160**, per arm per setup per court = 120 OFF / ON runs + REF seed
  2151 x 2 setups x 3 courts = **126 runs** (about 105 min on 2 lanes, from WK-205b's 78 runs in 65 min). Fresh seeds, none used in
  WK-205b or P1. *Why 10, not 6:* n is not a bar (WK-205b §14.1 set it in the prereg). §8 shows n = 6 carries:
  - any-cell B3 relative chance-fails of 0.55-0.64 at the plausible true `bot` effect;
  - G1 any-court 0.09-0.21.

  n = 10 lowers those to 0.40-0.47 and 0.03-0.10. **The director may veto back to n = 6 before launch**; §8 gives both columns.
- **Fixture:** a `git commit-tree` of the WK-205c build commit's tree + `scratch_test/` (as WK-205b §14.2), archived to
  `tools/out/wk/WK-205c_data/build/proj`, object id in `BUILD.txt`. Harness = WK-205b's, with `mkjobs.py` re-seeded.
  `wk205c_stats.py` = `wk205b_stats.py` **with byte-identical bar code**, plus report-only prints:
  - the §5.6 attribution;
  - `under` rows split by path and by "across and not free";
  - per-run CPU F.
- **Run order / health:** as WK-205b §14.2 (interleaved per seed, REF last; 0 SCRIPT ERROR, 0 stalls; one same-seed re-run on failure,
  no top-ups).
- **Report-only:** HumanSim S_seat (25-55 %), invasion points (with the §12 tripwire read pooled per court), smashes per minute, all
  REF values, the §5.6 attribution, `free_flips`.
- **My predictions (recorded so they can be wrong):**

  | Bar | Prediction |
  |---|---|
  | B1 | 26-32 % |
  | B2 | gap 6-12 if the pilot passed (else not run) |
  | B3 | `bot` −1 to −3 s, DOME `bot` the likeliest fail |
  | B4 | 3-8 % |
  | B5 | 15-18 / 20 per 30 |
  | G1 underside | x0.95-1.10 |
  | G1 stuck | flat |
  | G3 | −5 to +5 pts |
  | Invasion pooled | 70-76 % (tripwire opens the RL-floor candidate) |

---

## 11. Options rejected

| Option | Why not |
|---|---|
| Ship the REF arm (K5 fully off) | It also fails B2 on paper (REEF 21.5). It drops the WK-205 §5.2 home guard (REF H_empty 12.9-13.6 % on two courts, n = 1, near the 15 % line). Its one advantage, low undersides, comes from R1 / R2 anyway |
| Rank hysteresis inside `_ball_chase_rank` | It changes the frozen B2 probe's definition of rank 0. T3 puts the hold in the exemption, not the rank |
| Turn K2 fast re-plan on for everyone | It is a Rocketball / soccer behaviour change with its own A/B history. T2 is scoped to Dropshot free-flips |
| Restating B2 against unconditional HumanSim share, or a smaller gap | Director ruling: B2 stays as frozen; raise follow. This spec doesn't touch it |
| Just apply `_ceiling_guard` on InputBot's recovery path | It also changes soccer K3 recovery (Rocketball). R1 / R2 are Dropshot-only, in SportsMode |

---

## 12. Scope check

```
Scope check: WK-205c -> DO (build + pilot), A/B LOCKED behind the pilot gate
Deepen/widen: deepens Dropshot CPU play, no new rule | Verb: FLY (commit over the net), SUPER-SMASH (rivals meet across), RECOVER
(holes are free) | Notice: yes, every Dropshot session with a CPU teammate (passive CPU, ceiling buzz) | Cost: S (7 Tuning constants, 5
small SportsMode edits, one probe extension) + 9-run pilot + 7 rendered checks; A/B (126 runs) only if the gate is met; no art | Delays:
no P0/P1; shares the headless lane (after WK-226c / WK-230b per BACKLOG)
```

---

## 13. DECISIONS-ready paragraph

- **2026-11-22** WK-205c DROPSHOT INVADE v2 SPEC (game-designer, `docs/specs/wk205c_dropshot_invade_v2_2026-11-22.md`).
  - **G1 diagnosed (strong).** K5's fly-home stick (±0.857, −0.514) overrides a danger recovery for a non-chaser across the net. The
    recovery path has no ceiling guard and loses `_bang_escape`. 262 ON undersides carry that exact stick (OFF 29, REF 1), 96 % in the
    recovery path, explaining 77-90 % of the excess. Without them ON/OFF = x1.02 / 1.02 / 1.07.
  - **B2 diagnosed in part.** K5 rank-0 transients the CPU never reaches (deep back post, decision-tick latency, no rank hysteresis)
    put 14-20 % of the denominator at 0 % follow (REF 4.6 %). The rest of the gap (engaged follow 55-67 %, the same as the K5-free CPU)
    is not attributable from the data.
  - **Fix**, behind `wk205_chaser_crosses` (stays false): R1 recovery authority across the net; R2 fly home to a gate at y = bottom − 990;
    T1 net-front supporter post 300 px; T2 0.08 s re-plan on a free flip; T3 260 px free-hold while contesting across; plus a miss
    attribution probe.
  - **B2 is not reachable on paper** (K5-bucket fix → BEACH gap 17.4; K5-free REF → REEF 21.5), so no A/B on this build. A 9-run pilot
    (seeds 2191-2192) with the unlock gate pooled CPU F ≥ HumanSim − 10 picks one pre-mapped lever for the rest (H1 / F1 / S1 / T1b).
  - The A/B (bars exactly as WK-205b, fresh seeds 2151-2160, n = 10 (director may veto to 6), 126 runs) is frozen and locked behind
    that gate.
  - The B3 DOME `bot` relative clause is flagged as the biggest non-B2 chance-fail. The invasion > 70 % tripwire is forecast to open
    the RL-floor candidate.

---

*Commit (director; the design agent had no shell):*
```
git add docs/specs/wk205c_dropshot_invade_v2_2026-11-22.md
git diff --cached --stat
git commit -m "WK-205c spec: G1 = K5 fly-home stick overriding recovery (strong), B2 = K5 transients + unattributed engaged gap; fix R1/R2/T1/T2/T3 + probe; B2 not reachable on paper -> pilot gate before a locked n=10 A/B" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01Pk6LWRDtH2ECdouAatySh9"
```
