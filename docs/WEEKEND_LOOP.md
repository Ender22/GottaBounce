# Weekend Loop — unattended polish run (started 2026-11-14)

The owner played the build and called it "a shitty prototype with a lot of weird things, nonsense
controls (B opens pause on Xbox) ... 2 users using 2 controllers totally cant select their character
like a normal game". He is NOT involved: this run is about what the AI studio can do on its own.
Goal: turn GottaBounce into a proper, conventional, fun couch party game. Re-read this file at the
start of every loop tick (it survives context compaction; your memory of earlier ticks may not).

## Ground rules
- Branch `weekend/polish` only. Never switch branches, rebase, reset --hard, or clean (pushing to origin is allowed — owner removed the push block 2026-11-16)
  (deny rules in `.claude/settings.json` enforce most of this). The owner's
  `PLAY GOTTABOUNCE.bat` plays whatever is checked out, so the working tree must always be playable:
  never end a tick with a broken parse gate or a half-applied change uncommitted.
- Deny rules match the WHOLE command text: a commit message mentioning "push", "clean" or
  "reset --hard" after `git` gets the commit denied. Reword the message.
- Commit ONLY the files you changed, by explicit path (`git add -A` is forbidden — parallel agents).
- LESSONS: append anything non-obvious you learn to `docs/WEEKEND_LESSONS.md` the moment you learn it (context
  can be lost at any time). Read it on fresh context right after this file.
- Bookkeeping helper: `python tools/wk_mark.py done <hash> "<line>" WK-NN ...` (or `tried "<reason>" WK-NN`).
- After each commit: tick the item in `docs/BACKLOG.md`; if the state changed, edit `docs/STATUS.md` IN PLACE (RESUME HERE /
  the game today). STATUS is a snapshot <= 150 lines, never a per-commit log (DISK-1d; `tools/docs_budget.py` warns).
- Respect `CLAUDE.md` non-negotiables, `Tuning.gd` DO-NOT-TOUCH list (skill
  `gottabounce-change-control`), INV contract (skill `gottabounce-architecture-contract`).
- One rendered game PER PORT (WK-130). Each agent picks its own port in **9102-9105** (9101 belongs to another
  project, BeatSamurai: never use or stop it) and passes it everywhere: `run_game.ps1 -Port N`, `gbplay.py --port N`,
  `stop_game.ps1 -Port N` (or `GB_PORT=N`). Never run no-arg `stop_game.ps1` / `run_game.ps1 -KillAll`
  while other agents run — they kill every Godot. Recordings bind no port (`--gb-port=0`). Take
  perf/feel timings with no other rendered game running (CPU sharing).

- CONCURRENCY CAP: <= 3 agents running Godot at once; <= 1 headless batch (<= 2 processes). The PC froze at 5.
- SCRATCH ISOLATION: each agent writes its scripts/data only under scratchpad/<item-id>/ and passes --port explicitly; the scratchpad is shared (2026-11-21 WK-222 incident: a clobbered script drove another agent's game).
- WAIT LOOPS HAVE A TIMEOUT: every background `until ...; do sleep N; done` waiter must also stop after a deadline (e.g. `for i in $(seq 1 720)`) and kill its own waiter when the thing it watches is abandoned (2026-11-21: a WK-48 waiter on an abandoned log ran 12 h, showing the agent as "waiting on shells").
- COMMITTING SAFELY (corrected 2026-11-21): (a) files ONLY you edited: `git add <paths>` then `git commit -m ... -- <paths>`. (b) files that also hold another agent's uncommitted hunks: stage only your hunks with `python tools/stage_hunks.py`, check `git diff --cached --stat` lists ONLY your changes, then `git commit -m ...` with NO pathspec, immediately. NEVER use the pathspec form on a shared file: `git commit -- <path>` commits the WHOLE working-tree file and ignores the index (2026-11-21: WK-230b's 206742a swept WK-244c's hunks in; fixed in f75a1b2).
- NO rm -r / rmdir / Remove-Item -Recurse (deny-listed; they pop approval prompts on the owner). Delete your own scratch with `python tools/scratch_clean.py [--dry-run] PATH...` - it only deletes inside scratchpad/<item>/ or tools/out/<category>/<thing>, never a folder another agent is using. Put large A/B builds on D: under tools/out/wk/<item>_data/.

## One tick
1. `git status` + `git log -3` — if a previous tick left uncommitted work, finish/validate it or
   revert just those files (`git restore <path>`), never leave it dangling.
2. Open `docs/BACKLOG.md`; take the highest-priority unchecked item (or 2-3 small related ones).
   Skip items marked BLOCKED (needs owner/money/external) — note why.
3. Build: delegate to `gameplay-programmer` (or level-designer / art pipeline) with a self-contained
   brief, or do it directly if small. Programmer runs the parse gate.
4. Verify RENDERED: `qa-playtester` (or self) drives the real game — keyboard AND simulated pads
   (`gbplay.py raw '{"command":"gamepad",...}'`), screenshots LOOKED at, saved to
   `tools/out/wk/<item-id>_*.png`. UI changes also get a `ui-ux-designer` Ship/Fix/Reject verdict
   against `docs/COUCH_CONVENTIONS.md`; visual art changes get `art-director`.
   **Motion / feel / bot-behaviour / hazard-motion changes ALSO need a WK-93 recording**
   (`powershell -File tools/record_match.ps1 -Name <item-id>_<what> ...`, fixed-fps Movie Maker, see the
   run-and-playtest skill "Match recordings") with its contact sheet / aim report LOOKED at — stills
   and outcome stats miss motion pathologies. Before/after recordings when the change alters motion.
5. Only on a pass: commit with message `weekend: <ID> <summary>`, tick BACKLOG (and STATUS only if the state changed).
   On a fail: fix once or twice; if still failing, revert the item's files, mark it
   `[~] attempted — <why>` in BACKLOG, move on. Never loop forever on one item.
5b. Disk hygiene (DISK-1, 2026-12-08: this rule existed and was not followed; `tools/out` reached 52.8 GB). Now automated:
   `record_match.ps1` deletes raw frames after the sheets; closing an item prunes its media (post-commit + SessionStart hooks).
   Still yours: delete any scratchpad project copy you made; never put one in `tools/out` (docs/PIPELINE.md §5).
6. Every ~6 items (or when the backlog's top is exhausted): a fresh `creative-director` cold
   playthrough of the integrated build; new findings go to BACKLOG via `producer` re-rank. Every
   ~12 items: a `soak-test` bot-match run for crashes/leaks.

## Priorities (producer keeps BACKLOG ranked by these)
P0 broken normal couch play (controls nonsense, can't join/select, dead ends, crashes) >
P1 obviously amateur vs Smash/Duck Game/TowerFall > P2 polish/juice > P3 nice-to-have.
Depth over width: make the core brawl + front-end flow genuinely good before new content/modes.
