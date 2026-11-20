shader_type canvas_item;
// WK-66a sports net MESH (docs/briefs/sports_nets_2026-11-15.md section 8). Draws the shared seamless rope
// tile (assets/world/sports/net_mesh.png, mipmapped, repeat) over ONE padded quad and moves it:
//   * ripple (Dropshot net / goal near-miss): horizontal sine displacement travelling vertically out from
//     the contact y, pinned at the posts (pin_x) and at the tape/hem, decaying to 0 over ripple_time.
//   * bulge (goal score): Gaussian push along bulge_dir (toward the back post); the CPU feeds the current
//     damped-spring amplitude in bulge.z.
// The fragment offsets the sample position by the inverse displacement (q = p - D(p)) and masks to the frame
// interior, so cords move but the solid frame (separate sprites) stays rigid. Holes get a flat veil
// (veil.a; Dropshot white 0.10, goal team 0.18, front veil 0). Cords are modulated by the node colour.
// clip_y: nothing is drawn below this WORLD y (DOME: never draw net art under the floor line).
// WK-198b Dropshot CURTAIN (opt-in, goals keep the defaults):
//   grid_mode 1: the diamond tile is sampled at 45 deg (x2 scale), so its cords run horizontal + vertical:
//                a square volleyball-net grid of cell_wpx with a knot bead on every crossing.
//   drape.x > 0: the mask is a hanging curtain instead of the interior rect. Half-width at depth v (0 = tape,
//                1 = hem) = mix(drape.x, drape.y, v) * (1 - drape.z * sin(pi v)); the grid is squeezed with it, so
//                the vertical cords bow inward like a soft net and the outermost cords ARE the curtain edges
//                (tile_origin.x sits on the left edge cord; drape.w = edge pad = half a cord). drape_sag: the
//                horizontal cords droop between the edge cords (a parabola), the soft-rope cue a rigid truss never has.
// WK-198c Dropshot polish (opt-in, defaults = off, goals never set them):
//   drape_sag_hem > 0: the droop eases to 0 over the bottom drape_sag_hem of the curtain height, so the weighted hem
//                pulls the last horizontal cord straight (the last row of cells has one height across the width).
//   cord_lift > 0: mid-tone lift of the LIGHT cord pixels only (screen-style, keyed on luminance, so the chocolate
//                outlines and the hole veil are untouched): c = 1 - (1 - c) * (1 - cord_lift).

uniform sampler2D mesh_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 interior = vec4(-28.0, -240.0, 56.0, 480.0);   // local x, y, w, h of the frame interior
uniform vec2 tile_origin = vec2(0.0, 0.0);                  // local point where a tile corner sits
uniform float tile_wpx = 128.0;                             // world px per 256 px tile (32 wpx cell)
uniform vec4 veil = vec4(1.0, 1.0, 1.0, 0.10);              // hole fill (straight alpha)
uniform float clip_y = 1.0e9;
uniform float pin_x = 1.0;                                  // 1 = ripple pinned at the left/right edges
uniform vec4 ripples[4];                                    // (contact y local, age s, signed amp px, 0)
uniform float ripple_time = 0.35;
uniform float ripple_travel = 900.0;                        // wpx/s the wave front runs along the net
uniform float ripple_wavelength = 90.0;
uniform float ripple_falloff = 260.0;                       // wpx e-fold of the wave away from the contact
uniform vec4 bulge = vec4(0.0, 0.0, 0.0, 45.0);             // (centre x, centre y, signed amp px, sigma)
uniform vec2 bulge_dir = vec2(-1.0, 0.0);
uniform int grid_mode = 0;                                  // WK-198b
uniform float cell_wpx = 24.0;                              // WK-198b: square cell (grid_mode 1)
uniform vec4 drape = vec4(0.0, 0.0, 0.0, 0.0);              // WK-198b: (half_top, half_bottom, waist, edge pad)
uniform float drape_sag = 0.0;                              // WK-198b: horizontal cords droop this many wpx mid-span
uniform float drape_sag_hem = 0.0;                          // WK-198c: droop fades out over this bottom fraction (0 = off)
uniform float cord_lift = 0.0;                              // WK-198c: light-cord mid-tone lift (0 = off)

varying vec2 v_lp;
varying float v_wy;
varying vec4 v_col;

void vertex() {
	v_lp = VERTEX;
	v_wy = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
	v_col = COLOR;
}

vec2 displacement(vec2 p) {
	float dx = 0.0;
	for (int i = 0; i < 4; i++) {
		vec4 r = ripples[i];
		float life = clamp(1.0 - r.y / max(ripple_time, 0.001), 0.0, 1.0);
		float d = abs(p.y - r.x);
		float front = ripple_travel * r.y;
		float behind = 1.0 - smoothstep(front, front + ripple_wavelength * 0.5, d);
		float atten = exp(-d / max(ripple_falloff, 1.0));
		dx += r.z * life * life * behind * atten * cos(6.2831853 * (d - front) / max(ripple_wavelength, 1.0));
	}
	vec2 uv01 = clamp((p - interior.xy) / max(interior.zw, vec2(1.0)), vec2(0.0), vec2(1.0));
	float pin = mix(1.0, sin(3.1415927 * uv01.x), pin_x);
	float pinv = smoothstep(0.0, 0.05, uv01.y) * (1.0 - smoothstep(0.95, 1.0, uv01.y));
	vec2 D = vec2(dx * pin * pinv, 0.0);
	vec2 g = p - bulge.xy;
	D += bulge_dir * bulge.z * exp(-dot(g, g) / (2.0 * bulge.w * bulge.w));
	return D;
}

void fragment() {
	vec2 q = v_lp - displacement(v_lp);
	vec2 lo = interior.xy;
	vec2 hi = interior.xy + interior.zw;
	float aa = max(fwidth(v_lp.x), 0.5);
	float my = smoothstep(lo.y - aa, lo.y + aa, q.y) * (1.0 - smoothstep(hi.y - aa, hi.y + aa, q.y));
	float m;
	vec2 sp = q;
	if (drape.x > 0.0) {
		// WK-198b curtain: squeeze the grid toward the centre line with the hanging shape
		float v = clamp((q.y - lo.y) / max(interior.w, 1.0), 0.0, 1.0);
		float hw = max(mix(drape.x, drape.y, v) * (1.0 - drape.z * sin(3.1415927 * v)), 1.0);
		float cx = lo.x + interior.z * 0.5;
		float gx = (q.x - cx) * drape.x / hw;
		float u = clamp(gx / drape.x, -1.0, 1.0);
		float sag_k = 1.0;
		if (drape_sag_hem > 0.0) {
			sag_k = 1.0 - smoothstep(1.0 - drape_sag_hem, 1.0, v);   // WK-198c
		}
		sp = vec2(cx + gx, q.y - drape_sag * sag_k * (1.0 - u * u));
		float ga = aa * drape.x / hw;
		m = (1.0 - smoothstep(drape.x + drape.w - ga, drape.x + drape.w + ga, abs(gx))) * my;
	} else {
		m = smoothstep(lo.x - aa, lo.x + aa, q.x) * (1.0 - smoothstep(hi.x - aa, hi.x + aa, q.x)) * my;
	}
	vec2 d = sp - tile_origin;
	vec2 uv = d / tile_wpx;
	if (grid_mode == 1) {
		uv = vec2(d.x + d.y, d.y - d.x) / (4.0 * cell_wpx);   // WK-198b: diamond tile at 45 deg = square grid
	}
	vec4 t = texture(mesh_tex, uv);
	float ca = t.a * v_col.a;
	vec3 crgb = t.rgb * v_col.rgb;
	if (cord_lift > 0.0) {   // WK-198c: lift the light rope tones toward white; dark outlines (lum < 0.4) untouched
		float lum = dot(crgb, vec3(0.299, 0.587, 0.114));
		crgb = mix(crgb, vec3(1.0) - (vec3(1.0) - crgb) * (1.0 - cord_lift), smoothstep(0.4, 0.75, lum));
	}
	float va = veil.a * v_col.a;
	float a = ca + va * (1.0 - ca);
	vec3 rgb = (crgb * ca + veil.rgb * va * (1.0 - ca)) / max(a, 0.0001);
	float clip = step(v_wy, clip_y);
	COLOR = vec4(rgb, a * m * clip);
}
