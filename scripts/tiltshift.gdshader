shader_type canvas_item;
// Tilt-shift toy look: the top and bottom of the screen get a soft blur so the town
// reads like a little diorama on a table. Single pass with a small disc of taps, cheap
// enough for the Compatibility renderer. A touch of extra saturation keeps it toy-bright.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float band = 0.32;       // sharp band half-height around the focus line
uniform float focus_y = 0.56;    // focus line (0 = top, 1 = bottom); the cat sits a bit low
uniform float max_radius = 3.5;  // blur radius in pixels at the screen edges
uniform float saturation = 1.08;

void fragment() {
	float d = abs(SCREEN_UV.y - focus_y);
	float amt = smoothstep(band * 0.55, band + 0.22, d);
	vec2 px = SCREEN_PIXEL_SIZE * max_radius * amt;
	vec3 col = texture(screen_tex, SCREEN_UV).rgb * 2.0;
	float w = 2.0;
	if (amt > 0.01) {
		for (int i = 0; i < 8; i++) {
			float a = float(i) * 0.785398;
			vec2 o = vec2(cos(a), sin(a));
			col += texture(screen_tex, SCREEN_UV + o * px).rgb;
			col += texture(screen_tex, SCREEN_UV + o * px * 2.0).rgb * 0.6;
			w += 1.6;
		}
	}
	col /= w;
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(vec3(l), col, saturation), 1.0);
}
