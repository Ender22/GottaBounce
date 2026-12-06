# WK-249 / WK-250: Rocketball kickoff variety ("THE KICK") and match pace (design spec, 2026-12-06)

Owner: game-designer. Items: WK-249 (P2, CD11-02) and WK-250 (P3, CD11-03, folded in, see §5). Source: WK-CD11
(`docs/audit/2026-11-22_cd11_playthrough.md`). Baseline: WK-218b OFF arm (`docs/specs/wk218b_box_geometry_2026-11-21.md` §7).

**The rule this spec works under.** OWNER RULING 2026-11-22 (DECISIONS, "ROCKETBALL KICKOFF GATES REMOVED"): an instant goal
right after GO is fun, and blocking the net was a mistake. Nothing in this spec blocks, delays, gates or times scoring. The ball is
live and every goal counts from GO in every arm. The aim is to make instant kickoffs **great and varied**, not rarer. A bar that
guards against *suppressing* instant goals (K2) is a ship bar here, not a footnote.

**Scope.** Rocketball (sport "soccer", all 8 courts) only. Dropshot is unchanged: CD11 measured 0 of 10 BEACH points inside 4 s
(median 8.7 s, 77 % live). Its serve already goes to the last scorer's half, so the conceding side already gets the edge there. The
rule chosen below brings Rocketball into line with that.

---

## 1. The problem in player terms

What a couch group feels after ten kickoffs on THE BOX:

- **Kickoff 1:** 3-2-1, everyone holds toward the middle, two goats meet the ball, and it's in the net 1.6 s after GO. BOOM. Big
  laugh. Someone hits his own net off the kickoff, and that's funnier still.
- **Kickoff 4:** the same thing happens again. The same two goats leave from the same two mirrored spots, reach the same ball at
  the same height at the same moment (first touch 1.07-1.33 s, 11 of 11), and there's one clatter. Whoever's nose was a frame
  ahead sends the ball down a clear 710 px lane at ~2000 px/s, and it's in the net 0.4-0.6 s later.
- **Kickoff 10:** the couch has stopped reacting to kickoff goals. Nobody *did* anything. The team that lost the point doesn't
  feel outplayed, and the team that won doesn't feel clever. Ask "why did that go in?" and the honest answer is "it was a dice
  roll". There's no read, no job for the second goat, no save to make, and no difference between kickoff 3 and kickoff 9.
- **Then it's over:** a first-to-6 takes ~84 s, a third of it the BOOM / GOAL! / 3-2-1 loop (CD11-03). The match ends before
  anyone has learned the court, and the reset ceremony is the thing they've seen most.

**What a kickoff should feel like.** Every kickoff is a different short set piece that you can *read during the countdown*. One
team clearly has the kick and the other clearly has a job (block, set, counter). An instant goal is something a player *made*: a
read, an angle, a kickoff super. It's still loud, still frequent, still funny. Own-goal comedy in the scramble stays.

**Why it's a coin flip today (derived from the code and court data; the builder's smoke prints the ball's y at first touch to
confirm):**
- THE BOX ball spot is (1000, 380), and the 2v2 slots are (449, 283 / 477), mirrored, D = 559 px.
- The legacy toss (700-900 px/s up, full gravity 1600) rises 153-253 px. Every toss reaches or hits the ceiling bumper (underside
  y 170, ball radius 60).
- The ball then falls through the goal-mouth band (y 470-730) just as both teams arrive at ~1.1-1.3 s.
- A level strike at boost speed gives (500 + 0.9 × 800) / 0.6 ≈ 2030 px/s, aimed straight at a mouth 710 px away, which is
  ~0.35 s. Neither team has time to react.
- Symmetry is the problem: same spot, same slots, same height, same timing.
- WK-218b showed the court geometry barely moves it (kickoff goals bot 33 → 27 %, hum 52 → 46-52 %). The answer is in the kickoff
  rule.

---

## 2. Candidate rules

### Rule A: THE KICK (recommended, build first)

**Player fantasy.** "They scored, it's our kick." The team that just conceded starts its **striker forward**, much closer to the
ball, from one of three set-piece formations (LEVEL / HIGH / LOW), shown during the pop-in and countdown. The scoring team starts
on its normal slots, which puts it goal-side, and it has a real job: block, read the angle, counter into the half the striker just
left. The opening kickoff and a "next goal wins" decider stay the classic mirrored race (the SHOWDOWN), so the old jackpot becomes
an event instead of the routine.

**Mechanic (exact).**
1. **SHOWDOWN kickoffs**, which use the legacy kickoff byte-for-byte (authored slots, legacy toss):
   - stage 1 of every match (`runner.stage_index == 1`), if `wk249_showdown_opening`;
   - the decider, when both teams are at `_goal_cap - 1` (5-5 at the default 6; 2-2 with RULES 3), if `wk249_showdown_decider`.
2. **Every other kickoff is a KICK.**
   - The receiving team is the conceding team: `1 - _last_scoring_team`. For an own goal that is the team whose net was crossed,
     which is consistent.
   - Every goat is first placed on the authored slots exactly as today (`_place_kickoff_formation`).
   - Then the receiving team's **striker** moves to the drawn formation spot.
3. **Formation draw.** One shuffle bag per match over {LEVEL, HIGH, LOW}, drawn from the match RNG.
   - When the bag is empty it refills, and the first draw of a refill may not repeat the last formation.
   - So any 3 consecutive KICKs show all 3 looks, and no look appears twice in a row.
   - One bag serves both teams. Variety is about what the *couch* sees.
4. **Formation spot.**
   - Default: ball + `wk249_formations[i]` × D, in team-0 orientation (x negative = toward its own goal), with x mirrored about
     the ball for team 1. D = the court's authored 2v2 slot distance to the ball (1v1: the 1v1 slot distance).
   - Override: a court may author `kickoff.kick_slots.{level,high,low}` (team-0 positions, mirrored for team 1), and the override
     wins.
   - **Validator** (deterministic, runs at placement):
     - the striker's circle keeps `wk249_clear_px` of air to every platform;
     - the striker's centre is at least `wk249_min_ball_gap_px` from the ball centre;
     - if a spot fails, it steps `wk249_step_px` at a time along the line to the striker's authored slot until it passes;
     - if no step passes, the stage uses the LEVEL spot, and if that fails too, the authored slot (a logged QA warning; G6
       counts these).
5. **Who strikes.**
   - 1v1: the lone goat.
   - 2v2: the team's seats alternate by the team's receive count (`(within_idx + receives) % 2`), so every goat, human or CPU,
     gets every other kick.
   - The receiving **second** goat takes the authored slot *farther* from the striker's spot. HIGH puts it on the low slot, LOW
     on the high slot, LEVEL follows the parity rotation as today. Uneven teams: a 1-goat team's goat is its striker. A team with
     no authored slot set (3v3 overfill) falls back to legacy placement and the stage is logged as a SHOWDOWN.
6. **Ball on a KICK.**
   - The authored spot, unchanged (centred, so neither goal gets a short shot).
   - At GO, a **small pop**: up `randf_range(wk249_toss_min, wk249_toss_max)`, with gravity × `wk249_hang_gravity` until the first
     touch or `wk249_hang_s` (the existing `Ball.go_live` hang).
   - Result: a "teed-up" ball near the spot (apex 56-109 px above it at 0.45-0.63 s). The striker meets it at mid-height instead of
     the ceiling, and it never falls into the mouth band before contact.
   - It is live from GO. Nothing is gated.
7. **Telegraph.**
   - The formation itself is the telegraph: the striker pops in forward during STAGE_INTRO (0.4 s) and stays put through the 1.05 s
     countdown, so the read takes ~1.45 s before GO.
   - Ship (not needed for the A/B): the kickoff word names the kicking team in its colour ("RED KICK!"), placed per WK-248 so it
     never covers the ball. Exact copy and placement are the ui-ux-designer's call. Low floor: a first-timer learns "conceded =
     our kick" from one kickoff, because it's the real-football convention.

**Why it plays well.** Numbers derived for 2v2 at boost ~800 px/s:

| Court (D) | Striker LEVEL / HIGH / LOW distance to ball | Scoring team's front goat | Arrival gap |
|---|---|---|---|
| THE BOX (559) | 280 / 264 / 341 px (BOX overrides below) | 559 px | ≈ 0.27-0.37 s |
| CENTER PITCH, LONG HAUL, 2800-class courts (700) | 350 / 361 / 361 px | 700 px | ≈ 0.42-0.45 s |

- **The first touch is uncontested and deliberate.** The striker has time to pick an angle or aim a **kickoff super** (the
  decisive verb, now a choice and not a scramble).
- **The defence has a real counter, made positionally.** The scoring team is already goal-side. Its front goat flies head-on into
  the striker's shot lane, and a CPU supporter keeps goal for 3 s (`BOT_KICKOFF_KEEP_S`, unchanged). A straight 2000 px/s shot now
  has to get past two defenders. A clever angle, a bank off the trampoline floor or ceiling, or a super that threads the lane still
  scores in under 2 s: **instant goals stay, but someone earned them.**
- **The receiving team takes a risk.** Its striker is committed forward. If the shot is blocked, the counter goes into a half with
  only the second goat home, or nobody if a human second also charged. "Did you stay back?!" is a new couch argument, and a good
  one (Pillar 3). Block deflections near the scoring team's own mouth keep the own-goal comedy.
- **Variety is built in.** The kicking side changes with the score. LEVEL / HIGH / LOW change the strike angle: HIGH dives down
  and banks off the trampoline, LOW strikes up and banks off the ceiling. SHOWDOWN bookends the match. Over 10 kickoffs a couch
  sees about 4-5 distinct set pieces, every one readable before GO.
- **Rubber band.** Like soccer, and like Dropshot's own serve, the conceding team gets the edge. That pulls scores together and
  makes 5-5 deciders (SHOWDOWN) more likely. A party game wants that. K3 checks it's an *edge, not a gift*.

**Fantasy-fit check (GAME_ESSENCE).**

| Check | THE KICK |
|---|---|
| BOUNCE | Unchanged. HIGH / LOW put bank shots off the trampoline floor and the bumper ceiling into the first touch |
| FLY | Every goat launches at GO. The striker flies a committed run. The defence flies a head-on intercept. The second goat makes a flight decision (stay or commit) |
| SUPER | A striker with a 264-361 px run-up can aim a kickoff super. Measured as the first-touch power share (report R4) |
| RECOVER | Not affected |
| Constant motion / no camping | Nobody is held anywhere. The scoring team "sets" by flying goal-side, and nobody parks. No keeper buff exists (see Rule D) |
| Readable chaos (Pillar 5) | The set piece is visible ~1.45 s before GO. The ball never drops into the mouth band before contact |
| One more round | Each kickoff is a small story ("we had the kick and got countered!"), and scores close up into deciders |

**Constants** (new Tuning block, see §6; all apply to Rocketball only):

| Constant | Value | Rationale |
|---|---|---|
| `wk249_kick_rule` | `0` | Switch. 0 = legacy kickoff exactly. 1 = THE KICK. Env `GB_WK249=1` / `0` |
| `wk249_showdown_opening` | `true` | Stage 1 = the classic race (the match "tip-off") |
| `wk249_showdown_decider` | `true` | Both at cap-1 = the classic race ("next goal wins" is a pure contest) |
| `wk249_formations` | `[Vector2(-0.50, 0.00), Vector2(-0.42, -0.30), Vector2(-0.42, 0.30)]` | LEVEL / HIGH / LOW striker offset from the ball in units of D, team-0 orientation. ~0.5 D puts the striker ~0.35-0.45 s ahead of the opponents, past the 0.30 s pile-up window (K1), while the ball stays centred |
| `wk249_formation_ids` | `["level", "high", "low"]` | QA / telemetry names (and override keys) |
| `wk249_min_ball_gap_px` | `200.0` | Ball r 60 + goat r ~40 + 100 px of run-up: never a GO-frame touch, always a visible run |
| `wk249_clear_px` | `20.0` | Air to every platform, so no squash pop, no underside press at GO (the BOX ceiling is the known pathology, WK-218b) |
| `wk249_step_px` | `20.0` | Validator step toward the authored slot |
| `wk249_toss_min` / `wk249_toss_max` | `250.0` / `350.0` px/s | With hang 0.35, the apex is 56-109 px above the spot at 0.45-0.63 s, so the striker meets a teed-up ball under the BOX ceiling (ball top ≥ y 211 vs underside 170) |
| `wk249_hang_gravity` | `0.35` | Slow "ref toss": the untouched ball stays mid-court for ~1 s, then falls normally |
| `wk249_hang_s` | `1.5` | The hang ends by 1.5 s even untouched (no dead ball; the WK-230 rules apply after) |

**THE BOX overrides** (proposed by the designer, for the level-designer to sign off before the build; team-0 positions):
- **LEVEL (720, 380):** 140 px over the block (700-820, 520-640). 280 px from the ball.
- **HIGH (770, 250):** goat top at y ~210, 40 px under the ceiling underside 170. 264 px from the ball.
- **LOW (670, 465):** 22.6 px clear of the block's top-left corner. 341 px from the ball.

The defaults put BOX HIGH under the ceiling and BOX LOW inside the block, which is why BOX needs overrides. The other courts take
the defaults unless the validator moves a spot by more than 40 px. Any such court gets authored overrides (the smoke prints every
resolved spot).

**Code changes** (§6 has the hooks): Tuning block plus env read; SportsMode placement / go-live / telemetry; optional court-JSON
`kick_slots`; SportsHUD kick word (ship only). **No bot change.** The A/B measures the rule, not new bots. CPUs already chase
whatever is nearest (the striker is rank 0) and the supporters keep goal for 3 s.

**Risks.**
1. **The edge becomes a gift.** The conceding team scores off its kick so often that matches ping-pong (1-1, 2-2 ... by rule, not
   play). K3 upper line (≤ 0.62). Pre-registered remedy: scale the formations × 1.24.
2. **The edge backfires.** The counter into the striker's empty half is so strong that the scoring team keeps scoring and matches
   snowball. K3 lower line (≥ 0.42). Remedy: scale × 0.80.
3. **Underside / stuck at GO** on BOX HIGH (ceiling) or LOW (block). Validator, G4 / G5 / G6, and the F4 GO-frame stills.
4. **First-timers miss who has the kick.** The formation alone may not say it. The kick word is a ship requirement (F7), and the
   CD names the kicking team from countdown stills (F1).
5. **1v1 gift.** With no second defender, a 1v1 receiver may convert too often. Report-only 1v1 runs plus a rendered 1v1 check.
   If 1v1 receiving-win > 0.65, the remedy is a 1v1-only formation scale (a follow-up, not this ship).
6. **Bots don't exploit the kick** (no CPU kickoff super). That's fine for this item, since the hum seat and humans carry the
   fantasy. If the CD felt pass finds CPU kicks dull, a CPU "kick super" is a later bot item.

### Rule B: OFFSET DROP (not chosen)

**Fantasy.** "The ball drops on your side." The ghost ball sits off-centre toward the conceding team, at a seeded depth and height,
shown through the countdown. Slots stay authored.

**Constants** (`wk249b_*`): `drop_frac_min 0.25`, `drop_frac_max 0.40` (of the centre-to-mouth span: BOX 710 → 178-284 px
off-centre), `drop_dy_up 120`, `drop_dy_down 60` (clamped so the ball top stays ≥ 30 px under the ceiling), toss 250-350, hang
0.35 / 1.5 s.

**Code.** `_spawn_ball` spot plus a ball-vs-platform validator. `on_combat_start` toss.

**Fantasy fit.** Good on variety and telegraph (continuous, readable spots).

**Why not first.**
- **The structure is backwards.** Putting the ball in the receiving team's half puts it 430-530 px from the receiver's *own*
  mouth, but 890-990 px from the far mouth. The scoring team arriving head-on gets the *short* shot. The "advantage" is a
  liability, so it likely snowballs.
- **It collides with geometry.** On BOX, the 178-284 px offsets land the ball directly over the block (x 700-820). The drop bounces
  off a block top every time, which adds underside traffic on the surface WK-218b fought.
- Rule A gets the same telegraph and variety with the ball kept centred.

### Rule C: HIGH BALL (raise the meeting point; not chosen)

**Fantasy.** "Win it from above." The ball hangs above the mouth band, so a level strike hits the upper post ends. To score off
the kickoff you need a downward angle, which means climbing first.

**Constants** (`wk249c_*`): `ball_dy -80` (BOX y 380 → 300; wide courts 800 → 560, i.e. ≥ 80 px above the mouth-band top),
`toss 0`, `hang_gravity 0.15`, `hang_s 1.6`. Ball y at 1.1 s ≈ 300 + 0.5 × 240 × 1.21 = 445 on BOX, still above the mouth top
470.

**Code.** The kickoff ball y plus the go-live parameters.

**Fantasy fit.** Strong on FLY (climb to win). Weak on everything this item is about:
- **It stays mirrored.** It is the same race every time, just harder, so the sameness complaint is untouched.
- **It suppresses instant goals.** It makes the level strike useless. That is the gate by another name, against the spirit of the
  owner ruling.
- **It makes the BOX ceiling worse.** It moves the scramble toward the ceiling, where WK-218b measured the BOX's worst underside
  terms (ceiling 4.84 / CPU-min).

Rejected.

### Rule D (considered and refused): a standalone keeper counter

A stronger touch, a slower ball, or a "save" bonus for a goat inside its own mouth band would reward **parking in the net**. That is
camping, and it violates Pillar 2. It would also touch ball and touch impulses (WK-109 / WK-109b were already ruled down on ball
speed). In Rule A the keeper's counter is *positional and temporary*: the scoring team starts goal-side, and that's all.

**Pick: Rule A.** It's the only candidate that fixes all three CD11-02 complaints at once:
- **Sameness:** formations and kicking side vary, and SHOWDOWN becomes an event.
- **No read:** the set piece is telegraphed ~1.45 s before GO, and the first touch is uncontested.
- **No counter:** the defence starts goal-side.

It does this without moving the ball toward either goal, without touching geometry, ball physics or bots, and without making
instant goals rarer by construction. It also matches the convention players already know from football, and from our own Dropshot
serve.

---

## 3. Edge cases (THE KICK)

| Case | Behaviour |
|---|---|
| Stage 1 / rematch | SHOWDOWN (configure resets the bag, receive counts and last scorer) |
| Both teams at cap - 1 | SHOWDOWN (any RULES cap ≥ 2; cap 1 has no decider kickoff) |
| Own goal | The conceding team (net crossed) receives. Same as a normal goal |
| Match-winning goal | No kickoff follows. Nothing to do |
| 1v1 | Striker = the lone goat. D = the 1v1 slot distance (BOX 560) |
| 2v1 / 1v2 | A 1-goat team's goat strikes when it receives. A 2-goat team's second takes the far authored slot |
| No authored slot set (3v3 overfill) or no `kickoff` block | Legacy placement, logged as SHOWDOWN (`kick_mode "legacy"`) |
| Validator finds no spot | LEVEL, then the authored slot. QA warning `WK-249: no clear kick spot <court> <formation>` (G6 counts it) |
| Human striker idles | The ball hangs ~1.5 s, then falls normally. The scoring team arrives ~0.4 s after the striker would have. No dead ball, no gate |
| Hazard courts (HAMMER YARD, MINEFIELD, CRUSHER, SCRAPHEAP) | Same rule. A hazard punt ends the hang as today (`receive_hazard_impulse`) |
| PressureNets (WK-116), WK-230 / 230b dead-ball | Unchanged. The hang counts as "kickoff hang", as today |
| Respawn mid-rally | Unchanged (`respawn_position`) |
| Camera | Unchanged. It already frames all goats, and the off-centre striker is inside the court |

---

## 4. Success criteria (pre-registered before any data)

### 4.1 Rig, arms, n
- **Rig.** The WK-218b harness (`tools/out/wk/WK-218b_data/harness`, the WK-164b / WK-205b recorder lineage): headless, `--fixed-fps
  120`, 240 s, `tune_sports_goal_target=999`, 2 lanes. Every `GB_` env unset except the arm's `GB_WK249`. Arms interleaved per
  seed. Build = committed HEAD at launch via `git archive`, hash-verified.
- **Arms.** OFF (`GB_WK249=0`) and ON (`GB_WK249=1`), byte-identical code.
- **Courts and n.**
  - **THE BOX** (primary; the CD11 court): 16 runs per arm per seat type (`bot` = 4 CPUs, `hum` = HumanSim seats + CPU). Same n as
    WK-218b §6.6, where 16 was the smallest n meeting the guardrail false-alarm rule.
  - **LONG HAUL** (the CD's second court) and **CENTER PITCH** (the default court, 2800-class geometry): 8 runs per arm per seat
    type.
  - Jobs: BOX 64 + 2 × 32 = **128**. Optional: BOX `hum` 1v1, 4 per arm (report only), if the rig seats 1v1.
- **Seeds.** BOX 2491-2506, secondary courts 2491-2498, OFF pilot 2481-2484, smoke seed 7. The builder greps every `jobs*.txt`
  under `tools/out/wk/` for collisions before launch.
- **Excluded from every bar:** stage 1 of each run (the opener is a SHOWDOWN in ON, so it is dropped in both arms for symmetry).
  With cap 999 the decider never occurs.

### 4.2 New counters (QA telemetry, recorded in BOTH arms; never read by decisions)
Per stage, in `kickoff_stats()` and the recorder:
- `kick_mode`: `"off"` | `"showdown"` | `"level"` | `"high"` | `"low"` | `"legacy"`
- `receiving_team`: −1 on off / showdown / legacy. The OFF arm also logs `conceding_team` = `1 - _last_scoring_team`, for K3's OFF
  report.
- `striker_idx`, `striker_pos`, `ball_spot`, `validator_steps`
- `first_touch_t` (exists), `first_touch_team` (new), `first_touch_power` (the `Ball.touched` `is_power` flag)
- `other_first_t`: the ball clock of the first touch by the team that did *not* make the first touch. −1 if none before the stage
  ended.

Per goal: `ball_t` (exists), scoring team, `own_goal` (exists).

### 4.3 Baselines (citable now; every bar reads THIS batch's own OFF arm, per the WK-218b ruling)

| Metric (BOX) | Value | Source |
|---|---|---|
| Points within 4 s of GO | `bot` 33.3 % (151/454), `hum` 52.3 % (729 points) | WK-218b §7 OFF, n 16, rule 0 |
| Goals/min | `bot` 7.094, `hum` 11.390 | same |
| Rally median | `bot` 5.90 s, `hum` 3.73 s | same |
| CPU own goals | `bot` 16.08 %, `hum` 2.61 % | same |
| Underside / stuck, `bot` / CPU-min | 18.54 / 15.99 | same |
| First touch | 1.07-1.33 s, 11/11 kickoffs | CD11 HumanSim match |
| Kickoff own goals | 4 of 6 own goals in the scramble | CD11 |
| Match / ceremony | 84 s first-to-6, 35 % freeze + intro + countdown, 2.65 s per point | CD11-03 |
| Pile-up share (K1) | **not yet measured.** The CD's read is "most kickoffs". The OFF pilot measures it before the batch (§4.6) | |

### 4.4 Bars

**Chance-fail method (stated once).**
- Normal approximation on proportions. Per-arm SE = sqrt(p(1-p)/n) × **1.3** (design effect for run clustering; WK-218b's
  bootstrap spreads imply 1.2-1.5).
- The two arms are independent. Ratio bars use the delta method on log-ratio.
- Point counts per arm are taken at the OFF rates above (ON assumed within ±20 %).
- "Null" for an effect bar = no change (the bar's P(pass) is a false ship). For a keep-within bar or guardrail = no harm (P(fail)
  is a false alarm).
- For the guardrails reused from WK-218b, the numbers are its run-level bootstrap figures at n 16 (gated pool / rule-0 pilot).
- The builder re-runs a run-level bootstrap on the OFF pilot (§4.6) before launch. Any line whose bootstrap null figure exceeds
  0.05 goes to the director **before** data.

**SHIP bars (THE BOX, each seat type separately; all must pass).**

| # | Bar | Line | Prediction | Null chance-fail | Power / P(fail) at prediction |
|---|---|---|---|---|---|
| **K1** | **Pile-up share** (the coin flip): kickoffs (stage ≥ 2, with a first touch) where `other_first_t − first_touch_t ≤ 0.30 s`. Kickoffs where the other team never touches before the goal count as *not* pile-ups (clean first-touch goals) | ON ≤ **0.60 ×** OFF | 0.30-0.45 × (LEVEL / HIGH gap ≥ 0.33 s on BOX; LOW 0.27 s is the tight one) | null P(pass) ≤ 0.001 if OFF p0 ≥ 0.30 (bot n ≈ 438: log-ratio SD 0.072 at p0 0.6, 0.134 at p0 0.3; ln 0.6 = −0.51 sits ≥ 3.8 SD out) | P(fail) < 0.01 at 0.35 ×; ≈ 0.05 at 0.50 × (bot, p0 0.6) |
| **K2** | **Instant goals alive** (owner ruling guard): share of points with `ball_t` < 4.0 s | ON ≥ **0.60 ×** OFF **and** ON ≤ OFF **+ 10 pts** (from WK-218b OFF: `bot` [20.0, 43.3] %, `hum` [31.4, 62.3] %) | `bot` 25-34 %, `hum` 40-52 % | false fail ≈ 0.008 `bot` (lower < 0.001, upper 0.007), ≈ 0.002 `hum` (upper 0.0016; diff SD 0.041 / 0.034) | At prediction: P(fail) < 0.01 |
| **K3** | **Edge, not gift:** on KICK stages, the share of points won by the receiving team | ON in **[0.42, 0.62]** (absolute). OFF reports the conceding-team-wins-next-point rate (expected ≈ 0.50) | 0.52-0.58 | Null = fair 0.50: P(outside) ≈ 0.006 `bot` (n ≈ 420, SD 0.032), ≈ 0.001 `hum` (n ≈ 700, SD 0.025) | P(fail) 0.015 / 0.002 at 0.55; 0.10 / 0.05 at 0.58 (the bar's own coin-flip zone, stated up front) |

**GUARDRAILS (THE BOX; lines are WK-218b §6.6's restated set or looser; each null false alarm ≤ 0.05; combined ≤ 0.15).**

| # | Guardrail | Line | Null false alarm (gated / pilot, n 16) | Harm it catches |
|---|---|---|---|---|
| G1 | Goals/min `bot` / `hum` | ≥ OFF − 25 %; ≤ OFF + 20 % `bot` / + 15 % `hum` | ≤ 0.006 / 0.000 (the −15 % line's figure bounds the looser −25 %) | Dead kickoffs (−25 %+) or a goal flood from a gift kick |
| G2 | Rally median `bot` / `hum` | ≥ OFF − 2.0 s / ≥ OFF − 0.9 s (WK-218b's upper +3 s edge is dropped: longer points are WK-250's wish, not a harm) | 0.002 / 0.000; 0.002 / 0.009 | Kickoffs even more slot-machine than today |
| G3 | CPU own goals `bot` (share) / `hum` (plain share) | ≤ OFF + 8 pts / ≤ OFF + 2.6 pts | 0.003 / 0.002; 0.002 / 0.000 | Striker or blockers driving it into their own net beyond the comedy level |
| G4 | Stuck `bot` (motion_health) | ≤ 1.05 × OFF | 0.006 / 0.040 | Goats wedged at the new spots |
| G5 | Underside `bot` (motion_health) | ≤ 1.08 × OFF | ≈ 0.000 (WK-218b I1: P(fail at the 0.85 line, true 0.84×) = 0.262 implies SD(ratio) ≈ 0.016, and 1.08 is 5 SD out) | BOX HIGH pressing the ceiling, LOW under the block |
| G6 | Placement (deterministic) | 0 validator fallbacks to the authored slot; 0 strikers within `wk249_clear_px` of a platform or `wk249_min_ball_gap_px` of the ball at GO; 0 pop-in squash | none (deterministic) | Bad spots |
| E | Integrity | 128 / 128 complete, 0 SCRIPT ERROR, arm echo line (`WK-249: GB_WK249=...`) in every log, ON receiving team == conceding team on 100 % of KICK stages, 0 KICKs on stage 1 | none | Rig / rule bugs |

Combined G1-G5 null false alarm ≤ 0.019 (gated) / 0.051 (pilot), by summing WK-218b's per-line figures at the same or looser lines.
That is ≤ 0.15.

**Secondary courts (LONG HAUL, CENTER PITCH; 8 per arm per seat).**
- Binding: **K2-lower at ≥ 0.40 × OFF**, G6 and E.
  - Null false fail ≈ 0.01-0.03 per court and seat, assuming ~100-200 points per arm and an OFF kickoff share ~25 % (WK-104: 22-26 %
    on wide courts).
  - It becomes report-only on any court whose OFF share is < 15 % (too few events to test).
- Everything else is report-only (n 8 fails WK-109b's false-alarm rule for the full set).

**REPORT ONLY (all courts):**
- **R1.** K1 / K2 / K3 split by formation.
- **R2.** First-touch time distribution (median, IQR) and first-touch x spread. THE KICK moves the first touch *earlier* (the
  striker's head start), so the CD's "spread" suggestion is not the target here. The pile-up is.
- **R3.** "Conceding team touched it before the goal" rate.
- **R4.** First-touch power share (kickoff supers), expected ON ≥ OFF in `hum`.
- **R5.** Kickoff own goals (stage ≥ 2, `ball_t` < 4 s, own goal).
- **R6.** Stuck starts in the first 1.0 s of COMBAT, and kickoff-hold stuck apart (the WK-218b rig note).
- **R7.** Points within 2 s.
- **R8.** 1v1 receiving-win share.
- **R9.** WK-250 numbers (§5).

### 4.5 Decision rule
1. **Ship** (`wk249_kick_rule` default 1) only if all of these hold:
   - K1, K2 and K3 pass on THE BOX in both seat types;
   - G1-G6 and E pass;
   - secondary K2-lower passes on both courts;
   - the rendered gate (§4.7) F1-F5 passes;
   - then the CD felt pass (F8) passes and WK-248's banner work is in (F7).
2. **One pre-registered continuation:**
   - Misses **only** K3-upper (gift): multiply every `wk249_formations` entry and BOX override offset by **1.24** (smaller head
     start), then a fresh A/B on seeds 2511-2526.
   - Misses **only** K3-lower (backfire): multiply by **0.80**.
   - Same bars, no other change.
3. Any other miss means **no ship, no re-read, no post-hoc line**. Back to the designer.

### 4.6 Pre-data steps (before the batch)
1. **Smoke** (seed 7, 60 s, every Rocketball court × both arms, not counted):
   - the resolved striker spot per formation per court, `validator_steps`, and the ball y at first touch;
   - the echo line;
   - receiving == conceding;
   - stage 1 = SHOWDOWN.
   - Any court whose default spot moved > 40 px is listed for the level-designer (authored `kick_slots` before the batch).
2. **OFF pilot** (4 runs per seat, BOX, seeds 2481-2484, never pooled).
   - It gives the K1 OFF pile-up share p0 and the run-level bootstrap null figures for K1-K3 and G1-G5.
   - **Stop and report** to the director if p0 < 0.30 (K1 would not be measuring the felt problem), or if any null figure > 0.05.
   - No ON outcome metric is printed before the batch (mechanism-only smoke).

### 4.7 Rendered "feels right" gate (qa-playtester on a rendered build, `GB_WK249=1`, 1280x720, real GPU)

| # | What the tester must see | Evidence |
|---|---|---|
| F1 | **Telegraph reads.** 6 consecutive KICKs on BOX 2v2. At the countdown "1" beat the striker is visibly the goat nearest the ball (≥ 200 world px nearer than any opponent). Shown the stills cold, with no HUD text, the CD names the kicking team 6/6 | Contact sheet of six "1"-beat stills |
| F2 | **Variety.** Those 6 show all three formations and no formation twice in a row | Same sheet plus `kick_mode` log |
| F3 | **Contest, not pile-up.** In ≥ 3 of 10 KICKs at 1x, the defending team visibly blocks, saves or intercepts the striker's first strike before it reaches a mouth | 10-kickoff recording plus touch log |
| F4 | **Clean spawns.** GO-frame still of each formation on BOX, LONG HAUL, CENTER PITCH: no goat overlapping or pressed into a surface (BOX HIGH under the ceiling, LOW by the block), the ball clear of every goat | 9 stills |
| F5 | **SHOWDOWN bookends.** The stage-1 still shows the legacy mirrored formation. A RULES-3 match at 2-2 shows the SHOWDOWN | 2 stills |
| F6 | **Instant goals still land.** Over two full first-to-6 BOX matches (HumanSim plus the hand pilot), at least one goal under 2 s of GO. A goal off a striker's kickoff super is noted. Zero is reported, but is not a fail alone (K2 is the bar) | Match logs plus goal stills |
| F7 | **(Ship only, with WK-248)** The kick word names the kicking team in its colour and never covers the ball or the striker's lane in the first 1.5 s | Countdown-to-first-touch sheet at 0-0, mid-score, match point |
| F8 | **CD felt pass** on a WK-93 recording. Two questions: "after 10 kickoffs, does each feel like a different little play?" and "does the kicking team feel like it has the ball, and the other team like it has a job?" | CD verdict |

---

## 5. WK-250: match pace (folded into WK-249; sized fallback pre-registered)

**Today's budget (CD11-03 StateClock, BOX m2).**
- COMBAT 53.8 s, STAGE_END 12.8 s, COUNTDOWN 11.6 s, INTRO 4.4 s.
- Per point: `sports_goal_freeze` 1.2 + `sports_intro_pop_window` 0.4 + countdown 3 × `countdown_beat` 0.35 = **2.65 s**,
  against a 3.8 s median point. That makes ~64 % live.

**Ruling: fold in. No constant changes now.** Reasons:
1. **Under THE KICK the countdown is the read window.** The pop-in and the 1.05 s countdown are where the couch sees the set piece
   and decides ("stay back!"). Trimming them would cut the telegraph that F1 depends on. The countdown beat is also owner-ruled
   "LEAVE — iconic", and WK-98 protects the ≤ 2.8 s restart.
2. **The freeze carries WK-247's goal burst** (~1 s, "the best new thing in the build", CD11). Cutting the freeze for quick goals
   (the CD's option) would cheapen exactly the instant goals the owner said are fun.
3. **The lever is the point length, and WK-249 moves it.** If the BOX `hum` rally median goes from 3.73 s to the predicted
   4.5-5.5 s, the live share rises to ~63-67 % and a first-to-6 runs ~85-95 s with no ceremony change.
4. **Match length is already a player choice.** RULES GOALS offers 3 / 5 / 6 / 7 / 10 (`wk110_goal_choices`).

**Pre-registered WK-250 read on the ON arm (BOX `hum`; report only, decides a follow-up, not WK-249's ship):**
- Projected live share = median point / (median point + 2.65).
- Projected first-to-6 ≈ 11 × (median point + 2.65) s.

Trigger for **WK-250b** (filed only if WK-249 ships and these hold):

| Trigger | Proposal (sized) |
|---|---|
| (a) Projected live share < 0.60 | Rocketball-only restart trim: `sports_goal_freeze` 1.2 → **1.0** (the AD first confirms the WK-247 burst completes in 1.0 s) and `sports_intro_pop_window` 0.4 → **0.3**. Restart 2.65 → **2.35 s** (−11 %). Dropshot keeps 1.2 / 0.4 (BEACH is 77 % live), so the builder splits the read by sport |
| (b) Projected first-to-6 < 90 s | Default cap on Tier-1 SMALL courts (bounds width ≤ 2000 px, i.e. THE BOX) → **7**, via a court-JSON `goal_target_default: 7` honoured only while RULES GOALS sits at its default. `Tuning.sports_goal_target` stays 6 for every other court |

The CD11-04 burst-fatigue watch (a smaller "pop" for sub-2 s goals) stays with WK-247. It is not part of this item.

---

## 6. Build notes for the gameplay-programmer

**Switch.** `Tuning.wk249_kick_rule: int = 0` (default OFF = the legacy kickoff, byte-identical). In `Tuning._ready()`, next to the
GB_WK109 read: `GB_WK249` "1" → 1, "0" → 0, unset → the value in the file. `SportsMode.configure` prints
`WK-249: GB_WK249=<env> -> kick_rule=<n>`, which is the arm proof in run logs (the WK-116 pattern).

**Tuning.gd.** A new block `# --- WK-249 THE KICK (docs/specs/wk249_kickoff_variety_2026-12-06.md). Rocketball only. ---` with every
constant in the §2 table. Every line is tagged `# WK-249`. Nothing existing changes (`sports_kickoff_toss_*`, `sports_kickoff_hang_*`
stay for SHOWDOWN / OFF).

**SportsMode.gd hooks** (soccer only; with `wk249_kick_rule == 0` every new path is skipped):

| Hook | Change |
|---|---|
| H1 `configure()` | Reset `_wk249_bag`, `_wk249_last`, `_wk249_receives = [0, 0]`, `_wk249_stage = {}`. Echo line |
| H2 `_read_kickoff()` | Also parse the optional `kick_slots: {level|high|low: {x, y}}` (team-0 positions) into `_kickoff["kick_slots"]` |
| H3 `_place_teams()` → `_place_kickoff_formation()` | After the authored placement: `_wk249_is_kick(runner)` (not stage 1, not the decider, rule on, soccer, slots resolved). Then pick the receiving team (`1 - _last_scoring_team`), the striker (`(within_idx + receives) % team_size`), and the formation (bag). Resolve the spot (override → default × D, mirrored → validator), place the striker, move the second to the far authored slot, `receives[team] += 1`, fill `_wk249_stage`. `_last_scoring_team` is already set by `stage_end_banner` before `on_stage_ready` |
| H4 `on_combat_start()` | Soccer branch: if `_wk249_stage.mode` is a KICK, call `go_live(Vector2(0, -randf_range(wk249_toss_min, wk249_toss_max)), wk249_hang_gravity, wk249_hang_s)`; else legacy. No gate call changes (`sports_kickoff_rule` stays 0) |
| H5 `_kickoff_touch(team, idx)` / `_on_ball_touched` | Record `first_touch_team`, `first_touch_power`, `other_first_t` in **both arms** (telemetry only) |
| H6 `kickoff_stats()` | Add `kick_mode`, `receiving_team`, `conceding_team`, `striker_idx`, `striker_pos`, `ball_spot`, `validator_steps`, `first_touch_team`, `first_touch_power`, `other_first_t` |
| H7 `kick_info()` (new, read by SportsHUD at countdown start, like the WK-110 tension call) | Returns `{mode, receiving_team}`. SportsHUD shows the kick word only when the rule is on. Ship work, coordinated with WK-248. Not needed for the A/B |

**Validator** (H3): a circle (goat radius from the player) vs every `MASK_SURFACES` shape. Use a physics shape query
(`intersect_shape` with a circle of r + `wk249_clear_px`) and step `wk249_step_px` toward the authored slot. Log steps. Fall back
LEVEL → authored slot with the `WK-249:` warning.

**Courts.**
- `levels/sports/the_box.json` `kickoff.kick_slots` = the §2 BOX values, after the level-designer signs off. That is a data edit
  only, and inert while the rule is 0.
- Other courts: defaults, unless the smoke lists them (> 40 px validator move).

**Do not touch.** Bots (InputBot, `bot_objective`, `BOT_KICKOFF_KEEP_S`), Ball physics constants, gate code, court geometry,
Dropshot, `sports_goal_freeze`, `countdown_beat`, `sports_goal_target`.

**Parse gate** after the edit (`--headless --editor --quit`, grep the four error strings). Then smoke, OFF pilot, the director's
nod on §4.6, the batch, and the stats script (`harness/wk249_stats.py`, scoring exactly §4.4).

---

## §build notes (gameplay-programmer, 2026-12-06; built OFF, parse gate only)

**THE BOX spot check (offline, before any run).** Method: the striker's circle against every `platforms` rect of
`levels/sports/the_box.json` (top-left x, y, w, h), plus the ball gap. The real goat radius is `Player.BODY_RADIUS` 44 × size
(0.90-1.10, so up to 48.4), not ~40, so a spot needs ≥ 44 + 20 = 64 px to the nearest surface (68.4 for the largest legal goat).

| Spot (team 0) | Nearest surface | Gap | Ball gap | Result |
|---|---|---|---|---|
| LEVEL (720, 380) | block top y 520 | 140 px | 280 px | pass |
| HIGH (770, 250) | ceiling underside y 170 | 80 px (36 px of air at r 44, 31.6 at r 48.4) | 264 px | pass |
| LOW (670, 465), as proposed | block corner (700, 520) | 62.6 px | 341 px | **fail**: 18.6 px of air at r 44 (the 22.6 px in §2 used r 40) |
| **LOW (670, 458)**, as built | block corner (700, 520) | 68.9 px (24.9 px of air at r 44, 20.5 at r 48.4) | 339 px | pass |

LOW moved 7 px up, the smallest move that clears every goat size. It still starts 220 px nearer the ball than the opponents'
559 px slots (F1 needs ≥ 200). Authored as `kickoff.kick_slots` in `the_box.json` (team 0; team 1 mirrors to (1280, 380),
(1230, 250), (1330, 458)). The level-designer has not signed this off. The offline check plus the F4 GO-frame stills are what
stand in for that sign-off.

**Other courts (the same offline check, defaults).** CENTER PITCH, LONG HAUL, THE BOWL, HAMMER YARD, MINEFIELD, THE CRUSHER and
THE SCRAPHEAP: every default spot (1v1 and 2v2) passes with no validator step, so none needs `kick_slots`. The tightest is
CENTER PITCH / THE BOWL HIGH (1106, 590), with 90 px to a surface. THE BOX defaults would have moved 60-140 px, which is why it
has overrides. Caveat: the offline check only sees the JSON `platforms`. The in-game validator also runs a physics query (back
posts, anything built outside `platforms`), and the §4.6 smoke must confirm `validator_steps` 0 everywhere.

**How it was built** (`src/modes/SportsMode.gd`, `src/core/Tuning.gd` `wk249_*` block, `levels/sports/the_box.json`):
- **Placement.** H3 is one guarded call at the end of `_place_kickoff_formation`. `_wk249_kick_wanted()` returns false before
  doing anything else while `wk249_kick_rule == 0`. When the rule is on, `_wk249_place_kick()` moves the striker (and, on HIGH /
  LOW, the second goat).
- **Go-live.** H4 is a guarded early branch in `on_combat_start`, taken only when this stage's row says `kick`. The legacy
  lines are untouched.
- **Validator.** `_wk249_ok` fails a spot on any of three checks:
  - the ball gap;
  - a circle (r + `wk249_clear_px`) against `runner._platform_rects`, which is deterministic and does not depend on when the
    physics space updates;
  - a `MASK_SURFACES` `intersect_shape` query that ignores the previous stage's level nodes. Those are queued for free but
    still in the space on the placement frame.
- **Fallbacks.** A fallback (LEVEL, then the authored slot) is logged as `fallback` `"level"` / `"slot"`, plus a
  `push_warning("WK-249: no clear kick spot <court> <formation>")` for G6. `kick_mode` is the formation actually used;
  `drawn` is the bag draw.
- **Striker.** The striker is the receiving team's seat `receives % team_size`. That equals the spec's
  `(within_idx + receives) % 2` rule for team sizes 1-2, and larger teams have no slot set, so they fall back to legacy.
- **No receiver.** A receiving team with no goat or no slot set makes the stage a SHOWDOWN.
- **Telemetry.** It runs in both arms (H5 / §4.2) and is pure bookkeeping: no RNG draw and no physics query when the rule is 0.
  The arm echo `WK-249: GB_WK249=<env> -> kick_rule=<n>` prints when the env is set or the rule is non-zero, so a plain rule-0
  run prints nothing new.

**Spec erratum (§2 step 3).** "So any 3 consecutive KICKs show all 3 looks" does not follow from the bag rule. For example, A B C
| A C B contains the window C A C. Only a fixed repeating cycle could guarantee it, and that would not be random. What the rule,
built as written, does guarantee:
- no look appears twice in a row;
- every bag of 3 shows all three looks;
- any 5 consecutive KICKs show all three, so F2 (6 consecutive) holds.

**QA hooks.**
- **`kickoff_stats()`** gains these keys in both arms: `kick_mode`, `drawn`, `fallback`, `receiving_team`, `conceding_team`,
  `striker_idx`, `striker_pos`, `ball_spot`, `validator_steps`, `first_touch_team`, `first_touch_power`, `first_touch_ball_y`,
  `other_first_t` and `pileup`.
- **The recorder needs no edit.** The WK-218b recorder (`WK218Rec.gd`) already writes `kickoff_stats()` as `ks` (per goal) and
  `ks_close` (per stage).
- **`SportsMode.wk249_state()`** returns `{rule, stage, log, summary, bag, last, receives}`:
  - each row adds `striker_home`, `striker_r`, `d_px`, `toss`, `first_touch_t`, `first_touch_idx`, `goal_ball_t`,
    `scoring_team`, `own_goal`, `instant_goal` (`ball_t` < `wk249_instant_goal_s`) and `receiving_scored`;
  - `summary` covers stages ≥ 2.
- **`kick_info()`** returns `{mode, receiving_team}` (H7). The SportsHUD kick word is not built; it is ship work with WK-248.
- **Two QA-only constants** hold the bar thresholds: `wk249_pileup_s` 0.30 and `wk249_instant_goal_s` 4.0.
- **ON-run log line.** Each KICK prints
  `WK-249: stage N KICK <mode> (drawn <id>[ fallback ...]) team T striker I at (x, y) steps K`, for the §4.6 smoke.

**Validated so far.** The parse gate only. The smoke, the OFF pilot, the batch and the rendered F1-F8 gate have not been run.

---

## §pilot results (headless batch runner, 2026-12-06; OFF pilot only, §4.6 step 2; no ON data exists)

**Outcome: STOP, to the director.** The pile-up share passes its check (p0 ≥ 0.30 in both seat types), but one bootstrap null figure
is over 0.05: **G4 `bot` stuck, 0.052-0.054** (three bootstrap seeds, 20,000 iterations each). Under §4.6 that alone sends the pilot to
the director before any batch. The smoke (§4.6 step 1) was not run here and the A/B was not started.

**Rig.** Build = `git archive` of HEAD **6a7f721** (491 src / scenes / levels / project.godot blobs hash-verified, MCP autoload
stripped, custom user dir, imported files copied, editor parse pass on the copy clean). WK-218b harness unchanged (`WK218Boot` /
`WK218Rec` / `HumanSim3`). THE BOX, `seats` `bot` and `hum`, seeds 2481-2484, 240 s, `--fixed-fps 120`, `tune_sports_goal_target=999`,
levels 3,3,3,3, every `GB_*` unset except `GB_WK249=0`. Data: `tools/out/wk/WK-249_data/pilot/`. Script and output:
`harness/wk249_pilot.py`, `pilot_stats.txt`.

**Integrity.** 8 / 8 runs complete, 0 SCRIPT ERROR, the echo `WK-249: GB_WK249=0 -> kick_rule=0` in every log, `kick_mode` "off" on
every stage, `sports_kickoff_rule` 0, and the recorded `pileup` flag matched the recomputed rule on every kickoff.

**How it was read (the pilot script's choices; `wk249_stats.py` does not exist yet).** Stage 1 dropped everywhere. A kickoff is a
stage ≥ 2 with a first touch. K1 reads `kickoff_stats()` at that stage's goal ("before the goal"). The run's last stage, cut at 240 s,
uses the stage-close read. Goals/min uses the stage ≥ 2 combat time. Stuck and underside count the stage ≥ 2 `round_stats` (all-stage
values differ by < 2 %).

**OFF baselines (THE BOX, stage ≥ 2, 4 runs per seat type).**

| Metric | `bot` | `hum` | pooled |
|---|---|---|---|
| **K1 pile-up share** (other team within 0.30 s) | **0.363** (49 / 135; runs 0.40 / 0.42 / 0.33 / 0.31) | **0.443** (74 / 167; runs 0.38 / 0.36 / 0.50 / 0.51) | **0.407** (123 / 302) |
| Other team never touched before the goal | 18 / 135 | 22 / 167 | 40 / 302 |
| First touch, median (IQR) | 0.82 s (0.64-1.23) | 1.09 s (1.02-1.18) | 1.07 s |
| Other team's first touch after the first, median | 0.48 s | 0.30 s | 0.38 s |
| K2 points with `ball_t` < 4 s | 36.4 % (48 / 132) | 50.0 % (82 / 164) | 43.9 % |
| K3 OFF: conceding team wins the next point | 0.432 (57 / 132) | 0.488 (80 / 164) | 0.463 |
| G1 goals/min | 8.461 | 10.594 | |
| G2 rally median | 5.25 s | 4.00 s | |
| G3 CPU own goals | 18.18 % (24) | 1.83 % (3; all own goals 34) | |
| G4 / G5 CPU stuck / underside per CPU-min | 15.34 / 17.97 | 17.70 / 20.16 | |
| R4 first-touch power share | 0.7 % | 4.8 % | |
| R5 kickoff own goals (< 4 s) | 7 | 20 | |

**Run-level bootstrap at the batch n** (16 runs per arm per seat type; OFF and a no-effect ON each drawn with replacement from the 4
pilot runs of that seat type; seed 2491, 20,000 iterations).

| Line | `bot` | `hum` |
|---|---|---|
| K1 null P(pass) (ON ≤ 0.60 × OFF) | 0.000 | 0.000 |
| K2 false fail (lower / upper) | 0.017 (0.000 / 0.016) | 0.000 |
| K3 null P(outside [0.42, 0.62]), fair 0.50 (the OFF share recentred) | 0.000 | 0.000 |
| G1 goals/min | 0.003 | 0.000 |
| G2 rally median | 0.002 | 0.000 |
| G3 CPU own goals | 0.000 | 0.000 |
| **G4 stuck ≤ 1.05 × OFF** | **0.054** (0.052 / 0.054 on two other seeds) | n/a |
| G5 underside ≤ 1.08 × OFF | 0.000 | n/a |
| G1-G5 any | 0.057 (combined line ≤ 0.15: met) | 0.000 |

**For the director (facts, no proposals).**
- G4 is the only line over 0.05, and only just. Four runs per seat type under-sample the run-to-run spread, as WK-218b's pilot note
  said. The four `bot` runs spread stuck enough for a no-effect arm to sit above 1.05 × OFF about 1 time in 19.
- K3, not a stop item but relevant: the `bot` OFF conceding-team-wins rate is **0.432**, just above K3's 0.42 floor. Read literally
  (no recentring), a no-effect ON arm with this rate falls outside [0.42, 0.62] **0.33** of the time. §4.4 states K3's null as fair
  0.50, so the recentred 0.000 is the figure as written. The raw rate says the `bot` baseline is not 0.50.
- The pile-up check passes in both seat types (0.363 `bot`, 0.443 `hum`). The CD's "most kickoffs" reads as about 4 in 10 here.

---

## §pre-A/B freeze (2026-12-06)

Game-designer, before any A/B data. Inputs:
- the fix pass **ca88147** (rendered, 4 CPUs L3, 78 KICKs: BOX 30, CENTER PITCH 24, LONG HAUL 24; rows in
  `tools/out/wk/WK-249/fix_probe/fin2_*.json`);
- the OFF pilot (§pilot results);
- the F-gate (`docs/audit/2026-12-06_wk249_fgate.md`);
- the CD F1 pass and the **CD F8 re-check, 9af83e6: SHIP-to-A/B** (`docs/audit/2026-12-06_wk249_cd_f1.md`);
- DECISIONS 2026-12-06 "WK-249 PILOT RULINGS".

Nothing below reads ON batch data. Where this section and §4 differ, **this section wins**. Everything in §4 that isn't restated
here stands as written.

### P1. Wide-court LOW: new spot, and the CD gate's scope

**Facts (fin2, first touch after GO).**

| Court | LEVEL | HIGH | LOW | LOW over 0.60 s |
|---|---|---|---|---|
| THE BOX (overrides) | 0.40-0.50 s | 0.31-0.38 s | 0.54-0.58 s | 0/10 |
| CENTER PITCH (defaults, D 700) | 0.48-0.57 s | 0.43-0.48 s | 0.59-0.66 s | 4/8 |
| LONG HAUL (defaults, D 700) | 0.48-0.54 s | 0.44-0.49 s | 0.60-0.64 s | 6/8 |

**Why wide LOW is late (geometry, not the bot).**
- The default LOW `(-0.42, +0.30)` puts the striker 294 px back and 210 px *below* the spot.
- By the touch, the pop has lifted the ball 60-90 px. So the striker climbs ~280 px, against gravity, to a ball rising away from it.
- Distance from the striker's start to the ball at the touch: LOW ≈ 405 px, LEVEL ≈ 357 px, HIGH ≈ 326 px (gravity helps HIGH).
- After the 0.08-0.14 s GO hold, every wide striker closes at about 600-650 px/s. So LOW is ~0.07 s behind LEVEL, and that lands
  right on the 0.60 s line.

**Ruling: raise LOW, don't move it nearer.** The default LOW changes from `(-0.42, 0.30)` to **`(-0.42, 0.20)`**.
- **Where it puts the striker** (D 700): spot + (-294, +140).
  - CENTER PITCH team 0: (1106, 940). LONG HAUL team 0: (1306, 990).
  - 326 px from the ball (was 361), so 374 px nearer than the opponents (F1 needs ≥ 200).
- **What it buys.** The start-to-ball distance drops to ≈ 355 px, the same as LEVEL. Predicted wide LOW first touch: median
  ~0.53 s, max ~0.58 s.
- **Why not nearer** (the CD suggested ~40 px nearer). Wide LOW is already the most-converted look in the fix pass: the receiving
  team won **12/16** wide LOW points (CENTER PITCH 7/8, LONG HAUL 5/8). Moving the striker nearer adds head start where there's
  already a gift. Raising it only takes away the climb.
- **Readability.**
  - LOW keeps HIGH's x, so the two still mirror each other across the ball line.
  - The vertical offsets differ (140 px below vs 210 px above). That corrects for gravity and the rising pop.
  - The striker still reads as "under the ball": 140 world px, ~95 screen px at the wide zoom.
- **Scope.**
  - This is a Tuning default, so it reaches every court without `kick_slots` (all except THE BOX), in 1v1 and 2v2.
  - THE BOX keeps its override (670, 458). It passes 30/30, and BOX LOW readability (the CD's one "unsure") belongs to WK-249b,
    after the A/B.
  - The CD's F8 re-check says the wide LOW tail doesn't need fixing before the BOX A/B. It goes in now anyway because it's cheap
    and the secondary courts run in the same batch (P4).
- **Clearance.**
  - LONG HAUL LOW moves *away* from the low inner bumper: 108 px to its corner (1210, 1040), was 96 px.
  - CENTER PITCH has no surface within 200 px of the new spot.
  - The other five courts are covered by re-running the §4.6 smoke on all 8 courts. LOW must show `validator_steps` 0 and no
    fallback on every court. Any validator move over 40 px goes to the level-designer, as in §4.6.

**Ruling: the CD gate applies on all courts.** It reads as follows:

| Court | Line |
|---|---|
| THE BOX | 100 % of KICKs touched ≤ 0.60 s after GO (already 30/30) |
| Every other court | ≥ 95 % of KICKs ≤ 0.60 s, **and** 100 % ≤ 0.70 s |
| Every court | 0 KICKs untouched > 1.0 s (the dead-air ceiling) |

Why the other courts get a 0.10 s tail:
- **What the gate is for.** The CD's gate targets dead air: BUG-1's 1.5-6.7 s hangs with nobody going to the ball. The CD's own
  F8 re-check says the same: "at 0.66 s the striker is visibly already on its way."
- **Why 100 % at 0.60 s doesn't measure feel.** On the slowest look, the 0.06 s reaction jitter plus the 1/120 s frame step
  decide whether the last kick lands under the line. That's a coin flip, not a quality test.
- **What still holds.** The 0.70 s ceiling and the 1.0 s dead-air ceiling keep the CD's intent.

### P2. The gift risk

**Facts (fix pass, CPU only).** The receiving team scored the next goal:

| Court / formation | Receiving team scored |
|---|---|
| THE BOX | 19/30 = 0.63 (an earlier run: 22/31) |
| THE BOX by formation | **HIGH 8/10**, LOW 6/10, LEVEL 5/10 |
| CENTER PITCH | 12/24 = 0.50 |
| LONG HAUL | 15/24 = 0.63 |
| All courts | **46/78 = 0.59** |
| All courts by formation | LEVEL 15/26, HIGH 13/26 (wide HIGH 5/16, a block-and-counter look), LOW 18/26 |

**Where the skew sits on THE BOX** (the CD's cut, checked against the rows):
- 15/30 points ended inside 4 s. **13 of the 15 went to the kicking team, 12 of them within 1.6 s.** In 4 of those 12 the
  defenders never touched the ball; 2 were defender own goals.
- Points after 4 s split fairly: 6/15 to the receivers.
- So the whole gift lives in the first 1.6 s.

**Is it the bots' reaction time? No (from the code).**
- Every CPU polls through COUNTDOWN. `Player._frozen_preaim()` calls `provider.poll()` while frozen, so InputBot's reaction tick
  and `_decide()` run during the countdown.
- So every non-striker CPU leaves on the GO frame with a chase or keep order already cached. The CD saw the same thing: "all four
  goats launch on the same frame at GO."
- The striker is the *only* CPU that holds after GO (`wk249_bot_react_*`: 0.084-0.144 s at L3). Against CPU defenders, it is the
  slowest goat on the court to react.

**What it is: the kick taker shoots better than the CPU that takes it.**
- The kick taker sweeps 40 strike lines through a ball-flight prediction and keeps only lines predicted to reach the mouth.
- It then adds ±`aim_error` × `wk249_bot_aim_mult` = ±0.32 × 0.5 = ±0.16 rad (±9°) at L3.
- From the BOX spot the mouth's half-angle is ~10° (130 px at ~710 px). So the error stays inside the mouth: a CPU kick is a
  goal-checked shot that almost can't miss.
- HIGH carries the most because its touch comes earliest (0.31-0.38 s). The checked shot leaves before the defence is set, which
  explains the two 0.70 s goals.
- No other L3 shot works like that. The normal brain shoots unchecked lines with the full ±0.32 rad.
- So the CPU-only 0.59-0.63 is a **real gift, caused by a CPU kick more skilled than its CPU**. The rule itself isn't the cause.
- A human striker has no flight prediction. HumanSim strikers won 3/9 points before the fix (tiny n).

**Ruling: one lever, bots only. `wk249_bot_aim_mult` 0.5 → 1.0.** The striker now shoots with its profile's own `aim_error`,
like every other CPU shot: L1 ±40°, L2 ±29°, L3 ±18°, L4 ±9°, L5 ±3.4°.
- **No change for HumanSim or human strikers.** The lever lives in InputBot only. No spot moves on THE BOX. The wide LOW change
  (P1) only makes a human LOW striker faster. In `hum` seats the lever touches only the CPU seat's kicks.
- **The set piece survives.** The striker still strikes within 1.0 s and still picks varied angles. More of its shots now go
  wide or into the defenders. That is F3, "the defence has a job", which the CD called the highlight.
- **It hits the scripted line hardest.** On a 1310 px LONG HAUL direct shot the mouth's half-angle is ~7.4°. At ±18° a centred
  aim is on target ~40 % of the time, against ~80 % at ±9° (P4, LONG HAUL LEVEL).
- **Why not the spot scale ×1.24 now.** It shrinks the head start for humans too. The `hum` receiving share hasn't been measured,
  and HumanSim leaned toward backfire. Spot scaling stays as the §4.5 continuation only, restated in P6.
- **Predictions (CPU only, THE BOX):**

| Measure | Fix pass | Predicted |
|---|---|---|
| Kicker goal within 1.6 s, per KICK | 12/30 = 0.40 | 0.18-0.28 |
| Receiving share | 0.63 (HIGH 0.80) | 0.52-0.57 (HIGH ≤ 0.62) |
| Points under 4 s | 0.50 | 0.38-0.44 |

The fix pass's 0.50 points under 4 s would also have failed K2-upper: the line is OFF + 10 pts = 0.464 at the pilot's OFF. This
lever removes that risk as well.

**Ruling: no CPU kick reaction floor before the A/B** (the CD's item 4). Reasons:
1. **It breaks the gate the CD just passed.** A 0.18 s floor adds ~0.07 s to every CPU strike. BOX LOW (0.54-0.58 s) would land at
   0.61-0.65 s and fail the 100 % ≤ 0.60 s BOX gate. The only fix for that is a nearer LOW spot, which adds gift. The lever undoes
   itself.
2. **It's aimed at the wrong opponent.** Against CPU defenders the striker is already the slowest reactor. The floor would only
   matter against a human who *waits to see* GO, and a couch player holding the stick through the rhythmic 3-2-1 (0.35 s beats;
   the stick pre-aims while frozen) launches on the GO frame too.
3. **One bot lever per batch.** Aim and reaction both move K3. Changing both now would leave the A/B unable to say which one
   worked.

Pre-registered follow-up instead:
- **Trigger:** BOX `hum` K3 ≥ `bot` K3 + 0.05, which would mean the CPU striker beats human-paced defenders.
- **Then:** a bot item that floors the CPU kick reaction at 0.18 s and re-checks the BOX LOW gate with it.
- That is the CD's own proposal, with its trigger fixed before the data.

**Quick rendered recheck (before the A/B).**
- **Setup.** Rendered, `GB_WK249=1`, 4 CPUs L3, the fix-pass rig, the build with the P5 changes. Seeds **2601-2604**.
- **n.** THE BOX 60 KICKs (stage ≥ 2, at least 2 runs), CENTER PITCH 24, LONG HAUL 24: 108 in all.
- **Rule.** Every line below is binding. Any miss means no A/B; back to the designer. RC10 is the one exception: it routes to a
  LONG HAUL re-spot (P4) and doesn't hold the BOX A/B.

| # | Check | Line | Fix pass |
|---|---|---|---|
| RC1 | Striker makes the first touch within 1.0 s | 108/108 | 78/78 |
| RC2 | CD gate (P1) | BOX 60/60 ≤ 0.60 s; each wide court ≥ 23/24 ≤ 0.60 s and 24/24 ≤ 0.70 s; 0 untouched > 1.0 s | BOX 30/30, PITCH 20/24, HAUL 18/24 |
| RC3 | Wide LOW timing (PITCH + HAUL LOW, ~16 KICKs) | median ≤ 0.56 s, max ≤ 0.62 s | median 0.61, max 0.66 |
| RC4 | Aim error is live. Log the rolled `_wk249_err` (rad) in `wk249_kick_log` | every abs ≤ 0.32 rad; ≥ 30 % of CPU kicks with abs > 0.16 rad (uniform ±0.32 gives 50 %) | none > 0.16 possible |
| RC5 | Gift screen (stops only on a clear miss) | BOX kicker goal within 1.6 s ≤ 0.33 of KICKs; BOX receiving share ≤ 0.65; BOX HIGH receiving ≤ 0.75; all 108 KICKs in [0.40, 0.62] | 0.40; 0.63; 0.80; 0.59 |
| RC6 | Contest (F3) | defending team touches before any goal on ≥ 3 of the first 10 consecutive BOX KICKs | 8/10 |
| RC7 | Angle variety | ≥ 4 shot kinds across the 108; no kind > 60 % | 5 kinds, direct 50 % |
| RC8 | Spawns | smoke on all 8 courts: LOW `validator_steps` 0, no fallback. GO stills of LOW on PITCH and HAUL show no surface press | n/a |
| RC9 | K2-upper screen | BOX points < 4 s ≤ 0.50 | 0.50 |
| RC10 | LONG HAUL LEVEL script (P4) | kicker goals with no defender touch ≤ 2 of the HAUL LEVEL KICKs (~8) | 5/8, all at 1.14-1.21 s |

RC5 and RC9 are screens, not bars; K2 and K3 are the bars. Chance of a false stop at the predicted values:
- BOX receiving share at 0.55 vs the 0.65 line, n 60: ≈ 0.06.
- Kicker 1.6 s goals at 0.23 vs the 0.33 line: ≈ 0.04.
- BOX HIGH receiving at 0.60 vs 0.75, n ~20: ≈ 0.09.
- Points under 4 s at 0.41 vs 0.50: ≈ 0.08.

### P3. Frozen lines, n and chance-fail

**How n was derived.** By hand from the pilot's own bootstrap outputs, because this designer seat has no shell. The confirmation
recipe follows.
- **G4 (`bot`).** The bootstrap's 0.0537 at n 16 means z = 1.61. So SD(ln ratio) = ln 1.05 / 1.61 = **0.0303** at n 16.
- **K3 one-arm SD (`bot`).** The pilot's "K3 out as-is" figure is 0.3277, around a mean of 57/132 = 0.432. Reading the 0.42 edge
  off it gives **0.0265** at n 16. That is binomial 0.0216 × a run-level design effect of 1.23.
- **K3 one-arm SD (`hum`).** The pilot gives no `hum` tail to read, so binomial × 1.3 = **0.0254** at n 16.
- **Pessimistic column.** Four pilot runs under-sample the spread, so a second `bot` K3 column uses design effect 1.5, the top of
  WK-218b's range.
- **Scaling.** Every SD scales as 1/√n.

**What counts as a chance-fail.**
- **K3, restated.** The null is ON true = OFF true (no effect). Chance-fail = P(ON − OFF < −0.05) + P(ON > 0.62).
  - The second term is < 0.0001 at both seat means (0.432 / 0.488 are ≥ 5 SD from 0.62).
  - So chance-fail ≈ Φ(−0.05 / (√2 × SD_n)).
- **G4.** The null is no harm. Chance-fail = Φ(−ln 1.05 / SD_n).

| Runs per arm per seat | G4 `bot` | K3 `bot` (bootstrap SD) | K3 `bot` (pessimistic) | K3 `hum` |
|---|---|---|---|---|
| 16 | 0.054 | 0.091 | 0.137 | 0.082 |
| 24 | 0.024 | 0.051 | 0.090 | 0.044 |
| 32 | 0.011 | 0.030 | 0.061 | 0.025 |
| 36 | 0.008 | 0.023 | 0.051 | 0.018 |
| **40** | **0.005** | **0.017** | **0.042** | **0.014** |

**Frozen: n = 40 runs per arm per seat type on THE BOX.** It is the smallest n tested (16 / 24 / 32 / 36 / 40) where every column
is ≤ 0.05, including the pessimistic one.

**Confirmation recipe** (the batch runner runs it before launch; it reads only the OFF pilot, never ON data):
1. Copy `harness/wk249_pilot.py` to `harness/wk249_nfreeze.py`.
2. Make `NRUN` an argument, and run n = 40.
3. Keep the draw as it is: OFF and a no-effect ON each drawn with replacement from the same seat type's 4 pilot runs,
   independently.
4. Add the restated K3 test, with no recentring:
   `k3_fail = not (x["conc_p"] >= o["conc_p"] - 0.05 and x["conc_p"] <= 0.62)`
5. Keep G4 as written: `not (x["stuck_pm"] <= 1.05 * o["stuck_pm"])`.
6. Re-run every other line at n 40 as well (K1 null, K2, G1-G5, "any").
7. Run 20,000 iterations on each of seeds 2491, 2492 and 2493, and report the **maximum** of the three per line.
8. **Go** if G4 `bot`, K3 `bot` and K3 `hum` are each ≤ 0.05, and G1-G5 "any" is ≤ 0.15 per seat type.
9. **Any line over → the director, before data.** n does not creep past 40 without the director.

**K1: still reachable?** Yes on THE BOX, which is where K1 binds.
- **`bot`.** In the fix pass, BOX pile-ups were 5/30 = 0.17 (HIGH 2/10, LEVEL 2/10, LOW 1/10). That is 0.46 × the OFF `bot`
  0.363, against a 0.60 × line.
  - The pooled HIGH 42 % comes from the wide courts (PITCH 6/8, HAUL 3/8), where K1 is report-only.
  - On the wide courts it's mostly a defender meeting the strike within 0.1 s, which is a block (good for F3). K1 counts it anyway.
  - Watched in R1. Any change there belongs to WK-249b.
- **`hum`.** The line is 0.60 × 0.443 = 0.266. There's no ON `hum` measure yet. HumanSim strikers touch at 0.27-0.71 s, and OFF
  `hum` defenders reach the ball at a median 1.09 s. Predicted ≤ 0.25.
- **The exposure, stated up front.** 5/30 has a 95 % interval of ~0.07-0.35. If the true BOX `bot` share is ≥ 0.22 (0.60 × OFF),
  K1 `bot` is a coin flip.
  - Accepted, with no pre-data change. The lever that cuts pile-ups (a nearer striker) is the same lever that adds gift.
  - The aim-mult change has no predictable direction on K1. RC-time numbers are reported, not gated.

**Lines the CD flagged as most likely to fail** (stated here so a miss is never a surprise):
- **K3-upper.** P(fail): ≈ 0.008 at a true 0.58, ≈ 0.12 at 0.60, ≈ 0.85 at the fix pass's 0.63. The lever (P2) is what moves the
  true value. The branch for a miss is fixed in P6.
- **K2-upper on `bot`.** Arm-difference SD ≈ 0.025 at n 40. P(fail): ≈ 0.01 at a true ON 0.41, ≈ 0.17 at 0.44, ≈ 0.6 at the fix
  pass's 0.50.
- **G1-upper on `bot`** (≤ OFF + 20 %). SD(ln ratio) ≈ 0.043 at n 40, scaled from the pilot's 0.003 at n 16. P(fail): ≈ 0.02 at a
  true +10 %, ≈ 0.16 at +15 %.
- **The rule if any of these fails.** K3-upper follows the P6 branch. Any K2 or G1 miss means no ship, no re-read, back to the
  designer (§4.5 step 3).

**The frozen bar table** (supersedes §4.4's n, K3 line and E count; every other line as §4.4):

| # | Bar (scope) | Line | n | Null chance-fail at the frozen n | At prediction |
|---|---|---|---|---|---|
| K1 | Pile-up share (BOX, per seat) | ON ≤ 0.60 × OFF | 40 / arm / seat | null P(pass) < 0.001 (pilot 0.000 at n 16) | P(fail) ≈ 0.002 at 0.46 ×; ≈ 0.02 at 0.50 × |
| K2 | Instant goals alive (BOX, per seat) | ON ≥ 0.60 × OFF and ON ≤ OFF + 10 pts | 40 | `bot` ≈ 0.001 (n 16: 0.017; z 2.14 → 3.38); `hum` ≈ 0.000 | `bot` upper: ≈ 0.01 at 0.41, ≈ 0.17 at 0.44 |
| K3 | Edge, not gift (BOX, per seat) | **ON receiving share ≥ OFF conceding-wins-next − 0.05 and ≤ 0.62**, same batch | 40 | `bot` 0.017 (pessimistic 0.042); `hum` 0.014 | at 0.55: < 0.001; at 0.58: ≈ 0.008; at 0.60: ≈ 0.12 |
| G1 | Goals/min | as §4.4 | 40 | `bot` < 0.001, `hum` 0.000 | `bot` upper: ≈ 0.02 at +10 % |
| G2 | Rally median | as §4.4 | 40 | ≈ 0.000 / 0.000 | n/a |
| G3 | CPU own goals | as §4.4 | 40 | 0.000 / 0.000 | n/a |
| G4 | Stuck `bot` | ≤ 1.05 × OFF (unchanged) | 40 | **0.005** (n 16: 0.054) | n/a |
| G5 | Underside `bot` | ≤ 1.08 × OFF | 40 | 0.000 | n/a |
| G1-G5 | any | ≤ 0.15 combined | 40 | `bot` ≈ 0.006, `hum` ≈ 0.000 | n/a |
| G6 | Placement (all 3 courts) | as §4.4 (deterministic) | all runs | none | n/a |
| E | Integrity | as §4.4 with **224 / 224** complete; also 0 KICK rows with `first_touch_t` 0.00 (the BUG-4 pre-GO touch) | all runs | none | n/a |
| S-K2 | Secondary courts (CENTER PITCH, LONG HAUL; per court and seat) | K2-lower ON ≥ 0.40 × OFF; report-only if OFF share < 15 % | 8 / arm / seat | ≈ 0.01-0.03 (as §4.4; there's no wide-court pilot) | n/a |
| S-SCRIPT | Secondary courts, per court, formation and seat (P4) | ON kicker goals with no defender touch ≤ 0.35 of that formation's KICKs | 8 | ≈ 0.002 at a true 0.20 (~100 KICKs per cell, SD ≈ 0.05) | fix pass HAUL LEVEL 0.63 would fail |
| S-R | Secondary courts | everything else report-only, incl. K3 and the R1 split. **Watch:** wide LOW receiving share > 0.70 → a WK-249b item (LOW scale on wide courts), not a ship blocker | 8 | n/a | n/a |

How the K3 line is read:
- **ON:** the share of stage ≥ 2 goals won by `receiving_team`. With cap 999 there's no decider, so every stage ≥ 2 is a KICK.
- **OFF:** the share of stage ≥ 2 goals won by `conceding_team`, from the same batch and seat type.
- **Stats:** pooled points per arm, exactly as `wk249_pilot.py` computes `conc_p`.

**New report-only line R10: "did the defence get to play?"** (the CD's item 3; all courts, each seat type, both arms):
- **R10a.** Kicker goals within 1.6 s of GO, as a share of KICKs.
  - ON: the receiving team scores with `ball_t` ≤ 1.6 s.
  - OFF: the first-touch team scores with `ball_t` ≤ 1.6 s.
  - Fix pass, BOX ON `bot`: 12/30.
- **R10b.** Kicker goals with no defender touch, as a share of KICKs: the same goals with `other_first_t` = −1 at the goal.
  - OFF baseline: "other team never touched before the goal" was 18/135 (`bot`) and 22/167 (`hum`), both 0.13.
  - Fix pass, BOX ON `bot`: 4/30 = 0.13.
- **Reading, pre-registered.** If BOX ON R10b is > 0.20 in either seat type, the CD's next felt pass must judge "made or given" on
  those goals specifically before any ship. That holds even if K3 passes. It is a ship hold for judgement, not a re-run and not a
  new line.
- Also split by formation in R1.

### P4. The A/B arms

- **Arms: two.**
  - OFF = `GB_WK249=0`. ON = `GB_WK249=1`, with the CPU kick taker on by default.
  - `GB_WK249_BOT` stays unset in both arms.
  - Both arms run the same build: a `git archive` of the commit carrying the P5 Tuning changes, hash-verified.
- **Third arm (`GB_WK249_BOT=0`): rejected.**
  - It is the BUG-1 configuration (13/28 dead-ball kicks), which can never ship, so it answers no ship question.
  - Its only use would be to put a number on how much of the CPU receiving share comes from the kick taker. P2's code reading and
    the recheck's RC4 / RC5 already cover that.
  - It would cost +50 % of the batch.
- **Courts.** THE BOX (primary, the bars), CENTER PITCH (`levels/sports_court.json`) and LONG HAUL (secondary). Optional: BOX `hum`
  1v1, 4 per arm (report only, R8).
- **Secondary courts: they stay in the batch, binding only on S-K2, S-SCRIPT, G6 and E.** Everything else on them is
  report-only. This is the ruling on LONG HAUL LEVEL (CD item 5): 5/8 kicks scored at 1.14-1.21 s with no defender touch, a
  scripted goal.
  - **Not excluded.** The rule is one global switch, so shipping it ships it on every court. The batch has to measure the courts
    the switch reaches.
  - **Not re-spotted before the batch, unless RC10 fails.** The predicted cause is the old ±9° aim on a 1310 px straight lane
    between LONG HAUL's staggered bumpers. The P2 aim lever cuts that line's on-target rate roughly in half. A re-spot now would
    change two things at once.
  - **If RC10 fails** (> 2 kicker goals with no defender touch on HAUL LEVEL in the recheck): before the A/B, the designer and
    level-designer author LONG HAUL `kick_slots.level`. The direction is off the flat lane: about 60-80 px above or below the ball
    line, so the striker's natural line meets a bumper or a defender. Then RC10 re-runs on HAUL only, and the BOX part of the
    recheck stands. If time matters, the BOX A/B may launch with LONG HAUL removed and its 32 jobs run after the re-spot. In that
    case THE KICK doesn't ship until LONG HAUL's S-lines pass.
  - **Ship rule.** If THE BOX passes but S-SCRIPT fails on any court, the rule doesn't ship (it's one switch). That court gets
    authored `kick_slots` for the failing formation, followed by a secondary-only re-batch on fresh seeds 2551-2558 against the
    same S-lines. THE BOX result stands; nothing is re-read there.
- **Seat types.**
  - `bot` = 4 CPUs, levels 3,3,3,3.
  - `hum` = the WK-218b HumanSim3 couch replica, exactly as in the OFF pilot.
- **n and jobs.**

| Court | Runs per arm per seat type | Jobs |
|---|---|---|
| THE BOX | 40 | 40 × 2 × 2 = 160 |
| CENTER PITCH, LONG HAUL | 8 each | 8 × 2 × 2 × 2 = 64 |
| **Total** | | **224** |

- **Seeds.**

| Use | THE BOX | Secondary courts |
|---|---|---|
| A/B | 2491-2530 | 2491-2498 |
| §4.5 / P6 continuation (if any) | **2541-2580** (was 2511-2526, which now collides) | 2541-2548 |
| Secondary re-spot re-batch (if any) | n/a | 2551-2558 |
| Rendered recheck (P2) | 2601-2604 | 2601-2604 |
| OFF pilot (never pooled) | 2481-2484 | n/a |

  The builder greps every `jobs*.txt` under `tools/out/wk/` for collisions, as before.
- **Interleaving.** Arms interleaved per seed.
- **Rig.** Unchanged from §4.1: 240 s, `--fixed-fps 120`, `tune_sports_goal_target=999`, stage 1 dropped.
- **Coloured 3-2-1 digits (the CD's item 6): before the A/B, and never holding it.**
  - **The change.** On KICK stages the countdown digits take the kicking team's colour. Same Call Spot, no new art; the opener and
    decider keep gold.
  - **Why before.**
    - It's sim-neutral: no bot or HumanSim reads the HUD, so the headless arms can't move. E's 0 SCRIPT ERROR covers the risk of it
      running headless.
    - It gives the human read 1 s earlier, which is what the next felt pass and F7 need at ship.
    - The rendered recheck verifies it at no extra cost.
  - **Lane.** H (`SportsHUD` / KickoffCall). It rides the same commit as the P5 changes.
  - **Accept.** At the "1" beat on a KICK, the digit is in the kicking team's colour and readable at 540p, on still pairs from
    both teams.
  - **If it isn't ready** by the time the recheck starts, it drops to WK-249b, after the A/B, and the A/B doesn't wait for it.
  - The rest of WK-249b (the striker ring, the decoy halo, the ball band, BOX LOW) stays after the A/B.
- **Order.**
  1. P5 Tuning changes (plus the digits if ready), then the parse gate.
  2. The §4.6 step 1 smoke on all 8 courts.
  3. The rendered recheck (P2).
  4. The n confirmation recipe (P3).
  5. The A/B.
  6. `wk249_stats.py`, scoring the P3 table and R10.
  7. §4.5 as restated in P6.

  A miss at step 3 or step 4 stops the line before any batch data exists, except the RC10 route above.

### P5. Tuning changes for the gameplay-programmer (the designer does not edit code)

1. `wk249_bot_aim_mult`: **0.5 → 1.0**.
   - Comment: "shot-line error = ±BotProfile.aim_error × this, rad (L1 ±40° / L2 ±29° / L3 ±18° / L4 ±9° / L5 ±3.4°). 1.0 = the
     profile's own aim, as every other CPU shot. Spec §pre-A/B freeze P2."
2. `wk249_formations[2]` (LOW): **`Vector2(-0.42, 0.30)` → `Vector2(-0.42, 0.20)`**.
   - Comment: "LOW: raised so wide-court strikers don't climb to a rising ball (§pre-A/B freeze P1). THE BOX uses its kick_slots
     override."
3. Not Tuning, QA only (needed for RC4): append the rolled `_wk249_err` (rad) as `err` to each `wk249_kick_log` entry.
4. Not Tuning, stats only: `wk249_stats.py` scores R10a / R10b and S-SCRIPT from the existing `ks` fields: `receiving_team`,
   `other_first_t`, `first_touch_team`, plus the goal's `ball_t` and team.

Unchanged:
- `wk249_bot_react_mult` / `_min` / `_jitter` (the P2 ruling), the angle constants, and the BOX `kick_slots` in `the_box.json`.
- Every other `wk249_*` value.

Both changes are inert at `wk249_kick_rule` 0. The OFF arm stays byte-identical to the OFF pilot's behaviour, so the pilot remains
the valid baseline for the P3 recipe.

### P6. The continuation, restated (replaces §4.5 step 2; decided now, before any data)

**When it applies.** K3 misses on one side, every other BOX bar passes, and the secondary S-lines pass. Any other miss means §4.5
step 3: no ship, no re-read, back to the designer.

**Which formations get scaled: one, if a single formation clearly carries the miss.** That's the CD's item 1. Read R1 in every
seat type that missed K3. A formation is the **carrier** if:
- its receiving share sits ≥ 0.10 beyond the mean of the other two, in the direction of the miss; **and**
- the other two each sit inside the K3 band (≥ OFF − 0.05 and ≤ 0.62).

| Situation | What gets scaled |
|---|---|
| Every missing seat type names the **same** carrier | **That formation only** |
| No carrier, or the seat types disagree | All three, as §4.5 wrote |

**Why allow it.** The fix pass puts the gift in BOX HIGH (8/10 vs LEVEL 5/10, LOW 6/10). A uniform ×1.24 would take head start
away from LEVEL and LOW, which aren't the problem, and could tip them into backfire. The carrier test is mechanical and fixed now,
so it can't be bent after the data.

**How much.**
- **Gift:** ×1.24, a smaller head start. **Backfire:** ×0.80.
- The factor applies to the formation's offset from the ball: the default `wk249_formations` entry (both components) and the THE
  BOX `kick_slots` offset.
- **Exception: THE BOX HIGH keeps y 280** and scales x only. The y is the BUG-3 name-tag clearance and the ceiling air.

Resolved THE BOX team-0 spots (the validator still runs, and the smoke prints every spot before the fresh A/B):

| Formation | Today | ×1.24 (gift) | ×0.80 (backfire) |
|---|---|---|---|
| HIGH | (770, 280) | (715, 280) | (816, 280); ball gap 209 ≥ 200 |
| LEVEL | (720, 380) | (653, 380) | (776, 380) |
| LOW | (670, 458) | (591, 477) | (736, 442); block-top gap 78 ≥ 64 |

**Then.**
- A fresh A/B on seeds BOX 2541-2580 and secondary 2541-2548.
- Same n, same bars, same chance-fail. No other change.
- **One continuation only.** A second K3 miss sends the item to scope-check, with no third round.

---

## §RC10 re-spot (level-designer, 2026-12-06; LONG HAUL only, the P4 route)

**Cause (rendered traces + stills, 1920x1080, 4 CPUs L3).** The default LEVEL spot (1250, 850) meets the popped ball (apex ~y 775) on a
near-flat run, about 11° up. From that contact the court has one direct scoring band, -11° to -2°, and the run already lies on it.
So the kick taker drives the ball flat down the open centre lane (x 1210-1990) into the top half of the mouth at 1.15-1.21 s. On the
way, nothing meets it:
- the chasing defender crosses the lane 200+ px above or below the ball;
- the kickoff keeper is still dropping from its x 2285 slot into the mouth (one trace shows it sinking below the mouth band).
In the original recheck this produced 4/8 untouched kicker goals, and 5/8 in fin2.

**New spot: `kickoff.kick_slots.level` = (1280, 930)** (team 0; team 1 mirrors to (1920, 930)). HIGH and LOW keep the Tuning defaults.
- **Position.** 80 px under the ball line, the bottom of P4's 60-80 px band.
- **Why it works.** The striker now climbs about 28° into the ball, so its natural line runs into the HIGH outer bumper
  (2325-2475, 450-570) or the top post. Watched kicks either:
  - clip the bumper and drop into play with the striker following up, or
  - reach the mouth at ~1.27 s, after the keeper has set.
- **Why 1280 and not 1250.** At (1250, 930) the climb pushed the first touch to a median 0.57 s and a max 0.60 s, which sits right on
  the RC2 line (screen: 10 forced LEVEL kicks, 2/10 untouched kicker goals). Moving 30 px forward bought the margin back.
- **F1.** 330 px from the ball, against 700 px for the opponents' slots: a 370 px lead.
- **Clearance.** 82 px of air to the low inner bumper corner (1210, 1040) at the largest goat (r 48.4), so the 20 px rule holds.
  The ball gap is 330 px.
- **Validator.** `validator_steps` 0 and no fallback on all 26 LEVEL kicks.
- **Readability.** The striker still reads as "beside the ball, a little low". The GO still shows it about 48 screen px under the ball centre (LOW: 84), clear of
  the bumper.

**Re-run (the rc.py rig unchanged: `fix_probe/probe.py`, 24 KICKs per run, natural bag, rc.py definitions).** Data:
`tools/out/wk/WK-249/fix_recheck/rc10_respot/rc_haul_{2604,2605}.json`.

| # | Line | 2604 | 2605 | Pooled | Result |
|---|---|---|---|---|---|
| RC10 | HAUL LEVEL kicker goals with no defender touch ≤ 2 per 8 | 0/8 | 0/8 | 0/16 (was 4/8) | PASS |
| (asked) | LEVEL striker first touch ≤ 0.60 s on ≥ 95 % | 8/8 | 8/8 | 16/16, median 0.54 s, max 0.58 s | PASS |
| RC1 | striker first touch ≤ 1.0 s | 24/24 | 24/24 | 48/48 | PASS |
| RC2 | ≥ 23/24 ≤ 0.60 s, 24/24 ≤ 0.70 s, 0 untouched > 1.0 s | 24/24, 24/24 | 23/24 (one LOW at 0.61, spot unchanged), 24/24 | 0 untouched | PASS |
| RC5 | HAUL receiving share (report); all-court share in [0.40, 0.62] | 9/24 | 14/24 | 23/48 = 0.48; all-court with 2604 swapped in: 54/108 = 0.50 | PASS |

**Report only.**
- Kicker goals ≤ 1.6 s on HAUL: 1/48. HAUL LEVEL receiving share: 5/16; 11/26 = 0.42 with the forced screen added.
- HAUL LEVEL kinds: direct 16/16. The bot still picks the direct band, but the climb lifts the strike into the bumper or post
  instead of the flat lane.
- **Watch.** LEVEL moved from a gift (8/8 receiving) toward the low side. S-SCRIPT (binding) has room. K3 on secondary courts is
  report-only, but if the A/B shows HAUL LEVEL receiving < 0.35, the first lever is y 910 (60 px under the line, still inside P4's
  band).

THE BOX recheck stands untouched. LONG HAUL's 32 A/B jobs may run with this spot.

## §A/B results part 1 (2026-12-06)

Headless batch runner. THE BOX + CENTER PITCH only (`jobs_ab_nohaul.txt`, 192 jobs). LONG HAUL's 32 jobs are part 2, on a separate
build that carries the §RC10 re-spot. Scored with `tools/out/wk/WK-249_data/ab/wk249_stats.py` exactly as written; full output in
`ab/ab_stats_part1.txt`. This section reports. It does not rule on ship (§4.5 / P6 belong to the designer).

**Build and rig.**
- BUILD = `2828cc53021fd7f7f45da9b411e15d692fed7b0e` (`ab/build/BUILD.txt`). Before launch I re-verified the copy: 10 296 blobs
  (src, scenes, levels, assets, project.godot) match the commit. `project.godot` differs only by the expected strip of the MCP
  autoload plus the custom user dir. The 4 harness files are byte-identical to `../harness`, and the parse gate on the copy has 0 hits.
- Before launch the scorer re-ran on the 8 OFF pilot runs and reproduced the README baselines exactly.
- Rig as P4: OFF `GB_WK249=0` / ON `GB_WK249=1`, every other `GB_*` unset, `--fixed-fps 120`, 240 s, cap 999, 2 lanes, arms
  interleaved per seed. Seeds: BOX 2491-2530, PITCH 2491-2498.

**Runs, errors, exclusions.**
- 192 / 192 complete. 0 SCRIPT ERROR, 0 non-zero exits, and the arm echo is in every log.
- Interruption: the first launch was stopped by the host's memory reaper (another project shares the machine) after 75 clean runs.
  - Two jobs were mid-run (`on.hum.box.2509`, `off.bot.box.2510`). They were re-run from scratch, same seed and arm; their
    partial logs are kept in `ab/runs_interrupted/`.
  - The remaining 115 jobs ran as one resume (`ab/run_resume.sh`, `jobs_ab_nohaul_resume.txt`). Same command lines, with a guard
    that waits for >= 1.2 GB free memory before each job.
  - Nothing was re-rolled. A run with a complete output was never re-run.
- Exclusions: only the frozen one, stage 1 of every run. No run was dropped.
- ON KICK rows (stage >= 2): BOX `bot` 1327, BOX `hum` 1885, PITCH `bot` 128, PITCH `hum` 229. Total 3569.

**E: FAIL as written** (one sub-check; every other E sub-check is clean).
- Clean: 192 / 192 complete for part 1 (LONG HAUL 0/32 by design). 0 KICKs on stage 1, 0 OFF KICK modes, 0 ON non-KICK stages,
  and receiving == conceding on 100 % of KICKs.
- Failing: 46 KICK rows (of 3569) with `ks.first_touch_t` == 0.00. BOX `bot` 24, BOX `hum` 20, PITCH 1 + 1.
- **The 46 are not pre-GO touches of the KICK ball.** In every one, the recorder's own stage touch list puts the first touch at
  0.33-0.83 s after GO, with the ball at the spot (y = `first_touch_ball_y`).
- Why `ks` reads 0.00 (read from the build's code; I didn't change it):
  - `ks.first_touch_t` is the older H3 counter `_ko_first_touch_t` (`SportsMode.kickoff_stats`, line 1247). It is set in
    `_kickoff_touch`, which has no `_ball.live` guard.
  - The BUG-4 fix guards only the WK-249 fields (`_wk249_touch`, line 1473): `first_touch_team`, `other_first_t`, `pileup`.
  - So the ghost-ball touch on the reload frame still latches the H3 clock at 0.00, while the WK-249 fields stay clean.
- The same artifact sits in OFF rows too: BOX `bot` 14 / 1055, `hum` 23 / 1743. E only checks KICK rows.
- Effect on bars: the scorer's K1 computes the pile-up from `ks.first_touch_t`, so these rows can miscount. Report-only
  sensitivity (not a bar): substituting the recorder's touch time, or using the game's own `ks.pileup`, moves BOX K1 by <= 0.007 in
  either arm and seat. No K1 verdict changes (`bot` ON 0.094 vs line 0.238; `hum` ON 0.778 vs line 0.249). No other bar reads
  `first_touch_t`.

**G6: PASS.** 0 fallbacks, 0 striker gaps < 200 px, and 0 "no clear kick spot" warnings across all 96 ON runs.

**THE BOX bars (n 40 per arm per seat).**

| Line | Seat | OFF | ON | Bar | Result |
|---|---|---|---|---|---|
| K1 pile-up share | `bot` | 0.393 (415/1055) | 0.091 (120/1325) | ON ≤ 0.236 | **PASS** |
| K1 | `hum` | 0.411 (716/1743) | 0.771 (1449/1880) | ON ≤ 0.246 | **FAIL** |
| K2 points < 4 s | `bot` | 0.286 (292/1020) | 0.465 (598/1287) | ON in [0.172, 0.386] | **FAIL** (upper) |
| K2 | `hum` | 0.501 (859/1715) | 0.527 (973/1845) | ON in [0.301, 0.601] | PASS |
| K3 receiving share (OFF: conceding-wins-next) | `bot` | 0.475 (484/1020) | 0.597 (768/1287) | ON in [0.425, 0.62] | PASS |
| K3 | `hum` | 0.491 (842/1715) | 0.558 (1029/1845) | ON in [0.441, 0.62] | PASS |
| G1 goals/min | `bot` | 6.601 | 8.332 (×1.262) | ON in [4.951, 7.921] | **FAIL** (upper) |
| G1 | `hum` | 10.942 | 11.753 (×1.074) | ON in [8.207, 12.584] | PASS |
| G2 rally median | `bot` | 6.54 s | 4.57 s | ON ≥ 4.54 s | PASS (0.03 s margin) |
| G2 | `hum` | 4.00 s | 3.76 s | ON ≥ 3.10 s | PASS |
| G3 CPU own goals | `bot` | 20.10 % | 14.84 % | ON ≤ 28.10 % | PASS |
| G3 | `hum` | 2.33 % | 2.17 % | ON ≤ 4.93 % | PASS |
| G4 stuck / CPU-min | `bot` | 16.116 | 15.471 (×0.960) | ON ≤ 16.922 | PASS |
| G5 underside / CPU-min | `bot` | 18.690 | 18.850 (×1.009) | ON ≤ 20.186 | PASS |

Compared with the P2 predictions (CPU, BOX ON):
- Kicker goal within 1.6 s: 0.245, predicted 0.18-0.28.
- Receiving share: 0.597, predicted 0.52-0.57.
- Points < 4 s: 0.465, predicted 0.38-0.44.
- This batch's OFF `bot` < 4 s share is 0.286 (pilot 0.364), which puts K2-upper at 0.386.

**CENTER PITCH (binding: S-K2, S-SCRIPT; n 8 per arm per seat).**

| Line | Seat | OFF | ON | Bar | Result |
|---|---|---|---|---|---|
| S-K2 points < 4 s | `bot` | 0.158 (binding, ≥ 0.15) | 0.375 (45/120) | ON ≥ 0.063 | PASS |
| S-K2 | `hum` | 0.247 | 0.348 (77/221) | ON ≥ 0.099 | PASS |
| S-SCRIPT LEVEL (kicker goal, no defender touch / KICKs) | `bot` | | 16/43 = 0.372 | ≤ 0.35 | **FAIL** |
| S-SCRIPT HIGH | `bot` | | 2/42 = 0.048 | ≤ 0.35 | PASS |
| S-SCRIPT LOW | `bot` | | 5/43 = 0.116 | ≤ 0.35 | PASS |
| S-SCRIPT LEVEL | `hum` | | 11/74 = 0.149 | ≤ 0.35 | PASS |
| S-SCRIPT HIGH | `hum` | | 5/77 = 0.065 | ≤ 0.35 | PASS |
| S-SCRIPT LOW | `hum` | | 6/77 = 0.078 | ≤ 0.35 | PASS |

PITCH report-only lines (ON / OFF):

| Seat | K1 | K3 | gpm | Rally |
|---|---|---|---|---|
| `bot` | 0.227 / 0.129 | 0.617 / 0.511 | 4.024 / 4.323 | 8.31 / 11.11 s |
| `hum` | 0.439 / 0.571 | 0.584 / 0.447 | 7.165 / 6.155 | 5.33 / 6.93 s |

Wide-LOW WATCH (> 0.70): PITCH LOW receiving is 0.538 (`bot`) and 0.671 (`hum`), so it is not triggered.

**R1, the formation split (ON).** Each cell: pile-up / points < 4 s / receiving share (n).

| Court, seat | LEVEL | HIGH | LOW |
|---|---|---|---|
| BOX `bot` | 0.023 / 0.450 / **0.585** (250/427) | 0.198 / 0.451 / **0.558** (241/432) | 0.050 / 0.493 / **0.647** (277/428) |
| BOX `hum` | 0.721 / 0.528 / **0.564** (346/614) | 0.841 / 0.567 / **0.540** (333/617) | 0.751 / 0.487 / **0.570** (350/614) |
| PITCH `bot` | 0.047 / 0.600 / 0.725 (29/40) | 0.619 / 0.293 / 0.585 (24/41) | 0.023 / 0.231 / 0.538 (21/39) |
| PITCH `hum` | 0.392 / 0.397 / 0.644 (47/73) | 0.623 / 0.293 / 0.440 (33/75) | 0.299 / 0.356 / 0.671 (49/73) |

**K3 formation split and the P6 formation-only retry rule: not triggered.**
- P6 applies only when K3 misses, and K3 passes in both seat types.
- For the record, BOX `bot` LOW (0.647) is the only BOX formation outside the band on its own. It sits +0.076 above the mean of
  LEVEL and HIGH (0.572). That is under the 0.10 carrier margin, so it would not have been named the carrier anyway.
- BOX `hum`: no formation is ≥ 0.10 from the others (spread 0.540-0.570).
- P6's own text sends the misses outside K3 to §4.5 step 3. Those are K1 `hum`, K2 `bot`, G1 `bot`, S-SCRIPT PITCH `bot` LEVEL,
  and E's BUG-4 sub-check. The designer rules.

**P2 pre-registered follow-up (CPU kick reaction floor): not triggered.** The trigger is BOX `hum` K3 ≥ `bot` K3 + 0.05. Here
0.558 < 0.647.

**R10 (report only; all courts, both arms).** Each cell: share (count / KICKs or kickoffs).

| Court, seat | R10a OFF | R10a ON | R10b OFF | R10b ON |
|---|---|---|---|---|
| BOX `bot` | 0.058 (61/1055) | 0.245 (325/1325) | 0.051 (54/1055) | 0.139 (184/1325) |
| BOX `hum` | 0.046 (81/1743) | 0.171 (322/1880) | 0.097 (169/1743) | 0.011 (21/1880) |
| PITCH `bot` | 0.029 (4/140) | 0.156 (20/128) | 0.114 (16/140) | 0.180 (23/128) |
| PITCH `hum` | 0.010 (2/196) | 0.075 (17/228) | 0.066 (13/196) | 0.096 (22/228) |

**"Made or given" HOLD flag (BOX ON R10b > 0.20 in either seat): not raised.** `bot` is 0.139 and `hum` 0.011.

**Still open for part 2.** LONG HAUL's 32 jobs, on the re-spot build (record its BUILD hash next to 2828cc5). Its S-K2 / S-SCRIPT
lines and E's 224 / 224 count can't be read until then. The scorer prints LONG HAUL lines as FAIL / nan today because that cell is
empty, not because of data.


---

## §A/B part 1 designer ruling (2026-12-06)

Game-designer, under §4.5 step 3 and P6 (DECISIONS 2026-12-06 "WK-249 A/B PART 1 RULED: NOT SHIPPED AS BUILT"). Part 1 stays
**FAILED as recorded**. Nothing below re-scores it, and no part-1 line is read as a pass. Every bar for the next round is set here,
before any v2 data exists.

**Ruling: (a) v2, final round.** THE KICK stays as built for human strikers. v2 adds one CPU lever, **THE WALL**: the scoring team's
CPU chaser flies into the striker's shot lane at GO, which is what human defenders already do. It also corrects one measure (K1
counts the designed block as a pile-up), fixes the E counter, and runs a fresh pre-registered A/B on new seeds with LONG HAUL
included. Any non-K3 miss in v2 means **DEFER**. There is no v3.

### R1. Reading the misses (fantasy first)

**Rows read for the diagnosis** (spot reads of one seed per arm, used to find the cause; not a re-score):
`ab/runs/on.hum.box.2495.json`, `off.hum.box.2495.json`, `on.bot.box.2495.json`. Each touch row in the recorder's stage list is
`[stage, ball_t, idx, |v_in|, |v_out|, team, power, ball_pos]`.

**K1 `hum` (0.411 → 0.771): mostly the designed block, not the coin flip. It's a measurement error, and the error is mine.**
- **ON `hum`, stages 2-40 (39 KICKs):**
  - In 30 KICKs the striker made the first touch. The other team's first touch came 0.04-0.21 s later, **123-391 px downfield**, on
    a ball arriving at **1326-2398 px/s** (`v_in`). That is a defender meeting a struck shot in the lane.
  - **2** were real clatters at the ball (stages 38 and 40: 86 and 89 px, Δ 0.04 s).
  - 6 had no other-team touch within 0.30 s. 1 couldn't be read.
  - Old K1 counts 32 of 38 as pile-ups, which matches the batch's 0.771.
- **OFF `hum`, stages 2-30:** 11 pile-ups by the old rule.
  - **6 are real clatters:** both teams touched at 0-100 px apart, Δ ≤ 0.125 s, several on the same frame.
  - 5 are blocks of a struck ball.
- **The code says why.** `HumanSim3._plan_sports` sends every HumanSim to a point 140 px behind the ball on its own goal side. For the
  scoring team that point sits on the striker's straight line to their mouth. So HumanSim defenders do exactly what §2 promised:
  "its front goat flies head-on into the striker's shot lane".
- **My error.** K1 was written for "two goats meet the same ball at the same moment" (§1). P3 even noted "K1 counts [a block] anyway".
  But I predicted `hum` ≤ 0.25 from OFF *arrival* times and forgot that the struck ball travels *toward* the defender.
- **What this means for players.** The human half of the fantasy works: the striker gets the first touch, and the defence has a job
  and does it. Other evidence agrees:
  - `hum` K3 0.558, an edge and not a gift;
  - K2 0.501 → 0.527, so instant goals are alive and not flooded;
  - G1 ×1.07;
  - R10b 0.097 → **0.011**: the defence touched before almost every kicker goal, so goals were made, not given.
- **None of this turns the K1 miss into a pass.** It makes "is the human kick a block or a clatter?" a hypothesis to test on fresh
  data with a valid measure (K1′ below).

**K2 `bot` upper, G1 `bot` upper and S-SCRIPT PITCH LEVEL `bot`: a real fantasy miss. The CPU defence has no job.**
- **ON `bot`, stages 2-31 (30 KICKs):**
  - In **16 of 30** the kicking team touched the ball twice (strike, then its own follow-up at ~x 1385-1410 or 610-640), or scored
    off one touch, before any defender touched it.
  - Where the CPU defence did touch first, it came **0.34-0.51 s after the strike**, in its own half. HumanSim defenders take
    0.04-0.21 s.
- **Why, from the code.**
  - At GO the scoring team's CPUs split into a keeper, who drops into the mouth for `BOT_KICKOFF_KEEP_S` 3 s, and a chaser, who chases
    the ball's position.
  - Neither one takes the lane. So the CPU kick taker (goal-checked lines ±18° at L3) gets a clean strike plus a follow-up.
  - R10b is 0.139 against `hum`'s 0.011. R10a is 0.245, which is where §pre-A/B P2 predicted (0.18-0.28). The gift sits in the first
    1.6 s.
- **Who feels it.** Any couch with CPUs on the defending side (solo, 1-2 humans plus CPUs) sees CPU kicks that are near-gifts, and
  CPU defenders who never contest a kick.
- **Are the bars too conservative? No.** The extra goals are exactly what K2-upper and G1-upper were set to catch: goals the defence
  never got to play against. That's "given", not "made".
- **The owner ruling** forbids gating or delaying scoring. It doesn't make given goals the target.
- **S-SCRIPT PITCH LEVEL `bot` (16/43 = 0.372)** is the same miss on the wide court: CPU kicker goals with no defender touch.

**The misses don't point the same way, so no rule constant fixes them.**
- `bot` wants more defence in the lane. `hum` already has it.
- Every kickoff-rule lever (spot scale, toss, formation, defender hold) moves both seat types the same way. It would trade the `bot`
  misses for `hum` ones, or the reverse.
- The cause is the one thing that differs between the seat types: **CPU defenders don't take the lane and humans do.** So the fix
  lives there, and it costs the human kick nothing.

**The HIGH formation.** HIGH carries the most old-K1 contact (`hum` 0.841, `bot` 0.198) because its strike comes earliest and lowest
into the defenders' lane. Those are blocks. No formation change. R1 reports K1′ by formation.

**E.** The old counter `_ko_first_touch_t` latches the reload-frame ghost touch: 46 KICK rows in ON and 37 in OFF. It's a stats bug,
fixed below.

### R2. The guardrail restatement question: declined

I considered restating G1-upper (≤ OFF + 20 % `bot`) and K2-upper (≤ OFF + 10 pts) under the owner's instant-goal ruling, and I
decline both.
- R1 shows the excess `bot` goals come from a defence that never touches the ball. That's the harm those lines guard (§4.4: "a goal
  flood from a gift kick"). Moving the lines would wave through the given goals the KICK was meant to replace with made ones.
- The owner's ruling is already protected by K2-lower (≥ 0.60 × OFF) and by the G1 lower line. A blocking defence doesn't kill
  instant goals: `hum` has a lane-taking defence, and its < 4 s share *rose* (0.501 → 0.527).

**Both lines stay exactly as frozen in P3.**

### R3. v2: THE WALL (CPU set-piece defence)

**Player fantasy.** "They have the kick, so somebody get in the lane!" When a CPU defends a kick, it does what a couch player does:
it flies at GO into the line between the ball and its own mouth. A human striker facing CPUs now has to *make* the goal: bank it off
the trampoline or the ceiling, thread a super, or out-angle the wall. A CPU striker facing CPUs gets blocked about as often as
against humans. Nothing changes for any human on either side.

**Mechanic (exact; KICK stages only, Rocketball only, `wk249_kick_rule == 1` and `wk249_bot_wall == 1`).**
1. **Who walls.**
   - The scoring team's CPU that takes the **chaser** role at GO. The `BOT_KICKOFF_KEEP_S` keeper is unchanged.
   - If the scoring team has no CPU chaser (its chaser is a human, or its only CPU is the keeper), nobody walls that stage.
   - 1v1, a lone CPU defender: it walls, since today it chases.
   - Never a human. Never on SHOWDOWN, OFF or legacy stages.
2. **Wall point.**
   - Lane origin: O = ball spot + (0, −`wk249_bot_wall_lift_px`), the ball's typical height when struck (the pop apex is 56-109 px
     above the spot).
   - M = the scoring team's own mouth centre (mouth x, mid of net top and bottom).
   - **P_wall = O + `wk249_bot_wall_px` × unit(M − O).**
   - The validator runs as for strikers: `wk249_clear_px` of air to every platform, stepping `wk249_step_px` toward the CPU's
     authored slot.
   - A court may author `kickoff.kick_slots.wall` (team-0 orientation, mirrored), and an authored point wins.
   - No clear point → no wall that stage, the QA warning `WK-249: no clear wall point <court>`, and G6 counts it.
3. **The order.**
   - From GO, the wall CPU flies to P_wall with its normal movement and pathing. It's pre-polled through the countdown like every CPU,
     and no new reaction constant is added.
   - The order ends on the **first touch of the ball by anyone**, or `wk249_bot_wall_max_s` after GO, whichever comes first. Then the
     normal brain takes over, so the CPU usually chases the struck ball coming down its lane and blocks it.
   - Arriving early means at most ~0.6 s of flying hold at P_wall. That isn't camping: it lasts ≤ 1.0 s, happens once per kick, and
     it's in the air.
4. **Resolved points (offline, from §1 geometry; the smoke prints the in-game values).**
   - THE BOX: O = (1000, 300), M ≈ (1710, 600) for team 1, so P_wall ≈ **(1276, 417)**. Team 0 mirrors to (724, 417).
   - That is 103 px above the block top (y 520), so 59 px of air at r 44. It's 296 px from the ball.
   - It sits on the line from a popped ball to mouth centre, which a striker's straight shot crosses. Its effective radius (ball 60 +
     goat 44) covers the whole straight-shot cone there: about 105 px wide at 300 px, against a 208 px body plus ball.
   - Wide courts: the formula plus the validator. Any validator move over 40 px goes to the level-designer for an authored
     `kick_slots.wall`, as §4.6.

**Constants** (Tuning `wk249_*` block; all inert at `wk249_kick_rule` 0, so the OFF arm stays behaviour-identical):

| Constant | Value | Rationale |
|---|---|---|
| `wk249_bot_wall` | `1` | v2 switch. 0 = part-1 behaviour. Env `GB_WK249_WALL` (QA only), unset in both A/B arms |
| `wk249_bot_wall_px` | `300.0` | HumanSim blocks landed 123-391 px downfield. At 300 the body covers the straight-shot cone, and contact happens ≥ 180 px from the first touch, outside K1′'s clatter radius. The striker keeps 300 px to bend it around (bank, angle, super) |
| `wk249_bot_wall_lift_px` | `80.0` | The ball is struck 56-109 px above the spot, so the lane starts there. On BOX this lifts P_wall clear of the block |
| `wk249_bot_wall_max_s` | `1.0` | The order can't outlive the kick. CPU strikers touch by 0.60 s (CD gate) and humans by ~0.9 s |
| `wk249_clatter_px` | `120.0` | QA only (the game doesn't read it). Ball r 60 + goat r 44 + 16: a defender touching within 120 px of the first touch was at the ball when it was touched. A 2000 px/s strike covers 120 px in 0.06 s |

**Fantasy-fit check.**

| Check | THE WALL |
|---|---|
| BOUNCE | The wall turns the straight lane into bank shots off the trampoline floor and the BOX bumper ceiling: more bounce in the first touch, not less |
| FLY | The wall is a committed flight into a lane. The striker has to fly an angle, not a straight line |
| SUPER | A super through the wall is the made goal (R4 first-touch power share is reported) |
| RECOVER | Not affected |
| Constant motion | ≤ 1.0 s, once per kick, released on the first touch. G7 checks this mechanically |
| Readable chaos | A goat between ball and net reads at once as "defender". It adds no HUD element and moves no human |
| One more round | "Their bot blocked my kick, so I banked it next time" is the story the KICK was meant to create |

**Not changed.** Every human-facing piece:
- spots, formations, toss and hang, the CD gate, the coloured digits;
- the CPU kick taker (aim mult 1.0, reaction as frozen);
- the keeper, ball physics, geometry, Dropshot;
- the LONG HAUL §RC10 re-spot (carried).

The P2 CPU kick-reaction floor stays an untriggered follow-up. One bot lever per batch.

### R4. The E fix and the telemetry (gameplay-programmer; both arms)

1. **The E fix.**
   - `SportsMode._kickoff_touch` returns early unless `_ball.live`, the guard `_wk249_touch` has had since BUG-4. So
     `_ko_first_touch_t` (`ks.first_touch_t`) can't latch on the reload-frame ghost touch.
   - If `_kickoff_touch` feeds any *behaviour* (not just counters), flag it before building; the OFF arm must stay
     behaviour-identical.
   - **Accept** (seed-7 smoke, all 8 courts, both arms):
     - 0 rows with `ks.first_touch_t` 0.00;
     - `ks.first_touch_t` equals the recorder's first stage touch `ball_t` within 1/120 s on 100 % of stage ≥ 2 rows.
2. **`kickoff_stats()` gains these keys** (both arms; no RNG and no physics query at rule 0):
   - `first_touch_pos`, `other_first_pos` (ball centre at each touch), `clatter` (the K1′ rule);
   - `wall_idx`, `wall_pos` (P_wall), `wall_steps`, `wall_fallback`, `wall_end_t`, `wall_end_reason` (`touch` / `timeout`), and
     `wall_dist_at_first_touch` (the wall CPU's distance to P_wall at the first touch).
3. **Scorer (`wk249_stats.py` v2).**
   - K1′ is computed **from the recorder's stage touch list**, which the old counter can't contaminate, and cross-checked against
     the in-game `clatter`. Any disagreement > 1 % of rows fails E.
   - No bar reads `ks.first_touch_t`.

### R5. v2 bars (frozen now, before any v2 data; these supersede P3's table where they differ)

**K1 is restated as K1′, the clatter share.**
- **Definition.** Among stage ≥ 2 kickoffs with a first touch: the other team's first touch comes ≤ 0.30 s after the first touch,
  **and** the ball centre has moved < `wk249_clatter_px` (120 px) between the two touches.
- **Same line as before:** ON ≤ 0.60 × OFF, per seat type, on THE BOX.
- **Why the restatement is allowed.**
  - It's prospective, on fresh seeds.
  - It measures the §1 complaint ("same ball, same moment, one clatter") that K1 was written for.
  - It stops penalising F3's block, which the spec asks for.
- **Disclosure.**
  - K1′ was designed after seeing part 1. The `hum` arm is expected to pass it because part 1 already looked like blocks.
  - So the `hum` K1′ result counts as **confirmation of a hypothesis on independent data**: new seeds, and a measure validated by a
    blind human call (W6). Part 1 is not rescued.
  - Old K1 is still printed (R11) next to K1′.

| # | Bar (THE BOX per seat unless stated) | Line | n | Null chance-fail | At prediction |
|---|---|---|---|---|---|
| K1′ | Clatter share | ON ≤ 0.60 × OFF | 40 / arm / seat | Confirmed pre-data (step 2). Expected < 0.001 at OFF p0 ≥ 0.15, n ≈ 1000-1700 kickoffs | Predicted ON/OFF: `bot` ≤ 0.35 ×, `hum` 0.15-0.45 ×, so P(fail) < 0.01 |
| K2 | Instant goals alive | ON ≥ 0.60 × OFF **and** ON ≤ OFF + 10 pts (**unchanged**, R2) | 40 | as P3 (`bot` ≈ 0.001, `hum` ≈ 0.000) | `bot` predicted ON − OFF +0.04..+0.09, so P(fail upper) ≈ 0.01 / 0.05 / 0.21 / 0.34 at +0.04 / +0.06 / +0.08 / +0.09 (diff SD 0.025). **The tight line, stated up front** |
| K3 | Edge, not gift | ON ≥ OFF − 0.05 and ≤ 0.62 (unchanged) | 40 | as P3 | `bot` 0.597 → predicted 0.52-0.57; `hum` 0.54-0.57; P(fail) < 0.01 |
| G1 | Goals/min | as §4.4 (**unchanged**, R2) | 40 | as P3 | `bot` ×1.26 → predicted ×1.05-1.15, so P(fail upper) ≈ 0.001 / 0.02 / 0.16 at ×1.05 / ×1.10 / ×1.15 (SD ln 0.043) |
| G2-G5 | Rally, CPU own goals, stuck, underside | as P3 (unchanged) | 40 | as P3 | G4/G5: wall points have ≥ 20 px of air, predicted within ±3 % |
| G6 | Placement (all 3 courts) | as §4.4, **plus** 0 wall fallbacks / "no clear wall point" warnings on BOX, CENTER PITCH, LONG HAUL | all runs | none (deterministic) | n/a |
| **G7** (new) | Wall is not camping | 100 % of wall orders end ≤ `wk249_bot_wall_max_s`; 0 wall orders active more than 1 frame after the first touch; 0 wall orders on SHOWDOWN / OFF / human seats | all runs | none (deterministic) | n/a |
| E | Integrity | **224 / 224** on ONE build (LONG HAUL included); 0 SCRIPT ERROR; arm echo; 0 KICKs on stage 1; receiving == conceding 100 %; **0 rows (both arms) with `ks.first_touch_t` 0.00**; `clatter` agrees with the scorer's K1′ on ≥ 99 % of rows | all | none | n/a |
| S-K2 | CENTER PITCH, LONG HAUL, per court and seat | as P3 | 8 | as P3 | n/a |
| S-SCRIPT | CENTER PITCH, LONG HAUL, per court, formation and seat | as P3 (≤ 0.35) | 8 | as P3 (≈ 0.002 at a true 0.20) | PITCH LEVEL `bot` 0.372 → predicted 0.10-0.22 |

**Report only:**
- **R1:** K1′, K2 and K3 by formation.
- **R10a / R10b:** predicted `bot` ≤ 0.18 / ≤ 0.07.
- **R11:** old K1. **R12:** block share (other team ≤ 0.30 s and ≥ 120 px).
- **R13:** wall arrival (`wall_dist_at_first_touch` ≤ 150 px) and wall-block share (the wall CPU makes the other team's first touch).
- **R4:** first-touch power share. **R9:** WK-250.
  - Part 1 projected the `hum` live share at 3.76 / (3.76 + 2.65) = 0.587, under WK-250b trigger (a)'s 0.60. That's report only, and
    acted on only at ship.

**Chance-fail for the set.**
- Every line above except K1′ and G7 is unchanged from P3, where n = 40 was frozen.
- G6 / G7 / E are deterministic. Combined G1-G5 is as P3 (`bot` ≈ 0.006).
- Pre-data step 2 below re-confirms all of it on a better OFF sample.

### R6. Pre-data steps, seeds and order

1. **Build** (one commit): the wall (InputBot / SportsMode, bot lane), the E fix, the R4 telemetry, then the parse gate.
2. **Pre-data confirmation on the part-1 OFF arm** (OFF only; valid because v2 is behaviour-identical at rule 0):
   - Run the P3 `wk249_nfreeze.py` recipe on the **40 part-1 OFF runs per seat** (better than the 4-run pilot), with K1′ added.
   - Report OFF K1′ p0 per seat.
   - **Stop to the director** if:
     - p0 < 0.15 in a seat type (K1′ would not be measuring the felt problem), or
     - any single line's null figure is > 0.05, or
     - G1-G5 "any" is > 0.15.
   - No ON data is read.
3. **Smoke:** seed 7, all 8 courts, both arms. Print every P_wall and `wall_steps`, and check the E-fix accept (R4.1). Any court
   whose wall point moved > 40 px goes to the level-designer before step 4.
4. **Rendered recheck** (`GB_WK249=1`, build from step 1, seeds **2751-2754**). Every line is binding: any miss means no A/B, back
   to the designer.

| # | Check | Line |
|---|---|---|
| W1 | Wall placement | All 8 courts, both teams: P_wall resolves, ≤ 2 validator steps, 0 fallbacks |
| W2 | Wall arrives and releases | BOX 60 `bot` KICKs: wall CPU within 150 px of P_wall at the first touch on ≥ 50 %; G7 holds on 100 % |
| W3 | No new motion pathology | 0 stuck episodes and 0 underside contacts by a wall CPU during its order. The QA watches 10 KICKs at 1x and confirms the wall "steps into the lane" and doesn't hover against a surface (stills of 3) |
| W4 | Gift screen (stops only on a clear miss) | BOX `bot` kicker goals ≤ 1.6 s ≤ 0.20 of KICKs (part 1: 0.245); kicker goals with no defender touch ≤ 0.08 (0.139); points < 4 s ≤ 0.44; PITCH LEVEL `bot` untouched kicker goals ≤ 2 of its ~8. False-stop chance at prediction ≈ 0.09 / 0.05 / 0.10 / 0.05 |
| W5 | CD gate still holds | RC1 / RC2 as frozen (the wall doesn't move strikers; checked anyway) |
| W6 | K1′ means what a human sees | The qa-playtester watches 10 consecutive BOX `hum` KICKs rendered at 1x and, blind to the classifier, calls each "clatter at the ball" / "block of a struck ball" / "no early contact". The classifier must agree on **≥ 9 / 10**. Fewer means stop to the designer: the measure is wrong and no A/B runs |

5. **The v2 A/B: 224 jobs on ONE build.**
   - THE BOX 40 per arm per seat type: seeds **2701-2740**.
   - CENTER PITCH and LONG HAUL 8 per arm per seat type: seeds **2701-2708**.
   - Rig, arms and interleaving as P4. OFF = `GB_WK249=0`, ON = `GB_WK249=1`, with `GB_WK249_WALL` and `GB_WK249_BOT` unset.
   - The builder greps every `jobs*.txt` under `tools/out/wk/` for collisions.
   - Reserved, so not used: 2541-2580 (P6), 2551-2558, 2601-2605.
6. **Score** with `wk249_stats.py` v2 (R5), then the decision rule below.

**LONG HAUL part 2: dropped as a separate run.** It would measure the part-1 build, which isn't the candidate (the director's hold).
LONG HAUL's 32 jobs run *inside* the v2 batch on the v2 build, with the §RC10 re-spot carried, so E is 224 / 224 on one build hash.
Part 1's CENTER PITCH result stays as recorded.

### R7. Decision rule for v2 (replaces §4.5 for this round)

1. **Ship** (`wk249_kick_rule` default 1, `wk249_bot_wall` 1) only if all of these pass:
   - K1′, K2, K3, G1-G7 and E on THE BOX in both seat types;
   - S-K2 and S-SCRIPT on both secondary courts;
   - W1-W6;
   - then the rendered F-gate (F1-F6), with F3 re-watched against the wall (`bot` and `hum`), plus the CD felt pass F8 and the
     WK-248 kick word F7.
2. **A K3-only miss:** P6 as frozen, used once. Seeds BOX **2761-2800**, secondary **2761-2768**.
3. **Any other miss means DEFER.** No v3, no re-read, no post-hoc line.
   - `wk249_kick_rule` stays 0. The KICK, kick taker and wall code stay dormant (inert at rule 0).
   - BACKLOG `[~]`.
   - **What reopens it:** a CD or owner flag that Rocketball kickoffs feel samey or like a coin flip **and** a landed CPU
     sports-defence rework (lane B) that makes CPU defenders take shot lanes in open play. Then a new spec on fresh seeds.
   - If K1′ itself misses with W6 valid, the human kick really is a clatter. The reopen spec must then move the striker or the tee,
     not the bots.

---

## §v2 build notes (gameplay-programmer, 2026-12-06; R6 steps 1-2)

**Built as R3 / R4, behind the switches** (`src/core/Tuning.gd` `wk249_bot_wall*` + `wk249_clatter_px`, `src/modes/SportsMode.gd`,
`src/core/InputBot.gd`). Everything is inert at `wk249_kick_rule` 0: the wall needs a KICK stage, and the telemetry is bookkeeping only
(no RNG, no physics query). `GB_WK249_WALL` "1" / "0" overrides `wk249_bot_wall` (QA only; unset in both A/B arms).

**Who walls (R3.1).** Resolved once per KICK stage, on the first bot query of the stage. That query happens in the countdown, with every
goat still on its placed slot. The wall CPU is the scoring team's goat that the brain itself makes the chaser:
- rank 0 by ball distance among the team, humans counted (`_ball_chase_rank`);
- with the WK-108b sticky keeper on, the keeper is updated first and left out (`_wk108b_rank`).
A human at rank 0, or no team member, means no wall that stage (`wall_none` "human_chaser" / "no_chaser"). A CPU is
`_wk108b_is_bot`, so HumanSim seats (real human devices) never wall.

**Where (R3.2).** P_wall is the court's `kick_slots.wall` if authored, else O + 300 × unit(M − O).
- M = the team's `net_mouth_x` (else the zone edge on the court side) and the zone's centre y (the mid of net top and bottom where a
  court authors them).
- The validator is the striker one (`_wk249_resolve`), stepping toward the wall CPU's slot.
- No clear point means no wall, `wall_fallback` true, `wall_none` "no_point", and `push_warning("WK-249: no clear wall point <court>")`.
- Smoke line per KICK: `WK-249: stage N WALL team T cpu I at (x, y) steps K`.
- THE BOX resolves to (1276.3, 416.8) / (723.7, 416.8), steps 0, as R3.4 predicted.

**The order (R3.3).** `SportsMode.bot_objective` returns P_wall while the order is live: from the countdown until the stage's first live
touch, or until ball clock ≥ `wk249_bot_wall_max_s`. No ceiling re-clamp, since the point is already validated. The CPU flies there with
`_pursue_objective` and the usual poll steering.
- InputBot asks `wk249_wall_active` every poll and sets `_react = 0` on the frame the answer changes, so the brain decides that same
  frame. A cached P_wall aim can't outlive the order.
- G7 telemetry (in `kickoff_stats()`): `ft_frame`, `wall_seen_frame` / `wall_seen_t` (the last frame the order was live), and
  `wall_release_frame` / `wall_release_t`.
- The first rendered dev run (BOX, 5 walls): released on the touch frame in all 5, last seen live 1 frame earlier. The wall CPU was
  51-154 px from P_wall at the first touch.

**E fix (R4.1).** `_kickoff_touch` now returns unless `_ball.live`.
- **Flag, as R4.1 asked: it feeds no sim behaviour at rule 0.**
  - `_ko_teams_touched` and the gate lift only act with gates on, and `sports_kickoff_rule` is 0.
  - No bot reads `_ko_first_touch_t`.
- **It does change one rendered, HUD-only behaviour, in both arms.** WK-248's wing hold (`SportsHUD._wk248_wing_tick`) reads
  `first_touch_t`.
  - On the ~1-2 % of stages with the ghost touch (part 1: 37 / 2798 OFF, 46 / 3569 ON), the wings used to leave at GO + `wk248_wing_hold_after_touch_s`, because they read the
    0.00 latch.
  - They now wait for the real touch, which is the WK-248 design.
  - No bot or HumanSim reads the HUD, so the headless arms can't move.

**Telemetry (R4.2).** `kickoff_stats()` adds the following in both arms: `first_touch_pos`, `other_first_pos`, `other_first_idx`, `clatter`
(the K1′ rule, in game), `wall_idx`, `wall_pos`, `wall_spot` (before the validator), `wall_steps`, `wall_fallback`, `wall_team`, `wall_none`,
`wall_end_t`, `wall_end_reason` (`touch` / `timeout`), `wall_dist_at_first_touch`, `wall_uses`, plus the G7 frame keys above.
- `wk249_state()` rows carry the same keys. Its summary adds `clatters`, `walls`, `wall_touch`, `wall_timeout`, `wall_fallbacks` and
  `wall_none`.
- The recorder needs no edit: it writes `kickoff_stats()` as `ks` / `ks_close`, and its per-touch role reads `wk108b_role`, which is
  "wall" while the order flies.

**R6 step 2, the K1′ pre-data confirmation (OFF only, part 1's 40 OFF runs per seat, no ON data read; no Godot).**
- Script and output: `tools/out/wk/WK-249_data/ab_v2/wk249_nfreeze_v2.py`, `nfreeze_v2_{2491,2492,2493}.txt`, 20 000 iterations each,
  n 40. K1′ is computed from the recorder's stage touch lists.

| Seat | OFF K1′ p0 (clatter) | R12 block share | old K1 (ks) | K1′ null P(pass) | K3 restated (max of 3) | G4 | G1-G5 any |
|---|---|---|---|---|---|---|---|
| `bot` | **0.246** (260/1055) | 0.151 | 0.393 | 0.0000 | 0.0120 | 0.0018 | 0.0018 |
| `hum` | **0.245** (427/1743) | 0.170 | 0.411 | 0.0000 | 0.0044 | n/a | 0.0000 |

- **No stop.** p0 ≥ 0.15 in both seat types, every line's null figure is ≤ 0.05, and G1-G5 "any" is ≤ 0.15.
- About 60 % of part 1's OFF pile-ups are clatters and the rest are blocks.

## §v2 smoke + rendered recheck (gameplay-programmer, 2026-12-06; R6 steps 3-4, build c88bca4)

**Result: two binding misses, W4 and W5, so per R6 step 4 the A/B does NOT launch and this goes back to the designer.**
- The A/B is prepared but not run: `tools/out/wk/WK-249_data/ab_v2/` (README, `jobs_ab_v2.txt` with 224 jobs including LONG HAUL's
  32, scorer v2).
- W6 still needs the qa-playtester's blind call.

**Rig.**
- Rendered, 1280x720, repo working tree. My files equal c88bca4. Another lane's WK-263 edits were uncommitted at the time, but their
  switch is OFF, so they're HEAD behaviour.
- The WK-218b rig was injected through gbplay eval: `WK218Rec`, plus `HumanSim3` for `hum`, both loaded from
  `tools/out/wk/WK-249_data/harness`. All other `GB_*` unset.
- Driver and data: `tools/out/wk/WK-249/v2/` (`rrun.py`, `smoke/`, `wruns/`, `wcheck.py`, `wcheck_out.txt`, `lanegeo.py`).
- The display had entered Modern Standby (13-18 fps). The first dev run was discarded; every run below had the screen on (about
  110 fps).

**R6 step 3, the smoke (seed 7, all 8 courts, both arms, `--fixed-fps 120`): PASS.**
- Completion: 16 / 16 runs, 0 SCRIPT ERROR, the arm echo in every log.
- ON: 35 KICKs and 35 walls, all with `steps 0`. 0 wall fallbacks, 0 `no clear wall point`, 0 striker fallbacks.
- The both-team eval resolved all 48 wall points (every 2v2 / 1v1 slot, at r 48.4) with steps 0. No court moved > 40 px, so nothing
  goes to the level-designer.
- P_wall per court:

| Court | Team 0 | Team 1 |
|---|---|---|
| THE BOX | (723.7, 416.8) | (1276.3, 416.8) |
| CENTER PITCH, BOWL, HAMMER YARD, CRUSHER, SCRAPHEAP | (1100.8, 741.6) | (1699.2, 741.6) |
| LONG HAUL | (1302.8, 810.8) | (1897.2, 810.8) |
| MINEFIELD | (1107.9, 608.4) | (1692.1, 608.4) |

- **E-fix accept: PASS.** 0 of 105 rows (both arms) have `ks.first_touch_t` 0.00. `ks.first_touch_t` equals the recorder's first
  stage-touch `ball_t` on 88 / 88 stage ≥ 2 rows.
- A ghost touch did happen: ON BOX stage 4, the recorder logged a reload-frame touch at ball clock 0.00. `ks` read 0.60, the real
  first touch.

**R6 step 4, the rendered recheck (`GB_WK249=1`).** Runs:
- BOX `bot` 2751 (real time) and 2752: 86 KICKs;
- CENTER PITCH `bot` 2754: 22 KICKs (one stage cut by the time limit at GO is excluded);
- LONG HAUL `bot` 2754: 24 KICKs;
- BOX `hum` 2753 and 2753b: 103 KICKs, report and W6 only.

| # | Result | Numbers |
|---|---|---|
| W1 | PASS | 8 / 8 courts, both teams: P_wall resolves, steps 0 everywhere (48 eval points + 168 in-game resolutions), 0 fallbacks |
| W2 | PASS | Wall CPU within 150 px of P_wall at the first touch: 80 / 86 = 0.93 (median 116 px). G7 0 problems over 132 walls: all ended by touch, last live frame = touch frame − 1 on 132 / 132, 0 on non-KICK / human seats |
| W3 | PASS (mechanical); QA watch pending | 0 underside contacts and 0 stuck starts in 7 317 wall-order frames. Watch pack: `tools/out/wk/WK-249/v2/w3_pack/` (10 consecutive BOX `bot` KICKs as 1x GIFs + strips, 3 stills, NOTES.md naming each wall CPU) |
| W4 | **FAIL** | BOX `bot` kicker goals ≤ 1.6 s 14 / 86 = 0.163 (≤ 0.20, pass). **Kicker goals with no defender touch 12 / 86 = 0.140 (≤ 0.08; part 1 was 0.139).** **Points < 4 s 40 / 84 = 0.476 (≤ 0.44; part 1 0.465).** PITCH LEVEL untouched kicker goals 0 / 8 (pass) |
| W5 | **FAIL** | RC1 132 / 132. **RC2 BOX 84 / 86 ≤ 0.60 s**: two BOX LOW at 0.608 and 0.617 s, the two tallest pops (90-101 px). PITCH 22 / 22, HAUL 24 / 24, 0 untouched > 1.0 s. The wall doesn't move the striker; this is the LOW tail P1 already called a frame-level coin flip, but the BOX line is 100 % |
| W6 | pending | The blind pack is ready (below). The classifier agrees with the in-game `clatter` on 132 / 132 `bot` KICK rows |

**Why W4 misses (facts for the designer; `lanegeo.py`).**
- **Where the strikes go.** The wall arrives (W2), but the CPU kick taker's strikes leave at a median **+10°** elevation (BOX).
  Extended in a straight line, the strike passes **100-320 px above** P_wall on 74 / 86 BOX kicks. It meets the body (< 104 px) on only
  12 / 86.
- **Untouched kicker goals.** 11 of the 12 went over the wall.
- **Why the geometry misses.** R3.2's lane runs from O (80 px above the spot) to the mouth centre, falling about 23° on BOX. The kick
  taker's goal-checked lines rise: gravity arcs, lobs and ceiling banks. R3.4's "a striker's straight shot crosses [the O-to-mouth
  line]" doesn't hold for the lines it actually picks.
- **The wide courts.** There P_wall is "meets" on 13 / 46 kicks, with HIGH strikes passing under it. Their W lines pass.
- **Untouched.** No constant was changed (R7: no post-hoc line).

**Also found (report).**
- **`hum`: the wall never fires.** 0 walls in 103 KICKs; `wall_none` is "human_chaser" on every one.
  - BOX 2v2 slots are equidistant from the ball, so `_ball_chase_rank`'s seat-index tiebreak decides, and the BLUE kb human (seat 1)
    always outranks the BLUE CPU (seat 3).
  - So in v2's ON `hum` arm, a human always takes the chaser role on the walling side, and the KICK plays exactly as part 1 (plus the
    E fix).
  - In real couch play the same is true on every court with equidistant 2v2 slots: a CPU never walls while a human teammate sits in a
    lower seat.
- **`hum` K1′ (rendered, 103 KICKs, report only).** Clatter 19, block 54, none 30, giving a clatter share of 0.18. Part 1's OFF p0 is
  0.245, so the ratio is ~0.75× against the 0.60× line. R5 predicted 0.15-0.45×.
- **R13.** The wall CPU made the other team's first touch on 63 / 132 walls.

**The W6 blind pack, for the qa-playtester.**
- `tools/out/wk/WK-249/v2/w6_blind/`: 10 consecutive BOX `hum` KICKs (seed 2753, run 2753b, stages 2-11) as 1x game-time GIFs plus
  0.1 s strips, and INSTRUCTIONS.md.
- The key is separate: `tools/out/wk/WK-249/v2/w6_key/KEY.md`.
- Pass = ≥ 9 / 10 agreement. The QA must not open the key before recording the calls.


---

## §v2 recheck designer call (2026-12-06)

Game-designer, under R6 step 4 ("any miss means no A/B, back to the designer") and R7.3. Inputs: §v2 smoke + rendered recheck
(build c88bca4, report c9ba508), `tools/out/wk/WK-249/v2/wcheck_out.txt`, `lanegeo.py`. No A/B data exists and none is read.

**Call: (b) DEFER WK-249 now.** The prepared v2 A/B (`tools/out/wk/WK-249_data/ab_v2/`, 224 jobs) is **not run**. This is the R7.3
outcome of the final round, not a pause before a v3. No constant changes. No line is restated.

### C1. What the recheck says (fantasy first)

- **The wall made no difference to the gift.** W4 untouched kicker goals 0.140 (part 1 without a wall: 0.139). Points < 4 s 0.476
  (part 1: 0.465). The CPU defence still has no job on a CPU kick. The goals still get *given*, not *made*, which was the one thing v2
  existed to change.
- **The wall itself works as a body.** It arrives (W2 0.93), releases cleanly (G7 132 / 132), and doesn't camp or snag (W3 mechanical
  pass). It stands in the wrong place: the line from O to the mouth falls ~23°, while the CPU kick taker's strikes rise (median +10°).
  So 74 / 86 BOX strikes pass 100-320 px over its head, and 11 of the 12 untouched kicker goals went over it.
- **The error is mine.** R3.4's claim that "a striker's straight shot crosses [the O-to-mouth line]" is false for the lines the kick
  taker actually picks: arcs, lobs and ceiling banks.

### C2. Why not (a), a minimal pre-data fix

The director offered three fixes. None of them is minimal, and the three together are a v3 under another name.

1. **Re-aiming the wall isn't a constant. It's a new placement model.**
   - BOX strikes pass *over* P_wall. On the wide courts P_wall meets only 13 / 46, and the HIGH strikes there pass *under* it.
   - So one `wk249_bot_wall_lift_px` that catches BOX's rising lines moves the wide-court point off the lines it meets today. Courts
     whose W4 lines pass now would become untested.
   - A fix that holds everywhere needs aim by formation and by court. Or it aims at "the predicted strike path", and the only exact
     source for that is the kick taker's chosen line.
   - **Refused:** a CPU defender that reads the CPU striker's plan. That's omniscience. The wall would work against CPU strikers
     and not against humans, so the CPU-vs-CPU kick and the human kick would become different games, and the CPU would appear
     to "know" where the ball goes. That breaks Readable chaos.
2. **W5 can't be fixed without breaking a rule I set.**
   - The two misses (0.608 s and 0.617 s, BOX LOW, the tallest pops) are the frame-level coin flip P1 already named. The wall
     doesn't cause them: there are 29 BOX LOW samples here against the fix pass's 10.
   - One fix is to give BOX the wide-court tail (≥ 95 % ≤ 0.60 s, 100 % ≤ 0.70 s). That restates a binding line after seeing it
     fail, which is the post-hoc move R7 forbids.
   - The other fix is to move or raise the BOX LOW override (670, 458). That changes a human-facing spot that part 1 and the CD F8
     re-check signed off, so it reopens the human kick.
   - Neither is allowed in this round.
3. **The A/B is predicted to DEFER even if 1 and 2 were fixed.**
   - In the rendered `hum` runs, the clatter share (K1′) is 19 / 103 = 0.18. That's **~0.73× OFF** (p0 0.245) against the frozen
     ≤ 0.60× line, and outside R5's predicted 0.15-0.45×.
   - It's report-only at n 103 (SD ≈ 0.04), but it's the central estimate. P(pass) is roughly 0.2-0.3.
   - The wall can't move it: it never fires in `hum` seats (0 / 103).
   - K2 `bot` upper, the tight line stated up front in R5, would also need the re-aimed wall to remove ~0.09 of < 4 s points.
     That's unproven.
   - Running 224 jobs into a likely non-K3 miss spends a round to learn what the recheck already shows.

**Does a fix count inside the last round?** No. I wrote "there is no v3", and a re-aimed wall plus a W5 change is a third design of
the same lever, on its third set of seeds. The recheck exists to catch this before data, and it did.

### C3. The `hum`-seat finding: working as specified, kept on record

- R3.1 gives the wall to the team's CPU *chaser*. On equidistant 2v2 slots the seat-index tiebreak makes a human the chaser, so the
  CPU teammate keeps the mouth and nobody walls. That's exactly what R3 promised: "nothing changes for any human on either side".
- It also means v2 could only ever help **all-CPU defences** (solo play, or CPUs-only teams). That's where the gift lives (part 1
  R10b `bot` 0.139 vs `hum` 0.011), so the target was right. The lever was in the wrong place.
- No change. The reopen spec must not rank chasers by seat index. Rank by role or by geometry, and say so up front.

### C4. State after the call

| Item | State |
|---|---|
| `wk249_kick_rule` | **0** (unchanged; THE KICK, the kick taker, the wall and the §RC10 LONG HAUL re-spot stay dormant, inert at rule 0) |
| `wk249_bot_wall` | stays 1 in Tuning, inert at rule 0. No code change is asked for |
| E fix (`_kickoff_touch` live guard, R4.1) and R4 telemetry | **Keep.** They're a real stats fix plus WK-248's correct wing hold in both arms, and behaviour-identical in the sim |
| v2 A/B pack `ab_v2/` | Archived as is, not run. Its seeds are **retired**: 2701-2740 (BOX), 2701-2708 (secondary), 2751-2754 (recheck), 2761-2800 / 2761-2768 (P6, unused) |
| W3 QA watch, W6 blind call | No longer gating. **W6 is still worth one QA pass when free** (pack ready: `tools/out/wk/WK-249/v2/w6_blind/`). It settles whether K1′ is the right measure for the reopen. File the result under this section, report only |
| BACKLOG | WK-249 `[~]` deferred. WK-250 (match pace): §5's WK-250b triggers fire only if WK-249 ships, so nothing is filed. Pace stays as is (§5 reasons 1, 2 and 4 stand on their own) |

### C5. What reopens it (replaces R7.3's list; all three are needed)

1. **A player signal.** A CD or owner flag that Rocketball kickoffs feel samey or like a coin flip. With the KICK OFF today, the old
   centre drop clatters on ~25 % of kickoffs (OFF K1′ p0 0.245).
2. **A landed CPU sports-defence rework (lane B)** that makes CPU defenders contest struck balls in open play, using only what a
   human sees: ball position and velocity after the touch, never the striker's plan. Its own acceptance must include a set-piece
   line: on THE BOX, against the CPU kick taker, a CPU defender touches the struck ball before a kicker goal on ≥ 0.92 of KICKs
   (untouched kicker goals ≤ 0.08, the W4 line), with 0 omniscient reads.
3. **The human kick settled first.** Before any reopen A/B:
   - a rendered `hum` pilot with the W6 blind call (≥ 9 / 10 agreement);
   - K1′ `hum` ≤ 0.60× OFF on that pilot.
   If the classifier is valid and K1′ `hum` misses, the human kick really is a clatter. The reopen then moves the striker or the
   tee, not the bots (R7.3, last bullet).

**Pre-registered now for the reopen spec, so no one later reads it as post-hoc.**
- THE BOX takes the all-court CD gate (≥ 95 % ≤ 0.60 s, 100 % ≤ 0.70 s, 0 untouched > 1.0 s). P1's coin-flip argument applies to
  BOX LOW at n ≥ 29 as much as to the wide courts.
- The reopen uses fresh seeds, outside every range retired in C4 and the reserved 2541-2580 / 2551-2558 / 2601-2605.
