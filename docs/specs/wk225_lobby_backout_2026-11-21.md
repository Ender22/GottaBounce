# WK-225 (CD8-04 + CD8-10b): a seated couch backs out of the lobby with its seats kept (2026-11-21)

**Owner:** ui-ux-designer (this call) · **Build:** gameplay-programmer, lane L (`HerdLobby.gd`, one small hunk in `PadGlyph.gd`,
one knob in `Tuning.gd`) · **Re-check:** qa-playtester (§8, simulated pads on 3 device ids + keyboard) · **Grade:** ui-ux-designer,
from rendered stills and SfxLog. **Size: S** (about 60 lines, no new scene, no new art, no new sound).

**Inputs read:**
- `docs/BACKLOG.md`: WK-225, WK-82 (with the director decision of 2026-11-14), WK-138 (with the producer ruling on UX4-03), and
  "Deferred / Cut" (UX4-03's redesign)
- `docs/audit/2026-11-21_cd8_playthrough.md` CD8-04 and CD8-10
- stills `WK-CD8_31_rb_lobby`, `32_holdB_back`, `34_modeselect_after_leave`, `35_rb_lobby_ready`, `39_modeselect_seated`
- `docs/specs/wk203_couch_stays_seated_2026-11-20.md` §1 (what survives each door), `docs/COUCH_CONVENTIONS.md` CC-1.7, 4.3, 4.7,
  5.7, 6.1, 6.2, 8.1, 9.1, 9.2
- code: `HerdLobby.gd` (`_on_press`, `_on_back_press`, `_on_release`, `_tick_hold_b`, `_exit`, `_persist`, `_leave`, `_disconnect`,
  `_refresh_back_chip`), `PadGlyph.gd` (`ring`), `HoldButton.gd` (the hold grammar), `SeatedStrip.gd`, `InputRouter.gd` (`joined`)

**Scope fence:** design only. **Godot was not launched** (every slot is busy). Layout numbers come from the CD8 720p stills, scaled
×1.5 to 1080p.

---

## 0. The call

**Hold B on a PICKING seat to go back with everyone's seats kept. A READY seat's B still only un-readies, exactly as WK-82 ruled.**

B already works as a ladder: READY →B→ PICKING →B→ EMPTY. This item adds one rung, but only at the PICKING step:

| Seat state of the device pressing B | **Tap** (released within 0.30 s) | **Hold** (still down at 0.30 s) |
|---|---|---|
| **READY** | un-ready, on the press (unchanged) | un-ready, on the press. **No ring, ever** (WK-82 L8 guard, unchanged) |
| **PICKING** | leave the seat, **on the release** (was: on the press) | ring fills in the holder's colour. **At 1.0 s the lobby goes back to mode select with every seat kept.** Releasing early cancels and the seat stays |
| **Not seated** (never joined, or left) | nothing while anyone is seated. If the lobby is empty: back (unchanged) | ring, then exit at 1.0 s (unchanged; the director's Smash convention) |
| **RULES owner** | B = UNDO (unchanged, never arms) | same |

**Why this keeps WK-82's guard.** L8 was "a READY player holds B to change goat, and that ejects all four." With this rule a READY
press never arms the ring, so L8 cannot come back: WK-82's step-1 Accept (READY holds B 2 s, un-ready only, no ring) and WK-138's
matching line both stay word for word. A hold from PICKING is a different gesture. That player is already free to change goat with
the stick, so B on PICKING has only ever meant "I'm leaving." The hold just turns "I'm leaving" into "we're going back," and it gets
a ring, five rising ticks and a cancel window like every other hold in the game (CC-6.1).

**Why the leave moves to the release.** The seat that holds has to still exist when the hold completes, or "seats kept" is false
for the person doing the holding. The CD8 note proposed leaving on the press and then putting the seat back if the hold completes.
That fails three ways:
1. For 1 s the panel flips to PRESS A TO JOIN, then back.
2. The goat is free during that second, so another player can lock it and the restore collides with them.
3. A leave boop followed by an exit boop sounds like two things happened.

Deferring the leave to a < 0.30 s release costs a real tap (60-150 ms) a delay nobody will notice.

**Who can trigger the back-out:** any PICKING seat (pad or keyboard) and any unseated device. A READY seat gets there in two actions
(B to un-ready, then hold B). That is the deliberate price of the L8 guard, and it is cheap: the READY panel already says
"B CHANGE."

**Reference bar.** Smash Ultimate's character select goes back with a corner hold-B ring that works for anyone, and coming back
finds the picks still there. Mario Kart and Duck Game share the idea that choosing a different game is not leaving the couch. Here
the corner chip is the ring, the hold works from any seat that is not locked in, and mode select's seated strip (WK-217) proves the
herd came along.

**Rejected:**
- **Arm the ring on every B, including READY, and act on release** (UX4-03's redesign): it re-opens L8. The producer's ruling
  stands.
- **The CD8 literal** (leave on the press, restore the seat if the hold completes): the flicker, goat-collision and double-boop
  problems described above.
- **Hold Start or View to go back:** Start means GO / join and View means RULES. Overloading either breaks CC-1.7, and back is
  B on every platform.
- **A lobby pause sheet (Start → CHANGE GAME):** it adds 2 presses and a new overlay (M, not S), and Start is already GO.
- **A "HOLD B AGAIN TO CHANGE GAME" flash on a READY panel whose B is held:** a READY player holding B to change goat is the common
  case (it is WK-82's own test), so the flash would be noise most of the time. Revisit only if WK-CD9 sees READY players stuck.
- **Keeping READY when the couch backs out and re-enters the same mode:** that is WK-203's "forward entry un-readies" rule. It is
  out of scope here; see §4 for the cost.

---

## 1. What persists

The back-out is the existing door "hold-B out of the lobby → mode select" (WK-203 §1, CC-4.7). Only who can open the door
changes. `_exit()` already calls `_persist()`, so nothing new is stored:

| | After a hold-out |
|---|---|
| Devices + seats (P#) | **kept**, including the holder's own seat (it never left) |
| Goats + flair | kept. A seat that was spinning RANDOM settles on the goat showing at exit (`_stop_spin`), and that goat is persisted |
| READY | cleared on the next forward entry (WK-203, unchanged). Every seat comes back PICKING |
| Rules | kept (per mode). If a RULES panel was open, it closes **keeping** its values (`_close_rules(false)`, the device-lost precedent) |
| DISCONNECTED seats | dropped by `_persist` as today (WK-28a); the next lobby restores them DISCONNECTED with a fresh grace if the pad is still gone (WK-166) |
| Mode select | focus on the mode just left (CC-5.6). The **SeatedStrip** shows every kept seat from its first frame |
| `InputRouter.joined` | untouched |

The single sources stay `GameConfig.lobby` and `MatchConfig`. The lobby keeps no new copy of state beyond its per-device
press timestamps.

---

## 2. Input spec (exact)

New knob, in its **own** `Tuning.gd` block and committed as its own hunk (`Tuning.gd` has other uncommitted hunks, so stage only
yours):

```
var lobby_seat_tap_max: float = 0.30   # s: a PICKING seat's B released before this = leave the seat; still down at this = the back-out ring  # WK-225
```

Unchanged knobs: `lobby_hold_exit` 1.0 s, `lobby_hold_ring_show` 0.12 s (unseated only), `lobby_entry_grace` 0.30 s.

**B press** (`_on_back_press(key, si)`):
- `si < 0` (unseated): unchanged. Arm `_hold_b[key]`; if `_joined_count() == 0`, exit on the tap.
- READY: unchanged. Un-ready, play `ui_back`, **do not arm**.
- PICKING: **no state change and no sound on the press.** Arm `_hold_b[key] = now` and record the pending seat
  (`_seat_b[key] = si`).

**B release** (`_on_release`, `menu_back` released):
- If `_seat_b` has `key` and the seat is still that device's and still PICKING:
  - held < `lobby_seat_tap_max`: `_leave(si)`, which is today's leave with `ui_back` at pitch 0.85;
  - held ≥ `lobby_seat_tap_max` and < `lobby_hold_exit`: **cancel**. The seat stays, `_soft_tick()` plays and the ring drains (§3).
- Unseated holds: as today (erase; an early release now drains instead of snapping, §3).
- Always erase `_hold_b[key]` and `_seat_b[key]`.

**Any other non-direction press from a device with a pending seat-B** (A, Start, Y, LB/RB, View): cancel the pending B silently
(no leave, ring drains), then handle that press normally. So holding B and pressing A locks in, and the later release does
nothing. **Directions do not cancel** (stick drift must not break a hold, and goat cycling works as today).

**`_tick_hold_b`:**
- Each entry's ring appears at `lobby_seat_tap_max` if seated, or `lobby_hold_ring_show` if unseated. Its fill is elapsed /
  `lobby_hold_exit` measured from the press, so a seated ring first appears already 30 % full. That is right: the ring shows up at
  the exact moment the tap stops meaning "leave."
- The furthest-along holder drives the ring. Its **colour is that holder's identity colour**
  (`PlayerIdentity.color_for_skin(goat skin)`); an unseated holder keeps the default `RING_COLOR`.
- The rising `ui_hold_tick` stays as today: one per 0.2 of fill, pitch 0.9 + 0.12·n.
- On the frame a **seated** holder's ring first appears, call that seat's view `ping()` (visual only, **no** `ui_ping`; the
  ticks carry the sound), so the couch sees *who* is taking them back.
- At fill 1.0: clear `_hold_b` and `_seat_b`. If `_rules_owner != ""`, call `_close_rules(false)`. Stop any spinning seat. Then
  `_exit()`. `_exit()`'s `_leaving` latch already makes a double fire (two holders) impossible.

**Device lost mid-hold:** `_disconnect` already erases `_hold_b[dev]`; also erase `_seat_b[dev]`. The ring drains and the seat goes
DISCONNECTED as today.

**Entry grace / crossing presses (CC-5.7):** a B pressed in the first 0.30 s after entry is swallowed as today, so no pending entry
is created and the release does nothing. **A B still held when the back-out completes must not walk on from mode select to the
title** (the title clears the herd). Mode select acts only on a fresh `menu_back` press (echo excluded), and QA proves it in A10.

**Mouse:** clicking the chip still calls `_exit()` (unchanged), and seats are kept.

**Keyboard:** Esc or Backspace (`menu_back`), with identical timing. OS key-repeat echoes are already ignored (`_input`).

---

## 3. Visual + motion spec

**The chip** (`Header/BackBtn`, top-left; the lobby's one exit prompt per WK-138):

| Lobby | Chip | Label size (1080p) |
|---|---|---|
| Nobody joined | **[B] BACK** (a tap backs out, unchanged) | 36 px (unchanged) |
| Anyone joined | **[B] HOLD TO CHANGE GAME** (replaces "NOT JOINED? HOLD TO EXIT", which also fixes CD8-10b) | **32 px** with the mixed-couch twin, **34 px** without (was 28 / 30: the new string is 5 characters shorter, so it gets bigger) |

- "CHANGE GAME" names the destination in the game's own words (mode select's header is "CHOOSE YOUR GAME"). It belongs to the
  same verb family as the end card's CHANGE ARENA / CHANGE SETUP, and it doesn't collide with the footer's "BACK OUT" (your own
  seat).
- Fit check, scaled from `WK-CD8_32`: the old twin chip is about 522 px wide at 1080p (x 97-619), and "CHOOSE YOUR GOAT" starts at
  about x 672. The new label at 32 px measures about 310 px, so the twin chip is about 510 px (B, "/", ESC ≈ 168 + label + 32 pad),
  with its right edge at about x 607. **Clearance to the title must be ≥ 48 px**, and the chip stays inside the 5 % menu safe band
  (`_fit_safe_area`). If either fails, drop to 30 px, never below the 28 px floor.
- Glyph twins follow CC-1.6 as today (`[B] / [ESC]` on a mixed couch).

**The ring** (`PadGlyph.ring`, already drawn: a 10 px chocolate track at 55 % alpha plus a 7 px fill, which meets CC-5.1's ≥ 6 px):
- New `PadGlyph.ring_color` var (default = the current `RING_COLOR`), used for the fill arc only. The lobby sets it per frame
  from the leading holder.
- **Drain:** with no holders, the shown ring decays to 0 over **0.15 s linear** instead of snapping (the `HoldButton` grammar). A
  re-press during the drain starts a new hold from 0. Drain is shared by seated and unseated holds.

**The chip's body:**
- While any ring shows, the chip scales to **1.06** (0.10 s, `TRANS_BACK` / `EASE_OUT`, pivot at the chip centre).
- On cancel, it scales back to 1.0 in 0.12 s, together with the drain.
- On completion, it pops to **1.12** in 0.06 s; then the shell's existing back transition takes the screen. No extra wait: input
  is honoured at once.

**The holder's panel:** a single `ping()` (header 1.05, badge pop, 0.14 s) when its ring appears. Nothing else; the panel keeps
its PICKING face (the seat is not leaving).

**Mode select arrival:** the existing back transition, with the SeatedStrip visible from the first frame. *SHOULD (not Accept):*
on arrival from a lobby hold-out only, the strip's seat chips pop in a stagger (0.04 s apart, 1.0 → 1.10 → 1.0 over 0.14 s,
`TRANS_BACK`). The pop says "your seats came with you."

**Unchanged copy:** footer "B / ESC BACK OUT", PICKING panel "A LOCK IN", READY panel "B CHANGE", banner "READY TO FIGHT!".

**Art needed:** none.

---

## 4. Press counts

Reference couch: P1 pad:0, P2 pad:1, P3 kb. The mode row is TRIALS · BRAWL · ROCKETBALL · DROPSHOT. "Press" = one button-down
(a hold counts as 1).

| Path | Now (presses / people) | **New (presses / people)** |
|---|---|---|
| **CD8-04:** wrong mode (Trials), 3 seats PICKING → mode select | B, B, B, then B = **4 / 3**, **herd lost** | hold B = **1 / 1**, herd kept |
| …then on into the Brawl lobby, ready to GO | 4 · → A · P1 A · P2 A A · P3 Enter Enter · Start = **12 / 3** | hold · → A · 3 locks · Start = **7 / 3** (one press per other person) |
| All READY (after CHANGE SETUP) → mode select | 3 × (B, B) + B = **7 / 3**, herd lost | B (un-ready) · hold B = **2 / 1**, herd kept |
| Solo seat → mode select | B, B = **2 / 1** (seat cleared; CC-4.8 re-seats on the next card) | hold = **1 / 1** (seat kept), or B, B still works = 2 |
| One player leaves their seat | B = 1 | B = 1 (the leave lands on release) |
| A READY player changes goat | B · ← → · A | unchanged |
| An unseated device exits a seated lobby | hold = 1 | unchanged |
| **Accidental** full hold from PICKING (worst case) | n/a | the couch lands on mode select with seats kept, focus on the same mode: **A + one A per seat** to be back where they were. Bounded and recoverable, against L8's "every seat lost" |
| Boot → first bounce | unchanged | unchanged |

---

## 5. States

| State | Behaviour |
|---|---|
| 1 seat (solo) | Hold works from PICKING, and the strip shows the lone seat |
| 2-4 seats, mixed READY / PICKING | Any PICKING seat (or unseated device) can hold. READY seats can't until they un-ready |
| Every seat READY, band up | No seated hold until someone presses B. The chip is still true for unseated devices and for the un-readied player's next hold |
| Empty lobby | "B BACK", a tap exits (unchanged) |
| Two holders at once | The furthest-along holder drives the ring and colour, one exit, one `ui_back` |
| Holder presses A / Start / Y / LB / RB / View mid-hold | Hold cancelled silently, then the press acts normally |
| Holder moves the stick / d-pad mid-hold | The hold continues, and the goat cycles as today |
| RULES open (another seat owns it) | Hold works. At 1.0 the panel closes keeping its values, then exits. The owner's own B = UNDO, never a ring |
| RANDOM spinning on the holder's seat | Hold works. The spin stops on the showing goat and that goat persists |
| Pad unplugged mid-hold | Ring drains, seat goes DISCONNECTED, no exit |
| DISCONNECTED seat present | Hold works. The seat is dropped / restored per WK-28a / WK-166 |
| First 0.30 s after entry | B swallowed (CC-5.7), no ring, no leave |
| B still held after the exit | Mode select ignores it (no fresh press). The couch is **not** sent to the title |
| `_launching` (GO pressed) | Input ignored as today |
| 720p and 1080p | Chip fits at both. Ring 7 px at 1080p |

---

## 6. Sounds (WK-45 set, no new ids)

| Event | Id | Params |
|---|---|---|
| READY seat presses B (un-ready) | `ui_back` | unchanged |
| PICKING seat **tap** (on release) | `ui_back` | pitch 0.85 (the existing `_leave`) |
| PICKING seat **press** | none (the release or the ring answers within 0.30 s) | |
| Ring ticks (seated and unseated) | `ui_hold_tick` | pitch 0.9 + 0.12·n, one per 0.2 of fill (unchanged) |
| Seated ring appears | no `ui_ping` (the tick carries it) | |
| Early release, cancel | `ui_move` via `_soft_tick()` | pitch 0.8, −2 dB |
| Another press cancels a pending hold | that press's own sound only | |
| Back-out completes | `ui_back` | unchanged (`_exit`) |
| Arrival at mode select | none extra | no `ui_join`, no `ui_confirm` |

---

## 7. COUCH_CONVENTIONS / record amendments (the director applies them when this ships)

- **CC-4.3 (replace the last sentence):** "Holding B for 1.0 s (fill ring in the holder's colour) goes back one screen with every
  seat kept (CC-4.7). It works from a PICKING seat or an unseated device. A READY seat's B un-readies on the press and never arms
  the ring (WK-82), so a READY player presses B, then holds. On a PICKING seat a B tap (released within
  `Tuning.lobby_seat_tap_max`, 0.30 s) leaves the seat; releasing after the ring appears cancels."
- **CC-6.2 (append):** "…and the exit prompt names the destination: 'HOLD TO CHANGE GAME'."
- **WK-82 record:** Accept step 2 ("holds B again from PICKING → leaves the slot only, no ring") is **superseded by WK-225**: a tap
  from PICKING leaves, and a hold fills the ring and backs out with seats kept. Step 1 (READY hold 2 s = un-ready only, no ring),
  step 3 (unseated hold exits) and step 4 (empty-lobby tap exits) are unchanged. The director's Smash-convention decision
  stands.
- **WK-138 record:** chip copy "NOT JOINED? HOLD TO EXIT" → "HOLD TO CHANGE GAME". Its Accept line "a seated READY player
  holding B 2 s still only un-readies" is unchanged.
- Update the doc comments on `_on_back_press` and `_refresh_back_chip` to match.

---

## 8. Accept checklist (qa-playtester, rendered, simulated pads)

**Rig** (same as WK-203 §8):
- Rendered game on its own port, 1280×720 for the flow, plus one 1920×1080 relaunch for A17.
- Devices **pad:0, pad:1, pad:2 + keyboard**. Pads go through
  `gbplay.py raw '{"command":"gamepad","params":{"type":"button","index":N,"value":1,"device":D}}'`, then `"value":0` after the stated
  hold. Indices: A 0, B 1, Y 3, View 4, Start 6, d-pad ← 13, → 14. The keyboard goes through `gbplay.py key` (Esc hold = key down,
  wait, key up).
- Hold timings: **tap 80 ms, slow tap 200 ms, cancel 600 ms, full 1300 ms**.
- Inject the CD7/CD8 `SfxLog`.
- Eval reads: `HerdLobby.slots`, `Header/BackBtn/Row/BackGlyph.ring`, `Header/BackBtn/Row/BackLabel.text`, `InputRouter.joined`,
  `GameConfig.lobby`, the shell stack / current screen, `SeatedStrip.seated`.
- Baseline couch: **P1 pad:0, P2 pad:1, P3 kb, all PICKING**, unless a check says otherwise.

| # | Check | Pass when |
|---|---|---|
| A1 | **CD8-04 repro, Trials:** pad:0 holds B 1300 ms | Mode select within ~1.1 s of the press, focus on TRIALS. `SeatedStrip.seated` = 3 entries (P1 pad:0, P2 pad:1, P3 kb, same goats). `InputRouter.joined` has the same 3. SfxLog: ≥ 4 rising `ui_hold_tick`, then one `ui_back`, no `ui_join`. Then → A (BRAWL): lobby with P1/P2/P3 on the same devices and goats, all PICKING |
| A2 | Same from **Brawl**, holder = **kb Esc** 1300 ms | As A1. Ring stills at ~0.5 s show the fill in P3's colour |
| A3 | Same from **Rocketball**, holder = **pad:1**, then into Dropshot | Seats kept. Dropshot teams unchanged (sports → sports keeps goats). The goats WK-193 re-seated stay put |
| A4 | **Tap still leaves:** pad:1 tap 80 ms, then kb slow tap 200 ms | Each seat goes EMPTY **on its release**, `ui_back` at pitch 0.85, ring never > 0 (eval sampled every frame or at 0.1 s), lobby stays, other seats untouched |
| A5 | **Cancel:** pad:1 holds 600 ms | Still at 0.45 s: ring visible in P2's colour, chip scaled up, P2 panel pinged. After release: P2 still PICKING, ring 0 within 0.2 s, one soft `ui_move`, lobby stays |
| A6 | **L8 re-check (WK-82 step 1):** all three READY. pad:1 holds B 2000 ms. Repeat with kb Esc held 2000 ms | Each holder un-readies on the press, **ring == 0 throughout** (stills at 0.5 / 1.0 / 1.5 s), no `ui_hold_tick`, lobby stays, band drops |
| A7 | READY → back-out in two actions: pad:1 READY taps B, then holds B 1300 ms | Un-ready, then the ring, then exit with 3 seats kept |
| A8 | **Mash:** pad:1 READY, B tapped 8× at 80 ms | READY → PICKING → EMPTY, then slotless taps do nothing (others still seated). Never an exit |
| A9 | **A mid-hold:** pad:1 holds B, presses A at 400 ms, releases B at 700 ms | P2 READY (lock sound), ring gone at the A, the release does nothing, still in the lobby |
| A10 | **Held B across the exit:** pad:0 holds B 3000 ms; kb holds Esc 3000 ms (echo on) | Lands on mode select and **stays there**, not the title. SeatedStrip intact |
| A11 | Two holders: pad:0 and pad:2 (pad:2 unseated) both hold, staggered by 200 ms | One exit, one `ui_back`, lands on mode select (not the title). Seats kept |
| A12 | **RULES open:** pad:0 opens RULES and changes a value. pad:1 holds B 1300 ms | Rules close keeping the changed value (re-enter the mode: the rules bar shows it), exit, seats kept. pad:0's own B while RULES is open = UNDO, no ring |
| A13 | **Unseated unchanged:** pad:2 (unjoined) holds B 1300 ms with 2 seats | Exit, seats kept. Empty lobby: pad:2 B tap exits at once |
| A14 | **Unplug mid-hold:** pad:1 holds B; at 500 ms `InputRouter.simulate_device_lost("pad:1")` | Ring drains, P2 DISCONNECTED with its countdown, no exit, no crash |
| A15 | **Spin:** pad:1 presses Y and holds B 1300 ms within 0.2 s | Exit. `GameConfig.lobby[1].goat` is a valid goat for the mode, and the next lobby shows that goat on P2 |
| A16 | Entry grace: re-enter a lobby and press pad:1 B at ~0.15 s, holding 1300 ms | Nothing happens (no ring, no leave, no exit). A fresh hold afterwards works |
| A17 | **Stills (ui-ux grades):** 1080p + 720p, chip with nobody joined ("BACK"), pad-only, kb-only, mixed twin ("[B] / [ESC] HOLD TO CHANGE GAME"), ring mid-fill at 0.6 s in a pad holder's colour, mode select first frame after a hold-out | Label ≥ 28 px (32 / 34 specified), ≥ 48 px clear of "CHOOSE YOUR GOAT", inside the 5 % safe band, ring fill ≥ 6 px and in the holder's colour, strip visible on frame 1 |
| A18 | SfxLog over A1-A16 | Matches §6: no sound on a PICKING press, `ui_back` 0.85 on a tap release, ticks on rings, soft tick on cancel, one `ui_back` per exit, no `ui_join` / `ui_all_ready` on any re-entry |
| A19 | Mouse click on the chip with 2 seats | Exit, seats kept (unchanged) |

**ui-ux grades A5, A6, A17 and A18 from the stills and SfxLog. Ship needs every row passing.** The parse gate runs after the build
(no class_name change expected).

---

## 9. Build notes (S, lane L)

1. `Tuning.gd`: add `lobby_seat_tap_max = 0.30` in its own block, committed as its own hunk.
2. `PadGlyph.gd`: add `ring_color` (default `RING_COLOR`, setter calls `queue_redraw`) and use it for the fill arc.
3. `HerdLobby.gd`:
   - add `_seat_b := {}` (key → slot index);
   - `_on_back_press`: add the PICKING branch (arm, no state change, no sound);
   - `_on_release`: tap → `_leave`, mid → cancel (`_soft_tick`, drain);
   - `_on_press`: any non-direction verb other than back clears a pending seat-B first;
   - `_tick_hold_b`: per-entry show threshold, leader colour → `_back_glyph.ring_color`, one `ping()` on a seated ring's first
     frame, 0.15 s drain, chip scale 1.06 / 1.12, and at 1.0 `_close_rules(false)` if open, stop spins, `_exit()`;
   - `_disconnect`: erase `_seat_b`;
   - `_refresh_back_chip`: copy + 32 / 34 px;
   - doc comments.
4. `LobbySlot.gd`: no change expected (`ping()` exists).
5. Commit by explicit path. No `.tscn` change is needed unless the chip's `BackBtn` min size fights the new size.
