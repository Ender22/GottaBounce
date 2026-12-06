shader_type canvas_item;
// WK-244d TEAM MARK (art brief docs/briefs/wk244d_team_mark_2026-12-06.md §3.4 / §4.3) on PlayerPip/TeamMark. The mark inherits the
// pip's modulate (vertex COLOR carries it, as in team_pack.gdshader), so it could never sit above the tag's alpha; this lifts its
// alpha to min(1, pip alpha x alpha_lift): 0.85 on a settled 0.70 tag, 1.0 from 0.82 up, 0 when the tag is hidden.
uniform float alpha_lift = 1.2142857;   // Tuning.wk244d_mark_alpha_floor / Tuning.pip_idle_alpha (set by PlayerPip.set_team)
varying vec4 v_mod;
void vertex() { v_mod = COLOR; }
void fragment() { vec4 t = texture(TEXTURE, UV); COLOR = vec4(t.rgb * v_mod.rgb, t.a * min(1.0, v_mod.a * alpha_lift)); }
