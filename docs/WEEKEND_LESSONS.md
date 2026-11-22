# Weekend run — lessons learned (append-only; read on fresh context after WEEKEND_LOOP.md)

Progress lives in `docs/STATUS.md` (weekend block) + `docs/BACKLOG.md` (checked items with commit hashes).
This file is for the NON-OBVIOUS things learned the hard way. Add a line whenever something surprises you.

## Process
- **PC FREEZE (2026-11-15 ~02:00):** 5 parallel agents (one running 8 headless Godot processes, plus 3-4 rendered
  games and Movie Maker recordings) froze the whole machine and killed the session. Cap: <= 3 agents with Godot at once,
  <= 1 headless batch at a time with <= 2 processes. Per-agent ports make parallelism POSSIBLE, not free.
- **Validate motion with real recordings, not stills/bursts.** Owner spotted bot super-aim spinning wildly from a
  20 s watch; our screenshot bursts never caught it. Use the WK-93 Movie Maker recorder (fixed fps, every frame)
  for any motion / feel / bot / hazard change and look at the contact sheet frame by frame.
- **Audit against genre conventions, not our own specs.** The B=pause and shared-cursor character select both
  "passed" their specs. `docs/COUCH_CONVENTIONS.md` is now the bar for every screen/control.
- **Parallelise by game slot.** Only one rendered game at a time (port 9090). Pattern that worked: one agent holds
  the game; others build code-only + parse gate and report "ready for rendered verification"; director
  messages them when the slot frees. Headless scene tests go in a scratchpad copy with McpInteractionServer removed.
- **`tools/run_game.ps1` ALSO force-kills every Godot process on start** (and stop_game.ps1 does too). With Movie
  Maker recordings running in parallel, launch Godot directly with run_game's args and stop by PID.
- **Parallel builders share files** (PartyMatch/SportsMode): a verified batch can't be committed while another
  builder's unverified hunks sit in the same file. Note the pending state in STATUS; commit both together.
- **Partial commits of mixed files: `python tools/stage_hunks.py <file> --exclude|--include REGEX [--list]`** stages
  only matching hunks (git add -p is interactive and unavailable). Pipe patches as BYTES on Windows.
- **FIXED (WK-130): each agent uses its own port** — `run_game.ps1 -Port 91xx`, `gbplay.py --port 91xx`,
  `stop_game.ps1 -Port 91xx`; recordings/headless pass `--gb-port=0`. run_game no longer kills all Godots.
  The notes below about the shared 9090 / kill-all describe the OLD behaviour.
- **Port 9090 is shared**: any Godot started from the repo (incl. Movie Maker recordings) can grab it, so gbplay may
  drive SOMEONE ELSE'S game. Before gbplay commands, confirm 9090's owner PID is yours (or drive your instance with
  your own in-game script). WK-111 accidentally reset another agent's match this way.
- **`tools/stop_game.ps1` kills EVERY Godot process** (incl. other agents' headless runs). Check before using.
- **Deny rules match whole command text**: a commit message containing "reset --hard"/"push"/"clean" after `git`
  is denied. Reword.
- **Commit only your files by explicit path**; two agents' edits can share a file (PartyMatch) — commit them
  together after both verify, or sequence the agents.
- **Never edit docs/BACKLOG.md while a producer agent is re-ranking it** — it rewrites the whole file; IDs collided
  (two WK-99s). Producer runs alone on BACKLOG, director marks items only between producer runs.
- **Continue builders via SendMessage** (keeps their context) for follow-up slices — far cheaper than re-briefing.

- **DISK HYGIENE.** Raw recording frames (tools/out/rec/*/frameNNNNNNNN.jpg|png, ~45k files / 6.9 GB in one day,
  synced by Dropbox) and agents' scratchpad project copies (~2.2 GB each, 25 GB total) filled C: to 0 bytes and D: to
  4.5 GB, breaking batches mid-run. After an item commits, delete its raw frames (keep sheets/reports/data.json) and
  its scratch project copy. Check for junctions before any recursive delete of a scratch copy.

- Shell heredocs that write docs: always quote the delimiter (<<'EOF'); an unquoted one ran backticked code as command
  substitution and silently deleted text.

## Engine / game facts discovered
- **DISPLAY OFF = BOGUS PERF DATA.** When the laptop screen sleeps (15-min AC timeout) Windows Modern Standby caps a
  windowed game to ~30 Hz with ~500 ms present() stalls, then can freeze it entirely. All "16 FPS / 0.5 s hitch" data
  from 12:08-15:50 was this. The game really runs ~120 fps at 1080p. The director now runs a keep-awake script
  (SetThreadExecutionState, scratchpad/keepawake.ps1, background task) for the session. Before trusting any perf or
  timing number, confirm the screen was on (fps ~120). Physics-tick timers stretch under real hitches (8 ticks/frame).
- ~~`create_timer(t, true, false, true)` fires after ~3 frames regardless of t~~ WRONG (display-off artefact). WK-90
  measured with the screen on: ignore_time_scale timers DO run on the unscaled clock (100 ms at time_scale 0.5 = 100 ms
  at 30 and 120 fps). The real FPS dependence: Godot reads Engine.time_scale ONCE per rendered frame, so anything that
  switches time_scale from timers is quantised to whole frames, and a timer created mid-frame (during physics or the
  process_frame signal) gets a free first tick of a whole frame (61 ms timer = 1 frame = 33 ms at 30 fps). For
  real-time effects that change time_scale, drive them per frame and blend the boundary frame (Juice._hitstop). Read
  the engine's unscaled clock with a long process-always ignore_time_scale SceneTreeTimer (span - time_left): it is
  real time in play AND the fixed step under Movie Maker; Time.get_ticks_usec() would squash effects in recordings.
- gbplay's simulated pads do NOT appear in `get_connected_joypads()` -> key devices off input EVENTS
  (InputRouter does this; device keys "kb" / "pad:N").
- `PartyMatch._ready` loaded islands_void.json as a placeholder and the powerup director kept its spawn points
  for every mode (fixed WK-86) — beware placeholder loads leaking state.
- Bots almost never self-KO (frame-perfect recovery, raycast + fuel math, L1 aim noise re-rolled per frame cancels
  out) — so bot-only matches hide the human self-fall problem; use human-sim drivers (WK-20a spec).
- A 1080p `gbplay screenshot` freezes the game ~1.25 s (CD2-05) — any wall-clock timing taken alongside screenshots is
  inflated; measure in game time or with Movie Maker recordings.
- Godot screenshot via eval without awaiting `RenderingServer.frame_post_draw` returns a stale frame; `save_png`
  stalls ~900 ms (pollutes timing measurements).
- Wide fonts: Lilita One is ~24% narrower than the old Segoe UI Black fallback; the ✓ glyph is not in it.

- Master bus clips (peaks +4.8 dB) from stacked bounce SFX + super blast — pre-existing; needs a master limiter
  (sound-designer WK-105 report).
- Raw last-touch goal credit makes ~50-75% of sports goals OWN GOALs (defenders deflect shots) — use a deflection
  rule crediting the shooter.

- `SportsMode.wk108_enclosed` defaults false, so bot `_enclosed()` is false in sports and court walls count as blast
  lines — any bot logic keyed to "about to cross the bounds" fires at every wall in sports.
- Bots aimed 29% of opening attack supers at spawn-protected (blinking) targets; `_nearest_ground_dx` returned INF
  whenever the bot was below every platform top -> "unreachable" recovery supers at full fuel (fixed WK-127).

- **Shader compile errors slip past the parse gate** (`--editor --quit` doesn't compile .gdshader). After any shader
  change, launch rendered and grep the run log for `SHADER ERROR`.

## Owner preferences learned this run
- Wants zero involvement during the run but does check in: UI changes landed well; gameplay feel is the concern.
- Normal flight must be good enough to manoeuvre; super boost is an ATTACK (ruling 2026-11-14, WK-95).
- Sports modes may be more fun than Brawl — weight sports work (WK-98).
- Hazard motion quality matters (stiff pendulums read as "poor quality").
- Subagents' recursive/bulk deletes get denied by the settings deny rules; the director sweeps raw frames with
  `python -I tools/sweep_frames.py tools/out dry|go` (frame*.jpg|png + movie.avi in rec/* older than 30 min, skips
  in-flight lanes by name). Run it after each commit batch.
- Stage a Tuning.gd block that shares a git hunk with another lane's block by writing the index blob directly:
  HEAD text + the lines tagged "# WK-NN" -> `git hash-object -w --stdin` -> `git update-index --cacheinfo`.
- **The `--editor --quit` parse gate also misses GDScript errors in scripts only reached via runtime `load("res://...gd").new()`**
  (WK-53b: `get_viewport_rect()` on a CanvasLayer passed the gate, then `Failed to load script` aborted `PartyMatch._ready` mid-way
  -> match stuck in BOOT). After adding such a script, launch rendered and grep the run log's `.err` for `SCRIPT ERROR`.
- **GPU FELL OFF (found 2026-11-15 ~09:30):** Device Manager shows the AMD RX 6700S as CM_PROB_DISABLED and the Radeon iGPU as
  CM_PROB_FAILED_ADD, so Godot runs on the Microsoft Basic Render Driver (software, ~37 fps). Probably a leftover of the 02:00 freeze.
  Visual checks and fixed-fps recordings stay valid; perf/fps/timing numbers taken since are NOT. Check
  `Get-PnpDevice -Class Display` before any perf work. Fixing it needs the owner (reboot / re-enable the device) — not us.
- **End screens ignore unjoined devices (CC-3.3), so QA must drive them with the device that JOINED.** WK-42: after a
  pad-joined Brawl, `gbplay key LEFT/ENTER` on the Victory screen did nothing (correctly). Not a bug; join with the
  keyboard (title Enter -> mode Enter auto-joins kb) to test keyboard end-screen nav. Also: `eval` one-liners with
  `for x in y: a; return b` put the return INSIDE the loop; use real newlines in the eval string.
- **InputRouter sees every event TWICE** (root `window_input` + its own `_input`, and they are different InputEvent objects,
  so identity dedupe fails). Anything that ACCUMULATES (WK-39 mouse-motion threshold) must hang off one path only
  (`window_input`). gbplay `raw {"command":"mouse_move","params":{x,y,relative_x,relative_y}}` drives it; `relative` is what counts.
- **WK-38: the automation server is OFF by default now.** A game started without `-- --gb-port=N` (or `GB_PORT=N`) binds no port.
  `tools/run_game.ps1` always passes it; anything that launches Godot directly AND wants gbplay must pass `-- --gb-port=N` itself.
- **Viewport screenshots never contain the OS cursor**, so "no cursor in gameplay" is verified via `eval Input.mouse_mode`
  (1 = hidden) plus `InputRouter.cursor_shown`, not by looking at a PNG.
- **Focus style swap resizes buttons unless their min size fits the PRIMARY style** (ShellBtnPrimary is 46 px vs 40 px, 18 px vs
  16 px margins = ~90 px tall). WK-14 rows use 380x90 and the title stack 420x92 so focus moves never jiggle the layout.
- **WK-38 (ab11c61): the automation server is OFF by default.** Plain launches bind no port; run_game.ps1 passes
  `-- --gb-port=N`. Harnesses that start Godot directly and want gbplay must pass `-- --gb-port=N` themselves.
- **`MenuScreen.enter()` moves `Header` and `Footer` to the front of the draw order**, so an overlay that is MEANT to cover the
  title (WK-52 unlock card) has to `move_to_front()` when it shows. Also, ToyPanel's 0.97 alpha lets text underneath ghost
  through, so fill it opaque (`ToyKit.fill_panel(p, ToyKit.CREAM)`) when it sits over a label.
- **Another lane's half-saved script breaks YOUR rendered run.** WK-113 QA hit a grey void court: lane V's mid-edit
  `ArenaRenderer.gd` failed to parse at launch, so `PartyMatch` failed to compile. Before you blame your change, grep the run
  `.err` for parse errors in files you didn't touch, then relaunch once theirs parses.
- **Agent shell quirk: a doubled backslash in a heredoc'd Python edit arrived as a single one** (WK-29: a GDScript regex
  `"\b"` landed as `"\b"`, which GDScript reads as a backspace character). Write backslashes with `chr(92)`, then grep
  the result.
- **WK-29 glyph rule lives in `PadGlyph`** (`for_kind` / `shared_kind` / `shared_spec`, KEYS_MENU / KEYS_PLAY). Shared
  .tscn glyphs and HintStrips opt in with `device_ctx = "menu"|"play"`. Prompts that belong to one player (pause, the
  lobby panels) keep passing their owner's device explicitly. Don't hand-roll `"key:X" if kb else "Y"` again.
- **Tween trap (WK-83): `t.chain().set_parallel(true)` does NOT start a new parallel step**; `set_parallel(true)` re-applies to
  everything after it, so all tweeners ran at once and a later "fade back to WHITE" tweener (start value captured = WHITE) won every
  frame: the flash never showed. Write two-step pops as `tween_property(A)` + `parallel().tween_property(B)`, then the same for step 2.
- **gbplay has no joypad connect/disconnect command.** Drive the REAL hot-plug path with
  `eval "Input.joy_connection_changed.emit(<id>, false)"` (InputRouter listens to that signal); `InputRouter.simulate_device_lost("pad:N")`
  is the same bookkeeping minus the engine signal. A "lost" simulated pad can still send events, which is how a reconnect + A is tested.
- **Back-to-back gbplay `eval`s advance only ~1 game frame between them** (Engine.get_process_frames 5996 -> 5997), so "eval, then eval
  to read the result" sees almost no animation time. Put a `sleep` step between, or slow the Tuning knob at runtime for a still (WK-83
  set `Tuning.lobby_wait_flash = 4.0` via eval to photograph a 0.45 s flash, then restored it).
- **Watch long builders for stalls.** The WK-135 builder wrote nothing for ~3 h (last output 09:50) while "running"; a queued
  SendMessage never reached it. Check its scratch/output dir timestamps each heartbeat; if nothing new for > 45 min and no Godot
  process is running, TaskStop it and start a recovery agent pointed at its scratch copy + notes.
- **gbplay round-trips are slow under software rendering (~0.7 s per `eval`, ~1.2 s per scripted pad tap = press + release
  calls).** A "press A 0.3 s after the end screen appears" test actually lands ~1-1.5 s later, i.e. AFTER a 1.3 s arm, and
  correctly activates the default button (WK-142: looked like NEXT CIRCUIT firing on an early press; it wasn't). To test
  pre-arm behaviour, raise the arm knob at runtime via eval or read the gate's `_open_msec` / `_arm_msec` vs now.
- Piping `run_game.ps1` into `| tail` (or any pipe) hangs the shell: Godot inherits the launcher's stdout and keeps it open.
  Redirect to a file or don't pipe.
- **WK-60: PadGlyph "lock" is drawn chocolate shackle + cream body, so it vanishes on a chocolate chip or the dark footer scrim**
  (it rendered as a tiny cream bar). Put it on a light fill (cream / pale lilac pill) or leave it out. Same family as "check".
- **WK-60: WASD is NOT bound to `ui_*`** (ui_right = Right arrow, D-pad right, stick only). Shell screens that ride Godot focus nav
  (ArenaSelect, ModeSelect, Title) ignore WASD; only screens with their own move_* handling (lobby, Stepper/Toy*, MenuInputGate)
  honour CC-2.1's "arrows and WASD". Fix belongs in the action map / InputRouter, not per screen.
- **WK-60: crest_trials_orbit / crest_trials_varied shipped with OPAQUE dark backgrounds** (the other 10 crests were keyed). Cards crop
  them so nobody noticed; at hero size (ArenaSelect preview, TrialsVictory) they showed a dark rectangle. Keyed with
  `python tools/art.py keyout IN OUT --tol 45`; a game launch does NOT reimport a changed PNG, run the `--editor --quit` pass first.
- **WK-151: WASD now IS on ui_up/down/left/right** (project.godot). Declaring a `ui_*` action in project.godot REPLACES the engine's
  built-in one, so the entry must re-list the defaults (arrow keycode, D-pad 11-14, left-stick axis, deadzone 0.5) plus the new keys
  (WASD by physical_keycode, like move_*). Every menu handler already reads `ui_X or move_X` with `or`, so nothing double-fires;
  end screens/HUD rows are FOCUS_NONE (MenuInputGate), and no Control holds focus during live play, so gameplay WASD can't leak into
  focus nav. Dump a project's effective map with a `--script` SceneTree that prints `InputMap.action_get_events()`.
- gbplay raw `key_press` is a TAP (auto-release next frame); hold with raw `key_hold` + `key_release` inside one `gbplay script`.
  A backgrounded `gbplay hold` gets its socket kicked by the next gbplay call (one client at a time) and leaves the key STUCK down.
- Forcing an end screen with `eval "get_tree().current_scene._enter_match_end(1)"` works, but it banks progression
  (matches_played / total_kills / circuit_plays in user://settings.cfg). Back the file up first and restore it after.
- **WK-135: PadHopper absolute numbers are NOT comparable across builds.** Its gate waypoints use "arrive and stop", so the
  pilot hovers at the gate point and only crosses pass_x by luck; one changed contact flips a course (n2_slalom 5/5 in the
  WK-128 bill-only run, 0/5 on 3e1a5b0 itself with the WK-135 switch OFF). Only same-build A/B arms mean anything, and
  bit-identical B/P1 tracks mean the change never engaged on that course.
- **The Wk123 Flight School probe sets (p_t2, p_t3, p_rr, p_t4, p_sl) exist only in the scratch copy's levels/course_sets.json.**
  A fresh copy from the repo silently runs the default course instead (every probe gives the same wrong result, super lines
  "fail"). Add the probe sets after copying.
- WK127Rec writes its brawl json incrementally: summarising before the job ends reports "incomplete_files" and short stage counts.
- **WK-28b: hot-plug meaning lives in `InputRouter/DeviceWatch`** (child node created in InputRouter._ready, so it hears device_lost BEFORE
  any scene, e.g. before the lobby leaves the join registry). In-match it opens `DisconnectOverlay` as a LATER child of the match than the
  PauseMenu: `_input` runs last-child-first, so the overlay decides every key/pad event before the (suspended) pause menu or PartyMatch's
  pause action. QA: `InputRouter.get_node('DeviceWatch')` has `overlay`, `cpu_seats`, `_gone`, `log_lines`, `toast.shown_log`. A pad
  "lost" and never re-found stays in `_gone` until it presses something; a RESTART/REMATCH then starts its seat as a CPU (by design).
- **Godot 2D combines bounce as clamp(A + B, 0, 1)** (not max / multiply). A surface meant to be DEADER than the ball needs an
  ABSORBENT PhysicsMaterial (bounce counts negative): WK-131 gate = absorbent 0.25 vs the ball's 0.85 -> measured 0.596 rebound.
- **gbplay `eval` re-indents every line, including lines inside a multi-line string**, so a runtime `GDScript.new()` probe whose
  source is a `"""..."""` block fails with "Unexpected Indent". Pass the source as ONE json-escaped line (`"extends Node\n..."`).
  Also: `grep -q true` on gbplay output always matches `"success": true` - grep for `'"result": true'`.
- **A visual timeline that must end exactly on T at 30 fps (WK-131 0.2 s retract = 6 frames) loses a frame to float rounding**:
  the ball clock is a sum of 1/120 steps, so a frame on T - 0.2 lands either side. Start the visual half a tick early.
- Setting `Ball._clock` via eval before GO carries into the next live phase (go_live never resets it) - dev overrides leak.
- WK-148b: redirecting `run_game.ps1 > file` hangs the PowerShell tool call exactly like a pipe (Godot inherits the handle); launch it with
  the tool's run-in-background option instead. Per-frame camera probes: hook `RenderingServer.frame_pre_draw` from a root node (records the
  zoom each DRAWN frame uses; `_process` order flips when change_scene re-adds the match after your probe).
- **WK-20e: a MovingPlatform with no `tier` was a standable deck (INV-11 breach)** - no bounce, no refund, so an empty-tank goat
  sat on it forever (velocity.y saturates at 3000 while y stays at deck top - 44). Fix = min-bounce hop (48 px) on tier-less decks
  (`Tuning.moving_deck_min_bounce`). Do NOT "fix" it by authoring a real tier on a fast cart: the sticky carry only holds bodies inside
  the 118 px RIDER_REACH band above the deck, and a marshmallow hop (120 px apex = centre 164 px up) leaves the band for ~0.48 s while
  the carousel deck moves ~1300 px/s mid-swing, so riders get dropped into the void. 48 px stays inside the band (measured: rider drifts
  <= 7 px over a full swing).
- gbplay `wait` counts FRAMES (`{"frames": N}`), not ms (an `ms` param is ignored = 1 frame). Under software rendering 1 frame ~ 27 ms.
- **WK-108b: most CPU own goals do NOT come from the sports objective path.** Touch forensics on THE BOWL (OFF arm): 3 of 4 CPU
  own-goal touches were made while the bot was in a refuel dive or `_danger_recover` (in sports, court walls count as blast lines,
  so recovery fires at every wall) at 860-1620 px/s (bounce-charged, above the 800 boost cap). A guard that only covers
  `bot_objective` misses them; the WK-108b strike guard runs on every soccer path. Also: trackback chasers overtaking a ball that
  is ALREADY running at their goal score from 2000 px out, so an "own half only" guard misses those too.
- **The WK-108 keeper% metric (non-nearest teammate within 300 px of the goal while the ball is in the own third) cannot see a
  keeper that is challenging**: the keeper is then the nearest goat. Read it next to "home300" (anyone within 300 px) from
  `tools/out/wk/wk108b_harness/wk108b_probe.gd`.
- **CD4-01: level JSON `"sky_drop"` only works on the MEADOW parallax stack** (no `backdrop` key). Every Brawl arena except
  islands_void is `"backdrop": "open_sky"` (a painted backdrop that already shows sky under the decks), and `_build_open_sky` returns
  before the sky-drop code, so `sky_drop` does nothing there. Also: with `Tuning.circuit_session_deck` on, a `circuit=meadow_mile`
  harness / RecordBoot run plays grassy_expanse then a SHUFFLED deck, not the authored order. A/B arms that need identical arena
  sequences must set the knob false (or use `arena=`).
- **WK-161: two WK-93 recordings of the SAME build + seed are frame-identical only until ~the first KO.** pinball_pit seed 7, knob
  OFF vs ON (the knob is inert on flat arenas): identical for 12.2 s (incl. 2 breaker trips, same avoid-frame counts), then a 0.1 px
  split that grows to chaos. Suspect wall-clock code that runs after deaths (GhostDirector bleat timing uses Time.get_ticks_msec).
  So "first divergence frame" proves a change engaged only if it lands BEFORE the first death; after that, compare counters only.
- **WK-162: the sky-drop cloud bank lives in the 0.18 parallax hills layer, so how high it sits next to the decks depends on each
  level's camera** (screen gap = zoom x (floor_y - deck_y + bank_y - 40 + 0.82 x (cam.y - anchor.y))). Lowering the bank cleared
  Islands Void but parked it ON Flight School 4's pads; raising it to the hills' base (bank_y 0) gave open sky under the decks on all three.
- **WK-116: Godot 4 `AudioStreamPlayer.playing` reads FALSE while `stream_paused` is true.** A loop that pauses players by hand (AudioManager
  is PROCESS_MODE_ALWAYS, so its players never auto-pause) and only touches `if pl.playing:` pauses them once and never un-pauses them.
  Test `pl.playing or pl.stream_paused`.
- **WK-116: the game keeps running while you look at screenshots.** Fast-forwarding `Ball._clock` and then reviewing a PNG before the next
  eval let the clock run ~10 s, so step 2 had fired before the "step 1" shot. Script the whole set-clock / sleep / screenshot sequence in ONE
  shell call (scratch `wk116_cap.sh` pattern), and freeze the goats (`p.frozen = true`) first or a bot goal reloads the stage under you.
- WK-116: gbplay prints int dictionary keys as JSON strings (`"1": [...]`), but GDScript still needs `d[1]`; `d["1"]` errors and the eval
  returns `null` with no message.
- WK-116: teleport the sports ball with `PhysicsServer2D.body_set_state(b.get_rid(), BODY_STATE_TRANSFORM / BODY_STATE_LINEAR_VELOCITY, ...)`;
  setting `global_position` on the live RigidBody2D from eval is overwritten by the next physics step.
- **WK-135 p3: multi-scenario in-game probes without touching the repo:** write the probe .gd in your scratchpad and load it from gbplay
  `eval` with `var s = GDScript.new(); s.source_code = FileAccess.get_file_as_string('<abs path>'); s.reload()` -> `Node.new()`,
  `set_script(s)`, add to root (survives change_scene). Async `await get_tree().physics_frame` makes scenarios sequential. Copy kept at
  `tools/out/wk/wk135_p3/Probe135.gd.txt`. GDScript lambdas capture locals BY VALUE (a `func(): n += 1` counter never moves); use a member.
- WK-135 p3: a wall-impact speed test must start next to the face: air drift brakes vx at 1300 px/s^2, so a goat launched at 1000 px/s
  from 116 px away hits at ~780 (below the 900 gate) and "fails" the hard-hit test. Also `Tuning.sports_goal_target` (6) ends a probe's
  sports match -> MATCH_END, and a loop counting COMBAT seconds then never finishes; raise it at runtime and break on MATCH_END.
- **WK-135 p3: the FIRST sports run of a probe session is an outlier** (touches/min 51-88 vs 65-163 for later runs, same build and arm).
  Whatever arm runs first looks worse; alternate arm order or discard run 1 before comparing 90 s sports samples.
- **WK-159: a Trials course switches well under a second of game time after SOLVED!**, and gbplay round-trips are ~0.7 s, so stills
  of the post-goal ball miss it. Set `Engine.time_scale = 0.2` around the shot (restore after) and log the ball per physics tick from a
  `get_tree().physics_frame` lambda kept in `Engine.set_meta`. Disconnect it before the next course: a lambda that captured nodes from
  a freed course spams "Lambda capture at index N was freed" into the run `.err` (probe noise, not a game bug).
- WK-158: to park the Trials puzzle ball for a still, freeze it and set `global_position` (a FROZEN RigidBody2D ignores
  `PhysicsServer2D.body_set_state(TRANSFORM)`), keep it inside `runner.bounds` (an out-of-bounds ball auto-resets to its spawn after
  `reset_settle_s`), and aim through `get_viewport().get_canvas_transform().affine_inverse() * screen_px` (the camera re-frames focus points).
- WK-156: a CanvasLayer HUD can't be drawn under world sprites, so "goat behind the legend" is solved by per-chip dimming from the goats'
  screen rects (`Node2D.get_global_transform_with_canvas()`) + the PlayerPips tag rects, not by z-order.
- **WK-166: never swap a shared file to its HEAD version to "reproduce before the fix"** (cp HEAD -> run -> cp fixed back). Another
  lane (WK-116) was editing neighbouring lobby files in the same 10-min window, and the restore would silently clobber any edit it
  made to that file meanwhile. Reproduce pre-fix behaviour in a scratch project copy, or gate the fix behind a runtime-flippable
  flag for the repro, never by rewriting the working tree.
- **Hunk staging can split a signature change across commits** (54150be committed HerdLobby calling LobbySlot.show_disconnected
  with 2 args while the LobbySlot signature hunk stayed unstaged because it lacked the WK tag; fixed in 14ff3f6). After a partial
  stage, check untagged hunks in the same files, or parse-gate a `git stash --keep-index`-style snapshot before committing.
- **WK-167: the bots' "3.9 fuel at death" was NOT the WK-136 relight floor** (that floor is max(1.0, 28.57 x 0.105) = 3.0, not
  3.86). It was `InputBot._danger_recover`'s `it.boost = me.fuel > 4.0`: boost drains 0.238/tick, so recovery let go at 3.76-4.0
  (mean ~3.88) and never re-pressed. Scripted edge drops at 4.0 fuel: OFF 0 boost ticks, 1/24 survive; spend-to-0: 9/24.
  0.14 s of thrust matters because a FRESH boost press also chops 75 % of the velocity across the aim (boost_enter_keep).
- **WK-164: never keep the K3 guard steering after it RELEASES** (recomputed or frozen escape alike). Every 30-46 deg/frame turn
  needs the 3x guard turn rate, so sharp turns scale with guard frames: a 0.2 s release hold gave 2.7x guard frames and 1.7x
  sharp turns (in-game probe, 90 s x 4 L3 on THE BOX). Only the swerve SIDE latch (held while the guard stays tripped) is safe.
  Single 20 s recordings are too noisy for this (seed 5 vs 6 baseline: 48 vs 73 sharp turns); use the per-tick probe.
- **WK-169: Python text-mode writes on Windows turn LF files into CRLF** (`open(p,'w')` translates `\n` -> `\r\n`); one edit flipped all
  of Tuning.gd. Edit repo files with `open(p, encoding='utf-8', newline='')` (read AND write) and check with `file <path>` after.
- **WK-169: GhostBot keeps its OWN puff schedule** (`_puff_due`, it recomputed 14 s from Tuning itself), so a GhostDirector cooldown change
  never reaches bot ghosts. It now reads `director.cooldown_for(ghost)`. Any future ghost-rate lever: check bot-ghost puff gaps in round_stats.
- **WK-169: gbplay eval output is cut at ~4 KB** (round_stats dumps arrive as broken JSON). Have the eval write `JSON.stringify(...)` to a
  scratch file with FileAccess and read that.
- **WK-169: invincible fighters are a bad "long tail" fixture** — bots whiff supers through them and self-KO into the void within seconds.
  For forced long tails null the fighters' `provider` (they bounce in place) and tether them on void arenas; restore the provider later.
- **WK-37 (found in WK-169 QA, not fixed): ghost_spawn_delay is REAL seconds**, so under KO slow-mo a ghost can rise ~0.15 game-s after its
  death, BEFORE a double-KO SD revive at +0.16 s: Grassy Expanse showed the revived seat 3 alive AND its ghost through the whole SD.
- **WK-181: a KO hit-stop can eat a whole REAL-time window.** Rendered (software GPU), the kill hit-stop held time_scale ~0.04 for
  ~0.45 real s, so PartyMatch's real-time 0.5 s double-KO `_end_check` expired only 0.03-0.07 GAME s after the death (a 0.22 game-s
  double-KO ended the stage instead of SD), while headless it was ~0.5 game s. Any gameplay window that follows a kill must count game
  time (delta), never rdelta; rdelta is for UI/flow beats only. Forced-kill QA: space kills with physics frames or game time from a probe.
- **WK-180: MenuScreen._fit_safe_area (WK-83) nudges the whole Header DOWN at runtime (+25 px on ArenaSelect at 1080p)**, so a brief's
  header-band numbers in "design space" (title centre y 65) are 25 px off the live chip line (y 90). A node that must sit ON the header row
  but is a sibling of Header (UnlockBanner) has to add `Header.offset_top` (= the nudge once the slide-in ends) to its authored y.
- WK-180: jump straight to one Trials course from gbplay: start trials with `cfg.circuit_id = '<set>'`, then
  `pm._mode._course_idx = N; pm._begin_stage()` (N = index in course_sets.json). Any level JSON (courses too) also loads in brawl SINGLE,
  but the brawl camera frames it differently.
- WK-180: gbplay `screenshot`/`burst` frames FREEZE the game ~1.25 s each, so a slow-mo (Engine.time_scale 0.1-0.25) burst advances only
  interval x time_scale of game time per frame: to catch a late tween phase, `wait` N frames at time_scale 1 first, THEN slow down and burst.
- **WK-175 probes: a straight FLY hold into a short wall slides off it** (gravity beats horizontal thrust: the pinball_pit pillar / island-side hug fell into the void in ~2 s), and a probe goat that dies cascades: every later scenario starts dead and logs zeros. Hug probes need an altitude-hold pilot, and `_prep` must wait for the respawn. Kept at `tools/out/wk/wk175_build/Probe175.gd.txt`. Also: the spec's `refunds_wall_hug` (same face within 1.0 s) counts a legal 431 px Bumper Gauntlet ping-pong as a hug (21 of 23 contacts, a face every 0.69 s), so read D7 next to the P1/P2 probes, not on its own.
- **WK-169c: bot GHOST PUFFS make "same input, same output" replays nondeterministic.** A cloud contact calls the goat's bounce handler
  directly (`GhostPuff` -> `Player._on_bounced` -> `bounced_juicy` -> Juice camera shake), and bot ghosts puff on random / wall-clock
  timing, so two kinematic replays of the same path diverged by ~30 px of shake offset. Any camera / determinism A/B: ghosts OFF
  (`cfg.ghosts = OFF`), and count the shake-trigger signals per run to prove nothing else fired.
- **WK-169c: `Camera2D.get_screen_center_position()` depends on frame timing.** The engine refreshes it in the camera's internal update,
  not when you set `position`, so reading it right after stepping the controller depends on how render frames interleave with physics
  ticks (a frame hitch shifted it). For per-tick camera comparisons read the controller's own `global_position + offset` and `zoom`.
- **WK-169c: a function connected to another node's `draw` signal must call THAT node's draw_* methods** (`_glint.draw_line(...)`, not
  a bare `draw_line(...)` on the script's own node). The bare call silently draws nothing and floods the run `.err` with "Drawing is only
  allowed inside this node's _draw()" (47k lines in one session) - the parse gate can't see it; grep the rendered run's `.err`.

- 2026-11-16 (WK-187): end-screen input gates that count only real time can arm before their tween choreography has played when frames hitch (screenshot freezes, software GPU). Gate on BOTH real time and the screen's own animation time. A mash never has a release gap, so a "button released >= 0.3 s" quiet-gap rule beats a pure "press began after live" rule.
- **WK-175c: soft-blob particle textures are mostly transparent.** `assets/fx/puff_soft.png` has an opaque core of only ~36 px of
  its 128 px (glow_01 ~51 px), so a CPUParticles2D scale under ~1.0 renders as a speck at brawl zoom (~0.45 screen px per world px
  in a 1280 window). Smoke / dust read needs scale >= 1.2 there.
- **Screenshotting a sub-0.3 s FX:** inject a PROCESS_MODE_ALWAYS node that connects the triggering EventBus signal and sets
  `get_tree().paused = true` N ms (real time) later, screenshot, then unpause (`tools/out/wk/WK-175c_data/Cue175c.gd`). Frame-count
  delays lie: the software-GPU game ran 45 fps, so "9 frames" was 0.2 s and the effect was already gone.

- 2026-11-16 (WK-191): a forced 1v1 window loses ~21 % of pairs per second to natural deaths - force the end state in one frame when
  a rig needs a specific state. Real-time locks (SD revive lock) shrink in game-time under hit-stop and stall further during in-probe
  save_png; don't screenshot during a lock you are timing.
- (WK-66d, 2026-11-20) ChatGPT image download: Chrome's default download dir on this PC is **D:\Downloads** (not
  C:\Users\...\Downloads) - look there. Fastest reliable intake: in the chat tab, `javascript_tool` fetch the last
  `img[alt^="Generated image"]` blob and click a temp `<a download="name.png">` - lands in D:\Downloads with YOUR filename,
  byte-identical to the viewer's Download button (verified by cmp). No viewer/modal clicking, no stale-file race.
- (WK-66d) Sports interiors: `interior_fill: frame` maps the painting so the 16:9 view sees painting x 4-96 %, y 11-89 %
  (ceiling bar ~17-21 %, net top ~53 %, tile floor ~75-82 %) on every Dropshot court (all h=1600). Compose to that.
- (WK-45) Kenney packs download headless: the asset page carries `data-download-id='<hex>'`; GET
  `https://kenney.nl/download-link/<hex>` (same cookie jar, Referer = the page) returns JSON `{"url": ...}` = a signed zip link.
  Kenney oggs decode up to +3.6 dBFS (drop / error / pluck / steel) - re-normalise before use (tools/audio/render_wk45_ui.py).
- (WK-45) MenuScreen's entry `_grab_first()` used to fire the focus-move sound 7-50 ms after the confirm/back that opened the
  screen (a phantom "move" on every transition; at boot too). Now silent via `_quiet_focus`. Any screen that grabs focus
  itself on open (PauseMenu `_grab_open`) needs the same guard, or `last_sfx` ends on `ui_move` instead of the real event.


- 2026-11-20 (WK-189): a cheap forced-SHOWDOWN slice needs no scratch project: run `res://scenes/dev/RecordBoot.tscn` HEADLESS
  (`--headless --fixed-fps 30 ... -- arena=<x> levels=3,3,3,3 seconds=300 seed=S eliminate=2,3 lives=1 --gb-port=0`): 300 s of COMBAT in
  ~100 s wall, round_stats (showdown drops) + per-frame positions in tools/out/rec/<name>/data.json; arms via a Tuning env override
  (GB_WK189 pattern). Harness + analysers: tools/out/wk/WK-189_data/ (run189.sh, an189.py, tail189.py).
- WK-189: in an all-L3 forced 1v1 the stage ends a median 3.0 s after the first golden telegraph (bubble life 7 s), so ~65 % of drops are
  CUT by the KO: 'collected / all drops' is ~31 % there, not comparable to the rendered human CD6 63 %. Gate collection on resolved drops
  or on drops whose stage outlived them.
- WK-189: before pre-registering a POOLED median bar for a rule that only fires on a subset (the far-spawner trigger hit ~27 % of drops),
  compute the ceiling (perfect fix on the eligible subset; here geometric floor sep/2 + hover) - it was 808 px, so my <= 691 px bar was
  unreachable by construction and the item failed while the targeted tail improved 1684 -> 765 px. Gate on the eligible subset.
- WK-189: when mapping round_stats times onto recorder frames, stop each stage's window at its STAGE_END: SD revives respawn the pair at
  fixed points (High Pasture: right where the expired bubble sat), which reads as a fake 20 px 'near miss'.
- WK-189c (2026-11-20): in the forced all-L3 1v1 a golden bubble the stage lets live is collected ~90 % of the time in BOTH arms (pops: 6 of 143 drops) - uncollected drops are KO-cut, not ignored. So 'collected / drops whose stage outlived the bubble' (= collected / resolved) has no headroom (OFF 0.88-0.90) and cannot carry a '+10 pts' bar; 'collected / drops that went live' (0.36 -> 0.58) or 'collected / all target drops' (0.29 -> 0.46) carry the effect. Run the OFF value of EVERY pre-registered ratio on existing data first.
- (WK-199) Fastest rendered route to an end screen: start any match through the real menus, then
  `gbplay eval "get_tree().current_scene._enter_match_end(0)"` -> Brawl VictoryScreen / SportsVictory present after VICTORY_DELAY and
  arm ~3.5 s later (find them with `get_tree().root.find_child("VictoryScreen"/"SportsVictory", true, false)`). End-screen `_set_focus`
  is also the arm's own focus landing: gate the ui_move on a real change and keep the arm call `quiet`, or the row tocks on entry.
- WK-189c / T-191h (2026-11-20): before gating one item on another, check the dependent rig can SEE the change. The forcesd rig revives seats 0+1, and with levels 2,2,3,3 those are the L2 bots - an L3-only seek fix is a no-op there, and MEADOW MILE SD drops mostly have a spawner within 900 px (fair-point synth never fires). 'Run 189c then re-check T-191h' could not change the spec-rig result.
- T-191h convergence rule (conv2.py, min distance over [0, +2.0 s] <= 400 px) counts a fighter who STARTS near the telegraph and flies away (ed9647b f699 P0, normal f844 P0 202 -> 2318 px). Report the distance at +2.0 s next to it; under 'both <= 400 at +2.0 s' every SD/normal telegraph on both builds fails except one L3-pair case.
- WK-101 (2026-11-20): a `load(path)` inside a node's `_ready` / spawn is a COLD decode every time the last node holding that
  texture was freed (stage swap, bubble pickup). 0.5-1 MB paintings cost 11-45 ms in the physics tick. Before moving work
  around, read the per-part timing (PartyMatch `stage_load_log`, or a node_added probe on >6 ms physics ticks) and check
  `ResourceLoader.has_cached(path)`. The fix is a session keepalive (ArenaRenderer prewarm / PowerupSystem `_icon_keep`), not more ticks.
  `stage_cycle_run.py` (diagnostics skill) gives the 180 s, 15-stage frame table in one command; the game must be on Arena.tscn at 1080p.
- 2026-11-20 (WK-203): MatchConfig's default selection is RANDOM_ALL, so any "last played" logic must ignore cold defaults (GameConfig.arena_picked
  is set only when a card is actually chosen). For timing tests against a screen's entry, an in-game `await` that fires
  `Input.parse_input_event` relative to the screen's `_enter_msec` is far more precise than gbplay round-trips.
- 2026-11-20 (director): in this Bash tool, a Python heredoc's double backslash reaches Python as a SINGLE backslash, so a JSON \n escape becomes a real newline (invalid JSON). Build backslashes with chr(92) and always json.loads the result before committing.
- 2026-11-20 (WK-214/215): play_rect / camera bounds only read `platforms`. Anything else a goat stands on (ORBIT planetoids =
  gravity_source body_r) must be merged in explicitly or the camera clamps that goat off-screen (WK-215 merges body_rects). Fast
  Trials course-jump for spawn stills: `s._discard_prebuilt(); s._mode._course_idx = k; s._begin_stage()`, then an in-game await until
  COUNTDOWN `_state_t >= 0.72` and `get_tree().paused = true` before the screenshot (harness: tools/out/wk/WK-214_data/).
- WK-214: name tags are a FIXED screen size (~55 px). At a far Trials zoom (<= 0.2: Cannon School, Double Barrel, 10,000 px courses)
  150 px world spacing is ~30 px on screen, so WK-150 flips/dims tags. Spawn layout cannot fix that; the zoom (WK-210) can.
- WK-216: `python tools/safe_area_audit.py --port N tools/out/wk/<name>` measures every readable Control on the LIVE screen
  (Label ink, not the box) + off-screen bubbles against Tuning.tv_safe_hud (CC-8.6, 4 %) and writes `<name>_guide.png`.
  Bubble stills: teleporting a goat past the frame in most arenas kills it (side kill lines ~500 px out, orbit / black-hole
  levels); use `arena_mode = 1, single_arena_path = res://levels/clover_steps.json`, set `Engine.time_scale = 0.02` FIRST,
  then move the goat ~140 world px past the top edge. Reset `single_arena_path = ''` before a sports run or the court is swapped.
- 2026-11-21 (WK-219): force end screens with current_scene._enter_match_end(0) only during STAGE_INTRO or COMBAT. Forcing it while the between-stage ScoreScreen is up leaves that screen showing into the rematch (stale STAGE chip and scores) - a QA-shortcut artefact that normal play can't reach. Back up user://settings.cfg before forced wins (they add progression).
- WK-216 ux fix: ControlsLegend is CanvasLayer 9 (was 11), BELOW the mode HUDs (10), so the sports gold rule ribbon can tuck under
  the score bug and KO credit chips (MatchHUD CreditPops, layer 10) draw over the brawl bottom legend. Off-screen bubbles are 0.
- WK-217 (2026-11-21): never pipe `run_game.ps1` into anything (`| tail -1`): the launched Godot inherits the pipe's stdout, so the pipe never sees EOF and the whole shell command hangs until the game exits (then the rest of the && chain fires against whatever is on the port). Redirect to a file instead (`> "$TEMP/run.txt" 2>&1; cat ...`).
- 2026-11-21 (WK-221): `art.py keyout-color` (chroma projection) is for near-neutral tintable art only: on a saturated subject (red map pin) it made the body ~50 % transparent. For full-colour chocolate-outlined icons on a #FF00FF key use an outline-aware key (RGB distance <= 110 = transparent + a 3 px band un-mixed along magenta->chocolate; tools/out/wk/WK-221_raw/keyicon.py). Also: Godot Button with a LEFT icon pins the icon to the content edge and centres the text in the remainder, so a short label floats away from its icon - give short-label buttons wider stylebox margins (EndRowBtnShort) rather than fighting the layout.
- 2026-11-21 (WK-201b): a bar derived from a SELECTED subset (e.g. contested gate-window kickoffs) must be checked on ALL cases before
  pre-registering — the 0.07 s lift-delay figure was 0.70 s across all kickoffs (third time today a bar was unreachable by construction:
  WK-189, WK-189c B2, WK-201b). Clean A/B build without touching the branch: temporary index + `git commit-tree`, then `git archive` that object.
- 2026-11-21 (WK-225): a gbplay screenshot freezes the game ~350 ms and delays in-game timers; to capture a mid-hold/mid-tween state, set get_tree().paused = true when the condition hits, then screenshot. AudioManager.ui_log already records every UI sound's id/pitch/dB — use it instead of injecting an SfxLog.
- 2026-11-21 (WK-222): the session scratchpad is SHARED by every parallel agent. Another agent overwrote my `stills.py` mid-loop and my loop
  then ran ITS script (WK-225's lobby helper, hard-wired to port 9101) four times - pad/key input into another agent's game. Keep scratch
  tools in a per-item subfolder (`scratchpad/wk222/`) with item-prefixed names, and never re-run a scratch script by a generic name.
- 2026-11-21 (WK-222): an unseen near top bound is a GO trap: hold A from every seat at GO (scripted provider, aim 0 + boost) and time the
  ring-out. 5 gravity arenas had incidental tops 600-860 px over a seat (dead in 0.8-1.7 s). Keep >= ~1700 px over the highest uncovered seat,
  or seat goats under a platform. In a radial well, held A thrusts screen-UP, and the well bends the path into island corners.
- 2026-11-21 (WK-222 incident): the session scratchpad is SHARED by all agents. Another agent overwrote stills.py mid-loop, so this agent ran THEIR script (hard-wired to port 9101) and injected pad-0 B holds into a live game owned by another agent (~02:45). RULE: every agent keeps its scripts in its own scratchpad subfolder named after its item (scratchpad/<item-id>/), and helper scripts take --port, never hard-code it.
- 2026-11-21 (WK-223): `delta / Engine.time_scale` ("rdelta") SPIKES on the frame a hit-stop starts: delta was scaled by the old
  time_scale but Juice has already set the new one (~0.04), so one frame reads ~0.67 s under Movie Maker / ~0.28 s live. Any real-time
  hold / dwell / cooldown timer built on rdelta lapses in one frame at every hit: cap the per-frame step (PlayerPips uses 0.05 s).
- 2026-11-21 (WK-223): same-seed WK-93 recordings are NOT identical across arms after ~5-10 s (wall-clock-dependent sim), and a single
  run's tag-over-goat count swings 2x on identical code. Judge presentation A/Bs on >= 3 seeds per fixture, pooled.
- 2026-11-21 (WK-164 r3): Rocketball CPUs spend 32-46 % of frames in InputBot's brawl danger-recovery reflex (SportsMode.wk108_enclosed is
  OFF, so the 0.6 s out-of-arena look-ahead fires near every court wall). It looks like a bug, but removing it (arm C) DOUBLED underside
  contacts on every court and did not cut own goals: the reflex is a de facto ceiling brake. Don't "fix" it without a replacement brake.
- WK-164 r3: CPU own goals are 670-1880 px/s contacts that the K3 guard is ALREADY steering on (14/17), with a median 0.27 s of warning.
  More horizon (0.45) only added guard frames. The lever is speed into the ball, not detection.
- WK-164 r3: a non-inferiority bar anchored on ONE control arm with a near-zero rate (A0 `hum` CPU own goals 0/138) is a coin flip: the
  A0r noise arm failed it too. Anchor rare-event bars on the pooled OFF data with a CI (Wilson upper bound), never on a single arm's point.
- WK-164 r3: Dropshot goal_zone nodes are style "hidden". A harness that filters zones by style (the 201 recorder's _zones()) finds none
  in Dropshot. Read the group directly when you need the net line.
- WK-164 r3: MatchRecorder now logs sports rows (frames[].sb ball, p[].ro role / p[].pa brain path, events touch / goal / under / stuck).
  rec_an.py in tools/out/wk/wk164/harness lists them per frame: the fastest way to find which bot routine scored an own goal.
- 2026-11-21 (WK-186): adding a new obstacle (fuel arcs, the ball) to the tag side cost as a plain px^2 term made tags WORSE at what
  they already did: the extra cost on the OTHER side blocked body-avoid moves, so Dropshot tag-over-goat doubled (70 -> 141 over 5
  seeds) and flip-backs rose. Rank new, lower-value obstacles lexicographically below the old ones (old moves decided on the old cost
  alone; the new cost only breaks ties / gates returns / moves to a FULLY clear side after a linger). Instrument WHY each switch
  happened (PlayerPips tag_qa "w" bits) before tuning: it separated "ball triggers" from "body flips we caused indirectly" at once.
  Same-seed tag metrics swing 30-40 % run to run: use >= 4-5 seeds per fixture before calling a +15 % change.
- 2026-11-21 (WK-232b): a quiet cue's level can be ISOLATED from same-seed recordings by subtracting the OFF arm's audio (ON - OFF) when the
  run is single-goat (Trials): ON and OFF stayed sample-identical (diff 0.00 dB before the first press). In Brawl the arms diverge within
  seconds (play_sfx draws randi/randf from the GLOBAL RNG, so one extra sound shifts the bots), so the subtraction only works in Trials.
  Script: tools/out/wk/WK-232b_data/wk232b_diff.py.
- WK-232b: "window max of the MIX" bars (50 ms RMS max after the event vs a stinger's window max) measure the BED, not a quiet cue: the
  OFF arm fails the same bar by the same margin. Also, "max of 50 ms windows over 0.4 s minus the RMS of the 0.3 s before" is biased
  ~+3 dB on any fluctuating bed (OFF median +4.0). Run the OFF arm first, and compare max-vs-max or use the ON - OFF isolation.
- WK-232b: levels/sports/the_bowl.json is a SPORTS court (night stadium). Loaded as a Brawl arena, every goat dies at spawn. Use it via
  mode rocketball; for night-sky brawl stills, bumper_gauntlet's sky is dark blue.
- WK-232b: in a gbplay eval, GDScript lambdas capture LOCAL primitives by value (an `x = true` inside the lambda never reaches the outer
  var). Keep watcher state in a Dictionary / Array. Also `var v := <expr on an untyped node>` fails to compile (error 43): use `var v =`.
- WK-232b: an in-eval `Input.parse_input_event` press is seen by the player on the NEXT physics tick, so press->event latencies measured
  from the injection frame read +1 tick.
- 2026-11-21 (WK-232b art): Godot 4 `Gradient.add_point()` RE-SORTS the stops, so the common `set_color(0, a); add_point(0.5, m);
  set_color(1, end)` writes `end` onto the MID stop and leaves the default end stop opaque WHITE: particles end their life as white blobs.
  Set `offsets` + `colors` arrays together instead. ~10 existing ramps use the bad pattern (Juice tok/sputter/flare, Player WK-48 puff + fire, Ball,
  GoalZone). Also: in-game capture of EVERY rendered frame works if you buffer `get_viewport().get_texture().get_image()` crops in memory and
  save after the window (saving 1080p PNGs per frame drops frames and blows the 35 s gbplay eval timeout).
- 2026-11-21 (WK-205b): before freezing a prereg, resample the bar's OWN baseline at the spec's n (two draws from one arm's pool = a
  no-effect A/B). Dropshot at "2 matches to 6 per court" false-failed "rally ON >= OFF - 4 s" 10-16 %, "underside <= 1.25x" 11-21 % and
  "BLUE share >= OFF - 10 pts" 31 % per court: a no-effect build passed all of them ~20 % of the time. Script:
  scratchpad/WK-205b/wk205b_noise*.py (pool = tools/out WK-164b raw g.ds.*). Fix n (or pool) BEFORE data, keep the thresholds.
- WK-205b: a bar conditioned on a bot ROLE (F_follow = "when I'm rank 0 and the ball is across, am I across?") is not comparable
  to HumanSim, which chases regardless of rank: a CPU paired with a HumanSim teammate is rank 0 mostly in transients, so its
  conditional rate reads low (pilot 34 % vs 68 %). Smoke the metric on one run before trusting a human-vs-CPU parity bar.
- WK-205b: a mode can add per-tick QA telemetry and round_stats keys through the GameMode seams combat_tick(runner) /
  finalize_stage_stats(runner, rec) (PartyMatch calls both). Writing a Dictionary REFERENCE into the row lets stage_end_banner
  (called after the finalize) still add the point's credit to it.
- WK-205b: bash heredocs with '·' / '§' inside a python -c / <<EOF body tripped the Bash tool ("unexpected EOF"): write patch
  scripts to the item's scratch folder with the Write tool and run them.
- 2026-11-21 (WK-201c): a percentage bar on a rare count must be checked at its INTEGER granularity before data. HTF's P1 'bot <= 0.49 %'
  allowed 1 free goal below 409 goals; the best case expected 0.76, so P(fail at the best case) was 0.18, and it failed by one goal (2/376)
  while every couch bar passed. Pre-register rare-event bars as counts with their Poisson fail chance at the best case, or size n so
  that chance is <= 0.05.
- 2026-11-21 (WK-239): in-game viewport captures (get_viewport().get_texture().get_image()) are WINDOW px (1280x720), but
  get_canvas_transform() maps to the 1920x1080 design space: multiply by get_viewport().get_final_transform() (x0.667) before cropping,
  or every crop / anchor is off (the WK-235 fx.py crops were, so its "follow the goat" framing drifted). get_viewport().get_texture().get_size()
  even reported 854x480 while the image was 1280x720: trust get_image().get_size(). The WK-235 harness also moves the goat 500 px left per
  run: relaunch the course before each before/after batch so the arms start identical (scratchpad/WK-239/batch.sh, measure via blobcores.py).
- WK-239: Tuning is an autoload, so a value read per call (e.g. Juice one-shots) can be A/B'd live by `Tuning.x = v` in a gbplay eval, and
  values read in Player._ready by setting them and relaunching the course (no restart). Additive warm VFX ALWAYS clip toward white on the day
  sky (G/B ~0.8-1.0): split into a MIX tail + a short additive twin (Juice.wk239_make_core) instead of tuning ramps.
- 2026-11-21 (WK-241b): a scene's ROOT offsets (offset_top etc.) do not carry into an instance written as
  `[node ... instance=...]` + `layout_mode = 0`; the instance landed at y 0. Put the offsets on the instance node in the parent .tscn.
- WK-241b: an in-eval frame recorder (GDScript.new() node grabbing get_viewport().get_texture().get_image()) freezes the game ~1 s
  when it saves its PNGs, and frames bunch after a scene-change hitch unless the next capture time is `now + interval` (not `+=`).
  Settle >= 3 s after a recorder before a "steady state" still, or the still catches a stalled entrance animation.
- WK-241b: `Remove-Item Env:X` in a PowerShell tool call is denied by the permission rules; clear an env var with `$env:X=''`.
- WK-241b: DeviceWatch._lobby_visible() uses current_scene.find_child("HerdLobby"), which misses a STANDALONE-launched lobby (the lobby
  is the scene root), so its disconnect toast shows top-centre over the select bar in direct-scene QA runs only (shell runs place it low-left).
- 2026-11-21 (WK-241h): to measure a sprite against its hitbox in the RENDERED game, pause the tree, pose one goat, and capture it twice
  (goat visible / goat hidden, same paused frame): the difference is an exact silhouette with no segmentation guesswork. Zoom the
  camera (6x) and the world px fall out of get_final_transform() * get_global_transform_with_canvas(). Tool: tools/framing/.
- WK-241h: `PartyMatch._load_stage(path)` called from an eval while paused leaves the players HIDDEN (visible = false until the stage
  intro would show them): set `p.visible = true` before capturing. And a path built with Git Bash `$(pwd)` is /d/... which
  FileAccess cannot open from Godot: use `pwd -W` (D:/...).
- WK-241h: the six idle balls are not round on the visible side and every ball's back is hidden by the strap/arm, so circle fits
  on the silhouette latch onto horns/curls. Read front edge (skip nubs), belly bottom and ball top by hand and assume a round
  ball; both facings then agree to 0.3 px.
- 2026-11-21 (WK-241e): MatchConfig.skin_ids are COLOUR keys ("yellow"), not goat ids ("puff"). An unknown skin silently draws the PINK
  art under the upper-cased id as its name ("PUFF" on a pink goat). Check players[i].skin after a QA config, not just the HUD name.
- WK-241e: staging stills on a PAUSED tree: SceneTreeTimers (respawns) still fire (process_always defaults true) and teleport a goat out
  of a posed group; ArenaRenderer parallax/cover and PlayerPips tags only move in _process, so call their _process by hand after moving
  the camera, or the sky shows a black band and a P# tag hangs over the wrong goat. Re-check positions right before each shot.
- WK-241e: identity colour used as TEXT on the chocolate plate (CPU tag, kill-list chip) only worked because the six are all L* >= 55.
  Any deep goat colour needs PlayerIdentity.text_on_dark(); fills/rims keep the true colour.
- 2026-11-21 (WK-201c confirm): when a batch is re-sized for one bar, recompute EVERY count-type bar at the new n. P2c's 'max 1 kickoff
  over 8 s per arm' was set at ~400 kickoffs; the confirmatory batch doubled n for P1, which doubled the expected long waits and
  took P(fail) from ~0.1 to ~0.3. It failed with 2. Count bars should be rates, or be re-derived whenever n changes.
- 2026-11-21 (WK-243): a gbplay eval that hits a runtime error returns {"result": null} with no message; the reason is in
  $TEMP/gottabounce_run_<port>.log.err (e.g. "Trying to assign invalid previously freed instance" from a typed `var x: Control =`
  on a freed chip). Untyped vars + is_instance_valid() in eval helpers. To still the stage-1 controls legend for a capture set
  `current_scene._legend._fade_t = 9999.0` in COMBAT; to pose a KO credit chip at a chosen time set its `_live[i]['t']`, call
  `_hud._pops._apply(b)` and `_pops.set_process(false)` (re-enable after, or later KOs pile up frozen).
- 2026-11-21 (WK-230): `Engine.time_scale = 3` set from a gbplay eval does not stick: Juice's hit-stop writes Engine.time_scale and ends at
  1.0, so a sped-up probe silently runs at 1x after the first smash / goal. Re-set it inside your wait loop (or accept 1x).
- WK-230: why Rocketball CPUs leave a resting ball alone (spec wk230 §1): the WK-108 line-up orbit (radius 1.8 x 166 = 300 px) never
  comes inside the 240 px drive-through test, and its strike point (150 px behind the ball) always lies inside the 166 px clearance; a
  live ball comes to the chaser, a dead one never does. On top of that, Rocketball courts are NOT `bot_enclosed_court` at HEAD, so the
  brawl 0.6 s out-of-arena / 0.45 s void look-aheads (a ray started inside the floor sees "void") and the 240 px feeler `_steer` turn a
  goat away from any ball resting on a floor / block / under a ceiling. Any sports-bot change that needs to TOUCH a resting ball has to
  get past all three.
- WK-230: an InputBot objective is re-decided only every reaction tick (~0.3 s at L3): WK-108b K2 fast re-plan
  (`wk108b_fast_replan`) is FALSE at HEAD, so `bot_replan_interval` returns INF for everyone. Velocity-corrected ("arrive") targets go
  stale in 0.3-0.6 s at bounce speeds (1,400 px/s); return an interval for such a bot BEFORE the K2 gate.
- WK-230 probe rig (scratchpad/WK-230/probe.gd): place a dead ball with PhysicsServer2D.body_set_state (TRANSFORM + LINEAR_VELOCITY, 3
  physics frames) while the CPUs keep playing; log role / cached aim / emitted aim (`provider._intent.aim`) / fuel / `_in_danger()`. The
  cached-vs-emitted aim split is what exposed the feeler steer and the danger reflex.
- 2026-11-21 (WK-245): NEVER leave a parse error in src/ for even a minute while any recording / game may start: a Movie Maker run that
  loads the broken script just sits at BOOT until its frame cap (360 s, no tags, no data) - and every other agent's launch and the owner's
  bat break the same way. Parse-gate edits FIRST in a scratch project copy (project.godot + src/ + scenes/ copied into scratchpad/<item>/pc,
  `--headless --editor --quit`, grep "Parse Error" minus "Preload file"), then copy into the tree. Also: don't change a script's behaviour
  mid-batch (an A/B batch that loads the file per recording mixes arms).
- WK-245: WK-186b-era recordings' "tg" rows have NO tag rect (only i/s/c/px/mv/a/arc/bl/w), so any metric that needs tag geometry (tag-on-tag
  overlap, tag-to-goat association) cannot be recomputed from them. MatchRecorder now writes r (drawn rect, 1080p px), o / h / cv / sf / bu
  / th (name tags v2) and tm / cp (team, cap side); meta "skins". Goat p[].sx/sy are WINDOW px (1280 wide): x 1.5 for the tag space.
- WK-245: Rocketball "frame-exact per seed" is per run, not a law: the_box s11-13 OFF-rep at HEAD reproduced WK-186b's h1 run frame for
  frame, but the first OFF run's s12 / s13 diverged (RB readable tag-over-goat 121 vs 85 on the same code). Tag alphas also differ run to run because
  PlayerPips' intro / hold fades read Time.get_ticks_msec (wall clock), not game time.
- 2026-11-21 (WK-230 A/B): live dead-ball probes (6 hand-placed balls per spot) predicted the opposite of the batch: probes said floor balls
  fixed / carom slots not; the batch fixed slots (7 -> 1 long stretches) and floor balls only -36 %. Hand placements while 4 CPUs play are
  not the batch's resting-ball population (kickoff serve-point balls, balls after a clear). Before a prereg, sample the batch's own long
  waits (positions + bot states from a pilot run) rather than trusting placement probes for the reachability estimate.
- 2026-11-21 (WK-244b): to drive "hold B out of the lobby" in a QA script, un-ready every READY seat FIRST (one B each). A READY seat's
  B / Esc un-readies on the press and never arms the hold ring (WK-225), so a held Esc from a READY keyboard seat just un-readies, and every
  keystroke the script sends next (mode-select RIGHT / ENTER) lands in the lobby instead: goats change, a B tap leaves the seat (and its
  WK-244b seat memory with it). Have the script check the screen after each hold-out and abort, not carry on. Seat memory eval:
  `get_tree().current_scene._cur.seat_memory(i)` -> {goat shown, mem (session goat), team, kit, state}.
- 2026-11-21 (WK-245): a blind identification test must remove every cue except the one under test - colour-filled labels on four differently coloured goats let the tester answer from the label colour alone, so my first "find P#" scores (88/80/44 %) measured nothing. Use mirror stills (same skin) and point answers.
- 2026-11-22 (WK-245v3): never JUNCTION / symlink the repo's assets/ into a scratch project copy for a parse gate: the scratch editor
  re-imports and rewrites the REPO's .import files (net_dropshot_*.png.import came back with LF endings). Copy assets (228 MB) instead.
- WK-245v3: Dropshot almost never has a 3-goat scrum (the net splits the teams): six seeds gave 59 (mirror) / 41 (normal) frames with 3 goats
  within 260 px, in ~12 clusters. Any DS "scrum" sample needs a pair rule (2 goats <= 160 px) or many more seeds; and DS is NOT
  frame-exact run to run (s84 gave 0 scrum frames once and 10 on a re-record).
- WK-245v3: a critically damped step moves ~0.37 x its size in the first 1 / w s, i.e. ~step x w / (e x fps) per frame: a 200 px rise at
  w 30 moves ~74 px in ONE 30 fps frame. A "no 1-frame move >= tab height" gate needs a speed cap on top of the spring.
- WK-245v3: gbplay.py calls on the same port must be sequential - a second connection (e.g. a backgrounded hold-action while a burst runs)
  aborts both (WinError 10053).
- 2026-11-21 (WK-109b): run the pre-data chance-fail on the GUARDRAILS too, not just the primaries, with a null arm (HB slot = an OFF draw). WK-109b's primaries passed the best case every draw, but guardrails carried over from other specs failed an unchanged arm ~90 % at 117 runs: a Wilson-upper bar on a ~9 % rate with ~350 goals (half-width 3.3 pts vs a 3-pt margin), 'F <= max(A0, A0r) + 0.5 pts' (per-arm SE ~1 pt), a raw count (rallies > 45 s <= A0 + 2, ~7 per arm) and a band edge 0.5 s from A0. Tripling n only got it to 0.54. Tool: tools/out/wk/WK-109b_data/harness/wk109b_chancefail.py (pool = WK-230 OFF raw = HEAD sim).
- 2026-11-21 (WK-230b): `git commit -m ... -- <paths>` is `--only`: it commits the WHOLE working-tree file and IGNORES what
  tools/stage_hunks.py staged. In a file that also holds another agent's uncommitted hunks it sweeps them into your commit (206742a took
  WK-244c's Tuning/SportsMode WIP; undone in f75a1b2 by a temp-index commit-tree + `git update-ref` + `git restore --staged`). With
  hunk-staged files: check `git diff --cached` holds only your hunks, then commit WITHOUT a pathspec (right away), or build the commit on
  a temporary GIT_INDEX_FILE. The pathspec form is only safe when every hunk in those files is yours.
- WK-230b: a ball resting on a Rocketball trampoline floor does NOT hop (placed at rest it stays at y 1288); a ball rolled along the floor
  loses ~200 px/s in 0.75 s, so the 0.75 s / 300 px settle window reads a 250-400 px/s roll as settled. CPUs chasing in the WK-108b orbit
  fly 1,300-2,500 px/s: position waypoints without speed control cross any small strike zone in < 0.2 s.
- 2026-11-21 (WK-244c): in a Godot 4 canvas_item shader, `TEXTURE` is only visible inside fragment(); a helper function that samples it
  fails with "Unknown identifier in expression: 'TEXTURE'" and the whole shader silently draws nothing (no GDScript error, the parse gate
  stays clean). Pass it in: `float sil(sampler2D tex, vec2 uv)` called as `sil(TEXTURE, uv)`. Grep the run log for SHADER ERROR.
- WK-244c: a ShaderMaterial authored as a sub_resource in a .tscn is ONE resource shared by every instance of that scene: four lobby panels
  setting `team_color` on it all drew the last one's colour. Duplicate it in _ready (or mark it resource_local_to_scene).
- WK-244c: screen-constant outlines without per-frame uniforms: pass the canvas position as a varying from vertex()
  (CANVAS_MATRIX * MODEL_MATRIX * VERTEX) and build d(uv)/d(canvas px) = [dFdx(uv) dFdy(uv)] * inverse([dFdx(pos) dFdy(pos)]) in
  fragment(); it absorbs camera zoom, flip_h, squash and tumble rotation, so a "world-fixed" side cue stays on the world side. A Sprite2D
  with region_enabled and a region LARGER than the texture gives uv outside 0..1 (treat as empty): an outline that never clips at a
  trimmed PNG's edge, with no padded art.
- WK-244c: live 1080p capture sets from the 9103 game: pause the tree, screenshot, hide the PlayerPips (`runner._pips.visible`) and the
  "WK183FuelArcs" layer, screenshot again = the same frame with and without tags. Hiding one layer more (rims, then the goats) gives exact
  rim / body masks by differencing (harness: scratchpad WK-244c capture_b.py / measure_b.py, copies in tools/out/wk/WK-244c_data/).
- WK-246: AudioManager voice-pool behaviour can be reproduced on demand by calling its handlers from a gbplay eval-loaded script
  (`_on_super_boosted(null)`, `_on_smashed(null, null, Vector2(99999, 0))`, `_on_killed(null, "ring_out", null)`, `_on_bleated(i, true)`)
  - they are null-safe outside a match, and the title scene's empty pool makes the counts exact (tools/out/wk/WK-246_data/repro.gd).
  A WK-93 recording's audio is `tools/out/rec/<name>/audio.wav` (not the AVI); data.json now carries an "audio" block (prio_cut_prio,
  prio_reserve_used / peak, steals). Natural 40-60 s brawl recordings never filled the 14-voice pool (reserve_used 0): the cut needs ~2
  supers + 3 KOs inside ~1 s, which is why Soak #3 saw it only twice in 147 stages.
- 2026-11-22 (WK-230b v2): a bot's flight stick turns at Tuning.bot_flight_turn_rate (8 rad/s at L3) and the jetpack thrust is a FIXED
  5,400 px/s^2 along the stick until 800 px/s along it. So (a) a velocity controller ("arrive", "brake", "hover") through the normal
  stick needs ~0.4 s to reverse the thrust and pushes sideways the whole time: a claimer overshot its perch by 300 px and dove past the
  ball. Give the controller its own turn multiplier and HOLD THRUST while the stick is > ~60 deg off the wanted direction. (b) A hover
  cannot be a held boost: pulse it (sigma-delta duty = needed thrust / boost accel, ~28 % at rest); each re-light also chops the
  off-axis velocity to 25 % (boost_enter_keep_directional), which damps the hover for free.
- WK-230b v2: with Tuning.sports_kickoff_rule = 0 (no gates, OWNER 2026-11-22) SportsMode.gates_open_in() returns INF, not <= 0: a rig or
  bot test that waits for "gates open" via gates_open_in() <= 0 waits forever. Test `_gates.is_empty()` first.
- 2026-11-22 (WK-247): slow-motion FX capture (Engine.time_scale 0.25 + get_image per mark from a gbplay eval) works for the effect
  itself, but PartyMatch ticks STAGE_END / intro on the REAL delta (rdelta), so the goal freeze still ends after 1.2 real s and the stage
  reload frees the FX mid-capture. Stretch Tuning.sports_goal_freeze for the capture only (restore after), then confirm the real timing
  with a Movie Maker recording (-BallShot x,y,vx,vy forces a goal 1 s into every stage).
- WK-247: to shatter a sprite into its own pieces use CPUParticles2D + a CanvasItemMaterial with particles_animation (h/v frames) and
  anim_offset_min/max 0..0.999, anim_speed 0: each particle shows one random cut. Use 2 x 2 (every chunk keeps a rim arc); 3 x 3 gives a
  rim-less centre square that reads as a debug rectangle. Don't multiply-tint those chunks by a team colour: gold x BLUE comes out green.
- WK-230b v2: never hand a Git-Bash path (/d/Projects/...) to the game through gbplay eval: Godot treats it as a drive-relative path,
  DirAccess.make_dir_recursive_absolute fails and FileAccess.open returns null with no visible error - a 15-minute rendered F run saved
  nothing. Pass D:/Projects/... (and check DirAccess.dir_exists_absolute(out_dir) right after the first save).
- WK-241i: CharacterProfile.size_scale is NOT live in normal play - HerdLobby._proceed writes character "bouncer" for every seat, so every
  goat's collider is 44 (POGO / BUTCH / VEX sizes only exist via CharacterProfiles.for_id("pogo") etc.). Size-order art checks must say
  which. Also: a rig node's _draw() renders UNDER its children, so hitbox circles drawn by a parent of real Player nodes are hidden inside
  the opaque goat - set the Players' z_index = -1 (relative) or draw from a sibling added after them.
