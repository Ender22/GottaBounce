# assets/sfx — sound provenance & licences

Ruling: DECISIONS 2026-11-14 (b2) — CC0 / public-domain audio may be added with a licence note here.
Never add audio of unknown licence. One line per file (or file family).

## Owner library (SamuraiRobot2.0, owner-approved source — docs/feedback/owner_2026-07-04_arena_variety.md §2)
Copied from `D:\Dropbox\MyGames\SamuraiRobot2.0\assets\sounds\fx` (the owner's own project library).
All pre-existing `*.mp3` in this folder (spring, impact1-3, slam, rewardCheer, awYeah, ...) come from here.

| File | Use (AudioManager key) | Added |
|---|---|---|
| `awNo.mp3` | `own_goal_groan` — comedic "aww no" on a sports OWN GOAL | 2026-11-14 WK-105 |
| `lower.mp3` | `sports_fall` — descending slide-whistle "whoop" (1.35 kHz -> 30 Hz, 1.5 s) when a goat falls out of a sports court / through a Dropshot hole (replaces the brawl `death` sting there) | 2026-11-14 WK-105 |
| `spring_short.ogg` | `bounce` — derived from the owner's `spring.mp3`: cut to 0.42 s, fade-out 0.24-0.42 s (`ffmpeg -af "atrim=0:0.42,afade=t=out:st=0.24:d=0.18"`) so the 0.95 s ring stops hogging voices | 2026-11-15 WK-132 |
| `super_aim.ogg` | `super_aim` — WK-26 super-aim wind-up, derived from the owner's `lower.mp3`: tonal slide 0-0.68 s, reversed, first 20 ms cut, stretched x3 (atempo, pitch kept), 180 Hz high-pass, 0.12 s fade-in, loudnorm -18 LUFS, mono (`ffmpeg -af "atrim=0:0.68,areverse,atrim=0.02,asetpts=PTS-STARTPTS,atempo=0.5,atempo=0.66,highpass=f=180,afade=t=in:st=0:d=0.12,loudnorm=I=-18:TP=-2:LRA=7" -ac 1`): a rising 250 Hz -> 1.2 kHz whistle over 1.95 s (the 2 s fuse) | 2026-11-15 WK-26 |
| `crunch.mp3` | `tile_break` — gritty crunch when a Dropshot floor tile BREAKS open (2nd hit) | 2026-11-14 WK-121 |
| `whistle_double.ogg` | `whistle_double` — WK-131 kickoff-gate open: referee pea-whistle "TWEET-TWEET", derived from the owner's `lower.mp3` slide whistle: its steady top 0-0.075 s stretched x4 (atempo, pitch kept) then pitched up an octave (asetrate x2) to ~2.6-3.0 kHz, 1.2 kHz high-pass, 28 Hz vibrato + tremolo (the pea trill), 8 ms / 25 ms fades = one 0.15 s blast; two blasts with a 0.08 s gap, loudnorm -16 LUFS, mono (`ffmpeg -filter_complex "[0:a]atrim=0:0.6,asetpts=PTS-STARTPTS,atempo=0.5,atempo=0.5,atrim=0:0.3,asetrate=88200,aresample=44100,highpass=f=1200,vibrato=f=28:d=0.25,tremolo=f=28:d=0.45,afade=t=in:st=0:d=0.008,afade=t=out:st=0.125:d=0.025,pan=mono\|c0=0.5*c0+0.5*c1,asplit=2[b1][b2];anullsrc=r=44100:cl=mono,atrim=0:0.08[g];[b1][g][b2]concat=n=3:v=0:a=1,loudnorm=I=-16:TP=-1.5:LRA=7"`) | 2026-11-15 WK-131 |

## Kenney (kenney.nl) — Creative Commons Zero (CC0 1.0), http://creativecommons.org/publicdomain/zero/1.0/
Downloaded 2026-11-14 from the official pack pages; files copied verbatim, renamed with a `kenney_` prefix.

| File(s) | Pack (version) | Source page | Use (AudioManager key) |
|---|---|---|---|
| `kenney_impactPunch_medium_000..004.ogg` | Impact Sounds (1.0) | https://kenney.nl/assets/impact-sounds | `ball_hit` — ball touch "thwock", pitch/volume by impact speed |
| `kenney_impactSoft_heavy_000..001.ogg` | Impact Sounds (1.0) | https://kenney.nl/assets/impact-sounds | `ball_body` — low body thump layered under hard touches / power shots |
| `kenney_impactPunch_heavy_000/002/004.ogg` | Impact Sounds (1.0) | https://kenney.nl/assets/impact-sounds | `ball_power` — super/power-shot strike |
| `kenney_impactPlank_medium_000..002.ogg` | Impact Sounds (1.0) | https://kenney.nl/assets/impact-sounds | `tile_crack` — dry crack when a Dropshot floor tile CRACKS (1st hit); also `super_locked` (WK-20e Brawl spawn-truce dry click: a super press dropped while spawn-protected, pitched x1.6 at -11 dB) |
| `kenney_impactWood_medium_000..001.ogg` | Impact Sounds (1.0) | https://kenney.nl/assets/impact-sounds | `tile_break_body` — low knock layered under the tile-break crunch; also `gate_clonk` (WK-131 kickoff-gate block, pitched x1.25 x 0.9-1.15); also `wall_tok` (WK-175c 2026-11-16: the blocked-wall "tok" under the WK-175 WR refund gate, pitched x0.8 = a dull ~120 Hz knock, SFX bus) |
| `kenney_jingles_SAX02.ogg` | Music Jingles | https://kenney.nl/assets/music-jingles | `goal_red` — rising sax run (528 -> 937 Hz) for a RED goal/point |
| `kenney_jingles_SAX10.ogg` | Music Jingles | https://kenney.nl/assets/music-jingles | `goal_blue` — rising sax run (592 -> 786 Hz) for a BLUE goal/point |
| `kenney_jingles_SAX07.ogg` | Music Jingles | https://kenney.nl/assets/music-jingles | `own_goal` — descending "wah-wah-wah-waaah" sax for an OWN GOAL |

Pack licence text (both packs): "License: (Creative Commons Zero, CC0) ... This content is free to use in personal,
educational and commercial projects. Support us by crediting Kenney or www.kenney.nl (this is not mandatory)".

## freesound.org — Creative Commons Zero (CC0 1.0), http://creativecommons.org/publicdomain/zero/1.0/
WK-53 goat bleats. Each source page was checked on 2026-11-15 and shows CC0 1.0 as its only licence. The source is the
freesound HQ preview (`https://cdn.freesound.org/previews/<id/1000>/<id>_<user-id>-hq.ogg`). One bleat was cut from each
preview, high-passed and loudness-matched (~-16 dBFS active RMS, peak <= -1.2 dBFS); pogo/puff/vex also got denoise and a
-5 dB shelf above 4 kHz. The `bleat_ghost_*` variants add a band-limit (280 Hz-2.6 kHz), a 5.5 Hz vibrato and a 4-tap echo
tail. AudioManager adds +3 semitones at playback (spec wk37a §9). Reproduce with `tools/audio/render_bleats.sh`.

| File(s) | Source sound (author) | Cut from preview | Use (AudioManager key) |
|---|---|---|---|
| `bleat_butch.ogg`, `bleat_ghost_butch.ogg` | https://freesound.org/people/Kinoton/sounds/581240/ "Single Goat Bleating 2x" (Kinoton) | 0.36-1.12 s (bleat 1) | `bleat_butch` / `bleat_ghost_butch` — BUTCH (blue), deep adult |
| `bleat_billy.ogg`, `bleat_ghost_billy.ogg` | https://freesound.org/people/Kinoton/sounds/581240/ (Kinoton) | 2.11-2.88 s (bleat 2, tremolo) | `bleat_billy` / `bleat_ghost_billy` — BILLY (orange) |
| `bleat_vex.ogg`, `bleat_ghost_vex.ogg` | https://freesound.org/people/satoristudios3/sounds/677220/ "Nigerian Dwarf Buck Goat" (satoristudios3) | 0.10-0.80 s | `bleat_vex` / `bleat_ghost_vex` — VEX (purple), pulsed buck |
| `bleat_ziggy.ogg`, `bleat_ghost_ziggy.ogg` | https://freesound.org/people/saha213131/sounds/691476/ "goat2.mp3" (saha213131) | 0.03-0.70 s | `bleat_ziggy` / `bleat_ghost_ziggy` — ZIGGY (green), clean "meeh" |
| `bleat_pogo.ogg`, `bleat_ghost_pogo.ogg` | https://freesound.org/people/jsbarrett/sounds/200333/ "Baby goat bleating" (jsbarrett) | 1.40-2.10 s | `bleat_pogo` / `bleat_ghost_pogo` — POGO (pink), kid |
| `bleat_puff.ogg`, `bleat_ghost_puff.ogg` | https://freesound.org/people/jsbarrett/sounds/200333/ (jsbarrett) | 4.86-5.45 s | `bleat_puff` / `bleat_ghost_puff` — PUFF (yellow), smallest kid |

## WK-116 PRESSURE NETS crowd loops — derived only from files already listed above (no new source audio)
Rendered by `python tools/audio/render_wk116_crowd.py` (numpy + ffmpeg, fixed RNG seeds, deterministic). Licences follow the sources.

| File | Derived from | How | Use (AudioManager key) |
|---|---|---|---|
| `crowd_murmur_loop.ogg` | `rewardCheer.mp3` (owner library, see above) | 40 grains of the sustained cheer (0.10-2.20 s), 0.7-1.3 s each, pitch 0.80-1.00, half reversed, Hann windowed, overlap-added on a circular 6.0 s buffer; band-limited 180 Hz-2.6 kHz in the frequency domain (seamless loop); -18 LUFS, peak -1 dBFS, mono | WK-116 crowd murmur bed (anticipation swell +6 dB, held until the goal) |
| `crowd_clap_loop.ogg` | `kenney_impactPlank_medium_000..002.ogg` (Kenney, CC0) | 8 crowd claps in 4.0 s (120 BPM, beats 1/3 accented), each 14 plank cracks cut to 90 ms with an 18 ms decay, pitched x1.7-2.4, onsets ~N(0, 11 ms); 700 Hz-7 kHz band; 0.3 s decaying-noise room tail convolved circularly; tanh soft-clip; -18 LUFS, peak -1 dBFS, mono | WK-116 step-2 clap-chant loop (until the goal) |

WK-116 one-shots reuse listed files at playback: `pressure_ka` = `kenney_impactWood_medium_*` pitched x1.25-1.5, `pressure_chunk` =
`kenney_impactPunch_heavy_*` pitched x0.62-0.78, `pressure_slam` = `slam.mp3` x0.7, `pressure_ooh` = `rewardCheer.mp3` x0.74.

## WK-163 KO sting — derived from files already in the repo (no download, no synthesis). Licences follow the sources.
Rendered by `python tools/audio/render_ko_sting.py` (numpy/scipy + ffmpeg, deterministic).

| File | Derived from | How | Use (AudioManager key) |
|---|---|---|---|
| `ko_sting.ogg` | `crunch.mp3` (owner library, see above) + `assets/placeholder/newplatformer/Sounds/sfx_disappear.ogg` and `sfx_throw.ogg` (Kenney **New Platformer Pack 1.1**, CC0 1.0, https://kenney.nl/assets/new-platformer-pack; pack `License.txt` in `assets/placeholder/newplatformer/`) | crack = crunch x1.12, 160 Hz HPF, 0-0.10 s then faded, peaks limited 8 dB; vanish = sfx_disappear + sfx_throw (-9 dB), +4 dB gain ramp to 0.3 s, tanh drive 2.0, -2.5 dB under the crack; 120 Hz HPF, cosine fade 0.38-0.55 s, limited, peak -1.2 dBFS; 0.55 s mono 44.1 kHz Vorbis q6 | `ko_sting` — WK-163 brawl KO attack layer over the `death` pop (Stingers bus) |

- `slam_tight.ogg` (WK-165, 2026-11-15): `slam.mp3` with its 0.12 s leading silence trimmed (`ffmpeg -af atrim=start=0.12,asetpts=PTS-STARTPTS -c:a libvorbis -q:a 6`). Same source/licence as slam.mp3.
- `super_launch.ogg` (CD5-02, 2026-11-16): the owner library's `fire_missile.mp3` (`D:\Dropbox\MyGames\SamuraiRobot2.0\assets\sounds\fx`, owner-approved source, see the top of this file) with its 0.17 s leading silence trimmed, a 40 ms tail fade, -3.5 dB so the Vorbis encode stays under 0 dBTP (peak -0.8 dBFS), mono (`ffmpeg -af "atrim=start=0.170,asetpts=PTS-STARTPTS,afade=t=out:st=0.66:d=0.04,volume=-3.5dB" -ac 1 -c:a libvorbis -q:a 6`). No other processing. Use: `super_launch`, the bright rocket-launch front layer of the super (Stingers bus) over the `explosion_boss` rumble + `slam_tight` crack.

## WK-169c SHOWDOWN stings (2026-11-16) — derived from files already listed above (no download, no synthesis). Licences follow the sources.
Rendered by `python tools/audio/render_wk169c_showdown.py` (numpy/scipy + ffmpeg, deterministic). Pitch = plain resampling.

| File | Derived from | How | Use (AudioManager key) |
|---|---|---|---|
| `golden_bell.ogg` | `pickup_bubble.mp3` (owner library) | two strikes 110 ms apart: x2.0 (+12 st) then x2.67 (+17 st) at -1 dB, each tail cosine-faded 0.10-0.22 s after its onset; 150 Hz HPF; peak -1 dBFS; 0.36 s mono 44.1 kHz Vorbis q6 | `golden_bell` — WK-169c golden telegraph "ding-ding" (Stingers) |
| `golden_collect.ogg` | `pullOutItem.mp3` + `pickup_bubble.mp3` (owner library) | pullOutItem as is + pickup_bubble x1.335 (+5 st) at -2 dB, together; 80 Hz HPF; cosine fade 0.45-0.60 s; peak -1 dBFS; mono | `golden_collect` — WK-169c gold collect sting (Stingers) |
| `golden_pfff.ogg` | `woosh.mp3` (owner library) | x0.667 (-7 st), cut to 0.30 s with a 60 ms cosine fade; peak -1 dBFS; mono | `golden_pfff` — WK-169c golden-tank-end deflate (SFX) |

WK-169c entry / step cues reuse listed files at playback: the WK-116 `pressure_ka` (`kenney_impactWood_medium_*` x1.5) then `pressure_chunk`
(`kenney_impactPunch_heavy_*` x0.78) 70 ms later; steps 2 / 3 = a single `pressure_chunk` x0.73 / x0.68. The held-UB deny is the WK-20e `super_locked` click.

## WK-45 UI sounds (2026-11-20) — Kenney (kenney.nl), Creative Commons Zero (CC0 1.0), http://creativecommons.org/publicdomain/zero/1.0/
Downloaded 2026-11-20 from the official pack pages (the page's own "Continue without donating" link): **Interface Sounds (1.0)**,
https://kenney.nl/assets/interface-sounds, and **Music Jingles**, https://kenney.nl/assets/music-jingles (the pack the SAX goal stingers
above came from). Both packs' `License.txt`: "License: (Creative Commons Zero, CC0) http://creativecommons.org/publicdomain/zero/1.0/ ...
free to use in personal, educational and commercial projects". The zips are not committed. Rendered by
`python tools/audio/render_wk45_ui.py --ui <Interface Sounds/Audio> --jingles <Music Jingles/Audio>` (deterministic): mono 44.1 kHz,
leading samples under -45 dBFS cut (2 ms fade-in when cut), trailing under -60 dBFS cut (8 ms fade-out), peak -1 dBFS, Vorbis q6.
No other processing, no synthesis. Levels are set at playback (`AudioManager.UI_SFX`).

| File | Source file (pack) | Use (AudioManager key) |
|---|---|---|
| `kenney_ui_select_002.ogg` | `select_002.ogg` (Interface Sounds) | `ui_move` — focus / carousel step, soft woody tock |
| `kenney_ui_drop_002.ogg` | `drop_002.ogg` (Interface Sounds) | `ui_confirm` — confirm pop |
| `kenney_ui_back_002.ogg` | `back_002.ogg` (Interface Sounds) | `ui_back` — back / un-ready / leave, low boop |
| `kenney_ui_error_007.ogg` | `error_007.ogg` (Interface Sounds) | `ui_deny` — buzz |
| `kenney_ui_confirmation_001.ogg` | `confirmation_001.ogg` (Interface Sounds) | `ui_join` — rising chime, pitched by P-slot (0/+2/+4/+7 st) |
| `kenney_ui_pluck_001.ogg` | `pluck_001.ogg` (Interface Sounds) | `ui_hold_tick` — hold-to-confirm / hold-to-exit rising ticks |
| `kenney_ui_toggle_001.ogg` | `toggle_001.ogg` (Interface Sounds) | `ui_value` — a value changed (stepper / toggle / slider / CPUs / rule) |
| `kenney_ui_open_002.ogg`, `kenney_ui_close_002.ogg` | `open_002.ogg`, `close_002.ogg` (Interface Sounds) | `ui_card_flip` — lobby RULES panel flip over / back |
| `kenney_ui_maximize_009.ogg`, `kenney_ui_minimize_009.ogg` | `maximize_009.ogg`, `minimize_009.ogg` (Interface Sounds) | `ui_pause` / `ui_resume` |
| `kenney_jingles_STEEL09.ogg` | `Steel jingles/jingles_STEEL09.ogg` (Music Jingles) | `ui_all_ready` — READY TO FIGHT! sting |
| `ui_ready_stamp.ogg` | DERIVED: `kenney_impactPunch_medium_001.ogg` (Impact Sounds, listed above) x1.12 resample, onset-aligned, 0.22 s with a cosine fade 0.14-0.22 s, + Interface Sounds `toggle_001.ogg` at -8 dB on the onset | `ui_ready` — rubber-stamp "ka-THUNK" (AudioManager layers that goat's `bleat_*` from the freesound table above) |
| `ui_ping_note.ogg` | DERIVED (WK-200, 2026-11-20): the first note (0-54 ms, ~400 Hz) of the in-repo `kenney_ui_confirmation_001.ogg` above, 16 ms cosine fade-out, peak -1 dBFS (`python tools/audio/render_wk200_ping.py`) | `ui_ping` — lobby "that's me" blip, played at that seat's `ui_join` pitch |

## WK-183 refuel ding (2026-11-16) — SYNTHESIZED in-house (no source audio, no download). Self-made; no third-party licence.
Rendered by `python tools/audio/render_wk183_refuel_ding.py` (numpy/scipy + ffmpeg, deterministic). Synthesized because every short
bright blip already here carries another meaning (pickup_bubble = powerup pickup / golden bell, pickup_health = heal, btnClick = UI).

| File | Made from | How | Use (AudioManager key) |
|---|---|---|---|
| `refuel_ding.ogg` | sine partials only | glug 0-48 ms (sine swept 240 -> 560 Hz + 25 % 2nd harmonic, -4 dB) + ding from 30 ms (G6 1568 Hz bell partials x1 / x2.76 / x5.40, exp decay tau 26 / 14 / 8 ms); cosine fade 85-110 ms; 150 Hz HPF; peak -1 dBFS; 0.11 s mono 44.1 kHz Vorbis q6 | `refuel_ding` — WK-183 sports fuel-arc refund tick (SFX bus, -16.5 dB = 10 dB under a mid ball touch, +0..+5 st with the fuel gained, <= 1 per 0.15 s per goat) |

## WK-48 dry-tank sputter (2026-11-20) — derived from a file already listed above (no download, no synthesis). Licence follows the source.

| File | Derived from | How | Use (AudioManager key) |
|---|---|---|---|
| `jet_sputter.ogg` | `coke_blast.mp3` (owner library: the live jetpack thrust loop) | `python tools/audio/render_wk48_sputter.py`: resampled x0.85, three chopped bursts (34 / 28 / 85 ms at 0 / 68 / 150 ms, 0 / -4 / -2 dB, 2 ms attack, exp decay), 260 Hz - 1.1 kHz band-pass (clear of the refuel ding's 1-2 kHz core and the wall tok's < 250 Hz knock), 20 ms tail, peak -1 dBFS; 0.26 s mono 44.1 kHz Vorbis q6 | `jet_sputter` — WK-48 "pt-pt-pfff" when a goat thrusts (or holds boost dry) below the super minimum (SFX bus, quiet, per-goat + CPU-wide rate limits, <= 2 voices) |

## WK-266b mine warning blip (2026-12-07) — derived from files already listed in this document (no download, no new generation, no synthesis). Licences follow the sources.

| File | Derived from | How | Use (AudioManager key) |
|---|---|---|---|
| `mine_beep.ogg` | `countdown_beep.mp3` (owner library) | `python tools/audio/render_wk266b_mine_beep.py`: first 90 ms only, 2 ms raised-cosine fade-in, raised-cosine fade-out 50-90 ms, stereo kept, no gain change, Vorbis q6 (0.087 s as decoded). Same tone as the countdown beep (759 Hz square-ish, partials 1.5 / 2.3 / 3.8 kHz; whole-file centroid 1.7 kHz), without the 0.3 s decay tail | `mine_beep` (CLASSIC set) — the Bomb.gd telegraph beep (`Tuning.bomb_beep_key`), pitch 1.4 -> 2.0 = 64 -> 45 ms per beep |
| `el_mine_beep.ogg` | the raw ElevenLabs take behind `el_countdown.ogg` (P6 g1 #2, `Single_bright_glocke_#2-1795239201797.wav`; ElevenLabs terms below apply) | same script: the `el_countdown.ogg` chain (mono, 300 Hz HPF, +39.57 dB) with the length 0.25 -> 0.09 s and the tail fade 0.17+0.08 -> 0.05+0.04 s, Vorbis q6 (0.087 s, peak -5.0 dBFS, centroid 1.6 kHz) | `mine_beep` NEW-set alt (`Tuning.aud3_new_sfx`, offset -0.1 dB as `el_countdown`) |

## ElevenLabs Sound Effects (Starter plan)
Generated 2026-11-21 (SFX batch 1 of docs/specs/audio_elevenlabs_plan_2026-11-21.md, top-15 list in
docs/audit/2026-11-21_audio_inventory_elevenlabs.md §4) in the ElevenLabs web UI https://elevenlabs.io/app/sound-effects under the
owner's **Starter** plan (paid; confirmed on https://elevenlabs.io/app/subscription the same day).
- **Terms:** https://elevenlabs.io/sound-effects-terms ("Last updated 09 October 2026"), Exhibit 4. Use in games is allowed under a plan
  with commercial use **only combined with other material**: these files ship inside the game build only. **Never publish the raw or
  processed files on their own** (no standalone SFX pack, sample library or soundboard). No attribution required on paid plans.
- **Not wired yet.** Every file below is an A/B *alternative* (`el_` prefix); nothing in AudioManager points at them. Default stays
  legacy until the owner's listen check (plan §3; the SFX A/B switch is a separate programmer task).
- **UI settings (verified in the UI 2026-11-21):** model **SFX v3** (SFX v2 also offered); duration Auto or 0.5-30.0 s in 0.1 s steps;
  prompt influence 0-100 % in 1 % steps; loop toggle (Off unless noted); "automatically improve short or unclear prompts" set **Off**
  (prompts below are verbatim); each generation returns **4 variants**; download menu offers MP3 44.1 kHz or **WAV 48 kHz** (used:
  16-bit stereo PCM). Cost seen in the UI: 0.5-0.7 s = 8 credits, 1.0 s = 12, 1.5 s = 20, 2.0 s = 28, 3.0 s = 40, 8.0 s loop = 108 per
  generation (4 variants). Batch total 647 credits (4,200 -> 4,847 of 47,050 used).
- **Account note:** the Sound Effects page showed "Generations may be shared to Explore page for other users to download" (an account
  setting, On during this batch; not changed by the studio, flagged to the owner).
- **Raw takes:** `tools/out/audio_raw/sfx_b1/` (gitignored), 148 WAVs from 37 generations, named `<item>_g<generation>_<ElevenLabs file name>`.
- **Processing (one ffmpeg pass per file from the raw WAV; the Vorbis q6 encode is the only lossy step):** cut at the onset (first sample
  within 30 dB of the take's peak, minus 2 ms; or a fixed start where noted), soxr resample to 44.1 kHz (optionally via `asetrate` = a
  plain-resampling pitch/length change), mono (`pan` 0.5/0.5) for one-shots, high-pass (and a low-pass where noted), 2 ms raised-cosine
  fade-in, hard length, raised-cosine (`hsin`) tail fade, `volume` to the level target, and where the target needs it a lookahead
  `alimiter` (sample ceiling -2 dBFS; -2.3 for `el_ko_03`) with the gain reduction capped per family. The gain was found by rendering the
  same chain to float WAV and metering it, then encoding once. Loops: the whole raw is resampled/filtered first, then the audit §4 loop
  recipe (head 0..X faded in + the audio just past the loop end faded out, equal-power `qsin`, X = 0.25 s) on whole bars.
- **Measured** on the decoded Ogg as Godot plays it: stereo files per channel, mono counted dual-mono, never downmixed; `M` = max 400 ms
  momentary LUFS, `LK50` = max 50 ms, `TP` = ffmpeg `ebur128=peak=true`, centroid = whole-file power-spectrum centroid. Durations are
  the container's sample counts at 44.1 kHz.

Prompts (verbatim, as typed; all SFX v3, loop Off unless noted, auto-improve Off):

| ID | Prompt | Settings |
|---|---|---|
| P1b | "Bright high-pitched cartoon spring boing, a stiff metal toy spring twanging once with a quick upward pitch bend, crisp instant attack, light and bouncy, no low thump, dry, close-mic, no reverb, no music" | 0.5 s, influence 40 % |
| P2 | "Cartoon knockout: a fat rubber balloon popping with a sharp crack, a squeaky rubber-toy yelp, then a sparkly star-burst twinkle trailing off, comedic and punchy, dry, no voice, no music" | 1.0 s, influence 55 % |
| P3 | "Squishy rubber toy smacking into another rubber toy, meaty cartoon thwack with a plastic slap on top, very short, dry, no reverb" | 0.5 s, influence 45 % |
| P3b | "Short cartoon smack of two rubber toys colliding, a bright plastic slap with a springy rubbery thwack, snappy instant attack, no deep boom, very short, dry, no reverb" | 0.5 s (gen 3) / 0.7 s (gen 4), influence 45 % |
| P4 | "Heavy cartoon body slam, a big rubber ball hitting hard, deep thump with a bright plastic crack on the attack, short tail, dry" | 0.6 s, influence 45 % |
| P5 | "Toy cork popgun firing with a bright springy boing and a short party-horn toot, celebratory starting signal, dry" | 1.0 s, influence 50 % |
| P6 | "Single bright glockenspiel note, short, dry, toy-like, no reverb" | 0.5 s, influence 60 % |
| P7b | "Toy rocket fuse charging up, a slide whistle rising slowly and steadily from a low hum to a mid-pitched whistle over two seconds, soft fizz underneath, getting louder until the very end, stops at its peak with no explosion, dry" | 2.0 s, influence 60 % |
| P8 | "Small stadium crowd erupts in a joyful cheer and applause after a goal, then dies down" | 3.0 s, influence 40 % |
| P9 | "Crowd gasps 'ooooh' at a near miss, short, no cheering" | 1.0 s, influence 40 % |
| P10 | "Crowd groans 'awww' in sympathetic disappointment, short" | 1.5 s, influence 40 % |
| P11 | "Excited stadium crowd murmur in anticipation, steady, no distinct words, no cheering peaks" | 8.0 s, loop On, influence 50 % |
| P12 | "Stadium crowd clapping in unison at a steady 120 BPM with a rhythmic wordless chant" | 8.0 s, loop On, influence 50 % |
| P13 | "Rubber playground ball kicked hard, hollow springy thwock with a bright slap, very short, dry" | 1.0 s, influence 45 % |
| P14 | "Powerful rubber ball blast-kick, deep hollow boom with a sharp crack on the attack, short, dry" | 1.0 s, influence 45 % |
| P15 | "Soft heavy thump of a big rubber ball, short, low" | 1.0 s, influence 45 % |
| P16 | "Referee pea whistle, two short sharp blasts, tweet-tweet, outdoors, dry, no crowd" | 1.0 s, influence 60 % |
| P17 | "Rubber squeaky toy squeezed once, short comic squeak" | 0.5 s, influence 50 % |
| P18 | "Rubber squeaky toy squeezed hard, strained squeal with a soft crumple" | 0.5 s, influence 50 % |
| P19 | "Bright sparkly chime with a soft bubbly pop, magical restore, short" | 0.5 s, influence 50 % |

| File | Replaces (alt for key) | Date | Prompt | Take (generation #variant) / raw | Length | Ch | M | LK50 | TP | Centroid Hz | Limiter GR dB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `el_ball_body_01.ogg` | `ball_body` alt | 2026-11-21 | P15 | g1 #2 / `Soft_heavy_thump_of__#2-1795240257718.wav` | 0.450 s | mono | -18.7 | -9.9 | -2.0 | 303 | 3.0 |
| `el_ball_body_02.ogg` | `ball_body` alt | 2026-11-21 | P15 | g1 #1 / `Soft_heavy_thump_of__#1-1795240257716.wav` | 0.450 s | mono | -19.2 | -10.5 | -1.9 | 144 | 3.0 |
| `el_ball_hit_01.ogg` | `ball_hit` alt | 2026-11-21 | P13 | g3 #2 / `Rubber_playground_ba_#2-1795240088622.wav` | 0.200 s | mono | -21.6 | -12.6 | -1.8 | 886 | 3.0 |
| `el_ball_hit_02.ogg` | `ball_hit` alt | 2026-11-21 | P13 | g3 #3 / `Rubber_playground_ba_#3-1795240088623.wav` | 0.200 s | mono | -22.6 | -13.6 | -2.1 | 707 | 3.0 |
| `el_ball_hit_03.ogg` | `ball_hit` alt | 2026-11-21 | P13 | g2 #4 / `Rubber_playground_ba_#4-1795240032611.wav` | 0.200 s | mono | -24.8 | -15.9 | -2.0 | 695 | 3.0 |
| `el_ball_hit_04.ogg` | `ball_hit` alt | 2026-11-21 | P13 | g2 #1 / `Rubber_playground_ba_#1-1795240032607.wav` | 0.200 s | mono | -20.6 | -11.6 | -1.9 | 622 | 3.0 |
| `el_ball_hit_05.ogg` | `ball_hit` alt | 2026-11-21 | P13 | g3 #4 / `Rubber_playground_ba_#4-1795240088625.wav` | 0.200 s | mono | -22.2 | -13.2 | -2.0 | 514 | 3.0 |
| `el_ball_power_01.ogg` | `ball_power` alt | 2026-11-21 | P14 | g1 #1 / `Powerful_rubber_ball_#1-1795240137966.wav` | 0.450 s | mono | -20.2 | -11.2 | -1.6 | 795 | 3.0 |
| `el_ball_power_02.ogg` | `ball_power` alt | 2026-11-21 | P14 | g1 #2 / `Powerful_rubber_ball_#2-1795240137968.wav` | 0.450 s | mono | -22.3 | -13.4 | -1.7 | 583 | 3.0 |
| `el_ball_power_03.ogg` | `ball_power` alt | 2026-11-21 | P14 | g2 #2 / `Powerful_rubber_ball_#2-1795240188023.wav` | 0.450 s | mono | -22.0 | -13.0 | -1.8 | 773 | 3.0 |
| `el_bounce_01.ogg` | `bounce` alt | 2026-11-21 | P1b | g3 #2 / `Bright_high-pitched__#2-1795238515420.wav` | 0.400 s | mono | -15.4 | -8.9 | -2.6 | 1497 | 0 |
| `el_bounce_02.ogg` | `bounce` alt | 2026-11-21 | P1b | g3 #1 / `Bright_high-pitched__#1-1795238515418.wav` | 0.375 s | mono | -16.6 | -8.8 | -2.2 | 1445 | 0 |
| `el_bounce_03.ogg` | `bounce` alt | 2026-11-21 | P1b | g4 #3 / `Bright_high-pitched__#3-1795238588023.wav` | 0.400 s | mono | -14.7 | -8.8 | -2.7 | 1471 | 0 |
| `el_bounce_04.ogg` | `bounce` alt | 2026-11-21 | P1b | g3 #3 / `Bright_high-pitched__#3-1795238515422.wav` | 0.400 s | mono | -15.1 | -8.8 | -2.2 | 1629 | 0.1 |
| `el_countdown.ogg` | `countdown` alt ("3"/"2") | 2026-11-21 | P6 | g1 #2 / `Single_bright_glocke_#2-1795239201797.wav` | 0.250 s | mono | -14.1 | -7.8 | -5.0 | 1603 | 0 |
| `el_countdown_final.ogg` | `countdown_final` alt ("1") | 2026-11-21 | P6 | g1 #2 / `Single_bright_glocke_#2-1795239201797.wav` | 0.250 s | mono | -14.0 | -7.5 | -5.3 | 2383 | 0 |
| `el_crowd_aww.ogg` | `own_goal_groan` alt | 2026-11-21 | P10 | g1 #1 / `Crowd_groans_'awww'__#1-1795239717445.wav` | 1.400 s | mono | -13.1 | -11.2 | -4.2 | 869 | 0 |
| `el_crowd_chant_loop.ogg` | `crowd_clap_loop` alt (loop) | 2026-11-21 | P12 | g1 #2 / `Stadium_crowd_clappi_#2-1795239872545.wav` | 6.000 s | stereo | -13.0 | -11.5 | -1.4 | 1233 | 0 |
| `el_crowd_cheer.ogg` | `goal_crowd` / `match_win` crowd alt | 2026-11-21 | P8 | g1 #1 / `Small_stadium_crowd__#1-1795239600209.wav` | 2.950 s | mono | -10.9 | -9.9 | -3.6 | 935 | 0 |
| `el_crowd_murmur_loop.ogg` | `crowd_murmur_loop` alt (loop) | 2026-11-21 | P11 | g1 #2 / `Excited_stadium_crow_#2-1795239822717.wav` | 6.000 s | stereo | -13.2 | -9.2 | -3.1 | 826 | 0 |
| `el_crowd_ooh.ogg` | `crowd_ooh` (M-1, empty today) / `pressure_ooh` alt | 2026-11-21 | P9 | g1 #1 / `Crowd_gasps_'ooooh'__#1-1795239653464.wav` | 0.950 s | mono | -13.0 | -10.5 | -4.0 | 816 | 0 |
| `el_damage_1.ogg` | `damage_1` alt | 2026-11-21 | P17 | g1 #1 / `Rubber_squeaky_toy_s_#1-1795240457381.wav` | 0.300 s | mono | -19.4 | -14.2 | -9.9 | 2559 | 0 |
| `el_damage_2.ogg` | `damage_2` alt | 2026-11-21 | P18 | g1 #2 / `Rubber_squeaky_toy_s_#2-1795240593182.wav` | 0.450 s | mono | -19.5 | -15.2 | -9.6 | 1375 | 0 |
| `el_go.ogg` | `go` alt | 2026-11-21 | P5 | g1 #1 / `Toy_cork_popgun_firi_#1-1795239072237.wav` | 1.000 s | mono | -10.7 | -7.6 | -2.4 | 1955 | 0 |
| `el_heal.ogg` | `heal` alt | 2026-11-21 | P19 | g1 #3 / `Bright_sparkly_chime_#3-1795240722792.wav` | 0.450 s | mono | -20.0 | -11.9 | -3.0 | 2261 | 0 |
| `el_ko_01.ogg` | `death`+`ko_sting` alt (one designed KO) | 2026-11-21 | P2 | g2 #2 / `Cartoon_knockout_a_f_#2-1795238376332.wav` | 0.800 s | mono | -9.0 | -6.5 | -1.9 | 4899 | 3.8 |
| `el_ko_02.ogg` | `death`+`ko_sting` alt (one designed KO) | 2026-11-21 | P2 | g2 #1 / `Cartoon_knockout_a_f_#1-1795238376331.wav` | 0.800 s | mono | -9.0 | -6.1 | -1.9 | 3499 | 5.6 |
| `el_ko_03.ogg` | `death`+`ko_sting` alt (one designed KO) | 2026-11-21 | P2 | g2 #4 / `Cartoon_knockout_a_f_#4-1795238376334.wav` | 0.800 s | mono | -9.2 | -4.2 | -1.6 | 4501 | 8.0 |
| `el_smash_01.ogg` | `smash` alt | 2026-11-21 | P3 | g1 #1 / `Squishy_rubber_toy_s_#1-1795238654287.wav` | 0.350 s | mono | -21.6 | -12.6 | -2.1 | 1211 | 3.0 |
| `el_smash_02.ogg` | `smash` alt | 2026-11-21 | P3 | g2 #2 / `Squishy_rubber_toy_s_#2-1795238709762.wav` | 0.350 s | mono | -21.9 | -12.9 | -1.9 | 923 | 3.0 |
| `el_smash_03.ogg` | `smash` alt | 2026-11-21 | P3b | g3 #2 / `Short_cartoon_smack__#2-1795238799573.wav` | 0.310 s | mono | -24.8 | -15.8 | -2.0 | 1429 | 3.0 |
| `el_smash_04.ogg` | `smash` alt | 2026-11-21 | P3b | g4 #4 / `Short_cartoon_smack__#4-1795238866550.wav` | 0.350 s | mono | -22.8 | -13.8 | -2.1 | 1585 | 3.0 |
| `el_smash_heavy_01.ogg` | `smash_heavy` alt | 2026-11-21 | P4 | g1 #2 / `Heavy_cartoon_body_s_#2-1795238942113.wav` | 0.500 s | mono | -15.4 | -8.9 | -1.7 | 510 | 2.7 |
| `el_smash_heavy_02.ogg` | `smash_heavy` alt | 2026-11-21 | P4 | g1 #3 / `Heavy_cartoon_body_s_#3-1795238942115.wav` | 0.500 s | mono | -14.4 | -8.7 | -1.8 | 513 | 3.3 |
| `el_super_aim.ogg` | `super_aim` alt | 2026-11-21 | P7b | g3 #3 / `Toy_rocket_fuse_char_#3-1795239505124.wav` | 1.950 s | mono | -11.8 | -9.5 | -7.9 | 1649 | 0 |
| `el_whistle_double.ogg` | `whistle_double` alt | 2026-11-21 | P16 | g1 #2 / `Referee_pea_whistle,_#2-1795240338520.wav` | 0.370 s | mono | -6.3 | -1.2 | -1.8 | 2738 | 3.0 |

ffmpeg command per file (input = the raw WAV in `tools/out/audio_raw/sfx_b1/`, prefixed there with `<item>_g<n>_`):

```
# el_ball_body_01.ogg  (raw: ballbody_g1_Soft_heavy_thump_of__#2-1795240257718.wav)
ffmpeg -i "ballbody_g1_Soft_heavy_thump_of__#2-1795240257718.wav" -af "atrim=start_sample=9605,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=40:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.3:d=0.15:curve=hsin,volume=12.55dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_body_01.ogg
# el_ball_body_02.ogg  (raw: ballbody_g1_Soft_heavy_thump_of__#1-1795240257716.wav)
ffmpeg -i "ballbody_g1_Soft_heavy_thump_of__#1-1795240257716.wav" -af "atrim=start_sample=3569,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=40:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.3:d=0.15:curve=hsin,volume=12.29dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_body_02.ogg
# el_ball_hit_01.ogg  (raw: ballhit_g3_Rubber_playground_ba_#2-1795240088622.wav)
ffmpeg -i "ballhit_g3_Rubber_playground_ba_#2-1795240088622.wav" -af "atrim=start_sample=8504,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.2,afade=t=out:st=0.12:d=0.08:curve=hsin,volume=3.95dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_hit_01.ogg
# el_ball_hit_02.ogg  (raw: ballhit_g3_Rubber_playground_ba_#3-1795240088623.wav)
ffmpeg -i "ballhit_g3_Rubber_playground_ba_#3-1795240088623.wav" -af "atrim=start_sample=9579,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.2,afade=t=out:st=0.12:d=0.08:curve=hsin,volume=3.61dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_hit_02.ogg
# el_ball_hit_03.ogg  (raw: ballhit_g2_Rubber_playground_ba_#4-1795240032611.wav)
ffmpeg -i "ballhit_g2_Rubber_playground_ba_#4-1795240032611.wav" -af "atrim=start_sample=3439,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.2,afade=t=out:st=0.12:d=0.08:curve=hsin,volume=2.27dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_hit_03.ogg
# el_ball_hit_04.ogg  (raw: ballhit_g2_Rubber_playground_ba_#1-1795240032607.wav)
ffmpeg -i "ballhit_g2_Rubber_playground_ba_#1-1795240032607.wav" -af "atrim=start_sample=8482,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.2,afade=t=out:st=0.12:d=0.08:curve=hsin,volume=3.81dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_hit_04.ogg
# el_ball_hit_05.ogg  (raw: ballhit_g3_Rubber_playground_ba_#4-1795240088625.wav)
ffmpeg -i "ballhit_g3_Rubber_playground_ba_#4-1795240088625.wav" -af "atrim=start_sample=2316,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.2,afade=t=out:st=0.12:d=0.08:curve=hsin,volume=4.81dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_hit_05.ogg
# el_ball_power_01.ogg  (raw: ballpow_g1_Powerful_rubber_ball_#1-1795240137966.wav)
ffmpeg -i "ballpow_g1_Powerful_rubber_ball_#1-1795240137966.wav" -af "atrim=start_sample=7719,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.3:d=0.15:curve=hsin,volume=6.86dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_power_01.ogg
# el_ball_power_02.ogg  (raw: ballpow_g1_Powerful_rubber_ball_#2-1795240137968.wav)
ffmpeg -i "ballpow_g1_Powerful_rubber_ball_#2-1795240137968.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.3:d=0.15:curve=hsin,volume=6.30dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_power_02.ogg
# el_ball_power_03.ogg  (raw: ballpow_g2_Powerful_rubber_ball_#2-1795240188023.wav)
ffmpeg -i "ballpow_g2_Powerful_rubber_ball_#2-1795240188023.wav" -af "atrim=start_sample=14653,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.3:d=0.15:curve=hsin,volume=5.14dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ball_power_03.ogg
# el_bounce_01.ogg  (raw: bounce_g3_Bright_high-pitched__#2-1795238515420.wav)
ffmpeg -i "bounce_g3_Bright_high-pitched__#2-1795238515420.wav" -af "atrim=start_sample=178,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=120:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.4,afade=t=out:st=0.25:d=0.15:curve=hsin,volume=3.23dB" -c:a libvorbis -q:a 6 el_bounce_01.ogg
# el_bounce_02.ogg  (raw: bounce_g3_Bright_high-pitched__#1-1795238515418.wav)
ffmpeg -i "bounce_g3_Bright_high-pitched__#1-1795238515418.wav" -af "atrim=start_sample=5364,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=120:poles=2,lowpass=f=3500:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.4,afade=t=out:st=0.25:d=0.15:curve=hsin,volume=10.37dB" -c:a libvorbis -q:a 6 el_bounce_02.ogg
# el_bounce_03.ogg  (raw: bounce_g4_Bright_high-pitched__#3-1795238588023.wav)
ffmpeg -i "bounce_g4_Bright_high-pitched__#3-1795238588023.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=120:poles=2,lowpass=f=3500:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.4,afade=t=out:st=0.25:d=0.15:curve=hsin,volume=7.38dB" -c:a libvorbis -q:a 6 el_bounce_03.ogg
# el_bounce_04.ogg  (raw: bounce_g3_Bright_high-pitched__#3-1795238515422.wav)
ffmpeg -i "bounce_g3_Bright_high-pitched__#3-1795238515422.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=120:poles=2,lowpass=f=3500:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.4,afade=t=out:st=0.25:d=0.15:curve=hsin,volume=11.96dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_bounce_04.ogg
# el_countdown.ogg  (raw: beep_g1_Single_bright_glocke_#2-1795239201797.wav)
ffmpeg -i "beep_g1_Single_bright_glocke_#2-1795239201797.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=300:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.25,afade=t=out:st=0.17:d=0.08:curve=hsin,volume=39.57dB" -c:a libvorbis -q:a 6 el_countdown.ogg
# el_countdown_final.ogg  (raw: beep_g1_Single_bright_glocke_#2-1795239201797.wav)
ffmpeg -i "beep_g1_Single_bright_glocke_#2-1795239201797.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=71918,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=300:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.25,afade=t=out:st=0.17:d=0.08:curve=hsin,volume=39.54dB" -c:a libvorbis -q:a 6 el_countdown_final.ogg
# el_crowd_aww.ogg  (raw: aww_g1_Crowd_groans_'awww'__#1-1795239717445.wav)
ffmpeg -i "aww_g1_Crowd_groans_'awww'__#1-1795239717445.wav" -af "atrim=start_sample=593,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=1.4,afade=t=out:st=1.1:d=0.3:curve=hsin,volume=17.30dB" -c:a libvorbis -q:a 6 el_crowd_aww.ogg
# el_crowd_chant_loop.ogg  (raw: chant_g1_Stadium_crowd_clappi_#2-1795239872545.wav)
ffmpeg -i "chant_g1_Stadium_crowd_clappi_#2-1795239872545.wav" -filter_complex "[0:a]aresample=44100:resampler=soxr:precision=28,highpass=f=80:poles=2,asplit=3[h][m][t];[h]atrim=start_sample=0:end_sample=11025,asetpts=N/SR/TB,afade=t=in:ss=0:ns=11025:curve=qsin[hf];[t]atrim=start_sample=264600:end_sample=275625,asetpts=N/SR/TB,afade=t=out:ss=0:ns=11025:curve=qsin[tf];[hf][tf]amix=inputs=2:normalize=0[seam];[m]atrim=start_sample=11025:end_sample=264600,asetpts=N/SR/TB[mid];[seam][mid]concat=n=2:v=0:a=1,volume=0.48dB[out]" -map "[out]" -c:a libvorbis -q:a 6 el_crowd_chant_loop.ogg
# el_crowd_cheer.ogg  (raw: cheer_g1_Small_stadium_crowd__#1-1795239600209.wav)
ffmpeg -i "cheer_g1_Small_stadium_crowd__#1-1795239600209.wav" -af "atrim=start_sample=303,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=2.95,afade=t=out:st=2.35:d=0.6:curve=hsin,volume=16.72dB" -c:a libvorbis -q:a 6 el_crowd_cheer.ogg
# el_crowd_murmur_loop.ogg  (raw: murmur_g1_Excited_stadium_crow_#2-1795239822717.wav)
ffmpeg -i "murmur_g1_Excited_stadium_crow_#2-1795239822717.wav" -filter_complex "[0:a]aresample=44100:resampler=soxr:precision=28,highpass=f=180:poles=2,lowpass=f=2600:poles=2,asplit=3[h][m][t];[h]atrim=start_sample=77175:end_sample=88200,asetpts=N/SR/TB,afade=t=in:ss=0:ns=11025:curve=qsin[hf];[t]atrim=start_sample=341775:end_sample=352800,asetpts=N/SR/TB,afade=t=out:ss=0:ns=11025:curve=qsin[tf];[hf][tf]amix=inputs=2:normalize=0[seam];[m]atrim=start_sample=88200:end_sample=341775,asetpts=N/SR/TB[mid];[seam][mid]concat=n=2:v=0:a=1,volume=16.54dB[out]" -map "[out]" -c:a libvorbis -q:a 6 el_crowd_murmur_loop.ogg
# el_crowd_ooh.ogg  (raw: ooh_g1_Crowd_gasps_'ooooh'__#1-1795239653464.wav)
ffmpeg -i "ooh_g1_Crowd_gasps_'ooooh'__#1-1795239653464.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.95,afade=t=out:st=0.7:d=0.25:curve=hsin,volume=10.37dB" -c:a libvorbis -q:a 6 el_crowd_ooh.ogg
# el_damage_1.ogg  (raw: hurt1_g1_Rubber_squeaky_toy_s_#1-1795240457381.wav)
ffmpeg -i "hurt1_g1_Rubber_squeaky_toy_s_#1-1795240457381.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=28800,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=150:poles=2,lowpass=f=3500:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.3,afade=t=out:st=0.2:d=0.1:curve=hsin,volume=9.91dB" -c:a libvorbis -q:a 6 el_damage_1.ogg
# el_damage_2.ogg  (raw: hurt2_g1_Rubber_squeaky_toy_s_#2-1795240593182.wav)
ffmpeg -i "hurt2_g1_Rubber_squeaky_toy_s_#2-1795240593182.wav" -af "atrim=start_sample=9478,asetpts=PTS-STARTPTS,asetrate=19200,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=150:poles=2,lowpass=f=3500:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.33:d=0.12:curve=hsin,volume=1.62dB" -c:a libvorbis -q:a 6 el_damage_2.ogg
# el_go.ogg  (raw: go_g1_Toy_cork_popgun_firi_#1-1795239072237.wav)
ffmpeg -i "go_g1_Toy_cork_popgun_firi_#1-1795239072237.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=1,afade=t=out:st=0.75:d=0.25:curve=hsin,volume=0.96dB" -c:a libvorbis -q:a 6 el_go.ogg
# el_heal.ogg  (raw: heal_g1_Bright_sparkly_chime_#3-1795240722792.wav)
ffmpeg -i "heal_g1_Bright_sparkly_chime_#3-1795240722792.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=150:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.45,afade=t=out:st=0.33:d=0.12:curve=hsin,volume=14.04dB" -c:a libvorbis -q:a 6 el_heal.ogg
# el_ko_01.ogg  (raw: ko_g2_Cartoon_knockout_a_f_#2-1795238376332.wav)
ffmpeg -i "ko_g2_Cartoon_knockout_a_f_#2-1795238376332.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.8,afade=t=out:st=0.6:d=0.2:curve=hsin,volume=4.40dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ko_01.ogg
# el_ko_02.ogg  (raw: ko_g2_Cartoon_knockout_a_f_#1-1795238376331.wav)
ffmpeg -i "ko_g2_Cartoon_knockout_a_f_#1-1795238376331.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.8,afade=t=out:st=0.6:d=0.2:curve=hsin,volume=6.96dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ko_02.ogg
# el_ko_03.ogg  (raw: ko_g2_Cartoon_knockout_a_f_#4-1795238376334.wav)
ffmpeg -i "ko_g2_Cartoon_knockout_a_f_#4-1795238376334.wav" -af "atrim=start_sample=265,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.8,afade=t=out:st=0.6:d=0.2:curve=hsin,volume=6.24dB,alimiter=limit=0.7674:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_ko_03.ogg
# el_smash_01.ogg  (raw: smashL_g1_Squishy_rubber_toy_s_#1-1795238654287.wav)
ffmpeg -i "smashL_g1_Squishy_rubber_toy_s_#1-1795238654287.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.35,afade=t=out:st=0.23:d=0.12:curve=hsin,volume=10.28dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_smash_01.ogg
# el_smash_02.ogg  (raw: smashL_g2_Squishy_rubber_toy_s_#2-1795238709762.wav)
ffmpeg -i "smashL_g2_Squishy_rubber_toy_s_#2-1795238709762.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.35,afade=t=out:st=0.23:d=0.12:curve=hsin,volume=12.88dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_smash_02.ogg
# el_smash_03.ogg  (raw: smashL_g3_Short_cartoon_smack__#2-1795238799573.wav)
ffmpeg -i "smashL_g3_Short_cartoon_smack__#2-1795238799573.wav" -af "atrim=start_sample=8461,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.35,afade=t=out:st=0.23:d=0.12:curve=hsin,volume=2.62dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_smash_03.ogg
# el_smash_04.ogg  (raw: smashL_g4_Short_cartoon_smack__#4-1795238866550.wav)
ffmpeg -i "smashL_g4_Short_cartoon_smack__#4-1795238866550.wav" -af "atrim=start_sample=4445,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=80:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.35,afade=t=out:st=0.23:d=0.12:curve=hsin,volume=5.16dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_smash_04.ogg
# el_smash_heavy_01.ogg  (raw: smashH_g1_Heavy_cartoon_body_s_#2-1795238942113.wav)
ffmpeg -i "smashH_g1_Heavy_cartoon_body_s_#2-1795238942113.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=60:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.5,afade=t=out:st=0.35:d=0.15:curve=hsin,volume=10.05dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_smash_heavy_01.ogg
# el_smash_heavy_02.ogg  (raw: smashH_g1_Heavy_cartoon_body_s_#3-1795238942115.wav)
ffmpeg -i "smashH_g1_Heavy_cartoon_body_s_#3-1795238942115.wav" -af "atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=60:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.5,afade=t=out:st=0.35:d=0.15:curve=hsin,volume=6.92dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_smash_heavy_02.ogg
# el_super_aim.ogg  (raw: aim_g3_Toy_rocket_fuse_char_#3-1795239505124.wav)
ffmpeg -i "aim_g3_Toy_rocket_fuse_char_#3-1795239505124.wav" -af "atrim=start_sample=19200,asetpts=PTS-STARTPTS,asetrate=31008,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=180:poles=2,afade=t=in:st=0:d=0.12:curve=hsin,atrim=end=1.95,afade=t=out:st=1.94:d=0.01:curve=hsin,volume=3.79dB" -c:a libvorbis -q:a 6 el_super_aim.ogg
# el_whistle_double.ogg  (raw: whistle_g1_Referee_pea_whistle,_#2-1795240338520.wav)
ffmpeg -i "whistle_g1_Referee_pea_whistle,_#2-1795240338520.wav" -af "atrim=start_sample=3216,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=1000:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.37,afade=t=out:st=0.35:d=0.02:curve=hsin,volume=8.84dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1" -c:a libvorbis -q:a 6 el_whistle_double.ogg
```

### WK-241f goat bleats for the four new goats (2026-11-21) - same plan, terms and UI settings as above
Six generations (SFX v3, 1.5 s, prompt influence 50 %, loop Off, auto-improve Off; 20 credits each = **120 credits**, 4,847 -> 4,967 of
47,050 used). The Explore-sharing notice was still showing ("Generations may be shared to Explore page ...", with a "Disable" link =
sharing On); not changed. Raw takes: `tools/out/audio_raw/bleats_241f/` (gitignored), 24 WAVs (48 kHz 16-bit stereo), named
`<goat>_g<generation>_<ElevenLabs file name>`. **These ARE wired-intent files** (`bleat_<id>` / `bleat_ghost_<id>`, the WK-53 naming), not
`el_` A/B alternates; nothing in AudioManager points at them until the wiring task maps them.

| ID | Prompt (verbatim) | Used? |
|---|---|---|
| B1 | "A single short bored, flat goat bleat, a sigh-like low 'meh' that trails off, real goat, dry close mic, no human voice, no music" | no: all 4 takes ~200 Hz, the same pitch as BUTCH/BILLY, no giggle |
| B2 | "A mischievous cackling goat bleat, a quick stuttering 'meh-heh-heh-heh' like a sneaky giggle, real goat, dry close mic, no human voice, no music" | IMP |
| B3 | "A deep gruff old mountain goat bleat, rough and gravelly, one short low 'baaah', real goat, dry close mic, no human voice, no music" | GRIT |
| B4 | "A loud excited heroic goat bleat shout, a big rising triumphant 'MAAAH!', real goat, dry close mic, no human voice, no music" | CHIVO |
| B5 | "A young female goat gives one flat, bored monotone bleat 'meh.' that suddenly cracks into a quick high giggling bleat, real goat, dry close mic, no human voice, no music" | MOPE (re-roll of B1) |
| B6 | "A very deep, low-pitched bleat from a huge old billy goat, one gruff gravelly 'BAAH' with a rough growling throat, bass-heavy, real goat, dry close mic, no human voice, no music" | no: came back ~300 Hz, no deeper than B3 -> B3 + a baked -5 st resample instead |

Processing = `bash tools/audio/render_bleats_241f.sh tools/out/audio_raw/bleats_241f <out>`: the WK-53 `render_bleats.sh` chain (cut, 2x
high-pass, 8 ms fade-in / 80 ms fade-out, gain to **-16 dBFS active RMS** (ghost -17) by `bleat_active_rms.py`, `alimiter` 0.84, mono
44.1 kHz Vorbis q6; ghost = 280 Hz-2.6 kHz band-limit + 5.5 Hz vibrato + 4-tap echo) plus an explicit `pan` 0.5/0.5 mono downmix, soxr
resample, and for GRIT a plain-resampling pitch drop (`asetrate` 35959 = 48000 x 2^(-5/12): -5 st, 1.33x longer, formant ~620 -> ~470 Hz).
AudioManager adds +3 st to ghosts at playback (unchanged). Measured on the decoded Ogg (mono): act RMS = `bleat_active_rms.py` method,
M / LK50 = `tools/out/wk/AUD-3_scripts/meter.py`, TP = ffmpeg `ebur128=peak=true`, centroid = whole-file power-spectrum centroid,
f0 = read off the harmonic ladder in a 0-900 Hz 8192-pt spectrogram (the auto trackers octave-jump on these rough voices).

| File | Key (for the wiring task) | Prompt | Take / raw (in `bleats_241f/`) | Cut (raw s) | Length | act RMS | M | LK50 | TP | Centroid Hz | f0 Hz | Limiter GR dB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `bleat_mope.ogg` | `bleat_mope` - MOPE (indigo) | B5 | g2 #1 / `mope_g2_A_young_female_goat__#1-1795249895370.wav` | 0.38-1.27 | 0.887 s | -16.1 | -8.7 | -8.0 | -2.4 | 3302 | ~270, flat; harmonics hook up at the end (the "crack") | 0 |
| `bleat_imp.ogg` | `bleat_imp` - IMP (wine) | B2 | g1 #1 / `imp_g1_A_mischievous_cackli_#1-1795249219256.wav` | 0.21-1.20 | 0.987 s | -17.6 | -10.1 | -7.0 | -1.2 | 2639 | ~215 -> ~185; fused "meh-heh" + 3 staccato "heh" (5.7 Hz, ~27 dB deep) | 4.3 |
| `bleat_grit.ogg` | `bleat_grit` - GRIT (pine) | B3 | g1 #1 / `grit_g1_A_deep_gruff_old_mou_#1-1795249377526.wav`, -5 st | 0.68-1.29 | 0.811 s | -16.2 | -11.3 | -9.1 | -3.2 | 786 | ~155 (165 -> 140), rough/gravel | 0 |
| `bleat_chivo.ogg` | `bleat_chivo` - CHIVO (aqua) | B4 | g1 #1 / `chivo_g1_A_loud_excited_heroi_#1-1795249514569.wav` | 0.23-1.24 | 1.010 s | -16.1 | -9.1 | -7.3 | -2.5 | 1786 | ~310 (2nd harmonic ~620 dominant), shallow ~5 dB tremolo | 0 |
| `bleat_ghost_mope.ogg` | `bleat_ghost_mope` | B5 | as `bleat_mope` | - | 1.660 s | -17.5 | -10.4 | -9.4 | -4.2 | 1741 | - | 0 |
| `bleat_ghost_imp.ogg` | `bleat_ghost_imp` | B2 | as `bleat_imp` | - | 1.760 s | -18.3 | -10.6 | -7.6 | -1.6 | 1386 | - | 0.8 |
| `bleat_ghost_grit.ogg` | `bleat_ghost_grit` | B3 | as `bleat_grit` | - | 1.584 s | -17.7 | -12.3 | -10.5 | -3.5 | 736 | - | 0 |
| `bleat_ghost_chivo.ogg` | `bleat_ghost_chivo` | B4 | as `bleat_chivo` | - | 1.780 s | -17.4 | -10.6 | -9.4 | -3.4 | 1202 | - | 0 |

Same measures for the six freesound bleats (for comparison): BUTCH 0.764 s, act -16.0, M -10.2, cent 1765, f0 ~205 (clean, steady); BILLY
0.791 s, -16.2, -10.2, 1414, ~200 (rough tremolo); VEX 0.697 s, -18.0, -12.2, 2905, ~350 (deep 10 Hz pulses); ZIGGY 0.667 s, -16.0, -9.9,
2061, ~548; POGO 0.697 s, -18.4, -12.1, 3362, ~590; PUFF 0.587 s, -20.6, -14.7, 3039, ~520. Pitch order of all ten at file pitch:
GRIT 155 < BILLY 200 ~ BUTCH 205 ~ IMP 215 < MOPE 270 < CHIVO 310 < VEX 350 < PUFF 520 ~ ZIGGY 548 < POGO 590. IMP sits at the
BUTCH/BILLY pitch but is the only staccato voice in that band. MOPE vs CHIVO (~2 st) and CHIVO vs VEX (~2 st) are separated by timbre:
MOPE clean and thin (centroid 3.3 kHz, no tremolo), CHIVO a rough sustained shout (1.8 kHz), VEX deep pulses (2.9 kHz). The four new files
are 0.81-1.01 s, about 0.2 s longer than the six. Not listened to (the studio cannot hear); this is a measurement and spectrogram call.

## OWNER goat-hurt thwap (2026-12-06) — derived only from files already listed above (no download, no new generation, no synthesis)
Owner feedback 2026-12-06: "the sound effects when the goats get hurt are awful, sounds like a weird old man saying oohahhahhwaaa...".
`damage_1` / `damage_2` (EventBus `player_damaged` Lv1 / Lv2, always layered on a qualifying smash) now play these four files in
**both** SFX sets (CLASSIC `AudioManager.SFX` and NEW `Tuning.aud3_new_sfx`, offset 0.0). `enemyHurt_01/02.mp3` and `el_damage_1/2.ogg`
stay on disk, unreferenced.
- **Sources:** two **unused** takes of the ElevenLabs batch-1 prompt **P3b** above (gen 4 variants #2 / #3; `el_smash_04` is variant
  #4 of the same generation), raw WAVs in `tools/out/audio_raw/sfx_b1/` (gitignored), and Kenney Impact Sounds (CC0)
  `kenney_impactPunch_medium_000/001.ogg` (listed in the Kenney table above) as a quiet body layer (-22 dB, 200 Hz HPF) on Lv2 only.
- **Terms:** the files contain ElevenLabs output, so the **ElevenLabs terms above apply** (ship inside the game build only; never publish
  the raw or processed files on their own). The Kenney layer is CC0.
- **Recipe:** per layer cut at the onset (first sample within 30 dB of the take's peak, minus 2 ms), plain-resampling pitch via `asetrate`
  (Lv1 x1.06 / x1.12 = smaller; Lv2 x0.92 / x0.95 / x0.90 = heavier), soxr to 44.1 kHz, mono, HPF 200-300 Hz, LPF 4.5-6 kHz; layers summed
  (`amix normalize=0`), 2 ms fade-in, hard length (Lv1 0.16 s, Lv2 0.26 s), `hsin` tail fade, `volume` to the level target (gain found
  on a float-WAV render and iterated, then encoded once), lookahead `alimiter` -2 dBFS where the peak needed it (GR <= 2.5 dB).
- **Level target:** the replaced keys' M (enemyHurt_01/02 M -19.2 / -19.4). Lv1 sits at the -1 dB edge of that (M -20.0) on purpose: a
  0.16 s slap at equal M has a 5-6 dB hotter 50 ms peak than the 0.6 s moan (LK50 -11 vs -16.5), and damage always rides on a smash that
  plays at >= -6.1 dB (impulse >= 1500 of 2800), so the smash attack stays in front. Call sites unchanged (Lv1 -4 dB, Lv2 -3 dB) except
  `pitch_var` 0.03 (was the 0.06 default).
- **Non-voice check** (`hurtmeter.py`, studio scratch; decoded Ogg, mono): librosa `pyin` 70-1800 Hz, 1024/128 at 22.05 kHz, "voiced" =
  voiced frames within 30 dB of the loudest frame; glide = p10..p90 of voiced f0 in semitones; ACF = share of 30 ms frames with a
  normalised autocorrelation peak >= 0.8 at 80-1000 Hz lags; vowel = energy share 150-700 Hz of 100 Hz-8 kHz; t-30 = peak to -30 dB.
  The old enemyHurt moans read almost unvoiced to pyin (a growl: f0 < 70 Hz, a dominant 280-440 Hz band rising then falling ~6-8 st =
  the "ooh-aah" vowel); el_damage is a steady ~500 Hz voiced tone for 0.25-0.3 s. The new files have zero voiced frames, zero ACF tone.

| File | Key | Layers (in `sfx_b1/` / `assets/sfx/`) | Length | t-30 | M | LK50 | TP | Centroid Hz | Voiced share / longest run | Glide st | ACF | Vowel | Limiter GR dB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `hurt_thwap_1a.ogg` | `damage_1` | P3b g4 #3 x1.06 | 0.157 s | 0.070 s | -20.1 | -11.1 | -1.8 | 2491 | 0.00 / 0 ms | 0.0 | 0.00 | 0.58 | 1.3 |
| `hurt_thwap_1b.ogg` | `damage_1` | P3b g4 #2 x1.06 + g4 #3 x1.12 | 0.157 s | 0.070 s | -20.0 | -11.0 | -1.9 | 1737 | 0.00 / 0 ms | 0.0 | 0.00 | 0.55 | 0 |
| `hurt_thwap_2a.ogg` | `damage_2` | P3b g4 #3 x0.92 + `kenney_impactPunch_medium_000` -22 dB | 0.257 s | 0.110 s | -19.6 | -10.6 | -2.1 | 879 | 0.00 / 0 ms | 0.0 | 0.00 | 0.63 | 2.5 |
| `hurt_thwap_2b.ogg` | `damage_2` | P3b g4 #2 x0.95 + g4 #3 x0.90 + `kenney_impactPunch_medium_001` -22 dB | 0.257 s | 0.080 s | -19.4 | -10.5 | -2.3 | 1214 | 0.00 / 0 ms | 0.0 | 0.00 | 0.57 | 0 |
| *was* `enemyHurt_01.mp3` | CLASSIC `damage_1` | owner library | 0.630 s | 0.455 s | -19.2 | -16.5 | -7.6 | 288 | 0.00 / 0 ms (growl < 70 Hz) | 0.0 (formant drift 8.3) | 0.07 | 0.54 | - |
| *was* `enemyHurt_02.mp3` | CLASSIC `damage_2` | owner library | 0.573 s | 0.415 s | -19.4 | -16.3 | -7.7 | 317 | 0.25 / 46 ms | 0.7 (formant drift 6.2) | 0.05 | 0.48 | - |
| *was* `el_damage_1.ogg` | NEW `damage_1` | P17, -8.8 st | 0.297 s | 0.220 s | -19.4 | -14.2 | -10.0 | 2525 | 0.98 / 244 ms @ 560 Hz | 1.4 (max 3.0) | 0.24 | 0.14 | - |
| *was* `el_damage_2.ogg` | NEW `damage_2` | P18, -15.9 st | 0.447 s | 0.235 s | -19.5 | -15.2 | -9.6 | 1446 | 1.00 / 302 ms @ 478 Hz | 1.8 (max 2.0) | 0.27 | 0.28 | - |

4-hit scramble (Lv1, Lv2, Lv1, Lv2 at 0 / 80 / 160 / 240 ms, pitch 0.97 / 1.03 / 1.01 / 0.98, call-site gains, alternates rotated):
new = 0.49 s total, 0 voiced frames, ACF 0, the envelope falls **23-34 dB** between hits (four separate taps); old enemyHurt = 0.83 s,
a continuous low drone (centroid 125 Hz, dips only 3-4 dB between hits); el_damage = 0.69 s with a 517 ms voiced ~500 Hz tone (261 ms
longest run, 4 st wander), dips 0.5-3.8 dB. Not listened to (the studio cannot hear); this is a measurement call.

ffmpeg command per file (inputs: the raw WAVs from `tools/out/audio_raw/sfx_b1/` with their `smashL_g4_` prefix, and the Kenney files
from this folder):

```
# hurt_thwap_1a.ogg  (volume = M target, limiter GR 1.3 dB)
ffmpeg -i "smashL_g4_Short_cartoon_smack__#3-1795238866549.wav" -filter_complex "[0:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=50880,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,lowpass=f=6000:poles=2,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.160,afade=t=out:st=0.070:d=0.090:curve=hsin,volume=10.44dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1[out]" -map "[out]" -c:a libvorbis -q:a 6 hurt_thwap_1a.ogg
# hurt_thwap_1b.ogg  (volume = M target, limiter GR 0.0 dB)
ffmpeg -i "smashL_g4_Short_cartoon_smack__#2-1795238866547.wav" -i "smashL_g4_Short_cartoon_smack__#3-1795238866549.wav" -filter_complex "[0:a]atrim=start_sample=1459,asetpts=PTS-STARTPTS,asetrate=50880,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,lowpass=f=4500:poles=2[l0];[1:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=53760,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,lowpass=f=6000:poles=2[l1];[l0][l1]amix=inputs=2:normalize=0:duration=longest,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.160,afade=t=out:st=0.070:d=0.090:curve=hsin,volume=8.36dB[out]" -map "[out]" -c:a libvorbis -q:a 6 hurt_thwap_1b.ogg
# hurt_thwap_2a.ogg  (volume = M target, limiter GR 2.5 dB)
ffmpeg -i "smashL_g4_Short_cartoon_smack__#3-1795238866549.wav" -i "kenney_impactPunch_medium_000.ogg" -filter_complex "[0:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=44160,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,lowpass=f=6000:poles=2[l0];[1:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=200:poles=2,volume=-22.00dB[l1];[l0][l1]amix=inputs=2:normalize=0:duration=longest,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.260,afade=t=out:st=0.120:d=0.140:curve=hsin,volume=10.71dB,alimiter=limit=0.7943:attack=1:release=40:level=0:latency=1[out]" -map "[out]" -c:a libvorbis -q:a 6 hurt_thwap_2a.ogg
# hurt_thwap_2b.ogg  (volume = M target, limiter GR 0.0 dB)
ffmpeg -i "smashL_g4_Short_cartoon_smack__#2-1795238866547.wav" -i "smashL_g4_Short_cartoon_smack__#3-1795238866549.wav" -i "kenney_impactPunch_medium_001.ogg" -filter_complex "[0:a]atrim=start_sample=1459,asetpts=PTS-STARTPTS,asetrate=45600,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=300:poles=2,lowpass=f=5000:poles=2[l0];[1:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=43200,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,lowpass=f=6000:poles=2[l1];[2:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=200:poles=2,volume=-22.00dB[l2];[l0][l1][l2]amix=inputs=3:normalize=0:duration=longest,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.260,afade=t=out:st=0.120:d=0.140:curve=hsin,volume=7.80dB[out]" -map "[out]" -c:a libvorbis -q:a 6 hurt_thwap_2b.ogg
```

## OWNER goat-death explosion (2026-12-06) — derived only from files already listed above (no download, no new generation, no synthesis)
Owner feedback 2026-12-06: "okay it seems its actually the sound when people die that sounds ridiculous, just an explosion sound would be
better". Every goat death now plays ONE sound, AudioManager key **`ko_boom`** (3 alternates, `pitch_var` 0.04), in **both** SFX sets
(CLASSIC `AudioManager.SFX`; NEW `Tuning.aud3_new_sfx` maps `ko_boom` to the same files at offset 0.0):
brawl / trials KO, every cause incl. ring-out = `ko_boom` at `KO_BOOM_DB` +1.0 on the **Stingers** bus + the WK-163 KO duck (unchanged);
sports in-court hazard KO = `ko_boom` at `KO_BOOM_SPORTS_DB` -12.0 on SFX. Replaced: `ko_sting` + `death` (= `mm_quickdie.mp3`, CLASSIC)
+ the ring-out `death_whoosh`; NEW set `el_ko_01/02`. `mm_quickdie.mp3`, `ko_sting.ogg`, `el_ko_0*.ogg` stay on disk, unreferenced;
`woosh.mp3` stays for the WK-132 hazard-pass whoosh. The sports out-of-court slide whistle (`sports_fall`, `lower.mp3`) is unchanged.
- **Sources:** (1) the owner library's `explosion_boss.mp3` (the super's rumble; an owner-library mp3, see the top of this file) = the
  BOOM body; (2) two **unused** takes of the ElevenLabs batch-1 prompt **P2** above (generation 1 variants #3 / #4: a bare balloon-pop
  crack, 0 voiced frames; `el_ko_01..03` are generation 2), raw WAVs in `tools/out/audio_raw/sfx_b1/` (gitignored) = the POP on top;
  (3) the owner library's `crunch.mp3` = debris (`ko_boom_01/02`) / an extra bright crack (`ko_boom_03`).
- **Terms:** the files contain ElevenLabs output, so the **ElevenLabs terms above apply** (ship inside the game build only; never publish
  the raw or processed files on their own). The rest is owner-library audio.
- **Recipe (one ffmpeg pass per file, commands below):** pop cut at its onset (first sample within 30 dB of the take's peak, minus
  2 ms), 500 Hz HPF; body = `explosion_boss` from its onset, plain-resampling pitch-up via `asetrate` (x1.20 / x1.32 / x1.10: smaller,
  "toy", and apart from the super's full-size rumble), 110 Hz HPF 24 dB/oct (the source is 74 % 20-60 Hz and clipped near-square),
  2.8-3.2 kHz LPF (the pop owns the top), pre-limited at -9 dBFS (the clipped source's HPF spikes), then an exponential decay (hold
  50-70 ms, then -42..-50 dB/s via `aeval`) and an 8-14 ms delay behind the pop (crack, then boom); crunch pitched x0.90 / x1.08
  (debris: 250 Hz HPF, 12-20 ms late, -9 dB) or x1.18 (700 Hz HPF crack, -6 dB). Layers summed (`amix normalize=0`), 2 ms fade-in, hard
  length 0.90 / 0.85 / 0.95 s, 0.25 s `hsin` tail fade, `volume` +16 / +17 / +15 dB into a **Stingers-shelf-compensated limiter**
  (`highshelf` +3 dB at 3 kHz, `alimiter` -4.5 dBFS / 15 ms release, `highshelf` -3 dB): the bus's own 3 kHz shelf lifts the pop's peaks
  ~4 dB and its -3 dB HardLimiter (80 ms release) then pulled the body down right after the crack; a first cut limited plainly to -2 dBFS
  measured 1.3-1.9 dB under the old KO in engine. Mono 44.1 kHz Vorbis q6.
- **Measured.** File columns on the decoded Ogg (mono): M / S = max 400 ms / 3 s K-weighted, LK50 = max 50 ms, TP = 4x-oversampled
  peak (ffmpeg `ebur128=peak=true` agrees), t-30 = loudest 5 ms to -30 dB, voiced / glide = librosa `pyin` 70-1800 Hz as in the
  goat-hurt section, ">2k lead" = >2 kHz energy in 0-40 ms over 60-400 ms (the pop on top), lo/mid/hi = power share <200 Hz /
  0.2-2 kHz / >2 kHz. **In engine** = a Movie Maker capture (scratch scene, not committed) of each sound alone on its real bus at its
  call-site level (owner's settings.cfg: master 0.95, sfx 0.95 = -0.9 dB on Stingers), M / S / TP / att25 (first 25 ms vs the loudest
  25 ms) of the capture.

| File / event | Length | t-30 | M | S | LK50 | TP | Centroid Hz | lo/mid/hi | >2k lead | Voiced share / f0 / glide | **In engine** @ call: M / S / TP / att25 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `ko_boom_01.ogg` | 0.900 s | 0.47 s | -9.2 | -17.6 | -7.7 | -4.2 | 552 | .38/.56/.06 | +5.3 dB | 0.00 / - / 0.0 st | Stingers +1: **-11.2** / -19.6 / **-3.4** / -2.0 |
| `ko_boom_02.ogg` | 0.850 s | 0.47 s | -9.3 | -17.8 | -8.0 | -4.1 | 574 | .36/.57/.06 | +5.9 dB | 0.05 (35 ms at the 70 Hz floor = rumble) / - / 0.1 st | Stingers +1: **-11.5** / -20.0 / **-3.7** / -2.8 |
| `ko_boom_03.ogg` | 0.950 s | 0.50 s | -9.2 | -17.6 | -7.9 | -4.0 | 585 | .42/.52/.06 | +7.9 dB | 0.00 / - / 0.0 st | Stingers +1: **-11.4** / -19.8 / **-3.8** / -1.3 |
| *was* CLASSIC brawl KO: `ko_sting` -2 + `mm_quickdie` +1 (Stingers; + `woosh` -3 on ring-outs) | 2.0 s | 1.41 s | -9.7 (sum) | -14.7 | -7.7 | -2.5 | 816 | .01/.98/.01 | - | 0.81, run 633 ms / ~420-480 Hz / **13-20 st** (mm_quickdie alone 0.90 / 422 Hz / 19.7 st; ko_sting's "vanish" 20.1 st) | **-11.1** / -16.2 / **-3.4** / -4.1 (ring-out -11.2 / -16.3 / -3.6) |
| *was* NEW brawl KO: `el_ko_01` at -4.9 (Stingers) | 0.80 s | 0.58 s | -9.0 | -17.6 | -6.6 | -1.9 | 4629 | .01/.21/.78 | - | 0.80, run 493 ms / ~1.2 kHz / 5.4 st | -10.4 / -19.1 / -3.9 / -7.7 |
| sports in-court KO: `ko_boom_01` at -12 (SFX) | | | | | | | | | | | -27.0 / -35.5 / -17.9 (*was* `mm_quickdie` at -8: -25.8 / -31.0 / -19.1) |
| bomb `explode` (`explosion_01.mp3`, unchanged) at 0 (SFX) | 0.73 s | 0.27 s | -11.6 | -20.3 | -8.0 | -1.1 | 126 | .92/.08/.01 | (0-40 ms >2 kHz: -29 dB vs KO -18..-20) | - | -21.9 / -30.6 / -8.8 |

S (3 s window) is 3.4-3.8 dB under the old KO by construction: the old KO was a 2.0 s tonal tail, the explosion is over in < 1 s.
Distinctness (1/3-octave spectral-shape distance, first 0.6 s, level-normalised, RMS dB over 25 Hz-8 kHz): ko_boom vs
the bomb `explosion_01` **14.4-14.6 dB** (bomb vs the super's `explosion_boss`: 5.8), vs `explosion_boss` 10.4-11.1, between the three
alternates 1.7-2.2 (they differ mainly in body pitch x1.10 / x1.20 / x1.32 and in the pop: 1.0-1.6 kHz balloon pops vs a crunch crack).
Not listened to (the studio cannot hear); this is a measurement call.

ffmpeg command per file (inputs: the raw WAVs from `tools/out/audio_raw/sfx_b1/`, and `explosion_boss.mp3` / `crunch.mp3` from this folder):

```
# ko_boom_01.ogg  (volume +16.00 dB into the shelf-compensated limiter)
ffmpeg -i "ko_g1_Cartoon_knockout_a_f_#4-1795238105192.wav" -i explosion_boss.mp3 -i crunch.mp3 -filter_complex "[0:a]atrim=start_sample=3466,asetpts=PTS-STARTPTS,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=500:poles=2,volume=-2.00dB[l0];[1:a]atrim=start_sample=3414,asetpts=PTS-STARTPTS,asetrate=52920,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=110:poles=2,highpass=f=110:poles=2,lowpass=f=3000:poles=2,alimiter=limit=0.3548:attack=1:release=30:level=0:latency=1,aeval=val(0)*if(lt(t\,0.060)\,1\,exp(-5.1808*(t-0.060))):c=same,volume=0.00dB,adelay=10[l1];[2:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=43200,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,volume=-9.00dB,adelay=20[l2];[l0][l1][l2]amix=inputs=3:normalize=0:duration=longest,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.900,afade=t=out:st=0.650:d=0.250:curve=hsin,volume=16.00dB,highshelf=f=3000:g=3:t=q:w=0.707,alimiter=limit=0.5957:attack=1:release=15:level=0:latency=1,highshelf=f=3000:g=-3:t=q:w=0.707[out]" -map "[out]" -c:a libvorbis -q:a 6 ko_boom_01.ogg
# ko_boom_02.ogg  (volume +17.00 dB into the shelf-compensated limiter)
ffmpeg -i "ko_g1_Cartoon_knockout_a_f_#3-1795238105189.wav" -i explosion_boss.mp3 -i crunch.mp3 -filter_complex "[0:a]atrim=start_sample=4458,asetpts=PTS-STARTPTS,asetrate=50880,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=500:poles=2,volume=-2.00dB[l0];[1:a]atrim=start_sample=3414,asetpts=PTS-STARTPTS,asetrate=58212,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=110:poles=2,highpass=f=110:poles=2,lowpass=f=3200:poles=2,alimiter=limit=0.3548:attack=1:release=30:level=0:latency=1,aeval=val(0)*if(lt(t\,0.050)\,1\,exp(-5.7565*(t-0.050))):c=same,volume=0.00dB,adelay=8[l1];[2:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=51840,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=250:poles=2,volume=-9.00dB,adelay=12[l2];[l0][l1][l2]amix=inputs=3:normalize=0:duration=longest,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.850,afade=t=out:st=0.600:d=0.250:curve=hsin,volume=17.00dB,highshelf=f=3000:g=3:t=q:w=0.707,alimiter=limit=0.5957:attack=1:release=15:level=0:latency=1,highshelf=f=3000:g=-3:t=q:w=0.707[out]" -map "[out]" -c:a libvorbis -q:a 6 ko_boom_02.ogg
# ko_boom_03.ogg  (volume +15.00 dB into the shelf-compensated limiter)
ffmpeg -i crunch.mp3 -i "ko_g1_Cartoon_knockout_a_f_#4-1795238105192.wav" -i explosion_boss.mp3 -filter_complex "[0:a]atrim=start_sample=0,asetpts=PTS-STARTPTS,asetrate=56640,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=700:poles=2,volume=-6.00dB[l0];[1:a]atrim=start_sample=3466,asetpts=PTS-STARTPTS,asetrate=55200,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=500:poles=2,volume=-5.00dB[l1];[2:a]atrim=start_sample=3414,asetpts=PTS-STARTPTS,asetrate=48510,aresample=44100:resampler=soxr:precision=28,pan=mono|c0=0.5*c0+0.5*c1,highpass=f=110:poles=2,highpass=f=110:poles=2,lowpass=f=2800:poles=2,alimiter=limit=0.3548:attack=1:release=30:level=0:latency=1,aeval=val(0)*if(lt(t\,0.070)\,1\,exp(-4.8354*(t-0.070))):c=same,volume=0.00dB,adelay=14[l2];[l0][l1][l2]amix=inputs=3:normalize=0:duration=longest,afade=t=in:st=0:d=0.002:curve=hsin,atrim=end=0.950,afade=t=out:st=0.700:d=0.250:curve=hsin,volume=15.00dB,highshelf=f=3000:g=3:t=q:w=0.707,alimiter=limit=0.5957:attack=1:release=15:level=0:latency=1,highshelf=f=3000:g=-3:t=q:w=0.707[out]" -map "[out]" -c:a libvorbis -q:a 6 ko_boom_03.ogg
```
