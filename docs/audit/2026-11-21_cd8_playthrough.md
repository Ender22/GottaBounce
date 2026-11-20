# WK-CD8: Creative Director cold playthrough #8 (2026-11-21)

**Build:** `weekend/polish` at **88509f9** (clean tree apart from the owner's untracked `PLAY GOTTABOUNCE.bat`). One rendered
process on port 9102 (real GPU, 1280x720 window, so stills are 2/3 of design scale). The soak on 9101 and the headless A/B were
left alone.

**Rig:**
- Couch for Brawl: **pad 0 = P1 ZIGGY, pad 1 = P2 BILLY, keyboard = P3 PUFF, plus CPU BUTCH**. Sports re-seated them on teams as
  **RED = P1 POGO (pad 0) + P3 BILLY (kb); BLUE = P2 BUTCH (pad 1) + ZIGGY CPU**. Trials: pads 0 and 1 (the keyboard left).
- I drove every menu, pause, Options, CONTROLS, the quit dialog and a Brawl opening by hand with scripted pad and keyboard input. In
  matches the humans were driven by **HumanSim5g**, the same driver as CD3-CD7, so the numbers compare. I drove Trials myself with
  closed-loop steering scripts.
- Four WK-93 recordings, bound to no port:
  - `CD8_brawl_hay`: HAY BALES, bots 2,3,3,2, 45 s, `-KeepHuman`.
  - `CD8_aimscrum`: `-AimScrum 1 -KeepHuman`, bots 3,3,3,3, 22 s.
  - `CD8_dropshot_beach`: SUNSET BEACH, bots 2,3,2,3, 35 s.
  - `CD8_sd_forced`: LONG MEADOW, bots 3,3,2,2, 70 s, `-Eliminate 0,1,2,3`.

  **The SD rig:** the forcesd patch is not in the tree and I may not edit code. The shipped `eliminate` fixture rings out all four
  seats in one frame, 1.5 s into each stage, so every stage double-KOs into a sudden death that revives the last two (seats 2+3,
  the L2 bots). That gave 8 complete SDs.
- `settings.cfg` was backed up first and restored afterwards (md5 aaf3bc91 matches). My forced 9-9-9-9 mash test had credited a
  SCRAPWORKS clear. `save.json` was unchanged.

**Route:**
1. Title (B, then A) → mode select → BRAWL lobby: pad 0 auto-joined, pad 1 and the keyboard joined, browse, Y random, lock,
   Start from pad 1.
2. THE SCRAPWORKS: my hand-played opening, then HumanSim → full match to 10 → REMATCH (1 press).
3. Rematch: stage transition burst, pad-1 pause (pad-0 presses ignored) → OPTIONS → CONTROLS → resume, then the **mash test**
   (scores set to 9, A mashed on pad 0 through the final KO).
4. **CHANGE ARENA** (2 presses) → THE HIGH WIRE, 4 stages → pause → hold QUIT TO MENU.
5. **DROPSHOT:** the seats carried over. SUNSET BEACH full match → **CHANGE COURT** → CORAL COVE → keyboard pause → hold
   **CHANGE SETUP** (READY kept) → THE DOME → hold QUIT TO MENU.
6. My own mis-press: right on mode select wrapped to TRIALS, and leaving that lobby is CD8-04.
7. **ROCKETBALL** THE BOX full match → B, B on the end card.
8. **TRIALS** 2P: FLIGHT SCHOOL courses 1-3 (course 4 seen) → quit → ORBIT courses 1-2 (course 3 seen) → quit → title → B →
   QUIT dialog → STAY.

**Evidence:**
- Stills `tools/out/wk/WK-CD8_*.png`. Every one cited here was looked at.
- Recordings `tools/out/rec/CD8_*/`: sheet, overlay, traj, aim report, data.json and audio.wav, plus my crops `tagflip_strip.png`
  (dropshot), `bang_strip.png` (aimscrum), `kick_strip.png` (dropshot), and `sd1.png`, `sd4.png`, `sd4_key.png` and `baa_bang.png`
  (sd_forced). Raw frames are deleted.
- Data and harness scripts: `tools/out/wk/CD8_data/` (m1, ds1 and rb1 json, watch logs, every script as `.txt`).

**Not judged:**
- Audio by ear (8th pass in a row).
- Real hands.
- Frame pacing. CD7 measured it, and WK-101 has landed since.
- FLIGHT SCHOOL courses 4-9.

---

## Verdict: **SHIP**

**Is this a fun, conventional couch party game? Yes.** No P0 and no P1. Every CD7 problem I re-checked is fixed or ruled.
- The couch now stays seated through REMATCH, CHANGE ARENA/COURT, CHANGE SETUP and QUIT TO MENU.
- The FLIGHT SCHOOL panel no longer sits on the goat.
- The target "!" is one marker per goat.
- Both sports end cards add up.

What is left is mostly feel and fairness at the edges. Four P2s:
- **CD8-01:** a lid on THE ASCENT kills newcomers who fly up.
- **CD8-02:** name tags flicker.
- **CD8-03:** the FLIGHT SCHOOL crest is a Kirby look-alike.
- **CD8-04:** a seated couch has to un-seat to back out of a lobby.

| Area | Verdict | One line |
|---|---|---|
| **Front end** | **SHIP** | WK-203/193/217/221 all work in a real flow: REMATCH 1 press, CHANGE ARENA/COURT 2 presses with LAST PLAYED focused, CHANGE SETUP returns READY ("READY TO PLAY!" band), QUIT TO MENU keeps the seated strip. Gap: backing out of a lobby (CD8-04) |
| **Brawl** | **SHIP** | 11 stages on 11 arenas. Humans 100 % airborne and boosting 20-33 %. The super landed the last hit on 62 % of credited KOs. Mash test passed. The Ascent opening (CD8-01) and human waits (CD8-08) are the soft spots |
| **Dropshot** | **SHIP** | 11 points, 6-5, median rally 10.3 s, human boost 74-76 %. All 3 courts reached through CHANGE COURT / CHANGE SETUP. The card adds up |
| **Rocketball** | **SHIP** (WK-201c stands) | THE BOX 6-3. The card adds up with the OPPONENT ERRORS row. 3 of 9 goals came within 0.8 s of the gates opening (CD8-05) |
| **Trials** | **SHIP** | 2P spawns side by side (WK-214). The panel docks clear with full copy (WK-202). ORBIT frames the planet (WK-215). Goats are still specks on tall courses (WK-210) |

---

## What's fun (felt in motion)

- **The Brawl opening is still the best ten seconds in the game.** My hand-played SCRAPWORKS opening (`WK-CD8_10_hand_sheet`): two
  goats died within 4 s, SHOWDOWN! came up, and a golden tank telegraphed in while I was mid-boost. I fired a super the wrong way,
  streaked across the screen, and wanted the next stage.
- **Motion is constant.** `CD8_brawl_hay/traj.png` is a mass of orange boost loops and white aim lines, with cross-gap flights and
  red super streaks. Nobody parks, and every death is off an edge.
- **The couch flow finally feels like a console game.**
  - Smash: all three lock in, READY TO FIGHT!, any Start goes (`WK-CD8_06`).
  - Mario Kart: CHANGE COURT lands on court select with LAST PLAYED focused (`WK-CD8_24`, `25_reef_sheet`).
  - CHANGE SETUP: everyone is still READY, one Start and you are on court select (`WK-CD8_30_dome_sheet`).
  - QUIT TO MENU shows who is still seated on the mode cards (`WK-CD8_20`).
  - The end row's icons make the four buttons read apart at a glance (`WK-CD8_m1_end_b`).
- **The mash guard holds.** I mashed A on pad 0 from 3.8 s before the last KO until 4 s after it. The score tally still ran, and
  REMATCH was not triggered (`WK-CD8_17_mash_end_4s`, `18_end_row`). CD6-05 is closed.
- **Dropshot is the liveliest mode.** All three courts read as their cards, and the floor cracks are legible (`WK-CD8_ds1_sheet`).
  P2 alone carried BLUE to 6-5, with 136 touches.
- **ORBIT:** goats lie on their sides against the moon, and the camera holds planet, goats and ring together (`WK-CD8_55_orbit1_sheet`,
  `61_orbit3_start`).

## What's not fun

- **Flying up kills you on THE ASCENT (CD8-01).** Both opening self-KOs of the match were humans dying off an invisible ceiling
  1.1-1.3 s after GO.
- **Tags hop (CD8-02).** In any sports rally, every name tag flips above or below its goat about once a second, sometimes for a
  single frame.
- **Waiting got longer this match (CD8-08).** Human waits: median 9.8 s (CD7 5.2 s), max 19.8 s. Two-alive tails ran 9-19 s on
  BUMPER GAUNTLET, FIRST HAMMER and HAMMER AND SWING.
- **The golden tank decides showdowns, and it spawns near one fighter (CD8-07).** Holder won 3/3.

---

## Watch items (from the WK-CD8 entry)

| # | Watch item | Answer |
|---|---|---|
| 1 | **SD showdown duels (WK-191 ON)** | **Keep ON. It is harmless and mostly invisible.** Natural SDs: 0 of 11 stages in my match. Forced (8 SDs, `CD8_sd_forced`): unlock-to-end median ~4.2 s (3.1-13.7 s). The SD showdown entered only in the 2 duels that outlived 7 s. Both golden drops went **uncollected** (in `sd4_key.png` ZIGGY passes within ~30 px of the live tank at f1466 and ignores it). **4 of 8 SDs ended in a self-KO "OOPS!"**, an anticlimax, though the pair are L2 bots. It reads well: SUDDEN DEATH! band, SHH chips on the dead cards, ghost BAAAs (`sd4_key.png`). For a human the duel is short and clear. The showdown layer rarely shows up, and when it does it changes nothing |
| 2 | **Golden race after WK-189c** | **Grab timing fine. Fairness not fixed.** Match 1: 5 showdowns, 6 drops, **3 collected (50 %)**, live-to-grab +0.03 / +0.03 / +2.16 s, **holder won 3/3**. Every drop was an authored spawner (`fair: spawner`, spawner 19-719 px from the midpoint), so the 189c fair-point synth never fired. In **4 of 6 drops one fighter was 675-1,426 px closer** (PINBALL PIT d_a 1750 vs d_b 324). Same pattern as CD6 (0.3 s, 5/5, 3/8). Filed as CD8-07 |
| 3 | **WK-196 kickoff blink pulse** | **Goats track fine. The pulse is not the "not live yet" cue, and it doesn't need to be.** In `CD8_dropshot_beach/kick_strip.png` (every 3rd frame, f436-499) the 0.75-1.0 pulse is only visible as a faint fade on 2 of 22 crops (f466, f496). The cue that actually reads "protected / not yet" is the red shield arc under each goat, which is clear on every frame. No change |
| 4 | **WK-204 "!" throb at 0.8 + ghost BAAA beside a "!"** | **Throb visible. Leave THROB_AMP at 0.10.** `CD8_aimscrum/bang_strip.png` (f155-172, 3 aimers on P1): the merged blue "!" with three pips changes size by about ±6 px between frames, a nervous shiver that reads as "about to fire". The full frame (f163) shows exactly one merged "!" over P1, plus one other "!" over an aimer. Readable. **BAAA + "!" (`baa_bang.png`, f2639 / f447):** they read as different objects (rimless purple splat vs cream-rimmed small burst). The BAAA is bigger and louder than the warning, but they don't merge. No action |
| 5 | **WK-220 tag side-switch jitter** | **Yes, jumpy. Filed as CD8-02.** Switches per tag-second: Brawl P1 0.68, scrum 1.33, Dropshot 0.75-0.98 per tag. 60-75 % of flips come within 1 s of the previous one (flip-backs). There are single-frame flip-flops: BILLY CPU above at f730, below at f731, above at f732, and three flips in f757-763 as POGO passes (`tagflip_strip.png`) |

Also from the entry:
- **Self-KO share (WK-206 baseline):** 23 % (5/22) of human deaths in match 1, against 22 % in CD7. Both opening (< 3 s) self-KOs
  were THE ASCENT (CD8-01).
- **CD6-05 mash test:** passed (see above).
- **WR in sports (WK-175e):** not built yet, so not asked.

---

## Numbers

### Brawl, THE SCRAPWORKS (match 1, 11 stages; `CD8_data/m1.json`)

| Measure | CD7 (MEADOW MILE) | **CD8 (SCRAPWORKS)** |
|---|---|---|
| Median / mean stage | 12.4 / 12.8 s | **13.4 / 15.8 s**, 0 under 5 s |
| Human self-KO share | 22 % | **23 % (5/22)**, opening < 3 s: 2 (both THE ASCENT, off the top) |
| First death (median) | 5.2 s | **6.3 s** |
| Super as the last smash on credited KOs | 57 % | **62 % (15/24)** |
| Stages with a death but no credit | 0/20 | **0/11** |
| Dead share per seat | 10-40 % | **22-33 %** |
| Human waits | median 5.2, max 14.1 s | **n=13, median 9.8 s, max 19.8 s, 1 over 15 s** |
| Airborne / boosting, living humans | 100 % / 25-35 % | **100 % / 20-33 %** |
| SHOWDOWN stages | 4/20 | **5/11** (two-alive tails 7-19 s) |
| Result | | **P2 BILLY 10, BUTCH 6, P1 4, P3 4** |

**Partial matches:**
- Rematch: 5 stages, then the mash test.
- THE HIGH WIRE: 4 stages. CPU BUTCH won 3 of them, and the goats are specks at that zoom.

### Sports

| Match | Result | Points / median | Card adds up? |
|---|---|---|---|
| Dropshot SUNSET BEACH | BLUE 6-5 | 11 / **10.3 s** (3.6-26.3 s) | **Yes:** BLUE 6 = 6 + 0, RED 5 = 3 + 2 (`WK-CD8_ds1_end_b`) |
| Dropshot CORAL COVE / THE DOME | partial (RED 3-1 / ~40 s) | | |
| Rocketball THE BOX | BLUE 6-3 | 9 / **7.4 s**: 15.8, **3.65, 3.96, 4.26**, 6.2, 7.4, 19.3, 9.2, 9.8 | **Yes:** BLUE 6 = 4 + 1 + OPPONENT ERRORS 1, RED 3 = 1 + 2 (`WK-CD8_37_box_sheet`) |

### Trials (2P, pads 0 + 1)

| Course | Read |
|---|---|
| FS1 First Flight | Side-by-side spawn, "0 of 2 HOME", panel fades when goats pass under it. Both home in 7 s (`WK-CD8_43_fs1_sheet`) |
| FS2 Super Shot | Panel bottom-left, full copy "FLY UP, THEN TAP X TO SUPER!". Cleared in 6 s. **Goats about 12-15 px tall** (`45_fs2_sheet`) |
| FS3 Sky Ladder | Panel left, full copy. Took several attempts: P1 got home with fly-till-low then a super. **P2 climbing straight up underneath P1 kept head-bonking off P1's underside and couldn't climb until offset sideways** (`48_fs3_sheet`). At the start the goats sit on the bottom edge with their tags clipped (`46_fs3_start_b`) |
| FS4 Fuel Run | Spawn and panel fine (`52b_fs4_intro`) |
| ORBIT 1-3 | Framing includes the planet. Courses 1-2 cleared fast. Copy is clear (`55_orbit1_sheet`, `61_orbit3_start`) |

---

## Findings

### CD8-01 [P2][S] THE ASCENT kills newcomers who fly up at GO: a lethal lid 480 px above the spawn deck, with nothing to show it

- **Evidence:**
  - `CD8_data/m1.json`, stage THE ASCENT: **P2 died at 1.09 s and P1 at 1.29 s, both `blast_edge: top`, uncredited**. These were
    the only two opening self-KOs in the match.
  - `levels/the_ascent.json`: `bounds.top` is -700, 480 px above the deck top (-220). Two of the five `player_spawn`s are on that
    deck (y -300).
  - In play (`WK-CD8_m1_c011_L9`) the top of the frame is just painted dusk sky above the deck. There is no lid, band or hazard
    edge.
- **Why it matters:**
  - FLIGHT SCHOOL course 1 teaches "HOLD A, FLY UP".
  - On this arena, doing exactly that from a deck spawn kills you in about a second, with an "OOPS!", before you have touched
    anyone.
  - The level is designed as a lethal lid (dual-blast). That is fine. The problem is that a lid the player can't see is not a
    hazard the player can learn.
- **Direction (level-designer + art-director):**
  - Make the lid visible: a ceiling band of hazard chevrons / storm clouds at y -700 that the camera always frames.
  - Or spawn humans on the lower tiers, or extend the spawn truce to cover a top ring-out.
  - Gate: 0 human top ring-outs in the first 2 s over a HumanSim batch on this arena.

### CD8-02 [P2][S] Name tags flicker above and below their goat (WK-220 jitter, confirmed in motion)

- **Evidence:**
  - `tools/out/wk/CD8_data/tagjit.py.txt` on the four recordings: side switches per tag-second were Brawl P1 tag 0.68, scrum 1.33,
    Dropshot 0.75 / 0.84 / 0.98 / 0.86.
  - 60-75 % of flips come within 1 s of the previous flip, which means they flip straight back.
  - Single-frame flip-flops: BILLY CPU is above at f730, below at f731, above at f732. As POGO passes, f757-763 flip three times
    in 0.2 s (`CD8_dropshot_beach/tagflip_strip.png`).
- **Why it matters:** the tag is how a couch finds its goat. In sports every tag hops about once a second, and a one-frame flip
  reads as a glitch (Pillar 5).
- **Direction (gameplay-programmer):**
  - Add a minimum dwell of about 0.3 s after ANY side change, not only on the return (`pip_tag_body_return_s` covers only the
    return).
  - Ignore body-avoid cost from a goat whose screen velocity will carry it past within that dwell.
  - Re-measure: under 0.4 switches per tag-second in sports, 0 flips under 6 frames apart.

### CD8-03 [P2][S] The FLIGHT SCHOOL crest is a Kirby look-alike, and ORBIT's crest is a hornless blob, not one of the Herd

- **Evidence:**
  - `WK-CD8_41_trials_select.png` (3x crop in the session): a round pink hornless creature with stubby arms, rosy cheeks and an
    open smile flies through a gold ring.
  - It is a near match for Nintendo's Kirby, and it is the crest a newcomer sees first in Trials.
  - The ORBIT card (`WK-CD8_54`) has a hornless blue blob.
  - Asset: `assets/ui/circuits/crest_trials_*.png`.
- **Why it matters:**
  - It is an IP-likeness risk on a Steam storefront-quality bar.
  - It is off-cast: the Herd is goats with horns and jetpacks, and every other card uses them.
- **Direction (art-director):** re-generate both crests with a Herd goat (horns and jetpack visible), using the same ring / planet
  composition and the style reference sheet. Check every crest for hornless blobs.

### CD8-04 [P2][S] A seated couch can't back out of a lobby without un-seating everyone (CC-4.3 / CC-4.7)

- **Evidence:**
  - After QUIT TO MENU from Dropshot, mode select restored focus to DROPSHOT, and one "right" wrapped to TRIALS (correct per
    CC-5.6 / CC-5.2, and an easy slip).
  - In the Trials lobby, with all three devices seated, **holding B on pad 0 un-joined P1 instead of going back**
    (`WK-CD8_32_holdB_back`).
  - The only way out was B on every player until the lobby was empty, then B. Mode select then showed **no seated strip: the herd
    was lost** (`WK-CD8_34`).
  - Code: `HerdLobby._on_back_press` arms the hold-exit only for a device with no slot (WK-82). The chip says "NOT JOINED? HOLD TO
    EXIT".
- **Why it matters:**
  - CC-4.3 says holding B for 1.0 s goes back one screen from any state.
  - CC-4.7 lists "hold-B out of the lobby" as a door that keeps seats.
  - A couch where every pad is joined has no un-joined device to do the hold, so "wrong mode, go back" costs everyone their seat
    and a re-join. That is exactly the complaint WK-203 / WK-193 fixed at the other doors.
- **Direction (ui-ux-designer -> gameplay-programmer):**
  - Let a seated device's hold arm the exit too. The press still un-readies, and only a hold past about 0.4 s turns into
    "exit, seats kept". WK-82's fear was a hold that ejects the lobby by accident, and a visible ring with a 1.0 s fill answers
    that.
  - Or add an explicit "B BACK (hold)" for seated players.
  - Either way, exiting must keep the seats per CC-4.7.

### CD8-05 [P3][—] Rocketball THE BOX: 3 of 9 goals came in the first 0.8 s after the gates opened (re-sighting for WK-201c)

- **Evidence:** `CD8_data/rb1.json` point lengths 3.65, 3.96 and 4.26 s against the 3.5 s gate (`WK-CD8_37_box_sheet`, "GOALS OPEN
  3.5 SECONDS AFTER KICK OFF").
- **Read:**
  - This is a couch match with HumanSim drivers, and its rate is far above WK-201's pooled ~4 % bot rate. CD7's THE BOWL was 4/11.
  - Two human-driven matches on two courts now say the same thing, so the "CD7 was a hot match" read is weaker.
- **Direction:** fold into **WK-201c**. Measure its bars on HumanSim-driven matches too, not only bot batches.

### CD8-06 [P3][—] SD duels: the SD showdown rarely appears, and half the forced SDs ended in a self-KO (watch)

- **Evidence:** `CD8_sd_forced`: 8 SDs, SD showdown 2/8, golden drops collected 0/2, ended by self 4/8 and credited 4/8. Details in
  watch item 1.
- **Read:**
  - This is bot behaviour (an L2 pair, the same seek limits WK-191's ruling accepted).
  - It is not an SD-path bug, and the duel is short. Keep ON.
- **Direction (qa):** in the next WK-206 batch, log SD end-by-self per bot level. If L3 pairs also self-KO out of more than a
  third of SDs, look at the Lv2 pre-damage plus recovery in the bot brain.

### CD8-07 [P2][S] The golden tank decides showdowns, and the authored spawner is usually much nearer one fighter (WK-189c follow-up)

- **Evidence:**
  - `CD8_data/m1.json` showdown records: holder won 3/3.
  - Spawn distances (d_a / d_b): 258 / 232, 176 / 894, 1750 / 324, 994 / 320, 746 / 696, and 236 / 1360.
  - Every pick was `spawner` (spawner 19-719 px from the midpoint, under the 900 px threshold), so the 189c fair point never ran.
  - Two of the three grabs came 0.03 s after the bubble went live: the near goat was already waiting on the telegraph.
- **Why it matters:** in a 1v1 the golden tank is the payoff. If it spawns 1,000 px nearer one goat, the showdown is decided by
  placement, not by flying.
- **Direction (game-designer -> gameplay-programmer):**
  - Pick the spawner that minimises |d_a - d_b| (ties to the nearer midpoint), and fall back to the fair-point synth when the best
    asymmetry is over about 300 px.
  - Bar: median |d_a - d_b| under 300 px, and holder-wins under 80 % over 20 or more showdowns.

### CD8-08 [P3][—] Human waits doubled in this match (watch, WK-190 accepted)

- **Evidence:**
  - Median human wait 9.8 s, against 5.2 s in CD7. Max 19.8 s.
  - Two-alive tails: BUMPER GAUNTLET 18.6 s (one drop popped uncollected, ended by a self-KO), FIRST HAMMER 14.5 s, HAMMER AND
    SWING 11.3 s.
- **Read:** n=13, and SCRAPWORKS hazards and bumpers make two survivors harder to finish. This is the format WK-190 accepted, but
  this match was at the bad end.
- **Direction:** include SCRAPWORKS in the next WK-206 / WK-190 batch and report the median wait per circuit.

### CD8-09 [P3][S] The crusher lane is a flat translucent red rectangle

- **Evidence:** `WK-CD8_11_rematch_intro.png` (crop in session). Between the striped crusher heads sits a plain dark-red rectangle
  (`Crusher.gd` `danger` rect, alpha 0.10-0.38) with a thin rail line, and the countdown digit sits on it. It reads like a debug
  rectangle (CLAUDE.md: "no debug rectangles").
- **Direction (art-director):** a textured hazard lane (chevrons, a faint piston shaft, or heat shimmer) with the same alpha ramp.

### CD8-10 [P3][S] Copy nits

- **CONTROLS** says "HOLD A TO FLY · EVERY BOUNCE REFUELS" (`WK-CD8_15_controls`). With WR, a wall pays once, and nothing explains
  the WK-48 sputter / super minimum. Suggest "BOUNCES REFUEL · LOW TANK? NO SUPER".
- The lobby's back chip, "NOT JOINED? HOLD TO EXIT", is puzzling to a seated player. It goes away with CD8-04.

### CD8-11 [P3][—] Trials: goats are still specks on tall courses, and co-op goats bonk on vertical courses (re-sighting for WK-210)

- **Evidence:**
  - Goats are about 12-15 px tall at 720p on FS2 and FS3 (`WK-CD8_45_fs2_sheet`, `47_fs3_sheet`).
  - FS3 start: the goats sit on the bottom edge with their tags clipped (`46_fs3_start_b`).
  - On Sky Ladder, P2 climbing straight up under P1 bounced off P1's underside again and again and couldn't climb until it moved
    sideways (`48_fs3_sheet`, my driver logs).
- **Direction:** fold into **WK-210** (zoom floor / goat-first framing). For co-op vertical courses, consider letting co-op goats
  pass through each other in Trials. Head-bounce is a versus mechanic, and in co-op it only gets in your friend's way.

---

## CD7 regressions check

| CD7 item | Status in CD8 | Evidence |
|---|---|---|
| CD7-01 THE BOWL gate-drop goals (WK-201) | Open as WK-201c. Re-sighted on THE BOX (CD8-05) | rb1.json |
| CD7-02 FLIGHT SCHOOL panel on the goat | **Fixed.** Panel docked clear, full copy, fades under goats | `43_fs1_sheet`, `45_fs2_sheet`, `47_fs3_sheet` |
| CD7-03 changing court re-locks everyone | **Fixed.** CHANGE COURT in 2 presses, CHANGE SETUP keeps READY | `24`, `28b`, `30_dome_sheet` |
| CD7-04 stacked "!" markers | **Fixed.** One merged "!" plus pips per target | `CD8_aimscrum/frame163`, `bang_strip.png` |
| CD7-05 Dropshot halves | Ruled "invade" (WK-205). Copy still says "SPIKE IT OVER THE NET" (WK-205b pending) | `23_beach_kick_sheet` |
| CD7-06 self-KO creep | 23 %, flat against 22 % | m1 |
| CD7-07 meadow movers / reef and dome tiles | Unchanged (WK-207) | `25_reef_sheet`, `30_dome_sheet` |
| CD7-09 confirming device not auto-joined | **Not reproduced.** Auto-join worked on every mode entry (5 of 5) | lobby logs |
| CD7-10 Trials speck goats | Open (WK-210). See CD8-11 | |
| CD7-11 B on title plays a back boop | Still `ui_back` with no screen change (WK-211) | SfxLog |
| CD6-08 Dropshot card sums | **Fixed** on both sports cards | `ds1_end_b`, `37_box_sheet` |
| CD6-09 QUIT TO MENU drops devices | **Fixed.** Seated strip shown, seats carried into Dropshot | `20`, `21` |

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** 100 % airborne. Boosting 20-33 % in Brawl, 74-76 % in Dropshot |
| Do distances require boost or super? | **Yes.** HIGH WIRE and HAY BALES gaps, SKY LADDER (super-only finish), ORBIT escape |
| Is the super the decisive kill? | **Yes.** 62 % of credited KOs |
| Constant motion, no camping? | **Yes.** No parking in any recording. The stillness is dead seats in long two-alive tails (CD8-08) |
| Looks and feels like the references in motion? | **Yes.** Duck Game's arena-a-stage rhythm, Smash's lobby and end screens, Rocket League courts |
| Would a first-time group want "one more round"? | **Yes.** REMATCH is one press, and changing the arena or court is two. The first-minute trap is THE ASCENT lid (CD8-01) |

## Producer re-rank suggestion (#13)

1. **CD8-04** (S, couch flow, same theme as WK-203).
2. **CD8-01** (S, level and art).
3. **CD8-07** (S, golden fairness).
4. **CD8-02** (S, tag dwell).
5. **CD8-03** (S, art regeneration; IP risk, so don't let it slide).
6. Fold CD8-05 into WK-201c, CD8-06 and CD8-08 into WK-206, and CD8-11 into WK-210.
7. CD8-09 and CD8-10 (P3).

**Closing note:** the build is a proper couch game now. Every door between screens behaves the way a Smash or Mario Kart player
expects. The remaining edges are fairness (golden placement, kickoff goals) and one invisible ceiling. Hands and ears are still the
unverified channels.
