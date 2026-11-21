# Art brief: Herd expansion 6 -> 10 (WK-241a), four bold new goats

Date 2026-11-21 · Author: art-director · Backlog WK-241 (epic), this is 241a · Owner request:
`docs/feedback/owner_2026-11-21_herd_expansion.md` ("much bolder designs, like a goth one, a devil one, a rugged bearded one,
etc. of course with the same general body proportions tho for balanced gameplay") · Ruling: DECISIONS 2026-11-21 "OWNER RULING:
HERD GROWS TO 10".

Read with (do not contradict): `docs/specs/herd_expansion_inventory_2026-11-21.md` (241c, what defines a goat in code),
`docs/specs/herd_lobby_10_2026-11-21.md` §7 (241b, the picker's art and colour gates; this brief meets them),
`docs/briefs/character_art_bible.md` (hard rules §0, prompts §2-3, grading §6), `docs/briefs/character_select_busts.md`
(portrait recipe §4), `docs/briefs/character_theme_bible.md` (tone; its §2 "6 heroes + 2 recolour slots" is superseded),
`docs/briefs/ghost_goats_2026-11-14.md` (ghost shader on the idle), `docs/briefs/damage_pulse_visual.md` (red body flush).

This is a brief, not a build ticket and not a grade. No code. Grading is from in-game screenshots only (§9).

---

## 0. The decision in one screen

| # | Name | Concept | Identity colour | Skin key | Template goat | Sports |
|---|---|---|---|---|---|---|
| 7 | **MOPE** | Goth. Deadpan sulky teen who secretly loves bouncing | ultramarine `#2D12B2` | `indigo` | BUTCH (blue) | Brawl/Trials only (fails the 90 deg team rule) |
| 8 | **IMP** | Devil. Cackling little prankster | black-cherry wine `#8E1450` | `wine` | ZIGGY (green) | Brawl/Trials now; RED later |
| 9 | **GRIT** | Rugged bearded mountain goat | pine `#1F7A5A` | `pine` | BILLY (orange) | Brawl/Trials now; BLUE-eligible |
| 10 | **CHIVO** | Masked luchador high-flyer (my pick for the 4th) | aqua `#2BD9CA` | `aqua` | POGO (pink) | Brawl/Trials now; BLUE later |

- Every new goat is the **same blob**: same body, same jetpack, same outline, same shine, same hitbox (`BODY_RADIUS` 44), same idle
  framing (body = 66 % of the idle's width, centred at (0.57, 0.51)). The boldness lives only in decoration, inside a measured
  envelope (§3).
- **Each new goat owns a different decoration channel**, so the four never blur with each other or with the six:
  MOPE = a dark mass on TOP (hair) · IMP = dark SPIKES up and behind (horns + tail) · GRIT = a dark mass on the BOTTOM-FRONT
  (beard) · CHIVO = a light band across the FACE (mask). The six originals vary only by horn shape (plus Puff's fluff and
  Billy's goatee). That gives us a pattern channel that still works when colour fails (colourblind players, greyscale, ghosts).
- **Two of the four are deep colours (MOPE, IMP).** The bright hue wheel is full: the UX search (241b) and mine agree. Their dark
  bodies carry bright bone and white elements so they still read on night stages (§5.4).
- **Per goat: 4 generated PNGs** (idle, squash, charge, portrait). The full runtime set is **6 files** (+ `.import` each) once
  you add the 2 bleats, which are audio (241f), not art. 16 generations for the set, plus re-rolls.

---

## 1. Fantasy-fit check (GAME_ESSENCE)

The herd is a skin over validated feel. Nothing here touches physics: same radius, same collider, same squash/stretch rig, and the
feel deltas are off today (all goats play as Standard, inventory §0). What the four add to the core verbs:
- **SUPER-SMASH:** each charge pose still has a readable "pointy end" (IMP's black horns, GRIT's heavy horns, CHIVO's head-first
  dive, MOPE's horns with the hair streaming back). The kill move stays legible.
- **FLY:** CHIVO is the high-flyer. Diving off the top rope is the jetpack fantasy.
- **"One more round"**: owner's direct ask. Ten named personalities, four of them loud, is a reason to pick again.
- **Readable chaos (pillar 5)** is the risk. Two deep bodies and two more dark decoration masses must not turn a 4-goat brawl
  into "four lumps". That is why §3 caps the decoration, §5 gates the colours, and §9 makes the in-game 4-goat stills the hard gate.

---

## 2. The four goats

Accessory palette for the new four (the bone rule, extended; see §4 for why):
- **BONE** `#F2E6D0`: horns (default), plaster, wristbands, mask base, streaks.
- **INK** `#241C2E`: a soft violet-black. It is never pure `#000`, and every ink shape carries a cool lavender-grey gloss
  highlight (`#8C86A8`-ish) so it reads as a glossy toy, not a hole. Used for hair, beard, IMP's horns and tail, mask trims,
  eyeliner and brows.
- Nothing else. No red, gold, purple or any other colour on an accessory. A chromatic detail is allowed only if it is tiny
  (≤ 2 % of the silhouette). Body = the player colour. Accessories = neutral. Same contract as the bone horns and the orange
  jetpack on the six.

### 2.1 MOPE — goth — ultramarine `#2D12B2`
- **Personality:** a deadpan, bored, eye-rolling teen who insists this is all very lame, then giggles every time she bounces.
  The joke is the gap between the attitude and the "wheee". Sulky, never sad.
- **Lobby blurb (33/40):** `Ugh. Fine. I'll bounce. ...Wheee.`
- **Silhouette hook (play zoom):** a glossy ink **side-swept fringe** sits on top of the ball like a smooth cap and droops down
  over the front eye. At 45 px she is "a dark-blue ball with a black cap and one big white eye". No other goat has a dark
  top mass.
- **Horns:** two small bone horns curving gently back, poking up through the hair at the back of the head. The bone gives her
  a bright point on night stages.
- **Eyes/face:** one visible eye, big and white, half-lidded, with an ink winged-eyeliner flick and 3 bold lashes. Small flat
  "meh" mouth with ink lipstick.
- **Portrait/close-up details** (fine to lose at play zoom): an ink choker with a tiny bone-white cute bat charm, and 2 bold
  ink/bone stripes on each stubby arm (arm warmers).
- **Avoid:** skulls (a skull is our DEAD HUD icon, `ui/skull.png`), crosses, pentagrams, ankhs, coffins, blood, fangs, spider
  webs, anything that reads sad or self-harm. She is bored, not depressed.
- **Charge:** head tucked, fringe flattened and streaming back, the two bone horns forward, one-eyed deadpan determination.
- **Squash:** the fringe splats flat and wide like a pancake hat, and her eye pops open in surprise.

### 2.2 IMP — devil — black-cherry wine `#8E1450`
- **Personality:** the cackling prankster. Whoopee cushions, rubbing his little hands together, always the instigator. He's
  not the rival (that's VEX, the theatrical diva). He's the chaos gremlin who laughs when *he* gets launched too.
- **Lobby blurb (30/40):** `Pranks first. Questions never.`
- **Silhouette hook:** **three ink spikes**. Two short, thick devil horns point UP from the head (slightly out, then up), and the
  spade tip of a thin ink tail curls up behind the jetpack. At 45 px he is "a dark-red ball with black prongs and a white grin".
- **Horns: INK, not bone (the one horn exception, §4 E2).** Short, about 0.25-0.30 D tall, thick at the base, sharp tips,
  a white gloss line.
- **Tail:** a thin ink tail from the back-bottom that curls UP behind the jetpack. The spade (arrowhead) tip shows just above
  the jetpack top. **It never sticks out further left than the jetpack nozzles** (that would widen the canvas and shrink him, §3).
- **Face:** the widest grin in the herd, cheek to cheek and toothy, with 2 tiny white fangs at the corners. Arched ink V-brows,
  narrowed sly eyes. The white teeth are his bright element on dark stages.
- **Why not red (hard rule, measured):** the body damage read is a crimson flush, `Tuning.dmg_tint` `#E32020`, lerped over the
  body at alpha 0-0.35 (Lv1) and 0.25-0.70 (Lv2). That is how players see who is one hit from a ×2.08 launch. On a brick-red body
  `#B22430` that flush shifts the body by only ΔE 4.3 at Lv1 peak and 8.3 at Lv2 peak. The worst of the six today is BILLY at
  8.8 / 16.0. On black-cherry `#8E1450` it is **11.0 / 21.0**, better than BILLY. Red also collides with Sports RED, the
  deny/DISCONNECTED red and low-fuel red. The devil read comes from the horns, the tail and the grin. That is shape, so it
  survives colourblindness better than red would anyway.
- **Avoid:** a pitchfork or trident (it reads as a held weapon in a no-guns game and adds width), wings (width), flames on the
  body, pentagrams, "666", any text, a goatee (the beard is GRIT's and BILLY's channel), and the classic red devil-with-pitchfork
  logo look (§7).
- **Charge:** ink horns forward like two spear points, tail streaming back like a pennant (inside the frame), cackling grin.
- **Squash:** horns stay up, tail springs straight up like a startled cat's, grin turns to a wide "eek".

### 2.3 GRIT — rugged bearded — pine `#1F7A5A`
- **Personality:** the unbothered mountain man. Raised on the coldest crag, sleeps in snowdrifts, says maybe one word a match,
  and it's "Hm." BILLY is the chatty grandpa veteran. GRIT is the strong silent type in his prime.
- **Lobby blurb (33/40):** `Raised by avalanches. Unbothered.`
- **Silhouette hook:** a **huge bushy full beard** in ink with 2-3 bone-grey streaks. It covers the lower front of the face and
  the upper chest like a bib, in chunky clumped shapes (not thin hairs). At 45 px he is "a pine-green ball with a big dark
  beard". The opposite read from BILLY's small, tidy, bone goatee, which is deliberate.
- **Horns:** thick, heavy, ridged bone horns curving back over the head (mountain-goat style). The front horn tip is chipped:
  battle-worn, not broken.
- **Face:** very bushy ink eyebrows, one eye squinting, a confident gritted half-grin peeking out of the beard, and a small cream
  sticking-plaster cross on the forehead (rugged and cute; no scars, no blood).
- **Charge:** massive horns forward, beard blown back over the shoulder, teeth gritted. A bull-rush.
- **Squash:** the beard puffs out sideways, brows shoot up, and he says a silent "oof".

### 2.4 CHIVO — masked luchador high-flyer — aqua `#2BD9CA`
- **Personality:** a hype-man showman who narrates his own matches ("THE CHIVO FLIES!"), points to the sky before every dive,
  and treats every ledge as the top rope. BUTCH is the heavyweight brawler. CHIVO is the high-flyer. Wrestling has both, and
  the two read as rivals, not copies. (`chivo` is Spanish for goat.)
- **Lobby blurb (38/40):** `Off the top rope. Every. Single. Time.`
- **Silhouette hook:** a **bone-white luchador mask** across the top and face of the ball, down to just above the mouth, with
  bold ink lightning-bolt eye surrounds flaring back from each eye hole. At 45 px he is "an aqua ball with a white face band and
  black eye-wings". He is the only goat with a light face pattern.
- **Horns:** two short bone horns poking out through holes in the top of the mask.
- **Details:** one ink lightning bolt on the mask's forehead, ink criss-cross laces at the back of the head, bone wristbands on
  the stubby arms, and a huge open-mouth hype yell below the mask.
- **Mask budget:** the aqua body must stay the dominant colour (§3 coverage rule). The mask is the face, not the whole ball.
- **Avoid:** a cape (width), a championship belt (cuts the body in two at play zoom, and gold is a reserved UI colour), extra mask
  colours, and any real wrestler's mask (§7).
- **Charge:** the high-flyer dive. Head-first, mask and horns forward, both arms tucked to the sides (no arm sticking out ahead),
  yelling.
- **Squash:** a superhero landing with one fist down and the mask eyes wide.

### 2.5 Why CHIVO for the 4th (options considered)

| Option | Channel it owns | Verdict |
|---|---|---|
| **LUCHA (CHIVO)** | light FACE pattern (mask) | **Pick.** It's the only unused channel (every other bold idea is another top mass or a width problem). A white face band on a coloured ball is the strongest value pattern we can add at 45 px, and it holds in colourblind and greyscale views. It feeds the FLY and SMASH verbs (the high-flyer dive is the super). Cute and family-friendly by default. |
| PUNK (spiked mohawk, studded collar, safety pins) | top mass | Rejected. Its top mass would compete with MOPE's hair, and it's a second "subculture kid" next to the goth. Studs and pins turn to noise at 45 px. |
| ASTRO (space cadet, fishbowl helmet) | outline ring | Rejected. A helmet around the head enlarges the silhouette, which reads as a bigger body or a shield (it breaks the "same ball" contract), and the glass reflections fight the gloss. |
| PIRATE (eyepatch, bandana, earring) | — | Rejected. The eyepatch duplicates MOPE's hidden eye, a bandana hides the horns, and the classic skull-and-crossbones collides with the DEAD icon. |

### 2.6 Names (checked)
- **≤ 5 letters, letters only** (lobby §7: CPU tag sized for "BILLY CPU"; portrait file = the lowercased name).
- **New initials M, I, G, C.** None is shared with the six (P/B/Z/P/V/B), so the HUD and kill list never show two similar
  4-letter words with the same first letter.
- **Collision checks:**
  - **MOPE:** no notable character.
  - **IMP:** a generic noun, not a single franchise character.
  - **GRIT:** no notable character.
  - **CHIVO:** a common Spanish noun ("goat"). Means "cool" in Salvadoran slang. No offensive reading I could find.
- **Rejected names:**
  - GLOOM (a Pokémon), NYX (Hades), RAVEN (Teen Titans), SABLE (Animal Crossing), MAVIS (Hotel Transylvania).
  - LUCI (Disenchantment's cute demon), DIABLO.
  - CRAG (sounds like KRAGG, Rivals of Aether: same genre), BUCK (Ice Age's rugged adventurer), BRAWNY (paper-towel lumberjack).
  - RAYO (Rayo de Jalisco, a real luchador), PRIMO (a real wrestler), NACHO (Nacho Libre), CHISPA (6 letters).
- Skin keys are colour words like the six: `indigo`, `wine`, `pine`, `aqua`. Files: `bouncer_<key>_{idle,squash,charge}.png`,
  `portrait_{mope,imp,grit,chivo}.png`.

---

## 3. Body, size and the decoration envelope (hard constraints)

**Why it's strict:** the sprite scale is computed from the idle's WIDTH (`Player.gd:427`:
`scale = 2.2 R / (idle_width * 0.66)`). The code assumes the body ball is 66 % of the idle width and sits at (0.57, 0.51) of the
texture. A beard or tail that widens the canvas **shrinks the drawn body** on the same hitbox. Squash and charge are drawn at the
idle's world width (`Player.gd:545, 555`), so their compositions must match too. Measured on the six (body-hue bbox): body width
/ canvas width = **0.645-0.66** for all six.

Let **D** = body ball diameter in texture px (≈ 0.66 × idle width). For a 712-px-wide idle (BILLY) D ≈ 470 px. In game
D = 96.8 world px, which is ~45 screen px at far zoom 0.46, ~54 px at brawl zoom 0.56 and ~90 px at a tight 1v1 shot (1080p).

| Edge | Max decoration overhang beyond the body ball | px on a 712-wide idle | world px | Precedent |
|---|---|---|---|---|
| **Top** | target ≤ **0.35 D**, hard cap **0.50 D** | ≤ 165, cap 235 | ≤ 34, cap 48 | VEX horns 0.52 D, ZIGGY 0.46 D, BILLY ~0.2 D, POGO 0.07 D |
| **Front** (right, past the belly) | ≤ **0.08 D** | ≤ 38 | ≤ 8 | the six: 29-38 px |
| **Back** (left) | **0**: nothing further left than the jetpack nozzles (IMP's tail stays inside the jetpack's x-range) | 0 | 0 | the jetpack is the canvas's left edge on all six |
| **Bottom** | nothing below the feet line, except GRIT's beard ≤ **0.10 D** below/forward of the ball outline (and never past the front cap) | ≤ 47 | ≤ 10 | BILLY's goatee sits inside |

Planned use of the envelope:
- **MOPE:** hair cap ≤ 0.20 D above the ball, horns ≤ 0.30 D. The fringe drapes over the face *inside* the outline.
- **IMP:** horns 0.25-0.30 D. The tail tip stays at or below the horn line, inside the jetpack's x-range.
- **GRIT:** horns curve back ≤ 0.30 D. Beard per the table.
- **CHIVO:** the mask is on the surface (0 overhang). Horn nubs ≤ 0.15 D.

Further intake rules (measured by the operator at intake; the same body-hue-bbox method as 241c):
1. **Width ratio:** body diameter / idle width = **0.66 ± 0.015**. Out of range = re-roll (do not pad the width to fake it).
2. **Body centre:** the ball centre must land at **(0.57 ± 0.03) W, (0.51 ± 0.03) H**. When top decoration pushes the centre low
   (y > 0.54 H), pad transparent rows at the BOTTOM of the canvas until it is 0.51 H. `art.py check` will then flag "untrimmed
   margins". That is expected, as with `fx/ghost_puff.png`. Measured side note for 241c: ZIGGY and VEX sit 0.17 D / 0.22 D
   lower than POGO and BUTCH by this method. The new four should not copy that. Verify the six in a render before touching them.
3. **Colour first:** the identity colour must cover ≥ **50 %** of the silhouette right of the jetpack (same measure: hue ±35 deg
   of the body hue, s > 0.3, v > 0.35). The six measure 53-70 % (BUTCH 53 is the floor). Ink + bone together ≤ 45 %.
4. **Body midtone:** the median body pixel must be within **ΔE2000 ≤ 10** of the identity hex. On the six, ZIGGY's sprite drifted
   13.6 (it renders lime) and VEX's 15.3 (it renders magenta, which is why VEX was dropped from Sports in WK-27). The new four
   must not repeat that.
5. **Squash / charge:** the body diameter ÷ canvas width ratio must be within ±3 % of the **template goat's** same pose (the
   template is named in §0). The charge's flame trail should be about the same length as the template's (a longer trail shrinks
   the body mid-super).
6. **Portrait** (lobby §7):
   - ~1000 × 950-980, aspect w/h 1.00-1.08, trimmed to ≤ 2 px.
   - At equal canvas height the body ball is within **±5 % of BUTCH's** (`portrait_butch.png`).
   - Eye line at 33-40 % from the top; face inside the central 70 % of the width.
   - Horns may run to the canvas edge, or be cropped by it, rather than shrink the body.
   - The face must read at **76 × 64 px**.

---

## 4. Exceptions to the art bible hard rules (explicit, per DECISIONS)

Everything in `character_art_bible.md` §0 still applies: keep the blob, the big eyes, the stubby limbs, the metallic-orange
jetpack with 2 nozzles, the chocolate outline, the plastic shine, colour as the primary in-motion read, and nothing that breaks
the ball silhouette. Three carve-outs, no more:

- **E1 — INK joins BONE as a neutral accessory colour** (MOPE's hair, GRIT's beard, IMP's horns and tail, CHIVO's mask trims,
  brows, eyeliner).
  - **Why:** the owner asked for bold. Bold at 45 px means a value contrast, not more detail. Ink is achromatic, so it never
    competes with the player colour (the reason the bone rule exists). It also adds a light/dark channel that survives
    colourblind and greyscale views.
  - **Limits:** ink never pure black, always with a gloss highlight, ink + bone ≤ 45 % of the silhouette (§3 rule 3).
- **E2 — IMP's horns are ink, not bone.**
  - **Why:** every goat in this game has horns, so bone devil horns read as "another goat". Black horns plus a black spade tail
    are the devil read in one glance, and they separate IMP from VEX's bone spirals.
  - **Limits:** ink only (never red), same chocolate outline and gloss, ≤ 0.30 D tall. The other three keep bone horns.
- **E3 — hair, beards and masks are allowed decoration types** (the old rules only covered horns).
  - **Limits:** they live inside the §3 envelope and follow the same neutral-colour rule.

Not an exception: the six are not redrawn, and no accessory is ever tinted to the body colour.

---

## 5. Identity colours: the 10-colour set

### 5.1 The set

| # | Goat | Hex | L* | HSV hue | Nearest goat (ΔE2000) | Damage flush ΔE Lv1 / Lv2 peak | Sports |
|---|---|---|---|---|---|---|---|
| 1 | POGO | `#FF5FA8` | 64 | 333 | VEX 25.0 | 9.7 / 20.2 | RED |
| 2 | BUTCH | `#4AA8FF` | 67 | 209 | VEX 29.9 | 24.6 / 47.3 | BLUE |
| 3 | ZIGGY | `#54C94A` | 72 | 115 | CHIVO 24.6 | 20.8 / 61.7 | BLUE |
| 4 | PUFF | `#FFC93F` | 84 | 43 | BILLY 27.7 | 20.5 / 38.2 | — |
| 5 | VEX | `#A15FFF` | 55 | 265 | POGO 25.0 | 14.6 / 30.1 | — |
| 6 | BILLY | `#FF7A2D` | 66 | 22 | PUFF 27.7 | 8.8 / 16.0 | RED |
| 7 | **MOPE** | `#2D12B2` | 24 | 250 | VEX 27.1 / IMP 27.1 | 13.4 / 33.0 | — (never: 83 deg to POGO) |
| 8 | **IMP** | `#8E1450` | 31 | 330 | MOPE 27.1 | 11.0 / 21.0 | RED (later) |
| 9 | **GRIT** | `#1F7A5A` | 46 | 159 | ZIGGY 28.8 | 23.7 / 54.4 | BLUE-eligible |
| 10 | **CHIVO** | `#2BD9CA` | 79 | 175 | ZIGGY 24.6 | 19.1 / 60.1 | BLUE (later) |

Any two of the ten can meet in a 4-goat brawl, so every pair is checked. **Full ΔE2000 matrix (normal vision):**

```
        POGO BUTCH ZIGGY  PUFF   VEX BILLY  MOPE   IMP  GRIT CHIVO
POGO      --  46.8  83.5  58.6  25.0  36.3  44.9  31.9  70.4  64.2
BUTCH   46.8    --  56.7  55.4  29.9  50.6  47.9  56.5  41.8  31.7
ZIGGY   83.5  56.7    --  33.8  60.1  58.9  76.0  86.3  28.8  24.6
PUFF    58.6  55.4  33.8    --  71.0  27.7  88.5  70.3  46.9  41.2
VEX     25.0  29.9  60.1  71.0    --  51.1  27.1  32.8  45.8  47.9
BILLY   36.3  50.6  58.9  27.7  51.1    --  64.6  47.8  54.9  55.8
MOPE    44.9  47.9  76.0  88.5  27.1  64.6    --  27.1  48.1  69.2
IMP     31.9  56.5  86.3  70.3  32.8  47.8  27.1    --  63.8  77.3
GRIT    70.4  41.8  28.8  46.9  45.8  54.9  48.1  63.8    --  30.0
CHIVO   64.2  31.7  24.6  41.2  47.9  55.8  69.2  77.3  30.0    --
```

- **Tightest pair overall:** POGO-VEX 25.0 (shipped). **Tightest pair with a new goat:** ZIGGY-CHIVO 24.6. All 45 pairs are
  ≥ 24 (the lobby §7 gate).
- **Against the ZIGGY and VEX sprites as they actually render** (lime `#A7EB2A`, magenta `#F468F7`): every new goat is ≥ 24.9
  (CHIVO vs the BUTCH sprite `#3CC0FF`).

Method: sRGB → CIELAB (D65) → CIEDE2000. Colourblind simulation: Machado 2009, severity 1.0, applied in linear RGB (the same
matrices as the ghost brief's R3).

### 5.2 Reserved colours avoided (ΔE2000 from each new colour)

| Reserved colour | Where | MOPE | IMP | GRIT | CHIVO | Gate |
|---|---|---|---|---|---|---|
| cream `#FFF7EB` | UI panels and chips | 73.9 | 61.8 | 46.0 | 29.0 | ≥ 22 |
| chocolate `#3B241B` | outline, locked tokens | 35.9 | 24.6 | 41.3 | 71.1 | ≥ 22 |
| deny / DISCONNECTED red `#FF4B3A` | lobby | 53.2 | 34.7 | 62.2 | 65.6 | ≥ 20 |
| damage crimson `#E32020` | `Tuning.dmg_tint` | 48.2 | 28.1 | 61.8 | 69.1 | ≥ 20 |
| Sports RED `#FF4B6A` / BLUE `#3FA9FF` | teams | 47.2 / 48.6 | 29.2 / 57.7 | 66.9 / 41.6 | 70.5 / 31.2 | ≥ 20 |
| bubblegum mat `#FF4FA3` | tier | 42.8 | 29.3 | 71.6 | 64.9 | ≥ 15 |
| spring safety orange `#FF6A2A` | tier | 60.8 | 43.6 | 57.1 | 59.0 | ≥ 15 |
| trampoline blue `#2F6BD8` | tier | 24.4 | 37.0 | 40.5 | 45.2 | ≥ 15 |
| fuel / UI gold `#FFCC38` | fuel arc, winner | 89.9 | 71.7 | 47.0 | 41.1 | ≥ 15 |
| bumper grey `#98A1AF` | the ONLY grey toy | 43.6 | 44.2 | 31.6 | 26.2 | ≥ 15 |
| unknown-skin off-white `#F0F0F0` | fallback | 69.3 | 59.1 | 44.4 | 26.6 | ≥ 15 |
| Unlimited Boost cyan `#73EBFF` | powerup flame / ring | 67.2 | 78.1 | 39.3 | **14.1** | ≥ 15 |

**One soft miss:** CHIVO vs the Unlimited Boost cyan is 14.1. I accept it because that cyan lives on the flame and the fuel ring,
never on a body, and CHIVO is greener (HSV 175 vs 189). It is gated in render (§9 C5): CHIVO with Unlimited Boost must still
read as "powered up".

Rejected on the way, with numbers:
- **Brick `#B22430`** (the UX example devil): the damage flush is only 4.3 / 8.3, and it's 11.7 from the damage crimson.
- **Olive `#8C7A1C`** (the UX example rugged): BILLY-olive is 8.6 under protanopia. That puts the two bearded goats in the same
  colour for protanopes, the worst possible pair to collide.
- **Lime** (11 to ZIGGY), **mint/teal-mid** (5-7 to POGO under deuteranopia), **caramel** (13 to BILLY), **charcoal** (chocolate,
  bumper) and **pure red** (damage, deny, Sports RED).

### 5.3 Colourblind check (deuteranopia / protanopia)

| Vision | Weakest pairs that include a new goat | Weakest pairs in the shipped six (for scale) |
|---|---|---|
| Deuteranopia | **IMP-GRIT 8.9**, **POGO-CHIVO 10.1**; every other new pair ≥ 20.4 | ZIGGY-BILLY 5.0, BUTCH-VEX 8.9, PUFF-BILLY 11.0 |
| Protanopia | MOPE-IMP 16.1, BILLY-GRIT 19.5; every other new pair ≥ 24 | ZIGGY-PUFF 5.3, ZIGGY-BILLY 12.7, BUTCH-VEX 13.3 |

- No new pair is worse than the six's own worst pairs, and 10 vivid colours cannot all separate by hue for dichromats.
- So the two flagged pairs are carried by the **pattern channel**, and §9 tests that in a render:
  - **IMP vs GRIT:** black prongs up top and a white grin, vs a big dark beard at the bottom. They also differ in lightness
    (L* 31 vs 46).
  - **POGO vs CHIVO:** a plain pink face with tiny nubs, vs a white mask band with black eye-wings.
  - **MOPE vs IMP:** a rounded drooping cap, vs upward spikes. Their hues are 27 apart in normal vision.
- Names and P# tags remain the backstop, as for the six. There is no goat colourblind mode (inventory §4). That gap belongs to
  241g and is not solved here.

### 5.4 Backdrop contrast (body hex vs the measured mean of each backdrop band, ΔE2000)

| | day sky | day low | dusk top | dusk mid | night top | night mid | night stadium | foundry | sunset |
|---|---|---|---|---|---|---|---|---|---|
| worst of the six | BUTCH 8.9 | BUTCH 24.8 | VEX 35.4 | BILLY 23.7 | VEX 36.6 | VEX 27.9 | POGO 44.3 | BILLY 45.8 | BILLY 14.4 |
| MOPE | 56.8 | 65.1 | 19.4 | 43.6 | 16.1 | **13.4** | 27.1 | 40.7 | 51.5 |
| IMP | 68.3 | 71.7 | 24.2 | 25.7 | 28.3 | 28.4 | 19.3 | 27.6 | 35.0 |
| GRIT | 40.4 | 34.2 | 38.9 | 41.8 | 43.2 | 40.0 | 31.3 | 38.9 | 48.6 |
| CHIVO | 25.0 | **9.7** | 67.9 | 53.5 | 71.4 | 60.0 | 65.3 | 68.8 | 51.6 |

- Every goat has a weak backdrop. BUTCH on the day sky (8.9) is the shipped floor.
- **The deep goats are the night risk:** MOPE on the nebula mid band is 13.4, about as weak as BILLY on the sunset.
- **The mitigation is in the art, not the colour:**
  - MOPE: bone horns, one big white eye, a lavender gloss streak on the hair.
  - IMP: white teeth and gloss lines on the horns.
  - These must survive at play zoom. That is gate §9 C2.
- The deep goats are also the best goats on the bright day sky (56.8 / 68.3), where four of the six are weakest.

### 5.5 Sports
**Default: Brawl/Trials only for now** (lobby spec §9 Q1). Recommendation for when Sports opens up:
- **IMP joins RED and CHIVO joins BLUE.** That gives 3 v 3 and a symmetric ribbon.
- The cross-team ≥ 90 deg HSV hue rule (DECISIONS 2026-11-14) holds:
  - IMP 330 vs BUTCH 209 / ZIGGY 115 / CHIVO 175: 121 / 145 / 155.
  - CHIVO vs POGO 333 / BILLY 22 / IMP 330: 158 / 153 / 155.
- **GRIT** is BLUE-eligible (159: 174 / 137 / 171). Add him only if a 4th warm goat arrives, to keep the teams symmetric.
- **MOPE never** joins (83 deg to POGO, 80 to IMP; the VEX precedent).
- No extra art: like the four sports goats, a goat's own colour IS its team colourway.

---

## 6. Asset list (per goat) and production order

| # | File | Size / framing | Template to attach | Consumed by |
|---|---|---|---|---|
| 1 | `assets/characters/bouncer_<key>_idle.png` | ~665-780 × 570-702 (the six), framed per §3 | `style_north_star.png` + template goat's `_idle` | Player, HUD card, kill chip, score, victory/podium heads, CPU tray 64 × 60, EMPTY-panel flat-tint silhouette, ghost (shader), title backdrop if re-laid out |
| 2 | `assets/characters/bouncer_<key>_squash.png` | ~813-1111 × 250-546, ratio per §3 rule 5 | new `_idle` + template's `_squash` | Player bounce window |
| 3 | `assets/characters/bouncer_<key>_charge.png` | ~1104-1254 × 357-533, ratio per §3 rule 5 | new `_idle` + template's `_charge` | super-aim + launch, Victory hero pose |
| 4 | `assets/ui/portraits/portrait_<name>.png` | ~1000 × 950-980, per §3 rule 6 | `style_north_star.png` + new `_idle` + `portrait_butch.png` (framing/size ref) | lobby bust 242 × 230, select-bar medallion 114 × 96 / 76 × 64, PauseMenu, DisconnectOverlay |
| (5) | `assets/sfx/bleat_<name>.ogg`, `bleat_ghost_<name>.ogg` | audio, 241f | — | READY stamp, super, ghost |

- **Art per goat:** 4 PNGs + 4 `.import`. **Runtime per goat:** 6 files (+ imports). **Set:** 16 generations. Budget ~8 re-rolls,
  since 2 re-rolls per 6 heroes is the norm for art pass #2.
- **Not needed** (inventory §2): a super-aim pose (the charge covers it), a ghost sprite (Phase B ghosts don't exist for the six
  either; if Phase B ever runs, add `bouncer_<key>_ghost.png` ×4 with the ghost brief's A5 prompt), end-card or kill heads (they
  use the idle), Trials crests (per circuit).
- **Order:**
  1. The 4 idles, then **grade gate 1** (§9 A-D on idles).
  2. The 4 charges (the highest-value pose: the kill move).
  3. The 4 squashes.
  4. The 4 portraits, generated as one set against `portrait_butch` for uniform framing.
- Process the goats one at a time and add the NOT-colour exclusions. Style bleed between consecutive heroes is a known failure:
  VEX once came out PUFF-coloured.

Intake (unchanged pipeline):
- Raw → `tools/out/wk241/<name>_<pose>_raw.png`.
- `python tools/art.py trim` (or `keyout --tol 45` for baked checkerboards), then `check`, `info`.
- Portraits get the defringe pass (CATALOG portrait gotcha: dark RGB junk in transparent px bleeds halos).
- Then run the §3 measurements, pad rows if needed, and add a CATALOG row with the prompt.

---

## 7. Family-friendly and originality rules

**Ratings-safe (all four):**
- No gore, blood, scars or wounds; a cartoon plaster is fine.
- No occult or religious symbols: pentagram, inverted cross, cross, ankh, "666", sigils, runes.
- No skulls: they collide with the DEAD icon, and they push the rating.
- No weapons held: no pitchfork, trident, axe or knife (GRIT is a mountain man, not a lumberjack with an axe).
- No smoking, no alcohol, no rude gestures.
- No words "hell", "Satan" or "Lucifer" in any name, blurb or taunt.
- Everyone stays round, big-eyed and soft: the theme bible's "adorable idiots with rockets". If a stranger would call one of them
  scary, it's a Fix.

**Originality (the AD side-by-side check at grading; none may read as a recreation):**
- **MOPE:** not Wednesday Addams, Raven (Teen Titans), Marceline (Adventure Time), Gloomy Bear, Lenore, Emily the Strange.
- **IMP:** not Cuphead's Devil, Luci (Disenchantment), the Underwood Deviled Ham logo (a red devil with a pitchfork: a trademark),
  Hazbin Hotel characters, any Pokémon (Impidimp line).
- **GRIT:** not the Brawny paper-towel man, Hagrid, Kratos, Ice Age's Buck, the Billy Goats Gruff troll, Kragg (Rivals of
  Aether).
- **CHIVO:** no real luchador's mask (El Santo silver, Blue Demon, Rey Mysterio, Mil Máscaras), not Juan (Guacamelee), El Fuerte
  (Street Fighter), King (Tekken), Nacho Libre. The mask is our own: bone base, ink lightning-wing eye surrounds, a forehead bolt,
  horn holes.

---

## 8. Generation prompts (ChatGPT via Chrome, art-pipeline skill §3-4)

Attach the images by clipboard paste (STA PowerShell SetImage + Ctrl+V, the proven technique), and zoom-verify that they attached.
**One chat per goat** (avoids style bleed between heroes). Append these two blocks verbatim to every sprite prompt:

**[NEUTRALS]** *"Accessories use ONLY two neutral colours: warm BONE (#F2E6D0) and soft INK black (#241C2E, never pure black)
with a cool lavender-grey gloss highlight on every ink shape. Never tint an accessory to the body colour and never use any other
accessory colour (no red, no gold, no purple, no pink). Everything has the same thick dark-chocolate outline and plastic-toy
shine as the jetpack."*

**[BASE]** (CATALOG base style suffix, verbatim) *"Style: high-quality glossy cartoon game art, thick clean dark-chocolate
outlines, vibrant saturated colors, soft plastic-toy shine highlights. IMPORTANT: fully transparent background (alpha PNG) - no
sky, no ground, no shadow, just the single subject centered with empty space around it. Square image."*

**[TEMPLATE]** (opening sentence for every idle): *"Image 1 is the style bible. Image 2 is a TEMPLATE goat from our game: copy its
body shape, body size, framing, eye style, rosy cheeks, tiny stubby arms and feet, outline weight, plastic shine and the chunky
metallic-orange toy JETPACK with two rocket nozzles EXACTLY, side view facing right. But this is a NEW, DIFFERENT character, NOT
the template: different colour, different horns, different face. Keep the same overall size and round ball silhouette; nothing
may stick out further left than the jetpack or further right than the belly."*

### 8.1 Idles

**MOPE idle** (attach `style_north_star.png`, `bouncer_blue_idle.png`)
> [TEMPLATE] The new character is MOPE, a cute round glossy DEEP ULTRAMARINE blob goat (#2D12B2, a deep royal blue-violet;
> NOT sky blue, NOT light blue, NOT purple-pink, NOT Butch's blue), deadpan idle standing pose. Bold GOTH look: a big glossy
> INK-BLACK side-swept emo fringe on top of the head, a smooth rounded cap of hair that droops down over the far (front) eye; it
> hugs the head (not spiky, not taller than a fifth of the body). Two small BONE horns curve gently backward, poking up through
> the hair at the back. The one visible eye is big and white, half-lidded and bored, with a black winged-eyeliner flick and three
> bold lashes. Small flat unimpressed mouth with black lipstick. A black choker with a tiny bone-white cute bat charm. Two bold
> ink-and-bone stripes on each tiny arm (arm warmers). A sulky cute teen, never scary, never sad. NO skulls, NO crosses, NO
> pentagrams, NO fangs, NO blood, NO spider webs, NO big ram curls. [NEUTRALS] [BASE]

**IMP idle** (attach `style_north_star.png`, `bouncer_green_idle.png`)
> [TEMPLATE] The new character is IMP, a cute round glossy DEEP BLACK-CHERRY WINE blob goat (#8E1450, a dark raspberry-wine;
> NOT bright red, NOT orange, NOT pink, NOT green), mischievous idle pose leaning in, tiny hands rubbing together. Bold
> LITTLE-DEVIL look: two short, thick, sharply pointed DEVIL HORNS in glossy INK-BLACK (#241C2E with a white gloss line) rising
> from the top of the head, curving slightly outward then up (short, not long swept horns). A thin ink-black devil TAIL with a
> spade (arrowhead) tip comes from behind the bottom of the body and curls UP behind the jetpack, the spade tip just above the
> jetpack; the tail stays inside the jetpack's width and never sticks out to the left. Arched black V-shaped eyebrows, narrowed
> sly scheming eyes, the widest cheek-to-cheek toothy grin with two tiny white fangs at the corners. A cheeky cartoon prankster,
> never scary. NO beard, NO pitchfork, NO trident, NO wings, NO fire on the body, NO symbols or text. [NEUTRALS] [BASE]

**GRIT idle** (attach `style_north_star.png`, `bouncer_orange_idle.png`)
> [TEMPLATE] The new character is GRIT, a cute round glossy DEEP PINE-GREEN blob mountain goat (#1F7A5A, a dark forest-spruce
> green; NOT lime, NOT bright green, NOT teal-blue, NOT orange), sturdy planted idle pose with chest out. Bold RUGGED look: a HUGE
> bushy full BEARD in soft INK-charcoal with two or three bone-grey streaks, covering the lower front of the face and the upper
> chest like a bib, chunky clumped shapes (not thin hairs), hanging only a little below the chin and not sticking out past the
> belly. NOT a small tidy goatee (that is a different character). Very bushy ink eyebrows, one eye squinting, a confident
> gritted half-grin peeking out of the beard. Thick heavy ridged BONE horns curving back over the head, the front horn tip
> chipped (battle-worn). A small cream sticking-plaster cross on the forehead. Tough and outdoorsy but warm and cute. NO scars,
> NO blood, NO axe, NO hat. [NEUTRALS] [BASE]

**CHIVO idle** (attach `style_north_star.png`, `bouncer_pink_idle.png`)
> [TEMPLATE] The new character is CHIVO, a cute round glossy bright AQUA blob goat (#2BD9CA, turquoise-aqua; NOT sky blue, NOT
> mint, NOT pink), hyped showman idle pose with one tiny arm punched straight up, finger pointing to the sky. Bold MASKED
> LUCHADOR look: a glossy BONE-WHITE wrestling mask covering the top and face of the head down to just above the mouth, with bold
> INK-BLACK lightning-bolt shaped eye surrounds flaring back from each eye hole like wings, one small ink lightning bolt on the
> forehead, and ink criss-cross laces at the back of the head. Two short BONE horns poke out through holes in the top of the
> mask. Big bright eyes inside the eye holes, a huge open-mouth hype yell below the mask, bone wristbands on the tiny arms. The
> aqua body stays the dominant colour: the mask is only the face. Original mask design, not any real wrestler's mask. NO cape,
> NO belt, NO other mask colours. [NEUTRALS] [BASE]

### 8.2 Squash and charge (after the idle ships)

Attach the goat's **shipped idle** and the **template goat's same pose** (`bouncer_<template>_squash.png` /
`_charge.png`). Use the art bible §3 wording plus the per-goat line from §2.

> "Image 1 is [NAME], our character: keep [NAME] EXACTLY (same [COLOUR] body, same [hair/horns/tail/beard/mask], same jetpack,
> same face style). Image 2 is ONLY a composition reference for the pose and framing: copy its body-to-canvas size and
> [flame-trail length / squash flatness], NOT its colour, horns or face. Now draw [NAME] in a [SQUASH landing / CHARGING
> super-boost] pose: [per-goat line from §2: Charge / Squash]. [NEUTRALS] [BASE]"

Per-goat exclusions to add:

| Goat | Add to every pose |
|---|---|
| MOPE | "NOT light blue, NOT Butch's curled horns" |
| IMP | "NOT green, NOT Ziggy's long swept horns, the horns stay INK-black" |
| GRIT | "NOT orange, NOT a goatee" |
| CHIVO | "NOT pink, mask stays bone-white" |

**Charge only:** "the flame trail is no longer than in Image 2; jetpack flames behind, horns are the leading tip of the
silhouette; no arms sticking out ahead".
**Squash only:** "no jetpack flame" (the art pass #2 lesson).

### 8.3 Portraits (as one set, after all four idles ship)

Attach `style_north_star.png`, the goat's shipped idle, and `assets/ui/portraits/portrait_butch.png`. Uses the
`character_select_busts.md` §4 skeleton:

> "Hero portrait of [NAME], the same exact character as the attached [COLOUR] goat sprite (Image 2): keep the glossy [COLOUR]
> jelly body, the [signature decoration], the eyes, the rosy cheeks, the tiny stubby arms and the chunky metallic-orange toy
> jetpack EXACTLY. Image 3 is a framing reference ONLY: match its crop line, eye height, head turn and body size, NOT its colour,
> horns or pose. Turn [NAME] to a three-quarter FRONT view facing the camera, jetpack on the viewer's left, cropped waist-up so
> the whole jelly ball fills the frame, head and horns top-centre, eyes about a third of the way down. Pose: [POSE]. Face: [FACE].
> Decoration: [ORNATE DECORATION]. Big personality, glossy toy-figure hero-select portrait. [NEUTRALS] [BASE]"

| Goat | POSE | FACE | ORNATE DECORATION (portrait may go fuller than in-game) |
|---|---|---|---|
| MOPE | arms crossed, head tilted, slouched | deadpan side-eye from under the fringe, eyeliner, black lipstick, a tiny reluctant smile at one corner | full glossy fringe with a lavender shine streak, bone horns through the hair, choker with the bat charm, striped arm warmers |
| IMP | leaning toward camera rubbing his tiny hands together, tail curling into the frame beside him | cheek-to-cheek fanged grin, one V-brow up, sly squint | glossy ink devil horns with white gloss lines, the spade-tipped tail |
| GRIT | one tiny fist on his chest, planted, beard ruffled by mountain wind | squinting into the distance, bushy brows, gritted half-grin in the beard | full wild ink beard with bone-grey streaks, heavy ridged bone horns (chipped tip), forehead plaster |
| CHIVO | "number one" finger to the sky, other fist on hip, chest out | huge open-mouth yell, intense eyes inside the mask | full mask: bone base, ink lightning-wing eye surrounds, forehead bolt, laces, horns through the holes, bone wristbands |

Grade all four portraits side by side with the six at 114 × 96 and 76 × 64 before intake. A ragged lineup = Fix the outlier
(re-roll against an accepted portrait as an extra reference).

---

## 9. Acceptance checklist (I grade from in-game screenshots; the numbers are intake gates)

**A. Intake numbers (per sprite, operator, before anything is wired)**
- [ ] A1 `art.py check` OK (real alpha, no checkerboard, no halo). The "untrimmed margins" flag is allowed only from the §3
      bottom padding.
- [ ] A2 Idle body width / canvas width = 0.66 ± 0.015. Body centre within (0.57, 0.51) ± 0.03 after padding.
- [ ] A3 Overhang within §3 (top ≤ 0.50 D hard cap, front ≤ 0.08 D, nothing left of the jetpack, bottom only GRIT's beard
      ≤ 0.10 D).
- [ ] A4 Identity-colour coverage ≥ 50 %. Body midtone within ΔE ≤ 10 of the hex. No chromatic accessory > 2 %.
- [ ] A5 Squash/charge body:canvas ratio within ±3 % of the template goat's same pose. The portrait meets lobby §7 (size ±5 % of
      BUTCH, eye line 33-40 %, face in the central 70 %).

**B. Silhouette overlay vs an existing goat**
- [ ] B1 Scale the new idle and `bouncer_orange_idle.png` (BILLY, the Standard baseline) both by the `Player.gd` formula,
      align the ball centres, overlay the outlines. Ball diameter within ±3 %.
- [ ] B2 Total silhouette area ≤ BILLY's + 25 %. Nothing reads as "bigger goat".
- [ ] B3 Repeat B1 on the charge and squash (no size pop on the idle → charge → squash swap).

**C. Rendered readability (gbplay screenshots, 1080p, brawl zoom ~0.56 and far zoom ~0.46)**
- [ ] C1 Day (`sky_grass_day` arena), dusk (`painting_dusk_gold`), night (`painting_space_nebula` + the night stadium court).
      Foursomes:
  - (a) MOPE + IMP + GRIT + VEX on night: the dark-goat worst case.
  - (b) CHIVO + BUTCH + ZIGGY + PUFF on day.
  - (c) IMP + POGO + BILLY + CHIVO on dusk.
  - (d) all four new on each backdrop.

  Pass: I find all 4 in < 1 s and name each by colour. No hair, beard, mask or tail turns to noise or reads as a second blob.
- [ ] C2 Night: MOPE's bone horns, eye and hair gloss, and IMP's grin and horn gloss stay visible at far zoom.
- [ ] C3 Colourblind: Machado deutan / protan / tritan + greyscale on the C1 stills. IMP vs GRIT and POGO vs CHIVO stay
      separable by pattern, MOPE vs IMP by shape.
- [ ] C4 Damage: Lv1 and Lv2 flush on each new goat, day and night, side by side with BILLY (the floor). Visibly hurt at a
      glance.
- [ ] C5 CHIVO with Unlimited Boost: the cyan flame still reads as the powerup, not as his body.
- [ ] C6 Charge at play zoom reads "charging horns-first at you", not "a ball moving right" (art bible §3 bar).
- [ ] C7 Ghost (shader on the idle): reads as the same goat. MOPE's hair and GRIT's beard do not turn the ghost into a dark blob.

**D. Small-size UI reads**
- [ ] D1 Select-bar medallion at 76 × 64 (720p) and 114 × 96 (1080p): face readable, lineup of 10 uniform.
- [ ] D2 HUD card head, CPU tray head 64 × 60, kill-list chip, EMPTY-panel flat-tint silhouette: each new goat nameable by
      shape.

**E. Blind read of personality**
- [ ] E1 Give a no-context agent (the CD8-03 pattern) the 4 idles at 64 px tall, and separately the 4 portraits at 250 px, with
      no names. Ask for each character's personality or archetype in 3 words.
- [ ] E2 Pass if each lands on its archetype:
  - MOPE: goth / emo / gloomy / bored.
  - IMP: devil / imp / prankster / mischievous.
  - GRIT: rugged / mountain man / lumberjack / tough.
  - CHIVO: wrestler / luchador / masked.

  One miss = Fix that goat's decoration (bolder, not more detailed).
- [ ] E3 Ask "does any of these look scary or like an existing character?" Any yes = Fix.

**F. Style and rules**
- [ ] F1 Same blob, jetpack, outline weight and shine as the six. Body redrawn, a different render style, or a mangled jetpack =
      Reject.
- [ ] F2 Accessories bone/ink only. IMP's horns ink, all other horns bone. Any horn tinted to the body = Reject.
- [ ] F3 §7 ratings and originality list clear.

Verdicts per goat: **Ship** (all pass) / **Fix** (numbered, specific) / **Reject** (body redrawn, wrong style, chromatic
accessories, scary, or a recreation; restate §2 + §4).

---

## 10. Handoffs (not art, flagged)
- **241c/241e (gameplay-programmer):**
  - Add `indigo` / `wine` / `pine` / `aqua` to `PlayerIdentity.SKIN_COLORS` + `SKIN_NAMES` (MOPE / IMP / GRIT / CHIVO), and
    append to `HerdLobby.HEROES` at 7-10 with the blurbs above.
  - CPU order in `BrawlMode.SKIN_ROSTER` is a producer call.
  - `Backdrop.gd` BOBBERS is 6 fixed: optional re-layout.
  - Sports stays as is (§5.5).
- **241f (sound):**
  - MOPE: a bored monotone "baa." that cracks into a giggle.
  - IMP: a cackle-bleat.
  - GRIT: a low gravel "BAH".
  - CHIVO: a shouted hype "BAAAA!".
- **Docs to update when the goats land:** CATALOG rows; `character_theme_bible.md` §2 (superseded); `character_art_bible.md` §0
  (link §4 of this brief as the exceptions); the art-pipeline skill §6/§9 (no super-aim pose, ink neutral).
