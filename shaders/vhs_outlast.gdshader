shader_type canvas_item;
// Outlast / Silent Hill VHS Camcorder post-process shader.
// Supports 3 HUD/NV palettes (Phosphor Green, MIL-SPEC White, High-Contrast Amber),
// subtle barrel lens distortion, oval IR LED emitter cone, edge chromatic aberration,
// VHS head-switching jitter & tape dropout bars, 90ms shutter freeze, and chase heartbeat pulse.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float night_vision_active : hint_range(0.0, 1.0) = 1.0;
uniform float battery_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float proximity_glitch : hint_range(0.0, 1.0) = 0.0;
uniform float vhs_tape_noise : hint_range(0.0, 1.0) = 0.25;
uniform int hud_palette = 0; // 0 = Phosphor Green, 1 = MIL-SPEC White, 2 = Amber
uniform float shutter_freeze : hint_range(0.0, 1.0) = 0.0;
uniform float heartbeat_pulse : hint_range(0.0, 1.0) = 0.0;
uniform float lens_distortion : hint_range(0.0, 0.05) = 0.018;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	// 1. Subtle barrel optical lens curvature
	vec2 centered = SCREEN_UV - vec2(0.5);
	float r2 = dot(centered, centered);
	vec2 uv = vec2(0.5) + centered * (1.0 + lens_distortion * r2 * 4.0);
	uv = clamp(uv, vec2(0.001), vec2(0.999));

	// 2. Bottom-edge 4px VHS head-switching jitter
	if (uv.y > 0.985) {
		float head_jit = (hash(vec2(floor(uv.y * 400.0), floor(TIME * 30.0))) - 0.5) * 0.025 * (0.4 + vhs_tape_noise);
		uv.x = clamp(uv.x + head_jit, 0.001, 0.999);
	}

	// 3. Proximity anomaly VHS tear & horizontal tracking shift
	float tear_mask = 0.0;
	if (proximity_glitch > 0.05) {
		float band = floor(uv.y * 160.0);
		float tear = step(0.84 - proximity_glitch * 0.15, hash(vec2(band, floor(TIME * 24.0)))) * proximity_glitch;
		float shift = (hash(vec2(floor(uv.y * 240.0), floor(TIME * 18.0))) - 0.5) * 0.045 * tear;
		uv.x = clamp(uv.x + shift, 0.001, 0.999);
		tear_mask = tear;
	}

	// 4. Edge optical chromatic aberration
	float dist_from_center = length(centered);
	float ca = (0.0016 + 0.0085 * proximity_glitch) * (dist_from_center * 1.35);
	float cr = texture(screen_tex, clamp(uv + vec2(ca, 0.0), vec2(0.001), vec2(0.999))).r;
	float cg = texture(screen_tex, uv).g;
	float cb = texture(screen_tex, clamp(uv - vec2(ca, 0.0), vec2(0.001), vec2(0.999))).b;
	vec3 col = vec3(cr, cg, cb);

	// 5. Outlast High-Definition Night Vision Mode + Oval IR LED Cone
	if (night_vision_active > 0.1) {
		float luma = dot(col, vec3(0.299, 0.587, 0.114));
		luma = pow(max(luma, 0.0), 0.74) * 1.55;
		vec3 nv_tint = vec3(0.26, 0.96, 0.62); // Phosphor green
		if (hud_palette == 1) {
			nv_tint = vec3(0.82, 0.94, 0.98); // MIL-SPEC White Phosphor
		} else if (hud_palette == 2) {
			nv_tint = vec3(1.0, 0.74, 0.28); // High-Contrast Amber
		}
		// Oval IR LED emitter beam hotspot + battery-scaled outer falloff
		float oval_d = length(centered * vec2(0.85, 1.15));
		float ir_spot = 0.85 + 0.35 * smoothstep(0.45, 0.0, oval_d);
		float rad = mix(0.46, 0.88, battery_ratio);
		float vig = smoothstep(rad, rad * 0.32, oval_d);
		// Fine sensor grain scaled by user VHS Grain setting
		float grain = (hash(uv * vec2(1280.0, 720.0) + vec2(TIME * 47.0, TIME * 23.0)) - 0.5) * (0.04 + 0.10 * vhs_tape_noise);
		// Subtle scanlines
		float scan = 1.0 - 0.06 * sin(uv.y * 720.0 * 3.14159) * (0.5 + vhs_tape_noise);
		// Faint lens dust specks catching bright IR reflections
		float dust = step(0.9985, hash(floor(uv * vec2(160.0, 90.0)))) * smoothstep(0.65, 1.1, luma) * 0.25;
		vec3 nv_col = nv_tint * (luma * ir_spot + grain + dust) * vig * scan;
		// Magnetic tape dropout white streaks under high proximity glitch
		if (proximity_glitch > 0.35 && tear_mask > 0.4) {
			float drop = step(0.92, hash(vec2(floor(uv.x * 40.0), floor(TIME * 32.0))));
			nv_col = mix(nv_col, vec3(0.92, 0.98, 0.95), drop * 0.55);
		}
		col = mix(col, nv_col, night_vision_active);
	}

	// 6. 90ms Photographic Shutter Freeze-Frame Negative / Sepia Flash
	if (shutter_freeze > 0.01) {
		float fluma = dot(col, vec3(0.3, 0.59, 0.11));
		vec3 neg = vec3(1.0 - fluma) * vec3(0.95, 0.88, 0.78);
		col = mix(col, neg, shutter_freeze * 0.75);
	}

	// 7. Chase Heartbeat Peripheral Crimson Throb
	if (heartbeat_pulse > 0.01) {
		float edge_rim = smoothstep(0.30, 0.78, dist_from_center);
		col = mix(col, vec3(0.75, 0.06, 0.08), edge_rim * heartbeat_pulse * 0.55);
	}

	COLOR = vec4(col, 1.0);
}
