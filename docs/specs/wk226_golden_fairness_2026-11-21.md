# WK-226 (CD8-07): golden tank placement fairness. Spec + pre-registration

- Author: game-designer, 2026-11-21. Status: **PRE-REGISTERED, nothing built.** Next: gameplay-programmer build (§6), then a headless A/B
  (headless #3, after WK-206), then a WK-93 recording, then a DECISIONS entry.
- Sources: BACKLOG WK-226; `docs/audit/2026-11-21_cd8_playthrough.md` CD8-07; WK-189 / 189c (`tools/out/wk/WK-189_data/PREREG_189c.json`,
  `result189c.txt`, `an189c.py`); DECISIONS 2026-11-20 (WK-189 re-ruling, 189c B2 re-rule, WK-191 ship); WK-188 GOLD SURGE
  (`docs/audit/2026-11-16_wk169c_goldsurge.md`); `src/systems/ShowdownDirector.gd` `fair_point()` / `wk189_synth_point()`.
- **Provenance caveat:** this session had no shell. I could not run git, Python or `an189c.py`. Every number here is hand-tabulated from the
  drop records (`d_a`, `d_b`, `fair`, `collected_by`) pulled out of `round_stats` with ripgrep. Build step 0 (§6) re-computes them with a
  script. If any cell is off by more than one drop, the bars are re-derived with the same formulas **before** the batch runs, and nothing
  else changes.

---

## 1. Player fantasy

"The gold drops **between** us. Whoever flies better gets it."

- The showdown's payoff is a mid-air scramble. Both goats see the 1.0 s ding-and-sparkle, both launch, and they collide over the bubble.
- The failure the CD felt is "it spawned on top of him." The near goat hovers on the telegraph and grabs at +0.03 s, and the far goat
  never had a race.
- That near-goat hover is also camping (Pillar 2): the placement pays one goat to sit still.
- Fair placement turns the drop back into a flying contest (Pillars 1 and 3).
- Readability (Pillar 5) is unchanged. The telegraph sparkle and ground glow (WK-169c) still say where, whether the point is authored or
  synthetic.

## 2. Diagnosis

### 2.1 The spawner choice rule today (HEAD, `fair_point()`)

1. **Candidates:** the authored `powerup_spawner` points inside the camera view inset by `showdown_drop_view_inset` (120 screen px). If
   none are in view, all of them are candidates.
2. **Pick:** the candidate minimising **max(d_a, d_b)** (minimax). Ties within 0.5 px go to the one nearest the camera centre.
3. **WK-189c fair point (`showdown_drop_fairpoint` = true):** only if the nearest spawner (any spawner, not just in-view ones) is more than
   `showdown_drop_far_px` (900) from the fighters' midpoint. Then a synthetic point over a bounce deck near the midpoint
   (`wk189_synth_point`), **also minimax**, replaces the spawner if its max is smaller (`fair: synth`). Otherwise the spawner stays
   (`fair: fallback`).
4. **Nothing in this chain ever looks at |d_a - d_b|.** Minimax keeps the farther goat's trip short. It does not make the two trips equal.

Why that produces lopsided drops:

- **Few spawners.** All 98 levels have 2 or 3 spawners (289 total), typically 1,200-2,300 px apart (The Cliff x = 700 / 2960 / 4840;
  Pinball Pit 450 / 2030 / 3830).
- **The bound.** For a point at distance r from the midpoint, |d_a - d_b| <= min(separation, 2r).
- **What that means for placement.** A gap of 300 px or less needs a spawner within about 150 px of the midpoint along the fighters' axis,
  or one sitting near their perpendicular bisector. With 3 fixed points and two roaming goats, that is the exception.
- **Why 189c misses these drops.** Its 900 px trigger tests *distance from the midpoint*, not balance. A spawner 719 px from the midpoint
  can still produce a 1,438 px gap, and 189c stays silent.
- **CD8 example.** The Pinball Pit drop (1750 / 324, `sp_mid_d` 718.7) has a 1,426 px gap, against a 1,437 px bound: the spawner sat almost
  on the fighters' axis.

### 2.2 The gap distribution per arena, all existing showdown data

"Gap" means |d_a - d_b| at telegraph.

"Decided" is defined in §3.1: the far goat is more than 0.375 s behind once the telegraph's free 1.0 s is used up.

**Today's build** (189c ON arm, seeds 41-45, all-L3 forced 1v1, 15 runs: this *is* HEAD's rule):

| Arena | drops | median gap | gap <= 300 | gap > 300 | gap > 600 | decided |
|---|---|---|---|---|---|---|
| The Cliff | 78 | 298.6 | 39 (50.0 %) | 39 (50.0 %) | 22 (28.2 %) | 25 (32.1 %) |
| River Split | 84 | 149.0 | 57 (67.9 %) | 27 (32.1 %) | 14 (16.7 %) | 20 (23.8 %) |
| High Pasture | 59 | 237.4 | 30 (50.8 %) | 29 (49.2 %) | 7 (11.9 %) | 7 (11.9 %) |
| **Pooled** | **221** | **220.0** | **126 (57.0 %)** | **95 (43.0 %)** | **43 (19.5 %)** | **52 (23.5 %)** |

**Today's build, split by pick kind** (pooled 221):

| Kind | n | gap <= 300 | gap > 600 | decided | note |
|---|---|---|---|---|---|
| spawner | 157 | 79 (50.3 %) | 32 | 40 | half of authored picks are lopsided |
| synth (189c) | 51 | 40 (78.4 %) | 6 | 6 | median gap ~9 px; 17 of 51 land at exactly 0 |
| fallback (no valid synth) | 13 | 7 | 5 | 6 | synth valid rate on its trigger: 51 / 64 = 79.7 % |

**The pure-spawner rule** (189c OFF arm, same seeds; the pre-189c behaviour):

| Arena | drops | median gap | gap <= 300 | gap > 600 |
|---|---|---|---|---|
| The Cliff | 81 | 552.8 | 21 (25.9 %) | 39 (48.1 %) |
| River Split | 82 | 318.7 | 39 (47.6 %) | 21 (25.6 %) |
| High Pasture | 51 | 288.6 | 26 (51.0 %) | 7 (13.7 %) |
| Pooled | 214 | 413.4 | 86 (40.2 %) | 67 (31.3 %) |

**Couch playthroughs** (HumanSim seats + bots, 3-4 goats, mixed circuits):

| Data | drops | gaps (px) | median | gap > 300 | decided |
|---|---|---|---|---|---|
| CD6 m1 / m2 / m4 (pre-189) | 8 | 218, 109, 119, 142, 251, 43, 214, 106 | 130 | 0 | 0 |
| CD7 m1 / m2 (pre-189c) | 6 | 85, 121, 152, 278, 478, 884 | 215 | 2 | 1 |
| **CD8 m1 (189c build)** | 6 | 26, 718, 1426, 675, 50, 1124 | **696** | 4 | 2 |
| Pooled CD6-8 | 20 | | 183 | 6 (30 %) | 3 (15 %) |

The forced-SD fixture (`wk191h_189c_*`, 6 unique drops: 154, 822, 83, 127, 711, 1570) has 3 / 6 decided. It is listed for completeness and
not pooled.

**Read:**

1. 189c already halved the median gap on the rig (413 -> 220). **The producer's primary bar "median gap < 300" is already met at OFF, on
   the rig (220) and on the pooled couch data (183).** Only CD8 on its own (n = 6) misses it. As a bar it is vacuous: it cannot tell a fix
   from no fix.
2. The real problem is the **tail**:
   - 43 % of today's drops are more than 300 px lopsided, and 23.5 % are decided before anyone flies.
   - Almost all of it (40 of 52 decided drops) comes from **authored-spawner picks the 900 px trigger never examined**. This is exactly
     CD8's "every pick `spawner`".
3. The tail is arena-shaped. The Cliff decides 32 % of its drops and High Pasture 12 %.
4. **Bots under-express the near goat's edge.** On the rig the nearer goat collects only 53 of 90 decisive grabs (59 %; 15 grabs were
   exact ties), because the bot seek is a per-decision roll. In CD8's HumanSim seats it was 3 / 3, with 2 grabs at +0.03 s. A bot A/B can
   prove the *geometry* moved. The *felt* outcome is judged at CD9.

## 3. Arms

All arms keep the in-view candidate filter, the WK-169c claim, the telegraph and every bot rule unchanged.

### 3.1 The race model used by the bars and the tuning

- **Speed and telegraph.** Flight speed v = `normal_boost_max_speed` = 800 px/s. Telegraph T = `showdown_drop_telegraph` = 1.0 s.
- **The free radius.** Both goats see the telegraph at once, so anything a goat reaches within T is free: the bubble isn't live yet.
  That is 800 px of flight.
- **Race margin:** margin = max(T, d_far / v) - max(T, d_near / v).
- **"Decided" drop:** margin > 0.375 s (300 px of flight). Equivalently, **d_far > max(d_near, 800) + 300**.
- **Why 0.375 s.** It is more than a third of the telegraph and longer than a human reaction (about 0.25 s). Past it, the near goat is
  parked on the bubble before the far goat can contest.
- **Checks against CD8.** 994 / 320 is *not* decided (the far goat arrives 0.24 s after live), and that bubble was grabbed at +2.16 s, a
  real race. 1750 / 324 and 1360 / 236 *are* decided.
- **Limitation (known, not gated):** the model ignores vertical asymmetry (climbing costs thrust, falling is free) and the 1.12 x
  BOOST_MAX profile.

### Arm OFF: today (189c rule), byte for byte

### Arm A (recommended): fairest spawner, gap-first fair point as fallback

1. Compute today's minimax pick among the candidates. Call its max distance M.
2. **Reach cap:** keep the candidates with max(d_a, d_b) <= M + `wk226_far_slack_px` (400). The farther goat never flies more than 0.5 s
   further than under today's rule, so a "fair" spawner 2,000 px above both goats can never win.
3. Among those, pick the **minimum |d_a - d_b|**. Ties within `wk226_tie_px` (25) go to the smaller max(d_a, d_b), then to the point
   nearest the midpoint.
4. **Fallback:** if that best gap is > `wk226_gap_max_px` (300), *or* the 189c trigger fires (nearest spawner > 900 px from the midpoint),
   run the synthetic search with **gap-first scoring**:
   - Same candidate columns, decks and clearance checks as `wk189_synth_point`.
   - Keep the points with max <= (the synth's own minimax max) + 400, then take the minimum gap, with the same tie rule.
   - Use the synthetic point only if its gap is smaller than the spawner's (never less fair). Otherwise keep the spawner (kind `fallback`).
5. Telemetry kinds: `spawner`, `synth_far` (189c trigger), `synth_gap` (the new trigger), `fallback`.

Gap-first scoring can only lower a synth drop's gap: it searches the same candidate set with a better objective. So today's measured synth
gaps are an **upper bound** for Arm A's synth.

### Arm F: always the fair point (synth on every drop, spawner only when synth is invalid). Not run

- **The arithmetic.** A drop can only be *decided* if its gap is > 300 (necessary condition). Arm A already sends every gap > 300 drop to
  the synth. So Arm F has **identical best-case and expected values to Arm A on B1, B2 and B3**, and differs only inside the <= 300 band,
  which no bar or race cares about.
- **What it costs.** Authored spots would host only about 20 % of drops (the synth-invalid ones), against about 49 % under A and 77 % today.
  Every drop would also pay for the physics query.
- **Free to try.** F is Arm A with `wk226_gap_max_px = 0`, so it needs no build. Reopen if A fails B2 while passing B1.

### Arm S: fairest spawner only (no new synth trigger). Not run

- S is Arm A with `wk226_gap_max_px = 99999`, and Arm A includes S, so **S <= A on every bar**.
- With 2-3 spawners, S cannot fix any drop where every spawner is lopsided. How often an alternative spawner beats the minimax pick can't
  be computed from drop records (fighter positions live only in the recorder frames).
- Build step 0 computes it offline from the frames. That is information only: it changes no bar.

### Rejected outright

- **Velocity-predicted midpoint.** It punishes juking, and it hides the rule from players.
- **Alternating the drop toward the loser.** That is rubber-banding, and it contradicts "whoever flies better gets it."

## 4. Pre-registered bars (OFF value, best-case ON value, expected ON value, all from existing data)

These terms are used throughout the table:

- **Rig:** the 189c rig unchanged. Headless RecordBoot `--fixed-fps 30`, BRAWL single arena, bots L3 x4, lives 1, `eliminate=2,3`
  (forced 1v1), 300 s of COMBAT. Arenas: the_cliff, river_split, high_pasture.
- **Arms:** `GB_WK226=0` vs `GB_WK226=1`. **Fresh seeds 61-65**, so 15 runs per arm (about 220 drops per arm expected; 189c gave 221).
- **n rule:** at least 150 drops per arm pooled. Remedy, once only: add seeds 66 and 67 to both arms.
- **Measurement:** every bar is computed at telegraph from the drop record's `d_a` / `d_b`, over **all drops** (live or KO-cut alike:
  placement is geometry).
- **Inputs to the expected values:** synth valid rate 0.797 (51 / 64), and the shares of valid synth drops with gap <= 300 (0.784) and not
  decided (0.882), all from today's data.

| ID | Bar (pass requires all) | OFF (today, n = 221) | Best-case ON | Expected ON | Reachable? |
|---|---|---|---|---|---|
| **B1a** (construction, paired) | In the ON arm, decided share of the actual picks <= **0.6 x** decided share of the counterfactual today-pick logged on the **same drops** | 23.5 % (52 / 221) | 0 % in theory. **2.7 %** (6 / 221) if the 13 fallback drops keep their spawner | 10.8 %, ratio **0.46**: 6 fallback + 6 synth (minimax) + 40 x (1 - 0.797 x 0.882) = 11.9 spawner residual, so 23.9 / 221 | yes, margin 0.14 on the ratio |
| **B1b** (in play, unpaired) | ON-arm decided share <= **0.6 x** OFF-arm decided share **and** one-sided two-proportion p < 0.05 | 23.5 % | 2.7 % | 10.8 % (z about 3.5 at n = 220 / arm) | yes |
| **B2** (the producer's 300 px, as a share) | ON share of drops with gap > 300 <= **0.7 x** OFF share | 43.0 % (95 / 221) | 2.7 % (6 / 221) holding the fallbacks. **7.7 %** (17 / 221) also holding today's 11 minimax-synth misses | 20.9 %, ratio **0.49**: 6 + 11 + 78 x (1 - 0.797 x 0.784) = 29.3, so 46.3 / 221 | yes |
| **B3** (no arena worse) | Per arena, ON decided share <= OFF + 5 pp | Cliff 32.1 / River 23.8 / Pasture 11.9 % | 7.7 / 7.1 / 0 % (fallback + synth floors) | 14.9 / 12.1 / <= 11.9 % | yes (High Pasture's 2 / 2 189c fallbacks hint that synth may rarely validate there, so expect a small or no change, never worse by construction) |

Why this replaces the producer's "median gap < 300 px" as primary:

- At OFF it is **already 220 px**. Best case ON is about 0 and expected about 100 px. A bar that passes with no change tests nothing (the
  mirror image of the WK-189 / 189c-B2 / 201b unreachable bars).
- It stays as a reported line, below.

**Reported, not gated** (each with a prediction):

| ID | Metric | OFF | Predicted ON | Why not gated |
|---|---|---|---|---|
| R1 | **Holder-wins** (last collector wins the stage, GOLD SURGE definition) | about 90 % (WK-188 A1 56 / 62 = 90.3 %; CD8 3 / 3; CD6 5 / 5) | about 90 % (+/- 8) | **Unreachable by placement** (arithmetic below) |
| R2 | Median gap | 220 px | about 100 px | vacuous (OFF passes < 300) |
| R3 | Placement-handed grabs: collected drops whose collector was the near goat by > 300 px | 21.9 % (23 / 105) | about 11 % (floor 7.6 %, 8 / 105) | follows B2; bot seek under-expresses it (§2.2 read 4) |
| R4 | Authored-spot share (spawner + fallback picks) | 76.9 % (170 / 221) | about 49 % | design cost, judged by eye at the WK-93 recording |
| R5 | Per-kind counts (`spawner` / `synth_far` / `synth_gap` / `fallback`) and the synth valid rate on the `synth_gap` trigger | 157 / 51 / 0 / 13 | about 79 / 51 / 61 / 30 | sanity |
| R6 | The report-only lane, CD8 arenas (pinball_pit, first_hammer, seeds 61-63, both arms): drops, median gap, gap > 300, decided | no existing rig data (CD8: 6 drops, gap > 300 4 / 6, decided 2 / 6) | ON well below OFF on both | no pre-existing OFF to pre-register against |

**Holder-wins arithmetic (why R1 is not a bar):**

- Write H = Σ over the two goats of P(goat holds) x P(win | holds).
- Placement acts **before** the grab, so it moves P(holds) between the goats. P(win | holds) is a property of the tank: 6 s of unlimited
  boost with full fuel.
- WK-188 measured that factor directly:
  - GOLD SURGE gave the race loser the first strike 44 % of the time instead of 18 % (a far bigger intervention on the holder than any
    placement).
  - Yet H moved +0.2 pp (90.3 -> 90.5), because the second tank decides the duel instead.
- So best-case ON H is about 90 %, and "< 80 %" needs a 10 pp drop that no placement channel can supply.
- Power check: detecting 90 % -> 80 % at alpha 0.05 and power 0.8 needs about 154 pickup-showdowns per arm; this rig yields about 80.
- The lever for H stays where WK-188 left it: the `showdown_drop_dur` 6 -> 4 ladder, judged by the CD.

## 5. Guardrails (gated; relative bars are measured in the same batch)

| ID | Guardrail | Today | Bar |
|---|---|---|---|
| G1 | `SCRIPT ERROR` lines in any run log | 0 | = 0 |
| G2 | Self-KO: uncredited share of 1v1 deaths after SHOWDOWN entry (189c's G2) | 0.205 (42 / 205, 189c ON) | ON <= OFF + 0.10 (watch: WK-206 self-KO creep; report the delta) |
| G3 | Collected share of all drops | 0.475 (105 / 221) | ON >= OFF - 0.05 (a fairer drop must not become an uncollectable one; the reach cap bounds this) |
| G4 | Showdown length: P(two-alive tail `tail.t2_s` > 15 s) | measured in-batch | ON <= OFF + 5 pp; medians reported |
| G5 | No 189c regression: median far distance on the 189c target subset (nearest spawner > 900 px from the midpoint) | 661.8 px (189c ON) | ON <= 900 px (189c's B1) |

**Rendered check (accept, after the batch):** a WK-93 recording on The Cliff with 3 drops where the ON pick differs from the
counterfactual pick (kind `synth_gap` or a changed spawner). Stills at `t_tel` and `t_live`, looked at. Pass:

- the bubble sits between the goats, over a deck, not touching geometry or a hazard;
- both goats are in frame;
- the telegraph reads.

**Fail rule:** miss any of B1a, B1b, B2, B3, G1-G5 (or the rendered check) and the result is FAIL:

- `wk226_fair_gap` stays false;
- the patch goes to `docs/wip/`;
- BACKLOG gets [~];
- a DECISIONS entry records it;
- docs-only commit.

**Pass:** flip the default to true, add the DECISIONS entry, and CD9 judges it in a couch match (R1 / R3 read by eye).

## 6. Build (size S)

- **Step 0 (offline, no Godot, before any code; information, not a gate):** fork `an189c.py` as `an226.py`.
  - (a) Re-compute every number in §2.2 and §4 from the recordings. Re-derive the bars if any cell is off by more than one drop (§ header).
  - (b) Using the fighter positions in the 189c ON frames plus the level JSON spawners, compute Arm S's counterfactual decided share. Use
    all spawners, since the in-view filter needs the camera; that makes it an upper bound on S's help.
- **Step 1 (`Tuning.gd`, lane G):**
  - `wk226_fair_gap: bool = false`;
  - `wk226_gap_max_px = 300.0`: 0.375 s at 800 px/s, under half the 1.0 s telegraph; equals the race model's decided margin, so a drop it
    leaves alone can never be decided;
  - `wk226_far_slack_px = 400.0`: 0.5 s of boost; the farther goat's worst extra trip versus today;
  - `wk226_tie_px = 25.0`: 0.03 s of flight, noise;
  - an env hook `GB_WK226` ("0" / "1"), next to `GB_WK189`.
- **Step 2 (`ShowdownDirector.fair_point`):**
  - the Arm A chain from §3;
  - a scoring flag on `wk189_synth_point` (minimax as today vs gap-first under the slack cap);
  - an early-out for the edge cases in §7. About 60-80 lines.
- **Step 3 (telemetry, ON arm only):** per drop, write
  - `wk226: {kind, gap, pa:[x,y], pb:[x,y], sp_best_gap, old:{pos, d_a, d_b, fair}}`;
  - `old` = what the switch-OFF rule picks from the same positions (call the 189c path once). This makes B1a a paired test.
- **Step 4:** fork `run189c.sh` as `run226.sh` (main lane plus the report-only lane), and write `PREREG_226.json` from §4-§5 before any
  batch data.
- **Gates:**
  - the parse gate;
  - a 1-run smoke per arm with 0 errors and the `wk226` record present only in ON;
  - the batch: about 22 min per arm on the main lane plus about 10 min for the report-only lane, never more than 2 Godot processes.
- No art, no UI, no bot change.

## 7. Edge cases (programmer: implement exactly)

1. **Goats overlapping or brawling** (separation <= 300). Every point's gap is <= separation, so it is <= 300 and the gap trigger never
   fires. Arm A keeps today's minimax pick: no change, and no bubble spawned onto a brawl by the new path.
2. **A fighter dead or respawning at telegraph** (LIVES > 1, SD revive lock). Use today's rule unchanged and log kind `dead`. The drop
   already waits up to `showdown_drop_live_wait`.
3. **Radial-gravity arenas** (`wk189_synth_point` returns INF). Arm A runs as fairest spawner plus the reach cap, kind `fallback`.
4. **No spawner in view.** All spawners are candidates (today), and the reach cap and gap pick still apply.
5. **A spawner on the bisector but far from both goats.** The reach cap (M + 400) excludes it. This is the guard against "fair but
   unreachable", backed by G3.
6. **SD showdown drops** (`phase: sd`). Same rule, and they count in every bar.
7. **The WK-169c claim.** Claim whichever point is chosen, as today. A synthetic point is claimed like a spawner.
8. **Successive drops.** The rule stays stateless: no alternation, no memory of who got the last one (see §3, rejected).
9. **Bots.** No change. With gaps under 300 both L3 bots pass the 1.25 seek ratio more often, so expect more contested grabs (watch G2).

## 8. Predictions, in one place

- **Arm A:** decided 23.5 % -> about 11 % (ratio 0.46); gap > 300 43 % -> about 21 %; median gap 220 -> about 100 px.
- **Collected share:** unchanged or up.
- **Self-KO:** within +0.05.
- **Holder-wins:** about 90 % in both arms.
- **Authored-spot share:** 77 % -> about 49 %.
- **If B1a fails:**
  - the synth's valid rate on gap-triggered drops is far below 0.80 (check R5);
  - next step is to widen `showdown_drop_fair_search_r` with its own pre-registration;
  - do not loosen the bar.

## 9. WK-226 replication + hazard-filter-only arm (FROZEN 2026-11-21, before any data)

Ruling: DECISIONS 2026-11-21 "WK-226b NOT SHIPPED + WK-226 REPLICATION QUEUED" (7b153a0). Written by the gameplay-programmer before the batch;
nothing below changes after data. Evidence folder `tools/out/wk/WK-226r_data/` (PREREG_226r.json mirrors this section).

**Arms** (one build, env only): **A** `GB_WK226=0 GB_WK226B=0` (pre-226 placement) · **B** `GB_WK226=1 GB_WK226B=0` (HEAD: WK-226 on) ·
**C** `GB_WK226=1 GB_WK226B=sweep` (WK-226 + the WK-226b hazard-sweep filter only: new sub-switch `wk226b_far_cap = false`, no far cap).

**Rig:** WK-226's rig unchanged (RecordBoot headless --fixed-fps 30, brawl single arena, L3 x4, lives 1, eliminate=2,3, 300 s COMBAT).
FRESH seeds 81-90 (never used on this rig).
- **Main lane** (WK-226 confirmation): the_cliff, river_split, high_pasture x 81-90 = 30 runs per arm, arms **A and B**.
- **Hazard lane** (filter): first_hammer (hammer), single_stomp (crusher), pendulum_heights (pendulum) x 81-90 = 30 runs per arm, arms
  **B and C**.
- C is not run on the main lane: those arenas have no hazard_body, so C's path is B's byte for byte (no candidate filtered, `base` = today's
  pick, no cap). Checked by one paired smoke (the_cliff seed 99, B vs C): identical drop records required, else C also runs the main lane.
- Max 2 Godot processes. About 120 runs x ~1.8 min / 2 = ~110 min.

**Bars**
1. **WK-226 confirmed** iff, pooled over the main lane: B decided share <= 0.75 x A decided share AND one-sided two-proportion p < 0.05,
   with >= 200 drops per arm (remedy if short, once: seeds 91-92 both arms). "Decided" = §3.1 (far > max(near, 800) + 300), every drop.
2. **Hazard filter ships** iff, on the hazard lane: (a) C has 0 drops with `sweep == true` (and 0 by the offline level-JSON check, 0 records
   missing the field); (b) C decided share <= B decided share + 3 pts; (c) G1 0 `SCRIPT ERROR` in every run log of the batch; G2 self-KO share
   C <= B + 0.10; G3 collected share C >= B - 0.05; G4 P(tail t2 > 15 s) C <= B + 5 pts. Gated on the hazard lane because that is the only
   place C can differ (pooling with identical main-lane drops would dilute (b) by about 2x). The pooled (b) is reported.
- Not confirmed -> report only; the producer re-ranks WK-226 (no revert now). C passes -> `wk226b_on = true` with `wk226b_far_cap = false`,
  DECISIONS entry. C fails -> filter stays off, DECISIONS entry.

**Re-derived at the actual n** (WEEKEND_LESSONS 2026-11-21: re-derive count-type bars when n changes). Expected ~16 drops per run -> ~470 per
arm on the main lane, ~390 per arm on the hazard lane (WK-226b: 158 drops / 12 hazard-lane runs incl. pinball_pit).
| Bar | A / B today (existing data) | Best case | P(pass), binomial sim at n = 470 / 390 |
|---|---|---|---|
| 1 (B <= 0.75 A, p < .05) | A 25.6 % (61-65, n 227), 20.2 % (71-75, n 242); B 10.1 % (61-65), 15.7 % (71-75, paired plain-226 picks) | ratio ~0.4 | ship-seed effect 1.00; pooled estimate (A 22.8 / B 12.9 %) 0.97; the 71-75 effect (20.2 / 15.7) 0.40; null 0.01 |
| 2a (C sweep = 0) | B in a sweep: 17 / 111 hazard-arena drops in WK-226b's paired data (plain WK-226); OFF 21 % | 0 by construction | ~1.0 (deterministic filter) |
| 2b (C <= B + 3 pts) | WK-226b hazard arenas: 226b 26 / 111 = 23.4 % vs paired plain WK-226 13 / 111 = 11.7 % (cap moved 4 drops; the filter removes the fair spot under the hammer / crusher / pendulum) | C = B | null 0.88; +2 pts true 0.64; **expected (+11.7 pts) 0.001** |
| 2c G1-G4 | WK-226 guardrails | - | rates; G1 deterministic |
- Caveat: drops cluster within a run, so the binomial p is anti-conservative; the run-level spread is reported next to it.
- **Prediction (stated before data): bar 1 likely passes (~0.97 on the pooled estimate, ~0.4 if 71-75 was the truth); bar 2b very likely
  FAILS** - on these arenas the fairest spot is usually inside the hazard, so removing it trades fairness for safety. That is a design call
  (game-designer), not something this batch can settle; the batch measures the trade (paired C vs its `c226` pick, reported).

**Result (appended after the batch; nothing above changed):** bar 1 PASS (A 25.4 % -> B 12.2 %, ratio 0.48, p < 1e-6; WK-226 confirmed).
Bar 2 FAIL on (b): C 0 sweep drops (B 34 %) and G1-G4 pass, but decided C 31.8 % vs B 18.0 % (+13.8 pts). The identity smoke failed
because the headless sim is not run-to-run deterministic, so C also ran the main lane (13.8 % decided, 0 sweep). DECISIONS 2026-11-21.

## 10. WK-226c: hazard-clear centre spawners + filter re-test (FROZEN 2026-11-22, before any data)

Level designer, BACKLOG WK-226c. Mirror: `tools/out/wk/WK-226c_data/PREREG_226c.json`; job file `tools/out/wk/WK-226c_data/run226c.sh`.

**Level change (data only).** On every brawl arena whose CENTRE-line `powerup_spawner` sat inside a hazard sweep (offline
`an226b.offline_sweep` = `ShowdownDirector.wk226b_in_sweep`, pad = golden radius 43.2 + 60), that spawner is MOVED (not added) to
the nearest hazard-clear spot on the same centre line. Each moved object carries a `_note` (the loader reads only x / y):

| Arena | from | to | margin to the padded sweep |
|---|---|---|---|
| first_hammer, foundry_single_hammer, foundry_hammer_and_pour, foundry_inferno, gauntlet_pandemonium | (2030,760) | (2030,250): 230 px above the hammer hub | 40 px |
| hammer_and_swing | (2030,760) | (2030,200): 280 px above the hub (raised 50 px after the rendered pass: the right pendulum's left-apex dwell sat ~100 px off the tank at 250, now ~150) | 90 px |
| hammer_arena | (2030,980) | (2030,250) | 40 px |
| double_hammer | (2250,760) | (2250,310): midway between the two hubs, 170 px above them | 52 px |
| single_stomp, foundry_press_and_crack | (2030,760) | (2030,480): 180 px above the parked-open press head | 78 px |
| foundry_first_pour | (2030,760) | (2030,480) | 68 px |
| foundry_press_gauntlet | (2680,760) | (2580,480): the arena's true centre line, above the heads | 78 px |
| pendulum_heights | (1310,480) | (1310,60): 260 px above the pendulum pivot | 52 px |

Why MOVE, not add (offline counterfactual on the 380 WK-226r C-arm drops, paired, in-view filter ignored, script
scratchpad WK-226c `cf_paired.py`): with an ADDED spot the plain WK-226 rule still prefers the swept spot on ties (smaller max), so B keeps
17 % of drops in a sweep and the filter costs +4.2 pts decided (C' 21.6 vs B'' 17.4 %); with the spot MOVED, B itself drops to 7.1 % in
a sweep at no fairness cost (decided 19.5 %, = plain WK-226 on the old levels, 19.5 %) and the filter's residual cost is +2.1 pts
(first_hammer +3.3, pendulum_heights +3.8, single_stomp 0.0) - the residue is drops whose two goats' midpoint lies inside the
hazard (a lopsided pick is the only clear choice there). Cost: regular power-ups no longer spawn inside those swings either.
Not edited (the swept spawner is not the centre one, or no clear centre spot): wrecking_towers (800,-240), moving_yard (5350,980),
scrap_crusher_drum (300,920: the press fills the centre column), crosswind_pillars (1430,400), foundry_smelter (3300,900),
gravity_gauntlet (3700,280), and pandemonium_prime (1200,700 -> 1200,-90 is clear but 1,170 px over the floor; camera view unchecked).

**Arms** (one build = the WK-226c commit, env only): **B** `GB_WK226=1 GB_WK226B=0` (HEAD) · **C** `GB_WK226=1 GB_WK226B=sweep`.
**Rig:** §9's (RecordBoot headless --fixed-fps 30, brawl, L3 x4, lives 1, eliminate=2,3, 300 s). Lane first_hammer / single_stomp /
pendulum_heights x FRESH seeds 101-110 = 30 runs per arm (~375 drops per arm); remedy once if < 300 drops per arm: seeds 111-112.
Max 2 Godot (one stream per arm).

**Bars** (C ships iff all): (a) C 0 drops with `sweep == true`, 0 by the offline JSON check, 0 records missing the field; (b) C decided
share <= B decided share + 3.0 pts (decided = §3.1, every drop, pooled over the lane); (c) G1 0 `SCRIPT ERROR`; G2 self-KO C <= B + 0.10;
G3 collected C >= B - 0.05; G4 P(t2 > 15 s) C <= B + 5 pts. Pass -> recommend `wk226b_on = true`, `wk226b_far_cap = false` (director
ruling + DECISIONS). Fail -> the filter stays off; the level moves stay (they halve-and-more the sweep share with the filter off).

**Expected and chance-fail at n = 375 / arm** (binomial, pre-data): (a) ~1.0 (deterministic filter). (b) expected B 19.5 / C 21.6 %
(+2.1): P(fail) 0.37; if the true delta is 0: 0.15; +3.0: 0.49; the add-only variant (+4.2): 0.66. Bar (b) is near a coin flip at
this n by construction; report the per-run spread, the per-arena deltas and the logged paired `c226` counterfactual next to it
(drops cluster within runs, so the binomial p is anti-conservative; arms are independent samples, never pairs).

**Rendered check (done 2026-11-22, port 9101, GB_WK226B=sweep, seed 7, all 13 arenas):** after SHOWDOWN starts both fighters are
held symmetric about the centre line (outer islands / ridges, (450,950)/(3610,950) on the 3-island arenas; gauntlet_pandemonium at
(250,950)/(3810,950) off its proximity bombs), the second golden drop is logged at telegraph and 14 frames are saved after it goes live
(0.35 s game time apart = one full hazard period). Every arena: in-engine `wk226b_in_sweep` false for every spawner; the drop picked the new
spot (kind spawner, gap 0, in view; the paired c226 pick is the same spot, so with these levels the filter OFF already avoids the sweep
for this layout). Sheets (hazard at both ends + lowest / press open + slam + telegraph), all LOOKED at: tools/out/wk/WK-226c/
WK-226c_<arena>_sheet.png. Reads: the tank floats clear above the hub / parked head / pivot at every phase, nothing drawn over it
(pendulum_heights: the tank sits in front of the pivot's anchor cloud, fully readable); double_hammer's blades cross ~120 px under it at
their inner ends; hammer_and_swing raised to (2030,200) (above). 0 game SCRIPT ERRORs (the logs' only error is the QA harness's own
readiness probe reading current_scene mid scene-change).

## 10.d WK-226d: the last seven swept spawners (level designer, 2026-12-06)

BACKLOG WK-226d (split from §10 'Not edited'). Data only: 7 level JSONs, the swept `powerup_spawner` MOVED (not added) and given a
`_note`. Not one arena was ruled 'leave it, the filter handles it': the filter is OFF at HEAD (`wk226b_on = false`) until WK-226c's
batch rules, so leaving a spot inside a sweep would keep golden drops (and regular power-ups) inside it today. Director rulings respected:
pendulum_heights untouched (stays in the filter lane), no `golden: false` flag, no void-gap points (every new spot sits over a platform,
the drum's centre column or, on pandemonium_prime, level with the two side spawners over the eroding floor). Rule used, as in §10:
the nearest clear spot on the SAME vertical line as the old one (keeps its role: centre line / that island's prize), ~250 px above the
hub when the swing covers the whole platform under it.

| Arena | old spot (offline: inside the padded sweep by) | new spot (offline margin) | rendered: pick / in_view / in-engine sweep (3 spawners) | sheet |
|---|---|---|---|---|
| pandemonium_prime | (1200,700), centre, 231 px | (1200,990): straight BELOW the swing (head lowest y 740), level with the side spawners (y 920), 300 px from each mine (+59) | (1200,990) spawner gap 0 / true / F F F | WK-226d_pandemonium_prime_sheet.png |
| wrecking_towers | (800,-240), on the pendulum chain, > 400 px | (800,-520): 260 px above the pivot, centre line over the top trampoline (+62) | (800,-520) / true / F F F | WK-226d_wrecking_towers_sheet.png |
| moving_yard | (5350,980), under the hammer, 281 px | (5350,230): 250 px above the hub (the swing covers the whole right island) (+59) | (5350,230) / true / F F F | WK-226d_moving_yard_sheet.png |
| crosswind_pillars | (1430,400), 351 px | (1430,-250): 250 px above the hub (the swing covers the whole high pillar) (+59) | (1430,-250) / true / F F F | WK-226d_crosswind_pillars_sheet.png |
| foundry_smelter | (3300,900), 259 px | (3610,230): 250 px above the hub, mirrors the left spawner's x (450 / 3610) about the crusher (+59) | (3610,230) / true / F F F | WK-226d_foundry_smelter_sheet.png |
| gravity_gauntlet | (3700,280), > 400 px | (3700,-250): 250 px above the hub; still the hammer island's prize (the level's stated hook) (+59) | (3700,-250) / true / F F F | WK-226d_gravity_gauntlet_sheet.png |
| scrap_crusher_drum | (300,920), in the press box, 123 px | (300,-90): above the press, between the open top head (back at y 100) and the ceiling (y -200); below the press is the kill hole (+87) | (300,-90) / true / F F F | WK-226d_scrap_crusher_drum_sheet.png |

**Offline:** `tools/out/wk/WK-226d/scan.py` (every `powerup_spawner` of every level with a hazard_body vs `an226b.offline_sweep`, the
same geometry and pad 103.2 as `ShowdownDirector.wk226b_in_sweep`; margin = extra pad before it would hit): **0 swept spawners in
levels/** (was 7). **Rendered** (port 9102, 1920x1080, HEAD switches = filter OFF, RecordBoot brawl L3 x4 lives 1 eliminate=2,3 seed 7;
fixture `tools/out/wk/WK-226d/pin_d.gd` = §10's pin_c + a per-spawner in-engine sweep read): the two showdown goats are held
equidistant from the moved spot and outside every sweep, the second drop is logged at telegraph and 14 frames follow it (0.35 s apart,
one full hazard period). Every arena: the drop picked the new spot (kind spawner, gap 0, in view), `sweep` false, all 3 spawners clear
in-engine, 0 SCRIPT ERRORs. Sheets (hazard left apex / lowest / right apex, press open / slam, + telegraph) in tools/out/wk/WK-226d/,
all LOOKED at: the tank floats clear of the hammer / pendulum / press at every phase and reads; pandemonium_prime's tank sits ~120 px
under the hammer's lowest pass, between the mines (fits its 'mined centre, blade above' intent); nothing but transient ghost "BAAA!"
bubbles ever drawn over it. Cost (as §10): regular power-ups on these spawners move with them (higher on the 5 above-hub arenas).
In real play the 5 above-hub spots sit 810-850 px over their platform, so the in-view filter will often skip them when both goats
are low (a fair centre / side spawner is then picked); no fairness bar re-run here (rides WK-226c's result).

## 10.x WK-226c re-test: Results (2026-12-06)

Appended after the batch; nothing in §10 changed. Run exactly as frozen (PREREG_226c.json, run226c.sh): build = `git archive f3eb8c5`
+ the main `.godot/imported`, parse pass clean (build_hash.txt f3eb8c5; the three lane levels are byte-identical at HEAD). Two streams
(one per arm, max 2 Godot), seeds 101-110 x first_hammer / single_stomp / pendulum_heights: **60/60 runs, all exit 0, 0 SCRIPT ERROR**.
Drops B 355 / C 378 (both >= 300, so the remedy seeds 111-112 were NOT run). Analysis `tools/out/wk/WK-226c_data/an226c.py` = the
hazard-lane half of an226r.py verbatim with globs WK-226c_h_{B,C}_*, run from the build root (offline sweep on the f3eb8c5 levels);
full output result226c.txt. Recordings: tools/out/rec/WK-226c_h_*; logs: tools/out/wk/WK-226c_data/logs/.

| Bar | Line | B | C | Result |
|---|---|---|---|---|
| a: C drops with record `sweep` true / offline JSON check / field missing | 0 / 0 / 0 | 34 / 34 / 0 (9.6 %) | 0 / 0 / 0 | PASS |
| b: decided share, pooled over the lane | C <= B + 3.0 pts | 60/355 = 16.9 % | 100/378 = 26.5 % (+9.55 pts) | **FAIL** |
| c G1: SCRIPT ERROR in any run log (60 logs) | 0 | 0 | 0 | PASS |
| c G2: self-KO share of SD deaths | C <= B + 0.10 | 0.188 (70/372) | 0.169 (64/379) | PASS |
| c G3: collected share | C >= B - 0.05 | 0.335 (119/355) | 0.373 (141/378) | PASS |
| c G4: P(tail t2 > 15 s) | C <= B + 5 pts | 3.37 % (n 1275) | 2.97 % (n 1245) | PASS |

**All of a, b, c required -> the frozen pass condition is NOT met (fails on b only).** Ruling is the director's.

Next to bar b (prereg caveats; report only, no bar):
- Binomial, one-sided C > B: z 3.13, p 0.0009 (anti-conservative: drops cluster within runs).
- Run-level spread (decided share per run, 30 runs per arm): B mean 17.4 % (sd 11.3, min 0, median 15.4, max 44.4); C mean 28.0 %
  (sd 14.4, min 0, median 25.0, max 55.6). Difference +10.6 pts, SE 3.3 (Welch t 3.2, 95 % ~ +4.1..+17.2) - the gap survives the
  run-level view; it is not a clustering artefact. Prereg chance-fail at the expected +2.1 was 0.37; the observed +9.55 is far past it.
- Per arena (B -> C decided, delta; C's paired `c226` pick on the same drops; B drops in a sweep):
  first_hammer 22.0 % -> 42.0 % (+20.0; c226 35.0 %; B swept 9 %) · pendulum_heights 10.2 % -> 20.1 % (+9.9; c226 10.4 %; B swept
  19.7 %) · single_stomp 19.5 % -> 21.5 % (+2.0; c226 21.5 %; B swept 0 %). Offline expectation was +3.3 / +3.8 / 0.0.
- Paired offline counterfactual (logged `wk226.c226` = plain WK-226's pick from the same positions, on C's 378 drops): C actual 26.5 %
  vs c226 21.2 % decided -> the filter's own paired cost is **+5.3 pts** (expected +2.1); c226 would have dropped in a sweep on
  35/378 = 9.3 % (B measured 9.6 %, expected 7.1 %). The rest of the +9.55 is between-arm sample noise (B's independent 16.9 % vs
  C's c226 21.2 %, first_hammer 22 vs 35 %).
- Where the cost comes from: C's `fallback` kind doubled (B 51 -> C 100 drops, 76 of C's 100 decided) while `spawner` fell (104 -> 88);
  on first_hammer and pendulum_heights the filter often rejects the fair spot and falls back to a lopsided one. single_stomp (0 B drops
  in a sweep after the move) is unaffected, as predicted.

## 10.e WK-226e: the WK-226d spots the live camera never showed (level designer, 2026-12-06)

BACKLOG WK-226e (CD12-01, a029697). Data only: 6 level JSONs, one `powerup_spawner` MOVED per arena (not added), `_note` rewritten.
**The diagnosis was wrong for two of the three.** CD12 measured each spot against `camera_bounds` (platform AABB + 200), but the live
frame is far bigger than that: zoom is capped at `cam_close_fraction` 0.75 of the bounds and then clamped inside the kill `bounds`.
On Moving Yard the live frame top sat at y -738 the whole round, so (5350,230) was never too HIGH. It was too far RIGHT: the
4P spawn plan puts every goat on the near yard / centre, the frame stays pinned at the left blast line (right edge x ~4,090) and the
whole hammer yard is off-frame. Foundry: The Smelter is the same (right edge ~2,735; the hammer island never on screen). So no height
over those islands works; the spot has to come to the middle band that is in frame wherever the fight is. Crosswind was the
real "too high" case (frame top median y -229, spot at -250, sat at the screen's top edge when seen).

**Method.** Probe `tools/out/wk/WK-226e/camprobe.gd` (loaded by source, port 9104, 1920x1080): every physics tick in COMBAT /
SUDDEN_DEATH it records the LIVE visible world rect (canvas transform inverse) + goats + bubbles. RecordBoot brawl, 4 x L3 CPUs,
lives 3, seed 7, ~100 s of combat per run (2-5 stages). "On screen" = the point inside the rect inset 40 world px (bubble body
visible). "Under a HUD card" = on screen but inside a corner card zone (screen x < 340 or > 1580 and y < 200 or > 870). Candidates
came from a grid search (`grid.py`): clear of every padded sweep by >= 60 px (`an226b.offline_sweep`, pad 103.2 + 60), over a
platform, ranked by baseline on-screen share and then by distance to the old spot, then picked by hand for fairness. AFTER = a
fresh run with the moved spot (same seed; bots differ because the level differs).

| Arena | old spot | new spot | offline margin | on screen BEFORE (old spot, baseline run) | on screen AFTER (new spot) / under a card | old point in the after run |
|---|---|---|---|---|---|---|
| moving_yard | (5350,230) | (2900,480): centre line (mirror axis), 600 px over the centre island | +1,696 | **0.9 %** (11,844 ticks) | **100.0 %** / 0.0 % (10,569) | 0.4 % |
| foundry_smelter | (3610,230) | (2030,400): crusher centre line, 680 px over the centre island | +442 | **0.8 %** (10,764) | **100.0 %** / 0.0 % (11,264) | 0.0 % |
| crosswind_pillars | (1430,-250) | (2420,450): over S3's inner edge, 590 px up, 450 px past the blade's right apex | +337 | **33.0 %** (11,021) | **100.0 %** / 0.0 % (11,326; stages 100 / 100 / 100) | 44.0 % |
| gravity_gauntlet | (3700,-250) | (2900,650): mirror of the (1500,650) spawner about the moon, inside the well | +250 | **21.7 %** (12,073) | **99.5 %** / 0.8 % (11,167) | 35.8 % |
| wrecking_towers | (800,-520) | (800,720): shaft centre line, under the pendulum's lowest pass (ball bottom y 530) | +82 | **36.5 %** (11,234) | **94.0 %** / 0.0 % (11,263; stages 100 / 86 / 100) | 45.3 % |
| scrap_crusher_drum | (300,-90) | (660,400): over the right floor's lip at the hole, 360 px right of the press axis | +182 | **24.5 %** (11,445) | **97.2 %** / 0.0 % (11,564; stages 99 / 92) | 16.9 % |
| pandemonium_prime | (1200,990) | unchanged | +59 | 100 % (all three spawners, 9,917) | (no change) | - |

**Offline:** `tools/out/wk/WK-226d/scan.py all`: 0 swept spawners in levels/. **In engine** (`ShowdownDirector.wk226b_in_sweep` on
every `_pu_points` entry, each after run): false for all 18 spawners of the six arenas. Sheets (BEFORE live still + 3 AFTER stills
taken while a bubble / telegraph was live on the new spot), all LOOKED at: `tools/out/wk/WK-226e/WK-226e_<arena>_sheet.png`.
What they show: Moving Yard, the new bubble hangs over the centre island above the low one, and a goat is boost-climbing to it.
Foundry, it floats high over the crusher in the slam frames, under no card. Crosswind, it sits just past the hammer's right apex.
Gravity, its telegraph shows opposite the live (1500,650) bubble, a symmetric pair about the moon, clear of the red arc. Wrecking,
it hangs mid-shaft under the ball. Drum, it sits beside the closed press in the slam frame, never drawn over. First Crosswind pick
(2420,300): on screen 100 % but under the top-right card 5.4 % of ticks (one sheet still had it hidden behind GRIT's card).
Lowered to y 450 (0.2-0.5 % under a card on the same rects).

**Each spot: reach (Tuning: trampoline apex 270, spring 480) and fairness.**
- Moving Yard / Foundry: on the arena's mirror axis, so they are fair to both sides by construction. 600 / 680 px over a trampoline
  centre island, so getting there takes a boost climb. They stack 420 / 360 px above the existing low centre spawner (two separate
  bubbles, both readable). Cost: the hammer island no longer holds a prize. In a 4P round nobody spawns there and the frame never
  shows it, so it was not luring anyone.
- Crosswind: the sweep covers S2 up to y ~-170, and the only S2 points clear of it (edges, y <= -170) were on screen 48-54 %, at
  the top edge. The gap points over the void (e.g. (2175,0), 87 %) break the director's 'no void-gap point' ruling. That leaves
  S3's inner edge, the legal spot nearest the arena centre (x 1970): 450 px right of centre, where the old spot was 540 px left of
  it. Reach: 110 px above S3's spring apex and 640 px across from S2, so a boost either way. Trade-off: on the 4P start, the S3 pair
  now has a nearer prize than the S1 pair. The S1 pair keeps its home spawner (240,880).
- Gravity Gauntlet: inside the moon's radius-1500 well, local gravity points at the moon. So (2900,650) hangs over the moon, not
  over the void, and it exactly mirrors the authored (1500,650) spawner. It sits on the approach to the hammer island (the level's
  hook, 'contest the dangerous island', now reads as 'the prize on the way to it'). The `design_intent` still says the rim island
  holds the power-up; the `_note` says otherwise.
- Wrecking Towers: on the shaft's centre line (T2 / T3 symmetric about it), 680 px over T1 (boost). Grabbing it means timing the
  non-lethal swing (+82 px margin). The summit is a climb reward the frame shows only when somebody is up there (36-49 % of ticks).
- Scrap Crusher Drum: the press fills the centre column from y -3 to 1043 (padded), with the kill hole under it, so no centre-line
  point is both clear and in frame (above the press is 17-25 %). The nearest clear point over a floor is either lip of the hole,
  340-360 px off the axis. Picked the right lip: the 4P plan seats three goats on the left and one on the right. Reachable by a
  spring bounce off the right ledge.

**Not changed, flagged:** Crosswind's authored S4 spawner (3720,480) is on screen only 21-41 % in the same runs (far-right pillar,
same off-frame mechanism; not a WK-226d spot). Suggest a follow-up item. Moving Yard's and Foundry's hammer islands are off-frame
for whole 4-CPU rounds because the 4P spawn plan seats everyone left / centre. That's a level / spawn-plan question, not a spawner one.
No fairness bar re-run here (as §10.d: rides WK-226c's ruling). Four of the six new spots sit on a mirror axis, which the
fairest-spawner rule prefers.
