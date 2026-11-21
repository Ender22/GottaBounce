# WK-241g: colour access for the 10-goat Herd (tritan + greyscale, deutan/protan re-run, sports team pairings) (2026-11-21)

Author: accessibility specialist · Item: BACKLOG WK-241g (P3/S) · Feeds: WK-244a (design call, `docs/specs/wk244_sports_all_goats_2026-11-21.md`)
Closes: the WK-241e in-game grade's open check (`docs/audit/2026-11-21_wk241e_ingame_art.md` C3 "tritan + greyscale: Not run", V1).

**Verdict: no BLOCKING finding for the shipped game.** Every goat pair that collapses in a simulation still has a shape or value
separator in the in-game crops, and the P# / NAME CPU tag remains the backstop. The four new goats are the best-protected goats in
the herd, because each one owns a decoration channel. The weakest pair in the herd is a shipped-six pair: VEX vs BILLY in greyscale
and tritan. For WK-244, the findings are requirements, not defects: the rim's home-side crescent is the only team cue that is
not hue, and every court has one team colour that its backdrop swallows for some vision type.

No Godot run, no code edited. Every check below works from existing stills and the shipped sprite PNGs.

---

## 1. Method

- **Simulation:** Machado 2009 at severity 1.0 (full dichromacy, the worst case), applied in linear sRGB. I used the same matrices
  as the ghost brief R3 and herd brief §5. Greyscale is Rec.709 luminance in linear light. ΔE is CIEDE2000 on the simulated sRGB,
  computed with skimage.
- **Colours measured two ways:**
  - **hex:** the identity hex from `PlayerIdentity.SKIN_COLORS`, which the UI plates, tags and HUD tints use.
  - **rendered:** the median body pixel of each `bouncer_<key>_idle.png`. That is alpha > 0.8, hue within ±35 deg of the identity
    hue, s > 0.3, v > 0.15, and right of the jetpack.
  - Rendered midtones: POGO `#fd46a0` · BUTCH `#3bc0ff` · ZIGGY `#78d022` · PUFF `#ffe63a` · VEX `#f067f5` · BILLY `#ff8612` ·
    MOPE `#3b0fcb` · IMP `#94083b` · GRIT `#177b52` · CHIVO `#1be1d0`.
  - Under normal vision these reproduce the brief §5.1 matrix on hex (POGO-VEX 25.0, ZIGGY-CHIVO 24.6), so the pipeline matches.
- **Stills:**
  - (a) WK-241e crop sheets: `C1a_night`, `C1b_day`, `C1c_dusk`, `C1d_day`, `C1d_night`, `C1_night_stadium`.
  - (b) CD10 crop sheets `WK-CD10_22_newfour_fast_crops.png` and `WK-CD10_23_newfour_night_crops.png`.
  - (c) The lobby select bar and cards (`lobby_1080_04_4p_new4_browse.png`, `WK-CD10_11_lobby_new3.png`).
  - (d) HUD corner cards (`hud_1080_brawl_new4_combat.png`).
  - (e) Sports: `WK-CD10_27_rb_lobby.png` and live Rocketball `WK-CD10_rb1_c010_0.png`.
- **Synthetic swatches:**
  - The 10 real idle sprites, scaled to the far-zoom body (45 px at 1080p) and the brawl body (54 px). They are composited over 8
    shipped backdrops: day sky, dusk gold, nebula, night stadium, LONG HAUL day, THE BOX, SUNSET BEACH and THE BOWL sunset.
  - A **mock of the WK-244 team rim**, built to the spec §3.1 geometry: 3.5 px team band, 1.5 px chocolate keyline, +4 px
    home-side crescent over 70 deg. It's my own dilation, not the future shader. It's drawn on 4 sports courts in 6 team codings.
- **Evidence:** `tools/out/wk/WK-241g/`. That folder is gitignored, like all of `tools/out`. The scripts are in `scripts/`
  (`cvd.py`, `pairs.py`, `sheets.py`, `bgde.py`). I LOOKED at every PNG listed in §8.

## 2. Pair tables per vision type (all 45 pairs; the pairs under ΔE 15 are listed, rendered / hex)

| Vision | Pairs < 15 (rendered / hex) | New-goat pairs among them | Weakest new-goat pair ≥ 15 |
|---|---|---|---|
| normal | none (POGO-VEX 15.1 rendered, the VEX sprite drift; hex floor 24.6) | none | ZIGGY-CHIVO 28.9 / 24.6 |
| **deutan** | BUTCH-VEX **2.2** / 8.9 · ZIGGY-BILLY **2.8** / 5.0 · IMP-GRIT **8.4** / 8.9 · ZIGGY-PUFF 12.0 / 12.2 · POGO-CHIVO 13.1 / 10.1 · PUFF-BILLY 13.4 / 11.0 | IMP-GRIT, POGO-CHIVO | VEX-CHIVO 17.1, BUTCH-CHIVO 17.1 |
| **protan** | ZIGGY-PUFF **8.1** / 5.3 · ZIGGY-BILLY 12.3 / 12.7 · BUTCH-VEX 13.6 / 13.3 · POGO-VEX 14.7 / 14.9 | none | POGO-MOPE 18.3, BILLY-GRIT 20.7, GRIT-IMP 25.7, MOPE-IMP 27.1 / 16.1 |
| **tritan** | BUTCH-CHIVO **7.1** / 10.9 · POGO-BILLY **9.5** / 6.1 · ZIGGY-CHIVO 10.9 / 8.0 · BUTCH-ZIGGY 11.8 / 11.4 · VEX-BILLY 12.4 / 29.9 · POGO-VEX 12.9 / 28.0 | BUTCH-CHIVO, ZIGGY-CHIVO | MOPE-GRIT 23.4, POGO-IMP 23.9 |
| **grey** | 21 pairs. Lowest: BUTCH-ZIGGY **1.6** · VEX-BILLY **2.1** · MOPE-IMP **2.3** · ZIGGY-CHIVO 3.9 · BUTCH-BILLY 4.0 · POGO-VEX 5.0 · BUTCH-CHIVO 5.4 · ZIGGY-BILLY 5.5 · BUTCH-VEX 6.1 · PUFF-CHIVO 6.4 · POGO-BILLY 7.1 · ZIGGY-VEX 7.7 · BILLY-CHIVO 9.4 | MOPE-IMP, CHIVO × ZIGGY / BUTCH / PUFF / BILLY / VEX, IMP-GRIT 12.3, POGO-GRIT 13.9, MOPE-GRIT 14.5 | n/a |

- **Re-confirmed:** the brief §5.3 deutan / protan numbers hold on hex. IMP-GRIT is 8.9 on hex and 8.4 rendered. POGO-CHIVO is
  10.1 on hex and 13.1 rendered.
- **The rendered sprites change one shipped pair a lot:** BUTCH-VEX in deutan is 8.9 on hex but **2.2** rendered, because VEX
  renders magenta (`#f067f5`). The colour-only floor is lower than the brief's table shows, but it sits in the six.
- **Greyscale has three value tiers:**
  - deep: MOPE L* 28, IMP 31;
  - mid: GRIT 46;
  - bright: the six originals and CHIVO, L* 60-91.
  - Inside each tier, only shape separates goats. That is expected for 10 vivid colours and is the design (brief §0 "pattern channel").

## 3. Shape check: does a non-colour feature separate every pair under 15?

Read on the in-game crop sims (`S2_*`) and on the 45 px x3 zoom (`S5_weakpairs_body45_x3.png`). The read is mine, at far zoom.

| Pair | Sims < 15 | Separator | Read at 45 px |
|---|---|---|---|
| IMP-GRIT | deut 8.4, grey 12.3 | ink horns + spade tail vs heavy bone horns + ink beard bib + plaster | **strong** (S5, S2_C1d_day, S2_CD10_22) |
| POGO-CHIVO | deut 13.1 | plain face, nubs vs bone mask + ink eye-wings | **strong** |
| BUTCH-CHIVO | trit 7.1, grey 5.4 | ram curls vs mask | **strong** (S5 tritan LONG HAUL) |
| ZIGGY-CHIVO | trit 10.9, grey 3.9 | long swept horns vs mask | **strong** |
| PUFF / BILLY / VEX - CHIVO | grey 6.4 / 9.4 / 11.5 | mask | **strong** |
| MOPE-IMP | grey 2.3 | ink hair cap + bone horn tips + one big eye + striped cuffs vs ink horns + tail + white grin | **medium**: on night backdrops in grey, IMP's ink horns nearly vanish (S5 nebula / stadium), so the read falls to cap vs grin |
| MOPE-GRIT, POGO-GRIT | grey 14.5 / 13.9 | cap vs beard; nubs vs beard + big horns | strong |
| BUTCH-VEX | deut 2.2, prot 13.6, grey 6.1 | ram curls vs tall upright horns | strong |
| ZIGGY-BILLY | deut 2.8, prot 12.3, grey 5.5 | long swept horns vs short upright horns + white goatee | medium-strong (S5 deutan BOX) |
| ZIGGY-PUFF | prot 8.1, deut 12.0, grey 10.2 | horns vs wool-fluff outline | strong |
| POGO-BILLY | trit 9.5, grey 7.1 | nubs vs horns + goatee | strong (S5 tritan BOWL) |
| POGO-VEX | trit 12.9, prot 14.7, grey 5.0 | nubs vs tall horns | strong |
| BUTCH-ZIGGY, BUTCH-BILLY | grey 1.6 / 4.0 | ram curls vs swept / upright horns | strong |
| ZIGGY-VEX | grey 7.7 | swept-back long horns vs upright tall horns. Both are "two tall horns" | medium |
| **VEX-BILLY** | **grey 2.1, trit 12.4** | horn length (VEX taller) + BILLY's goatee (a ~6 px white wedge at 45 px) | **weak**: the closest pair to colour-only in the herd (S5 grey day, tritan dusk) |

**No pair relies on colour alone.** VEX-BILLY comes closest, and it's a shipped-six pair. Every pair that includes a new goat
separates by its owned channel. The brief's §0 claim that the decoration channels survive dichromacy and greyscale holds in the render.

## 4. Backdrop contrast per vision (body midtone vs backdrop band mean, ΔE2000; `bgde.py`)

The band mean is a coarse proxy, because the painted backdrops vary. The shipped floor for scale is BUTCH on the day sky: 5.3
normal, 1.5 tritan, 0.1 grey.

| Goat | Weak backdrops by vision (< 15) |
|---|---|
| MOPE | nebula: normal 14.3, deut 10.3, prot 9.4, trit 9.7, **grey 0.6**; night stadium grey 8.5; dusk grey 13.4 |
| IMP | nebula **grey 1.7**; night stadium **prot 5.4**, grey 10.8; dusk deut 9.9, trit 13.5, grey 11.1 |
| GRIT | dusk gold **deut 5.3, prot 6.9, grey 1.2**; THE BOWL prot 9.7; nebula grey 14.0 |
| CHIVO | day sky **trit 8.6**, grey 5.5; LONG HAUL trit 10.9, deut 13.0, grey 8.0; THE BOX / BEACH grey 6.6 / 7.5 |

In every one of these cases the goat still reads in the sims through value accents:
- bone horn tips (MOPE, GRIT);
- the white eye or grin (MOPE, IMP);
- the beard (GRIT);
- the mask (CHIVO);
- the metal jetpack, on all four.

They are no worse than the six's shipped floors. In greyscale, POGO / BUTCH / ZIGGY / VEX / BILLY sit 0.1-11 from every bright court.

## 5. Sports: team readability (shipped today, and WK-244 route (i))

### 5.1 Team colours under each sim
| | normal | deutan | protan | tritan | grey |
|---|---|---|---|---|---|
| RED `#ff4b6a` vs BLUE `#3fa9ff` ΔE2000 | 50.4 | 48.0 (equal L* 64.4 / 64.5, separated by hue only) | 35.8 | 80.1 | **6.5** (L* 59 / 67) |
| RED rim vs court | LONG HAUL 53 · BOX 37 · BEACH 27 · **BOWL 12.6** | **BOWL 1.2 · BEACH 6.4 · BOX 9.0** | BOWL 9.6 | BOWL 10.2 | 2-10 on the bright courts |
| BLUE rim vs court | **LONG HAUL 8.1** | LONG HAUL 9.3 | LONG HAUL 9.0 | **LONG HAUL 2.9** | 2-4 on the bright courts |

### 5.2 Body hue as a team cue for colourblind players (rendered midtone: nearer RED or BLUE, with the margin)
- **Deutan:**
  - ZIGGY reads RED (46), GRIT RED (20), VEX BLUE (40) and MOPE BLUE (31).
  - So red-green colourblind players see the body coding flipped for 4 of the 10 goats, relative to the normal-vision warm / cool split.
- **Protan:** the same flips, plus POGO, which drifts BLUE (5).
- **Tritan:** follows normal vision (POGO / BILLY / VEX → RED; BUTCH / ZIGGY / CHIVO → BLUE).
- **Shipped WK-27 four** (`TEAM_SKINS` POGO + BILLY vs BUTCH + ZIGGY):
  - BILLY (RED) vs ZIGGY (BLUE) is **deutan 2.8, protan 12.3, grey 5.5**.
  - In `S3_rb_play_tags_zoom_x2.png` (deutan), BILLY and ZIGGY are the same olive-yellow body on opposite teams.
  - The team still reads, through the tag fill (khaki vs blue, ΔE 48) and the WK-119 home-side cap.
  - **For red-green colourblind players, the body has never carried the team.**

### 5.3 The WK-244 rim mock (`S4_teamrim_*_body45.png`, 6 codings × 4 courts)
- RED vs BLUE rims stay distinct in deutan, protan and tritan on every court. They clear spec §8 B3's ≥ 25 on colour alone.
- **Greyscale:** the two rims are the same grey (6.5). Only the home-side crescent tells the teams apart. At 45 px the crescent
  (7.5 px vs 3.5 px) is visible on the static mock, but only just.
- **Deutan on THE BOWL / SUNSET BEACH / THE BOX:** the RED rim turns khaki on a khaki court. It reads as a hollow gap between two
  chocolate lines, not as a coloured ring.
- **Tritan on LONG HAUL:** the BLUE rim turns cyan on a cyan sky, and BUTCH / CHIVO bodies are cyan too. The keyline is the only
  edge. Normal vision on LONG HAUL is weak too: BLUE rim vs sky 8.1.
- Rim vs its own body: POGO-RED is 0.4 grey / 4.5 tritan, and BUTCH-BLUE is ≤ 8.6 in every vision including normal. The baked
  chocolate outline is what keeps the two apart.

---

## 6. Findings

| # | Finding | Evidence (png under `tools/out/wk/WK-241g/`) | Gate | Priority | Recommendation | Owner |
|---|---|---|---|---|---|---|
| G-01 | No pair relies on colour alone. The four new goats pass tritan and greyscale by their owned channels (§3): CHIVO's mask carries his tritan collisions with BUTCH (7.1) and ZIGGY (10.9), and his greyscale ones; IMP-GRIT passes by pattern. WK-241e V1 pass bar met. | `S2_C1a_night_rows_5vis`, `S2_C1c_dusk_rows_5vis`, `S2_C1b_day_rows_5vis`, `S2_C1d_*`, `S2_C1_stadium_rows_5vis`, `S2_CD10_22/23_rows_5vis`, `S1_herd10_*`, `S5_weakpairs_body45_x3` | PASS | — | Close WK-241g's sim question. Herd brief §5.3 can cite this table for tritan / grey. | art-director (ack) |
| G-02 | Weakest pair in the herd is shipped **VEX-BILLY**: grey 2.1, tritan 12.4. The only separators are horn length + BILLY's ~6 px goatee at 45 px. Next: ZIGGY-VEX (grey 7.7, both two tall horns). Not new; the ghost brief R3 already listed POGO / VEX / BUTCH for tritan. | `S5_weakpairs_body45_x3` (VEX-BILLY grey day, tritan dusk), `S1_herd10_sky_grass_day_body45` | ADVISORY | P3 | No art change now. If a colourblind / pattern mode is ever filed (inventory §4 gap), VEX vs BILLY is its first target. WK-47 (Brawl identity rim) should be sized with this pair as the worst case. | art-director |
| G-03 | **MOPE-IMP in greyscale** is 2.3. On night backdrops in grey, IMP's ink horns fade (MOPE vs nebula 0.6, IMP 1.7), so the read falls to MOPE's cap / cuffs / bone tips vs IMP's grin + tail. Readable at rest; not proven in motion. | `S5_weakpairs_body45_x3` (MOPE-IMP grey nebula / stadium), `S2_C1d_night_rows_5vis`, `S2_CD10_23_rows_5vis` | ADVISORY | P3 | WK-CD11 night watch: one MOPE + IMP night-stage strip in motion, then the grey sim of it. No action unless they're confused in motion. | art-director (+ CD at CD11) |
| G-04 | Backdrop blending under CVD (body vs court, §4): GRIT on dusk gold (deut 5.3 / prot 6.9 / grey 1.2), IMP on the night stadium (prot 5.4), CHIVO on the day sky (trit 8.6). All are inside the shipped floors (BUTCH day sky: normal 5.3, tritan 1.5); the value accents carry. | `S1_herd10_painting_dusk_gold_body54`, `S1_herd10_interior_arena_stadium_body54`, `S1_herd10_sky_grass_day_body54` | ADVISORY | P3 | None now. Fold into any future backdrop-grade item: add the deut / prot / trit columns to the brief §5.4 table. | art-director |
| G-05 | **Shipped sports:** BILLY (RED) vs ZIGGY (BLUE) bodies are **deutan 2.8 / protan 12.3 / grey 5.5**. The warm / cool team bodies (WK-27) do not carry the team for red-green colourblind players. The team is carried by the tag fill (deutan 48) + the WK-119 home-side cap + goal side. | `S3_rb_play_tags_zoom_x2`, `S3_rb_play_grid`, `S3_rb_lobby_grid` | ADVISORY (not single-channel) | P3 | Input to WK-244a. The 90-deg hue rule (DECISIONS 2026-11-14) was never a colourblind guarantee, so dropping body coding under route (i) costs red-green colourblind players nothing. That supports route (i). | game-designer (WK-244a) |
| G-06 | **WK-244 rim: greyscale RED vs BLUE = 6.5.** The home-side crescent is the ONLY team cue on the body that is not hue. If tuning drops it (spec §8 fallback "rim 3.5 → 2.5 px" or a jetpack-only kit), the body's team cue becomes colour-only for greyscale / achromat viewers. The tag cap is then the only side cue left. | `S4_teamrim_interior_stadium_day_body45` (grey panel), `S4_teamrim_interior_box_hall_body45` | **BLOCKING-if** on WK-244b: a rim without a measurable crescent | P2 (rides WK-244) | Spec §3.1: make the crescent non-tunable-to-zero. Add a §8 B4 floor: the home-side extreme is ≥ 2× the uniform width at far zoom. The fallback B (TEAM JETPACK) needs its own side cue, or it fails the greyscale B3 test. | game-designer + ui-ux-designer |
| G-07 | **Rim vs court:** every court has one team rim the backdrop swallows for some vision type. RED: BOWL deutan 1.2, BEACH deutan 6.4, BOX deutan 9.0, BOWL normal 12.6. BLUE: LONG HAUL normal 8.1 / tritan 2.9. The keyline turns the rim into a hollow ring. Spec §8 B3 measures only RED-vs-BLUE rim, not rim-vs-court. | `S4_teamrim_interior_dropshot_beach_body45` (deutan), `S4_teamrim_interior_box_hall_body45`, `S4_teamrim_interior_stadium_day_body45` (tritan) | ADVISORY | P2 (rides WK-244) | Spec §8 B3: add "median rim pixel vs the local court ≥ 15 in normal / deut / prot / trit". If that fails, either accept "hollow vs blue" + crescent explicitly in DECISIONS, or deepen RED's lightness (the spec's own deutan remedy). Note: the shipped WK-119 tags and WK-183 arcs already have this court-blend today. | game-designer + ui-ux-designer |
| G-08 | **Anti-coded sets differ by vision.** Spec set Z (BUTCH + CHIVO RED vs POGO + IMP BLUE) is the normal-vision and tritan worst case. For deutan / protan the worst case is VEX + BUTCH (or MOPE) on RED vs ZIGGY + BILLY (or GRIT) on BLUE (§5.2). | `S4_teamrim_*` row "D deutan trap" (deutan panel) | ADVISORY | P2 (rides WK-244) | Spec §8 B1: add set Z-d (VEX + BUTCH on RED vs ZIGGY + BILLY on BLUE). Judge B2 / B3 on its deutan sim. | game-designer |
| G-09 | **Spec §5 CPU "temperature pools" are normal-vision only.** Cross-pool deutan: BILLY-ZIGGY 2.8, IMP-GRIT 8.4. Protan: PUFF-ZIGGY 8.1. ZIGGY and GRIT in the BLUE pool add no team redundancy for red-green colourblind players. | `pairs` output (§2, §5.2) | ADVISORY | P3 | Spec §5: compute `wk244_cpu_min_de` as the minimum over normal / deutan / protan (the helpers are in `scripts/cvd.py`). Or drop the "CPUs add redundancy" claim for colourblind players. | game-designer |
| G-10 | **Greyscale team read today:** RED vs BLUE tag / arc ΔE 6.5. Both sit 2-10 from the bright courts. In greyscale the team is the WK-119 cap side only. | `S3_rb_play_grey`, `S3_rb_play_tags_zoom_x2` | ADVISORY | P3 | Keep the cap side as a hard rule in any WK-186b tag change. Achromatopsia is rare, but this is also the washed-out-TV case. | ui-ux-designer |
| G-11 | UI identity (lobby select bar, lobby cards, HUD corner cards): seat and goat stay identifiable in every sim by name plates, P# tokens and the medallion's horn / decoration shapes. The tritan select bar has a red/pink cluster (POGO, VEX, BILLY, IMP) and a cyan cluster (BUTCH, ZIGGY, CHIVO). The grey bar's six originals look alike apart from their horns. | `S3_lobby_selectbar_5vis`, `S3_lobby_cards_5vis`, `S3_cd10_lobby_new3_grid`, `S3_hud_cards_5vis` | PASS | — | none | — |

## 7. Not assessed (not passes)
- **Motion poses** (squash / charge / tumble) in the sims. These are idle sprites and the stills on hand. G-03 asks CD11 for a motion strip.
- **Anomalous trichromacy** (Machado severity < 1.0). I only ran full dichromacy, the worst case.
- **The real WK-244 rim shader.** §5.3 / G-06..G-08 come from my geometric mock, not the build. Spec §8 B3 must be re-run on the
  shipped frames.
- **Live sports frames with the new goats.** They don't exist until WK-244b.
- **Score screen, victory screen and kill-list chips.** No sims run.
- **TV gamma / brightness variation.** Not run.

## 8. Evidence index (`tools/out/wk/WK-241g/`, all looked at)
- **S1:** `S1_herd10_<backdrop>_body54.png` for the 8 backdrops, plus `_body45` for the nebula and the day sky. These are the
  10 idles at play zoom, 5 visions each.
- **S2:**
  - `S2_C1a_night`, `C1b_day`, `C1c_dusk`, `C1d_day`, `C1d_night` and `C1_stadium` `_rows_5vis.png`;
  - `S2_CD10_22_rows_5vis.png`, `S2_CD10_23_rows_5vis.png`.
- **S3:**
  - `S3_lobby_selectbar_5vis`, `S3_lobby_cards_5vis`, `S3_hud_cards_5vis`;
  - `S3_cd10_lobby_new3_grid`, `S3_rb_lobby_grid`, `S3_rb_play_grid`;
  - `S3_rb_play_tags_zoom_x2`, plus the per-vision `S3_*_{deutan,tritan,grey}.png`.
- **S4:** `S4_teamrim_{interior_stadium_day, interior_arena_stadium, interior_dropshot_beach, interior_box_hall}_body45.png`.
- **S5:** `S5_weakpairs_body45_x3.png`.
- **Scripts:** `scripts/cvd.py` (matrices + ΔE helpers), `pairs.py` (tables), `sheets.py` (all sheets), `bgde.py` (backdrop and
  rim-vs-court tables).
