# WK-241c: what defines a goat (inventory for the 6 -> 10 expansion), 2026-11-21

Source: code inventory run 2026-11-21 (read-only). Key = the "skin" colour word (pink/blue/green/yellow/purple/orange); the lobby
also uses a lowercase id (pogo...). No single registry; missing a table mostly falls back SILENTLY. Feel deltas are OFF today
(lobby writes "bouncer" for every player, HerdLobby.gd:1295 -> Standard profile; WK-32), so all goats play identically.

## 1. Tables to edit per new goat
- src/core/PlayerIdentity.gd:11-18 SKIN_COLORS (unknown -> off-white UNKNOWN_COLOR); :20-23 SKIN_NAMES
- src/ui/HerdLobby.gd:28-35 HEROES {id, skin, blurb} (order = carousel/ribbon; lobby state stores indices -> append new goats at the end)
- src/modes/BrawlMode.gd:158 SKIN_ROSTER (CPU colour pick order; only the first free entries are ever used - new goats appear as CPUs only
  if placed early; lobby CPU preview mirrors it HerdLobby.gd:1185-1201)
- src/modes/SportsMode.gd:31 TEAM_SKINS [["pink","orange"],["blue","green"]] (RED warm / BLUE cool, cross-team pairs >= 90 deg hue,
  DECISIONS 366-370) - decide per new goat: team member or Brawl/Trials only
- src/systems/AudioManager.gd:64-75 sound entries bleat_<id>, bleat_ghost_<id>; :138-146 BLEAT_BY_SKIN + BLEAT_FALLBACK_ORDER
  (missing -> borrowed voice in match, SILENT lobby READY bleat)
- src/core/CharacterProfiles.gd:18-39 (feel deltas, unused today)
- src/ui/Backdrop.gd:14-23 BOBBERS (6 fixed title positions; goats 7-10 absent unless re-laid out)
- src/modes/PartyMatch.gd:122-125 unused duplicate SKIN_NAMES; :49-51 PLAYER_COLORS fallback only

## 2. Assets per goat (exactly 6 + .import each)
| file | path |
|---|---|
| idle | assets/characters/bouncer_<skin>_idle.png (Player.gd:415; HUD, lobby, victory, score, ghosts, backdrop) |
| squash | assets/characters/bouncer_<skin>_squash.png (optional) |
| charge | assets/characters/bouncer_<skin>_charge.png (super-aim AND launch) |
| portrait | assets/ui/portraits/portrait_<id>.png |
| bleat | assets/sfx/bleat_<id>.ogg |
| ghost bleat | assets/sfx/bleat_ghost_<id>.ogg |
Not per goat: super-aim pose (charge covers it), ghost sprite (shader on idle), victory/podium/end-card/kill heads (idle), Trials crests (per circuit).
FRAMING: sprite scale is derived from the idle's WIDTH (Player.gd:221-222,427) assuming body = 66 % of width centred at (0.57, 0.51);
new idles must be framed like the existing ones or the goat will look a different size with the same hitbox. Existing sizes: idle ~665-780 x
570-702; charge ~1104-1254 x 357-533; squash ~813-1111 x 250-546; portrait ~982-1023 x 941-980.

## 3. Name rules
- Portrait filename MUST equal the lowercased display name (PauseMenu.gd:160, DisconnectOverlay.gd:147 build it from the name) - no spaces
  or punctuation in names.
- Lobby name banner 372 px @ 52 pt, overflow clipped (LobbySlot.tscn:317-340); blurb ~2 lines @ 28 pt in 384x64.
- CPU name tag width assumption Tuning.wk231_tag_half_w_wpx (~165 px for "BILLY CPU").

## 4. Colour consumers (automatic via PlayerIdentity.color_for_skin)
HUD card, pips/tags, KO pops, kill list, edge bubbles (gold-near hue swap Tuning.gd:425-428 - fires for yellow/orange goats), ghosts
(GhostGoat.gd, ghost.gdshader flattens off-hue saturation), Trials pips, hold buttons, seat strip, lobby medallions. No goat colourblind mode.

## 5. Lobby
Ribbon: one row of 140x110 medallions + 22 sep -> 10 = 1598 px of 1920 (fits, tight). Sports shows only TEAM_SKINS. 4 seats x 420 px;
fighter cap 4; carousel wraps (roster-size independent).

## 6. Body: Player.gd:12 BODY_RADIUS 44 for all; Tuning.sports_pressure_apex_body_r 44 duplicate. No per-goat tuning.

## 7. Save: none for goats (session-only lobby indices).

## 8. Docs to update when goats land
assets/CATALOG.md rows 10-16, 19; docs/briefs/character_theme_bible.md §2 (says 6 heroes + 2 reserved recolour slots teal #2FD0C0 / red
#FF5A4A, "we do NOT invent two thin characters" - SUPERSEDED by the owner 2026-11-21, see DECISIONS); character_art_bible.md §0 hard rules
(horns neutral bone #F2E6D0, inside the head outline), §5 naming bouncer_{color}_*; character_select_busts.md; ghost_goats brief §4 palette
+ colourblind pairs; v2_character_feel_deltas.md; frontend_ux_spec.md; VISION.md cast note; DECISIONS 366-370 (team colours);
art-pipeline skill §6/§9 are stale (no super_aim pose exists; charge covers it).

## 9. Risks with 10 goats
Colour: current hues BILLY 22, PUFF 43, ZIGGY 115, BUTCH 209, VEX 265, POGO 333. Free gaps teal ~175, lime ~80, red ~0, magenta ~300 -
but red collides with Sports RED #ff4b6a / danger / damage / low-fuel reds, cyan with Unlimited Boost cyan, magenta with the bubblegum mat
and VEX/POGO, gold/orange with fuel gold + spring mat. Separate new goats by LIGHTNESS or PATTERN (e.g. a near-black goat, a cream goat -
cream risks the off-white unknown fallback and cream UI panels). Also: CPUs, Sports teams, title backdrop, bleat table, portrait naming,
banner length, idle framing (above).
