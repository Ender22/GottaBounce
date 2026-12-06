# WK-244c kit 3 (team jetpack + rim): art-director SHIPPED-LOOK grade (2026-12-06)

Author: art-director · Gate: one of kit 3's remaining ship gates (DECISIONS 2026-12-06 "WK-244c OPTION REVIEW RULED"; brief
`docs/briefs/wk244c_team_jetpack_2026-11-22.md` §5.2 "Then I grade the shipped look from in-game screenshots before the switch flips").
Build graded: masks c51bb4d (P1 SHIP 2d02328), dmg tint fix 6aad7f0, P4' PASS dcfe131, blind set 3v2 (5d9ab18).

> **FINAL VERDICT (re-check, bottom of this file): SHIP.** The first-pass FIX list below was applied in 4b59ef0 + a705e58 + 1727996, and
> every item passed from in-game frames.

No Godot run. I graded only in-game frames already on disk:
- `tools/out/wk/WK-244c/p1v3_proof/`: LONG HAUL 0.60 and zoom 0.92, every goat, idle both facings, squash, charge, flash, dmg1, dmg2. Raw 1080
  plus 5x nearest crops.
- `tools/out/wk/WK-244c/p2_dmg/`: dmg0 / 1 / 2, both facings.
- `tools/out/wk/WK-244c/pack_p5/B6_states_sheet.png`: day and night, none / flash / blink / dmg1 / dmg2 / super-aim.
- 16 random frames of `blind3v2/tags_off/normal/` at 960 (all four courts). I did not open any `*_keys` folder.
- `option_review/R01`-`R06`.

My own crops: `tools/out/wk/WK-244c/ad_shipped/` (S01-S07, git-ignored).

---

## First-pass verdict: **FIX**. Two items block the flip, and both are small. One more should ride the same build.

The kit belongs in Glossy Toybox. **The look direction is right, so this is not a Reject.** Once F1 and F2 are closed, my gate is
SHIP. I do not need another full grade, only the F1 / F2 evidence.

### What is right (keep it exactly as it is)
- **Team-painted gear on a toy, read at couch scale.**
  - At 960 (S01-S05), CANDY reads as a pink-and-cream candy-cane tank and COBALT as a dark blue steel tank. The goat's body colour is
    untouched.
  - The pack and the rim agree: CANDY sits under a pink-red rim and COBALT under a sky-blue rim, so each team is a two-tone of its own hue.
  - Across 16 frames I never had to hunt for which side a goat is on in normal vision. That matches normal 100 % in the blind run.
- **Gloss and shading survive the repaint.**
  - The baked chocolate construction lines pass through. The pack keeps its form shading (luma vs the pack median).
  - The hottest highlights stay white. COBALT in particular reads as glossy enamelled metal (`p1v3_proof/*idle_r_x5`), not a flat sticker.
  - CANDY shows less gloss because the cream band is already near-white. That is acceptable, because the stripe is the read.
- **Stripes at gameplay zoom.**
  - At 1080 LONG HAUL 0.60 (5x crops) the band edges are anti-aliased (`fwidth` smoothstep in `team_pack.gdshader`). I see no stair-steps,
    no moire and no band dropout on any of the 10 goats, in either facing.
  - At 960 the bands merge into "light, stripy" on the far court, which is what the brief predicted. On THE BOX they read as clean stripes.
- **No goat loses identity.** The pack is about a fifth of the silhouette, and face, horns, wool, hair and body colour are all intact.
  - Same-hue cases (IMP on RED, MOPE and BUTCH on BLUE) become one-colour goats, but their faces and decorations still name them.
  - BILLY actually gains: his orange body no longer merges with an orange pack.
- **Day vs night.**
  - **Night (MINEFIELD):** the cream stripes are the brightest thing on the goat and pop hard. COBALT sinks toward the dark court, but it
    sits inside the rim and the baked outline, so it never reads as a hole.
  - **Day (LONG HAUL sky):** the BLUE rim is weak against the sky (known G-07; the keyline carries it). The dark COBALT pack actually
    rescues BLUE goats there. THE BOX and BEACH are clean.
- **Hit flash, blink and super-aim** (`B6_states_sheet` rows 2, 5 and 6) behave as the brief ruled.

### Fixes

| # | Blocks flip? | Finding (evidence) | Exact fix | Pass check (from in-game frames) | Owner |
|---|---|---|---|---|---|
| **F1** | **YES** | **The team rim outlines the baked charge flame.** In every charge frame the rim follows the flame's alpha silhouette, so the flame gets a pink or blue band plus a chocolate keyline. Fire becomes a die-cut sticker with a team-coloured comet outline. That is the powerup-comet read spec §3.1 says the flame must NOT get, and "fire with a keyline" looks amateur at every zoom. Evidence: `p1v3_proof/k3_*_charge_zoom092_x3.png` (MOPE / GRIT / BUTCH / CHIVO), `pack_p5/B6_states_sheet.png` bottom row (day and night), blind3v2 960 frames with flyers (S02 top-left, S04 bottom-right). This was recorded "open / honest, designer to judge" in the WK-244 build notes (BACKLOG, B6) and never judged. As AD I rule it a look defect. | Exclude flame pixels from the rim's silhouette in the charge pose only. **(a)** Ten script-made `assets/characters/masks/bouncer_<skin>_charge_flame.png`. Use the `art_pack_masks.py` charge rule that already isolates the flame: everything on the flame side of the leftmost kept chrome pixel, AND flame hue (h 15-60 deg, s >= 0.45, v >= 0.6), dilated 1 texel. Put any hand fixes in `art_pack_masks_fixes.json`. **(b)** In `team_rim.gdshader` `sil()`, return `a * (1.0 - flame)` when a `flame_mask` sampler is bound. Bind it only on the charge texture swap and unbind on idle / squash. The flame still draws: it is body-sprite pixels, which render above the rim node (`show_behind_parent`). | 10/10 charge stills at LONG HAUL 0.60 + 5x and one at 0.92: no team band or keyline anywhere along the flame; the rim stays closed around the body and pack rear (no open gap at the nozzle); the flame keeps its own soft edge. Plus a 10-up mask check sheet (mask tinted over the art), which I sign. | gameplay-programmer (script + shader); AD sign-off |
| **F2** | **YES** (evidence) | **No motion evidence exists for stripe shimmer.** Brief §5.1 P2 asks for "scrub one 2 s motion capture". `tools/out/wk/WK-244c*` holds stills only. By code reading the risk is low: the band edges are `fwidth`-AA'd, and the nearest-sampled mask boundary sits on baked chocolate line art, so it cannot crawl visibly. The 780 px textures have no mipmaps at about 90 px on screen, so the paint inherits the base art's own texel crawl, which is old and not new. But I do not pass motion on code reading. | Record **120 consecutive frames** (2 s at 60) at 1080, LONG HAUL zoom 0.60, kit 3 ON. One CANDY goat (IMP or CHIVO) flies slowly across, turns once (facing flip) and takes one tumble, with one COBALT goat in frame. Use Godot Movie Maker (`--write-movie <dir>/f.png --fixed-fps 60`) so the frames really are consecutive; screenshot polling is not. Also deliver a strip of 5x nearest crops of every 4th frame around the CANDY pack. | I grade the strip. Pass: stripe widths stable within 1 px at 1080 from frame to frame, no band popping or sparkle beyond what the unpainted body art does in the same frames, and a facing flip that is a clean mirror (one frame), not flicker. | QA |
| **F3** | no (ride the same build) | **COBALT drifts to violet at damage Lv2.** Measured on IMP (BLUE), `p2_dmg/k2_*_idle_r_dmg{0,1,2}_x5.png`: `#3462B7` → `#4F579F` → `#6B4D87`, hue about 220 → 270 deg, L* 43 → 38. A violet pack reads as VEX's colour, not "hurt BLUE". CANDY under the same pull reads as "hurt RED", which is right. The rim keeps the team, so this does not block. | Per-team overlay pull: `Tuning.wk244c_pack_dmg_mix` stays 0.45 for RED, and a new `wk244c_pack_dmg_mix_blue = 0.20` applies to COBALT (the body flush already carries the damage read). | dmg2 stills day and night: COBALT hue 210-245 deg and L* >= 33; CANDY unchanged. | gameplay-programmer |
| F4 | no (P3, needs a design call) | **The kickoff gate pole is red-and-white 45-degree candy stripes on BOTH goals, including the BLUE goal** (S07). That is the CANDY pack's exact language (WK-155 moved the pole from gold to "barrier red"). For 3.5 s each kickoff, the BLUE goal wears RED's team pattern. This is the "known clash" from my kit-3 brief §3, now confirmed in game. | Take team hue out of the barrier: chocolate `#3B241B` / warm white `#FFF6EA` hazard bands at the same period (`sports_gate_stripe_b`). The gold read that WK-155 removed stays removed. game-designer / ux confirm, since WK-155 was a ruling. | One kickoff still per court: the gate reads "barrier", with no red / white candy on the BLUE side. | game-designer → gameplay-programmer |

### Accepted, not fixes (recorded so nobody re-opens them)
- **BUTCH's horn over his pack, and MOPE's COBALT on an indigo body**, are the weakest packs (brief §6). The rim and the coming tag mark
  carry them.
- **PUFF / VEX / CHIVO squash hide the pack** (an art limit). We do not paint body pixels.
- **Charge-pose stripes break up into red / cream speckle at LONG HAUL** (60 px² packs). The charge pose carries the fuse ring, and
  lightness still reads.
- **CANDY looks pink, not crimson, at 960.** Thin crimson bands averaged with cream are pink. That agrees with the RED rim ink and is fine.

---

## The "bust / tray pack pass" gate: what it needs

**Today, kit 3 lies in the lobby.**
- **Lobby bust.** `LobbySlot._bust` draws `assets/ui/portraits/portrait_<name>.png`, and all ten portraits carry a big orange-and-chrome
  pack (S06). With the switch ON, the panel bust shows an orange pack while the goat on court wears CANDY or COBALT. The rim on
  `_bust_rim` is right; the pack is not.
- **CPU tray.** `HerdLobby._refresh_sports_tray()` sets `Box/Head` to `bouncer_<skin>_idle.png`, which shows the orange pack.
- **Sports end card.** `SportsVictory` busts and row heads use the same idle PNGs, so they also show orange packs.

Spec §2.3 says "the tray never lies" and brief §4.4 owes this pass if round 3 ships. Kit 3 is now shipping.

**Required before the switch flips: both art and code.**

| Surface | Art | Code |
|---|---|---|
| Lobby bust (242 x 230 portrait) | **Yes.** 10 portrait pack masks `assets/ui/portraits/masks/portrait_<name>_pack.png`, plus `pack_median` and `ball_frac` per portrait. Script-made by extending `tools/art_pack_masks.py` with a portrait rule (the same orange / chrome colour rule; components behind the ball; hand fixes as data). Watch BILLY (orange body) and PUFF (yellow wool) for leaks, as in the sprites. AD signs a 10-up check sheet. Bands use the same D rule (0.09 / 0.13 x the portrait's ball diameter): about 14 / 20 px on the 242 px bust, so roughly three stripes per tank. Flat 45-degree texture-space stripes are accepted, so the bust matches the court. | `team_pack` material on `_bust` (not on `_bust_rim`). Repaint inside the existing suit-up pop when the TEAM row flips. Clear it outside sports or with the switch OFF. |
| CPU tray heads (idle sprite) | **No.** The idle masks and medians already exist (c51bb4d). | Same material and uniforms as in play (idle pose, the tray's facing) on `Box/Head`, set in `_refresh_sports_tray()` for `_k244()`. |
| Sports end-card busts and row heads (idle sprite) | **No.** | Same as the tray, in `SportsVictory` (bust only; the shadow is a silhouette and needs no material). |
| Seat tokens on the select bar | None. Tokens are a pill plus P#, with no goat art. | None. |
| Select-bar medallions, Pause / Disconnect portraits | **Stay unpainted, on purpose.** These show the *goat* (identity, picked before the suit-up), not the match. | None. |

**Gate check (AD, from 1080 lobby / end-card stills):**
- 2 seats (one RED, one BLUE), including BILLY and PUFF busts;
- the bust before and after one TEAM flip;
- a 3-CPU sports tray;
- one sports end card.

Pass: no orange or chrome left on any pack; no paint on body, horns or wool; stripes read at bust scale; and the bust, tray and end card
wear the same team pack the goat wears on court.

---

## Evidence index
- Proof frames: `tools/out/wk/WK-244c/p1v3_proof/` (charge zoom092 sheets for F1), `p2_dmg/` (F3), `pack_p5/B6_states_sheet.png`.
- Couch-scale sample (normal, tags off, 960):
  - `tools/out/wk/WK-244c/ad_shipped/S02-S05` (frames 6a2f4b35, 3462cf1a, 7f64cce6, bf879a75 / 0de1c404, 15b580b0, f411a89d,
    9d8cedf3 / 210c95fe, 738a1f48, a98c0347, 11d12334 / 970ed108, 49316d86, 0b63d1fa, 1cacd1fe);
  - S01 = 4x crops from MINEFIELD, LONG HAUL and THE BOX.
- Lobby portraits (orange packs): `ad_shipped/S06`. MINEFIELD BLUE goal kickoff gate: `ad_shipped/S07`.

---

## Re-check after the fix pass (4b59ef0 + a705e58 + 1727996): **SHIP**

I graded every item from in-game frames only. I measured the F2 consecutive frames myself (aligned frame to frame, see F2 below).
**Kit 3's AD shipped-look gate is PASSED. `wk244c_on` may flip as far as this gate is concerned.**

| # | Evidence | Result |
|---|---|---|
| F1 flame rim | `tools/out/wk/WK-244c/flame_masks_check.png` (10/10); `k3fix/F1_charge/` k1-k5 at 0.60 + 5x, k1 / k3 at 0.92 x3 | **PASS.** In every goat, on both teams, the flame leaves the nozzle with its own soft edge and no team band or keyline. The rim closes cleanly around the pack rear and nozzle caps, with no gap. Sweat drops (PUFF, BUTCH) stay outside the contour as drawn art, which is correct. The mask sheet: cyan covers only the flame; the red silhouette edge stops at the nozzle on all 10. **Signed.** |
| F2 shimmer | `tools/out/rec/WK-244c_F2_shimmer/frames/` (120 Movie Maker frames, 60 fps, 1080, LONG HAUL 0.60), `strip_x5.png`, plus my own 5x strips of consecutive frames f30-f37 and f57-f64 | **PASS.** IMP moves about 1.6 screen px per frame. Measured on f1-f59, pack residual / pack spatial std = 0.280 vs body 0.232 (1.2x, which is expected for higher-frequency stripes), with no spikes (per-frame max 0.101 vs mean 0.088). By eye: band widths are stable, the phase slides smoothly with sub-pixel motion, and there is no popping or sparkle. The facing flip at f60 → f61 is a clean one-frame mirror. In the tumble from f83 the stripes ride the body rotation with no crawl. Caveats accepted: the recording uses the idle pose, not charge (charge stripes are already accepted as speckle), and the legend and toast in frame do not touch the goat. |
| F3 COBALT dmg | `k3fix/F3_dmg/` (+ `measure.txt`), `k3fix/F3_dmg_night/` | **PASS.** IMP COBALT dmg2 is `#3B4996` (hue 231, L* 33.8), down from `#5D417E`. By eye at 5x, day and night, every COBALT pack (IMP, BUTCH, POGO, BILLY) stays blue at dmg1 and dmg2, and CANDY is unchanged. The `measure.txt` BUTCH row (L* 25.5 at dmg2) is a measurement confound: the hue selector picks up BUTCH's own blue body, which the crimson flush darkens. My pack-only sample reads hue 216 → 223 with L* held. That row is not a defect. |
| F4 gate stripes | `k3fix/F4_kickoff/` (14 stills) | **Moot.** HEAD draws no kickoff gate pole. If gates return, the F4 recommendation (chocolate / warm-white barrier, no team hue) stands. |
| Bust masks | `tools/out/wk/WK-244c/portrait_masks_check.png`, `portrait_masks_check_v2.png` (10/10, 4 hand fixes), `assets/ui/portraits/masks/` + `portrait_pack.json` | **Signed 10/10.** Each mask covers both tanks, bands, strap plate and nozzles. Nothing lands on horns, wool (PUFF), hair (MOPE), beard (GRIT) or the face mask (CHIVO). BUTCH's 14 px of paint on non-pack pixels (at 1004 px portrait scale) is invisible at the 242 px bust. |
| Stripe band deviation | `k3fix/lobby/L04_busts_tray_x2.png`, `endcard/Z_*_endcard.png` | **Accepted.** The bands are sized by the square root of the pack-area ratio instead of 0.09 / 0.13 x the ball D. This keeps the stripe count per tank close to what the goat wears on court (about two periods per tank on the bust, and about four across both tanks on the podium CHIVO). Same paint, same rhythm, at every scale. That matches the intent of the D rule better than a literal ball-D scale would. Keep it. |
| Lobby bust / flip | `k3fix/lobby/L01-L04, L07` | **PASS.** BILLY RED reads as a candy-cane rocket and BILLY or VEX BLUE as glossy cobalt. Form shading carries the cylinders, so the flat 45-degree stripes do not read as wrapping paper. PUFF BLUE is clean (no wool painted). |
| CPU tray | `L04`, `L05` / `L06` / `L07` | **PASS.** Tray heads wear the same pack as the court ("the tray never lies"). |
| End card / podium | `endcard/E01`, `Z_red_wins_endcard.png`, `Z_blue_wins_endcard.png` | **PASS.** Podium goats wear rim + pack; IMP COBALT and CHIVO CANDY at podium scale are the best-looking packs in the game. Row heads match. On the team-coloured rays the rim loses contrast, but the keyline carries the silhouette, and the whole card is already that team's colour, so no team read is at stake. No change. |

**Watch items (no action):**
- the podium rim on same-hue rays;
- BUTCH's horn over his pack (as before).
