# Art brief: WK-244c round 3, TEAM JETPACK + rim (`wk244_team_kit = 3`) (2026-11-22)

Author: art-director · Owner after this: gameplay-programmer (build), QA (capture + blind run), director (ruling)
Rulings this brief implements: DECISIONS 2026-11-22 "WK-244c ROUND 2 RULED" and "WK-244c B-GATE RULED". Spec:
`docs/specs/wk244_sports_all_goats_2026-11-21.md` §0 (fallback), §6 row B, §8 B, §8.B results rounds 1-2.
Mock-ups: `tools/out/wk/WK-244c/jetpack_mock/` (git-ignored evidence; scripts `packmask.py`, `mock.py`, numbers `stats.json`).

Presentation only. No collider, physics or feel change. Sports only. The switch stays OFF until the director rules on round 3.

---

## 1. The call

**RED wears CANDY packs. BLUE wears COBALT packs.** The whole jetpack (both tanks, bands, strap plate, nozzle rims) is repainted
inside the existing art:

| Team | Name | Paint | Pattern | L* (sRGB, D65) | Greyscale read at couch scale |
|---|---|---|---|---|---|
| RED | **CANDY** | crimson `#C8102E` + cream `#FFF1DC` | 45-deg stripes, crimson 0.09 D / cream 0.13 D (period 0.22 D) | 42.5 / 95.7 | a **light, striped** tank |
| BLUE | **COBALT** | cobalt `#1F4FA8` | solid (form shading + one gloss highlight) | 35.4 | a **dark, plain** tank |

D = the goat's drawn ball diameter (2.2 x `BODY_RADIUS` = 96.8 world px). The rim goes **back to the round-1 team inks**
(`#FF4B6A` / `#3FA9FF`, i.e. `Tuning.wk244_rim_lightness = false`), with the same band, keyline and home crescent.

The cue is one plain question: **"does the tank have cream stripes?"** That question survives every vision mode because both of
its parts are lightness, not hue:
- **Lightness:** the pack mean is about L* 60 vs 32 at 960x540, so the stripes still read light even when blur merges them.
- **Pattern:** the pack's internal L* spread is about 25 vs 12, so a striped pack is never mistaken for a light solid one.

The cobalt barely moves under simulation: L* 35.4 grey / 34.2 deutan / 38.4 protan / 38.7 tritan. The candy cream sits at
L* 95-96 in all four.

**Why this answers the round-2 lesson** ("a dark rim next to the chocolate keyline reads as no rim"):
- This time the cue that has to be SEEN is the light one. Cream stripes inside a chocolate outline have the most contrast a goat
  can carry.
- The dark team is meant to be the quiet one. A cobalt tank that merges into MOPE's indigo body still answers "no stripes", which is
  the right answer for BLUE.
- The rim did the opposite: it asked the eye to find a dark ring against dark neighbours.

**Fantasy fit.** A candy-cane rocket and a cobalt-steel rocket are team-painted gear on a toy, which is Glossy Toybox. It is the
"your goat, today in a BLUE kit" fantasy from spec §1. Rocket League does the same with decals on your own car. It is flat paint
with form shading and gloss. There is no glow and no pulse, because those mean powerup and damage here.

## 2. What exists today (findings)

- **The jetpack is baked into the goat PNGs.** All 30 textures (`assets/characters/bouncer_<skin>_{idle,squash,charge}.png`)
  carry the same orange-and-chrome twin tank, behind the ball (left side in the native right-facing art). `Player.gd` draws one
  `Sprite2D` (`_sprite`) under `_skin_flip` (facing) and `_body` (squash scale, tumble). The pose swaps texture and offset in
  `_apply_idle/squash/charge_sprite()`. The exhaust fire and smoke are separate particle nodes and are not part of this change.
  The charge PNGs also have a baked flame trail behind the nozzles, which must stay unpainted.
- **Size at couch scale.** LONG HAUL is the farthest sports framing (zoom 0.6), where D = 58 px at 1080:
  - idle pack ≈ 26 x 28 px at 1080, ≈ 180 px² at 960x540;
  - squash ≈ 85 px² at 960;
  - charge ≈ 60 px² at 960, because the charge art is width-matched to the idle, so everything in it is smaller.

  Stripe bands at each court (crimson / cream, px at 1080):

  | Court | Zoom | Crimson | Cream |
  |---|---|---|---|
  | LONG HAUL | 0.6 | 5.2 | 7.6 |
  | BEACH / MINEFIELD | 0.675 | 5.9 | 8.5 |
  | THE BOX | 0.9 | 7.8 | 11.3 |

  At 960x540 the smallest case is 2.6 / 3.8 px.
- **Where the pack is NOT visible in the art.** These are real limits of the PNGs, not mask bugs:
  - The squash PNGs of **PUFF** (yellow), **VEX** (purple) and **CHIVO** (aqua) hide the pack under the flattened body. During
    the ~0.1 s squash window those three goats show no pack. The rim still carries the team, and we do not paint fake tank onto
    body pixels.
  - **BUTCH's** ram horn curls over most of his pack in idle, so BUTCH is the worst goat for any pack cue. Expect his misses in
    the blind run.
- **Ball-diameter shortcut for the shader.** Every pose texture is drawn at the idle world width, so in texture px
  `D_tex(pose) = ball_frac(skin) x texture_width(pose)` for idle, squash AND charge. The band widths in texture px come from that.

## 3. Mock-ups and what they showed

Method:
- I re-composited the round-1 1080p captures (`tools/out/wk/WK-244c_data/b_raw/*_nogoat.png` backgrounds, real goat positions,
  poses and court zoom from `meta.json`).
- Goats were redrawn from the shipped PNGs with the prototype mask and paint, under a round-1-ink rim. Facing was matched to the
  real frame.
- Everything was downscaled to 960x540 (LANCZOS), then Machado 2009 severity 1.0 deutan / protan / tritan and Rec.709 grey were
  applied with the same `cvd.py` the blind sets use.
- Two kinds of plate:
  - **Scenes:** four real frames covering all ten goats (LONG HAUL set Z, MINEFIELD set C at night, THE BOX set M, BEACH set Zd).
  - **Lineup plates:** all 10 goats x idle / squash / charge x RED / BLUE on each court at that court's zoom. That is 240 packs
    per vision mode.

Separation numbers:
- Per pack at 960, score = L* mean + L* std.
- "gap" = the worst bright-team pack minus the best dark-team pack. A gap above 0 means one threshold splits the teams.
- The prototype mask misses most of VEX's charge pack, so VEX charge is excluded from these numbers.

| | Treatment | idle gap (grey / protan) | squash gap (grey / protan) | charge gap (grey / protan) | Verdict |
|---|---|---|---|---|---|
| **M1c** | **CANDY 0.09/0.13 D vs COBALT `#1F4FA8`** | **+30 / +26** | **+15 / +10** | **+10 / +6** | **PICK** |
| M1 | candy equal bands 0.11 D vs cobalt `#2350B4` | +26 / +21 | +9 / +3 | +2 / −4 | small charge packs can land in a crimson band |
| M1b | M1 with cobalt lifted to `#2A5BC4` (L* 41) | +22 / +17 | +5 / −1 | −1 / −8 | lighter cobalt kills the margin: keep the quiet pack dark |
| M2 | RED solid deep crimson `#8E0E2C` vs BLUE cream / cobalt chequer | +29 / +36 | +29 / +35 | +15 / +20 | best raw margins, but see below |
| M3 | candy vs BLUE solid pale ice `#CFE6FF` | +3 / +5 | −7 / −5 | −10 / −9 | **reject.** A pale solid keeps the baked band lines, so it reads striped too |

All five vision modes are in `stats.json`. Deutan and tritan sit between grey and protan for every treatment.

**Why M1c over M2, given M2's bigger squash and charge margins:**
1. **The quiet pack disappears in normal vision on the wrong goat in M2.** M2's dark-crimson pack vanishes on **IMP**, a default
   RED goat (compare `compare_1080_crops.png`, MINEFIELD, top-left IMP). Protan makes it worse (L* 22). M1c's quiet pack
   vanishes only on **MOPE**, who is 5th in the BLUE pool and never a BLUE default.
2. **Scale.** At 960x540 a 3-4 px chequer reads as speckle or glitter. Stripes still read as stripes.
3. **Toy idiom.** RED = candy cane is the strongest one we have. Crimson is in the RED pack, so it agrees with the rim and score
   bug in normal vision.
4. **Squash and charge are short or carry other cues.** Squash lasts ~0.1 s. The charge pose carries the fuse ring and arrow
   anyway. Idle is most of every blind frame, and M1c has the best idle margin of all five.

M2 stays buildable through the same shader (pattern enum, §4.2) so the director can choose it later. **This brief does NOT
pre-authorise a swap.** By the round-2 ruling, one more miss goes to option review, not to a fourth paint pass.

**Known clash (not blocking, flag for later):** both goals' posts are red/white candy-striped, including the BLUE goal. They are
static and sit at the court edges, so they don't compete with a goat's pack, but CANDY = RED makes the BLUE goal's posts slightly
off-message. Revisit only if round 3 ships (option: cobalt/cream posts on the BLUE goal).

## 4. Build steps (gameplay-programmer)

### 4.1 Pack masks (30, script-made, hand-checked)
1. Write `tools/art_pack_masks.py`. Input: the 30 PNGs. Output: `assets/characters/masks/bouncer_<skin>_<pose>_pack.png`, an
   8-bit greyscale PNG the same size as its texture (255 = pack, 0 = not).
   - Import: Lossless, no mipmaps, no filter. The shader samples it with `filter_nearest`, thresholded at 0.5.
   - Port the rule from the prototype `tools/out/wk/WK-244c/jetpack_mock/packmask.py`.
2. The mask rule:
   - **Pack colours:** pack orange = hue 12-46 deg, sat >= 0.70, value >= 0.45. Chrome = sat <= 0.16, value >= 0.30. Alpha >= 0.5.
   - **Connected components of pack-coloured pixels.** Keep a component only if both hold:
     - **Idle:** its centroid x < ball_cx − 0.55 R AND its max x < ball_cx − 0.05 R. Use R and ball_cx from
       `PlayerIdentity.SKIN_FRAMING`.
     - **Squash / charge:** its centroid x < 0.48 W, its max x < 0.62 W, AND its centroid y < 0.70 H.
   - **Fill:** binary-close with radius 0.012 W (this bridges the chocolate band lines), then fill holes, then clip to alpha.
   - **Charge only:** drop everything left of the leftmost kept chrome pixel. That removes the baked flame trail.
   - **Final blobs:** keep a blob only if it is >= 15 % pack-orange AND >= 6 % chrome, and >= 25 % of the largest kept blob.
     This drops body crumbs and horn highlights.
3. Write a check sheet `tools/out/wk/WK-244c/pack_masks_check.png`: 10 x 3, mask tinted over the art. It is the same layout as
   the prototype's `_mask_check.png`.
   - The AD signs it off **30/30** before any capture.
   - Known prototype faults to fix by hand. Paint the mask PNG directly; the script then skips any texture that has a
     hand-edited mask, noted in a header list:
     - **VEX charge** (`purple_charge`): the mask misses most of the pack. Hand-paint it.
     - **PUFF squash** (`yellow_squash`): the mask leaks onto the yellow body. Ship an **empty** mask (the pack is hidden in this
       art).
     - **CHIVO squash** and **VEX squash**: these must come out empty. The pack is hidden, so do not paint body pixels.
     - **IMP charge** and **MOPE charge**: check that the whole tank is covered (the prototype was partial).
   - Every idle must cover both tanks, the bands, the strap plate and the nozzle rims. It must not cover horns, eyes, body
     highlights or CHIVO's white face mask.

### 4.2 Shader `assets/shaders/team_pack.gdshader` (canvas_item, on the BODY sprite)
- **Uniforms:**
  - `pack_mask` (sampler2D, filter_nearest)
  - `kind` (int: 0 solid, 1 stripes, 2 chequer)
  - `paint_a`, `paint_b` (source_color)
  - `band_a_px`, `band_b_px` (float, **texture px**)
  - `angle_deg` (45)
  - `shade_gain` (0.45)
  - `shade_lo` (−0.18), `shade_hi` (+0.22)
  - `line_v` (0.30)
  - `gloss_l` (0.93), `gloss_mix` (0.45)
  - `pack_median_l` (float: the pack's median Rec.709 luma per texture, computed by the mask script and stored next to the
    mask, e.g. `masks/pack_median.json`, then passed on each pose swap).
- **Fragment:**
  1. `c = texture(TEXTURE, UV)`. If the mask < 0.5 OR `max(c.rgb) < line_v`, output `c` unchanged. This keeps the baked
     chocolate line art, so the tank keeps its construction lines.
  2. `l = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722))`.
  3. `shade = clamp((l − pack_median_l) * shade_gain, shade_lo, shade_hi)`.
  4. **Pattern:**
     - `p = UV / TEXTURE_PIXEL_SIZE` (texture px).
     - `u = dot(p, vec2(cos a, sin a))` with a = 45 deg. In native art that runs the stripes "/".
     - Stripes: `t = mod(u, band_a + band_b)`, `base = t < band_a ? paint_a : paint_b`.
     - Chequer (kind 2): the cell = `floor(p / band_a)` parity.
     - **Anti-alias the band edges** with `fwidth(u)` and a smoothstep. Without it the 2.6 px bands at LONG HAUL shimmer while
       a goat moves.
  5. `col = base * (1 + shade) + max(shade, 0) * 0.25`.
  6. If `l > gloss_l`: `col = mix(col, vec3(1), gloss_mix)`. The hottest gloss stays a white highlight. This is the Glossy
     Toybox read; without it the pack looks like a flat sticker.
  7. Output `vec4(col, c.a)`. Let the engine multiply COLOR / modulate as usual.

  Do not add an outline or keyline. The pack's own baked outline and the rim already frame it.
- **Values for the two teams:**
  - RED: `kind` 1, `paint_a` `#C8102E`, `paint_b` `#FFF1DC`, `band_a_px` = 0.09 x D_tex, `band_b_px` = 0.13 x D_tex.
  - BLUE: `kind` 0, `paint_a` `#1F4FA8`.
  - D_tex = `ball_frac(skin) * texture_width` for the CURRENT pose texture.

### 4.3 Wiring in `Player.gd` (sports only)
1. Add `Tuning.wk244c_pack_on() -> bool: return wk244c_on and (wk244_team_kit == 2 or wk244_team_kit == 3)`.
2. Fix the `wk244_team_kit` comment. 2 and 3 are now built and no longer read as 1. `wk244c_rim_on()` stays as it is (kit 1 or 3).
3. Add `_wk244c_make_pack()`, called next to `_wk244c_make_rim()`. It runs only when `wk244c_team >= 0` and `wk244c_pack_on()`.
   - It builds one `ShaderMaterial` and sets it as `_sprite.material`.
   - It assigns the **same material instance** to `_dmg_overlay.material`. The crimson damage flush then tints the painted pack.
     Without this, the overlay would draw the old orange pack on top of the paint at flush alpha.
   - Rule: no material on any goat outside sports, and none when the kit is 0 or 1. Brawl and Trials never reach this code.
4. On every pose swap (`_apply_idle_sprite` / `_apply_squash_sprite` / `_apply_charge_sprite`, or one helper called from all three
   or from `_wk244c_sync_rim()`), set `pack_mask`, `pack_median_l`, `band_a_px` and `band_b_px` for the new texture. Preload the 3
   masks per goat at spawn. Do not load them inside the swap.
5. Set `Tuning.wk244_rim_lightness = false` (the round-1 inks), as ruled.
6. **Tuning block** (all knobs; all `# WK-244c`):
   - `wk244_pack_red_kind = 1`, `wk244_pack_blue_kind = 0`
   - `wk244_pack_red_a = #C8102E`, `wk244_pack_red_b = #FFF1DC`, `wk244_pack_blue_a = #1F4FA8`
     (`wk244_pack_blue_b = #FFF1DC`, used only if blue kind = 2)
   - `wk244_pack_band_a_d = 0.09`, `wk244_pack_band_b_d = 0.13`, `wk244_pack_angle_deg = 45.0`
   - `wk244_pack_shade_gain = 0.45`, `wk244_pack_line_v = 0.30`, `wk244_pack_gloss_mix = 0.45`
7. Add a QA eval `wk244c_pack_state() -> Dictionary` ({} = no pack). It returns team, kind, the current mask path and
   `band_a_px` / `band_b_px`.

### 4.4 Behaviour rules
- **Body-fixed, not world-fixed.** The pattern is paint on the object. It lives in texture space, so it rides the facing flip
  (stripes mirror "/" to "\"), squash scale, tumble rotation and the WK-232b shake for free. That is deliberate and the opposite of
  the rim crescent, which stays world-fixed. Stripes are stripes from any angle, so a mirror or rotation never changes the answer.
- **Pose swaps.** The band width is constant in WORLD px across idle / squash / charge (the D_tex rule), so the stripe size does
  not jump when the pose changes. Where a pose hides the pack (PUFF / VEX / CHIVO squash), nothing is painted. Do not fake it.
- **Charge flame trail.** The baked flame in `_charge` PNGs is outside the mask and stays flame-coloured. A candy-striped flame
  would read as a powerup comet.
- **Body states.**
  - Hit flash (self_modulate 2.6), Star rainbow and Black Hole silhouette multiply the painted pack exactly as they multiply the
    body. That is acceptable, because each lasts ≤ 0.2 s or is a powerup state, and the rim is unaffected (it has its own
    material).
  - Damage Lv1 / Lv2 tints the pack through the shared material.
  - Spawn blink alpha follows the body.
- **Kickoff.** The pack is painted from spawn. There is no pack animation this round; the rim's 0.18 s suit-up stroke stays the
  kickoff beat. A paint-on wipe can come later if round 3 ships.
- **Never in Brawl or Trials, never with kit 0 or 1.** The lobby bust / CPU tray / end-card heads keep the rim only for this round.
  If round 3 ships, ui-ux owes a bust-pack pass ("the tray never lies").

## 5. Accept checks

### 5.1 Pre-blind gates (cheap; QA + AD; must pass before any blind capture)
- **P1 Masks.** AD signs off `pack_masks_check.png` 30/30, with the §4.1 hand fixes done.
- **P2 Rendered stills.** Use `tools/run_game.ps1` + `gbplay.py`, `GB_WK244C=1`, kit 3, LONG HAUL. Take 1080p stills of all 10
  goats in:
  - idle, both facings;
  - squash;
  - charge with the fuse ring;
  - a tumbling frame.

  Plus THE BOX and MINEFIELD for one set-Z frame each. The AD grades them from these screenshots. Pass means:
  - no paint outside the tank;
  - no unpainted orange or chrome left on the tank;
  - bands anti-aliased with no shimmer (scrub one 2 s motion capture);
  - gloss highlight present;
  - the flame trail unpainted;
  - the rim continuous at round-1 inks.
- **P3 Geometry.** At LONG HAUL 1080, the measured band widths across the stripes are crimson 5 ± 1 px and cream 7.5 ± 1 px, with
  the same world width in idle, squash and charge (± 1 px).
- **P4 Separability pre-check.** On the fresh capture set, per pack at 960x540 (the method in `jetpack_mock/mock.py`
  `pack_stats`, using the shipped masks to locate packs), score = L* mean + L* std. The gap from the worst CANDY pack to the best
  COBALT pack must be **> 0 for idle and squash in all five vision modes**. Report charge. This is a floor, not the gate:
  round 2 proved pixel numbers alone don't show what is seen.
- **P5 Regressions.**
  - **C4:** Brawl and Trials goats return `wk244c_pack_state() == {}` (eval + one still each), and so do sports goats with kit 1.
  - **C5:** median 2V2 frame time, kit 3 vs kit 1, differs by ≤ 0.1 ms, and the total vs `GB_WK244C=0` stays ≤ 0.3 ms.
  - **B6 states**, day and night: hit flash, damage Lv1 / Lv2 on a CANDY goat (the pack must read damaged, not "more red"),
    spawn-blink trough, super-aim with the fuse ring.

### 5.2 The round-3 blind gate (bars as set in DECISIONS before data; nothing restated here)
Protocol: the same as round 2.
- Fresh live captures on LONG HAUL, THE BOX, BEACH and MINEFIELD, sets C / M / Z / Zd, scrum + tumble + charge frames.
- Tags OFF, 960x540 LANCZOS, five folders.
- No-context helpers, one look, no zoom, keys unseen. nonsep is scored separately.
- Grey folder question, rewritten for the new cue: **"Which goats wear the same jetpack? Answer A or B per goat (scored as a
  grouping)."** Do not mention stripes or colours in the README.

| Folder | Bar (DECISIONS 2026-11-22 round-2 ruling) |
|---|---|
| normal, tags OFF | **>= 95 % overall AND >= 95 % on set Z** |
| grey, "same jetpack" grouping | **>= 95 % overall AND >= 95 % on nonsep** |
| deutan | **>= 95 % overall** |
| protan | **>= 95 % overall** |
| tritan | **>= 95 % overall** |

- **Any miss:** escalate to option review (a shape-coded team badge over the head, or TEAM_SKINS for colour-blind settings). This
  follows the round-2 ruling. Do NOT run a fourth paint pass. Mixing in M2 is a director call, not a QA retry.
- **All pass:** the CD felt pass (spec §8 D) and the ux grade run next. Then I grade the shipped look from in-game screenshots
  before the switch flips.

## 6. Risks I'm accepting
- **BUTCH** (horn over the pack) and **MOPE on BLUE** (cobalt on indigo) are the weakest packs. The rim carries them in normal
  vision. Expect their grey misses to cluster.
- **Charge packs are small** (~60 px² at 960). Lightness carries them more than pattern does (gap +6 to +13).
- The stripes mirror on every facing flip. In a still that is invisible. In motion it is a flicker only if a goat turns every few
  frames, and facing follows aim / velocity, which does not do that. P2's motion scrub checks it.

## 7. Files
- Mock-ups (normal 1080):
  - `tools/out/wk/WK-244c/jetpack_mock/M1c_{long_haul_Z_s00,minefield_C_s01,the_box_M_s00,beach_Zd_s01}_1080.png`
  - the same for M1 / M1b / M2 / M3
- Couch scale:
  - `M1c_sheet_960.png` (4 courts)
  - `M1c_sims_960.png` (LONG HAUL set Z in 5 visions)
  - `M1c_lineup_sims_960.png` (all 10 goats x 3 poses x 2 teams, 5 visions)
  - `M1c_couch_crops_normal_grey_protan.png`
  - `compare_1080_crops.png` (orig / M1 / M2 / M3)
- Prototype scripts and numbers:
  - `packmask.py` (mask rule), `_mask_check.png` (its 30-texture sheet)
  - `mock.py` (compositor + sims + stats), `stats.json`
- Build targets (new):
  - `tools/art_pack_masks.py`
  - `assets/characters/masks/bouncer_<skin>_<pose>_pack.png` (30) + `pack_median.json`
  - `assets/shaders/team_pack.gdshader`
  - the `Player.gd` / `Tuning.gd` wiring in §4.3
