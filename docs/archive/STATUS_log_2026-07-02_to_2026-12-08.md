# STATUS — current state & next steps

> The single always-current handoff doc. Update after EVERY commit. A fresh context reads this first.
> Durable history/rationale lives in `docs/DECISIONS.md`, `docs/specs/`, `docs/briefs/`,
> `docs/feedback/` — this file is a lean current-state snapshot, not a session log.

**>>> RESUME HERE (2026-11-22, after the usage-limit restart: WK-244c blind test, WK-245v3 gate, WK-230b v2 build running; headless = WK-205b A/B) <<<**
DISK-1c DONE 2026-12-08 (owner: 'do 1, then 3, then 2'): (1) deleted 23.9 GB of media of DONE backlog items (out_prune.py --closed; header [x]/[>] is authoritative, parent for sub-letters; json/md/txt kept; open/partial/deferred kept 4.6 GB) -> folder 7.0 GB. (3) evidence lifecycle (PIPELINE s5): the doc is the record, tools/out is scratch named wk/<ITEM-ID>..., keepers <= 3 JPEGs in docs/evidence/<ITEM>/, closing an item auto-prunes its media (post-commit + SessionStart hooks, 2-day grace); gbplay burst writes JPEG by default (--png), screenshot x.jpg = JPEG (222 KB vs 1.2 MB). NEXT: (2) docs compaction (BACKLOG closed items -> docs/archive, STATUS -> real snapshot).
DISK-1 DONE 2026-12-08 (owner ask: repo folder was 56 GB): freed ~19.5 GB - 6 full project copies in tools/out/wk/*_data/build*/proj (4.0 GB), 70.5k raw recorder frames + movie/audio wav in tools/out/rec (12.7 GB), 6.8k orphaned .godot/imported entries from pre-.gdignore tools/out imports (2.8 GB). Prevention: tools/out_prune.py (budget report/--check/regenerable-bulk pruner), record_match.ps1 deletes raw frames after sheets (-KeepFrames to keep), SessionStart + post-commit budget warning (5 GB), rules in CLAUDE.md + PIPELINE.md s5. Then (owner OK) deleted 5.9 GB of evidence media no doc cites (out_prune.py --uncited). Folder now 30.9 GB; tools/out = 30.2 GB of doc-cited evidence, over budget until closed items are trimmed (--uncited --only / scratch_clean).
WK-244e DONE 45f0e81 (gameplay-programmer, 9105 stopped, settings.cfg unchanged): ux U4b podium pill keyline (2 px chocolate outside the team border, behind wk244c_on) + U5 Brawl twin (Brawl / Trials kb footer GOAT / FLAIR = four-arrow cap). Stills tools/out/wk/WK-244e/. Owed: ux glance at the new pill sandwich.
WK-244c KIT 3 UX FIX PASS (UX grade a2f435a FIX; switch still OFF; gameplay-programmer, 9105 stopped, settings.cfg / save.json unchanged): U1 suit-up hop = the whole BustWell (disc + goat + pack + rim) pivoted at the feet, 0.18 s (1.10, 0.92) -> (0.96, 1.06) -> 1, rim never scaled alone; U2 every team carrier (knob style + word, frame, bust rim, bust pack, bar token dress + pop, hop) swaps on ONE beat at wk244_team_knob_t x Tuning.wk244_team_swap_frac 0.13 (bar token held via LobbySlot.team_beat); slowed bursts both ways: 0 disagreeing frames, knob colour never on the wrong side (tools/out/wk/WK-244c/k3ux/B1_*/B2_* strips + tokens, u2_image_check.json, U1_rest_peak_settle_x2.png); U3 READY band fades the TEAM row (sports) / FLAIR row (Brawl, ungated) - sports_all_ready.png / brawl_all_ready.png; U4 podium name pills team border (home side 10 px) + MVP row team fill + gold border (k3fix/endcard/U4_Z_*); U5 sports keyboard footer = four-arrow cap (PadGlyph "arrows4"; Brawl unchanged). Next: UX re-check -> SHIP.
WK-244c KIT 3 AD FIX PASS 4b59ef0 (+ a705e58 restores the WK-244d files 4b59ef0 briefly reverted; AD grade d5d5efa FIX; switch still OFF; gameplay-programmer, 9105 stopped): F1 charge flame masks (tools/art_flame_masks.py, assets/characters/masks/bouncer_<skin>_charge_flame.png) + team_rim sil() = alpha x (1 - flame) bound on the charge swap only -> no team band / keyline on any flame, rim closed round the pack rear (stills tools/out/wk/WK-244c/k3fix/F1_charge, sheet flame_masks_check.png); F2 Movie Maker 120 consecutive frames (60 fps, 1080, LONG HAUL 0.60) tools/out/rec/WK-244c_F2_shimmer/frames + strip_x5.png: IMP CANDY boosts right, one facing flip at frame 60 (clean one-frame mirror), tumble from frame 83, BUTCH COBALT still in frame (scripted by scenes/dev/WK244cShimmerBoot.tscn; the window falls in the kickoff intro, legend/toast on screen) -> AD grades; F3 Tuning.wk244c_pack_dmg_mix_blue 0.20: IMP COBALT dmg2 measured #5D417E hue 268 -> #3B4996 hue 231, L* 33.8, day + night; CANDY unchanged (k3fix/F3_dmg*/measure.txt); F4 no kickoff gate pole on HEAD (rule 0, 0 KickoffGate nodes, k3fix/F4_kickoff); bust / tray / end card wear the team pack (src/ui/TeamPackPaint.gd; 10 portrait masks assets/ui/portraits/masks, self-check 10/10, sheet portrait_masks_check.png -> AD signs; stills k3fix/lobby + k3fix/endcard); CD gate D FIX-1 done: the two podium busts also wear the UI team rim (SportsVictory Bust/BustRim), set Z both teams k3fix/endcard/Z_*_endcard.png. Next: AD signs flame + portrait sheets and grades the F2 strip.
WK-249 PRE-A/B 2828cc5 (P5: bot aim mult 1.0, wide LOW (-0.42, 0.20), kick log err, 3-2-1 digits in the kicking team's colour). Rendered recheck (9102, 108 KICKs, seeds 2601-2604): RC1-RC9 PASS, gift screen PASS (BOX 1.6 s kicker goals 0.23, receiving 0.52, HIGH 0.40), RC10 FAIL (LONG HAUL LEVEL 4/8 undefended kicker goals) -> designer + level-designer author LONG HAUL kick_slots.level, re-run RC10 HAUL-only. n-freeze recipe GO (max G4 0.006, K3 0.008). A/B PREPARED, NOT RUN: tools/out/wk/WK-249_data/ab/README.md (build 2828cc5, jobs_ab_nohaul 192 runnable now, jobs_ab_haul 32 after the re-spot, wk249_stats.py).
WK-249 FIX PASS ca88147 (9102 rendered, rule still default 0): CPU kick taker (InputBot._wk249_kick: GO reaction 0.08-0.14 s at L3, ball-flight sweep picks direct / ceiling / block / floor / post / lob lines, variety memory) - striker first touch 78/78 <= 1.0 s, 0 untouched > 1.5 s; CD 0.6 s gate BOX 30/30, PITCH 20/24, HAUL 18/24 (wide LOW 0.61-0.66 s = geometry, designer call); RED/BLUE KICK! word via the Call Spot; BOX HIGH y 280 (tag clear of score panel); pre-GO stale touch ignored; wk249_state() prev_log; recorder cap fixed. WATCH K3: receiving team scored 46/78 (BOX 19/30). Evidence tools/out/wk/WK-249/fix_*; rec tools/out/rec/WK-249_fix_box. Next: designer rules on K3 / wide LOW / HIGH pile-up, then the A/B.
WK-226d DONE f9dbb9f (level-designer, 9102): last 7 swept golden spawners moved hazard-clear (pandemonium_prime below the swing, 5 above their hub, scrap drum above the press); offline 0 swept in levels/; rendered all 7 (spec §10.d, sheets tools/out/wk/WK-226d/). Filter ship still rides WK-226c's batch.
WK-CD11 DONE 2ebaac3 (partial: THE BOX only, Trials 1-2): Brawl / Dropshot / goal burst / Trials SHIP, Rocketball FIX. Filed WK-248 (P1 HUD over kickoff), WK-249 (vary instant kickoffs), WK-250 (match length / reset). Carry LONG HAUL, Trials 8-9, audio-by-ear to CD12.
WK-247 owner bug fixed 4adb0e9: the goal burst was shoved left of a right-side net by the keep-in-view margin; margin is now vertical only (verified rendered, LONG HAUL right net).
OWNER 2026-12-06: RESUMED (pause over; owner: use lots of tokens). In flight: headless WK-226c batch; AD P1 mask grade (WK-244c kit 3) -> blind set 3 testers; WK-226d level fix (9102); WK-248 UX spec (9101); WK-249/250 design spec. Next headless: WK-230b pilot/screen/A-B -> WK-205c pilot.
WK-256d-b DONE: NOT SHIPPED YET - HOLD (P1 pass, P2 fail by ratio, guardrails pass, GR4d fail as written -> no row; DECISIONS). Resume path: WK-278 CPU near-empty-fuel stall fix -> fresh-seed GR4d recheck + GR7 + GR8 -> R3 (ship ON as defect fix) or back to designer; then WK-270 A/B. ALL IN-FLIGHT TASKS DONE - STUDIO PAUSED per owner (2026-12-07). Resume queue: WK-278 -> WK-256d recheck -> WK-270 A/B; WK-263 v2 Step 0 (3P+4P) -> v2 A/B; WK-276 fair-fallback design; WK-269; WK-277; WK-275b; WK-264 quiet fps; CD14 on trigger.
WK-268 DONE e8df2f9 (mines idle outside COMBAT/SD: 0 beeps/blasts on scoreboard, MINEFIELD end screen, Trials clear; play + SD unchanged). WK-276 MEASURED, no code (12.8 % of golden-drop picks inside a hazard swing, pendulum arenas 33-51 %; filter ruled out twice -> game-designer fair-fallback design, P2, queued for resume). Only the WK-256d-b batch remains before the pause.
SOAK #5 PASS bb883c9 (82 min, 20 matches + 2 Trials circuits, 10 UI rematches; 0 crashes/hangs/leaks/errors; fps not assessable under load). Findings: WK-268 worse than filed incl. Trials clear screen (fix e8df2f9 in verification), WK-269 now +1.9 dBFS on NEW set, mine beep #2 sound (owner ear), WK-277 teammate tags overlap filed; Soak #4 F1/N1 closed by WK-262. Still in flight before the pause: WK-256d-b batch, WK-268/276.
OWNER 2026-12-07: PAUSE after the in-flight tasks finish (Soak #5 on 9102, WK-256d-b headless batch, WK-268 + WK-276 on 9104). No new dispatches. Queued for resume: WK-256d-b ruling -> WK-270 A/B (drift pinned) -> WK-263 v2 Step 0 (3P+4P) -> v2 A/B; WK-269 NEW-set power-shot peak; WK-275b grey rim; WK-264 quiet frame pacing; CD14 on its trigger.
WK-263 v2 BUILT OFF 421bb63 + 31168f4 (uniform visible pick, no E5/relax, expire 2.0 s, dead_s/coll_off telemetry, smelter spawner out; OFF path untouched by diff - the rig isn't run-to-run deterministic even on HEAD). Rendered: 0 off-frame picks, retire 2.00 s. Risks flagged for Step 0 v2 / A/B: P2b on edge-spawner arenas (crosswind 4P), S2 at 3P, repeats ~50 %. Step 0 v2 after WK-256d-b.
WK-263 v2 RULED (DECISIONS): drop E5/relax, expire 2.0 s, P2a/P2b, F2b + F3' gates, smelter spawner out, Step 0 at 3P+4P -> rebuild (gameplay-programmer) now; Step 0 v2 after WK-256d-b. WK-276 golden-drop sweep bug filed.
WK-263 NOT SHIPPED (purpose bars pass - 98 % of power-ups seen vs 63 %; fails P2/S2/F2-relaxed/F3/G4; DECISIONS) -> designer v2. Headless slot -> WK-256d-b batch RUNNING (~2 h). Soak #5 running (9102).
WK-275 DONE: AD SHIP on 5383822 (dark separation ring, rim-aligned flash, visible pulse; strip blind read 3/3 bounce, still 0/3 accepted by the pre-set rule; no swirl dim). No longer gates WK-256d ON. CD14 watch: first-time player fleeing the core in the first 30 s.
WK-275 BUILT 965a809 (trampoline-rim BHB core, rim via ChatGPT pipeline); AD grade FIX (3 items: dark separation ring, core flash rotated to the rim, pulse 0.92-1.06) + fresh 3-agent blind read -> builder fixing now. WK-275b filed (SINGULARITY grey rim, P3).
WK-270 BUILT OFF b1d78a1 (bumper-floor rest income 30.8-42 -> 10-12/s ON). Headless queue: WK-263 A/B (narrow lane next) -> QA pre-freeze bootstrap + WK-256d-b (GB_WK270=1 both arms) -> WK-270 A/B. WK-275 rim art + build in flight (9102).
WK-256d CD = SHIP-ON 4ba7f09 -> WK-256d-b batch after WK-270 lands (building, 9104) and WK-263 A/B finishes; WK-275 BHB core art (gate before players see ON) -> art-director.
WK-112 CLOSED: HAMMER YARD R2 passed lethality but failed rally bars B4/B5/B6 -> out of the sports list (b4a1a63; sports = 6 courts; R2 code kept OFF 590b4f9); WK-274 redesign filed (P3). In flight: WK-263 A/B (headless), WK-256d CD feel look (9102). Next: WK-270 bumper-floor fix (before the WK-256d-b batch).
WK-256d BUILT OFF b5dd0c8 (drift in local-gravity frame; flat arenas bit-identical HEAD=OFF=ON; hangs OFF 30/66 -> ON 0; smashed goats sail radially out). Flags: dry goats can't coast clear of a well by holding away (radial = 'up'); ON feeds the WK-270 bumper pump (fix WK-270 BEFORE the WK-256d-b batch); BHB swirl reads as 'inside the hole'. Next: CD feel look on WK-256d (recordings tools/out/rec/WK-256d_*), WK-270 build, then QA pre-freeze bootstrap + batch after WK-263.
WK-112 step 1 DONE 5eefee5 (SCRAPHEAP out of the sports list; 7 courts, unlock chain intact). WK-273 DONE 9c6aedd (mirrored hammer kickoffs; M1-M3 pass, M4 fairness pass 52/48 %). New HAMMER YARD baseline still fails B1 (9.8/10.8 %), B4 (3 short points after KOs), B6 (28.6 %) -> R2 swing-only-lethal hammer next (same programmer, 9104). WK-256d committed b5dd0c8 (report pending).
WK-112/273 RULED: SCRAPHEAP out of the sports court list; WK-273 mirrored hammer kickoffs (M1-M4) next, then HAMMER YARD R2 (swing-only lethal hammer) or HAMMER YARD out too. Dispatching gameplay-programmer (9104).
WK-112 ladder EXHAUSTED on SCRAPHEAP + HAMMER YARD (courts unchanged; hammer is the killer, ~21.5 KO/min alone) -> designer; filed WK-273 (P2: hammer always starts on BLUE's side at kickoff).
WK-256d-b BARS RE-SET (spec wk256c '§ WK-256d-b bars re-set'): P2 -> S8 share (Fisher p<0.05 and <= 0.75x OFF), GR5' per well +14 pp, GR2/GR3/GR4 recalibrated, guardrail set ~0.08; P3 MAYHEM gate low power (~25 %) stated - closes WK-256 but doesn't block the defect fix. Next: QA pre-freeze bootstrap (existing data) once WK-256d is built, then freeze + batch after WK-263 A/B.
WK-256c QA answers ruled (DECISIONS): WK-257 DEFERRED (format-normal); WK-270 bumper-floor fuel pump CONFIRMED -> build after WK-256d lands (both touch Player/Tuning); WK-256d-b bars GR5'/P2 back to designer before the PREREG freeze. WK-256d build in flight (9102).
WK-209 + WK-271 DONE ca2b67a (confirm device recorded on press; unseated keyboard pause = neutral header). In flight: WK-263 A/B (headless), WK-112 ladder (9104), WK-256c QA asks.
WK-272 DONE bd6750c (hazard re-KO on respawn frame: 3/3 -> 0/3 on HAMMER YARD, SCRAPHEAP, FIRST HAMMER; shared overlap_can_kill in 5 hazards). WK-263 A/B unaffected (runs from the pinned b0ca150 copy). Next rendered: WK-112 level ladder (level-designer) on fresh seeds.
WK-256c RULED (DECISIONS): MAYHEM waits = world-x air brake beats the wells -> WK-256d drift in local-gravity frame (spec wk256c); WK-257 -> QA decomposition; WK-270 -> T-POGO2 eval. Next: QA asks Q1-Q8 (analysis of existing raw + one eval), then WK-256d build (gameplay-programmer).
WK-209 re-check: REPRODUCED by another route (device touched during a held confirm steals the auto-join); CD11 pause nit reproduced -> WK-271; WK-114 Dropshot->Rocketball unlock carry PASS. Fixing WK-209 + WK-271 now (gameplay-programmer, 9102).
WK-256b DONE: WK-256 NOT SHIPPED (P1/P4/GR5 fail; escape model misses the air brake), WK-257 REOPENED (falsifier failed), WK-270 refuel-perch cores filed, WK-256c designer re-diagnosis (DECISIONS). Headless slot -> WK-263 A/B RUNNING (PREREG frozen). WK-230b re-baseline: dropped from the queue for now (WK-249 not shipped; producer #17: close cheaply later).
WK-112 QA: SCRAPHEAP + HAMMER YARD FAIL (30+ hazard KO/min vs 14; tools/out/wk/WK-112/RESULTS.md) -> fix ladder (level JSON) incl. hammer rungs on SCRAPHEAP (DECISIONS). In flight: hazard re-KO-on-respawn bug (gameplay-programmer, 9104), WK-209 re-check (QA, 9102), WK-256b (rig C finishing). Next: WK-112 ladder (level-designer) when a port + memory free; WK-263 A/B after WK-256b.
WK-266b DONE 0a1a623 (mine_beep = 90 ms cut of the countdown beep, CLASSIC + NEW; self-overlap 0, capped 603 -> 11, playing-time share 24.8 -> 8.8 %; closed in DECISIONS; owner listen owed). Filed WK-268 (mines beep after combat ends), WK-269 (NEW-set power shot peak +0.9 dBFS). In flight: WK-112 QA (9104), WK-256b headless.
WK-114 DONE f0373a0 (HAMMER YARD + MINEFIELD unlock after 3 sports matches or the brawl circuit; 'COURT UNLOCKED!' banner for all sports unlocks; fresh-save rendered proof tools/out/wk114; owner save untouched). UNTESTED: a Rocketball unlock waiting through a Dropshot court select -> folded into the WK-209 QA re-check. WK-112 NARROWED a87034d -> one rendered QA on SCRAPHEAP + HAMMER YARD (when a port frees).
RE-RANK #17 657a3da. In flight: WK-266b mine-beep overlap (sound-designer, 9102); WK-114 sports courts unlock from sports play (gameplay-programmer, 9104); WK-112 design call (premise vs CD13 MINEFIELD SHIP); WK-256b headless. Next: WK-263 A/B (headless after WK-256b; hold a quiet window for WK-264 if possible); WK-209 + CD11 pause-nit QA re-check; Soak #5 after WK-266b/WK-114 land. CD14 trigger: WK-266b + WK-263 ruled + Soak #5 (or ~6 deliverables). Owner listen list in BACKLOG (Needs a human #2).
WK-265 DONE ad733b8 ((c') cream human sports tags with P# alpha floor 0.85: C5 5.63-6.53:1 all cells; (e) disconnect card wears the team pack; C1-C8 + E1-E5 pass; CC-8.3 updated). Still: WK-256b batch running -> then WK-263 A/B (PREREG frozen).
WK-265 (a)+(b) DONE 389f0ac (pause card wears the team pack; hint chips under tags fade to 0 with look-ahead; A1-A5/B1-B4 pass, switches wk265_pause_pack / wk265_legend_tag_yield). (c) cream human tags HELD: C5 contrast 3.95-4.42:1 vs 4.5 (per-layer 0.70 alpha) -> ux re-rule; patch tools/out/wk/WK-265/wk265c_sports_tag_cream_HELD.patch. WK-263 PREREG FROZEN (lane confirmed by script, 196 jobs, 0 seed clashes) -> A/B starts when WK-256b ends.
WK-266 DONE e7850f7 (mine beep: counter from warning start, 4->14 Hz ramp over the warning only; 7-11 beeps per warning, MINEFIELD 8.8/blast vs 82.3, peak 35/s vs 332; visuals unchanged; owner listen owed). Filed WK-266b (beep overlaps itself at 14 Hz, sound designer). NEXT rendered: WK-265 build (ux 57bff9b).
WK-263 STEP 0 RULED (DECISIONS 2026-12-07): lane foundry_cascade / crosswind_pillars / islands_void / pinball_pit + narrow-frame lane (G5). NEXT: QA confirm lane counts by script + freeze PREREG_263.json (analysis only, now) -> A/B headless after WK-256b. WK-265 ux ruling 57bff9b (build after WK-266 lands - both touch Tuning.gd).
WK-CD13 DONE aa02180: SHIP the team kit (team reads on all 5 courts with worst-case goat picks; picks carry across modes); no P0/P1. New: CD13-01 mine beep buzz (WK-266 P2, fixing now); CD13-02 = WK-263 (in progress); CD13-03 BOX kickoff samey = WK-249 reopen condition 1 (flag noted, still DEFERRED - other conditions unmet); CD13-04 -> WK-265; CD13-05 (1 sample, CPU partner 0 goals) -> CD14 watch. CD12 carry-forwards cleared (FS8 checkpoints, refuel ding halved).
WK-263 smoke PASS + Step 0 94/94 (premise P0 PASS: 30.6 % of picks off-frame today; tools/out/wk/WK-263_data/STEP0_REPORT.md). README lane rule picks 1-spawner-in-view arenas (82 % of lane beats <= 1 eligible) -> F2/S2 failure risk -> game-designer Step 0 ruling (pre-data) before PREREG freeze + A/B. WK-256/257 RULED (DECISIONS 2026-12-07) -> WK-256b batch (headless, qa) running. WK-CD13 cold playthrough running (9102). WK-230b re-baseline: re-decide after WK-256b (WK-249 not shipped; kit 3 now ON in sports).
KIT 3 + TEAM MARK DEFAULT ON 5bada6f (rendered check, no env: sports lobby 10 goats + TEAM row, LONG HAUL 2V2 rim/candy-cobalt packs/♦♣ marks on all 4 through goal + respawn, brawl unchanged, 0 log errors, settings.cfg untouched; shots tools/out/wk/WK-244c/switch_on). HARNESS NOTE: any A/B that builds its OFF/baseline arm by unsetting GB_* now gets kit ON - sports OFF arms that must be pre-kit need GB_WK244C=0 GB_WK244D=0 (C6/WK-109b/205c/206/230b/249 mkjobs); tools/wk244d/blind_capture.py leaves the mark OFF after it runs. Filed WK-265 (pause-card portrait shows the stock pack; pip vs controls-hint overlap at kickoff).
WK-244c C5 PASS (quiet re-measure, GPU median +0.25..+0.29 ms vs 0.3; DECISIONS 2026-12-07; WK-264 frame-pacing watch filed). ALL kit-3 gates pass -> flipping wk244c_on + wk244d_team_mark default ON (gameplay-programmer, rendered check). Headless next: WK-263 smoke + Step 0 survey.
WK-263 BUILT OFF b0ca150 (in-view powerup pick, hold not fallback, 4 s off-frame retire, far-island spawners wk263_only; GB_WK263=1/0/0far; director confirms the A/B OFF arm = 0far per spec §9.2, shipping OFF = HEAD). Rendered: 0 off-frame/HUD picks, 0 stacks, retire exact; 1/6 telegraph cut by a KO camera swing (P1b risk). HEADLESS QUEUE: WK-244c C6 (running) -> kit 3 C5 quiet re-measure (no other Godot) -> WK-263 smoke + Step 0 survey (tools/out/wk/WK-263_data) -> WK-249 v2 A/B (after its build + W6) -> WK-256b gravity duels -> WK-230b re-baseline (only if WK-249 ships).
WK-244c KIT 3 GATES: AD SHIP 68c519e, CD felt D SHIP b3ea1b8, UX front-end SHIP 200a403 (U1-U5 17b7da5), round-3 grey FAIL ruled -> WK-244d mark (built c4fc546, AD M3 SHIP 09cb26a, ux M3 pending full-cast sheet, then blind arms 0/M). Remaining before the switch: C1-C5 QA (running) + C6 bot batch (headless after WK-249). Follow-up WK-244e (P3 polish). C gates 63e6b75 RULED: C1-C4 + B6 PASS; C5 NOT ASSESSED (host load) -> quiet-machine re-measure (no other Godot) when the headless slot is idle, before C6. WK-244d BLIND: arm M grey 97.5 % (arm 0 83.2), CVD pass, normal Z 99.5 % (both arms, overlapping-probe swap) -> ruled: mark ships ON with kit 3 (DECISIONS). ux M3 SHIP 2508629. C6 PASS 889223c (72/72 runs, 15/15 lines inside the OFF band; ON = kit 3 + 244d mark). ONLY C5 (quiet re-measure) LEFT before the switch.
RESUME QUEUE (2026-12-06 late, usage limit): IN FLIGHT when cut - WK-249 A/B part 1 (headless, 65/192, tools/out/wk/WK-249_data/ab; then jobs_ab_haul from a NEW build >= 5477cf0), WK-244c kit 3 C1-C5 QA (re-recording), WK-244d full-cast M3 sheet + blind set arms 0/M (tools/out/wk/WK-244d/blind, keys blind_keys) -> ux confirms sheet -> 14 blind testers (7 folders) scored vs DECISIONS 'WK-244c OPTION REVIEW RULED', WK-260 mines (9103), WK-230b class-N offline diagnosis, WK-256/257 design call. DONE AWAITING GRADE: kit 3 UX fixes U1-U5 17b7da5 -> UX re-check (bursts tools/out/wk/WK-244c/k3ux/). Kit 3 switch-on needs: UX re-check SHIP + C gates + C6 bot batch (headless after WK-249). Check git status / shared index vs HEAD before new work (temp-index commits).
SOAK #4 PASS a84b6ad (80 min, 18 matches, 14 UI rematches, 0 crashes/hangs/leaks/errors; ko_boom 1 per KO, goal burst 95/95, FS8 checkpoints, no stuck HUD; fps NOT assessable under host load). Filed WK-262 (live stuck metric on end screen + WK-248 log spam + a quiet-machine fps run).
WK-244c ROUND 3 BLIND: normal 100 / deutan 99.1 / protan 98.6 / tritan 100 PASS, grey grouping 83.0 % (nonsep 78.8) FAIL vs 95 -> OPTION REVIEW (DECISIONS 2026-12-06); switch stays OFF. OPTION REVIEW 77ece4e RULED: WK-244d tag-cap team mark (bars frozen); kit 3 may go ON after its remaining gates (§8 C/D, ux, AD shipped-look, bust/tray) without waiting for 244d.
WK-205c DEFERRED (pilot 2 6624b2a: B2 gap 19.4 vs <= 10, second miss; underside passes; S1 own-half misses 34 -> 8 %): switch OFF; reopens only with a fuel-fair B2 reference frozen pre-data. Headless slot -> WK-249 A/B (jobs_ab_nohaul).
WK-249 FREEZE 8cd984a + CD F8 SHIP-to-A/B 9af83e6 + code 2828cc5 (aim mult 1.0, wide LOW 0.20, team-coloured 3-2-1): recheck RC1-RC9 PASS (BOX receiving 0.52, kicker goals <1.6 s 0.23), RC10 FAIL on LONG HAUL LEVEL (4/8 untouched kicker goals) -> LONG HAUL re-spot in flight (9102); n 40 confirmed GO. A/B READY tools/out/wk/WK-249_data/ab/ (jobs_ab_nohaul 192 now; jobs_ab_haul 32 after the re-spot) -> headless after WK-205c pilot 2. LONG HAUL re-spot DONE 5477cf0 (kick_slots.level (1280,930): RC10 0/16 untouched kicker goals, LEVEL first touch 16/16 <= 0.60 s) -> jobs_ab_haul (32) run from a NEW build of >= 5477cf0 after the nohaul batch (~8 h, started 15:00). A/B PART 1 c50b4fc: NOT SHIPPED as built (K3 PASS both seats; MISS K1 hum pile-ups 0.77, K2 bot fast points 0.465, G1 bot goals/min x1.26, PITCH LEVEL S-SCRIPT 0.372, E old-counter artefact) -> designer §4.5 step 3; LONG HAUL part 2 on hold. -> v2 THE WALL c88bca4: recheck FAIL W4/W5 -> WK-249 DEFERRED (switch OFF; DECISIONS 2026-12-06).
RESUME QUEUE (2026-12-06, usage limit hit): agents in flight when cut - WK-249 designer pre-A/B freeze (spec section) + CD F8 re-check (fix ca88147), WK-244c P4 locator + dmg2 tint fix (9103) -> then recapture blind set 3 + score (scoring/score3.py ready, tester lists blind3_lists/ must be REBUILT for the new capture), WK-226e spawners into frame (9104), WK-32b blurbs (9102), WK-205c S1 build (9105), WK-206 headless batch. Check git status for uncommitted hunks from cut agents before new work. Then: WK-249 A/B (after freeze + CD), WK-205c pilot2, WK-230b class N (re-baseline first), WK-183b, WK-252, Soak #4. Disk: freed to 19 GB (WK-226r build copy + WK-186/186b recordings deleted).
WK-CD12 DONE a029697 (HEAD 5418b70, sim pilots): front end / WK-248 HUD / WK-251 LONG HAUL camera / LONG HAUL / Brawl SHIP, Trials SHIP (thin), THE BOX FIX (carried, = WK-249), audio unverified by ear (hurt slaps likely masked by the smash: owner listen). Filed WK-226e (P2, 3 spawners above the camera frame), WK-183b (refuel ding ~5/s), WK-252 (FS8 checkpoints / FS9 last hop).
RE-RANK #16 1916767 (producer): Next 10 = WK-249 > WK-244c > CD12 > WK-206 > Soak #4 > WK-205c S1 > WK-230b class N (re-take its baseline on the post-WK-249 build first) > WK-32a > WK-249b > WK-238. WK-248d ease fix 6c92117 met the UX's stated accept numbers (alpha 0.54 / 0.00) -> accepted, no further grade. WK-32a design call in flight.
WK-205c PILOT P1 MISSED 1280d1d (9/9 runs, 0 errors): CPU follow 50.1 vs HumanSim 72.6 (gap 22.5 vs <= 10) FAIL; BEACH underside 2.388 vs 2.375 FAIL (REEF/DOME pass); K5 ceiling fly-home fixed (262 -> 1). A/B stays locked. Frozen lever map -> S1 (clamp the free goat's line-up point into the enemy half; target on own half in 51 % of miss frames) + 2nd pilot seeds 2193-2194; report-only: T2 re-plan after a chaser flip 0.31 s vs 0.08 s spec. Lane B (InputBot) queue: WK-249 CPU kick (in flight) -> WK-205c S1 -> WK-230b class N -> WK-238.
WK-205c S1 BUILT 8b13212 (switch OFF, ships nothing; gameplay-programmer, 9105 stopped): ball across -> a free goat's strike / line-up point clamped 110 px into the enemy half (SportsMode.bot_objective; Tuning.wk205c_s1_enemy_strike, acts only with GB_WK205=1). Rendered 4xL3 OFF->ON (n=1/court): miss target-home 42.8 -> 32.9 %, plan&home 15.7 -> 6.6 %, follow 60.6 -> 63.5 %; stills show the clamp (DOME). Remaining home-target misses = recover/refuel + stale front/cover roles (T2 lag 34-38 frames, report-only). PILOT P2 READY NOT RUN -> tools/out/wk/WK-205c_data/pilot2/README.txt (9 jobs, build 3911b79, seeds 2193-2194, same gate; do the step-2 parse + 30 s smoke first).
WK-249 OFF PILOT 15a1930: pile-up share 0.36 bot / 0.44 hum (K1 measurable); G4 n and K3 lower edge restated pre-data (DECISIONS 2026-12-06); A/B waits for the CPU kick-taker fix.
WK-230b v2 SCREEN NO-GO adc8541 (0.0435 vs 0.0430 per kickoff; ratio 0.505): no A/B; back to builder on class N (17/20), next miss -> scope-check. Lane B after WK-249's InputBot work.
WK-226c RULED 2026-12-06 (807a763): filter NOT shipped (bar b +9.55 pts decided vs <= +3; filter alone +5.3 via lopsided fallbacks); moved spawners stay (sweep share 9.6 % vs 33.9 % old) + WK-226d f9dbb9f cleared the last 7. Headless slot FREE -> next: WK-249 4-run OFF pile-up pilot, then WK-230b.
WK-248d EASE FIX 6c92117 (UX b7123ed): guard fast exit scale + fade EASE_OUT; forced trip on THE BOX logs alpha 0.54 -> 0.21 -> 0.00 then hidden (first <= 0.6, last <= 0.1) -> UX re-grade.
WK-248 FIX PASS 3ad578f (UX grade 98405a4 FIX list 1-4 done, wk248_on stays TRUE): A1 0 overlaps / 100 sports + 40 Brawl; A4 pass; A5 trips 7/100 (5 in the exit phase; BOX/PITCH/BOWL 2v2 still over the 1/20 budget); restated A2 0.0 % except BOX 4/20 + atoll 4/10 at GO+0.5. Owed evidence + sheets in tools/out/wk/WK-248/fix_evidence, fix_540 -> UX re-grade. LONG HAUL camera ticket open (not WK-248).
WK-248 BUILT c444de5 (wk248_on default TRUE per spec; GB_WK248 0/1, OFF = old layout): Call Spot + chip wings + BOX legend bottom dock. Rendered (9103): A3 / A4 / A6 pass, A1 95/100 clean (5 = stage-1 legend fade lag + LONG HAUL wing; ceiling face y 126 < 136), A2 conflict (time-agnostic box), A5 guard trips 21/100 (PITCH / BOWL bots dive; kz_pad 24->48 + lane sag 0.25 s were needed). UX grade from tools/out/wk/WK-248/build_sheets/SHEET_*.png + build_540/SHEET_960x540.png.
WK-248 KICKOFF HUD SHIPPED (wk248_on true): build c444de5 + fix pass 3ad578f, UX SHIP a7d554d - countdown/KICK OFF! share a low Call Spot (0.60 s call), MATCH POINT / GOLDEN GOAL are wings in the top strip, legend dims ahead of goats; 0/140 overlaps, guard trips 2/100 under the restated budget. Follow-ups WK-248d (fast-exit polish), WK-251 (LONG HAUL ceiling y 126 in the HUD strip, camera).
WK-249/250 DESIGN 15b61bd; THE KICK BUILT OFF 0cc04c7 (wk249_kick_rule 0 / GB_WK249; BOX kick_slots, LOW moved 7 px up for clearance; QA hooks SportsMode.wk249_state() / kickoff_stats(); parse gate only, no match run yet). Next: rendered F1-F8 gate (free port) + 4-run OFF pile-up pilot (headless, after WK-226c) -> A/B. F-GATE 356b82b: F1 measured half / F2-F6 pass, F7 kick word not built; BUG-1 CPU strikers don't take the kick (13/28 BOX kicks untouched > 1.5 s) -> fix pass in flight (CPU kick taker, tag behind score panel, pre-GO touch, stats hook, RED KICK! word, recorder cap); CD F1 PASS 34da1d0 (blind 8/8, 6/6 consecutive; F8 felt = FIX blocked on BUG-1, gate: no ball untouched > 0.6 s after GO); readability ideas -> WK-249b. A/B waits for the fix.
OWNER 2026-12-06: goat hurt SFX DONE f8620ff - CLASSIC enemyHurt (0.6 s low moan, 4 overlapping hits = 0.83 s drone) and NEW el_damage (voiced ~500 Hz 'eee') replaced in BOTH sets by non-vocal rubber slaps (Lv1 0.16 s x2 alts, Lv2 0.26 s + Kenney body thump x2 alts; 0 voiced frames, 4-hit overlap = 4 separate taps; pitch var +-3 %); rendered both sets on 9102. Owner ears = the real check.
OWNER 2026-12-06: goat DEATH SFX DONE 8606191 - every KO (brawl/trials, all causes incl. ring-out; sports in-court at -12) is ONE toy explosion 'ko_boom' (3 alts 0.85-0.95 s: balloon-pop crack + pitched-up explosion_boss body + crunch debris, 0 voiced, no glide) in BOTH sets; replaces ko_sting + mm_quickdie (2 s ~420 Hz tone, 20 st glide = the 'ridiculous' one) + ring-out woosh / NEW el_ko. In engine M -11.2..-11.5 vs old -11.1, in-mix KO peak median -10.5 vs -10.6; rendered both sets on 9104 (stopped). Left as is: sports_fall slide whistle, first_blood 'aw yeah' voice. Owner ears = the real check.
WK-244c P4' PASS (DECISIONS 531c01f, frozen in code dcfe131 before capture; fresh b_raw7, seeds 70000-70015, 223 frames -> WK-244c_data/p4_p4prime_b7.json): idle +17.1 / +17.1 / +19.3 / +13.1 / +14.8, squash +25.1 / +25.1 / +27.8 / +20.9 / +23.1 (normal / grey / deutan / protan / tritan), charge +29.6..+34.6 reported; 11 hit-flash goat-frames excluded, small packs reported (all gaps > 0). BLIND SET 3v2 READY (final masks c51bb4d + dmg tint 6aad7f0, fresh capture b_raw8_blind seeds 80000-80015): tools/out/wk/WK-244c/blind3v2/tags_off/{normal,grey,deutan,protan,tritan} 221 frames each, 883 probes (424 nonsep), PROBES.json + README (5.2); keys blind3v2_keys/KEY.json + KEY.csv (score3 schema). Not scored. Next: orchestrator blind run vs the round-3 bars (43223a7).
WK-244c P4 RE-MEASURED with the brief's locator (tools/wk244c_p4/; each goat's own shipped mask projected through its recorded sprite transform; goats drawn above + rings + anything non-goat (goats-only twin) exclude, never credit; overlays tools/out/wk/WK-244c/p4fix_overlay/; fresh capture b_raw6_p4fix 223 frames -> WK-244c_data/p4_p4fix.json): squash PASS all 5 (gap +8.5..+18.2), charge +20.5..+27.2 (reported), idle FAIL all 5 (-22.4..-29.6; extremes = 2 hit-flash frames, white x2.6 on the whole goat, + small-n partial packs, e.g. BUTCH behind a MINEFIELD bomb; without flash frames idle is still -5.2..-9.9). No bar changed. DAMAGE TINT FIX 6aad7f0: cobalt packs no longer go near-black at Lv2 (overlay lerps the painted pack toward crimson, Tuning.wk244c_pack_dmg_mix 0.45; stills tools/out/wk/WK-244c/p2_dmg/). AD P1 SHIP 30/30 (2d02328). Next: director ruling on idle P4, then recapture blind set 3.
WK-244c P1 MASK FIX v3 c51bb4d (AD re-grade 302d5c0 F1-F3): VEX charge rear cap added, MOPE cap follows the ring stroke (no vertical cuts, rim flecks in via new opt-in add_cap knob cap_keep_orange), BILLY / BUTCH cap bottoms to the junction, BILLY cream-tip trim; only 4 charge masks changed; self-check 30/30, PAINT 0 on VEX + MOPE; 5x rear-cap crops tools/out/wk/WK-244c/p1v3_rearcaps/. IN-GAME PROOF DONE (9103, GB_WK244C=1): tools/out/wk/WK-244c/p1v3_proof/ (all 10 charge at LONG HAUL + 5x, CANDY / COBALT + QA-only chequer / alt-stripes passes, squash, idle both facings, zoom 0.92, flash / dmg1 / dmg2): no orange / chrome on any pack, flame unpainted, no paint on horns / face mask / wool. FRESH P4 (b_raw5_p1v3, 224 frames -> WK-244c_data/p4_p1v3.json): strict floor NOT met as measured - idle gap -36.5..-39.9, squash -30.7..-36.5 across 5 visions (p5_gap +12.0..+24.2); every extreme checked is cross-goat contamination (locator = changed px within a box around each goat's centre; a touching neighbour's pack is credited to it). Next: AD re-check of the 4 rear-cap crops, then recapture blind set 3. Older: P1 MASK FIX PASS bb314ef: tools/art_pack_masks.py rule v2 (whole line-art cells, grown across lines; hand fixes as data in tools/art_pack_masks_fixes.json) - all 18 FIX rows addressed, self-check 30/30, second sheet tools/out/wk/WK-244c/pack_masks_check_v2.png (+ per-mask crops pack_masks_check_v2/). NOT YET: in-game proof + P4 re-measure (port 9103 held by another agent's game all session; scripts ready: tools/out/wk/WK-244c_data/scripts_jetpack/p1v2_proof.py, p1v2_capture_p4.py, p1v2_p4.py). Next: AD re-grade P1.
WK-244c P1 MASKS PASS (AD SHIP 30/30, 2d02328; fixes bb314ef + c51bb4d; in-game proof p1v3_proof clean). In flight: P4 measurement fixed to locate packs by each goat's shipped mask (old script credited neighbours' packs), then dmg2 tint fix (cobalt packs go near-black at dmg2). THEN recapture blind set 3 on the final masks (current blind3 = v1 masks: do not test). UPDATE: dmg2 tint fixed 6aad7f0 (cobalt holds blue-violet at Lv2); P4 with the brief's locator (20dfc3b): squash PASS, idle FAIL (hit-flash + sliver packs) -> ruled FAIL, prospective P4' on a fresh capture (DECISIONS 2026-12-06), then blind set 3. P4' PASS on fresh b_raw7 (dcfe131; idle +13.1..+19.3, squash +20.9..+27.8, all 5 modes). Blind set 3v2 built 5d9ab18 (221 frames x 5 folders, keys blind3v2_keys) -> 10 blind testers running; scorer scoring/score3v2.py vs round-3 bars 43223a7.
RESUME QUEUE (2026-11-22, usage limit): in flight when cut - WK-218b BOX A/B (headless, rulings bf2100a), WK-205c build (9102), WK-CD11 playthrough (9101), AD team-jetpack brief (WK-244c kit 3). Headless queue after WK-218b: WK-226c (tools/out/wk/WK-226c_data/run226c.sh) -> WK-230b pilot/screen/A-B (harness/RUN_ORDER.txt, prereg 2aadc55, ~5h40) -> WK-205c 9-run pilot. WK-244c kit 3 BUILT ac4de42 (P2/P3/P5 pass, P4 unproven, P1 needs AD mask grade) -> on resume: AD grade pack_masks_check.png + blind set 3 testers (tools/out/wk/WK-244c/blind3, keys blind3_keys; score vs DECISIONS 43223a7 round-3 bars). Rendered queue: WK-248 (P1 HUD over kickoff), WK-249/250 design; WK-226d; WK-238.
WK-205c BUILT ed3fb3e (switch OFF, ships nothing): R1/R2/T1/T2/T3 + miss probe behind wk205_chaser_crosses; rendered A1/A2 pass on BEACH, A3 DOME not run (low memory); recordings tools/out/rec/WK-205c_{beach,dome}_on; PILOT P1 READY NOT RUN -> tools/out/wk/WK-205c_data/PILOT_README.txt (9 jobs, build 4b29eb1) for the next free headless slot; A/B locked behind the pilot gate.
WK-241i DONE b6cfa85 (per-goat drawn ball size): SKIN_FRAMING ball_frac per goat (outline edge 1.08 R, PUFF 1.12), GhostGoat via framing_for(); rendered 20/20 wall + floor overhangs in the +-1.5 px band, charge nose PUFF 10.7 / BILLY 20.4 px, ghost hems OK (no hem_y change). Caveat: size_scale is not live in play (lobby sends "bouncer" for every goat), so drawn sizes are equal except PUFF. Evidence tools/out/wk/WK-241i/.
WK-218b BOX A/B DONE, NO SHIP (spec §7; 110/110 runs, 0 errors, n 16, bars frozen in §6.6 / bee5e53). B fails I1 (underside 0.913x vs 0.85; block term 0.658x passes I3; guardrails pass). R fails I1 0.879x, I3 0.791x, I4b and hum goals/min -12.6 %. The upper post-end underside rose +15-28 % and ate the block gain. the_box.json is unchanged; director RULED NOT SHIPPED (DECISIONS 2026-11-22; a WK-218c would redesign post ends + blocks together, not filed during the pause). The headless slot is idle (studio pausing).
WK-205b RULED NOT SHIPPED 2026-11-22 (B2 follow gap 17-29 pts + G1 underside x1.6; rest pass) -> WK-205c designer spec. WK-246 done 5effc26; WK-247 goal burst SHIPPED (d205db5 + AD fix pass 38bd78b + white core 112a3c2) (AD grade running). Headless slot FREE.
WK-205b A/B DONE 2026-11-22 (spec §14.9, 78/78 runs, 0 errors): NO SHIP by the frozen rule - B2 follow gap 17-29 pts and G1 underside x1.55-1.66 fail on all 3 courts; B1 / B3 / B4 / B5 / G3 pass; wk205_chaser_crosses stays false pending the designer's re-rule. Headless slot free.
WK-246 AUDIO PRIORITY RESERVE DONE 5effc26: a KO / smash no longer cuts a ringing priority sound - 16 PRIORITY-only reserve voices (Tuning.wk246_prio_reserve_voices) behind the 14-voice pool; 3-KO stage-end repro prio_cut_prio CLASSIC 8-9 -> 0, NEW 5 -> 0, prio_dropped 0; brawl recordings clean on both sets.
WK-226c (2026-11-22, level-designer): 13 hazard arenas' swept centre golden/powerup spawner moved to a hazard-clear centre spot (spec wk226 §10), rendered pass done on all 13; re-test batch READY to queue (tools/out/wk/WK-226c_data/run226c.sh + PREREG_226c.json; headless slot). WK-226d filed (7 arenas left).
OWNER 2026-11-22: kickoff gates REMOVED (Tuning.sports_kickoff_rule 0; instant goals wanted) - WK-201c cancelled, WK-230b re-made on the new HEAD.
WK-247 GOAL BURST DONE d205db5 (owner ask): on every goal / Dropshot point the ball explodes where it is (flash + cartoon BOOM core + team ring + team-colour glossy stars + shell chunks of the ball itself + gold sparkles + puff, shake 0.45, pop + low boom under the stinger), ball sprite hidden till the kickoff reload, ball node / QA untouched; replaces GoalZone's old square confetti in sports. Rendered RB the_box red+blue, hammer_yard red, DS beach blue / reef red + 30 fps rec WK-247_rb_box, LOOKED at. Tuning WK-247 block. AD graded FIX (8e18c30); fix pass 38bd78b applied fixes 1-6 as written, re-captured (tools/out/wk/WK-247/v5_*, rec WK-247_rb_box_v5): checks 2-6 pass, check 1 FAILS (core #FFE9A0 x grey-shaded art = khaki, dimmer than the ring; white-core probe v5alt_whitecore_*) -> AD re-grade.
WK-230b A/B PREPARED (2026-11-22): F gate waived for the A/B only (DECISIONS 0e1e6ce; F1 stays failed; ship needs a CD felt pass). Pre-data spec §7.11 2aadc55 (rule-0 restatement: lines vs this batch's OFF, T 3.5 -> 0, E rule = 0; guardrail null chance-fail <= 0.077). Build b113dee in tools/out/wk/WK-230b_data/build/proj; pilot 24 -> screen 24 -> A/B 288 job files + RUN_ORDER.txt in tools/out/wk/WK-230b_data/harness (~5 h 40 min total, 2 lanes). Waiting for the headless slot (WK-218b, WK-226c first).
WK-230b v2 RE-GATE (2026-11-22): fixes 7d42918 (class A low-fuel claimer refuel flown by the claim controller; class C in-cone dive inside one reaction tick = the pounce), FRESH rendered F gate FAILED F1 by-pounce 13/20 (needs 15; B counted per ruling); all other F pass, F5 partial. New dominant class D: non-claimers with fuel (keepers / covers in recovery or keeper routes, mostly THE BOX) fly through the claimed ball. No screen / pilot / A/B. Designer call on D next. Spec §7.10.
WK-230b v2 PERCH AND POUNCE (2026-11-22): built OFF 4e1677e (spec §7.8; switch Tuning.wk230b_settled_strike / GB_WK230B, OFF = HEAD brain), rendered F gate (port 9103, 24 placements, gates removed) FAILED on F1 by-pounce 12/18 (scaled line 13); every other F passes (F1 timing median 0.80 / max 1.47 s, F3 18/18, F3b 0, F4 0, F6 14/14, F7 0, F8 17/18); F5 partial: the hawk pounce and the mirrored showdown read, but the ball rests alone 0.6-1.0 s and 1/3 of restarts are skids (claimer low-fuel refuel dive) or 0-fuel ballistic goats. No build screen / pilot / A/B / build copy made. Next: builder fix for the refuel-dive class + designer ruling on ballistic touches, then re-gate. Spec §7.9, data tools/out/wk/WK-230b2_F (sheets WK-230b2_F5_*_closeups.png).
WK-230b SETTLED-BALL STRIKE (2026-11-21 late): built OFF (206742a + f75a1b2; Tuning.wk230b_settled_strike false, env GB_WK230B), rendered fantasy-fit gate (spec §7.5) FAILED F3 / F4 / F5 -> back to game-designer, no batch. The strike seldom fires (orbit has no speed control, the 70 deg cone vs a floor ball, the 1.5 s fetch takes every chaser); details + Phase 0a in spec §7.7. Pilot / screen / A/B jobs + build ready in tools/out/wk/WK-230b_data (headless slot: WK-109b). NOTE 206742a swept in WK-244c WIP via `git commit -- paths` (undone in f75a1b2; lesson filed).
WK-109b HEAVY BALL RULED NOT SHIPPED 2026-11-22 (DECISIONS; BACKLOG WK-109 tried; GB_WK109B stays OFF; BOX unfrozen from the 109b side) (spec §16.6): 252/252 runs (build 01a94a4,
bars frozen 410a7ff). M1 normal >= 2300 HB 11.6 % vs < 10 % FAIL (hum 10.2 / bot 12.9; HEAD touches harder than the Phase 0 replay);
G1r bot rallies > 45 s 30/771 vs ctrl 22/1947 (x3.4, p < 0.001) FAIL (real: bot goals/min 0.79x, BOWL rally 11.1 -> 16.6 s).
Pass: M2 1581, M3 1.771 / 100 %, M4 0, M5 33.3 %, M6 1.67 strict, every other guardrail. §12 rule 3 reads keep OFF. Headless slot free.
WK-244b SEAT MEMORY DONE 8657563 (spec wk244 §4 / §10 step 1; the BACKLOG's (c) split): each seat keeps ONE goat for the session in every
mode + its last sports team / goat; the WK-193 sports re-seat is gone. Sports still offers the 4 TEAM_SKINS, so MOPE & co. get a stand-in
there (last sports goat -> first free goat of the remembered team -> balanced default) and come back in Brawl / Trials. CD10-01 repro and a
2P kb + pad four-mode run pass rendered (tools/out/wk/WK-244b_*.png). Still open in WK-244: rim / TEAM row / all-10 sports roster / CPU picks.
WK-244c ROUND 2 (43223a7): lightness rim keeps B2 98.1 % but grey 80.5 % FAIL and deutan/protan worse -> next: rim (round-1 inks) + lightness+PATTERN jetpack (kit 3), round-3 bars set pre-data (grey + all 3 CVD >= 95 %). Queued for a free rendered port (+ AD for the pack pattern).
WK-244c BUILT BEHIND A SWITCH (c2267f1 + 3018117 + e18708d; Tuning.wk244c_on / GB_WK244C=1, default OFF): all 10 goats in Rocketball /
Dropshot, team worn as a rim (+ home-side crescent) and on the lobby TEAM row / frame / bust / token / CPU chip; READY-only team seats (no
2+2 deadlock); spec 5 CPU picks. Rendered A-checks all pass (A6c / rematch not driven); C1 DS inside noise, RB over-ball +13 % (noise
by mechanism), C3 2.67 s, C4 no rim in Brawl / Trials, C5 +0.21 ms GPU. B blind sets READY for the orchestrator (tools/out/wk/WK-244c/
blind + blind_keys; score non-side-separable frames separately). G-07 rim-vs-court fails (BLUE on LONG HAUL, RED deutan on BEACH / BOX)
and the charge flame is rimmed: design calls. Switch stays OFF until B2 + ux grade + CD felt pass (BACKLOG WK-244 "244c built").
WK-244c LIGHTNESS PASS e1310cd (B-gate ruling 2026-11-22): rim RED #bd033f dark / BLUE #c9dffe light, hue kept, switch OFF. Rendered B3
dE RED vs BLUE all pass (normal >= 48.6, CVD >= 38.5, grey 33.7-40.1 vs 6.5 before); G-07 still fails BLUE on LONG HAUL (11-15) and RED
on MINEFIELD protan (11.0). New blind set READY for the orchestrator: tools/out/wk/WK-244c/blind2 (tags OFF, 5 visions, grey = "which
goats share a rim shade"), keys blind2_keys.
WK-244c ROUND 3 TEAM JETPACK BUILT ac4de42 (kit 3, switch OFF): RED candy-stripe pack / BLUE cobalt pack + rim on round-1 inks. P2 / P3 / P5
pass; P4 strict floor not met as measured (noisy locator; idle 98.4 % / squash 94.4 % split by one threshold); P1 AD grade owed
(tools/out/wk/WK-244c/pack_masks_check.png). Blind set 3 READY: tools/out/wk/WK-244c/blind3 + blind3_keys.
WK-245v3 NAME TAGS V3 PINNED FLAGS (2026-11-22): built OFF, guards FAIL, blind sets ready. 342cafa pre-build (mirror rig -Skins, spec §9.8
frozen rules + OFF set1), 73c433e build (Tuning.tag_v3_mode 0; GB_WK245 = 3|hdr HEADER, ov|ovl OVERLAY). Guards (BACKLOG WK-245 v3 table):
M2 / M6 / M10 / M12 = 0 and no human flag ever hidden, but HEADER fails M1 / M3 / M4 / M5 / M7 / M9 / M11 and OVERLAY fails M1 / M3 (sports)
/ M5 / M7 / M9 / M11 -> neither can ship (§9.6). Two small bugs logged (hit-stop speed cap, own-core clamp side), not fixed. Blind material
tools/out/wk/WK-245v3_blind (set1 OFF / set2 / set3; arms in _answers) waits for the orchestrator's no-context testers (set1 first).
WK-245 NAME TAGS v3 RULED NOT SHIPPED 2026-11-22 (both arms fail binding guards M1/M4/M7/M9; blind sets not run; DECISIONS). Default tags stay.
WK-245 NAME TAGS V2 (2026-11-21 late): built behind a switch, NOT shipped. a59a421 = pre-build (record_match -KeepHumans N, recorder tag rect /
v2 QA fields / skins, OFF values frozen in docs/specs/name_tags_v2_2026-11-21.md §8.6); 13e5f6b = build (Tuning.tag_v2_on false; QA env
GB_WK245=0|1|lift, GB_WK245_TUNE). The motion half works (0 flips, 0 reversals < 6 f, M3 0-7 %, ball cover 0-5, cap side 0 wrong), but
readable tag-over-goat M4 (DS 89 vs <= 18, RB 137 vs <= 86), tag-on-tag M7 and association M8 fail in every mode; the tuning pass fixes
RB M1 only; the lift fallback is worse (M4 593 / 780). Per spec §8.4: back to ui-ux with the data (BACKLOG WK-245 table). Blind find-test
material ready, not run: tools/out/wk/WK-245_blind (README + key files). The default build is unchanged (old tag stack).
WK-CD10 SHIP c80f2ec (docs/audit/2026-11-21_cd10_playthrough.md; no P0/P1/P2; Herd 10 reads in play on day / dusk / night; CD9 fixes hold:
SKY LADDER 3/3 on the hint, courts match their cards, LAST PLAYED, FS5-9 hints, HIGH WIRE 0 uncredited top ring-outs, 0 FREE kickoff goals
of 19). Director rulings e733392 (CD10 RULINGS). Re-rank #15 filed WK-244 (P2 owner intent: all 10 goats in sports + picks follow the
seat between modes), WK-186b (sports tag blink: same-seed WK-186 ON/OFF, then a minimum hold), WK-241g (tritan + greyscale sims), WK-CD11;
folded CD10-03/06 -> WK-206, CD10-04 -> WK-226b, CD10-05 -> WK-175 watch (T1 pooled 28.9 %, not triggered), CD10-07 -> AUD-6 sunset.
IN FLIGHT NOW: WK-226 replication batch (headless #1, tools/out/wk/WK-226r_data/) · WK-230 build in the working tree (SportsMode.gd +
Tuning.gd, switch OFF; its spec docs/specs/wk230_dead_ball_fetch_2026-11-21.md is cited but NOT committed: commit it + bars before data).
2026-11-21 OWNER SESSION: (1) Herd 6 -> 10 SHIPPED in game (WK-241: MOPE goth / IMP devil / GRIT bearded / CHIVO luchador; brief a3afe3a,
lobby select bar e8a7d98, art c845fef..c007ef2, wiring 3bdd9d8, own bleats eb391c7, per-goat hitbox framing bc846e1; AD in-game Ship 739e57d,
blind read PASS beb3c0d). (2) ElevenLabs audio (owner's Starter plan, plan 31db8e1): music M1+M2 (0c1f763) + SFX batch 1 (a0cb525) behind
Options MUSIC SET / SFX SET = CLASSIC default; owner listen check pending (listen list items 6-7); music batch 2 HELD until then; owner
decision pending: ElevenLabs "share to Explore" toggle is On. Credits used 4,967 / 47,050. (3) Since then: WK-CD10 done c80f2ec, WK-243 done
ac14d06, WK-201c confirmatory NOT SHIPPED (dc41210; WK-230 first, then a third run). AUD-5 / music batch 2 stay HELD on the owner.
SESSION 2026-11-20/21: repo moved to D:\Projects\GottaBounce (67718ac; the owner deletes the old Dropbox copy by hand). GPU FIXED 2026-11-20
(AMD RX 6700S, Vulkan): perf, frame time and feel timing are valid with the screen on (2026-11-15..16 software-render numbers stay invalid).
Three cold passes, all SHIP on every mode with no P0/P1: WK-CD7 (f97899d), WK-CD8 (4e931e6) and **WK-CD9 (bc5e9a3,
docs/audit/2026-11-21_cd9_playthrough.md; every CD8 fix holds in real flows; human waits back to a 4.3-4.9 s median; 0 FREE kickoff goals of 17)**.
Done since re-rank #13: WK-225 b2811a8, 222 b3d397f, 224 38ea607, 223 ruled 9fa301a, 228 7b6a25f, soak PASS 1986bb7, 229 ee512d3, 213 ba14df4,
227 b0d836b+4f14e7c (art SHIP a874050), 175e 1917d1e (WK-184 won't-do), 210 7c5d5a1, 210b/210c 067cf41, 226 9e58de1, 211 99c468c, 208 ruled (a)
6395654, WK-CD9 bc5e9a3; WK-123b merged into WK-210 (CD9: co-op pass-through PASS). Ranked list: docs/BACKLOG.md.
Done since re-rank #14: WK-232a + WK-234 7cae6fc (SKY LADDER hint "FLY HIGH, THEN PRESS X / K JUST BEFORE YOU SPUTTER", X window fuel
40-10.5 measured; FS5-9 hints; PENDULUM PASS "WAIT FOR THE BALL TO SWING AWAY - THEN CHASE IT ACROSS"; ux nod pending; level note: PENDULUM
PASS window is tight even when timed right, see WK-234). ux FIX 4e8ab8b applied ae5fc28: FS3 now "FLY - TAP X / K JUST BEFORE YOU
SPUTTER" (mixed 2P panel 715 -> 648 px; P1 clear of the panel mid-climb), FS6 "AIM A SUPER X / K ACROSS THE LAST GAP" (aimed right clears,
unsteered X 0/6). WK-234 closed. WK-234b DONE 720cb83 (Trials panel dock avoids platforms + climb lanes: FS9 2P bottom-left, 4P SKY LADDER
bottom-centre with P3's lane clear, 1P FS1-9 unchanged, 0 in-play moves; side effect N&K 1P docks move off the wall pillars; ux nod pending).
WK-232b DONE c40255f (WK-232 closed): a fresh super press refused for fuel and not rescued by the buffer -> one low cough (jet_sputter 3rd
burst x0.78, SFX bus -10/-16 dB) + soot puff + red nozzle blink + 3 px shake; EventBus.super_refused; GB_WK232B=0|1|sfx|vfx; recorder
-DryPress fixture. Every event check passed kb + pad. Sound bars NEED A DIRECTOR RULING: "under the stingers" as written fails for the
OFF arm too (brawl bed only 5-7 dB under KO windows) and the "heard" window is biased (OFF med +4.0); re-derived from the isolated cue
(ON-OFF): +4.2 dB over the Trials in-band bed (thin), 13-15 dB under KO / super windows. the_bowl is a sports court -> brawl pair ran on
bumper_gauntlet. No art / ux nod yet. Details in the BACKLOG WK-232 232b note.
WK-232b sound ruled SHIP (-8 / -14 dB, 70478cb). WK-232b ART FIXES APPLIED 8d49642 (AD Fix 19b00f2): dud puff behind the body at the
flame's nozzle (44 px, live thrust dir), lumpy + drooping (scale 0.8, speed 150, gravity 140), double red engine-lamp blink (1.1, 0.18 s,
2 pulses), shake 6 px; also fixed the puff ramp ending opaque white (add_point re-sort; same pattern in ~10 other ramps -> new item).
Re-shoot tools/out/wk/WK-232b_v2_* (day fly/freefall, night gauntlet, bowl red neutral/aim-down, Butch sepia, WK-93 A/cue/tok strips);
art-director re-grade pending.
WK-235 DONE (code + strips; AD re-grade PER BATCH pending): 13 particle/line ramps built with add_point-then-set_color ended on opaque
white; now offsets + colors at once, authored stops. B1 6e31acf tok puff + sputter, B2 00e036d thrust fire / cyan / WK-48 puff (the
WK-232b day_freefall white disc is gone), B3 eea780c streak, flare, super blast, KO sparks, Ring of Fire, black hole, spawn + golden
telegraphs. Visible look changes for the AD: tok puff, sputter, WK-48 soot, thrust fire, super cone, Ring of Fire, golden telegraph.
Strips tools/out/wk/WK-235_* (BEFORE/AFTER rows); details in BACKLOG WK-235.
AUD-1 DONE bf7a1de (ElevenLabs soundtrack prerequisite, audit docs/audit/2026-11-21_audio_inventory_elevenlabs.md §3): play_music loops
.ogg; Tuning.music_set "old" (default, unchanged) | "new", env GB_MUSIC=old|new; Tuning.aud1_new_music slot -> file (M1 menu
m1_toybox_lobby.ogg, M2/M3/M4 brawl rotation, M5 sports, M6 trials, M7 scoreboard, J1 win jingle -> M7, J2 unlock, J3 reserved), trims
aud1_new_music_db (0 dB). New set: brawl rotates M2 -> M3 -> M4 (no back-to-back), each missing/unimported file falls back silently to its
old file. Rendered on 9102: old = title.wav -4 / gameplay_N + WK-208 trim (brawl, rocketball, trials) / scoreboard.mp3; new = all fallbacks
+ stand-in oggs proved new-file pick, trim, Ogg loop wrap (3 wraps, loop=false control stops), J1 -> M7 hand-off, J2, hush, stage 1 -> 2
music runs on. M1/M2 not delivered yet at commit time: once dropped in assets/music/, run `--headless --editor --quit` to import them.
QA: AudioManager.music_state(). Owner toggle on the listen list (#6).
AUD-2 DONE (Options MUSIC toggle + batch-1 check; NOTE the audit §6 table also suggests "AUD-2" for the render_elevenlabs.py tooling row:
producer, renumber one of them). a7e974a M1/M2 .ogg.import committed (loop=false like every music import; play_music sets loop). 15e36c1:
Options > **MUSIC CLASSIC / NEW** row under MUSIC VOLUME (ToyChoice, pad + kb, shell + pause-hosted), Settings [audio] music_set (absent =
Tuning default CLASSIC; env GB_MUSIC=old|new wins at boot), live: AudioManager.restart_music_slot() (menu M1 <-> title.wav; brawl old -> new
= session rotation slot, brawl_0 = M2 if none; new -> old = this match's gameplay_N draw + WK-208 trim). Rendered 1080p on 9102: M1 wraps
113.39 -> 0.23 s, M2 109.37 -> 0.37 s (offline seam jump below the median sample delta, no level step); persistence + env override across
restarts; 5 % menu band audit clean (8 rows, plate 42..1036 px, all text 54..1026). Stills tools/out/wk/AUD-2_*.png. Menu level: M1 -15.5
LUFS at 0 dB vs title.wav -11.8 at -4 dB = +0.3 LU. In-mix (WK-208 fixture: Wrecking Yard, bots 2,2,3,3, 45 s, -Music 1; method
tools/out/wk/AUD-2_scripts/trackshare_aud2.py = WK-208 trackshare + Ogg refs, reproduces WK-208 g1 s71 exactly):

| rec (tools/out/rec/) | track | music share | gain vs file | KO rise | countdown rise | super median | abs peak M KO / countdown |
|---|---|---|---|---|---|---|---|
| AUD-2_g1_old_s71 | gameplay_1 | -7.0 | -10.8 | +6.0 (n14) | +8.6 | +9.0 (n9) | -10.5 / -16.1 |
| AUD-2_m2_new_s71 | M2 | -7.5 | -10.7 | +5.9 (n5) | +8.0 | +6.4 (n12) | -11.0 / -15.8 |
| AUD-2_g1_old_s72 | gameplay_1 | -7.7 | -10.3 | +5.4 (n14) | +8.6 | +5.2 (n17) | -9.8 / -16.0 |
| AUD-2_m2_new_s72 | M2 | -9.1 | -10.4 | +6.9 (n13) | +9.0 | +6.7 (n13) | -10.8 / -15.4 |

WK-170 ordering holds on M2: KO above countdown in absolute level (+4.8 / +4.6 LU; CLASSIC +5.6 / +6.2, the countdown peak sits ~0.5 LU
higher over M2's never-quiet bed) and super median >= +6 on both M2 runs (CLASSIC s72 misses it at +5.2: run noise). Music share in line
(M2 -7.5 / -9.1 vs g1 -7.0 / -7.7; same gain), no trim needed (aud1_new_music_db stays empty). Runs are not deterministic on one seed (5 vs
14 KOs on s71), so these are not paired A/Bs. Unheard by a human: owner listen list #6. Seen in passing (not AUD-2, pre-existing): the
pause-hosted Options plate is slightly see-through, a goat name tag ghosts through a focused row (AUD-2_pause_options_classic_kb.png).
AUD-3 DONE e435b91 (36 el_*.ogg.import) + ba63b33: ElevenLabs SFX batch 1 (a0cb525) wired behind an A/B switch. Tuning.sfx_set "old"
(default, unchanged) | "new", env GB_SFX=old|new, Options > **SOUNDS CLASSIC / NEW** row under MUSIC (persisted [audio] sfx_set, live; the
WK-116 crowd loops swap in place, also while paused), record_match.ps1 -Sfx old|new. Tuning.aud3_new_sfx = key -> [[file, dB offset]] for
21 keys (only keys with a new file; opts.path overrides, gate_boing / pressure_slam / jet_sputter derivations untouched). Offsets = audit
target - LICENSES.md (smash light +5.3..+8.5, ball_hit +3.7..+8.0, ball_power +4.0..+6.2, ball_body +2.1/+2.7, rest within +-0.3); in-mix
corrections: KO -3.0 (at file match el_ko read +1.9 LU over the old KO pair: 2-10 kHz heavy into the +3 dB Stingers shelf), own_goal_groan
+9.4 (= awNo in-mix), whistle -1.0 (LK50 2.1 hot / M matched). el_ko_03 out of rotation (burst 0.25 s after the hit). New brawl KO =
el_ko alone (mm_quickdie layer dropped, audit §4 #3). Rendered 1080p on 9103: SOUNDS row kb + pad, shell + pause-hosted, live flip both
ways, persistence, env pin over saved; 9 rows needed Toy rows 80 -> 72 px + gap 12 -> 8 (plate 46.5..1033.5; ux nod pending); stills
tools/out/wk/AUD-3_*.png. WK-93 (Wrecking Yard bots 2,2,3,3 45 s -Music 1; Rocketball sports_court; tools/out/wk/AUD-3_scripts/ =
trackshare_aud2 + measure_cd502 + measure_run + bandclutter/beepband/touches/bandsource; runs not deterministic, not paired):

| rec (tools/out/rec/AUD-3_*) | abs peak M: KO / stage end / super / GO / beeps | KO rise | super med (>=+3) | beeps in-band | ceiling cl. (COUNTDOWN) | bounce p90 / band-dom. frames | 2-5k under mid | I |
|---|---|---|---|---|---|---|---|---|
| brawl_old_s71 | -10.6 / -12.2 / -12.0 / -15.6 / -19.8 | +6.5 | +6.2 (80 %) | +8.1 | 10 (0) | +8.1 / 14.8 % | 10.1 | -16.1 |
| brawl_old_s72 | -10.4 / -11.8 / -13.2 / -15.2 / -19.5 | +6.6 | +4.0 (65 %) | +8.6 | 4 (0) | +7.6 / 14.8 % | 10.3 | -15.6 |
| brawl_new4_s71 | -10.1 / **-22.9** / -10.7 / -15.1 / -22.4 | +7.4 | +7.6 (89 %) | +14.8 | 3 (0) | +12.9 / 10.8 % | **1.9** | -17.1 |
| brawl_new4_s72 | -9.6 / **-14.7** / -11.4 / -15.4 / -22.4 | +9.6 | +8.9 (100 %) | +16.4 | 4 (0) | +14.5 / 12.3 % | **2.2** | -17.2 |
| rb_old_s71 | goal -9.5 / super -13.4 / GO -16.8 / beeps -15.0 | - | +5.8 | +3.4 | 2 (0) | +6.0 / 22.2 % | 2.5 | -17.4 |
| rb_new_s71 | goal -10.6 / super -13.0 / GO -16.8 / beeps -18.4 | - | +5.9 | +5.6 | 2 (0) | +12.4 / **29.8 %** | 2.7 | -17.4 |

KO iterations (abs peak M, s71 / s72): file match -8.8 / -8.5, -1.9 -> -9.3 / -9.4, -3.0 -> -10.0 / -9.0, -3.0 without el_ko_03 -10.1 / -9.6.
Smash in-mix at parity (-11.3 / -13.4 vs -11.5 / -13.2); ball touch rise +5.6 vs +6.4, abs LK50 -14.2 vs -14.9; goal rise +8.2 vs +9.6.
**FAILS the WK-170 ladder on NEW brawl: stage end < super (both seeds) and < GO (s71).** Cause: brawl STAGE_END starts 0.6-0.9 s after the
last KO; CLASSIC's window caught mm_quickdie's 2 s tail, the 0.8 s el_ko is over by then (no stage-end sound exists in either set; CLASSIC s71
already had stage end 0.2 under super). Options for the director: (a) window artifact like WK-208, (b) keep mm_quickdie under el_ko as a tail,
(c) source a stage-end / round-over sting. Also NEW: combat 2-5 kHz only ~2 dB under the mids (bar >= 8.7; KO windows hold ~50 % of 2-5 kHz
and ~79 % of 5-10 kHz energy: el_ko's sparkle), whole brawl mix ~1.3 LU quieter (I -17.1 vs -15.9), music share ~1-2 dB up; Rocketball 1.0-1.6
kHz band busier (band-dominated frames 22 -> 30 %; all 4 new bounces sit in-band, balloon_pop did not). Rocketball ladder holds fully on NEW
(CLASSIC has beeps over GO). Nobody has heard any of it: owner listen list item 7.
AUD-4 DONE e6e19f4 (the code + this line landed inside the WK-241d portraits commit: a parallel agent committed while these hunks were staged; message lies, content is AUD-4 only in Tuning.gd / AudioManager.gd): sports-only trim on the NEW bounce, Tuning.aud4_new_bounce_sports_db **-6 dB** (added in AudioManager._on_surface_bounced only when _sports_active() and the new set plays el_bounce; brawl + CLASSIC untouched). The ruled -2 dB MISSED the bar, so the value is the smallest swept pass (director may veto). Same WK-93 fixture as AUD-3 (sports_court bots 2,2,3,3 45 s s71 -Music 1 -Sfx new; tools/out/rec/AUD-4_*, scripts tools/out/wk/AUD-3_scripts + AUD-4_scripts). Rocketball band-dominated frames (bar <= CLASSIC + 3 = 25.2 %): CLASSIC 22.2 / 22.0 (repeat), AUD-3 NEW 29.8, -2 dB 26.4 / 26.3 (repeat), -4 26.1, **-6 21.3**, -8 17.1 (per-frame relative metric: a quieter bounce still owns its frame until it drops under the bed). At -6: bounce-band p90 +9.0 dB (CLASSIC +6.0, AUD-3 NEW +12.4), ball touch rise +6.3 LU (CLASSIC +6.4, AUD-3 NEW +5.6), ladder holds goal -10.7 > super -13.5 > GO -16.8 > beeps -18.6 abs peak M, I -18.9 LUFS (CLASSIC -17.4; inside the audit -16..-19 band, near its floor), TP -1.6. Brawl spot-check AUD-4_brawl_new_s71: KO -10.3 / super -11.0 / GO -15.1 / beeps -22.6 (AUD-3 new4_s71 -10.1 / -10.7 / -15.1 / -22.4), bounce p90 +13.8 (+12.9) = unchanged, as the code path is sports-only. **2-5 kHz brightness re-measured non-KO (ruling 2): brawl NEW 2-5k under mid 3.8 dB** (AUD-4_brawl_new_s71; AUD-3 new4 s71/s72 3.5 / 4.0) with chunks overlapping [kill, kill+0.8 s] dropped (1.5 s window: 3.8 / 3.6 / 4.0) - still FAILS the 8.7 bar; CLASSIC non-KO is 7.0 / 6.8 (its whole-combat 10.1 leaned on mm_quickdie: KO windows held 58 % of CLASSIC mid energy), so CLASSIC would fail the re-scoped bar too. Outside KO windows NEW mids match CLASSIC (45.1 vs 46.3 dB rel) and 2-5k sits ~2 dB hotter (41.4 vs 39.4): the smash/super takes, not el_ko. Unheard by a human: owner listen list item 7.
AUD-6 DONE e9f95a7 (ux Fix ee9d6be; closes WK-242): toy_plate alpha 0.97 -> 1.0 (pause > Options no longer shows the match through);
Options rows now CONTROLS, MASTER / MUSIC / SFX VOLUME, MUSIC SET, SFX SET, SCREEN SHAKE, RUMBLE, FULLSCREEN ("SOUNDS" -> "SFX SET",
"MUSIC" -> "MUSIC SET"; listen list 6-7 renamed); a SFX SET flip plays one "bounce" 0.10 s later in the chosen set (timer runs paused).
1080p on 9102: tools/out/wk/AUD-6_title_options_{kb,pad}_1080.png, AUD-6_pause_options_islands_void_kb_1080.png (ZIGGY / BUTCH behind the
plate, nothing shows through; empty plate strip 2 colours vs 18 in the AUD-2 still). Sunset rule (ux doc): when both A/B rows retire,
rows go back to 80 px / gap 12.
WK-241b BUILT e8a7d98 (Herd Lobby SELECT BAR, spec docs/specs/herd_lobby_10_2026-11-21.md): roster-size driven lobby; SelectBar.tscn
(medallion row + one SeatToken per seat: hop / wrap pop / lock stamp / un-ready / join / leave / disc / reclaim / held-end nudge, tokens
hidden until the 0.03 s stagger ends), RosterMedallion 132x104 (badges gone, browse lift + MedallionFocus ring), theme SelectTray /
SeatToken* / Medallion*, Tuning "WK-241 select bar" block. CPU goats = BrawlMode.bot_skins(humans, n, GameConfig.cpu_seed) for the tray AND
spawn_plan (seed rerolled on forward lobby entry only); title bobbers = per-boot cast from the whole roster (>= 2 new goats, column dE >= 30).
SHIPPED ROSTER STAYS 6 (new art/names not in yet). QA-only env GB_QA_ROSTER10=1 adds TESTA-TESTD placeholders (borrowed art, test colours).
Rendered 9102, 1080p + 720p, pad + kb, QA-10 and shipped-6: tools/out/wk/WK-241b/ (1080_* / 720_* / six_* / title_* / cpu_* / hud_* /
sheet_*). CPU preview == match CPUs through match + 3 rematches + CHANGE SETUP; forward re-entry rerolls. ui-ux grade PENDING (spec §11).
WK-241h DONE bc846e1 (AD "SPRITE_BALL_CENTER" code look): rendered per-goat measurement (hitbox drawn, both facings, wall + floor) put the six
ball centres at x 0.583-0.634 / y 0.488-0.623 -> per-goat data PlayerIdentity.SKIN_FRAMING {ball_center, ball_frac} + framing_for(skin);
Player idle pose + scale read it. Ball centre vs hitbox now within 1.2 px for all six (was up to +9.4 px forward, VEX +16 px low -> no
longer sinks into floors). ball_frac kept 0.66 (no size change; remaining 2-12 px wall overlap = ball size, art call). Charge/squash poses
pixel-identical. New four: NO rows yet (art changing) - WK-241e measures them with tools/framing/ (shoot.sh + measure.py) and adds rows.
Evidence tools/out/wk/WK-241h/. Details BACKLOG WK-241h.
WK-241e DONE 3bdd9d8: the Herd is 10. MOPE (indigo #2D12B2) / IMP (wine #8E1450) / GRIT (pine #1F7A5A) / CHIVO (aqua #2BD9CA) are roster
positions 7-10 (PlayerIdentity + HerdLobby HEROES with the brief blurbs); GB_QA_ROSTER10 placeholders retired. SKIN_FRAMING rows measured on
the final idles (indigo (0.595,0.514) wine (0.621,0.520) pine (0.610,0.514) aqua (0.643,0.510); ball centre vs hitbox <= 0.7 px after);
intake padding is no longer needed for centring (CHIVO/GRIT bottom rows can go; IMP/MOPE right pad is a SIZE fix -> needs ball_frac).
Bleats: TEMPORARY borrowed voices (MOPE=ziggy 0.84, IMP=vex 1.18, GRIT=butch 0.78, CHIVO=billy 1.14, # WK-241f) until 241f lands.
Sports unchanged (Brawl/Trials only). FOUND + FIXED: goat-colour TEXT on the chocolate plate (CPU name tag, kill-list chip) was unreadable
for MOPE/IMP/GRIT -> PlayerIdentity.text_on_dark (L* >= Tuning.herd_dark_text_min_l 55; the six unchanged). Rendered C/D/E pass on 9102
(1080p, staged paused frames at brawl 0.56 / far 0.46 zoom + live): C1 PASS all four on day/dusk/night/night stadium (GRIT + CHIVO hard gate
PASS; MOPE weakest at night: body ~ nebula, read carried by cap + eye + bone horns), C3 deut/prot PASS by pattern (IMP-GRIT deut and POGO-CHIVO
deut are pattern-only), C4 damage IMP Lv1/Lv2 >= BILLY, C5 CHIVO + Unlimited Boost PASS, C7 ghosts PASS (GRIT/CHIVO ghosts both pale teal on
day: beard vs mask), D1 lobby 76x64 + 114x96 PASS, D2 HUD/kill list/score/victory PASS after the text fix. Stills tools/out/wk/WK-241e/.
Not done: E blind-read (no-context agent), art-director C/D/E grade, ux grade of the 10-goat bar with real art, 241f bleats, CATALOG/bible docs.
WK-241f DONE eb391c7: the four new goats speak with their own bleats (dd991ce files), pitch 1.0, trims from an in-game Master-bus capture
(K-weighted 400 ms max M vs BUTCH -15.3: MOPE +1.2, IMP +1.3, GRIT -0.9, CHIVO +0.6; six span -16.5..-13.8; tools/out/wk/WK-241e/241f_*).
Verified rendered: lobby READY stamp key per goat, keyboard J taunt (bleat_mope), bot taunts, ghost bleat_ghost_mope at x1.189.
WK-241e F1 DONE eb391c7 (AD 739e57d): FIRST BLOOD! / MATCH POINT top band lifted to L* >= Tuning.herd_arena_text_min_l 62
(tools/out/wk/WK-241e/F1_firstblood_sheet.png); centre + match-end text at 55. Empty-slot silhouettes F1_lobby_empty_silhouettes_new4.png.
WK-201c v3 HELD PRE-DATA (spec §9.17): at the v3 n the frozen bars fail HTF ~88 % of the time even at its measured best case (single-court G2 on HAMMER/SCRAPHEAP bot = real -12..-18 % goals/min cost; primaries 0.34); batch NOT run, build 33de0a5 ready on D:, seeds 121-130/141-150 reserved; NEEDS director ruling (options a/b/c in §9.17). Headless slot FREE.
WK-201c CONFIRMATORY TRIED (prereg b54217d, build 0296e79, 225 runs): NOT SHIPPED - P1 now passes (bot 3/842, Wilson upper 1.04 %; couch 0/446) but P2c "<= 1 lift over 8 s per arm" fails with 2 (dead balls 162-290 px from a mouth, inside the 600 px doorstep, untouched by L3 for 10.6-10.9 s = WK-230) and per-block G2 HAMMER bot goals/min (-22.5 %) is outside the noise rule; every other bar passes. Mode stays 0. Escalation in spec §9.13.2 (fix WK-230 + re-run P2c, or re-state P2c as a rate before data). Headless slot FREE -> WK-109b.
WK-201c TRIED 09cd1fb (prereg a12ea69, build 0ba1be6, 117 runs): HTF NOT SHIPPED - P1 bot free goals 2/376 = 0.53 % vs the 0.49 % line (one goal, one run: BOWL bot seed 62, far-ball fallback lifts) + per-block G2 CENTER hum goals/min -24 % and G7 SCRAPHEAP bot underside outside the noise rule; everything else passed (couch F 3.3/4.3 % -> 0/328, all seats 3.4/4.1 % -> 0.28 %, lift p50 hum 0.28 s / bot 0.75 s, p90 <= 1.44 s, 0 lifts > 8 s, E <= 1.21, pooled guardrails all in). sports_gate_open_mode stays 0; HT/HTF behind GB_WK201C=ht|htf. NEXT for WK-201c = game-designer call (spec §9.13.1: confirmatory HTF re-run on fresh seeds vs HT). Headless slot FREE -> WK-109b A/B is unblocked. Data tools/out/wk/wk201c/.
WK-164b DONE c9a84fa (G passed every pre-registered bar on fresh seeds: wk108b_guard_turn_mult 3.0 -> 2.0, couch own-goal Wilson upper 4.74 % <= 5.86 %, sharp guard turns -88 %; headless slot FREE). WK-186 DONE fe39b9c (tags: arcs + ball as soft obstacles;
over-ball -33/-12 %, flip-backs +10 % pooled = inside noise, NOT shown no-worse) + WK-231 DONE 3bef8d9 (OPEN! above the crossbar), ux Fix
1ba5e16 applied 5844779 (also fades on name tags, 6 wpx pad, alpha 0.30; ux re-check pending): lane H free, port 9103 released. Headless queue: (WK-164b done) -> WK-201c A/B -> WK-109b A/B -> WK-206 -> WK-226b ->
WK-218b re-measure (slot-filler: if the next item's deps are unmet, run the first whose deps are; WK-206 has none).
Specs ready: WK-201c HIT TO OPEN (Phase 0 -> HTF, bars re-ruled pre-data); WK-109b HEAVY BALL (Phase 0 go 472c75f; ball constants
loop-decidable 9e76a20). Filed at re-rank #14 (CD9): WK-232 (P2), WK-233, WK-217b, WK-234, WK-CD10.
NEXT-10 (re-rank #15): 1 WK-244 all 10 goats in sports + seat goat memory (P2 owner intent; a design call now, c memory now lane L, b build
sized by the call) · 2 WK-230 dead-ball fetch (P2/S, IN FLIGHT; commit spec + bars, then A/B headless #2) · 3 WK-186b sports tag blink
same-seed check -> minimum hold (P3/S, lane H) · 4 WK-241g tritan + greyscale sims for 10 goats + team pairings (P3/S, art, no Godot; feeds
244a) · 5 WK-226 replication -> WK-226b + CD10-04 (P3/S, headless #1 RUNNING) · 6 soak #3 after Herd 10 + ElevenLabs (P2/S check, next free
rendered lane) · 7 WK-201c v3 HTF (P3/S, headless #3) · 8 WK-109b HEAVY BALL (P2/S, headless #4) · 9 WK-206 + CD10-03/06 (P3/S, slot-filler)
· 10 WK-218b THE BOX (P2/S, edit after 201c v3 + 109b). Headless: 226 repl -> 230 -> 201c v3 -> 109b -> 205b -> 218b re-measure; 206 fills.
Rendered-slot order: WK-244c -> WK-186b -> soak -> WK-244b. Next cold pass: WK-CD11 (after WK-244 a+c(+b) + WK-186b + the 226 replication
are ruled, or ~6 deliverables).
CD9 watch answers: WK-223 tags calm (WK-223b NOT pulled); WK-191 SD showdown stays ON; WK-227 heat mix stays; WR in sports: humans, not the
CPU, sit below 10 fuel 25-29 % on LONG HAUL -> CD9-04 watch (no-batch analysis on deck); golden race: near-one-goat fixed, far / hazard drops
-> WK-226b.
WK-226 REPLICATION DONE (605c91b prereg, seeds 81-90, DECISIONS 2026-11-21): WK-226 CONFIRMED (decided 25.4 -> 12.2 %, p < 1e-6), stays ON.
Hazard-sweep filter alone NOT shipped (wk226b_on false): sweep drops 34 % -> 0 on hazard arenas but decided +13.8 pts (bar +3) - design call
(hazard-clear centre spawners) before a retry. Headless sim is not run-to-run deterministic (same-seed runs diverge ~frame 243). Headless slot FREE.
WK-205b BUILT 7bb349a (Dropshot invade): tip "SMASH IT INTO THEIR FLOOR · DON'T LET IT DROP · FIRST TO %d" + card "Smash it into their floor.
Don't let it drop." (kb + pad stills, 28/32 px, in safe area); Tuning.wk205_chaser_crosses = false (rank-0 chaser exempt from K5; env GB_WK205
1/0/ref); round_stats[].wk205_side side probe (S_seat, F_follow, crossings, H_empty, invasion point). WK-93 rec WK-205b_beach_on looked at.
Prereg FROZEN 732afc7, re-frozen 89db4ce with director rulings (2200fc5: B2 like-for-like, B5 ON > OFF; spec §14.8), clean build 5a4a2d1 on D:
(tools/out/wk/WK-205b_data/build);
A/B waits for the headless slot (after WK-201c, WK-226b, WK-109b). Pre-batch flags in BACKLOG WK-205b (B2 pilot, DOME B3 floor, BEACH blurb).
WK-233a-2 WIRED c573fcc: CENTER PITCH + LONG HAUL draw interior_stadium_day, THE BOWL interior_stadium_sunset, THE BOX interior_box_hall
(3 ArenaRenderer.INTERIORS entries + interior_painting + sky_top/sky_bottom = housing; the_box.json: painting + 2 sky keys only, no geometry).
Rendered 1080p stills on port 9102, card | still pairs tools/out/wk/WK-233a_<court>_{kickoff,rally}.png (+ _1080 raw, box/bowl goalshake):
all 4 read as their card's place; ceiling bar / posts dL* >= 45 (box posts 35, tightest); no letterbox in goal shake. AD final grade PENDING.
Remote: origin = github.com/Ender22/GottaBounce; agents may push (owner removed the block 2026-11-16): `git push origin weekend/polish`.
Owner checklist: docs/feedback/owner_questions_2026-11-16.md (+ owner_questions_2026-11-20_listen.md).
WK-38: automation server is OFF unless --gb-port is passed. Don't pipe/redirect run_game.ps1. Recordings keep audio.wav.
Frame cleanup: `python -I tools/sweep_frames.py tools/out go`. Stall check: no output > 45 min + no Godot -> TaskStop + recovery agent.
CONCURRENCY CAP: <= 3 agents running Godot at once, <= 1 headless batch (and <= 2 processes per batch). WK-164b's batch is finished (slot free).

**WEEKEND POLISH RUN (started 2026-11-14, branch `weekend/polish`, UNATTENDED — owner: "i dont want to be
involved much, this project is about seeing what ai can do on its own"):** owner verdict after a 4-month gap:
"kinda fun but a shitty prototype... nonsense controls (B opens pause on xbox)... 2 users using 2 controllers
totally cant select their character like a normal game". Procedure `docs/WEEKEND_LOOP.md` (re-read every tick) + lessons `docs/WEEKEND_LESSONS.md`;
ranked work `docs/BACKLOG.md` (79+ items from 3 audits in `docs/audit/2026-11-14_*`); standard
`docs/COUCH_CONVENTIONS.md`; autonomy rulings DECISIONS 2026-11-14. Studio gained CCGS-adapted roles (producer,
accessibility-specialist, sound-designer, performance-analyst) + skills (ux-review, bug-triage, team-polish,
soak-test, scope-check) — `docs/reference/CCGS_IMPORT.md`. `.claude/settings.json` deny rules block push /
destructive git / recursive deletes (they match whole command text — reword commit messages that mention them).
DONE: WK-01 Start/Esc/P pause, B never pauses, pause-owner gating, no input leak on resume (933a77a, QA 8/8);
WK-02 4-fighter cap + HUD hides unused cards (933a77a). DONE: WK-03 InputRouter + WK-04 one device per human (0 cross-moves, rendered) (1191757). DONE: WK-05/06 Herd Lobby: per-controller join/pick/ready, routed, old CharacterSelect deleted (fe2a99c). DONE: WK-08 goat colour everywhere + WK-10 P# pips / CPU tags (4e7caf6). DONE: WK-81 lobby must-fixes + WK-07 RULES flip panel / per-mode rules / CHANGE SETUP (1080p rendered) (f1a9fdd). DONE: WK-22 KO blast art (4 tintable layers; art-director grade on WK-23 frame) (5a999db). DONE: WK-09 pause finish (hold-confirm, P# header, lobby style) + WK-11 end-screen input gate + WK-80 nits (5926f10). DONE: WK-12 painted backdrops on all brawl arenas (4ba5d88). DONE: WK-23 edge KO blast + WK-24 attacker-colour hits + WK-82 hold-B + WK-86 powerup spawns (4d5d356). DONE: WK-17 bundled Lilita One + Fredoka fonts (5672f04). DONE: WK-21/41 between-stage flow (designed 4.8s/6.2s; wall budget blocked on WK-91 hitches) (43b6abc). DONE: WK-91 closed: slowness was display-off standby throttling; game runs 120fps; texture cache fix (da8337b). DONE: WK-93 recorder + WK-94 smooth bot aim + WK-96 pendulum smash/swing + WK-97 black hole z-order (recording-verified) (9a2ee3f). DONE: WK-15 goal teaching + WK-88 naming + WK-92 font follow-ups + WK-36 off-screen bubbles + WK-27 sports team lobby (a4955e7). DONE: WK-95 owner flight ruling: steerable normal flight + super=attack bot brain (M1-M9 pass; bot traversal supers 27.6->13%) (4135884). DONE: WK-87 Trials panel avoids the goal + WK-100 display-off warnings (843c6c2). DONE: WK-104 kickoff freeze + fair toss, WK-105 sports sounds, WK-106 goal banner + credit (5f34080). DONE: WK-95e bot regressions fixed + HOT rule ON (traversal supers 9.8%) (a362ad4). DONE: WK-121 master limiter + sports hole-fall puff + tile sounds (a1ada05). DONE: WK-107 LONG HAUL fits the screen (834ecda). DONE: WK-18 28px text floor (2aa8f87). DONE: WK-20a measurement study + rulings (self-KO = Ra) (2721c7c). DONE: WK-20c self-KO = 0 by default + RULES toggle (6f4f51b). DONE: WK-123 Flight School teaches the super again + co-op lanes (7fe4ce4). DONE: WK-108 sports bots: route-around, track-back, keeper, cross (own goals 25->21.5%, kickoff goals 32->25%) (ee80867). DONE: WK-25 KO credit pop + kill list (2eef67e). DONE: WK-124 sports restart 2.67s (540f863). DONE: WK-127 bots stop self-KOing (37.8->17.8%), median brawl stage 8.4->13.8s (25e2c86). DONE: WK-111 sports victory screen (team, stats, MVP) (b4eb885). DONE: WK-37b ghost goats (float, bleat, puff cloud; kingmaker fences) (1186bcf). DONE: WK-122 sports courts painted edge-to-edge (e3e11d5). DONE: WK-34 panel kit A (Pause/Options/ScoreScreen one look) (8051d4f). DONE: WK-132 sound voice pool fixed (7764470). DONE: WK-37c ghost follow-ups (stacking, visibility, BAAA placement, blocked feedback) (ee46c22). DONE: WK-35 panel kit B + WK-34 review fixes (whole match flow in one cream look) (9498e0f). DONE: WK-37d ghost identity tags + islands_void lift + consts to Tuning + bleat gap 2s; CD2-06 pip/banner (art-director regrade pending) (b76d36f). DONE: WK-128 relight bill ON (bill-only); refund gates OFF pending WK-135; rr_allpads nav pilot regression accepted (DECISIONS 2026-11-15) (3e1a5b0). DONE: WK-37e art-director tag fixes (4/4 pass rendered + recording) (6c0d612). DONE: WK-66a sports nets in game (goals Ship; Dropshot net F1-F4 + blind read 'volleyball net') (2bd049c). DONE: WK-53b living taunt + WK-26 super-aim wind-up sound and target '!' (rendered + recording; ScoreScreen taunts + bleat-on-fire -> WK-53c) (4ca9472). DONE: WK-66b Trials gold goal cage (blind read 'goal net'; solved glow weak + parallax shows through mesh -> WK-66c) (19d924a). DONE: WK-13 BRAWL default focus + chips + equal heights; WK-42 HUD hidden behind Victory + button sizes/copy (green REMATCH style left for WK-14) (b2ac978). DONE: WK-14 focus style, WK-40 BACK chip, WK-38 stamp + server gate, WK-39 cursor (ab11c61). DONE: WK-120 sports 2V2 auto default + WK-125 lobby auto-join (PARTY PICK ribbon not built) (bbe6996). DONE: WK-85a Trials sky drop + no floating props (blind read: falling = losing a life; no formal art-director grade) (2702dc0). DONE: WK-117 sports copy, WK-52 unlock banner card, WK-113 sports legend top-docked (narrow-court overhang noted) (5a74fa8). DONE: WK-85 tall-arena backdrop horizon + full-height themed bodies (no art-director grade; twin_towers rock fill pebblier) (5ea164e). DONE: WK-66c glow + pocket shade + test-7 capture (Dropshot tape re-art stays contingency) (334b45f). DONE: WK-29 device-aware glyphs (keyboard/pad/mixed) (9eb3c60). DONE: WK-137 Brawl-only callouts + WK-37f ghosts out of terrain (1f5b64d). DONE: WK-28a disconnect grace, WK-138 honest lobby prompts, WK-83 nudge + safe area (ui-ux verdict pending) (6e57111). DONE: WK-33 controls screen, WK-139 end-screen kit, WK-140 quit dialog (7cb2f9f). DONE: WK-143 RULES pills, WK-145 lobby nits, WK-149 horizontal safe area, WK-141 legend first-frame + sports one-row (a1904ba). DONE: WK-142 Trials celebration + next circuit, WK-44 options shake/rumble, WK-144 quit lands on mode select (2e406dc). DONE: WK-119 sports team tags + persistent CPU tag, WK-146 HUD collisions, WK-147 Trials one goal surface (225c9a5). DONE: WK-60 select copy + WK-60b preview layout (painted court art still WK-65) (614f456). DONE: WK-150 tag avoidance + WK-148 sports first-frame cover (root fix in PartyMatch -> WK-148b) (b8be06d). DONE: WK-151 WASD menu navigation (5521929). DONE: WK-28b in-match disconnect overlay + toasts (no ui-ux verdict yet) (ece86c2). DONE: WK-136 near-empty relight min thrust (d23d2a4). DONE: WK-65 painted court cards + RANDOM crest + Dropshot mode card (HAMMER YARD/MINEFIELD dE 17.3 < 20 noted) (e6d7483). DONE: WK-148b sports camera start snap (cover off) + WK-131 badge flash fix (95d4723). DONE: WK-20e R2 spawn truce shipped + carousel soft-lock fix (4282309). DONE: WK-131 kickoff gates at 3.5 s (A/B 2.8 % kickoff goals, rally 10.4 s) (3c35d59). DONE: WK-153 CD4-01 session arena decks + Islands Void sky drop (361b6d2). DONE: WK-79a measured + WK-79b P1 mix applied (verification recording with audio pending) (eb22764). DONE: WK-154 padlock drain ring + WK-155 kickoff gate cues (art grade on red-goal pole contrast pending) (264646f). DONE: WK-162 cloud bank no longer reads as a floor (cb8d40d). DONE: WK-108b round 2 (K3 + K5 ON; rest -> WK-164) (HEAD). DONE: WK-163 stinger bus + KO sting (KO +7.7 LU, goal +8.7 LU) (758e163). DONE: WK-165 slam trimmed (719cf00). DONE: WK-156..159 CD4 nits (1da373f). DONE: WK-31 danger + stocks on player cards; mixed-couch footers (b131ac6). DONE: WK-19 rumble verified (WK-160) (27ead00). DONE: WK-30 keyboard parity verified (WK-160) (27ead00). DONE: WK-160 re-check sweep (27ead00). DONE: WK-166 disconnect follow-ups + bounce rumble threshold (54150be). DONE: WK-116 pressure nets shipped ON at +75 % (14ff3f6). DONE: WK-167 bots spend last fuel (dab9528). DONE: WK-65b MINEFIELD card re-roll (20ae38f). DONE: WK-20d closed (Phase A, no R5/R6) (9684fc6). DONE: WK-170 CD5-02 audio priority (5555fa6). DONE: WK-172 deck repeats + WK-171 RULES helper (9f711f2). DONE: WK-99 notch + bill flash, WK-173 overlaps, WK-178 ghost timing (fa785dc). DONE: WK-176 soak pass (30fdade). DONE: WK-174 not reproduced (held-D-pad wrap; harness tap = hold) (30fdade). DONE: WK-118 not reproduced (30fdade). DONE: WK-46 menu repeat + WK-179 soak fixes (17ffa8d). DONE: WK-110 match point / golden goal + GOALS stepper (1d09784). DONE: WK-181 SD revives only the last two; window in game time (4f5e429). DONE: WK-180 bumper art + decals + unlock ribbon (square bumpers + meadow corner tufts -> WK-182) (d89f7fc). DONE: WK-182 square bumpers + art-grade fixes (bcaba08). DONE: WK-169c showdown polish shipped (audio hush/stings, gold card frames, golden tank art, CPU golden-seek latch + reach guard; race p 0.8 ruled) (83d92d9). DONE: WK-190 accepted (dead share = format arithmetic; spec wk190); WK-191 SD showdown ruled, build OFF + A/B 190b queued (2044882). DONE: WK-175c wall refund feedback (ding+flare paying wall, tok+puff blocked; per-mode gate scope wk175_gate_modes; gate still OFF) (fc4591c). DONE: WK-191-prep SD showdown built OFF + forcesd rig; 190b A/B on RIG=all (f88027c). DONE: WK-187 end-screen mash guard (A+B quiet gap on Brawl/Sports/Trials, arm click, early-arm press, frozen goats fade) + WK-194 WINNER! plate; UX SHIP (2ad8b75, bd82551). DONE: WK-175 WR wall-only refund gate ON in brawl (cues WK-175c/e; sports later) (2c06fb6). DONE: WK-195 closed: not a bug (rematch zeroes damage+sticker on first frame; WK-187b shot was mid-combat) (02a5fae). DONE: WK-66d Dropshot courts get their own paintings (beach re-graded to art-director numbers; reef/dome Ship) (82a7f7d). DONE: WK-45 distinct UI sounds (Kenney CC0; every UI event its own last_sfx id; join pitch P1->P4; unheard by a human) (71ad7fe). DONE: WK-197 sports legend reads on any court: tip banner on the cream panel-kit plate, post-touch dim fades only chip plates (alpha 0.6, text/banner opaque), chip/banner over the ball fades fully; chip text vs faded plate 5.5-8.2:1 on beach/reef/dome/soccer, banner 10:1; ux Fix applied (837a021). DONE: WK-198b Dropshot net = postless rope curtain (blind read net 3/3; art-director Ship; hem/cord polish optional) (b5d7356). DONE: WK-199/200 end-screen focus moves tock ui_move (arm quiet), ui_click off menu paths (row pop/intro card -> ui_card_flip, reveal -> ui_ready stamp; Cannon/KeyToken keep it as world sounds), lobby ping = ui_ping at the seat's join pitch (07dd25a). DONE: WK-189c golden-drop fair point + L3 in-reach seek SHIPPED on a pre-registered confirmatory pass (fresh seeds 41-45, target n 70/66): target median far 1669 -> 662 px, collected/went-live 0.34 -> 0.68, Cliff 1664 -> 1155 px, 0 script errors, self-KO 0.149 -> 0.205 (<= +0.10) (49c427a). DONE: WK-191 SD showdown ON (190b R1; T-191h re-ruled: SD convergence 1/3 vs normal 2/3, n=3; parking/heal hand-off pass) (09bde97). DONE: WK-196 sports kickoff blink floored 0.35->0.75 on sports courts (Tuning.wk196_sports_blink_floor; Brawl/Trials keep 0.35): goats trackable on beach/reef/dome/soccer at the trough, outline dL ~1.8x (reef Billy 55->98, dome P1 32->57), still a 7 Hz 0.75-1.0 pulse; evidence tools/out/wk/WK-196_{before,after}_*.png + WK-196_goat_crops_sheet.png; art-director/ui-ux nod still pending (f3dbf9d). DONE: WK-212 tools/out/.gdignore tracked; stale .godot/imported entries clear on the next full reimport (6cb97c7). DONE: WK-90 hit-stop real-time + FPS-independent: measured timers were fine, frame quantisation was the bug (30 fps: 61 ms freeze -> 33 ms, 120 ms ease -> 200 ms); 120 fps within 3 ms of design so designed values kept; Juice now blends per frame on the engine unscaled clock -> game-time freeze within 0.7 ms of design at 30/60/120, Movie Maker KO 134 ms lost = design; constants moved into Tuning (fc42639). DONE: WK-101 stage load off the STAGE_INTRO tick: BRAWL prebuilds the next level off-tree in SCOREBOARD; root cause was GravitySource moon/black-hole cold loads + per-load image passes (now session-cached); powerup icons kept (bubble-spawn 13 ms tick gone). 180 s/15+ stages 1080p: STAGE_INTRO max 86.5->15.5 ms, 0 frames >33 ms; COMBAT max 37->18 ms; CD7 64 ms not reproduced (follow-up WK-213: ScoreScreen entry tick ~15 ms) (4de79bb). DONE: WK-203/193 couch stays seated: CHANGE ARENA/COURT on end cards, CHANGE SETUP keeps READY, quit-to-menu keeps seats (6c5af84, de13b3c, ux Fix 4eac642; 20/20 checks; director grade of re-shoots) (4eac642). DONE: WK-192 sports end card always adds up: rally-long team last-toucher credit (12-touch log overflow fixed) + OPPONENT ERRORS row; 5/5 rendered matches sum (director grade of WK-192_rb1 max case) (ac6fe24). DONE: WK-202 Trials objective panel: clears goat/deck/goal/cards, pops once per stage change, 0 in-play moves in 52 runs (fades if ring passes under), full copy + dash line breaks (5f3f2c3, ce6b094) (ce6b094). DONE: WK-215 ORBIT goat framed off-screen at the countdown (reproduced in a normal ORBIT run: Liftoff goat at y 1308/1080) - planet bodies now count toward camera bounds; WK-93 before/after Moonwalk in-bounds off-viewport 46 % -> 0, Twin Moons 8 -> 0 frames; DECISIONS entry (597f74b). DONE: WK-214 Trials 2-4P goats spawn side by side on their start deck (lateral seat spread + 27 start decks widened to 560 px away from the course, 2 gates moved off hazards); 123 spawn stills 2/3/4P on 5 circuits (15661f3). DONE: WK-48 dry-tank sputter: below super_boost_min_fuel (thrusting or boost held dry) the flame dulls/shrinks/cuts out per jittered cough + soot puff + quiet jet_sputter (chopped thrust loop, 260 Hz-1.1 kHz; human -18 / CPU -24 dB, 0.3 s hold-off after the goat's ding/tok, per-goat + shared-CPU gaps, <=2 voices, FILLER tier). Accept: fuel 3 -> sputtering + puff emitting (kb + pad), fuel 50 -> not. WK-93 rec WK-48_brawl: 36 coughs/13 heard (0.28/s), max 1 overlapping, 0 near a wall cue; cough ~-38 dBFS RMS, ~11 dB under the in-band bed (matched filter at its noise floor = bots buried by design). Sports: 0-11 heard per ~25 s (bots rarely low). Unheard by a human (owner checklist) (a0834b8). DONE: WK-204 super-aim markers merge per target (one '!' + aimer pips, cream rim, 0.8 scale, hazard/safe-line aware); art-director re-grade Ship 7124d24 (39194f5). DONE: WK-219 victory card no longer shows the STAGE N chip / arena name behind WINNER!: _enter_match_end calls new StageIntroCard.hide_now() (card only survives to MATCH_END when the match ends during STAGE_INTRO, i.e. the forced-end QA path). Stills WK-219_{1080,720}_{intro_card_up,victory,rematch_intro}.png; ui-ux nod pending (5e22bae). DONE: WK-216 TV safe margin 4 % (CC-8.6): shared Tuning.tv_safe_inset for cards/panels/bubbles/tags/chips; ux Fix applied (sports legend clears bumpers on 11 courts, ghost ring inside, +1 absorbs into card) e7fe1e4+c683494; director accepted ring-over-name overlap (c683494). DONE: WK-205 ruled: Dropshot is invade (no side rule); build -> WK-205b (731973b). DONE: WK-217 LAST PLAYED chip (arena/court/trials select, only after a real pick) + WK-193b seated strip on mode select (director grade of stills; end-row icons -> WK-221) (3c5f226). DONE: WK-220 name tags avoid other goats' bodies: WK-150 side cost + WK-204 body keep-out (shared LivingCues.body_keepout), hold + px hysteresis + 0.6 s return delay, snap (no slide), CC-8.6 safe line kept; tag_qa() + recorder 'tg'. Tag-over-goat frames: AimScrum seed 7 103->4 (same-seed window 31->2), natural brawl rec 30->7 (residual = top-edge forced flip, two goats overlapping), live 4-bot brawl 150/4788->0/4781; jitter 0.17-0.20 -> 0.40-0.52 side changes per tag-s (sports 0.72->0.97); stills WK-220_*.png; no ui-ux/art nod yet (75f0fbc). DONE: WK-198c net hem (14 wpx bar + round weights, no dark strip) + Dropshot cords L 234-237 + CURTAIN_* -> Tuning.net_curtain_*; goal nets pixel-identical (director grade of hem before/after; remedies were the art-director's exact spec) (0492146). DONE: WK-221 end-row icons (rematch arrow, map pin, sliders, door) on both end cards; layout + safe area unchanged; director grade (nit: CHANGE ARENA focused label ~8 px from border) (2e31d2d). DONE: WK-224 (CD8-03) Trials crests: FLIGHT SCHOOL = Ziggy, ORBIT = Billy (horned jetpack goats); Kirby-like blob removed; blind read names no franchise character (38ea607). DONE: Soak after 2026-11-20 items PASS (94 min, 0 crashes/leaks/errors; F1 -> WK-229) (1986bb7). DONE: WK-225 seated couch backs out: hold B on a PICKING seat (ring 1.0 s) -> mode select with seats kept; READY B only un-readies (WK-82 guard); 19/19 checks; director grade (spec author ui-ux) (b2811a8). DONE: WK-222 (CD8-01) no GO lid trap: THE ASCENT seats off the deck (under it; lid kept at -700), hold-A-from-GO 0.59 s -> 4P alive at 4 s / 1P-2P >= 2.27 s only after a CPU shove; sweep raised the incidental top bound on singularity, twin_moons, moon_pit, black_hole_brawl (+side seats), gravity_gauntlet: 0.83-2.11 s -> 2.21-3.29 s; WK-93 rec WK-222_ascent_bots; lid itself still not drawn (follow-up) (b3d397f). DONE: WK-223 (CD8-02) RULED SHIP (DECISIONS 2026-11-21: bars 3-4 conflicted with WK-220 cover; CD9 watches tags, "jumpy" -> WK-223b) tag side dwell 0.3 s + hit-stop timer cap + 1.05 s return with look-ahead: 1-frame flips -> 0 on all 4 fixtures, flip-backs 51/48/68/63 -> 45/34/52/21 % (scrum/brawl/rocketball/dropshot), tag-over-goat inside WK-220's 2x on its seeds; NOT met: flip-backs < 20 % and switches <= pre-WK-220 (those bars conflict with keeping tags off goats; needs a ruling or a lateral slot) (9fa301a). DONE: WK-228 (CD8-10a) [ux SHIP 6a5aade] CONTROLS copy true in every mode: FLY row 'HOLD {btn} TO FLY · BOUNCES REFUEL' (WR wall pays once; floors always pay under OFF/WR/WS, so it holds if WK-175e scopes WR into sports); tips chip adds 'SPUTTERING? NO SUPER' (WK-48 tell = WK-95 10-fuel minimum, verified in-engine: fuel 7 boost -> sputter, super held -> no aim; fuel 50 -> aims). CD's 'LOW TANK? NO SUPER' not used: contradicts Sky Ladder hint 'FLY UNTIL YOUR TANK IS LOW, THEN PRESS X / K' and the full line overflows the 648 px FLY cell (771-834 px). 1080p stills WK-228_controls_{pad,kb}_1080.png; ui-ux nod pending (7b6a25f). DONE: WK-227 (CD8-09) crusher lane: flat red rect + centre rail line -> crusher_lane.gdshader quad: idle faint piston slot + glossy riveted guide rails; windup = heat glow + shimmer, hazard chevrons marching into the crush point (anvil face for head+anvil), impact core, rails -> yellow/black tape; danger opacity on the SAME 0.10 + 0.28*tele ramp (Tuning crusher_lane_*); lane now under goats/decks (abs z -2; old band muddied a goat in the lane). 1080p stills idle+hot on the_crusher court, foundry_first_pour (vertical anvil), hazard_yard; countdown digit legible on the lane (forced camera framing); art-director grade pending (b0d836b). DONE: WK-175e WR wall gate ON in sports: CD Q4 YES (19f9cc5; 4 HumanSim5g Rocketball matches + 2 recordings: wall-hug refuels 33/111 -> 0/0, longest dry 2.54 -> 1.55 s, nobody stuck; low-fuel share 1.29x pooled, human 1.46x, CPU Long Haul ~2x in one match = CD9 watch); WK-184 closed won't-do (1917d1e). DONE: WK-213 ScoreScreen rows + kill chips pooled: SCOREBOARD entry frame 34-44 -> 13-16 ms, 0 frames > 25 ms in the 180 s stage cycle (ba14df4). DONE: WK-210 Trials goat-first camera (floor 0.45, FS start goat 21-43 -> 48 px on 8/9, 0 off-screen starts; vertical courses keep the floor so the goal is unframed until ~2,400 px away -> WK-210b) + Trials co-op goats pass through (SKY LADDER 3 bonks -> 0). WK-93 tools/out/rec/WK-210_*; owner eyes pending (7c5d5a1). DONE: WK-229 Trials CIRCUIT CLEAR warmed during the circuit: clear frame 243/116 -> 29/18 ms, 0 > 33 ms on 2 clears (ee512d3). DONE: WK-210b goal edge markers (SS/SL/TC + N&K Wall Climb start with the marker above the ring; gone as the ring scrolls in; panel docks around it) + lean window (deck off the controls bar); WK-210c respawn glide (ring-out off-screen frames 5 -> 0, step max 117 -> 42 px/frame). WK-93 tools/out/rec/WK-210bc_after_skyladder vs WK-210c_before_skyladder; owner eyes pending (067cf41). DONE: WK-226 (CD8-07) golden tank placement gap-first ON: pre-registered A/B on fresh seeds, decided drops 25.6 -> 10.1 % (p 1e-5, paired 25.4 -> 10.1 %), gap > 300 px 50.2 -> 19.7 %, all 3 arenas down, 0 errors, guardrails in; holder-wins unchanged (~92 %, as predicted); cost: near goat > 800 px 17.6 -> 28.5 %, 4 % far-spawner fallbacks; WK-93 recs looked at; CD9 judges the race (9e58de1). DONE: WK-211 B on the title = ui_deny buzz + stays (keyboard Esc, pad 0, pad 1 verified rendered); B in the quit dialog keeps ui_back (99c468c). TRIED: WK-208 per-track gameplay music trim shipped (Tuning.wk208_music_track_db g2 -1 / g3 -3 / g4 -2.5 dB, level-match to gameplay_1; music share spread across tracks 1.9 dB on Wrecking Yard; QA record_match.ps1 -Music N -NoMusicTrim). NOT met: KO rise > countdown rise fails on every track incl. untouched gameplay_1 (the 1.5 s countdown window measures the GO over the quiet between-stage bed, ~+8..+9 LU; KO ~6 LU louder in absolute terms); super >= +6 LU on g1/g2/g4, g3 2 of 3 seeds. Producer/director to rescope (options in BACKLOG WK-208). Unheard by a human (owner listen list items 4-5) (6395654). DONE: WK-186 sports tags: other goats' fuel arcs + the ball are soft obstacles ranked below tags/bodies (move only after a 0.25 s linger to a fully clear side; gate the return); tag over the ball fades to 0.6. A/B DS 5 + RB 4 seeds: over-ball 959->642 / 652->572 (full alpha 957->169 / 627->158), tag-over-goat 70->71 / 214->199, 1-frame flips 0->0, switches flat; flip-backs 30->33 % / 43->46 % (within same-seed noise, NOT shown no-worse); arc overlaps unchanged (1-3 frame passes) (fe39b9c). DONE: WK-231 Rocketball OPEN! call above the crossbar (34 wpx), fades to 0.45 while a goat body overlaps, TV-safe clamp; crowded-mouth before/after f165 + live 1080p; residual: a mouth-top goat's tag sits right under the word; ux nod pending (3bef8d9). DONE: WK-232a + WK-234 FLIGHT SCHOOL hints: SKY LADDER 'FLY HIGH, THEN PRESS X / K JUST BEFORE YOU SPUTTER' (X at fuel 40-10.5 HOME, >=45 short, <10 refused; literal pilot fuel 15 HOME on pad + kb); FS5-9 one hint each, PENDULUM PASS 'WAIT FOR THE BALL TO SWING AWAY - THEN CHASE IT ACROSS' (pilot: go behind an away swing clears, go after a toward swing hit 5/6); 1080p stills 1P-4P pad/kb/mixed tools/out/wk/WK-232a_*; ux nod pending; 232b stays open (7cae6fc). DONE: WK-217b (CD9-07) LAST PLAYED focus + chip on every arena-select entry: root cause = MatchConfig's arena fields are shared by all modes, so a Rocketball/Dropshot/Trials pick overwrote the Brawl circuit; now GameConfig.arena_memory per mode (ArenaSelect.activate + Trials NEXT). 1080p: Brawl via lobby after Rocketball (pad) / Dropshot (kb) lands on SCRAPWORKS + LAST PLAYED; cold launch = MEADOW MILE no chip; Rocketball re-entry THE BOX + chip; CHANGE ARENA unchanged (tools/out/wk/WK-217b_*); ux self-check only, no ui-ux nod (ce6b171). DONE: WK-164b wk108b_guard_turn_mult 3.0 -> 2.0: confirmatory OFF vs G on fresh seeds 121-128 (prereg 11c21be, temp-index build c7afee3, 100/100 runs, 0 errors) passed every frozen bar - couch CPU own goals 18/594, Wilson upper 4.74 % <= pooled OFF 2.86 % + 3 = 5.86 %; sharp guard turns 24.1 -> 2.9 per CPU-min (-88 %); bot own, rally, goals/min, stuck, underside, ladder in bar; Dropshot counter fixed (reads goal_zone directly), enemy-half frames 0.82 -> 1.05 % (crossings 27 -> 39), points/min +10.6 %; WK-93 rec WK-164b_bowl_g looked at (motion comparable to WK-164_bowl_off); settled value for WK-205b (c9a84fa). DONE: WK-234b panel dock avoids platforms + climb lanes (FS9 2P bottom-left, 4P SKY LADDER bottom-centre, 1P FS1-9 unchanged, 0 in-play moves; N&K 1P docks moved off walls) (720cb83). DONE: WK-236 stuck metric audited: batch counter already excludes kickoff freeze (0 locked eps on WK-164b OFF, table unchanged, BOX 16.03); MatchRecorder frozen edges now stuck_locked; WK-218b I2 OFF = 16.03 not ~12.2 (notes in 218b/205b/201c specs) (2bb5ff1). DONE: 13 ramps fixed in 3 batches (6e31acf tok puff+sputter, 00e036d fire/cyan/WK-48 puff, eea780c streak/flare/super/KO/ring/black hole/telegraphs); 6 correct ramps untouched; before/after strips tools/out/wk/WK-235_*; AD re-grade per batch pending (eea780c). DONE: WK-239 DONE 1ec5346: thrust fire / cyan / super cone / paid flare = MIX tail + additive hot core (0.1 s; super 0.2 s); day trail blob cores hue 60 sat 0.02 -> 38.4 / 0.74 (83 % in band); dusk + night keep the nozzle glow (super cone glow shorter: cream-white to ~100 ms, was ~200; flare flick orange not gold). Switch Tuning.wk239_on. Strips tools/out/wk/WK-239_*.png. Needs AD grade. (1ec5346). DONE: WK-240 DONE 4e7533a: WK-48 cough puff two-tone (half wk48_puff_soot, half new wk48_puff_soot_pale 0.76/0.72/0.68/0.75), pale drawn UNDER the soot (on top it washed the day soot out); dusk olive smear -> clear grey haze, day soot column kept, night ~unchanged. Switch Tuning.wk240_on. Strips tools/out/wk/WK-240_dry_*.png. Needs AD grade. (4e7533a). DONE: AUD-6 ux Fix applied: opaque toy_plate (WK-242), MUSIC SET / SFX SET, row order volumes then A/B pair, SFX SET flip auditions one bounce 0.10 s later; 1080p stills tools/out/wk/AUD-6_*.png (title kb + pad, pause > Options on Islands Void, goats behind plate, nothing shows through) (e9f95a7). DONE: AUD-4 Rocketball NEW bounce clutter 29.8 -> 21.3 % (CLASSIC 22.2, bar 25.2) via sports-only Tuning.aud4_new_bounce_sports_db -6 dB (ruled -2 measured 26.4 / 26.3 %: missed; sweep -4 26.1, -8 17.1); ladder holds, ball touch rise +6.3 LU, brawl unchanged; non-KO 2-5k under mid on brawl NEW 3.8 dB (bar 8.7, CLASSIC non-KO 7.0 / 6.8) (e6e19f4). DONE: WK-243 KO credit chip vs stage-1 controls legend: a chip whose pop-in would touch a legend chip spawns above the strip (gap 14 px, inside tv_safe_inset), hold 968 -> 887 y; legend chips yield (0.05 s dim + 0.10 s path look-ahead) to chips flying/landing/falling over them (bottom-right OOPS lands beside BUTCH over PAUSE -> PAUSE faded). Real-time sweep 1080p+720p, 4 victims x 4 KO x: visible overlap (legend chip alpha >= 0.5) 0 px2 in all runs (before: OOPS on FLY/SUPER SMASH, 1800 px2 on PAUSE). Title: v0.1 + copyright one centred line under QUIT, 112 px min gap to every bobber over 6 s, clear of the painted trampolines on 4 boots (2x1080, 2x720). Stills tools/out/wk/WK-243/{before,after}_*.png; no AD/ux re-grade yet (ac14d06). TRIED: WK-230 Rocketball dead-ball fetch (code ef660fc, prereg ccbc952) A/B NOT SHIPPED: 168/168 runs, 0 errors; kickoffs > 8 s untouched OFF 8/1,030 -> ON 3/1,050 (line <= 2), stretches > 8 s 0.55x (line 0.3x); all guardrails pass (own goals 20.1 -> 18.3 %); longest wait 82.5 -> 11.1 s, slot balls 7 -> 1, floor balls only -36 %; GB_WK230 stays OFF; designer call next (spec §6.1). DONE: WK-246 priority voices never cut each other: 16 PRIORITY-only reserve voices behind the 14-voice pool; 3-KO stage-end repro prio_cut_prio CLASSIC 8-9 -> 0, NEW 5 -> 0, prio_dropped 0; brawl recordings (CLASSIC 3 stage ends, NEW 2) no silent window (5effc26). DONE: goal burst shipped: ball explodes on every goal / Dropshot point (flash, BOOM core, team ring + stars, ball-shell chunks, sparkles, shake, pop+boom); rendered RB box red/blue + hammer_yard red + DS beach blue / reef red + 30 fps rec, LOOKED at (tools/out/wk/WK-247/, tools/out/rec/WK-247_rb_box); AD grade pending (d205db5). DONE: WK-241i per-goat drawn ball size: SKIN_FRAMING ball_frac per goat (outline edge 1.08 R, PUFF 1.12), GhostGoat via framing_for(); rendered 20/20 wall + floor overhangs in +-1.5 px (+2.7..+4.5, PUFF +4.6..+6.0), charge nose PUFF 10.7 / BILLY 20.4 px; evidence tools/out/wk/WK-241i/ (b6cfa85). DONE: WK-226d DONE f9dbb9f (level-designer): last 7 swept golden/powerup spawners moved hazard-clear (pandemonium_prime (1200,990) below the swing; wrecking_towers / moving_yard / crosswind_pillars / foundry_smelter / gravity_gauntlet ~250 px above the hub; scrap_crusher_drum (300,-90) above the press); offline scan 0 swept spawners in levels/; rendered pass on all 7 (9102, new spot picked, in view, sweep false; sheets tools/out/wk/WK-226d/); spec 10.d (f9dbb9f). DONE: WK-226c: spawners moved (13 arenas, B sweep share 9.6 % vs 33.9 % old); filter re-test FAILED bar b (+9.55 pts decided) -> wk226b_on stays false (DECISIONS 2026-12-06) (807a763). DONE: WK-248 kickoff HUD SHIPPED (UX a7d554d): Call Spot low + 0.60 s call, MATCH POINT/GOLDEN GOAL wings in the top strip, legend dims ahead; 0/140 overlaps; trips 2/100 under the restated budget (3ad578f). DONE: WK-248d DONE c7ad055: guard fast exit = shrink to 0.75 + fade together over 0.06 s (rendered every-frame + 30 fps burst tools/out/wk/WK-248/d_trip); A2 readout per HUD element (atoll GO+0.5 = the call, not the legend) -> UX grade (c7ad055). DONE: LONG HAUL court camera_frame (JSON) lifts ceiling face 126->148 at 1080p (zoom 0.600 unchanged); other 10 courts byte-identical framing; 30 fps rally burst: camera static through goal/intro, no snap/pump (tools/out/wk/WK-251) (56414d6). DONE: WK-CD11 cold playthrough #11 (partial: THE BOX, Trials 1-2; Rocketball FIX, rest SHIP; triage 6278464) (2ebaac3). DONE: WK-241g ten-goat colour access audit (tritan / grey / deutan / protan + team pairings; folded into WK-244 bars b046c4d) (2192b22). DONE: WK-32b goat pick cosmetic (WK-32a): ZIGGY/PUFF blurbs rewritten, bouncer write + CharacterProfiles marked deliberate/DORMANT; A1 lobby stills PASS, A2 every seat (Brawl 4H, Brawl 1H+3CPU, Rocketball 2v2 WK-244c 2H+2CPU) six levers 1.0 + r44 PASS, A3 words PASS (flag: kept POGO blurb 41 chars > 40 cap), A4 no pips PASS (4b9b7cb). DONE: WK-226e DONE b7b4c20 (level-designer, port 9104): 6 WK-226d spawners moved into the LIVE frame; on-screen share old->new: moving_yard 0.9->100 %, foundry_smelter 0.8->100 %, crosswind 33->100 %, gravity_gauntlet 21.7->99.5 %, wrecking_towers 36.5->94 %, scrap_crusher_drum 24.5->97 % (pandemonium 100 %, unchanged); 0 swept offline + in engine. CD12's 'above the camera' was horizontal on Moving Yard / Foundry (4P spawns all left, hammer island never framed). Flag: crosswind S4 spawner (3720,480) 21-41 % on screen (authored, not 226d) -> follow-up. Spec §10.e. (b7b4c20). DONE: WK-206 batch: self-KO watch-cleared (WR / 189c not the cause; blocked wall 6.1 %); filed WK-254 (P1 GO deaths) / 255 / 256 / 257 (fbf534a). DONE: WK-183b + WK-258 (code swept into 64f1055): refuel ding top-ups gated (BOX 5.50->2.25/s, LONG HAUL 3.99->2.88/s, low refuels kept, brawl wall ding intact); SFX picker never repeats the last file (0 repeats, both sets) (64f1055). DONE: WK-252 FS8 Pendulum Pass: data-driven Trials checkpoints (TrialsMode 'checkpoint' objects) on B/C/goal pad + B/C marshmallow + pivots y270 = a 280 px contact-free wait band per pad; hint-reader pilot deaths 4.42/2.33 -> 0.75/1.00 per run, home median 32/24 s -> 8 s, 0 start-pad respawns; live 2P [12,7] (P2 never home) -> [1,0]/[0,1] both home ~21 s. FS9 last hop ruled fair, no change (132/138 hops home ~1-2 s, 1 bump) (afea0db). DONE: WK-254 no seat dies at GO: 6 Brawl arenas re-seated/re-phased (PRESS GATE / CART CHAOS / TWIN SWING / PRIME seats 2+2 on the outer decks, HAZARD YARD press OPEN at GO + seat off the crush point, TWIN SWING hammers 0.68/0.18, HAMMER AND POUR seat 3 on A); offline GO scan 94 arenas idle-dead-at-GO 3->0, idle-dead<2s 9->0, launch<0.7s 11->1 (Drop Zone 2P, kept); rendered+hum+bot 32-34 stages per arena: 0 deaths at rc<1.0 s (was 100 % of P3 on PRESS GATE / HAZARD YARD / CART CHAOS); evidence tools/out/wk/WK-254/ (af199b2+9edcfaa). DONE: WK-262 0c09c23: live bot_motion_health() counters (stuck/underside/blocked-ascent/below-floor/detours) accumulate only in COMBAT/SUDDEN_DEATH; end-screen 30 s idle now flat (before: stuck_secs 0.11->29.78), per-stage snapshots unchanged by construction; WK-248 info prints behind GB_WK248 QA arm (Tuning.wk248_qa_print), 0 log lines over 4 kickoffs (0c09c23). DONE: WK-244e kit 3 polish (gameplay-programmer, 9105 stopped, settings.cfg unchanged): podium name pills wear a 2 px chocolate keyline outside the team border (seat-token sandwich; NameL/Keyline + theme VictoryPillKeyline, behind wk244c_on; OFF = hidden); Brawl / Trials keyboard footer GOAT / FLAIR shows the four-arrow cap. Stills tools/out/wk/WK-244e/ (set Z RED + BLUE wins, OFF card, Brawl kb footer) (45f0e81). DONE: WK-260 mines off the first exchange: PRESS AND MINES / BUMPER MINES / EVERYTHING YARD / FIRST SPARKS flank mines to the island's outer end (FIRST SPARKS x280/x2600, inside the max-zoom view) and the straddling seats moved inward; PANDEMONIUM PRIME + MINEFIELD unchanged (no first-exchange pair straddles a mine); offline scan 2-4P mine-between-pair 14->2 (3P lone seat crossing the mined centre, by design), exchange mine kills <=2 s 12->0; rendered 4 CPU mine deaths <2 s of GO 25/40 stages -> 0/43, mines still kill at 3.5-11.6 s; 3P PANDEMONIUM lone seat dies to the blade at 1.7-1.9 s (5/19, -> WK-261); evidence tools/out/wk/WK-260/ (b9c0ed4). DONE: WK-255/261 opening top ring-outs + opening knocks: a held-A climb (rendered: ~2,925 px, not ~2,430-2,680) no longer exits the top from any seat on 10 arenas (lids +320..+620 px, 106 px margin; ~14 of 604 credited KOs); kill-engine lids ruled fine (Spark Yard, Pendulum Heights, Catwalk, Daisy Ring, Press and Crack, Droplets); super exits off the top ruled the game (all 76 WK-206 exits had the goat's own super; 36 are paired HumanSim chase-ladders); Pendulum Heights / Wrecking Towers / Twin Swing seats out of the ball/blade reach (idle knocks 7 -> 0, Twin Swing deaths < 3 s 18 -> 7), SD revive points out of the debris/blade (Cart Chaos, Pandemonium Prime 8/9 -> 1/9, Hammer Arena) (5724d2f). DONE: WK-253 hammer-island sides back in frame: MOVING YARD hub 5350->5700 + seats A/B-refuge/centre pair (far yard 0.8/0.0/0.0 % -> 25.8/36.1/8-13 % 2P/3P/4P; old (4980) refuge seat + SD point were swept: idle death 1.1-1.5 s, SD 60 %), FOUNDRY SMELTER hub 3610->3950 phase 0.85 + seats A/C-refuge/A/A (island C 3.3/0.0/1.6 -> 39.2/6.4/10.4 %; SD 59.6 % -> 0 % offline, forced-SD 1/7 = a bot boosting into the blade after the freeze), CROSSWIND S4 seated (S1/S4/S3/S3; S4 0.9/5.0/37.5 -> 76.8/79.1/54-76 %, less-seen outer spire 4P mean 26 -> 35 %, lid -2090 -> -2480 per WK-255), GRAVITY GAUNTLET ruled fine (hammer island 32-44 % on screen) + design_intent no longer says it holds the power-up; WK-254 [A]/[B] 0, sky255/sdphase/226d clean, idle refuge seats alive 35 s in-engine; 3P/4P far-island share stays modest (lone seat leaves home; no prize there by CD12) - evidence tools/out/wk/WK-253/ (f22621f). DONE: mine warning beeps 7-11 per warning (was 74-86; MINEFIELD 8.8/blast vs 82.3, peak 35/s vs 332) (e7850f7). DONE: pause card + disconnect card wear the team pack; tag-covered hint chips fade to 0; sports human tags cream with chocolate P# (alpha floor 0.85, contrast 5.6-6.5:1) (ad733b8). DONE: HAMMER YARD + MINEFIELD unlock from 3 sports matches (or the brawl circuit); COURT UNLOCKED banner (f0373a0). DONE: own 90 ms mine_beep key (CLASSIC + NEW), self-overlap 816/960 -> 0, capped beeps 603 -> 11, beeps' share of sfx playing time 24.8 % -> 8.8 % (0a1a623). DONE: confirming device recorded on press (9/9 -> 0/9 steals; 12/12 + 6/6 normal pass) (ca2b67a). DONE: unseated keyboard pause shows the neutral PAUSED header (3/3); seated + keyboard-solo unchanged (ca2b67a). DONE: hammer kickoff pose mirrored on alternate kickoffs; hazard KOs 52/48 % RED/BLUE, early-KO bias 15/15 BLUE -> 0 (9c6aedd). DONE: BHB core = trampoline-rim black hole (965a809 + 5383822); AD SHIP; strip blind read 3/3 bounce (5383822). DONE: mines arm/beep/blast only in COMBAT/SUDDEN_DEATH; outside play 0 beeps/0 blasts on brawl scoreboard, MINEFIELD end screen, Trials clear; in-play + SD unchanged (e8df2f9). NEXT: WK-95 flight ruling (building, baseline first), WK-15/88/92 + WK-36 verifying, then WK-98 sports deep-dive + WK-27 team lobby per BACKLOG Next 10.

**OWNER BATCH 2026-07-19 (4 asks, all shipped + rendered-verified):**
1. **Title layout** — Backdrop bobbers rearranged per owner ("big, at the sides, facing each other"):
   3 BIG goats per side (240/290/340px, sizes step down the column), left column native-right-facing,
   right column `flip_h` to face inward. Rendered-verified (tools/out/owner19_title.png) — reads like a
   real party-game title now.
2. **THE DOME net MOVES** — the dropshot_dome net bumper is now a `moving_platform` (vertical,
   amplitude 110, period 7s, dwell 0.1): top gap breathes 540..760px around beach's 650 average; at
   max-rise a 110px slot opens under the net (players fit, the 168px ball does not). Zero new code —
   reused the v6 MovingPlatform with tier:"bumper". Burst-verified in a live bot match
   (tools/out/owner19_dome/). Note: net now renders as the steel moving-platform column, not themed
   bumper art — art-director pass optional follow-up.
3. **Knockback +25%/damage level** — `dmg_launch_mult` [1.25, 1.66, 2.08] (owner ruling; DECISIONS
   2026-07-19). WATCH: pacing QA pass recommended — if brawl rounds one-shot, this array is the knob.
4. **TRIALS camera frames the goal** — new `GameMode.camera_focus_points()` seam (see DECISIONS
   2026-07-19): trials cluster framing now also contains goal gates / goal zones + ball / un-landed
   pads. Rendered-verified on s3_top_corner (owner's exact complaint shot): goal grid + player + ball
   all in frame (tools/out/owner19_trials_cam.png). Other modes byte-for-byte (default []).

**BRAWL ARENA EXPANSION — all 5 circuits to ~20 (2026-07-19, db26383 Meadow + d30ac75 the rest — owner:
"each circuit needs ~20 dedicated arenas"):** DESIGN docs/briefs/brawl_arena_expansion_2026-07-19.md
(71 new arenas, 69 JSON-only, 0 new code). BUILT + WIRED via 5 level-designer agents: MEADOW 4->20 (pilot,
rendered-verified — floating grass islands over meadow_day), SCRAPWORKS 4->20 (ordered; hazards one family at
a time), HIGH WIRE 3->18 (ordered; ridges/spires/radial/vertical, hazard-light), FOUNDRY 4->16 (draw pool,
draw_count 12; presses/crushers/debris/collapse), MAYHEM 8->20 (draw pool, draw_count 14; dropped 4 borrowed
arenas, added mines/gravity-wells/carts/multi-hazard). circuits.json wired; all 94 slots resolve. QA RENDER PASS
DONE (93b5357): 52/55 SHIP, 3 fixed + verified — black_hole_brawl lethal core WAS a suicide blender (0
credited kills) -> bounce core (lethal_core_r 0, body_r 120), now 3 alive; pandemonium_prime + foundry_collapse_ring
(all-destructible -> empty play_rect -> camera max-zoom-pinned) -> PartyMatch falls back to bounds. Every arena
loads, floats, spawns fair, hazards dodgeable. The BRAWL ARENA EXPANSION IS COMPLETE (94 arenas, 5 circuits).
OWNER NOTE: ~55 fresh arenas want a human fun/playtest pass;
auto-QA only confirms they load/frame/aren't-broken. Props on windmill/carousel/hay use the chrome skin (optional
meadow_bloom art). NEXT ART: super-aim pose x6 (goat-gated).

**FLOATING ISLANDS — void gradient KILLED (2026-07-19, fc9d9da — owner flagged the ugly dark-green void
~5x):** paint_void's abyss (sage-green->black fill + fake dirt-cliffs + AO + motes + on-rim kill-line) now
draws NOTHING. Platforms FLOAT over the painted sky; a fall is a ring-out at bounds.bottom (physics
unchanged — just no drawn pit). Grass platform BODIES fill their FULL collider height with a SEAMLESS TILED
EARTH island (new assets/world/earth_tile.png, generated NO-style-ref so no seam; UV-tiled via Polygon2D so
rock scale is resolution-independent) + chocolate outline + rounded bottom; grass fringe strip still caps the
top. Rendered-verified: n2_pinhole (the flagged shot — now floating grass-earth islands over blue sky+hills),
n2_wall_climb (tall), spires (space theme floats over the nebula painting; themed bodies unchanged for now —
a TALL themed platform would still gap, follow-up). DROPSHOT mode-card art shipped (mode_dropshot.png, teal
Bouncer spiking a beach ball; ModeSelect shows it, not the "D" glyph — all 4 mode cards now have dioramas).
TRIALS: all 16 new courses now SHIP — the 3 QA-failed ones fixed + driven-verified (pad-in-climb/goal bugs +
the ~29deg floor-ball launch limit; commit aa4ae8e+course fixes). UI end-screen BUTTONS rendered-validated
(Sports "RED WINS!" shows real REMATCH/CHANGE SETUP/QUIT, focus-navigable). TRIALS per-player fuel HUD SHIPPED (4039a70): co-op trials
now shows one corner PlayerCard per player (fuel gauge), not a single shared centre bar — rendered-verified 2P.
Thumbnails ALL re-baked via ThumbBaker (56262e6): every arena/court thumb now shows the floating-islands look,
and the 3 DROPSHOT courts got real thumbnails (were fallback plates). STILL OPEN: brawl arena content (~20
dedicated/circuit — DESIGN agent running now, docs/briefs/brawl_arena_expansion_2026-07-19.md); tall THEMED
platforms could still gap (grass-only earth body today; rare — no current themed level has tall platforms);
brawl grass arenas without a backdrop_painting show a plain sky (not the meadow painting) — a consistency
follow-up; super-aim pose x6 (art, goat-gated).

**UI CONTROLLER-ONLY CLEANUP (2026-07-19, e32eb94 — owner: "real games give a rematch BUTTON, not text"):**
audit at docs/briefs/ui_professionalism_audit_2026-07-19.md. SPORTS+TRIALS match-end now use REAL focusable
button rows (REMATCH/PLAY AGAIN · CHANGE SETUP · QUIT TO MENU) mirroring VictoryScreen — replaced the
"A/ENTER — REMATCH  B/ESC — QUIT" caption + raw input polling (new HUD show_match_buttons/match_button_pressed
API; dead MatchPrompt removed from all 3 HUDs). ALL keyboard refs stripped (ScoreScreen->"A|CONTINUE" glyph,
ControlsLegend/PadGlyph kb-chip paths deleted). Random keyboard-R-only -> new menu_random on the Y button.
Parse-clean; RENDERED VALIDATION PENDING (game held by trials QA). WORLD-ART REWORK CONFIRMED + PENDING (owner:
kill the ugly void gradient — floating islands + a seamless tiled-earth body for tall platforms; paint_void
abyss ripped out; needs an earth-tile art gen (ChatGPT) + game to build/validate). Trials per-player fuel HUD
(replace the one shared bar) folds into that pass. Chrome currently FROZEN (blocks earth tile + dropshot card).

**SPORTS SPLIT -> ROCKETBALL + DROPSHOT (2026-07-19, a061502 + 89ee253 — owner menu rework):** CHOOSE
YOUR GAME reordered to TRIALS, BRAWL, ROCKETBALL, DROPSHOT (the old single SPORTS card split by sport).
Both sports cards run SportsMode (PartyMatch registry maps rocketball+dropshot->SportsMode); the mode id
locks the sport + filters the court select — ROCKETBALL = 8 soccer courts, DROPSHOT = 3 dropshot courts.
Courts carry a "sport" field; SportsMode.is_sports_mode()/sport_for_mode() replace the scattered
mode_id==&"sports" checks. +2 dropshot courts (CORAL COVE wide, THE DOME tight; rendered-validated),
dropshot_beach renamed SUNSET BEACH. DROPSHOT SERVE reworked (owner): after each point the ball waits
FROZEN dead-centre above the net through the countdown, then on GO (new GameMode.on_combat_start hook from
_bounce_go) launches toward the team that scored LAST (scorers make the first touch) — rendered-verified.
FIRST BLOOD banner suppressed in sports (owner: killing isn't the point). MenuCard titles auto-shrink
(ROCKETBALL fit). All rendered-verified (mode-select 4 cards, both court filters, dropshot serve). PENDING:
DROPSHOT mode-card art (mode_dropshot.png — card shows "D" glyph until then; ChatGPT was rate-limiting);
dropshot court-select cards use fallback gradient plates (need ThumbBaker bakes). TRIALS EXPANSION (owner greenlit "build all 16 + QA"): design at docs/briefs/trials_expansion_2026-07-19.md
(circuits 2-5 -> 8 courses each, +16, ALL JSON-only, 0 art, 0 mechanics); all 16 AUTHORED +
wired into course_sets.json + committed (aa4ae8e, all parse+schema-clean; circuits 2-5 now 8 courses each with
the teach-then-build order). RENDERED QA pass IN PROGRESS (completability + difficulty + author-flagged risks:
n2_shifting_needle vertical-plug gate, s3_trapdoor drop-tile-in-trials, s3_pinball_alley/keyhole tight shots,
p4_breach/demolition_drop two-stroke break, p4_double_barrel steep window, g6_orbit_ring pickup+gravity,
g6_dead_star/solar_tour lethal-core telegraphy) — each course has a documented JSON-only fallback if QA fails it.
BRAWL circuit-select UX SHIPPED (89ea1a7): title -> CHOOSE BATTLEGROUND, arena-pool shelf removed (pick a
CIRCUIT only), RANDOM ROTATION moved last. BRAWL ARENA CONTENT next (owner: DEDICATED ~20 arenas per circuit,
5 circuits -> ~100 total; big push, not started).

**BOT TEAM-PLAY + ART BACKLOG (2026-07-19, 6df3aa3 + 6c231f2 — "continue bot brains + art backlog"):**
(1) DROPSHOT bots no longer crowd the ball — SportsMode.bot_objective now designates the teammate
NEAREST the ball as the chaser; the rest hold a goal-side cover point on their own half
(_ball_chase_rank / _support_point / _own_goal_center; rank counts human teammates so a bot yields).
QA (2v2 L3 all-bot, rendered): teammate separation ~600px on a 1110px half-court, both-on-ball
crowding ~1.2%, scoring preserved (6-goal cap), motion-health clean (0 head-bangs). (2) ART: the last
two trials crests — crest_trials_orbit (ringed periwinkle planet + orbiting moon + jetpack blob) &
crest_trials_varied ("whole toolbox" burst) — complete the PICK YOUR CIRCUIT shelf (QA-verified on the
shelf). (3) ART: skull.png replaces the 4 code-drawn grey Panels on the dead-player HUD card (Skull node
-> TextureRect; QA-verified crisp on dimmed dead cards). (4) ART: ball_beach.png — bespoke red/white/
blue/yellow beach ball for DROPSHOT, replacing the warm-tinted soccer ball (Ball.gd BEACH_TEX +
use_beach_tex, tint dropped); rendered-verified on Dropshot Beach. STILL OPEN (art): super-aim pose x6
(aim reuses idle; large character-consistency batch, partly goat-gated); dropshot court-select CARD
(needs an offline ThumbBaker bake of the court, not a ChatGPT gen); real FONT (owner font pick + download
approval). STILL OPEN (bots): head-bang undersides in ORBITAL arenas (radial frame skips the ascent-
detour; ~10/match residual, not a slice-2 blocker); bots don't use cannons/keys in trials.

**MATCH CEREMONY SHIPPED (2026-07-18, b4e76dd — owner picked "ceremony & charm" as next):** per
`docs/briefs/match_ceremony_2026-07-18.md`: (1) STAGE INTRO CARD ("STAGE N" ribbon + arena name +
gold underline) rides the existing intro/countdown window — 0.0s added, exits on the "3" beat,
DANGER ribbon on match point, suppressed on tiebreaker; (2) FIRST-STAGE CONTROLS LEGEND — drawn
PadGlyph chips MOVE/FLY/SUPER SMASH/POWERUP (pad A/X/B or WASD/SPACE/K/L auto-variant), fades 4s
into combat, chips press-bounce when you use them (fixes "owner didn't know powerup = B");
(3) VICTORY SCREEN (Brawl-only) — winner bust mugging over gold glow + confetti + FINAL SCORE race
bars (winner gold-rimmed, bots "NAME — CPU") + REMATCH / CHANGE SETUP / MENU focus row; accept
FAST-FORWARDS the choreography (never skips); CHANGE SETUP deep-links to CharacterSelect with
config intact (GameConfig.resume_setup). Field freezes at match end. All rendered-validated incl.
rematch loop + deep-link (tools/out/cer_*.png). ART ORDERS queued: victory_rays.png + optional
crown.png (drawn-glow/no-crown degrades shipped). Bot-brains-v2 (gravity-aware recovery) in
flight in a parallel session at time of writing. OWNER ART FEEDBACK (2026-07-18, new): backdrop
gradient hard-cutoff + code-drawn moons/planets read cheap — painted-backdrop pass + moon/
black-hole sprite generation is the next art priority.

**SPORTS SLICE SHIPPED (2026-07-18, 416998e — owner list, agent-built + rendered-validated):**
compact top-center score chip; crushers kill ONLY on a true squeeze (crusher_crush_gap=100, side
contact harmless); 2v2 up to 4 players (HUMANS+TEAMS steppers, team-side respawn seam); goals
require ball-CENTER inside the net + team-colored net burst; NEW SPORT **DROPSHOT** (floaty beach
ball, 65% center net, ball-only 2-hit crack→break tiles, every contact bounces — point = ball
falls into an ALREADY-open hole; bots finished a full match to 6 unassisted). Follow-ups logged
by the builder: beach-ball bespoke sprite + dropshot court card art; dropshot bot role-separation;
goal burst vs full-screen flash layering; 3-human UI-flow run; crusher design_intent prose stale
in 3 foundry JSONs. Painted-backdrops brief also landed (docs/briefs/painted_backdrops_2026-07-18.md
— 4 paintings cover all open-sky themes; kill-line restyle spec; "backdrop_painting" JSON knob) —
NEXT session executes it. STILL UNCOMMITTED: src/core/InputBot.gd (bot-brains v2 WIP, unvalidated).
PAUSED here for a model switch — victory_rays generated in ChatGPT but not yet downloaded.

**THEMED PLATFORMS + COURT INTERIORS + KILL-LINE OFF-SCREEN (2026-07-18, cb38c9f — owner "do both"
+ "death line off-screen like Smash"):** (1) THEMED BODIES — grass ledges no longer float in
space/foundry/quarry; BODIES manifest + platform_body knob auto-derived from backdrop_painting
(space_rock/foundry_steel/quarry_stone, dusk=quarry warm-tinted); 3 new 3-slice body strips; tier
MATS untouched; grass decals suppressed on themed bodies. (2) ENCLOSED INTERIORS — sealed courts now
sit in a painted interior (INTERIORS manifest + interior_painting knob behind the shell, code
sheen+vignette kept): interior_arena_stadium (team-neutral) on all 9 sports courts, interior_silo_cavern
on drop_chamber. (3) KILL-LINE moved from the void rim to bottom_y (bounds.bottom, ~840px below
platforms, OFF the camera) — no red line in the playfield now; abyss visuals stay at the rim. All
rendered-verified. FOLLOW-UPS: twin_moons uses h=40 mat-only slabs so it shows no themed body (flag if
its space-rock example matters); the flat blue Zone-A surround AROUND sealed courts is unchanged (only
the interior is painted); a future level with a shallow void h could pull the kill-line into view (none
today). docs/briefs/themed_platforms_and_interiors_2026-07-18.md is the brief.

**PAINTED BACKDROPS SHIPPED (2026-07-18, 908cd2d — owner: "every level should have a nice bg image",
"no svg 100% ai gen"):** the code sky-gradient + hardcoded sage-green void (the purple->green hard
cutoff the owner flagged) are REPLACED by full-bleed AI-painted sky+abyss compositions — one painting,
no seam possible. 4 paintings (space_nebula/ember_foundry/dusk_gold/overcast_quarry, 1536x1024 opaque)
via a "backdrop_painting" JSON knob + ArenaRenderer PAINTINGS manifest (path/horizon_frac/void fill
ramp/wall triple, all in the theme hue). 28 level JSONs wired + sky hexes retuned. KILL-LINE restyled
(function kept): 3px rim + pulsing additive red glow band (#E6402C 0.25<->0.55 @1.6s) + bigger/fewer
chevrons. Meadow keeps its grass sky (owner likes it), only void+line change. Rendered-verified all 5
themes. FOLLOW-UPS: (1) themed PLATFORM art — grass mats/dirt still used on space/foundry/quarry levels,
look slightly off floating in space (next art pass; platforms are arena_rendering's domain, out of this
scope); (2) p4_swing_shot/p4_chain_reaction switched meadow->open_sky (lost meadow parallax, carry
themed sky colors); (3) enclosed courts/sports NOT painted this pass (no sky/void — sealed interiors;
owner may want painted interiors later); (4) VictoryScreen victory_rays.png shipped (cba66d8).
Ceremony sunburst + bot gravity-recovery (341ae3d, +23pts credited on Singularity) also committed.

**OPUS SESSION CONTINUATION (2026-07-18, after Fable's pause):**
- Owner net feedback: DROPSHOT net lowered 740→490px (534d476) — the ball lofts over readily now.
- Owner bug: bouncers spawned squished — Player.respawn now resets _squash_timer/_charge_flight_t/
  _anim_t/_spin_vel + body scale/rotation + forces idle sprite (12529be, verified forced-squash→respawn).
- STAGED ON DISK, NOT yet committed/validated (both need the rendered game, currently owned by a QA
  agent measuring bot-brains): assets/ui/victory_rays.png (the ceremony gold sunburst — VictoryScreen
  RAYS_PATH; needs --editor --quit import pass + in-game check behind the bust) and
  assets/bg/painting_space_nebula.png (1536x1024 opaque full-bleed, first of the 4 painted backdrops;
  needs the ArenaRenderer wiring per docs/briefs/painted_backdrops_2026-07-18.md §4 + kill-line restyle).
  PLAN: wire nebula on the space levels as a PROOF-OF-CONCEPT, owner eyes, THEN batch ember/dusk/quarry.
- QA AGENT RUNNING: A/B validation of the uncommitted src/core/InputBot.gd gravity-recovery (credited-
  kill % on Singularity/Twin Moons fix ON vs OFF + flat-arena regression). Commit InputBot.gd only if it
  reports improvement + no flat regression.

**ART PASS 3 (2026-07-18, 8988a82):** bespoke moon.png + black_hole.png shipped and rendered-
verified (Twin Moons / Singularity) — no more code-drawn planets. OWNER ART DIRECTION (verbatim
intent): "no svg, 100% ai generated graphics"; big painted zoomed-out backgrounds wanted instead
of the gradient sky + hard void cutoff; the red dotted kill-line telegraph read as "weird" —
NEXT ART SLICE: art-director brief for painted per-theme backdrops (sky + below-horizon void
treatment as ONE painting; kill-line telegraph restyled to look intentional, function kept),
then generation batch (+ still pending: victory_rays, crest_trials_orbit, crest_trials_varied,
skull icon). OWNER SPORTS LIST (2026-07-18, in flight via agent): compact top-center score chip,
crush-only crusher kills, 4P/2-team support, ball-fully-in-net goal + net explosion, NEW SPORT
"DROPSHOT" (floaty ball volleyball, center net, ball-only destructible floor, 2-hit breakthrough
scoring). Bot-brains-v2 (gravity-aware recovery) agent resumed after a session-limit death —
InputBot.gd/Tuning.gd carry ITS uncommitted work-in-progress edits; do not commit those blind.

**SFX OWNER PICKS (2026-07-18, 920a8df):** jetpack thrust loop = coke_blast.mp3, super boost =
explosion_boss.mp3 (both from the owner's SamuraiRobot2.0 library, copied into assets/sfx/;
thrust verified looping live). Owner audio-mix listen still the acceptance gate.

**Last updated:** 2026-07-17 (owner-direction night, ALL 11 ITEMS SHIPPED — see
`docs/feedback/owner_2026-07-16_night_list.md` for the verbatim list):
1. **GAUNTLET MODE REMOVED** (e12f6c6, DECISIONS 2026-07-16; ModeSelect = 3 live cards; gauntlet ARENAS
   kept — they're Brawl arenas in the Mayhem Mile pool).
2. **FIRST 3 CIRCUITS LAUNCH-UNLOCKED** (6717bed, Settings.FREE_CIRCUITS=3; validated [T,T,T,F,F] live).
3. **PLAYER HEAD-BOUNCE** (28959c8, Mario-coop stomp): fall onto a player -> relaunch up 1150; NO fuel
   refund, denied during hitstun (dry-reflect doctrine), shove credit reused; lateral contact stays SHOVE.
   Measured live (+700 -> -1150 exact, fuel flat, 10-stage bot match healthy).
4. **FLIGHT ~20% LIGHTER WHILE THRUSTING** (28959c8, Tuning.boost_gravity_scale=0.8, owner ask verbatim):
   climb ramp measured -506@150ms (pred -498). CAVEAT for owner: sustained climb SPEED stays pinned at
   the 760 cap (INV-1); if climbing still feels slow the next lever is the vertical thrust cap = designer
   pass against INV-1 margin.
5. **BETWEEN-STAGE SCORE SCREEN** (ba2b7de, DECISIONS 2026-07-16): Duck-Game-style tally between Brawl
   stages (race bars to the kill target + delta chips + match-point staging; auto 3.4s, skippable);
   corner-card PIPS REMOVED (combat has no persistent score readout). Supersedes the <=4.5s turnaround.
6-9. **TRIALS = 5 CIRCUITS** (09b6a24 + 3 course commits): FLIGHT SCHOOL (4 NEW TUTORIALS w/ on-HUD hint
   lines — fly/super/combo/refuel — each completed by real injected-input flight) + NEEDLE & KEY (5
   navigation courses; NEW KeyToken/KeyDoor entities) + GOAL RUSH (4 player-driven soccer courses; Tap-In
   scored by a real boost-drive) + THE PHYSICS LAB (4 courses; NEW rideable Cannon entity — capture/
   auto-fire/sweep validated, boost-assisted carries MEASURED) + MIXED CHALLENGES (v7 battery).
   ArenaSelect gained a trials "PICK YOUR CIRCUIT" shelf (course_sets.json data-driven).
   REAL BUG FOUND+FIXED during QA: Pickup/KeyToken/LandTarget latched via body_entered -> the GoalGate
   stale-position bug falsely collected tokens during stage-load; all three now COMBAT-gated polls.
10. **SETTINGS TRAY FIXED** (cd7daff, owner: "terrible looking… how would a controller use it?"):
   steppers now have a visible focus plate (gold ring) and A on a stepper launches (locked) or hops to
   the hero grid — never dies. Full gorgeous-pass = ui-ux follow-up below.
11. **BOTS NEVER WEAR A HUMAN'S COLOR** (0b3b7c7): spawn plan excludes human picks; 5+ bots reuse BOT
   colors only. Validated live.
**OWNER ROUND 2 (2026-07-17 morning, live playtest feedback — all shipped):** (a) settings tray is now a
VERTICAL list of plated stepper rows (2e8ce4a — up/down walks settings, left/right changes value; the old
horizontal strip made BOTS/BOT SKILL unreachable-by-instinct); FLAIR strip inherits the row layout (330px
value pad had shoved its chevrons to the edges). (b) Trials home/hint panel compacted (347b8b1 — GO 42px,
hint 20px/560px autowrap; wordy n2_/p4_ hints trimmed). (c) Menu music now takes over on EVERY shell
landing (acc86a8 — nothing had ever played title.wav; ALSO fixed: imported WAVs ship loop_end=0 so
LOOP_FORWARD killed playback instantly — play_music sets whole-sample loop points). Music round-trip
verified live. Powerup button for reference: pad B / keyboard L (owner asked — consider an in-game legend).
**OWNER ROUND 3 (2026-07-17 evening, live playtest feedback — all shipped):** (a) Stepper = browse/edit
chips (5cfc74e): LEFT/RIGHT browses the horizontal strip, A opens the value (chevrons appear, LEFT/RIGHT
steps, A/B confirms — B consumed mid-edit), value sits in an inset dark WELL with gold rim while editing
(no ASCII brackets); ALL-READY A still launches via accept_override. (b) BESPOKE ART via the
Chrome+ChatGPT pipeline (14dd78a): objects/cannon.png (whole-toy rocking aim in Cannon.gd), objects/
key.png, objects/door_tile.png (KeyDoor vault tiling) — all keyout/check clean, CATALOG rows + prompts
recorded, graded from in-game screenshots; fallback drawing paths kept. (c) Solo trials drops the
permanent "GO" (same commit — home tracker/pip hidden solo; panel = hint chip only). Powerups = pad B.
**ART PASS 2 (2026-07-17 late, 4ac0c2c):** trials circuit CRESTS x4 shipped (FLIGHT SCHOOL / NEEDLE & KEY /
GOAL RUSH / PHYSICS LAB, gold-shield style matched to brawl crests; ArenaSelect trials cards now show art)
— rendered-verified. STALE-NOTE CORRECTED: squash/charge poses exist for ALL 6 colors and the 5 brawl
crests were already in place (the old backlog line was from the 2026-07-03 snapshot). Gotcha recorded:
new PNGs need one `--editor --quit` import pass before a rendered run can load them.
**REMAINING ART DEBT:** crest_trials_varied (MIXED CHALLENGES) + skull icon — ChatGPT image limit hit
mid-batch, generate when it resets (prompts in CATALOG); real font to replace SystemFont (needs owner
font pick + download approval); super-aim pose x6 (aim state reuses idle).
**ORBITAL GRAVITY (2026-07-18, owner ask — b99b8c5 + 026ba56):** the P8 gravity_source seam is FILLED:
GravitySource = radial constant-g wells (GravityField registry; Player/Ball/StormBall were already
field-correct), round planetoid bounce bodies (meta "round" keeps the true radial normal — axis-snap is
rect-only now), optional lethal core via the existing Hazard path, self-rendered black_hole/moon visuals
(moon sprite queued). Underside no-refund guard is now GRAVITY-RELATIVE (flat levels byte-identical).
NEW BRAWL ARENAS: **Singularity** (black-hole pinball hub — a lethal core was live-measured as a bot
blender, 32/36 uncredited core suicides, and PIVOTED to a bumper event horizon: re-measure 3/3 credited
blast-edge kills, real stage lengths) and **Twin Moons** (two planetoids, radial bounce verified, ~8s
stages, 55% credited, all 4 scoring). NEW TRIALS CIRCUIT **ORBIT** (Moonwalk/Slingshot/Binary Run — all
completed by real injected-input flight). KNOWN v1 LIMITS (watch): bot recovery logic is screen-down
biased (orbital arenas play best with humans; bots survive but fly clumsy); the idle air-drift brake is
global-x (damps orbital coasting when no input held — irrelevant with a stick held); crest_trials_orbit
pending with the other art. —  cannon/key/door PROPER SPRITES (interim = steel-sprite assembly + tinted
token; art-debt logged in entity headers); full HUMAN-skill playthrough QA of n2_/p4_ courses (validated
tonight by loads/gates/mechanic probes + measured carries, not full blind runs); ui-ux-designer formal
grade of ScoreScreen + settings tray; C-CAM zoom on the 10k-px cannon course (entities render tiny);
ScoreScreen row sizing >4 players; consider trials-circuit unlock gating (all 5 open today, owner call). — **FIRST REAL COUCH PLAYTEST found 2 shell-input bugs, BOTH FIXED
(commit 8bbf855):** (1) gamepad A was dead in EVERY menu — ui_accept had no joypad event (Godot 4 default is
keyboard-only; the MenuScreen comment claiming A fires ui_accept was wrong) → JoypadButton 0 added via a
ui_accept override in project.godot; (2) with all humans locked, the "(A) FIGHT!" accept was silently eaten
unless a hero card held focus → CharacterSelect now launches on accept from any focus (+_launching guard).
Validated rendered with injected pad-A-only input through the full TRIALS 2H flow (tools/out/dbg_A_*.png).
CAVEAT: if a REAL pad still does nothing (not even d-pad menu navigation), the pad isn't detected at the
OS/SDL layer — that's a different bug; get the controller model from the owner. — **LOCAL 2-4 PLAYER COUCH PLAY SHIPPED** (owner + wife playtest unblocked): per-device
input (InputHuman runtime-cloned per-pad action sets, INV-8 held), HUMANS stepper in ALL four modes, sequential
P1→P2 hero pick with per-picker cursor flag. Rendered-validated end-to-end (device-scoped intents proven, all 4
modes spawn N humans, full UI flow to live match). — **SHIP-class four-mode party brawler** (creative-director full-game verdict:
purchasable, cohesive, core fantasy lands, no regressions — `docs/feedback/cd_2026-07-06_fullgame.md`).
**2026-07-10 session:** the v10 TRIALS BINARY-COMPLETION rewrite (Pico-Park model, owner-directed) is BUILT + QA'd +
COMMITTED — no clock/medal/par anywhere; all-must-finish multi-player-parallel for REACH_GOAL+SURVIVE; solo for the 4
object-mutation types; 13 course JSONs migrated. Full v10 §7 QA battery PASSED (solo campaign parity, N=2/N=3
all-home, sticky latch, wait-for-dead, per-player SURVIVE). TWO real GoalGate bugs found+fixed during QA (stale
pre-combat latch that auto-cleared course_04; one-step-stale overlap latch on respawn) — see DECISIONS 2026-07-10.
The "movement-bot medal tuning" backlog task is DELETED (no medals to tune). CharacterSelect beauty-pose brief written
(`docs/briefs/character_select_busts.md`, Pogo+Butch first) — generation pass pending. THE FOUNDRY Brawl circuit
(4 arenas, level-designer) is IN FLIGHT — validation next. Only remaining owner-gate = audio mix listen.

## Where we are (the game today)
A goat/ram party brawler — "Duck Game × Smash Bros, no guns" — with a full front-end and four modes,
all on a pluggable `GameMode` seam:
- **BRAWL** — the core versus kill-race (bounce→fly→smash→recover, un-charged super, off-screen kills,
  lives, cumulative-kills-to-N, level rotation, SD-on-double-KO). The proven fantasy.
- **TRIALS** — Pico-Park BINARY completion (v10): no clock/medal/par; 5-course campaign + 8-course varied battery;
  fall = free respawn; multi-player-parallel (all-must-finish) on REACH_GOAL/SURVIVE, solo object-mutation types.
- **GAUNTLET** — solo/co-op survival vs escalating bot waves, shared defender-life pool, score=highest wave.
- **SPORTS** — 2-team bounce-ball into goals (Ball entity, GoalZone, team scoring).
[SUPERSEDED 2026-12-06 by WK-32a: the goat pick is COSMETIC; every goat plays Standard] Cast = **the Herd**: 6 goat/ram heroes (Pogo/Butch/Ziggy/Puff/Vex/Billy) that PLAY differently (feel
deltas). Content = 11 arenas in 3 circuits. Front-end = title/mode/character/arena/options/pause.

## What exists (committed + validated)
- **Front-end shell** (Phase 1, UI/UX verdict SHIP): `ShellRoot` screen-stack → MainMenu/ModeSelect/
  CharacterSelect/ArenaSelect/Options/PauseMenu; one springy gamepad-first menu system (`src/ui/*`,
  `scenes/ui/*`, `assets/ui/theme.tres`). Boot = `res://scenes/ui/ShellRoot.tscn`.
- **Config + mode framework:** `GameConfig` autoload + `MatchConfig` resource; `Settings` autoload
  (user://settings.cfg, applies buses+window on boot). `GameMode` seam (`src/modes/GameMode.gd`) with
  additive null-default hooks — `polls_goal`, `wave_spawn_plan`, `on_stage_ready`, `bot_objective`,
  `camera_framing`. `PartyMatch` = generic runner reading GameConfig + delegating to `_mode`.
- **Modes:** `BrawlMode` (versus loop extracted; the baseline — BRAWL is byte-for-byte the old game),
  `TrialsMode` (+ `GoalGate`, `levels/course_sets.json`, `levels/courses/*.json`, `TrialsHUD`),
  `GauntletMode` (+ `levels/gauntlet_waves.json`, `GauntletHUD`, `_despawn_bots`), `SportsMode`
  (+ `Ball`, `GoalZone`, `SportsHUD`, `levels/sports_court.json`). All mutually regression-clean.
- **Roster:** `assets/characters/bouncer_{pink,blue,green,yellow,purple,orange}_idle.png` = the 6 goats;
  `CharacterProfile`/`CharacterProfiles` per-character feel deltas (data, base Tuning UNTOUCHED, Billy=Standard).
- **Circuits:** `levels/circuits.json` — Meadow Mile / Scrapworks / High Wire over the 11 arenas.
- **Combat/feel/bots/audio/arena render:** the original validated core (un-charged super, SHOVE/SMASH
  solidity, damage system, edge-relative kills, ring-out credit; InputBot L2-L4 human-sim; AudioManager;
  Glossy Toybox `ArenaRenderer`). Camera frames ALL living players (2026-07-05 oscillation fix).
- **Studio:** roles in `.claude/agents/` incl. **ui-ux-designer** (front-end approval), creative-director
  (fantasy-fit), art-director, game-designer, level-designer, gameplay-programmer, qa-playtester.

## Read order on fresh context
`docs/STATUS.md` (this) → `docs/ROADMAP.md` → `docs/GAME_ESSENCE.md` → `docs/VISION.md` →
`docs/DECISIONS.md` (newest-first — the 2026-07-05 entries cover the whole rebuild + rulings) → the
mode/content specs: `docs/specs/v1_frontend_shell.md`, `v2_character_feel_deltas.md`, `v3_content_plan.md`,
`v4_gauntlet_mode.md`, `v5_sports_mode.md`, **`v6_party_gimmicks_circuits.md`, `v7_trials_challenge_types.md`,
`v8_sports_courts.md`, `v9_idea_bank.md`** (the content initiative) → `docs/briefs/character_theme_bible.md`
+ `character_art_bible.md` → `docs/PIPELINE.md`. Memory: [[gottabounce-session4-scope-correction]],
[[gottabounce-chatgpt-image-paste]].

## IN-FLIGHT — RESUME HERE (content-expansion initiative)
**Design is DONE (5 committed specs); BUILD is the constraint (one rendered test / game instance at a
time).** The plans all fan out from ONE shared foundation — build the gimmick MECHANICS once, reuse across
Brawl circuits + Trials challenge-types + Sports pitches.

- **Specs ready to build from:** `v6` (lethal gimmick mechanics ranked: spinning_hammer→crusher→
  falling_debris→bomb→destructible_block→moving_platform + collapsing-arena archetype; 4 new circuits
  Foundry/Midway/Convoy/Meltdown w/ 20-authored-10-drawn rotation; mastery-first unlock progression).
  `v7` (Trials objective types: Survive/Destroy-all/Physics-puzzle/Collect/Precision via optional course
  `objective` block, absent=REACH_GOAL back-compat, zero new runner hooks; 8 example courses).
  `v8` (8 Sports pitches calm→chaos, strict mirror-symmetry, `Ball.receive_hazard_impulse` hook).
  `v9` (level-designer's creative idea bank — ice/low-friction, jump-in cannons, + original inventions;
  landing shortly). Hazard doctrine = LETHAL w/ telegraphy+fairness+credit (DECISIONS 2026-07-05).
- **BUILD SEQUENCE (do in this order):**
  1. **v6 mechanics — DONE (ALL 6, validated + committed):** spinning_hammer, destructible_block
     (+ COLLAPSING ARENA meltdown_box), crusher, falling_debris, bomb/landmine (+ `Ball.receive_hazard_impulse`),
     **moving_platform** (commit dfb8dd3 — `MovingPlatform.gd` AnimatableBody2D solid deck, sticky rider-carry since
     Player is MOTION_MODE_FLOATING; re-validated 2026-07-06: sub-pixel carry stability, no jitter/tunnel; test bed
     `levels/platform_test.json`). Reusable plumbing: contact->kill Area2D, phase-clock+dwell oscillator, self-render
     telegraphy, LevelLoader wiring, destructible `group`-count contract. No hard mechanic remains.
  2. **BRAWL circuit — DONE:** MAYHEM MILE (`mayhem_mile`, 12-pool draw-6 tier-sorted). Random-draw rotation
     + UNLOCK PROGRESSION DONE (Settings [progression], mastery+pity, ArenaSelect locked cards + celebration).
  3. **Fan-out DONE across all 3 modes:** TRIALS challenge types (6 types + proof courses, `varied` set) +
     SPORTS pitches (5 courts calm->chaos + court-set + unlock gates) both built + validated. Sports
     bot-fairness fix committed (mirror-symmetric court + per-team skill balance).
- **ART-DEBT PAYDOWN (owner "no code-drawn/SVG assets" rule) — DONE (Task #7 complete).** ALL code-drawn object
  bodies replaced with generated Glossy Toybox sprites (transient telegraph/VFX + gameplay-contract overlays stay
  code). Committed+wired+rendered-validated: `hazards/hammer.png` (SpinningHammer), `bomb.png` (Bomb/landmine),
  `crusher.png` (Crusher heads), `wrecking_ball.png` (FallingDebris chunks + MovingHazard pendulum), `flatbed_cart.png`
  (MovingPlatform vehicle deck), `objects/ball.png` (Ball.gd — rolls via RigidBody transform), `objects/crate.png`
  (DestructibleBlock.gd — 2D grid-tiled off shorter edge so crates stay square on wide floors AND tall walls; tier
  bounce-mat strip kept on top), `objects/token.png` (Pickup.gd). NO code-drawn object body remains — only intended
  telegraph/VFX (RingOfFire/StormBall/GoalZone glow/LandTarget reticle/PowerupBubble shell).
- **UI-POLISH SLICE (owner "gorgeous, Mario-Kart bar" priority) — STARTED.** Brief done: `docs/briefs/frontend_visual_polish.md`
  (finding: the shell is a CORRECT UI wearing placeholder skins; the whole gap is ~1 logo + 4 mode dioramas + baked arena
  thumbnails [a tool, ~0 art] + up to 6 char portraits + a free title bobber-wiring pass — all drop into slots the shell
  already animates). Priority order: TITLE → ModeSelect → ArenaSelect → CharacterSelect.
  - **TITLE — DONE.** Bobbers were ALREADY built (Backdrop.gd, Phase 1 — the brief's "never built" was wrong; agent
    correctly did NOT duplicate). Fixed the one real bug: purple Vex was parked behind the logo → moved to clear sky, all
    6 Herd now visible. Rendered-verified gorgeous (tools/out/title_fixed_2.png). LOGO: current yellow/cyan wordmark reads
    fine + bobbers give mascot presence → §4c goat-on-logo DEFERRED (ChatGPT text-gen is unreliable; poor risk/reward now).
  - **ModeSelect — DONE.** All 4 `ui/modes/mode_{brawl,trials,gauntlet,sports}.png` dioramas generated + WIRED into the cards
    (MODE_ART preload dict + data["art"]; set_art hides the Glyph). Four mini box-covers. Rendered-verified (modeselect_check.png).
  - **ArenaSelect — DONE.** `tools/ThumbBaker.gd/.tscn` bakes each arena via ArenaRenderer → `assets/ui/thumbs/<id>.png` (19
    baked + a RANDOM collage); ArenaSelect loads them into card Art slots (existence-guarded `load()`, KEEP_ASPECT_COVERED) +
    RANDOM tile toned down. Fixed the circuit-card text overflow (name+tag split) + LOCKED-ribbon/header collision (grid band
    shifted down). Rendered-verified (arenaselect_fixed.png) — a real visual map-select. RE-BAKE: `<exe> --path . res://tools/ThumbBaker.tscn` then `--editor --quit` to reimport.
  - **CORE UI-POLISH SLICE = COMPLETE** (title/ModeSelect/ArenaSelect all Mario-Kart-tier; CharacterSelect already solid).
    Remaining nice-to-haves (deferred, non-blocking): CharacterSelect beauty-pose busts (§2c, start Pogo+Butch); goat-on-logo
    (§4c — current wordmark reads fine + bobbers give mascot presence; ChatGPT text-gen unreliable, poor risk/reward unattended).

## NEXT PHASE — content waves (owner-requested variety)
- **Sports pitches — DONE (8 total).** Added `the_bowl` (calm funnel), `minefield` (symmetric landmines), `the_crusher`
  (center horizontal crusher, ejects ball vertically) + `Crusher._eject_ball`. All strict mirror-symmetric, bot-match validated,
  wired into sports_courts.json (unlock gates use REAL circuits). WATCH: minefield leaned BLUE 5/5 but all margins 1-2 goals
  (~58%, under the 65% bar) — reads as first-touch variance; re-sample if it recurs.
- **Trials battery — DONE (8 courses).** `varied` grown 5→8: +t_cart_convoy (COLLECT, void+cart+refuel), +t_twin_hammers
  (SURVIVE hard), +t_bank_shot (PHYSICS bank-shot capstone). Difficulty-ramped, each validated completable in-engine.
  **v10 (2026-07-10): medals/par REMOVED from all courses — binary completion; the medal-tuning task no longer exists.**
- **CREATIVE-DIRECTOR full-game verdict — DONE (`docs/feedback/cd_2026-07-06_fullgame.md`): SHIP-class, no rethink, no
  regressions.** Purchasable-looking cohesive party brawler; BRAWL delivers the full fantasy; motion health clean. Punch-list
  applied (see below).
- **CD PUNCH-LIST — APPLIED + committed:** (1) progression unlock-chain integrity guard (Settings.gd — recursive prefix guard +
  self-healing sanitize; the "High Wire open while Scrapworks locked" impossible state is dead); (2) repaired the dirty DEV save
  (music was 0% → our playtests ran MUTED; now defaults music=1.0 + clean progression); (3) Sports match length 10→6 goals
  (`Tuning.sports_goal_target`, split from Brawl's knob); (4) audio verified FIRING (music + SFX). 

## LOCAL MULTIPLAYER (couch play) — BUILT + validated 2026-07-14
Two-to-four humans on one screen, all four modes, controllers supported:
- **Input:** `InputHuman` now clones the authored `[input]` bindings into per-device action sets at runtime
  (`boost__d1` = boost events re-scoped to pad 1) — bindings stay in project.godot (INV-8), rebinds flow to all
  players. Assignment (`InputHuman.for_human`): enough pads → human i gets pad i, P1 also keeps keyboard; fewer
  pads → P1 keyboard, P2+ take pads in connect order. Solo play byte-for-byte unchanged (legacy any-device path).
- **Modes:** BRAWL uses its existing HUMANS stepper; TRIALS (multi-player-parallel), GAUNTLET (co-op, shared
  4-life pool), SPORTS (HUMANS 2 = human-vs-human 1v1, P1 RED vs P2 BLUE) now expose a HUMANS stepper too.
- **CharacterSelect:** sequential pick — P1 locks, cursor flag recolors to P2 (blue) with "P2 — PICK YOUR GOAT",
  duplicate heroes soft-denied, BACK reverts the last pick, HUMANS change resets the round.
- **Evidence:** device-scoped poll proof (injected device-1 stick read ONLY by the device-1 poller), per-player
  intent split in a live 2H brawl (P2 boost=true while P1 idle, and keyboard → P1 only), spawn counts + team
  split verified in all 4 modes, full real-input UI flow to a live pink-vs-blue match (tools/out/2p_*.png).
- **NOT yet covered:** no physical gamepad existed on the dev box — pad events were injected. The pad-assignment
  mapping is 8 straightforward lines but the first REAL two-controller session is the owner's playtest. If a pad
  misbehaves: pads are assigned in `Input.get_connected_joypads()` order; check Windows sees both pads first.

## ⚠ NEEDS OWNER (flagged, NOT auto-changed)
- **BRAWL kill target — RESOLVED 2026-07-06: owner locked 10.** CD/QA had recommended ~7, but owner's ruling: Brawl is the
  4-player party mode (Duck Game/TowerFall lineage); with 4 players kills bank fast across last-one-standing rounds, so 10 keeps
  matches from ending too soon. Do NOT re-litigate. Knob `Tuning.match_target_kills` (separate from Sports).
- **Audio MIX quality** — a HUMAN must LISTEN. Audio is wired + firing (verified), but no one has judged levels/loop/punch (our
  playtests were accidentally muted until tonight's save repair). AI can't hear this.

## OWNER FEEDBACK 2026-07-10 (drives current priorities)
- **UI audits (owner-flagged):** full audit DONE (`docs/briefs/frontend_ui_audit_2026-07-10.md`) — MainMenu SHIP;
  ModeSelect/CharacterSelect/Options/Pause FIX; ArenaSelect was REJECT → **REBUILT + designer-approved SHIP
  (committed):** two-shelf scrolling layout (WAYS TO PLAY 460x340 / ARENAS 380x280 rails), scroll-to-focused,
  clip bands (header/footer occlusion structurally impossible), ModeContext chip (ArenaSelect + CharacterSelect),
  LB/RB+PgUp/PgDn 3-card jumps, real star icons, per-shelf remembered focus. ShelfRail is reusable — it IS the
  future Sports court-select container — and now IS the Sports court select (see backlog DONE entry). AUDIT
  FOLLOW-UPS CLOSED 2026-07-10: court thumbnails baked (ThumbBaker courts pass, court_<id> namespace);
  HintStrip contrast pass (P2, cream chips shell-wide + footer no-content enforcement); CharacterSelect
  safe-area/type (P3, 64px tray inset + 28/40px stepper type); Options tick-gutter + centered panel;
  PauseMenu hint strip (inside the panel footer — designer caught the first placement overlapping a HUD corner)
  + two-press REALLY? confirm on QUIT/RESTART. Designer re-grade: PASS all items after the relocation.
  ~~Circuit CREST art~~ + ~~de-clocked mode_trials.png~~ **DONE + committed 2026-07-11** (all 5 crests AD-graded —
  Foundry re-rolled once for High-Wire style bleed; TRIALS diorama de-clocked via surgical edit, AD Ship).
  STILL OPEN: ToyToggle knob scale (P5-minor); CharacterSelect stepper focus treatment (designer F-class
  follow-up: nothing visibly reads as focused while focus is in the settings strip).
- **CAMERA (repeated ~5x, owner rules now the acceptance spec):** `docs/feedback/owner_2026-07-10_camera_rules.md`.
  **REWORKED TO THE RULES + committed (see DECISIONS 2026-07-10):** camera_bounds = platform AABB +200; target =
  clamped midpoint of extreme players (cluster/weights/velocity-lead machinery deleted); zoom fits everyone (no
  readability floor); zoom-in cap shows >=75% of the level. Motion-evidence QA: 0 off-screen violations in 679
  combat player-samples across worst-case-spread + live 4-bot matches on grassy_expanse and foundry_press_row;
  0 fast pan reversals; clustered zoom cap exact. **AWAITING OWNER EYES — do not call this fixed until he says so.**
  Knobs if he wants adjustment: Tuning.cam_bounds_pad (200), Tuning.cam_close_fraction (0.75), CAM_MARGIN.

- **v11 COSMETIC UNLOCK TRACK (Horn Notches) — BUILT + committed 2026-07-10** (`docs/specs/v11_cosmetic_unlock_track.md`).
  10-tier credited-KO flair ladder (10→1000), all parameter cosmetics (jetstream/flame/KO-pop/title), zero new art.
  FIXED the total_kills defect (only circuit matches banked; self-falls erased kills → now raw credited kills bank
  from every finished Brawl match via PartyMatch.raw_kills). FLAIR stepper + KO chip on CharacterSelect; consume-once
  celebration; sanitized save fields; Sports suppression + telegraph precedence guards. QA C1-C9/C11-C15 verified
  (evidence tools/out/v11_*.png). OPEN: C10 zero-gameplay-delta needs a seeded-identity QA harness (by construction
  only visual channels are touched; Tuning byte-identical); ui-ux spot-grade (title font shrink at 40px, flair
  stepper 24px density); art-gated appendix (crown/palettes) unbuilt.

- **ART PASS #2 (goat action poses) — DONE + committed 2026-07-11.** All 12 sprites (squash + horns-forward charge
  x 6 heroes) generated, AD-graded FIX→SHIP (Billy charge re-rolled for color read; 4 squashes re-generated
  flame-free; all-six-alive readability gate passed). Player.gd now runs a 3-pose priority swap: squash
  (bounce window) > charge (super aim + 0.35s launch read) > idle — the super finally reads as a creature
  charging horns-first, and squash swaps for ALL six (was pink-only). Logged: Puff's charge horn oversize
  (next regen). The bouncer_*_super_aim.png separate aim-pose idea is superseded by the charge pose serving
  both aim + launch.

## NEXT-UP BACKLOG (autonomous-safe; fresh-session ready)
- CD minor items — DONE: minefield elevated mines now fire (proximity mines detect the ball; Bomb._ball_within, sports-scoped);
  Gauntlet solo lives was a non-issue (already 4 via CharacterSelect — CD saw a dev-launch default).
- ~~Trials medal-time tuning~~ **DELETED by v10** (binary completion — no medals exist to tune).
- ~~Sports court-select UI~~ **DONE + committed 2026-07-10.** ArenaSelect is mode-aware: SPORTS shows "PICK YOUR
  COURT" — one ShelfRail of all 8 courts (tier-sorted, TIER badges, locked ribbons w/ readable unlock hints:
  circuit/matches/wins), launch passes the court ID so SportsMode._resolve_court stays the unlock authority.
  CharacterSelect SPORTS flow now routes through it (1v1 preset kept). Real-input flow verified end-to-end
  (ModeSelect→hero lock-in→court→live 1v1 on Center Pitch); brawl two-shelf regression clean. FOLLOW-UPS:
  bake court thumbnails (7 courts on gradient fallback — extend ThumbBaker to sports courts); ui-ux spot-grade
  of the court screen (built to the approved audit §3.8 grammar).
- ~~THE FOUNDRY circuit validation~~ **DONE + committed 2026-07-10.** 4 arenas bot-match validated (press_row/
  smelter/crucible/meltdown), wired into circuits.json (unlock: win High Wire; Mayhem Mile now gates on Foundry) +
  ArenaSelect color + baked thumbs. TWO spawn-layout bugs fixed during QA: press_row's middle-island spawns sat in
  the crusher lanes (bots died <0.2s EVERY round — deterministic; spawns moved to outer islands) and smelter's 4th
  spawn sat inside the horizontal crusher lane + its right island is fully inside the hammer sweep (primary spawns
  now on the left island, swept spawns demoted to indices 4-5 per the hammer_arena precedent — 4P matches open with
  everyone on island A, flagged for level-designer). Pacing after fixes: press_row hot (~5s rounds, WATCH), smelter
  3.5-15.5s, crucible 8-16s + even scores (best of set), meltdown 6-10s on its ~10s collapse TTL. Also: Hazard.gd
  (spikes) now gates lethality on combat_started like every other hazard (dormant path — no level ships spikes);
  TRIALS ModeSelect tagline de-clocked ("Fly the line. Land it, and you're home.").
- Trials polish follow-ups (from v10 QA): per-COURSE pause restart (today RESTART = whole set); C-CAM watch — author
  multi-player parallel courses screen-scale-aware (>1-screen spread renders far players as edge arrows).
- ~~CharacterSelect beauty-pose busts~~ **DONE + committed 2026-07-11 — ALL SIX, art-director SHIP.** Generated via
  the ChatGPT paste-edit pipeline per the brief's §4 recipe; portrait-first/idle-fallback wired in CharacterSelect
  (_tex_for). New intake gotcha documented in CATALOG.md: defringe transparent-pixel RGB junk before trim
  (bilinear halo risk). Pogo hue runs hotter magenta than the idle — accepted with a re-roll condition.
- More Brawl circuits + the 3 seed arenas; always-on-hazard pre-combat lethality guard; goat-on-logo (deferred, text-gen flaky).
- **CONTENT INITIATIVE = LARGELY COMPLETE** (all 6 gimmick mechanics incl. moving_platform now done). Remaining BACKLOG
  (clearly scoped, none blocking): fuller batteries (the_bowl/minefield/the_crusher Sports pitches,
  v7's full 8 Trials courses, more Brawl circuits + the 3 seed arenas); always-on-hazard pre-combat lethality
  fix (gate on combat_started / raise spawns under blades); Sports court-select UI (plumbing selects by
  court_id today); cumulative-kill cosmetic unlock track (counter exists); CD#7 polish (menu arena-thumbnails
  + mode-card icons, Trials medal-time tuning via a movement bot, plain-button focus accent-border); goat
  squash/charge + super-charge poses (art pass #2, paste-edit technique); goat logo; all-six readability gate.
- **PROCESS WATCH:** a build agent stalled TWICE in a "launch bg sweep -> end turn waiting" loop without
  harvesting; the lead took over + validated with a BOUNDED bot-match sample. If an agent does this, take over.

## Prior polish/quality backlog (behind the content initiative)
Trials medal-time tighten (movement-bot/human run — CD flag), all-six goat readability gate (spawn 6 in a
match), Vex corkscrew horns + goat squash/charge + super-charge poses (art pass #2, use the paste-edit
technique [[gottabounce-chatgpt-image-paste]]), goat-themed logo/key-art, arena thumbnails + mode-card
icons (CD #7 "tech-demo" tells), plain-button focus accent-border, Gauntlet G-BOTFOCUS + victory-drive,
Sports 2v2/co-op presets + end-zoom empty-net, Gauntlet banner overlap, confirm gamepad-A activates shell.
Do NOT build Puzzle mode #5 yet (CD #7: deepen the 4). match_target_kills=10 (owner-set; QA suggested 7-8).

## Watch out for (hard-won)
- **RENDERED BUILDS ARE SERIALIZED:** only ONE game instance (port 9090) — never run two game-driving
  agents at once. Boot now goes through the shell (MainMenu); to test a match directly launch
  `res://scenes/Arena.tscn` (default GameConfig=brawl), or set `GameConfig.match_config.mode_id` via eval
  then `get_tree().change_scene_to_file(...)`. `get_tree().current_scene` on the shell = MainMenu, NOT the match.
- **gbplay `eval`:** context is a Node (has `get_tree()`), NOT the match — reach the match via
  `get_tree().current_scene`. Multi-line evals run (side effects) but return null; single-expression evals
  return values. A `for` loop with `; return` same-line pulls return into the loop.
- **Background agents can zombie** holding port 9090 → next run acts slow/wrong. Kill strays
  (`tools/stop_game.ps1` + taskkill); always launch via `tools/run_game.ps1`; verify scene path.
- **The "crash ~12 stages" + "fps 79→28" were BOTH REFUTED (2026-07-04)** — do not chase; zombie procs +
  unfocused-window throttling. Physics is fixed 120Hz decoupled from render.
- **ChatGPT art:** attach references via clipboard Ctrl+V (STA PowerShell SetImage); edit-outputs need
  `art.py keyout --tol 45`; download via the share-modal Download button. See [[gottabounce-chatgpt-image-paste]].
- Windows/PowerShell/Godot: ASCII-only .ps1; `dangerouslyDisableSandbox:true` on Godot shell calls; console
  exe `C:\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64_console.exe`; a mis-quoted --path can launch
  the OLD sibling project (also serves 9090 — verify scene path). (CLAUDE.md has the full list.)
