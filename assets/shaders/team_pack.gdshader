shader_type canvas_item;
// WK-244c round 3 TEAM JETPACK (art brief docs/briefs/wk244c_team_jetpack_2026-11-22.md §4.2). On the goat BODY sprite (and the same
// material instance on its damage overlay). Inside the per-pose pack mask the baked orange / chrome jetpack is repainted in the team's
// paint, keeping the art's construction lines (dark px pass through), its form shading (luma vs the pack median) and its hottest gloss.
// Pattern in TEXTURE px, so it is paint on the object: it rides the facing flip, squash and tumble (body-fixed, unlike the rim crescent).
// Flat paint: no glow, no pulse.

uniform sampler2D pack_mask : filter_nearest;
uniform int kind = 0;                       // 0 solid, 1 stripes, 2 chequer
uniform vec4 paint_a : source_color = vec4(0.122, 0.310, 0.659, 1.0);
uniform vec4 paint_b : source_color = vec4(1.0, 0.945, 0.863, 1.0);
uniform float band_a_px = 10.0;             // texture px (stripes: band a; chequer: cell)
uniform float band_b_px = 14.0;             // texture px (stripes: band b)
uniform float angle_deg = 45.0;
uniform float shade_gain = 0.45;
uniform float shade_lo = -0.18;
uniform float shade_hi = 0.22;
uniform float line_v = 0.30;
uniform float gloss_l = 0.93;
uniform float gloss_mix = 0.45;
uniform float pack_median_l = 0.5;
// Damage overlay copy of this material (Player._wk244c_pack_ovl): the overlay sprite is modulated by the crimson dmg_tint at the Lv1 /
// Lv2 alpha and alpha-blended over the body. Plain multiply (painted x crimson) turns a cobalt pack near-black; on the painted pack the
// overlay instead outputs the team paint lerped dmg_pack_mix toward the tint (final pull = overlay alpha x dmg_pack_mix). Outside the
// painted pack (body, line art) it stays texture x modulate, exactly as without the pack.
uniform bool damage_overlay = false;
uniform float dmg_pack_mix = 0.45;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;                          // vertex colour x modulate x self_modulate (hit flash, blink, Star, Black Hole)
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = UV / TEXTURE_PIXEL_SIZE;       // texture px
	float a = radians(angle_deg);
	float u = dot(p, vec2(cos(a), sin(a)));
	float fw = max(fwidth(u), 0.0001);      // computed before any branch (derivatives)
	float m = texture(pack_mask, UV).r;
	bool painted = m >= 0.5 && max(c.r, max(c.g, c.b)) >= line_v;
	if (painted) {
		float l = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
		float shade = clamp((l - pack_median_l) * shade_gain, shade_lo, shade_hi);
		vec3 base = paint_a.rgb;
		if (kind == 1) {
			float period = band_a_px + band_b_px;
			float t = mod(u, period);
			// anti-aliased band edges: a -> b at band_a, b -> a at the period end
			float into_b = smoothstep(band_a_px - fw, band_a_px + fw, t) * (1.0 - smoothstep(period - fw, period + fw, t));
			float wrap = 1.0 - smoothstep(-fw, fw, t);   // t near 0 from the previous period's b band
			base = mix(paint_a.rgb, paint_b.rgb, clamp(into_b + wrap, 0.0, 1.0));
		} else if (kind == 2) {
			vec2 cell = floor(p / max(band_a_px, 1.0));
			base = mod(cell.x + cell.y, 2.0) < 1.0 ? paint_a.rgb : paint_b.rgb;
		}
		vec3 col = base * (1.0 + shade) + max(shade, 0.0) * 0.25;
		if (l > gloss_l) {
			col = mix(col, vec3(1.0), gloss_mix);
		}
		c.rgb = clamp(col, 0.0, 1.0);
	}
	if (damage_overlay && painted) {
		COLOR = vec4(mix(c.rgb, v_mod.rgb, dmg_pack_mix), c.a * v_mod.a);
	} else {
		COLOR = c * v_mod;                  // fragment COLOR already holds the texture: rebuild it from the painted c
	}
}
