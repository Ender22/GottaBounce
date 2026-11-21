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
## order (roster_skins()); new goats are appended at the end. Until the four new goats' art + names exist, the
## shipped roster stays the six below. QA can test a 10-goat roster with env GB_QA_ROSTER10=1 (QA_SKINS, never a
## default, never shipped as a goat).

const SKIN_COLORS := {
	"pink": Color("#ff5fa8"),    # POGO
	"blue": Color("#4aa8ff"),    # BUTCH
	"green": Color("#54c94a"),   # ZIGGY
	"yellow": Color("#ffc93f"),  # PUFF
	"purple": Color("#a15fff"),  # VEX
	"orange": Color("#ff7a2d"),  # BILLY
}

const SKIN_NAMES := {
	"pink": "POGO", "blue": "BUTCH", "green": "ZIGGY",
	"yellow": "PUFF", "purple": "VEX", "orange": "BILLY",
}

## WK-241b QA ONLY (env GB_QA_ROSTER10=1): four PLACEHOLDER goats appended after the six so the 10-goat select bar,
## CPU picks and title cast can be tested before the real art lands. They borrow an existing goat's art ("art") and
## wear the spec's example test colours (herd_lobby_10 §7) under obviously-fake names. NOT the new goats.
const QA_ROSTER_ENV := "GB_QA_ROSTER10"
const QA_SKINS := {
	"qa_aqua": {"color": Color("#2BD9CA"), "name": "TESTA", "art": "green"},    # QA placeholder (goat 7)
	"qa_ultra": {"color": Color("#2D12B2"), "name": "TESTB", "art": "blue"},    # QA placeholder (goat 8)
	"qa_brick": {"color": Color("#B22430"), "name": "TESTC", "art": "orange"},  # QA placeholder (goat 9)
	"qa_olive": {"color": Color("#8C7A1C"), "name": "TESTD", "art": "yellow"},  # QA placeholder (goat 10)
}

## Fallback when a skin id is unknown (should not happen with the shipped skins).
const UNKNOWN_COLOR := Color(0.94, 0.94, 0.94, 1.0)

## WK-241h: per-goat sprite FRAMING of the idle texture (keyed by ART skin, i.e. the bouncer_<art>_idle.png file).
## ball_center = the round body's centre as a fraction of the idle texture (x from the left edge in the native
## right-facing art, y from the top). Player puts this texture point on the collider centre.
## ball_frac = the share of the idle texture WIDTH that is drawn as 2.2 x collider radius (sets the sprite scale).
## Measured in the rendered game (BACKLOG WK-241h; probe + scripts in tools/framing/): front edge, belly bottom and ball top of
## each goat vs its hitbox, round-ball assumption (the back of every ball is hidden by the strap/arm). The six spread
## x 0.583-0.634 / y 0.488-0.623, so one shared constant cannot frame them all (the old shared (0.57, 0.51) drew the
## ball 2-9 px ahead of its hitbox and PURPLE 16 px low).
## ball_frac stays the old shared 0.66 for every goat (no size change in WK-241h). The measured ball width shares are
## pink 0.70, blue 0.67, green 0.74, yellow 0.76, purple 0.65, orange 0.64: equalising drawn ball size is an art call.
## A new goat adds its row here, measured on its FINAL art (the four WK-241d idles are still changing, so no rows yet).
const SKIN_FRAMING := {  # WK-241h
	"pink": {"ball_center": Vector2(0.606, 0.488), "ball_frac": 0.66},    # POGO  # WK-241h
	"blue": {"ball_center": Vector2(0.630, 0.494), "ball_frac": 0.66},    # BUTCH  # WK-241h
	"green": {"ball_center": Vector2(0.627, 0.549), "ball_frac": 0.66},   # ZIGGY  # WK-241h
	"yellow": {"ball_center": Vector2(0.583, 0.499), "ball_frac": 0.66},  # PUFF  # WK-241h
	"purple": {"ball_center": Vector2(0.629, 0.623), "ball_frac": 0.66},  # VEX  # WK-241h
	"orange": {"ball_center": Vector2(0.634, 0.562), "ball_frac": 0.66},  # BILLY  # WK-241h
}
## WK-241h: framing for art with no row (the pre-WK-241h shared Player.SPRITE_BALL_CENTER / SPRITE_BALL_FRAC).
const DEFAULT_FRAMING := {"ball_center": Vector2(0.57, 0.51), "ball_frac": 0.66}  # WK-241h

## WK-241b: true when the QA 10-goat roster override is on (env GB_QA_ROSTER10=1). Never on by default.
static func qa_roster10() -> bool:
	return OS.get_environment(QA_ROSTER_ENV) == "1"

static func _qa(skin: String) -> Dictionary:
	if QA_SKINS.has(skin) and qa_roster10():
		var d: Dictionary = QA_SKINS[skin]
		return d
	return {}

## WK-241b: every selectable goat skin, in roster order (the six originals first, new goats appended).
static func roster_skins() -> Array:
	var out: Array = SKIN_COLORS.keys()
	if qa_roster10():
		out.append_array(QA_SKINS.keys())
	return out

## Identity colour of a goat skin id ("pink" .. "orange"). Unknown -> UNKNOWN_COLOR.
static func color_for_skin(skin: String) -> Color:
	if SKIN_COLORS.has(skin):
		var c: Color = SKIN_COLORS[skin]
		return c
	var q: Dictionary = _qa(skin)
	if not q.is_empty():
		var qc: Color = q["color"]
		return qc
	return UNKNOWN_COLOR

static func has_skin(skin: String) -> bool:
	return SKIN_COLORS.has(skin) or not _qa(skin).is_empty()

## Goat display name for a skin id ("blue" -> "BUTCH"). Unknown -> the id upper-cased.
static func name_for_skin(skin: String) -> String:
	var q: Dictionary = _qa(skin)
	if not q.is_empty():
		return str(q["name"])
	return str(SKIN_NAMES.get(skin, skin.to_upper()))

## WK-241b: the skin whose sprite files (bouncer_<art>_*.png) draw this goat. Identity for every real goat; a QA
## placeholder borrows an existing goat's art.
static func art_skin(skin: String) -> String:
	var q: Dictionary = _qa(skin)
	if not q.is_empty():
		return str(q["art"])
	return skin

## WK-241h: the idle-texture framing for a goat skin (follows art_skin(), so a QA placeholder frames like the art it
## borrows). {"ball_center": Vector2, "ball_frac": float}; DEFAULT_FRAMING when the art has no row.
static func framing_for(skin: String) -> Dictionary:  # WK-241h
	var art: String = art_skin(skin)
	var d: Dictionary = SKIN_FRAMING.get(art, DEFAULT_FRAMING)
	return d

## WK-241b QA: a placeholder's borrowed art is tinted toward its test colour where only the sprite shows (CPU tray head,
## title bobber), so it never reads as the goat whose art it borrows. White (no tint) for every real goat.
static func qa_tint(skin: String) -> Color:
	if art_skin(skin) == skin:
		return Color.WHITE
	return Color.WHITE.lerp(color_for_skin(skin), 0.6)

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
