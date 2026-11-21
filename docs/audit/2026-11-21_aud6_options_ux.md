# AUD-6 UX verdict: Options after AUD-2 (MUSIC row) + AUD-3 (SOUNDS row), rows 80 -> 72 px, gap 12 -> 8

**Verdict: FIX.** The compaction holds up. Nine rows read cleanly from the sofa, every text size clears the floor, focus is
still obvious, and all text sits inside the 5 % band. Ship-quality layout. Four small items keep this from a Ship:
- the see-through plate (WK-242). I found its root cause in the theme.
- the two A/B rows use a different word from their volume rows ("SOUNDS" vs "SFX").
- the two A/B rows are ordered inconsistently against their volume rows.
- flipping SOUNDS makes no sound that proves the flip.

All four are string or number changes. None needs new art.

Graded from stills only (no run, no code edits): `tools/out/wk/AUD-3_opt_sounds_new_{pad,kb}_1080.png`,
`AUD-3_pause_options_envpinned_classic_kb.png`, `AUD-2_opt_{kb_focus,kb_focus_classic,pad_focus_new,safe5_guide}.png`,
`AUD-2_pause_options_{new,classic_kb}.png`. I checked sizes against `scenes/ui/Options.tscn`, `ToyChoice/ToySlider/ToyToggle.tscn`,
`assets/ui/theme.tres` and `src/ui/OptionsScreen.gd`. The pixel numbers are from the 1080p stills (the design canvas is 1920x1080, `canvas_items`).

## Checklist grade

| Check | Finding | Grade |
|---|---|---|
| Couch text floor (CC-8.1, 28 px) | Row labels 36, segment labels 32, slider values 36, CONTROLS sub 30, ribbon title 68, BACK chip 34. Version 22 is allowed for version text. Nothing a player must read is under 28. | Pass |
| Row density | Measured row pitch is 80 px (centres 241, 321 ... 881), down from 92. Segment pills (52 px), slider track (48) and knob (44) still sit inside a 72 px well with air around them. The 8 px gap is thin but the 7 % row-well tint still separates every row at a glance. No row reads as merged with its neighbour. | Pass |
| TV safe area (5 % = 96 px x / 54 px y at 1080p) | Plate 435..1485 x, 46.5..1033.5 y. Only the decorative plate border and shadow enter the band. All text sits between y ~100 (OPTIONS) and y ~1003 (footer / v0.1). Bobbers in the safe5 guide cross the band, but they are decoration. | Pass |
| Focus clarity | Gold ToyRowFocus well (6 px border, 30 % gold fill) plus the 1.02 breathe scale. The focused row grows ~10 px per side (455..1465 vs 475..1445) and stays 15 px inside the plate border. Vertical growth is 0.7 px, so it never touches the 8 px gap. From across a room you can see which row is focused instantly. Focus (gold) and selected value (green fill, white outlined text) are different colours, different luminance and different text treatment, so a selected segment is never mistaken for focus. Colour is not the only cue. | Pass |
| Input / glyphs | The pad still shows the B chip and a d-pad "Adjust" hint. Keyboard shows ESC and A/D. Pause-hosted Options shows "P Resume". The verbs follow the focused row. | Pass |
| States | Shell and pause hosts, both values of each A/B row, and the env-pinned (GB_SFX) pause still all render correctly. The env pin only applies at boot, so the row stays live, which is correct. | Pass |
| Row hierarchy / newcomer read | "MUSIC" sits next to "MUSIC VOLUME", and "SOUNDS" sits next to "SFX VOLUME", so one channel has two names. The MUSIC choice comes after its volume, but SOUNDS comes before its volume. The two CLASSIC/NEW rows form neither a pair nor a block. | **Fix 2, Fix 3** |
| Feedback | MUSIC proves itself: the track restarts in the new set. SOUNDS changes only the segment fill. UI sounds are not in batch 1, so the flip sounds exactly like any other menu move. On the one row whose job is listening, the player cannot hear what they just chose. RUMBLE ON already answers with a pulse, and SOUNDS should answer the same way. | **Fix 4** |
| Pause plate (WK-242) | A goat name tag ghosts through the focused MUSIC well (`AUD-2_pause_options_classic_kb.png`, x ~620-730, y ~505-530). The faint world also shows through the RUMBLE / SFX rows. Cause: the shared `toy_plate` StyleBoxFlat is `bg_color = Color(1, 0.968627, 0.921569, 0.97)`, so 3 % of the world comes through. The shell's flat backdrop hides it. A busy, bright match world does not. | **Fix 1** |

## Fix list

1. **WK-242: make the plate opaque.** In `assets/ui/theme.tres`, sub_resource `toy_plate`:
   `bg_color = Color(1, 0.968627, 0.921569, 0.97)` -> `bg_color = Color(1, 0.968627, 0.921569, 1)`.
   This plate is the ToyPanel for lobby, pause and Options, and nothing is meant to show through any of them. Re-shoot the
   pause > Options still on the same sky stage as `AUD-2_pause_options_classic_kb.png` with a CPU tag behind the panel. Acceptance: no name tag or
   platform edge visible inside the plate at 100 % zoom. Close WK-242 with this.

2. **One name per channel.** In `src/ui/OptionsScreen.gd`:
   - L71: `_add_choice("MUSIC", ...)` -> `_add_choice("MUSIC SET", ...)`
   - L75: `_add_choice("SOUNDS", ...)` -> `_add_choice("SFX SET", ...)`

   "MUSIC SET: CLASSIC / NEW" and "SFX SET: CLASSIC / NEW" name the same channel as the volume row next to them, and "SET"
   tells a newcomer this picks a collection, not a level. Width at 36 px is ~200 px for "MUSIC SET", well inside the
   ~355 px label column. Update the owner's listen list in the same commit
   (`docs/feedback/owner_questions_2026-11-20_listen.md`):
   - item 6 heading `Options > MUSIC` -> `Options > MUSIC SET`
   - item 6 body `has a **MUSIC** row under MUSIC VOLUME` -> `has a **MUSIC SET** row (below the three volume sliders)`
   - item 7 heading `Options > SOUNDS` -> `Options > SFX SET`
   - item 7 body `right under the MUSIC row there is now a **SOUNDS** row` -> `right under MUSIC SET there is an **SFX SET** row`
   - item 7 body `Same controls as MUSIC` -> `Same controls as MUSIC SET`

   Fix the L87 comment to match ("AUD-2 MUSIC SET, AUD-3 SFX SET").

3. **Group by kind: volumes together, A/B pair together.** The new row order, top to bottom:
   `CONTROLS, MASTER VOLUME, MUSIC VOLUME, SFX VOLUME, MUSIC SET, SFX SET, SCREEN SHAKE, RUMBLE, FULLSCREEN`.
   To do this, move the `sfx` slider (L77-78) up to directly after the `music` slider (L67-68). Focus order follows `_rows`
   append order, so `wire_col` needs no change. Why this order:
   - Three volume sliders in a row is the convention every player expects.
   - The two identical CLASSIC/NEW pills now sit next to each other and read as a pair. This is grouping by adjacency at
     zero vertical cost.
   - The widget rhythm becomes slider x3 / choice x3 / toggle x2.
   - When the A/B rows are retired, deleting them leaves exactly the pre-AUD order, with no hole.

   Any gbplay / QA script that addresses rows by index needs re-indexing. A script that addresses rows by label needs the
   new strings from Fix 2.

4. **Let SFX SET audition itself.** In the `sset.changed` handler, after `Settings.set_sfx_set(...)`, play
   `AudioManager.play_sfx("bounce")` 0.10 s later (a one-shot `get_tree().create_timer(0.10, true, false, true)`, which runs while
   paused). That way the UI move tick does not mask it, and the flip is heard in the set just chosen. This mirrors the RUMBLE ON
   pulse. "bounce" is the core verb and has 4 batch-1 alternates. The sound-designer may swap the key, but there must be one
   sample per flip. Do not add an audition to MUSIC SET: its live restart already proves the change.

## Ruling: "AUDIO PREVIEW" sub-header or sub-page?

**Neither, now.** A sub-header (28 px label + rule + 8 gap = ~42 px) would grow the plate from 987 to ~1029 px. That moves
the plate edge to ~25 px from the top and bottom of the screen (2.4 %) and pushes the footer hint onto the band line. To
keep the plate inside, the rows would have to drop to 64 px, which is below what this audit just accepted. Spending that
for two rows of scaffolding is not worth it. Fixes 2 and 3 give the same grouping for free.

These rows exist for the owner's listen check (listen list #6 and #7), not as a player feature. **Sunset rule:**
- When the owner rules on an A/B, delete that row and its losing asset set.
- When both rows are gone, restore the roomier pitch: `custom_minimum_size.y` 72 -> 80 in `ToyChoice/ToySlider/ToyToggle.tscn`
  (Options is their only user), and `Panel/VBox/Rows` `separation` 8 -> 12.

Only if the owner wants a **permanent** player-facing soundtrack or SFX pick should audio move to a sub-page. That would be
a CONTROLS-style link row: label `SOUND & MUSIC`, sub `VOLUMES, MUSIC SET`, chevron `>`. It opens a second plate with the
same row kit, B returns to Options with focus on that row (CC-5.6), and the main page goes back to 80 px rows. If that
happens, write the spec as a new item. Do not build it speculatively.

## Not blocking, noted

- Pressing A on a CLASSIC/NEW row flips it (per listen list #6). That is fine for two-value rows.
- The CONTROLS sub "SEE EVERY MOVE" is 30 px at 0.72 alpha. It was already like this before AUD and still reads. Leave it.
