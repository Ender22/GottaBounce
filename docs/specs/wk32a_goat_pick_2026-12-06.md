# WK-32a: the goat pick is COSMETIC (design ruling, 2026-12-06)

Author: Lead Game Designer · Backlog WK-32 (32a = this call; 32b = the follow-up below) · Next-10 row 8 · No code, no Godot.
Grounding: `docs/VISION.md`, `docs/GAME_ESSENCE.md`, `docs/feedback/owner_2026-07-02_movement_feel.md`,
`docs/feedback/owner_2026-11-21_herd_expansion.md`, `docs/reference/GAME_DESIGN.md` §progression,
`docs/specs/v2_character_feel_deltas.md`, `docs/briefs/character_theme_bible.md`, audits D-10 / C-16 / R-14 (2026-11-14).

---

## 0. The ruling in one screen

**COSMETIC, by design, for every mode (Brawl, Trials, Rocketball, Dropshot), every seat, human and CPU.**
All ten goats play by one feel: the Standard profile, which is the game we tune. The goat you pick is who you
are on the couch: your colour, your face, your bleat, your scream on the super, your flair, the goat that
follows your seat from mode to mode. It is never a stat.

- The dead wire stops being an accident and becomes the rule. `HerdLobby._proceed` keeps writing `"bouncer"`
  (HerdLobby.gd:1463), and so do the bot spawn plans (BrawlMode.gd:178, SportsMode.gd:699). WK-32b adds
  comments saying it is deliberate, so nobody "fixes" it.
- `CharacterProfile` / `CharacterProfiles` stay in the tree, **dormant**. Player.gd and GhostPuff.gd read
  them at identity, and QA / art size checks use `for_id()`. Deleting them means touching feel read sites in
  Player.gd for no player benefit. Keeping them makes the ruling cheap to reverse.
- **Two lobby blurbs change** (ZIGGY, PUFF): they hint at a trait the game does not have. The other eight
  stay. Line by line in §4.
- **This supersedes** DECISIONS 2026-07-05 "PHASE 2 COMPLETE: goat/ram roster now plays differently". That
  claim was never true in shipped play: `CharacterSelect._lock_in` and then `HerdLobby._proceed` always sent
  `"bouncer"` (D-10, WK-241i). It is consistent with the owner's latest word on the roster (2026-11-21,
  below). See §2.6 for the 2026-07-03 owner entry.

---

## 1. Player fantasy (why cosmetic is the fun answer, not the cheap one)

"That's ME. I'm the yellow sheep." On a couch, the pick is identity. You pick the goat whose face made you
laugh, or the colour you always play. You keep it all night (WK-244b seat memory carries it from Brawl to
Rocketball to Trials), and when it gets smashed off screen your friends yell its name. What wins is **how you
fly**: fuel economy, super aim, the recovery gamble. That is the TowerFall bar the owner set ("movement so
polished it makes you feel capable and cool because of the amazing stuff you can pull off"). If a pick is
worth +8 % air control, part of that "I did that" belongs to a spreadsheet.

Core verbs (GAME_ESSENCE obligation): the ruling changes no verb. It **protects all four** (BOUNCE, FLY/BOOST,
SUPER-SMASH, RECOVER) by keeping them as **one** tuned feel, not ten variants. Measured in §5 (A2): every
spawned goat reads identity on all six levers.

---

## 2. Reasoning

### 2.1 Our references split, and our game sits on the cosmetic side
- **TowerFall** (the owner's feel bar) and **Duck Game** (half of our one-liner) both use cosmetic casts:
  archers and ducks share one moveset and one feel, and identity comes from looks and hats. Those are the two
  couch games that share our structure: one verb set, short chaotic rounds, last one standing.
- **Smash** is wired, but its characters differ by **whole movesets**: dozens of distinct moves, recoveries
  and frame data. Our cast shares one verb set by design (one jetpack, one un-charged super that "always hits
  the same", v2 spec §1.2). On a shared moveset, a ±8-12 % multiplier is not a Smash character. It is a
  Mario Kart weight class with no stat screen, so it is invisible.
- The original GDD already chose this (`docs/reference/GAME_DESIGN.md` §progression): "all characters play by
  the same rules; cosmetic + variety, not strictly stronger."

### 2.2 The deltas we built are too small to feel and big enough to blame
The shipped tables (CharacterProfiles.gd:19-35), at today's Tuning:
- Air drift: ZIGGY 1.18 -> 401 px/s, PUFF 0.92 -> 313 px/s vs 340 (Tuning.gd:30). The gap between two picks
  is 28 % of baseline drift. In a 10-30 s four-goat round that never registers as "my goat steers better". It
  shows up as "I fell", and the player blames the goat.
- Knockback: POGO takes 1.10 x, which stacks with the damage launch table `dmg_launch_mult` [1.25, 1.66,
  2.08] (Tuning.gd:184). A Lv0 POGO launches 1.375 x where everyone else launches 1.25 x, and a Lv2 POGO
  2.29 x. The v2 battery that validated these (2026-07-05) predates the damage system, the bounds rework and
  `boost_gravity_scale` 0.8 (D-10 risk note).
- Even in July, with fewer systems stacked, QA found PUFF to be **the strictly-worst pick** (void self-falls)
  and had to retune it (DECISIONS 2026-07-05). Small deltas that nobody can see still produce a loser pick. On
  a couch the loser pick is the one the youngest player chose because they like yellow.
- Readable chaos (pillar 5): with wired knockback, "why did THAT hit kill me?" has a hidden answer (BUTCH deals
  1.12 x). Cosmetic keeps every launch readable from what you saw.

### 2.3 The pick is the player's identity colour, and a stat tax on identity is anti-couch
CC-4.2 makes the goat's colour the player's identity colour (cards, streaks, tags, the ball-touch tint). If
traits are wired, the player who wants pink also accepts "dies easiest". Party games let you be who you want
for free. Competitive fairness on a couch means **any pick can win**, and only one feel guarantees that.

### 2.4 Feel cost: wiring taxes every future feel change ten times
The owner's thesis is that movement feel IS the product, and the studio is mid-tuning: WK-205c (A/B locked,
pilot missed its gate), WK-230b v2, WK-249, the lethality baseline (WK-20a). Every gate and baseline there
was measured on Standard. Wiring now would:
- **Invalidate in-flight baselines.** Bot underside, kickoff floor and decided-share numbers would all need
  re-pilots with mixed profiles.
- **Multiply every later feel tune by ten.** v2 battery x 10 goats, lethality per goat, Trials solvability per
  goat (5 campaign + 8 battery courses, built on "barely enough fuel" margins, owner course #1), and Sports
  per court per goat pair.
- **Sit at an invariant edge.** INV-1 headroom is already gone: `normal_boost_max_speed` is 800 vs
  `smash_impact_min` 900 (Tuning.gd:79/158). ZIGGY's 1.08 boost puts plain boost at 864, and the profile cap
  1.12 is 896, **4 px/s** under the smash gate (CharacterProfile.gd:29). Any future boost tune would have to
  clear the per-goat cap as well as the base value.
- **Break the bots.** The CPU planner predicts arcs from base Tuning. `InputBot.profile` is the bot-SKILL
  profile (aggression, aim_error, reaction_time), not a CharacterProfile, so CPUs in profiled goats would
  mispredict their own arcs. That is a motion-health risk (GAME_ESSENCE "watch motion"), and bots get no
  benefit from it.
- **Unbalance Sports.** WK-244c puts all ten goats on either team. Cosmetic makes any 2v2 fair by
  construction. Wired makes team composition a balance problem on top of the locked WK-205c A/B.

### 2.5 The cast's identity does not need stats
"Horns = super-smash identity" already reads: every charge pose has a readable pointy end (herd brief §1),
every goat has its own bleat and super scream, and the four new goats each own a decoration channel (hair,
spikes, beard, mask). Pillar 6 (personality everywhere) is met through face, voice, pose and copy. The ten
goats feel like ten characters because of how they look and sound. A 0.92 multiplier would add nothing to
that.

### 2.6 Owner record
- **2026-11-21 (latest owner word on the roster):** "of course with the same general body proportions tho for
  balanced gameplay". The owner wants roster balance through sameness. Wired `size_scale` (0.92 / 1.08 / 0.96)
  contradicts that directly.
- **2026-07-03 "goat identity un-gated: now a GAMEPLAY lever" (owner).** That entry was about a different
  lever: a taller ram body and hit-position sweet spots, a prototype that never shipped. CharacterProfiles
  does not implement it. The 2026-11-21 "same proportions" ruling is later and closes the shape idea too.
  The Director should record this ruling as superseding both, citing the 2026-11-21 words. The ruling keeps
  every lever dormant, not deleted, so it stays reversible if the owner ever asks.

### 2.7 What we give up (honest cost)
No "mains" built on traits, no matchup depth from the roster, no tier-list chatter. R-14 says the pick "carries
no weight". Cosmetic answers that with identity weight (seat memory, portrait, bleat, READY stamp, HUD card,
victory screen, flair) and the Sports half is already fixed (WK-27 / WK-244c). If a future version wants
traits, these are the conditions, written now so nobody re-wires quietly (none is scheduled):
- an opt-in RULES toggle, default OFF;
- all ten goats designed together;
- traits legible in motion (seen, not ±8 %);
- only after the bot and feel gates lock;
- a fresh design spec.

---

## 3. Edge cases

- **CPU goats:** cosmetic too. They wear a goat skin and the Standard profile (already true, BrawlMode.gd:178,
  SportsMode.gd:699). Humans and CPUs are uniformly cosmetic. A half-wire (humans wired, bots not, or the
  reverse) is the worst outcome and is a FAIL in A2.
- **RANDOM pick:** irrelevant to balance. Unchanged.
- **Sports team kits (WK-244c):** the kit recolours, the feel is Standard. No team-composition balance exists
  to tune.
- **Trials:** every course stays solvable exactly as authored for every goat. No per-goat course re-check is
  ever needed.
- **Ghost goats:** GhostPuff.gd:202 reads `eff_bounce_apex()` = 1.0. No change.
- **PUFF's drawn wool (WK-241i):** the outline edge is 1.12 R vs 1.08 R, about 1.8 px wider at R 44, over the
  same 44 px collider. That is decoration within the art bible's accepted envelope, not a trait. No action.
- **Collider:** every goat is 44 px (`_radius` = BODY_RADIUS x 1.0). The owner's "same proportions" holds
  in play.

---

## 4. WK-32b scope (COSMETIC follow-up): size S, owners ui-ux-designer (copy sign-off) + gameplay-programmer (edits)

### 4.1 Lobby copy, line by line (`src/ui/HerdLobby.gd` HEROES, l.39-51)
The test for each blurb is whether a first-time player would read it as "this goat is better or worse at
something the others also do". A line fails if it names a core verb or mechanic (recover, steer or direction,
weight, speed, power, fuel, boost, super, knockback) as this goat's comparative edge or weakness. Temperament
words pass.

| Line | Goat | Current blurb | Verdict | New blurb (chars / 40 cap) | Why |
|---|---|---|---|---|---|
| 40 | POGO | `Can't stop boinging. Won't stop boinging.` | KEEP | n/a | A compulsion every goat shares (the game's own "never stop bouncing"). It is the mascot line, not a comparison. |
| 41 | BUTCH | `Come at me. I've been stretching.` | KEEP | n/a | Bravado. Names no mechanic. |
| **42** | **ZIGGY** | `Watch THIS recovery.` | **CHANGE** | `Did anyone film that? FILM THAT.` (32) | "Recovery" is core verb #4, and D-10 cited this exact line as a trait promise. The line was written for ZIGGY's wired air control / boost (theme bible P3). The new line keeps the trick-shot show-off voice and the CAPS punch, with no ability claim. |
| **43** | **PUFF** | `WHEEEE— wait which way?` | **CHANGE** | `No plan. Big screams. Somehow winning.` (38) | "Which way?" reads as worse steering. It was written for PUFF's wired air control 0.92 drift (theme bible P4: "slightly unpredictable drift"). A negative false promise is still a false promise, and it puts players off picking PUFF. The new line is theme bible P4 verbatim in spirit ("No plan, ever. Screams with joy ... somehow wins."). |
| 44 | VEX | `You may bow now.` | KEEP | n/a | Smug attitude. |
| 45 | BILLY | `Back in MY day the mountain was TALLER.` | KEEP | n/a | Nostalgia joke (theme bible verbatim). |
| 47 | MOPE | `Ugh. Fine. I'll bounce. ...Wheee.` | KEEP | n/a | Attitude gap. Every goat bounces. |
| 48 | IMP | `Pranks first. Questions never.` | KEEP | n/a | Temperament. |
| 49 | GRIT | `Raised by avalanches. Unbothered.` | KEEP | n/a | "Unbothered" is temperament, not a weight claim. Revisit only if a rendered read says it looks like "tank". |
| 50 | CHIVO | `Off the top rope. Every. Single. Time.` | KEEP | n/a | Luchador persona and play style, no stat. |

Exact edits (gameplay-programmer; ASCII apostrophes and punctuation as written; the cap is HerdLobby §7,
`docs/specs/herd_lobby_10_2026-11-21.md`:279: at most 40 chars, at most 2 lines at 28 px in 384 px):
- `src/ui/HerdLobby.gd:42` -> `{"id": "ziggy", "skin": "green", "blurb": "Did anyone film that? FILM THAT."},   # WK-32b`
- `src/ui/HerdLobby.gd:43` -> `{"id": "puff", "skin": "yellow", "blurb": "No plan. Big screams. Somehow winning."},   # WK-32b`

No other lobby text changes. `HerdLobby.tscn` ("CHOOSE YOUR GOAT", footer, rules) and `LobbySlot.tscn` (the
POGO placeholder at l.392) contain no trait copy. **No stat pips are added** (the WK-32 "wired" accept no
longer applies).

### 4.2 Make the dead wire deliberate (comments only, zero behaviour change)
- `src/ui/HerdLobby.gd:1463`: `chars.append("bouncer")   # WK-32a: the goat pick is COSMETIC by design (docs/specs/wk32a_goat_pick_2026-12-06.md); never route the goat id to CharacterProfiles`
- `src/core/CharacterProfiles.gd` header (after l.4): `## DORMANT since WK-32a (2026-12-06): shipped play is cosmetic, every seat and CPU resolves to Standard. Kept for QA / art size checks (for_id) and reversibility; re-wiring needs a new design ruling.`
- `src/modes/BrawlMode.gd:178` and `src/modes/SportsMode.gd:699`: optional trailing tag `# WK-32a cosmetic`.

### 4.3 Doc hygiene (so no one reverts to the old copy or the old claim)
- `docs/briefs/frontend_ux_spec.md:359-360`: mirror the two new blurbs.
- For the Director (I do not edit these): the DECISIONS entry in §6; annotate `docs/ROADMAP.md:35-39` (Phase 2
  "plays differently") and `docs/STATUS.md:556` ("PLAY differently (feel deltas)") as superseded by WK-32a;
  close BACKLOG WK-32 with the WK-32b hash.

### 4.4 Not in scope
Stat pips, a traits toggle, deleting CharacterProfile(s), any Tuning change, any feel battery (nothing about
feel changes; A2 proves it).

---

## 5. Acceptance (QA-verifiable)

**A1 Rendered lobby stills (the copy gate).** `tools/run_game.ps1` to the Herd Lobby. P1 joins on keyboard and
steps the carousel right from POGO (index 0) to ZIGGY (index 2), then PUFF (index 3). Take
`python tools/gbplay.py screenshot` at each, plus BILLY (index 5, the longest blurb at 39, as the fit
control). Pass: each blurb is fully visible, at most 2 lines, no clipping or ellipsis, in the same font, size
and alpha as the other blurbs, and not overlapped by the READY stamp, TAKEN chip or flair row. Repeat for
ZIGGY and PUFF in the **SPORTS** lobby with WK-244c on (the lowered blurb sits under the TEAM row): pass if it
is not covered by the TEAM row or the panel frame. Save stills under `tools/out/wk/WK-32b/`, and LOOK at them.

**A2 Uniformly cosmetic in play (feel unchanged, no battery needed).** Start a 4-seat Brawl with humans or
CPUs wearing POGO, BUTCH, ZIGGY and PUFF. Then start a 2v2 Rocketball with WK-244c on and two of the new four
goats (e.g. GRIT, CHIVO) on opposite teams. For every spawned player, `gbplay eval`:
`eff_size()`, `eff_bounce_apex()`, `eff_air_control()`, `eff_boost_power()`, `eff_knockback_dealt()` and
`eff_knockback_taken()` all == 1.0, and `_radius` == 44.0. Pass: all humans and all CPUs. Any non-identity
value on any seat is a FAIL (a half-wire is the worst outcome).

**A3 Copy lint (string check, no Godot).** No HEROES blurb contains, case-insensitively, any of: `recover`,
`steer`, `control`, `drift`, `which way`, `weight`, `heavy`, `light`, `fast`, `slow`, `speed`, `power`,
`strong`, `fuel`, `boost`, `super`, `smash`, `knock`, `tank`, `float`. Every blurb is at most 40 chars. All ten
current-plus-new lines pass today's list; the two old lines fail on `recover` and `which way`.

**A4 No trait UI.** The A1 stills show no stat pips, bars or numbers on any goat panel or the select bar.

Fantasy-fit (naive human): "I picked the yellow sheep because she's funny. I lost because Ziggy out-flew me,
not because Ziggy's numbers are better." If a CD pass ever hears "X is the best goat", treat it as a FAIL of
this ruling and investigate. It would mean something leaked.

---

## 6. DECISIONS-ready entry (Director to paste or adapt)

- **2026-12-06** WK-32a RULING: **THE GOAT PICK IS COSMETIC, BY DESIGN** (game-designer,
  `docs/specs/wk32a_goat_pick_2026-12-06.md`). All ten goats, every mode, humans and CPUs play the Standard
  profile. The pick is identity (colour, face, bleat, scream, flair, seat memory), never a stat. Why: our couch
  references with one shared moveset (TowerFall, Duck Game) are cosmetic. The ±8-12 % deltas are too small to
  feel and big enough to blame (PUFF was the strictly-worst pick in the July QA; POGO's 1.10 knockback taken
  now stacks with `dmg_launch_mult`). Wiring would invalidate the Standard-measured bot and feel baselines
  (WK-205c / 230b / 249 / 20a), multiply every future feel tune by 10, and sit 4 px/s under INV-1 at the boost
  cap. And the owner's latest roster word (2026-11-21) asks for "same general body proportions ... for
  balanced gameplay". Supersedes 2026-07-05 "PHASE 2 COMPLETE: roster plays differently" (never live in play:
  D-10, WK-241i) and the 2026-07-03 gameplay-lever entry's roster half. CharacterProfile(s) stay DORMANT, not
  deleted, so the ruling is reversible. Revival only as an opt-in RULES toggle (default OFF) with all ten
  designed and legible traits, via a new spec. Follow-up **WK-32b** (S): ZIGGY and PUFF blurbs rewritten (the
  other 8 kept), comments marking the `"bouncer"` write as deliberate, accept = rendered lobby stills + an
  identity-profile eval on every seat.
