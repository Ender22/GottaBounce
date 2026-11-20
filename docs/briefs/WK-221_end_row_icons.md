# WK-221 — End-row button icons (art brief)

**Owner:** art-director · **Item:** BACKLOG WK-221 (P3, S) · **Source:** `docs/audit/2026-11-20_wk203_ux.md`
("Optional end-row polish": the two CHANGE buttons differ only by their second word) · **Screens:** Brawl
`VictoryScreen`, `SportsVictory` end row REMATCH · CHANGE ARENA/COURT · CHANGE SETUP · QUIT TO MENU (WK-203).

## 0. The one-sentence read
From the sofa, before reading a word, the four end buttons read as **↻ again · 📍 somewhere else · 🎚 tweak the herd ·
🚪 leave**: four different silhouettes, each a tiny glossy toy sticker from the same family as `ui/skull.png` and
`ui/ghost.png`.

## 1. Subjects (one icon each, silhouette first)
| Id | Button | Subject | Why this shape |
|---|---|---|---|
| I1 | REMATCH | chunky circular "again" arrow: a fat ~300° ring with one big rounded arrowhead, clockwise | universal replay mark; round silhouette, unlike the other three |
| I2 | CHANGE ARENA / CHANGE COURT | classic map pin (teardrop, point down) with a round cream hole | universal "a place"; one icon for both modes keeps the row identical across Brawl and sports |
| I3 | CHANGE SETUP | three vertical slider tracks with chunky round knobs at three different heights (a toy mixing desk) | "adjust the settings"; deliberately NOT a goat head: a cream horned head is too close to the dead-player ghost (`ui/ghost.png`), and goat heads already mean "a player" in every standings row |
| I4 | QUIT TO MENU | small arched toy door, slightly ajar, round gold knob | "leave the room"; tall rectangle silhouette |

Rejected: goat-swap arrows (two subjects + arrows = mush at 36 px), net/goal for COURT (would make the sports row
differ from Brawl; can be a later variant if ui-ux wants it).

## 2. Palette (hex)
- Outline: dark chocolate `#3B241B`, THICK (about 7 % of the icon width) — the same weight as the skull.
- Cream body / highlights: `#FFF6EC`; gloss: white top-left highlight only.
- I1 arrow: gold `#FFD23F`, shade `#E8A817`.
- I2 pin: tomato red `#E8483B`, shade `#B82E25`; hole cream.
- I3 sliders: cream tracks with chocolate slots; knobs pink `#FF6FAE`, blue `#3E8BF0`, green `#5BC94A` (the
  P1/P2/P3 identity colours: "the herd's setup").
- I4 door: warm toy wood `#D98A3F`, plank lines `#A85A28`, knob gold `#FFD23F`, a dark gap `#3B241B` where it is ajar.

## 3. Readability requirements (pass / fail)
1. **Legible in BOTH button states:** cream ShellBtn fill (`#FFFFFF` at 94 %) AND the focused green ShellBtnPrimary
   fill (`#54C94A`). Icons are full-colour stickers that do NOT recolour with focus; the thick chocolate outline
   carries them on both fills. Therefore: **no green on any icon** except a knob that sits inside a cream track
   (I3), and no white-on-white parts that need the background to read.
2. **Silhouette test at 36 px:** threshold the four icons to black — all four must be nameable from the shape alone.
3. **Same family:** beside `ui/skull.png` at 48 px they look like one sticker set (outline weight, gloss, flatness).
4. No text, no numbers, no drop shadows, no glow, no background plate.

## 4. Size + intake
- Generate square, subject centred, ~1024 px. Intake: outline-aware magenta key (NOT `art.py keyout-color`, which
  turns saturated red/orange half-transparent; see CATALOG prompt notes) → premultiplied Lanczos to **76 px** on the
  long side, centred on an **80x80** canvas (2x the 40 px display box at 1080p, so bilinear sampling stays clean
  without mipmaps, and `icon_max_width` gives every icon the same box) →
  `assets/ui/icons/end_{rematch,arena,setup,quit}.png` + one CATALOG row + prompts in "Prompt patterns".
- Display: `Button.icon`, `icon_max_width` 40 px at 1080p, 10 px icon-to-text gap, icon leading the text.

## 5. Layout contract (ui-ux)
- Button size stays **360 x 90**, row gap stays **28 px**, row x 198-1722 at 1080p (WK-203). Nothing moves.
- To fit icon + text in 360 px, the end-row buttons get their own theme pair **EndRowBtn / EndRowBtnPrimary**
  (inherit ShellBtn / ShellBtnPrimary): side content margins 28 → 16, and the label stays **40 px in both states**
  (ShellBtnPrimary's 46 px focus size + an icon cannot fit 360 px). Focus still reads by the full style swap (green
  fill, white type, 10 px outline), the 1.12 spring and the breath (CC-5.1).
- REMATCH's label is short (173 px vs 261-274 px), and Godot pins a LEFT icon to the content edge and centres the text
  in what is left, so with 16 px margins its arrow floated ~90 px from the word. It uses **EndRowBtnShort /
  EndRowBtnShortPrimary** (68 px side margins) so arrow + word sit as one centred group like the other three.
- Measured at 1080p (Lilita One 40 px): CHANGE ARENA 274 px + 10 + 40 = 324 of the 328 px content box (4 px spare);
  CHANGE COURT 272; CHANGE SETUP / QUIT TO MENU 261; no button's minimum size exceeds 360 x 90.
- `FocusRow` swaps by suffix (`X` ↔ `XPrimary`), so every other ShellBtn user is unchanged.
- Safe area: the row already sits inside the 5 % menu band; icons are inside the buttons, so CC-8.6 is unchanged.

## 6. Prompts (ChatGPT, ONE chat, `ui/skull.png` flattened on white + upscaled to 512 attached as the family ref)
Shared suffix [ICON]: "Style: a tiny glossy toy UI sticker icon in exactly the same style as the attached skull icon:
THICK clean dark-chocolate (#3B241B) outline, flat glossy plastic colours with one soft white highlight top-left, very
simple chunky shapes that still read at 36 pixels, no text, no shadow, no glow, no background plate. IMPORTANT: the
background, and every hole or empty space inside the object, is ONE SOLID FLAT PURE MAGENTA colour #FF00FF. No magenta
or pink-magenta anywhere on the object itself. Square image, the single subject centred with empty space around it."

- I1: "Please generate an image. A chunky circular REPLAY arrow icon: one fat round ring going clockwise about 300
  degrees, ending in a big rounded arrowhead, glossy golden yellow (#FFD23F) with a darker gold shade (#E8A817)." + [ICON]
- I2: "Next image, same chat, same style. A classic MAP PIN icon: teardrop shape with the point facing down, glossy
  tomato red (#E8483B) with a darker red shade, a round cream (#FFF6EC) hole near the top." + [ICON]
- I3: "Next image, same chat, same style. A SETTINGS SLIDERS icon like a tiny toy mixing desk: three vertical cream
  (#FFF6EC) slider tracks side by side, each with a dark chocolate slot, and a chunky round glossy knob on each track
  at three different heights: left knob pink (#FF6FAE) high, middle knob blue (#3E8BF0) low, right knob green
  (#5BC94A) in the middle." + [ICON]
- I4: "Next image, same chat, same style. A small arched toy DOOR icon, slightly ajar (open a crack, a dark gap on
  one side), warm toy wood (#D98A3F) with two vertical plank lines (#A85A28), a round gold (#FFD23F) knob." + [ICON]

## 7. Grade (art-director, in game only)
1080p + 720p end-row stills of Brawl and sports, focus on every button (8 + 8). Ship when: all four nameable at
720p, both focus states legible, same family as the skull, row geometry unchanged (`safe_area_audit.py` clean).
