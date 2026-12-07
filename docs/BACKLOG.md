# BACKLOG — weekend polish run (owner: producer)

Ranked top-to-bottom. Seeded 2026-11-14 from the three audits in `docs/audit/2026-11-14_*` (C-xx controls/front-end,
R-xx rendered playthrough, D-xx game design) and the owner's verdict: *"kinda fun but... a shitty prototype with a lot
of weird things, nonsense controls (like b opens the pause menu on an xbox controller...) and the character select
totally doesnt make sense, 2 users using 2 controllers totally cant select their character like a normal game"*.
Standard: `docs/COUCH_CONVENTIONS.md` (CC-x.y). Procedure: `docs/WEEKEND_LOOP.md`. Rulings: `docs/DECISIONS.md` 2026-11-14.

## How to use (every loop tick)
1. Take the **first unchecked item** in the Next 10 (or 2-3 small related S items). Skip `BLOCKED`. Respect `Deps`.
   Parallel agents (WK-130 ports): each agent takes the first open item in a **lane** nobody else holds. Same-lane items run in order.
2. Build -> verify RENDERED per its `Accept` line (keyboard AND simulated pads on >= 2 device ids) -> screenshots
   to `tools/out/wk/<ID>_*.png`, LOOKED at. UI items also need a ui-ux-designer Ship verdict vs COUCH_CONVENTIONS.
3. Mark the heading: `[x] ... — <commit hash>` on a pass; `[~] attempted — <one-line reason>` after 2 failed fix
   rounds (revert the item's files, move on). Never mark `[x]` on a builder's word: the Accept check must pass.
4. Items tagged **OWNER-RULED** touch an owner feel/rule decision (DECISIONS ruling (c)): the owner's value stays;
   only what *feeds* it may change, and the change gets a DECISIONS entry in the same commit.
5. Size L never gets pulled: it is already split below. If an item turns out bigger than its size, split it here
   first. Producer re-ranks after every creative-director cold playthrough (~every 6 items).

Legend: `[ ]` open · `[~]` attempted · `[x]` done · `[>]` merged into another item · Size S = one pass, 1-2 files · M = one full slice · L = split it.

## In flight (do NOT reassign) — re-rank #17 (2026-12-07, after WK-CD12 a029697 + WK-CD13 aa02180)
- **WK-256b headless batch** (qa-playtester): the one headless slot. Build A vs Build G (BLACK HOLE BRAWL g 1100 -> 850, GRAVITY GAUNTLET
  1000 -> 900, MOON PIT control), grav rig 540 stages + MAYHEM circuit 280 + rig C (WK-257's falsifier: fresh seeds, >= 300 waits); bars
  §5.5 frozen in its PREREG (DECISIONS 2026-12-07). It rules WK-256 (ship the two well changes or not) and WK-257 (close, or reopen with
  the GRASSY EXPANSE side-blast lever). `black_hole_brawl.json` / `gravity_gauntlet.json`: nobody edits them until it rules.
- **WK-263 A/B is queued next** (headless #2): PREREG_263.json frozen (lane foundry_cascade / crosswind_pillars / islands_void /
  pinball_pit + the narrow-frame G5 lane, confirmed by script, 196 jobs, 0 seed clashes). Starts when WK-256b ends; nothing jumps it.
- **Rendered slots: all free.** CD13 (9102) stopped; WK-265 (ad733b8) and WK-266 (e7850f7) committed. The picks are under the Next 10.
- **Ports and memory (DECISIONS / WEEKEND_LOOP cap):** port **9101 belongs to another project (BeatSamurai) on this machine: never use or
  stop it** (`stop_game.ps1 -Port` refuses foreign listeners, f515316). GottaBounce agents use **9102-9105**, at most **3 rendered games +
  1 headless batch (<= 2 processes)**. Now: 0 rendered + WK-256b. WK-264's frame-pacing count needs a QUIET machine (no other Godot at
  all), so it can't run beside a batch (Next-10 #7). Never no-arg `stop_game.ps1` / `run_game.ps1 -KillAll` while other lanes run.
  Batches build from a pinned commit (archive / temp index), never the shared working tree.
- **Harness note (kit 3 is ON, 5bada6f):** an A/B arm built by unsetting GB_* now gets kit 3 + the mark. Sports arms that must be pre-kit
  set `GB_WK244C=0 GB_WK244D=0`; every new sports job file names both explicitly (WK-230b's re-baseline included).
- **Commits:** shared files (`BACKLOG.md`, `STATUS.md`, `Tuning.gd`, `EventBus.gd`) = your own hunks via a temp index
  (`GIT_INDEX_FILE`) or `tools/stage_hunks.py`; never `git add -A`, never a pathspec commit of a shared file (0cc3841, 64f1055). The
  owner's untracked `PLAY GOTTABOUNCE.bat` and `__pycache__/`: leave them.
- **Lanes (hot files; one item per lane until it commits; `Tuning.gd` / `EventBus.gd`: your own block, your own hunks):**
  - **B** bots (`InputBot.gd`): **free for the first time since re-rank #12**, but both former leads are deferred by rule (WK-249
    f110e89, WK-205c f9e2a23). Order: WK-230b final capped round (§7.14: headless re-baseline FIRST, no roller code before it) -> WK-238
    -> WK-237 -> WK-161c (bar restated first). Filler: the WK-127b re-verify is read-only (Next-10 #9).
  - **S** sports rules (`SportsMode.gd`, `Ball.gd`, sports `Tuning.gd` block): free. WK-112 is a design call first (Next-10 #3).
  - **H** sports HUD / tags: free. WK-249b BLOCKED with WK-249. No tag re-think filed: kit 3 + mark + WK-265 shipped and CD13 rated the
    team read SHIP on 5 courts. WK-223b stays unpulled.
  - **Lv** level data: `levels/sports_courts.json` -> WK-114 (Next-10 #3). Gravity Brawl levels held by WK-256b (above).
  - **L** lobby (`HerdLobby.gd`, `LobbySlot.gd`): free. WK-209 re-verify (Next-10 #6, read-only until it reproduces).
  - **G** golden / showdown: free. A filter retry needs a fair-fallback design first (not filed; CD12-06 evidence is on WK-226b).
  - **A** audio (`Bomb.gd` beep, `AudioManager` countdown key): WK-266b (Next-10 #1). AUD-5 HELD (Needs a human #2 and #7).
  - **Art:** free (WK-244c shipped). WK-267 z-order call -> WK-233b -> WK-207 · WK-241 residuals. Art generation runs without a port.
  - **Perf:** WK-264 (quiet machine only).
  - **T** Trials · **F** fuel / super · **U** copy / static UI: free.
  - **Design (no Godot):** WK-112 re-verify call (game-designer), runs alongside WK-114.
- **Headless queue (order fixed):** 1. WK-256b (RUNNING) · 2. WK-263 A/B (PREREG frozen) · 3. WK-230b §7.13.4 re-baseline (pinned HEAD;
  both arms name GB_WK244C / GB_WK244D) · 4. WK-127b headless re-measure only if Next-10 #9's rendered re-verify is inconclusive.
  WK-264 takes a quiet window BETWEEN batches, never beside one. Retired from the queue: WK-249 A/B (deferred), WK-205c 2nd pilot (ran,
  deferred), WK-244c C6 (passed 889223c).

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
   **Short list to relay now: "Owner listen list" under the Next 10 (re-rank #17).**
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

## Next 10 (producer re-rank #17, 2026-12-07: after WK-CD12 (a029697) and WK-CD13 (aa02180))
**Re-rank #16 rows, resolved (each checked against its heading, commit or DECISIONS entry):** #1 WK-249 **DEFERRED** f110e89 (A/B part 1
NOT SHIPPED c50b4fc / aee2716; v2 THE WALL c88bca4, rendered recheck W4 + W5 FAIL c9ba508; switch 0, shipped game unchanged) · #2 WK-244c kit
3 + WK-244d team mark **DEFAULT ON 5bada6f** (AD 68c519e, CD gate D b3ea1b8, UX 200a403, mark blind 11d5e93, C1-C4 1102391, C6 889223c, C5
36a0418; CD13 rendered SHIP on 5 courts aa02180) -> WK-244, WK-244d and the WK-241 epic closed · #3 WK-CD12 DONE a029697 · #4 WK-206 DONE
fbf534a (filed WK-254..257) · #5 Soak #4 PASS a84b6ad (filed WK-262) · #6 WK-205c **DEFERRED** f9e2a23 (pilot 2 6624b2a) · #7 WK-230b §7.14
RULED 53ab08b (one final capped round, re-baseline first; row 8) · #8 WK-32a RULED cosmetic dd2f6f0 -> WK-32b DONE 4b9b7cb · #9 WK-249b
BLOCKED with WK-249 · #10 WK-238 still behind WK-230b in lane B.
**Done since re-rank #16:** WK-CD12 a029697 · WK-CD13 aa02180 · WK-226e b7b4c20 · WK-183b + WK-258 64f1055 / 010df6c · WK-252 afea0db ·
WK-253 f22621f · WK-254 af199b2 + 9edcfaa · WK-255 / WK-261 5724d2f · WK-260 b9c0ed4 · WK-262 0c09c23 · WK-244e 45f0e81 · WK-32b 4b9b7cb ·
kit 3 + team mark ON 5bada6f · WK-265 389f0ac + ad733b8 · WK-266 e7850f7 · owner KO boom 8606191 (owner ask; ears owed).
**CD12 / CD13 findings -> ids (every one mapped):** CD12-01 -> WK-226e done b7b4c20 (+ WK-253 f22621f) · CD12-02 -> WK-249 (deferred) ·
CD12-03 -> WK-183b done 64f1055 · CD12-04 thwaps inside the slam -> owner listen list (no id) · CD12-05 -> WK-252 done afea0db · CD12-06
lopsided `synth_gap` golden fallbacks -> evidence added to WK-226b (a retry needs a fair-fallback design; not filed) · CD13-01 -> WK-266
done e7850f7 + **WK-266b** (the rest of it, raised P3 -> P2) · CD13-02 -> **WK-263** (A/B queued; CD13's SpawnProbe table is its rendered
gate; raised P3 -> P2) · CD13-03 -> WK-249 reopen condition 1 (an unprimed CD sameness flag: MET; condition 2, a CPU sports-defence rework
with untouched kicker goals <= 0.08 on BOX: NOT met; condition 3, the human kick settled: NOT met -> stays DEFERRED, nothing filed) ·
CD13-04 -> WK-265 done ad733b8 · CD13-05 solo human + 3 CPUs -> CD14 watch · CD13 nit "mines draw over goats" -> **WK-267 filed** (P3/S) ·
CD13 nit own goals -> CD14 watch · CD13 nits ding / FS9 / FS2 -> no item (listen list; WK-252 ruling holds; harness only) · CD11 nit
(unseated keyboard ESC opened "PAUSED · P1", pad 0 could not drive it) -> neither CD12 nor CD13 re-checked it -> row 6 (QA), filed only
if it reproduces.

**Ranking logic:**
- **No P0 and no open P1.** CD13 rated every mode SHIP except THE BOX kickoff (FIX carried; WK-249 deferred by its own rule) and audio
  (FIX: the mine beep). CD13 named the next two player-visible gains: finish the mine beep, then get every prize on screen. They lead.
- **Depth-first:** both continue slices already in flight. WK-266 landed but its beep still overlaps itself (45 % of sfx events on mine
  courts, ~395 capped / 117 s); WK-263 is built and pre-registered. WK-114 is reachability of a court CD13 rated SHIP (MINEFIELD is locked
  behind WIN MAYHEM MILE: CD13 had to eval-launch it), not new content. It also gates the owner hearing the mine beep (listen list #4).
- **Soak #5 is due.** Since Soak #4 (a84b6ad): kit 3 + mark on every sports goat (the biggest sports change yet), WK-266 beep, WK-265
  pause / tags, WK-253 / 255 / 260 / 261 levels, WK-262, WK-244e: ~9 default-on changes, ~11 with rows 1 and 3 (WEEKEND_LOOP cadence ~12).
- **Lane B is free, but its leads are deferred by rule.** WK-230b's final round is the only bot item with a live ruling and it waits on
  headless #3. Lane B's idle time goes to a read-only WK-127b re-verify (stale since 2026-11-15), not a new bot change.
- **No widening:** no new mode, court or circuit (WK-115, WK-62/63, WK-78 below). WK-249b is blocked with WK-249.

| # | Item | P/Size | Slot | Owner | Can start · why |
|---|------|--------|------|-------|-----------------|
| 1 | **WK-266b** mine beep overlaps itself at the 14 Hz end (the rest of CD13-01) | P2/S | **rendered** (MINEFIELD + one Mayhem Mile mine arena, sfx log) | sound-designer -> gameplay-programmer | **NOW.** Every mine arena in both modes; still 45 % of sfx events and the 3-voice cap full; it is CD14 gate line 2. Accept: <= 12 `countdown` per telegraph, `sfx_capped` near zero, onsets still ramp 4 -> 14 Hz with no overlap, then the owner listen list |
| 2 | **WK-263** power-ups spawn in view + 4 s off-frame retire: paired A/B -> rendered gate -> flip | P2/M | **headless #2**, then rendered | qa-playtester -> director -> gameplay-programmer | after WK-256b ends (PREREG frozen). 2 / 15 bubbles never on screen in CD13 and one unseen bubble holds half the supply (max 2). On pass: SpawnProbe on Hammer and Swing / Single Swing / Wrecking Yard / Crusher Row (no never-seen bubble), then flip |
| 3 | **WK-114** sports courts unlock from sports play, with a **WK-112** re-verify call | P2/S | **rendered** (fresh-save eval + court-select still) + design | level-designer (JSON) + game-designer (call) | **NOW.** MINEFIELD (CD13 SHIP) and HAMMER YARD are unreachable for a sports-first couch. WK-112 first as a no-Godot call: CD13 played MINEFIELD as "long, chaotic rallies" with 26 mine KOs and rated it SHIP; if hazard-to-stun is ruled not needed, WK-114 ships alone |
| 4 | **Soak #5** (WEEKEND_LOOP step 6, no WK id) | P2/S check | rendered, one process, hours | qa-playtester (`soak-test`) | after rows 1 and 3 commit (so it covers them). Sports rematches with kit 3 + mark incl. MINEFIELD, one Mayhem mine arena, pause + disconnect cards (WK-265), both SFX SETs. fps not binding with a batch running (-> row 7) |
| 5 | **WK-256b** -> rule WK-256 (gravity-well escape rule) + WK-257 (MEADOW MILE tolerance) | P3/S | **headless #1** | qa-playtester -> director (-> level-designer if it ships) | RUNNING. MAYHEM's 18 s two-alive duels on the gravity arenas; ship = level data only |
| 6 | **QA re-verify:** WK-209 (confirming device not auto-joined) + the CD11 unseated-keyboard "PAUSED · P1" nit | P3/S | rendered (2 pads + keyboard) | qa-playtester | **NOW.** Pause and joining conventions were the owner's first complaint (B paused; two pads couldn't pick). Exact paths 3x each: close as not reproduced with the log, or file the nit with evidence |
| 7 | **WK-264** kit 3 frame pacing at 120 Hz (+ WK-262's owed quiet fps run, merged) | P3/S | quiet machine (no other Godot) | performance-analyst | in the gap between WK-256b and WK-263 (~30 min, director holds the A/B start) or after WK-263; never beside a batch. Kit 3 now draws on every sports frame with 0.009-0.049 ms margin; bar pre-set (kit-on missed share <= kit-off + 2 pp, else the fallback rim) |
| 8 | **WK-230b** final capped round (§7.14): re-baseline -> R0-R7 rendered "no snap at 3 s" -> fresh screen | P2/S | **headless #3**, then rendered | gameplay-programmer -> game-designer | re-baseline after the WK-263 A/B. **Cheap close first:** if HEAD's OFF floor-stretch rate is already under 0.0430 per kickoff, close as not needed. Any R fail / screen miss / A/B fail = DEFER (pre-committed). Neither CD12 nor CD13 flagged dead balls |
| 9 | **WK-127b** (+ WK-185) bot motion: re-verify on HEAD | P2/S | rendered, read-only (no `InputBot.gd` edit) | qa-playtester -> gameplay-programmer | when a port frees after rows 1 / 3 / 6. the_ascent, 4 bots, stuck/min vs the 1.1x pre-WK-127 bar + one WK-93 recording. Not reproduced -> close; reproduced -> lane B fix on a brawl-only path, landed before or after WK-230b's pinned re-baseline build, never during it |
| 10 | **WK-CD14** cold playthrough #14 (recurring) | P1/M | rendered (own port) | creative-director -> producer re-rank #18 | on its trigger below |

**Rendered-slot picks (dispatch now, one port each in 9102-9105):**
1. **WK-266b** -> **sound-designer** (beep length / own key / per-mine voice cap, from the e7850f7 numbers), then **gameplay-programmer**
   (`Bomb.gd` / `AudioManager`), rendered sfx-log proof on MINEFIELD + one Mayhem Mile mine arena.
2. **WK-114** -> **level-designer** (`levels/sports_courts.json`: HAMMER YARD and MINEFIELD to `sports_matches:N` / `sports_wins:N`), with the
   **game-designer**'s WK-112 call alongside (no Godot). Rendered proof: fresh-save eval after N sports matches + the court-select still.
3. **WK-209 + CD11 pause nit re-verify** -> **qa-playtester** (2 pads + keyboard, exact paths 3x).
Soak #5 takes the first port freed after picks 1 and 2 commit. WK-127b's re-verify takes the next. Art (WK-267 call, WK-233b) needs no port.

**Owner listen list (relay as one message; sounds the owner has not heard; both SFX SETs unless noted):**
1. **KO boom** `ko_boom` (8606191, his own ask "just an explosion"): any Brawl KO. Is it the explosion he wanted?
2. **Hurt thwaps** (f8620ff): any Brawl hit. 77 of 85 land within 60 ms of the slam (CD12-04 / CD13), so: can he hear them at all, and is
   the moan gone?
3. **Refuel ding** (WK-183b 64f1055, about halved): Rocketball THE BOX. Still the #2 sports sound at ~2.4-3.1 per second. Too much?
4. **Mine warning beep** after WK-266 (e7850f7), and after WK-266b if it has landed: Rocketball MINEFIELD or a Mayhem Mile mine arena (both
   locked on a fresh save until WK-114 lands). Does it read as a countdown that speeds up?
5. **First-blood announcer** "aw yeah" + "two left" (WK-259): Brawl, first KO of a stage. Both play on the KO frame: keep, move or cut?
The long list (goal-burst pop + boom, crowd chant, bleats, UI sounds, ElevenLabs sets) stays in Needs a human #2.

**Mis-scope flags:** (1) WK-263 was filed [S design]; it is now a built switch + a 196-job A/B + a rendered gate + a flip = one full slice:
re-sized M. (2) WK-112's premise (hazards kill too much in sports) is contradicted by CD13's MINEFIELD SHIP; it needs a call, not a build,
before WK-114 waits on it. (3) WK-230b: P2 by its filing, but two CD passes in a row found no dead-ball problem; take the cheap close first.
(4) WK-264 is S but needs a machine with no other Godot, and the headless queue runs back to back: the director must hold a window.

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

---

- Design 30b58b6 (team rim; fallback team jetpacks) + ux FIX 560aa6e = the build spec together (ux doc is the lobby annex: team limits
  counted on READY seats only - the joined-count rule deadlocks 2V2/1V1; TEAM row = RED|BLUE switch in FLAIR's spot; panel frame wears
  the team; WK-27 rule restated as R1-R6 on team markers). Build order: WK-244b seat memory first (4-goat sports unchanged), then the
  10-goat sports roster + rim together after the §8 team-read bars pass.
- WK-241g colour audit 2192b22 adds to the build spec (bars, set before data): G-06 the home-side crescent must be measurable (RED vs BLUE
  greyscale dE only 6.5 - BLOCKING for any kit without it); G-07 §8 B3 also tests each rim colour against each court (RED on THE BOWL
  deutan 1.2, BLUE on LONG HAUL tritan 2.9); G-08 add the deutan worst-case set (VEX+BUTCH on RED vs ZIGGY+BILLY on BLUE) to §8 B1;
  G-09 CPU warm/cool pools use min dE across normal/deut/prot. Art watch (CD11): G-02 VEX-BILLY, G-03 MOPE-IMP greyscale at night, G-04.
### [x] WK-80 [P1][S] QA nits from WK-01 verification (focus restore, glyph unity, stray errors) — 5926f10
- Source: qa-playtester WK-01 pass 2026-11-14. Owner: gameplay-programmer + ui-ux-designer.
- (a) Backing out of a submenu must restore focus to the item that opened it: PauseMenu `_close_options` focuses
  RESUME (should be OPTIONS); MainMenu back-from-Options lands on PLAY; ModeSelect returns focus to TRIALS after
  B from CharacterSelect (should be the mode you came from) — players accidentally enter the wrong thing.
- (b) One START glyph style: legend uses charcoal pill, PauseMenu hint bar a cream "START" keycap — unify.
- (c) Options opened from pause should show "START Resume" in its hint bar; label pause-top B as "Resume".
- (d) `PowerupSystem.gd:255` "invalid previously freed instance" x10 from round_sweep at stage change — fix.
- (e) Painted backdrop doesn't reach screen edges (pale strips L/B on Daisy Ring, L/R on meadow).
- (f) Options: focus bar overlaps the "M" of MASTER VOLUME; from pause, Options BACK + hint bar overlap HUD cards.
- Accept: each sub-item screenshot-verified in tools/out/wk/WK-80_*.png; no PowerupSystem errors across 3 stages.
- Status: done 5926f10. WK-CD1 re-check: (a) focus restore works for pause -> OPTIONS -> back and lobby -> mode select.

## OWNER CHECK-IN 2026-11-14 (docs/feedback/owner_2026-11-14_checkin.md) — owner feedback jumps its band

### [x] WK-93 [P0][S] Match video recorder: 20 s at fixed fps, frame-by-frame analysis as standard motion evidence — 9a2ee3f
- Area: tooling · Owner: gameplay-programmer (tooling) · Source: owner_2026-11-14_checkin.md (ask 1)
- Owner: "do you ever record a video of like 20 seconds of a match then analyze it frame by frame?"
- Do: `tools/record_match.ps1` (+ doc in run-and-playtest skill): Godot Movie Maker (`--write-movie out/frame.png
  --fixed-fps 30 --quit-after N`) on a scripted match config (MatchConfig via a tiny boot scene/CLI arg), frames to
  `tools/out/rec/<name>/`, plus a contact-sheet + per-player trajectory/angle overlay script. Movie Maker renders every
  frame regardless of machine FPS, so frame analysis is valid even on a throttled machine (timing numbers are not).
- Accept: a 20 s 4-bot brawl recording exists with contact sheets; WEEKEND_LOOP + qa-playtester require it for any
  motion/feel/bot change.
- Status: done 9a2ee3f (recording-verified). Used as motion evidence by WK-94/95/96/98.

### [x] WK-94 [P0][S] Bot super-aim spins like crazy — must sweep like a human — 9a2ee3f
- Area: brawl (bots) · Owner: gameplay-programmer · Source: owner_2026-11-14_checkin.md (ask 2)
- Owner: "the aiming mechanic looks crazy when the bots use it, it spins like nuts". Lead: game-designer found L1
  "panic" aim noise is re-rolled EVERY frame (docs/specs/wk20a_measurement_2026-11-14.md §2.2 point 3).
- Do: bot aim = smoothed target angle with max angular speed (Tuning), noise as slow drift not per-frame jitter;
  verify with WK-93 recording (aim angle per frame plot: no flips > N deg/frame).
- Accept: recording of 3 bot supers per difficulty shows smooth, readable wind-up; max angular step under cap.
- Status: done 9a2ee3f. WK-98 confirmed it in sports: 5 recordings, aim capped at 2.63°/tick, 0 jumps over 15° (§6.7).

### [x] WK-123 [P1][M] Flight School must teach the super; co-op HOME goats stop blocking partners; Refuel Ridge gap — 7fe4ce4
- Area: trials · Owner: level-designer (JSON) + game-designer (lesson intent) + gameplay-programmer (HOME parking, if it needs code)
- Source: creative-director WK-CD2 (CD2-01 P1/S-M, CD2-02 P2/S) + WK-95f (d) · owner WK-95 ruling follow-through ("super = the attack")
- Evidence (CD2-01): a FLY-only point-and-go pilot clears `tut_02_super_shot` in 1.72 s with 31 % fuel left (`tools/out/cd2/47_t2_flyonly.png`,
  "1 of 2 HOME"); `tut_03_sky_ladder` clears on FLY alone from a bounce apex in 3.3 s (from a standing start it falls ~600 px short). The
  `tut_03` design_intent premise (cap 760, tank dies 1000 px short) is stale since WK-95 (cap 800, bounce speed kept along the thrust).
- Evidence (CD2-02): co-op `tut_02`/`tut_03`: twice in three lessons a HOME P1 falling back down the shared column reversed P2's super from
  −2,339 / −3,000 px/s to +518 / +696 px/s within 0.3 s; with P1 moved aside the same input cleared lesson 3 in 1.2 s. Both players spawn at
  the same x (WK-43 covers spawn offsets only).
- Impact: the game's only super tutorial ends with the player never having fired one, so newcomers learn the super is optional (CD2 §2 Q2);
  in co-op a perfect super dies on the partner. Every new player, first minutes of Trials.
- Do: (a) each of `tut_02`-`tut_04` fails when you use only the verb it is not teaching. Preferred: teach the super as a HIT (smash a crate /
  DestructibleBlock / target off a ledge), or a ring past a gap only the 0.45 s / 1,260 px burst crosses; else lift `tut_03`'s ring above the
  post-WK-95 flight ceiling INCLUDING a bounce start. Refresh the design_intent text. (b) Once HOME, a goat parks in or behind the ring: frozen,
  non-colliding, celebrating (also shows who is done); fallback: no player-vs-player contact in Trials. (c) WK-95f (d): +80 px merged gap on
  `n2_refuel_ridge` per the WK-95 spec.
- Re-sized (producer): three S pieces in one Trials pass = M. If (a) needs a new target entity, or (b) needs Player/TrialsMode code, split (b)
  out as WK-123b [S] for the gameplay-programmer rather than stall (a)'s JSON.
- Accept (rendered): the FLY-only pilot FAILS `tut_02`, `tut_03` (from a bounce apex AND from standing) and `tut_04`; the same lessons clear
  with a human-style driver that uses X; 2P co-op lesson 3 recording: P1 HOME is parked and P2's super reaches the ring; Refuel Ridge
  recording shows the skip-one-pad gap demands a refuel; lesson screenshots under `tools/out/wk/WK-123_*.png`, LOOKED at.
- Status: done 7fe4ce4 (JSON only). Fly-only falls 629-1617 px short on `tut_02`/`tut_03`, and fly-up-then-super clears. A 4-lane layout
  fixes co-op blocking (CD2-02) in Flight School. Lesson 4 and the Refuel Ridge gaps were widened.
  Follow-ups:
  - WK-123b: code-side HOME parking for the other co-op courses.
  - WK-128: the scripted pilot found a fuel-tapping leak and an infinite wall refuel.
  - WK-129: super-only crates, so a dive can't fake the super beat.

  WK-CD3 re-judges it with a newcomer driver.

### [>] WK-95f [P2][S] WK-95 leftovers: ORBIT/cannon/s3 Trials sweep under the new flight — merged into WK-128 §9 Trials sweep (re-rank #6)
- From WK-95e (a362ad4): Trials ORBIT set (g6), cannon courses and s3 soccer trials unchecked under the new flight. Sports bot stuck
  ~29/min (pre 23) moved into WK-108. (d) Refuel Ridge gap moved into WK-123 (2026-11-14 re-rank #5). (e) feel sign-off: DONE by WK-CD2,
  verdict SHIP for flight (`docs/audit/2026-11-14_cd2_playthrough.md` §2).
- CD2 add: the sweep's Accept also checks "flight-only fails" wherever a course is meant to teach or require the super (Flight School
  itself is WK-123).
- Accept: recordings of the at-risk Trials courses completed by a boost-only driver (0 newly impossible), and any super-gated course still
  fails without X.
- Status: merged into WK-128 (re-rank #6, dedupe). The WK-128 spec's at-risk table (§9) already lists g6 ORBIT (8 courses), the p4 cannon
  set + `t_ball_cannon` and `s3_*`, and it reruns them after the fuel change. WK-128's Accept now carries this item's check too: "any
  super-gated course still fails without X". Close this with WK-128's recordings. If WK-128 is marked `[~]`, reopen this as its own S.

### [x] WK-95e [P1][M] WK-95 follow-ups: bot stuck/underside regressions, HOT ruling, creative-director feel sign-off — a362ad4
- Source: WK-95 build report (commit 4135884). Owner: gameplay-programmer (bots) + game-designer (ruling) + creative-director.
- Status: done a362ad4 (HOT rule ON per director ruling; traversal supers 9.8 %). Feel sign-off (e): WK-CD2 SHIP for flight. The residual
  sports stuck/min (~29 vs 23) moved into WK-108.
- (a) Bot motion regressions vs before: stuck episodes/stage 1.87 -> 2.59 (+38%), underside bounces 3.37 -> 3.83; sports
  stuck/min 23 -> 33. Fix in the bot brain, verify with a 160-stage batch + recordings (target <= 1.1x before).
- (b) game-designer ruling on `InputBot.wk95_hot_stopdist` (HOT recovery requires a full brake can't stop before the
  blast line): gets traversal supers 13.0% -> 9.4% (meets <=10%) but underside bounces 6.03/stage. Ship only with (a).
- (c) Recovery share of bot supers 32.9% (target <=20%); L2 boost/air time 30.5% (target >=35%).
- (d) Refuel Ridge skip-one-pad line (+80 px merged gap per spec) — level-designer; ORBIT set + cannon + s3 trials unchecked.
- (e) Creative-director feel check (spec's 6 questions) on the integrated build — fold into WK-CD2.
- Accept: (a) batch numbers within 1.1x; (b) ruling logged in DECISIONS; (d) Trials sweep recording evidence.

### [x] WK-95 [P0][M x4] OWNER RULING: normal flight responsive enough to manoeuvre; super boost = attack, not traversal — 4135884
- Area: brawl (feel + bots), also sports + trials side effects · Source: owner_2026-11-14_checkin.md (ask 3) · **OWNER-RULED**
  (the owner's ruling is the target; DECISIONS entry in the build commit)
- Owner: "the bots need to rely too much on the super boost because the normal flying isnt responsive enough to
  maneuver around nicely, we should make that more responsive/effective and consider super boost more just like the
  way to attack others rather than the way to get around."
- Spec: DONE — `docs/specs/wk95_flight_responsiveness_2026-11-14.md` (de7fd96): steering grip + directional boost keep,
  accel 5400 / cap 800 (INV-1 holds), `super_boost_min_fuel` 5 -> 10, bots fly to travel and super only in an attack window
  or as last-resort recovery. No protected constant touched (spec §3.5). Pre-registered predictions §7, fallback ladders §9.
- **Re-sized (producer 2026-11-14):** the spec is four slices (telemetry/baseline, flight, bot brain, sweeps + sign-off),
  not one M. Pull in order; each lands playable on its own.
- **BASELINE ORDER (hard rule):** the "before" evidence — WK-93 recordings (spec §8.5 G: islands_void, grassy_expanse, atoll)
  AND the bot super-for-traversal telemetry (§8.1 `geo_class`, super-as-movement share) plus the §8.2-8.5 baselines — must be
  captured on a build where **WK-94 is merged and no WK-95 Tuning/Player/InputBot change has landed**. Not before WK-94
  (the aim fix changes bot super behaviour and would pollute the baseline), not after 95b. If 95b lands first by mistake,
  use the spec §3.6 A/B switches at runtime (accel 4600 / cap 760 / min fuel 5) and hash `Tuning.gd` before/after.
  Screen on (WK-100 / WEEKEND_LESSONS) for any timing number.
- WK-95a [P0][M] Telemetry + baseline capture — gameplay-programmer (§8.1 telemetry in PartyMatch, no behaviour change) +
  qa-playtester (baseline). Deps: WK-93 done, WK-94 merged. Accept: §8.1 fields present in `supers_fired[]` and per-player
  stats (eval); baseline numbers saved to `tools/out/wk/WK-95_baseline.json` (B1-B6 40-stage batch, M1-M9, PadHopper C1/C3,
  sports E, pacing D) + 3 "before" WK-93 recordings with contact sheets, LOOKED at.
- WK-95b [P0][M] Flight: steering grip, directional boost keep, accel/cap, super min fuel — gameplay-programmer. Deps: 95a.
  Files: `Tuning.gd`, `Player.gd`. Accept: M1-M9 pass (spec §8.2); DECISIONS entry; one "after" recording looked at.
- WK-95c [P0][M] Bot brain: fly to travel; super only in an attack window (range + LOS) or last-resort recovery — gameplay-programmer.
  Deps: 95b. File: `InputBot.gd` (after WK-94 is committed). Accept: B1-B6 (spec §8.3) on the 40-stage batch vs the 95a baseline.
- WK-95d [P0][M] Side-effect gates + sign-off — qa-playtester + level-designer + creative-director. Deps: 95b, 95c. Accept: PadHopper
  C1-C4, KO pacing D, sports E (owner's fun-flagged mode: mandatory), Trials sweep F (0 newly impossible courses), after-recordings G,
  creative-director feel check §10 SHIP. On a miss, walk the §9 ladder one knob at a time; Phase 2 `super_hit_refund` only if C4 fails.
- Status: done 4135884 (M1-M9 pass; bot traversal supers 27.6 -> 13 %). Follow-ups in WK-95e. WK-CD2 verdict: SHIP for flight, humans
  and bots (point-and-hold crossed 1,640 px in 2.0 s; bots 37-63 % alive time on normal boost, ~90 % of supers are attacks). Tutorial
  hole -> WK-123.

### [x] WK-96 [P0][M] Pendulums: pass through players without smashing them AND motion looks stiff/poor quality — 9a2ee3f
- Area: brawl (hazards) · Owner: gameplay-programmer (+ art-director on the look) · Source: owner_2026-11-14_checkin.md (ask 4 + follow-up)
- Owner: "big swinging pendulums ... went right through a player and didnt smash them". Find the pendulum hazard
  (grep pendulum in src/ + levels), check collision layers/masks, tunnelling at speed (continuous CD / shape cast),
  and hit-gating (cooldown/invuln). Owner follow-up: "not very cool looking motion, they look very stiff and like poor
  quality" -> real pendulum swing (slow at apex, fast at bottom), visible anchor/arm, heft, whoosh/trail.
- Accept: WK-93 recording of 5 pendulum contacts -> 5 smashes; contact sheet of one swing bunches at apexes.
- Status: done 9a2ee3f (recording-verified). Follow-ups in WK-103.

### [x] WK-97 [P0][S] Black hole level: player sprites render behind the black hole — 9a2ee3f
- Area: brawl (render order) · Owner: gameplay-programmer · Source: owner_2026-11-14_checkin.md (ask 5)
- Owner: "on like a black hole level, all the player sprites were behind the black hole". Fix z_index/z_as_relative or
  CanvasLayer ordering of the black_hole sprite (GravitySource) so players/FX draw in front.
- Accept: screenshot on Singularity with players passing over the black hole.
- Status: done 9a2ee3f.

### [x] WK-98 [P1][M] Sports deep-dive: owner reports Rocketball/Dropshot may be more fun than Brawl — 32c5eb7
- Area: sports · Owner: creative-director + game-designer (rendered session), then producer re-rank · Source: owner_2026-11-14_checkin.md (ask 6)
- Owner: "i've had some feedback that the sport modes are quite fun, maybe more fun than the brawl, so lets ensure we focus
  efforts there too".
- Deps: WK-95b merged (spec §6.3: the flight change alters header strength and aim — judge the ball on the new flight).
  Does not wait for 95c/95d. Uses the game slot.
- Do: one rendered session, human-style input on kb + 2 simulated pads. Rocketball 2v2 and 1v1, Dropshot 2v2, at least 4
  Rocketball courts + all 3 Dropshot courts, with a WK-93 recording of one Rocketball and one Dropshot match.
  - creative-director: judge against GAME_ESSENCE as a couch group would. Why is it fun? What feels rough?
  - game-designer: name the feel to PROTECT: ball drive (`BALL_DRIVE_GAIN` is still a Ball.gd const, INV-6), scoring rules,
    serve. Also name what to change.
  - Cover: ball feel + readability, goal/point feedback (WK-16), team pick (WK-27), bots' team play, court variety and art
    (WK-65/66), match flow and end screen, sports scoreboard (WK-35).
- Accept: findings doc in `docs/audit/` with screenshots/recording frames under `tools/out/wk98/`. Every finding becomes a
  bug-triage entry (next free WK id) with evidence, or is merged into WK-16/27/35/65/66 with a keep/raise/drop note.
  Producer re-ranks sports items into the Next 10 before the next pull.
- Status: done 32c5eb7. Doc `docs/audit/2026-11-14_sports_deepdive.md` (verdict FIX, not RETHINK; SP-01..22, evidence under
  `tools/out/sports/` and `tools/out/rec/wk98_*`). Triaged by producer 2026-11-14 #4: every SP finding is a WK entry or merged; see the
  SPORTS section below and the Coverage index.

### [x] WK-99 [P2][M] Fuel gauge shows a super-ready notch (threshold now 10 %) — brawl cards AND a sports fuel readout — fa785dc
- Area: HUD | sports · Owner: ui-ux-designer (+ gameplay-programmer for the sports widget) · Source: game-designer WK-95 spec §6.4 +
  WK-98 SP-14 (merged) · Deps: WK-95 (done, threshold 10)
- Impact: with `super_boost_min_fuel` 10 (was 5), "can I super?" stops being trivially yes; the PlayerCard gauge and the off-screen
  bubble fuel ring (WK-36) don't show the line. Couch players learn the attack's cost from the HUD instead of a dud press.
- SP-14 (sports): there is no fuel readout at all in sports (`SportsHUD.setup` is `pass`, no PlayerCards). LONG HAUL median fuel was
  16-20 % (M3, `tools/out/sports/m3_rb1v1cpu_longhaul/`), so players run dry with no warning. Add a small team-coloured fuel arc under
  each goat in sports (player-attached) with the same notch, or slim bottom-corner chips. Re-sized S -> M: the sports widget is new.
  Re-judge urgency against WK-98 §6.5 (post-WK-95 fuel numbers) before building the sports half; the brawl half can ship alone.
- Accept (rendered): eval fuel 9 / 11 on P1 -> the notch reads below/above in a PlayerCard crop and a WK-36 bubble crop; a Rocketball
  frame shows every goat's fuel with the notch unlit below the threshold; ui-ux Ship.
- Merged CD3-04b (re-rank #7): when a re-light is billed (WK-128), flash the billed chunk on the fuel gauge, so "tapping costs fuel" is
  taught by the HUD (WK-CD3 §5 G5: nothing on screen says it today). **Accept addition:** a burst of a billed re-light shows the chunk
  flash on the PlayerCard gauge.
- Status: open (on deck #2 after re-rank #7). After WK-135 + WK-136 settle the fuel economy, and after lane U's WK-42 releases `MatchHUD.gd`.
- **Re-rank #10: Next-10 #7, lane H, files free.** Gates cleared (WK-135 closed 7005cf1, WK-136 d23d2a4). Brawl half first (S-sized). The sports
  half is re-judged: ball-touch refuel is ON and halved human starvation (0.27 -> 0.14), so ship the brawl half and file the sports widget as
  P3 unless a fresh Rocketball capture shows seats running dry. WK-173 (CD5-06 sticker / +1 chip) rides this pass.

### [x] WK-100 [P2][S] Tooling: display-off pre-flight in run_game.ps1, perf_gate.py and record_match.ps1 — 843c6c2
- Area: tooling · Owner: gameplay-programmer (tooling) · Source: performance-analyst docs/audit/2026-11-14_perf_wk91.md rec 1(a)(b)
- Evidence: a whole afternoon of WK-91/WK-21/WK-90 timing data (12:08-15:50) was taken with the display off. Modern Standby caps
  presentation at ~30 Hz with ~500 ms stalls (Kernel-Power 506/507). It cost a P0 investigation and blocked the WK-21 budget.
- Impact: not player-facing. Every timing/feel verdict in the loop depends on it (WK-20a, WK-90, WK-95a baseline). The director's
  keep-awake script is a session workaround, not a guard.
- Do: read the latest Kernel-Power 506/507 event. If the last one is 506, print "DISPLAY OFF - timings invalid". Also flag runs whose
  median `draw` is 25 ms or more while GPU + render-CPU time is under 3 ms. Touches `run_game.ps1`: never land it while a QA session
  holds the game. Rec 1(c), setting the AC display timeout to Never, is owner machine setup: BLOCKED (owner), not studio work.
- Accept: with the display forced off (or a stubbed 506 event), each tool prints the warning; with the display on, run_game + a gbplay
  screenshot still work unchanged.
- Status: done 843c6c2 (warning in run/record/perf tools). WK-CD2 ran with `gbplay perf` reporting display on, valid, 120-121 fps.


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

### [x] WK-104 [P1][M] Sports: ball frozen until GO (SP-02 bug) + kickoff lottery fix (SP-05) — 5f34080
- Area: sports · Owner: gameplay-programmer (+ game-designer ruling for (b)) · Source: WK-98 SP-02 + SP-05 (creative-director 2026-11-14)
- Evidence: (a) 4 of ~56 kickoffs logged a touch in STAGE_INTRO/COUNTDOWN; M6 stage 9: a stale-overlap touch drifted the ball to BLUE's
  spawn and BLUE scored an own goal 0.3 s after GO (`tools/out/sports/logs/m6.json` t 64.49 -> 66.64; M1 `logs/m1b.json` t 166.7/167.8).
  Cause: only Dropshot freezes its ball pre-serve; `Ball._physics_process` reads last step's `get_overlapping_bodies()` in every state.
  (b) 19/62 human-seat Rocketball goals (31 %) within 4 s of GO, 5/10 on BOX and BOWL; `tools/out/sports/evidence/sp_kickoff_goal_1p3s_sheet.png`
  (goal 1.3 s after GO); elevated 2v2 spawns are always nearer the ball, and CPUs usually hold them (`m2_rb2v2_box/play_143.png`).
- Impact: every Rocketball kickoff. Free goals feel unfair, and short rallies cut the mode's best loop. Fairness is the #2 WK-98 issue.
- Do: (a) freeze the soccer ball through STAGE_INTRO/COUNTDOWN, unfreeze in `on_combat_start` (mirror Dropshot), gate `Ball._drive_from`
  on a mode-set `live` flag, skip touches on the first physics frame after spawn. (b) re-measure kickoff goals on the current build
  first (§6.1: WK-95 made touches stronger), then A/B the CD's options; recommended "ref drop" (ball held at ~25 % court height, small
  random toss on GO) + keeper/midfield formation (spawns equidistant to the ball). Keep the 2.8 s restart. game-designer rules, DECISIONS entry.
- Accept: (a) 30 rendered bot kickoffs: 0 touches outside COMBAT, ball at GO = spawn ±1 px. (b) 40 rendered kickoffs (bots L3 + one
  human-style driver): goals within 4 s of GO ≤ 10 %; median CENTER PITCH rally 8-20 s; WK-93 recording of 3 kickoffs looked at.
- Commit (a) as soon as it passes. Do not hold the bug fix for the (b) ruling.
- Status: done 5f34080 for (a) (frozen until GO, verified again by WK-CD2) and the fair kickoff toss. (b)'s Accept is NOT met: the commit
  reported 22-26 % kickoff goals and blamed bot pathing; WK-CD2 (CD2-03) measured **3 of 10 goals within 3 s of GO, all by human-style
  seats** (`tools/out/cd2/rb/phase.json`, `rb/r016`-`r020`), so bot routing alone will not fix it. The (b) Accept moves into WK-108 (b2).

### [x] WK-105 [P1][M] Sports: ball strike, goal, tile and hole-fall sounds + hit reaction (SP-01) — 5f34080
- Area: sports | audio · Owner: sound-designer + gameplay-programmer · Source: WK-98 SP-01
- Evidence: 0 SFX on 88 ball touches in M3; no SFX within 0.6 s of any goal or point in any match; `AudioManager.SFX` has no ball, goal,
  crowd, whistle or tile keys; `Ball.gd` has no FX; Dropshot hole falls play the brawl `death` sting (8x in M4).
  `tools/out/sports/evidence/sp_goal_moment_center.jpg` (a goal = a silent tint plus text).
- Impact: every touch and every goal in the mode the owner flagged as most fun. The biggest felt gap in WK-98.
- Do: `EventBus.ball_struck(player, speed, is_power)` + `goal_scored(team, scorer, own)` (WK-106 consumes `goal_scored`). Build order,
  each step playable: (1) strike "thwock" pitched by after-speed + 2-3 frame squash + team-colour impact ring; (2) goal horn + crowd +
  net burst + trauma 0.4; (3) Dropshot crack / break crunch, point whistle + crowd; (4) sports hole fall = cartoon "whoop", no `death`,
  no KO blast; (5) rate-limited wall "tonk". CC0 sources, mix under the music. Power-shot hit-stop goes through `Juice._hitstop`: do not
  hand-roll a second timer (WK-90 owns the timer bug).
- Accept: rendered Rocketball + Dropshot match: a sports SFX within 1 frame of ≥ 95 % of touches; horn + crowd within 0.1 s of every
  goal/point; `death` never fires in a sports mode; a WK-93 recording frame shows squash + impact ring on a strike.
- Status: done 5f34080 (hole-fall puff, tile crack/break sounds and the master limiter followed in WK-121 a1ada05). Audio not judged by ear
  in WK-CD2.

### [x] WK-106 [P1][M] Sports: one goal banner naming the scorer or OWN GOAL, flash on every goal, team-coloured mouth flash, score pop (SP-03; supersedes WK-16) — 5f34080
- Area: sports | HUD · Owner: ui-ux-designer + gameplay-programmer · Source: WK-98 SP-03 + R-12 (WK-16, merged here)
- Evidence: 32/62 Rocketball goals (52 %) last touched by the conceding team, never said on screen; banner is always
  `GOAL!   RED n — m BLUE`. Bug: `SportsHUD._process` flashes only when `last_scoring_team` changes, so a team's second goal in a row has no
  flash (`tools/out/sports/evidence/sp_goal_no_flash_same_team.png` vs `sp_goal_double_headline.png`, the WK-16 stacked headlines). Goal
  mouth highlight is green for both teams (`sp_goal_moment_center.jpg`). `animate_scores` is a no-op. WK-16's original evidence:
  `tools/out/cd_audit/46_rocketball_3.5s.png`, `d53_contact.png`.
- Impact: "who scored?" on half of all goals. Own goals are the mode's comedy beat once the game admits to them.
- Do: touch credit in the mode (last touch per team; same-team touch within 3 s = assist). ONE banner per goal/point:
  `POGO SCORES!` + small `assist BILLY`, or `OWN GOAL! — BUTCH` with a "boing" sting. Names follow the WK-88 naming rule. Flash keyed off
  a goal counter. Mouth flash in the scoring team's colour. Score-digit pop. Expose per-player credit for WK-111 (end-screen stats).
- Accept (rendered): 5 goals in a row incl. same-team repeats and one own goal: each shows exactly one banner naming the scorer or
  "OWN GOAL", the flash fires on all 5, mouth flash in team colour; one Dropshot point shows the same single banner, nothing clipped by posts.
- Status: done 5f34080. WK-CD2: the GOAL! / POINT! banner names scorer + assist with a full-screen team flash (`tools/out/cd2/rb/r016`,
  `ds/d017`). Side effect to watch: its banner hold is the likely cause of the +0.47 s restart regression (WK-124).

### [x] WK-107 [P1][S] LONG HAUL crops both goals: shrink the court so it fits at the 0.60 sports floor (SP-04) — 834ecda
- Area: sports | levels · Owner: level-designer (JSON) + gameplay-programmer (load-time check) · Source: WK-98 SP-04
- Evidence: `levels/sports/long_haul.json` bounds 3600x1900. Sports framing = `runner.bounds` (`SportsMode.camera_framing`), clamped to
  `PartyMatch.CAM_MIN_ZOOM` 0.60 -> view 3200x1800, so ~200 px is cut each side AND ~50 px top/bottom (fit is 0.533 wide, 0.568 tall).
  `tools/out/sports/evidence/sp_longhaul_goal_cropped.png`, `m3_rb1v1cpu_longhaul/play_372.png`, `rec/wk98_rb_longhaul_2v2/sheet.png`.
  LONG HAUL is in the default `calm_ladder` rotation. Worst pacing too (61 s and 82 s rallies next to 2.3 s kickoff goals).
- Impact: both goals half off-screen on a default-rotation court; a ball in the net is half invisible.
- Camera ruling check (producer): the owner camera rules (`owner_2026-07-10_camera_rules.md`, DECISIONS 2026-07-10) set NO zoom-out floor
  ("zoom fits every clamped position"); the 0.60 clamp is a leftover of the rejected readability-floor lineage and now only feeds sports
  fixed framing. Lowering it for sports would not break the owner's rule (today's crop arguably does). Even so, prefer the geometry fix:
  no camera code touched (repeated owner pain area), goats stay ≥ 0.60 readable, and the smaller court shortens the grind.
- Do: shrink LONG HAUL to bounds ≤ 3200 x ≤ 1800 (NOTE: SP-04's "≤ 3350" is wrong: 1920/0.60 = 3200, and the 1900 height also crops),
  keep strict mirror symmetry and the flight gate (re-run the level-designer flight-required check). Add a load-time warning (or
  `tools/` validation) for any court whose fit zoom is below `CAM_MIN_ZOOM`; all other 10 courts pass by arithmetic (CORAL COVE 0.619).
  Fallback only if the level-designer says the shrink kills the court: derive the sports floor from bounds, with a DECISIONS entry and
  a goat-readability screenshot at ~0.53.
- Accept: LONG HAUL screenshot at 1920x1080 shows both goal back-walls and the ceiling/floor fully inside the frame; flight check passes;
  the load-time check prints nothing for all 11 courts.
- Status: done 834ecda (re-cut to 3200x1800, both goals on screen at 0.60, JSON only). The flat surround now visible at 0.60 -> WK-122.

### [x] WK-108 [P1][M] (+ sports bot stuck ~29/min vs 23 pre-WK-95: make bot 'danger'/out-of-arena look-ahead mode-aware in enclosed courts; keep supporter/ball targets below the ceiling) Sports bots: route around the ball, keep goal, (L4+) cross (SP-06) — ee80867
- Area: sports (bots) · Owner: gameplay-programmer (`InputBot` / `SportsMode.bot_objective`) · Source: WK-98 SP-06
- Evidence: a wrong-side bot flies straight at `behind = ball - to_goal*150`, through the ball, shoving it toward its own goal (CPU own
  goals M2 idx 2/3, M7b 6/8 own goals); supporters hold `own_goal.lerp(ball, 0.42)`, in front of the mouth, not in it: someone within
  500 px of the own goal only 52-60 % of own-half time (M2); no deliberate pass seen in any touch sequence.
- Impact: CPU teammates score on you; no defence to beat. 2v2 with a friend against CPUs is the most social format in the game.
- Do: (a) ball-avoid waypoint (offset perpendicular to ball->goal by ~1.6x(ball + body radius), prefer over the top; commit to `behind`
  only once the segment clears the ball); (b) keeper role for rank ≥ 1 with the ball in the own third (hold goal-mouth centre, challenge
  inside 400 px); (c) optional L4-5 cross. Keep `SUPPORT_HOLD_FRAC` behaviour (PROTECT). Re-measure §6.2/6.3 first.
- Deps: WK-95e landed (shares `InputBot.gd`); WK-104 landed (kickoff formation changes positions). Both done.
- **(b2) CD2-03 folded in (re-rank #5, director): kickoff goals with human-style players.** Evidence: CENTER PITCH 2v2 (3 human-sim + 1 CPU),
  10 goals, rallies 8.3, 4.3, 14.0, 15.4, 12.2, **2.9, 1.75, 1.9**, 9.3, 10.5 s game time; 3 of 10 within 3 s of GO, all scored by human seats
  (`tools/out/cd2/rb/phase.json`, `rb/r016`-`r020`). Median rally 8.8 s is in band. So this is a kickoff RULE / formation problem, not bot
  pathing. Do: game-designer A/B on the current build, measured with HUMAN-STYLE drivers (the CD2 HumanSim pattern, posting real per-device
  events), not only bots: the deep-dive's (c) keeper + midfield formation, or "first touch can't score" (ball dead until it crosses the centre
  line, or a goal within 1.5 s of GO is disallowed). DECISIONS entry. Commit (b2) separately from the routing work (own hunks).
- Accept: 10 bot-only 2v2 WK-93 recordings: CPU own goals ≤ 15 % of goals; supporter within 300 px of the goal mouth ≥ 70 % of
  own-third time; motion health (stuck/min) no worse than the post-WK-95e number (~29/min; pre-WK-95 23). **(b2):** 40 rendered kickoffs
  with at least two human-style seats: goals within 4 s of GO ≤ 10 % (game time from `phase_log.tick_s`, no screenshot bursts, see CD2-05);
  median CENTER PITCH rally 8-20 s; restart time unchanged or better (WK-124).
- Status: done ee80867 (routing, track-back, keeper role, L4+ cross; behind `SportsMode.wk108_bots`). The director closed it on a **partial**
  Accept. 32-run L3 batch (`tools/out/wk/WK-108_sports_bots.json`):
  - Own goals 24.9 -> 21.5 % (target ≤ 15 %, not met).
  - Kickoff goals (< 4 s) 32.3 -> 24.8 %, CENTER 29.5 -> 16.3 %, bots only.
  - LONG HAUL own goals 34.1 -> 14.8 %.
  - Keeper presence 12 % (target 70 %, not met).
  - Stuck/min 36.7 -> 42.5 (worse).

  Where the unmet parts went:
  - Bot half -> WK-108b.
  - The (b2) kickoff RULE with human-style seats was never run -> WK-131 (re-rank #6).

### [~] WK-109 [P2][S] Power shot gets real dynamic range: split the ball cap, trim the touch floor (SP-07) — attempted: WK-109b HEAVY BALL A/B 3be8064 NOT SHIPPED - M1 11.6 % vs <10 % and bot rallies >45 s 3.9 % vs ctrl 1.1 % (real, p<0.001); M2-M6 pass; switch GB_WK109B stays OFF; DECISIONS 2026-11-22
- **2026-11-21: WK-109b proposal HEAVY BALL** (docs/specs/wk109b_power_shot_2026-11-21.md): touch mass 1.0 on goat->ball touches, floor back
  to 500, power shot constant 2800; bars M1-M6 with OFF + paper best case. Phase 0 DONE 472c75f: rule 1 -> run HB (replay M1 7.7 %, M2 1435, M3 1.95, M5 37.6 %, M6 1.62); bars frozen. Director: arm
  stays HB per the pre-set rule (HB-K's wider M1 margin noted, not switched); per-seat M6 stays report-only. A/B after WK-201c + WK-164b.
- **2026-11-21: BUILT 4cef21d (switch OFF), BATCH HELD PRE-DATA (spec §16).** Pre-data chance-fail at the planned n: M1-M6 0.000 at the
  best case; guardrails as frozen fail an unchanged arm 0.90 (paper best 0.89, 315-run layout 0.54): G3 hum Wilson (b) 0.59 / (a) 0.21,
  G5 F 0.17-0.20, G1 bot >45 s count 0.22, G1 hum lower edge 0.14. Needs a ruling to restate those four before data (§16.4); then re-run
  the check (`harness/wk109b_chancefail.py`) and `mkjobs.py main 5 4`. Build b5af691 + harness on D:, seeds 711+/741+ reserved.
- **2026-11-22: A/B DONE (spec §16.6), two binding fails -> awaiting director ruling, default OFF.** Restated bars frozen 410a7ff; 252/252
  runs, build 01a94a4. M1 11.6 % vs < 10 % (hum 10.2 / bot 12.9); G1r bot long-rally rate x3.4 (30/771 vs 22/1947). M2 1581, M3 1.771,
  M5 33.3 %, M6 1.67, all other guardrails pass; bot goals/min 0.79x. §12 rule 3 = keep OFF, no continuation.
- **Re-rank #14: Next-10 #3, headless #3** (after WK-201c's ruling commits). If its rig includes THE BOX, WK-218b's court edit waits for it.
- **Re-rank #10: P1 -> P2, design-only.** Not shipped (A/B b1ca88b; DECISIONS 2026-11-16). WK-CD5 ships sports without it. Next step is a
  game-designer proposal rebased on the measured touch population (striker ~1000 px/s, ball v_in ~1400; audit §9.1). Two of the three
  levers touch PROTECTED constants: run `gottabounce-change-control`; if it needs the owner, it goes to "Needs a human" #5, not the loop.
  No build is pullable until that proposal clears. QA watch if it returns: THE BOX gate-drop goals (A2 12/62 vs 2/71).
- **A/B 2026-11-16: DON'T SHIP as specced** (docs/audit/2026-11-16_wk109_ab.md). Needs a redesign that lowers touch INPUT speeds
  (incoming-ball retention / striker-speed term = protected constants -> designer ruling). Also unexplained: more goals in the 1 s after the
  gates open with WK-109 on (THE BOX all-bot 12/62 vs 2/71).
- **Built 2b6963a, switch OFF** (R1-R8 pass rendered). A/B queued after the WK-135 phase-3 A/B (arms A0/A1/A2 via tune_wk109_*;
  env GB_WK109). Notes: streak barely reads at couch scale (wk109_trail_len_s); pop can cover a goat tag / the gate NOT YET! pop.
- Area: sports (feel) · Owner: game-designer (A/B ruling) -> gameplay-programmer · Source: WK-98 SP-07 · feel-protect: A/B before shipping;
  ball constants are mode-owned (INV-6)
- Evidence: super touches 1.5 % of Rocketball touches, after-speed 2400 (the cap) = only 1.3-1.5x the median normal touch (1630-1830);
  24-33 % of ordinary touches land within 100 px/s of the cap (`500 + 0.9 x ~900` / mass 0.6 ≈ 2000). No soft touch, no cannon moment.
- Impact: the super is meant to be THE move (GAME_ESSENCE; owner WK-95 ruling "super = attack"); in sports it is barely different.
- Do: re-measure §6.1/6.4 on the current build first. Then A/B: normal cap 2400, power-shot cap ~3200 only while `is_super_active()`
  (CCD stays on); `BALL_TOUCH_IMPULSE` 500 -> 350 keeping `BALL_DRIVE_GAIN` 0.9; streak trail + hit-stop (WK-105 signal) + "POWER SHOT!" pop.
- Deps: WK-105 (`ball_struck` signal, strike FX), WK-90 (hit-stop timer is real).
- Accept: touch-speed histogram < 10 % of normal touches near the cap; power shots visibly exceed it; median normal touch 1300-1600 px/s;
  DECISIONS entry; creative-director replay confirms a super header reads as THE big moment. Touch floor still moves the ball (PROTECT).
- Status: open. **Split at re-rank #7:** the cap / floor / streak trail / "POWER SHOT!" pop half runs now (Next-10 #8). It is measured in
  game time (touch-speed histograms), which is valid under software rendering, and `Ball.gd` is free (WK-135 reads it, doesn't edit it).
  The hit-stop garnish waits for WK-90, which is BLOCKED (GPU); it is not part of this pass's Accept. Lane S's measurement chain: after
  WK-131's A/B, and never measured at the same time as WK-108b. Files: `Ball.gd` + a mode-owned constants block (no `Juice.gd`).
- **Re-rank #9: Next-10 #3.** WK-131's A/B is done, so the only gates left are lane S (after WK-108b commits) and the headless queue: its A/B runs
  after WK-135 phase 3's, so one sports variable moves at a time. The hit-stop garnish stays BLOCKED (GPU).

### [x] WK-110 [P2][M] Sports tension: MATCH POINT / GOLDEN GOAL banners + GOALS rule stepper (SP-08) — 1d09784
- Area: sports | menus · Owner: game-designer + gameplay-programmer + ui-ux-designer · Source: WK-98 SP-08
- Evidence: M3 went 3-5 -> 6-5 through an 82 s rally at 5-5 with nothing on screen; the brawl MATCH POINT path (WK-41) is kill-driven
  and never fires in sports; RULES has only FORMAT + CPU SKILL (`tools/out/sports/09_rules.png`); `Tuning.sports_goal_target = 6`
  hard-coded (spec recommended 5 for 1v1, 7 for 2v2).
- Do (two halves, either can ship first): (a) MATCH POINT top banner at cap-1 via `_mp_banner`/`show_top`, GOLDEN GOAL on a cap-1 tie
  (+ crowd swell from WK-105); (b) `GOALS` stepper 3/5/7/10 in SPORTS rules (`GameConfig.rules_for`), per-mode memory (WK-07). WIN BY 2 optional.
- Accept: rules screenshot with the GOALS row; at 5-4 and 5-5 (cap 6) screenshots show "MATCH POINT — RED" and "GOLDEN GOAL".
- Status: open. On deck #2 after re-rank #6: lane S after WK-131 (`SportsMode.gd`); its RULES half touches `LobbySlot` / `GameConfig`.
  CD2 sports-showcase gap #3; it is the last showcase item after the power shot.

### [x] WK-111 [P1][M] Sports end screen: frame the winning team, panel to the lower third, per-player stat strip + MVP (SP-09) — b4eb885
- Area: sports | menus · Owner: ui-ux-designer + gameplay-programmer · Source: WK-98 SP-09
- Evidence: `tools/out/sports/evidence/sp_end_zoom_into_wall.png` (LONG HAUL: `MATCH_END_ZOOM` 1.1 punch on the representative winner =
  goal pillars + void, winners hidden behind the panel); `m6_rb2v2_bowl/end.png` (same on the bowl ledges); panel says only
  "RED WINS! / RED 6 — 4 BLUE".
- Do: for sports, frame the winning team bounds-clamped (zoom ≤ 0.92) + team-colour confetti; panel in the lower third; stat strip from
  WK-106 credit (goals, assists, own goals, power shots) + one MVP chip. End-of-match presentation only, not the in-play camera.
  REMATCH / CHANGE SETUP already work (keep).
- Deps: WK-106 (credit data) — done 5f34080.
- Raised P2 -> P1 (re-rank #5): WK-CD2 names it a creative-director fantasy gap, one of two things between sports and SHIP ("a
  winning-team celebration with stats"); the punch-zoom still lands on a wall. The owner flagged sports as the fun mode (WK-98).
- Accept: Rocketball and Dropshot end screenshots show the winning goats, no void, a stat row per player.
- Status: done b4eb885. Rendered evidence: `tools/out/wk/WK-111_rb2v2_*.png` and `WK-111_ds1v1_*.png`. The winning team celebrates in team
  colours. Per-player table: goals / assists / saves / touches / own goals, or Dropshot points / spikes. Also MVP, longest rally, winning
  goal, and a fresh-press button row. The couch read is re-judged in WK-CD3.

### [x] WK-112 [P3][S] CLOSED 2026-12-07: SCRAPHEAP (5eefee5) + HAMMER YARD (b4a1a63) out of the sports list; R2 code 590b4f9 kept, flags off - LADDER EXHAUSTED 2026-12-07 (both courts as shipped; back to designer; WK-273) - NARROWED 2026-12-07 -> measure-first QA on THE SCRAPHEAP + HAMMER YARD (spec docs/specs/wk112_sports_hazards_call_2026-12-07.md; stun premise false, DECISIONS) - was: Sports hazards knock and stun instead of killing; bombs off the kickoff lines (SP-10)
- Area: sports | levels · Owner: game-designer (ruling) + level-designer · Source: WK-98 SP-10
- Evidence: SCRAPHEAP recording: 12 `killed` in 30 s, players dead 4-18 % of COMBAT time; first goal 1.5 s after GO among bombs
  (`tools/out/sports/evidence/sp_scrapheap_sheet.png`); CRUSHER: 6/8 goals own goals (the crusher swats the ball back).
- Do: a sports seam (`SportsMode.on_hazard_contact` or a mode flag) so hazard kill becomes launch + stun; move bomb spawns off kickoff
  lines; chaos courts stay an opt-in rotation (`chaos_night`), default rotation stays calm. Brawl hazard behaviour byte-identical.
- Accept: SCRAPHEAP 30 s bot recording: dead fraction < 3 % per player; no goal in the first 3 s across 10 kickoffs; a brawl pendulum /
  bomb arena still kills (regression check).
- Status: open (on deck)
- Re-rank #17: **re-verify as a design call before any build.** CD13 played MINEFIELD (159 mine blasts, 26 goat KOs) as "long, chaotic
  rallies" (median point 14.9 s, 1/10 <= 4 s) and rated it SHIP. game-designer rules: still needed (which courts) or closed as
  superseded by play evidence. Runs alongside WK-114 (Next-10 #3).

### [x] WK-113 [P2][S] Sports legend off the scoring surface + a sports smash line (SP-11 + SP-22) — 5a74fa8
- Area: sports | HUD · Owner: ui-ux-designer · Source: WK-98 SP-11 (WK-15 follow-up) + SP-22 (merged)
- Evidence: `tools/out/sports/evidence/sp_ds_legend_covers_floor.jpg` (Dropshot rally 1: rule line + chips sit on the floor tiles, cracks
  hidden); Rocketball the same over the floor/trampoline (`tools/out/sports/07_rb_intro.png`). SP-22: smashes happen (16 in M4's 110 s) but
  the legend says only SUPER SMASH; nothing teaches that clearing the keeper opens the net.
- Do: in sports, dock the legend top-centre under the score bug, or fade it at the first ball touch or after 4 s, whichever first. Sports
  legend line: "SUPER-SMASH the ball (power shot) or a rival (clear them)".
- Accept: Dropshot frame at +2 s shows every floor tile unobstructed; stage-1 Rocketball screenshot shows the sports smash line.
- Status: done 5a74fa8. UX4 re-check (2026-11-15): docked top, but during live play the goal chip + two legend rows still span y 135-340 inside the court (`tools/out/ux/UX4_65`) -> follow-up WK-141.

### [x] WK-114 [P2][S] Sports courts unlock from sports play, not Brawl circuits (SP-12a) — f0373a0
- Area: sports | levels · Owner: level-designer (JSON only) · Source: WK-98 SP-12
- Evidence: `levels/sports_courts.json` gates HAMMER YARD behind `circuit:scrapworks` and MINEFIELD behind `circuit:mayhem_mile`;
  `Settings.is_court_unlocked` returned false for both on the WK-98 save. A sports-first group can never reach them.
- Do: change both gates to `sports_matches:N` / `sports_wins:N`, slotted into the existing tier order (BOWL `sports_matches:2`, CRUSHER
  `sports_wins:2`, SCRAPHEAP `sports_wins:3`). WK-112 should land first or together: these are hazard courts.
- Accept: eval on a fresh save after N sports matches: both courts unlocked; court-select screenshot shows them open.
- Status: open (on deck)
- Re-verified re-rank #17: still true on HEAD. CD13 (aa02180) found MINEFIELD "locked in this save (WIN MAYHEM MILE)" and had to launch
  it by eval, then rated it SHIP. `levels/sports_courts.json` still gates hammer_yard `circuit:scrapworks`, minefield
  `circuit:mayhem_mile`. **Next-10 #3, rendered now.** WK-112 no longer blocks it unless the game-designer's call says hazards must stun.

### [ ] WK-115 [P3][M] Three geometry-first Rocketball courts: PINBALL, SKY GOALS, TWIN NETS (SP-12b)
- Area: sports | levels · Owner: level-designer + game-designer · Source: WK-98 SP-12 · **widening (new content): `scope-check` first**
- Evidence: 5 of 8 Rocketball courts are the same 2800x1600 box with the same goal_zone; only the hazard or 2 mid bumpers differ.
- Impact: court variety is shallow, but the existing courts are fine to play. Depth-first: this sits below the sports polish above
  (producer lowered CD's P2 to P3).
- Accept: each new court passes the flight-required check and the WK-107 fit check; one 2v2 bot recording per court, rally median 6-20 s.
- Status: open

### [x] WK-116 [P2][S] Rally long tail on big courts (60-80 s grinds): measure after WK-104 + WK-107, then rule (SP-15) — 14ff3f6
- Area: sports (rules) · Owner: game-designer · Source: WK-98 SP-15
- Evidence: M3 LONG HAUL rallies 27.8, 61.3, 8.1, 19.4, 2.6, 8.5, 2.3, 2.4, 31.7, 12.8, 81.8 s; M1 CENTER had 31 s and 43 s; ball median
  y 1349 on LONG HAUL (hugs the floor). Match length 5.5 min (M3) vs 75 s (M6).
- Do: WK-104 removes the short tail and WK-107 shrinks LONG HAUL; re-measure first. Only if 45 s+ rallies remain: rule on a "sudden
  pressure" goal-mouth growth after 30 s without a goal (visible net extension + crowd chant), a springier sports floor, or LONG HAUL
  mid-field bumpers. DECISIONS entry. Otherwise Won't do with the numbers.
- Accept: 10 CENTER + LONG HAUL rallies, none over 45 s, median 8-20 s.
- WK-CD2 data: CENTER PITCH 2v2 rallies max 15.4 s, median 8.8 s (game time). **Dropshot watch (CD2 soft regression):** median rally 14.5 s
  (range 9-26 s, 11 points, SUNSET BEACH 2v2) vs the deep-dive's 10.7 s on the same court, the effect WK-98 §6.6 predicted from easier
  hovering under the ball. Monitor only: act (game-designer ruling) if the Dropshot median crosses ~20 s. Re-check in the same measurement.
- Status: open (unblocked: WK-104 5f34080 + WK-107 834ecda landed; measure LONG HAUL post re-cut + Dropshot before ruling). Re-rank #6:
  measurement only, no files, so it can run in any free lane. WK-CD3 re-judge (6) takes the Dropshot median. If CD3 also logs LONG HAUL
  rallies under 45 s, close this as Won't do with CD3's numbers.
- WK-CD3 (re-rank #7): **Dropshot watch cleared**: median 9.2 s polled / 9.8 s phase (range 3.6-25.7 s, 2v2), far under the ~20 s act
  line. CENTER PITCH median 5.7-7.0 s (short, not long: that is CD3-05, now in WK-131). CD3 took **no LONG HAUL sample**, so this stays
  open for one measurement: take it in WK-131's post-rule run, then close as Won't do or rule.
- **Re-rank #9: rule step (Next-10 #8).** The WK-131 A/B's LONG HAUL sample (§ "WK-116", `tools/out/wk/WK-131_ab_summary.json`) breaks the
  Accept:
  - LONG HAUL at gates T 3.0: median 9.6 s, max **83.8 s** (113 touches).
  - CENTER: 63.9 s (A1b) and 51.8 s (A3).
  - The medians are in band. **It does not close as Won't do.**
  - Next: a game-designer ruling (design now, outside the cap) between pressure goal-mouth growth after 30 s without a goal, a springier
    sports floor, and LONG HAUL mid-field bumpers. Then a DECISIONS entry, then a build in lane S after WK-109.
  - Dropshot stays cleared (WK-131 A/B Dropshot check PASS).

### [x] WK-117 [P3][S] Sports words, not brawl words: "KICK OFF!" / "SERVE!" / "PLAY!" (SP-16) — 5a74fa8
- Area: sports | menus · Owner: ui-ux-designer · Source: WK-98 SP-16
- Evidence: "BOUNCE!" at Rocketball kickoff (`tools/out/sports/m2_rb2v2_box/play_143.png`), "A FIGHT!" on court select (`06_courtselect.png`).
- Do: mode `display_name`-keyed strings. Do together with WK-43's copy half: Trials circuit select also says "FIGHT!" (same footer).
- Accept: kickoff, serve and court-select screenshots.
- Merged CD3-09 copy half (re-rank #7): the Dropshot lobby rules strip says "FIRST TO 6 GOALS" (`tools/out/cd3/ds_01_lobby.png`); it
  should say POINTS. Court select still says "A FIGHT!" (`rb_04_court.png`). Accept addition: a Dropshot lobby screenshot reading POINTS.
- Status: done 5a74fa8.

### [x] WK-118 [P3][S] (unverified) Short stick flicks may be ignored by the lobby carousel (SP-19) — 30fdade
- Area: menus · Owner: qa-playtester (re-check) -> ui-ux-designer · Source: WK-98 SP-19
- Evidence (unverified): two 120 ms pad-0 stick taps did not change the goat, 350 ms holds did (`tools/out/sports/03_lobby_p2.png` vs
  `04_lobby_p2b.png`). Likely a harness artefact: the axis was injected with no intermediate values.
- Do: re-test with a ramped axis injection (0 -> 1 over ~3 frames, held 80-150 ms). Build nothing unless it reproduces.
- Accept: a ramped 100 ms flick changes the goat on the first press, or Won't do with the result.
- Status: open (unverified). **Re-rank #10:** runs with WK-174 in WK-176's QA slot (Next-10 #4). Real-hand flick feel is "Needs a human" #3.

### [x] WK-119 [P2][S] Sports: team membership readable on the field (team-outlined tags + a CPU pip that stays) (SP-20 + UX4-09) — 225c9a5
- Area: sports | HUD · Owner: ui-ux-designer · Source: WK-98 SP-20 (WK-10-adjacent); UX4-09 merged and raised P3 -> P2 at re-rank #8
  (owner leans sports; a couch group cannot tell sides apart)
- Evidence: `tools/out/sports/m6_rb2v2_bowl/goal_03_2-2.png`: only P1/P2 pips show; in 2v2, "which blue is my CPU teammate?" is colour only.
  UX4-09: every tag uses the *goat's* colour (P1 pink, P3 orange, P2 blue) and nothing marks the team; green CPU ZIGGY is on BLUE and its
  **CPU tag disappears after kickoff** (`tools/out/ux/UX4_65` frame 2 has it, frame 5 and `UX4_69` don't) — a WK-10 regression in sports.
- Do: in sports only, outline every in-world tag in its team colour; keep a small team-coloured "ZIGGY · CPU" pip on bots for the whole
  match; find why the CPU tag drops after kickoff. The team-coloured body rim is WK-47's team variant (not here).
- Files: `PlayerPip.gd` / `PlayerPips.gd` (+ `PlayerPip.tscn`). Reads team from match config; no `SportsMode.gd` edit expected (if one is
  needed, after WK-135 or staged hunks).
- Accept: 2H+2CPU Rocketball screenshot 10 s into play (and one after a goal) shows team-outlined tags on all four and a CPU pip on both
  bots, team-coloured, sized like the P# pips.
- Status: **done 225c9a5** (WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open (on deck, top sports-readability item; pairs with WK-141's sports-legend half)

### [x] WK-120 [P2][S] Sports FORMAT defaults to 2V2 when 2+ humans join; optional "PARTY PICK" ribbon on Dropshot (SP-21) — bbe6996
- Area: sports | menus · Owner: ui-ux-designer · Source: WK-98 SP-21
- Evidence: Dropshot rallies stayed 6-22 s with 9-26 touches and no kickoff lottery across M4/M5 + 2 recordings (best rally quality in
  the game); 2v2 with friends vs CPUs is the most social format (WK-98 §2.7).
- Producer ruling: the card ORDER is owner-set (TRIALS, BRAWL, ROCKETBALL, DROPSHOT; see WK-13), so SP-21's reorder is Won't do. In
  scope: the Dropshot FORMAT default (Rocketball too is a ui-ux call; a FORMAT the players already set for that mode wins, per WK-07
  per-mode memory) and an optional ribbon, also a ui-ux call.
- Accept: 2 humans join a fresh Dropshot lobby -> FORMAT reads 2V2 (screenshot); a remembered 1V1 is kept.
- WK-CD2 confirmed in play: with two humans the sports lobby fell back to 1V1, CPUs NONE (`tools/out/cd2/27_after_holdB.png`); a third
  joiner flipped it to 2V2.
- Status: done bbe6996. UX4 rendered re-check: 3 humans auto-get 2V2 (`tools/out/ux/UX4_62`). PARTY PICK ribbon not built (optional, ui-ux call).
  Both are S, couch-visible, and touch the owner's original complaint surface.

### [x] WK-121 [P2][S] Master limiter (peaks ≤ −1 dBFS, were +10.4) + sports hole falls get a sand puff, not the KO freeze + Dropshot tile crack/break sounds — a1ada05
- Area: audio | sports · Owner: sound-designer + gameplay-programmer · Source: WEEKEND_LESSONS "master bus clips" + WK-105 follow-ups
- Files: `default_bus_layout.tres`, `Juice.gd`, `AudioManager.gd`, `EventBus.gd`, `Ball.gd`, `DropTile.gd`, CC0 Kenney impact samples
  (`assets/sfx/LICENSES.md`).
- Note: filed retroactively by the producer (re-rank #5); the work landed before a backlog entry existed. Closed on the commit plus the
  builder's peak measurement; WK-CD2 did not judge audio by ear. The numeric half of WK-79 (no SFX clipping) is partly covered by it:
  re-check, don't redo.
- Status: done a1ada05

### [x] WK-124 [P1][S] Sports goal-to-kickoff restart back to ≤ 2.8 s game time (PROTECT-list regression) — 540f863
- Area: sports · Owner: gameplay-programmer (+ ui-ux-designer: the scorer banner must still read) · Source: creative-director WK-CD2 §4 soft regression
- Evidence: Rocketball goal -> next GO = **3.27 s game time** (STAGE_END 1.41 + INTRO 0.81 + COUNTDOWN 1.06), from `tools/out/cd2/rb/phase.json`
  `phase_log.tick_s` (game time, not the screenshot-stalled wall clock). WK-98 PROTECT says 2.8 s. +0.47 s, probably the WK-106 banner hold.
- Impact: every goal and every point in the owner's fun mode: ~10 restarts per match, ~5 s of extra waiting each match. Small per goal, but
  the PROTECT list exists so the loop stays snappy.
- Do: find where the +0.47 s comes from in the phase log before changing anything. Prefer overlapping the WK-106 banner with STAGE_INTRO, or
  trimming the sports STAGE_END hold, over shortening the countdown. Sports-only path; brawl phase timings byte-identical.
- Deps: land after WK-108 (both touch `SportsMode.gd`) or stage hunks per item.
- Accept: 10 goals (Rocketball) + 5 points (Dropshot), game-time phase log: median goal -> GO ≤ 2.8 s; a burst shows the scorer banner fully
  readable (name + assist) before it leaves; brawl STAGE_END -> COMBAT unchanged (4.8 / 6.2 s designed).
- Status: done 540f863. Goal -> GO is now 2.67 s game time: a sports-only 1.2 s freeze and a fixed 0.4 s pop-in window. The goal banner
  rides over the reset and stays readable for 1.6 s. The PROTECT-list restart line is met again. WK-CD3 re-checks it in game time.

### [x] WK-131 [P1][M] Rocketball kickoff goals ≤ 10 % with human-style seats: a kickoff RULE, not bot pathing (CD2-03 carry-over) — 3c35d59
- **WK-131a BUILT 10c5c6a** (gates ON by default, rule 1). Remaining: the human-seat A/B (gates vs LIVE BALL vs formation, 40 goals/arm)
  when the batch slot frees; blind-read notes: the white hit-flash ghosts the padlock for 2-3 frames; at 480 px the bar is thin (art-director).
- Area: sports (rules) · Owner: game-designer (A/B + DECISIONS entry) -> gameplay-programmer
- Source: creative-director WK-CD2 CD2-03. Producer re-home, re-rank #6: this is WK-104 (b)'s Accept, which was folded into WK-108 as (b2).
  WK-108 closed (ee80867) without running it.
- Evidence:
  - CD2: 3 of 10 CENTER PITCH goals came within 3 s of GO, all scored by human-style seats. Rallies 2.9 / 1.75 / 1.9 s
    (`tools/out/cd2/rb/phase.json`, `rb/r016`-`r020`).
  - WK-108's bot-only 32-run batch: kickoff goals (< 4 s) 32.3 -> 24.8 %, CENTER 29.5 -> 16.3 % (`tools/out/wk/WK-108_sports_bots.json`).
  - No human-seat A/B has been run since.
- Impact: free goals in the owner's fun mode, on every kickoff. CD2 named two things between sports and SHIP: kickoff fairness and the
  end-screen celebration. The end screen is done (WK-111), so this is the last one.
- Do:
  1. Read WK-CD3's human-seat number first (CD3 re-judge 4). If goals within 4 s of GO are ≤ 10 %, close this as Won't do with the numbers.
  2. Otherwise, A/B with human-style drivers on the current build: the CD2 HumanSim pattern, real per-device events, game time only. Test
     "first touch can't score" (a goal within 1.5 s of GO is disallowed, or the ball is dead until it crosses the centre line) against the
     deep-dive's keeper + midfield formation.
  3. Write the DECISIONS entry. Brawl stays untouched.
- Deps: WK-CD3's measurement. Lane S runs it after WK-108b (both edit `SportsMode.gd`); otherwise stage hunks.
- Accept:
  - 40 rendered kickoffs with ≥ 2 human-style seats: goals within 4 s of GO ≤ 10 %, game time from `phase_log.tick_s`.
  - Median CENTER PITCH rally 8-20 s.
  - Goal -> GO restart still ≤ 2.8 s (now 2.67 s, WK-124).
  - PROTECT list unchanged.
  - A WK-93 recording of 3 kickoffs, looked at.
- Status: **done 3c35d59** (WK-CD4 rendered at 3.5 s: 0/18). Corrected at re-rank #9; superseded note: open. **GO (re-rank #7).** WK-CD3 §4 (CD3-02): with human-style seats, 5 of 19 goals (26 %, round-clock lower bound) or 3 of
  19 (16 %, whole-COMBAT upper bound) came within 4 s of GO, and every one was scored by a human seat or a human's team, so bot pathing is
  not the cause. Both bounds are above the 10 % line, so step 1 is done and step 2 starts. CD3 also measured the restart at 2.67 s on all 26
  restarts (PROTECT met).
  - Merged CD3-05: the CENTER PITCH rally median dropped to 5.7 s (polled) / 7.0 s (phase), below the 8-20 s band; most of the drop is the
    kickoff goals. Re-measure the median after the rule and only act (new item) if it is still under 8 s. Take WK-116's LONG HAUL sample in
    the same run.
  - Files: `SportsMode.gd` + an own `Tuning.gd` block. `SportsMode.gd` is held by WK-135 (S1/S3 ball-touch refund) until it commits: run
    the A/B in a scratch copy now, commit after WK-135 or with staged hunks. Next-10 #2, lane S (first in the sports measurement chain).
- **Re-rank #8:** spec landed f5709c7 (`docs/specs/wk131_kickoff_rule_2026-11-15.md`): **KICKOFF GATES** (`sports_kickoff_rule = 1`):
  ball-only goal-mouth gates shut for 3.0 s of live ball after GO; ranked above LIVE BALL and the keeper formation; A/B plan §5 (fits
  1 headless batch / 2 procs); SportsMode hooks §8. The art-director's gate brief is being written (`docs/briefs/kickoff_gate_2026-11-15.md`,
  uncommitted draft: cream-and-gold candy-stripe boom gate, code-drawn per the brief).
- **Re-sized S -> M** (spec §9 size note: "with the gate entity and art this is closer to M than S"). It spans four roles. Split when
  pulled: **(a)** rule + gate entity drawn per the brief + A/B + DECISIONS (gameplay-programmer, game-designer; M); **(b)** 3 gate SFX
  (sound-designer) + the one RULES-row line (ui-ux), S, may land right after (a). The A/B decides the arm; (b) only ships with GATES.
- Waits for: WK-135 to commit (`SportsMode.gd` hooks) and the headless slot (WK-135 holds it, WK-20d R1 is ahead in the queue).


## P0 — broken normal couch play (controls, joining/selecting, roster)

> **SYSTEMIC — input/device model** (C-01..C-07, C-10, C-14, R-01, R-02, R-03, R-32): one global action map, one
> shared focus cursor, devices by `get_connected_joypads()` order. Fix is the InputRouter + Herd Lobby chain
> (WK-03 -> WK-07), not more per-screen patches. Any new input bug: check whether the router already owns it.

### [x] WK-01 [P0][S] Pause = Start/Esc/P only; B never pauses; pause owner gating; swallow-until-release on resume — 933a77a
- Sources: C-01, C-02 (action-map part: `pause`, `menu_start`, `menu_view`, `menu_random`+R), C-19, R-01; partial C-06 (owner device gating only)
- Area: brawl/trials/sports (all live matches) · Owner: gameplay-programmer · Deps: none
- Evidence: tools/out/cd_audit/20_padB_midmatch.png, 55_padB_with_powerup.png; PartyMatch.gd:986-991 (pre-fix)
- Files (uncommitted, in working tree): project.godot, PartyMatch.gd, PauseMenu.gd/.tscn, InputHuman.gd, ControlsLegend.gd, PadGlyph.gd, CharacterSelect.gd
- Accept (rendered): mid-match pad B with `held_powerup` set -> `paused=false` and powerup activates; pad Start -> PAUSED;
  Esc -> PAUSED; P -> PAUSED; pad1 opens pause, pad0 A/stick ignored, pad1 A resumes; A-resume -> goat does not boost
  on the first 10 frames; B-resume -> no powerup fires; super held through pause is not fired by resume; legend shows
  START glyph. Screens `tools/out/wk/WK-01_*.png`.
- Status: done 933a77a (QA 8/8 rendered)

### [x] WK-02 [P0][S] Roster cap = 4 fighters; HUMANS up lowers BOTS; HUD hides unused cards — 933a77a
- Sources: R-03, C-15 (hide part + out-of-bounds `skins[i]`), D-17 (cap part — see Deferred for 6-8 players)
- Area: menus/HUD · Owner: gameplay-programmer · Deps: none
- Evidence: tools/out/cd_audit/11_humans2.png, 17_launch_1.5s.png, 25_victory_settled.png ("BILLY P5" wins); MatchHUD.gd:32-34 (VERIFY error)
- Do: `MatchConfig.MAX_FIGHTERS = 4` (= HUD corners); current CharacterSelect: raising HUMANS lowers BOTS so total <= 4,
  BOTS max = 4 − humans; PartyMatch clamps `bot_count` defensively; MatchHUD hides cards i >= players.size(). The
  stepper coupling is throwaway once WK-06 lands; the cap constant is not (lobby CPU tray reads it — this
  overrides the audit's "CPUs 0..8−humans").
- Accept (rendered): default Brawl = 1H+3CPU, 4 cards; HUMANS->2 shows BOTS 2 -> match has 4 fighters, no P5 tag; 1H+1CPU
  Brawl shows exactly 2 HUD cards, no ghost "P1" cards, no script error in the log; BOTS cannot exceed 4−humans.
- Status: done 933a77a (stepper coupling since replaced by the lobby CPU tray, fe2a99c)

### [x] WK-03 [P0][M] InputRouter autoload + device keys + simulated pads testable from gbplay — 1191757
- Sources: C-05 (infrastructure), C-06/C-07/C-10/C-26 (enablers), audit §E.8
- Area: tooling/menus · Owner: gameplay-programmer · Deps: WK-01
- Do: `src/core/InputRouter.gd` (autoload via `load()`): `device_key(e)` (`kb` / `pad:N` by EVENT CLASS, CC-3.2),
  `last_device_key`, `last_device_kind`, `joined` registry + `is_joined()`, `device_lost/device_found` signals from
  `joy_connection_changed`, `rumble(key, …)` stub, and **test hooks** `simulate_device_lost(key)/found(key)` for QA.
  Keys off events seen, never enumeration (simulated pads are not in `get_connected_joypads()`). Replace
  `PartyMatch._device_key` / PauseMenu's inline copy with the router. Parse gate (new class_name).
- Accept (rendered): via gbplay, keyboard + `gamepad` device 0/1/2 presses -> `eval InputRouter.last_device_key` reads
  `kb`, `pad:0`, `pad:1`, `pad:2` in turn; keyboard after pad 0 is `kb` (not `pad:0`); `simulate_device_lost("pad:1")`
  emits the signal (eval a counter). WK-01 pause gating still passes (regression).
- Status: done 1191757

### [x] WK-04 [P0][M] Each human is driven by exactly one device (`InputHuman.for_device`) — 1191757
- Sources: C-05, C-04 (match half), R-02 (match half)
- Area: brawl/trials/sports · Owner: gameplay-programmer · Deps: WK-03
- Evidence: InputHuman.gd:45-56 (enumeration order, overflow humans share keyboard, P1 = pad0 + keyboard)
- Do: `MatchConfig.human_devices: PackedStringArray` + `human_labels: PackedInt32Array`; `InputHuman.for_device(key)`
  scopes to exactly that device; PartyMatch spawn uses it when `human_devices.size() > i`; legacy any-device path
  ONLY when `human_devices` is empty (cold boot / QA harness); delete the "share the keyboard" overflow.
- Accept (rendered): set `human_devices=["kb","pad:0","pad:1"]` via eval + 3 humans, start Brawl; drive each device in turn
  and `eval` positions: keyboard moves only P1, pad0 only P2, pad1 only P3 (0 cross-moves over 3 trials each);
  cold-boot Arena.tscn still drives P1 from any device.
- Status: done 1191757 (0 cross-moves, rendered)

### [x] WK-05 [P0][M] Herd Lobby slice 1: press A/Enter to join, per-player panels, independent goat cycling — fe2a99c
- Sources: C-03, C-04, C-34 ("CHOOSE YOUR GOAT"), C-21 (lobby per-device repeat), R-02, R-24, D-28 (join intent), CC-4.1/4.2/4.8
- Area: menus · Owner: ui-ux-designer (layout/motion) + gameplay-programmer · Deps: WK-03
- Do: audit §E.2 data model (`GameConfig.lobby`), §E.3 EMPTY<->PICKING, §E.4 join/cycle/leave rows, §E.9 layout (4 panels,
  roster ribbon, header, footer), §E.10 join/cycle motion; `_input` routing by device, all panel controls
  `focus_mode=NONE`; per-device D-pad/LS repeat (0.40/0.09 s, hysteresis 0.5/0.3); auto-join the device that
  confirmed the mode card. Build as `scenes/ui/HerdLobby.tscn` + `LobbySlot.tscn`, **not yet routed** (old
  CharacterSelect stays live so the tree remains playable) — WK-06 swaps the route.
- Accept (rendered, launch the scene directly): E.13 steps 1-3 — Enter -> P1 [kb] PICKING; pad0 A -> P2 joins; pad1 A -> P3 joins;
  all three cycle simultaneously and each panel shows a different goat, no panel moved by another device; B on a
  PICKING slot -> EMPTY. Screens `tools/out/wk/WK-05_*.png`; ui-ux-designer verdict vs CC-4.x, CC-5.1, CC-8.1.
- Status: done fe2a99c (ui-ux verdict FIX -> must-fixes shipped as WK-81 f1a9fdd)

### [x] WK-06 [P0][M] Herd Lobby slice 2: lock/ready, exclusive goats, READY banner, Start proceeds, devices carry into the match — fe2a99c
- Sources: C-03, C-04, C-17 (delete shared tray focus), R-02, R-24, CC-4.3/4.4/4.5, E.5, E.6 (Trials variant)
- Area: menus · Owner: gameplay-programmer + ui-ux-designer · Deps: WK-04, WK-05, WK-02
- Do: PICKING<->READY, taken goats skipped + P-badge on roster medallion, same-frame lock tie -> lower slot wins + deny
  shake; READY banner (>= 0.35 s before proceed counts); BRAWL CPU tray on LB/RB · Q/E (0..4−humans) + solo hint "RB ADD
  A CPU, OR GRAB A FRIEND"; hold-B 1.0 s exit with ring; proceed compacts slots -> `human_count/human_devices/
  human_labels/skin_ids`. Trials variant (no CPU tray, "READY TO FLY!"). Sports keeps today's humans-first split
  until WK-27. Route ModeSelect -> HerdLobby; delete HUMANS/BOTS steppers, SettingsTray, `_pick_idx/_picked/_locked`,
  P1Flag, accept_override hack, ReadyPrompt. KILLS/LIVES/SKILL use MatchConfig defaults until WK-07.
- Accept (rendered): E.13 steps 4, 5, 7 — P3 cannot land on P2's locked BUTCH (medallion wiggles); B un-readies then leaves;
  banner appears only when all joined are READY; pad1 Start -> ArenaSelect -> match where pad0 drives only P2's goat,
  pad1 only P3's, keyboard only P1's (eval positions); solo: Mode -> A (lock) -> A/Start (go) = 2 presses; 1H+0CPU
  shows the amber hint, never a dead end; Trials + Rocketball still launch. Screens `tools/out/wk/WK-06_*.png`.
- Status: done fe2a99c (old CharacterSelect deleted; route swapped)

### [x] WK-81 [P0][S] Herd Lobby review must-fixes (ui-ux-designer verdict FIX, docs/audit/2026-11-14_lobby_review.md) — f1a9fdd
- Owner: gameplay-programmer (lobby builder) · Deps: WK-06 · Do together with WK-07.
- (1) ModeContextChip sizes to text, grows leftward (ROCKETBALL overflows); (2) shared glyph rule per amended CC-1.6;
  (3) pad type label (XBOX/PLAYSTATION/GAMEPAD) not Godot device id, rumble on join, panel pulse on idle press;
  (4) empty slot = dark well, not see-through glass; (5) flair row: icon not word, 28 px text, short names, arrow gap;
  (6) lift "PRESS A TO JOIN" above the READY banner; (7) fade arrows on READY panels; (8) GO press during banner
  guard gets a tick + banner pop. Bug: Start launches while another player has RULES open — block GO while open.
- Accept: re-review by ui-ux-designer from fresh 1920x1080 captures + a motion burst; Ship verdict.
- Status: done f1a9fdd (also closes lobby review L1 and L13). Review "later" items L2-L12 folded below — see Coverage index.

### [x] WK-07 [P0][M] Herd Lobby slice 3: RULES panel, lobby survives round trips, CHANGE SETUP, per-mode rule memory — f1a9fdd
- Sources: C-17, C-25 (Stepper B reverts), C-29, R-13, R-16, R-26, CC-4.6/4.7, CC-10.3, E.7
- Area: menus · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-06
- Do: View/Tab opens RULES modal owned by the opener (BRAWL: CPUs, CPU SKILL, KOs TO WIN, LIVES; SPORTS: FORMAT,
  CPU SKILL), "P2 IS SETTING RULES" chip for others; always-visible rules summary bar; Stepper: A commits, B reverts;
  remembered rule set **per mode**; `GameConfig.lobby` persists Back-from-ArenaSelect (all READY), CHANGE SETUP
  (PICKING with goats + devices), REMATCH; add CHANGE SETUP to Pause; QUIT TO TITLE clears.
- Accept (rendered): E.13 step 6 (back from ArenaSelect -> all three still READY on the same devices); pad0 Tab/View opens RULES,
  pad1 input ignored inside it; edit KOs 10->7 then B -> reverts to 10; play Rocketball then open Brawl -> CPUs still
  3 (no leak); Pause -> CHANGE SETUP lands in the lobby with picks kept. Screens `tools/out/wk/WK-07_*.png`.
- Status: done f1a9fdd (rendered at 1920x1080; RULES = Duck-Game panel flip per lobby review spec, not a modal)

---

## P1 — obviously amateur next to Smash / Duck Game / TowerFall

> **SYSTEMIC — identity** (C-08, C-09, R-04, R-05, R-17, D-03, D-06): colour, tag and CPU labelling are driven by slot,
> not by the goat. WK-08 lands the shared `player_color()` first; every later identity item reads it.
> **SYSTEMIC — two visual languages** (R-11, R-22, R-28, R-12): in-match panels are dark-navy dev-look; WK-34/35 own it.

### [x] WK-86 [P1][S] Powerup spawners follow the loaded stage (every mode has used Islands Void's three points since July) — 4d5d356
- Area: brawl | sports | trials · Owner: gameplay-programmer (fix) + game-designer (no-spawner intent) · Source: creative-director WK-CD1 (CD1-01)
- Evidence: eval in a live Rocketball match: `_pu_director.points = [(480,900),(2810,600),(5100,780)]` (= `levels/islands_void.json`)
  while `_pu_points = []`; live bubbles at (480,908) and (5100,777). Same points in Dropshot ((2810,607), outside its 0..2800 court)
  and Trials ((480,902)). Frames: `tools/out/cd1/rb_edge_crop.png`, `36_crop_edge.png` (bubble outside Rocketball's right wall),
  `sheet_ds.png` f000/f001, `47_trials_flying.png` + `48_trials_after.png` (`ball_storm` on a bush in Trials lesson 1, P2 grabbed it).
- Impact: every match in every mode. Brawl's 94 hand-placed spawner layouts have never fired; x=5100 is beyond most blast lines.
  Sports/Trials get bubbles they were never designed for. Not a weekend regression (code dates from a8de63c / 9fafa66).
- Root cause: `PartyMatch._ready()` loads `LEVEL_POOL[0]` as a placeholder, `_pu_director.setup(self, _pu_points)` captures that
  array; every later `_load_stage()` rebinds `_pu_points` to a NEW array the director never sees.
- Do: push the stage's points into the director on every `_load_stage()` (or have the director read them in `reset()`).
  game-designer confirms "no spawners = no powerups" for sports courts and Trials courses.
- Accept (rendered): after a stage change in Brawl, eval `_pu_director.points` equals that arena JSON's `powerup_spawners` on 3
  arenas, with a bubble screenshot at an arena-specific point; Rocketball, Dropshot and Trials lesson 1 show 0 bubbles over 60 s
  (or the game-designer's ruling); no bubble outside the camera bounds. The 94-arena re-check rides on WK-57.
- Status: done 4d5d356. WK-CD2 verified: no bubbles in sports or Trials; Brawl bubbles inside each arena's own layout.

### [x] WK-08 [P1][S] One player = one colour = their goat's colour, everywhere — 4e7caf6
- Sources: C-08, R-04, D-03 (design audit rated P0)
- Area: HUD/brawl · Owner: gameplay-programmer · Deps: none
- Evidence: tools/out/cd_audit/17_launch_1.5s.png, d23_brawl_play/f016_SCOREBOARD.png, d23_contact1.png ("P5 SURVIVES!" purple), 25_victory_settled.png
- Do: shared SKIN_COLORS table (CharacterSelect.gd:17-30 values) in `PlayerIdentity.gd`/CharacterProfiles;
  `PartyMatch.player_color(i)` from `players[i].skin`; replace every `PLAYER_COLORS[i]` read (HUD rims, tags, banners,
  FIRST BLOOD, match point, EdgeIndicators chevrons, ScoreScreen, VictoryScreen). Sports team skins follow automatically.
- Accept (rendered): P1=BUTCH(blue), P2=POGO(pink) + 2 CPU: name tag at pop-in, an off-screen chevron, a stage banner, the
  ScoreScreen row and the Victory row are blue for P1 and pink for P2 (5 screenshots).
- Status: done 4e7caf6

### [x] WK-CD1 [P1][M] Creative-director cold playthrough of the integrated build (recurring) — done, doc docs/audit/2026-11-14_cd1_playthrough.md
- Source: WEEKEND_LOOP step 6 (every ~6 items; 10 done since seeding) · Owner: creative-director, then producer re-rank
- Area: all · Deps: WK-09, WK-11, WK-12 landed (WK-80 if it lands first) · uses the game slot
- Do: fresh-eyes run vs GAME_ESSENCE: Title -> Herd Lobby with kb + 2 simulated pads -> RULES flip -> Brawl match to Victory ->
  REMATCH -> CHANGE SETUP; one Trials and one Rocketball launch. Report new findings as R/D-style entries with screenshots
  in `tools/out/wk/CD1_*.png`; explicitly re-judge the lobby (WK-05..07/81) and identity (WK-08/10) as a player would.
- Accept: findings file in `docs/feedback/cd_2026-11-14_weekend1.md` (or similar) + producer re-rank committed before Next-10 item 1 is pulled.
  Next instance WK-CD2 after Next-10 item 6.
- Status: done, doc docs/audit/2026-11-14_cd1_playthrough.md (the doc itself is in ccf1ed1; this re-rank is not committed yet).
  Verdict: front end / couch input SHIP (owner's pause-on-B and 2-pad character-select complaints verified FIXED on 3 devices),
  Brawl in motion FIX. No regressions. New findings CD1-01..06 -> WK-86, WK-20a (expanded), WK-87, WK-88, WK-17, WK-89.
  Re-judged: WK-82, WK-21/41, WK-37, WK-85, WK-43 (notes added on each).

### [x] WK-CD2 [P1][M] Creative-director cold playthrough #2 (recurring) — aa78b3e
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank · Area: all · uses the game slot
- Deps (re-rank 2026-11-14 #4): WK-95e landed (its feel sign-off (e) folds into this run), WK-104/105/106 landed, WK-20a ruling written.
  WK-25 is NO LONGER a dep (CD2 is overdue: 19 items since WK-CD1). Item (1) is judged with WK-23/24 and says whether WK-25 is still
  needed as designed. WK-98 findings are ranked (done).
- Do: the same 3-device cold run as WK-CD1 (pad + kb + pad, full default Brawl to Victory, REMATCH, one 3-lives stage, one
  Trials + one Rocketball + one Dropshot launch). Re-judge specifically: (1) can you tell who KO'd whom from the screen alone
  (WK-23/24); (2) does the score economy still let a CPU beat three humans (WK-20a ruling + any WK-20c change); (3) measured
  STAGE_END -> next COMBAT time against the WK-21/41 budget; (4) powerups appear only where each arena placed them (WK-86);
  (5) normal flight steers and the super reads as an attack, for humans and bots (WK-95, owner ruling); (6) pendulums smash and
  swing with weight, players draw over the black hole (WK-96/97); (7) one Rocketball + one Dropshot match judged against the
  WK-98 findings: kickoffs (WK-104), goal sound + banner (WK-105/106), the PROTECT list, and the WK-98 §6.6/6.7 re-checks (Dropshot
  rally length vs 10.7 / 14.5 s; bot aim smoothness). Use WK-93 recordings for (1), (5), (6) and (7).
- Accept: findings doc in `docs/audit/` with screenshots under `tools/out/cd2/` + producer re-rank before Next-10 item 8 is pulled.
  Next instance WK-CD3 ~6 items later.
- Status: done aa78b3e, doc `docs/audit/2026-11-14_cd2_playthrough.md`, evidence `tools/out/cd2/`, recordings `tools/out/rec/cd2_*`.
  Verdict FIX, much closer than CD1: flight SHIP (WK-95/95e(e) closed), front end + couch input SHIP, sports one kickoff fix + an end screen
  from SHIP, Brawl FIX on pacing and score economy (WK-20a is the critical path). Owner check-in asks WK-94/95/96/97 verified FIXED, WK-98
  agreed. No functional regressions. New findings: CD2-01 -> WK-123 · CD2-02 -> WK-123 · CD2-03 -> WK-108 (b2) · CD2-04 -> WK-125 ·
  CD2-05 -> tooling lesson (Measurement validity note above; no game item) · CD2-06 -> WK-35. Soft regressions: restart 3.27 s -> WK-124;
  Dropshot rally 14.5 s -> watch in WK-116. Watch item: bot orbit loops -> WK-126 (unverified). Re-judged: 20a, 21/41, 25, 37, 85, 86, 87,
  88, 42, 13, 120 (notes on each). Producer re-rank #5 done (this file).

### [x] WK-CD3 [P1][M] Creative-director cold playthrough #3 (recurring) — ee892a5
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank · Area: all
- Uses its own port (WK-130) and plays a **pinned snapshot**: `git archive <start hash>` into its scratchpad. Record the hash in the doc and
  delete the snapshot afterwards (disk hygiene). That way parallel lanes can keep committing without their working-tree edits leaking into
  a CD3 relaunch.
- When: Next-10 #1 after re-rank #6. It is overdue: 14 deliverables have landed since CD2 (the loop cadence is ~6).
  - Start the moment WK-128 commits. It is S and in flight, and its spec §9 CD feel check folds in here. If WK-128 ends `[~]`, start anyway.
  - Do not wait for WK-53. If the bleat commits before CD3's Brawl session, judge ghost T15 Q5 with sound. Otherwise mark Q5
    "pending WK-53" in the doc.
- Re-judge specifically (same 3-device cold route as CD2):
  1. **Brawl pacing after WK-127 + WK-20c + WK-25.** Compare against CD2: stage length (CD2 human-sim median 11.6 s; WK-127 bot batch
     8.4 -> 13.8 s), first-death time, CPU share (CD2 10-6-4-2) and dead-frame share (CD2 P1 48 %). Can you read every score change on
     screen from the +1 / OOPS pop? Self-KO now costs 0 by default: does the winner match who fought best?
  2. **Ghost goats (WK-37b).** The spec's T15 felt pass (`docs/specs/wk37a_ghost_goats_2026-11-14.md`), plus T12/T13 human-sim if time
    allows. Is the dead half of the evening now fun? Are the ghosts clutter, or too faint on wide cameras (feeds WK-37c)? Take the T14
    frame-time number only in a SOLO window, otherwise skip it.
  3. **Flight School (WK-123).** Can a newcomer clear lessons 2-4 without firing a super? Is co-op lane blocking gone (decides whether
     WK-123b is still needed)? WK-128's fuel feel check (tapping and wall farming closed; does flight still feel generous?).
  4. **Rocketball kickoff goals with ≥ 2 human-style seats**, in game time. This is the go/no-go number for WK-131. Also: restart time
     (WK-124, 2.67 s), CPU-teammate own goals (WK-108b baseline), the sports end screen (WK-111).
  5. **Dropshot rally median** (WK-116 watch: CD2 14.5 s, act above ~20 s). Add a LONG HAUL rally sample if time allows.
  6. **Bots:** orbit loops at --follow zoom (WK-126, unverified) and the_ascent top-tier hopping (WK-127b).
  7. **Look baseline:** gap #4 as it stands, for WK-34 / WK-122 / WK-66a / WK-85. Navy panels, mint fill, sports letterbox, nets.
- Numbers: game time only (`phase_log.tick_s` / `round_stats`), never wall clock across screenshot bursts (CD2-05). Motion from WK-93
  recordings.
- Accept: findings doc in `docs/audit/` with screenshots under `tools/out/cd3/`, every finding mapped to a WK id or merged, then producer
  re-rank #7.
- Status: done ee892a5. Verdict FIX, close to SHIP (front end SHIP, sports SHIP-adjacent, Flight School SHIP, ghosts deliver). Biggest
  gap: Brawl pacing on MEADOW MILE. CD3-01..09 triaged at re-rank #7 (see the Coverage index). Next: WK-CD4.

### [x] WK-CD4 [P1][M] Creative-director cold playthrough #4 (recurring) — 469b93e
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #9 · Doc: `docs/audit/2026-11-15_cd4_playthrough.md`
- Ran on a pinned snapshot at eedaa65. The 3.5 s gate time (3c35d59) landed after the pin, so CD4 approximated it with a runtime knob, without
  3c35d59's GoalZone latch tweak.
- Status: done 469b93e.
  - **Verdict:** front end, sports and Trials SHIP. Brawl is a FIX. No P0 / P1.
  - **Brawl vs CD3:** human self-KO 33-49 % -> 23 %; opening self-KOs 0; first death 2.8 -> 4.2 s; median stage 8.4 -> 10.1 s (12 s not met);
    super 65 % of credited KOs.
  - **Rocketball at 3.5 s:** 0/18 goals within 4 s of GO; rally median 10.2 s.
  - **Biggest problem:** the fixed MEADOW MILE order and the Islands Void lawn -> WK-153.
  - CD4-01..09 were triaged at re-rank #9 (Coverage index).
  - **Not judged** (carried to WK-CD5): audio by ear, WK-136 re-light feel, WK-135 refund feel, Dropshot beyond the lobby + WK-66c tape,
    CC-10.2, WK-28b.

### [x] WK-82 [P1][S] Lobby hold-B exits only from a B press that changed nothing; 6 px ring — 4d5d356
- Source: ui-ux-designer lobby review L8 (docs/audit/2026-11-14_lobby_review.md); producer code re-check 2026-11-14
- Area: menus · Owner: gameplay-programmer · Deps: none
- Evidence: HerdLobby.gd:509-540 (`_on_back_press` arms `_hold_b` on EVERY B, including the press that un-readies or leaves
  a slot; `_tick_hold_b` exits for everyone at 1.0 s). Code-verified, rendered repro not yet captured.
- Impact: a READY player who holds B to un-ready (a natural "wait, change goat" gesture) ejects all 4 players from the lobby.
  Couch-visible, front-end flow, the exact "nonsense controls" class the owner complained about.
- Do: count the hold only from a B press that did not change any slot state (a device with no slot, i.e. never joined or
  already left); a press that un-readies or leaves never arms the ring, even if held. Ring stroke 6 px (now ~3 px) per CC-8.1.
- Accept (rendered, 3 joined): READY P2 holds pad B 2 s -> P2 un-readies, lobby stays, no ring; P2 releases and holds B again
  from PICKING -> leaves the slot only, no ring; P2 (now slotless) presses and holds B 1.0 s -> ring fills (6 px) -> exits; a
  B tap with nobody joined still backs straight out. Screens `tools/out/wk/WK-82_*.png`.
- WK-CD1 re-judge (`tools/out/cd1/39_lobby_after_B.png` -> `40_after_holdB.png`): a device that has ALREADY LEFT can still hold B
  1.5 s and throw a still-PICKING player back to mode select (lobby `[EMPTY, pad:1 PICKING, EMPTY, EMPTY]`). CD proposed counting
  hold-B only from a joined device, or only when no other slot is joined.
- Decision (director 2026-11-14): KEEP the Smash convention — a slotless device holding B 1.0 s exits the lobby for everyone
  (Smash Ultimate behaves this way). The CD's case above is **accepted risk, not a bug**; do not add it to the Accept line.
  The fix stays scoped to presses that un-ready or leave never arming the ring.
- Status: done 4d5d356
- Record note (WK-225, 2026-11-21): Accept step 2 ("holds B again from PICKING -> leaves the slot only, no ring") is
  **superseded by WK-225**: a tap from PICKING leaves (on the release), and a hold fills the ring and backs out to mode
  select with every seat kept. Step 1 (READY hold 2 s = un-ready only, no ring), step 3 (unseated hold exits) and step 4
  (empty-lobby tap exits) are unchanged. The director's Smash-convention decision stands.

### [x] WK-09 [P1][S] Pause finish: hold-to-confirm RESTART/QUIT, "PAUSED · P2" header with goat head, context line — 5926f10
- Sources: C-18, R-09, C-20 (header/context; CONTROLS entry lands with WK-33), C-06 (header part), CC-6.1, CC-7.2
- Area: menus · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-01, WK-08 (colour); owner->player label via WK-04 (fallback kb->P1)
- Evidence: tools/out/cd_audit/29_quit_confirm.png, 30_after_quit.png, 31_back_at_menu.png (QUIT never fired; `_arm_gen` advances on press AND release)
- Do: `HoldButton` component (0.9 s, radial fill in owner colour, rising ticks, early release drains); replace the
  "REALLY?" double-press; header "PAUSED · P#" + portrait in owner colour; sub-line mode · arena · score.
- Accept (rendered): hold A 1.0 s on QUIT -> menu; release at 0.5 s -> still paused, ring drained; mashing A x6 never quits;
  pad1 pauses -> header reads P2/P3 per label in that goat's colour. Screens `tools/out/wk/WK-09_*.png`.
- Status: done 5926f10. WK-CD1 re-check: tap does nothing, 1.3 s hold confirms; PAUSED · P1 with goat head (`tools/out/cd1/22_pause_p1.png`, `24_restart_tap.png`).

### [x] WK-10 [P1][S] Persistent P# pip over every human; bots tagged CPU — 4e7caf6
- Sources: C-09, R-17, R-05 (pointer part), C-15 (label part), CC-8.3
- Area: HUD/brawl · Owner: gameplay-programmer · Deps: WK-08; uses `human_labels` from WK-04 when present
- Evidence: tools/out/cd_audit/21_after_resume.png (no tags after intro), 45_rocketball_1s.png (bot tagged "P2"), d56_contact.png
- Accept (rendered): 2H+2CPU Brawl at 10 s into combat: both humans show a 28-32 px "P#" pip in goat colour (~70 % alpha),
  full alpha 1 s after respawn; bots show "CPU" during intro only; HUD cards for bots read "CPU", never "P3".
- Status: done 4e7caf6 (also closes lobby review L11)

### [x] WK-11 [P1][S] End-screen input gate (fresh presses only, arm >= 1.0 s) + shared menus ignore unjoined devices — 5926f10
- Sources: C-14, C-06 (shell part), CC-3.3, CC-10.2; resolves D-09 "FLY skips" conflict (a FLY press only counts if it began after the screen appeared)
- Area: menus · Owner: gameplay-programmer · Deps: WK-03 (joined filter needs WK-06 for real data)
- Evidence: VictoryScreen.gd:234-235/311 (fast-forward arms instantly), PartyMatch.gd:74/849-850 (code, VERIFY rendered)
- Accept (rendered): hold pad A through the winning KO -> Victory does not REMATCH and ScoreScreen tally is not skipped;
  a fresh A after 1.0 s works; an unjoined pad2 cannot press REMATCH once a lobby exists.
- Status: done 5926f10. WK-CD1 re-check: unjoined pad 2 A ignored on Victory, P3 A started the rematch.

### [x] WK-12 [P1][S] First impression: every brawl arena gets a painted backdrop (Grassy Expanse first) — 4ba5d88
- Sources: R-08 (+ STATUS "grass arenas without a backdrop_painting show a plain sky")
- Area: art/brawl · Owner: level-designer · Deps: none
- Evidence: tools/out/cd_audit/17_launch_1.5s.png, 18_launch_3s.png, 26_rematch_1.5s.png vs 22_now.png
- Accept (rendered): screenshot Grassy Expanse at BOUNCE! shows the meadow painting, not flat grey-blue; grep confirms
  every brawl level JSON has `backdrop_painting`; spot-render 5 previously-bare arenas.
- Status: done 4ba5d88. WK-CD1: "better than described" — meadow sky on Grassy Expanse (`tools/out/cd1/12_launch_3.png`).

### [x] WK-13 [P1][S] Mode select: BRAWL default focus, equal card heights, player-count chips — b2ac978
- Sources: R-18, D-29, C-35 · **OWNER-RULED**: card ORDER is owner-set (TRIALS, BRAWL, …) — keep it, change focus only
- Area: menus · Owner: ui-ux-designer · Deps: none
- Evidence: tools/out/cd_audit/03_modeselect.png; WK-CD1 2026-11-14: still defaults to TRIALS (carried over unchanged); WK-CD2: still TRIALS;
  WK-CD3: still TRIALS (`tools/out/cd3/02_after_play.png`)
- Accept (rendered): fresh save -> ModeSelect focus on BRAWL; after playing Trials, focus = last-played; all 4 card art panels
  same height; chips read e.g. "2-4 VERSUS", "1-4 CO-OP", "1V1 / 2V2"; Trials has a "SOLO / CO-OP" sub-label.
- Status: done b2ac978. UX4 rendered re-check: lands on BRAWL, equal heights, count chips, wraps (`tools/out/ux/UX4_12`, `UX4_14`).

### [x] WK-14 [P1][S] Focus is singular: style swaps on focus, no permanently "primary" button — ab11c61
- Sources: C-13, R-21, CC-5.1
- Area: menus · Owner: ui-ux-designer · Deps: none
- Evidence: tools/out/cd_audit/30_after_quit.png (QUIT focused, RESUME still green)
- Accept (rendered): screenshots with focus on the LAST button of Title, Pause, Victory, Sports end row, Trials end row: exactly
  one element looks focused in each (shared `FocusRow` helper replaces the three `_set_focus` copies).
- Status: done ab11c61. UX4 re-check: title/pause pass. Two surfaces still break the grammar: victory screens' unfocused buttons read as disabled (WK-139) and the RULES value pills are all green (WK-143).

### [x] WK-15 [P1][S] Teach the goal: controls legend on every mode's stage 1, rule line, honest BRAWL tagline — a4955e7
- Sources: C-12 (legend part), D-13a, D-04 (messaging part), CC-11.1
- Area: HUD · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-01 (legend glyphs)
- Do: legend out of the `wants_scoreboard()` gate, mode chips (Sports "HEADBUTT the ball", Trials "LAND on the pad");
  stage-1 StageIntroCard rule line "SMASH 'EM OFF-SCREEN · FIRST TO 10 KOs"; BRAWL tagline -> "Smash 'em off-screen.
  First to 10 KOs."; stage banner leads with KOs, survivor as sub-line.
- Accept (rendered): stage-1 screenshots of Brawl, Trials, Rocketball, Dropshot each show the legend; Brawl intro shows the rule line.
- Status: done a4955e7 (4-mode stage-1 screenshots). Sports follow-up: the legend sits on the scoring surface -> WK-113 (WK-98 SP-11).

### [>] WK-16 [P1][S] Sports: one goal/point banner, not two stacked headlines — merged into WK-106
- Sources: R-12 · Evidence (carried into WK-106): tools/out/cd_audit/46_rocketball_3.5s.png, d53_contact.png
- Status: superseded by WK-106 (WK-98 SP-03 raised its scope S -> M: scorer / OWN GOAL credit, flash on every goal, team-coloured
  mouth flash, score pop). Its Accept line lives in WK-106. Do not pull WK-16 separately.

### [x] WK-17 [P1][S] Bundle a real display font (OFL) — NOT blocked (DECISIONS ruling b) — 5672f04
- Sources: C-32, R-10, CC-12.3, STATUS "real FONT", lobby review L10
- Area: art/menus · Owner: ui-ux-designer (pick) + art pipeline (import) · Deps: none
- Do: OFL rounded heavy face (Fredoka / Baloo 2 ExtraBold / Lilita One) + licence file in `assets/fonts/`; theme default
  font replaces the SystemFont chain; check MenuCard auto-shrink and long labels.
- Merged CD1-05 (creative-director WK-CD1, P3/S): Herd Lobby small text (flavour lines, NONE/flair row, rules summary bar) uses a
  dark-brown outline on dark-brown text (`outline_size` 4-12 in `LobbySlot.tscn`) that fills in the counters of e/a/g and reads
  muddy at couch distance (`tools/out/cd1/05_crop_lobbytext.png`); the lobby is also a second type style beside the system-font menus.
  Drop the outline on dark-on-light body text (or use a light outline) when the bundled face lands — no fake-bold outlines.
- Accept (rendered): Title, Lobby/CharacterSelect, Pause, ScoreScreen, Victory screenshots all render the bundled face; no text overflow;
  a 1080p lobby crop of a flavour line + the rules summary bar shows open letter counters (no same-colour outline).
- Status: done 5672f04 (Lilita One display + Fredoka body via theme; ui-ux grade follow-ups -> WK-92)

### [x] WK-18 [P1][S] 28 px floor for anything a player reads — 2aa8f87
- Sources: C-27, R-10 (micro-text), R-25 (KO chip legibility), CC-8.1, lobby review L6
- Area: menus/HUD · Owner: ui-ux-designer · Deps: WK-17
- Also (L6): lobby roster-medallion P-badges ~21 px -> 30x44 chip, 28 px white text on chocolate; a locked medallion
  desaturates to 0.6 and shows the MenuCard check ("taken" reads from the sofa).
- Accept (rendered): theme tokens CardTag/CardName/HintStrip/ControlsLegend/FLAIR >= 28 px; screenshots of the 5 affected screens
  at 1080p show no overflow; KO meta chip readable; lobby with 2 locked goats shows 28 px badges + desaturated medallions.
- Re-rank #5: pulled into the Next 10 as the cheap (S) half of CD2 gap #5 "couch readability of state". Deps (WK-17) done. Include the sports
  score bug's "TO 6" (~14 px, SP-18) if it is a token change; the full scoreboard restyle stays in WK-35. WK-31 (stocks/danger on the card)
  is the M follow-up, on deck.
- Status: done 2aa8f87. Theme type-scale plus per-node fixes put every player-facing text at ≥ 28 px at 1080p, with no overflow. Lobby L6
  shipped too: a locked medallion desaturates and shows the drawn check.

### [x] WK-19 [P1][S] Rumble goes only to the concerned player's pad — 27ead00
- Sources: C-10, R-32 (rumble part), CC-3.6
- Area: brawl · Owner: gameplay-programmer · Deps: WK-04 (player -> device)
- Accept: eval-log `start_joy_vibration` calls during 10 smashes in a 2-pad match: only the victim's/attacker's device id appears.
  (Rumble can't be seen; the call log is the evidence.) Options toggle lands in WK-44.
- Status: open
- **Re-rank #9:** probably delivered by WK-44 (2e406dc: "all rumble routed per player through InputRouter"). Not closed on the commit message:
  WK-160 runs this Accept's call-log check, then closes it or files the gap.

### [x] WK-20a [P1][M] Who wins and why: measure the +25 % knockback side effects AND the self-KO −1 rule, then game-designer rulings (no code change) — 2721c7c
- Sources: D-18, R-07 (early KOs), DECISIONS 2026-07-19 watch item · split from WK-20 (producer 2026-11-14: measure before building)
  · **scope expansion 2026-11-14 (director): CD1-02 folded in** — was [S], now [M] (two questions, two driver types)
- Area: brawl · Owner: qa-playtester (measure) + game-designer (rulings) · Deps: none · uses the game slot — serialize with builders
- Evidence: tools/out/cd_audit/b19_contact.png (2 deaths within ~6 s), d56_brawl_fast/log.json (P1 dead ~4 s in) — audit inference, not yet measured.
  CD1-02 (`round_stats`, 11-stage default Brawl, 192 s combat; `tools/out/cd1/m1/`, `sheet_m1_c.png`, `20_victory_4.png`): three
  human-style drivers lost to one CPU L2 **10-4-2-1**; humans died 27x, **9 self-falls (33 %)**, CPU 6 deaths / **0 self-falls**;
  credited KOs -> final score P1 5->2, P2 2->1, P3 7->4, CPU 10->10; two humans sat at 0 for ~8 stages. Driver != human (CD's caveat).
- Impact: "I KO'd five people, I have 2 points, and the robot won" — the owner's "weird prototype" feeling, every default couch night.
- Do (knockback, unchanged): graze s<=0.15 on Lv0 -> log damage_level, `_last_sting_applied`, hitstun; centre hit same; median
  time-to-first-death and Lv0 non-edge-smash survival rate (victim fuel >= 20) over 20-40 bot stages.
- Do (self-KO, new): repeat the default setup (3 humans + CPU SKILL MIX) with **human-style drivers, not only bots** (bots never
  self-fall, so a bot-only batch will say this is fine); report per-player self-fall share, credited KOs vs final score, CPU win
  rate. First run one 3-lives stage and compare `round_stats.kills` against `scores` deltas (WK-89 repro) so the numbers are trusted.
- Ruling: the self-KO −1 is a **studio spec rule** (spec §2 "suicide = −1"), NOT an owner ruling (the owner's 2026-07-03 directive
  sets KILLS/LIVES/no-timer and is silent on the penalty) — the game-designer decides. Options from the CD: (a) self-KO costs
  nothing by default, "SELF-KO −1" as a RULES toggle; (b) no penalty until a player has scored once; (c) with 2+ humans, CPU SKILL
  MIX resolves to L1-L2 only; or keep as-is with evidence.
- Accept: numbers in `tools/out/wk/WK-20a_measure.json` (both batches) + a contact sheet of 3 recoveries; game-designer writes both
  rulings in DECISIONS: knockback "no fix needed" (WK-20b -> Won't do) or the exact WK-20b gate; self-KO keep (WK-20c -> Won't do)
  or the exact WK-20c change.
- Re-ranked 2026-11-14 (Next-10 #5): measure on the **post-WK-95 build** (95b + 95c merged). WK-95 changes flight, fall-arrest and bot
  super use, so self-fall shares and KO pacing measured before it would be stale on arrival. Screen on (fps ~120) for every number;
  earlier timing data from 12:08-15:50 is void (perf audit). Protocol: docs/specs/wk20a_measurement_2026-11-14.md (ee95d72).
  The WK-95 PadHopper and the wk20a HumanSim share driver code: reuse it, do not fork it.
- Re-ranked 2026-11-14 #4 (Next-10 #6): WK-95 has landed (4135884), but WK-95e (a) is still changing the bot brain (stuck/underside
  regressions). CPU behaviour feeds the self-fall and KO numbers, so start the measurement after WK-95e (a) lands, not before.
- **WK-CD2 data (post-WK-95e build, `tools/out/cd2/m1/stats.json`, `log.json`; 3 human-sim + 1 CPU L2, 12 stages):** the CPU won again,
  **10-6-4-2**, but self-KO −1 is no longer the main cause: humans self-fell **6 of 33 deaths (18 %, CD1 33 %)**. The CPU simply out-fought
  them: **13 credited KOs vs 4 / 8 / 5**, and died 6 times vs the humans' 10-12. Stages got SHORTER: median **11.6 s** (CD1 15 s, about
  −23 %; WK-95 predicted +0-15 %), 4 of 12 under 10 s; Islands Void had 4 KOs at 2.0-3.0 s; the 3-LIVES pendulum stage burned 11 of 12
  lives in one stage. Between-stage time is ~30 % of a match because stages shrank (WK-21/41 budget itself is met). Human-sim P1 was dead
  **48 % of all combat frames**.
- **Outcome list expanded (CD2):** add **stage length** (median, share under 10 s) and **first-death time** to the measured outcomes, next to
  CPU win share, credited KOs vs score and self-fall share. Drivers must be human-style (CD2 HumanSim pattern) as well as bots.
- **Ruling guard (producer):** CD2 calls the owner's +25 % knockback (`dmg_launch_mult`, DECISIONS 2026-07-19) "the knob to test first".
  Measuring it is fine. Changing the array is OWNER-RULED (ruling (c)): the owner's value stays and only what feeds it may change (WK-20b's
  Lv0 gate, LIVES/score rules, CPU mix, arena-level knobs). If the data says the array itself is the problem, the game-designer writes that
  up as a recommendation for the owner and the studio works the feeding knobs meanwhile. Do not silently revert it.
- Status: done 2721c7c (results `docs/audit/2026-11-14_wk20a_results.md`), rulings fecb4a9 (DECISIONS 2026-11-14):
  - (1) Self-KO = row Ra: costs 0 by default, with a SELF-KO -1 RULES toggle. Under -1, 27-32 % of matches show ranking inversions -> WK-20c.
  - (2) WK-20b Won't do: graze effects are real but outcome-neutral. The owner's knockback array is untouched.
  - (3) WK-89 Won't do.
  - (4) CPU dominance is fighting, not scoring. Bots self-KO 36 % of deaths -> WK-127.

### [x] WK-20c [P1][S] (conditional on WK-20a) Apply the game-designer's self-KO / CPU-mix ruling — 6f4f51b
- Source: CD1-02 via WK-20a · Area: brawl · Owner: gameplay-programmer · Deps: WK-20a ruling · WK-25's −1 OOPS pop follows the result
- Accept: re-run the WK-20a human-style batch: the ruled behaviour holds (eval `scores` deltas on self-falls) and the RULES toggle,
  if any, persists per mode (WK-07 memory); DECISIONS entry in the same commit.
- Re-rank #5 (Next-10 #4, shared slot with WK-20b): CD2 shows the CPU wins on credited KOs, not self-falls, so the CPU-mix half (option c)
  may matter more than the −1 half. Whatever the ruling says, the Accept adds: median stage length and CPU win share on the human-style
  batch move toward the ruling's target (numbers in the commit). If the ruling picks a pacing change, size it then: it may not be S.
- Status: done 6f4f51b. Self-KO costs 0 by default (ruling Ra), with a SELF-KO -1 RULES toggle (Brawl, per-mode memory). OOPS! shows on
  the banner and ScoreScreen. Screens: `tools/out/wk/WK-20c_rules_off_1080p.png` and `_on_1080p.png`. Pacing and the CPU share went to
  WK-127 (done) and are re-judged in WK-CD3 (1).

### [x] WK-20d [P2][M] Brawl pacing on MEADOW MILE: a one-variable ladder for stage length and the human self-KO share (CD3-01) — 9684fc6
- Area: brawl (pacing) · Owner: game-designer (+ qa-playtester driving HumanSim seats) · Source: creative-director WK-CD3 CD3-01
  (`docs/audit/2026-11-15_cd3_playthrough.md` §1, "the single biggest remaining problem")
- Evidence (27 stages, bill ON, 3 HumanSim seats + CPU L2, MEADOW MILE, default rules; `tools/out/cd3/m1/stats.json`, `m2/stats.json`,
  A/B `m3off/stats.json`):
  - Median stage 8.4 s (mean 9.4; 4 of 27 under 5 s). CD2 was 11.6 s on a different arena mix.
  - First death median 2.8 s.
  - Human self-KO share of deaths 33 % (m1), 49 % (m2), 48 % with the WK-128 bill OFF (so WK-128 is not the cause). None of them had a
    prior smash on the victim. Example: two pads off the left edge at 1.1-2.6 s on Clover Steps, Sunny Shoulders and Two Hills.
  - Interstitials are 5.0 s game time per stage, so ~38 % of a Brawl is between stages.
  - Super = the last smash on 70 % of credited KOs (35 of 50): keep this.
  - The bot-only batch (WK-127) says 13.8 s, so the gap is the human-style seats: a newcomer flies at someone, supers, misses and is gone.
    The super drains the whole tank (`Player._fire_super`, `fuel = 0.0`), so a miss next to a void is a self-KO.
- Impact: every Brawl stage for every group, in the default mode on the first arena card. The fantasy arc (fight, get launched, claw back,
  super-smash) rarely has room to happen. Ghosts made the dead time playable; this is the living fight.
- Do (measure and rule; no repo code in this item):
  1. Run CD3's drivers (`tools/out/cd3/*.gd.txt`, HumanSim3) from a scratch copy, with each arm applied by eval
     override or a scratch-only JSON edit. Re-run a fresh baseline in the SAME session (software rendering, see In flight: never compare
     an arm against CD3's absolute numbers). Game time only.
  2. One variable per arm, >= 20 stages each, on MEADOW MILE:
     - (a) a wider blast margin on MEADOW MILE's void arenas (Islands Void, Twin Chasms, Hill and Dale). Level data only, so it is the
       cheapest arm to ship.
     - (b) a fuel floor after a missed super (e.g. the super leaves 15 fuel when it hits nothing within its 0.45 s window). This bends the
       drain-all identity (`Player.gd` §1.2, owner's 2026-07-02 un-charged super): run the `gottabounce-change-control` check, and it
       needs a DECISIONS entry if shipped. It mirrors the existing `finisher_refuel_floor` (15) on a hit.
     - (c) **diagnostic only:** the knockback array back to 1.0x. `dmg_launch_mult` is **OWNER-RULED** (DECISIONS 2026-07-19; ruling (c)),
       so this arm cannot ship in the owner's absence. It tells us how much of the problem the +25 % causes. WK-20a's bot arms found it
       outcome-neutral on stage length, so expect a small effect.
     - The designer may add an arm (e.g. the MEADOW MILE stage order) if the data points there. Pre-register the predictions.
  3. Write the results to `docs/audit/` and a DECISIONS ruling that names the lever(s) WK-20e ships, or Won't do with numbers.
- Target: median stage >= 12 s and human self-KO <= 25 % of deaths, super-kill share >= 60 %, winner = most credited KOs (unchanged).
  Side note from CD3: a stage where everyone self-falls pays nobody (1 of 27). No item unless WK-20d sees it more often.
- Accept: results doc + DECISIONS entry; every arm has >= 20 stages with the baseline from the same session; a WK-93 recording of the
  chosen arm on Islands Void, looked at.
- Scope-check: DO, split. It deepens the core (SUPER-SMASH, RECOVER), every couch group notices, and the build half is WK-20e.
- Status: open. Next-10 #1, lane D. Starts now: it edits no repo files, so WK-135's hold on `Player.gd` doesn't block it.
- **Re-rank #8:** spec landed 9c05fa1 (`docs/specs/wk20d_brawl_pacing_2026-11-15.md`). It replaced the a/b/c arms above with a ladder:
  R1 spawn spread (data), R2 spawn truce, R3 whiff brake, R4 fumble reserve (all Brawl-only rules, OFF by default), R5/R6 conditional
  (runway / catch shelves). Each rung A/B'd alone, 80 stages vs a same-session HumanSim3 baseline B0, keepers stacked R1 -> R4.
  - **R1 variants are READY** (not in `levels/`): `tools/out/wk/wk20d_r1/levels/*.json` + `wk20d_r1_spawns.py gen|check` (High Pasture's
    600 px is the only pair under 700). Next: QA baseline repro (spec §8.4 step 0) + the R1 A/B, **as soon as the headless slot frees**
    (WK-135 holds it). R1 goes first in the headless queue, ahead of WK-131's A/B and WK-108b's batch.
  - **R2-R4 are code** (`Player.gd`, Brawl GameMode seam, behind OFF flags): they wait for WK-135 to release `Player.gd`, and then share
    lane P with WK-136. **Mis-scope flag:** with four rungs x 80 stages plus three code rungs, this is L-sized. Treat it as R1 (data, now)
    + R2-R4 (code, after WK-135); WK-20e still ships the kept stack. Re-size only if R1 alone meets the targets (then R2-R4 are skipped).
- **Re-rank #9 (after WK-CD4): P1 -> P2. What remains is R5 margins / R6 catch shelves (CD4-03 merged here).**
  - Ruled rungs (e09d727, `docs/audit/2026-11-15_wk20d_r1.md`): R1 dropped, R3 dropped, R4 not adopted, R2 spawn truce adopted and shipped in
    WK-20e 4282309.
  - CD4 measured the result on the real build: human self-KO 23 % (target met), opening self-KOs 0, first death 4.2 s, median stage 10.1 s
    (target missed), super 65 %. CD4: the short back-half stages are mostly credited KOs, "the game working", so this is no longer P1.
  - **Mis-scope flag: re-base T1 before building.** The overall-median target (>= 12 s) doesn't fit:
    - CD4's stage lengths are bimodal by circuit position (stages 1-5 14-43 s; void back half 4.5-14 s: Clover Steps, Three Meadows, Daisy
      Ring, Long Meadow, Hill and Dale, Two Hills);
    - the headless baseline already sits at 11 s;
    - WK-153 (rotation) changes which arenas a session plays.
    - The game-designer sets a per-arena-class target (e.g. void-arena median) and pre-registers the R5/R6 predictions, before any JSON.
  - Order: design now (no Godot) -> R5 margins (JSON, S) -> R6 shelves (geometry, M; only if R5 misses). JSON lands after WK-153 commits (same
    level files). The batch is #5 in the headless queue. Measure with HumanSim4 seats (`tools/out/wk/CD4_data/HumanSim4.gd.txt`) and a same-session
    baseline. **Do not touch the spawn truce.**
  - Status: open, Next-10 #7, lane D.

### [x] WK-20e [P1][S] (conditional on WK-20d) Ship the ruled pacing lever — 4282309
- Area: brawl · Owner: level-designer (blast margin, JSON) or gameplay-programmer (missed-super floor, `Player.gd` + `Tuning.gd`)
- Source: WK-20d ruling · Deps: WK-20d; for the `Player.gd` lever, after WK-135 and WK-136 (lane P)
- Files: blast margin -> `levels/islands_void.json`, `twin_chasms.json`, `hill_and_dale.json` (lane D). Missed-super floor -> `Player.gd`
  (`_fire_super`) + a `Tuning.gd` block (lane P).
- Accept: re-run the WK-20d arm on the real build (HumanSim, same session as a baseline): the numbers hold within noise; rendered
  screenshots of each changed arena show the camera still frames everyone (owner camera rules); DECISIONS entry in the same commit.
  If the lever turns out bigger than S, split it here first.
- Status: **done 4282309** (WK-CD4: opening self-KOs 0). Corrected at re-rank #9; superseded note: open (waits for the WK-20d ruling)

### [~] WK-20b [P1][S] (conditional on WK-20a) Gate sting/escalation/hitstun at Lv0 on the pre-multiplier impulse — attempted: WON'T DO per WK-20a ruling (DECISIONS 2026-11-14): outcome-neutral
- Sources: D-18 · **OWNER-RULED**: `dmg_launch_mult` array and hitstun triad constants do NOT change; only the impulse fed to the
  sting/escalation gate and hitstun at Lv0 (pre-multiplier) may. DECISIONS entry in the same commit (ruling c).
- Area: brawl · Owner: gameplay-programmer + qa-playtester · Deps: WK-20a ruling
- Accept: graze on Lv0 -> damage_level 0, `_last_sting_applied` 0, hitstun ~0.48 s; centre hit unchanged; >= 50 % of Lv0
  non-edge smashes on victims with fuel >= 20 survived over 40 stages; lethality battery §9 re-run; rendered contact sheet of 3 recoveries.
- Status: wontfix (WK-20a ruling 2, fecb4a9): outcome-neutral. Lv0 survival is 63 vs 55 % and the sign flips between arms. Stages are not
  longer in arm B. Do not pull.

### [x] WK-21 [P1][S] Between-stage budget, half 1: adaptive ScoreScreen hold (2.0 s normal, 3.4 s on lead change / match point) — 43b6abc
- Sources: D-09, R-07 (dead time), **WK-CD1 re-judge (worse than described)** · **OWNER-RULED**: ScoreScreen stays (owner 2026-07-16);
  `SCORE_HOLD` is the sanctioned knob; `round_end_freeze` and countdown untouched
- Area: brawl · Owner: gameplay-programmer · Deps: WK-11 (done) · Pull together with WK-41 (half 2)
- Evidence (WK-CD1): STAGE_END -> next COMBAT took **~9-13 s every stage** (banner -> SCOREBOARD -> STAGE_INTRO -> COUNTDOWN) against
  a median **15 s** of combat (11 stages: 35, 3, 12, 15, 21, 11, 17, 15, 24, 31, 7 s) = **35-40 % of a default match is interstitial**,
  before eliminated players' watching time. The tuned constants (freeze 1.4 + SCORE_HOLD 3.4 + 4 intro pops ~0.8 + countdown 1.05)
  sum to ~6.6 s, so 3-6 s per stage is unaccounted for — find it first.
- Do: log a per-phase timestamp breakdown (STAGE_END, SCOREBOARD, STAGE_INTRO, COUNTDOWN, COMBAT) before changing anything; then
  the adaptive hold + FLY skip via the WK-11 gate.
- Accept (shared with WK-41, CD budget): median STAGE_END -> next COMBAT over 20 non-dramatic stages **<= 6 s**, lead-change /
  match-point stages **<= 8 s**, with the ScoreScreen holding 3.4 s on a lead change (eval timestamps + per-phase table + screenshots).
  If the budget cannot be met without touching `round_end_freeze` or the countdown, stop and take it to the game-designer —
  those are owner-ruled.
- Status: done 43b6abc (designed 4.8 s normal / 6.2 s lead change). The wall-clock budget was "blocked on WK-91" only
  because of display-off data: with the screen on, the perf audit measured 4.78 / 6.18 s, wall = tick (PASS,
  docs/audit/2026-11-14_perf_wk91.md). Option A (UI timers on the real clock) is retired, not needed.
  WK-CD2: budget met in game time (~4.1-4.5 s per stage). But stages shrank to a median 11.6 s, so interstitials are still ~30 % of a match.
  The remaining fix is stage length (WK-20a), not more overlay trimming: do not reopen this item for it.

### [x] WK-41 [P1][S] Between-stage budget, half 2: overlays run in sequence; one prompt (countdown ring OR A); SELF-KO label — 43b6abc
- Sources: R-27 (overlap + prompt; names go to WK-59, −1 label pairs with WK-25) · **raised P2 -> P1 2026-11-14** (WK-CD1 downtime
  measurement, director decision: dead time is ~35-40 % of a match; see WK-21 evidence)
- Area: brawl/HUD · Owner: ui-ux-designer · Deps: none · Pull together with WK-21
- Evidence: tools/out/cd_audit/d24_brawl_to_end/f003_STAGE_INTRO.png, d56_brawl_fast/f008_STAGE_INTRO.png; WK-CD1 cadence (WK-21)
- Do: also look at the STAGE_INTRO card on every stage — CD names it "the other half" of the dead time. The intro card must keep
  adding 0.0 s and never gate state (ceremony brief); trimming the stage-2+ intro window is in scope, the 3-2-1 beat is not.
- Accept (rendered): STAGE_END -> SCOREBOARD -> STAGE_INTRO burst shows no frame with two overlays at once; together with WK-21 the
  between-stage budget (<= 6 s normal, <= 8 s lead change) passes.
- Status: done 43b6abc (one overlay at a time; budget PASS with WK-21, see above)

### [x] WK-22 [P1][S] KO blast sprite strip (art) — 5a999db
- Sources: D-01 (art half)
- Area: art · Owner: art pipeline (art-director brief) · Deps: none
- Accept: `assets/fx/ko_blast_*.png` strip, transparent, toybox style, approved by art-director on a rendered test frame.
- Status: done 5a999db

### [x] WK-23 [P1][M] Screen-edge KO blast in the victim's colour (the punchline becomes visible) — 4d5d356
- Sources: D-01 (design audit rated P0), R-31 (KO blast-line part) · **OWNER-RULED**: camera rules untouched — presentation only
- Area: brawl · Owner: gameplay-programmer · Deps: WK-22, WK-08
- Do: `KOEdgeBlast` CanvasLayer on `KillPipeline.killed`; project death point onto viewport edge (EdgeIndicators math);
  top = star-KO twinkle, sides/bottom = column; <= 0.6 s, edge-anchored, never in the middle 60 %.
- Accept (rendered): 20 forced ring-outs across 3 arenas, all 4 edges, burst screenshots at +0.05 s and +0.3 s: 20/20 show a
  victim-coloured blast at the nearest edge.
- WK-CD1: still the #1 fantasy gap — "across 11 stages I could rarely tell who killed whom from the screen"; at 0.46-0.62 zoom a KO
  is a speck leaving the frame.
- Status: done 4d5d356. WK-CD2 re-judge: delivered, "now the best fix in Brawl". In `tools/out/cd2/rec_ko_f426-452.png` a blue impact +
  blue streak (P2 smashes PUFF) and a pink edge blast (P1's death) tell who KO'd whom from the screen alone.

### [x] WK-24 [P1][S] Hits carry the attacker's colour (impact burst, knockback streak, last-touch ring) — 4d5d356
- Sources: D-06, D-02 (part 2 last-touch tag)
- Area: brawl · Owner: gameplay-programmer · Deps: WK-08
- Accept (rendered): frame-grab 10 smashes: burst/streak hue = attacker colour 10/10; victim in credit window shows a thin
  attacker-coloured ring; streak value >= 0.8 (launch read kept).
- Status: done 4d5d356 (streak = attacker colour per DECISIONS e2394c1)

### [x] WK-25 [P1][M] KO credit pop (+1 flies to killer's card, −1 OOPS on self-fall) + ScoreScreen kill list — 2eef67e
- Sources: D-02 (parts 1+3), R-27 (unlabelled "−1"), R-06 (score-visibility half) · **OWNER-RULED**: no persistent combat score — the pop is transient (<= 1.5 s)
- Area: brawl/HUD · Owner: gameplay-programmer + ui-ux-designer · Deps: WK-23, WK-08, **WK-20a self-KO ruling** (+ WK-20c if
  ruled; the −1 OOPS half changes or disappears with the rule) and WK-89 if confirmed (the kill list reads `round_stats`)
- WK-CD1: "points appear and disappear between overlays"; nothing on screen shows the −1 subtraction (CD1-02).
- Accept (rendered): 4-bot match, 30 deaths: every credited kill shows a killer-coloured +1 reaching the right card within 1.0 s,
  every uncredited death shows −1/+0 on the victim card (eval `scores` before/after, 0 mismatches); ScoreScreen lists
  "P2 ▶ P3" / "P4 SELF-KO −1".
- WK-CD2: still worth doing, "as a cherry on top" now that WK-23/24 read: the score still changes only on the scoreboard, and a self-fall's
  −1 is still invisible.
- Status: done 2eef67e. A +1 flies from the edge blast to the killer's card. A self-fall shows OOPS!, or -1 under the SELF-KO -1 rule.
  ScoreScreen gets a kill list. The couch read ("can you see every score change?") is WK-CD3 re-judge (1).

### [x] WK-26 [P1][S] Super-aim wind-up sound + "!" over the targeted goat — 4ca9472
- Sources: D-07
- Area: brawl/audio · Owner: gameplay-programmer + sound-designer · Deps: none (bleat layer waits for WK-53 asset)
- Accept: `EventBus.super_aim_started` fires; `AudioManager.last_sfx == "super_aim"` on aim entry; 10 scripted aims -> "!" on
  the correct target >= 9/10 within 2 frames (rendered screenshots of 3).
- Re-ranked 2026-11-14 into Next-10 #9: the WK-95 owner ruling makes the super THE attack, so its telegraph carries more weight.
  Build after WK-94 commits (the "!" must follow the smoothed aim target, not the old per-frame jitter).
- WK-CD2 gap #5: "a super wind-up has no audio or '!' on the target". Bot aim is now a slow, readable sweep (WK-94 verified), so the "!"
  will track cleanly.
- Status: done 4ca9472.
  so it waits for WK-128's commit. New `EventBus.super_aim_started`: append it in its own block. The "!" is a new small scene.

### [x] WK-27 [P1][M] Herd Lobby slice 4: Sports — picking the goat picks the team — a4955e7
- Sources: C-16 (sports half), C-31, R-14 (sports half), E.6, lobby review L2 (17a/17b: ZIGGY/PUFF still selectable in ROCKETBALL)
- Area: menus/sports · Owner: gameplay-programmer + ui-ux-designer · Deps: WK-07 (done)
- Do: carousel = POGO/BILLY (RED), BUTCH/VEX (BLUE), team ribbon, full-team goats skipped; `MatchConfig.team_ids`;
  `SportsMode.spawn_plan` honours team_ids + human skins (keep even-total clamp, bot mirroring); CPUs fill seats.
- Accept (rendered): 2 humans pick POGO + VEX with 2 CPUs -> 2v2 with one human per team; the picked goat skins appear in
  the match (no repaint); 2 humans both RED -> 2 humans vs 2 CPUs.
- Raised 2026-11-14 (owner check-in, WK-98 sports weight) into Next-10 #3. The build is code-only (HerdLobby/LobbySlot, MatchConfig,
  `SportsMode.spawn_plan`): it may be built in parallel with WK-95 and only needs the game slot to verify. `SportsMode.gd` has small
  uncommitted in-flight edits (6 lines) — coordinate with their owner before touching it.
- Status: done a4955e7. WK-98 §4 verified it in play: picking the goat picks the team, 2V2 auto-fills a CPU per side in the team's spare
  colourway, CHANGE SETUP keeps teams, RULES ownership works on pad (`tools/out/sports/03-10_*.png`).

### [x] WK-28 [P1][M] Controller disconnect: auto-pause overlay in match, DISCONNECTED slot in lobby, connect toasts — ece86c2
- Sources: C-07, R-32 (toasts/disconnect), CC-3.4/3.5, lobby review L3 (06_19: a lost pad frees its slot instantly — a cable wiggle wipes a pick)
- Area: brawl/menus · Owner: gameplay-programmer + ui-ux-designer · Deps: WK-03, WK-06 (both done) — pullable
- Lobby half (L3): greyed bust, 10 s RECONNECT ring, "(A) ON ANY CONTROLLER TO TAKE OVER"; an open RULES flip closes keeping values.
- Accept (rendered, via `InputRouter.simulate_device_lost`): mid-match pad1 lost -> "P3 CONTROLLER DISCONNECTED" overlay in
  P3's colour; pad1 A resumes; unjoined pad2 A takes over P3; RESUME WITHOUT P3 works; in lobby the slot shows
  RECONNECT ring 10 s then EMPTY. Screens `tools/out/wk/WK-28_*.png`.
- Merged UX4-02 (re-rank #8, rendered re-confirm of L3): `InputRouter.simulate_device_lost("pad:2")` turned P2's BUTCH panel straight
  into PRESS A TO JOIN (`tools/out/ux/UX4_90`): no DISCONNECTED state, no kept goat/colour, no 10 s window. In-match side not built.
- Split when pulled (lanes differ):
  - **WK-28a DONE 6e57111** (lobby half shipped; WK-28b in-match overlay still open).
  - **WK-28a lobby half (S/M, lane L):** DISCONNECTED slot keeps goat + colour, 10 s RECONNECT ring, takeover by any unjoined pad,
    RULES flip closes keeping values. Files: `InputRouter.gd` (signal only), `HerdLobby.gd`, `LobbySlot.gd/.tscn`.
  - **WK-28b match half (S/M, lane U):** auto-pause overlay in the lost player's colour, RESUME WITHOUT P#, takeover; connect toasts.
    Files: `PauseMenu.gd/.tscn` (+ `InputRouter.gd`). If it needs a `PartyMatch.gd` hook, after WK-135 or staged hunks. After WK-33
    (same `PauseMenu.gd`).
- Status: **done ece86c2** (28a 6e57111; 28b ui-ux verdict -> WK-160). Corrected at re-rank #9; superseded note: open. Next-10 #5 (re-rank #8): WK-28a first.

### [x] WK-29 [P1][M] One device-aware glyph component (pad circles/pills, key caps) used everywhere — 9eb3c60
- Sources: C-23, R-23, C-11 (glyph half), CC-1.6/1.7, lobby review L12 (ModeSelect/ArenaSelect 10a/11a: old key caps + ASCII "< >" beside the lobby's glyph chips)
- Area: menus/HUD · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-03 (done)
- Note: the lobby already has PadGlyph chips + the amended CC-1.6 shared-glyph rule (WK-81 f1a9fdd) — generalise THAT component, don't build a second one.
- Accept (rendered): HintStrip, ControlsLegend, lobby panels, Trials hints show Xbox glyphs after pad input and key caps after
  keyboard input (screenshot pairs); no ASCII "(A)" or "< >" left (grep); Trials no longer says "HOLD A / SPACE".
- Status: done 9eb3c60. UX4 rendered re-check: key caps / pad glyphs / mixed "≡ / ENTER" all correct (`tools/out/ux/UX4_12` vs `UX4_14`, `UX4_29`).

### [x] WK-30 [P1][S] Keyboard parity in menus (WASD nav, Q/E pages, prompts tell the truth) — 27ead00
- Sources: C-11 (bindings half), CC-2.1 (R/Tab/Enter already added in WK-01)
- Area: menus · Owner: gameplay-programmer · Deps: WK-01
- Accept (rendered): ModeSelect/ArenaSelect/Options fully navigable with WASD only; Q/E page the shelf; every footer prompt
  works on keyboard.
- Status: open
- **Re-rank #9:** mostly delivered. WASD menu nav came in WK-151 5521929; device-true prompts in WK-29 9eb3c60 and WK-138 6e57111. The Q/E shelf
  paging is unverified. WK-160 runs this Accept, then closes it or files the gap.

### [x] WK-31 [P1][M] HUD card shows danger: damage-level state, labelled fuel, stocks when LIVES > 1 — b131ac6
- Sources: R-06 (damage/lives half) · **OWNER-RULED**: no persistent KO score on cards (see Deferred)
- Area: HUD · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-08
- Accept (rendered): eval damage_level 0/1/2 on P1 -> card shows three distinct states; fuel bar has an icon; LIVES 3 shows 3 pips.
- WK-CD1: on a LIVES 3 stage no stock count is shown anywhere (`tools/out/cd1/sheet_m4.png`).
- WK-CD2 gap #5: the HUD card still shows only fuel, no stocks, no danger level. The M follow-up to WK-18 (done 2aa8f87).
- Status: open. On deck #3 after re-rank #6. Its files (`PlayerCard.tscn`, `MatchHUD.gd`) are disjoint from WK-34, so it can open its own
  lane the moment one is free.
- **Re-rank #9: Next-10 #4, lane H.** WK-136 is done, and WK-135 phase 3 changes only the refund side, not what this card shows, so it no longer
  waits. WK-99 (super-ready notch + CD3-04b) follows in the same lane.

### [x] WK-32 [P2][M] Make the goat pick real: wire CharacterProfiles OR declare cosmetic and rewrite blurbs — 4b9b7cb
- **Re-rank #10: P1 -> P2.** `HerdLobby.gd` blurbs (l.29-31) already read as personality ("Watch THIS recovery."), not trait promises, and
  no CD pass has flagged the pick. Pull 32a only (design decision + DECISIONS entry + a rendered lobby still showing no stat/trait copy);
  it likely closes as cosmetic. 32b (wiring + feel battery) only if 32a rules "wire". On deck #2.
- Sources: D-10, C-16 (roster half), R-14 (roster half) · feel-adjacent: re-run the v2 feel-delta battery if wired
- Area: brawl · Owner: game-designer (decision) + gameplay-programmer · Deps: WK-20a (+ WK-20b if ruled) — lethality baseline first
- Split when pulled: WK-32a decision (S, game-designer, DECISIONS entry) -> WK-32b wire + battery OR blurb rewrite (S/M).
- Accept: wired -> `players[i].profile` matches pick for 4 slots and no hero's self-fall rate > 1.5x Standard over 40 stages,
  stat pips visible in the lobby (screenshot); cosmetic -> blurbs rewritten as personality, DECISIONS entry.
- Status: open

### [x] WK-33 [P1][M] CONTROLS screen (full move set, device glyphs) reachable from Pause and Options — 7cb2f9f
- Sources: C-12 (screen half), C-20 (CONTROLS entry), R-22 (controls view), CC-11.1, CC-7.1
- Area: menus · Owner: ui-ux-designer · Deps: WK-29 (done 9eb3c60), WK-09 (done 5926f10) — pullable
- Merged UX4-01 (re-rank #8, `docs/audit/2026-11-15_ux4_frontend.md`, the audit's #1 front-end gap): Pause shows RESUME · RESTART ·
  OPTIONS · CHANGE SETUP · QUIT TO MENU (`tools/out/ux/UX4_51`); Options shows 3 volume sliders + FULLSCREEN, no CONTROLS
  (`UX4_06`). The legend only shows on stage 1, so a friend who joins for match 2 (or forgot "hold X to aim") cannot look it up.
- Do: one shared scene, device-aware glyphs (reuse `PadGlyph` / `ControlsLegend` data, not a second glyph set). Entry goes between
  RESTART and OPTIONS in Pause, and at the top of Options. Opened from Pause it obeys pause ownership (CC-1.5).
- Files: new `scenes/ui/ControlsScreen.tscn` + `src/ui/ControlsScreen.gd`; `PauseMenu.gd/.tscn`; `OptionsScreen.gd` + `Options.tscn`.
  The Options CONTROLS entry is this item's, not WK-44's (WK-44 keeps RUMBLE / SCREEN SHAKE / grid).
- Accept (rendered): Pause -> CONTROLS and Options -> CONTROLS open the same scene; shows "hold X to aim, release to fire",
  B returns one level; pad and keyboard glyph variants screenshotted.
- Status: **done 7cb2f9f**. Corrected at re-rank #9; superseded note: open. Next-10 #4 (re-rank #8), lane U, first in the UI batch.

### [x] WK-34 [P1][M] Toybox panel kit A: Pause, in-match Options, ScoreScreen — 8051d4f
- Sources: R-11, R-22 (pause BACK overlaps P1 card, v0.1 overlaps P4)
- Area: menus/art · Owner: ui-ux-designer · Deps: WK-17
- Accept (rendered): the three screens use the cream/chocolate frame + header ribbon + shell buttons; no dark-navy plate;
  nothing overlaps HUD cards. art-director/ui-ux verdict.
- WK-CD2 gap #4 "one finished look": navy dev panels are still the scoreboard, final score, Options, Trials objective and sports end card;
  with the front end at Mario-Kart quality they now stand out more. Kit A is the first half; WK-35 follows on deck.
- Note (re-rank #6): ScoreScreen gained the WK-25 kill list and the WK-20c OOPS! line. The kit restyle must keep both readable at 28 px
  (WK-18).
- Status: done 8051d4f.

### [x] WK-35 [P1][M] Toybox panel kit B: Victory final score, Trials objective banner, Sports scoreboard — 9498e0f
- Sources: R-11, WK-98 SP-18 (merged)
- Area: menus/art · Owner: ui-ux-designer · Deps: WK-34
- SP-18: the sports score bug is ~210x80 px at 1080p and "TO 6" ~14 px tall (`tools/out/sports/07_rb_intro.png`), with no team names
  or crests. The kit-B sports scoreboard gets team-colour halves, RED/BLUE labels or goat crests, and keeps WK-106's score-digit pop.
  Producer note: if WK-34 stalls while sports stays the owner focus, split the sports scoreboard out as its own S/M item rather than
  wait on the whole kit.
- **Merged CD2-06 (creative-director WK-CD2, P3/S; separable, can ship alone):** at Brawl STAGE_END the surviving player's P# pip draws on
  top of the banner sub-line "P1 +1 · P2 +1 · P3 +1 · P1 SURVIVED" (`tools/out/cd2/m1/h012_STAGE_END.png`). Hide pips during the STAGE_END
  banner, or put the banner on a layer above them (WK-41's one-overlay-at-a-time ordering). Identity overlay ordering, so it rides with the
  banner restyle here.
- Accept (rendered): same kit on the three screens (screenshots); ui-ux verdict Ship; the restyled Trials objective panel keeps the
  WK-87 placement (never over the goal ring); the sports scoreboard text meets the 28 px floor (WK-18); a STAGE_END frame with a surviving
  human shows no pip over the banner text (CD2-06).
- Status: done 9498e0f.

### [x] WK-36 [P1][M] Off-screen magnifier bubbles (watch the recovery live) — a4955e7
- Sources: D-05, R-30 · **OWNER-RULED**: camera framing untouched (owner rules 2026-07-10) — EdgeIndicators upgrade only
- Area: brawl/HUD · Owner: gameplay-programmer · Deps: WK-08
- Accept (rendered): player knocked 1500 px above top platform -> edge bubble with goat sprite + fuel ring within 10 % of
  `get_fuel_ratio()`; aim arrow shows within 1 frame of super aim off-screen.
- Status: done a4955e7 (verified, a4bc89c STATUS note).

### [x] WK-37 [P1][M] Ghost goats: eliminated players float, quack and get one non-lethal heckle per stage — 1186bcf (37a spec 28ddce0, art 53389a8)
- Sources: D-08, R-07 (spectating half)
- Split: **WK-37a [S] spec** (game-designer, `docs/specs/` entry with the QA criteria below; no game slot — can run in parallel
  any time) -> **WK-37b [M] build** (gameplay-programmer). `scope-check` on the spec (new system).
- Area: brawl · Owner: game-designer (spec) + gameplay-programmer · Deps: WK-04 (done); quack needs WK-53; GHOSTS option lives on the RULES panel back (WK-07 done)
- Accept (rendered): eliminated human's ghost moves from their device within 1.0 s; 40 % alpha, no flame; excluded from camera;
  heckle puff never credits a kill over 20 stages; option GHOSTS ON/OFF in RULES.
- WK-CD1 re-judge (matters more than described): a group that raises LIVES to 3 "to play longer" waits LONGER — P3 eliminated
  ~30 s in, then watched a 1v1 for over a minute (`tools/out/cd1/sheet_m4.png`). Keeps WK-37a high on deck.
- WK-CD2 re-judge (matters more): human-sim P1 was dead **48 % of all combat frames** across the match (4,378 dead vs 4,671 alive,
  `tools/out/cd2/m1/`). With 6-12 s stages, "watch the others" is half the evening for a weaker player. CD2 gap #1 pairs it with WK-20a.
- Re-rank #5: WK-37a (spec, S, no game slot) enters the Next 10 at #6 and can run in parallel with WK-20a. The spec should read the WK-20a
  numbers once they exist (a pacing ruling that lengthens stages changes how much ghost time there is). WK-37b build stays on deck behind it.
- Status: done 1186bcf. Spec 28ddce0, art brief fccf8dc, art 53389a8, DECISIONS db1f064.
  - Tests T1-T8 pass: camera moved 0.0 px; 20/20 ghost-caused deaths uncredited.
  - RULES: GHOSTS ON / BAA ONLY / OFF.
  - Open: T11 bot-ghost spacing fails, and the art-director pass is pending -> WK-37c. The bleat sample -> WK-53 (the `EventBus.bleated`
    hook is ready). T12-T15 -> WK-CD3 re-judge (2).

---

### [x] WK-90 [P1][S] (RE-MEASURE with screen on first) Hit-stop fires after ~3 frames regardless of duration (Godot 4.7 timer arg quirk) — design call first — fc42639
- **Re-rank #12 (2026-11-20): IN FLIGHT** (gameplay-programmer). GPU fixed, so the BLOCKED (GPU) note below is history. Step 1 needs the machine
  to itself (no other Godot process) until the 30/60/120 fps measurement reports.
- Source: WK-23/24 programmer, 2026-11-14. `Juice._hitstop` uses `create_timer(t, true, false, true)`, which in 4.7 fires
  after ~3 frames whatever `t` is (reproduced outside eval). Designed 30-100 ms freeze + 120 ms ease-out actually lasts a
  few frames: ~0.1 s at 120 FPS, ~0.75 s at 16 FPS — so hit feel is FRAME-RATE DEPENDENT today.
- Owner: game-designer ruling (feel was tuned around the bug) -> gameplay-programmer. Hitstun triad untouched.
- Do: measure actual freeze duration at 30/60/120 FPS; designer decides target (designed values vs. tuned-in feel);
  fix the timer call so duration is real-time and FPS-independent.
- Accept: freeze duration within ±10 ms of the Tuning value at 30 and 60 FPS (eval timestamps); qa feel note.
- Re-measure note (perf audit rec 2): the "0.75 s at 16 FPS" figure came from the display-off state. At a real 120 fps the freeze is
  ~0.1 s, so couch impact today is smaller than filed; the `create_timer` argument question still stands. Step 1 is the measurement
  (screen on, 30/60/120 fps caps); no code change until the game-designer rules on those numbers. Hit-feel must stay stable through
  WK-95, so measure on the post-95b build.
- Area: brawl (feel) · Source: gameplay-programmer 2026-11-14 + performance-analyst perf_wk91 rec 2
- Status: open. Next-10 #8 after re-rank #6, lane T. Evidence is pending the re-measure.
  - Step 1 (the 30/60/120 fps freeze measurement) needs a **SOLO window**: no other rendered game running (WK-130 CPU sharing), screen on.
    Schedule it after CD3's session.
  - Step 2 is the game-designer ruling. Step 3 is the `Juice.gd` fix (WK-121 last touched that file).
  - Gates the WK-109 power-shot hit-stop, which follows in the same lane.
  - **BLOCKED (GPU), re-rank #7:** both GPUs are in an error state and the game renders in software (~37-52 fps) until the owner reboots.
    No valid 30/60/120 fps measurement is possible. Unblock when `gbplay perf` shows ~120 fps again with the screen on. Only WK-109's
    hit-stop garnish waits on this; WK-109's cap/floor half was split out and runs now.

### [x] WK-91 [P0][M] Performance: 16-30 FPS at 1920x1080 on the studio machine (~90 draw calls) — da8337b
- Source: WK-23/24 programmer, 2026-11-14 (not caused by the new FX). A couch party game must hold 60.
- RAISED TO P0 (WK-21 rendered pass): ~12-20 frames of 500-620 ms every ~15 s even mid-combat with no eval
  traffic, same at 720p and 1080p (not fill-rate), machine CPU 9%, headless peaks 45-87 ms. Hitches freeze
  physics-tick timers (8 ticks/frame cap) -> between-stage flow 1-2 s over budget, hit-stop FPS-dependent (WK-90).
  Evidence tools/out/wk/WK-21_timing_*.json. Fallback if unfixable: WK-21 option A (UI timers on real clock).
- Owner: performance-analyst (measure + attribute) -> gameplay-programmer.
- Do: `gbplay perf` + frame-time capture on 3 arenas at 1280x720 vs 1920x1080; isolate GPU vs CPU (shader-heavy
  backdrops? particle counts? physics?); check renderer setting (Forward+/Mobile/Compatibility) and vsync; A/B the top 3
  suspects. Recommend fixes with evidence.
- Accept: report with attribution; follow-up fix item(s) filed; target >= 55 fps average at 1080p on this machine.
- Status: done da8337b — CLOSED AS ENVIRONMENT, not a game bug. Display-off Modern Standby throttled the window to ~30 Hz with
  ~500 ms present stalls; with the screen on the build holds 119.6 fps at 1080p (median 8.33 ms, p95 9.17 ms). The real cost found
  on the way (stage load 50-271 ms on theme change) was fixed in the same commit (ArenaRenderer texture cache, now 4-34 ms).
  Report: docs/audit/2026-11-14_perf_wk91.md. Follow-ups filed: WK-100 (pre-flight), WK-101 (residual load spike), WK-102 (hygiene);
  WK-90 re-measure noted. The "fallback option A" above is retired.


### [x] WK-92 [P2][S] Font follow-ups from WK-17 grade — a4955e7
- Source: ui-ux-designer WK-17 verdict (tools/out/wk/WK-17_*). Owner: gameplay-programmer.
- (1) Victory winner name: chocolate ribbon behind it like StageIntroCard (yellow Puff over gold rays is weakest);
  (2) MATCH POINT top banner overlaps the leaving StageIntroCard ribbon ~0.2 s — delay show_top until intro exit;
  (3) Rocketball card "(Okay" sidebearing — drop parentheses; (4) the ✓ on menu cards still uses a system font —
  swap for PadGlyph's drawn check. Small-text floor items stay in WK-18.
- Accept: screenshots of Victory (Puff winner), MATCH POINT stage intro, ModeSelect.
- Status: done a4955e7.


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


### [x] WK-122 [P2][S] Sports courts: area outside the sealed court is a flat blue border + doubled pillar columns — e3e11d5
- Source: WK-107 render (tools/out/wk107/after_f150_kickoff_both_goals.jpg). At zoom 0.60 the view = bounds, so the
  unpainted Zone-A surround (known since session 9) shows as a flat blue frame and a second outer pillar column on
  each side. Paint/extend the stadium interior to the bounds or drop the outer columns. Owner: art pipeline + level.
- WK-CD2 gap #4: sports courts read as "a dark stadium in a flat letterbox". This is the cheap (S) half; the painted stadium / real beach
  is WK-66.
- Accept: screenshot of LONG HAUL + CENTER PITCH with no flat-colour border.
- Area: sports | art · Owner: art pipeline + level-designer (+ art-director grade) · Source: WK-107 render + WK-CD2 gap #4
- Raised on rank, not band (re-rank #6): sports items jump their band (owner ask 6). The letterbox shows on every frame of every sports
  match, because at 0.60 the view = bounds. CD2 says pull it before WK-66.
- Status: done e3e11d5.
  same lane.


### [x] WK-127 [P1][M] Bots self-KO 36% of deaths; 59% of 4-bot stages lose a fighter before 3 s — 25e2c86
- Source: WK-20a results (2721c7c) §11. Causes: (a) bots fire an attack super in the first second (53% of stages) and fly
  off after missing; (b) `recovery_unreachable` supers fire at 50-97 fuel — `_nearest_ground_dx` mis-measures on spires /
  the_ascent (74 cases followed by self-KO within 3 s = 9% of all deaths). Likeliest source of CD2's short stages.
  Minor: `smash_landed` fires for hits on spawn-protected players. Owner: gameplay-programmer (bot brain).
- Accept: 320-stage batch: bot self-KO share <= 20%, first-death-before-3 s <= 20% of stages, median stage length up;
  recordings show no opening suicide supers.
- Status: done 25e2c86. 320-stage batches (`tools/out/wk/WK-127_measure.json`):
  - Bot self-KO share 37.8 -> 17.8 %.
  - Stages with a first death before 3 s: 56.6 -> 9.7 %.
  - Median stage 8.4 -> 13.8 s.
  - Traversal supers 9.3 % (owner target held).
  - Credited KOs per 320 stages 631 -> 810.

  `smash_landed` no longer fires on spawn-protected victims. Open: stuck/min 1.4x -> WK-127b. Human-sim stage length is re-judged in
  WK-CD3 (1).


### [x] WK-128 [P1][S] Fuel exploits: fly-TAPPING keeps ~750 px/s at a fraction of the fuel; wall-touch refuel is infinite — 3e1a5b0
- Source: WK-123 level-designer (scripted pilot). (a) Fuel drains only on frames fly is held, but tapping keeps ~750 px/s —
  a tapping pilot cleared Flight School 2 with 40-47% fuel left / lesson 3 with 31-38% (beats every fuel-limited Trials
  course). Fix: drain by thrust actually applied, or a minimum burn per press. (b) Pressing into a platform side while
  flying refunds +20 per touch several times a second (`fuel_per_bumper`/wall refund) = infinite fuel by any wall;
  add a per-surface cooldown. Both touch the fuel economy — game-designer ruling + prediction first (skill
  gottabounce-analysis-toolkit), then gameplay-programmer. Re-check Trials completability + brawl recovery after.
- Accept: tapping pilot no better than holding (fuel per metre within 10%); wall-hugging can't exceed +20 per 1 s;
  WK-123 recordings still pass; brawl recovery telemetry unchanged within noise.
- Area: brawl | trials (fuel economy) · Owner: game-designer (spec done) -> gameplay-programmer
- Spec: `docs/specs/wk128_fuel_exploits_2026-11-14.md` (5a246e0).
  - Relight bill for tapping (capped at 0.20 s).
  - A surface pays once per real bounce.
  - Bumpers pay only on hard hits (≥ 900 px/s).
  - Bot refuel-dive change (§7.4, required).
  - No protected constants touched.
- Accept addition (re-rank #6, from WK-95f, merged): the §9 Trials sweep (g6 ORBIT, p4 cannon set, `s3_*`) also checks that every
  super-gated course still fails without X.
- Files: `Tuning.gd`, `Player.gd` (uncommitted in the tree now), `InputBot.gd` (§7.4). Its §9 CD feel check folds into WK-CD3.
- Status: done 3e1a5b0 (bill only; refund gates OFF until WK-135 phase 3).
  WK-37c hook, the living-goat half of WK-53).

### [ ] WK-129 [P2][S] `break_on: "super"` crates (super-only destructible) + Flight School "smash the crate" beat
- Source: WK-123. Crates break on any 900 px/s impact, so plain flight/dive breaks them. Add a super-only mode to
  DestructibleBlock and use it in lesson 2 per CD2's suggestion. Accept: recording — dive fails, super breaks it.
- Area: trials · Owner: gameplay-programmer (`DestructibleBlock`) + level-designer (`tut_02` JSON)
- Impact: teaches the super as a HIT (CD2-01's preferred fix). WK-123 already makes fly-only fail, so this is quality, not a hole.
- Status: open (on deck)

### [>] WK-123b [P2][S] Finished (HOME) Trials players park/ghost so they never block partners (code-side CD2-02 fix) — merged into WK-210 (7c5d5a1; CD9 re-check PASS)
- Area: trials · Owner: gameplay-programmer (`TrialsMode` / `Player`) · Source: WK-123 (7fe4ce4). The 4-lane JSON layout fixed Flight
  School. Other co-op courses still share columns.
- Evidence: CD2-02 (a HOME P1 reversed P2's super from −2,339 to +518 px/s; `tools/out/cd2/`). Not yet reproduced outside Flight School:
  **unverified** for the other courses.
- Do: WK-CD3 re-judge (3) says whether co-op blocking still shows anywhere. If not, this goes to Won't do. If it does, a HOME goat parks
  (frozen, non-colliding, celebrating) or loses player-vs-player contact in Trials.
- Accept: a 2P co-op recording on a shared-column course: P1 HOME is parked and P2's super reaches the ring.
- 2026-11-21 WK-210 (7c5d5a1): Trials goats now pass through each other (`Tuning.wk210_trials_coop_pass`), so a HOME goat can no longer
  block a partner. The contact half of this item is likely covered. Only the "parked / celebrating" presentation is left, if anyone
  still wants it.
- WK-CD3 §3: "structurally addressed" in Flight School (four rings 600 px apart, one lane each), but CD3 ran it solo, so co-op blocking is
  **not verified** anywhere.
- Status: open (unverified). Before any build: a qa-playtester 2P co-op check on one shared-column course (e.g. `s3_tap_in` or
  `n2_slalom`). No blocking seen -> Won't do with the frames.
- **Re-rank #14: merged into WK-210.** Trials goats pass through each other on every course (`wk210_trials_coop_pass` is a mode-wide rule,
  not per course), and CD9 checked it in play: on SKY LADDER 2P, P2 held directly under P1 (dx 0-5 px) for the whole climb without a bonk and
  passed through P1 on the way down (min separation 16 px; `tools/out/wk/CD9_data/sky.py.txt`, CD9 watch 10). The "parked / celebrating"
  presentation half has not been asked for by any CD pass: won't do unless one asks.


### [x] WK-108b [P1][M] Sports bots round 2: keeper stickiness, fast-ball re-plan, goal-mouth crowding, BOWL own goals — HEAD
- Also check (lane L, WK-120 run): CPUs seen flying across the net into the other half in a 2V2 Dropshot match
  (`tools/out/wk/WK-120_10*.png`) — confirm whether Dropshot bots respect their side.
- Source: WK-108 report (ee80867, tools/out/wk/WK-108_sports_bots.json). 70-80% of remaining own goals = chaser on the
  wrong side of the ball flying back toward its own goal (re-plan every 0.28 s at L3 while the ball moves ~300 px).
  Keeper presence 12% vs 70% target — keeper becomes chaser the moment it challenges (make roles sticky / hysteresis).
  THE BOX after-recording ~4.5 s: three goats in one goal mouth while the ball rolls mid-floor (role/target bug).
  THE BOWL own goals 21.5 -> 26.3%. Stuck/min 36.7 -> 42.5 — inspect episodes (likely wide loops).
- Accept: 32-run batch own goals <= 15%, keeper presence >= 50%, no goal-mouth stacking in recordings, stuck <= before.
- Area: sports (bots) · Owner: gameplay-programmer · Files: `InputBot.gd`, `SportsMode.gd` (+ a `Tuning.gd` block)
- Impact: CPU teammates still score on you (own goals 21.5 % of goals), and there's no keeper to beat. 2v2 with a friend against CPUs is the
  most social format in the owner's fun mode.
- Keep the PROTECT list, including `SUPPORT_HOLD_FRAC` supporter logic and the 2.67 s restart.
- Merged CD3-03 (re-rank #7): `tools/out/cd3/rb/end.png` reads "WINNING GOAL · OWN GOAL BY ZIGGY". The CPU teammate scored 2 own goals in
  an 8-goal match (2 of 19 goals across two CD3 matches, 10.5 %). Losing on your bot partner's own goal is the most "this game is dumb"
  moment at a couch. **Accept addition:** in the batch, 0 CPU own goals in the final 2 points of any match, OR a goal-mouth clear rule (a
  bot inside its own goal third never strikes the ball toward its own goal; it clears wide), checked in a WK-93 recording.
- Status: open. Next-10 #4 after re-rank #7, lane S, after WK-131. Files `InputBot.gd` + `SportsMode.gd`: both are held by WK-135 until it
  commits. Diagnosis can start any time; code lands after WK-135. Its 32-run batch queues behind WK-135's batch for the headless slot.
  Never measure at the same time as WK-109 (one sports variable at a time).
- **Re-rank #9:** IN PROGRESS (lane S; `InputBot.gd`, `SportsMode.gd`, `Tuning.gd` dirty in the tree). It runs after the WK-131 A/B and on the 3.5 s
  gates. Two additions:
  - **QA-131-2** (`docs/audit/2026-11-15_wk131_ab.md` §6 guardrail, DECISIONS 2026-11-15): the CPU supporter is within 300 px of its own mouth
    at the gate open in only 33 % of kickoffs (bar 50 %). Add it to the batch Accept.
  - **CD4-09 watch:** 13 of 46 CD4 goals were own goals, but only 1 was a CPU's. Most came from the 8-direction keyboard seat. No action
    unless WK-CD5 or this batch shows more than 25 % own goals overall; the CPU own-goal Accept above stands.
  - Its 32-run batch is #2 in the headless queue.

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


### [x] WK-37c [P1][S] Ghost goats follow-ups: bot-ghost stacking, art-director look pass, faintness on wide cameras — ee46c22
- Source: WK-37b (1186bcf). T11 FAIL: two bots eliminated at the same spot start stacked (200 px spacing 72-93% vs 90%).
  T9/T10: art-director grade per docs/briefs/ghost_goats_2026-11-14.md R1-R8 — ghosts are faint specks on the wide
  islands_void camera (tools/out/wk37_ghosts_live.png); faded jetpack until bespoke ghost art. BAAA! bubble can sit over
  a living goat. Ghost over a platform can't puff (dud wisp only). Public Player.apply_surface_bounce() hook.
  T12-T15 (human-sim kingmaker, frame time, felt pass) -> next CD playthrough.
- Accept: T11 spacing >= 90%; art-director Ship; ghosts identifiable in a 4-player recording at zoom 0.46.
- Area: brawl (ghosts) · Owner: gameplay-programmer + art-director
- Files: `GhostDirector.gd`, `GhostGoat.gd`, `GhostPuff.gd`, `GhostBot.gd`, `ghost*.gdshader`, ghost `Tuning.gd` block. The public
  `Player.apply_surface_bounce()` hook touches `Player.gd`: do that sub-item after WK-128 commits, or leave it for last.
- Coordination: WK-53 (lane A) must NOT edit `GhostDirector.gd`. It listens to `EventBus.bleated`. This item owns the ghost files.
- If WK-CD3's T15 felt pass reports ghosts as clutter or too faint, fold its tuning into this item (spec fallback: `ghost_alpha` 0.40 -> 0.32,
  then `ghost_near_radius`).
- Status: done ee46c22.


### [x] WK-53b [P2][S] Living-goat taunt (Player.gd hook) + ScoreScreen taunts — 4ca9472
- Source: WK-53a. Hook: Player._physics_process right after `var intent = provider.poll()` (~l.548), before stun
  clears it: `if intent.taunt and not _dead: EventBus.bleated.emit(<player index>, false)`. AudioManager handles living
  bleats + rate limit. ScoreScreen taunts need PartyMatch to poll each human's taunt during STAGE_END/SCOREBOARD.
  After WK-128 releases Player.gd.
- Status: done 4ca9472 (living taunt: J / pad Y, BAAA! in goat colour + bleat, rate-limited, bots silent; rendered + recording).
  The ScoreScreen taunts and the bleat-on-fire moved to WK-53c.

### [x] WK-132 [P1][S] Bounce SFX hog the voice pool (~19/s, 7-14 of 14 voices, 0.95 s ring) and silence other sounds — 7764470
- Source: WK-53a sound-designer. Cap concurrent bounce voices (~5) and/or shorten the bounce tail; smash/KO/bleat must
  never be starved. Owner: sound-designer. Accept: busy-arena run (vortex/pinball) — 0 dropped priority sounds.


### [>] WK-133 [P1][M] Singularity: all four bots get pinned to the black-hole core bumper and the stage stalls — merged into WK-135
- Source: WK-132 sound-designer (screenshot: 4 bots squashed on the core, ~100 surface_bounced/s at 38-95 px/s).
  Gameplay bug (bot recovery vs radial gravity + bounce core from 93b5357). Owner: gameplay-programmer (bots/gravity).
  Accept: 40-stage Singularity batch — no stage with all bots stationary > 3 s; recording shows normal fighting.
- Status: merged into WK-135 (re-rank #7). The WK-135 spec §7.6 closes it with WK-135a + BR-135 + C4; its Accept is folded into §9 B.
  Close it with WK-135's commit hash once §9 B passes.

### [>] WK-134 [P2][S] `surface_bounced` fires every physics tick of resting contact (not just real impacts) — merged into WK-135
- Source: WK-132. Audio now filters it, but every other listener (FX, telemetry, fuel?) gets the flood — emit only on
  impacts above a speed threshold or on contact-begin. Check fuel refund + Juice don't depend on the flood (WK-128!).
- Status: merged into WK-135 (re-rank #7). Spec §7.6: no emit threshold; close it when §9 A shows <= 12 `surface_bounced` per
  goat-second in every probe and refunds no longer depend on contact rate.


### [x] WK-37d [P2][S] Ghost identity + islands_void faintness + art-director regrade — b76d36f
- Source: WK-37c. R3: which bot ghost is which fails (no P#/name pip on bot ghosts; horns too small at ~30 px) — add a
  small name/P# tag to ghosts in the owner colour. islands_void: ghosts faint on the bright field (design call: base
  opacity or apply the wide-camera boost earlier than zoom 0.46). P1 pip sits on a living goat when its ghost is just
  below (PlayerPips). Art-director regrade with tools/out/wk37c_R1_sheet.png etc. Move ghost consts into Tuning.


### [x] WK-135 [P1][M] Bumpers are standable (bodies come to rest on them — INV-11 violation, WK-128 spec finding E17) — 7005cf1
- **Re-rank #10: CLOSED.** Phase 3 built 04c7442, ruled 7005cf1 (sports ball-touch refuel ON; refund gates OFF), A0 re-check b1ca88b.
  Accept met: rest episodes 0 in every arm (`docs/audit/2026-11-16_wk135_p3_ab.md`), Singularity 40-stage arms with no hangs (WK-161 A/B),
  WK-128 (b) re-run done (fails -> stays OFF). WK-133 / WK-134 close with it. Residue: Singularity pins -> WK-161b; gates retune -> WK-175.
- **Phase 3 BUILT 04c7442, both switches OFF** (refund_gates_on, sports_touch_refuel). A/B next in the headless queue: P3 arm =
  GB_WK135_GATES=1 GB_WK135_BALL=1 vs OFF; also ball-only. Watch: Meadow Carousel void deaths after a cart hop at 0-4 fuel (3/8 vs 1/4;
  proposed fix: drop the 60 px re-arm floor for tier-less moving decks), sports starved share (the_box 2x), core thrust-pin 13/s vs 12.
- **Phase 2 BUILT (see git log; BR-135 ON)**: pinball post buzz 1.7 -> 0.40 s; singularity logged 1 pin episode (0.25/bot-stage vs spec <= 0.1,
  1 stage only) -> confirm in the A/B batch (wk135_no_pin true vs false). Phase 3 (gates ON + sports ball refuel) remains.
- **Phase 1 DONE 8eec92e** (bumper kick floor 48 px; 0 rest episodes; bumper-arena self-KO +5.9 pp to watch). Phases 2-3 (face
  classes + liveness valve, refund gates ON, ball-touch refuel via grant_fuel, bot pin-breaker BR-135 — recording shows a bot buzzing a
  pillar bumper 1.7 s) remain: rebuild from the spec (old scratch copy deleted).
- Source: WK-128 build (tools/out/wk/WK-128_*). Bodies rest on bumper tops (move <0.01 px/s); resting contact repeats
  every tick. With refund gates ON this hard-locked stages (0-fuel bot pinned on Singularity's bumper core forever); it
  is also the root of WK-133 (bots pinned to the core) and the surface_bounced flood (WK-134). Fix: minimum bounce
  speed on bumpers (physics change — game-designer prediction first; protected bounce constants untouched). Unblocks
  WK-128 part (b) (once-per-real-bounce refund + bumper hard-hit gate, built but OFF) and the sports economy ruling
  (sports ran on ~146 bumper refunds per bot-minute from grinding walls/ceilings).
- Accept: A9 probe — nothing rests on a bumper; Singularity 40-stage batch with no hangs; then re-run WK-128 part (b).
- Spec: `docs/specs/wk135_bumper_min_bounce_2026-11-15.md` (6e5d936). Phases: 135a kick floor; 135b face classes + BR-135 bot pin
  breaker + liveness valve; phase 3 = WK-128b refund gates ON + 135c sports ball-touch refund. Closes WK-133 and WK-134 (merged).
- Files: `BounceResolver.gd`, `Player.gd`, `InputBot.gd`, `SportsMode.gd`, `PartyMatch.gd`, `Tuning.gd` (no level JSON).
- Status: in-progress (lane P, gameplay-programmer, scratch copy, port 9105). It holds the files above until it commits (see In flight).
  WK-CD4 re-judges the refund side's feel (CD3 G3/G5 ran with the gates OFF).
- **Re-rank #9:** phases 1-2 are done (8eec92e, 742c37d). The phase-2 A/B batch is running and holds the headless slot.
  - **Phase 3 = Next-10 #1:** WK-128 (b) refund gates ON + 135c sports ball-touch refuel. Lane P, same agent.
  - `SportsMode.gd` is held by WK-108b, so the 135c hunk lands after WK-108b commits, or as staged hunks.
  - Don't touch `PartyMatch.gd` while WK-153 holds it.
  - **Accept addition:** phase 3's batch also re-runs WK-131's Accept on the merged build (spec §5.1: kickoff goals within 4 s <= 10 %, rally
    median 8-20 s, restart <= 2.8 s) plus the 1v1 sanity run, which the WK-131 A/B still owed.
  - Close WK-133 / WK-134 with phase 3's hash once §9 A/B pass.
  - WK-CD5 judges the refund feel.

### [x] WK-136 [P1][S] A near-empty re-light always delivers at least ~0.1 s of thrust (WK-128 regression, CD3-04a) — d23d2a4
- Area: brawl | trials (fuel feel) · Owner: gameplay-programmer (+ game-designer: invariant #14) · Source: creative-director WK-CD3
  CD3-04 (§5 G2). CD3 filed P2. The producer raised it to P1: it is missing feedback on a core action (FLY) at the worst possible moment.
- Evidence: in m1, 10 of 130 human boost presses (7.7 %) were billed down to `boost_relight_min_left` (1.0, leaving 0.76 after the same
  tick's drain). They delivered 3-5 thrust ticks (25-42 ms), where the pre-WK-128 counterfactual is 7-23 ticks. 4 of those 10 presses
  were followed by the presser's death within 3 s. 38 of 39 billed re-lights happened below 20 % fuel. With a healthy tank the bill is
  invisible (G1/G2 arrival times match bill ON and OFF to within 0.1 s).
- Impact: "the gauge shows a sliver, you press, and nothing happens", in recoveries and scrambles. It also feeds WK-20d's self-KO share.
- Do: cap the bill so a re-light always delivers >= ~0.1 s: raise `boost_relight_min_left` to ~3.0, or bill `min(bill, 0.5 x fuel)`.
  Feathering the last 10 % of a tank is worth almost nothing as an exploit. Re-check invariant #14 in `Tuning.gd`. Keep tapping dead with
  a healthy tank (WK-128 Accept). The HUD half (flash the billed chunk) is CD3-04b, merged into WK-99.
- Files: `Tuning.gd` (WK-128 block) and/or `Player.gd`. Lane P, after WK-135, which owns the same fuel ledger and changes the refund side.
- Accept: CD3's relight tracker (HumanSim) on the real build: 0 billed re-lights under 12 thrust ticks (0.1 s at 120 tps); the TapPilot
  A/B from CD3 (`tools/out/cd3/tap_ab.json`) still shows tapping costing more than holding; Flight School tut_02/03 feather still fails.
- Status: **done d23d2a4** (feel not judged by WK-CD4 -> WK-CD5). Corrected at re-rank #9; superseded note: open. Next-10 #3, lane P after WK-135.

### [x] WK-66b [P1][M] TRIALS goal zones still draw the old code grid — 19d924a
- Source: WK-66a art grade (docs/audit/2026-11-15_wk66a_artgrade.md follow-up 2). Ten TRIALS courses use `goal_zone` with free-standing
  goals up to 700x620; WK-66a only builds the cage where the zone has `net_mouth_x`/`net_back_x`. Needs a free-standing goal layout
  (or a different "finish" visual) — art-director brief first. Lane V (ArenaRenderer/GoalZone).
- Area: trials | art · Owner: gameplay-programmer + level-designer, art-director grades from in-game screenshots (brief §9)
- Brief: `docs/briefs/trials_goal_2026-11-15.md` (d0a2da7). No new art: the Rocketball goal cage from WK-66a in a neutral objective gold,
  stretched to any rectangle. These are "ball goes here" goals (`objective.win = "ball_in_goal"`), so a finish ring would be wrong
  ("ring = you go here", GoalGate).
- Files: `GoalZone.gd`, `SportsNetArt.gd`, `levels/courses/{s3_*,t_ball_cannon,t_bank_shot}.json` (optional display-edge fields).
- Accept: the brief's §9 tests, art-director Ship.
- Status: done 19d924a (blind read "goal net"; glow/pocket follow-ups shipped in WK-66c 334b45f).


## P2 — visible polish gaps

### [x] WK-130 [P2][S] Per-agent automation port: parallel rendered games without hijacking or killing each other — 1a91a55
- Area: tooling · Owner: gameplay-programmer (tooling)
- Source: WEEKEND_LESSONS "Port 9090 is shared" (WK-111 accidentally reset another agent's match, 775338e) and "`stop_game.ps1` kills EVERY
  Godot process".
- Impact: not player-facing. It removes the single-game-slot bottleneck: builders verify in parallel instead of queueing, which is why
  re-rank #6 is organised in lanes.
- Did:
  - `--gb-port` / `GB_PORT` in the interaction server (0 = off).
  - `gbplay.py --port`.
  - `run_game.ps1 -Port` no longer kills every Godot (`-KillAll` is opt-in). `stop_game.ps1 -Port`.
  - Recordings bind no port.
  - Loop rule: ports 9101+ per agent slot (WEEKEND_LOOP). Lesson 1a657e3. The run-and-playtest skill is updated.
- Status: done 1a91a55. The producer filed this entry retroactively in re-rank #6 and closed it on the commit + loop/skill docs. Evidence
  check: the first multi-lane session. If two agents collide on a port or a run kills another lane's game, reopen.

### [x] WK-85a [P2][S] Trials void reads as a lethal drop: Flight School lesson 1 fill band + lesson 4 floating props (CD3-06; split from WK-85) — 2702dc0
- Area: trials | art · Owner: art pipeline + level-designer, art-director grade · Source: creative-director WK-CD3 CD3-06, plus the band
  CD1 and CD2 flagged under WK-85 (split out at re-rank #7 so the S that matters is pullable on its own)
- Evidence: `tools/out/cd3/fs_07_t4.png`: the bottom half of lesson 4 is flat pale green, with bushes and fences floating at pad height
  and no ground under them. The lesson says "touch every pad", but nothing says "falling = start over"; a newcomer reads green as grass.
  Lesson 1: `tools/out/cd1/46_trials_go.png`, `48_trials_after.png` (bottom ~35 % flat mint fill). Islands Void's Brawl band was lifted by
  WK-37d and is no longer the urgent half.
- Do: paint a readable drop under Trials courses (cliff edge, haze, a sky gradient below), and anchor or remove the floating props in
  `tut_04_fuel_run.json`.
- Files: `ArenaRenderer.gd`, `levels/courses/tut_01_first_flight.json`, `tut_04_fuel_run.json` (lane V, after WK-66b).
- Accept: lesson 1 and lesson 4 screenshots at 1080p show no flat fill band and no prop floating over nothing; a blind read says "you can
  fall here"; art-director Ship.
- Status: done 2702dc0 (blind read: "drop through empty sky ... losing a life"; no formal art-director grade).

### [x] WK-85 [P2][S] Tall arenas: backdrop painting stretches into a murky smear; tall themed platforms gap — 5ea164e
- Source: WK-12 spot render (tools/out/wk/WK-12_the_summit.png, WK-12_twin_towers.png). Owner: gameplay-programmer + art.
- the_summit / sky_ladder_brawl (2100+ px tall): space_nebula scaled to cover reads as flat dark navy. Options: tile/parallax
  the painting vertically, or a starfield layer for tall space arenas. Themed bodies only draw a 64/128 px strip, so
  96 px+ platforms show an art-less band (perch_line, gauntlet_ridge, zenith, Scrapworks bolt_yard/the_ascent);
  twin_towers pinned to grass as a stopgap. Make themed bodies fill full collider height (as grass earth does).
- WK-CD1 re-judge (broader than "tall arenas"): the FIRST Trials course shows it too — the bottom ~35 % of the screen is a flat
  mint-green fill under the painted hills, goats fly through what reads as an unpainted void (`tools/out/cd1/46_trials_go.png`,
  `48_trials_after.png`). First impression of Trials. If the Trials backdrop needs its own fix, split it off as a separate S.
- Accept: the_summit + twin_towers + zenith screenshots read as a painted sky with fully skinned platforms; Flight School lesson 1
  shows no flat fill band below the painting.
- WK-CD2: still visible. The bottom third of Trials lesson 1 AND of Islands Void (a default Brawl arena) is flat mint fill. Part of CD2 gap #4.
  Split suggestion stands: the Trials/Islands Void fill band is the S worth pulling first; the tall-arena tiling can follow.
- WK-CD3: Islands Void's lift (WK-37d) helps in Brawl. Flight School lesson 4 is half flat-mint void with props floating over it (CD3-06).
- Status: done 5ea164e (no art-director grade; twin_towers rock fill reads pebblier). The Trials fill band was split to WK-85a (done 2702dc0).
  entry keeps the tall-arena tiling and the tall themed platforms (on deck, after WK-85a).

### [x] WK-87 [P2][S] Trials objective panel never covers the goal ring — 843c6c2
- Area: trials/HUD · Owner: ui-ux-designer · Source: creative-director WK-CD1 (CD1-03)
- Evidence: `tools/out/cd1/48_trials_after.png` — Flight School lesson 1 "FIRST FLIGHT": the dark "1 of 2 HOME" panel sits top-centre,
  exactly where the ring ends up once the camera re-frames; only a green arc of the target shows.
- Impact: the very first Trials instruction is "fly up to the ring" and the ring is hidden. Every new player, lesson 1.
- Do: move the panel to a corner, or collapse it to a small chip after ~3 s (or reserve a top band via the `camera_focus_points`
  seam — camera rules are owner-ruled, so prefer the HUD move). WK-35 restyles the same panel later and must keep this placement.
- Accept (rendered): Flight School lesson 1 at BOUNCE+0 s and +4 s with 1 and 2 players: the goal ring is fully visible in both.
- Status: done 843c6c2. WK-CD2 verified: ring top-right, panel top-centre (`tools/out/cd2/43_t1_go.png`).

### [x] WK-88 [P2][S] One naming rule for every fighter in match text (CPU vs VEX vs "VEX — CPU") — a4955e7
- Area: HUD/brawl · Owner: ui-ux-designer (rule) + gameplay-programmer · Source: creative-director WK-CD1 (CD1-04, CD rated P3;
  producer rates P2: a couch group asks "who is Vex?") · extends the identity systemic (WK-08/WK-10, both done)
- Evidence: `tools/out/cd1/m1/f005_STAGE_END.png`, `m1/f029_STAGE_END.png`, `20_victory_4.png` — bot card/pip say CPU, banners say
  "VEX SURVIVES!" / "P1 +1 · P2 +1 · VEX +1", Victory says "VEX — CPU"; humans are "P1" in banners but "BUTCH P1" on Victory.
- Do: pick one rule for HUD, pips, banners, ScoreScreen and Victory (e.g. humans "P#" everywhere; CPUs "CPU" + goat colour, or
  "VEX (CPU)" everywhere). WK-76's "bot tag shows hero name" must follow whatever is chosen; Victory contrast stays in WK-42.
- Accept (rendered): 2H+2CPU Brawl: HUD card, stage banner, ScoreScreen row and Victory row name each fighter the same way (4 screenshots).
- Status: done a4955e7. Also governs the WK-106 scorer / OWN GOAL banner names. WK-CD2 verified: "PUFF" / "PUFF CPU" consistent across
  banners, pause chips and the victory plate (`tools/out/cd2/10_victory_b.png`).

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

### [x] WK-38 [P2][S] Gate the 9090 automation server behind `--gb-dev` AND update run_game.ps1 in the SAME commit; version label only on title + Options — ab11c61
- Sources: C-28, CC-12.1, CC-8.4 · **WARNING**: landing the gate without `run_game.ps1` passing `-- --gb-dev` breaks gbplay and every later rendered QA — one commit, verify both
- Area: tooling · Owner: gameplay-programmer · Deps: none (do not interleave with a running QA session)
- Accept: `PLAY GOTTABOUNCE.bat` run -> nothing listening on 9090 (`netstat`); `tools/run_game.ps1` -> "Interaction server UP on 9090"
  and a gbplay screenshot succeeds; "v0.1" absent from ModeSelect/Lobby/ArenaSelect screenshots.
- Re-scope note (re-rank #6): WK-130 (1a91a55) added `--gb-port` / `GB_PORT` with 0 = off. The gate may now shrink to "the player build
  defaults to port 0 unless `run_game.ps1` passes one". Re-read the WK-130 server code when this is pulled, and keep the "same commit as
  run_game" rule.
- Status: done ab11c61.

### [x] WK-39 [P2][S] Hide the mouse cursor on pad/keyboard input and always in gameplay; hover focuses only after real motion — ab11c61
- Sources: C-26, CC-2.4, CC-12.2
- Area: menus · Owner: gameplay-programmer · Deps: WK-03
- Accept (rendered): screenshot mid-match shows no cursor; resting cursor over a sliding-in screen does not steal pad focus.
- Status: done ab11c61. UX4 re-check: `Input.mouse_mode` hidden while paused (CC-2.4/12.2).

### [x] WK-40 [P2][S] "B BACK" is a glyph chip, not a focus stop; fix ModeSelect back wiring — ab11c61
- Sources: C-24, CC-5.5, CC-5.2
- Area: menus · Owner: ui-ux-designer · Deps: WK-29 (glyph)
- Accept (rendered): pad focus never lands on a back button on ModeSelect/ArenaSelect/Options; mouse click on the chip goes back.
- Status: done ab11c61. UX4 re-check: BACK is a chip, never a focus stop.

### [x] WK-42 [P2][S] Victory screen: hide combat HUD, consistent button copy/size, readable CPU name — b2ac978
- Sources: R-28
- Area: menus · Owner: ui-ux-designer · Deps: WK-14
- Evidence: tools/out/cd_audit/25_victory_settled.png
- Accept (rendered): no HUD corner cards on Victory; buttons equal width, "QUIT TO MENU" copy; winner name contrast >= 4.5:1.
- WK-CD1: "VEX — CPU" in purple over the yellow burst is hard to read (`tools/out/cd1/20_victory_4.png`) — contrast stays here; the
  naming rule is WK-88. QUIT TO MENU still lands on the title and clears the lobby (R-26): the label must match the destination.
- WK-CD2: the combat HUD cards are still visible behind the victory screen (`tools/out/cd2/10_victory_b.png`); naming is now consistent (WK-88).
- WK-CD3: still visible behind both victory screens (`tools/out/cd3/m1/13_MATCH_END_late.png`, `m2_end.png`).
- Status: done b2ac978. UX4 re-check: HUD hidden on Brawl Victory, REMATCH default, B -> QUIT (`tools/out/ux/UX4_45`, `UX4_46`). Still open elsewhere: Trials end shows the HUD and the end screens use two button styles (WK-139); QUIT TO MENU lands on the title (WK-144).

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

### [x] WK-44 [P2][M] Options rebuild: aligned grid, RUMBLE toggle, SCREEN SHAKE (OFF/LOW/FULL), CONTROLS entry — 2e406dc
- Sources: C-30, R-22, C-10 (toggle), R-32 (rumble option)
- Area: menus · Owner: ui-ux-designer + gameplay-programmer · Deps: WK-19, WK-33
- Accept (rendered): rows aligned at the same x; toggles persist across relaunch (eval Settings); SCREEN SHAKE OFF -> zero trauma on a smash (eval).
- Merged UX4-01 (Options half) + UX4-16 (re-rank #8): `tools/out/ux/UX4_06` has no RUMBLE row. The footer offers "⊕ Adjust" on
  every row, including the FULLSCREEN toggle (should read **A** Toggle there; `UX4_08`). Rows use a yellow-ring focus while buttons
  use a green fill: acceptable as a widget-class rule, but write it into the menu-system note so it is deliberate. The CONTROLS entry
  itself ships with WK-33.
- Status: **done 2e406dc**. Corrected at re-rank #9; superseded note: open. Deps: WK-19 for RUMBLE only; the grid / SCREEN SHAKE / footer half can ship first. Lane U after WK-33 (`OptionsScreen.gd`).

### [x] WK-45 [P2][S] Distinct UI sounds (move/confirm/back/deny/join x4/ready/all-ready/hold-tick) — 71ad7fe
- Sources: C-22, CC-9.1, lobby review L4 (lobby uses re-pitched powerup/super/click placeholders)
- Area: audio · Owner: sound-designer · Deps: none · Note: CC0 audio is already allowed (DECISIONS 2026-11-14 ruling b2; licence note in `assets/sfx/LICENSES.md`)
- Lobby set (L4): `ui_join` (slot-pitched), `ui_ready`, `ui_all_ready` banner sting, `ui_deny`, `ui_hold_tick`, `ui_card_flip`
  (RULES flip); the per-goat bleat on lock reuses the WK-53 bleat when it exists.
- Accept: each UI event sets a distinct `AudioManager.last_sfx` id (eval across ModeSelect/Lobby/Pause); join pitch rises P1->P4.
- Merged UX4-15 (re-rank #8, code-read, not by ear): `HerdLobby.gd` un-ready (~l.704), hold ticks (~723), random land + unlock (~1466)
  are all `AudioManager.play_sfx("ui_click", {pitch …})`. The sound files are the sound-designer's; the `HerdLobby.gd` call-site swap
  must queue behind whichever lobby item holds that file (WK-28a / WK-138) or use staged hunks.
- Status: open (sound-designer; sample sourcing runs outside the Godot cap).

### [x] WK-46 [P2][M] Menu nav repeat on held D-pad/stick + explicit LS axes on `ui_*` — 17ffa8d
- Sources: C-21 (global half; lobby half in WK-05), CC-5.3
- Area: menus · Owner: gameplay-programmer · Deps: WK-03
- Accept (rendered): holding pad right on ArenaSelect moves >= 5 cards in 1 s after 0.40 s delay; LS navigates with hysteresis (no double-steps).
- Status: open

### [ ] WK-47 [P2][S] Identity-colour rim on each goat body
- Sources: R-05 (rim part), R-04 (Smash-ring alternative) — sunset arena PUFF/BILLY confusion
- Area: brawl/art · Owner: gameplay-programmer + art-director · Deps: WK-08
- Accept (rendered): sunset arena with PUFF + BILLY: rims distinguishable at gameplay zoom (art-director verdict).
- UX4-09 (re-rank #8): in sports the rim should take the TEAM colour (team variant), so the side reads from the body, not just the tag.
- Status: open

### [x] WK-48 [P2][S] Dry-tank tell: jetpack sputters when fuel < super minimum — a0834b8
- Sources: D-19
- Area: brawl · Owner: gameplay-programmer · Deps: none
- Accept (rendered): eval fuel=3 -> sputter emitter visible; fuel=50 -> not.
- Status: done a0834b8. Accept passed rendered on keyboard AND pad device 0 (`tools/out/wk/WK-48_final_*`, `WK-48_seq_crop`, `WK-48_dry_crop`, `WK-48_rec_p*_f*.png`); WK-93 rec `tools/out/rec/WK-48_brawl` (recorded with every goat at -18 dB to measure the human level). Unheard by a human: listen-test item for the owner checklist. Bots never hold boost dry (WK-167), so dry coughs are human-only in practice.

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

### [x] WK-52 [P2][S] KO meta counts human KOs only and moves off the shared lobby; unlock toast becomes a banner card — 5a74fa8
- Sources: R-25, R-24 (toast part)
- Area: menus · Owner: gameplay-programmer + ui-ux-designer · Deps: WK-06
- Note: the lobby half may be moot — HerdLobby.gd has no KO-meta chip (the old CharacterSelect was deleted). QA re-check; the human-only count + toast-card halves stay.
- Accept: all-bot match -> counter unchanged (eval); lobby shows no KO chip; unlock toast renders as a card with icon.
- Merged CD3-07 (re-rank #7): `tools/out/cd3/rb_01_lobby.png`: "FLAIR UNLOCKED BUBBLEGUM JETSTREAM" in outline text with no panel, across
  the P2 and P3 names, and it doesn't say whose unlock it is. It clears in ~2 s. Accept addition: the card names (or colours) its owner
  and never covers a lobby slot's name.
- Status: done 5a74fa8. UX4 rendered re-check: cream card in the header band, never covers a slot name (`tools/out/ux/UX4_88`). Icon is a generic star -> WK-145.

### [x] WK-53 [P1][S] Taunt / bleat sample — (a) ghost bleats done 2fa94cd; (b) living taunt pending: (ghost bleat now, living-goat taunt after WK-128) — raised P2 -> P1 at re-rank #6 — 4ca9472
- Sources: D-15 · Binding: pad Y [3] / keyboard per CC-2.2 (Y is unused in gameplay per CC-1.1)
- Area: brawl/audio · Owner: sound-designer + gameplay-programmer · Deps: none · Note: no bleat in assets/sfx; source a CC0 one (ruling b2). The bleat is shared with WK-45 (lobby lock) and WK-37 (ghost quack)
- Accept: taunt -> `last_sfx` starts "bleat_" within 1 frame in COMBAT and on ScoreScreen; 10 presses/s -> <= 3 sounds; "BAAA!" puff in colour (screenshot).
- Raised P2 -> P1 (re-rank #6, depth-first): WK-37b shipped ghost goats with a SILENT bleat. The `taunt` action (pad Y / J),
  `InputIntent.taunt`, the rate limit and `EventBus.bleated(player_idx, ghost)` all exist; only the sample is missing. The ghost spec
  says "T15 Q5 can't pass until WK-53 lands" (`docs/specs/wk37a_ghost_goats_2026-11-14.md`). The dead are ~half a weaker player's
  evening (CD2: 48 % of combat frames), so this finishes CD2 gap #1.
- Split inside the item:
  - (a) **Now:** source a CC0 bleat per hero (ruling b2; licence in `assets/sfx/LICENSES.md`). `AudioManager` plays it on
    `EventBus.bleated`. Do not edit `GhostDirector.gd` (lane G owns it).
  - (b) **After WK-128 commits:** the living-goat taunt reads `intent.taunt` (`Player.gd`, or a `PartyMatch` listener) and emits
    `bleated(idx, false)`. Commit (a) alone if (b) is still waiting.
- Accept addition for (a): a GHOSTS ON stage, ghost presses Y -> `last_sfx` starts "bleat_" within 1 frame, rate limit holds.
- Status: done 4ca9472 ((a) ghost bleats 2fa94cd, (b) living taunt 4ca9472).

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

### [>] WK-56 [P2][S] Stall breaker by escalation (faster powerups at 20 s, golden bubble at 30 s) — merged into WK-169 (re-rank #10)
- Sources: D-23, R-07 (sudden-death alternative) · **OWNER-RULED**: no timer may END a stage (owner 2026-07-03) — this only offers
- Area: brawl · Owner: gameplay-programmer · Deps: none
- Accept: scripted 1v1 no smashes 30 s -> golden bubble spawns at 30-31 s; stage-end causes unchanged.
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

### [x] WK-60 [P2][S] ArenaSelect copy and layout fixes ("WAYS TO PLAY", "1 / 6", RANDOM card copy, empty lower half) — 614f456
- Sources: R-20 (copy/layout half)
- Area: menus · Owner: ui-ux-designer · Deps: none
- Evidence: tools/out/cd_audit/14_arena_select.png, 15_arena_select_right.png
- Accept (rendered): screenshot shows corrected copy, no dead half-screen; ui-ux verdict.
- Merged UX4-12 (copy/prompt half) + UX4-25 (re-rank #8):
  - **Lying prompt:** with a LOCKED card focused the footer still says **A FIGHT!** (`tools/out/ux/UX4_33`). It must read
    "LOCKED · win <CIRCUIT>" (pressing is already refused, `UX4_34`).
  - Shelf headers disagree: "WAYS TO PLAY" (Brawl) vs "COURTS 8" vs "CIRCUITS 6" — one pattern for all three.
  - Brawl screen is ~30 % empty sky above the shelf and ~30 % grass below it (`UX4_31`).
- Re-scoped (re-rank #8): this item is the S copy/prompt/header pass. The "no dead half-screen" layout fix (Mario Kart cup-select
  preview region) moved to **WK-60b** (M); this Accept's "no dead half-screen" clause moves with it.
- Files: `ArenaSelect.gd` + `scenes/ui/ArenaSelect.tscn` (+ `HintStrip.gd` for the locked prompt).
- Status: **done 614f456** (WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open (UI lane, on deck; pairs with WK-60b in the same files).

### [x] WK-60b [P2][M] Arena / court / circuit select: focused-card preview region in the top half (split from WK-60, UX4-12) — 614f456
- Area: menus · Owner: ui-ux-designer (+ art-director for key-art crops) · Source: ui-ux-designer UX4-12 (layout half) + UX4-25 (crest
  half), re-confirming WK-60 / R-20
- Evidence: `tools/out/ux/UX4_31` (Brawl: shelf floats in ~60 % empty sky/grass), `UX4_64` (court cards' lower half blank),
  `UX4_79` (Trials circuit cards show no cleared state or crest). UX4 calls this the weakest-looking screen in the flow.
- Impact: every match start passes through it; it is the last "programmer menu" screen on the main route.
- Do: top half = large preview of the focused card (circuit/court painted key art, name, "EASY · 20 ARENAS" in words, not bare stars);
  shelf in the lower half. Trials circuit cards show cleared state + the existing crest (crests 6/6 exist). Courts use WK-65's cards when
  they land; until then the preview uses the existing court art, never the dark-stadium strip at hero size.
- Files: `ArenaSelect.gd/.tscn`, `ShelfRail.gd`, `MenuCard.gd` (shared with ModeSelect: re-check mode select after).
- Deps: WK-60 (same files, do first). Art is reuse-only for Brawl/Trials; court previews improve again after WK-65.
- Accept (rendered 1080p, all three modes): no band of the screen above ~20 % height is empty; locked + cleared states visible; ui-ux
  Ship verdict.
- Status: **done 614f456** (WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open (UI lane, on deck after WK-60). Scope-check: polish of an existing screen, no new flow (WK-61 stage-pick stays separate).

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

### [x] WK-65 [P2][M] Painted court-select cards (Rocketball + Dropshot, 11 courts) — e6d7483
- Sources: R-15 (cards half) · art generation
- Area: art/sports · Owner: art pipeline + art-director · Deps: none
- Evidence: tools/out/cd_audit/44_rocketball_courts.png, 50_dropshot_4s.png; WK-98 §4: all 8 Rocketball thumbs are the same dark
  stadium (`tools/out/sports/06_courtselect.png`).
- Merged WK-98 SP-17 (P3/S): the DROPSHOT **mode card** art is a goat spiking a beach ball into a soccer goal frame (contradicts "don't
  let it drop"), and its title sits ~30 px below its neighbours (`tools/out/sports/01_modeselect.png`). Re-cut with a net + sand (or edit
  the image) and align the title baseline. Separable S piece: can ship before the court cards.
- Accept (rendered): court select screenshots show illustrated cards matching Brawl/Trials quality; ModeSelect shows a Dropshot card
  with a net, title baseline level with its neighbours; art-director approval.
- WK-CD3 (CD3-09 cards half, merged re-rank #7): court-select thumbnails are still the old dark-stadium previews with half-empty cards
  (`tools/out/cd3/rb_04_court.png`).
- UX4-12 (art half, merged re-rank #8): court select still dark-stadium thumbnails with blank lower halves (`tools/out/ux/UX4_64`);
  the Brawl RANDOM ROTATION card uses the old dark screenshot strip (`UX4_35`). Add a painted RANDOM ROTATION card to this art batch.
- Status: **done e6d7483** (art cc9036f; WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open (kept P2 by WK-98 §4; on deck). Art generation runs outside the Godot cap.

### [x] WK-66a [P1][M] Nets read as nets: Dropshot net panel (DOME's moving net visible) + Rocketball goal net sprite (WK-98 SP-13) — 2bd049c
- Area: art | sports · Owner: art pipeline + art-director (grade) + level-designer · Source: WK-98 SP-13, split out of WK-66 and raised
  to P1 (WK-98 §4). Re-sized: CD filed S, but it needs art generation, a draw hook over the existing bumper collider and an art-director
  grade, so M.
- Evidence: `tools/out/rec/wk98_ds_dome_2v2/frame00000436.jpg` (DOME net = dark steel column on the dark stadium, lost at couch
  distance); BEACH / CORAL COVE nets are a 30 px stack of white balls that reads as a pole; Rocketball goal mouths have no net
  (`tools/out/sports/evidence/sp_goal_moment_center.jpg`).
- Impact: the net is the one piece of geometry every Dropshot shot is about.
- Do: themed net sprite (mesh panel + bright top cord + posts) drawn over the existing collider (collision unchanged, PROTECT); DOME gets a
  moving-state cue (glow when the under-gap opens). Does not wait for WK-65 (readability, not style).
- Accept: art-director grade on a DOME frame and a BEACH frame at 1080p: the net is readable at couch distance; Rocketball goal shows a net.
- Status: done 2bd049c.
  while WK-122 is still in the lane; only the draw-hook code waits.

### [x] WK-66 [P2][M] Court in-game art: tiled crackable Dropshot floor, a real beach, frame-filling stadium (nets split to WK-66a) — e3e11d5, 82a7f7d (closed on WK-CD7 re-check)
- **Re-rank #12: closed.** Every Accept clause is now seen rendered: SUNSET BEACH shows a beach (WK-66d 82a7f7d; `WK-CD7_28_beach_kickoff.png`),
  floor tiles crack, blacken and open into holes that "you understand without being told" (`WK-CD7_30_ds_burst_sheet.png`,
  `WK-CD7_ds1_c002_L0.png`; producer looked at the sheet), no letterbox (WK-122 e3e11d5). Per-court tile skins are a new art ask: WK-207.
- **Re-rank #11:** the "real beach" half (all three Dropshot backdrops) is split out as **WK-66d** (CD6-06, Next-10 #6). The frame-filling
  stadium shipped as WK-122 (e3e11d5). What stays here: Dropshot floor tiles that visibly crack (on deck).
- Sources: R-15 (in-game half) · art generation
- Area: art/sports · Owner: art pipeline + level-designer · Deps: WK-65 (shared style), WK-66a (net style)
- Evidence: tools/out/cd_audit/45_rocketball_1s.png, 51_dropshot_start.png, 52_dropshot_4s.png; WK-98 SP-12: every court uses the same
  dark stadium backdrop.
- Accept (rendered): SUNSET BEACH shows a beach; floor tiles visibly crack; no letterbox frame.
- WK-CD2 gap #4: still "a dark stadium in a flat letterbox, and SUNSET BEACH has no beach". The letterbox half is WK-122 (S, pull first).
- Status: open

### [x] WK-83 [P2][S] Lobby: "who are we waiting on" nudge + title-safe layout — 6e57111
- Source: ui-ux-designer lobby review L7 + L9 · Area: menus · Owner: gameplay-programmer (lobby builder) · Deps: none
- Evidence: L9 code-verified 2026-11-14 — HerdLobby.tscn Header/BackBtn offset_top 22, Footer offset_bottom 1066 (1080 space). L7 is a missing cue (spec).
- Do: (L7) a READY player pressing A/Start before the banner nudges every still-PICKING panel (8 px, 0.12 s) and flashes its
  status bar (the RULES-open nudge already exists — reuse `nudge`); (L9) header chips start at y >= 40, footer bottom <= 1030.
- Accept (rendered 1920x1080): burst shows PICKING panels nudge on a READY player's early Start; header/footer inside the 5 % safe area.
- Merged UX4-04 (re-rank #8): the safe-area half is not lobby-only. BACK chips span y 22-95 and footers y 1012-1048 on mode select,
  lobby and arena select (`tools/out/ux/UX4_12`, `UX4_17`, `UX4_31`, `UX4_64`); the safe band is y 54-1026. Fix it once in the shared
  `MenuScreen` header/footer layout (chip top >= 54, footer bottom <= 1026) so every screen inherits it. Accept widens to all
  MenuScreen screens.
- Files: `MenuScreen.gd` (shared: ModeSelect, ArenaSelect, Options) + `HerdLobby.tscn` / `HerdLobby.gd` (nudge).
- Status: **done 6e57111**. Corrected at re-rank #9; superseded note: open. Rides with WK-138 as one lobby pass (lane L). The `MenuScreen.gd` hunk must not land while WK-33 is mid-edit on
  `Options.tscn`; re-screenshot Options after.

### [ ] WK-84 [P2][S] READY banner polish (the flattest element at the screen's peak moment)
- Source: ui-ux-designer lobby review L5 · Area: menus/art · Owner: ui-ux-designer (+ art-director verdict) · Deps: none (font pass WK-17 first is nicer, not required)
- Do: 6 px chocolate top/bottom border, white 0.22 gloss stripe over the top 30 %, GO glyph 60 px tall (now ~40 px beside 76 px text).
  Painted ribbon art (E.11) is optional and cut this weekend (see Deferred).
- Accept (rendered 1080p): banner capture beside the review's 18b; ui-ux Ship verdict.
- Status: open

### [x] WK-125 [P2][S] Lobby auto-joins the device that confirmed the mode, even when other players carried over — bbe6996
- Area: menus · Owner: gameplay-programmer (lobby builder) · Source: creative-director WK-CD2 (CD2-04, CD rated P3; producer P2: it is the
  owner's own complaint surface, "2 users using 2 controllers totally cant select their character")
- Evidence: from an empty lobby the confirming pad becomes P1 automatically. After P1 backed out of the Rocketball lobby (P2, P3 still joined)
  and confirmed DROPSHOT, P1's pad was NOT seated: its slot read "PRESS A TO JOIN" while the other two showed READY
  (`tools/out/cd2/30_ds_lobby.png`).
- Impact: one extra press plus a "why am I not in?" moment on every CHANGE SETUP / hold-B round trip into another mode.
- Do: on lobby entry, auto-join the confirming device if it is not already seated, whatever else carried over (WK-05's rule, applied always).
- Accept (rendered): P1 holds B out of a Rocketball lobby with P2 + P3 joined, confirms DROPSHOT on its pad: lobby shows P1 seated PICKING
  next to P2/P3; empty-lobby auto-join still works; a device that is already seated is not duplicated.
- Status: done bbe6996. UX4 rendered re-check: the confirming device is auto-seated as P1 (CC-4.8).

### [x] WK-138 [P2][S] Lobby prompts tell the truth: footer of always-true verbs, one hold-B exit chip, no LOCK IN on a taken goat (UX4-05 + UX4-03 + UX4-17) — 6e57111
- Area: menus · Owner: ui-ux-designer (+ gameplay-programmer, lobby builder) · Source: ui-ux-designer UX4 2026-11-15 (UX4-05 P2, UX4-03 P2,
  UX4-17 P3; one root cause: lobby prompts that are not true for the player reading them, CC-1.7)
- Evidence:
  - UX4-05: keyboard-only footer is a 6-chip wall: **ENTER** JOIN/READY · **ESC** BACK OUT · R RANDOM · ◀▶ GOAT/FLAIR · **ENTER** GO! ·
    **ESC** HOLD: EXIT (`tools/out/ux/UX4_17`). Same key, two meanings; three B/Esc prompts at once (top BACK chip + BACK OUT + HOLD: EXIT);
    GO! advertised while nobody is ready.
  - UX4-03: a seated PICKING pad holding B 1.2 s empties its slot on the press, no ring, lobby stays (`UX4_75`); the ring/exit only happen
    for an unseated device (`UX4_76`). Code: `HerdLobby._on_back_press` only starts `_hold_b` when `si < 0`.
  - UX4-17: while P1's panel says TAKEN BY P2 the prompt still reads "ENTER LOCK IN" (`UX4_22`).
- **Producer ruling on UX4-03 (do not re-litigate):** the behaviour is the deliberate WK-82 fix (4d5d356) + director decision 2026-11-14:
  a press that un-readies or leaves must never arm the exit ring, because "READY player holds B to change goat -> ejects all 4" was the
  lobby review's L8 bug. UX4's proposed redesign (arm on every press, act on release) would re-open L8, so it is NOT adopted. The defect is
  the **prompt**, not the behaviour: fix it by making the prompt true.
- Do:
  - Footer = always-true verbs only: JOIN/READY, BACK OUT, RANDOM, GOAT/FLAIR. GO! lives only on the READY TO FIGHT! banner (already prints it).
  - The top-left chip becomes the hold-B exit (it already shows the ring, `UX4_76`) with copy that is true for seated players too, e.g.
    "B BACK OUT · HOLD WHEN OUT: EXIT" (ui-ux picks the words; must fit the 28 px floor). Footer HOLD: EXIT chip goes.
  - A taken goat's panel prompt greys out / reads "TAKEN" instead of LOCK IN.
- Files: `HerdLobby.gd` + `scenes/ui/HerdLobby.tscn` (footer, chip), `LobbySlot.gd` (panel prompt), `HintStrip.gd` if the chip logic lives there.
- Accept (rendered 1080p, keyboard-only, pad-only, mixed): footer shows <= 4 verbs, no key with two meanings, exactly one exit prompt; with
  nobody READY no GO! anywhere; a seated READY player holding B 2 s still only un-readies (WK-82 Accept unchanged); a taken goat shows TAKEN;
  ui-ux Ship verdict.
- Status: **done 6e57111** (fixes 89aeb8e). Corrected at re-rank #9; superseded note: open. UI lane (lane L), with WK-83 as one lobby pass, after WK-28a (same `HerdLobby.gd`).
- Record note (WK-225, 2026-11-21): chip copy "NOT JOINED? HOLD TO EXIT" -> "HOLD TO CHANGE GAME" (32 px with the mixed-couch
  twin, 34 px without). The Accept line "a seated READY player holding B 2 s still only un-readies" is unchanged.

### [x] WK-139 [P2][S] End screens share one button kit + an A/B glyph footer; Trials end hides the HUD (UX4-06 + UX4-07) — 7cb2f9f
- Area: menus · Owner: ui-ux-designer · Source: ui-ux-designer UX4 2026-11-15 (UX4-06, UX4-07; UX4-21 rides along)
- Evidence:
  - UX4-06: Brawl and Sports Victory draw unfocused CHANGE SETUP / QUIT TO MENU **grey and translucent** — reads as disabled across a room
    (`tools/out/ux/UX4_45`, `UX4_73`); Trials end draws them cream (`UX4_84`). None has a glyph row, so B -> QUIT (CC-10.1) is undiscoverable.
  - UX4-07: Trials end still shows the P1/P2/P3 cards and the objective panel behind TRIALS COMPLETE! (`UX4_84`). WK-42 hid them on the
    Brawl Victory only.
- Do: victory buttons above the dim layer (or opaque ToyKit cream fill) so all three end screens use the title/pause kit; footer "**A** select
  · **B** quit" via the shared glyph component (PAD glyphs when a pad is joined, CC-1.6). Hide MatchHUD + TrialsHUD on Trials MATCH_END the
  same way WK-42 did.
- Rider (UX4-21, P3, same file, do if cheap): Sports Victory OWN GOALS header wraps to two lines; P1's own goal gets the gold leader pill
  (never highlight own goals); RED rows tinted but BLUE not; court behind barely dimmed (use the Brawl Victory's dim strength).
- Files: `VictoryScreen.gd/.tscn`, `SportsVictory.gd/.tscn`, `TrialsHUD.gd` (visibility); the Trials end copy lives in `TrialsMode.gd`
  (read-only here).
- Accept (rendered): Brawl / Sports / Trials end screens side by side: identical button kit, no translucent grey, glyph footer on all three;
  Trials end shows no HUD cards or objective panel; WK-11 arm gate unchanged; ui-ux Ship verdict.
- Status: **done 7cb2f9f** (WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open. UI lane (lane U), disjoint from WK-33's and the lobby's files: can run in parallel with either.

### [x] WK-140 [P2][S] Title quit dialog: last navy panel -> opaque cream ToyPanel with glyph hints (UX4-14) — 7cb2f9f
- Area: menus · Owner: ui-ux-designer · Source: ui-ux-designer UX4-14 2026-11-15
- Evidence: `tools/out/ux/UX4_05`: navy rounded "QUIT GOTTABOUNCE?" panel in an all-cream product; PLAY's outline ghosts through its lower
  edge (the 0.97-alpha ToyPanel lesson).
- Do: `ToyKit.fill_panel(p, ToyKit.CREAM)` opaque, red QUIT, green STAY (keeps STAY default focus, CC-6.1), A/B glyph hints inside the card.
- Files: `MainMenu.gd` + `scenes/ui/MainMenu.tscn`.
- Accept (rendered): quit dialog is cream, opaque (nothing shows through), opens on STAY; ui-ux Ship.
- Status: **done 7cb2f9f**. Corrected at re-rank #9; superseded note: open. UI lane filler: tiny, disjoint files; pair with WK-139 (same kit work).

### [x] WK-141 [P2][S] Controls legend: lay out before the first visible frame; sports legend shorter and out of the ball's band (UX4-11 + UX4-10) — a1904ba
- Area: HUD | sports · Owner: ui-ux-designer · Source: ui-ux-designer UX4 2026-11-15 (UX4-11; UX4-10 is a fix to WK-113, done 5a74fa8)
- Evidence:
  - UX4-11: ~0.6 s after pressing A on an arena the Brawl legend renders as ONE row x 165-1750, over the P3 card and hiding the PUFF CPU card
    (`tools/out/ux/UX4_39`), then reflows to the WK-29 two-row layout (`UX4_41`). Every match start.
  - UX4-10: in live sports play the goal chip + two legend rows span y 135-340 inside the court while the ball flies through that band
    (`UX4_65` frame 5); the SUPER line is 54 chars; the ZIGGY CPU tag collides with a legend row (frame 2).
- Do: compute the wrap hidden and show it next frame (or alpha 0 until the size settles). Sports: shorten SUPER to "**X SUPER-SMASH** ball or
  rival"; fade to ~40 % at the first ball touch and remove at the first goal, or dock it in the stands above the court roof (y < 90).
- Files: `ControlsLegend.gd` (+ `scenes/ui/ControlsLegend.tscn`, `LegendChip.tscn`). Listens for a ball-touch/goal signal on `EventBus`
  (read; append a signal only in its own block if none exists). No `SportsMode.gd` edit.
- Accept (rendered): a 10-frame burst from arena confirm shows no single-row legend frame; a Rocketball frame 3 s after the first touch shows
  the legend faded or docked out of the court; the SUPER line fits one row.
- Status: **done a1904ba** (sports goat overlap -> WK-156). Corrected at re-rank #9; superseded note: open. UI lane (HUD files); pairs with WK-119 for the sports-readability pass.

### [x] WK-142 [P2][M] Trials end is a celebration, and its default focus is the next circuit (UX4-08) — 2e406dc
- Area: trials | menus | art · Owner: ui-ux-designer + art-director (panel art) · Source: ui-ux-designer UX4-08 2026-11-15
- Evidence: `tools/out/ux/UX4_84`: one cream card, TRIALS COMPLETE! / "All courses cleared." / PLAY AGAIN · CHANGE SETUP · QUIT TO MENU. No
  goats, no circuit name, no crest, no "NEXT CIRCUIT UNLOCKED". PLAY AGAIN (default) replays the same 9 courses.
- Impact: the payoff of a co-op circuit is a dialog; the obvious next press is the next circuit, which isn't offered.
- Do: default focus **NEXT CIRCUIT: <NAME>** when one exists, then PLAY AGAIN, CHANGE SETUP, QUIT. Show the Herd cheering, the circuit's name +
  existing crest, and the unlock reveal if this clear unlocked something. Binary only: no times or medals (v10 §5).
- Art ask: a "herd celebrates" panel illustration, transparent PNG (art pipeline, outside the Godot cap; brief first).
- Files: `VictoryScreen.gd/.tscn` (Trials variant), `TrialsMode.gd` (next-circuit lookup) (+ `GameConfig.gd` if circuit unlock state lives there).
- Deps: WK-139 (same `VictoryScreen.gd`; the kit first). Scope-check: deepens an existing screen, adds one button, no new flow: DO.
- Accept (rendered): clearing Flight School lands on NEXT CIRCUIT focused; A starts its first course with the same players; the screen shows the
  goats, name and crest; ui-ux + art-director Ship.
- Status: **done 2e406dc** (WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open (on deck after WK-139)

### [x] WK-143 [P2][S] RULES panel: neutral value pills, green only on the focused row (UX4-20) — a1904ba
- Area: menus · Owner: ui-ux-designer · Source: ui-ux-designer UX4-20 2026-11-15 (WK-14 focus grammar)
- Evidence: `tools/out/ux/UX4_24`, `UX4_25`: six solid-green value pills; focus shown only by a thin yellow row ring + arrows. Under WK-14's
  "only the focused thing is green", six green pills read as six focused buttons.
- Do: cream value pills with chocolate text; the focused row gets the yellow ring plus a green pill with ◀ ▶.
- Files: `Stepper.gd` + `scenes/ui/Stepper.tscn` (RULES rows; check the Options sliders/toggles that share it).
- Accept (rendered): RULES panel open on pad: exactly one green pill; moving focus moves it; ui-ux Ship.
- Status: **done a1904ba**. Corrected at re-rank #9; superseded note: open. UI lane filler; disjoint from the lobby pass unless the pills are drawn in `LobbySlot.gd` (then same lane, after WK-138).

---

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

### [x] WK-79 [P2][S] Audio numbers first: LUFS / true-peak / spectrum on a recorded match mix (79a), then the mix pass (79b) — 3326134, eb22764, b6d0382
- **Re-rank #10: CLOSED.** 79a measured 3326134, 79b mix eb22764, 79c payoffs b6d0382 (+ WK-163 Stingers bus 758e163). Independent
  re-measure in WK-CD5: -16.9 LUFS, LRA 5.8, TP -1.9 dBTP, KO +6.5 LU, jetpack -17.9 dB. Remaining fails (countdown loudest, quiet
  supers, dark balance) -> WK-170. The WK-45 dependency was bypassed (UI sounds are still placeholders; WK-45 stays open).
- Sources: R-33; WK-CD4 closing note (four creative-director passes in a row couldn't hear the game) · Owner: sound-designer
- **Re-rank #9: raised P3 -> P2 and split.** The studio has no ears, so turn "sounds fine?" into numbers before anything is called shipped.
- **79a (now, no deps):**
  - Source: a Brawl (MEADOW MILE, 4 goats) and a Rocketball WK-93 recording with audio. Godot's AVI Movie Maker writes the mix into `movie.avi`
    as PCM (PNG mode writes a WAV beside the frames). Keep the AVI instead of sweeping it.
  - Cheapest path: ask WK-153's recording to keep its `movie.avi`. Otherwise one 60 s recording in a free slot.
  - Offline report (Python / ffmpeg, outside the cap):
    - integrated LUFS and loudness range per mode;
    - true peak (WK-121 bar: <= -1 dBFS);
    - per-event loudness vs the bed for bleat, gate whistle, dry click, KO sting, smash, bounce;
    - a spectral masking check (do bounces bury the whistle and the dry click?);
    - music ducking under KO stings.
  - Each fail is filed as an S item.
- **79b (after WK-45 + 79a):** fix what 79a flags. The subjective "does it sound good" stays BLOCKED (human ear).
- Accept (79a): report in `docs/audit/` with the numbers and the recording names. Every measured event lands within its target, or is filed.
- Status: open. Next-10 #6.

### [x] WK-101 [P3][M] Residual stage-load spike (62-72 ms) at STAGE_INTRO — 4de79bb
- **Re-rank #12: UNBLOCKED** (GPU fixed 2026-11-20). On deck #1; run it in the exclusive window right after WK-90's measurement. **Merged
  CD7 watch:** one 64 ms frame in 56.3 s of 1080p Brawl COMBAT on the real GPU (p50/p95/p99 8.33 ms; `tools/out/wk/CD7_data/FrameProbe.gd.txt`),
  probably a first-use shader / VFX compile. Add to Accept: log the timestamp and phase of every frame > 25 ms across the 15 stages, and
  name the cause of any in COMBAT (pre-warm it if it is a shader).
- Area: perf · Owner: gameplay-programmer · Source: performance-analyst docs/audit/2026-11-14_perf_wk91.md rec 4
- Evidence: 180 s recorder on the fixed build: 6 frames over 33 ms, 0 over 100 ms; worst 62-72 ms at STAGE_INTRO (Twin Moons,
  Singularity). In-tree `_load_stage` costs 17-54 ms, plus respawn + HUD work in the same tick.
- Impact: low. The spike hides behind the stage intro card, and the game otherwise holds 120 fps. It would matter on a slower couch PC.
- Do: build the next level off-tree during SCOREBOARD and swap it in at STAGE_INTRO, or spread the load over 2-3 ticks.
- Accept: same 180 s recorder run, screen on: 0 frames over 33 ms at STAGE_INTRO across 15 stages including Singularity.
- Status: **done 4de79bb** (2026-11-20). Run: `stage_cycle_run.py` (diagnostics skill), 1920x1080, vsync 120 Hz, screen awake, 16-17 stage
  intros in 180 s (Singularity x2-3, Twin Moons x2, every pool level). Data: `tools/out/wk/WK-101_before.json` / `WK-101_after.json`.
  - Root cause: not the build itself. `GravitySource._ready` cold-loaded moon.png / black_hole.png (~45 ms) on every Singularity / Twin
    Moons stage that followed another theme. Islands Void also re-ran a per-pixel feather of the hills every load (18 ms). Both are now
    session-cached. On top of that, BRAWL builds the next level off-tree in SCOREBOARD (1.6-6.5 ms, one tick at 0.25 s), and the
    STAGE_INTRO tick only swaps it in (load part 0.9-1.6 ms).
  - Before -> after: STAGE_INTRO max frame 86.5 -> 15.5 ms; >33 ms 4 -> 0; >25 ms 6 -> 0. Worst `load_ms` 74 -> 1.6.
    COMBAT max 37.3 -> 18.0 ms; ticks with phys >9 ms 20 -> 2.
  - CD7 64 ms combat hitch: not reproduced in 2 x 180 s. The measured combat cost was a cold powerup-icon decode in the bubble-spawn tick
    (11-14 ms, ~3.5 s into most stages). Icons are now kept for the session. First-KO shader use showed no frame > 25 ms. The single 37 ms
    before-run frame (Wrecking Yard, 1.06 s into COMBAT, draw 18.8 ms) is not attributed.
  - Left: SCOREBOARD entry tick, see WK-213.

### [x] WK-213 [P3][S] SCOREBOARD entry tick costs ~17 ms (ScoreScreen.present row duplicates) — ba14df4
- Area: perf / UI · Owner: gameplay-programmer (+ ui-ux-designer sign-off) · Source: WK-101 measurement 2026-11-20
- Evidence: every SCOREBOARD entry frame is 30-38 ms (phys ~17 ms; 16-17 per 180 s run, 3-4 over 33 ms). `ScoreScreen.present()` measured
  15-16 ms: `_build_row` duplicates the template row at 2.3-2.9 ms each x 4, plus kill chips. Pre-existing; WK-101 did not change it.
- Impact: low. A single frame on the cut from the KO freeze to the tally, which nobody sees. It would matter on a slower couch PC.
- Do: build the 4 rows (+ kill-chip pool) once and refill them on present(), or spread the build over the first 2-3 frames.
- Accept: `stage_cycle_run.py` 180 s: 0 SCOREBOARD frames over 25 ms; rendered tally unchanged (screenshot).
- Status: **done ba14df4** (2026-11-21). Rows (4) + kill chips (8) are pooled: built hidden one per frame after the screen enters
  the tree, refilled by present(). 180 s stage cycle (1080p, 120 Hz, 18 SCOREBOARD entries, port 9102): entry frame 34.1-43.8 ms
  (phys 18-27) -> 13.1-16.3 ms (phys 2.6-4.6); SCOREBOARD frames > 25 ms 20 -> 0; whole run max 43.8 -> 24.1 ms. Stills before/after
  (stage 1, a stage-2 refill, "+N MORE" + SELF-KO chips, a refill out of those) match. Data: `tools/out/wk/WK-213_data/`.
  ui-ux sign-off not requested: the tally is pixel-for-pixel the same layout, only the node lifetime changed.

### [ ] WK-102 [P3][S] Perf hygiene: static `_warn_once`, diagnostics skill frame_time note, golden draw-call count
- Area: tooling · Owner: gameplay-programmer (tooling) · Source: performance-analyst docs/audit/2026-11-14_perf_wk91.md recs 5 + 6
- Evidence: `_warn_once` is per renderer instance, so every stage load prints the missing-tuft / missing-flower `push_warning` with a full
  backtrace (17x in one session). The diagnostics skill §2 says `frame_time` is the last frame's process time; Godot actually reports the
  max over ~1 s including the render/swap wait (it read 511 ms on 35 ms frames). The golden draw-call count is still 28; current arenas
  draw ~75-80.
- Impact: not player-facing. Log noise hides real errors in QA stderr; the wrong `frame_time` reading misled the WK-91 hunt.
- Accept: a 15-stage run prints each missing-decal warning at most once; skill §2 corrected; golden updated to the measured value.
- Status: open

### [x] WK-144 [P3][S] "QUIT TO MENU" lands on mode select (lobby cleared), not the title (UX4-13; R-26 label/destination) — 2e406dc
- Area: menus · Owner: ui-ux-designer (+ gameplay-programmer) · Source: ui-ux-designer UX4-13 2026-11-15; open since WK-CD1's R-26 note on WK-42
- Evidence: Pause (`tools/out/ux/UX4_59`), Victory and Trials end (`UX4_86`) all land on the title; a returning group pays PLAY + mode + re-join.
- Do: land on mode select with the lobby cleared (CC-4.7 for a quit). Fallback: rename to QUIT TO TITLE. Prefer the first.
- Files: `PauseMenu.gd` (l.250/255 `change_scene_to_file(ShellRoot)`), `VictoryScreen.gd`, `SportsVictory.gd`, `ShellRoot.gd` (entry screen arg).
- Deps: after WK-33 / WK-28b (`PauseMenu.gd`) and WK-139 (victory files), or staged hunks.
- Accept (rendered): QUIT TO MENU from pause and from all three end screens shows mode select with an empty lobby next entry; title QUIT path unchanged.
- Status: **done 2e406dc** (WK-CD4 re-checked). Corrected at re-rank #9; superseded note: open

### [x] WK-145 [P3][S] Lobby nits: FLAIR caption, RULES-owner chip placement, unlock-card icon (UX4-18 + UX4-19 + UX4-26) — a1904ba
- Area: menus · Owner: ui-ux-designer · Source: ui-ux-designer UX4 2026-11-15
- Evidence: "★ NONE" / "★ PEAK MENACE" reads as a rating, no label (`tools/out/ux/UX4_19`); the "P3 HAS THE RULES" chip covers the presser's
  READY! stamp (`UX4_26`); the WK-52 unlock card's icon is a generic star in a disc (`UX4_88`).
- Do: small "FLAIR" caption (or the flair's own swatch instead of the star); anchor the RULES chip below the name bar; unlock card shows the flair
  swatch (or a tiny goat wearing it).
- Files: `LobbySlot.gd/.tscn`, `HerdLobby.gd` (unlock card).
- Accept (rendered): the three frames re-shot with the fixes; ui-ux Ship.
- Status: **done a1904ba**. Corrected at re-rank #9; superseded note: open. Lane L after WK-138 (same files).

### [x] WK-146 [P3][S] Ghost / sudden-death HUD collisions: SHH badge over card names, edge-clamped ghost tag on a HUD card (UX4-23) — 225c9a5
- Area: HUD | brawl (ghosts) · Owner: ui-ux-designer (+ gameplay-programmer) · Source: ui-ux-designer UX4-23 2026-11-15
- Evidence: `tools/out/ux/UX4_56`: the "SHH" ghost badge sits over the P2 / PUFF names on the HUD cards; a ghost's edge-clamped P2 tag lands on
  top of the P3 HUD card.
- Do: move the badge off the name line; clamp in-world tags out of the HUD-card rects (same rule as the pips).
- Files: `GhostCardBadge.tscn` / `PlayerCard.gd`, `PlayerPip.gd` (clamp). WK-99/WK-31 also wait on `PlayerCard.gd`: one HUD pass when the fuel
  economy settles.
- Accept (rendered): ghost stage with 2 ghosts near the corners: no badge over a name, no tag over a card.
- Status: **done 225c9a5** (WK-CD4: UX4-23 fixed). Corrected at re-rank #9; superseded note: open

### [x] WK-147 [P3][S] Trials HUD: one goal surface, not two; off-screen bubble avoids the P1 pip (UX4-24) — 225c9a5
- Area: trials | HUD · Owner: ui-ux-designer · Source: ui-ux-designer UX4-24 2026-11-15
- Evidence: `tools/out/ux/UX4_80`, `UX4_81`: top panel "HOLD A / SPACE — FLY UP TO THE RING" and gold chip "FLY INTO THE GOLD RING" say the same
  thing; P3's off-screen bubble overlaps P1's pip next to the P1 card.
- Do: the top panel keeps the hint; the chip goes once the panel is up. Bubbles avoid pips/cards.
- Files: `TrialsHUD.gd/.tscn`, `EdgeIndicators.gd`. After WK-139 (`TrialsHUD.gd` visibility hunk) or staged hunks.
- Accept (rendered): a Flight School course frame shows one instruction; a 3P off-screen frame shows no bubble over a pip.
- Status: **done 225c9a5**. Corrected at re-rank #9; superseded note: open

### [x] WK-148 [P3][S] First frame of a sports match: hold a wipe until the court camera settles (UX4-27) — b8be06d
- Area: sports | camera · Owner: gameplay-programmer (+ ui-ux-designer) · Source: ui-ux-designer UX4-27 2026-11-15
- Evidence: `tools/out/ux/UX4_65` frame 0: zoomed camera with no court frame before the court snaps in.
- Do: cover the first frames with the existing transition wipe until the camera reports settled. **Camera is owner-pain territory**
  (`docs/feedback/owner_2026-07-10_camera_rules.md`): do not change camera framing or zoom rules here; only hide the pre-settle frames.
- Files: the shell/stage transition layer (not the camera script); `SportsMode.gd` only if the settle signal must come from there (after WK-135).
- Accept (rendered): a 10-frame burst from court confirm shows wipe -> settled court, no zoomed frame; WK-93 recording of one kickoff, looked at.
- Status: **done b8be06d** (superseded by WK-148b 95d4723). Corrected at re-rank #9; superseded note: open (unverified beyond one burst; re-shoot once before building)

### [x] WK-37f [P3][S] Ghosts never hide behind terrain (CD3-08) — 1f5b64d
- Area: brawl (ghosts) · Owner: gameplay-programmer (+ art-director glance) · Source: creative-director WK-CD3 CD3-08
- Evidence: `tools/out/cd3/m1/03_ghost1_s1.png`: the P2 ghost is parked under the main floor; the platform art hides its body and only its
  tag peeks out below. CD3's driver steered it there, but a real player will too.
- Do: draw ghosts above terrain (z-order), or push them out of solid geometry the way the bot-ghost spacing does.
- Files: `GhostGoat.gd` / `GhostDirector.gd` (lane G).
- Accept: a ghost steered into a platform renders on top (or is pushed clear) in a rendered screenshot; ghost spacing and tags unchanged.
- Status: done 1f5b64d (0 of 732 recorded ghost frames overlap terrain, was 11-16 %).

### [x] WK-66c [P3][S] Dropshot net: taller-tape re-art (contingency) — 334b45f
- Also from WK-66b: Trials solved glow barely visible (raise `trials_goal_glow_pad` to several hundred); background parallax
  fences show through the gold-goal mesh (pocket shade 0.16 too light); Ball Cannon goal starts off-screen (camera).
- Source: WK-66a F5 blind read: best guess "volleyball net" but "reads more like a lattice pole at 480 px; I got net from the setting".
  Only do it if WK-CD3 or a later cold read calls it a pole/tower: re-art D1 frame with a ~26 wpx tape (brief §3), or raise
  `net_tape_scale` to 1.6 first. Also capture one WK-27 colourway frame for test 7.
- Status: done 334b45f (Trials gold-goal glow pad + pocket shade 0.45 + test-7 colourway capture). The Dropshot taller-tape re-art stays a contingency: WK-CD4 judges the net.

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

## Done (recent)
- WK-01 Start/Esc/P pause, B never pauses, owner gating, no leak on resume — 933a77a (QA 8/8)
- WK-02 4-fighter cap, HUD hides unused cards — 933a77a
- WK-03 InputRouter autoload + QA device hooks — 1191757
- WK-04 one device per human (0 cross-moves) — 1191757
- WK-05/06 Herd Lobby join/pick/ready, routed; old CharacterSelect deleted — fe2a99c
- WK-08 goat colour everywhere — 4e7caf6 · WK-10 P# pips, CPU tags (closes L11) — 4e7caf6
- WK-81 lobby review must-fixes F1-F8 + GO blocked while RULES open (closes L1, L13) — f1a9fdd
- WK-07 RULES panel flip, per-mode rule memory, lobby persistence, CHANGE SETUP in Pause — f1a9fdd (beyond spec: lobby
  persistence across round trips and per-mode rules memory shipped in the same slice)
- WK-22 KO blast art, 4 tintable layers — 5a999db
- WK-09 pause finish · WK-11 end-screen input gate · WK-80 QA nits — 5926f10 (all three re-checked rendered in WK-CD1)
- WK-12 painted backdrop on every brawl arena — 4ba5d88
- WK-CD1 creative-director cold playthrough — done, doc docs/audit/2026-11-14_cd1_playthrough.md (owner's two complaints verified fixed; no regressions)
- WK-23 screen-edge KO blast · WK-24 attacker-colour hits · WK-82 lobby hold-B fix · WK-86 per-stage powerup spawners — 4d5d356
- WK-17 bundled OFL fonts (Lilita One + Fredoka), no dark-on-dark outlines on small text — 5672f04 (follow-ups WK-92)
- WK-21 adaptive score hold + WK-41 one overlay at a time — 43b6abc (budget 4.78 / 6.18 s with the screen on, perf_wk91 audit)
- WK-91 perf "16-30 FPS" closed as environment (display-off Modern Standby), 119.6 fps at 1080p; texture cache fix — da8337b
- WK-93 match recorder · WK-94 smooth bot aim · WK-96 pendulums smash + real swing · WK-97 black hole behind players — 9a2ee3f
- WK-15 every-mode legend + rule line · WK-88 one name per fighter · WK-92 font follow-ups · WK-36 off-screen bubbles · WK-27 sports
  team lobby (re-verified in play by WK-98) — a4955e7
- WK-95 OWNER RULING: steerable normal flight, super = attack, bots fly to travel (M1-M9 pass) — 4135884 (follow-ups WK-95e)
- WK-98 sports deep-dive (verdict FIX; SP-01..22 triaged into WK-104..120, WK-66a and merges) — 32c5eb7
- WK-87 Trials panel avoids the goal (re-verified by WK-CD2) · WK-100 display-off warnings — 843c6c2
- WK-104 ball frozen until GO + fair toss ((b) kickoff Accept unmet, moved to WK-108 b2) · WK-105 sports sounds + hit reaction · WK-106 scorer
  / OWN GOAL / assist banner — 5f34080
- WK-95e bot regressions fixed + HOT rule ON (director ruling; traversal supers 9.8 %) — a362ad4
- WK-121 master limiter (≤ −1 dBFS) + sports hole-fall sand puff + Dropshot tile sounds — a1ada05
- WK-107 LONG HAUL re-cut to 3200x1800, both goals on screen — 834ecda
- WK-CD2 creative-director cold playthrough #2 (verdict FIX, much closer; flight SHIP; CD2-01..06 triaged) — aa78b3e
- WK-18 28 px floor for every player-facing text + lobby L6 medallions — 2aa8f87
- WK-20a who-wins measurement — 2721c7c; rulings — fecb4a9 (self-KO = Ra; WK-20b + WK-89 Won't do; new bot item WK-127)
- WK-20c self-KO costs 0 by default + SELF-KO -1 RULES toggle + OOPS! — 6f4f51b
- WK-123 Flight School lessons 2-3 need the super, 4-lane co-op, Refuel Ridge gap — 7fe4ce4 (follow-ups WK-123b, WK-128, WK-129)
- WK-108 sports bots route-around / track-back / keeper / cross — ee80867 (partial Accept; WK-108b, WK-131)
- WK-25 KO credit pop + ScoreScreen kill list — 2eef67e
- WK-124 sports goal -> GO restart 3.27 -> 2.67 s — 540f863
- WK-127 bots stop self-KOing (37.8 -> 17.8 %), median bot stage 8.4 -> 13.8 s — 25e2c86 (follow-up WK-127b)
- WK-111 sports victory screen: team celebration, per-player stats, MVP — b4eb885
- WK-37 ghost goats: spec 28ddce0, art 53389a8, build 1186bcf (follow-ups WK-37c, WK-53 bleat)
- WK-130 per-agent automation ports (parallel rendered games) — 1a91a55
- WK-122 sports courts painted edge-to-edge (CD3: letterbox gone on CENTER PITCH) — e3e11d5
- WK-34 panel kit A — 8051d4f · WK-35 panel kit B + WK-34 review fixes (CD3: navy panels gone from every screen it saw) — 9498e0f
- WK-132 bounce SFX voice-pool cap — 7764470
- WK-37c ghost follow-ups — ee46c22 · WK-37d ghost identity tags + islands_void lift — b76d36f · WK-37e ghost tags in the human style —
  6c0d612 (CD3 T15 felt pass: no FIX trigger)
- WK-128 relight bill ON, refund gates OFF pending WK-135 — 3e1a5b0 (CD3 §5: SHIP; near-empty fix WK-136)
- WK-66a sports nets: Rocketball goal cages + Dropshot net — 2bd049c (Dropshot net contingency WK-66c; Trials goals WK-66b)
- WK-53b living-goat taunt + WK-26 super-aim wind-up sound and target "!" — 4ca9472 (follow-ups WK-53c)
- WK-CD3 creative-director cold playthrough #3 (verdict FIX, close to SHIP; CD3-01..09 triaged at re-rank #7) — ee892a5
- WK-20d spec (Brawl pacing ladder R1-R6; R1 spawn variants ready, not yet in `levels/`) — 9c05fa1 (spec only; item stays open)
- WK-66b Trials gold goal cage (blind read "goal net") — 19d924a
- WK-13 mode select BRAWL focus + chips + equal heights · WK-42 Victory hides HUD, equal buttons, QUIT TO MENU copy — b2ac978 (UX4 re-checked)
- WK-14 one focus style · WK-40 BACK chip · WK-38 version stamp + automation server off unless `--gb-port` · WK-39 cursor hidden — ab11c61
  (UX4 re-checked)
- WK-120 sports 2V2 auto default · WK-125 confirming device auto-joins — bbe6996 (UX4 re-checked)
- WK-85a Trials sky drop under the meadow, no floating props — 2702dc0
- WK-117 sports words · WK-52 unlock banner card · WK-113 sports legend top-docked — 5a74fa8 (UX4: WK-52 card passes; WK-113 still over
  the court in live play -> WK-141)
- WK-85 tall-arena backdrop horizon + full-height themed bodies — 5ea164e
- WK-66c Trials gold-goal glow + pocket shade (Dropshot tape re-art stays contingency for WK-CD4) — 334b45f
- WK-29 device-aware glyphs, legend wraps to 2 rows — 9eb3c60 (UX4 re-checked; first-frame one-row flash -> WK-141)
- WK-137 Brawl-only callouts · WK-37f ghosts never rest in terrain (0 of 732 frames) — 1f5b64d
- WK-131 spec (KICKOFF GATES, A/B plan, SportsMode hooks) — f5709c7 (spec only; build open)
- UX4 front-end review (FIX, close to SHIP; UX4-01..27 triaged at re-rank #8) — c305199
- WK-33 CONTROLS screen · WK-139 end-screen kit · WK-140 cream quit dialog — 7cb2f9f (WK-CD4 re-checked the end screens)
- WK-28a lobby disconnect grace · WK-138 honest lobby prompts · WK-83 nudge + safe area — 6e57111 (WK-138 fixes 89aeb8e; lobby verdict e5f47e7)
- WK-143 RULES pills · WK-145 lobby nits · WK-149 horizontal safe area · WK-141 legend first frame — a1904ba
- WK-142 Trials celebration · WK-44 Options grid / shake / rumble · WK-144 quit lands on mode select — 2e406dc (WK-CD4 re-checked 142, 144)
- WK-119 sports team tags · WK-146 ghost HUD collisions · WK-147 Trials one goal surface — 225c9a5 (WK-CD4 re-checked 119, 146)
- WK-60 select copy · WK-60b preview panel — 614f456 (WK-CD4: the strongest screens in the flow)
- WK-150 tag avoidance · WK-148 first-frame cover — b8be06d · WK-148b sports camera start snap — 95d4723
- WK-151 WASD menu navigation — 5521929
- WK-28b in-match disconnect overlay + toasts — ece86c2 (ui-ux verdict pending -> WK-160)
- WK-136 near-empty re-light >= 0.105 s — d23d2a4 (feel judged at WK-CD5)
- WK-65 painted court cards + RANDOM crest + Dropshot card — art cc9036f, wiring e6d7483 (WK-CD4; follow-up WK-65b)
- WK-135 phases 1-2 (bumper kick floor; face classes, liveness valve, BR-135) — 8eec92e, 742c37d (phase 3 open)
- WK-20d ladder ruling (R2 adopted; R1/R3/R4 not) — e09d727 · WK-20e R2 spawn truce + Meadow Carousel soft-lock fix — 4282309 (WK-CD4:
  opening self-KOs 0, human self-KO 23 %)
- WK-131 KICKOFF GATES — 10c5c6a, opened at 3.5 s 3c35d59 (A/B 32.4 % -> 2.8 %, rally 10.4 s; ruling 941a12a; WK-CD4 0/18)
- WK-CD4 creative-director cold playthrough #4 (front end / sports / Trials SHIP; Brawl FIX; CD4-01..09 triaged at re-rank #9) — 469b93e
- WK-153 session arena decks + Islands Void sky drop — 361b6d2 · WK-154 padlock ring + WK-155 gate cues — 264646f (both re-checked in WK-CD5)
- WK-162 cloud bank — cb8d40d · WK-79 a/b/c audio — 3326134, eb22764, b6d0382 · WK-163 Stingers bus — 758e163 · WK-165 slam trim — 719cf00
- WK-108b K3 + K5 ON — 96875a6 (follow-ups WK-164) · WK-156..159 CD4 nits — 1da373f · WK-31 danger / stocks cards — b131ac6 (CD5: reads)
- WK-160 re-check (WK-19, WK-30 closed) — 27ead00 · WK-166 disconnect follow-ups — 54150be · WK-116 PRESSURE NETS ON +75 % — 14ff3f6
- WK-135 closed (phase 3: ball refuel ON, gates OFF) — 04c7442, 7005cf1, b1ca88b (gates retune -> WK-175) · WK-167 bots spend last fuel — dab9528
- WK-65b MINEFIELD card — 20ae38f · WK-20d closed on Phase A — 9684fc6 (watch -> WK-168)
- WK-CD5 creative-director cold playthrough #5 (SHIP on every mode played; CD5-01..07 triaged at re-rank #10) — 7d1732d
- WK-169c showdown polish (hush/stings/bell, gold card frames, golden tank art + umber stroke, CPU seek latch + reach guard, occupied-spawner claim, GOLD SURGE knob 0.0) — 83d92d9 · WK-175 A/B = SHIP WR (rendered checks owed) — audit committed
- WK-170 audio priority — 5555fa6 · WK-171/172 — 9f711f2 · WK-99/173/178 — fa785dc · WK-176 soak + WK-174/118 not reproduced — 30fdade ·
  WK-46/179 — 17ffa8d · WK-110 — 1d09784 · WK-181 — 4f5e429 · WK-180 — d89f7fc · WK-182 — bcaba08 (all re-checked or measured in WK-CD6)
- WK-169 closed on WK-CD6 (max wait 37 -> 25.6 s, 2/62 waits > 15 s) — ab0c1a3, 8fbcff8, 83d92d9 (residue WK-188..191)
- WK-183 sports per-player fuel arc + refuel ding — adbb6d6, b9d36a7, 1f35129 (ux Final SHIP 93cfdb2; follow-up WK-186)
- WK-175 WR: A/B SHIP e2cf8cc, rendered checks PASS 203d86d, CD6 feel FIX 1e8b41f (open: ship path WK-175c/d/e)
- WK-CD6 creative-director cold playthrough #6 (SHIP front end / Brawl / Dropshot / Trials; CD6-01..10 triaged at re-rank #11) — 1e8b41f
- WK-175c wall-refund feedback — fc4591c · WK-175d WR ON in Brawl — 2c06fb6 · WK-187 mash guard + WK-194 WINNER! plate — 2ad8b75, bd82551
  (CD7: WINNER! plate over a dimmed arena; REMATCH armed late) · WK-191-prep — f88027c · WK-190 accepted — 2044882 · WK-188 `[~]`
- 2026-11-20: WK-195 not a bug — 02a5fae · WK-66d Dropshot court paintings — 82a7f7d (CD7: all three courts read as their cards) ·
  WK-45 UI sounds — 71ad7fe (CD7: every UI event logged its own id; unheard) · WK-197 tip banner — 837a021 · WK-198 `[~]` -> WK-198b rope
  curtain — b5d7356 (CD7: reads as a net at play zoom) · WK-199/200 — 07dd25a · WK-189c golden-drop fair point — 49c427a · WK-191 SD
  showdown ON — 09bde97 · WK-196 sports kickoff blink floor — f3dbf9d · WK-66 closed on CD7's re-check (tiles crack)
- WK-CD7 creative-director cold playthrough #7 (SHIP on every mode, first real-GPU pass since the software window; CD7-01..11 triaged at re-rank #12) — f97899d
- 2026-11-20: WK-90 hit-stop — fc42639 · WK-101 stage-load spike — 4de79bb · WK-212 `.gdignore` — 6cb97c7 · WK-203/193 couch stays seated —
  4eac642 · WK-192 sports card adds up — ac6fe24 · WK-202 Trials panel — ce6b094 · WK-214 — 15661f3 · WK-215 — 597f74b · WK-48 sputter —
  a0834b8 · WK-204 "!" merge — 39194f5 (art Ship 7124d24). CD8 re-checked 192, 202, 203/193, 204, 214, 215 in play.
- 2026-11-21: WK-219 — 5e22bae · WK-216 — c683494 · WK-205 ruled — 731973b · WK-217 — 3c5f226 (CD8 re-checked) · WK-220 — 75f0fbc (jitter
  -> WK-223) · WK-198c — 0492146 · WK-221 — 2e31d2d (CD8 re-checked) · WK-201 `[~]` B2 OFF — 5a64eef, 46168f7 (-> WK-201c)
- WK-CD8 creative-director cold playthrough #8 (SHIP on every mode, no P0/P1; CD8-01..11 triaged at re-rank #13) — 4e931e6
- 2026-11-21: WK-225 lobby back-out — b2811a8 · WK-222 THE ASCENT opening — b3d397f · WK-224 crests — 38ea607 · WK-223 tag dwell — 9fa301a
  (ruled SHIP) · WK-228 CONTROLS copy — 7b6a25f (ux SHIP 6a5aade) · soak PASS — 1986bb7 · WK-229 — ee512d3 · WK-213 — ba14df4 · WK-227
  crusher lane — b0d836b, 4f14e7c (art SHIP a874050) · WK-175e WR in sports — 1917d1e (WK-184 won't-do) · WK-210 — 7c5d5a1 · WK-210b/210c —
  067cf41 · WK-226 golden gap-first — 9e58de1 · WK-211 — 99c468c · WK-208 ruled (a) — 6395654 · WK-123b merged into WK-210.
  CD9 re-checked 225, 222, 223, 224, 226 (near-one-goat case), 227, 228, 210/210b/210c, co-op pass-through, 211, 213/229 in play.
- WK-CD9 creative-director cold playthrough #9 (SHIP on every mode, no P0/P1; CD9-01..08 triaged at re-rank #14) — bc5e9a3
- 2026-11-21: WK-232 a 7cae6fc + ae5fc28, b c40255f + 70478cb + 8d49642 (AD Ship d8d09e9) · WK-234 7cae6fc + ae5fc28 · WK-234b 720cb83 ·
  WK-217b ce6b171 · WK-233a c573fcc (AD Ship 67ad379) · WK-235 6e31acf, 00e036d, eea780c, 114bb36 (AD 5823ab3) · WK-236 2bb5ff1 · WK-239
  1ec5346 + WK-240 4e7533a (AD Ship ea4e002) · WK-241a-f a3afe3a, e8a7d98, c9ed10a, c845fef..c007ef2, 3bdd9d8, eb391c7 (AD in-game Ship
  739e57d) · WK-241h bc846e1 · WK-243 ac14d06 · AUD-1 bf7a1de · AUD-2 a7e974a, 15e36c1 · AUD-3 e435b91, ba63b33 · AUD-4 e6e19f4 (-6 dB) ·
  AUD-6 e9f95a7 (+ WK-242) · WK-186 fe39b9c (-> WK-186b) · WK-231 3bef8d9, 5844779 · WK-164b c9a84fa. CD10 re-checked 232, 234, 234b, 217b,
  233a, 231 and the Herd 10 in play; every audio item is unheard (Needs a human #2).
- WK-CD10 creative-director cold playthrough #10 (SHIP on every mode, no P0/P1/P2; CD10-01..07 triaged at re-rank #15) — c80f2ec

## Deferred / Cut (this weekend) — every finding not covered by an item above
- **UX4-03's proposed redesign (arm hold-B on every press, act on release)** — NOT adopted (re-rank #8): it would re-open lobby review L8
  (a READY player holding B to change goat ejects everyone), fixed by WK-82 4d5d356 under a director decision. The real defect (the HOLD: EXIT
  prompt lies to seated players) is fixed by making the prompt true in WK-138.
- **UX4 "not assessed" list** — audio by ear (CC-9.1), CC-10.2 arming under mashing, in-match disconnect (WK-28b), held-direction repeat on
  title/mode/arena (WK-46), Dropshot screens, KB-R (WK-67), mouse. None is a pass; WK-CD4 or the next ux-review picks up 10.2 + Dropshot screens.
- **WK-126 (bot orbit loops)** — WON'T DO (re-rank #7, WK-CD3 §6): reads as a close dogfight at follow zoom, aim report clean. The
  ~1 s hover watch moved to WK-127b.
- **WK-133 / WK-134** — merged into WK-135 (its spec §7.6 closes both; acceptance in §9 A/B).
- **CD3-01 knockback 1.0x arm** — diagnostic only inside WK-20d: `dmg_launch_mult` is OWNER-RULED (DECISIONS 2026-07-19) and cannot ship
  in the owner's absence. If it alone hits the target, record it as an owner question.
- **R-07 (default 3 stocks / sudden-death squeeze)** — owner rulings: LIVES default 1, KILLS 10, no timer sudden-death. Mitigated by WK-20a/20b/21/37/56; LIVES stays selectable in RULES (WK-07).
- **R-05 (raise the minimum zoom)** — owner camera rules 2026-07-10. Mitigated by WK-10 (pip), WK-47 (rim), WK-36 (bubbles), WK-57/58 (cull arenas that force tiny zoom).
- **R-30 (soft ceiling / top bound)** — changes bounds/framing under owner camera rules; WK-36 magnifier instead.
- **R-31 (camera punch-in on super hit)** — owner camera rules; the rest of R-31 is WK-51.
- **R-18 (put BRAWL first in the row)** — owner set the ModeSelect order; default focus moves to BRAWL instead (WK-13).
- **R-19 (unlock all circuits in versus)** — owner ruling 2026-07-16 (`FREE_CIRCUITS = 3`, 4+ locked). Reopen only on owner reversal.
- **R-06 (in-combat KO tally / leader crown on cards)** — owner ruling 2026-07-16 (no persistent combat score). Transient credit pop = WK-25; damage/lives = WK-31.
- **D-17 / C-15 (6-8 player HUD + 2 more skins)** — capped at 4 fighters for the whole run (DECISIONS 2026-11-14 ruling b3; WK-02).
  The lobby has shipped, but the cap is a standing ruling, not a lobby dependency: needs 2 new skins (art) + compact HUD +
  ScoreScreen row sizing. Revisit only after the weekend run.
- **D-28 (warm-up pen behind the lobby)** — L, new system. WK-05..07 have shipped; WK-CD1 did not ask for it (lobby rated "the best
  screen in the game"), so it stays deferred.
- **WK-CD1 / WK-82 "a slotless device can still eject everyone"** — accepted risk by director decision 2026-11-14 (Smash convention);
  recorded under WK-82 so nobody re-files it as a bug.
- **WK-20b (Lv0 sting/hitstun gate)** — WON'T DO (WK-20a ruling 2, fecb4a9): the +25 % knockback's graze effects are outcome-neutral.
  The owner's array is untouched.
- **WK-89 (`round_stats` multi-life kills)** — WON'T DO (WK-20a ruling 3, fecb4a9): not reproduced; CD1 read it mid-stage.
- **WK-95f (Trials sweep under the new flight)** — merged into WK-128's §9 Trials sweep (re-rank #6). Reopen as its own S only if WK-128 ends `[~]`.
- **Lobby review L5 painted ribbon art (E.11)** — optional art generation; cut this weekend. The code-side banner polish is WK-84.
- **Lobby review builder deviations accepted by ui-ux** — READY stamp over the portrait (keep, -6°); interim re-pitched lobby
  sounds until WK-45. Not cuts, recorded so nobody re-opens them.
- **D-31 (new powerups)** — widening; after WK-49/71/72 make the existing 7 read.
- **D-04 (HYBRID scoring as default)** — needs owner reversal; recorded as a candidate only (option ships in WK-64).
- **D-29 (freeze sports widening)** — adopted as policy, no item.
- **R-28 (winner podium with 2nd-4th poses)** — nice-to-have, needs pose art; cut this weekend.
- **R-22 (Video / Language tabs)** — no localisation planned; fullscreen already exists; cut.
- **C-16 note to CD (blurbs promise traits)** — handled by the WK-32 decision.
- **WK-98 SP-21 reorder the mode cards (DROPSHOT before ROCKETBALL)** — the card ORDER is owner-set (WK-13, STATUS 2026-07-19 menu
  rework). Won't do unless the owner reverses; the FORMAT default and optional ribbon ship in WK-120.
- **WK-98 SP-04 lower the sports camera floor** — not forbidden by the owner camera rules (they set no zoom-out floor), but the
  geometry fix (WK-107) is preferred; the lower floor is WK-107's documented fallback only.
- **WK-CD2 CD2-05 (a 1080p `gbplay screenshot` stalls the game ~1.25 s)** — a tooling lesson, not a game item (director 2026-11-14).
  Recorded in this file's "Measurement validity" note; the director adds it to WEEKEND_LESSONS beside the existing `save_png` ~900 ms
  note. The optional `gbplay screenshot --half` flag is not filed; file it only if a QA pass is blocked by the stall.
- **CD4-09 (sports own goals 13/46)** — watch, no item (re-rank #9): 1 was a CPU's; most came from the 8-direction keyboard seat and the driver.
  The threshold (> 25 % overall at WK-CD5 or in WK-108b's batch) is recorded in WK-108b.
- **CD4 interstitial 4.8 s/stage (~32 % of a Brawl at the median stage)** — no item. The score screen is owner-ruled (2026-07-16), and WK-21/41
  already set the budget. A longer living fight (WK-20d R5/R6) is the lever, not a shorter interstitial.
- **CD4 "Brawl: Duck Game-short rounds with a TowerFall-length score card"** — covered by WK-153 (variety) + WK-20d (stage length). Re-judged at
  WK-CD5.
- **CD5-03 (gate-drop goals 2/19 within 4 s of GO)** — watch, no item (re-rank #10): probably noise (n = 19, one match, the attacking pad
  seats). Logged in WK-164's batch; act above 10 %. WK-109's unexplained THE BOX gate-drop goals join the same watch.
- **CD5 opening self-KOs 2/21 (CD4 0)** — watch, no item: small n, both just after the 1.3 s truce. Logged in WK-169b.
- **CD5-01 lever "LIVES 2 default when 3+ humans"** — not a loop arm: LIVES default 1 is owner-ruled (2026-07-03). Listed under "Needs a
  human" #5 as an owner question.
- **CD5 "Dark mix" (centroid 893 Hz)** — the measurable part is WK-170; "is it actually dull" needs ears ("Needs a human" #2).
- **WK-135 p3 follow-up 5 (human rally median 7.2-7.9 s with ON arms)** — answered by WK-109's A0 re-check (CENTER 8.85 s, in band). Closed.
- **CD6-07 (Dropshot median rally 18.5 s, CD2 14.5 s; one match)** — watch, no item (re-rank #11): logged in WK-164's batch; act above a
  20 s median. Pressure nets are a Rocketball rule; any Dropshot equivalent would be a new rule (scope-check first).
- **CD6 audio ceiling clusters (7 at >= -2 dBFS in 76 s, CD5 2; no clipping, TP -1.7)** — watch in WK-45's re-measure, no item.
- **CD6 "CPU L2 won match 1 10-8 again"** — fine against newcomer drivers; no item.
- **CD6 showdown dim "barely visible on meadow skies"** — harmless (CD6: ghosts and golden bubble both distinct); no item.
- **WK-161b (Singularity chase routing)** — `[~]` after two failed rounds (re-rank #11); switch OFF. Leftover is WK-161c (P3, design call first).
- **CD7 spectator gap (dead share 10-40 % per seat, median wait 5.2 s, max 14.1 s)** — no item: accepted by WK-190's ruling; CD7 "nothing new".
- **CD7 FLIGHT SCHOOL courses 6-9 difficulty for real hands** — not judged (the CD teleported); "Needs a human" #3, no item.
- **CD5-03 gate-drop watch** — promoted to WK-201 (re-rank #12). **CD6-07 rally drift** — closed for now (CD7 13.6 s).
- **CD10 nit: a dead goat's ghost can float over the bottom HUD cards** (`WK-CD10_24_dry_0.png`: GRIT's ghost + P3 tag on CHIVO's card
  corner) — harmless (CD10), no item.

## Coverage index (source -> item)
C-01 01 · C-02 01 (usage in 05-07) · C-03 05,06 · C-04 05,06,04 · C-05 03,04 · C-06 01,09,11 · C-07 28 · C-08 08 · C-09 10 ·
C-10 19,44 · C-11 29,30 · C-12 15,33 · C-13 14 · C-14 11 · C-15 02 (+Deferred) · C-16 27,32 · C-17 06,07 · C-18 09 · C-19 01 ·
C-20 09,33 · C-21 05,46 · C-22 45 · C-23 29 · C-24 40 · C-25 07 · C-26 39 · C-27 18 · C-28 38 · C-29 07 · C-30 44 · C-31 27 ·
C-32 17 · C-33 67 · C-34 05 · C-35 13 · C-36 68
R-01 01 · R-02 05,06,04 · R-03 02 · R-04 08,47 · R-05 10,47 (+Deferred) · R-06 25,31 (+Deferred) · R-07 20,21,37,56 (+Deferred) ·
R-08 12 · R-09 09 · R-10 17,18 · R-11 34,35 · R-12 16 -> 106 · R-13 07 · R-14 27,32 · R-15 65,66 · R-16 07 · R-17 10 · R-18 13 (+Deferred) ·
R-19 Deferred · R-20 60,61 · R-21 14 · R-22 34,44 (+Deferred) · R-23 29 · R-24 05,06,52 · R-25 18,52 · R-26 07 · R-27 41,25,59 ·
R-28 42 (+Deferred) · R-29 43 · R-30 36 (+Deferred) · R-31 23,51 (+Deferred) · R-32 19,28,44 · R-33 79
D-01 22,23 · D-02 24,25 · D-03 08 · D-04 15,64 (+Deferred) · D-05 36 · D-06 24 · D-07 26 · D-08 37 · D-09 21,11 · D-10 32 ·
D-11 62,63 · D-12 73 · D-13 15,54 · D-14 55 · D-15 53 · D-16 57,58,59 · D-17 02 (+Deferred) · D-18 20a,20b · D-19 48 · D-20 49,71,72 ·
D-21 74 · D-22 70 · D-23 56 · D-24 75 · D-25 50,54,78 · D-26 76,72 · D-27 77 · D-28 05 (+Deferred) · D-29 13 · D-30 69 · D-31 Deferred
(D-18 is now 20a,20b; D-08 is 37a,37b; D-10 is 32a,32b when pulled)
Lobby review (2026-11-14_lobby_review.md): F1-F8 81 (done) · L1 07/81 (done) · L2 27 · L3 28 · L4 45 (+53 bleat) · L5 84 (+Deferred art) ·
L6 18 · L7 83 · L8 82 · L9 83 · L10 17 · L11 10 (done) · L12 29 · L13 81 (done)
WK-CD1 (2026-11-14_cd1_playthrough.md): CD1-01 86 · CD1-02 20a (scope expansion), 20c, 25 · CD1-03 87 (+35) · CD1-04 88 (+42, 76) ·
CD1-05 17 (+18) · CD1-06 89 (repro inside 20a) · re-judged: 82 (accepted risk), 21 + 41 (budget, 41 raised to P1), 37, 31, 85, 43, 23, 42 (R-26 label)
Owner check-in (owner_2026-11-14_checkin.md): ask 1 93 · ask 2 94 · ask 3 95 (a-d; spec §6.4 -> 99) · ask 4 + pendulum-motion follow-up 96 ·
ask 5 97 · ask 6 98 (+ raised 27, 16; 65/66/35 re-judged by 98) · "record lessons" -> docs/WEEKEND_LESSONS.md (no item)
Perf audit (2026-11-14_perf_wk91.md): rec 1(a)(b) 100 · rec 1(c) owner machine setup, BLOCKED (owner), no item · rec 2 90 (re-measure note) ·
rec 3 retired WK-21 option A (notes on 21, 91) · rec 4 101 · recs 5 + 6 102 · rec 7 no renderer change (no item)
WK-98 sports deep-dive (2026-11-14_sports_deepdive.md): SP-01 105 · SP-02 104(a) · SP-03 106 (supersedes 16) · SP-04 107 · SP-05 104(b) ·
SP-06 108 · SP-07 109 · SP-08 110 · SP-09 111 · SP-10 112 · SP-11 113 · SP-12 114 (gates), 115 (new courts), 116 (LONG HAUL bumpers lever) ·
SP-13 66a (split from 66, raised P1) · SP-14 99 (extended to sports) · SP-15 116 · SP-16 117 (+43 footer) · SP-17 65 · SP-18 35 · SP-19 118 ·
SP-20 119 · SP-21 120 (+Deferred: card reorder) · SP-22 113 · §2 PROTECT list + §6 post-WK-95 re-checks -> SPORTS section header ·
§4 keep/raise: 16 -> 106, 27 verified done, 35 kept P1, 65 kept P2, 66 nets raised (66a), 99 extended, 86 kept closed
WK-CD2 (2026-11-14_cd2_playthrough.md): CD2-01 123 · CD2-02 123 (+43 note) · CD2-03 108 (b2; reopens 104(b)) · CD2-04 125 · CD2-05 Deferred
(tooling lesson) · CD2-06 35 · §2 Q5 bot loops 126 (unverified) · §1 pendulum chain-on-cloud 103 · soft regressions: restart 3.27 s 124,
Dropshot rally 14.5 s 116 (watch) · re-judged: 20a (CPU share, stage length, first-death time), 21/41 (budget met; stage length is the fix),
23 (delivered), 25 (still wanted), 37 (48 % dead frames), 85, 86, 87, 88, 42, 13, 120, 95/95e(e) (flight SHIP), 95f (d) -> 123 · §5 gaps:
1 -> 20a/20c/20b/37, 2 -> 123/54/78, 3 -> 108/124/111/109/110, 4 -> 34/35/85/66/66a/122, 5 -> 18/31/25/26/47
Producer-filed without a source doc: WK-121 (retroactive entry for a1ada05) · WK-130 (retroactive entry for 1a91a55)
WK-20a results (2026-11-14_wk20a_results.md) + rulings fecb4a9: self-KO Ra -> 20c (done) · knockback side effects -> 20b Won't do ·
round_stats -> 89 Won't do · bot self-KO / early deaths -> 127 (done) -> 127b
WK-CD3 (2026-11-15_cd3_playthrough.md): CD3-01 20d (+ 20e build) · CD3-02 131 (GO) · CD3-03 108b (Accept addition) · CD3-04 (a) 136,
(b) 99 · CD3-05 131 (rally re-measure; LONG HAUL sample 116) · CD3-06 85a (split from 85) · CD3-07 52 · CD3-08 37f · CD3-09 117 (copy),
65 (cards) · re-judged: 126 Won't do, 123b (unverified co-op), 116 (Dropshot watch cleared), 13, 42, 37 T15 (no FIX), 128 §9 G (SHIP),
nets not judged (snapshot predates 66a -> 66c to CD4)
UX4 front-end review (2026-11-15_ux4_frontend.md, triaged re-rank #8): UX4-01 33 (+44 Options half) · UX4-02 28 (split 28a/28b) ·
UX4-03 138 (prompt) + Deferred (redesign) · UX4-04 83 (widened to MenuScreen) · UX4-05 138 · UX4-06 139 · UX4-07 139 · UX4-08 142 ·
UX4-09 119 (raised P2) + 47 (team rim) · UX4-10 141 (fix to 113) · UX4-11 141 · UX4-12 60 (prompt/copy), 60b (layout, new split), 65 (art +
RANDOM card) · UX4-13 144 · UX4-14 140 · UX4-15 45 · UX4-16 44 · UX4-17 138 · UX4-18 145 · UX4-19 145 · UX4-20 143 · UX4-21 139 (rider) ·
UX4-23 146 · UX4-24 147 · UX4-25 60, 60b · UX4-26 145 · UX4-27 148 · (UX4-22 not used by the audit) · re-checked done: 13, 14, 29, 39, 40,
42, 52, 120, 125 · not assessed -> Deferred note
Specs since re-rank #7: WK-20d 9c05fa1 (ladder; flagged L-sized, treated as R1 now + R2-R4 after WK-135) · WK-131 f5709c7 (re-sized S -> M, split a/b)
Builder follow-ups since re-rank #6: WK-66a -> 66b, 66c · WK-53b/WK-26 -> 53c · WK-128 -> 135 (spec; absorbs 133, 134, 128b)
Builder follow-ups since re-rank #5: WK-123 -> 123b, 128 (+ 95f merged in), 129 · WK-108 -> 108b (bots), 131 (kickoff rule, CD2-03 carry-over) ·
WK-107 -> 122 · WK-127 -> 127b · WK-37b -> 37c, 53 (raised P1) · WK-130 -> 38 re-scope note
WK-CD4 (2026-11-15_cd4_playthrough.md, triaged re-rank #9): CD4-01 153 · CD4-02 153 · CD4-03 20d (R5/R6; P1 -> P2) · CD4-04 154 (raised
P1) · CD4-05 155 · CD4-06 156 · CD4-07 (a)(d) 157, (b)(c)(e) 158 · CD4-08 159 · CD4-09 Deferred (watch, in 108b) · closing note (audio) 79
(raised P2, split 79a/79b) · re-confirmed: 131, 20e, 37f, 13, 42/139, 60/65, 144, 142, 119/150, 146 · not judged -> WK-CD5
WK-131 A/B (2026-11-15_wk131_ab.md): verdict -> 131 (3.5 s, 3c35d59) · QA-131-2 supporter home -> 108b · WK-116 sample -> 116 (rule step) ·
owed merged-build re-run + 1v1 -> 135 phase 3 Accept
WK-20d R1-R4 (2026-11-15_wk20d_r1.md, ruling e09d727): R2 -> 20e (done) · R1/R3/R4 not adopted · protocol fixes (T1/G2 re-base) -> 20d
re-rank #9 note · Meadow Carousel soft-lock -> 20e (done)
Producer-filed (re-rank #9): WK-160 QA re-check sweep (19, 30, 28b) · WK-CD5
WK-CD5 (2026-11-16_cd5_playthrough.md, triaged re-rank #10): CD5-01 169 (+ 56 merged, 168 duel bullet) · CD5-02 170 (WK-79 closed) ·
  CD5-03 Deferred (watch in 164) · CD5-04 171 · CD5-05 172 · CD5-06 173 · CD5-07 174 (+118 paired) · watch: opening self-KOs -> 169b ·
  closing note (hands / ears / frame pacing) -> "Needs a human" · re-confirmed: 153, 154, 155, 156, 157, 116, 31, 108b
A/B follow-ups (re-rank #10): WK-135 p3 (2026-11-16_wk135_p3_ab.md) 1-3 -> 175, 4 -> 167 (done), 5 Deferred (answered) · WK-109 A/B ->
  109 re-scoped (design) + 164 (THE BOX recording) · WK-161 A/B -> 161b · WK-20d Phase A -> 168, 169 · producer-filed: 176 soak, CD6
WK-CD6 (2026-11-16_cd6_playthrough.md, triaged re-rank #11): CD6-01 188 (dedupes the DECISIONS 83d92d9 TG-lane GOLD SURGE batch) · CD6-02
  189 · CD6-03 190 · CD6-04 191 · CD6-05 187 (follow-up to WK-11) · CD6-06 66d (split from 66; merges R-15 / SP-12 / CD2 gap #4) · CD6-07
  Deferred (watch in 164) · CD6-08 192 · CD6-09 193 (vs WK-144: partial reversal, ui-ux call) · CD6-10 194 · WK-175 feel FIX 1 175c, FIX 2
  175e · closing note -> "Needs a human" · re-confirmed: 169 (closed), 170, 171, 173, 174, 158, 159, 110, 181, 46
Reports since re-rank #10: WK-183 ux Final (93cfdb2) -> 183 done, ball-vs-tag -> 186 · WK-161b tune (b8c9d85) -> 161 `[~]`,
  161c · WK-175 rendered (203d86d) F1 183, F2 184, F3 185
WK-CD7 (2026-11-20_cd7_playthrough.md, triaged re-rank #12): CD7-01 201 (+ CD5-03 watch; own-goal half -> 164) · CD7-02 202 · CD7-03 203
  (+ 193 bundled) · CD7-04 204 · CD7-05 205 · CD7-06 206 (+ WK-189c G2) · CD7-07 207 · CD7-08 208 · CD7-09 209 (unverified) · CD7-10 210 ·
  CD7-11 211 · 64 ms hitch -> 101 · still open: CD6-08 192 (P2), CD6-09 193 (P2) · re-confirmed: 66d, 194, 66 (closed), CD6-07 · not judged ->
  CD8: 189c, 191, 196 · producer-found: 212 (tools/out .gdignore)
WK-CD8 (2026-11-21_cd8_playthrough.md, triaged re-rank #13): CD8-01 222 · CD8-02 223 (WK-220 jitter) · CD8-03 224 (in flight) · CD8-04 225
  (+ CD8-10 lobby chip) · CD8-05 -> 201c (raised P2) · CD8-06 -> 206 · CD8-07 226 (WK-189 follow-up) · CD8-08 -> 206 · CD8-09 227 (raised P2) ·
  CD8-10 228 · CD8-11 -> 210 (raised P2) · watches closed: 196 pulse (no change), 204 throb (keep 0.10), 191 SD showdown (keep ON) ·
  re-confirmed fixed: 202, 203/193, 192, 204, 214, 215, 217, 221, CD6-05 (187) · CD7-09 / 209 not reproduced 5/5 (exact path not re-run)
WK-CD9 (2026-11-21_cd9_playthrough.md, triaged re-rank #14): CD9-01 232 (P2; 228 notes A + B) · CD9-02 -> 206 · CD9-03 -> 226b · CD9-04 ->
  175 (watch + no-batch analysis) · CD9-05 -> 186 / 223b (watch; 223b not pulled) · CD9-06 233 · CD9-07 217b · CD9-08 234 · watches closed:
  223 tags (not jumpy), 191 SD showdown (keep ON), 227 heat mix (no change), 201c FREE 0/17 (201c P2 -> P3) · re-confirmed fixed: 225, 222,
  223, 224, 226 (near-one-goat), 227, 228, 210/210b/210c, 211, 213, 229, co-op pass-through (123b merged into 210)
WK-CD10 (2026-11-21_cd10_playthrough.md, triaged re-rank #15): CD10-01 244 (P2, owner intent) · CD10-02 186b · CD10-03 -> 206 · CD10-04 ->
  226b · CD10-05 -> 175 (watch; T1 pooled, not triggered) · CD10-06 -> 206 · CD10-07 -> AUD-6 sunset · ghost-over-HUD nit -> Deferred ·
  watches closed: 232 SKY LADDER, 231 OPEN! (no 231b), 233a courts, HIGH WIRE top ring-outs, 217b, 201c FREE 0/19, new-cast reads (no art
  item), crusher lane, Trials camera FS6-9 · re-confirmed fixed: 232, 234, 234b, 217b, 233a, 241 (Herd 10 in Brawl / Trials)

### [x] WK-137 [P2][S] Trials fall triggers the Brawl "FIRST BLOOD!" announcer — 1f5b64d
- Source: WK-85a builder (2P lesson 4, goat teleported into a gap -> "FIRST BLOOD!"). May be an artefact of the teleport; check a
  real fall in 2P Flight School. Brawl callouts (FIRST BLOOD / TWO LEFT) should never fire in Trials or sports.

### [x] WK-149 [P3][S] Horizontal TV safe area for corner chips — a1904ba
- Source: lobby ui-ux verdict (docs/audit/2026-11-15_ux_lobby_verdict.md). Corner chips (BACK chip, mode chip) sit at x ~50 / ~1870;
  clamp to x >= 96 and <= 1824 in `MenuScreen._fit_safe_area` (~8 lines; per-chip clamp, the vertical fit moves the whole band).

### [x] WK-150 [P3][S] Sports tags overlap when goats bunch (tags never avoid each other) — b8be06d
- Source: WK-119 recording (`tools/out/wk/WK-119_rec_frames.png`, frame 148 ZIGGY over POGO). Four persistent, wider sports tags make
  overlaps more frequent; add mutual avoidance like WK-37e ghost tags (PlayerPips.gd).

### [x] WK-151 [P2][S] WASD doesn't move menu focus (ui_* bound to arrows / D-pad / stick only) — CC-2.1 — 5521929
- Source: WK-60 builder. Every screen using Godot focus navigation ignores WASD for keyboard players. Add W/A/S/D to ui_up/left/down/
  right in the action map (check gameplay WASD doesn't double-fire in menus via InputRouter) or route through InputRouter.

### [x] WK-148b [P3][S] Replace the sports first-frame cover with a camera snap to the mode framing — 95d4723
- Source: WK-148 builder. Root cause: PartyMatch snaps the camera to CAM_MAX_ZOOM at stage start (lines ~253 and ~691) then eases out
  to the court; the WK-148 MatchCover hides it but also hides the goats popping in + legend build. Snap straight to the mode framing
  (camera rules: check docs/feedback/owner_2026-07-10_camera_rules.md) after WK-135 releases PartyMatch; also check the per-goal
  STAGE_INTRO and Pause->RESTART / REMATCH paths (no cover there).

### [x] WK-65b [P3][S] HAMMER YARD and MINEFIELD court cards blur together when locked — 20ae38f
- Source: WK-65 blind 480 read (`tools/out/wk/WK-65_40_rb_shelf_480_blind_B.png`): both locked Tier-3 cards are dim and brownish under the
  LOCKED banner; the hazards are too small at 480 px, so colour does all the work (measured dE76 17.3 < 20). Fix: re-roll the MINEFIELD
  interior in a clearly different hue (e.g. cool dusk teal/purple) via tools/court_badge_compose.py, and/or lighten the locked dim.
- **Re-rank #9:** on deck. The art re-roll runs outside the Godot cap; the rendered check is one shelf shot in any free slot.

### [ ] WK-152 [P3][S] Brawl/Trials stage start zooms in then eases out over ~15 frames (camera)
- Source: WK-148b probe: Brawl/Trials start at CAM_MAX_ZOOM 0.92 and ease to ~0.66-0.78. Sports now snaps (95d4723). BLOCKED-ish: camera
  framing is an owner-rules area (docs/feedback/owner_2026-07-10_camera_rules.md) — a start snap to the computed framing is likely
  harmless, but get a recording-based before/after and log a DECISIONS entry before changing it.
- **Re-rank #9: Next-10 #10, lane D after WK-153** (which holds `PartyMatch.gd`). It needs a before/after WK-93 recording plus a DECISIONS entry
  (owner camera rules).

## Re-rank #9 filings (WK-CD4, `docs/audit/2026-11-15_cd4_playthrough.md`)

### [x] WK-153 [P2][M] (CD4-01 + CD4-02) MEADOW MILE continues where the last match stopped; Islands Void's kill zone reads as sky, not lawn — 361b6d2
- Area: brawl (circuits, art)
- Owner: gameplay-programmer (sequencing) + level-designer / art pipeline (sky drop)
- Source: creative-director WK-CD4 CD4-01 + CD4-02. CD4 called this the "biggest remaining problem". It is the CD's named fantasy gap, so it
  jumps to the top of P2.
- Evidence:
  - **Fixed order.** CD4 m1 and m2 (`tools/out/wk/CD4_data/m1.json`, `m2.json`) played the identical sequence from Grassy Expanse, and the
    recording also opened there. A first-to-10 uses ~13 stages, so the wild tail of the arc never appears: stepping_bloom, windmill_meadow,
    hay_bales, high_pasture and the carousel.
  - **Islands Void.** `tools/out/wk/CD4_15_padlock_0/2`, plus recording frames `CD4_42_rec_islands_f800.jpg` / `CD4_43_rec_islands_f905.jpg`:
    - the bottom ~40 % of the screen is flat mint;
    - bushes and fences float between the decks;
    - 8 of 13 human self-KOs were void falls.
- Impact: every Brawl session on the default card. It decides whether a group plays a third match, and it is the source of "I fell on the
  grass and died".
- Do:
  - (a) REMATCH, and the next play of a circuit in the same session, continue from the arena after the last one played, wrapping at 20. The
    very first match of a session still opens on Grassy Expanse, so the legend lands on the gentle arena.
  - (b) Apply the WK-85a sky drop (mist -> deep sky + a cloud bank) to Brawl void arenas, starting with Islands Void. Skip or anchor the
    floating meadow props, as Trials does. Look at the other MEADOW MILE void arenas rendered.
- Files: `PartyMatch.gd` (circuit sequencing), `levels/circuits.json`, Brawl `levels/*.json`, `ArenaRenderer.gd`.
- Accept:
  - A logged run of match 1 + REMATCH + a new match from mode select: the REMATCH starts at arena N+1, and a fresh session starts on Grassy Expanse.
  - Rendered stills of Islands Void, and of every other void arena touched, show sky below the decks and no floating props.
  - A blind read or art-director grade gives "falling = into the sky".
  - Framing is unchanged (owner camera rules).
- Mis-scope watch: (a) is S and (b) is M. If more than Islands Void + 2 arenas need new art, ship (a) + Islands Void and split the rest into
  a follow-up.
- Status: **in-progress** (builder, lane D; re-rank #9). It holds the files above until it commits.

### [x] WK-154 [P1][S] Spawn padlock gets the goal gate's draining ring: say "how long", not just "locked" (CD4-04) — 264646f
- Area: brawl (HUD) · Owner: ui-ux-designer + gameplay-programmer
- Source: WK-CD4 CD4-04. CD4 filed it P2. The producer raised it to P1: it is missing feedback on a core verb (SUPER), on about a third of
  newcomer super presses, in the default mode.
- Evidence:
  - `tools/out/wk/CD4_15_padlock_0..2`.
  - 55 of 174 HumanSim4 super attempts were truce-dropped (`CD4_data`, `sim_stats.locked_presses`).
  - The legend and HUD never mention the truce.
- Impact: "my super doesn't work sometimes", in the first 1.3 s of every Brawl stage.
- Do:
  - Give `SuperLockBadge` a draining ring in the kickoff gate's visual language: padlock + ring = opens when the ring empties.
  - Optionally, a stronger spawn blink at wide zoom.
  - No new text.
  - **Do not touch the truce rule** (WK-20d ruling e09d727). It is why opening self-KOs went to 0.
- Files: `SuperLockBadge.gd/.tscn`, `LivingCues.gd`.
- Accept:
  - Rendered stills at ~0 / 0.65 / 1.3 s after GO show the ring draining to empty as the lock lifts.
  - A 480 px couch-squint read.
  - ui-ux Ship.
  - A WK-93 recording frame of a locked press, with ring + dry click (the click verified by `AudioManager.last_sfx`).
- Status: open. Next-10 #2, lane U, one slice with WK-155.

### [x] WK-155 [P2][S] Kickoff-gate cues stay visible when they matter: GOALS OPEN! at full alpha, badge above goats, pole contrasts the trim (CD4-05) — 264646f
- Area: sports (readability) · Owner: ui-ux-designer (+ art-director for (c)) · Source: WK-CD4 CD4-05
- Evidence:
  - (a) `CD4_21_kick_3`: "GOALS OPEN!" swaps into the stage-1 rule strip after it has faded to ~25 %. On later kickoffs only the whistle marks
    the open.
  - (b) `CD4_40`: CPU ZIGGY and its tag cover its own padlock and ring.
  - (c) The striped pole reads as goal trim (yellow/white on yellow).
- Do:
  - (a) A word burst at full alpha at the open on every kickoff (or un-fade the strip for the call).
  - (b) Draw the badge above goats and tags, or move it to the top of the mouth.
  - (c) Only if the art lane touches it: red/white stripes.
- Files: `KickoffGate.gd`, `KickoffGatePop.gd`, `ControlsLegend.gd`. The call site in `SportsMode.gd` is held by WK-108b: land that hunk after
  it commits, or as staged hunks.
- Accept:
  - Stills at the open on stage 1 and on a later kickoff show a full-alpha call.
  - With a keeper parked in the mouth, the badge stays visible.
  - ui-ux Ship.
  - PROTECT: the 2.667 s restart and the 3.5 s gate time are unchanged.
- Status: open. It rides WK-154 (lane U).

### [x] WK-156 [P2][S] Rocketball stage-1 legend hides goats at kickoff (CD4-06; UX4-10 relocated, not solved) — 1da373f
- Area: sports (HUD) · Owner: ui-ux-designer · Source: WK-CD4 CD4-06
- Evidence: `CD4_40`. P3 flew into the top-docked legend and is hidden behind the SUPER-SMASH chip and the rule strip. The legend only dims after
  the first touch (WK-141), and the kickoff toss sends goats straight up into that band.
- Do: draw goats and tags above the legend, or drop the legend to its dimmed alpha whenever a goat overlaps it.
- Files: `ControlsLegend.gd` (+ `PlayerPips.gd` z-order; lane H shares it, so coordinate).
- Accept: stills of 3 stage-1 kickoffs with a goat in the legend band: goat and tag fully readable. ui-ux Ship.
- Status: open. Lane U, after WK-154/155.

### [x] WK-157 [P3][S] Mixed-couch lobby footer glyphs + a live P1 tag over the Sports Victory panel (CD4-07 a + d) — 1da373f
- Area: menus · Owner: ui-ux-designer · Source: WK-CD4 CD4-07
- (a) Mixed-couch glyphs (CC-1.6). With a keyboard player seated:
  - the Brawl and sports lobby footers show pad glyphs only (`CD4_03`, `CD4_19`);
  - arena select shows "A / ENTER" (`CD4_05`).
  - Apply the rule consistently. The per-panel prompts are already correct.
- (d) A live P1 tag peeks over the top edge of the Sports Victory stats panel (`CD4_22`).
- Files: `HerdLobby.gd` / `MenuScreen.gd` footer; `SportsVictory.gd` or `PlayerPips.gd` visibility.
- Accept: a lobby footer with a keyboard and a pad seated shows both glyph sets; a Sports Victory still shows no tag over the panel; ui-ux Ship.
- Status: open (on deck).

### [x] WK-158 [P3][S] Trials nits: FLIGHT SCHOOL card crop, objective panel jump, in-world goat behind the celebration goat (CD4-07 b, c, e) — 1da373f
- Area: trials / menus · Owner: ui-ux-designer · Source: WK-CD4 CD4-07
- (b) The FLIGHT SCHOOL shelf card crops the goat to a pink blob at the top edge (`CD4_29`).
- (c) The objective panel jumps from screen centre to the top-left mid-course (`CD4_35` -> `CD4_36_trgoal_3`).
- (e) Trials end: the in-world goat sits right behind the celebration goat (`CD4_38`). Dim the world more, or hide the players.
- Files: the card crop (`MenuCard.gd` / `ShelfRail.gd`, or the crest PNG), `TrialsHUD.gd`, `TrialsVictory.gd`.
- Accept: three rendered stills, each fixed. ui-ux Ship.
- Status: open (on deck).

### [x] WK-159 [P3][S] Trials ball ricochets back out of the goal cage after SOLVED! (CD4-08) — 1da373f
- Area: trials · Owner: gameplay-programmer · Source: WK-CD4 CD4-08
- Evidence: `CD4_36_trgoal_3`. SOLVED! fires while the ball is already flying back over the cage top.
- Do: damp the ball inside the cage on solve, as the sports goal does, so the net "catches" it.
- Files: `TrialsMode.gd` or `GoalZone.gd`, whichever owns the solve. `GoalZone.gd` was last touched by WK-131 (3c35d59): keep its sports latch.
- Accept: 3 rendered GOAL RUSH goals where the ball stays in the cage, plus a WK-93 recording of one.
- Status: open (on deck).

### [x] WK-160 [P2][S] QA re-check sweep: WK-19 rumble routing, WK-30 keyboard parity, WK-28b ui-ux verdict (no build) — 27ead00
- Area: menus / input · Owner: qa-playtester + ui-ux-designer · Source: producer re-rank #9 (stale-entry rule)
- Why:
  - WK-44 (2e406dc) says "all rumble routed per player through InputRouter". That is WK-19's scope.
  - WK-151 (5521929) added WASD menu nav, and WK-29 / WK-138 made prompts device-true. That is most of WK-30.
  - WK-28b (ece86c2) shipped without a ui-ux verdict (STATUS).
  - None of the three is closed on a builder's word.
- Do:
  1. WK-19 Accept: eval-log `start_joy_vibration` during 10 smashes in a 2-pad match. Only the victim's and attacker's devices may appear.
  2. WK-30 Accept: ModeSelect, ArenaSelect and Options navigable with WASD only; Q/E page the shelves; every footer prompt works on keyboard.
  3. WK-28b: a ui-ux Ship/Fix verdict on the DISCONNECTED overlay, RESUME WITHOUT and the toasts (keyboard + 2 simulated pads; disconnect via gbplay).
- Accept: each sub-check either closes its entry (hash + `tools/out/wk/WK-160_*` evidence) or files the remaining gap as a new S item.
- Files: none (read-only).
- Status: open. Next-10 #5.

### [x] WK-CD5 [P1][M] Creative-director cold playthrough #5 (recurring) — 7d1732d
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #10 · Area: all
- When: after ~6 more deliverables, or right after WK-135 p3 + WK-153 + WK-154 land, whichever comes first.
- How: a pinned snapshot (`git archive <hash>`), its own port, and the same 3-device HumanSim route as CD3 and CD4, so the numbers compare.
- Re-judge:
  1. **Brawl on the default path after WK-153.**
     - Does REMATCH reach new arenas?
     - Does Islands Void read as sky?
     - Stage-length distribution by circuit position, against CD4: median 10.1 s, bimodal.
     - Human self-KO share (CD4 23 %).
     - Super share (CD4 65 %).
  2. **WK-154 padlock ring:** do locked presses still read as "my super is broken"?
  3. **WK-135 phase 3 refund feel,** in Brawl and sports, plus **WK-136 re-light feel.** CD4 judged neither.
  4. **Kickoff after WK-155:** is GOALS OPEN! visible? Is the badge covered? Sports own-goal share (CD4-09 watch: act above 25 %).
  5. **Dropshot beyond the lobby,** including WK-66c's tape contingency. Never judged.
  6. **Not yet assessed by any pass:** CC-10.2 arming under mashing; WK-28b in-match disconnect, if WK-160 hasn't covered it.
  7. **Audio:** read WK-79a's numbers, since the pass still can't listen.
- Accept: a findings doc in `docs/audit/` with every finding mapped to a WK id, then producer re-rank #10.
- Status: **done 7d1732d** (`docs/audit/2026-11-16_cd5_playthrough.md`, verdict SHIP, no P0/P1). Triaged at re-rank #10: CD5-01 -> 169,
  CD5-02 -> 170, CD5-03 watch (164), CD5-04 -> 171, CD5-05 -> 172, CD5-06 -> 173, CD5-07 -> 174.

### [~] WK-161 [P2][S] BR-135 pin breaker worsens Singularity (stuck episodes 1.46x, p = 0.002); pin bar fails there in both arms — attempted: WK-161b kept OFF after two failed tune rounds (f14c194, b8c9d85); leftover -> WK-161c
- **Re-rank #11: `[~]`.** Tune re-run (`docs/audit/2026-11-16_wk161b_tune.md`): keep OFF, reject the tune (ON-tuned stuck 1.26x OFF, p 0.007;
  `route_margin` 100 is the harmful knob; lean-only neutral). Second failed round -> WEEKEND_LOOP step 5. Switch `wk161b_chase_route` stays
  OFF (nothing to revert). BR-135 stays ON for flat bumpers. Third arm + bar restatement = WK-161c (P3, on deck).
- **WK-161b acceptance 2026-11-16: keep OFF, tune** (docs/audit/2026-11-16_wk161b_accept.md): pins 0.100 -> 0.062 PASS, but stuck 1.35x
  (fast ping-pong off the core), KO/min 0.84x, self-KO +3.3 pp (7 bottom exits, cause unknown). Tune: wk161b_inside_lean 0.25 -> 0.6,
  then route_margin 60 -> 100 as a 2nd arm; re-run same seeds + twin_moons; WK-93 Singularity recording owed before ON ships.
- **WK-161b BUILT de3553c (switch OFF).** Scripted: blocker contacts -52 %, bot pins 3 -> 0; watch self-KO (3 hunter deaths ON vs 0 OFF,
  p 0.24). Acceptance batch (GB_WK161B=0/1, Singularity + black_hole_brawl/twin_moons guard slice) next when the headless slot frees.
- **Re-rank #10: in-progress as WK-161b** (chase routing, spec in `docs/audit/2026-11-16_wk161_ab.md` §Spec; `InputBot.gd`, switch
  `wk161_chase_route` OFF). Built cb8d40d, A/B 8be51e3 (ship neither C nor D; the 1.46x premise did not reproduce: 0.99x). Accept = the
  spec's batch (pins <= 0.1 / bot-stage, obstacle pins and stucks -50 %, KO/min 0.90-1.15x, side flips <= 1 / episode, guard slice) + the
  mandatory WK-93 Singularity recording. The well-aware stuck detector (spec "separate follow-up") rides the same pass. Next-10 #3.
- **A/B 2026-11-16 (docs/audit/2026-11-16_wk161_ab.md):** don't ship C/D (in-well skip, contacts 3). Stuck regression didn't reproduce
  with the breaker isolated (0.99x). 84 % of pins = thrusting at a target THROUGH an obstacle -> build WK-161b chase routing (design in the
  audit, switch default OFF; needs a WK-93 recording + acceptance batch). Also: make the stuck detector well-aware (median 'stuck' speed 951 px/s).
- **Built cb8d40d (switch wk161_radial_pin_skip OFF + dump).** Recording read: Singularity stalls are mostly bots chasing a target THROUGH
  a pylon/core (aim.n -0.5..-0.97), no hitstun/black-hole involvement -> root cause is chase routing in the well, not the breaker. Next:
  Singularity-only batch with the dump (GB_WK161=0/1), then an obstacle-aware chase target if confirmed.
- Source: docs/audit/2026-11-15_wk135_p2_ab.md. Keep BR-135 ON for flat bumpers (pins 0.100 -> 0.006/bot-stage, self-KO 15.3 -> 8.9 %).
- Do (after WK-108b commits InputBot.gd): (1) quickest fix: skip the breaker's face exclusion / slide steering inside a radial gravity
  well (Singularity core) so Singularity reverts to arm-B behaviour; (2) then the spec fallback bot_pin_contacts 4 -> 3 as a
  Singularity-only 40-stage A/B with a per-episode dump (thrust dir, hitstun, black-hole state, contact point) and a fixed-fps
  recording at stuck moments. Only 9 of 17 pinned Singularity bot-stages logged a break: many pins aren't "thrusting into the face".

### [x] WK-162 [P3][S] Sky-drop cloud bank can read as a soft floor — cb8d40d
- Source: CD4-02 blind read (`tools/out/wk/CD4-01_blind_480.png`): "drop / falling looks fatal" PASS, but the dense cloud band sits flush
  under the platforms and "a new player could take it for a soft floor". Tune the WK-85a knobs (Tuning "# WK-85a": cloud bank offset /
  alpha / density) so the bank sits lower or thinner and the open sky gap under the platforms is visible. Applies to Trials + Islands Void.

### [x] WK-163 [P2][M] Stinger bus for KO / goal / match-win (bypass the SFX compressor) + punchier KO sting — 758e163
- Source: docs/audit/2026-11-15_audio_measure.md (WK-79c section). KO rise stuck at +3.3 LU (target +6): mm_quickdie.mp3 is quiet and
  spread over 2 s; more gain just hits the shared compressor/limiter. Do: (1) a Stingers bus (own light limiter, no SFX compressor) for
  KO / goal / match win; (2) source a 0.3-0.6 s broadband KO sting layer (CC0); (3) optional 0.3 s duck of background SFX on KO.
  Also a listener call: WK-116 crowd chant may dominate the end of long rallies (-4 vs -6 dB).

### [~] WK-164 [P2][S] Sports bots round 3 (from the WK-108b A/B, docs/audit/2026-11-15_wk108b_ab.md) — attempted: 2dcbe04: pre-registered A/B (docs/specs/wk164_sports_bots_r3_2026-11-21.md) shipped nothing - C (no court look-ahead) own +2.7 pts / underside x2.1, H (horizon 0.45) flat, G (turn mult 2.0) sharp turns -84 % but failed the couch CPU own-goal bar (7/143 vs 0/138); wk108b_guard_turn_mult stays 3.0 (settled for WK-205b); follow-up WK-164b
- **Re-rank #13: IN FLIGHT** together with WK-218 (THE BOX stuck rate), lane B, holding the headless batch slot. WK-205b follows in lane B.
- **Re-rank #12: Next-10 #6, lane B, batch = headless #2.** Batch changes: the CD5-03 gate-drop watch **left this item** (now WK-201, with
  CD7 evidence); the CD6-07 Dropshot rally watch is **closed for now** (CD7 median 13.6 s). **Added CD7-01's own-goal half:** THE BOWL 3 own
  goals in 11 (P2, P3 and the CPU; the CPU's was the match winner, "OWN GOAL BY ZIGGY", `tools/out/wk/WK-CD7_rb1_end_b.png`,
  `CD7_data/rb1.json`). Log which bot routine touched last on every CPU own goal (K1 `keeper_route` is the known source, 6 of 9 in WK-108b).
- **Re-rank #10: partial (K3 swerve hold ON dab9528); Next-10 #5, lane B after WK-161b.** Remaining: guard turn mult 3.0 -> 2.0 own-goal A/B,
  K1b-only A/B (QA-131-2 bar >= 50 % CPU home at gate open), K1 keeper rework. **Batch additions:** (1) CD5-03 watch: log goals within 1 s
  of the 3.5 s gate open (CD5 4/19, 2 within 4 s of GO); if > 10 % holds, rule on slowing a ball pinned on the closed gate or a longer
  boom lift; (2) THE BOX all-bot stuck 16/min + underside 20/min (2x CENTER, `docs/audit/2026-11-16_wk109_ab.md` §7): one WK-93
  recording on THE BOX all-bot. Own-goal watch: CD5 16 % (3/19), down from 44 %.
- K3 swerve side hold 0.2 s shipped ON (flips -13 %, sharp turns -7 %). Remaining sharp turns come from wk108b_guard_turn_mult 3.0 ->
  test 2.0 in an own-goal A/B (one run: sharp turns -18 %). K1 rework + K1b-only A/B still open.
- K3 strike guard shipped ON (2026-11-15) but still misses <= 15 % (all-bot 17.9 %) and 0-in-final-2 (4); add a short hold on the
  swerve direction (41 sharp 30-46 deg turns + 20 flips per 20 s in mouth scrums) and re-check BOX stacking (2 -> 7).
- K1 sticky keeper: rework — 6 of 9 human-style CPU own goals came from `keeper_route` pushing the ball toward its own goal.
- K1b gate-return lead: run a K1b-only A/B at 2.5-3.0 s (never measured without K1); QA-131-2 bar >= 50 % CPU home at gate open.
- K5: 14 Dropshot crossings in 40 points remain (7 stunned/super, 5 recovery/refuel, 2 normal play at fuel 0 just over the net top).

### [x] WK-165 [P3][S] slam.mp3 starts with 0.13 s of silence (heavy smash + super layer ~4 frames late) — 719cf00
- Source: WK-163. Trim into a new file (`ffmpeg -af atrim=start=0.12`), point AudioManager at it, note it in LICENSES.md.

### [x] WK-166 [P1][S] Disconnect follow-ups from WK-160 (docs/audit/2026-11-16_wk160_recheck.md) — 54150be
- F1 BUG (high): pad dies -> RESUME WITHOUT -> later CHANGE SETUP: the dead pad returns as a normal PICKING lobby seat that never
  shows DISCONNECTED or times out, so READY TO FIGHT never appears (carries into the next mode). Cause: HerdLobby._restore_lobby
  restores seats without checking the device is still connected.
- G1: mixed couch, four chips still pad-only: lobby exit chip (ESC), CPU tray (Q/E), RULES chip (TAB), battleground header B BACK (ESC).
- F2-F7 polish: crowded "plays on as a CPU" note; no confirmation on in-overlay takeover; QUIT TO MENU looks selected but untriggerable
  with every pad lost; "P3 is disconnected too" not in P3's colour; "controller connected" toast covers lobby portraits; takeover line
  says "another controller" when offering the keyboard.
- Feel: pads buzz on nearly every bounce (395 bounce vs 16 smash buzzes for one pad) — raise the bounce-rumble speed threshold.

### [x] WK-167 [P2][S] Bots never spend their last ~3.9 fuel (WK-136 relight reserve) and fall with it — dab9528
- Source: docs/audit/2026-11-16_wk135_p3_ab.md: 56 of 106 bot self-KOs died holding ~3.9 fuel in both arms — the WK-136 billed-relight
  reserve (0.105 s thrust). InputBot's recovery math likely treats < super_min / < some threshold as empty. Make recovery spend it.

### [ ] WK-168 [P3][S] WK-20d Phase A watch items (docs/audit/2026-11-16_wk20d_phaseA.md)
- **Re-rank #10:** the 1v1-duel bullet is merged into WK-169 (CD5-01 is the same tail seen from the ghost seats). CPU self-KO after WK-167:
  CD5 saw 2/11 (small n) -> re-measure in WK-169b's batch. Remaining: the claw-back ring detector fix (tooling). On deck #9.
- Claw-back detector over-counts on ring-shaped arenas (daisy_ring 21/alive-min vs 0.75-6.75 elsewhere) — fix before it decides anything.
- Long grounded 1v1 duels (70.8 s on Grassy Expanse, 66 s High Pasture earlier): check sudden-death timing for 1v1 endgames.
- CPU self-KO share 25.4 % in real matches vs 12.8 % forced loop — re-measure after WK-167 (bots now spend their last fuel).
- Level-designer note: two_hills ranks bottom-3 for void short stages but isn't R6-eligible; islands_void + stepping_bloom hold 8 of 14 sub-6 s void stages.

## Re-rank #10 filings (WK-CD5, `docs/audit/2026-11-16_cd5_playthrough.md`, + A/B follow-ups)

### [x] WK-169 [P2][M] (CD5-01) Brawl spectator time: ~25 % of combat dead per human seat, 30-40 s 1v1 tails with two ghosts — 8fbcff8, 83d92d9
- **Re-rank #11: CLOSED** on WK-CD6's rendered re-check (`docs/audit/2026-11-16_cd6_playthrough.md`, 38 MEADOW MILE stages), judged against
  the DQ-1 restated accept (spectator seconds and long waits, not median share): max wait 37 -> 25.6 s, 2 of 62 waits over 15 s, SHOWDOWN entry
  -> stage end median 4.6 s, every showdown stage ended on a real KO or SD (T12 rule not tripped), ghost-credited KOs 0. Residue, filed by cost:
  WK-188 (GOLD SURGE, CD6-01), WK-189 (fair point, CD6-02), WK-190 (mid-stage dead share ~29 %, CD6-03), WK-191 (SD duels, CD6-04).
- **WK-169b A/B 2026-11-16: NO RULING (decision row 6: A0r noise 0.70x).** Golden drop works mechanically (tail smashes +70 %, tank
  holder won 15/17 — watch 'too strong'), but lane N can't resolve 8 %. Re-queue (pre-registered): A0, A0r, A1 only, ~250 forced stages
  each; tails measured without SD time; collection over taken-or-expired drops; A0+A0r pooled control; P(tail >= 6 s goes past 20 s).
- **Prototype BUILT ab0c1a3 (all OFF).** WK-169b batch queued after the WK-161b acceptance batch (arms GB_WK169=a0/a1/a2/a3/a4).
  Design calls for 169c: golden-seek runs after the refuel rule (low-fuel CPUs ignore a nearby bubble); a golden drop can land on an
  occupied spawner; golden bubble art is small at play zoom; music hush/stings, gold HUD frame, ghost line not built.
- Area: brawl (pacing) · Owner: game-designer (169a, 169b ruling) -> qa-playtester (HumanSim5) -> gameplay-programmer (169c)
- Source: creative-director WK-CD5 CD5-01, the pass's "biggest remaining problem". **Merged:** WK-56 (stall breaker by escalation, owner-safe
  lever), WK-168 bullet 2 (70.8 s / 66 s grounded 1v1 duels).
- Evidence:
  - Dead share of combat per human seat: m1 40 / 26 / 23 %, m2 23 / 12 / 43 % (`tools/out/wk/CD5_data/m1.json`, `m2.json`, `sim_stats.dead_f`).
  - River Split: two deaths by 5.0 s, then a 37 s P1-vs-P2 duel (stage 41.6 s). Windmill Meadow 23.2 s (16 s with two ghosts).
  - WK-20d Phase A: a 70.8 s grounded 1v1 on Grassy Expanse (`docs/audit/2026-11-16_wk20d_phaseA.md`).
  - Rocketball keeps all four seats live 100 % of the time.
- Impact: every Brawl session; the first player out of a long stage is the one who puts the controller down. P2, not P1: ghosts soften it and
  1-life is genre-standard (Duck Game, TowerFall).
- **Owner constraints (DECISIONS ruling (c); `docs/feedback/owner_2026-07-03_lives_damage_killrace.md`):**
  - LIVES default 1 is owner-ruled. "LIVES 2 default when 3+ humans" is an **owner question only**: never a shipped arm.
  - No timer may END a stage. Sudden death is ONLY the double-KO case. The 20 s laser-wall round-ender was removed by the owner: do not bring
    it back under a new name.
  - Camera rules, knockback array and kill target are untouched.
- Split (do not pull as one M):
  - **169a [S, design, outside the cap]:** spec in `docs/specs/`. Define the measured gate "spectator seconds per human per match" (median and
    worst seat) beside stage length. Pick 2-3 owner-safe arms and pre-register predictions. Candidates: WK-56's escalation (faster powerups at
    20 s, a golden bubble at 30 s: pressure, not an ender); stronger, still uncredited ghost influence once 2 fighters remain (e.g. heckle
    cooldown halves, puffs nudge harder); a 2-alive "hush" that pulls the arena in visually without ending anything. Note which lane each would
    edit.
  - **169b [S, headless #2]:** A/B with HumanSim5 seats on MEADOW MILE (`circuit_session_deck` false for fixed sequences), >= 20 stages per arm,
    same session, A0-repeat control. Also logs the opening self-KO watch (CD5: 2/21 at 2.8-2.9 s).
  - **169c [S/M]:** build the ruled lever behind a switch, rendered check + WK-93 recording of a 2-alive tail, DECISIONS entry.
- Accept: the ruled arm cuts the median human spectator share (CD5 ~25 %) and the worst seat (43 %) by a pre-registered margin with stage
  length, super share (>= CD5 62 % relative) and human self-KO (CD5 16 %) inside their guardrails; or Won't do with the numbers.
- Status: **in-progress (169a, director 2026-11-16).** Next-10 #2.

### [x] WK-170 [P2][S] (CD5-02) Audio priority: the countdown is louder than a KO; some supers sink under the bed; combat mix is dark — 5555fa6
- Area: audio · Owner: sound-designer · Source: WK-CD5 CD5-02 (+ WK-79a's original "countdown loudest", never brought under the stinger bus)
- Evidence (`tools/out/wk/CD5_rec_meadow/` audio.wav, `tools/out/wk/WK-79a_scripts/measure_run.py`):
  - countdown rise **+13.2 LU** (max +17.3) vs KO **+6.5 LU** and GO +6.5;
  - super-fired rise median +3.2 LU, **min -3.6**; smash min -3.4;
  - combat centroid 893 Hz, 2-5 kHz band -13.2 dB under the mids, air -25 dB.
- Impact: the loudest moment of every stage is a pre-fight beep, not the payoff; a super you can't hear over three jetpacks reads as a dud
  (core verb).
- Do: trim the countdown beeps ~5-7 dB (or route them so the KO sting is always the loudest event); give the super launch a 2-5 kHz transient
  (layer or EQ) so it cuts through; consider a gentle presence lift on the SFX bus if it doesn't push the limiter.
- Files: `AudioManager.gd` (per-cue gains), bus layout, `assets/sfx/` (+ `LICENSES.md` for any new/derived file).
- Accept: `measure_run.py` on a fresh 4-bot Brawl and a Rocketball WK-93 capture: countdown rise below the KO rise; super rise median >= +5 LU
  and min >= 0 LU; 2-5 kHz share up vs CD5; integrated -16..-18 LUFS; TP <= -1 dBTP; KO and goal rises not reduced. "Does it sound good"
  stays a human check (Needs a human #2).
- Status: **in-progress (director, 2026-11-16).** Next-10 #1.

### [x] WK-171 [P3][S] (CD5-04) RULES rows need a one-line helper (PRESSURE NETS: ON says nothing) — 9f711f2
- Area: menus (lobby RULES) · Owner: ui-ux-designer · Source: WK-CD5 CD5-04
- Evidence: `tools/out/wk/CD5_16_sports_rules.png`, `CD5_16_rules_strip.png`. ON/OFF only; no rule line or legend explains it.
- Do: a one-line helper under the focused rules row (e.g. "Long rallies make the goals bigger"), for every row in both modes; include WK-110's
  GOALS row if it has landed. 28 px floor (WK-18), mixed-couch safe.
- Files: `LobbySlot.gd` / RULES panel scene.
- Accept: rendered RULES panel in Brawl and Rocketball with focus on each row: helper text present, fits, no overlap; ui-ux Ship.
- Status: open. Next-10 #10.

### [x] WK-172 [P3][S] (CD5-05) The session deck reshuffle can repeat an arena inside one match — 9f711f2
- Area: brawl (circuits) · Owner: gameplay-programmer · Source: WK-CD5 CD5-05
- Evidence: `tools/out/wk/CD5_data/m2.json`: Sunny Shoulders at stage 2 and again at stage 10, after the 20-arena deck ran out mid-match.
- Do: when the deck reshuffles mid-match, push arenas already played in the current match to the back of the new deck (keep the CD4-01 rules:
  MILD/WILD alternation, no back-to-back repeats).
- Files: `PartyMatch.gd` (session deck; DECISIONS 2026-11-15 CD4-01).
- Accept: a logged headless or eval run that forces a mid-match reshuffle: no arena repeats before every arena of the match has been played;
  `circuit_session_deck=false` path unchanged.
- Status: open. Next-10 #10 (lane D is free).

### [x] WK-173 [P3][S] (CD5-06) Corner-card stickers and the +1 chip overlap the world and the card name — fa785dc
- Area: HUD · Owner: ui-ux-designer · Source: WK-CD5 CD5-06 (WK-31 nits)
- Evidence: `tools/out/wk/CD5_10_m1_p11.png` ("+1" covers PUFF's name), `CD5_10_m1_p5.png` (HURT! sticker hangs onto P3's goat),
  `CD5_12_m2_p1.png` (P1 beside its own sticker).
- Do: dim card stickers where a goat is under them (as WK-156 does for legend chips); offset the +1 chip clear of the name.
- Files: `PlayerCard.gd/.tscn`, `MatchHUD.gd`. Rides WK-99's pass (same files).
- Accept: stills with a goat under a sticker (dimmed, goat readable) and a +1 on a CPU card (name readable); ui-ux Ship.
- Status: open. Next-10 #7 (with WK-99).

### [x] WK-174 [P3][S] (unverified) (CD5-07) RULES panel: D-pad focus once failed to leave a locked row — 30fdade
- Area: menus · Owner: qa-playtester · Source: WK-CD5 CD5-07
- Evidence (unverified): `tools/out/wk/CD5_16e/16f/16g.png`: RULES open -> D-pad left x3 on the locked FORMAT row -> D-pad down x2 -> stick
  down x2: focus stayed on FORMAT. Re-open: normal. Could be simulated-input timing or a stale frame.
- Do: repro "left on a locked row, then down" 10x on 2 simulated pads + keyboard, with ramped stick injection. Pair with WK-118 (stick flicks)
  in the same QA slot (WK-176). Build nothing unless it reproduces; if it does, file the cause into WK-46 or a new S.
- Accept: 10/10 clean, or a reproducible case with a cause. Close as Won't do / not reproduced with the evidence.
- Status: open (unverified). Next-10 #4 (rides WK-176's slot).

### [x] WK-175 [P2][M] Refund gates (WK-128 b) need a retune before they can ship ON — 2c06fb6
- **Re-rank #11: P3 -> P2, ship path split into three S steps (Next-10 #3).** State: spec 368e35e, WR build dda9231 (OFF), A/B e2cf8cc = SHIP WR
  (gate set 1, wall re-arm 400 px), §9.5 rendered checks 203d86d all PASS, §9.6 CD feel check (WK-CD6, 1e8b41f) = **FIX, two feedback items,
  no tuning** ("nothing I saw argues for 350"). Raised because CD6's fantasy-fit check names it (the last hover) and it is the slice in flight.
  WK-183 shipped (1f35129, ux Final SHIP 93cfdb2), so WK-175c is unblocked and WK-175e's CD6 FIX 2 gate is met.
  - **WK-175c [S] Brawl wall-pay feedback (CD6 FIX 1).** A paying *wall-class* refund plays the WK-183 `refuel_ding` plus a short jetpack
    flame flare; a blocked re-bank plays a dull "tok" with no flare. Floors stay silent as today. Evidence: CD6 bank probe on BUMPER GAUNTLET
    (`tools/out/wk/CD6_data/bank_wr.json`, `WK-CD6_32_wr_bank_sheet.png`): the re-bank looked identical to the paying bank, 4 blocked, ran dry
    1.5 s later into the pit, "the only tell was the corner bar". Files: `Player.gd` (refund path, flame FX), `AudioManager.gd` (new "tok"
    cue; ding reused, voice cap respected), WK-175 `Tuning.gd` block. Owner: gameplay-programmer + sound-designer. Accept: the CD6 bank probe
    re-run with WR live-flipped shows a ding + flare on the first bank and a tok on the re-bank (recording + `measure_run.py` levels: the ding
    stays under the KO / super stingers; no ding on floor contacts in a 60 s HumanSim run). Pullable now.
  - **WK-175d [S] Flip WR ON in Brawl.** The creative-director re-asks §9.6 Q2 on the same probe (expected "no"). `refund_gates_on` is one
    global master today, so add a per-mode scope (sports stays OFF) in the WK-175 block. DECISIONS entry. Accept: Q2 = "learnable, not
    unfair"; a 4-bot Brawl smoke shows `refunds_blocked_rearm == refunds_blocked_rearm_wall` (no floor blocked) and Sports unchanged.
  - **WK-175e DONE 1917d1e** (CD Q4 YES 19f9cc5; DECISIONS 2026-11-21). Was: **WK-175e [S] Flip WR ON in sports (CD6 FIX 2).** Its WK-183 gate is met (ux Final SHIP 93cfdb2). Q4 is repeated in Rocketball with the arc
    visible (CD6: zero-fuel max 0.39 s, wall-hug pays 7 -> 1, nobody stuck, but "not learnable by sight" without a gauge). The game-designer
    rules WK-184 (goal-mouth floor camp) in the same pass. Accept: Q4 "no one starved or stuck, and the drop off a wall has a visible cause";
    the A/B's sports watch items (touches 0.919x, `hum` CPU starved 1.243x, kickoff goals 9.68 %) re-checked in one Rocketball HumanSim run.
- **WK-175 WR built dda9231 (OFF).** Probes pass (hug 58 -> 1 refund; floors/deck/super/Flight School unchanged). A/B queued after
  WK-169b re-run (spec §8: OFF/WR/WS/FULL + OFF-repeat; read D7 wall-hug counter next to P1/P2 — it counts legal ping-pong).
- Area: brawl (economy) · Owner: game-designer (175a ruling) -> gameplay-programmer
- Source: `docs/audit/2026-11-16_wk135_p3_ab.md` follow-ups 1-3; DECISIONS 2026-11-16 WK-135 phase-3 ruling.
- Evidence: gates ON: KO/min 0.77x, median stage +24 %, self-KO +6.7 pp, Bumper Gauntlet bot empty-tank falls 1/33 -> 13/35 (F1 re-arm blocks
  13.8 / bot-minute dominate); `qa_valve_over_natural` = 5 (bar 0); Meadow Carousel deck buzz 27 contacts/s; carousel void deaths after a cart
  hop at 0-4 fuel (7/12 vs 1/13, p = 0.011).
- Impact: none to players today (gates are OFF and the build ships). It closes the WK-128 (b) wall-grind refuel exploit, which no CD pass has
  flagged. Hence P3.
- Split: **175a [S, design]** ruling on the ladder (bot refuel brain BR-128, re-arm frac, carousel tier-less deck floor) with predictions;
  the build stays unsized until then. Not pullable as M.
- Status: **in-progress** (re-rank #11): WK-175c pullable now (slot A); 175d, 175e follow. Next-10 #1.
- **Re-rank #12:** 175c done fc4591c, 175d done 2c06fb6 (WR ON in Brawl, `wk175_gate_modes = ["brawl"]`). **WK-175e is open: Next-10 #4**,
  lane F, after WK-201's A/B (both move Rocketball numbers). CD7 played Rocketball but did not run Q4 (175e had not shipped).
- **Re-rank #13:** unblocked (WK-201's A/B is done, B2 OFF). Next-10 #5. CD8 did not ask Q4 either (nothing to judge with sports WR off):
  the ask needs a build with "sports" added to `wk175_gate_modes` behind a flag, then the CD re-ask, then the flip.
- **Re-rank #14 (CD9-04, watch, no new id):** with WR in sports the CPU is not the starved seat, the humans are. Share of live frames below
  10 fuel: LONG HAUL humans 25-29 % / CPU 6.5 %; BOX ~7 % / 1.8 %; Dropshot BEACH 26-36 % / CPU 24 % (`tools/out/wk/CD9_data/rb1_touch.json`,
  `rb2_touch.json`, Dropshot probe `.txt`). HumanSim boosts a lot (a ceiling, not a typical couch) and CD9 had no WR-OFF baseline, so this is
  not called a regression. On deck #2: the game-designer pulls the same measure per seat type from WK-175e's existing WR/OFF data (no batch, no
  Godot). Act (new item: a sports wall-pay exception, or a sports `fuel_per_bounce` bump, which is a protected constant -> change-control)
  only if WR roughly doubles human dry time on LONG HAUL. CD10 re-reads it.
- **Re-rank #15 (CD10-05, watch, no new id):** LONG HAUL share of live frames below 10 fuel: P1 37.4 %, P3 29.0 %, P2 20.4 %, pooled
  humans 28.9 %, CPU 14.6 % (`tools/out/wk/CD10_data/rb1_touch.json`); BOX 3.7-7.3 % / CPU 2.9 %, longest empty streak 0.86 s. Director
  (DECISIONS CD10 RULINGS (3)): T1 means the POOLED human share in a 3H+1CPU LONG HAUL match -> 28.9 %, not triggered; one seat over 36 %
  is a watch. T2 (empty tank >= 3.0 s) is still unmeasured on LONG HAUL: WK-CD11 runs the EmptyProbe there. The match's long rallies
  (median 17.4 s vs 8.8 s, one of 51 s) explain more burn.

### [x] WK-176 [P2][S] Soak test: long mixed session for crashes, error spam and leaks (WEEKEND_LOOP step 6; never run this weekend) — 30fdade
- Area: perf / stability · Owner: qa-playtester (skill `soak-test`) · Source: producer re-rank #10 (process gap: step 6 asks for a soak every
  ~12 items; ~70 commits have landed since the run began with none)
- Evidence: unverified by design (it is a check, not a bug). A/B batches ran hundreds of headless stages without crashes, but nobody has
  watched one rendered process across many mode switches, REMATCHes and menu round trips.
- Do: one rendered process on its own port, 30-40 min game time: Brawl RANDOM ROTATION bots to 10 + REMATCH, back to mode select, Rocketball,
  Dropshot, a Trials circuit, Pause -> RESTART and CHANGE SETUP round trips, a simulated pad disconnect/reconnect. Every 60 s log
  `Performance` OBJECT_COUNT, OBJECT_NODE_COUNT, OBJECT_ORPHAN_NODE_COUNT, MEMORY_STATIC, active audio voices, and grep the log for errors /
  warnings. Software GPU is fine for these counters (not for frame time).
- Files: none (report + `tools/out/wk/WK-176_*`).
- Accept: no crash or hang; no recurring error lines; node and orphan counts flat across laps (< 5 % growth after lap 1); memory slope ~0.
  Any slope or error becomes its own item with a repro.
- Status: open. Next-10 #4 (the free Godot slot, now).

### [x] WK-CD6 [P1][M] Creative-director cold playthrough #6 (recurring) — 1e8b41f
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #11 · Area: all
- When: after WK-169c + WK-170 + WK-45 land, or ~6 deliverables, whichever comes first.
- How: pinned snapshot, own port, HumanSim5 unchanged so numbers compare with CD3-CD5.
- Scope (CD5's closing note: another simulated pass is worth less than a real session, so cover what CD5 skipped):
  1. **Trials and Dropshot** (not re-played in CD5; WK-158/159 never re-checked).
  2. **Brawl spectator share** after WK-169c (CD5: median ~25 %, worst 43 %).
  3. **Audio numbers** after WK-170 / WK-45 (countdown vs KO, super min, centroid).
  4. **WK-173 / WK-171** readability, CD5-03 gate-drop goals (act above 10 %), WK-174 if still open.
  5. Not yet assessed by any pass: CC-10.2 arming under mashing.
- Accept: findings doc in `docs/audit/`, every finding mapped to a WK id, then producer re-rank #11.
- Status: **done 1e8b41f** (`docs/audit/2026-11-16_cd6_playthrough.md`, snapshot 6bbffea; SHIP front end / Brawl / Dropshot / Trials, no
  P0/P1; WK-175 feel check FIX). Triaged at re-rank #11: CD6-01 -> 188, CD6-02 -> 189, CD6-03 -> 190, CD6-04 -> 191, CD6-05 -> 187, CD6-06 ->
  66d, CD6-07 watch (164), CD6-08 -> 192, CD6-09 -> 193, CD6-10 -> 194, WK-175 FIX 1 -> 175c, FIX 2 -> 175e. WK-169 closed on its tables.

### [ ] WK-177 [P3][S] Draw circuits (the_foundry, mayhem_mile) can repeat an arena back-to-back across a match boundary
- Source: WK-172 sim: the_foundry played the same arena twice in a row 9 times in 3640 draws (separate code path from the CD4-01 decks).

### [x] WK-178 [P3][S] Ghost rise delay is real-time: under KO slow-mo a ghost appears before a double-KO sudden-death revive — fa785dc
- Source: WK-169 build (Grassy Expanse: revived goat and its ghost both on screen through sudden death). Use game time for the 0.6 s
  ghost delay (GhostDirector) or cancel the ghost when a revive is pending.

### [x] WK-179 [P3][S] Soak findings (docs/audit/2026-11-16_wk176_soak.md) — 17ffa8d
- F1: unlock celebrations (HerdLobby.gd:1677 flair card, ArenaSelect.gd:980 circuit unlock) reuse EventBus.match_won for the fanfare,
  so AudioManager switches the front-end music to scoreboard.mp3 until the next match. Use a dedicated unlock cue/signal.
- F2: ArenaRenderer _warn_once is per-renderer -> the same missing-decal warnings repeat every stage (131 lines/86 min); the
  "missing bumper_post.png" warning is wrong (file exists; horizontal bumpers always use the placeholder strip).
- WK-46 note: stop menu auto-repeat from wrapping (a held D-pad on a 3-row panel lands back on the start row).

### [x] WK-180 [P3][S] Grass decal art exists but isn't wired (art-director call) — d89f7fc
- Source: WK-179. ArenaRenderer looks for assets/world/grass/decal_*.png but the art is at assets/world/grass/decals/{tuft_a,tuft_b,flower_white}.png.
  Wiring it changes every grass platform's look -> art-director brief/grade first. Same call: give horizontal bumpers real art (today a grey strip).
  Also: the CIRCUIT UNLOCKED banner text overlaps the arena preview panel's chips.

### [x] WK-181 [P2][S] A chain of eliminations within 0.5 s of each other revives EVERYONE in the chain into sudden death — 4f5e429
- Source: WK-169b batch (T.A0.201.json, meadow_spine: all four goats revived; 7 of 240 forced stages). Sudden death should only revive
  the last two (owner SD rule). Check PartyMatch's double-KO window chaining.

### [x] WK-182 [P3][S] Square bumpers draw as "stacked donuts"; meadow corner tufts on wide-void arenas (art-director call) — bcaba08
- Source: WK-180 wiring. Bumpers with h >= w are treated as posts; at ~120x120 they draw two caps with no pearls (the_box, pinball_pit,
  bumper_gauntlet, hay_bales, singularity, bumper_mines, s3_hazard_striker, dropshot 90x100 floor corners). bumper_block would hang ~5 px
  past a 120x120 collider; 90x100 doesn't fit -> decide: a square bumper sprite, or draw block art scaled to fit.
- three_meadows / two_hills corners get end tufts because the void-lip rule (pit_void_rendering §6.3) never fires on one wide void band.

### [x] WK-183 [P2][S] Rocketball / sports show no per-player fuel gauge (owner: fuel must be readable; WK-175 WR is taught by the gauge) — adbb6d6, b9d36a7, 1f35129
- **Re-rank #11: DONE.** WK-183c 1f35129 (arcs on a shared layer under goat bodies, CPU ding -22.5 dB); ux Final **SHIP** 93cfdb2
  (`docs/audit/2026-11-16_wk183_ux.md`). Its ball-vs-tag note goes to WK-186. History: Built adbb6d6 (team-colour arc, super notch, refuel tick); ux FIX 0378863; fixes b9d36a7 (low rim,
  round caps, 16 px band, notch, refuel ding, tag clearance). Re-grade (`docs/audit/2026-11-16_wk183_ux.md`) = FIX: **WK-183c** puts every arc
  on one z layer under all goat bodies (blocking: arcs cut across faces in stacks) and drops the CPU ding a further 6 dB. Accept: re-capture the
  P1 + BILLY stack and one cross-team overlap -> ui-ux Ship (met). Its Ship was WK-175e's gate (CD6 FIX 2). CD6 did not judge the arc (snapshot
  predates it): WK-CD7 scope item 4.
- Source: docs/audit/2026-11-16_wk175_rendered.md F1. Team scores only; nobody can see their tank in sports, so "walls refuel once"
  (and the ball refuel, WK-135) is invisible. ui-ux-designer call: slim per-player gauge on the sports HUD, or a carried mini-gauge
  under each goat, plus the refuel ding. Ship alongside / before WK-175 WR goes ON. Lane: MatchHUD / sports HUD.

### [x] WK-184 [P3][S] (WON'T DO, DECISIONS 2026-11-21 WK-175e: a 0.2-0.6 s pit stop, not a camp) Rocketball goal-mouth camp: out-of-fuel goat sits on the lower goal post top and floor-dribbles 15-35 fuel forever
- Source: wk175_rendered F2. The post top classes as FLOOR (always pays). Evidence for deferred WK-175b floor-dribble gate; designer to
  decide (exclude goal-post tops from FLOOR pay, or accept). OFF is worse (pinned 100), so it doesn't block WR.

### [ ] WK-185 [P3][S] Bumper Gauntlet opening: two bots bonk the right face of the posts 5-7x in ~0.45 s every stage start
- Source: wk175_rendered F3 (identical OFF/WR; costs ~15 fuel under WR). Bot motion-health bucket with WK-168 — spawn-route lean.

### [x] WK-186 [P3][S] Sports name tags should avoid other goats' fuel arcs (tag placement treats each arc band ~+28 px below a goat as occupied) — fe39b9c
- Source: docs/audit/2026-11-16_wk183_ux.md fix 6b (ZIGGY's tag sat on BUTCH's arc, ds_live_1). Own-arc clearance (6a) is in WK-183.
- **Re-rank #11 addition (ux Final note, 93cfdb2; same `PlayerPips.gd` code):** in sports a name tag flipped below its goat can sit over the
  ball (`WK-183c_rb_crossteam_overlap_crop`, `WK-183c_rb_live_low_0`). Add the ball's screen rect + 12 px margin to the pip avoid-rects; if
  both sides are blocked, keep the tag on the side away from the ball at 60 % alpha while it overlaps. Stays P3/S, lane H. On deck #1.
- **Re-rank #14: in flight with WK-231 (lane H, port 9102). CD9-05 folded (watch):** tags confirmed calm in motion (Dropshot 0.34-0.65
  switches per tag-second vs CD8 0.75-0.98; flip-backs within 1 s 17-30 % vs 60-75 %); residual = one crossing gives 3 side changes in 0.8 s,
  each held >= 10 frames (`tools/out/wk/WK-CD9_18_tagflip_strip_ds.png`). WK-223b stays unpulled. Accept addition: re-measure switches per
  tag-second on the CD9 Dropshot rig after this lands (more avoid-rects can raise flips); report it next to CD9's numbers.
- **Done fe39b9c (gameplay-programmer, 2026-11-21).** Arcs (SportsFuelArc.band_rect_screen, shown arcs only) + ball rect + 12 px are SOFT
  obstacles ranked below tags/bodies: WK-150/220 moves are decided on tags + bodies alone; a soft obstacle held on the tag's side for
  `pip_tag_soft_linger_s` 0.25 s moves it to a fully clear side, and returns wait for soft obstacles to clear. Ball on both sides -> side
  away (12 px dead zone). Tag over the ball -> 0.6 alpha (note: settled tags are already 0.70, so the dip is subtle). tag_qa / recorder "tg"
  gain `arc`, `bl` (px^2) and `w` (switch-cause bits). Arm GB_WK186=0.
  WK-93 A/B, pooled, GB_WK186=0 vs shipped (Dropshot beach s83-87 | Rocketball the_box s11-14, -KeepHuman):
  | measure | Dropshot | Rocketball |
  |---|---|---|
  | switches / tag-s | 0.485 -> 0.487 (per seed 0.43-0.61; CD9 rig 0.34-0.65) | 0.750 -> 0.776 |
  | flip-backs within 1 s | 101 -> 111 (30 -> 33 %) | 158 -> 174 (43 -> 46 %) |
  | 1-frame flips / flips < 6 frames | 0 -> 0 / 15 -> 28 | 0 -> 0 / 13 -> 19 |
  | tag-over-goat frames | 70 -> 71 | 214 -> 199 |
  | tag over the ball (at full alpha) | 959 (957) -> 642 (169) | 652 (627) -> 572 (158) |
  | tag over another goat's arc | 216 -> 225 | 431 -> 412 |
  NOT cleanly met: "flip-backs no worse" - point estimate +10 % in both, inside same-seed run-to-run noise (30-40 %, e.g. WK-223f rb s12
  68 vs 49 on near-identical code) but not shown no-worse; the extra < 6-frame flips are all body-driven (`w` bits), none from arcs / ball.
  Arc overlap is unchanged because it is 1-3 frame passes (no run > 10 frames before or after): only on-contact flips remove it, and those
  cost jitter. Dropped variants (measured): v1 immediate avoid (RB flip-backs 46 -> 56 %, ball-only triggers 24 switches/run);
  v2 soft as full cost (DS tag-over-goat 70 -> 141: an arc / ball on the OTHER side blocked body-avoid moves). The CD9-rig re-measure was not
  run (WK-93 fixtures instead). Evidence: tools/out/wk/WK-186_ball_{before,after}_rb_s11_f164.png (same frame: P1 tag on the ball -> below),
  WK-186_live_arc_before_after.png (staged live, avoid off/on, linger set elapsed), WK-186_ds_ballpass_fade_f436{,_crop}.png (passing ball,
  tag held + 0.6); data.json in tools/out/rec/WK-186_{rb,ds}_s*_{a0,a1v3} (v1 = _a1, v2 = _a1v2); scripts scratchpad/WK-186/ (tagm186.py,
  why2.py, short6.py, arcruns.py).
- **Re-rank #15:** CD10-02 (tags jumpier than CD9 in one unseeded Dropshot recording: flips < 6 frames 0 -> 5, flip-backs 26 -> 45 %) ->
  **WK-186b** (same-seed ON/OFF check, then a minimum hold; DECISIONS CD10 RULINGS (2)). WK-186 stays done: the feature shipped and its
  ball-cover gain is kept; the follow-up owns the jitter.

## Re-rank #11 filings (WK-CD6, `docs/audit/2026-11-16_cd6_playthrough.md`)
Evidence paths below are under `tools/out/wk/` unless stated. WK-175 FIX 1 / FIX 2 are filed inside WK-175 as WK-175c / WK-175e.

### [x] WK-187 [P2][S] (CD6-05) Mashing A blows through the victory screen in ~2 s (CC-10.2 intent) — 2ad8b75, bd82551
- Area: menus (end screens) · Owner: ui-ux-designer + gameplay-programmer · Source: WK-CD6 CD6-05 (first assessment of CC-10.2 under mashing;
  follow-up to WK-11 5926f10, which holds to the letter)
- Evidence: staged 9-9-9-9 match point, pads 0/1 A + Enter toggling every 50 ms: MATCH_END 538.99 -> STAGE_INTRO 541.17, REMATCH 2.2 s after the
  winning KO (`CD6_data/phases_m3.json`, `WK-CD6_10_cc102_t1s.png`). The winner and final score were up for about a second.
- Impact: a celebrating couch mashes every match; it skips the winner's payoff for the other three players.
- Do: arm REMATCH only after the final-score tally finishes (>= 2.0 s), then require a press that follows >= 0.3 s with no A from that
  device (or a short hold if the press lands within 3 s). Same gate on the sports end card.
- Files: `VictoryScreen.gd`, `SportsVictory.gd`, `MenuInputGate.gd` (lane V).
- Accept: the CD6 masher replayed on Brawl and Rocketball/Dropshot: no REMATCH before the tally ends + quiet gap, the final score visible
  through the tally plus the read time; a single fresh A after the screen settles still REMATCHes first time (keyboard + 2 simulated pads); ui-ux Ship.
- Status: **in-progress** (uncommitted WK-187 edits in the tree: `VictoryScreen.gd`, `SportsVictory.gd`, `MenuInputGate.gd`, `Tuning.gd`
  `end_screen_read_time` 1.5 s / `end_screen_quiet_gap` 0.3 s). Next-10 #2. ID assigned by the director at build start.

### [~] WK-188 [P2][S] (CD6-01) The golden race is decided at point-blank and the holder then wins: turn GOLD SURGE on — attempted: GOLD SURGE A/B row R2: holder-wins unchanged 90 %, tails doubled; knob stays 0.0 (2026-11-16_wk169c_goldsurge.md); next lever = holder strength (designer)
- Area: brawl (showdown) · Owner: game-designer (ruling) -> qa-playtester (headless) · Source: creative-director WK-CD6 CD6-01 (+ T12 Q3
  felt answer "unfair") · **Deduped:** the DECISIONS 83d92d9 note "GOLD SURGE stays 0.0 pending the TG-lane batch" is this item.
- Evidence: `CD6_data/m1.json`, `m4.json` (`showdown.drops` / `tank`): bubble live -> grab 0.05, 0.08, 0.30, 0.57, 3.6 s (3 of 5 within 0.3 s);
  holder won the tail 5/5, kills 1.1-3.7 s after the grab. Matches WK-169b-2 G9 (holder wins 88.6 %, band 85 %).
- Impact: every showdown stage (18 % of Brawl stages); "I lost the coin flip and was dead a second later" is the felt problem at the climax.
- Do: TG-lane headless re-check, `showdown_drop_arm_s` 0.0 vs 1.0 (+ A0-repeat): holder-wins share, grab-to-kill time, tail length,
  ghost-credited KOs (hard 0). Then rule and flip in `Tuning.gd`, DECISIONS entry. CD vote: flip even if the batch is inconclusive, since the
  felt problem is the 0-1 s after the grab. KNOCKED LOOSE stays the next idea, not part of this item.
- Accept: holder-wins inside the 50-85 % band (or measurably down with tails still capped: P(tail >= 6 s goes past 20 s) <= 169b-2's 3.4 % +
  noise), no ghost-credited KO; a WK-93 recording of one showdown with the surge on, looked at.
- Status: open. Next-10 #3; batch = headless #1 (the slot is free now).

### [x] WK-189 [P2][S] (CD6-02) A third of golden drops never become a race (fair point lands across the map; L3 bot ignores a bubble in reach) — attempted: pre-registered bar missed on the all-L3 forced-showdown slice (final code, 144 drops): pooled median far 875 px vs <= 800 / <= 691 (OFF 922); collected 44 % of all drops vs >= 70 % (OFF 31 %; the 1v1 ends a median 3 s after the 1st telegraph, so most drops are cut by the KO); The Cliff median 962 -> 1064. Bar was miscalibrated vs the spec: the 900 px trigger touches ~27 % of drops, perfect-synth ceiling 808 px. On those eligible drops (post-hoc): median far 1684 -> 765 px, collected 29 -> 46 %; in-reach-at-live collects 18/25 -> 23/26; self-KO share 0.19 -> 0.14. Work saved as docs/wip/WK-189_wip_2026-11-20.patch (applies to HEAD; GB_WK189 env arms 0/a/b/1; + fix 1 deeper deck search). Needs a re-ruled bar (eligible-drop tail), not a rebuild. Data tools/out/wk/WK-189_data/ — WK-189c BLOCKED before any run (2026-11-20): the ruled B2 (collected share of drops whose stage outlived the bubble >= OFF + 10 pts) is unreachable by construction: OFF is already 0.90 on the target subset (9/10) and 0.88 pooled (44/50) because pops are rare (6 of 143 drops; uncollected = cut by the KO, which that denominator removes). Awaiting a B2 re-ruling; candidates in tools/out/wk/WK-189_data/PREREG_189c.json (B2_live: collected / target drops that went live, 1ff7c87 OFF 0.36 -> ON 0.58; B2_all 0.29 -> 0.46). Everything else is frozen there (fresh seeds 41-45, run189c.sh, an189c.py). WIP patch refreshed with the ruled L3 gate (Tuning.bot_golden_near_min_level = 3). — 49c427a
- Area: brawl (showdown) · Owner: game-designer + gameplay-programmer · Source: WK-CD6 CD6-02
- Evidence: The Cliff drop 1,579 / 1,830 px from the two fighters, never collected; River Split 1st drop 1,783 / 1,674 px (3.6 s to grab),
  2nd 1,577 / 1,696 px. Recording `CD6_rec_showdown/sd.png` f948-1128: the live bubble sat 7 s with POGO (L3) passing 80-150 px from it at
  f1020; the stage ended on a self-KO. Uncollected drops 3 of 8.
- Do: (a) when every authored spawner is > ~900 px from the fighters' midpoint, place the drop at a synthetic midpoint snapped to open air
  above a deck (lane D: `PartyMatch.gd` / `PowerupSpawnDirector.gd`); (b) re-check CPU golden-seek reach at L3 (lane B: `InputBot.gd`).
- Accept: forced-showdown headless slice on the CD6 arenas (The Cliff, River Split, High Pasture): drop-to-fighter distance median under the
  pre-registered bar and collected share up from 63 %; one WK-93 recording with an L3 bot that takes a bubble in reach. Run (a) after
  WK-188's batch so the two don't confound.
- Status: open. Next-10 #5. Labels: **WK-189a** = the placement half (lane D + a headless slice), **WK-189b** = the L3 seek half (lane B).

### [x] WK-190 [P2][M] (CD6-03) Being dead isn't shorter on average: the 3-alive middle of a stage, not the tail — 2044882 (accepted, no lever)
- Area: brawl (pacing) · Owner: game-designer (190a) -> qa (190b A/B, only if ruled) -> gameplay-programmer · Source: WK-CD6 CD6-03 (CD5-01's
  open middle; not a WK-169 reopen: different phase, different lever)
- Evidence: dead share per human seat over 3 matches 14-38 %, median ~29 % (CD5 ~25 %); SHOWDOWN fired in 7/38 stages; first death 4.3 s in a
  10.9 s median stage (`CD6_data/m1.json`, `m2.json`, `m4.json`, `sim_stats.dead_f`).
- Impact: every Brawl session with 3+ humans; the first player out spends about a third of combat watching. P2: ghosts soften it, 1-life is
  genre-standard.
- Owner constraints: LIVES 2 default for 3+ humans is **OQ-1, an owner question only** (never an arm). No timer may end a stage.
- Split: **190a [S, design, outside the cap]** decide among restless ghosts (L2, built OFF in ab0c1a3), stronger uncredited ghost influence in
  the 3-alive phase, or accept as genre-standard with a DECISIONS entry; gate = dead share per human seat (median and worst), not tails; rule
  WK-191 in the same pass. **190b [S, headless, last in queue]** A/B only if 190a picks an arm. **190c** build per ruling.
- Accept: a DECISIONS entry (accept, with numbers) or a ruled arm that cuts the median and worst seat by a pre-registered margin with super
  share, self-KO and ghost-credited zeros inside their guardrails.
- Status: open. Next-10 #8 (190a).

### [x] WK-191 [P3][S] (CD6-04) Sudden-death duels sit outside the SHOWDOWN — prep built f88027c (OFF); A/B 190b on RIG=all in flight — attempted: T-191h FAILED on convergence (2026-11-20, switch left OFF): forced-SD recordings on MEADOW MILE, bots 2/2/3/3 (wk191h_sd) -> 3 SD showdowns, entry at unlock+7.0 s 3/3, heal bars empty at gold-live for every un-hit goat, no parking, but both fighters within reach of the telegraph by +2.0 s in only 1/3 (Long Meadow f1282); Hay Bales f699 and Stepping Bloom f2717 the pair brawled away / fuel-dry. L3 pair 0/3 by +2.0 s (2 late collects), COMBAT control 0/2: same shipped bot seek (1.25 ratio gate, p 0.5, reach/fuel guard), NOT an SD-path bug -> needs WK-189c or a re-ruled T-191h (SD motion = COMBAT motion). Evidence tools/out/rec/wk191h_*, rig patch tools/out/wk/wk191h/ — RE-CHECK on the WK-189c build (49c427a, 2026-11-20): T-191h STILL FAILS convergence, sd_showdown stays OFF. Spec rig (MEADOW MILE, bots 2/2/3/3, forcesd 2.0, seed 191; tools/out/rec/wk191h_189c_sd): 3 SD showdowns, both fighters <= 400 px of the telegraph within 2.0 s in 1/3 (f1726 yes; f699 pair brawls mid-air 600-700 px from the live gold, f741; f3070 pair mid super-exchange, P0 smashed out +0.80 s). Normal showdown on the same build (wk191h_189c_normal, seed 192): 2/3 (f1092 no). L3 pair (3/3/2/2, seed 193): 2/4. No parking (0 windows); heal bars hand off (un-hit goat empties f3108, gold live f3109; L3 pair f917 / f918). WHY 189c could not move the spec rig: forcesd revives seats 0+1 = the L2 bots, and part (b) is L3-only by ruling; all 3 SD drops were authored-spawner picks (spawner 268-892 px from the midpoint), so part (a) never fired. Misses are the pair fighting each other instead of racing the gold. Rule: tools/out/wk/wk191h/conv2.py (R 400 reproduces ed9647b's 1/3, 0/3, 0/2). Needs the director's fallback re-rule (SD motion no worse than normal showdown) or a level-agnostic seek item. — 09bde97
- Area: brawl · Owner: game-designer (ruled in WK-190a's pass) -> gameplay-programmer · Source: WK-CD6 CD6-04
- Evidence: m2 Long Meadow: after a 4-way chain (WK-181, correct), the SD duel ran 12.6 s with two ghosts and no showdown pressure (spec §5.3
  clears the showdown on SD by design); Stepping Bloom SD 6.2 s (`CD6_data/m2.json`). 2 SD stages in 38.
- Do: let SD inherit SHOWDOWN after `showdown_delay` (the revived pair is already pre-damaged Lv2), or accept with a DECISIONS line.
- Files: `PartyMatch.gd` (lane D). Accept: forced-SD eval: SHOWDOWN enters after the delay, golden drop fires, no double banner; or Won't do.
- Status: open (on deck #5).
- 190b result (2026-11-20, QA, HEAD 38c9828, RIG=all): **R1 SHIP after the pre-registered R5 resize.** Base n R5 (SP2 E_sd 0.545);
  +6 seeds/arm pooled: PRIMARY 6/73 vs 27/147 (ratio 0.45, Fisher p 0.033), E_sd 0.53, SK -1.9 pp, NS +1.0 pp, EN 73/73, BX=K6=CI=0, C 1.00,
  HW 87 %. Caveat: the 11-16 batch on the pre-WR build (3593539) saw no effect (ratio 1.00). Director rules the flip; T-191h recording owed
  (rig measures no SD-fighter motion health). `docs/audit/2026-11-20_wk190b_ab.md`

### [x] WK-66d [P2][M] (CD6-06) Dropshot courts look like their cards: SUNSET BEACH, CORAL COVE and THE DOME get their own painting — 82a7f7d
- Area: art / sports · Owner: art pipeline + art-director (grade) -> level-designer (wire) · Source: WK-CD6 CD6-06; recurring: CD1 / R-15,
  WK-98 SP-12, CD2 gap #4 (merged here, split out of WK-66)
- Evidence: SUNSET BEACH card = palms, sea, sunset (`WK-CD6_16_ds_court.png`); in game = the dark night stadium (`WK-CD6_17_ds_start_sheet.png`,
  `WK-CD6_19_ds_match_sheet.png`). All three `levels/sports/dropshot_{beach,reef,dome}.json` use `"interior_painting": "arena_stadium"`.
- Impact: every Dropshot match. Picking a court is a promise; the mode that plays best (boost 70-78 %) has the gloomiest screen. Owner sports focus.
- Split: **66d-1 [S, art, outside the cap]** three interior paintings on the WK-122 pipeline (beach / reef / dome), matched to the WK-65 cards,
  art-director grade at play zoom with the ball, net and goats over them. **66d-2 [S]** wire `interior_painting` per level; rendered check.
  Stopgap only if 66d-1 fails twice: re-art the three cards to the stadium they are.
- Accept: rendered 1080p stills of each court at kickoff and mid-rally: the court reads as its card (blind read "beach" / "reef" / "dome"),
  ball and net contrast held (ball vs painting), no letterbox; art-director Ship.
- Status: open. Next-10 #4.

### [x] WK-192 [P2][S] (CD6-08) The Dropshot end card doesn't add up (a point with no scorer) — ac6fe24
- **Re-rank #12: P3 -> P2, Next-10 #5. Seen twice.** CD7: BLUE 6 but the rows sum to 4 + 1 = 5 (`tools/out/wk/WK-CD7_ds1_end_b.png`,
  `CD7_data/ds1.json`). Rocketball's card does add up (`WK-CD7_rb1_end_b.png`), so the gap is Dropshot-only.
- Area: sports (end screen) · Owner: gameplay-programmer + ui-ux · Source: WK-CD6 CD6-08
- Evidence: BLUE 4 but BLUE's POINTS column sums to 3; point 5 had `scorer_idx -1` (`CD6_data/ds1.json`, `WK-CD6_18_ds_end.png`).
- Do: credit the last toucher of the scoring team (lane S, `SportsMode.gd`), or add a "TEAM" row under the player rows (lane V).
- Accept: a forced unscored point (eval) -> the end card columns sum to the score.
- Status: open. Next-10 #5 (re-rank #12).

### [x] WK-193 [P2][S] (CD6-09) QUIT TO MENU drops every joined player, so switching modes means rejoining — 4eac642
- **Re-rank #12: P3 -> P2, bundled with WK-203 (CD7-03), Next-10 #3.** Re-seen at CD7: P2 and P3 had to rejoin for Dropshot
  (`tools/out/wk/WK-CD7_24_ds_lobby_entry.png`). A hold-B exit from a lobby with an unjoined pad does keep the roster (CC-4.7's intent). One
  ui-ux call rules both doors ("don't make the couch re-seat").
- Area: menus (lobby) · Owner: ui-ux-designer (call) -> gameplay-programmer · Source: WK-CD6 CD6-09
- Evidence: after a 3-device Brawl, B,B -> mode select -> DROPSHOT: only the confirming pad was seated (`WK-CD6_14_ds_lobby.png`).
- Not a duplicate: WK-144 (2e406dc) chose "lobby cleared" on QUIT TO MENU per CC-4.7, and WK-07 keeps the lobby only for CHANGE SETUP /
  REMATCH. This partly reverses WK-144, so ui-ux rules first (CC-4.7 amendment if adopted).
- Do (if ruled): keep joined devices (not goat picks) on QUIT TO MENU; clear them on QUIT TO TITLE. Disconnect rules (WK-166) still apply.
- Files: `HerdLobby.gd`, `LobbySlot.gd`, ShellRoot entry (lane L). Accept: 3 devices joined -> QUIT TO MENU -> another mode: all three seated,
  picks cleared; QUIT TO TITLE clears; a pad unplugged meanwhile returns as DISCONNECTED.
- Status: open. Next-10 #3 with WK-203 (re-rank #12).

- Spec APPROVED by director 2026-11-20: docs/specs/wk203_couch_stays_seated_2026-11-20.md (df7612e) — build part 1 (shell+lobby) then part 2 (end cards); QA = the spec's 20-check list.
### [x] WK-194 [P3][S] (CD6-10) The world shows through behind the WINNER! title — 2ad8b75, bd82551
- Area: menus (end screens) · Owner: ui-ux-designer · Source: WK-CD6 CD6-10
- Evidence: a pink deck strip cuts through "WINNER!" (`WK-CD6_07_m1_end.png`); a flying goat sits behind the score panel
  (`WK-CD6_08_m2_end_after_mash.png`, `WK-CD6_11_m4_end.png`).
- Do: a stronger dim / blur of the arena behind the victory layer (or freeze the camera off the decks). Files: `VictoryScreen.gd` (lane V).
- Accept: three end-screen stills on busy arenas: title and panel read clean; ui-ux Ship.
- Status: open (on deck #2).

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

### [x] WK-CD7 [P1][M] Creative-director cold playthrough #7 (recurring) — f97899d
- **Done f97899d** (`docs/audit/2026-11-20_cd7_playthrough.md`): **SHIP**; no P0/P1; CD7-01..11 filed at re-rank #12 as WK-201..211. Scope
  items 2 (golden race after 189) and the WK-191 SD duels were not judged (WK-189 forced off; 189c/191/196 landed mid-session): carried to WK-CD8.
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #12 · Area: all
- When: after WK-175d (WR ON in Brawl) + WK-187 + WK-188 + WK-66d land, or ~6 deliverables, whichever comes first.
- How: pinned snapshot, own port, HumanSim5g unchanged so numbers compare with CD3-CD6.
- Scope (CD6's closing note: hands, ears and a GPU are what remain, so cover what changed):
  1. **WK-175 live:** re-ask Q2 in natural Brawl play (wall-pay ding/flare, blocked tok); if WK-175e has shipped, Q4 in Rocketball with the arc.
  2. **Golden race after WK-188 / WK-189:** grab timing, holder-wins share, uncollected drops (CD6: 0.3 s, 5/5, 3/8).
  3. **Dead share per human seat** after WK-190's ruling (CD6 median ~29 %, worst 38 %).
  4. **Rocketball as a mode** (CD6 played it only for the WK-175 check) with the WK-183 fuel arc; Dropshot courts after WK-66d.
  5. **End screens under mashing** after WK-187 (CD6: REMATCH 2.2 s after the winning KO), WK-194 if landed.
  6. Audio re-measure: ceiling clusters (CD6 7 per 76 s), refuel ding share.
- Accept: findings doc in `docs/audit/`, every finding mapped to a WK id, then producer re-rank #12.
- Status: done f97899d; triaged at re-rank #12.

### [x] WK-195 [P2][S] Possible damage carry-over on REMATCH: P3's card shows HURT! right after a rematch (WK-187 re-grade watch) — 02a5fae
- Source: docs/audit/2026-11-16_wk187_ux.md Re-grade, tools/out/wk/WK-187b_brawl_rematch_goats_back.png. Check whether damage / the
  HURT! sticker state resets on REMATCH before combat; if it carries over it's a fairness bug. qa repro first (eval damage on all seats
  at REMATCH), then gameplay-programmer.
- Status 2026-11-20 (qa): NOT REPRODUCED -> recommend close as not-a-bug, no programmer work. 4 rendered REMATCHes on 9102 (forced KO,
  natural KO, damaged winner, pad-A press) with seats at Lv1/Lv2 at MATCH_END (incl. P3 HURT! twice): a per-frame monitor shows every
  seat damage_level 0 + every card sticker hidden on the FIRST rendered STAGE_INTRO frame and through COUNTDOWN (0 bad frames of ~2000).
  Reset path: rematch -> _start_match -> _begin_stage -> Player.respawn (Player.gd:2037) + MatchHUD poll -> set_danger(0). The WK-187b
  frame is mid-COMBAT (PUFF's tank drained, no intro card), so that HURT! was a real in-match hit on an idle seat.
  Evidence: docs/audit/2026-11-20_wk195_repro.md, tools/out/wk/WK-195_*.png + *_framelog.json.

### [x] WK-196 [P2][S] Sports kickoff: faded goats nearly vanish on light court paintings — f3dbf9d
- Area: sports / VFX · Owner: gameplay-programmer · Source: docs/audit/2026-11-20_wk66d_art_grade.md (out-of-scope note)
- Evidence: `tools/out/wk/WK-66d_reef_kickoff.png`: Billy brown on khaki rock, P1 pink into salmon coral while the kickoff freeze fades goats.
- Do: keep the outline at full opacity during the kickoff fade, or floor the fade alpha at >= 0.75 (constant in Tuning.gd).
- Accept: rendered kickoff stills on all 3 Dropshot courts + one soccer court: every goat trackable; art-director or ui-ux nod.

- Accept reviewer gate: DIRECTOR graded from tools/out/wk/WK-196_goat_crops_sheet.png (2026-11-20) — all 4 goats trackable on reef/beach/dome/soccer at the 0.785 trough vs washed-out at 0.44; no separate art-director pass (unambiguous). Open: pulse 0.75-1.0 not watched in motion -> CD7/next CD to judge whether the 'not live yet' cue is too subtle; brawl keeps 0.35 (re-file if a CD flags brawl backdrops).
### [x] WK-197 [P3][S] "SPIKE IT OVER THE NET" tip banner low-contrast on the SUNSET BEACH sky — 837a021
- Area: UI · Owner: ui-ux-designer -> gameplay-programmer · Source: docs/audit/2026-11-20_wk66d_art_grade.md
- Evidence: `tools/out/wk/WK-66d_beach_kickoff.png` (khaki banner over the peach sky).
- Do: give the tip banner the cream panel-kit backing/outline (WK-34/35 look) so it reads on any painting.
- Accept: rendered on beach/reef/dome kickoff; ui-ux Ship.

### [~] WK-198 [P3][S] Dropshot net reads as a thin chain-link post, not the chunky white volleyball net on the court cards — attempted: two tuning passes; chunkier v2 still blind-reads 'lattice tower' at 480 px, beach mesh weak; WIP docs/wip/WK-198_wip_2026-11-20.patch -> WK-198b
- Area: art / sports · Owner: art pipeline + art-director · Source: docs/audit/2026-11-20_wk66d_art_grade.md (belongs to WK-66a's net art)
- Evidence: every `tools/out/wk/WK-66d_*` still vs the WK-65 Dropshot court cards.
- Do: re-art the net body to the card's chunky white tape + mesh, same collider.
- Accept: 1080p stills on all 3 courts; blind read "volleyball net"; art-director Ship.

### [x] WK-199 [P3][S] Victory/SportsVictory focus moves are silent; remaining `ui_click` users (row-ready pop, StageIntroCard, Cannon, KeyToken) — 07dd25a
- Area: audio / UI · Owner: gameplay-programmer + sound-designer · Source: WK-45 report (71ad7fe)
- Do: route end-screen focus moves through `AudioManager.play_ui("ui_move")`; decide per remaining `ui_click` site (keep, or a WK-45 id).
- Accept: eval `last_sfx` on VictoryScreen + SportsVictory focus moves; no `ui_click` left on menu paths.

### [x] WK-200 [P3][S] Lobby "that's me" ping is silent — 07dd25a
- Area: audio / lobby · Owner: sound-designer · Source: WK-45 report (71ad7fe)
- Accept: the ping sets a distinct `last_sfx`; the pinged seat's pitch matches its join pitch.

### [x] WK-198b [P3][S] Dropshot net as a hanging CURTAIN, not a framed column (WK-198 follow-up) — b5d7356
- Area: art / sports · Owner: art pipeline + art-director · Source: WK-198 attempt (brief docs/briefs/WK-198_dropshot_net.md "as built"; stills
  tools/out/wk/WK-198_*.png; WIP docs/wip/WK-198_wip_2026-11-20.patch has the chunky rope mesh + v2 frame + SportsNetArt slicing)
- Why: the 30x490 collider forces a tall column; two full-height posts + diagonal mesh read as a truss/lattice tower (blind read on old AND v2).
- Do: drop the full-height posts; fat stitched top band + knobs, soft rope-mesh curtain hanging to a weighted bottom hem; pure-white cords on
  every court (brightness, not just outline); keep the collider; DOME gap glow kept. Reuse the WIP mesh tile if it helps.
- Accept: fresh-agent blind read of 480 px thumbnails says "net" / "volleyball net" on all 3 courts; art-director Ship.

### [x] WK-198c [P3][S] Net polish from the WK-198b grade + move CURTAIN_* to Tuning — 0492146
- Source: docs/audit/2026-11-20_wk198b_art_grade.md (optional polish). Hem: light body ~14 wpx, round end weights ~1.5x hem height, overlap
  hem 3-4 wpx over the curtain; Dropshot-only cord mid-tones toward L >= 230. Move `CURTAIN_*` display constants from SportsNetArt.gd into
  Tuning.gd. Gameplay note: band draws 140 wpx vs 30 wpx collider (goats "on a knob end" slide off) -> game-designer call.

## Re-rank #12 filings (WK-CD7, `docs/audit/2026-11-20_cd7_playthrough.md`)
CD7 played the 8b8c055 tree on a real GPU, with WK-189 forced off. It did **not** judge WK-189c, WK-191 (SD showdown ON) or WK-196, which
landed mid-session, so those watches carry to WK-CD8. Evidence paths are under `tools/out/wk/` unless stated. "§" = the audit's section.

### [~] WK-201 [P2][S+S] (CD7-01) Rocketball THE BOWL: a third of goals drop in as the kickoff gates lift — attempted: 201b B2 (lift on first touch, 0.75 s fallback) failed prereg bars: F pooled 3.8->1.7 % (<=1 % on 2/9 blocks), lift median 0.60 s, fallback 43 %; carried free goals 21/23->0 but fallback re-creates loose-ball goals. Built OFF (5a64eef), spec §8 (46168f7) -> WK-201c design
- Area: sports (rules) · Owner: game-designer (bar + ruling) -> gameplay-programmer · Source: WK-CD7 CD7-01; promotes the CD5-03 watch
  (re-rank #10, parked in WK-164's batch) and WK-109's unexplained THE BOX gate-drop goals
- Evidence: `CD7_data/rb1.json` `round_stats.length_s`: 4 of 11 goals at 3.60 / 3.65 / 4.02 / 4.06 s, i.e. 0.1-0.56 s after the 3.5 s
  gate open (`WK-CD7_83_rb_gate.png`); median point 6.0 s. CENTER PITCH: CD5 4/19 within 1 s of the open; WK-131 A/B 2.8 % kickoff goals.
  Mechanism (CD7 read): the bowl floor rolls the ball back to the middle and it sits against a closed boom when it lifts. n = 1 match.
- Impact: every Rocketball match on THE BOWL; "we didn't do anything and it went in" is the cheapest-feeling way to lose a point, in the
  owner's favourite mode.
- Do: **201a [S, headless]** run the WK-131 kickoff-goal measure per court (CENTER PITCH, THE BOWL, LONG HAUL, THE BOX + the unlockable
  courts), human-style seats, game time; pre-register the bar first. Stop if every court is under 10 %. **201b [S]** on the failing courts,
  A/B the CD5-03 candidates: slow a ball pinned against a closed gate, a longer boom-lift, or a per-court kickoff offset. DECISIONS entry.
  The own-goal half of CD7-01 is in WK-164 (K1 keeper rework), not here.
- Files: `SportsMode.gd`, the WK-131 `Tuning.gd` block, maybe `levels/sports/the_bowl.json` (lane S).
- Accept: < 10 % of goals within 1 s of the gate open on every court (A0-repeat control), rally median 8-20 s, goal -> GO restart
  <= 2.8 s, a WK-93 recording of 3 BOWL kickoffs looked at.
- Status: open. Next-10 #2; 201a = headless #1 after WK-90 step 1.

### [x] WK-202 [P2][S] (CD7-02) FLIGHT SCHOOL course 3: the objective panel hides the goat at spawn and its sentence is cut off — ce6b094
- Area: trials (UI) · Owner: ui-ux-designer -> gameplay-programmer · Source: WK-CD7 CD7-02
- Evidence: `WK-CD7_55_c3_start.png` (looked at by the producer too): the panel "FLY TILL YOUR TANK IS LOW, THEN [X]" sits bottom-centre
  over the start deck; only the P1 pip pokes out above it. Course 2 has the panel brushing the goat (`WK-CD7_51_fs_fly_36.png`). The copy
  is `levels/courses/tut_03_sky_ladder.json` `"hint": "FLY TILL YOUR TANK IS LOW, THEN  X / K"`, so the sentence ends on the glyph.
  Cause: WK-87 (843c6c2) docks the panel away from goal rings at the top, which puts it on the spawn on vertical courses.
- Impact: every newcomer, on the first circuit, on the course that teaches the low-fuel super. The thing it teaches (your goat, your tank)
  is behind the instruction.
- Do: when the goal is at the top, dock the panel in the top corner opposite the HUD card, or nudge it clear of the spawn (CC-8 safe area),
  keeping WK-87 (never over the goal) and WK-158 (no mid-course jump). Copy: "FLY UNTIL YOUR TANK IS LOW, THEN PRESS [X]" (check the
  other `tut_*.json` hints for the same pattern).
- Files: `src/ui/TrialsHUD.gd`, `levels/courses/tut_*.json` (lane T).
- Accept: 1080p start stills of all 9 FLIGHT SCHOOL courses, keyboard and pad glyphs: no panel over the goat, its deck or the goal; every
  hint reads as a full sentence; ui-ux Ship.
- Status: open. Next-10 #1.

### [x] WK-203 [P2][S] (CD7-03) Changing court after a match makes every player re-lock (CC-10.1) — 4eac642
- Area: menus (lobby / end cards) · Owner: ui-ux-designer (call) -> gameplay-programmer · Source: WK-CD7 CD7-03
- Evidence: sports end card -> CHANGE SETUP lands in the lobby with every seat un-readied, all three on "LOCK IN"
  (`WK-CD7_31_change_setup.png`). SUNSET BEACH -> CORAL COVE took A + A + A + Enter from three people, Start, ->, A. CC-10.1 asks for
  CHANGE ARENA in <= 2 presses, and neither end card has a CHANGE ARENA / CHANGE COURT button.
- Impact: every couch that wants "same teams, another court" (the most natural sports follow-up) puts its drinks down.
- Do: ui-ux picks one, in the same call as WK-193: (a) CHANGE SETUP returns with seats still READY and the READY TO FIGHT! band up, so one
  Start reaches court/arena select (the Smash CSS convention); or (b) a CHANGE COURT / CHANGE ARENA button on both end cards that goes
  straight to court select with the lobby untouched.
- Files: `HerdLobby.gd`, `LobbySlot.gd` (lane L); end-card buttons in `VictoryScreen.gd` / `SportsVictory.gd` if (b) (lane V).
- Accept: from a Brawl and a sports end card, a 3-device couch reaches a different arena/court in <= 2 presses with teams and goats kept;
  the READY state never lets a stale device start a match; ui-ux Ship.
- Status: open. Next-10 #3, bundled with WK-193.

- Spec APPROVED by director 2026-11-20: docs/specs/wk203_couch_stays_seated_2026-11-20.md (df7612e) — build part 1 (shell+lobby) then part 2 (end cards); QA = the spec's 20-check list.
### [x] WK-204 [P3][S] (CD7-04) Super-aim "!" markers pile up on the goats they warn about — 39194f5
- Area: brawl (readability) · Owner: art-director (call) -> gameplay-programmer · Source: WK-CD7 CD7-04 (Pillar 5, readable chaos)
- Evidence: `tools/out/rec/CD7_brawl_wrecking/` frames 140 and 146 (`sheet.png` cell f146, t 4.77 s): three attacker-coloured "!" (pink,
  green, yellow), ~80 px each at 1080p against ~70 px goats, on and around the two targets; Pogo half under two of them. Related: a ghost's
  BAAA! splat covers the "FLOAT" word of the P3 ghost legend (`WK-CD7_m1_c008_L4.png`).
- Impact: the scrums where the super matters most; one "!" (WK-26) is a great read, three hide the goats.
- Do: two or more markers on one goat merge into one "!" with coloured attacker pips; otherwise shrink/offset them on a ring around the
  target and never over a goat body. Keep the BAAA! splat off the ghost legend.
- Files: `src/ui/LivingCues.gd`, `src/ui/TargetBang.gd`, WK-26 `Tuning.gd` block (lane C).
- Accept: a WK-93 recording with 3 aimers on one target: one marker per target, no marker over any goat body in any frame (frame check),
  attacker colours still readable; art-director Ship.
- Status: open. Next-10 #8.

### [x] WK-205 [P3][S design, M build] (CD7-05) Dropshot: humans invade, the CPUs stay home; decide which game it is — 731973b
- Area: sports (design) · Owner: game-designer (ruling) -> gameplay-programmer (lane B or S per ruling) · Source: WK-CD7 CD7-05
- Evidence: SideProbe on THE DOME (`CD7_data/SideProbe.gd.txt`, ~20 s): time on the enemy half P1 29 %, P2 45 %, P3 51 %, CPU 0 %. On SUNSET
  BEACH BLUE's P2 scored 4 of 6 by flying over and spiking into RED's floor (`WK-CD7_ds1_c001_L0.png`, `WK-CD7_39_dome_burst_sheet.png`,
  and `WK-CD7_30_ds_burst_sheet.png` frames 3-8). CPUs never cross (`tools/out/rec/CD7_dropshot_reef/sheet.png`; also WK-164 K5).
- Impact: the taught rule is "SPIKE IT OVER THE NET"; the play that wins is invading. A newcomer who follows the tip loses to the friend
  who doesn't, and CPU teammates play the other game. Fun either way (CD), hence P3.
- Do: **205a [S, design, outside the cap]** rule one: accept invasion (tip "SMASH IT INTO THEIR FLOOR", CPUs invade too) or make the half
  matter (no refuel bounces on the enemy floor, or a taller curtain with an upper window). Gate = enemy-half time per seat. Run
  `scope-check` if the ruling adds a rule. **205b [M]** build per ruling.
- Accept: DECISIONS entry; after 205b, enemy-half time per seat inside the ruled band for humans and CPUs alike (SideProbe on 3 courts),
  rally median 8-20 s.
- Status: open. Next-10 #9 (205a).

### [x] WK-206 [P3][S] (CD7-06 + WK-189c G2) Brawl self-KO creep after WR and 189c: log what precedes each self-KO — fbf534a
- Area: brawl (economy / bots) · Owner: qa-playtester -> game-designer · Source: WK-CD7 CD7-06; DECISIONS 2026-11-20 WK-191 watch (G2 self-KO
  +5.6 pts from 189c)
- Evidence: CD7 human self-KO share 22 % (11/49; m1 27 %, m2 16 %) vs CD6 17 %, CD5 16 %; 2 opening self-KOs (1.3 s, 2.6 s) (§ Re-judge,
  MEADOW MILE table). First CD pass with WK-175 WR ON in Brawl (2c06fb6). WK-189c confirmatory run: bot self-KO 0.149 -> 0.205 (inside its
  +0.10 guardrail). Two shipped changes, one symptom, small n each.
- Impact: dying to yourself is the least fun death; if WR is removing the refuel a reckless driver needs near walls, couches feel it.
- Do: one headless HumanSim + bot Brawl batch on HEAD (WR ON, 189c, SD showdown ON) with WR-off and A0-repeat arms: per self-KO log
  fuel-at-death, blocked wall contacts (`refunds_blocked_rearm_wall`) and golden-seek state in the 3 s before.
- Accept: a short audit with the numbers. Act (new item) only if blocked wall contacts precede > 25 % of human self-KOs, or the self-KO share
  is above OFF by more than the A0-repeat spread; otherwise close as watch-cleared.
- Status: open. Next-10 #10; headless #3.
- **Re-rank #13: CD8-06 + CD8-08 folded in; Next-10 #10, headless #2.** CD8 baseline: human self-KO 23 % (5/22, CD7 22 %); both opening
  self-KOs were THE ASCENT's lid (that cause is WK-222, exclude it from this batch's read). Add to the same batch:
  (a) **CD8-06** SD end-by-self per bot level: `CD8_sd_forced` 8 forced SDs, ended by self 4/8, SD showdown 2/8, golden drops collected 0/2
  (`tools/out/rec/CD8_sd_forced/sd4_key.png`). Act (new bot item: Lv2 pre-damage + recovery) only if L3 pairs also self-KO out of > 1/3 of SDs.
  (b) **CD8-08** human waits per circuit, SCRAPWORKS included: CD8 median wait 9.8 s (CD7 5.2 s), max 19.8 s, n=13; two-alive tails BUMPER
  GAUNTLET 18.6 s, FIRST HAMMER 14.5 s, HAMMER AND SWING 11.3 s (`tools/out/wk/CD8_data/m1.json`). Report against WK-190's spectator gate
  (median <= 6 s, p90 <= 13 s, > 15 s <= 5 %, max <= 30 s); a circuit outside it gets its own item.
- **Re-rank #14: CD9-02 folded in; Next-10 #7, headless #4 (slot-filler: it has no deps).** CD9 answers (b) for two circuits: SCRAPWORKS
  n=17 median 4.3 s / max 10.0 s, HIGH WIRE n=28 median 4.9 / 13.0 s, 0 over 15 s (inside WK-190's gate), so the batch reports waits for
  MEADOW MILE, FOUNDRY and MAYHEM only. (a) SD: 1 natural SD in 36 CD9 stages, no SD showdown seen; keep the per-level read.
  (c) **CD9-02, new:** holding FLY from an open-sky spawn flies a newcomer off the top in ~3.3 s. HIGH WIRE `m3.json`: uncredited `top`
  ring-outs at GAUNTLET RIDGE (P1 3.3 s, P2 3.5 s) and SKY STONES (P1 3.3 s), 3 of 51 human starts; HIGH WIRE human self-KO 32 % (13/40) vs
  SCRAPWORKS 12 % (3/26) in the same session (`tools/out/wk/CD9_data/m1.json`, `m3.json`). A full tank flown straight up climbs ~2,430 px in
  3.1 s (`CD9_data/sky.py.txt`); CD9 counts **23 Brawl arenas** with `bounds.top` 2,410-2,710 px above an open seat-0-3 spawn (GANTRY CLIMB /
  WRECKING TOWERS 2,410, GRASSY EXPANSE 2,450, much of MEADOW MILE and HIGH WIRE 2,530-2,650; the per-arena list was not saved, re-derive it
  from the JSON). Log uncredited top ring-outs < 4 s from stage start per arena. Act (lane Lv, new item per batch of arenas): raise
  `bounds.top` past a full-tank climb or cover the spawn, as WK-222 did for 5 gravity arenas. No code; a visible lid stays off the table
  (owner 2026-07-18). (d) Report-only: super-as-last-hit share of credited KOs (CD9 50 % / 50 %, CD8 62 %, CD7 57 %).
- **Re-rank #15: CD10-03 + CD10-06 folded; Next-10 #9 (headless slot-filler).** (e) **CD10-03, new:** SCRAPWORKS (`tools/out/wk/CD10_data/
  m1.json`): three 16.2 s two-alive tails (BUMPER GAUNTLET, MOVING YARD, GANTRY CLIMB) + 11.2 s WRECKING TOWERS, each a CPU (CHIVO, L2, dead
  1 % of live time) vs human duel; human waits median 9.4 s / max 26.6 s, 7 over 15 s, outside WK-190's gate (HIGH WIRE, same session: 2.8 /
  13.7 s, 0 over 15). Log two-alive tail length per arena and whether a CPU is in the duel. Act (new item: the L2 endgame closes, or showdown
  pressure starts earlier when a CPU is in the duel) only if CPU duels reach the 16 s cap more often than human-human duels. (d) now
  reports super-last share per circuit (**CD10-06:** SCRAPWORKS 14/26 = 54 %, HIGH WIRE 12/30 = 40 %, pooled 46 %; CD9 50, CD8 62, CD7 57);
  if HIGH WIRE stays near 40 %, list what finishes instead (bounce smashes into the void on thin-platform arenas?). (c) CD10: HIGH WIRE 0
  uncredited top ring-outs in 14 stages (CD9 3 / 17), SCRAPWORKS 1 (CRUSHER ROW 3.4 s): keep the per-arena log; the act line stands.

### [ ] WK-207 [P3][M] (CD7-07) Two art seams: steel movers in the toy meadow, beach sand tiles under the dome
- Area: art · Owner: art-director -> art pipeline -> level-designer (wire) · Source: WK-CD7 CD7-07
- Evidence: MEADOW CAROUSEL's mover is a dark steel slab on a thin grey rail across a sunny meadow (`WK-CD7_m1_c006_L0.png`, the rail in
  `WK-CD7_22_quit_tap.png`); STATUS 2026-07-19 already lists "meadow_bloom" art for carousel/windmill/hay as optional. Dropshot floor tiles
  are the same cream sand slabs on CORAL COVE and THE DOME (`WK-CD7_33_reef_kickoff.png`, `WK-CD7_38_dome_kickoff.png`).
- Split: **207a [S]** grass-and-wood skin for the meadow movers. **207b [S]** per-court tile skins (boardwalk for the reef, padded
  sports-floor for the dome), crack states kept readable (WK-66's accept).
- Accept: 1080p stills at play zoom; tiles still read as crackable; art-director Ship.
- Status: open. On deck #8.

### [x] WK-208 [P3][S] (RULED (a) 2026-11-21, 6395654: trim kept; KO>countdown bar retired as a window artifact) (CD7-08) Audio watch: on the busier gameplay_3 track the KO, countdown and super stings sit closer to the music — attempted: 6395654 per-track music trim shipped (g2 -1 / g3 -3 / g4 -2.5 dB; share spread 1.9 dB); KO>countdown rise NOT met on any track incl. gameplay_1 (the countdown window measures the GO over the quiet between-stage bed), super >= +6 met g1/g2/g4, g3 2 of 3 seeds; producer to rescope (see Status)
- Area: audio · Owner: sound-designer · Source: WK-CD7 CD7-08; carries the CD6 ceiling-cluster watch (WK-45's re-measure)
- Evidence: `tools/out/rec/CD7_brawl_wrecking/audio.wav` via `measure_run.py`: KO +7.5 LU (n=3), countdown +7.4 LU (n=2), super median
  +4.4 LU (n=12) vs CD6 +9.7 / +8.4 / +7.6 on gameplay_1; music share in combat -4.8 dB (CD6 -10.9), Dropshot -1.7 dB; ceiling clusters 6 in
  34 s (CD6 7 in 76 s). Music gain unchanged (-9.8 / -9.6 dB); the track is denser (§ Audio).
- Do: measure music share per gameplay track (offline, existing recordings first). If a track sits ~6 dB hotter, trim its bus send or duck
  music 2-3 dB on `super_fired` / `killed`, so WK-170's ordering (KO above countdown) holds on every track.
- Accept: per-track table; KO > countdown and super median >= +6 LU on every gameplay track in one recording each. Still unheard by a human.
- Status: attempted 2026-11-21 (sound-designer), 6395654. Unheard by a human (owner listen list item 5).
  - Offline (`trackshare.py`, the measure_run method plus whole-track ID; 29 de-duplicated brawl recordings since WK-170): super median >= +6
    on g1 0/2 recordings, g2 3/7, g3 0/6, g4 8/14 (6 of those 8 are the WK-204 / WK-220 aim-scrum fixture). KO rise > countdown rise holds on g1 0/2,
    g2 1/7, g3 4/6, g4 6/14. So the CD7 gap was not specific to g3. g3 IS ~3-4 dB hotter in music share on the same arena (Bumper
    Gauntlet g3 -4.6 / -6.9 dB vs g1/g2/g4 -7.8..-10.0); file loudness g1 -15.5 / g2 -14.6 / g3 -12.9 / g4 -13.0 LUFS.
  - Shipped: `Tuning.wk208_music_track_db` = [0, -1, -3, -2.5] (level-match to g1). QA fixture: `record_match.ps1 -Music N [-NoMusicTrim]`.
  - Re-measure, Wrecking Yard, bots 2,2,3,3, 45 s (runs are NOT deterministic even on one seed, so these are not paired A/Bs):

    | rec | music gain vs file | share | KO rise | countdown rise | super median | abs peak M: KO / countdown |
    |---|---|---|---|---|---|---|
    | g3 untrimmed s71 | -9.9 | -6.1 | +7.8 (n11) | +6.0 | +6.4 (n13) | -10.6 / -15.9 |
    | g1 s71 | -10.3 | -8.7 | +5.7 (n12) | +8.1 | +8.2 (n19) | -10.8 / -16.8 |
    | g2 s71 | -10.8 | -8.3 | +7.9 (n11) | +8.7 | +6.5 (n17) | -10.7 / -16.5 |
    | g3 s71 / s72 / s73 | -12.8 / -13.5 / -13.2 | -7.7 / -8.8 / -7.8 | +5.1 / +5.4 / +6.8 | +8.8 / +8.2 / +8.5 | +4.9 / +7.2 / +7.5 | -10.7..-10.8 / -16.6 |
    | g4 s71 | -13.7 | -9.6 | +7.0 (n10) | +8.8 | +8.8 (n15) | -10.7 / -16.5 |

  - NOT met: KO rise > countdown rise fails on every track, gameplay_1 (untouched) included. The brawl COUNTDOWN phase lasts ~1.0 s, so
    measure_run's 1.5 s "countdown" window peaks on the GO (+1.2..+1.5 s) over the ~-25 LUFS between-stage bed. That rise is now ~+8..+9 LU
    on every track. The trim made it uniform: g3 went from +6.0 to +8.8 because the music no longer masks the GO. In absolute momentary
    level the KO beats the countdown/GO by ~6 LU on every run. The KO rise is what fell since CD6 (+9.7 -> ~+5..+8): the combat bed is busier
    (13-19 supers + 30-44 smashes per 45 s), on every track. Super >= +6: g1/g2/g4 yes; g3 2 of 3 seeds (the miss had 19 supers, mostly
    clustered; isolated supers rise +7.7..+10.9).
  - Next (producer / director call, not done unheard): (a) accept the absolute ordering as WK-170's "cue < payoff"; or (b) GO_DB -3 -> -6
    (GO rise ~+5.5, still under 2 of 4 KO medians); or (c) SFX bus -4.5 -> -6 dB so the busy bed drops under the Stingers payoffs.
    A music duck on super_fired / killed hardly moves these rises (music is -8..-10 dB of the combat mix), so it was not added.

### [x] WK-209 [P3][S] REPRODUCED 2026-12-07 9/9 by another route (any other device input while the confirm is held steals the auto-join: ModeSelect.gd:131 reads InputRouter.last_device_key on RELEASE; fix = record the device on press; tools/out/wk/WK-209_recheck/RESULTS.md) (CD7-09) Once, the device that confirmed the mode card was not auto-joined (CC-4.8) — ca2b67a
- Area: menus (lobby) · Owner: qa-playtester (repro) -> gameplay-programmer · Source: WK-CD7 CD7-09
- Evidence: route CORAL COVE -> keyboard pause -> CHANGE SETUP -> THE DOME -> pad pause -> hold QUIT TO MENU -> -> (wrap) -> A on TRIALS:
  Trials lobby came up empty; SfxLog shows `ui_all_ready` x3 at lobby entry before any press (`CD7_data/`); next presses seated P1 = pad 1,
  P2 = keyboard, P3 = pad 0 (`WK-CD7_41_rb_courts.png`, `WK-CD7_42_trials_lobby_p3lock.png`). Two repro attempts auto-joined correctly
  (`WK-CD7_46_trials_entry_after_sports.png`, `WK-CD7_47_trials_entry_after_changesetup.png`). Regression candidate vs WK-125 (bbe6996).
- Do: repro the exact path (CHANGE SETUP from a keyboard-owned sports pause, QUIT TO MENU from a pad, a different mode). The stray
  all-ready sting suggests a stale lobby restore. Fix only if it reproduces; may share code with WK-193/203.
- Accept: the exact path 3x: confirming device seated as P1, no `ui_all_ready` at entry. Or close as not reproduced with the repro log.
- Status: open (unverified). On deck #7. Re-rank #13: CD8 saw auto-join work on 5 of 5 mode entries (lobby logs), but not on the exact path
  above; still needs the 3x repro or a not-reproduced close. On deck #4, lane L after WK-225.
- Re-rank #17: Next-10 #6, paired with the CD11 nit (an unseated keyboard's ESC opened "PAUSED · P1" in a 2-pad Trials run and pad 0
  could not drive it; not re-checked by CD12 or CD13). qa-playtester, rendered, exact paths 3x each; close or file with evidence.

### [x] WK-210 [P2][S] (CD7-10 + CD8-11) Trials framing: the goat is a speck on tall courses and was off-screen once at a course start — 7c5d5a1
- Area: trials (camera) · Owner: gameplay-programmer (+ game-designer) · Source: WK-CD7 CD7-10
- Evidence: courses 2-3 the goat is ~20 px tall at 720p, ~30 px at 1080p (`WK-CD7_53_c2_super.png`); FUEL LINE start framed the pads and
  goal with the goat as an edge bubble off the left (`WK-CD7_67_course_02_fuel_line_start.png`).
- Constraint: camera is the owner's most repeated pain (`docs/feedback/owner_2026-07-10_camera_rules.md`). Check the rules first; any change
  needs a WK-93 before/after and a DECISIONS entry (same as WK-152, which is parked on the owner).
- Do: frame the goat first and the goal second for the first second of a course; consider a zoom floor on vertical courses.
- Accept: start stills of all 9 FLIGHT SCHOOL courses + FUEL LINE: goat on screen and >= ~45 px at 1080p; goal still framed after 1 s; WK-93
  recording of one vertical course.
- Status: open. On deck #6. If the off-screen start reproduces, raise to P2 (camera loses a player).
  2026-11-20: the ORBIT off-screen start (WK-215) was camera bounds ignoring planet bodies - fixed 597f74b. The zoom half stays
  open and also costs WK-214: at zoom <= 0.2 (Cannon School, Double Barrel) 3-4P name tags dim per WK-150 (no room on screen).
- **Re-rank #13: P3 -> P2, Next-10 #6 (CD8-11 folded in; third sighting).** Goats ~12-15 px tall at 720p on FS2/FS3
  (`tools/out/wk/WK-CD8_45_fs2_sheet.png`, `WK-CD8_47_fs3_sheet.png`); FS3 start puts the goats on the bottom edge with their tags clipped
  (`WK-CD8_46_fs3_start_b.png`). **Co-op bonk:** on SKY LADDER, P2 climbing straight up under P1 bounced off P1's underside repeatedly and
  could not climb until offset sideways (`WK-CD8_48_fs3_sheet.png`, `tools/out/wk/CD8_data/p2ladder.py.txt`). CD direction: in Trials co-op,
  goats pass through each other (head-bounce is a versus mechanic). That half is the same root as WK-123b (player-vs-player contact in
  Trials); split it there if it needs `Player.gd` / `TrialsMode.gd` code rather than holding up the camera half.
- Accept (added): FS3 start still with both tags fully on screen; a 2P co-op SKY LADDER run where P2 climbing under P1 is not blocked.
- **Done 7c5d5a1 (gameplay-programmer).** Results:
  - Trials floor 0.45 (goat ~48 px at 1080p).
  - FS start stills, before -> after:
    - goat px at BOUNCE!: FF 82 -> 82, SS 24 -> 48, SL 21 -> 48, FR 43 -> 48, TR 42 -> 48, FL 30 -> 48, ST 39 -> 48, PP 39 -> 48,
      TC 34 -> 48;
    - goat off-screen in the first stage frames: 8/9 -> 0/9.
  - Goal framed by BOUNCE!+1 s on the 6 horizontal courses. **NOT met on the 3 vertical ones (SS / SL / TC): infeasible.** A ring
    4,700 px above the goat cannot share a readable frame, so the frame leans toward it and it appears once within ~2,400 px (-> WK-210b).
  - FS3 2P: both tags on screen.
  - Co-op pass-through is in Player._handle_smashes, scoped to Trials: SKY LADDER 3 head-bounce contacts -> 0.
  - Evidence: `tools/out/wk/WK-210/WK-210_start_stills_before_after.png` and `tools/out/rec/WK-210_{before,after}_{skyladder,fuelline}`.
    Motion: zoom constant during the climb, no pumping, jerk <= 3.6 px/frame outside the super launch.
  - Pre-existing, not WK-210: after a Trials respawn, the goat is off-screen for 4-5 frames while the camera catches up (both builds;
    follow-up WK-210c).

### [x] WK-210b [P2][S] Trials: off-screen goal marker when the WK-210 floor hides the goal (vertical courses) — 067cf41
- Area: trials UI · Owner: ui-ux-designer -> gameplay-programmer · Source: WK-210 (7c5d5a1)
- Evidence: on Super Shot / Sky Ladder / The Climb the goal ring is off the top of the frame for the first ~3 s of the climb
  (`tools/out/wk/WK-210/after_c2_c16.png`). The hint line says what to do, but nothing points at the ring.
- Do: a gold edge chevron (TrialsHUD) for each objective focus point outside the camera's target frame. Same placement rules as the player
  edge bubble, and it hides when the point is on screen.
- Accept: SS / SL / TC start stills show the marker at the top edge above the ring; it disappears once the ring scrolls in (WK-93 strip).
- **Producer (2026-11-21): P3 -> P2, pulled next in lane T.** WK-210 traded the owner's 07-19 "let me see the goal" for goat size on the 3
  vertical courses (start stills: goat on a deck in empty sky, no ring). The marker restores "where do I go" at a glance. Also check: on
  Sky Ladder at BOUNCE!+1.6 s the start deck sits on the controls bar (`WK-210_start_stills_before_after.png` row 2) - keep the deck above it.
- **Done 067cf41.** `src/ui/GoalMarkers.gd` + `scenes/ui/GoalMarkers.tscn`.
  - Markers: one per goat still flying (its nearest ring). Sky Ladder's 4 lane rings would otherwise put 4 bubbles on the edge
    for 1P.
  - SS / SL / TC (and N&K Wall Climb) start with the marker on the top edge straight above the ring. Stills:
    `tools/out/wk/WK-210/b_after_c{1,2,8}_go.png`, `b_after2p_c2_go.png` (2 markers), `circ_navigation_c2_go.png`.
  - Horizontal courses also get a right-edge marker during the intro/countdown window; it is gone once the 0.9 s reveal brings
    the goal in.
  - Hand-off strip: `tools/out/rec/WK-210bc_after_skyladder/marker_handoff.png`. The marker fades over f139-f142 and is gone at
    f145 as the rings enter the top of the frame.
  - Panel: its dock chooser counts the marker spot as a goal footprint, so on SS / SL it docks top-right / mid-left instead of
    top-centre.
  - Deck: the lean window keeps the frame still through spring bounces. At BOUNCE!+1.6 s the Sky Ladder deck sits at y ~795-860,
    above the controls bar at 940 (`b_after_c2_c16.png`).
  - Ugly / untested:
    - At the horizontal-course start the right-edge marker partly covers the last visible pad for <= 1 s (Fuel Line).
    - The window costs look-ahead on long climbs: the goat sits mid-screen (y ~466) instead of y ~726.
    - Not tested with 3-4 goats (up to 4 markers on one edge are separated by EdgeIndicators.separate).

### [x] WK-210c [P3][S] Trials respawn: the goat is off-screen for 4-5 frames while the camera catches up (owner rule 2) — 067cf41
- Area: camera · Owner: gameplay-programmer · Source: WK-210 recordings (before AND after builds, frame 476-480 of `WK-210_*_skyladder`)
- Evidence: after a ring-out respawn at the start gate, the camera eases from the old frame, and the goat sits at screen x -565 .. -15 for
  5 frames.
- Do: snap (or fast-ease) the Trials camera on a respawn far outside the current frame. Check DECISIONS / owner camera rules first.
- Accept: 0 in-bounds off-screen frames across a respawn in a WK-93 recording.
- **Done 067cf41.** While a Trials goat is dead, the frame glides (smoothstep, 0.8 x respawn_delay) from the fall point to the
  respawn point, so the camera is there first. Guard: a cut if the goat still respawns off-screen; it never fired.
  - WK-93 Sky Ladder -> Fuel Run ring-out at 14.4 s, `tools/out/rec/WK-210c_before_skyladder` vs `WK-210bc_after_skyladder`
    (`respawn.png` strips):
    - off-screen frames 5 -> 0;
    - camera step max 117 -> 42 px/frame;
    - jerk max 117 -> 11.
  - The glide pans the camera while the goat is dead (about 1 s). That is new motion, but slower than the old catch-up.
  - Other-circuit floor check (stills only):
    - N&K Wall Climb (vertical): goat 48 px, marker top-right at the ring.
    - N&K One Clean Thread: goal in frame at 0.45.
    - Physics Lab Chain Dive: zoom 0.72, floor inactive.
    - ORBIT Liftoff / Moonwalk: zoom 0.70 / 0.79, floor inactive. The stage-start snap is now stable (a stale-goal bug fixed in
      TrialsMode: the first frame had included the previous course's rings).

### [x] WK-211 [P3][S] (CD7-11) B on the title plays the "back" boop and does nothing — 99c468c
- Area: menus / audio · Owner: ui-ux-designer -> sound-designer · Source: WK-CD7 CD7-11
- Evidence: SfxLog `ui_back` at the title with no screen change (`CD7_data/SfxLog.gd.txt`). CC-1.4 allows "nothing"; a back sound that goes
  nowhere reads as a missed input.
- Do: play `ui_deny` (or nothing) on B at the title, or open the quit dialog (CC-1.4's other option). ui-ux picks.
- Accept: eval `last_sfx` after B on the title = the chosen id (or none); keyboard + 2 pads.
- Status: open. On deck #5.

### [x] WK-212 [P3][S] Tooling: `tools/out/` has no `.gdignore`, so Godot imports every screenshot (16,104 files / 2.9 GB in `.godot/imported`) — 6cb97c7
- Area: tooling · Owner: director / any agent between items · Source: producer, re-rank #12 (found while filing CD7 evidence)
- Evidence: 3,247 `*.png.import` files under `tools/out/` (3,246 dated 2026-11-20, i.e. since the repo move); only `tools/out/rec/` has a
  `.gdignore`; `.godot/imported` = 16,104 entries, 2.9 GB. `tools/out/` is gitignored, so a local `.gdignore` was lost in the move.
- Impact: every `--editor --quit` parse gate and every launch re-scans thousands of PNGs; disk.
- Do: confirm nothing loads `res://tools/out/...`; add `tools/out/.gdignore` and commit it via a `.gitignore` exception
  (`!tools/out/.gdignore`) so it survives clones; delete the stray `tools/out/**/*.import`; let Godot rebuild `.godot/imported` with no
  Godot running (not during WK-90).
- Accept: parse gate clean; `tools/out` has 0 `.import` files after a run; `.godot/imported` back to the asset count.
- Status: open. On deck #2.

### [x] WK-CD8 [P1][M] Creative-director cold playthrough #8 (recurring) — 4e931e6
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #13 · Area: all
- When: after WK-202 + WK-201 + WK-203/193 + WK-175e land, or ~6 deliverables, whichever comes first.
- How: pinned snapshot, own port, real GPU, HumanSim5g unchanged so numbers compare with CD3-CD7.
- Scope (what changed or was not judged at CD7):
  1. **SD showdown ON (WK-191) felt verdict** on sudden-death duels (DECISIONS 2026-11-20 watch) and the golden race after **WK-189c**
     (grab timing, holder-wins, uncollected drops; CD6: 0.3 s, 5/5, 3/8). CD7 had WK-189 forced off.
  2. **WK-196 in motion:** is the 0.75-1.0 kickoff pulse too subtle a "not live yet" cue on sports courts?
  3. The CD7 fixes: FLIGHT SCHOOL panel (202), THE BOWL kickoff goals (201), CHANGE SETUP / QUIT TO MENU re-seat (203/193), Dropshot card (192).
  4. WR in sports (WK-175e) Q4 if not already asked; hit feel after WK-90 if it changed `Juice.gd`.
  5. Self-KO share (WK-206 baseline) and the CD6-05 mash test CD7 skipped.
- Accept: findings doc in `docs/audit/`, every finding mapped to a WK id, then producer re-rank #13.
- Status: done 4e931e6. Verdict SHIP on every mode, no P0/P1 (`docs/audit/2026-11-21_cd8_playthrough.md`). CD8-01..11 mapped at re-rank #13:
  01 -> WK-222, 02 -> WK-223, 03 -> WK-224, 04 -> WK-225, 05 -> WK-201c, 06 -> WK-206, 07 -> WK-226, 08 -> WK-206, 09 -> WK-227,
  10 -> WK-228 (+ WK-225), 11 -> WK-210.

### [x] WK-214 [P2][S] Trials 2P: P1 and P2 spawn stacked on one start gate (FLIGHT SCHOOL courses 1, 4, 5-9 — course 1 is a 2P couch's first frame) — P2's tag sits on P1's goat — 15661f3
- Area: Trials · Owner: level-designer -> gameplay-programmer · Source: WK-202 builder (5f3f2c3), pre-existing
- Evidence: tools/out/wk/WK-202_fs{1,4,5..9}_2p_pad.png (ux re-grade docs/audit/2026-11-20_wk202_ux.md raised it to P2).
- Do: offset co-op spawns (per-seat spawn points or a lateral spread) so goats and tags don't overlap; check tag avoidance (WK-150).
- Accept: 2P/3P/4P spawn-frame stills on courses 5-9: goats and tags separate.

### [x] WK-215 [P2][S] ORBIT g6_liftoff: goat spawns below the screen during the countdown (off-screen bubble only) — confirm in a normal run — 597f74b
- Area: Trials / camera · Owner: qa-playtester (repro) -> gameplay-programmer · Source: WK-202 builder; may be an artefact of jumping straight to the course
- Evidence: tools/out/wk/WK-202_other_g6_liftoff_1p.png. Related: CD7 "goat once started off-screen" (WK-210, owner camera rules).
- Do: repro by playing ORBIT normally from course 1; if real, fold into WK-210 and raise to P2.

### [x] WK-216 [P3][S] TV safe margin: nothing a player must read in the outer 4 % (new CC-8.6) — c683494
- Area: UI / conventions · Owner: ui-ux-designer -> gameplay-programmer · Source: docs/audit/2026-11-20_wk202_ux.md
- Evidence: Trials panel edge docks put hint text 2.6 % from the left edge; 1P top-right glyph ~3.75 % from the right; player cards share the 24 px margin.
- Do: add CC-8.6 to COUCH_CONVENTIONS; move HUD cards + Trials panel docks together to >= 4 % (77 px at 1080p).
- Accept: 1080p stills of brawl/sports/trials HUD with a 4 % guide overlay: nothing readable outside it; ui-ux Ship.

### [x] WK-217 [P3][S] LAST PLAYED chip on arena/court select (+ WK-193b seated strip on mode select) and end-row icons — 3c5f226
- Source: docs/audit/2026-11-20_wk203_ux.md follow-ups. In A5 the remembered court is also the first card, so it reads as the cold default.
- Do: the spec's optional LAST PLAYED chip; bundle WK-193b (who's still seated, on mode select); optional leading icons on the end row's secondary buttons.
- Accept: ui-ux Ship on 1080p stills.

### [~] WK-218 [P2][S] THE BOX: CPU bots get stuck ~2x as often as on other Rocketball courts (stuck ~16/CPU-min, underside bounces 20-23 vs ~7-8 / 2-9) — attempted: 2dcbe04: accept unreachable in lane B by construction (BOX 2.2x stuck / 8.6x underside on every arm; excess = mid-height blocks + ceiling + post bars in a small bumper court, not a brain path); follow-up WK-218b (court data)
- Area: sports bots · Owner: gameplay-programmer (lane B, InputBot.gd) · Source: WK-201a fresh batch (docs/specs/wk201_kickoff_goals_2026-11-20.md §7, 74df735)
- Evidence: tools/out/wk/wk201a/summary.json (motion-health per court). BOX couch rally median 6.2 s (below the 8-20 s band). Not a gate issue.
- Do: WK-93 recording of a BOX bot match, find the stuck geometry (ceiling? goal mouth?), fix route/court data; fold into WK-164 if it is the same brain issue.
- Accept: BOX stuck + underside-bounce rates within 1.5x of the other courts' median on the same rig; recording viewed.
- Status: in-progress (re-rank #13), bundled with WK-164's headless A/B, lane B.

### [x] WK-219 [P3][S] Brawl victory card: "STAGE N" chip + clipped grey arena name peek out from behind the WINNER! banner — 5e22bae
- Area: UI / end screen · Owner: gameplay-programmer -> ui-ux · Source: docs/audit/2026-11-20_wk216_ux.md (pre-existing; visible in WK-216_before_victory and after)
- Do: hide (or move clear of) the stage-intro chip/name layer while the Victory card is up; no other change.
- Accept: 1080p + 720p Brawl victory stills with nothing peeking behind WINNER!; ui-ux nod.

- Reviewer gate waived by director (hide-only fix, no layout change; stills WK-219_*_victory.png clean).
### [x] WK-220 [P3][S] Name tags should avoid other goats' bodies (a "P1" tag sat on Butch's face) — 75f0fbc
- Area: UI / LivingCues · Owner: gameplay-programmer · Source: docs/audit/2026-11-20_wk204_art_grade.md re-grade (WK-204_fix_Q03..Q06)
- Do: extend WK-150 tag placement with a goat-body cost (same body rects + 10 px pad the WK-204 "!" placement uses); keep tags stable (hysteresis).
- Accept: marker_qa-style per-frame check on the -AimScrum 1 fixture + a natural brawl: tag-over-goat frames near 0; recording viewed.
- Done 75f0fbc. Evidence: tools/out/rec/WK-220_{scrum_before,scrum_after2,brawl_before,brawl_after}/ (data.json "tg", sheet, scrumwin.png),
  stills tools/out/wk/WK-220_{before_cover_1,after_avoid_1..3,scrum_{before,after}_f140/f160,after_sports}.png. Record with -KeepHuman (seat 0
  keeps its P1 tag; without it brawl recordings have no persistent tag). Residuals (not fixed): (1) two goats overlapping at the TOP edge -> the
  safe line forces the tag below onto the other goat (7 frames in the natural rec); a lateral slot or a dim would close it. (2) tags flipped
  below a grounded goat sit on the deck face (readable, not pretty). (3) jitter roughly doubled (0.2 -> 0.4-0.5 side changes per tag-second;
  sports 0.72 -> 0.97); no human has judged it in motion. (4) with a persistent P1 tag the WK-204 "!" overlaps a tag in 13/440 scrum marker
  frames (12 before this change; WK-204's "tag 0" was measured with no persistent tag on screen).
- CD8 judged residual (3) in motion: jumpy -> WK-223 (re-rank #13).

### [~] WK-205b [P3][S] Dropshot teaches + plays "invade": copy, CPU chaser crosses (K5 lifted for the ball-nearest CPU), enemy-half share in round_stats — attempted: WK-205b A/B 8b03a1a NOT SHIPPED - B2 CPU follow gap 17-29 pts (> 15) + G1 underside x1.55-1.66 on all courts; B1/B3/B4/B5/G3 pass; follow-up WK-205c
- Source: docs/specs/wk205_dropshot_halves_2026-11-20.md (ruling, DECISIONS 2026-11-21). Deps: after WK-164 settles wk108b_guard_turn_mult.
- Accept: the spec's pre-registered A/B (B1-B5, G1, G3) on all 3 courts; copy on the mode card + in-match tip; recording viewed.
- Status: **A/B RUN 2026-11-22 (spec §14.9): NO SHIP by the frozen rule, switch stays OFF, awaits the designer's DECISIONS re-rule.** 78/78 runs,
  0 errors. FAIL: B2 on all 3 courts (CPU F_follow 44.1 / 55.6 / 52.0 vs HumanSim 72.8 / 72.8 / 73.1 %, gap 28.7 / 17.1 / 21.1 > 15) and
  G1 underside on all 3 (x1.66 / 1.55 / 1.62 > 1.25; stuck x0.94 / 0.88 / 0.89 ok). PASS: B1 23.5 / 23.3 / 24.4 %, B3 all 6 cells (DOME bot 9.7 s),
  B4 3.1 / 4.2 / 2.6 %, B5 14/18 vs OFF 1/18, G3 pooled 43.3 vs 43.1 % + guards. Invasion pts pooled per court 67-69 % (ON hum 74-81 %, OFF hum
  ~80 %): §12 tripwire reading left to the designer. Data tools/out/wk/WK-205b_data/{raw,summary.json,stats_output.txt}.
  Before: built 7bb349a (prereg frozen 732afc7, re-frozen 89db4ce with the director's pre-data rulings B2 like-for-like + B5 ON > OFF, spec §14.8; clean build
  5a4a2d1 at tools/out/wk/WK-205b_data/build (0b873c7 superseded, moved to build_0b873c7_superseded), harness +
  jobs.txt (78 runs) + frozen wk205b_stats.py in WK-205b_data/harness; queued for the headless slot after WK-201c -> WK-226b -> WK-109b).
  Copy: tip "SMASH IT INTO THEIR FLOOR · DON'T LET IT DROP · FIRST TO %d", card "Smash it into their floor.
Don't let it drop." (stills
  WK-205b_card_dropshot_{kb,pad}_1080 / WK-205b_tip_{kb,pad}_1080). Tuning.wk205_chaser_crosses = false (env GB_WK205=1/0/ref);
  round_stats[].wk205_side probe. WK-93 rec tools/out/rec/WK-205b_beach_on (ON) looked at: chasers go over the net top, mixed scrums,
  supporter holds home; one K5 fly-home ceiling brush. Prereg raised n 2 -> 6 seeds (spec n made the relative bars ~coin flips), G1 pooled
  over setups, G3 pooled + per-court -20 guard. Open for designer/director BEFORE the batch: (a) smoke pilot hints B2 may fail by construction
  (hum CPU is rank 0 mostly in transients: F 34 % vs HumanSim 68 %, n=1); (b) B3 DOME `bot` OFF 10.8 s vs the 8 s floor; (c) SUNSET BEACH court
  blurb still says "Spike it over, keep it up." (levels/sports_courts.json; not in the spec's two strings, left for ui-ux).
  Re-rank #14: Next-10 #9.

- Copy ux SHIP 5c0fb55 (tip + card as built; SUNSET BEACH blurb -> "The classic net court. Hop the net, smash their floor."). Owed: court-select
  still with the new blurb (record only). If CD10 shows "which floor is theirs?" confusion, pull the team-coloured tile edge (WK-207b) forward.
- WK-236 note (2026-11-21): the G1 stuck OFF values stand as cited (11.13 / 10.22 / 12.19, WK-164b G `ds`). The counter never
  counted frozen goats. Line unchanged (spec §14.4 note).
### [x] WK-221 [P3][S] End-row secondary buttons get leading icons (CHANGE ARENA/COURT vs CHANGE SETUP differ by shape) — 2e31d2d
- Source: WK-217 (3c5f226) part 3 not built: no icon art exists (map pin / net / door) and the end buttons are plain text buttons.
- Do: art brief + generate 3-4 small icons (art pipeline, art-director grade), then add an icon slot to both end cards' buttons.
- Accept: 1080p/720p end-card stills; art-director + ui-ux Ship.

### [~] WK-201c [P3][S design] Kickoff free goals: redesign after B2's fail (no fallback lift on an untouched ball) — attempted: 09cd1fb HTF A/B NOT SHIPPED: P1 bot F 0.53 % (2/376) vs 0.49 % line + 2 per-block guardrails outside noise; couch F 0/328, all P2/P3 + pooled guardrails pass; designer call (spec 9.13.1) — attempted: confirmatory b54217d: NOT SHIPPED - P1 passes (bot 3/842 upper 1.04 %, couch 0/446) but P2c 2 lifts > 8 s (doorstep dead balls, WK-230) + G2 HAMMER bot block; spec 9.13.2 — attempted: CANCELLED by owner ruling 2026-11-22: kickoff gates removed (sports_kickoff_rule 0); instant kickoff goals are wanted, not a defect
- Source: docs/specs/wk201_kickoff_goals_2026-11-20.md §8 (46168f7; §8.4 lists what the data points to). B2 code exists OFF (5a64eef, Tuning.sports_gate_open_mode).
- Facts: B2 removed every carried-shot free goal (21/23 -> 0) but all 14 remaining were 0.75 s fallback lifts on a loose ball; 48 % of kickoffs
  have no touch within 0.75 s. B2's "waiting" state is subtle at play zoom (padlock glyphs differ only in the shackle).
- Do (game-designer): pick an arm that never lifts onto an untouched loose ball (e.g. no fallback + a stronger "go touch it" tell, or a
  whistle-time ball nudge toward midfield) and pre-register bars computed on ALL kickoffs (not a contested subset). Low priority: pooled free
  goals are ~4 % today; CD7's 4/11 on THE BOWL was likely a hot match.
- **Re-rank #13: P3 -> P2, Next-10 #7 (CD8-05 folded in).** Second human-driven sighting on a second court: THE BOX 3 of 9 goals at 3.65 /
  3.96 / 4.26 s against the 3.5 s gate (`tools/out/wk/CD8_data/rb1.json`, `tools/out/wk/WK-CD8_37_box_sheet.png`). Bot batches pool ~4 %,
  HumanSim couch matches ~1/3 (CD7 BOWL 4/11, CD8 BOX 3/9), so the "hot match" read is weaker and the bot-only bar under-measures it.
  Added to Do: measure the bars on HumanSim-seated matches as well as bot batches (headless #4), compute each bar's OFF and best-case ON value
  from existing data before ruling (WK-189c lesson).
- Accept: a DECISIONS ruling + an A/B whose bars hold on HumanSim-seated matches on >= 2 courts (BOWL, BOX), with an A0-repeat control; one
  WK-93 recording of 3 kickoffs looked at.
- Phase 0 done c8ed32e -> arm HTF; bars re-ruled before data (DECISIONS 2026-11-21 "WK-201c PHASE 0 RULINGS"). A/B after WK-226 + WK-164b.
- Status: spec ready de89aa9 (spec §9 HIT TO OPEN: gates lift only on the first goat hit after the 3.5 s whistle; safety lift at +3.0 s if
  the ball is >= 600 px from both mouths; Phase 0 = Python over 201a/201b raw data picks HT vs HTF, then headless A/B #4 (117 runs), BOWL +
  BOX HumanSim courts must pass). CD9: tally FREE goals (lift with no goat cause), not "goals within 1 s of the gates" (floored by normal scoring).
- **Re-rank #14: P2 -> P3, stays Next-10 #2 / headless #2.** CD9 tallied FREE goals on two HumanSim courts: **0 of 17** (BOX 8 goals, 2 in
  [open, open+1 s] at 0.46 / 0.37 s with 1 and 2 goat touches after the lift; LONG HAUL 9 goals, 1 in the window at 0.96 s with 6 touches;
  `tools/out/wk/CD9_data/rb1_touch.json`, `rb2_touch.json`). The CD7/CD8 "1/3 of goals" sightings counted goals near the lift, which CD9 shows
  are contested, so the P2 raise no longer holds; the bot pool's ~4 % (201b OFF) is still real. Kept at #2 because it is spec-ready with bars
  pre-registered on today's ball, and WK-109b's A/B (P2) queues behind it (one sports variable at a time).
- WK-236 note (2026-11-21): G7's stuck counter has no kickoff-freeze term (reset on GO, snapshotted at STAGE_END), so its OFF
  values stand: WK-164b OFF `bot` 9.16, `hum` CPU 10.42 per CPU-min. Line unchanged (spec §9.15 note).

## Re-rank #13 filings (WK-CD8, `docs/audit/2026-11-21_cd8_playthrough.md`)
CD8 played 88509f9 on a real GPU (1280x720 window, so stills are 2/3 of design scale), HumanSim5g unchanged. Evidence paths are under
`tools/out/wk/` unless stated. CD8-05 / 06 / 08 / 11 and CD8-10's lobby half are folded into existing items (WK-201c, WK-206, WK-210, WK-225).

### [x] WK-222 [P2][S] (CD8-01) THE ASCENT kills newcomers who fly up at GO: a lethal lid 480 px above the spawn deck, with nothing to show it — b3d397f
- Area: brawl (level) · Owner: level-designer + art-director · Source: WK-CD8 CD8-01
- Evidence: `CD8_data/m1.json` stage THE ASCENT: P2 died at 1.09 s and P1 at 1.29 s, both `blast_edge: top`, uncredited (the match's only two
  opening self-KOs). `levels/the_ascent.json`: `bounds.top` -700, 480 px above the deck top (-220); 2 of 5 `player_spawn`s are on that deck
  (y -300). `WK-CD8_m1_c011_L9.png`: the top of the frame is plain dusk sky; no lid, band or hazard edge.
- Impact: every newcomer who does what FLIGHT SCHOOL course 1 teaches ("HOLD A, FLY UP") dies in ~1 s with an OOPS! before touching anyone.
  The dual-blast lid is a fine design; an invisible one is not a learnable hazard (Pillar: readable chaos).
- Do: one of (level-designer picks, art-director grades the look): (a) a visible ceiling band at y -700 (hazard chevrons / storm clouds) that
  the camera always frames; (b) human spawns on the lower tiers; (c) the WK-20e spawn truce also covers a top ring-out. (a) is preferred
  because it teaches the arena; (b)/(c) can ride with it. Data in JSON; any new constant in `Tuning.gd`.
- Accept: 0 human top ring-outs in the first 2 s over a HumanSim batch on THE ASCENT (>= 20 stage starts, A0 control); a 1080p play-zoom still
  where the lid reads as a hazard (art-director Ship); the ASCENT still plays as a dual-blast arena (credited top KOs still happen later).
- Status: done b3d397f via (b), level data only (no code, no camera change). THE ASCENT: lid kept at -700; seats 0/1 -> T2 (940/1140, 780),
  2/3 -> T3 (460/660, 240), all under the deck, so held A bonks its underside. Rendered hold-A-from-GO probe (port 9102): before seats 0/1
  0.59 s (1P + 4P); after 4P all alive at 4 s (x2), 1P/2P lid deaths only after a CPU shoves the goat out from under the deck: 2.27-3.37 s
  (12 runs, 0 under 2 s). Sweep of every level with player spawns (rendered hold-A, 4P + 1P) flagged 5 gravity arenas whose near top was
  incidental, now raised ~1700 px over the highest seat: singularity -800->-1900, twin_moons -900->-1750, moon_pit -700->-1650,
  black_hole_brawl -750->-1850 (+ side seats 700/3700 -> 600/3800, else an island corner flings held A out the LEFT at 1.91 s),
  gravity_gauntlet -750->-1700: 0.83-2.11 s -> 2.21-3.29 s. the_summit (lid -1180) already safe. Evidence `tools/out/wk/WK-222_before_*`,
  `WK-222_after_*` (1080p), WK-93 `tools/out/rec/WK-222_ascent_bots` (climb from GO, deck reached ~2 s, 5 KOs: 4 void, 1 top self at 15.6 s).
  NOT done: (a) the drawn lid (owner 2026-07-18 kept kill lines off-screen; the camera's kill-bounds guard pins the view top AT -700, so a band
  would only show when someone is already at the lid) and the HumanSim >= 20-start batch (headless slot held by lane B) -> WK-CD9 re-checks the
  opening; WK-206's batch should confirm THE ASCENT still lands credited top KOs with nobody spawning on the deck.

### [x] WK-223 [P2][S] (CD8-02) Name tags flicker above and below their goat: minimum dwell after any side change (WK-220 follow-up) — 9fa301a, RULED SHIP (DECISIONS 2026-11-21; bars 3-4 conflicted with WK-220 cover; reopen via WK-223b if CD9 calls tags jumpy). Was attempted: 9fa301a ships the dwell (0 one-frame flips, flip-backs down 6-42 pts) but flip-backs < 20 % and switches <= pre-WK-220 baseline are NOT met; those bars conflict with keeping tags off goats (see the attempt note) - needs a producer ruling or a lateral slot
- Area: HUD (tags) · Owner: gameplay-programmer · Source: WK-CD8 CD8-02 (WK-220 residual 3, judged jumpy in motion)
- Evidence: `CD8_data/tagjit.py.txt` on the 4 CD8 recordings: side switches per tag-second Brawl P1 0.68, AimScrum 1.33, Dropshot
  0.75 / 0.84 / 0.98 / 0.86; 60-75 % of flips come within 1 s of the previous one (flip-backs). Single-frame flip-flops: BILLY CPU above f730,
  below f731, above f732; three flips in f757-763 as POGO passes (`tools/out/rec/CD8_dropshot_beach/tagflip_strip.png`).
- Impact: the tag is how a couch finds its goat; in sports every tag hops ~once a second and a one-frame flip reads as a glitch (Pillar 5).
- Do: a minimum dwell (~0.3 s, `Tuning.gd`) after ANY side change, not only the return (`pip_tag_body_return_s` covers the return only); ignore
  body-avoid cost from a goat whose screen velocity carries it past within the dwell. Keep WK-220's tag-over-goat gains.
- Files: `src/ui/PlayerPips.gd`, its `Tuning.gd` block (lane H). WK-186 (tags avoid fuel arcs) follows in the same lane; re-measure after both.
- Accept: `tagjit` on a fresh Dropshot + AimScrum recording: < 0.4 switches per tag-second in sports, 0 flips < 6 frames apart; `tag_qa()`
  tag-over-goat frames no worse than WK-220's after numbers; recording viewed.
- Status: open. Next-10 #4.
- Attempted 9fa301a (gameplay-programmer, 2026-11-21): min dwell 0.3 s on the DRAWN side after ANY change (escape only to a LEGAL side,
  cover > 0.1 after 0.1 s, no second escape in the dwell; never legal -> illegal), return 0.6 -> 1.05 s with a 0.3 s look-ahead, and the
  side timers capped at 0.05 s/frame. Root cause of the 1-frame flips: rdelta divides by the time_scale Juice already set for the NEXT frame,
  so a hit-stop's first frame counted ~0.67 s (Movie Maker) / 0.28 s (live) and lapsed every side timer. WK-93 A/B, same seeds
  (GB_WK223=0 vs shipped; scrum 7/8/9, brawl 11/12/13, rocketball the_box 11/12, dropshot beach 83):
  | measure | scrum | brawl | rocketball | dropshot |
  |---|---|---|---|---|
  | 1-frame flips | 3 -> 0 | 2 -> 0 | 3 -> 0 | 0 -> 0 |
  | flips < 6 frames apart | 5 -> 3 | 5 -> 2 | 32 -> 11 | 13 -> 3 |
  | flip-backs within 1 s | 51 -> 45 % | 48 -> 34 % | 68 -> 52 % | 63 -> 21 % |
  | switches / tag-s | 0.94 -> 0.82 | 0.60 -> 0.61 | 1.09 -> 0.84 | 0.78 -> 0.47 |
  | tag-over-goat frames (c > 0) | 6 -> 16 (s7: 5; WK-220 4) | 1 -> 28 (s11: 0; WK-220 7) | 93 -> 119 | 19 -> 17 |
  Pass bars NOT met: flip-backs < 20 % (dropshot 21 % only) and switches <= pre-WK-220 baseline. Today's pre-WK-220 tags (GB_WK220=0) switch
  0.07/s in brawl (s11-13) / 0.27 scrum s7 only because they sit on goats: 235 / 61 cover frames. Arms that cut switching further by
  ignoring goats passing through: brawl 0.27/s, 9 % flip-backs, but sports cover 49 -> 186 and 3 -> 128 (the P1 tag on Butch's face again,
  `tools/out/rec/WK-223_scrum_a1b/wk223_cover.png`). A 1.0 s WK-150 hold changed nothing. Every goat pass costs either 2 side changes or
  cover frames, so "< 20 %" and "<= baseline" need a non-flip escape (WK-220 residual: a lateral slot) or a ruling on the bars.
  Single runs are noisy (near-identical code, same seed: rocketball s12 cover 46 vs 93); arms diverge after ~7 s (wall-clock-dependent sim).
  Evidence: tools/out/wk/WK-223_timeline_final.png (per-tag side bands, red = on a goat), WK-223_scrum_motion_s9.png (in-motion sheet),
  WK-223_final_rb_sheet.png (rendered 9101); data.json in tools/out/rec/WK-223f_*; scripts scratchpad/WK-223/ (tagm.py, agg.py).

### [x] WK-224 [P2][S] (CD8-03) The FLIGHT SCHOOL crest is a Kirby look-alike; ORBIT's crest is a hornless blob, not one of the Herd — 38ea607
- Area: art (menus) · Owner: art-director -> art pipeline · Source: WK-CD8 CD8-03
- Evidence: `WK-CD8_41_trials_select.png` (looked at by the producer: a round pink hornless creature with stubby arms, rosy cheeks and an open
  smile flying through a gold ring, on both the hero panel and the circuit card); `WK-CD8_54_trials_orbit_card.png` (hornless blue blob).
  Assets `assets/ui/circuits/crest_trials_*.png`.
- Impact: IP-likeness risk on the first crest a Trials newcomer sees (Steam storefront bar), and off-cast: the Herd is goats with horns and
  jetpacks, which every other card uses.
- Do: re-generate both crests with a Herd goat (horns + jetpack visible), same ring / planet composition, style reference sheet; check all six
  `crest_trials_*` for hornless blobs.
- Accept: 1080p circuit-select stills of every Trials card + hero panel; blind read names a goat, not another franchise's character;
  art-director Ship.
- Status: **in-progress** (art agent, 2026-11-21). Not in the Next-10 because it is in flight; do not let it slide (IP risk).

### [x] WK-225 [P2][S] (CD8-04 + CD8-10b) A seated couch can't back out of a lobby without un-seating everyone (CC-4.3 / CC-4.7) — b2811a8
- Area: menus (lobby) · Owner: ui-ux-designer (call) -> gameplay-programmer · Source: WK-CD8 CD8-04; CD8-10's lobby-chip nit merged here
- Evidence: after QUIT TO MENU from Dropshot one "right" wrapped mode select to TRIALS (correct per CC-5.6, an easy slip). In the Trials lobby
  with all three devices seated, holding B on pad 0 un-joined P1 instead of going back (`WK-CD8_32_holdB_back.png`, looked at: the only exit
  chip is "NOT JOINED? HOLD TO EXIT"). The way out was B on every player, then B; mode select then showed no seated strip
  (`WK-CD8_34_modeselect_after_leave.png`). Code: `HerdLobby._on_back_press` arms the hold-exit only for a device with no slot (WK-82).
- Impact: "wrong mode, go back" costs a fully seated couch every seat and a re-join, the complaint WK-203/193 fixed at every other door.
- Do: ui-ux picks; the call must keep WK-82's L8 guard (a READY player holding B to change goat must not eject the lobby; see "Deferred /
  Cut": UX4-03's redesign was rejected for that reason). CD's proposal: a seated device's press still un-readies / un-joins as today, but a
  hold past ~0.4 s shows a visible ring and at 1.0 s exits with seats kept (CC-4.7). Alternative: an explicit "B BACK (hold)" for seated
  players. Replace the "NOT JOINED? HOLD TO EXIT" chip with copy true for seated players.
- Files: `HerdLobby.gd`, `LobbySlot.gd` (lane L).
- Accept: from a 3-device seated lobby in Brawl, sports and Trials, a hold on any seated device returns to mode select with the seated strip
  intact and the next mode's lobby re-seated; a tap still behaves as today; a READY player changing goat never ejects the lobby (L8 re-check);
  keyboard + 2 pads; ui-ux Ship.
- Status: open. Next-10 #1.

- Spec APPROVED by director 2026-11-21: docs/specs/wk225_lobby_backout_2026-11-21.md (78f53b7) — hold B on a PICKING seat (>= 0.30 s, ring to 1.0 s) = back to mode select keeping seats; READY B only un-readies (WK-82 guard kept); apply the spec's §7 CC-4.3/CC-6.2 + WK-82/WK-138 record edits with the build. Build next free Godot slot.
### [x] WK-226 [P2][S] (CD8-07) The golden tank decides showdowns, and the authored spawner is usually much nearer one fighter — 9e58de1
- Area: brawl (showdown) · Owner: game-designer (bar) -> gameplay-programmer · Source: WK-CD8 CD8-07 + watch 2. Dedupe: follow-up of WK-189
  (done 49c427a), not a reopen: 189c only synthesises a fair point when no spawner is within 900 px, and in CD8 every drop was a spawner pick.
- Evidence: `CD8_data/m1.json`: 5 showdowns, 6 drops, 3 collected, holder won 3/3; d_a / d_b 258 / 232, 176 / 894, 1750 / 324, 994 / 320,
  746 / 696, 236 / 1360 (4 of 6 drops 675-1,426 px nearer one fighter); every pick `fair: spawner` (19-719 px from the midpoint); 2 of 3 grabs
  0.03 s after live (the near goat waited on the telegraph). Same pattern as CD6 (0.3 s, 5/5, 3/8).
- Impact: in a 1v1 the golden tank is the payoff; if it spawns 1,000 px nearer one goat, flying doesn't decide the showdown. 5 of 11 CD8
  stages had a showdown.
- Do: pick the spawner minimising |d_a - d_b| (ties to the nearer midpoint); fall back to the 189c fair-point synth when the best asymmetry is
  over ~300 px. Behind a `Tuning.gd` switch, A/B headless.
- **Bar caution (producer):** WK-188 showed holder-wins ~90 % is driven by holder strength, not the opening, so the CD's "holder-wins < 80 %"
  may be out of reach for a placement change. Per the WK-189c lesson, the designer computes each bar's OFF value and best-case ON value from
  existing data before ruling. Primary bar: median |d_a - d_b| < 300 px; holder-wins reported (target < 80 % over >= 20 showdowns only if the
  ceiling allows); guardrails = WK-189c's G1/G2.
- Files: `src/systems/ShowdownDirector.gd`, its `Tuning.gd` block (lane G).
- Accept: pre-registered A/B passes on fresh seeds; a WK-93 recording of 3 showdown drops looked at; DECISIONS entry.
- Status: open. Next-10 #3; A/B = headless #3.

- Spec APPROVED by director 2026-11-21: docs/specs/wk226_golden_fairness_2026-11-21.md — arm A (reach-capped min-gap spawner, synthetic fallback when best gap > 300 px); bars B1a/B1b/B2/B3 with OFF + best-case computed (decided share 23.5 % -> expect 10.8 %); 'median gap < 300' demoted to report-only (already met: 220 px); holder-wins report-only (WK-188). Build step 0 re-derives the hand-tabulated numbers by script before the batch. Needs the headless slot (after WK-164/218).
### [x] WK-227 [P2][S] (CD8-09) The crusher lane is a flat translucent red rectangle (reads as a debug rectangle) — b0d836b + art fixes 4f14e7c, art-director SHIP a874050
- Area: art (hazards) · Owner: art-director -> gameplay-programmer · Source: WK-CD8 CD8-09
- Evidence: `WK-CD8_11_rematch_intro.png`: between the striped crusher heads a plain dark-red rectangle (`Crusher.gd` `danger` rect,
  alpha 0.10-0.38) with a thin rail line; the countdown digit sits on it. Crushers appear in ~15 levels (the Foundry set, crusher_row,
  hazard_yard, single_stomp, press_gate, press_and_mines, scrap_crusher_drum, everything_yard, sports `the_crusher`).
- Impact: CLAUDE.md non-negotiable ("no debug rectangles"), on every crusher arena. CD filed P3; producer raised it to P2 for that reason.
- Do: a textured hazard lane (chevrons, a faint piston shaft or heat shimmer) with the same alpha ramp so the danger timing still reads.
- Accept: 1080p play-zoom stills on 2 crusher arenas, idle and about-to-slam; the danger ramp still readable; art-director Ship.
- Status: art fixes applied 4f14e7c, re-grade pending. All 6 blockers exact + nice-to-have 7 (tape period 32); fix 8 (crimson) skipped,
  Foundry lane no longer blends. Measured court mid-lane glow at slam (tele 0.99) median (170, 76, 43): R > 140 met, G < 60 NOT met
  (G comes from the heat mix toward glow_hot; crimson glow_red tried live: (172, 77, 46), no help). Chevron at slam (224-226, 177-182, 43-62).
  Evidence `tools/out/wk/WK-227r2_*` (court/Foundry/yard idle+hot, windup sheet, centre + idle-rail 3x, Puff + Billy in lane, digit on lane).

### [x] WK-228 [P3][S] (CD8-10a) CONTROLS copy is no longer true: "EVERY BOUNCE REFUELS" after WR, and nothing about the super minimum — 7b6a25f
- Area: menus (copy) · Owner: ui-ux-designer + game-designer (copy) -> gameplay-programmer · Source: WK-CD8 CD8-10
- Evidence: `WK-CD8_15_controls.png`: "HOLD A TO FLY · EVERY BOUNCE REFUELS". With WR a wall pays once (Brawl only, `wk175_gate_modes`), and
  nothing explains the WK-48 sputter / super minimum.
- Do: one line true in every mode (WR is Brawl-only until WK-175e). CD suggests "BOUNCES REFUEL · LOW TANK? NO SUPER". 28 px floor, safe area.
- Accept: 1080p CONTROLS still with keyboard and pad glyphs; ui-ux nod. The lobby-chip half of CD8-10 is in WK-225.
- Status: open. On deck #1.

- ux Final: **Ship** (6a5aade, docs/audit/2026-11-21_wk228_ux.md). Notes A (Sky Ladder hint vs "SPUTTERING? NO SUPER") and B (dry X press
  without flying gets no refusal cue) are CD9 watch items, filed only if seen.
### [~] WK-230 [P2][S] Rocketball L3 bots leave a dead ball untouched for 6-34 s (under the serve point / high on the court) — attempted: A/B NOT SHIPPED (spec 6.1): P1 3/1,050 vs <= 2, P2 stretches > 8 s 0.55x vs <= 0.3x; all guardrails pass; slot balls 7->1 but floor balls only -36 %; switch stays OFF
- Area: sports bots · Owner: gameplay-programmer · Source: WK-201c Phase 0 (c8ed32e, scratchpad WK-201c/longwaits.py): 12 of 1,622 bot
  kickoffs on the 6 batch courts had no first touch for > 8 s (max 33.75 s, BOWL); most were a resting ball no L3 bot went to fetch.
- Impact: in a CPU-heavy couch match the game stalls after a kickoff; HIT TO OPEN (WK-201c) would hold gates shut through it.
- Do: a "loose ball idle > 1.5 s -> nearest bot fetches" rule in InputBot's sports brain; check it against WK-164b's guard arm.
- Accept: headless bot pool: kickoffs with no touch > 8 s -> 0 of >= 1,000; rally/own-goal guardrails per WK-164.
- Status: BUILT OFF, A/B prepared, not run (2026-11-21, gameplay-programmer). Code ef660fc, prereg spec ccbc952. Diagnosis (spec §1):
  the WK-108 line-up orbit (300 px) never comes inside the 240 px drive-through test and its strike point sits inside the 166 px
  clearance, so a resting ball is touched only by overshoot; strike points land inside floors / blocks; Rocketball courts are not
  `bot_enclosed_court`, so the brawl look-aheads + 240 px feeler steer turn goats off resting balls; carom-top "slot" balls drain the tank.
  Rule: each team's nearest CPU fetches a ball untouched 1.5 s inside 250 px (teammate supports), straight drive or set-up + orbit with
  arrive steering, fetcher exempt from those reflexes, climb-fuel refuel floor, 0.08 s re-plan. Rendered strip (THE BOX doorstep ball,
  ON): touched 0.40 s after the fetch starts (`tools/out/wk/WK-230_strip_a_sheet.png`). Live probes (§6.0): floor / doorstep balls clearly
  faster (BOX 16/47 -> 4/30 placements over 3 s); CENTER carom-top slots NOT improved (risk 1). Bars: P1 <= 2 per >= 1,000 bot kickoffs,
  P2 stretches > 8 s <= 0.3x OFF, G1-G8 (no-effect false-fail ~7 % family-wise, from WK-201c resampling). Next: the batch when the slot
  frees (build at `tools/out/wk/WK-230_data/`).
- **A/B 2026-11-21: NOT SHIPPED** (spec §6.1; 168/168 runs, 0 errors). P1 OFF 8 / 1,030 -> ON 3 / 1,050 (line <= 2: FAIL by one); P2
  stretches > 8 s 0.0466 -> 0.0257 per kickoff = 0.55x (line 0.3x: FAIL); G1-G8 + E pass (own 20.1 -> 18.3 %, rally 10.6 -> 11.0 s,
  goals/min 4.04 -> 4.12, stuck 9.31 -> 9.06, underside 6.12 -> 6.15, couch CPU own 2.5 / 2.5 %, ladder 51.8 / 50.0 %). Longest wait
  82.5 s -> 11.1 s; slot balls 7 -> 1 but floor balls only 36 -> 23. Designer call: lower idle time for floor balls, or fix M1 (line-up
  orbit) for every chaser; new prereg either way.

### [x] WK-231 [P3][S] Rocketball goal "OPEN!" label over goats — built 3bef8d9; ux FIX 1ba5e16; ux fixes applied 5844779; ux ship condition (f151 right + f165 left words at 0.30, others opaque) verified by director on WK-231_uxfix_* stills
- Area: sports HUD · Owner: ui-ux-designer -> gameplay-programmer · Source: WK-175e CD pass (19f9cc5), WR recording
  `tools/out/rec/WK-175e_rb_wr_center/` frames 151-175.
- Do: lift the label above the crossbar (or fade it while a goat body overlaps), keeping the WK-155 gate cue readable.
- Accept: 1080p still of a crowded mouth at the open with the label clear of goats; ux nod.
- **Done 3bef8d9 (gameplay-programmer, 2026-11-21); ux nod PENDING.** OPEN! sits court-side above the crossbar (bottom 34 wpx over the mouth
  top edge = crossbar tube centre), fades to 0.45 over 0.1 s while a living goat body overlaps it, clamped inside tv_safe_inset incl. its rise;
  still layer 2 over tags. NOT YET! unchanged. Arm GB_WK231=0. Evidence (same fixture as the report): tools/out/wk/WK-231_crowded_open_
  {before,after}_f{151,165}.png (f165 before: OPEN! across POGO + BILLY; after: clear), WK-231_open_left_sheet_f151-175.png,
  WK-231_live_open_1080.png (the_box), WK-231_live_goat_fade_{1080,crop}.png (goat staged on the word: alpha 0.45). Residual: a goat at
  the top of the mouth hangs its tag right under / against the lifted word (f165 BILLY, f151 POGO's "CPU" partly under it).
- **ux fixes applied 5844779 (2026-11-21), ux re-check pending.** Fade also triggers on name tags: word rect grown by wk231_fade_pad_wpx 6,
  tested against the tag rects PlayerPips actually drew (tag_qa "r", read-only; the word is NOT a WK-186 tag obstacle), fallback strip
  95 x 74 wpx per goat; wk231_goat_fade_alpha 0.45 -> 0.30 (0.1 s kept). Gap 34 / safe clamp / layer 2 / NOT YET! unchanged. Re-render, same
  fixture: tools/out/wk/WK-231_uxfix_f151.png (right word over BUTCH's tag + horn at 0.30, left word opaque), WK-231_uxfix_f165.png (left word
  over BILLY's pill at 0.30, right word opaque), crops WK-231_uxfix_f151_right_crop.png / WK-231_uxfix_f165_left_crop.png; live the_box
  (port 9103) WK-231_uxfix_live_open_1080.png (both words opaque), WK-231_uxfix_live_goat_fade_{1080,crop}.png (goat on word: alpha 0.30).

### [~] WK-226b [P3][S] Golden fallback can drop at a far spawner (~2,000-2,900 px from both goats, one goat off-screen); SHOWDOWN! banner hides a top-edge goat — attempted: A/B FAIL on WK-226 bars B1b/G5 (plain WK-226 misses them too on seeds 71-75); 226b's FF 0/249 + sweep 0 PASS; wk226b_on stays false, banner dodge on
- Area: brawl (showdown) · Owner: gameplay-programmer · Source: WK-226 (9e58de1) recordings, tools/out/wk/WK-226_data/
- Evidence: 10/228 drops (4 %) moved from a near-one-goat spawner to a far trampoline spawner (2,160 / 2,903 px); drops > 800 px from the
  nearer goat 17.6 -> 28.5 % (collected share held 0.467 -> 0.456). Separately, at one drop's live moment a goat at the top edge sat behind
  the SHOWDOWN! banner.
- Do: cap the fallback pick's nearer-goat distance (keep 189c reach rule), or prefer the synth point within a camera-frame margin; banner
  dodges an on-screen goat (or sits lower) during the race.
- Accept: re-run WK-226's batch analysis: far-fallback drops <= 1 %, B-bars still pass; still of a top-edge goat at live with banner clear.
- Evidence added re-rank #17 (CD12-06, a029697; carry of CD11-05): both golden drops CD12 saw were lopsided `synth_gap` fallbacks (Girder
  Gap live 912 / 458 px, never collected; Crosswind Pillars 258 / 887 px, collected 0.02 s after live by the goat beside it). No new id:
  a retry needs a fair-fallback design first (WK-226c ruling).
- Status: **REPLICATION 2026-11-21 (seeds 81-90): WK-226 CONFIRMED (25.4 -> 12.2 % decided); the hazard-sweep filter alone fails C <= B + 3 pts
  (31.8 vs 18.0 %) while cutting sweep drops 34 % -> 0** -> filter stays off; needs a design call (hazard-clear centre spawners?) before a retry.
  Data tools/out/wk/WK-226r_data/. Earlier: **TRIED 2026-11-21 (DECISIONS): A/B FAIL as written** -> wk226b_on stays false; banner dodge ON. 226b bars passed (far-fallback
  0/249 vs 11/249 paired plain WK-226; hazard-sweep drops 0 vs OFF 36/168 on hazard arenas) but WK-226's B1b (0.79, p 0.11) and G5 (943 px)
  missed, and plain WK-226 misses both on the same drops: re-check WK-226 on fresh seeds before re-trying. Data `tools/out/wk/WK-226b_data/result226b.txt`.
  Earlier note: built 87dffd8 (queue after WK-201c). `Tuning.wk226b_on` = false until the pre-registered A/B
  (`tools/out/wk/WK-226b_data/PREREG_226b.json`, run226b.sh, an226b.py; fresh seeds 71-75 main + 71-73 hazard lane incl. single_stomp /
  pendulum_heights; build = 87dffd8 archived to WK-226b_data/build). Baseline on WK-226's own data: FF 9/228 = 3.9 %, first_hammer 5/69 drops
  in the hammer sweep. Banner half DONE (default on, every MatchHUD top banner): stills `WK-226b_banner_OFF_live.png` (SHOWDOWN! over the
  held top-centre goat) vs `_ON_live*.png` (banner slides left, goat clear at live / +0.3 / +0.6 s). Pinned first_hammer still: plain WK-226
  would drop in the hammer's swing; WK-226b drops at the left spawner (clear, but 873 / 2,318 px lopsided: the only fair spot on that map
  is under the hammer). Then: run the batch, `wk_mark.py done|tried`, flip wk226b_on on pass.
- **Re-rank #14: CD9-03 folded in; Next-10 #8 (lane G, headless #5).** CD9 live (human seats): 4 drops in 36 stages, 3 collected within
  0.09-1.26 s, holder won 3/3; the one `synth_far` drop (gap 1,765) went to the far goat, so placement did not decide it. Bot clip
  `tools/out/rec/CD9_golden_scrap/`: GIRDER GAP `synth_gap` 918 / 918 px and FIRST HAMMER `spawner` 1,975 / 2,047 px, fair but uncollected, and
  FIRST HAMMER's tank sat inside the hammer's swing (`tools/out/wk/WK-CD9_46_golden_far_drops.png`). Add to Do: drop candidates inside a
  moving-hazard sweep (`MovingHazard.hazard_keepout()`) are filtered out next to the distance cap. Add to Accept: 0 drops inside a hazard
  sweep in the batch log. The banner half was not re-sighted (CD9: SHOWDOWN! hid no goat in any frame looked at); keep its still in Accept.
- **Re-rank #15: CD10-04 folded; Next-10 #5.** CD10 (`tools/out/wk/CD10_data/m1.json`, `m2.json` `showdown.drops`): 10 live drops, 4
  collected. BUMPER GAUNTLET `fallback` 2,261 / 1,286 px (uncollected); ATOLL `synth_far` 172 / 1,749 (near goat grabbed it in 0.2 s); THE
  SPINE `synth_far` 666 / 2,103 (uncollected); WRECKING TOWERS `synth_gap` with `sweep: true` (uncollected). **New:** both `synth_far` drops
  are one-sided (one goat ~10x closer), CD8-07's complaint by another route, so a far cap alone does not answer it. Path: the WK-226
  replication (RUNNING, spec §9, 605c91b) rules WK-226 (bar 1) and the hazard filter (bar 2, arm C) first; then a game-designer call on
  `synth_far` lopsidedness before any far-cap retry. If bar 1 fails, the producer re-ranks WK-226 itself (revert decided then, per DECISIONS).

### [x] WK-CD9 [P1][M] Creative-director cold playthrough #9 (recurring) — bc5e9a3 (SHIP on every mode; CD9-01..08 triaged at re-rank #14)
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #14 · Area: all
- When: after WK-225 + WK-222 + WK-226 + WK-223 land, or ~6 deliverables, whichever comes first.
- How: pinned snapshot, own port, real GPU, HumanSim5g unchanged so numbers compare with CD3-CD8.
- Scope: (1) the CD8 fixes in play: lobby back-out keeps seats (225), THE ASCENT opening (222), golden placement d_a/d_b + holder-wins (226),
  tag flips per tag-second (223), the Trials crests (224); (2) WR in sports Q4 if WK-175e has reached the ask; (3) Trials on a vertical course
  in 2P co-op (WK-210 bonk) and FLIGHT SCHOOL 4-9 (not judged at CD8); (4) human waits per circuit vs CD8's 9.8 s median (WK-206);
  (5) Rocketball kickoff goals on a HumanSim match (WK-201c); (6) the soak's findings if any landed as fixes.
- Accept: findings doc in `docs/audit/`, every finding mapped to a WK id, then producer re-rank #14.
- Status: done bc5e9a3 (`docs/audit/2026-11-21_cd9_playthrough.md`); re-rank #14 filed WK-232/233/234/217b + WK-CD10.

### [x] WK-229 [P3][S] Trials: clearing the last course stalls one frame ~363 ms (cold load of the CIRCUIT CLEAR screen, +7.4 MB) — ee512d3
- Area: perf / Trials · Owner: gameplay-programmer · Source: soak docs/audit/2026-11-21_soak_wk222.md F1 (1986bb7; the soak's evidence folder
  tools/out/wk/WK-222/ is NOT the WK-222 Ascent item — naming collision only)
- Do: pre-warm the circuit-clear screen/crest during the circuit (like WK-101's session art cache); check a second clear.
- Accept: same per-frame probe on 2 circuit clears: no frame > 33 ms at SOLVED -> CIRCUIT CLEAR.
- Status: **done ee512d3** (2026-11-21). TrialsHUD warms the celebration 1 s into the circuit: background-thread loads of
  TrialsVictory.tscn + this circuit's crest + victory rays + the match-end audio (scoreboard loop, win sting), then one hidden
  instance. Cold costs measured: scene 102 ms, crest 45, rays 23, add_child 7. Probe = the WK-101 per-frame recorder (drive off),
  1080p 120 Hz, last course force-solved (WK-222 TrialsSolver), 2 clears per session (Needle & Key, then Physics Lab): before
  242.7 / 115.5 ms, after 28.7 / 18.5 ms (+ a 3rd clear forced at GO, 17.9 ms); 0 frames > 33 ms. Celebration stills unchanged.
  Data: `tools/out/wk/WK-229_data/`. Not re-run: the soak's 363 ms was under 2 other Godot processes; this run had other agents' too.
- Watch (from the same soak, not items): W2 one 1.3 s slow patch at a brawl stage change in 239 (likely multi-Godot contention);
  W3 bot blocked-climb rate up vs WK-176 (brawl 0.61 vs 0.38/bot-min, rocketball 0.60 vs 0.26; <= 0.28 % of play) -> WK-164/218 + WK-127b.

### [x] WK-164b [P3][S] Re-rule WK-164 arm G (guard turn mult 2.0): motion win, failed only a noise-anchored couch own-goal bar — c9a84fa
- Area: sports bots · Owner: game-designer (bar) -> gameplay-programmer (lane B) · Source: docs/specs/wk164_sports_bots_r3_2026-11-21.md section 6 (2dcbe04)
- Evidence: G cut sharp guard turns 22.9 -> 3.6 per CPU-min (-84 %), `bot` CPU own goals 16.7 % = A0, all guardrails pass; P1h failed 7/143
  vs A0 0/138 (A0r 4/163, 201a/b OFF 31/910 = 3.4 %; A0r fails the same bar). Dropshot enemy-half share was not measured (harness bug).
- Do: designer sets a CI-based couch bar (e.g. Wilson upper <= pooled OFF + 3 pts at >= 400 `hum` goals); confirmatory G-only batch on fresh
  seeds with the Dropshot half counter fixed (read goal_zone group directly; Dropshot zones are style hidden). Env arm: GB_WK164R3=g.
- Accept: pre-registered bars pass -> `wk108b_guard_turn_mult` 2.0 BEFORE WK-205b's A/B (else 3.0 stays, as settled now).

### [~] WK-218b [P2][S] THE BOX motion excess is court data: mid-height blocks + ceiling + post bars in a small bumper court — attempted: A/B 5841427: B fails I1 0.913x, R fails I1/I3/I4b + hum goals; post-end underside ate block gain; no ship (DECISIONS 2026-11-22)
- Area: level design (levels/sports/the_box.json) · Owner: level-designer + game-designer · Source: WK-218 [~] (2dcbe04, spec section 2 M3 / 6)
- Evidence: BOX underside per CPU-min by surface vs CENTER: blocks 8.4 vs 3.3, ceiling 6.9 vs 1.6, post bars 5.5 vs 1.5; blockless hazard
  courts 1.4-2.4 total. Every bot arm left BOX at 1.9-2.4x stuck / 8.4-9.6x underside of the other courts' median; removing the danger
  reflex made it worse (20.4 -> 26.7). Bumpers relaunch goats at 1400-2200 px/s (tools/out/rec/WK-164_box_off f150-196).
- Do: design call on the BOX blocks (raise toward the ceiling, shrink, or drop like the hazard courts) and re-measure with the 201a rig.
- Accept: WK-218's bar (BOX stuck + underside within 1.5x of the other courts' median, same rig) + a WK-93 recording viewed + court still reads.
- **Re-rank #14: Next-10 #4 (lane Lv; re-measure = headless #6).** Design call now (no Godot). Deps: do not edit `the_box.json` until the
  sports A/Bs that measure on BOX are in (WK-201c's HumanSim courts are BOWL + BOX; WK-109b if its rig uses BOX), or their arms compare two
  different courts. CD9's full BOX match did not flag bot stuck (6-2, median point 6.1 s): the evidence is the WK-164 batch, not a couch sighting.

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
### [x] WK-232 [P2][S+S] (CD9-01) SKY LADDER's hint leads a literal player into a dead super press, and a refused super press is silent — 232a 7cae6fc/ae5fc28 (director-accepted); 232b c40255f + sound SHIP -8/-14 dB 70478cb; 232b art fixes applied 8d49642, AD Ship d8d09e9; CD10 PASS c80f2ec (3/3 HOME on the hint; refused press logged + puff; hover rider not flagged)
- Area: trials (teaching) + brawl (super feedback) · Owner: (a) ui-ux-designer (copy) -> level-designer (course JSON) · (b) game-designer +
  sound-designer -> gameplay-programmer · Source: WK-CD9 CD9-01 (WK-228 notes A + B, seen in play)
- Evidence: FS3 SKY LADDER 2P: P1 held A straight up and pressed X at the first sputter (fuel 7.9). Super not armed (`is_super_aiming` false
  0.15 s later), SfxLog only more `jet_sputter`; P1 fell from y -2,309 to the deck, ~2,800 px (`WK-CD9_28_sky_sputterX.png`,
  `CD9_data/sky.py.txt`). The panel then read "FLY UNTIL YOUR TANK IS LOW, THEN PRESS X" (`levels/courses/tut_03_sky_ladder.json`), and
  CONTROLS says "SPUTTERING? NO SUPER" (WK-228): the two pull against each other. Note B: an airborne dry press is silent; a grounded one is
  rescued by `_sb_buffer` when the next floor bounce refuels (`CD9_data/noteb.py.txt`), so Brawl rarely shows it and the floorless climb does.
  CD8 also took "several attempts" here.
- Impact: every newcomer, on course 3 of the circuit that teaches the super (the decisive verb, GAME_ESSENCE). Following the instruction
  fails silently and costs the whole climb.
- Split (separate lanes, can run in parallel):
  - **232a [S] (lane T)** hint copy, e.g. "FLY HIGH, THEN PRESS X BEFORE YOU SPUTTER" (device-aware glyphs as today). 28 px floor, fits the
    panel, true against CONTROLS' "SPUTTERING? NO SUPER". Ride WK-234 in the same pass (same files, same owner).
  - **232b [S] (lanes F + A)** a refused super press (fuel < `super_boost_min_fuel`, not rescued by the buffer) gives one short dry cough on
    the WK-48 sputter tell plus a small "no" puff, per goat, rate-limited. It must read differently from WK-175c's blocked-refund "tok"
    (that one means "the wall did not pay") and stay under the KO / super stingers (WK-170). Tuning in its own block.
- Accept: (a) SKY LADDER start still at 1080p with the new hint, kb + pad glyphs, ui-ux nod. (b) a WK-93 strip of an airborne dry press showing
  the cue, the SfxLog entry, and no cue on a buffered press that fires; `measure_run.py` level under the stingers. Unheard by a human.
- Status: done (232a + 232b; art fixes 8d49642, AD re-grade Ship d8d09e9; WK-CD10 PASS in play). Re-rank #14 Next-10 #1, ticked at #15.
- 232a built 7cae6fc, ux FIX 4e8ab8b (shorter line, see WK-234): hint "FLY HIGH, THEN PRESS  X / K  JUST BEFORE YOU SPUTTER" (glyph row, one line; panel 717 px pad / 797 px mixed, was
  629). Re-measured in-engine (1P pad, hold FLY + up from GO, X at fuel F): HOME for F 40 down to 10.5, short for F >= 45, refused below 10,
  so the window is the last ~1 s before the sputter. Literal pilot (X at fuel 15, not sputtering) HOME on pad and on keyboard (Space/K/W).
  Stills: `tools/out/wk/WK-232a_{pad,kb}_fs3_1p.png`, `WK-232a_pad_fs3_{2p,4p}.png`, `WK-232a_mixed_fs3_2p.png`, climb
  `WK-232a_sky_{pad,kb}_{press,after}.png`. ux nod pending.
- 232a ux fixes applied ae5fc28: hint now "FLY — TAP  X / K  JUST BEFORE YOU SPUTTER". The ux-suggested "FLY UP — PRESS ..." measured
  715 px mixed 2P (bar <= 650, the doc estimated ~640); every variant keeping both "UP" and "PRESS" plus "JUST" stayed > 650, so "UP" and
  PRESS->TAP went (TAP = FS2's verb; the glyph still follows a verb). Panel 568 px pad 1P/4P, 648 px mixed 2P. Window re-checked: X at 40 / 15
  / 10.5 HOME, 45 short, 7.9 refused; a 4-frame tap at 15 and 10.5 HOME. Mixed 2P mid-climb still at P1's press
  (`WK-232a_ux_mixed2p_climb_press.png`): panel x 77-725, P1 sprite + tag x ~790-855, clear; P1 HOME after the tap. Intro stills
  `WK-232a_ux_{pad,kb}_fs3_1p.png`, `WK-232a_ux_mixed_fs3_2p.png`, `WK-232a_ux_pad_fs3_4p.png` (4P: P3's lane under the panel = WK-234b).

- 232b spec ready f71ba32 (docs/specs/wk232b_refused_super_cue_2026-11-21.md): third burst of jet_sputter.ogg x0.78 on SFX bus, -10/-16 dB,
  soot ring + red nozzle blink + 3 px nope-shake, buffer-aware trigger; builder stops and reports if heard-vs-under-stingers bars conflict in
  -13..-8 dB. Build on the next free rendered slot. Parked: WK-232c fuel-notch blink (UI lane) only if CD10 still sees confusion.
- 232b done c40255f (spec f71ba32, all values as specced, nothing tuned). Event checks (live, kb AND pad device 0, SKY LADDER): A / B 1 cue each,
  air, no super_aim, latency 0.167 s from the edge; C held = 1 cue at 0.250 s; D mash 5 taps = 3 cues + 2 gapped; E grounded press rescued
  (super_launch, rescued +1, 0 cues); fuel 12 / hitstun / 0.45 s post-super = 0 cues; Brawl spawn-truce press = super_locked only (also 4x in
  the brawl recording); 0 sputters heard within 0.3 s after a cue; GB_WK232B=0 -> 0 cues, 0 ring / glow nodes (sfx / vfx arms checked).
  Voice: SFX bus, -10 dB, pitch 0.78+-0.03, playback from 0.143 s.
  SOUND (recordings WK-232b_trials(+_off) SKY LADDER seed 7 music 1 -DryPress -KeepHuman; WK-232b_brawl(+_off) 60 s): the_bowl is a SPORTS
  court (levels/sports/) - Brawl on it kills every goat at spawn - so the brawl pair ran on bumper_gauntlet (WR walls, KOs, supers).
  * Heard (Trials), OFF first: OFF in-band rise med +4.0 / min -0.4 (6 of 12 OFF windows >= +4: the max-50ms vs pre-RMS window is biased
    ~+3 dB) -> OFF fails "every cue >= +4" only through its minimum. ON: med +6.1, min +4.7 -> passes. Isolated (ON-OFF difference, runs
    sample-identical): cue 50 ms max -27.6 dBFS broadband / -28.5 in 200-900 Hz, +4.2 dB over the in-band bed (min +3.5). Thin, ~4 dB
    under the spec's estimate (bus chain). -8 dB would give ~+6.
  * Under the stingers as written FAILS FOR OFF TOO: the cue window's broadband max is the brawl bed (ON med -19.1, OFF -19.9 dBFS), only
    5-7 dB under the KO window median (-13.1 / -12.4) -> unreachable at any cue level (WK-189 lesson). Re-derived with the isolated cue:
    -27.6 dBFS = 14.5 dB under the KO median, 13.2 dB under super_fired (-14.4). 0 cues on Stingers. Ceiling clusters ON 12 / OFF 8, but
    the arms diverge (RNG) - every cluster sits on a KO / smash / super, same rate per super (0.46 vs 0.47).
  * Not the tok: recorded tok windows are dominated by the same contact's spring bounce (added-spectrum centroid 1284 Hz) - unmeasurable
    in the mix. Isolated cue centroid 513 Hz, <250 Hz share 0.11 (spec file 488 / 0.13); tok file 140 Hz -> 3.7x (file-based). near_tok 0.
  VISUAL: luminance change at the nozzle core (r 12 px) vs the frame before: day (SKY LADDER) -57, night (the_bowl Rocketball) -27, sepia
  (Pinball Pit) -56 (bar 15). At r 22 the moving body muddies it (day -4..-10). With the spec's numbers the 8 blobs overlap: it reads
  as one dark soot ball + red halo, not a ring; it spawns at the spec's nozzle point (belly, as WK-175c's sputter), not on the jetpack
  art; at full 1080p on the night court it is small (reads if you watch your goat). Strips: WK-232b_strip_A_trials / _cue_brawl /
  _tok_brawl; stills WK-232b_{day,day2,night,sepia}_1080 + _crop (tools/out/wk/), data + scripts tools/out/wk/WK-232b_data/.
  Edge left as specced: a super held THROUGH hitstun gives a fresh edge on the first free frame and can cough then. Not done: art-director
  / ux nod ("different from the tok", "reads as fail"); director ruling on the re-derived sound bars. Unheard by a human (listen list 2b).
- 232b art fixes applied 8d49642 (AD Fix docs/audit/2026-11-21_wk232b_wk233_art.md §1, exact values): soot = child 0 of the goat, z 0,
  local_coords false, at new Tuning.wk232b_nozzle_px 44 opposite the LIVE thrust direction (new Player.wk232b_thrust_dir: stick or UP, as the
  flame; get_aim() is the last stick aim and missed the flame when the stick is neutral); ring_scale 0.8, ring_speed 150, new ring_gravity 140;
  glow_scale 1.1, colour (1.0, 0.22, 0.10), new glow_blinks 2, glow_s 0.18 (on .05 off .04 on .05 fade .04); shake 6 px. ALSO FIXED: the
  puff's colour ramp ended OPAQUE WHITE (add_point() re-sorts, so set_color(1) hit the mid stop): the v1 white end-of-life blobs were this.
  The same pattern is in ~10 other ramps (Juice tok puff L295 + sputter L344 + flare/burst ramps, Player WK-48 puff L572 + fire ramps, Ball,
  GoalZone) - NOT touched (graded looks), file as its own item.
  Re-shoot (live 1080p, every rendered frame at ~120 fps, strips show every 2nd = 60 fps; tools/out/wk/WK-232b_v2_*): frames_{dayA_fly,
  day_freefall, night_gauntlet, bowl_red_neutral, bowl_red_aimdown, butch_sepia}.png + matching _1080.png (f+0 full frame); WK-93 strips
  WK-232b_v2_strip_{A_trials,cue_brawl,tok_brawl}.png (30 fps). Ship bar: (1) no soot inside the outline - dark-pixel count inside 0.85 x body
  radius never rises above the before frame in any case (e.g. butch 203 -> 211-219, night 214 -> 194-224); (2) two separate glow peaks in
  every strip (red excess at the nozzle on 0-0.05 s, off ~0.06-0.08 s, on ~0.09-0.15 s); (3) lumps at 1080p: yes when the goat rises or falls
  away from the puff (dayA_fly 3-4 lumps, butch_sepia 2-3, bowl_red_neutral 2-3), but a goat in free fall / hovering hides most of the puff
  behind its own body (day_freefall, night_gauntlet: only a dark lip under the belly); (4) night: the double pulse is clear on the gauntlet
  sky; on the_bowl the blink sits on the red fuel arc (neutral stick) - rhythm only, judge in motion; the_bowl is now the WK-233a sunset
  painting, so the night still is bumper_gauntlet; (5) luminance at the nozzle core vs the frame before: +27..+65 at the blink peaks on every
  sky (bar 15). Aim-down: blink + puff above the head, clear of the arc, but the P1 tag flipped over the head at f+2 and covers part of the
  2nd pulse. Shake not graded from stills (CD10).
### [x] WK-234 [P3][S] (CD9-08) FLIGHT SCHOOL 5-9 have no hint line; PENDULUM PASS needs one most — 7cae6fc; ux FIX 4e8ab8b: FS6 -> "AIM A SUPER  X / K  ACROSS THE LAST GAP" (pilot proof + plain-tap control fails), FS3 (232a) -> "FLY UP — PRESS  X / K  JUST BEFORE YOU SPUTTER" (mixed 2P panel <= 650 px + mid-climb still); FS5/7/8/9 Ship; ux fixes applied ae5fc28
- Director 2026-11-21: FS3 final "FLY — TAP  X / K  JUST BEFORE YOU SPUTTER" accepted without a second ux round (meets the ux verdict's numeric
  accept: mixed 2P panel 648 <= 650 px, P1 clear mid-climb, window 10.5-40 re-checked; keeps "JUST"; TAP matches FS2). CD10 watches FS3/FS6/FS8.
- Area: trials (teaching) · Owner: level-designer + ui-ux-designer · Source: WK-CD9 CD9-08
- Evidence: FS5-9 panels show only "0 of 2 HOME" (`WK-CD9_31_fs5_intro.png`, `WK-CD9_34_fs8_intro.png`, `WK-CD9_35_fs9_intro.png`); none of
  `levels/courses/course_01_tank_run` .. `course_05_the_climb.json` has a `hint`. FS8 PENDULUM PASS, the circuit's first timing hazard, beat
  CD9's blind pilot 23 times; the swing arcs read (`WK-CD9_34_fs8_sheet.png`) but nothing says to wait.
- Impact: a first-time couch on the tutorial circuit; the hint line is how FS1-4 teach, and it stops at the hardest course.
- Do: one-line `hint` in the course JSON for FS5-9, at least FS8 ("WAIT FOR THE SWING, THEN GO") and FS6 FUEL LINE ("SAVE A SUPER FOR THE
  LAST GAP"). Data only; pull together with WK-232a.
- Accept: 1080p intro stills of FS5-9 with the hint inside the panel (28 px floor, safe area, panel still clears goat / deck / goal per
  WK-202); ui-ux nod.
- Status: DONE 7cae6fc (with WK-232a). Hints: FS5 "FLY EACH GAP — BOUNCE TO REFUEL", FS6 "SAVE A SUPER FOR THE LAST GAP", FS7 "TINY PADS — /
  SLOW DOWN, THEN DROP ON EACH ONE", FS8 "WAIT FOR THE BALL TO SWING AWAY — / THEN CHASE IT ACROSS", FS9 "ZIGZAG UP PAD BY PAD — / REFUEL ON
  EACH ONE" (`/` = authored line break). FS8 wording is NOT the suggested "WAIT FOR THE SWING, THEN GO": a scripted pilot (flat flight, altitude
  hold ~y950, 300 px back from the edge) that went the moment the ball crossed the bottom cleared when the ball was swinging AWAY (follow it)
  but was hit 5 of 6 when it was swinging TOWARD the goat (it sweeps over the near edge as it rises), so "swing past" is only true one way.
  Stills 1080p 1P + 2P pad, FS8 2P: `tools/out/wk/WK-232a_pad_fs{5..9}_{1p,2p}.png`; every panel clears goats, decks and goal. Nit: on FS9 the
  552 px panel (SubLabel min width) touches the left edge of the upper-left pad by ~20 px (pads are not a panel cost). ux nod pending.
  Level-design note for the producer (not fixed here): PENDULUM PASS's window is tight even when timed right. From 300 px back, a go
  0.12-0.25 s after the away swing was hit 4 of 4 (crossing ~1.65 s vs the ~1.7 s return), and waiting closer than ~250 px gets the goat hit
  by the toward swing at bounce apex. A human with reaction time needs a running start. Candidate CD10 watch / retune (period_s or arc_deg).
  **CD10:** hints PASS (`WK-CD10_38_fs5_intro` .. `42_fs9_intro`); its pilot died 3 times in 60 s on FS8 (CD9: 23) and finished with a
  move-to-goal fixture, so the window was not judged by real play -> WK-CD11 watch (5). Retune only if CD11 files it.
- ux fixes applied ae5fc28 (verdict 4e8ab8b): FS6 now "AIM A SUPER  X / K  ACROSS THE LAST GAP" (553 px pad 1P, 633 px mixed 2P). Pilot on the
  last pad (fuel 40, stick held, X 0.2 s): stick RIGHT reaches HOME when pressed on the rise / near the apex of the pad bounce, pad 5/5 and
  keyboard (D+K) 5/5; pressed late in the fall (vy > ~250 down) it lands short (pad 0/2, kb 0/1). Unsteered X = straight up, 0/6 (pad 4, kb
  2): the AIM word does work. Up-right mostly overshoots the gate (pad 4/8 HOME, several by a bounce off the goal pad), so the string stays
  "ACROSS". Stills `WK-232a_ux_{pad,kb}_fs6_1p.png`, `WK-232a_ux_mixed_fs6_2p.png`. FS3 copy: see WK-232 (232a line).

### [x] WK-217b [P3][S] (CD9-07) Brawl arena select doesn't open on the last circuit (court select does) — ce6b171
- Area: menus · Owner: ui-ux-designer -> gameplay-programmer · Source: WK-CD9 CD9-07 (follow-up to WK-217, 3c5f226)
- Evidence: after a full SCRAPWORKS match and QUIT TO MENU, re-entering Brawl -> arena select opened on MEADOW MILE with no LAST PLAYED tag
  (CD9 watch log, `CD9_data/`); Rocketball court select in the same session opened on LONG HAUL with its tag (`WK-CD9_19b_longhaul_focus.png`).
- Impact: every Brawl re-entry through the lobby; a Mario Kart-bar inconsistency between two select screens.
- Do: apply WK-217's LAST PLAYED focus + tag to every arena-select entry in the session, not just CHANGE ARENA from the end row.
- Accept: 1080p stills: fresh Brawl entry after a played circuit lands on it with the tag (pad + keyboard); a cold session still opens on the
  first card with no tag; ui-ux nod.
- Status: DONE ce6b171. Root cause: MatchConfig's arena fields are shared by every mode, so CD9's Rocketball / Trials / Dropshot picks
  overwrote SCRAPWORKS before step 9's Brawl entry (a same-mode lobby re-entry already worked; reproduced pre-fix: Dropshot between ->
  MEADOW MILE, no chip). Fix: GameConfig.arena_memory per mode_id (ArenaSelect.activate + Trials NEXT CIRCUIT write it), last_played_card
  reads it. 1080p stills `tools/out/wk/WK-217b_*`: 01 cold = MEADOW MILE no chip; 04 pad after Rocketball + 09 kb after Dropshot =
  SCRAPWORKS + LAST PLAYED; 05 Rocketball re-entry = THE BOX + chip; 10 CHANGE ARENA (signal emitted, not a real end-card press) = HIGH
  WIRE + chip. ui-ux nod not given (author self-check only).

### [~] WK-233 [P3][S call] (CD9-06) Rocketball court cards promise looks the courts don't have in play — 233a DONE: wired c573fcc, AD final Ship x4 67ad379; 233b (HAMMER YARD/SCRAPHEAP/MINEFIELD/CRUSHER, P4) remains
- Area: art (sports) · Owner: art-director (call) -> art pipeline / level-designer · Source: WK-CD9 CD9-06
- Evidence: LONG HAUL's card is a sunny daytime pitch (`WK-CD9_19b_longhaul_focus.png`), THE BOX's a warm orange interior; in play both are the
  same dark night stadium (`WK-CD9_rb1_sheet.png`, `WK-CD9_rb2_sheet.png`). All 7 Rocketball courts in `levels/sports/` use `"backdrop":
  "enclosed"`. Dropshot's three courts keep their cards' promise (CD7/CD8).
- Impact: every Rocketball court pick; "the sunny long one" plays the same stadium. Visible polish gap, no gameplay cost.
- Do (call first, S): art-director picks one route and sizes it here before any build: (a) a per-court tint / time of day on the shared
  stadium matching each card's palette (data + shader param, S-M); (b) repaint the 7 cards to the shared stadium (art generation, M);
  (c) a painted backdrop per court (**L: split before pulling**; scope-check, it is new content). May ride WK-207.
- Accept: per the call; at minimum a card-vs-play still pair per court that reads as the same place; art-director Ship.
- Status: open. Next-10 #10 (the call only).

- **Art call 19b00f2 (docs/audit/2026-11-21_wk232b_wk233_art.md): per-court paintings grouped by setting, split.** WK-233a (P3, M = S art + S
  wire): CENTER + LONG HAUL share a sunny stadium painting, THE BOWL a sunset edit of it, THE BOX a warm indoor hall; 3 INTERIORS entries in
  ArenaRenderer.gd + 4 level files + catalog; WK-66d pipeline. WK-233b (P4, M): HAMMER YARD + SCRAPHEAP dusk scrapyard, MINEFIELD, THE CRUSHER.
  Tinting the night stadium and repainting cards to night were both rejected (WK-66d "coloured night, never the old black stadium").
- **233a art:** 95cfbc2 (v1) -> AD grade 9d09ae2 (day Ship-to-wiring, sunset Fix, box Reject: brief misread the card) -> b00aafc (sunset
  re-graded C* 41.3; box v2 = inside a cardboard box, wall hue 33.9 / sat 0.61, all bars pass). Director looked: both v2s on-card. NEXT:
  233a-2 wiring (3 INTERIORS in ArenaRenderer.gd + 4 level files, edge colours in CATALOG rows) on the next free rendered slot, then the AD's
  Accept 1-5 (1080p in-game stills paired with cards) for the final Ship. Grade scripts post.py/bars.py live in tools/out/wk233a/ (promote).
- **233a wired c573fcc, AD final grade pending.** INTERIORS stadium_day / stadium_sunset / box_hall + 4 level files (the_box.json: painting +
  sky_top/sky_bottom only). Stills (port 9102, 1080p, 2v2 bots + idle P1): tools/out/wk/WK-233a_<court>_{kickoff,rally}.png = card | still
  pair, _1080 = raw still; plus WK-233a_the_box_goalshake_1080.png / the_bowl_goalshake_1080.png (no letterbox / housing band on goal shake).
  In-game bars (L* vs post #F4F6F9 96.8, p95 of the backdrop): above / below the ceiling bar dL* 45-50 on all 4; inside the posts 45-51 on
  day/bowl, 35 on THE BOX (tightest, still >= 30). Ball reads on all 4 (white + dark outline + gold band); THE BOX's lit wall centre L* ~68
  is the closest call. Day side-ramp watch: sky band L* rises ~50 -> ~60 over the first ~400 screen px inside each post, then a flat ~60-63
  plateau; reads as a soft sky vignette to me, not a lit shaft - AD to judge on WK-233a_center_pitch_rally / long_haul_rally (move the ramp
  to x <= 12 % if it reads as a column). THE BOX: the card's lamp pods sit above the crop (top of the frame shows the dark box-top bevel only);
  the box read comes from the angled side walls outside the posts.
- **Re-rank #15:** 233a AD final Ship 67ad379; WK-CD10 PASS in play (LONG HAUL card = day pitch, THE BOX = caramel box:
  `WK-CD10_29_longhaul_card.png` vs `WK-CD10_rb1_c018_0.png`, `WK-CD10_31_box_focus.png` vs `WK-CD10_rb2_c004_0.png`). 233b (HAMMER YARD /
  SCRAPHEAP / MINEFIELD / THE CRUSHER) stays open: on deck #5, P3/M, art lane.
### [x] WK-234b [P3][S] Trials objective panel ignores platforms: covers FS9 left-column pads (2P) and P3's lane in 4P Sky Ladder — 720cb83
- Area: trials UI · Owner: gameplay-programmer · Source: ux verdict docs/audit/2026-11-21_wk232a_ux.md item 3 (4e8ab8b)
- Do: add `Tuning.trials_panel_surface_cost = 8.0` per px² of course surface covered (switch), so the dock chooser avoids platforms.
- Accept: FS9 2P panel in the mid-left slot clear of the climb; 4P Sky Ladder P3 lane clear; 1P layouts unchanged; stills.
- Status: DONE 720cb83 (ux nod pending). Surfaces 8/px^2 + REACH_GOAL climb lanes 8/px^2 (one lane per goal ring, seat centre -> ring) +
  spawn footprint clipped at the start deck's bottom + a spawn-protected goat > 200 wpx off its spawn no longer dims the dock. Natural FS
  stage flow, pads: 1P FS1-9 docks UNCHANGED; 2P FS9 top-left -> bottom-left (not mid-left as the verdict expected: bottom-left is rank 4,
  also clear of the shaft for the whole climb), FS2/FS3 bottom-left -> bottom-centre; 4P SKY LADDER mid-left -> bottom-centre (P3 lane
  clear mid-climb), FS2 same, FS9 top-left -> mid-left. 0 in-play moves and 0 dims over 54 natural stages + 9 climb runs. Side effect:
  NEEDLE & KEY 1P 6/8 courses top-centre (over wall pillars) -> bottom-centre, 1/8 -> top band; GOAL RUSH 5 + 7 -> top band (off a pillar).
  Not fixed: FS9 1P keeps the slot-1 corner touch (as the verdict predicted). Evidence tools/out/wk/WK-234b/ (gitignored): 1p/2p/4p
  before/after sheets, 4p_skyladder_midclimb, fs9_2p_climb, nk/goalrush side-effect sheets. QA arm GB_WK234B=0|1|surf|lane.

### [x] WK-235 [P2][S] ~10 particle colour ramps end on opaque white (Gradient.add_point re-sorts stops; later set_color hits the middle stop) — eea780c
- Area: VFX · Owner: gameplay-programmer + art-director · Source: WK-232b (8d49642) builder: the refusal puff ended as a white blob for this reason.
- Evidence: same pattern in the WK-175c tok puff + sputter, flare/burst ramps, WK-48 puff + fire ramps in Player.gd, Ball.gd, GoalZone.gd; the
  pale tail under the WK-48 sputter is likely it.
- Do: grep the add_point-then-set_color pattern; build each Gradient with all stops at once (offsets + colors arrays) keeping the INTENDED
  colours; before/after frame strips per effect; art-director grade (these looks were graded with the bug in, so each needs a look).
- Accept: no ramp ends on unintended white; per-effect strips; AD Ship.
- AD (d8d09e9): visible in shipped looks (tok puff dark half ends white; white disc under a falling goat). P3 -> P2; batches with an AD
  re-grade each: tok puff+sputter, then WK-48 puff+thrust, then the rest.
- Status: DONE code + strips, AD re-grade per batch pending. 13 ramps fixed (offsets + colors at once, authored stops, no retune):
  B1 6e31acf Juice tok puff L293 + tok sputter L342; B2 00e036d Player thrust fire L571, cyan L389, WK-48 puff L620; B3 eea780c Player
  streak L364, Juice flare L480 / super blast L536 / death sparks L695, RingOfFire L112, PowerupSystem black-hole streaks L543,
  PowerupSpawnDirector telegraph L129, ShowdownDirector golden telegraph L901. Untouched (already correct: add_point AFTER both set_colors, or
  index 2): Ball L322, GoalZone L301, PowerupBubble L172/L286, Player flair L486/L494 + tint L2569, Juice death flair L703. Live ramps probed
  in-engine after the fix. Strips (every rendered frame at ~120 fps, crop 420 px at 1080p brawl/Trials zoom, row 1 = BEFORE, row 2 = AFTER):
  tools/out/wk/WK-235_{tok,sputter,dry,fire,cyan}_{dusk,day}.png, WK-235_{streak,flare,superblast,death,ring,bhstreaks,spawntel,sdtel}_dusk
  .png, _day for superblast/death, 1:1 crops WK-235_{fire_dusk,cyan_dusk,cyan_day,flare_dusk}_1to1.png. dusk = sky_ladder_brawl, day = FLIGHT
  SCHOOL 1; `dry` = hold FLY from fuel 14 through empty then free fall = the WK-232b day_freefall white disc (gone after). Looks that changed
  noticeably (AD grade): tok puff (dark half now dark, lingers to ~0.6 s), sputter (no white ball), WK-48 soot (brown trail, faint on dusk),
  thrust fire (orange-gold tongue, no white specks), super blast cone (warm, shorter), Ring of Fire (orange flames, not pale specks), golden
  telegraph (gold, not white). Barely visible: cyan (bluer), streak (mid fainter), flare, KO sparks, black hole, spawn telegraph. Note: the
  rainbow-flair streak hard-codes alphas 0.95/1.0 (it copied the bugged stock values) - left as is, AD call.

- AD grade 5823ab3: batch 1 Ship, batch 2 Ship, batch 3 Fix (streak alphas) -> applied 114bb36 (Tuning.streak_mid_alpha 0.95 / streak_head_alpha 1.0,
  shared with rainbow flair). Golden telegraph stays normal blend. Follow-ups WK-239, WK-240.
### [x] WK-236 [P2][S] Tooling: the stuck counter counts goats held still during the kickoff countdown (inflates fast-scoring courts) — 2bb5ff1
- Area: QA tooling (harness/MatchRecorder) · Owner: gameplay-programmer · Source: WK-218b spec (5baa335): ~4.8/min of BOX's stuck count is
  goats frozen in kickoff slots. Affects every sports "stuck" bar (WK-164/164b/218/201c guardrails).
- Do: exclude frames where the goat is input-locked (kickoff freeze / countdown) from stuck; re-derive the OFF values of open prereg'd bars
  that use stuck BEFORE their batches run (note in each spec), not after.
- Accept: stuck per CPU-min recomputed on the WK-164b OFF data with and without the fix; table per court.
- Status: resolved by WK-236 (see hash in the header). The batch counter (`round_stats.motion_health.stuck_episodes`) was already clean.
  PartyMatch resets it on GO and snapshots it on STAGE_END entry. On WK-164b OFF, counter = COMBAT-sampled `stuck_starts` on every
  stage (2346/2346 `bot`), with 0 locked episodes on every court, so the table with and without the fix is identical (BOX 16.03, other-7
  median 8.34, W1 1.92x). The frozen-goat edges were in the WK-93 MatchRecorder event stream only: WK-164_box_off had 63 events, 14 in
  COUNTDOWN and 15 in the goal freeze, and COMBAT-only gives 17.0 per CPU-min, which matches the batch. MatchRecorder now logs those edges
  as `stuck_locked`. Audit tool: tools/wk236_stuck_audit.py. Notes added to the WK-218b, WK-205b §14.4 and WK-201c §9.15 specs (no bar
  line changed). WK-218b I2's OFF is the full BOX counter, 16.03, not ~12.2.

### [ ] WK-237 [P3][S] Bots: the ceiling target limit is measured from the level bounds, not the ceiling (sits at or inside the ceiling)
- Area: bots (InputBot) · Owner: gameplay-programmer · Source: WK-218b spec (5baa335) follow-up 1. Lane B.
- Do: clamp bot vertical targets to (ceiling surface + margin), not bounds; A/B with the WK-164b rig (motion bars).
- Status: open. On deck (after WK-205b's batch, lane B).

### [ ] WK-238 [P3][S] Bots: sports keepers park inside the goal mouth (counts as stuck, blocks their own clears)
- Area: bots (InputBot keeper role) · Owner: gameplay-programmer · Source: WK-218b spec (5baa335) follow-up 2. Lane B; pair with WK-230.
- Status: open. On deck.

### [x] WK-239 [P2][S] Additive VFX wash out to white/lemon on bright day skies (thrust fire, super blast, cyan, paid flare) — 1ec5346
- Area: VFX · Owner: gameplay-programmer -> art-director · Source: WK-235 AD grade (docs/audit/2026-11-21_wk235_art.md, 5823ab3)
- Evidence: Flight School day sky ~RGB 39,207,253; additive orange clips to pale lemon/white, so the thrust trail does not read as fire on day.
- Do: keep additive only for a short hot core; draw the tail with normal (mix) blending.
- Accept: on day the trail's blob cores read orange (hue 25-45 deg, sat >= 0.6); strips on day, dusk and night; AD Ship.
- Status: BUILT 1ec5346, awaiting the AD grade. Emitter = authored ramp at MIX; additive twin (Juice.wk239_make_core) only for the first
  wk239_core_s (0.1 s; super cone wk239_core_super_s 0.2 s: 0.12 lost the dusk/night launch glow). Day FS1 trail mid-life blob cores
  hue 60 / sat 0.02 -> 38.4 / 0.74 (83 % in band); super cone cores sat 0.07 -> 0.67 (hue 27: late embers go red by the authored end stop);
  flare 60 / 0.42 -> 39 / 0.76. Cyan on day: white specks -> cyan core + blue tail (blue on the blue sky stays low-contrast). Watch
  for the AD: super cone glow on dusk/night now ~100 ms (was ~200), the flare flick is orange not gold at 100-150 ms. Strips
  tools/out/wk/WK-239_{fire,superblast}_{day,dusk,night}.png, WK-239_cyan_{day,night_dusk}.png, WK-239_flare_{day,dusk_night}.png.

- Art-director SHIP ea4e002 (docs/audit/2026-11-21_wk239_wk240_art.md).
### [x] WK-240 [P3][S] WK-48 soot puff is faint on dusk skies (same brightness as the sky) — 4e7533a
- Area: VFX · Owner: gameplay-programmer · Source: WK-235 AD grade (5823ab3)
- Do: add `Tuning.wk48_puff_soot_pale = Color(0.76, 0.72, 0.68, 0.75)` for half the puffs (two-tone, like the tok puff); do not just darken
  (0.2 vanished on the_bowl). Accept: dusk + day strips; AD Ship.
- Status: BUILT 4e7533a, awaiting the AD grade. Second emitter (_wk240_puff_pale) mirrors the soot one; blobs split 2 + 2 per cough.
  Draw order chosen from strips: pale on top washed the day soot column out (fewer dark blobs + pale over them), pale UNDER keeps day
  as strong as soot-only and still turns the dusk olive smear into a clear grey haze (pale-on-top is a touch brighter on dusk). Strips
  tools/out/wk/WK-240_dry_{day,dusk,night}.png rows = OFF / pale-on-top (not shipped) / pale-under (shipped). Cough timing is jittered,
  so columns are not cough-aligned between rows.

- Art-director SHIP ea4e002 (docs/audit/2026-11-21_wk239_wk240_art.md).
### [x] WK-241 [P1][L epic] OWNER REQUEST: Herd expansion 6 -> 10 goats; the 4 new ones much bolder (goth, devil, rugged bearded, +1) — 5bada6f (sports half via WK-244; CD13 aa02180)
- Source: owner 2026-11-21 (docs/feedback/owner_2026-11-21_herd_expansion.md). Same body proportions/hitbox (balance).
- Split: 241a art brief (art-director) · 241b lobby picker for 10 (ui-ux spec -> gameplay-programmer) · 241c code inventory + data
  (roster, colours, CPU names, every per-goat table) · 241d generation + grading per goat (art pipeline) · 241e wiring + rendered checks
  (lobby, HUD, tags, end cards, Trials crests if per-goat) · 241f bleats (ElevenLabs SFX or CC0) · 241g colour set re-check for 10
  (CC-8 colourblind) · then a CD pass on the new cast.
- Status (re-rank #17): **DONE**: all 10 goats in all 4 modes (Brawl / Trials via the 241 slices, sports via WK-244 5bada6f; rendered SHIP
  WK-CD13 aa02180). Residuals (P3/S, not blocking) are on deck #4 under the Next 10. Earlier: in progress (241a/b/c started 2026-11-21). 241b built e8a7d98 (SELECT BAR, roster-size driven, shipped roster still 6; QA env
  GB_QA_ROSTER10=1 for a 10-goat test roster; stills tools/out/wk/WK-241b/; ui-ux grade per spec §11 pending; not done:
  score-screen / victory capture with new goats, the optional NEW! chip, new-goat art/names/bleats (241d-f)).
  241e wired 3bdd9d8 (MOPE/IMP/GRIT/CHIVO = roster 7-10, SKIN_FRAMING rows, temp borrowed bleats # WK-241f, QA placeholders retired,
  text_on_dark fix for deep-goat names on chocolate plates; rendered C/D pass per goat in STATUS, stills tools/out/wk/WK-241e/).
  241f DONE eb391c7 (files dd991ce): own bleats wired at pitch 1.0, trims measured in game (MOPE -2.5 / IMP 0 / GRIT +1.5 / CHIVO -1;
  all four inside the six's M band, ghosts within -0.3..+1.5 dB of BUTCH's), 8 .ogg.import. F1 DONE eb391c7: top-band announcer via
  text_on_dark(c, Tuning.herd_arena_text_min_l 62) (MOPE on the nebula read only weakly at 55), centre + match-end text at the 55 floor; empty-slot
  silhouettes captured (IMP / GRIT / CHIVO read by shape, MOPE a soft blob with a hair hump: weakest, not identity-critical).
  Still open: ux grade with real art, intake padding trim (CHIVO/GRIT bottom
  rows; IMP/MOPE right pad only with a ball_frac change), CATALOG / bible / CC docs, GhostLegend title still uses the raw goat colour
  (not checked for the deep goats).

- **AD in-game grade 739e57d: MOPE / IMP / GRIT / CHIVO all SHIP.** Blind read PASS (beb3c0d). F1 (before CD10): MatchHUD._run_top()
  announcer ("FIRST BLOOD!") uses the raw goat colour with no plate - pass it through PlayerIdentity.text_on_dark(); add
  Tuning.herd_arena_text_min_l (~62) if MOPE on the nebula is still weak; check _center_text backing. Not done: tritan + greyscale sims,
  lobby empty-slot silhouettes for MOPE/IMP/CHIVO.
- **Re-rank #15:** done 241a a3afe3a · 241b e8a7d98 · 241c c9ed10a · 241d c845fef..c007ef2 · 241e 3bdd9d8 · 241f eb391c7 · 241h bc846e1
  (AD in-game Ship 739e57d; blind read beb3c0d; WK-CD10 "Herd 10 in play" SHIP: all four new goats nameable in every burst frame, day /
  dusk / night). Open: **WK-244** (sports + seat memory, Next-10 #1: the owner's "10 to select from" is unmet in 2 of 4 modes), **WK-241g**
  (tritan + greyscale sims, Next-10 #4), WK-241i, and residuals (on deck #3: intake padding trim, CATALOG / bible / CC docs, GhostLegend raw
  colour). WK-241b's ux grade with real art rides WK-244a. The epic closes when WK-244 and WK-241g close.
### [x] WK-241h [P1][S] Per-goat sprite framing: the idle ball is not at x 0.57 for every goat (AD code look, WK-241d grade)
- Source: docs/audit/2026-11-21_wk241d_idles_art.md "SPRITE_BALL_CENTER" · Owner: gameplay-programmer · Area: Player sprite framing.
- Measured RENDERED (the_ascent pillars + platform, zoom 6, hitbox circle drawn, both facings, wall + floor; goat-on minus goat-off
  silhouette): F = ball front at its widest row (nubs/beards skipped), Bo = belly bottom, T = ball top (horn bases), round-ball
  assumption (every ball's back is hidden by strap/arm). Ball centre vs hitbox, world px (+ = forward / down), BEFORE -> AFTER:
  POGO +5.4/-2.4 -> -0.3/+0.2 · BUTCH +8.8/-1.8 -> -1.1/+0.3 · ZIGGY +8.3/+6.0 -> 0.0/0.0 · PUFF +1.9/-1.4 -> -0.1/+0.5 ·
  VEX +8.6/+16.4 -> -1.2/+0.4 · BILLY +9.4/+6.2 -> -0.5/+0.2 (both facings agree to 0.3 px).
  Ball face past the collider into a facing wall: 13.0/14.0/18.3/13.5/12.0/12.5 -> 7.3/4.2/10.0/11.5/2.2/2.7 px. Belly below the
  collider bottom on a floor: 5.3/3.5/16.0/10.3/19.8/9.3 -> 7.8/5.5/10.0/12.2/3.8/3.3 px (VEX no longer sinks into floors).
- Spread x 0.583-0.634, y 0.488-0.623 (texture fractions), far past +-0.01 -> PER-GOAT DATA: PlayerIdentity.SKIN_FRAMING
  {ball_center, ball_frac} keyed by art skin + framing_for(skin) (QA placeholders follow their borrowed art; no row ->
  DEFAULT_FRAMING = the old shared values). Player reads it for the idle pose and the sprite scale. Tagged # WK-241h.
- Unchanged on purpose: ball_frac 0.66 for all six (no size change). The measured ball width shares are 0.70/0.67/0.74/0.76/0.65/0.64,
  so the remaining wall/floor overlap above (2-12 px) is ball SIZE, not centre: equalising drawn ball size is an art-director call.
  Charge pose keeps the shared (0.57, 0.51): its nose reaches ~19 px past the collider front for ALL six (uniform; art call). Squash
  pose has its own framing (untouched). Both verified pixel-identical before/after. GhostGoat still uses the old shared constant.
- New four (not wired, art still changing; NO rows added): at the default framing MOPE +3.6/+0.4, IMP +7.8/+1.0, GRIT ~+2/-3 (beard
  hides the front), CHIVO +10.3/+0.1 px -> x approx 0.595 / 0.623 / 0.585 / 0.640. WK-241e: measure each on FINAL art with
  `bash tools/framing/shoot.sh <port> <dir> <art>` + `tools/framing/measure.py` and add its SKIN_FRAMING row; then the right/bottom
  padding hacks (IMP front pad, CHIVO bottom pad) are no longer needed for framing.
- Evidence: tools/out/wk/WK-241h/ (WK-241h_wall_1/2, floor_1/2 before|after both facings; charge_wall_before, squash_floor,
  new4_default_framing, play). Parse gate clean; normal Brawl smoke run OK.
- Status: DONE bc846e1. Art-director look at the after sheets welcome (ZIGGY/PUFF still overhang most: size, not centre).

### [x] WK-242 [P3][S] Pause > Options panel is slightly see-through: a goat name tag shows through the focused row — e9f95a7
- Area: menus · Owner: ui-ux-designer -> gameplay-programmer · Source: AUD-2 (15e36c1) still tools/out/wk/AUD-2_pause_options_classic_kb.png
- Do: opaque panel (or a dim scrim under it) for Options opened from pause; check every pause sub-panel.
- Status: done e9f95a7 (folded into AUD-6: toy_plate alpha 1.0; still AUD-6_pause_options_islands_void_kb_1080.png).

### [x] AUD-4 [P3][S] Rocketball bounce clutter on the NEW sound set (22 -> 30 %): sports-only -2 dB on the new bounce — e6e19f4
- Owner: sound-designer · Source: AUD-3 (ba63b33), DECISIONS 2026-11-21 "AUD-3 SFX SWITCH RULINGS" (3). Accept: clutter <= CLASSIC + 3 pts.

### [ ] AUD-5 [P3][S] SFX batch 2 (ElevenLabs): round-over sting, hard-onset KO take, sudden-death / match-point sting, then the audit's MISSING list
- Owner: sound-designer -> pipeline operator · Source: AUD-3 rulings (1)(5), audit 5998921 MISSING list. Credit cap per batch, report.

### [x] AUD-6 [P3][S] ux sign-off: Options rows compacted (80 -> 72 px, gap 12 -> 8) to fit MUSIC + SOUNDS — e9f95a7
- Owner: ui-ux-designer · Source: AUD-3 (ba63b33) stills tools/out/wk/AUD-3_*.png.
- ux FIX ee9d6be (docs/audit/2026-11-21_aud6_options_ux.md): toy_plate alpha 0.97 -> 1.0 (folds in WK-242); rows renamed MUSIC SET /
  SFX SET (+ listen-list strings); order CONTROLS, MASTER, MUSIC VOL, SFX VOL, MUSIC SET, SFX SET, SHAKE, RUMBLE, FULLSCREEN; SFX SET flip
  plays a bounce after 0.10 s (pause-safe timer). Apply on the next free rendered slot. Status: Fix pending.
- Status: done e9f95a7 (ux Fix applied; stills `tools/out/wk/AUD-6_*_1080.png`; closes WK-242). **Re-rank #15 (CD10-07, no new id):** OPTIONS
  reads "MUSIC SET / SFX SET: CLASSIC / NEW" like a developer A/B switch (`WK-CD10_02_options.png`). Sunset rule (DECISIONS CD10 RULINGS
  (4): the rows go when the owner decides): when he rules, retire the rows (back to 80 px rows) or rename them for players (e.g. SOUNDTRACK:
  ARCADE / ORCHESTRAL). "NEW" never ships as a player-facing label.

### [x] WK-241i [P3][S] Per-goat drawn ball SIZE (ball_frac) + ghost goat framing + charge-pose nose overhang (after WK-241h) — b6cfa85
- Owner: art-director (call) -> gameplay-programmer · Source: WK-241h (bc846e1): centres now per goat (<= 1.2 px), but ball_frac stays 0.66
  for all while real shares are ~0.70/0.67/0.74/0.76/0.65/0.64 -> 2-12 px wall overlap remains (ZIGGY, PUFF most); GhostGoat still uses the
  shared centre; the charge pose's nose reaches ~19 px past the hitbox front for all six (uniform, pre-existing).
- Do: AD decides whether every goat's drawn ball should equal the hitbox (one number per goat in PlayerIdentity.SKIN_FRAMING); route
  GhostGoat through framing_for(); charge-pose overhang is an art call. New goats get rows when wired (WK-241e).
- Status: DONE b6cfa85 (AD brief docs/briefs/wk241i_ball_frac_2026-11-22.md). ball_frac per goat (0.717/0.688/0.727/0.755/0.655/0.643/
  0.700/0.648/0.688/0.684), GhostGoat through framing_for() (keeps 2.0 x R: ghost = 0.909 x its living goat for all ten, x ghost_scale).
  Rendered (port 9101, p25 radial extent over the brief's arcs, goat-on minus goat-off): front at the wall / belly on the floor, R 44 (all
  goats in play today): POGO +3.4..3.6/+3.7, BUTCH +4.0..4.1/+3.2, ZIGGY +2.7..2.8/+3.0..3.2, PUFF +5.9..6.0/+4.6..4.7, VEX +3.4..3.5/+4.3,
  BILLY +2.9..3.0/+4.0, MOPE +3.3..3.6/+3.6, IMP +2.8..2.9/+4.1..4.3, GRIT +3.3..3.5/+4.0..4.1, CHIVO +3.4..3.5/+4.2: 20/20 in +-1.5. At
  their own size_scale colliders POGO +3.2..3.3/+3.3..3.4, BUTCH +4.4..4.5/+3.5, VEX +3.2..3.4/+4.1 (all pass). Centre unchanged by
  construction (ball_center untouched; front-vs-belly asymmetry <= 1.5 px). Charge nose lead PUFF 10.7, BILLY 20.3-20.5 px (same shape,
  rescaled). Ghost hem (fixed 0.80 UV) lands 0.59-0.91 R below the ball centre on all ten (VEX lowest 0.59), no feet: hem_y NOT changed.
  Evidence tools/out/wk/WK-241i/ (framing/, framing_sized/, wall_z2 sheet, line-ups z0.46 + z1.1 with/without circles, ghosts z1/z2,
  brawl ghost frame); recordings tools/out/rec/WK-241i_brawl_ghosts + WK-241i_rocketball (sheets; no Player / GhostGoat warnings).
  NOTE for AD/designer: in play every goat spawns with the "bouncer" profile (HerdLobby._proceed writes character "bouncer" for all), so
  size_scale is NOT live: drawn size is equal for all but PUFF (+4 %, the 1.12 wool rule). The size order the brief expects
  (POGO < VEX < rest < BUTCH) only shows with the hero profiles (line-up "profiles" stills).

### [x] WK-243 [P3][S] "OOPS!" burst overlaps the FLY control chip; title copyright line runs over CHIVO's trampoline bobber — ac14d06
- Owner: ui-ux-designer -> gameplay-programmer · Source: WK-241e AD grade (739e57d). Status: done ac14d06 (CD10: no overlap seen).

### [x] WK-CD10 [P1][M] Creative-director cold playthrough #10 (recurring) — c80f2ec (SHIP on every mode, no P0/P1/P2; CD10-01..07 triaged at re-rank #15)
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #15 · Area: all
- When: WK-232 (both halves) + WK-234 + WK-186/231 have landed and WK-201c is ruled, or ~6 deliverables, whichever comes first.
- How: pinned snapshot, own port, real GPU, HumanSim5g unchanged so numbers compare with CD3-CD9.
- Scope: the watch line under the Next 10 (re-rank #14): WK-232 on SKY LADDER + FS8 with WK-234's hint; WK-175e human-seat low fuel on LONG
  HAUL / BEACH; WK-201c FREE kickoff goals (and HTF waits if shipped); WK-226b far / hazard drops; tags after WK-186; OPEN! label (WK-231);
  HIGH WIRE top ring-outs; super-as-last-hit share; WK-217b; WK-109b if shipped.
- Accept: findings doc in `docs/audit/`, every finding mapped to a WK id, then producer re-rank #15.
- Status: done c80f2ec (`docs/audit/2026-11-21_cd10_playthrough.md`); rulings e733392; re-rank #15 filed WK-244, WK-186b, WK-241g, WK-CD11.

## Re-rank #15 filings (WK-CD10, `docs/audit/2026-11-21_cd10_playthrough.md`)
CD10 played 63eb647 (a `git archive` export) on a real GPU on port 9103 (1280x720 window), HumanSim5g unchanged (md5 8410119505ebdf83fb75c376cbddb5ca).
Evidence paths are under `tools/out/wk/` unless stated; data `tools/out/wk/CD10_data/`, recordings `tools/out/rec/CD10_*`. Director rulings:
DECISIONS 2026-11-21 "CD10 RULINGS" (e733392). CD10-03 / 04 / 05 / 06 / 07 are folded into existing items (WK-206, WK-226b, WK-175, AUD-6).

### [x] WK-244 [P2][S call + S + S-M] (CD10-01, owner intent) All 10 goats in sports, and each seat's goat follows the couch between modes — 5bada6f
- Area: sports | menus · Owner: (a) game-designer + ui-ux-designer · (b)(c) gameplay-programmer (+ art-director only if the call needs art)
- Source: WK-CD10 CD10-01; DECISIONS 2026-11-21 "CD10 RULINGS" (1), raised P3 -> P2 as owner intent; owner_2026-11-21_herd_expansion.md
  ("get the num chars to select from up to 10"). Closes the owner's ask that WK-241 shipped for Brawl and Trials only.
- Evidence: Brawl lobby seats P1 MOPE / P2 IMP / P3 GRIT (`WK-CD10_11_lobby_new3.png`); after QUIT TO MENU -> ROCKETBALL the lobby seats
  them POGO / BUTCH / BILLY (`WK-CD10_27_rb_lobby.png`); ten right presses on pad 0 in the Dropshot lobby cycle only BILLY / BUTCH / ZIGGY /
  POGO; Trials after sports shows POGO / BUTCH, not the Brawl picks (`WK-CD10_32_trials_lobby.png`); Dropshot after Trials (MOPE + CHIVO)
  shows POGO / BUTCH / BILLY again (`WK-CD10_45_ds_lobby.png`). Cause: `SportsMode.TEAM_SKINS = [["pink","orange"],["blue","green"]]` is the
  one team mapping (read by `HerdLobby.gd` ~L435, `PlayerPips.gd` ~L155, `SportsMode.gd` L513 / L564 / L1188); no per-seat goat memory
  across mode lobbies.
- Impact: the first couch night, right after the first Brawl: the goat you just won with vanishes in Rocketball and is not remembered when you
  come back. 2 of 4 modes offer 4 goats, none of them new.
- Split:
  - **244a [S call, no Godot]** route + DECISIONS entry: (i) any goat in sports, team carried by a team marker (WK-119 team-outlined tags,
    WK-183 team arc, a plate / ring / cap), or (ii) a per-goat team variant (art generation = L: split + `scope-check` before pulling), or
    (iii) keep 4 and the sports card says why ("TEAM GOATS"). The call must keep WK-27's cross-team readability (team hues >= 90 deg apart):
    under (i) the body hue no longer carries the team, so the rule moves onto the marker, and the call rules on same-team look-alikes and
    whether two seats may pick one goat on opposite teams (WK-06 exclusive picks). Inputs: WK-241g sims; WK-241b's ux grade with real art
    (same select bar) is done in this pass.
  - **244c [S, lane L] per-seat goat memory.** Each seat (by device) keeps its last pick; every lobby restores it where that goat is pickable
    (all modes under route (i), Herd modes only under (iii)). Route-independent: build now.
  - **244b [S-M, sized by 244a] build.** Lanes S (`TEAM_SKINS` and its readers; after WK-230 commits), L (sports select bar shows the cast the
    call allows), H (team marker; after WK-186b). CPU sports goats drawn from the same pool.
- Accept: (c) 1080p stills, pad + keyboard: pick MOPE / IMP / GRIT in Brawl -> QUIT TO MENU -> Rocketball lobby -> Trials lobby: each seat
  comes back on its goat wherever it is pickable; a cold session is unchanged. (b) per the call; minimum: Rocketball 2v2 + Dropshot 2v2 stills
  at play zoom with all four new goats seated, on LONG HAUL (day), THE BOWL (sunset), THE BOX and SUNSET BEACH; team readable in a blind read
  (ui-ux + art-director); the end card adds up; the sports lobby select bar shows what the call allows. WK-CD11 watch (1).
- Status: **DONE 5bada6f** (re-rank #17): (c) seat memory 8657563; (b) kit 3 team rim + RED candy / BLUE cobalt pack + WK-244d mark,
  default ON after every gate (AD 68c519e, CD D b3ea1b8, UX 200a403, blind mark 11d5e93, C1-C4 1102391, C6 889223c, C5 36a0418).
  Rendered re-check: WK-CD13 aa02180 SHIP (worst-case picks on 5 courts, picks carried across modes). Superseded note: open. Next-10 #1.
- **244b built 8657563 (seat memory = spec wk244 §4 / §10 step 1; this is the (c) split above, briefed as "WK-244b").** Each seat keeps
  ONE goat for the session in every mode (`GameConfig.lobby[i].goat` = the session goat) plus its last sports team / goat (`team` /
  `kit`, -1 = never). WK-193 sports re-seat deleted. Sports still offers only the 4 TEAM_SKINS, so a seat whose goat sports can't offer
  gets a **stand-in** there without losing its goat: (a) its last sports goat if free and its team has a seat, (b) else the first free
  goat of its remembered team, (c) else the balanced default (fewer seats so far, tie RED, slot order). READY survives a restore only on
  the very kit it locked (back from court select / CHANGE SETUP). A pick in sports becomes the session goat only when the session goat is
  itself a sports goat. Title / cold boot clears it. Rendered 1080p (9103): CD10-01 repro (kb + 2 pads) MOPE / IMP / GRIT -> Rocketball
  POGO R / BUTCH B / BILLY R (A2 teams) -> P3 to ZIGGY -> Trials MOPE / IMP / GRIT -> Dropshot POGO R / BUTCH B / ZIGGY B -> Brawl
  restored; 2P kb + pad CHIVO / BUTCH through all four modes (sports pick BUTCH -> BILLY carries to Brawl; CHIVO's ZIGGY kit + BLUE carry
  Rocketball -> Dropshot; READY kept back from court select and on CHANGE SETUP); title -> cold defaults. Stills
  `tools/out/wk/WK-244b_04/06/08/10/13-22*.png`, logs `WK-244b_run_b_part*.log`. Known gaps: the sports panel does not say "MOPE is kept"
  (the stand-in is unlabelled; ui-ux call if wanted before the all-10 build); leaving a seat (B tap) forgets it, as before. Open: 244a
  rim/TEAM row/CPU picks (lanes S / L / H), A1 / A3-A10 of the spec.
- **244c built c2267f1 + 3018117 + e18708d, behind ONE switch, default OFF (Tuning.wk244c_on, env GB_WK244C=1; OFF = WK-27 / WK-244b
  paths unchanged, rendered check c00_off_*).** Spec 30b58b6 + ux annex 560aa6e + WK-241g G-06/G-09. Team rim shader
  (assets/shaders/team_rim.gdshader): band 3.5 + keyline 1.5 + home crescent +4 (RED left / BLUE right, world-fixed through flip /
  squash / tumble), canvas-px constant, drawn behind the body in every pose in a grown quad (no clip), immune to hit flash / Star /
  Black Hole tints; G-06 floor home >= band in the shader; suit-up stroke 0.18 s inside the kickoff pop. Lobby: 10-goat sports bar,
  TEAM row (RED|BLUE switch in FLAIR's rect: slide / deny 30 % / edge nudge, one sound each), team seats exclusive on READY only, status
  "SWITCH TO <team>", "<TEAM> IS FULL" / "MOVED TO <team>" chips, plate frame = team (home 12 px), bust rim (UI 6 / 2.5 / +6), dressed
  tokens (70 x 54), CPU chip frames (home 10 px, RED first), footer GOAT / TEAM; join balance (tie by slot parity) + team default goats;
  memory keeps goat + team. CPUs per spec 5 (seeded pools; step 1 dE >= 30 min over normal / deut / prot (G-09), then normal vs humans
  (A8 needs it: G-09 is unreachable for 2 RED CPUs beside a human CHIVO), then pool, then any). Ball striker team now from the match
  (SportsMode.team_of_player). QA fixture: SportsMode.wk244c_qa_kits / RecordBoot kits= / record_match -Kits.
  - **A (rendered 9103, kb + 3 pads): ALL PASS** - A1 10 presses visit all 10 + wrap; A1b kb arrows / A / D, pad d-pad + left stick,
    held RIGHT 1.2 s = one flip / one ui_value, pads drive only their own knob; A2 CD10-01 repro MOPE R / IMP B / GRIT R PICKING; A3 (Fix 1
    form) incl. P1 READY into READY-full BLUE refused + "SWITCH TO RED", then RED READY; trials goats + Dropshot goats AND teams R / B / B
    (Trials left by the lobby back-out, not a played course); A4 deny + ui_deny; A5 READY flip = ping, B then flip; A6 3 PICKING on RED,
    third READY refused, band down; A6b 2+2 swap in 2 flips, 0 deny; A7 5 presses (title, card, READY, GO, court); A8 human CHIVO BLUE
    2V2 -> RED IMP + POGO, BLUE GRIT, normal dE >= 30 (64-77, GRIT 30.0), tray == spawn; A9 cold boot POGO / BILLY vs BUTCH / ZIGGY;
    A10 no plates / ribbons. Not run: A6c (1V1 swap; A6b covers the rule), REMATCH keeps CPU goats (seed path unchanged, not driven).
    Stills tools/out/wk/WK-244c/a0*.png, b0*.png; logs a_lobby_log.txt, a_carry_log.txt.
  - **C:** C1 same-seed WK-186b rig (rim off / off-rep / on): DS on inside the off spread on every metric (sw/s .562 vs .557-.581,
    flip-backs 39 vs 40 / 40 %, <6f 19 vs 24 / 15, over-ball 433 vs 443 / 359, full 103 vs 102 / 89); RB on better or equal on sw/s,
    flip-backs, <6f, over-goat, but over-ball 480 / full-alpha 135 vs 426-391 / 117-108 (+13 / +15 % over the off max). RB is not frame-
    exact here (off vs off-rep diverge at f105 via the shake RNG) and tags read only _radius (no path from the rim), so read as noise; more
    seeds would settle it. C3 goal -> GO 2.67 s in every arm (<= 2.8). C4 Brawl / Trials: no rim (eval + c4_*.png). C5 GPU render time,
    in-situ toggle, 1080p 2V2: 24 rays +0.50 ms -> shipped 16 rays + march 1.5 = +0.21 ms (CPU 0), look unchanged (c5_quality_*.png).
    C2 by construction (world-space rim under the HUD layer; legend / banner unchanged in long_haul_*_s0*_on.png). C6 (bot batch) not run
    (headless slot held by WK-109b).
  - **B prepared (orchestrator runs the blind agent):** 223 frames (4 courts LONG HAUL / THE BOX / SUNSET BEACH / MINEFIELD night x sets C,
    M, Z, Zd(G-08); 10 scrum + 2 tumble + 2 charge each; minefield Z has 1 charge; tumbles partly forced via hitstun, flagged), 885 goat
    instances, 960x540: tools/out/wk/WK-244c/blind/tags_{on,off}/{normal,grey,deutan,protan,tritan}/<id>.jpg + PROBES.json + README.txt;
    keys tools/out/wk/WK-244c/blind_keys/KEY.json / KEY.csv (side_separable flag: 109 frames, incl. ALL of Dropshot, where screen side alone
    gives the team - score B2 on the 114 others too). Raw 1080p + masks: tools/out/wk/WK-244c_data/b_raw. Captured at 24 rays / march 1.0
    (shipped 16 / 1.5 looks the same).
  - **Measured (B3 / B4 / B5, mask frames, 137 unoccluded goats):** rim extent 5.5 px median (5 +- 1), home 9.0 (p10 8, p90 10), crescent on
    the home side 107 / 107 (6 auto-flags were neighbour artefacts, checked by eye b4_flagged_side_crops.png), rim area min 1,068 px2
    (>= 400). RED vs BLUE rendered rim dE: normal 50.3-53.8, deutan 45-48, protan 33.5-35.8, tritan ~80 (all pass), grey 5.8-7.1.
    **G-07 rim vs court (>= 15) FAILS:** BLUE on LONG HAUL normal 8.7 / deut 10.5 / prot 10.9 / trit 6.3; RED on SUNSET BEACH deut 4.3 /
    prot 12.8; RED on THE BOX deut 5.6 (MINEFIELD passes all) -> design call per G-07 (accept keyline-hollow + crescent, or deepen RED).
  - **Open / honest:** B6 charge pose: the flame trail IS rimmed (b6_charge_tumble_crops.png; spec asks the designer to judge); B6 damage /
    Star / Black Hole / blink-trough / fuse-ring stills NOT reliably staged (my state-forcing harness stuck the hit flash; the rim does stay
    team-coloured under the 2.6x white flash: b6_hitflash_stuck_sheet.png); R5: MINEFIELD's mine danger rings are red rings in sports
    (pre-existing hazard telegraph vs the "team inks mean team only" rule); not built: SportsVictory head rims (should), sports-tray CPU
    head swap pop (edge case 4), the jetpack fallback (kit 2 / 3), the TEAM_SKINS -> TEAM_DEFAULT_SKINS rename (cosmetic). ux grade + the
    blind run (B2) + D (CD felt pass) owed before the switch can turn on.
  - **Lightness pass e1310cd (DECISIONS 2026-11-22 "WK-244c B-GATE RULED": B2 passed, B3 grey 76 % failed).** Rim lightness-coded,
    hue kept: RED rim #bd033f (L* 40), BLUE rim #c9dffe (L* 88) (Tuning.wk244_rim_lightness / wk244_rim_red_color / wk244_rim_blue_color;
    in play + lobby bust; frames / tokens / tags keep the team inks); keyline + crescent kept; switch still OFF. Rendered rim-pixel dE2000
    RED vs BLUE (B3, 4 courts): normal 48.6-54.9 (>= 40), deutan 38.5-47.8, protan 44.9-54.8, tritan 52.5-57.2 (>= 25), grey 33.7-40.1
    (was 5.8-7.1): all pass. G-07 rim vs court (>= 15) now fails only BLUE on LONG HAUL (normal 14.3, deut 12.9, prot 11.2, trit 15.0,
    grey 11.9; was 6.3-10.9) and RED on MINEFIELD night in protan (11.0, was 27: the dark red sinks into the night court); RED on BEACH /
    BOX deutan 4.3 / 5.6 -> 22.2 / 20.1. B4 on the shipped 16-ray rim: extent 6.25 px median (bar 5 +- 1; 5.5 at 24 rays), home 9.0,
    crescent home side 82 / 82 (5 auto-flags checked by eye), area min 786 px2. Re-captured B1 tags-OFF on 9102 (same courts / kits,
    live CPU play so not the same moments; kickoff gates gone per 7f3ba42): 224 frames, 896 goats (480 nonsep):
    tools/out/wk/WK-244c/blind2/tags_off/{normal,deutan,protan,tritan,grey} + PROBES.json + README.txt (grey question RESTATED: "which goats
    share a rim shade", A / B grouping); keys tools/out/wk/WK-244c/blind2_keys/KEY.json / KEY.csv (side_separable, forced, shade_group).
    Raw + masks tools/out/wk/WK-244c_data/b_raw2, measure_b2.json. Next: orchestrator blind run + scoring.
  - **Round 3 TEAM JETPACK built ac4de42 (DECISIONS 43223a7 'ROUND 2 RULED', AD brief 1eb0fe9 / M1c; kit 3, rim back on round-1 inks,
    switch still OFF).** tools/art_pack_masks.py -> 30 masks + pack_median.json (hand fixes: VEX charge box rule, PUFF / VEX / CHIVO squash
    empty; build fix: charge masks keep only px inside the goat's chocolate contour, the prototype painted the flame on BILLY / IMP / GRIT /
    MOPE); team_pack.gdshader on the body sprite + the SAME material on the damage overlay; Tuning.wk244c_pack_on() (kit 2 / 3),
    wk244c_pack_state() eval. Pre-blind gates: **P1** contact sheet tools/out/wk/WK-244c/pack_masks_check.png (AD grade owed; known: BUTCH
    idle pack mostly under the horn, IMP charge strap plate + some top chrome left unpainted). **P2** lineup 10 goats x RED / BLUE x idle
    both facings / squash / charge + fuse ring / tumble at LONG HAUL 1080: tools/out/wk/WK-244c/pack_p2/P2_lineup_long_haul_1080.png,
    P2_zoom3x.png (paint inside the tank, gloss kept, flame unpainted, rim continuous at round-1 inks; no motion scrub taken). **P3** bands
    crimson 4.97-5.63 / cream 7.18-8.13 px at 1080 (bars 5 +- 1 / 7.5 +- 1), identical across idle / squash / charge per goat (from the
    live shader inputs x canvas scale). **P4** (b_raw3 pack-off twins, 960, score = L* mean + std): strict worst-CANDY minus best-COBALT
    gap NEGATIVE for idle (-31 to -39) and squash (-37 to -42) in all five visions, positive for charge (+6 to +13); one threshold splits
    98.4 % of idle packs and 94.4 % of squash packs (p5/p95 gaps idle +19 to +26, squash +1 to +3). The locator is noisy (scrum
    neighbours' packs and still-animating particles inside the window; worst cases are BUTCH idle, BILLY on THE BOX, MOPE squash), so the
    strict floor is NOT met as measured: read P4 as unproven, not passed (data p4_v2.json). **P5** C4 Brawl / Trials / sports kit 1:
    no pack (eval + C4_*.png); C5 GPU pack +0.01 ms (<= 0.1), rim + pack vs none +0.25 ms (<= 0.3); B6 day / night sheet
    pack_p5/B6_states_sheet.png (flash whitens the cobalt pack for 0.12 s; damage tints the painted pack through the shared material; blink
    0.75; fuse ring). Blind set 3 READY: tools/out/wk/WK-244c/blind3/tags_off/{normal,deutan,protan,tritan,grey} (224 frames, 894 goats,
    524 nonsep; grey = 'which goats wear the same jetpack', A / B) + PROBES.json; keys tools/out/wk/WK-244c/blind3_keys (team, pack_group,
    side_separable, forced, pose). Next: AD P1 grade, orchestrator blind run.

### [x] WK-186b [P3][S] (CD10-02) Sports tags blink: same-seed WK-186 ON/OFF flip check, then a minimum hold on arc / ball moves — 0e0c341
- Area: sports HUD · Owner: gameplay-programmer (+ ui-ux nod) · Source: WK-CD10 CD10-02; DECISIONS 2026-11-21 "CD10 RULINGS" (2): check
  before acting; if WK-186 is the cause, a minimum hold, not a revert.
- Evidence: `tools/out/rec/CD10_dropshot_beach` vs `CD9_dropshot_beach` (same rig, unseeded, n = 1 each; `CD10_data/tagjit.py`,
  `tagjit2.py`): switches per tag-second 0.34-0.65 -> 0.46-0.67; flip-backs within 1 s pooled 26 % -> 45 %; flips < 6 frames apart 0 -> 5
  (min 3 frames); 3 flips in 0.8 s 2 -> 7. Strip `WK-CD10_20_tagflip_strip_ds.png`: ZIGGY's tag dips under him f608-611 as the beach ball
  passes overhead, again f630-635. WK-186's own same-seed A/B (fe39b9c) had flips < 6 frames 15 -> 28 (Dropshot) / 13 -> 19 (Rocketball),
  attributed to body moves by its `w` bits, and flip-backs +10 % inside noise.
- Impact: every sports match; a 3-frame dip reads as a blink, not a dodge (CD9's "each side holds >= 10 frames" no longer holds).
- Do: `GB_WK186=0` vs `1` on >= 3 seeds of the same fixture (Dropshot SUNSET BEACH + Rocketball THE BOX, `-KeepHuman`), with an A0-repeat
  (OFF twice) for noise; count flips < 6 frames and flip-backs by cause bit (`w`: body / tag / arc / ball). If the excess is ON-only: a
  minimum hold (Tuning, ~8 frames) before a soft-obstacle (arc / ball) move may return. Keep the ball-cover gain (tag over the ball at full
  alpha 957 -> 169). If the excess is body-driven under both arms: report only; see the systemic note under the Next 10.
- Accept: same-seed table OFF / OFF-repeat / ON / ON+hold: flips < 6 frames ON+hold <= OFF; flip-backs ON+hold within the OFF vs
  OFF-repeat spread; tag over the ball at full alpha stays at or below WK-186's level; a WK-93 strip of a ball pass with the tag held,
  LOOKED at; ui-ux nod. Reported next to CD9 / CD10 numbers.
- **Done 0e0c341 (gameplay-programmer, 2026-11-21). Check first: WK-186 is NOT the main cause of flips < 6 frames.** Same-seed WK-93,
  Dropshot beach s83-85 + Rocketball the_box s11-13 (-KeepHuman, GB_WK230=0), pooled 3 seeds; cause = the FIRST flip's `w` bits (soft =
  arc / ball / ball-away only; hard = tag / body / return). Every OFF arm has them, all body-first (WK-220 body move then the WK-223 cover
  escape): DS 18 / 12, RB 10 / 12. WK-186's own share is the CD10 strip pattern (soft move to a side a goat is arriving at -> cover
  escape back onto the ball 3-5 frames later): RB 3 soft-first short pairs, DS 0 on this rig (CD10 2 of 5). Rocketball replays frame-exact
  per seed (ON-repeat == ON; the default build == the hold arm), so its deltas are causal; Dropshot moves inside run-to-run noise.
  | 3 seeds pooled | OFF | OFF-rep | ON | ON-rep | ON+hold (shipped) | ON+hold+look-ahead |
  |---|---|---|---|---|---|---|
  | DS flips < 6 f (soft-first) | 18 (0) | 12 (0) | 15 (0) | 14 (0) | 17 (0) | 19 (0) |
  | DS flip-backs <= 1 s | 76 (33 %) | 57 (28 %) | 87 (37 %) | 92 (38 %) | 81 (34 %) | 99 (41 %) |
  | RB flips < 6 f (soft-first) | 10 (0) | 12 (0) | 12 (3) | 12 (3) | **9 (0)** | 9 (0) |
  | RB flip-backs <= 1 s | 129 (47 %) | 138 (50 %) | 125 (47 %) | = ON | 124 (46 %) | 119 (46 %) |
  | 1-frame flips DS / RB | 0 / 0 | 0 / 0 | 1 / 0 | 0 / 0 | 1 / 0 | 1 / 0 |
  | tag-over-goat DS / RB | 49 / 164 | 57 / 165 | 45 / 137 | 66 / 137 | 42 / 149 | 53 / 137 |
  | tag over ball, full alpha DS / RB | 571 / 413 | 551 / 392 | 96 / 112 | 97 / 112 | 117 / 111 | 107 / 109 |
  CD9 / CD10 (other rig, unseeded, n = 1): flips < 6 f 0 / 5, flip-backs 26 / 45 %. The DS 1-frame flips are a body move into a side
  that goes illegal at the bottom safe line next frame (pre-existing class, not soft). Fix (the ruled hold, one rule): a soft move holds its
  new side `pip_tag_soft_hold_s` 0.27 s (8 frames at 30 fps), WK-223 cover escape included; illegal-side moves still go. Arm GB_WK186B =
  0 / 1 / 2 (2 = + a look-ahead on the soft move's side: measured, not better, not shipped). Accept: RB < 6 f 12 -> 9 <= OFF 10 / 12,
  flip-backs 46 % below the OFF spread; DS < 6 f 17 vs OFF 18 / 12 and flip-backs 34 % vs OFF 28-33 % (1 pt above, inside DS noise:
  per-run 24-47 %); ball cover kept (117 / 111 vs WK-186's 169 / 158); cost RB tag-over-goat +12 frames (still < OFF). **NOT met: the
  ruling's "flips < 6 frames -> 0 / flip-backs <= CD9"** - the residue is body-driven in every arm, so no soft-obstacle rule can reach
  it: per RE-RANK #15 (6) the next step is the ui-ux design pass on the placer, not a sixth rule. G-10 (WK-241g): cap side is set by team
  only (PlayerPip._layout), never by above / below or hold; caps read in the 0.6-alpha over-ball frames. Evidence: tools/out/wk/
  WK-186b_rb_s13_p0_f88_on_vs_hold.png (same frames: ON dips f92 -> back on the ball f96; hold keeps the side to f104, 2 frames over
  BUTCH), WK-186b_ds_s85_p0_f928_hold.png (beach ball passes, tag dimmed 0.6 then held below 9 frames), WK-186b_live_ds_tags_9103.png
  (live 9103, hold active, all 4 caps on their team side); data tools/out/rec/WK-186b_{ds,rb}_s*_{a0,a0r,a1,a1r,h1,h2,def};
  scripts + table tools/out/wk/WK-186b_data/. ui-ux nod still owed.

### [x] WK-241g [P3][S] Ten-goat colour set: tritan + greyscale sims, incl. the sports team pairings — 2192b22
- Area: a11y | art · Owner: art-director + ui-ux-designer · Source: WK-241 split (241g, CC-8); AD in-game grade 739e57d
  (`docs/audit/2026-11-21_wk241e_ingame_art.md` C3: deutan / protan PASS by pattern, IMP vs GRIT collapse to olive / brown; "tritan +
  greyscale: Not run. Static and cheap. Run before CD10")
- Evidence: unverified by design (a check not yet run). Inputs exist: `C1a_night_crops.png` / `C1c_dusk_crops.png` (WK-241e), CD10 crops
  `WK-CD10_22_newfour_fast_crops.png`, `WK-CD10_23_newfour_night_crops.png`, lobby `WK-CD10_11_lobby_new3.png`.
- Impact: a colourblind couch member telling ten goats apart; WK-244a needs it to rule on sports team pairings.
- Do: tritan + greyscale sims of the 10 idles, the HUD cards and the select bar; a pair table (separated by shape vs by colour only); add
  the team pairings WK-244 route (i) would create (any goat on RED vs any goat on BLUE).
- Accept: sim sheets + pair table, AD + ui-ux verdict; any fix is its own item.
- Status: done 2192b22 (`docs/audit/2026-11-21_wk241g_colour_access.md`, accessibility specialist: no BLOCKING; G-06..G-09 folded into
  WK-244's bars b046c4d). Closed at re-rank #16; no separate AD / ui-ux sign-off commit exists (their calls ride WK-244c's grades).

### [x] WK-226c [P3][S] Hazard arenas: author a hazard-clear centre golden spawner (first_hammer, pendulum_heights, single_stomp, ...) — 807a763
- Owner: level-designer -> gameplay-programmer (re-test) · Source: WK-226 replication 6586109: WK-226 CONFIRMED (decided 25.4 -> 12.2 %);
  the hazard-sweep filter alone fails (decided 18.0 -> 31.8 % on hazard arenas) because the fair spot IS the hazard path; today ~1/3 of
  golden drops on hazard arenas land in a hammer / crusher / pendulum path (B: 126/372).
- Do: add a fair, hazard-clear spawner near each hazard arena's centre line (level JSON); then re-run the filter arm (GB_WK226B=sweep) on
  the hazard lane. Accept: 0 drops in a sweep AND decided <= B + 3 pts.
- Status: **level half DONE (level-designer 2026-11-22), re-test PREPARED not run.** 13 arenas' swept centre spawner MOVED to a hazard-clear centre spot (spec §10 table; e.g. hammer (2030,760) -> (2030,250) over the hub, press -> (2030,480), pendulum_heights -> (1310,60)); offline: HEAD's in-sweep share on the lane 30 -> ~7 % with the filter OFF at no decided cost. Jobs tools/out/wk/WK-226c_data/run226c.sh + PREREG_226c.json (B vs C, seeds 101-110; bar (b) expected +2.1 pts, P(fail) 0.37 pre-data). Rendered pass DONE on all 13 (9101; sheets tools/out/wk/WK-226c/WK-226c_<arena>_sheet.png; hammer_and_swing raised to (2030,200) for pendulum clearance) -> **batch READY to queue** (needs the headless slot). pandemonium_prime + 6 off-centre swept arenas -> WK-226d. Director 2026-11-22: pendulum_heights stays in the filter, no `golden: false` flag, no void-gap points.

### [x] WK-226d [P3][S] Golden spawners still inside a hazard sweep: pandemonium_prime + six off-centre arenas — f9dbb9f
- Owner: level-designer · Source: WK-226c (spec docs/specs/wk226_golden_fairness_2026-11-21.md §10 'Not edited'); split by the director 2026-11-22.
- Evidence: offline wk226b_in_sweep geometry (scratchpad WK-226c scan.py): swept spawners pandemonium_prime (1200,700: the centre one; clear
  spot (1200,-90) is 1,170 px over the floor, camera view unchecked), wrecking_towers (800,-240), moving_yard (5350,980), crosswind_pillars
  (1430,400), foundry_smelter (3300,900), gravity_gauntlet (3700,280), scrap_crusher_drum (300,920: the press fills the centre column).
- Do: per arena, a hazard-clear replacement that keeps the drop fair (or a ruled 'leave it, the filter handles it'); rendered check of each
  (held-goat golden drop + the hazard at both ends, camera in-view). Accept: 0 swept spawners on brawl arenas by the offline scan, each edit
  looked at; any filter re-test rides WK-226c's result.
- Status: **DONE f9dbb9f (level-designer 2026-12-06).** All 7 moved (none ruled 'leave it': the filter is OFF at HEAD): pandemonium_prime
  (1200,990) below the swing; wrecking_towers (800,-520), moving_yard (5350,230), crosswind_pillars (1430,-250), foundry_smelter (3610,230),
  gravity_gauntlet (3700,-250) above the hub; scrap_crusher_drum (300,-90) above the press. Offline scan 0 swept in levels/; rendered on 9102
  (new spot picked, in view, sweep false, 0 SCRIPT ERRORs); spec §10.d, sheets tools/out/wk/WK-226d/WK-226d_<arena>_sheet.png.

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

### [x] WK-246 [P3][S] Audio: a priority sound (KO/smash) twice cut off another still-playing priority sound in a 3-KO stage end — 5effc26
- Owner: gameplay-programmer (audio) · Source: Soak #3 F1 (4df44d4); happened on both sound sets; counter should stay 0; nothing went unplayed.
- Status: **DONE 5effc26.** Root cause: WK-132 let a PRIORITY sound cut the oldest ringing PRIORITY voice once all 14 pool voices held PRIORITY / protected sounds (2 supers = 6 voices, rumble 2.77 s, + 3 ring-out KOs = 9 fill it). Fix: Tuning.wk246_prio_reserve_voices = 16 PRIORITY-only reserve voices, taken only where the old code cut a priority sound; lower-tier stealing and levels unchanged. Repro tools/out/wk/WK-246_data (repro.gd, rendered 9102): prio_cut_prio CLASSIC 8 / 9 / 9 -> 0 / 0 / 0, NEW 5 / 5 / 5 -> 0 / 0 / 0, prio_dropped 0, reserve peak 7 of 16. WK-93 recs WK-246_brawl_old (3 stage ends) / _new2 (2): counters 0, no silent 50 ms window, KOs -11..-14 dBFS.

### [~] WK-245 [P2][M] Name tags v2: tags never flip; overlap fades, not moves (spec docs/specs/name_tags_v2_2026-11-21.md, 54aa8b9) — attempted: built behind a switch (13e5f6b, OFF values frozen a59a421), NOT shipped: no flips / M2 0 / M10 0 hold, but readable tag-over-goat (M4), tag-on-tag (M7) and association (M8) fail in every mode, primary and lift fallback both; back to ui-ux with the data (spec 8.4); blind-test material in tools/out/wk/WK-245_blind — attempted: WK-245 v3 pinned flags 73c433e NOT SHIPPED - HEADER + OVERLAY fail binding guards (M1 moves/s, M4 flag-on-goat, M7 flag-on-flag, M9); blind sets not run; default tags stay; re-think after WK-244c rims are ruled
- Owner: gameplay-programmer (build) -> ui-ux (grade) · Source: WK-186b same-seed check (0e0c341, 2f763c8): remaining flicker starts from
  body avoidance in every arm; director ruled a design pass, not a sixth rule (DECISIONS RE-RANK #15 item 6, "NAME TAGS V2 ADOPTED").
- Pre-build: record option -KeepHumans 4; recompute the readable-cover OFF value; measure + freeze Brawl OFF values.
- Accept: the spec's frozen bars (big moves <= 0.10 per tag-s, reversals in 6 frames = 0, find-P2 blind test >= 95 % / 90 %, cap wrong-side
  frames 0, ball cover <= WK-186 level). CPU event-only tags wait for WK-244's rim bars.
- Status: **built, NOT shipped (switch stays OFF) - both the primary and the lift fallback fail frozen bars -> back to ui-ux with the data
  (spec §8.4 last row; no sixth placer rule).** gameplay-programmer 2026-11-21: pre-build a59a421 (record_match -KeepHumans N; recorder tag
  rect + v2 QA fields + skins; OFF values frozen in spec §8.6 BEFORE the placer commit), build 13e5f6b (Tuning.tag_v2_on = false; QA env
  GB_WK245 = 0 | 1 | lift, alias GB_TAGV2; GB_WK245_TUNE = "spring_w,slide_max,deadband"). The OFF arm is the old stack byte for byte
  (RB s11 GB_WK245=0 after the build = the pre-build OFF-rep, every tag row identical). Same rig / seeds as WK-186b (-KeepHuman, GB_WK230=0),
  pooled 3 seeds, script tools/out/wk/WK-245_data/tagv2m.py:
  | gate (frozen §8.6) | DS ON / ON-rep | RB ON | RB tuned w16 / slide 40 | Brawl ON | Scrum ON | DS lift | RB lift |
  |---|---|---|---|---|---|---|---|
  | M1 relocations / tag-s (<= .10; lift <= .20) | **.076 / .073** | .132 | **.082** | .141 | **.043** | **.189** | .389 |
  | M2 reversals < 6 f (0) | **0 / 0** | **0** | **0** | **0** | **0** | **0** | **0** |
  | M3 reversals <= 30 f (DS <= 6, RB <= 13, Brawl / Scrum <= 2) | **2 / 1** | **2** | **0** | **0** | **0** | **5** | **10** |
  | M4 readable tag-over-goat (DS <= 18, RB <= 86, Brawl <= 3, Scrum <= 5) | 89 / 94 | 137 | 139 | 25 | 30 | 593 | 780 |
  | M4r raw tag-over-goat (report; OFF DS 49-70, RB 149-196, Brawl 11, Scrum 17) | 553 / 545 | 1041 | 995 | 249 | 300 | 705 | 1081 |
  | M5 tag over ball at a > .65 (DS <= 117, RB <= 112) | **2 / 2** | **0** | **0** | - | - | **5** | **0** |
  | M6 blinks (0); dims per tag-s | **0 / 0**; .23-.25 | **0**; .37 | **0**; .36 | **0**; .22 | **0**; .30 | **0** | **0** |
  | M7 readable tag-on-tag frames (DS <= 28, RB <= 79; Brawl OFF 0) | 93 / 95 | 115 | 118 | 5 | 16 | 590 | 698 |
  | M8 association (DS >= 99.22 %, RB >= 97.11 %, Brawl >= 99.13 %, Scrum >= 98.23 %) | 96.8 / 97.2 % | 92.2 % | 92.3 % | 93.0 % | 89.0 % | 95.5 % | 90.9 % |
  | M9 1-frame move >= h / alpha >= .25 (0) | **0** / 0-1 | **0** / 1 | **0 / 0** | 2 / 5 | **0** / 1 | **0 / 0** | **0 / 0** |
  | M10 cap on the wrong side (0) | **0** | **0** | **0** | n/a | n/a | **0** | **0** |
  Reading: the motion half of the design works - tags never flip, no reversal under 6 frames anywhere, M3 fell from 33-50 % of moves to
  0-7 %, the ball no longer sits under a full-alpha tag, caps stay on the team side in every orbit / COVER frame. The trade the spec
  priced as "position for alpha" costs more than the bars allow: a head-locked tag sits on a goat 8-20x more often (M4r), and every COVER
  episode is readable for >= 1 frame by construction (enter at c >= .10 = the M4 threshold, and M9 forbids a one-frame drop of >= .25 from
  the .70 idle level), so M4 ~ the number of cover episodes; M7 (tags in neighbouring rows overlap without sliding; burials fade over
  .12 s) and M8 (a tag over a stacked goat sits nearer that goat) fail in every mode. The one allowed tuning pass (spring 22 -> 16, slide
  48 -> 40; chosen from a re-simulation of the RB ON offsets) brings RB M1 to .082 and changes nothing else; the lift fallback is worse on
  every cover bar because a lifted tag lands exactly where the covering goat's own tag lives (stems + stacked tags, M7 590-698) and rises
  over ~.2 s while still covering. M9 misses in the first ON arm were hit-stop frames (the timers' .05 s cap still let alpha step .29) and
  goats leaving the screen past the side safe line (tag held at the line = |o| grows a tab height in a frame); fixed for the later arms
  by a .2 per-frame alpha cap (Tuning.tag_v2_alpha_step_max). Spec deviations, all reported: dims slew in alpha units (a LOUD tag takes a
  frame longer, never a >= .25 step); a wide tab is slid out sideways at mid orbit angles (the bare ellipse put a 171 px CPU tab's corner on
  its own head and swallowed the tail); the orbit tail tip eases from the head anchor (r.1.25 + 6) to r.1.1 + 4 by 90 deg; the screen safe
  lines also hold the drawn (spring-lagged) tab; spec §4.3 sports CPU moment tags NOT built (gated on WK-244). Known gaps: a goat rising
  fast under the score bug drags its tag under the bug for a few frames (spring lag; OFF had no score-bug keep-out at all); the controls
  legend / "GOALS OPEN" strip at kickoff is not a ceiling keep-out.
  Blind find test (§8.3): NOT run here (no sub-agent tool in this lane). Material ready for a no-context tester:
  tools/out/wk/WK-245_blind/ (README.txt, T1_960 + T2_640 stills, T3_strips, questions_T1.txt / questions_T3.txt, key_rb.json / key_ds.json
  = answers, never shown to the tester). Rig -KeepHumans 4 (P1-P4 tags, bot-driven): RB the_box s11-13 (same frame numbers both arms),
  DS beach s83-85. RB: 30 OFF + 30 ON stills (same frame numbers), 20 + 20 strips. DS: only 32 scrum frames per arm meet the §8.3 rule,
  so 16 + 16 stills and 4 + 5 strips (needs ~3 more -KeepHumans 4 seeds per arm for the full set).
  LOOKED at: tools/out/wk/WK-245_rb_s11_p3_f782_off_on_lift.png (same frames, OFF hops above -> below -> above in 10 frames; ON stays
  above, dimmed ~13 frames; lift rises on a stem and stacks on the other tags), WK-245_ds_s83_on_p1_cover_f166.png (P1 dims under BILLY,
  never moves, back in ~.3 s), WK-245_ds_s83_on_orbit_f70.png (ZIGGY's tag rolls round the head under the score bug and back),
  WK-245_brawl_s11_on_ghost_f1059_orbit_f106.png, live 9102: WK-245_live_rb_cover_bury.png (COVER 0.35 + a buried CPU tag),
  WK-245_live_rb_orbit_scorebug.png, WK-245_live_lift_rb_headbounce.png, WK-245_live_{rb,ds}_burst.png, WK-245_live_default_off_ds.png
  (default build = the old stack). Data tools/out/rec/WK-245_* (frames kept for s11 / s83 / s7 and the kh4 runs).

- **v3 "pinned flags" + OVERLAY (spec §9, 4d05548): built behind the switch family, guard gates FAIL for both arms, blind sets ready
  for the orchestrator.** gameplay-programmer 2026-11-22: pre-build 342cafa (record_match -Skins = mirror rig, recorder v3 QA fields,
  spec §9.8 = frozen test rules + guard definitions + OFF set1, before any v3 code); build 73c433e (Tuning.tag_v3_mode = 0; QA env
  GB_WK245 = 0 OFF | 1 / lift v2 | 3 / hdr HEADER | ov / ovl / 4 OVERLAY). Guards on the WK-186b rig (-KeepHuman, GB_WK230=0, 3 seeds
  pooled, tools/out/wk/WK-245v3_data/tagv3m.py via groups3.sh; gates §9.5 against the §8.6 OFF values; recorded 00:27-03:28 on the
  73c433e tree; WK-244c e18708d landed mid-batch behind its default-OFF switch, GB_WK244C unset):
  | guard (HEADER gate / OVERLAY gate) | DS hdr | RB hdr | Brawl hdr | Scrum hdr | DS ovl | RB ovl | Brawl ovl | Scrum ovl |
  |---|---|---|---|---|---|---|---|---|
  | M1 relocations / tag-s (hdr <= .533 / .732 / .607 / .781; ovl <= .15) | .812 | .762 | .623 | **.719** | .513 | .630 | **.080** | **.124** |
  | M2 reversals < 6 f (0) | **0** | **0** | **0** | **0** | **0** | **0** | **0** | **0** |
  | M3 reversals <= 30 f (hdr <= 42 / 62 / 11 / 12; ovl <= 6 / 13 / 2 / 2) | 129 | 78 | 31 | 32 | 86 | 83 | **0** | **0** |
  | M4 flag over goat c >= .10 (hdr <= 18 / 86 / 3 / 5; ovl report) | 160 | 214 | 38 | 43 | 419 | 704 | 197 | 178 |
  | M5 flag over ball a > .65 (<= 117 DS / 112 RB) | 282 | 207 | - | - | 396 | 226 | - | - |
  | M6 alpha dips (0) | **0** | **0** | **0** | **0** | **0** | **0** | **0** | **0** |
  | M7 flag-on-flag frames, any overlap (<= 28 / 79 / 0 / 0) | 537 | 589 | 14 | 21 | 352 | 487 | 5 | 29 |
  | M9 1-frame move >= h (0) | 6 | 17 | 8 | 5 | 2 | 1 | 1 | 1 |
  | M10 cap wrong side (0) | **0** | **0** | n/a | n/a | **0** | **0** | n/a | n/a |
  | M11 below pin / on own core (0) | **0** | 29 | 7 | **0** | **0** | **0** | 4 | 3 |
  | M12 away with no stem (0) | **0** | **0** | **0** | **0** | **0** | **0** | **0** | **0** |
  | M13 hidden by overflow human / CPU (humans 0) | **0** / 15 | **0** / 123 | **0** / 0 | **0** / 0 | n/a | n/a | n/a | n/a |
  Reading: opaque flags, pins and stems work as drawn and every flag stays tied to its pin (M12 0, M6 0, M10 0, no human flag ever hidden),
  but the HEADER pile logic is busier than the OFF stack it replaces (M1 / M3 above OFF in sports and Brawl) and still lands flags on
  goats, the ball and each other while it moves: the targets are clear, the DRAWN flags lag them (w 30 rise + the speed cap) behind
  goats and a ball that cross a slot in 2-4 frames. OVERLAY is calm in Brawl (M1 .08, M3 0) but the ball-only lift alone is busier than
  v2 in sports, and M4 / M5 / M7 are its premise. Per §9.6 neither arm can ship on these guards whatever the blind test says (more
  than M1 / M3 fail, so the one tuning pass does not apply).
  Two implementation bugs found in the M9 / M11 misses, NOT fixed (the code stays as measured): (a) the speed cap is per second x dt and
  dt is up to .05 s on hit-stop frames, so a flag can move 1.2 h in one frame - cap it per frame (<= 0.8 h); (b) the drawn own-core
  clamp picks its side from the target, which flips across the goat under a capped orbit (RB s11 f57-58: +-126 px each frame) - latch
  the side. Neither changes M1 / M3 / M4 / M5 / M7.
  Build deviations from §9.2 (all in 73c433e's message): the header is the contiguous pile (the literal "highest obstacle in the column"
  lifted flags 300+ px to far goats); no look-ahead for a goat dropping onto the head; the return also waits for the way back down;
  HUD keep-outs act through the ceiling only (a sideways push out of the 900 px legend strip threw flags 200+ px), so a goat right under
  the kickoff legend puts its flag over the (self-dimming) legend chip: §9.7 (d) "no flag under the strip" conflicts with M11 there;
  the orbit is capped at pin level (§9.2 "never below its pin").
  Blind material (§9.5; tools/out/wk/WK-245v3_blind/, README for the orchestrator): set1 = OFF (frozen in §9.8 before the build), set2 =
  OVERLAY, set3 = HEADER (mapping only in _answers/arms.json). Each set: F1_960 + F2_640 (mirror, 30 stills / mode), F5_960 (normal, 30),
  F4_strips (20), questions.txt; keys _answers/key_set{1,2,3}_{ds,rb}.json; grader tools/out/wk/WK-245v3_data/grade3.py. Rocketball
  sets reuse set1's moments where they qualify (56 / 80 for HEADER). Weak-case stills: HEADER target flag PILED 19-26 / 30 RB, 24 / 30
  DS; OVERLAY target flag on a goat 9 RB, 10-11 DS. Machine proximity (label's nearest goat is its own; not a gate): F1 OFF 29 DS / 22 RB,
  HEADER 18 / 15, OVERLAY 12 / 16 of 30 - a raised or overlapping flag sits nearer a stranger more often than OFF's. The blind OFF scores
  (set1) must be run and written into spec §9.8 before any set2 / set3 answers are read. Dropshot needed a pair fill (§9.8: 6 seeds give
  only 59 / 41 three-goat scrum frames).
  LOOKED at: tools/out/wk/WK-245v3_live_rb_kickoff.png (real game, 1 kb human + 3 CPUs, HEADER: P1 flag on its pin, BILLY's flag over the
  dimmed legend chip), WK-245v3_live_rb_hdr_burst.png + WK-245v3_live_rb_hdr_pile.png (3-goat pile: flags in rows, a ~330 px BUTCH stem),
  WK-245v3_live_default_off_rb.png (default build = old stack, no pins), WK-245v3_blind_look_f1.png (HEADER / OVERLAY weak stills, same
  RB moment), WK-245v3_blind_look_f4_hdr.png (HEADER strip: P3 / P4 flags overlap in frames 1-2, P4's flag reaches the legend).
  Next: orchestrator runs the blind sets (set1 first); then back to ui-ux with the guard table + blind scores (§9.6 last row unless the
  blind result changes the design question). Default build unchanged (tag_v3_mode 0, tag_v2_on false).

### [x] WK-CD11 [P1][M] Creative-director cold playthrough #11 (recurring) — 2ebaac3
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #16 · Area: all
- When: WK-244 (a ruled + c landed, and b landed if the call sized it S or M) + WK-186b ruled + the WK-226 replication ruled, or ~6
  deliverables, whichever comes first.
- How: pinned snapshot, own port, real GPU, HumanSim5g unchanged so numbers compare with CD3-CD10.
- Scope: the watch line under the Next 10 (re-rank #15): new goats in sports + picks carried between modes (WK-244); tags after WK-186b;
  golden drops after WK-226b / the replication; audio if the owner switched sets; FLIGHT SCHOOL 8 and 9 cleared by real play (no fixture);
  SCRAPWORKS waits / CPU-duel tails; super-last share; LONG HAUL T2; held-through-hitstun cough; WK-230 / WK-201c if shipped.
- Accept: findings doc in `docs/audit/`, every finding mapped to a WK id, then producer re-rank #16.
- Status: done 2ebaac3 (`docs/audit/2026-11-22_cd11_playthrough.md`; partial: THE BOX only, Trials 1-2); triage 6278464 filed WK-248 / 249 /
  250; unplayed scope carried to WK-CD12. Re-rank #16 2026-12-06.

### [x] WK-247 [P1][S] OWNER REQUEST: the ball explodes into a cool particle burst when a goal is scored (Rocketball goals + Dropshot points) — d205db5
- Owner: gameplay-programmer (+ art-director grade) · Source: owner 2026-11-22 (same message removed the kickoff gates; DECISIONS).
- Do: on EventBus.goal_scored the ball's visual bursts at its position (team-colour shards / confetti + shockwave ring + flash + small
  shake), the ball sprite hides until the kickoff reload; physics / QA state of the ball node unchanged. Constants in Tuning; existing FX
  textures + existing sounds only. Accept: rendered stills + burst frames of a goal on 2 courts, both teams' colours, LOOKED at; AD Ship.
- Status: DONE d205db5 (gameplay-programmer, rendered; art-director grade still to run). Frames: tools/out/wk/WK-247/v2_box_red_*, v3_box_blue_*,
  v3_hammer_red_*, v4_beach_blue_*, v4_reef_red_* (slow-mo live captures, goal freeze stretched for the capture only) + the real-time 30 fps
  recording tools/out/rec/WK-247_rb_box (goals at f80 / f196, burst ~1 s, new ball at STAGE_INTRO).
  AD grade FIX (8e18c30, docs/audit/2026-11-22_wk247_ad_grade.md); fix pass 38bd78b (fixes 1-6 as written). Re-capture v5_box_blue_*,
  v5_hammer_red_*, v5_beach_blue_* + rec WK-247_rb_box_v5 (goal f80): checks 2-6 pass, check 1 fails (core reads khaki and is dimmer
  than the ring: a multiply toward #FFE9A0 on the grey-shaded core art; probe v5alt_whitecore_box_blue_* = untinted core). CLOSED by the director 112a3c2: core untinted white (probe frames: brightest shape, white); SHIPPED.

### [~] WK-205c [P3][S] Dropshot invade v2: CPU chaser follows through on the enemy half (B2) + supporter fly-home route without underside bounces (G1) — attempted: pilot 2 6624b2a: B2 gap 19.4 vs <= 10 (second miss); S1 fixes its own bucket; DEFERRED until a fuel-fair B2 reference is frozen pre-data (DECISIONS 2026-12-06)
- Owner: game-designer (spec) -> gameplay-programmer -> headless A/B · Source: WK-205b NOT SHIPPED (8b03a1a, DECISIONS 2026-11-22).
- Do: designer diagnoses why the rank-0 CPU stops following on the enemy half (44-56 % vs HumanSim ~73 %) and why the mixed state (chaser
  free, supporters braking / flying home over the net) raises underside bounces x1.6 (the K5-off reference arm does not); spec a fix; B2 and
  G1 stay as frozen in WK-205b (raise follow, don't restate); fresh seeds. Status: open, on deck (headless slot after WK-226c / WK-230b).
- 2026-11-22 BUILT ed3fb3e (spec docs/specs/wk205c_dropshot_invade_v2_2026-11-22.md; R1/R2/T1/T2/T3 + miss probe, all behind wk205_chaser_crosses = false, constants wk205c_*; OFF = old brain, no RNG / decision writes). Parse gate clean; rendered A1 (BEACH) pass, A2 (BEACH) pass, A3 (DOME) NOT run (game reaped for low memory); WK-93 recordings tools/out/rec/WK-205c_beach_on + WK-205c_dome_on (GB_WK205=1, 40 s): fly-home over the net top, no K5-signature undersides, chaser crosses; the T1 post is held only in short spells (supporter spends ~45 % of 'front' frames in recover / refuel). PILOT P1 READY, NOT RUN (headless busy): tools/out/wk/WK-205c_data/PILOT_README.txt, build object 4b29eb1, harness/pilot_jobs.txt (9 runs), harness/pilot_stats.py. A/B stays LOCKED behind the pilot gate.

### [x] WK-248 [P1][S] CD11-01: HUD covers the kickoff, now the moment that decides the point (MATCH POINT plate over the ball toss ~1 s; KICK OFF! banner over the middle third; Brawl BOUNCE! over a spawn) — 3ad578f
- Owner: ui-ux-designer -> gameplay-programmer · Source: WK-CD11 (2ebaac3, docs/audit/2026-11-22_cd11_playthrough.md; CD11_rb1_ko10_sheet.png).
- Do: move / shrink / time the kickoff banners and plates so no HUD element covers the ball toss or the goats' charge lanes from GO to the first touch. Status: open (owner pause 2026-11-22).

### [~] WK-249 [P2][S design] CD11-02: instant kickoffs on THE BOX are the same mirrored race every time (64 % of points within 4 s; first touch always 1.07-1.33 s; 4/6 own goals in the scramble) — attempted: v2 THE WALL rendered recheck failed W4/W5 (c9ba508); designer DEFER - switch OFF; reopens on a CD/owner sameness flag + CPU sports-defence rework + human kick settled (spec §v2 recheck designer call)
- Owner: game-designer · Source: WK-CD11. Frame: make instant kickoffs GREAT (owner ruled the gate a mistake, 7f3ba42) - vary the start (rotating diagonal
  kickoff spots, ball drop with random drift, higher meeting point), give the keeper a real counter to the straight shot. Never a gate. Status: open.

### [>] WK-250 [P3][S] CD11-03: first-to-6 on THE BOX now ~84 s, 35 % of it goal freeze + intro + countdown (2.6 s reset vs 3.8 s median point) - size the goal cap / freeze to the faster pace (may fold into WK-249) — merged into WK-249 (spec 15b61bd folds WK-250 with pre-registered triggers)
- Owner: game-designer · Source: WK-CD11. Watch CD11-04: the goal burst fired 11x in 84 s - still good, now the most repeated big effect. Status: open.

### [x] WK-251 [P2][S] LONG HAUL camera: the court ceiling sits at screen y 126, inside the top HUD strip (rule: ceiling at y >= 136, target 148) — 56414d6
- Owner: gameplay-programmer (camera) -> level-designer · Source: WK-248 build A6 (c444de5) + UX grade 98405a4. The ball grazed a MATCH POINT wing once
  in 100 kickoffs on this court (tracked exception in WK-248 A1). Camera = repeated owner pain: prove the fix with motion evidence (30 fps bursts of
  a full rally), not stills. Status: open.

### [x] WK-248d [P3][S] Kickoff call fast exit (guard trip) fades in place and reads as a cut: shrink to 0.75 + fade together over the same 0.06 s as the normal exit — c7ad055
- Owner: gameplay-programmer -> ui-ux-designer · Source: WK-248 UX re-grade a7d554d. Also: A2 QA readout per HUD element (atoll rows can't separate call vs legend). One 30 fps trip burst to grade. Status: open.

### [ ] WK-249b [P3][S design] THE KICK readability: a striker-only countdown cue (team ring / pulse + idle 'rev'), drop the decoy orange halo on non-kickers, tint the ball band in the kicking team's colour on '1', clearer LOW spot
- Owner: game-designer -> ui-ux-designer -> gameplay-programmer · Source: CD F1 34da1d0 (blind read 8/8 but 'I knew the question'; LOW reads as ordinary positioning; a
  halo behind kickers AND non-kickers looks like a marker and means nothing). LOW change must be checked against the K3 gift bar. No camera changes. After the WK-249 A/B. Status: open, **BLOCKED with WK-249**
  (DEFERRED f110e89; re-rank #17): pullable only if WK-249 reopens and ships.

### [x] WK-32b [P2][S] Goat pick is cosmetic (WK-32a): rewrite the ZIGGY + PUFF lobby blurbs, comment the deliberate "bouncer" write, prove every seat plays Standard — 4b9b7cb
- Owner: gameplay-programmer (+ ui-ux-designer copy sign-off) · Source: WK-32a spec docs/specs/wk32a_goat_pick_2026-12-06.md §4-§5 + DECISIONS 2026-12-06.
- Accept: A1 rendered lobby stills (ZIGGY, PUFF, BILLY in Brawl; ZIGGY + PUFF in the sports lobby with WK-244c on), A2 identity-profile eval on every seat (1.0 on all six levers, 44 px radius), A3 text check, A4 no stat pips. Status: open.

### [x] WK-226e [P2][S] CD12-01: three WK-226d spawners sit 610-650 px above the camera frame (moving_yard, crosswind_pillars, foundry_smelter) - power-ups spawn unseen — b7b4c20
- Owner: level-designer · Source: WK-CD12 a029697 (Moving Yard spot on screen 0/1,186 live ticks; crosswind 0/1,121 recorded frames; ordinary power-ups pick a spawner at random, never expire, max 2 on field). Do: bring the three spots down inside the live camera frame while staying outside every hazard sweep (WK-226d margins); prove both offline (sweep check) and in live play (on-screen share of the spot over a real round). Status: open.

### [x] WK-183b [P3][S] CD12-03: the refuel ding is the most-played sports sound (~5/s THE BOX, ~4/s LONG HAUL), mostly tiny top-ups of a near-full tank — 64f1055
- Owner: sound-designer · Source: WK-CD12. Do: gate / rate-limit the ding to meaningful refuels (e.g. from below a fuel threshold, or a per-player cooldown), measure plays/s before/after on both courts, keep the empty->full cue. Owner ear is the real check (Needs a human #2). Status: open.

### [x] WK-252 [P3][M] CD12-05: Trials FS8 sends every hit back to pad 1 (2/8 deaths while waiting on a pad, as the hint says to); FS9's last hop beat the pilot again (as CD10) — afea0db
- Owner: level-designer (+ game-designer) · Source: WK-CD12. Do: a checkpoint per pad on FS8 (or ruled otherwise with reasons); look at FS9's last hop with recordings. Status: DONE afea0db. FS8: TrialsMode reads optional 'checkpoint' objects (x,y respawn + zone rect; furthest latched per goat; none authored = start gate as before); Pendulum Pass gets B / C / goal-pad checkpoints (D respawn 4840, right of the ring, outside ball 3's sweep). Waiting was itself a hit: at y300 pivots the balls swept the whole trampoline bounce over B/C (goat parked at B centre +-60: 8-30 hits, up to 7 deaths a minute), so B/C -> marshmallow + pivots y300 -> y270 (contact-free band B 1690-1970 / C 3070-3350; parked 60 s: 0 hits; recordings WK-252_fs8_sit_before / _after). In-engine hint-reader pilot (port of CD12 pend12, 12 seeds x hover/bounce wait): deaths/run 4.42 / 2.33 -> 0.75 / 1.00, home median 31.9 / 24.2 s -> 8.0 / 8.0 s, start-pad respawns 81/81 -> 0/21, wait-on-pad hits 38 / 8 -> 3 / 1 (checkpoints alone: 0.83 / 0.92; marshmallow-only: 1.08 / 1.00). Live gbplay 2P on 9104: before [12, 7] deaths, P1 home 139 s, P2 not home in 240 s; after [1, 0] and [0, 1], both home ~21 s. FS9: last hop pad 6 -> ring is the shortest hop (380 px edge gap) with the biggest target; 120 in-engine (4 lines incl. CD12's pad line, random launch phase, 0.25 s reaction) + 18 live gbplay hops: 132/138 home in ~1-2 s, 1 head-bump; CD12's climb12 pilot also cleared it live -> fair, no geometry change. FS9's real cost is falls refuelling on the 120 px pads (climb12 P2: 10 deaths on pad 1) - intended precision lesson, not changed. Evidence tools/out/wk/WK-252_data/ (raw/, live/, harness/), recordings tools/out/rec/WK-252_* (fs8_1p_before/after, fs8_sit_before/after, fs9_lasthop; *_marshonly = intermediate).

### [x] WK-253 [P3][S] Moving Yard + Foundry Smelter hammer islands are off-frame for whole 4-player rounds (all 4 spawns left/centre pin the camera); Crosswind's far-right spawner (3720,480) on screen 21-41 % — f22621f
- Owner: level-designer (+ game-designer for the spawn plan) · Source: WK-226e b7b4c20 (spec §10.e). The islands no longer hold a prize, so they may be dead content in 4P. Do: measure per-arena on-screen share of every platform/spawner in 2P/3P/4P bot rounds; then a spawn-plan or layout fix (e.g. a seat on the island side) or ruled 'fine'. Gravity Gauntlet's design_intent text still says the hammer island holds the power-up (update copy if the island stays prize-less). Status: DONE f22621f (see the STATUS line; per-arena numbers in the commit). Note, not filed: in 3P/4P the lone far-island seat flies to the fight at once, so the Moving Yard / Foundry far islands stay modest (8-36 % / 6-10 %); a prize there would pull play over but breaks CD12's on-frame rule while the director picks points uniformly - a director that only uses on-frame spawners would allow it (game-designer call).

### [x] WK-254 [P1][S] (WK-206 off-script) P3 dies at GO on PRESS GATE / HAZARD YARD / CART CHAOS (and TWIN SWING sweeps the launch) — af199b2+9edcfaa
- Area: brawl (level data) · Owner: level-designer -> qa · Source: WK-206 batch (`tools/out/wk/WK-206_data/an/early206_output.txt`,
  `rec/keep/WK-206_pressgate_f062_GO_crushed.png`, `WK206_pressgate_data.json`)
- Evidence:
  - Seat 2 dies at round_clock 0.00 on PRESS GATE (15/15 human stages, 6/6 bot) and HAZARD YARD (12/12, 6/6). Its spawn (2030, 980)
    sits in the crusher lane (centre (2030, 1030), phase 0.0); the heads are shut when the crusher turns lethal on combat_started
    (`killed` and `combat_start` on the same frame in the recording, "BOUNCE!" over a closed press with OOPS!).
  - CART CHAOS: seat 2 dies at 0.04 s (14/15) under the falling_debris column x 2700 (spawn x 2600).
  - TWIN SWING: 18 human self-KOs under 4 s in 27 starts (16 of them in-bounds hazard kills at about 0.46 s) as goats launch into the hammer sweeps.
- Impact: in 3-4P couch play P3 is out of every PRESS GATE / HAZARD YARD stage before touching the stick, and the HUD calls it
  their OOPS!. Pillar: readable chaos. These are 49 of the batch's 282 human self-KOs under 4 s.
- Do: level data only. Move spawn 3 out of the crusher lane on press_gate.json and hazard_yard.json (or offset the crusher
  `phase` so the heads are open at GO + 1 s), shift the CART CHAOS seat-2 spawn off the debris column, and give TWIN SWING's
  hammers a phase that leaves the spawn decks' airspace clear for the first ~1 s. Re-run sky206/early206 to check no other
  arena puts a seat in a hazard at GO.
- Accept: 0 deaths at round_clock < 1.0 s on these 4 arenas over ≥ 10 stage starts each (hum + bot rig, the WK-206 harness),
  plus one 1080p rendered GO still per arena showing every goat clear.

### [x] WK-255 [P3][S] (WK-206 (c), CD9-02) Opening top ring-outs: FOUNDRY: DROPLETS dry climb + 15 arenas where an early upward super exits the top — 5724d2f
- Area: brawl (level) · Owner: level-designer (lane Lv) · Source: WK-206 (c) (`an/an206_output.txt` §c, `an/extra206_output.txt`)
- Evidence: 76 uncredited human top ring-outs in the first 4 s of 3,780 starts. 16 arenas meet the pre-registered rule (≥ 2 and
  ≥ 5 % of starts): DROPLETS 6/39, MOON PIT 5/36, PENDULUM HEIGHTS 5/45, POUR LINE 4/36, PRESS GATE 4/45, BUMPER GAUNTLET,
  HAMMER ARENA, MEADOW CAROUSEL, SINGLE SWING 3 each, FIRST POUR, SINGLE HAMMER, GRAVITY GAUNTLET, MINEFIELD, PANDEMONIUM,
  SPARK YARD, TWIN SWING 2 each. 58/76 had the goat's own super ≤ 1 s before; 18 are the CD9-02 dry climb (DROPLETS all 6).
- Do (no code, no visible lid):
  - (1) Raise `bounds.top` past a full-tank climb (gap > ~2,700 px from every open seat-0-3 spawn) on FOUNDRY: DROPLETS and the
    static-band arenas that also fire (PENDULUM HEIGHTS, MINEFIELD, SPARK YARD), with MOON PIT / GRAVITY GAUNTLET reviewed as
    WK-222 did for gravity arenas.
  - (2) Game-designer note, not a level fix: the super-launched opening exits are mostly HumanSim aiming a super at a rival
    above. Decide whether that is the game (Smash convention) before moving more lids.
- Accept: on the WK-206 harness, those arenas fall below 2 and 5 % of human starts; credited top KOs still occur later.
- Done 5724d2f (level-designer, evidence tools/out/wk/WK-255/): measured held-A climb ~2,925 px from any spawn -> 10 lids raised to 3,030 px over every seat (Gantry Climb, Wrecking Towers, High Pasture, Twin Towers, Two Hills, Grassy Expanse, Foundry Crack Floor / Hammer and Pour / Inferno). RULED fine: kill-engine lids where clearing the climb costs ~40-57 % of their credited top KOs (Spark Yard, Pendulum Heights, Catwalk, Daisy Ring, Press and Crack; Minefield same shape) - the held climb exits only after ~2.8-3.3 s of straight off-screen thrust (WK-222's >= 2 s rule holds); Droplets' held climb never exits (its 6 = 3 super exits x 2 arms on the same seeds). Gravity arenas pass WK-222 (Moon Pit 2.79 s, Gravity Gauntlet 2.87 s, Black Hole Brawl 3.06 s). SUPER EXITS (all 76 WK-206 exits had the goat's own super 0.16-1.49 s before; 36 are two human seats exiting together = the HumanSim chase-140-px-above ladder) RULED the game: a committed super into open sky. FOLLOW-UPS: (a) game-designer: Tuning.bounds_top_margin 2650 predates WK-95 + boost_gravity_scale 0.8 - a held climb from the top deck exits on ~40 derived/2650-gap arenas; (b) Foundry Meltdown / Meltdown Box / Pandemonium Prime (no static platforms) frame the camera on bounds, so a lid move would re-zoom them - needs play_rect from destructible blocks first; (c) WK-253 owns foundry_smelter (seat 3 air row 2,790 gap) and crosswind_pillars (seat 1 2,650 gap in its uncommitted edit); (d) QA: HumanSim5g chase-above makes two sims climb each other into the top.

### [~] WK-256 [P3][S] NOT SHIPPED 2026-12-07 (WK-256b: P1/P4/GR5 fail; escape model misses the air brake) -> WK-256c designer re-diagnosis (DECISIONS) - (WK-206 (b), CD8-08) MAYHEM human waits outside WK-190's gate: the three gravity arenas run 18 s duels
- Area: brawl (pacing / level) · Owner: game-designer -> level-designer · Source: WK-206 (b), (e)
- Evidence: MAYHEM HEAD+A0 n 235: median 4.9 s, p90 13.1 s, > 15 s 8.9 %, max 36.3 s (gate 6 / 13 / 5 % / 30). 18 of its 21
  waits over 15 s come from BLACK HOLE BRAWL (8/11; two-alive tail median 18.6 s), GRAVITY GAUNTLET (6/15) and MOON PIT
  (4/16). OFF is also outside (9.0 %, max 50.8 s), so WR is not the cause.
- Do: look at why two-alive duels on the gravity arenas don't close (orbit stalls, the golden drop's reach inside wells), or
  start showdown pressure earlier on gravity kill shapes. No timer ending a stage (WK-190 constraint).
- Accept: MAYHEM inside WK-190's gate on a WK-206-rig batch (≥ 200 waits); the gravity arenas' tail median ≤ 8 s.
- Status (re-rank #17): **RULED (a)** (DECISIONS 2026-12-07, spec docs/specs/wk256_circuit_waits_2026-12-06.md §8): escape rule v_esc <= 1600,
  BLACK HOLE BRAWL g 1100 -> 850, GRAVITY GAUNTLET 1000 -> 900, MOON PIT control. **WK-256b batch RUNNING** (headless #1, bars §5.5 in
  PREREG); ships only on a pass. Next-10 #5.

### [~] WK-257 [P3][S] DEFERRED 2026-12-07 to the WK-190 gate review (M1-M3: format-normal, no lever) - was REOPENED 2026-12-07 (falsifier failed on fresh seeds: p90 14.4, 9.4 % > 15 s; pre-set GRASSY EXPANSE lever off-target) -> designer re-diagnosis - (WK-206 (b), CD8-08) MEADOW MILE human waits: > 15 s share 6.2 % (gate 5 %)
- Area: brawl (pacing) · Owner: game-designer · Source: WK-206 (b)
- Evidence: MEADOW MILE HEAD+A0 n 325: median 4.4, p90 13.0, > 15 s 6.2 %, max 26.9 (OFF 7.3 %). Spread across arenas: GRASSY
  EXPANSE 5/15, HIGH PASTURE 3/16, rest 1-2. HIGH WIRE is also over (6.1 %, max 31.1) but was outside this act line's scope.
  SCRAPWORKS 4.8 % and FOUNDRY 4.1 % are inside.
- Do: director call. Either treat a ~1 pp miss with no single cause as inside tolerance (DECISIONS line), or look at GRASSY
  EXPANSE / HIGH PASTURE tails. Could merge with WK-256 into one "waits" item.
- Accept: a DECISIONS line, or MEADOW MILE inside the gate on a re-run.
- Status (re-rank #17): **RULED (c) tolerance miss** (DECISIONS 2026-12-07): closes if WK-256b rig C (fresh seeds, >= 300 waits) has
  > 15 s <= 6.5 %, max <= 30, p90 <= 13.5; else reopens with the GRASSY EXPANSE side-blast lever. Rides Next-10 #5.

### [x] WK-258 [P3][S] SFX variant picker: no immediate repeats (one live run played ko_boom_01 three KOs in a row) — 64f1055
- Owner: gameplay-programmer (AudioManager) · Source: owner KO-sound change 8606191. Do: shuffle-bag or no-repeat-last pick for every multi-file key (ko_boom, hurt_thwap, bleats, impacts); verify with the sfx log over a brawl. Status: open.

### [ ] WK-259 [P3][S] Owner listen: the 'first blood' announcer voice (awYeah.mp3) plays on the same frame as the first KO; 'two left' (combo_preBreak) also at KO time
- Owner: sound-designer after the owner's listen (Needs a human #2) · Source: 8606191 report. The owner asked for 'just an explosion' on a death; these voice/stinger layers ride the KO. Remove or move off the KO frame only on the owner's word. Status: open (owner).

### [x] WK-244d [P2][S build + M QA] Shape-coded team mark inside the name-tag cap (non-colour team channel; WK-244c round-3 grey FAIL) — 5bada6f
- Owner: art-director + ui-ux-designer (glyph pair) -> gameplay-programmer -> blind testers · Source: option review 77ece4e + DECISIONS 2026-12-06. Pre-blind: tag size identical to HEAD, mark >= 4.5:1 vs its keyline on 4 courts, AD + ux sign-off, cap side unchanged, no mark in Brawl/Trials. Blind: arms 0 vs M on fresh seeds, 7 folders / 14 testers, neutral grey question 'Which goats are on the same team?'; bars + decision table frozen in DECISIONS. Status: **DONE 5bada6f** (built c4fc546 /
  3285030, AD 09cb26a, ux 2508629, blind ruled 11d5e93: grey 97.5 % vs arm 0 83.2 %, CVD pass; ON with kit 3; CD13 aa02180 SHIP in play).

### [x] WK-260 [P2][S] Mines between two same-island spawns: the first exchange sets them off (WK-206: 8 deaths in 12 stages on Pandemonium, 8/15 on Press and Mines at 1.1-1.4 s) — b9c0ed4
- Owner: level-designer · Source: WK-254 report (93c786d). Arenas: pandemonium_prime, press_and_mines, first_sparks, bumper_mines, everything_yard, minefield. Do: move mines or spawns so no mine sits between two spawns on one island; measure deaths < 2 s before/after (scan254.py + WK-206 harness). Status: open.

### [x] WK-261 [P3][S] Opening knocks / early sweeps: pendulums knock an unmoving seat at 0.03-0.11 s (Pendulum Heights, Wrecking Towers); Twin Swing first outward swing lands ~2.0-2.5 s (19 deaths < 3 s in 10 bot stages); SD revive points still in a debris column / under a blade (Cart Chaos 2600, Pandemonium 1200) — 5724d2f
- Owner: level-designer · Source: WK-254 report. Do: per arena phase/spawn nudge or a ruled 'fine' with reasons; same scan + harness. Status: open. Done 5724d2f: Pendulum Heights / Wrecking Towers / Twin Swing seats moved out of the ball/blade reach (phase alone cannot delay Twin Swing's first outward pass: 0.68/0.18 is already within 0.07 s of the latest); SD revive points out of reach on Cart Chaos, Pandemonium Prime, Hammer Arena (an offline phase-free SD scan found Hammer Arena's two points at 60-65 % revive death). LEFT: Foundry: The Smelter (SD 3260 on the hammer island, ~60 %) and Moving Yard (SD tie 840/4960, 4960 ~60 %) are mid-edit by WK-253 - fix there; pendulum-only SD points (Windmill Meadow, Wrecking Yard, Hammer and Swing, Swing Mines) are non-lethal and pendulums skip frozen goats; 3P Pandemonium lone seat vs the blade (WK-260 note) not touched (SD-only scope). Headless WK-206-harness counts owed (slot was busy). WK-260 add (b9c0ed4): in 3P PANDEMONIUM PRIME the lone seat 2 (x2250) crosses the centre under the blade and dies at 1.7-1.9 s in 5 of 19 rendered stages (positions x930-1350, y665-845; not the mines) - tools/out/wk/WK-260/rend/p3_pandemonium_prime_*.

### [x] WK-262 [P3][S] Soak #4 F1 + N1: live bot_motion_health() keeps adding stuck time on the end screen (bots steer frozen goats; InputBot ~2342-2359 has no match-running check; per-stage stats are right); WK-248 prints an info line every stage (260+ lines / 80 min) — 0c09c23
- Owner: gameplay-programmer · Source: Soak #4 a84b6ad. Do: gate the live stuck accumulator on the match actually running; drop / debug-gate the per-stage WK-248 print. Also owed: a 20-min frame-rate run with <= 1 other Godot running (Soak #4 fps not assessable under host load) -> merged into WK-264 (re-rank #17). Status: done 0c09c23 (the fps run lives in WK-264).

### [x] WK-244e [P3][S] Kit 3 polish from the UX re-check (200a403): podium name-pill team borders blend into same-team rays (add a 2 px chocolate outline outside, as seat tokens do); Brawl keyboard footer 'GOAT / FLAIR' still shows only the left/right cap (use the WK-244c four-arrow cap) — 45f0e81
- Owner: gameplay-programmer -> ui-ux · Not blocking the kit-3 switch. Status: open.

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

### [x] WK-265 [P3][S] Kit 3 live nits from the switch-on check (5bada6f): the pause card portrait shows the stock orange pack, not the team pack; at kickoff a pip (MOPE) overlaps the fading controls-hint bar; + CD13-04: in sports the P1/P2 pill is the goat colour inside the team-coloured tag (blue 'P1' in a RED tag) — ad733b8
- Owner: ui-ux-designer (call: is the team pack wanted on the pause card?) -> gameplay-programmer · Source: tools/out/wk/WK-244c/switch_on/08_match_kickoff.png, 12_pause.png. Status: open.

### [x] WK-266 [P2][S] (CD13-01) Mine warning beep re-fires almost every frame: driven by the mine's clock since spawn, not time in the warning - MINEFIELD 13,090 beeps / 159 blasts (~8x design, peak 332/s, 87 % of all sfx events); the speeding-up warning becomes a buzz. Same code on brawl mine arenas — e7850f7
- Owner: gameplay-programmer (src/entities/Bomb.gd) · Source: docs/audit/2026-12-07_cd13_playthrough.md CD13-01, tools/out/cd13/data. Status: open.

### [x] WK-266b [P2][S audio] Mine 'countdown' beep (0.22-0.32 s long) overlaps itself at the 14 Hz end of the ramp, so one mine fills the 3-voice cap (sfx_capped ~395 / 117 s on MINEFIELD); still 45 % of sfx events on mine courts at the designed cadence — 0a1a623
- Owner: sound-designer (shorter beep / own key + cap; listen first) · Source: WK-266 e7850f7 report. Status: open.
- Re-rank #17: **raised P3 -> P2** as the rest of CD13-01 (P2) and CD14's gate line 2 (`sfx_capped` near zero). Next-10 #1, rendered now.
  Accept: <= 12 `countdown` per telegraph on MINEFIELD + one Mayhem Mile mine arena, `sfx_capped` near zero, onsets still ramp
  4 -> 14 Hz with no self-overlap; then owner listen list #4.

## Re-rank #17 filings (WK-CD12 `docs/audit/2026-12-06_cd12_playthrough.md`, WK-CD13 `docs/audit/2026-12-07_cd13_playthrough.md`)

### [x] WK-268 [P3][S] Mines keep beeping/exploding after combat ends: 25 beeps during brawl SCOREBOARD, 13 in sports STAGE_END, one blast on SCOREBOARD (pre-existing) — e8df2f9
- Owner: gameplay-programmer (Bomb.gd: gate warnings/blasts on match-running state) · Source: WK-266b 0a1a623 report. Status: open.

### [ ] WK-269 [P3][S audio] (Soak #5: worse, +1.89 dBFS Rocketball / +1.91 Dropshot; master limiter held at -1.95, no output clip) NEW sfx set: a power shot (ball_power + ball body) pushed the SFX bus to +0.9 dBFS; re-check the NEW-set ball_power offsets (+4..+6 dB)
- Owner: sound-designer · Source: WK-266b 0a1a623 report. Status: open.

### [ ] WK-270 [P3][S] DEFECT CONFIRMED (bumper floors pay 30.8-41.4/s at rest > 28.6 drain; build wr_bumper_floor_rearm + A/B, verify incl. MOON PIT top sandwich) - Gravity-well cores are refuel perches: a 0-fuel goat resting on a trampoline OR bumper core refuels to 100 in ~2-6 s (BLACK HOLE BRAWL, shipped GRAVITY GAUNTLET, MOON PIT)
- Owner: game-designer (is this a Pillar 2 defect or intended orbit play? refund_rearm_min_px doesn't stop it) · Source: WK-256b T-POGO, tools/out/wk/WK-256_data/checks/summary.txt. Status: open.

### [x] WK-271 [P3][S] (CD11 pause nit, reproduced 3/3) An unseated keyboard pressing Esc opens 'PAUSED · P1' with pad 0's goat; then only the keyboard can drive the menu (PartyMatch.gd:1795-1801 keyboard->P1 fallback + PauseMenu.gd:115-120 opener-only input) — ca2b67a
- Owner: gameplay-programmer · Ruling (director): an unseated keyboard gets the neutral yellow 'PAUSED' header, exactly like an unseated pad (Q_06 contrast); seated keyboard behaviour unchanged. Source: tools/out/wk/WK-209_recheck/RESULTS.md. Status: open.

### [x] WK-272 [P2][S] Hazard re-KO on the respawn frame: a goat killed by the hammer at the top of its swing died again the instant it respawned, 400-2150 px away (9/71 KOs on SCRAPHEAP/HAMMER YARD; brawl FIRST HAMMER too) — bd6750c
- Cause: the dead body stays at its death spot; the hazard's overlap list keeps it 2 physics frames after respawn(). Fix: Player.overlap_is_stale() + shared Hazard.overlap_can_kill() in SpinningHammer/Bomb/FallingDebris/Crusher/Hazard; no spawn invulnerability added; credit via KillPipeline unchanged. Repro 3/3 -> 0/3 on 3 arenas. Source: WK-112 QA.

### [x] WK-273 [P2][S design] Sports hammer courts are side-biased at kickoff: the hammer clock reads 1.45 s at every GO, so the hammer always starts on BLUE's side; all 15 KOs before GO+0.8 s on HAMMER YARD were BLUE's upper-slot goat — 9c6aedd
- Owner: game-designer -> level-designer/gameplay-programmer · Source: WK-112 LADDER.md. Candidate levers (not on the WK-112 ladder): hammer phase key, kickoff pose mirrored per point / alternating by conceding team. Also THE SCRAPHEAP. Status: open.

### [ ] WK-274 [P3][M design] Redesign HAMMER YARD (and optionally THE SCRAPHEAP) to return to the sports list: R2 (swing-only lethal hammer, 590b4f9) fixed lethality (9.7 KO/min, dead 4.0 %) but missed rally bars B4/B5/B6 narrowly (median point 7.45 s, rival credit 27.3 %, 1 short point after a KO)
- Owner: game-designer -> level-designer · Source: tools/out/wk/WK-112/R2_RESULTS.md, recording tools/out/rec/WK-112_R2_hammeryard. Not pulled without owner feedback or a CD flag that sports needs more courts. AD look call on the parked-state tint pending. Status: open.

### [x] WK-275 [P2][S art] BLACK HOLE BRAWL core art reads wrong: the swirl is drawn to 264 px vs the 120 px collider, so a goat resting/pogoing on the core (centre ~164 px) sits on the hot swirl and looks 'inside the black hole' (WK-256d ON makes this frequent) — 5383822
- Owner: art-director (option A: swirl ends ~164 + bright bouncy rim at the collider edge) or game-designer (option B: grow the collider to the art). Gate for WK-256d ON reaching players. Source: docs/audit/2026-12-07_wk256d_cd_feel.md, tools/out/wk256d/cd/vis_black_hole_brawl_1_0080.png. Status: open.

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

### [x] WK-CD12 [P1][M] Creative-director cold playthrough #12 (recurring) — a029697
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #17 · Area: all
- Result: LONG HAUL / Brawl / Trials (thin) / front end / WK-248 HUD / WK-251 camera SHIP; THE BOX FIX (carried = WK-249). Triage a1ef152:
  CD12-01 -> WK-226e, CD12-03 -> WK-183b, CD12-05 -> WK-252, CD12-02 -> WK-249, CD12-04 -> owner listen list, CD12-06 -> WK-226b evidence.

### [x] WK-CD13 [P1][M] Creative-director cold playthrough #13 (recurring) — aa02180
- Source: WEEKEND_LOOP step 6 · Owner: creative-director, then producer re-rank #17 · Area: all
- Result: SHIP the team kit (kit 3 + mark, worst-case picks on 5 courts, picks carried across modes); LONG HAUL / BOWL / MINEFIELD /
  Dropshot / Brawl / Trials SHIP; THE BOX FIX (carried); audio FIX (CD13-01). Triage 02061a3: CD13-01 -> WK-266 + WK-266b,
  CD13-02 -> WK-263, CD13-03 -> WK-249 reopen file, CD13-04 -> WK-265, CD13-05 -> CD14 watch, nit -> WK-267.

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
- When / how / watch: the "Next cold playthrough: WK-CD14" block under the Next 10 (re-rank #17). Same rig as CD12 / CD13.
- Status: open (Next-10 #10).
- Watch added 2026-12-07 (WK-275 AD re-grade): on BLACK HOLE BRAWL, does a first-time player burn fuel fleeing the core in the first 30 s? If yes, the fix is a first-contact bounce cue, not the swirl colour. Also in scope if landed: WK-273 mirrored hammer kickoffs, sports now 6 courts (SCRAPHEAP + HAMMER YARD removed), WK-209/271 join + pause fixes, WK-272 no re-KO on respawn.
