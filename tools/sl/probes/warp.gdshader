// SL prototype (TRICKS_PLAN.md P10): the warp. A rect over a band of a straight's rows redraws the
// screen under it with each row shifted sideways by a bend and a bend back, sin² of the row's place
// in the band, and only near the road: the shift fades out across `fade` beyond `window`.

shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest;
// The road's centreline where it enters the band (bottom) and leaves it (top), in the rect's UV.
uniform vec2 entry_uv;
uniform vec2 exit_uv;
// The shift at the band's middle row, the window's half width and its fade, in the rect's UV.x.
uniform float shift;
uniform float window;
uniform float fade;
// The rect's size on screen, in SCREEN_UV: turns a shift in the rect's UV into one on screen.
uniform vec2 rect_screen;
// A debug tint over the rect, to see where it draws.
uniform vec4 tint = vec4(0.0);

void fragment() {
	float bump = sin(PI * UV.y);
	bump *= bump;
	float along = (UV.y - exit_uv.y) / (entry_uv.y - exit_uv.y);
	float centre = mix(exit_uv.x, entry_uv.x, along);
	float near = 1.0 - smoothstep(window, window + fade, abs(UV.x - centre));
	float moved = shift * bump * near * rect_screen.x;
	// Within two shifts of the screen's side that the row samples towards, the shift tapers to 0, so
	// no row reads past the screen's edge, which repeats the edge's column as streaks.
	float side = moved > 0.0 ? SCREEN_UV.x : 1.0 - SCREEN_UV.x;
	moved *= smoothstep(0.0, 2.0 * abs(moved) + 1e-6, side);
	vec2 from = SCREEN_UV - vec2(moved, 0.0);
	COLOR = mix(texture(screen, from), vec4(tint.rgb, 1.0), tint.a * near);
}
