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
