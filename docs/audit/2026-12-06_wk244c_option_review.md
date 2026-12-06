# WK-244c option review: a team read that survives without hue (2026-12-06)

Author: accessibility specialist (lead of the option review ordered by DECISIONS 2026-12-06 "WK-244c ROUND 3 RULED")
Inputs: spec `docs/specs/wk244_sports_all_goats_2026-11-21.md` §0, §1, §3.1, §6, §8 B and §8.B results rounds 1-3 · DECISIONS
2026-11-22 "WK-244c B-GATE RULED" and "WK-244c ROUND 2 RULED", 2026-12-06 "WK-244c ROUND 3 RULED" · kit-3 brief
`docs/briefs/wk244c_team_jetpack_2026-11-22.md` · `tools/out/wk/WK-244c/blind3v2_score.txt` · my earlier
`docs/audit/2026-11-21_wk241g_colour_access.md` (G-05, G-06, G-10) · `docs/VISION.md` (Glossy Toybox, pillar 5 Readable
chaos) · `docs/GAME_ESSENCE.md` · `docs/COUCH_CONVENTIONS.md` CC-8.3 · `src/ui/PlayerPip.gd` + `Tuning.gd` WK-119 block.
Art direction and game design are represented by their written positions: the AD's kit-3 brief §1 / §3 / §6, and the GD's
spec §1, §3.1 and §6 row D. I had no live sign-off from either role. The glyph itself is theirs to set (§4.3).

No Godot run, no code edited, no `*_keys` folder opened. Everything below comes from the blind frames themselves
(`blind3v2/tags_off/{normal,grey}`, `blind/tags_on/{normal,grey}`, round-1 stills), the score file, and the colour math.

---

## 0. The answer in one screen

**Recommendation: WK-244d TEAM MARK IN THE TAG.** Add a shape-coded team badge (option (a)) inside the existing WK-119 name
tag's home-side cap, not as a new floating badge over the head. It is a cream glyph with a chocolate keyline, at least 0.85 alpha,
screen-constant, and drawn inside the tag's current rect. RED and BLUE get different glyphs, and the cap stays on its current side
(RED left, BLUE right). The jetpack, rim, goat art and tag placement do not change.

**wk244c_on: kit 3 may go ON now.** It still has to clear its remaining non-grey gates (spec §8 C / D, the ux grade, and the AD's
shipped-look grade per brief §5.2). WK-244d follows as a P2 item on the kit-3-ON build. The grey FAIL of kit 3 stays on the
record: it is not re-scored, re-read or restated. The 95 % grey number does not move. It moves to the carrier that can meet it.

**Why, in four lines:**
1. Hue now carries the team for every dichromacy (deutan 99.1 / protan 98.6 / tritan 100). The grey bar covers a residual
   population, and it was never about paint.
2. The body cannot reach 95 % in grey at couch scale. Three paint rounds got 76 → 80.5 → 83 %. The pack is zoom-scaled (stripes
   2.6 / 3.8 px at 960 on LONG HAUL), hidden or tiny in squash, and "quiet" on dark goats.
3. The tag is always on in the shipped game (CC-8.3; sports CPU tags persist, `sports_cpu_pip_persist`). It is screen-constant,
   so LONG HAUL's 0.6 zoom does not shrink it. It sits on a chocolate frame we control, so the court backdrop cannot swallow it.
   Round 2's lesson ("the cue must be SEEN against its own neighbours") is solved by owning the neighbours.
4. OFF (`TEAM_SKINS`) is worse on the exact axis the grey bar protects. Holding the switch OFF protects nobody (§3).

---

## 1. What I saw in the frames (evidence sheets: `tools/out/wk/WK-244c/option_review/`, git-ignored)

| # | Observation | Evidence | Measured |
|---|---|---|---|
| E1 | **The rim is team-neutral in grey.** RED `#FF4B6A` and BLUE `#3FA9FF` render as the same mid-grey halo. On MINEFIELD it is the brightest thing around every goat, so it draws the eye to a cue that says nothing about team. | `R02_blind3v2_minefield_goats_normal_grey_4x.png`, `R01_..._4x.png` | L* 59.3 vs 67.0, luminance contrast **1.29:1** |
| E2 | **The pack is too small on the far court.** At LONG HAUL zoom 0.6 the goat ball is about 29 px at 960. The candy bands are 2.6 / 3.8 px (brief §2). Several probes per frame are squash or charge poses (flat goats on the floor and in scrums), where the pack is 60-85 px² or hidden (PUFF / VEX / CHIVO squash). | `R01_...4x.png` rows 2, 4, 7 (flat poses) | brief §2 sizes; 53 % of grey probes "guessed" |
| E3 | **The "quiet" COBALT pack disappears into dark bodies.** On IMP (L* 31) and MOPE (L* 24) a cobalt pack (L* 35) has no edge. The reader has to infer BLUE from the absence of stripes. One look does not support that kind of inference. | `R02_...4x.png` rows 1-3 | cobalt vs IMP ≈ 4 L*, vs MOPE ≈ 11 L* |
| E4 | **Contrast is not the bottleneck.** Cream vs cobalt is already 6.88:1. Where the pack is big (THE BOX, zoom 0.9) the stripes read in grey. Where it is small (LONG HAUL 76 %) or the goat is dark (MINEFIELD 71 %) they don't. More stripe contrast would not fix size. | `R01` (BOX rows) vs `R02` | court spread BEACH 98.2 / BOX 85.7 / LONG HAUL 76.4 / MINEFIELD 71.3 |
| E5 | **BEACH 98 % probably comes from court side.** Dropshot keeps teams on their own halves most of the time. Testers can group by side, so BEACH tells us little about the pack. (Inference: per-court nonsep is not in the score file.) | `blind3v2_score.txt` | - |
| E6 | **Today's tag cap is a near-invisible grey cue on day courts.** The cap is filled with the team ink, and that ink sits close to the day backdrop's luminance. Only the cap's chocolate outline gives it a shape. You can see it at 4x; at 1x (couch) it is faint. On the night court it does read. | `R03_round1_tagcap_normal_grey_4x.png`, `R04_round1_tagcap_grey_normal_1x.png` | cap vs backdrop at tag alpha 0.70: **1.05-1.36:1** day (backdrop Y 0.28-0.47, sampled from blind3v2 frames), 3.1-4.0:1 night (Y 0.03) |
| E7 | **OFF (TEAM_SKINS) has no luminance team code.** POGO and BUTCH bodies are the same grey. Both packs are the same orange. Only the tag cap and goal side remain. | `R05_off_teamskins_normal_grey.png`; G-05 / G-10 (WK-241g) | body L* POGO 63.6 / BILLY 66.0 vs BUTCH 67.0 / ZIGGY 72.3; BILLY-ZIGGY deutan ΔE 2.8, grey 5.5 |
| E8 | **A washed-out TV is not a grey TV.** In a 50 % desaturation plus 20 % veiling-glare model, the rim and pack hues still separate RED from BLUE. This is a visual check only, not a blind test. | `R06_glare_desat_sim_NOT_BLIND.png` | NOT ASSESSED (blind) |

---

## 2. Question 1: what the grey bar stands for, and how much weight it deserves now

**Who actually sees the game in luminance only:**
- **Complete achromatopsia (rod monochromacy)** affects about 1 in 30,000-33,000 people. **Blue-cone monochromacy** affects about
  1 in 100,000. Cerebral achromatopsia is acquired and rarer still. Together that is about 0.003-0.005 % of players.
- **These players are also low-acuity.** Complete achromatopsia typically comes with acuity around 20/200, photophobia and
  nystagmus. A grey simulation at full acuity overstates what they can resolve. A 2.6-3.8 px stripe at 960 (5-8 px at 1080),
  seen from a sofa, is below what they resolve **whatever its contrast**. So even a 95 % grey pass on the pack would have served
  them poorly. What they can use is large and high-contrast: the size class of the tag, not of the pack. (NOT ASSESSED: we have no
  low-acuity simulation. See §4.4 for the report-only line I add.)
- **Degraded viewing** (washed-out picture modes, glare on a glossy panel, a projector in daylight) lowers chroma and contrast
  but rarely removes chroma entirely. Grey is the extreme bound of these cases, not a model of them. E8 suggests the kit-3 hues
  survive a realistic version (NOT ASSESSED blind).
- **Peripheral vision.** Colour discrimination falls off away from fixation, and a couch player tracks three other goats while
  watching their own. Shape and luminance cues help there. Our one-look, central-vision test does not model this, so it neither
  supports nor refutes it.

**What the grey folder stands for in our process.** It is the only test that checks a **non-hue channel exists**. That is the
"colour must be backed by a second channel" rule (CC-8.3 lineage; WK-241g G-06 / G-10). The other folders all measure hue under
different cone losses.

**Weight now, stated honestly and without moving any bar:**
- **Kit 3's grey verdict is FAIL (83.0 % / nonsep 78.8 % vs ≥ 95), and it stays FAIL.**
- **The colour channel is now robust for every dichromacy.** Kit 3 passes deutan, protan and tritan at ≥ 98.6 % on the strict
  tags-OFF condition. That covers roughly 8 % of men and 0.5 % of women. No dichromacy now depends on a single channel.
- **The residual the grey bar protects is small and specific:** (i) a very small achromat population whose real need is size plus
  contrast, and (ii) partial-degradation cases that keep some hue.
- **By my gate rule this is ADVISORY, not BLOCKING.** The shipped team read is not single-channel in grey:
  - court side and goal side;
  - the WK-119 tag cap (weak, E6);
  - pack lightness (weak, 83 %);
  - each goat's own silhouette, plus the lobby / kickoff showing who is on which side.

  Every non-hue channel is weak, though. None of them is a strong glance cue.
- **The grey bar no longer separates kit 3 from the alternative.** OFF has no luminance team code at all (E7), so the grey FAIL
  is not a reason to keep the switch OFF.
- **It is still a valid requirement**, and it deserves a cheap, targeted carrier (P2), not paint round 4.

---

## 3. Question 2: the options

Readability gain is my estimate from the evidence above. Only a blind run measures it; none of these is measured.

| Option | Grey gain | Effect on colour / dichromat reads | Cost | Fantasy fit (goats keep identity) | Risk | Verdict |
|---|---|---|---|---|---|---|
| **(a) Shape-coded team badge over the head, as a NEW floating element** | High if large enough | Neutral | **M-L**: new UI element, its own placement and keep-outs, 2 glyphs | Weak. It hovers over the head, where the decoration channels live (spec §6 row D rejected head overlays). It adds HUD clutter over the action (pillar 5). | **High.** It competes with the tag for the same space above the head. The WK-150 / 220 / 223 / 186 / 245 placement stack and the CD10-02 tag blink would re-open. WK-245 v1-v3 showed that anything following goats through a crossing cannot avoid overlaps without moving often. | Reject in this form. Its idea survives in (a′). |
| **(a′) TEAM MARK in the existing tag's home-side cap (RECOMMENDED)** | **High (expected)**: screen-constant (immune to the LONG HAUL zoom that sank the pack), drawn on its own chocolate keyline (immune to backdrop, unlike E1 / E6). Mark vs keyline **6.3-11.0:1** at 0.85 alpha on every measured backdrop, vs today's cap at 1.05-1.36:1 on day courts. | Neutral to positive: one more redundant cue for every vision | **S** build: `PlayerPip.gd` draw inside `TeamRim`, 2 vector glyphs or tiny textures, one Tuning switch, one eval. No sprite generations. **M** for QA (§4.4 blind run, 7 folders). | **Best.** No pixel of any goat changes. The tag is already the team-dressed element (WK-119). A chunky keylined badge is the Glossy Toybox UI language. | (1) In grey, tag-to-goat matching loses the goat-colour name text and leans on the tail and proximity in scrums; the nonsep bar tests exactly this. (2) In the WK-150 overlap state (tag alpha 0.40) the mark drops to 2.0-2.5:1 on day courts. (3) It needs tags, which are always on (CC-8.3), so a future "hide tags" option must keep the mark. (4) Clutter on the tag: the ux / CD felt pass, with the fallback in §4.5. | **RECOMMEND** |
| **(b) TEAM_SKINS kept for a colour-blind setting** | **None.** Team-skin bodies span L* 63.6-72.3 (E7): no luminance code. | **Worse** for red-green: BILLY-ZIGGY deutan ΔE 2.8 (G-05), against kit 3's deutan 99.1 % | **M**: Options row, lobby re-seat branch, a seat-memory exception, persistence | **Worst.** The players who turn it on lose their goat in sports, which is the exact owner intent WK-244 delivers. On a shared TV it re-seats all four players. | Nobody finds the setting, and those who do get a worse read. | **Reject** |
| **(c) Stronger stripe contrast only on dark courts** | Low. Contrast is not the bottleneck (E4: 6.88:1 already). LONG HAUL (76 %) is a day court and is limited by size. | Risk to the dichromat passes we just earned | S | Neutral. Per-court team paint breaks "one team language everywhere" (spec §0). | It is a fourth tint pass, which the round-2 and round-3 rulings rule out. | **Reject** (pre-committed) |
| **(d) Team pattern on the rim** (e.g. a dashed candy rim for RED vs a solid rim for BLUE) | Low and uncertain. The band is 1.75 px at 960. Round 1 showed a 2 px (960) geometry difference is unseen. It might read on MINEFIELD (E1), but not on day courts, where the rim ≈ the backdrop. | Unknown; it repaints the carrier that now passes every dichromacy | S-M (shader) | Poor. A dashed ring reads as a selection or "marching ants" ring, or a powerup ring (spec §3.1: flat, no pulse). | In substance it is a fourth tint pass on the body carrier | **Reject** |
| **(e) "High contrast" accessibility toggle that swaps to TEAM_SKINS** | None (= (b)) | Worse (= (b)) | M | Worst (= (b)) | Same as (b) | **Reject**. The useful version of a toggle is the fallback in §4.5 (it toggles the TEAM MARK, not the skins). |
| (f) Team pennant on the jetpack (a body-attached shape outside the silhouette) | Moderate on BOX / BEACH. Weak on LONG HAUL: it is zoom-scaled, about 8 px at 960. | Neutral | **L**: 2 assets, 30 per-pose anchors, rotation, squash cases, plus the D2 contact-read check (it adds silhouette) | Good (a toy flag on a toy rocket) | It inherits the pack's size problem and adds a contact-lie risk | Not now. It is the next carrier class if WK-244d fails (§4.5). |
| (g) Kickoff team callout ("RED: IMP · CHIVO") in the WK-248 Call Spot | It feeds the memory channel, not a glance cue, so one-look blind testing cannot measure it | Positive for everyone | S-M (the WK-248 overlap budget was only just met) | Good | It re-opens WK-248's overlap guards | P3 idea for ui-ux, not the answer |
| (h) Accept the residual and document it | 0 | 0 | 0 | - | Leaves the grey read at an untested weak cap plus an 83 % pack | This is the end state if WK-244d fails (§4.5) |

**Why (a′) beats (a):** it is the same shape-coded badge, mounted on the element that already exists, is always shown, already
carries the team (WK-119 rim and cap), and already won the placement fights. It needs no new layout, so it carries no new placement
risk (the M1 rect lock in §4.2).

**Consequence for the post-WK-244c tag re-think** (WK-245 ruling: "rims change what the tag has to carry (P# only, not team)"):
this review says the tag **keeps** carrying the team. The cap side and the mark are hard constraints on any later tag redesign,
which extends WK-241g G-10.

---

## 4. Question 3: the recommendation and its pre-data bars

### 4.1 The item
**WK-244d TEAM MARK** (P2 / S build + M QA). Owners:
- ui-ux-designer: glyph, px and alpha, inside the constraints below;
- art-director: signs off the glyph style;
- gameplay-programmer: builds it behind `Tuning.wk244d_team_mark` (default `false` until ruled), plus a QA env arm;
- QA: capture and blind run;
- director: rules.

Game-designer fantasy-fit check: no verb, feel or physics changes; presentation only; sports only.

### 4.2 Design constraints (requirements, not a design)
- **Where:** inside the WK-119 `TeamRim`'s home-side cap (RED left, BLUE right). `cap_side()` is unchanged. Human pips and CPU
  "NAME CPU" tags both get it.
- **Look:** a cream glyph (`#FFF1DC`, the CANDY cream) on a chocolate keyline (`#3B241B`, ≥ 1.5 px at 1080).
  - The mark and its keyline render at **≥ 0.85 alpha** even when the tag settles at 0.70. The mark is small, so opacity costs
    almost no occlusion.
  - The mark fills **≥ 70 % of the cap's height**.
- **RED and BLUE glyphs differ in silhouette, not only in side.** Each must avoid shapes that already mean something in this game:
  - no star (Star powerup);
  - no arrow or chevron (off-screen bubbles, shelf chevrons);
  - no ring (fuse ring, Unlimited Boost ring);
  - no "!" (super-aim bang).

  Non-binding starting point for the AD / ux: a filled disc for RED, a filled diamond for BLUE. Both glyphs are frozen **before**
  capture.
- **No size change: M1 rect lock.** The pip's drawn rect (`local_rect()` and `tab_rect()`, team rim included) is **identical to HEAD** for
  every sports pip in every state. That leaves placement (WK-150 / 220 / 223 / 186) untouched by construction. If the glyph cannot
  fit and the cap must grow, spec §8 C1 runs as frozen before any blind run.
- **Survives every pip state:** settled 0.70, WK-150 overlap 0.40, spawn full alpha, ghost pips, ceiling orbit.
- **Outside sports:** Brawl / Trials pips are undressed (`_team < 0`), so they have no mark.

### 4.3 Pre-blind gates (cheap, non-blind; QA + ux; all must pass before capture)

| Gate | Check | Pass |
|---|---|---|
| **M1** rect lock | eval each sports pip's drawn rect, mark ON vs OFF, same paused frame | identical (0 px) |
| **M2** contrast floor | Rec.709 relative luminance on 1080 stills: mark core vs its own keyline, at the rendered alpha, over the brightest backdrop band of each test court | **≥ 4.5:1** on all four courts (my computed figure: 6.3:1 at Y 0.47 / 0.85 alpha). The 0.40 overlap state is report-only. |
| **M3** glyph read | 1080 stills of all 10 goats × RED / BLUE, human and CPU tags, normal + grey, at 960x540 | AD + ux sign the glyph pair off as distinct at 960 grey, and as not any reserved meaning |
| **M4** regressions | `cap_side()` unchanged per team. Brawl / Trials pips have no mark (eval + still). Frame time with mark ON vs OFF. | cap side 100 %; mark absent outside sports; frame time Δ ≤ 0.1 ms |

### 4.4 The blind gate
Protocol is the same as rounds 1-3, with every number set **now**, before any data:
- **Capture.** Fresh live captures on a new seed block (QA records the block before capture; not 80000-80015):
  - courts: LONG HAUL, THE BOX, BEACH, MINEFIELD;
  - sets: C / M / Z / Zd;
  - frames: scrum + tumble + charge;
  - build: kit 3 with `wk244c_on`.
- **Two captures of each paused frame**, taken back to back with the mark toggled by eval (the same method as round 1's tags
  ON / OFF pairs): **arm 0** = tags as shipped today (cap only), **arm M** = tags + TEAM MARK. Tags are **ON and live**: real
  alpha, real placement, real overlaps. Nothing is hidden or posed.
- **Format.** 960x540 LANCZOS; Machado 2009 severity 1.0; Rec.709 grey (the existing `cvd.py`).
- **Testers.** No-context, one look, no zoom, keys unseen, 2 per folder, and no tester in more than one folder.
- **Scoring.** nonsep scored separately, plus per court.
- **Grey question (both arms, word for word):** "Which goats are on the same team? Answer A or B per goat (scored as a grouping)."
  Do not mention tags, marks, badges, jetpacks or colours.
- **Folders:** arm M has normal / grey / deutan / protan / tritan. Arm 0 has normal / grey only, because tags only add information
  over kit 3's tags-OFF sims, which already pass. That makes 7 folders and 14 testers.

**Bars (arm M):**

| Folder | Bar | Source of the number |
|---|---|---|
| grey | **≥ 95 % overall AND ≥ 95 % nonsep AND every court ≥ 90 %** | 95 / nonsep carried unchanged from the round-2 / round-3 bars; the per-court floor is new and set now (round 3's story was a 98-to-71 court spread hiding under the mean) |
| normal (tags ON) | **≥ 98 % overall AND 100 % set Z** | spec §8 B2 tags-ON bar, unchanged |
| deutan / protan / tritan | **≥ 95 % overall each** | round-3 bar, unchanged |
| report only | grey "guessed / unsure / sure" shares, grey in the 0.40 overlap state, a 50 %-desat + glare folder if testers are spare | - |

Power note: at round-3 sizes (about 880 probes, 420 nonsep, about 220 per court), a true 97 % grey rate misses 95 % overall with
< 0.1 % chance and nonsep with about 1 % chance, and a true 96 % court misses 90 % with ≈ 0 chance. These assume independent
probes. With 2 testers per folder the effective n is smaller, which is a known limit of this protocol, not a reason to restate.

### 4.5 Decision table (frozen now)

| Result | Action |
|---|---|
| **Arm 0 meets every arm-M bar it was scored on (grey all + nonsep + court floors, normal)** | Today's cap is enough. WK-244d closes as "cap suffices". **No mark ships**, because the cheaper carrier wins. DECISIONS records the cap as the grey channel (a hard rule for any tag redesign). |
| Arm 0 misses, arm M passes every bar, the CD / ux felt pass says no clutter | Ship the mark ON by default (`wk244d_team_mark = true`). |
| Arm M passes every blind bar, but the CD / ux felt pass rules the mark as clutter in default play | Ship it behind an Options toggle **TEAM MARKS** (default OFF). This is accepted **non-blind**: <br>• the row is driven by pad alone AND keyboard alone; <br>• it persists in `settings.cfg`; <br>• it applies without a restart; <br>• an eval shows the mark state on every sports pip; <br>• 1080 stills ON and OFF are taken. <br>The blind bars above already hold for the ON state. |
| Arm M misses any grey bar | **No fifth pass on tags or paint.** The residual is accepted and documented in DECISIONS (ADVISORY, P3). Grey viewers keep the cap, court side and per-match goat memory. Reopening needs a new carrier class (e.g. option (f)) through a new spec with its own pre-data bars. |
| Arm M misses normal (tags ON) or a dichromacy bar | The mark hurts the colour read: it does not ship. Same end state as the row above. |

### 4.6 What happens to `wk244c_on`
**Kit 3 can ship ON now, with WK-244d as the follow-up. It does not have to wait for the mark.** Reasons:
1. **Not single-channel.** By the gate rule, the kit-3 grey miss is ADVISORY (§2).
2. **OFF is worse.** OFF is weaker than kit 3 for the grey population (no luminance team code, E7) and much weaker for red-green
   viewers (G-05). Holding OFF protects no one and leaves the owner's ask unmet.
3. **Kit 3 is the first build that passes every dichromacy** on the strict tags-OFF test.
4. **The mark's test needs the kit-3 build anyway.**

**"ON now" still means after kit 3's other owed gates, none of which this review waives:**
- spec §8 C regressions;
- spec §8 D CD felt pass (D1 / D2);
- the ux grade;
- the AD's shipped-look grade (brief §5.2);
- the ui-ux bust / tray pack pass ("the tray never lies", brief §4.4).

**Suggested DECISIONS line for the director:**
> WK-244c OPTION REVIEW RULED: kit 3 grey FAIL stands (83.0 / nonsep 78.8, not restated); the residual is ADVISORY because OFF
> has no luminance team code either. wk244c_on may flip after §8 C / D + the ux and AD grades. WK-244d TEAM MARK (a shape-coded
> badge in the tag's home-side cap) is filed P2, with the bars of `docs/audit/2026-12-06_wk244c_option_review.md` §4 frozen
> before data. The cap side + mark are hard constraints on any later tag re-think.

---

## 5. Findings (for the Director → `bug-triage`)

| Finding | Evidence (png) | Gate | Priority | Recommendation | Owner |
|---|---|---|---|---|---|
| Kit 3 has no strong non-hue glance cue on the body: grey 83.0 % / nonsep 78.8 %, 53 % of probes guessed; the pack is zoom-scaled, small or hidden in squash / charge, and quiet on dark goats | `option_review/R01_*`, `R02_*`; `blind3v2_score.txt` | ADVISORY (not single-channel) | P2 | WK-244d TEAM MARK (§4) | ui-ux-designer + art-director → gameplay-programmer |
| Today's WK-119 tag cap reads at 1.05-1.36:1 against day backdrops in grey (tag alpha 0.70). Only its outline carries it. | `R03_*`, `R04_*` | ADVISORY | P2 (rides WK-244d) | Arm 0 measures it; the mark fixes it if needed | ui-ux-designer |
| The rim is team-neutral in grey (1.29:1) and is the most salient grey feature around goats on MINEFIELD | `R02_*` | ADVISORY | P3 | No rim change (no tint pass). Information only. | - |
| OFF / TEAM_SKINS has no luminance team code (L* 63.6-72.3) and fails red-green (G-05) | `R05_*` | ADVISORY | - | Supports flipping kit 3 ON. Reject option (b) / (e). | director |
| Washed-out TV / glare read | `R06_glare_desat_sim_NOT_BLIND.png` | **NOT ASSESSED** (visual only) | - | Optional report-only folder in the WK-244d run | QA |
| Low-acuity (achromat-realistic) read | - | **NOT ASSESSED** | - | No sim exists. The mark's size class is the mitigation. | - |
