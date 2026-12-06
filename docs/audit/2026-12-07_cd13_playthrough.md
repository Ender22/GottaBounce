# WK-CD13: Creative Director cold playthrough #13 (2026-12-07)

**Build:** `weekend/polish` at **c863572** (HEAD). I exported it with `git archive` into my scratch folder and copied in the repo's
`.godot` import cache, the same way CD12 did. The working tree was clean apart from untracked files. Parse gate on the export: 0
`Parse Error` / `hides a native` / `Failed to load script` / `not declared`. I ran **one** rendered process on **port 9102** (real
GPU, AMD RX 6700S, 1920x1080 window, 120 fps at idle) while the headless WK-263 batch ran next to it. I didn't touch BeatSamurai
(9113) or any other port. Game log: 0 `ERROR` / `SCRIPT ERROR` lines.

Switches at boot, read back over eval: `wk244c_on` **true**, `wk244d_team_mark` **true** (both default ON since 5bada6f),
`wk248_on` true, `wk251_court_camera_frame` true, `sports_kickoff_rule` 0, `wk249_kick_rule` 0 (WK-249 deferred),
`wk263_inview_on` false, `wk230b_settled_strike` false, SFX set "old" (CLASSIC), music set "old".

**Rig (CD12's rig):**
- Matches were played by **HumanSim5g, unchanged** (md5 8410119505ebdf83fb75c376cbddb5ca), seeded 1307-1312.
- Probes are CD12's (`KickProbe`, `TouchProbe`, `EmptyProbe`, `StateClock`, `GoalCam`, `CamSports`, `SfxLog2`), injected at
  runtime and not repo code. One new probe, `SpawnProbe`, records each power-up spawner's on-screen share per Brawl stage, plus each
  regular bubble's on-screen share of its life. Copies are in `tools/out/cd13/data/`.
- Trials were flown by CD12's naive pilots (`trial.py`, `pend13.py`, `climb13.py`). Only FS3-7 used the teleport fixture.
- Menus, lobbies and end cards were driven with scripted pad presses (pad 0 = P1, pad 1 = P2).
- **Back-ups:**
  - `settings.cfg` (md5 12d863c4) was backed up before the first menu press. My matches bumped the progression counters (matches
    19 → 20, sports 78 → 83, `scrapworks` cleared), so I restored the backup afterwards. `cmp` says it is byte-identical.
  - `save.json` never changed (md5 9bfa417b).
- **Timing caveat:** gbplay screenshots stall the game for a moment. Sports durations below are **ball clock / physics ticks**.
  Trials times are **wall clock** (they include stalls), so read them as upper bounds.

**Route:**
1. Title → PLAY → ROCKETBALL. **P1 alone**, format 2V2 (1 player + 3 CPUs) → **LONG HAUL**, full match.
   - P1 picked **BUTCH (the blue goat) on RED**, deliberately the worst case for team read.
2. CHANGE SETUP: P2 joins. P2 picked **POGO (the pink goat) on BLUE**, the mirror worst case. CPUs are IMP (RED) and MOPE (BLUE).
   - **THE BOX**, full match.
   - CHANGE COURT → **THE BOWL** (sunset), full match.
3. **MINEFIELD** (night), full match. It is **locked in this save** (WIN MAYHEM MILE), so I launched it by eval from the court
   screen. A naive player in this save cannot reach it.
4. QUIT TO MENU → DROPSHOT. BUTCH/RED and POGO/BLUE came back without my touching anything → **SUNSET BEACH**, full match.
5. QUIT TO MENU → BRAWL. BUTCH / POGO came back with stock packs → **THE SCRAPWORKS** to 10 (11 arenas, Moving Yard included).
6. QUIT TO MENU → TRIALS. BUTCH / POGO came back → **FLIGHT SCHOOL**.
   - FS1, FS2, FS8 and FS9 were flown by pilot, with **no fixture on any of them**. FS3-7 used the teleport fixture.
   - Ended on CIRCUIT CLEAR.

**Evidence:**
- Stills: `tools/out/cd13/CD13_*.png` / `.jpg`.
- Sheets:
  - `CD13_lh1_k04_sheet.png`, `CD13_lh1_rally_sheet.png`
  - `CD13_box1_k05_sheet.png`, `CD13_box1_rally_sheet.png`
  - `CD13_mf_goal1_sheet.png`, `CD13_mf_rally_sheet.png`
  - `CD13_ds_goal_sheet.png`
  - `CD13_sc_sheet1.png`
- 1:1 team-read crops:
  - `CD13_lh1_m01_crop.png`, `CD13_lh1_m01_crop2.png`
  - `CD13_box1_c001_1_crop.png`
  - `CD13_mf_c014_0_crop.png`
- Data (`tools/out/cd13/data/`):
  - Rocketball: `lh1_*`, `box1_*`, `bowl_*`, `mf_*`
  - Dropshot: `ds_*`
  - Brawl: `sc.json`, `sc_cam.json`, `sc_spawn.json`
  - Trials: `trials_cam.json`
  - Audio: `sports_sfx.json`, `all_sfx.json`
  - Watch logs: `*_watch.log`
- Everything cited below was looked at.

**Not judged (honestly):**
- **Audio by ear, the 13th pass running.** Every audio line comes from `AudioManager` event logs and counters. Per the brief I
  didn't grade timbre (the new KO boom, the thwaps).
- **The dmg2 cobalt pack.** It was never isolated in a frame I could point to. Damage plays in sports were rare (38), so it is
  still owed.
- **MINEFIELD by the real unlock path.** I launched it by eval.
- **Brawl mine arenas** (Mayhem Mile is locked). CD13-01 applies to them by construction, but I didn't play one.
- **THE KICK** (deferred, not on HEAD). Real hands.

---

## Verdict: **SHIP the team kit (WK-244c kit 3 + WK-244d mark) · Rocketball LONG HAUL / BOWL / MINEFIELD SHIP · THE BOX FIX (carried) · Dropshot SHIP · Brawl SHIP · Trials SHIP · Audio FIX (CD13-01, mines)**

There is no P0 or P1.

**The headline change since CD12, all 10 goats in sports with the team kit on by default, works at play zoom.**
- I set up the worst possible picks: a blue goat on RED and a pink goat on BLUE. On all five courts (day, sunset ×2, night, the
  orange box) the team still reads, carried by the rim, the candy/cobalt pack and the ♦/♣ tag.
- Picks carried across all four modes without a single correction.

**CD12's carry-forwards are mostly closed:**
- CD12-01: Moving Yard's spawners are on screen 76-100 % of the time (was 0 %).
- CD12-05: the FS8 checkpoints work. Both goats got home in ~20 s with 1 death each, and both respawned on pad 2, not pad 1.
- CD12-03: the refuel ding is roughly halved (THE BOX 5.3 → 2.8 per second).
- FS1, FS2, FS8 and FS9 were all cleared by pilots with no fixture.

**The one new problem worth a fix is old code that I happened to measure for the first time (CD13-01).**
- **The mine's accelerating warning beep re-fires almost every frame.** On MINEFIELD that was 13,090 beeps for 159 blasts: about
  8× the design, median 55 per second, peak 332 per second.
- The "speeding up" cue that tells you a mine is about to blow becomes a constant re-triggered buzz.
- It is unheard, but it follows from the code.

| Area | Verdict | One line |
|---|---|---|
| **Team kit 3 + ♦/♣ mark (default ON)** | **SHIP** | Worst-case picks (BUTCH blue on RED, POGO pink on BLUE) read at play zoom on LONG HAUL day, THE BOX, THE BOWL sunset, MINEFIELD night, SUNSET BEACH. Rim + pack + tag mark carry the team on every court (crops above). Weakest spot: the red rim against the pink-orange sunset skies (BOWL / BEACH). It still reads, just with the least contrast. One mixed signal in the tag (CD13-04) |
| **Picks carried between modes** | **SHIP** | BUTCH/RED + POGO/BLUE: Rocketball → Dropshot (team kept) → Brawl (packs back to stock, frames back to goat colour) → Trials → CIRCUIT CLEAR card (`CD13_16_ds_ready.png`, `CD13_18_brawl_lobby.png`, `CD13_20_trials_lobby.png`, `CD13_27_circuit_clear.png`) |
| **Front end** | **SHIP** | All by pad. The 1-player 2V2 is found through RULES → FORMAT. The court card says "2V2 · 1 PLAYER + 3 CPUs". LONG HAUL / THE BOX wear LAST PLAYED. End cards explain own goals ("OPPONENT ERRORS") |
| **Rocketball LONG HAUL (1 human + 3 CPUs)** | **SHIP** (watch CD13-05) | BLUE (2 CPUs) beat RED (P1 + CPU) 6-2. 8 points, median ball clock 9.4 s, **0/8 ≤ 4 s**. First two points were 33.0 s and 31.7 s rallies. Human boosting 82 % of combat. The CPUs, not the human, finished |
| **Rocketball THE BOX** | **FIX (carried CD12-02)** | BLUE 6-4. 10 points, median 4.2 s, **5/10 ≤ 4 s, 2 ≤ 2 s**, the same as CD12 (5/10). WK-249 is deferred. Kickoff sameness is felt here (see below) |
| **Rocketball THE BOWL** (first CD pass) | **SHIP (thin)** | RED 6-4. 10 points, median 5.3 s, 4/10 ≤ 4 s. It sits between THE BOX and LONG HAUL. The sunset is the prettiest court; the kit reads on it |
| **Rocketball MINEFIELD** (first CD pass, dev-launched) | **SHIP play / FIX audio** | BLUE 6-4. 10 points, median **14.9 s**, 1/10 ≤ 4 s. Long, chaotic rallies; 159 mine blasts, 26 goat KOs by mines. Night team read fine (MOPE, the darkest goat, is carried by the blue rim). Mine beep: CD13-01 |
| **Dropshot SUNSET BEACH** | **SHIP** | BLUE 6-5, 11 points, a real finish. Goats cross the net freely, and a RED goat on BLUE's half still reads RED (`CD13_ds_c003_0.png`) |
| **Goal / point burst (CD11-04 watch)** | **No finding** | `wk247_pop` + `wk247_boom` fired exactly once per point, 49 / 49 across five matches. The burst is over and the next kickoff set up ~1.35 s after the goal (`CD13_mf_goal1_sheet.png`, `CD13_ds_goal_sheet.png`). Bursts land every ~19 s of live play on LONG HAUL / MINEFIELD and every ~6 s on THE BOX. I'd only expect it to get tiring on THE BOX, and that's a court-length problem (CD12-02), not a burst problem |
| **Camera (sports)** | **SHIP** | Fixed zoom: LONG HAUL 0.600, BOX 0.900, BOWL / MINEFIELD / BEACH 0.675. Ball never off-screen and never in the HUD strip (min y 170-188 px). Live goat off-screen: 0 ticks on the four soccer courts, 7 ticks on BEACH |
| **Brawl** | **SHIP** | SCRAPWORKS to 10: P2 10, BILLY 8, P1 6, ZIGGY 6. Super was the last hit on **57 %** of credited KOs (CD12 62 %). Median stage 11.0 s. Human waits: median 4.9 s, max 12.4 s, 0 over 15 s. Opening self-KOs under 3 s: 0 |
| **Brawl camera (owner rule 2)** | **SHIP** | **0** ticks with an in-bounds live goat off-screen over 11 arenas. All off-screen goat ticks were beyond the camera bounds (KO arcs, HumanSim above the top bound on Hammer and Swing / Single Swing) |
| **Power-up spawners** | **CD12-01 FIXED; the class remains (CD13-02)** | Moving Yard 76 / 100 / 100 % on screen. But Hammer and Swing, Single Swing, Wrecking Yard and Crusher Row each have a spawner on screen 0-11 % of the time, and **2 of 15** regular bubbles were born off-screen and never seen |
| **Trials** | **SHIP** | FS1 (2.1 s), FS2 (4.0 s, once the pilot followed the hint), FS8 (both home in 20.5 s, 1 death each, respawned on pad 2), FS9 (both home in 127 s, deaths 3 / 5). All flown by pilot, none by fixture |
| **Audio (logs only)** | **FIX (CD13-01)** | `ko_boom` fires once per KO with no other KO layer (`death_whoosh` is hazard ambience only now). The thwaps are inside the slam 77 / 85 times (CD12-04 unchanged). 1 drop / 0 priority drops in 22,575 plays. **sfx_capped 13,792, almost all mine beeps** |

---

## Team read, judged at play zoom (brief item 2)

What a player sees:
- **LONG HAUL day** (`CD13_lh1_m01.png` + crops):
  - RED BUTCH has a candy-pink rim, a red-and-white striped pack and a ♦ tag.
  - BLUE ZIGGY (lime) has a navy rim and a cobalt pack.
  - At 60 px goats, the rim is the first thing you read and the goat's own colour second.
  - A naive player who picked "the blue one" and was put on RED learns it from the ring at once.
- **THE BOX** (`CD13_box1_c001_1_crop.png`):
  - Four goats piled together: IMP (red/candy), MOPE (navy/cobalt), POGO (pink goat, cobalt pack, blue rim).
  - Each is unambiguous.
  - POGO-on-BLUE is the hardest case in the cast, and the cobalt pack does most of the work.
- **THE BOWL sunset** (`CD13_bowl_c001_1.png`):
  - The red rim is the lowest-contrast pairing I saw (pink rim on a pink-orange sky).
  - It still reads, because the ring is closed and the pack stripes are high-contrast.
  - The blue rim pops against the warm sky.
- **MINEFIELD night** (`CD13_mf_c014_0_crop.png`, `CD13_mf_rally_sheet.png`):
  - MOPE (dark purple) on the dark scrap night would be lost without the kit. The blue rim and cobalt pack carry it.
  - IMP on RED reads.
  - The CD11 G-03 worry (MOPE vs IMP at night) didn't bite in colour. Greyscale wasn't re-checked here; WK-244d's blind set covers it.
- **SUNSET BEACH** (`CD13_ds_c003_0.png`): BUTCH (RED) is on BLUE's half among P2 and CHIVO, and still reads as the red one.

**Verdict: SHIP.** The kit does what WK-244c promised, in motion, with the worst picks a couch could make. CD13-04 is the one place
it contradicts itself.

## CPU sports play, fresh eyes (brief item 3; CD12 carry: 1 human + 3 CPUs)

| Match | Human touches (each) | CPU touches (each) | Who scored |
|---|---|---|---|
| LONG HAUL, 1H + 3 CPU | P1 65 | IMP (P1's partner) 20, ZIGGY 16, MOPE 24 | ZIGGY 4, MOPE 2, P1 2. **IMP 0** |
| THE BOX, 2H + 2 CPU | 63 / 60 | 36 / 36 | CPUs 4 of 10 (MOPE 2, IMP 2) |
| THE BOWL | 48 / 32 | 17 / 21 | CPUs 4 of 10 |
| MINEFIELD | 90 / 92 | 37 / 28 | CPUs 3 of 10 |
| SUNSET BEACH | 118 / 123 | 44 / 55 | CPUs 2 of 11 |

- CPUs touch the ball a third as often as HumanSim but **finish efficiently**. On LONG HAUL the two blue CPUs scored 6 goals from
  40 touches.
- The solo human made 3× the touches and lost 2-6, with a partner who scored nothing.
- This follows the level-mirroring rule (`SportsMode.wk244c_team_fill`: the k-th CPU on each team draws the same level). The solo
  human takes the L2 slot, so the opponents field L2 + L3 against the human + L2.
- One sample, and HumanSim is a busy non-finisher. That makes it a watch (CD13-05), not a verdict.
- Dropshot CPUs followed play onto the enemy half (`CD13_ds_c003_0.png`, CHIVO under the ball on BLUE's side). I didn't measure dead balls
  this pass. Fuel stayed fair: the longest empty-tank streak was 3.6 s for a human (MINEFIELD) and 2.0 s for a CPU (EmptyProbe).

## THE BOX (carried CD12-02) and kickoff sameness

- 5/10 ≤ 4 s, 2 ≤ 2 s, first touch 0.89-1.62 s on the quick points. That is CD12's number again. WK-249 is deferred and HEAD has no
  kick change.
- **Kickoff sameness (unprimed):** on THE BOX I did feel it. Every kickoff is the same tableau: two goats stacked in each corner,
  the ball top-centre, KICK OFF! low (`CD13_box1_k05_sheet.png`, compare `CD13_lh1_k04_sheet.png`). Then the same race follows.
- On LONG HAUL, MINEFIELD and the BEACH the identical kickoff is invisible, because what happens after it varies.
- That is consistent with DECISIONS 2026-12-06: it is a BOX-length problem. I'm recording it for WK-249's reopen condition, not
  filing anything.
- **Own goals (watch):**
  - THE BOX 4/10, THE BOWL 4/10, MINEFIELD 3/10, LONG HAUL 0/8.
  - Earlier BOX counts were 0/10 (CD12) and 6/22 (CD11).
  - 8 of the 11 own goals were HumanSim's, so this is mostly the pilot.
  - The end card's OPPONENT ERRORS row keeps it honest for players. No id.

---

## Findings

### CD13-01 [P2][S code + audio] Mine telegraph beep re-fires almost every frame: 8× the designed count, so the "speeding up" warning becomes a buzz

- **Evidence:**
  - Live, MINEFIELD (`data/all_sfx.json` in the MINEFIELD window of `data/mf_cam.json`):
    - **13,090 `countdown` plays for 159 mine blasts.** The design is a 4 → 14 Hz ramp over the 1.1 s telegraph, about 10 beeps
      per blast, so ~1,600 expected.
    - Median 55 beeps per second in seconds that had a beep, **peak 332 per second**, up to 16 in one frame.
    - In MINEFIELD combat it was **67 per second**, 25× the refuel ding.
    - `sfx_capped` reached 13,792 for the session. Almost all of it is these beeps recycling the 3-voice cap.
  - Code, `src/entities/Bomb.gd` `_tick_telegraph()` (lines ~211-219):
    ```gdscript
    var freq := lerpf(4.0, 14.0, prog)
    var beep := int(_t * freq)      # _t = the mine's global clock since spawn (line 69/152), not time in the telegraph
    if beep != _last_beep:
    ```
    - The index's rate is `freq + _t × d(freq)/dt ≈ freq + 9.1 × _t` per second.
    - At `_t` = 2 s that is already ~22 beeps per second, against 4 designed.
    - Past `_t` ≈ 12 s it changes every physics frame (120 Hz).
    - The `AudioManager` comment on the `countdown` cap ("Everything Yard fired 556 in 89 s") saw the symptom and capped voices
      instead of fixing the cause.
- **Read (unheard):**
  - The mine's whole job is to tell you "I'm about to blow, and faster means sooner".
  - A beep re-triggered at frame rate (each re-trigger restarts a 0.22-0.32 s voice) has no rhythm left to speed up. It's a steady
    high buzz on top of the bed.
  - On a mine court there's almost always a telegraph live: 190 of 385 s of the match had beeps.
  - That loses information (Pillar 5, readable chaos) and is the kind of noise a couch mutes the game over.
  - It hits every mine in every mode: MINEFIELD in sports, and the Mayhem Mile mine arenas in Brawl.
- **Direction (gameplay-programmer, ~3 lines):**
  - Drive the beep from a phase accumulator that starts at the telegraph (`_beep_phase += delta * freq`, reset in
    `_enter_telegraph`), or from `telegraph_lead - _tele_left`.
  - Gate: ≤ 12 `countdown` plays per telegraph, measured on MINEFIELD and one Mayhem Mile mine arena; `sfx_capped` back near zero.
  - Then put the beep on the owner listen list.
- **Maps to:** new (suggest **WK-266**).

### CD13-02 [P2][—] Off-screen regular power-ups persist on the arenas WK-226e didn't touch (CD12-01's class, not its instances)

- **Evidence** (`data/sc_spawn.json`, SCRAPWORKS to 10, share of combat ticks each spawner was on screen):

  | Arena | Spawner | On screen | Bubble spawned there |
  |---|---|---|---|
  | Moving Yard (CD12-01) | (500,900) / (2900,900) / (2900,480) | 76 / 100 / 100 % | on-screen. **CD12-01 fixed** |
  | Hammer and Swing | (3610,900) | **2 %** | born off-screen, **0 %** of its life on screen |
  | Single Swing | (3210,460) | **6 %** | born off-screen, **0 %** on screen |
  | Wrecking Yard | (3830,480) | **0 %** | none spawned |
  | Crusher Row | (3610,900) | 11 % | none spawned |
  | Press Gate | (450,900) | 53 % | on-screen at birth, 34 % of its life |

  - 2 of 15 regular bubbles in 11 stages were never on screen.
  - Code (CD12): uncollected bubbles don't despawn on HEAD, and `pu_max_on_field` is 2. So one unseen bubble holds half the field
    supply.
- **Read:** this isn't a level-data problem any more. On wide flat arenas the camera follows the fight, and a far-end spawner is
  simply off-frame whenever the fight isn't there. WK-263 (in-view pick + 4 s off-frame retire) is exactly this fix, and it is
  built OFF.
- **Direction:** run WK-263's paired A/B and switch it on if it passes. Use this table as one of its rendered gates. No new level
  moves.
- **Maps to:** WK-263 (no new id).

### CD13-03 [P2][M design] (carried CD12-02) THE BOX kickoff is still a symmetric race: 5/10 points ≤ 4 s

- **Evidence:** `data/box1_kick.json`: 5/10 ≤ 4 s, 2 ≤ 2 s, median 4.2 s, the same as CD12. Kickoff sameness is felt
  (`CD13_box1_k05_sheet.png`).
- **Direction:** WK-249 stays deferred per DECISIONS 2026-12-06. This pass adds one unprimed "the BOX kickoffs all look the same" to
  its reopen file.
- **Maps to:** WK-249 / WK-250 (no new id).

### CD13-04 [P3][S ui] In sports, the P-number pill wears the goat's colour inside the team's tag

- **Evidence:**
  - In play, `CD13_lh1_m01_crop.png`: P1 (BUTCH, RED) shows a **blue** "P1" pill inside a red-bordered ♦ tag.
  - `CD13_box1_c001_1_crop.png`: P2 (POGO, BLUE) shows a **pink** "P2" pill inside a blue ♣ tag.
  - Same in the lobby: the P1 chip turned from pink (POGO) to blue (BUTCH) when I changed goats, inside a RED panel frame
    (`CD13_04_rules.png`, `CD13_06_locked.png`). The goat's name banner is goat-coloured on a team-framed card.
- **Read:**
  - The tag is the one element that says "this one is you".
  - In sports it now carries two colours that disagree whenever goat and team differ, which kit 3 now makes common.
  - The rim wins, so nobody will be lost. But "I'm the blue P1 on RED" is a small double-take every time a player looks for
    themselves.
- **Direction (ui-ux-designer):** in sports only, draw the P-pill in the team colour, or in a neutral cream / chocolate. Leave Brawl
  as is, where goat colour is the identity. A natural rider on WK-265 (kit-3 live nits).
- **Maps to:** WK-265 (rider).

### CD13-05 [P3][—] One human + 3 CPUs: the CPUs finish, the human carries the ball, and the solo human lost 2-6

- **Evidence:**
  - `data/lh1_kick.json`, `CD13_lh1_end_b.png`: P1 had 65 touches and 2 goals; partner IMP (L2) 20 touches and 0 goals.
  - Opponents ZIGGY (L2) and MOPE (L3): 40 touches between them, 6 goals. MOPE was MVP (2 goals, 4 saves).
  - Levels follow the mirroring rule, so the solo human sits in the L2 slot against L2 + L3.
- **Read:** one match, with a pilot that touches a lot and finishes little. But the fear a solo player would voice is exactly this:
  "I did everything, my partner did nothing, their CPUs scored on me." Worth one more look, not a change.
- **Direction:** CD14 plays a second 1H + 3 CPU match (THE BOX, the short court where finishing matters most). If it repeats,
  game-designer looks at the solo partner (seat the human's partner at the opponents' top level, or give the partner more
  shooting), alongside WK-205c / WK-230b.
- **Maps to:** watch (no new id); CPU sports work WK-205c / WK-230b.

### Nits (no id)

- **MINEFIELD:** mines draw **over** goats. IMP is almost hidden behind a mine, with only its tag showing
  (`CD13_mf_c014_0_crop.png`). Harmless at night because the tag survives. Look at it when CD13-01 is fixed.
- **Refuel ding (CD12-03 / WK-183b):** down to 2.4-3.1 per second in sports combat (BOX 5.3 → 2.8, LONG HAUL 4.0 → 3.1). It is still
  the #2 sound in every sports match after `bounce`. Owner listen list, unchanged.
- **FS9:** both goats home with the direct last hop (no "up and over" needed). This pass agrees with WK-252's ruling. Pilot falls
  while refuelling on the 120 px pads (deaths 3 / 5, mostly pad 1) send you back to the floor; that's CD12's harness pattern.
- **FS2:** my pilot couldn't read the hint from code this time (an objective field was renamed in the harness's view). Following the
  on-screen text ("FLY UP, THEN TAP X TO SUPER!") it cleared in 4 s. Harness only.

---

## Audio (logs only, ears unverified for the 13th pass)

- **Session:**
  - 22,575 plays;
  - `sfx_dropped` 1, `prio_dropped` 0, `prio_cut_prio` 0, reserve never used;
  - steals 41 (26 of them tier 1 over tier 0);
  - `sfx_capped` 13,792 (CD13-01).
- **KO (owner ask):**
  - `ko_boom` fired once per KO: 46 in Brawl / Trials with 46 KO ducks, and 26 sports KOs (mines) on the sports path, unducked.
  - `death_whoosh` (91) is now the WK-132 hazard ambience, never within 150 ms of a KO except twice by coincidence.
- **Hurt thwaps:** 85 damage plays, 77 within 60 ms of `smash_heavy`. Same as CD12-04: they will fuse with the slam. The 8 others
  came from mines. Owner listen list.
- **Goal / point:** `wk247_pop` + `wk247_boom` 49 / 49 = one per point across 49 points.
- **Most-played sounds, per second of combat:**

  | Match | Most-played sounds |
  |---|---|
  | LONG HAUL | bounce 4.3, ding 3.1 |
  | THE BOX | bounce 5.9, ding 2.8 |
  | THE BOWL | bounce 3.6, ding 2.4 |
  | MINEFIELD | **countdown 67.4**, bounce 2.6, ding 2.5 |
  | BEACH | bounce 3.3, ding 2.9 |
  | Brawl | bounce 1.9, super_fire 0.9 |

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** Brawl humans 100 % airborne, boosting 23-29 %. Sports humans boosting 73-82 % |
| Do distances require boost or super? | **Yes** on LONG HAUL, MINEFIELD, BEACH and all of Brawl / Trials (FS2 needs the super to reach rings 3,600 px up). **No** for THE BOX kickoff (CD13-03) |
| Is the super the decisive kill? | **Yes in Brawl: 57 %** of credited KOs had a super as the last hit |
| Constant motion, no camping? | **Yes.** Longest empty-tank streak in sports 3.6 s (a human, MINEFIELD). Brawl waits max 12.4 s |
| Looks and feels like the references in motion? | **Yes.** LONG HAUL and MINEFIELD rallies of 30+ s read like Rocket League. Brawl is Smash-with-jetpacks |
| Would a first-time group want "one more round"? | **Brawl** 10-8-6-6, **BEACH** 6-5, **MINEFIELD** 6-4 after 33 s / 36 s rallies: yes. THE BOX: fun kickoffs, then it's over. Solo vs CPUs on LONG HAUL: watch CD13-05 |

## Better / worse than CD12

- **Better:**
  - All 10 goats in sports with a team kit that reads in motion on every court.
  - CD12-01 fixed on its arenas; CD12-05 fixed (FS8 per-pad checkpoints, deaths 8 → 1).
  - The refuel ding roughly halved.
  - FS1 / FS9 now cleared by pilot with no fixture.
  - THE BOWL and MINEFIELD played for the first time and both are good courts.
- **Worse / new:**
  - CD13-01 is not a regression; it is the first time a CD played a mine court in a long sports match and counted beeps.
  - CD13-04 is new with kit 3.
- **Unchanged:** THE BOX kickoff (WK-249 deferred), audio unheard, thwaps fused into the slam.

## The one thing I'd fix next

**CD13-01: drive the mine beep from time-in-telegraph, not the mine's global clock.** It's about three lines, it restores a warning
that is core to how mines read, and it removes 87 % of all SFX events in a mine match (13,090 of 14,956 on MINEFIELD). After that, WK-263's A/B (CD13-02) is the
next player-visible gain.

## Carry-forward to WK-CD14

1. **Audio by ear**, if the owner listens: the KO boom, the thwaps inside the slam, the ding at ~2.8 per second, and the mine beep
   after CD13-01.
2. **CD13-01 re-measure:** beeps per telegraph ≤ 12 on MINEFIELD plus one Mayhem Mile mine arena (Brawl). `sfx_capped` near zero.
3. **CD13-02 / WK-263:** if it switches on, re-run `SpawnProbe` on SCRAPWORKS. Hammer and Swing, Single Swing, Wrecking Yard and
   Crusher Row must show no bubble that is never on screen.
4. **CD13-05:** a second 1 human + 3 CPU match on THE BOX. Do CPUs finish while the human carries?
5. **The dmg2 cobalt pack**, isolated in play (still owed from the brief).
6. **THE BOX kickoff**, if WK-249 reopens: share ≤ 4 s and the sameness read.
7. Own-goal share on THE BOX / THE BOWL (watch).
8. Real hands.

**Closing note:**
- Kit 3 was the risky change this cycle. It turned every goat loose in every team, and the place it could have failed was a pink
  goat in a blue jersey under a sunset. It didn't fail.
- The game now does what Rocket League does with cars: you pick who you are, the game tells everyone which side you're on, and the
  two never fight.
- What's left is small and specific: a mine that should count down and instead hums, and prizes that still spawn where nobody can
  see them.
