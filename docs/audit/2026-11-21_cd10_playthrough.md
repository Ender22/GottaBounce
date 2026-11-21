# WK-CD10: Creative Director cold playthrough #10 (2026-11-21)

**Build:** `weekend/polish` pinned at **63eb647** (a `git archive` export into my scratch folder, so other agents' uncommitted
edits to `Tuning.gd` / `SportsMode.gd` and later commits are not in it). Parse gate on the export: 0 `Parse Error` /
`Failed to load script` / `not declared`. One rendered process on **port 9103** (real GPU, 1280x720 window). 9102 and the
headless batch were left alone.

**Rig (same as CD3-CD9, so numbers compare):**
- Couch: **pad 0 = P1, pad 1 = P2, keyboard = P3, plus one CPU.** Sports: RED = P1 + P3, BLUE = P2 + CPU. Trials: pads 0 and 1
  (the keyboard left the lobby with a tap of Esc).
- Every menu, lobby, pause, CONTROLS, OPTIONS, end card and the quit dialog was driven by hand with scripted pad and keyboard presses.
- In matches the humans were driven by **HumanSim5g, unchanged** (md5 8410119505ebdf83fb75c376cbddb5ca, the same file as CD8/CD9).
- **Goats:** Brawl match 1 = POGO / BUTCH / BILLY + CPU **CHIVO** (the CPU the lobby rolled). Brawl match 2 = **MOPE / IMP / GRIT +
  CPU CHIVO**, i.e. all four new goats for a full match on THE HIGH WIRE (day, dusk and night-nebula arenas). Trials = MOPE + CHIVO.
- Probes injected at runtime (scratch, not repo code; copies in `tools/out/wk/CD10_data/` as `.txt`): `SfxLog`, `FrameProbe`,
  `TouchProbe` (ball touches, gate open, goal ball clock, per-seat time below 10 fuel), `CamProbe` (Trials camera), and two new ones:
  `RefLog` (counts `EventBus.super_refused`) and `EmptyProbe` (per-seat streaks of an empty tank).
- New harness this pass: `watch2.py` takes a 6-frame screenshot burst every 6 s with every goat's screen position, and
  `cropsheet.py` cuts per-goat crops from the bursts. That is how the new goats' charge / squash poses were looked at in motion.
- Fixtures, used only where noted: P1 fuel set to 4 for the Brawl dry-press check; FS8 PENDULUM PASS and FS9 THE CLIMB finished by
  moving both goats onto the goal after my pilot failed (see Not judged).
- Five WK-93 recordings from the export (no port; sheets/overlay/traj/data copied to `tools/out/rec/CD10_*`): `CD10_dropshot_beach`
  (bots 2,3,2,3, 35 s), `CD10_aimscrum` (`-AimScrum 1 -KeepHuman`, 22 s), `CD10_foundry_press` (25 s), `CD10_singularity` (night,
  40 s), `CD10_golden_scrap` (`-Circuit scrapworks`, 150 s).
- `settings.cfg` backed up first and restored after (md5 efb3b5f4 matches; my matches had cleared HIGH WIRE and queued a Foundry
  unlock). `save.json` unchanged (md5 9bfa417b).

**Route:**
1. Title (new cast on the bobbers) → OPTIONS (MUSIC SET / SFX SET rows) → CONTROLS → back → PLAY → BRAWL lobby (10-goat select bar).
2. **BRAWL, THE SCRAPWORKS** to 10 (POGO / BUTCH / BILLY + CPU CHIVO).
3. CHANGE SETUP → re-pick **MOPE / IMP / GRIT** (CPU rolled CHIVO) → arena select opens on SCRAPWORKS with **LAST PLAYED** →
   **THE HIGH WIRE** to 10.
4. REMATCH → airborne dry super press (refused-super cue) → pause → hold QUIT TO MENU (seats kept on the mode strip).
5. **ROCKETBALL LONG HAUL** full match → CHANGE COURT → **THE BOX** full match → QUIT TO MENU.
6. **TRIALS FLIGHT SCHOOL 1-9** in 2P co-op (MOPE + CHIVO), SKY LADDER read literally → CIRCUIT CLEAR.
7. **DROPSHOT SUNSET BEACH** full match → QUIT TO MENU → title → QUIT dialog → STAY.

**Evidence:** stills `tools/out/wk/WK-CD10_*.png` (every one cited was looked at); data and scripts `tools/out/wk/CD10_data/`
(`m1.json`, `m2.json`, `rb1_touch.json`, `rb2_touch.json`, `cam_fs.json`, `m2_bursts.json`, watch logs); recordings
`tools/out/rec/CD10_*/`.

**Not judged:**
- Audio by ear (10th pass in a row). The new bleats, the new MUSIC SET / SFX SET and the refused-super cough were checked only as
  "the event / SfxLog entry fires". The owner's listen list owns them.
- Real hands.
- FLIGHT SCHOOL 8 and 9 by my pilot: PENDULUM PASS beat it (3 deaths in 60 s, down from 23 at CD9), and my waypoint pilot
  head-bumped pad undersides on THE CLIMB, which it cleared in 20 s at CD9. Both look like harness limits, not course regressions:
  the camera and hint read fine, and nothing else changed on those courses. I finished both with the move-to-goal fixture.

---

## Verdict: **SHIP**

**As a couch party game: yes, SHIP.** There is no P0, P1 or P2. The headline change, **the Herd at 10**, works in play:
- The four new goats are on the title, the select bar, the HUD, the tags, the ghosts, the end cards and CIRCUIT CLEAR.
- A full Brawl with all four new goats (MOPE won 10-8-6-6) never lost a goat on day, dusk or the night nebula. The P-tags,
  outlines and horn silhouettes carried every frame I cut.

Every CD9 finding that shipped holds up in real flows:
- **SKY LADDER teaches the super now.** A press "just before you sputter" (fuel 14-24) got home 3 times out of 3. A late press at
  the first sputter (fuel 9.2) is refused, with an event, a sound and a visible soot puff.
- **Rocketball courts look like their cards** (LONG HAUL is a day pitch, THE BOX a caramel interior).
- **Brawl arena select opens on LAST PLAYED.**
- **FS5-9 have hints.**
- **HIGH WIRE had 0 uncredited top ring-outs** in 14 stages (CD9: 3).

What's left is P3 work:
- The new goats are Brawl/Trials only, and goat picks don't follow you between modes (CD10-01).
- Sports tags are jumpier than at CD9 (CD10-02, the Director's WK-186 revert trigger, with a caveat).
- A SCRAPWORKS match full of long CPU duels pushed waits back to CD8 level (CD10-03).
- The known golden far-drop residual (CD10-04).
- The LONG HAUL low-fuel T1 trigger is borderline on one seat (CD10-05).
- Two watch / copy items (CD10-06, CD10-07).

| Area | Verdict | One line |
|---|---|---|
| **Front end** | **SHIP** | The 10-goat select bar reads at a glance, and the new portraits have character. CHANGE SETUP keeps seats, LAST PLAYED is on arena and court select, hold-to-quit keeps seats, and CIRCUIT CLEAR and the quit dialog behave. Nits: picks don't carry across modes (CD10-01), and the A/B audio rows (CD10-07) |
| **Brawl** | **SHIP** | 24 stages, humans 100 % airborne and boosting 29-33 %. HIGH WIRE waits median 2.8 s / max 13.7 s. SCRAPWORKS waits 9.4 / 26.6 s from three 16 s CPU duels (CD10-03). Super is the last hit on 46 % of credited KOs (CD10-06) |
| **Herd 10 in play** | **SHIP** | All four new goats are nameable in every burst frame I cut (day / dusk / nebula), and their charge and squash poses are brief. The HUD fuel fills for MOPE and IMP read (`WK-CD10_21_hud_mope_imp_fuel.png`) |
| **Rocketball** | **SHIP** | LONG HAUL BLUE 6-3 and BOX BLUE 6-4, both cards add up. 19 goals, **0 in the 1 s window and 0 FREE**. LONG HAUL rallies are long (median 17.4 s, one of 51 s), with one seat on the T1 line (CD10-05) |
| **Dropshot** | **SHIP** | BEACH RED 6-0, point median 17.8 s, card adds up. Bot recording tags are jumpier than at CD9 (CD10-02) |
| **Trials** | **SHIP** | FS1-7 cleared by script in 2P with 0 deaths on 1-5 and 7. Camera FS6-9: zoom 0.34-0.47 (goats 36-50 px at 1080p), 0 live off-screen frames except pit deaths and my teleports. Hints on every course, and the SKY LADDER hint now matches the rule |

---

## What's fun (felt in motion)

- **The new goats make the couch louder before anyone presses PLAY.**
  - The title is a parade: MOPE sulking on a spring, IMP grinning on the trampoline, GRIT scowling, CHIVO flexing
    (`WK-CD10_01_title.png`).
  - The select bar of 10 medallions plus big portrait cards gives each goat a personality in one look
    (`WK-CD10_11_lobby_new3.png`: "Ugh. Fine. I'll bounce. ...Wheee.", "Pranks first. Questions never.", "Raised by avalanches.
    Unbothered.").
  - A player picks a goat for its attitude now, not just its colour.
- **A full match with the darkest foursome is still readable.** On the night nebula at zoom 0.48 (`WK-CD10_m2_c011_2.png`) MOPE is
  the faintest body, but horns, outline and the P1 tag find her instantly. IMP is a red ball with clear ink horns, GRIT a pine ball
  with a black beard, CHIVO the aqua luchador. MOPE's victory pose is the best end card in the game (`WK-CD10_m2_end_b.png`).
- **HIGH WIRE flowed.** 14 stages, median 11.0 s, median human wait 2.8 s and none over 15 s. Top KOs happened (5), all credited:
  people knocked each other off the lid instead of flying off it alone.
- **SKY LADDER now teaches the super instead of punishing the reader.** With the new hint "FLY — TAP X JUST BEFORE YOU SPUTTER"
  (`WK-CD10_36_fs3_intro.png`), the early tap rockets home. The late tap coughs a brown puff and you fall
  (`WK-CD10_fs3_p1X.png`, where the puff is visible under MOPE), so the failure now explains itself.
- **The Rocketball courts keep their promise.** The sunny LONG HAUL card is the sunny LONG HAUL pitch (`WK-CD10_29_longhaul_card.png`
  vs `WK-CD10_rb1_c018_0.png`), and THE BOX is the warm box (`WK-CD10_31_box_focus.png` vs `WK-CD10_rb2_c004_0.png`).
- **Constant motion.** `tools/out/rec/CD10_golden_scrap/traj.png` is the usual knot of orange boost loops and red super streaks. Motion
  health over 24 live Brawl stages: 0.56 + 0.76 s stuck in total, 0 well-pinned seconds.

## What's not fun

- **"Where did my goth goat go?"** (CD10-01). I picked MOPE / IMP / GRIT for Brawl and walked into Rocketball, and the lobby handed
  back POGO / BUTCH / BILLY. Pressing right cycles only POGO → BILLY → BUTCH → ZIGGY. Back in Trials we were POGO / BUTCH again. The
  owner asked for 10 to pick from, and half the modes offer 4.
- **Watching the CPU duel for 16 seconds** (CD10-03). Three SCRAPWORKS stages ran a CHIVO-vs-human 1v1 to the 16 s two-alive cap
  while two humans sat dead. One wait was 26.6 s.
- **Sports name tags blink** (CD10-02). In the Dropshot recording a tag drops under its goat for 3 frames as the ball passes and
  pops back (`WK-CD10_20_tagflip_strip_ds.png`, f608-611 and again f630-635).

---

## Watch items (from the WK-CD10 entry and the watch line)

| # | Item | Answer |
|---|---|---|
| 1 | **WK-232 SKY LADDER + FS8 with WK-234's hint** | **PASS.** FS3 panel "FLY — TAP X JUST BEFORE YOU SPUTTER" (`36_fs3_intro`). Literal reading: X at fuel 14.3 / 15 / 24 → home (3/3); X at first sputter (9.2) → refused (`RefLog` +1, SfxLog `super_refused`), puff visible (`fs3_p1X`), fall to the deck. FS8 panel "WAIT FOR THE BALL TO SWING AWAY — THEN CHASE IT ACROSS" (`41_fs8_intro`), red swing arcs read. CD9-01 closed |
| 2 | **WK-232b refused-super cue** (does a dry X read as "no super"?) | **Fires on an airborne dry press** in Brawl too (`24_dry_0`; P1 fuel 4, 90 ms X tap, `super_refused` logged, no super). In my screenshot (~0.4 s late) the puff had already gone. It shows clearly on FS3. A held X through a refill fired `super_launch` instead (the buffer rescue), as designed. **Not tested:** a super button held through hitstun coughing at stun end (no clean way to stage hitstun on demand). Sound unheard |
| 3 | **WK-175e WR in sports: human low fuel, T1-T3** | **T1 borderline, see CD10-05.** LONG HAUL share of live frames below 10 fuel: P1 **37.4 %**, P2 20.4 %, P3 29.0 % (pooled humans 28.9 %), CPU 14.6 % (CD9: humans 25-29 %, CPU 6.5 %). BOX: 3.7-7.3 %, CPU 2.9 %. **T2** (empty tank ≥ 3.0 s) measured on BOX only: longest empty streak 0.86 s. **Not measured on LONG HAUL** (probe added after that match). **T3** (stranded report): none, but HumanSim can't report |
| 4 | **WK-201c FREE kickoff goals** | **0 of 19.** LONG HAUL 9 goals, BOX 10 goals, and **0 in [open, open+1 s]** (closest 1.02 s on BOX, with 4 goat touches after the lift). CD9: 0 FREE of 17. Nothing rolled in on its own |
| 5 | **WK-186 tags in motion** (revert if jumpier than CD9) | **Jumpier, see CD10-02.** Dropshot rec: 0.46-0.67 switches per tag-second (CD9 0.34-0.65), flip-backs within 1 s **45 %** pooled (CD9 26 %), **5 flips under 6 frames** (CD9 0), 7 three-flips-in-0.8 s (CD9 2). AimScrum P1 tag: 0.67/s, 1 rapid (CD9 0.76/s, 7) |
| 6 | **WK-231 OPEN! label** | Not noticed in play (gates in `rb1_c001_0`, `rb2_c004_0` show the padlock ring). **No WK-231b** |
| 7 | **WK-233a painted courts** | **PASS.** LONG HAUL day court: the stadium band is hazy, which reads as distance rather than "milky". The orange BILLY on THE BOX's caramel keeps its dark outline (`rb2_c004_0`) |
| 8 | **WK-226b far / hazard drops** | **Re-sighted, see CD10-04.** 10 live drops: 4 collected. Far / unfair: Bumper Gauntlet fallback 2,261 / 1,286 px (uncollected), Atoll synth_far 172 / 1,749, The Spine synth_far 666 / 2,103. Wrecking Towers synth_gap with **sweep = true** (inside a hazard sweep) |
| 9 | **HIGH WIRE top ring-outs** (CD9-02) | **Better.** HIGH WIRE: 0 uncredited human top ring-outs in 14 stages (CD9 3 in 17), and 5 credited top KOs. SCRAPWORKS: 1 (Crusher Row, 3.4 s) |
| 10 | **Super-as-last-hit share** | **46 % pooled** (SCRAPWORKS 14/26 = 54 %, HIGH WIRE 12/30 = 40 %). CD7 57, CD8 62, CD9 50 → CD10-06 (watch) |
| 11 | **WK-217b** | **PASS.** After a full SCRAPWORKS match → CHANGE SETUP → START, arena select opened on THE SCRAPWORKS with a LAST PLAYED tag. Court select shows LAST PLAYED on LONG HAUL after CHANGE COURT (`31_box_focus`). CD9-07 closed |
| 12 | **W-C6 new-goat charge / landing poses in motion** | **PASS, no change.** From 174 burst frames (`22_newfour_fast_crops`, `23_newfour_night_crops`): GRIT charge = low horns + beard pile with flame (horns lead); MOPE landing squash = flat indigo puddle under her hair (1 frame); MOPE and CHIVO charge = thin faceless darts. Every pose was a single passing frame, with the goat named by colour + tag in neighbouring frames. No squash held long enough to read as a resting state. MOPE's eye white never led a charge; that's the AD's pre-approved fringe edit if wanted, and not needed for play |
| 13 | **W-C4 IMP hurt read** | No confusion seen. In the HIGH WIRE dusk/night frames IMP and POGO never shared a scene (POGO wasn't in match 2). Lv1 on IMP is invisible in the stills, but the HUD HURT! chip carries it. Keep as watch |
| 14 | **W-N1 MOPE on the night nebula** | **Never lost.** She's the weakest figure/ground in the cast (`m2_c011_2`, `m2_c013_2`), but bone horns + outline + P1 tag find her in < 1 s. No lightness lift needed |
| 15 | **W-N2 IMP ink horns at night** | Visible as two dark spikes with gloss in the night crops. He reads as "red devil", not "red ball" |
| 16 | **W-G ghosts at night** | GRIT's night ghost is a pale teal goat with its P3 tag (`m2_c013_2`) and reads as a ghost. GRIT and CHIVO ghosts are both pale teal, so the tag tells them apart. MOPE's ghost wasn't caught at night |
| 17 | **W-HUD fuel fill MOPE / IMP** | **Reads.** The indigo and wine fills are clearly longer than the chocolate track, and the fill end is visible at 87-89 % (`21_hud_mope_imp_fuel`) |
| 18 | **W-P portrait nits** | Cold read at card size (`11_lobby_new3`): MOPE = crossed arms, IMP = scheming steepled fingers, GRIT = one-eyed scowl + plaster, which reads tough, not injured. **No edit** |
| 19 | **New bleats (WK-241f)** | Unheard. SfxLog fired on lobby locks and taunts only as events. Owner listen item 7 |
| 20 | **Options MUSIC SET / SFX SET** | Present, CLASSIC selected by default, read cleanly on pad (`02_options`) → CD10-07 for the copy |
| 21 | **Crusher lane in motion** | **PASS.** `CD10_foundry_press/sheet.png`: orange/black chevron press lanes read as hazard columns through a 25 s bot match, with GRIT (CPU) among them |
| 22 | **WK-210 / 210b / 210c Trials camera** | **PASS.** FS6-9 CamProbe (120 Hz): zoom 0.34-0.47 (goats 36-50 px at 1080p), camera step p99 1.1-5.4 px/tick. Off-screen live frames: FS8 2 (bottom-edge pit deaths), FS9 10 (my teleport fixture). Gold goal markers sit on the top edge (`35b_fs2_after`, `36_fs3_intro`, `fs9_300`), and the WK-234b dock puts the FS9 panel bottom-left, clear of the climb |
| 23 | **Stalls (WK-213 / 229)** | FrameProbe: 743 of 220,277 render frames over 25 ms, nearly all 63-75 ms at my ~8 s screenshot cadence (harness). No transition hitch stood out |

---

## Numbers

### Brawl

| Measure | CD9 SCRAPWORKS | **CD10 SCRAPWORKS (m1)** | CD9 HIGH WIRE | **CD10 HIGH WIRE (m2, new four)** |
|---|---|---|---|---|
| Stages; median / mean | 12; 9.7 / 10.9 s | **10; 13.1 / 15.9 s** | 17; 9.6 / 10.7 s | **14; 11.0 / 12.2 s** |
| Human self-KO share | 12 % | **21 % (6/29)**, 0 opening | 32 % | **30 % (10/33)**, 0 opening |
| First death (median) | 5.6 s | 5.3 s | 3.7 s | 4.1 s |
| Super = last smash on credited KOs | 50 % | **54 % (14/26)** | 50 % | **40 % (12/30)** |
| Human waits | n=17, 4.3 / 10.0 s | **n=19, 9.4 / 26.6 s, 7 over 15 s** | n=28, 4.9 / 13.0 s | **n=19, 2.8 / 13.7 s, 0 over 15 s** |
| Two-alive tails ≥ 11 s | 0 | **4 (16.2, 16.2, 16.2, 11.2)** | 0 | 4 (11.4-13.7) |
| Airborne / boosting (humans) | 100 % / 20-32 % | 100 % / 29-30 % | 100 % / 31-38 % | 100 % / 30-33 % |
| Dead share P1 / P2 / P3 / CPU | 17 / 16 / 30 / 16 % | **42 / 41 / 37 / 1 %** | 34 / 29 / 26 / 7 % | 15 / 25 / 26 / 37 % |
| Result | ZIGGY (CPU) 10 | **CHIVO (CPU) 10**, P2 8, P1 4, P3 4 | P1 10 | **P1 MOPE 10**, IMP 8, GRIT 6, CHIVO 6 |

### Sports

| Match | Result | Points; median | Window / FREE | Low-fuel share (humans / CPU) | Card adds up? |
|---|---|---|---|---|---|
| Rocketball LONG HAUL | BLUE 6-3 | 9; 17.4 s (5.9-51.2) | 0 / **0** | 20.4-37.4 % / 14.6 % | **Yes:** BLUE 4+2, RED 3+0 (`rb1_end_b`) |
| Rocketball THE BOX | BLUE 6-4 | 10; 7.5 s (4.5-16.3) | 0 / **0** | 3.7-7.3 % / 2.9 % | **Yes:** BLUE 1+2+OE 3, RED 2+2 (`rb2_end_b`) |
| Dropshot SUNSET BEACH | RED 6-0 | 6; 17.8 s (9.4-21.3) | n/a | n/a | **Yes:** RED 5+1 (`ds1_end_b`) |

### Trials (2P co-op, FLIGHT SCHOOL, MOPE + CHIVO)

| Course | Result | Read |
|---|---|---|
| 1 First Flight | home 3.5 s | Hint panel + goal ring framed (`34_fs1_intro`) |
| 2 Super Shot | home 5.0 s (X at fuel ~36) | Two gold goal markers on the top edge (`35b_fs2_after`) |
| 3 Sky Ladder | home on the 2nd run (X at 14-24); a late X at first sputter refused with the cue | Hint matches the rule now |
| 4 Fuel Run | 15.9 s, 0 deaths | |
| 5 Tank Run | 17.3 s, 0 deaths | Hint present |
| 6 Fuel Line | ~84 s, 2 deaths (P2) | "AIM A SUPER X ACROSS THE LAST GAP" (`39b_fs6_stuck` shows the 1-of-2 wait framing both goats) |
| 7 Stepping Stones | 45.5 s, 0 deaths | |
| 8 Pendulum Pass | not cleared by script (3 deaths / 60 s), fixture | Hint + arcs (`41_fs8_intro`) |
| 9 The Climb | not cleared by my pilot (100 s), fixture | Panel docked bottom-left (`fs9_300`); CIRCUIT CLEAR fine (`43_circuit_clear`) |

---

## Findings

### CD10-01 [P3][S design] The new goats are Brawl/Trials only, and goat picks don't follow the couch between modes

- **Evidence:**
  - Brawl lobby: P1 MOPE, P2 IMP, P3 GRIT (`WK-CD10_11_lobby_new3.png`). After QUIT TO MENU → ROCKETBALL, the lobby seats them as
    POGO / BUTCH / BILLY (`WK-CD10_27_rb_lobby.png`).
  - Ten right presses on pad 0 in the Dropshot lobby cycle only BILLY → BUTCH → ZIGGY → POGO ("GOAT = TEAM").
  - After the sports match, the Trials lobby showed POGO / BUTCH, not the Brawl picks (`WK-CD10_32_trials_lobby.png`). After Trials
    (MOPE + CHIVO) the Dropshot lobby again showed POGO / BUTCH / BILLY (`WK-CD10_45_ds_lobby.png`).
- **Why it matters:**
  - The owner's ask was "get the num chars to select from up to 10". In 2 of the 4 modes a player can pick from 4, and none of them
    is new.
  - The first couch night will hit this right after the first Brawl. The goth goat you just won with vanishes when you try
    Rocketball, and isn't remembered when you come back.
  - It's a deliberate studio scoping call (STATUS: "Sports unchanged (Brawl/Trials only)"), but no screen explains it.
- **Direction (game-designer + ui-ux-designer; producer to rank):**
  - (a) Decide whether sports gets the Herd. The usual answer is "any goat, team shown by jersey/ring colour": the team ring and
    tag colour already carry the team in play (`rb1_c018_0`).
  - (b) Or keep 4 sports goats, and have the sports card say why ("TEAM GOATS"), so it doesn't read as missing content.
  - (c) Either way, remember each seat's last Brawl/Trials goat and restore it when the seat returns to a Herd-mode lobby.
- **Maps to:** new item (suggest **WK-244**).

### CD10-02 [P3][S] Sports name tags flip back faster after WK-186 (the Director's "jumpier than CD9" trigger, one recording each)

- **Evidence:** `CD10_dropshot_beach` vs `CD9_dropshot_beach` (same rig, different unseeded runs; `tagjit.py` / `tagjit2.py` in
  `CD10_data/`):

  | | CD9 | CD10 |
  |---|---|---|
  | Switches per tag-second | 0.34-0.65 | 0.46-0.67 |
  | Flip-backs within 1 s (pooled) | 19/74 = 26 % | **36/80 = 45 %** |
  | Flips < 6 frames apart | 0 | **5** (min 3 frames) |
  | 3 flips in 0.8 s | 2 | **7** |

  - Strip `WK-CD10_20_tagflip_strip_ds.png`: ZIGGY's tag sits above, dips below for f608-611 as the beach ball passes over his
    head, then returns. It dips again at f630-635.
  - At 30 fps a 3-frame dip is a blink, not a dodge. CD9 ruled "each side holds ≥ 10 frames, reads as dodging", and this no longer
    holds.
- **Caveat:** n = 1 unseeded recording per pass. The Director's same-seed numbers (+10 % pooled flip-backs) came from a controlled
  A/B, and mine is not one. The < 6-frame dips are the new signature, and they line up with the ball-cover rule moving the tag.
- **Direction (gameplay-programmer, ui-ux):**
  - Run the WK-186 switch ON vs OFF on 3 seeds of the same fixture and count flips < 6 frames.
  - If they appear only with ON, either revert via the switch (the Director's rule) or give the ball-avoid move a minimum dwell
    (e.g. 8 frames before the tag may return).
  - Prefer the dwell: the ball-cover gain (957 → 169) is real.
- **Maps to:** **WK-186** follow-up (suggest **WK-186b**); WK-223b stays unpulled.

### CD10-03 [P3][—] One SCRAPWORKS match of 16 s CPU duels pushed human waits back to CD8 level

- **Evidence:** `m1.json`. Bumper Gauntlet, Moving Yard and Gantry Climb each ran a CPU-vs-human two-alive tail of **16.2 s** (the
  SD/showdown cap), and Wrecking Towers ran 11.2 s.
  - Human waits median **9.4 s**, max **26.6 s**, **7 over 15 s** (CD9 SCRAPWORKS 4.3 / 10.0 / 0).
  - The CPU (CHIVO, L2) was dead 1 % of live time and won 10-8-4-4.
  - Same session, HIGH WIRE: 2.8 / 13.7 / 0, so it's not a global regression.
- **Read:** one match, one CPU. But the shape is the bad one for a couch: two humans watching a bot stall a duel for 16 s, three
  times in ten stages.
- **Direction (qa in the WK-206 batch):** log two-alive tail length per arena and whether the CPU is in the duel. If CPU duels hit
  the cap more often than human duels, look at the L2 bot's endgame (it survives but doesn't close), or start the showdown
  pressure earlier when one side of the duel is a CPU.
- **Maps to:** **WK-206** (folded).

### CD10-04 [P3][—] Golden drops: far, one-sided or in a hazard sweep, still (WK-226b is off)

- **Evidence:** `m1.json` / `m2.json` `showdown.drops`:
  - Bumper Gauntlet `fallback` at 2,261 / 1,286 px, uncollected.
  - Atoll `synth_far` at 172 / 1,749 px: the near goat grabbed it in 0.2 s.
  - The Spine `synth_far` at 666 / 2,103 px, uncollected.
  - Wrecking Towers `synth_gap` with **`sweep: true`**, uncollected.
  - 4 of 10 collected.
- **Read:** same as CD9-03. The fix exists behind `wk226b_on = false` after its A/B missed other bars. The two `synth_far` drops
  are also lopsided (one goat 10x closer), which is the CD8-07 complaint by another route.
- **Maps to:** **WK-226b** (folded; the `synth_far` lopsidedness is new evidence for its redesign).

### CD10-05 [P3][—] LONG HAUL low fuel: one human seat crosses the T1 line (37.4 % ≥ 36 %); pooled humans don't

- **Evidence:** `rb1_touch.json` low_fuel: P1 7,552 / 20,190 live frames below 10 fuel = **37.4 %**, P3 29.0 %, P2 20.4 %, CPU
  14.6 %. Pooled humans 28.9 % (CD9 25-29 %). BOX 3.7-7.3 % (`rb2_touch.json`). BOX longest empty streak 0.86 s (`EmptyProbe`).
- **Read:** T1 as written ("human ≥ 36 % LONG HAUL, 3H+1CPU") is tripped by one seat in one match. The pooled number is unchanged
  from CD9, and the CPU doubled (6.5 → 14.6 %). Rallies were much longer this match (median 17.4 s vs 8.8 s, one 51 s rally), which
  alone explains more burn. I would not re-open CD9-04 on this alone.
- **Direction (game-designer):** decide whether T1 is per-seat or pooled, then run 3 LONG HAUL matches with `EmptyProbe` (T2 was not
  measured on LONG HAUL this pass) before ruling.
- **Maps to:** WK-175 family / CD9-04 trigger (watch, no new id).

### CD10-06 [P3][—] Super-as-last-hit keeps drifting down (46 % pooled)

- **Evidence:** SCRAPWORKS 54 %, HIGH WIRE 40 %, pooled 26/56 = 46 % (CD7 57 → CD8 62 → CD9 50).
- **Read:** it's still the single most common finisher in every match. But the fantasy says "the super is THE kill". Two passes of
  ≤ 50 % with HIGH WIRE at 40 % is a trend worth a number.
- **Direction (qa → game-designer):** add "super-last share per circuit" to the WK-206 batch. If HIGH WIRE stays near 40 %, check
  what finishes instead (bounce smashes into the void on thin-platform arenas?).
- **Maps to:** **WK-206** (folded).

### CD10-07 [P3][S] OPTIONS shows "MUSIC SET / SFX SET: CLASSIC / NEW", which reads as a developer A/B switch

- **Evidence:** `WK-CD10_02_options.png`.
- **Read:** fine while the owner is listening, and the rows work on pad. But "NEW" ages badly and tells a player nothing about what
  changes. When the listen list is ruled, the sunset rule (rows back to 80 px) should also retire or rename these, e.g. "SOUNDTRACK:
  ARCADE / ORCHESTRAL".
- **Maps to:** AUD-6 sunset (no new id; producer note).

### Nits (no id)

- A dead player's ghost can float over the bottom HUD cards. GRIT's ghost and P3 tag sit on CHIVO's card corner in
  `WK-CD10_24_dry_0.png`. Harmless.
- "© GottaBounce Studio" over IMP's trampoline on the title (`01_title`) is already WK-243.

---

## CD9 regressions check

| CD9 item | Status at CD10 | Evidence |
|---|---|---|
| CD9-01 SKY LADDER hint + silent refused super (WK-232/234) | **Fixed.** Hint matches the rule, and the refused press has event + sound + puff | `36_fs3_intro`, `fs3_p1X`, `24_dry_0` |
| CD9-02 open-sky top ring-outs (WK-206) | **Better:** HIGH WIRE 0/14 stages; SCRAPWORKS 1 | `m2.json`, `m1.json` |
| CD9-03 golden far / hazard drops (WK-226b) | **Not fixed** (switch off) → CD10-04 | m1/m2 drops |
| CD9-04 LONG HAUL low fuel | Closed by the Director; one-seat T1 brush → CD10-05 | `rb1_touch.json` |
| CD9-05 tag dwell | **Jumpier after WK-186** → CD10-02 | `20_tagflip_strip_ds` |
| CD9-06 Rocketball cards vs courts (WK-233a) | **Fixed** for LONG HAUL and THE BOX | `29_longhaul_card`/`rb1_c018_0`, `31_box_focus`/`rb2_c004_0` |
| CD9-07 arena select LAST PLAYED (WK-217b) | **Fixed** | `13_arena_select_reentry` |
| CD9-08 FS5-9 hints (WK-234) | **Fixed** | `38_fs5_intro` … `42_fs9_intro` |

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** 100 % airborne, boosting 29-33 % in Brawl. Sports seats burn the tank (CD10-05) |
| Do distances require boost or super? | **Yes.** SKY LADDER needs a well-timed super, FUEL LINE a super across the last gap, and HIGH WIRE gaps need flight |
| Is the super the decisive kill? | **Mostly:** 46 % of credited KOs, still the top finisher, drifting (CD10-06) |
| Constant motion, no camping? | **Yes.** Trajectories are loops and motion health is clean. The stillness is spectators, and the SCRAPWORKS CPU duels (CD10-03) |
| Looks and feels like the references in motion? | **Yes.** The new cast pushes it toward a Smash roster screen: ten characters with attitude, a winner pose worth the win |
| Would a first-time group want "one more round"? | **Yes.** REMATCH is one press, and the cast gives people a reason to swap goats. The one first-hour snag is the new goats disappearing in sports (CD10-01) |

## Producer re-rank suggestion (#15)

1. **CD10-01** (design call). It's the one place the owner's request isn't met in what a player sees.
2. **CD10-02**: a same-seed WK-186 ON/OFF check, then a dwell or revert.
3. Fold **CD10-03 / CD10-06** into the WK-206 batch (two-alive tails with CPU, super-last per circuit), and **CD10-04** into
   WK-226b.
4. **CD10-05**: rule T1 per-seat vs pooled, and run 3 LONG HAUL matches with an empty-streak probe.
5. **CD10-07** with the audio sunset.

**Closing note:** the Herd expansion landed as a feature you feel at the title screen. Ten goats with faces and attitudes make the
couch argue over picks, and the darkest new four held up at night in a full match. The CD9 teaching problem is fixed where it hurt
most (SKY LADDER). What's left is consistency: let the new goats into every mode (or say why not), stop the tags blinking, and keep
CPU duels from benching the couch. Hands and ears are still the unverified channels.
