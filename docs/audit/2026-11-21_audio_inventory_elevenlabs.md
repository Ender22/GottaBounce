# Audio inventory + ElevenLabs generation plan (2026-11-21)

Sound-designer. **Audit only.** Nothing was generated, no game was run, and no code or asset was changed. The owner has an
ElevenLabs subscription (Sound Effects + Eleven Music) and wants GottaBounce to have its own SFX and soundtrack instead of the
borrowed set. This doc lists every sound the game plays today, gives a fit verdict for each, proposes the game's own soundtrack, and
ranks the first 15 assets to generate, with draft prompts, processing steps and acceptance numbers.

Sources read: `src/systems/AudioManager.gd` (whole file, incl. `UI_SFX`), `src/systems/EventBus.gd`, every `play_sfx` / `play_ui` /
`play_music` call site under `src/`, `default_bus_layout.tres`, `src/core/Tuning.gd` (WK-179 / WK-208 / WK-169c audio knobs),
`assets/sfx/LICENSES.md`, `docs/audit/2026-11-15_audio_measure.md` (WK-79a/b/c, WK-163, CD5-02), BACKLOG WK-170 / WK-208 / WK-21 / WK-41,
DECISIONS 2026-11-21 (WK-208 ruling) and 2026-07-04 (audio sourcing), `docs/feedback/owner_2026-07-04_arena_variety.md` §2,
`docs/feedback/owner_questions_2026-11-20_listen.md`.

**File numbers were measured for this audit** (read-only, offline, ffmpeg + numpy, 2026-11-21). All are **playback-equivalent**:
each channel is K-weighted separately (BS.1770), and a **mono file counts as dual-mono**, because Godot plays a mono stream on both
channels.
- `M` = max momentary loudness: the 400 ms window, in LUFS.
- `LK50` = the same with a 50 ms window. This is the WK-45 "LKblip" window, but WK-45 measured mono-decoded, so its figures read
  ~3 dB lower than LK50 for mono files.
- `TP` = true peak (dBTP), from ffmpeg `ebur128=peak=true`.
- `cent` = whole-file spectral centroid (Hz).
- `I` = integrated loudness, quoted **only for loops and music** (>= 3 s; stereo, or marked mono-measured).

Method traps found while measuring (they matter for every level-match below):
1. ffmpeg's `-ac 1` downmix reads correlated stereo files up to ~3 dB hot. Do not level-match through it; the first pass of this
   audit did, and those numbers were thrown away.
2. ebur128 "integrated" on a sub-second one-shot is a single gating block, so it is not a stable unit.
3. ebur128 reads a mono file 3 dB low unless given `dualmono=true`. The existing `-18 LUFS` loudnorm targets in LICENSES.md
   (`super_aim`, the crowd loops) were mono-measured.

In-mix numbers are quoted from the audits named in each row.

Provenance codes used below:

| Code | Meaning | Licence record |
|---|---|---|
| **OWN** | the owner's SamuraiRobot2.0 SFX library (`D:\Dropbox\MyGames\SamuraiRobot2.0\assets\sounds\fx`), copied verbatim | LICENSES.md "Owner library" (owner-approved source, DECISIONS 2026-07-04) |
| **OWN-d** | derived from OWN files by ffmpeg / numpy (trim, reverse, pitch, layer) | LICENSES.md per-file row |
| **KEN** | Kenney CC0 (Impact Sounds, Interface Sounds, Music Jingles, New Platformer Pack) | LICENSES.md |
| **KEN-d** | derived from Kenney files | LICENSES.md |
| **FS** | freesound.org CC0, cut + processed (the goat bleats) | LICENSES.md |
| **SYN** | synthesized in-house from sine partials | LICENSES.md |
| **PRJ** | music imported in session 1 from the owner's other project | **none**. `assets/music/` has no licence or provenance line in LICENSES.md or CATALOG.md, and CATALOG.md has no audio section at all |

---

## 1. Inventory

Buses (`default_bus_layout.tres`):
- **Music** -9 dB. The WK-169c showdown LPF + duck are added at runtime.
- **SFX** -4.5 dB, with a 40 Hz HPF, a compressor (-6 dB threshold, 2:1), a +2.5 dB 3 kHz shelf, and the KODuck amplify.
- **Stingers** 0 dB, with a 40 Hz HPF, a +3 dB shelf, and a -3 dB HardLimiter. It has no compressor. The payoffs ride here.
- Master has a -1.5 dB HardLimiter.

The pool is 14 voices with tiers FILLER / NORMAL / PRIORITY (WK-132). Bounce is FILLER and capped at 5 voices.

### 1a. Core brawl verbs, payoffs and flow

| Key | File(s) | Prov. | Dur s | Type | Where it plays (event, level, bus) | Measured | Verdict |
|---|---|---|---|---|---|---|---|
| `bounce` | `spring_short.ogg`, `balloon_pop.mp3` (random) | OWN-d / OWN | 0.42 / 0.30 | one-shot | `surface_bounced`, only when exit speed is >= 250 px/s or the contact is a landing onset; 40 ms global floor. Brawl 0 dB, sports -4. Pitch by surface tier 0.8-1.35 (bumper 1.25), +-0.08. FILLER, SFX | spring M -12.7 / LK50 -8.8 / TP -5.5 / cent 1350 vs balloon M -19.2 / LK50 -10.6 / TP -1.8 / cent **536**. The alternates differ ~2 dB in level (WK-79a R12 measured 2.5 dB the other way on its unit) and by more than an octave in brightness. Mix: bounce band 1.0-1.6 kHz p90 margin +7.2 Brawl / +5.5 Rocketball (CD5-02) | **REPLACE**. The core verb and the most frequent sound in the game (up to ~19/s on a sports court), yet it is two unrelated borrowed files with a level mismatch |
| `smash` | `impact1/2/3.mp3` | OWN | 0.44-0.56 | one-shot | `smashed` with impulse <= 60 % of a full super: -12..-1 dB by impulse, pitch 1.05 +-0.1. PRIORITY, SFX. Also `SportsVictory` | M -14.5 / -15.4 / -17.2, LK50 -6.5 / -7.3 / -8.8, TP -5.6..-7.8, cent 744-935. WK-163 spectrogram: "three short 0.6 kHz bursts" | **REPLACE**. Generic punch impacts from a robot game; nothing rubbery or toy-like |
| `smash_heavy` | `slam_tight.ogg` | OWN-d | 0.52 | one-shot | `smashed` > 60 %: -12..-1 dB. Also the stamp hit on `VictoryScreen` / `SportsVictory` / `TrialsVictory` | M -14.0 / LK50 -8.6 / TP -4.0 / cent 287 | **REPLACE**, together with `smash` as one family |
| `super_fire` | `explosion_boss.mp3` | OWN | 2.77 | one-shot | `super_boosted` -10 dB SFX (the rumble). Also `Cannon.gd` (-10, x1.1) and `KeyDoor.gd` (-16, x1.5) | M **-2.9** / TP **+0.9** (over 0 dBTP) / cent 66; 74 % of its energy at 20-60 Hz (WK-79a) | **KEEP**. Owner pick 2026-07-18. Since WK-79b it is only the sub bed under the launch layer. Never swap it without an owner A/B |
| `super_fire` crack layer (path override) | `slam_tight.ogg` x0.8 | OWN-d | 0.52 | one-shot | `super_boosted` -5 dB SFX | see `smash_heavy` | **REPLACE**. WK-79b R4 calls it "interim ... until a real crack is sourced (audit S-1)"; it also doubles the heavy-smash identity |
| `super_launch` | `super_launch.ogg` (= `fire_missile.mp3` trimmed) | OWN-d | 0.79 | one-shot | `super_boosted` -5 dB **Stingers** | M -11.6 / LK50 -6.8 / TP -0.8 / cent 624. CD5-02: super >= +3 LU in 12/12 Brawl and 6/7 Rocketball | **KEEP**. A rocket "FSHOOOM" fits a jetpack super, and it measures PASS |
| `death` | `mm_quickdie.mp3` | OWN | 2.00 | one-shot | `KillPipeline.killed` (brawl) +1 dB Stingers, layered with `ko_sting`, plus the KO duck. Sports in-court kill -8 SFX | M -12.3 / LK50 -8.6 / TP -5.5. It fades in over 0.4 s with no attack of its own; WK-79c: "the asset is the ceiling" | **REPLACE**. The brawl payoff is a borrowed sample that needed a second, hacked layer to get an attack |
| `ko_sting` | `ko_sting.ogg` | OWN-d + KEN-d (`crunch` + New Platformer `sfx_disappear` / `sfx_throw`) | 0.55 | one-shot | `killed` (brawl) -2 dB Stingers | M -8.9 / LK50 -5.7 / TP -0.9 / cent 697. WK-163: KO rise median +7.7 LU; CD5-02: KO abs peak M -10.1 (top of the ladder) | **REPLACE**. A derived hack. Fold it and `death` into one designed KO (behind an A/B switch, see §5) |
| `death_whoosh` | `woosh.mp3` | OWN | 0.16 | one-shot | ring-out KO -3 Stingers; `hazard_whoosh` (pendulum pass) -15 x0.62 FILLER | M -19.1 / LK50 -10.3 / TP -0.3 | **REPLACE** (P3). A generic whoosh; a cartoon "zip off the screen" belongs with the new KO family |
| `damage_1` / `damage_2` | `enemyHurt_01/02.mp3` | OWN | 0.63 / 0.57 | one-shot | `player_damaged` Lv1 -4 / Lv2 -3 SFX | M -19.2 / -19.4, TP -7.6, cent ~300 (dull) | **REPLACE**. These are literally "enemy hurt" sounds from a robot shooter; they do not belong to a balloon-goat |
| `heal` | `pickup_health.mp3` | OWN | 0.60 | one-shot | `player_healed` -5 SFX | M -20.0 / TP -10.3 | **REPLACE** (P3). A generic arcade health jingle |
| `powerup_pickup` | `pickup_bubble.mp3` | OWN | 0.63 | one-shot | `powerup_picked` -3 SFX | M -15.8 / TP +0.2 / cent 3656 | **KEEP**. You pop a bubble to collect a bubble; it fits |
| `powerup_activate` | `pullOutItem.mp3` | OWN | 0.49 | one-shot | `powerup_used` -2 SFX, the **same sound for all 7 powerups** | M -11.7 / LK50 -5.8 / TP -5.6 | **REPLACE**. The owner's 2026-07-04 event list asks for "each powerup activate" (see MISSING M-10) |
| `countdown` | `countdown_beep.mp3` | OWN | 0.45 | one-shot | `countdown_tick` 3 / 2 at -11 SFX. **Also the `Bomb.gd` telegraph beep** (-10, pitch 1.4-2.0, 4-14 Hz, voice cap 3) | M -12.3 / LK50 -7.9 / TP **+0.4** / cent 2078. CD5-02: beeps abs peak M -18.4, in-band margin +7.8 dB (min +6.5, "do not go lower") | **REPLACE**. An electronic arcade beep in a toybox. A new file must stay <= 0.25 s or the Bomb needs its own key |
| `countdown_final` | `countdown_beep_final.mp3` | OWN | 0.62 | one-shot | `countdown_tick` 1, -9 SFX | M -9.1 / LK50 -7.5 / TP **+0.4** | **REPLACE** (same set) |
| `go` | `game_start.mp3` | OWN | 2.10 | one-shot | `combat_started` ("BOUNCE!") -3 SFX, every stage | M -10.7 / LK50 -7.8 / TP -0.8 / cent 1649. GO abs peak M -15.7 Brawl (CD5-02), ~-16.5 on every track (WK-208) | **REPLACE**. The starting gun of every stage. It should sound like this game |
| `first_blood` | `awYeah.mp3` | OWN | 2.31 | one-shot | `first_blood` -3.5 Stingers | M -12.1 / TP -2.7 | **REPLACE**. A human "aw yeah" voice. The announcer direction is a creative-director call (§4, below the top 15) |
| `two_left` | `combo_preBreak.mp3` | OWN | 0.98 | one-shot | `two_left` -5.5 Stingers; also the WK-110 MATCH POINT / GOLDEN GOAL stings (Tuning `wk110_*`) | M -9.3 / TP -1.2 / cent 326 | **REPLACE**. A borrowed "combo" sting doing three jobs |
| `match_win` | `rewardCheer.mp3` | OWN | 3.05 | one-shot | `match_won` -1 Stingers; also `unlock_celebrated` (WK-179) -3 Stingers | I -14.1 (M -10.8) / TP -0.5. The **same file** is also `goal_crowd`, `pressure_ooh`, and the source of `crowd_murmur_loop` | **REPLACE**. One cheer sample plays four roles |
| `ui_click` | `btnClick_Start.mp3` | OWN | 0.24 | one-shot | **world sounds only** now: `Cannon.gd` hatch latch (-6, x0.8) and `KeyToken.gd` pickup (-4, x1.6). Also the source of `gate_whine` | M -18.0 / LK50 -10.8 / TP -6.3 | **REPLACE**. A UI click standing in for two world events (MISSING-style: they need their own sounds) |
| `explode` | `explosion_01.mp3` | OWN | 0.73 | one-shot | `exploded` (Bomb) 0 dB SFX | M -11.6 / TP -1.1 / cent **85** | **REPLACE** (P3). A dark realistic blast; a toy bomb should go "pomf" with confetti |

### 1b. Sports (Rocketball / Dropshot)

| Key | File(s) | Prov. | Dur s | Type | Where it plays | Measured | Verdict |
|---|---|---|---|---|---|---|---|
| `ball_hit` | `kenney_impactPunch_medium_000..004.ogg` | KEN | 0.40-0.54 | one-shot | `ball_struck`: -12..-1 dB by impact, pitch 1.3 -> 0.92, a dribble ducks -5. NORMAL, SFX | M -16.1..-16.7 / LK50 -7.7..-8.1 / TP ~-1. Centroid **106-161 Hz** (WK-79a S-2: "lives where TV speakers have nothing") | **REPLACE**. The hero sound of sports is a dark punch |
| `ball_body` | `kenney_impactSoft_heavy_000/001.ogg` | KEN | 0.51 / 0.57 | one-shot | sub layer under hard touches and power shots; the goal net-bulge thump -5 | M -15.8 / -15.7. Centroid 88-93 Hz | **REPLACE** (inside the ball family) |
| `ball_power` | `kenney_impactPunch_heavy_000/002/004.ogg` | KEN | 0.46-0.65 | one-shot | power shot 0 dB (Stingers for a WK-109 ball). PRIORITY | M -15.1..-15.3 / LK50 -6.9..-7.6. Centroid 85-106 Hz | **REPLACE** (ball family). The same files stay in use for `pressure_chunk` |
| `goal_red` / `goal_blue` | `kenney_jingles_SAX02 / SAX10.ogg` | KEN | 0.87 / 0.64 | jingle | `goal_scored` +5 Stingers, protected | M -14.5 / -15.0, TP -9.9. Goal rise +8.6..+9.1 LU (CD5-02) | **KEEP**. Comic, team-distinct, and it measures PASS. Re-voice later in the sports track's key (§3) |
| `goal_crowd` | `rewardCheer.mp3` | OWN | 3.05 | one-shot | goal -2 Stingers; own goal -9 x0.85 SFX; WK-110 crowd swells; `SportsVictory` | see `match_win` | **REPLACE** (crowd pack) |
| `own_goal` | `kenney_jingles_SAX07.ogg` | KEN | 1.74 | jingle | own goal +4 SFX | M -15.6 / TP -10.5. Own-goal rise only +1.4 LU (CD5-02-c) | **KEEP** (the "wah-wah-waaah" is the right joke) |
| `own_goal_groan` | `awNo.mp3` | OWN | 3.15 | one-shot | own goal -9 SFX | M **-3.7** / TP **+2.8 dBTP**: the file clips and is by far the hottest one-shot in the library (played at -9) | **REPLACE**. A human voice, and the hottest true peak in the library |
| `sports_fall` | `lower.mp3` | OWN | 1.70 | one-shot | out-of-court kill -4 SFX | M -9.4 / TP -4.1 / cent 340 | **KEEP**. The slide-whistle fall is pure toybox comedy |
| `tile_crack` | `kenney_impactPlank_medium_000..002.ogg` | KEN | 0.78 | one-shot | `drop_tile_hit` hit 1, -6 x1.5 | M -16.3..-19.3. Centroid ~157 Hz before the x1.5 pitch-up | **REPLACE** (P3). Buried; a toy tile should crack brightly (ceramic / plastic) |
| `tile_break` | `crunch.mp3` | OWN | 0.35 | one-shot | hit 2 (hole opens) -4 x0.95 | M -11.8 / TP +0.4 / cent 398, DC offset +0.0116 (the SFX 40 Hz HPF removes it) | **KEEP** |
| `tile_break_body` | `kenney_impactWood_medium_000/001.ogg` | KEN | 0.33 | one-shot | under the break -8 x0.9 | — | **KEEP** |

### 1c. Goat voices (WK-53) — 12 keys

| Keys | Files | Prov. | Dur s | Where | Measured | Verdict |
|---|---|---|---|---|---|---|
| `bleat_butch / billy / vex / ziggy / pogo / puff` | `bleat_<hero>.ogg` | FS (CC0, 4 authors, cut + EQ) | 0.59-0.77 | `bleated` (living taunt) -1 dB + hero trim, per-hero pitch 0.90-1.08, PRIORITY, cap 3; lobby READY under the stamp -5 | M -9.9..-14.7, TP -1.0..-4.2 | **KEEP** (x6). Real goats ARE the identity, and six distinct voices exist. On the owner listen list |
| `bleat_ghost_<hero>` | `bleat_ghost_<hero>.ogg` | FS, processed (band-limit + vibrato + echo) | 1.36-1.54 | ghost bleat -4 dB, +3 st | M -10.9..-14.2 | **KEEP** (x6) |

### 1d. Super aim, kickoff gates, pressure nets, showdown, refuel, wall, sputter

| Key | File(s) | Prov. | Dur s | Type | Where it plays | Measured | Verdict |
|---|---|---|---|---|---|---|---|
| `super_aim` | `super_aim.ogg` | OWN-d (`lower.mp3` reversed + stretched x3) | 1.95 | one-shot, faded when the aim ends | `super_aim_started` -2 SFX, cap 3 | M -11.9 / TP -8.2 / cent 702 (rendered to "-18 LUFS" mono-measured). WK-79b: sounds for **~38 % of Brawl combat** (28 aim windows / 40 s) | **REPLACE**. A derived hack, and the most-heard repeated feature of a brawl |
| `gate_clonk` | `kenney_impactWood_medium_000/001.ogg` x1.25 | KEN | 0.33 | one-shot | `kickoff_gate_hit` -12..-3; `kickoff_gate_dropped` -8 | — | **KEEP** (a wood-block knock is toybox) |
| `gate_boing` | `spring_short.ogg` x0.72 | OWN-d | 0.42 | one-shot | under the clonk -22..-15, FILLER | — | **KEEP**. Re-point it to the new bounce family when that lands |
| `gate_whine` | `btnClick_Start.mp3` | OWN | 0.24 | one-shot | `kickoff_gate_tick` -9, pitch 1.0 -> 1.5; the final click on open -6 x1.6 | — | **REPLACE**. A UI click used as a wind-up ratchet |
| `whistle_double` | `whistle_double.ogg` | OWN-d (slide-whistle top stretched, pitched up an octave, vibrato) | 0.38 | one-shot | `kickoff_gates_open` -2 SFX; WK-110 GOLDEN GOAL on Stingers | M -6.2 / LK50 -3.3 / TP -1.4 / cent 2786. The 2.5-3.5 kHz stripes read (WK-79b) | **REPLACE**. A derived hack imitating a referee whistle |
| `crowd_ooh` | **(empty list)** | — | — | — | `kickoff_gate_hit` at >= `sports_gate_ooh_speed`, 1.5 s gap, -8. QA counter `gate_oohs_wanted` | — | **MISSING** (WK-131b) |
| `super_locked` | `kenney_impactPlank_medium_*` pitched up | KEN | 0.78 | one-shot | `super_lock_pressed` (spawn truce), `powerup_denied` | — | **KEEP** (a small dry "tk" works) |
| `pressure_ka` / `pressure_chunk` | `kenney_impactWood_medium_*` x1.25-1.5 / `kenney_impactPunch_heavy_*` x0.62-0.78 | KEN | 0.33 / 0.46-0.65 | one-shot | `sports_pressure` 1 / 2 (per goal mouth); `showdown_entered` / `showdown_step` on Stingers (WK-169c) | showdown sting +6.7 LU (CD6) | **KEEP** (a mechanical toy "ka-CHUNK") |
| `pressure_slam` | `slam_tight.ogg` x0.7 | OWN-d | 0.52 | one-shot | step 2 | — | **KEEP**. Re-point it to the new heavy smash when that lands |
| `pressure_ooh` | `rewardCheer.mp3` x0.74 | OWN | 3.05 | one-shot | `sports_pressure` 1 | — | **REPLACE**. A slowed cheer standing in for a crowd "OOOH" |
| `crowd_murmur_loop` (stream) | `crowd_murmur_loop.ogg` | OWN-d (40 grains of `rewardCheer`) | 6.00 | **loop** | WK-116 anticipation bed, swell +6 dB, until the goal | I -18.8 mono-measured (M -13.2) / TP -1.5 | **REPLACE**. A granular hack of one cheer |
| `crowd_clap_loop` (stream) | `crowd_clap_loop.ogg` | KEN-d (plank cracks as claps, 120 BPM) | 4.00 | **loop** | WK-116 step 2 clap-chant | I -18.2 mono-measured (M -12.8) / TP -0.2. It reads -4.8..-7.5 dB share, "at risk of dominating" (WK-79c) | **REPLACE**. Synthesized claps; a real crowd chant is what ElevenLabs does well |
| `golden_bell` | `golden_bell.ogg` | OWN-d (`pickup_bubble` x2 / x2.67) | 0.36 | one-shot | `golden_telegraph` Stingers | M -17.0 / TP **+0.3** / cent **8.6 kHz** | **REPLACE** (P3). A pitched bubble pretending to be a bell |
| `golden_collect` | `golden_collect.ogg` | OWN-d | 0.60 | one-shot | `golden_collected` Stingers | M -13.7 / TP -0.6 | **KEEP** |
| `golden_pfff` | `golden_pfff.ogg` | OWN-d (`woosh` x0.667) | 0.30 | one-shot | `golden_tank_ended` (not on death) SFX | — | **KEEP** |
| `refuel_ding` | `refuel_ding.ogg` | **SYN** | 0.11 | one-shot | `refuel_ticked` (sports fuel arc), `wall_refund_cue` paid | — | **KEEP**. Purpose-built and ours already |
| `wall_tok` | `kenney_impactWood_medium_*` pitched down | KEN | 0.33 | one-shot | `wall_refund_cue` blocked | — | **KEEP** |
| `jet_sputter` | `jet_sputter.ogg` | OWN-d (`coke_blast` chopped + band-passed) | 0.26 | one-shot | `jet_sputtered` FILLER, human -18 / CPU -24 | — | **KEEP**. Re-derive it if the thrust loop is ever replaced (it is built from it) |
| `super_refused` | `jet_sputter.ogg` from its 3rd burst, x0.78 | OWN-d | 0.26 | one-shot | `super_refused` -10 / -16 SFX | — | **KEEP** (same note) |
| thrust (stream `THRUST_STREAM`) | `coke_blast.mp3` | OWN | 3.51 | **loop** | ON while any non-frozen goat boosts: -12 dB SFX, fading 600 dB/s; `PROCESS_MODE_ALWAYS` | I -14.1 (M -13.6) / TP -3.4 / cent 949. Combat share -18..-28 dB Brawl, -9.6..-12 dB Rocketball (CD5-02). Centroid 899 Hz, sitting on the cue band (WK-79a) | **KEEP**. Owner pick 2026-07-18 (was `fireLoop`). A generated alternative is offered **as an A/B only** (top-15 #15) |

### 1e. UI (WK-45, `play_ui`, levels in `UI_SFX`) — 14 entries

All are Kenney Interface Sounds / Music Jingles CC0, rendered by `render_wk45_ui.py` (trimmed, peak -1 dBFS, mono). They are routed
through `play_ui` on the SFX bus with the per-id levels in `UI_SFX` (in-file targets -11..-23 LK). Call sites: MenuScreen, ModeSelect,
HerdLobby, ArenaSelect, Options, Controls, PauseMenu, DisconnectOverlay, HoldButton, Stepper / ToyChoice / ToySlider / ToyToggle, the HUD
match rows, StageIntroCard, and the three victory screens.

| Key | File | Dur s | Meaning | Verdict |
|---|---|---|---|---|
| `ui_move` | `kenney_ui_select_002.ogg` | 0.04 | focus / carousel step (cap 2) | KEEP |
| `ui_confirm` | `kenney_ui_drop_002.ogg` | 0.19 | confirm pop | KEEP |
| `ui_back` | `kenney_ui_back_002.ogg` | 0.07 | back / un-ready / leave | KEEP |
| `ui_deny` | `kenney_ui_error_007.ogg` | 0.19 | locked / refused / B on the bare title (WK-211) | KEEP |
| `ui_join` | `kenney_ui_confirmation_001.ogg` | 0.29 | lobby join, pitched by seat 0/+2/+4/+7 st | KEEP |
| `ui_ready` | `ui_ready_stamp.ogg` (KEN-d) | 0.22 | READY stamp (+ that goat's bleat); victory-screen stamps | KEEP |
| `ui_all_ready` | `kenney_jingles_STEEL09.ogg` | 0.59 | READY TO FIGHT! sting | KEEP (re-voice in the menu loop's key later) |
| `ui_hold_tick` | `kenney_ui_pluck_001.ogg` | 0.10 | hold-to-confirm rising plucks | KEEP |
| `ui_value` | `kenney_ui_toggle_001.ogg` | 0.10 | stepper / toggle / slider value | KEEP |
| `ui_card_flip` (+ close variant `UI_FLIP_CLOSE`) | `kenney_ui_open_002.ogg` / `kenney_ui_close_002.ogg` | 0.31 / 0.31 | RULES flip, stage intro card, victory cards | KEEP (x2) |
| `ui_pause` / `ui_resume` | `kenney_ui_maximize_009 / minimize_009.ogg` | 0.21 / 0.20 | pause open / close | KEEP (x2) |
| `ui_ping` | `ui_ping_note.ogg` (KEN-d) | 0.05 | lobby "that's me" (WK-200) | KEEP |

Verdict for the set: **KEEP**. It shipped 2026-11-20, there is one distinct sound per meaning (CC-9.1), it is coherent, and it is on the
owner listen list (item 1). UI is low on the "borrowed-sounding" scale next to the gameplay cues. It can be re-voiced as one family
after the menu music key is fixed, but not before.

### 1f. Music slots

| Slot | File | Prov. | Dur s | Loop | Where / how | Measured | Verdict |
|---|---|---|---|---|---|---|---|
| `MUSIC_MENU` | `title.wav` | PRJ | **34.3** | whole-sample loop (`loop_end` patched in code) | `ShellRoot._ready` -> `play_menu_music()` at -4 dB, on every landing (cold boot, quit to menu); a no-op if already playing, so in-shell navigation never restarts it | I -11.8 / TP **+0.1** | **REPLACE**. Borrowed; a 34 s loop repeats twice a minute through a long lobby / arena-select session |
| `MUSIC_GAMEPLAY[0..3]` | `gameplay_1..4.mp3` | PRJ | 174.8 / 114.4 / 111.5 / 132.1 | MP3 loop | `match_started` (once per match): `randi()` pick for **every mode** (brawl, sports, trials alike), trims `wk208_music_track_db` [0, -1, -3, -2.5]. It plays on through every stage, ScoreScreen and countdown; the WK-169c hush filters it in a showdown | I -15.5 / -14.6 / -12.9 / -13.0; TP -0.2 / 0.0 / **+0.1** / 0.0. In-mix music share -8..-10 dB Brawl (WK-208) | **REPLACE** (x4). Borrowed, not themed per mode, and three of the four are hotter than the reference |
| `MUSIC_SCOREBOARD` | `scoreboard.mp3` | PRJ | 162.1 | MP3 loop | `match_won` 0 dB, starting at the same instant as the `match_win` cheer; Brawl / Sports / Trials victory screens | I -14.1 / TP -0.6 | **REPLACE** |
| (unused) | `campaign.mp3`, `boss.mp3` | PRJ | 203.7 / 105.8 | — | no code path plays them | I -20.2 / -10.6 | **RETIRE** (not counted). Revisit with the Campaign scope (VISION) |

### 1g. Unused SFX files in `assets/sfx/` (no key points at them)
`spring.mp3` and `slam.mp3` are the sources of `spring_short` / `slam_tight`; keep them for re-renders. `fireLoop.mp3` and
`combo_bigRoar.mp3` were superseded by the owner's 2026-07-18 picks; keep them as owner history. Not counted.

---

## 2. Verdict counts and MISSING events

**Counts: KEEP 48 · REPLACE 38 · MISSING 11** (plus 2 unused music files to retire).
- **KEEP 48** = 3 core (`super_fire`, `super_launch`, `powerup_pickup`) + 6 sports + 12 bleats + 12 gate / pressure / showdown / refuel /
  wall / sputter entries + 14 UI + the thrust loop.
- **REPLACE 38** = 32 SFX + 6 music slots. The 32 SFX are:
  - 19 core: `bounce`, `smash`, `smash_heavy`, the super crack layer, `death`, `ko_sting`, `death_whoosh`, `damage_1`, `damage_2`, `heal`,
    `powerup_activate`, `countdown`, `countdown_final`, `go`, `first_blood`, `two_left`, `match_win`, `ui_click`, `explode`;
  - 6 sports;
  - `super_aim`, `gate_whine`, `whistle_double`, `pressure_ooh`, `golden_bell`;
  - 2 crowd loops.
- **MISSING 11**: events that are silent today, from the EventBus signals vs the AudioManager hookups plus the UI / announcer moments.

| # | Event | Today | What it wants | Wiring |
|---|---|---|---|---|
| M-1 | `crowd_ooh` (gate hit at speed, WK-131b) | empty key, silent | crowd "ooooh" 0.6-1.0 s | asset only (key + handler exist) |
| M-2 | `hazard_shoved` (a moving hazard shoves a goat) | no handler | rubbery shove thud / boing, 120-200 ms | S: connect the existing signal (WK-79a S-5) |
| M-3 | `golden_live` (the golden bubble materialises) | no handler | sparkle "shing" | S |
| M-4 | `golden_popped` (the golden bubble pops uncollected) | no handler | deflating bubble pop | S |
| M-5 | `golden_armed` (GOLD SURGE armed) | no handler; **inert by default** (`showdown_drop_arm_s` = 0.0) | charge-up ping | only if the knob is ever turned on |
| M-6 | SUDDEN DEATH entry (MatchHUD announcer; `showdown_exited("sd")` only releases the hush) | silent | tension sting 2-3 s (music jingle J3) | M: needs a signal (gameplay-programmer) |
| M-7 | Brawl MATCH POINT (StageIntroCard ribbon / ScoreScreen sub-line; sports has the WK-110 cue) | only the generic `ui_card_flip` | the same J3 family, lighter | S/M: needs a signal or a `play_ui` at the card |
| M-8 | Between-stage ScoreScreen tally / stage winner (WK-21/41 interstitial ~4.8 s/stage) | silent (the music just continues) | a point "tick-tick-ding" tally and a stage-win stamp | S: `play_ui` calls in ScoreScreen (ui-ux / programmer) |
| M-9 | `unlock_celebrated` (NEW FLAIR / CIRCUIT UNLOCKED) | reuses `match_win`; BACKLOG notes "use a dedicated unlock cue" | music-box flourish jingle J2 | asset + 1-line remap |
| M-10 | per-powerup activation (`mega_bounce`, `unlimited_boost`, `star`, `counter_shield`, `ball_storm`, `black_hole`, `ring_of_fire`) | all share `pullOutItem` | 7 distinct activations | S: `_on_powerup_used` switches on `id` |
| M-11 | boost ignite (a goat starts thrusting) | no transient; the loop only fades in | short "pff-FWOOSH" ignition, 0.15-0.3 s | M: needs a per-goat edge (a signal or a poll in `_process`) |

Not missing (covered by other cues): `combat_ended` (the KO / goal cover it), `living_taunt` (-> `bleated`), `bounced`, `bounced_juicy`,
`smash_landed`, `super_fired` (QA feeds). The Cannon hatch / KeyToken world sounds exist but borrow `ui_click` (a REPLACE row).

---

## 3. Music direction: GottaBounce's own soundtrack

**Brief.** "Glossy Toybox" means a glossy, saturated playset, and the game is "Duck Game x Smash, no guns": a frantic party.
- **Palette.** Real-sounding toy and party instruments, not chiptune and not orchestral-epic: marimba / xylophone / glockenspiel / toy
  piano, slap and upright bass, funk and ska drums with handclaps, punchy brass stabs (trumpet, trombone, sousaphone), surf and
  ska guitar, kazoo-like and slide-whistle accents.
- **Mood.** Cheeky and bouncy, never menacing.
- **Tempo.** Every brawl track is 136-160 BPM, so the 10-30 s stages feel like screaming chaos.
- **Mix rule for every track.** Leave the 1.0-1.6 kHz bounce band and the 1.5-3 kHz beep band uncluttered: no sustained lead in
  that range, with the melody carried by marimba / brass mostly below 1 kHz or as short notes. The groove must live under 800 Hz,
  because the WK-169c showdown hush low-passes the music to 1600 -> 1100 -> 800 Hz and the track has to keep pulsing behind the glass.

**Do not** name artists, games, or franchises in Eleven Music prompts. The service refuses copyrighted references, and we do not want
soundalikes. Describe the instruments and the mood instead.

### The set

| ID | Track (working title) | Replaces / new | Plays | Mood / BPM / key / instrumentation | Length / loop |
|---|---|---|---|---|---|
| **M1** | **Toybox Lobby** | `title.wav` | Title, mode select, Herd lobby, arena select (one continuous loop: `play_menu_music` never restarts it inside the shell) | Warm, inviting, playful; 118 BPM, B-flat major; toy piano + glockenspiel melody, ukulele, upright bass, brushed kit, shaker, finger snaps | **~2:00 loop** (56 bars = 113.9 s), replacing today's 34 s loop. No intro; the loop starts at bar 1 |
| **M2** | **Boing Boing Brawl** | gameplay slot A | Brawl matches | Bouncy funk, cheeky; 140 BPM, F major; slap bass, funk drums + claps, marimba / xylophone lead, muted brass stabs, kazoo-ish synth accents | 2:20 loop (80 bars = 137.1 s) |
| **M3** | **Jetpack Jamboree** | gameplay slot B | Brawl | Frantic surf-ska; 160 BPM, D major; twangy surf guitar, offbeat skank, walking bass, driving drums, trombone / trumpet hits, whistle accents | 2:20 loop (92 bars = 138.0 s) |
| **M4** | **Candy Cannon** (later) | gameplay slot C | Brawl | Electro-swing / big-band party; 136 BPM, G minor -> B-flat; swung drums, upright bass, brass section, toy-piano riffs | 2:20 loop |
| **M5** | **Rocketball Rally** | new (sports today get a random brawl track) | Rocketball / Dropshot | Stadium funk; 126 BPM, F major; marching drumline, funky bass, organ riffs, brass stabs, claps on 2 and 4. Mid-light density so the crowd pack, whistle and goal sax sit on top | 2:30 loop (76 bars = 144.8 s) |
| **M6** | **Flight School** | new (Trials get a random brawl track) | Trials | Curious, encouraging, focused; 108 BPM, G major; pizzicato strings, marimba, soft synth bass, brushed drums. Low density for solo / duo practice | 2:00 loop |
| **M7** | **Podium Parade** | `scoreboard.mp3` | Victory screens (Brawl / Sports / Trials) after J1 | Proud and goofy victory lap; 104 BPM, B-flat major; marching snare + bass drum, sousaphone, brass melody, glockenspiel, claps | 1:30 loop |
| **J1** | **Winner!** fanfare | new | `match_won`: plays first, then M7 starts at its end | Drum roll into brass + xylophone fanfare, final hit + cymbal + party-horn toot; B-flat major (M7's key) | 4-6 s, one-shot |
| **J2** | **Unlocked!** flourish | new (M-9) | `unlock_celebrated` | Music-box / glockenspiel upward run + sparkle; B-flat major (M1's key, since it plays over the lobby) | 1.5-2.5 s, one-shot |
| **J3** | **Match point / Sudden death** sting | new (M-6 / M-7) | SD entry, brawl MATCH POINT (later: the sports WK-110 cue) | Snare-roll crescendo into two staccato brass hits; key-neutral (drums + brass on the root) | 2-3 s, one-shot |
| — | Showdown | no new track | WK-169c hush (filter + duck) on whatever track plays | Director ruling: no extra layer ("a pulse would read as a clock"). Covered by the <800 Hz groove rule above | — |
| — | Campaign / boss | defer | — | Outside current scope (VISION Campaign) | — |

### Hand-offs (what happens at each transition; code changes go to gameplay-programmer as specs)

| Moment | Today | Proposed |
|---|---|---|
| Boot -> title -> mode select -> lobby -> arena select | `title.wav`, no restarts (good) | M1, unchanged behaviour |
| Arena confirm -> match load -> `match_started` | Hard cut to a random gameplay track (any mode) | Hard cut is fine (the load covers it). **Pick by mode**: Brawl = M2 / M3 / M4 rotation with no repeat of the last track; Sports = M5; Trials = M6. Spec item, S |
| Between stages (WK-21/41: STAGE_END -> ScoreScreen 2.0 s, or 3.4 s on lead change / match point -> STAGE_INTRO -> ~1.0 s COUNTDOWN -> GO) | The track runs on; the between-stage bed is quiet (~-25 LUFS), which is why GO jumps +8 LU (WK-208) | The track **runs on** (never restart it per stage). Track rule: **no breakdown longer than 8 bars** (a whole 10-30 s stage must never land in a lull). Optional later: a -3 dB music dip under the ScoreScreen |
| Showdown (WK-169c) | Music-bus LPF 1600 / 1100 / 800 Hz + duck -4.5 dB; eased out at stage end, instant on SD | Unchanged. New tracks must pass the LPF survival check (§4 acceptance) |
| Sudden death | The hush releases instantly; no cue | J3 over the released track (needs the M-6 signal) |
| `match_won` | `match_win` cheer (Stingers) + `scoreboard.mp3` start together | Cheer + **J1** together, then M7 starts at J1's end (spec: a one-shot jingle queue on the music voice, S). M7 loops until the shell |
| Rematch | `match_started` -> a new random track | The next track in the mode's rotation |
| Quit to menu / victory -> menu | `ShellRoot` -> `play_menu_music()` | Unchanged (M1). Optional: a 0.3-0.5 s fade-out before any music switch (today `play_music` hard-cuts) |
| Unlock card (WK-179) | the `match_win` sample at -3 Stingers; the music must not change | J2 on Stingers; M1 untouched |

**Levels (WK-208).** Deliver every loop at **-15.5 LUFS integrated +-0.5** (the gameplay_1 reference the trims are matched to) and
**TP <= -1.5 dBTP**:
- the trim for every new track is 0 dB;
- M1 then plays at 0 dB instead of `title.wav`'s -4 (-15.5 - 9 bus = ~-24.5 LUFS at master, the WK-45 menu-bed target of ~-25);
- jingles J1-J3 peak at -1 dBFS and are levelled at playback.

The trim table stays as the fine-tune knob (the WK-208 acceptance is a music-share spread <= 2 dB across tracks).

**Format.** Deliver loops as **Ogg Vorbis** (q6, 44.1 kHz, stereo for music). MP3 encoder padding can put a gap or click at the loop
point. Note that `play_music` sets `loop` only for `AudioStreamMP3` / `AudioStreamWAV`, so an `.ogg` track needs `loop = true` in its
`.import`, or a 3-line `AudioStreamOggVorbis` branch in `play_music` (spec item, S, gameplay-programmer).

---

## 4. Top 15: what to generate first

Ranked by player impact: what a couch hears most, times how borrowed it sounds today. "Takes" means generate that many and pick
by measurement (no ears available), with the shortlist going to the owner listen list.

ElevenLabs parameters, as the SFX / Music APIs expose them (**verify the current limits before the first batch**):
- Sound Effects: `text`, `duration_seconds` (min 0.5 s), `prompt_influence` (0-1, default 0.3; higher = more literal, less varied),
  and `loop` (true / false) on the v2 model. The web UI returns several takes per generation.
- Music: `prompt` or a composition plan, `music_length_ms`, and an instrumental-only switch.
- Request the highest-quality output format the tier allows (WAV / PCM 44.1 kHz if available, else the best MP3).

House processing for **every one-shot** (the `render_wk45_ui.py` standard, so new files behave like the shipped ones):
- decode to mono 44.1 kHz float;
- cut leading samples under -45 dBFS (2 ms fade-in) and trailing samples under -60 dBFS (8 ms fade-out);
- hard-trim to the target length with a cosine tail fade;
- 40-80 Hz high-pass (WK-79a R7: sub is wasted headroom);
- peak -1.0 dBFS, Vorbis q6.

Then **level-match the replaced file** on the playback-equivalent `M` (or `LK50` for blips under 0.4 s), as defined in the header (mono counted as dual-mono, never through `-ac 1`), so the in-code `volume_db`
constants stay valid and the A/B is level-fair. A script `tools/audio/render_elevenlabs.py` should do all of this from a raw take
plus a JSON recipe (tooling spec, S).

| # | Asset (key / slot) | Why this rank | Prompt draft | Gen params | Processing | Target level | Acceptance (measured; then onto the owner listen list) |
|---|---|---|---|---|---|---|---|
| **1** | **`bounce` family** (4 of 8 takes ship as alternates; `gate_boing` follows) | The core verb; up to ~19/s; two mismatched borrowed files today | "Single rubbery cartoon boing of a small inflatable toy bouncing off a taut trampoline, bright springy pitch rise, short punchy attack, dry, close-mic, no reverb, no music" | 0.5 s, influence **0.4** (we want variation), loop no, 8 takes | house trim; hard length **<= 0.40 s** with a 0.15 s fade (WK-132 voice-hog rule); HPF 120 Hz | LK50 **-8.8 +-0.5** / M ~-12.7 (= `spring_short`), with the 4 alternates within **+-0.5 dB LK50 of each other** (fixes R12) | centroid 1.0-1.6 kHz (the bounce band); onset < 5 ms; < -60 dBFS by 0.42 s; Brawl bounce-band p90 margin >= +6 dB and Rocketball >= +5.5 (CD5-02); no change to the integrated level (-16..-19 LUFS) |
| **2** | **M2 Boing Boing Brawl** (gameplay slot A) | Heard for the whole match, in every mode until M5 / M6 exist; borrowed today | "Upbeat instrumental party-game battle music, 140 BPM, F major, bouncy slap bass, punchy funk drums with handclaps, bright marimba and xylophone riffs, cheeky muted brass stabs, playful kazoo-like synth accents, constant forward motion, no vocals, no breakdowns, strong low-end groove, loops seamlessly" | 150 s, instrumental, 3 takes | cut **80 bars (137.14 s)** at a downbeat; equal-power loop crossfade of 1 bar (below); two-pass linear loudnorm | **-15.5 LUFS I +-0.5, TP <= -1.5 dBTP**, LRA 4-8 LU | the seam (see below); music share in combat within +-1 dB of gameplay_1 (-8..-10 dB, WK-208 `trackshare.py`); KO abs peak M stays ~-10.7 and the super >= +6 LU median; **LPF survival**: the 800 Hz low-passed version is <= 8 LU quieter than the full track; band share 1.0-1.6 kHz not above gameplay_1's |
| **3** | **KO** (`death` + `ko_sting` replaced by one designed sting, 3 takes kept as alternates) | The brawl payoff; today a borrowed pop plus a hacked attack layer | "Cartoon knockout: a fat rubber balloon popping with a sharp crack, a squeaky rubber-toy yelp, then a sparkly star-burst twinkle trailing off, comedic and punchy, dry, no voice, no music" | 1.0 s, influence **0.55**, loop no, 8 takes | house trim to 0.6-0.9 s; HPF 80 Hz; cosine tail | M **-8.9 +-0.5** / LK50 ~-5.7 (= `ko_sting`; it plays at the `ko_sting` slot level -2 dB Stingers, the old `death` voice drops in the alt set); first 25 ms within 3 dB of the max 25 ms window (a hard attack) | broadband: 1-5 kHz no more than 6 dB under 0.2-1 kHz; visibly unlike the smash in a spectrogram; mix: **KO rise median >= +6 LU (n >= 6)** and **KO abs peak M remains the loudest class** (~-10 LUFS M; ladder KO > stage end > super > GO > beeps, CD5-02); TP <= -1.5 dBTP; `prio_dropped` = 0 |
| **4** | **M1 Toybox Lobby** | Every session starts here; the 34 s loop repeats in long lobbies; borrowed | "Cheerful instrumental menu music for a cute party game, 118 BPM, B-flat major, toy piano and glockenspiel melody, ukulele strums, upright bass, light brushed drums with shaker and finger snaps, warm and inviting, playful but relaxed, no vocals, loops seamlessly" | 120 s, instrumental, 3 takes | cut **56 bars (113.9 s)**; 1-bar loop crossfade; loudnorm | -15.5 LUFS I (played at 0 dB, ~-24.5 at master), TP <= -1.5 | the seam; the confirm blip (~-17 LK in WK-45's mono unit) stays >= 6 dB over the bed in 1-3 kHz; no sustained lead in 1.0-3 kHz (band share vs the old title <= +0 dB) |
| **5** | **`smash` (4 takes) + `smash_heavy` (2 takes)** | ~30-44 smashes per 45 s brawl (WK-208); generic punches today | light: "Squishy rubber toy smacking into another rubber toy, meaty cartoon thwack with a plastic slap on top, very short, dry, no reverb". Heavy: "Heavy cartoon body slam, a big rubber ball hitting hard, deep thump with a bright plastic crack on the attack, short tail, dry" | 0.5 s / 0.6 s, influence 0.45, 8 + 6 takes | house trim (**no leading silence**: slam.mp3 had 0.13 s, WK-163); light <= 0.35 s, heavy <= 0.5 s | LK50 = `impact2` -7.3 (light) / `slam_tight` -8.6 (heavy), +-0.5 | light centroid 0.8-1.5 kHz, heavy 0.4-0.9 kHz with a 2-4 kHz attack; onset < 5 ms; **the smash stays under the KO** (WK-79c: a ring-out KO lands < 1 s after its smash) |
| **6** | **GO "BOUNCE!" + countdown 3-2-1** | Every stage, ~4 cues each; arcade beeps today | GO: "Toy cork popgun firing with a bright springy boing and a short party-horn toot, celebratory starting signal, dry". Beeps: "Single bright glockenspiel note, short, dry, toy-like, no reverb" (2 takes high-pitched for the "1") | GO 1.0 s, influence 0.5; beeps 0.5 s, influence 0.6; 6 takes each | GO <= 1.2 s; beeps cut to **<= 0.25 s** (Bomb telegraph reuse at up to 14 Hz) and pitch-corrected so the "1" sits +7 st over "3" / "2" | file: GO M -10.7 / LK50 -7.8 (= `game_start`); beeps LK50 -7.9 / final -7.5. In mix: GO abs peak M ~-16, beeps ~-18.4 (CD5-02 ladder) | beep energy concentrated in 1.5-3 kHz (in-band margin **>= +6.5 dB**, "do not go lower"); GO under the super and the KO in abs peak M; no ceiling cluster in COUNTDOWN |
| **7** | **`super_aim` wind-up** | Sounds for ~38 % of Brawl combat; a reversed slide-whistle hack today | "Toy rocket charging up, a rising whistle whine with fizzing sparks, building tension steadily for two seconds, ends at its peak with no explosion, dry" | 2.0 s, influence 0.6, loop no, 6 takes | fade-in 0.12 s; trim to 1.95 s (the fuse); HPF 180 Hz; level-match M (not a mono loudnorm) | M **-11.9 +-0.5** (= today, playback-equivalent) | rising contour over the full 1.95 s (~250 Hz -> 1.2 kHz fundamental); no burst at the end (the super stack owns the fire); over the thrust bed in-band (WK-79b); **"nagging" check goes to the owner list** (38 % duty, C4) |
| **8** | **J1 Winner! fanfare + M7 Podium Parade** | The match's hero moment; borrowed cheer + borrowed scoreboard loop | J1: "Short triumphant fanfare for winning a party game, drum roll into bright brass and xylophone, big final hit with cymbal and a party-horn toot, joyful, B-flat major, no vocals". M7: "Warm celebratory instrumental victory-lap music, 104 BPM, B-flat major, marching-band snare and bass drum, sousaphone bass line, bright brass melody, glockenspiel sparkles, handclaps, proud and goofy, no vocals, loops seamlessly" | J1: the shortest music length allowed, cut to 5 s (or SFX endpoint 5 s, influence 0.6); M7: 90 s, instrumental | J1 trimmed with a natural ring-out <= 6 s; M7 cut 36 bars (83.1 s), loop crossfade | J1 peak -1 dBFS, then levelled under the `match_win` cheer; M7 -15.5 LUFS I | J1 in the same key as M7 (chroma check); M7 seam; abs peak of cheer + J1 <= the KO class (Stingers limiter -3) |
| **9** | **M3 Jetpack Jamboree** | Rotation: one track per match today means repeats every second match | "High-energy instrumental surf-ska party music, 160 BPM, D major, twangy surf guitar with spring reverb, offbeat ska guitar, walking bass, driving drums, cheeky trombone and trumpet hits, playful whistle accents, frantic but fun, no vocals, no breakdowns, loops seamlessly" | 150 s, instrumental, 3 takes | cut 92 bars (138.0 s), loop crossfade | as #2 | as #2 |
| **10** | **Crowd pack**: cheer 3 s, "ooh" (M-1), "aww", murmur loop, clap-chant loop | Fills `crowd_ooh`; retires 4 roles of one cheer sample and 2 granular hacks | cheer: "Small stadium crowd erupts in a joyful cheer and applause after a goal, then dies down". ooh: "Crowd gasps 'ooooh' at a near miss, short, no cheering". aww: "Crowd groans 'awww' in sympathetic disappointment, short". murmur: "Excited stadium crowd murmur in anticipation, steady, no distinct words, no cheering peaks". chant: "Stadium crowd clapping in unison at a steady 120 BPM with a rhythmic wordless chant" | 3 / 1 / 1.5 s one-shots, influence 0.4; murmur 8 s and chant 8 s with **loop = true**, influence 0.5 | one-shots house trim (cheer tail <= 3 s, GOAL_CROWD note); loops: seam crossfade, band-limit the murmur 180 Hz-2.6 kHz | cheer M -10.8 (= `rewardCheer`); ooh / aww M -12..-14; loops M -13.2 / -12.8 (= today's loops; "-18 LUFS" mono-measured) | goal rise >= +6 LU (today +8.6..+9.1); chant share <= -6 dB (WK-79c: -4 dB "at risk of dominating"); seam test; own goal: `aww` replaces `awNo` (TP fixed) |
| **11** | **Ball touch family**: `ball_hit` x5, `ball_power` x3, `ball_body` x2 | The hero sound of sports; 85-161 Hz centroids today (measured) | hit: "Rubber playground ball kicked hard, hollow springy thwock with a bright slap, very short, dry". power: "Powerful rubber ball blast-kick, deep hollow boom with a sharp crack on the attack, short, dry". body: "Soft heavy thump of a big rubber ball, short, low" | 0.5 s, influence 0.45, 8 / 6 / 4 takes | hit <= 0.2 s, power <= 0.45 s; HPF 80 Hz (hit / power) | LK50 = Kenney: hit -7.9, power -7.2, body -7.8 (+-0.5) | **S-2: hit centroid 0.6-1.5 kHz with a 2-4 kHz click**, 80-200 ms; power under the goal stinger; `ball_strikes_heard` / seen unchanged |
| **12** | **`whistle_double`** (+ a single-blast variant for later use) | Every Rocketball kickoff; a derived hack today | "Referee pea whistle, two short sharp blasts, tweet-tweet, outdoors, dry, no crowd" | 1.0 s, influence 0.6, 6 takes | cut to the two blasts (~0.4 s) | M -6.2 / LK50 -3.3 (= today's file) | fundamental 2.5-3.5 kHz with trill (visible double stripes); in-band margin as WK-79b; the GOLDEN GOAL use on Stingers unchanged |
| **13** | **Goat hurt `damage_1` / `damage_2` + `heal`** | Fires on every Lv1 / Lv2 hit; "enemyHurt" from a robot game today | Lv1: "Rubber squeaky toy squeezed once, short comic squeak". Lv2: "Rubber squeaky toy squeezed hard, strained squeal with a soft crumple". heal: "Bright sparkly chime with a soft bubbly pop, magical restore, short" | 0.5 s, influence 0.5, 6 takes each | Lv1 <= 0.3 s, Lv2 <= 0.45 s, heal <= 0.5 s | M = `enemyHurt_01/02` -19.3 / `pickup_health` -20.0 (+3 dB allowed: these files are quiet) | Lv2 clearly lower / longer than Lv1; centroid 1-3 kHz (reads on TV); must not resemble a bleat (keeps the goat voices unique) |
| **14** | **M5 Rocketball Rally** | Sports currently play a random brawl track | "Stadium-funk instrumental sports music, 126 BPM, F major, marching drumline grooves, funky bass, stabbing brass section, organ riffs, claps on two and four, arena energy with space for crowd sounds, no vocals, loops seamlessly" | 150 s, instrumental, 3 takes | cut 76 bars (144.8 s), loop crossfade | -15.5 LUFS I | as #2, plus the Dropshot music share no hotter than CD7's -1.7 dB (CD7-08: sports have fewer SFX, so the music fills more) |
| **15** | **Thrust loop ALT** (A/B only; the owner's `coke_blast` pick stays the default) | The most-sounding SFX in the game; WK-79a S-3: centroid 899 Hz sits on the cue band | "Small toy jetpack thrusting, steady fizzy soda-pressure hiss with a soft airy rocket rush, continuous, no start or stop, no engine rumble" | 6 s, influence 0.5, **loop = true**, 6 takes | seam crossfade 0.25 s; HPF 400 Hz (gentle) | I -14.1 / M -13.6 (= `coke_blast`, stereo), so `THRUST_ON_DB` stays -12 | **S-3: energy mostly 1.5-6 kHz, little below 400 Hz**; seam test; thrust share <= -8 dB combat; bounce-band p90 margin up vs `coke_blast`. **Owner sign-off required to switch** (owner pick 2026-07-18). If adopted, re-derive `jet_sputter` from it |

**Next 10 (after the top 15):**
- M6 Flight School; J3 match-point / SD sting (needs the M-6 signal); J2 unlock flourish.
- The 7 powerup activations (M-10) and the boost ignite (M-11).
- A KO ring-out "zip" (`death_whoosh`).
- `gate_whine` (a toy wind-up ratchet click), `golden_bell` (a real toy bell "ding-ding"), and a toy-bomb `explode` "pomf".
- The Cannon hatch latch + key pickup world sounds (off `ui_click`).
- `first_blood` / `two_left` voiced announcer lines. The announcer direction (a goat announcer? a voiced host? text-only plus a
  sting?) is a **creative-director call first**; ElevenLabs TTS / voice design could serve it, but not before that ruling.

### Loop processing (music and SFX loops), ffmpeg sketch
Generate a few seconds longer than the loop (`D` = loop length, an integer number of bars = bars x 4 x 60 / BPM; `X` = crossfade,
1 bar for music, 0.25 s for SFX loops). Pick the start on a downbeat. Then mix the material just past the loop end onto the loop
head with an equal-power fade, so the sample at `D` continues into the head:

```
ffmpeg -i raw.wav -filter_complex "[0]asplit=3[h][m][t];
 [h]atrim=0:X,asetpts=PTS-STARTPTS,afade=t=in:d=X:curve=qsin[hf];
 [t]atrim=D:D+X,asetpts=PTS-STARTPTS,afade=t=out:d=X:curve=qsin[tf];
 [hf][tf]amix=inputs=2:normalize=0[seam];
 [m]atrim=X:D,asetpts=PTS-STARTPTS[mid];
 [seam][mid]concat=n=2:v=0:a=1[out]" -map "[out]" -ar 44100 loop_raw.wav
```

Then run loudnorm in **two passes with `linear=true`**. A single pass is dynamic and pumps the music. Pass 1 measures `I` / `TP` /
`LRA` / `thresh`; pass 2 uses `loudnorm=I=-15.5:TP=-1.5:LRA=11:measured_I=..:measured_TP=..:measured_LRA=..:measured_thresh=..:linear=true`
and `-ar 44100`. Finally `-c:a libvorbis -q:a 6`.

**Seam acceptance (no ears):**
- the sample step across the wrap point (last sample -> first sample) is no bigger than the median step of the file;
- the RMS of 50 ms windows either side of the seam is within +-1 dB;
- no onset-strength spike at the seam above the track's p90;
- the loop length is an exact bar multiple at the measured BPM (onset autocorrelation within +-0.5 BPM of the prompt).

### Acceptance numbers for every asset (no ears)
- **File:** duration as specified; peak -1.0 dBFS for one-shots; TP <= -1.0 dBTP (one-shots) / -1.5 dBTP (music). Note: today's
  `awNo` is +2.8, `explosion_boss` +0.9, the countdown beeps +0.4, and `title.wav` / `gameplay_3` +0.1, so the new set fixes these.
  Leading silence < 5 ms; tail under -60 dBFS by the stated length.
- **Spectral:** centroid in the band stated per row (ffmpeg `aspectralstats=measure=centroid` or the numpy helper used for this
  audit); 20-60 Hz share <= -12 dB (WK-79b bar).
- **Level:** the replaced file's unit matched within +-0.5 dB, so that in-code levels stay valid.
- **Mix (a recording with T-1 audio, `tools/record_match.ps1`, then `tools/out/wk/WK-79a_scripts/measure_run.py` + `measure_cd502.py`):**
  - integrated -16..-19 LUFS (Brawl at most -16);
  - TP <= -1.5 dBTP;
  - 0 COUNTDOWN ceiling clusters;
  - KO rise median >= +6 LU;
  - goal rise >= +6 LU;
  - super >= +3 LU in >= 80 %;
  - beeps in-band margin >= +6.5 dB;
  - bounce-band p90 >= +6 dB (Brawl);
  - thrust share <= -8 dB;
  - combat centroid >= 1.1 kHz with 2-5 kHz still >= 8.7 dB under the mids;
  - abs-peak ordering **KO > stage end > super > GO > countdown beeps**;
  - `prio_dropped` = 0 and `prio_cut_prio` = 0.
- **Owner ears:** every adopted asset gets a line on `docs/feedback/owner_questions_2026-11-20_listen.md` (or its successor) naming
  the A/B switch value to hear both, the knob, and the measured numbers, the same format as items 1-5 there.

---

## 5. Constraints (state these in every generation task)

1. **Licence record format.** Add a new section to `assets/sfx/LICENSES.md` (and create `assets/music/LICENSES.md` for music; today the
   music has **no record at all**):
   ```
   ## ElevenLabs-generated — <Sound Effects | Eleven Music>
   Account: owner's ElevenLabs subscription, tier <plan name on the generation date>. Terms: <URL of the terms page in force>,
   checked <date> by <role> (commercial-use clause quoted: "<verbatim>"). Raw takes kept untracked in tools/out/elevenlabs/raw/.
   | File | Use (AudioManager key / slot) | Generated (UTC date) | Endpoint / model | Prompt (verbatim) | Params (duration_s,
     prompt_influence, loop | music_length_ms, instrumental, composition plan) | Take picked (n of N) + history / generation id |
     Processing (exact command or tools/audio script + recipe) |
   ```
   One row per shipped file. No file ships without its row. **The orchestrator verifies ElevenLabs' current commercial-use terms (SFX
   and Music separately, for the owner's tier) before the first asset is committed.** Until then, generations stay out of `assets/`.
2. **Never replace a cue without an env A/B switch.** The pattern is `GB_WK116` / `record_match.ps1 -Music N`. Spec for
   gameplay-programmer (S):
   - an `SFX_ALT` table with the same keys, selected by env `GB_SFX_ALT=<key,key,...|all>`;
   - `GB_MUSIC_SET=legacy|v2` for the music constants;
   - **default = legacy** until the owner listen rules;
   - the per-file volume offsets live in the alt table, not in the call sites;
   - the switch also goes on `record_match.ps1` so every A/B is a recording pair.
3. **Mix ordering is law** (WK-170 / CD5-02, WK-208 ruling):
   - KO > stage end > super > GO > countdown beeps in absolute momentary peak;
   - payoffs (KO, goal, match win, first blood / two left, super launch, showdown stings) on **Stingers**; the bed on SFX;
   - countdown and GO are cues, never payoffs;
   - a new asset that breaks the order is rejected; nobody turns the payoffs down to make it fit;
   - if Brawl integrated crosses -16, the lever is the SFX bus (-4.5 -> -5), never the stingers.
4. **Voice budget (WK-132).** Pool 14, FILLER <= 5, per-key caps (`countdown` 3, `super_aim` 3, UI 2). New one-shots must not grow
   tails (bounce <= 0.42 s, smash <= 0.5 s) or `prio_dropped` / `filler_capped` will move.
5. **Owner picks stay default.** `super_fire` (`explosion_boss`) and the thrust (`coke_blast`) are owner picks (2026-07-18). Offer
   alternatives only as A/B, with an owner sign-off line in DECISIONS before any default flips.
6. **Music direction is the creative-director's.** §3 is a proposal. The director rules the set, the palette and the announcer question
   before any music generation. Do not put artist, game or franchise names in prompts.
7. **Bleats stay real goats.** Do not generate goat voices to replace the six FS bleats. Hurt / KO prompts avoid animal voices so the
   bleats stay unique to taunts.
8. **Derived files follow their source.** `jet_sputter` / `super_refused` derive from the thrust loop, `gate_boing` from the bounce,
   `pressure_slam` from the heavy smash. Re-render or re-point them in the same change that adopts a new source.

## 6. Backlog-ready items

| ID suggestion | Item | Pri / Size | Owner |
|---|---|---|---|
| AUD-1 | A/B switch infrastructure (`SFX_ALT` + `GB_SFX_ALT`, `GB_MUSIC_SET`, `record_match.ps1` flags) and the `.ogg` loop branch in `play_music` | P1 / S | gameplay-programmer |
| AUD-2 | `tools/audio/render_elevenlabs.py` (house trim / HPF / level-match / loop-crossfade / two-pass loudnorm from a JSON recipe) plus seam and centroid checks and the playback-equivalent `M` / `LK50` meter from this audit's header (per-channel K-weighting, mono as dual-mono; this audit's numbers came from a scratch script, not promoted); promote WK-79a `measure_run.py` (T-3) | P1 / S | sound-designer + tooling |
| AUD-3 | Verify ElevenLabs commercial terms (SFX + Music, owner tier); write the LICENSES headers; create `assets/music/LICENSES.md` (also backfill the PRJ provenance gap) | P0 gate for AUD-4+ / S | orchestrator / producer |
| AUD-4 | Generate + accept top-15 #1, #3, #5, #6 (bounce, KO, smash, GO / countdown) behind `GB_SFX_ALT` | P1 / M | sound-designer |
| AUD-5 | Creative-director ruling on §3 (soundtrack set, palette, announcer); then generate M1 / M2 / M3 / J1 / M7 | P1 / M | creative-director -> sound-designer |
| AUD-6 | Mode-aware music selection (Brawl rotation without repeats / Sports M5 / Trials M6) + the J1 -> M7 jingle queue | P2 / S | gameplay-programmer |
| AUD-7 | MISSING wiring: M-2 `hazard_shoved`, M-3 / M-4 golden live / popped, M-9 unlock remap, M-10 per-powerup activation | P2 / S | gameplay-programmer (assets: sound-designer) |
| AUD-8 | New signals: M-6 sudden-death entry, M-7 brawl match point, M-11 boost ignite edge; M-8 ScoreScreen tally sounds | P2 / M | gameplay-programmer, ui-ux-designer |
| AUD-9 | Top-15 #7-#15 generation + acceptance | P2 / M | sound-designer |
