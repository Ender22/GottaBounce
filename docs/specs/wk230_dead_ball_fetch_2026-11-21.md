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

---

## 7. WK-230b: settled-ball strike for every chaser, on top of the WK-230 fetch (game-designer, 2026-11-21)

**Status:** written before any WK-230b data, on b85317e. Sections 1-6 are unchanged and stay as they are. **7.4-7.6 (bars, A/B and
decision) are frozen from this commit.** Phase 0 data (7.3) may shape the BUILD, and only the knobs named in 7.2; it never changes a bar,
n or seeds. Switch: `Tuning.wk230b_settled_strike` (default **false**), env `GB_WK230B=0/1`. Builder: gameplay-programmer (lane S, plus
its own `# WK-230b` hunks in lane B's `InputBot.gd`).

### 7.1 The call: (b) on top of the WK-230 fetch. (a) is rejected.

**Player fantasy.** A loose ball is the loudest invitation on the court. The nearest goat sees it stop, swings round over the top to the
right side, and commits: a dive or header straight through it, popping it off the trampoline floor back into play. The rival's nearest
goat does the same, and the two meet at the ball in a scramble, which is funny and fine. What must never show: a goat circling a still
ball at arm's length, a pause followed by an instant snap that reads as a timer firing, or two teammates on one ball.

**Core verbs exercised:** FLY / BOOST (the swing over the top and the committed dive), BOUNCE (a floor ball is struck down into the
trampoline and pops up; the goat bounces off after it), Pillar 2 constant motion (no stalled ball, no loitering goat). SUPER is allowed
on the strike (InputBot's existing choice) but not required.

**Why not (a), a shorter idle time for floor balls:**
1. **The arithmetic is weak.** Cutting `wk230_idle_s` from 1.5 s to x moves an armed fetch earlier by only (1.5 - x) s. An ON stretch
   that still passed 8 s had either a fetcher failing for >= 6.5 s after arming, or a window that never armed. An earlier start of
   0.5-0.75 s fixes neither. It only converts stretches that ended within 8.0-8.75 s.
2. **The fantasy cost grows with use.** The fetch is a role switch on a timer. Every firing is a visible "hover, then snap". A shorter
   timer fires it on more balls.
3. **Blast radius.** At 0.75 s the window also arms on balls that are only briefly slow in live play (a hop at the top of an arc, a
   ball rocking in BOWL's dish), and hands them to the fetch geometry instead of the line-up that owns shot quality.

**Why (b) is the root fix, and why the WK-230 fetch stays (so this is (c) without (a)):**
- (b) removes M1 for every chaser from the first moment the ball settles, through behaviour that reads as natural: approach, swing
  round, commit. It also covers what (a) wanted (an earlier reaction) without a role switch, and it covers balls that drift too much
  for the WK-230 window ever to arm (see 7.3, class N).
- (b) alone would leave M4 (slot balls) and M5 (keeper range). The WK-230 fetch fixed slot balls in the batch (7 -> 1) and passed every
  guardrail, so it stays as the backstop at its built values (`wk230_idle_s` 1.5 s unchanged). With (b) working, the fetch should fire
  rarely; `wk230_eps` ON vs OFF is reported to show this.
- **A note against the WK-230 floor set-up (pillar: no standable ground):** "arrive and hold at a point 90 px behind a floor ball" asks a
  goat to hover low over a trampoline floor that launches it 640 px every time it touches. Floor balls should be struck as a ballistic
  dive from above and behind, which is how the physics wants it, not lined up at floor level. This is the (b) geometry below. If Phase 0
  finds the fetcher's floor set-up is the residual, the fetcher adopts the same geometry.

**Blast radius, kept small on purpose.** The rule changes the rank-0 chaser's `line_up` branch only while the ball is **settled** and a
legal shot exists. Live play (any ball moving more than ~400 px/s net) runs the WK-108b brain byte for byte. Keepers, supporters,
cross-runs, track-back, Dropshot and humans are untouched. The WK-164b guardrails (G1-G8) are carried over unchanged, plus one new
motion guardrail (G9, ball pinning) for the failure this rule could create.

### 7.2 The mechanism (intent plus tuning targets; feasibility is the builder's)

**Settled ball.** Untouched, not in a kickoff hang, and every ball position over the trailing `wk230b_settle_window_s` fits in a box with
a diagonal of at most `wk230b_settle_extent_px`. Speed is NOT used (section 2: an in-place trampoline hop reaches ~1,000 px/s). This is a
sliding window, not the WK-230 anchor: drifting does not restart a long wait. The test cases are in 7.5 F0.

**Settled strike** (rank-0 chaser of a team, soccer, ball settled, `_wk230_shot_legal()` true):
1. **Orbit unchanged.** The existing over-the-top orbit (`_avoid_ball_waypoint`, r = 300 px) still brings the goat round to the right
   side. Its centre is the settled window's centroid, not the 0.3 s velocity-led prediction. A hopping ball's prediction flips about
   300 px up and down every bounce, so it would make the orbit jitter, which looks robotic.
2. **Close test widened.** "Close" = within `wk230b_strike_dist_px` of the ball, which must be larger than the orbit radius. This is
   the M1 fix in one number: a goat on the orbit is always inside the strike test.
3. **Commit gate.** Strike when the push direction (from me through the ball centre) is within `wk230b_strike_cone_deg` of the
   ball-to-enemy-goal line and the goat-body path to the contact point is clear (WK-230's shape cast). Otherwise keep orbiting.
4. **Aim through the ball from where I am.** Target = ball + (ball - me).normalized() x `BOT_DRIVE_THROUGH` (220), NOT ball + to_goal x 220.
   From above and behind, the goal-line aim passes over a floor ball (M2: at a 20 deg up-goal line from 300 px above and behind, the line
   misses the 104 px contact radius). The through-ball push goes down and forward into the trampoline, and the ball pops up and forward.
5. **No cross on a settled ball** (L4): a dead ball is restarted, not passed. G8 watches the ladder.
6. **Commit is honoured by InputBot.** While striking on a leg the mode shape-cast as clear: no brawl out-of-arena / void look-aheads and
   no feeler steer (the WK-230 state-2 hooks, generalised to "settled striker"). Re-plan every `wk108b_replan_s` (0.08 s) through
   `bot_replan_interval`, as the fetcher does: on the 0.3 s L3 tick the aim at a hopping ball goes stale. Level aim noise stays, so an L2
   may whiff, which is natural.
7. **Walls and ceiling:** a push may go into the floor (it pops up) but not into a wall or ceiling within 150 px of the ball. A wall-bound
   strike side falls back to the WK-108b orbit, and the fetch takes over at 1.5 s. This guards against pinning (G9).

| Knob (Tuning, `# WK-230b`) | Target | Rationale |
|---|---|---|
| `wk230b_settled_strike` | false (switch) | A/B arm; true only after 7.6 passes |
| `wk230b_settle_window_s` | **0.75 s** | ~2.5 L3 reaction ticks (0.3 s). A viewer reads a ball as stopped after ~0.5-1 s, so the visible loiter stays <= ~1 s, half the 1.5 s fetch timer |
| `wk230b_settle_extent_px` | **300 px** (Phase 0 may set 250-400) | contains an in-place trampoline hop (apex ~215 px, section 2) and a ball rocking in BOWL's dish. Excludes a ball travelling >= 400 px/s net |
| `wk230b_strike_dist_px` | **340 px** | > orbit radius 300 (1.8 x 166) plus 40 px overshoot margin. Contact radius is 104 px, so a through-centre aim from 340 px connects |
| `wk230b_strike_cone_deg` | **70 deg** | admits the above-and-behind dive (~45 deg) at a floor ball. Excludes a pure stomp (90 deg, which pops the ball straight up) and every push with an own-goal component |
| `wk230b_wall_clear_px` | **150 px** | rule 7 |

QA counters in the mode (read-only, both arms, like `wk230_eps`): `wk230b_settle_eps` (settled episodes per stage) and
`wk230b_strike_ticks` (settled-strike decisions; must be 0 in OFF). OFF = WK-108b brain byte for byte: every hook returns the HEAD value,
and the settle window only reads positions.

### 7.3 Phase 0 (before the build is finalised; shapes the build only, never the bars)

**0a. Existing data, no Godot** (`tools/out/wk/WK-230_data/raw`, `onbot.*`): for every ON `bot` D8 stretch, list court, stage, length,
start and end touch positions, end-touch |v_in|, and the stage's `wk230_eps`. Report:
- the share of floor D8 stretches in stages with `wk230_eps` = 0. These are class N: the window never armed, so the ball drifted.
- the length histogram (8-9, 9-10, > 10 s).
- start-to-end displacement.

**0b. Pilot of the batch's own long waits** (lesson 2026-11-21: hand-placed probes mispredicted the batch). WK-230 ON at HEAD, `bot` 2v2
L3, CENTER / BOWL / HAMMER YARD / MINEFIELD x **pilot seeds 900-905** (never used in any A/B) = 24 runs, ~25 min. Recorder extra: during
any untouched stretch past 4 s, at 4 Hz log ball position and velocity, WK-230 window age, and per CPU: role, decision target, emitted aim,
fuel, `_in_danger`, fetch state and distance to the ball. Classify each floor stretch over 6 s:

| Class | Signature | Pre-committed build response |
|---|---|---|
| N | window never or late armed (ball drifts out of 250 px within 1.5 s) | settled strike covers it; set `wk230b_settle_extent_px` in 250-400 to the smallest value that catches >= 80 % of class-N drifts |
| F-setup | fetcher > 2 s in set-up / orbit legs | fetcher uses the 7.2 settled-strike target whenever it is legal, before its WK-230 set-up (one floor-ball geometry for both) |
| F-reflex | decision vs emitted aim split > 30 deg for > 1 s on a non-direct leg | extend the InputBot feeler / look-ahead bypass to set-up legs within 350 px of a settled ball |
| F-duel | the two teams' fetchers smash each other >= 2 times before the touch | none (a scramble is the comedy); reported |
| F-fuel / other | | reported; no change in WK-230b |

**Build screen (go / no-go for the A/B; not a bar):** the finished build, ON, on **pilot seeds 906-911** with the same courts and recorder
(24 runs). Floor stretches > 6 s per kickoff must be <= 0.5 x 0b's rate. If not, the build goes back to the builder; no batch is spent.

### 7.4 Frozen bars

Definitions are section 4's (T, cf, P1, D8, own, rally, stuck / underside), with:
- **ON** = `GB_WK230=1` + `GB_WK230B=1`; **OFF** = both 0.
- **G9 pin stall** = a maximal stretch in which every ball position stays within 250 px of the stretch's first position for > 8.0 s
  **and** >= 3 goat touches land inside it. Computed by the recorder per physics tick. Touches do not reset it; leaving the circle does.
  This is the failure the rule could create (a goat pressing a ball into a corner).

**OFF values** are the WK-230 OFF arm (b85317e, 1,030 `bot` kickoffs), the same build brain as this OFF arm. **n plan: >= 2,000 ON `bot`
kickoffs** (WK-230 had ~1,050). Expected: OFF ~2,060, ON ~2,100. P2's power at ~1,050 was too low for an effect near the line (best case
false-fail ~10 %); doubling n roughly quarters it.

**Best case, defined before data:** the WK-230 slot / mid result is held (slot 7 -> 1, mid 4 -> 2) and floor stretches fall 85 % vs OFF
(36 -> ~5; WK-230 managed -36 %). Then D8 is ~9.4 per 1,050 = **0.19 x OFF** and P1 is ~0.10 %. **Plausible case:** floor -75 %, which
gives **0.25 x**. Chance-fail is P(fail | true effect) at the planned n (Poisson both arms, independent samples; the sim is not
deterministic).

| # | Bar | Scope | OFF (WK-230 off arm) | Best case ON | Line (ON vs this batch's OFF) | Chance-fail: best / plausible / no effect |
|---|---|---|---|---|---|---|
| **P1** | kickoffs, first touch > 8 s after the whistle | pooled `bot` | 0.78 % (8 / 1,030); WK-201c 0.36 % | ~0.10 % (~2 of 2,100) | **ON count <= floor(0.002 x ON kickoffs), i.e. <= 0.20 %, on >= 2,000** (unchanged rate; at 2,000-2,499 that is <= 4) | 6 % / 29 % (0.17 %) / passes ~0 % (0.78 %); WK-230's own rate (0.29 %) would pass 27 % |
| **P2** | D8 untouched stretches > 8 s per kickoff | pooled `bot` | 0.0466 (48; ~96 expected at n) | 0.0090 (0.19 x) | **ON <= 0.3 x OFF** (unchanged) | 2-3 % / 20 % (0.25 x) / ~0 %; WK-230's 0.55 x would pass 0.1 % |
| G1 | own-goal share | pooled `bot` | 20.1 % | ~19 % | ON <= OFF + 4 pts | <= 1.6 % |
| G2 | rally median | pooled `bot` | 10.63 s | ~10.3 s | OFF - 1.5 .. OFF + 3.0 s | ~0 % |
| G3 | goals / min | pooled `bot` | 4.04 | ~4.2 | 0.90 .. 1.15 x OFF | ~0 % |
| G4 | CPU stuck / CPU-min | pooled `bot` | 9.31 | ~9.3 | <= 1.10 x OFF | ~0 % |
| G5 | CPU underside / CPU-min | pooled `bot` | 6.12 | ~6.2 | <= 1.10 x OFF | ~0 % |
| G6 | couch CPU own goals / goals | pooled `hum` | 2.46 % (9 / 366) | ~2.5 % | Wilson 95 % upper of ON <= OFF + 5 pts | 0.4 % |
| G7 | goals / min | pooled `hum` | 6.10 | ~6.1 | 0.90 .. 1.15 x OFF | 0.9 % |
| G8 | L4 team's goal share | `lad` | 51.8 % (141) | ~51 % | ON >= OFF - 10 pts | ~4 % |
| **G9** | pin stalls (> 8 s inside 250 px, >= 3 touches), count scaled to ON kickoffs | pooled `bot` | not recorded before (measured in 0b and this OFF arm) | <= OFF | **ON <= 2 x OFF + 5** | <= 3 % for any OFF count 0-30 |
| E | rig | all | | | 0 SCRIPT ERRORs; every run complete; both knobs = arm in every meta; ON `bot` `wk230b_strike_ticks` > 0 and `wk230_eps` > 0; OFF `wk230b_strike_ticks` = 0 and `wk230_fetch_ticks` = 0; Dropshot smoke ON: strike ticks 0 and eps 0 | |

- G1-G5 rates were noise-checked at ~985 kickoffs per half (section 4). At twice the n they can only be tighter. No pool exists to
  resample 2 x 120 OFF runs.
- Family-wise no-effect false-fail of G1-G9: ~10 %.
- **Overall false-fail of a real fix** (P1 and P2 correlated; guardrails roughly independent): ~15-18 % at the best case, ~40-45 % at
  the plausible 0.25 x. Stated plainly: **this batch confirms a strong effect (<= ~0.2 x) and is a coin flip near 0.25-0.3 x.**
- **P1 and P2 keep WK-230's lines on purpose.** Relaxing a line that just failed, on the next run, is a post-hoc pass in a new coat. The
  felt target is absolute: a CPU dead-ball wait of 8 s or more should be about 1 in 500 kickoffs.
- **Reported, never gated:**
  - D8 by resting spot, classified by the median of the new 2 Hz in-stretch ball samples, not the end-touch height: floor / block-mid /
    slot / air.
  - Per court.
  - `wk230_eps` ON vs OFF (expected to drop: the strike should beat the 1.5 s timer).
  - Settle-to-touch median / p90.
  - Loiter: CPU-seconds within 400 px of a settled, untouched ball per settled episode (the M1 signature on screen).
  - P1 by kickoff spot (serve point vs elsewhere).

### 7.5 Fantasy-fit gate (rendered, BEFORE the batch, after the build screen; criteria fixed now)

Rendered at port 9102 with the WK-230 strip rig (5 Hz frames + `rows.json`), ON, real time, all-CPU L3. Placements: CENTER serve point
(x 1400, floor), BOWL dish bottom, BOX doorstep (1437, 937), 6 each. These placements judge the LOOK only; rates come from the pilot and
the batch (lesson 2026-11-21).

| # | Check (from `rows.json` plus the sheet) | Pass |
|---|---|---|
| F0 | settle detector, before any strike test: an in-place trampoline hop, a ball rocking in BOWL's dish, and a block-top ball read settled; a ball crossing the court at >= 400 px/s does not | 4 / 4 cases |
| F1 | settle -> first touch | median <= 1.5 s, max <= 4.0 s (18 placements) |
| F2 | orbit laps: cumulative bearing change of any CPU around a settled ball within 400 px, without a touch | < 360 deg in every placement |
| F3 | commit is honoured: the striker's emitted aim within 30 deg of the decision aim over the last 0.4 s before contact | >= 16 / 18 |
| F4 | never two teammates within 250 px of the settled ball before the first touch (humans excepted) | 0 frames |
| F5 | eyes on the sheet: "notice, swing round, commit; ball pops back into play". No jitter, no hover ring, no snap at the 1.5 s mark | written verdict + sheet path in 7.7 |

Any F fail sends the build back to the builder. No batch runs until F0-F5 pass.

### 7.6 A/B plan and decision rule

- **Build:** as section 3 (temporary index -> `git commit-tree` -> `git archive` of the commit carrying the WK-230b code; hash-verified
  src / scenes / levels / project.godot; class cache copied; MCP autoload stripped; custom user dir) to
  `tools/out/wk/WK-230b_data/build/proj`, hash in `BUILD.txt`.
- **Rig:** the WK-230 harness copied to `tools/out/wk/WK-230b_data/harness`. Recorder additions only:
  - stage keys `wk230b_settle_eps`, `wk230b_strike_ticks`, `pin_eps` (G9);
  - `d8s` (2 Hz ball samples inside stretches past 4 s);
  - `settle_touch` (s from each settle to the next touch);
  - `loiter_cpu_s`;
  - both knobs in `meta.tuning`.
  Stats: `wk230b_stats.py` = `wk230_stats.py` plus the P1 rate line, G9 and the reported metrics. Dry-run it on the WK-230 raw
  (`offbot` vs `onbot`) before the batch: it must reproduce section 6.1's P1, P2 and G1-G8 values exactly.
- **Arms:** OFF (`GB_WK230=0 GB_WK230B=0`) and ON (`GB_WK230=1 GB_WK230B=1`), interleaved per seed, read as **independent samples**
  (nothing paired). Every other `GB_*` unset (`sports_gate_open_mode` 0). Same run settings as section 3: headless, `--fixed-fps 120`,
  240 s combat, goal cap 999, wall 800, timeout 900, `run_jobs.sh -P 2`.

| Block | Seats | Courts | Seeds (fresh) | Runs per arm |
|---|---|---|---|---|
| `bot` | 2v2 L3 | CENTER, BOWL, BOX, HAMMER YARD, MINEFIELD, THE SCRAPHEAP | 251-270 | 120 |
| `hum` | 3 HumanSim3 + CPU L2 | CENTER, BOWL, BOX | 251-255 | 15 |
| `lad` | L4 L4 v L2 L2 and L2 L2 v L4 L4 | CENTER, BOX | 281-282 | 8 |
| smoke (E only) | Dropshot BEACH 2v2 L3, 120 s | | 283 | 1 |

- **Size:** 288 runs, **~5 h on 2 lanes** (WK-230's rate: 168 runs in 2 h 50 min). Seeds 251-283 and pilot seeds 900-911 have never been
  used in any A/B (WK-230 used 231-243; earlier batches 7-130).
- **Top-up (by count alone):** if ON < 2,000 `bot` kickoffs, add seeds 291, 292, ... on all six `bot` courts for both arms until ON >= 2,000.
- Incomplete runs or knob mismatches are reported and excluded, never re-rolled.
- **Queue:** next headless batch after this commit, ahead of WK-201c v3 (which needs a shipped dead-ball fix; DECISIONS 2026-11-21).
- **Ship** (`wk230_dead_ball_fetch` = true AND `wk230b_settled_strike` = true, those two Tuning lines only) only if P1, P2, G1-G9 and E all
  pass. F0-F5 passed before the batch by construction. Then:
  - a WK-93 Rocketball recording (ON) watched for bot motion against F5's words;
  - a DECISIONS entry;
  - BACKLOG / STATUS.
  WK-201c v3 may then run on the shipped brain.
- **Any fail:** both switches stay false. WK-230b is marked `[~]` with the failing bar, the resting-spot / class breakdown and the
  per-court table. No re-rule after data. The next step is a designer call; nothing is automatic.

### 7.7 Results
(Phase 0 report, build screen, F0-F5 verdict with sheet path, then the A/B table: filled in by the builder; nothing in 7.1-7.6 changes
after any of it.)

**7.7.1 Phase 0a (gameplay-programmer, 2026-11-21; offline, WK-230 raw b85317e; script + outputs `tools/out/wk/WK-230b_data/phase0a/`).**
The resting-spot sort reproduces 6.1 exactly (OFF floor 36 / mid 4 / slot 7 / end 1; ON floor 23 / mid 3 / slot 1). ON `bot` floor D8 = 23:
- Arming, from the stage's `wk230_eps` (the only arming record in the raw): **never armed (stage eps = 0) 3 / 23 = 13 %**; armed and the
  stretch is the stage's only untouched stretch > 1.5 s (so the arming was this stretch) 2 / 23; ambiguous (eps > 0 but other > 1.5 s
  stretches in the stage) 18 / 23. So class N is **between 13 % and 91 %**: per-stage counters cannot attribute it; the 0b pilot's 4 Hz
  window-age log (`d4log`) is what settles it.
- Length: 8-9 s 10, 9-10 s 8, > 10 s 5 (OFF floor: 10 / 11 / 15).
- Start -> end touch displacement: median 793 px; <= 250 px 1, 250-600 px 6, > 600 px 16. End-touch |v_in| median 108 px/s (15 of 23
  under 150). Reading: the ball usually travelled a long way inside the stretch and was nearly still when touched: drift then rest.
- Kickoff (GO -> first touch) floor stretches: 0 of 23 ON (6 of 36 OFF).

**7.7.2 Build** `206742a` + `f75a1b2` (the second commit takes back another agent's WIP hunks that the first swept in; net diff = the
WK-230b hunks only). Parse gate clean. OFF = the WK-108b / WK-230 brain byte for byte (every new decision path is behind the switch; the
settle window only reads positions).

**7.7.3 Fantasy-fit gate (7.5), rendered on port 9102, both switches ON, all-CPU L3, real time. VERDICT: FAIL (F3, F4, F5).**
Rig `tools/out/wk/WK-230b_F/` (`fgate.gd`, `fan.py`, `crops.py`; per placement `pNN/rows.json` = every physics tick + 5 Hz frames; the
placed ball's WK-230 / WK-230b windows start fresh at the placement). Report `tools/out/wk/WK-230b_F/fgate_report.txt`.
| # | Result | |
|---|---|---|
| F0 | in-place hop settled at 0.74 s and stays; BOX block top settled at 0.74 s; BOWL dish slow roll (250 / 350 px/s launch) settled at 0.74 s; a ball crossing at >= 400 px/s net (900 px/s launch; and the 500 px/s launch before its bounce) never reads settled (0 of 340 fast-window ticks). `tools/out/wk/WK-230b_F0/` | PASS 4/4 |
| F1 | settle -> first touch median 1.10 s, max 2.91 s (18 placements; 3 touched before the settle count as 0) | pass on the numbers, **but not by the strike**: 0 of 18 first touches by a settled striker; 11 of 18 after the WK-230 fetch fired (1.5 s) |
| F2 | largest signed orbit sweep 152 deg (all < 360) | PASS |
| F3 | emitted aim within 30 deg of the decision aim over the last 0.4 s: 3 / 18 (the touchers were mostly fetchers whose 0.08 s arrive re-plans out-turn the stick smoothing) | **FAIL** (>= 16 needed) |
| F4 | 29 ticks (CENTER p04: two BLUE goats, `line_up` + `cover`, within 250 px while their rank flipped) | **FAIL** (0 needed) |
| F5 | sheets `tools/out/wk/WK-230b_F/WK-230b_F5_{center,bowl,box}_closeups.png` (ball-centred, role letters) + full-court `..._sheet.png`, looked at. What shows: the ball rests alone ~1 s after it settles; a chaser in `settled_orbit` either flies past at speed or (BOX p00) hovers at arm's length beside the ball for ~0.6 s; then the 1.5 s fetch dives in. When a goat does commit, the ball pops cleanly back into play (BOWL run-1 p00: BUTCH's settled strike, ball up and away). | **FAIL**: "notice, swing round, commit" does not read; the hover and the 1.5 s snap do |

Strike decisions in the 18 placements: 17 ticks in 5 placements (all BOX), 0 converted. Earlier run without the window refresh
(`tools/out/wk/WK-230b_F/run1/`): 2 strike decisions, 1 converted (BOWL p00, F3 max 16 deg). Free play (CENTER, 118 s combat, ON): 11
settled episodes, 2 with strike decisions, 1 touch by a settled striker 0.17 s after the settle (`run1/watch_center.json`).

**Why the strike seldom fires (from the 120 Hz logs; this is the mechanism as written, not a tuning miss):**
1. **Speed.** Chasers fly the WK-108b orbit at 1,300-2,500 px/s. The orbit issues position waypoints with no speed control, so a goat
   crosses the strike zone (<= 340 px of the centroid) in < 0.2 s, usually above the ball or still on the goal side.
2. **Cone vs a floor ball.** The ball-to-goal line from a floor ball rises ~20-25 deg, so 70 deg only admits a push from <= ~45-50 deg
   elevation behind the ball. The orbit's target (`behind` = 150 px back along that line) sits at floor level, so the orbit sends the goat
   into the trampoline behind the ball, which throws it ~640 px back up and out of the zone.
3. **Window.** The strike can act only from the settle (0.75 s) to the WK-230 fetch (1.5 s): the fetch then takes each team's nearest CPU
   and forces its teammate to rank >= 1, so no rank-0 chaser is left. That is ~2.5 L3 reaction ticks.
4. **Fuel.** Chasers below the refuel floor dive to refuel instead of deciding the objective (seen in most CENTER placements).
F4 is not caused by the strike (teammates near a doorstep / centre ball while the rank flips; WK-230 fetch + keeper on BOX in run 1).
Per 7.5 the build goes back; no batch (and no build screen) until a revised mechanism passes F0-F5. The 0b pilot measures WK-230 ON
only and is still worth running for the 7.3 classification.

**7.7.4 Prepared, not run (headless slot held by WK-109b):** build `tools/out/wk/WK-230b_data/build/proj` (BUILD.txt eb41435 = parentless
commit-tree of f75a1b2's tree; 484 tracked files hash-verified, MCP stripped, user dir gb_wk230b_scratch, class cache + 4,845 imported
files); harness `tools/out/wk/WK-230b_data/harness/` (`mkharness.py`: recorder additions of 7.6 + optional `d4log`; `mkjobs.py` ->
`jobs_pilot.txt` 24 runs GB_WK230=1 GB_WK230B=0 seeds 900-905, `jobs_screen.txt` 24 runs both ON seeds 906-911, `jobs_ab.txt` 288 runs;
`wk230b_stats.py` dry run on the WK-230 raw reproduces 6.1's P1 8 / 3, P2 0.0466 / 0.0257 and G1-G8 exactly (`dryrun_wk230.txt`);
`pilot_classify.py` for the 7.3 classes, untested on real d4log data). The recorder ran once in the rendered game (45 s CENTER, ON,
d4log): complete, every new key present (`tools/out/wk/WK-230b_data/rectest/`).

### 7.8 Redesign after the F-gate fail: one claim per team, "perch and pounce" (game-designer, 2026-11-21; before any WK-230b A/B data)

**Status.** 7.8 **replaces the 7.2 mechanism** and restates the 7.5 gate. It is written after the F-gate data (7.7.3) and Phase 0a
(7.7.1), and before any pilot, screen or A/B data. **Unchanged:** the 7.4 bars (P1, P2, G1-G9, every line and chance-fail), the 7.6 A/B
plan (n, seeds, blocks, arms `GB_WK230` + `GB_WK230B`, ship rule), and the 7.3 pilot and build screen. The F0 settle detector is kept as
built (it passed 4/4). The switch, env and counters keep their names. `wk230b_strike_ticks` now counts pounce commits, so E's ON > 0 /
OFF = 0 checks stand as written.

**What 7.7.3 taught.** The 7.2 strike was a waypoint rule bolted onto two brains that each own the goat: the WK-108b orbit, with no speed
control, and the 1.5 s fetch, which takes the job away. Neither can produce "notice, approach, commit". The redesign therefore gives
the settled ball ONE owner per team, driven by ONE state machine with speed control, and folds the WK-230 fetch into it as a second
trigger instead of a rival role.

**Player fantasy (sharper).** A hawk over a field mouse. The ball stops. One goat from each team claims it, flies to a spot above and
behind it, **hangs there for a beat** (anticipation: the readable wind-up before the hit, Pillar 6 personality), then **pounces**: a
short, straight, committed dive through the ball. The ball squashes into the trampoline and pops up toward the goat's target goal.
When both teams claim, the two goats hover on opposite sides of the ball (each is "behind" relative to its own target), mirror images,
and dive at each other through the ball. That is a jump ball and a showdown in one, and it is pure Pillar 3 comedy. Core verbs: FLY
(braked approach, hover), BOOST / SUPER (the pounce; super allowed), BOUNCE (the ball and the goat come off the trampoline), Pillar 2
(the hover is capped at 0.5 s, so nobody camps).

#### 7.8.1 The claim (replaces both "rank-0 chaser on a settled ball" and the WK-230 fetcher role)
- **Triggers (either one):** the ball reads **settled** (F0 detector, 0.75 s window, 300 px extent), or the WK-230 idle window reaches
  1.5 s. **Both feed the same claim.** If a claim already exists when the 1.5 s window fires, nothing changes: no new pick, no role
  change, no snap.
- **Pick:** WK-230's `_wk230_pick` (each team's living CPU nearest the ball, humans excluded, a nearer human makes the team's CPU yield),
  with one change: the dry-goat penalty uses `wk230b_claim_fuel_min` (below) instead of 15.
- **The teammate supports** (rank >= 1), as WK-230 already does.
- **Sticky.** A claim ends only on:
  - a touch;
  - the ball leaving settle (it reads un-settled for 0.3 s);
  - the claimer dying;
  - `wk230b_whiffs_max` failed pounces;
  - `wk230b_claim_timeout_s` without reaching a pounce.
  Then it is re-picked (it may be the same goat). This stickiness is also what stops F4's rank flip-flop from the settle onward.
- **Geometry by resting spot:**
  - **Surface-resting ball with headroom:** a surface within ball radius + 30 px below the ball's lowest window point, and the ceiling
    at least `wk230b_perch_h_min` + 100 px above the ball. This covers floors, doorsteps, block tops and BOWL's dish. The claimer runs
    **perch and pounce** (7.8.2).
  - **Everything else** (carom-top slots, balls tucked under a ceiling): the claimer flies **WK-230's fetch target** unchanged, plus its
    climb fuel floor. That is what fixed slots 7 -> 1, so it stays.
- **Live play is untouched:** no claim exists unless the ball is settled or idle for 1.5 s. F0 showed a ball at >= 400 px/s never reads
  settled. On why this is not option (a) of 7.1 coming back: the trigger is the sliding settle detector, which F0 verified excludes
  live balls, not a shortened anchor timer. And there is no role snap (F7 below gates it).

#### 7.8.2 Perch and pounce (surface-resting balls)
States: APPROACH -> PERCH -> POUNCE (-> RECOVER -> PERCH on a whiff).

1. **Reference point.** All targets are relative to the **drift-led ball**: the settle window's centroid + `v_drift` x `t_lead`. Here
   `v_drift` = window displacement / window time (smooth, unlike instantaneous velocity), and `t_lead` = the estimated time to
   contact, clamped to 0-0.8 s.
   - Why it leads: Phase 0a says the residual floor waits are balls that drifted ~800 px and were still moving ~100 px/s at the touch.
     A perch aimed at where the ball was is wrong by a goat width within a second.
   - Why not the centroid alone: the hop must not jitter the target, and the window centroid does not jitter.
2. **Perch point P** = reference + (`b` x `wk230b_perch_dx`, -`wk230b_perch_h`), where `b` = the horizontal side AWAY from the claimer's
   target goal (its "behind").
   - **Low ceiling:** lower `perch_h`, down to `perch_h_min`, and widen `perch_dx` so the pounce stays >= 200 px long.
   - **Behind side blocked** (a wall within `perch_dx` + 60 px): use the **steep perch** (dx 40 px, near-vertical pounce; the ball pops up
     off the wall, still alive). If that does not fit either, fall back to the WK-230 fetch target.
   - **Doorstep ball in my own half:** "behind" is the side toward my own goal, so the pounce is a clearance. That is correct by
     construction.
3. **APPROACH** is a **braked arrive** to P, flown round the ball (never through it: WK-108's clearance test, waypoints over the top).
   - Wanted speed = min(`wk230b_approach_vmax`, sqrt(2 x `wk230b_brake_decel` x distance)).
   - Thrust is along (wanted velocity - current velocity), so the jetpack actively cancels a bounce launch. This is the fix for 7.7.3
     cause 1 (1,300-2,500 px/s fly-pasts).
   - Re-plan every 0.08 s (`bot_replan_interval`).
   - The InputBot look-aheads and feeler are off on legs the mode shape-casts as clear (WK-230 state 2, generalised to the claimer).
   - **The approach never targets a point below P's height while within 400 px of the ball.** This fixes cause 2 (the floor-level
     `behind` that threw goats off the trampoline).
4. **PERCH** starts once within `wk230b_perch_radius` of P and slower than `wk230b_perch_speed`.
   - Hold the hover (thrust against gravity and drift) for the claimer's level hold time, then POUNCE.
   - **Hard cap 0.5 s of perch per attempt** (anti-camp). If the speed condition isn't met within 0.6 s of first entering the radius,
     pounce anyway from wherever it is, provided the cone (5) is met.
   - **Shortcut:** an approaching goat that is already inside the pounce cone and within `wk230b_pounce_range_px`, moving at least 60 %
     toward the ball and slower than 900 px/s, may pounce **without** stopping. A goat that is already lined up doesn't need a wind-up,
     and it looks natural.
5. **POUNCE** is one committed line.
   - **Aim** at the drift-led ball centre and **lock the heading.** Re-plans may re-aim at the ball's current position, but the total
     turn is capped at `wk230b_pounce_turn_max_deg` from the commit heading. If the ball leaves that cone, it is a whiff.
   - **Target** = ball + aim x `BOT_DRIVE_THROUGH` (220): through the ball, into the trampoline.
   - **Full normal boost.** InputBot may use super if its level logic would (the power header).
   - **Legal cone for a surface-resting ball:** the push points **15-75 deg below horizontal** with its horizontal part toward the
     claimer's target goal (the steep perch allows 75-88 deg). This replaces 7.2's 70 deg cone around the rising ball-to-goal line
     (cause 2). A push with any own-goal component is impossible by construction.
   - **During PERCH and POUNCE** the claimer's refuel floor is 2 (it spends its last fuel on the hit). The look-aheads and feeler are off.
     The level aim noise is applied **once**, at commit, and not re-rolled per re-plan. One honest error per pounce is how an L2 whiffs
     naturally, and the stick doesn't wobble (the F3 failure source).
   - The pounce ends at contact, or after `wk230b_pounce_max_s` -> whiff -> RECOVER: the goat bounces off whatever it hit (floor
     included), then APPROACH again. No re-pick until `wk230b_whiffs_max`.
6. **Fuel gate (cause 4).** The claim prefers a goat that can finish the move. A CPU under `wk230b_claim_fuel_min` ranks as 600 px
   farther away. A claimer that is under the floor during APPROACH may refuel, and for a floor ball the refuel bounce is part of the
   approach: the goat refuels on the floor beside or behind the ball and is launched back up toward P. It does not re-pick and does not
   abandon the claim. Its refuel floor during APPROACH is `wk230b_approach_fuel_floor`.
7. **Level differentiation** (ladder G8, and to desync the mirrored hover so it never looks like a scripted pair): perch hold L1 0.35 /
   L2 0.30 / L3 0.20 / L4 0.12 / L5 0.08 s, plus a uniform +-0.05 s from the bot's own RNG stream.

| Knob (Tuning, `# WK-230b`) | Target | Rationale (FEEL_REFERENCE / 7.7 data) |
|---|---|---|
| `wk230b_perch_dx` | **140 px** | with `perch_h` 220: 57 deg elevation behind the ball; the pounce is 261 px long, ~0.3-0.4 s at 650-900 px/s: readable, not a teleport |
| `wk230b_perch_h` | **220 px** above the ball centre | the goat's underside sits ~236 px over a floor ball's floor, clear of the trampoline (the 640 px tier-3 launch was cause 2) |
| `wk230b_perch_h_min` | **120 px** | BOX-type headroom; the pounce stays >= 200 px |
| `wk230b_perch_radius` / `wk230b_perch_speed` | **90 px / 450 px/s** | at <= 450 px/s a goat spends >= 0.2 s (2-3 re-plans) inside the radius, so the hover reads |
| `wk230b_approach_vmax` | **1,100 px/s** | below the 1,300-2,500 px/s fly-pasts seen; still about 1.7 x normal-boost terminal (650), so the approach reads as flight, not drift |
| `wk230b_brake_decel` | **2,000 px/s^2** | stopping distance from 1,100 px/s is ~300 px, so braking starts at about the old orbit radius. The builder may lower it if the jetpack can't deliver it against a bounce |
| `wk230b_pounce_range_px` | **320 px** | shortcut range: a lined-up goat within ~1 pounce length commits without stopping |
| `wk230b_pounce_turn_max_deg` | **25 deg** | enough to track an in-place hop from 57 deg elevation (the hop is mostly along the line); more than this is a re-aim, which is a whiff |
| `wk230b_pounce_max_s` | **0.6 s** | 1.5 x the longest planned pounce |
| `wk230b_whiffs_max` / `wk230b_claim_timeout_s` | **2 / 3.0 s** | a third try is someone else's turn; 3 s is the outer limit of "loose ball being dealt with" |
| `wk230b_claim_fuel_min` | **40** | approach <= 1 s (~29 at 28.6/s) + perch 0.2 s (~6) + pounce 0.35 s (~10), with floor balls refuelling on the way |
| `wk230b_approach_fuel_floor` | **20** | below this the claimer refuels by bouncing near the ball; above it, it keeps flying |
| perch hold by level | **0.35 / 0.30 / 0.20 / 0.12 / 0.08 s**, cap 0.5 s | anticipation long enough to read at L1-L3, near-instant at L5 (skill), never long enough to camp (Pillar 2) |
| 7.2 knobs kept | `settle_window_s` 0.75, `settle_extent_px` 300 (7.3 may set 250-400) | F0 passed |
| 7.2 knobs retired | `strike_dist_px`, `strike_cone_deg`, `wall_clear_px` | replaced by 7.8.2 |

**Edge cases.**
- **Two claimers mirror-hover:** they are desynced by level hold and RNG. A mid-air smash between them is allowed (comedy). A smashed
  claimer keeps its claim and RECOVERs.
- **Ball nudged by the rival's pounce:** the touch ends both claims. Play is live again.
- **Ball drifts out of settle mid-approach:** the claim ends after 0.3 s un-settled. The WK-108b brain resumes, which is correct: a
  moving ball comes to the chaser.
- **Human nearer:** the CPU yields (WK-230 pick). A human and a CPU claimer may both go for it: fine.
- **Closed gate (mode 0 before the whistle):** no claim until `_wk230_shot_legal()`. At the whistle a settled serve-point ball is
  claimed at once, with no wait on the 0.75 s window if the window is already full.
- **Pinning risk:** the pounce pushes down and forward into a bounce surface, and the steep perch is the only near-vertical case. G9
  stays as the gate.
- **Dropshot:** not applied, as before.

**OFF.** Still the WK-108b / WK-230 brain byte for byte: no claim exists, the settle window and the counters only read.

#### 7.8.2a 7.3 class responses, re-mapped (pre-committed; shape the build only)

| Class | Response in the redesign |
|---|---|
| N | the settle trigger + drift lead cover it; `settle_extent_px` in 250-400 as 7.3 |
| F-setup | moot: the claimer uses perch and pounce on surface balls; the pilot's share is reported |
| F-reflex | already covered: the bypass applies in all claim states |
| F-duel, F-fuel / other | reported; F-fuel's share > 30 % allows `claim_fuel_min` in 30-55 |

#### 7.8.3 Fantasy-fit gate, restated (replaces 7.5's table; the same rig; before the build screen and the batch)
**Placements: 24.**
- 18 as 7.5: CENTER serve point, BOWL dish, BOX doorstep, 6 each.
- **6 new drift-then-settle placements:** CENTER floor, ball launched along the floor at 150 px/s, from Phase 0a's |v_in| median 108 and
  15 of 23 under 150.

Window: counted from the settle unless stated. All-CPU L3, ON, real time.

| # | Check (from `rows.json` plus the sheet) | Pass |
|---|---|---|
| F0 | settle detector (as built) | 4 / 4 (re-run only if the detector code changes) |
| F1 | settle -> first touch, **and the first touch is a claimer's pounce** (not a pre-settle touch, not a WK-108b strike) | median <= 1.5 s, max <= 4.0 s, **>= 17 / 24 by a pounce** (pre-settle touches excluded from the denominator, reported) |
| F2 | orbit laps around a settled ball within 400 px without a touch | < 360 deg in every placement |
| F3 | **the pounce is one line:** over the pounce (commit -> contact or whiff), the emitted aim is within 30 deg of the decision aim, measured after the first 0.1 s (stick smoothing settling on the new heading is not a fail) | >= 90 % of pounces |
| F3b | **no reflex override** (danger recovery, feeler steer, refuel dive) on any PERCH or POUNCE tick | 0 ticks |
| F4 | **from the settle**, never two teammates both in a ball-going role (claim / approach / perch / pounce / fetch / line_up / strike) on the same tick. Raw "two teammates within 250 px" ticks are reported, not gated (a cover goat passing by is not a pile-on) | 0 ticks |
| F5 | eyes on the close-up sheets: **"claims, flies above-and-behind, hangs a beat, pounces; the ball pops toward their goal."** Must not show: a fly-past at speed, a hover ring at arm's length, a goat bounced off the trampoline next to the ball, a snap at 1.5 s | written verdict + sheet paths |
| F6 | **brake and hover:** speed at the pounce commit <= 500 px/s in >= 70 % of commits (the shortcut commits are exempt and counted separately); **no perch longer than 0.5 s** | both |
| F7 | **no role snap:** a team's ball-going goat changes at the 1.5 s mark | 0 placements |
| F8 | **conversion:** pounces that touch the ball within 0.6 s of commit / all pounces | >= 70 % (L3; whiffs are allowed and natural) |

Any fail sends the build back to the builder. The build screen (7.3) and the batch (7.6) run only after F0-F8 pass. These are build
gates, not A/B bars, and none of the 7.4 bars moves.

**Git:** this section was written without shell access (no git in the designer's session). The orchestrator commits it.

### 7.9 Results of the 7.8 build (gameplay-programmer, 2026-11-22; nothing in 7.1-7.8 changed)

**Build `4e1677e`** (on 7f3ba42: kickoff gates removed, `sports_kickoff_rule` 0; F gate run on that rule). Replaces the v1 settled strike
(v1 knobs `strike_dist_px` / `strike_cone_deg` / `wall_clear_px` retired). Same switch / env / counters (`wk230b_strike_ticks` = pounce
commits). OFF = the WK-108b / WK-230 brain: every new hook returns the HEAD value with the switch false (no claim, no RNG, no physics
writes; the settle window only reads). Parse gate clean (repo editor pass + a scratch copy load check).

**Mechanism as built** (`SportsMode._wk230b_claim_tick` per COMBAT tick; InputBot `_wk230b_fly` per frame): one claim per team (settled or
1.5 s idle feed it; no WK-230 pick while the switch is on; sticky until touch / 0.3 s with neither trigger / death / 2 whiffs (then the
teammate if any) / 3 s without a pounce); pick = nearest living CPU, < 40 fuel ranks +600 px, a nearer human teammate makes the CPUs yield;
teammate forced to rank >= 1 and its keeper holds the mouth instead of challenging; both teams' CPUs re-decide the tick a claim starts or
ends. Geometry: surface within r + 30 px under the window's lowest point and >= 220 px headroom -> perch 140 / 220 px behind / above the
drift-led ball (centroid + half-window drift x to "now" + a decelerating lead), low ceiling shrinks h to >= 120 and widens dx (pounce >=
200 px), behind-side wall within dx + 60 px or no room -> steep perch (~80 deg); else the WK-230 fetch through `_wk230_fetcher`. APPROACH
= braked arrive (min(1,100, sqrt(2 x 2,000 x d), d / 0.2) px/s) via the WK-108 over-the-top orbit, never below perch height within 400 px;
PERCH within 90 px and < 450 px/s, level hold (0.35 .. 0.08 s +- 0.05, cap 0.5), forced pounce 0.6 s after first entry if never slow;
shortcut within 320 px, >= 60 % toward the ball, < 900 px/s; POUNCE = heading locked at commit with the level `aim_error` rolled once,
re-aims at the ball from the commit point keep that error, > 25 deg turn or 0.6 s = whiff -> RECOVER (coast until the bounce or 0.4 s).
Claim states skip the danger reflex; perch / pounce / recover also skip dodge, K3 guard, feeler / ascent detour, pin avoid, ceiling guard,
bang escape, the WK-128 refuel wait and the pin release. Fuel floors: approach 20, perch / pounce / recover 2.

**Builder additions beyond 7.8 (feasibility; Tuning `# WK-230b`):**
1. The jetpack thrust is a fixed 5,400 px/s^2 along the stick, so a hover is PULSED (sigma-delta duty = needed thrust / boost accel, ~28 %
   at rest, under a near-vertical stick).
2. `wk230b_fly_turn_mult` 3 and `wk230b_fly_lit_deg` 60: through the normal 8 rad/s L3 stick the braked arrive needed 0.4 s to reverse and
   thrust sideways meanwhile; the first CENTER tries overshot the perch by ~300 px and dove past the ball. Pounce: `wk230b_pounce_turn_mult`
   3, no thrust until the stick is within 30 deg (the perch -> pounce heading change is ~150 deg).
3. Refuel x: an approaching claimer under its floor bounces 260 px behind the ball (`wk230b_refuel_dx`; BOWL's slope slid a 164 px bounce
   into the ball); any other goat's refuel dive lands >= r + body + 120 px beside a claimed ball (`wk230b_keepout_px`).

**F gate (7.8.3), rendered port 9103, all-CPU L3, both switches ON, rule 0, real time, 24 placements. VERDICT: FAIL (F1 by-pounce; F5 partial).**
Rig + data `tools/out/wk/WK-230b2_F/` (`fgate2.gd`, `fan2.py`, `rig.sh`, `run_court.sh`; per placement `pNN/rows.json` = every tick + 10 Hz
frames + the mode's claim / commit / touch / whiff / end events). Report `tools/out/wk/WK-230b2_F/fgate2_report.txt`.

| # | Result | |
|---|---|---|
| F0 | detector code unchanged since 7.7.3 (4 / 4 there); not re-run | PASS (carried) |
| F1 | settle -> first touch median 0.80 s, max 1.47 s; **by a pounce 12 / 18** (6 of 24 touched before the settle, excluded; the 17 / 24 line scaled to 18 needs 13) | **FAIL** (timing passes) |
| F2 | largest orbit sweep 86 deg | PASS |
| F3 | 18 / 18 pounces one line (max 29 deg after 0.1 s) | PASS |
| F3b | 0 reflex ticks in PERCH / POUNCE | PASS |
| F4 | 0 ticks with two teammates in ball-going roles (raw two-within-250 px: 32 ticks, reported) | PASS |
| F5 | see below | **partial / FAIL** |
| F6 | 14 / 14 non-shortcut commits <= 500 px/s (4 shortcuts); longest perch 0.32 s | PASS |
| F7 | 0 role snaps at 1.5 s (11 placements reached the mark untouched) | PASS |
| F8 | 17 / 18 pounces touched within 0.6 s (the miss was cut short by the rival's touch) | PASS |

**The 6 first touches that were not a pounce (the F1 failure classes):**
- **A. Claimer's own low-fuel approach (2: CENTER p01, drift p03).** Under the 20-fuel approach floor the claimer takes InputBot's
  refuel dive; it was already carrying 900-1,100 px/s toward the ball and the dive aims only at a floor x, so it slid into the ball
  (fuel 3-8 at the touch).
- **B. Fuel-less ballistic non-claimers (3: CENTER p05, BOWL p00, BOX p01).** Keepers at 0 fuel, two straight after a super (2,300-2,900
  px/s), one falling from 200 px above: nothing a brain can steer.
- **C. Momentum at the claim (1: CENTER p03).** The goat was 149 px from the ball at 856 px/s when it was claimed (touch 0.07 s later).
With gates removed, 6 / 24 placements were touched before the ball could settle (0.1-0.5 s).

**F5 (eyes on `WK-230b2_F5_{center,bowl,box,drift}_closeups.png`, 10 Hz ball-centred, role letters, perch cross):** when the pounce
happens it IS the hawk: BOX p02 / CENTER p02 a goat hangs above-behind for 0.2-0.3 s ("H") and drops in one line; CENTER p00 and BOX
p05 are the mirrored showdown (both goats dive from opposite perches and meet at the ball, which pops up between them). No hover ring,
no fly-past, no snap at 1.5 s. What fails the words: (1) the ball often rests ALONE 0.6-1.0 s after the settle while both claimers fly
in from 700-1,000 px away (claimed on time; distance is the cost), so "notice" reads late; (2) one third of the restarts are not the
pounce but a skid or a ballistic goat (classes A-C); (3) CENTER p02's -15 deg aim error put the diver into the floor in front of the ball
and it skidded in (a "goat off the trampoline next to the ball" frame, though it converted).

**Not run (per the gate):** build screen, pilot, A/B; no build copy or jobs made. Candidate builder fixes for a re-gate (not done):
class A = fly the claimer's low-fuel refuel through the claim controller (braked descent to the behind-the-ball floor point instead of
the generic dive); class C = skip a claimer already closing at > ~600 px/s inside ~250 px (let its touch count, or pick the next CPU).
Class B is outside any brain: the designer should say whether F1 counts ballistic 0-fuel touches (they are real play) or exempts them.

### 7.10 Re-gate after the class A / C fixes (gameplay-programmer, 2026-11-22; ruling: class B stays counted, F1 not restated)

**Build `7d42918`** (on top of 4e1677e; switch still OFF, OFF = HEAD brain). Fixes, thresholds from first principles (not fitted to the
7.9 placements):
- **Class A:** an approaching claimer under the 20-fuel floor no longer takes InputBot's generic refuel dive. The claim controller flies
  it to a floor point 260 px beside the ball **on its own side** (`wk230b_refuel_dx`). x is braked onto that point, the descent is a
  steady 600 px/s (`wk230b_refuel_dive_v`, under the 800 boost terminal: a paying bounce, not a skid), and it goes over the top if the
  line clips the ball. Own side, not "behind": in a dev probe the behind-side point made a 10-fuel goat burn its tank climbing over the
  ball.
  Dev check (forced 10 fuel at the claim, 4 placements, not gate data, `scratchpad .../WK-230b2/devA*`): every dry claimer descended
  beside the ball, bounced back to ~20 fuel, then perched and pounced; no skid.
- **Class C:** a claimer is already diving at the ball when all of these hold:
  - it is closing faster than the perch-entry speed (`wk230b_momentum_v` 450);
  - its velocity line meets the ball (miss < ball r + body);
  - its velocity lies inside the pounce cone (15-75 deg below horizontal, toward the target goal: a floor skid or an own-goal push
    never qualifies);
  - contact is less than one of its own reaction ticks away (`BotProfile.reaction_time`, 0.28 s at L3).

  That flight is committed as its pounce ("momentum": heading = its velocity, no second error roll).

**Paper check (before the run):** 12 + 2 (A) + 1 (C) = 15 / 18 against 13 needed, with B counted. It held on paper, so the gate was run.

**Fresh F gate:** port 9103, all-CPU L3, both switches ON, rule 0, real time, the same F0-F8 rules and spots. New draws:
- free-play time before each placement is drawn 2.0-4.0 s from seeds 2311 / 2312 / 2313 / 2314 (CENTER / BOWL / BOX / drift);
- the six drift starts are drawn from seed 2311 (x 1031, 1191, 1058 at +150 px/s; 1663, 1634, 1633 at -150 px/s).

Rig and data are in `tools/out/wk/WK-230b2_F2/`; the report is `fgate2_report.txt` there. **VERDICT: FAIL (F1 by-pounce again; F5
partial).**

| # | Result | |
|---|---|---|
| F0 | detector unchanged (4 / 4 in 7.7.3) | PASS (carried) |
| F1 | settle -> first touch median 0.80 s, max 1.43 s; **by a pounce 13 / 20** (4 of 24 touched before the settle, excluded; 17 / 24 scaled to 20 needs 15) | **FAIL** (timing passes) |
| F2 | largest orbit sweep 165 deg | PASS |
| F3 | 17 / 18 pounces one line (94 %) | PASS |
| F3b | 0 reflex ticks in PERCH / POUNCE | PASS |
| F4 | 0 ticks (raw two-within-250 px: 77, reported) | PASS |
| F5 | see below | **partial** |
| F6 | 12 / 13 non-shortcut commits <= 500 px/s (shortcut 4 + momentum 1 exempt; strict reading with momentum counted 12 / 14, also passes); longest perch 0.34 s | PASS |
| F7 | 0 snaps (12 placements reached 1.5 s untouched) | PASS |
| F8 | 16 / 18 pounces touched within 0.6 s (both misses cut short by another goat's touch) | PASS |

**What the fixes did:**
- **Class A: gone.** 0 claimer low-fuel skids.
- **Class C: converted once.** drift p03: BUTCH's 1,150 px/s dive was committed as its pounce and hit 0.06 s later.
- **Class B: 2.** drift p01 is a refuel-diving cover at 7-18 fuel. drift p02 is a claimer with 0 fuel falling across the ball 105 px
  away at the claim tick, outside the cone, so it was not counted as momentum.
- **New dominant class D: 5 of 7.** Non-claimers WITH fuel (57-99) fly through a claimed ball. These are mostly keepers and covers in the
  danger-recovery reflex (`_wk161_path` "recover") or on a keeper route at 1,300-1,750 px/s: bowl p05, box p02 / p03 / p04 / p05.
  4 of the 5 are on THE BOX, where the keepers' mouth routes and the recovery dives cross a doorstep ball. In 7.9 this class did not
  show (all 3 non-claimer touches there were 0 fuel). The fixed placements had not sampled it, which is why the 7.9 paper check (15 / 18)
  missed it.

**F5** (`WK-230b2_F5_{center,bowl,box,drift}_closeups.png`, looked at): where it happens it is still the hawk and the showdown (BOX
p00: both claimers perch and dive; drift p04 / BOWL p02 hold and drop). It still fails the words because:
- the ball sits alone 0.6-1.0 s (BOX p02 and CENTER rows) — **not the same cause as A / C**: it is the claimers' distance at the claim
  (700-1,000 px) plus approach braking, so it is noted, not fixed;
- non-claimers barrel through the claimed ball (class D);
- on BOX the approach often comes in at ball height beside the ball before climbing to the perch (BOX p05 ZIGGY, ~0.4 s at arm's
  length). The "never below perch height inside 400 px" rule bounds the TARGET, not where the goat already is.

**Not run:** build screen, pilot, A/B; no build copy or jobs. The 7.9 raw frames are deleted (rows / sheets kept); the 7.10 frames are
kept for the next pass. Candidate next steps (designer's call, not built):
- D: non-claimers give a claimed ball the WK-108 clearance in their keeper / cover / recovery steering;
- or F1 restated for touches by goats not in a ball-going role. That is a bar change, so it is not the builder's to make.

### 7.11 PRE-DATA: the frozen bars re-checked for the gate-less HEAD (gameplay-programmer, 2026-11-22; before any WK-230b A/B, pilot or screen data)

**Why this section exists.** DECISIONS 0e1e6ce waives the F gate for the A/B only: the pilot, screen and A/B run on the 7d42918 brain with
the 7.4 bars frozen. A ship also needs a creative-director felt pass on a WK-93 recording. Since 7.4 was frozen, the owner removed the
kickoff gates (7f3ba42, `sports_kickoff_rule` 0). Every number 7.4 cites was measured on GATED builds: the WK-230 OFF arm (rule 1, timed
gates opening at 3.5 s) and WK-201c. This section restates what has to change for rule 0, before any data. **Nothing in 7.4's lines,
n, seeds or blocks changes except what is listed here.**

**Restatements (all pre-data):**
1. **Every bar is read against THIS batch's OFF arm** (OFF = `GB_WK230=0 GB_WK230B=0` on the same rule-0 build). The "OFF (WK-230 off
   arm)" column of 7.4 and the OFF figures in its chance-fail column are gated context only and are not used by any line. 7.4's lines
   were already written "vs this batch's OFF" for P2, G1-G9; this makes it explicit.
2. **P1 is the one absolute line** (ON <= floor(0.002 x ON kickoffs) on >= 2,000 ON kickoffs). It cites no OFF value, so it stands as
   written.
3. **T (section 4: "T = 3.5 s ball clock") becomes T = 0 (the whistle = GO).** T = 3.5 s was the timed gates' opening time. With no
   gates, a kickoff is live and scorable from GO, so "first touch > 8 s after the whistle" is measured from GO. This only moves where cf
   starts; P1's line and D8 / P2 are untouched (D8 already runs from GO). `wk230b_stats.py` now defaults T = 0 (env `WK230B_T`). With
   `WK230B_T=3.5` it still reproduces section 6.1's gated P1 / P2 / G1-G8 values exactly (re-checked on the WK-230 raw).
4. **New E check (rig, not a bar):** every run's `meta.tuning.sports_kickoff_rule` = 0. A run with the gates on is reported and
   excluded, like a knob mismatch.

**Chance-fail at the planned n.** Run with `prereg_rule0.py 2000 2311`; output `tools/out/wk/WK-230b_data/harness/prereg_rule0_out.txt`.

*The pool.* There is no gate-less Rocketball headless data with this recorder, so the pool is the gated HEAD-sim OFF runs:
- bot: WK-230 offbot + WK-109b a0bot + a0rbot, 180 runs (30 per court);
- hum: 63 runs;
- lad: 8 runs.

It stands in for run-to-run NOISE, not for rule-0 LEVELS. That is why P1 / P2 are also given across x0.5-x2 of the pool's OFF rates.
Arms are drawn independently with replacement per court at the planned n (bot 20 per court = 120, hum 15, lad 8).

| Bar | Line (vs this batch's OFF) | Null-arm chance-fail (no effect) | Chance-fail of a real effect |
|---|---|---|---|
| P1 | ON <= floor(0.002 x ON kick) (<= 4 at 2,100) | the null arm should fail. Pool OFF (T = 0) 0.45 %: null PASS 0.05. At x0.5 (0.23 %): null PASS 0.47. At x2: 0.00 | best (ON 0.10 %) 0.06; plausible (0.17 %) 0.29 |
| P2 | ON <= 0.3 x OFF | the null arm fails 1.00 (wanted) | OFF D8 x1 (0.040 per kick): best 0.19x 0.03, plausible 0.25x 0.21. x0.5: 0.10 / 0.27. x2: 0.00 / 0.14 |
| G1 | own share ON <= OFF + 4 pts | 0.001 | |
| G2 | rally median OFF - 1.5 .. + 3.0 s | 0.000 | |
| G3 | bot goals/min 0.90-1.15 x OFF | 0.000 | |
| G4 | stuck <= 1.10 x OFF | 0.000 | |
| G5 | underside <= 1.10 x OFF | 0.000 | |
| G6 | couch CPU own: Wilson upper ON <= OFF + 5 pts | 0.026 | |
| G7 | hum goals/min 0.90-1.15 x OFF | 0.009 | |
| G8 | L4 share ON >= OFF - 10 pts | 0.077 | |
| G9 | pin stalls ON <= 2 x OFF(scaled) + 5 | <= 0.011 for OFF 0-30 (Poisson both arms) | |
| | family-wise G1-G8 (null) | **0.110** | |

**Reading:**
- No guardrail's null-arm chance-fail is above 0.25 (the highest is G8, 0.077).
- No bar is unreachable: P1 and P2 both pass a best-case effect with >= 0.90 probability at every OFF level tried.
- P1 loses its power to show an effect if rule-0 OFF runs below ~0.3 % (a null arm then passes ~half the time). That was already true of
  the gated case. P2 carries the effect, as section 4 said.
- n: the gated pool gives a median of 2,067 bot kickoffs per 120-run arm (P(< 2,000) = 0.015). Rule 0 should add goals, not remove
  them, and the 7.6 top-up rule covers a shortfall.
- What this cannot know: rule-0 LEVELS (gpm, rally, D8 rate). Lines G2 / G3 / G7 are relative to this batch's OFF, so a level shift
  changes the reference, not the chance-fail. Rule-0 dynamics may change the per-run variance; the pool's variance is the best proxy
  available before data.

**Unchanged:**
- 7.3 pilot (WK-230 ON alone at HEAD = rule 0, seeds 900-905, 24 runs) and the build screen (both ON, seeds 906-911: floor stretches >
  6 s per kickoff <= 0.5 x the pilot's). Both arms are gate-less, so the screen compares like with like.
- 7.6 A/B: 288 runs, seeds 251-283, blocks, run settings and ship rule. The ship rule is now also subject to the CD felt pass of
  DECISIONS 0e1e6ce.

### 7.12 Results (2026-12-06): pilot and build screen; screen NO-GO, so no A/B was run

**Outcome: STOP at step 2 of `harness/RUN_ORDER.txt`.** The build screen failed its go / no-go line by one stretch. Under 7.3,
"FAIL = stop, no A/B (back to the builder)". None of the 288 A/B runs were started. No bar in 7.4 / 7.11 was evaluated. No bar,
line or class rule was changed. Tuning and code were not touched.

**Build.** `tools/out/wk/WK-230b_data/build/proj` = b113dee, re-verified before the runs. All 10,510 tracked files are present and
hash-match, except `project.godot` (MCP autoload stripped and the custom user dir set, as `BUILD.txt` / RUN_ORDER state). There are
4,845 imported files. The scratch_test harness is byte-identical to `harness/*.txt`. `wk230b_settle_extent_px` = 300.

**Step 1: pilot (7.3 0b).** 24 runs: `GB_WK230=1 GB_WK230B=0`, `bot` 2v2 L3, CENTER / BOWL / HAMMER YARD / MINEFIELD, seeds 900-905.
- Integrity: 24 / 24 complete, 0 SCRIPT ERROR, knobs (True, False) in every meta, `sports_kickoff_rule` 0.
- `pilot_classify.py ../pilot_raw` (`harness/pilot_classify_out.txt`): 453 kickoffs and 39 floor stretches over 6 s
  (**0.0861 per kickoff**).
- Classes:
  - N 33;
  - F-setup 3;
  - other 3.
- Flags (non-exclusive): N 33, F-duel 3, F-setup 3, F-reflex 1, F-fuel 2.
- Per court: CENTER 11, BOWL 10, HAMMER 11, MINEFIELD 7.
- Class-N response check (7.3): the smallest extent in 250-400 that catches ≥ 80 % of class-N drifts is **300 px** (28 / 33 = 85 %;
  250 px catches 20 / 33). The build already carries 300, so the pilot asks for no build change.
- The 3 F-setup stretches map to the 7.8.2a response, which the build already implements. This pilot was read, not acted on.

**Step 2: build screen (7.3; a go / no-go, not a bar).** 24 runs: both switches ON, same courts and recorder, seeds 906-911.
- Integrity: 24 / 24 complete, 0 SCRIPT ERROR, knobs (True, True), rule 0.

| Measure (`wk230b_stats.py screen ../pilot_raw ../screen_raw`) | Pilot (0b) | Screen | Line | Result |
|---|---|---|---|---|
| Floor stretches > 6 s per kickoff (end-touch floor class, the 7.3 measure) | 39 / 453 = 0.0861 | **20 / 460 = 0.0435** | ≤ 0.5 × pilot = 0.0430 | **NO-GO** |
| Same, in-stretch-median floor class (printed, not the line) | 23 / 453 = 0.0508 | 16 / 460 = 0.0348 | (0.0254) | would also miss |

- The screen halved the pilot's rate almost exactly (ratio 0.505). At 460 kickoffs, 19 stretches would have passed and 20 fails.
- Screen classes: N 17, other 3 (`harness/screen_classify_out.txt`).
- Screen per court: CENTER 6, BOWL 5, HAMMER 5, MINEFIELD 4.
- Of the 17 class-N stretches left, 10 would read settled at 300 px and 16 at 400 px. The pilot's figures were 28 / 33 and 33 / 33.

**What was not done.** No A/B, no top-up, no exclusions (none arose), and no ship ruling. The build copy was deleted after this
section was written. The raw data stays in `tools/out/wk/WK-230b_data/pilot_raw` and `screen_raw` (JSON + logs), with
`harness/pilot.log`, `screen.log` and `screen_result.txt`. The next step is the builder's / director's: 7.3 sends a NO-GO back to the
builder.

### 7.13 class-N diagnosis + re-baseline plan (2026-12-06)

Gameplay-programmer, offline only. No Godot runs, no code or Tuning change. Sources: `screen_raw` and `pilot_raw`, specifically the d4log
rows (4 Hz from 4 s into a stretch: ball pos/vel, WK-230 `idle`, WK-230b `st` = `_wk230b_settled`, and per CPU role / `ss` claim state / fuel /
`dv` / distance), plus `SportsMode._wk230b_*` / `_wk230_*` and `InputBot._wk249_kick` at HEAD. Scratch scripts are not kept. **Nothing in
7.1-7.12 changes.** The 7.12 NO-GO stands, and this section does not turn it into a pass.

#### 7.13.1 What "class N" is in the screen

- **The class name is misleading for the v2 build.** `pilot_classify.py` flags N from the **WK-230 anchor** (`idle` < 1.5 s in >= 50 % of
  rows, i.e. the ball leaves a 250 px circle). It does not read the WK-230b settle detector (`st`) or the claim state (`ss`).
- **What the logs show:** every one of the 17 class-N stretches DID read settled and DID get claimed before it ended.
  - The touch that ended the stretch was made by a claimer in 15 / 17: 12 pounces, 1 WK-230-geometry fetch and 2 during the approach.
    The other 2 were WK-108b `line_up` touches.
  - The "10 / 17 at 300 px" figure in 7.12 is the classifier's `trav1s x 0.75` proxy. It is not the detector.
- **They are short.** 15 of the 20 screen floor stretches are 6.0-6.9 s long. Floor stretches over 7 s fell from 21 in the pilot to 5 in
  the screen (0.23x), and over 8 s from 9 to 2 (0.22x). Any untouched stretch over 8 s fell from 10 to 4. This is diagnosis, not a bar:
  the 7.3 screen measure is "> 6 s", and that is the line that failed.

**Sub-causes of the 17 (settle onset = first logged `st` row; latency = from onset to the touch):**

| Sub-cause | n | What it looks like | Who is nearest / why nobody touches earlier |
|---|---|---|---|
| **N-roll** (late settle: the ball is still live by F0's definition) | **9** | A hard hit (exit 1,000-2,400 px/s) leaves the ball skimming the trampoline floor. At the 4 s mark it is still doing 370-830 px/s horizontally, decelerating at ~150-250 px/s^2. It reads settled only once its 0.75 s mean speed is under ~350 px/s: **4.3-5.8 s** into the stretch. The claim then converts in 0.85-1.98 s (median ~1.3 s). Lengths 6.22-6.86 s. Stretches: bowl907/5, bowl908/19, bowl909/1, center910/17, hammer908/1, hammer908/17, hammer910/2, hammer910/9, minefield908/17 | Before the settle, the WK-108b brain owns the ball (live by 7.1). The rank-0 `line_up` goat gets within 148-274 px in 7 / 9 and then flies past: its role flips `line_up -> trackback / cover` as the ball runs on. The ball is often rolling toward that goat's own goal, so its "behind" point is ahead of a moving ball. Chasers are dry in some rows (fuel < 15 or refuel dive) |
| **N-hop** (late or flickering settle from the ball's own bounce) | **2** | The ball hops in place 260-460 px high, over the 300 px diagonal. `st` flickers on and off, and each 0.3 s off ends the claim ("unsettled"), so it is re-picked and re-approached. Stretches: bowl906/9 (6.23 s), hammer911/1 (6.13 s) | Claimers 250-400 px away keep restarting their approach |
| **N-slow-claim** (settled by 4.0-4.8 s, conversion 2.2-4.4 s) | **6** | Stretches: center909/2, center909/15, center910/9, center911/13, minefield908/4, minefield910/16. Lengths 6.24-8.40 s. **Both of the screen's > 8 s floor stretches are here** | (a) **Far field:** in 3 of them all four CPUs are 960-1,680 px away at the other end after a scramble, mostly at 0-20 fuel. The ball was cleared to the empty end, and the claimer has to refuel by bouncing, then cross the court. (b) **Dry claimer:** 44 % of all claim rows across the 17 are dry (fuel < 15 or refuel dive). In minefield908/4 a claimer sits at fuel 0 for 1.5 s and more. The pick is sticky for 3 s. Only 2 / 6 had a fuelled teammate the pick could have preferred |

The 3 non-N screen stretches ("other") are 2 untouched-from-GO kickoffs (center906/15, minefield906/12) and 1 settled ball with a slow
dry claim (bowl907/5 second stretch).

#### 7.13.2 Code paths, and what WK-249 does and does not change

- **N-roll is the F0 boundary working as designed.**
  - `_wk230b_tick` reads settled only when the 0.75 s window's bbox diagonal is <= 300 px, i.e. a mean speed <= 400 px/s.
  - F0 case 4 requires that a ball crossing at >= 400 px/s never reads settled, and 7.1 keeps any ball moving faster than that on the
    WK-108b brain byte for byte.
  - A decelerating roller reaches that speed only 4.3-5.8 s after the hit. With a ~1.3 s conversion, it lands at 6.1-6.9 s.
  - So 300 px is already F0's ceiling. 7.3's 250-400 px range was set before F0's 400 px/s case was written: 350 px reads 400-467 px/s
    balls as settled, and 400 px reads up to 533 px/s.
  - No knob inside F0 moves the N-roll onset by more than ~0.1-0.25 s. Checked: the horizontal-only extent in the 4 Hz re-sim gains 0 in
    7 / 9.
- **N-hop:** the diagonal test (`(hi - lo).length()`) adds hop height to drift. Ending a claim on 0.3 s off-trigger (`wk230b_unsettle_s`)
  turns a flicker into a re-pick.
- **N-slow-claim:** the causes are fuel economy (refunds while bouncing a dry goat) and court geometry (`_wk230b_pick` ranks a dry CPU
  only 600 px farther). This is shared L3 brain behaviour, not a WK-230b defect.
- **WK-249 (ca88147 / 2828cc5) at HEAD is inert.**
  - `Tuning.wk249_kick_rule` = 0 ("legacy kickoff exactly"), and `_wk249_kick` returns false at once with an empty plan.
  - Even with the rule ON, the kick taker drives only the **conceding team's striker**, only on **non-opening** stages
    (`wk249_showdown_opening`), and only **from GO until the first touch or 1.5 s of ball clock**.
  - After any touch, resting-ball behaviour is the unchanged WK-108b / WK-230b brain.

| Floor stretches > 6 s | pilot (39) | screen (20) | screen class N (17) |
|---|---|---|---|
| untouched from GO (the kick taker's only direct target) | **7** (all stages >= 2) | 2 | **0** |
| start at the stage's first touch (WK-249 ON replaces that touch with a kick; sign unknown) | 5 | 3 | 3 (stages 5, 9, 19) |
| start <= 2 s / <= 4 s / <= 6 s after GO | 10 / 10 / 21 | 4 / 8 / 10 | 2 / 6 / 8 |
| stage 1 (opening race, which WK-249 keeps) | 2 | 3 | 3 |

**Reading:**
- The kick taker can at most remove the from-GO stretches. That is the pilot's best case: 39 -> 32 per 453 = **0.0706 per kickoff**, far
  above the 0.0430 line.
- A missed 1,900 px/s kick is itself a roller generator, so WK-249 may add N-roll stretches as easily as remove them.
- At a true 0.0706 and ~455 kickoffs, P(observed <= 0.0430) = P(X <= 19 | 32) ~ **0.01**.
- **So the post-249 baseline is very unlikely to clear the line. Closing WK-230b on WK-249 grounds is not expected.** The re-baseline
  below is still needed if WK-249 ships, because the fresh screen must then use a reference from the same world.

#### 7.13.3 Proposal: ONE change, a "roller claim" (needs a designer ruling before any build)

**Context.** With no change at all, a fresh 24-run screen passes by chance at about **0.47** (P(X <= 19 | lambda = 20)). That is not a
reasonable use of the last gate.

**The in-bounds option, and why I don't recommend it.** The only builder-side option inside F0 and 7.1 is to split the extent: horizontal
<= 300 px, plus a separate vertical cap for surface-resting windows. That fixes N-hop flicker. Its expected effect is -1 to -2 stretches,
which gives a pass of ~0.55-0.65. Not recommended for the last gate.

**The proposed change.** It targets N-roll, the dominant sub-cause:
- **Trigger:** the WK-230b claim trigger also fires on a **floor roller** when all three hold:
  - the ball has been untouched for >= `wk230b_roll_after_s` (**3.0 s**);
  - the settle window's lowest point is within ball radius + 30 px of a surface (7.8.1's surface-resting test);
  - the window's mean horizontal speed is <= `wk230b_roll_speed` (**550 px/s**) and not rising (second-half mean <= first-half mean).
- **What stays the same:** the claim machine (one owner per team, perch and pounce with the drift-led reference, no role snap), the settle
  detector and F0's 4 / 4.
- **Why this needs the designer:** it deliberately hands balls between 400 and 550 px/s that have gone **3 s untouched** to the claim. That
  breaches 7.1's "live play > ~400 px/s runs WK-108b byte for byte" for those balls only, so it is a design call (game-designer, then
  director) and not mine to make.
- **Fantasy check:**
  - The look is "a ball rolling unattended for 3 s gets claimed": one goat per team swings above it and pounces. Pillar 2 (no ball left
    to die).
  - The risk is a visible snap at the 3 s mark. A rendered F7-style "no snap at 3 s" check and roller placements (450 / 550 px/s floor
    launches; F1 / F3 / F6 / F8) would have to pass before any screen.
- **Expected effect (offline counterfactual on the 20 screen stretches, crude):**
  - Method: the onset moves to the first 0.75 s window under 550 px/s (back-extrapolated before 4 s, floored at 3.0 s); conversion latency
    is unchanged + 0.2 s for the moving ball.
  - Result: **8 / 20** end <= 6 s (6 / 20 at 467 px/s). That is **20 -> ~12-15**, a screen pass of ~0.85-0.95.
  - If pounce conversion on a moving ball is 0.5 s slower than on a settled one, the effect roughly halves (-3 to -4, pass ~0.75).
  - Unproven: perch-and-pounce on a 400-550 px/s ball. The 450 px/s perch-speed condition may not hold, which leaves the 0.6 s
    "pounce anyway in cone" rule.
- **It does not touch N-slow-claim** (fuel economy, far field), and so not the > 8 s tail either.
- **If the designer rejects the roller claim:** I recommend **scope-check now** (CUT / DEFER), not a screen with the in-bounds change. The
  > 7 s / > 8 s tail already fell to ~0.22x. What remains is a 6-7 s structural floor set by F0.

#### 7.13.4 Re-baseline batch (PRE-REGISTERED here, before any data; for the headless slot)

1. **Only if WK-249 SHIPS** (its ship commit sets `wk249_kick_rule` default = 1).
   - If WK-249 does not ship, there is **no batch**. The kickoff is the legacy one and the kick taker is inert, so the 7.12 pilot (0.0861;
     line 0.0430) stays the reference.
   - Queue: after WK-249's ruling, before any WK-230b class-N code.
2. **Build.** The WK-249 SHIP commit, or the first later HEAD with no other default-on change to `InputBot.gd`, `SportsMode.gd`, `Ball.gd`,
   the sports `Tuning.gd` block or the four courts' JSON. Prepared as 7.6:
   - git archive, hash-verified src / scenes / levels / `project.godot`;
   - MCP autoload stripped, custom user dir, class cache copied;
   - hash in `BUILD.txt`;
   - the WK-230b harness with the same recorder (`d4log=1`).
3. **Arms**, read as independent samples, same seeds in both:
   - **Z** = `GB_WK230=0 GB_WK230B=0`, the shipping world without either dead-ball rule;
   - **P** = `GB_WK230=1 GB_WK230B=0`, the 7.3 pilot replica;
   - `GB_WK249` unset (shipped default). Every other `GB_*` unset, as `mkjobs.py`.
4. **Runs.** `bot` 2v2 L3 on CENTER, BOWL, HAMMER YARD and MINEFIELD, seeds **920-925** (unused: only 900-911 appear in any `jobs*.txt`;
   the builder re-greps every `jobs*.txt` before running).
   - Settings: 240 s, goal cap 999, wall 800, `--fixed-fps 120`, timeout 900, `run_jobs.sh -P 2`.
   - Size: **24 runs per arm, 48 runs, ~50 min.**
5. **Measure.** The 7.3 screen measure, unchanged: floor untouched stretches > 6 s (end-touch floor class) per kickoff, from
   `wk230b_stats.py` / `pilot_classify.py`.
6. **E checks:** 0 SCRIPT ERROR; every run complete; meta has `wk249_kick_rule` = 1, `sports_kickoff_rule` = 0 and both WK-230 knobs equal
   to the arm. Failing runs are reported and excluded, never re-rolled.
7. **Decision (frozen now).** The number is **Z**:
   - **Z <= 0.0430 -> CLOSE WK-230b.** WK-230 stays unshipped too. Record a DECISIONS entry. No screen.
   - **Z > 0.0430 -> not closed.** P replaces the 0.0861 pilot as the 7.3 reference (same ratio, same measure), so the fresh screen's line
     is **0.5 x P**. The screen itself: both ON, the same 4 courts, seeds **926-931**, on a build with the same base plus the ruled
     class-N change.
   - **A fresh screen miss -> scope-check** (DECISIONS 2026-12-06). No further rounds.
8. **Reported, not gating:**
   - Z and P counts of > 7 s and > 8 s floor stretches;
   - from-GO stretches per arm;
   - the 7.13.1 sub-cause table recomputed from `st` / `ss` (fresh screen too);
   - `wk249` kick runs per stage.
9. **Prediction, written before data:** Z ~0.07-0.12 (not a close), P ~0.07-0.09. P(close) ~0.01 if WK-249 removes every from-GO stretch
   and nothing else moves.


### 7.14 Designer ruling on 7.13: the roller claim, and the scope check (game-designer, 2026-12-06; before any class-N build, re-baseline, rendered or screen data)

**Status.** Written on b516d2a, after 7.12 (screen NO-GO) and 7.13 (diagnosis), before any data this section could be fitted to.
Nothing in 7.1-7.13 is rewritten. The 7.4 / 7.11 bars, the 7.6 A/B and ship rule (plus DECISIONS 0e1e6ce's CD felt pass), F0 and the
7.12 NO-GO all stand. This section does four things: (a) amends 7.1 for one class of ball and specifies the roller claim, (b) fixes its
rendered gate, (c) gives the scope-check verdict with pre-committed outcomes, and (d) amends 7.13.4. **Git:** written without shell
access; the orchestrator commits it.

#### 7.14.1 Fantasy-fit check: a roller today, and with the claim

- **Today (the 9 N-roll rows of 7.13.1).** A hard clear leaves the ball skimming the floor at 370-830 px/s. The rank-0 goat closes to
  148-274 px, then **flies past** as its role flips to trackback / cover. Nobody touches the ball for 4-6 s while it dies across the
  court. A naive viewer sees a goat fly past a loose ball and four goats ignore it. GAME_ESSENCE calls this dumb motion, and it is a fail
  even when the numbers pass. Nobody is playing that ball, so it is not live play in any sense a player would recognise. 7.1's
  ~400 px/s line was a proxy for "contested", and on a decelerating floor roller the proxy is wrong.
- **With the claim, done right.** One goat per team turns and runs the dying ball down. It catches the ball from behind and dives
  through it toward goal, or it gets in front of a ball rolling at its own net and clears it back. That reads as a player chasing a loose
  ball. **It fits.**
- **With the claim, done wrong, it reads as a robot.** There are four tells. This section forbids each one and the R gate measures each one:
  1. **The 3 s snap.** Both teams' goats turn on the same tick at exactly 3.0 s, faster than any normal decision turn. Two parts of the
     settled claim as built would cause this on a roller: the claim start forces both teams to re-decide on that tick (7.9), and the
     approach stick runs at `wk230b_fly_turn_mult` 3. Both are fine on a settled ball that goats are already circling. On a roller they
     make the pickup a visible timer.
  2. **The escort.** This comes from running perch and pounce on a moving ball. The perch-speed condition (< 450 px/s within 90 px of P)
     cannot hold while P moves at up to 550 px/s, so the goat shadows the ball for the 0.6 s forced-pounce wait. A goat flying alongside
     a rolling ball without hitting it is the hover ring, in motion.
  3. **The tail-chase.** A claim on a ball faster than a goat's cruise speed leaves the claimer trailing it across the court.
  4. **Claim flicker.** A roller that slows into a settle gets re-picked at the hand-over. That is the N-hop pathology in a new place.
- **Verdict.** The roller claim passes the fantasy-fit check **on the terms of 7.14.2 and only on those terms**. As proposed in 7.13.3,
  with the settled claim's machinery applied unchanged, it would show tells 1 and 2.

#### 7.14.2 (a) RULING: the roller claim is ALLOWED, amended

**7.1 is amended for exactly one class of ball, the *dying roller*.** A ball is a dying roller when all four hold:
- it has been untouched for >= `wk230b_roll_after_s`;
- it is surface-resting by 7.8.1's test (the settle window's lowest point is within ball radius + 30 px of a surface);
- the settle window's mean horizontal speed is <= `wk230b_roll_speed`;
- it is not rising: the window's second-half mean horizontal speed is <= its first-half mean.

A dying roller is a claim trigger alongside "settled" and "WK-230 idle 1.5 s". Every other ball moving faster than ~400 px/s net stays
on the WK-108b brain byte for byte, as 7.1 says. F0 is unchanged and is not re-run: the roller is a separate trigger and never makes a
ball read "settled". OFF is still the HEAD brain byte for byte.

**Terms (these make it a chase, not a timer):**
1. **The CPU picks the claim up on its own clock.** The roller trigger does NOT force a re-decide. Each CPU sees the new claim on its own
   next scheduled decision tick (L3: within 0.3 s), the same way it notices any other change. The two teams' claimers therefore turn at
   independent moments. The settled trigger keeps its 7.9 behaviour.
2. **It turns at a normal rate.** For the first 0.4 s after pickup, and whenever the claimer is more than 400 px from the ball, its
   flight-stick turn rate is its level's `bot_flight_turn_rate` (L3: 8 rad/s), with no `wk230b_fly_turn_mult`. Inside 400 px the
   braked-arrive multiplier may apply, as it already does in the approach.
3. **It runs the ball down without perching.** On a roller claim the PERCH state is skipped (hold 0). The claimer flies APPROACH to the
   drift-led perch point, with 7.8.2 steps 1-2 unchanged ("behind" = the side away from its target goal; t_lead clamped to 0-0.8 s). It
   commits the POUNCE on the first tick that meets any one of:
   - (a) it is within `wk230b_perch_radius` of P, at any speed;
   - (b) it meets the 7.8.2 shortcut (in cone, <= 320 px, >= 60 % toward the ball, < 900 px/s);
   - (c) it meets the 7.10 momentum rule.

   There is no 0.6 s wait and no speed condition. The pounce itself is 7.8.2 step 5 unchanged: cone 15-75 deg below horizontal toward
   the target goal, heading locked, one aim-error roll, 25 deg turn cap, 0.6 s, and whiff -> RECOVER -> APPROACH. On a ball rolling
   toward the claimer's own goal, "behind" is in front of the ball, so the claimer gets ahead of it and clears it back. That is correct
   by construction.
4. **One claim lasts through the hand-over.** A claim keeps running while ANY trigger holds (settled, idle 1.5 s, or dying roller). A
   roller that slows into a settle keeps its claimer, which switches to the settled behaviour (PERCH re-enabled) with no re-pick. A
   roller claim is released when no trigger has held for `wk230b_unsettle_s` (0.3 s). For that release test, the roller's speed
   condition is read at `wk230b_roll_release_speed` (hysteresis).
5. **Everything else is unchanged:** the pick, the fuel rules, the teammate, humans and Dropshot (7.8.1 / 7.9 / 7.10). The roller trigger
   cannot overlap WK-249's kick window (GO -> first touch or 1.5 s) because it needs 3.0 s untouched.

| Knob (Tuning, `# WK-230b`) | Value | Rationale |
|---|---|---|
| `wk230b_roll_after_s` | **3.0 s** | The same "outer limit of a loose ball being dealt with" as `wk230b_claim_timeout_s`. A clear at a 1,000-2,400 px/s exit crosses the court in < 3 s, so a ball still untouched at 3 s is no longer a pass or a shot in flight. An earlier trigger takes live balls from the line-up brain (7.1's blast radius). A later one gives back the N-roll stretches (7.13.3's counterfactual already floors the onset at 3.0 s) |
| `wk230b_roll_speed` | **550 px/s** | Must stay under cruise speed so the claimer gains on the ball (tell 3). FEEL_REFERENCE's design terminal is 650 px/s and the built `normal_boost_max_speed` is 800, so at 550 the claimer closes by >= 250 px/s on cruise alone, more under the 1,100 approach cap. A lower cap (450-500) gains almost nothing over F0's 400 px/s boundary |
| `wk230b_roll_release_speed` | **650 px/s** | 100 px/s of hysteresis over the trigger, so window noise on a ball near 550 does not flicker the claim (tell 4). 650 is also FEEL_REFERENCE's terminal: a ball faster than a goat flies is live again |
| not-rising test | second-half mean <= first-half mean (strict) | As proposed in 7.13.3. A ball speeding up (down a BOWL slope, off a bumper) is live. This is not a tuning range: the R gate reports flicker but does not tune this test |
| roller PERCH hold | **0** at every level | No hang over a moving ball (tell 2). On rollers the decision clock (term 1) and the single aim-error roll desync the levels |
| roller turn rate | level `bot_flight_turn_rate` while > 400 px away and for the first 0.4 s | Term 2 (tell 1) |

**Why allow it rather than reject it:**
1. On its merits, it fixes a visible motion pathology: a goat flies past a loose ball and the whole court ignores the ball for 4-6 s.
2. 7.1's line was there to protect live-play shot quality. That protection is the 7.4 guardrails (G1 own goals, G2 rally, G3
   goals/min, G8 ladder), and the A/B still runs them unchanged.
3. The in-bounds alternative (the box split, pass ~0.55-0.65) does not touch N-roll, so it would spend the last gate on a coin flip.

**Rejected:**
- running the settled claim unchanged on rollers (tells 1 and 2);
- a speed cap under 550.

**Expected effect:** 7.13.3's estimate of ~0.75-0.95 for the screen stands. Picking the claim up on the CPU's own clock adds ~0.15 s of
mean latency. Skipping the perch saves the L3 hold (~0.2 s).

#### 7.14.3 Rendered "no snap" gate R (before any screen; criteria fixed now)

**Rig:** the 7.10 F rig (`fgate2.gd` placements, every-tick `rows.json`, 10 Hz frames, mode events). Run it with both switches ON and the
roller trigger built in, all-CPU L3, rule 0 (and WK-249's shipped default, whatever it is), in real time, on the port the
rendered-slot order gives.

**Placements:**
- A floor ball launched along the floor at **450, 550 and 1,200 px/s**, each in both directions, on **CENTER** and **THE BOWL**: 12
  placements. The 1,200 px/s launch decelerates through the cap after 3 s, which is the N-roll profile.
- Free-play time before each placement is drawn from 2.0-4.0 s on fresh seeds **2321 / 2322**.
- A placement counts if the ball reaches a roller trigger untouched. Earlier touches are play: they are reported and excluded.
- **At least 8 placements must count.** If fewer do, add placement pairs from seeds 2323 upward, up to 24 placements in total. Fewer than
  8 at 24 is reported as "the rig cannot sample this", not as a pass.

| # | Check | Pass |
|---|---|---|
| R0 | **Trigger correctness**, over every tick including free play. No roller trigger may fire while the touch age is < 3.0 s, the window's mean horizontal speed is > 550, the second half is faster than the first, or the ball is off the surface. An OFF smoke run has 0 claims | 0 ticks |
| R1 | **No forced pickup.** Each claimer's first claim-driven decision lands on its own scheduled decision tick, not on the trigger tick through a forced re-decide. The two teams' pickup times are reported | 100 % of roller claims |
| R2 | **No snap turn.** The emitted stick turn rate is <= 1.1 x the level's `bot_flight_turn_rate` for the first 0.4 s after pickup and while the claimer is > 400 px from the ball | 100 % of roller claims |
| R3 | **No escort.** Count cases where a claimer stays within 300 px of a ball moving > 200 px/s for > 0.6 s without a pounce commit or a touch | 0 cases |
| R4 | **It runs the ball down.** Time from the roller trigger to the first touch by any goat | median <= 1.8 s, max <= 3.0 s |
| R5 | **One claim.** Re-picks at the roller -> settled hand-over; a claim ending and restarting within 0.5 s on the same untouched ball | 0 and 0 |
| R6 | **Carried from 7.8.3, on roller pounces:** F3 one line >= 90 %; F3b 0 ticks; F4 0 ticks from the trigger; F8 conversion >= 70 %. F6 is exempt (no perch). First touch by a pounce is **reported, not gated** (DECISIONS 2026-11-22) | all |
| R7 | **Eyes.** The creative-director (not the builder) reviews 10 Hz close-ups from 1.0 s before the trigger to the touch. They must read as "a loose ball dying on the floor; a goat turns and runs it down". They must not show: both teams turning on the same frame; a goat flying alongside the ball; a fly-past and U-turn (> 120 deg within 300 px of the ball); a dive into the floor in front of the ball | written verdict + sheet paths |

R4 rationale: in 7.13.3's counterfactual, onset (3.0-4.3 s) plus conversion has to fit within ~6 s. A median of 1.8 s fits that budget
at the late onset, with margin for the moving ball (+0.2-0.5 s).

**Fix rounds:**
- ONE builder fix-and-recheck is allowed, for R0 or R5 only. Those are trigger and claim bookkeeping, i.e. code defects.
- A fail on R1-R4, R6 or R7 is a felt failure. There is no fix round, and 7.14.4's DEFER applies.

#### 7.14.4 (b) Scope check

```
Scope check: WK-230b -> DO (one final, capped round; every miss is pre-committed to DEFER)
Deepen/widen: deepen (Rocketball CPU play in an existing mode; no new content) | Verb: Pillar 2 constant motion; FLY (the run-down)
  and BOUNCE (the pounce pops the ball off the trampoline). No core verb directly, which is a yellow flag; accepted because a dead
  ball stops every verb on the court | Notice: a > 8 s CPU dead ball is visible in any game with CPU seats. The build already cuts
  it to 0.22x, but it sits OFF, so the shipping game still has it. The 6-7 s residue on its own is marginal | Cost: S build (lane B)
  + one rendered R session + ~75 min headless (the re-baseline only if 7.14.5 triggers it, plus the screen); the 5 h A/B only on a
  screen GO | Delays: WK-238 / WK-237 (P3, lane B); nothing in the art, UX or level lanes
Action: re-baseline if triggered (7.14.5) -> roller claim (7.14.2) -> R gate (7.14.3) -> screen -> A/B per 7.6.
  An R felt fail or a screen miss -> DEFER; switches stay OFF; the code stays dormant.
```

**Reasons:**
- **Why DO, not DEFER now.** What is left is one S change. The fix for the > 8 s tail (pilot 9 -> 2) is built and its looks pass
  (F2-F8; the pounce reads as the hawk), and it can only reach players through this gate. Deferring now would shelve a working fix over a
  one-stretch miss of a proxy line, without trying the one change aimed at the cause. The roller claim is also justified on its own
  (7.14.1).
- **Why not CUT.** It duplicates nothing, and the Pillar 2 defect is real in the shipping game (WK-230's OFF arm: 36 floor D8 stretches
  in 1,030 kickoffs).
- **Why the cap.** This is the fourth gate after three misses (F1 twice, the screen once). The studio has already spent more on WK-230b
  than Rocketball dead balls are worth to a couch group. This is the last round, and its failure outcome is decided now, not after
  the data.
- **Opportunity cost against the rest of the list.** There is no open P0.
  - **WK-249 (THE KICK)** goes first in every lane it shares. WK-230b's build waits for WK-249's InputBot hunks to commit, and WK-249's
    A/B keeps the headless slot ahead of it.
  - **WK-244c kit 3 and WK-244d** are in the art and UX lanes, so there is no conflict.
  - **WK-256 (gravity duels), WK-260 (mines) and WK-253 / 255 / 261 (levels)** are Brawl, the core mode. **Their headless measures
    (WK-256b and the scans on the WK-206 harness) go ahead of WK-230b's re-baseline and screen** in the headless queue. WK-230b takes
    the slot only when no Brawl batch is waiting.
  - The R gate takes the next rendered slot after Soak #4.

**Pre-committed outcomes (no designer call is needed after the data):**
- R gate felt fail (R1-R4, R6, R7), or an R0 / R5 fail after its one fix -> **DEFER**.
- Fresh screen miss -> **DEFER**. This replaces "-> scope-check" in 7.13.4 step 7 and in DECISIONS 2026-12-06: this section is that
  scope check.
- Screen GO -> the 7.6 A/B, with the 7.4 / 7.11 bars unchanged. Any A/B fail -> 7.6's "both switches stay false", then **DEFER**.
- **DEFER means:**
  - `wk230_dead_ball_fetch` and `wk230b_settled_strike` stay false;
  - the code stays dormant (OFF = the HEAD brain; nothing is deleted);
  - BACKLOG marks WK-230b `[~]` with the failing line.
- **Reopen only if** one of these happens, and then re-baseline first, on new seeds:
  - (1) a creative-director cold pass or the owner names Rocketball CPU dead balls as a felt problem;
  - (2) the WK-108b live-play brain is reworked so that the rank-0 goat no longer flies past a rolling ball (the N-roll root cause).

#### 7.14.5 7.13.4 re-baseline: CONFIRMED, with three amendments (pre-data)

**Confirmed as written:**
- arms Z / P, seeds 920-925, courts, run settings, measure and E checks;
- Z <= 0.0430 -> CLOSE;
- P as the new reference, so the screen line is 0.5 x P;
- screen seeds 926-931;
- the prediction.

**Amendments:**
1. **Wider trigger.** The batch runs if WK-249 ships, OR if any other default-on change has landed since the 7.12 build (b113dee) by
   the time the fresh screen is built, in any of: `InputBot.gd`, `SportsMode.gd`, `Ball.gd`, the sports `Tuning.gd` block, or the four
   courts' JSON. The reference must come from the same world as the screen, whatever changed that world. Only when neither holds does
   the 7.12 pilot (0.0861; line 0.0430) stay the reference. If WK-249 does not ship, `GB_WK249` is unset and the meta check reads its
   shipped default.
2. **Order.** When the batch runs, it runs BEFORE any roller-claim code is written, so a Z close costs no lane-B time. 7.13.4 step 1
   already queues it "before any WK-230b class-N code"; this makes that binding. The R gate follows the build, and the screen follows
   the R gate.
3. **Miss outcome and reporting.**
   - Step 7's "a fresh screen miss -> scope-check" becomes "-> DEFER" (7.14.4).
   - Step 8 (reported, not gating) adds, for the fresh screen:
     - roller claims per kickoff;
     - roller -> settled hand-overs;
     - roller-claimed stretches by court;
     - the 7.13.1 sub-cause table with a new row, "roller-claimed".

**Nothing else moves:**
- the 7.4 / 7.11 bars and chance-fails;
- the 7.6 n, seeds, blocks and ship rule (plus the CD felt pass);
- F0;
- the 7.12 NO-GO.

**Director:** record the 7.1 amendment and the pre-committed DEFER in DECISIONS.
