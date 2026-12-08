# BACKLOG — weekend polish run (owner: producer)

> **Closed / merged items are in `docs/archive/BACKLOG_closed.md`** (moved verbatim by `tools/backlog_archive.py`). Grep it before filing a new item; reopen by moving the block back.

Ranked top-to-bottom. Seeded 2026-11-14 from the three audits in `docs/audit/2026-11-14_*` (C-xx controls/front-end,
R-xx rendered playthrough, D-xx game design) and the owner's verdict: *"kinda fun but... a shitty prototype with a lot
of weird things, nonsense controls (like b opens the pause menu on an xbox controller...) and the character select
totally doesnt make sense, 2 users using 2 controllers totally cant select their character like a normal game"*.
Standard: `docs/COUCH_CONVENTIONS.md` (CC-x.y). Procedure: `docs/WEEKEND_LOOP.md`. Rulings: `docs/DECISIONS.md` 2026-11-14.

## How to use (every loop tick)
1. Take the **first unchecked item** in Next up (or 2-3 small related S items). Skip `BLOCKED`. Respect `Deps`.
   Parallel agents (WK-130 ports): each agent takes the first open item in a **lane** nobody else holds. Same-lane items run in order.
2. Build -> verify RENDERED per its `Accept` line (keyboard AND simulated pads on >= 2 device ids) -> screenshots
   to `tools/out/wk/<ID>_*.jpg`, LOOKED at, and what they show written into the item (they are pruned when it closes). UI items also need a ui-ux-designer Ship verdict vs COUCH_CONVENTIONS.
3. Mark the heading: `[x] ... — <commit hash>` on a pass; `[~] attempted — <one-line reason>` after 2 failed fix
   rounds (revert the item's files, move on). Never mark `[x]` on a builder's word: the Accept check must pass.
4. Items tagged **OWNER-RULED** touch an owner feel/rule decision (DECISIONS ruling (c)): the owner's value stays;
   only what *feeds* it may change, and the change gets a DECISIONS entry in the same commit.
5. Size L never gets pulled: it is already split below. If an item turns out bigger than its size, split it here
   first. Producer re-ranks after every creative-director cold playthrough (~every 6 items).
6. **Producer, at every re-rank:** `python tools/backlog_archive.py --apply` moves `[x]` / `[>]` items to the archive;
   rewrite "In flight" / "Next up" in place (no "done since" logs: the commit log and the archive are the history).

Legend: `[ ]` open · `[~]` attempted · `[x]` done · `[>]` merged into another item · Size S = one pass, 1-2 files · M = one full slice · L = split it.

## In flight (do NOT reassign)
**Nothing. The studio is PAUSED by the owner (2026-12-07); every in-flight task finished before the pause (STATUS).**
On resume: producer re-rank #18 first (`bug-triage`), then dispatch from "Next up" below.

**Standing operating rules** (moved here from re-rank #17; still binding):
- **Ports and memory (DECISIONS / WEEKEND_LOOP cap):** port **9101 belongs to another project (BeatSamurai) on this machine: never use or
  stop it** (`stop_game.ps1 -Port` refuses foreign listeners, f515316). GottaBounce agents use **9102-9105**, at most **3 rendered games +
  1 headless batch (<= 2 processes)**. WK-264's frame-pacing count needs a QUIET machine (no other Godot at all), so it never runs
  beside a batch. Never no-arg `stop_game.ps1` / `run_game.ps1 -KillAll` while other lanes run.
  Batches build from a pinned commit (archive / temp index), never the shared working tree.
- **Harness note (kit 3 is ON, 5bada6f):** an A/B arm built by unsetting GB_* now gets kit 3 + the mark. Sports arms that must be pre-kit
  set `GB_WK244C=0 GB_WK244D=0`; every new sports job file names both explicitly (WK-230b's re-baseline included).
- **Commits:** shared files (`BACKLOG.md`, `STATUS.md`, `Tuning.gd`, `EventBus.gd`) = your own hunks via a temp index
  (`GIT_INDEX_FILE`) or `tools/stage_hunks.py`; never `git add -A`, never a pathspec commit of a shared file (0cc3841, 64f1055). The
  owner's untracked `PLAY GOTTABOUNCE.bat` and `__pycache__/`: leave them.
- **Lanes (hot files; one item per lane until it commits; `Tuning.gd` / `EventBus.gd`: your own block, your own hunks):**
  **B** bots `InputBot.gd` · **S** sports rules `SportsMode.gd`, `Ball.gd`, sports `Tuning.gd` block · **H** sports HUD / tags ·
  **Lv** level data `levels/*.json` · **L** lobby `HerdLobby.gd`, `LobbySlot.gd` · **G** golden / showdown · **A** audio (`Bomb.gd`
  beep, `AudioManager`) · **Art** (no port) · **Perf** (quiet machine only) · **T** Trials · **F** fuel / super · **U** copy / static UI ·
  **Design** (no Godot).
- **Headless:** one batch at a time, from a pinned commit (archive / temp index), never the shared working tree.

## Needs a human (outside the AI loop: NOT pullable; listed so nobody files them as loop items)
There have been thirteen cold passes (CD1-CD13), all on simulated pads, and nobody has heard the game (audio has never been judged by ear).
The loop cannot check these. The owner does not playtest (CLAUDE.md), so they stay open as "unverified by design". Checklists:
`docs/feedback/owner_questions_2026-11-16.md`, `docs/feedback/owner_questions_2026-11-20_listen.md`.
1. ~~GPU reboot / driver reset~~ **DONE 2026-11-20** (both adapters OK; CD7: 120 fps locked at 1080p).
2. **Listen test on speakers / a TV.** The mix is measured only (CD6: -16.2 LUFS, TP -1.7 dBTP, KO +9.7 LU, countdown +8.4, super median
   +7.6 LU, showdown sting +6.7 LU). Unheard: **the new goat hurt SFX (f8620ff, owner ask 2026-12-06: non-vocal rubber slaps in BOTH sets,
   checked by pitch-track only - the owner's ear is the real gate)**, the WK-247 goal-burst pop + low boom under the stinger, overall
   balance, the WK-183 / WK-183b refuel ding, the owner-asked KO boom (8606191), the WK-266 mine beep, the WK-259 first-blood voice, the WK-116 crowd chant, bleats (incl. the four new goats, WK-241f, listen item 7), the WK-45 UI sounds,
   gameplay_3 (WK-208), the WK-232b refused-super cough, and the **ElevenLabs sets** (MUSIC SET / SFX SET = NEW: music M1 + M2, SFX batch
   1; listen items 6-7). Default stays CLASSIC until the owner rules. Music batch 2 and SFX batch 2 (AUD-5) are held until this check.
   **Short list to relay now: "Owner listen list" under Next up.**
3. **Real pads in real hands** (2+ Xbox-style pads + keyboard). Unverified: stick deadzones and flick response (WK-118), held-direction menu
   repeat (WK-46), rumble feel after WK-166's 1100 px/s threshold, analogue super aim, B/Start conventions on real hardware, and whether
   FLIGHT SCHOOL courses 6-9 are fair for real hands (PENDULUM PASS window is tight even when timed right: WK-234 level note).
4. **A human fun pass on the ~55 auto-QA'd arenas** (STATUS 2026-07-19 note). Bots and HumanSim confirm they work, not that they are fun.
5. **Owner-ruled questions the loop must not decide** (DECISIONS ruling (c)): OQ-1 LIVES 2 as a default for 3+ humans · OQ-2 a showdown
   camera exception · OQ-3 pausing the heal during a showdown · WK-152 stage-start zoom (CD11 nit: MEADOW start zoom 0.35 = ~20 px goats at
   720p) · knockback 1.0x (CD3-01) · the AUD-6 MUSIC SET / SFX SET rows' sunset (retire or rename when he picks a set).
6. ~~Sending `weekend/polish` to origin~~ no longer needs a human (owner lifted the block 2026-11-16).
7. **ElevenLabs account: the "share to Explore" toggle is On** (STATUS owner session). Owner's account setting and owner's call. Until he
   rules, the loop generates no new ElevenLabs audio (AUD-5, music batch 2).

## Next up (resume queue, from the owner pause of 2026-12-07)
Re-rank #17's table is done or ruled (WK-266b, WK-114, WK-209, Soak #5 PASS bb883c9, WK-256b ruled); it and its
history are in `docs/archive/BACKLOG_closed.md`. The order the studio paused on (STATUS 2026-12-07), until re-rank #18:
1. **WK-278** CPU near-empty-fuel stall at a gravity core (P2/S) -> then the **WK-256d** fresh-seed GR4d recheck + GR7 + GR8 -> R3
   (ship ON as a defect fix) or back to the designer (item WK-256, DECISIONS 2026-12-07) -> then the **WK-270** A/B (bumper-floor pump).
2. **WK-263** v2 Step 0 at 3P + 4P -> v2 A/B (powerups spawn in view; PREREG rules in the item + DECISIONS).
3. **WK-276** golden-drop fair-fallback design (game-designer, P2; a filter was ruled out twice).
4. **WK-269** NEW-set power-shot peak (+1.9 dBFS) · **WK-277** teammate tags overlap · **WK-275b** SINGULARITY grey rim (art).
5. **WK-264** frame pacing at 120 Hz: quiet machine only, in a gap between batches.
6. **WK-230b** final capped round (§7.14): cheap close first (HEAD's OFF floor-stretch rate < 0.0430 per kickoff = close).
7. **WK-127b** bot motion re-verify on HEAD (read-only; close if not reproduced).
8. **WK-CD14** cold playthrough on its trigger (below) -> producer re-rank #18.

**On deck (11+, in order; lane in brackets):**
1. WK-238 sports keepers park inside the goal mouth (P3/S) [B, after WK-230b] -> WK-237 ceiling target (P3/S) [B]
2. WK-267 mines draw over goats (P3/S) [art call -> entity z-order]; CD14 looks first now that the beep is fixed
3. WK-233b hazard-court paintings (HAMMER YARD / SCRAPHEAP / MINEFIELD / CRUSHER) (P3/M) [art] -> WK-207 art seams (P3/M) [art]
4. WK-241 residuals (P3/S each; the epic closed with WK-244): intake padding trim (CHIVO / GRIT bottom rows), CATALOG / bible / CC docs,
   GhostLegend title raw goat colour for the deep goats
5. WK-112 build, only if row 3's call says it is still needed [S + Lv]
6. WK-259 first-blood voice on the KO frame: the owner's word only (listen list #5)
7. WK-161c (bar restated first) [B]
8. AUD-5 SFX batch 2 (P3/S) [A]: HELD (Needs a human #2, #7)
9. Re-verify before pulling: WK-47 (Brawl identity rim; sports now wears the team rim), WK-49, WK-50, WK-51, WK-54, WK-69
10. WK-168, WK-177, WK-129, WK-103, WK-57, WK-53c, WK-84, WK-102, WK-43
11. Deferred by ruling (not pullable until their reopen conditions in DECISIONS): WK-249 (+ WK-249b), WK-205c, WK-109b, WK-218b, WK-245,
    golden filter (WK-226b / c). A CD14 solo-human repeat (CD13-05) would add a game-designer solo-partner item beside WK-230b.
12. Width, below polish (not pulled without owner feedback): WK-115 courts, WK-55, WK-58, WK-59, WK-61, WK-62 / 63 Team Brawl, WK-64,
    WK-67..WK-77, WK-78 BRAWL SCHOOL. Not filed on purpose: WK-218c, golden-filter retry, WK-223b.
13. Parked on the owner: WK-152 stage-start zoom (OQ list). Not a loop item: a visible lid on open-sky arenas (owner 2026-07-18).

**Owner listen list (relay as one message; sounds the owner has not heard; both SFX SETs unless noted):**
1. **KO boom** `ko_boom` (8606191, his own ask "just an explosion"): any Brawl KO. Is it the explosion he wanted?
2. **Hurt thwaps** (f8620ff): any Brawl hit. 77 of 85 land within 60 ms of the slam (CD12-04 / CD13), so: can he hear them at all, and is
   the moan gone?
3. **Refuel ding** (WK-183b 64f1055, about halved): Rocketball THE BOX. Still the #2 sports sound at ~2.4-3.1 per second. Too much?
4. **Mine warning beep** after WK-266 (e7850f7), and after WK-266b if it has landed: Rocketball MINEFIELD or a Mayhem Mile mine arena (both
   locked on a fresh save until WK-114 lands). Does it read as a countdown that speeds up?
5. **First-blood announcer** "aw yeah" + "two left" (WK-259): Brawl, first KO of a stage. Both play on the KO frame: keep, move or cut?
The long list (goal-burst pop + boom, crowd chant, bleats, UI sounds, ElevenLabs sets) stays in Needs a human #2.

**Next cold playthrough: WK-CD14** (triage = producer re-rank #18). Trigger: WK-266b landed + WK-263 ruled (A/B shipped and switched on,
or not shipped) + Soak #5 reported, or ~6 deliverables after CD13 (aa02180; 2 so far: WK-266 e7850f7, WK-265 389f0ac + ad733b8), whichever
comes first. If WK-256b ships the gravity change first, it is in scope. Same rig (pinned export, own port in 9102-9105, real GPU,
HumanSim5g md5 8410119505ebdf83fb75c376cbddb5ca, settings.cfg / save.json backed up first). Watch, CD13's carry-forward in its order:
(1) **audio by ear** if the owner listened (list above), else logs: thwaps vs the slam, ding per second, beep; (2) **CD13-01 re-measure**:
<= 12 `countdown` per telegraph on MINEFIELD + one Mayhem Mile mine arena (Brawl), `sfx_capped` near zero; MINEFIELD by the real unlock
path if WK-114 landed; (3) **CD13-02 / WK-263** if switched on: SpawnProbe on SCRAPWORKS, Hammer and Swing / Single Swing / Wrecking Yard /
Crusher Row show no bubble that is never on screen; (4) **CD13-05**: a second 1 human + 3 CPU match on THE BOX: do the CPUs finish while
the human carries? (a repeat -> game-designer solo-partner item); (5) **the dmg2 cobalt pack** isolated in play (owed since the WK-244c
brief); (6) **THE BOX kickoff** share <= 4 s and the sameness read only if WK-249 reopens, else just log the share (CD12 5/10, CD13 5/10);
(7) **own-goal share** on THE BOX / THE BOWL (CD13 4/10 each, 8 of 11 HumanSim's); (8) real hands (Needs a human #3, stays unverified).
New for CD14: (9) WK-267 mines over goats, now that the beep is fixed; (10) WK-265 in play: cream sports tags with the P#, pause and
disconnect cards in the team pack; (11) gravity Brawl duels if WK-256 shipped (BLACK HOLE BRAWL / GRAVITY GAUNTLET waits; credited KOs
still come from the well); (12) the CD11 pause nit only if row 6 didn't close it.

## SPORTS — WK-98 deep-dive (docs/audit/2026-11-14_sports_deepdive.md) — owner ask 6: "maybe more fun than the brawl", items jump their band

> **PROTECT (WK-98 §2, do not regress):** fixed whole-court framing · 99 lives + instant respawn · stage-per-point reset · goal mouths
> above the floor (flight required) · CCD on the ball · true-entry goal detection (centre-in-rect) · the Dropshot serve rule (frozen
> above the net, served at the last scorer, alternating by stage parity on the opener) · crack-then-break tiles with "bounce on the
> breaking hit" · beach ball float (gravity 0.35, restitution 0.93, cap 1900) · the touch floor (a nudge always moves the ball) · bot
> supporter/cover logic (`SUPPORT_HOLD_FRAC`) · WK-27 colourway teams (cross-team hues ≥ 90° apart) · the 2.8 s goal-to-kickoff restart
> (**WK-CD2: currently 3.27 s game time, soft regression -> WK-124**).
> Every sports item's Accept implicitly includes "PROTECT list unchanged".
> **POST-WK-95 RE-CHECKS (WK-98 §6):** WK-98 judged the uncommitted WK-95 tree. Each consumer re-measures its own number on the current
> build first, with the WK-98 harness (`tools/out/sports/logs/human.py` + `monitor.gd`, M2 BOX 2v2 + M4 BEACH 2v2): kickoff goals < 4 s
> (31 %) -> WK-104 · near-cap touch share (24-33 %) and power-shot share (1.5 %) -> WK-109 · attacker-last-touch share (48 %) and super /
> smash rate -> WK-108 · fuel (LONG HAUL 16-20 %) -> WK-99 · Dropshot rally length (10.7 / 14.5 s) and bot aim (2.63°/tick) -> WK-CD2 (7).
> Screen on for every timing number.

### [~] WK-109 [P2][S] Power shot gets real dynamic range: split the ball cap, trim the touch floor (SP-07) — attempted: WK-109b HEAVY BALL A/B 3be8064 NOT SHIPPED - M1 11.6 % vs <10 % and bot rallies >45 s 3.9 % vs ctrl 1.1 % (real, p<0.001); M2-M6 pass; switch GB_WK109B stays OFF; DECISIONS 2026-11-22
- Area: sports (feel) · Owner: game-designer (A/B ruling) -> gameplay-programmer · Source: WK-98 SP-07 · feel-protect: A/B before shipping;
  ball constants are mode-owned (INV-6)
- **Now: DEFERRED by ruling** (Next up, on deck #11; DECISIONS 2026-11-22). Not shipped twice: WK-109 A/B b1ca88b (2026-11-16,
  docs/audit/2026-11-16_wk109_ab.md) and WK-109b HEAVY BALL (2026-11-22: M1 11.6 % vs < 10 %, bot rallies > 45 s x3.4; M2-M6 pass).
  Switches GB_WK109 / GB_WK109B stay OFF. The problem stands: super touches are only 1.3-1.5x a normal touch (cap 2400), so the
  super is not THE move in sports. A retry = a game-designer proposal rebased on the measured touch population (striker ~1000 px/s,
  ball v_in ~1400); two of the levers are PROTECTED constants -> `gottabounce-change-control`, owner call if needed (Needs a human #5).
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [ ] WK-115 [P3][M] Three geometry-first Rocketball courts: PINBALL, SKY GOALS, TWIN NETS (SP-12b)
- Area: sports | levels · Owner: level-designer + game-designer · Source: WK-98 SP-12 · **widening (new content): `scope-check` first**
- Evidence: 5 of 8 Rocketball courts are the same 2800x1600 box with the same goal_zone; only the hazard or 2 mid bumpers differ.
- Impact: court variety is shallow, but the existing courts are fine to play. Depth-first: this sits below the sports polish above
  (producer lowered CD's P2 to P3).
- Accept: each new court passes the flight-required check and the WK-107 fit check; one 2v2 bot recording per court, rally median 6-20 s.
- Status: open

## P1 — obviously amateur next to Smash / Duck Game / TowerFall

> **SYSTEMIC — identity** (C-08, C-09, R-04, R-05, R-17, D-03, D-06): colour, tag and CPU labelling are driven by slot,
> not by the goat. WK-08 lands the shared `player_color()` first; every later identity item reads it.
> **SYSTEMIC — two visual languages** (R-11, R-22, R-28, R-12): in-match panels are dark-navy dev-look; WK-34/35 own it.

### [~] WK-20b [P1][S] (conditional on WK-20a) Gate sting/escalation/hitstun at Lv0 on the pre-multiplier impulse — attempted: WON'T DO per WK-20a ruling (DECISIONS 2026-11-14): outcome-neutral
- Sources: D-18 · **OWNER-RULED**: `dmg_launch_mult` array and hitstun triad constants do NOT change; only the impulse fed to the
  sting/escalation gate and hitstun at Lv0 (pre-multiplier) may. DECISIONS entry in the same commit (ruling c).
- Area: brawl · Owner: gameplay-programmer + qa-playtester · Deps: WK-20a ruling
- Accept: graze on Lv0 -> damage_level 0, `_last_sting_applied` 0, hitstun ~0.48 s; centre hit unchanged; >= 50 % of Lv0
  non-edge smashes on victims with fuel >= 20 survived over 40 stages; lethality battery §9 re-run; rendered contact sheet of 3 recoveries.
- Status: wontfix (WK-20a ruling 2, fecb4a9): outcome-neutral. Lv0 survival is 63 vs 55 % and the sign flips between arms. Stages are not
  longer in arm B. Do not pull.

### [ ] WK-103 [P2][S] Pendulum follow-ups: Trials pendulum courses now smash; art-director grade; boost-arrow flick
- Source: WK-96 builder. Pendulums smash in ALL modes incl. Trials (course_04_pendulum_pass, swing_mines, wrecking_yard
  — untested; levels can opt out with "contact": "shove"). Peak speed 3800 -> 2650 px/s (feel unjudged). Bot normal-boost
  arrow still flicks >30 deg on 7-13% of frames (folded into WK-95 build brief). Art-director grade of the new swing
  (tools/out/rec/wk96_pendulum_after/swing_60-162_sheet.png).
- WK-CD2: the swing reads well (29 contacts -> 11 smashes on Pendulum Heights, `tools/out/rec/cd2_brawl_pendulum/sheet.png`). Cosmetic
  add for the art-director grade: the chain hangs from a cloud (no visible anchor).
- Accept: Trials pendulum courses completable (recording), art-director Ship (incl. a visible anchor).
- Status: open (on deck after re-rank #6). Check WK-128's §9 Trials sweep first: if it drives `course_04_pendulum_pass` / `swing_mines` /
  `wrecking_yard`, the completability half is covered and only the art-director grade + anchor remain.

### [ ] WK-129 [P2][S] `break_on: "super"` crates (super-only destructible) + Flight School "smash the crate" beat
- Source: WK-123. Crates break on any 900 px/s impact, so plain flight/dive breaks them. Add a super-only mode to
  DestructibleBlock and use it in lesson 2 per CD2's suggestion. Accept: recording — dive fails, super breaks it.
- Area: trials · Owner: gameplay-programmer (`DestructibleBlock`) + level-designer (`tut_02` JSON)
- Impact: teaches the super as a HIT (CD2-01's preferred fix). WK-123 already makes fly-only fail, so this is quality, not a hole.
- Status: open (on deck)

### [ ] WK-127b [P2][S] Bot stuck 1.4x after WK-127: hopping on the_ascent's top trampoline chasing targets below
- Source: WK-127 (tools/out/wk/WK-127_measure.json). Bots that used to die in the sky lid now brake and hop in place on
  the top tier. Needs a "way down past the top trampoline" route. Blocked-ascent rise is mostly the detector counting
  legit fall-arrests — consider excluding braking arrests from `_mh_blocked_ascent`. Accept: stuck <= 1.1x pre-WK-127.
- Area: brawl (bots) · Owner: gameplay-programmer · File: `InputBot.gd`
- WK-CD3 did not check the_ascent. Folded in from WK-126 (closed): in `tools/out/cd3/rec_ghost_islands/follow3.png` f520-f548 one bot
  hovers almost in place for ~1 s while its target is above it. Watch for it in the same pass.
- Status: open (on deck after re-rank #7). Lane S (`InputBot.gd`) after WK-108b.
- Re-rank #17: Next-10 #9 as a **read-only rendered re-verify** on HEAD (evidence from 2026-11-15 predates WK-164b / WK-175 / WK-189c):
  the_ascent, 4 bots, stuck/min vs the 1.1x bar + one WK-93 recording. Not reproduced -> close; reproduced -> lane B fix (brawl path).

## P2 — visible polish gaps

### [~] WK-89 [P2][S] `round_stats` may under-record kills when LIVES > 1 (instrumentation — unverified, seen once) — attempted: WON'T DO: round_stats keeps multi-life kills (WK-20a step 0)
- Area: tooling/brawl · Owner: qa-playtester (repro) -> gameplay-programmer (fix if confirmed) · Source: creative-director WK-CD1 (CD1-06)
- Evidence (unverified): Grassy Expanse, LIVES 3, 63.5 s game time, final scores 2-0-5-1, but `round_stats[0].kills` held ONE entry
  (P1's self-fall at t=1). Seen once, not root-caused.
- Impact: not player-facing today, but WK-20a, WK-25 (ScoreScreen kill list), WK-55 and WK-57 all decide from `round_stats`; any
  non-default LIVES measurement would be wrong.
- Do: the repro runs at the start of the WK-20a session (one 3-lives stage, `kills` vs `scores` deltas). Confirmed -> fix; not
  reproduced in 3 stages -> Won't do with the numbers.
- Accept: 3 LIVES-3 stages where `round_stats.kills` count equals the sum of credited + self-fall score events (eval log).
- Status: wontfix (WK-20a step 0, ruling 3, fecb4a9). `round_stats` keeps multi-life kills; CD1 read it mid-stage.

### [ ] WK-43 [P2][S] Trials co-op polish: offset spawns, "GO!" not "FIGHT!", banner backplates, longer first lesson
- Sources: R-29
- Area: trials · Owner: level-designer + ui-ux-designer · Deps: none
- Evidence: tools/out/cd_audit/39_trials_1s.png, 38_trials_circuits.png, 41_contact.png
- Accept (rendered): 2P course 1 spawns visibly apart; circuit confirm reads "GO!"; COURSE CLEAR has an outline/backplate; course 1 takes >= 4 s of flying for a human-style drive.
- WK-CD1: the Trials circuit-select footer also says "(A) FIGHT!" in the co-op mode (`tools/out/cd1/44_trials_select.png`) — front-end copy is in scope.
- The sports court select has the same "FIGHT!" footer (WK-117, WK-98 SP-16): do the footer copy for both modes in one pass.
- WK-CD2: the co-op blocking bug (CD2-02, same-column spawns + HOME goats colliding) went to WK-123 with the director's assignment, not
  here. If WK-123 parks HOME goats, the offset-spawn half here is still wanted (it is about the start, not the finish). Coordinate: WK-123
  edits the same Flight School JSON.
- Status: open

### [ ] WK-47 [P2][S] Identity-colour rim on each goat body
- Sources: R-05 (rim part), R-04 (Smash-ring alternative) — sunset arena PUFF/BILLY confusion
- Area: brawl/art · Owner: gameplay-programmer + art-director · Deps: WK-08
- Accept (rendered): sunset arena with PUFF + BILLY: rims distinguishable at gameplay zoom (art-director verdict).
- UX4-09 (re-rank #8): in sports the rim should take the TEAM colour (team variant), so the side reads from the body, not just the tag.
- Status: open

### [ ] WK-49 [P2][S] Powerup name pop on pickup + a distinct activation sound per powerup
- Sources: D-20a
- Area: brawl/audio · Owner: gameplay-programmer + sound-designer · Deps: WK-08
- Accept: each of the 7 powerups sets a distinct `last_sfx`; pickup shows "STAR!" etc. in holder colour (3 screenshots).
- Status: open

### [ ] WK-50 [P2][S] Supercharge feedback (distinct spring SFX + gold ring burst)
- Sources: D-25a
- Area: brawl · Owner: gameplay-programmer · Deps: none
- Accept: supercharged bounce emits a distinct SFX id and a visible ring (burst screenshot).
- Status: open

### [ ] WK-51 [P2][M] Super contact reads as THE hit (bigger impact burst + screen flash)
- Sources: R-31 · **OWNER-RULED**: no camera punch-in (owner camera rules); hitstop duration is a feel constant — leave it unless game-designer rules
- Area: brawl · Owner: gameplay-programmer + art-director · Deps: WK-23, WK-24
- Accept (rendered): contact sheet of 5 super hits at gameplay zoom: impact readable from a downscaled 640x360 frame (CD verdict).
- Status: open

### [ ] WK-54 [P2][S] Rotating tips + per-player legend that holds until each human has used FLY and SUPER (cap 12 s)
- Sources: D-13b, D-13c, D-25b
- Area: HUD · Owner: ui-ux-designer · Deps: WK-15, WK-29
- Accept (rendered): fresh save, 2 humans: legend persists until both used FLY + SUPER (logged) or 12 s; tips suppressed after 3 matches.
- WK-CD2 gap #2 "teach the game it now is" lists it after WK-123: once Flight School forces the super, this carries the lesson into Brawl.
- Status: open (on deck)

### [ ] WK-55 [P2][M] Post-match awards from `round_stats` (HEADBANGER, KAMIKAZE, SNIPER, …)
- Sources: D-14
- Area: menus · Owner: game-designer + gameplay-programmer · Deps: WK-35, WK-11 (awards animate after arm, never delay REMATCH)
- Accept: every finished 4-player match shows 3 award cards whose stats match `round_stats` (eval spot-check 5 matches, screenshots).
- Status: open

### [ ] WK-57 [P2][M] Arena scorecard tool (10 bot stages per arena -> stage length, credited share, self-falls, min zoom)
- Sources: D-16a, R-05 (min camera zoom per arena = the lever that feeds the owner camera rule)
- Area: tooling · Owner: qa-playtester / tooling · Deps: WK-20a/b (lethality baseline)
- Accept: `tools/out/arena_scorecard.json` covers all 94 arenas with every metric populated.
- Status: open

### [ ] WK-58 [P2][M] Arena quality tiers + cull/retune pass
- Sources: D-16b, STATUS "~55 fresh arenas want a fun pass"
- Area: brawl/levels · Owner: level-designer · Deps: WK-57
- Accept: each circuit pool keeps >= 12 arenas passing (credited share >= 45 %, median stage <= 25 s); top picks get a human-style QA drive.
- Status: open

### [ ] WK-59 [P2][M] Arena hook line + player-facing names on the StageIntroCard
- Sources: D-16c, R-27 (dev-ish names "ISLANDS VOID", "GRASSY EXPANSE")
- Area: levels/HUD · Owner: level-designer · Deps: none
- Accept: 100 % of arena JSONs have a non-empty `hook`; stage intro screenshot shows name + hook.
- Status: open

### [ ] WK-61 [P2][M] Pick a single stage inside a circuit (circuits stay as playlists)
- Sources: R-20 (stage-pick half) · run `scope-check` first (adds a flow)
- Area: menus · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-60, WK-59
- Accept (rendered): choose circuit -> STAGE grid -> pick one arena -> match loads that arena; RANDOM ROTATION still works.
- Status: open

### [ ] WK-62 [P2][S] Team Brawl spec (2v2, co-op vs CPU, friendly fire) — spec only
- Sources: D-11 · touches the smash licence -> spec with QA criteria first; `scope-check` (new system)
- Area: brawl · Owner: game-designer · Deps: WK-07
- Accept: `docs/specs/` entry with QA criteria (0 teammate smashes with FF off, stage ends when one team left, team totals).
- Status: open

### [ ] WK-63 [P2][M] Team Brawl build
- Sources: D-11
- Area: brawl/menus · Owner: gameplay-programmer · Deps: WK-62, WK-27 (team UI pattern)
- Accept: spec criteria pass in a rendered 2v2 + a 2-humans-vs-2-CPU run (eval `round_stats`).
- Status: open

### [ ] WK-64 [P2][M] Scoring rule option KO RACE / SURVIVOR / HYBRID in RULES
- Sources: D-04 (rule half) · **OWNER-RULED**: default stays KO RACE; HYBRID-as-default is only a recorded candidate
- Area: brawl · Owner: gameplay-programmer · Deps: WK-07
- Accept: SURVIVOR -> survivor with 0 KOs gets +1 (eval); KO RACE byte-identical over a 10-stage parity run.
- Status: open

### [ ] WK-84 [P2][S] READY banner polish (the flattest element at the screen's peak moment)
- Source: ui-ux-designer lobby review L5 · Area: menus/art · Owner: ui-ux-designer (+ art-director verdict) · Deps: none (font pass WK-17 first is nicer, not required)
- Do: 6 px chocolate top/bottom border, white 0.22 gloss stripe over the top 30 %, GO glyph 60 px tall (now ~40 px beside 76 px text).
  Painted ribbon art (E.11) is optional and cut this weekend (see Deferred).
- Accept (rendered 1080p): banner capture beside the review's 18b; ui-ux Ship verdict.
- Status: open

## P3 — nice-to-have

### [ ] WK-67 [P3][M] Second keyboard player (KB-R scheme, `kb2` device key)
- Sources: C-33, CC-2.2 · Owner: gameplay-programmer · Deps: WK-06
- Accept (rendered): kb and kb2 join separate lobby slots and drive separate goats (eval positions).

### [ ] WK-68 [P3][S] Hold-View score glance + trigger alternate bindings (RT boost, RB super)
- Sources: C-36 · **OWNER-RULED**: on-demand only, never a persistent combat score · Owner: gameplay-programmer · Deps: WK-35
- Accept (rendered): holding View shows the corner score overlay, release hides; RT boosts.

### [ ] WK-69 [P3][S] Per-slot FLAIR row in each lobby panel (everyone can wear unlocks)
- Sources: D-30, E.4 FLAIR row · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-06
- Accept (rendered): P2 equips GOLDEN JETSTREAM and their streak is gold in-match; Sports suppression kept.
- Status: **likely already built** (fe2a99c/f1a9fdd: per-slot FlairRow, `MatchConfig.flair_ids`, PartyMatch.gd:293). Needs a QA
  re-check against the Accept line to close — do not close on the code read.

### [ ] WK-70 [P3][S] Session tally across rematches ("TONIGHT'S CHAMPION")
- Sources: D-22 · Owner: gameplay-programmer · Deps: WK-07
- Accept: 3 rematches won by blue -> 3 trophies on blue on Victory; relaunch clears.

### [ ] WK-71 [P3][S] ITEMS switch (OFF/LOW/NORMAL/HIGH) in RULES
- Sources: D-20b · Owner: gameplay-programmer · Deps: WK-07
- Accept: ITEMS OFF -> 0 bubbles over 10 stages (eval).

### [ ] WK-72 [P3][M] Bot powerup brain v1 (detour to nearby bubbles, shield vs aimed super)
- Sources: D-20c, D-26 (part) · Owner: gameplay-programmer · Deps: WK-26 (aim signal)
- Accept: L4 bots collect >= 40 % of bubbles in all-bot matches; motion-health clean.

### [ ] WK-73 [P3][M] Match variants (MOON GRAVITY, TINY GOATS, …) as per-match Tuning overrides
- Sources: D-12 · **OWNER-RULED**: hard deny-list (hitstun triad, super impulse, fuel_per_bumper, dmg_launch_mult); `scope-check` (new system)
- Owner: game-designer + gameplay-programmer · Deps: WK-07
- Accept: MOON GRAVITY -> `Tuning.gravity == 960`, quit restores 1600; loader rejects a JSON naming `hitstun_base`.

### [ ] WK-74 [P3][S] Handicap (STURDY) + optional CROWN BOUNTY
- Sources: D-21 · scoring option, default off · Owner: gameplay-programmer · Deps: WK-07
- Accept: STURDY -> `eff_knockback_taken() == 0.90`; bounty KO adds 2 (eval).

### [ ] WK-75 [P3][M] Head-on super CLASH
- Sources: D-24 · touches the smash licence -> spec first · Owner: game-designer + gameplay-programmer · Deps: WK-20a/b
- Accept: 10/10 scripted head-on super pairs CLASH with damage_level unchanged; lethality criteria 6 a-d still pass.

### [ ] WK-76 [P3][M] Bot personalities (per-bot skill, hero playstyle bias, hero names)
- Sources: D-26 · Owner: gameplay-programmer · Deps: WK-07
- Accept: L4 beats L2 >= 70 % over 10 all-bot matches; bot tag shows hero name.

### [ ] WK-77 [P3][M] Expression overlays (DIZZY/PANIC/SMUG) x6 + pending super-aim pose x6
- Sources: D-27, STATUS "super-aim pose x6" · art generation · Owner: art pipeline + art-director · Deps: none
- Accept (rendered): frame grabs show DIZZY during hitstun on all 6 skins.

### [ ] WK-78 [P3][M] BRAWL SCHOOL trials circuit (teaches smash-to-ring-out, stomp, finishing)
- Sources: D-25c · new content -> `scope-check` · Owner: level-designer · Deps: WK-15
- WK-CD2 gap #2: "then consider a short BRAWL SCHOOL, because nothing teaches the actual Brawl win condition". The CD says "consider", after
  WK-123. It stays P3 (widening, new content, depth-first). Revisit at WK-CD3 once Flight School teaches the super.
- Accept: 4 courses complete via injected human-style input; rendered screenshots.

### [ ] WK-102 [P3][S] Perf hygiene: static `_warn_once`, diagnostics skill frame_time note, golden draw-call count
- Area: tooling · Owner: gameplay-programmer (tooling) · Source: performance-analyst docs/audit/2026-11-14_perf_wk91.md recs 5 + 6
- Evidence: `_warn_once` is per renderer instance, so every stage load prints the missing-tuft / missing-flower `push_warning` with a full
  backtrace (17x in one session). The diagnostics skill §2 says `frame_time` is the last frame's process time; Godot actually reports the
  max over ~1 s including the render/swap wait (it read 511 ms on 35 ms frames). The golden draw-call count is still 28; current arenas
  draw ~75-80.
- Impact: not player-facing. Log noise hides real errors in QA stderr; the wrong `frame_time` reading misled the WK-91 hunt.
- Accept: a 15-stage run prints each missing-decal warning at most once; skill §2 corrected; golden updated to the measured value.
- Status: open

### [ ] WK-53c [P3][S] Taunts on ScoreScreen/stage-end + bleat layered on super fire (sound-designer call)
- Source: WK-53b/WK-26 build report. PartyMatch must poll humans' taunt during stage-end/scoreboard; D-07's bleat-on-fire was
  skipped (supers are frequent; may drown the taunt). Also: wind-up keeps normal pitch through hit-stop slow-mo; "!" banner-hide
  never triggered in the recording (unproven); BAAA! stays where shouted and can overlap a fast-moving shouter.
- Files: `PartyMatch.gd` (held by WK-135 until it commits), `AudioManager.gd`, `ScoreScreen`.
- Status: open (P3). WK-CD3 could not judge audio by ear. After WK-135 (`PartyMatch.gd`).

### [~] WK-126 [P3][S] (unverified) Bots trace tight loop-de-loops around a moving target instead of overshooting and lining up again — attempted: WON'T DO per WK-CD3 §6 (reads as a close dogfight at follow zoom)
- Area: brawl (bots) · Owner: qa-playtester (re-check) -> gameplay-programmer · Source: creative-director WK-CD2 §2 Q5 (watch item)
- Evidence (unverified in motion): tight orange loops around the target on `tools/out/rec/cd2_bots_islands/traj.png`. Not yet seen at
  gameplay zoom; may read as buzzing flies, or not at all.
- Do: in the next bot recording (WK-108's or WK-CD3's), watch at --follow zoom. Build nothing unless the loops read badly at gameplay zoom.
- Accept: a --follow recording judged; either a filed fix with a loop-count metric, or Won't do with the frames.
- Status: wontfix (re-rank #7). WK-CD3 §6 judged it at follow zoom: `tools/out/cd3/rec_ghost_islands/traj.png` still shows the curls, but
  `follow3.png` f460-f510 reads as a close dogfight around a bush with supers landing, not buzzing flies. Aim stays smooth (14 windows,
  0 over the cap, 0 jumps over 15°, `aim_report.png`). The one watch (a bot hovering ~1 s under its target, f520-f548) moved to WK-127b.

---
### [ ] WK-152 [P3][S] Brawl/Trials stage start zooms in then eases out over ~15 frames (camera)
- Source: WK-148b probe: Brawl/Trials start at CAM_MAX_ZOOM 0.92 and ease to ~0.66-0.78. Sports now snaps (95d4723). BLOCKED-ish: camera
  framing is an owner-rules area (docs/feedback/owner_2026-07-10_camera_rules.md) — a start snap to the computed framing is likely
  harmless, but get a recording-based before/after and log a DECISIONS entry before changing it.
- **Re-rank #9: Next-10 #10, lane D after WK-153** (which holds `PartyMatch.gd`). It needs a before/after WK-93 recording plus a DECISIONS entry
  (owner camera rules).

## Re-rank #9 filings (WK-CD4, `docs/audit/2026-11-15_cd4_playthrough.md`)

### [~] WK-161 [P2][S] BR-135 pin breaker worsens Singularity (stuck episodes 1.46x, p = 0.002); pin bar fails there in both arms — attempted: WK-161b kept OFF after two failed tune rounds (f14c194, b8c9d85); leftover -> WK-161c
- Source: docs/audit/2026-11-15_wk135_p2_ab.md · lane B (`InputBot.gd`)
- **Now: closed into WK-161c** (open, on deck #7: third arm route_margin 30-40 + refuel-on-core, bar restated first). WK-161b chase
  routing stays OFF after two failed tune rounds (`wk161b_chase_route`; route_margin 100 was the harmful knob; docs/audit/2026-11-16_wk161b_tune.md).
  BR-135 stays ON for flat bumpers (pins 0.100 -> 0.006 per bot-stage, self-KO 15.3 -> 8.9 %). The 1.46x Singularity premise did not
  reproduce with the breaker isolated (0.99x); 84 % of pins are bots thrusting at a target THROUGH a pylon / core.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-164 [P2][S] Sports bots round 3 (from the WK-108b A/B, docs/audit/2026-11-15_wk108b_ab.md) — attempted: 2dcbe04: pre-registered A/B (docs/specs/wk164_sports_bots_r3_2026-11-21.md) shipped nothing - C (no court look-ahead) own +2.7 pts / underside x2.1, H (horizon 0.45) flat, G (turn mult 2.0) sharp turns -84 % but failed the couch CPU own-goal bar (7/143 vs 0/138); wk108b_guard_turn_mult stays 3.0 (settled for WK-205b); follow-up WK-164b
- Area: sports bots · lane B (`InputBot.gd`) · Source: docs/audit/2026-11-15_wk108b_ab.md
- **Now: done as far as it goes; the open threads moved to WK-164b (closed).** Shipped ON: K3 strike guard (2026-11-15) + K3 swerve side
  hold 0.2 s (dab9528; flips -13 %). Pre-registered A/B 2dcbe04 shipped no arm: C (no court look-ahead) own goals +2.7 pts / underside x2.1,
  H (horizon 0.45) flat, G (guard turn mult 2.0) sharp turns -84 % but failed the couch CPU own-goal bar (7/143 vs 0/138), so
  `wk108b_guard_turn_mult` stays 3.0. Known: 6 of 9 human-style CPU own goals came from `keeper_route` (K1).
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [ ] WK-168 [P3][S] WK-20d Phase A watch items (docs/audit/2026-11-16_wk20d_phaseA.md)
- **Re-rank #10:** the 1v1-duel bullet is merged into WK-169 (CD5-01 is the same tail seen from the ghost seats). CPU self-KO after WK-167:
  CD5 saw 2/11 (small n) -> re-measure in WK-169b's batch. Remaining: the claw-back ring detector fix (tooling). On deck #9.
- Claw-back detector over-counts on ring-shaped arenas (daisy_ring 21/alive-min vs 0.75-6.75 elsewhere) — fix before it decides anything.
- Long grounded 1v1 duels (70.8 s on Grassy Expanse, 66 s High Pasture earlier): check sudden-death timing for 1v1 endgames.
- CPU self-KO share 25.4 % in real matches vs 12.8 % forced loop — re-measure after WK-167 (bots now spend their last fuel).
- Level-designer note: two_hills ranks bottom-3 for void short stages but isn't R6-eligible; islands_void + stepping_bloom hold 8 of 14 sub-6 s void stages.

## Re-rank #10 filings (WK-CD5, `docs/audit/2026-11-16_cd5_playthrough.md`, + A/B follow-ups)

### [ ] WK-177 [P3][S] Draw circuits (the_foundry, mayhem_mile) can repeat an arena back-to-back across a match boundary
- Source: WK-172 sim: the_foundry played the same arena twice in a row 9 times in 3640 draws (separate code path from the CD4-01 decks).

### [ ] WK-185 [P3][S] Bumper Gauntlet opening: two bots bonk the right face of the posts 5-7x in ~0.45 s every stage start
- Source: wk175_rendered F3 (identical OFF/WR; costs ~15 fuel under WR). Bot motion-health bucket with WK-168 — spawn-route lean.

## Re-rank #11 filings (WK-CD6, `docs/audit/2026-11-16_cd6_playthrough.md`)
Evidence paths below are under `tools/out/wk/` unless stated. WK-175 FIX 1 / FIX 2 are filed inside WK-175 as WK-175c / WK-175e.

### [~] WK-188 [P2][S] (CD6-01) The golden race is decided at point-blank and the holder then wins: turn GOLD SURGE on — attempted: GOLD SURGE A/B row R2: holder-wins unchanged 90 %, tails doubled; knob stays 0.0 (2026-11-16_wk169c_goldsurge.md); next lever = holder strength (designer)
- Area: brawl (showdown) · Owner: game-designer (ruling) -> qa-playtester (headless) · Source: creative-director WK-CD6 CD6-01
- **Now: knob stays 0.0; next lever = holder strength (game-designer); KNOCKED LOOSE is the standing next idea.** GOLD SURGE A/B
  (docs/audit/2026-11-16_wk169c_goldsurge.md, row R2): holder-wins unchanged ~90 %, tails doubled. The problem stands: the golden race is
  decided at point-blank (3 of 5 grabs within 0.3 s of live) and the holder wins ~88-90 % of tails (bar 50-85 %), kills 1.1-3.7 s after
  the grab, on every showdown stage (18 % of Brawl stages). Accept if retried: holder-wins in 50-85 %, no ghost-credited KO, one WK-93 recording.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [ ] WK-161c [P3][S] Singularity chase routing, third arm: route_margin 30-40 + refuel-on-core, after the bar is restated
- Area: brawl (bots) · Owner: game-designer (bar) -> gameplay-programmer -> qa · Source: `docs/audit/2026-11-16_wk161b_tune.md` (the WK-161b
  tune re-run; WK-161b `[~]` after two failed rounds)
- Evidence: ON-tuned stuck 1.26x OFF (p 0.007); margin-only 1.33x (p 0.0007), refuel-hop stucks 42 -> 86; lean-only neutral (1.04x ON-old);
  ON-old fails obstacle-class stucks (+29-33 % vs a -50 % bar) and median stage (33.0 s outside OFF's CI). Recording
  `tools/out/rec/WK-161b_tune_ONold/` f511-590: a routed bot low on fuel hops on the core top.
- Impact: one arena (Singularity) stalls more than others; no CD pass has flagged it. Hence P3.
- Do: (1) the game-designer restates "obstacle-class stucks -50 %" (routed bots have a blocked target line by definition) as e.g. routed stucks
  per route-second, or drops it; (2) then one arm `wk161b_route_margin` 30-40 with lean 0.25, plus a refuel-on-core fix if cheap.
- Accept: the restated bars with an OFF-repeat control, and the WK-93 Singularity recording looked at; or Won't do with the numbers.
- Status: open (on deck #11). Not pullable until (1) is in DECISIONS.

### [~] WK-198 [P3][S] Dropshot net reads as a thin chain-link post, not the chunky white volleyball net on the court cards — attempted: two tuning passes; chunkier v2 still blind-reads 'lattice tower' at 480 px, beach mesh weak; WIP docs/wip/WK-198_wip_2026-11-20.patch -> WK-198b
- Area: art / sports · Owner: art pipeline + art-director · Source: docs/audit/2026-11-20_wk66d_art_grade.md (belongs to WK-66a's net art)
- Evidence: every `tools/out/wk/WK-66d_*` still vs the WK-65 Dropshot court cards.
- Do: re-art the net body to the card's chunky white tape + mesh, same collider.
- Accept: 1080p stills on all 3 courts; blind read "volleyball net"; art-director Ship.

## Re-rank #12 filings (WK-CD7, `docs/audit/2026-11-20_cd7_playthrough.md`)
CD7 played the 8b8c055 tree on a real GPU, with WK-189 forced off. It did **not** judge WK-189c, WK-191 (SD showdown ON) or WK-196, which
landed mid-session, so those watches carry to WK-CD8. Evidence paths are under `tools/out/wk/` unless stated. "§" = the audit's section.

### [~] WK-201 [P2][S+S] (CD7-01) Rocketball THE BOWL: a third of goals drop in as the kickoff gates lift — attempted: 201b B2 (lift on first touch, 0.75 s fallback) failed prereg bars: F pooled 3.8->1.7 % (<=1 % on 2/9 blocks), lift median 0.60 s, fallback 43 %; carried free goals 21/23->0 but fallback re-creates loose-ball goals. Built OFF (5a64eef), spec §8 (46168f7) -> WK-201c design
- Area: sports (rules) · Source: WK-CD7 CD7-01 (THE BOWL: 4 of 11 goals 0.1-0.56 s after the 3.5 s gate open)
- **Now: superseded by the owner ruling of 2026-11-22: kickoff gates are removed (`sports_kickoff_rule` 0), so gate-drop goals no longer
  exist.** 201a measured every court; 201b B2 (lift on first touch, 0.75 s fallback) failed its pre-registered bars and is built OFF
  (5a64eef, `Tuning.sports_gate_open_mode`); WK-201c (HIT TO OPEN) was cancelled by the same ruling. Kickoff variety lives in WK-249 (deferred).
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [ ] WK-207 [P3][M] (CD7-07) Two art seams: steel movers in the toy meadow, beach sand tiles under the dome
- Area: art · Owner: art-director -> art pipeline -> level-designer (wire) · Source: WK-CD7 CD7-07
- Evidence: MEADOW CAROUSEL's mover is a dark steel slab on a thin grey rail across a sunny meadow (`WK-CD7_m1_c006_L0.png`, the rail in
  `WK-CD7_22_quit_tap.png`); STATUS 2026-07-19 already lists "meadow_bloom" art for carousel/windmill/hay as optional. Dropshot floor tiles
  are the same cream sand slabs on CORAL COVE and THE DOME (`WK-CD7_33_reef_kickoff.png`, `WK-CD7_38_dome_kickoff.png`).
- Split: **207a [S]** grass-and-wood skin for the meadow movers. **207b [S]** per-court tile skins (boardwalk for the reef, padded
  sports-floor for the dome), crack states kept readable (WK-66's accept).
- Accept: 1080p stills at play zoom; tiles still read as crackable; art-director Ship.
- Status: open. On deck #8.

### [~] WK-218 [P2][S] THE BOX: CPU bots get stuck ~2x as often as on other Rocketball courts (stuck ~16/CPU-min, underside bounces 20-23 vs ~7-8 / 2-9) — attempted: 2dcbe04: accept unreachable in lane B by construction (BOX 2.2x stuck / 8.6x underside on every arm; excess = mid-height blocks + ceiling + post bars in a small bumper court, not a brain path); follow-up WK-218b (court data)
- Area: sports bots · Owner: gameplay-programmer (lane B, InputBot.gd) · Source: WK-201a fresh batch (docs/specs/wk201_kickoff_goals_2026-11-20.md §7, 74df735)
- Evidence: tools/out/wk/wk201a/summary.json (motion-health per court). BOX couch rally median 6.2 s (below the 8-20 s band). Not a gate issue.
- Do: WK-93 recording of a BOX bot match, find the stuck geometry (ceiling? goal mouth?), fix route/court data; fold into WK-164 if it is the same brain issue.
- Accept: BOX stuck + underside-bounce rates within 1.5x of the other courts' median on the same rig; recording viewed.
- Status: in-progress (re-rank #13), bundled with WK-164's headless A/B, lane B.

### [~] WK-205b [P3][S] Dropshot teaches + plays "invade": copy, CPU chaser crosses (K5 lifted for the ball-nearest CPU), enemy-half share in round_stats — attempted: WK-205b A/B 8b03a1a NOT SHIPPED - B2 CPU follow gap 17-29 pts (> 15) + G1 underside x1.55-1.66 on all courts; B1/B3/B4/B5/G3 pass; follow-up WK-205c
- Source: docs/specs/wk205_dropshot_halves_2026-11-20.md (DECISIONS 2026-11-21) · lane B
- **Now: brain change NOT SHIPPED; copy SHIPPED; follow-up WK-205c (deferred).** A/B 8b03a1a (2026-11-22, 78/78 runs): B2 CPU follow gap
  17-29 pts (> 15) and G1 underside x1.55-1.66 failed on all 3 courts; B1 / B3 / B4 / B5 / G3 passed. `Tuning.wk205_chaser_crosses` stays
  false. Copy (ux SHIP 5c0fb55): tip "SMASH IT INTO THEIR FLOOR · DON'T LET IT DROP · FIRST TO %d", card "Smash it into their floor. Don't
  let it drop.", SUNSET BEACH blurb "The classic net court. Hop the net, smash their floor." Owed: a court-select still with the new blurb.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-201c [P3][S design] Kickoff free goals: redesign after B2's fail (no fallback lift on an untouched ball) — attempted: 09cd1fb HTF A/B NOT SHIPPED: P1 bot F 0.53 % (2/376) vs 0.49 % line + 2 per-block guardrails outside noise; couch F 0/328, all P2/P3 + pooled guardrails pass; designer call (spec 9.13.1) — attempted: confirmatory b54217d: NOT SHIPPED - P1 passes (bot 3/842 upper 1.04 %, couch 0/446) but P2c 2 lifts > 8 s (doorstep dead balls, WK-230) + G2 HAMMER bot block; spec 9.13.2 — attempted: CANCELLED by owner ruling 2026-11-22: kickoff gates removed (sports_kickoff_rule 0); instant kickoff goals are wanted, not a defect
- Source: docs/specs/wk201_kickoff_goals_2026-11-20.md §8-9
- **Now: CANCELLED by owner ruling 2026-11-22: kickoff gates removed (`sports_kickoff_rule` 0); instant kickoff goals are wanted, not a
  defect.** Before that, two HIT TO OPEN A/Bs were not shipped (09cd1fb: bot F 0.53 % vs 0.49 % line; confirmatory b54217d: P2c dead-ball
  lifts > 8 s, the WK-230 problem). Kickoff variety now lives in WK-249 (deferred). CD9 lesson kept: tally FREE goals (lift with no goat
  cause), not "goals within 1 s of the gates" (floored by normal scoring).
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

## Re-rank #13 filings (WK-CD8, `docs/audit/2026-11-21_cd8_playthrough.md`)
CD8 played 88509f9 on a real GPU (1280x720 window, so stills are 2/3 of design scale), HumanSim5g unchanged. Evidence paths are under
`tools/out/wk/` unless stated. CD8-05 / 06 / 08 / 11 and CD8-10's lobby half are folded into existing items (WK-201c, WK-206, WK-210, WK-225).

### [~] WK-230 [P2][S] Rocketball L3 bots leave a dead ball untouched for 6-34 s (under the serve point / high on the court) — attempted: A/B NOT SHIPPED (spec 6.1): P1 3/1,050 vs <= 2, P2 stretches > 8 s 0.55x vs <= 0.3x; all guardrails pass; slot balls 7->1 but floor balls only -36 %; switch stays OFF
- Area: sports bots · Owner: gameplay-programmer · Source: WK-201c Phase 0 (c8ed32e): 12 of 1,622 bot kickoffs untouched > 8 s (max 33.75 s)
- **Now: follow-up WK-230b (open, Next up #6).** A/B 2026-11-21 NOT SHIPPED (168/168 runs): P1 3 / 1,050 vs <= 2, P2 stretches > 8 s 0.55x
  vs <= 0.3x; all guardrails pass; longest wait 82.5 -> 11.1 s, carom-top slot balls 7 -> 1 but floor balls only -36 %. Switch OFF
  (code ef660fc, spec ccbc952). Diagnosis: the WK-108 line-up orbit (300 px) never enters the 240 px drive-through test and its strike
  point sits inside the 166 px clearance, so a resting ball is touched only by overshoot.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-226b [P3][S] Golden fallback can drop at a far spawner (~2,000-2,900 px from both goats, one goat off-screen); SHOWDOWN! banner hides a top-edge goat — attempted: A/B FAIL on WK-226 bars B1b/G5 (plain WK-226 misses them too on seeds 71-75); 226b's FF 0/249 + sweep 0 PASS; wk226b_on stays false, banner dodge on
- Area: brawl (showdown) · Owner: gameplay-programmer · Source: WK-226 (9e58de1)
- **Now: `wk226b_on` stays false; the banner dodge half SHIPPED (default on).** Deferred with the golden filter (on deck #11); a retry needs
  a fair-fallback design first, which is now **WK-276** (Next up #3). 226b's own bars passed (far-fallback 0/249 vs 11/249; hazard-sweep
  drops 0) but WK-226's B1b / G5 missed (plain WK-226 misses them too); the 2026-11-21 replication confirmed WK-226 (25.4 -> 12.2 % of races
  decided) while the hazard-sweep filter alone failed C <= B + 3 pts. Sightings since (CD9, CD10, CD12): `synth_far` / `synth_gap`
  fallbacks land lopsided (one goat ~10x closer), and some drops sit inside a hazard sweep.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-218b [P2][S] THE BOX motion excess is court data: mid-height blocks + ceiling + post bars in a small bumper court — attempted: A/B 5841427: B fails I1 0.913x, R fails I1/I3/I4b + hum goals; post-end underside ate block gain; no ship (DECISIONS 2026-11-22)
- Area: level design (`levels/sports/the_box.json`) · Owner: level-designer + game-designer · Source: WK-218 [~] (2dcbe04)
- **Now: DEFERRED by ruling (on deck #11); A/B 5841427 no ship (DECISIONS 2026-11-22):** arm B fails I1 0.913x, arm R fails I1 / I3 / I4b
  + human goals; post-end underside ate the block gain. The problem stands: THE BOX underside per CPU-min by surface vs CENTER PITCH is
  blocks 8.4 vs 3.3, ceiling 6.9 vs 1.6, post bars 5.5 vs 1.5; bot arms leave BOX at 1.9-2.4x stuck / 8.4-9.6x underside of the other
  courts (bumpers relaunch goats at 1400-2200 px/s). CD9's full BOX couch match did not flag it.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

## Re-rank #14 filings (WK-CD9, `docs/audit/2026-11-21_cd9_playthrough.md`)
CD9 played 148592f (a `git archive` export) on a real GPU on port 9103 (1280x720 window, so stills are 2/3 of design scale), HumanSim5g
unchanged (md5 8410119505ebdf83fb75c376cbddb5ca). Evidence paths are under `tools/out/wk/` unless stated. CD9-02 / 03 / 04 / 05 are folded
into existing items (WK-206, WK-226b, WK-175, WK-186 / WK-223b).

- Spec ready 5baa335 (docs/specs/wk218b_box_geometry_2026-11-21.md, arm R primary / B fallback); bars re-ruled pre-data (DECISIONS
  2026-11-21). Headless after WK-201c + WK-109b (62 jobs, scratch court files in the archived build).
- WK-236 note (2026-11-21): the batch stuck counter has no kickoff hold, because the ~4.8 / CPU-min came from MatchRecorder
  COUNTDOWN and goal-freeze edges. I2's OFF is BOX total stuck, **16.03** (A0 16.97, A0r 15.34), not ~12.2. W1 is unchanged at 1.92x.
  Pass lines are unchanged and the director rules (spec §6.2 note).
- Status (2026-11-22, gameplay-programmer): **pre-data check STOPPED the batch (spec §6.5); no batch data.** Build f854568 (no gates),
  B / R scratch courts, harness, smoke 6/6 (0 errors, md5 + kickoff positions + 2 mouths OK) and 62 jobs are ready in
  tools/out/wk/WK-218b_data. Two frozen guardrails fail a no-effect arm more than 25 % of the time at the planned n: the hum CPU own-goal
  Wilson form (0.47 / 0.37) and the bot rally-median lower edge (0.31). G1 / F are undefined with no gate open; port proposed in §6.5 (b).
  The ship bars are fine (R 0.00, B 0.32 at its own prediction). The candidate restatement is in §6.5. The director rules, then the 62
  jobs run.
- Status (2026-11-22 evening): **A/B DONE, NO SHIP by the frozen rule (spec §7)**: 110/110 runs, 0 errors, n 16 per arm per seat (§6.6, seeds
  161-176, build 65e1858). B: I1 FAIL (underside 0.913x vs <= 0.85; block term 0.658x passes I3), every guardrail passes. R: I1 0.879x,
  I3 0.791x and I4b 0.963x FAIL, I4a ceiling 0.68x passes, and hum goals/min -12.6 % FAILS its guardrail (-10 %). The post-bar underside
  rose +28 % (B) / +15 % (R) and ate the block gain. the_box.json is unchanged; the director rules. Data tools/out/wk/WK-218b_data/raw +
  stats_output.txt. Rendered stills per arm are still owed (waiting for a port).
### [~] WK-233 [P3][S call] (CD9-06) Rocketball court cards promise looks the courts don't have in play — 233a DONE: wired c573fcc, AD final Ship x4 67ad379; 233b (HAMMER YARD/SCRAPHEAP/MINEFIELD/CRUSHER, P4) remains
- Area: art (sports) · Owner: art-director (call) -> art pipeline / level-designer · Source: WK-CD9 CD9-06
- **Now: 233a DONE; 233b open (P3/M, art lane, on deck #3).** 233a: per-court paintings (sunny stadium for CENTER + LONG HAUL, a sunset edit
  for THE BOWL, a cardboard-box hall for THE BOX), wired c573fcc, AD final Ship 67ad379, CD10 PASS in play. 233b per the art call 19b00f2
  (docs/audit/2026-11-21_wk232b_wk233_art.md): HAMMER YARD + SCRAPHEAP dusk scrapyard, MINEFIELD, THE CRUSHER, same WK-66d pipeline; tinting
  the night stadium or repainting cards to night is rejected. **Re-scope at re-rank #18:** HAMMER YARD and SCRAPHEAP left the sports court
  list on 2026-12-07 (WK-112, b4a1a63), so 233b may be MINEFIELD + THE CRUSHER only.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [ ] WK-237 [P3][S] Bots: the ceiling target limit is measured from the level bounds, not the ceiling (sits at or inside the ceiling)
- Area: bots (InputBot) · Owner: gameplay-programmer · Source: WK-218b spec (5baa335) follow-up 1. Lane B.
- Do: clamp bot vertical targets to (ceiling surface + margin), not bounds; A/B with the WK-164b rig (motion bars).
- Status: open. On deck (after WK-205b's batch, lane B).

### [ ] WK-238 [P3][S] Bots: sports keepers park inside the goal mouth (counts as stuck, blocks their own clears)
- Area: bots (InputBot keeper role) · Owner: gameplay-programmer · Source: WK-218b spec (5baa335) follow-up 2. Lane B; pair with WK-230.
- Status: open. On deck.

### [ ] AUD-5 [P3][S] SFX batch 2 (ElevenLabs): round-over sting, hard-onset KO take, sudden-death / match-point sting, then the audit's MISSING list
- Owner: sound-designer -> pipeline operator · Source: AUD-3 rulings (1)(5), audit 5998921 MISSING list. Credit cap per batch, report.

## Re-rank #15 filings (WK-CD10, `docs/audit/2026-11-21_cd10_playthrough.md`)
CD10 played 63eb647 (a `git archive` export) on a real GPU on port 9103 (1280x720 window), HumanSim5g unchanged (md5 8410119505ebdf83fb75c376cbddb5ca).
Evidence paths are under `tools/out/wk/` unless stated; data `tools/out/wk/CD10_data/`, recordings `tools/out/rec/CD10_*`. Director rulings:
DECISIONS 2026-11-21 "CD10 RULINGS" (e733392). CD10-03 / 04 / 05 / 06 / 07 are folded into existing items (WK-206, WK-226b, WK-175, AUD-6).

### [ ] WK-230b [P2][S] Sports CPUs strike a settled ball (fixes the approach orbit that never closes); WK-230 fetch kept as backstop
- Owner: gameplay-programmer · Spec: docs/specs/wk230_dead_ball_fetch_2026-11-21.md §7 (5ee858a; bars frozen: P1/P2 keep WK-230's lines;
  new G9 ball-pinned guard; fantasy-fit rig gate F0-F5 before any batch; 0a offline sort + 0b 24-run pilot + build screen shape the build only).
- Queue: headless after WK-201c v3 (already running; its rate bar is unaffected), before WK-109b. Build + rig gate on the next free rendered port.
- Status (re-rank #17): **§7.14 RULED 53ab08b** (DECISIONS 2026-12-06): one FINAL capped round: §7.13.4 re-baseline (headless #3,
  after the WK-263 A/B; pinned HEAD; both arms name GB_WK244C / GB_WK244D) -> rendered R0-R7 "no snap at 3 s" -> fresh screen.
  Pre-committed: any R fail, screen miss or A/B fail = DEFER. Producer: if HEAD's OFF floor-stretch rate is already under 0.0430 per
  kickoff (WK-249 never shipped, so the kickoff is unchanged), close as not needed. Neither CD12 nor CD13 flagged dead balls. Next-10 #8.
- Status (A/B PREPARED, 2026-11-22): **F gate waived for the A/B only (DECISIONS 0e1e6ce; F1 recorded as failed; ship also needs a CD felt pass on a WK-93 recording). Pre-data §7.11 committed 2aadc55: bars re-checked for rule 0 (every line vs this batch's OFF, T 3.5 -> 0, E rule = 0; null-arm chance-fail G1-G8 <= 0.077, family 0.11; P1 / P2 reachable). Build tools/out/wk/WK-230b_data/build/proj = b113dee (tree of 2aadc55, brain 7d42918), recorder checked rendered (rectest2). Jobs: harness/jobs_pilot.txt (24, ~25 min) -> jobs_screen.txt (24, ~25 min, go / no-go) -> jobs_ab.txt (288, ~4 h 50 min); order + commands in harness/RUN_ORDER.txt. NOT RUN: queued by the orchestrator behind WK-218b / WK-226c.**
- Status (v2 re-gate, 2026-11-22): **class A / C fixes 7d42918 (low-fuel claimer flies its refuel bounce; a claimer already diving at the ball in-cone and inside one reaction tick commits it as the pounce); FRESH F gate (seeds 2311-2314) FAILED F1 by-pounce again 13 / 20 (scaled line 15); F2-F4, F6-F8 pass; F5 partial.** Class A gone, C converted once, B 2, NEW class D 5/7: non-claimers WITH fuel (keepers / covers in the danger-recovery reflex or keeper routes, 4 on THE BOX) fly through the claimed ball. Ball-alone 0.6-1.0 s = claimer distance (not A/C; noted). No screen / pilot / A/B. Next: designer call on D (non-claimers keep WK-108 clearance from a claimed ball, or an F1 restatement). Spec §7.10, data tools/out/wk/WK-230b2_F2.
- Status (v2, 2026-11-22): **perch-and-pounce (spec §7.8) built OFF in 4e1677e (on 7f3ba42, gates removed); F gate (§7.8.3, 24 placements, port 9103) FAILED on F1 by-pounce 12 / 18 (scaled line 13); F1 timing (median 0.80 s, max 1.47 s), F2, F3 18/18, F3b 0, F4 0, F6 14/14, F7 0, F8 17/18 pass; F5 partial (the pounce reads as the hawk and the mirrored showdown; the ball rests alone 0.6-1.0 s while claimers fly in; 1/3 of restarts are skids / ballistic goats).** Failure classes: A claimer's own low-fuel refuel dive slides into the ball (2), B 0-fuel ballistic non-claimers (3, post-super), C momentum at the claim (1). No build screen / pilot / A/B / build copy. Next = builder fix for A (+ C) and a designer ruling on B, then re-gate. Spec §7.9; data tools/out/wk/WK-230b2_F.
- Status (v1): **built OFF (206742a + f75a1b2), fantasy-fit gate FAILED (F3 3/18, F4 29 ticks, F5: hover + 1.5 s fetch snap) -> back to game-designer; no batch.** The strike seldom fires (0 of 18 placements touched by a striker): WK-108b orbit has no speed control (1,300-2,500 px/s), the 70 deg cone vs a floor ball's rising goal line admits only <= ~45 deg elevation, and the WK-230 fetch takes every chaser at 1.5 s (0.75 s strike window). Phase 0a: never-armed 3/23 floor D8 (13 %), 18 ambiguous. Pilot / screen / A/B jobs + build prepared (tools/out/wk/WK-230b_data). Details spec §7.7.

### [~] WK-245 [P2][M] Name tags v2: tags never flip; overlap fades, not moves (spec docs/specs/name_tags_v2_2026-11-21.md, 54aa8b9) — attempted: built behind a switch (13e5f6b, OFF values frozen a59a421), NOT shipped: no flips / M2 0 / M10 0 hold, but readable tag-over-goat (M4), tag-on-tag (M7) and association (M8) fail in every mode, primary and lift fallback both; back to ui-ux with the data (spec 8.4); blind-test material in tools/out/wk/WK-245_blind — attempted: WK-245 v3 pinned flags 73c433e NOT SHIPPED - HEADER + OVERLAY fail binding guards (M1 moves/s, M4 flag-on-goat, M7 flag-on-flag, M9); blind sets not run; default tags stay; re-think after WK-244c rims are ruled
- Owner: gameplay-programmer (build) -> ui-ux (grade) · Source: WK-186b same-seed check (0e0c341, 2f763c8); DECISIONS RE-RANK #15 item 6
- **Now: DEFERRED by ruling (on deck #11).** DECISIONS: "WK-245 closes as tried; any further tag work is a ui-ux re-think AFTER WK-244c
  (team rims) is ruled". The rims have since shipped (kit 3, 5bada6f) and CD13 rated the sports team read SHIP; no re-think is filed.
  Default build = the old tag stack (`Tuning.tag_v2_on` false, `tag_v3_mode` 0).
- Learned: v2 (13e5f6b) fixed the motion (tags never flip, no reversal under 6 frames, team caps always on the right side) but a
  head-locked tag sits on a goat 8-20x more often, so tag-over-goat, tag-on-tag and association bars failed in every mode (the lift
  fallback was worse). v3 pinned flags (73c433e): HEADER is busier than the old stack, OVERLAY is calm in Brawl only; guards fail for both,
  blind sets never run. Two unfixed v3 bugs if it is ever revived: the speed cap is per-second x dt (a hit-stop frame moves a flag 1.2 h;
  cap per frame) and the own-core clamp picks its side from the target (latch it).
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-205c [P3][S] Dropshot invade v2: CPU chaser follows through on the enemy half (B2) + supporter fly-home route without underside bounces (G1) — attempted: pilot 2 6624b2a: B2 gap 19.4 vs <= 10 (second miss); S1 fixes its own bucket; DEFERRED until a fuel-fair B2 reference is frozen pre-data (DECISIONS 2026-12-06)
- Owner: game-designer (spec) -> gameplay-programmer -> headless A/B · Source: WK-205b NOT SHIPPED (8b03a1a)
- **Now: DEFERRED (DECISIONS 2026-12-06) until a fuel-fair B2 reference is frozen pre-data.** Built ed3fb3e behind `wk205_chaser_crosses`
  (spec docs/specs/wk205c_dropshot_invade_v2_2026-11-22.md); pilot 2 6624b2a missed B2 a second time (gap 19.4 vs <= 10); S1 fixes its own
  bucket. Recordings showed fly-home over the net top and no K5-signature undersides; the supporter spends ~45 % of 'front' frames in
  recover / refuel.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-249 [P2][S design] CD11-02: instant kickoffs on THE BOX are the same mirrored race every time (64 % of points within 4 s; first touch always 1.07-1.33 s; 4/6 own goals in the scramble) — attempted: v2 THE WALL rendered recheck failed W4/W5 (c9ba508); designer DEFER - switch OFF; reopens on a CD/owner sameness flag + CPU sports-defence rework + human kick settled (spec §v2 recheck designer call)
- Owner: game-designer · Source: WK-CD11. Frame: make instant kickoffs GREAT (owner ruled the gate a mistake, 7f3ba42) - vary the start (rotating diagonal
  kickoff spots, ball drop with random drift, higher meeting point), give the keeper a real counter to the straight shot. Never a gate. Status: open.

### [ ] WK-249b [P3][S design] THE KICK readability: a striker-only countdown cue (team ring / pulse + idle 'rev'), drop the decoy orange halo on non-kickers, tint the ball band in the kicking team's colour on '1', clearer LOW spot
- Owner: game-designer -> ui-ux-designer -> gameplay-programmer · Source: CD F1 34da1d0 (blind read 8/8 but 'I knew the question'; LOW reads as ordinary positioning; a
  halo behind kickers AND non-kickers looks like a marker and means nothing). LOW change must be checked against the K3 gift bar. No camera changes. After the WK-249 A/B. Status: open, **BLOCKED with WK-249**
  (DEFERRED f110e89; re-rank #17): pullable only if WK-249 reopens and ships.

### [~] WK-256 [P3][S] NOT SHIPPED 2026-12-07 (WK-256b: P1/P4/GR5 fail; escape model misses the air brake) -> WK-256c designer re-diagnosis (DECISIONS) - (WK-206 (b), CD8-08) MAYHEM human waits outside WK-190's gate: the three gravity arenas run 18 s duels
- Area: brawl (pacing / level) · Owner: game-designer -> level-designer · Source: WK-206 (b), (e)
- Problem: MAYHEM two-alive waits on the gravity arenas (BLACK HOLE BRAWL tail median 18.6 s, GRAVITY GAUNTLET, MOON PIT) put MAYHEM outside
  WK-190's gate (> 15 s 8.9 % vs 5 %). No timer may end a stage (WK-190).
- **Now (DECISIONS 2026-12-07): WK-256b NOT SHIPPED -> WK-256c re-diagnosis -> WK-256d drift in the local-gravity frame, built OFF b5dd0c8
  (hangs OFF 30/66 -> ON 0) -> WK-256d-b batch: NOT SHIPPED YET, HOLD** (P1 pass, P2 fail by ratio, guardrails pass, GR4d fail as written;
  results tools/out/wk/WK-256d_data/RESULTS.md). **Resume path = Next up #1:** WK-278 CPU stall fix -> fresh-seed GR4d recheck + GR7 + GR8
  -> R3 (ship ON as a defect fix) or back to the designer; then the WK-270 A/B.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [~] WK-257 [P3][S] DEFERRED 2026-12-07 to the WK-190 gate review (M1-M3: format-normal, no lever) - was REOPENED 2026-12-07 (falsifier failed on fresh seeds: p90 14.4, 9.4 % > 15 s; pre-set GRASSY EXPANSE lever off-target) -> designer re-diagnosis - (WK-206 (b), CD8-08) MEADOW MILE human waits: > 15 s share 6.2 % (gate 5 %)
- Area: brawl (pacing) · Owner: game-designer · Source: WK-206 (b): MEADOW MILE > 15 s share 6.2 % vs the 5 % gate (GRASSY EXPANSE 5/15,
  HIGH PASTURE 3/16; HIGH WIRE also 6.1 %)
- **Now: DEFERRED 2026-12-07 to the WK-190 gate review** (M1-M3: format-normal, no single lever; the fresh-seed falsifier failed at p90 14.4,
  9.4 % > 15 s, and the pre-set GRASSY EXPANSE side-blast lever was off-target). Not pullable until that review.
  Full history (attempts, A/B tables, re-rank notes): `docs/archive/BACKLOG_closed.md`, "Attempted-item histories".

### [ ] WK-259 [P3][S] Owner listen: the 'first blood' announcer voice (awYeah.mp3) plays on the same frame as the first KO; 'two left' (combo_preBreak) also at KO time
- Owner: sound-designer after the owner's listen (Needs a human #2) · Source: 8606191 report. The owner asked for 'just an explosion' on a death; these voice/stinger layers ride the KO. Remove or move off the KO frame only on the owner's word. Status: open (owner).

### [ ] WK-263 [P2][M] Powerup director picks spawners uniformly at random, so on wide 3-4P arenas a share of bubbles appear off-frame (CD12-01 rule); an on-screen-only (or in-view-weighted) pick would also let far islands hold a prize again
- Owner: game-designer -> gameplay-programmer · Source: WK-253 f22621f (Moving Yard / Foundry far islands 6-36 % on screen in 3P/4P; a prize there would pull play over but would spawn off-frame ~1/4 of the time). Note golden drops already use an in-view rule (WK-226). Status: open.
- Re-rank #17: **raised P3 -> P2 and re-sized S -> M** (CD13-02: Hammer and Swing / Single Swing spawners on screen 2-6 %, bubbles born
  off-screen and never seen, 2 / 15 in 11 SCRAPWORKS stages, one unseen bubble holds half the supply; `tools/out/cd13/data/sc_spawn.json`;
  CD13 calls it the next player-visible gain). Built OFF b0ca150; Step 0 31e2d71 / DECISIONS 2026-12-07; PREREG_263.json frozen (196
  jobs). Next-10 #2: headless A/B after WK-256b -> CD13's SpawnProbe table as the rendered gate -> flip. No new level moves.

### [ ] WK-264 [P3][S] Kit 3 frame-pacing watch at 120 Hz: C5 passed on GPU render median with 0.009-0.049 ms to spare; under vsync the
wall-clock interval read +0.44/+0.55 ms (noisy, not binding) - uncapped p95 frames sit ~8.0-8.2 ms, right at the 8.33 ms refresh
- Owner: performance-analyst · Source: DECISIONS 2026-12-07 WK-244c C5 RULED. Next quiet soak: count missed-refresh frames (> 8.6 ms) kit on vs
  kit off (in-situ toggle). Bar set now: kit-on missed share <= kit-off + 2 pp; a miss -> pre-set fallback (rim 3.5->2.5 px / keyline 1.5->1.0) + re-measure. Status: open.
- Re-rank #17: **merged in WK-262's owed 20-min quiet fps run** (Soak #4 fps not assessable under host load; same root: no quiet machine).
  One quiet window (no other Godot, no batch) covers both. Next-10 #7: between WK-256b and WK-263, or after WK-263.

## Re-rank #17 filings (WK-CD12 `docs/audit/2026-12-06_cd12_playthrough.md`, WK-CD13 `docs/audit/2026-12-07_cd13_playthrough.md`)

### [ ] WK-269 [P3][S audio] (Soak #5: worse, +1.89 dBFS Rocketball / +1.91 Dropshot; master limiter held at -1.95, no output clip) NEW sfx set: a power shot (ball_power + ball body) pushed the SFX bus to +0.9 dBFS; re-check the NEW-set ball_power offsets (+4..+6 dB)
- Owner: sound-designer · Source: WK-266b 0a1a623 report. Status: open.

### [ ] WK-270 [P3][S] DEFECT CONFIRMED (bumper floors pay 30.8-41.4/s at rest > 28.6 drain; build wr_bumper_floor_rearm + A/B, verify incl. MOON PIT top sandwich) - Gravity-well cores are refuel perches: a 0-fuel goat resting on a trampoline OR bumper core refuels to 100 in ~2-6 s (BLACK HOLE BRAWL, shipped GRAVITY GAUNTLET, MOON PIT)
- Owner: game-designer (is this a Pillar 2 defect or intended orbit play? refund_rearm_min_px doesn't stop it) · Source: WK-256b T-POGO, tools/out/wk/WK-256_data/checks/summary.txt. Status: open.

### [ ] WK-274 [P3][M design] Redesign HAMMER YARD (and optionally THE SCRAPHEAP) to return to the sports list: R2 (swing-only lethal hammer, 590b4f9) fixed lethality (9.7 KO/min, dead 4.0 %) but missed rally bars B4/B5/B6 narrowly (median point 7.45 s, rival credit 27.3 %, 1 short point after a KO)
- Owner: game-designer -> level-designer · Source: tools/out/wk/WK-112/R2_RESULTS.md, recording tools/out/rec/WK-112_R2_hammeryard. Not pulled without owner feedback or a CD flag that sports needs more courts. AD look call on the parked-state tint pending. Status: open.

### [ ] WK-275b [P3][S art] SINGULARITY's bumper core has no rim sprite yet (core_rim_bumper.png, grey per the WK-275 brief §4.3); keeps today's draw until then
- Owner: art operator -> gameplay-programmer (lookup already exists) · Source: WK-275 AD grade. Status: open.

### [ ] WK-276 [P2][S design] MEASURED 2026-12-07: 12.8 % of golden-drop picks at HEAD land inside a hazard's full swing (37 arenas, 37,174 picks; pendulum arenas 33-51 %; debris paths another ~5 %); the whole-swing filter was ruled NOT SHIPPED twice (lopsided fallback, +6.5 pts decided) -> needs a fair-fallback design (best clear generated point within a gap tolerance / hold / level fixes on 6 pendulum arenas / debris check), then an A/B - Golden drops can land inside a hazard sweep: synthetic gap points between finalists on either side of a hammer pass the shipped WK-226 check (current hammer position only); WK-226b's whole-sweep check never shipped (wk226b_on false). 5/5 bad drops in WK-263's batch were on foundry_smelter
- Owner: gameplay-programmer (measure at HEAD first: rate of golden drops inside any hazard's sweep across brawl arenas) · Source: WK-263 v2 spec V-section, tools/out/wk/WK-263_data/analysis/an263_diag.txt. Status: open.

### [ ] WK-277 [P3][S] Sports: when two teammates stack, one player tag covers the other (seen once in ~30 Soak #5 stills)
- Owner: ui-ux-designer (call) -> gameplay-programmer · Source: docs/audit/2026-12-07_soak5.md N1. Status: open.

### [ ] WK-278 [P2][S] CPU freezes mid-air for 0.8-2 s when diving at a gravity core on near-empty fuel (boosting on ~1.7 fuel at exactly zero velocity ~118 px off the surface); ~1 episode per 60-120 CPU-stages on the wells, both drift arms; no deterministic repro
- Owner: gameplay-programmer (InputBot boost/fuel logic near gravity cores) · Source: WK-256d-b RESULTS.md GR4d diagnosis (tools/out/wk/WK-256d_data/diag). Blocks the WK-256d GR4d recheck (DECISIONS 2026-12-07). Status: open.

### [ ] WK-256c [P3][S design] Re-diagnose MAYHEM long waits with the WK-256b data: escape model + lateral air brake (1300 px/s^2, also in stun), the premise gap (single-arena BHB A 7.74 s vs circuit 12.9 s), GR5 3-alive p90 on both builds; spec a new lever only with fresh bars
- Owner: game-designer · Source: DECISIONS 2026-12-07 'WK-256b RULED'; RESULTS.md + posthoc_output.txt in tools/out/wk/WK-256_data. Status: open.

### [ ] WK-267 [P3][S] (CD13 nit) Mines draw over goats: on MINEFIELD night IMP was almost hidden behind a mine, only its tag showing
- Area: sports | brawl (render order) · Owner: art-director (call: goats above mines, or a mine outline / alpha when a goat overlaps) ->
  gameplay-programmer · Source: WK-CD13 nit (aa02180)
- Evidence: `tools/out/cd13/CD13_mf_c014_0_crop.png` (one frame, MINEFIELD night). Every mine arena shares `Bomb.gd`, so Brawl's Mayhem
  Mile mine arenas likely do the same (unverified there).
- Impact: a goat behind a mine loses its silhouette at the moment the mine matters most (Pillar 5, readable chaos). The tag survives,
  so nobody is lost: CD13 called it harmless at night and asked for a look once the beep was fixed (WK-266 e7850f7).
- Do: CD14 looks first (watch 9). If it repeats: z-order goats above mines (keep the telegraph flash readable) or an overlap treatment;
  one rendered still per mine court, day and night.
- Status: open (on deck #2).

### [ ] WK-CD14 [P1][M] Creative-director cold playthrough #14 (recurring)
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #18 · Area: all
- When / how / watch: the "Next cold playthrough: WK-CD14" block under Next up. Same rig as CD12 / CD13.
- Status: open (Next-10 #10).
- Watch added 2026-12-07 (WK-275 AD re-grade): on BLACK HOLE BRAWL, does a first-time player burn fuel fleeing the core in the first 30 s? If yes, the fix is a first-contact bounce cue, not the swirl colour. Also in scope if landed: WK-273 mirrored hammer kickoffs, sports now 6 courts (SCRAPHEAP + HAMMER YARD removed), WK-209/271 join + pause fixes, WK-272 no re-KO on respawn.
