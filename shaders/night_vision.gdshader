shader_type canvas_item;
// Camcorder view: green night vision, grain and a dark vignette.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform vec3 tint = vec3(0.35, 1.0, 0.7);
uniform float grain_amount : hint_range(0.0, 0.5) = 0.14;
// Radius of the lit circle in UV space. The script shrinks it as the battery drops.
uniform float vignette_radius : hint_range(0.1, 1.0) = 0.75;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	l = pow(l, 0.7) * 1.7;
	float n = hash(SCREEN_UV * vec2(1280.0, 720.0) + vec2(TIME * 31.0, TIME * 17.0));
	l += (n - 0.5) * grain_amount;
	float d = distance(SCREEN_UV, vec2(0.5));
	float v = smoothstep(vignette_radius, vignette_radius * 0.2, d);
	v *= v * (3.0 - 2.0 * v) * 0.5 + 0.5;
	COLOR = vec4(tint * clamp(l, 0.0, 1.0) * v, 1.0);
}
