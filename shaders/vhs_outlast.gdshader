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

	// Subtle smooth chromatic aberration at the extreme lens periphery
	float dist_from_center = distance(uv, vec2(0.5));
	float ca = (0.0015 + 0.008 * proximity_glitch) * (dist_from_center * 1.2);
	float r = texture(screen_tex, uv + vec2(ca, 0.0)).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, uv - vec2(ca, 0.0)).b;
	vec3 col = vec3(r, g, b);

	// Proximity anomaly glitch (only active when near an anomaly/threat)
	if (proximity_glitch > 0.05) {
		float tear = step(0.85, hash(vec2(floor(uv.y * 180.0), floor(TIME * 24.0)))) * proximity_glitch;
		float shift = (hash(vec2(floor(uv.y * 240.0), TIME)) - 0.5) * 0.04 * tear;
		col = texture(screen_tex, uv + vec2(shift, 0.0)).rgb;
	}

	// Outlast High-Definition Night Vision Mode
	if (night_vision_active > 0.1) {
		float luma = dot(col, vec3(0.299, 0.587, 0.114));
		luma = pow(luma, 0.72) * 1.6; // High-contrast night vision
		// Modern Outlast 1080p phosphor green grading
		vec3 nv_tint = vec3(0.25, 0.96, 0.62);
		// Smooth optical vignette circle based on battery
		float rad = mix(0.48, 0.85, battery_ratio);
		float vig = smoothstep(rad, rad * 0.35, dist_from_center);
		// Ultra-fine high-res sensor grain (subtle, non-chunky)
		float grain = (hash(uv * vec2(1920.0, 1080.0) + vec2(TIME * 45.0, TIME * 21.0)) - 0.5) * 0.04;
		vec3 nv_col = nv_tint * (luma + grain) * vig;
		col = mix(col, nv_col, night_vision_active);
	}

	COLOR = vec4(col, 1.0);
}
