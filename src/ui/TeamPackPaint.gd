extends RefCounted
## WK-244c kit 3 "bust / tray / end-card pack pass" (AD grade docs/audit/2026-12-06_wk244c_kit3_ad_shipped.md; spec wk244 §2.3 "the
## tray never lies"): the team_pack material for UI goat art, so the lobby bust, the sports CPU tray heads and the sports end card wear
## the same team jetpack the goat wears on court. Same shader, paint, bands and shading uniforms as Player._wk244c_make_pack (idle pose).
## Preloaded by the UI (no class_name). Returns null when the kit-3 pack is off (Tuning.wk244c_pack_on()), the team is unknown or the
## art has no mask: the caller then sets material = null (unpainted, byte-identical to the switch-off look).
##   idle sprite  -> assets/characters/masks/bouncer_<art>_idle_pack.png + pack_median.json, D = PlayerIdentity ball_frac x width
##   portrait     -> assets/ui/portraits/masks/portrait_<name>_pack.png + portrait_pack.json {pack_median, ball_frac} (the court-matched D)

const SHADER_PATH := "res://assets/shaders/team_pack.gdshader"
const SPRITE_MASK := "res://assets/characters/masks/bouncer_%s_idle_pack.png"
const SPRITE_MEDIAN := "res://assets/characters/masks/pack_median.json"
const PORTRAIT_MASK := "res://assets/ui/portraits/masks/portrait_%s_pack.png"
const PORTRAIT_DATA := "res://assets/ui/portraits/masks/portrait_pack.json"

static var _sprite_median: Dictionary = {}
static var _portrait_data: Dictionary = {}

## The team_pack material for `tex` (an idle sprite bouncer_<art>_idle.png or a portrait portrait_<name>.png) of goat `skin` on team
## `team` (0 RED / 1 BLUE), or null (pack off / no team / no mask / other art).
static func for_texture(skin: String, team: int, tex: Texture2D) -> ShaderMaterial:
	if tex == null or team < 0 or team > 1 or not Tuning.wk244c_pack_on():
		return null
	var p: String = tex.resource_path
	if p.contains("/portraits/"):
		return _portrait(skin, team, tex)
	if p.ends_with("_idle.png"):
		return _idle(skin, team, tex)
	return null

static func _idle(skin: String, team: int, tex: Texture2D) -> ShaderMaterial:
	var art: String = PlayerIdentity.art_skin(skin)
	var mp: String = SPRITE_MASK % art
	if not ResourceLoader.exists(mp):
		return null
	if _sprite_median.is_empty():
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(SPRITE_MEDIAN))
		if js is Dictionary:
			_sprite_median = js
	var med: float = float(_sprite_median.get("%s_idle" % art, 0.5))
	var fr: Dictionary = PlayerIdentity.framing_for(skin)
	var d_tex: float = float(fr["ball_frac"]) * float(tex.get_width())
	return _make(load(mp), med, team, d_tex)

static func _portrait(skin: String, team: int, tex: Texture2D) -> ShaderMaterial:
	var nm: String = PlayerIdentity.name_for_skin(skin).to_lower()
	var mp: String = PORTRAIT_MASK % nm
	if not ResourceLoader.exists(mp):
		return null
	if _portrait_data.is_empty():
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(PORTRAIT_DATA))
		if js is Dictionary:
			_portrait_data = js
	var row: Dictionary = _portrait_data.get(nm, {})
	var med: float = float(row.get("pack_median", 0.5))
	var d_tex: float = float(row.get("ball_frac", 0.65)) * float(tex.get_width())
	return _make(load(mp), med, team, d_tex)

static func _make(mask: Texture2D, med: float, team: int, d_tex: float) -> ShaderMaterial:
	var red: bool = team == 0
	var m := ShaderMaterial.new()
	m.shader = load(SHADER_PATH)
	m.set_shader_parameter("kind", Tuning.wk244_pack_red_kind if red else Tuning.wk244_pack_blue_kind)
	m.set_shader_parameter("paint_a", Tuning.wk244_pack_red_a if red else Tuning.wk244_pack_blue_a)
	m.set_shader_parameter("paint_b", Tuning.wk244_pack_red_b if red else Tuning.wk244_pack_blue_b)
	m.set_shader_parameter("angle_deg", Tuning.wk244_pack_angle_deg)
	m.set_shader_parameter("shade_gain", Tuning.wk244_pack_shade_gain)
	m.set_shader_parameter("line_v", Tuning.wk244_pack_line_v)
	m.set_shader_parameter("gloss_mix", Tuning.wk244_pack_gloss_mix)
	m.set_shader_parameter("pack_mask", mask)
	m.set_shader_parameter("pack_median_l", med)
	m.set_shader_parameter("band_a_px", Tuning.wk244_pack_band_a_d * d_tex)
	m.set_shader_parameter("band_b_px", Tuning.wk244_pack_band_b_d * d_tex)
	return m
