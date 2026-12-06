shader_type canvas_item;
// WK-244c TEAM RIM (spec docs/specs/wk244_sports_all_goats_2026-11-21.md §3.1; ux annex Fix 8; WK-241g G-06).
// Drawn by a node BEHIND the goat (world: a Sprite2D child of the body sprite with show_behind_parent; UI: a TextureRect
// child of the lobby bust) that shows the same texture in a quad grown past the trimmed PNG. Outside the silhouette it paints,
// from the body outwards:  team colour band (+ home-side crescent) | chocolate keyline. The baked chocolate outline of the art
// sits between the band and the body colour, so the order on screen is  backdrop | keyline | TEAM | baked outline | body.
// Widths are in CANVAS px (the 1920x1080 design space), so the ring is screen-constant at every camera zoom and scales with
// the window like the rest of the canvas. The crescent is world / screen fixed: the dilation radius depends on the screen
// direction from the body to the pixel (RED home = left, BLUE home = right), never on the sprite's flip or tumble.
// Flat and opaque: no glow, no pulse (those mean powerup / damage in this game).

uniform vec4 team_color : source_color = vec4(1.0, 0.294, 0.416, 1.0);
uniform vec4 keyline_color : source_color = vec4(0.231, 0.141, 0.106, 1.0);
uniform float rim_px = 3.5;          // team band, canvas px
uniform float keyline_px = 1.5;      // chocolate keyline, canvas px
uniform float home_px = 4.0;         // extra band at the home-side extreme (G-06: floored at rim_px below)
uniform float home_spread_deg = 70.0; // raised-cosine taper to 0 at +- this off the home axis
uniform float home_sign = -1.0;      // -1 = home on the LEFT (RED), +1 = RIGHT (BLUE)
uniform float alpha_cut = 0.5;       // silhouette threshold
uniform int dirs = 24;               // rays per pixel
uniform float march_px = 1.0;        // ray march step in framebuffer px (the alpha crossing is interpolated, so > 1 stays sub-px on smooth edges)
uniform vec4 uv_xform = vec4(1.0, 1.0, 0.0, 0.0);   // texture uv = UV * xy + zw (UI: the grown rect -> the drawn texture)
uniform vec2 center_uv = vec2(0.5);  // body centre in texture uv (the suit-up stroke's pivot)
uniform float reveal = 1.0;          // 0..1 suit-up stroke: visible within reveal * 180 deg of the home axis
// WK-244c kit 3 AD fix F1: the baked charge flame is not silhouette (a team-keylined flame reads as a powerup comet, spec §3.1).
// Player binds the per-goat flame mask (assets/characters/masks/bouncer_<skin>_charge_flame.png, tools/art_flame_masks.py) on the
// charge texture swap only and clears use_flame on idle / squash. The flame still draws: it is body-sprite px above this node.
uniform sampler2D flame_mask : hint_default_black, filter_linear;
uniform bool use_flame = false;

varying vec2 v_pos;
varying vec4 v_mod;

void vertex() {
	v_pos = (CANVAS_MATRIX * MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	v_mod = COLOR;
}

float sil(sampler2D tex, vec2 t) {
	if (t.x < 0.0 || t.y < 0.0 || t.x > 1.0 || t.y > 1.0) {
		return 0.0;
	}
	float a = texture(tex, t).a;
	if (use_flame) {
		a *= 1.0 - texture(flame_mask, t).r;
	}
	return a;
}

void fragment() {
	vec2 tuv = UV * uv_xform.xy + uv_xform.zw;
	// Jacobians (computed before any discard): texture uv and canvas px per framebuffer px.
	mat2 A = mat2(dFdx(tuv), dFdy(tuv));
	vec2 dpx = dFdx(v_pos);
	mat2 B = mat2(dpx, dFdy(v_pos));
	mat2 J = A * inverse(B);                 // d(texture uv) / d(canvas px): handles scale, flip and rotation
	float aa = max(length(dpx), 0.05);       // canvas px per framebuffer px (the AA width)
	float stp = aa * max(march_px, 0.25);    // march step
	float a0 = sil(TEXTURE, tuv);
	if (a0 >= alpha_cut) {
		discard;                             // the body: the goat sprite draws it
	}
	float hp = max(home_px, rim_px);         // G-06: the crescent can never be tuned below 2x the uniform band
	float spread = radians(max(home_spread_deg, 1.0));
	vec2 home = vec2(home_sign, 0.0);
	float best = 1e6;                        // min over rays of (distance to silhouette - band radius on that ray)
	int n_dirs = clamp(dirs, 4, 64);
	for (int k = 0; k < n_dirs; k++) {
		float ang = 6.2831853 * (float(k) + 0.5) / float(n_dirs);
		vec2 u = vec2(cos(ang), sin(ang));   // canvas direction from this pixel toward the body
		float off = acos(clamp(dot(-u, home), -1.0, 1.0));   // body -> pixel direction vs the home axis
		float tw = clamp(off / spread, 0.0, 1.0);
		float R = rim_px + hp * 0.5 * (1.0 + cos(3.14159265 * tw));
		float lim = min(R + keyline_px + stp, best + R);   // past best + R this ray can't beat the best
		vec2 du = J * u;
		int n = min(int(ceil(lim / stp)), 48);
		float prev_a = a0;
		float prev_t = 0.0;
		for (int i = 1; i <= n; i++) {
			float t = float(i) * stp;
			float a = sil(TEXTURE, tuv + du * t);
			if (a >= alpha_cut) {
				float f = clamp((alpha_cut - prev_a) / max(a - prev_a, 0.0001), 0.0, 1.0);
				best = min(best, prev_t + f * stp - R);
				break;
			}
			prev_a = a;
			prev_t = t;
		}
		if (best < -stp) {
			break;                           // deep inside the band: nothing can change the colour
		}
	}
	float cov = clamp(0.5 - (best - keyline_px) / aa, 0.0, 1.0);
	if (cov <= 0.0) {
		discard;
	}
	float in_team = clamp(0.5 - best / aa, 0.0, 1.0);
	if (reveal < 0.999) {
		vec2 d = inverse(J) * (tuv - center_uv);   // canvas offset from the body centre
		float ang_h = acos(clamp(dot(normalize(d + vec2(0.00001, 0.0)), home), -1.0, 1.0));
		if (ang_h > reveal * 3.14159265) {
			discard;
		}
	}
	vec3 col = mix(keyline_color.rgb, team_color.rgb, in_team);
	COLOR = vec4(col * v_mod.rgb, cov * v_mod.a);
}
