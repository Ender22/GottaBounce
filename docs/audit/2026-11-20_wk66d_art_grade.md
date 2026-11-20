# WK-66d art grade: Dropshot court interior paintings (beach / reef / dome)

Date 2026-11-20 · Art Director · Bar: BACKLOG WK-66d Accept + brief `docs/briefs/WK-66d_dropshot_court_paintings.md`
Graded from in-game 1080p stills: `tools/out/wk/WK-66d_{beach,reef,dome}_{kickoff,rally}.png`, net close-ups
`tools/out/wk66d/{beach,reef}_net_zoom.png`. Compared with the WK-65 cards `assets/ui/courts/court_dropshot_*.png`, the court-select
still `WK-CD6_16_ds_court.png` and the old stadium look `WK-CD6_19_ds_match_sheet.png`. The game was not run for this grade.

## Summary

| Court | Verdict | One line |
|---|---|---|
| SUNSET BEACH | **Fix** (one re-grade, no new generation) | Reads as its card at once, but the grade pass turned the sun into an olive/mustard disc, and it sits right behind the net |
| CORAL COVE | **Ship** | Reads as its card; ball, net and goats all hold; one optional polish note |
| THE DOME | **Ship** | Strongest of the three; a coloured night, not the old black stadium; one optional polish note |

Against the old look (every court showed one near-black stadium), this is a big step up. All three courts now keep the card's promise.

## Measurements (painting files, brief zones; in-game samples from the stills)

| | play zone L mean / sd / sat (L half, R half) | net band (y 53-75 %, x 45-55 %) L / sd | ground band L |
|---|---|---|---|
| beach | 153 / 20 / 116 · 152 / 20 / 115 | 161 / **31.8** | 112 |
| reef | 171 / 13 / 119 · 167 / 13 / 112 | 169 / 11.7 | 133 |
| dome | 109 / 17 / 111 · 109 / 17 / 112 | 106 / 4.1 | 72 |

Left/right halves match on every court, so there is no team bias. The beach sun centre is (205,199,133), hue 55, S .35, V .80, in the
shipped file. In the raw it was (253,246,140), V .99. The hue held and the value dropped, and dimmed yellow becomes olive. The cause is
`--zone-lift -24` with `--zone-flat 0.7` in `tools/interior_grade.py`: it darkens L* and leaves the chroma alone.

## Per-criterion read

- **Blind read.** Beach: "sunset beach" (palms, sea, sun). Reef: "tropical cove / reef" (coral clumps, rock arch, lagoon). Dome: "night
  arena under a glass dome" (curved struts at the top corners, stars, ring of cyan lamps). All pass.
- **Ball vs painting.** All pass. The dark outline and white panels carry the ball on every court. Weakest: the beach ball's red half
  over the salmon sky (kickoff), which still reads. Reef and dome are excellent.
- **Net.** Dome: best (pale lattice on indigo). Reef: pass (pale posts on aqua; the mesh diamonds read in the zoom). Beach: weakest. The
  cream posts and see-through mesh sit on the palest, flattest spot on screen (the sun), so only the thin dark outline separates the net.
  It passes at gameplay zoom, but just barely (see Fix 2).
- **Goats (4-player tracking).** In the rally stills all four goats track on all three courts. Same-hue cases checked: orange Billy on
  the beach sunset sky holds (outline plus saturation), green Ziggy on the reef's mossy islets holds, blue Butch on the reef aqua holds.
- **False platforms / ledges.** None that read as standable. The beach horizon and sea streaks are soft. The reef arch reaches about
  28 % screen height, above the brief's 55-70 % band, but it is blurred, has no outline and sits at low contrast (sd 13). The dome lamp
  discs are soft and have downward light cones, so they read as lamps (see dome polish note).
- **Edges / letterbox.** None on all six stills. Every painting covers the full frame, the side margins outside the walls look finished
  (palms / coral / lamps + struts), and the cream drop tiles read against a darker ground band on every court.
- **Style fit (Glossy Toybox).** Painterly, no outlines, quieter than the foreground, so the toy-gloss goats and ball sit on top as
  intended. Reef and dome look finished. The beach looks muddy (dusty salmon sky plus olive sun), and in the stills it is the one that
  looks like a filter was applied, not painted.

## SUNSET BEACH: Fix

1. **Make the sun warm gold or peach, not olive.** Re-grade from `tools/out/wk66d/raw/beach_raw_v1.png` and flatten the sun by cutting
   **saturation**, not lightness. For pixels with hue 40-62 deg inside the zone mask, rotate the hue toward 32-36 deg (about -12 deg)
   and keep V >= 0.90. Use `--zone-lift` about 0 to -8 (not -24) and `--zone-flat` about 0.8. If the tool needs a new flag for this
   (for example a hue-masked warm shift weighted by the zone mask), it is a tools-lane change. A hand retouch of the raw's sun disc
   before grading also works.
   Target in-game sample at screen (960,600): about `#EDB57E` (hue 30-38, S 0.40-0.50). Hue must not go over 42 inside the disc.
   Keep clear of reserved `#FF6A2A` (stay at S <= 0.55).
2. **Give the net a darker field.** After fix 1, the area right behind the net (screen x 920-1000, y 560-900) must have mean luminance
   <= 180, so the cream posts separate by value, not only by their outline. Preferred: sink the sun lower, so the horizon cuts it at
   about 55-60 % of its height (a setting sun, like the card), and keep the deeper orange sky behind the net top. Alternative: a soft
   warm-orange vertical sun-reflection column behind the net, no lighter than L 180.
3. **Calm the sea glitter.** The net band's local contrast is 31.8, nearly 3x the reef's 11.7. It comes from the orange glitter streaks
   on the blue sea at goat-skim height (screen y 740-900). Cut their contrast about 40 % (or blur r 3-4 masked to painting y 66-80 %),
   target net-band sd <= 20.
4. Re-render `WK-66d_beach_kickoff.png`, `WK-66d_beach_rally.png` and `beach_net_zoom.png`, then re-submit. This is not a re-generation;
   it does not count toward the "fails twice -> stopgap" rule.

## CORAL COVE: Ship

Optional polish (not blocking): the salmon coral clump inside the left wall (screen x 180-330, y 630-780) and the yellow clump inside
the right wall sit behind the goats' spawn and low-play spots. In the kickoff still the pink P1 (ghosted) blends into the salmon coral.
Pushing the inner edge of both coral clumps out to the wall line (painting x <= 10 % / >= 90 %), or dropping their saturation by 30 %
inside the walls, removes this.

## THE DOME: Ship

Optional polish (not blocking): the two in-court lamp discs (screen about (510,500) and (1430,500), L 169 on an L 105 field, ~190x45 px,
wider than a goat) are the brightest non-gameplay shapes in the flight zone, and the eye goes to them. Dim the disc cores so they are
at most about +35 L over the field, and keep the cyan cones. The bright lavender ring band at screen y 400-460 could drop about 30 %
in contrast in the same pass.

## Cross-lane notes (not WK-66d scope; file separately if not already tracked)

- **Kickoff ghost goats vanish on light paintings** (gameplay/VFX). In `WK-66d_reef_kickoff.png` all four goats are ghosted.
  Billy (orange) reads brown on the khaki rock and P1 melts into the coral. Over the old near-black stadium this ghost look worked; on
  mid-light paintings it does not. Remedy: keep the dark outline at full alpha during the ghost state, or raise the ghost alpha to >= 0.75.
- **Tip banner on the beach** (ui-ux). "SPIKE IT OVER THE NET ..." is khaki text on a khaki/salmon banner over the warm sky
  (`WK-66d_beach_kickoff.png` y 160). It is low-contrast while it shows. It reads fine on the dome.
- **Net asset vs card** (WK-66a, already open for AD grade). In game the net reads as a thin chain-link column. The cards show a
  chunky white volleyball net. That is not caused by these paintings; it is noted for the WK-66a grade.
