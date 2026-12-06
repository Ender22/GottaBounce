# WK-CD12: Creative Director cold playthrough #12 (2026-12-06)

**Build:** `weekend/polish` at **5418b70** (HEAD). I exported it with `git archive` into my scratch folder and copied in the repo's
`.godot` import cache, so other agents' uncommitted work (WK-249 fix pass in `InputBot.gd` / `SportsMode.gd` / `Tuning.gd`,
`the_box.json` kick slot) is **not** in this build. Parse gate on the export: 0 `Parse Error` / `hides a native` / `Failed to load
script` / `not declared`. I ran one rendered process on **port 9104** (real GPU, 1920x1080 window) and two fixed-fps recordings
(`--gb-port=0`, 1280x720, 30 fps) after it stopped. I left other ports and BeatSamurai alone.

Switches at boot, read back over eval: `wk248_on` true, `wk251_court_camera_frame` true, `sports_kickoff_rule` 0 (no gates),
`wk249_kick_rule` 0, `wk244c_on` false, `wk230b_settled_strike` false, `sfx_set` "old" (CLASSIC), music set "old".

**Rig (CD11's rig, slimmed to 2 humans as the brief asks):**
- Couch: **pad 0 = P1, pad 1 = P2, plus 2 CPUs** in every versus mode.
  - Rocketball: RED = P1 + CPU BILLY, BLUE = P2 + CPU ZIGGY.
  - Brawl: P1 PUFF, P2 CHIVO, CPUs GRIT (L2) and BUTCH (L3).
  - Trials: PUFF + CHIVO co-op.
- Menus, lobbies, end cards: I drove them with scripted pad presses.
- Matches were played by **HumanSim5g, unchanged** (md5 8410119505ebdf83fb75c376cbddb5ca, the same pilot as CD9-CD11).
- Trials were flown by my own naive pilots, which act only on what a player can see:
  - `trial.py`: fly at the ring, let go to refuel, and on FS2 follow the hint literally (fly up, X before you sputter).
  - `pend12.py` (FS8): on each pad, wait until every ball between me and the next pad is swinging away or already past, then fly.
  - `climb12.py` (FS9): pad by pad, refuel on each one.
- Probes (scratch, injected at runtime, not repo code). Copies are in `tools/out/wk/WK-CD12/data/*.txt`.
  - Reused: `KickProbe`, `TouchProbe`, `EmptyProbe`, `StateClock`, `GoalCam`, `CamProbe`, `FrameProbe`, `RefLog`.
  - New `CamSports`: camera centre / zoom plus every goat's and the ball's screen position, each physics tick, in sports and Brawl.
  - New `SfxLog2`: every SFX play per key per frame, plus the AudioManager drop / steal / priority counters.
- Back-ups: `settings.cfg` and `save.json` were backed up first. My matches bumped the progression counters (matches 19 → 20,
  sports 75 → 77, `scrapworks:1`), so I restored settings.cfg afterwards (md5 88b6ffd0 = the backup). save.json never changed
  (md5 9bfa417b).
- **Timing caveat:** gbplay screenshots stall the game for a moment. Every duration below is **game time** (ball clock, physics
  ticks), not wall time. Ball-clock sums match the probe's live seconds to 0.1 s on both courts.

**Route:**
1. Title → PLAY → ROCKETBALL lobby (P1 + P2 join, CPUs fill 2v2) → **LONG HAUL**, a full match.
2. CHANGE COURT (LONG HAUL is tagged LAST PLAYED) → **THE BOX**, a full match.
3. QUIT TO MENU → BRAWL lobby: seats came back as POGO / BUTCH, I changed them to PUFF / CHIVO → **THE SCRAPWORKS** to 10.
4. QUIT TO MENU → TRIALS: PUFF / CHIVO were remembered → **FLIGHT SCHOOL**: FS2 by pilot, FS3-7 by teleport fixture, FS8 and
   FS9 by pilot (the last goat on FS9 by fixture) → CIRCUIT CLEAR.
5. Port stopped. Two fixed-fps Brawl recordings (`crosswind_pillars`, and `gravity_gauntlet` with seats 2 and 3 eliminated) to
   look at the moved spawners.

**Evidence:**
- Stills: `tools/out/wk/WK-CD12/CD12_*.png` / `.jpg`. Everything cited below was looked at.
- Sheets:
  - `CD12_lh1_goal1_sheet.png`, `CD12_lh1_rally_sheet.png`
  - `CD12_box1_k09_sheet.png`, `CD12_box1_goal_sheet.png`
  - `CD12_sc1_sheet.png`
  - `CD12_fs8_sheet.png`, `CD12_fs9b_sheet.png`
- Data (`tools/out/wk/WK-CD12/data/`):
  - Rocketball: `lh1_*.json`, `box1_*.json` (kick, cam, sfx, clock)
  - Brawl: `sc1.json`, `sc1_cam.json`, `sc1_sfx.json`
  - Trials: `trials_cam.json`, `trials_sfx.json`
  - Watch logs: `*_watch.log`
- Recordings: `tools/out/rec/CD12_crosswind/`, `tools/out/rec/CD12_gold_gravity_gauntlet/` (sheet.png, data.json).

**Not judged (honestly):**
- **Audio by ear, the 12th pass running.** Every audio statement below comes from event logs and file measurements. Nobody in the
  studio has heard the new hurt slaps, the WK-246 reserve or the goal boom in a real mix.
- **FS1 by my pilot.** A leftover HumanSim instance flew FS1 for us in the first seconds, before I removed it (not a game issue).
- **FS3-7.** Teleport fixture. They were cleared by script at CD10.
- **Dropshot.** Not replayed; the CD11 SHIP stands.
- **Showdown golden drops on the seven WK-226c/d arenas in natural play.** Only one showdown drop happened in 12 Brawl rounds (on
  Girder Gap). The `gravity_gauntlet` elimination recording never reached a showdown (6.5 s stage). See CD12-01 for what was
  measured instead.
- **Real hands.**

---

## Verdict: **Rocketball LONG HAUL SHIP · Rocketball THE BOX FIX (carried) · Brawl SHIP · Trials SHIP (thin) · Front end SHIP · WK-248 kickoff HUD SHIP · WK-251 camera SHIP**

There is no P0 or P1. **CD11-01 is fixed.** On both courts:
- the ball's centre never entered the top HUD strip (0 of 28,443 combat ticks);
- MATCH POINT / GOLDEN GOAL now sit as wings beside the score chip;
- the countdown and KICK OFF! sit low in the Call Spot, clear of the toss and the goats.

**LONG HAUL, played for the first time in three passes, is the best sports court in the game.**
- 11 points, median rally **13.7 s**, **0 of 11** inside 4 s.
- 86 % of match time is live ball.
- The longest rally ran 35.8 s with 54 touches.
- Humans boost 68-73 % of the time and sit under 10 fuel for 21-28 % of it. That is "Mind your fuel" made real, not stranding.

**THE BOX** is unchanged from CD11, still a kickoff coin flip: 5 of 10 points inside 4 s. The fix, WK-249, is built but off.

The one new problem is small and was introduced this week: **three of the WK-226d spawners sit above the camera's frame**, so the
regular power-ups that spawn there are never on screen (CD12-01).

| Area | Verdict | One line |
|---|---|---|
| **Front end** | **SHIP** | Title → modes → lobby → court/arena → end card all by pad. Seat memory works (PUFF / CHIVO picked in Brawl came back in Trials after a sports detour). LONG HAUL wears LAST PLAYED. The CIRCUIT CLEAR card reads (`CD12_26_circuit_clear.png`) |
| **WK-248 kickoff HUD** | **SHIP** | Countdown and KICK OFF! sit low and centre. GOLDEN GOAL · NEXT GOAL WINS (LONG HAUL 5-5) and MATCH POINT · NEXT BLUE GOAL WINS (BOX) are wings in the top strip. The ball is never under a banner (`CD12_lh1_k10_cd1.png`, `CD12_lh1_k10_go2.png`, `CD12_box1_k09_sheet.png`). CD11-01 closed |
| **WK-251 LONG HAUL camera** | **SHIP** | The camera is fixed at zoom 0.600 for the whole match; the centre moved only during goal shake. Ball top edge never above y 139 (strip ends at 136), goats never above 167, 0 off-screen ticks for the ball or a live goat |
| **Rocketball LONG HAUL** | **SHIP** | BLUE 6-5, 11 points, median 13.7 s, 0 ≤ 4 s, live 86 %, longest rally 35.8 s / 54 touches. First touch 0.84-1.71 s, but the 1,400 px run to goal means a won kickoff is the start of a play, not the point |
| **Rocketball THE BOX** | **FIX (carried CD11-02)** | BLUE 6-4, 10 points, median 4.5 s, **5/10 ≤ 4 s, 3 ≤ 2 s**, live 62 %, 2.6 s of reset per point. Same symmetric race as CD11 → WK-249 |
| **Goal explosion (WK-247)** | **SHIP** | Still reads as "the ball blew up". The LONG HAUL left-net own goal bursts on the mouth (`CD12_lh1_goal1_sheet.png`). BOX sheet clean |
| **Brawl** | **SHIP** | SCRAPWORKS to 10: GRIT 10, P1 9, P2 9, BUTCH 4 (a real finish). Super = last hit **62 %**. Median stage 12.3 s. Human waits median 5.5 s / max 16.4 s. Owner camera invariant: **0** ticks with an in-bounds live goat off-screen across 12 arenas |
| **WK-226c/d spawners** | **FIX (CD12-01)** | Goldens are protected (the in-view filter picked an on-screen point). But moving_yard / crosswind_pillars / foundry_smelter regular power-ups spawn 610-650 px above the camera frame: Moving Yard's spot was on screen **0/1,186** live ticks |
| **Trials** | **SHIP (thin)** | FS2 home in 13 s on a literal reading of the hint. FS8 home for both (P2 in ~10 s; P1 after 8 deaths, ~2 min, every death back to pad 1). FS9 P1 home with 0 deaths on the third pilot run; P2 fixture. Camera: 0.33-0.46 zoom on FS8, 0.285-0.45 on FS9, 6 / 61 off-screen live ticks |
| **Audio (logs only)** | **unverified** | 0 dropped / 0 priority cut / 0 priority dropped in ~6,000 plays. Hurt slaps are the new files in both sets. Two watches: hurt slaps always land on top of the slam (CD12-04), and the refuel ding is the most-played sports sound (CD12-03) |

---

## LONG HAUL, judged as felt (the carried court)

What a player sees (`CD12_lh1_k00_go0.png`, `CD12_lh1_k01_cd0.png`, `CD12_lh1_k01_go0.png`, `CD12_lh1_rally_sheet.png`):
1. A wide green pitch fills the screen. Goats are ~60 px tall at 1080p, nets at both ends, the score chip sits on the ceiling rail.
   The stage-1 hint strip and controls legend sit just under it and dim once play starts.
2. "3", then KICK OFF!, low in the lower third. The ball sits in the open middle, and the four goats start from their own thirds.
3. GO: both humans launch, and somebody gets a nose on the ball at about 0.9 s (all 11 kickoffs had a first touch between 0.84 and
   1.71 s). Then **the ball still has 1,400 px to travel** past two bumper pairs and a keeper to reach a net. The kickoff starts a
   play instead of ending one.
4. Rallies run end to end, with wall caroms off the end posts and ceiling. Goats chase on boost, run dry, drop to the trampoline
   floor, refill, and relaunch.

**Numbers** (`lh1_kick.json`, `lh1_cam.json`, `lh1_clock.json`):

| | LONG HAUL (CD12) | THE BOX (CD12) | THE BOX (CD11 pooled) |
|---|---|---|---|
| Points | 11 (BLUE 6-5) | 10 (BLUE 6-4) | 22 |
| Median ball clock at goal | **13.7 s** | 4.5 s | 1.8 / 3.8 s |
| ≤ 4 s / ≤ 2 s of GO | **0 / 0** | 5 / 3 | 14 / 7 |
| Live ball share of match time | **86 %** (189 / 219 s) | 62 % (43 / 69 s) | 64 % (m2) |
| Longest rally | 35.8 s, 54 touches | 8.7 s | n/a |
| Human boost share of combat | 73 % / 68 % | n/a | n/a |
| Human fuel < 10 / < 1 | 21-28 % / 4-7 % | 1-8 % / 1-3 % | n/a |
| Longest empty-tank streak, human / CPU | 2.1 s / 3.65 s | n/a | n/a |

**How it felt:**
- **This is the Rocketball we said we were making.** On THE BOX the court is one burst long, so the kickoff race decides the point.
  On LONG HAUL distance makes flight the skill. You win the kickoff, then have to carry or pass the ball 1,400 px against a
  defender who has time to turn around. Points took a median of 24 touches (TouchProbe). Scorers: P1 3, P2 3, BILLY 2, ZIGGY 1, plus two own goals.
- **"Mind your fuel" is real and fair.** This answers CD10's T2 question:
  - Humans sit under 10 fuel for a quarter of the match and run fully dry 4-7 % of the time.
  - The longest human dry spell was 2.1 s. The trampoline floor refills you before you're a spectator.
  - A CPU did hang dry for 3.65 s once.
  - This is the fuel economy pillar working, not a stall.
- **Fantasy check:**
  - **Flying:** constantly.
  - **Distance requires boost:** yes, the whole court.
  - **Super as the decisive move:** partly. 19 power touches across 11 points, and the winning goal came off an assist.
  - **Constant motion:** yes.
  - **One more round:** yes. A 3.6-minute match that ended 6-5 on a golden goal is a story.
- **The one thing a couch would notice:** the CPUs are passengers. Humans made 114-118 touches each and the CPUs 34-36 (CPU L2).
  With two humans that's fine. A 1-human + 3-CPU couch would carry the whole match. This is a watch, not a finding (CPU skill is
  the lobby's mix).

## THE BOX (carried CD11-02, re-measured on the no-gate HEAD)

- Nothing about the kickoff changed:
  - first touch 0.68-1.32 s on all 10 kickoffs;
  - 3 points in under 2 s (1.57 / 1.83 / 1.88 s);
  - 2.6 s of goal / intro / countdown per point.
- CD11-01 is fixed here too. At 5-3 match point the plate is a wing right of the chip, and the ball's toss stays clear under it
  (`CD12_box1_k09_sheet.png`). The stage-1 legend docks at the bottom and dims at the first goal (`CD12_box1_goal_sheet.png`, f00-f02).
- **LONG HAUL settles the CD11-02 argument.** The same instant-goal rule gives 0/11 kickoff goals on a long court and 5/10 on a
  short one. The kickoff is a BOX problem, so WK-249's kick variety / angle work should be judged on THE BOX first. No gates.

---

## Findings

### CD12-01 [P2][S level data] Three WK-226d spawners sit 610-650 px above the camera frame, so their regular power-ups spawn off-screen

- **Evidence:**
  - Level data against the owner camera rule (camera bounds = platform AABB + 200; a player above that top is not followed).
    How far each moved spawner sits above the camera's top edge, and how high it is over the platform below it:

    | Arena | Moved spawner | Above the camera top | Over its platform |
    |---|---|---|---|
    | moving_yard | (5350,230) | **650 px** | 850 px |
    | crosswind_pillars | (1430,-250) | **610 px** | 810 px |
    | foundry_smelter | (3610,230) | **650 px** | 850 px |
    | gravity_gauntlet | (3700,-250) | 150 px | (none given) |
    | wrecking_towers | (800,-520) | 60 px | (none given) |

  - Live, Moving Yard (my SCRAPWORKS stage 4): that spawner was on screen in **0 of 1,186** combat ticks (`sc1_cam.json`).
    Wrecking Towers' was on screen 87 % of the time, and Scrap Crusher Drum's 31 %.
  - Recording `CD12_crosswind` (24 s, 3 rounds): the crosswind spawner at (1430,-250) was on screen **0 of 1,121** frames. The
    view's top edge never rose above world y -167.
  - Code: `PowerupSpawnDirector` picks a **random** spawner each beat (not back-to-back), so this spot gets about 1 beat in 3.
    Uncollected bubbles **never despawn**, and `pu_max_on_field` is 2. A bubble parked off-screen keeps one of the two field slots
    for the rest of the round. Rounds run a 12.3 s median, with the first beat at 2.5 s and then every 7 s, which is about 2 beats
    a round. One unseen bubble can be **half the round's power-up supply**.
  - Golden drops are fine: the crosswind showdown drop went to an on-screen point (`in_view` true, `CD12_crosswind/sheet.png`
    f816, GOLDEN TANK visible on the left platform).
- **Read:** the spec already expected the golden in-view filter to skip these spots. Nobody checked that ordinary power-ups spawn
  there too, with no filter. Flying 850 px up for a prize is very on-fantasy, **if you can see it**. Today a goat that goes for it
  vanishes into an edge bubble chasing something nobody else knows exists.
- **Direction (level-designer, data only):** bring the three spots down to at most "topmost platform - 150" (inside the frame), or
  move them sideways off the swing. Gate: the rendered "spawner on screen while two goats fight" share for every powerup_spawner
  of the 20 WK-226c/d arenas, no spot under ~50 %. The engine alternative (let live bubbles join the camera focus points) is bigger
  and conflicts with the owner's rule 3. Don't.
- **Maps to:** WK-226d follow-up (suggest **WK-226e**).

### CD12-02 [P2][M design] (carried CD11-02) THE BOX kickoff is still a symmetric race: 5/10 points ≤ 4 s

- **Evidence:** `box1_kick.json` and the table above. LONG HAUL, same rule and pilots: 0/11.
- **Direction:** unchanged. Finish the WK-249 CPU kick-taker fix pass, then A/B, judged on THE BOX. Keep the owner's no-gate ruling.
  Once WK-249 lands, re-read CD11-03 (match length) on THE BOX, where 38 % of the match is still reset.
- **Maps to:** WK-249 / WK-250 (no new id).

### CD12-03 [P3][S audio] In sports the refuel ding is now the most-played sound: ~5 per second on THE BOX

- **Evidence:**
  - `box1_sfx.json`: **228 `refuel_ding` in 43 s of live ball** (5.3/s, peak 11 in one second). Next were `bounce` 259 and
    `ball_hit` 128.
  - `lh1_sfx.json`: 760 in 189 s (4.0/s, peak 10/s).
  - Fuel medians on THE BOX were 84-90, so most dings are small top-ups of an almost-full tank.
  - Levels: −16.5 dB human / −22.5 dB CPU, a 0.15 s per-goat gap, a 2-voice cap. That is quiet, but it is constant.
- **Read (unheard):** WK-183 built the ding to teach "the arc refuelled you". At 5 per second for a whole match it stops being
  information and becomes a high-pitched tick bed under the crowd, which is the kind of thing a couch mutes the game over. I can't
  hear it, so this is a measurement, not a verdict.
- **Direction (audio / ui-ux, owner ears):** ding only on a meaningful refill (gain ≥ ~10, or tank below ~60 % before the tick), or
  raise the per-goat gap to ~0.6 s. The pitch ramp already carries "how much". Put it on the owner listen list.
- **Maps to:** WK-183 follow-up (suggest **WK-183b**).

### CD12-04 [P3][—] Hurt slaps: the moan is gone by construction, but every slap lands inside the slam

- **Evidence:**
  - At runtime `SFX["damage_1/2"]` are `hurt_thwap_1a/1b` / `2a/2b`, and the NEW set maps the same files (Tuning.gd:2149-2150).
  - File measurements, hurt slaps: 60-80 ms active, spectral centroid 2.8-3.7 kHz, autocorrelation pitch strength 0.18-0.33. For
    comparison the spring bounce reads 0.63. So they are unvoiced: no "old man".
  - In play, **68 of 68** damage plays (55 Brawl, 13 Rocketball) fired within 60 ms of `smash_heavy` (`slam_tight.ogg`, 0.30 s,
    2.4 kHz centroid).
- **Read (unheard):** the owner's complaint is answered. But the slap is a 70 ms tick inside a 300 ms slam in the same band, so it
  will mostly fuse with the slam. That's probably fine ("hit" reads as one meaty sound). If the owner says hits sound weaker, or
  that he can't tell who got hurt, this is why. No action until he has listened.
- **Maps to:** owner listen list (no new id).

### CD12-05 [P3][M level] FS8 PENDULUM PASS sends you back to pad 1 on every hit; waiting on a pad, as the hint says, is itself unsafe

- **Evidence:**
  - `pend12.py` follows the hint ("WAIT FOR THE BALL TO SWING AWAY — THEN CHASE IT ACROSS") and only reads ball positions:
    - P2 got home on its first run, in ~10 s. Its later deaths in the log came after it was home, while the pilot kept flying
      it, so they are excluded.
    - P1 needed **8 deaths and ~2 min**, then cleared in a clean 13 s run.
    - Every death respawned at the start pad (x 320).
  - **2 of P1's 8 deaths came while it sat on a pad waiting, as the hint says.** One was on pad 3, one on the goal pad, both
    swept by a ball. Pad 2 also sits under the point where the twin balls meet at the top of their swing
    (`CD12_22_fs8_intro.png`).
  - `CD12_fs8_sheet.png` shows the arcs read well. The problem is the cost of a hit, not readability.
  - FS9 THE CLIMB:
    - With the last hop flown "up past the top pad, then over", P1 got home with 0 deaths.
    - The first version, flying the direct line to the last pad, never made that hop in 3 min: both goats reached pad 6 and
      stalled. CD10's pilot reported head-bumping pad undersides on the same course.
    - Refuelling on the 120 px trampoline pads, as "refuel on each one" asks, cost falls: P2 fell 3 times (fs9c), and P1 fell 9
      times in the earlier run (fs9b), mostly off pad 1.
- **Read:** a harness caveat applies (my pilots aren't hands). But three different pilots across CD9, CD10 and CD12 have now found
  FS8-9 the hardest thing in an "EASY · Learn the wings" circuit. In co-op, a full restart per hit also turns the finished partner
  into a spectator for minutes.
- **Direction (level-designer):** in FS8, respawn on the last pad landed (a checkpoint per pad), and move pad 2 or the twin pivots so
  that pad is a true wait spot. FS9: no change beyond the WK-210 framing. Re-check the last hop (pad 6 → the 300 px top pad) with real hands.
- **Maps to:** WK-234 (PENDULUM PASS window note), as a follow-up.

### CD12-06 [P3][—] Golden drops: both drops I saw were lopsided `synth_gap` fallbacks (carry of CD11-05)

- **Evidence:**
  - Girder Gap, live: distances 912 / 458 px to the two goats, never collected, sudden death.
  - Crosswind Pillars, recorded: 258 / 887 px, collected 0.02 s after going live by the goat already beside it.
- **Read:** two samples, the same shape CD11 saw on Pinball Pit. This rides WK-226b's ruling (the filter wasn't shipped); no new id.

### Nits (no id)

- Mode select wraps: LEFT from TRIALS lands on DROPSHOT (I meant TRIALS and got ROCKETBALL after three presses from BRAWL). That's
  normal carousel behaviour and only a scripted press would notice.
- The CIRCUIT CLEAR card shows the FS9 goal ring faintly through the dim behind the goats (`CD12_26_circuit_clear.png`). Harmless.
- Brawl's BOUNCE! word now lands in clear sky above the platforms (`CD12_sc1_sheet.png` c006 / c009 / c014). CD11's spawn-overlap
  nit is gone.

---

## Camera (the repeated owner pain), judged in motion

| | What I measured | Read |
|---|---|---|
| **Brawl, owner rule 2** (an in-bounds goat is always on screen) | **0** violating ticks in 19,103 combat ticks over 12 SCRAPWORKS arenas (`sc1_cam.json`, `camb2.py` reconstructs world positions from the camera) | Holds |
| **Brawl, off-screen time** | All 2,027 off-screen goat-ticks were beyond the camera bounds: KO arcs, and HumanSim flying above the top bound (runs up to 2.1 s, Hammer and Swing / Girder Gap). Edge magnifier bubbles cover them | By the rule |
| **Brawl, smoothness** | Camera step p50 2.1 / p95 15.9 / p99 23 screen px per 120 Hz tick; max 64 px (KO shake). Zoom step p99 0.6 % per tick. Zoom 0.39-0.75 | No snaps outside KO shake |
| **LONG HAUL** (WK-251) | Fixed 0.600 zoom; centre still (p50 step 0) except goal shake; ball top ≥ y 139, goats ≥ 167, strip ends at 136 | Fixed |
| **THE BOX** | Fixed 0.900 zoom; ball ≥ 193, goats ≥ 176 | Fine |
| **Trials FS8 / FS9** | Zoom 0.33-0.46 / 0.285-0.45; 6 / 61 off-screen live ticks (pit deaths, the far-apart co-op spread) | Fine; goats get small (~23 px) when co-op partners are 3,000 px apart on FS9 |

This is motion data plus stills, not owner eyes. Per the standing rule, the camera is "measured clean", not "fixed".

## Audio (logs only, ears unverified for the 12th pass)

- Session totals across ~6,000 SFX plays:
  - `sfx_dropped` 0, `prio_dropped` 0, `prio_cut_prio` 0, reserve never needed;
  - steals: 8 (5 a higher tier over a lower one, 3 within the same tier);
  - per-key caps hit 41 times, filler caps 13 times;
  - KO ducks: 39 in Brawl (39 deaths).
- WK-247 goal audio: `wk247_pop` + `wk247_boom` fired exactly once per goal (11 / 11 LONG HAUL, 10 / 10 BOX).
- Music stayed on the CLASSIC set throughout, ending on `scoreboard.mp3`.
- What plays most, per second of live play:

  | Mode | Most-played sounds |
  |---|---|
  | Brawl | bounce 2.0/s, super_fire 0.86/s, jet_sputter 0.58/s (per second of combat, 159 s) |
  | LONG HAUL | bounce 4.1/s, refuel_ding 4.0/s, ball_hit 1.4/s |
  | THE BOX | bounce 6.0/s, refuel_ding 5.3/s, ball_hit 3.0/s |

- In sports the bed is bounce + ding. See CD12-03.

---

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** Brawl humans 100 % airborne and boosting 25-31 %; LONG HAUL boosting 68-73 % |
| Do distances require boost or super? | **Yes** in Brawl, Trials and LONG HAUL (1,400 px kickoff-to-net). **No** on THE BOX's kickoff, which is one burst (CD12-02) |
| Is the super the decisive kill? | **Yes in Brawl: 62 % of credited KOs** (up from CD11's 51 %). In sports it is a strong touch, not yet a read |
| Constant motion, no camping? | **Yes** everywhere. Human waits in Brawl are median 5.5 s, max 16.4 s (1 over 15 s) |
| Looks and feels like the references in motion? | **Yes.** LONG HAUL plays like a Rocket League rally |
| Would a first-time group want "one more round"? | **Brawl** (10-9-9-4) and **LONG HAUL** (6-5 on a golden goal): yes. THE BOX: same as CD11, fun kickoffs and then it's over |

## Better / worse than CD11

- **Better:**
  - CD11-01 (P1) is fixed and verified in motion on both courts and at match point / golden goal.
  - The LONG HAUL ceiling is clear of the HUD strip.
  - LONG HAUL, finally played, is the strongest sports court we have.
  - Brawl's super share rose (51 → 62 %), with zero opening self-KOs under 3 s (CD11 MEADOW had 3).
  - The owner's hurt-sound ask is in both SFX sets.
  - FS8 / FS9 are now partly cleared by real-play pilots (they were fixture-only at CD10).
- **Worse / new:**
  - CD12-01 is a fresh side effect of this week's WK-226d move.
  - CD12-03 isn't a regression. It's the first time I counted dings per second.
- **Unchanged:** THE BOX kickoff (WK-249 still off), lopsided golden fallbacks, audio unheard.

## The one thing I'd fix next

**CD12-01. Pull the three high spawners on moving_yard, crosswind_pillars and foundry_smelter back inside the camera frame.** It's
a data-only change that fixes something this week broke, and it costs players power-ups they can't see. WK-249 stays the big
Rocketball job, and it's already in flight.

## Producer re-rank suggestion (#17)

1. **CD12-01** (P2, S): new WK-226e. Level data plus a rendered "on screen" gate.
2. **WK-249** fix pass → A/B on THE BOX (CD12-02), then WK-250 against the new pace.
3. **CD12-03** (P3, S) and **CD12-04** onto the owner listen list, together with the hurt slaps.
4. **CD12-05** (P3, M): FS8 per-pad checkpoint; WK-234 follow-up.
5. Carry to **WK-CD13**: audio by ear (if the owner listens), a 1-human + 3-CPU LONG HAUL (do CPUs carry their share?), FS1 and FS9
   by pilot without fixtures, and WK-244c / WK-249 felt passes once their switches are on.

**Closing note:** CD11 asked for the kickoff to stop hiding the decisive second. It no longer does, and the HUD now looks like it
belongs to a sports game. Playing LONG HAUL showed that instant goals were never the problem. Short courts are. On a long pitch the
same rule produces 14-second rallies, dry tanks and comebacks, which is the game the vision describes. Bring THE BOX up to that
with WK-249, and keep every prize the level hands out where the players can see it.
