class_name PlayerIdentity
## ONE player = ONE colour = their goat's colour (BACKLOG WK-08 · audit C-08 / R-04 / D-03 · COUCH_CONVENTIONS
## CC-8.3). The single source of truth for each goat skin's identity colour + display name. Every identity
## surface (HUD card, P# pip / name tag, edge chevron, banners, ScoreScreen, VictoryScreen) reads
## `PartyMatch.player_color(i)`, which resolves through `color_for_skin(players[i].skin)` — so a player's
## colour always follows the skin they actually WEAR (Sports team colourways included), never their slot.
##
## Values are the Herd roster colours (ex-CharacterSelect.gd:17-30). The Herd Lobby reads its goat colours and
## names from here too (HerdLobby._hero, WK-81) — this is the only copy.
##
## WK-241b: the roster is SIZE-DRIVEN (the Herd grows 6 -> 10, owner 2026-11-21). SKIN_COLORS order IS the roster
## order (roster_skins()); new goats are appended at the end.
## WK-241e: the four new goats (docs/briefs/herd_expansion_2026-11-21.md §0/§5) are wired as roster positions 7-10. They
## replace the WK-241b GB_QA_ROSTER10 placeholders (retired).

const SKIN_COLORS := {
	"pink": Color("#ff5fa8"),    # POGO
	"blue": Color("#4aa8ff"),    # BUTCH
	"green": Color("#54c94a"),   # ZIGGY
	"yellow": Color("#ffc93f"),  # PUFF
	"purple": Color("#a15fff"),  # VEX
	"orange": Color("#ff7a2d"),  # BILLY
	"indigo": Color("#2d12b2"),  # MOPE (goth, ultramarine)  # WK-241e
	"wine": Color("#8e1450"),    # IMP (devil, black-cherry wine)  # WK-241e
	"pine": Color("#1f7a5a"),    # GRIT (rugged bearded, pine)  # WK-241e
	"aqua": Color("#2bd9ca"),    # CHIVO (luchador, aqua)  # WK-241e
}

const SKIN_NAMES := {
	"pink": "POGO", "blue": "BUTCH", "green": "ZIGGY",
	"yellow": "PUFF", "purple": "VEX", "orange": "BILLY",
	"indigo": "MOPE", "wine": "IMP", "pine": "GRIT", "aqua": "CHIVO",  # WK-241e
}

## WK-241e: a goat whose portrait file exists but is NOT approved yet (art-director gate) shows its idle-sprite
## fallback everywhere a portrait is drawn (lobby bust + select bar, PauseMenu, DisconnectOverlay). Remove the row
## when the art-director clears the replacement file (it is replaced in place, same path).
## (MOPE was held here until her portrait edit shipped: c007ef2, art-director Ship b3b1cb5.) Empty = every portrait shown.
const PORTRAIT_HOLD := {  # WK-241e
}

## Fallback when a skin id is unknown (should not happen with the shipped skins).
const UNKNOWN_COLOR := Color(0.94, 0.94, 0.94, 1.0)

## WK-241h: per-goat sprite FRAMING of the idle texture (keyed by ART skin, i.e. the bouncer_<art>_idle.png file).
## ball_center = the round body's centre as a fraction of the idle texture (x from the left edge in the native
## right-facing art, y from the top). Player puts this texture point on the collider centre.
## ball_frac = the share of the idle texture WIDTH that is drawn as 2.2 x collider radius (sets the sprite scale).
## WK-241i RULE (docs/briefs/wk241i_ball_frac_2026-11-22.md): every goat's drawn ball = its hitbox. The OUTER edge of the ball's
## dark outline sits at 1.08 x the collider radius (PUFF 1.12: wool tufts), so the coloured body fills the collider and the
## ~3 px outline lies on the surface it touches. ball_frac = 0.66 x (ball radius measured at 0.66, in R) / 1.08 (PUFF / 1.12).
## Drawn size then follows the collider (R x CharacterProfile.size_scale), not the art's padding.
## Measured in the rendered game (BACKLOG WK-241h; probe + scripts in tools/framing/): front edge, belly bottom and ball top of
## each goat vs its hitbox, round-ball assumption (the back of every ball is hidden by the strap/arm). The six spread
## x 0.583-0.634 / y 0.488-0.623, so one shared constant cannot frame them all (the old shared (0.57, 0.51) drew the
## ball 2-9 px ahead of its hitbox and PURPLE 16 px low).
## (WK-241h kept ball_frac 0.66 for every goat; the width shares it quoted are superseded by the WK-241i rule above.)
## A new goat adds its row here, measured on its FINAL art.
## WK-241e: the four new goats measured the same way (tools/framing/shoot.sh --old + measure.py, evidence
## tools/out/wk/WK-241e/framing/). Ball centre vs hitbox at the default (0.57, 0.51), world px (+ = forward / down):
## MOPE +3.6/+0.4 (T = hair-cap top: the cap IS the ball's top curve), IMP +7.5/+1.2, GRIT +5.8/+0.5 (F read above the
## front arm nub; T read between the horns on the texture), CHIVO +10.7/0.0. With these rows the WK-241d intake
## PADDING is no longer needed for CENTRING: CHIVO's / GRIT's bottom rows can be trimmed (then re-measure the y here).
## IMP's / MOPE's right-edge padding: trimming it changes W, so re-measure ball_frac (WK-241i rule) on the trimmed art.
const SKIN_FRAMING := {  # WK-241h  # WK-241i: ball_frac per goat
	"pink": {"ball_center": Vector2(0.606, 0.488), "ball_frac": 0.717},    # POGO  # WK-241h  # WK-241i
	"blue": {"ball_center": Vector2(0.630, 0.494), "ball_frac": 0.688},    # BUTCH  # WK-241h  # WK-241i
	"green": {"ball_center": Vector2(0.627, 0.549), "ball_frac": 0.727},   # ZIGGY  # WK-241h  # WK-241i
	"yellow": {"ball_center": Vector2(0.583, 0.499), "ball_frac": 0.755},  # PUFF  # WK-241h  # WK-241i
	"purple": {"ball_center": Vector2(0.629, 0.623), "ball_frac": 0.655},  # VEX  # WK-241h  # WK-241i
	"orange": {"ball_center": Vector2(0.634, 0.562), "ball_frac": 0.643},  # BILLY  # WK-241h  # WK-241i
	"indigo": {"ball_center": Vector2(0.595, 0.514), "ball_frac": 0.700},  # MOPE  # WK-241e  # WK-241i
	"wine": {"ball_center": Vector2(0.621, 0.520), "ball_frac": 0.648},    # IMP  # WK-241e  # WK-241i
	"pine": {"ball_center": Vector2(0.610, 0.514), "ball_frac": 0.688},    # GRIT  # WK-241e  # WK-241i
	"aqua": {"ball_center": Vector2(0.643, 0.510), "ball_frac": 0.684},    # CHIVO  # WK-241e  # WK-241i
}
## WK-241h: framing for art with no row (the pre-WK-241h shared Player.SPRITE_BALL_CENTER / SPRITE_BALL_FRAC).
const DEFAULT_FRAMING := {"ball_center": Vector2(0.57, 0.51), "ball_frac": 0.66}  # WK-241h

## WK-241b: every selectable goat skin, in roster order (the six originals first, new goats appended).
static func roster_skins() -> Array:
	var out: Array = SKIN_COLORS.keys()
	return out

## Identity colour of a goat skin id ("pink" .. "orange"). Unknown -> UNKNOWN_COLOR.
static func color_for_skin(skin: String) -> Color:
	if SKIN_COLORS.has(skin):
		var c: Color = SKIN_COLORS[skin]
		return c
	return UNKNOWN_COLOR

static func has_skin(skin: String) -> bool:
	return SKIN_COLORS.has(skin)

## Goat display name for a skin id ("blue" -> "BUTCH"). Unknown -> the id upper-cased.
static func name_for_skin(skin: String) -> String:
	return str(SKIN_NAMES.get(skin, skin.to_upper()))

## WK-241b: the skin whose sprite files (bouncer_<art>_*.png) draw this goat. Identity for every goat today (the seam
## the retired WK-241b QA placeholders used to borrow art; kept so every sprite consumer has one lookup).
static func art_skin(skin: String) -> String:
	return skin

## WK-241e: res:// path of the goat's portrait (portrait_<lowercased name>.png, the PauseMenu / DisconnectOverlay rule),
## or "" when there is none or it is held back by PORTRAIT_HOLD. Callers fall back to the idle sprite (or hide).
static func portrait_path(skin: String) -> String:  # WK-241e
	if PORTRAIT_HOLD.has(skin):
		return ""
	var p: String = "res://assets/ui/portraits/portrait_%s.png" % name_for_skin(skin).to_lower()
	return p if ResourceLoader.exists(p) else ""

## WK-241h: the idle-texture framing for a goat skin (follows art_skin()). {"ball_center": Vector2, "ball_frac": float};
## DEFAULT_FRAMING when the art has no row.
static func framing_for(skin: String) -> Dictionary:  # WK-241h
	var art: String = art_skin(skin)
	var d: Dictionary = SKIN_FRAMING.get(art, DEFAULT_FRAMING)
	return d

## WK-241e: a goat colour used as TEXT on a dark chocolate plate (CPU name tag), lifted toward white until its CIELAB
## lightness reaches Tuning.herd_dark_text_min_l. The six are already above it (unchanged); the deep new goats (MOPE,
## IMP, GRIT) keep their hue but read. Fills / rims / bars keep the true identity colour. min_l < 0 = the plate floor;
## text drawn straight over the ARENA passes Tuning.herd_arena_text_min_l (WK-241e F1).
static func text_on_dark(c: Color, min_l: float = -1.0) -> Color:  # WK-241e
	var floor_l: float = Tuning.herd_dark_text_min_l if min_l < 0.0 else min_l
	var out: Color = c
	var t := 0.0
	while _lab(out).x < floor_l and t < 1.0:
		t += 0.05
		out = c.lerp(Color.WHITE, t)
	return out

## WK-241b: CIEDE2000 colour difference between two sRGB colours (the herd_lobby_10 §7 / §8 gates: CPU contrast,
## title columns). POGO-VEX = 25.0.
static func delta_e(c1: Color, c2: Color) -> float:
	var l1: Vector3 = _lab(c1)
	var l2: Vector3 = _lab(c2)
	var cc1: float = sqrt(l1.y * l1.y + l1.z * l1.z)
	var cc2: float = sqrt(l2.y * l2.y + l2.z * l2.z)
	var cb7: float = pow((cc1 + cc2) * 0.5, 7.0)
	var g: float = 0.5 * (1.0 - sqrt(cb7 / (cb7 + pow(25.0, 7.0))))
	var a1p: float = (1.0 + g) * l1.y
	var a2p: float = (1.0 + g) * l2.y
	var c1p: float = sqrt(a1p * a1p + l1.z * l1.z)
	var c2p: float = sqrt(a2p * a2p + l2.z * l2.z)
	var h1p: float = fposmod(rad_to_deg(atan2(l1.z, a1p)), 360.0)
	var h2p: float = fposmod(rad_to_deg(atan2(l2.z, a2p)), 360.0)
	var dlp: float = l2.x - l1.x
	var dcp: float = c2p - c1p
	var dhp := 0.0
	if c1p * c2p != 0.0:
		dhp = h2p - h1p
		if dhp > 180.0:
			dhp -= 360.0
		elif dhp < -180.0:
			dhp += 360.0
	var dhh: float = 2.0 * sqrt(c1p * c2p) * sin(deg_to_rad(dhp * 0.5))
	var lbp: float = (l1.x + l2.x) * 0.5
	var cbp: float = (c1p + c2p) * 0.5
	var hbp: float = h1p + h2p
	if c1p * c2p != 0.0:
		if absf(h1p - h2p) <= 180.0:
			hbp = (h1p + h2p) * 0.5
		elif h1p + h2p < 360.0:
			hbp = (h1p + h2p + 360.0) * 0.5
		else:
			hbp = (h1p + h2p - 360.0) * 0.5
	var t: float = 1.0 - 0.17 * cos(deg_to_rad(hbp - 30.0)) + 0.24 * cos(deg_to_rad(2.0 * hbp)) \
		+ 0.32 * cos(deg_to_rad(3.0 * hbp + 6.0)) - 0.20 * cos(deg_to_rad(4.0 * hbp - 63.0))
	var dtheta: float = 30.0 * exp(-pow((hbp - 275.0) / 25.0, 2.0))
	var cbp7: float = pow(cbp, 7.0)
	var rc: float = 2.0 * sqrt(cbp7 / (cbp7 + pow(25.0, 7.0)))
	var lm: float = (lbp - 50.0) * (lbp - 50.0)
	var sl: float = 1.0 + 0.015 * lm / sqrt(20.0 + lm)
	var sc: float = 1.0 + 0.045 * cbp
	var sh: float = 1.0 + 0.015 * cbp * t
	var rt: float = -sin(deg_to_rad(2.0 * dtheta)) * rc
	var a: float = dlp / sl
	var b: float = dcp / sc
	var c: float = dhh / sh
	return sqrt(a * a + b * b + c * c + rt * b * c)

## sRGB -> CIELAB (D65), as (L, a, b).
static func _lab(c: Color) -> Vector3:
	var lin := func(v: float) -> float:
		return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	var r: float = lin.call(c.r)
	var g: float = lin.call(c.g)
	var b: float = lin.call(c.b)
	var x: float = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047
	var y: float = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b
	var z: float = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883
	var f := func(v: float) -> float:
		return pow(v, 1.0 / 3.0) if v > 216.0 / 24389.0 else (24389.0 / 27.0 * v + 16.0) / 116.0
	var fx: float = f.call(x)
	var fy: float = f.call(y)
	var fz: float = f.call(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))
