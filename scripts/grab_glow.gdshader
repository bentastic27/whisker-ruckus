shader_type spatial;
// Accent outline for things the cat can grab or poke: same inverted-hull trick as
// outline.gdshader, but in one shared bright colour that gently pulses, so little
// ones learn "glowing edge = I can pick that up".
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled, fog_disabled;

uniform vec4 glow : source_color = vec4(1.0, 0.97, 0.85, 1.0);
uniform float width = 0.03;

void vertex() {
	vec3 dir = length(VERTEX) > 0.0001 ? normalize(VERTEX) : NORMAL;
	float pulse = 0.75 + 0.25 * sin(TIME * 3.0);
	VERTEX += normalize(mix(dir, NORMAL, 0.35)) * width * pulse;
}

void fragment() {
	float pulse = 0.85 + 0.15 * sin(TIME * 3.0);
	ALBEDO = glow.rgb * pulse;
}
