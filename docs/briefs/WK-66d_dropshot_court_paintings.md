# Art brief: WK-66d Dropshot court interior paintings (beach / reef / dome)

Date 2026-11-20 · Backlog WK-66d (66d-1 art, 66d-2 wire) · Source CD6-06 (+ CD1 R-15, WK-98 SP-12, CD2 gap #4)
Pipeline: WK-122 frame-fill interiors (`ArenaRenderer.INTERIORS`, `_build_frame_interior`). Style targets: the WK-65 court cards
`assets/ui/courts/court_dropshot_{beach,reef,dome}.png` (brief `court_cards_2026-11-15.md` §3b rows 9-11, §5c I9-I11).

## 0. Problem
All three Dropshot courts draw `interior_arena_stadium.png` (dark night stadium). The select cards promise a sunset beach, a turquoise
reef cove and an indigo glass dome. Picking a court is a promise; the screen breaks it.

## 1. What the painting is (and is not)
- An **opaque full-bleed backdrop**, 1536x1024 (same as `interior_arena_stadium.png`), drawn scale-to-cover behind the court at z -93,
  vignette on top. The court's real geometry (bumper ceiling + walls, net, cream drop-tile floor, ball, goats) is drawn OVER it.
- So the painting is the **setting only**: NO net, NO court walls, NO floor tiles, NO ball, NO palms-as-platforms, nothing that reads as a
  standable ledge, goal or ball (WK-122 / B.5 rule 5). The card shows the court; the painting shows where the court is.
- Painterly, **no outlines** (outline = touchable), less saturated than foreground art.

## 2. Where things land (measured from `_court_frame_rect`, same for all three courts, bounds h=1600)
Visible in the 16:9 game view: painting **x 4-96 %, y 11-89 %**.

| Painting y | What sits over it in game | Painting rule |
|---|---|---|
| 0-21 % | off-screen / HUD scoreboard / ceiling bumper bar (17-21 %) | sky top, darkest band, plain |
| 21-53 % | the ball's main flight zone, goats flying | **quiet**: soft gradient, low contrast, nothing busy |
| 53-75 % | net (dark lattice, cream posts) + low play | the setting's signature (sun+sea / cove arch / dome ring) sits low here, **soft-edged** |
| 75-82 % | cream drop-tile floor (`#F2D29B`-ish) | must be **darker or cooler than the tiles** so the floor reads |
| 82-89 % | under-floor (ball falls through a hole here) | dark-ish ground, plain |

Sides: beach/reef walls sit at ~x 11 % / 89 %; the dome's narrower court leaves wide margins (x 4-16 %, 84-96 %) outside its walls,
so the dome's side zones must look finished. Side props (palms, coral) live at x 3-16 % and 84-97 %, low.

## 3. Readability contract (the ball is red/white/blue/yellow with a dark outline; goats are saturated with dark outlines)
- Play zone (y 21-75 %, x 15-85 %): mean saturation well under the ball's; local contrast low; no shape bigger than a goat with a hard
  edge. Post-process allowed: a soft-masked desaturate / contrast-flatten pass over that zone (tools pass, recorded in CATALOG).
- Beach sun stays a soft glow, never the brightest saturated disc on screen during a rally (it sits behind the net).
- Team-neutral: no red-left / blue-right bias. Reserved colours (VISION/arena brief): no `#FF4FA3` magenta, no `#FF6A2A` safety orange,
  no `#2F6BD8`+`#FFD23F` pair, no `#E6402C` hazard red.
- Mean L* >= 30 (WK-65 rule: "a coloured night, never the old black stadium"); dome is the dark one, beach and reef are light-mid.

## 4. Per court (palettes from court_cards §3b)
| id | File | Read | Palette | Signature |
|---|---|---|---|---|
| `dropshot_beach` | `assets/bg/interior_dropshot_beach.png` | SUNSET BEACH | sky `#1D6FAE` top -> `#FF9A4A` -> `#FFCA7A` horizon; deep-blue sea strip; dusky sand | low hazy sunset sun on the sea horizon, centred; one soft palm silhouette-ish clump low at each side |
| `dropshot_reef` | `assets/bg/interior_dropshot_reef.png` | CORAL COVE | turquoise `#0E7C8C` top -> `#8FF0DC` horizon; lagoon water; pale sand `#F4E3B5` (darker in shadow low) | soft rock arch + islets on the lagoon horizon; coral-orange `#FF7F50` / yellow coral clumps low at both sides. NO sun, NO palms, not underwater |
| `dropshot_dome` | `assets/bg/interior_dropshot_dome.png` | THE DOME | indigo night `#232A52` -> `#4C5F96`; cool spotlight cyan `#7FF6FF` accents | glass geodesic dome struts arcing across the top third, stars through the glass, a ring of soft cool spotlights; a dim indoor arena wall band low. NO sand, NO sun, NO sea |

## 5. Prompts (ChatGPT in Chrome, one chat, attach the card for that court + `assets/reference/style_north_star.png` once)
Shared suffix (painterly interior suffix, verbatim from themed_platforms_and_interiors B.3):
> "Soft dreamy painterly style with NO outlines anywhere, muted and less saturated than foreground cartoon game art, low detail density,
> no characters, no text, no borders. Full-bleed wide landscape composition filling the entire image."

Shared layout clause:
> "This is a BACKGROUND painting that sits behind a 2D side-view game court; the game draws its own net, walls, floor and ball on top, so
> paint NONE of those: no net, no posts, no walls, no floor tiles, no ball, no platforms or ledges. Straight-on side view at ground level.
> Keep the whole middle of the image (from about 20% to 75% of the height) calm, soft and low-contrast with no busy detail, because the
> ball and characters fly there. Put the main landmark low and centred, around 55-70% of the image height, soft-edged. The bottom 20% is
> plain ground in shadow, darker than pale sand. Left-right roughly symmetric, quiet near the side edges. 1536x1024 landscape."

Per-court text: see the prompts recorded with each file in `assets/CATALOG.md`.

## 6. Acceptance (66d-1 + 66d-2, from BACKLOG)
1. Rendered 1080p stills, each court at kickoff and mid-rally (`tools/out/wk/WK-66d_<court>_{kickoff,rally}.png`).
2. Blind read: "beach" / "reef" / "dome" without the name.
3. Ball and net contrast held (ball vs painting), tiles read against the ground band, no letterbox / no flat housing band.
4. Opaque, no outlines, no false gameplay silhouettes, reserved-colour scan clean.
5. `INTERIORS` entry per painting with `housing` = sampled edge tones (top, bottom) so shake spill matches the painting.
6. Art-director Ship. Stopgap if 66d-1 fails twice: re-art the three cards to the stadium they are.
