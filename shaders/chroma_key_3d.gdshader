shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform sampler2D texture_albedo : source_color, filter_linear_mipmap;
uniform vec3 key_color : source_color = vec3(0.48, 0.77, 0.32);
uniform float similarity : hint_range(0.0, 1.0) = 0.38;
uniform float smoothness : hint_range(0.0, 1.0) = 0.12;
uniform float emission_strength : hint_range(0.0, 5.0) = 0.0;
uniform vec3 emission_tint : source_color = vec3(1.0, 0.1, 0.05);

void fragment() {
	vec4 rgba = texture(texture_albedo, UV);
	// Chroma distance
	float d = distance(rgba.rgb, key_color);
	float alpha = smoothstep(similarity, similarity + smoothness, d);
	if (alpha < 0.01) {
		discard;
	}
	ALBEDO = rgba.rgb;
	ALPHA = alpha;
	// Optional subtle emission (e.g. for glowing eyes or apparitions)
	if (emission_strength > 0.0 && rgba.r > 0.5 && rgba.g < 0.3) {
		EMISSION = emission_tint * emission_strength;
	}
}
