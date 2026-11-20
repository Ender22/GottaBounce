# Questions + checks for the owner (collected 2026-11-16, weekend run)

The studio decided everything it could on its own (see `docs/DECISIONS.md`). These need you — no rush, nothing is blocked.

## Needs your hands / ears / machine
1. **Reboot the PC.** Both AMD adapters show errors in Device Manager since the 02:00 freeze (RX 6700S "disabled", iGPU
   "failed add"), so the game has been running on software rendering. All perf/timing numbers since then are invalid.
2. **Listen to it.** The audio mix was measured, never heard (loudness ~-17 LUFS, KO/goal payoffs on their own bus). Things only an
   ear can judge: the KO sting, the pressure-nets crowd chant (-4 dB, may dominate long rallies), the super wind-up whistle.
3. **Play with real pads.** Every check used simulated controllers (disconnect overlay, rumble routing, glyphs).
4. **Push to GitHub.** Agents can't push (safety rule). Run: `git push -u origin weekend/polish master`.

## Design questions (studio recommendation in brackets)
- **OQ-1** Brawl: LIVES 2 by default when 3+ humans play, to cut time spent dead? It's the only lever that moves the median
  "dead share" (~25 %). Conflicts with your LIVES 1 ruling. [Keep LIVES 1; we're testing a "showdown" for long 1v1 tails instead.]
- **OQ-2** A camera exception during a 1v1 showdown (slight zoom-in)? Conflicts with your camera rules 3 and 6. [No.]
- **OQ-3** Pause the 8 s damage heal during a showdown? Only if the showdown A/B fails. [No for now.]
- **WK-152** Brawl/Trials stages start zoomed in and ease out over ~15 frames (sports now snaps straight to the court). Change it?
  [Probably harmless to snap, but it's your camera area — we left it.]

- **2026-11-20 camera (WK-215, 597f74b) — owner eyes wanted:** camera bounds now include planet bodies (moons/planets the goat stands on),
  per owner rule 1's intent. Effect: ORBIT courses keep the goat on screen during the countdown (Moonwalk off-screen 46 % -> 0 % of frames),
  and brawl arena TWIN MOONS now follows the goats over the moons (zoom 0.58-0.92 instead of fixed 0.92). Recordings:
  tools/out/rec/WK-215_{before,after}_{moonwalk,twin_moons}/. Revert switch: Tuning.cam_bounds_include_bodies = false.

- **2026-11-21 WK-205 Dropshot halves — one yes/no:** we ruled Dropshot is an "invade" game (anyone can fly to the other side; the net only
  blocks the ball and straight flight), because that's the version you played and liked on 11-14. CPUs will learn to cross too. Do you
  want strict volleyball halves instead? [Default if no answer: invade.]

- **2026-11-21 camera (WK-210, 7c5d5a1) — owner eyes wanted:** Trials now has a zoom floor (goat ~48 px tall at 1080p, was 21-34 px on tall
  courses) and snaps to the goats at stage start (no more off-screen starts). On the 3 vertical Flight School courses the ring is no longer in
  the opening frame (it scrolls in ~3 s into the climb); a goal marker is being added (WK-210b). Co-op goats now pass through each other in
  Trials. Before/after: tools/out/wk/WK-210/WK-210_start_stills_before_after.png. Revert switch: GB_WK210=0 / the `# WK-210` Tuning block.
