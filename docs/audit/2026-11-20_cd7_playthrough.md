# WK-CD7: Creative Director cold playthrough #7 (2026-11-20)

**Build:** the `weekend/polish` working tree as it stood at **8b8c055** (19:30, after WK-199/200), launched rendered at 19:31 and
played in one process (Godot does not hot-reload, so the whole rendered session is that tree). The tree carried another agent's
uncommitted WK-189 WIP (`Tuning.gd`, `InputBot.gd`, `ShowdownDirector.gd`). I switched it off with `GB_WK189=0` (both WK-189 switches
false = the WK-169 behaviour byte for byte), so what I judged is 8b8c055. **Not judged:** WK-189 (49c427a, committed 19:39), WK-191 SD
showdown ON (09bde97, 20:01) and WK-196 sports kickoff tracking (f3dbf9d, 20:08), all of which landed while I played.

**Rig:**
- **Real GPU** (AMD RX 6700S, Vulkan), port 9102, window 1280x720 for the flow (screenshots are 2/3 of design scale), then a
  1920x1080 relaunch for the frame-time sample. First pass since CD4 that is not software-rendered.
- Couch group for Brawl: **pad 0 = P1 ZIGGY, pad 1 = P2 BILLY, keyboard = P3 PUFF, + CPU BUTCH L2**. Sports: **RED = P1 pad 0 POGO
  + P3 keyboard BILLY; BLUE = P2 pad 1 BUTCH + ZIGGY CPU L2**.
- Humans were driven by **HumanSim5g** (unchanged from CD6), so the numbers compare with CD3-CD6. I drove the menus, pause, Options,
  CONTROLS, quit dialogs, a Brawl stage opening and the Trials courses with scripted pad input myself.
- Two WK-93 recordings, made with no port bound: `CD7_brawl_wrecking` (WRECKING YARD, bots 2,2,3,3, 25 s) and `CD7_dropshot_reef`
  (CORAL COVE, bots 2,3,2,3, 30 s).
- Audio measured with `tools/out/wk/WK-79a_scripts/measure_run.py`. Nobody listened to it.
- `settings.cfg` was backed up first. The diff afterwards was exactly my matches (stats counters), so I restored it (md5 c89fc832
  matches the original). `save.json` was unchanged.

**Route:** Title (pad nav, B) → mode select → BRAWL lobby (pad 0 auto-joined, pad 1 + keyboard joined, browse, Y random, lock) →
MEADOW MILE → my own hand-played opening, then HumanSim → full match to 10 → REMATCH → 8 stages → pause (pad 1 presses ignored) →
OPTIONS → CONTROLS → back → resume → pause → hold QUIT TO MENU → **DROPSHOT** (rejoin) → SUNSET BEACH full match → CHANGE SETUP →
CORAL COVE → keyboard pause → CHANGE SETUP → THE DOME → QUIT TO MENU → TRIALS → **FLIGHT SCHOOL** (all 9 courses, see Trials) →
**ROCKETBALL** → THE BOWL full match → B, B → title → QUIT dialog → STAY. Then a 1080p relaunch for frame times.

**Evidence:**
- Screenshots `tools/out/wk/WK-CD7_*.png`. Every one cited here was looked at.
- Recordings `tools/out/rec/CD7_brawl_wrecking/` and `tools/out/rec/CD7_dropshot_reef/`: sheet, overlay, traj, aim report, data.json,
  audio.wav, plus `tail.png` (Dropshot frames 520-1030). Raw frames are deleted. I read frames 140, 146 and 673 at full size first.
- Data `tools/out/wk/CD7_data/`: m1/m2/ds1/rb1 json, watcher logs, and every harness script as `.txt`.

**Not judged:** audio by ear (7th pass in a row); real hands.

---

## Verdict: **SHIP**

**Is this a fun, conventional couch party game? Yes. Would I ship it? Yes: SHIP.** No P0 and no P1. Three P2s are worth doing before
anyone calls it finished. Each is small.

| Area | Verdict | One line |
|---|---|---|
| **Front end** | **SHIP** | Title → mode → per-device lobby → arena → fight took 5 presses solo, +2 per friend. Pause ownership, hold-to-quit, the quit dialog (STAY default) and device-aware glyphs all behaved. The gap is changing court after a match (CD7-03) |
| **Brawl** | **SHIP** | 20 stages on 19 different arenas. Living humans were airborne 100 % of the time and boosting 25-35 %. The super landed the last hit on 57 % of KOs. Self-KOs crept up (CD7-06, watch) |
| **Dropshot** | **SHIP** | Still the most kinetic mode (human boost 78-80 %). **CD6-06 and CD6-07 are fixed:** the courts look like their cards and the median rally is 13.6 s. The net doesn't split the court for humans (CD7-05) |
| **Rocketball** | **FIX** (one court) | THE BOWL: 4 of 11 goals came within 0.6 s of the gates opening, and 3 were own goals, including the match winner (CD7-01) |
| **Trials** | **SHIP**, one FIX | FLIGHT SCHOOL teaches flying and the super well. On course 3 the objective panel covers the goat at spawn and its sentence is cut off (CD7-02) |
| **Perf (real GPU)** | **SHIP** | 1080p Brawl combat locked at 120 fps (p99 8.33 ms), with one 64 ms hitch in 56 s |

**Biggest remaining problem:** none of the remaining problems is structural. The worst is **CD7-01**. On one court the 3.5 s
kickoff gate turns into a coin-flip goal, which is the exact thing WK-131 removed on CENTER PITCH. It is a per-court balance gap that
the CD5-03 watch line predicted. It is not a design failure.

---

## What's fun (what I felt in motion)

- **The opening of a Brawl stage is the game at its best.** In my own hand-played opening on Grassy Expanse, holding A with the stick
  up-right sends the goat across the void in one committed arc. The super is the move you want to press: hold X, a cream wind-up
  ring, release, and you streak across the screen (`WK-CD7_11_hand_boost_a`, `12_hand_superaim`, `13_hand_superfly`). I missed, the
  game showed me I missed, and I wanted to go again.
- **Motion is constant and varied.** WRECKING YARD (`CD7_brawl_wrecking/traj.png`) is boost loops, real cross-gap flights, 12 supers
  and 9 wrecking-ball smashes in 22 s. Nobody parks. Deaths come off the left wall and the bottom, not from loitering.
- **The arena deck works.** Two matches played 19 arenas in 20 stages, from meadow islands to the dusk canyon of Twin Chasms
  (`WK-CD7_m1_c008_L4`). "What's the next arena?" is a real question every 12 s.
- **Dropshot reads like a beach-volleyball brawl now.** SUNSET BEACH is a sunset over the sea with palms, CORAL COVE has the rock arch
  and coral, THE DOME is a coloured night arena (`WK-CD7_28_beach_kickoff`, `33_reef_kickoff`, `38_dome_kickoff`). The rope-curtain net
  reads as a net at play zoom. A 6-4 match with 10 points, rallies of 8.5-20.6 s, and the floor tiles crack, blacken and open into holes
  in a way you understand without being told (`WK-CD7_30_ds_burst_sheet`, `WK-CD7_ds1_c002_L0`).
- **The UI is a real game's UI.** The lobby (`WK-CD7_04/06`), arena select (`07`), pause with owner header and score chips (`18`),
  CONTROLS (`20`), the WINNER! plate with its final-score panel (`WK-CD7_m1_end_b`), BLUE WINS! with MVP and stats (`WK-CD7_ds1_end_b`)
  and the Trials CIRCUIT CLEAR! crest (`WK-CD7_77`). No placeholder anywhere I looked.

## What's not fun

- **The spectator gap is still there (accepted by ruling WK-190).** Dead share per human seat was 25 / 28 / 30 % in match 1 and
  10 / 23 / 40 % over 8 rematch stages, with a median wait of 5.2 s (max 14.1 s, none over 15 s). Ghosts have FLOAT / PUFF / BAA. I
  have nothing new to add.
- **Some Rocketball goals are free (CD7-01).** You can't play your way to "the ball rolled in the instant the boom lifted".
- **Changing court after a match is a chore (CD7-03).** A couch that wants "same teams, the reef next" has to re-lock three people.
- **In a scrum, the target markers cover the targets (CD7-04).** Three attacker-coloured "!" splats, each bigger than a goat, sit on the
  goats they are warning about.

---

## Re-judge tables

### MEADOW MILE Brawl (20 stages: match 1 = 12 stages after excluding my hand-played stage 1, plus 8 rematch stages)

| Measure | CD5 | CD6 | **CD7** | Note |
|---|---|---|---|---|
| Median stage length | 9.4 s | 10.9 s | **12.4 s** | Mean 12.8 s, 0 stages under 5 s |
| Human self-KO share of human deaths | 16 % | 17 % | **22 % (11/49)** | m1 27 % (8/30), m2 16 % (3/19). First CD pass with WK-175 WR ON in Brawl (CD7-06) |
| Opening self-KOs (< 3 s) | 2 | 1 | **2** | Islands Void 1.3 s (P2 boosted 2,029 px off the deck), River Split 2.6 s |
| First death (median) | 4.5 s | 4.3 s | **5.2 s** | |
| Super as the last smash on credited KOs | 62 % | 59 % | **57 % (28/49)** | Still the decisive move |
| Stages with a death but no credit | 0/21 | 0/38 | **0/20** | |
| Dead share per human seat | ~25 % | ~29 % | **10-40 %, median ~25 %** | Accepted (WK-190) |
| Human waits | | median 5.2, max 25.6 s | **n=34, median 5.2 s, p90 10.6 s, max 14.1 s** | |
| Airborne / boosting, living humans | 100 % / 22-35 % | 100 % / 26-36 % | **100 % / 25-35 %** | Fantasy intact |
| SHOWDOWN stages | | 7/38 | **4/20 normal stages** | All ended on a credited KO |
| Result | | | **P2 BILLY 10, P1 8, P3 7, CPU 7** | Rematch stopped at 9-3-4-7 for the pause/quit route |

### Dropshot, SUNSET BEACH 2v2 to 6

| Measure | CD6 | **CD7** | Note |
|---|---|---|---|
| Result | RED 6-4 | **BLUE 6-4** | |
| Median point length | 18.5 s | **13.6 s** (8.5-20.6 s, 1 of 10 over 20 s) | CD6-07 drift reversed |
| Human boost share | 70-78 % | **78-80 %** | |
| Points column adds up? | No (CD6-08) | **No.** BLUE 6, but the rows sum to 4 + 1 = 5 | CD6-08 / WK-192 still open (`WK-CD7_ds1_end_b`) |
| CPU rally (recording, CORAL COVE) | | first point after 25.7 s of 4-CPU play, CPUs never crossed the net | `CD7_dropshot_reef/tail.png` |

### Rocketball, THE BOWL 2v2 to 6 (first CD look at this court)

| Measure | CD5 (CENTER PITCH) | **CD7 (THE BOWL)** |
|---|---|---|
| Goals within 1 s of the 3.5 s gate opening | 4/19 | **4/11 (36 %)**: 3.60, 3.65, 4.02, 4.06 s |
| Median point length | 9.4 s | **6.0 s** |
| Own goals | 3/19 | **3/11**, one by each of P2, P3 and the CPU. The CPU's was the winning goal |
| Result | | **RED 6-5**. The end card adds up (`WK-CD7_rb1_end_b`) |

### Audio (measured, not heard)

| Measure | CD6 (`CD6_showdown`, gameplay_1) | **CD7 Brawl (`CD7_brawl_wrecking`, gameplay_3)** | **CD7 Dropshot (`CD7_dropshot_reef`)** |
|---|---|---|---|
| Integrated / LRA / true peak | -16.2 LUFS / 10.2 / -1.7 dBTP | **-16.2 / 5.9 / -1.6** | **-17.9 / 6.1 / -1.9** |
| KO rise / countdown rise | +9.7 / +8.4 | **+7.5 (n=3) / +7.4 (n=2)** | n/a |
| Super rise median (min) | +7.6 (-2.2) | **+4.4 (-1.1), n=12** | +7.6 (n=2) |
| Music share in combat | -10.9 dB | **-4.8 dB** | **-1.7 dB** |
| Ceiling clusters (≥ -2 dBFS) | 7 / 76 s | **6 / 34 s** | 1 / 34 s |

The music gain against the source file is the same in both recordings (-9.8 / -9.6 dB). gameplay_3 is just a denser track than
gameplay_1, and sports have fewer SFX events, so the music takes more of the mix. See CD7-08.

### UI sounds (WK-45 / WK-199 / WK-200), measured by event id, not by ear

Every input I made answered with its own id, logged by an injected `SfxLog` (`CD7_data/SfxLog.gd.txt`):
- `ui_move` on focus moves, `ui_confirm` on A, `ui_back` on B;
- `ui_join` per joining device, `ui_ready` (stamp + bleat) per lock, `ui_all_ready` on READY TO FIGHT!;
- `ui_value` on Y random, `ui_hold_tick` while holding QUIT, `ui_pause` / `ui_resume`.

Session counts: ui_ready 31, ui_join 13, ui_hold_tick 41, ui_all_ready 10, ui_back 15, ui_pause 7, ui_deny 0. Whether they *sound* good
is still unknown.

### Frame pacing (real GPU, 1920x1080 window, 1P HumanSim + 3 CPUs, Brawl combat)

`CD7_data/FrameProbe.gd.txt` logged every rendered frame delta during COMBAT only. No other Godot was running, and the screen was
awake.

| Measure | Value |
|---|---|
| Combat time / frames | 56.3 s / 7,465 frames |
| Frame time p50 / p95 / p99 | **8.33 / 8.33 / 8.33 ms** (vsync-locked 120 Hz) |
| Frames over 25 ms / over 50 ms | **1 / 1** (one 64 ms hitch in 56 s) |
| Draw calls (sample) | 107 |

**Read:** this is what WK-91 / WK-101 were waiting for. On real hardware the game holds a locked 120 fps through Brawl combat. One
64 ms hitch in a minute is a watch item: it is probably a first-use shader or VFX compile, so log its timestamp next time. It is not
a finding. Title, menus and sports also showed 120 fps.

---

## Trials: FLIGHT SCHOOL, all 9 courses

| # | Course | What I did | Read |
|---|---|---|---|
| 1 | First Flight | Held A toward the ring: cleared at once (`WK-CD7_51_fs_fly_24`) | "HOLD A, FLY UP TO THE RING" is perfect first-minute teaching |
| 2 | Super Shot | Flew up, tapped X: cleared (`WK-CD7_53_c2_super`) | Teaches the super as movement. The goat is ~20 px tall at 720p on this tall course |
| 3 | Sky Ladder | Flew until low, tapped X: cleared | **The objective panel sits on the goat and its start deck at spawn, and the sentence is cut off** (CD7-02) |
| 4 | Fuel Run | Cleared after several attempts (my steering harness, not the course) | "PADS REFILL YOUR TANK" reads |
| 5 | Tank Run | Cleared | |
| 6-9 | Fuel Line, Stepping Stones, Pendulum Pass, The Climb | My closed-loop pad driver could not land on 90-150 px pads reliably, so I **teleported the goat into each goal via eval** after looking at each start | Not a finding. Course starts looked right (`WK-CD7_74_c8_start`: wrecking balls with swing arcs) |
| - | CIRCUIT CLEAR! | Crest, "ALL 9 COURSES CLEARED", NEXT CIRCUIT default, B focuses QUIT TO MENU (`WK-CD7_77`) | A proper payoff |

The difficulty of courses 6-9 for real hands is **not judged**.

---

## Findings

### CD7-01 [P2][S] Rocketball THE BOWL: a third of the goals are gate-drop goals, and own goals decide matches

- **Evidence:**
  - Points, from `CD7_data/rb1.json` `round_stats.length_s` (time from GO): 7.55, **4.02**, 5.98, 10.69, 16.13, 5.17, **3.65**, 6.51,
    **4.06**, **3.60**, 11.78 s.
  - So **4 of 11 goals came 0.1-0.56 s after the 3.5 s gates opened** ("GOALS OPEN 3.5 SECONDS AFTER KICK OFF", `WK-CD7_83_rb_gate`).
    Median point 6.0 s.
  - Own goals 3/11, and the match was won by "OWN GOAL BY ZIGGY" (`WK-CD7_rb1_end_b`).
  - CD5 on CENTER PITCH: 4/19 goals within 1 s of the open. The WK-131 A/B: 2.8 % kickoff goals.
- **Read:**
  - The bowl floor rolls the ball back to the middle, and it sits against a locked boom when the boom lifts. That is the CD5-03
    mechanism, and on this court it is not rare.
  - It is one match with HumanSim drivers, so it needs an A/B before acting.
  - A couch will feel it as "we didn't do anything and it went in". That is the cheapest-feeling way to lose a point.
- **Direction (gameplay-programmer, game-designer):**
  - Run the WK-131 kickoff-goal measure per court, including THE BOWL, LONG HAUL and THE BOX. It was measured on CENTER PITCH.
  - Candidate fixes, already named in CD5-03:
    - slow a ball that is pinned against a closed gate;
    - lengthen the boom-lift animation;
    - a per-court kickoff offset for the bowl.
  - Gate it at under 10 % of goals within 1 s of the open on every court.

### CD7-02 [P2][S] Trials FLIGHT SCHOOL course 3: the objective panel covers the goat at spawn, and its copy is cut off

- **Evidence:**
  - `WK-CD7_55_c3_start.png` (I also read a 3x crop of its bottom centre): the panel "FLY TILL YOUR TANK IS LOW, THEN [X]" sits at
    the bottom of the screen, because WK-87 moves it away from the goal rings at the top.
  - The P1 pip pokes out above the panel. **The goat and its start deck are hidden under it.**
  - The sentence ends on the glyph ("…THEN X"). It reads as cut off, not as "then press X".
  - Course 2 has the same layout, with the panel brushing the goat (`WK-CD7_51_fs_fly_36`).
- **Why it matters:** this is the newcomer's first circuit, the course that teaches the low-fuel super. The thing it is teaching about
  (your goat, your tank) is behind the instruction.
- **Direction (ui-ux-designer):**
  - When the goal is at the top, dock the panel at the top corner opposite the HUD card rather than bottom-centre, or nudge it clear of
    the spawn point (CC-8 safe area).
  - Finish the copy: "FLY UNTIL YOUR TANK IS LOW, THEN PRESS [X]".

### CD7-03 [P2][S] Changing court after a match costs every player a re-lock (CC-10.1)

- **Evidence:**
  - Sports end card → CHANGE SETUP lands in the lobby with every seat un-readied (`WK-CD7_31_change_setup.png`, all three on
    "LOCK IN").
  - Going SUNSET BEACH → CORAL COVE took: → A (end card), A + A + Enter from three different people, Start, →, A.
  - CC-10.1 asks "CHANGE ARENA ≤ 2 presses". Neither end card has a CHANGE ARENA / COURT button.
- **Why it matters:** "Same teams, other court" is the most natural follow-up in sports, and in a couch it makes everyone put their
  drink down.
- **Direction (ui-ux-designer):** pick one.
  - CHANGE SETUP returns with seats still READY and the READY TO FIGHT! band up. One Start then reaches court select. This is the Smash
    convention: you come back to the CSS with your fighter still selected.
  - Or add CHANGE COURT / CHANGE ARENA to the end cards, going straight to court select with the lobby untouched.

### CD7-04 [P3][S] Super-aim target markers stack over the goats in a scrum

- **Evidence:**
  - `CD7_brawl_wrecking` frames 140 and 146 (the f146 cell in `sheet.png`, t 4.77 s): three attacker-coloured "!" splats (pink, green,
    yellow), each about 80 px at 1080p, against goats of about 70 px.
  - They sit on and around the two goats being aimed at. Pogo's body is half under two of them.
  - Related: a ghost's BAAA! splat covers the "FLOAT" word of the P3 ghost legend (`WK-CD7_m1_c008_L4`).
- **Read:** one "!" (WK-26) is a great read: "someone is aiming at you". Three is noise that hides the very goats it is about, in the
  moments that matter most (Pillar 5, readable chaos).
- **Direction (art-director + gameplay-programmer):**
  - When two or more markers target the same goat, merge them into one "!" with coloured pips.
  - Or shrink and offset them on a ring around the target, and never draw them over a goat body.

### CD7-05 [P3][M] Dropshot: the net does not split the court for humans

- **Evidence:**
  - An injected side probe on THE DOME (`CD7_data/SideProbe.gd.txt`) over ~20 s of combat measured the share of time each goat spent
    on the enemy half: P1 29 %, P2 45 %, P3 51 %, CPU ZIGGY **0 %**.
  - On SUNSET BEACH, BLUE's P2 scored 4 of BLUE's 6, mostly by flying over to RED's half and spiking down into RED's floor
    (`WK-CD7_ds1_c001_L0`, `WK-CD7_39_dome_burst_sheet`).
  - The CPUs keep to their half (`CD7_dropshot_reef/sheet.png`).
- **Read:**
  - The taught rule is "SPIKE IT OVER THE NET". The play that actually works is to invade and hammer the ball into their floor, which is
    Rocket League Dropshot's game.
  - It is fun either way, and frantic.
  - But humans and CPU teammates are playing two different games. A newcomer told "over the net" will lose to the friend who ignores it.
- **Direction (game-designer):** decide which game it is, then make it true.
  - Accept invasion: change the tip to "SMASH IT INTO THEIR FLOOR", and let the CPU invade too.
  - Or make the half matter:
    - no refuel bounces on the enemy floor;
    - or a taller curtain with only an upper window.

  Measure enemy-half time per seat as the gate.

### CD7-06 [P3][—] Brawl human self-KOs edged up in the first CD pass with the WK-175 wall rule ON (watch)

- **Evidence:** 22 % (11/49) of human deaths were self-KOs, against 17 % in CD6 and 16 % in CD5. Match 1 alone was 27 %. Two opening
  self-KOs (1.3 s, 2.6 s).
- **Read:** this is within noise of CD4-CD6 at this n, and HumanSim doesn't model a human who learns the "a wall pays once" rule. But WR
  (2c06fb6) is the one fuel change since CD6. It removes exactly the refuel a reckless driver leans on near walls.
- **Direction (qa / game-designer):** in the next Brawl batch, log fuel-at-death and blocked wall contacts in the 3 s before each human
  self-KO. Act if blocked wall contacts precede more than a quarter of them.

### CD7-07 [P3][S] Two art seams in otherwise coherent sets

- **Evidence:**
  - MEADOW CAROUSEL's mover is a dark steel slab on a thin grey rail across a sunny meadow (`WK-CD7_m1_c006_L0`, the rail in
    `WK-CD7_22_quit_tap`). STATUS lists "meadow_bloom" art for carousel, windmill and hay as an optional follow-up. In play it reads
    as an industrial prop dropped into the toy meadow.
  - Dropshot floor tiles are the same cream sand slabs on CORAL COVE and inside THE DOME (`WK-CD7_33_reef_kickoff`,
    `38_dome_kickoff`). They are right on the beach and out of place under the dome lights.
- **Direction (art-director):** a grass-and-wood skin for the meadow movers, and per-court tile skins: boardwalk for the reef, a
  sports-floor or padded tile for the dome.

### CD7-08 [P3][—] Audio watch: on the denser gameplay_3 track, KO, countdown and supers bunch together

- **Evidence:**
  - In `CD7_brawl_wrecking`, KO +7.5 LU and countdown +7.4 LU (CD6: +9.7 / +8.4).
  - Super median +4.4 LU (CD6 +7.6).
  - Music share in combat -4.8 dB (CD6 -10.9 dB on gameplay_1). In the Dropshot recording, music share was -1.7 dB.
  - The music gain is unchanged. The track is busier.
  - Small n: 3 KOs, 2 countdowns.
- **Direction (sound-designer):** in the next measure, compare per-track music shares. If gameplay_3 holds about 6 dB hotter in the mix,
  trim that track's bus send, or duck music 2-3 dB on super_fired / killed, so the WK-170 ordering (KO above countdown) holds on every
  track.

### CD7-09 [P3][unconfirmed] Once, the device that confirmed the mode card was not auto-joined (CC-4.8)

- **Evidence:**
  - The route was: CORAL COVE → keyboard pause → CHANGE SETUP → THE DOME → pad pause → hold QUIT TO MENU → → (wrap) → A on TRIALS.
  - The Trials lobby came up with nobody seated. The SfxLog shows `ui_all_ready` ×3 at lobby entry, before anyone pressed anything.
  - The next three presses (pad 1 A, Enter, pad 0 A) seated P1 = pad 1, P2 = keyboard, P3 = pad 0
    (`WK-CD7_41_rb_courts`, `42_trials_lobby_p3lock`).
  - I tried twice to reproduce it (quit from sports straight to Trials, and the CHANGE SETUP path from Trials). Both auto-joined
    correctly (`WK-CD7_46`, `47`).
- **Direction (qa):** try the exact path: a sports CHANGE SETUP made from a *keyboard-owned* pause, then QUIT TO MENU from a pad, then
  enter a different mode. The stray all-ready sting suggests a stale lobby restore.

### CD7-10 [P3][S] Trials framing: the goat is a speck on tall courses and was off-screen once at a course start

- **Evidence:**
  - Courses 2 and 3: the goat is about 20 px tall in a 1280x720 window, so about 30 px at 1080p (`WK-CD7_53_c2_super`).
  - FUEL LINE start: the camera framed the pads and the goal, and the goat was an edge bubble off the left side
    (`WK-CD7_67_course_02_fuel_line_start`).
- **Direction:** frame the goat first and the goal second for the first second of a course. Consider a minimum goat scale (zoom floor)
  on vertical courses.

### CD7-11 [P3][S] B on the title plays the "back" boop and does nothing

- **Evidence:** SfxLog shows `ui_back` at the title with no screen change. CC-1.4 allows "nothing". A back sound that goes nowhere reads
  as a missed input.
- **Direction:** play `ui_deny` (or nothing) on B at the title. Or, per CC-1.4's other option, open the quit dialog.

### Still open, not re-filed

- **CD6-08 / WK-192:** the Dropshot end-card points don't add up (BLUE 6, rows 4 + 1). Rocketball's card does add up.
- **CD6-09 / WK-193:** QUIT TO MENU drops joined devices. Re-seen: P2 and P3 had to rejoin for Dropshot (`WK-CD7_24_ds_lobby_entry`).
  A hold-B exit from a lobby with an unjoined pad *does* keep the roster, which is CC-4.7's intent.

### Re-confirmed closed since CD6

| CD6 item | Status | Evidence |
|---|---|---|
| CD6-06 Dropshot courts don't look like their cards | **Closed** (WK-66d). All three courts read as their cards | `WK-CD7_26` vs `28`, `33`, `38` |
| CD6-07 Dropshot rallies drifting long | **Closed for now.** Median 13.6 s | ds1 table |
| CD6-10 world showing through WINNER! | **Closed** (WK-194). The cream WINNER! plate sits over a dimmed arena | `WK-CD7_m1_end_b` |
| CD6-05 mash through the victory screen | **Consistent with WK-187.** REMATCH was not focused at +4 s and was armed later. I did not run a mash test this pass | `WK-CD7_m1_end_b`, `15_m1_end_later` |
| CD6-01 / CD6-02 golden race | **Not judged.** WK-189 was off by design (see Build) | |

---

## Fantasy-fit check

| Check | Answer |
|---|---|
| Airborne and using the jetpack? | **Yes.** Living humans 100 % airborne. Boosting 25-35 % in Brawl and 78-80 % in Dropshot |
| Do distances require boost or super? | **Yes.** Meadow voids, the WRECKING YARD gap (cross-gap boost arcs in `traj.png`), and FLIGHT SCHOOL builds whole courses on it |
| Is the super the decisive kill? | **Yes.** 57 % of credited KOs. In the recording, 12 supers led to 18 smashes and 3 KOs in 22 s |
| Constant motion, no camping? | **Yes.** No parking anywhere in the recordings. Dead seats are the only stillness (accepted, WK-190) |
| Looks and feels like the references in motion? | **Yes.** Brawl has Duck Game's "new arena every 12 s". Dropshot is the liveliest mode, and its courts finally look like where it is set |
| Would a first-time group want "one more round"? | **Yes.** Match 1 finished 10-8-7-7. REMATCH is one press. The friction is *changing* the game (CD7-03), not repeating it |

## Producer re-rank suggestion

1. **CD7-02** (S, copy + panel docking): the first circuit a newcomer touches.
2. **CD7-01** (S, measure first, then a per-court kickoff fix).
3. **CD7-03** (S, ui-ux call + small lobby change). Pair it with WK-193 (keep devices on QUIT TO MENU), because it is the same "don't
   make the couch re-seat" theme.
4. **CD7-04** (S), **CD7-05** (design call), then the P3 watches (CD7-06, CD7-08) folded into the next Brawl / audio batches.
5. **CD7-07, -09, -10, -11** (P3).

**Closing note for the director:** this is the first CD pass on a real GPU since the software-render window, and the build holds up in
motion. Hands and ears are still the only unverified channels, and they are what a real couch notices first.
