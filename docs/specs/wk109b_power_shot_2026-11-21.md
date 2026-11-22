# WK-109b: Rocketball power shot, rebased on the measured touch population. HEAVY BALL (2026-11-21)

**Owner:** game-designer (spec, Phase 0 rule, ruling) · **Builds:** gameplay-programmer, lane S (`Ball.gd` divisor + a `# WK-109b` Tuning
block; nothing else) · **Runs Phase 0 + the A/B:** qa-playtester · **Replay:** creative-director · **Grades:** art-director (R9),
sound-designer (R10)
**Supersedes:** the §2.1 / §2.2 touch model of `docs/specs/wk109_power_shot_2026-11-15.md`. The POWER tier, streak, pop and audio
routing from that spec are kept as built (2b6963a) and are not re-specified here.
**Inputs read:** VISION · GAME_ESSENCE · GAME_DESIGN · FEEL_REFERENCE §4.1, §5 · `v5_sports_mode.md` §0 fence, §2 ball table, §7 ·
`wk109_power_shot_2026-11-15.md` · `docs/audit/2026-11-16_wk109_ab.md` · `tools/out/wk/WK-109_ab_summary.json` ·
`tools/out/wk/wk109_ab/extra.json` + `WK109Rec.gd.txt` + `wk109_stats.py` · `tools/out/wk/wk164/summary.txt` ·
`wk201_kickoff_goals_2026-11-20.md` §2-§4, §9 (WK-201c HIT TO OPEN, Phase 0 → HTF) · `wk164_sports_bots_r3` lessons ·
DECISIONS (2026-11-14 autonomy ruling (c), WK-109 / WK-135 / WK-175e / WK-201c / WK-90 entries) · BACKLOG WK-109 + "Needs a human" #5 ·
skills `gottabounce-change-control`, `gottabounce-tuning-and-flags` · WEEKEND_LESSONS (WK-189 / 189c / 201b / 164 r3 bar lessons) ·
`src/entities/Ball.gd`, `src/systems/Juice.gd` + `AudioManager.gd` (`_on_ball_struck`), `src/core/Tuning.gd` (WK-109 block, env block).
**Nothing was run for this spec.** No Godot, no code edit, no Python. Every "best case" below is worked out on paper from the published
WK-109 aggregates and is labelled as an estimate. Phase 0 (§8) recomputes them per touch from the raw logs on disk before any build is
measured, and the bars freeze after that.
**Update 2026-11-21 (later): built (4cef21d, switch OFF); the pre-data chance-fail check at the planned n (§16) shows the frozen
guardrails G1 / G3 / G5 fail an unchanged arm ~90 % of the time. BATCH HELD for a ruling; no HB data exists.**
**Update 2026-11-21: Phase 0 has run (§15.1). Rule 1 applies, so the batch runs HB.** The per-touch replay for HB gives M1 7.7 %,
M2 1435, M3 1.95, M5 37.6 % and M6 Q4 / Q1 1.62. All pass pooled, and §9.1 now carries these frozen values. The paper figures in §0
are historical.

---

## 0. Summary

- **Why WK-109 failed:** the touch model assumed a striker at ≤ 800 px/s hitting a ball at rest. Real touches are a ~1000 px/s striker
  meeting a ~1400 px/s ball. Even with the incoming ball removed entirely, the striker's own impulse already lands at a median of
  2044 px/s (A2 dv-only). No output curve can fix that: reshaping tops out at a ratio of 1.59 and a median of 1762 (audit §static
  counterfactual).
- **Mechanism (one): HEAVY BALL.** When the WK-109 path is ON, a goat's touch on the soccer ball divides the existing impulse
  `500 + 0.9 x |v_goat|` by a **touch mass of 1.0** instead of the body mass 0.6. In plain words, "the ball leaves at 500 plus 0.9 x your
  speed". Everything else is the WK-109 build: the constant 2800 POWER SHOT tier, the soft knee (moved 1600 → 1400), the streak, the pop
  and the Stinger cue. Since WK-90, hit-stop is real, so the power shot now gets all three Rule of Three channels.
- **Fallback (one): HB-L,** the same mechanism dialled lighter (touch mass 0.85, knee 1200). It is a single continuation step, used only if
  HEAVY BALL proves too soft (§12).
- **Protected-constant status (§4):** no DO-NOT-TOUCH or owner-ruled constant changes value. `BALL_MASS`, `BALL_TOUCH_IMPULSE`,
  `BALL_DRIVE_GAIN`, `BALL_SMASH_MULT`, `BALL_MAX_SPEED`, incoming-ball retention (1.0), CCD and every Tuning DNT value stay as they are.
  The mechanism **does** scale the magnitude of the striker term and the floor for goat touches. The data shows that is unavoidable.
  Under change-control that is a **loop decision, not an owner one**: v5's fence makes ball constants mode-owned, no owner ruling covers
  them, and the WK-109 A/B already overrode the touch floor under a designer spec. **Not "Needs a human".** One gate remains before the
  build: the director confirms the reclassification and strikes the WK-109 line from BACKLOG "Needs a human" #5 (§4.4).
- **Headline bars (pooled), OFF → paper best case:**
  - **M1** normal touches ≥ 2300: 45.2 % → 4.8-8.0 %.
  - **M2** median normal touch: 2177 → 1353-1562.
  - **M3** POWER / median normal: 1.10 → 1.79-2.07.
  - **M5** soft touches (< 1200): 16.6 % → 32-40 %.
  - **M6** exit speed by striker-speed quartile: flat at the top → strictly increasing.
- **A/B:** env `GB_WK109B` = `0` | `hb` (| `hbl`). 117 headless runs on the WK-201c seat/court layout (A0 / HB / A0r). The batch queues
  after the WK-201c ruling and WK-164b.

---

## 1. Player fantasy and core verbs

> *"I chased it down, met it with my head and it popped off at a nice pace. I got under it again and tapped it to my partner. Then I
> fired the super through it: WHUMP, the whole screen hitched, a white streak ran the length of the court, and the keeper got a piece
> of it and it STILL went in."*

Right now every touch is loud: 42 % of normal touches leave pinned at exactly the 2400 cap, and the super (the game's signature verb)
leaves at that same 2400. HEAVY BALL makes ordinary touches feel like *driving* a ball (it leaves at about 1.5x your speed, not 2.3x)
and leaves the top 1200 px/s of the speed range to the super alone.

**Reference (FEEL_REFERENCE §4.1):** "on props: velocity = impulse / mass. Heavy balls shrug it off, light stuff flies (correct
momentum)". Mass is the designed expression of how a prop answers a hit. The soccer ball was tuned light (v5: "light enough that a boost
drives it") before bounce-charged flight existed. Since then, real touches arrive at 1000-1750 px/s, so the light ball explodes off
every goat.

### Core verbs exercised (GAME_ESSENCE obligation)

| Verb | How this spec uses it | How the A/B measures it being USED |
|---|---|---|
| **SUPER-SMASH** | The super is the only way above ~2300. A normal touch can't turn a cannon around (§3.3), so "only a super stops a super" falls out of the physics | M3 ratio ≥ 1.75; power-goal share and conversion (reported, P6); R1 / R4 rendered |
| **FLY / BOOST** | "Fly faster, hit harder" stays exactly linear (same 500 : 0.9 intercept-to-slope). A slower ball means more chasing and re-touching | M6 quartile monotonicity; human boost share ±5 pts (G7); human touches per stage (G7) |
| **BOUNCE** | Untouched: floor, walls, restitution, gates | Ball parked > 0.5 s = 0 (G11) |
| **RECOVER** | n/a in sports | n/a |

---

## 2. What the data says (rebased model)

All numbers are from `WK-109_ab_summary.json` / `extra.json` (HEAD 7005cf1, 2026-11-16) unless noted.

| Quantity | A0 (today) | A2 (WK-109 ON) | Meaning |
|---|---|---|---|
| Striker speed at a normal touch, p25 / p50 / p75 / p90 | 803 / 971 / 1367 / 1729 | 807 / 1004 / 1413 / 1769 | bounce-charged flight, dives and bled supers all exceed the 800 boost cap |
| Ball \|v_in\| median · ≥ 1200 · ≥ 2000 | 1439 · 62.5 % · 18.1 % | 1371 · 59.3 % · 14.7 % | the ball is usually already fast |
| **dv only (no incoming ball), median · ≥ 2300** | **2299 · 49.9 %** | **2044 · 26.2 %** | **the striker term alone saturates** |
| Implied pre-knee speed p50 / p75 / p90 | (capped, unobservable) | 2019 / 2820 / 3635 | the tail that pins at the cap |
| Exit median · ≥ 2300 | 2177 · 45.2 % | 2005 · 29.6 % | |

**Three conclusions:**
1. **Output shaping can't do it.** The audit's static counterfactual (any knee from 800 to 1600, asymptote 2000-2400) gives a best median
   of 1762 and a best ratio of 1.59.
2. **Absorbing the incoming ball can't do it alone.** With v_in = 0 the median is still 2044. A retention lever only reaches the half of
   the problem that v_in causes.
3. **The striker term has to come down.** Because `dv = (impulse + gain x |v|) / mass` is linear, one divisor scales the floor and the
   slope together. It keeps the shape players already know ("faster = harder", "a nudge always moves it") and only changes how much.

**Median-composition check** (used for every paper estimate below). With |v_out|² = |v_in|² + |dv|² + 2|v_in||dv|·c, A2's medians
(raw 2019, v_in 1371, dv 2044) give a typical alignment c ≈ −0.35: touches mostly *meet* the ball. The same c reproduces A0's raw median
to within 4 % (model 2270 vs observed capped 2177). It is a heuristic for medians, not a per-touch model. Phase 0 replaces it.

---

## 3. The mechanism: HEAVY BALL

### 3.1 The change (one divisor, soccer ball only, ON arm only)

```
OFF (today):          v_out = limit(v_in + dir * (500 + 0.9|v|) * m / 0.6, 2400)                    m = 2 if super-active or hitstun
WK-109 ON (A2):       v_out = power ? dir*2800 : knee1600(v_in + dir * (350 + 0.9|v|) * m / 0.6)
WK-109b HEAVY BALL:   v_out = power ? dir*2800 : knee1400(v_in + dir * (500 + 0.9|v|) * m / 1.0)    <- touch mass 1.0, floor 500 restored
```

- The direction (`strike_dir`, the away / travel blend), the per-player 0.12 s cooldown and the touch log are unchanged.
- Retention of the incoming ball stays 1.0: the formula keeps `v_in + dv`.
- **The ball's body mass stays 0.6.** Hazard punts (`receive_hazard_impulse`: hammer, debris, mines, crusher) keep dividing by 0.6, so
  they are byte-identical. Only `_drive_from` uses the touch mass. That keeps this A/B to one variable: hazards don't move.
- The floor goes back to 500 (WK-109 had trimmed it to 350). With touch mass 1.0, 350 would leave the ball at 350 px/s from rest and
  break v5's "≥ 500 px/s from a slow touch" PROTECT.
- **Knee 1600 → 1400.** This is the value WK-109 had pre-registered as its continuation step. Under HEAVY BALL, a knee at 1600 leaves the
  near-cap share at 6.6-10.7 % (a coin flip against the < 10 % bar). At 1400 it is 4.8-8.0 %, and the median barely moves, because it
  sits at or just above the knee (§9). The knee stays monotonic, so a harder hit is always faster.

### 3.2 Tuning targets (numbers QA can drive; rationale)

Knee 1400: out = raw below 1400, else 1400 + 1000·tanh((raw − 1400) / 1000).

| Situation | Today (OFF) | HEAVY BALL | Rationale |
|---|---|---|---|
| Dead-slow nudge, from rest | 833 | **500** | v5 PROTECT "≥ 500 px/s from a slow touch": met at exactly the line |
| Drift touch at 300 px/s, from rest | 1283 | **770** | a cushion or tap: the ball moves where you nudged it |
| Full-boost header at the 800 cap, from rest | 2033 | **1220** | v5 target "a boosting body sends the ball ≥ 900": met. The ball leaves at 1.5x the goat, so you *drive* it instead of detonating it |
| Bounce-charged 1400 px/s, from rest | 2400 (cap) | **1760 raw → ~1745** | top-quartile flight still hits clearly harder |
| p90 striker 1750, from rest | 2400 (cap) | **2075 raw → ~1990** | a big drive, clearly under the cannon |
| Tumbling (hitstun) goat at 1500, x2 mult | 2400 (cap) | **3700 raw → ~2380** | the pinball comedy stays (Pillar 3), but never above the normal cap and with no streak |
| POWER SHOT (super-active, ≥ 900 px/s, not stunned) | 2400 (cap) | **2800, constant** | = `super_boost_impulse_full`. Chaseable (< 3000) and inside the gate's 2-tick margin (< 2880). Unchanged from WK-109 |
| Keeper's normal head-on touch at 1000 px/s on a 2800 cannon | ball reversed or stopped (−467) | **ball keeps going goalward at ~1400** | §3.3 |

**Court-scale read (whole-court zoom):** the CENTER PITCH is 2560 px wide. At the median of ~1450 a ball crosses it in ~1.8 s, a
chaseable, trackable pace (Pillar 5: easier to follow than today's 2177). A power shot crosses in ~0.9 s.

### 3.3 The cannon and the "blunt" rule (the audit asked for a ruling)

- **Ruling: the blunt rule stays as built for this pass** (any non-power touch ends the power window, kills the streak on that frame, and
  the ball goes through the knee and the normal cap). Changing it would be a second variable.
- **Why it now reads right without a rule change:** under HEAVY BALL a defender's normal touch carries about 1000-1600 px/s of dv. A
  2800 cannon can be **deflected or slowed, but not turned around**. Head-on, a keeper at 1000 px/s leaves it travelling goalward at
  ~1400, while today he stops it dead (2333 of dv). To actually stop a cannon you need an angled touch that steers it wide, or a super
  of your own (a POWER touch that fires it back at 2800). So "only a super stops a super" comes out of the physics, and a keeper who gets
  a piece of it and still concedes is the comedy beat (Pillar 3).
- **Watch:** if the cannon becomes a free goal, pull a designer review. Pre-registered as a flag, not a bar: power conversion > 40 %
  (§9.3).

### 3.4 The fallback: HB-L (same mechanism, lighter)

- Touch mass **0.85**, knee **1200**, floor 500. A full-boost header from rest: 1435.
- **It runs only as the single continuation step in §12 rule 2,** when HEAVY BALL comes out too soft: median < 1300, or rallies or goals
  fall outside the pace bars, while M1 and M3 pass.
- **Its target is pre-registered as a formula:** HB-L's expected median = HB's measured median × 1.18. That is the ratio of the
  `(500 + 0.9|v|) / mass` dv at the median striker speed, and it is computed at decision time.
- **Paper check against today's data:** median 1582-1684, M1 7.4-9.6 %, ratio 1.66-1.77. HB-L alone would probably miss M2 / M3 from
  where we stand today. It is only right if HB's real median lands near the soft end.
- **The creative-director replay can also call it** ("headers feel limp", §13). It then needs its own confirmatory headless check before
  shipping (§12 rule 5).

### 3.5 Rejected

| Alternative | Why not |
|---|---|
| Output shaping only (knee / asymptote / lower normal touch cap) | Static counterfactual ceiling: median ≥ 1762, ratio ≤ 1.59. It compresses everything into a loud band below a new ceiling. That isn't range |
| Absorb the incoming ball (retention < 1) | Insufficient alone: dv-only median 2044. It also touches the other term the producer flagged |
| Cap the striker term, `min(\|v\|, 800)` | 75 % of touches have \|v\| ≥ 800 (p25 = 803), so it builds a new clump at 1783 and kills "fly faster, hit harder" above the boost cap. Anti-FLY |
| Relative-velocity touch (closing speed instead of \|v\|) | Physically appealing: a chased, fleeing ball becomes a tap. But it turns every head-on volley into a cannon (583 + 1.5\|v\| + 0.5\|v_in\| ≈ 2800 for a typical meet), competing with the super. And **its best case can't be computed from existing data**: the logs hold \|v_in\| and \|v_goat\| as scalars, not vectors (lesson WK-189: no bar without a computable ceiling). §11 adds vector logging so a later pass can evaluate it |
| Contact sweet spot (head-on = full, glancing = reduced) | Adds skill, but has the same "not computable from logged data" problem. Deferred behind the same vector logging |
| `BALL_MASS` 0.6 → 1.0 for the whole body | Also moves every hazard punt (hammer 2000 → 1200), a second variable on 4 courts. The touch-only divisor isolates the touch |
| POWER above 2800 (the backlog's ~3200) | Breaks v5's chaseable rule (player `max_speed` 3000, DNT) and the gate's 2-tick margin (2880) |
| A charge / hold-to-power shot | Contradicts the closed un-charged super decision (DECISIONS 2026-07-02, WK-95) |

---

## 4. Protected-constant status and change-control ruling

### 4.1 What does NOT change (value-identical in every arm)
- **Tuning DO-NOT-TOUCH list** (change-control §5): the hitstun triad, `sudden_death_time`, `super_boost_impulse_full` 2800, `max_speed`
  3000, `smash_self_retain`, `fuel_per_bounce`, `fuel_per_bumper`. No super power scaling.
- **Ball constants (`Ball.gd`):** `BALL_MASS` 0.6 (body, hazards), `BALL_TOUCH_IMPULSE` 500 (HB actually **restores** it from WK-109's
  350), `BALL_DRIVE_GAIN` 0.9, `BALL_SMASH_MULT` 2.0, `BALL_TOUCH_CD` 0.12, `BALL_MAX_SPEED` 2400, restitution 0.85, CCD.
- **Incoming-ball retention:** 1.0 (`v_in + dv` is kept).
- **Protected properties:** the touch floor moves a resting ball at ≥ 500 px/s (WK-98 PROTECT, v5 §2); exit speed is monotonic and
  linear in striker speed before the knee; a power shot stays chaseable.

### 4.2 What DOES change
The **magnitude of the striker term and the floor** for goat touches on the soccer ball, scaled by 0.6 (= 0.6 / 1.0) through a new
touch-mass divisor. That is the "striker term" the producer listed. Saying otherwise would be dishonest.

### 4.3 Why it is unavoidable
§2 conclusions 1-3: the dv-only median (2044) already fails M2, and output shaping can't pass M2 / M3 by construction.

### 4.4 Who may decide it: the loop, not the owner
- **change-control §5:** no ball constant is on the DO-NOT-TOUCH list.
- **v5 sports spec §0 / §7 (the fence):** "The BALL's physics are NEW, mode-owned constants ... kept deliberately separate from the
  player-feel constants." The fence protects the player-feel constants *from* the ball, not the ball from the studio.
- **DECISIONS 2026-11-14 ruling (c)** keeps *owner rulings on feel* in force (knockback array, camera rules, kill target). No owner
  ruling on the ball touch exists. The owner's only sports input is "Rocket League-ish soccer" (feedback 2026-07-02).
- **The "PROTECTED" tags have studio origins:** WK-109 spec §5 (my own role's scope line, "unchanged in this pass") and WK-98's PROTECT
  list, which names only the floor *property* (kept here).
- **Precedent:** the 2026-11-16 WK-109 A/B overrode `BALL_TOUCH_IMPULSE` (500 → 350) behind a switch under a designer spec, with no
  owner involved.
- **Class:** mechanic / tuning change behind a switch. The gates are this spec → Phase 0 → headless A/B → rendered R1-R10 + WK-93 + CD
  replay → DECISIONS entry with a reopen condition.
- **One gate before the build (director):** BACKLOG "Needs a human" #5 currently lists "WK-109's protected ball constants (incoming-speed
  retention / striker term)", citing ruling (c). On the evidence above that line is misfiled.
  - **If the director agrees:** strike it with a one-line DECISIONS entry ("WK-109b: ball touch constants are mode-owned (v5 fence),
    loop-decidable; reopen if the owner rules on sports ball feel"), then route the build.
  - **If the director disagrees:** this spec stops at this section, WK-109 stays in #5, and nothing below is built.
  - **Phase 0 (§8) reads files only and may run either way.**

---

## 5. Interactions (things that changed since WK-109, and what's queued)

| Item | Interaction | Handling |
|---|---|---|
| **WK-90 hit-stop is real** (fc42639) | `Juice._on_ball_struck` fires `_hitstop(0.45)` + shake 0.3 + rumble on `is_power`. In the ON arm `is_power` = POWER only, so tumbling-victim touches stop triggering it and the power shot alone owns the freeze. That gives full Rule of Three (FEEL §5) | R1 checks the hit-stop fires on a POWER touch and not on a hitstun touch. Headless measures game time, so hit-stop doesn't distort clocks |
| **WK-175e WR wall gate ON in sports** (1917d1e) | Fuel economy is the same in both arms (wall-hug refuels 0). Low-fuel share is up 1.29x, which could thin the supers available | Same in every arm. Report super-touch share (G8) and starved share |
| **WK-135 ball-touch refuel ON** | A slower ball means more touches, more refuel and possibly more supers | Report touches per stage, starved share and super share; G8 ±1 pp |
| **WK-116 pressure nets ON (+75 %)** | Longer rallies get the nets earlier. Nets read `_wk109_cap` already | Rallies > 45 s ≤ A0 + 2 (G1). Nets are the designed backstop for slower play |
| **WK-201c HIT TO OPEN** (spec §9; Phase 0 picked HTF; A/B queued) | Under HT / HTF the first hit after the whistle lifts the gates. HB makes that hit softer, so fewer instant goals after the lift. A **POWER** lifting hit is 201c's own fantasy ("super through the ball to open the goals and shoot in one move") | **Queue after 201c's ruling commits** (one sports variable at a time) and run on whatever gate mode shipped. Bars: F and E per 201 §2 (G5). Report goals ≤ 1 s after the lift whose lifting touch was POWER |
| **THE BOX "unexplained" gate-drop goals** (WK-109 A2 12/62 vs A0 2/71) | **Explained by WK-201 §3.1 / §4.6:** THE BOX's open-play hazard h_ref is 15.2 % per second, so A2's 19.4 % is the court's normal rate and A0's 2.8 % was the low draw. "Gate-drop goals ≤ 10 %" was unreachable by construction on THE BOX | G1 (goals ≤ 1 s after the open) is **reported next to h_ref, never gated**. E and F are the gate bars |
| **WK-164 r3 / WK-164b** (guard turn mult) | WK-164 lesson: "CPU own goals are 670-1880 px/s contacts; the lever is speed into the ball". HB softens exactly those exits, so a possible own-goal win | Queue after WK-164b's ruling so G3 is measured on the ruled bot. G3 reports both own-goal definitions |
| **Dropshot / Trials balls** | `wk109_on` is set only on the soccer ball | Byte-identical (G9) |

---

## 6. Edge cases (programmer's checklist)

1. **Touch mass only in `_drive_from`, only when `wk109_on`.** OFF and every non-soccer ball keep the 0.6 divisor. `receive_hazard_impulse`
   keeps the body mass (byte-identical).
2. **POWER touch:** a constant exit of `wk109_power_speed`, unaffected by the touch mass (as built).
3. **Hitstun striker, or super-active below 900 px/s:** ×2 `BALL_SMASH_MULT`, then the touch mass, then the knee and the normal cap. No
   streak, pop or power cue (WK-109 readability rule).
4. **Same-tick multi-touch:** POWER is processed last (as built).
5. **Blunt:** unchanged (§3.3). R4 measures the post-blunt speed.
6. **Gate spit:** `sports_gate_spit_speed` 450 stays below the new 500 floor, so it still reads as "not a touch". Update the Tuning
   comment ("< the 833 px/s touch floor, 583 with WK-109 ON") to add "500 with WK-109b". The value is unchanged.
7. **Own-goal credit:** `sports_own_goal_push` 700 is **not** retuned. Smaller dv means fewer touches add 700 px/s goalward, so the
   *credited* own-goal count can fall with no change in play (WK-109 edge case 11). G3 reports credited (a) and last-touch (b).
8. **Kickoff:** hang and toss unchanged. A touch ends the hang (as built). Under HT / HTF a POWER touch can be the lifting touch (§5).
9. **Ball parking:** a softer touch must never let the ball rest. Floor restitution is untouched. G11 = 0 parked episodes.
10. **Bots:** no bot code reads ball touch constants (`grep` of `src/`: only `Ball.gd`, `SportsMode` spawn, `AudioManager`,
    `PressureNets` read WK-109 symbols). Bots read live ball velocity, so a slower ball changes their intercepts naturally. Motion health
    is the guardrail (G6).
11. **FX and audio:** `impact = |Δv|` drops on its own, so normal touches get brighter, quieter `ball_hit` and smaller sparks, and the
    `ball_body` layer (t > 0.55) is kept for big reversals. That *is* the audible range. No curve changes in this pass. R10 checks that
    soft touches stay audible.
12. **`WK109_SOFT_MAX` 1200** is a QA label only. The M5 soft bar uses the logged exit speed, not the label.

---

## 7. Knobs (`src/core/Tuning.gd`: a `# WK-109b` block appended directly after the `# WK-109` block)

Defaults keep today's game byte-identical (`wk109_power_shot` false) **and** keep "WK-109 ON" byte-identical to the measured A2 arm
(touch mass default = 0.6).

| Constant | Default (OFF) | HB arm | HB-L arm | Meaning / rationale |
|---|---|---|---|---|
| `wk109_power_shot` (existing) | false | **true** | true | master for the WK-109 path on the soccer ball |
| `wk109_touch_impulse` (existing) | 350.0 | **500.0** | 500.0 | floor impulse on the WK-109 path. 500 / touch mass 1.0 = 500 px/s (v5 PROTECT ≥ 500) |
| `wk109_touch_knee` (existing) | 1600.0 | **1400.0** | 1200.0 | soft-knee start (§3.1). Monotonic tanh up to the 2400 cap |
| `wk109_power_speed` (existing) | 2800.0 | 2800.0 | 2800.0 | unchanged (= super impulse; < 2880 gate margin; < 3000 chaseable) |
| `wk109b_touch_mass` **(new)** | **0.6** (= `BALL_MASS`) | **1.0** | **0.85** | divisor for goat touches on the WK-109 path only. Hazards and the body keep `BALL_MASS`. Invariant: `wk109_touch_impulse / wk109b_touch_mass >= 500` (write it in both comments) |
| `wk109b_hb_touch_mass` **(new)** | 1.0 | n/a | n/a | HB preset (data, not hardcoded in the env reader; WK-164 r3 pattern) |
| `wk109b_hb_knee` **(new)** | 1400.0 | n/a | n/a | HB preset |
| `wk109b_hbl_touch_mass` **(new)** | 0.85 | n/a | n/a | HB-L preset |
| `wk109b_hbl_knee` **(new)** | 1200.0 | n/a | n/a | HB-L preset |

All other WK-109 knobs (hold 0.8 s, decay 0.3 s, trail 2450 / 0.06 s / 0.1 s, pop 1.5 s / 40 wpx, duck −3 dB / 0.15 s) are unchanged.

**Env switch `GB_WK109B`** (read in `Tuning._ready`, **after** `GB_WK109` so it wins):
- `0` → every value at the defaults above, with `wk109_power_shot = false` (A0, A0r).
- `hb` → `wk109_power_shot = true`, `wk109_touch_impulse = 500`, `wk109_touch_knee = wk109b_hb_knee`, `wk109b_touch_mass =
  wk109b_hb_touch_mass`.
- `hbl` → the same with the `hbl` presets.
- Unset → leave as authored.
- Each run's meta logs the five live values.

**If HB ships,** the defaults flip to the HB column (`wk109_power_shot` true, impulse 500, knee 1400, touch mass 1.0), with a DECISIONS
entry.

---

## 8. Phase 0: compute every ceiling from data on disk (no Godot; may run before the build)

**Script:** `tools/out/wk/wk109b/phase0.py`, run as `python -I`. It reads files only. Scratch work goes in `scratchpad/wk109b/` (lesson
WK-222).

- **0.1 Recover each touch's geometry (A2).**
  - Input: `tools/out/wk/wk109_ab/raw_7005cf1/A2_*.json`, stage `rec.tl` rows that are non-POWER.
  - Invert the 1600 knee: raw = out if out < 1600, else 1600 + 800·atanh((out − 1600) / 800) for out < 2399.5.
  - The 64 saturated rows are kept with c := +1 (pessimistic). Report their count.
  - dv_A2 = (350 + 0.9·ps)·m / 0.6, with m = 2 if `sup` or `stun`.
  - c = clamp((raw² − vin² − dv_A2²) / (2·vin·dv_A2), −1, 1). If vin < 1, raw = dv.
  - Sanity check: from-rest rows reproduce within the audit's 4 px/s median error.
- **0.2 Three counterfactuals per config** (HB 1.0 / 1400; HB-K 1.0 / 1200; HB-L 0.85 / 1200):
  - dv_new = (500 + 0.9·ps)·m / mass_t.
  - **Static** (v_in as observed; pessimistic for M1 / M3 / M5).
  - **Replay** (the go/no-go):
    - Fit vin_{k+1} = a·out_k + b on consecutive A2 touches in the same stage less than 3 s apart, and report a, b and R².
    - Re-run each stage's touch chain in order with vin'_k = max(0, vin_k + a·(out'_{k−1} − out_{k−1})). The first touch of each stage
      keeps its observed vin.
  - **Homogeneous** (vin scaled by the exit-median ratio, iterated to a fixed point; pessimistic for the M2 low edge).
  - Then apply the knee and the cap. Report M1, M2, M3 (2800 / median), M5 and M6, pooled and per seat type (H / B).
- **0.3 OFF on a newer build.**
  - Compute M1, M2 and M5 for normal touches (`power` false) in `tools/out/wk/wk201b/raw/{b0,b0r}*.json`: the 201b rows
    `[stage, bc, idx, |v_in|, |v_out|, team, power, pos]`, 6 courts, `hum` and `bot`.
  - Compute M6's OFF (exit median by striker-speed quartile) from `A0_*.json`, the only OFF data with `ps`.
- **0.4 Switch rule (fixed now):**
  1. **Run HB** if its *replay* passes M1, M2, M3, M5 and M6 pooled, and its *static* M2 ≤ 1600 and *homogeneous* M2 ≥ 1250. The
     bounds may lean, but the replay must pass.
  2. **Otherwise, if HB fails only M1 on replay, run HB-K** (knee 1200), provided HB-K's replay passes everything. This is a pre-data
     knee swap inside the same mechanism. It is not the fallback.
  3. **Otherwise run nothing.** Append the Phase 0 table to this file as §15.1, escalate to game-designer, and spend no batch.
- **0.5 Freeze.** The Phase 0 numbers replace the "paper best case" columns in §9. Pass lines never move after that (lessons WK-189 /
  189c / 201b / 223).

---

## 9. Pre-registered bars (OFF value · paper best case · pass)

**Definitions:**
- **Normal touch:** an accepted touch that is not POWER. In A0, POWER means the same eligibility (super-active, not stunned, ≥ 900
  px/s), so the populations are comparable (as in WK-109).
- **Pooled:** H + B over all courts.
- **OFF sources:**
  - primary bars: WK-109 A0, 7005cf1 (Phase 0.3 adds the 201b values);
  - guardrails: WK-164 r3 A0 / A0r (`tools/out/wk/wk164/summary.txt`, HEAD 475ce16) and WK-201b B0 / B0r for gate metrics.

### 9.1 Primary bars (all must pass to ship)

| # | Bar | OFF | Phase 0 best case (HB): replay [static / homogeneous], frozen 2026-11-21 (§15.1; paper estimate in brackets after "paper") | Pass |
|---|---|---|---|---|
| **M1** | Normal touches exiting ≥ 2300 px/s, pooled | **45.2 %** (H 40.0 / B 51.8); 201b B0 / B0r 42.6 / 43.5 % | **7.67 %** [10.89 / 5.48]. H 6.74 / B 8.79. The 179 saturated A2 rows (3.5 %) count as ≥ 2300 in every scenario (c := +1). Static misses the line (pessimistic bound, not gated). Paper: 4.8-8.0 % | **< 10 %** |
| **M2** | Median normal exit, pooled | **2177** (H 2074 / B 2346); 201b B0 / B0r 2084 / 2103 | **1435** [1498 / 1363]. H 1353 [1417 / 1274], B 1557 [1613 / 1498] (reported). Paper: 1353-1562 | **1300-1600** |
| **M3** | POWER exit at 2800 ±5 · POWER / median normal | super touches at 2400 ±5: 91 % · **1.10** (A2: 100 % · 1.40) | **100 % · 1.951** [1.869 / 2.054]. POWER path unchanged (A2 129 / 129 at 2800). H 2.07 / B 1.80. Paper: 1.79-2.07 | **≥ 95 % · ≥ 1.75** |
| **M4** | Ticks with the trail on while ball speed < 2450 or no power window | n/a (A1 / A2: 0 of ~2900) | **0** (code unchanged; can't be computed from touch rows) | **0** |
| **M5** | Soft touches: normal exits < 1200, pooled | **16.6 %** (A2 20.9 %); 201b B0 / B0r 20.4 / 20.2 % | **37.58 %** [36.09 / 40.13]. H 41.4 / B 32.9. Paper: 32-40 % | **≥ 25 %** |
| **M6** | "Fly faster, hit harder" (protect): median normal exit by striker-speed quartile, pooled | **Corrected by Phase 0.3: pooled PASSES** (1639 / 1975 / 2246 / 2400, Q4 / Q1 1.46). The flat top is per seat type only: B Q3 = Q4 = 2400; H Q2 / Q3 1982 / 1988 | **1188 / 1318 / 1443 / 1926, Q4 / Q1 1.62** [1.50 / 1.81]. Strictly increasing in every scenario and seat type. Paper: ≈ 1.5 (1.4-1.7) | **Q1 < Q2 < Q3 < Q4 and Q4 / Q1 ≥ 1.25** |

**Why these bars and not the old ones:**
- M1-M4 are carried over unchanged, so the result is comparable with WK-109.
- M5 makes "soft normal touches" measurable (it was the missing half of SP-07).
- M6 makes the FLY verb's protection measurable. Today it is broken at the top (two quartiles pinned at the cap). A mechanism that buys
  range by flattening "faster = harder" must fail, and M6 makes sure it does.

### 9.2 Guardrails (vs A0, same build). Binding when pooled per seat type, reported per block

**Noise rule (201c):** a per-block fail counts only if |HB − A0| > |A0r − A0| on that block and metric. WK-164 showed A0 vs A0r alone
moves `hum` goals/min by 18 %.

| # | Guardrail | OFF (A0 / A0r) | Paper best case (HB) | Pass |
|---|---|---|---|---|
| G1 | Rally median, `hum` pooled and per `hum` block · rallies > 45 s per arm | `hum` 7.95 / 6.99 s; `bot` 9.94 / 10.51 s (WK-164). WK-109 H CENTER 8.85 s. > 45 s: 0-1 | **+1.0 to +3.0 s.** The median ball is 30-38 % slower. That is closer to Dropshot's healthy 13.6-18.5 s pace, and `hum` sits *below* the 8 s band edge today | ≥ min(8.0, A0 − 0.5) **and** ≤ min(20.0, A0 + 4.0) · > 45 s ≤ A0 + 2 |
| G2 | Goals/min, `hum` pooled (`bot` reported) | `hum` 5.75 / 6.79; `bot` 4.02 / 4.05 | **`hum` 0.78-0.91×** (point cycle = rally + 2.667 s restart: 10.6 → 11.6-13.6 s). `bot` 0.70-0.90× (A2's all-bot CENTER fell 0.83× on only −8 % median, so bots lean on hard drives) | `hum` ≥ **0.70 ×** A0; `bot` ≥ 0.60 × (reported, binding only below that) |
| G3 | CPU own-goal share: (a) credited, (b) last touch by the conceding team | (a) `bot` 16.7 / 18.5 %; `hum` 0.0 / 2.5 % | **≤ A0.** The own-goal contacts are 670-1880 px/s (WK-164) and now exit about 0.6× as fast. (a) falls more than (b) by construction (edge case 7) | `bot`: each ≤ max(A0, A0r) + 5 pts. `hum`: HB Wilson upper bound ≤ pooled OFF (A0 + A0r) + 3 pts (WK-164 lesson: never anchor on one near-zero arm) |
| G4 | Goal → GO restart | 2.667 s (max 2.671) | unchanged | ≤ 2.8 s, every transition |
| G5 | Gates (on whatever WK-201c shipped): goals before the open / lift · ball-in-gated-mouth ticks · free goals F · gate excess E | 0 · 0 · F `hum` 6.0 / 4.2 %, `bot` 2.3 / 3.7 % (timed, 201b); E `hum` 0.56-1.11, `bot` 0.37-1.27 | 0 · 0 · F ≤ A0 (a softer lifting / open-moment shot) · E ≈ 1.0 | 0 · 0 · F ≤ max(A0, A0r) + 0.5 pts pooled per seat type (and ≤ 0.5 % if HT / HTF shipped, 201c P1) · E pooled ≤ 1.3 or one-sided Poisson p ≥ 0.05. **G1-within-1 s: reported next to h_ref only** (§5) |
| G6 | CPU motion health: stuck/min, underside/min · K3 guard frames per bot-minute | `bot` stuck 8.69 / 8.64, under 6.02 / 5.94; `hum` CPU stuck 11.1 / 10.8, under 13.3 / 14.3 | 1.0× (no bot code changes; a slower ball is easier to meet) | ≤ 1.15 × A0 pooled · guard ±25 % |
| G7 | `hum`: human touches per stage · human boost share | 201b B0 touches 17.3 / 19.9 / 21.9 (CENTER / BOWL / BOX); boost 71-82 % | touches **+5 to +20 %** (more re-touches) · boost ±2 pts | touches ≥ 0.9 × A0 · boost ±5 pts |
| G8 | Super-touch share of all touches | A0 2.69 % (WK-109) | ±0.5 pp (HumanSim and bots don't adapt; inertness check) | ±1 pp |
| G9 | Dropshot (5-point smoke) and the Trials GOAL RUSH ball | n/a | identical | `wk109_on` false in every Dropshot / Trials stage; touch exits identical to A0 up to the A0 / A0r divergence point (lesson WK-161) |
| G10 | SCRIPT ERRORs · stalls · incomplete runs | 0 · 0 · 0 | 0 | 0 · 0 · 0 |
| G11 | Ball parked > 0.5 s (live, gates open) | 0 | 0 | 0 |

### 9.3 Reported, not gated
- Per seat type and per block: M1, M2, M5 and M6.
- Exit histograms in 100 px/s bins.
- From-rest touches against the §3.2 table.
- **POWER:**
  - power touches;
  - blunted share (A2 56-60 %);
  - post-blunt speed median (expected ~1200-1600, goalward);
  - power-goal share of goals (A2 1.9 %);
  - conversion (A2 7.5 %);
  - goals ≤ 1 s after the gate lift whose lifting touch was POWER.
- **Flag (designer review, not a fail):** power conversion > 40 %.
- Starved share (human / CPU).
- G1 (goals ≤ 1 s after the open) next to h_ref, per court.
- Hazard-court goals/min ratio (HAMMER YARD, MINEFIELD, SCRAPHEAP). Hazard punts are unchanged, so they get relatively stronger.

---

## 10. Pre-registered predictions (written before any run)

| # | Prediction |
|---|---|
| P1 | Phase 0 replay, HB: M1 4-9 %, M2 1350-1560, ratio 1.8-2.1, M5 30-40 %, M6 strictly increasing with Q4 / Q1 1.4-1.7. Replay fit slope a in 0.35-0.65 (flight sheds speed through bounces at restitution 0.85; gravity adds it back) |
| P2 | A0 on this build: M1 38-50 %, median 2050-2350. M6 fails (Q3 = Q4 within 30 px/s) |
| P3 | HB measured: M1 3-9 %, M2 1350-1550, ratio ≥ 1.8, M5 30-42 %, M6 passes |
| P4 | HB pace: `hum` rally median +1.0 to +3.0 s; `hum` goals/min 0.78-0.92×; `bot` 0.70-0.90× |
| P5 | CPU own goals: (b) `bot` 2-6 pts lower; (a) falls more than (b) |
| P6 | POWER: blunted share stays 50-62 % (it counts defender contact, not speed). Conversion ≥ 12 % (A2 7.5 %). Power-goal share 2-5 % of goals. Conversion stays well under the 40 % flag |
| P7 | Human touches per stage +5 to +20 %; super share within ±0.5 pp; starved share within ±3 pts |
| P8 | Gates: E ≈ 1 everywhere; F ≤ A0; G1 per court ≈ h_ref (THE BOX ~15 %) |
| P9 | Dropshot / Trials identical up to the A0 / A0r divergence point |

---

## 11. Headless A/B (one batch, ≤ 2 Godot processes)

**Queue position:**
- After the WK-201c ruling commits, so the gate rule is settled.
- After WK-164b's ruling, so the CPU guard is settled.
- Never in the same batch as either.
- Phase 0 (§8) and the director's §4.4 reclassification must both be done.
- Headless slot cap: one batch at a time (STATUS concurrency cap).

**Build:**
- Make a commit object = HEAD + **only** the WK-109b hunks (the `Tuning.gd` `# WK-109b` block and env read, and the `Ball.gd` divisor),
  using a temporary index + `git commit-tree`, then `git archive` it into the scratch copy (lesson WK-201b). Other lanes' uncommitted
  `Tuning.gd` / `MatchRecorder.gd` / `KickoffGate*.gd` / `ShowdownDirector.gd` edits must not leak in.
- Hash-verify src / scenes / levels / project.godot: 0 mismatches.
- Strip the MCP autoload. Use a custom user dir, `--headless --fixed-fps 120 -- --gb-port=0`.

**Environment:**
- `GB_WK109B` = `0` (A0, A0r) or `hb` (`hbl` only via §12 rule 2).
- Unset `GB_WK109` and every other `GB_*` arm except the WK-201c gate mode, if 201c shipped as a default (then it is in the code, not the
  env).
- Meta logs: `wk109_power_shot`, `wk109_touch_impulse`, `wk109_touch_knee`, `wk109b_touch_mass`, `sports_gate_open_mode`,
  `wk175_gate_modes`, `sports_pressure_rule`, `sports_touch_refuel`, `wk108b_guard_turn_mult`.

**Harness:**
- Copy the WK-201c harness (`tools/out/wk/wk201c/harness/`, or `wk201b/harness/` if 201c's copy doesn't exist yet) to
  `tools/out/wk/wk109b/harness/`.
- **Recorder** = WK201Rec plus WK109Rec's per-touch row (`bc, i, team, cpu, sup, stun, elig, pw, tier, ps, vin, vout, vo, pos, n_own,
  boost, bn`), plus **new vector fields:**
  - `vi` (v_in as a vector);
  - `pv` (striker velocity vector);
  - `mt` (touch mass used).
  The vectors make the deferred relative-velocity and sweet-spot alternatives (§3.5) computable from this batch's A0 arm later.
- The per-tick `qa_trail_on` probe at physics priority 1000 (M4) and the WK-108b motion-health probe are kept.

**Seats:** `hum` = P1 pad:1 RED, P2 kb BLUE, P3 pad:0 RED (HumanSim3, skill 0.5) + CPU L2 BLUE (the 201b / 201c couch replica).
`bot` = L3 × 4, 2v2.

**Courts:**
- `hum`: CENTER (`levels/sports_court.json`), THE BOWL, THE BOX.
- `bot`: CENTER, BOWL, BOX, HAMMER YARD, MINEFIELD, THE SCRAPHEAP.

**Seeds** (fresh; 201a used 21-33, 201b 41-55, 201c 61-75):
- A0 and HB seed-matched: `hum` 81-85, `bot` 81-84.
- A0r: `hum` 91-95, `bot` 91-94.

**Size:**
- `hum` 3 courts × 5 seeds × 3 arms = 45 runs; `bot` 6 × 4 × 3 = 72 runs; **117 runs.**
- Each run: 240 s of combat, `tune_sports_goal_target=999`, `wall=800`, `timeout 900`.
- `run_jobs.sh -P 2`, about 1.8 h.
- Expected per arm: ≥ 10,000 normal touches and about 400 goals per seat type.

**Order:** A0 and HB interleave per seed; A0r runs last. Discard nothing, but the job order alternates which arm runs first (lesson WK-135
p3: the first sports run of a session is an outlier).

**Smoke (inside the batch, gate before the main jobs):**
- Dropshot BEACH to 5 points with `GB_WK109B=hb`;
- one Trials GOAL RUSH course with `hb`;
- one HB soccer match to the default target, which must end cleanly.

**Stats:** `wk109b_stats.py`, from `wk109_stats.py` + `wk201c_stats.py`:
- M1-M6 pooled, per seat type and per block;
- the guardrails with the noise rule;
- the §9.3 reported metrics;
- the P1-P9 hit / miss list.

**Machine:**
- Never kill a Godot process this batch didn't start.
- Delete the scratch copy after a junction check (WEEKEND_LESSONS disk hygiene).

---

## 12. Decision rule (fixed now)

1. **Ship HB** if M1-M6 pass pooled and every binding guardrail passes (per-block fails go through the noise rule). Then go to §13,
   flip the defaults (§7) and write the DECISIONS entry (§15).
2. **HB is too soft:** M2 < 1300, or G1 / G2 fail low, while M1, M3, M4 and M6 pass. Run **one continuation step, HB-L**
   (`GB_WK109B=hbl`) on `hum` CENTER + BOX seeds 81-83 and `bot` CENTER + BOX seeds 81-82 (10 jobs, A0 reused).
   - Pre-registered HB-L median = HB median × 1.18.
   - Apply rule 1 to it.
3. **M1, M3 or M5 fails:** keep OFF. Report it. The knee was already settled in Phase 0, so there is no continuation.
4. **G3, G5, G6, G9, G10 or G11 fails outside the noise rule:** keep OFF. The gates, K3 and motion are ruled, and WK-109b must not move
   them. File the numbers to lane S.
5. **The creative-director replay (§13) rules "limp" on a headless-passing HB:** run HB-L as the confirmatory step (same 10 jobs and
   bars). If it passes, it ships instead.
6. **At most one continuation step in total** (rule 2 or rule 5, whichever comes first).

---

## 13. Rendered success criteria (QA drives the game: `run_game.ps1` + `gbplay.py`, CENTER PITCH, HB build)

**Setup for R1-R5 (WK-109 §8 rig):**
- `eval` freezes the countdown and opens the gates (`sports_kickoff_rule=0`, or the 201c mode set open, for the test only).
- Ball at rest at (1400, 760); P1 at (900, 760) facing BLUE's goal.
- Read `_ball.linear_velocity` one physics tick after the touch.

| # | Drive | Pass |
|---|---|---|
| R1 | P1 fires a super aimed into the ball | Exit **2800 ±5**. Streak visible in a screenshot ≤ 0.1 s later, using the pause trick from WEEKEND_LESSONS (WK-175c). "POWER SHOT!" visible. `last_sfx` = `ball_power` on the Stingers bus. **Juice hit-stop fired** (WK-90 counter / time_scale dip logged). Goal latches ≤ 0.6 s |
| R2 | P1 boost-only at 800 px/s into the resting ball | Exit **1180-1260** (calc 1220; OFF ~2033). No streak, no pop, no hit-stop. `ball_hit` fired, `ball_power` not |
| R3 | P1 drifts in at ≤ 300 px/s | Exit **740-800** (calc 770) |
| R3b | P1 touches at ≤ 20 px/s (scripted creep) | Exit **≥ 500** (floor PROTECT; calc 500-518) |
| R4 | The cannon test. R1's shot; a scripted CPU keeper meets it head-on at ~1000 px/s with a normal touch | Streak gone on the touch frame (screenshot pair). The ball **keeps travelling goalward at 1200-1600 px/s** (not reversed). Hit-stop fired once only (the shot, not the parry) |
| R5 | P1's super bleeds below 900 px/s off a wall, then touches inside 0.45 s | DRIVE: no pop, no streak, exit ≤ 2400 |
| R6 | 20 scripted power shots into a closed gate | 0 ball-in-mouth ticks, 0 goals before the open / lift |
| R7 | Trials GOAL RUSH: the same scripted touch on the HB and OFF builds | Identical ±1 px/s |
| R8 | Dropshot SUNSET BEACH serve + one scripted touch on HB and OFF | Identical ±1 px/s |
| R9 | A 25 %-scaled 1080p frame of R1 | Art-director: the streak and the pop read at couch scale, and no goat or tag is hidden. The WK-109 build note ("streak barely reads at couch scale") is resolved here. `wk109_trail_len_s` 0.06 → up to 0.10 is a presentation tune allowed without a new A/B |
| R10 | WK-93 recording, THE BOX, 30 s or until 2 power shots, audio on | Sound-designer, measured on `audio.wav`: soft touches (< 1200) fire `ball_hit` at ≤ −8 dB and pitch ≥ 1.15, and none are dropped by the repeat gate. The power cue is ≥ +3 dB perceived (LUFS window) above the loudest DRIVE touch. Frame-by-frame look at the streak, pop, blunt frame and the parry |

**Creative-director replay (the Accept line):**
- "Does a super header read as THE big moment?"
- "Do normal headers feel like control, not limp?"
- "Does a keeper's parry that still goes in read as funny, not unfair?"
- A "limp" verdict triggers §12 rule 5.

---

## 14. Fantasy-fit check (pre-build)

- **Is the super the decisive move?** Yes. It is the only way past ~2300 (POWER is 1.8-2.1× the median touch). It now has all three
  channels (streak + pop / Stinger cue / real hit-stop + shake + rumble). A normal touch can slow a cannon but not reverse it.
- **Is the player flying and boosting?** Yes. "Fly faster, hit harder" stays linear and M6 makes it a gate. A slower ball asks for more
  chasing and re-touching (G7 touches up, boost share held).
- **Constant motion, no camping?** No resting state is added: the floor still moves the ball at ≥ 500 px/s and the bouncy floor is
  untouched (G11 = 0). Keepers can't camp the cannon either, because a normal parry no longer stops it.
- **Low floor, high ceiling?** A newcomer's touch still launches the ball. The ceiling gains first-touch control (soft share 16 → 32-40
  %), aim (a slower ball rewards placement) and the committed super.
- **Readable chaos?** A slower ball is easier to track at whole-court zoom. The power tier has exactly one meaning, and a tumbling
  victim never fakes it. The SOFT / DRIVE / POWER sounds separate on their own through `impact`.
- **Does it look and feel like the reference in motion?** Rocket League's hits span a wide range below a ceiling that only the best
  strikes reach, and HB moves us there (typical ≈ 0.5× the cannon). WATCH it in the R10 recording, not in stills.
- **The human question bots can't answer:** do headers feel limp at 1220 from a boost-cap goat? That is the creative-director replay, with
  HB-L ready.
- **Pace:** rallies lengthen by ~1-3 s toward Dropshot's healthy band. The pressure nets cap the tail.

---

## 15. DECISIONS draft (fill in after §12 / §13) and routing

**Draft:**
> **WK-109b HEAVY BALL** (spec `docs/specs/wk109b_power_shot_2026-11-21.md`): Rocketball goat touches divide by a touch mass of 1.0
> (body 0.6 unchanged, hazards unchanged), floor 500, knee 1400, POWER 2800 constant.
> - M1 __ / M2 __ / M3 __ / M5 __ / M6 __; G1 / G2 / G3 __; P1-P9 hit / miss __.
> - Ball touch constants are mode-owned (v5 fence) and loop-decidable.
> - The blunt rule stays as built: under HB a normal parry slows a cannon but can't reverse it.
> - **Reopen if:**
>   - the owner rules on sports ball feel;
>   - a real-player or CD pass says headers feel limp → HB-L;
>   - power conversion > 40 %;
>   - Rocketball `hum` rally median > 14 s.

**15.1 Phase 0 results (2026-11-21, qa-playtester; Python only, no Godot, no game code).** The §9.1 best-case column is replaced with
these numbers below. No pass line was touched.

**Decision (§8 0.4): rule 1, RUN HB.** HB's replay passes M1, M2, M3, M5 and M6 pooled. Static M2 is 1498 (≤ 1600 ✓) and homogeneous
M2 is 1363 (≥ 1250 ✓). Rule 2 (HB-K) is not triggered. The bars are now **frozen** (0.5).

**Method.** It follows §8 exactly, except for the notes below.
- **Input:** `raw_7005cf1/A2_{C,X}_{H,B}.*.json`, stage `rec.tl`, sorted by `bc`. The Dropshot run `A2_D_H` and the smoke runs are
  excluded (they are not the soccer ball).
- **Population:** 5059 normal touches and 129 POWER touches.
- **Script location:** the script lives in the session scratchpad and was not committed (lane instruction). `tools/out/wk/wk109b/`
  does not exist yet.
- **Replay chain:** propagates through every consecutive touch in a stage. POWER touches stay in the chain, so their 2800 output gives a
  delta of 0. A variant that propagates only across gaps < 3 s moves every pooled bar by ≤ 0.2 pt / ≤ 2 px/s.

**Sanity checks.**
- **From rest:** 12 rows, median error +4.2 px/s, |max| 38.7. This matches the audit.
- **Self-check:** running A2's own rule (350 / 0.6 / knee 1600) through the recovered geometry reproduces every non-saturated,
  non-clamped A2 exit to 0.000 px/s.
- **Saturated rows: 179, not 64.** The spec's rule (invert only when out < 2399.5) catches 115 more rows than the audit's
  `y ≥ 0.999999` cut. Those 115 rows have out between 2399.5 and 2400, where 0.01 px/s logging can't resolve raw. Rerunning with the
  64-row cut moves every number by ≤ 0.3 px/s and doesn't change the decision.
- **Clamped c:** 20 rows.
- **Alignment c:** median −0.48 (p25 −0.89, p75 +0.25). The paper heuristic used −0.35.
- **Replay fit:** vin_{k+1} = **0.667**·out_k + 225, R² 0.546, n = 4801 pairs. Fitting on normal→normal pairs only gives 0.664 / 227,
  which moves no bar by more than 0.4 px/s.

**Phase 0 bars, pooled.** Each cell is replay [static / homogeneous]. The homogeneous v_in scale converged at 0.680 (HB), 0.679 (HB-K) and
0.792 (HB-L).

| Bar (pass) | OFF A0 7005cf1 · 201b B0 / B0r | HB (1.0 / 1400) | HB-K (1.0 / 1200) | HB-L (0.85 / 1200) |
|---|---|---|---|---|
| M1 ≥ 2300 (< 10 %) | 45.2 % · 42.6 / 43.5 % | **7.67** [10.89 / 5.48] ✓ | 5.85 [7.95 / 4.03] ✓ | 9.33 [11.46 / 8.12] ✓ |
| M2 median (1300-1600) | 2177 · 2084 / 2103 | **1435** [1498 / 1363] ✓ | 1430 [1492 / 1362] ✓ | 1621 [1646 / 1588] ✗ |
| M3 2800 / median (≥ 1.75) | 1.10 (super at 2400) | **1.951** [1.869 / 2.054] ✓ | 1.959 ✓ | 1.727 ✗ |
| M3 POWER at 2800 ±5 (≥ 95 %) | n/a | **100 %** (A2: 129 / 129; the path is unchanged) ✓ | 100 % | 100 % |
| M5 < 1200 (≥ 25 %) | 16.6 % · 20.4 / 20.2 % | **37.58** [36.09 / 40.13] ✓ | 37.70 ✓ | 30.05 ✓ |
| M6 Q1 / Q2 / Q3 / Q4 (strict, Q4 / Q1 ≥ 1.25) | 1639 / 1975 / 2246 / 2400 · 1.46 (strict) | **1188 / 1318 / 1443 / 1926 · 1.62** [1.50 / 1.81] ✓ | 1183 / 1318 / 1437 / 1889 · 1.60 ✓ | 1301 / 1509 / 1650 / 2073 · 1.59 ✓ |

- Striker-speed quartile cuts for M6: A2 807 / 1004 / 1413; A0 803 / 971 / 1367.
- M4 can't be computed from touch rows. The code path is unchanged and A2 measured 0, so the expected value is 0.

**Per seat type (reported, not gated), HB, replay [static / homogeneous]:**

| Seat | M1 | M2 | M3 | M5 | M6 Q4 / Q1 |
|---|---|---|---|---|---|
| H | 6.74 % | 1353 [1417 / 1274] | 2.07 | 41.4 % | 1.60 |
| B | 8.79 % | 1557 [1613 / 1498] | 1.80 | 32.9 % | 1.60 |

**0.3 OFF on the newer build (WK-201b, ef5c1b1).**
- Normal touches are those with `power` false. In OFF that flag means super-active or hitstun, which is slightly stricter than the
  `elig` definition.

| Arm | n | M1 | M2 | M5 |
|---|---|---|---|---|
| b0 `hum` | 7072 | 37.5 % | 1963 | 23.2 % |
| b0 `bot` | 8146 | 47.0 % | 2211 | 17.9 % |
| b0r `hum` | 7022 | 38.6 % | 1959 | 23.1 % |
| b0r `bot` | 8012 | 47.8 % | 2226 | 17.7 % |

**Bars that miss, or lean past their pass line (stated explicitly; no bar changed):**
1. **No pooled bar misses on the replay (the go/no-go estimate).**
2. **Pooled M1, static bound: 10.89 % misses < 10 %.** Static holds v_in at the observed (faster) values, so it is the stated pessimistic
   bound. M1 has the thinnest margin: replay 7.67 against a line of 10. About 3.5 points of that is a fixed floor: the 179 saturated rows
   use c := +1 and count as ≥ 2300 in every scenario. Under §12 rule 3 an M1 fail keeps OFF with no continuation.
   **Observation for game-designer, not a re-rule:** HB-K has a much wider M1 margin (replay 5.85, static 7.95, both passing) with
   M2 / M3 / M5 / M6 almost identical to HB. The fixed rule picks HB because HB passes, and this pass does not change that. If the designer
   wants HB-K instead, that is a new pre-data ruling to log *before* the batch runs.
3. **Per seat type (reported only):**
   - B's static M2 of 1613 exceeds 1600, and its static ratio of 1.736 is below 1.75. B's replay is 1557 / 1.80, a 43 px/s margin.
   - H's homogeneous M2 of 1274 is below 1300. H's replay is 1353, a 53 px/s margin.
   - The pooled bars sit between the two seat types, so the measured split may straddle the M2 band edges. They are reported, not gated.
4. **M6's OFF value was wrong in §9.1.** The spec expected the pooled A0 to FAIL with a flat top. It doesn't: pooled A0 is strictly
   increasing (1639 / 1975 / 2246 / 2400, Q4 / Q1 1.46).
   - The flat top shows up only per seat type. B has Q3 = Q4 = 2400. H's Q2 and Q3 sit within 6 px/s (1982 vs 1988).
   - M6 is a *protect* bar, so OFF passing it is fine, and the pass line stands.
   - But pooled M6 doesn't separate OFF from HB. The flat-top repair is visible only in the per-seat M6 (§9.3, reported).
   - **No re-rule is proposed.** If game-designer wants M6 to prove the repair rather than just protect FLY, per-seat M6 would have to
     become binding. That is a pre-batch ruling, not a Phase 0 edit.

**P1 hit / miss:**
- Hits: M1 7.67 (4-9 ✓), M2 1435 (1350-1560 ✓), ratio 1.95 (1.8-2.1 ✓), M5 37.6 (30-40 ✓), M6 strictly increasing with Q4 / Q1 1.62
  (1.4-1.7 ✓).
- **Miss:** the replay slope a = 0.667, against the predicted 0.35-0.65. It is slightly above the band, so the ball keeps a little more of
  its exit speed into the next touch than assumed.
- **P2 (A0, M6 part) is already in doubt on the 7005cf1 data:** pooled Q3 and Q4 sit 154 px/s apart, not ≤ 30.

**Routing:**
1. Director confirms the §4.4 reclassification (one DECISIONS line; strike the WK-109 line from BACKLOG "Needs a human" #5).
2. Phase 0 (python only; can run now).
3. Lane S builds behind `GB_WK109B` (size S: one divisor, one Tuning block, one env reader; no `SportsMode` / `AudioManager` / `Juice`
   edit).
4. Queue after the WK-201c + WK-164b rulings.
5. Headless A/B (§11).
6. §12 ruling.
7. Rendered R1-R10 + WK-93 + CD replay.
8. Flip the defaults + DECISIONS entry.

**Files (expected; the programmer owns the final call):**
- `src/entities/Ball.gd`: the `_drive_from` divisor when `wk109_on`.
- `src/core/Tuning.gd`: the `# WK-109b` block, the `GB_WK109B` reader after `GB_WK109`, and the gate-spit comment update.

---

## 16. Pre-data check at the planned n. BATCH HELD for a ruling (gameplay-programmer, 2026-11-21; no WK-109b A/B data exists)

The brief for the batch asked for every bar's OFF value and chance-fail to be re-derived on today's HEAD at the planned n before any
data (WEEKEND_LESSONS: WK-201c, WK-205b; the headless sim is not deterministic, so arms are independent samples, never paired by
seed). **This was done. The primary bars M1-M6 are safe at the best case, but the carried-over guardrails G1 / G3 / G5 fail an
UNCHANGED arm ~90 % of the time at this n, and ~89 % at the paper best case. Per the brief, the batch was NOT run.** Nothing below
re-rules a bar; it is the evidence for a ruling.

### 16.1 What is built and ready (nothing measured on HB)

- **Code `4cef21d`** (in HEAD, default OFF): `Tuning.wk109b_touch_mass` (default 0.6 = `BALL_MASS`, so OFF and the old WK-109 A2 path
  stay byte-identical), presets `wk109b_hb_*` / `wk109b_hbl_*`, `wk109b_apply_arm()`, `wk109b_meta()`, env `GB_WK109B=0|hb|hbl` read
  after `GB_WK109`; `Ball._drive_from` divides by the touch mass only when `wk109_on` (hazard punts keep the body mass); gate-spit comment
  updated (§6.6). Parse gate clean (scratch copy first, then the tree).
- **A/B build `b5af691`** = the tree of `4cef21d` exactly (temporary index -> `git commit-tree` -> `git archive`), at
  `tools/out/wk/WK-109b_data/build/proj`: 484 files hash-verified (0 mismatches), MCP autoload stripped, user dir `gb_wk109b_scratch`.
- **Harness** `tools/out/wk/WK-109b_data/harness/`: `mkharness.py` (WK-230 copy of the WK-201c recorder + WK109Rec per-touch rows +
  the new vectors `vi` / `pv` / `mt`, M4 trail probe at physics priority 1000, park probes, fuel-starved shares, K3 guard sum,
  `meta.tuning.wk109b`), `mkjobs.py` (pilot / smoke / main), `wk109b_lib.py` (every bar's metric definition), `wk109b_chancefail.py`.
- **Switch check (functional only, 20 s, read meta + `mt` only):** `GB_WK109B=hb` logs `{hb, power_shot true, impulse 500, knee 1400,
  touch mass 1.0}` and every touch row carries `mt` 1.0; `0` logs the authored defaults and `mt` 0.6. 0 SCRIPT ERRORs.
- **Planned layout (unchanged from §11):** per arm `hum` 3 courts x 5 runs + `bot` 6 courts x 4 runs; A0 / HB / A0r = 117 runs.
  Fresh seeds reserved: A0 + HB 711-715 (`hum`) / 711-714 (`bot`), A0r 741-745 / 741-744, smoke 731. The §11 seeds 81-95 were used
  by WK-201c. Spent on this check: 700 (switch check) and 701-702 (OFF pilot).

### 16.2 OFF values on HEAD (re-derived)

Pool = the WK-230 OFF arm (build `1a2bcf0` = the `ccbc952` tree; since then only presentation code changed: WK-186b / WK-245 tags), 60
`bot` runs (6 courts x 10) + 15 `hum` runs (3 x 5), 240 s each. Plus a 9-run OFF pilot on `b5af691` (seeds 701 / 702, every court once)
for the probes the pool lacks.

| Bar | OFF on HEAD (`hum` / `bot`) | Spec §9 OFF (older builds) |
|---|---|---|
| M1 normal >= 2300 (normal = not super, not hitstun) | 38.2 % / 48.2 % | 45.2 % (7005cf1); same definition there: H 38.7 / B 51.3 |
| M2 median normal | 1960 / 2243 | 2177; same definition: H 2040 / B 2335 |
| M5 normal < 1200 | 23.9 % / 17.7 % | 16.6 % |
| Per court, `bot` M2 | 2197 (BOX) .. 2296 (CENTER); hazard courts 2219-2271 | CENTER 2355, BOX 2323 |
| G1 rally median | 7.61 s (CENTER 7.84, BOWL 8.33, BOX 6.64) / 10.63 s | `hum` 7.95 / 6.99 |
| G1 rallies > 45 s | 0 / 17 in 60 runs (~6.8 per 24-run arm) | 0-1 |
| G2 goals/min | 6.10 / 4.04 | 5.75 / 4.02 |
| G3 CPU own (a) credited | 2.46 % (9 / 366) / 20.1 % | `hum` 0-2.5 %, `bot` 16.7-18.5 % |
| G3 CPU own (b) last touch by the conceding team's CPU | **8.74 % (32 / 366)** / 47.8 % | not stated |
| G4 restart max | 2.667 s | 2.667 |
| G5 before open / leak ticks / F / E (p) | 0 / 0 / 3.55 % / 0.64 (0.999) - 0 / 0 / 4.43 % / 0.99 (0.55) | F 4.2-6.0 / 2.3-3.7 % |
| G6 stuck / underside per CPU-min | 10.98 / 13.48 - 9.31 / 6.12 | 11.1 / 13.3 - 8.69 / 6.02 |
| G6 K3 guard frames per CPU-min (pilot) | ~330 / ~254 | n/a |
| G7 human touches per stage / boost share | 21.9 / 73.5 % | 17.3-21.9 / 71-82 % |
| G8 super-touch share | not in the pool (WK-109 A0: H 4.2 %, B 0.7 %) | 2.69 % |
| G11 ball < 60 px/s for > 0.5 s (any combat tick, gates open, gates closed) | **0 / 0 / 0 in 173 pilot stages, all 6 courts** | 0 |
| M4 trail ticks | 0 (no WK-109 path in OFF) | 0 |

HEAD's touches are slightly SOFTER than 7005cf1's on the same definition (`bot` M2 -92, `hum` -80; per court within 100 px/s), so
the Phase 0 best case transfers; if anything HB lands a little softer (watch the 1300 M2 edge for `hum`: H replay was 1353).

### 16.3 Chance-fail at the planned n (`wk109b_chancefail.py`, 200-300 draws, seeds 109-113)

**Method.**
- Primary bars: the frozen Phase 0 HB replay recomputed per touch from the A2 raw (same recovery; a = 0.666), and each simulated HB
  arm draws 15 `hum` + 24 `bot` runs with replacement from the A2 H / B runs. That is the best case as frozen.
- Guardrails: A0, HB and A0r each drawn independently with replacement, run by run, from the HEAD OFF pool per (seats, court) at the
  planned layout, and judged with every §9.2 bar as written (`wk109b_lib.judge`). The HB slot is either OFF itself (null: is the bar
  passable by an arm that changes nothing?) or OFF moved by the spec's own paper predictions:
  - best: `hum` rally +1 s and goals/min x0.91, `bot` x0.90;
  - mid: +2 s, x0.85 / x0.80;
  - worst: +3 s, x0.78 / x0.70;
  - "favourable": the best case plus HB cutting own goals by 25 % and free goals by 30 % (better than the paper claims).
  Own goals and F are otherwise held at OFF, which is conservative, because the spec predicts they fall.
- G6 guard frames and G8 super share: resampled from the WK-109 A0 per-run values (the HEAD pool lacks them).
- **Reading of G3 `hum`:** the row says "(a) credited, (b) last touch ... `hum`: HB Wilson upper <= pooled OFF + 3 pts". Read
  literally, that covers both (a) and (b). The alternative reading, Wilson on (a) only (the WK-164b lineage), is shown in brackets.

| P(any binding fail) | Primary M1-M6 | Guardrails, G3 `hum` on (a) and (b) [on (a) only] |
|---|---|---|
| Null (HB = OFF) | n/a (OFF fails M1 / M2 / M3 by design) | **0.90** [0.77] |
| Paper best | **0.000** | **0.89** [0.68] |
| Paper mid | 0.000 | 0.89 [0.71] |
| Paper worst | 0.000 | 0.92 [0.81] |
| Favourable (beyond the paper) | 0.000 | 0.45 [0.37] |

- Primary bars at the best case, simulated 95 % ranges: M1 7.3-8.4 %, M2 1446-1471, M3 ratio 1.90-1.94, M5 35.8-37.4 %, M6 Q4 / Q1
  1.56-1.64 (strict every draw). With H only, M2 1353; with B only, 1557. Both pass.
- G6 guard +-25 %: 0.000 (both seat types). G8 +-1 pp: 0.01 `hum` / 0.000 `bot`. G2, G4, G6 stuck / underside, G7, G10 and G11:
  <= 0.02 in every scenario.

**The bars that fail an unchanged arm (null), with paper best in brackets:**

| Bar (as frozen) | Null | Paper best | Why |
|---|---|---|---|
| G3 `hum` CPU own (b), Wilson upper <= pooled OFF + 3 pts | **0.59** | **0.65** | OFF (b) is 8.7 % on ~366 goals. The Wilson half-width at that n is ~3.3 pts, so the bound sits at the line even with no change. HB's best case has fewer goals (x0.91), which widens it |
| G3 `hum` CPU own (a), Wilson upper <= pooled OFF + 3 pts | 0.21 | 0.31 | OFF 2.5 % on ~366 goals: Wilson upper ~4.6 % against a line of ~5.5 %. WK-164b sized its version of this bar for >= 400 goals at the arm's own rate. Here the HB arm has ~330 |
| G5 F <= max(A0, A0r) + 0.5 pts, per seat type | 0.17 `hum` / 0.20 `bot` | 0.18 / 0.24 | F ~4 % on ~370 / ~390 goals. The per-arm SE is ~1 pt, twice the 0.5-pt margin |
| G1 `bot` rallies > 45 s <= A0 + 2 | 0.22 | 0.19 | A count bar: ~6.8 per arm, Poisson SD ~2.6. Lesson WK-201c: a count bar has to be re-derived at the batch's n |
| G1 `hum` rally median >= min(8.0, A0 - 0.5), pooled | 0.14 | 0.00 | Only 0.5 s below A0. Passes once HB really lengthens rallies |
| G1 per `hum` block (noise rule) | 0.11-0.24 per block | 0.02-0.03 | Same edge, on ~110 goals per block. At paper worst (+3 s) the upper edge A0 + 4 bites instead (0.23) |
| G5 E `bot` | 0.10 | 0.08 | |

**Would more runs fix it? No.** Pre-data resizing is allowed, but the dominant bars are margin-vs-noise problems that shrink slowly, and the
count bar grows with n:

| Layout per arm | Runs total (~h at -P 2) | Null | Paper best | Paper best, G3 `hum` on (a) only |
|---|---|---|---|---|
| `hum` 5 / court, `bot` 4 / court (spec) | 117 (~1.8 h) | 0.90 | 0.89 | 0.68 |
| `hum` 10, `bot` 8 | 234 (~3.6 h) | 0.77 | 0.67 | 0.48 |
| `hum` 15, `bot` 10 | 315 (~5 h) | 0.74 | 0.54 | 0.43 |

**Option tested: apply the 201c noise rule to every relative guardrail** (fail only if |HB - A0| > |A0r - A0|), at the spec n. The
result is null 0.75 and paper best 0.72 [0.60]. It barely helps, because F and the Wilson bars already compare against the worse
control or the pooled one.

### 16.4 Ruling needed (director / game-designer). Nothing has been re-ruled here.

- **(a) Run as frozen anyway.** About 0.89 chance-fail even if HB does exactly what the paper predicts, and ~0.45 even if it is
  better than the paper on own goals and free goals. A fail would say nothing about HEAVY BALL.
- **(b) Restate the noise-limited guardrails before data, keeping their intent, and re-run this check before the batch.** The four
  are:
  - G3 `hum` (a) / (b): e.g. a two-arm test against pooled OFF, or (b) reported only.
  - G5 F: e.g. a pooled-control Wilson or Fisher test instead of max + 0.5 pts.
  - G1 > 45 s: a rate per goal against the pooled controls.
  - G1 lower edge: e.g. A0 - 1.0 s.
  The primaries are already safe (0.000), so with those four restated the batch could stand on M1-M6 plus G2 / G4 / G6 / G7 / G8 /
  G10 / G11. Those all sit at <= 0.02.
- **(c) Size up only:** not enough on its own (0.54 at 315 runs).
- Everything for the run is ready: `b5af691` on D:, harness, `mkjobs.py main <nh> <nb>`, seeds 711+ / 741+ reserved. It starts as soon as
  the restated bars are frozen. One caveat: the build copy is stale once a sports-relevant commit lands. Another lane has uncommitted
  `SportsMode` / `InputBot` / `Player` / `Ball` / `Tuning` edits in the working tree right now (WK-230b, WK-244c). If any of them commit first,
  rebuild from the new HEAD.

Files:
- `tools/out/wk/WK-109b_data/cf_n5_4.txt` (spec n), `cf_n10_8.txt`, `cf_n15_10.txt`, `cf_n5_4_noiseall.txt`;
- pilot runs in `tools/out/wk/WK-109b_data/pilot/`.

### 16.5 Restated guardrails, FROZEN before any HB data (gameplay-programmer, 2026-11-21, per DECISIONS "WK-109b GUARDRAIL RESTATEMENT RULE")

**The rule.** Only four noise-limited guardrails are restated; M1-M6 and every other guardrail apply exactly as frozen in §9.
Each restated bar must:
- have a false-alarm chance <= 0.05 on a no-change arm at the planned n;
- catch a stated harm with >= 80 % power.

The whole guardrail set combined must have a false alarm <= 0.15. If the paper-best combined chance-fail is above 0.25, the batch stops.

**ctrl** means the pooled controls: A0 + A0r runs aggregated together.

**The four restated bars (code: `harness/wk109b_lib.py` `judge165`, constants `R165`):**

| # | Was (§9.2) | Restated (binding) | Harm it must catch |
|---|---|---|---|
| G3r | `hum` CPU own (a) and (b): HB Wilson upper <= pooled OFF + 3 pts | `hum` CPU own goal (a) (credited and scored by a CPU; the WK-164b definition): **HB share <= ctrl share + 2.5 pts**. (b) is reported only | own-goal share +5 pts |
| G5r | F <= max(A0, A0r) + 0.5 pts, per seat type | free-goal share F (§9.2 definition), **pooled over `hum` + `bot`: HB <= ctrl + 1.2 pts**. Per seat type reported only | F +2 pts |
| G1r-long | `bot` rallies > 45 s <= A0 + 2 (a count) | **rate per goal:** one-sided conditional binomial test of HB vs ctrl (given x + y long rallies, x ~ Bin(x + y, n_HB / (n_HB + n_ctrl)) under equal rates); **fail if p < 0.05** | long-rally rate x2 |
| G1r-lo | `hum` rally median >= min(8.0, A0 - 0.5), pooled and per block (noise rule) | pooled `hum`: **HB median >= min(8.0, ctrl median - 0.8 s)**. Per-block lower edge reported only | rally median -1.5 s |

The UPPER edges of G1 stay as frozen and binding: pooled <= min(20, A0 + 4); per `hum` block the same edge, through the noise rule.

**The planned n changes (pre-data, allowed: "fix n before data, keep the thresholds").** At the §11 layout (`hum` 5 / court, `bot` 4 /
court) the restated set still fails the rule:
- G5r false alarm 0.090;
- long-rally power 0.47;
- combined false alarm 0.20.

At `hum` 8 / `bot` 6, long-rally power is 0.65. At `hum` 8 / `bot` 8 it is 0.78. Raising that test's alpha to 0.10 would buy power,
but it breaks the 0.05 false-alarm limit (0.07-0.095), so alpha stays 0.05.

**Frozen layout:** per arm `hum` 8 runs per court (24) + `bot` 10 per court (60) = 84 runs; A0 / HB / A0r = **252 runs** (about 4.5-5 h at
-P 2). Seeds (fresh):
- A0 and HB: 711-718 (`hum`), 711-720 (`bot`);
- A0r: 741-748 / 741-750;
- smoke: 731.

Arms are analysed unpaired.

**Chance-fail at the frozen layout** (`harness/wk109b_cf165.py 8 10 300 220`; WK-230 OFF pool, three independent arms per (seats, court);
HB = OFF, or OFF moved by the paper predictions of §16.3):

| Scenario | P(any binding guardrail fails) | Largest contributors |
|---|---|---|
| **No change (false alarm)** | **0.093** (+ <= 0.01 for G6 guard / G8 super share, Part D) -> <= 0.15 ✓ | G1r-long 0.043, G1r-lo 0.023, G5 E `bot` 0.017 (as frozen), G5r 0.013, G3r 0.000 |
| **Paper best** (`hum` rally +1 s, goals/min x0.91 / x0.90) | **0.070** -> <= 0.25 ✓ | G5r 0.023, E 0.023, G1r-long 0.020 |
| Paper mid (+2 s, x0.85 / x0.80) | 0.167 | G1r-long 0.093: a real +2 s rally shift raises the long-rally rate, and the bar is meant to see that |
| Paper worst (+3 s, x0.78 / x0.70) | 0.47 | frozen G1 per-block upper edge (BOWL 0.18, CENTER 0.15), G1r-long 0.17 |

**Power against the stated harm** (each harm injected alone into a no-change HB arm):

| Bar | Harm | Power (P that the bar fails) |
|---|---|---|
| G3r | `hum` CPU own goal (a) +5 pts | 0.987 |
| G5r | F +2 pts, both seat types | 0.893 |
| G1r-long | `bot` long-rally rate x2 | 0.837 |
| G1r-lo | `hum` rally median -1.5 s | 0.953 |

No harm size was adjusted.

**Primaries:** M1-M6 had chance-fail 0.000 at the best case at 39 runs per arm (§16.3). With 84 runs per arm the sampling spread only
narrows.

**Decision rule §12 applies unchanged, with these bars.** Stats: `harness/wk109b_stats.py <raw> <smoke>`.

**Build:** rebuilt from HEAD right before the batch (`harness/rebuild.sh`, temporary index -> commit-tree -> archive). Its hash is in
`build/BUILD.txt` and in the result entry. Since `b5af691` only WK-244b landed: GameConfig comments and HerdLobby UI, no sim code.

### 16.6 A/B results (2026-11-22; bars applied exactly as frozen in §9 + §16.5, no post-hoc change). TWO BINDING FAILS: M1, G1r-long

**Run.**
- Build `01a94a4` = the tree of `410a7ff`, which includes WK-230b and WK-244c code, both OFF.
- 252 / 252 runs complete, 0 SCRIPT ERRORs, 0 stalls.
- Per arm: `hum` 24 runs (8 per court) and `bot` 60 runs (10 per court).
- Every run logged its arm's values (A0 / A0r: master OFF, touch mass 0.6; HB: `hb`, 500 / 1400 / 1.0), and `wk109_on` matched the arm
  in every stage.
- The batch ended 03:10; the wrapper was later reaped for low memory (no run lost).
- Stats: `harness/wk109b_stats.py raw smoke`; output in `tools/out/wk/WK-109b_data/summary.txt`.

**Primary bars (pooled `hum` + `bot`).**

| Bar | A0 | HB | A0r | Line | |
|---|---|---|---|---|---|
| **M1** normal >= 2300 | 47.8 % | **11.6 %** (`hum` 10.2, `bot` 12.9) | 47.4 % | < 10 % | **FAIL** |
| M2 median normal | 2233 | 1581 (`hum` 1501, `bot` 1652) | 2223 | 1300-1600 | pass |
| M3 POWER at 2800 +- 5 | - | 100 % (634 POWER touches) | - | >= 95 % | pass |
| M3 2800 / median | 1.25 | 1.771 | 1.26 | >= 1.75 | pass |
| M4 bad trail ticks | 0 | 0 | 0 | 0 | pass |
| M5 normal < 1200 | 16.1 % | 33.3 % | 16.1 % | >= 25 % | pass |
| M6 quartiles, Q4 / Q1 | 1.45 (`bot` Q3 = Q4 = 2400) | strict, 1.67 (`hum` 1265 / 1355 / 1553 / 2020, `bot` 1266 / 1460 / 1755 / 2134) | 1.48 | strict, >= 1.25 | pass |

**Guardrails.** Every one passes except G1r-long:

| Bar | A0 | HB | A0r | Line | |
|---|---|---|---|---|---|
| **G1r-long** `bot` rallies > 45 s per goal | 11 | **30 / 771 = 3.9 %** | 11 | ctrl 22 / 1947 = 1.1 %; one-sided p >= 0.05 | **FAIL** (p < 0.001; rate x3.4) |
| G1r-lo `hum` rally median | 7.64 | 8.58 | 7.66 | >= 6.86 | pass |
| G1 `hum` upper edge, pooled / per block | | 8.58; CENTER 10.26 / BOWL 9.20 / BOX 7.23 | | <= 11.64; 13.51 / 11.95 / 10.66 | pass |
| G2 goals/min `hum` / `bot` | 6.16 / 4.07 | 5.48 (0.89x) / 3.21 (0.79x) | 5.92 / 4.05 | >= 0.70x / >= 0.60x | pass |
| G3 `bot` CPU own (a) / (b) | 19.5 / 47.8 % | 15.4 / 49.0 % | 17.2 / 43.6 % | <= max + 5 pts | pass |
| G3r `hum` CPU own (a) | 4.2 % | 1.7 % | 2.5 % | <= ctrl 3.4 + 2.5 pts | pass |
| G4 restart max | 2.667 / 2.671 | same | same | <= 2.8 | pass |
| G5 before open / mouth ticks / E | 0 / 0 / 0.97, 0.98 | 0 / 0 / 0.90, 1.06 | 0 / 0 | 0 / 0 / <= 1.3 | pass |
| G5r F, both seat types | 4.21 % | 2.70 % | 4.42 % | <= ctrl 4.31 + 1.2 pts | pass |
| G6 stuck / underside / guard frames (`hum`; `bot`) | 10.8 / 12.8 / 323; 9.25 / 6.03 / 264 | 11.0 / 12.3 / 312; 9.21 / 5.83 / 245 | | <= 1.15x; +-25 % | pass |
| G7 human touches per stage / boost share | 21.2 / 74.0 % | 26.8 (+23 % vs ctrl) / 72.4 % | 22.3 / 73.1 % | >= 0.9x / +-5 pts | pass |
| G8 super-touch share `hum` / `bot` | 4.62 / 0.85 % | 4.39 / 0.90 % | 4.88 / 0.95 % | +-1 pp | pass |
| G9 Dropshot | | `wk109_on` false in every stage, touch mass 0.6 under `hb`; touch rows identical for the first 54 (seed divergence after that) | | | pass |
| G10 errors / incomplete; G11 parked (gates closed) | 0; 0 | 0; 0 | 0; 0 | 0 | pass |

**Reported.**
- Open-play parked episodes: 0 in every arm.
- Per court, `bot` goals/min HB / A0: CENTER 0.78, BOWL 0.72, BOX 0.82, HAMMER 0.83, MINEFIELD 0.83, SCRAPHEAP 0.75.
- `bot` rally medians rise +0.8 to +5.5 s; BOWL goes 11.1 -> 16.6 s.
- POWER (HB):
  - 634 POWER touches; 405 blunted (63.9 %);
  - post-blunt exit median 1883;
  - power-goal share 2.5 % of 1297 goals;
  - conversion 7.4 % (well under the 40 % flag);
  - starved share: humans 18.6 %, CPUs 9.1 %.
- From-rest HB touches follow §3.2: ps 240 -> 686, 740 -> 1173, 974 -> 1362, 1441 -> 1781.

**Predictions (§10).**
- P3:
  - M1 3-9 %: miss (11.6);
  - M2 1350-1550: miss (1581);
  - ratio >= 1.8: miss (1.77);
  - M5: hit;
  - M6: hit.
- P4:
  - `hum` rally +1-3 s: borderline (+0.93 vs ctrl);
  - `hum` goals/min 0.78-0.92x: hit (0.91);
  - `bot` 0.70-0.90x: hit (0.79).
- P5: miss. `bot` (b) rose (49.0 vs 45.7 ctrl); (a) fell 2.9 pts.
- P6:
  - blunted 50-62 %: miss (63.9);
  - conversion >= 12 %: miss (7.4);
  - power-goal share 2-5 %: hit.
- P7:
  - human touches +5-20 %: miss (+23 %);
  - super share: hit.
- P8: hit. P9: hit.

**Why M1 missed.** HEAD's touches exit harder than the Phase 0 replay of the 7005cf1 A2 population predicted:
- `bot` M2 1652 vs replay 1557; `hum` 1501 vs 1353;
- per seat type, M1 is 10.2 % (`hum`) vs 6.7 and 12.9 % (`bot`) vs 8.8.

**Why G1r-long failed.** It catches a real effect, not noise (its no-change false alarm was 0.043). A slower ball makes the all-CPU
rallies longer and lowers `bot` goals/min (0.79x), which pushes more rallies past 45 s.

**§12 reading (for the director; the default is NOT flipped).**
- Rule 3 applies: M1 failed, so keep OFF, with no knee continuation.
- G1r-long is not in rule 4's list. Rule 2 (too soft) does not apply: M1 fails, and M2 is at the high end of its band.
- The switch stays `GB_WK109B` (default OFF, code `4cef21d`). No R10 recording was made; it is gated on a pass.
