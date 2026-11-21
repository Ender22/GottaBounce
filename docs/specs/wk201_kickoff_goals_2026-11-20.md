# WK-201: Rocketball "free goals" at the kickoff gate drop, per court (201a read + 201b pre-registration) (2026-11-20)

**Owner:** game-designer (bar + ruling) · **Builds 201b if it runs:** gameplay-programmer · **Verifies:** qa-playtester (201a fresh batch,
201b A/B), creative-director (WK-93 look at 3 BOWL kickoffs)
**Backlog:** WK-201 [P2][S+S] (CD7-01). The own-goal half of CD7-01 stays in WK-164.
**Inputs read:** VISION pillars, GAME_ESSENCE, FEEL_REFERENCE, BACKLOG WK-201 / WK-164 / CD5-03 watch, CD7 audit CD7-01, CD5 audit CD5-03,
WK-131 spec + A/B audit, WK-109 A/B audit (G5 gate-drop trip), WK-175 A/B audit (setup), DECISIONS 2026-11-15 WK-131 entries,
WEEKEND_LESSONS (WK-189 "compute the ceiling before the bar"), `Tuning.gd` WK-131 block, all 8 soccer court JSONs.

---

## 0. What this document is, and what it is not

- **The fresh 201a headless batch was NOT run in this session.** The design agent that wrote this had no shell or process tool, so it
  could not launch Godot (or git). Section 5 is the exact batch to run. It is still the gate for 201b.
- **What was done instead: an archival re-analysis.** Four existing headless datasets already log, per goal, `ball_t`,
  `gates_open_t`, `own_goal`, scorer, gate hits and spit. All of them ran on rule 1 with the gate at 3.5 s, on 4 of the 8 soccer courts:

  | Dataset | Build | Courts | Seats | Goals used |
  |---|---|---|---|---|
  | **WK-175 A/B** `tools/out/wk/wk175_ab/raw/sports/*.13.json` | 8fbcff8 (2026-11-16) | CENTER, BOWL, BOX, HAUL | `bot` = 4 × CPU L3 (`levels=3,3,3,3`); `hum` = 3 HumanSim3 + CPU L2 | 453 (3 arms OFF/WR/WS × 2 seat types × 240 s, seed 13) |
  | **WK-109 A0** `tools/out/wk/wk109_ab/raw_7005cf1/A0_*.json` | 7005cf1 | CENTER (H, B), BOX (B) | as WK-109 §1 | 266, **with a per-touch log** (`d_touches`) |
  | **WK-131 A1b** `tools/out/wk/wk131_ab/raw_71e55ca/A1b.*.json` | 71e55ca | CENTER | HumanSim3 × 3 + CPU L2 | 72, **with ball state at the open** (`snaps.open`) |
  | CD5 / CD7 rendered passes | HEAD of the day | CENTER / BOWL | HumanSim drivers | 19 / 11 |

- Extraction was by regex over the raw JSON (the last `goal` record of each 240 s WK-175 run repeats the previous goal and was dropped).
  The counts below are hand tallies of those extracts. QA re-derives them with a script in 201a (section 5.4).
- **The four unlockable courts (HAMMER YARD, MINEFIELD, THE CRUSHER, THE SCRAPHEAP) have no data at all.** Only the fresh batch can
  close them.

---

## 1. Player fantasy and pillar check

**Fantasy:** *"The whistle goes, the bars snap up, and whatever happens next is because somebody hit the ball."* No point should ever be
"we didn't do anything and it went in". That is the cheapest way to lose a point in the owner's favourite mode (P5 readable chaos,
P4 cheap and funny, not cheap and unfair).

**What we must not break:**
- **The KICKOFF GATES rule itself (WK-131).** It cut kickoff goals from 32.4 % to 2.8 % and lifted the CENTER rally median from 6.3 s
  to 10.4 s.
- **The "buzzer-beater".** WK-131 §4.3 ruled that a shot timed to reach the mouth as the bars lift is a goal, because the shooter timed
  the whistle. The ring drains in plain view, so this is readable skill, not a free goal. This spec keeps that ruling unless the data
  says carried shots are common (section 6, B2 only runs above a threshold).
- **P2 (constant motion):** no arm may add a phase where goats wait.

---

## 2. Metric definitions (all on the ball clock, game time)

| Symbol | Definition |
|---|---|
| `open` | `ks.gates_open_t` of the stage (3.503-3.508 s at T 3.5) |
| **G1** | goals with `ball_t − open` in [0, 1.0] ÷ all goals on the court. This is the backlog's "within 1 s of the gate open". |
| **h_ref** | the court's open-play scoring hazard in the next three seconds: goals in [open+1, open+4) ÷ the summed rallies still alive at the start of each of those 1-s bins |
| **E (gate excess)** | G1's hazard in [open, open+1) ÷ h_ref. **E = 1 means the first second after the open is no more dangerous than the next three.** That is the number a gate-specific defect would move. |
| **F (free gate goal)** | a goal in [open, open+1.0] with **no accepted touch in [open, ball_t]**. This is the real "we didn't do anything" case. Needs the per-touch log. |
| **C (contested gate goal)** | a G1 goal with ≥ 1 touch after the open (a scramble the players were in) |
| rally median | median `ball_t` per court |

---

## 3. Per-court results (archival)

### 3.1 The main table (WK-175 batch, gates at 3.5 s, all three arms pooled)

| Court | Kick distance (ball → mouth) | G1 (≤ 1 s after open) | 95 % Wilson | G1, OFF arm only (HEAD-like) | h_ref | **E** | Rally median | Other sources |
|---|---|---|---|---|---|---|---|---|
| CENTER PITCH | 1110 px | **13/105 = 12.4 %** | [7.4, 20.0] | 2/34 | 8.0 % | **1.55** (n.s., see 4.1) | 9.2 s | WK-109 A0: H 12/130 = 9.2 %, B 5/65 = 7.7 %. WK-131 A1b: 4/72 = 5.6 %. CD5: 4/19 |
| THE BOWL | 1110 px | **12/114 = 10.5 %** | [6.1, 17.5] | 4/38 | 11.5 % | **0.92** | 8.8 s | **CD7: 4/11** (the trigger) |
| THE BOX | **710 px** | **24/140 = 17.1 %** | [11.8, 24.2] | 4/43 | **15.2 %** | **1.13** | **7.6 s** | WK-109 A0 B: 2/71 = 2.8 %; WK-109 A2 B: 12/62 = 19.4 % |
| LONG HAUL | 1310 px | **9/94 = 9.6 %** | [5.1, 17.2] | 3/27 | 10.0 % | **0.95** | 11.0 s | WK-131 LH1 at T 3.0 (old T): 5/30 |
| HAMMER YARD | 1110 px | no data | | | | | | |
| MINEFIELD | 1110 px, **ball spawns at y 620, above the 650-950 mouth** | no data | | | | | | |
| THE CRUSHER | 1110 px | no data | | | | | | |
| THE SCRAPHEAP | 1110 px | no data | | | | | | |
| **Pooled 4 courts** | | **58/453 = 12.8 %** | | 13/142 = 9.2 % | 11.4 % | **1.12** | | |

The 1-s bins behind E (goals / rallies alive at the bin start):

| Court | [open, +1) | [+1, +2) | [+2, +3) | [+3, +4) |
|---|---|---|---|---|
| CENTER | 13/105 (12.4 %) | 11/92 (12.0 %) | 3/81 (3.7 %) | 6/78 (7.7 %) |
| BOWL | 12/114 (10.5 %) | 8/102 (7.8 %) | 11/94 (11.7 %) | 13/83 (15.7 %) |
| BOX | 24/140 (17.1 %) | 20/116 (17.2 %) | 12/96 (12.5 %) | 13/84 (15.5 %) |
| HAUL | 9/94 (9.6 %) | 9/85 (10.6 %) | 8/76 (10.5 %) | 6/68 (8.8 %) |

### 3.2 Arm split inside WK-175 (a cross-item flag, not a WK-201 finding)
- G1 by arm: **OFF 13/142 = 9.2 %**, **WR 28/160 = 17.5 %**, WS 17/151 = 11.3 %.
- WR vs OFF: two-proportion z ≈ 2.1, p ≈ 0.035. That is one seed (13), and WR.hum.box alone contributes 9 of the 28.
- Sports runs with the WR wall gate OFF at HEAD (`wk175_gate_modes`), so OFF is the HEAD-like column.
- **WK-175e (WR in sports, Next-10 #4) must carry G1 and E per court as a guardrail.**

### 3.3 Who scores the gate-window goals (WK-175, 58 goals)
- **`hum` seats (36 goals):**
  - The three HumanSim3 seats score 32 (89 %; they hold 75 % of the seats): P1 3 + 4 own goals, P2 9 + 3 OG, P3 9 + 4 OG.
  - The CPU L2 scores 4, with 0 own goals.
- **`bot` seats (22 goals, all four CPUs at L3, so there is no level gradient to read):**
  - The spread is even by seat: idx0 5 + 1 OG, idx1 6, idx2 7, idx3 1 + 1 OG.
- **Own goals in the gate window: 13/58 = 22 %** (hum 11/36 = 31 %, bot 2/22 = 9 %).
  - The overall credited own-goal share on the same kind of seats is about 30 % human-style (WK-109 A0 H) and about 18 % all-bot (WK-109
    A0 B).
  - **So own goals are not over-represented at the gate.** They are WK-164's general problem, as the backlog already routes them.

### 3.4 Ball and goats at the open
- **CENTER, WK-131 A1b, 72 kickoffs, ball state at the open:**
  - Ball speed at the open is under 400 px/s in **2/72** (168 and 356 px/s). The median is about 1400 px/s.
  - The ball is within 200 px of a mouth plane and within ±100 px of the mouth span in 12/72 (17 %), and inside the span in 4/72.
  - The spit fired in 5/72.
- **Spit on gate-window goals (WK-175):** **2/58** overall, and **0/12 on THE BOWL**.
- **Gate hits:** 31/58 gate-window goals (53 %) came from kickoffs where the ball had clonked a closed gate. Across all kickoffs it is
  38 % (WK-131 A1b, kickoffs with ≥ 1 hit).
- **Goats:** the CPU supporter is within 300 px of its own mouth at the open in only 33 % of kickoffs (median 617 px, WK-131 QA-131-2).
  The open usually finds the defence still upfield.

### 3.5 Free vs contested (WK-109 A0, the only data with a touch log; 19 gate-window goals)

| | Count | Detail |
|---|---|---|
| **C, contested** (≥ 1 touch after the open) | **13/19** | The first post-open touch came 0.01-0.31 s after the open (median 0.07 s). 6 of the 13 are own goals in the scramble |
| **F, free** (no touch after the open) | **6/19** | **All six are hard shots (1505-2400 px/s) struck 0.11-0.54 s before the open** that arrived 0.57-1.0 s later, i.e. carried shots or buzzer-beaters. None is a resting ball |
| **F as a share of all goals** | **6/266 = 2.3 %** | CENTER H 3/130 = 2.3 %, CENTER B 2/65 = 3.1 %, BOX B 1/71 = 1.4 % |

---

## 4. Diagnosis

### 4.1 There is no gate-drop spike on any measured court
- **E sits at 0.92-1.13 on BOWL, BOX and HAUL.** The first second after the bars lift is exactly as dangerous as the next three.
- **CENTER's 1.55 is the highest, but it is not significant.**
  - 13 observed against 8.4 expected at h_ref gives a Poisson p ≈ 0.08 one-sided.
  - Its own second bin is also 12 %, so the elevated part is a 2-s scramble tail, not the lift moment.
- **The "within 1 s" number is mostly each court's open-play scoring rate,** not something the gate adds.
  - Bots and HumanSim attack hard from the first touch, so roughly 1 point in 8-9 ends in any given early second.

### 4.2 The CD7 mechanism (ball sitting against the boom when it lifts) is rare
- 0 of the 12 BOWL gate-window goals had the ball within 40 px of the gate at the open (spit = false on all 12).
- At the open on CENTER the ball is almost always moving fast (2/72 under 400 px/s).
- **So "slow a ball pinned against a closed gate" (CD5-03 candidate 1) can't move the metric.** Its ceiling is the spit-eligible
  gate-window goals: 2/453 = 0.4 points.

### 4.3 What the CD7 match was
- With THE BOWL's G1 at 10.5 %, 4 or more gate goals in an 11-goal match has a binomial P ≈ 0.023.
- CD7 picked that match out of several CD Rocketball matches after seeing it, so this is weak evidence. It fits a hot match on a court
  that is ordinary at the gate.
- "3 own goals incl. the match winner" fits the general human-style own-goal share of about 30 % (WK-164).

### 4.4 What a gate-window goal actually is
- About **two thirds are contested scrambles.** Goats touch the ball 0.01-0.31 s after the whistle, often right in front of a mouth
  whose defenders are upfield (supporter home 33 %).
- That is play, and the WK-131 warning (0.6 s ring blink + whine) is what tells defenders to get back.
- **About one third are carried shots struck in the last half-second of the lock.** By WK-131 §4.3 these are legitimate buzzer-beaters.
  They are 2.3 % of all goals.

### 4.5 Court geometry
- **THE BOX is the outlier, and its problem is not the gate.**
  - The ball spawns 710 px from each mouth (CENTER 1110), and the court is 2000 × 1200.
  - Its open-play hazard is 15 % per second, so its rally median is already **7.6 s, under the 8-20 s band** with the gates working as
    designed.
  - WK-109 saw the same court swing from 2.8 % to 19.4 % G1 between arms of one build. That is a court with a high, noisy base rate.
- **THE BOWL:** the stepped trampoline floor (y 1245 → 1305 → 1350 toward the middle) does funnel the ball, but it doesn't show at the
  open (E 0.92, 0 spits).
- **MINEFIELD** spawns the ball 30 px above the mouth's top edge (y 620 vs 650-950), and its hazards push the ball. That makes it the
  likeliest unmeasured court to differ. HAMMER YARD, THE CRUSHER and THE SCRAPHEAP share CENTER's kickoff geometry plus hazards.
  **Prediction for all four: G1 9-15 %, E 0.8-1.4.** This is pre-registered, so the fresh batch can refute it.

### 4.6 The backlog bar can't be met by any kickoff fix (WK-189 lesson)
- The Accept line says "< 10 % of goals within 1 s of the gate open on every court".
- **Best-case ON value:** a perfect kickoff fix removes only the excess, so G1 falls to about h_ref. That is **BOX 15.2 %**, BOWL 11.5 %,
  HAUL 10.0 % and CENTER 8.0 %.
- **So the bar fails on THE BOX by construction, and BOWL/HAUL would pass or fail on noise.** The only way to push G1 under h_ref is to
  suppress open play after the whistle, which breaks P2 and the rally guardrail.
- **Ruling:** the < 10 % G1 bar is retired. It is replaced by E (gate excess) and F (free goals) in sections 5 and 6. G1 is still
  reported next to h_ref.

---

## 5. 201a, the fresh batch (pre-registered; this is the step still owed)

### 5.1 Setup
- **Build:** HEAD `weekend/polish` in one scratch copy, hash-verified as in WK-175.
  - WK-175 WR gate OFF in sports (HEAD default), pressure nets ON, kickoff rule 1, T 3.5.
  - Custom user dir, `--gb-port=0`, `--fixed-fps 120`.
- **Harness:** WK-175's `P3Boot` / `P3Rec` (`tools/out/wk/wk175_ab/harness/`), with two recorder additions copied from earlier
  recorders:
  - (a) WK-109's per-touch log `d_touches` (`[stage, bc, idx, |v_in|, |v_out|]`);
  - (b) WK-131's `snaps.open` (ball pos/vel and each goat's pos, `d_ball`, `d_own_mouth` at the open).
- **Courts:** all 8 soccer courts: `levels/sports_court.json` (CENTER) + `levels/sports/{the_bowl, the_box, long_haul, hammer_yard,
  minefield, the_crusher, the_scrapheap}.json`. Dropshot courts have no gates, so they are excluded.
- **Seats:**
  - **Primary `bot`:** `levels=3,3,3,3`, 2v2.
  - **Secondary `hum`:** 3 HumanSim3 + CPU L2, the couch replica. CENTER, BOWL and BOX only. This is the human-style read the backlog
    asked for.
- **Size:**
  - `bot`: 240 s per job (`tune_sports_goal_target=999`), **seeds 21-25 per court**. WK-175 bot gave about 15 goals per 240 s, so about 75
    goals per court, which meets the ≥ 60 floor. If a court is under 60 after 5 seeds, add seed 26.
  - `hum`: seeds 21-24 on the 3 courts (about 85 goals per court).
  - **Repeat block (noise floor, lesson WK-161):** bot seeds 31-33 on CENTER and BOX.
  - Total about 61 jobs × 240 s of game time.
- **Machine:**
  - ONE headless batch, 2 lanes, ≤ 2 Godot processes.
  - Other agents run rendered games on 9101 / 9102. **Never kill a Godot process this batch didn't start.**
  - Check STATUS for an in-flight exclusive measurement first.

### 5.2 Logged per goal and per kickoff
- **Per goal:** `ball_t`, `gates_open_t`, `own_goal`, scorer idx, name, human/CPU and level, team, `ks` (gate hits and speeds, spit,
  `first_touch_t`), the stage's touches in [open, ball_t] and the last touch before the open (bc, speed).
- **Per kickoff:** the `snaps.open` row; ball speed at the open; whether the ball is within 200 px of a mouth plane.
- **Restart and health:** restart time, ball-parked episodes, goals before the open (must be 0), CPU motion health.

### 5.3 Derived and reported per court
- G1 (with Wilson CI), h_ref, E (with a one-sided Poisson p against h_ref), F and C (count and share of all goals).
- Own-goal share inside the gate window against overall.
- Scorers split human / CPU.
- Ball distance to the mouth and ball speed at the open.
- Rally median, goals/min, and restart.
- The same table on the repeat block, to show the noise floor.

### 5.4 Analysis script
- QA writes it by adapting `tools/out/wk/wk131_ab/wk131_stats.py` (or commits it as `tools/wk201_stats.py`).
- It must drop the duplicated final `goal` record of time-boxed runs. Dedupe on `count`.

### 5.5 201a decision rule (fixed now, before the run)
1. **Close WK-201 with no rule change** if on **every** court:
   - E ≤ 1.5, **or** its one-sided Poisson p against h_ref is ≥ 0.05;
   - **and** F ≤ 3 % of the court's goals.
   - In that case, write the DECISIONS entry (section 8), keep the WK-93 look at 3 BOWL kickoffs as the felt check, and file the BOX
     rally median (if it is still under 8 s) as its own court-pacing item. That item is not a gate item.
2. **Otherwise, run 201b on the failing courts only.**
   - Fail on E → arm B1.
   - Fail on F → arm B2.
   - Fail on both → both.
3. A court that fails only on `hum` seats and passes on `bot` still counts as failing, because the couch is the truth. Report which.

---

## 6. 201b, the fix A/B (runs only if 5.5 rule 2 triggers)

### 6.1 Arms

| Arm | What | Prediction (pre-registered) |
|---|---|---|
| **B0** | HEAD control on the failing courts | reproduces its 201a E / F within noise |
| **B0r** | B0 on fresh seeds | the noise floor. Every "identical" or small-delta claim is read against B0 vs B0r |
| **B1 per-court gate offset** | court JSON `kickoff.gate_open_s` (absent = `Tuning.sports_gate_open_s`); the failing court only, **+0.5 s (4.0 s)** | **E falls to ≤ 1.2 only if the excess is a live scramble at the open** (the WK-131 3.0 → 3.5 effect). **G1 falls by ≤ 3 points on courts where E ≈ 1**, because the post-open hazard is flat. Rally median +0.3-0.6 s. If G1 drops but h_ref drops with it, the effect is noise and B1 does not ship |
| **B2 WHISTLE, THEN FIRST TOUCH** | At T the padlock pops open, the double whistle plays and the bars **unlock and rattle**. They **lift at the first goat touch of the ball at or after T**, or at T + `sports_gate_touch_fallback_s` (0.75 s), whichever comes first. A carried shot already in flight still clonks | F → ≤ 0.5 % of goals (only fallback lifts can carry). C rises by roughly the old F (the carried shot becomes a rebound to fight over). Rally median +0.2-0.5 s. Lift delay after T: median ≤ 0.10 s (WK-109 post-open first touch median 0.07 s, max 0.31 s) |

**B2 tuning rationale:**
- In 13/13 contested gate-window stages the first post-open touch came within 0.31 s of T, so the lift is visually "at the whistle".
- The 0.75 s fallback is 2.4 × that maximum, so a stage never waits on the gate.
- The bars still lift on a visible cause: a goat hitting the ball.

**Rejected without a run (with the ceiling that rules them out):**
- **Slow a ball pinned against a closed gate (CD5-03 #1):** ceiling 0.4 points of G1 (section 4.2). It can't reach any bar.
- **Longer boom-lift animation (CD5-03 #2):**
  - Visual only, it changes nothing: collision already drops at T and the 0.2 s retract ends at T.
  - If collision followed the longer animation, it would be B1.
- **Short neutral zone ("goals need a touch in the attacking half after the open"):** it is a disallow rule (a goal goes in, then is
  taken back). WK-131 §1 rejected that class on P5 readability. B2 gets the same intent physically.
- **Court-specific ball spawn:** WK-131 §2.3 showed a higher drop spawn still dips into the mouth, and a spawn change moves the kickoff
  race (fairness, rotation) for a defect that 201a hasn't shown. It reopens only if MINEFIELD (the one off-height spawn) is the sole
  failing court.

### 6.2 Bars, with the OFF value and the best-case ON value computed before the run

| Bar | OFF (archival; replaced by 201a's B0) | Best-case ON | **Pass** |
|---|---|---|---|
| **P1 gate excess E** (failing court) | CENTER 1.55 · BOWL 0.92 · BOX 1.13 · HAUL 0.95 | 1.0. A kickoff fix can remove only the excess; below 1 would need the defence to be *better* placed at the open than later | **E ≤ 1.2 and one-sided Poisson p ≥ 0.05 against h_ref** |
| **P2 free gate goals F** (failing court, share of all goals) | 2.3 % pooled (CENTER H 2.3, CENTER B 3.1, BOX B 1.4) | B2: about 0.3 % (fallback lifts only). B1: about unchanged | **B2: F ≤ 1 %**. B1 is not gated on F |
| G1, reported only | 9.6-17.1 % | ≈ h_ref (BOX 15.2, BOWL 11.5, HAUL 10.0, CENTER 8.0) | not gated (section 4.6) |

### 6.3 Guardrails (each arm against B0 on the same court)

| Guardrail | Bar |
|---|---|
| Rally median | inside 8-20 s and within −1 / +3 s of B0. **If B0 is already under 8 s (BOX 7.6 archival): no worse than B0 − 0.5 s** |
| Goals/min | −10 % / +15 % of B0 |
| Goal → GO restart | ≤ 2.8 s (expected 2.667) |
| Goals before the open / ball in a gated mouth | 0 / 0 |
| Gate hits per kickoff | ≥ 0.5 |
| Ball parked > 0.5 s in the gated window | 0 |
| Credited own-goal share | ≤ B0 + 5 points |
| B2 only: lift delay after T | median ≤ 0.15 s, fallback lifts ≤ 25 % of kickoffs |
| Human boost share / touches per stage (`hum`) | ±5 points / ≥ 0.9 × B0 |
| CPU motion health | stuck/min, underside/min ≤ 1.1 × B0 |
| Dropshot / Brawl | untouched (the code path is soccer-only); Dropshot 5-point smoke |

### 6.4 Decision rule
1. **Ship B1** on a court if it passes P1 there and every guardrail, and B0 vs B0r shows the E change is larger than the repeat gap.
2. **Ship B2** (global, so all courts share one rule, because consistency is the readability) only if **at least one court failed
   5.5 on F**, B2 passes P2 there, and every guardrail passes on every court run.
3. If both arms pass on a court that failed only on E, ship B1, the smaller change.
4. **If no arm passes, ship nothing,** report it, and escalate with a new spec. Rules are not stacked.

### 6.5 B2 edge cases

| Case | Ruling |
|---|---|
| A touch at T + ε by a defender clearing the ball | Lifts the gates. The clear is play |
| A carried shot reaches a still-closed (unlocked) gate after T | It clonks (bounce 0.6). Next touch lifts. The "NOT YET!" pop doesn't fire after T; the rattle carries it |
| Goats are always ball-transparent to gates | Unchanged (P2) |
| Hazard punts (SCRAPHEAP / HAMMER YARD) after T | A hazard is not a goat touch, so it doesn't lift; the fallback covers it |
| The ball is inside the mouth plane at the lift | Unchanged WK-131 backup (latch at the open; QA counts it, expected 0) |
| Bots | `gates_open_in()` returns the fallback time until the lift. The supporter window keys off it as today |
| 1v1, match point, golden goal | Same rule, no exceptions |

### 6.6 Knobs (`Tuning.gd`, appended WK-201 block; build only if 201b runs)

| Knob | Value | Rationale |
|---|---|---|
| `sports_gate_open_mode` | 0 | 0 = timed (HEAD, byte-identical), 1 = B2 whistle-then-first-touch |
| `sports_gate_touch_fallback_s` | 0.75 | 2.4 × the max observed post-open first-touch delay (0.31 s); a stage never waits on the gate |
| court JSON `kickoff.gate_open_s` | absent | B1 per-court override; level data, not code |

---

## 7. Success criteria QA can verify (Accept for WK-201)
1. The **201a table** of section 5.3 exists for **all 8 soccer courts** with **≥ 60 goals each** (`bot`), plus the `hum` block on CENTER,
   BOWL and BOX and the repeat block. It reports E, F, G1 with h_ref, the gate-window own-goal share, and the scorer split.
2. Either **5.5 rule 1 holds** (WK-201 closes, no rule change), or 201b ships an arm that passes 6.2 and 6.3.
3. **WK-93 recording of 3 THE BOWL kickoffs, looked at.** It must show:
   - the ring drain and warning;
   - the lift frame;
   - where the ball is and who is home at the lift;
   - (B2 only) the bars lifting on the touch frame.
4. Goals before the open = 0 on every court. Restart ≤ 2.8 s.
5. DECISIONS entry written.

---

## 8. DECISIONS draft (fill in from 201a)

> **2026-11-xx** WK-201 KICKOFF GATE-DROP GOALS PER COURT (spec `docs/specs/wk201_kickoff_goals_2026-11-20.md`).
> - Measured (HEAD, T 3.5, 8 courts, bot L3 ×4 + HumanSim couch on CENTER/BOWL/BOX): G1 x-x %, gate excess E x-x, free gate goals F x %.
> - Archival read (WK-175 / WK-109 / WK-131): G1 9.6-17.1 % with E 0.92-1.55 (none significant); free goals 2.3 %, all carried shots
>   struck before the open; 0/12 BOWL gate goals had the ball resting on the gate. CD7's 4/11 on THE BOWL read as a hot match
>   (P ≈ 0.02 under the court's rate, picked after the fact).
> - Bar change: the backlog's "< 10 % of goals within 1 s of the open" is retired. Its best case is each court's own open-play rate
>   (BOX 15.2 %), so it was unreachable by construction. Replaced with gate excess E ≤ 1.2-1.5 and free goals F.
> - Outcome: [no rule change | B1 per-court offset on X | B2 whistle-then-first-touch].
> - Own goals at the gate (22 % of gate goals, at or under the overall rate) → WK-164. THE BOX rally median (< 8 s) → its own pacing item if
>   201a confirms. WK-175e must guard G1/E (the WR arm read 17.5 % vs OFF 9.2 %, p ≈ 0.035, one seed).


---

## §7 201a fresh results (qa-playtester, 2026-11-20)

This section is the 201a batch that section 5 pre-registered (it is separate from section 7 "Success criteria" above).

### 7.1 What ran
- **Build measured:** HEAD `10767778224449940a23f09793107a8462c3697b` (1076777, `weekend/polish`).
  - Scratch copy built from `git archive HEAD`, not from the working tree, so other lanes' uncommitted edits (SportsMode.gd,
    SportsVictory.*, TrialsHUD.gd, Tuning.gd, course JSONs) did not leak in. All 467 tracked files under src/, scenes/, levels/
    and project.godot hash-verified against HEAD (0 mismatches).
  - MCP autoload stripped, custom user dir, `--gb-port=0`, `--fixed-fps 120`, every `GB_WK*` env arm unset.
  - Effective settings logged per run: kickoff rule 1, T 3.5 s, pressure nets ON, WK-175 gate modes `["brawl"]` (so the WR wall
    gate is OFF in sports), goal cap 999.
- **Harness:** WK-175 `P3Boot` (as `WK201Boot`) plus a new recorder `WK201Rec`.
  - It is P3Rec's seat swap, score-skip and dump, with WK-109's per-touch log (`[stage, bc, idx, |v_in|, |v_out|, team, power, ball pos]`)
    and WK-131's `snaps.open` (ball pos/vel and each goat's pos, `d_ball`, `d_own_mouth` at the open).
  - Each goal is captured at `EventBus.goal_scored`, after `last_goal` is set, together with that stage's touches and the open snap.
  - Kept, not committed: `tools/out/wk/wk201a/` (`harness/`, `raw/` (59 runs), `summary.json`, `summary.txt`).
- **Jobs:** 59 headless runs × 240 s of combat. Max 2 Godot processes, about 110 s wall per run. 0 SCRIPT ERRORs in 59 logs.
  - `bot` (L3 × 4, 2v2): seeds 21-25 on all 8 soccer courts. LONG HAUL had 56 goals after 5 seeds, so it got seed 26 as 5.1 says.
  - `hum` (3 HumanSim3 + CPU L2): seeds 21-24 on CENTER, BOWL and BOX.
  - Repeat block `rep` (bot): seeds 31-33 on CENTER and BOX.
- **Script:** `tools/out/wk/wk201a/harness/wk201_stats.py` (adapted from `wk131_stats.py`).
  - Goals are deduped on `last_goal.count`.
  - Bins and h_ref follow section 2, with goals-only "alive" denominators as in section 3.1.
  - E's p is a one-sided Poisson test against h_ref × alive(open).
  - F is a G1 goal with no accepted touch in [open − ½ tick, ball_t]. A touch logged in the same 120 Hz tick as the lift counts as
    "at the open". This moved 1 goal (bot BOX) from F to C.

### 7.2 The 201a table (5.3)

| Court | Seats | Runs | Goals | G1 (95 % Wilson) | h_ref | **E** (p) | **F** (share of all goals) | C | OG share: gate window / all goals | Rally median | Goals/min | **5.5** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| CENTER PITCH | bot | 5 | 77 | 3 = 3.9 % [1.3, 10.8] | 11.6 % | 0.34 (0.99) | 2 = **2.6 %** | 1 | 0/3 / 15.6 % | 10.3 s | 3.85 | pass |
| CENTER PITCH | hum | 4 | 73 | 7 = 9.6 % [4.7, 18.5] | 9.8 % | 0.98 (0.57) | 7 = **9.6 %** | 0 | 1/7 / 27.4 % | 10.6 s | 4.56 | **FAIL F** |
| THE BOWL | bot | 5 | 76 | 3 = 3.9 % [1.4, 11.0] | 7.4 % | 0.54 (0.92) | 1 = **1.3 %** | 2 | 1/3 / 17.1 % | 11.8 s | 3.80 | pass |
| THE BOWL | hum | 4 | 91 | 13 = 14.3 % [8.5, 22.9] | 14.3 % | 1.00 (0.54) | 3 = **3.3 %** | 10 | 6/13 (46 %) / 24.2 % | 8.4 s | 5.69 | **FAIL F** |
| THE BOX | bot | 5 | 110 | 17 = 15.5 % [9.9, 23.4] | 12.0 % | 1.28 (0.18) | 5 = **4.5 %** | 12 | 2/17 / 20.0 % | 8.5 s | 5.50 | **FAIL F** |
| THE BOX | hum | 4 | 122 | 20 = 16.4 % [10.9, 24.0] | 26.2 % | 0.63 (0.99) | 5 = **4.1 %** | 15 | 6/20 / 24.6 % | **6.2 s** | 7.62 | **FAIL F** |
| LONG HAUL | bot | 6 | 66 | 5 = 7.6 % [3.3, 16.5] | 4.5 % | **1.68 (0.18)** | 1 = **1.5 %** | 4 | 1/5 / 21.2 % | 14.6 s | 2.75 | pass (E > 1.5 but p ≥ 0.05) |
| HAMMER YARD | bot | 5 | 67 | 3 = 4.5 % [1.5, 12.4] | 8.1 % | 0.55 (0.91) | 3 = **4.5 %** | 0 | 1/3 / 20.9 % | 12.5 s | 3.35 | **FAIL F** |
| MINEFIELD | bot | 5 | 74 | 6 = 8.1 % [3.8, 16.6] | 7.4 % | 1.09 (0.47) | 3 = **4.1 %** | 3 | 3/6 / 18.9 % | 10.0 s | 3.70 | **FAIL F** |
| THE CRUSHER | bot | 5 | 66 | 2 = 3.0 % [0.8, 10.4] | 9.1 % | 0.33 (0.98) | 1 = **1.5 %** | 1 | 0/2 / 12.1 % | 13.0 s | 3.30 | pass |
| THE SCRAPHEAP | bot | 5 | 78 | 3 = 3.8 % [1.3, 10.7] | 7.1 % | 0.54 (0.91) | 3 = **3.8 %** | 0 | 0/3 / 16.7 % | 13.3 s | 3.90 | **FAIL F** |
| *Repeat* CENTER | bot 31-33 | 3 | 44 | 2 = 4.5 % [1.3, 15.1] | 11.0 % | 0.41 (0.95) | 0 = 0.0 % | 2 | 1/2 / 22.7 % | 10.0 s | 3.67 | (noise floor) |
| *Repeat* BOX | bot 31-33 | 3 | 65 | 12 = 18.5 % [10.9, 29.6] | 15.1 % | 1.12 (0.39) | 9 = **13.8 %** | 3 | 2/12 / 18.5 % | 7.5 s | 5.42 | (noise floor) |
| **Pooled bot, 8 courts** | | 41 | 614 | 42 = 6.8 % | 8.6 % | 0.80 (0.94) | 19 = 3.1 % | 23 | 8/42 = 19 % / 17.9 % | | | |
| **Pooled hum, 3 courts** | | 12 | 286 | 40 = 14.0 % | 17.5 % | 0.80 (0.94) | 15 = 5.2 % | 25 | 13/40 = 33 % / 25.2 % | | | |

The 1-s bins behind E (goals / rallies alive at the bin start), `bot` unless marked:

| Court | [open, +1) | [+1, +2) | [+2, +3) | [+3, +4) |
|---|---|---|---|---|
| CENTER | 3/77 | 7/74 | 9/67 | 7/58 |
| BOWL | 3/76 | 6/73 | 3/67 | 6/64 |
| BOX | 17/110 | 9/93 | 12/84 | 9/72 |
| HAUL | 5/66 | 3/61 | 0/58 | 5/58 |
| HAMMER | 3/67 | 2/64 | 3/62 | 10/59 |
| MINEFIELD | 6/74 | 7/68 | 2/61 | 5/59 |
| CRUSHER | 2/66 | 4/64 | 9/60 | 3/51 |
| SCRAPHEAP | 3/78 | 4/75 | 6/71 | 5/65 |
| CENTER hum | 7/73 | 10/66 | 4/56 | 3/52 |
| BOWL hum | 13/91 | 15/78 | 8/63 | 5/55 |
| BOX hum | 20/122 | 31/102 | 15/71 | 14/56 |

### 7.3 Detail per block (F split, scorers, ball at the open)
- **F split:**
  - *Carried* means the last touch came ≤ 0.6 s before the open (the WK-131 §4.3 buzzer-beater class).
  - *Loose* means the last touch came > 0.6 s before the open: the ball was rebounding untouched when the bars lifted.
  - "Gate hit" means the kickoff had ≥ 1 closed-gate clonk.

  | Block | F | Carried / loose | Gate hit | Lags (open − last touch, s) |
  |---|---|---|---|---|
  | bot CENTER | 2 | 1/1 | 0 | 0.56, 1.27 |
  | bot BOWL | 1 | 0/1 | 1 | 0.60 |
  | bot BOX | 5 | 4/1 | 3 | 0.03, 0.04, 0.09, 0.23, 0.71 |
  | bot HAUL | 1 | 1/0 | 0 | 0.34 |
  | bot HAMMER | 3 (1 own goal) | 2/1 | 1 | 0.01, 0.04, 0.78 |
  | bot MINEFIELD | 3 (1 own goal) | 1/2 | 2 | 0.48, 1.13, 2.66 |
  | bot CRUSHER | 1 | 1/0 | 1 | 0.39 |
  | bot SCRAPHEAP | 3 | 2/1 | 1 | 0.07, 0.27, 2.02 |
  | hum CENTER | 7 (1 own goal) | 5/2 | 6 | 0.14, 0.20, 0.32, 0.43, 0.43, 0.63, 1.58 |
  | hum BOWL | 3 | 2/1 | 2 | 0.09, 0.18, 0.62 |
  | hum BOX | 5 | 4/1 | 3 | 0.12, 0.19, 0.23, 0.29, 0.81 |
  | rep BOX | 9 (1 own goal) | 7/2 | 5 | 0.08 to 1.37 |
  | **All 1009 goals** | **43 = 4.3 %** | **30/13** | **25** | |

- **Scorers of gate-window goals:**
  - `hum`: CENTER 6 human / 1 CPU, BOWL 13 / 0, BOX 15 / 5.
  - All goals on `hum`: CENTER 60 / 13, BOWL 72 / 19, BOX 98 / 24.
  - `bot` is all-CPU, plus team goals (scorer −1): SCRAPHEAP 2 of its 3 G1, MINEFIELD 1 of its 6.
- **Ball at the open** (median speed px/s; open snaps under 400 px/s; ball within 200 px of a mouth plane, and of those, within ±100 px of the
  mouth span):

  | Block | Median speed | Under 400 px/s | Within 200 px | Of those, in span |
  |---|---|---|---|---|
  | CENTER | 1096 | 12/80 | 14/80 | 3 |
  | BOWL | 1066 | 13/79 | 9/79 | 7 |
  | BOX | 1390 | 6/113 | 22/113 | 13 |
  | HAUL | 949 | 8/72 | 9/72 | 5 |
  | HAMMER | 1054 | 16/70 | 10/70 | 4 |
  | MINEFIELD | 1334 | 2/77 | 9/77 | 6 |
  | CRUSHER | 1258 | 7/70 | 14/70 | 6 |
  | SCRAPHEAP | 1159 | 12/82 | 7/82 | 5 |
  | hum CENTER | 1687 | 2/75 | 14/75 | 4 |
  | hum BOWL | 1479 | 3/95 | 20/95 | 10 |
  | hum BOX | 1562 | 2/124 | 36/124 | 21 |

- **Health (5.2 / 7 item 4):**
  - Goals before the open: **0** on every court.
  - Ball inside a gated mouth (leak ticks): 0.
  - Ball parked > 0.5 s in the gated window: 0.
  - Goal → GO restart: **2.667 s** everywhere (max 2.671 MINEFIELD), ≤ 2.8 s.
  - Gate hits per kickoff: CENTER 0.37, BOWL 0.43, BOX 1.23, HAUL 0.39, HAMMER 0.39, MINEFIELD 0.42, CRUSHER 0.46, SCRAPHEAP 0.53.
    `hum` CENTER 0.61, BOWL 0.82, BOX 1.44.
  - The spit fired on these G1 goals: `bot` BOX 4/17, MINEFIELD 2/6, HAUL 1/5; `hum` BOX 1/20; repeat CENTER 1/2. Every other block: 0.
  - Touch-log completeness: 11 of about 1070 stages logged one touch fewer than `_stage_touches`. Each missing touch sat at ball clock
    0.000, before the recorder hooked the new ball. They are all pre-open, so they can't affect F.
- **CPU motion health** (per CPU-minute: stuck episodes / underside bounces):

  | Court | `bot` stuck | `bot` underside |
  |---|---|---|
  | CENTER | 7.8 | 6.0 |
  | BOWL | 8.5 | 8.3 |
  | **BOX** | **16.1** | **19.9** |
  | HAUL | 7.5 | 7.2 |
  | HAMMER | 7.1 | 1.8 |
  | MINEFIELD | 7.5 | 2.0 |
  | CRUSHER | 7.2 | 1.9 |
  | SCRAPHEAP | 7.7 | 1.8 |
  | CENTER hum (CPU L2) | 8.6 | 9.3 |
  | BOWL hum (CPU L2) | 10.0 | 9.6 |
  | **BOX hum (CPU L2)** | **15.9** | **22.6** |
  | rep CENTER | 8.0 | 6.7 |
  | rep BOX | 15.2 | 21.4 |

  Blocked-ascent time is at most 7.7 s per `bot` court block (about 80 CPU-minutes each).

### 7.4 5.5 decision (applied verbatim)
- **Rule 1 does not hold.** No court fails on E. Every block has E ≤ 1.5 or p ≥ 0.05; the only E above 1.5 is LONG HAUL `bot`, at 1.68 with
  p 0.18.
- **Six courts fail F ≤ 3 %:**
  - THE BOX: bot 4.5 % and hum 4.1 %.
  - HAMMER YARD: bot 4.5 %.
  - MINEFIELD: bot 4.1 %.
  - THE SCRAPHEAP: bot 3.8 %.
  - CENTER PITCH: hum 9.6 %. Its bot block passes at 2.6 %, but under rule 3 it still counts.
  - THE BOWL: hum 3.3 %. Its bot block passes at 1.3 %, but under rule 3 it still counts.
- **Rule 3 split:** CENTER PITCH and THE BOWL fail **only on `hum` seats**. THE BOX fails on both seat types. HAMMER YARD, MINEFIELD and
  THE SCRAPHEAP fail on `bot`; they have no `hum` block, per 5.1.
- LONG HAUL (F 1.5 %) and THE CRUSHER (F 1.5 %) pass.

> **RESULT: 201b runs on courts CENTER PITCH, THE BOWL, THE BOX, HAMMER YARD, MINEFIELD, THE SCRAPHEAP. Every failure is on F, so the
> arm is B2 (whistle, then first touch). No court failed on E, so B1 does not run.**

### 7.5 Readings for 201b (these do not change the verdict above)
1. **Still no gate-drop spike.**
   - Pooled E is 0.80 on `bot` (8 courts) and 0.80 on `hum`.
   - 12 of 13 blocks have E ≤ 1.28 (the 13th is LONG HAUL `bot`, 1.68, p 0.18).
   - Section 4.1 is confirmed on fresh data and on all 8 courts.
2. **F is above the archival 2.3 %.** Pooled it is 3.1 % `bot`, 5.2 % `hum`, 8.3 % repeat, and 4.3 % over all 1009 goals.
   - **30 of the 43 are carried shots.** Their last touch came ≤ 0.6 s before the lift, which is the WK-131 §4.3 buzzer-beater class.
   - **13 of the 43 are loose balls.** Their last touch came 0.6-2.7 s before the lift: the ball was bouncing untouched when the bars
     went up. **That is the CD7 "we didn't do anything" case.** Section 3.5 saw none of it (n = 19), so it is
     new evidence.
   - 25 of the 43 F kickoffs had ≥ 1 gate clonk.
3. **Per court, F sits at the noise floor.** Read the per-court list above with that in mind.
   - One goal is 1.3-1.5 points of F.
   - BOX `bot` is 4.5 % on seeds 21-25 but **13.8 %** on seeds 31-33.
   - CENTER is 2.6 % on seeds 21-25 vs 0.0 % on 31-33.
   - BOWL `hum` fails by one goal (3/91).
   - So 201b's B0 vs B0r pair, as pre-registered, is what makes any B2 delta readable.
   - The pooled F (4.3 %) is the robust number. It is above 3 % no matter how the courts are cut.
4. **The 4.5 prediction for the unmeasured courts is refuted on G1** (pre-registered: G1 9-15 %, E 0.8-1.4).
   - G1 came in lower than predicted: HAMMER 4.5 %, MINEFIELD 8.1 %, CRUSHER 3.0 %, SCRAPHEAP 3.8 %.
   - E: MINEFIELD 1.09 is in band. HAMMER 0.55, CRUSHER 0.33 and SCRAPHEAP 0.54 are below it.
   - MINEFIELD's off-height spawn does not stand out on E. 2 of its 3 F goals are loose (lags 1.13 s and 2.66 s), which fits the
     loose-ball mechanism in reading 2.
5. **Pooled `bot` G1 is 6.8 %**, against 9.2 % for the WK-175 OFF arm.
   - THE BOX is still the high-G1 court: bot 15.5 %, hum 16.4 %, rep 18.5 %.
   - Its h_ref is high too (12-26 %), so E stays ≤ 1.28. Section 4.5 still holds.
6. **Own goals at the gate:**
   - `bot`: 19 % of gate goals vs 17.9 % overall.
   - `hum`: 33 % vs 25.2 %.
   - The one elevated cell is THE BOWL `hum`, 6/13 = 46 % vs 24 % overall (n 13). That cell goes to WK-164 with the CD7 match as context.
7. **THE BOX rally median:** bot 8.5 s (inside the band), repeat 7.5 s, `hum` **6.2 s**. The court-pacing item from 5.5 rule 1 would be
   filed on the `hum` number. Rule 1 didn't trigger, so it is reported here for the producer.
8. **Motion-health flag (not a gate item):** THE BOX runs about 2× the stuck rate and 2-11× the underside-bounce rate of every other
   court, on both L3 and L2 CPUs. That is a locomotion pathology on the small court. It should be filed as its own bot item.
9. **Still owed for Accept (section 7):**
   - The WK-93 recording of 3 THE BOWL kickoffs. This batch was headless only.
   - The DECISIONS entry. Section 8's outcome line is waiting on 201b.

---

## §8 201b results (gameplay-programmer, 2026-11-21)

This section is the 201b A/B that section 6 pre-registered. It is separate from section 8 "DECISIONS draft" above.

### 8.1 What ran
- **Code (B2 behind a switch, default OFF):** `Tuning.sports_gate_open_mode` (0 timed = WK-131, 1 = B2) and
  `Tuning.sports_gate_touch_fallback_s` 0.75. QA override: env `GB_WK201=1` / `0`. Files: `src/core/Tuning.gd` (WK-201 hunks only),
  `src/entities/KickoffGate.gd`, `src/modes/SportsMode.gd`.
  - At T (3.5 s ball clock) the gate **unlocks**. The lead gate plays the double whistle, the padlock badge flips to the open glyph and
    pops 1.0 → 1.3, the ring is gone (fully drained), and the bars stay up 10 wpx and keep the warning tremble while the badge shakes.
    The collider stays. These are the WK-131 / WK-155 cues reused; no new HUD.
  - The bars **lift** on the first accepted goat touch at or after T (`SportsMode._kickoff_touch` → `KickoffGate.lift_now("touch")`, on
    the touch's own physics tick), or at T + 0.75 s (`"fallback"`). The lift runs the rule-2 event retract (0.08 s), then the badge
    burst, the WK-155 OPEN! call and the socket thunk.
  - After T a clonk still flexes and flashes the bar, but there is no "NOT YET!" pop (6.5). Hazards are not touches.
  - `gates_open_in()` reports T + fallback until the lift (6.5 "Bots").
  - `kickoff_stats()` gains `unlock_t` and `lift` (touch | fallback), in B2 only. The timed rule's dict is unchanged.
- **Build measured:** commit object `ef5c1b1` = HEAD 69768de + only the three files above (built with a temporary index, on no branch).
  - The scratch copy came from `git archive ef5c1b1`, not the working tree. 467 tracked files were hash-verified, with 0 mismatches.
  - MCP autoload stripped, custom user dir, `--gb-port=0`, `--fixed-fps 120`, every other `GB_WK*` unset.
- **Harness:** the 201a `WK201Boot` / `WK201Rec` / `HumanSim3`. The recorder also logs the two new knobs; every run's meta confirms
  `sports_gate_open_mode` 0 (B0, B0r) or 1 (B2).
  - Script: `wk201b_stats.py`. Metrics are 201a's: open = `gates_open_t`, which under B2 is the **lift**.
  - Lift delay = open − unlock_t. B0's "cf" column = first touch at or after T, capped at 0.75 s: the B2 lift a B0 kickoff would have
    had.
- **Jobs:** 126 headless runs × 240 s, 2 lanes, 0 SCRIPT ERRORs, all complete.
  - B0 and B2 are seed-matched: `bot` (L3 × 4) seeds 41-45 on the 6 failing courts; `hum` (3 HumanSim3 + CPU L2) seeds 41-44 on
    CENTER, BOWL and BOX.
  - B0r (noise floor): `bot` seeds 51-55, `hum` seeds 51-54.
  - Seeds are fresh (201a used 21-26 and 31-33).
- Kept, not committed: `tools/out/wk/wk201b/` (`harness/`, `summary.json`, `summary.txt`; raw runs in `raw/`).
- **Prediction written before the A/B** (from the 201a ceiling; see 8.3 item 1): "B2 fails the lift-delay guardrail on every court,
  median about 0.5-0.75 s, fallback about 35-60 %".

### 8.2 Pre-registered vs measured

| Item (6.1 / 6.2 / 6.3) | Pre-registered | Measured (B2; B0 / B0r for reference) | |
|---|---|---|---|
| **P2 free gate goals F**, failing court | B2 F ≤ 1 % (predicted about 0.3 %, fallback lifts only) | ≤ 1 % on **THE BOX only** (bot 0.9 %, hum 0.9 %). CENTER bot 1.3, BOWL bot 2.7, HAMMER 3.6, MINEFIELD 1.2, SCRAPHEAP 1.2, CENTER hum 2.5, BOWL hum 2.1. **All 14 B2 F goals were fallback lifts** | **FAIL** on 7 of 9 blocks |
| F pooled | (2.3 % archival) | B0 30/792 = 3.8 %, B0r 31/793 = 3.9 %, **B2 14/803 = 1.7 %** | halved |
| Which F goals B2 removes | carried shots | carried F: B0 21, B0r 23, **B2 0**. Loose F (last touch > 0.6 s before the lift): B0 9, B0r 8, **B2 14** | as designed for carried; loose not reduced |
| C (contested) | rises by about the old F | B0 6.9 %, B0r 6.9 %, B2 10.2 % of goals | as predicted |
| **Lift delay after T** | median ≤ 0.10 s predicted; guardrail **≤ 0.15 s** | per block 0.17-0.75 s. Pooled: median **0.60 s** over 834 kickoffs; touch lifts only, median 0.24 s (p90 0.63) | **FAIL** 9 of 9 blocks |
| **Fallback lifts** | guardrail **≤ 25 %** of kickoffs | pooled 358/834 = **42.9 %** (bot 52.0 %, hum 26.6 %). Per block: bot 46-59 %, hum CENTER 41.5, BOWL 34.0, BOX 10.2 | **FAIL** 8 of 9 blocks |
| Rally median | +0.2-0.5 s; inside 8-20 s and −1/+3 of B0 (B0 < 8: ≥ B0 − 0.5) | fails HAMMER (12.99 → 10.32) and SCRAPHEAP (12.83 → 10.33). B0r also fails SCRAPHEAP (10.54), BOX bot (7.50) and BOWL hum (7.79) | noise-level |
| Goals/min | −10 / +15 % of B0 | fails BOWL bot −11.8 %, HAMMER +20 %, SCRAPHEAP +36 %, CENTER hum −22 %. B0r vs B0 BOWL bot is also −11.8 %. Pooled 4.71 / 4.72 / **4.78** | noise-level |
| Restart | ≤ 2.8 s | 2.667 s everywhere (max 2.671 MINEFIELD) | pass |
| Goals before the open / ball in a gated mouth / parked > 0.5 s | 0 / 0 / 0 | 0 / 0 / 0 on every block | pass |
| Gate hits per kickoff | ≥ 0.5 | B2 fails CENTER bot (0.47). B0 itself is under 0.5 on BOWL (0.34), MINEFIELD (0.38) and SCRAPHEAP (0.42), and B0r on 4 of 6 bot courts | bar sits at HEAD's own level |
| Own-goal share | ≤ B0 + 5 pts | fails HAMMER (17.4 → 22.9) and BOX hum (25.8 → 36.2). B0r vs B0 is also +10.9 BOX bot, +9.3 SCRAPHEAP, +7.0 BOX hum. Pooled 23.5 / 22.3 / **22.4 %** | noise-level |
| Human boost share / touches per stage (`hum`) | ±5 pts / ≥ 0.9 × B0 | boost −0.9 to −2.0 pts; touches 0.94-1.21 × B0 | pass |
| CPU motion health | ≤ 1.1 × B0 | fails CENTER hum stuck 1.26× and SCRAPHEAP underside 1.11×. B0r vs B0 is 1.17× stuck on BOX hum and 1.28× underside on SCRAPHEAP | noise-level |
| Dropshot / Brawl untouched | code path soccer-only; 5-point Dropshot smoke | Dropshot Beach with `GB_WK201=1`: 0 gate nodes, rule 0, no B2 keys in kickoff_stats, played to 5-3 MATCH_END, 0 script errors. A B2 soccer match to 5 also ended cleanly (match point / MATCH_END) | pass |
| (info) P1 gate excess E | not gated for B2 | B2 0.57-1.31, all p ≥ 0.27; B0 0.54-1.24; B0r 0.37-1.27 | |

The per-block table (from `summary.txt`; F, own share in % of goals):

| Court | Seats | Goals B0 / B0r / B2 | F B0 / B0r / **B2** | Lift med (s) | Fallback | cf B0: med / "fallback" | Rally B0 → B2 | Goals/min B0 → B2 | Own % B0 → B2 |
|---|---|---|---|---|---|---|---|---|---|
| CENTER PITCH | bot | 73 / 82 / 78 | 1.4 / 3.7 / **1.3** | 0.75 | 56.1 % | 0.75 / 64.1 % | 10.6 → 12.1 | 3.65 → 3.90 | 34.2 → 24.4 |
| THE BOWL | bot | 85 / 75 / 75 | 3.5 / 2.7 / **2.7** | 0.75 | 59.0 % | 0.75 / 57.0 % | 10.0 → 11.0 | 4.25 → 3.75 | 21.2 → 17.3 |
| THE BOX | bot | 101 / 114 / 110 | 0.0 / 1.8 / **0.9** | 0.68 | 46.0 % | 0.55 / 38.5 % | 8.4 → 8.9 | 5.05 → 5.50 | 11.9 → 15.5 |
| HAMMER YARD | bot | 69 / 63 / 83 | 2.9 / 4.8 / **3.6** | 0.75 | 55.7 % | 0.75 / 61.6 % | 13.0 → 10.3 | 3.45 → 4.15 | 17.4 → 22.9 |
| MINEFIELD | bot | 85 / 83 / 85 | 3.5 / 4.8 / **1.2** | 0.68 | 48.3 % | 0.75 / 51.7 % | 9.5 → 10.9 | 4.25 → 4.25 | 20.0 → 24.7 |
| THE SCRAPHEAP | bot | 61 / 70 / 83 | 3.3 / 5.7 / **1.2** | 0.74 | 49.4 % | 0.75 / 61.5 % | 12.8 → 10.3 | 3.05 → 4.15 | 16.4 → 10.8 |
| CENTER PITCH | hum | 101 / 94 / 79 | 5.9 / 4.3 / **2.5** | 0.53 | 41.5 % | 0.58 / 40.4 % | 7.9 → 9.6 | 6.31 → 4.94 | 34.7 → 19.0 |
| THE BOWL | hum | 89 / 96 / 94 | 2.2 / 2.1 / **2.1** | 0.39 | 34.0 % | 0.46 / 37.0 % | 8.7 → 8.5 | 5.56 → 5.88 | 27.0 → 26.6 |
| THE BOX | hum | 128 / 116 / 116 | 8.6 / 6.0 / **0.9** | 0.17 | 10.2 % | 0.28 / 19.4 % | 6.5 → 7.5 | 8.00 → 7.25 | 25.8 → 36.2 |

### 8.3 Readings
1. **The lift-delay guardrail could not pass by construction (lesson WK-189).**
   - The 0.10 s prediction and the 0.15 s bar came from section 3.5: 13 *contested gate-window* stages, a sample selected for goats
     being on the ball at the open.
   - Over all kickoffs the first touch after T is much later. 201a HEAD (1045 kickoffs): median 0.70 s, and 48 % have no touch within
     0.75 s. B0 here: cf median 0.28-0.75 s, with 19-64 % reaching the fallback.
   - B2's measured lift distribution matches B0's counterfactual block by block (table above). Neither the bars nor the bots moved it.
   - This was computable from the 201a data before the run, and the prediction in 8.1 held.
2. **B2 does what it says to carried shots, and the fallback brings back the case the item is about.**
   - Every carried F goal (the buzzer-beater class) is gone: B0 21, B0r 23, B2 0. They became clonks and then contested balls
     (C 6.9 → 10.2 %).
   - **All 14 B2 F goals are fallback lifts on an untouched, loose ball:** the bars rise at T + 0.75 s and a rebounding ball rolls in.
     That is CD7's "we didn't do anything".
   - Kickoffs lifted by a touch produced 0 F goals.
   - So P2 passes only where fallbacks are rare (THE BOX: small court, hum 10 % fallback). On courts where about half the kickoffs reach
     the fallback, about 1-4 % of goals stay free.
3. **The other guardrail fails are inside the noise floor.**
   - At 60-130 goals per block, B0 vs B0r alone fails 1-3 guardrails per block: goals/min, own-goal share, rally median, motion health,
     gate hits.
   - The B2 fails on those rows are the same size as the B0/B0r gaps. Pooled, B2 matches control on goals/min (4.78 vs 4.71 / 4.72),
     own goals (22.4 vs 23.5 / 22.3 %) and human boost share.
   - These are **not** evidence that B2 harms play. They also don't pass the bars as written.
   - The lift-delay and fallback fails are not noise: 0.17-0.75 s against 0.15 s, and 34-59 % against 25 %.
4. **The gate-hits ≥ 0.5 guardrail sits at HEAD's own level.** HEAD is 0.34-0.59 on the bot courts (201a 0.37-0.53), so B0 and B0r fail
   it on several courts. A future spec should set it relative to B0.
5. **Not tested here: real human couch play.** HumanSim3 is the couch replica. Real players may touch the ball sooner after the whistle;
   the `hum` blocks already touch sooner than `bot` (fallback 27 % vs 52 %).

### 8.4 Verdict (6.4, applied verbatim)
- **Rule 2 (ship B2):**
  - At least one court failed 5.5 on F (all six did).
  - **B2 passes P2 only on THE BOX** and fails it on the other five courts.
  - **It fails the lift-delay guardrail on 9 of 9 blocks and the fallback guardrail on 8 of 9.** "Every guardrail passes on every court
    run" does not hold.
  - **B2 does not ship.**
- **Rule 4:** no arm passed, so **ship nothing.**
  - `Tuning.sports_gate_open_mode` stays **0**: the timed WK-131 gates, byte-identical behaviour.
  - The B2 code stays behind the switch (`GB_WK201=1`, commit 5a64eef; its KickoffGate.gd / SportsMode.gd are byte-identical to the
    measured `ef5c1b1`) for the follow-up spec. Rules are not stacked.
- **Escalation for a new spec (designer's call; nothing here is built):**
  - The data says the residual free goal is the **fallback lift on a loose ball**. 52 % of `bot` and 27 % of `hum` kickoffs see no touch
    within 0.75 s of the whistle.
  - Any B2 variant must either keep the bars down longer without stalling P2, or treat the fallback lift differently.
  - Its lift-delay bar must come from the all-kickoff first-touch distribution (the cf columns), not the contested-goal subset.
  - The gate-hit guardrail should be relative to B0.

### 8.5 WK-93 look: THE BOWL, B2 armed (`GB_WK201=1`, recorder, 45 s, seed 7, L3 × 4)
- **Files:** `tools/out/rec/WK-201b_b2_bowl/`, with dense sheets `kick1.png` to `kick4.png` (each whistle −0.3 s to +0.9 s, every 2nd
  frame), `kick1_badge_zoom.png` (badge across the whistle next to both glyphs) and `kick2_touchlift.png`.
- **Four kickoffs:** whistles near f149, f555, f778 and f1115. Kickoff 2 lifted on a touch; kickoffs 1, 3 and 4 lifted on the fallback.
  The ball was loose in midfield with nobody on it.
- **Unlocked, waiting (kick1 f150-f170):**
  - The ring is gone and the padlock is the open-shackle glyph at 1.3×, shaking on the still-striped bar.
  - Before the whistle (f144-f148) it was the closed padlock inside the drain ring.
  - **Readable up close, but subtle at play zoom.** The two glyphs differ only in the shackle, so the state reads mainly through the
    missing ring and the bigger badge (plus the whistle, in audio). The bars themselves look the same as when locked. A follow-up that
    keeps B2 should give the waiting bar a stronger tell.
- **Lift on the touch (kick2):** Pogo meets the dropping ball at f572-f573. At f574, the frame the ball leaves Pogo, both bars are
  retracting with the badge burst and OPEN! on each mouth. Until f573 both bars and badges sat on the mouths.
- **Fallback lift (kick1 f172, kick3, kick4):** OPEN! and the retract come with nobody near the ball. On screen it reads like a delayed
  timed open, which is the batch's 52 % `bot` fallback rate seen directly.

---

## §9 WK-201c: HIT TO OPEN (game-designer, 2026-11-21)

This section is the WK-201c redesign (BACKLOG WK-201c, which absorbs CD8-05). It is separate from §7 / §8 above.
**Inputs read:** this file §1-§8, `tools/out/wk/wk201b/summary.txt` + `harness/` (WK201Boot, WK201Rec, mkjobs.py, run_jobs.sh,
wk201b_stats.py), CD8 audit CD8-05 + `tools/out/wk/CD8_data/rb1.json`, CD7-01, WK-131 spec, DECISIONS (WK-131, WK-189c, WK-223 entries),
WEEKEND_LESSONS (WK-189 / 189c / 201b "check every bar against OFF and the best case on ALL cases"), GAME_ESSENCE, FEEL_REFERENCE §5,
`KickoffGate.gd` + `SportsMode.gd` gate code (read only), `Tuning.gd` WK-131 / WK-201 blocks.
**Nothing was run for this section** (no Godot, no code edit). Every number is from §7 / §8 or `summary.txt`, or is worked out on paper
and labelled as an estimate. Phase 0 (9.6) re-derives the estimates from data already on disk before any batch is spent.

### 9.0 Summary
- **Diagnosis: the cause is timing, not bots, and geometry only amplifies it.** Every free goal measured so far came from a lift that no
  goat caused. That is 118 F goals out of 3,397 goals (201a 43, B0 30, B0r 31, B2 14). Touch-lifted kickoffs produced 0 F goals in
  about 476. A timed lift is blind to the ball, so whatever the ball is doing at that instant gets an open net.
- **Mechanism (one): HIT TO OPEN, "HT"** (`sports_gate_open_mode` 2). At 3.5 s the whistle hands the key to the ball. The bars lift
  only on the first goat hit at or after the whistle. There is **no timed lift onto an untouched ball**. The one exception is a
  far-ball safety lift at whistle + 3.0 s, which needs the ball ≥ 600 px from both mouths.
- **Fallback (pre-data swap only, by the Phase 0 rule): HIT TO OPEN + FAR-BALL FALLBACK, "HTF"** (mode 3). It also lifts at whistle
  + 0.75 s when the ball is ≥ 600 px from both mouths.
- **A/B:** `GB_WK201C` = `0` | `ht` (| `htf`). 117 headless runs: arms A0 / A0r / HT. The `hum` seats (3 HumanSim3 + CPU L2) run on
  CENTER, BOWL and BOX, 5 seeds each. The `bot` seats (L3 × 4) run on 6 courts, 4 seeds each.
- **Bars (9.7):** free goals F, lift delay (p50, p90, long waits), gate excess E, and pooled guardrails. Each row states its OFF value
  and a best-case estimate.
- **Not a bar: G1 ("goals within 1 s of the gates").** It sits at each court's open-play rate. CD8's 3/9 on THE BOX has P ≈ 0.33
  under the `hum` BOX rate (9.2.4).

### 9.1 Player fantasy, verbs and pillars

**Fantasy:** *"KICK OFF! Four goats slam together at centre court, and a shot CLONKS off the bars. TWEEEET! The bars are still down,
but the ball lights up gold: it's the key now. Everybody dives for it. SMACK! The bars fly up, and that hit is already on its way to
the net."* Every point starts because somebody hit the ball. The kickoff gets a second beat: first the clash (no goal possible),
then the **whistle race** (the first hit opens the goals).

**Core verbs (GAME_ESSENCE), and how the A/B shows they are used:**
- **FLY:** the race to the ball after the whistle.
  - Human boost share stays within ±5 pts of A0 (G6).
  - Lift-delay p50 ≤ 0.6 s on `hum` seats (P2a) shows goats are already arriving.
- **SUPER-SMASH:** two uses at the whistle.
  - Smash a rival off the ball before they get the opening hit.
  - Super through the ball to open the goals and shoot in one move.
  - Report: smashes + supers in [T, lift + 1 s] per kickoff, against A0's [T, T + 1 s].
- **BOUNCE:** a shot struck before the whistle now clonks off the bars, and so does an untouched ball after it.
  - Report: gate hits per kickoff ≥ A0.
- **RECOVER:** unaffected.

**Pillars:**
- **P2 constant motion: PASS.**
  - Nobody is made to wait. The only thing that ends the lock is the mode's core action, hitting the ball, which every player already
    wants to do.
  - The gates stay ball-only, so goats fly through them.
- **No camping, no pinning exploit.**
  - Touching the ball is the only key, and it opens BOTH goals. A defender can't keep their own gate shut by holding the ball.
  - An untouched ball near a mouth stays in play until any goat hits it.
  - Getting to the ball first is rewarded (you take the first shot). Waiting is not.
- **P5 readable chaos: PASS only if the waiting state reads.** B2's didn't read at play zoom (§8.5).
  - 9.5 moves the tell onto the ball, where every player is already looking, and makes it a measurable check.
  - The double whistle keeps one meaning: "goals are open now".
- **P4 cheap and funny, not cheap and unfair:** the "we didn't do anything and it went in" goal goes away by construction.
- **P1 low floor:** one sentence, "whistle, then hit the ball".

**Rulings reversed, on the record:**
- **WK-131 §4.3 buzzer-beater** (a shot in flight at T scores) **is retired.**
  - It is the larger half of the free goals: carried F was B0 21 of 30 and B0r 23 of 31.
  - From the conceding side it can't be told apart from "the gate let it in".
  - The kickoff skill moves from "time the whistle" to "win the first hit after it".
- **201b §6.5 "a stage never waits on the gate"** becomes **"a stage never waits on anything one hit can't end"**.

### 9.2 Diagnosis: bots vs geometry vs timing (existing evidence only)

#### 9.2.1 What a free goal is made of

| Data (build) | F, share of all goals | Carried / loose | What lifted the bars on the F kickoffs |
|---|---|---|---|
| 201a HEAD (timed), 1009 goals | 43 = 4.3 % | 30 / 13 | the timer, 43/43 |
| 201b B0 / B0r (timed) | 30/792 = 3.8 % · 31/793 = 3.9 % | 21/9 · 23/8 | the timer |
| 201b B2 (touch, 0.75 s fallback) | 14/803 = 1.7 % | 0 / 14 | the fallback timer, 14/14. **Touch lifts: 0 F in about 476** (834 − 358) |

**Every one of the 118 free goals came from a lift that no goat caused.**

#### 9.2.2 Bot-side? No.
- **Free goals are worse on human-style seats than on bots:**
  - `hum`: B0 19/318 = **6.0 %**, B0r 13/306 = 4.2 %;
  - `bot`: B0 11/474 = 2.3 %, B0r 18/487 = 3.7 %.
- **The humans score them.** Gate-window scorers on `hum` (201a): CENTER 6 human / 1 CPU, BOWL 13 / 0, BOX 15 / 5.
- **A bot change can't reach the couch.**
  - Human seats don't run bot code (WK-131 §2.2).
  - The CPU supporter being home at the open (33 %) affects one seat of four in a couch match.
- So the rule must work for players who ignore it. HumanSim3 doesn't know the gates exist, which makes it the right worst case.
- Keeper and own-goal work stays in WK-164.

#### 9.2.3 Geometry? It amplifies, but it isn't the cause.
- **THE BOX (710 px kick distance) is the hot court.**
  - It has the most F: `hum` 8.6 / 6.0 %, 201a repeat `bot` 13.8 %.
  - It has the most gate hits: `hum` 1.5 per kickoff, against 0.6-0.7 on the other `hum` courts.
  - The ball is within 200 px of a mouth at the open in 29 % of `hum` kickoffs (36/124), against 10-21 % elsewhere.
- **Why:** on a short court carried shots arrive fast. Clonked balls also sit near the mouth, because the gate bounce of 0.6 was chosen
  to keep a blocked shot in the attacking third (WK-131 §7).
- **But it isn't the cause:**
  - F happens on all 8 courts (201a `bot` 1.3-4.5 %).
  - E ≈ 1 on 13 of 13 blocks: the open is not a hazard spike.
  - Geometry decides how often the cliff hurts, not whether it exists.
- Changing the spawn or the gate bounce moves the kickoff race (WK-131 §2.3), so both stay rejected.

#### 9.2.4 Timing: this is the cause.
- **A timed lift is blind to the ball.** Up to T the gate is the defender. At T nothing is. The ball inherits an open net whether it is
  a shot struck 0.2 s earlier (carried) or a rebound nobody has touched for 2 s (loose).
- **Moving T does nothing.** E ≈ 1 everywhere means any T finds a ball in flight or loose at that moment (the B1 logic).
- **B2 shows the timer is the fault, not its value.**
  - Moving the lift to a touch removed the carried half.
  - Its 0.75 s fallback was a second timer, and it re-created the loose half.
  - Every timer lift is a lift onto an untouched ball.
- **The CD sightings count G1, not F**, and had no touch log, so their F share is unknown.

  | Sighting | Observed | Rate it is tested against | P(this many or more) | Read |
  |---|---|---|---|---|
  | CD8 THE BOX | 3 of 9 goals in G1 | `hum` BOX G1 22.7 % (B0) | ≈ 0.33 | ordinary |
  | CD7 THE BOWL | 4 of 11 | `hum` BOWL G1 10.5 % (29/276: 201a + B0 + B0r) | ≈ 0.02 | unusual |

  - On `hum` seats F is about 0.39 of G1 (B0 19/49). So about 1 of CD8's 3 goals and 1-2 of CD7's 4 were likely truly free; the rest
    were scrambles the players were in.
  - Both sightings ran rendered with HumanSim5g and had 0.6-0.75 s frame stalls in COMBAT (`rb1.json` phase_log). Headless HumanSim3
    has neither, so 9.10 item 2 adds a rendered check with a touch log.

#### 9.2.5 What this means for the bars (lessons WK-189 / 189c / 201b)
- **G1 can't fall below the court's open-play rate with any kickoff rule.**
  - `hum` h_ref is CENTER 13-15 %, BOWL 12-15 % and BOX 17-21 % per second.
  - G1 stays reported and is never gated.
- **F is the free-goal number.** The CD tally changes from "goals within 1 s of the gates" to F. That needs a touch log (9.10).
- **Every lift-delay bar in 9.7 is computed on ALL kickoffs,** never on a contested subset.

### 9.3 The mechanism: HIT TO OPEN (HT, `sports_gate_open_mode` 2)

**Lifecycle (every soccer kickoff, rule 1, every court, 1v1 and 2v2):**
1. **Stage load → T − 0.6 s → T:** WK-131 / WK-155 unchanged (closed bars, padlock, drain ring, 0.6 s warning).
2. **T = 3.5 s ball clock, THE WHISTLE.**
   - A single long "play-on" whistle sounds (new SFX).
   - The ring has drained. The badge swaps to the HIT glyph.
   - The gold ring reappears around the ball as the **KEY HALO**.
   - **The bars stay fully down.** There is no 10 wpx lift: B2's half-lift said "almost open". The collider stays.
3. **Waiting.**
   - A ball contact with a bar clonks: the existing flex, flash and clonk SFX.
   - After T the clonk pops the small HIT glyph instead of "NOT YET!" (rate limit `sports_gate_pop_cooldown`).
4. **The lift.** The first accepted goat touch with ball clock ≥ T − 0.0001 (B2's test) lifts both gates on that physics tick.
   - Collider off, zones un-gated.
   - The 0.08 s event retract, the **double whistle**, the OPEN! call and the socket thunk.
   - The halo bursts into the cream star burst on the ball.
   - A light hitstop (`sports_gate_lift_hitstop`).
   - **No spit on a touch lift:** the hitter's touch decides where the ball goes.
5. **Safety lift.**
   - If nobody has touched the ball by T + `sports_gate_safety_s` (3.0), the gates lift on the first tick at or after that time when
     the ball centre is ≥ `sports_gate_doorstep_px` (600) from BOTH mouth planes.
   - Same cues as a touch lift, without the halo burst or the hitstop.
   - Expected to be rare (P2c).
6. **Rest of the stage:** the gates stay open, as today.

**What counts as a touch:**
- Exactly SportsMode's accepted touch (`_on_ball_touched` → `_kickoff_touch`): any goat, either team.
- That includes a defender's clear and an own-goal deflection.
- Hazards, gate clonks, the spit and pressure nets are not touches.

**Bots: unchanged, on purpose.**
- In modes 2 and 3, `gates_open_in()` reports the whistle (`T − t`) all stage long.
- So the WK-131 keeper window [T − 0.8, T + 1.0] is byte-identical to A0.
- This keeps the A/B about the rule alone. The couch doesn't run bot code, and WK-164 owns the keeper.

**Code shape (gameplay-programmer owns how):**
- B2's touch-lift path, minus the fallback timer.
- The safety check lives in SportsMode, because it needs both mouths. Each gate exposes its mouth plane, and distance is measured along
  the mouth normal (so up/down mouths work too).
- `kickoff_stats()` adds, in modes 2 and 3 only:
  - `unlock_t`;
  - `lift`: `touch`, `safety` or `fallback`;
  - `lift_idx`: the player who made the lifting touch, −1 otherwise.

### 9.4 The fallback: HIT TO OPEN + FAR-BALL FALLBACK (HTF, mode 3)
- **What it adds to HT:** at T + `sports_gate_touch_fallback_s` (the existing knob, 0.75 s) the gates lift if the ball is ≥ 600 px from
  both mouth planes. If it isn't, they lift on the first later tick where it is, or on a touch, whichever comes first.
- **When it runs:** only **instead of** HT, and only if Phase 0 (9.6 rule 0.4) shows HT's lift tail breaks its bar. It is never stacked
  on HT or run in the same batch.
- **Why 600 px:** the ball at the open moves at a median 950-1690 px/s (201a 7.3). From 600 px it needs ≥ 0.35 s to reach the mouth,
  so a defender can see it coming.
  - This cuts most untouched-ball F, but not all of it.
  - Its exact ceiling comes from B2's 14 fallback-F lifts: the ball position at the lift is in `snaps.open` (Phase 0.3).
- **On THE BOX** (mouths 710 px from the centre) the band that is clear of both doorsteps is the centre ± 110 px. There, HTF behaves
  almost exactly like HT.

### 9.5 Feedback and readability (Rule of Three: visual + audio + kinesthetic, FEEL_REFERENCE §5)

| State | Visual | Audio | Motion / kinesthetic |
|---|---|---|---|
| LOCKED (0 → T) | unchanged | unchanged | unchanged |
| WAITING (T → lift) | Badge = **HIT glyph** (ball + impact star, same badge frame; new art). **KEY HALO** on the ball: the drain ring's gold band and chocolate outline (`sports_gate_ring_*` look), radius `sports_gate_halo_scale` × the ball radius. "The ring moved from the gates to the ball." | One long play-on whistle at T (`whistle_playon`, CC0; distinct from `whistle_double`) | Bars tremble `sports_gate_wait_tremble` wpx; the halo pulses at `sports_gate_halo_hz` (slower than the 3-8 Hz warning, so "waiting" ≠ "about to open") |
| LIFT (touch) | Halo bursts into the cream star burst at the ball; existing OPEN! call + 0.08 s retract | Existing double whistle + socket thunk | `sports_gate_lift_hitstop` 0.03 s (FEEL_REFERENCE §5.1 light-bump scale): "that hit opened it" |
| Clonk while waiting | Existing flex + flash; small HIT glyph pop at the contact | Existing clonk (+ crowd ooh ≥ 1500 px/s) | Existing flex |

- **Stage-1 rule row (ui-ux owns the copy):** draft "WHISTLE, THEN HIT THE BALL TO OPEN THE GOALS". It replaces "GOALS OPEN 3.5
  SECONDS AFTER KICK OFF" in modes 2 and 3 and has no number in it.
- **Art and audio:** built per PIPELINE (no code-drawn rectangles). The HIT glyph is a new badge asset. The halo may reuse the
  existing drain-ring draw.
- **Sequencing:** art, audio and UI are built **only after the headless A/B passes.** Headless needs no visuals; B2's unlocked visuals
  stand in until then.
- **Readability bars (rendered Accept, 9.10, WK-93 sheets):**
  - **R1:** the halo is drawn on 100 % of waiting frames and on 0 % of locked or open frames. Check the recorder's state log against
    the pixels.
  - **R2:** on a 1/4-size frame at the whole-court zoom (the WK-27 / WK-131 couch-scale check):
    - the halo's outer diameter is ≥ 1.6 × the ball's drawn diameter and ≥ 16 px;
    - the HIT badge is ≥ 38 px (the WK-131 badge rule).
  - **R3 (blind state read):** art-director, ui-ux-designer and creative-director each label 12 shuffled 1/4-size stills (4 locked,
    4 waiting, 4 open). Each gets ≥ 11/12 right.

### 9.6 Phase 0: compute the ceilings from data already on disk (no Godot; before the build is measured)
**Script:** `tools/out/wk/wk201c/harness/wk201c_phase0.py`, run as `python -I`. It only reads files.

- **0.1 HT lift-delay counterfactual.**
  - Inputs: every stage in `tools/out/wk/wk201a/raw/*.json` (HEAD, timed) and `tools/out/wk/wk201b/raw/{b0,b0r}*.json`.
  - Per stage: d = (the first stage touch with ball clock ≥ 3.5 − 0.0001) − 3.5. Touch times are field `[1]` of the stage's
    `touches` rows.
  - Censoring:
    - a goal with no touch after T (an F goal) is censored at its `ball_t` − 3.5;
    - a `partial` stage (cut by the time box) is censored at its end.
  - Output: Kaplan-Meier per block and pooled per seat type. Report p50, p90, P(d > 3.0) and the largest observed d.
- **0.2 HT safety estimate:** P(d > 3.0) from 0.1.
- **0.3 HTF free-goal ceiling.**
  - Input: the 14 F goals in `wk201b/raw/b2*.json`. Use the ball position at the lift (`open.ball`) and each mouth plane (`open.zones`).
  - HTF best-case F = the F goals whose ball was ≥ 600 px from both mouth planes at the lift, divided by B2's goals: 514 `bot`,
    289 `hum`.
- **0.4 Switch rule (fixed now):**
  1. **Run HT** if 0.1 shows all of these:
     - `hum`: p90 ≤ 2.2 s on each `hum` block, and P(d > 3.0) ≤ 5 % on each `hum` block;
     - `bot`: pooled p90 ≤ 3.2 s, and pooled P(d > 3.0) ≤ 15 %.
  2. **Otherwise run HTF,** if 0.3's ceiling is ≤ 0.7 % pooled per seat type.
  3. **Otherwise run nothing.** Append the Phase 0 numbers here and escalate. No batch is spent.
- **0.5 Record before the batch.** The Phase 0 table goes in as §9.13. After that the 9.7 bars are frozen.

### 9.7 Pre-registered bars (each with its OFF value and best case, computed before data)

OFF values are the 201b B0 / B0r blocks, the closest measured stand-in for this batch's A0 / A0r. Pooled figures are computed from
`summary.txt` (goals × share).

**Primary bars (all must pass to ship):**

| # | Bar | Scope | OFF (B0 / B0r) | Best case for HT, and why it is reachable | Pass |
|---|---|---|---|---|---|
| **P1** | **Free gate goals F** (§2: a goal within 1.0 s of the lift with no accepted touch in [lift − ½ tick, ball_t]) | pooled `hum`; pooled `bot`; each `hum` block | `hum` **6.0 % (19/318) / 4.2 % (13/306)**; `bot` 2.3 % (11/474) / 3.7 % (18/487). Blocks: BOX `hum` 8.6 / 6.0, CENTER `hum` 5.9 / 4.3, BOWL `hum` 2.2 / 2.1 | **≈ 0.1 %.** A touch lift is a touch in F's window, so only safety lifts can make F. Evidence: 0 F in about 476 B2 touch lifts. Upper bound: B2's unconditioned fallback made 14 F in 358 lifts (3.9 % per lift). Safety lifts on ≤ 10.5 % (`bot`) of kickoffs × 3.9 % gives ≤ 0.41 % of goals, before the ≥ 600 px condition cuts it further | pooled ≤ **0.5 %** per seat type, **AND** ≤ 1 F goal per `hum` block, **AND** every F goal has `lift` = `safety` (a touch-lift F is a bug, not a result) |
| **P2a** | **Lift delay p50** (whistle → lift), ALL kickoffs | pooled `hum` / pooled `bot` | **0 s by construction** (timed). Counterfactual (B0 first touch ≥ T, capped at 0.75): `hum` CENTER 0.58 / 0.38, BOWL 0.46 / 0.34, BOX 0.28 / 0.19; `bot` 0.47-0.75 (4 of 6 courts sit at the cap); 201a HEAD, all 1045 kickoffs: 0.70 | **= the uncapped counterfactual** (B2's lift matched B0's cf block by block, §8.3 item 1). `hum` ≈ 0.2-0.6 s. `bot` ≈ 0.93 s pooled (constant-hazard extrapolation from the pooled 0.57 survival past 0.75 s) | `hum` ≤ **0.6 s**; `bot` ≤ **1.2 s** |
| **P2b** | **Lift delay p90**, ALL kickoffs | each `hum` block; pooled `bot` | 0 s (timed). cf survival past 0.75 s: `hum` 13-40 % per block, `bot` 31-65 %. **Phase 0 (§9.13), uncapped cf p90:** `hum` CENTER 1.59, BOWL 1.56, BOX 0.86 s; `bot` pooled 3.33 s (8 courts) / 3.20 s (the 6 batch courts) | Constant-hazard extrapolation. It is pessimistic, because goats converge on an untouched ball so the hazard rises. `hum` 0.9-1.9 s (CENTER B0 is the worst: 40.4 % past 0.75 → 1.90 s); `bot` pooled ≈ 3.1 s. Phase 0 replaces these | `hum` ≤ **2.5 s** on every block; `bot` pooled ≤ **3.5 s**; **AND** HT p90 ≤ this batch's A0 cf p90 + 0.3 s (same seeds: the rule must not slow touches) |
| **P2c** | **Long waits:** share of kickoffs with lift delay > 3.0 s | each `hum` block; pooled `bot` | 0 (timed). **cf (Phase 0, §9.13):** `hum` CENTER 0.5 %, BOWL 1.0 %, BOX 0.0 %; `bot` pooled 11.6 % (8 courts) / 11.1 % (6); longest first-touch wait 3.94 s `hum`, **33.75 s** `bot` | Constant hazard: `hum` ≤ 2.7 % (CENTER); `bot` ≈ 10.5 % pooled (worst block about 18 %) | `hum` ≤ **5 %** per block; `bot` ≤ **15 %** pooled; the longest lift delay of any kickoff ≤ **8.0 s** |
| **P3** | **Gate excess E** around the lift (touch lifts must not create a new spike) | pooled `hum` / pooled `bot` (bins summed over blocks) | `hum` blocks 0.56-1.04 / 0.62-1.11; `bot` 0.54-1.24 / 0.37-1.27 | **≈ 1.0.** Proxy: B2, whose touch lifts are the same event. Pooled `hum` ≈ 1.0 (G1 41/289 = 14.2 % against h_ref 12.0-16.7 %); pooled `bot` ≈ 1.07; the worst B2 block was 1.31 | pooled ≤ **1.3** with one-sided Poisson p ≥ 0.05 |

**Guardrails.** They are binding when pooled per seat type, and reported per block. A per-block fail counts only if |HT − A0| >
|A0r − A0| on that block for that metric. This is the noise rule: §8.3 item 3 showed B0 vs B0r alone fails 1-3 guardrails per block.

| # | Guardrail | OFF (B0 / B0r) | Best case for HT | Pass |
|---|---|---|---|---|
| G1 | Rally median, each `hum` block | CENTER 7.93 / 8.21, BOWL 8.66 / 7.79, BOX 6.50 / 6.45 s; `bot` blocks 7.5-14.6 s | A0 + about the lift p50 (`hum` +0.2 to +0.6 s). B2 proxy: +1.6 / −0.1 / +1.0 | ≥ min(8.0, A0 − 0.5) and ≤ A0 + 3.0 |
| G2 | Goals/min, pooled | `hum` 6.63 / 6.38; `bot` 3.95 / 4.06 | `hum` −4 % (0.4 s added to a ≈ 10.5 s point cycle); `bot` −6 % (0.9 s added to ≈ 13.7 s). B2 proxy: `hum` 0.91×, `bot` 1.08× | 0.85-1.10 × A0 |
| G3 | Own-goal share, pooled | `hum` ≈ 28.9 / 25.5 %; `bot` ≈ 19.8 / 20.3 % | ≈ A0 (B2 proxy: `hum` 28.4 %, `bot` 19.1 %) | ≤ max(A0, A0r) + 5 pts |
| G4 | Goal → GO restart | 2.667 s (max 2.671) | unchanged | ≤ 2.8 s |
| G5 | Goals before the lift / leak ticks / ball parked > 0.5 s before the lift | 0 / 0 / 0 | 0 / 0 / 0. WK201Rec's parked and leak probes already run until `gates_open_t`, so they cover the longer window | 0 / 0 / 0 |
| G6 | `hum`: human touches per stage; human boost share | touches 17.3 / 19.9 / 21.9 (B0: CENTER / BOWL / BOX); boost 71.3 / 70.5 / 82.0 % | touches ≥ A0 (the whistle race adds hits). B2 proxy: touches 0.94-1.21×, boost −0.9 to −2.0 pts | touches ≥ 0.9 × A0; boost within ±5 pts |
| G7 | CPU motion health, pooled (stuck/min, underside/min) | `bot` blocks: stuck 7.4-16.8, underside 1.35-20.4; `hum` CPU: stuck 8.0-14.2, underside 7.9-22.1. B0r vs B0 reaches 1.17× / 1.28× | 1.0× (bot code and the `gates_open_in()` timing are unchanged) | ≤ 1.15 × A0 |
| G8 | Pressure nets start before the lift | 0 | 0 (the runtime already holds pressure until the gates open; the lift is ≤ 8 s, far before t1) | 0 |
| G9 | Dropshot / Brawl untouched | n/a | n/a | 5-point Dropshot smoke with `GB_WK201C=ht`: 0 gate nodes, no WK-201c keys in `kickoff_stats`, clean MATCH_END, 0 script errors |

**Reported, not gated:**
- G1 next to h_ref, per block.
- G0.4 (goals within 0.4 s of the lift: what a watcher calls "the instant it opened").
- Lifts by a human seat vs a CPU seat (`hum`).
- Gate hits per kickoff (expected to rise, because carried shots now clonk).
- Smashes + supers in [T, lift + 1 s].
- The safety-lift count and its F.
- Everything per block.

### 9.8 Headless A/B (the gameplay-programmer can build and run this as written)

**Build:**
- Make a commit object = HEAD + **only** the WK-201c hunks: the `Tuning.gd` WK-201c block, `KickoffGate.gd` and `SportsMode.gd`. Art,
  audio and UI wait for the verdict.
- Use a temporary index + `git commit-tree`, then make the scratch copy with `git archive <object>` (lesson WK-201b). The working tree
  has other lanes' uncommitted `Tuning.gd` / `InputBot.gd` / `MatchRecorder.gd`, and the archive keeps them out.
- Hash-verify the tracked files under src/, scenes/, levels/ and project.godot: 0 mismatches.
- Strip the MCP autoload. Use a custom user dir, `--gb-port=0` and `--fixed-fps 120`.

**Environment:**
- `GB_WK201C` = `0` (A0, A0r) or `ht` (HT). Use `htf` only if Phase 0 swapped the arm.
- Unset `GB_WK201` and every other `GB_*` arm (201b's `mkjobs.py` UNSET list + `GB_WK201`). Each run's meta must show
  `sports_gate_open_mode` 0 or 2 (3 for HTF).

**Harness:**
- Copy `tools/out/wk/wk201b/harness/` to `tools/out/wk/wk201c/harness/` (WK201Boot, HumanSim3 verbatim, run_jobs.sh, mkjobs.py,
  finish_copy.py).
- WK201Rec additions:
  - (a) meta logs `sports_gate_open_mode`, `sports_gate_safety_s` and `sports_gate_doorstep_px`;
  - (b) `snaps.whistle`: the same row as `snaps.open`, taken on the first tick with ball clock ≥ T;
  - (c) `ks_close` carries `unlock_t`, `lift` and `lift_idx`.

**Seats:**
- `hum`: P1 pad:1 RED, P2 kb BLUE, P3 pad:0 RED (HumanSim3) + CPU L2 BLUE. This is the 201b couch replica.
- `bot`: L3 × 4, 2v2.

**Courts:**
- `hum`: CENTER (`levels/sports_court.json`), THE BOWL, THE BOX.
- `bot`: CENTER, BOWL, BOX, HAMMER YARD, MINEFIELD, THE SCRAPHEAP (`levels/sports/*.json`, as 201b's `mkjobs.py`).

**Seeds** (fresh; 201a used 21-26 / 31-33, 201b used 41-45 / 51-55):
- A0 and HT are seed-matched: `hum` 61-65, `bot` 61-64.
- A0r: `hum` 71-75, `bot` 71-74.

**Size:**
- `hum`: 3 courts × 5 seeds × 3 arms = 45 runs. `bot`: 6 × 4 × 3 = 72 runs. **117 runs** in total.
- Each run: 240 s of combat, `tune_sports_goal_target=999`, `wall=800`, `timeout 900`.
- `run_jobs.sh` with `-P 2` (≤ 2 Godot processes). At about 110 s wall per run that is **≈ 1.8 h**.
- Expected goals:
  - `hum` ≈ 120-160 per block, ≈ 400-450 per arm;
  - `bot` ≈ 55-90 per block, ≈ 400 per arm.

**Job order:** A0 and HT interleave per seed (as in 201b), so a machine slowdown hits both arms. A0r runs last.

**Machine:**
- This is headless queue slot #4 (BACKLOG); check STATUS first.
- Never kill a Godot process this batch didn't start.
- Scratch files go in `scratchpad/wk201c/` (lesson WK-222).

**Stats:** `wk201c_stats.py`, from `wk201b_stats.py`.
- open = `gates_open_t` (= the lift). Dedupe goals on `last_goal.count`. F window [open − ½ tick, ball_t].
- Add:
  - the uncapped lift-delay p50 / p90 / max / share over 3 s, per block and pooled;
  - lift-cause counts, and F split by lift cause;
  - pooled-per-seat-type F, E (bins summed over blocks), goals/min, own share and motion health;
  - this batch's A0 counterfactual lift delay (for P2b);
  - G0.4, and the human/CPU lifter split;
  - the noise-rule verdict per block.

**Smoke:**
- Dropshot BEACH to 5 points with `GB_WK201C=ht`.
- One HT soccer match to the default goal target, which must end cleanly.

### 9.9 Decision rule (fixed now)
1. **Ship HT** (default `sports_gate_open_mode` = 2) only if all of these hold:
   - P1, P2a, P2b, P2c and P3 pass pooled per seat type;
   - P1, P2b and P2c pass on the **BOWL `hum` and BOX `hum`** blocks (BACKLOG Accept: HumanSim-seated, ≥ 2 courts);
   - every pooled guardrail passes. Per-block fails go through the noise rule.
2. **F clean but the lift tail fails P2:** don't ship. HTF then gets its own A/B with the same bars, plus P1 relaxed to its Phase 0.3
   ceiling + 0.3 pts. Rules are not stacked.
3. **A touch-lift F goal:** that is a bug. Fix it and re-run HT only.
4. **A guardrail fails outside the noise rule:** don't ship. Report it.
5. **If rule 1 holds:** build art, audio and UI (9.5) → rendered Accept (9.10) → flip the default → DECISIONS entry (9.13).

### 9.10 Accept (rendered, after the headless pass)
1. **WK-93 recordings:** 3 THE BOWL kickoffs + 3 THE BOX kickoffs, HT ON, L3 × 4.
   - The set must include ≥ 1 touch lift after a contested whistle race and ≥ 1 clonk after the whistle.
   - Sheets cover whistle −0.3 s to lift +0.6 s, every 2nd frame. Check R1-R3 (9.5).
2. **Two rendered couch matches** with HumanSim5g, the CD driver, on the `cd8.py` seats: THE BOWL and THE BOX, 9 goals each.
   WK201Rec is injected for the touch log.
   - F = 0.
   - Report G1 next to h_ref.
   - List every goal within 1 s of the lift with its lifting touch (who, where).
   - This closes the HumanSim3-vs-5g and headless-vs-rendered gap in 9.2.4.
3. **CD felt pass (WK-CD9):**
   - Does a first-time player understand why the goal is still shut after the whistle?
   - Does the opening hit read as a moment?
   - **The CD tallies F, not G1.** A goal within 1 s of the lift that has a goat touch at or after the whistle is play, by this ruling.
4. **DECISIONS entry** (9.13).

### 9.11 Knobs (`Tuning.gd`: a WK-201c block appended after the WK-201 block; all default to A0 behaviour)

| Knob | Value | Rationale |
|---|---|---|
| `sports_gate_open_mode` | **0** (it becomes 2 only after 9.9 rule 1 + 9.10) | 0 = timed WK-131 (byte-identical); 1 = B2 (measured, not shipped); **2 = HT**; 3 = HTF |
| env `GB_WK201C` | unset | `0` → 0, `ht` → 2, `htf` → 3. Applied after `GB_WK201`, so it wins when both are set |
| `sports_gate_safety_s` | **3.0** s | the earliest a non-touch lift may happen in HT. ≈ p95 of the expected first-touch wait (P2c estimates), so the worst lock is 6.5 s with the ball clear, still under the 8 s rally floor |
| `sports_gate_doorstep_px` | **600.0** px | no non-touch lift (HT safety, HTF fallback) while the ball centre is this close to either mouth plane, measured along the mouth normal. ≥ 0.35 s of travel at the fastest median open speed (1690 px/s) |
| `sports_gate_touch_fallback_s` | 0.75 (existing) | HTF's far-ball fallback time (reused; no new knob) |
| `sports_gate_halo_scale` | **1.6** | key-halo radius ÷ ball radius (R2) |
| `sports_gate_halo_hz` | **2.5** Hz | the waiting pulse. Under the 8 Hz flash cap and below the 3-8 Hz warning swing |
| `sports_gate_wait_tremble` | **1.5** wpx | the bars' idle tremble while waiting (the warning shake is 3) |
| `sports_gate_lift_hitstop` | **0.03** s | the opening hit's micro-freeze (FEEL_REFERENCE §5.1 light-bump scale); 0 = off |

**New assets (after the headless pass):**
- the HIT badge glyph (art-director, PIPELINE);
- `whistle_playon` (sound-designer, CC0, mixed like WK-105);
- the stage-1 rule-row copy (ui-ux-designer, the number-free string from 9.5).

### 9.12 Edge cases

| Case | Ruling |
|---|---|
| Touch before T | No lift (as today); the ball clonks |
| Touch on the whistle tick | Lifts (ball clock ≥ T − 0.0001) |
| Defender's clear, or an own-goal deflection, makes the lifting touch | That is play. Credit is unchanged (WK-37 / WK-164 rules) |
| Carried shot reaches the waiting gate | Clonks (bounce 0.6) + HIT pop |
| Ball resting on a waiting gate | Stays in play. The next hit lifts the gates, with no spit |
| Ball inside the mouth plane at the lift | WK-131 backup latch, unchanged (QA counts it; expected 0) |
| Hazard punt, gate clonk, spit, pressure net | Not touches |
| Untouched past T + 3.0 s but inside a doorstep | Waits for the ball to clear both doorsteps, or for a hit. The 8.0 s maximum (P2c) bounds it |
| Up/down mouths | Doorstep distance is measured along the mouth normal |
| 1v1, match point, golden goal, kickoff after an own goal | Same rule, no exceptions (consistency is the readability) |
| Rule 0 / rule 2 (LIVE BALL) | Untouched. Modes 2 and 3 apply to rule 1 only |
| Mode 1 (B2) | Stays for the record. Never the default |
| Bots | `gates_open_in()` reports the whistle, so the keeper window is unchanged |
| Dropshot, Trials nets | No gates (gated on `_sport == "soccer"`, as today) |

### 9.13 DECISIONS draft (fill in after 9.8 / 9.10; Phase 0 table goes here first)

#### 9.13.0 Phase 0 results (9.6; 2026-11-21; no Godot, files read only)
- **Script:** `wk201c_phase0.py` (+ `longwaits.py` for item 1 below), run as `python -I wk201c_phase0.py tools/out/wk`. It lives in the
  session scratchpad (`scratchpad/WK-201c/`), not yet in `tools/out/wk/wk201c/harness/`, because that folder is created by the 9.8
  harness copy. Copy it in then.
- **Inputs (as 0.1 names them):** every stage of `wk201a/raw/*.json` (59 runs: 8 courts, plus the `rep` blocks) and of
  `wk201b/raw/{b0,b0r}*.json` (84 runs). `b2*.json` is used only for 0.3.
- **Method:**
  - d = (first stage touch with ball clock ≥ 3.5 − 0.0001) − 3.5.
  - Censored: a goal with no touch after T at `ball_t` − 3.5; a `partial` stage at `rc_close` − 3.5. Stages that ended before T are
    not at risk and are left out.
  - Kaplan-Meier. p50 / p90 = the first event time where S ≤ 0.5 / 0.1. P(d > 3.0) = S(3.0). Max = the longest observed first-touch
    delay.
  - Censoring is 6 % of kickoffs (`hum` 60 / 933, `bot` 89 / 1764), almost all untouched goals within about 2 s of T.
- **Cross-check:** the uncapped B0 `hum` medians (CENTER 0.56, BOWL 0.42, BOX 0.27 s) sit just under `summary.txt`'s capped cf
  (0.58 / 0.46 / 0.28). The cap counted untouched goals as 0.75; here they are censored. Consistent.

**0.1 / 0.2: uncapped first-touch delay after the whistle, ALL kickoffs** (rows pool 201a + B0 + B0r per court; the last column is
the p90 spread over those three sources, i.e. the seed noise)

| Seats | Court | Kickoffs (censored) | p50 (s) | p90 (s) | P(d > 3.0 s) | Max (s) | p90: 201a / B0 / B0r |
|---|---|---|---|---|---|---|---|
| `hum` | CENTER | 276 (24) | 0.48 | 1.59 | 0.5 % | 3.94 | 1.80 / 1.92 / 1.33 |
| `hum` | BOWL | 285 (15) | 0.38 | 1.56 | 1.0 % | 3.09 | 1.56 / 1.59 / 1.41 |
| `hum` | BOX | 372 (21) | 0.25 | 0.86 | 0.0 % | 2.12 | 0.88 / 0.92 / 0.78 |
| **`hum`** | **pooled** | 933 (60) | **0.33** | **1.29** | **0.5 %** | 3.94 | 1.27 / 1.46 / 1.12 |
| `bot` | CENTER | 291 (11) | 1.00 | 3.70 | 14.7 % | 15.53 | 3.64 / 4.23 / 2.93 |
| `bot` | BOWL | 245 (14) | 1.01 | 5.46 | 16.0 % | **33.75** | 3.98 / 6.15 / 3.44 |
| `bot` | BOX | 400 (22) | 0.56 | 2.10 | 3.9 % | 5.05 | 2.31 / 2.39 / 1.90 |
| `bot` | HAMMER YARD | 210 (11) | 1.19 | 3.67 | 12.8 % | 9.72 | 2.90 / 3.28 / 4.36 |
| `bot` | MINEFIELD | 253 (13) | 0.98 | 3.13 | 11.0 % | 9.93 | 4.22 / 3.13 / 2.94 |
| `bot` | THE SCRAPHEAP | 223 (13) | 1.13 | 3.16 | 12.1 % | 6.00 | 2.72 / 3.15 / 3.63 |
| `bot` | LONG HAUL (201a only) | 72 (3) | 1.22 | 4.14 | 21.7 % | 7.31 | |
| `bot` | THE CRUSHER (201a only) | 70 (2) | 0.71 | 3.47 | 12.2 % | 8.11 | |
| **`bot`** | **pooled, all 0.1 inputs (8 courts)** | 1764 (89) | **0.90** | **3.33** | **11.6 %** | 33.75 | |
| `bot` | pooled, the 6 batch courts | 1622 (84) | 0.89 | 3.20 (3.197) | 11.1 % | 33.75 | 2.87 / 3.57 / 3.08 |

- The 9.7 paper estimates held: `hum` P(d > 3) ≤ 2.7 % (measured 0-1.0 %); `bot` ≈ 10.5 % (11.1-11.6 %); `bot` p90 ≈ 3.1 s (3.20-3.33).

**0.3: HTF free-goal ceiling** (B2's 14 F goals; all were fallback lifts at ball clock 4.250-4.258; distance from each mouth plane is
measured along the mouth normal at the lift)
- Ball ≥ 600 px from both mouths: **2 of 14.**
  - `bot` CENTER seed 45: 674 / 1546 px; scored 0.43 s after the lift.
  - `hum` BOWL seed 44: 634 / 1586 px; scored 0.46 s after the lift.
- The other 12 were 114-583 px from a mouth, so HTF would not have lifted on them.
- **Ceiling: `bot` 1 / 514 = 0.19 %, `hum` 1 / 289 = 0.35 %** (pooled 2 / 803 = 0.25 %).
- Sensitivity: a third F goal (`hum` BOX seed 44) was at **597 px**, 3 px inside the doorstep. Counted, `hum` would be 2 / 289 = 0.69 %,
  still ≤ 0.7 %.

**0.4: switch rule, applied as written**
- **Rule 1, `hum`: pass.** p90 is 0.86-1.59 s per court (≤ 2.2), and every source block passes too (worst 1.92 s, B0 CENTER).
  P(d > 3) is 0-1.0 % per court (≤ 5 %; worst source block 4.4 %, B0r BOWL).
- **Rule 1, `bot`: FAIL.**
  - 0.1's inputs are every 201a stage plus B0 and B0r. Pooled `bot` p90 = **3.33 s > 3.2 s**. P(d > 3) 11.6 % ≤ 15 % passes.
  - Restricted to the 6 courts the batch runs, p90 = 3.197 s: a pass by 3 ms. Picking that subset only after seeing that it flips the
    result would be post-hoc, so the rule is applied to the inputs it names.
  - Either way the margin is inside the seed noise. The same 6 courts give 2.87 s on 201a's seeds, 3.08 on B0r's and 3.57 on B0's.
- **Rule 2: pass.** The HTF ceiling is 0.19 % `bot` and 0.35 % `hum`, both ≤ 0.7 %.

> **PHASE 0 RESULT: the 9.8 arm is HTF (`sports_gate_open_mode` 3, `GB_WK201C=htf`), not HT.** HT's pooled `bot` first-touch p90
> (3.33 s) misses the 3.2 s switch line. HTF's free-goal ceiling (0.19 % `bot`, 0.35 % `hum`) is under 0.7 %. If the designer rules
> that "pooled" meant the 6 batch courts, the arm is HT (by 3 ms). That ruling has to be made before the batch runs, not after it.

**Bars checked against OFF and the best case (lesson WK-189). Nothing below changes a bar. Re-rules are proposals for the designer.**
1. **P2c "longest lift delay ≤ 8.0 s" can't be met by touches alone. It rides entirely on the non-touch lift.**
   - 12 of 1,622 `bot` kickoffs on the batch courts (0.74 %) waited > 8 s for a first touch: 33.75, 15.58, 15.53, 13.97, 12.04, 11.57,
     9.93 (×2), 9.72, 9.17, 8.17 and 8.07 s. At about 400 `bot` kickoffs per arm that is ≈ 3 expected, P(none) ≈ 5 %.
   - 10 of the 12 had the ball ≥ 600 px from both mouths both at T and at the eventual touch. In many of them the ball barely moved:
     it lay dead on the floor under the serve point (x = 1400.0 at T and at the touch) or sat still near the top of the court, and no L3
     bot fetched it for 6-34 s. The other 2 were inside a doorstep at T and clear of it by the touch.
   - HT's safety lift (+3.0 s) or HTF's fallback (+0.75 s) ends those, so the best case is ≤ 8 s and the bar stays. `hum` max 3.94 s:
     no issue.
   - Flag for QA: if P2c's 8 s fails, check whether the ball was parked inside a doorstep. That is a bot dead-ball pathology (the
     6-34 s untouched balls above), a WK-164 / bot item, not the rule. File the dead-ball pattern as a bot item either way.
2. **P1 is unreachable for an HTF arm in one clause, and thin in another.**
   - "Every F goal has `lift` = `safety`": an HTF lift onto an untouched far ball logs `fallback`. 0.3 predicts about 1-2 such F goals
     per arm, so the clause fails by construction. **Proposed re-rule:** for an HTF arm read it as `lift` ∈ {`safety`, `fallback`}.
     A touch-lift F is still a bug (9.9 rule 3).
   - "Pooled ≤ 0.5 %": the HTF best case is `bot` 0.19 %, `hum` 0.35 % (0.69 % if the 597 px ball counts). It is reachable, but thin
     on `hum`: at about 420 `hum` goals per arm it allows ≤ 2 F. 9.9 rule 2 already gives HTF a P1 of "Phase 0.3 ceiling + 0.3 pts",
     which is `bot` 0.49 %, `hum` 0.65 %, but rule 2 is written for an HTF run after HT has failed. **Proposed:** the designer states
     which P1 line this Phase-0-swapped HTF arm uses. Recommendation: 9.9 rule 2's, since it is the pre-stated HTF bar and is computed
     from this table.
   - The 0.3 ceiling is not a strict upper bound. B2 only lifted at exactly +0.75 s; HTF also lifts on the first later tick the ball
     clears 600 px, and B2's data has no such lifts.
3. **P2b `bot` pooled p90 ≤ 3.5 s:** OFF cf is 3.20-3.33 s, and B0's seeds alone give 3.57 s. Under HT it is reachable only because
   the safety lift pulls the > 3 s tail down to about 3.0 s. Under HTF the +0.75 s far-ball lift trims it much further. Reachable; no
   re-rule.
4. **P2c "> 3.0 s" definition (matters mainly under HT):** a safety lift fires on the first tick at or after T + 3.0, so it logs as
   3.000-3.008 s and would count as a long wait. `bot` P(d > 3) is 11.1-11.6 %, under 15 % even if every one counts, so it decides
   nothing here. **Proposed clarification:** "> 3.0 s" means > 3.0 s + 1 tick (1/120 s).
5. **P2a** (`hum` ≤ 0.6 s, `bot` ≤ 1.2 s): cf p50 is `hum` 0.33 s pooled (worst court 0.48, worst source block 0.56) and `bot`
   0.89-0.90 s. Reachable.
6. **P2c rates** (`hum` ≤ 5 % per block, `bot` ≤ 15 % pooled): cf is 0-1.0 % per `hum` court (worst source block 4.4 %) and `bot`
   11.1-11.6 % (B0's seeds 14.1 %). Reachable; thin for `bot` under HT, wide under HTF.
- **Caveat on all of 0.1:** in the timed builds an untouched ball could score after T, and those stages are censored. Under HT / HTF
  that ball clonks and stays in play, so the real untouched tail may be a little heavier than Kaplan-Meier assumes. The censoring is
  not independent of "nobody is near the ball".

#### 9.13.1 A/B result (gameplay-programmer, 2026-11-21; prereg §9.15 a12ea69, build `0ba1be6`)
- **Ran:** 117 / 117 runs complete, 0 SCRIPT ERRORs, every run's meta mode as pre-registered (A0 / A0r 0, HTF 3), 09:13-11:04.
  Goals: A0 377 `bot` + 361 `hum`; A0r 437 + 372; HTF 376 + 328. Files: `tools/out/wk/wk201c/` (`summary.txt`, `summary.json`,
  `raw/`, `harness/`, `build/BUILD.txt`, G9 smokes `dropshot_htf.json` / `match_htf.json`).
- **Verdict (9.9, applied verbatim): NOT SHIPPED.** Rule 1 fails on **P1 `bot` pooled: 2 F in 376 goals = 0.53 % against the 0.49 %
  line** (one goal over; §9.15 risk 3 put P(≥ 2) at 0.18). Two per-block guardrails also fail outside the noise rule (rule 4).
  `sports_gate_open_mode` stays **0**. The HT / HTF code is committed behind the switch (`GB_WK201C=ht|htf`), default byte-identical.

| Bar | Scope | A0 | A0r | HTF | Line | |
|---|---|---|---|---|---|---|
| P1 F % | pooled `bot` | 3.45 (13/377) | 3.89 (17/437) | **0.53 (2/376)** | ≤ 0.49 | **FAIL** |
| P1 F % | pooled `hum` | 3.32 (12/361) | 4.30 (16/372) | **0.00 (0/328)** | ≤ 0.65 | pass |
| P1 F goals | `hum` CENTER / BOWL / BOX | 5 / 4 / 3 | 5 / 5 / 6 | 0 / 0 / 0 | ≤ 1 each | pass |
| P1 lift cause of F | HTF | | | fallback, fallback | safety / fallback | pass |
| P2a lift p50 (s) | pooled `hum` / `bot` | cf 0.34 / 0.92 | cf 0.26 / 0.91 | 0.28 / 0.75 | ≤ 0.6 / ≤ 1.2 | pass |
| P2b lift p90 (s) | `bot` pooled | cf 2.93 | cf 3.30 | 1.44 | ≤ 3.5 and ≤ 3.22 | pass |
| P2b lift p90 (s) | `hum` CENTER / BOWL / BOX | cf 1.93 / 1.67 / 1.02 | cf 1.59 / 1.98 / 0.71 | 1.09 / 1.15 / 0.79 | ≤ 2.5 and ≤ 2.23 / 1.97 / 1.32 | pass |
| P2c wait > 3 s + tick | `bot` pooled | cf 8.3 % | cf 11.0 % | 2.6 % | ≤ 15 % | pass |
| P2c wait > 3 s + tick | `hum` CENTER / BOWL / BOX | cf 3.1 / 2.7 / 0 % | cf 1.2 / 6.5 / 0 % | 0 / 0 / 0 % | ≤ 5 % each | pass |
| P2c lift > 8 s | whole arm | cf 2 | cf 1 | 0 (max 5.0 s) | ≤ 1 | pass |
| P3 E (p) | pooled `bot` / `hum` | 0.76 (.95) / 0.92 (.74) | 0.92 (.73) / 1.03 (.44) | 1.21 (.12) / 1.07 (.35) | ≤ 1.3, p ≥ .05 | pass |
| G1 rally median (s) | pooled `bot` / `hum` | 10.78 / 8.09 | 10.57 / 7.71 | 11.62 / 8.75 | ≥ 8.00 ≤ 13.78 / ≥ 7.59 ≤ 11.09 | pass |
| G2 goals/min | pooled `bot` / `hum` | 3.93 / 6.02 | 4.55 / 6.20 | 3.92 / 5.47 | 0.85-1.10 × A0 | pass (1.00× / 0.91×) |
| G3 own-goal % | pooled `bot` / `hum` | 18.3 / 26.9 | 19.2 / 27.4 | 17.0 / 27.1 | ≤ 24.2 / ≤ 32.4 | pass |
| G4 restart max (s) | all | 2.667 | 2.671 | 2.667 | ≤ 2.8 | pass |
| G5 pre-lift goals / leak / park | all | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | pass |
| G6 human touches/stage; boost % | pooled `hum` | 21.9; 73.8 | 21.1; 73.4 | 23.3; 73.2 | ≥ 19.75; ± 5 pts | pass |
| G7 CPU stuck; underside /min | pooled `bot` | 8.94; 5.88 | 9.28; 6.20 | 9.41; 6.11 | ≤ 10.28; ≤ 6.77 | pass |
| G7 CPU stuck; underside /min | pooled `hum` | 10.42; 13.18 | 10.77; 13.08 | 10.70; 12.57 | ≤ 11.98; ≤ 15.16 | pass |
| G8 pressure steps before the lift | all | 0 | 0 | 0 | 0 | pass |
| G9 Dropshot BEACH + HTF match | `GB_WK201C=htf` | | | Dropshot 0 gate nodes, no WK-201c keys, MATCH_END 2-5; BOWL soccer MATCH_END 6-2 (cap 6); 0 errors | | pass |
| G2 goals/min, block | `hum` CENTER | 5.80 | 5.05 | **4.40 (−24 %)** | noise rule | **FAIL** |
| G7 underside /min, block | `bot` SCRAPHEAP | 1.17 | 1.38 | **1.56** | noise rule | **FAIL** |

- **Readings (none changes the verdict):**
  1. **HTF removes about 92 % of free goals.** All seats: A0 25/738 = 3.39 %, A0r 33/809 = 4.08 %, HTF 2/704 = 0.28 %. `hum` went to 0
     on all three couch courts (CD7 / CD8's complaint). Touch lifts made 0 F in 526 (B2: 0 in about 476).
  2. **Both F goals are one run** (`htfbot.bowl.62`, stages 5 and 13): far-ball fallback lifts at 4.250 s with the ball ≥ 600 px out,
     scored 0.63 s and 0.84 s later. That is the case 0.3 predicted (ceiling `bot` 0.19 %); the line allowed 1.
  3. **Lift causes:** `bot` touch 238 / fallback 151 / safety 3 (39 % non-touch); `hum` touch 288 / fallback 50 (15 %). On `hum`
     the lifting touch was a human's 251 times and the CPU's 37.
  4. **§9.15 risks 1, 2, 4 did not materialise:** 0 park episodes, 0 pressure steps before a lift, 0 lifts over 8 s (max 5.0 s).
  5. **Reported, not gated:** gate hits per kickoff `bot` 0.65 / 0.65 / 0.71, `hum` 1.03 / 0.98 / 1.20 (carried shots now clonk);
     smashes + supers per kickoff in [T, lift + 1 s] `bot` 0.15 / 0.13 / 0.19, `hum` 0.27 / 0.31 / 0.39 (the whistle race adds
     contact); G1 `bot` 7.96 / 8.92 / 11.44 %, `hum` 14.4 / 15.6 / 13.7 %; G0.4 `bot` 9 / 13 / 15, `hum` 19 / 26 / 18 goals.
  6. **CENTER `hum` pace:** 88 goals vs 116 / 101, rally median 8.57 → 10.16 s. Pooled `hum` goals/min is 0.91× (inside the band);
     the CENTER block alone is −24 % with A0r at −13 %. SCRAPHEAP `bot` underside is +0.4 /min on a 1.2 /min base.
- **Escalation (designer's call; nothing re-ruled, nothing built):** the arm misses one bar by one goal and every couch bar passes
  cleanly. Options the data supports: a confirmatory HTF re-run on fresh seeds with the same frozen bars; or HT (safety lift only,
  +3.0 s), whose free-goal path is rarer, now that this batch measured the `bot` touch tail with the rule on (p90 1.44 s, > 3 s 2.6 %
  under HTF; HT's own tail is unmeasured). The CENTER `hum` pace drop needs a look either way. 9.5 art / audio / UI were not built
  (a HIT-badge composite draft exists only in the agent scratchpad).

> **2026-11-21** WK-201c HIT TO OPEN (HTF arm) **NOT SHIPPED** (spec `docs/specs/wk201_kickoff_goals_2026-11-20.md` §9.13.1).
> - Measured (117 runs, build 0ba1be6; HumanSim3 couch on CENTER / BOWL / BOX + L3 bots on 6 courts; A0 / A0r / HTF):
>   F `hum` 3.32 / 4.30 % → 0.00 %, `bot` 3.45 / 3.89 % → 0.53 % (line 0.49 %: FAIL by one goal); lift p50 / p90 `hum` 0.28 / ≤ 1.15 s,
>   `bot` 0.75 / 1.44 s; E 1.07 / 1.21; pooled guardrails all pass; per-block G2 CENTER `hum` and G7 SCRAPHEAP `bot` fail the noise rule.
> - `sports_gate_open_mode` stays 0; HT / HTF stay behind `GB_WK201C`. Next step is the designer's call (§9.13.1 escalation).

#### 9.13.2 Confirmatory A/B result (gameplay-programmer, 2026-11-21; prereg §9.16 b54217d, build `0296e79` = HEAD a7e974a)
- **Ran:** 225 / 225 runs complete, 0 SCRIPT ERRORs, modes as pre-registered, 12:15-16:10. HTF arm: 842 `bot` goals (≥ 700; no
  top-up needed), 446 `hum`. Files: `tools/out/wk/wk201c/` (`summary2.txt`, `summary2.json`, `raw2/`, `harness/` incl. `mkjobs2.py`,
  `jobs2.txt`, `batch2.log`, `wk201c_stats2.py`; `build2/BUILD.txt`).
- **Verdict (9.9 / §9.16, applied verbatim): NOT SHIPPED.**
  - **P2c "≤ 1 kickoff per arm with a lift over 8 s" fails: 2.**
  - One per-block guardrail fails outside the noise rule: G2 HAMMER YARD `bot` goals/min.
  - **P1 now passes:** `bot` 3 / 842, Wilson upper 1.04 %; couch 0 / 446.
  - `sports_gate_open_mode` stays **0**. Neither §9.5 nor §9.10 was built or run.

| Bar | Scope | A0 | A0r | HTF | Line | |
|---|---|---|---|---|---|---|
| P1 F, Wilson 95 % upper | pooled `bot` | 44/938 (6.24 %) | 43/923 (6.22 %) | **3/842 = 0.36 % (upper 1.04 %)** | ≤ 1.5 %, n ≥ 700 | pass |
| P1 F % | pooled `hum` | 5.15 (23/447) | 4.50 (21/467) | **0 / 446** | ≤ 0.65 | pass |
| P1 F goals | `hum` CENTER (10 seeds) / BOWL / BOX | 12 / 4 / 7 | 8 / 6 / 7 | 0 / 0 / 0 | ≤ 1 each | pass |
| P1 lift cause of every F | HTF | | | fallback × 3 | safety / fallback | pass |
| P2a lift p50 (s) | pooled `bot` / `hum` | cf 0.86 / 0.33 | cf 0.88 / 0.33 | 0.75 / 0.33 | ≤ 1.2 / ≤ 0.6 | pass |
| P2b lift p90 (s) | pooled `bot` | cf 3.12 | cf 3.28 | 1.43 | ≤ 3.5 and ≤ 3.42 | pass |
| P2b lift p90 (s) | `hum` CENTER / BOWL / BOX | cf 1.60 / 1.66 / 1.02 | cf 1.63 / 1.77 / 0.71 | 1.11 / 1.07 / 0.90 | ≤ 2.5 and ≤ 1.90 / 1.96 / 1.32 | pass |
| P2c waits > 3 s + tick | pooled `bot`; `hum` blocks | cf 10.9 %; ≤ 1.4 % | cf 11.3 %; ≤ 0.8 % | 1.1 %; 0 / 0 / 0 % | ≤ 15 %; ≤ 5 % | pass |
| **P2c lifts over 8 s** | whole arm | cf 5 (max 27.3 s) | cf 2 (max 14.0 s) | **2 (10.9 s, 10.6 s)** | ≤ 1 | **FAIL** |
| P3 E (p) | pooled `bot` / `hum` | 1.03 (.41) / 1.01 (.49) | 1.04 (.39) / 0.92 (.77) | 0.81 (.97) / 0.93 (.72) | ≤ 1.3, p ≥ .05 | pass |
| G1 rally median (s) | pooled `bot` / `hum` | 10.15 / 8.25 | 10.53 / 7.96 | 11.54 / 8.39 | ≥ 8.00 ≤ 13.15 / ≥ 7.75 ≤ 11.25 | pass |
| G2 goals/min | pooled `bot` / `hum` | 4.26 / 5.59 | 4.20 / 5.84 | 3.83 / 5.58 | 0.85-1.10 × A0 | pass (0.90× / 1.00×) |
| G3 own-goal % | pooled `bot` / `hum` | 19.3 / 25.3 | 21.5 / 25.1 | 18.5 / 26.7 | ≤ 26.5 / ≤ 30.3 | pass |
| G4 restart max (s) | all | 2.671 | 2.671 | 2.667 | ≤ 2.8 | pass |
| G5 pre-lift goals / leak / park | all | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | pass |
| G6 human touches/stage; boost % | pooled `hum` | 22.0; 71.5 | 20.9; 72.6 | 22.4; 72.1 | ≥ 19.8; ± 5 pts | pass |
| G7 CPU stuck; underside /min | pooled `bot` / `hum` | 9.22; 5.97 / 10.08; 11.03 | 9.20; 5.96 / 10.34; 10.93 | 9.23; 5.92 / 9.78; 11.44 | ≤ 1.15 × A0 | pass |
| G8 pressure steps before the lift | all | 0 | 0 | 0 | 0 | pass |
| G2 goals/min, block (10 seeds) | `hum` CENTER | 4.85 | 5.25 | 4.85 | noise rule | pass (the §9.13.1 fail did not repeat) |
| G7 underside /min, block (10 seeds) | `bot` SCRAPHEAP | 1.40 | 1.50 | 1.41 | noise rule | pass (the §9.13.1 fail did not repeat) |
| **G2 goals/min, block** | `bot` HAMMER YARD | 4.56 | 3.97 | **3.53 (−22.5 %)** | noise rule | **FAIL** |

- **Readings (none changes the verdict):**
  1. **Free goals replicate.** All seats: A0 67/1,385 = 4.84 %, A0r 64/1,390 = 4.60 %, HTF 3/1,288 = 0.23 %. Couch: 0 in 446, and
     0 in 774 across both batches. Touch lifts made 0 free goals in 919 (1,445 across both batches). All 3 F came after far-ball
     fallback lifts (HAMMER 86, MINEFIELD 82 and 89).
  2. **Both > 8 s lifts are the dead-ball case the rule cannot cover** (§9.13.0 item 1, §9.15 risk 4, WK-230):
     - `htfbot.box.84` stage 14: the ball sat 273-290 px from a mouth, inside the 600 px doorstep, from the whistle on. An L3 bot
       touched it 10.94 s later (ball speed 63 px/s at the touch).
     - `htfbot.hammer.86` stage 11: the ball crept to 162 px from a mouth. An L3 bot touched it 10.56 s later (41 px/s).
     - Neither logged a park episode (the ball kept creeping at or just above the 60 px/s probe).
     - The controls show the same first-touch tail: A0 5 kickoffs over 8 s (max 27.3 s), A0r 2. HTF ends every far-ball one and
       cannot end a ball inside a doorstep.
  3. **The P2c count bar does not scale with n (missed in §9.16's pre-data check).** "≤ 1 per arm" was set at ≈ 400 `bot` kickoffs.
     This batch was sized to ≈ 880 for P1, which roughly doubles the expected doorstep long waits (≈ 0.5 → ≈ 1.1 per arm), so
     P(≥ 2) rose to ≈ 0.3. §9.16 flagged the risk but did not recompute it at the new n. Lesson filed.
  4. **HAMMER YARD `bot`:** 4.56 → 3.53 goals/min with A0r at 3.97. HTF 127 goals, rally median 13.5 s. It is a different block from
     §9.13.1's two (both clean now, at 10 seeds). On 9 seeds the per-block guardrails keep landing one block outside the noise rule.
  5. **Reported:** gate hits per kickoff `bot` 0.55 / 0.54 / 0.69, `hum` 1.02 / 0.92 / 1.07; smashes + supers in [T, lift + 1 s]
     `bot` 0.10 / 0.09 / 0.23, `hum` 0.31 / 0.34 / 0.38; touch lifts by humans 348 / CPU 40 on `hum`; G0.4 `hum` 25 / 21 / 37.
- **Escalation (designer / director; nothing re-ruled, nothing built):**
  - The rule now replicates its purpose twice (couch free goals 0 / 774, all-seat 0.23-0.28 % vs 3.4-4.8 %). It fails on a bot
    dead-ball tail it can't touch by design, and on one-block goals/min noise.
  - Options the data supports:
    - fix WK-230 (L3 fetches a slow ball near a mouth) and re-run only P2c;
    - re-state P2c as a rate (e.g. ≤ 0.25 % of kickoffs) before any further data;
    - add a doorstep-ball rule (e.g. the gates lift on a far-from-goats check). That would be a new mechanism, needing its own spec.

Ship template (unused: the arm did not ship):

> **2026-11-xx** WK-201c HIT TO OPEN [SHIPPED | NOT SHIPPED] (spec `docs/specs/wk201_kickoff_goals_2026-11-20.md` §9).
> - Rule: Rocketball kickoff gates whistle at 3.5 s and hand the key to the ball (gold halo). The bars lift on the first goat hit at or
>   after the whistle. Far-ball safety at +3.0 s (ball ≥ 600 px from both mouths). No timed lift onto an untouched ball.
> - Retires the WK-131 §4.3 buzzer-beater.
> - Why: all 118 free goals measured (3,397 goals; 201a / 201b) came from timer lifts, and touch lifts made 0.
> - Measured (117 runs; HumanSim3 couch on CENTER / BOWL / BOX + L3 bots on 6 courts; A0 / A0r / HT):
>   - F `hum` x % → x %, `bot` x % → x %;
>   - lift p50 / p90 `hum` x / x s, `bot` x / x s;
>   - E x;
>   - guardrails x.
> - G1 is not gated (≈ the court's open-play rate).
> - Reopen if: the CD or real players don't read the waiting state; couch lift p90 > 2.5 s; any touch-lift F.

### 9.14 Notes for the producer
- **THE BOX `hum` rally median is 6.5 s,** under the 8 s band (B0 6.50 / B0r 6.45). That is court pacing, not the kickoff. HT may add
  0.2-0.5 s, which is not enough on its own. File it as a BOX pacing item if none exists (§7.5 item 7 already flagged it).
- **The headless batch needs slot #4** after WK-164 + WK-218. Phase 0 needs no Godot and can run now.
- **WK-175e (WR in sports)** still carries G1 / E as a guardrail (§3.2). Under HT it should also carry F.

### 9.15 Frozen pre-registration for the 9.8 batch (gameplay-programmer, 2026-11-21; committed BEFORE any batch data)
Applies §9.7-§9.9 with the director's DECISIONS 2026-11-21 "WK-201c PHASE 0 RULINGS". Nothing below changes a bar; where a bar is
risky against its OFF / best case, the risk is written down here, before data, and the bar is still applied as written.

**Build.** Commit object **`0ba1be6`** = HEAD `720cb83` + only the WK-201c hunks (`Tuning.gd` WK-201c block + the `GB_WK201C` env
line, `KickoffGate.gd`, `SportsMode.gd`), made with a temporary index + `git commit-tree`, extracted with `git archive 0ba1be6` to
`tools/out/wk/wk201c/build/proj` (476 tracked files under src/ scenes/ levels/ project.godot hash-verified, 0 mismatches). MCP
autoload stripped, custom user dir, `--gb-port=0`, `--fixed-fps 120`. Every other `GB_*` env arm unset (28 names, `mkjobs.py`).
- **Shared by all three arms (in HEAD, so in the control too):** `wk108b_guard_turn_mult` **2.0** (WK-164b, c9a84fa; 201b ran 3.0) and
  **WR ON in sports** (`wk175_gate_modes` = brawl + sports, WK-175e; 201b ran without it). The 201b B0 / B0r numbers below are
  therefore OFF *stand-ins* from an older build; **the binding comparator is this batch's A0** (and A0r for the noise rule).
- **What the arm does (mode 3, HTF):** at T = 3.5 s ball clock the bars stay down; they lift on the first accepted goat touch with
  ball clock ≥ T − 0.0001 (`lift` = `touch`, `lift_idx` = toucher), or on the first tick from T + 0.75 s where the ball centre is
  ≥ 600 px from BOTH mouth planes along the mouth normal (`fallback` before T + 3.0 s, `safety` from it). No gate-local timer lift.
  `gates_open_in()` reports the whistle tick all stage (keeper window = A0). Not in the measured build (9.5, after a pass only):
  key halo, HIT glyph, play-on whistle, lift hit-stop, rule-row copy. In the build the lead gate plays the double whistle at the lift.
- **Smoke before freezing (not data):** 90 s HTF BOWL `bot` seed 7 and A0 BOX `hum` seed 7, 0 script errors; HTF logged
  fallback lifts at 4.250 s, touch lifts with the right `lift_idx`, and one 7.8 s doorstep wait.

**Arms, seeds, n (117 runs, 240 s combat each, goal cap 999, wall 800, timeout 900, `run_jobs.sh -P 2`).**

| Arm | Env | Mode | `bot` (L3 × 4, 2v2; CENTER, BOWL, BOX, HAMMER, MINEFIELD, SCRAPHEAP) | `hum` (3 HumanSim3 + CPU L2; CENTER, BOWL, BOX) | Runs |
|---|---|---|---|---|---|
| **A0** control | `GB_WK201C=0` | 0 | seeds 61-64 | seeds 61-65 | 39 |
| **HTF** | `GB_WK201C=htf` | 3 | seeds 61-64 (seed-matched to A0) | seeds 61-65 | 39 |
| **A0r** repeat control | `GB_WK201C=0` | 0 | seeds 71-74 | seeds 71-75 | 39 |

Order: A0 / HTF interleaved per seed and court; A0r last. Expected ≈ 400 `bot` and ≈ 420 `hum` goals per arm. Every run's meta must
show `sports_gate_open_mode` 0 (A0, A0r) or 3 (HTF); a run that doesn't, or is incomplete, is reported and excluded, not re-rolled.
Stats: `tools/out/wk/wk201c/harness/wk201c_stats.py` (written and dry-run on the smoke files before the batch).

**Definitions.** open = `gates_open_t` (HTF: the lift). F = a goal with 0 ≤ ball_t − open ≤ 1.0 and no accepted touch in
[open − ½ tick, ball_t]. Lift delay = open − 3.5, over ALL kickoffs, Kaplan-Meier (a stage cut by the time box before its lift is
censored at its end); p50 / p90 = first event time with S ≤ 0.5 / 0.1. A0 cf = Phase 0 0.1's first-touch-after-T delay on this batch's
A0 runs (same KM and censoring). Long wait = lift delay > 3.0 s + 1/120 s (ruling 4), as KM S(3.0 + 1 tick). E = h0 / h_ref with the
0-1 s bins summed over the blocks pooled. Goals deduped on `last_goal.count`.

**Primary bars (all must pass to ship; 9.9 rule 1).**

| # | Bar | Scope | OFF (201b B0 / B0r stand-in; Phase 0 cf) | Best case (pre-data) | Line |
|---|---|---|---|---|---|
| P1 | F % of goals | pooled `bot`; pooled `hum` | `bot` 2.3 / 3.7 %; `hum` 6.0 / 4.2 % | Phase 0.3: `bot` 0.19 %, `hum` 0.35 % | **`bot` ≤ 0.49 %, `hum` ≤ 0.65 %** (ruling 2) |
| P1 | F goals per `hum` block | CENTER, BOWL, BOX `hum` | BOX 8.6 / 6.0 %, CENTER 5.9 / 4.3, BOWL 2.2 / 2.1 % | ≈ 0.5 F per block | **≤ 1** |
| P1 | lift cause of every F goal | HTF arm | n/a | all non-touch | **`safety` or `fallback`** (a touch-lift F is a bug: 9.9 rule 3) |
| P2a | lift p50 | pooled `hum` / `bot` | 0 (timed); cf `hum` 0.33, `bot` 0.89-0.90 s | ≤ cf | **`hum` ≤ 0.6 s; `bot` ≤ 1.2 s** |
| P2b | lift p90 | each `hum` block; pooled `bot` | 0 (timed); cf `hum` 1.59 / 1.56 / 0.86, `bot` 3.20-3.33 s | ≤ cf (far balls trimmed at +0.75) | **`hum` ≤ 2.5 s per block; `bot` ≤ 3.5 s; AND ≤ this batch's A0 cf p90 + 0.3 s (same scope)** |
| P2c | long waits (> 3.0 s + 1 tick) | each `hum` block; pooled `bot` | 0 (timed); cf `hum` 0-1.0 %, `bot` 11.1-11.6 % | `bot` well under cf | **`hum` ≤ 5 % per block; `bot` ≤ 15 %** |
| P2c | kickoffs with lift delay > 8 s | whole HTF arm (all 39 runs) | cf: 12 / 1,622 `bot` kickoffs (≈ 3 per arm) | only doorstep-parked balls (2 of the 12) | **≤ 1** (ruling 3) |
| P3 | gate excess E | pooled `hum` / `bot` | `hum` 0.56-1.11; `bot` 0.37-1.27 per block | ≈ 1.0 | **≤ 1.3 and one-sided Poisson p ≥ 0.05** |

**Guardrails (binding pooled per seat type; per block reported, and a per-block fail counts only if |HTF − A0| > |A0r − A0|).**

| # | Guardrail | OFF (201b B0 / B0r stand-in) | Line (vs THIS batch's A0) |
|---|---|---|---|
| G1 | rally median | `hum` CENTER 7.93 / 8.21, BOWL 8.66 / 7.79, BOX 6.50 / 6.45 s; `bot` 7.5-14.6 s | ≥ min(8.0, A0 − 0.5) and ≤ A0 + 3.0 |
| G2 | goals/min | `hum` 6.63 / 6.38; `bot` 3.95 / 4.06 | 0.85-1.10 × A0 |
| G3 | own-goal share | `hum` ≈ 28.9 / 25.5 %; `bot` ≈ 19.8 / 20.3 % | ≤ max(A0, A0r) + 5 pts |
| G4 | goal → GO restart, max | 2.667 / 2.671 s | ≤ 2.8 s |
| G5 | goals before the lift / leak ticks / park episodes (> 0.5 s under 60 px/s) before the lift | 0 / 0 / 0 | 0 / 0 / 0 |
| G6 | `hum`: human touches per stage; human boost share | touches 17.3 / 19.9 / 21.9; boost 71.3 / 70.5 / 82.0 % | ≥ 0.9 × A0; A0 ± 5 pts |
| G7 | CPU stuck / min, underside / min | B0r vs B0 reaches 1.17× / 1.28× | ≤ 1.15 × A0 |
| G8 | pressure-net steps (warn / step 1 / step 2) before the lift | 0 | 0 |
| G9 | Dropshot untouched | n/a | Dropshot BEACH to 5 with **`GB_WK201C=htf`** (the arm): 0 gate nodes, no WK-201c keys in `kickoff_stats`, clean MATCH_END, 0 script errors; plus one HTF soccer match to the default goal target ending cleanly |

**WK-236 note (2026-11-21, gameplay-programmer, written while this batch runs; G7's line is unchanged, and no harness file was
touched).** G7 reads `round_stats.motion_health.stuck_episodes` (`wk201c_stats.py`). That counter resets on GO and is snapshotted on
STAGE_END entry, so it never counts goats frozen in their kickoff slots or in the goal freeze. WK-164b OFF check: 0 locked episodes
of 2346 `bot`, 1000 `hum` CPU, and 1107 `ds`. **Corrected OFF = uncorrected:** WK-164b OFF `bot` 9.16, `hum` CPU 10.42 per CPU-min
(CENTER 8.22 / BOWL 7.91 / BOX 15.13). The 201b stand-ins in the table are unaffected, and so is A0. Under HTF, the goats between GO
and the lift are live and unfrozen, so they count, as they do in A0. That is behaviour, not a rig artifact.

Reported, not gated: G1 (goals ≤ 1 s after the lift) next to h_ref; G0.4; touch lifts by a human vs a CPU seat; gate hits per kickoff;
smashes + supers per kickoff in [T, lift + 1 s] (A0: [T, open + 1 s]); safety / fallback counts and their F; park episodes split
near a mouth (< 200 px of a mouth plane) vs elsewhere; everything per block; the same bars run on A0r vs A0 as a sanity row.

**Bars checked against OFF and the best case before data (lesson WK-189). Risks written down now; every bar is applied as written.**
1. **G5's park clause is not 0 by construction under HTF.** OFF is 0 because A0's gated window ends at 3.5 s. §9.12 rules that a ball
   resting on a waiting gate stays in play, and untouched dead balls exist (Phase 0 long waits; WK-230). A far dead ball lifts at
   +0.75 s, so only a ball that stops inside a doorstep, or stops by T + 0.25 s, can log one. B2 (waits ≤ 0.75 s) logged 0 in 834
   kickoffs. Estimate: 0-3 episodes per arm. If G5 fails on park episodes only, that is a G5 fail (9.9 rule 4), reported with the
   near-mouth split for the designer; no re-rule after data.
2. **G8 lost its defence in depth.** §9.3 makes `gates_open_in()` report the whistle, and PressureNets reads it as "gates open" from
   T, so pressure is no longer held for a waiting gate. The warning starts at 27 s of ball clock, so a breach needs a ≥ 23.5 s wait;
   the recorder logs every pressure step time against the lift.
3. **P1 is thin.** `hum`: ≈ 420 goals allows ≤ 2 F; expected 1.5 at the 0.35 % ceiling, P(≥ 3) ≈ 0.18. `bot`: 0.49 % allows ≤ 1 F
   below 409 goals and ≤ 2 from 409; expected 0.76, P(≥ 2) ≈ 0.18. The ceiling is also not a strict bound (§9.13.0 item 2).
4. **P2c "≤ 1 kickoff over 8 s"** rides on doorstep-parked balls (2 of the 12 control long waits). The smoke already showed a 7.8 s
   doorstep wait on BOWL `bot`.

**Decision (9.9, applied verbatim):** ship HTF (default `sports_gate_open_mode` 3) only if every primary bar above passes in every
listed scope (this includes BOWL `hum` and BOX `hum` for P1 / P2b / P2c, and also CENTER `hum`), every pooled guardrail passes, and
no per-block guardrail fails outside the noise rule. A touch-lift F goal = a bug (rule 3: fix, re-run). Any other fail: keep mode 0,
mark WK-201c tried, record here (rules 2 / 4). On a pass: 9.5 art / audio / UI, then the 9.10 rendered Accept, then flip the default.

### 9.16 Frozen pre-registration: WK-201c CONFIRMATORY batch (gameplay-programmer, 2026-11-21; committed BEFORE any batch data)
Source: DECISIONS 2026-11-21 "WK-201c NOT SHIPPED; CONFIRMATORY RUN PRE-REGISTERED" (f3f4bc9; P1 `bot` line amended pre-data to 1.5 %
in 787a2a5). §9.13.1's batch stands as read (not re-ruled). This batch tests the same HTF arm on fresh seeds. Everything not named
below is §9.15 verbatim: definitions, P2a / P2b / P2c (incl. ≤ 1 lift over 8 s), P3, G1-G9, the noise rule, the 9.9 decision rule.

**Build.** Commit object **`0296e79`** = the tree of HEAD **`a7e974a`** exactly (temporary index → `git commit-tree` → `git archive`
to `tools/out/wk/wk201c/build2/proj`; 476 tracked files under src/ scenes/ levels/ project.godot hash-verified, 0 mismatches). The
HT / HTF code has been in HEAD behind `GB_WK201C` since 09cd1fb, so no hunks were added. The class cache was copied from the main
repo and checked to list all 49 `class_name` scripts. (An editor re-import on the copy crashed in a font re-import; the batch
does not depend on it, and the 60 s smokes below ran clean.) MCP autoload stripped, custom user dir, `--gb-port=0`, `--fixed-fps 120`.
Every other `GB_*` arm unset (30 names in `mkjobs2.py`, incl. the new `GB_WK205`, `GB_MUSIC`).
- **Shared by all three arms (in HEAD):** everything §9.15 listed (`wk108b_guard_turn_mult` 2.0, WR on in sports), plus whatever
  has landed in HEAD since 720cb83 (e.g. WK-205b's chaser exemption, switch OFF). The control and the arm share all of it.
- **Smoke (not data):** 60 s HTF CENTER `bot` and A0 CENTER `hum` on this build, 0 SCRIPT ERRORs, modes 3 / 0 as set.

**Arms, seeds, n: 225 runs** (240 s combat, goal cap 999, wall 800, timeout 900, `run_jobs.sh -P 2`, ≈ 3.8 h). All seeds are fresh:
used before were 7, 21-26, 31-33, 41-45, 51-55, 61-65, 71-75 and 99 (a smoke).

| Seats / court | A0 and HTF (seed-matched, interleaved) | A0r (last) | Runs per arm |
|---|---|---|---|
| `bot` CENTER, BOWL, BOX, HAMMER YARD, MINEFIELD | 81-89 | 101-109 | 9 each = 45 |
| `bot` THE SCRAPHEAP | 81-90 | 101-110 | 10 |
| `hum` CENTER PITCH | 81-90 | 101-110 | 10 |
| `hum` THE BOWL, THE BOX | 81-85 | 101-105 | 5 each = 10 |

- **Per arm:** 55 `bot` + 20 `hum` = 75 runs. Expected HTF `bot` goals ≈ 860 (from §9.13.1's per-run rates). The 10-seed blocks are
  the two the director named: CENTER `hum` (G2) and SCRAPHEAP `bot` (G7 underside).
- **Top-up rule (decided by the goal count alone, never by an outcome):** if the HTF arm ends below 700 `bot` goals, add seed 90
  (A0r 110) on the five 9-seed `bot` courts for all three arms, then seed 91 / 111 on all six, and so on until it has ≥ 700.
- A run that is incomplete or shows the wrong mode is reported and excluded, not re-rolled.
- Stats: `tools/out/wk/wk201c/harness/wk201c_stats2.py` = `wk201c_stats.py` with the P1 `bot` change below (dry-run on the smoke).

**Changed bars (from the DECISIONS entry); all others as §9.15.**

| # | Bar | Scope | OFF (§9.13.1 A0 / A0r) | Best case | Line |
|---|---|---|---|---|---|
| P1 | free goals F, **Wilson 95 % upper bound** of F / goals | pooled `bot`, HTF arm | 13/377 (upper 5.8 %) / 17/437 (upper 6.2 %) | §9.13.1 HTF all seats 0.28 % | **upper ≤ 1.5 % AND ≥ 700 `bot` goals** |
| P1 | F % (unchanged) | pooled `hum` | 3.32 / 4.30 % | 0 / 328 | ≤ 0.65 % |
| P1 | F goals per `hum` block (unchanged) | CENTER (10 seeds), BOWL, BOX | 5 / 4 / 3 per 5 seeds | 0 | ≤ 1 each |
| P1 | lift cause of every F goal (unchanged) | HTF arm | | | `safety` or `fallback` |
| G2 | goals/min per block, noise rule as written | `hum` CENTER, 10 seeds | 5.80 / 5.05 (5 seeds) | ≈ A0 | fail counts only if outside 0.85-1.10 × A0 AND |HTF − A0| > |A0r − A0| |
| G7 | CPU underside / min per block, noise rule as written | `bot` SCRAPHEAP, 10 seeds | 1.17 / 1.38 (4 seeds) | ≈ A0 | fail counts only if > 1.15 × A0 AND |HTF − A0| > |A0r − A0| |

**The P1 `bot` line at integer granularity (lesson b4b48b8), computed before data:**

| HTF `bot` goals | Largest F that passes (Wilson upper) | P(fail) at 0.28 % | P(fail) at 0.53 % (§9.13.1's `bot` rate) |
|---|---|---|---|
| 700 | 4 (1.46 %) | 0.049 | 0.32 |
| 750 | 4 (1.36 %) | 0.062 | 0.37 |
| 800 | 5 (1.45 %) | 0.027 | 0.25 |
| 850 | 5 (1.37 %) | 0.034 | 0.30 |

- The OFF arms fail this line by a wide margin (upper ≈ 5 % at 3.45 %).
- **Risk, written down now:** if HTF's true `bot` rate is §9.13.1's 0.53 % rather than the all-seat 0.28 %, the chance of failing is
  25-37 %. The `bot`-only measurement has 2 events, so the true `bot` rate isn't known better than that.
- **Couch P1 per block:** CENTER now has 10 seeds (≈ 176 HTF goals) under the same ≤ 1 F line. §9.13.1 measured 0 F in 328 couch
  goals, so the per-block risk is small, but it does grow with n.

**Decision (9.9, applied verbatim):**
- **Ship HTF** (default `sports_gate_open_mode` 3) only if every primary bar passes in every scope, every pooled guardrail passes, and
  no per-block guardrail fails outside the noise rule. Then build 9.5 (art, audio, UI), run 9.10 (rendered Accept, port 9101), flip
  the default, and write the DECISIONS entry.
- **Any fail:** mode stays 0; the result is recorded in §9.13.

### 9.17 WK-201c v3: pre-data check at the actual n. BATCH HELD for a ruling (gameplay-programmer, 2026-11-21; no v3 data exists)
Source: DECISIONS 2026-11-21 "WK-201c SECOND MISS - NO SHIP; PATH TO A THIRD RUN" (5fb6451). That entry freezes two rule changes:
- P2c becomes a RATE: HTF lifts over 8 s must be ≤ the control arms' first-touch rate over 8 s.
- A single-court guardrail fails only if the same court fails the noise rule in batch 3 AND in the pooled batches 2 + 3.
All other bars stay as §9.16. The director also asked for every bar's OFF value and chance-fail to be re-derived at the actual n
before running (WEEKEND_LESSONS). **This was done, and the result is that the frozen bars fail HTF ≈ 88 % of the time even if HTF
behaves exactly as measured. The batch was NOT run;** this section is the evidence for a ruling.

**Planned batch (ready to start on a ruling; nothing run):**
- Build: **`33de0a5`** = the tree of HEAD `b85317e` exactly (temporary index → `git commit-tree` → `git archive`; D:
  `tools/out/wk/wk201c/build3/proj`; 484 files hash-verified, 0 mismatches; the class cache lists all 49 `class_name` scripts).
  HT / HTF are behind `GB_WK201C`; WK-230 is in HEAD with its switch OFF (b85317e), so bots are unchanged.
- Layout: as §9.16 (225 runs: per arm 55 `bot` + 20 `hum`; 10 seeds on CENTER `hum` and SCRAPHEAP `bot`, 9 on the other 5 `bot`
  courts, 5 on BOWL / BOX `hum`).
- Fresh seeds: A0 / HTF 121-130, A0r 141-150 (used before: 7, 21-26, 31-33, 41-45, 51-55, 61-65, 71-75, 81-90, 99, 101-110).
- Stats: `harness/wk201c_stats3.py` implements both new rules. On batch 2 standing in for batch 3 it reproduces §9.13.2, with P2c
  now passing as a rate (0.149 % vs 0.243 %).

**Method (`harness/wk201c_v3_chancefail.py`, 300 draws per run, three runs with seeds 11 / 12 / 21):**
- A simulated batch 3 in the v3 layout, resampled run by run (with replacement) per seat type and court.
- The control arms (A0 and A0r, drawn independently) come from batches 1 + 2's control runs. The HTF arm comes from batches 1 + 2's
  HTF runs, so the best case is HTF as measured.
- Batch 2 stays the real batch 2 for the cross-batch rule.
- A null arm (a control draw in the HTF slot) shows each bar's false-alarm rate.
- Caveat: when batch 2's runs are drawn into batch 3, the cross-batch rule is correlated. A batch-1-only source avoids that
  correlation and gives the same picture (any-fail 0.95).

| Fail class (binding) | HTF as measured (b1 + b2 source) | Null arm (control in the HTF slot) | HTF, b1-only source |
|---|---|---|---|
| **Any binding bar** | **0.88** (0.85 on a second seed) | 1.00 (P1 rejects OFF every time: correct) | 0.95 |
| Primary bars | **0.34** | 1.00 | |
| - P1 `bot` Wilson upper ≤ 1.5 % | 0.15-0.19 (pooled measured `bot` rate 5 / 1,218 = 0.41 %) | 1.00 | 0.30 |
| - P2c lift-over-8 s rate ≤ control | 0.11-0.13 | 0 | 0 |
| - P3 E | `hum` 0.07-0.08, `bot` ≤ 0.003 | ≤ 0.05 | `bot` 0.60 (batch 1's E was 1.21) |
| Pooled guardrails | 0.05 | 0.15 | |
| **Single-court guardrails (cross-batch rule)** | **0.82** | 0.20 | |
| - G2 goals/min, HAMMER YARD `bot` | **0.51-0.54** | 0.02 | 0.38 |
| - G2 goals/min, SCRAPHEAP `bot` | 0.26-0.33 | 0 | 0.24 |
| - G3 own %, BOWL `hum` | 0.21-0.24 | 0.02 | 0.11 |
| - G1 rally median, HAMMER YARD `bot` | 0.15-0.16 | 0 | 0.24 |
| - G7 underside, BOWL `hum` | 0.10-0.12 | 0.06 | 0.04 |

**Why the single-court guardrails fail: a real cost on the long `bot` courts, not seed noise.**

| Block | A0 b1 / b2 | A0r b1 / b2 | HTF b1 / b2 | Pooled HTF ÷ pooled A0 (A0r) |
|---|---|---|---|---|
| HAMMER YARD `bot` goals/min | 3.50 / 4.56 | 4.19 / 3.97 | **3.31 / 3.53** | **0.82× (0.86×)** |
| THE SCRAPHEAP `bot` goals/min | 3.75 / 3.93 | 4.00 / 3.93 | **3.44 / 3.40** | **0.88× (0.86×)** |

- HTF is under every control block in both batches on these two courts.
- This is the wait the rule adds: the `bot` lift median is 0.75 s (the far-ball fallback), on courts where L3 bots reach the ball slowly.
- G2's 0.85× line sits on that effect, so more seeds sharpen the fail instead of clearing it.
- Pooled over all `bot` courts, HTF goals/min is 0.90-1.00×, inside the line.

**Ruling needed (director / designer). Nothing has been re-ruled here.** Options the numbers support:
- (a) **Run as frozen anyway:** ≈ 0.85-0.95 chance-fail at the best case.
- (b) **Treat the long-court goals/min cost as the price of the rule** (re-state G2 / G1 per block before data, e.g. against the
  pooled `bot` rate, or ≥ 0.80×); primary chance-fail then ≈ 0.34.
- (c) **Fix the cost first:** e.g. bots press the ball after the whistle (`gates_open_in()` currently tells them the gates are open
  from T), or HTF's fallback earlier than 0.75 s on far balls. Either is a new spec or arm.
- In any case P1 `bot` (0.15-0.30) and P2c (0.11-0.13) stay material. Two thirds of the measured `bot` free goals came from batch 1's
  one BOWL run.
