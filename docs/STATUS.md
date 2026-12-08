# STATUS — current state & next steps

> **A snapshot, not a log.** A fresh context reads this first, so it says where things stand NOW. Edit it in place
> when the state changes; don't append a line per commit (the commit log, `docs/BACKLOG.md` and `docs/DECISIONS.md`
> are the history). Keep it under ~150 lines (`tools/docs_budget.py` warns).
> The full log up to 2026-12-08 (837 lines) is `docs/archive/STATUS_log_2026-07-02_to_2026-12-08.md`.

**Last updated:** 2026-12-08 (DISK-1d: docs compaction)

## RESUME HERE
- **The studio is PAUSED by the owner (2026-12-07).** Every in-flight task finished before the pause; nothing is running.
  The owner had resumed it on 2026-12-06 ("use lots of tokens") and stopped it again on 2026-12-07. No new dispatches until he says so.
- **On resume:** producer re-rank #18 first (skill `bug-triage`), then dispatch from **BACKLOG "Next up"**. The queue the studio
  paused on: (1) WK-278 CPU stall at a gravity core -> WK-256d fresh-seed recheck -> ship or back to the designer -> WK-270 A/B;
  (2) WK-263 v2 Step 0 -> A/B; (3) WK-276 golden-drop fair-fallback design; (4) WK-269 / WK-277 / WK-275b; (5) WK-264 quiet fps;
  (6) WK-230b; (7) WK-127b re-verify; (8) WK-CD14 cold playthrough on its trigger.
- **Branch:** `weekend/polish` (work happens here; `master` is the main branch). Procedure: `docs/WEEKEND_LOOP.md`.
- **2026-12-08 housekeeping (DISK-1, owner ask):** the repo folder was 56 GB (screenshots, raw recorder frames, project copies in
  `tools/out`); now ~7 GB. Evidence now has a lifecycle (PIPELINE §5): the doc is the record, `tools/out` is scratch and an item's
  media is pruned when it closes; closed BACKLOG items live in `docs/archive/BACKLOG_closed.md`.

## The game today
GottaBounce is a goat party brawler ("Duck Game x Smash Bros, no guns"): bounce, fly, smash, recover; the jetpack is movement and
weapon; an un-charged super is THE attack. 1-4 players on one screen (keyboard + pads), CPUs fill the seats.
- **BRAWL:** the core kill race (off-screen kills, lives, first to N kills = 10, owner-locked); a golden showdown drop decides long
  stages. Five circuits: MEADOW MILE, THE SCRAPWORKS, THE HIGH WIRE, THE FOUNDRY (pool 16), MAYHEM MILE (pool 20), with mastery unlocks.
  Lethal hazards (hammers, crushers, mines, pendulums, debris, collapsing floors, gravity wells) with telegraphy and kill credit.
- **TRIALS:** binary completion, no clock or medals (v10). Sets: FLIGHT SCHOOL (9-course campaign that teaches the super), NEEDLE & KEY,
  GOAL RUSH, THE PHYSICS LAB, ORBIT, MIXED CHALLENGES (8 each). A fall is a free respawn.
- **SPORTS:** Rocketball (6 courts: CENTER PITCH, THE BOX, LONG HAUL, THE BOWL, MINEFIELD, THE CRUSHER; instant kickoffs, owner ruling
  2026-11-22) and Dropshot (BEACH, REEF, DOME). Team read = kit 3 team rims + shape team mark, default ON (5bada6f).
- **Cast:** "the Herd", 10 goat skins. The pick is cosmetic: every goat plays Standard (WK-32a, 2026-12-06).
- **Front-end:** title -> mode -> couch lobby (HerdLobby: join, seat, team, skin, flair) -> arena / court / circuit select -> match ->
  score screen. Gamepad-first, Theme-driven `.tscn` UI. Options include MUSIC SET / SFX SET (CLASSIC default; NEW = ElevenLabs sets).
- **Quality signals:** CD13 (2026-12-07) rated every mode SHIP except THE BOX kickoff (FIX; WK-249 deferred) and the mine beep (fixed
  since, WK-266 / WK-266b). Soak #5 PASS (bb883c9: 82 min, 0 crashes / hangs / leaks / errors). 13 cold playthroughs so far.
- **Unverified by design** (no human in the loop; BACKLOG "Needs a human"): audio by ear, real pads in real hands, a human fun pass.

## Where things are written down
| Need | Doc |
|---|---|
| What to do next, item details | `docs/BACKLOG.md` ("Next up"; closed items in `docs/archive/BACKLOG_closed.md`) |
| Why something is the way it is | `docs/DECISIONS.md` (newest first) |
| How the autonomous loop runs | `docs/WEEKEND_LOOP.md` + `docs/WEEKEND_LESSONS.md` (read on fresh context) |
| Game identity / fantasy check | `docs/VISION.md`, `docs/GAME_ESSENCE.md` |
| Validation, art pipeline, disk + evidence rules | `docs/PIPELINE.md` |
| Couch UI conventions | `docs/COUCH_CONVENTIONS.md` |
| Code seams, invariants | skill `gottabounce-architecture-contract` (old project's `docs/reference/ARCHITECTURE.md`) |
| Owner rulings and feedback | `docs/feedback/` |

## Standing rules a fresh context trips on
- **Ports:** GottaBounce agents use **9102-9105** (`run_game.ps1 -Port N`, `gbplay.py --port N`, `stop_game.ps1 -Port N`). Port **9101
  belongs to another project (BeatSamurai): never use or stop it.** At most 3 rendered games + 1 headless batch. Never run no-arg
  `stop_game.ps1` / `run_game.ps1 -KillAll` while other agents run. Recordings bind no port.
- **Commits:** parallel agents share the git index: commit shared files (`BACKLOG.md`, `STATUS.md`, `Tuning.gd`, `EventBus.gd`) via a temp
  index (`GIT_INDEX_FILE`) or `tools/stage_hunks.py`; never `git add -A`. Leave the owner's untracked `PLAY GOTTABOUNCE.bat` alone.
- **A/B builds:** from a pinned commit (`git archive` into your scratchpad), never the shared working tree and never into `tools/out`.
  Sports arms that must be pre-kit set `GB_WK244C=0 GB_WK244D=0`.
- **Evidence:** name folders `tools/out/wk/<ITEM-ID>...`, capture bulk as JPEG, write what the stills show into the item; closing the item
  deletes its media. Keepers (<= 3 JPEGs) go to `docs/evidence/<ITEM>/`.
- **Feel constants** live in `src/core/Tuning.gd`; protected ones need skill `gottabounce-change-control`. Levels are JSON.

## Watch out for (hard-won, still true)
- **gbplay `eval`:** the context is a Node with `get_tree()`, not the match; reach it via `get_tree().current_scene`. Multi-line evals
  run but return null; single expressions return values.
- **Zombie Godot processes** make runs slow or wrong: stop your own game with `stop_game.ps1 -Port N`; verify the scene path.
- **Display asleep = bogus perf** (Windows Modern Standby throttles a windowed Godot to ~30 Hz): `gbplay perf` checks it; never trust
  fps / timing numbers taken with the screen off. Take timings with no other rendered game running.
- **Refuted, do not chase:** "crash ~12 stages" and "fps 79 -> 28" (2026-07-04: zombies + unfocused-window throttling).
- **ChatGPT art:** attach references via clipboard Ctrl+V (STA PowerShell SetImage); edit outputs need `art.py keyout --tol 45`.
- **Windows:** ASCII-only `.ps1`; `dangerouslyDisableSandbox: true` on Godot shell calls; a mis-quoted `--path` can launch the wrong project.
- **Validate motion, not just outcomes:** outcome stats + stills miss motion pathologies; watch a WK-93 recording (`record_match.ps1`).
