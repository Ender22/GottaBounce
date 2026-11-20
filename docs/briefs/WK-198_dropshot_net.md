# Art brief: WK-198 Dropshot net re-art (chunky white volleyball net, like the WK-65 cards)

Date 2026-11-20 · Backlog WK-198 [P3][S] · Parent WK-66a (`docs/briefs/sports_nets_2026-11-15.md`, grade
`docs/audit/2026-11-15_wk66a_artgrade.md`) · Source: `docs/audit/2026-11-20_wk66d_art_grade.md` cross-lane note.

## 1. Problem (measured)

In game the net reads as a thin chain-link column (`tools/out/wk66d/beach_net_zoom.png`). The WK-65 cards
(`assets/ui/courts/court_dropshot_*.png`) show a chunky white volleyball set: fat padded top tape with grommets and a dashed
stitch, two big ball knobs, thick white posts, and a white rope diamond mesh with ~4 big openings across.

| | Card (beach) | In game now |
|---|---|---|
| Net width vs court interior | ~20 % | ~4 % (80 wpx frame, 56 wpx mesh panel) |
| Mesh cell | ~45 card px, ~4.5 across | 20 wpx (F2 `net_dropshot_tile_wpx 80`), ~2.8 across, ~14 screen px at 0.69 |
| Cord incl. outline | ~16 % of the cell, but huge on screen | ~3 wpx -> ~2 screen px: averages to grey "chain-link" |
| Posts | ~10 % of the net width, glossy tubes | 5.7 % of 80 wpx = 4.5 wpx (a hairline at couch distance) |

Root cause: the same rope tile drawn at 0.31x, so cords and outline fall under the ~10 screen px legibility floor and
blend into a mid-grey texture. A literal copy of the card's proportions can't fix this, because the card is drawn ~3x
bigger than the in-game net. **Chunky in game means fewer, fatter cords and fatter posts,** not 4.5 thin diamonds.

## 2. Target (world px; court zooms 0.62 CORAL COVE · 0.69 BEACH · 0.77 DOME)

| Element | Now | Target | @0.69 |
|---|---|---|---|
| Frame (body) draw width | 80 | **104** | 72 |
| Post thickness | 4.5 | **~11-12** (10-12 % of width) | ~8 |
| Mesh period (diamond cell) | 20 | **~27** (~2.9 across the ~80 wpx panel) | ~19 |
| Cord thickness incl. outline | ~3 | **~7** (25-28 % of the period: openings ~3x cord) | ~5 |
| Outline | ~1 | **>= 2.5** (`#3B241B`) | ~2 |
| Top tape | 116 x 22 (F1 overlay) | fat padded band clearly wider than the posts, knobs on top, grommets + dashed stitch | |

Colour: cords and posts near-white (L >= 230 after the court tint), chocolate outline on every edge. That pair is what
reads on all three paintings: peach sky (L ~160), aqua (L ~170), indigo night (L ~106). On the pale beach/reef the
**outline** carries the separation; on the dome the **white value** does.

Bleed (deviation from WK-66a §4 "<= 17 wpx per side", stated on purpose): the body now bleeds ~37 wpx per side past the
30 wpx collider. Why it is acceptable: the beach ball (r 84) and the goats (r 44) draw in FRONT of the net (z 40 vs 4)
and already cover more than this when they press the collider, so it reads as "pressing the net" (WK-66a F1 used the same
argument for the tape). The collider, physics and all gameplay are untouched. If the AD wants it narrower, it is one
constant (`WK198_DRAW_W`).

## 3. Assets (ChatGPT, one chat, magenta key; `art.py keyout-color`)

- **M2 `assets/world/sports/net_mesh_dropshot.png`**: Dropshot-only mesh tile, 256x256, seamless, exactly 4x4 diamond
  periods (64 px/period), **thick** rope cords (~16-18 px incl. a ~5 px chocolate outline), knot at each crossing,
  greyscale tintable. Goals keep `net_mesh.png`.
- **D2 `assets/world/sports/net_dropshot_frame_v2.png`**: the card's volleyball set frame, front-on, tall and narrow:
  big ball knobs, fat padded top tape (grommets + dashed stitch), **thick** glossy posts (~11 % of the width each), slim
  bottom hem + feet, EMPTY interior, plain repeating middle (vertical 3-slice). Greyscale tintable.
- Refs attached: the WK-65 beach card (the look to match), `assets/reference/style_north_star.png`, the current
  `net_dropshot_frame.png` / `net_mesh.png` (family + layout).

## 4. Code (display only, `src/systems/SportsNetArt.gd` `setup_dropshot`)

Same structure as WK-66a (frame 3-slice + shader mesh + F1 tape overlay + DOME hem glow/pool/clip), new textures and new
measured art-fact constants. New layout constants live as `WK198_*` consts in SportsNetArt.gd (art facts, not feel;
`Tuning.gd` is locked by another lane right now: migrate them into the WK-66a Tuning block later). No collider, ball,
bot, ripple-timing or DOME-motion change.

## 4b. As built (2026-11-20, uncommitted, for the AD grade)

Live-tuned on port 9102 (mesh stroke 4/8/12 x tile 52/76/88/96/100/112 compared in game) and landed on:
`WK198_DRAW_W 132` (posts ~18 wpx, visible mesh ~85 wpx; ~51 wpx bleed per side past the collider, more than the 37 in
section 2), `WK198_TAPE_SCALE 1.25` (tape ~165 x 28 wpx, knobs ~36), `WK198_MESH_TILE_WPX 88` (44 wpx diamond, crossings
every 22 wpx, cords ~10 wpx incl. outline), mesh outline stroke 8 src px. Why bigger than section 2: at 52 wpx/tile the
diamond lattice still showed ~5 crossing columns (crossings sit every HALF period), so it still read as fine lattice.

Self-check result: the **blind 480 px read FAILS.** A fresh agent with no context said "lattice tower / mesh pillar" on all
three courts (alternatives: scaffold, radio tower, fence post) and "not a net". Contrast: beach weak (tan mesh on peach
sunset), reef ok, dome strong. Up close (`tools/out/wk/WK-198_net_before_after.png`) it is the card's chunky white rope
net, but the 30x490 collider's ~1:3.7 visible proportion, filled with a framed lattice, still reads as a truss at
thumbnail size. That is the same failure as WK-66a test 1. Options for the AD (not done here):
1. Accept a context read (court banner "SPIKE IT OVER THE NET", beach ball) and grade in play, not blind.
2. A different net language for a tall column: drop the full-height rigid posts (tape + knobs on top, a soft mesh
   "curtain" hanging to a weighted hem, sagging side edges), so there are no parallel rails + bracing, which is the truss cue.
3. Beach contrast: whiten the Dropshot mesh (`net_tint` `#FFF3DC` -> white on BEACH, or lerp the mesh modulate toward
   white) so the cords separate by value, not only by outline.

## 4c. WK-198b as built (2026-11-20, uncommitted, for the AD grade): hanging CURTAIN, no posts

Option 2 + 3 above. The WIP patch (`docs/wip/WK-198_wip_2026-11-20.patch`) was applied for its generated art; the 3-slice
frame is gone. `setup_dropshot` now builds:
- **Top band**: the knobs + stitched tape rows [0, 412) of `net_dropshot_frame_v2.png`, 140 wpx wide (uniform scale),
  tape top `net_tape_rise` above the collider. Court-tinted.
- **Curtain**: `net_mesh_dropshot.png` sampled at 45 deg (`net_mesh.gdshader` `grid_mode 1`), so the diamond lattice draws as
  a SQUARE volleyball grid (27 wpx cell, 4 cells = 108 wpx across at the tape, knot on every crossing). `drape` mask/warp:
  half-width tapers to 0.94 at the hem with a 6 % waist, the outermost vertical cords ARE the edges (no rails), and the
  horizontal cords droop 9 wpx mid-span (`drape_sag`). That droop is the soft-rope cue a rigid truss never has. Cords are
  **pure white on every court** (mesh modulate = white; only band + hem take the court tint). White veil 0.10.
- **Weighted hem**: new `net_dropshot_hem.png` (generated pixels re-arranged, CATALOG row), 150 wpx, so its rounded cuffs
  stick out past the curtain corners like weights; cuff bottoms 7 wpx above the floor line (the drop tiles' top bevel hid
  the lower half at 0).
- DOME: hem glow = the hem redrawn cyan (gradient map) + additive halo + floor pool, as before. Clip at the floor unchanged.
- Collider, ripple feed and timing, tape dip, DOME motion: untouched. Goal nets: shader defaults (grid_mode 0, drape off),
  Rocketball checked rendered (unchanged).
Layout = `CURTAIN_*` consts in SportsNetArt.gd (Tuning.gd locked by another lane: migrate later). `rebuild_dropshot()` is a
dev helper for live tuning via gbplay eval.

Design round: two beach calibration variants (hourglass waist 0.20 + band 160, vs straight 0.05 + band 140), each blind-read
by its own fresh agent: both said "net" ("narrow mesh net on a frame" / "vertical white mesh net with a rounded cap"); the
straighter one was kept.

**Accept blind read (480 px rally thumbs, fresh no-context agent, question "What is the tall object in the middle of each
image?"), verbatim:**
1. "Image 1 (beach sunset court): a tall, narrow volleyball-style mesh net on a post with a small cap, splitting the court in half."
2. "Image 2 (underwater reef court): the same tall, narrow mesh net on a capped post in the middle of the court."
3. "Image 3 (stadium court): the same tall, narrow mesh net on a capped post dividing the court."
PASS (net / volleyball net on all 3). Caveat: it still sees a "capped post" under the net. The knobs on the band (and the
narrow column) read as a post top. If the AD wants that gone, the knobs could shrink or move inward (band crop only).

Stills: `tools/out/wk/WK-198b_{beach,reef,dome}_{kickoff,rally}.png`, `WK-198b_dome_midmove.png`,
`WK-198b_dome_gap_open.png`, thumbs `WK-198b_thumb480_*.png`.

## 4d. WK-198c as built (2026-11-21): hem polish + cord lift + layout into Tuning

From the AD's optional polish notes (`docs/audit/2026-11-20_wk198b_art_grade.md`):
- **Hem = a weight, not a plank.** `net_dropshot_hem.png` v2 (1188x212) recomposed from the same generated frame pixels by
  `tools/out/wk198b/compose_hem.py` (v2, the default; `v1` still rebuilds the old one). No new generation. It is drawn at
  148.5 wpx (= 0.125 wpx per src px, the top band's own scale, so the outlines match at ~3 wpx). The bar is the frame's plain
  bottom-bar run with its light interior resampled to **14 wpx** (was ~7.5), and outlines stay at native thickness. The chipped
  cuffs are replaced by two **round end weights** cut from the band's own knob sphere: light disc 21 wpx = 1.5x the hem light body,
  hung 2 wpx below the bar centre. They read as smaller cousins of the top knobs.
- **No dark strip; the last row is a full, even cell.** The curtain now ends ON a horizontal cord, whose centre is 1 wpx under
  the hem's top edge (`net_curtain_hem_cord`), so the hem hides the cord's lower half. The vertical cell is fitted per court so a
  whole number of rows spans tape -> hem (nominal 27 wpx; reef/beach fit 26.88, -0.5 %). The mask runs 3.5 wpx under the hem's
  light-body top (`net_curtain_hem_overlap`). The droop eases to 0 over the bottom 25 % (`drape_sag_hem`, new, default off), so
  the weighted hem pulls the last cord straight.
- **Cords toward L >= 230, Dropshot only.** New `cord_lift` in `net_mesh.gdshader` (default 0 = off): a screen-style lift of
  the LIGHT cord tones, keyed on luminance (smoothstep 0.4-0.75), so the chocolate outlines and the hole veil are untouched.
  Dropshot sets 0.4. Measured p90 cord L: beach 223-226 -> 234-237, reef 221-222 -> 234-235, dome 236-237.
- **Goal nets unchanged, proven:** in a paused Rocketball (THE BOWL) frame, swapping the goal materials to the HEAD shader
  gave 0 differing pixels in both goal boxes and anywhere in the frame (`tools/out/wk/WK-198c_rocketball_goal_closeup.png`).
- **Layout into Tuning:** the `CURTAIN_*` consts and the `cur_*` mirrors are gone. The knobs are now `Tuning.net_curtain_*`
  (same values, plus `hem_w` 150 -> 148.5 and the new `sag_hem`, `hem_cord`, `hem_overlap`, `cord_lift`). The veil reuses the
  existing `Tuning.net_veil_alpha` (0.10). Art facts (hem rows 6 / 34 / 209) stay in SportsNetArt.gd. Live-tune: set
  `Tuning.net_curtain_*` via eval, then call `rebuild_dropshot()`.
- Collider, ripple, tape dip, DOME motion/clip and the gap glow logic are untouched. The gap glow redraws the new hem cyan
  automatically.

Stills: `tools/out/wk/WK-198c_{beach,reef,dome}_rally.png` (+ `_kickoff`), `WK-198c_dome_gap_open.png`,
`WK-198c_hem_before_after.png`, `WK-198c_rocketball_goal_closeup.png`, numbers `WK-198c_cord_luminance.txt`.
**Gameplay note (not changed):** the band draws 140 wpx wide over a 30 wpx collider. A goat that looks like it is resting on a
knob end slides off the collider corner. That is a game-designer call.

## 5. Accept

1080p stills (port 9102) of BEACH / CORAL COVE / DOME at kickoff + rally, DOME mid-move:
`tools/out/wk/WK-198_*.png`. Blind 480 px read = "net" / "volleyball net" (not pole/tower/ladder/fence). Net
separates from the painting on all three courts by outline AND value. No seams, no stretched caps, no magenta fringe.
Art-director Ship.
