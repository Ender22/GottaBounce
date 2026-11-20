shader_type canvas_item;
// WK-227 crusher HAZARD LANE (replaces the flat translucent red rect + 6 px rail line of Crusher._draw).
// Drawn on ONE quad (a Polygon2D child of the Crusher, under the head sprites) in LANE-LOCAL world px:
//   x = ALONG the slam axis (0 = crusher centre, - = head1 side, + = head2 / anvil side)
//   y = ACROSS the slam axis (0 = lane centre line, +-half_w = lane edges)
// Two layers:
//   SHAFT  (always, `shaft_alpha`): a faint recessed piston slot - a soft inner shadow + two glossy steel
//          guide rails on the lane edges with rivets. Structure, not a warning; it never competes with play.
//   DANGER (`danger_alpha`, Crusher drives it with the SAME 0.10 + 0.28 * tele windup ramp as the old rect):
//          a hot red->orange heat glow that brightens toward the crush point with a rolling heat shimmer,
//          bold hazard-yellow chevrons with chocolate outlines marching INTO the crush point (`scroll`,
//          speeds up with tele), and the rails turning into yellow/black hazard tape.
// Everything is anti-aliased from fwidth; colours are the Glossy Toybox hazard palette (crusher.png band).

uniform float x_min = -280.0;        // lane start (head1 open inner face), local px
uniform float x_max = 280.0;         // lane end (head2 open inner face, or the anvil face)
uniform float crush_x = 0.0;         // where the chevrons converge (0 = centre, x_max for an anvil)
uniform float half_w = 85.0;         // half lane width (head_w / 2)
uniform float shaft_alpha = 0.55;
uniform float danger_alpha = 0.0;    // 0 while idle; 0.10..0.38 over the windup (the readable ramp)
uniform float tele = 0.0;            // 0..1 windup intensity (drives colour heat + tape blend)
uniform float chevron_gain = 2.2;    // chevron opacity relative to danger_alpha (same timing, more punch)
uniform float glow_gain = 1.6;       // glow opacity relative to danger_alpha (WK-227 AD fix 1; clamped 0.75)
uniform float chevron_period = 0.9;  // chevron spacing as a fraction of half_w
uniform float chevron_slope = 0.65;  // arm sweep-back (along px per across px)
uniform float scroll = 0.0;          // chevron march, in periods (+ = toward the crush point)
uniform float shimmer = 0.0;         // heat-shimmer phase (radians)
uniform float rail_w = 9.0;          // guide-rail width, px

uniform vec3 glow_red : source_color = vec3(1.0, 0.22, 0.18);
uniform vec3 glow_hot : source_color = vec3(1.0, 0.55, 0.16);
uniform vec3 chev_col : source_color = vec3(1.0, 0.80, 0.18);
uniform vec3 chev_hi : source_color = vec3(1.0, 0.95, 0.62);
uniform vec3 outline_col : source_color = vec3(0.231, 0.141, 0.106);   // #3B241B toybox chocolate
uniform vec3 steel_dark : source_color = vec3(0.17, 0.18, 0.22);
uniform vec3 steel_lite : source_color = vec3(0.74, 0.77, 0.84);
uniform vec3 slot_col : source_color = vec3(0.05, 0.06, 0.08);

varying vec2 v_lp;

void vertex() {
	v_lp = VERTEX;
}

// "over" composite of a premultiplied-free layer onto (col, a)
vec4 over(vec4 dst, vec3 c, float a) {
	float oa = a + dst.a * (1.0 - a);
	vec3 oc = (c * a + dst.rgb * dst.a * (1.0 - a)) / max(oa, 1e-4);
	return vec4(oc, oa);
}

void fragment() {
	vec2 p = v_lp;
	float aa = max(fwidth(p.x), 0.6);
	float ay = abs(p.y);
	// lane mask (soft 1-2 px edges; the rails carry the visible border)
	float lane = (1.0 - smoothstep(half_w - aa, half_w + aa, ay))
		* smoothstep(x_min - aa, x_min + aa, p.x) * (1.0 - smoothstep(x_max - aa, x_max + aa, p.x));
	vec4 o = vec4(0.0);

	// ---------------- SHAFT: recessed slot (inner shadow toward the rails) ----------------
	float edge_d = half_w - ay;                                   // px in from the lane edge
	float inner_shadow = 1.0 - smoothstep(0.0, half_w * 0.55, edge_d);
	o = over(o, slot_col, (0.14 + 0.36 * inner_shadow) * shaft_alpha);

	// ---------------- DANGER: heat glow + shimmer ----------------
	float da = clamp(danger_alpha, 0.0, 1.0);
	if (da > 0.0) {
		float lane_len = max(x_max - x_min, 1.0);
		float near = 1.0 - clamp(abs(p.x - crush_x) / (lane_len * 0.6), 0.0, 1.0);   // 1 at the crush point
		float wave = sin(p.y * 0.045 + p.x * 0.018 - shimmer) * 0.5 + 0.5;
		float wave2 = sin(p.x * 0.031 - p.y * 0.022 + shimmer * 1.37) * 0.5 + 0.5;
		float heat = clamp(near * 0.75 + wave * wave2 * 0.35, 0.0, 1.0);
		vec3 g = mix(glow_red, glow_hot, heat * (0.45 + 0.55 * tele));
		// feather the glow toward the edges so the lane is a glow, not a slab
		float feather = mix(0.55, 1.0, smoothstep(0.0, half_w * 0.45, edge_d));
		o = over(o, g, clamp(da * glow_gain * feather * (0.85 + 0.3 * near), 0.0, 0.75));

		// ---------------- chevrons marching into the crush point ----------------
		float s = abs(p.x - crush_x);                              // along-distance from the crush point
		float per = max(half_w * chevron_period, 8.0);
		float q = s - chevron_slope * ay;                          // tip nearest the crush point
		float ph = fract(q / per + scroll) * per;                  // px into this period
		float thick = per * 0.42;
		float k = sqrt(1.0 + chevron_slope * chevron_slope);       // along-px per perpendicular px
		float oaa = aa * k;
		float body = smoothstep(0.0, oaa, ph) * (1.0 - smoothstep(thick - oaa, thick, ph));
		float ol = 6.0 * k;                                        // ~6 px chocolate outline
		float dout = (ph > thick) ? min(ph - thick, per - ph) : 0.0;   // along-px outside the band (either side)
		float outl = 1.0 - smoothstep(ol - oaa, ol, dout);
		// keep chevrons inside the rails and clear of the convergence point (no mush where they meet)
		float keep = (1.0 - smoothstep(half_w - rail_w - 6.0, half_w - rail_w, ay))
			* smoothstep(per * 0.15, per * 0.55, q);   // fade each chevron as a whole shape (q, not s: no arm slivers)
		float ca = clamp(da * chevron_gain, 0.0, 0.9) * keep;
		// glossy toy shading: a brighter band on the leading third of each chevron
		float gloss = 1.0 - smoothstep(thick * 0.18, thick * 0.55, ph);
		vec3 cc = mix(chev_col, chev_hi, gloss * 0.7);
		o = over(o, outline_col, ca * outl * 1.0);
		o = over(o, cc, ca * body);
		// the IMPACT line: a hot core where the faces meet (soft falloff, brightens with the windup)
		float core_w = per * 0.12;
		float core = exp(-(s * s) / (2.0 * core_w * core_w)) * (1.0 - smoothstep(half_w - rail_w - 4.0, half_w - rail_w, ay));
		o = over(o, mix(glow_hot, chev_hi, 0.85 * tele), clamp(da * chevron_gain, 0.0, 0.9) * core * (0.55 + 0.45 * tele));
	}

	// ---------------- SHAFT: glossy guide rails on both lane edges, rivets ----------------
	float rd = ay - (half_w - rail_w);                             // 0..rail_w across the rail
	float rail = smoothstep(-aa, aa, rd) * (1.0 - smoothstep(rail_w - aa, rail_w + aa, rd));
	if (rail > 0.0) {
		float u = clamp(rd / rail_w, 0.0, 1.0);                    // 0 inner .. 1 outer
		float cyl = 1.0 - pow(abs(u - 0.38) / 0.62, 2.0);          // cylinder highlight, off-centre (toy gloss)
		vec3 steel = mix(steel_dark, steel_lite, clamp(cyl, 0.0, 1.0));
		// hazard tape: 45-degree yellow/black bands blend in with the windup
		float d45 = (p.x + ay) * 0.7071;
		float sv = sin(6.2831853 * (d45 / 32.0 + scroll * 0.5));
		float sb = smoothstep(-0.15, 0.15, sv);
		vec3 tape = mix(outline_col, chev_col, sb) * mix(0.8, 1.15, clamp(cyl, 0.0, 1.0));
		vec3 rc = mix(steel, tape, clamp(tele * 1.4, 0.0, 1.0) * step(0.0001, da));
		// rivets every 64 px along the rail
		float rx = mod(p.x - x_min + 32.0, 64.0) - 32.0;
		float rv = length(vec2(rx, (u - 0.5) * rail_w));
		float rivet = 1.0 - smoothstep(rail_w * 0.30 - aa, rail_w * 0.30 + aa, rv);
		rc = mix(rc, mix(steel_lite, vec3(1.0), 0.5), rivet * 0.8);
		// chocolate toybox keyline on both rail edges
		float key = 1.0 - smoothstep(4.0 - aa * 0.5, 4.0 + aa * 0.5, min(rd, rail_w - rd));
		rc = mix(rc, outline_col, key * 0.9);
		float ra = mix(shaft_alpha, max(shaft_alpha, min(0.95, da * chevron_gain + 0.25)), clamp(tele, 0.0, 1.0));
		o = over(o, rc, ra * rail);
	}

	COLOR = vec4(o.rgb, o.a * lane);
}
