# WK-CD11: Creative Director cold playthrough #11 (2026-11-22)

**Build:** `weekend/polish` pinned at **65e1858** (a `git archive` export into my scratch folder plus a copy of the repo's import
cache). Other agents' uncommitted `Tuning.gd` / `SportsMode.gd` edits (WK-205c / WK-230 WIP, several switches defaulting `true`) are
**not** in it. Parse gate on the export: 0 `Parse Error` / `hides a native` / `Failed to load script` / `not declared`. One rendered
process on **port 9101** (real GPU, 1280x720 window). Other ports were left alone.

**Why early:** the director pulled the trigger because several player-facing changes landed today. Rocketball kickoff gates are
**removed** by owner ruling (7f3ba42, scoring live from GO), plus the WK-247 goal-ball explosion (d205db5 + 38bd78b + 112a3c2),
WK-241i per-goat drawn ball size (b6cfa85) and the WK-246 audio priority reserve (5effc26).

**Rig (same as CD3-CD10 unless noted):**
- Couch: **pad 0 = P1, pad 1 = P2, keyboard = P3, plus one CPU.** Sports: RED = P1 + P3, BLUE = P2 + CPU.
- Menus, lobbies, pause, end cards: driven by hand with scripted pad / keyboard presses.
- Match humans: **HumanSim5g, unchanged** (md5 8410119505ebdf83fb75c376cbddb5ca).
  - **Exception: Rocketball match 2 (THE BOX rematch).** P1 was flown by my own hand pilot (`handrb.py`), a naive "rush the ball at
    GO, get goal-side, super when lined up" player deciding about 8 times a second. P2 / P3 stayed on a HumanSim copy that skips seat 0
    (`HumanSimHand.gd`). That match is the "what does a human who just mashes at kickoff get" sample. It is **not** comparable to
    CD10.
- **Goats:** P1 **PUFF**, P2 **IMP**, P3 **GRIT** + CPU POGO in Brawl. Trials: PUFF + IMP. Sports still seats the 4 team goats (see
  CD11-06): POGO / BUTCH / BILLY + CPU ZIGGY.
- New scratch probes, injected at runtime and not repo code (copies in `tools/out/wk/WK-CD11/data/*.txt`):
  - `KickProbe`: per goal, the ball clock since GO, the touch list and the scorer.
  - `StateClock`: wall seconds per runner state and seconds of live ball.
  - `GoalCam`: in-engine frame grabs of the first 1.6 s after a goal. Saving the frames slows the game during the capture, so look
    at those frames, don't time them.
- Reused probes: `SfxLog`, `FrameProbe`, `RefLog`, `EmptyProbe`, `TouchProbe`.
- `settings.cfg` and `save.json` were backed up first. settings.cfg was restored afterwards; md5 d3a8a1f6 matches the backup. My
  matches had cleared SCRAPWORKS and bumped the counters. save.json never changed (md5 9bfa417b).

**Route:**
1. Title → PLAY → BRAWL lobby (PUFF / IMP / GRIT) → **MEADOW MILE** to 10.
2. CHANGE ARENA (LAST PLAYED shown) → **THE SCRAPWORKS** (hazards) to 10.
3. QUIT TO MENU → **ROCKETBALL THE BOX** full match (HumanSim) → REMATCH with my hand pilot on P1 (full match).
4. QUIT TO MENU → **TRIALS FLIGHT SCHOOL** 2P (PUFF + IMP restored from Brawl): FS1 by hand, one FS2 attempt.
5. Pause → hold QUIT TO MENU → **DROPSHOT SUNSET BEACH** full match → stop.

**Evidence:**
- Stills: `tools/out/wk/WK-CD11/CD11_*.png` / `.jpg`. Every one cited was looked at.
- Contact sheets: `CD11_rb1_ko02_sheet.png`, `CD11_rb1_ko10_sheet.png`, `CD11_box2_burst_sheet.png`, `CD11_beach1_burst_sheet.png`.
- Data: `tools/out/wk/WK-CD11/data/`. Brawl: `m1.json`, `m2.json`. Sports: `rb1_kick.json`, `rb2_kick.json`, `ds1_kick.json`.
  Hand pilot: `hand_box.json`. Watch logs: `*_watch.log`.

**Not judged (honestly):**
- **The second Rocketball court (LONG HAUL or another).** The owner paused the studio mid-pass, so THE BOX was played twice instead.
  LONG HAUL T2 (empty-tank streaks) is still unmeasured, now for the 2nd pass in a row.
- **FLIGHT SCHOOL 8 and 9 by real play** (CD10 watch 5), for the same reason. Only FS1-2 were touched.
- **Audio by ear** (11th pass): the WK-246 priority reserve, the WK-247 pop + boom. Events only.
- **WK-241i in play.** Its own note says drawn sizes are equal in play except PUFF (`size_scale` is not live). PUFF reads fine at
  Brawl zoom (`CD11_m1_c004_1.png`, `CD11_m2_c004_0.png`), and nothing else changes for a player.
- The WK-186b tag dwell rig, golden drops beyond one SCRAPWORKS match, and a super held through hitstun.
- Real hands.

---

## Verdict: **Brawl SHIP · Rocketball FIX · Dropshot SHIP · Trials SHIP (thin) · Goal explosion SHIP**

There is no P0. There is **one P1**, and it comes from the owner's ruling meeting old HUD:
- With scoring live from GO, the first ~1.2 s decides most points on THE BOX.
- In exactly that window, the **KICK OFF!** banner sits on the kickoff lane.
- At match point, the **MATCH POINT plate covers the ball itself** (CD11-01).

Instant kickoffs are **fun the first few times and a coin flip by the tenth**:
- On THE BOX, **64 % of points (14/22) were scored within 4 s of GO**, and **8 of those 22 within 2 s**.
- The median point was **1.8 s** (HumanSim match) and **3.8 s** (hand-pilot match).
- A full first-to-6 match took **84 s** of wall time, and **35 %** of that was goal / intro / countdown.
- CD10 (gated) had 0 goals inside the gate window and a 7.5 s median point.

The fix the owner wants is not "bring the gate back". It is to **make the kickoff a readable, varied contest instead of a symmetric
race**. See **Instant kickoffs** below. The goal explosion is the best new thing in the build.

| Area | Verdict | One line |
|---|---|---|
| **Front end** | **SHIP** | PUFF / IMP / GRIT picked once came back in Trials after a sports detour (WK-244b works); CHANGE ARENA opens on LAST PLAYED; end cards add up. Sports still offers 4 goats (CD11-06, known WK-244c) |
| **Brawl** | **SHIP** | 23 stages, humans 100 % airborne / boosting 25-52 %, super = last hit **51 % pooled** (MEADOW 57, SCRAP 44). Waits MEADOW 4.7 / 13.8 s, SCRAP 3.6 / 19.5 s (CD10 SCRAP 9.4 / 26.6) |
| **Rocketball** | **FIX** | THE BOX: kickoff HUD hides the decisive moment (CD11-01, P1); the kickoff is a symmetric race that decides most points (CD11-02, P2); short matches dominated by resets (CD11-03, P2) |
| **Goal explosion (WK-247)** | **SHIP** | Reads instantly as "the ball blew up" in the team colour, and is over in ~1 s during the freeze, so it costs no play time. Repetition on THE BOX is a watch (CD11-04) |
| **Dropshot** | **SHIP** | BEACH RED 6-4, 10 points, median 8.7 s, 0 inside 4 s; the card adds up (3+3 / 3+1); beach-ball shards in the burst |
| **Trials** | **SHIP (thin)** | FS1 home by hand in ~3 s; FS2 hint "FLY UP, THEN TAP X TO SUPER!" is clear, and my first try fell ~100 px short (normal first-try miss). FS3-9 not played |

---

## Instant kickoffs (the owner's ruling, judged as felt)

**What a player sees on THE BOX** (`CD11_rb1_ko02_sheet.png`, `CD11_rb1_ko10_sheet.png`, `CD11_box2_burst_sheet.png`):
1. The countdown ends and **KICK OFF!** fills the centre third of the court.
2. The ball is tossed straight up from (1000, 380), almost to the score chip.
3. Each team flies out from its own goal mouth, 551 px away. The CPU keeper (ZIGGY) parks in its net.
4. The two front goats meet the ball at **1.07-1.33 s** (first touch, 11 of 11 HumanSim goals).
5. Whoever wins the collision has a clear 710 px lane to a goal mouth. The ball is in the net **0.4-0.6 s later**.
6. BOOM: the explosion, GOAL!, and 2.6 s later the same thing again.

**Numbers:**

| | THE BOX m1 (HumanSim) | THE BOX m2 (hand pilot P1) | Pooled BOX | CD10 BOX (gated) | Dropshot BEACH |
|---|---|---|---|---|---|
| Points | 11 (BLUE 6-5) | 11 (RED 6-5) | 22 | 10 | 10 |
| Median ball clock at goal | **1.8 s** | **3.8 s** | | 7.5 s | 8.7 s |
| Within 4 s of GO | 8 (73 %) | 6 (55 %) | **14 (64 %)** | 0 in the window | 0 |
| Within 2 s of GO | 6 | 1 | **7** | 0 | 0 |
| One-touch goals (1 touch total) | 2 (1.74 s, and an **own goal at 1.65 s**) | 0 | 2 | | |
| Own goals | 3 (2 at ≤ 2.3 s) | 3 (2 at ≤ 2.3 s) | **6, 4 of them in the kickoff scramble** | | |
| Live ball / wall time | n/a (my shots slowed this match) | **53.8 / 83.9 s (64 %)** | | | 107 / 139 s (77 %) |

The owner's early data (49 % of couch goals within 4 s, rally median 4.1 s) lies between my two matches. So these numbers are not
harness noise.

**How it felt:**
- **The first one is great.** A 1.6 s goal that explodes is a real laugh. The kickoff own goal (BILLY: one touch, straight into his
  own net, 1.65 s) is pure Pillar 3 comedy. Mashing toward the ball at GO is exactly what a first-timer does, and it pays off
  immediately. That is low floor.
- **By the tenth it is a slot machine.** Both teams take the same race from mirrored spots to a ball at the same height, every time.
  The point is decided by who arrives a frame earlier and how the noses line up, and nobody can read that live. There's no
  "I outplayed you", only "it went in". Both teams usually touch the ball (only 2 of 22 points went in untouched by the conceding
  team), but those touches come inside the same 0.3 s pile-up, not as a save or a play.
- **The fantasy check:**
  - **Flying:** yes, everyone launches at GO.
  - **The super as the decisive move:** partly. My hand pilot's kickoff super (fired 0.48-0.57 s after GO, 250-325 px out, aligned)
    scored once at 1.41 s and put one into its own net at 2.22 s.
  - **Constant motion:** yes.
  - **"One more round":** the match is over before the couch settles in (84 s). Fun, but slight.

**How to make instant kickoffs great (not "put the gate back"):**
1. **Clear the kickoff of HUD (CD11-01).** KICK OFF! and MATCH POINT must never cover the toss arc or the ball in the first 1.5 s:
   dock them at the top edge, shrink them at GO, or fade them by the first touch. With the gate gone, this is the most important
   second of the point.
2. **Make the first contact a decision, not a coin flip (CD11-02).** Use the per-court kickoff data (`levels/sports/*.json`
   `kickoff`):
   - **Vary the kickoff:** RL-style diagonal / offset slots that rotate per kickoff, or a ball released with a random lateral drift
     or from a random ceiling chute. Then the race differs each time and the closer team has a read.
   - **Make the meeting point demand an angle:** toss higher (above the goal-mouth band) so a winning contact sends the ball down
     into a defended area rather than straight at the net.
   - **Give the kickoff a counter:** a second-man role (the keeper already parks) that can actually stop a straight shot. THE BOX's
     710 px lane at full super speed beats the keeper's reaction today.
3. **Size the match to the new pace (CD11-03).** At 2.6 s of ceremony per point and a ~4 s median point, THE BOX's first-to-6 lasts
   about 1.5 minutes. Options: first-to-more on the small Tier-1 courts, or a faster STAGE_END on kickoff goals so play outweighs
   reset. This is the owner's / designer's call; I report the number.
4. **Keep the comedy.** Kickoff own goals are funny and should stay. The OWN GOAL! headline already lands them.

---

## Goal ball explosion (WK-247), judged in motion

- `CD11_box2_f01_t0076.jpg`: a big pink flash ring with a white BOOM core right on the goal mouth.
- `CD11_box2_f05_t0329.jpg`: red team stars, cream shell chunks of the ball and gold sparkles fly out over ~1 s. The sprite is gone,
  so it really reads as "the ball blew up".
- Dropshot (`CD11_beach1_burst_sheet.png`): striped beach-ball shards in the corner. Same read, different ball. Good.
- **Readability:** it plays during the STAGE_END freeze, so it covers no live play. It briefly covers the keeper and nearby goats in
  the flash frame, which is harmless. The white core fix holds: the core is the brightest shape.
- **Ship.** The one thing to watch is frequency (CD11-04). On THE BOX it fired every ~7.6 s of wall time in m2.

---

## Findings

### CD11-01 [P1][S] At kickoff the HUD covers the decisive moment: KICK OFF! sits on the lane, and at match point the MATCH POINT plate hides the ball

- **Evidence:**
  - `CD11_rb1_ko10_sheet.png` (RED 5-4, match point). The **MATCH POINT · NEXT RED GOAL WINS** plate sits top-centre, exactly over the
    ball's toss apex. In frames 1-4 the ball is behind the plate; only a sliver shows under it in frame 4. That point was decided by
    one touch at **1.22 s** (own goal at 1.65 s).
  - `CD11_rb1_ko02_sheet.png`: **KICK OFF!** covers the centre third. P3's charge toward the ball is half hidden behind the letters
    (frame 5).
  - Same family in Brawl: the **BOUNCE!** word at GO sits on top of P1's spawn (`CD11_m1_c005_0.png`).
- **Why P1:** this is a gameplay-readability failure on the single most decisive second of a Rocketball point. That second used to be
  dead time behind a gate, so the overlap didn't matter. Now it does (Pillar 5, readable chaos).
- **Direction (ui-ux-designer → gameplay-programmer):**
  - Dock MATCH POINT on the score chip, not over the court.
  - Fade or shrink KICK OFF! at GO, or place it outside the toss column.
  - Gate: a rendered check that the ball's screen rect never meets a banner rect in the first 1.5 s, on every court, at 1P / 2v2 /
    match point.
- **Maps to:** new (suggest **WK-248**).

### CD11-02 [P2][M design] THE BOX kickoff is a symmetric race that decides most points (64 % within 4 s); make it a varied, readable contest

- **Evidence:** `rb1_kick.json` / `rb2_kick.json` and the table above.
  - First touch at 1.07-1.33 s every kickoff; goal 0.4-0.6 s later on the fast ones.
  - 4 of 6 own goals were in the scramble.
  - Hand-pilot kickoff supers (`hand_box.json`): fired at 0.48-0.57 s, one direct goal at 1.41 s, one own goal at 2.22 s.
  - Court data: ball (1000, 380); 2v2 slots (449, 283 / 477); mouths x 290 / 1710.
- **Read:** the owner wants instant goals, and they are fun. What makes them repetitive is that every kickoff is the same mirrored
  race with no read.
- **Direction (game-designer + level-designer):** pick one or two of the levers in "How to make instant kickoffs great" (vary the
  slots / drop, raise the meeting point, give the keeper a counter). Measure:
  - share of points ≤ 4 s and ≤ 2 s;
  - the **distribution of first-touch time** (it should spread out);
  - "conceding team touched it" rate.
  Run on THE BOX + LONG HAUL. **No gate.**
- **Maps to:** new (suggest **WK-249**), with WK-218b's no-gate re-measure as its baseline.

### CD11-03 [P2][S design] A first-to-6 on THE BOX is over in ~84 s, and 35 % of it is goal / intro / countdown

- **Evidence:** `StateClock` m2: COMBAT 53.8 s, STAGE_END 12.8, COUNTDOWN 11.6, INTRO 4.4. That is 2.6 s of reset per point against a
  3.8 s median point. Dropshot BEACH, same rig: 77 % live.
- **Read:** fine for a quick couch game. But the match ends before anyone has learned the court, and the ceremony beat (BOOM, GOAL!,
  KICK OFF!) is now the most repeated thing on screen.
- **Direction (game-designer, owner call):** goal cap per court tier, or a shorter post-goal freeze when the point lasted < 3 s.
  Decide after CD11-02 changes the kickoff.
- **Maps to:** new (suggest **WK-250**, low), or fold into WK-249.

### CD11-04 [P3][—] Watch: goal-explosion fatigue at the new goal rate

- **Evidence:** 11 explosions in 84 s on THE BOX m2.
- **Read:** it still felt good on the 11th. But it is now the most frequent big effect in the game.
- **Direction:** none now. If a later pass or the owner says "too much", add a smaller variant for points under ~2 s (a
  kickoff-goal "pop") and keep the full BOOM for real rallies and match point.
- **Maps to:** WK-247 watch (no new id).

### CD11-05 [P3][—] Brawl numbers: CD10-03 waits improved, super-last back to 51 %, three super-into-the-void openers on MEADOW

- **Evidence:** `m1.json`, `m2.json`.
  - SCRAPWORKS waits 3.6 / 19.5 s, 2 over 15 s (CD10: 9.4 / 26.6 / 7).
    - Bumper Gauntlet: a human-vs-CPU tail of 10.7 s, with GRIT waiting 19.5 s.
    - Pinball Pit: a human-vs-human tail of 15.1 s.
  - Super = last hit: MEADOW 16/28, SCRAP 11/25, pooled **51 %** (CD10 46 %).
  - MEADOW: 3 human self-KOs before 2 s, all at vx 1,850-2,050 px/s off the void edge. HumanSim supers across a gap that overshoot.
  - Golden drops on SCRAPWORKS: 3, 1 collected; Pinball Pit `fallback` 334 / 1,935 px (lopsided again).
- **Read:** no regression. The waits look better than CD10, and the super is still the top finisher. The void-overshoot openers are
  the super gamble working as designed on an easy circuit, so this is a watch.
- **Maps to:** WK-206 (folded) · WK-226b (drop) · no new id.

### CD11-06 [P3][—] Carry-over: sports still seats the 4 team goats (WK-244c off), and the seat memory works

- **Evidence:**
  - Rocketball lobby: PUFF → POGO, IMP → BUTCH, GRIT → BILLY, "GOAT = TEAM" (`CD11_11_rb_lobby.png`).
  - The Trials lobby after sports gave back PUFF / IMP / GRIT (`CD11_20_ds_lobby.png`), so WK-244b works.
- **Maps to:** WK-244 (244c switch + its CD felt pass). No new id.

### Nits (no id)

- An unseated keyboard's ESC in a 2-pad Trials run opened PAUSED · P1, and pad 0's d-pad / A then did nothing. The keyboard
  navigated it (`CD11_28_pause2.png`). Seen once; check pause ownership vs the device that opened it.
- MEADOW stage-start zoom 0.35 makes goats ~20 px at 720p on wide arenas (`CD11_m1_c006_1.png`). That's the parked owner item
  WK-152.

---

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** Brawl humans 100 % airborne, boosting 25-52 %; every Rocketball kickoff is a launch |
| Do distances require boost or super? | **Yes** in Brawl and Trials. On THE BOX the kickoff distance (551 px) is one burst, which is part of why the race is uniform |
| Is the super the decisive kill? | **Yes in Brawl** (51 % of credited KOs, top finisher). In Rocketball a kickoff super can score in 1.4 s; it's strong, not yet a read |
| Constant motion, no camping? | **Yes.** The CPU keeper parks in the net at kickoff by design |
| Looks and feels like the references in motion? | **Yes.** The goal explosion pushes sports toward Rocket League's goal moment |
| Would a first-time group want "one more round"? | **Brawl and Dropshot: yes.** Rocketball on THE BOX: they'll laugh at the first kickoff goals, then the match is over in 84 s with no story; fix CD11-01/02 |

## Producer re-rank suggestion (#16)

1. **CD11-01** (P1, S): kickoff HUD occlusion. Small, and it protects the owner's ruling.
2. **CD11-02** (P2, M design): kickoff variety / readability on the no-gate HEAD, with WK-218b as the baseline.
3. **CD11-03** with CD11-02.
4. Carry the unplayed CD11 scope into **WK-CD12**: LONG HAUL (T2 empty streaks + the kickoff share on a long court), FS8 / FS9 by
   real play, WK-186b tags, and audio if the owner switched sets.

**Closing note:** the owner was right that a goal straight off the kickoff is fun, and the new explosion makes every goal a moment.
What the ruling exposed is that THE BOX's kickoff was built for a world where it didn't matter: mirrored slots, a vertical toss, and
banners parked over the action. Make that first second readable and varied, and instant kickoffs become the hook rather than the
coin flip.
