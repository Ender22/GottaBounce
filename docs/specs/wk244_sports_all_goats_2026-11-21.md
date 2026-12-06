# WK-244: all 10 goats in Rocketball / Dropshot, team identity off the body hue, picks follow the couch (2026-11-21)

Author: game-designer · Status: SPEC (design call owed by DECISIONS 2026-11-21 "CD10 RULINGS" item 1) · Priority P2 (owner intent)
Source: owner `docs/feedback/owner_2026-11-21_herd_expansion.md` ("get the num chars to select from up to 10"); CD10-01
(`docs/audit/2026-11-21_cd10_playthrough.md`: "I picked MOPE / IMP / GRIT for Brawl and walked into Rocketball, and the lobby handed back
POGO / BUTCH / BILLY").
Read with: `docs/briefs/herd_expansion_2026-11-21.md` §5 (10-colour table, colourblind pairs; its §5.5 "Sports" is SUPERSEDED here),
`docs/specs/herd_lobby_10_2026-11-21.md` (select bar; its §1 "Sports is unchanged" and §9 Q1 are ANSWERED here),
`docs/specs/wk203_couch_stays_seated_2026-11-20.md` §1 / §2.4 (the sports-family re-seat is CHANGED here), DECISIONS 2026-11-14
"SPORTS TEAM COLOURWAYS" (SUPERSEDED here), WK-119 tag dress (`PlayerPip.gd`), WK-183 fuel arcs (`SportsFuelArc.gd`), WK-186 / WK-223 tag
placement, BACKLOG WK-47 (identity rim; this spec is its team variant, sports only).

No code here. The programmer owns feasibility; the numbers are targets with reasons, and every one is a Tuning knob.

---

## 0. The decision in one screen

**Team is a kit, not a body.** In Rocketball and Dropshot every player picks ANY of the 10 goats, then a team. The goat keeps its
own colour (CC-8.3: identity colour = goat colour). Team is worn as a **TEAM RIM**: a flat team-colour band around the goat's
silhouette, between two chocolate lines. It has a thicker **home-light crescent** on the team's home side: left for RED, right for BLUE.
These are the same sides as the WK-119 tag caps, the score-bug halves and the goals. One team language everywhere: RED `#FF4B6A` /
BLUE `#3FA9FF` (`SportsMode.TEAM_COLORS`).

| | Today (WK-27) | WK-244 |
|---|---|---|
| Sports roster | 4 colourways (POGO, BILLY / BUTCH, ZIGGY) | **all 10** |
| What picks the team | the goat | a **TEAM row** on the seat panel (auto-balanced on join) |
| Team read on the body | body hue (warm vs cool, ≥ 90 deg) | **team rim + home-light crescent** (shader, 0 new art) |
| Team read elsewhere | WK-119 tag rim + cap, WK-183 arc, goals, score bug | unchanged (already team-coloured, not goat-coloured) |
| Goat across modes | sports re-seats goats, and the Brawl pick is lost | **one goat per seat for the session, in every mode**; team remembered across sports matches |
| CPU goats in sports | the unused team colourway | any free goat, **same-temperature preferred** (warm on RED, cool on BLUE), ≥ ΔE 30 from humans |

**Fallback (one):** **TEAM JETPACK**. The jetpack is the one element all 10 goats share, in the same place and shape. It gets painted in the
team colour by a luminance-preserving recolour through per-sprite masks (§6). It is used *instead of* the rim if the rim fails the
contact/clutter gates. It is used *with* the rim if the rim alone fails the anti-coded blind read (§8 trigger table).

---

## 1. Player fantasy

"**I'm playing as MY goat. Today I'm on BLUE.**" It's Rocket League: your car, your decals, and the match paints your team on it. It's
Smash team battle: you keep your fighter and the card gets a team toggle. The goth goat you just won Brawl with walks into Rocketball still
the goth goat, now in a blue kit. Nobody gets told "your character isn't allowed in this mode". The 10-goat cast is the herd in *every*
mode, as the owner asked.

Second fantasy, for the couch: "**I know my side in one glance.**" Pillar 5 (readable chaos) is the guardrail. Freeing the goat must
not cost the team read. That is why the rim is designed to beat the body hue (§3.2), and why §8 tests the worst case: a team of warm
goats on BLUE.

### Fantasy-fit check (GAME_ESSENCE)
- **Core verbs:** BOUNCE / FLY / SUPER-SMASH / RECOVER are untouched. All goats play the Standard profile (inventory §0). The rim is
  presentation only: no collider, physics or feel constant changes. The verbs this spec protects are **team play inside SUPER-SMASH and
  FLY**: knowing in one glance whether the goat you're flying at is a pass target or a body to smash off the ball. A wrong team read makes
  you hesitate mid-boost, and hesitation is what this game punishes. §8 B measures the read; §8 D1 checks that motion share does not drop.
- **Constant motion / no camping:** no new state, no new stop. The TEAM row is in the lobby only.
- **"One more round":** fixes the first-hour snag the CD named (CD10 fantasy-fit row 6). The goat you picked follows you into the next mode.
- **Looks like the references in motion?** Team outlines are a long-standing team-shooter and party-game read. Ours is chunky,
  flat and chocolate-keylined like the rest of the toybox, never a glow (glow and pulse mean powerup and damage here).
- **Risk I am accepting:** the body is ~60 % of what the eye sees, and its hue is now *allowed* to contradict the team. The rim must
  win anyway. If it doesn't, the fallback adds a second carrier (§8). I will not trade the 10-goat roster back for body coding.
  That is the owner's ask.

---

## 2. Lobby flow (Herd Lobby, sports family)

### 2.1 Roster
- The select bar in Rocketball / Dropshot is the **same 10-medallion row as Brawl / Trials** (`herd_lobby_10` §2). The RED / VS / BLUE
  medallion plates (`RedGroup` / `TeamVs` / `BlueGroup`) are retired from the sports layout. Team moves to the panels and tokens (§2.3).
- Goat exclusivity is unchanged and **global**: on LOCK, across both teams (CC-4.2). No mirror matches. Two humans on one goat would mean
  two players in one identity colour, which breaks CC-8.3 on the tags, the arcs and the goal credit.

### 2.2 Picking a team
- **Join:** a new seat lands on its remembered team (§4). Otherwise it goes to the team with fewer humans; a tie goes by slot parity
  (P1 / P3 RED, P2 / P4 BLUE). That is the balanced default `_restore_lobby` already uses.
- **Default goat on a fresh seat (sports, no memory):** the first free goat of the seat's team default list. RED: POGO, BILLY, IMP, PUFF.
  BLUE: BUTCH, ZIGGY, CHIVO, GRIT. A fresh couch that never touches the carousel still gets coherent bodies (warm RED, cool BLUE), and
  the first four defaults are the WK-27 four, so old screenshots and fixtures still look right.
- **TEAM row:** the up/down row that is FLAIR in Brawl (sports has no FLAIR row; today it only pings). Up/down moves between GOAT and
  TEAM. On TEAM, left or right flips RED ↔ BLUE (2 values, any press flips). No new button, and the same model as Brawl's GOAT/FLAIR.
  This is Smash's team toggle on the player card.
- **Team full** (1V1: 1 a side; 2V2: 2 a side): the flip is refused with the panel `deny()` shake + `ui_deny`, a "BLUE IS FULL" line
  for 1.2 s, and no change. A full team never blocks the GOAT row.
- **READY** locks goat AND team. To switch team: B (un-ready), then switch. This is the existing B ladder.
- **Y = RANDOM** randomises the goat only, never the team.
- **FORMAT change in RULES** (2V2 → 1V1) that overfills a team moves the highest-slot human on that team to the other team, un-readied,
  with the panel's join bounce. This is the same rule as `_team_plan`'s overfill guard, applied in the lobby so the match never has to.
- **4 humans, 3 on one side:** the READY band stays down, and the existing amber `team_full` hint names the overfull team (WK-27 / E.5
  unchanged).

### 2.3 What the lobby shows
- **Panel:** the existing RED / BLUE ribbon follows the TEAM row, not the goat. The **bust wears the rim** (§3.1 at UI scale) in the team
  colour, crescent on the home side. Flipping team re-paints the rim with a 1.0 → 1.10 → 1.0 pop (0.12 s TRANS_BACK) + `ui_value`. This is
  the "suit up" moment, and it previews exactly what you will look like on the court.
- **TEAM row plate:** the team name in white on a team-colour pill with a chocolate border, and a cap on the home side (the WK-119 tag dress
  at panel scale). Colour + side + word: three channels.
- **Seat tokens on the select bar:** in sports they wear the WK-119 dress (team rim + home-side cap) around the goat-colour pill, so "the
  token on the bar = the tag over your goat in play". Token-scale dress px are a ui-ux call, inside the select bar's 4-token width budget
  (`herd_lobby_10` §3.3: 4 tokens must fit 212 px + overhang; a 3 px rim + 8 px cap gives 4 × 61 + 12 = 256 px, which is still clear of
  neighbours because that case only happens when all four share one medallion).
- **CPU tray:** each CPU head wears its team rim (§3.1 UI scale), so the tray previews the exact match, team included ("the tray never lies").
- Ownership: the ui-ux-designer owns the panel / token / tray layout and px. This spec owns the rules, the channels and the acceptance.

### 2.4 Can two players on opposite teams pick near-identical hues?
**Yes, and that's fine. Do not restrict it.**
- Identical is impossible: exclusivity is global.
- The closest pairs that can meet are ZIGGY-CHIVO (ΔE 24.6) and POGO-VEX (25.0). They already meet as opponents in every Brawl, and the
  herd gate (all 45 pairs ≥ 24, plus each new goat's decoration channel) keeps them nameable as *individuals*.
- *Team* is the rim's job. Restricting cross-team hue closeness would bring back "your goat choice is limited by your team" through the
  back door, and that is the exact thing the owner's ask rules out.
- CPUs are held to a stricter rule (§5) because nobody chose them.

---

## 3. What changes in play (sports only; Brawl and Trials are unchanged)

### 3.1 TEAM RIM (the body carrier)

A ring that follows the goat's alpha silhouette in every pose (idle, squash, charge), from outside in:

```
 backdrop | chocolate keyline | TEAM COLOUR rim (+ home-light crescent) | baked chocolate outline | goat body colour
```

| Knob (Tuning, `# --- WK-244 team kit`) | Target | Rationale |
|---|---|---|
| `wk244_team_kit` | `1` (0 off / 1 rim / 2 jetpack / 3 both) | One switch for the A/B and the fallback (§8). QA env arm `GB_WK244` |
| `wk244_all_goats` | `true` | Sports roster = all 10. False = the TEAM_SKINS roster (the pre-WK-244 lobby, for A/B and for the build-order gate in §10) |
| `wk244_rim_px` | **3.5** screen px at 1080p (× viewport h / 1080) | Screen-constant like the WK-183 arc, so it reads the same at every sports zoom. At far zoom (body ≈ 45 px) the ring is ≈ 530 px², about a third of the body disc. That is the same order of colour mass the WK-119 tag rim (5 px on a ~28 px tag) proved sufficient for |
| `wk244_rim_keyline_px` | **1.5** chocolate `#3B241B` | The sandwich makes the rim read on ANY backdrop. BLUE rim on the day sky is the trap: BUTCH on the day sky is already the herd's floor at ΔE 8.9 (brief §5.4). The keyline means the rim never touches the sky, and the baked outline means it never touches the body (a RED rim on POGO's pink body stays a ring, not a smear) |
| `wk244_rim_home_px` | **+4.0** px at the home-side extreme | Colourblind / greyscale **shape** cue: teammates are "lit" from the same side. 7.5 px vs 3.5 px is 2.1×; the WK-119 tag cap is 14 vs 5 (2.8×), and a body is bigger, so a smaller ratio still reads |
| `wk244_rim_home_spread_deg` | **70** (cosine taper to 0 at ±70 deg off the home axis) | A crescent, not a slab. Reads as a stage light from your home goal |
| `wk244_rim_ui_px` / `wk244_rim_ui_keyline_px` / `wk244_rim_ui_home_px` | **6 / 2.5 / +6** at 1080p UI | Bust (242 × 230), CPU tray heads, end-card heads |
| `wk244_suitup_s` | **0.18** s | The rim strokes on around the silhouette during each goat's kickoff pop-in (both directions at once from the home side). It must fit inside `sports_intro_pop_window` and add **0 s** to goal → GO (WK-124 budget ≤ 2.8 s) |
| `wk244_cpu_min_de` | **30** ΔE2000 | §5 |

Rules:
- **Flat, opaque, no glow, no pulse.** Glow and pulse mean powerup (Unlimited Boost ring, Star) and damage (crimson flush) in this game.
  An optional gloss highlight on the top third of the ring is allowed only if it doesn't drop the rim's measured ΔE (§8 B3).
- **The crescent is world-fixed, not body-fixed.** It stays on the home side through facing flips, tumble rotation and squash. Left is
  left, like the goals.
- **The rim survives every body state:** hit flash (white), Black Hole silhouette, Star rainbow, the damage flush (the rim draws over
  the `_dmg_overlay`, never under it), and the spawn blink (the rim's alpha follows the body's but never below `wk196_sports_blink_floor`).
  The team must never vanish.
- **Charge pose:** the baked flame trail should NOT get a rim (a team-outlined flame reads as a powerup comet). If the programmer can't
  exclude flame pixels cheaply, measure it in §8 B6 and I'll judge it.
- **Uses `SportsMode.TEAM_COLORS` exactly.** No new team hexes.
- **Feasibility flags for the programmer** (yours to solve, not mine to dictate): the PNGs are trimmed to ≤ 2 px, and 9 screen px of rim
  is ~95 texture px at far zoom, so an outline in the sprite's own quad will clip at the jetpack and the horn tips. The rim is ~5 px outside
  the collider-matched art, so contacts will look ~5 px "early" at far zoom. §8 D2 checks that this doesn't feel like a whiff.

### 3.2 Why the rim beats the body hue (the one thing that has to be true)
The eye groups by an **enclosing contour** before it reads fill. Two pink-bodied goats, one in a red ring and one in a blue ring, read as
"one of each side". The crescent adds a redundant, colour-free grouping: "these two are lit from the left". The tag (rim + cap), the
fuel arc, the goal you're defending and kickoff positions all agree. The anti-coded test (§8 B1 set Z) is where this claim is proven or
dropped.

### 3.3 Everything else in play
| Element | Change |
|---|---|
| WK-119 tags (P# / "NAME CPU") | **None.** The tab is already goat colour inside a team rim + cap. Placement (WK-150 / 220 / 223 / 186) unchanged: the body keep-out is NOT grown for the rim (growing it would move tags and re-open CD10-02). §8 C1 checks this |
| WK-183 fuel arcs | None (already team colour, ~28 px below the body art; the rim ends ~5 px out). §8 B5 checks they stay two shapes |
| Goals, score bug, goal banner, ball streak (WK-109), end card tints | None (already team colour) |
| SportsVictory | The goat heads on the stats rows and the hopping winners get the UI-scale rim (should, not must). The rows are already team-tinted |
| Brawl / Trials | No rim. WK-47 (the Brawl identity rim) stays its own item |

---

## 4. Picks carry across modes (session memory per seat)

**Rule: a seat has ONE goat for the session, in every mode. A seat has ONE team, remembered across sports matches.**
- `GameConfig.lobby[i]` gains `team` (-1 = never played sports this session). `goat` already persists (CC-4.7).
- **Delete the WK-193 sports-family goat re-seat** (`_restore_lobby` `crossing` branch, `wk203` §2.4). Every mode offers all 10 now,
  so there is nothing to re-seat. The WK-27 "goat this mode doesn't offer" branch becomes dead code in shipped data. Keep it as a guard,
  but it must **never overwrite the remembered goat** (§10 step 1).
- Entering sports: each seat takes `team` if it is ≥ 0 and fits the format; otherwise it gets the balanced default in slot order (the old
  crossing rule, now for teams only). Overfill → the highest-slot human moves, un-readied (§2.2).
- Leaving sports: `team` is kept in memory (Brawl / Trials ignore it), so Rocketball → Brawl → Dropshot puts you back on your side.
- READY still clears on a forward entry from mode select (CC-4.7: a new mode is a new decision). Goats and teams don't.
- Scope = session: the title or a cold boot clears it (CC-4.7). There is no save-file memory per device, because a pad is not a person on a couch.
- DISCONNECTED seats hold their goat AND team for the grace window (WK-28a).
- `CC-4.7` text update: replace "A sports lobby entered from a non-sports one re-seats goats on the balanced teams" with "Goats follow the
  seat into every mode. A sports lobby keeps each seat's last sports team, or balances seats that never had one."

---

## 5. CPU goats and teams in sports
- CPUs fill each team's empty seats (`team_fill`, unchanged: k-th CPU on RED and BLUE draw the same level).
- **Goat choice** (replaces "the team's unused colourway"), one pure function shared by the lobby tray and `spawn_plan`, like WK-241b's
  `bot_skins`. Start from the WK-241b seeded order (`GameConfig.cpu_seed`) minus every human goat and every CPU goat already placed:
  1. First, the same-temperature pool. **RED:** POGO, BILLY, IMP, PUFF. **BLUE:** BUTCH, ZIGGY, CHIVO, GRIT, MOPE. Take the first goat
     in seeded order that is ≥ `wk244_cpu_min_de` (30) from every human goat AND from every goat already on the other team.
  2. Else, the same-temperature pool ignoring ΔE.
  3. Else, any free goat (seeded order) that maximises the minimum ΔE to the other team.
  4. VEX is in neither pool. Its sprite renders magenta (DECISIONS 2026-11-14), so it sits between the teams. A CPU takes VEX only at step 3.
- Why: humans choose freely, but CPUs should *add* redundancy rather than remove it, so a CPU-heavy match keeps body coding as a second
  channel. The seed keeps "my rival stays my rival" through REMATCH / CHANGE COURT / CHANGE SETUP (WK-241b).
- With ≤ 3 CPUs, 4 warm and 5 cool goats, step 1 always succeeds unless the humans took that temperature.
- **Cold boot / QA harness** (no `team_ids`): keep the legacy split and repaint with the WK-27 four (rename `TEAM_SKINS` →
  `TEAM_DEFAULT_SKINS`; it is also the §2.2 default-goat head). Headless bot batches and WK-93 fixtures stay byte-identical in skins.

---

## 6. Art cost

| Option | New generations | Other assets | Verdict |
|---|---|---|---|
| **A. TEAM RIM (chosen)** | **0** | 1 shader (`assets/shaders/team_rim.gdshader`, world + UI use); theme variations for the TEAM row plate and the dressed seat token (ui-ux); optional flame-exclusion masks for the 10 `_charge` sprites (script-made) | Ships with zero art risk; all 10 goats incl. any future goat get it for free |
| **B. TEAM JETPACK (fallback)** | **0** | **30 jetpack masks** (10 goats × idle / squash / charge), script-made by position (left of the body ball) + hue/value, hand-checked on BILLY and PUFF (orange/yellow bodies next to an orange jetpack); 1 luminance-preserving recolour shader | Inside the silhouette (no contact lie), "team-painted gear" fantasy. Weaker alone: the jetpack is ~15-20 % of the silhouette |
| C. Per-goat team variants (body recolour) | **60** sprites (10 × 2 teams × 3 poses) + 20 portraits if the lobby shows them; ~25 % re-roll rate on colour drift (ZIGGY and VEX drifted before) ≈ 100 generations | 20 CATALOG rows per pose | **Rejected.** It kills identity: two goats on one team share a colour, and the six originals differ only by horn shape, so teammates blur (CC-8.3). It breaks the damage-flush ΔE work (brief §2.2). It's the most expensive option, and the owner asked for bold *characters*, not palette swaps |
| D. Team cap / headband / jersey band overlay | 2 overlays (RED, BLUE) | 30 per-pose anchors + rotation data | **Rejected.** The head and belly are where the decoration channels live: MOPE's top mass, IMP's horns, CHIVO's face mask, GRIT's bottom-front beard. Covering them deletes the pattern channel that separates IMP-GRIT and POGO-CHIVO for colourblind players (brief §5.3). A belly band "cuts the ball in two at play zoom" (CHIVO belt ruling) |
| E. Expand `TEAM_SKINS` by temperature (goat still = team) | 0 | — | **Rejected as the ship.** The ≥ 90 deg cross-team rule can't hold for 10 (PUFF-ZIGGY 72, MOPE-POGO 83, VEX vs both). At best 6 goats (brief §5.5: + IMP RED, + CHIVO BLUE), and Brawl picks still get re-seated. Kept only as the emergency floor if A and B both fail |

---

## 7. Edge cases
1. **All humans want one team.** Flips into a full team are refused (§2.2). With 3-4 humans the READY band waits on the amber hint.
2. **FORMAT shrink** overfills a team: the highest-slot human moves and is un-readied (§2.2).
3. **Remembered team no longer fits** (a new joiner changed the count): the same rule as 2, applied on entry.
4. **A human locks the goat a CPU was previewing:** the CPU re-picks by §5 (tray head swaps with the 1.15 pop + `ui_value`, WK-241b).
5. **Anti-coded teams** (BUTCH + CHIVO on RED vs POGO + IMP on BLUE): legal. This is the acceptance worst case (§8 B1 set Z).
6. **Same-team near-hues** (POGO + VEX on RED): legal. Players tell each other apart by P# tag + decoration, the same as in Brawl.
7. **Tumble / facing flip / squash:** the crescent stays on the world home side (§3.1).
8. **Hit flash, Star, Black Hole, damage Lv1/Lv2, spawn blink:** the rim stays (§3.1). RED rim + crimson flush is a ring vs a fill, gated in §8 B6.
9. **Super-aim:** the fuel arc hides (WK-183) and the fuse ring owns the space. The rim stays; the fuse ring must stay separable (§8 B6).
10. **A goat tight against the ball or a teammate:** rims overlap visually ~5 px before colliders touch at far zoom. Gated by §8 D2.
11. **A pad drops in the lobby:** the seat holds goat + team for the grace window. A reclaim restores both.
12. **Legacy `sports` mode id / cold boot / QA harness:** §5 last bullet.
13. **A future 11th goat:** it gets the rim for free and joins a §5 temperature pool by hue (designer's call at intake).
14. **Rematch / CHANGE COURT / CHANGE SETUP:** goats, teams and CPU goats are kept (CC-4.7, WK-241b seed).

---

## 8. Acceptance (QA drives the rendered game: `tools/run_game.ps1` + `gbplay.py`; pad AND keyboard for every lobby row)

### A. Lobby and carry-over
- **A1** In the Rocketball lobby and the Dropshot lobby, 10 right presses from POGO visit all 10 goats in order and wrap. Eval each seat's
  `goat` after every press.
- **A2** Brawl: P1 MOPE, P2 IMP, P3 GRIT, all READY → match → QUIT TO MENU → ROCKETBALL. All three arrive on MOPE / IMP / GRIT,
  PICKING, teams P1 RED, P2 BLUE, P3 RED (`slot_team(i)`). **This is the CD10-01 repro, and it must pass.**
- **A3** Continue from A2 (3 humans force 2V2, 2 a side). P3 flips to BLUE: allowed, because BLUE has only P2. Then P1 tries to flip to
  BLUE: refused (BLUE full), with the A4 deny. Play → QUIT → TRIALS: MOPE / IMP / GRIT → QUIT → DROPSHOT: the same goats AND the Rocketball
  teams (P1 RED, P2 BLUE, P3 BLUE).
- **A4** TEAM row: down, then right flips the team. The bust rim recolours with a pop + `ui_value`. Into a full team: `deny()` shake +
  `ui_deny`, team unchanged, "<TEAM> IS FULL" shown.
- **A5** A READY seat's left/right on TEAM does nothing. B un-readies, then the flip works.
- **A6** 4 humans, 3 on RED: no READY band; the amber hint names RED.
- **A7** Solo boot → first sports kickoff press count is unchanged from today (no required TEAM press).
- **A8** CPU fill, 1 human CHIVO on BLUE, 2V2: both RED CPUs come from {POGO, BILLY, IMP, PUFF}, the BLUE CPU from the cool pool.
  None is within ΔE 30 of CHIVO. The tray heads == the spawned skins (eval `spawn_plan`). REMATCH keeps the same CPU goats.
- **A9** Cold-boot harness (no `team_ids`): skins are POGO / BILLY vs BUTCH / ZIGGY, the same as before WK-244.

### B. In-play team read (the core gate)
- **B1 Capture.** 1080p, live 2V2, far sports zoom. Four courts: **LONG HAUL** (day), **THE BOX** (interior), **BEACH** (Dropshot,
  sunset), and a **night** court (the night stadium court from brief §5.4). Three codings per court:
  - **set C (coherent):** warm on RED, cool on BLUE.
  - **set M (mixed):** e.g. POGO + GRIT vs IMP + CHIVO.
  - **set Z (anti-coded):** BUTCH + CHIVO on RED vs POGO + IMP on BLUE. At least one set per court uses two of MOPE / IMP (the deep goats, the
    night risk).

  10 frames per court × coding, taken in scrums (≥ 2 goats within 200 world px), plus 2 frames with a goat tumbling and 2 mid-charge.
  That is 120+ frames and ~480 goat instances. Capture each frame twice: tags ON, and tags OFF (eval hides the pips) to test the rim alone.
- **B2 Blind grouping (the "under a second" proxy).** Downscale to 960 × 540 (the WK-27 couch-scale method). Give a no-context agent
  (the CD8-03 pattern) one look per frame with no zoom: "two teams; for each goat say RED side or BLUE side". Pass:
  - tags ON: **≥ 98 %** overall and **100 %** on set Z.
  - tags OFF (rim alone): **≥ 95 %** overall and **≥ 95 %** on set Z.
  - The CD then confirms in a rendered session (§D1) that it reads "at a glance from the couch".
- **B3 Colourblind.** Apply Machado deutan / protan / tritan (severity 1.0) + greyscale to the B1 tags-OFF frames.
  - Median rendered rim pixel RED vs BLUE: ΔE2000 **≥ 40** normal vision, **≥ 25** deutan and protan, **≥ 25** tritan.
  - On greyscale frames, the same agent grouping by "which side is the rim thicker" scores **≥ 95 %**.
  - If deutan or protan misses: deepen the RED rim's lightness, not its hue, and re-measure.
- **B4 Geometry** (measured on stills, unoccluded goats):
  - Uniform outward extent (rim + keyline) **5 ± 1 px**.
  - Home-side extreme **9 ± 1 px**.
  - Crescent on the correct world side in **100 %** of frames, including tumbling, facing flips and squash.
  - Rim continuous around horns and jetpack (no clipping at the texture edge).
- **B5** Visible rim area per unoccluded goat at far zoom **≥ 400 px²** at 1080p. The fuel arc (when shown) and the rim stay **two shapes**,
  with a ≥ 6 px gap of body or backdrop between them.
- **B6** Body states, day and night, side by side: hit flash, damage Lv1 / Lv2 (especially a RED-rim goat), spawn blink trough, super-aim
  with the fuse ring, the charge pose (does the flame trail have a rim?).
  - Pass: the team reads in every state.
  - Pass: "damaged" still reads as damaged on a RED-rim goat.
  - Pass: the fuse ring is not mistaken for the rim.

### C. No regressions
- **C1 Tags (WK-186 / WK-223 / CD10-02).** Same seeds, `GB_WK244=0` vs `1`, Rocketball + Dropshot recordings. Measure:
  - tag switches per tag-second,
  - flip-back share,
  - tag-over-goat frames,
  - tag-over-ball frames.

  Pass: each is within the run-to-run noise of two `=0` runs (or within ±10 % if noise is smaller). Run this on the same harness and seeds
  the CD10-02 WK-186 on/off check uses, so the two answers don't confound each other.
- **C2 Legend / tip banner (WK-141 / WK-197 / WK-243).** Stage-1 stills on BEACH and LONG HAUL: no rim, token or new element enters the
  legend, the "SPIKE IT OVER THE NET" banner or the KO credit chip rects. The banner contrast measure is unchanged.
- **C3** Goal → GO stays ≤ 2.8 s game time (WK-124). The suit-up stroke runs inside the pop window.
- **C4** Brawl and Trials have no rim (eval `wk244` state on a Brawl goat + a still).
- **C5** Frame time: median 2V2 frame time with 4 rims vs `GB_WK244=0` differs by ≤ 0.3 ms.
- **C6** The sports bot batch (§5 skins only) has goals/min, motion health (`stuck_episodes`, `underside_bounces`) and airborne/boost share
  within noise. Skins are cosmetic; this proves nothing else moved.

### D. Felt (creative director, rendered, human-style input)
- **D1** 3 Rocketball + 2 Dropshot matches with new goats on both teams, including one set Z match.
  - Report any "who's on my side?" moment: target **0** with tags on.
  - Report whether airborne / boosting share for humans holds vs CD10 (sports seats burned the tank, the CD10-05 context).
- **D2** Contact read: in the same matches, any moment where rims touching looked like a hit that didn't happen (a goat or the ball).
  Target 0 that the CD would call "that should have hit".

### Fallback triggers (decided now, before data)
| Result | Action |
|---|---|
| A, B, C, D pass | Ship rim (`wk244_team_kit = 1`) |
| B2 tags-OFF set Z < 95 % (rim too weak vs body hue) but C / D2 pass | Ship **rim + jetpack** (`= 3`), re-run B1-B3 set Z only |
| D2 fails (contact lie) or C1 / C5 fail and a tuning pass (rim 3.5 → 2.5 px, keyline 1.5 → 1.0) doesn't fix it | Ship **jetpack alone** (`= 2`), re-run B1-B3. It must still hit B2 tags-ON ≥ 98 % / set Z 100 % |
| Both kits fail B2 tags-ON | Stop. Escalate to the director with the stills. The floor is option E (6 goats), which does not meet the owner's ask |

### 8.B results (2026-11-22, orchestrator scoring of the blind run on the e18708d build)
Run: 20 no-context helpers, each half of one folder, one look per frame, no zoom, keys unseen; 223 frames x 10 folders = 8,850 probes
(answers tools/out/wk/WK-244c/blind_answers_2026-11-22.txt; scorers tools/out/wk/WK-244c/scoring/score.py + grey.py). Probe/key order
checked: 0 mismatches. side_separable frames scored separately (nonsep = teams not split by court side, the real test).

| Set | Overall | Set Z | nonsep | Bar | |
|---|---|---|---|---|---|
| B2 tags ON, normal | 885/885 100 % | 219/219 100 % | 450/450 100 % | >= 98 % / Z 100 % | **PASS** |
| B2 tags OFF (rim alone), normal | 879/885 99.3 % | 215/219 98.2 % | 448/450 99.6 % | >= 95 % / Z >= 95 % | **PASS** |
| B3 grey, "thicker side" grouping, tags OFF | 673/885 76.0 % | 165/219 75.3 % | 312/450 69.3 % | >= 95 % | **FAIL** |
| (B3 grey, tags ON, same question) | 700/885 79.1 % | 181/219 82.6 % | 313/450 69.6 % | report | - |
| tags OFF deutan / protan / tritan (report; the B3 bar is the dE) | 97.4 / 95.8 / 97.1 % | 98.2 / 93.6 / 92.7 % | 95.8 / 94.4 / 96.9 % | report | - |
| tags ON deutan / protan / tritan | 97.4 / 95.6 / 98.8 % | 98.2 / 96.3 / 96.3 % | 94.9 / 94.0 / 98.7 % | report | - |

Tags-OFF normal misses: 6 (4 tumbling goats, 2 scrum; LONG HAUL 4, MINEFIELD 2). Grey: helpers saw no thickness difference at couch scale;
answers came from court side (sep 83 % vs nonsep 69 %, near chance), so the +4 px home crescent is NOT a usable non-hue cue at 960x540.
B3 rim-pixel dE2000 was not measured yet. Ruling: DECISIONS 2026-11-22 (WK-244c B-gate).

### 8.B results, round 2: lightness-coded rim (2026-11-22, build e1310cd; RED #bd033f L* 40, BLUE #c9dffe L* 88)
Fresh live captures (224 frames x 5 folders, 896 goats/folder, 480 nonsep), 10 no-context helpers, keys unseen
(answers tools/out/wk/WK-244c/blind2_answers_2026-11-22.txt; scorer scoring/score2.py). Grey = restated question (shared rim shade, grouping).

| Folder (tags OFF) | Overall | Set Z (Z+Zd) | nonsep | worst court | Round 1 overall / Z | Bar |
|---|---|---|---|---|---|---|
| normal | 98.1 % | 98.4 % | 97.9 % | BOX 97.3 | 99.3 / 98.2 | >= 95 / Z >= 95: **PASS** |
| grey (shared shade) | 80.5 % | 79.9 % | 74.2 % | MINEFIELD 71.4 | 76.0 / 75.3 (thickness q.) | >= 95 overall + nonsep: **FAIL** |
| deutan | 93.3 % | 91.3 % | 91.2 % | BOX 90.2 | 97.4 / 98.2 | report (worse) |
| protan | 89.1 % | 87.5 % | 85.8 % | MINEFIELD 83.0 | 95.8 / 93.6 | report (worse) |
| tritan | 97.4 % | 98.2 % | 96.9 % | MINEFIELD 95.1 | 97.1 / 92.7 | report |

Rim-pixel dE2000 passed every B3 line, yet the perceptual read got WORSE for deutan / protan and grey only reached 80 %: the dark RED rim
sits against the chocolate keyline and the goats' own dark outline, so at couch scale it reads as "a thick outline", not a ring (helpers:
"light ring vs barely a ring"; misses cluster on the dark courts MINEFIELD / THE BOX). Lesson: a pixel dE between the two rims does not
measure whether the rim is SEEN against its own neighbours. Ruling: DECISIONS 2026-11-22 (WK-244c round 2).

---

## 9. Docs to supersede when this ships
- DECISIONS 2026-11-14 "SPORTS TEAM COLOURWAYS": superseded (goat ≠ team; `TEAM_SKINS` becomes the cold-boot / default list).
- `docs/briefs/herd_expansion_2026-11-21.md` §5.5 ("MOPE never", "IMP RED later" ...): superseded.
- `docs/specs/herd_lobby_10_2026-11-21.md` §1 sports bullet, §8 `TEAM_SKINS` row, §9 Q1: answered here.
- `docs/specs/wk203_couch_stays_seated_2026-11-20.md` §1 row "Into a SPORTS lobby from a non-sports lobby" and §2.4: goats kept; teams
  per §4.
- `COUCH_CONVENTIONS.md` CC-4.7 wording (§4); CC-8.3 add "in sports the team is worn as a rim; the body keeps the identity colour".
- `HerdLobby.gd` header comment, `SportsMode.gd` `TEAM_SKINS` comment, BACKLOG WK-47 (note: the team variant is WK-244).

## 10. Build order (suggested; producer owns)
1. **Memory first (§4), shippable on its own with `wk244_all_goats = false`.** Store each seat's chosen goat as its remembered goat.
   While the sports roster is still the 4 colourways, a sports lobby that can't seat a remembered goat *displays* a team-default goat for
   that lobby but does **not overwrite** the remembered one. Brawl → Rocketball → Trials then gives MOPE back in Trials (the CD10-01
   "isn't remembered when you come back" half), with no team-read risk.
2. The rim shader + Tuning block behind `wk244_team_kit` (default 0), then the TEAM row, the token dress and the §5 CPU picks. Turn on
   `wk244_all_goats` and `wk244_team_kit = 1` **together**, and only after §8 B passes, so a sports match never runs all-10 without a team
   carrier.
3. §8 A-D capture + measurement, the CD felt pass (D), and the fallback by the trigger table.

### 8.B results, round 3 (kit 3 team jetpack, 2026-12-06)
Set blind3v2 (5d9ab18; fresh capture b_raw8 on seeds 80000-80015; final masks c51bb4d + dmg tint 6aad7f0; P1 SHIP 2d02328, P4' PASS dcfe131).
221 frames x 5 folders, 883 probes (424 nonsep); 10 no-context testers (2 per folder), keys unseen; answers
tools/out/wk/WK-244c/blind3v2_answers_2026-12-06.txt; scorer scoring/score3v2.py (grey = grouping by pack_group); score blind3v2_score.txt.

| Folder | all | Z | nonsep | bar (DECISIONS 43223a7) | result |
|---|---|---|---|---|---|
| normal | 100.0 % | 100.0 % | 100.0 % | >= 95 all + Z | PASS |
| grey (same jetpack?) | 83.0 % | 83.8 % | 78.8 % | >= 95 all + nonsep | **FAIL** |
| deutan | 99.1 % | 98.6 % | 99.1 % | >= 95 all | PASS (round 2: 93.3) |
| protan | 98.6 % | 99.5 % | 98.1 % | >= 95 all | PASS (round 2: 89.1) |
| tritan | 100.0 % | 100.0 % | 100.0 % | >= 95 all | PASS |

Grey by court: BEACH 98.2, THE BOX 85.7, LONG HAUL 76.4, MINEFIELD 71.3 %. Grey confidence: guessed 469 / unsure 334 / sure 80 of 883
(normal: sure 639 / unsure 228 / guessed 16). Read: hue carries the team for every dichromacy now, but the stripe-vs-solid pattern does
not read in luminance at couch scale on the darker / busier courts. Per the round-2 ruling, a miss -> option review, no fourth tint pass.
