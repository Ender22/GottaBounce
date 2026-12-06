# WK-244c kit 3 (team jetpack + rim): art-director SHIPPED-LOOK grade (2026-12-06)

Author: art-director · Gate: one of kit 3's remaining ship gates (DECISIONS 2026-12-06 "WK-244c OPTION REVIEW RULED"; brief
`docs/briefs/wk244c_team_jetpack_2026-11-22.md` §5.2 "Then I grade the shipped look from in-game screenshots before the switch flips").
Build graded: masks c51bb4d (P1 SHIP 2d02328), dmg tint fix 6aad7f0, P4' PASS dcfe131, blind set 3v2 (5d9ab18).

No Godot run. I graded only in-game frames already on disk:
- `tools/out/wk/WK-244c/p1v3_proof/`: LONG HAUL 0.60 and zoom 0.92, every goat, idle both facings, squash, charge, flash, dmg1, dmg2. Raw 1080
  plus 5x nearest crops.
- `tools/out/wk/WK-244c/p2_dmg/`: dmg0 / 1 / 2, both facings.
- `tools/out/wk/WK-244c/pack_p5/B6_states_sheet.png`: day and night, none / flash / blink / dmg1 / dmg2 / super-aim.
- 16 random frames of `blind3v2/tags_off/normal/` at 960 (all four courts). I did not open any `*_keys` folder.
- `option_review/R01`-`R06`.

My own crops: `tools/out/wk/WK-244c/ad_shipped/` (S01-S07, git-ignored).

---

## Verdict: **FIX**. Two items block the flip, and both are small. One more should ride the same build.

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
