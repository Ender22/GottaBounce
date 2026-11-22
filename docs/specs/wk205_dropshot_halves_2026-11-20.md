# WK-205: Dropshot halves ruling. "Over the net" or "invade"? (205a ruling + 205b pre-registration) (2026-11-20)

**Owner:** game-designer (ruling + bars) · **Builds 205b:** gameplay-programmer (bots, probe) + ui-ux-designer (copy) ·
**Verifies:** qa-playtester (headless A/B), creative-director (CD8 felt verdict)
**Backlog:** WK-205 [P3][S design, M build] (CD7-05). **Ruling: INVADE. No new rule. 205b re-sized M -> S.**
**Inputs read:** VISION pillars, GAME_ESSENCE, GAME_DESIGN §Pillars/§4, FEEL_REFERENCE §3, owner feedback 2026-07-02 (mode seeds,
volleyball relay course) and 2026-11-14 (ask 6, "sports maybe more fun than brawl"), STATUS 2026-07-18/19 (Dropshot build, net lowered
740 -> 490, THE DOME moving net), WK-98 deep-dive (`docs/audit/2026-11-14_sports_deepdive.md` §2 + PROTECT), WK-108b A/B
(`docs/audit/2026-11-15_wk108b_ab.md` Dropshot table), BACKLOG WK-205 / WK-164 K5 / WK-108b (WK-120 note), CD7 audit CD7-05 and its data
(`tools/out/wk/CD7_data/SideProbe.gd.txt`, `ds1.json`, `ds1_watch.log`), `src/modes/SportsMode.gd` (sport variant, serve, K5
`_wk108b_dropshot_target` / `_wk108b_net_brake`, legend copy l.1201), `src/ui/ModeSelect.gd` l.24, `src/entities/DropTile.gd`,
`Tuning.gd` K5 block, the three `levels/sports/dropshot_*.json`. Skills: scope-check, gottabounce-research-methodology.

---

## 0. What this document is, and what it is not

- **No game was run.** Godot belongs to other agents this session; the design agent also had no shell, so **no git either** (the
  director commits this file). Every number below is from existing data, cited, with the arithmetic shown.
- The "humans" in CD7 are **HumanSim5g** drivers (ball-chasers with no idea of a side), not real hands. That matters and is used in §1.

---

## 1. The finding, and the one mechanism that explains all of it

| Observation | Value | Source |
|---|---|---|
| Enemy-half time per seat, THE DOME, ~20 s combat | HumanSim P1 29 %, P2 45 %, P3 51 % (mean **41.7 %**); CPU ZIGGY **0 %** | CD7 SideProbe (net x = bounds centre; checked: 1250 / 1400 / 1550 = the net centre on all three courts) |
| SUNSET BEACH match, BLUE 6-4 | BLUE's HumanSim P2 scored 4 of 6 mostly by flying over and spiking into RED's floor | CD7-05 |
| Super fires by position, SUNSET BEACH (19 fires logged in `ds1.json` round_stats, net x 1400) | RED HumanSims 5/8 fired on the enemy half; BLUE HumanSim 0/6; CPU **0/5** | my extract of `ds1.json` (`pos`, `who`) |
| All-CPU Dropshot recording, CORAL COVE | CPUs never crossed; first point after 25.7 s | CD7 `CD7_dropshot_reef/tail.png` |
| **K5 OFF** (all-bot, SUNSET BEACH, 1 run) | 148 s across in 93 s x 4 seats = **39.8 %** enemy-half time; 5 points = **18.6 s of match per point** | WK-108b A/B Dropshot table |
| **K5 ON** (shipping), all-bot | 8.1 s / (186 s x 4) = **1.1 %** (ON arm 11.5 / 672 = 1.7 %); 10 points in 186 s = **18.6 s per point** | same |
| K5 ON, human-style CPU | 0.4 s and 2.4 s across over 10 points (≤ 3 % on any plausible seat-time) | same |
| K5's residual crossings | 14, all over the net top: 7 stunned/super, 5 recovery/refuel at fuel 0-19, 2 objective-path at fuel 0 | WK-108b, BACKLOG WK-164 K5 |
| How K5 came about | WK-120 rendered run saw CPUs cross; WK-108b asked "confirm whether Dropshot bots respect their side" and shipped K5 as a bot fix ("crossings 34 -> 0"). **No design ruling ever said Dropshot has halves.** | BACKLOG l.1508, Tuning K5 comment |
| Owner's "sports maybe more fun than brawl" | 2026-11-14. K5 shipped 2026-11-15. **The mode that was reported fun was the invade build** (CPUs crossing ~40 %) | owner_2026-11-14_checkin.md; WK-108b |
| Court authoring | Every Dropshot JSON: "crossing to attack still favours boost (Verb: FLY)". THE DOME (owner, 2026-07-19): the net breathes and "at max-rise a 110 px slot opens under the net (players ~88 px can sneak through, the 168 px ball cannot)" | `dropshot_*.json` design_intent; STATUS owner batch 2026-07-19 |

**Mechanism (one, explains every row including the negatives):** Dropshot was built and authored as a free-movement court (the net is a
490 px ball wall with a 650 px fly-over gap, and THE DOME even cuts a player-only door under it). A *bot-only* side discipline (K5) was
later added without a design ruling. Anything without K5 (HumanSim, K5-OFF bots) spends ~40 % of its time across; anything with K5 spends
~0-2 %. The 14 K5 crossings are exactly the cases where K5 has no authority (stun, super, fuel 0). K5 did not change pace (18.6 s per
point both ways), which is why nobody noticed a gameplay cost: the only cost is that **CPU teammates play a different game from the
people next to them.**

So the question is not "how do we stop an exploit". It is "which of two coherent games is Dropshot", and then remove whichever side of the
split is wrong.

---

## 2. Player fantasy

*"The ball's on their side. I don't wait for it. I rocket over the net, get above it, and hammer it through their floor, then a goat
headbutts me out of the sky and I'm scrambling home because our tile is cracked."*

The fun in WK-98 §2 is one shared object, flight that is load-bearing, legible scoring, couch team play and physical comedy, explicitly
including "getting super-smashed into a Dropshot hole". Whatever we rule must keep all five.

---

## 3. Fantasy-fit check, per option (GAME_ESSENCE)

| Check | **H: halves matter** (any rule that keeps goats home) | **I: invade** (free movement, net = obstacle) |
|---|---|---|
| BOUNCE | unchanged | unchanged |
| FLY: distances require flight? | Yes, within a half (960-1260 px > 527 px spring drift). The cross-court flight is gone | Yes, and more: crossing needs boost (net 490 px > 270 px trampoline apex), plus the full-court chase |
| SUPER-SMASH: flying head-first into a rival | **Mostly dead.** Rivals meet only at the net top. The super becomes a ball tool. GAME_DESIGN Pillar 1's 5-second pitch is "bounce around and boost into people" | Alive on both halves: smash the invader off your floor, body-check a defender off the ball, the WK-98 "super-smashed into a hole" gag |
| RECOVER | unchanged | Recovery home after an invasion is a real decision (stay and press, or go home) |
| Constant motion (Pillar 2) | **Adds waiting.** With a 0.35-gravity floaty ball, a team whose ball is on the other side for 2-5 s hovers with nothing to do. That is the spectator lull WK-190 had to rule on in Brawl | Everybody always has a target: the ball or the goat near it |
| Looks like the references in motion | Like Slime / Pikachu Volleyball: clean but polite | Like Rocket League Dropshot and Duck Game: scrums, steals, comedy |
| First-time human, one more round? | Only if the rule is a wall. A fault rule punishes the most natural novice move (chase the ball) | Yes: the natural move is legal and it is the winning one. Nothing to unlearn |
| Readability (Pillar 5) | Best: two teams, two halves | Good enough: fixed full-court camera, 4 goats + 1 ball. CD7 found it readable. Risk: "which floor is mine?" (see §8) |
| Mode identity vs Rocketball | Strong | Still distinct: the ball must go *over* the net (it can never pass under or through, not even through THE DOME's slot), the target is a whole floor that cracks then breaks, floaty ball, serve rule. Rocketball = elevated mouths, heavy ball, kickoff gates |

**Result:** I keeps every core verb and both owner-sourced court features; H costs SUPER-SMASH between rivals and adds wait time. On
the essence check alone, I wins.

---

## 4. What the genre does

| Game | Net | Can players cross? | How the half matters |
|---|---|---|---|
| **Rocket League, Dropshot** (our mode's namesake) | none | **Yes, freely** | The ball takes the colour of the last team to touch it and only damages the *other* team's tiles; you score by putting it through their floor before they touch it. Invasion is the core play ("possession" and interception decide points) |
| **Brawlhalla, Volleybrawl** (the closest Smash-like) | a border in the middle | **No: "each team can only stay on their side"** | Ball damages a team only when it touches their ground in the other team's colour; 3 touches per side |
| Slime Volleyball, Pikachu Volleyball, Windjammers, Mario Tennis | wall / court line | No, enforced by geometry | Pure volleyball/tennis: halves are physical |
| Brawl Stars, Volley Brawl (owner's 2026-07-02 reference) | sources don't confirm a net | not confirmed | Land the ball on the enemy side; a landing marker shows where it drops |

Two lessons:
1. **Nobody enforces halves with a fault rule or a push field.** Games that want halves build a wall (Brawlhalla, Slime). Games that
   don't, let you roam (Rocket League). A soft rule is the one design nobody ships.
2. **The free-roam game (RL) has one rule that keeps defending viable:** a defender's own touch can't crack their own floor. We don't
   have it (`DropTile` counts any rebounding ball hit). We don't need it yet (§6), but it is the first lever if defence collapses.

---

## 5. RULING

**Dropshot is an INVADE game.** The net is an obstacle for the ball and for straight-line flight, not a boundary. Players may go
anywhere. **No side rule is added.** 205b makes the rest of the game agree with that:

1. **Copy names the real target.** In-match tip (`SportsMode.gd` l.1201): `SPIKE IT OVER THE NET · DON'T LET IT DROP · FIRST TO %d`
   -> **`SMASH IT INTO THEIR FLOOR · DON'T LET IT DROP · FIRST TO %d`**. Mode card tag (`ModeSelect.gd` l.24): "Spike it over. Don't let
   it drop." -> **"Smash it into their floor. Don't let it drop."** If the legend's width budget (WK-197) can't take +4 characters,
   ui-ux's fallback is `BREAK THEIR FLOOR · GUARD YOURS · FIRST TO %d`. Final wording is ui-ux's; "THEIR FLOOR" must survive.
2. **CPUs invade the way a human does.** K5 (`wk108b_dropshot_side`) is **retired for the ball-chaser** and **kept for supporters**:
   - the team's rank-0 goat (`_ball_chase_rank == 0`, the one nearest the ball, humans counted) follows the ball across: no target clamp
     at the net, no net brake;
   - rank >= 1 goats keep today's K5 behaviour: stay home, front/back-court cover, brake before the net. That is the home guard;
   - new switch `Tuning.wk205_chaser_crosses: bool` (false = K5 exactly as shipped). Ship value decided by §10.
3. **Side share becomes a permanent number.** Move the CD7 SideProbe into `round_stats` for Dropshot (GAME_ESSENCE: build a gate, not a
   warning): per seat, alive COMBAT frames on the enemy half / alive COMBAT frames, with the net line taken from the two goal strips
   (`_wk108b_net_x`), not the bounds centre. Plus the §10 conditionals.

Everything on the WK-98 PROTECT list is untouched (serve rule, crack-then-break, ball float, spawns, restart, framing).

---

## 6. Options rejected, with reasons

| Option | Why not |
|---|---|
| **Side fault** (touching the ball on the enemy half = point to them) | A whistle rule that punishes the most natural novice move. Needs a text explanation. Calls would be ambiguous exactly where play is densest (the net top, where a goat and an 84 px-radius ball straddle the line). No game in the genre does it |
| **Soft push-back** field over the enemy half | The game fighting your stick. The owner's thesis is that movement feel *is* the product (owner 2026-07-02). Invisible, so unreadable |
| **No refuel bounces on the enemy floor** | Invisible (the tile looks and bounces the same, the fuel just doesn't come). Punishes the low-fuel *recovery* bounce, not invasion. Breaks the "every bounce pays" contract that Pillar 2 rests on |
| **Taller curtain with an upper window** | The owner lowered the net 740 -> 490 because the ball couldn't get over, and ruled "never make the net taller than beach" (2026-07-18). A window shrinks the ball's gap too. Kills THE DOME's breathing net |
| **Hard player-only wall up to the ceiling** (Brawlhalla / Slime model) | The only *honest* halves design, so it is the reopen option (§12). Rejected now for fun: it deletes rival super-smash from the mode, adds wait time, and deletes the owner's own under-net slot on THE DOME |
| **Rocket League team-colour floor rule** (own touch can't crack own floor) | A real rule with a readability cost (the beach ball would have to change colour). No evidence defence is broken: rallies sit in band (CD7 median 13.6 s) and pace didn't move with K5 on or off. **Recorded as a candidate with a trigger** (§12) |

---

## 7. Edge cases (205b)

- **Every point starts at home.** Stage-per-point reload puts both teams on their own spawns and the serve goes to the last scorer's half,
  so each rally opens as volleyball and invasion emerges. Nothing to change.
- **Hole falls are free.** An invader who drops through a hole respawns on their own side (99 lives). Invading costs position, never a
  life. Intended.
- **Credit.** Unchanged: a point goes to the scoring team's last toucher (an invader's spike credits the invader); a defender's save that
  cracks its own tile is OPPONENT ERRORS (WK-192).
- **Hanging over the enemy floor.** An invader bouncing on the enemy tiles waiting for the ball is *moving*, refuels like anyone, and is a
  super-smash target. It is not camping under Pillar 2. If CD8 sees one goat parked over an enemy floor for > 5 s while the ball is
  elsewhere, file it with frames; don't pre-empt it.
- **1v1.** The lone CPU is always rank 0, so it crosses and leaves home empty, exactly like a human in 1v1. That's the 1v1 game.
- **Human + CPU team.** Rank counts the human. A human who chases makes the CPU the home guard. That is good couch team play and is why
  §10 measures CPU behaviour *conditioned on being the chaser*.
- **THE DOME slot.** Stays the owner's player-only shortcut. Bots are not required to use it.
- **Net collisions when crossing low.** The net is a bumper wall. A chaser that crosses must go over, not head-bang it. G1 in §10.
- **WK-164 interaction.** K5's net brake steers with `wk108b_guard_turn_mult`, which WK-164 is A/B-ing (3.0 -> 2.0). Run this A/B on a
  build where that value is settled, never in the same arm.

---

## 8. Readability: how a couch learns it without a text wall

1. **The bots demonstrate it.** In solo and mixed couches, a CPU crossing the net and spiking into a floor in the first rally *is* the
   tutorial. Today the CPUs model the wrong game. (Measured as B5.)
2. **The tip names the target.** "THEIR FLOOR" is true wherever you are. "OVER THE NET" was read as "stay on your side".
3. **The geometry already says it.** The net is a curtain with an open top (WK-198b blind read "net" 3/3); a goat flying over it reads as
   a move, not a foul.
4. **Watch, don't build:** "which floor is mine?" once goats mix. Both halves use the same sand tile. If CD8 reports confusion, the cheap
   fix is a team-colour lip on each half's tiles folded into **WK-207b** (per-court tile skins, already planned). No new item now.

---

## 9. Bot implications

- Behaviour: rank-0 chaser free across; supporters home (K5 for them unchanged); rank swaps as the ball moves (existing hysteresis).
- Expected CPU all-bot enemy-half share: chaser ~half the time x ball on the enemy half ~half the time x follow ~0.85, plus overshoot ->
  **~22-28 %**, below K5 OFF's 39.8 % because supporters no longer cross.
- Difficulty ladder: same rule at every level (L1-L2 sloppiness comes from aim/plan rates already).
- Risks: net head-bangs on the way over (G1); a home left empty when the chaser crosses and the supporter is mid-swap (B4).

---

## 10. Pre-registered A/B (205b)

**Arms:** OFF = HEAD (`wk205_chaser_crosses = false`, K5 as shipped) · ON = `true` · REF = `wk108b_dropshot_side = false` (K5 fully off;
1 seed per court; it measures the best case, it is not a ship candidate).
**Courts:** SUNSET BEACH, CORAL COVE, THE DOME. **Seeds:** 2 per arm per setup. **Length:** a match to 6.
**Setups:** `bot` = 2v2 all CPU (L3, L3 vs L3, L3); `hum` = the CD7 layout (RED = 2 HumanSim; BLUE = HumanSim + CPU L2).
Headless, WK-108b harness + the §5.3 probe. Points are on the ball clock.

**Metrics:**
- **S_seat** = alive COMBAT frames on the enemy half / alive COMBAT frames, per seat per match.
- **F_follow** = among frames where the seat is its team's rank 0 *and* the ball is on the enemy half, the share with the seat on the
  enemy half. ("When it's my ball to chase, do I follow it over?")
- **H_empty** = among frames with the ball on a team's own half, the share with no living goat of that team on that half (CPU-only
  teams).
- Rally median, CPU motion health (`stuck_episodes`/min, `underside_bounces`/min), points per team.

**Bars, each with its OFF value and best case from existing data:**

| Bar | Metric | OFF (existing) | Best case (existing) | **Bar (ON, every court)** | **My prediction** |
|---|---|---|---|---|---|
| **B1** CPUs invade | mean CPU S_seat, `bot` setup | 1.1-1.7 % (WK-108b), 0 % (CD7) | 39.8 % (K5 OFF) | **15-45 %** | 22-28 % |
| **B2** CPUs play the humans' game | CPU F_follow ≥ HumanSim F_follow − 15 pts, `hum` setup | ≈ 0 % (K5 clamps the target; ≤ 3 % unconditional) | ≈ HumanSim (K5 OFF bots and HumanSim both ~40 % unconditional) | **gap ≤ 15 pts** | gap 5-12 pts |
| **B3** Rallies stay in band | rally median per court and setup | 13.6 s (CD7 BEACH `hum`); 18.6 s of match per point all-bot (both K5 states) | unchanged by K5 (18.6 = 18.6) | **8-20 s, and ON ≥ OFF − 4 s** | −0 to −3 s |
| **B4** Home is guarded | H_empty, `bot` setup | ≈ 0 by construction (measure in OFF) | n/a (measure in REF) | **≤ 15 %** | 3-8 % |
| **B5** Bots teach it | `hum` matches whose first unforced CPU crossing (not stunned, not in a super, fuel > 0) comes in points 1-2 | 0 / 6 (CPUs never cross unforced) | 6 / 6 | **≥ 4 / 6** | 5-6 / 6 |
| **G1** No dumb motion | CPU stuck/min and underside/min | measure in OFF | — | **ON ≤ OFF x 1.25** | within +10 % |
| **G3** CPU team not worse | BLUE point share, `hum` setup | measure in OFF | — | **ON ≥ OFF − 10 pts** | up 0-10 pts |

**Report-only (no bar):** HumanSim S_seat (sanity, should stay 25-55 %); **invasion points** = points whose scoring team's last touch was
on the conceding half (prediction: CPU teams 0 % -> 25-50 %); rival-contact smashes per minute (prediction: +20 % or more, the
SUPER-SMASH verb coming back).

**Decision rule:** ship ON (`wk205_chaser_crosses = true`) only if B1-B5, G1 and G3 pass on all three courts. Any fail: no ship, and the
designer re-rules **before** any re-run with a DECISIONS entry (no post-hoc pass). A G1 fail is a routing fix, not a reversal of the
ruling. The copy change and the probe ship regardless (they are true under the ruling and cost nothing).

**QA rendered follow-up after a ship:** one WK-93 recording per court in the `hum` setup (CPU chaser seen going over the net top, not into
it), and CD8 judges the felt version with the new tip on screen.

---

## 11. Scope check

```
Scope check: WK-205b -> DO
Deepen/widen: deepens an existing mode, adds no rule, removes a contradiction | Verb: FLY (cross-court chase) + SUPER-SMASH (rivals meet
on both halves) | Notice: yes, every Dropshot session with a CPU teammate; the tip is the first thing on screen | Cost: S (one Tuning
switch + a rank-0 exemption at the two K5 call sites + two strings + a round_stats probe) + one headless A/B batch (WK-108b size x 3
courts) + 3 WK-93 recordings; no art | Delays: no open P0/P1; shares the headless lane with WK-164, so run it after WK-164 settles
wk108b_guard_turn_mult
Action: build 205b as S. Copy + probe can land first; the bot switch ships only on §10.
```

---

## 12. The strongest case against this ruling, and the tripwires

I tried to break it:
- **"The owner said volleyball."** He said "Brawl Stars-style volleyball/dropshot" as a seed (2026-07-02) and "bumping it up and over a
  net" for a training course. Then he built Dropshot with a fly-over net, capped its height for the *ball*, cut a player door under THE
  DOME's net, and reported sports fun on the build where CPUs crossed ~40 % of the time. His actions point at invade. Still an owner
  question at the next check-in, phrased as a yes/no (below).
- **"Dropshot becomes Rocketball with a net."** The ball still has to go over (it can't fit the slot), and the target is a floor that
  cracks then breaks. If CD8 or real hands say "it plays like Rocketball", that is the reopen trigger.
- **"Invaders make defence hopeless."** No data says so: rallies are in band and K5 didn't change pace. Tripwire below.
- **"Halves read better."** True. Fixed camera + 4 goats is still readable (CD7). The floor-ownership watch is in §8.

**Reopen halves** (only as a player-only full-height barrier, never a fault or push rule) if: real-hands play (owner or a CD pass with
real pads) reports the net doesn't matter / Dropshot plays like Rocketball, **or** §10 B3 fails low on two courts.
**Open the RL team-colour floor rule** (candidate, no work now) if: invasion points > 70 % of all points on any court, **or** the rally
median falls under 8 s, in the ON arm or in a CD pass.

**Owner question for the next check-in (one line):** "Dropshot: should players be allowed to fly over to the other side (like Rocket
League's Dropshot), or should each team be walled into its own half (like volleyball)? We've ruled 'fly over' because that's how you built
it and how it was played when you heard it was fun."

---

## 13. DECISIONS-ready paragraph

- **2026-11-21** WK-205 DROPSHOT IS AN INVADE GAME (game-designer ruling, `docs/specs/wk205_dropshot_halves_2026-11-20.md`): the net is an
  obstacle for the ball and for straight flight, not a boundary; no side rule is added. Evidence: CD7 SideProbe THE DOME enemy-half time
  HumanSim 29 / 45 / 51 % (mean 41.7) vs CPU 0 %; WK-108b SUNSET BEACH K5 OFF all-bot 39.8 % (148 s / 372 seat-s) vs K5 ON 1.1-1.7 %, with
  18.6 s of match per point in both, so K5 never changed pace, only split CPUs from humans; CD7 BLUE P2 scored 4 of 6 by invading; super
  fires on the enemy half RED HumanSims 5/8, CPU 0/5. K5 was a bot fix (WK-108b, 2026-11-15) with no design ruling; the owner's "sports
  maybe more fun than brawl" (2026-11-14) was played on the invade build; the owner authored THE DOME's player-only under-net slot
  (2026-07-19) and capped net height (2026-07-18). Halves would remove rival super-smash from the mode and add waiting (Pillars 1-2).
  Rejected: side fault, push-back field, no enemy-floor refuel, taller curtain. 205b: tip/card copy name the target ("THEIR FLOOR"); K5
  retired for the ball-chaser (rank 0) behind `wk205_chaser_crosses`, kept for supporters; side-share probe in round_stats; ship the
  switch only on spec §10 (B1 CPU share 15-45 %, B2 follow gap ≤ 15 pts, B3 rally 8-20 s and ≥ OFF − 4 s, B4 home empty ≤ 15 %, B5 ≥ 4/6,
  G1 motion ≤ 1.25x, G3 ≥ OFF − 10 pts). Supersedes K5's "crossings stay 0" goal. Reopen halves only as a full-height player-only barrier,
  and only on real-hands "the net doesn't matter" or B3 failing low on two courts. RL team-colour floor rule = candidate, triggered by
  invasion points > 70 % or rally median < 8 s.

---

## 14. FROZEN PRE-REGISTRATION, 205b A/B (gameplay-programmer, 2026-11-21, written before any A/B data)

**Status:** frozen at this commit. No run of this A/B has started. Code under test: `7bb349a` (copy, `Tuning.wk205_chaser_crosses`
default **false**, env `GB_WK205`, side probe `round_stats[].wk205_side`). The §10 bar **thresholds are unchanged**. This section fixes
seeds, n, the pooling, and the arithmetic the §10 table left open. Four places differ from §10's text: n, G1 pooling, G3 pooling,
and B5 as a proportion. Each one is listed in §14.1 with the existing-data reason for it. The director or designer can veto any of
them **before the batch starts**. After the first job starts, nothing in this section changes.

### 14.1 What differs from §10 and why (checked on existing data first, per WEEKEND_LESSONS WK-189c / 201b / 164 r3)
Null spread was resampled from the WK-164b Dropshot G arm, which is today's baseline (K5 ON, `wk108b_guard_turn_mult` 2.0, bot
setup, 2 seeds x 240 s per court, `scratchpad/WK-164b/ab/out/raw/g.ds.*`). It is resampled at the n §10 implies (2 matches to 6
≈ 16-20 rallies and ≈ 20 CPU-min per arm per court; ≈ 18 points per `hum` cell). Each figure is the chance that a build with
**no effect at all** fails that bar on that court. Scripts: `scratchpad/WK-205b/wk205b_noise.py`, `wk205b_noise2.py`.

| Bar clause | Null false-fail at §10's n | at this prereg's n (6 seeds) |
|---|---|---|
| B3 "ON ≥ OFF − 4 s" (per court + setup) | BEACH 0.10, REEF 0.16, DOME 0.12 | ≈ 0.02-0.07 (≈ 55 rallies per arm per cell) |
| B3 band 8-20 s (per court + setup) | 0.03-0.08 | ≤ 0.02 |
| G1 underside ratio ≤ 1.25 (per court) | 0.11-0.21 | ≈ 0.01-0.04 (≈ 75 CPU-min per arm per court, both setups) |
| G1 stuck ratio ≤ 1.25 | ≤ 0.02 | ≈ 0 |
| G3 BLUE share ≥ OFF − 10 pts, per court | 0.31 | 0.15 (≈ 57 points per arm per court) |
| G3, pooled over the 3 courts | — | 0.04 (≈ 170 points per arm) |

At §10's n, a build with no effect passes all relative clauses with probability ≈ 0.2. The ship decision would be a coin flip.
- **n: 2 → 6 seeds per arm per setup per court.** 72 OFF/ON runs + 6 REF = 78 runs (≈ 1.5 min wall each headless; ≈ 60 min on 2 lanes).
- **G1 pooled over both setups per court.** §10 names no setup. The `bot` and `hum` CPU-minutes per court and arm are summed,
  and the ratio is taken on the sums.
- **G3: primary = pooled over the 3 courts (≥ OFF − 10 pts) + a per-court guard (≥ OFF − 20 pts).** At a feasible n, a per-court
  −10 test fails 15 % of no-effect courts (38 % for at least one of three). The −20 guard is ≈ 2 SE at 57 points (null ≈ 0.02 per court).
- **B5 kept as §10's proportion: ≥ 2/3 of the `hum` ON matches, pooled (≥ 12 / 18).**
- **B2 needs a denominator:** ≥ 1 200 CPU frames (10 s) of "CPU is rank 0 and the ball is on its enemy half", pooled per court.
  Below that the court's B2 is a FAIL by insufficiency, not a pass.
- **HumanSim = HumanSim3** (the WK-108b / WK-164b harness driver). §10 says "the WK-108b harness". CD7 used HumanSim5g, which is
  HumanSim3 plus a truce counter and a golden-bubble layer. The sports ball-chase plan is the same code, with no side logic.

### 14.2 Fixture (frozen)
- **Build:** a `git commit-tree` object whose tree is the tree of **this prereg commit** plus `scratch_test/` (the 4 harness files),
  made through a temporary index (the branch is never touched) and `git archive`d to `D:/Projects/GottaBounce/tools/out/wk/WK-205b_data/build/proj`
  (gitignored). Blob hashes are verified against the object. Custom user dir `gb_wk205b_build`, MCP autoload stripped. The object id is
  in `build/BUILD.txt` and in the BACKLOG / STATUS line that follows this commit.
- **Harness:** `tools/out/wk/WK-205b_data/harness/` = the WK-164b harness (WK164Boot/Rec + HumanSim3) renamed WK205Boot / WK205Rec,
  plus the arm keys in the dump. `mkjobs.py` → `jobs.txt` (78 lines), `run_jobs.sh` (2 lanes), `wk205b_stats.py` (this analysis).
- **Arms (env, applied in Tuning._ready; every other GB_* override unset):** OFF `GB_WK205=0` (K5 as shipped) · ON `GB_WK205=1` ·
  REF `GB_WK205=ref` (`wk108b_dropshot_side` false; best-case reference, not a ship candidate).
- **Courts:** SUNSET BEACH `dropshot_beach`, CORAL COVE `dropshot_reef`, THE DOME `dropshot_dome`.
- **Setups:** `bot` = 4 x InputBot L3 (seat 0 swapped to a bot, `human` group removed). `hum` = the CD7 / WK-131 couch replica: RED =
  HumanSim3 on pad:1 + pad:0, BLUE = HumanSim3 on kb + CPU L2.
- **Seeds:** 2051, 2052, 2053, 2054, 2055, 2056 for OFF and ON in both setups. REF: 2051 only, both setups (6 runs).
- **Length:** a match to 6 (`tune_sports_goal_target=6`, ends at MATCH_END; caps: 1 200 s combat, 1 400 s wall, 300 s per stage = stall).
- **Run order:** interleaved per seed (bot OFF, bot ON, hum OFF, hum ON, three courts each), REF last. Headless, `--fixed-fps 120`, `--gb-port=0`.
- **Run health (validity, not a bar):** all 78 runs reach MATCH_END with 0 SCRIPT ERROR and 0 stalls. A failed run is re-run once with
  the same seed and arm. If it fails again, the cell is reported short and the batch is not judged until the director rules.
  No extra seeds, no top-ups.

### 14.3 Metrics (exact; the probe keys are in `SportsMode.combat_tick`)
Frames = COMBAT physics ticks (120 Hz). "Alive" excludes `is_dead()`. Net x = midpoint of the two floor goal strips. All stages of a
match are summed per seat before any ratio.
- **S_seat** = `enemy / alive` per seat per match. **B1** = the unweighted mean over the CPU seat-matches of a court (`bot`: 4 x 6 = 24).
- **F_follow** = Σ `r0_ball_enemy_in` / Σ `r0_ball_enemy` (rank 0 = SportsMode `_ball_chase_rank`, humans counted; both counts are per
  seat per frame). **B2** pools CPU seats vs HumanSim seats in the `hum` ON matches of a court. Pass if CPU ≥ HumanSim − 15 pts and the CPU
  denominator ≥ 1 200. **Like for like (ruling 14.8 a):** the CPU and HumanSim ratios are the same keys under the same condition (that
  seat is its team's ball-nearest AND the ball is on its enemy half). The unconditional HumanSim enemy-half share (mean S_seat) is
  reported only, never in the bar.
- **Rally** = `last_goal.ball_t` of every point (ball clock). **B3** = median per court per setup.
- **H_empty** = Σ `own_empty` / Σ `own_ball` over CPU-only teams, `bot` setup, per court.
- **B5**: a `hum` ON match passes if the CPU seat's earliest stage with a first unforced crossing (`first_unforced_rc ≥ 0`; unforced =
  not `in_hitstun()`, not `is_super_active()`, fuel > 0) is stage 1 or 2. **B5 passes** if ON ≥ 12 / 18 (2/3) **AND** the ON share is
  strictly above the OFF share of the same 18 seed-matched `hum` OFF matches (ruling 14.8 b).
- **G1**: Σ `motion_health.stuck_episodes` and Σ `underside_bounces` over CPU players (human seats excluded) / CPU-minutes
  (combat_s x CPUs / 60), both setups pooled per court.
- **G3**: BLUE points / all points (`meta.team_scores`) in `hum` matches.
- Report-only: HumanSim S_seat, invasion points (`wk205_side.invade`: the scoring team's last touch was on the conceding half),
  smashes per combat-minute, every REF value.

### 14.4 Bars (frozen), each with its OFF value and best case from existing data

| Bar | Metric | OFF (existing data) | Best case (existing) | **Bar (ON)** | Check before data |
|---|---|---|---|---|---|
| **B1** | mean CPU S_seat, `bot`, per court | **0.85 / 1.18 / 1.13 %** (WK-164b G: BEACH / REEF / DOME; pre-164b OFF 0.94 / 0.52 / 1.00) | 39.8 % (K5 OFF, BEACH, 1 run) | **15-45 %** each court | OFF fails it, best case passes: discriminating |
| **B2** | CPU F_follow ≥ HumanSim F_follow − 15 pts, `hum`, per court | CPU ≈ 0 (K5 clamps the chaser's target at the net) | **unknown**: no per-frame data exists (CD7 SideProbe was unconditional 29-51 %) | **gap ≤ 15 pts**, CPU den ≥ 1 200 | Measured in the OFF arm. Risk: a HumanSim that follows ≈ 100 % leaves 15 pts for the CPU's climb over the 490 px net |
| **B3** | rally median, per court + setup | `bot` 16.1 / 12.6 / **10.8 s** (WK-164b G); `hum` 13.6 s (CD7 BEACH, 1 match) | unchanged by K5 (§1) | **8-20 s and ON ≥ OFF − 4 s** | **DOME `bot` sits 2.8 s above the 8 s floor**, and §10 predicts −0 to −3 s, so the low end lands under 8 s. That is the §12 tripwire working as designed, not a broken bar. Flagged |
| **B4** | H_empty, `bot`, per court | ≈ 0 by construction (measured in OFF) | REF measures it | **≤ 15 %** | Rendered ON 2v2 30 s BEACH: 0 / 2 816 frames (§14.6) |
| **B5** | `hum` ON matches with the first unforced CPU crossing in point 1-2 | 0 / 6 claimed (CD7: CPU 0 % across). K5's residual crossings at fuel 1-19 count as "unforced" under this definition, so OFF may be > 0 | 6 / 6 | **≥ 12 / 18 AND ON share > OFF share** | If OFF also reaches 12 / 18, B5 is reported **non-discriminating** (flag in `wk205b_stats.py`), the ON verdict stands as written, and it goes to the designer |
| **G1** | CPU stuck / underside per CPU-min, per court, setups pooled | stuck **11.1 / 10.2 / 12.2**, underside **1.69 / 1.53 / 3.03** (WK-164b G `bot`, round_stats motion_health) | — | **ON ≤ OFF x 1.25**, both | Rendered ON shows one underside of a type K5 already makes: a non-chaser flying home "up and over" brushes the ceiling at the net (§14.6) |
| **G3** | BLUE point share, `hum` | unknown for this build (measured in OFF). CD7 BEACH BLUE 6-4 | — | **pooled ON ≥ OFF − 10 pts; each court ON ≥ OFF − 20 pts** | §14.1 |

**WK-236 note (2026-11-21, gameplay-programmer; G1's line is unchanged).** WK-236 checked whether the stuck counter counts goats
frozen during the kickoff countdown. It does not: `motion_health.stuck_episodes` resets on GO and is snapshotted on STAGE_END entry.
Every counted episode in WK-164b matches a COMBAT-sampled edge, 0 locked. **G1's stuck OFF values stay as cited: 11.13 / 10.22 / 12.19
(BEACH / REEF / DOME, WK-164b G `ds`).** Corrected = uncorrected. The stand-in from the batch's own OFF arm (WK-164b OFF `ds`) is 11.13 /
11.00 / 12.47. Only WK-93 recordings counted frozen goats, and MatchRecorder now tags those `stuck_locked`
(`tools/wk236_stuck_audit.py`).

**Decision rule (unchanged from §10):** ship `wk205_chaser_crosses = true` only if B1-B5, G1 and G3 (pooled + guards) all pass, on all
three courts where a bar is per court. Any fail means no ship, and the designer re-rules in DECISIONS **before** any re-run. A G1
fail is a routing fix. The copy and the probe stay shipped either way. Tripwires from §12 are read from the same data: invasion
points > 70 % on any court, or rally median < 8 s, open the RL floor rule; B3 failing low on two courts reopens halves.

**My predictions (recorded so they can be wrong):** B1 18-30 % · B2 gap 5-15 pts · B3 −1 to −3 s, with DOME `bot` the likeliest
band fail · B4 1-5 % · B5 14-18 / 18 · G1 underside +5 to +20 % (the K5 return-home climb and ceiling brushes), stuck flat ·
G3 BLUE −5 to +10 pts · invasion points 25-50 %.

### 14.5 Execution
Not started. The headless slot is queued: WK-201c (running), WK-226b, then WK-109b, then this. To launch:
`bash tools/out/wk/WK-205b_data/harness/run_jobs.sh jobs.txt` (from the harness dir), then
`python -I wk205b_stats.py ../raw --json ../summary.json`.

### 14.6 Rendered evidence already taken (`7bb349a`)
- Copy stills, 1920x1080: mode card keyboard / pad `tools/out/wk/WK-205b_card_dropshot_{kb,pad}_1080.png` (28 px tag, 2 lines,
  right edge x 1789 < 1824 safe); in-match tip keyboard / pad `WK-205b_tip_{kb,pad}_1080.png` (32 px, one line, x 516-1403).
- Live 1v1 probe (pad, BEACH, switch flipped ON in game): the CPU's first unforced crossing at 5.55 s, 1 235 / 1 970 alive frames
  across, F_follow 1 235 / 1 407, and it scored an invasion point (last touch x 589 vs net 1 400).
- WK-93 recording `tools/out/rec/WK-205b_beach_on` (GB_WK205=1, 4 x L3, BEACH, 30 s, seed 7), looked at. Chasers go **over the net
  top** (f74-f80 BILLY over the tape contesting BUTCH; no head-bang into the mesh). Mixed scrums on both halves (f94-f164 RED on BLUE's
  half, f284-f334 ZIGGY on RED's). The rank-1 supporter holds home at the net (f300 BUTCH). One rank-swap return brushes the ceiling
  above the net (f190; an `under` event, the K5 "fly home up and over" aim). Probe: seats 14 / 46 / 0 / 62 % across, H_empty 0.

### 14.7 Build + pipeline smoke (recorded AFTER the freeze; NOT A/B data, does not change any bar)
- Build object **`0b873c7`** (= tree of `732afc7` + `scratch_test/` harness), archived to `tools/out/wk/WK-205b_data/build/proj`,
  476 blobs verified, no uncommitted hunks from other lanes (e.g. WK-201c) inside, `wk108b_guard_turn_mult` 2.0, switch false.
- One rendered 45 s smoke of the harness on that build (`smoke/on.hum.dome.2099`, seed 2099, not an A/B seed): 0 SCRIPT ERROR, probe
  rows on every stage, `wk205b_stats.py` runs end to end. Pilot signal for the director/designer **before** the batch: in `hum`, BLUE's
  HumanSim teammate is the chaser most of the time, so the CPU is rank 0 with the ball across mostly in short transients (stage 1: 65
  frames) and its F_follow read **34 % (552 frames) vs HumanSim 68 %**. HumanSims chase regardless of rank. B2 may therefore fail by
  construction rather than by behaviour. n = 1 and 45 s; no bar or code was changed on it.
  *Clarification (14.8):* both figures were already like for like. Per seat, HumanSim F_follow 782/1 300, 818/1 212 and 1 518/2 092
  (pooled 67.7 %, 4 604 frames) count only frames where that HumanSim was its team's ball-nearest with the ball across, the same keys
  as the CPU's 190/552. The unconditional HumanSim share is 43.7 % (CPU 14.1 %). The gap is behaviour, not a mix of two definitions.

### 14.8 Director rulings applied before data (DECISIONS 2026-11-21 "WK-205b PREREG RULINGS", 2200fc5) — re-frozen at this commit
- Accepted as written: n = 6 seeds, G1 pooled over setups, G3 pooled + per-court −20 guard, B5 as a pooled proportion, B2 1 200-frame floor.
- (a) **B2 like for like.** Already the §14.3 definition (one probe loop, `SportsMode.combat_tick`, increments `r0_ball_enemy` /
  `r0_ball_enemy_in` for every seat under the same test). Made explicit in §14.3 and in `wk205b_stats.py`. B2 rows now also print
  `hum_den` and the report-only `hum_S_uncond_report`.
- (b) **B5 also needs ON > OFF** (share of `hum` matches, ON vs OFF). Added to §14.3 / §14.4 and to the script.
- (c) B3 DOME `bot` stays as written (it guards "rallies stay rallies").
- SUNSET BEACH court blurb ("Spike it over, keep it up.") goes to ui-ux with the copy nod. Not part of this A/B.
- The game code under test is unchanged (`7bb349a`). The A/B build is re-made from this commit's tree + the unchanged harness
  (§14.2), and the object id is in `build/BUILD.txt` and the BACKLOG line. The stats script was re-checked on the smoke run and on a
  scratch fixture (the smoke file copied into all 12 OFF/ON cells; B5 ON = OFF → FAIL as intended).

### 14.9 A/B RESULTS (qa, 2026-11-22; bars applied exactly as frozen in 14.3 / 14.4 / 14.8, no re-reading after data)
- **Fixture:** build `5a4a2d1` (tree of `89db4ce` + `scratch_test/`; 479 src/scenes/levels/scratch_test blobs re-verified before the
  batch; src/scenes/levels identical to `7bb349a`), `tools/out/wk/WK-205b_data/build/proj`. `raw/` was empty before the batch (no
  superseded runs to set aside). 78 jobs from the frozen `jobs.txt`, `run_jobs.sh` 2 lanes, 13:08-14:13. Frozen `wk205b_stats.py` run
  unchanged: `python -I wk205b_stats.py ../raw --json ../summary.json` (stdout in `stats_output.txt`).
- **Run health:** 78 / 78 reached MATCH_END, 0 SCRIPT ERROR, 0 stalls, 0 runs without the probe, every job exit 0. No re-runs needed.

| Bar | Court / cell | OFF | ON | Line (frozen) | Result |
|---|---|---|---|---|---|
| B1 mean CPU S_seat, `bot` | BEACH / REEF / DOME | 0.5 / 0.6 / 1.2 % | **23.5 / 23.3 / 24.4 %** | 15-45 % | **PASS** x3 (REF 35.6 / 35.1 / 37.5 %) |
| B2 CPU F_follow vs HumanSim, `hum` ON | BEACH | CPU 6.1, Hum 75.9 % | CPU **44.1** vs Hum 72.8 % (gap **28.7**; CPU den 12 442) | gap ≤ 15 pts, den ≥ 1 200 | **FAIL** |
| | REEF | CPU 8.2, Hum 72.0 % | CPU **55.6** vs Hum 72.8 % (gap **17.1**; den 13 882) | same | **FAIL** |
| | DOME | CPU 1.6, Hum 73.9 % | CPU **52.0** vs Hum 73.1 % (gap **21.1**; den 10 648) | same | **FAIL** |
| B3 rally median, `bot` | BEACH / REEF / DOME | 15.7 / 17.1 / 12.5 s | 13.1 / 16.0 / **9.7 s** | 8-20 s and ON ≥ OFF − 4 s | **PASS** x3 (DOME 1.7 s above the floor, −2.8 s vs OFF) |
| B3 rally median, `hum` | BEACH / REEF / DOME | 14.2 / 13.3 / 12.8 s | 12.0 / 14.6 / 12.2 s | same | **PASS** x3 |
| B4 H_empty, `bot` | BEACH / REEF / DOME | 0.1 / 0.1 / 0.2 % | 3.1 / 4.2 / 2.6 % | ≤ 15 % | **PASS** x3 (REF 5.2 / 13.6 / 12.9 %) |
| B5 first unforced CPU crossing in point 1-2, `hum` | pooled | 1 / 18 | **14 / 18** | ≥ 12 / 18 AND ON > OFF | **PASS** (discriminating: OFF < 12 / 18) |
| G1 stuck / CPU-min, setups pooled | BEACH / REEF / DOME | 10.28 / 10.26 / 11.56 | 9.63 / 9.03 / 10.34 (x0.94 / 0.88 / 0.89) | ON ≤ OFF x 1.25 | pass x3 |
| G1 underside / CPU-min, setups pooled | BEACH / REEF / DOME | 2.21 / 2.15 / 2.73 | **3.67 / 3.33 / 4.43 (x1.66 / 1.55 / 1.62)** | ON ≤ OFF x 1.25 | **FAIL** x3 → **G1 FAIL** on all three courts |
| G3 BLUE point share, `hum`, pooled | 3 courts | 43.1 % (69 / 160) | 43.3 % (65 / 150) | ON ≥ OFF − 10 pts | **PASS** |
| G3 per-court guard | BEACH / REEF / DOME | 38.2 / 39.3 / 53.1 % | 34.6 / 30.6 / 65.3 % | ON ≥ OFF − 20 pts | **PASS** x3 |

**Verdict under the frozen decision rule: NO SHIP.** B2 fails on all three courts (gap 17-29 pts; the CPU denominator is ample
everywhere, so it is behaviour, not insufficiency) and G1 fails on all three courts on underside bounces (stuck improves). B1, B3, B4,
B5, G3 pass. `Tuning.wk205_chaser_crosses` stays **false** (not touched). Per §10 / §14.4 the designer re-rules in DECISIONS before any
re-run; the G1 fail is, by the frozen rule, a routing fix and not a reversal of the ruling. The copy and the probe stay shipped.

**Report-only (no bar):**
- HumanSim S_seat (sanity band 25-55 %): OFF 42.9 / 42.2 / 42.1 %, ON 42.9 / 42.5 / 40.0 % (BEACH / REEF / DOME). In band.
- CPU S_seat in `hum`: OFF 1.4 / 1.4 / 0.8 % → ON 13.5 / 24.3 / 20.5 %.
- G1 underside by setup (per CPU-min, OFF → ON): `bot` 1.90 → 3.33, 1.91 → 2.50, 2.85 → 4.09; `hum` 3.53 → 5.39, 3.37 → 7.21,
  2.13 → 5.92 (BEACH / REEF / DOME). REF `bot` (n = 1): 0.76 / 0.87 / 2.54, i.e. K5 fully off does not show the rise; the ON arm's
  extra underside sits in the mixed K5 state (chaser free, supporters braking / flying home over the net). Not diagnosed further.
- Invasion points (scoring team's last touch on the conceding half), OFF → ON: `bot` 1.8 → 56.7 %, 5.1 → 61.1 %, 0.0 → 63.2 %;
  `hum` 80.0 → 80.8 %, 80.4 → 73.5 %, 79.6 → 75.5 %; pooled per court 40.5 → 67.9 %, 41.7 → 67.0 %, 38.2 → 68.9 % (BEACH / REEF /
  DOME). **§12 tripwire "invasion points > 70 % on any court":** pooled per court it is not crossed (max 68.9 %); per setup the ON `hum`
  cells are > 70 % on all three courts, but so is OFF `hum` (~80 %, HumanSims invading under K5). Which reading the tripwire means is the
  designer's call; flagged, not ruled here.
- §12 tripwire "rally median < 8 s": not crossed (lowest 9.7 s, DOME `bot` ON). "B3 failing low on two courts": not crossed.
- Smashes per combat-minute, OFF → ON: `bot` 2.49 → 3.01, 3.21 → 3.26, 3.05 → 3.06; `hum` 4.05 → 4.40, 2.62 → 3.87, 3.29 → 4.05.
- vs the §14.4 predictions: B1 23-24 % (pred 18-30) · B2 gap 17-29 (pred 5-15, missed) · B3 −1.1 to −2.8 s `bot`, DOME stayed in
  band · B4 2.6-4.2 % (pred 1-5) · B5 14 / 18 (pred 14-18) · G1 underside +55 to +66 % (pred +5 to +20, missed), stuck −6 to −12 % ·
  G3 pooled +0.2 pts (pred −5 to +10) · invasion 57-63 % `bot` / 67-69 % pooled (pred 25-50, high).
- Data: `tools/out/wk/WK-205b_data/raw/` (78 json + log), `summary.json`, `stats_output.txt`, `batch.log`.

---

## Sources (genre section)
- Rocket League Dropshot rules: [Epic Games help, "What is Dropshot in Rocket League?"](https://www.epicgames.com/help/en-US/c-202300000001622/c-202300000001682/a202300000017643)
  (fetch blocked; rules as summarised by search), [player.one](https://player.one/rocket-league-new-game-mode-dropshot-volleyball-meets-floor-lava-588696),
  [thegamer, Dropshot tips](https://www.thegamer.com/rocket-league-dropshop-tips/), [gamesbeat](https://gamesbeat.com/?p=136529)
- Brawlhalla Volleybrawl: [brawlhalla.wiki.gg](https://brawlhalla.wiki.gg/wiki/Volleybrawl)
- Brawl Stars Volley Brawl: [gamingonphone guide](https://gamingonphone.com/guides/brawl-stars-volley-brawl-guide/),
  [metaforge](https://metaforge.app/brawlstars/modes/volley-brawl) (whether the net is a wall is not confirmed by these sources)
