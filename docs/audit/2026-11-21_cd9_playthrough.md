# WK-CD9: Creative Director cold playthrough #9 (2026-11-21)

**Build:** `weekend/polish` pinned at **148592f** with a `git archive` export into my scratch folder, so other agents' uncommitted
edits and later commits are not in it. The parse gate on the export was clean (0 `Parse Error` / `Failed to load script`). One
rendered process on **port 9103** (real GPU, 1280x720 window, so stills are 2/3 of design scale). 9101 and 9102 were left alone.

**Rig (same as CD3-CD8, so numbers compare):**
- Couch: **pad 0 = P1 POGO, pad 1 = P2 BUTCH, keyboard = P3 BILLY (ZIGGY in some lobbies), plus CPU ZIGGY**. Sports: RED = P1 + P3,
  BLUE = P2 + CPU. Trials: pads 0 and 1 (the keyboard left the lobby).
- I drove every menu, lobby, pause, CONTROLS, end card and the quit dialog by hand with scripted pad and keyboard presses.
- In matches the humans were driven by **HumanSim5g**, unchanged (md5 8410119505ebdf83fb75c376cbddb5ca, the same file as CD8's copy).
- In Trials I drove both goats with closed-loop steering scripts (pad-hopping waypoints, timed supers).
- Probes injected at runtime (scratch, not repo code; copies are in `CD9_data/` as `.txt`):
  - `SfxLog`: which sounds fired.
  - `TouchProbe`: ball touches, gate open time and goal ball clock per kickoff; per-seat time below 10 fuel.
  - `CamProbe`: Trials camera centre and zoom plus each goat's screen position, every physics tick.
  - `FrameProbe`: render frames over 25 ms, by match state.
- Test fixtures, used only where noted:
  - THE ASCENT rematch deck: I pointed the session deck at `the_ascent.json` via eval to get repeat starts.
  - FLIGHT SCHOOL 8: my driver could not time the pendulums, so I moved both goats onto the goal to reach FS9.
  - A Note B dry-tank press: I set P1's fuel to 4 via eval.
- Four WK-93 recordings from the export (no port):
  - `CD9_dropshot_beach`: bots 2,3,2,3, 35 s.
  - `CD9_aimscrum`: `-AimScrum 1 -KeepHuman`, bots 3,3,3,3, 22 s.
  - `CD9_foundry_press`: FOUNDRY PRESS ROW, bots 3,3,2,2, 25 s.
  - `CD9_golden_scrap`: `-Circuit scrapworks`, bots 3,3,2,2, 150 s.
- `settings.cfg` was backed up first. My matches had changed it (stats, HIGH WIRE cleared, Foundry pending unlock), so I restored it
  (md5 efb3b5f4 matches the original). `save.json` was unchanged.

**Route:**
1. Title: B buzzes and stays (WK-211). A → mode select → BRAWL lobby. Pad 0 auto-joined; pad 1 and the keyboard joined.
2. **WK-225 checks:** hold B on a seated pad, tap B, a READY hold, a keyboard tap and a keyboard hold, in the Brawl, Rocketball and
   Trials lobbies, plus one real slip (below).
3. **BRAWL, THE SCRAPWORKS:** full match to 10.
4. REMATCH → THE ASCENT ×6 newcomer openings → pause → OPTIONS → CONTROLS → hold QUIT TO MENU.
5. **ROCKETBALL, THE BOX:** full match → CHANGE COURT (LAST PLAYED focused) → **LONG HAUL:** full match → QUIT TO MENU.
6. My own slip: left presses fired before mode select took focus and landed me in the Rocketball lobby. I backed out with
   court select → lobby → hold B, and the seats were kept.
7. **TRIALS:** circuit select (crests) → **FLIGHT SCHOOL 1-9** in 2P co-op → CIRCUIT CLEAR → B (focus jumps to QUIT TO MENU) → A.
8. **DROPSHOT, SUNSET BEACH:** full match.
9. **BRAWL, THE HIGH WIRE:** full match → REMATCH (Note B test, SCOREBOARD frame probe) → pause → hold QUIT TO MENU → title →
   QUIT dialog → STAY.

**Evidence:**
- Stills: `tools/out/wk/WK-CD9_*.png`. Every one cited here was looked at.
- Data and harness scripts: `tools/out/wk/CD9_data/`.
  - Match dumps: `m1.json`, `m2_ascent.json`, `m3.json`.
  - Sports: `rb1_touch.json`, `rb2_touch.json`.
  - Camera: `cam_fs.json`.
  - Watch logs and every script, as `.txt`.
- Recordings: `tools/out/rec/CD9_*/` (sheet, overlay, traj, aim report, data.json; raw frames deleted).

**Not judged:**
- Audio by ear (9th pass in a row; SfxLog only).
- Real hands.
- FLIGHT SCHOOL 8 cleared by hand: my scripted pilot couldn't time the pendulums, and a human retrying would.

---

## Verdict: **SHIP**

**As a couch party game: yes, SHIP.** No P0 and no P1. Every CD8 finding that landed works in play:
- A seated couch backs out of any lobby with its seats kept (WK-225).
- Nobody dies at GO on THE ASCENT any more (WK-222).
- The tags are calm (WK-223).
- The crests are Herd goats (WK-224).
- The crusher lane is a real hazard lane (WK-227).
- CONTROLS tells the truth (WK-228).
- Trials frames the goat and points at the goal (WK-210/210b/210c).
- Co-op goats pass through each other.
- Kickoffs produced **0 free goals in 17**.

What is left is small:
- **One P2:** CD9-01, the SKY LADDER tutorial's own instruction leads a literal player into a dead X press.
- **P3s:** a thin top-lid self-KO pattern on open-sky arenas (CD9-02), golden drops that are fair but sometimes far (CD9-03), and
  two front-end and art nits.

| Area | Verdict | One line |
|---|---|---|
| **Front end** | **SHIP** | WK-225 passes in all three lobby types on pads and keyboard: the hold ring fills in the holder's colour, the READY guard holds, and the seated strip carries over. REMATCH, CHANGE COURT (LAST PLAYED), QUIT TO MENU, CIRCUIT CLEAR's B-to-QUIT and the quit dialog all behave like Smash / Mario Kart. Nit: Brawl arena select doesn't open on the last circuit (CD9-07) |
| **Brawl** | **SHIP** | 2 full matches + 7 rematch stages (36 stages). Humans 100 % airborne, boosting 20-38 %. Super is the last hit on 50 % of credited KOs. Human waits fell to a median of 4.3-4.9 s (CD8 9.8 s). THE ASCENT opening is fixed. Soft spot: top ring-outs at ~3.3 s on open-sky arenas (CD9-02) |
| **Dropshot** | **SHIP** | BEACH 6-1, 7 points, median rally 16.5 s. The card adds up. Tags hop half as often as at CD8 |
| **Rocketball** | **SHIP** | BOX 6-2 and LONG HAUL 6-3. 17 goals, 3 within 1 s of the lift, **0 FREE** (each window goal had a goat touch after the lift). Both cards add up |
| **Trials** | **SHIP** | FLIGHT SCHOOL 1-9 in 2P: 8 of 9 cleared by script, 0 deaths on 4-7 and 9. Goats ≥ 35-48 px at 1080p, goal markers on the vertical courses, 0 off-screen frames over 14 respawns, co-op pass-through works. Sky Ladder's hint misleads (CD9-01) |

---

## What's fun (felt in motion)

- **Brawl is still fast, loud and readable.** SCRAPWORKS median stage 9.7 s and HIGH WIRE 9.6 s, with nobody parked.
  - `CD9_golden_scrap/traj.png` is a knot of orange boost loops and red super streaks over the decks, and every death is off an edge.
  - The HIGH WIRE stills (`WK-CD9_m3_sheet.png`) read at a glance: goats, ghosts and BAAA! bursts over sunset and night skies.
- **Waiting is short again.** Median human wait 4.3 s (SCRAPWORKS) and 4.9 s (HIGH WIRE), max 13.0 s, none over 15 s. CD8 was
  9.8 / 19.8 s.
- **The couch flow is finished.**
  - I made the CD8 slip myself (landed in the wrong lobby). Getting out cost one hold, and everyone was still seated
    (`WK-CD9_05_holdB_sheet.png`, `WK-CD9_08_after_trials_hold.png`).
  - CIRCUIT CLEAR → B jumps focus to QUIT TO MENU, the Smash way (`WK-CD9_37_after_trials_B.png`).
- **Rocketball kickoffs felt earned.** Of the 3 goals inside the 1 s window after the lift, each had 1-6 goat touches after the gates
  rose. Nothing rolled in on its own.
- **FLIGHT SCHOOL plays as a real course set in co-op.**
  - FUEL RUN, TANK RUN, FUEL LINE and STEPPING STONES teach pad-hopping: in my runs you had to bank fuel on the pads to make the gaps.
  - THE CLIMB is a clean zigzag at a steady 0.45 zoom.
  - The new crest drops onto CIRCUIT CLEAR without a hitch (`WK-CD9_36_circuit_clear_b.png`).

## What's not fun

- **SKY LADDER's hint tells you to do the thing that fails (CD9-01).** "FLY UNTIL YOUR TANK IS LOW, THEN PRESS X". I flew until the
  jetpack sputtered, pressed X, got nothing, and fell 2,800 px back to the deck. No sound or sign said why.
- **Holding FLY on an open-sky arena flies you off the top in ~3.3 s (CD9-02).** Three HIGH WIRE human starts died this way, and
  HIGH WIRE's human self-KO share was 32 %.
- **The golden tank sometimes drops far from both fighters, or inside a hazard (CD9-03).** It is fair on distance now, but a tank
  2,000 px away in a hammer's sweep goes unclaimed.

---

## Watch items (from the WK-CD9 entry and the watch line)

| # | Item | Answer |
|---|---|---|
| 1 | **WK-225 lobby back-out, end to end** (incl. CD8-era stray-B worry) | **PASS.** Brawl, Rocketball and Trials, 3 devices (2 pads + keyboard). Hold B on a PICKING pad: a ring fills on the chip in the holder's colour (`WK-CD9_05_holdB_chip_crop.png`), then mode select with the P1-P3 strip (`05_holdB_sheet`, `08_after_trials_hold`). Re-entering a lobby re-seats everyone PICKING. Tap B on a picking seat still un-joins (keyboard Esc). A READY player holding B for 1.4 s only un-readies, which keeps the WK-82 guard. A keyboard Esc hold exits with seats kept. Court select → B → lobby with READY kept, then hold on a picking pad while the other is READY: exits, seats kept (`22_rb_back`). Chip copy "HOLD TO CHANGE GAME" is true for seated players |
| 2 | **WK-222 THE ASCENT opening** | **PASS.** 18 newcomer starts (all 3 humans hold A at COUNTDOWN with stick up / up-left / W, through 2.5 s of COMBAT) plus 1 HumanSim start in match 1: **0 top ring-outs in the first 2 s, all 19 alive at 2.5 s.** The goats bunch under the deck, which now caps the climb (`WK-CD9_12_ascent_sheet.png`). It is still a dual-blast arena: credited top KOs at 4.1 s and 15.1 s (`m2_ascent.json`) |
| 3 | **WK-223 tags in motion** | **Not jumpy. Do not pull WK-223b.** On the same rigs as CD8: Dropshot 0.34-0.65 switches per tag-second (CD8 0.75-0.98), flip-backs within 1 s 17-30 % (CD8 60-75 %), no flips under 6 frames apart. AimScrum P1 tag 0.76/s (CD8 1.33), 1 flip pair 5 frames apart. The worst moment: BUTCH's tag changes sides 3 times in 0.8 s as ZIGGY crosses him (f1024 / 1034 / 1048). Each side holds ≥ 10 frames, so it reads as dodging, not a glitch (`WK-CD9_18_tagflip_strip_ds.png`). CD9-05 keeps it as a watch |
| 4 | **WK-224 crests** | **PASS.** FLIGHT SCHOOL is ZIGGY (green, horns, jetpack) through the gold ring. ORBIT is BILLY (orange, horns, beard, jetpack) past a ringed planet (`WK-CD9_24b_crests_crop.png`). No hornless blobs. The crest also reads on CIRCUIT CLEAR |
| 5 | **WK-226 golden race** | **Live: good. Far drops: see CD9-03.** Live (human seats), 4 drops in 36 stages: 3 collected, live→grab 0.09 / 0.49 / 1.26 s, **holder won 3/3**. Gaps 293, 34, 106 and one `synth_far` of 1,765. In that one, the *far* goat (P2 near the lid, 2,024 px) grabbed the tank and won, so placement didn't decide it. Bot clip `CD9_golden_scrap`: 2 drops, gap 0 and 72 (fair) but 918 and ~2,000 px from both goats, neither collected. FIRST HAMMER's tank sat inside the spinning hammer's sweep (`WK-CD9_46_golden_far_drops.png`). The SHOWDOWN! banner hid no goat in any frame I looked at |
| 6 | **WK-227 crusher lane at 1x** | **PASS.** Live CRUSHER ROW / SCRAP CRUSHER DRUM: chevron lane with tape edges, no flat rectangle (`WK-CD9_11_crusher_live_crop.png`). FOUNDRY PRESS ROW (`CD9_foundry_press`): PUFF, an orange goat like BILLY, inside a hot lane for 10 frames stays fully readable against the red chevrons, with a dark outline and gold ring (`WK-CD9_20_foundry_lane_goat.png`). The line 73 heat mix does not need changing |
| 7 | **WK-228 CONTROLS + notes A / B** | **Copy PASS** (`WK-CD9_14_controls_pad.png`: "HOLD A TO FLY · BOUNCES REFUEL", chip "…SPUTTERING? NO SUPER…"). **Note A happened** on SKY LADDER. **Note B half-happened:** an airborne dry press is silent, but a dry press while bouncing is rescued by the input buffer (a floor bounce refuelled and `super_launch` fired). Both → **CD9-01** |
| 8 | **WK-175e WR in sports: CPU time below 10 fuel on LONG HAUL** | **The CPU is not the starved seat; the humans are.** Share of live frames below 10 fuel: **LONG HAUL CPU 6.5 %** (BOX 1.8 %, so ~3.6x on the long pitch), **humans 25-29 %** (BOX ~7 %). Dropshot BEACH: all seats 24-36 % (CPU 24 %). → CD9-04 (watch) |
| 9 | **WK-210 / 210b / 210c Trials camera, in motion** | **PASS.** CamProbe every physics tick (120 Hz). FS9 THE CLIMB: zoom held at 0.45 (goat ~48 px at 1080p), camera step p99 5.2 px/tick, no pumping; the one 34 px step came as the goats got home. FS8 (horizontal): zoom 0.33-0.37 (goat 35-39 px), p99 4.8 px/tick. **14 respawns: 0 off-screen frames after any of them** (210c glide). The only off-screen live frames (128 on FS8) were goats past the left camera bound, which owner rule 5 allows. Goal markers: one per goat on the top edge on FS2/FS3 (`27b_fs12_sheet`, `28_sky_sputterX`) |
| 10 | **Co-op pass-through on SKY LADDER 2P** | **PASS.** P2 steered to stay directly under P1 (dx 0-5 px) on the full climb and kept pace ~290 px below, never bonked. On the way down P2 passed through P1 (min separation 16 px) (`sky.py` log in `CD9_data/`) |
| 11 | **WK-213 / WK-229 stalls** | **PASS.** FrameProbe over 4 SCOREBOARD entries and 4 stage transitions on HIGH WIRE: 0 render frames over 25 ms at any transition. One 58 ms frame mid-COMBAT, likely my eval polling or the parallel recording. CIRCUIT CLEAR: physics ticks 29 ms apart at STAGE_END → MATCH_END. All other tick gaps over 40 ms match my screenshot count one for one, so they are harness artifacts |
| 12 | **WK-191 SD showdown** | Still harmless and mostly invisible. 1 natural SD in 36 stages (WRECKING YARD), no SD showdown seen. Keep ON |
| 13 | **FLIGHT SCHOOL 4-9 (new this pass)** | FUEL RUN 16 s, TANK RUN 18 s, FUEL LINE 26 s, STEPPING STONES 32 s, THE CLIMB 20 s: all cleared 2P with **0 deaths**. Each takes pad banking, flight and (FUEL LINE's 1,400 px last gap) a super. PENDULUM PASS reads well (red swing arcs, `WK-CD9_34_fs8_sheet.png`) but beat my blind pilot 23 times; a human would time it. FS5-9 show no hint line, only "0 of 2 HOME" (CD9-08) |
| 14 | **Rocketball kickoff FREE goals** (lift with no goat cause) | **0 of 17.** BOX: 8 goals, 2 in [open, open+1 s] (0.46, 0.37 s), with 1 and 2 goat touches after the lift. LONG HAUL: 9 goals, 1 in the window (0.96 s, 6 touches after). F (spec §2: in-window goal with no touch in [open, ball_t]) = 0. CD8's "3 of 9 within 0.8 s" pattern did not repeat, and every window goal was contested |
| 15 | **Human waits per circuit (WK-206)** | SCRAPWORKS n=17, median 4.3 s, max 10.0 s. HIGH WIRE n=28, median 4.9 s, max 13.0 s. 0 over 15 s (CD8: 9.8 / 19.8 s) |

---

## Numbers

### Brawl

| Measure | CD8 SCRAPWORKS | **CD9 SCRAPWORKS (m1)** | **CD9 HIGH WIRE (m3)** |
|---|---|---|---|
| Stages; median / mean | 11; 13.4 / 15.8 s | **12; 9.7 / 10.9 s** | **17; 9.6 / 10.7 s** |
| Human self-KO share | 23 % (5/22) | **12 % (3/26)**, 0 opening | **32 % (13/40)**; top ring-outs at 3.3-3.5 s ×3 (CD9-02)¹ |
| First death (median) | 6.3 s | 5.6 s | 3.7 s |
| Super = last smash on credited KOs | 62 % | **50 % (15/30)** | **50 % (17/34)** |
| Stages with deaths but no credit | 0/11 | 0/12 | 1/17 (SPIRES, three self-KOs) |
| Human waits | median 9.8, max 19.8 s | **n=17, 4.3 / 10.0 s** | **n=28, 4.9 / 13.0 s** |
| Airborne / boosting (living humans) | 100 % / 20-33 % | 100 % / 20-32 % | 100 % / 31-38 % |
| SHOWDOWN stages | 5/11 | 1/12 | 3/17 |
| Result | P2 10 | **ZIGGY (CPU) 10**, P1 9, P2 6, P3 5 | **P1 10**, P2 9, P3 9, ZIGGY 6 |

¹ Stage 1 of m3 (ATOLL) is my scripted Note B attempt for P1 (an uncredited right-edge death at 3.28 s, vx 2,507). It is in the
self-KO count; without it, 12/39 = 31 %.

The super-as-last-hit share is 50 % in both matches (CD7 57 %, CD8 62 %). It's still the most common finisher, but it's worth
watching in the next WK-206 batch.

### Sports

| Match | Result | Points; median | Window / FREE goals | Card adds up? |
|---|---|---|---|---|
| Rocketball THE BOX | BLUE 6-2 | 8; 6.1 s (3.9-14.8) | 2 / **0** | **Yes:** BLUE 3+2+OE 1, RED 1+1 (`WK-CD9_rb1_end_b.png`) |
| Rocketball LONG HAUL | BLUE 6-3 | 9; 8.8 s (4.5-21.2) | 1 / **0** | **Yes:** BLUE 2+3+OE 1, RED 1+1+OE 1 (`WK-CD9_rb2_sheet.png`) |
| Dropshot SUNSET BEACH | RED 6-1 | 7; 16.5 s (4.3-27.8) | n/a | **Yes:** RED 4+2, BLUE 1+0 (`WK-CD9_ds1_end_b.png`) |

### Trials (2P co-op, FLIGHT SCHOOL)

| Course | Result (scripted 2P) | Read |
|---|---|---|
| 1 First Flight | home 4.6 s | Side-by-side spawn, hint panel, goal ring framed (`25_fs1_intro`) |
| 2 Super Shot | home 4.8 s | Two gold goal markers on the top edge; goats readable (`27b_fs12_sheet`) |
| 3 Sky Ladder | home on the first proper attempt (super at ~15 fuel) | The literal reading of the hint fails (CD9-01); co-op pass-through works |
| 4 Fuel Run | 16 s, 0 deaths | Needs pad banking; the hint "PADS REFILL YOUR TANK — TOUCH EVERY ONE" is right |
| 5 Tank Run | 18 s, 0 deaths | No hint line |
| 6 Fuel Line | 26 s, 0 deaths | The last 1,400 px gap took a super |
| 7 Stepping Stones | 32 s, 0 deaths | |
| 8 Pendulum Pass | not cleared by script (23 deaths), skipped by fixture | Swing arcs readable; no hint line |
| 9 The Climb | 20 s, 0 deaths | Zoom 0.45 steady; CIRCUIT CLEAR has no hitch |

---

## Findings

### CD9-01 [P2][S] SKY LADDER's hint leads a literal player into a dead super press, and a refused super has no cue (WK-228 notes A + B, seen in play)

- **Evidence:**
  - FS3 SKY LADDER, 2P. P1 held A straight up and pressed X at the first sputter (fuel 7.9). Super not armed (`is_super_aiming`
    false 0.15 s later), and SfxLog shows only more `jet_sputter`. P1 fell from y -2,309 back to the deck (~2,800 px), costing the
    whole climb (`WK-CD9_28_sky_sputterX.png`; `CD9_data/sky.py.txt` log).
  - The panel at that moment reads "FLY UNTIL YOUR TANK IS LOW, THEN PRESS X". The sputter is the game's loudest "low tank" tell, so
    it is exactly when a newcomer presses.
  - Note B: an **airborne** dry press is silent. On the ground the press is buffered (`_sb_buffer`), and a floor bounce refuels in
    time: fuel set to 4, X tapped, and the next bounce fired `super_launch` (`CD9_data/noteb.py.txt`). So Brawl rarely shows the
    dead press; the tutorial climb, which has no floor to bounce on, does.
- **Why it matters:**
  - This is course 3 of the circuit that teaches the super, the game's decisive verb.
  - Following its own instruction fails silently and costs the whole climb. CD8 also took "several attempts" here.
  - It is also the one place where "SPUTTERING? NO SUPER" (CONTROLS) and the on-screen hint pull against each other.
- **Direction (ui-ux-designer for copy; game-designer + sound-designer for the cue):**
  - (a) Hint: "FLY HIGH, THEN PRESS X BEFORE YOU SPUTTER" or the ux doc's "…LOW (NOT SPUTTERING)…". 28 px floor; it must fit the
    panel.
  - (b) A refused super press (fuel < `super_boost_min_fuel`, not rescued by the buffer) plays one short dry cough on the WK-48 sputter
    tell plus a small "no" puff, so the press is never silent.
- **Accept:** the SKY LADDER start still with the new hint; a WK-93 strip of an airborne dry press showing the cue; SfxLog entry.
- **Maps to:** new item (suggest **WK-232**).

### CD9-02 [P3][—] Holding FLY from an open-sky spawn flies a newcomer off the top in ~3.3 s (the CD8-01 pattern, thinner and later)

- **Evidence:**
  - `m3.json` (HIGH WIRE): uncredited `top` ring-outs at GAUNTLET RIDGE (P1 3.3 s, P2 3.5 s) and SKY STONES (P1 3.3 s). These are 3
    of 51 human stage starts.
  - HIGH WIRE human self-KO share was 32 % (13/40), against 12 % on SCRAPWORKS in the same session and 23 % at CD8.
  - Geometry: a full tank flown straight up climbs ~2,430 px in 3.1 s (SKY LADDER log). In the JSON, **23 Brawl arenas** put
    `bounds.top` 2,410-2,710 px above at least one open (uncovered) seat-0-3 spawn. Examples: GANTRY CLIMB / WRECKING TOWERS 2,410,
    GRASSY EXPANSE 2,450, much of MEADOW MILE and HIGH WIRE 2,530-2,650 (`CD9_data`, analysis in session).
  - THE SUMMIT's 320 px seat is spawn 5, which 4P never uses.
- **Read:**
  - Unlike CD8-01 (1.1 s, invisible lid), the goat visibly rises to the top edge of a frame the camera pins to the bounds, and the
    HUD shows DANGER!. That makes it learnable, and the Smash convention.
  - But "HOLD A TO FLY" is the first thing CONTROLS and FLIGHT SCHOOL teach, and a full held tank is a near-exact ring-out on most
    open arenas.
- **Direction (qa → level-designer):**
  - In the WK-206 batch, log uncredited top ring-outs under 4 s per arena.
  - If an arena's rate is high, raise its `bounds.top` past a full-tank climb (WK-222 did this for 5 gravity arenas) or cover the
    spawn.
  - No code. A visible lid stays off the table (owner 2026-07-18).
- **Maps to:** **WK-206** (folded, no new id).

### CD9-03 [P3][—] Golden drops are fair on distance now, but some land far from both fighters or inside a hazard sweep (WK-226b re-sighting)

- **Evidence:**
  - Live: 4 drops, 3 grabbed within 0.09-1.26 s, holder won 3/3. The one `synth_far` drop (gap 1,765) was won by the far goat.
  - Bot clip `CD9_golden_scrap`: GIRDER GAP `synth_gap` at 918 / 918 px, and FIRST HAMMER `spawner` at 1,975 / 2,047 px. Both are
    fair, neither was collected, and FIRST HAMMER's tank sat inside the hammer's swing arc (`WK-CD9_46_golden_far_drops.png`).
- **Read:** WK-226 fixed the near-one-goat case CD8 saw. The residual is "fair but far / unsafe", which is WK-226b's far-drop
  half.
- **Direction (gameplay-programmer, in WK-226b):** add "not inside a moving-hazard sweep" (`MovingHazard.hazard_keepout()`) to the
  candidate filter, alongside WK-226b's distance cap.
- **Maps to:** **WK-226b** (folded).

### CD9-04 [P3][—] With WR in sports, humans sit below the super minimum a quarter of the time on long courts (WK-175e watch answer)

- **Evidence:** `rb2_touch.json` / `rb1_touch.json` / Dropshot probe, share of live frames below 10 fuel:

  | Court | Humans | CPU |
  |---|---|---|
  | LONG HAUL | 25-29 % | 6.5 % |
  | THE BOX | ~7 % | 1.8 % |
  | Dropshot BEACH | 26-36 % | 24 % |

- **Read:**
  - The CPU is not starved on LONG HAUL. Its share rises ~3.6x from BOX, but it stays far below the humans.
  - HumanSim boosts a lot (it is a stand-in for an eager newcomer), so this is a ceiling, not a typical couch.
  - There is no WR-OFF baseline from this session, so I can't call it a regression.
- **Direction (game-designer):** pull the same "share below `super_boost_min_fuel`" measure from WK-175e's A/B data (WR ON vs OFF,
  HumanSim seats) before ruling. If WR roughly doubles human dry time on LONG HAUL, consider a sports wall-pay exception or a
  `fuel_per_bounce` bump for sports.
- **Maps to:** WK-175 family (watch, no new id).

### CD9-05 [P3][—] Tag dwell: shipped behaviour confirmed calm; residual hop when two goats cross (watch)

- **Evidence:** watch item 3. Switches halved and flip-backs dropped from 60-75 % to 17-30 % against CD8. One crossing produces 3
  side changes in 0.8 s (`WK-CD9_18_tagflip_strip_ds.png`).
- **Read:** this does not meet the "jumpy" trigger, so **WK-223b stays unpulled**. Re-measure after WK-186 (tags vs fuel arcs), as
  already planned.
- **Maps to:** WK-186 / WK-223b (watch).

### CD9-06 [P3][S] Rocketball court cards promise looks the courts don't have in play

- **Evidence:**
  - LONG HAUL's card is a sunny daytime pitch with clouds and a long dashed arc (`WK-CD9_19b_longhaul_focus.png`). THE BOX's card is
    a warm orange interior.
  - In play, both are the same dark night stadium (`WK-CD9_rb1_sheet.png`, `WK-CD9_rb2_sheet.png`), and only the geometry differs.
- **Why it matters:** the court card is a promise, and Dropshot's three courts keep theirs (CD8). A player who picks "the sunny long
  one" gets the same stadium.
- **Direction (art-director):** either give each Rocketball court a backdrop or time of day matching its card (data: level JSON
  theme), or repaint the cards to the shared stadium.
- **Maps to:** new item (suggest **WK-233**); could ride with WK-207 art seams.

### CD9-07 [P3][S] Brawl arena select doesn't remember the last circuit (court select does)

- **Evidence:**
  - After a full SCRAPWORKS match and QUIT TO MENU, re-entering Brawl → arena select opened on MEADOW MILE, with no LAST PLAYED tag.
  - One right reached SCRAPWORKS and a second reached HIGH WIRE (watch log of the session).
  - Rocketball court select in the same session opened on LONG HAUL with a LAST PLAYED tag.
- **Why it matters:** a small Mario Kart-bar inconsistency. WK-217 covers CHANGE ARENA from the end row, but not a fresh entry
  through the lobby.
- **Direction (ui-ux → gameplay-programmer):** apply WK-217's LAST PLAYED focus and tag to every arena-select entry in the session.
- **Maps to:** follow-up to **WK-217** (suggest **WK-217b**).

### CD9-08 [P3][S] FLIGHT SCHOOL 5-9 have no hint line; PENDULUM PASS is the one that needs one

- **Evidence:**
  - FS5-9 panels show only "0 of 2 HOME" (`WK-CD9_31_fs5_intro.png`, `34_fs8_intro`, `35_fs9_intro`).
  - FS8 is the circuit's first timing hazard, and it beat my pilot 23 times. The red swing arcs read well, but nothing says
    "WAIT FOR THE SWING".
- **Direction (level-designer + ui-ux):** one-line hints for FS5-9 in the course JSON (`hint`), at least FS8 (e.g. "WAIT FOR THE
  SWING, THEN GO") and FS6 ("SAVE A SUPER FOR THE LAST GAP").
- **Maps to:** new item (suggest **WK-234**).

---

## CD8 regressions check

| CD8 item | Status at CD9 | Evidence |
|---|---|---|
| CD8-01 THE ASCENT lid (WK-222) | **Fixed.** 0/19 opening top ring-outs; top KOs still happen | `12_ascent_sheet`, `m2_ascent.json` |
| CD8-02 tag flicker (WK-223) | **Fixed enough.** Ruled SHIP and confirmed calm in motion | `18_tagflip_strip_ds`, tagjit |
| CD8-03 Kirby crest (WK-224) | **Fixed** | `24b_crests_crop` |
| CD8-04 lobby back-out (WK-225) | **Fixed**, 3 lobby types, pads + keyboard | `05_*`, `07_*`, `08_*`, `22_rb_back` |
| CD8-05 kickoff goals (WK-201c) | **Not re-sighted:** 0 FREE of 17, 3 window goals all contested | `rb1_touch.json`, `rb2_touch.json` |
| CD8-06 SD duels (WK-206) | 1 natural SD in 36 stages, no change | m1, m2, m3 |
| CD8-07 golden near one goat (WK-226) | **Fixed** for the near-one-goat case; far / hazard drops → CD9-03 | `46_golden_far_drops` |
| CD8-08 human waits | **Back down:** median 4.3-4.9 s | m1, m3 |
| CD8-09 crusher rectangle (WK-227) | **Fixed** | `11_crusher_live_crop`, `20_foundry_lane_goat` |
| CD8-10 CONTROLS copy (WK-228) | **Fixed**; notes A/B → CD9-01 | `14_controls_pad` |
| CD8-11 Trials specks / co-op bonk (WK-210) | **Fixed:** goats 35-48 px at 1080p, markers, glide, pass-through | `cam_fs.json`, `27b_fs12_sheet` |
| CD7-11 B on title (WK-211) | **Fixed:** `ui_deny` buzz, stays | SfxLog |

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** 100 % airborne; Brawl boosting 20-38 %; sports seats spend a quarter of the time burning the tank down (CD9-04) |
| Do distances require boost or super? | **Yes.** FUEL RUN / FUEL LINE need pad banking and a super, SKY LADDER needs a super, and HIGH WIRE gaps need flight |
| Is the super the decisive kill? | **Mostly.** 50 % of credited KOs in both matches (CD8 62 %). Watch it |
| Constant motion, no camping? | **Yes.** Traj plots are all loops. The stillness is dead seats, and waits are short again |
| Looks and feels like the references in motion? | **Yes.** Duck Game stage rhythm, Smash lobby / end / back-out behaviour, Rocket League kickoffs that now feel earned |
| Would a first-time group want "one more round"? | **Yes.** REMATCH is one press, the wrong-lobby slip costs one hold, and the only first-hour trap left is the SKY LADDER hint (CD9-01) |

## Producer re-rank suggestion (#14)

1. **CD9-01** (P2/S; copy plus a small cue; it's the tutorial for the decisive verb).
2. Fold **CD9-02** into WK-206 (per-arena top ring-outs under 4 s) and **CD9-03** into WK-226b (hazard-sweep filter).
3. **CD9-08** (P3/S, data-only hints) and **CD9-07** (P3/S, LAST PLAYED everywhere).
4. **CD9-06** (P3, art), alongside WK-207.
5. CD9-04 and CD9-05 are watches. WK-223b stays unpulled.

**Closing note:** the eight CD8 fixes all hold up in real flows, and the couch never loses a seat now. What's left is teaching: one
tutorial line that contradicts the rule it should teach, and a few arenas where "hold A" means "fly off the top". Hands and ears
are still the unverified channels.
