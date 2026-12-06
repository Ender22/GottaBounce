# WK-256c / WK-257 / WK-270: waits re-diagnosis after WK-256b (2026-12-07, game-designer)

**Inputs:** DECISIONS 2026-12-07 'WK-256b RULED' · `tools/out/wk/WK-256_data/` RESULTS.md, PREREG.txt, results_an256.txt, posthoc_output.txt,
checks/summary.txt · my spec `wk256_circuit_waits_2026-12-06.md` · GAME_ESSENCE · VISION · GAME_DESIGN §4.8 · FEEL_REFERENCE §1, §2.3, §3.1, §4 ·
`Player.gd` l.961-967 (air drift), `GravityField.gd`, `Tuning.gd` (air_drift_*, refund/WK-175 gate block, invariants #13/#15/#16) ·
`levels/black_hole_brawl.json`, `circuits.json` · wk190 spec §1.3/§3.2.
**Scope fence:** this doc only. Proposed DECISIONS lines are in §5. IDs marked "proposed" are for the director to assign.

---

## 0. TL;DR

| Item | Ruling |
|---|---|
| **WK-256c** (MAYHEM) | **New targeted lever: the LOCAL-FRAME AIR DRIFT fix (proposed WK-256d).** The cause is the gravity wells in *every* phase of a stage, not the 2-alive tail and not the circuit. The mechanism is a Pillar 2 / FEEL §1 defect: the air brake works in world-x, and inside a well it beats the horizontal pull. Single-arena rig is **primary** (it reproduces the problem with the right metric); the circuit rig is the **ship gate**. Bars are in §1.6. MAYHEM is **not** accepted as a tolerance miss. |
| **WK-257** (MEADOW) | **Real (replicated three times: 6.2 / 7.3 / 9.4 %), diffuse, and no lever yet.** The GRASSY EXPANSE lever is **withdrawn** (off-target). Next step is a decomposition from existing raw data (§2.2), with pre-set branches. **One gate defect found:** the `max ≤ 30` clause depends on n. It should become a rate, prospectively only (§2.3). MEADOW still misses on the n-invariant clauses, so the gate change doesn't rescue it. |
| **WK-270** (core refuel) | **Trampoline core: intended.** It refuels at exactly the flat trampoline rate. **Bumper floors (every round core + flat bumper tops): a probable economy defect.** Under the shipped WR gate set, a resting goat's 48 px kick-hops pay on every contact, about 40 fuel/s, which is above the 28.6/s drain. Invariant #15 exists to stop this, but it is dead under WR. It's verified by an eval check that has a pre-decided one-switch fix (§3). The WK-256b `tier: bumper` change on BHB is **withdrawn**. |

**What I got wrong in WK-256** (owned here so it isn't repeated):
1. **The escape model left out a controller.** I treated the brake as "drag". It isn't drag: it's a 1300 px/s² world-x controller that is stronger than every well.
2. **N2 / SP1 assumed the 2-alive tail (t2) was the binding term.** Waits are W3 + t2, and the well slows both.
3. **T-POGO's "≥ 30 fuel" bar was wrong.** Any flat trampoline floor trips it in 2 bounces. Its rationale (48 px < re-arm 60) was also wrong, because the re-arm isn't live for floors under WR.
4. **N1 used per-wait shares, which are clustered.** Its ±6 pp tolerance was tighter than the measured noise.
5. **GR5 was an absolute 8 s bar that was never calibrated on the HumanSim rig.**

---

## 1. WK-256c: MAYHEM

### 1.1 Why the escape model failed
- **What the brake does.** `Player.gd` l.961-967 runs `velocity.x = move_toward(vx, target_x, 1300·ac·dt)` on every airborne frame when the goat is
  not boosting, aiming or black-hole-pulled. **That includes hitstun** (intent is zeroed, so target_x = 0).
- **Why it beats the pull.** In a radial well the horizontal pull is at most g = 850-1100 px/s². The brake is 1300.
  - Once a non-boosting goat settles, its vx locks to its drift target (0 or ±340 px/s).
  - **The well has no horizontal effect on a goat that isn't thrusting.** It acts only vertically.
- **Consequence 1: the hang.** A no-input goat level with the core hangs motionless in mid-air beside it. T-ESC 0° and 180° ended `TIME` at 764-830 px
  from centre on every build. Under a gravity field, that's an airborne "standing" spot off any surface: **a Pillar 2 violation** ("no standing,
  no camping, ever").
- **Consequence 2: the escape check.** Only launches along the vertical axis get the √(2g(R−r)) budget. Every other heading is braked to a stop
  (45° reach 1041-1243 px vs radius 1500-1600). Build G could not fix this with g, and couldn't have: 1/8 on every literal run, 8/8 with the brake
  held off.
- **This breaks a written rule.** FEEL §1: "All 'down'-relative math (bounce launch, min-bounce, **drift**) is really **along the local gravity
  vector**". GAME_DESIGN §4.8: the no-standing rule "generalizes cleanly" to wells. The game does neither for drift.
- **D6 shows the kill shape it leaves.** Side kills are 6/90 (BHB A), 5/90 (GG A) and 7/90 (MP A) of stage-ending KOs. The wells kill almost only
  along the vertical (top / void).

### 1.2 Why 18.6 s didn't replicate, and what the cause actually is
- **18.6 s was a selected outlier.** It came from n 7, and it's the sample that started the item, so regression to the mean was expected.
- **In-circuit n-9 medians are noise.** They swing ±5 s in opposite directions between arms: A 12.9 in-circuit vs 7.74 single-arena; G 4.4
  in-circuit vs 9.54 single-arena.
- **There's no need for a circuit mechanism.** QA ask Q6 rules out circuit-only state cheaply.
- **The 2-alive tail was the wrong lens.** A first ghost's wait is F = stage end − first KO = W3 + t2. On the wells **W3 alone** is p90
  14.5-20.3 s (Build A). That is already past the 15 s line before any tail starts. GR5 failed on Build A too, and that's the actual finding: the
  wells are slow in the 3-alive middle as well.
- **The single-arena rig reproduces the waits problem.** MOON PIT human waits > 15 s were **24.5 % / 31.0 %** on the rig, against 27-69 %
  per gravity arena in-circuit. So the rig is valid; only the t2 metric wasn't.
- **The concentration replicated three times:**
  - WK-206: 18/21 long waits from the three wells.
  - WK-256b rig B arm A: 16/25 (11 BHB + 3 MP + 2 GG), from 35 of 238 waits.
  - Arm G: 10/16, from 30 of 223 waits.
  - **Without the wells, MAYHEM's > 15 s share is 9/203 = 4.4 % (A) and 6/193 = 3.1 % (G), inside the 5 % clause.**
- **Ruling: the cause is the wells, in every phase.** It isn't the circuit, it isn't 3-alive phases in general, and it isn't the duel alone. A
  concentrated cause gets a lever, not a tolerance.
- **What WK-256b's D rows refute.** D1 dry-finish is 52-68 % on wells against 60 % on MEADOW, so "dry goats falling out of orbits" is the
  game-wide norm, not a well signature. D2 super-last is higher on the wells (65-74 % vs 55-61 %). My WK-256 §1.3 reading is withdrawn.

### 1.3 Is GR5's ≤ 8 s reachable?
- **It's unknown on this rig even for flat arenas.** The 8 s comes from WK-190's p90 of 6.7 s, measured on CD6's 37 stages on a different rig.
- **QA ask Q1 settles it from existing raw data**, using the flat MAYHEM stages of rig B and MEADOW rig C. Pre-set reading:

| Q1 result | Reading |
|---|---|
| Flat W3 p90 ≤ 8 s | The bar is reachable and the wells carry a real middle stall |
| Flat W3 p90 > 8 s | The absolute bar is a rig mismatch. WK-190's W3 detector gets re-calibrated **prospectively** to "same-rig flat p90 + 2 s" (director call) |

- **Either way, WK-256b's GR5 stays FAIL** (no post-hoc pass).
- **WK-256d avoids the question.** Its W3 bar is relative to OFF and to an in-batch flat control.

### 1.4 The lever (proposed WK-256d): local-frame air drift
- **Player fantasy:**
  > *"On Moon Pit I clobber Ziggy sideways, and the moon's pull doesn't catch him. He sails out past the ring. And if I whiff and drift beside the
  > moon, I fall into it and bounce instead of freezing in space like I hit glass."*
- **Mechanic (one rule, everywhere):**
  - Air drift, both steer and brake, acts on the velocity component **perpendicular to local gravity**: t̂ = (ĝ.y, −ĝ.x), so ĝ = down gives
    t̂ = +x.
  - Steering is the screen-relative stick projected on t̂: `target_t = air_drift_max_speed·ac·clamp(aim·t̂, −1, 1)`.
  - The component along gravity is never touched, exactly as on flat ground, where the vertical is never braked.
  - **Where `GravityField` returns the default down vector** (every flat arena, and outside a well's radius), **the existing world-x line runs
    unchanged.**
  - Tuning switch `drift_local_frame` (default false = HEAD). There are no new feel numbers: air_drift_accel 1300 and max 340 are kept.
- **Core verbs exercised:**
  - SUPER-SMASH: kill directions go from about the vertical axis to 360° of radial launches.
  - RECOVER: a weak hit falls back to the core and bounces, which is the well's version of landing on a floor. The rim gets riskier.
  - BOUNCE and FLY: unchanged.
- **Edge cases:**
  - **Hitstun:** the brake still runs, tangentially. FEEL §4's "ring-out comes from velocity" now holds radially.
  - **Rim crossing:** the braked component switches between frames. Velocity is continuous, so no blend is needed (GravityField has no blend band).
  - **Super aim, `_pulled` and the Black Hole powerup:** unchanged.
  - **Bots:** InputBot's world-x drift models (l.632, l.2132) must use the same frame, or well bots will mis-predict. That's the programmer's
    call; GR4 watches it.
  - **Scope:** all 5 brawl gravity levels (incl. singularity, twin_moons) and **all 8 Trials `g6_*` courses** change. Pillar 5 means one rule,
    so GR8 guards Trials.
  - **Pushback kept:** no hitstun-brake exemption (a global lethality change, a separate question), no g edits in this step, no timer, and no
    change to the SD trigger.

### 1.5 Pre-data checks (eval, before any batch)

| Check | Method | Bar |
|---|---|---|
| **T-FLAT** | ON on cart_chaos and grassy_expanse, 1 stage each, with a telemetry counter of frames that took the local-frame branch | **Counter = 0** (the flat code path is untouched). Fail = stop |
| **T-HANG** | OFF and ON on HEAD BHB / GG / MP. A 0-fuel goat with no input, velocity 0, placed at 8 headings × 2 radii (core surface + 400, rim − 200), 10 s. Hang = airborne, not aiming, \|v\| < 30 px/s for ≥ 0.5 s | **ON: 0/48 on each arena.** Expected OFF ≥ 4/48 (the 0° and 180° cases). 30 px/s is ~0.27 H/s, visually still. Under ≥ 850 px/s² a real apex spends < 0.07 s below 30 px/s, so 0.5 s is 7× margin |
| **T-ESC2** (info) | WK-256b's T-ESC V1 literal on HEAD wells, ON, at 1650 and 1870 px/s | Expected at 1650: MP 7/8 cross + 1 bound, GG 0-7/8 (v_esc 1661, marginal), BHB 0-1/8 (v_esc 1804). At 1870 (the typical landed smash, T-ESC0): all three ≥ 7/8. Feeds ladder step 2 only |

### 1.6 Batch (proposed WK-256d-b; QA freezes it into a PREREG before data)

**Builds.** A = HEAD. ON = HEAD + `drift_local_frame = true`, with **no level edits**: HEAD JSONs, BHB keeps its trampoline core.

**Rigs.** Fresh seeds; QA collision-greps them as in WK-256b. No top-ups. Retry once.

| Rig | Setup | Seeds | Size | Role |
|---|---|---|---|---|
| **A2** | Single-arena hum rig (WK-206 harness). Arenas BHB, GG, MP and the flat control **cart_chaos** (MAYHEM tier 2). `stages=15`, arms OFF and ON | 25801-25808 per arena per arm | 64 jobs / 960 stages | **Primary (mechanism)** |
| **B2** | `circuit=mayhem_mile stages=14`, arms OFF and ON | 25811-25830 per arm | 40 jobs / 560 stages, ~460 waits per arm | **Ship gate** |

**Metrics** (stage-level where possible; per-wait shares are clustered):

| Metric | Definition |
|---|---|
| **F** | `length_s − e1`, per stage with ≥ 1 KO |
| **W3** | `e2 − e1` |
| **K3** | Share of landed smashes (`round_stats[].smashes`) whose victim dies within 3 s. This is the direct "well eats the hit" number |
| **Hang** | `air_hang_secs` per bot-stage, using the T-HANG definition (scratch counter in the harness) |
| Others | Waits, D1-D6 and motion health as WK-256b |

**Bars** (set now; "wells" = BHB + GG + MP pooled, rig A2):

| ID | Bar |
|---|---|
| **P1** | Wells P(F > 15 s): ON < OFF, one-sided Fisher **p < 0.05**, **and** ON ≤ 0.7 × OFF |
| **P2** | Wells W3 p90: ON ≤ OFF − 2.0 s |
| **P3** | Rig B2 ON, MAYHEM inside the WK-190 gate: median ≤ 6, p90 ≤ 13, > 15 s ≤ 5 %. Max clause: as G-1 (§2.3) if adopted before the batch, else ≤ 30 with WK-256's single-wait-≤ 35 exception |
| **N1** | Control OFF vs ON: \|Δ P(F > 15)\| ≤ 10 pp (binomial 95 % at n 120 / arm, p ≈ 0.2), \|Δ W3 p90\| ≤ 3 s, \|Δ t2 median\| ≤ 2.5 s |
| **N2** | Wells OFF P(F > 15) ≥ control OFF + 10 pp (the problem exists on this rig) |
| **n** | ≥ 100 stages per arena-arm (A2); ≥ 400 waits per arm (B2) |
| **GR1** | Human self-KO share, wells: ON − OFF ≤ +6 pp |
| **GR2** | Uncredited human top ring-outs < 4 s ≤ 8 % per well arena, and ≤ OFF + 4 pp |
| **GR3** | Credited share of stage-ending KOs, wells: ON ≥ OFF − 5 pp |
| **GR4** | CPU stuck_secs ON ≤ 1.5 × OFF and ≤ 0.10; well_pinned ≤ 0.01; no new blocked_ascent stage; **air_hang_secs ON ≤ 0.01 per bot-stage on every arena** |
| **GR5′** | No well arena's W3 p90 rises ON vs OFF by > 1 s |
| **GR6** | 0 SCRIPT ERRORs, hangs, incomplete runs |
| **GR7** | **Rendered and watched**: one recording per well arena, ON, bots 3/3/3/3. Pass if all of these are seen: (a) no goat hangs in mid-air; (b) goats knocked beside a core visibly curve into it; (c) ≥ 1 sideways smash-out from inside a well; (d) island hops still need boost. Plus a one-line felt verdict |
| **GR8** | Trials `g6_*`: every course's gold route / medal check (QA's existing Trials validation) passes ON on all 8. Rendered look at g6_orbit_ring and g6_slingshot. A broken course is re-authored by the level-designer before ship |

**Predictions** (pre-data):

| ID | Prediction |
|---|---|
| SP1 | Wells P(F > 15): OFF 30-45 %, ON 15-28 % |
| SP2 | Wells W3 p90: OFF 14-20 s, ON 9-14 s |
| SP3 | Control: P(F > 15) 8-20 %, W3 p90 7-11 s |
| SP4 | MAYHEM ON: median 3.7-4.5, p90 11.5-13.5, > 15 s 4-7 %; the wells' share of long waits ≤ 45 % |
| SP5 | GR1 Δ −1 to +5 pp; well side-edge (L + R) share of stage-ending KOs OFF ≤ 8 %, ON 15-30 %; K3 wells ON ≥ OFF + 5 pp |
| Forecast | R1 25 %, R2 35 %, R3 20 %, R4 10 %, R5 / R-NOISE 10 % |

**Decision table:**

| Row | Condition | Ruling |
|---|---|---|
| **R1** | All checks, P1-P3, N, n, GR pass | Ship ON. WK-256 closes |
| **R2** | All pass except P3 | **Ship ON** (it fixes a defect). WK-256 goes to **ladder step 2**: re-derive the escape rule under ON from T-ESC2, then a g edit on any arena that fails it at 1650 (likely BHB only), with its own small A2-only A/B on the ON base |
| **R3** | T-FLAT, T-HANG, GR pass; P1 or P2 fails | **Ship ON as the Pillar 2 / FEEL §1 fix only.** The drift frame isn't the waits cause. WK-256 goes back to the designer (old step 3, a per-arena showdown_delay, or a ruled well exception) |
| **R4** | Any GR1-GR5′ or GR8 fails | No ship. The designer re-rules from the per-death split |
| **R-NOISE** | N2 fails | The rig shows no well excess. Ship per the R3 terms; WK-256 is judged on rig B2's OFF concentration |
| **R5** | T-FLAT, N1, n or GR6 fails | Fix or resize (+4 seeds per arena-arm) and re-queue |

**Order:** this runs before any WK-270 build change (§3), so its base is fixed. One lever per step (FEEL §0).

---

## 2. WK-257: MEADOW MILE

### 2.1 Ruling
- **It's a real effect.** Three samples are all over 5 %: WK-206 6.2 % (n 325), WK-206 OFF 7.3 %, WK-256b 9.42 % (n 308). It's diffuse: the worst arena
  holds 17 %, and GRASSY EXPANSE has 0. Every arena's tail median is ≤ 5.7 s.
- **So the long waits are not long duels.** They are early first deaths × normal-length stages. **No level lever until §2.2 says which.**
- **The GRASSY EXPANSE side-blast lever is withdrawn.** P3 stays, ranked below WK-256d.
- **Why it matters for the fantasy:** MEADOW is the onboarding circuit. First-time humans die first most often, so they are the ones who wait.

### 2.2 Diagnosis path (QA, from existing raw data: rig C + WK-206 MEADOW, with WK-206 SCRAPWORKS / FOUNDRY as the inside-gate reference)
- **M1:** for every wait > 15 s, report the death time t_d, the cause (credited / self-KO / hazard / void), stage length L, W3 and t2. Then report
  the shares with t_d < 5 s and with L > 25 s.
- **M2:** stage-level P(e1 < 5 s) and P(L > 25 s) per circuit.
- **M3:** human self-KO share of deaths at < 5 s, per circuit.
- **Pre-set branches:**

| Condition | Ruling |
|---|---|
| ≥ 50 % of long waits have t_d < 5 s, **and** MEADOW P(e1 < 5) ≥ reference + 5 pp | **Opening-death item**: spawns / GO exits, fold into WK-NEW-b. Lever spec after that |
| ≥ 50 % come from L > 25 s stages, **and** MEADOW P(L > 25) ≥ reference + 5 pp | **Pacing item.** Rank arenas by stage-level P(L > 25), pooling both runs (~20 stages each). Spec a lever only for a family holding ≥ 40 % |
| Neither | **Format-normal on this rig.** DEFER to the gate review (§2.3); no level lever |

### 2.3 Is the WK-190 gate the problem at HumanSim scale? (prospective only)
- **The `max ≤ 30 s` clause: yes.**
  - It was set at n 62, where it bounds P(> 30 s) at about 1/62.
  - A sample max grows with n. At n 300, a true 1 % rate gives P(max > 30) = 1 − 0.99³⁰⁰ ≈ **95 %**.
  - So it fails almost surely at batch scale for distributions WK-190 itself accepted.
  - **Proposal G-1:** for n ≥ 150, replace it with **P(wait > 30 s) ≤ 1.5 %**. It applies to future batches only.
  - WK-256b's verdicts stand. MEADOW still fails p90 (14.36) and > 15 s (9.42 %), which are n-invariant, so G-1 doesn't rescue it.
- **Median, p90 and > 15 s: no defect.**
  - They are rates, unbiased in n.
  - They are attainable on HumanSim: SCRAPWORKS 4.8 % and FOUNDRY 4.1 % are inside.
  - The 15 s line stays, because that's where a ghost's third puff is spent (WK-256 §1.5).
- **Noise note for future specs:** per-wait shares are clustered. MOON PIT, run as two identical arms, differed by 6.5 pp at n ~145. Noise checks
  should use stage-level metrics (F) with binomial tolerances.

---

## 3. WK-270: gravity-core refuel

### 3.1 Ruling
- **Refuelling by bouncing on a core is the design.** Floors pay (FEEL §3.1, "only contact with a bounce surface adds fuel"), and GAME_DESIGN
  §4.8 says the bounce-fuel loop "generalizes cleanly" to wells. The core is the floor that's under you from every side.
- **Trampoline core: intended, no change.** BHB's trampoline core reaches 100 in 6.25 s from 0 (7 hops in 10 s), about 16-17 fuel/s. That is
  invariant #16's "natural trampoline income" (17.2/s), the same as any flat trampoline floor. **The WK-256b `"tier": "bumper"` change is
  withdrawn.** It came from my mis-set ≥ 30 bar, and it confounds Build G's BHB result (g and tier changed together).
- **Bumper floors: a probable defect (fuel pump), and not core-specific.**
  - The shipped gate set is WR (`wk175_gate_set` 1), and under WR, **FLOOR faces always pay** (`Tuning.gate_rules`). Every round core is
    FLOOR-class.
  - A resting goat decays to the 48 px kick floor (`bumper_min_rebound_height`) and pays 20 on every kick. MOON PIT gave 20 hops in 10 s, about
    40 fuel/s.
  - That is **above `normal_boost_drain()` 28.6** and more than 2× natural trampoline income.
  - **Invariant #15** ("kick hops never pay twice by distance") exists to stop exactly this, but it is live only in WS / FULL.
  - Flat bumper block tops are the same class, so they should pump too: kick floor at flat g ≈ 0.4 s per hop.
  - **Why this is a Pillar 2 issue:** the safest, most central spot becomes a 2-second full-tank station. That's a perch, and it un-dries a
    goat faster than anything else in the game.

### 3.2 Check, with the fix pre-decided (proposed WK-270a; eval only, HEAD)
- **T-POGO2:** a 0-fuel goat with no input on each core (BHB trampoline, GG, MP), plus two flat controls: a trampoline floor (grassy_expanse)
  and a bumper block top (bumper_gauntlet).
  1. Drop it from 200 px and log the time to 100.
  2. At t = 10 s set fuel to 0, and read fuel at t = 20 s. That gives the **rest income** in fuel/s after the bounce has decayed.
- **Defect confirmed if** any bumper floor's rest income is **> 28.6 fuel/s**. If none is, WK-270 closes as intended (DECISIONS line) with no change.
- **Pre-decided fix if confirmed:**
  - A Tuning.gd switch, `wr_bumper_floor_rearm` (default false). When true, and WR is effective, FLOOR-class **bumper** faces use the WK-135
    tier rules: re-arm max(`refund_rearm_min_px` 60, 0.9 × launch h), plus the `refund_rearm_timeout` 1.5 s valve.
  - That's one branch in `Tuning.gate_rules()`. Tier floors and walls are untouched, and Sports is out of scope (`wk175_gate_modes` = brawl).
- **Fix verification:**

| Kind | Requirement |
|---|---|
| Eval | T-POGO2 ON: rest income on every bumper floor ≤ 17.2 fuel/s (expected 13.3, invariant #16). Real arcs still pay: a 200 px drop pays on every hop ≥ 67 px (about 4-5 hops). Trampoline core and floor numbers are identical OFF vs ON |
| Headless A/B (after WK-256d-b) | SCRAPWORKS + MAYHEM circuits, OFF vs ON, 6 fresh seeds each. Human starved share (WK-135 metric) Δ ≤ +3 pp; CPU stuck_secs ≤ 1.5 × OFF; well_pinned ≤ 0.01; MAYHEM > 15 s wait share Δ ≤ +2 pp |
| Rendered | One look at BUMPER GAUNTLET and MOON PIT: a resting goat on a bumper visibly earns fuel slowly, and nobody parks on the core |

---

## 4. QA asks (numbers not in the written outputs; all but Q8 come from existing WK-256b / WK-206 raw data, no new runs)

| ID | Ask |
|---|---|
| **Q1** | W3 p90 and stage-level P(F > 15) for: rig B non-gravity MAYHEM stages (A + G pooled, since the flat arenas are identical), each gravity arena on rig B, rig A MOON PIT (A + G), and rig C MEADOW. This calibrates §1.3 |
| **Q2** | MAYHEM rig B A and G **p90 and max with the three wells removed** (> 15 s share is already 4.4 % / 3.1 % by subtraction) |
| **Q3** | K3 (smash → victim KO within 3 s) per rig A arena-arm and for rig B wells vs non-wells. Expected: wells lower |
| **Q4** | Rig A wells: share of stage-ending KOs per D6 edge vs the victim's angle from the core at the last smash (is the vertical-only kill shape real in play?) |
| **Q5** | MEADOW M1-M3 (§2.2) |
| **Q6** | Code read: any per-stage state in circuit runs that the single-arena rig lacks (CPU level ramp, score handicaps, MATCH POINT effects, tier-sorted stage index). One paragraph |
| **Q7** | Count of MEADOW rig C waits > 30 s (info for G-1) |
| **Q8** | T-POGO2 (§3.2), eval |

---

## 5. Proposed DECISIONS lines (for the director)

1. "WK-256c RULED:
   - MAYHEM's long waits are the gravity wells in every phase: W3 p90 14.5-20 s; 3 samples put 62-86 % of long waits there; the non-well
     remainder is 3.1-4.4 %.
   - The cause is the world-x air brake (1300 > the wells' 850-1100). It makes wells non-lethal sideways and lets a goat hang in mid-air (a
     Pillar 2 / FEEL §1 defect).
   - Lever WK-256d: drift in the local-gravity frame (Tuning `drift_local_frame`); flat arenas untouched.
   - Decided by WK-256d-b: rig A2 (wells + cart_chaos control) primary; MAYHEM circuit is the gate.
   - The ON switch ships on the defect rows (R2 / R3) even if the waits gate misses.
   - WK-256's g edits are shelved to ladder step 2; the T-POGO tier change is withdrawn."
2. "WK-257: real but diffuse (6.2 / 7.3 / 9.4 %). GRASSY EXPANSE lever withdrawn. QA decomposition M1-M3 picks the branch: opening deaths
   (-> WK-NEW-b), pacing, or format-normal (-> gate review)."
3. "WK-190 gate G-1 (prospective, n ≥ 150): max ≤ 30 s becomes P(wait > 30 s) ≤ 1.5 %. Median / p90 / > 15 s are unchanged. No past verdict
   changes."
4. "WK-270: the trampoline core is intended (natural trampoline income). Bumper-floor kick-pogo under WR is checked by T-POGO2; if rest income
   is > 28.6/s, ship `wr_bumper_floor_rearm` (invariant #15 for bumper floors) after its A/B."

---

## § WK-256d-b bars re-set (2026-12-07)

**This is the final, freeze-ready bar list.** It replaces the §1.6 bars and predictions, and the §3.2 "Eval" verification row. §1.6's builds,
rigs, seeds, metric definitions, decision rows and run order are unchanged.
- **Timing:** pre-data and prospective. No ON data exists.
- **Inputs:** `tools/out/wk/WK-256c_data/ANSWERS.md` and `an256c_extra_output.txt` (E3 bootstrap); DECISIONS 2026-12-07 'WK-256c QA ANSWERS
  RULED' (7d16c90).
- **Rule (WK-109b):**
  - Each guardrail's false-alarm chance on a no-change arm must be ≤ 0.05 at the planned n.
  - The combined chance for the whole set must be ≤ 0.15.
  - Each guardrail must catch a stated harm with ≥ 80 % power.
  - Rates replace raw counts.
  - Primary bars state their power.

### A. What changed and why

| Old bar | What the QA numbers show | New form |
|---|---|---|
| **P2**: W3 p90 ON ≤ OFF − 2 s | Passes by chance **22.6 %** of the time; the pooled null spread is ±4.9 s (E3) | Rate test on the share of stages with W3 > 8 s (S8) |
| **GR5′**: no well arena's W3 p90 rises > 1 s | False-fails **74 %** of the time; the per-arena null spread is ±5.2 to ±8.6 s. MOON PIT's two identical arms already differ by 2.8 s | Per-arena S8 harm test |
| **GR2**: ≤ 8 % absolute per arena | GG's own baseline is 6.3-7.4 % (WK-256b). At 360 human starts the absolute clause would false-fail about 1 time in 3 | Relative harm test, pooled and per arena. The absolute clause is dropped |
| **GR3**: ≥ OFF − 5 pp | About 0.03 chance-fail at 360 stage-ends, which is most of a guardrail's budget | ≥ OFF − 6 pp |
| **GR4**: "no new blocked_ascent stage" per arena | A raw count. 0 of 540 rig A bot-stages were flagged, but at an unobserved rate up to 0.5 % it false-fails up to about 25 % across three arenas | A rate, pooled |
| **GR4**: stuck ratio 1.5× | MOON PIT's identical arms already read 1.24× at n 90 | Threshold taken from the resampled null |
| **SP3**: control W3 p90 7-11 s | Every flat sample is 4.1-6.8 s | 4.5-7.5 s |
| **N1, N2, P1** | N1's chance rates are 0.3 % / 0 % / 0.1 %. N2's baseline is 40 % (wells) vs about 6 % (flat) | Unchanged |

**Why 8 s for S8.** S8 = the share of stages (all have ≥ 2 KOs on rig A) with W3 = e2 − e1 > 8.0 s.
- 8 s is WK-190's W3 line.
- Flat W3 p90 is 4.1-6.8 s in every sample (Q1), and the wells' is 11.5-20.3 s, so 8 s separates the two populations.
- A rate also gives each stage one binomial vote.

**Planning baselines (HEAD = OFF, from Q1):**
- Wells P(F > 15) = **40.0 %** (n 270).
- Wells S8 isn't in ANSWERS. **Planning value: 25 %**, interpolated between the W3 median of 3.2 s and the p90 of 16.4 s. QA computes the exact
  value pre-freeze (§C step 1).

### B. Final bar list

Design: n = 120 stages per arena-arm (A2: 8 seeds × 15 stages), 360 pooled across the wells; about 460 waits per arm on B2. "Chance" means
chance-fail for a guardrail, or chance-pass for a primary, when ON = OFF. Analytic estimates; the human-level rates use a design effect of 1.3.

**Primary bars**

| ID | Bar | Chance-pass | Power |
|---|---|---|---|
| **P1** | Wells P(F > 15): ON < OFF, one-sided Fisher **p < 0.05**, **and** ON ≤ **0.70 × OFF** | ≤ 0.001 (the ratio clause needs a 12 pp drop; null SE is 3.7 pp) | 0.98 at 40 → 22 % (SP1 midpoint); 0.92 at 40 → 24 %; 0.75 at 40 → 26 % |
| **P2** | Wells S8: ON < OFF, one-sided Fisher **p < 0.05**, **and** ON ≤ **0.75 × OFF** | ≈ 0.025 | At the 25 % planning value: ≈ 0.98 at 25 → 14 % (SP2 midpoint); ≈ 0.9 at 25 → 15 %; ≈ 0.75 at a one-third cut (25 → 16.7 %) |
| **P3** | B2 ON: MAYHEM inside the WK-190 gate with G-1 (ruled): median ≤ 6, p90 ≤ 13, > 15 s ≤ 5 %, P(wait > 30 s) ≤ 1.5 %. **This is the close-out gate, not a ship bar (row R2).** | n/a | **Low, by arithmetic.** Non-well waits sit at 3.1-4.4 % (Q2), and wells are about 15 % of waits. So the wells' per-wait > 15 s share must fall from 33-46 % to about 12 %. Predicted pass ≈ 25 % |

**Validity checks** (unchanged)

| ID | Check | Chance |
|---|---|---|
| **N1** | Control OFF vs ON: \|Δ P(F > 15)\| ≤ 10 pp, \|Δ W3 p90\| ≤ 3 s, \|Δ t2 median\| ≤ 2.5 s | Null: 0.1 % / 0.3 % / 0.0 % (E3b) |
| **N2** | Wells OFF P(F > 15) ≥ control OFF + 10 pp | ≈ 0 (baseline 40 % vs 2.6-6.7 % flat) |
| **n** | ≥ 100 stages per arena-arm; ≥ 400 waits per arm (B2) | n/a |

**Guardrails** (ON vs OFF, rig A2)

| ID | Bar | Chance-fail | Stated harm → power |
|---|---|---|---|
| **GR1** | Human self-KO share of human deaths, wells pooled: ON − OFF ≤ **+6 pp** (about 880 deaths per arm, base 21 %) | 0.004 | +8 pp → 0.80 |
| **GR2** | Uncredited human top ring-outs < 4 s per human stage start (1080 per arm pooled, 360 per arena): pooled ON − OFF ≤ **+3 pp**, **and** each well arena ON − OFF ≤ **+6 pp** | 0.003 pooled + 3 × 0.004 per arena | Pooled +4 pp → ≈ 0.8; one arena +9 pp → 0.87 |
| **GR3** | Credited share of stage-ending KOs, wells pooled: ON ≥ OFF − **6 pp** (360 per arm, base 85 %) | 0.012 | −9 pp → 0.85 |
| **GR4a** | CPU stuck_secs per bot-stage, wells pooled: ON ≤ OFF × R **and** ≤ 0.10, where R = max(1.5, the 99th percentile of the null ON/OFF ratio from resampling rig A Build A bot-stages at 360 per arm), fixed pre-freeze | ≤ 0.01 by construction | ×2 stuck time; QA states the power pre-freeze |
| **GR4b** | well_pinned_secs ≤ 0.01 per bot-stage (base 0.0008-0.0024) | ≈ 0 | A 4× rise over the worst baseline |
| **GR4c** | Rate of blocked_ascent-flagged bot-stages, wells pooled: ON − OFF ≤ **+1.5 pp** (about 6 stages in 360) | ≤ 0.004, even at a true base rate of 0.55 % | A new pathology in ≥ 3 % of bot-stages → > 0.9 |
| **GR5′** | Per well arena S8: ON − OFF ≤ **+14 pp** (120 stages per arm) | ≤ 0.013 per arena at a base of 20-40 %; ≤ 0.035 for all three | One arena +20 pp (its middle stall about doubles) → ≈ 0.83 at a base of 30 % |
| **GR6** | 0 SCRIPT ERRORs, hangs or incomplete runs | Deterministic | n/a |
| **GR7** | Rendered and watched, as §1.6. DECISIONS also requires the rendered feel check and CD look before ON | Judgment, not counted | n/a |
| **GR8** | Trials `g6_*` check as §1.6. QA runs it on OFF first; any course that fails on OFF is reported and left out of the bar | ≈ 0 | n/a |

- **Combined chance-fail** (union bound): GR1 0.004 + GR2 0.015 + GR3 0.012 + GR4a 0.01 + GR4c 0.004 + GR5′ 0.035 = **≈ 0.08** (≤ 0.15).

**Defect targets** (expected OFF ≠ ON; not in the chance set):
- T-FLAT and T-HANG, as in §1.5.
- **GR4d:** `air_hang_secs` ON ≤ 0.01 per bot-stage on every arena.

### C. Pre-freeze procedure (QA; existing data only; output committed into the PREREG)

1. **Exact OFF baselines** from rig A Build A raw:
   - wells S8, pooled and per arena;
   - the pooled human-start top-ring-out rate, MOON PIT included;
   - GR4a's R.
2. **Re-run the E3 bootstrap** (`an256c_extra.py`: n 120 per arena-arm, 4000 pairs) with these bars. Report:
   - each bar's chance rate and their union;
   - each guardrail's power at its stated harm, by injecting the harm into the resampled ON arm;
   - P1 and P2 power at the effects in the table.
3. **Stop rules**, applied before the freeze and never after it:
   - A guardrail over 0.05: widen it to its null 1 % point and re-state its power.
   - The set over 0.15: widen the largest contributors until it's ≤ 0.15.
   - P2's power at 25 → 15 % is below 0.8, or any widened guardrail's power at its stated harm is below 0.8: add **4 seeds per arena-arm
     (25841-25844)**, collision-grepped.

### D. Seeds and n
- **Seeds are unchanged:** A2 25801-25808, B2 25811-25830.
- **n is unchanged** unless the §C stop rule fires. The primary bars are powered at 360 per arm; only the per-arena guardrails are near their
  limit.

### E. Telemetry addition (the scratch recorder only)

Add these fields to each entry in `round_stats[].smashes`, at the smash frame:
- `victim_pos`
- `attacker_pos`
- the active gravity_source centre (null if the victim is outside every radius)

Derived core-relative class of each launch (angle between the launch vector and core → victim):
- radial-out: < 45°
- tangential: 45-135°
- inward: > 135°
- flat: outside any well

These feed the info rows below. They are not bars.

| ID | Info row |
|---|---|
| **I1** | K3 by core-relative class, per arm, wells pooled |
| **I2** | Stage-ending KO edge by the class of the victim's last smash |
| **I3** | Q4's world-frame side-heading K3, for continuity |

### F. Predictions (re-set; written before data)

| ID | Prediction |
|---|---|
| SP1 | Wells P(F > 15): OFF 35-45 % (HEAD measured 40 %), ON 15-28 % |
| SP2 | Wells S8: OFF 20-30 %, ON 10-18 % |
| SP3 | Control (cart_chaos): W3 p90 4.5-7.5 s, P(F > 15) 2-12 % |
| SP4 | MAYHEM ON: median 3.6-4.3, p90 11.5-14, > 15 s 5-8 %; P3 passes ≈ 25 % |
| SP5 | GR1 Δ −1 to +5 pp; well side-edge (L + R) share of stage-ending KOs: OFF ≤ 8 %, ON 15-30 %; pooled wells K3 ON ≥ OFF + 3 pp (noise about ±4 pp) |
| SP6 (I1) | Radial-out K3 for non-vertical launches: OFF ≤ 40 %, ON ≥ OFF + 10 pp. Tangential K3 changes by < 5 pp |
| Forecast | R1 15 %, R2 40 %, R3 25 %, R4 10 %, R5 / R-NOISE 10 % |

### G. WK-270 verification, re-set (DECISIONS: pump confirmed)

This replaces the §3.2 "Eval" row.
- **Method:** T-POGO2 using Q8's **uncapped** method: per-tick income with banking, cross-checked against the `wk128` refund counters. The
  literal "fuel at 20 s" caps at 10/s, so it would pass trivially.
- **Spots:**
  - **MOON PIT top, the core-platform "sandwich"** (40.7/s on HEAD);
  - MOON PIT bottom pole;
  - GRAVITY GAUNTLET top and bottom;
  - BUMPER GAUNTLET block tops (160 px and 140 px);
  - singularity core.
  - Controls: BHB trampoline core and GRASSY EXPANSE floor.
- **Bar for the switch ON:**
  - Rest income ≤ **17.2 fuel/s** at **every** bumper spot, **including the MOON PIT top**.
  - Trampoline spots identical OFF vs ON (±0.5/s).
  - A 200 px drop still pays on each hop of at least 67 px.
- **Pre-decided if only the MOON PIT top still pays > 17.2/s:**
  - The switch still goes to its A/B.
  - The sandwich becomes a level item, because it's also a head-bang spot at the arena's centre.
  - The level-designer raises MOON PIT's top platform (now 260 px above the core) until no rest hop off the core touches its underside. It's
    re-verified with the same drop.
- **Trials:** gates are brawl-only (WK-175c), so g6 bumper floors (predicted 33-34/s) are out of scope. Report them as info only.
