# WK-256 / WK-257: circuit waits vs WK-190's spectator gate (2026-12-06, game-designer)

**Owner:** game-designer (both rulings) · **Level-data edit (G build only until the ruling):** level-designer · **Batch WK-256b:** qa-playtester
(headless, ≤ 2 Godot processes, reuses `tools/out/wk/WK-206_data/harness/`) · **Felt read:** creative-director (next CD pass).
**Inputs read:** GAME_ESSENCE · VISION (pillars) · GAME_DESIGN §4.8 (gravity fields), circuits ramp · FEEL_REFERENCE §0, §3.3, §4 ·
BACKLOG WK-256 / WK-257 · `docs/audit/2026-12-06_wk206_selfko.md` §b, §e, `an/an206_output.txt`, `an/extra206_output.txt`, `an/waits206.py` ·
`docs/specs/wk190_dead_share_2026-11-16.md` (the gate, §3.2; WK-191 §5) · DECISIONS 2026-11-16 (WK-169 shipped, WK-190 accepted, WK-191 ruled,
WK-188 not shipped), 2026-11-20 (WK-191 shipped), 2026-11-21 (WK-226 / 226b) · STATUS 93b5357 (black_hole_brawl lethal core removed) ·
`levels/black_hole_brawl.json`, `gravity_gauntlet.json`, `moon_pit.json`, `grassy_expanse.json`, `high_pasture.json`, `circuits.json` ·
`ShowdownDirector.gd` (header, `wk189_synth_point`), `GhostDirector.gd` (header), `GravitySource.gd` (tier default), `LevelLoader.gd` ·
`Tuning.gd` (showdown_*, sd_showdown*, ghost_puff_*, smash_*, dmg_launch_mult, refund_rearm_*, bumper_min_rebound_*) ·
raw `tools/out/wk/WK-206_data/raw/*.hum.ma.*.json` (per-death records, post-hoc read, see §1.3).
**Scope fence:** no code, BACKLOG, STATUS or DECISIONS edits. Proposed DECISIONS lines are in §8 for the director.

---

## 0. TL;DR

| Item | Ruling | In one line |
|---|---|---|
| **WK-256** MAYHEM (gravity arenas) | **(a) targeted fix: THE ESCAPE RULE** | A Brawl gravity well must let a Lv0 floor-strength smash leave it. Two arenas break the rule; change one number in each: **BLACK HOLE BRAWL `g` 1100 → 850**, **GRAVITY GAUNTLET `g` 1000 → 900**. MOON PIT already passes and stays unchanged as the in-circuit control. Measured by batch **WK-256b** with pre-registered bars (§5). |
| **WK-257** MEADOW MILE | **(c) acceptable, within tolerance** | 6.2 % vs 5 % is about 4 waits in 325. That's inside the batch's own noise, with no concentrated cause, on two arenas that are tame on purpose. A falsifier rides WK-256b at no design cost: if a fresh-seed MEADOW MILE re-run misses again, the item reopens (§6). |
| (b) merge | **Not taken** | The causes differ. One is a concentrated structural fault: 86 % of MAYHEM's long waits come from one arena family. The other is a diffuse miss at noise scale. Merging would either dilute the gravity accept or force a lever onto the onboarding circuit. |

- **Why not "start the showdown earlier on gravity arenas"?** The showdown already runs for 12+ s inside these tails and doesn't close them. Starting
  it 3 s sooner caps the gain at −3 s against an 18.6 s median, and it pressures a duel whose finishing hit the well cancels. It stays on the
  ladder as step 3 only (§5.6).
- **Why not call the gravity waits fine because ghosts can still play?** A ghost's three puffs land at about 1, 8 and 15 s into a wait
  (`ghost_puff_arm_delay` 1.0 + `ghost_puff_cooldown` 7.0, cap `ghost_puff_max_per_stage` 3). **The 15 s line is exactly where a ghost runs out of
  verbs except float and bleat.** Waits under 15 s aren't dead time. Waits over 15 s are, and that's what the gate counts.

---

## 1. Diagnosis: why duels run long, per circuit

### 1.1 MAYHEM: the gravity well cancels the finishing hit

**The evidence (WK-206 §b / §e, HEAD+A0, hum rig):**
- 18 of MAYHEM's 21 waits over 15 s come from the three gravity arenas, which hold only 42 of its 235 waits.
- Without them, MAYHEM's > 15 s share would be **3 / 193 = 1.6 %**, well inside the gate.
- BLACK HOLE BRAWL's two-alive tails have a median of **18.6 s** (n 7, max 22.6). GRAVITY GAUNTLET's is 8.4 s and MOON PIT's 7.0 s. Every other arena
  in the batch is ≤ 8.4 s, and all but four are ≤ 6.2 s.
- WR-off shows the same picture (MAYHEM OFF 9.0 %, max 50.8 s), so WR isn't the cause.
- CPU and human-human duels both hit the cap on BLACK HOLE BRAWL (C 3 / H 1). **It's an arena property, not a CPU property** (§e, p 0.39).

**The mechanism.** A flat arena only slows a knock that goes *up*. A sideways smash keeps its speed to the blast line, which is why "smash off the
screen" works. A radial well (constant pull `g` toward the centre inside `radius`) slows a knock in **every** direction until the goat leaves the
well. To first order, ignoring drag, a goat launched from the core's surface leaves the well only if:

**v ≥ v_esc = √(2 · g · (radius − body_r))**

That's the radial worst case. Tangential launches leave more easily, because angular momentum helps against a linear potential.

The weakest launch any eligible smash gives a Lv0 goat (Tuning as read) is:
**`smash_impulse_max` 2200 × `smash_launch_floor` 0.6 × `dmg_launch_mult[0]` 1.25 = 1650 px/s**.

| Arena (MAYHEM) | g | radius | body_r | v_esc | vs Lv0 floor 1650 | Tail median (WK-206) | Waits > 15 s |
|---|---|---|---|---|---|---|---|
| MOON PIT | 900 | 1500 | 120 | **1576** | escapes | 7.0 s | 4 / 16 |
| GRAVITY GAUNTLET | 1000 | 1500 | 120 | **1661** | **doesn't** (by 1 %) | 8.4 s | 6 / 15 |
| BLACK HOLE BRAWL | 1100 | 1600 | 120 | **1804** | **doesn't** (by 9 %) | **18.6 s** | **8 / 11** |

- **The tail median rises with v_esc across the three wells.** It's monotonic, and steepest past the Lv0 floor.
- **How a duel stalls in a strong well:**
  - It's two Lv0 goats: the 8 s heal resets anyone not hit recently, and that's the normal state of a duel that isn't converting.
  - A glancing or mid-power smash near the core doesn't leave the well. It bends into an orbit and the victim comes back.
  - The follow-up has to land within the 8 s heal, and by then both goats are usually dry.
- **So the duel ends by attrition, not by a smash.** It's anti-fantasy: GAME_ESSENCE "smash rivals off the screen". GAME_DESIGN §4.8 states the
  rule for planetoids: "super-boost too hard and you fling off the planetoid into the void = ring-out." FEEL §4 says "ring-out comes from
  velocity". In BLACK HOLE BRAWL, velocity near the core is cancelled.
- BLACK HOLE BRAWL is the worst of the three for a second, historical reason:
  - Its designed kill was the **lethal core**. It was removed in 93b5357 because it was a bot suicide blender (0 credited kills).
  - Nothing replaced it. The arena kept the strongest, largest well in the game and lost its signature finisher.
- **Read-only note:** BLACK HOLE BRAWL's gravity_source has **no `tier`**, so it gets the `GravitySource` default `"trampoline"`. The moons are
  `"bumper"`. A trampoline core may be a centre refuel pogo (§5.2 T-POGO checks it before data).

### 1.2 Why the showdown and golden drop don't close these duels (WK-169 / WK-191 / WK-226)
- **The tails are COMBAT 2-alive tails, not sudden deaths.** WK-191's SD showdown only acts on double-KO SDs, which aren't the problem here. The
  COMBAT showdown enters at 6 s (`showdown_delay`), so an 18.6 s median tail has **~12 s of showdown with 1-2 golden drops** in it, and still runs.
- **In a well, the golden drop falls back to the authored spawners.** `wk189_synth_point` returns INF under radial gravity, so WK-226 gap-first
  picks among the three authored spawners. On BLACK HOLE BRAWL those sit 400-700 px from the core. That's reachable, and it's not the fault.
- **On flat arenas the tank decides duels fast.** 29 of 38 tails end about 2.6 s after the grab (169c), and the holder wins about 90 %.
- **The holder's power is unlimited supers, and in a well a super still has to beat v_esc.** A clean full-speed super does (2750 px/s at Lv0). The
  glancing ones that finish duels on flat arenas don't.
- **So the showdown arriving earlier isn't the lever. The well eating the hit is.** WK-256b logs "golden grab → stage end" per arena to confirm
  this (§5.4, D3).

### 1.3 Per-death sample (post-hoc, not pre-registered, illustrative only)
I read 31 BLACK HOLE BRAWL per-death records from the WK-206 raw hum-rig MAYHEM files. They're the records whose field order matched a single
regex, so this is a convenience subset.
- **12 deaths came at `rc` ≥ 14 s.** 10 of the 12 had `fuel_max3` ≤ 20 (dry for the whole 3 s before death), and 8 of the 12 had ≤ 10.
- **The deaths before 10 s were mostly fuelled** (`fuel_max3` 41-100 in 13 of 18).
- **The late deaths cluster in two places:** straight under the core at the bottom bound (x 1900-2740, y ≈ 2030; that bound is *inside* the well's
  radius) or out the top (y ≈ −1850).
- **Several stages ran past 40 s**, with deaths at `rc` 39.9, 47.8 and 50.0. VISION says "rounds are 10-30 seconds".
- **Read:** long BLACK HOLE BRAWL tails end with a dry goat falling out of an orbit, not with a smash. WK-256b measures this properly (D1).

### 1.4 MEADOW MILE: a diffuse miss at noise scale (WK-257)
- **The miss is about 4 waits.** 20 of 325 is 6.2 %, against the gate's 16.25 (5 %). The Wilson 95 % CI for 6.2 % at n 325 is **[4.0, 9.3] %**.
- **The real CI is wider than that.** Waits are clustered: one long tail with two or three human ghosts makes two or three long waits at once. The
  effective n is ~150-200 tails.
- **There's no concentrated cause.** GRASSY EXPANSE has 5 of the 20 (25 %), HIGH PASTURE 3, the rest 1-2 each. Tail medians are GRASSY EXPANSE
  8.1 s (n 10) and HIGH PASTURE 5.6 s.
- **The slow kills on these two arenas are deliberate:**
  - GRASSY EXPANSE's design intent is wide trampoline floors as "a genuine mid-stage safe zone" (floor centres 1,360 px from the side blasts).
  - HIGH PASTURE's bumper side walls "keep the fight in the shaft", reflecting knocks back inboard.
  - MEADOW MILE is the onboarding circuit, "easy and tame" by the circuit ramp (GAME_DESIGN, circuits). It's where the recovery gamble is taught.
- **The base rate is the same elsewhere.** WR-off is also outside here (7.3 %), and SCRAPWORKS OFF 7.5 % and HIGH WIRE 6.1-9.2 % sit at the same
  level. FOUNDRY, with short, hazard-dense arenas, is the only circuit clearly inside.

### 1.5 Are waits really dead time? (GhostDirector)
- **Ghost verbs:**
  - FLOAT and BLEAT are unlimited (bleat rate-limited at 3/s).
  - PUFF is armed 1.0 s after the ghost appears, then has a 7.0 s cooldown with one charge held, capped at **3 per stage**.
  - A puff is a real surface bounce on living goats, so a ghost can shape the duel. It never gets credit (K-2).
  - Hushes are MATCH POINT (K-5) and SUDDEN DEATH (K-6).
- **So:**
  - A wait ≤ 15 s gives a ghost all three puffs. **It isn't dead time.** That's why WK-190 accepted the dead share as format-normal.
  - Past ~15 s the ghost can only float and bleat. **A > 15 s wait is the dead time the gate is there to count**, and the gate's line sits exactly
    where the ghost's toolkit ends.
  - This argues **against** relaxing the 15 s clause and **for** fixing the 18 s gravity duels. It doesn't argue for a lever on MEADOW MILE's ~4
    extra waits.

---

## 2. WK-256 ruling (a): THE ESCAPE RULE for Brawl gravity wells

### 2.1 Player fantasy
> *"Two of us left on Black Hole Brawl. I catch Ziggy right over the core with a super, not even a perfect one, and he's GONE, flung clean out of
> the pull and off the ring. Last week that hit would've just slingshot him round the hole and back at me."*

Gravity arenas should be the *most* spectacular ring-outs: the well bends your approach, and a good hit flings you out of it. They shouldn't be
the least lethal arenas in the game.

### 2.2 Rule (a level-design doctrine line, not code)
**Every Brawl `gravity_source` with `body_r` > 0 must satisfy √(2 · g · (radius − body_r)) ≤ 1600 px/s.**
- 1600 sits 3 % under the 1650 Lv0 floor launch, to cover drag and real starts a little outside the surface.
- If `smash_impulse_max`, `smash_launch_floor` or `dmg_launch_mult[0]` changes, re-derive the 1600.
- The level-designer adds it to the gravity-arena checklist next to the WK-222 top-bound rule.

### 2.3 Data changes (exact; level JSON only; one number per arena)

| File | Field | HEAD | **New** | v_esc HEAD → new | Why this value |
|---|---|---|---|---|---|
| `levels/black_hole_brawl.json` | `objects[gravity_source].g` | 1100 | **850** | 1804 → **1586** | The highest round value under the rule with radius kept (√(2·850·1480) = 1586). Radius stays 1600 so all six islands stay inside the well (they sit 1,200-1,800 from the centre; shrinking the radius would put island halves in flat gravity) |
| `levels/gravity_gauntlet.json` | `objects[gravity_source].g` | 1000 | **900** | 1661 → **1576** | = MOON PIT's well exactly (same radius / body_r). A known-good shipped feel |
| `levels/moon_pit.json` | (none) | 900 | 900 | 1576 | Already passes. **Unchanged: the in-circuit control and the batch's noise arm** |

- **Untouched:** every `radius`, `body_r`, island, spawn, spawner, bound, hazard, all of `Tuning.gd`, the showdown and the camera.
- Add a `"_note"` key on each edited gravity_source: `"WK-256 escape rule: v_esc <= 1600 (was g 1100)"` and `"(was g 1000)"` respectively.

### 2.4 Edge cases
- **Flight still required:**
  - Inter-island gaps are 650-1,400 px, against a zero-boost drift of ~395-527 px.
  - A weaker pull makes arcs straighter but not longer-reaching, because the tier bounce *height* is fixed along local gravity.
  - The level-designer re-runs the movement-tool-per-gap check on both edited files (no zero-boost hop island to island). QA checks it in the
    rendered pass (§5.5 GR7).
- **Recovery gets harder near the rim.** That's intended: the recovery gamble returns. The self-KO guardrail GR1 bounds it.
- **Top exits at GO** (WK-206 §c: GRAVITY GAUNTLET 2/36, MOON PIT 5/36, both super-driven):
  - A weaker well lets an upward super leave sooner. The WK-222 tops (−1700 / −1850) sit outside the well, so the extra reach is small.
  - GR2 bounds it. WK-NEW-b (opening top ring-outs) is a separate item and isn't touched here.
- **Black-hole read vs a weaker pull than the moon:**
  - The 850 vs 900 difference is ~3 % in arc curvature and invisible in play.
  - The black hole's "danger" read is already art only since the lethal core went: it's a bounce core drawn as an event horizon.
  - That readability question (Pillar 5) is filed as a note for the art director and level designer (§7). It isn't this item's lever.
- **The SD revive** on these arenas uses the same wells: an SD pair gets the same escape-rule benefit, and WK-191 is unchanged.
- **Trials courses** with gravity sources are separate files and aren't touched.
- **Single-arena Brawl** picks get the change too (same file).
- **Bots:**
  - Recovery and golden-seek code reads `GravityField`, so there are no bot constants to retune.
  - The motion-health guardrail GR4 watches for a new stuck or pinned pathology.

---

## 3. WK-257 ruling (c): MEADOW MILE accepted as a tolerance miss
- **No lever.** GRASSY EXPANSE and HIGH PASTURE stay as authored.
- **Reasons:**
  1. The miss is ~4 waits in 325, inside the batch's own CI (§1.4).
  2. There's no concentrated cause: the worst arena holds 25 % of the long waits.
  3. Both candidate arenas are tame by design, in the circuit whose job is to be tame.
  4. WR isn't the cause.
  5. Under 15 s a ghost still has its puffs (§1.5).
- **Falsifier (rides WK-256b, A build, §5.3 rig C):**
  - MEADOW MILE on fresh seeds, ≥ 300 human waits.
  - **Reopen WK-257 as a level item** if the > 15 s share is **> 6.5 %** again, **or** max > 30 s, **or** p90 > 13.5 s.
  - Otherwise WK-257 closes on the DECISIONS line in §8.
- **The pre-named lever if it reopens** (its own spec, not ruled now): GRASSY EXPANSE side blasts −560 / 4320 → **−480 / 4240**. The near-edge runway
  goes 560 → 480 px; the floors and the pit are unchanged.
- **HIGH WIRE** (6.1 %, max 31.1) was outside WK-206's act scope. It gets the same tolerance rule (§8 line 3) on its next batch. No item now.

---

## 4. Fantasy-fit check (GAME_ESSENCE), WK-256
- **Airborne / jetpack?** Unchanged: island hops still need boost against a pull, and boost share is an info row (D5).
- **Do distances require boost?** Yes. The gaps are unchanged and the arcs barely straighten. Level-designer re-check plus GR7.
- **Is the super the decisive kill?** **This is the point of the fix.** Today a decent smash near BLACK HOLE BRAWL's core can't leave the well, and
  duels end with dry goats falling out of orbits (§1.3). After the fix a clean hit flings the victim out. Measured by D1 (dry-finish share, expected
  down) and D2 (super-last share, expected up).
- **Constant motion, no camping or stalling?** It removes the orbit-until-dry stall. T-POGO checks that the core isn't a refuel perch.
- **Does it look like the references in motion?** Smash: a strong hit sends you off-screen. Galaxy planetoids: GAME_DESIGN §4.8's "fling off into
  the void".
- **First-time human?** Today: "I hit him hard and he just came back round", which is confusing. After: hard hit = gone, which is the lesson every
  other arena teaches.
- **Core verbs exercised:** SUPER-SMASH (primary), RECOVER (harder near the rim, guarded), FLY (unchanged, watched).

---

## 5. WK-256b: the measuring batch (pre-registered; QA freezes this section into `PREREG.txt` before any data)

### 5.1 Builds and harness
- **Build A** = `git archive` of HEAD at batch time.
- **Build G** = the same archive plus **exactly** the two §2.3 value edits (`g` and the `_note` key on two files). Blob-verify that the diff is
  only those lines.
- Both are prepared like WK-206: MCP autoload stripped, custom user dir, `.godot` caches copied, editor parse pass clean.
- **Harness:** copy `tools/out/wk/WK-206_data/harness/` → `tools/out/wk/WK-256_data/harness/` (WK206Boot/Rec, HumanSim5g, `mkjobs.py`,
  `run_jobs.sh`). Nothing else changes.
  - Single-arena jobs use the existing `arena=<id>` arg.
  - If D4 (non-lethal smash count) isn't already in the record, add a scratch-only counter in WK206Rec. Never commit it.
- **Run settings:** headless, `--fixed-fps 120`, `--gb-port=0`, ≤ 2 Godot processes, every GB_* unset (the HEAD arm).
- **Level diff:** diff the three gravity JSONs between WK-206's build (4f405e2) and HEAD, and report any difference besides §2.3.

### 5.2 Pre-data checks (eval, Build A and Build G, before the batch)
- **T-ESC0:**
  - Measure the actual launch speed of a floor-strength Lv0 smash (eval-forced eligible smash at 900 closing speed).
  - If it differs from 1650 by > 5 %, re-derive §2.3 with the §2.2 rule and the measured number **before any data**. Record the change in
    PREREG.
- **T-ESC:**
  - Place a goat with 0 fuel at the core surface + 40 px on BLACK HOLE BRAWL and GRAVITY GAUNTLET.
  - Set its velocity to 1650 px/s radially outward at 8 headings (every 45°), no input.
  - Pass if **Build G: it crosses `radius` in 8/8 headings on both arenas.** Expected Build A: BLACK HOLE BRAWL 0/8.
- **T-POGO:**
  - On BLACK HOLE BRAWL Build A, drop a 0-fuel goat onto the core from 200 px above its surface, no input, for 10 s, and log fuel.
  - **If fuel ever reaches ≥ 30, the trampoline core is a refuel perch (a Pillar 2 defect).** Then `"tier": "bumper"` is added to BLACK HOLE
    BRAWL's gravity_source **in Build G from the start**. That's decided now, before data.
  - Rationale: a bumper core's 48 px hop is under `refund_rearm_min_px` 60, so it can't re-pay. A defect fix isn't a second tuning knob.
  - Record the outcome in PREREG.

### 5.3 Rigs, arms, seeds (fresh; no top-ups; a crashed or hung job is re-run once on the same seed, else dropped and reported)

| Rig | Setup | Arms | Seeds | Stages |
|---|---|---|---|---|
| **A: grav** | `seats=hum` (3 HumanSim5g + CPU L2, lives 1, ghosts ON, kills_to_win 999), `arena=` each of black_hole_brawl, gravity_gauntlet, moon_pit, `stages=15` | Build A, Build G | 25601-25606 per arena per arm | 3 × 2 × 6 × 15 = **540** |
| **B: circuit** | `seats=hum circuit=mayhem_mile stages=14` (session deck as shipped) | Build A, Build G | 25611-25620 per arm | 2 × 10 × 14 = **280** |
| **C: MEADOW (WK-257 falsifier)** | `seats=hum circuit=meadow_mile stages=20` | Build A only | 25621-25630 | **200** |

- **Order:** run order is seed-major with arms interleaved (A, G, A, G, ...).
- **Moon Pit:** Build G's JSON for moon_pit is identical to Build A's, so **its two arms are a pure repeat**: that's the noise check.
- **Wall estimate:** ~1,020 stages against WK-206's ~2,000 in 2 h 02 min on 2 lanes gives **~1-1.5 h**. BLACK HOLE BRAWL A-arm stages run long.

### 5.4 Metrics (same definitions as WK-206 `an206.py`; game time)
- **Tail (t2):** `tail.t2_s` per stage, the two-alive tail length (WK-206 §e).
- **Waits W:** `spectator.human_waits` per circuit (WK-206 §b), judged against the WK-190 gate: median ≤ 6, p90 ≤ 13, > 15 s ≤ 5 %, max ≤ 30.
- **W3:** the 3-alive phase p90 (WK-190 §3.2).
- **Info rows** (report only; they say *why*):

| ID | Info row |
|---|---|
| **D1** | Dry-finish share: stage-ending deaths in 2-alive tails with `fuel_max3` ≤ 20 |
| **D2** | Super-last share of credited KOs (WK-206 §d method) |
| **D3** | Golden: showdown entered share of tails; drops collected / spawned; median "first golden grab → stage end" |
| **D4** | Smashes landed per tail-second that didn't kill within 3 s |
| **D5** | Living-fighter boost share in the 2-alive phase (if logged) |
| **D6** | Edge of the stage-ending KO |

### 5.5 Bars

**Primary (all on the hum rigs):**

| ID | Bar |
|---|---|
| **P1** | BLACK HOLE BRAWL, Build G: tail median **≤ 8.0 s**, **and** P(t2 ≥ 16 s) G < A with one-sided Fisher **p < 0.05** |
| **P2** | GRAVITY GAUNTLET, Build G: tail median **≤ 8.0 s** and ≤ Build A's (point) |
| **P3** | MOON PIT, A + G pooled: tail median **≤ 8.0 s** (it's unchanged; the BACKLOG accept covers "the gravity arenas") |
| **P4** | MAYHEM circuit, Build G (rig B), ≥ 200 human waits: **inside the WK-190 gate on all four clauses**. Pre-registered exception: if only the max clause misses, by a single wait ≤ 35 s, with the other three inside, P4 passes and the max is recorded as a watch (a single extreme grows with n; WK-190 set it at n = 62) |

**Noise and replication:**

| ID | Check |
|---|---|
| **N1** | MOON PIT A vs G (identical): tail medians within **±2.5 s**, > 15 s wait shares within **±6 pp** |
| **N2** | BLACK HOLE BRAWL Build A tail median **≥ 12 s**, i.e. WK-206's 18.6 s (n 7) replicates |
| **n** | **≥ 60** two-alive tails per arena-arm on rig A; **≥ 200** waits per arm on rig B |

**Guardrails (Build G vs Build A, the two changed arenas pooled, rig A, human seats unless stated):**

| ID | Guardrail |
|---|---|
| **GR1** | Self-KO share (WK-206 definition) G − A **≤ +6 pp** |
| **GR2** | Uncredited top ring-outs < 4 s **≤ 8 %** of human stage starts per changed arena, and ≤ A + 4 pp |
| **GR3** | Credited share of stage-ending KOs G **≥ A − 5 pp** (prediction: it rises) |
| **GR4** | CPU motion health: stuck_secs per bot-stage G ≤ 1.5 × A and ≤ 0.10; well-pinned ≤ 0.01; no flagged blocked_ascent stage that A lacks |
| **GR5** | W3 3-alive p90 **≤ 8 s** on each changed arena (no new mid-stage stall) |
| **GR6** | 0 SCRIPT ERRORs, 0 hangs, 0 incomplete runs |
| **GR7** | **Rendered, looked at.** One WK-93 / Movie Maker recording per changed arena on Build G, bots 3/3/3/3, ≥ 1 full stage watched by QA. Arcs visibly bend toward the core (the orbit read is intact); no goat hops on the core > 3 s; no zero-boost island-to-island hop; at least one smash-out from inside the well seen. Plus a one-line felt verdict |

### 5.6 Pre-registered predictions and decision table

**Predictions (written before data):**

| ID | Prediction |
|---|---|
| **SP1** | BLACK HOLE BRAWL tail median: A **13-22 s**; G **5.5-9 s**; P(t2 ≥ 16 s) A 35-60 %, G 5-15 % |
| **SP2** | GRAVITY GAUNTLET tail median: A **6.5-10 s**, G **5-8 s** |
| **SP3** | MOON PIT pooled **5-8.5 s** |
| **SP4** | MAYHEM Build G: median 4.3-5.0, p90 10.5-12.8, > 15 s **2.5-5.5 %**, max 22-33 s |
| **SP5** | D1 dry-finish share on BLACK HOLE BRAWL A ≥ 50 %, G ≤ 35 %; D2 super-last G ≥ A; GR1 Δ −2 to +5 pp |
| **Forecast** | R1 ≈ 50 %, R2 ≈ 20 %, R-NOISE ≈ 10 %, R3/R4 ≈ 10 %, R5 ≈ 10 % |

**Decision table:**

| Row | Condition | Ruling |
|---|---|---|
| **R1 SHIP** | P1-P4, N1, N2, n, GR1-GR7 all pass | Level-designer commits the two §2.3 edits (plus `tier` bumper if T-POGO fired). DECISIONS line (§8 line 1); escape rule into the gravity-arena checklist. WK-256 closes |
| **R2 PARTIAL** | P2 + guardrails pass, P1 fails (BLACK HOLE BRAWL G tail median > 8 s) | Ship GRAVITY GAUNTLET's edit. BLACK HOLE BRAWL goes to **ladder step 2**: add `"tier": "bumper"` to its gravity_source (if T-POGO didn't already), then one rig-A re-run on BLACK HOLE BRAWL only (Build G vs G + bumper, 6 + 6 fresh seeds, same bars). Re-check P4 on that build |
| **R3 GUARDRAIL** | Primary passes, GR1 or GR2 fails | No ship. The designer re-rules from the per-death decomposition, separating "recovery got harder (intended)" from "spawn / GO exits" (WK-NEW-b territory) |
| **R4 FALSIFIED** | N2 and n pass, P1 and P2 both fail | The escape rule isn't the cause. The edits aren't shipped. **Ladder step 3**: a separate spec for a per-arena `showdown_delay` override (code; a level-JSON field; candidate 3.0 s on gravity arenas), decided by its own A/B. Pillar 5 check required (one rule everywhere vs a per-arena exception) |
| **R-NOISE** | N2 fails (Build A BLACK HOLE BRAWL tail median < 12 s) | WK-206's 18.6 s (n 7) didn't replicate. No level change. WK-256 is judged on rig B's Build A: inside the gate → close as noise (DECISIONS line); outside → designer re-reads with the D rows |
| **R5 NO RULING** | N1 fails; any n short; GR6 fails | Report, fix or resize (+3 seeds per arena-arm), re-queue |

- **Ladder discipline (FEEL §0):** one lever per step. Steps 2 and 3 run only if the row above sends them.
- **Fence:** no timer, no shrinking well or boundary, no change to the SD trigger. Owner rulings: no timer ends a stage, SD only on a double KO,
  camera rules, LIVES 1.

---

## 6. WK-257 falsifier read (rig C, Build A)
- **Inputs:** HEAD build, fresh seeds, ≥ 300 human waits.
- **Pass:** > 15 s ≤ 6.5 % **and** max ≤ 30 s **and** p90 ≤ 13.5 s. Then WK-257 closes (§8 line 2).
- **Fail:** reopen as a level item with the §3 pre-named lever (its own spec and A/B).
- **Also report** the per-arena breakdown of long waits (`waits206.py`) and the GRASSY EXPANSE / HIGH PASTURE tail medians.

---

## 7. Pushback and notes
- **"Start showdown pressure earlier on gravity kill shapes"** is rejected as the primary (§1.2):
  - the showdown already runs for 12+ s in these tails;
  - an earlier start saves at most 3 s;
  - a per-arena showdown clock is a rule players can't read (Pillar 5);
  - it adds pressure whose payoff (the smash) the well still cancels.
  - It's kept as ladder step 3.
- **"A sudden-death trigger or a timer for long duels"** is fenced. SD is double-KO only and no timer ends a stage (owner rulings, WK-190 §8).
- **"Restore BLACK HOLE BRAWL's lethal core"** is rejected. It was a suicide blender with 0 credited kills (93b5357).
- **"Ghosts make long waits fine"** is rejected past 15 s (§1.5). It's accepted under 15 s, and that's why WK-190's share was accepted.
- **Note for art-director and level-designer (not this item):** BLACK HOLE BRAWL's core draws as a lethal event horizon but is a bounce body (a
  trampoline tier today). A "looks deadly, isn't" read is a Pillar 5 question for the next arena-art pass.

---

## 8. Proposed DECISIONS lines (for the director; not written by this spec)
1. "2026-12-06 WK-256 RULED (a) (docs/specs/wk256_circuit_waits_2026-12-06.md):
   - MAYHEM's long waits are the gravity arenas: 18/21 > 15 s waits; BLACK HOLE BRAWL's tail median is 18.6 s.
   - Cause: the well cancels the finishing hit (v_esc = √(2·g·(radius − body_r)) vs the 1650 px/s Lv0 floor smash).
   - Escape rule for Brawl wells: v_esc ≤ 1600.
   - BLACK HOLE BRAWL g 1100 → 850, GRAVITY GAUNTLET 1000 → 900; MOON PIT unchanged (control).
   - Decided by WK-256b (two builds; grav rig 540 stages + MAYHEM circuit 280; P1-P4 / N1-N2 / GR1-GR7, rows R1-R5).
   - Showdown timing unchanged (ladder step 3 only)."
2. "2026-12-06 WK-257 RULED (c):
   - MEADOW MILE > 15 s 6.2 % vs 5 % is a tolerance miss: ~4 of 325 waits, CI [4.0, 9.3] %, worst arena 25 % of the long waits, tame-by-design
     arenas, OFF 7.3 %.
   - Closes if WK-256b rig C (fresh seeds, ≥ 300 waits) has > 15 s ≤ 6.5 %, max ≤ 30, p90 ≤ 13.5; otherwise it reopens with the GRASSY
     EXPANSE side-blast lever (−560/4320 → −480/4240)."
3. "2026-12-06 WK-190 gate at batch scale (HumanSim rigs, n ≥ 200 waits):
   - A > 15 s miss of ≤ 1.5 pp where no arena family holds ≥ 40 % of the circuit's long waits is a **tolerance miss**. It becomes an item only if
     a fresh-seed re-run misses again.
   - A concentrated miss (≥ 40 % from one arena family, as with MAYHEM's 86 %) is an item at once.
   - The 15 s line itself stays: it's where a ghost's three puffs run out."
