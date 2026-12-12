shader_type spatial;
// Inverted-hull ink outline: draws the back faces of a slightly grown copy in flat dark ink.
// Every mesh built by build.gd is centred on its origin, so growing along the
// direction from the centre keeps hard-edged boxes closed at the corners.
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled, fog_disabled;

uniform vec4 ink : source_color = vec4(0.11, 0.07, 0.14, 1.0);
uniform float width = 0.025;

void vertex() {
	vec3 dir = length(VERTEX) > 0.0001 ? normalize(VERTEX) : NORMAL;
	// Blend with the normal so long, thin pieces keep an even line.
	VERTEX += normalize(mix(dir, NORMAL, 0.35)) * width;
}

void fragment() {
	ALBEDO = ink.rgb;
}
