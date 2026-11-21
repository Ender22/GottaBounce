# WK-164 round 3 + WK-218: sports bots own goals and THE BOX motion (pre-registration, 2026-11-21)

Owner: gameplay-programmer (lane B). Items: WK-164 (sports bots round 3), WK-218 (THE BOX stuck / underside).
Written BEFORE the A/B ran. Section 6 is filled in after it, without editing sections 1-5.

## 1. Evidence going in
- CD7 (`docs/audit/2026-11-20_cd7_playthrough.md`): THE BOWL 3 own goals in 11, one by the CPU (the match winner).
- WK-192 natural BOWL match (`tools/out/wk/WK-192_rb2_end.png`): 4 own goals in 7 (CPU Butch 1, CPU Billy 2, P1 1).
- WK-201a/b (`tools/out/wk/wk201a`, `wk201b`, B0 arms + 201a repeat pooled, 1684 `bot` goals / 910 `hum` goals):
  - CPU own-goal share: `bot` (all L3) **19.3 %** pooled over 8 courts (12.1-23.2 % per court); `hum` (CPU L2 next to 3 HumanSim3)
    **3.4 %**. The BOWL `hum` "6/13 gate own goals" are almost all HumanSim3 own goals (`hum` HumanSim own share 22.5 %), not CPU ones.
  - Motion per CPU-minute (`bot`): stuck BOX **16.2** vs 7.2-8.1 elsewhere; underside BOX **20.4** vs CENTER 6.3, BOWL 7.9, HAUL 7.2,
    HAMMER 1.7, MINEFIELD 2.0, CRUSHER 1.9, SCRAPHEAP 1.6.
- WK-108b: K1 (`keeper_route`) is OFF, so it cannot be today's own-goal source; K3 strike guard ON.

## 2. Diagnosis (step 1)
Tools: two WK-93 recordings at HEAD 88509f9 (`tools/out/rec/WK-164_box_off`, `WK-164_bowl_off`; MatchRecorder now logs ball, bot
role/path per frame and touch / goal / underside / stuck events) and 15 headless 240 s diagnostic matches with a scratch recorder
(per-touch role + brain path + push direction, underside contacts, recover-path reasons, per-frame role share, K3 approach history).

**M1. The brawl danger reflex runs in Rocketball courts 35-46 % of CPU time.** `SportsMode.wk108_enclosed` is false (WK-108 measured
it off), so InputBot's out-of-arena look-ahead (0.6 s future point outside bounds - 80) is live in courts. Recover-path share of CPU
frames: BOX 45-46 %, BOWL 34-35 %, CENTER 34-36 %. Recover-path touches = 47 % of CPU touches on BOX. Seen directly in the BOWL
recording (f1150-1190): a CPU tracking back at 835 px/s toward its own goal trips the look-ahead 0.6 s before the end wall (f1184),
the recovery dives down-left at its floor landing point, clips the ball at (379, 707) and scores the own goal.
Recover path at the own-goal touch: 16 of 35 CPU own goals across the diagnostic runs.

**M2. Own goals are high-speed contacts the K3 guard already sees and cannot stop.** 14 of 17 CPU own goals (g-set) had the guard
steering at contact; touch speeds 670-1880 px/s, closing up to 3000. The reconstructed trip lead before contact is a median 0.27 s
(n 8, h-set), and the guard's own run lengths agree (21 vs 23, 39 vs 41, 63 vs 65 frames). At 1300-1800 px/s that is not enough
to clear ~100 px laterally or brake under the push threshold. Counterfactual on the same approaches: horizon 0.45 s -> median lead
0.36 s (+0.09 s); widening the cone (cos 0.0) adds less than the horizon.

**M3. THE BOX motion excess is geometry, not one brain path.** Underside contacts per CPU-minute by surface, BOX vs CENTER:
mid-block undersides 8.4 vs 3.3, ceiling 6.9 vs 1.6, goal-post bars 5.5 vs 1.5. The four hazard courts are CENTER minus the two
mid blocks and run 1.6-2.0. BOX stuck is up on every role/path (line_up 12.7 vs 7.9, keeper 21.9 vs 11.6, cover 15.3 vs 9.8 per
minute in state). Bumpers relaunch goats at 1400-2200 px/s in a court 47 % of CENTER's area (BOX recording f150-196).
Discriminating probe: `wk108_enclosed` ON (look-ahead off + ceiling guard + target clamp), BOX/BOWL seed 61: recover share
46 -> 1 % and 35 -> 5 %, but BOX stuck 16.1 -> 18.4, underside 21.5 -> 25.1 (boosted 3.9 -> 12.9), BOWL underside 7.1 -> 10.4.
Taking the reflex away does not lower BOX stuck / underside, so M1 is not the BOX cause.

## 3. Arms (each alone; rules not stacked)
| Arm | Change | Env `GB_WK164R3` |
|---|---|---|
| A0 | HEAD (control) | `0` |
| A0r | HEAD on other seeds (noise floor) | `0` |
| G | `wk108b_guard_turn_mult` 3.0 -> 2.0 (WK-164 "guard turn mult" A/B; WK-205b needs the settled value) | `g` |
| H | `wk108b_guard_horizon_s` 0.30 -> 0.45 (M2) | `h` |
| C | `Tuning.wk164_court_no_lookahead` (new InputBot switch): skip the out-of-arena look-ahead in Rocketball courts only (M1) | `c` |

Build: commit object `475ce16` = HEAD 88509f9 + `src/core/InputBot.gd`, `src/core/Tuning.gd`, `src/dev/MatchRecorder.gd` only
(temporary index + `git commit-tree`, `git archive`, hash-verified scratch copy). 201a harness (WK164Boot/Rec + HumanSim3), headless,
`--fixed-fps 120`, 240 s combat, goal cap 999, 2 lanes. Seeds: A0/G/H/C 71-72, A0r 81-82 (all fresh).
- `bot` = 2v2 all L3, all 8 Rocketball courts. `hum` = 3 HumanSim3 + CPU L2, CENTER / BOWL / BOX.
- Ladder = CENTER and BOX, L4 L4 vs L2 L2 (seed 73) and L2 L2 vs L4 L4 (seed 74), arms A0/G/H/C.
- Dropshot = BEACH / REEF / DOME, seeds 71-72, arms A0 and G (H and C never run in Dropshot by construction).

## 4. Bars, each with its OFF value and best case (from 201a/201b + the diagnosis)
| # | Bar | OFF (existing) | Best case | Bar (arm vs A0, same rig) | My prediction |
|---|---|---|---|---|---|
| P1 | CPU own-goal share, `bot` pooled 8 courts | 19.3 % (1684 goals); WK-108b best 17.9 % | ~3-4 % (every own goal the guard was already steering on prevented: 14/17) | **<= A0 - 4 pts and the A0 - arm gap > the A0r - A0 gap** (C, H) | C: -3 to -6 pts; H: -1 to -4 pts |
| P1h | CPU own-goal share, `hum` pooled | 3.4 % (31/910) | 0 % | <= A0 + 2 pts | flat |
| G-P | Sharp guard turns (>= 35 deg per 1/30 s while boosting) per CPU-min, `bot` | measure in A0 (WK-108b: 41 30-46 deg turns / 20 s scrum) | 0 at mult <= 2.3 (2.0 x 8 rad/s caps a 1/30 s step at 30.6 deg) | G: **<= 0.6 x A0**, and own share <= A0 + 3 pts | -50 to -80 % |
| W1 | WK-218: BOX stuck <= 1.5 x median of the other 7 courts (same arm) | 16.2 vs 7.56 -> **2.14x** (bar 11.3) | not reachable by a brain change: removing every keeper-in-mouth stuck episode leaves ~13.0 (1.72x) | report | C: 2.1-2.5x (probe went up) |
| W2 | WK-218: BOX underside <= 1.5 x median of the other 7 courts | 20.4 vs 2.01 -> **10.1x** (bar 3.0) | **unreachable by construction**: removing every boosted aim-up contact leaves ~11.6 (5.8x); even vs the block courts (CENTER/BOWL/HAUL median 7.2, bar 10.8) it fails | report | 9-13x |
| R | Rally median, `bot` pooled | 201 data per court 8.2-14.6 s | | in 8-20 s and A0 - 1.0 .. A0 + 3.0 s | C: +0-1.5 s |

**WK-218 is pre-declared as not passable in lane B.** Sections 2 M3 and the W1/W2 best cases show the accept ("within 1.5x of the
other courts' median") can't be met by any bot-brain change: the excess comes from the BOX's mid-height blocks, ceiling and post bars
in a small bumper court. It goes to court data (level-designer + game-designer). The batch still reports W1/W2 for every arm.

Guardrails (all pooled; per-court numbers reported only, since 201b showed per-court guardrails are noise-level at this n):
- **Goals/min** `bot` and `hum`: -10 / +15 % of A0.
- **Motion** `bot` pooled stuck/min and underside/min: <= 1.10 x A0.
- **Ladder**: the L4 team's goal share, pooled over the ladder runs: >= A0 - 10 pts.
- **Dropshot unchanged**: H and C: 0 look-ahead skips and the same knob values in every Dropshot run (code path is soccer-only).
  G (it does steer K5's net brake): CPU enemy-half frame share <= A0 + 1 pt, points/min -10/+15 %, motion <= 1.10x.
- 0 SCRIPT ERRORs, every run complete.

## 5. Decision rule
- C or H ships only if it passes P1 and P1h and every guardrail. If both pass, ship the larger P1 drop; the other is re-measured on
  top of it later (no stacking).
- G ships only if it passes G-P and every guardrail, and only if neither C nor H ships (else it is re-measured on top).
- W1/W2 never decide a ship. WK-218 is marked `[~]` with the court-data follow-up whatever happens.
- `wk108b_guard_turn_mult` for WK-205b = 2.0 if G ships, else stays 3.0 (settled either way).
- Fail: everything stays OFF / at today's values, WK-164 marked `[~]`.

## 6. Results (2026-11-21, after the batch; sections 1-5 unchanged)
**Ran:** 138 headless jobs x 240 s on build `475ce16`, 2 lanes, 0 SCRIPT ERRORs, 0 incomplete runs. Knob values were checked in every
run's meta: A0/A0r (False, 3.0, 0.30), C (True, 3.0, 0.30), H (False, 3.0, 0.45), G (False, 2.0, 0.30). Arm C skipped the look-ahead
593,930 CPU-frames in Rocketball and 0 in Dropshot.
Kept, not committed: `tools/out/wk/wk164/` (harness, `jobs.txt`, `batch.log`, `summary.json`, `summary.txt`, diagnostic scripts; raw
runs stay in the scratchpad).

| Bar | A0 | A0r (noise) | C | H | G | Pre-registered | Result |
|---|---|---|---|---|---|---|---|
| P1 CPU own share, `bot` 8 courts | 16.7 % (43/257) [12.7, 21.8] | 18.5 % (gap 1.8) | **19.4 %** (+2.7) | 17.3 % (+0.6) | 16.7 % (0.0) | C/H: <= A0 - 4 and > noise | **C FAIL, H FAIL** |
| P1h CPU own share, `hum` | 0.0 % (0/138) | 2.5 % (4/163) | 6.2 % | 0.8 % | **4.9 % (7/143)** | <= A0 + 2 | C FAIL, H pass, **G FAIL** |
| G-P sharp turns >= 35 deg / 1/30 s per CPU-min | 22.9 | 24.8 | 24.1 | 30.6 | **3.6 (-84 %)** | G <= 0.6 x A0 | G pass |
| G own share, `bot` | 16.7 % | | | | 16.7 % | <= A0 + 3 | G pass |
| Rally median `bot` | 9.94 s | 10.51 | 10.66 | 10.20 | 10.79 | 8-20 and A0 -1/+3 | all pass |
| Goals/min `bot` / `hum` | 4.02 / 5.75 | 4.05 / 6.79 | 3.88 / 6.08 | 3.98 / 5.38 | 4.20 / 5.96 | -10/+15 % | all pass (A0r `hum` +18 %) |
| Stuck/min `bot` | 8.69 | 8.64 | 8.87 | 8.77 | 8.56 | <= 1.10 x | all pass |
| Underside/min `bot` | 6.02 | 5.94 | **12.72 (2.1x)** | 6.34 | 6.23 | <= 1.10 x | **C FAIL** |
| Ladder: L4 team goal share | 44.6 % (n 83) | | 50.0 % | 47.1 % | 60.0 % | >= A0 - 10 | all pass |
| Recover-path share of CPU frames | 32.2 % | 32.5 % | **4.7 %** | 32.1 % | 32.9 % | (mechanism check) | C did what it says |
| K3 guard frames per CPU-min | 242 | 256 | 247 | **352 (+46 %)** | 264 | (report) | |
| Dropshot (G): points/min, stuck, underside | 3.67 / 11.4 / 2.5 | | | | 3.79 / 10.8 / 2.3 | -10/+15 %, <= 1.10 x | pass |
| Dropshot (G): CPU enemy-half share | **not measured** | | | | not measured | <= A0 + 1 pt | see reading 5 |
| W1 BOX stuck / other-court median | 16.97 / 7.75 = **2.19x** | 2.11x | 1.92x | 2.41x | 2.06x | <= 1.5x (report) | FAIL all, as predicted |
| W2 BOX underside / other-court median | 20.44 / 2.38 = **8.6x** | 9.6x | 2.6x* | 8.4x | 8.5x | <= 1.5x (report) | FAIL all, as predicted |

\* C's W2 ratio falls only because every other court's underside rose (median 2.4 -> 10.3); BOX itself got worse (20.4 -> 26.7).

**Readings**
1. **C (Rocketball look-ahead off) is refuted as an own-goal fix.** It removed the reflex (recover share 32 -> 4.7 %), but CPU own goals
   went up (+2.7 pts `bot`, 0 -> 6.2 % `hum`) and underside contacts doubled on every court (CENTER 6.6 -> 13.1, BOWL 6.8 -> 14.8, the
   blockless hazard courts 1.4-2.4 -> 7.7-10.3). The same direction as the section 2 `wk108_enclosed` probe. So the reflex was acting as a
   brake that keeps fast goats off ceilings and bars. My prediction (-3 to -6 pts) was wrong: the BOWL f1184 own goal is a real case, but
   without the reflex the same fast goat reaches the ball through the plan path instead.
2. **H (guard horizon 0.45) changes nothing that matters.** Own share 17.3 vs 16.7 %, with +46 % guard frames and +34 % sharp turns.
   This fits M2: the guard already sees these approaches ~0.27 s out, and 0.09 s more lead does not beat 1300-1800 px/s.
3. **G (guard turn mult 2.0) is the motion win, with the same `bot` own-goal share.** Sharp turns fell 84 % (22.9 -> 3.6) and `bot` own
   share stayed at 16.7 %. It failed P1h as written: 7 CPU own goals in 143 `hum` goals against A0's 0 in 138. A0 is the outlier
   there: A0r had 4/163 = 2.5 % and the 201a/b OFF arms 31/910 = 3.4 %, and A0r itself also fails the same bar. The bar was anchored on
   a single control with no CI, so it sits at the noise floor. That is a lesson, not grounds for a pass. Applied verbatim, G fails.
4. **WK-218 failed on every arm, as section 4 predicted.** BOX stuck 1.9-2.4x and underside 8.4-9.6x the other courts' median. No bot
   arm moved BOX's own numbers down.
5. **Rig defects (honest list).** (a) The Dropshot enemy-half counter recorded nothing: it filtered goal zones by `style != hidden`, and
   Dropshot's floor strips are `hidden`. So G's K5 crossing guardrail is unmeasured; its other Dropshot guardrails pass. (b) The A0 ladder
   shows the L4 team scoring only 44.6 % against L2 (n 83, two runs per court). Rocketball difficulty may not be ordered at all: one seed
   per orientation is far too few to say. It is worth a look (report only).

**Verdict (section 5, applied verbatim): nothing ships.**
- `wk164_court_no_lookahead` stays **false**. Arms G/H stay env-only (`GB_WK164R3`).
- `wk108b_guard_turn_mult` stays **3.0**. That is the settled value for WK-205b.
- WK-164 `[~]`, WK-218 `[~]`.

**Follow-ups (filed in BACKLOG):**
- **WK-164b**, the game-designer's call: re-rule P1h for arm G with a CI-based bar (e.g. upper Wilson bound <= OFF pooled + 3 pts on
  >= 400 `hum` goals) and run a confirmatory G-only batch on fresh seeds. Also measure the Dropshot enemy-half share with the counter
  fixed. If G passes, set 2.0 before WK-205b's A/B.
- **WK-218b**, level-designer + game-designer: the BOX excess is court data. Candidates are raising or shrinking the mid-height blocks,
  or matching CENTER's block height ratio. The evidence: the blockless courts run 1.4-2.4 underside/min, and BOX blocks + ceiling + post
  bars run 2.5-4x CENTER's per-surface rates. Accept as written in WK-218.

## 7. WK-164b prereg (2026-11-21, written BEFORE any WK-164b data; sections 1-6 unchanged)
Question: does arm G (`wk108b_guard_turn_mult` 2.0) pass the director's re-ruled couch bar (DECISIONS 2026-11-21 "WK-164b BAR
PRE-REGISTERED") on fresh seeds, and still pass every other section 4 G bar / guardrail?
- **Arms:** OFF (`GB_WK164R3=0`: knobs (False, 3.0, 0.30)) and G (`GB_WK164R3=g`: (False, 2.0, 0.30)). Nothing else varies.
- **Build:** HEAD at launch (= this prereg commit) via temporary index + `git commit-tree` + `git archive`, hash-verified scratch copy.
  No working-tree changes from any agent. Rig = the WK-164 harness (`tools/out/wk/wk164/harness`), all other `GB_` env arms unset,
  headless, `--fixed-fps 120`, 240 s combat, goal cap 999, 2 lanes, arms interleaved per seed.
- **Rig fix (section 6 reading 5a):** the Dropshot enemy-half counter reads the `goal_zone` group directly (both floor strips are
  `hidden`); net line = midpoint of the team-0 / team-1 strip centres (the line `SportsMode._wk108b_net_x` uses). It also counts
  crossings (a CPU entering the enemy half) and logs the zone count. One smoke run on seed 7 (never counted) checks it before the batch.
- **Seeds (fresh; not used by 201a/b, 164, 226 or the brawl batches):**
  `hum` (3 HumanSim3 + CPU L2) seeds 121-128 x CENTER / BOWL / BOX = 24 runs per arm; `bot` (2v2 L3) seeds 121-122 x 8 courts = 16;
  ladder CENTER / BOX, L4 L4 v L2 L2 seed 123 + L2 L2 v L4 L4 seed 124 = 4; Dropshot BEACH / REEF / DOME seeds 121-122 = 6.
  100 jobs.
- **n:** expected ~570 G `hum` goals (WK-164 G: 143 in 6 runs). Top-up rule: if G has < 400 `hum` goals, seeds 129, 130, ... are added
  to BOTH arms' `hum` set (3 courts each) until G >= 400. Nothing else is added; no run is dropped or re-run.
- **Frozen bars (G vs this batch's OFF unless stated):**

| # | Bar | Rule |
|---|---|---|
| P1h-b | Couch CPU own-goal share, `hum` | Wilson 95 % upper bound of G <= pooled OFF + 3 pts; pooled OFF = (31 + OFF k) / (910 + OFF n) (201a/b OFF + this batch's OFF `hum`); G `hum` goals >= 400 |
| G-P | Sharp guard turns (>= 35 deg per 1/30 s while boosting) per CPU-min, `bot` | G <= 0.6 x OFF |
| G-own | CPU own-goal share, `bot` | G <= OFF + 3 pts |
| R | Rally median, `bot` | 8-20 s and OFF - 1 .. OFF + 3 s |
| GPM | Goals/min `bot` and `hum` | -10 / +15 % of OFF |
| M | Stuck/min and underside/min, `bot` pooled | <= 1.10 x OFF |
| L | Ladder: L4 team's goal share | >= OFF - 10 pts |
| DS | Dropshot: CPU enemy-half frame share; points/min; stuck and underside | <= OFF + 1 pt; -10/+15 %; <= 1.10 x |
| E | Rig | 0 SCRIPT ERRORs, every run complete, the arm's knob triple in every run's meta, 2 zones seen in every Dropshot run |

  W1/W2 (BOX) are reported only, as in section 5. Crossings per CPU-min are reported, not gated.
- **Predictions:** OFF `hum` ~3 % (pooled ~3.3 %, bar ~6.3 %). G's point estimate 3-5 %; at n ~570 the Wilson upper sits ~1.8-2 pts
  above it, so G passes only if its point estimate is <= ~4.5 %. G-P passes (-80 %). Dropshot enemy-half share < 2 % in both arms (K5).
- **Decision:** every bar passes -> `wk108b_guard_turn_mult` = 2.0 (that Tuning hunk only), DECISIONS entry, one WK-93 Rocketball
  recording looked at for bot motion. Any bar fails -> 3.0 stays, WK-164b marked tried.

## 8. WK-164b results (2026-11-21, after the batch; sections 1-7 unchanged)
**Ran:** 100 / 100 headless jobs x 240 s on build `c7afee3` (temp-index commit of prereg HEAD 11c21be's tree, 476 blobs hash-verified),
2 lanes, 0 SCRIPT ERRORs, 0 incomplete runs, every run's knob triple = its arm's. G had 594 `hum` goals, so the top-up rule never fired.
Rig check before the batch (seed 7, not counted): the fixed Dropshot counter sees 2 zones; with K5 on, 0 enemy-half frames in 60 s; with
`wk108b_dropshot_side` forced off, 37 % enemy-half frames and 24 crossings, so the counter can fire. Kept, not committed:
`tools/out/wk/wk164b/` (harness, jobs, batch.log, summary.json / summary.txt, smoke runs; raw runs in the scratchpad).

| Bar | OFF (this batch) | G | Frozen bar | Result |
|---|---|---|---|---|
| P1h-b couch CPU own share, `hum` | 11/561 = 1.96 % [1.1, 3.5]; pooled with 201a/b 42/1471 = 2.86 % | 18/594 = 3.03 %, Wilson [1.93, **4.74**] | upper <= 2.86 + 3 = **5.86 %**, n >= 400 | **pass** |
| G-P sharp turns / CPU-min, `bot` | 24.08 | **2.95** (0.12x, -88 %) | <= 0.6x | pass |
| G-own CPU own share, `bot` | 21.8 % (55/252) | 18.4 % (44/239) | <= OFF + 3 | pass |
| R rally median, `bot` | 11.25 s | 11.59 s | 8-20 and OFF -1/+3 | pass |
| Goals/min `bot` / `hum` | 3.94 / 5.84 | 3.73 (-5.2 %) / 6.19 (+5.9 %) | -10/+15 % | pass |
| Stuck / underside per CPU-min, `bot` | 9.16 / 5.57 | 8.86 / 5.51 | <= 1.10x | pass |
| Ladder L4 team goal share | 50.0 % (n 72) | 51.9 % (n 77) | >= OFF - 10 | pass |
| Dropshot CPU enemy-half frame share | 0.82 % | 1.05 % (+0.23 pt) | <= OFF + 1 pt | pass |
| Dropshot points/min | 3.54 | 3.92 (+10.6 %) | -10/+15 % | pass |
| Dropshot stuck / underside | 11.53 / 2.16 | 11.18 / 2.08 | <= 1.10x | pass |
| Rig (errors, complete, knobs, 2 DS zones) | ok | ok | | pass |
| W1 / W2 BOX (report) | 1.92x / 11.1x | 2.02x / 11.2x | report | fail both arms, as section 4 predicts |

Dropshot net crossings (CPU entering the enemy half, report only): OFF 27 (0.28 per CPU-min), G 39 (0.41 per CPU-min).

**Readings**
1. G passes every frozen bar. Its couch CPU own-goal share is a little above this batch's OFF (3.03 vs 1.96 %) but inside the
   201a/b OFF rate (3.4 %), and its Wilson upper (4.74 %) is 1.1 pts under the bar. The section 6 "fail" was the single-control anchor.
2. The motion win replicates: sharp guard turns -88 % (WK-164 -84 %), guard frames flat (245 vs 255 per CPU-min).
3. `bot` CPU own share moves around a lot between seed sets (OFF 21.8 % here, A0 16.7 % in WK-164), so the G-own bar has slack, not proof.
4. Dropshot: G crosses the net a bit more (39 vs 27 crossings, +0.23 pt of frames). That is inside the bar, and both arms stay near 1 %
   enemy-half time (K5 holds). WK-205b (the "invade" ruling) will change that behaviour anyway.

**Verdict:** G ships. `wk108b_guard_turn_mult` = 2.0 (the settled value for WK-205b). WK-164b done.
