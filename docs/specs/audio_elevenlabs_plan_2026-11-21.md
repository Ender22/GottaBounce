# Audio plan: the game's own music + SFX via ElevenLabs (2026-11-21)

Owner request 2026-11-21: create music and sound effects on ElevenLabs with the owner's subscription, driven through the owner's
Chrome (https://elevenlabs.io/app/music, https://elevenlabs.io/app/sound-effects).
Owner answers (2026-11-21): **music first**; **credit cap per batch** (stop after each batch of ~10 assets, report credits used +
what shipped, continue unless told to stop); **owner does a batched listen check** (one listen list with A/B switches; keep/replace).

## 0. Why
All 8 music files (title, gameplay_1-4, scoreboard, campaign, boss) come from another project (SamuraiRobot2.0). Many SFX are
Kenney CC0 or ffmpeg-derived hacks (e.g. `whistle_double` from a slide whistle, `super_aim` from a reversed "lower" whoop).
The game has no audio identity of its own. Inventory + KEEP/REPLACE/MISSING verdicts: docs/audit/2026-11-21_audio_inventory_elevenlabs.md.

## 1. Licence (read 2026-11-21; pages "Last updated: 09 October 2026")
- **Music** (https://elevenlabs.io/music-terms, Exhibit A): every paid tier allows "All online and offline commercial use ... except
  film, TV, radio, and Studio Games". A **Studio Game** excludes an **Indie Game**: the game has earned < $500,000 since first release
  AND the developer's revenue from all games was < $1,000,000 in its last financial year (net of store fees/refunds). GottaBounce is
  an Indie Game under that definition today. If it ever stops qualifying, there are 60 days to move to a plan that allows Studio Games
  (Enterprise Music); copies distributed before then are unaffected (§4.7). Free/Starter/Creator/Pro are "For Individual Use Only".
  Free: no download + attribution required. **Starter: 30 min downloads/month, no high-quality download** -> Creator or above is the
  practical floor; Pro adds high-quality download. Output keeps the plan terms in force when it was created (§1.5).
  Do not compile generated music into a library offered to third parties (§4.2) - shipping it inside the game is not that.
- **Sound effects** (https://elevenlabs.io/sound-effects-terms, Exhibit 4): use in "games" is expressly allowed where the plan permits
  commercial use, only "combined with other material" - never offered as isolated files/samples or a sound library. Game assets
  packed into the exported build satisfy that; do not publish the raw .ogg files separately (e.g. a public "soundtrack/SFX pack").
  No attribution required on paid plans.
- **Confirmed in the browser 2026-11-21:** the owner is on the **Starter** plan (paid; renews Dec 13), 47,050 credits/month, 0 used.
  Starter per Exhibit A: commercial use incl. Indie Games OK, **music generation 17 min/month, 30 min downloads/month, no high-quality
  download**. Consequence: ~17 min of music per month = about 8-11 candidates of 90-120 s, so Phase A uses ONE candidate per track
  by default (a second only where the first misses the brief) and 60-120 s loopable tracks, spread over two months if needed.
  Lower-bitrate downloads: re-encode once to OGG, never chain lossy re-encodes. (Creator would give 62 min/250 min + 192 kbps; that
  is the owner's call - the studio does not upgrade plans.)
- **To confirm once in the browser (no guessing):** the owner's plan tier (Settings/Subscription page) and that it is a paid tier.
  Recorded in assets/sfx/LICENSES.md and assets/music/LICENSES.md (new) per file: date, model, prompt, plan tier, terms URL + date.
  Credits: ElevenLabs credits are this plan's spend unit; each batch report shows credits before/after.

## 2. Phases
**Phase A - Soundtrack (music first, per owner).** Tracks (final list from the inventory audit §3):
1. Main theme / title (the game's identity; motif reused in the rest)
2. Lobby + menus loop
3. Brawl tracks x3 (variety per arena deck; WK-208 per-track trims apply)
4. Sports track (Rocketball / Dropshot)
5. Trials track (calmer, focus)
6. Scoreboard / between-stage loop
7. Victory jingle + showdown / sudden-death sting (WK-169c hush stays)
Each track: brief (mood, BPM, key, instruments, structure, loop point) -> generate 2-3 candidates -> pick by measurement + brief fit
(loudness, crest factor, spectral balance vs the SFX/stinger band, loopability) -> process (trim to bar lines, loop crossfade,
loudnorm to the music target) -> wire behind an env A/B switch (`GB_MUSIC=old|new`) -> WK-93 recording with audio, measured vs
WK-170 / WK-208 rules (KO > countdown in absolute level, stingers above music) -> owner listen list.

**Phase B - SFX.** Top-15 from the audit §4 first (most-heard / most borrowed-sounding: bounce, jet thrust, super fire, smash
impacts, KO blast, ball hits, wall tok, refused-super cough, whistle, crowd, UI set), then MISSING events. Same loop: brief ->
2-4 variants -> pick by measurement -> process -> A/B switch -> recording measured -> listen list.

## 3. Batches and credit reporting
- One batch = ~10 assets (music: 2-3 tracks with candidates). After each batch: report credits used, what shipped (behind switches),
  what is on the listen list; continue unless the owner says stop.
- Nothing replaces a current sound without an env A/B switch until the owner's listen check says "keep".

## 4. How the browser work is done
- One agent at a time drives Chrome (claude-in-chrome tools, new tab, never reuse the owner's tabs). Stop and report after 2-3
  failed attempts or if logged out. No personal info in prompts; prompts contain only the audio brief.
- Downloads land in the owner's Downloads folder -> moved into `tools/out/audio_raw/<batch>/` (gitignored), processed into
  `assets/music/` / `assets/sfx/` with a reproducible ffmpeg command recorded in LICENSES.md.
- Never download or invent audio of unknown licence (existing rule); ElevenLabs output under the owner's paid plan is the licence.

## 5. Owner listen list
`docs/feedback/owner_questions_2026-11-20_listen.md` gains a section per batch: each new sound, where to hear it, the switch to
compare old/new, and a keep/replace box. Measurements are recorded next to it so the owner's ear is the final call.
