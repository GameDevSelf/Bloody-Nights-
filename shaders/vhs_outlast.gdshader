shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float night_vision_active : hint_range(0.0, 1.0) = 1.0;
uniform float battery_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float proximity_glitch : hint_range(0.0, 1.0) = 0.0;
uniform float vhs_tape_noise : hint_range(0.0, 1.0) = 0.25;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	
	// VHS tape horizontal wobble / jitter
	float jitter_trigger = step(0.97, sin(TIME * 2.5));
	float line_noise = hash(vec2(floor(uv.y * 120.0), floor(TIME * 18.0)));
	float shift = (line_noise - 0.5) * 0.015 * jitter_trigger;
	
	// Proximity glitch tear
	float tear = step(0.7, hash(vec2(floor(uv.y * 32.0), floor(TIME * 12.0)))) * proximity_glitch;
	shift += (hash(vec2(floor(uv.y * 48.0), TIME)) - 0.5) * 0.08 * tear;
	uv.x += shift;

	// RGB chromatic aberration (stronger at edges and with glitch)
	float dist_from_center = distance(uv, vec2(0.5));
	float ca = (0.003 + 0.012 * proximity_glitch) * (1.0 + dist_from_center * 1.5);
	float r = texture(screen_tex, uv + vec2(ca, 0.0)).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, uv - vec2(ca, 0.0)).b;
	vec3 col = vec3(r, g, b);

	// VHS tracking noise band near bottom of tape
	float scan_band = smoothstep(0.94, 0.98, uv.y) * step(0.3, hash(vec2(uv.y * 50.0, TIME * 40.0)));
	col = mix(col, vec3(hash(uv * 1000.0 + TIME)), scan_band * 0.7);

	// Outlast Night Vision Mode
	if (night_vision_active > 0.1) {
		float luma = dot(col, vec3(0.299, 0.587, 0.114));
		luma = pow(luma, 0.65) * 1.85; // high exposure
		// Outlast sickly green-teal grading
		vec3 nv_tint = vec3(0.28, 0.95, 0.58);
		// Vignette circle (battery limits field of view)
		float rad = mix(0.42, 0.78, battery_ratio);
		float vig = smoothstep(rad, rad * 0.25, dist_from_center);
		// Grain
		float grain = (hash(uv * vec2(1280.0, 720.0) + vec2(TIME * 33.0, TIME * 17.0)) - 0.5) * 0.18;
		vec3 nv_col = nv_tint * (luma + grain) * vig;
		col = mix(col, nv_col, night_vision_active);
	}

	// CRT Scanlines
	float scanline = sin(uv.y * 720.0 * 3.14159) * 0.06;
	col -= scanline;

	COLOR = vec4(col, 1.0);
}
