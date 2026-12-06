# WK-112 design call: sports hazards (2026-12-07, game-designer)

**Ruling: NARROW.** The mode-wide premise ("hazards should knock and stun, not kill, in sports") is **false** and is struck.
What is left is a level-data check on the two hazard courts with no play evidence on HEAD: **THE SCRAPHEAP** (the SP-10 source) and
**HAMMER YARD**. The check has pre-set bars and a fix ladder that uses level JSON only. **WK-114 ships alone and does not wait on this.**
Suggested re-size: **P3 / S** (opt-in tier 3-5 courts, stale evidence).

## Why the mode-wide change is struck

1. **A sports KO is a Rocket League demolition, not a "death".** The goat respawns after 1.0 s (`respawn_delay`, 99 lives) on its own
   half (`SportsMode.respawn_position`). That is a sent-home penalty with a punchline (`ko_boom`). It fits Pillar 4 (death cheap and
   funny, under 2 s to the next action). SP-10's "nobody dies mode" framing came from a code comment, not from how the mode plays.
2. **Stun is the worse feel.** A stunned goat is a limp body in the rally: no input, still colliding with the ball and other goats. That
   breaks Pillar 2 (motion you choose) and Pillar 5 (readability: is that goat in play or not?). A 1 s off-and-home is cleaner to read.
3. **Kills are where SUPER-SMASH has stakes in sports.** On MINEFIELD, **12 of 26** mine KOs were credited to a **rival** through the
   ring-out window, 4 to a teammate and 10 to nobody (`tools/out/cd13/data/mf.json` round_stats.kills). Smashing a rival into a mine is the
   Pillar 3 emergent comedy the court is built for. Stun would delete that payoff. (Caveat: credit only means a touch within 6 s, not proven
   intent.)
4. **The direct play evidence says SHIP.** CD13's MINEFIELD was BLUE 6-4, median point **14.9 s**, 1/10 points <= 4 s, "long, chaotic
   rallies", and "one more round: yes". It also says MINEFIELD's mine chaos is why its identical kickoff goes unnoticed (CD13 kickoff
   sameness). CD11 and CD12 played no sports hazard court, so they add nothing.
5. **SP-10's other asks are already true or have a lever.** Chaos courts are already opt-in: the `chaos_night` rotate set, tiers 3-5,
   `default_court` center_pitch, `calm_ladder`. If one bomb is too much, `Bomb.knockback_only` already exists as a per-bomb JSON flag,
   so no `SportsMode` seam is needed. Brawl stays untouched by construction.
6. **CRUSHER's 6/8 own goals are a geometry symptom, not a lethality one.** They are out of WK-112. CD13's calm-court own-goal baseline is
   3-4 / 10, and most of those were HumanSim's. File a CRUSHER item only if a measured match shows >= 6/10 own goals.

## Retired bar and the new calibration

SP-10's "dead fraction < 3 % per player" would **fail MINEFIELD**, a SHIP court, so that bar is miscalibrated. MINEFIELD in CD13
(168.0 s of combat clock, 26 KOs, 1.0 s respawn) becomes the reference:

| MINEFIELD CD13 reference | Value |
|---|---|
| Dead fraction per player (KOs x 1.0 s / combat s) | P1 5.4 %, P2 4.2 %, MOPE 4.2 %, IMP 1.8 %, mean 3.9 % |
| Hazard KO rate | 9.3 per minute (whole court) |
| Kickoffs with a hazard KO **before the first ball touch** | 1 / 10 (stage 7: 2 goats at 1.33 s and 1.64 s; first touch 1.73 s) |
| Kickoffs with any hazard KO in the first 4 s | 6 / 10 (10 of 26 KOs). After-touch scramble deaths, which read as chaos, not as a cheap goal |
| Points <= 3.0 s | 1 / 10 (1.77 s, no KO involved) |
| Rival-credited share of hazard KOs | 46 % |

**MINEFIELD is exempt and frozen.** Its lower-lane proximity mines (y 900, trigger 190 px from the y 766 lane) sit near a kickoff line,
and CD13 enjoyed the result. Do not move them.

## The narrowed item: WK-112 (rest), SCRAPHEAP + HAMMER YARD kill-density check

**Why these two.** SCRAPHEAP runs 4 timer fuse bombs on a 2.6-3.0 s recur, plus the hammer. Its mid pair at (1180, 640) / (1620, 640) sits
about 15 px off the upper 2v2 kickoff lane (y 654), and its kill radius of 150 crosses the lane. That is the literal "bomb on the kickoff
line". The SP-10 numbers were 12 KOs in 30 s (about 24 per minute) and dead time of 4-18 %. HAMMER YARD sweeps through the kickoff ball
spot by design and has never been measured in sports. WK-114 is about to open it to sports-first couches.

**Measure (qa-playtester, rendered, one port, about 20 min).** Use the CD13 MINEFIELD method so the numbers compare: 2v2, two HumanSim pads +
two CPUs, full match to 6, the CD13 probes (`tools/out/cd13/data/HumanSim5g.gd`, `KickProbe.gd`, `TouchProbe.gd`). Read
`round_stats.kills` and `length_s`. Run one match each on THE SCRAPHEAP and HAMMER YARD.

**Pass bars (set before data; "court" = all 4 goats):**
1. Dead fraction: mean <= **6 %**, worst player <= **8 %**. That allows about 1.5x MINEFIELD for a tier-5 "pure chaos" court, which
   works out to no more than one death per 12-17 s per goat, under one per point at MINEFIELD's median.
2. Hazard KO rate <= **14 per minute** (1.5x MINEFIELD; SP-10's SCRAPHEAP was about 24).
3. Kickoffs with a hazard KO before the first ball touch: <= **2 / 10** (MINEFIELD 1/10). This is the "you never got to play the
   kickoff" check.
4. Points <= 3.0 s: <= **1 / 10**, and **0** of them preceded by a hazard KO (the SP-10 "goal 1.5 s after GO among bombs" symptom).
5. Median point length >= **8 s**, so chaos adds to rallies instead of ending them (MINEFIELD 14.9, THE BOX 4.2 = known FIX).
6. Rival-credited share of hazard KOs >= **30 %** (MINEFIELD 46 %). Below that, the hazards are killing on their own clock instead of
   amplifying smashes.

**Both courts pass:** close WK-112 with the numbers. No build.

**A court fails:** the level-designer edits only `levels/sports/<court>.json`, rungs in this order, re-running the same match after each:
1. **Off the kickoff lines.** No kill radius may come within 60 px (one goat radius plus margin) of the straight segment from any
   `slots_2v2` / `slots_1v1` point to the kickoff ball spot. Keep each mine pair mirrored and keep the blast reach >= 300 px clear of the
   goal mouths (SYM-3 / SYM-4 in the court's design_intent).
2. **Later first blast.** Any fuse bomb whose kill radius reaches within 400 px of the ball spot: `arm_delay + fuse_s` >= **3.0 s**
   (MINEFIELD's centre fuse is 3.3 s).
3. **Slower heartbeat.** SCRAPHEAP `recur` 2.6 / 3.0 -> >= **4.0 s** (MINEFIELD's fuse cadence).
4. **Last resort, one pair only:** `knockback_only: true`. That keeps the punt comedy and drops that pair's kill. Never on every bomb of a
   court, or the court stops being a hazard court.
For HAMMER YARD the rungs are the hammer's `period_s` / `dwell_frac`, never removing the lethal head.

**Regression checks on any fix:** the diff touches only `levels/sports/the_scrapheap.json` and/or `hammer_yard.json`. MINEFIELD and every
Brawl level are byte-identical. No `SportsMode`, `Bomb.gd` or `SpinningHammer.gd` change. The fixed court still shows >= 1 hazard ball punt
leading to a touch within 2 s in the match (the chaos is still there).

## Core verbs exercised

- **SUPER-SMASH:** rival-into-hazard KOs (bar 6).
- **FLY / BOUNCE:** reading the telegraph rings in flight (bars 1-3).
- **Fantasy-fit:** a first-time couch should laugh at a mine KO and be back in the rally within 1 s, not spectate it (bars 1 and 3).

---

## § Ladder exhausted ruling (2026-12-07)

Inputs: `tools/out/wk/WK-112/LADDER.md` (seeds 11201-11208, scorer md5 unchanged), DECISIONS 2026-12-07 "WK-112 LADDER EXHAUSTED",
BACKLOG WK-273.

**Short version:**
- The bars are not the problem. The hammer is: it is lethal while it sits parked at an apex, and every kickoff starts it on BLUE's side.
- Fix the fairness first (WK-273). Then try one different hammer on HAMMER YARD (lethal only while it swings, held cocked at kickoff),
  and test it once.
- **THE SCRAPHEAP comes out of the court list now.** It gets one re-entry test, and only after HAMMER YARD's new hammer passes.
- If HAMMER YARD fails that one test, it comes out too. No more rungs.

### Reading the ladder (what the data says, not new bars)

- **The parked apex is the lethal surface that period_s made worse.** HAMMER YARD, hammer KOs at the moment the head sat parked at an
  apex:
  - QA baseline: 8 / 36.
  - H1: **15 / 26**. Stretching the period to 7.2 s stretched each park from 1.17 s to 1.87 s.
  - H2: 10 / 41. A shorter dwell moved the kills onto the sweep instead.

  A motionless mallet that kills on touch is the least readable and least funny kill in the game. The joke is getting **whacked**, not
  brushing a resting object. Pillar 2 already gives the rule: every surface **bounces** or kills. A resting mallet should bounce.
- **The kickoff pose is accidental and one-sided.** The level is rebuilt each kickoff and the hammer clock reads 1.45 s at every GO.
  That is the stage intro plus the countdown, not a designed value. So:
  - The head is parked at the BLUE apex when GO happens.
  - Its first sweep then runs BLUE -> RED through the ball spot (GO + 1.34 s), toward the goal RED defends (`GoalZone`: team 0
    defends left).
  - So the pose costs BLUE its upper goat but serves the ball at RED's net. Its net direction is unknown. BLUE won **6 of 8** ladder
    matches despite taking more KOs (mixed rungs, small n). That is a hint, not a finding.
- **B2 is not an independent bar.** With 4 goats and a 1.0 s respawn, dead-mean = KO/min / 240, so 14 / min = 5.8 % dead-mean.
  H1's 17.48 / min is exactly its 7.28 %. Every B2 fail was a B1 fail counted twice.

### 1. WK-273 fairness fix: mirror the hammer's GO pose every kickoff (alternate by kickoff index)

**The rule.** On sports courts, a hammer whose pivot is on the centre axis (x = court centre, `base_deg` 0) has its GO pose mirrored
each kickoff:
- Kickoff k (0-based `stage_index`) uses phase `p0 + 0.5 * (k mod 2)`.
- The shaped oscillator is exactly antisymmetric under a half-period shift (`_osc(u + 0.5) = -_osc(u)`, since both dwells are equal).
  So that half-period shift is an exact mirror about x = 1400 in both position and velocity, including the direction of the first
  ball whack.
- Kickoff 0 keeps today's pose. REMATCH restarts at k = 0.
- The mechanism (`phase` set per stage by the mode, or a loader hook) is the programmer's call. Brawl must not run it.

**Why not the other options:**
- **A single `phase` value:** it only picks a different fixed pose. No pose is mirror-symmetric in both position and velocity, except
  the head hanging dead centre on the ball spot, and that is worse.
- **Alternating by the conceding team:** the pose's net value is unknown (see above). Tying it to the score makes an unfairness
  correlate with who is losing, either a pile-on or a rubber band, and both are invisible to players.
- **Alternating by index is serve rotation:** neutral, deterministic, and the convention every net sport uses. As a bonus, the kickoff
  tableau now alternates sides, which works against kickoff sameness (CD13).

**Edge cases:**
- 1v1: same rule.
- A court with two hammers, or an off-axis hammer: not covered. The mode must leave it untouched and log a warning; a mirror needs a
  partner.
- The pre-combat hammer still sweeps and stays non-lethal, as today.

**Acceptance (all must pass; M1-M3 are deterministic evals, so no seed is needed):**
- **M1, mirror at GO.** HAMMER YARD, 2v2, 6 consecutive kickoffs. At the `combat_started` frame, log the head centre, the head
  velocity and `_osc`. For every k >= 1:
  - head x(k) = 2800 - head x(k-1), within 2 px;
  - head y(k) = head y(k-1), within 2 px;
  - vx(k) = -vx(k-1) and vy(k) = vy(k-1), within 5 % or 5 px/s;
  - `_osc(k)` = -`_osc(k-1)`, within 0.01.
- **M2, balance.** In any match, the number of BLUE-side GO poses minus the number of RED-side GO poses is between -1 and 1.
  REMATCH starts at k = 0 (eval after one REMATCH).
- **M3, Brawl untouched.**
  - One Brawl hammer arena (Hammer and Swing): the head position at GO over 3 stages is identical to the pre-change build, within
    0.5 px.
  - `git diff` shows no level JSON change.
- **M4, outcome sanity (rendered).** 2 matches per court on fresh seeds. Start at **11209**; grep `tools/out/**/jobs*.txt` / `PREREG*`
  first and skip any seed already used. Same rig and scorer as LADDER.md. Pooled over both matches:
  - The team share of hazard KOs is within **35-65 %** (the old matches were 64 / 58 / 59 % BLUE).
  - Of the KOs before GO + 0.8 s: if there are >= 4, neither team has more than **75 %** (today: 15 / 15 BLUE).

  M4 also produces the post-fairness bar baseline (B1-B6 below) for HAMMER YARD.

### 2. Hammer lethality: a different hammer, not a slower one or a softer bar

**Bars: unchanged in level, tightened in method (prospective; applies from the first run after this ruling).**
- **B1** (dead mean <= 6 %, worst <= 8 %): unchanged.
  - First-principles check: HAMMER YARD is tier 3, the same tier as MINEFIELD (3.9 % mean), and B1 already allows 1.5x that.
  - A hammer court is not exempt. A goat out of the rally once every 12-17 s is the most the sports fantasy (moving the ball) can carry,
    whatever is doing the killing.
- **B2:** reported, not scored (it is B1-mean x 240; see above).
- **B3** (<= 20 % of kickoffs with a hazard KO before the first touch): unchanged.
- **B4, restated to its stated purpose (stricter on hazards).** **0** points <= 3.0 s in which a hazard KO **or a hazard ball contact**
  (whack or punt) happened before the goal.
  - Hazard-free quick points are reported, not scored. They are a court-length matter (THE BOX, WK-249).
  - This answers the rate-vs-count ambiguity the level designer flagged: the old "<= 1/10" was ambiguous at n = 8-9.
  - It does **not** retro-pass H1. H1 is not re-scored.
- **B5** (median point >= 8 s) and **B6** (rival-credited >= 30 %): unchanged.
- **Method:** every measured state is **2 matches on 2 fresh seeds, scored pooled**. One 8-kickoff match made B3 / B4 turn on a single
  kickoff.

**The new hammer: R2 on HAMMER YARD.** One state, every change pre-registered, built on top of WK-273:
1. **Lethal only while swinging.** The head kills only when its speed is >= **200 px/s**. At or below that, including the whole apex
   dwell, it is a **bumper surface**: normal bumper bounce and that tier's normal refuel rules.
   - At period 7.2 the peak head speed is about 1280 px/s. The head crosses 200 px/s about 0.19 s into a swing, after moving about
     14 px. So "lethal" means "visibly moving".
   - This is a per-hammer JSON flag, off by default, so every Brawl hammer stays byte-identical.
   - A goat leaning on a resting head when it starts to swing **is** killed once the threshold is crossed. It moved, it was readable,
     it is the joke.
2. **Readability requirement (art-director call on the look).** The lethal state must read at play zoom (0.675):
   - Hazard red and motion streaks only while lethal.
   - The parked head reads as a neutral prop.

   Check: in a 12-frame strip across a dwell -> swing -> dwell, every frame's look matches the logged lethal flag (12 / 12).
3. **Cocked at kickoff.** During STAGE_INTRO and COUNTDOWN the hammer holds still at an apex. Its clock starts at GO, at the **start**
   of that apex's dwell. The apex follows WK-273's parity (kickoff 0 = BLUE apex).
   - This replaces the accidental 1.45 s with a designed pose and is independent of the countdown length.
   - The tableau: the race to the ball, then the mallet comes.
4. **`period_s` 7.2, `dwell_frac` 0.26:** the level designer's H1 values. Derived timings:
   - The swing leaves the apex at GO + 1.87 s.
   - First lethal pass through the ball spot at **GO + 2.74 s**, about 1.6 s after the first-touch contest (0.9-1.1 s).
   - It reaches the far apex at GO + 3.60 s.

Why this should work, and it is a hypothesis, not a bar: at H1, 15 of 26 KOs came from the parked head. Removing those leaves about
**7.4 KO / min**, under B1's 14.4 / min equivalent, while the whacks stay (13 / 15 H1 whacks were followed by a touch within 2 s). n = 26,
so it is a projection only; the pooled R2 run decides.

**Pre-committed outcomes for HAMMER YARD (no further rungs either way):**
- **R2 passes B1, B3, B4, B5, B6 pooled, plus the readability strip:** ship R2. WK-112 closes for HAMMER YARD.
- **R2 fails any bar:** remove `hammer_yard` from the `sports_courts.json` court list and from `chaos_night`. The file stays. File a
  P3 redesign item behind polish. No R3: a third hammer tune is laddering past the evidence.
- **Shipped HAMMER YARD fails 4 / 6** and stays reachable (sports_matches:3) only for this one short slice, because a fix is in
  flight.

**THE SCRAPHEAP: pull from the sports rotation now; one re-entry test later.**
- It failed in all 7 measured states, and **B4 failed in every one of them**: hazard KOs deciding sub-3 s points. That is SP-10's
  original symptom and the core sports-fantasy failure, whatever bar level anyone argues for a tier-5 court.
- The hammer alone (21.5 / min) is over the whole-court budget, and four timer bombs on a fixed clock kill regardless of play.
- Remove `the_scrapheap` from the court list and `chaos_night` now (JSON only; file kept). A save with it as LAST PLAYED must fall back
  to `default_court` with no crash; check one eval on a seeded save.
- **One re-entry test, only if R2 passes:**
  - Setup: R2's hammer config + WK-273 + its rung 1-2 bomb edits (mid pair y 535; low pair `arm_delay` 1.0). 2 matches, fresh seeds,
    same bars.
  - Pass: re-admit it at tier 5.
  - Fail: it stays out, and a P3 redesign item is filed (proximity mines in place of timer fuses, MINEFIELD-style).
- **Fantasy-fit cost:** `chaos_night` loses its finale for now. MINEFIELD (SHIP) already carries "pure chaos", and a court that decides
  points in the first 3 s is not chaos on top of the game. It replaces the game.

### 3. Order

**Yes, fairness first.** It is a correctness fix that stands whatever the lethality outcome. It also changes the numbers R2 is judged
on: P2, the BLUE upper slot, took **19 of 44** KOs on SCRAPHEAP rung 3 and every early B3 kickoff, which sets B1-worst and B3. In
expectation it moves KOs between teams more than it removes them, so it will **not** rescue B1-mean on its own. Nobody should read a
WK-273 pass as a lethality pass.

Sequence:
1. **Now, JSON only:** pull THE SCRAPHEAP from the court list (level-designer).
2. **WK-273** build -> M1-M3 evals -> M4 rendered pair, seeds from 11209. This doubles as the post-fairness HAMMER YARD baseline.
3. **R2** build (lethal-while-swinging flag + cocked kickoff + 7.2 / 0.26) -> readability strip -> rendered pair on the next 2 fresh
   seeds -> pre-committed outcome above.
4. **Only if R2 shipped:** the THE SCRAPHEAP re-entry pair on the next 2 fresh seeds.

**Regression on every step:**
- MINEFIELD, every Brawl level and every Brawl hammer are byte-identical.
- `Bomb.gd` is untouched.
- `InputBot.gd` is untouched (lane B rule). Bots may over-avoid a parked head; that is accepted, not tuned.
