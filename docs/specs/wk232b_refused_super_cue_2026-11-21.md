# WK-232b (CD9-01 b): a refused super press is never silent (2026-11-21)

**Owners:** sound-designer + game-designer (this spec) · **Build:** gameplay-programmer. Lane F is `Player.gd`, lane A is
`AudioManager.gd`. Also one subscriber in `Juice.gd`, one knob block in `Tuning.gd`, one signal in `EventBus.gd`, and a recorder
fixture in `MatchRecorder.gd` + `record_match.ps1`. · **Size: S.** No new audio file, no new art, and no change to fuel, the
buffer, or super rules.

**Inputs read:** BACKLOG WK-232 / WK-48 / WK-175c / WK-170 / WK-208; DECISIONS 2026-11-21 "RE-RANK #14 RULINGS" (3);
`docs/audit/2026-11-21_cd9_playthrough.md` CD9-01; `tools/out/wk/CD9_data/noteb.py.txt`; `Player.gd` (super block L755-789,
`_wk48_tick`, `_wk20d_super_lock`, frozen / channel / death / respawn resets); `AudioManager.gd` (`SFX`, `play_sfx`,
`_on_jet_sputtered`, `_wk48_note_cue`, stinger constants); `Juice.gd` (`_wk175c_sputter`, `_wk175c_puff`); the Tuning WK-48 and
WK-175c blocks; `assets/sfx/LICENSES.md`. **Godot was not run.** File spectra below were measured offline with ffmpeg + numpy.

---

## 0. The call

A fresh X press that the tank refuses, and that the input buffer does not rescue, gets **one dry, low jetpack cough**. It comes with
a **"choke" on the jetpack**: a small dark soot ring popping all round the nozzle, a dull-red nozzle blink, and a 3 px "nope" shake
of the goat. One cue per refused press, per goat, rate-limited. It is quieter than every KO and super stinger.

**What it means:** "you pressed super, the engine tried, nothing lit." It is not the tok, which means "the wall did not pay", and it
is not the WK-20e padlock click, which means "super locked by a rule".

## 1. Trigger (Player.gd)

**Latch on the press edge, decide later.** The cue waits until the buffer has had its chance. A press the buffer rescues
(Note B: a grounded press, then a floor bounce refuels, then `super_launch`) therefore never coughs.

New per-goat state: `_wk232b_pend: bool`, `_wk232b_age: float`, `_wk232b_gap_t: float`, plus
`wk232b_stats := {pressed_dry, rescued, cancelled, gapped, emitted, air}` for QA. Add one call right after `_sb_was_held = sh`
(L785, before `_wk48_tick`): `_wk232b_tick(sh, wk20d_fresh, wk20d_lock, stunned, delta)`.

```
_wk232b_gap_t = max(0, _wk232b_gap_t - delta)
if not Tuning.wk232b_on: _wk232b_pend = false; return
if _wk232b_pend:
    if _sb_aiming:                                   # buffer / refuel armed it this frame or since -> rescued, silent
        _wk232b_pend = false; stats.rescued += 1
    elif locked or stunned or fuel_locked or _channel_timer > 0.0:
        _wk232b_pend = false; stats.cancelled += 1   # another cue / state owns the moment
    else:
        _wk232b_age += delta
        if (not sh and _sb_buffer <= 0.0) or _wk232b_age >= Tuning.wk232b_hold_resolve_s:
            _wk232b_pend = false
            if _wk232b_gap_t > 0.0: stats.gapped += 1
            else: emit (below)
elif fresh and not locked and not stunned and not _sb_aiming and not fuel_locked \
        and _sb_lockout <= 0.0 and _super_recent <= 0.0 and _channel_timer <= 0.0 \
        and fuel < Tuning.super_boost_min_fuel:
    _wk232b_pend = true; _wk232b_age = 0.0; stats.pressed_dry += 1
```

**Emit:** `EventBus.super_refused.emit(self, airborne)`, then `_wk232b_gap_t = Tuning.wk232b_gap_s` and `stats.emitted += 1`.
`airborne = (_wk135_clock - _last_contact_t) > Tuning.wk232b_air_contact_s`; it only tags the log and does not change behaviour.

How the trigger behaves in each case:
- **Tap.** The buffer is refreshed on every held dry frame (L764), so it expires `input_buffer` (0.10 s) after release. A 60 ms tap
  coughs about 0.16 s after the press. This is the latency we pay so a rescue is never also a refusal.
- **Held X.** The press resolves at `wk232b_hold_resolve_s` (0.25 s), and the goat coughs once, not every frame. If a refuel arms
  the still-held press after that, the order is cough then super. That is true to what happened and teaches "bounce = fuel".
  `stats.rescued` does not count these late arms; the recorder logs them as `late_rescue` (§5).
- **Mashing.** A fresh edge while a press is already pending is ignored. The gap (0.40 s) caps a mash at about 2.5 cues/s.
- **Excluded, nothing new plays:** the WK-20d truce / re-arm lock (`super_lock_pressed` already clicks), hitstun (the press is
  stun-buffered at L736 and the hit's sound owns the moment), the refire lockout and `_super_recent` (the 0.45 s post-super chain
  press; the super's stinger is still ringing), Black Hole channel, and Unlimited Boost.
- **Clear `_wk232b_pend` without emitting** in the frozen branch (next to `_wk48_stop()`, L674), on death (L2103), and in the
  respawn reset (next to `_sb_buffer = 0.0`, L2138).
- **Sim writes:** none. The function only reads sim state and writes `_wk232b_*` / stats.

New signal in `EventBus.gd`, with a comment block in the WK-48 style: `signal super_refused(player, airborne)   # WK-232b`.

## 2. Sound (AudioManager.gd)

**Source:** `assets/sfx/jet_sputter.ogg`, already in the repo. WK-48 derived it from the owner-library `coke_blast.mp3` (see the
LICENSES.md WK-48 row), so the licence follows the source and there is no new file, download or synthesis. We play only its
**third burst**: the file has bursts at 0, 68 and 150 ms, with silence from 125-145 ms. Starting playback at **0.14 s** gives a
single ~90 ms "pfff". Pitched down x0.78 it becomes a ~0.15 s low, empty "phhh". That is one cough, not the 3-burst
"pt-pt-pfff" rhythm of the sputter.

- **SFX table:** `"super_refused": ["res://assets/sfx/jet_sputter.ogg"],   # WK-232b`. Add `"super_refused": 2` to
  `SFX_VOICE_CAP`. Tier is NORMAL (the default): the cue answers a button, so bounces and sputters can never steal it, and it
  can never take a payoff's voice.
- **One-line `play_sfx` extension:** `pl.play(float(opts.get("from", 0.0)))`, i.e. a `from` opt that sets the start position in
  seconds. The default 0.0 leaves every other call unchanged.
- **Handler `_on_super_refused(player, airborne)`:**
  - `human = is_in_group("human")`.
  - Gate 1: `wk232b_sfx_on`.
  - Gate 2, CPUs only: no other CPU refusal in the last `wk232b_sfx_cpu_shared_gap_s`.
  - Gate 3: `voices_named("super_refused") < wk232b_sfx_max_voices`, otherwise drop it and never steal.
  - Then `play_sfx("super_refused", {volume_db: wk232b_sfx_db | wk232b_sfx_cpu_db, pitch: wk232b_sfx_pitch,
    pitch_var: wk232b_sfx_pitch_var, from: wk232b_sfx_from_s, tag: "wk232b"})` on the **SFX bus, never Stingers**.
  - Afterwards set `_wk48_cue_last[id] = _wk48_ms()`. This reuses `wk48_sfx_cue_holdoff_s`: no sputter cough from that goat for
    0.3 s, so the refusal stands alone in a short silence instead of blending into the cough stream. That blending is exactly what
    CD9 heard ("SfxLog only more jet_sputter").
  - QA: `wk232b_seen`, `wk232b_heard`, `wk232b_skips {off, cpu_shared, voices}`, and `wk232b_log` (last 32
    `{ms, player, air, db, cpu}`).
- **No hold-off against the tok.** The refusal answers the player's own button, so it always plays. The log counts `near_tok`
  (a tok from the same goat within 0.3 s) so we can watch how often both fire together.

**Why it cannot be confused with the tok** (file spectra at playback pitch):

| Cue | Centroid | Energy < 250 Hz | Energy 250 Hz - 1 kHz | Shape |
|---|---|---|---|---|
| **refusal** (jet_sputter from 0.14 s, x0.78) | **488 Hz** | 0.13 | **0.85** | one airy noise burst, ~0.15 s, at the nozzle |
| wall_tok (impactWood x0.8) | 140 Hz | **0.98** | 0.02 | tonal wood knock, at the wall contact |
| super_locked (impactPlank x1.6) | 255 Hz | 0.70 | 0.28 | dry click (+ padlock badge) |
| jet_sputter (WK-48, x1.0 / x0.9 dry) | 600 / 560 Hz | 0.12 | 0.74 | three bursts, repeating while thrust is held |

- **Against the tok:** the two sit 1.8 octaves apart and barely share a band. Their shape and place differ too: a noise burst at the
  goat versus a knock at the wall.
- **Against the sputter:** the refusal is a single burst instead of the repeating triplet, sits 2.5-4.3 semitones lower, is about
  +8 dB louder (see levels), and has a 0.3 s hush around it.

**Levels.**
- **Raw levels before the bus** (cough active RMS -14.5 dBFS, file peak -1.1 dBFS):
  - human cue at -10 dB: about -24.5 dBFS RMS, -11 dBFS peak.
  - WK-48 cough at -18: -33.3 RMS.
  - tok at -12: -29.4 RMS.
  - KO sting peak: -3.1 dBFS on the Stingers bus, plus the pop at -4.6.
  - `SUPER_LAUNCH_DB`: -5 on Stingers.
- **So the cue sits** with the cue tier (ding / tok / lock click), 8 dB or more under every stinger peak, and on a bus the KO duck
  pulls down a further 4 dB.
- **Against the thrust loop:** the single loop (`THRUST_ON_DB` -12, 38 % of its energy in 250 Hz-1 kHz) is about -33 dBFS in band.
  The cue in band is about -25, about 8 dB clear for the presser in Trials.
- **Brawl CPU cues are -6 dB** (the WK-48 / WK-183 pattern), so they are buried in a 4-goat fight by design. Bots almost never
  press dry anyway: InputBot gates its supers on `super_boost_min_fuel`.

## 3. Visual (Juice.gd subscriber, existing textures only)

`_on_super_refused(player, _air)` draws at the nozzle (`pos + back * 46`, `back = -get_aim()`, exactly where `_wk175c_sputter`
places it) and is sized by `_wk175c_zoom_k()`.

1. **Choke ring.**
   - A one-shot CPUParticles2D with explosiveness 1.0 and **spread 180°, a full ring**.
   - `wk232b_ring_amount` blobs of `puff_soft.png`.
   - Speed `wk232b_ring_speed` with heavy damping (260-320), so the ring pops out and hangs rather than streaming.
   - Gravity +60 (a slight sag), z 9, lifetime `wk232b_ring_s`.
   - Colour `wk232b_ring_color` (dark soot, darker than WK-48's 0.42 soot) fading to alpha 0.
   - **No orange ignition spark**: WK-48's puff has one, and this cue means nothing lit.
   - Never the tok's light grey (0.74) or its two-tone pair.
2. **Dull-red nozzle blink.** One additive `glow_01.png` sprite in `wk232b_glow_color`, at scale `wk232b_glow_scale` x zk, fading
   to 0 over `wk232b_glow_s`. This carries the cue on night skies, where dark soot vanishes. Hue is about 4°, against the paid
   flare's warm yellow (about 45°, over-bright) and WK-48's orange spark (about 26°).
3. **"Nope" shake.**
   - Player-side, visual only: in `_update_visual`, a horizontal offset of the body visuals of
     `wk232b_shake_px * sin(2π * wk232b_shake_hz * t) * (1 - t / wk232b_shake_s)` for `wk232b_shake_s`.
   - Apply it to the sprite **position**. `_sprite.offset` must stay untouched because texture swaps rewrite it; the damage overlay
     follows the sprite.
   - Never touch `global_position` or physics.
   - Skipped while stunned (the tumble owns the body).
   - `wk232b_shake_px = 0` turns it off.

**Not in this item:** a red blink of the WK-99 super-ready notch on the player's card or bubble. It would name the cause ("need
this much"), but it is a UI-lane change. File it as WK-232c **only if** CD10 still sees confusion after this cue and 232a's copy.

## 4. Tuning.gd: new block `# WK-232b` (every line tagged `# WK-232b`)

```
# --- WK-232b refused-super cue (CD9-01 b): a FRESH super press refused for fuel (< super_boost_min_fuel) and NOT rescued by the
# input buffer gets one low jetpack cough (jet_sputter.ogg's 3rd burst, played from 0.14 s) + a dark choke ring, a dull-red
# nozzle blink and a small "nope" shake. Latched on the press edge, resolved when the buffer lapses (a rescued press never
# coughs). Presentation only. Never the WK-175c tok (wall did not pay) or the WK-20e lock click (rule lock). SFX bus, under stingers.
var wk232b_on: bool = true                    # master: false = refused presses silent and unmarked (pre-WK-232b)
var wk232b_sfx_on: bool = true                # false = visual only
var wk232b_vfx_on: bool = true                # false = sound only (ring + blink + shake off)
var wk232b_hold_resolve_s: float = 0.25       # a still-HELD refused press resolves (coughs) this long after its edge
var wk232b_gap_s: float = 0.40                # min game s between two cues of the same goat (sound + visual; mash <= ~2.5/s)
var wk232b_air_contact_s: float = 0.15        # "airborne" log tag: no surface contact for this long (no behaviour)
var wk232b_sfx_from_s: float = 0.14           # play jet_sputter.ogg from here = its 3rd burst only (one cough, not the triplet)
var wk232b_sfx_db: float = -10.0              # HUMAN cue volume_db (~8 dB over the WK-48 cough; >= 8 dB under every stinger peak)
var wk232b_sfx_cpu_db: float = -16.0          # CPU cue: 6 dB under (wk48 / wk183 pattern)
var wk232b_sfx_pitch: float = 0.78            # -4.3 st: centroid ~490 Hz, 85 % of energy 250 Hz-1 kHz (tok: 98 % < 250 Hz)
var wk232b_sfx_pitch_var: float = 0.03        # rare event: tiny spread only
var wk232b_sfx_cpu_shared_gap_s: float = 0.5  # min s between any two CPU cues
var wk232b_sfx_max_voices: int = 2            # ringing cues; past it a cue is dropped (never steals)
var wk232b_ring_amount: int = 8               # soot blobs in the choke ring
var wk232b_ring_scale: float = 1.3            # puff_soft scale max (min 0.7 x), x zoom factor: under WK-48 2.4 / tok 2.8
var wk232b_ring_speed: float = 130.0          # px/s ring burst (damped hard: pops and hangs)
var wk232b_ring_s: float = 0.40               # s the ring lives
var wk232b_ring_color: Color = Color(0.16, 0.13, 0.12, 0.92)   # dark soot (no orange spark, never the tok's light grey)
var wk232b_glow_color: Color = Color(0.90, 0.16, 0.10, 1.0)    # additive dull-red nozzle blink (reads on night skies)
var wk232b_glow_scale: float = 1.6            # glow_01 scale at the blink's start, x zoom factor
var wk232b_glow_s: float = 0.16               # s the blink fades over
var wk232b_shake_px: float = 3.0              # "nope" shake amplitude (0 = off)
var wk232b_shake_s: float = 0.14              # s of shake (decaying)
var wk232b_shake_hz: float = 14.0             # shake frequency (2 swings in 0.14 s)
```

**Env switch** in `Tuning._ready()`, in the existing `GB_WK*` pattern:
- `GB_WK232B=0`: `wk232b_on = false`
- `GB_WK232B=1`: on
- `GB_WK232B=sfx`: visual off
- `GB_WK232B=vfx`: sound off
- unset: the defaults above

`record_match.ps1` inherits the environment.

## 5. QA plumbing (dev lane)

- **MatchRecorder** subscribes to `super_refused` and logs
  `_ev("super_refused", {who, air, fuel, heard})`, where `heard` is a rise in `AudioManager.wk232b_heard` (the WK-48 pattern). It
  also logs `late_rescue` when a goat arms within 0.5 s of its own emitted cue.
- **New fixture `dry_press=1`** (`record_match.ps1 -DryPress`): seat 0 is driven by a `DryPressBot`.
  - **Trials script**, on SKY LADDER (`-Mode trials -Circuit campaign -Course 2`):
    - **A:** hold FLY straight up until fuel < 8, then tap X for 0.06 s while still holding FLY. This is CD9's exact press.
    - **B:** once the tank reads 0, hold FLY dry and tap X at +0.8 s.
    - **C:** hold X for 0.5 s in free fall.
    - **D:** 5 taps in 1.0 s.
    - **E:** back on the deck, set fuel to 4 and tap X for 0.06 s when the goat is falling and under 60 px above the deck (Note B).
  - **Brawl script:** every 4 s, while seat 0 has had no contact for 0.3 s or more, set fuel to 5 and tap X 0.06 s; otherwise it
    plays as InputBot. Use with `-KeepHuman`, so seat 0 plays at the human level.

## 6. Accept

1. **Event checks** (`gbplay eval` live or the fixture's data.json, keyboard **and** pad device 0). Counters are
   `AudioManager.sfx_counts["super_refused"]`, `last_sfx`, `wk232b_log`, `Player.wk232b_stats`, and the CD harness SfxLog tail.
   - **Air press** (A, B): exactly 1 `super_refused` each with `air: true`; `is_super_aiming` stays false; no `super_aim`.
   - **Ground press rescued** (E): `super_launch` fires, `super_refused` count unchanged, `stats.rescued` +1.
   - **Held** (C): exactly 1 cue, 0.25 s ± 1 tick after the edge.
   - **Mash** (D): 3 cues or fewer, and `gapped` takes the rest.
   - **Latency:** press-to-cue is at most hold + `input_buffer` + 2 ticks on every tap.
   - **Nothing extra:** a Brawl spawn-truce press gives `super_locked` only (0 `super_refused`); a press in hitstun, inside 0.45 s
     after a super, or with fuel ≥ 10 gives 0 `super_refused`.
   - **Sputter hush:** 0 `jet_sputter` heard from that goat within 0.3 s after its cue.
   - **Off switch:** `GB_WK232B=0` gives 0 cues and 0 ring/glow nodes.
2. **Sound, measured** (`tools/out/rec/WK-232b_trials`, `WK-232b_brawl` on the_bowl, 60 s, 4 goats). Use `measure_run.py`
   windows: 50 ms RMS max in [t, t+0.4 s] minus the [t-0.3 s, t] pre-window, broadband and 200-900 Hz. Report every number.
   - **Heard** (Trials, FLY thrust + music on): every human cue's in-band rise is at least +4 dB.
   - **Under the stingers** (Brawl): the human cue's broadband window max is at least 10 dB under the median KO window max and at
     least 8 dB under the median `super_fired` window max. 0 cues on the Stingers bus. Ceiling clusters (≥ -2 dBFS) are not more
     than in the same-seed `GB_WK232B=0` recording.
   - **Not the tok:** the recorded cue windows' spectral centroid is at least 2.5x the recorded tok windows' centroid (brawl toks
     from WR walls), and the cue's < 250 Hz share is 0.25 or less. Report the `near_tok` count.
   - **Check the OFF value first** (lesson from WK-208 / WK-189): before judging, run the "heard" and "under stingers" windows on
     the `GB_WK232B=0` recording at the same fixture press times.
     - The OFF in-band rise must **fail** the +4 dB bar. If it passes, the bar is meaningless: re-derive it and report, do not tune
       to it.
     - If "heard" and "under the stingers" cannot both hold anywhere in -13..-8 dB, stop and report to the director.
3. **Visual:** a WK-93 strip of A and of a brawl tok (`rec_sheet.py`, 6 frames each). Also 1080p crops of the cue on SKY LADDER
   (day), the_bowl (night) and Pinball Pit (sepia).
   - The ring **or** the blink must change mean luminance by at least 15/255 in the nozzle footprint against the frame before.
   - Art-director or ui-ux nod: "different from the tok" and "reads as fail".
4. **Unheard by a human:** add it to the owner listen list next to the WK-48 item. CD10 watch line: on SKY LADDER, an airborne dry
   X press shows the cue (BACKLOG Next-10 watch line).
