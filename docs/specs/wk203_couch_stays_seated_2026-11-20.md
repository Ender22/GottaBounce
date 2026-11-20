# WK-203 (CD7-03) + WK-193 (CD6-09): the couch stays seated (2026-11-20)

**Owner:** ui-ux-designer (this call) · **Build:** gameplay-programmer. Part 1 is lane L (`ShellRoot.gd`, `GameConfig.gd`,
`HerdLobby.gd`, `ArenaSelect.gd` first focus, one `Tuning.gd` knob in its own block). Part 2 is lane V (`VictoryScreen.gd/.tscn`,
`SportsVictory.gd/.tscn`, and the two wiring hunks in `PartyMatch.gd` and `SportsHUD.gd`). · **Re-check:** qa-playtester (§8, simulated pads
on 3 or more device ids) · **Grade:** ui-ux-designer, from rendered stills at 1080p and 720p.

**Inputs read:**
- `docs/BACKLOG.md`: WK-203, WK-193, re-rank #12 Next-10 #3, lane L
- `docs/audit/2026-11-20_cd7_playthrough.md` (CD7-03, CD7-09, "still open" CD6-09)
- `docs/audit/2026-11-16_cd6_playthrough.md` (CD6-09)
- `docs/COUCH_CONVENTIONS.md` (CC-3.3, 3.5, 4.3, 4.4, 4.7, 4.8, 5.6, 5.7, 6.2, 10.1-10.3)
- Code: `HerdLobby.gd` (`_restore_lobby`, `_persist`, `_try_proceed`, `_proceed`, `_exit`), `ShellRoot.gd`, `GameConfig.gd`,
  `VictoryScreen.gd`, `SportsVictory.gd`, `PartyMatch.gd` (victory wiring, `_match_end_specs`, `_on_match_button`), `SportsHUD.gd`,
  `PauseMenu.gd`, `ArenaSelect.gd` (`first_focus`, `activate`, `_input`), `ModeSelect.gd` (`first_focus`, `activate`),
  `InputRouter.gd` (join registry, `may_drive_shared`), `DeviceWatch.gd` (`is_gone`, REMATCH CPU stand-in)
- Stills: `WK-CD7_06`, `15_m1_end_later`, `ds1_end_b`, `23_after_quit`, `24_ds_lobby_entry`, `31_change_setup`, `32_court_reef_focus`,
  `40_rb_lobby_ready`

**Scope fence:** design only. **No Godot was launched** (WK-90 has the machine to itself), so every layout claim below is measured from
the existing CD7 stills and the `.tscn` numbers.

---

## 0. The call

**Both doors follow one rule: after a match, nobody re-seats and nobody re-locks unless they are the one changing something.** That is
how Smash Ultimate, Mario Kart 8 and Duck Game behave: you keep your character until you leave through the front door.

BACKLOG offered (a) or (b). **I am taking both**, because each one fixes a different half of the problem:

| | What it fixes | Why the other option alone isn't enough |
|---|---|---|
| **(b) CHANGE ARENA / CHANGE COURT on both end cards** | "Same teams, different court" becomes **2 presses to court select** and 4 presses to the next kickoff, all by one person | With (a) alone, the path is still → A, then Start = 3 presses to court select. That fails CC-10.1 (≤ 2) |
| **(a) CHANGE SETUP keeps READY** (the Smash CSS: you come back with your fighter still selected) | If one person changes their goat, only that person presses anything. The others stay READY and the READY TO FIGHT! band is already up | With (b) alone, CHANGE SETUP still makes all three people re-lock, just so one of them can swap goats or add a CPU |

**WK-193: QUIT TO MENU keeps the herd.** Joined devices, seat numbers (P#) and goats all survive the trip to mode select and into the
next mode. The next mode's lobby opens with everyone seated on their goat, **PICKING**, so each person presses A once. Only the **title**
clears the herd.

**Arena and court select open on the arena you just played** (CC-5.6). The card you left from is the reference point, and → is the
next one.

**Rejected:**
- **Auto-focusing the next court.** It saves one press, but the game would be choosing for the couch, and A would launch a court nobody
  picked.
- **Host-only cursor on court select.** Any joined device drives shared screens (CC-3.3). A host concept would need UI that we don't have,
  and the couch decides out loud anyway.
- **Keeping READY across a mode change.** A new mode is a new decision. In sports the goat *is* the team, so a Brawl pick must never
  silently become a team lock. The cost is one A per person, pressed at the same time.
- **Clearing goats on QUIT TO MENU** (CD6-09's literal suggestion). The existing hold-B exit from the lobby already keeps goats, and both
  doors land on the same screen. Two doors to one screen must leave the same state behind. Keeping your goat is the "I'm always PUFF"
  behaviour players expect.
- **Keeping the herd through the title.** The title is the front door. Going out through it empties the couch (CC-4.7 stays as it is).
  An accidental B at mode select costs 2 presses per person to rejoin. That is acceptable and easy to explain.

---

## 1. The rule: what survives each door (this replaces CC-4.7, see §7)

| Door | Devices + seats (P#) | Goats (+ flair) | READY | Rules (per mode) | Arena choice |
|---|---|---|---|---|---|
| **REMATCH** | kept | kept | n/a (straight into the match) | kept | kept |
| **CHANGE ARENA / CHANGE COURT** (new) | kept | kept | **kept** (lobby untouched; B from arena select shows it READY) | kept | re-picked |
| **CHANGE SETUP** (end card or pause) | kept | kept | **kept** (was: cleared) | kept | kept (focused on arena select) |
| Back (B) from arena select | kept | kept | kept (unchanged) | kept | n/a |
| **QUIT TO MENU** (end card, pause hold, disconnect overlay, Trials end) → mode select | **kept** (was: cleared) | **kept** | cleared on entering the next lobby (forward from mode select, unchanged) | per mode (unchanged) | n/a |
| Hold-B out of the lobby → mode select | kept (unchanged) | kept | cleared on the next forward entry (unchanged) | per mode | n/a |
| **Into a SPORTS lobby from a non-sports lobby** | kept | **re-seated on the balanced team default**, in slot order (the same seats a fresh join in slot order would get) | cleared | per mode | n/a |
| Sports → sports (Rocketball ↔ Dropshot), sports → Brawl / Trials | kept | kept (a team colourway is a valid goat everywhere) | cleared | per mode | n/a |
| **Title** (B from mode select, cold boot) | **cleared** | cleared | cleared | kept (rules are a preference, unchanged) | n/a |

Rules that apply on every restore, all unchanged:
- **WK-166 / CC-3.5:** a seat whose pad is gone comes back DISCONNECTED with a fresh 10 s grace. It never comes back as a live READY seat.
- **WK-27:** a goat this mode doesn't offer is re-seated on the balanced default and un-readied.
- **WK-125 / CC-4.8:** a confirming device that isn't seated takes the lowest EMPTY seat. A confirming device that is already seated
  changes nothing.

The table has a single source. `GameConfig.lobby` (seats) and `MatchConfig` (rules, devices, arena) hold the state. Screens read them
and never keep their own copy.

---

## 2. Flow, screen by screen

Reference couch for the whole spec: **P1 = pad:0, P2 = pad:1, P3 = keyboard, + 1 CPU** (CD7's couch). "Any joined device" means
pad:0, pad:1 or kb. CC-3.3 still applies: an unjoined pad cannot drive shared screens.

### 2.1 End cards: Brawl `VictoryScreen` and sports `SportsVictory`

**Layout** (1080p design units; measured from `WK-CD7_15` / `ds1_end_b`, where the row today is 3 × 380×90 with a 34 px gap):
- **Four buttons, one centred row, same y as today.** Each button is **360 × 90** with a **28 px** gap, so the row is 1,524 px wide and
  runs from x 198 to x 1722.
- With the focused button at 1.08 scale (about 389 px), the outer edges sit at about 184 and 1736. That clears the 5 % overscan band
  (96 px) on both sides.
- The row stays below the winner ribbon (Brawl: ribbon bottom about y 850, row top about y 870) and below the sports stats panel (bottom
  about y 800).
- Label text stays at the current size (≥ 40 px, CC-8.1). "CHANGE SETUP" measures about 261 px at 1080p, which leaves about 50 px of
  padding inside a 360 px button.
- Same FocusRow kit as today (WK-139). The row's pop-in stagger now covers 4 items, using the same per-item delay.

| # | Brawl label | Sports label | Action |
|---|---|---|---|
| 0 | **REMATCH** | **REMATCH** | unchanged |
| 1 | **CHANGE ARENA** | **CHANGE COURT** | **new:** straight to arena / court select with the lobby untouched (§2.2) |
| 2 | **CHANGE SETUP** | **CHANGE SETUP** | to the lobby with **READY kept** (§2.3) |
| 3 | **QUIT TO MENU** | **QUIT TO MENU** | to mode select with the **herd kept** (§2.4) |

**Focus and input.** The arm rules (CC-10.2 / WK-187: read time, fresh presses, joined devices, quiet gap) don't change.
- When the row arms, focus lands on **REMATCH** silently (WK-199).
- **← / →** (d-pad, stick, arrows, A/D) move focus and **wrap** across all 4 buttons (CC-5.2). Each move plays `ui_move`.
- **A / Enter / Space** activate the focused button with `ui_confirm`.
- The first **B / Esc** focuses **QUIT TO MENU** (index 3, the last button). The second B takes it.
- **Bug to fix in passing:** `VictoryScreen._on_verb` hardcodes `_focus == 2` / `_set_focus(2)` for "back". Use `_btns.size() - 1`, which
  is what `SportsVictory` already does.
- `_activate` indices become: 0 rematch, 1 arena (`arena_pressed`, new signal), 2 setup, 3 menu.
- The footer stays "A / ENTER Select · B / ESC Quit", with device-aware glyphs (CC-1.6).

**Wiring.**
- PartyMatch connects `arena_pressed`: set `GameConfig.resume_arena = true`, then `change_scene_to_file(SHELL_SCENE)`.
- SportsHUD connects `arena_pressed`: `match_button_pressed.emit(&"arena")`. `PartyMatch._on_match_button` gets an `&"arena"` arm with
  the same two lines.
- `_match_end_specs()`, the legacy fallback row, adds `{"text": "CHANGE COURT", "id": &"arena"}` at index 1 **for sports mode ids only**.
  The Trials rows are untouched (§9).

### 2.2 Arena / court select, reached from CHANGE ARENA

- `ShellRoot._ready` gets a new one-shot branch for `GameConfig.resume_arena`. It sets `_stack = ["main", "mode", "lobby"]` and calls
  `_show("arena", true)`. The lobby, the `InputRouter` join registry and `MatchConfig` are not touched.
- **Default focus (CC-5.6, applies to every entry to this screen):** the card that matches the current `MatchConfig` selection, if that
  card is on this screen. Otherwise the current default (the first card). How each selection maps to a card:
  - `RANDOM_ALL` → the RANDOM ROTATION card
  - `CIRCUIT` + `circuit_id` → that circuit's card (and that Trials set's card)
  - `SINGLE` + `single_arena_path` → the court card whose `court_id` matches, or the single-arena card whose `path` matches
  - The shelf scrolls so the focused card is visible (the same path as `grab_focus` today). On a cold first visit nothing matches, so the
    behaviour is exactly today's.
- **SHOULD (not part of the Accept):** a small **"LAST PLAYED"** chip on that card: cream on chocolate, 28 px, top-right corner of the
  card art, opposite the TIER chip. If it isn't built, the focus ring alone is enough to read.
- **A** launches exactly as today (`activate` → `shell.launch_match()`). The match spawns from the unchanged `MatchConfig`: same devices,
  goats, labels, teams and CPU count. Only the arena fields change. A seat whose pad is gone starts as a CPU, the same as REMATCH
  (DeviceWatch, WK-28b).
- **B** goes back to the **lobby** (`go_back`, so `nav_forward` is false). Every seat is still READY and READY TO FIGHT! is up. This is the
  existing "back from arena select keeps READY" path, under the §2.3 entry rules.
- **The press that crosses into this screen must not act on it (CC-5.7).** A held Enter or A from the end card must not launch the
  focused card. Only a fresh press after the screen's entry counts. QA checks this in A8.
- Header, preview and footer are unchanged ("PICK YOUR COURT" / the arena title; "A PLAY! · B Back · ◄► Choose").

### 2.3 Lobby, restored READY (CHANGE SETUP from an end card or pause, or B from §2.2)

**Entry state:**
- Every restored seat keeps its state (READY stays READY). Stamps show at rest: `set_ready(true, false)`, with no stamp animation and no
  `ui_ready` per seat.
- A seat with a gone pad is restored as DISCONNECTED (WK-166). That holds the banner down, exactly as today.
- If `roster_state() == "valid"`, the **READY TO FIGHT! band is up from the first frame**. It rides the screen's own 0.28 s scale-in, with
  no separate slide-in, and starts its breathe at +0.30 s.
- **No `ui_all_ready` sting on entry.** Set `_sting_sig` to the restored roster signature, so the sting only plays when a *press*
  completes the roster. This also covers CD7-09's stray stings: three `ui_all_ready` at lobby entry with nobody pressing.
- If the roster isn't valid (BRAWL solo with 0 CPUs, a DISCONNECTED seat, a full team), the existing amber hint or the waiting state shows
  instead. Nothing new.

**The stale-GO guard:**
- New knob `Tuning.lobby_restore_go_guard = 0.8` s, measured from lobby entry (`_enter_msec`). It applies only when the lobby opened
  with the band already up.
- 0-0.30 s: the existing `lobby_entry_grace` swallows the presses that crossed the screen change (CC-5.7). Silence is correct there.
- 0.30-0.80 s: a GO press (A on a READY panel, Start, Enter) gets `_soft_tick()` plus `_pop_banner()`. The press is answered, never
  eaten, and nothing proceeds.
- From 0.80 s: normal CC-4.4. Any READY player's Start or A proceeds to arena select, which opens focused on the last-played card (§2.2).
- `_banner_since` is set to the entry time, so the existing 0.35 s band guard can't fire either.
- Why this is enough: the worst a stale GO can do is reach arena select, and B there brings the couch straight back (1 press). A device
  that isn't really present can't GO at all: gone pads restore DISCONNECTED (which holds the band down), unjoined devices *join* on
  A/Start (which drops the band until they lock), and only joined devices drive arena select.

**What each player does here** (everything already exists; this item adds nothing new):
- **Change goat:** that player presses **B** (READY → PICKING, the band drops), cycles **← →**, then **A** (READY, and the band comes back
  with the sting, because a press completed the roster). The READY panels already show "B CHANGE" (`WK-CD7_40`).
- **Rules:** **View / Tab** flips the presser's panel (the band hides while RULES is open), **A** = DONE. The band comes back quietly.
- **Add a friend:** the new device presses **A** to join (the band drops), then **A** to lock.
- **Leave:** B on READY un-readies, B again leaves (CC-4.3).
- Hold-B by an unjoined device exits to mode select with the herd kept, as today.

**Copy:** no new strings. "READY TO FIGHT!" with the Start / Enter glyphs, and "B CHANGE" on READY panels, both already exist.

### 2.4 QUIT TO MENU → mode select → any mode

- **One change point:** `ShellRoot._ready`'s `quit_to_modes` branch stops calling `GameConfig.clear_lobby()`. Everything that sets
  `quit_to_modes` inherits the change: both end cards, pause hold-QUIT, DisconnectOverlay QUIT, and the Trials end screens.
- `GameConfig.lobby` and the `InputRouter` join registry both survive.
- **Mode select:** focus lands on the mode just played (WK-13 `first_focus`, unchanged). Any device may drive it (unchanged: mode select
  has no CC-3.3 filter). If an unseated friend confirms a card, they are auto-seated in the lowest EMPTY seat (WK-125).
- **B at mode select** → title → `_show("main")` clears the herd (unchanged; that is the front door).
- **The next lobby (forward entry):**
  - Every seat is restored on its device and P#, **PICKING**, on its kept goat. The panels show "A LOCK IN" as usual.
  - There is no join chime and no join motion: nobody pressed anything, and the panels arrive with the screen.
  - **Sports family crossing:** if the saved lobby came from a non-sports mode and this lobby is sports, re-seat every goat on the
    balanced default in slot order (P1 RED, P2 BLUE, P3 RED, P4 BLUE when all join). Persist the family as a new
    `GameConfig.lobby_family` field ("brawl" / "sports" / "trials"), written by `_persist`.
- P-numbers no longer reshuffle. CD7 found that after a quit, whoever confirmed the mode card became P1.

### 2.5 Doors that only inherit

- **Pause → CHANGE SETUP:** §2.3 (READY kept).
- **Pause → QUIT TO MENU (hold):** §2.4.
- **DisconnectOverlay → QUIT TO MENU:** §2.4. The lost pad's seat returns DISCONNECTED in the next lobby.
- **Trials end** (PLAY AGAIN / CHANGE SETUP / QUIT, CIRCUIT CLEAR's NEXT CIRCUIT): the shell-side rules apply (§2.3, §2.4). Its button row
  doesn't change in this item (§9).

---

## 3. Press counts

Setup: the reference couch (3 humans, 3 devices + 1 CPU). The end card is armed and focused on REMATCH. "Press" = one button-down by
one person. **Now** = the current build (CD7's measured route where one exists). **New** = this spec.

| Path | Now (presses / people) | **New (presses / people)** | CC-10.1 |
|---|---|---|---|
| **Rematch** | A = **1 / 1** | A = **1 / 1** | ≤ 1 ✓ |
| **Same goats, adjacent court** (SUNSET BEACH → CORAL COVE) | → A · A, A, Enter · Start · → A = **8 / 3** (CD7) | **→ A** (at court select) · **→ A** = **4 / 1** | reach court select in **2** ✓ |
| Same goats, court 2 cards away | 8 + 1 / 3 | → A · → → A = **5 / 1** | 2 ✓ |
| **One player swaps goat, same court** | → A · swapper → A · others A, A · Start · (k to find the court) A = **8+k / 3** | → → A · swapper B, →, A · Start · A = **8 / 1** (Start may come from anyone) | reach lobby in **3** ✓ |
| **Change a rule** (e.g. FIRST TO 10 → 5) | → A · 3 re-locks · View, ↓, ←, A · Start · A = **11 / 3** | → → A · View, ↓, ←, A · Start · A = **9 / 1** | 3 ✓ |
| **A 4th friend joins** | → A · 3 re-locks · new A, A · Start · A = **9 / 4** | → → A · new A, A · Start · A = **7 / 2** (the three seated players: 0) | 3 ✓ |
| **Change mode** (Brawl → Dropshot; cards TRIALS, BRAWL, ROCKETBALL, DROPSHOT, focus on BRAWL) | B B · → → A · P1 A · P2 A A · P3 Enter Enter · Start · A = **12 / 3**, P#s reshuffled | B B · → → A · P1 A, P2 A, P3 Enter (simultaneous) · Start · A = **10 / 3**, **1 press per extra person**, same P# and device | QUIT = B target ✓ |
| **Quit to menu and back, same mode** | B B · A · 1 + 2 + 2 joins/locks · Start · (k) A = **10+k / 3** | B B · A · 3 locks · Start · A (last-played focus) = **8 / 3** | ✓ |
| **End the session** (to the title) | B B · B = **3 / 1** | B B · B = **3 / 1** (herd cleared) | ✓ |

Read: changing arena or court goes from **8 presses by 3 people to 4 presses by 1 person**. Anything that changes setup now costs only
the person who changes something. A mode change costs **one press per extra person instead of two**, and nobody loses their seat number.

---

## 4. States

| State | Behaviour |
|---|---|
| **1P solo + CPUs** | Same rules. CHANGE SETUP: the lone seat is READY and the band is up if CPUs ≥ 1, otherwise the amber "add a CPU" hint shows. CHANGE ARENA works as normal |
| **4P full** | Same rules. A 5th device's A in the lobby gets the existing full-lobby deny. On mode select, a 5th device confirming a card is not seated (the lobby is full) and nothing errors |
| **A pad lost during the match**, RESUME WITHOUT, match ends | CHANGE ARENA / REMATCH: that seat starts as a CPU (DeviceWatch, unchanged). CHANGE SETUP / QUIT TO MENU: the seat restores DISCONNECTED with a 10 s countdown, the band is down, and any free device's A takes it over (PICKING) |
| **A pad lost at mode select** (between the quit and the lobby) | The next lobby restores that seat DISCONNECTED (WK-166). If the same pad comes back and presses A, it reclaims the seat (PICKING after a mode change) |
| **Pad taken over mid-match** (pad:2 took P2) | DeviceWatch already rewrites `GameConfig.lobby` / `MatchConfig`, so every door keeps pad:2 as P2 |
| **RULES open when GO is pressed** | Existing deny + nudge on the owner's panel |
| **Unjoined device on the end card / arena select** | Ignored (CC-3.3, unchanged) |
| **Unjoined device in a restored-READY lobby** | A / Start joins it. The band drops until it locks |
| **First frame after each transition** | End card → arena select: one card focused (last played). End card → lobby: no viewport focus, the panels and the band are the state. Quit → mode select: one card focused (the mode played). Exactly one focused element everywhere (CC-5.1) |
| **Input during transitions** | Presses that cross a screen change are swallowed (CC-5.7). Restored-READY GO presses from 0.30 to 0.80 s are answered (tick + pop), never silently eaten |

---

## 5. Copy

| Where | String | Note |
|---|---|---|
| Brawl end card, button 1 | **CHANGE ARENA** | CC-10.1's own word |
| Sports end card, button 1 (and the sports fallback row) | **CHANGE COURT** | matches "PICK YOUR COURT" |
| Both end cards, button 2 | **CHANGE SETUP** | unchanged; with ARENA beside it, SETUP reads as "goats, teams, rules" |
| Both end cards, button 3 | **QUIT TO MENU** | unchanged; it still leaves the match, which is what B means |
| Arena / court card chip (SHOULD) | **LAST PLAYED** | 28 px, cream on chocolate |
| Everything else | none | the lobby band, "B CHANGE", "A LOCK IN" and the footers all exist |

---

## 6. Build notes (S + S)

**Part 1, lane L (shell + lobby):**
1. `GameConfig.gd`:
   - add `resume_arena := false` (one-shot), `lobby_keep_ready := false` (one-shot) and `lobby_family := ""`;
   - keep `lobby_unready()`, which is no longer called.
2. `ShellRoot.gd._ready`:
   - **resume_setup branch:** replace `GameConfig.lobby_unready()` with `GameConfig.lobby_keep_ready = true`;
   - **new resume_arena branch:** `_stack = ["main", "mode", "lobby"]`, then `_show("arena", true)`;
   - **quit_to_modes branch:** remove `GameConfig.clear_lobby()`;
   - update the header comments (WK-144's "lobby cleared" is reversed here).
3. `HerdLobby.gd`:
   - `_restore_lobby`: consume `lobby_keep_ready` and skip the forward un-ready when it is set. Apply the sports-family re-seat (§2.4).
     Leave the WK-166 / WK-27 / WK-125 logic as it is.
   - On a valid restored roster: band at rest, `_sting_sig` primed, `_banner_since = _enter_msec`, and a `_restored_go_until` deadline
     for the §2.3 guard (checked in `_try_proceed`).
   - `_persist`: write `GameConfig.lobby_family = _mode`.
4. `ArenaSelect.gd.first_focus`: map the `MatchConfig` selection to a card (§2.2). Optionally add the LAST PLAYED chip.
5. `Tuning.gd`: `lobby_restore_go_guard = 0.8` in **its own block, as its own hunk**. WK-90's uncommitted hunks are in that file, so commit
   by explicit path and stage only your hunk.

**Part 2, lane V (end cards):**
1. `VictoryScreen.tscn` / `SportsVictory.tscn`: add `BtnArena` between `BtnRematch` and `BtnSetup`. All 4 buttons become 360 × 90, with
   the row separation set to 28.
2. `VictoryScreen.gd` / `SportsVictory.gd`:
   - add `signal arena_pressed`;
   - add `BtnArena` to `_btns`, with the label chosen per mode (VictoryScreen is Brawl-only, so "CHANGE ARENA"; SportsVictory uses
     "CHANGE COURT");
   - re-index `_activate`;
   - VictoryScreen: replace the hardcoded `2` in "back" with `_btns.size() - 1`.
3. `PartyMatch.gd`: connect `_victory.arena_pressed`, add the `&"arena"` arm in `_on_match_button`, and add the sports-only spec entry in
   `_match_end_specs`.
4. `SportsHUD.gd`: one line, `_victory.arena_pressed.connect(func() -> void: match_button_pressed.emit(&"arena"))`. That is lane H's
   file, so give WK-186 a heads-up.

Parse gate after both parts (`--headless --editor --quit`; no class_name changes are expected). The rendered Accept (§8) waits for the
Godot window after WK-90 step 1.

---

## 7. COUCH_CONVENTIONS amendments (the director applies them when this item ships)

- **CC-4.7 (replace):** "**The couch stays seated.** Joined devices, seats (P#) and goats survive every door except the title: REMATCH,
  CHANGE ARENA, CHANGE SETUP, back from arena select, QUIT TO MENU and hold-B out of the lobby. READY survives every door that keeps the
  mode (CHANGE ARENA, CHANGE SETUP, back from arena select). Entering a lobby forward from mode select un-readies everyone, because a new
  mode is a new decision. A sports lobby entered from a non-sports one re-seats goats on the balanced teams. The title (or a cold boot)
  clears the herd. CC-3.5 disconnect rules apply on every restore. Full table: `docs/specs/wk203_couch_stays_seated_2026-11-20.md` §1."
- **CC-4.4 (append):** "A lobby that opens with everyone already READY shows the band from its first frame, without the all-ready
  sting. GO counts from `Tuning.lobby_restore_go_guard` (0.8 s) after entry; an earlier GO is answered with a tick and a band pop."
- **CC-5.6 (append):** "Arena and court select focus the arena or court just played (the current MatchConfig selection) when it is on
  the screen."
- **CC-10.1 (replace the first sentence):** "Match end → one row: **REMATCH** (default, 1 press) · **CHANGE ARENA** (CHANGE COURT in
  sports; 2 presses, straight to arena select with the lobby untouched) · **CHANGE SETUP** (3 presses, lobby with READY kept) ·
  **QUIT TO MENU** (last; first B focuses it, second B takes it)."
- WK-144's "lobby cleared" note is superseded. Its destination (mode select) stands.

---

## 8. Accept checklist (qa-playtester, rendered, simulated pads)

**Rig:**
- Rendered game on its own port, 1280×720 for the flow, plus one 1920×1080 relaunch for A1 and A18.
- **Devices: pad:0, pad:1, pad:2 + keyboard.** Pads go through `gbplay.py raw '{"command":"gamepad","params":{"type":"button","index":N,"value":1,"device":D}}'`,
  then the same with `"value":0`. Button indices: A 0, B 1, View 4, Start 6, d-pad ↑ 11, ↓ 12, ← 13, → 14. The keyboard goes through
  `gbplay.py key`.
- Inject the CD7 `SfxLog` to log sound ids.
- Baseline couch: **P1 pad:0, P2 pad:1, P3 kb, 1 CPU**, unless a check says otherwise.
- For each check, record the stills, the eval reads named here, and pass/fail.

| # | Check | Pass when |
|---|---|---|
| A1 | Brawl end card, 1080p and 720p stills | 4 buttons in one row: REMATCH · CHANGE ARENA · CHANGE SETUP · QUIT TO MENU. No clipping, no overlap with the ribbon or panel, focused button edges inside the 5 % band. After arming, focus is on REMATCH |
| A2 | End-card navigation (pad:1) | → walks 0→1→2→3, → on 3 wraps to 0, ← on 0 wraps to 3, `ui_move` each time. B from REMATCH focuses QUIT; a second B takes it (lands on mode select) |
| A3 | **CHANGE ARENA from Brawl** (pad:1: → A) | ArenaSelect within **2 presses**. Shell stack == `["main","mode","lobby"]`. The focused card is the arena just played. `InputRouter.joined` still holds pad:0, pad:1, kb. pad:2's d-pad and A do nothing |
| A4 | → A on the next card | The match starts with the same `human_devices`, `skin_ids`, `human_labels` and `bot_count` as before. Only the arena fields changed |
| A5 | **CHANGE COURT from Dropshot and from Rocketball** | As A3 / A4 on the court shelf; `team_ids` unchanged; adjacent court in **4 presses** total |
| A6 | Holding Enter (kb) through CHANGE ARENA's confirm | Arena select opens and **does not launch** until a fresh press (CC-5.7) |
| A7 | CHANGE ARENA → B (pad:0) | Lobby: all 3 seats READY, band up on the first frame. SfxLog has **no `ui_all_ready`** on entry. P2's B un-readies only P2 (band drops). P2's A re-locks (band back, sting plays once) |
| A8 | **CHANGE SETUP** (→ → A) then the GO guard | Lobby restored READY with the band up. pad:0 Start at about 0.5 s → tick + band pop, still on the lobby. Start at ≥ 0.9 s → ArenaSelect focused on the last-played card. Repeat with kb Enter mashed every 100 ms from the end-card confirm: still on the lobby until ≥ 0.8 s |
| A9 | **Stale device** | During the match, `InputRouter.simulate_device_lost("pad:1")` → RESUME WITHOUT → match end → CHANGE SETUP. P2 is DISCONNECTED with a countdown, the band is down, and pad:0 Start only flashes the waiting panel. pad:2's A takes P2 over as PICKING. Second run: let the 10 s run out → P2 EMPTY, band up if the roster is valid |
| A10 | Same stale device → **CHANGE ARENA** instead | The match starts with P2 played by a CPU (the REMATCH rule). No lobby detour, no crash |
| A11 | **QUIT TO MENU from Brawl** (B, B), then DROPSHOT (pad:1: → → A) | Mode select focused on BRAWL. `GameConfig.lobby` has 3 seats. The Dropshot lobby has P1 pad:0, P2 pad:1, P3 kb, all PICKING, P#s unchanged. Teams balanced: RED P1 + P3, BLUE P2. No join chimes. Each person's single A locks, then Start → court select: **10 presses**, 1 per extra person |
| A12 | Dropshot → pause hold QUIT TO MENU (kb owns the pause) → ROCKETBALL | Goats and teams kept as they were in Dropshot (sports → sports), all PICKING |
| A13 | Rocketball → QUIT → BRAWL | Goats kept (team colourways), PICKING |
| A14 | **QUIT TO TITLE** | From mode select, B → title. `GameConfig.lobby == []`, `InputRouter.joined` empty. PLAY → BRAWL from pad:2 → only pad:2 seated, as P1 (CC-4.8) |
| A15 | Pad lost at mode select | After a QUIT: `simulate_device_lost("pad:1")` → enter a mode → P2 DISCONNECTED with a 10 s grace. `simulate_device_found` + pad:1 A → P2 PICKING on its goat |
| A16 | **CD7-09 path** | Sports match → kb pause → CHANGE SETUP → (court) → pad pause → hold QUIT TO MENU → TRIALS. All three seated PICKING. No `ui_all_ready` at entry. (If it still reproduces, file it under WK-209) |
| A17 | Hold-B parity | An unjoined pad holds B out of a seated lobby → mode select. `GameConfig.lobby` equals what the QUIT TO MENU path leaves (same seats, goats, family) |
| A18 | Rendered grade stills (ui-ux) | 1080p: Brawl end card, sports end card, restored-READY lobby (first frame + 0.5 s), court select with the last-played focus. 720p: both end cards |
| A19 | Sound ids (SfxLog) | `ui_confirm` on CHANGE ARENA / COURT / SETUP. `ui_move` on row moves. No `ui_all_ready` / `ui_join` / `ui_ready` on any restore entry. The sting plays exactly once per press-completed roster |
| A20 | Trials unchanged | Trials end row still PLAY AGAIN / CHANGE SETUP / QUIT. Its CHANGE SETUP lands READY (band up), and its QUIT keeps the herd |

ui-ux grades A1, A7, A8 and A18 from the stills and SfxLog. Ship needs every row passing.

---

## 9. Not in this item (proposed follow-ups for the producer)

- **WK-203b (P3/S, lane T, after WK-202): CHANGE CIRCUIT on the Trials end row**, so Trials meets CC-10.1's 2-press "change arena" too.
  Today Trials gets there through CHANGE SETUP → Start = 3 presses, or NEXT CIRCUIT after a clear.
- **WK-193b (P3/S, optional): a "herd strip" on mode select.** The seated players' goat heads and P# chips in the footer, so the couch
  can *see* it is still seated (and that B → title empties it). It isn't needed for correctness, because the lobby shows the state one
  screen later.
- **WK-209** (CD7-09) stays its own item. A16 runs its path as a side effect.
