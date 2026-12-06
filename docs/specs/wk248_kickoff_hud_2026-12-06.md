# WK-248 UX spec: clear the kickoff (HUD never covers the ball toss or the charge lanes)

**Owner:** ui-ux-designer (this spec) -> gameplay-programmer (build) -> ui-ux-designer (rendered review).
**Source:** WK-CD11 finding CD11-01 [P1] (`docs/audit/2026-11-22_cd11_playthrough.md`), owner ruling 2026-11-22 (kickoff gates
removed, so instant goals decide the point; `Tuning.sports_kickoff_rule = 0`).
**All px are 1920x1080 canvas px** (the project's base viewport; `canvas_items` stretch scales them to any window). **All times are
seconds of game time.** GO = the frame `PartyMatch._bounce_go()` runs (state COUNTDOWN -> COMBAT).

---

## 0. The design in one paragraph

Today the countdown digits and the KICK OFF! / SERVE! / BOUNCE! word sit at screen centre, which is where the ball spawns on most
courts. The MATCH POINT plate sits in the top band, which is where THE BOX tosses the ball. In the new layout kickoff HUD lives in
only two places:
1. **The HUD rail.** This is the score chip's band, y 43-135. The play field never reaches it. MATCH POINT / GOLDEN GOAL become
   **chip wings** that slide out from behind the score chip.
2. **The Call Spot.** It is computed per kickoff so that it sits clear of a predicted **Kickoff Zone**: the ball's toss path plus
   every goat's charge lane. On every court I measured it lands in the lower centre of the court (y 730-790). The 3-2-1 digits and
   the KICK OFF! word share it, so the eye never jumps.

The word gets a shorter, bouncier life. It is gone by GO + 0.60 s, before the earliest first touch I measured (0.61 s), and it
shrinks away from the play instead of blowing up into it.
Nothing else moves on screen from GO until first touch + 1.0 s.

---

## 1. Evidence (measured rendered, port 9101, 1920x1080, 2026-12-06)

A scratch probe logged every frame from the countdown to GO + 3 s: ball and goat screen circles, every HUD rect, and first touch
from `SportsMode.kickoff_stats()`. The probe was injected at runtime and is not repo code. Frames are under `tools/out/wk/WK-248/`,
which is gitignored, so they are local evidence only: `box_k*_*.png`, `clean_k2_*.png` (HUD hidden), `pitch_k1_*`, `haul_k1_*`,
`beach_k1_*`, and the mockups `mock_box_mp_go000(_540).png` and `mock_box_gg_go050.png`.

| Court (zoom) | Ball spawn, r | Toss apex (centre y) | 2v2 slots | First touch | What covers what today |
|---|---|---|---|---|---|
| THE BOX (0.9) | (960, 342), r 54 | 204-205 (top 151; ceiling face ~153) | (464, 255/429), (1456, 255/429), body r 40 | 0.61 s, 1.07 s (bots); CD11 1.07-1.33 s | The MATCH POINT plate (x 704-1216, y 186-305) overlaps the ball from GO to **GO+0.57 s**, the whole rise and apex, and stays up until GO+0.75. When untouched, the ball falls into KICK OFF! (x 673-1246, y 464-616) from GO+0.55. Charge lanes enter the word at ~GO+0.66. On stage 1 the legend rows (y 120-182 / 185-249) sit on the apex |
| CENTER PITCH (0.675) | (960, 540), r 41 | 380 | (498, 441/639), (1422, 441/639), r 30 | 0.97 s | The ball is **inside** KICK OFF! from GO to ~GO+0.27, and inside the "3/2/1" digits (x 925-995, y 464-616) for the **whole 1.05 s countdown** |
| LONG HAUL (0.6) | (960, 510), r 36 | 393 | (549, 422/598), (1371, 422/598), r 26 | 1.85 s (ball fell untouched to y 903) | Ball behind the digits for the whole countdown and behind KICK OFF! until ~GO+0.2. The untouched fall later crosses where the word was |
| DROPSHOT BEACH (0.675) | (960, 367), r 57, served right/down | n/a | (352, 776), (521, 675), (1568, 776), (1399, 675) | 1.50 s | The served ball passes behind SERVE! (x 758-1161, y 464-616) from ~GO+0.2 until it fades. The MATCH POINT plate sits over the serve column (CD11 `CD11_ds1_ko10_*`) |
| Brawl MEADOW (CD11 `CD11_m1_c005_0.png`) | n/a | n/a | goats on the spawn platform at screen centre | n/a | BOUNCE! hides P1 (PUFF) completely at GO |

Current timings (code): the countdown is 3 x `Tuning.countdown_beat` (0.35) = 1.05 s. KICK OFF! = `POP_IN` 0.15 + `BOUNCE_HOLD` 0.4 +
`POP_OUT` 0.2. It is up **GO -> GO+0.75** and grows to 1.25x as it fades (x 603-1316, y 445-634), which pushes it further into the
lanes. The WK-110 plate pops on the countdown's first beat and lasts 0.15 + `wk110_banner_hold` 1.45 + 0.2 = 1.80 s, so it is up
**until GO+0.75**.

---

## 2. The Kickoff Zone (KZ): what must stay clear

The KZ is computed **once per kickoff, on the frame the state becomes COUNTDOWN**, in canvas px. It is the union of:

1. **Ball sweep.** Circles of radius `ball_r_screen + wk248_kz_pad_px` (24) along every predicted ball path, sampled every 1/30 s
   from t = 0 to `wk248_kz_horizon_s` (0.75 s = the call's 0.60 s life + 0.15 margin). Paths come from a new mode seam (§7.2):
   - **Rocketball:** two paths, toss `-sports_kickoff_toss_min` and `-sports_kickoff_toss_max` straight up, gravity = the field
     gravity at the ball x `sports_kickoff_hang_gravity`, clamped at the ceiling face. **No touch is assumed.** The untouched drop
     is real (THE BOX k1 fell to y 845 by GO+0.9; LONG HAUL to y 903).
   - **Dropshot:** one path, the serve vector `(side x DROPSHOT_SERVE_SPEED_X, DROPSHOT_SERVE_SPEED_DOWN)` with the same side rule
     `on_combat_start` uses.
   - **Brawl / Trials:** no ball.
   - It always includes the ball's spawn circle, which is the countdown's ball.
2. **Charge lanes.** For each goat, a capsule from its spawn (kickoff slot) to the ball spawn. Radius =
   `body_r_screen x wk248_goat_draw_mult (1.7) + wk248_kz_pad_px`. The 1.7 is the drawn goat with horns, jetpack and fuel arc. It
   equals the WK-226b grow (1.15 x 1.5).
3. **Brawl / Trials spawn blooms** (instead of 1 and 2). One circle per goat at its spawn, radius
   `body_r_screen x 1.7 + 24 + max(120, wk248_brawl_grow_world (300) x camera zoom)`. That covers the first ~0.6 s of flight from
   any spawn.

The KZ is a prediction used for **placement**. The live guard (§3.4) and the QA checks (§8) use the **real** ball and goats.

---

## 3. Element by element

### 3.1 Countdown digits "3 / 2 / 1" -> the Call Spot

- **Position:** the Call Spot (§3.3), computed at COUNTDOWN start. All three digits and the call use the **same centre**, so the
  first digit is never drawn anywhere else, not even for one frame.
- **Size:** unchanged, `BannerCenter` 132 px, outline 20, white (x the spot's scale if a scaled candidate was picked).
- **Motion:** unchanged per beat (scale 0.3 -> 1.0, 0.15 s, TRANS_BACK / EASE_OUT, held until the next beat). Audio unchanged
  (`EventBus.countdown_tick`).
- **Why:** the formation and the ball must be readable **during** the countdown so a player can plan the race. On CENTER PITCH and
  LONG HAUL the digits currently sit on the ball for all 1.05 s.

### 3.2 KICK OFF! (Rocketball) / SERVE! (Dropshot) / BOUNCE! (Brawl, Trials) -> the Call Spot, 0.60 s, shrinks away

- **Position:** the Call Spot, the same centre as the digits.
- **Size:** `BannerCenter` 132 px, outline 20, gold `#ffd23f` (`PartyMatch.GOLD`). The candidate scale is applied as a **font size**
  (round(132 x s), outline round(20 x s)), not a node scale, so the text stays crisp.
- **Motion** (total **0.60 s**; today 0.75 s):

| Phase | t from GO | What |
|---|---|---|
| Pop | 0.00-0.12 | scale 0.5 -> 1.0, TRANS_BACK / EASE_OUT (peak overshoot <= 1.08); alpha 1 from frame 0 |
| Land squash | 0.12-0.22 | scale (1.12, 0.88) -> (1.0, 1.0), TRANS_ELASTIC / EASE_OUT. The bounce identity: the word lands like a goat on a trampoline |
| Hold | 0.22-0.42 | still |
| Exit | 0.42-0.60 | scale 1.0 -> 0.75, alpha 1 -> 0, and **drifts 30 px AWAY from the KZ** (down for a spot below the KZ, up for a spot above it). TRANS_QUAD / EASE_IN |

  The exit **never grows**. Today's 1.25x exit grows into the lanes. The **reserved rect** that placement tests is the rest rect x
  `wk248_reserve_scale` (1.10) about the centre, plus the 30 px drift on the far side. Every animated frame fits inside it.
- **Audio:** unchanged (`EventBus.combat_started` whistle at GO). Nothing new.
- **Why it still feels juicy:** the word is still 132 px, gold and slammed, and the landing squash adds bounce. Being away from the
  goats makes it *read better*, because it never fights a goat sprite for contrast (see `mock_box_mp_go000_540.png`: at 960x540 it
  is the clearest thing on screen). It is gone 0.01 s before the earliest first touch measured (0.61 s), so the decisive second
  plays on a clean court.

### 3.3 The Call Spot: placement algorithm

Inputs: the KZ, the reserved size W x H of the call at scale s (W = 573 x s x 1.10, H = 152 x s x 1.10 + 30 for KICK OFF! at 132 px;
measure the real label for SERVE! / BOUNCE!), and the **legal area**:
- x in [77, 1843] (TV safe line, `Tuning.tv_safe_inset`);
- y from **rail bottom + 12** (147; or the stage-1 legend's lowest row bottom + 12 when the legend is top-docked, §3.6) to **1037**
  (the safe line);
- minus every HUD block rect: the score chip and wings, Brawl corner cards (`MatchHUD.card_rect(i)`), the legend rows.

Search:
1. x = the ball spawn's screen x (960 on every measured court). In Brawl / Trials, x = the screen centre.
2. For s in `wk248_call_scales` = [1.0, 0.85, 0.7]: test centres y = 540 + 12k, alternating **down first** (+12, -12, +24, -24, ...)
   out to +-`wk248_search_max_dy_px` (420). Take the first reserved rect that is inside the legal area and intersects no KZ circle
   or capsule.
3. If nothing fits even at 0.7: use the **RAIL STAMP** fallback. The call is drawn as a gold `BannerCenter` 64 px word on a
   `ToyHudPlate` that exactly covers the score chip rect (407 x 92 at x 757, y 43), with the same 0.60 s motion. The score is
   hidden for 0.6 s, which is acceptable because the countdown just showed it. The rail is never play space, so this is always legal.
4. Log `{kind: "low"|"high"|"scaled"|"rail", centre, scale}` to the QA readout (§7.4).

**Expected results** (offline run of the algorithm on the measured logs, untouched prediction, s = 1.0):

| Court | KZ y extent | Call centre | Reserved rect |
|---|---|---|---|
| THE BOX | 126-696 | (960, 780) | x 645-1275, y 696-864 (under the mid bumpers, above the trampoline at ~893) |
| CENTER PITCH | 315-714 | (960, 768) | x 645-1275, y 684-852 |
| LONG HAUL | 333-666 | (960, 732) | x 645-1275, y 648-816 |
| DROPSHOT BEACH | 286-851 (side lanes) | (960, 768) | x 645-1275, y 684-852 (over the net's upper half; the serve goes sideways, away from it) |

The spot is chosen once, at COUNTDOWN start, and **never moves during the countdown or the call**: a moving word draws the eye.

### 3.4 Live guard (a safety net, not the design)

From GO until the call has finished its exit, each frame: if the live ball circle (r + `wk248_guard_margin_px` 48) or any live goat
circle (body r x 1.15 + 48) intersects the call's reserved rect, start the exit now. Use a fast exit: alpha -> 0 in
`wk248_guard_out_s` (0.06 s), no drift. Count it in `guard_trips`. With correct placement this should almost never trip (accept
check A5). If it trips often on a court, that court's prediction is wrong; fix the prediction, not the guard.

### 3.5 MATCH POINT / GOLDEN GOAL plate -> chip wings on the HUD rail

The WK-110 `TensionPlate` in `TopBand` (y 190-300) is retired while `wk248_on`. The same `SportsMode.tension_banner()` dictionary now
drives one or two **wings** that are docked to the score chip:

- **MATCH POINT (one team at cap-1):** **one wing on that team's side of the chip.** RED is the left wing, BLUE the right one (the
  chip's red half is on the left).
  - Plate: new theme variation `ToyHudWing`, a copy of `ToyHudPlate` (cream 0.97, chocolate 5 px rim, radius 22, shadow 8) with
    content margins L 22 / T 4 / R 22 / B 6.
  - Height = the chip's height (92), top = the chip's top (43; read the chip's live rect, which WK-216 sets at runtime).
  - **Tucked 18 px behind the chip**, drawn below it, so the wing reads as part of the chip.
  - Content, two lines, centred:
    - line 1 = "MATCH POINT" (`BannerTop`, **40 px**, outline 10, white) + 14 px gap + the team pill (`ToyIdPill` via
      `ToyKit.id_pill`, team name `ToyIdLabel` **30 px**, outline 6);
    - line 2 = the sub, e.g. "NEXT RED GOAL WINS" / "NEXT RED POINT WINS" (`TextDark`, **28 px**, the studio floor).
  - Width = content + margins. Measured mock: RED wing x 330-775 (445 incl. the tuck); BLUE mirrors to x 1146-1591. Both are inside
    the 77 px safe line.
  - Colour is never the only carrier: the side, the pill text and the sub-line all name the team.
- **GOLDEN GOAL / GOLDEN POINT (both at cap-1):** **two wings, one line each**, gold title colour `wk110_golden_color` 40 px with
  outline 10. The left wing reads "GOLDEN GOAL", the right one "NEXT GOAL WINS", so the rail reads
  `GOLDEN GOAL [RED 5 TO 6 5 BLUE] NEXT GOAL WINS` left to right. Both wings get the **same width** (the wider of the two) for
  symmetry. Mock: x 450-775 / 1146-1537 before equalising (`mock_box_gg_go050.png`).
- **Motion:**

| Phase | When | What |
|---|---|---|
| Slide out | countdown start (the "3" beat, same moment as today; the WK-110 sting `EventBus.sports_tension` fires here, unchanged) | from x offset 60 % of its width toward the chip (hidden behind it) to rest, 0.22 s TRANS_BACK / EASE_OUT; alpha 0 -> 1 over the first 0.08 s |
| Punch | at 0.22 s | the team pill (MATCH POINT) or each title (GOLDEN) scales 1.0 -> 1.15 -> 1.0, 0.25 s TRANS_ELASTIC. The chip's match-point half(s) flare at modulate 1.7 -> 1.0 over 0.5 s (the `_score_pop` look, no digit change) |
| Hold, **frozen** | until first touch + `wk248_wing_hold_after_touch_s` (1.0) or GO + `wk248_wing_max_s` (3.0), whichever comes first | **no movement, scale or alpha change at all** from GO until it leaves. Motion near the action pulls the eye during the decisive second |
| Slide in | then | back behind the chip, 0.20 s TRANS_QUAD / EASE_IN; alpha -> 0 over the last 0.08 s. Silent |
| Goal inside the hold | STAGE_END | hide now (today's `_hide_tension_now` behaviour) |

  Total on screen: 1.05 s of countdown + at least 1.6 s. That is longer than today's 1.80 s, and none of it is over the court.
- **Why:** the rail (y 43-135) is above every court's ceiling face. Measured faces: THE BOX ~153, CENTER PITCH 142. The ball cannot
  go above the face, so a wing can never cover it. The tension now sits next to the score it is about, which is how a TV sports bug
  shows it.

### 3.6 Stage-1 controls legend (sports top dock)

On THE BOX the top-docked rule row (y 120-182) and chip strip (y 185-249) sit exactly on the toss apex (ball top 151). The WK-156
fade is reactive (0.12 s), so the ball is under half-faded chips for most of its rise (CD11 `CD11_rb1_ko01_*`).

- **Rule:** at stage load (sports stage 1), test the top-dock row rects (each chip's layout rect, not the full-width row container)
  against the KZ. If any intersects, **dock the legend at the bottom** instead:
  - chip strip bottom on the safe line, so strip y 973-1037;
  - gold rule row directly above it at y 908-970 (gap `sports_legend_rule_gap`);
  - a second strip (mixed-couch SUPER row, WK-29) above the rule row.
  - This uses the same edge margins as the top dock (sports has no corner cards).
  - On THE BOX this puts the legend over the floor dirt, below the trampoline surface (~893), so it is outside play.
- The dock is chosen once at stage load, with **no motion at GO**.
- From the measured KZ, only THE BOX flips to the bottom. CENTER PITCH (KZ top 315), LONG HAUL (333) and BEACH (286) keep the top
  dock, which is below their apex.
- The WK-156 goat / ball fade stays as the in-play behaviour after first touch.

### 3.7 Brawl (and Trials): BOUNCE! and the countdown

- `MatchHUD.show_center` (and `TrialsHUD.show_center`) route the countdown digits and "BOUNCE!" to the same Call Spot, using the
  spawn-bloom KZ (§2.3) and the same motion (§3.2).
- Legal area: the corner cards (`card_rect(0..3)`) are blocks.
- MEADOW (CD11 c005): the goats are on the centre platform (y ~540), so the spot lands below the bloom (expected centre y ~800-820),
  clear of the bottom corner cards (y 937-1037 at x 77-317 / 1603-1843).
- **Brawl MATCH POINT top line** (`PartyMatch._flush_match_point_banner` -> `MatchHUD.show_top`, hold 1.2): keep it in TopBand. From
  COUNTDOWN until GO + 1.0, also feed the KZ circles to `_wk226b_dodge_top` as extra `blocks`. The existing slide / lower / dim
  dodge then keeps it off the spawn blooms with no new motion grammar.

### 3.8 Unchanged (checked, already compliant)

- The GOAL! / OWN GOAL! banner and the team flash: they ride the goal freeze and pop out on the "3". They are pre-GO, so allowed.
- The score chip.
- Identity tags (`PlayerPips`) and fuel arcs: these belong to the goat, not floating HUD.
- Off-screen bubbles: none exist at kickoff.
- The WK-231 OPEN! call: gates are off (`sports_kickoff_rule` 0).
- TIEBREAKER! / SUDDEN DEATH!: these are not kickoff calls. They keep CenterBox and are shown while frozen.

---

## 4. THE KICKOFF RULE (for every future banner)

> **From the first countdown beat until first touch + 1.0 s** (Rocketball, Dropshot), **or GO + 1.0 s** (Brawl, Trials), no HUD
> element with effective alpha > 0.2 may overlap:
> (a) the ball (r x 1.0);
> (b) any goat (body r x 1.15);
> (c) before GO, the predicted Kickoff Zone.
>
> Kickoff HUD may live in only two places:
> - **the HUD rail** (the score chip's band, y 43 to the chip bottom, 135 at 1080p);
> - **the Call Spot** (§3.3).
>
> From GO to first touch + 1.0 s **nothing moves on screen except the call itself** (no pulses, slides or count-ups).
>
> A new round-start word goes through the Call Spot. A new kickoff fact goes on the rail as a wing. Neither may invent a third
> place.

Corollary for the camera / level designers: every soccer / Dropshot court must frame its ceiling face at screen y >= 136. If not,
the rail overlaps play, and that court's camera is the thing to fix.

---

## 5. States

| State | Behaviour |
|---|---|
| 2v2 (4 goats) and 1v1 (1 human + 1 CPU: `slots_1v1`, the goat at the ball's height) | The KZ is computed from whatever slots are used. The 1v1 lane is a flat capsule at ball height, so the spot still lands low |
| Stage 1 (legend up) | §3.6 picks the dock first. The Call Spot treats the legend rows as blocks |
| Normal kickoff | Digits + call at the Call Spot. No wing |
| MATCH POINT | One wing (§3.5) + digits + call |
| GOLDEN GOAL | Two wings + digits + call |
| Dropshot | Same, with SERVE! and the serve path |
| No room anywhere | RAIL STAMP over the chip (§3.3 step 3). The wing (if any) stays, since the stamp covers the chip, not the wing |
| Pause mid-countdown / mid-call | The tweens pause with the HUD. On resume, same spot and same remaining time. The spot is never recomputed mid-kickoff |
| REMATCH / CHANGE COURT | Fresh KZ per kickoff; nothing cached across stages |
| Pad hot-plug during the countdown | No effect (no focusable UI here) |
| First frame after the STAGE_END -> COUNTDOWN transition | The "3" is at the Call Spot on its first drawn frame, and the wing is at its slide-out start pose (hidden behind the chip) |

---

## 6. Legibility (couch distance)

| Text | 1080p | 960x540 |
|---|---|---|
| Digits / KICK OFF! / SERVE! / BOUNCE! | 132 px (min 92 at the 0.7 scale) | 66 px (min 46) |
| Rail stamp fallback | 64 px | 32 px |
| Wing title (MATCH POINT / GOLDEN GOAL / NEXT GOAL WINS) | 40 px, outline 10 | 20 px |
| Wing team pill | 30 px | 15 px |
| Wing sub-line | 28 px (studio floor) | 14 px |

Checked on `mock_box_mp_go000_540.png`: every word reads at 960x540, sub-line included.

---

## 7. Build notes (gameplay-programmer)

### 7.1 Files and nodes

- `scenes/ui/SportsHUD.tscn`:
  - Add `Root/CallSpot` (Control, anchors top-left, size 0, `mouse_filter` IGNORE) with child `CallLabel` (Label, `BannerCenter`,
    centred). Code sets `CallSpot.position` to the spot centre, `CallLabel.position = -CallLabel.size / 2` and
    `pivot_offset = size / 2`.
  - Add `Root/ChipWingL` and `Root/ChipWingR` (PanelContainer, `ToyHudWing`) **as siblings before `ScoreChip`**, so they draw behind
    it. Each holds VBox{ HBox{ Title (`BannerTop` 40, outline 10), Pill (`ToyIdPill`){ Team (`ToyIdLabel` 30, outline 6) } },
    Sub (`TextDark` 28) }.
  - Leave `TopBand/TensionPlate` in the scene, hidden while `wk248_on` (A/B arm).
- `scenes/ui/MatchHUD.tscn` (+ `TrialsHUD.tscn` if it has its own centre banner): the same `Root/CallSpot/CallLabel`.
- `assets/ui/theme.tres`: new variation `ToyHudWing` (§3.5).
- `src/ui/SportsHUD.gd`:
  - In `show_center`: when `Tuning.wk248_on` and (state COUNTDOWN with a digit text, or text == "BOUNCE!"), call the new
    `_show_call(text, color)`. Everything else keeps the existing CenterBox path. **No PartyMatch call sites change.**
  - Compute the spot on the first COUNTDOWN frame (the same hook as `_poll_tension`).
  - `show_tension` drives the wings instead of the plate.
  - Poll `mode.kickoff_stats()["first_touch_t"] >= 0` each COMBAT frame for the wing's retract timer and the QA window.
- `src/ui/MatchHUD.gd` / `TrialsHUD.gd`:
  - The same `_show_call` routing.
  - `_wk226b_dodge_top` gets the KZ circles' bounding rects as extra `blocks` from COUNTDOWN to GO + 1.0.
- `src/ui/ControlsLegend.gd`: in `_dock_top()` on sports stage 1, call a new `_dock_bottom_sports()` when any chip layout rect hits
  the KZ (the HUD exposes `kickoff_zone_hits(rect)`). The rows keep their order: rule row above the strip.
- New **`src/ui/KickoffZone.gd`** (RefCounted with static funcs; **preload it as a const, no `class_name`**, the same pattern as
  `ToyKit`, so no class-cache rebuild is needed):
  - `build(runner, horizon_s) -> Dictionary` returns `{circles: [Vector3(x, y, r)], capsules: [[Vector2 a, Vector2 b, float r]]}` in
    canvas px. World -> canvas via `get_viewport().get_canvas_transform()`.
  - `hits(kz, rect: Rect2) -> bool`.
  - `find_spot(kz, size: Vector2, blocks: Array, legal: Rect2, x: float) -> Dictionary` returns `{centre, scale, kind}`.
  - Pure and cheap: about 50 circles + 4 capsules x about 70 candidates, run once per kickoff.

### 7.2 Mode seam (UI shows state, never owns it)

- `GameMode.kickoff_ball_paths(runner, horizon_s, step_s) -> Array` (of `PackedVector2Array`, world). The default `[]` covers Brawl
  and Trials.
- `SportsMode` implements it from the **same** constants `on_combat_start` uses: the toss min / max, `sports_kickoff_hang_gravity`,
  and the Dropshot serve vector and side rule. Factor the side rule into a helper both call, so the prediction cannot drift from the
  real serve.
- Gravity: the field gravity the Ball reads (GravityField), at the spawn point.
- The ball radius comes from `Ball.radius` x the canvas scale. Goat radius comes from `_radius`, the same source WK-226b / WK-156 use.

### 7.3 Tuning block (new, `src/core/Tuning.gd`)

```gdscript
# --- WK-248 clear the kickoff (CD11-01). Read by src/ui/KickoffZone.gd, SportsHUD.gd, MatchHUD.gd, TrialsHUD.gd, ControlsLegend.gd.  # WK-248
var wk248_on: bool = true                      # false = pre-WK-248 placement (centre call, top-band plate, top-docked legend)  # WK-248
var wk248_kz_horizon_s: float = 0.75           # s of predicted ball / lane sweep (= call life 0.60 + 0.15)  # WK-248
var wk248_kz_pad_px: float = 24.0              # px clearance around every KZ shape (1080p)  # WK-248
var wk248_goat_draw_mult: float = 1.7          # body radius -> drawn goat (horns, jetpack, fuel arc); = WK-226b grow  # WK-248
var wk248_brawl_grow_world: float = 300.0      # world px a Brawl / Trials goat may fly in the horizon (x zoom, min 120 px)  # WK-248
var wk248_brawl_grow_min_px: float = 120.0     # WK-248
var wk248_call_scales: Array = [1.0, 0.85, 0.7]   # call candidate scales (applied as font size)  # WK-248
var wk248_reserve_scale: float = 1.10          # reserved rect = rest rect x this (+ exit drift)  # WK-248
var wk248_search_step_px: float = 12.0         # WK-248
var wk248_search_max_dy_px: float = 420.0      # WK-248
var wk248_call_pop_s: float = 0.12             # WK-248
var wk248_call_pop_from: float = 0.5           # WK-248
var wk248_call_squash: Vector2 = Vector2(1.12, 0.88)   # WK-248
var wk248_call_squash_s: float = 0.10          # WK-248
var wk248_call_hold_s: float = 0.20            # still hold after the squash (pop 0.12 + squash 0.10 + hold 0.20 + out 0.18 = 0.60)  # WK-248
var wk248_call_out_s: float = 0.18             # WK-248
var wk248_call_out_scale: float = 0.75         # the exit shrinks (never grows into the lanes)  # WK-248
var wk248_call_out_drift_px: float = 30.0      # exit drift, away from the KZ  # WK-248
var wk248_guard_margin_px: float = 48.0        # WK-248
var wk248_guard_out_s: float = 0.06            # WK-248
var wk248_rail_stamp_px: int = 64              # fallback call on the score chip  # WK-248
var wk248_wing_tuck_px: float = 18.0           # wing tucked behind the chip  # WK-248
var wk248_wing_in_s: float = 0.22              # WK-248
var wk248_wing_out_s: float = 0.20             # WK-248
var wk248_wing_hold_after_touch_s: float = 1.0 # WK-248
var wk248_wing_max_s: float = 3.0              # s after GO the wing leaves if nobody touches  # WK-248
var wk248_wing_title_px: int = 40              # WK-248
var wk248_wing_team_px: int = 30               # WK-248
var wk248_wing_sub_px: int = 28                # WK-248
var wk248_legend_auto_dock: bool = true        # sports stage-1 legend docks bottom when its top rows meet the KZ  # WK-248
var wk248_qa_alpha: float = 0.2                # effective alpha above which a HUD rect counts as covering (QA readout)  # WK-248
```

`wk110_banner_hold` stops driving the plate while `wk248_on`; leave it in place for the off arm.

### 7.4 QA readout (gbplay eval)

`SportsHUD.wk248_log` / `MatchHUD.wk248_log` keep the last 32 kickoffs. Each entry:

`{stage, court, format, kind, centre, scale, kz_bounds, guard_trips, go_msec, first_touch_t, wing: {kind, side, shown_t, hidden_t},
frames: n, overlap_frames: n, max_overlap_px2: f, worst: {t, hud_node, what}}`

- The HUD fills `overlap_*` itself each frame from COUNTDOWN start to first touch + 1.0 s (Brawl: GO + 1.0).
- It intersects every visible kickoff-HUD rect with effective alpha > `wk248_qa_alpha` (CallLabel glyph rect, wings, legend chips,
  TopBanner) against the **live** ball circle (r) and goat circles (body r x 1.15).
- Also expose `wk248_kz()` (the KZ of the current kickoff) for the overlay check A2.

---

## 8. Accept checks (QA, rendered, on a private port)

Rig:
- `tools/run_game.ps1 -Port <yours> -Resolution 1920x1080`. Set `GameConfig.match_config` (`mode_id` rocketball / dropshot / brawl,
  `arena_mode` 1 with the court path) and `change_scene_to_file("res://scenes/Arena.tscn")`.
- Force MATCH POINT / GOLDEN GOAL by setting `_mode._team_scores` before pushing the ball into a goal zone.
- **Frame grabs:** grab `get_viewport().get_texture().get_image()` on the target frame and **save the PNGs after the kickoff**.
  Saving inside the frame stalls the sim. I hit this: the GO+0.5 / +1.0 grabs came out identical. Time by game time (sum of delta
  from GO), not wall time.

**A1 Zero overlap (data, the gate).** Run 10 kickoffs per cell on:
- THE BOX, CENTER PITCH, LONG HAUL, one 2800-wide court (THE BOWL or HAMMER YARD), DROPSHOT BEACH;
- each in 2v2 and 1v1;
- each including one stage-1 kickoff, one MATCH POINT and one GOLDEN GOAL kickoff.

Every entry of `wk248_log` must have `overlap_frames == 0` and `max_overlap_px2 == 0`. Brawl: MEADOW MILE, SCRAPWORKS and two more
arenas, 4 fighters, 10 stage starts each, same criterion with the GO + 1.0 window.

**A2 Frame coverage at the four named moments** (the CD11-01 test): at **GO, GO+0.5, GO+1.0 and the first-touch frame**, compute:
- the **ball-toss box**, the AABB of the ball's real path from GO to first touch, grown by r;
- each **charge lane**, the capsule from the goat's GO position to its first-touch-frame position, radius body r x 1.15;
- **% of each covered** by the union of visible kickoff-HUD rects (alpha > 0.2).

**Must be 0.0 % in every frame.** Also overlay `wk248_kz()` on the GO frame and confirm by eye that the call and wings sit outside it.

**A3 Legibility at 960x540.**
- Relaunch with `-Resolution 960x540`. Capture GO and the countdown "2" on THE BOX at MATCH POINT and at GOLDEN GOAL, plus Dropshot
  SERVE!.
- A reviewer must read every word aloud from the PNGs: digit, call, MATCH POINT, pill, the sub-line, NEXT GOAL WINS.
- Font sizes in the tree must match §6 (`gbplay tree` / eval on `theme_override_font_sizes`).

**A4 Timing.**
- The call is visible GO -> GO + 0.60 +- 0.03 s (no guard trip), and its scale never exceeds 1.08 (log it).
- Each wing:
  - its position, scale and modulate are bit-identical on every frame from GO to first touch + 1.0 s;
  - it is fully hidden by min(first touch + 1.25 s, GO + 3.25 s);
  - it hides on the STAGE_END frame if a goal lands first.
- Countdown digits and the call have the **same centre** (delta = 0 px), and the "3" is there on its first drawn frame.

**A5 Placement sanity.**
- `kind` is "low" on all four measured courts, with centre y in 700-820 (§3.3 table +- 40).
- `guard_trips` <= 1 per 20 kickoffs per court. More means the prediction is wrong.
- The legend docks bottom on THE BOX stage 1 and top on CENTER PITCH, LONG HAUL and BEACH.
- The rail stamp never fires on the shipped courts. Force it once by setting `wk248_call_scales = [9.0]` to see it render.

**A6 No regressions.**
- `tension_log` still gets exactly one entry per qualifying kickoff, and the sting still plays (event log).
- The GOAL! banner still leaves on the "3".
- `wk248_on = false` restores today's layout exactly (the A/B arm).
- 1080p fullscreen and the 1280x720 window give the same layout (canvas px).
- Every court's ceiling face is at screen y >= 136 (the §4 corollary). Report any court that fails instead of shrinking the rail.

**A7 Review hand-off.** Send me (ui-ux-designer) these sheets for a rendered Ship / Fix:
- THE BOX MATCH POINT: countdown "2", GO, GO+0.25, GO+0.5, first touch;
- the same sheet for CENTER PITCH GOLDEN GOAL;
- BEACH SERVE!;
- MEADOW BOUNCE!;
- one 960x540 sheet.

I grade the motion from a 30 fps burst of GO -> GO+0.7, not from stills.

---

## 9. Fantasy-fit check

- **Readable chaos (Pillar 5):** the one second that decides most points on the instant-kickoff courts (CD11: 64 % of THE BOX points
  inside 4 s, first touch 1.07-1.33 s) is now played on a court with nothing over it.
- **Bounce is the identity:** the call lands with a trampoline squash. The wings spring out of the chip with TRANS_BACK.
- **Couch read:** a 132 px gold word in open court is easier to read than the same word over two goats. MATCH POINT now sits next to
  the score it qualifies.
- **What the change gives up:** the plate's old 54 px centre-top size drops to a 40 px wing. The slide-out, the chip flare and the
  existing sting carry the moment instead. That is a deliberate trade: the plate was literally hiding the ball on the point that
  decides the match.
