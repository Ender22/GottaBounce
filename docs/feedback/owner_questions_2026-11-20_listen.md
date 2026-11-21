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
6. **New soundtrack A/B switch (AUD-1, 2026-11-21):** the game plays the OLD music unless you ask for the new set. To hear the new
   ElevenLabs tracks, open a Command Prompt in the GottaBounce folder and type `set GB_MUSIC=new` then `"PLAY GOTTABOUNCE.bat"` (PowerShell:
   `$env:GB_MUSIC='new'; & '.\PLAY GOTTABOUNCE.bat'`); double-clicking the .bat as usual (or `set GB_MUSIC=old`) is the old music. There is
   no in-game toggle. Any new track that is not delivered yet plays its old file instead, so with only batch 1 in, the new set means the
   **title / menus / lobby (M1 Toybox Lobby)** and **brawl slot A (M2 Boing Boing Brawl)**: the new set rotates brawl matches M2 -> slot B -> slot C,
   so M2 is the 1st, 4th, 7th ... brawl match of a session; slots B / C, sports, trials and the victory screen stay on the old tracks
   for now. Listen for: does the loop seam click or gap, is it the right level against the old track, keep or replace?
