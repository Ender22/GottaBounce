# WK-230: Rocketball dead-ball fetch: diagnosis, rule, and pre-registered A/B (2026-11-21)

**Owner / builder:** gameplay-programmer · **Bars:** game-designer may amend sections 3-5 BEFORE any batch data, never after ·
**Backlog:** WK-230 [P2][S] (lane S; touches lane B's `InputBot.gd` with its own `# WK-230` hunks) · **Switch:** `Tuning.wk230_dead_ball_fetch`
(default **false**), env `GB_WK230=0/1` · **Code:** `src/modes/SportsMode.gd` (`_wk230_*`, `wk230_fetch_state` / `wk230_ball_dist` /
`wk230_ball_rel`), `src/core/InputBot.gd` (`_wk230_state`, `_wk230_floor`), `src/core/Tuning.gd` (WK-230 block).
**Code:** committed OFF in `ef660fc`. **Status of this file:** sections 1-5 written and committed BEFORE any A/B data. Section 6 is filled in after the batch. Nothing above
section 6 may change after data.

---

## 1. Why the brain leaves a dead ball alone (diagnosis)

Inputs: WK-201c raw runs (`tools/out/wk/wk201c/raw`, `raw2`: 56 bot kickoffs with a first touch > 6 s after the whistle, listed by a
scratch script), the two §9.13.2 doorstep cases (`htfbot.box.84` stage 14, `htfbot.hammer.86` stage 11), and live probes in the
rendered game (port 9102): a dead ball placed by `PhysicsServer2D` state on THE BOX and CENTER PITCH while the four L3 CPUs keep
playing, with every bot's objective role, cached aim, emitted aim, fuel and danger flags logged at 10 Hz.

**Where the long waits sit.** Resting on the floor (under the serve point, x = 1400, or 160-290 px from a mouth), resting on top of a
mid-court block / carom, or in the slot between a carom top (y 380) and the ceiling (y 210) on CENTER / BOWL (the 27.3 s A0 case:
ball at 1073, 299-318 for the whole wait). Not mid-air. By the touch height of the 56 bot kickoffs over 6 s in WK-201c's raw / raw2: ~45
floor balls (y >= 1100 on the 1,350-floor courts), ~6 low / mid (BOX floor y 938, block tops), 5 carom-top slot balls (y 317-321), and
the slot cases include the longest wait (27.3 s; the others 9.35, 7.93, 7.46, 7.37 s).

Five mechanisms, in the order they bite:

| # | Mechanism | Where | Evidence |
|---|---|---|---|
| M1 | **The WK-108 line-up orbit never closes on a still ball.** The strike point sits `BOT_APPROACH_OFFSET` 150 px behind the ball, inside the avoid clearance 1.6 x (60 + 44) = 166 px, so `_avoid_ball_waypoint` always orbits. Its radius is 1.8 x 166 = 300 px, more than `BOT_ON_BALL_DIST` 240 px, so the "close and behind -> drive through" test is reached only by overshoot or by a ball that moves into the goat. A live ball comes to the chaser; a dead one never does. | `_bot_objective_raw`, `_avoid_ball_waypoint` | BOX probe, ball on a block: the rank-0 `line_up` chaser hovered 238-320 px from it for 3 s |
| M2 | **Strike points inside the floor / block.** The ball-to-goal line from a resting ball points up, so "behind" (and the drive-through point of a defender's clear) lies below the floor top or inside the block. | same | e.g. BOX floor ball (1437, 937): team 0's `behind` = (1333, 1046), floor top 1000 |
| M3 | **InputBot reflexes turn the approach away.** (a) Rocketball courts are not `bot_enclosed_court` at HEAD (WK-164 arm C did not ship), so the brawl out-of-arena look-ahead (0.6 s) and the void look-ahead (0.45 s, a ray started inside the floor sees "no ground") put a goat diving at a floor ball, or flying at a wall-side ball, into the danger recovery. (b) The 240 px feeler `_steer` sees the floor / block / ceiling just past a resting ball and rotates the thrust off it. | `InputBot._in_danger`, `poll` | probes: decision aim at the ball, emitted aim pointing away for > 1 s; `_in_danger` true in most approach frames |
| M4 | **Slot balls drain the tank.** A ball on a CENTER / BOWL carom top leaves a 170 px corridor under the ceiling. Goats boost up ~1,000 px, fall under the refuel floor, dive back to the floor to refuel, repeat. | refuel rhythm in `_decide` | CENTER probe: 2 of 30 placements untouched after 12 s (OFF), roles dominated by `cover+dive` / `line_up+dive` |
| M5 | **Roles.** The sticky keeper leaves the mouth only for a ball within `wk108b_keeper_challenge` 300 px; a doorstep ball at 273-290 px from the mouth plane is outside it. Supporters hold cover points. Only the rank-0 chaser of each team goes, into M1-M4. | `_keeper_point`, `_support_point` | `htfbot.box.84` st 14: at the touch both team-1 goats were at the far end (205, 393 px x), team 0 at 106 / 666 px from the ball |

Checked and **not** a cause: the K3 strike guard (it only trips on a push at the own goal; the new rule never asks for one), K5
(Dropshot only), the gate states (mode 0: the gates are open from 3.5 s; HT / HTF: a touch opens them).

Live baseline (OFF, the scratch probe of section 6.0): THE BOX 16 of 47 placements touched only after 3 s (max 9.4 s); CENTER PITCH 13 of
30, 2 untouched at 12 s (both in the carom-top slots).

## 2. The rule (built; OFF by default)

**Dead ball.** `SportsMode._wk230_tick` (per COMBAT physics tick, soccer only): the timer counts while no goat touches the ball, no
kickoff hang runs and the ball stays within `wk230_idle_radius` (250 px) of where the window began; leaving that circle restarts the
window there. Speed is not used: a resting ball on a trampoline floor bounces at up to 1,000 px/s but rises only ~215 px. The timer
runs with the rule OFF too (read-only; `wk230_eps` counts windows reaching the threshold).

**Fetchers.** After `wk230_idle_s` (1.5 s) each team's living CPU nearest the ball fetches (a CPU under `wk230_lowfuel` 15 fuel
counts as 600 px farther: it is about to dive to refuel). So at most one goat per team, never two teammates: the fetcher's teammate
takes a support role (rank forced >= 1). Humans never get the role (a nearer human is free to play it). The pick is sticky: it is re-made
only on a touch (the window resets), the fetcher's death, or every `wk230_fetch_turn_s` (4 s) without a touch, and then the current
fetcher keeps the job unless its teammate is nearer. Tried and dropped during the build: a single global fetcher (worse than OFF on
CENTER's carom-top "slot" balls: one goat at a time climbs ~1,000 px, runs dry, dives back to refuel) and a forced hand-off to the other
CPU after 3 s (it gave a refuelled fetcher's job to a goat 1,400 px away).

**Fetch target** (`_wk230_fetch_target`, replaces the role; `_below_ceiling` is skipped):
1. **Straight at the ball** from where the goat is, if that push does not go at its own goal (same cone as the K3 guard,
   `wk108b_guard_cos`), not into a closed gate (only before the whistle in mode 0, or before a hit-to-open lift), and a goat body can
   travel to the contact point (shape cast).
2. Otherwise **set up first** on the preferred side: in its own half the clear (away from its goal: the keeper's clear), in the other
   half a shot (or back toward the court centre if the gate is closed). The push is turned in 20 deg steps (up to 80 deg) until a goat
   fits at the contact point and at a set-up point `wk230_standoff_px` (90 px) behind it. If the line to the set-up point would clip the
   ball, the goat orbits at that radius (55 deg steps, chord ~170 px clear of the ball centre).
3. Every leg is flown as an **arrive**: wanted velocity toward the point at clamp(distance x `wk230_arrive_gain` 4/s, min, 1,200 px/s)
   (min 500 px/s on the drive), thrust along (wanted - current velocity).

**InputBot (fetcher only, read through `wk230_fetch_state` / `wk230_ball_dist` / `wk230_ball_rel`):** no brawl out-of-arena / void
look-aheads (Rocketball has no void); no ascent detour / feeler steer on a leg the mode shape-cast as clear; its refuel floor
(`_wk230_floor`) is 2 within `wk230_near_px` (350 px) of the ball (it spends its last fuel on the touch) and, farther out, at least the
fuel the climb needs: `wk230_climb_fuel_per_px` 0.05 x the height the ball sits above it + `wk230_climb_reserve` 15, capped at
`wk230_climb_fuel_cap` 75 (so it bounces up a full tank before climbing ~1,000 px to a carom-top ball, instead of running dry
halfway). The fetcher re-plans every `wk108b_replan_s` (0.08 s) through `bot_replan_interval`, whether or not WK-108b K2
(`wk108b_fast_replan`, **false** at HEAD) is on: on the L3 reaction tick alone its arrive aim was held 0.3-0.6 s, i.e. 400-840 px at the
1,400 px/s a trampoline bounce gives.

OFF (`wk230_dead_ball_fetch` false) is the WK-108b brain byte for byte: `_wk230_fetcher` stays -1, every InputBot hook returns 0 /
false, and the timer only reads positions (no RNG, no physics writes).

**Rendered check (port 9102, ON):** see section 6.0.

## 3. A/B design (prepared, NOT run: the headless slot is busy with WK-226's replication)

**Build.** Temporary index -> `git commit-tree` -> `git archive` of the commit that carries this prereg, to
`tools/out/wk/WK-230_data/build/proj`; tracked files under src/ scenes/ levels/ project.godot hash-verified; class cache copied from the
repo; MCP autoload stripped; custom user dir. Hash in `tools/out/wk/WK-230_data/build/BUILD.txt`.
**Rig.** The WK-201c harness (`WK201Boot` / `WK201Rec` / `HumanSim3`) copied to `scratch_test/`; the recorder's only change is two
stage keys (`wk230_eps`, `wk230_fetch_ticks`) and the wk230 knobs in `meta.tuning` (`tools/out/wk/WK-230_data/harness`).
Headless, `--fixed-fps 120`, 240 s combat, goal cap 999, wall 800, timeout 900, `run_jobs.sh -P 2`. Every other `GB_*` unset, so
`sports_gate_open_mode` stays at HEAD's **0** (timed gates).

| Block | Seats | Courts | Seeds | Runs per arm |
|---|---|---|---|---|
| `bot` | 2v2 L3 | CENTER, BOWL, BOX, HAMMER YARD, MINEFIELD, THE SCRAPHEAP | 231-240 | 60 |
| `hum` | 3 HumanSim3 + CPU L2 | CENTER, BOWL, BOX | 231-235 | 15 |
| `lad` | L4 L4 v L2 L2 and L2 L2 v L4 L4 | CENTER, BOX | 241-242 | 8 |
| smoke (E only, not counted) | Dropshot BEACH 2v2 L3, 120 s | | 243 | 1 |

Arms OFF (`GB_WK230=0`) and ON (`GB_WK230=1`), seed-matched, interleaved per seed: **168 runs, ~3 h on 2 lanes.** Seeds 231-243 are
fresh (WK-201a/b/c used 7-110, WK-164 71-82, WK-164b 121-130). Jobs: `tools/out/wk/WK-230_data/harness/mkjobs.py` -> `jobs.txt`.
- **n:** expected ~1,075 `bot` kickoffs per arm (WK-201c mode-0 runs: 1,971 kickoffs in 110 runs). **Top-up (decided by the count
  alone):** if ON has < 1,000 `bot` kickoffs, add seeds 244, 245, ... on all six `bot` courts for both arms until ON >= 1,000.
- An incomplete run or a run whose `meta.tuning.wk230_dead_ball_fetch` is not its arm's value is reported and excluded, not re-rolled.
- Stats: `tools/out/wk/WK-230_data/harness/wk230_stats.py batch <raw>` (definitions in its docstring; dry-run on the WK-201c data).

## 4. Frozen bars

Definitions (as WK-201c Phase 0 / §9.15 where they overlap): T = 3.5 s ball clock. **cf** = first stage touch at or after T, minus T;
a stage whose goal (or end) comes first is censored. **P1** counts observed cf > 8.0 s. **D8** = untouched stretches > 8.0 s
anywhere in a stage (GO -> first touch, touch -> touch, last touch -> goal / stage end). Own share = own goals / goals. Rally = median
goal ball clock. Stuck / underside = CPU motion-health episodes per CPU-minute.

**OFF values at the planned n, computed before data** (WK-201c mode-0 runs A0 + A0r on build 0296e79, split per court into two
disjoint halves of the planned size, 1,000 draws; `wk230_stats.py noise`): pooled OFF `bot` (1,971 kickoffs) P1 7 (0.36 %), D8 75
(0.038 per kickoff), own 20.4 %, rally 10.32 s, 4.23 goals/min, stuck 9.21 and underside 5.97 per CPU-min; `hum` (954 kickoffs) CPU own
goals 21 / 914 = 2.3 %, 5.71 goals/min. **Per half (~985 kickoffs): P1 median 4 (p10 2, p90 5, range 0-7); D8 median 37 (p10 32,
p90 43).**

| # | Bar | Scope | OFF (per half) | Line (ON vs this batch's OFF) | No-effect false-fail rate |
|---|---|---|---|---|---|
| **P1** | kickoffs with first touch > 8 s after the whistle | pooled `bot` | ~4 per 1,000 | **ON <= 2, on >= 1,000 ON kickoffs** | (needs an effect: a no-effect arm passes ~30 %; P2 carries the power) |
| **P2** | D8 untouched stretches > 8 s per kickoff | pooled `bot` | 0.038 | **ON <= 0.3 x OFF** | ~0 (OFF has 25-49 per half) |
| G1 | own-goal share | pooled `bot` | 20.4 % | ON <= OFF + 4 pts | 1.6 % |
| G2 | rally median | pooled `bot` | 10.3 s | OFF - 1.5 .. OFF + 3.0 s | 0 % |
| G3 | goals / min | pooled `bot` | 4.23 | 0.90 .. 1.15 x OFF | 0 % |
| G4 | CPU stuck / CPU-min | pooled `bot` | 9.21 | <= 1.10 x OFF | 0 % |
| G5 | CPU underside / CPU-min | pooled `bot` | 5.97 | <= 1.10 x OFF | 0 % |
| G6 | couch CPU own goals / goals | pooled `hum` | 2.3 % | Wilson 95 % upper of ON <= OFF + 5 pts | 0.4 % |
| G7 | goals / min | pooled `hum` | 5.71 | 0.90 .. 1.15 x OFF | 0.9 % |
| G8 | L4 team's share of goals | `lad` | 50 % (WK-164b n 72) | ON >= OFF - 10 pts | ~4 % (binomial, n ~150 per arm; no WK-201c ladder runs to resample) |
| E | rig | all | | 0 SCRIPT ERRORs; every run complete; knob = arm in every meta; ON `bot` `wk230_eps` > 0 and `wk230_fetch_ticks` > 0; the Dropshot smoke ON has `wk230_eps` = 0 | |

Family-wise no-effect false-fail of G1-G8 together: ~7 %.

**The P1 line at integer granularity (lesson b4b48b8), before data.** The backlog accept said "0 of >= 1,000". At a plausible best case
(the rule removes ~90 % of the > 8 s kickoffs: expected 0.36 per 1,000) P(>= 1) = 0.30; at 70 % removal (1.08) P(>= 1) = 0.66. So the
line is restated as a rate: **<= 2 per >= 1,000 (<= 0.2 %)**. P(fail) = P(>= 3) is 0.006 at 0.36 expected, 0.095 at 1.08. A no-effect
arm (~3.6 expected) passes P1 about 30 % of the time, which is why P2 (25-49 OFF events per half) is the bar that shows the effect.
Per-court numbers are reported, never gated (WK-201c: per-block guardrails were noise at this n).

**Risks written down now.**
1. Slot balls (CENTER / BOWL carom tops): the fetch still needs a precise climb into a 170 px corridor, and the section 6.0 probes show
   no gain there. **Reachability, computed before data** from the OFF runs above, by where the stretch ended (touch height): D8 = 58
   floor + 9 mid / block + 7 slot + 1 stage end; P1 = 5 floor + 2 slot. If ON removes every floor / mid case and no slot case, P2 lands
   at ~0.11 x OFF (line 0.3 x: needs >= ~78 % of the floor / mid stretches gone) and P1 at ~1.0 per 1,000 expected (P(>= 3) ~0.08).
   If P1 or P2 fails, the cases will be listed with their resting spots.
2. The fetcher skips the brawl look-aheads and the feeler steer on clear legs: more wall / ceiling contact is possible -> G4 / G5.
3. More decisive clears from the mouth -> goals/min and rally could move (G2 / G3 / G7).
4. G6 couch: the one CPU now fetches dead balls near humans too.

## 5. Decision rule
- **Ship** (`wk230_dead_ball_fetch` default true, that Tuning hunk only) only if P1, P2, G1-G8 and E all pass. Then a WK-93 Rocketball
  recording (ON) looked at for bot motion, a DECISIONS entry, BACKLOG / STATUS.
- **Any fail:** the switch stays false, WK-230 marked `[~]` with the failing bar and the per-court / resting-spot breakdown. No re-rule
  after data.
- WK-201c (§9.13.2 escalation, "fix WK-230 and re-run only P2c") may reuse this rule only after it ships.

## 6. Results

### 6.0 Before the batch: rendered check + live probes (ON, port 9102; not A/B data, nothing in sections 3-5 depends on it)

**Rendered strip (THE BOX, the `htfbot.box.84` doorstep case).** A dead ball placed at (1437, 937) on the floor, 273 px from the blue
mouth, all four goats CPU (seat 0 swapped to an L3 InputBot for the test, so it still wears its P1 tag), rule ON, real time, viewport
grabbed every 0.2 s: `tools/out/wk/WK-230_strip_a/` (24 frames + `rows.json`), sheet `tools/out/wk/WK-230_strip_a_sheet.png`. Looked at:
for 1.5 s BILLY (red) and ZIGGY (blue) hover near the blue mouth in `line_up` / keeper spots without touching the ball (M1 on screen); at
1.47 s both become fetchers; BILLY dives onto it and touches it at **1.87 s (0.40 s after the fetch starts)**; the ball is back in play by
2.1 s.

**Live probes, final build** (scratch probe `probe.gd`: dead ball placed by `PhysicsServer2D` while the CPUs keep playing; 6 placements
per spot; time to the first touch after placement; 99 = untouched at 12 s). OFF = the same probe on HEAD's brain.

| Court / spots | OFF: n, > 3 s, > 8 s, untouched | ON: n, > 3 s, > 8 s, untouched |
|---|---|---|
| THE BOX, all 5 spots | 47, 16, 4, 0 | 30, 4, 1, 1 |
| THE BOX floor (both doorsteps, centre) | 30, 7, 1 (max 8.9 s) | 18, 1, 0 (max 3.3 s) |
| THE BOX block tops | 17, 9, 3, 0 | 12, 3, 1, 1 |
| CENTER PITCH, all 5 spots | 30, 13, 2, 2 | 30, 13, 4, 1 |
| CENTER floor (serve point, both doorsteps) | 18, 5, 0 (max 7.6 s) | 18, 6, 0 (max 5.9 s) |
| CENTER carom-top slots | 12, 8, 2, 2 | 12, 7, 4, 1 |

Reading: floor and doorstep balls (~45 of the 56 long WK-201c waits) get touched sooner; balls in CENTER's carom-top slots do not
improve (both arms leave 1-2 of 12 untouched at 12 s). That is section 4's risk 1, and the reason P1 is a rate bar.

### 6.1 A/B result (gameplay-programmer, 2026-11-21; build 1a2bcf0 = tree of ccbc952; sections 1-5 unchanged)
- **Ran:** smoke 60 s CENTER `bot` per arm (seed 7, not counted): complete, 0 SCRIPT ERRORs, knob False / True, fetch ticks 0 / 26. Batch
  168 / 168 runs, 19:02-21:52, 2 lanes, every run exit 0 and 0 SCRIPT ERRORs, 0 incomplete, 0 knob mismatches. ON `bot` kickoffs 1,050
  (>= 1,000: no top-up). Arms read as independent samples (the headless sim is not deterministic run to run; nothing is paired).
  Files: `tools/out/wk/WK-230_data/` (`raw/`, `harness/summary.txt`, `harness/batch.log`, `smoke/`).
- **Verdict (section 5, applied as written): NOT SHIPPED.** P1 fails by one kickoff and P2 fails; every guardrail and E pass.
  `wk230_dead_ball_fetch` stays **false**.

| # | Bar | OFF | ON | Line | |
|---|---|---|---|---|---|
| P1 | kickoffs, first touch > 8 s after the whistle, pooled `bot` | 8 / 1,030 | **3 / 1,050** | ON <= 2 on >= 1,000 | **FAIL** |
| P2 | untouched stretches > 8 s per kickoff, pooled `bot` | 0.0466 (48) | **0.0257 (27) = 0.55x** | ON <= 0.3 x OFF | **FAIL** |
| G1 | own-goal share, `bot` | 20.1 % | 18.3 % | <= OFF + 4 pts | pass |
| G2 | rally median, `bot` | 10.63 s | 11.00 s | OFF -1.5 .. +3.0 s | pass |
| G3 | goals / min, `bot` | 4.04 | 4.12 | 0.90-1.15 x | pass |
| G4 | CPU stuck / CPU-min, `bot` | 9.31 | 9.06 | <= 1.10 x | pass |
| G5 | CPU underside / CPU-min, `bot` | 6.12 | 6.15 | <= 1.10 x | pass |
| G6 | couch CPU own goals / goals, `hum` | 2.46 % (9/366) | 2.54 % (9/354) | Wilson upper <= OFF + 5 pts | pass |
| G7 | goals / min, `hum` | 6.10 | 5.90 | 0.90-1.15 x | pass |
| G8 | L4 team's goal share, `lad` | 51.8 % (141) | 50.0 % (170) | >= OFF - 10 pts | pass |
| E | rig | | | errors 0, complete, knobs, ON `bot` eps 223 / fetch ticks 3,724, Dropshot smoke ON eps 0 | pass |

- **Readings (none changes the verdict):**
  1. **The tail moved, not enough.** Longest kickoff wait OFF 82.5 s (CENTER carom slot) / 18.3 s, ON 11.1 s. P1 OFF 8 = 3 slot + 4 floor +
     1 mid; ON 3, all floor (BOWL 11.1, HAMMER 10.2, MINEFIELD 8.8 s). D8 by resting spot: slot 7 -> 1, mid 4 -> 3, floor 36 -> 23
     (-36 %), stage end 1 -> 0.
  2. **Opposite of the risk written in section 4:** slot balls were fixed in the batch (7 -> 1) while floor balls, the bulk, fell only a
     third. Section 4 needed >= ~78 % of the floor / mid stretches gone for P2.
  3. OFF's P1 (8 / 1,030 = 0.78 %) ran above the WK-201c baseline used in the prereg (0.36 %); ON 0.29 %.
  4. Per court, D8 per kickoff fell on all six (CENTER 0.084 -> 0.043, BOWL 0.057 -> 0.021, BOX 0.009 -> 0, HAMMER 0.051 -> 0.035,
     MINEFIELD 0.071 -> 0.053, SCRAPHEAP 0.020 -> 0.012). Couch `hum` runs: ON had 0 dead-ball windows (OFF 4): humans touch first.
  5. Every guardrail is flat or better (own goals -1.8 pts, stuck -3 %).
- **Next (designer's call; nothing re-ruled):** the floor-ball fetch is the gap. Candidates the data points to: a lower idle time than
  1.5 s for floor balls, or making the WK-108 line-up close on a still ball (M1) for every chaser instead of one fetcher. A new run
  needs a new prereg.
