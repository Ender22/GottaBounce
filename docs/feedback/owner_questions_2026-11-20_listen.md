# Owner listen-test list (2026-11-20) — sounds shipped today that only the meters have "heard"

Five minutes with headphones is enough; any "too loud / too quiet / annoying" note becomes a one-number change.
1. **Menu sounds (WK-45/199/200):** move, confirm, back, deny, join (rising P1->P4), READY stamp + bleat, all-ready sting, hold ticks,
   RULES card flip, pause/resume, lobby "that's me" ping. Kenney CC0. Knobs: AudioManager UI_SFX table.
2. **Jetpack sputter (WK-48):** "pt-pt-pfff" when you thrust below the super minimum or hold boost on an empty tank. Human -18 dB,
   CPUs -24 dB. If you can't hear it in a brawl, Tuning.wk48_sfx_db -> -16.
   **2b. Refused super press (WK-232b, 2026-11-21):** press X / K with too little fuel (under the super notch) and the jetpack gives ONE
   low dry cough "phhh" (the sputter file's last burst, pitched down), a dark soot ring + dull-red blink at the nozzle and a tiny shake.
   Try it on FLIGHT SCHOOL 3 SKY LADDER: fly straight up until you sputter, then press X. Human -10 dB, CPUs -16 dB, SFX bus (under the KO /
   super stings). Listen for: is it clearly "nothing lit" and not the wall "tok"; too loud / annoying when mashed (max ~2.5 / s)?
   Measured only at -10: in the Trials mix the cough peaks ~4 dB over the 200-900 Hz bed (thin; -8 would give ~6 dB), and sits ~13-15
   dB under the brawl KO / super windows. Knobs: Tuning.wk232b_sfx_db (spec range -13..-8), wk232b_on = false turns the whole cue off.
3. **Sports end card / court art changes are visual only** — nothing to hear there.
4. **B on the title (WK-211, 2026-11-21):** pressing B / Esc on the bare title now gives the low "deny" buzz (ui_deny) and stays put,
   instead of the "back" boop that went nowhere. B inside the QUIT dialog still closes it with the back boop. Knob: MainMenu.back_sfx().
5. **Gameplay music levels (WK-208, 2026-11-21):** the four gameplay tracks now play at matched loudness. gameplay_2 is -1 dB,
   gameplay_3 -3 dB and gameplay_4 -2.5 dB (gameplay_1 unchanged), because gameplay_3/4 files are ~2.5 LU louder and gameplay_3 crowded
   the KO / super stings. Listen for: does any track now feel too quiet under the action, and do the GO and the KO still read? (Measured
   only: the GO now jumps ~+8 LU out of the quiet between-stage bed on every track, a bigger jump than a KO's +5..+8 out of a busy
   brawl, though the KO is ~6 LU louder in absolute terms.) Knob: Tuning.wk208_music_track_db.
6. **New soundtrack A/B: Options > MUSIC SET (AUD-1 + AUD-2, 2026-11-21):** the Options screen (title > OPTIONS, or pause > OPTIONS
   mid-match) has a **MUSIC SET** row (below the three volume sliders): **CLASSIC** (the old borrowed tracks, the default) / **NEW** (the ElevenLabs set).
   Left / right (D-pad, stick, A / D, arrows) or A / Enter flips it. It switches at once (the music restarts in the chosen set from the
   top) and is remembered for next time. No command line needed any more. (QA override: env `GB_MUSIC=old|new` still wins at boot.)
   Default stays CLASSIC until you say keep. Only batch 1 is in, so NEW means:
   - **M1 Toybox Lobby** on the title, menus, lobby and arena select (replaces title.wav).
   - **M2 Boing Boing Brawl** on the **first brawl match of a session** (then the 4th, 7th ...): the new set rotates brawl matches
     M2 -> slot B -> slot C, and B / C still play old gameplay_2 / gameplay_3 until M3 / M4 exist. Flipping to NEW mid-match plays M2.
   - Sports, Trials and the victory screen stay on the old tracks for now.
   Listen for:
   - **The loop seam.** M1 loops every 1:54, M2 every 1:50. Both are cut on a bar line and measured click-free, but nobody has heard it.
   - **Level.** M1 sits +0.3 LU over the old menu music. In a brawl, M2's share of the mix measured the same as gameplay_1's
     (within run-to-run noise, 2 seeds each, see STATUS AUD-2). The KO still beats the countdown / GO, but by ~4.7 LU instead of ~5.9,
     because M2 has no quiet moment between stages. Do KO / GO / super still punch through?
   - **Known misses against the brief:** both tracks came out in **C / G major, not the B-flat / F** that was asked for (only matters
     if later tracks and jingles must share a key). **M2 is very dense**: almost no dynamics (LRA 0.9 LU vs gameplay_1's 3.4), a wall of
     sound for a whole match. **M2 is a little hot around 1.3 kHz**, the same band as the bounce / hit sounds.
   - Keep, replace, or regenerate with a different prompt?
7. **New sound effects A/B: Options > SFX SET (AUD-3, 2026-11-21):** right under MUSIC SET there is an **SFX SET** row:
   **CLASSIC** (today's borrowed sounds, the default) / **NEW** (ElevenLabs SFX batch 1, 36 files). Same controls as MUSIC SET (left / right
   or A / Enter), it applies at once (the next sound you trigger plays the chosen set) and is remembered. QA override: env `GB_SFX=old|new`
   wins at boot; recordings take `tools/record_match.ps1 -Sfx old|new`. Default stays CLASSIC until you say keep. Nobody has heard
   these: only meters have. The new files are level-matched to the old ones (knobs: `Tuning.aud3_new_sfx`, one dB offset per file),
   so a difference you hear should be character, not loudness. Where to hear each one and what to listen for:
   - **Bounce (4 takes, rotate at random):** every goat bounce. A bright toy-spring "boing" instead of the spring / balloon-pop pair.
     Listen for: does it sound like THIS game's core verb; does it get tiring at 10-19 bounces a second on a sports court; are the 4
     takes different enough that it never machine-guns? Measured: bounces stand out much more cleanly in a brawl, but on a Rocketball
     court the 1.0-1.6 kHz band is busier than before (see STATUS AUD-3). Is the ball still the hero there?
   - **KO (2 takes; a 3rd, el_ko_03, is out of the rotation because its big burst lands 0.25 s after the hit):** one designed
     "balloon pop + squeak + sparkle" replaces the old sting + 2 s pop pair, so a KO is now 0.8 s long. Listen for: is it a payoff
     (bigger than a smash), is the sparkle too bright / harsh (it is by far the brightest sound in a brawl), and do you miss the long
     tail after the LAST KO of a stage (the moment before the scoreboard is now quiet)?
   - **Smash light (4) / heavy (2):** rubbery toy thwacks instead of the robot-game punches. The light ones are short clicks matched
     on their 50 ms peak. Listen for: do light smashes read in a busy brawl, or are they too "clicky / thin"?
   - **GO + countdown 3-2-1:** a toy cork-popgun + party-horn GO and glockenspiel beeps (the "1" is higher). The beeps are also the
     bomb's ticking telegraph. Listen for: is the GO a starting gun, are the beeps clear but not annoying?
   - **Super wind-up:** a rising toy-rocket fuse whistle (sounds for about a third of a brawl). Listen for: nagging or exciting?
   - **Hurt Lv1 / Lv2 + heal:** squeaky-toy squeak / strained squeal, sparkle chime. Listen for: does Lv2 read as worse than Lv1;
     does anything sound like a bleat (it must not)?
   - **Rocketball / Dropshot:** ball hit (5), power shot (3), body thump (2), the referee double whistle at kickoff, goal crowd cheer,
     own-goal "awww", the near-miss "ooooh" when the ball slams a kickoff gate (NEW only: CLASSIC has no sound there) and on the first
     pressure-net step, and the crowd murmur + clap-chant loops of a long rally. Listen for: is the ball touch a bright, hollow
     "thwock" that reads on a TV; is the crowd believable or too "stadium"?
   - **The four new goats' bleats (WK-241f, 2026-11-21; NOT part of the A/B, they play in both sets):** MOPE (dark-blue goth) a bored
     flat "meh." that cracks into a giggle, IMP (wine devil) a staccato cackle "meh-heh-heh", GRIT (green bearded) a low gravel "BAH"
     (the deepest voice in the herd), CHIVO (aqua luchador) a shouted hype "MAAAH!". Hear them on the lobby READY stamp, the taunt
     (pad Y / keyboard J) and as ghosts (+3 semitones, echoey). Level-matched in game to the six. Listen for: does each fit its goat,
     is MOPE's giggle audible, is IMP's cackle annoying when spammed, does GRIT get lost under a brawl?
   - Keep, replace, or regenerate any of them? A "keep" per family is enough; the default flips only on your word.
