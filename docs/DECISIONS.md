# Decision Log

One line per significant/irreversible decision. Newest first.

- **2026-12-08** DISK-1 (owner ask: "why is this project over 55gb ... is something wrong with the processes?"): **the doc is the
  record, `tools/out` is scratch.** Closing an item deletes its tools/out media (post-commit + SessionStart hooks, json/md/txt kept;
  keepers <= 3 JPEGs in docs/evidence/<ITEM>/); bulk capture is JPEG; recorder frames are deleted after the sheets; 5 GB budget.
  **STATUS.md is a <= 150-line snapshot edited in place, not a per-commit log** (837-line log archived); **BACKLOG.md keeps open work
  only**: the producer runs tools/backlog_archive.py at each re-rank ([x]/[>] -> docs/archive/BACKLOG_closed.md, verbatim); long [~]
  items are condensed to a "Now:" line with the full history archived. Why: 56 GB on disk (24 GB of it evidence for closed items) and
  ~175k tokens of history read at every session start. PIPELINE §5, CLAUDE.md, tools/docs_budget.py.
- **2026-12-07** WK-256d-b RULED: NOT SHIPPED YET - HOLD (director; tools/out/wk/WK-256d_data/RESULTS.md, 104/104 jobs, 0 exclusions; PREREG
  amendment 1 = a pre-data one-token recorder parse fix). P1 PASS (wells first-wait > 15 s 48.3 -> 32.2 %, p 7e-6), P2 FAIL (S8 26.1 ->
  20.6 %, p 0.047 but ratio 0.787 > 0.75), P3 FAIL (close-out gate; B2 arms diverge early - non-deterministic sim), every guardrail
  PASS, T-FLAT/T-HANG PASS, GR4d FAIL as written (ON CPU mid-air hang 0.0106 s/stage BHB, 0.0262 MP vs <= 0.01; OFF 0.03-0.09). The
  table gives NO ROW. QA's diagnosis that the residue is a near-empty-fuel boost stall (not the drift hang) rests on 1 of 4 episodes, so
  reading GR4d as passed would be post-hoc - refused. Path, set now (prospective): fix the stall as WK-278 (it occurs in both arms); then
  a fresh-seed GR4d recheck on the A2 wells (ON arm, same bar <= 0.01 s/stage, seeds from 25851 after a grep) + GR7 rendered recordings +
  GR8 Trials g6. All pass -> row R3: WK-256d ships ON as the Pillar 2 / FEEL §1 defect fix only; WK-256 waits go back to the designer.
  Any fail -> back to the designer. Side-edge share of stage-ending KOs 11.7 -> 30.0 % (the wells now kill sideways). WK-270's A/B waits
  on this outcome (drift pinned).
- **2026-12-07** WK-263 v2 RULED (designer, director accepts; spec '§ v2' V1-V10; all prospective, before any v2 data). F3 was mis-aimed
  (any seen prize is nearer the fight; CPUs don't chase bubbles) -> report R8; replaced by F2b (next-visible-spot predictability vs today,
  paired) + F3' (gift share: nearest goat <= 250 px with no rival able to reach first, vs today's visible spots). E5 'never the last
  point' + the 3 s relax dropped (it forced strict alternation and caused 136/143 long holds); uniform pick over visible empty spots.
  P2 split: P2a total off-frame <= 0.5x OFF (kept) + P2b dead time (off-frame, no goat within 700 px, countdown included) <= 5 % - the
  old absolute 5 % on total off-frame is retired, stated as a loosening; offframe_expire_s 4.0 -> 2.0. foundry_smelter's WK-263 spawner
  removed; the golden-drop hammer-sweep cause predates WK-263 (WK-226b whole-sweep check never shipped) -> its own item WK-276. v2 Step 0
  at 3P AND 4P (seed 151), lane rule per V-section, A/B seeds 161-167, guardrails each <= 0.05, set ~0.08. Rebuild needed.
- **2026-12-07** WK-263 NOT SHIPPED (A/B vs frozen PREREG_263.json; tools/out/wk/WK-263_data/RESULTS.md; 164/164 runs, 0 exclusions,
  n 1,465 ON main picks). The purpose bars pass: P1a 0/1,465 off-frame picks, P1b 98.4 % seen (OFF 62.6 %), F1, G5 (seen supply 1.94x
  OFF on narrow-frame arenas), S1, F2 share, G1-G3. Fails: P2 (7.2 % live time off-frame vs <= 5 %; ~3.3 pts of it is the 4 s retirement
  countdown), S2 (9.8 % of beats held >= 3 s vs 5 %), F2 relaxed (9.3 % vs 5 %; islands_void + pinball_pit at 3P - Step 0 surveyed 4P
  only), F3 (+7.5 pts vs +5; prizes now spawn nearer the fight), G4 (4/104 golden drops in a hazard sweep, all foundry_smelter). Every
  alternative reading gives the same verdict. Decision table: 'F2 or F3 fails' -> designer picks per-spot cooldown vs wider eligible
  set; P2/S2 -> re-tune row; G4 -> remove foundry_smelter's WK-263 spawner. Switch stays OFF (b0ca150). Back to the game-designer for a
  v2 spec with fresh bars/seeds (3P in the lane survey). CD13-02 (off-frame power-ups) stays open under WK-263.
- **2026-12-07** WK-256d-b PREREG FROZEN (QA; tools/out/wk/WK-256d_data/PREREG_256d.txt md5 f06086c2): every guardrail chance-fail < 0.05, set
  0.048, P2 power 0.943 at 25 -> 15 %, no widening or seed additions; build pinned at e0c677f (WK-256d + WK-270; HEAD's later WK-275 is
  draw-only). Director notes, no bar change: GR4b (well-pinned) has 0.158 power at its stated harm because its base is ~0 (2/270 stages)
  - it stays as written and reads as a monitor; the mid-air pinning risk is covered by T-HANG / GR4d. Chance/power figures are planning
  estimates from pre-WK-270 baselines. GO after the WK-263 A/B finishes.
- **2026-12-07** WK-270 BUILT OFF b1d78a1 + BATCH SEQUENCING RULED (director). wr_bumper_floor_rearm (brawl only; WK-135 tier rules on
  FLOOR-class bumpers) drops every bumper-floor rest income to 10-12/s (bar <= 17.2) incl. the MOON PIT sandwich (42 -> 12), trampolines
  and Trials/Sports unchanged, no level change needed. Known cost: ceiling-capped / oblique arcs only pay via the valve on current drift;
  with WK-256d ON every real arc pays. Sequencing (pre-data; the WK-256d-b PREREG isn't frozen): WK-256d-b runs with GB_WK270=1 as a
  fixed background in BOTH arms (the confirmed pump would otherwise contaminate ON, which routes dry goats to the cores); then WK-270's
  own A/B (its proposed design: SCRAPWORKS + MAYHEM, 6 fresh seeds/arm, human starved share delta <= +3 pp primary, guards as proposed)
  runs with drift pinned to WK-256d-b's outcome. If WK-270 then fails, WK-256d's ON decision is re-read on that basis before shipping.
- **2026-12-07** WK-256d CD FEEL LOOK = SHIP-ON (4ba7f09, docs/audit/2026-12-07_wk256d_cd_feel.md): ON plays like 'a well is a floor in the
  sky'; OFF's hang and straight-line slide past the pull read as wrong; fuelled steering identical; sideways KOs 9 -> 16, hangs 32/48 ->
  0/48; flat arena unchanged. The radial-stick variant is rejected (it brings the hang back). Goes to the WK-256d-b batch as specced,
  gated on: WK-270 rearm landing first (ON routes every dry goat through the overpaying bumper core), and before ON reaches players the
  BHB core art fix WK-275 (swirl drawn to 2.2x the collider, so a resting goat reads as inside the black hole).
- **2026-12-07** WK-112 CLOSED - HAMMER YARD leaves the sports court list (pre-committed rule, no third test). R2 (swing-only lethal
  hammer + cocked kickoff, H1 timing; 590b4f9, flags off) on seeds 11211-11212 pooled: B1 PASS (4.0/5.9 %), B3 PASS, KO rate 23.5 -> 9.7/min,
  but B4 FAIL (1 short point after a hammer KO), B5 FAIL (median 7.45 s vs 8), B6 FAIL (27.3 % rival-credited vs 30). Removal b4a1a63
  (JSON only, level file kept); sports now 6 courts; SCRAPHEAP re-entry test off. R2 was close on the rally bars -> WK-274 (P3 redesign)
  keeps the R2 code as the starting point.
- **2026-12-07** WK-112 LADDER-EXHAUSTED RULING (designer, director accepts; spec '§ Ladder exhausted ruling'). Order: (1) THE SCRAPHEAP
  leaves the sports court list now (JSON only, level file kept; failed B4 - hazard KOs deciding short points - in all 7 measured states);
  (2) WK-273 fairness: the hammer's phase shifts by half a period on alternate kickoffs (exact mirror in position + velocity; brawl
  byte-identical), acceptance M1-M4 (M4 = 2 rendered matches, fresh seeds from 11209, each team 35-65 % of hazard KOs, no team > 75 % of
  KOs before GO+0.8 s) - also the new HAMMER YARD baseline; (3) R2, HAMMER YARD's one new hammer test: kills only while swinging (head
  >= 200 px/s), bumper while parked, visible lethal/safe state, holds through the countdown, H1 timing; R2 fails any bar -> HAMMER YARD
  leaves the court list too (no third test); (4) SCRAPHEAP re-entry test only if R2 ships. Bar housekeeping (prospective, no verdict
  rescued): B2 reported not scored (it is B1's mean restated), B4 restated stricter to its purpose (0 short points after a hazard KO or a
  hazard hit on the ball); each test state = 2 fresh-seed matches pooled. Lethality bar 14 KO/min unchanged.
- **2026-12-07** WK-112 LADDER EXHAUSTED on both courts (level-designer; tools/out/wk/WK-112/LADDER.md; fresh seeds 11201-11208, scorer
  md5 unchanged). THE SCRAPHEAP: 6 cumulative rungs, best 4/6 bars failed; the hammer alone is ~21.5 KO/min vs the 14/min whole-court
  bar. HAMMER YARD: H1 (period 4.5 -> 7.2) failed B1/B2/B4, H2 failed B1/B2/B3. Both courts stay AS SHIPPED (edits reverted) and go
  back to the designer. New finding filed as WK-273 (P2 fairness): the hammer's clock reads 1.45 s at every GO, so every kickoff starts
  with the hammer on the BLUE side - all 15 KOs before GO+0.8 s were BLUE's upper-slot goat; BLUE took more KOs in all 3 HAMMER YARD
  matches. A lever off the ladder (hammer phase key / a kickoff pose mirrored per point) is the designer's call.
- **2026-12-07** WK-256c QA ANSWERS RULED (director; tools/out/wk/WK-256c_data/ANSWERS.md, existing data + one eval). (a) WK-257 MEADOW:
  M1-M3 select the pre-set branch 'Neither' (format-normal: early credited first deaths + normal stages, no arena >= 40 % of long
  stages) -> DEFERRED to the WK-190 gate review; no lever. (b) WK-270 DEFECT CONFIRMED: every bumper floor pays above the 28.6/s boost
  drain at rest (30.8-41.4/s; trampolines 14-17/s, fine) -> build the pre-decided wr_bumper_floor_rearm (switch, A/B); its verification
  must include the MOON PIT top 'sandwich' (platform underside -> core, 40.7/s). (c) WK-256d: flat W3 p90 4.1-6.8 s vs wells 12-16 s
  confirms a well-specific stall; sideways smashes kill within 3 s 33.8 % in wells vs 55.1 % flat (p 3e-7). The single-arena rig is a
  valid mechanism rig (only arena order differs). (d) Before the WK-256d-b PREREG freeze the designer must re-set GR5' (74 % false-fail
  at planned n) and P2 (22.6 % chance-pass) - pre-data, no ON data exists - and add victim_pos to the smash record.
- **2026-12-07** WK-256c / WK-257 / WK-270 / WK-190 G-1 RULED (designer, director accepts; docs/specs/wk256c_waits_rediagnosis_2026-12-07.md §5).
  (1) MAYHEM's long waits are the gravity wells in every phase (3-alive p90 14.5-20 s; 62-86 % of long waits in 3 samples; non-well
  remainder 3.1-4.4 %). Cause: the world-x air brake (1300 px/s^2) beats every well's pull (850-1100), so wells are non-lethal sideways
  and an idle goat can hang in mid-air - a Pillar 2 / FEEL §1 defect. Lever WK-256d: air drift in the local-gravity frame
  (Tuning drift_local_frame), flat arenas byte-identical; decided by WK-256d-b (rig A2 wells + cart_chaos control primary, MAYHEM
  circuit = gate, seeds 25801-25830, bars as specced); ships on the defect rows even if the waits gate misses; the g edits shelved to
  ladder step 2; the T-POGO bumper-tier change withdrawn. Because this touches movement feel (the product), a rendered feel check +
  CD look are required before ON regardless of the batch. (2) WK-257 real but diffuse (6.2/7.3/9.4 %); GRASSY EXPANSE lever withdrawn;
  QA decomposition M1-M3 picks the branch (opening deaths / pacing / format-normal). (3) WK-190 gate G-1, prospective only (n >= 150):
  'max <= 30 s' becomes P(wait > 30 s) <= 1.5 %; median/p90/> 15 s unchanged; no past verdict changes (MEADOW still fails p90 and
  > 15 s). (4) WK-270: trampoline core intended; bumper-floor kick-pogo checked by T-POGO2 (eval); if rest income > 28.6/s, ship
  wr_bumper_floor_rearm (invariant #15 for bumper floors) after its A/B.
- **2026-12-07** WK-256b RULED: WK-256 NOT SHIPPED; WK-257 REOPENED (director; tools/out/wk/WK-256_data/RESULTS.md, 66/66 jobs, 0
  exclusions, PREREG frozen pre-data). The table matches R5 (N1 fail by 0.54 pp) and R-NOISE (N2: BLACK HOLE BRAWL A tail median 7.74 s vs
  >= 12) at once; the overlap doesn't need resolving because no row reachable ships: P1 FAIL (BHB G 9.54 s vs <= 8), P4 FAIL (MAYHEM G p90
  13.16, > 15 s 7.2 %, two waits > 30), GR5 FAIL. Level JSONs stay as shipped. Findings that change the design premise: (1) the escape
  model omits the lateral air brake (1300 px/s^2, also while stunned) - Build G escapes 1/8 headings, so the 1600 rule only holds for
  straight-up launches; (2) the 18.6 s gravity-duel premise did not replicate on the single-arena rig (A 7.74 s) while MAYHEM's A arm is
  still outside the gate (p90 15.4, 10.5 % > 15 s). Back to the game-designer (WK-256c: re-diagnose with the D rows; no new build without
  a fresh spec). WK-257 falsifier FAILED on fresh seeds (MEADOW p90 14.4 vs 13.5, 9.4 % > 15 s vs 6.5, max 35.6 vs 30) -> reopened, but
  the pre-set GRASSY EXPANSE lever is off-target (GRASSY EXPANSE has 0 of the long waits; spread, worst arena 17 %) -> designer re-diagnoses
  before any lever. T-POGO fired: trampoline AND bumper gravity cores refuel a 0-fuel goat to 100 within ~2-6 s (shipped GRAVITY GAUNTLET
  and MOON PIT too) - a Pillar 2 refuel-perch question filed as WK-270.
- **2026-12-07** WK-112 QA RESULT RULED (director): THE SCRAPHEAP fails 5/6 bars (dead 13.9/20.6 %, 33 KO/min, median point 6.1 s,
  rival-credit 20 %, a <= 3 s point after a KO), HAMMER YARD 4/6 (dead 12.8/17.1 %, 31 KO/min, median 5.4 s, rival-credit 14 %); one
  match each, CD13 rig, scorer hashed pre-data and reproducing MINEFIELD. Both stay in the fix ladder (level JSON only). Ladder scope ruling:
  the spec's hammer rungs (period_s / dwell_frac) also apply to THE SCRAPHEAP, after its bomb rungs 1-2 (the hammer alone is 20.9 KO/min
  there; same object, same failure - a ladder extension, not a bar change). Bars unchanged. Each rung is re-measured on a FRESH HumanSim
  seed with the same scorer; a court that clears every bar closes; a court that exhausts its ladder goes back to the designer.
  Separate P2 bug (hazard re-KO on the respawn frame, 9/71 KOs) is being fixed first; it doesn't change any verdict.
- **2026-12-07** WK-266b CLOSED (director): 'mine beeps no longer dominate the mix' is judged on audible time, not event count. After
  0a1a623 the beep's share of sfx playing time is 8.8 % (was 24.8 %), self-overlap 0, capped 11 (from 603, all multi-mine coincidences).
  Event share stays ~41 % because it follows the designed 4->14 Hz cadence, which is not changed (the accelerating count IS the warning).
  Revisit only on owner listen feedback.
- **2026-12-07** WK-114 UNLOCK RULE RULED (director): HAMMER YARD + MINEFIELD open after 3 finished sports matches (any result, Rocketball
  or Dropshot; existing sports_matches counter) OR the old Brawl circuit clear, whichever first (f0373a0; sports_courts.json alternatives
  joined by '|'). 3 = one above THE BOWL's tier-2 gate (2), so tiers open in order; THE CRUSHER's 2-wins gate may open first for a winning
  player - accepted (wins gate rewards skill). Threshold stays in sports_courts.json, not Tuning.gd: court gates are level data alongside
  BOWL/CRUSHER/SCRAPHEAP's (one place to change). All sports unlocks now get the 'COURT UNLOCKED!' banner; courts opened on an existing
  save by this change open silently. Owner's save keeps all 11 courts.
- **2026-12-07** WK-112 NARROWED (designer, director accepts; docs/specs/wk112_sports_hazards_call_2026-12-07.md). Premise 'sports
  hazards should stun, not kill' is false: a sports KO is a 1.0 s demolition-style respawn with the KO boom; stun keeps a limp goat in the
  rally and removes the smash-into-a-mine payoff (CD13 MINEFIELD: 12/26 mine KOs rival-credited; court SHIP, median point 14.9 s). SP-10's
  '< 3 % dead' bar retired (MINEFIELD 3.9 % mean / 5.4 % worst, shipped; MINEFIELD frozen). Left: one rendered measure-first QA on THE
  SCRAPHEAP + HAMMER YARD against bars set now (dead mean <= 6 % / worst <= 8 %, <= 14 KO/min, <= 2/10 kickoffs with a KO before first
  touch, <= 1/10 points <= 3 s and none right after a KO, median point >= 8 s, >= 30 % rival-credited); a fail -> level-JSON fixes in the
  spec's order (no SportsMode change). WK-112 -> P3/S; WK-114 ships independently; CRUSHER own goals split out (geometry).
- **2026-12-07** WK-263 STEP 0 RULED (designer, director accepts; spec '§ Step 0 designer ruling (2026-12-07)' D1-D8). Pre-A/B, from
  rule-OFF survey data only (Step 0 is the instrument set up to inform the freeze). Smoke PASS (headless view/zoom within 0.02 %: view
  bars stay headless); P0 PASS (30.6 % of picks off-frame today). The README lane rule picked narrow-frame arenas (<= 1 spawner in view on
  82 % of beats) where F2 measures invisible variety: a lane problem, not a rule problem; no rebuild (b0ca150). New lane rule: >= 3
  spawners, >= 2 in view and clear of HUD cards on >= 60 % of beats, would-hold <= 15 %, top 4 by e_today_off -> foundry_cascade,
  crosswind_pillars, islands_void, pinball_pit (reserve press_and_mines); QA re-confirms the counts by script before the freeze (a failing
  arena is replaced by the next in rank). Prospective bar changes (no ON data exists): F2 most-picked per arena 3P+4P pooled (0.65 stays),
  F2 relaxed 3 % -> 5 %, F1 chance-fail column restated, set ~0.09-0.11 <= 0.15. New narrow-frame lane (old 4 arenas, 4P, seeds 141-143,
  both arms) with gate G5 (seen bubbles per COMBAT-minute ON >= OFF); G5 fail -> not shipped. Seeds unchanged (141-147).
- **2026-12-07** WK-256 RULED (a) + WK-257 RULED (c) + WK-190 batch-scale tolerance (designer, director accepts; spec
  docs/specs/wk256_circuit_waits_2026-12-06.md §8). WK-256: MAYHEM's long waits are the gravity wells cancelling the finishing hit (18/21
  > 15 s waits; BLACK HOLE BRAWL tail median 18.6 s). Escape rule for Brawl wells v_esc <= 1600 (Lv0 floor smash 1650): BLACK HOLE BRAWL
  g 1100 -> 850, GRAVITY GAUNTLET 1000 -> 900, MOON PIT unchanged (control). Ships only if WK-256b (Build A vs Build G; grav rig 540
  stages + MAYHEM circuit 280; bars §5.5 frozen into PREREG before data) passes; showdown timing unchanged. WK-257: MEADOW MILE > 15 s
  6.2 % vs 5 % is a tolerance miss; closes if WK-256b rig C (fresh seeds, >= 300 waits) has > 15 s <= 6.5 %, max <= 30, p90 <= 13.5,
  else reopens with the GRASSY EXPANSE side-blast lever. WK-190 gate at batch scale (HumanSim, n >= 200 waits): a > 15 s miss of
  <= 1.5 pp with no arena family >= 40 % of the long waits is a tolerance miss (item only if a fresh-seed re-run misses again); a
  concentrated miss is an item at once; the 15 s line stays. Note: sports kit 3 went default ON (5bada6f) - brawl-only rigs unaffected.
- **2026-12-07** WK-244c C5 RULED PASS (director). Quiet re-measure on c9ba508 (audit 'C5 re-measure (quiet machine)'): median GPU render
  delta kit3+mark vs kit off +0.275/+0.291/+0.275/+0.251 ms (4 clean blocks, bar <= 0.3), kit3 - kit1 within +-0.07 (bar <= 0.1), mark ~0,
  0 frames > 33 ms. Metric = median GPU render time, the operationalization of 'frame time' used by the kit-1 C5 pass and named by the
  12-06 ruling ('same method'), both set before this data - not chosen after seeing it. The vsync wall-clock interval reading (+0.44/+0.55)
  is NOT binding: +-0.5 ms block-to-block noise, impossible negative costs (mark 'saves' 0.41 ms); uncapped (vsync off) per-frame cost +0.19.
  Margin is thin (0.009-0.049 ms); filed WK-264 (120 Hz frame-pacing watch; if a quiet soak shows kit-on missed-refresh rate above kit-off
  by a pre-set bar, the pre-set fallback rim 3.5->2.5 / keyline 1.5->1.0 applies). Prospective: future frame-time bars name their metric
  (GPU render median primary, uncapped frame interval secondary). All kit-3 gates now pass -> wk244c_on + wk244d_team_mark default ON.
- **2026-12-06** WK-249 THE KICK DEFERRED (designer call, director accepts; spec '§v2 recheck designer call'). The v2 rendered recheck failed
  W4 (untouched kicker goals 0.140 vs 0.08 - the wall stands under the rising CPU shot) and W5 (2 BOX LOW touches at 0.608/0.617 s), and
  the wall never fires in hum seats. A re-aimed wall is a v3, a W5 fix would be post-hoc, hum K1' (0.73x OFF) predicts a non-K3 miss. No
  A/B; wk249_kick_rule stays 0 (shipped game unchanged); E fix + telemetry stay. Reopens only with ALL of: a CD/owner flag that kickoffs
  feel samey; a CPU sports-defence rework that blocks struck balls from what a human could see (untouched kicker goals <= 0.08 on BOX);
  the human kick settled first (W6 >= 9/10 + hum K1' <= 0.60x OFF). Seeds 2701-2740, 2751-2754, 2761-2800 retired.
- **2026-12-06** WK-249 v2 'THE WALL' RULED (designer, director accepts; spec '§A/B part 1 designer ruling'): part 1 stays FAILED. On kick
  stages the scoring team's CPU chaser takes the shot lane at GO (wk249_bot_wall 1, 300 px, lift 80, max 1.0 s); humans/spots/kick taker
  unchanged. K1 is restated as K1' (clatter share: other team within 0.30 s AND 120 px of the first touch) - designed after seeing part 1,
  so it counts only on fresh seeds and must agree with a blind QA call on >= 9/10 kicks (W6); K2/K3/G1-G6 unchanged (G1/K2-upper NOT
  loosened), new G7 no camping, E needs 224/224 and 0 first_touch 0.00 rows (E fix: _kickoff_touch ignores a non-live ball). LONG HAUL
  joins the v2 batch. Fresh seeds BOX 2701-2740 / secondary 2701-2708. Any non-K3 miss = DEFER (reopens only on a CD/owner sameness flag
  AND a CPU sports-defence rework).
- **2026-12-06** WK-249 A/B PART 1 RULED: NOT SHIPPED AS BUILT (director; spec 'A/B results part 1', c50b4fc; 192/192 runs, 0 errors; bars
  frozen in §pre-A/B freeze 8cd984a). PASS: K3 receiving share both seat types (bot 0.597, hum 0.558 - an edge, not a gift), G2-G5, G6,
  S-K2, R10 hold not raised. MISS: K1 hum pile-ups 0.411 -> 0.771 (line 0.246); K2 bot points < 4 s 0.286 -> 0.465 (upper 0.386); G1 bot
  goals/min x1.26 (upper 7.921); S-SCRIPT CENTER PITCH LEVEL bot 0.372 vs 0.35; E sub-check: 46/3569 KICK rows read first_touch_t 0.00
  from the OLD SportsMode first-touch counter (the BUG-4 reload touch; the WK-249 fields are clean; report-only re-read moves K1 <= 0.007).
  No post-hoc pass. Switch stays OFF. Per P6 the non-K3 misses route to §4.5 step 3 -> game-designer. LONG HAUL part 2 is ON HOLD until
  that ruling (no point measuring a build that is not the candidate). The old-counter BUG-4 leak is a stats bug to fix with the next build.
- **2026-12-06** WK-244d BLIND RESULT RULED (director; set tools/out/wk/WK-244d/blind, seeds 90000-90015, 223 frames/arm, 892 probes,
  14 no-context testers; score tools/out/wk/WK-244d/blind_score.txt; bars frozen in 'WK-244c OPTION REVIEW RULED'). Arm M (mark on): grey
  'same team?' 97.5 % all / 95.7 nonsep / courts 97.3-100 (every court >= 90) PASS; deutan 99.3 / protan 99.6 / tritan 99.3 PASS; normal
  all 99.8 PASS; normal set Z 99.5 % vs the frozen 100 % = MISSED. Arm 0 (today's cap): grey 83.2 % / nonsep 76.7 (MISS), normal Z also
  99.5 %. The two normal-Z errors are one frame per arm where a tester swapped POGO and BUTCH whose probe points are 23 px apart (bodies
  overlapping) - the same miss with or without the mark. Recorded as MISSED (no post-hoc pass). The pre-set decision table only rules on
  grey misses; this miss is not caused by the mark and the mark's own bars (grey, CVD) all pass with tester confidence 'guessed' 414 -> 17.
  Ruling on that relative evidence: the mark ships, ON by default whenever kit 3 is on (ux: no clutter, table row 2); it flips together
  with kit 3 after C5 + C6. Prospective method fix for future blind sets (set now, before any new data): probes closer than 40 px to
  another probe are reported, not scored, on the 100 % bars.
- **2026-12-06** WK-244c kit 3 C GATES RULED (director, on 63e6b75): C2, C3, C4, B6 PASS. C1 PASS: Rocketball inside the noise band on
  all 4 metrics; Dropshot flip-back / tag-over-goat / tag-over-ball fall OUTSIDE the band only on the better side (31.5 vs ~41 %, 51 vs
  82/63, 411 vs 468/521) - section C is titled 'No regressions' pre-data, so a better value is not a regression (recorded as an
  interpretation, not a restated bar). C5 NOT ASSESSED, not passed: the measurement ran under heavy host load (other agents' games and
  batches; kit-off baseline 1.6-1.8 ms vs 1.26 ms in the kit-1 run) and read +0.34..+0.40 ms vs the 0.3 ms bar, almost all the kit-1
  rim (+0.32; kit-3 pack -0.03..+0.04). Ruling: re-measure C5 with NO other Godot process running (same method, same court); if it still
  exceeds 0.3 ms, the pre-set fallback applies (rim 3.5 -> 2.5 px / keyline 1.5 -> 1.0, re-measure). Kit 3's switch waits on C5 + C6.
- **2026-12-06** WK-230b §7.14 RULED (game-designer, director accepts): §7.1's live-play rule is amended for ONE class only, the 'dying
  roller' (untouched >= 3.0 s, resting on a surface, horizontal speed <= 550 px/s and not rising; release 650 px/s) - the claim may take it,
  with no forced re-decide, normal turn rate, no perch, one claim through the hand-over. Scope-check: DO, one FINAL capped round, order
  after WK-249 and the Brawl batches: §7.13.4 re-baseline first (before any roller code), then the rendered 'no snap at 3 s' R0-R7 check,
  then a fresh screen. PRE-COMMITTED: any R felt fail, screen miss or A/B fail = DEFER (switches OFF, code dormant, [~]); this replaces
  'next miss -> scope-check'. Reopens only on a CD/owner flag of Rocketball dead balls or a live-play brain rework.
- **2026-12-06** WK-244c OPTION REVIEW RULED (director, on 77ece4e, docs/audit/2026-12-06_wk244c_option_review.md). The round-3 grey
  FAIL stays recorded as a FAIL (not re-scored, not re-labelled a pass). Chosen route: WK-244d, a shape-coded team mark INSIDE the existing
  name-tag cap (tag size unchanged, mark >= 4.5:1 on its own keyline), with bars set now, before data: arm M grey 'same team?' >= 95 % all,
  >= 95 % nonsep, every court >= 90 %; normal tags-on >= 98 % (Z 100 %); deutan / protan / tritan >= 95 %; arm 0 (today's cap) run alongside;
  decision table as in the review (arm 0 already passes -> no mark; M passes + no clutter -> ON; M passes + clutter -> Options toggle
  TEAM MARKS default OFF; M misses grey -> no fifth pass, gap accepted and documented). Rejected: TEAM_SKINS colour-blind setting (grey gains
  nothing, red-green worse, players lose their goat - the owner's ask), a floating head badge, rim pattern, stronger dark-court stripes.
  Kit 3 itself does NOT wait on 244d: with the switch OFF the team skins carry no luminance code and read worse for dichromats, so OFF
  protects nobody. wk244c_on may go ON after kit 3's other owed gates (spec §8 C + §8 D, ux grade, AD shipped-look grade, bust/tray pack pass).
- **2026-12-06** WK-244c ROUND 3 RULED: FAIL on the grey bar -> OPTION REVIEW (director; spec wk244 §8.B round 3; bars 43223a7 frozen
  before data). normal 100 / Z 100, deutan 99.1, protan 98.6, tritan 100 - all PASS (dichromat reads fixed: 93.3 / 89.1 in round 2) - but
  grey 'same jetpack' grouping 83.0 % / nonsep 78.8 % vs >= 95 FAILS (testers guessed on 53 % of grey probes; LONG HAUL 76, MINEFIELD 71).
  No post-hoc pass and no fourth tint pass (pre-committed). Switch wk244c_on stays OFF. Option review now (accessibility-specialist +
  art-director + game-designer): the pre-named options (shape-coded team badge over the head; TEAM_SKINS kept for a colour-blind setting)
  plus any other, weighed with this data; the review returns ONE recommendation with its own pre-data bars.
- **2026-12-06** WK-205c DEFERRED after pilot 2 (director, on 6624b2a / spec §9.3; 9/9 runs, 0 errors). Line 1 FAILS again (CPU follow 52.5 vs
  HumanSim 71.9, gap 19.4 vs <= 10; pilot 1 22.5); line 2 PASSES on every court. S1 works on its own bucket (own-half-target misses 51 ->
  33 %, on the plan path 34 -> 8 %). §9's question to the director - is HumanSim3, which never refuels or recovers in its sports plan, a fair
  B2 reference for a CPU bound by the §8.1 fuel rules? - is a fair question, but answering it by restating B2 now, after two misses, would
  be moving the goalposts. Ruling: B2 stays FAILED for this line; wk205_chaser_crosses stays OFF (S1 dormant); WK-205c is DEFERRED. It
  reopens only with a new reference built and validated BEFORE any data (a HumanSim that obeys the same fuel/recovery rules, or B2 scored on
  fuelled frames only), frozen in DECISIONS, then a fresh pilot on new seeds. Report-only carried: T2 re-plan lag 38.6 frames vs 9.6 spec.
  Lane B moves on: WK-230b class N (re-baseline on the post-WK-249 build first) -> WK-238 -> WK-237.
- **2026-12-06** WK-244c P4 RULED (director, on 20dfc3b / p4_p4fix.json; packs located by each goat's own mask as the brief says): squash
  PASSES in all five modes (+8.5..+18.2); idle FAILS in all five (-22.4..-29.6). No post-hoc pass: P4 as frozen is FAILED on b_raw6. The worst
  idle cases are (a) hit-flash frames (the flash whitens the whole goat, pack included, ~0.1 s; 23/888 goat-frames) and (b) tiny occluded
  slivers (a 16 px IMP edge, BUTCH behind a MINEFIELD bomb, 28 px); without (a) idle is still -5.2..-9.9 from (b). Neither is a kit-design
  fault: no team paint survives a white flash, and a sliver no player can see is not a team cue. P4 is 'a floor, not the gate' (brief §5.1).
  PROSPECTIVE restatement, set BEFORE a fresh capture on new seeds (b_raw7): P4' = the same score and floor (> 0 for idle and squash, all
  five modes) over goats NOT in hit flash and packs with >= 40 visible credited px at 960x540 (smaller packs reported, not scored); charge
  reported. P4' pass -> recapture blind set 3 on the final masks + the dmg tint fix (6aad7f0) and run it against the round-3 bars (43223a7).
  P4' fail -> option review (shape-coded team badge, or TEAM_SKINS kept for colour-blind settings), no fourth tint pass. Hit flash keeps
  whitening the whole goat (hit feedback outranks a 0.1 s team read).
- **2026-12-06** WK-32a RULING: **THE GOAT PICK IS COSMETIC, BY DESIGN** (game-designer,
  `docs/specs/wk32a_goat_pick_2026-12-06.md`). All ten goats, every mode, humans and CPUs play the Standard
  profile. The pick is identity (colour, face, bleat, scream, flair, seat memory), never a stat. Why: our couch
  references with one shared moveset (TowerFall, Duck Game) are cosmetic. The ±8-12 % deltas are too small to
  feel and big enough to blame (PUFF was the strictly-worst pick in the July QA; POGO's 1.10 knockback taken
  now stacks with `dmg_launch_mult`). Wiring would invalidate the Standard-measured bot and feel baselines
  (WK-205c / 230b / 249 / 20a), multiply every future feel tune by 10, and sit 4 px/s under INV-1 at the boost
  cap. And the owner's latest roster word (2026-11-21) asks for "same general body proportions ... for
  balanced gameplay". Supersedes 2026-07-05 "PHASE 2 COMPLETE: roster plays differently" (never live in play:
  D-10, WK-241i) and the 2026-07-03 gameplay-lever entry's roster half. CharacterProfile(s) stay DORMANT, not
  deleted, so the ruling is reversible. Revival only as an opt-in RULES toggle (default OFF) with all ten
  designed and legible traits, via a new spec. Follow-up **WK-32b** (S): ZIGGY and PUFF blurbs rewritten (the
  other 8 kept), comments marking the `"bouncer"` write as deliberate, accept = rendered lobby stills + an
  identity-profile eval on every seat.
- **2026-12-06** WK-249 PILOT RULINGS (director, pre-A/B, on 15a1930; no ON data exists). OFF pile-up share 0.363 bot / 0.443 hum (>= 0.30,
  K1 is measurable). Two lines are restated BEFORE any A/B data under the WK-109b rule (each guardrail false alarm <= 0.05, set <= 0.15):
  (1) G4 bot stuck: chance-fail 0.052-0.054 at n 16 -> raise n until <= 0.05 on the run-level bootstrap (the line itself unchanged); (2) K3
  lower edge: as written vs a fair 0.50 it is fine, but against the measured OFF bot 0.432 a no-effect ON arm misses the 0.42 floor 33 % of
  the time, so K3 becomes 'ON receiving share >= OFF - 0.05 and <= 0.62' per seat type, measured in the same batch, with its chance-fail
  computed and <= 0.05 at the chosen n (raise n if not). Both computed and frozen in the spec before the A/B runs. The A/B also waits for the
  CPU kick-taker fix (F-gate BUG-1) and the CD's gate (no ball untouched > 0.6 s after GO).
- **2026-12-06** WK-230b v2 BUILD SCREEN: NO-GO, no A/B (frozen rule, on adc8541 / spec §7.12). Floor stretches > 6 s per kickoff 0.0435 vs
  line 0.5 x pilot = 0.0430 (ratio 0.505; one stretch over). No post-hoc pass. Back to the builder: 17/20 screen stretches are class N
  (the pre-committed 300 px settle extent already in the build); the builder diagnoses class N on the screen data and proposes one change,
  then a fresh screen on new seeds. Third gate miss for WK-230b (F1 twice, screen once): if the next screen misses, the item goes to
  scope-check (CUT/DEFER) instead of another round. Lane B (InputBot): after the WK-249 CPU kick-taker commits.
- **2026-12-06** WK-226c RULED: the hazard-sweep FILTER is NOT SHIPPED (wk226b_on stays false); the moved spawners STAY (director, on
  807a763 / spec wk226 §10.x; PREREG_226c.json frozen before data; 60/60 runs, 0 errors, B 355 / C 378 drops). Bar a passes (C 0 drops in a
  sweep) and every guardrail passes, but bar b FAILS: decided share C 26.5 % vs B 16.9 % (+9.55 pts vs <= +3.0; run-level +10.6, 95 % ~ +4..+17,
  so not clustering). The paired c226 counterfactual puts the filter's own cost at +5.3 pts: it doubles fallback picks (51 -> 100) and on
  first_hammer / pendulum_heights falls back to lopsided spots. No post-hoc pass. Meanwhile the spawner moves alone (arm B = HEAD levels)
  cut drops in a sweep from 33.9 % (WK-226r, old levels) to 9.6 %; WK-226d (f9dbb9f) cleared the last 7 swept spawners at HEAD (offline
  0 left). So golden fairness rides on level placement, not a runtime filter. Any filter retry needs a fair-fallback design first (game-
  designer), not a re-run.
- **2026-12-06** OWNER: GOAT HURT SOUNDS ARE AWFUL ("a weird old man saying oohahh..."; docs/feedback/owner_2026-12-06_hurt_sfx.md).
  The CLASSIC set (the owner's, the default) still plays the robot-shooter enemyHurt voice clips on every hit. Ruling: replace
  damage_1 / damage_2 in BOTH sets with a short non-vocal toy hit (Lv1 <= 0.18 s, Lv2 <= 0.28 s, no voicing or pitch glide, unlike
  the bleats), checked by pitch-track numbers since nobody here can listen; the owner's ear is the real gate.
- **2026-11-22** WK-218b THE BOX GEOMETRY RULED: NOT SHIPPED, `the_box.json` stays as is (director, on 5841427 / spec §7; bars frozen
  in §6.6 bee5e53 before data; 110/110 runs, 0 errors, n 16). B fails I1 (total underside 0.913x OFF vs <= 0.85x) though its block term
  passes I3 (0.658x) and every guardrail passes; R fails I1 (0.879x), I3 (0.791x), I4b and hum goals/min (-12.6 %). No post-hoc pass: a
  miss on I1 is a miss. Lesson: lowering the blocks moved the underside to the upper post ends (+28 % B / +15 % R), so a WK-218c, if
  filed, must redesign the post ends and the blocks together (level-designer first, then a fresh pre-registered A/B); re-running this
  batch is not allowed. Not filed tonight (owner pause). Kickoff goals within 4 s fell only 33 -> 27 % bot / 52 -> 46-52 % hum, so this
  geometry would not have answered CD11-02 (WK-249) either.
- **2026-11-22** WK-205c PILOT UNDERSIDE GATE IS PER COURT (director, pre-data, on ed3fb3e / a73f076): the pilot's underside gate is read per
  court (BEACH 2.38 / REEF 2.39 / DOME 3.56), matching the A/B's G1, which is per court; the pooled value is printed, not gated. Built
  rendered checks: A1 + A2 pass (BEACH), A3-A6 not run; the T1 front post is rarely held (7 % within 120 px; the post over a broken tile
  reads as danger) - the spec's undiagnosed (b), left to the pilot's miss probe. Pilot queued after WK-226c in the headless slot.

- **2026-11-22** WK-218b PRE-DATA RULINGS (director, on 45882d9 / spec §6.5; no data seen). (1) Every OFF the spec quotes came from gated
  builds: all bars read THIS batch's own OFF arm (lines unchanged). (2) Kickoff goals (G1) become REPORT-ONLY, counted from GO (goals
  within 4 s of GO): the owner ruled instant kickoff goals are wanted, so they are not a harm. Free goals (F) report-only too (0 in every
  no-gate pilot run). (3) The remaining guardrails adopt the WK-109b restatement rule with the builder's candidate set (bot goals/min
  -15/+20 %, bot rally median >= OFF - 2.0 s, hum rally median >= OFF - 0.9 s, bot CPU own goals <= OFF + 8 pts, hum CPU own goals as a
  plain share <= OFF + 2.6 pts, I2 unchanged), each false alarm <= 0.05 and >= 0.8 power vs its stated harm. Combined false alarm is
  0.17-0.19 at 8 runs/arm/seat: raise n (seeds beyond 161-168) until the combined set is <= 0.15; if n would pass 16 runs/arm/seat,
  stop and report instead. I1-I4 ship bars unchanged (B at 0.84x is a coin flip on I1, as the spec already said).

- **2026-11-22** WK-230b F GATE: F1 FAILED TWICE, DIRECTOR WAIVES IT FOR THE A/B ONLY (spec §7.9-7.10; 4e1677e / 7d42918). F1 is NOT
  restated and NOT called a pass: first-touch-by-pounce 12/18, then 13/20 on fresh draws (needs 13 / 15). Both builder fixes worked (A gone,
  C converted); the new miss class D is teammates (57-99 fuel, keeper / cover routes, 4/5 on THE BOX) flying through the claimed ball.
  Ruling: D is not suppressed - telling supporters to steer clear of a resting ball would lengthen the very dead balls WK-230 exists to
  kill, and a teammate's touch ends a dead ball as well as a pounce does. What F1 guarded (the restart reads deliberate, not chaos) is
  already covered by F2-F8 passing and the settle-to-touch numbers (median 0.80 s, max 1.43 s vs WK-230's 6-34 s dead balls). So the
  pilot / screen / A/B go ahead on 7d42918 with their frozen outcome bars; the waiver does NOT carry to shipping: a ship also needs a
  creative-director felt pass on a WK-93 recording ('hawk over a field mouse' vs 'chaos'), the F5 judgment F1 stood for. The BOX keeper
  route through a mouth-side ball rides WK-238 (keepers park in the mouth), not this item.

- **2026-11-22** WK-244c ROUND 2 RULED (director; spec wk244 §8.B round 2). The lightness-coded rim keeps B2 (normal 98.1 % / Z 98.4 %)
  but FAILS the restated grey bar (80.5 %, nonsep 74.2 % vs >= 95 %) and makes dichromat reads worse (deutan 97.4 -> 93.3 %, protan
  95.8 -> 89.1 %): a dark rim against the chocolate keyline / outline reads as no rim. As pre-committed (round-1 ruling), the next step is
  RIM + JETPACK (wk244_team_kit = 3) - and the rim goes BACK to the round-1 team inks (better dichromat reads). The non-hue team cue moves
  to the jetpack, the largest flat area on a goat: RED pack and BLUE pack differ by LIGHTNESS AND PATTERN (e.g. solid vs striped/
  chequered panel), so greyscale and every dichromacy see a shape difference, not a shade. Bars for round 3, set BEFORE data: B2 tags-OFF
  normal >= 95 % overall + Z; grey grouping 'which goats wear the same pack' >= 95 % overall + nonsep; deutan / protan / tritan >= 95 %
  overall (promoted from report-only: they are what the grey bar stands for). One more miss -> escalate to option review (shape-coded team
  badge over the head, or teams keep TEAM_SKINS only for colour-blind settings) rather than a fourth tint pass. Switch stays OFF.

- **2026-11-22** WK-205b DROPSHOT INVADE RULED: NOT SHIPPED, wk205_chaser_crosses stays false (director, on 8b03a1a / spec §14.9; 78/78
  runs, bars frozen 89db4ce). B1, B3, B4, B5, G3 pass on every court (CPU enemy-half share 0.5-1.2 % -> 23-24 %; first unforced crossing
  1/18 -> 14/18). B2 FAILS on all three (CPU follow 44-56 % vs HumanSim ~73 %, gap 17-29 vs <= 15; denominators 10-14k, so behaviour,
  not noise) and G1 underside bounces FAIL x1.55-1.66 (stuck itself improves x0.88-0.94). Per the frozen rule: no ship; designer re-rules
  before any re-run; G1 is a routing fix. No post-hoc reading of B2: it stays as frozen for the next run, which must RAISE CPU follow
  (fix, not restate). Next = WK-205c (designer spec: chaser follow-through on the enemy half + the supporter fly-home-over-net route that
  the K5-off reference arm says causes the underside rise), fresh seeds. Tripwire 'invasion > 70 %': pooled per court not crossed
  (max 68.9 %); per-setup hum cells cross in BOTH arms (HumanSims invade anyway) - read pooled, as §12 wrote 'on any court'; no RL-floor
  rule opened. Copy + probe stay shipped.

- **2026-11-22** OWNER RULING: ROCKETBALL KICKOFF GATES REMOVED. Owner: an instant goal right after GO is fun, and blocking the net
  for the first seconds was a mistake. Tuning.sports_kickoff_rule 1 -> 0 (no gate node is built: the pre-WK-131 kickoff, scoring live
  from GO). Supersedes WK-131 (gates adopted after its A/B) and every kickoff-free-goal line since (WK-201 / 201b / 201c): WK-201c v3 is
  CANCELLED, its reserved seeds freed; 'kickoff free goals' is no longer a defect and must not be re-opened as one. Gate code / art stay
  as a dead path for now (rule 0 never instantiates them). Batches prepared on a gated build (WK-230b) are re-made from the new HEAD.
  THE BOX re-measure (WK-218b) is no longer blocked by WK-201c. Same request: the ball bursts into a particle explosion on a goal (WK-247).

- **2026-11-22** WK-244c B-GATE RULED (director; spec wk244 §8.B results). B2 PASSES: tags ON 100 % / set Z 100 %; rim alone 99.3 % / Z
  98.2 % (nonsep 99.6 %). B3 greyscale FAILS: 'thicker side' grouping 76 % (nonsep 69 %, ~chance) vs >= 95 % - the +4 px home crescent is
  invisible at couch scale, so the rim has no non-hue cue; protan / tritan set Z reads 93-94 % back that up. The fallback table has no row
  for a grey miss; §8 B3's own remedy applies ('deepen the RED rim's lightness, not its hue'): ONE tuning pass that lightness-codes the
  teams (RED rim dark, BLUE rim light; keyline sandwich kept), then measure B3 rim dE2000 in all four sims AND re-run the blind B2 tags-OFF
  + B3 sets on the tuned rim. B3 grey bar RESTATED BEFORE that data: the grey question becomes 'which goats share a rim shade' (grouping,
  >= 95 % overall and on nonsep), since the cue under test changes from thickness to lightness; the crescent stays (harmless, world side).
  G-07 (rim vs court) is re-measured on the tuned rim. If the lightness pass fails B3 grey: ship-blocking stays, next is rim + jetpack (= 3)
  with a lightness-coded pack. Switch stays OFF; ux grade and CD felt pass (D) run after the tuned rim, not before.

- **2026-11-22** WK-245 NAME TAGS v3 RULED: NOT SHIPPED, tag_v3_mode stays 0; the blind sets are NOT run (director, on 73c433e / 2e22c5c,
  spec name_tags §9.5-9.6). Both v3 arms fail guards that §9.6 makes binding regardless of the blind test: HEADER M1 .812/.762 moves/s
  vs <= .533/.732, flag-on-goat M4 160/214 vs 18/86, flag-on-flag M7 537/589 vs 28/79, M9 one-frame jumps 5-17; OVERLAY M3/M4/M7 also over
  in sports. HEADER fails more than M1/M3, so the 'one tuning pass' row does not apply. A blind score cannot change the ruling, so testing
  it would spend effort with no decision behind it (the frozen set1-3 stay on disk). Default tags (the pre-v2 OFF) remain. No sixth placer
  rule. WK-245 closes as tried; any further tag work is a ui-ux re-think AFTER WK-244c (team rims) is ruled, since rims change what the
  tag has to carry (P# only, not team). Lesson: a placer that follows goats/ball through a 2-4 frame crossing cannot avoid overlaps
  without moving often; v1-v3 traded one guard for another.

- **2026-11-22** WK-109b HEAVY BALL RULED: NOT SHIPPED, switch stays OFF (director, on 3be8064 / spec §16.6). 252 runs, 0 errors, bars
  frozen in §16.5 before data. M1 failed (normal touches >= 2300: 11.6 % vs < 10 %; touches come off harder than the Phase 0 replay
  predicted) and the restated bot long-rally guardrail failed for real (30/771 = 3.9 % vs ctrl 1.1 %, p < 0.001; false-alarm chance 0.043),
  so it is a true harm, not noise: a slower ball makes all-CPU rallies longer (BOWL median 11.1 -> 16.6 s, bot goals/min 0.79x). M2-M6 and
  the rest of the guardrails passed. §12 rule 3 applies (M1 fail -> keep OFF, no HB-L continuation step); no post-hoc re-reading.
  Reopen only with a new spec that fixes BOTH: a harder cap on the top of the normal-touch band AND a bot-pace counterweight (e.g. CPU
  strike-a-settled-ball, WK-230b) measured first. THE BOX (WK-218b) is unfrozen from the WK-109b side; it still waits on WK-201c v3.

- **2026-11-21** WK-109b GUARDRAIL RESTATEMENT RULE, BEFORE ANY HB DATA (director, on b92f1fa / spec §16). M1-M6 stay as frozen (chance-fail
  ~0 at the best case). The four inherited guardrails that sit inside the noise at the planned n (hum G3 own-goal (a)/(b), G5 free-goal share,
  G1 bot rallies > 45 s raw count, G1 hum rally-median lower edge) are restated by ONE rule: each guardrail's false-alarm chance on a
  no-change arm must be <= 0.05 at the planned n, the whole guardrail set's combined false-alarm <= 0.15, and each restated bar must still
  catch a stated harm with >= 80 % power (state the harm size: e.g. own-goal share +5 pts, free goals +2 pts, long-rally rate x2, rally
  median -1.5 s). Rates replace raw counts. Use G3 reading (a) (the CPU-caused own-goal definition used by WK-164b). The resampling check
  (wk109b_chancefail.py) is re-run with the restated bars and committed in spec §16.5 BEFORE the batch; if the combined chance-fail at the
  paper best case is still > 0.25, stop again. If WK-230b / WK-244c commit first, rebuild the A/B copy from the new HEAD.
- **2026-11-21** NAME TAGS: v2 NOT SHIPPED, v3 "PINNED FLAGS" ADOPTED (director, spec 4d05548 §9). v2 (13e5f6b, OFF) solved flicker but
  failed the overlap gates and lowered "sure without searching" in the blind test; my first blind scoring (5f79454) was invalid (label colour
  gave the answer away) and is corrected in that audit. v3: always-opaque labels on a fixed 20 px pin on the goat's head; a flag never sits on
  a goat / ball / flag - it rises on a stem into a row above the pile (humans lowest), soft return after 0.45 s clear; control strip + top
  banners are off-limits; fallback OVERLAY (Smash-style, overlap accepted) built in the same batch and chosen by the test. PRIMARY bar =
  mirror find test (same skin for all goats, point answers) >= 95 % @960 / 90 % @640, sure >= 85 %, strip same-goat >= 85 %, all >= OFF;
  OFF values re-measured and frozen before the build. Lesson logged: a blind test must remove every cue except the one under test.
- **2026-11-21** WK-201c v3 HELD; HEADLESS ORDER RE-RULED (director, on a92dd60 / spec §9.17 chance-fail check). The pre-data check shows
  the frozen v3 bars fail ~88 % of the time even at batch-1/2 effect sizes, driven by a REAL cost: HTF lowers bot goals/min on the long
  courts (HAMMER 0.82x, SCRAPHEAP 0.88x pooled; all-bot courts 0.90-1.00x) because L3 bots are slow to reach a resting kickoff ball (median
  bot lift = the 0.75 s fallback). That is the WK-230b failure mode (a settled ball the approach never closes on). Ruling: no restated bars
  now; WK-201c v3 waits for WK-230b's verdict and then re-derives every bar + chance-fail on the HEAD bots/ball of that day before its batch.
  Because v3 re-derives anyway, the earlier "201c before 109b" order is lifted: headless order is now WK-109b (now) -> WK-230b (when built)
  -> WK-201c v3 -> WK-205b. The v3 build copy is deleted (stale once HEAD moves); seeds 121-150 stay reserved for v3.
- **2026-11-21** WK-230 DEAD-BALL FETCH NOT SHIPPED (gameplay-programmer, frozen bars ccbc952 applied as written; spec §6.1):
  168/168 runs on build 1a2bcf0, 0 errors. P1 kickoffs untouched > 8 s after the whistle OFF 8/1,030 -> ON 3/1,050 (line <= 2: fail by
  one); P2 untouched stretches > 8 s 0.55x OFF (line <= 0.3x: fail). Guardrails all pass. `wk230_dead_ball_fetch` stays false (code kept
  behind GB_WK230). The rule fixed the carom-slot balls (7 -> 1) but not enough floor balls (36 -> 23); next step is a designer call.
- **2026-11-21** NAME TAGS V2 ADOPTED (director, spec 54aa8b9; replaces the WK-150/220/223/186/186b rule stack): a tag always sits above its own
  goat, never flips; overlaps change transparency (35 % over a body, 60 % over ball/arc), not position; only sideways separation (<= 48 px)
  and a roll to the head's side at the top safe line / under a HUD card, eased by a critically-damped spring; human P# always on, sports CPU
  tags event-only ONLY after WK-244's rim passes its tests; team cap side by team alone (wrong-side frames = 0). Fallback "lift". Bars frozen
  in the spec before the build; Brawl OFF values and the readable-cover OFF value are measured and frozen before any change. WK-186b's hold
  stays until v2 replaces it.
- **2026-11-21** RE-RANK #15 RULINGS (director, on ff4d2c5): (1) WK-230's spec is being written by its builder and must be committed with
  frozen bars BEFORE its batch (the Tuning comment cites it ahead of time - fine). (2) AUD-5 (SFX batch 2) stays HELD with music batch 2
  until the owner's listen check and his call on the ElevenLabs Explore toggle (Needs a human #7). (3) WK-244 scope waits for its design
  call; a per-goat team-art route is L and gets split + scope-checked before pull; the WK-27 cross-team readability rule must be restated
  in the call. (4) CD10's in-play PASS counts as the ux nod for WK-234b and WK-217b; WK-241b's real-art ux grade rides WK-244. (5) WK-226
  replication failing bar 1 returns to the producer for a re-rank, no automatic revert. (6) Name-tag placer systemic flag accepted: if
  WK-186b can't hold tags steady, the next step is a ui-ux design pass, not a sixth rule.
- **2026-11-21** CD10 RULINGS (director, on c80f2ec, verdict SHIP): (1) CD10-01 is raised to **P2 (owner intent)**: the owner asked for 10
  goats to choose from; sports modes (Rocketball/Dropshot) still offer only the 4 TEAM_SKINS goats, and picks don't carry across modes. A
  design call is owed (game-designer + ui-ux): let all 10 goats play sports with team identity carried by team plates/caps/tag colour
  rather than body hue, or a per-goat team variant; keep the cross-team readability rule. (2) CD10-02 (sports tag flip-backs 26 -> 45 %):
  run a same-seed WK-186 on/off check before acting; if WK-186 is the cause, add a minimum hold for arc/ball-driven flips rather than a
  revert. (3) CD10-05: the CD9-04 T1 trigger means the POOLED human share in a 3H+1CPU LONG HAUL match (28.9 % - not triggered); a single seat
  at 37.4 % is a watch item, not a trigger. Empty-tank streaks (T2) still unmeasured on LONG HAUL. (4) CD10-03/06 fold into WK-206,
  CD10-04 into WK-226b (fix still OFF pending the WK-226 replication), CD10-07 under the audio rows' sunset rule (rows go when the owner decides).
- **2026-11-21** WK-201c SECOND MISS - NO SHIP; PATH TO A THIRD RUN, RULES FROZEN NOW (director, on dc41210 / spec §9.13.2). Read as written:
  HTF failed P2c (2 lifts > 8 s vs <= 1; both dead balls 162-290 px from a mouth that no L3 bot touched - the WK-230 bot gap; controls show
  the same tail: 5 and 2) and G2 on bot HAMMER YARD (-22.5 %). Across two batches the effect is consistent: free goals 3.4-6.2 % -> 0.23-0.36 %,
  couch 0/774, touch lifts 0 free goals in 1,445 kickoffs; the single-court guardrail misses moved court to court (CENTER, SCRAPHEAP -> both
  passed at 10 seeds; now HAMMER). No post-hoc pass. Plan: (1) WK-230 (bots fetch a loose ball idle > 1.5 s, incl. near a mouth) built + its
  own A/B first; (2) then a THIRD HTF batch on fresh seeds with these rules frozen now: P2c = rate of lifts > 8 s <= control's first-touch
  rate (not a fixed count); a single-court guardrail fails only if the SAME court fails the noise rule in this batch AND the pooled
  re-measure of batches 2+3 for that court (both arms); all other bars as §9.16. The bar-sizing lesson (recompute fixed counts when n changes)
  is in WEEKEND_LESSONS. Headless order: WK-226 replication -> WK-230 -> WK-201c v3 -> WK-109b -> WK-205b.
- **2026-11-21** AUD-4 / brightness rulings (director, on e6e19f4 + 6428792): the sports-only NEW bounce trim ships at **-6 dB** (my -2 dB
  was a guess; the pre-set bar "clutter <= CLASSIC + 3 pts" is what binds: -2 / -4 dB gave 26.4 / 26.1 %, -6 dB 21.3 %, and the bounce still
  stands out in its band more than CLASSIC's). Brightness bar re-baselined to CLASSIC's own non-KO value (~7 dB 2-5 kHz under mids): NEW
  measures 3.8, so it still fails by ~3 dB - caused by the new smash/super takes, not the KO -> a darker smash take + super take go into
  SFX batch 2 (AUD-5). Default stays CLASSIC until the owner's listen check.
- **2026-11-21** AUD-3 SFX SWITCH RULINGS (director, on ba63b33; default stays CLASSIC until the owner's listen check): (1) the brawl
  "stage end" ordering failure on NEW is a measurement-window artifact - neither set HAS a stage-end sound; CLASSIC's reading was the old KO
  pop's 2 s tail. A real round-over sting is a MISSING sound -> SFX batch 2 (AUD-5). (2) The 2-5 kHz brightness bar is re-scoped to
  non-KO windows (the bright KO sparkle is the audit's intended KO); re-measure on the next SFX recording. (3) Rocketball bounce clutter
  22 -> 30 %: sports-only -2 dB on the new bounce (AUD-4, sound-designer, S). (4) Options rows compacted 80 -> 72 px to fit SOUNDS: ux
  sign-off owed (AUD-6). (5) el_ko_03 out of rotation; a hard-onset KO take goes into batch 2.
- **2026-11-21** WK-241d GRIT PICK (director, on 4014d9a sheet): GRIT takes beard edit 2 (body colour 43 %); his colour floor (R5, set by the
  AD after the first intake) moves 45 -> 42 %. Why: the owner asked for "rugged bearded" and "much bolder"; the beard is also GRIT's
  colourblind separator from IMP (AD grade 9e8d837), so a bigger beard is the design goal; edit 1 (36 %) was the boldest but let the beard
  outweigh the identity colour. MOPE / IMP / CHIVO fixes accepted as committed. Next: process GRIT edit 2, then squash / charge / portraits
  for all four, then the in-game C/D/E pass.
- **2026-11-21** OWNER RULING: HERD GROWS TO 10 (docs/feedback/owner_2026-11-21_herd_expansion.md). Supersedes character_theme_bible.md §2
  ("6 heroes + 2 reserved recolour slots ... we do NOT invent two thin characters"): 4 NEW goats with much bolder designs (goth, devil,
  rugged bearded + 1), same body proportions / hitbox (BODY_RADIUS 44, same idle framing). The art bible's hard rules still apply unless the
  WK-241a brief explicitly carves out an exception for a design (e.g. devil horns) and says why. Inventory: docs/specs/herd_expansion_inventory_2026-11-21.md.
- **2026-11-21** WK-226 REPLICATION: **WK-226 CONFIRMED (stays ON); hazard-sweep filter NOT SHIPPED (wk226b_on stays false).** Frozen
  prereg = spec docs/specs/wk226_golden_fairness_2026-11-21.md §9 (605c91b, before data); build 605c91b; fresh seeds 81-90; 150 runs, 0
  script errors, max 2 Godot. Bar 1 (main lane, A = 226 off vs B = 226 on): decided 117/460 = 25.4 % -> 58/477 = 12.2 %, ratio 0.48
  (<= 0.75), z 5.2, p < 1e-6 - PASS (run-level shares agree: A median ~0.26, B ~0.13 over 30 runs each); gap > 300 53 -> 22 %; G2-G4
  flat; B's G5 879 px. The WK-226b batch's 71-75 miss was seed / sample noise. Bar 2 (hazard lane first_hammer / single_stomp /
  pendulum_heights, B vs C = 226 + sweep filter only): (a) C 0/380 drops in a sweep (offline check 0) vs **B 126/372 = 34 %** - PASS;
  G1-G4 PASS; **(b) decided C 31.8 % vs B 18.0 % = +13.8 pts > +3 - FAIL** (predicted in the prereg: P(pass) ~0.001). Per arena B -> C:
  first_hammer 28 -> 40 %, pendulum_heights 10 -> 33 %, single_stomp 18 -> 26 %. Paired on C's own drops, plain WK-226 would have picked a
  sweep point 30 % of the time at 19.5 % decided. Read: on these arenas the fair spot between two goats usually IS the hazard; removing it
  makes drops lopsided. The trade (a third of golden drops inside a hammer / crusher / pendulum path vs ~14 pts more decided races) is a
  game-designer call, e.g. authoring a hazard-clear centre spawner in those levels (levels are data) and re-testing the filter. Process
  finding: the headless sim is not deterministic run to run (two identical-env, same-seed runs diverge at frame 243), so same-seed arms
  are independent samples, never pairs; the C-identity smoke therefore failed and C also ran the main lane per the prereg (decided 13.8 %,
  0 sweep). Evidence tools/out/wk/WK-226r_data/ (result226r.txt, PREREG_226r.json, an226r.py, logs).
- **2026-11-21** WK-226b NOT SHIPPED + WK-226 REPLICATION QUEUED (director, on acaa8da). WK-226b's own bars passed (far-fallback 0/249;
  0 drops in a hazard sweep vs 21 % on hazard arenas today) but WK-226's inherited B1b/G5 failed - and WK-226 itself (the OFF arm here) did not
  reproduce: decided 20.2 % on seeds 71-75 vs 10.1 % at ship (seeds 61-65). WK-226 stays ON (its own pre-registered A/B passed; one
  non-replication is a flag, not a verdict). Queued, pre-registered NOW before data: one headless batch on FRESH seeds 81-90 with three arms
  - A: WK-226 off (pre-226 placement), B: WK-226 on (HEAD), C: WK-226 on + hazard-sweep filter only (no far cap). Bars: WK-226 confirmed if
  B decided <= 0.75x A with p < 0.05 (pooled, >= 200 drops per arm); hazard filter ships if C has 0 drops in a sweep AND C's decided share
  <= B's + 3 pts AND G1-G4 within WK-226's guardrails vs B. If WK-226 is not confirmed, the producer re-ranks it (revert to be decided then,
  not now). Banner dodge stays on. Headless order: WK-201c-confirm -> WK-226 replication -> WK-109b -> WK-205b.
- **2026-11-21** WK-201c NOT SHIPPED; CONFIRMATORY RUN PRE-REGISTERED NOW, BEFORE ITS DATA (director, on b4b48b8 / spec §9.13.1). The batch is
  read as written: HTF failed P1 bot (2/376 = 0.53 % vs <= 0.49 %, both in one BOWL run on far-ball fallback lifts) and two single-court
  guardrails (couch CENTER goals/min -24 %; bot SCRAPHEAP underside 1.56 vs 1.17/1.38). No post-hoc re-rule of this batch. Effect is large
  (free goals 3.4-4.1 % -> 0.28 % all seats; couch 0/328) and the 0.49 % line was known to fail ~18 % of the time at the best case, so a
  confirmatory HTF batch on FRESH seeds is queued with these lines frozen now: P1 bot = Wilson 95 % upper <= 1.5 % with >= 700 bot goals (AMENDED pre-data: 1.2 % allowed only 2 free goals, ~32 % chance-fail at the best case; 1.5 % allows 4, ~5 %)
  in the HTF arm (best case 0.28 % -> ~2 expected, upper ~1.0 %; OFF 3.45-3.89 % fails it); P1 couch unchanged; every free goal still must
  follow a non-touch lift. Couch CENTER goals/min and bot SCRAPHEAP underside get 10 seeds per court per arm (A0 + A0r + HTF) and keep the
  noise rule as written; all other bars/guardrails as §9.15. Queue: WK-226b now (brawl, independent), then WK-201c-confirm, then WK-109b,
  then WK-205b (WK-201c's bars assume today's ball, so it stays ahead of WK-109b).
- **2026-11-21** WK-218b BARS RE-RULED BEFORE DATA (director, spec 5baa335): WK-218's cross-court bar ("BOX within 1.5x of the other
  courts' median") is retired for THE BOX - its underside median comes from a blockless court, so CENTER/BOWL/HAUL fail it today at 2.6-4.0x
  and BOX's best case (~1.7x stuck, ~4.5x underside) cannot pass. Ship bars are self-relative on the same rig: BOX total underside <= 0.85x
  its current value AND block underside <= 0.70x; guardrails per spec §. Primary arm R (blocks raised/flattened to the card's position,
  ceiling + upper posts + bounds +80 px, kickoff to mouth height); fallback B. Runs after the WK-201c and WK-109b A/Bs (BOX frozen until then).
  AMENDMENT (WK-236, 2bb5ff1): the spec's "~4.8/min of BOX stuck is the kickoff hold" was a WK-93 RECORDER artefact - batch bars read
  motion_health.stuck_episodes, which only counts live play. So WK-218b I2's OFF is 16.03 per CPU-min (not ~12.2), measured against the
  batch's own control arm as written (no line change); the spec's stuck diagnosis classes must be re-derived from live-play events before
  quoting; the predicted stuck drop (16.5 -> 15.5) is void. Lesson: verify a spec's diagnostic claim before filing items from it.
- **2026-11-21** WK-205b PREREG RULINGS, BEFORE DATA (director, on 732afc7 spec §14): accepted - n 2 -> 6 seeds (resampling showed a no-effect
  build fails the spec-n bars 10-31 % of the time), G1 pooled per court over setups, G3 pooled with a per-court OFF - 20 pt guard, B5 as a
  pooled proportion (>= 12/18), B2 needs >= 1,200 CPU frames per court. Added: (a) **B2 compares like with like** - HumanSim F_follow uses
  the SAME condition as the CPU denominator (that seat is the ball-nearest on its team AND the ball is on its enemy half); an unconditional
  HumanSim share is reported only. CORRECTION (89db4ce): the smoke's 34 vs 68 % was already like-for-like (same condition, same
  probe); the gap is real CPU behaviour, so B2 may legitimately fail - that is the test working, not a definition bug. (b) **B5 also needs ON > OFF** (K5's residual fuel 1-19 crossings
  may make OFF > 0). (c) B3 DOME `bot` (OFF 10.8 s vs 8 s floor) stays as written: it guards the fantasy (rallies must stay rallies).
  The SUNSET BEACH blurb "Spike it over, keep it up." -> ui-ux with the copy nod. Batch runs after WK-201c, WK-226b, WK-109b.
- **2026-11-21** WK-164b SHIPPED: `wk108b_guard_turn_mult` 3.0 -> **2.0** (WK-164 arm G; settled value for WK-205b). Confirmatory
  batch on fresh seeds (prereg spec wk164 section 7, 11c21be; clean build c7afee3 = HEAD tree; OFF vs G, 100/100 runs, 0 errors). Couch bar
  as pre-registered: G `hum` CPU own goals 18/594 = 3.03 %, Wilson upper 4.74 % <= pooled OFF (31/910 + 11/561 = 2.86 %) + 3 = 5.86 %.
  Every other WK-164 G bar passes: sharp guard turns 24.1 -> 2.9 per CPU-min (-88 %), `bot` own 21.8 -> 18.4 %, rally 11.3 -> 11.6 s,
  goals/min -5 % / +6 %, stuck and underside flat, ladder 50 -> 52 %, Dropshot enemy-half frames 0.82 -> 1.05 % (bar +1 pt; net
  crossings 27 -> 39), Dropshot points/min +10.6 %. Dropshot counter fixed (reads goal_zone directly; proved live with K5 forced off).
  WK-93 recording WK-164b_bowl_g looked at. Lesson kept: anchor a bar on a CI and a pooled control, not one arm's 0/138.
- **2026-11-21** WK-232b RULED SHIP (director; build c40255f, gain 70478cb): "under the stingers" bar retired as broken - its window max is the
  brawl bed, so the OFF arm fails it by the same margin; judged on the isolated cue level (ON minus OFF, sample-identical Trials runs): at
  -10 dB the cue sat 14.5 dB under the KO median and 13.2 under super, nothing on the Stingers bus. "Heard in Trials" passed thin (+4.2 dB
  over the band bed), so the human cue goes -10 -> -8 dB (CPU -16 -> -14), ~+6 over the bed and still >= 12 dB under the stingers. Ceiling
  clusters 12 vs 8 accepted: runs diverge, clusters per super equal (0.46 vs 0.47). Fifth broken-window bar this week (WK-189/201b/223/208):
  measure OFF on the exact window before writing a bar. Open: art-director/ux nod on the soot-ball look; held-through-hitstun cough (CD10 watch).
- **2026-11-21** RE-RANK #14 RULINGS (director, on the producer's 270c71b questions): (1) headless order stays WK-164b -> WK-201c -> WK-109b
  (WK-201c's bars were derived on today's ball; WK-201c drops to P3 per CD9's 0/17 free goals but keeps its queue place). (2) WK-218b may
  NOT edit the_box.json until BOTH the WK-201c and WK-109b A/Bs are done - BOX is a `hum` and `bot` court in both rigs (wk109b spec §
  A/B plan); its design call can proceed now. (3) WK-232b (refused-super cue) gets a sound-designer + game-designer spec first: must not
  resemble WK-175c's blocked-refund "tok", must sit under the KO/super stingers. (4) Any "act" from the CD9-04 low-fuel analysis that touches
  `fuel_per_bounce` (DO-NOT-TOUCH) goes through change-control, not the loop; the sports wall-pay exception is loop-decidable. (5) Headless
  slot-filler rule accepted: if the next queued batch's dependencies are not met, run the first queued batch whose are (WK-206 is the usual filler).
- **2026-11-21** WK-164b BAR PRE-REGISTERED (director, before any data): confirmatory G-only batch (GB_WK164R3=g vs OFF, fresh seeds), the
  couch own-goal bar becomes **Wilson 95 % upper bound of the `hum` CPU own-goal share (G arm) <= pooled OFF rate + 3 pts**, with pooled OFF =
  201a/b OFF + this batch's OFF arm (prior 31/910 = 3.4 %), and the batch sized so G has >= 400 `hum` goals. OFF value check: OFF itself at
  ~3.4 % has a Wilson upper ~5.7 % at n=400 (bar 6.4 %), so the bar is reachable by an unchanged arm (unlike WK-164's single-arm 0/138 anchor). Other WK-164
  bars and guardrails unchanged; Dropshot enemy-half counter must read goal_zone directly. Pass -> wk108b_guard_turn_mult 2.0; else 3.0 stays.
- **2026-11-21** WK-208 RULED (a), CLOSED (director): the per-track music trim (6395654, `wk208_music_track_db = [0,-1,-3,-2.5]`, music
  share spread 1.9 dB) stays; the "KO rise > countdown rise" bar is retired as a measurement artifact - the brawl countdown is ~1.0 s, so the
  1.5 s window measures GO jumping out of the quiet between-stage music (fails even on untouched gameplay_1). WK-170's intent ("cue below
  payoff") is met in absolute level: KO peak ~-10.7 vs GO ~-16.5 momentary LUFS on every track. Super >= +6 LU met on g1/g2/g4 and 2/3 g3 seeds
  (the miss = 19 back-to-back supers). GO_DB and SFX-bus cuts (options b/c) not done unheard. Same lesson as WK-189/201b/223: check a bar's
  OFF value on the untouched case before data. Owner listen list items 4-5.
- **2026-11-21** WK-109 BALL CONSTANTS ARE LOOP-DECIDABLE (director; "Needs a human" #5 line struck as misfiled). The soccer-ball touch
  constants (touch floor, striker term, incoming-speed retention, touch mass) are mode-owned (v5_sports_mode.md §0/§7, INV-6), are not on the
  DO-NOT-TOUCH list (tuning skill: hitstun triad, sudden_death_time, super_boost_impulse_full, max_speed, smash_self_retain, fuel_per_bounce,
  fuel_per_bumper, no super power scaling), and the owner has never ruled on them (the 2026-11-14 rulings cover knockback, camera, kill target).
  WK-109b HEAVY BALL (docs/specs/wk109b_power_shot_2026-11-21.md) keeps the power shot a CONSTANT 2800 exit, so it is not super power scaling.
  The proposal proceeds: Phase 0 (Python only) now; its headless A/B queues after WK-201c and WK-164b (one sports variable at a time).
- **2026-11-21** WK-226b TRIED, placement halves stay OFF (Tuning.wk226b_on = false, 87dffd8); banner dodge stays ON. Pre-registered A/B
  (tools/out/wk/WK-226b_data/PREREG_226b.json, frozen before data; build 87dffd8; fresh seeds 71-75 main, 71-73 hazard lane; 27 runs/arm, 0
  script errors). WK-226b's own bars PASS: far-fallback (fallback moved off today's pick, nearer goat > 1000 px) 0/249 (paired plain WK-226
  on the same drops 11/249 = 4.4 %); drops inside a hazard sweep 0/249 main + 0/158 hazard lane (OFF arm 36/168 = 21 % on the hazard arenas,
  plain WK-226 28/158). WK-226 bars re-run: B1a 0.588 PASS (16.1 vs 27.3 %), B2 0.499 PASS, B3 PASS, G1-G4 PASS, but **B1b FAIL** (decided
  20.2 -> 16.1 %, ratio 0.79, p 0.11) and **G5 FAIL** (189c-target median far 943 > 900). Fail rule applied as written. Attribution: the
  paired counterfactual shows plain WK-226 misses the same two bars on these seeds (decided 39/249 = 15.7 %, G5 median far 1005), so the
  miss is WK-226 not replicating its B1b / G5 on fresh seeds (OFF decided 20.2 % here vs 25.6 % at seeds 61-65), not the WK-226b cap
  (+1 decided drop). Flag for producer / game-designer: re-check WK-226 itself before re-trying 226b. Known cost seen: on first_hammer the
  only fair spot is under the hammer, so filtering the sweep leaves lopsided drops (fallback_cap can still be > 1000 px from both goats when
  today's pick is). Banner: every MatchHUD top banner slides off an on-screen goat (stills WK-226b_banner_OFF_live / _ON_live*, looked at).
- **2026-11-21** WK-226 SHIPPED: golden tank placement is gap-first (Tuning.wk226_fair_gap = true; spec
  docs/specs/wk226_golden_fairness_2026-11-21.md arm A). Among the drop candidates within a reach cap (max(d_a, d_b) <= today's minimax
  max + 400 px) the drop goes to the one with the smallest |d_a - d_b|; if that is still > 300 px (or the 189c 900 px trigger fires) the
  189c synthetic point is searched gap-first and used only if fairer. Goats within 300 px of each other or a fighter dead: today's pick.
  Pre-registered A/B (PREREG frozen before data; clean temp-index build dce2aef; fresh seeds 61-65, forced L3 1v1, 15 runs/arm, 227 / 228
  drops): decided drops (far > max(near, 800) + 300) 25.6 -> 10.1 % (B1b ratio 0.40, z 4.3, p 1e-5); paired vs the counterfactual pick
  on the same drops 25.4 -> 10.1 % (B1a 0.40); gap > 300 px 50.2 -> 19.7 % (B2 0.39); every arena down (Cliff 33.7 -> 11.2, River
  18.1 -> 9.9, Pasture 24.1 -> 9.0 %). Guardrails: 0 script errors in 42 logs; self-KO 0.169 -> 0.152; collected share 0.467 -> 0.456
  (bar >= 0.417); P(tail > 15 s) 6.2 -> 5.8 %; 189c target median far 842 px (<= 900). Report-only: median gap 302 -> 109 px; placement-
  handed grabs 34.9 -> 8.7 %; holder-wins 82/89 -> 80/87 (unchanged, as predicted: WK-188's lever is the tank, not the drop); authored-spot
  share 75.8 -> 40.4 %; CD8 arenas (pinball_pit, first_hammer) decided 31.5 -> 17.4 %. Step 0 re-derived the spec's hand counts exactly.
  WK-93 recordings (WK-226_cliff_on_s62 / _s63): 4 changed-pick synth drops looked at, bubble over a deck between / beside both goats,
  telegraph reads. Cost, reported not gated: drops where even the nearer goat is > 800 px away 17.6 -> 28.5 % (an equidistant point
  between far-apart goats is far from both), and 10 / 228 drops are a "fallback" moved to a far authored spawner (near goat ~1,300 px;
  rec s63 f4103: one goat off-screen high). Residual decided drops are mostly fallbacks (no valid synthetic point). CD9 judges the felt
  race at the couch (R1 / R3 by eye). Evidence tools/out/wk/WK-226_data/.
- **2026-11-21** WK-210b / WK-210c TRIALS CAMERA FOLLOW-UPS (Trials only; env GB_WK210=norespawn = the 7c5d5a1 camera).
  - (b) Off-screen goal marker (src/ui/GoalMarkers.gd + scenes/ui/GoalMarkers.tscn under the TrialsHUD).
    - Look and placement: a gold-rim bubble with a mini goal ring and a nub that points at the goal. Placed like the WK-36 player
      bubbles (EdgeIndicators.pin: TV safe line, corner keep-outs).
    - What it marks: one marker per goat still flying (its nearest ring), not one per ring. Sky Ladder's 4 lane rings would
      otherwise put 4 bubbles on the edge for one goat. Puzzle goals and pads get one each.
    - It fades out over 140 px as its goal reaches the screen edge, so it is gone as the ring scrolls in.
    - The objective panel's dock chooser counts the marker spot as a goal footprint, so the panel docks elsewhere and the
      marker stays at the ring's true x.
  - (b) Lean window. With the goal pulling the frame, the frame no longer follows the goat until it rises 260 px past the lean
    line, so the start-spring bounces stop dragging the deck onto the controls bar. The window's range moves with the lean
    centre and fades over the last 0.15 of zoom before the goal fits. Cost: on a long climb the goat sits mid-screen instead of
    the lower third, and the marker covers the lost look-ahead.
  - (c) Respawn. While a Trials goat is dead (respawn_delay 1 s), the frame glides from the fall point to its respawn point. The
    camera arrives before the goat does. Before, after a ring-out the goat sat as an off-screen bubble for 5 frames while the
    camera caught up, breaking owner rule 2. A guard cuts to the frame if a goat still respawns off-screen; it never fired in
    the recording.
  - Also: TrialsMode focus points skip goals queued for deletion. The stage-start snap used to include the previous course's
    rings, a too-wide first frame and then a slow zoom-in (seen on ORBIT Liftoff).
  - WK-93 evidence, tools/out/rec/WK-210c_before_skyladder vs WK-210bc_after_skyladder (Sky Ladder -> Fuel Run, climb bot,
    ring-out at 14.4 s):
    - in-bounds goat off-screen frames: 5 -> 0;
    - camera step max: 117 -> 42 px/frame;
    - jerk max: 117 -> 11 px/frame.
  - Owner eyes pending.

- **2026-11-21** WK-210 TRIALS CAMERA: GOAT FIRST, GOAL SECOND (CD7-10 / CD8-11). TRIALS only (`Tuning.wk210_trials_framing`,
  env GB_WK210=0/1/cam/pass); Brawl / Sports and Brawl's parked stage-start zoom (WK-152) are untouched. (1) A readability zoom FLOOR
  0.45 (goat ~48 px tall at 1080p) beats the goal-inclusive fit AND owner rule 6's 75 %-of-the-course zoom-in cap. Rule 6 was written for
  versus arenas; on a 5,000 px Trials climb it made the goat a 21-25 px speck. The floor NEVER beats rule 2: it yields to the
  players-only fit, so every in-bounds goat stays on screen. When the floor binds, the frame leans toward the goal while keeping the goats
  300 px in from the edge (goal second). (2) Every Trials course holds the floor through the intro + countdown, then blends to the normal
  goal-inclusive frame over 0.9 s after BOUNCE!. VERTICAL REACH_GOAL courses (camera-bounds aspect over 16:9 > 1: Super Shot, Sky Ladder,
  The Climb) keep it for the whole course. (3) Trials stage start snaps to that frame after the goats are placed. The old snap framed the
  stage centre at 0.92 and eased out, so 8 of 9 FLIGHT SCHOOL starts showed the goat OFF-SCREEN in the first frames. Cost, accepted: on
  vertical courses the goal is NOT framed until the goats climb within ~2,400 px. No readable frame can hold a goat and a ring 4,700 px
  above it. The owner's 07-19 "see the goal" ask still holds on every horizontal course by BOUNCE!+1 s. An off-screen goal marker is filed
  as WK-210b. Evidence: tools/out/wk/WK-210/WK-210_start_stills_before_after.png and the WK-93 recordings
  tools/out/rec/WK-210_{before,after}_{skyladder,fuelline}:
  - Sky Ladder: goat min 21 -> 44 px; zoom range in COMBAT 0.20-0.52 -> 0.42-0.52; zoom reversals 2 -> 2.
  - Fuel Line: goat off-screen frames 11 -> 0. The reveal adds camera travel (step max 5 -> 35 px/frame), but jerk stays <= 3.6 px/frame.
  Co-op half: Trials goats pass through each other (`wk210_trials_coop_pass`, Player._handle_smashes skips player-vs-player in Trials;
  props still collide). On SKY LADDER, P2 climbing under P1 took 3 head-bounce contacts and never got past -> 0 contacts, P2 straight
  through. Owner eyes still pending (camera is his area).

- **2026-11-21** WK-175e SHIPPED: WR wall gate ON in sports (`wk175_gate_modes = ["brawl", "sports"]`, 1917d1e). CD Q4 = YES
  (docs/audit/2026-11-21_wk175e_q4.md, 19f9cc5): 4 HumanSim5g Rocketball matches (CENTER 1v1, LONG HAUL 2v2) + WR/OFF recordings; wall-hug
  refuels 33/111 -> 0/0, longest dry spell 2.54 -> 1.55 s (each ended on a floor bounce), nobody inside 80 px > 0.9 s; the drop off a wall
  reads (arc drains, grey blocked ring, sputter, fall). Accepted cost: time below 10 fuel 1.29x pooled (human seat 1.46x, CPU 1.18x; CPU on
  LONG HAUL ~2x in one match, the prior A/B's weak spot) -> CD9 watch. **WK-184 closed won't-do:** the post-top refuel is a 0.2-0.6 s pit stop
  (28 in 315 s, almost all CPU), never the 15-35-fuel camp; excluding post tops would starve CPUs further and doesn't stop own-net parking.
- **2026-11-21** WK-201c PHASE 0 RULINGS, BEFORE ANY A/B DATA (director; spec §9.13.0, c8ed32e). (1) Arm = **HTF (mode 3)** by the switch
  rule as written: bot first-touch p90 over Phase 0's full input pool is 3.33 s vs the 3.2 s line (the 6-court subset's 3.197 s is post-hoc and
  inside seed noise 2.87-3.57 s, so not used). (2) P1 for HTF: a free goal may follow a safety OR far-ball fallback lift (a free goal after a
  touch lift is a bug and fails); line = §9.9 rule 2's ceiling + 0.3 pts = **<= 0.49 % bot, <= 0.65 % hum**, replacing the flat 0.5 %.
  (3) P2c "longest lift delay <= 8 s" becomes **<= 1 kickoff per arm over 8 s** (12 of 1,622 bot kickoffs waited > 8 s for a touch in the
  control; 2 of those had the ball < 600 px from a mouth, which no lift rule covers). (4) A "wait over 3 s" counts only past 3.0 s + 1 tick
  (a safety lift logs at 3.0 s + tick by construction). All other bars unchanged. Dead-ball fetch gap -> WK-230.
- **2026-11-21** WK-223 RULED SHIP, CLOSED (producer): the 0.3 s side dwell + hit-stop timer cap + 1.05 s look-ahead return (9fa301a) stay
  ON. Two of four pre-registered bars (flip-backs < 20 %, switches <= pre-WK-220 baseline) were unreachable together with WK-220's
  "tags stay off goats": the pre-WK-220 baseline is low only because those tags sat ON goats (235 brawl cover frames), and every goat pass
  costs either two side changes or cover frames. The bars that measure the CD8-02 complaint itself pass: 0 one-frame flips on all four
  fixtures, flip-backs down on all four (51/48/68/63 -> 45/34/52/21 %), cover inside 2x WK-220 on its own seeds. Same lesson as WK-189 /
  189c B2 / 201b: a bar inherited from an earlier state must be checked against the OFF value and the competing bar before data.
  Reopen: CD9 judges the tags still jumpy in motion -> pull WK-223b (a lateral slot so a tag can dodge a passing goat without flipping).
- **2026-11-21** WK-205 DROPSHOT IS AN "INVADE" GAME (docs/specs/wk205_dropshot_halves_2026-11-20.md): free movement; the net blocks the
  ball and straight-line flight, not players. No side rule. Evidence: CD7's "human" invaders were HumanSim ball-chasers; anything without K5
  (WK-108b bot net brake) crosses ~40 % (HumanSim DOME 29/45/51 %, bots K5-off BEACH 39.8 %), K5 bots ~1 %; K5 never changed pace (18.6 s/point
  both ways) — it only made CPUs play a different game. The owner's "maybe more fun than brawl" (11-14) predates K5. Halves would remove
  super-smashing rivals and add waiting. WK-205b (S, after WK-164): invade-teaching copy + K5 lifted for the ball-nearest CPU behind
  Tuning.wk205_chaser_crosses, A/B per the spec's pre-registered bars. Reopen only on real-player "net doesn't matter" or rally median < 8 s.
- **2026-11-20** WK-215 CAMERA RULE 1 DATA FIX: a round planetoid body (gravity_source `body_r` > 0) now counts as a surface
  for the per-level camera bounds (platform AABB + planet bodies + cam_bounds_pad; `Tuning.cam_bounds_include_bodies`, false = old).
  Rule 1 says bounds follow the extreme platforms; a moon you bounce on is one, but play_rect only read `platforms`, so on ORBIT
  Moonwalk / Liftoff the goat standing on its moon was clamped to the pad's bounds and framed off the bottom (Liftoff countdown: goat
  at screen y 1308 of 1080, reproduced in a normal ORBIT run from course 1). No targeting / smoothing / zoom-cap rule changed.
  Levels with no platforms keep the all-bounds fallback. Changes framing on 5 ORBIT courses (Moonwalk, Liftoff, Slingshot, Gravity Chain, Grand Tour) + brawl Twin Moons. WK-93 before/after
  (tools/out/rec/WK-215_{before,after}_{moonwalk,twin_moons}): living player-frames off-viewport while INSIDE camera bounds
  Moonwalk 276/600 (46 %) -> 0/600, Twin Moons 8/1839 -> 0/2031; Twin Moons camera step p95 26.8 -> 33.9 px/frame, max 56 -> 51
  (it now follows the goats over the moons and zooms 0.58-0.92 instead of sitting pinned at 0.92). Owner eyes still pending (as always).
- **2026-11-20** WK-191 SHIPPED: sd_showdown = true (director re-rule of T-191h convergence, applying the 980eb41 fallback in substance).
  Evidence: 190b R1 (921f24e; long SD duels 18.4 -> 8.2 %, p 0.033, all guardrails in); on the 189c build (49c427a) T-191h passes parking,
  heal hand-off, >= 2 SD showdowns and 0 errors; convergence 1/3 vs the shipped NORMAL showdown 2/3 on the same build (n=3 each: not
  distinguishable). Misses are the revived L2 pair choosing to brawl instead of racing the gold (bot brain, L2 seek deliberately sloppy per the
  WK-189 ruling), not the SD path. A human sees the gold; the outcome evidence (shorter duels) is the purpose of the feature. Watch: CD7/next
  cold playthrough felt verdict on SD duels; G2 self-KO +5.6 pts from 189c.
- **2026-11-20** WK-189c B2 RE-RULED BEFORE DATA (director): the 69f17ce B2 ("drops whose stage outlived the bubble") was infeasible — OFF already
  0.90 there (lost drops are KO-cut, which that subset excludes). B2 := collected share among TARGET-SUBSET drops that went LIVE >= OFF + 10 pts
  (1ff7c87 seeds: 0.36 -> 0.58; informs the bar only — the test is the fresh-seed run 41-45). B1, B3, G1, G2 unchanged. Lesson: compute each
  pre-registered bar's OFF value and best-case ON value from existing data before ruling it.
- **2026-11-20** WK-191 T-191h FAIL HELD, not re-ruled (ed9647b): convergence-within-2.0 s 1/3 SD showdowns; the already-shipped NORMAL showdown
  also converges 0/2, so the cause is the shared bot golden-seek (nearer bot only, 50 % roll, fuel-gated), not the SD path. No parking; heal bars
  hand off on time. Ruling: keep sd_showdown OFF; run WK-189c first (it targets the same far-fighter / seek gap), then re-run T-191h on the
  combined build with the forcesd recorder fixture (tools/out/wk/wk191h/forcesd_rec_fixture.patch). If 189c fails, re-rule T-191h to
  "SD showdown motion no worse than normal showdown" with a DECISIONS entry before flipping.
- **2026-11-20** WK-189 RE-RULING (director): the 1ff7c87 FAIL stands as recorded (no post-hoc pass). The pooled bar was unreachable by
  construction (synthetic point fires on ~27 % of drops -> best-case pooled median ~808 px; ~65 % of bubbles are cut by the KO in an all-L3 1v1).
  WK-189c = confirmatory re-run of docs/wip/WK-189_wip_2026-11-20.patch on FRESH seeds with a bar pre-registered on the target subset
  (drops with no spawner within 900 px): median far distance <= 900 px (post-hoc 765, off 1,684), collected share of drops whose stage outlived
  them >= off + 10 pts, The Cliff target-subset median <= off; guardrails G1/G2 unchanged. Part (b) seek-commit is gated to bot level >= 3 so the
  difficulty ladder keeps L1/L2 sloppy. Queued after WK-191 T-191h.
- **2026-11-20** WK-191 SD SHOWDOWN RULED SHIP (R1), switch pending T-191h (docs/audit/2026-11-20_wk190b_ab.md, 921f24e): on the current
  build (HEAD 38c9828, WK-175 WR ON) RIG=all, pooled control n=477 SD stages vs S1 265: P(duel >15 s | >7 s) 8.2 % vs 18.4 % (ratio 0.45,
  p 0.033), E_sd ratio 0.53, SK -1.9 pp, NS +1.0 pp, all zero-guardrails 0, gold collected 100 %; R5 on the first pass was cleared by the
  spec's own +6-seed remedy and the extension alone also lands R1. The 11-16 pre-WK-175 batch read R5/no-effect; the shipping build is what
  counts, and the result held on two seed sets. Flip `sd_showdown = true` only after the T-191h WK-93 recording passes (the rig cannot see
  duelling-goat motion). Spec nit: SD revive lock measures 0.531 s game time vs 0.8 s spec (real-time during KO slow-mo) -> reconcile later.
- **2026-11-16** WK-175 WR wall-only refund gate ON in BRAWL (2c06fb6): A/B SHIP WR, rendered PASS, CD feel FIX -> WK-175c/e cues
  (ding+flare paid, tok+two-tone puff blocked, no tok 0.30 s after a pay, zoom-scaled) -> CD's stated bar met (full-frame shots readable).
  Scope wk175_gate_modes = ["brawl"]; sports needs a Q4 re-ask with the fuel arc visible before "sports" is added.
- **2026-11-16** WK-190b RIG RULING (director): run the A/B on RIG=all (forcesd=2.0 forcesd_all=1, no force2), not the spec's
  force2=3.0 + forcesd=4.0. The spec rig loses ~27 % of stages to natural deaths (lane-T raw data; >> the 15 % R5 bar); the 1.0 s gap's
  purpose (keep seats 2/3 out of the double KO) is moot since WK-181 (SD revives only the last two). Exclusion ~0.9 %. All bars unchanged.
- **2026-11-16** WK-188 GOLD SURGE NOT SHIPPED (docs/audit/2026-11-16_wk169c_goldsurge.md, row R2): showdown_drop_arm_s stays 0.0.
  The arm works (first golden super 1.04 -> 2.40 s; loser lands first hit 18 -> 44 %) but the duel lives on to a second drop and its
  holder wins: holder-wins 90.3 -> 90.5 %, tails > 8 s 11 -> 23 %. The advantage is the full-fuel super-every-second holder, not the
  point-blank opening. G9 stays a FLAG. Any further lever must target holder strength (designer), not the opening.
- **2026-11-16** WK-190 ACCEPTED (director, docs/specs/wk190_dead_share_2026-11-16.md): Brawl mid-stage dead share is format-normal for
  LIVES 1 last-goat-standing (CD6 human dead seconds: 3-alive 21 %, 2-alive pre-showdown 49 %, showdown 10 %, SD 10 %, double-KO window
  10.5 %; 3-alive p90 6.7 s = no stall; pooled 24.7 % vs 25.0 % arithmetic). No lever; restless ghosts stay OFF; lane G released.
  Spectator gate = waits (median <= 6 s, p90 <= 13 s, >15 s <= 5 %, max <= 30 s) + 3-alive p90 <= 8 s; dead share reported only.
  OQ-1/OQ-3 stay parked. Reopen if 190a-v falsifies, waits regress, a real couch reports first-out disengagement, or the owner answers OQ-1.
- **2026-11-16** WK-191 RULED (same spec): sudden death inherits the SHOWDOWN 7.0 s after the SD unlock (first gold lands as the Lv2
  pre-damage heals). Built OFF (`sd_showdown`), decided by A/B 190b (480 forced SDs, S0/S0r/S1, spec §6.7); if long SDs are rare
  (R7 < 12 %) accept and close.
- **2026-11-16** WK-169c BUILD RULINGS (director, 83d92d9): (a) low-fuel golden race roll bot_golden_lowfuel_seek_p = 0.8, not the
  spec's 0.5 — at 0.5 a lost first roll sends the bot into a refuel dive that burns the race fuel (T-B1 6/10 -> 9/10 at 0.8). (b) T-G3
  ACCEPTED on the new ~2 px umber stroke: gold-ring-to-edge contrast 0.62-0.64 on all arenas and the crops read cleanly on Islands
  Void's pale sky; the ring-vs-sky metric (0.21/0.24) is superseded for stroked art. (c) T-G1 accepted (follows the 1.25x rule).
  (d) showdown_music_duck_db -4.5. GOLD SURGE stays 0.0 pending the TG-lane batch.
- **2026-11-16** WK-175 A/B verdict SHIP WR (docs/audit/2026-11-16_wk175_ab.md); switch stays OFF until the §9.5 rendered checks and
  §9.6 feel check pass. D5 zero_fuel_alive_max_s <= 6 s re-baselined: OFF/OFF-repeat fail it too (same 6 bot-stages over 6 s) = bar too tight.
- **2026-11-16** WK-169c rulings (docs/specs/wk169c_showdown_polish_2026-11-16.md): showdown_drop_dur stays 6 s (a shorter tank
  barely moves holder-wins; 29/38 tails end ~2.6 s after the grab). Test GOLD SURGE instead (golden super arms 1.0 s after the grab,
  boost immediate; built at 0.0 = today, TG lane re-check decides). Low-fuel CPUs may go for a reachable golden bubble; a golden drop
  claims an occupied spawner (regular bubble upgrade-pops); held Unlimited Boost can't clear the golden flag during a tank.
  No camera change; G9 band stays 50-85 % as a flag judged by CD6.

- **2026-11-16** WK-169 SHOWDOWN SHIPPED (A1 golden drop; docs/audit/2026-11-16_wk169b2.md, decision row 1): after 6 s of a 2-alive
  tail with a ghost watching, SHOWDOWN (dim + rim) and a golden tank every 8 s (6 s Unlimited Boost). Pre-registered primary: P(tail
  that reaches 6 s goes past 20 s) 14.2 % -> 3.4 % (p 0.019); tail metric 0.45x; projected waits > 15 s -42 %, spectator s -11 %.
  Ghost-credited / match-deciding ghost KOs 0/0. Human self-KO +4.4 pp ruled noise (0 of 8 showdown deaths were self-KOs). FLAG:
  tank holder won 88.6 % of tails (band 85 %) -> designer call on showdown_drop_dur 6 -> 4 (needs a lane-T re-check). Restless ghosts
  and rowdy arena stay OFF. 169c polish (music hush/stings, gold HUD frame, real tank art) follows; no camera change.

- **2026-11-16** WK-169 director answers (spec docs/specs/wk169_spectator_time_2026-11-16.md): DQ-1 YES — WK-169's accept is restated
  around spectator SECONDS and long waits (>15 s), not median share (structural floor ~20-21 % under LIVES 1). DQ-2 YES — WK-20d's 70.8 s
  duel is a WK-169 watch note, not a reopen. DQ-3 ACCEPT — 'ghost-decided KOs = 0' means ghost-CREDITED and match-deciding ghost KOs are
  hard zeros; ghost-assisted credited KOs are banded + flagged (WK-37 credit rule unchanged). DQ-4 — SHOWDOWN prep build after WK-161b
  commits InputBot.gd. Owner questions OQ-1..3 (LIVES 2 for 3+ humans, showdown camera exception, heal pause) are parked for the owner;
  studio recommends no on all three.

- **2026-11-16** WK-20d CLOSED (director, docs/audit/2026-11-16_wk20d_phaseA.md, decision-table row 1): per-class targets met on
  419 stages (grounded median 12.6 s, void median 10.6 s with 9 % under 6 s, hazard 13.0 s; session stage median 10.45 s, mean match
  3.4 min). CD4's early/late split was arena mix + match-end cut, not position. No R5 margins, no R6 shelves. Watch items filed: one
  70.8 s grounded 1v1 duel (no stall/pin), the void claw-back pass leans on daisy_ring (detector needs a ring-arena fix), CPU self-KO
  25 % in real matches (snapshot predates WK-167).

- **2026-11-16** WK-109 RULING (docs/audit/2026-11-16_wk109_ab.md): DON'T SHIP the power shot as specced (switch stays OFF). Neither arm
  meets the dynamic-range bars (near-cap normal touches 41 / 30 % vs < 10 %; power/median 1.38-1.40 vs >= 1.75) because real touches
  carry a ~1000 px/s striker into a ~1400 px/s ball; fixing it needs protected constants (incoming-speed retention / striker term) ->
  back to game-designer. A0 re-check confirms the phase-3 ball refuel + nets ON build: CENTER human rally median 8.85 s (in band),
  starved share still halved, the all-bot goals dip was single-seed noise.

- **2026-11-16** WK-135 PHASE-3 RULING (docs/audit/2026-11-16_wk135_p3_ab.md): refund gates stay OFF (KO/min 0.77x, median +24 %,
  self-KO +6.7 pp, Bumper Gauntlet 1/33 -> 13/35 bot empty-tank falls; neither fallback rescues them) -> retune later with the bot
  refuel brain + re-arm frac + the carousel deck fix. SPORTS BALL REFUEL ON (gates OFF): human-seat starved share 0.27 -> 0.14, goals
  1.22x n.s., own goals -8.8 pp; all-bot goals 0.72x (p 0.08, one court) is a watch item. Measured on the nets-OFF build; the WK-109
  A/B baseline arm (nets ON + ball ON) re-checks sports goals and the human-seat rally median (7.2-7.9 s vs the 8-20 s band).

- **2026-11-16** WK-116 PRESSURE NETS RULING (director, docs/audit/2026-11-15_wk116_ab.md): ship ON at the pre-registered fallback
  (step 2 = +75 %): rally time beyond 30 s -40.4 % (90 % CI -7.29..-0.05 s), rallies >= 45 s 0.92 -> 0.32 %, 0 over 60 s; defaults (+50 %)
  missed (-28.6 %, CI crosses 0); t1 = 35 s does nothing. The over-fix guard's 'median moves > 0.5 s' clause is ruled NOISE: the rule is
  inert before 27 s (0 early events / 1303 rallies; distribution test on < 27 s rallies shows no difference), same seeds don't replay
  identically, and two arms running identical code below 40 s differ by 0.92 s. Guardrails pass (restart 2.667 s, gates, 0 pocket leaks
  on 8 courts). Flip happens after a rendered +75 % check (MAX PRESSURE banner vs the taller CENTER mouth) + SQUASH_TOL fix for the ball.

- **2026-11-15** CD4-01 SESSION DECKS (director, CD4 biggest problem): each Brawl circuit keeps a per-session arena deck (survives
  REMATCH / RESTART / quit-to-menu; resets on app restart). Ordered circuits shuffle their authored MILD and WILD halves separately and
  alternate them; the session's first deck opens on authored arena 1; no back-to-back repeats; RANDOM ROTATION is a persistent bag;
  draw circuits (FOUNDRY/MAYHEM) draw from a session bag. Knob circuit_session_deck (false = legacy fixed order). A/B harnesses that
  need a fixed arena sequence must set it false.

- **2026-11-15** WK-131 A/B RULING (docs/audit/2026-11-15_wk131_ab.md): KEEP KICKOFF GATES, open at 3.5 s (the spec's pre-registered
  step): goals within 4 s of GO 32.4 % legacy / 17.8 % gates@3.0 / 2.8 % gates@3.5 / 19.2 % live ball / 29.9 % formation; goals within
  1 s of the open 13 -> 4 (p = 0.036); CENTER rally median 10.4 s (in band); restart 2.667 s. CPU own goals 8.3 % (within +5 pp bar).
  Open follow-ups: CPU supporter home at gate open only 33 % (bar 50 %) -> WK-108b; WK-116 long-rally tail (83.8 s) stays open.

- **2026-11-15** WK-20d LADDER RULING (director, on docs/audit/2026-11-15_wk20d_r1.md): R1 spawn spread DROPPED (deaths moved from side
  edges to the void: +2.9 pp pooled). R3 whiff brake DROPPED (+2.3 pp, median -2.7 s, fewer claw-backs). R4 fumble reserve NOT adopted
  (-7.1 pp, halves disagree; R2+R4 adds nothing over R2). R2 SPAWN TRUCE ADOPTED: -15.5 pp human self-KO share (CI -22.3..-8.6, both
  halves agree), first death +1.1 s, opening self-KOs 66 -> 9, bot self-KO 23 -> 15 %. Guardrail reading: the absolute 'super share
  >= 60 %' bar fails in the baseline itself (56.9 %), so applied relatively; victim recovery 48 -> 65 % accepted (fewer cheap KOs).
  Ships with its spec'd feedback (padlock + dry click). No rung reaches the 12 s median target; next levers per spec: margins (R5),
  catch shelves (R6). Also found: Meadow Carousel cart soft-lock (empty-tank goats stranded on a non-bouncing deck) -> fixed separately.

- **2026-11-15** WK-131 KICKOFF GATES ON (director, spec f5709c7): Rocketball goal mouths are shut to the BALL for 3.0 s of live
  ball after GO (visible striped pole + padlock; no goal is ever taken back). Default sports_kickoff_rule = 1; 0 restores legacy.
  Confirming human-seat A/B (gates vs LIVE BALL vs formation) runs when the headless slot frees; revert to 0 if it fails its bars.

- **2026-11-15** WK-28b IN-MATCH DISCONNECT (director): a pad dropping mid-match pauses with a DISCONNECTED overlay; the same pad
  or any free device reclaims the seat; RESUME WITHOUT is hold-to-confirm and turns the seat into a CPU (keeps goat/colour/P#) rather
  than leaving an idle goat (free KOs / a 2v2 team a player short). Restart/rematch with the pad still gone = CPU seat + toast.

- **2026-11-15** WK-128 SHIPPED BILL-ONLY (3e1a5b0, director): the boost "relight bill" is ON (re-light within 0.20 s
  of release pays up to 20% of a hold's cost) -> fuel-tapping/feathering is dead (tut_02/03 feather + all 6 pulse cadences fail).
  Refund gates (spec part b) are built but OFF until WK-135 (bumper min rebound + gravity-sorted refunds) lands. Accepted cost:
  the scripted nav pilot rr_allpads (Refuel Ridge) now falls and t4_pads finishes with 11.7 vs 22.4 fuel; every course stays
  beatable (PadHopper 2/5 on refuel_ridge). The creative director's "re-light feels like a dead button?" check runs in WK-CD3;
  if it fails, lower boost_relight_bill_max first. Evidence tools/out/wk/WK-128_billonly_*.

- **2026-11-14** GHOST GOATS SHIPPED (WK-37b, spec docs/specs/wk37a_ghost_goats_2026-11-14.md): eliminated Brawl players
  become ghosts by default (RULES: GHOSTS ON / BAA ONLY / OFF). Ghosts never earn credit; ghost-caused deaths are
  uncredited and cost nothing; puffs hush at match point and in sudden death; camera framing unchanged (owner rules).
  Taunt/bleat = pad Y / keyboard J (new `taunt` action). RULES memory stays per-session like the other RULES fields.


- **2026-11-14** WK-20a RULINGS (director, on the designer's pre-registered predictions + docs/audit/2026-11-14_wk20a_results.md):
  (1) SELF-KO SCORING = Ra: falling off on your own costs 0 points by default; "SELF-KO -1" becomes a RULES toggle
  (off by default). Data: under -1, 27-32% of matches show a ranking inversion vs kills and the average human loses
  3.1-3.3 points to self-falls; only 17-23% of human self-KOs are in the opening 3 s (so a grace window alone, Rd,
  is insufficient). Studio rule, not an owner ruling. (2) WK-20b WON'T DO: the +25% knockback side effects (graze
  escalation) are mechanically real but outcome-neutral (Lv0 survival 63 vs 55%, sign-flipping; stages not longer in
  arm B); owner knockback array untouched. (3) WK-89 WON'T DO: round_stats keeps multi-life kills (CD1 read mid-stage).
  (4) CPU dominance is fighting, not scoring -> new P1 bot item: bots self-KO 36% of deaths, 59% of 4-bot stages
  lose someone before 3 s (first-second attack supers + recovery_unreachable mis-measure on spires/the_ascent).


- **2026-11-14** WK-95e HOT RECOVERY RULE ON (director ruling, in the owner's absence; owner ruled "super boost =
  attack, not traversal"). `InputBot.wk95_hot_stopdist = true`: a bot's emergency "HOT" recovery super now also
  requires that a full normal-boost brake could NOT stop it before the blast line. 320-stage batch: supers used as
  traversal 16.0% -> 9.8% (meets the <=10% target), recovery share 36.8% -> 25.8%, stuck episodes 1.95/stage (<=1.1x
  pre-WK-95), underside bounces 4.14 vs 3.37 pre-WK-95 (1.23x — accepted: benign platform bumps vs. the owner's
  explicit ruling). Also removed WK-95's recovery "arrive" steering (caused the stuck/underside regression).
  Reopen if a cold playthrough shows bots looking dumb under platforms.

- **2026-11-14** FLIGHT = TRAVERSAL, SUPER = ATTACK (OWNER RULING, WK-95; spec
  `docs/specs/wk95_flight_responsiveness_2026-11-14.md`). Owner: "the bots need to rely too much on the super boost
  because the normal flying isnt responsive enough to maneuver around nicely, we should make that more
  responsive/effective and consider super boost more just like the way to attack others rather than the way to get
  around." Changes: normal boost gains a **steering grip** (`boost_grip_rate` 8.0 /s, `boost_grip_decel_max` 3000,
  `boost_grip_speed_max` 1300). While thrusting with the stick held, velocity at right angles to the thrust bleeds away.
  It never removes height while rising, never adds speed, and is off with the stick centred, above 1300 px/s and while
  black-hole-pulled. A fresh boost keeps the velocity along the thrust (`boost_enter_keep_directional` = true;
  `boost_enter_keep` stays 0.25 for the rest). `normal_boost_accel` 4600 -> 5400, `normal_boost_max_speed` 760 -> 800
  (INV-1: 800 x 1.12 = 896 < 900, at the limit). **`super_boost_min_fuel` 5 -> 10. This SUPERSEDES the 2026-07-02
  un-charged-super clause that the super "works with even 5% fuel".** `fuel_per_bounce` 20 >= 2 x 10 is now at equality:
  never raise min fuel again without a `fuel_per_bounce` ruling. `finisher_refuel_floor` 10 -> 15. Bots: they travel by
  flight on a sag-compensated aim. The offensive super fires only inside an attack window: led target <= min(attack
  range, ~1070 px), clear line of sight, fuel, `_super_safe`. The recovery super is last-resort only: HOT (outward
  > 1400 px/s) or STRANDED (over the void, nearest ground beyond fuel / 0.042 px). The `fuel <= 12` fumes super is
  deleted. `CROSS_FUEL_PER_PX` / `RESERVE` 0.045 / 10 -> 0.042 / 15. Every bot super is tagged with its purpose
  (`round_stats.supers_fired[].purpose_bot` + `geo_class`). The bot flight stick is slew-limited
  (`bot_flight_turn_rate`; folds in WK-103's >30 deg/frame arrow flicks). Unchanged: the un-charged, drain-all,
  constant-impulse super, the lockout and the aim. No protected constant touched. A/B switches:
  `Tuning.boost_grip_rate = 0`, `boost_enter_keep_directional = false`, `InputBot.wk95_brain_enabled = false`.
  Evidence: `tools/out/rec/wk95_before_*` vs `wk95_after_*`; `tools/out/wk/WK-95_baseline.json` / `WK-95_after.json`.
  In the 160-stage bot batch, super-as-movement went 27.6% -> 13.0% (spec B1 target is <= 10%). **OPEN for the
  game-designer:** what HOT means in BR-4. With `InputBot.wk95_hot_stopdist` = true, HOT also requires that a full
  boost brake could not stop the bot before the blast line; that gives 9.4%. It is default OFF, which is the spec as
  written. Reopen if: KO pacing fails after both §9 knobs; the owner reverses the ruling; the CD rules flight "on rails"
  after grip-rate 6; or the HOT question is ruled.

- **2026-11-14** SPORTS TEAM COLOURWAYS: RED = POGO (pink) + BILLY (orange), BLUE = BUTCH (blue) + ZIGGY (green)
  (WK-27; supersedes the audit §E.6 / v5 spec §4 mapping BLUE = BUTCH + VEX). Picking the goat picks the team, so the
  colourway IS the team read. In the WK-27 rendered check VEX's sprite measured magenta (~hue 300, RGB 228/101/228)
  against POGO's pink (~hue 331); at couch scale (1/4-size frames) the two read as the same pink, and a BLUE VEX near
  the red goal looked like a RED player. With ZIGGY every cross-team pair is >= 90 deg apart in hue and warm vs cool
  holds. POGO (the mascot, P1's default) stays on RED. VEX and PUFF are not offered in Sports. `SportsMode.TEAM_SKINS` is
  the one mapping (lobby carousel, team fill, and the cold-boot repaint all read it). Evidence:
  `tools/out/wk/wk27_couch_scale.png`, `WK-27_*.png`. Reopen if ZIGGY blends into green grass floors in play, or if VEX
  gets a cooler (bluer) sprite.

- **2026-11-14** ADAPTIVE BETWEEN-STAGE SCORE HOLD (WK-21/WK-41; audit D-09; director-approved). The score-hold knob
  MOVED from `PartyMatch.SCORE_HOLD` (3.4) to `Tuning.score_hold_normal` (2.0) / `Tuning.score_hold_dramatic` (3.4),
  superseding the knob reference in the 2026-07-16 BETWEEN-STAGE SCORE SCREEN entry (the screen itself stays, per that
  owner ruling). The dramatic hold applies on a TIEBREAKER next, a player NEWLY reaching match point (target-1) this
  stage, or a LEAD CHANGE. LEAD CHANGE = the leader set (every player tied at the top score, top score > 0) at
  scoreboard time differs from the set at this stage's BOUNCE!, AND a leader existed before. A first lead out of 0-0 is
  NOT a lead change; tying the lead or breaking a tie IS. FLY also skips (same WK-11 gate: fresh press, 1.2 s guard,
  joined devices). The screen's single prompt is a countdown ring (the "(A) CONTINUE" hint is gone). The fade runs
  inside the hold, and the next stage's intro card appears only after it. `round_end_freeze` and the countdown are
  untouched (owner-ruled). Budget: STAGE_END -> COMBAT <= 6 s normal / <= 8 s dramatic. Reopen if a rendered pass
  misses the budget, or if players report the quiet-stage tally is too short to read.

- **2026-11-14** KNOCKBACK STREAK = ATTACKER'S COLOUR (WK-24). While a victim is launched with a known
  attacker, the knockback streak takes the attacker's goat colour, overriding the victim's cosmetic streak
  flair (readability of "who hit whom" beats cosmetics; D-02/D-06). Flair still shows on self-propelled
  boosting. Reopen if flair unlocks lose their value in a cold playthrough.

- **2026-11-14** WEEKEND AUTONOMY (owner: "i dont want to be involved much, this project is about
  seeing what ai can do on its own"). The Studio Director makes calls that previously waited on the
  owner, logs them here, and proceeds. Standing rulings for the run: (a) `docs/COUCH_CONVENTIONS.md`
  is the controls/menu standard — it SUPERSEDES the 2026-07-19 "strip all keyboard references" rule:
  keyboard is a first-class device again with device-aware glyphs; (b) open-licence fonts (SIL OFL /
  Apache, e.g. Google Fonts) may be bundled without owner approval — licence file committed beside the
  font; (b2) the same applies to CC0 / public-domain audio (e.g. Kenney, freesound CC0) — licence
note committed in `assets/sfx/LICENSES.md`; (b3) fighter cap stays 4 (HUD corners) for the run; (c) owner rulings on feel (knockback array, camera rules, kill target) stay in force — an
  audit finding that touches them may only change what *feeds* them, documented here; (d) all work on
  branch `weekend/polish`.

- **2026-07-19** SMASH KNOCKBACK +25% AT EVERY DAMAGE LEVEL (owner ruling: "make the impact — how far
  you get knocked when someone super boosts into you — 25% stronger, for each damage level").
  `dmg_launch_mult` [1.0, 1.33, 1.66] → **[1.25, 1.66, 2.08]**, superseding the kill-zone v3 §12.3
  values. This is the sanctioned single-knob path (multiplier applied AFTER the smash_impulse_max
  clamp, BEFORE max_speed — no other lethality constant moves; hitstun triad untouched). WATCH ITEM:
  Lv0 fights now launch 25% harder, so expect shorter rounds / more ring-outs — if the next brawl QA
  pass shows rounds one-shotting, the first knob DOWN is this array (owner re-ruling), never hitstun.
  Reopen only on owner reversal or a failed lethality-pacing QA pass.

- **2026-07-19** TRIALS CAMERA FRAMES THE OBJECTIVE (owner: "consider the trial goal for the camera —
  right now it's too zoomed in so I don't know where to send the ball"). New additive GameMode seam
  `camera_focus_points()` — extra world points the cluster framing must contain, clamped to
  camera_bounds like players. TRIALS returns: REACH_GOAL → goal gates; PHYSICS_PUZZLE → goal zones +
  live ball; PRECISION_LAND → un-landed pads. DESTROY_ALL/COLLECT_ALL/SURVIVE deliberately stay
  default (scattered objectives would force a permanent full-course zoom-out). Default [] keeps every
  other mode's framing byte-for-byte.

- **2026-07-16** BETWEEN-STAGE SCORE SCREEN (owner ruling: "they show a brief score screen between levels
  before the next level is loaded, let's do that" — Duck Game intermission / TowerFall tally lineage,
  research in the task record). BRAWL-only via `GameMode.wants_scoreboard()` (TRIALS/SPORTS byte-for-byte
  unchanged): after the STAGE_END freeze the runner enters a new SCOREBOARD state — `ScoreScreen.tscn`
  (goat head + P# + colored RACE BAR toward the kill target + tally + stage delta chip, match-point red
  staging) — auto-advances after 3.4s, accept skips after a 0.8s guard. The corner-card SCORE PIPS ARE
  REMOVED (PlayerCard keeps identity+fuel; set_score/animate_score are no-op API stubs): combat carries no
  persistent score display — the between-stage tally is the reveal (Duck Game's tension device). This
  DELIBERATELY supersedes the lethality-spec ≤4.5s death→next-BOUNCE turnaround for BRAWL stage
  transitions (owner-directed; the screen is skippable). Reopen (pips back / screen removal) only on owner
  reversal; knobs: PartyMatch.SCORE_HOLD (3.4), SCORE_MIN_GUARD (0.8).

- **2026-07-16** GAUNTLET MODE REMOVED (owner ruling, verbatim: "it doesnt really work at all and i dont
  understand what the idea is for it, it doesnt seem to fit the overall plans"). Deleted: GauntletMode.gd,
  GauntletHUD (.gd/.tscn), levels/gauntlet_waves.json, mode_gauntlet.png diorama, the ModeSelect card, and
  every mode_id==&"gauntlet" branch (CharacterSelect/ModeContextChip/PartyMatch registry). KEPT: the
  gauntlet_* ARENA level JSONs + thumbs (they are Brawl arenas in the Mayhem Mile pool — only the mode died),
  and the generic wave_spawn_plan()/_despawn_bots() runner seam (mode-agnostic infrastructure; SportsMode
  docs reference the pattern). v4_gauntlet_mode.md spec stands as historical record, superseded. ModeSelect
  is now 3 live cards (BRAWL/TRIALS/SPORTS). Reopen ONLY on explicit owner request for a survival mode —
  and then as a fresh design against GAME_ESSENCE, not a resurrection of this implementation.

- **2026-07-16** LAUNCH-UNLOCKED CIRCUIT PREFIX = 3 (owner ruling: "at least 3 of the party mode circuits
  available at launch with only 4+ ones locked"). `Settings.FREE_CIRCUITS = 3` — the first 3 circuits in
  circuits.json `order` (meadow_mile/scrapworks/high_wire) are always unlocked; the_foundry unlocks by
  winning/pity-playing high_wire, mayhem_mile by the_foundry (chain unchanged past the free prefix).
  _sanitize_progression treats the free prefix as always-unlockable. Supersedes the v6 §4 "base circuit
  only" rule. Validated live: fresh-ish save shows exactly [T,T,T,F,F] + ArenaSelect ribbons match.

- **2026-07-10** CAMERA = OWNER RULES (supersedes `camera_2x_policy.md`'s action-cluster + velocity-lead +
  0.60 readability-floor model; the owner rejected that lineage ~5 times — players off-screen on wide spreads,
  frame "flying left and right"). New model (`docs/feedback/owner_2026-07-10_camera_rules.md` is the acceptance
  spec): per-level `camera_bounds` = platform-union AABB + `Tuning.cam_bounds_pad` (200); frame TARGET = midpoint
  of the extreme players' bounds-clamped positions (no weights/bias/lead — stable target = calm motion); zoom FITS
  every clamped position (no floor — an in-bounds player is on-screen 100% of frames); zoom-in cap = show ≥
  `Tuning.cam_close_fraction` (0.75) of the camera-bounds extent even when players cluster. Super-aim tight-framing
  bias and P1 weight REMOVED (the wide stable frame keeps the fuse readable). CameraController smoothing unchanged.
  QA (motion evidence): worst-case spread 0/120 off-screen violations; clustered zoom cap respected to the pixel;
  live 4-bot combat on grassy_expanse + foundry_press_row 0/559 violations, 0 fast reversals, max pan ~2100px/s
  one-directional. Solo TRIALS now shows most of the course (aligns with v10's "see the whole course" fantasy).
  Trade-off accepted BY OWNER RULE: at full wide spread bodies render smaller than the old 63px readability floor.
  NOT owner-accepted yet — needs his eyes; reopen knobs are cam_bounds_pad / cam_close_fraction / CAM_MARGIN, never
  a return to cluster framing without an owner ruling.

- **2026-07-10** TRIALS COMPLETION MODEL = PICO-PARK BINARY (owner ruling 2026-07-06, spec
  `docs/specs/v10_trials_completion_model.md`, built + QA'd + committed today). SUPERSEDES v7's TIME/MEDAL/PAR
  layer entirely (medals, par, best-time, fall penalty: REMOVED from code, HUD, and course JSON — the
  "movement-bot medal tuning" backlog task is DELETED, not deferred). A course is COMPLETE or not; a fall is a
  weightless respawn; the course completes when EVERY living participant is done (sticky per-player latch).
  REACH_GOAL + SURVIVE ship full multi-player-parallel; the 4 object-mutation types ship SOLO (per-player
  instanced objects = named future pass). v7's objective-type framework STANDS. QA vs v10 §7: R-PARITY/R-NOCLOCK/
  R-FALL/M-ALLHOME(N=2,3)/M-STICKY/M-WAITFORDEAD/M-SURVIVE all PASS. Two REAL bugs found+fixed in GoalGate during
  QA: (1) stale pre-combat positions latched the fresh gate during the stage-load→respawn window (campaign
  course_04 auto-cleared because course_03's goal lies inside course_04's gate rect) — latch is now an overlap
  POLL gated on state==COMBAT; (2) the physics overlap list is one step stale after a teleport (a respawning
  player's corpse-at-gate latched on the respawn frame) — latch now also requires current-position-inside-rect.
  Reopen (timers/medals) ONLY on explicit owner reversal; if courses feel too easy/hard the knob is course
  geometry/hazard rhythm, never a clock. Watch item C-CAM: >1-screen player spread renders far players as edge
  arrows (camera max-zoom contract) — author parallel courses screen-scale-aware. Polish follow-up: pause menu
  has RESTART (whole set) + QUIT; a per-COURSE restart would be kinder.

- **2026-07-06** CREATIVE-DIRECTOR FULL-GAME VERDICT (`docs/feedback/cd_2026-07-06_fullgame.md`): **SHIP-class, short FIX
  punch-list, NOT rethink** — a cohesive, purchasable party brawler, no regressions from the UI/art/content waves. BRAWL
  delivers the full fantasy (bounce→fly→aimed super-smash→off-screen ring-out→SD); front-end is Mario-Kart-tier; motion health
  clean everywhere. PUNCH-LIST (acting on the autonomous-safe items now): (1) FUN-CRITICAL — a dirty DEV save had MUSIC=0%, so
  every playtest ran ON MUTE → repair the dev save + verify audio actually fires (the subjective MIX still needs a HUMAN LISTEN
  — flagged for owner, AI can't hear); (2) SPORTS-to-10-goals too long vs the 10-30s pillar → lowering Sports goal target to ~6
  (BRAWL kill target left at owner-set 10); (3) progression save could show a later circuit unlocked while its predecessor is
  locked (dirty save + missing guard) → add an unlock-chain integrity guard that self-heals. FLAGGED FOR OWNER (not auto-changed):
  BRAWL match_target_kills — owner-set 10, but CD AND QA independently recommend ~7 for the one-more-round feel; Trials medal
  times are PROVISIONAL pending a movement-bot tuning pass. Minor/later: Gauntlet solo default 1 life is harsh; minefield ceiling
  mines under-trigger; Trials SURVIVE/PHYSICS archetypes express flight-required as dodge/aim rather than traversal (per v7, ok).

- **2026-07-05** ART-DEBT PAYDOWN EXTENDED beyond hazards to ALL code-drawn gameplay BODIES (same owner
  no-code-drawn-assets rule). Audited `src/entities/` for `draw_circle/draw_rect/draw_polygon`; the true
  BODY offenders (vs legitimate telegraph/VFX/particle draws in RingOfFire/StormBall/PowerupBubble shell/
  GoalZone glow/LandTarget reticle) are: the SPORTS BALL (Ball.gd — the whole mode's focal object), the
  BREAKABLE CRATE (DestructibleBlock.gd), and the trials TOKEN (Pickup.gd). Generated Glossy Toybox sprites
  for all three → `assets/objects/{ball,crate,token}.png` (new `assets/objects/` home; crate needed keyout
  --tol 45 for a fake baked checkerboard). Plus the two remaining hazard bodies: `assets/hazards/
  wrecking_ball.png` (falling_debris + MovingHazard pendulum) and `flatbed_cart.png` (moving_platform
  vehicle). All 5 committed. Wiring: hazard bodies (wrecking_ball/cart) + object bodies (ball/crate/token)
  wired in two serialized gameplay-programmer passes (one game instance at a time). After both, NO code-drawn
  object body remains — only intended telegraph/VFX. Part of Task #7.

- **2026-07-05** KNOWN DEBT (owner-flagged) — the 5 gimmick hazards render their BODIES via `_draw` CODE
  (hammer blade/arm, crusher heads, debris chunks, bomb/mine, destructible), a deliberate de-risk to prove
  MECHANICS fast, but it bends the strict no-code-drawn-assets rule. RESOLUTION: generate Glossy Toybox
  SPRITES for each hazard body (+ moving_platform/vehicle) via the ChatGPT paste-edit pipeline and wire them
  as textures (replace the `_draw` body). Transient TELEGRAPH overlays (swept-arc danger guide, fuse glow)
  MAY stay code VFX (consistent w/ existing juice/particles) — only the OBJECT bodies must be real art.
  High-priority; clear before ship. Task #7.

- **2026-07-05** CONTENT INITIATIVE FANNED OUT ACROSS ALL 3 MODES (owner vision realized). Built on the 5
  shared lethal hazards: BRAWL = MAYHEM MILE wild circuit + random-draw rotation + unlock progression;
  TRIALS = 6 objective types (Survive/Destroy-all/Physics-puzzle/Collect/Precision + Reach-goal) w/ proof
  courses (the owner's hammer-vigil/breakout/ball-cannon); SPORTS = 5 pitches calm->chaos (center/box/
  long_haul/hammer_yard/scrapheap) via a court-set w/ unlock gates, strict mirror-symmetry (hammer_yard
  fairness confirmed by bot-match variance, not one-sided). `Ball.receive_hazard_impulse` + hammer-whacks-
  ball wired. Specs v6-v9. BACKLOG (clearly scoped): moving_platform (the one hard solid-collider mechanic),
  fuller circuit/course/pitch batteries (the_bowl/minefield/the_crusher, v7's full 8 courses, more circuits),
  always-on-hazard pre-combat lethality fix (gate on combat_started / raise spawns), Sports court-select UI,
  cumulative-kill cosmetic unlock track, CD#7 polish (menu arena-thumbnails + mode-icons, Trials medal tuning).
  PROCESS NOTE: a build agent stalled TWICE in a "launch background fairness-sweep then end turn waiting"
  loop; the lead took over + validated with a bounded bot-match sample. Watch for this antipattern.

- **2026-07-05** PARTY CONTENT LOOP SHIPPED (owner initiative). 5 LETHAL gimmick mechanics built +
  validated (spinning_hammer, destructible_block→COLLAPSING ARENA, crusher, falling_debris, bomb/landmine
  — all reuse one contact→`kill("ring_out")` pattern + phase-clock oscillator + self-render telegraphy +
  LevelLoader wiring; dodgeable, telegraphed, self-fall/knock-in credit, no fenced constant). First WILD
  circuit **MAYHEM MILE** (renamed from "the_gauntlet" to dodge the GAUNTLET-mode clash) — 8-stage
  escalating chaos, 12-level `pool` drawn 6 tier-sorted per play. UNLOCK PROGRESSION: Settings
  [progression], mastery-first + pity (win circuit N or play 3× → unlock N+1), unlock chain from
  circuits.json `order`, ArenaSelect locked cards + one-shot celebration, persisted. Full loop = hazards →
  wild circuit → random draw → unlocks. `Ball.receive_hazard_impulse` added (unblocks Sports hazard
  pitches). DEFERRED: moving_platform (hard solid-collider), Trials challenge types (v7 — hazards ready),
  Sports hazard pitches (v8 — ready), cumulative-kill cosmetic track. Specs v6-v9.

- **2026-07-05** HAZARD DOCTRINE UPDATED (owner ruling): gimmick hazards are **LETHAL by default**, NOT
  recoverable-shove. Rationale: in a game where you die every ~5s, a non-killing hazard is meaningless
  scenery; a hammer that KILLS on contact (dodge-or-die) is the comedy + tension — death is the punchline.
  This RELAXES the 2026-07-04 moving_hazard "shove not kill" rule to a per-hazard choice (the wrecking_yard
  pendulum stays non-lethal by ITS design; new gimmick hazards kill). Lethal-hazard requirements: (a)
  TELEGRAPHY — learnable rhythm/windup so it's avoidable with SKILL, never a random unfair instakill; (b)
  FAIRNESS — an escape beat, everyone faces it symmetrically; (c) CREDIT — hazard-kill w/ no attacker =
  uncredited self-fall (INV-9, no invented environment scorer); knocked-into-hazard credits the knocker via
  the 6s ring-out window. New headline archetype: **COLLAPSING ARENA / LAST-ONE-FLYING** (all ground erodes
  -> jetpack survival scramble). Feeds `docs/specs/v6_party_gimmicks_circuits.md`.

- **2026-07-05** CD VERDICT #7 = **FIX** on the complete four-mode game. The whole holds together as ONE
  cohesive, shipped-quality product (front-end + Herd cast + circuits + 4 modes); BRAWL delivers the full
  fantasy (best), GAUNTLET a solid solo hook (2nd), TRIALS a clean change-of-pace (thinnest — no smash/kill;
  medal times still unverified), SPORTS best-concept/worst-execution. MUST-FIX #1: SPORTS bot play is
  systematically one-sided (team 1/BLUE won EVERY match 5-0/5-2; human lost 2-3) — a fun/fairness failure in
  the most-played (bot-filled) config; being fixed now. Prioritized next: (1) Sports bot fairness+goal-intent
  [in progress], (2) menu art (arena thumbnails + mode-card icons — biggest "tech-demo" tells), (3) verify
  TRIALS medal times (human/bot), (4) GAUNTLET G-BOTFOCUS free-clears, (5) DO NOT build Puzzle yet. Minor:
  Sports match-end zoom framed empty net; Gauntlet banner overlap; confirm gamepad-A activates the shell.
  Also caught: Sports w/ empty single_arena_path -> ball falls through world (configure fallback bug; fixing).
  Record: `docs/briefs/` cd verdict #7 (screenshots tools/out/cd_*.png).

- **2026-07-05** SPORTS mode COMPLETE (Phase 4 mode #4). 2-team bounce-ball into goals; new `Ball` entity
  (StormBall physics clone, weapon-stripped, self-driven from player contact ×2 on super/hitstun; never a
  weapon), `GoalZone`, `SportsHUD`, `sports_court.json`; goal = a runner stage. ONE new additive hook
  `on_stage_ready()->pass` (spawns the ball prop; BRAWL/TRIALS/GAUNTLET no-op -> 0 balls, parity verified).
  Validated: ball drive/power-shot, goal->score(soccer)->kickoff, team win at cap, no elimination; 3-mode
  regression clean; no fenced constant touched. **The game is now FOUR modes** (Brawl/Trials/Gauntlet/
  Sports). Spec `docs/specs/v5_sports_mode.md`. QA-flag: full bot-vs-bot rally/feel/motion-health match
  not yet watched (fun-verification pending); flight-required by geometry; 1v1 default (2v2 supported).

- **2026-07-05** GAUNTLET mode COMPLETE (Phase 4 mode #3). Survival vs escalating bot waves; waves as
  runner stages; data-driven `gauntlet_waves.json`; shared defender-life pool; score=highest wave;
  GauntletHUD. ONE additive runner hook `wave_spawn_plan()->[]` (BRAWL/TRIALS untouched) drives
  `_despawn_bots`+wave spawn in `_begin_stage`. Validated: waves 1-3 spawn/escalate, DEFEAT ("OVERWHELMED
  — REACHED WAVE N") fires; BRAWL + TRIALS regression clean; parse clean; no Tuning touched. The game is
  now THREE modes (Brawl / Trials / Gauntlet). Spec `docs/specs/v4_gauntlet_mode.md`. Backlog: victory
  runtime-drive (logic verified by inspection + symmetric to defeat), G-BOTFOCUS credited-kill-share measure.

- **2026-07-05** TRIALS mode COMPLETE (first new mode; Phase 4 pillar #1). `TrialsMode` (solo, reach-goal,
  fall=respawn+2s, medals) proved the GameMode seam scales with ONE additive hook (`polls_goal()`);
  BRAWL unaffected. Data-driven 5-course campaign (`levels/course_sets.json` + `levels/courses/*.json`):
  Tank Run / Fuel Line / Stepping Stones / Pendulum Pass / The Climb — escalating, each a distinct
  movement lesson, all flight-required vs current Tuning, validated in-engine (load/order/clear/summary).
  KNOWN: medal times are movement-math estimates (no human/movement-bot clean run yet) — clearable with
  headroom, tighten later (candidate: a movement-capable Trials bot = SOTA "bots as feel instruments").
  Remaining Phase-4 modes: Gauntlet (survival vs waves), Sports (bounce-ball), Puzzle.

- **2026-07-05** CAMERA left/right oscillation FIXED (owner-reported). Non-super framing fit only the
  combat-active cluster (extent = subset), so with 2 players each side it swapped which pair it framed.
  Now frames ALL living players' AABB (clamped to CAM_MIN_ZOOM); pan still leans to action via the
  weighted-cluster velocity-lead; super-aim tight framing unchanged. Verified: 0 living players off-frame
  across live 4-player samples. `PartyMatch._update_camera`.
- **2026-07-05** PHASE 2 COMPLETE — goat/ram roster now plays differently (feel deltas) + validated.
  QA verdict TUNE (non-blocking): all invariants held (super kills Butch at the 0.90 kb-taken floor,
  flight still required for Pogo/Puff at 1.08 apex, motion-health clean, Billy=Standard=baseline, no
  dominant pick — baseline Billy co-top). Applied the one QA tune: Puff air_control 0.88->0.92 (was the
  strictly-worst pick via void self-falls). Data-driven CharacterProfile, base Tuning untouched. Records:
  QA report + `docs/specs/v2_character_feel_deltas.md`. Backlog: all-six readability gate (spawn 6 in a
  match), longer motion watch of Butch stuck / Ziggy underside (both <1/stage, not the pathology).

- **2026-07-05** PHASE 1 SHIPPED — front-end shell **UI/UX verdict = SHIP** (Mario-Kart bar cleared) +
  art-director FIX list all cleared. A complete goat-themed front-end: MainMenu/ModeSelect/Character
  Select(showcase)/ArenaSelect/Options/PauseMenu, one springy menu system, gamepad-first focus, screen
  transitions, all on `GameConfig`+`GameMode`/`BrawlMode` (BRAWL plays as before by default). The Herd
  cast (6 goat/ram sprites) live in-engine + character-select. Clean character-free title backdrop.
  Non-blocking backlog: plain-button focus accent-border (§1.3.3), confirm Vex title bobber cycles, Vex
  corkscrew horns, squash/charge poses (art pass #2), per-level arena thumbnails, goat logo/key-art,
  match-end REMATCH/QUIT driven-to-MATCH_END verification, all-six readability gate (spawn 6 into a match).
  Records: `docs/briefs/frontend_ux_spec.md` (SHIP), `character_art_bible.md` (FIX cleared).

- **2026-07-05** SCOPE CORRECTED + STUDIO REORG (owner). Prior "GAME COMPLETE" was wrong — it certified
  the core versus loop (~25%), not the game. Real bar = TowerFall/Duck Game. Plan: `docs/ROADMAP.md`
  (Phase 1 shell+config+modes → 2 roster → 3 circuits → 4 modes → 5 progression). New **ui-ux-designer**
  role created (`.claude/agents/ui-ux-designer.md`) with approval authority over every screen; UI bar =
  Mario Kart. Art via ChatGPT pipeline (owner directive).
- **2026-07-05** GOAT/RAM CAST LOCKED + un-GATED + SHIPPED (art pass #1). The 2026-07-03 goat-identity
  ADOPT-STAGED gate is superseded by owner directive making goat/ram THE game identity; the un-charged
  super already validated as the kill move (CD #4-#6). Cast = "the Herd" (`docs/briefs/character_theme_
  bible.md`): Pogo(pink,MASCOT)/Butch(blue ram)/Ziggy(green ibex)/Puff(yellow sheep)/Vex(purple markhor)/
  Billy(orange billy). All 6 idle sprites generated (ChatGPT, self-contained prompts — file:// attach is
  blocked so no ref image; style held via prompt) + placed in the `bouncer_<color>_idle` slots + verified
  in-engine (4 in-use goats render clean at gameplay zoom, HUD icons too). Horns bone `#F2E6D0`, additive
  on the existing blob/collider. Old pink-blob squash retired (goat squash/charge = art pass #2).
  Art bible: `docs/briefs/character_art_bible.md`. Full-6 readability gate pending char-select.
- **2026-07-05** PHASE 1 FOUNDATION BUILT (non-visual) + BRAWL parity-verified. `MatchConfig` (Resource)
  + `GameConfig` autoload + `Settings` autoload (user://settings.cfg, applies buses+window on boot) +
  `GameMode` seam with `BrawlMode` = verbatim extraction of PartyMatch rules; PartyMatch is now the
  generic runner reading GameConfig. `main_scene` → `ShellRoot.tscn` (boots straight to brawl for now;
  styled screens await the UX spec). Parity: clean parse gate, 4 players / kills-to-10 / rotation / SD
  byte-identical. Deviations: `GameConfig.match`→`match_config` (reserved keyword); Settings volume is
  baseline-preserving (Music stays −8dB) not literal 0dB. Specs: `docs/specs/v1_frontend_shell.md`,
  `docs/briefs/frontend_ux_spec.md`.

- **2026-07-04** GAME COMPLETE — capstone integrated smoke = **SHIP, zero must-fix**. Full 11-level
  roster (islands_void, grassy_expanse, drop_chamber, the_spine, twin_chasms, the_cliff, atoll, spires,
  bumper_gauntlet, the_ascent, wrecking_yard) all load/render/rotate; 100% off-screen kills everywhere;
  motion-health clean (underside_boosted bug metric 0 on 10/11); camera zoom-pump FIXED; moving-hazard
  wrecking_yard passes (no hazard-as-killer); pacing snappy; SD banner never negative; readability + bug
  hunt clean (120fps, 0 orphans). Owner concerns all addressed (camera "flies around" → follow-targeting
  + zoom-smoothing; bot head-banging → obstacle-aware ascent + motion-health gate). Non-blocking polish
  backlog only: generate bumper_post.png (grey placeholder — graceful, pre-existing art backlog);
  larger-sample wrecking_yard left-death bias check; watch the_ascent occasional underside_boosted;
  trivial hazard_assisted cross-stage carryover cleanup; sunny-cluster visual signature; audio VO/
  per-powerup SFX. Record: `docs/briefs/cd_verdict6_2026-07-04_complete_build.md` + the capstone smoke.
- **2026-07-04** MOVING-HAZARD FEATURE APPROVED (stretch, additive — `docs/specs/v1_moving_hazard.md`)
  for the `wrecking_yard` 11th level. A KINEMATIC pendulum shove-hazard that reuses the existing SHOVE
  path (`receive_shove`/`_soft_separate`, clamped ≤ soft_bump_max 700) with **NO hitstun/sting/damage**
  — so a shoved player keeps control + can recover (a hitstun-hazard would be an unrecoverable void
  instakill, violating the through-line + recovery gamble). Credits NOBODY directly: reuses the 6s
  ring-out window (tag-then-void = credited; pure hazard shove = correct uncredited self-fall; no
  invented environment scorer, INV-9). New level-JSON `moving_hazard` object type + `Player.receive_shove`
  + `EventBus.hazard_shoved` + a round_stats field — all ADDITIVE, touches NO fenced constant (change-
  control gate satisfied; the §2 credit audit is the artifact). De-risked build order: shove-contact
  path → static shove-plate fallback → pendulum+telegraphy → LEVEL_POOL last. A static elastic-bumper
  version is DO-NOT-SHIP (bumper_gauntlet clone) — defer the level rather than pollute the rotation.
- **2026-07-04** CD VERDICT #6 = **SHIP** — the COMPLETE build is couch-ready. Milestone: the core game
  is feature-complete + shipping-quality. All four fantasy verbs confirmed hands-on (flight REQUIRED:
  fuel=0 falls in / boost survives; super-smash reads via charge+aim+blast VFX; credited kills 76%,
  up from #5's 59%; motion clean — stuck 1.48s/15 stages, head-banging gone, exploit fix holds). Audio,
  VFX telegraphy, 10 themed distinct-kill-shape levels, match-end/rematch, powerups all land. 3
  NON-BLOCKING last steps: (1) match pacing under all-bot 1-life melee is fast (5-8s stages, lots of
  inter-stage ceremony) — sanity-check with human pace + confirm 10-cumulative/1-life is the sweet spot
  (top "one more round" tuning risk, not a break); (2) the 4 sunny-blue levels want a stronger visual
  signature beyond sky tint (reserved generated-tileset option); (3) verify the stage-end delta banner
  never shows an all-negative survivor -1 in clean play (likely a force-load artifact). Record:
  `docs/briefs/cd_verdict6_2026-07-04_complete_build.md`.
- **2026-07-04** PROCESS GAP CLOSED (owner-flagged) — bots head-banged platform undersides (dumb
  motion) and it shipped uncaught because ALL bot validation measured OUTCOMES (kill%/off-screen%),
  never MOTION quality; stats hide motion, screenshots are stills, bots never complain. GAME_ESSENCE
  warned of this exact blind spot but we only wrote the warning, never a gate. DECISION: validate
  felt/motion quality as NUMBERS — add a permanent bot-motion-health probe (stuck/no-progress episodes,
  downward-normal underside-bounce count, blocked-ascent flag) to the QA feed, and make "watch bot
  MOTION + report locomotion pathologies" an explicit QA obligation (not just outcome stats). Fix the
  pathing (obstacle-aware ascent) AND build the detector so this class is caught automatically.
  Memory: [[gottabounce-validate-motion-not-just-outcomes]].
- **2026-07-04** 10-LEVEL VARIED CIRCUIT COMPLETE (v1_level_circuit.md) — islands_void, grassy_expanse,
  drop_chamber (enclosed_hole drum), the_spine (ridge), twin_chasms (two-void), the_cliff (asymmetric),
  atoll (radial well), spires (verticality), bumper_gauntlet (interior pinball), the_ascent (dual
  vertical blast). Each in-engine validated + distinct kill-shape/feel over the shared off-screen-kill
  through-line. Reusable render infra added: per-level `kill_shape` + `backdrop` (enclosed/open_sky)
  modes. wrecking_yard (moving hazards) deferred to a stretch 11th level. THEN: theming pass + circuit QA.
- **2026-07-04** CD VERDICT #5 = **SHIP** — islands_void flagship kill-fantasy gap CLOSED (credited
  kills 59% vs 41% uncredited, flipped from verdict #4's ~25/75; 79% of kills go off-the-bottom into
  the void; real hands-on smash-off lands + attacker survives; knocked-off bots actively recover).
  RULINGS: (1) the WHIFFED super is **ACCEPTABLE committal risk** (only a down-aimed-near-rim whiff
  self-ringouts; flat/up whiffs carry safely; genre-standard, ~1/stage) → the whiff-arrest fix
  `v1a_super_whiff_safety.md` is OPTIONAL BACKLOG, not built; the fenced `super_boost_impulse_full`
  stays untouched. (2) The CAMERA follow-cluster-with-readability-floor concept is CORRECT (owner ask;
  damped pan, no hard cuts) — keep it; refine follow-TARGETING only (weight local human in-frame +
  cluster hysteresis + no empty-geometry framing), non-blocking. GREEN LIGHT to build the 9-level
  circuit on this template. Follow-ups the circuit inherits: P1 void render is zoom-dependent (extend
  dark fill/AO under inner islands before ×10); P2 ring-out credit-window inflation (idle-survivor
  artifact). Full record: `docs/briefs/cd_verdict5_2026-07-04_islands_fixed.md`.
- **2026-07-04** CD VERDICT #4 = FIX on the integrated flagship (islands_void + audio). Concept
  validated (fly REQUIRED, void reads lethal, recovery real, audio is a real finished-game layer),
  but the KILL FANTASY fails: ~75% of deaths were uncredited self-suicides (killer=-1), not credited
  smash-offs. Root cause found — **the super impulse (2800, tuned for the 2×-WIDE grassy arena)
  OVERSHOOTS the narrow 520-640px islands and self-ringouts the ATTACKER**; the kill move doubles as
  a self-destruct near the void. DECISION: fix flagship BEFORE building the circuit (all 9 new levels
  would inherit the seam). Fix approach — GEOMETRY FIRST (widen islands to give the super forward-carry
  runway; keep gaps flight-required), MEASURE killer=-1 share, and escalate to an arena-relative super
  ONLY if geometry can't fix it (the drain-all super constant stays fenced unless data forces it).
  Also P2: `_classify_blast_edge` was blind to void-floor kills (bucketed them "pit"), so component QA
  passed while integration failed — being fixed via a per-level kill_shape field. Record:
  `docs/briefs/cd_verdict4_2026-07-04_islands_audio.md`, `docs/specs/v2a_kill_shape_void_floor_addendum.md`.
- **2026-07-04** ARENA DIRECTION DECIDED (owner) — **islands-over-a-void is the PRIMARY/default kill
  shape** (edges/void = off-screen kills = the "smash rivals off the screen" fantasy; resolves the
  central-pit-dominance finding — 3 independent analyses converged, CD verdict #3). BUT levels are
  NOT a monoculture: **different levels can have different STYLES/gimmicks**, as long as the kill
  identity stays "knock people off/through into a blast void." Owner's concrete seed: a chaotic level
  fought **inside a CYLINDER with a hole in the bottom you try to knock people through**. So: the
  ~10-level circuit = varied styles/themes/gimmicks over a shared off-screen-kill through-line; the
  current central-pit `grassy_expanse` survives as ONE variant ("chase/big map"), not the flagship.
  Full record: `docs/feedback/owner_2026-07-04_arena_variety.md`. Build: a new islands-over-void
  flagship arena → then varied circuit levels.
- **2026-07-04** AUDIO GREENLIT + SOURCING DECIDED (owner). Wire an AudioManager/SFX-bus architecture
  and add SFX (bounce/boost/smash/impact/ring-out/super/powerup/UI/announcer) + music. Sourcing:
  **reuse from the existing SFX library at `D:\Dropbox\MyGames\SamuraiRobot2.0\assets\sounds\fx`
  (207 files)** for anything that fits, **find CC0/online packs or GENERATE** the rest. Music library
  already in-repo (`assets/music/`: 7 mp3 + title.wav from session 1). Record:
  `docs/feedback/owner_2026-07-04_arena_variety.md` (audio section). The absent audio is the loudest
  remaining "not a finished game" gap (CD passes) — high-priority once the arena flagship lands.
- **2026-07-03** STUDIO PROCESS UPGRADE (owner-prompted, after the too-tight-arena miss slipped
  every role): root cause = the studio verifies COMPONENTS against SPECS but no role reasons from
  the game's ESSENCE about whether the INTEGRATED experience delivers the fantasy; briefs stated the
  game's facts but never made "is the core fantasy happening?" a required check (e.g. the level-
  designer brief never said "flight must be required to traverse", and pointed at a non-existent
  docs/ARCHITECTURE.md). Fixes: (1) NEW `docs/GAME_ESSENCE.md` — required reading for all roles,
  turns the fantasy into per-role fantasy-fit OBLIGATIONS + a first-principles "played as a human,
  is the core fantasy happening?" checklist; (2) NEW role `creative-director` (player advocate) — the
  holistic critic of the integrated build, the structural stand-in for the absent human playtester;
  (3) STUDIO.md loop gains a mandatory fantasy-fit pass; (4) level-designer brief now REQUIRES a
  movement-tool-per-gap analysis proving flight is required (+ schema-ref bug fixed). Standing
  lesson: bots don't complain, specs describe mechanisms, specialists optimize slices — guard the
  integrated experience explicitly.
- **2026-07-03** GOAT/RAM IDENTITY UN-GATED — now a GAMEPLAY lever, not just cosmetic (owner). The
  earlier "adopt-staged, wait until the super-fantasy validates" gate (art_goat_identity_eval) is
  MET (hit-solidity + recovery gamble built), AND the owner added a new gameplay argument: a taller/
  rectangular (ram) body vs the current short ball changes WHERE on the body you get hit → richer
  hit-solidity sweet-spot variety (head/center/feet become literal, vs the circle's velocity-only
  solidity). That its gameplay implication went unexplored is itself an instance of the process miss
  above. Decision: PROTOTYPE the taller/ram shape as a real gameplay experiment (non-circular
  collider + solidity adapted to vertical hit-position + placeholder taller sprite), playtest the
  solidity variety. Scope honestly: collider-shape change touches physics + art, so it's a deliberate
  slice, not a toss-in. Sequence: alongside/after the circuit + combat re-QA.
- **2026-07-03** MATCH/COMBAT REDESIGN (owner directive, resolves the recovery-gamble-vs-pacing
  fork) — full record `docs/feedback/owner_2026-07-03_lives_damage_killrace.md`. (1) **No round
  timer; LIVES-based, default 1** — stages end by elimination, Duck-Game-fast churn. (2) **SUDDEN
  DEATH removed as a timer/laser mechanic; SD is ONLY a simultaneous double-KO** (2 players lose
  last life within 0.5s). (3) **MATCH = Duck-Game kill-race to 10–15 kills across FREQUENTLY-
  ROTATING levels** (replaces first-to-10-rounds-on-one-arena). (4) **DAMAGE SYSTEM adopted with
  exact params** (supersedes the compounding sting + sets the earlier "transient vulnerable state"
  decision's values): Lv1 after 1 hit (slow red pulse, 8s heal) → +33% launch; Lv2 if hit while
  Lv1 (fast pulse, resets 8s) → +66% launch. (5) **Edge-relative lethality:** dead-on hit near the
  level edge kills; mid-stage doesn't; damaged players fly further → out; fuelled players fly back.
  (6) **Kill zone level-relative** (scales with level width). DISSOLVES the SD-rate tension → the
  ≤25%/≤40% SD target + test-31 are MOOT. KEEPER: hit-solidity launch, credit fix, edge kills,
  runway (now level-relative). Reopen only with owner input. Spec pass routed to game-designer.
- **2026-07-03** COMBAT PACING BAR RECALIBRATED for the recovery-gamble design (spec
  v0_kill_zone_recovery.md §5.2/§9/§11). QA proved the recovery gamble (owner's survivable-knock
  ask) structurally pins SD ~50% and the launch-magnitude lever is refuted for pacing. Ruling:
  (1) SD target ≤25% → **≤40%** + kill-decided ≥60%, GATED by new test 31 (SD rounds must be
  active climaxes: median supers ≥12, ≤27s — stalls still fail). Rationale: ≤25% was set for the
  pre-recovery knocks-kill model; the owner reversed that premise, so longer rounds are intended
  and SD-as-lasers-closing is a climax not a failure — but guarded against stalls. (2) The STING
  becomes the executioner via COMPOUNDING follow-ups (30/52.5/75 at s=1 within 1.5s), NOT the
  refuted flat sting-up; isolated sting/glance-0 unchanged so the gamble holds. (3) kill_credit_
  window 2.5→4.0 (persist through launch state; cap 6.0) — scoring fix for mis-attributed
  failed-recovery kills. Launch-floor is a FEEL knob, never a pacing lever. This is the studio
  choosing "let recovery drama breathe + guarantee SD rounds are exciting" over "tight fast rounds",
  in line with the owner's movement-feel thesis. Reopen if owner wants tight pacing over the gamble.
- **2026-07-03** DAMAGE MODEL DECIDED — transient "damaged/vulnerable" STATE, not persistent %.
  Owner picked the reeling-window form: a character pulses RED when damaged (read on the body, not
  a HUD meter) and SLOWLY HEALS; while damaged it is more launchable → run-and-chase dynamics
  (finish the wounded before they heal / flee to survive). Persistent Smash-style accumulation
  REJECTED (conflicts with no-HP identity, competes with fuel, whittling meta). Guardrails: stays
  transient + heals FULLY + non-stacking (must not become the rejected HP model); watch flee-to-
  heal vs Pillar 2. THE open dial = heal duration (~1–2s juggle window vs ~4–8s flee/chase state;
  owner leans long). SEQUENCING: next slice AFTER `v0_kill_zone_recovery.md` lands+validates (it's
  built on the hit-solidity mechanic now in build) — depth-first, do not spec against an unproven
  base. Full record: `docs/feedback/owner_2026-07-03_kill_zone.md` Idea B resolution.
- **2026-07-03** KILL ZONE TOO TIGHT — OWNER FEEDBACK, lethality sign-off HELD, spec §2.4 reopened
  (`docs/feedback/owner_2026-07-03_kill_zone.md`). Owner watched gameplay: a single hard knock
  (even straight up) kills instead of arcing back; angled knocks are never survivable-with-fly-back;
  the recovery gamble is missing. Diagnosis: super (2800) overshoots top bound (−950) by 500–800px,
  and smashes — licensed only to super-speed attackers, scaled ×1.35 — land at ~3000–4000 impulse,
  one-shotting at any angle (bounds-widening alone can't fix). Fix model: kills = FAILED RECOVERY,
  not tight walls (wider bounds + softer/capped smash impulse + camera follow; lasers stay backstop).
  Reconcile vs §2.4 (tightened bounds to fix kill-rarity — don't blind-revert). Re-run lethality QA
  after: the 29-round metrics were measured against geometry the owner says is wrong.
- **2026-07-03** t15 RULING APPLIED → spec v2.2 (`docs/briefs/edge_guard_t15_ruling.md`). Edge-guard
  criterion split: t15a (idle-P1 floor ≥2/10, ships — PASS 2.07) + t15b (all-L4/human ≥3/10,
  follow-up in feel campaign, non-blocking). ≥3/10 was mis-set for the idle-P1 / L2-L3-L4 field;
  both tuning levers to reach it regress pacing. Not goalpost-moving — the skill bar is preserved,
  relocated to the harness where edge-guarding actually lives.
- **2026-07-03** §2.3a DRY-REFLECT FIX COMMITTED + `smash_sting_fuel` 30→40 REJECTED. QA
  (idle-P1, spec §9 harness, 29-round aggregate) confirmed the fix is a net win: kill-decided 72%
  (PASS), median 16.0s (PASS), SD 28% (marginal — one round over ≤25%), edge kills 2.07/10 (up
  ~5× from the pre-fix 1/23, short of ≥3/10). A prediction-first `smash_sting_fuel` 30→40
  experiment fixed edge kills (3.64/10) but regressed SD to 41% and kill-decided to 59% —
  **refuting the spec §2.4 "edge-lethality cascades into lower SD" assumption.** Not adopted.
  Diagnosis: SD rounds resolve with all 3 kills (not stalemates) but slowly (22.5s vs 12.9s), so
  the residual gap is late super→kill conversion. Next lever for t15 is the bot `edge_guard`
  dial, NOT a physics constant. Lethality v2.1 = fix landed, full 21-criteria sign-off still open.
- **2026-07-03** BOT `edge_guard`-UP REJECTED (2nd t15 experiment). Raising edge_guard (L2 0→0.3,
  L3 0.3→0.6, L4 0.7→0.9) to lift off-stage kills did the opposite: t15 → 1.58/10 (down), SD 58%,
  kill-decided 42% — over-committed edge-guarders whiff and drag rounds. Reverted, not adopted.
  With BOTH natural levers (sting, edge_guard) now refuted, closing t15 (edge-guarding 2.07 vs
  ≥3/10) is escalated to the game-designer as a bar-calibration / mechanic question — no more
  blind knob-turning (methodology: stop when the obvious mechanisms are exhausted).
- **2026-07-03** OPERATOR SKILL LIBRARY added under `.claude/skills/` (16 skills) as the studio's
  onboarding/runbook layer for cheaper future sessions. Authored parallel, 3-way reviewed, fixed.
  Non-load-bearing on gameplay; documents ground truth as of HEAD and routes all change through
  the existing change-control doctrine (no new gates, no routing around STATUS/DECISIONS).

- **2026-07-03** BUMPER/BOUNCE RECOVERY GATE RULED (v2.1 fix to combat lethality, closes QA
  re-verification FAILs 11/13/14/15): governing principle **"hitstun ends by TIME, never by
  touching a surface."** Root cause was fix-round 587d0a1 making `_on_bounced()` unconditionally
  refund fuel + clear hitstun on every bounce, so a bumper 660px inboard of the kill line
  auto-saved every edge-bound smash victim. Ruling: if a player is currently in
  opponent-inflicted hitstun (`_stun_timer > 0.0`) at the moment of surface contact, the contact
  is a **dry reflect** — the physical bounce/ricochet still resolves (no clipping), but fuel is
  NOT refunded and hitstun is NOT cleared; it expires on its own clock as before. Neutral
  (non-stunned) contact is unchanged, which is what preserves the owner's wall-return shot intact
  (that move never involves hitstun by construction). `fuel_per_bumper` stays 20.0 — not raised,
  not lowered; only the stunned-case gate was the bug. A bumper-reflected stunned body remains a
  licensed smasher per the existing §2.1 rule and `_stunned_by` pairwise immunity already prevents
  it from re-hitting its own launcher — accepted as intentional Pillar-3 pinball chaos, now
  earned rather than free. The buffered-super-through-empty-tank behavior was reviewed and kept
  as-built (it re-arms every held frame within `input_buffer`, cannot fire off a dry reflect since
  a dry reflect produces no fuel — not an exploit). Applies uniformly to both bumper and tier
  bounces (no per-surface special case). Spec: `docs/specs/v0_combat_lethality.md` §2.3a (v2.1).
  New QA criteria 6c (dry-reflect kill retained) / 6d (wall-return shot still fires) lock this in.
- **2026-07-03** GOAT IDENTITY EVAL COMPLETE — verdict **Adopt-staged**: horns are a cheap,
  on-brand, minimal-delta upgrade (add horns to existing blob ref sheet, no anatomy/style pivot)
  that strengthens the super-boost-as-kill-move fantasy and readability, BUT gated until the
  un-charged lethality mechanic + movement courses validate the super-fantasy is actually fun
  (do not spend art budget theming an unvalidated mechanic). Fold horn art into the aim-pose art
  pass that lethality needs to commission anyway (currently no distinct aim sprite — see
  lethality_aim.png). Goat scream SFX is separable/cheap, gate only on a super-fire event existing
  in code. Full brief: docs/briefs/art_goat_identity_eval.md.
- **2026-07-02** SUPER BOOST REDESIGNED (owner movement-feel directive, evaluated & adopted):
  **un-charged** — full power at any fuel ≥ `super_boost_min_fuel` (5), always dumps the whole
  tank, ≤2s aim-hover then auto-fire, no cancel. Supersedes GDD §4.3 "super strength scales with
  remaining fuel" AND the charge-hold implementation (`super_charge_*` removed). Rationale: the
  charge model double-taxed the game's only kill move (bank fuel AND stand still), causing the
  hoarding/whiffing QA saw; un-charged enables super-chaining, wall-climbs, dodge-counter supers.
  Drain-all (not flat cost) so every chain routes through a bounce — surfaces are the combo
  system. Spec: `docs/specs/v0_combat_lethality.md` v2. Reopen only with movement-course evidence.
- **2026-07-02** CONTACT MODEL = TWO TIERS (owner directive, adopted with one amendment):
  momentum-scaled SHOVE (no hitstun; kill credit on strong shoves) vs SMASH (hitstun + launch +
  sting) — smash license limited to **super-active attackers and stunned flying bodies** (the
  amendment: smashed bodies stay projectiles so Pillar-3 chain-reaction comedy survives).
  v1 lethality spec's light-smash tier (boost-rams cause hitstun) is dead. Recovery-window triad
  (GDD §4.6) unchanged and re-tested both directions in spec §9.6.
- **2026-07-02** MOVEMENT COURSES adopted as the movement-feel TUNING INSTRUMENT (owner method;
  bar = TowerFall): 5 challenge courses, one mechanic each, script-verifiable pass/fail + human
  feel verdicts; they double as combat-change regression suite and future campaign/onboarding
  content. Spec: `docs/specs/v1_movement_courses.md`. Build slot: immediately after lethality v2
  ships QA — before new arenas/art/audio.
- **2026-07-02** THEMING SEED RECORDED — "crazy goats": horns = the super-smash identity, goat
  scream on super fire (owner seed). Status: **candidate identity only** — art director must
  evaluate against the established Glossy Toybox blob direction (VISION.md) before ANY asset or
  audio work; blobs were chosen partly for AI-generatability, so the evaluation must cover that
  too. No art now.
- **2026-07-02** MODE SEEDS RECORDED — sports modes (Rocket-League-ish soccer, volleyball/
  dropshot) grow out of movement courses 4–5 ball prototypes (owner seed). Backlog, post-core;
  course 5 is explicitly the volleyball-mode prototype when it gets built.
- **2026-07-02** Keep the core premise (bounce+jetpack party brawler, Duck Game × Smash) and the
  6 GDD pillars; the old game's failure was execution, not design.
- **2026-07-02** Art direction = "Glossy Toybox" (see VISION.md): blob Bouncers, toy-world arenas,
  matching the v1 generated title screen. Chosen for appeal AND reliable AI generatability.
- **2026-07-02** Engine: Godot 4.7 / GDScript (installed, proven, tooling exists). Renderer:
  gl_compatibility. Physics at 120 ticks/s.
- **2026-07-02** Rebuild in fresh repo; port proven seams from old project selectively rather than
  forking it wholesale (old repo stays untouched as reference).
- **2026-07-02** Validation = rendered playtest via in-game TCP server (port 9090) + gbplay.py
  client + vision review of screenshots. The human owner is NOT in the loop.
- **2026-07-02** Levels stay JSON-driven (geometry+theme separated); UI must be .tscn+Theme;
  input goes through a proper action map (old project polled raw keys — rebuilt).
