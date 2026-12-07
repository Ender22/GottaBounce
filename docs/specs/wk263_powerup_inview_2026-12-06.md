# WK-263: regular power-ups spawn only where the players can see them. Spec + pre-registration

- Author: game-designer, 2026-12-06. Status: **PRE-REGISTERED, nothing built.** Next: level-designer (§6, two far-island spawners),
  gameplay-programmer (§3 rule, §8 telemetry, switch OFF by default), then QA: step 0 survey (§9.1), the A/B (§9.2), and the rendered
  checks (§9.4). The director rules from the §9.5 table.
- Sources: BACKLOG WK-263 / WK-253 (f22621f) / WK-226e (b7b4c20, CD12-01); `src/systems/PowerupSpawnDirector.gd` (`_pick_point`,
  `_start_telegraph`, `claim_point`); `src/systems/ShowdownDirector.gd` (`fair_point`, `_view_rect`); `src/entities/PowerupBubble.gd`;
  `src/core/InputBot.gd` `_tick_powerup` (bots never seek regular bubbles); spec `docs/specs/v1_powerups.md` §4; spec
  `docs/specs/wk226_golden_fairness_2026-11-21.md` §3.1 (race model), §9-§10.x (WK-226c filter failure), §10.d-§10.e (spawner moves);
  `tools/out/wk/WK-253/*_after_share.json`.
- **Provenance caveat:** this session had no shell, so I couldn't run Godot or Python. No new data was produced. The chance-fail figures in
  §9.3 come from **stated assumptions** (per-pick SDs, picks per run, cluster design effect 2). Step 0 (§9.1) measures those inputs. If any
  is off by more than 50 %, QA re-derives the **chance-fail column only** before the A/B. The bars, formulas, lanes, seeds and constants
  stay as written.

---

## 1. Player fantasy

"A sparkle appears on my screen, so I fly for it."

- The 1.0 s converging sparkle is the **starting gun for the scramble** (v1 §2). A starting gun that fires off-screen starts no race.
- A bubble nobody can see is **not a dare**. "Uncollected bubbles never despawn: a standing dare" (v1 §4) only works if the dare is
  visible. Unseen, it is a **dead cap slot**. With `pu_max_on_field` = 2, one unseen bubble removes half of the stage's power-up
  supply, and a stage median is ~14 s, about two beats (CD12-01).
- The far island should be **a prize you can see across the void**. A bubble on Moving Yard's far yard, next to the rotor, sits
  2,000 px of carts and void from the fight. That is the game in one picture: **fly a real distance, dodge the blade, grab it, and get
  smashed for it.** Today that spot can't exist, because CD12's on-frame rule and a uniform pick conflict.
- Pillar 5 (readable chaos): everything that changes the fight has to happen where the players are looking. Bots ignore the frame. Humans
  can't.

## 2. Diagnosis

### 2.1 The rule today (`PowerupSpawnDirector._pick_point`)

1. The beat fires when the timer runs out (first at `pu_first_spawn` 2.5 s after BOUNCE!, then `pu_spawn_interval` 7.0 s after the previous
   bubble went live). At cap (2 regular bubbles), it re-checks every `CAP_RETRY` 0.5 s.
2. **Pick:** uniform over every `powerup_spawner` except the last one used. While a golden claim is live, claimed points are removed
   first, and "every point claimed" makes the director wait.
3. **The camera is never consulted.** A regular bubble never expires. Only sudden death (pop) and stage end (field sweep) remove it.
4. **Latent stacking bug (found while reading, never measured):** "not the last point" is the only exclusion. A, B, then A again
   (after B is collected and A is still live) spawns a second bubble **on top of** the live one at A. Two overlapping 72 px bubbles read as
   one, and a single touch takes the first.

### 2.2 Why bubbles land off-frame

- The camera frames every in-bounds living goat (owner rule 2) and can't zoom in past `cam_close_fraction` 0.75 of the camera bounds.
- On a wide arena, the 25 % or more of the bounds that isn't framed is always on the side **away from the goats**. A spawner there is far
  from every goat.
- With 3 spawners and a uniform pick, an off-frame spawner gets 1/2 of the picks whenever it is eligible. Bots don't seek regular bubbles
  (`_tick_powerup`: "No seeking/strategy yet"), so that bubble is only collected by accident. It holds a cap slot until stage end.
- Known shares at HEAD (WK-253 after-probes, rendered, L3 CPUs):
  - Moving Yard 4P: (500,900) 97.7 %, (2900,900) 100 %, (2900,480) 100 %. The worst spots were already moved by WK-226e and WK-253.
  - Crosswind S4 (3720,480): 54-79 %.
  - The far islands themselves are on screen 6-36 % in 3P / 4P. A spawner there under today's rule would sit unseen for most of its life.
- **Unknown:** the off-frame share on the rest of the ~94 brawl arenas. Step 0 measures it and states the premise check (§9.1, bar P0).
  If the premise fails, this item does not ship for readability alone.

## 3. The rule (one rule, switch `wk263_inview_on`)

**At the moment a regular beat fires, pick uniformly among the eligible spawners. A spawner is eligible only if the player can see it.
If no spawner is eligible, hold the beat. Never spawn off-frame and never fall back to a hidden spot. A live regular bubble that stays
unseen for 4 s, with no goat near it, quietly retires.**

### 3.1 Eligibility (all of these, evaluated at telegraph start)

| # | Test | Why |
|---|---|---|
| E1 | Not claimed by a live golden drop (WK-169c, unchanged) | as today |
| E2 | **Not occupied:** no live regular bubble within `wk263_occupied_px` (72 = one bubble diameter) of the point | fixes the §2.1 (4) stacking bug |
| E3 | **In frame:** inside the live camera's visible world rect inset by `wk263_view_inset_px` (120 **screen** px, divided by zoom, exactly as `ShowdownDirector.fair_point`) | the sparkle and bubble are seen |
| E4 | **Not under a HUD corner card:** the point's screen position is outside the four corner zones, x < `wk263_card_zone_w_px` (340) or x > 1920 - 340, **and** y < `wk263_card_zone_h_px` (200) or y > 1080 - 200 (1080p reference, scaled by viewport / 1920x1080) | same zones as WK-226e's measurement; a bubble behind GRIT's card is not seen |
| E5 | Not the last point used, **unless** the beat has been held for >= `wk263_relax_after_s` (3.0 s) and the last point is the only E1-E4 survivor | no back-to-back same spot as today; relaxes before a whole beat is lost |

- **Pick:** uniform random over the survivors.
- **No survivor:** hold the beat. Re-check every `wk263_hold_retry_s` (0.5 s = `CAP_RETRY`). There is no catch-up: the next beat's clock
  starts when this bubble goes live, as today.
- **Golden drops are unchanged.** `fair_point` keeps its own in-view rule and fallback. This rule is for regular bubbles only.

### 3.2 Off-frame retirement (live regular bubbles only, never golden)

- **Off-frame:** the bubble's centre is outside the visible world rect grown by `PowerupBubble.RADIUS` (36). In other words, not one
  pixel of the bubble is on screen.
- **The clock:** game seconds, pause- and hit-stop-aware, the same as the golden `life` clock. It counts continuous off-frame time and
  resets to 0 on any frame where the bubble is on screen.
- **The guard:** the clock also resets while any **living** goat (in bounds or recovering off-screen) is within `wk263_offframe_keep_r`
  (700 world px).
- **Retirement:** when the clock reaches `wk263_offframe_expire_s` (4.0 s), the bubble calls `pop()`. That plays the burst only, which is
  off-screen, and no SFX or grant. The freed cap slot is picked up by the director's normal cap re-check.

### 3.3 Constants (all in `Tuning.gd`, lane G, `wk263_` prefix; env `GB_WK263` "0" / "1")

| Constant | Value | Rationale |
|---|---|---|
| `wk263_inview_on` | `false` until §9.5 rules | A/B switch, as every WK item |
| `wk263_view_inset_px` | 120.0 (screen px) | **Equals `showdown_drop_view_inset`:** one frame rule for every prize, so players learn "prizes appear where I can see." At wide-arena zooms (0.41-0.6), 120 screen px = 200-290 world px. That keeps the 72 px bubble and its 150 world px converging ring (62-90 screen px at those zooms) fully on screen, and leaves headroom for the camera drifting during the 1.0 s telegraph. |
| `wk263_card_zone_w_px` / `_h_px` | 340 / 200 | WK-226e's "under a HUD card" zones (cards ~265 x 125 + keyline + TV-safe 4 %). They found a spot hidden behind a card 5.4 % of ticks, so this is a real failure, not a theoretical one. |
| `wk263_hold_retry_s` | 0.5 | = `CAP_RETRY` (one cadence for every skipped beat) |
| `wk263_relax_after_s` | 3.0 | Six retries, 43 % of the 7.0 s interval. Holding longer would cost a whole beat in a ~14 s stage, and the last point is on screen anyway (no readability cost). |
| `wk263_occupied_px` | 72.0 | One bubble diameter (2 x `RADIUS`): two bubbles closer than this overlap visually |
| `wk263_offframe_expire_s` | 4.0 | About the time to fly across a 3,200 px frame at `normal_boost_max_speed` 800 px/s: if nobody brought the bubble into view in that time, nobody is going for it. It is under the 7.0 s interval, so the freed slot can still be refilled inside a median ~14 s stage. It is also well over a human see-and-commit time (~0.25 s reaction + a boost). |
| `wk263_offframe_keep_r` | 700.0 | 0.875 s of flight at 800 px/s, under one boost. A goat that close may be about to bring the bubble on screen, so the game must not delete a prize from under someone mid-approach. |

## 4. Edge cases (programmer: implement exactly)

1. **No camera / zero-size view** (boot placeholder, headless without a camera): behave exactly as today (uniform over E1 + E5 only)
   and log `kind: "noview"`. Expected count in the batch: 0.
2. **One-spawner level:** E5 never applies. If the single point is off-frame, hold.
3. **Zero spawners** (sports courts, Trials): unchanged. Spawning stays disabled.
4. **Every spawner claimed** (WK-169c `-2` path): unchanged (`wk169c_claim_waits`). If some points are unclaimed but none passes E2-E4,
   it is a view hold: count it as `wk263_holds`, separately.
5. **Telegraph in frame, then the frame moves** (a KO re-frames, or a goat flies off): the bubble still goes live (the telegraph was
   seen). §3.2 then applies.
6. **Off-screen goats** (recovering past the frame edge, WK-36 magnifier bubbles) count for the keep-radius guard. They don't count for
   E3, which is the frame, not the goats.
7. **Sudden death:** unchanged (spawning off, live bubbles pop). The retirement clock dies with the bubble.
8. **Stage end:** unchanged (the field sweep).
9. **Golden claim upgrade-pop** of a regular bubble: unchanged. The retirement clock dies with it.
10. **Stage start:** the camera snaps during STAGE_INTRO. The first beat is 2.5 s into COMBAT, so the frame has settled. No special
    case.
11. **Regular bubbles that collide with nobody:** bots still collect only by touch. This rule doesn't change bot behaviour. That matters
    for reading the "collected" metrics (§9).
12. **Hit-stop / pause:** the hold and retirement clocks use physics delta, as the director's timer does.

## 5. Alternatives considered (and why not)

- **Fallback to the nearest off-frame spawner (or to "all") when none is in view.** Rejected, and this is **the WK-226c lesson**.
  - The spawner just outside the frame sits beyond the **extreme** goat. It hands the bubble to that goat: the lopsided pick, by
    construction.
  - In WK-226c the hazard filter's fallback doubled the `fallback` kind (51 -> 100 drops, 76 of those 100 decided) and cost +5.3 pts
    decided, paired.
  - Holding costs supply, not fairness, and §9 measures supply directly (S1, S2).
- **In-view weighting** (off-frame spawners kept at a low weight). Rejected. Any non-zero weight still spawns unseen bubbles and still
  clogs the cap. It halves the readability fix and keeps the whole cost.
- **Fairest-gap pick among in-view spawners** (the WK-226 golden rule). Rejected for regular bubbles.
  - The golden drop is the showdown's decisive race. A regular bubble is a beat (v1 §4).
  - A deterministic "fair" spot is a predictable spot, and a predictable spot is a camping spot (Pillar 2).
  - Randomness among visible authored spots keeps the scramble open. F1 checks that it doesn't get *less* fair than today.
- **Synthetic regular spawn points** (WK-189-style). Rejected. Authored spawners encode "contested airspace, never inherently suicidal"
  (v1 §4) plus the WK-226d sweep margins. A synthetic point inherits neither.
- **Off-frame spawn plus an edge marker** (WK-210b-style). Rejected for now.
  - In 4P the edge already carries up to four WK-36 goat bubbles.
  - It keeps the cap clog.
  - A marker for a bubble nobody can reach in time is noise, not a dare.
- **Expire every uncollected bubble after N s.** Rejected. A **visible** standing dare is good design (v1 §4). Only the invisible ones
  retire.

## 6. Far-island prizes: they come back, under the rule (level-designer)

With E3, a far-island spawner is only ever picked while the island is in frame. That is exactly when it can lure someone: the fight has
drifted toward it, or a goat is already there. CD12's on-frame objection then no longer applies.

| Arena | New `powerup_spawner` (start point) | Why there |
|---|---|---|
| moving_yard | **(4960, 900)**, 100 px above seat 1 (4960,1000) on the far yard's left-edge refuge (x 4900-5050) | It is the island's inner end, the part of the far yard the frame shows first (frame centre >= ~2,930 at 4P zoom). It mirrors the A goat's home spawner (500,900), which gives the 2P mirror duel (A vs B) a home prize on **both** sides. Today only A has one. Reaching it from the centre is 2,060 px across two 530 px void gaps (FLY), and staying is a rotor dodge (DODGE). |
| foundry_smelter | **(3215, 900)**, 100 px above seat 1 (3215,1000) on island C's left-edge refuge | Same reasons: the inner end of the hammer island, nearest the crusher axis (frame centre >= ~1,790), and a mirror of A's (450,900) home prize for 2P A vs C. |

**Constraints (hard; v1 §4 + WK-226d):**

- Each new point must pass the WK-226d offline sweep scan (`tools/out/wk/WK-226d/scan.py`, golden pad 103.2) with **margin >= +60 px**,
  because the spawner list is shared with golden drops.
- It must sit over the island's deck x-range (no void-gap point, director ruling) and >= 200 px inside every blast line.
- **Search if the start point fails:** step y down in 20 px steps to 960 (further from the blade's apex), then x toward the island's inner
  edge (not below deck-left + 36). If nothing passes, **no spawner on that island**. Write down why in the `_note`. Never put a prize
  inside a sweep.
- Each spawner's `_note` must say "WK-263: legal only under wk263_inview_on". If §9.5 rules the switch OFF, these two points are
  **removed** in the same commit.
- **Golden:** the far point joins `fair_point`'s candidates too (in-view, gap-first). G4 checks that no golden drop lands in a sweep.

**Not added now:** Gravity Gauntlet's hammer island (WK-253 ruled it fine and rewrote its intent), and Crosswind (S4 already holds
(3720,480)). Revisit them after §9.5 passes, one arena at a time, with the same constraints.

## 7. Fantasy-fit check (GAME_ESSENCE)

- **FLY:** a seen sparkle is a reason to boost now. Today about 1 in 3 beats on a wide arena may fire where nobody looks, which is a
  wasted reason to fly (P0 measures how often). The far-island prize is a 2,000 px flight plus a blade dodge, the verb at full size. R2
  reports the distance from the nearest goat to seen prizes, so we can tell the rule didn't turn prizes into handouts dropped on the fight.
- **SUPER-SMASH:** two goats racing to one visible bubble collide over it. A bubble nobody sees creates no collision. F1 checks the
  geometry didn't tilt toward "nearest goat gets it free".
- **BOUNCE / no camping (Pillar 2):** E2 removes stacked bubbles. E5 keeps no back-to-back, and F2 caps relaxations and the share of any
  one spot. F3 gates "already parked on it" grabs.
- **Readable chaos (Pillar 5):** P1 (seen telegraphs) and P2 (unseen cap time) are the point of the item.
- **What bots can't show:** CPUs never chase regular bubbles. The batch proves the **geometry** (where and whether prizes are seen).
  Whether a seen far-island prize **pulls a human across the void** is judged at the next creative-director playthrough with a
  human-style seat (R3, reported, not gated).

## 8. Telemetry (both arms; `round_stats.wk263`)

- **Per beat that fires** (pick or hold end):
  - t, arena, N, the living goats' `[x,y]`, the view rect `[x,y,w,h]`, zoom;
  - per spawner `{i, x, y, inview(E3), card(E4), occupied(E2), claimed(E1), last}`;
  - `pick`, kind (`inview` / `relaxed` / `noview`; OFF arm: `today`), `held_s`;
  - d1, d2 (the two nearest living goats to the pick);
  - `dec_pick`;
  - the paired expectations: **`e_today_dec`** (mean decided indicator over **today's** candidate set = all points minus last minus
    claimed, on far-island arenas **excluding the new WK-263 point**, identified by coordinates), **`e_rule_dec`** (the same over the
    E1-E5 set), and **`e_today_off`** (the share of today's candidate set failing E3 or E4).
  - Both arms log both expectations, so the OFF arm replicates the paired test on its own play.
- **Per regular bubble:** pick i, t_tel, t_live, `seen_tel_s` (seconds of the 1.0 s telegraph the point sat inside the visible rect inset
  40 screen px and outside E4), `onscreen_live` (at t_live), life_s, `offframe_s` (total), end (`collected` / `retired_offframe` /
  `sd_pop` / `round_end` / `claim_pop`), collector, collector's distance at t_tel.
- **Per run:** `wk263_holds`, total hold seconds, the longest hold, `relaxed` count, `stacked` spawns (a new bubble within 72 px of a live
  one: ON 0 by construction, OFF measured), seconds at cap with >= 1 off-frame bubble.
- **"Decided"** is WK-226 §3.1's race model, taken over the nearest two living goats: **d2 > max(d1, 800) + 300** (T 1.0 s telegraph,
  v 800 px/s, 0.375 s margin). Telegraphs with fewer than 2 living goats are logged and excluded.

## 9. Pre-registered measurement

### 9.1 Step 0: survey and premise (OFF build with §8 telemetry, before any A/B data)

- **Rig:**
  - headless RecordBoot `--fixed-fps 30`, brawl, single arena, `levels=3,3,3,3` (4 L3 CPUs), lives 3 (no `eliminate`), `seconds=120`;
  - **every brawl arena**, seed 131 (fresh), `GB_WK263=0`;
  - ~94 runs, 2 Godot max (~50 min).
- **Smoke first:** one headless and one rendered run of the same arena (`the_cliff`) must log view rects of the same size, 1920 x 1080 /
  zoom within 1 %. If they don't, all view-based bars move to rendered runs.
- **Output:** per arena, mean `e_today_off` and the realized off-frame share at telegraph. Also the per-pick SD of
  (`e_rule_dec` - `e_today_dec`), picks per run, and run-level ICC, which are the inputs to §9.3's chance-fail column.
- **Lane selection (frozen in `tools/out/wk/WK-263_data/PREREG_263.json` before the A/B):** the **main lane** is the 4 arenas with the
  highest mean `e_today_off`, excluding moving_yard and foundry_smelter. Ties go to the wider camera bounds.
- **P0 (premise):** the pooled `e_today_off` over all arenas >= 2 %, **or** the main lane's >= 8 %.
  - If P0 fails, the readability problem is too small to justify the rule on its own merits. QA still runs §9.2's far-island lane only,
    and the director rules whether to ship the rule for the far islands alone. That is a design call, written in DECISIONS.

### 9.2 The A/B

- **Build:** one build containing the §3 rule (switch) **and** the §6 levels. The arms differ by env only (`GB_WK263=0` / `1`). The OFF arm
  on the far-island lane is therefore "spawner added, rule off", the cost of the spawner without the rule. Its "today" baseline is the
  paired `e_today_*` (HEAD's point set), never the OFF arm's realized numbers.
- **Seeds:** fresh **141-145**. The programmer greps `tools/out/wk/*/PREREG*.json` and every `run*.sh`. If any of these seeds was
  used, shift the whole range by +10.
- **Main lane:** 4 arenas x {3P `levels=3,3,3`, 4P `3,3,3,3`} x 5 seeds = 40 runs per arm, `seconds=300`, lives 3.
- **Far-island lane:** moving_yard, foundry_smelter x {2P, 3P, 4P} x 5 seeds = 30 runs per arm.
- 140 runs, ~2 min each, 2 streams (one per arm), ~2.5 h.
- **n rule:** >= 900 ON picks on the main lane (expected ~1,200: ~30 beats per 300 s run). Remedy, once only: seeds 146-147 on that lane,
  both arms.
- **Clustering:** picks cluster within runs. Every binomial SE below carries a design effect of 2, and the run-level spread is reported
  next to every gated rate.

### 9.3 Bars (ship requires all of them, on the main lane unless stated)

| ID | Bar | Today / OFF (expected) | Predicted ON | Chance-fail (assumptions in header) |
|---|---|---|---|---|
| **P1a** (construction) | ON telegraphs whose point fails E3 or E4 at telegraph start = **0** | `e_today_off` on the lane: >= 8 % (by lane choice) | 0 | ~0 (deterministic) |
| **P1b** (seen) | ON share of regular bubbles with `seen_tel_s` >= 0.5 s **>= 0.95** | ~0.80-0.92 (the realized complement of off-frame picks) | 0.98-0.99 (only KO re-frames move a 120 px-inset point out within 1 s) | true 0.98: ~0; true 0.96: 0.11 (SE 0.8 pt at n 1,200, deff 2) |
| **P2** (unseen cap time) | Share of regular-bubble live-seconds spent off-frame: ON **<= 0.5 x OFF** and ON **<= 5 %** | 10-30 % (never retired, bots don't fetch) | <= 3 % (post-live drift, capped at 4 s by retirement) | ~0 if OFF >= 8 % |
| **S1** (supply) | Regular bubbles gone live per COMBAT-minute: ON **>= 0.90 x OFF** | measured | 1.00-1.15 x (retirement frees clogged slots and outweighs holds) | true 1.00: 0.04; true 0.95: 0.19 (SE ~5.8 % on the ratio) |
| **S2** (hold cost) | Hold seconds <= **5 %** of COMBAT time **and** beats held > 3 s (relaxed or longer) <= **5 %** of beats | 0 | ~1-2 % / ~1-3 % | low (deterministic geometry; rises only if a lane arena frames a single spawner for long stretches, which is exactly the failure to catch) |
| **F1** (fairness, paired, **primary**) | mean(`e_rule_dec` - `e_today_dec`) over ON-arm picks **<= +3.0 pts** pooled, and **<= +5.0 pts** in each of 3P and 4P. Far-island lane pooled (2P incl.) **<= +5.0 pts** | today's expected decided share, measured (no prior data) | -4 to +1 pts. Off-frame spots sit beyond the extreme goat (one-sided, often decided), and in-frame spots sit among the goats. The sign is uncertain, so the bar is non-inferiority. | pooled at true 0: ~0.0001; +1: 0.007; +2: 0.11; +3: 0.5 (SD 0.20 per pick, SE 0.82 pt). Per-N at +2: 0.005. Far lane at +2: 0.001 |
| **F2** (no favourite spot) | Every arena x N cell with >= 3 spawners: the most-picked spawner's share of ON picks **<= 0.65**; `relaxed` picks **<= 3 %** of ON picks; `stacked` spawns ON **= 0** | uniform ~0.33-0.50; stacked measured | 0.40-0.55; relaxed ~1 %; 0 | per cell at true 0.50: 0.0025 (n ~150, SE 5.3 pt); 14 cells: ~0.035 family |
| **F3** (no parked grabs) | Collected regular bubbles whose collector was within 250 px of the point at t_tel: ON **<= OFF + 5 pts** | measured (bots collect by touch only) | +0 to +2 pts (prizes nearer the fight) | true 0: 0.03; +2: 0.14 (n ~600 collected per arm, SE 2.7 pt) |

**Guardrails (gated):**

| ID | Guardrail | Bar |
|---|---|---|
| G1 | `SCRIPT ERROR` in any run log (both lanes, both arms) | = 0 |
| G2 | Self-KO share (uncredited / all deaths), main lane | ON <= OFF + 0.05 (chance-fail at true 0: ~0.003). Far-island lane: hazard deaths per stage per arena are **reported** (a prize beside the rotor is meant to cost lives) |
| G3 | Bot motion health per CPU-minute (`stuck_episodes`, `underside_bounces`) | ON <= 1.2 x OFF + 0.05 |
| G4 | Golden drops on the far-island lane with `sweep == true` | = 0 (plus the offline scan, FI1). Golden decided share on those arenas is reported, ON vs OFF |
| FI1 | Offline: both new spawners pass `scan.py` at margin >= +60, over the deck, >= 200 px inside the blast lines | pass, or the island gets no spawner (§6) |

**Reported, not gated (each with a prediction):**

| ID | Metric | Prediction |
|---|---|---|
| R1 | Realized (unpaired) decided share of picks, ON vs OFF, with the run-level spread | Within +/- 3 pts. Unpaired arms are noisy (the WK-226c lesson), which is why F1 is paired. |
| R2 | Seen-prize distance: median d1 and the share with d1 > 527 px (beyond a spring bounce's reach, so it needs a boost) over **seen** picks, ON vs OFF's seen picks | Equal within 10 %. The rule removes unseen picks; it doesn't move seen ones. |
| R3 | Far-island pull: the far-island pick share per N, the island's on-screen share, and goat-seconds on the island, ON vs OFF | Pick share 5-15 % (4P) to 25-35 % (2P); pull ~0 with bots (they don't seek regular bubbles). Judged at the next CD playthrough. |
| R4 | `retired_offframe` count and share of bubbles; collected share | Retired 3-10 %; collected share up |
| R5 | Holds per run, longest hold, `noview` count | Longest < 6 s; `noview` 0 |
| R6 | The step-0 per-arena `e_today_off` table, all ~94 arenas | Names the arenas a later level pass should look at; no bar |

### 9.4 Rendered checks (accept, after the batch, all stills LOOKED at)

1. **Main lane:** the arena with the highest `e_today_off`, 4P, ON, 1080p, port per PIPELINE. Stills at t_tel, t_live and +2 s for
   >= 5 consecutive beats. Pass: every sparkle and bubble is on screen, none under a card, nothing stacked.
2. **Far islands:** moving_yard and foundry_smelter, 3P, ON. One WK-93 recording each containing >= 1 far-island telegraph, with stills
   at t_tel, t_live, and at both hammer apexes while the bubble is live. Pass: the bubble reads; it is clear of the blade at every phase;
   no card covers it; a goat's flight toward it (if any) reads as a commit across the void.
3. **Retirement:** one forced case. A fixture holds the 4 goats on the left after a far-right spawn, ON. Pass: the bubble pops 4.0 s
   (+/- 1 frame) after it left the frame. Then move a goat within 700 px of an off-frame bubble: the clock resets and nothing pops.

### 9.5 Decision table (director)

| Result | Action |
|---|---|
| P0 pass, all of P1a / P1b / P2 / S1 / S2 / F1 / F2 / F3 / G1-G4 / FI1 / rendered pass | `wk263_inview_on = true`; far spawners stay; DECISIONS entry; BACKLOG [x]; CD playthrough reads R3 |
| F1 fails | **Not shipped**, spawners removed. Back to the designer: the next candidate is a gap-aware pick among in-view spawners, pre-registered separately. Never a filter plus a lopsided fallback. |
| Only P1b, P2 or S1/S2 fail | Not shipped. The designer re-tunes `wk263_view_inset_px` / `relax_after_s` / `offframe_expire_s` with a new pre-registration (no loosening of bars on the same data). |
| F2 or F3 fails | Not shipped (Pillar 2). The designer decides between a per-spot cooldown and a wider eligible set. |
| Only FI1, G4 or rendered check 2 fails on an island | Ship the rule. Remove that island's spawner. File a level item. |
| P0 fails (premise too small) | §9.1's far-island-only path; director ruling in DECISIONS |

**Fail handling:** the switch stays false, the patch goes to `docs/wip/`, BACKLOG gets [~], a DECISIONS entry is written, and the
commit is docs-only (house rule).

## 10. Build notes (size S build, M QA)

- **gameplay-programmer:**
  - `PowerupSpawnDirector._pick_point`: an E1-E5 filter behind the switch (OFF = today's code byte for byte). Read the view rect the
    same way as `ShowdownDirector._view_rect` (`runner._camera`, viewport size / zoom). Do not duplicate the math with a drift; a
    shared static helper is fine.
  - The hold path in `_start_telegraph` (new return code, like the `-2` claim wait).
  - The retirement clock in `PowerupBubble._physics_process` for non-golden bubbles when the switch is on. It reads the camera via
    `get_viewport().get_camera_2d()`.
  - §8 telemetry in both arms.
  - Constants in `Tuning.gd` with `# WK-263` tags; env hook `GB_WK263` next to `GB_WK226`.
  - About 80-110 lines. Parse gate, then a 1-run smoke per arm: 0 errors, `wk263` records present, ON P1a = 0.
- **level-designer:** §6, both spawners, FI1 evidence, `_note`s. Same commit as the build, before step 0's freeze.
- **QA:** §9.1, then `PREREG_263.json` (lane, seeds, re-derived chance-fail), then §9.2 (`run263.sh` modelled on `run226c.sh`), `an263.py`,
  and §9.4. Evidence goes in `tools/out/wk/WK-263_data/`. Max 2 Godot processes.
- No art, no UI, no bot change. (A bot regular-bubble seek is its own future item, spec v1 §7. It would make R3 measurable, and it is
  not needed for this rule.)

---

## § Step 0 designer ruling (2026-12-07)

- Author: game-designer. Inputs: rule-OFF data only, from `tools/out/wk/WK-263_data/STEP0_REPORT.md` and `analysis/step0_table.csv`,
  `step0_lane_detail.txt`, `step0_f2_risk.txt`, `step0_eligible_count.txt`, `step0_rederive_f1.txt`. I also read the raw step-0 `sp[]`
  records for 3 arenas outside the top 12 (D2.4).
- **There is no ON data. Every lane, bar and chance-fail change below is PROSPECTIVE.** It is made before the A/B, is frozen into
  `PREREG_263.json` before any A/B run, and is not fitted to any outcome. Where this section conflicts with §9, this section wins.
  §1-§8 and §10 are unchanged.
- Unchanged: P0 = **PASS** (pooled 30.6 %; the new lane is 44.9 %). Smoke = PASS, so view bars stay on headless runs.

### D1. Verdict: the lane rule was wrong and one bar unit was wrong. The rule is fine. **No rebuild** (build stays b0ca150)

1. **What a player sees today on a narrow-frame arena.**
   - Take single_swing. Spawner 0 (500,900) is in view and clear of the cards on 13/13 beats. Spawners 1 and 2 are in view on 1/13
     and 2/13.
   - 7 of 13 picks go off-frame. Nobody sees them, bots never fetch them, and they hold a cap slot: 77 % of bubble live-time is off-frame.
   - So the bubbles a player actually sees are already nearly all at spawner 0. The variety in today's pick log is **invisible
     variety**.
   - The other three are the same: foundry_press_and_crack's (3760,900) and twin_towers' (2980,40) were in view on 0 % of step-0 beats,
     and zenith shows one spawner on 7/11 beats.
2. **What the rule changes there.**
   - Bubbles still appear at the same single spot, but now every one is seen, and the cap is no longer clogged by bubbles nobody can see.
   - A hold is invisible to a player. Nothing was promised, so nothing is missing.
   - Seen supply goes **up**, not down. The 3 s relax spaces repeats at ~10 s instead of 7 s, which slightly *lowers* the value of camping
     that spot.
   - The harm F2 exists to catch is real: "it always comes at the same spot, so I park there" (Pillar 2). But on these arenas that harm is
     **already in the seen experience today**. It comes from authoring (two of three spawners sit where the camera never goes). The rule
     exposes the problem; it doesn't create it.
3. **Therefore F2 is mis-specified on narrow-frame arenas.**
   - F2 counts all picks. The OFF baseline's "uniform 0.33-0.50" includes picks nobody saw, so on those arenas F2 would fail the rule for
     showing the problem.
   - On arenas where the camera usually frames >= 2 spawners, ON's picks are all seen, so F2 measures what players see and is valid as
     written.
4. **I was also wrong in §9.3 S2.** The S2 chance-fail note ("rises only if a lane arena frames a single spawner ..., which is exactly the
   failure to catch") treated an arena property as a rule failure. S2 is about supply lost to holds on typical geometry. The
   narrow-frame case is now tested separately, in seen terms (D4).
5. **Rule changes rejected:**
   - **Fall back to today's pick when < 2 spawners are in view.** This puts off-frame spawns back on exactly the arenas where off-frame is
     worst (foundry_press_and_crack 72 %). It undoes the item where it matters most, and it is the §5 / WK-226c lopsided fallback again.
   - **Allow the last point at once when it is the only one in view (drop the 3 s relax).** That means the same spot every 7 s instead of
     ~10 s: more camp value. It also gives up the only window in which the frame can drift onto a second spawner. A player gains nothing
     from it.
6. **The real fix for narrow-frame arenas is a level pass:** move or add a spawner where the camera actually goes. See D6.

### D2. Main lane: the revised rule and the 4 arenas (replaces §9.1 "Lane selection" and README step 4)

1. **Rule.** Start from the brawl arenas with **>= 3** `powerup_spawner`s, excluding moving_yard and foundry_smelter. Keep the ones that
   meet both of these in step 0 (seed 131, OFF):
   - **(i)** >= 2 spawners were in view and clear of the cards (E3 and not E4) on **>= 60 %** of beats;
   - **(ii)** the OFF strict E1-E5 set was empty, i.e. ON would hold (`rule_null / picks` in step0_table.csv), on **<= 15 %** of beats.

   Rank the survivors by mean `e_today_off` and take the top 4. Ties go to the wider camera bounds.
2. **Why these thresholds.**
   - (i) "The camera usually offers a choice." Pooled, 87 % of beats have >= 2 eligible spawners, and 91.5 % outside the top 10.
   - (ii) "Holds are as rare as on typical geometry." Pooled would-hold is 8.2 %, and one 14-beat run has an SE of ~7 pts, so 15 % is
     pooled + 1 SE.
   - **Robustness:** the same 4 arenas come out for any (i) in (0.25, 0.71] and any (ii) in [0.072, 0.23). The thresholds are not
     knife-edge.
3. **Applied to step 0:**

| e_today_off rank | Arena | e_today_off | (i) >= 2 eligible | (ii) would-hold | Result |
|---|---|---|---|---|---|
| 1 | foundry_press_and_crack | 0.722 | 0/9 = 0.00 | 3/9 = 0.33 | out (i, ii) |
| 2 | zenith | 0.651 | 3/11 = 0.27 | 3/11 = 0.27 | out (i, ii) |
| 3 | twin_towers | 0.639 | 3/12 = 0.25 | 2/12 = 0.17 | out (i, ii) |
| 4 | single_swing | 0.590 | 2/13 = 0.15 | 3/13 = 0.23 | out (i, ii) |
| 5 | stagger_spires | 0.577 | 5/13 = 0.38 | 4/13 = 0.31 | out (i, ii) |
| 6 | the_ascent | 0.536 | 9/14 = 0.64 | 4/14 = 0.29 | out (ii) |
| 7 | scrap_atoll | 0.515 | 6/11 = 0.55 | 3/11 = 0.27 | out (i, ii) |
| 8 | high_atoll | 0.510 | 7/16 = 0.44 | 4/16 = 0.25 | out (i, ii) |
| 9 | sky_ladder_brawl | 0.487 | 9/13 = 0.69 | 3/13 = 0.23 | out (ii) |
| 10 | **foundry_cascade** | 0.464 | 10/14 = 0.71 | 0/14 = 0.00 | **LANE** |
| 11 | **crosswind_pillars** | 0.452 | 10/14 = 0.71 | 1/14 = 0.07 | **LANE** |
| 12 | spark_yard | 0.450 | - | - | out (2 spawners) |
| 13 | **islands_void** | 0.4405 | 11/14 = 0.79 * | 1/14 = 0.07 | **LANE** |
| 14 | **pinball_pit** | 0.4405 | 12/14 = 0.86 * | 1/14 = 0.07 | **LANE** (tied with islands_void; both enter, so no tie-break) |
| 16 | press_and_mines | 0.429 | 14/14 = 1.00 * | 1/14 = 0.07 | **reserve** |

   (Rank 15, daisy_ring 0.438, fails (ii) at 3/16 = 0.19.)

4. **`*` These three come from my read of the raw `sp[]` records in each arena's step-0 data.json.**
   - Each data.json repeats the last stage's beats once; I dropped the duplicates.
   - I checked the method on crosswind_pillars, where it reproduces `step0_f2_risk.txt` exactly ({1: 4, 2: 10}).
   - **QA must confirm before the freeze**, using OFF data only: run `step0_f2_risk.py` without the `[:12]` cut. If islands_void or
     pinball_pit fails (i) or (ii), the next survivor in rank order replaces it (press_and_mines first).
5. **Freeze:** `"main_lane": ["foundry_cascade", "crosswind_pillars", "islands_void", "pinball_pit"]`, `"main_lane_reserve":
   ["press_and_mines"]`.
6. **Lane profile (step 0, OFF, 4P):**
   - `e_today_off` 0.449. Realized off-frame picks 20/56 = 0.36. seen < 0.5 s: 16/55 = 0.29. Off-frame live share 0.37.
   - Stacked 3/55. Would-hold 3/56 = 5.4 %. >= 2 eligible 43/56 = 0.77.
   - 7.0 picks per COMBAT-minute, so ~35 per 300 s run: ~1,400 OFF and ~1,350 ON main-lane picks.
   - F1 input: OFF strict-set diff mean -10.6 pts, SD 0.243 (n 52).
7. **What this costs.** The lane's `e_today_off` drops from 0.645 to 0.449. That doesn't matter: P1 and P2 have power to spare (P2's
   OFF on this lane is 0.37 against the 8 % it needs).
8. **Flag for the director:** crosswind_pillars is the arena where the build's rendered check saw 2/6 telegraphs seen only 0.33-0.42 s
   (KO re-frame near the left bounds edge). It entered the lane by the rule, so it is not dodged. P1b measures it, and a P1b fail goes to
   §9.5 row 3.

### D3. Far-island lane: unchanged

moving_yard and foundry_smelter x {2P, 3P, 4P} x seeds 141-145, OFF arm `GB_WK263=0far` as in the README.

### D4. New narrow-frame lane (small; it tests D1's claim instead of assuming it)

1. **Runs.**
   - Arenas: foundry_press_and_crack, zenith, twin_towers, single_swing (the four the old rule picked).
   - 4P only, seeds **141-143**, `seconds=300`, lives 3, both arms (`GB_WK263=0` / `1`; there are no tagged spawners on these arenas, so
     `0` = `0far`).
   - 12 runs per arm, 24 in total, ~25 min on the two existing streams.
   - This lane is **not** part of the main-lane bars (F1/F2/S2/n rule). Their OFF baseline counts unseen picks (D1.3).
2. **G5 (gated, new).** Seen regular bubbles (`seen_tel_s` >= 0.5) per COMBAT-minute, pooled over this lane: **ON >= 1.00 x OFF.**
   - Predicted 1.2-1.6x. OFF is ~5.5 live per minute x 0.52 seen = ~2.9 seen per minute. ON sees every bubble at roughly 10 s spacing.
   - Harm caught: the rule showing players fewer prizes than today.
   - Chance-fail at true 1.2: ~0.02 (assumes a run CV of 0.25, so SE ~0.10 on the ratio). Power at true 0.80: ~0.98.
3. **R7 (reported, with predictions):**
   - (a) Share of seen bubbles at the most-seen spawner, per arena, ON vs OFF: within +/- 0.10 (already concentrated today).
   - (b) `relaxed` share of ON picks 15-40 %; holds per run; longest hold < 10 s.
   - (c) F1's paired diff: strongly negative (OFF strict set on these arenas: -20.6 pts).
   - (d) `retired_offframe` share.
4. **Actions.**
   - G5 fails: not shipped, back to the designer.
   - Whatever the ship result, R7 becomes a level-designer item list for these four arenas, one arena at a time.

### D5. Bars and chance-fail, restated prospectively (replaces the §9.3 cells named here; every other cell stands)

1. **Planning inputs** (main lane, ON):
   - ~1,350 picks; the chance-fail column uses **1,200**, to be conservative.
   - ~1,150 live bubbles; ~900 collected per arm.
   - Design effect **2.5**: the measured ICC_diff of 0.047 at ~34 picks per run. That ICC is an upper bound.
2. **WK-109b discipline** (DECISIONS 2026-11-21) applies to every gated **no-harm** check: S1, S2, F2 (all clauses), F3, G2, G3, G5.
   Each must have a false alarm <= 0.05 on a no-change / predicted arm, the set combined <= 0.15, and each must keep >= 80 % power at a
   stated harm.
   - P1a, P1b, P2 and F1 are the item's primary bars. P1a, P2, G1, G4 and FI1 are deterministic or ~0.

| ID | Change | Bar (frozen) | Chance-fail (restated) | Power at stated harm |
|---|---|---|---|---|
| P1b | none | >= 0.95 | true 0.98: ~0; true 0.96: 0.15 (measured deff 2.8). Primary bar | - |
| S1 | none | ON >= 0.90 x OFF | true 1.00: 0.001; true 0.95: 0.07 (SE 3.3 %, between-arena CV, conservative for a fixed lane) | true 0.80: 0.999 |
| S2 | bar none; prediction and note replaced (D1.4) | hold s <= 5 % of COMBAT; beats held > 3 s <= 5 % | Predicted held > 3 s <= 2.7 % (would-hold 5.4 % x at most half persisting): ~0.003. True 4 %: 0.11. Hold-seconds clause: ~0 (predicted ~1.3 %) | 10 % of beats held > 3 s: ~1.0 |
| F1 | bars none; column restated | <= +3.0 pooled; <= +5.0 per N; far lane <= +5.0 | Pooled (SD 0.243, SE 1.11 pt) at true 0 / +1 / +2 / +3: **0.003 / 0.036 / 0.18 / 0.50**. Per N (SE 1.57 pt): at true 0, 0.0007; at +2, 0.028 each, **0.055** either. Far lane (SD 0.21, n ~900, SE 1.1 pt) at +2: 0.003 | Primary; predicted -4 to +1 (OFF strict set on the lane: -10.6) |
| F2 share | **cell unit: per arena with 3P+4P pooled** (4 main + 2 far = 6 cells; was 14 arena x N cells) | most-picked share <= **0.65** (unchanged) | Per arena at true 0.50: 0.0002; at 0.55: 0.010. Family at the predicted mix: <= 0.03. The old 14-cell form at the measured deff is 0.0064 per cell, **0.086** family, which breaks WK-109b | true 0.75 (3 of 4 bubbles at one spot): 0.996 per arena |
| F2 relaxed | **3 % -> 5 %** of ON picks | `relaxed` <= 5 % | Predicted 1-3 %: ~0 at 2 %, 0.005 at 3 %, 0.13 at 4 % | true 10 %: ~1.0 |
| F2 stacked | none | ON = 0 | ~0 (construction) | - |
| F3 | none; column restated | ON <= OFF + 5 pts | true 0: **0.023**; true +2: 0.12 (n ~900 per arm, base 0.13, SE 2.5 pt) | true +10: 0.977 |
| G2 | none | ON <= OFF + 0.05 | ~0.003 | - |
| G3 | none | ON <= 1.2 x OFF + 0.05 | ~0.03 for both metrics, **assuming** a within-arena run CV <= 0.5. Step 0 cannot measure that (one run per arena); QA reports it from the OFF arm, and the bar does not move | - |
| G5 | **new** (D4) | narrow-frame seen supply ON >= OFF | ~0.02 at true 1.2 | true 0.80: ~0.98 |

3. **Combined no-harm false alarm:** ~0.09-0.11, within the 0.15 limit.
4. **Why the two F2 changes are right, not convenient.**
   - **Unit.** The 0.65 line and the harm it catches are unchanged. Per-arena pooling is what keeps F2's family false alarm under 0.05 at
     the measured design effect. A favourite spot that exists in only one N is still caught, at a reduced but still high power.
   - **Relaxed.** A relaxed pick is by construction a beat held >= 3 s, so it is a subset of S2's "held > 3 s <= 5 %". The 3 % sub-line
     had no player-harm basis of its own: one same-spot repeat every ~33 beats versus every ~20 (about one per 4.5 vs 2.7 min of play).
     Neither reads as a pattern. The pattern harm is the most-picked share, and that stays at 0.65. At the lane's predicted ~2 %, the
     3 % line had a ~0.06 false alarm, above WK-109b's 0.05.
5. **Updated "Predicted ON" on the new lane:**
   - F2 most-picked 0.45-0.55. On islands_void, crosswind_pillars and pinball_pit one spawner is rarely or never framed ((5100,780) 0 %,
     (240,880) 21 %, (3830,480) ~14 %), so ON mostly alternates two spots.
   - relaxed 1-3 %; S2 held > 3 s <= 2.7 %; R5 longest hold < 6 s.

### D6. Level follow-up (reported now, filed by the director, not part of this A/B)

These spawners were in view on <= 21 % of step-0 beats, so under the rule they will be picked rarely or never:

- foundry_press_and_crack (3760,900) 0 %;
- twin_towers (2980,40) 0 %;
- single_swing (3210,460) 8 % and (2780,900) 15 %;
- islands_void (5100,780) 0 %;
- crosswind_pillars (240,880) 21 %.

Each is a candidate to move toward where the fight lives. One arena at a time, with the §6 constraints (WK-226d scan margin >= +60) and
R6 / R7 as the evidence. Not a blocker for §9.5.

### D7. Seeds and n rule: unchanged

- A/B seeds **141-145**; remedy **146-147** (main lane only, both arms, once); narrow-frame lane **141-143**. None was used before (README
  grep 2026-12-06), and all are independent of step 0's 131. There is no reason to change them.
- n rule unchanged: >= 900 ON main-lane picks (expected ~1,350).

### D8. What the director freezes in `PREREG_263.json`

- `main_lane` + `main_lane_reserve` (D2), after QA's D2.4 script confirmation.
- The far lane (D3), and the narrow-frame lane with its seeds (D4).
- The D5 table (F2 per-arena unit, relaxed 5 %, G5, restated chance-fail column) and the D5.3 set total.
- The statement that every change is prospective and made before any ON data.
- Decision-table addition to §9.5: **"G5 fails -> not shipped; back to the designer."**

QA tooling changes only, no build change: `mkjobs263.py` adds the 24 narrow-frame jobs, and `an263.py` computes F2 per arena, relaxed
<= 5 %, G5 and R7.

---

## § v2 (2026-12-07)

- Author: game-designer. Inputs: `tools/out/wk/WK-263_data/RESULTS.md`, `analysis/an263_diag.txt`, DECISIONS 2026-12-07 "WK-263 NOT
  SHIPPED"; code read: `PowerupSpawnDirector._wk263_pick`, `ShowdownDirector._wk226_fair` / `wk189_synth_point` / `_wk189_open`.
- **How v1 data is used here:** only to find causes, and as chance-fail / prediction **inputs**.
  - No v2 bar is computed on, or tuned against, v1 outcomes.
  - The three new gated quantities (F2b, F3', P2b) were **never measured in v1**, and P2b cannot be computed from v1 telemetry at all.
  - Every v2 bar is **prospective**: frozen in `tools/out/wk/WK-263_data/PREREG_263v2.json` before any v2 run, on fresh seeds.
- **Supersedes for the v2 batch:**
  - §3.1 E5 and §3.3 `relax_after_s` / `offframe_expire_s`;
  - §6's foundry_smelter row;
  - §9 and D2-D8.
  - The rest of §1-§8 stands.
- **Rebuild: YES.** One build carries the rule change, one constant, two telemetry fields and one level edit (V9).

### V1. What v1 showed (diagnosis, not a bar)

- **The purpose works:**
  - P1a 0 / 1,465 picks off-frame; P1b 0.984 seen (OFF 0.626);
  - F1 -11.3 pts; G5 1.94x seen supply on narrow frames; S1 1.09x;
  - stacked 0 (OFF 108).
- **The fails trace to four mechanisms:**
  - **(a) E5's hold/relax.** 136 of the 143 beats held >= 3 s were `relaxed` picks, on islands_void / pinball_pit at 3P, a camera
    framing that step 0 (4P only) never saw.
  - **(b) The 4 s retirement countdown.** It accounts for 3.33 of P2's 7.23 pts.
  - **(c) In-frame prizes sit nearer the goats** (F3, R2).
  - **(d) A golden synthetic point on foundry_smelter** (G4).
- **My errors:**
  - I did not re-examine E5 when the candidate set shrank to "what's in frame".
  - My F3 prediction (+0..+2) assumed where a prize sits in the frame is unrelated to where the goats are. The camera frames the goats,
    so it isn't.
  - R5's "< 6 s" prediction was wrong.
  - The step-0 survey covered 4P only.

### V2. F3: is a prize landing nearer the fight bad? (ruling)

1. **Not in itself.** The fantasy is "a sparkle appears on my screen, so I fly for it", and the screen is centred on the goats. So any
   prize a player can see sits nearer the fight than a prize nobody can see.
   - A prize inside the fight is the SUPER-SMASH beat: goats collide over it.
   - The nearest goat still needed a boost for 42 % of seen ON prizes (R2), and every other goat has to fly to it.
   - A visible prize next to someone is the prize the others smash them for.
2. **Two real harms sit behind "near", and v1's F3 measured neither.**
   - **Camping (Pillar 2) needs anticipation:** knowing where the next prize will appear and waiting there.
     - CPUs never seek regular bubbles, so they never anticipate. In a bot batch, "collector within 250 px at t_tel" counts incidental
       proximity.
     - v1 also compared it against an OFF pool where 37 % of bubbles were unseen and far from every goat: prizes nobody raced for at
       all.
     - The diagnostic agrees. F3 rose most on foundry_cascade 3P (+15.6 pts), where `relaxed` was 0 %. So the rise does not come from
       repeated or predictable spots.
   - **The gift (FLY / SUPER-SMASH):** a prize lands in one goat's lap and nobody else can reach it before it goes live. That harm is
     real. v1 gated it only through the whole-race decided share (F1), never on the lap case itself.
3. **The lever is neither decision-table option.**
   - **Per-spot cooldown: rejected.** It is E5 widened.
     - On a frame showing two spots it forces the pick, which makes the next spot fully predictable.
     - It adds holds (S2).
     - It cannot move F3, whose biggest rise came where repeats were 0.
   - **Wider eligible set: rejected for v2.** The only widening that keeps the item is a smaller view inset, which admits spots nearer the
     frame edge (farther from goats). It spends P1b headroom (crosswind_pillars 0.965 in v1, with KO re-frames) for a thin band of spots.
     Parked.
   - **v2 lever: drop E5 (V3).** The pick becomes uniform over every visible, empty spot, which is the least predictable pick any frame
     allows. That attacks anticipation directly.
4. **Bars.**
   - v1's F3 (collector proximity) becomes **R8**, reported with a prediction.
   - It is replaced by two gates aimed at the two harms: **F2b** (how guessable the next visible spot is) and **F3'** (gifts). Both are
     defined in V8.

### V3. The hold/relax fix: drop E5 (rule change, needs the rebuild)

- **Rule v2.** Pick uniformly over the E1-E4 survivors, **including the last point**. E5, `wk263_relax_after_s` and the `relaxed` kind
  are deleted.
- **Why this is safe.**
  - E5 came from today's rule, where it was the only guard against stacking. E2 now does that job (ON stacked 0 in v1).
  - E5's remaining job was variety, and on in-view sets it backfires:
    - with **two spots in frame** it produces strict alternation: a player who knows the last spot knows the next one with certainty;
    - with **one spot in frame** it holds for 3 s and then uses the same spot anyway.
  - Uniform over visible, empty spots: two in frame is a coin flip, three is one in three.
- **Holds now happen only when there is nowhere visible to spawn:** no in-view, card-clear, unclaimed, empty spot. Either nothing is in
  frame, or the only visible spot already holds a live bubble. The second case is a visible standing dare (v1 §4), and holding is
  correct there (§3: never fall back).
- **3P narrow cameras:** with one spot in frame, the beat spawns there at once if it is empty, instead of holding 3 s. If a bubble already
  sits there, the beat waits until that bubble is taken or the frame changes.
- **Accepted cost:** same-spot repeats are now allowed (predicted 30-45 % of picks, R10). On a one-spot frame a repeat is certain, but that
  was already true after v1's 3 s relax, and in OFF's seen experience (D1). Their Pillar-2 cost is gated by F2a (a favourite spot to
  park at) and F2b (a guessable next spot). Arenas whose camera shows one spot are a level item (D6), not a rule problem.

### V4. P2 and the retirement countdown

1. **Yes, the countdown must count.** During the countdown the bubble is fully off-frame, no goat is within 700 px, and it holds a cap
   slot. That is exactly §1's "dead cap slot". Leaving it out would make a longer countdown look free.
2. **What v1's P2 counted that is not dead.** It also counted off-frame seconds while a living goat was within `keep_r` (700 px). §3.2
   itself says such a bubble may be about to be taken or brought back on screen, and must not be deleted. Calling those seconds "dead"
   contradicts the spec's own retirement rule. v2 splits P2:
   - **P2a (unseen, relative):** all off-frame live seconds, countdown included. **ON <= 0.5 x OFF.** Unchanged.
   - **P2b (dead, absolute):** dead seconds = fully off-frame **and** no living goat within `keep_r`. This is the retirement clock's
     running time over every stretch, the whole countdown included. **<= 5 % of live seconds.** It is the same 5 % line, now on the
     quantity §1 names.
   - **v1's absolute clause (all off-frame <= 5 %) is retired.** This is a loosening of what is gated, so I'm saying it plainly.
     - The reason: the only way to remove the guard-protected seconds is to delete prizes from under approaching goats, which §3.2
       forbids.
     - The total still has two checks: it is gated relatively by P2a and reported absolutely in R10.
     - The new R9 gates nothing but tracks the readability side: grabs that happen off-screen.
3. **Constant: `wk263_offframe_expire_s` 4.0 -> 2.0 s.**
   - The commonest way a seen bubble leaves the frame and comes back is a KO re-frame: the camera tightens on the survivors, the KO'd goat
     respawns after `respawn_delay` 1.0 s, and the frame re-expands within about another second. 2.0 s covers that.
   - v1's rationale (a goat crossing a 3,200 px frame in 4 s) doesn't hold. A player can't fly toward a bubble they can't see, and a goat
     that does get near is protected by the 700 px guard.
   - The change halves the dead time each retirement spends.
   - §9.4 rendered check 3 becomes "pops 2.0 s (+/- 1 frame) after it left the frame".

### V5. G4 and foundry_smelter

1. **Remove foundry_smelter's WK-263 spawner (3215,900), per the decision table.** It goes in the v2 build's level commit. The smelter
   island gets no regular prize until the golden item in point 3 is resolved.
2. **The cause is not WK-263's rule.**
   - All 5 sweep drops (both arms) are `synth_gap` golden points (x 1977-2087, y 888-940) placed between two finalists on opposite sides
     of the smelter hammer.
   - In the shipped WK-226 path, `_wk226_fair` calls `wk189_synth_point(..., b_on)` with `b_on` = `wk226b_on` = **false**, because
     WK-226b's whole-sweep check never shipped.
   - `_wk189_open` only rejects a hazard within `showdown_drop_fair_hazard_r` of the hammer's **current** pose, not its whole sweep. So a
     synthetic golden point can sit where the hammer is about to be.
   - That is a pre-existing golden-drop risk on any hammer or pendulum arena where the two finalists end up on opposite sides of the
     hazard.
3. **Director: file it as its own item**, measured at HEAD on hazard arenas. The candidate fix is a whole-sweep check on the synthetic
   search only (WK-226b (2)'s `wk226b_in_sweep`, without WK-226b (1)). Don't bundle it into WK-263 v2: each would confound the other.
4. **G4 stays for v2:** moving_yard, the remaining far spawner. Golden drops inside a sweep = 0 in both arms (v1: 0/65 OFF, 0/49 ON).

### V6. v2 Step 0: survey 3P and 4P

- **Build:** the v2 build (V9), switch OFF, `GB_WK263=0`.
- **Rig:** every brawl arena (the circuits.json list, as in v1) x {3P `levels=3,3,3`, 4P `3,3,3,3`}, seed **151**, `seconds=120`, lives 3,
  headless `--fixed-fps 30`, max 2 Godot processes. ~188 runs, ~1 h 45 min.
- **Smoke:**
  - the v1 view-rect check (the_cliff, headless vs rendered);
  - plus one ON run per N on one arena: 0 errors, P1a 0, no `relaxed` kind, `dead_s` and `coll_off` present.
- **Output per arena x N:**
  - beats and `e_today_off`;
  - **(i)** the share of beats with >= 2 spawners in view and clear of the cards;
  - **(ii)** v2 would-hold: the share of beats whose E1-E4 set is empty (from the `sp[]` flags: in view, not under a card, not occupied,
    not claimed);
  - **(iii)** the predicted v2 top-spot share. For each spawner i, average [i in set] / |set| over the beats with a non-empty E1-E4 set;
    take the largest; pool 3P and 4P, weighting by beats;
  - per-pick SDs of the F1, F2b and F3' paired differences; picks per run; ICC.
- **P0 re-check:** pooled `e_today_off` >= 2 % (both N pooled). In v1 it was 30.6 % at 4P.
- **Chance-fail inputs:** if any input is off by more than 50 %, QA re-derives the chance-fail column only, as in v1. Bars, lanes and seeds
  do not move.

### V7. Lanes, seeds, n rule

- **Main-lane rule** (frozen before the A/B). Brawl arenas with >= 3 spawners, excluding moving_yard and foundry_smelter, qualify if, in
  v2 step 0:
  - **(i)** >= 2 card-clear spawners are in view on **>= 60 %** of beats, in 3P **and** in 4P separately;
  - **(ii)** v2 would-hold is **<= 5 %** of beats, in 3P **and** 4P separately. That is S2's own line: an arena's geometry alone can't
    put S2 at risk, even if every hold lasted >= 3 s;
  - **(iii)** the predicted v2 top-spot share is **<= 0.55**, 3P and 4P pooled. WK-109b requires this: at 0.55, F2a's per-arena false
    alarm is 0.009, so the 5-arena family stays <= 0.045 (V8).
    - It keeps out arenas whose camera favours one spot. Those go to the level list (D6), and F2a still tests whether the live dynamics
      create a favourite spot the geometry didn't predict.
  - Rank the qualifiers by `e_today_off` (3P+4P beats pooled) and take the top 4. Ties go to the wider camera bounds. **Reserve:** the next
    2.
  - (i)-(iii) are OFF-frame geometry only; none uses a v1 A/B outcome.
- **Main lane runs:** 4 arenas x {3P, 4P} x seeds 161-165 = 40 runs per arm, `seconds=300`, lives 3.
- **Far lane:** moving_yard x {2P, 3P, 4P} x 161-165 = 15 runs per arm, OFF arm `0far`.
- **Narrow lane:** the 4 arenas (>= 3 spawners, excluding the two above) with the highest pooled `e_today_off` that **fail (i) in either
  N**. 3P and 4P x seeds 161-163, both arms, 24 runs per arm. Gated by G5 only; R7 is reported.
- **Totals:** 80 + 30 + 48 = **158 runs**, ~2.7 h on 2 streams.
- **Seeds:** step 0 **151**; A/B **161-165**; remedy **166-167** (main lane, both arms, once); narrow lane **161-163**.
  - I grepped them on 2026-12-07 against `tools/out/wk/*/PREREG*` and `run*.sh`: unused.
  - The programmer re-greps. On a hit, shift the whole set by +10.
- **n rule:** >= 900 ON main-lane picks. Expected ~1,450, since v1 reached 1,465 even with E5's holds.

### V8. Bars (v2; shipping requires all of them; main lane unless stated)

- **Planning inputs** (v1 measurements, used only as inputs):
  - ON main-lane picks ~1,450; the chance-fail column uses **1,200**;
  - collected ~975 per arm; the column uses 900;
  - design effect **2.5**;
  - F1 per-pick SD 0.284 (v1 ON);
  - S1 SE 0.032;
  - G3 run CVs 0.18 / 0.46 (v1 OFF);
  - P2b cluster SE **assumed** ~0.6 pt (v1 P2: SE 1.0 pt at 7.2 %, scaled to ~3 %);
  - F2b and F3' per-pick SDs **assumed** 0.30. That is conservative; v2 step 0 measures them.
- **WK-109b discipline:** each gated no-harm check has a false alarm <= 0.05 at no-change / predicted, the set combined <= 0.15, and power
  >= 0.8 at a stated harm. The no-harm checks are S1, S2, F2a, F2b, F2c, F3', G2, G3, G4 and G5.

| ID | Bar | Predicted ON | Chance-fail | Power at stated harm |
|---|---|---|---|---|
| **P1a** | ON telegraphs failing E3 or E4 = **0** | 0 | ~0 | - |
| **P1b** | ON seen (>= 0.5 s) share **>= 0.95** | 0.98 (v1 0.984) | at 0.98: ~0; at 0.96: 0.15. Primary | - |
| **P2a** | all off-frame live seconds: ON **<= 0.5 x OFF** | ratio 0.10-0.20 | ~0 | ON = 0.75 x OFF: ~1.0 |
| **P2b** (new quantity) | dead seconds (off-frame, no living goat within `keep_r`; the countdown included) **<= 5 %** of live seconds | 2-3.5 % | at 3.5 %: 0.006; at 4 %: 0.05. Primary | at 8 %: ~1.0 |
| **S1** | live bubbles per COMBAT-min: ON **>= 0.90 x OFF** | 1.05-1.15 | at 1.00: 0.001; at 0.95: 0.06 | at 0.80: 0.999 |
| **S2** | hold seconds **<= 5 %** of COMBAT **and** beats held >= 3 s **<= 5 %** | <= 1 % / <= 1.5 % (holds only when nothing visible is clear and empty) | ~0 / ~0 | 10 % of beats: ~1.0 |
| **F1** | unchanged: <= +3.0 pts pooled; <= +5.0 each N; far lane (moving_yard) <= +5.0 | -8 to -13 pts | pooled (SD 0.284, n 1,200, SE 1.30 pt): at 0, 0.010; at +1, 0.062; at +2, 0.22. Per N (SE 1.83 pt): at +2, 0.051 each, 0.10 either. Far (SD 0.21, n ~520, SE 1.46): at +2, 0.02. Primary bar, so outside the no-harm set; at the predicted -8 or below, every F1 chance-fail is ~0 | - |
| **F2a** | per arena (N pooled), main 4 + moving_yard: most-picked share **<= 0.65** | <= 0.55 (lane (iii)) | <= 0.009 per arena; family <= 0.045 | at 0.75: 0.996 per arena |
| **F2b** (new) | paired guessability: mean over ON picks of (1/\|v2 set\| - 1/\|today's seen set\|) **<= +0.05** | -0.10 to -0.30 | ~0.0001 (SE 1.4 pts) | +0.10: ~1.0 |
| **F2c** | ON stacked = **0** | 0 | ~0 | - |
| **F3'** (new) | paired gift share: mean over ON picks of (e_rule_gift - e_seen_gift) **<= +3.0 pts** | 0 +/- 1 pt | 0.014 (SE 1.37 pt) | +6 pts: 0.986 |
| **G1** | 0 SCRIPT ERROR | 0 | ~0 | - |
| **G2** | self-KO share ON <= OFF + 0.05 | ~0 | ~0.003 | - |
| **G3** | per CPU-min ON <= 1.2 x OFF + 0.05 | ~1.0x | ~0.017 (v1 CVs) | - |
| **G4** | moving_yard golden drops in a sweep = **0**, both arms | 0 | ~0 | - |
| **G5** | narrow lane (3P+4P) seen bubbles per COMBAT-min ON **>= 1.00 x OFF** | >= 1.8 | ~0 | at 0.80: ~1.0 |

- **Combined no-harm false alarm:** ~0.08, within the 0.15 limit, and each check is <= 0.05.
- **F2b definitions** (offline from the logged `sp[]` flags; no new telemetry):
  - **v2 set** = the E1-E4 survivors.
  - **Today's seen set** = today's candidate set (all points minus last minus claimed, WK-263 points excluded), intersected with E3 and
    not E4.
  - **Exclusions:** beats where either set is empty.
  - **Why it measures the anticipation harm:** 1/|set| is the chance that a player who sees the frame and knows the rule names the next
    visible spot correctly.
  - **Why the comparator is today's seen set:** a player can only camp a spot they can see. Today's rule removes the last spot, so on a
    two-spot frame today's player already knows the answer.
- **F3' definitions** (offline from `goats[]` and `sp[]`):
  - **Gift:** for a spot s and the living goats at telegraph start, gift(s) = 1 if d1 <= 250 px **and** d2 > max(d1, 800) + 300 (=
    1,100 px). One goat is on it, and nobody else can reach it by the time it goes live plus the §8 race margin.
  - **250 px** is 0.31 s at 800 px/s, within one bounce: the nearest goat needs no boost (the FLY verb is skipped).
  - **Sets:** e_rule_gift averages over the v2 set, and e_seen_gift over today's seen set.
  - **Why the comparator is today's seen set:** a prize nobody can see is no gift either. Comparing against all of today's set mixes in
    prizes nobody raced for (V2.2).
  - **Exclusions:** beats with fewer than 2 living goats, or with an empty set.
- **Reported, not gated (each with a prediction):**
  - **R2:** seen-prize median d1, ON 10-25 % below OFF; share needing a boost (d1 > 527 px) >= 0.35.
  - **R3:** moving_yard island pick share per N.
  - **R4:** retired 4-8 % of bubbles; collected share up.
  - **R5:** holds per run <= 2; longest < 6 s; noview 0.
  - **R7:** narrow lane, as in D4 minus the `relaxed` clause.
  - **R8 (v1's F3):** ON above OFF by +5 to +10 pts. This is the intended effect: seen prizes sit nearer the fight.
  - **R9 (new, Pillar 5):** the share of collected bubbles taken while fully off-frame (`coll_off`): ON <= 0.5 x OFF.
  - **R10:** same-spot repeat share per arena x N, predicted 30-45 %; total off-frame share of live seconds, predicted 4-6 %.

### V9. Build (rebuild needed; gameplay-programmer + level-designer)

1. **`_wk263_pick` (switch ON):** delete E5's erase and the relax path; the pick is uniform over the E1-E4 survivors, last point
   included. The OFF arm stays byte for byte. The `e_rule_*` telemetry set drops its last-point erase in both arms.
2. **Tuning:** set `wk263_offframe_expire_s` to 2.0 (`# WK-263 v2`), and delete `wk263_relax_after_s` and the `relaxed` counter.
3. **Telemetry, per bubble, both arms:**
   - `dead_s`: summed time fully off-frame with no living goat within `keep_r`. The OFF arm runs the same clock without retiring.
   - `coll_off`: true if the bubble was collected while fully off-frame.
4. **Level:** remove foundry_smelter's WK-263 spawner (3215,900) and its `_note`. moving_yard's (4960,900) stays.
5. **Gates:** parse gate, then the V6 smoke.
6. **QA:** v2 step 0 -> `PREREG_263v2.json` (lane, reserve, the V8 table, a statement that it is prospective) -> the A/B -> `an263v2.py`
   -> §9.4 rendered checks:
   - check 1 on the v2 lane's top arena;
   - check 2 on moving_yard only;
   - check 3 at 2.0 s.

### V10. Decision table, v2 (director)

| Result | Action |
|---|---|
| Every V8 bar passes, plus the rendered checks | `wk263_inview_on = true`; moving_yard's spawner stays; DECISIONS; BACKLOG [x]; D6 level list filed; CD playthrough reads R3 |
| F1 fails | Not shipped, spawners removed. Next candidate: a gap-aware pick among in-view spots, pre-registered separately |
| F2a fails on an arena | Not shipped. That arena's spawner layout goes to the level-designer first (a spot the camera favours is an authoring problem), then a re-test |
| F2b or F3' fails | Not shipped. Designer: a distance-aware weighting among in-view spots (never a fallback), pre-registered separately |
| Only P1b / P2a / P2b / S1 / S2 fail | Re-tune row: new pre-registration, no loosening of bars on the same data |
| Only G4 fails (moving_yard) | Ship the rule; remove that spawner; file a level item |
| G5 fails | Not shipped; back to the designer |

**Fail handling:** as §9.5.
