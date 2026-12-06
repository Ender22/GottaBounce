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
