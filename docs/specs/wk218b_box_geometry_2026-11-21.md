# WK-218b: THE BOX court geometry (design call + pre-registration, 2026-11-21)

Owner: level-designer (+ game-designer for the bars). Item: WK-218b (P2/S), follow-up of WK-218 [~] (2dcbe04).
Status: DESIGN CALL ONLY. `levels/sports/the_box.json` is frozen until the WK-201c and WK-109b A/Bs are done (DECISIONS 2026-11-21,
re-rank #14 ruling 2). Nothing here edits it or runs Godot. Section 7 gets filled in after the batch, and sections 1-6 stay as written.

## 1. Evidence going in (all existing; no new runs)
- **WK-164 §2 M3** (`docs/specs/wk164_sports_bots_r3_2026-11-21.md`): underside contacts per CPU-min by surface, BOX vs CENTER:
  mid-blocks **8.4 vs 3.3**, ceiling **6.9 vs 1.6**, goal-post bars **5.5 vs 1.5**. The blockless hazard courts run 1.4-2.4 in total.
- **Same-rig OFF values** (`tools/out/wk/wk164/summary.txt` A0 / A0r, `tools/out/wk/wk164b/summary.txt` OFF; `bot` 2v2 L3, 240 s):

| | WK-164 A0 | WK-164 A0r | WK-164b OFF |
|---|---|---|---|
| BOX stuck / CPU-min | 16.97 | 15.34 | 16.03 |
| other-7 median stuck | 7.75 | 7.28 | 8.34 |
| **W1** ratio | **2.19x** | 2.11x | **1.92x** |
| BOX underside / CPU-min | 20.44 | 20.41 | 19.47 |
| other-7 median underside | 2.38 | 2.13 | 1.75 |
| **W2** ratio | **8.6x** | 9.6x | **11.1x** |
| block-court median underside (CENTER, BOWL, HAUL) | 6.81 | - | 6.66 |

- **201a OFF, BOX** (`tools/out/wk/wk201a/summary.txt`): goals/min `bot` 5.5 / `hum` 7.62 (CENTER 3.85 / 4.56). Rally median `bot`
  8.5 s / `hum` 6.15 s. G1 (goal in the first kickoff window) `bot` 17/110 = 15.5 %, `hum` 20/122 = 16.4 %. Both are the highest of the 8
  courts. F (free goals) `bot` 4.5 %, `hum` 4.1 %.
- **Recording `tools/out/rec/WK-164_box_off`** (39.4 s, 4 CPUs, 2.6 CPU-min) gives the contact points and stuck positions. I re-analysed it
  for this call (scratch scripts, not committed). I also used `WK-164_bowl_off` as a block-court comparison.

## 2. Diagnosis (what the geometry is doing)
**G1. The mid-blocks sit at the passive-bounce apex, inside the shooting lane.** The block underside is at y=640, which is 360 px above the
trampoline floor (y=1000). With `bounce_height_trampoline` 270 (centre rise), a no-input floor bounce puts a goat's top (r 44) at y≈642,
**2 px** under the block. A Butch (r 47.5) touches it. CENTER's block undersides are 850 px above its floor. The block band (520-640) also
overlaps the goal-mouth band (470-730). So every horizontal line-up or strike from the middle toward a mouth crosses a block. The card does
not look like this: its two pills float in the upper third, above the mouths (`tools/out/wk/WK-233a_the_box_kickoff.png`, left).

**G2. Underside contacts track the upward goat flux at the underside's height.** Bots boost about 91 % of their air time (201a
`round_stats`: boost_time 8.08 of 8.85 s air), so passive physics matters less than where bots fly. In the BOX recording I measured
upward crossings of the goat top through height Y in the lanes clear of blocks, per CPU-min per 100 px of width:
Y=640 → 2.05, Y=420 → 1.14, Y=340 → 0.97. Effective block span is (120 + 2r) x 2 = 416 px. At Y=640 the flux gives 8.5 / CPU-min
against the batch's measured 8.4 (the recording's own 6.2 is the same 0.73 ratio of its own flux). **Moving the block underside from 640 to
420 scales the block term by flux(420)/flux(640) ≈ 0.56.** Caveat: this comes from one 2.6 CPU-min recording (about ±40 % per bin).

**G3. The kickoff starts the scrum just under the ceiling.** Ball at y=380. The 2v2 upper slot is at y=283: the goat's top is 69 px below
the ceiling underside (170). In the recording, 4 of the 13 ceiling contacts come within 2 s of a GO.

**G4. Most of the BOX excess is court size, not any single surface.** The BOX/CENTER ratio per surface is blocks 2.5x, ceiling 4.3x, posts
3.7x. The blocks have the *lowest* ratio, and the ceiling has the same court-relative geometry as CENTER's. In a 1420 x 830 interior
(CENTER 2220 x 1140), goats at 800-2200 px/s reach every wall about 3-4x as often per minute. That density is the BOX's stated hook
("constant contact, wall-carom bank shots").

**G5. The stuck count has three parts geometry can't reach** (recording, per CPU-min, BOX vs BOWL):
| Stuck class (recording) | BOX | BOWL | Geometry lever? |
|---|---|---|---|
| kickoff hold (goats frozen in slots during COUNTDOWN count as "intending, not moving": f29 before combat_start f44) | 6.9 | 5.4 | no. Scales with goals/min, and BOX has the most kickoffs |
| mouth / keeper (inside the goal-mouth tunnel x<350 / x>1650) | 4.6 | 1.4 | no. Keeper brain (lane B) |
| under / beside a block | 2.7 | 0.9 | **yes** |
| ceiling press | 0.4 | 0.3 | small |
| open play (congestion) | 9.5 | 6.3 | partly (mouth lane) |
At batch scale (x0.71), about 4.8 of BOX's 16.97 stuck/CPU-min is kickoff hold. Geometry can move about 2-3 / CPU-min at most.

**G6. The W2 bar fails its own controls.** The other-7 median is a blockless hazard court (1.75-2.38). Measured against it, CENTER is
2.65-2.76x, BOWL 2.9-3.8x and HAUL 3.2-4.0x. Every block court fails W2 at OFF. This is the same broken-window pattern as WK-189/201b/223/
208/232b ("measure OFF on the exact window before writing a bar").

## 3. Options considered
| Option | What changes | Block term | Ceiling | Card fidelity | Verdict |
|---|---|---|---|---|---|
| Drop the blocks (hazard-court style) | blocks removed | 8.4 → 0 | ~-40 % (CENTER→hazard ratio) | **breaks it**: the card's two floating bumpers are the court's look; a blockless BOX is a mini CENTER without a hook | reject |
| Shrink in place (e.g. 90x90 at y 550) | span -14 % | ~-14 % | flat | close | too weak, and keeps G1 |
| **Raise + flatten to the card** (arm B) | blocks 120x80 at y 340-420, kickoff ball down to mouth height | ~-44 % | flat ±15 % | **better than today**: pills in the upper third, above the mouths | **fallback arm** |
| **Raise + flatten + taller box** (arm R) | B + ceiling 80 px higher, bounds top 80 px higher (zoom -6 %) | ~-44 % | ~-28 % | best: the block sits 32 % down from the ceiling, like the card (31 %) | **recommended** |
| Resize the court (e.g. 2400 x 1400) | everything | big | big | **kills SMALL** (the identity, the WK-233a cardboard-box painting) | reject. It is also the only lever that could pass W2 as written |

## 4. The proposal: exact geometry (JSON diff, ready to apply once the freeze lifts)
### Arm R (recommended)
```diff
-  "kickoff": {"ball": {"x": 1000, "y": 380}, "slots_1v1": [{"x": 440, "y": 380}], "slots_2v2": [{"x": 449, "y": 283}, {"x": 449, "y": 477}]},
+  "kickoff": {"ball": {"x": 1000, "y": 600}, "slots_1v1": [{"x": 440, "y": 600}], "slots_2v2": [{"x": 449, "y": 503}, {"x": 449, "y": 697}]},
@@
-  "bounds": { "left": 0, "right": 2000, "top": 0, "bottom": 1200 },
+  "bounds": { "left": 0, "right": 2000, "top": -80, "bottom": 1200 },
@@
     { "x": 200,  "y": 1000, "w": 1600, "h": 120, "tier": "trampoline" },
-    { "x": 200,  "y": 100,  "w": 1600, "h": 70,  "tier": "bumper" },
-    { "x": 200,  "y": 170,  "w": 90,   "h": 300, "tier": "bumper" },
+    { "x": 200,  "y": 20,   "w": 1600, "h": 70,  "tier": "bumper" },
+    { "x": 200,  "y": 90,   "w": 90,   "h": 380, "tier": "bumper" },
     { "x": 200,  "y": 730,  "w": 90,   "h": 270, "tier": "bumper" },
     { "x": 70,   "y": 370,  "w": 80,   "h": 460, "tier": "bumper" },
-    { "x": 1710, "y": 170,  "w": 90,   "h": 300, "tier": "bumper" },
+    { "x": 1710, "y": 90,   "w": 90,   "h": 380, "tier": "bumper" },
     { "x": 1710, "y": 730,  "w": 90,   "h": 270, "tier": "bumper" },
     { "x": 1850, "y": 370,  "w": 80,   "h": 460, "tier": "bumper" },
-    { "x": 700,  "y": 520,  "w": 120,  "h": 120, "tier": "bumper" },
-    { "x": 1180, "y": 520,  "w": 120,  "h": 120, "tier": "bumper" }
+    { "x": 700,  "y": 340,  "w": 120,  "h": 80,  "tier": "bumper" },
+    { "x": 1180, "y": 340,  "w": 120,  "h": 80,  "tier": "bumper" }
```
Append this to the end of `design_intent`: ` WK-218b (docs/specs/wk218b_box_geometry_2026-11-21.md): blocks raised and
flattened to the card (120x80, y340-420, underside 580 px over the floor, clear of the y470-730 mouth band, a 250 px slot under the
ceiling); ceiling and bounds top raised 80 px together (interior 910 tall; bounds-relative bot logic unchanged); kickoff ball at
mouth-centre height y600 like CENTER/BOWL.`

### Arm B (fallback: blocks + kickoff only; ceiling, posts and bounds untouched)
Same `kickoff` line and the same two block lines as R. No bounds / ceiling / upper-post change. The slot over the blocks is 340 - 170 =
**170 px**, which is CENTER's ceiling-to-block-top gap (ball diameter 120, largest goat 95, so nothing wedges).

### Why these numbers
- **Blocks 120x80**: same width as today, so the span term is unchanged and the effect comes from height alone. Aspect 1.5 is below
  `wk180_rail_min_aspect` 1.6 and above `wk182_sq_max_aspect` 1.05, so ArenaRenderer draws the `bumper_block` cushion (the wide 2x2-stud
  pill, closer to the card than today's square block). Centres stay at x 760 / 1240 (mirror about 1000, 240 from centre).
- **Underside 420**: above the mouth top (470), so the ball-to-mouth lane at y 470-730 is clear from x 290 to 1710. That is 222 px above a
  passive bounce's reach (today 2 px). Flux ratio 0.56 (G2).
- **R's ceiling +80 with bounds top -80**: `BOT_CEILING_CLEAR` (target clamp = bounds.top + 170) and the out-of-arena look-ahead
  (bounds - 80) keep the same distances to the ceiling as today. The A/B then measures geometry, not a shifted bot rule. Camera framing is
  bounds (WK-122), so 2000 x 1280 fits 1080p at 0.844 px/world instead of 0.900 (-6.25 %). BOX stays the most zoomed-in court (CENTER
  0.675). The ceiling bar keeps its screen position under the score chip. Upper posts grow to 380 tall. Their mouth ends (y 470) are
  unchanged, so the WK-116 PressureNets mouth mapping and the WK-122 sealed pocket hold as today.
- **Kickoff y 600** = mouth centre, the same relationship as CENTER (800/800) and BOWL. It has to move: from today's slots, the dash to a
  y 380 ball crosses the raised blocks. Check: the upper 2v2 slot path (449,503)→(1000,600) has its goat top at y≈503 at x=700, 83 px under
  the block.

## 5. Movement-tool-per-gap analysis (GAME_ESSENCE Rule A; Tuning: trampoline 270, spring 480, supercharged trampoline ≈529, drift 395 / 527)
| Gap (arm R) | Distance | Bounce reach | Verb required |
|---|---|---|---|
| kickoff slot → ball | 560 px horizontal | > 395 trampoline drift | **boost** (unchanged) |
| ball centre → far mouth | 760 px horizontal | > 527 spring drift | **boost** (unchanged) |
| floor → mouth centre (y 600) | 356 px rise from rest | > 270 | boost or a supercharged pop (unchanged) |
| floor → block top (y 340) | goat centre 956 → 296 = 660 px | > 480 spring, > 529 supercharged | **flight** |
| floor → slot over blocks / ceiling band (y 90-340) | 700-866 px | far beyond any bounce | **flight** |
| passive bounce under a block | top reaches y≈642 | underside 420 | never touches (OFF: 2 px) |
| supercharged pop under a block | top reaches y≈383 (Billy), 341 (Puff 1.08 apex) | underside 420 | still bangs (honest) |
No standable ground (trampoline floor, bumper everything else). Mirror-symmetric about x=1000, spawns unchanged, kickoff slots mirrored by
SportsMode as today.

## 6. Pre-registration
### 6.1 Predictions (per CPU-min, `bot`, batch scale)
| Surface / class | OFF | B | R | Basis |
|---|---|---|---|---|
| block underside | 8.4 | **4.7** (3.5-6.0) | 4.7 (3.5-6.0) | flux ratio 0.56 (G2) |
| ceiling underside | 6.9 | 6.9 (5.5-8.0) | **5.0** (3.5-6.5) | B: lower kickoff (-) vs the 170 px slot over blocks (+). R: +80 px, flux falls ~2x per 80 px near the top |
| post-bar underside | 5.5 | 5.5 (5.0-6.5) | 5.5 (5.0-6.5) | geometry unchanged; an open mouth lane may add mouth play |
| **underside total** | 19.5-20.4 | **17.1** (14-20.5) | **15.2** (12-19) | |
| stuck: kickoff hold | ~4.8 | 5.0 | 5.0 | goals/min +0-10 % |
| stuck: block | ~1.9 | 0.9 | 0.9 | the 360 px under-block corridor opens to 580 |
| stuck: open / mouth / ceiling | ~6.7 / 3.2 / 0.3 | 6.2 / 3.3 / 0.5 | 6.0 / 3.3 / 0.3 | |
| **stuck total** | 15.3-17.0 | **15.9** (14.5-17) | **15.5** (14-16.5) | |
| goals/min `bot` | 5.4-5.5 | +3-10 % | +3-10 % | the mouth lane is open |
| G1 share | 15.5 % | +0-4 pts | +0-4 pts | ball at mouth height (the kickoff gate holds it) |

### 6.2 Bars (B and R each vs this batch's OFF; values from §1)
| # | Bar | OFF today | Best case (R) | Predicted | Rule |
|---|---|---|---|---|---|
| W1 | WK-218 as written: BOX stuck ≤ 1.5 x median of the other 7 | 1.92-2.19x (bar 11.6-12.5) | ~1.7x (14.0) | R 1.85-2.0x, B 1.9-2.05x: **FAIL** | report |
| W2 | WK-218 as written: BOX underside ≤ 1.5 x median of the other 7 | 8.6-11.1x (bar 2.6-3.6) | ~4.5-6x (10.5) | R 6-8.5x, B 7-9.5x: **FAIL** | report (CENTER/BOWL/HAUL fail it at OFF, G6) |
| W2b | BOX underside ≤ 1.5 x block-court median (CENTER/BOWL/HAUL) | 2.9-3.0x (bar 10.0-10.2) | ~1.8x | R 2.2x, B 2.5x: FAIL | report |
| **I1** | BOX underside ≤ **0.85 x OFF** | 19.5-20.4 | 0.59x (12.0) | R **0.74x** (pass), B **0.84x** (coin flip) | **ship bar** |
| **I3** | BOX block underside ≤ **0.70 x OFF** | 8.4 | 0.42x | 0.56x (pass) | **ship bar** (mechanism) |
| I4 | R only: ceiling underside ≤ 0.90 x OFF and R underside ≤ 0.92 x B | 6.9 | 0.5x | 0.72x / 0.89x | R-over-B bar |
| I2 | BOX stuck excluding the kickoff hold ≤ 1.05 x OFF | ~12.2 | ~0.75x | 0.87-0.92x | guardrail (not worse) |

**WK-236 note (2026-11-21, gameplay-programmer; no pass line changed, the director rules before data).** The batch stuck counter
(`round_stats.motion_health.stuck_episodes`, which this rig reads) has **no kickoff-hold term**. PartyMatch resets it on GO and
snapshots it on STAGE_END entry, so frozen frames never reach it. On the WK-164b OFF raw data, every counted episode matches a
COMBAT-sampled `stuck_starts` edge (2346/2346 `bot`, 0 stage mismatches, earliest at 0.91 s after GO). The ~4.8 / CPU-min "kickoff
hold" in G5 / §6.1 came from the WK-93 MatchRecorder event stream. That stream logged edges for frozen goats in every state:
`WK-164_box_off` has 63 stuck events, 14 in COUNTDOWN and 15 in the STAGE_END goal freeze. Its 34 COMBAT events / 2.00 COMBAT CPU-min
= **17.0**, which is the batch's 16.97, so the "x0.71 batch scale" was the locked edges plus a wall-time denominator. G5's other
classes also include the 15 goal-freeze edges, so re-derive them on COMBAT-only events before quoting them. **Corrected OFF values:**
I2 OFF = BOX total stuck = **16.03** (WK-164b OFF; A0 16.97, A0r 15.34), not ~12.2. The "excluding the kickoff hold" qualifier is a
no-op on the counter. §6.1 "stuck: kickoff hold" = **0** in the batch metric. W1 is unchanged (BOX 16.03 / other-7 median 8.34 = 1.92x).
§6.4's "kickoff-hold vs live" split of `stuck_starts` will read 0 kickoff-hold by construction (WK164Rec samples COMBAT only).
MatchRecorder now logs these edges as `stuck_locked`. Audit: `python -I tools/wk236_stuck_audit.py batch|rec ...`.

**Guardrails (each arm vs OFF, BOX, pooled over seeds):**
- Goals/min `bot` and `hum`: -10 / +15 %.
- Rally median `bot` and `hum`: ≥ OFF - 0.5 s, ≤ OFF + 3 s. BOX is already at the bottom of the 8-20 s band.
- Kickoff goals under HEAD's gate rule (whatever WK-201c ships): G1 share ≤ OFF + 5 pts, F ≤ OFF + 3 pts (report Wilson CIs).
- CPU own-goal share `bot` ≤ OFF + 5 pts; `hum` Wilson upper ≤ OFF + 3 pts (the WK-164b form).
- Slot over blocks: stuck starts with the goat centre above the block top and within block x ± r ≤ OFF ceiling-press rate + 0.5 / CPU-min.
- PressureNets: 2 mouths mapped (no WK-116 warning), leak_ticks 0, squash_ticks ≤ OFF.
- Court reads like its card: 1080p kickoff + rally stills paired with the card (WK-233a format), blocks drawn as the cushion (not rail),
  ceiling bar visible beside the score chip; art-director / ui-ux nod. One WK-93 recording of the shipping arm's BOX bot match viewed
  (watch the block slot and the mouth tunnel).
- 0 SCRIPT ERRORs, every run complete, court-file md5 per arm in every run's meta.

### 6.3 Decision rule (proposed; the director to confirm before any data)
- **Ship R** (apply §4 R to `levels/sports/the_box.json`, only after WK-201c and WK-109b are done) if R passes I1, I3, I4 and every
  guardrail. Otherwise **ship B** if B passes I1, I3 and every guardrail. Otherwise no edit, and the BOX stays as it is.
- W1 / W2 / W2b never decide a ship. **Ruling requested before data:** retire WK-218's "within 1.5x of the other courts' median" accept for
  BOX (it fails its own controls, G6, and the residual is court density = identity + keeper tunnel + kickoff-hold count, G4/G5), and close
  WK-218 / WK-218b on I1 + I3 + the guardrails. If the accept is kept, WK-218b is pre-declared **unreachable by any card-faithful geometry**
  (best cases ~1.7x / ~4.5x). Only a resize could pass, and that kills the SMALL court.

### 6.4 Measurement plan
- **When:** after WK-201c's and WK-109b's A/Bs and rulings commit. That clears the freeze, and the OFF arm then runs the final gate /
  power-shot code. This is headless #6 in the queue.
- **Rig:** the WK-164b harness (`tools/out/wk/wk164b/harness`: WK164Boot.tscn + WK164Rec.gd + HumanSim3), headless, `--fixed-fps 120`,
  240 s, `tune_sports_goal_target=999`, 2 lanes, every `GB_` env arm unset (shipped knobs), arms interleaved per seed.
- **Build:** HEAD at launch via temporary index + `git commit-tree` + `git archive`, hash-verified scratch copy. B and R are **scratch court
  files inside the copy** (`scratch_test/wk218b_box_B.json`, `scratch_test/wk218b_box_R.json` = HEAD's the_box.json + the §4 diff, md5
  logged). They run via `arena=res://scratch_test/...` (SportsMode accepts a direct res:// path). Every arm runs byte-identical code, and the
  repo file is untouched until the ruling. The stats script maps both paths to `box_B` / `box_R`.
- **Seeds (fresh):** 161-168. Before launch, grep every `jobs*.txt` under `tools/out/wk/` for collisions.
- **Jobs (62):** `bot` BOX x {OFF, B, R} x 161-168 = 24; `bot` other 7 courts x 161-162 = 14 (OFF only; they don't change, and they
  supply the W1/W2 medians for every arm); `hum` BOX x {OFF, B, R} x 161-168 = 24.
- **n:** 128 CPU-min per BOX arm in `bot` (WK-164 had 16). The A0 vs A0r spread at 16 CPU-min was 10 % stuck / 0.2 % underside, so
  expect about ±3 % / ±2 % here. That gives about 170 `bot` + about 240 `hum` goals per arm for the G1 / own-goal guardrails.
- **Smoke (seed 7, 60 s, not counted):** court md5 in meta; kickoff ball and slots at the §4 positions; 2 PressureNets mouths; one
  rendered still per arm (cushion-art blocks).
- **Rig additions (report only):** per-surface underside split by contact height, reusing WK-164's `diag_an.py` classifier with the
  new block / ceiling y; stuck starts split into kickoff-hold (before the stage's GO) and live play; recover-path share for BOX (a mechanism
  check, since R moves the ceiling relative to nothing the bot reads, recover share should stay at OFF ±3 pts).

### 6.5 Pre-data check on the no-gate HEAD (2026-11-22, gameplay-programmer; NO batch data exists) - STOPPED before data
**Build and rig (ready, not run).** Build f854568 (`git archive`, 487 src/scenes/levels blobs hash-verified; `sports_kickoff_rule` 0 since
7f3ba42, so no gate node is built). Courts: OFF = HEAD `levels/sports/the_box.json` md5 c99814680b29ba49e3e762aa9947bf11; B =
`scratch_test/wk218b_box_B.json` 47d98afdc0896ecfaf73347a006211d3; R = `scratch_test/wk218b_box_R.json` c2d3da1e09498962ecb834f029085193
(HEAD's file + the §4 diff, written by `harness/mkcourts.py`). Harness `tools/out/wk/WK-218b_data/harness` = the WK-205b / WK-164b rig plus
the court md5, ball and slots at GO, and PressureNets QA per stage. Jobs `harness/jobs_main.txt` (62, seeds 161-168, no collision in any
`jobs*.txt`). **Smoke** (seed 7, 60 s, 3 arms x bot / hum, not counted): 6/6 complete, 0 SCRIPT ERROR, 0 WK-116 warnings, md5 per arm in
meta, ball at GO (1000,380) OFF / (1000,600) B and R, 2v2 slots (449,283/477) OFF / (449,503/697) B and R (mirrored), 2 mouths, leak 0,
squash 0. Rendered stills per arm are NOT taken (three rendered agents were running; concurrency cap).

**(a) Frozen values measured on gated builds.** §1's table (WK-164 A0 / A0r, WK-164b OFF), the 201a G1 / F / goals/min / rally numbers,
§6.1's OFF column, §6.2's "OFF today" column, and the WK-236 note's I2 OFF 16.03 and W1 1.92x were all measured with
`sports_kickoff_rule` 1. Restatement (no line moves): every ship bar and guardrail reads **this batch's OFF arm** (same build, rule 0). The
gated numbers are context only. W1 / W2 / W2b (report only) read this batch's other-7 medians. A pre-data **OFF pilot** (4 bot + 4 hum
runs, seeds 2181-2184, never pooled into the batch; `tools/out/wk/WK-218b_data/pilot`) shows what rule 0 changes on BOX:
| BOX OFF | gated pool (WK-109b a0/a0r + WK-230 off) | rule-0 pilot |
|---|---|---|
| bot underside / stuck per CPU-min | 19.19 / 16.33 | 19.63 / 16.14 (block 8.28, ceiling 5.13, post bars 6.22) |
| bot goals/min, rally median | 5.21, 8.80 s | 6.12, 6.60 s |
| hum goals/min, rally median | 7.37, 6.51 s | 10.31, **4.09 s** |
| goals within 4 s of GO, bot / hum | 5.8 / 10.0 % | **22.4 / 49.1 %** |
| CPU own goals bot / hum | 21.3 % / 2.4 % | 15.3 % / 3.6 % |
| PressureNets | - | 2 mouths every stage, leak 0, squash 0 |
| ceiling-press stuck starts (centre y < ceiling underside + 77.5) | - | 0.02 / CPU-min, so the slot guard line is 0.52 / CPU-min |
The geometry terms that I1 / I3 / I4 / I2 measure do not move with the gate. The kickoff-driven numbers (goals/min, rally, kickoff goals)
move a lot.

**(b) G1 and F are undefined as frozen.** Both count from the gate open (`kickoff_stats().gates_open_t`), which stays -1 in every stage on
HEAD. A proposed port, for the director to rule: open = GO (ball clock 0). G1 becomes goals with `ball_t` < 4.0 s (WK-131's rule-0
kickoff-goal measure), and F becomes a goal with no touch since GO. F is 0 in every pilot run (0/263), so it carries no information.
Separately, the owner ruled on 2026-11-22 that instant kickoff goals are wanted. Whether a rise in kickoff goals is a harm at all is a
director call. Note that B and R put the ball at mouth height.

**(c) Chance-fail at the planned n** (8 BOX runs per arm per seat type, OFF and X drawn independently with replacement, 4000 resamples;
`harness/wk218b_chancefail.py`, output `pilot/chancefail.txt`). Null arm = no effect, so a guardrail's P(fail) is its false-alarm rate. The
pilot has only 4 runs per seat type, so its spread is under-sampled.
| Bar (as frozen) | Kind | gated pool (30 bot / 21 hum runs) | rule-0 pilot (4 / 4) |
|---|---|---|---|
| goals/min bot -10 / +15 % | guardrail | 0.180 | 0.010 |
| goals/min hum -10 / +15 % | guardrail | 0.008 | 0.004 |
| rally median bot >= OFF - 0.5 s, <= OFF + 3 s | guardrail | **0.311** | 0.129 |
| rally median hum, same | guardrail | 0.109 | 0.185 |
| CPU own bot <= OFF + 5 pts | guardrail | 0.114 | 0.119 |
| **CPU own hum Wilson upper <= OFF + 3 pts** | guardrail | **0.468** | **0.368** |
| I2 stuck bot <= 1.05 OFF | guardrail | 0.039 | 0.096 |
| kickoff goals (< 4 s, port (b)) bot / hum <= OFF + 5 pts | guardrail | n/a (gated) | 0.154 / 0.096 |
| free goals (port (b)) <= OFF + 3 pts | guardrail | 0 | 0 |
| any guardrail above (per arm) | - | 0.784 | 0.629 |
| I1 underside <= 0.85 OFF | ship | null pass 0.000; P(fail) at B's 0.84x = **0.32** (the §6.2 coin flip), at R's 0.74x = 0.000 | - |
| I3 block underside <= 0.70 OFF | ship | - | null pass 0.000; P(fail) at 0.56x 0.000, at 0.65x 0.039 |
| I4 R ceiling <= 0.90 OFF / R underside <= 0.92 B | R-over-B | - / at R .74 + B .84: 0.045 | at 0.72x 0.000 / - |
**Two frozen guardrails exceed the 0.25 null-arm limit.** (1) The hum CPU own-goal Wilson form: with about 240-330 hum goals at a 2.4-3.6 %
own share, the Wilson half-width alone is about 2.5-3 pts, so an unchanged arm sits on the line. That is the WK-164b form without its
n >= 400 and its pooled prior. (2) The bot rally-median lower edge: the null p5 of the median difference is -1.7 s on the gated pool. None
of the ship bars is affected. **Per the pre-data rule the batch is not run.** The director rules first.

**Candidate restatement (a proposal, NOT adopted).** WK-109b form: each guardrail's false alarm <= 0.05, power >= 0.8 at a stated harm
(`harness/wk218b_restate.py`, output `pilot/restate.txt`):
| Candidate | False alarm gated / pilot | Power at harm (gated / pilot) |
|---|---|---|
| goals/min bot -15 / +20 % | 0.048 / 0.000 | 0.91 / 0.98 at x0.75 |
| goals/min hum -10 / +15 % (as frozen) | 0.011 / 0.006 | 0.96 / 0.98 at x0.82 |
| rally median bot >= OFF - 2.0 s, <= OFF + 3 s | 0.020 / 0.001 | 0.83 / 0.96 at -3 s |
| rally median hum >= OFF - 0.9 s, <= OFF + 3 s | 0.013 / 0.059 | 0.94 / 0.85 at -1.5 s |
| CPU own bot <= OFF + 8 pts | 0.030 / 0.028 | 0.79 / 0.79 at +12 pts |
| CPU own hum, point share <= OFF + 2.6 pts | 0.023 / 0.003 | 0.89 / 0.94 at +5 pts |
| I2 stuck <= 1.05 OFF (as frozen) | 0.040 / 0.112 | 0.95 / 0.89 at x1.10 |
| combined (any of the above) | 0.166 / 0.185 | - |
Still open for the director: the kickoff-goal guardrail (keep it on port (b), report only, or drop it under the owner ruling; its null
false alarm on the pilot is 0.10-0.15 at +5 pts), the combined false alarm of 0.17-0.19 against WK-109b's 0.15, and whether B (I1 P(fail)
0.32 at its own prediction) is worth its 24 jobs.

### 6.6 Final pre-registration under the director's rulings (DECISIONS bf2100a; 2026-11-22, before any batch data)
**Rulings applied.** (1) Every bar reads this batch's own OFF arm. (2) Kickoff goals (G1 = goals with `ball_t` < 4.0 s from GO) and free
goals (F = no touch since GO) are **report only**, because the owner wants instant kickoff goals. (3) The guardrails follow the WK-109b rule:
each false alarm <= 0.05, power >= 0.8 at its stated harm, combined <= 0.15. n is raised until that holds, capped at 16.

**n = 16 runs per arm per seat type** (seeds **161-176**, none in any `jobs*.txt`). Combined false alarm by n, gated pool / rule-0 pilot
(`pilot/restate_n.txt`): n 8 0.168 / 0.190; n 10 0.098 / 0.117; n 12 0.059 / 0.086; n 14 0.032 / 0.070; n 16 0.019 / 0.050. n 10
already meets the combined line. I2's own false alarm on the pilot pool stays above 0.05 until 16 (0.111 / 0.088 / 0.061 / 0.052 / 0.040),
so **16 is the smallest n that meets every part of the rule on both pools**. The pilot pool is only 4 runs per seat type.
**Jobs (110):** BOX x {OFF, B, R} x {`bot`, `hum`} x 161-176 = 96, arms interleaved per seat; plus `bot` other 7 courts x 161-162 = 14
(OFF, report-only W1 / W2 / W2b medians). `harness/jobs_main.txt`, 2 lanes.
**Build rebuilt** from HEAD **65e1858** (`buildh/`, 487 blobs verified). `git log f854568..HEAD -- src/` changed SportsMode, InputBot and
Tuning (WK-230b v2 behind its OFF switch, WK-247, WK-241i). `sports_kickoff_rule` 0, `wk230b_settled_strike` false,
`wk205_chaser_crosses` false. Court md5s are unchanged (OFF c998..., B 47d9..., R c2d3...). The smoke is re-run on this build (`smoke2/`).
The pilot ran on f854568 and is used only for these chance-fail numbers.

**Bars and chance-fail at n = 16** (4000 / 3000 resamples; `pilot/chancefail_n16.txt`, `pilot/restate_n.txt`; scorer `harness/wk218b_stats.py`):
| # | Bar | Kind | Line | Null false alarm gated / pilot | Power or P(fail) at prediction |
|---|---|---|---|---|---|
| I1 | BOX underside `bot` (motion_health) | ship | <= 0.85 x OFF | P(pass) 0.000 | P(fail) R 0.74x 0.000; B 0.84x **0.262** |
| I3 | block underside `bot` (CPU underside contacts within 20 px of the arm's block underside, x 690-830 / 1170-1310) | ship | <= 0.70 x OFF | P(pass) 0.000 (pilot) | P(fail) at 0.56x 0.000, at 0.65x 0.005 |
| I4a | R ceiling underside `bot` (within 20 px of the arm's ceiling underside, x 280-1720) | R-over-B | <= 0.90 x OFF | P(pass) 0.000 (pilot) | P(fail) at 0.72x 0.000 |
| I4b | R underside `bot` | R-over-B | <= 0.92 x B | P(pass) 0.000 | P(fail) at R .74 / B .84 0.009 |
| I2 | stuck `bot` (motion_health) | guard | <= 1.05 x OFF | 0.006 / 0.040 | 0.99 / 0.96 at x1.10 |
| G-a | goals/min `bot` | guard | -15 / +20 % | 0.006 / 0.000 | 0.96 / 1.00 at x0.75 |
| G-b | goals/min `hum` | guard | -10 / +15 % | 0.000 / 0.000 | 0.99 / 1.00 at x0.82 |
| G-c | rally median `bot` | guard | >= OFF - 2.0 s, <= OFF + 3 s | 0.002 / 0.000 | 0.91 / 0.99 at -3 s |
| G-d | rally median `hum` | guard | >= OFF - 0.9 s, <= OFF + 3 s | 0.002 / 0.009 | 0.98 / 0.93 at -1.5 s |
| G-e | CPU own goals `bot` (share of goals) | guard | <= OFF + 8 pts | 0.003 / 0.002 | 0.88 / 0.88 at +12 pts |
| G-f | CPU own goals `hum` (plain share) | guard | <= OFF + 2.6 pts | 0.002 / 0.000 | 0.97 / 0.98 at +5 pts |
| | combined G-a..G-f + I2 | | <= 0.15 | **0.019 / 0.050** | |
| G-g | slot over the blocks: `bot` stuck starts with the goat centre above the arm's block top and inside block x +- 47.5 | guard | <= OFF ceiling-press rate (centre y < ceiling underside + 77.5) + 0.5 / CPU-min | no null (different regions); pilot OFF ceiling press 0.02, so the line is about 0.52 | - |
| G-h | PressureNets | guard | 2 mouths every stage, no `WK-116:` warning, leak 0, squash <= OFF (pilot OFF squash 0) | deterministic | - |
| E | 110 / 110 complete, 0 SCRIPT ERROR, court md5 per arm in every run | guard | exact | - | - |
| rep | kickoff goals < 4 s (Wilson CI), free goals, W1 / W2 / W2b, per-surface underside (post bars), recover share, `hum` stuck / underside | report | - | - | - |
**Decision rule (§6.3, unchanged):** ship R if R passes I1, I3, I4a, I4b and every guardrail; otherwise ship B if B passes I1, I3 and every
guardrail; otherwise no edit. The director rules. The repo's `the_box.json` is not edited by this batch. The rendered stills per arm and the
WK-93 recording of the shipping arm follow on a port the director assigns.

## 7. Results (2026-11-22, gameplay-programmer; bars as frozen in §6.2 / §6.6, scored by `harness/wk218b_stats.py`)
**Run.** 110 / 110 runs complete, all exit 0, 0 SCRIPT ERROR, 0 `WK-116:` warnings, one court md5 per arm in every run. Build 65e1858
(committed HEAD, `git archive`), seeds 161-176, 2 lanes, 18:35-20:39. Data: `tools/out/wk/WK-218b_data/raw`, `summary.json`,
`stats_output.txt`. **By the §6.3 rule, neither arm ships, and `levels/sports/the_box.json` stays as it is.**

| Bar | Line | OFF | B | B pass? | R | R pass? |
|---|---|---|---|---|---|---|
| **I1** BOX underside `bot` / CPU-min | <= 0.85 x OFF = 15.76 | 18.54 | 16.93 (0.913x) | **FAIL** | 16.30 (0.879x) | **FAIL** |
| **I3** block underside `bot` | <= 0.70 x OFF = 5.36 | 7.66 | 5.04 (0.658x) | pass | 6.06 (0.791x) | **FAIL** |
| I4a R ceiling underside `bot` | <= 0.90 x OFF = 4.35 | 4.84 | (4.10, 0.85x) | - | 3.30 (0.68x) | pass |
| I4b R underside <= 0.92 x B | <= 15.58 | - | 16.93 | - | 16.30 (0.963x B) | **FAIL** |
| I2 stuck `bot` | <= 1.05 x OFF = 16.79 | 15.99 | 16.41 | pass | 15.88 | pass |
| goals/min `bot` | 6.03-8.51 | 7.094 | 6.516 (-8.1 %) | pass | 6.281 (-11.5 %) | pass |
| goals/min `hum` | 10.25-13.10 | 11.390 | 10.515 (-7.7 %) | pass | 9.953 (**-12.6 %**) | **FAIL** |
| rally median `bot` | 3.90-8.90 s | 5.90 | 6.74 | pass | 6.91 | pass |
| rally median `hum` | 2.83-6.73 s | 3.73 | 3.90 | pass | 4.36 | pass |
| CPU own goals `bot` | <= OFF + 8 = 24.08 % | 73/454 = 16.08 % | 76/417 = 18.23 % | pass | 85/402 = 21.14 % | pass |
| CPU own goals `hum` | <= OFF + 2.6 = 5.21 % | 19/729 = 2.61 % | 17/673 = 2.53 % | pass | 16/637 = 2.51 % | pass |
| slot over the blocks, stuck starts `bot` / CPU-min | <= OFF ceiling press 0.023 + 0.5 = 0.523 | - | 0.074 | pass | 0.082 | pass |
| PressureNets (mouths / warnings / leak / squash) | 2 / 0 / 0 / <= 0 | 2 / 0 / 0 / 0 | 2 / 0 / 0 / 0 | pass | 2 / 0 / 0 / 0 | pass |
| E (complete, errors, md5) | exact | ok | ok | pass | ok | pass |
| **Verdict** | | | ship bars FAIL (I1), guardrails pass | **no ship** | ship bars FAIL (I1, I3, I4b), guardrail FAIL (hum goals/min) | **no ship** |

**Report only.**
- **Per-surface CPU underside `bot` / CPU-min (block / ceiling / post bars / total):** OFF 7.66 / 4.84 / 5.99 / 18.54. B 5.04 / 4.10 /
  **7.64** / 16.93. R 6.06 / 3.30 / **6.86** / 16.30. The three classes cover 99 % of events in every arm. The block term fell less than
  predicted (B -34 %, R -21 %, against -44 %). The ceiling fell as predicted in R (-32 %). The **post-bar term rose** (B +28 %, R +15 %),
  and that ate most of the gain. The open mouth lane (§4) brings play to the upper post ends at y 470. R's block term is higher than B's
  even though the blocks are identical. My hypothesis, not tested: R's 250 px slot over the blocks keeps more goats circulating around
  them.
- **Kickoff goals (< 4 s from GO, Wilson 95 %):** `bot` OFF 151/454 = 33.3 % [29.1, 37.7], B 26.9 % [22.8, 31.3], R 27.4 % [23.2, 31.9].
  `hum` OFF 52.3 % [48.6, 55.9], B 51.7 %, R 46.0 % [42.2, 49.9]. Free goals: 0 in every arm.
- **W1 / W2 / W2b** (other-7 medians: stuck 9.06, underside 2.75; block courts 7.19): OFF 1.76x / 6.74x / 2.58x, B 1.81x / 6.16x / 2.36x,
  R 1.75x / 5.93x / 2.27x.
- **`hum` CPU stuck / underside per CPU-min:** OFF 16.36 / 20.25, B 17.66 / 17.63, R 18.16 / 18.41. **Recover-path share `bot`:** OFF 42.8 %,
  B 43.2 %, R 41.7 % (within ±3 pts).
- **No-gate HEAD vs the gated §1 numbers:** BOX underside and stuck are where they were (18.5 / 16.0). Goals/min is up (7.1 `bot`,
  11.4 `hum`) and rallies are short (`bot` median 5.9 s, `hum` 3.7 s).

**Not done:** the rendered stills per arm and the WK-93 recording. Neither arm ships, so the recording has no shipping arm to film. The
stills wait for a port from the director. A next step, if wanted, is a designer call, not a re-run: the block lever works (B -34 %), but
opening the mouth lane moves contacts to the post ends. Any v2 has to treat the upper post ends (y 470) together with the blocks.

## Follow-ups for the producer to file (not part of this item)
- **Lane B:** `BOT_CEILING_CLEAR` / `SUPPORT_COURT_MARGIN` clamp from `runner.bounds`, not from the ceiling surface. On every Rocketball
  court the clamp line (bounds.top + 170) lies at or inside the ceiling slab (BOX: at the underside; CENTER/BOWL/hazards: 40 px into it),
  so a target held on that line presses the goat into the ceiling. That is a code candidate for the ceiling term on all courts.
- **Lane B:** keeper holds inside the mouth tunnel (posts term, about 3 stuck / CPU-min of BOX's excess; WK-164 keeper 21.9 vs 11.6
  stuck/min in state).
- **Rig:** the motion-health stuck counter counts goats frozen in kickoff slots during COUNTDOWN. It scales with goals/min, so it inflates
  the fastest-scoring court. Report it apart in every sports batch.
