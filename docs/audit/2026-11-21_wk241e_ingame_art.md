# Art grade: WK-241e in-game pass, the four new goats (MOPE / IMP / GRIT / CHIVO)

Date 2026-11-21 · Grader: art-director · Brief: `docs/briefs/herd_expansion_2026-11-21.md` §9 C/D (E by the blind read) ·
Earlier grades: `docs/audit/2026-11-21_wk241d_idles_art.md` (gate 1), `docs/audit/2026-11-21_wk241d_poses_art.md` (poses,
portraits, watches W1-W4) · Blind read: `docs/audit/2026-11-21_wk241e_blind_read.md` · Wired in `3bdd9d8`.

Evidence: I looked at the rendered stills in `tools/out/wk/WK-241e/`. That covers the lobby at 1080 and 720, the D1 medallion
strip and the browse-vs-locked strip, every C1 crop sheet (night nebula, night stadium, day, dusk, and all-new-four on each),
the full-frame C1 shots at z0.56 and z0.46, the C3 deutan/protan sheets, and the C4 Lv1/Lv2 day/dusk/night shots plus the
IMP+BILLY pair. It also covers the C5 sheet, the C7 ghost sheet, the D2 CPU-tag and kill-chip strips (before and after the
fix), the HUD combat and two-out shots, the score and kill-list screens, the victory screen and the title.
- I made my own nearest-neighbour zooms of the night z0.46 row, the day cluster poses, the HUD cards and the top-band
  announcer. They're in scratch and not kept.
- I didn't run the game and didn't edit any code.

---

## Verdicts

| Goat | Verdict | One line |
|---|---|---|
| **MOPE** | **Ship** | She's the darkest of the ten and still found in < 1 s on every backdrop, including the nebula at z0.46. Bone horns, the eye white and the bone wrist cuffs carry her. Victory hero pose is the best still in the set. |
| **IMP** | **Ship** | The fanged grin and the ink horns read at night. Wine stays clear of POGO/VEX/BILLY at rest. He's the cast member the Lv1 flush helps least (see watches). |
| **GRIT** | **Ship** | "Green ball, big dark beard, bone ram horns" reads on all four backdrops, including the dark-green night stadium. The beard never becomes a second blob at idle. |
| **CHIVO** | **Ship (hard gate passed)** | Named "aqua" in < 1 s in every foursome, including the day sky, his closest backdrop. The mask leads, but aqua is still the body read. With Unlimited Boost the cyan trail reads as the powerup, not as him. |

**One UI Fix (F1) is needed before CD10.** It isn't a goat-art defect, but MOPE triggers it, so it blocks calling her done in
the HUD. **No asset edits are needed for any goat**, and no portrait edit either (ruling below).

---

## §9 C/D results (from the stills)

| Check | Result | Notes |
|---|---|---|
| C1 (a) MOPE+IMP+GRIT+VEX night, nebula + stadium | **Pass** | All four found and named by colour. MOPE is the slowest find on the nebula: body lightness ≈ backdrop, separated by hue/saturation and the chocolate outline. GRIT on the stadium: pine vs the dark-green crowd still separates, and the horns plus the dark beard do the rest. |
| C1 (b) CHIVO+BUTCH+ZIGGY+PUFF day | **Pass** | CHIVO is the backdrop-closest hue, but the bone mask, the dark outline and aqua being greener than the sky keep him a figure, not a hole in the sky. He's never confused with BUTCH (blue + bone ram horns). |
| C1 (c) IMP+POGO+BILLY+CHIVO dusk | **Pass** | It's the warmest foursome. IMP (wine) vs POGO (pink) separate on lightness, and the ink horns are an extra cue. |
| C1 (d) new four on each backdrop | **Pass** | It's the darkest foursome in the game. At rest all four are named instantly. In motion poses, see W-C6. |
| C2 night detail at z0.46 | **Pass** | MOPE: horn tips, eye white and cuffs visible. Hair gloss is barely there, which is fine because hair is not her identity cue. IMP: grin and fangs clear. The ink horns show as two dark spikes with a gloss edge against the nebula. They're weaker than the body but present. |
| C3 deutan / protan | **Pass** | IMP vs GRIT collapse to olive/brown in deutan. They separate by pattern: ink horns + tail vs bone horns + black beard bib. In protan IMP also drops near-black, so lightness separates them too. CHIVO vs POGO in deutan at dusk are both pale grey, separated only by CHIVO's mask pattern, which is a strong pattern. MOPE vs IMP: different hue in both sims. Shape is not needed. |
| C3 tritan + greyscale | **Not run** | Static and cheap. Run before CD10 on `C1a_night_crops.png` and `C1c_dusk_crops.png` (see V1). |
| C4 damage Lv1/Lv2 | **Pass at the BILLY floor** | Lv2 is visible on all four: MOPE indigo → plum, GRIT pine → brown-green, CHIVO aqua → muddy pink-teal, IMP wine → scarlet. IMP's Lv1 is close to invisible, but BILLY's Lv1 is also gentle, and the HUD card's HURT! tag carries Lv1. See W-C4. |
| C5 CHIVO + Unlimited Boost | **Pass** | The trail is a paler sky-cyan with sparkle dots and sits behind the jetpack. His body stays aqua with the bone mask. Not one frame of the 12 reads as "a cyan blob". |
| C6 charge read in motion | **Not graded** | Stills only catch passing charge/squash frames (see W-C6). This goes to CD10. |
| C7 ghost | **Pass** | All four read as the same goat on day. At night MOPE and GRIT are faint, but their outline and face survive. IMP's night ghost is the darkest (a plum tint), but it's still a translucent goat, not a dark blob. The hair and the beard don't turn the ghost into a dark blob. |
| D1 medallion 76×64 (720p) and 114×96 (1080p) | **Pass** | All ten read as one family. The faces read at 76×64. MOPE's locked/dimmed medallion loses the bat clip but keeps the eye and horns, which is acceptable because a locked medallion should recede. |
| D2 HUD card head, CPU tags, kill chip | **Pass (after the text_on_dark fix)** | `D2_cpu_tags_mope_grit_x3.png` (before): raw `#2D12B2` "MOPE" on chocolate was unreadable. After the fix the names are lifted to periwinkle/pink/sage and read. The HUD card heads and stock heads are nameable by shape. |
| D2 EMPTY-panel silhouette | **Evidence gap** | `lobby_1080_00_empty.png` shows PUFF/POGO/ZIGGY plus what is probably GRIT. MOPE, IMP and CHIVO silhouettes aren't on any still. Low priority because empty silhouettes are decorative (see V2). |

Pulled forward from the poses grade:
- **W2 (GRIT charge at night):** I didn't see a failure, but the charge isn't captured at night in a readable frame, so it
  folds into W-C6.
- **W3 (IMP pose colour pop):** No pop is visible in the stills. Not triggered.
- **W4 (MOPE squash ink):** Folds into W-C6.

---

## F1 (Fix, gameplay-programmer / UI; required before CD10): the top-band announcer in raw goat colour over the arena

**Evidence:** `C4_night_new4_dmg_lv2_z056.png`, top centre. "FIRST BLOOD!" is drawn in MOPE's raw `#2D12B2` with the
chocolate outline, straight over the night nebula. It's dark-blue on dark-blue, and at a glance it reads as a smudge. The same
happens with IMP's wine on dusk/night.
- Cause: `MatchHUD._run_top()` sets `_top_label` `font_color` to the raw identity colour, and it has no backing panel.

**Do:**
1. In `_run_top()`, route the colour through `PlayerIdentity.text_on_dark(color)`, the same helper as the CPU tags and kill
   chips. Keep it Tuning-driven.
2. Re-capture "FIRST BLOOD!" with MOPE as the killer on `painting_space_nebula`, and with IMP as the killer on
   `painting_dusk_gold`.
3. If lifted-MOPE periwinkle still sits within ~15 L of the nebula band behind the top 15 % of the screen, add a separate
   `Tuning.herd_arena_text_min_l` (start at 62) for over-arena text only. Don't raise the 55 used on chocolate plates.
4. Also check `show_center()` / `_center_text`:
   - If its box has no opaque light backing, apply the same lift.
   - If it sits on a cream panel, leave the raw colour, because dark-on-cream already reads.

**Do NOT touch:**
- `GhostLegend._title`: it's a cream chip, so raw indigo/wine on cream is high-contrast. Lifting it would make it worse.
- `_match_text` on the cream MatchEndPanel.

The builder's "GhostLegend on dark panels" worry doesn't apply: that panel is cream.

---

## Portrait nits from the blind read: ruling

Ruled from the in-game card (1080 browse, `lobby_1080_04_4p_new4_browse.png`, `lobby_1080_01_1p_pad_mope_browse.png`) and the
medallion strips, not from the bare PNGs:
- **MOPE, crossed arms under the mouth:** At card size the bone cuffs and the arm curve read as crossed arms. The mouth is a
  separate short line above them. The "second mouth / mustache" read only happens on an isolated thumbnail with no context.
  - **No edit. CD10 watch.**
- **IMP, clasped hands as lips/heart:** At card size it reads as steepled, scheming fingers, which suits "Pranks first.
  Questions never." The lips read comes from the pink knuckle highlights.
  - **No edit. CD10 watch.**
  - Remedy if the cold reader names it: one deterministic pixel pass on the portrait only. Drop the knuckle highlights to the
    body midtone and open a 2-3 px ink gap between the hands and the chin. No re-roll.
- **GRIT, right eye under the brow:** It reads as a one-eyed scowl/squint. That fits "grizzled, gruff, unbothered", and the
  blind reader landed the archetype anyway.
  - **No edit. CD10 watch.**
  - The risk is an injury pile-up: plaster + chipped horn + "missing eye" could tip him from "tough" to "hurt".
  - Remedy if the cold reader says "missing eye / injured": paint a white eye sliver with a pupil under the brow edge. It's
    the same deterministic move that fixed MOPE's peeking lid. No re-roll.

---

## Verification not done (run before or at CD10; none blocks Ship)
- **V1:** Tritan + greyscale sims on the C1 crop sheets. Pass bar:
  - MOPE vs IMP by shape (hair cap vs ink horns + tail).
  - IMP vs GRIT by pattern.
  - CHIVO vs POGO by the mask.
  - In greyscale, MOPE and IMP will be the closest pair (both low-L). That's acceptable if the horn and hair silhouettes
    separate.
- **V2:** One EMPTY-panel still each for MOPE, IMP and CHIVO silhouettes. Pass if each is nameable by shape: the hair cap,
  horns + arrow tail, horns + finger.
- **V3:** Re-capture of F1 (above).

---

## CD10 cold-playthrough watch list
- **W-C6 Motion poses at play zoom (MOPE, GRIT, IMP, CHIVO).** In the stills:
  - MOPE's charge (or stretched squash) shows as a thin violet-and-ink dart with a flame. Her face isn't legible, and at night
    it's the lowest-contrast object on screen.
  - GRIT's squash shows as a flat pile of horns + beard with little green ("debris pile").
  - IMP's and CHIVO's squashes are very flat (W1).
  - These are single passing frames, so this is a motion question. Watch three charges and three landings per goat, at night
    and on day. Pass bar (brief C6): "charging horns-first at you", and the goat is still nameable mid-pose.
  - If MOPE fails: shorten the fringe stream on the charge so the eye white leads (one edit, the charge only).
  - If GRIT fails at night: apply the W2 pre-approved remedy (beard stream ends at the jetpack strap).
  - If a squash pose is held long enough to be read as a resting state (stun / landing lag over ~0.2 s): flag it to me with
    a clip. Don't fix it blind.
- **W-C4 Hurt read on IMP.** His Lv1 flush is near-invisible because wine is already close to the crimson tint.
  - At Lv2 on dusk, the IMP/POGO/BILLY/CHIVO foursome all converge on red, and only the silhouettes separate them.
  - Watch: does the CD10 reader ever miss that IMP is hurt, or confuse a Lv2 POGO with IMP?
  - Remedy if yes (code, gameplay-programmer): a per-skin flush strength or a lightness lift for skins whose ΔE to
    `Tuning.dmg_tint` is < 30. It goes in Tuning, not a sprite.
- **W-N1 MOPE on the night nebula** is the weakest figure/ground pair in the cast. If the CD10 reader loses her even once in
  a scramble on Singularity, I'll consider a +6-8 % body lightness on the in-game sprites only (portraits untouched).
- **W-N2 Ink horns at night (IMP).** They're visible at z0.46 but the weakest feature. If a reader calls him "a red ball", the
  gate-1 pre-approved gloss remedy applies.
- **W-G Ghosts at night:** MOPE and GRIT are faint, and IMP is the darkest. A dead player has to find their own ghost. Watch
  whether the human ghost is ever lost on Singularity or the stadium. The name tag is the safety net, and it's lifted.
- **W-HUD Fuel fill on the HUD card for MOPE / IMP.** The deep indigo and wine fills sit on the chocolate empty track with
  little lightness contrast. Hue still separates them, so this isn't a Fix today.
  - Watch whether a MOPE or IMP player misreads their fuel.
  - Remedy: lift the fill only with the same `text_on_dark` floor.
- **W-P Portraits:** MOPE's arms, IMP's hands and GRIT's eye, per the ruling above.

---

## Out of scope, noticed (BACKLOG, not this grade)
- `C4_dusk_c_imp_billy_dmg_lv*.png`: the "OOPS!" burst overlaps the FLY control chip at the bottom of the HUD.
- `title_1080_backdrop_cast.png`: "© GottaBounce Studio" runs over CHIVO's trampoline base at bottom right. It's readable but
  cramped. Nudge the text or the bobber.
