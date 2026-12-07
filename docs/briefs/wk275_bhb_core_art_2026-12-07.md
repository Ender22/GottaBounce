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

---

## § Grade (2026-12-07)

Graded build: 965a809. Captures `tools/out/wk/WK-275/accept/` (A1-A3, B1, B1+2f, B2, C1, C2, D1 ×3, F1, G1 sheet and core
strip f176-199), recording `tools/out/rec/WK-275_on_black_hole_brawl`. I read every capture at 1080 and made 3× crops of the core
from A1-A3, B1/B1+2f/B2 and D1. I graded from those crops and the full frames, not from the asset file.

### Verdict: **FIX** (3 small items, then a fresh blind read). The direction is right and the WK-275 defect is gone.

**What ships as built (no change):**
- **The defect is fixed.** In A1/A2/A3 the goat's body sits entirely on sky. Its feet meet the blue pillows at the top, the side
  and the bottom. No hot paint sits behind any goat in any capture, including the 24-frame motion strip. Nobody reads as "inside the
  hole" any more.
- **The rim is good polish.** D1: round, no seams, no stretching, no sky gap between swirl and rim at three spin angles, and the
  underlay is never visible as a flat disc. The X-stitches survive at close zoom. It never rotates. Up close the pillows read a
  little like beads, but at play zoom the ring reads as the same blue-over-yellow strip as the island mats in C1/C2. Accepted.
- **C1/C2 wide shots:** all 4 goats found in under 1 s. The core reads at a glance and is still a continuous ring at the widest
  camera. No opaque paint outside r 128.
- **The haze is faint, and that is correct.** It reads as a violet bloom in C1 and never as a surface. Do not raise it.
- **Sparkles:** visible and riding inward. No strobing at the loop seam in the strip.
- **A1-A3 as pre-contact frames:** accepted. A trampoline-tier goat never settles; the frame before contact is the honest "resting"
  pose.
- **F1 SINGULARITY:** the old draw is intact and nothing broke. The missing bumper rim is the allowed fallback (§4.3). File it as
  WK-275b [P3]. It is not a gate.

**Fix list (gameplay-programmer; presentation only, constants in `Tuning.gd` `wk275_*`):**

1. **Separate the gold swirl from the yellow canvas band (inner lip shadow).** At some spin angles the swirl's gold arms run
   straight into the yellow band, so only the blue pillows carry the trampoline read (D1 frames 1 and 3, B1 left side). Draw a
   static shading annulus AFTER the swirl and BEFORE the rim:
   - inner radius 0.70 × body_r (84), outer radius 0.84 × body_r (101, tucks under the rim's inner chocolate line);
   - colour `#1A0524` (the underlay colour);
   - per-vertex alpha 0.0 at the inner edge rising to 0.9 at the outer edge, 64 segments (`draw_polygon` with vertex colours);
   - new constants `wk275_lip_r0_mult` 0.70, `wk275_lip_r1_mult` 0.84, `wk275_lip_alpha` 0.9.

   It reads as the trampoline bed dipping under the frame, and it gives the yellow band a dark edge on its inside at every angle.
   Pass: in a 3-frame close strip (D1 method, ~0.5 s apart), a dark band of at least 3 screen px separates gold from yellow all the
   way round in every frame, and the yellow band shows as a continuous ring in a 3× crop of the C1-zoom core. The shading must not
   read as a hard-edged disc (it is a gradient).

2. **Orient the core's ring flash to the contact.** `_ring_flash` is a fixed horizontal oval (scale 22×16 → 95×62), which suits a
   flat island top. On the round core, side and bottom contacts show a horizontal oval floating across the rim (G1 strip row 3:
   large ovals beside the core that look like stray debug ellipses).
   - For the core path only, rotate the flash so its short axis lies along the contact normal: `rotation = n.angle() - PI/2`.
     A top contact then matches an island flash exactly.
   - Add an optional `n` parameter (default = no rotation) so island calls are unchanged.

   Pass: B1-style contact frames at the top, side and bottom of the core. The oval lies tangent to the rim at the contact point in
   all three.

3. **Make the rim pulse visible.** At 0.95 → 1.03, A1 and B1 are indistinguishable at play zoom. Set `wk275_pulse_lo` 0.92 and
   `wk275_pulse_hi` 1.06; keep the timings (0.07 + 0.05 s) and the 100 ms throttle. Pass: in a B1 contact frame vs the A1 frame at
   the same camera zoom, the rim's outer diameter differs by at least 4 screen px. In a resting-pogo recording (≥ 5 s) the rim
   must not read as a constant flicker; if it does, raise the throttle to 150 ms rather than cutting the amplitude.

Not changing: swirl tone/brightness, rim art, haze, sparkles, sizes. Do not dim the swirl in this round (see E1).

### E1 blind read: not a pass, not a fail. It targets the read through Fix 1 + 3, then re-run as below.

The answer, "gets pulled in or flung … a hazard or bouncy pad", does not hit my fail words ("dies", "falls inside"). "Pulled in"
is literally true here: it is a gravity well. "Flung" and "bouncy pad" are the read I asked for. The hedge "hazard" comes from the
black pupil inside hot gold. It is a black hole and it does pull, so that is partly on-fantasy ("avoid the hungry core" is the
level's original premise). What makes it a hedge rather than a read is that the only trampoline cue in a still is the blue pillow
ring: the yellow band drowns in the gold (Fix 1), and in motion the pulse is invisible (Fix 3). Fix those two cues before touching
the swirl.

**Re-run protocol (after Fixes 1-3, fresh captures):**
- 3 independent no-context agents: fresh context, no repo access, no game name, never the words "black hole", "trampoline" or
  "gravity".
- **Still:** a 600×400 crop around the core from a C1-zoom 1080 frame, with one goat on the rim. Question: "In this game, what
  happens to a character that touches the round object in the middle? One sentence."
- **Motion:** then a labelled 4-frame strip (approach, contact, contact+2f, apex) of one goat bouncing on the core top, at C1
  zoom. Same question.
- **Pass:** for the still, ≥ 2 of 3 name bounce / land on / pad / trampoline as the outcome, with no death or damage word
  ("pulled toward it" is fine). For the strip, 3 of 3 say it bounces.
- If the still fails but the strip passes 3/3, I accept: one contact teaches it, and a slightly menacing black hole at rest fits the
  arena.
- If the strip fails, the next round dims the swirl (`modulate` ~0.8 value) so the rim becomes the brightest thing in the core.
  That is a FIX on swirl tone, not a redesign.

**Gate:** the WK-275 defect ("goat inside the black hole") is resolved in 965a809. Fixes 1-3 are small and should land with the
E1 re-run before WK-256d ON reaches a player build. QA captures for the regrade: D1-style close strip (Fix 1), B1 at top/side/bottom
(Fix 2), A1 vs B1 same zoom (Fix 3), ≥ 5 s resting-pogo recording, and the E1 answers verbatim.

---

## § Re-grade (2026-12-07)

Graded build: 5383822. Evidence `tools/out/wk/WK-275/accept2/` and `blind2/` (answers verbatim in `blind2/answers.txt`).
I looked at `C1zoom_core_3x.png` and at D1_spin 1/3/5 cropped at 2×. I also looked at B1_contact top/side/bottom cropped around
the core, `pogo_rec_sheet_f000-059.png`, and both blind-read images exactly as the readers saw them.

### Verdict: **SHIP.**

**Fix 1, inner lip shadow: PASS. Ruling on the 2 px minimum: accepted.**
- **What the 3 px bar was for:** a proxy for "gold never runs into the yellow band at any spin angle".
- **Measured:** the median went from 2 px to 6-7 px. Rays under 3 px went from 109-112 of 180 to 0-2 of 180 (≤ 1.1%) across 11 frames
  covering the full spin. Even those rays still keep 2 px of dark, the rim's own chocolate line.
- **By eye:** the 3× still and my 2× spin crops show a continuous dark bevel all the way round in every frame, with no gaps.
- **Look:** it reads as the trampoline bed dipping under the frame. It is a soft gradient, never a hard disc, and it adds depth.
- No further change.

**Fix 2, flash orientation: PASS.** The oval lies tangent to the rim at the top, side and bottom contacts. The top contact matches
an island flash. No stray ovals in the pogo sheet.

**Fix 3, pulse: PASS.** The rim measures 126 → 117 → 122 px at zoom 0.5, so the pulse is visible. In the 60-frame sheet
the pulse lands only on contact frames, with no flicker during resting pogo. Keep the 100 ms throttle.

**Gameplay:** identical (1480 samples, diff 0), as required for a presentation-only change.

### Swirl dim to 0.8: **No.** The E1 result stands as ACCEPTED under the pre-set rule.

Read the still answers closely:
- **R1:** "the character can stand on the round object's blue rim, but the vortex inside … would suck in or kill". That is the
  correct model. The rim is the surface, and the inside looks deadly but cannot be reached. The collider seals it.
- **R2:** hedges between "pulled in" and "a bumper it bounces off".
- **R3:** "sucked in".

The fear comes from the **idea** of a black hole, not from how bright the swirl is. A swirl at 0.8 brightness is still a black
hole, so dimming would not change the semantic read. It would only make the arena's centrepiece duller. That is the washed-out
direction this studio has paid to leave.

The strip is how players actually meet the core, and it is 3/3 and emphatic: "like a round trampoline", "doesn't swallow it",
"rather than being swallowed". A wary first look at a black hole that then bounces you is on-fantasy ("avoid the hungry core" is
the arena's premise). WK-256d also makes the first contact come early, because a dry goat is pulled onto the core regardless of
what the player believes. One bounce teaches it.

**One watch item for the next CD cold playthrough (not a gate):** check that a first-time player does not burn fuel fleeing
the core in the first 30 s of their first BLACK HOLE BRAWL round. If they do, the fix is a bounce cue (e.g. a first-round
"BOUNCE!" pop on the first core contact), not the swirl tone.

**Gate:** WK-275 is closed from the art side. The core no longer blocks WK-256d ON from reaching players. Still open, not a
gate: WK-275b, the bumper rim for SINGULARITY (§4.3), [P3].
