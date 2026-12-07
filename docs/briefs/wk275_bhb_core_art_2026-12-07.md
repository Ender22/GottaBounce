# Art brief: WK-275 BLACK HOLE BRAWL core: the swirl becomes the trampoline (2026-12-07)

Author: art-director · Next: operator (generate + intake one sprite, §4) → gameplay-programmer (build §3/§5, behind no flag:
it is a presentation fix) → QA captures §6 → art-director grades from those captures → gate for WK-256d ON reaching players.
Implements: BACKLOG WK-275; CD feel look `docs/audit/2026-12-07_wk256d_cd_feel.md` concern 4.
Evidence of the defect: `tools/out/wk256d/cd/vis_black_hole_brawl_1_0080.png`, `_0072.png`,
`tools/out/rec/WK-256d_on_black_hole_brawl/frame00000400.jpg`, `frame00000500.jpg`.
Proportion mock (crude code-drawn rim, proportions only, NOT the target finish):
`tools/out/wk/WK-275/mock/mock_play_zoom.png` and `mock_x3.png` (git-ignored; script `mock.py` alongside).

Presentation only. No physics, collider, tier, gravity or Tuning feel value changes.

---

## 1. The call: Option A, refined. Option B is rejected and does not go to the designer.

**The ruling:** the art moves to the physics. The whole painted swirl goes INSIDE the collider, as the canvas of a round toy
trampoline. A glossy trampoline rim sits exactly on the collider edge. Outside the rim there is nothing opaque: only a soft violet
haze and a few infalling sparkles. One line for the read: **"a black-hole trampoline: you land on the blue rim, you never go in."**

Why A beats the CD's literal A ("swirl ends at ~164"): a swirl band from 120 to 164 still puts the resting goat's feet and lower
body over hot orange paint, because a goat (r 44) at 164 covers 120-208. Any opaque swirl outside the collider keeps the
"goat inside the hole" read. The only clean answer is that nothing opaque sits outside the surface the goat stands on. That is the
contract the moon already follows (`moon.png` drawn at body_r × 2.08, so the art matches the collider). Our characters follow it too:
"sphere-shaped so the circle collider matches the art" (VISION).

Why B (grow the collider to 264) is wrong, even before the gameplay cost:
1. **The painted edge is not a surface.** The sprite's outer edge is ragged brush strokes with a dark maroon halo. A goat resting on
   it would still float over paint, not stand on a thing. B would still need a rim, so B costs a rim AND a gameplay change.
2. **The sprite is not round.** `black_hole.png` is 893×825 and is drawn into a square rect, so it is stretched 8% vertically and
   spins as a lumpy ellipse. You can see the halo double-edge top-right of the disc in `_0072.png`. A collider at 264 would make
   that lumpiness a physics lie: goats would hover off the paint at some angles and sink into it at others.
3. **It moves numbers that were just measured.** WK-256d's escape and landing data (where dry goats land, the orbit band, the
   core-refuel pump WK-270) all assume a 120 core. Doubling the core's footprint at the centre of a 4800-wide arena is a level
   redesign, not an art fix.

Scope rule for the code (keeps the lethal read honest):
- **Solid core (`body_r > 0`)** → the new rimmed look in this brief.
- **Lethal core (`lethal_core_r > 0`, `body_r == 0`)** → keep today's big swirl-around-a-hole draw untouched. A hole you die in
  SHOULD look like a hole. No current level uses this path; do not delete it.
- Rim art is per tier, because the rim's colour is the tier contract ("same mat = same bounce, everywhere"). BLACK HOLE BRAWL's
  core is `trampoline` (the JSON omits `tier`, the default is `trampoline`), so it gets the blue/yellow trampoline rim, the same
  toy as the six island mats around it. SINGULARITY's core is `bumper` (not in any circuit today): §4.3.

---

## 2. Palette (existing names only)

| Use | Name / source | Hex |
|---|---|---|
| Rim pillows (contact side, outer half of the band) | trampoline primary, `ArenaRenderer.TIERS["trampoline"].primary` | `#2F6BD8` |
| Rim canvas band (inner half) + X-stitches | trampoline support | `#FFD23F` |
| Rim outlines (both edges) and pillow seams | outline chocolate | `#3B241B` |
| Bumper rim variant (§4.3) | bumper primary / support | `#98A1AF` / `#F4F6F9` |
| Outer haze tint | the existing field-ring violet (`Color(0.62, 0.45, 1.0)`) | `#9E73FF` |
| Underlay disc (backing fill, never seen as a shape) | the hole's own violet-black, sampled from `black_hole.png` | `#1A0524` |
| Infall sparkles | the existing sparkle cream (`Color(1.0, 0.9, 0.6)`) | `#FFE699` |

No new colours. No hot orange, gold or magenta anywhere outside the rim.

---

## 3. Layout (back to front). All sizes are world px at body_r 120; code them as multiples of body_r.

Everything stays in `GravitySource` at `z_index = -2` (under platforms, goats, props; WK-97 stays fixed).

| # | Layer | Asset | Size / position | Motion |
|---|---|---|---|---|
| 0 | Field-extent ring | code arc (as today) | radius = `radius` (1600) | unchanged |
| 1 | Outer haze | existing `assets/particles/glow_01.png` | centred, diameter 4.0 × body_r (**480**), modulate `#9E73FF` at alpha **0.55**, normal blend | static |
| 2 | Underlay disc | code fill (backing only) | radius 0.87 × body_r (**104**), `#1A0524` | static |
| 3 | Swirl (the trampoline canvas) | existing `assets/objects/black_hole.png` | centred, **aspect-correct**: 2.0 × body_r wide (**240**) × 2.0 × body_r × 825/893 tall (**222**). Its ragged edge and maroon halo end at ≤ 120 and hide under the rim | keep today's spin, 0.5 rad/s |
| 4 | Rim | NEW `assets/objects/core_rim_trampoline.png` (§4) | centred square, side 2 × (body_r + 8) = **256**. The band runs from r **100** (inner edge) to r **128** (outer edge): **28 thick** | **static, never rotated** (it is lit top-left like every mat) |
| 5 | Infall sparkles | existing `assets/fx/star_sparkle.png` | **3** sparkles, **24** world px, modulate `#FFE699` | spiral in from 1.9 × body_r (**228**) to 1.07 × body_r (**128**) over **1.4 s** each, staggered 120°/0.47 s, about 0.75 turn per trip, alpha fades to 0 over the last 30% of the trip; loop |

Why these numbers:
- **Rim 100-128:** the mats are `MAT_H` 28 tall and rise `MAT_RISE` 8 above the collider top. The rim is the same toy at the same
  thickness, rising 8 past the 120 surface. A resting goat (centre 164, feet at 120) overlaps the rim by 8, exactly as it overlaps
  an island mat. At brawl zoom (~0.49 screen px per world px on a 1600 frame) the rim is ~14 screen px, the same as an island mat
  and above the ~10 px legibility floor (art-pipeline §7).
- **Swirl inside:** the hole shrinks to r ~48 world (~24 screen px) inside a gold-then-violet swirl band. The swirl's outer violet
  sits against the yellow canvas band, so the rim's inner edge reads (violet vs yellow plus the chocolate line). The black-hole
  identity survives; it now reads as a toy.
- **Underlay:** the swirl texture's alpha edge is lumpy; at some spin angles it pulls inside r 100. The underlay stops sky from
  showing through that gap. It must never be visible as a flat disc (see §6 check D).
- **Haze:** this keeps the centrepiece's presence (it used to be 528 across of opaque paint; now 256 opaque plus a 480 soft glow).
  With glow_01's falloff it is ~0.2 alpha just outside the rim and ~0 by r 240. It must read as light, never as a surface.
- **Sparkles replace the 6 px code dot** (`draw_circle(spx, 6.0, ...)`). That dot is a code-drawn primitive the owner has already
  ruled against, and at 12 world px it was invisible at play zoom anyway. Sparkles that ride inward and vanish at the rim tell the
  player "it pulls" without painting a band where goats stand.

Delete from the solid-core path: the `core_r * 4.4` swirl rect, the old sparkle dot, and the comment "the painted swirl extends
beyond it" / "must read as LETHAL" (true only for the lethal path; say so in the comment).

---

## 4. New asset: `assets/objects/core_rim_trampoline.png`

### 4.1 Spec
- **Subject:** a round toy trampoline frame seen straight-on (face-on, a perfect circle, no perspective tilt), with an empty
  centre. It is the island mat (`assets/world/tiers/mat_trampoline.png`) bent into a closed ring: puffy glossy blue pillow
  segments on the OUTER half of the band, a yellow canvas strip with small cream X-stitches on the INNER half.
- **Geometry:** the band's inner edge is at **78%** of the outer radius (100/128). Acceptable range after intake: **76-80%**.
  About **28-32** pillow segments around the ring, all the same size, evenly spaced, no unique details (the quiet-middle rule
  applies all the way round). Thick chocolate outline on both the outer and inner edge, and chocolate seams between pillows.
- **Lighting:** top-left gloss highlights on the pillows (as on the mat). Because it is lit top-left it is never rotated in code.
- **Background:** generate on a **solid flat #FF00FF magenta** background, filling the centre hole too. The corner flood
  `keyout` cannot reach an enclosed hole; `keyout-color` can (§4.2). Magenta does not appear in the subject.
- **Delivered size:** 512 × 512 after intake (2× headroom over the largest camera zoom). Square, ring touching the trim box.

### 4.2 Generation and intake
Attach: `assets/reference/style_north_star.png` AND `assets/world/tiers/mat_trampoline.png` (the family reference; use the
"same exact X, now as Y" technique).

Prompt (trampoline):
> "Image 2 is the trampoline platform mat from my game. Make the same exact trampoline mat, same style, same colours, same puffy
> glossy blue pillow segments and the same yellow canvas strip with little cream X-stitches, but bent into a CLOSED PERFECT
> CIRCLE: a round ring seen perfectly straight-on from the front, no perspective, no tilt. The blue pillows are on the OUTSIDE of
> the ring, the yellow canvas strip is on the INSIDE edge. The ring band is thick: the empty hole in the middle is about 78% of
> the ring's total width. About 30 identical, evenly spaced pillow segments all the way round, no unique details anywhere. Thick
> clean dark-chocolate outline on both the outer edge and the inner edge. Glossy toy highlights lit from the top-left. Style:
> high-quality glossy cartoon game art, thick clean dark-chocolate outlines, vibrant saturated colors, soft plastic-toy shine
> highlights. IMPORTANT: put it on a solid flat pure magenta (#FF00FF) background, and the hole in the middle of the ring must
> also be solid flat pure magenta. No shadow, no glow, nothing inside the ring. Square image, ring centred and filling the frame."

Intake:
```
python tools/art.py keyout-color tools/out/wk/WK-275/core_rim_trampoline_raw.png assets/objects/core_rim_trampoline.png --key ff00ff
python tools/art.py resize assets/objects/core_rim_trampoline.png assets/objects/core_rim_trampoline.png 512
python tools/art.py check assets/objects/core_rim_trampoline.png
```
Asset acceptance (before any code touches it):
1. `check` OK; the centre pixel and a 20 px patch around it are alpha 0.
2. Round: bbox width and height within 2% of each other; outer edge touches the trim box on all four sides (±3 px).
3. Inner/outer radius ratio 0.76-0.80 (measure the inner chocolate line along 4 axes).
4. No magenta fringe on either edge at 100% zoom. If there is, regenerate. Do not hand-paint.
5. Side by side with `mat_trampoline.png` at 64 px wide: same blue, same yellow, same toy. If it reads as a different object
   (a tyre, a lifebuoy, a donut), regenerate.
Then add a `CATALOG.md` row (SHIP-CANDIDATE, prompt above) and update the `objects/black_hole.png` row: "solid cores draw it as the
rimmed canvas at 2.0 × body_r (WK-275); lethal cores keep the 4.4 × span".

### 4.3 Bumper variant (SINGULARITY): same session, not a gate
`assets/objects/core_rim_bumper.png`: same geometry, same prompt via "same exact ring, same size, same style, now as a grey foam
bumper ring" with `#98A1AF` grey pads and small glossy `#F4F6F9` white studs (the bumper-post language), no yellow strip (the
whole band is grey pads + studs). Code loads `core_rim_<tier>.png`. **If the file for a core's tier is missing, that core keeps
today's draw** (no tinted fallback: a tinted trampoline rim on a bumper core would be a tier lie). SINGULARITY is in no circuit,
so it does not block WK-256d. File a follow-up if it ships without the variant.

---

## 5. Bounce response (makes the rim feel like a trampoline, not a hoop)

On a goat bouncing off the core body (the same `surface_bounced` event the islands react to; throttle 100 ms like the islands):
- **Rim pulse:** uniform rim scale 0.95 → 1.03 → 1.00 over 0.07 s + 0.05 s, the same timing as the standard mat pulse in
  `ArenaRenderer._on_surface_bounced`. The swirl and haze do not pulse.
- **Tier ring flash** at the contact point in the tier primary (`#2F6BD8` here), i.e. the same `_ring_flash` the islands get.
  The programmer picks the wiring (register the core body with the renderer, or an equivalent call). The look must be identical
  to an island bounce.
- No new FX beyond these two.

Constants (sizes, alphas, sparkle timing, pulse) go in `Tuning.gd` under a `wk275_` prefix, per house rule.

---

## 6. Acceptance: rendered captures I grade (QA or the programmer takes them; I do not grade asset files)

Run BLACK HOLE BRAWL rendered, 4 goats (P1 + 3 CPU is fine), default brawl camera unless stated. Use
`python tools/gbplay.py screenshot tools/out/wk/WK-275/<name>.png` and `eval` to place goats. Save 1080 raws, not only the 1280
gbplay downscale. Name files exactly as below.

| Capture | How | Pass |
|---|---|---|
| **A1-A3 `rest_top` / `rest_side` / `rest_bottom`** | one goat resting on the core at the top, the left side and the bottom (eval-teleport onto the surface, let it settle), others elsewhere | The goat's body is entirely against sky/haze; no swirl paint behind its body. Its feet meet the blue pillows. It reads "standing ON the ring" in all three. |
| **B1 `pogo_contact`** | a goat bouncing on the core, the contact frame (or within 2 frames) | Rim pulse visible (rim visibly bigger/smaller than in A), blue ring flash at the contact point, same look as an island bounce. |
| **B2 `pogo_apex`** | same goat at the top of the hop | A clear sky gap between goat and rim; the goat is obviously outside the black hole. |
| **C1 `wide_4`** | default camera, all 4 goats alive, at least one goat on or within 50 px of the core | Find all 4 goats in under 1 s. The core reads at a glance as the same blue/yellow toy as the island mats. No hot paint outside the rim. |
| **C2 `wide_4_far`** | the widest the camera goes on this arena (goats spread to opposite islands) | Rim still a continuous blue/yellow ring, not a 1-px hairline; swirl still identifiable as a black hole. |
| **D1 `close`** | camera zoomed in near its max on the core (eval the camera zoom), 3 frames ~0.5 s apart | The rim is a perfect circle, not stretched. No sky gap between swirl and rim at any spin angle. The underlay is never visible as a flat disc. The haze has no hard edge. No seams. Sparkles visible and vanishing at the rim. |
| **E1 `blind_read`** | show A1 + C1 to a no-context agent: "What happens to a goat that touches the round thing in the middle?" | Answer says it bounces / it's a trampoline / you land on it. Fail if it says "sucked in", "dies" or "falls inside". |
| **F1 `singularity`** | SINGULARITY rendered, one still | Bumper rim if §4.3 landed; otherwise today's draw unchanged (no crash, no tinted trampoline rim). |

Also attach one `tools/rec` recording of ~10 s of 4-CPU play on BLACK HOLE BRAWL with WK-256d ON (`rec_sheet.py` sheet), so I can
check motion: pulse not flickering on resting contact, sparkles not strobing, rim not shimmering while the swirl spins.

Automatic Fix items: any opaque swirl outside r 128; the rim rotating; rim drawn narrower than 28 world px; a visible flat disc;
a code-drawn ring standing in for the sprite.

---

## 7. Notes for other roles (not part of this build)
- level-designer: `black_hole_brawl.json`'s `design_intent` still describes a lethal core r 90; the live JSON is a solid trampoline
  core r 120. Refresh the text when you next touch the file.
- The moons (TWIN MOONS, trampoline tier) carry no tier read either. They are not wrong-looking the way this core is, so no
  action now. If CD playthroughs show players misjudging the moon's bounce, the same rim language is the fix.
