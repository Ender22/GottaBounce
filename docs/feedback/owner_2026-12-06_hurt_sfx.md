# Owner feedback 2026-12-06: goat hurt sounds

Verbatim: "btw the sound effects when the goats get hurt are awful, sounds like a weird old man saying
oohahhahhwaaawaaaaaooooohhhhhhhh"

Diagnosis (orchestrator): the owner plays the CLASSIC SFX set (settings.cfg has no sfx_set -> Tuning.sfx_set "old"). Every hit plays
`damage_1` / `damage_2` = `assets/sfx/enemyHurt_01/02.mp3`, 0.6 s robot-shooter "enemy hurt" voice clips (the 2026-11-21 audio
inventory already marked them REPLACE; only the NEW set got a replacement). In a 4-goat scramble they overlap into a moan.

Ruling: replace the hurt sound in BOTH sets with a short non-vocal toy hit (no pitch glide, no voicing, no moan; must not resemble
the bleats). The NEW set's pitched-down squeaky-toy takes are not assumed safe either (a pitched-down squeal can read as a groan).
Owner's ears are the only real check on this; flag it for the next listen.

## Follow-up (same day)
Owner, verbatim: "okay it seems its actually the sound when people die that sounds ridiculous, just an explosion sound would be better"

So the complaint was the KO, not the hurt hit. CLASSIC KO = `ko_sting` (0.55 s) + `death` = `mm_quickdie.mp3` (2.0 s jingle) + a whoosh on
ring-outs. Ruling: every goat death plays ONE explosion (both sets; sports in-court death quieter; the sports out-of-court slide whistle
stays for now). The hurt-slap replacement (f8620ff) stays: it removed real voice clips and nothing about it was complained about.
