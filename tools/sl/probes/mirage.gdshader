// SL prototype (TRICKS_PLAN.md P11): the mirage's layer. world/headlights.gdshader, so that the
// car's headlights light the mirage as they light the road, plus the shimmer: past the junction,
// bands of rows waver in alpha and brightness, and the mirage fades out over its last tiles.

shader_type canvas_item;

uniform vec2 origin;
uniform vec2 along;
uniform vec2 across;
uniform float reach;
uniform float half_width;
uniform float spread;
uniform float dim_from;
uniform float edge;
uniform vec3 gain;
// The junction's centre in canvas pixels; the mirage's heading as a row that turns a canvas offset
// into tiles along it; its length in tiles; and the shimmer's strength.
uniform vec2 junction;
uniform vec2 mirage_along;
uniform float mirage_length;
uniform float shimmer = 0.35;

varying vec2 canvas;

void vertex() {
	canvas = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 offset = canvas - origin;
	float ahead = dot(along, offset);
	float aside = abs(dot(across, offset));
	float width = half_width + spread * max(ahead, 0.0);
	float lit = step(0.0, ahead) * (1.0 - smoothstep(dim_from * reach, reach, ahead));
	lit *= 1.0 - smoothstep(edge * width, width, aside);
	COLOR.rgb *= 1.0 + gain * lit;
	float beyond = dot(mirage_along, canvas - junction);
	float past = smoothstep(0.5, 1.5, beyond);
	float wave = 0.5 + 0.5 * sin(canvas.y * 0.35 + TIME * 5.0);
	COLOR.a *= 1.0 - shimmer * past * wave;
	COLOR.rgb *= 1.0 + 0.25 * shimmer * past * (1.0 - wave);
	COLOR.a *= 1.0 - smoothstep(mirage_length - 2.0, mirage_length, beyond);
}
