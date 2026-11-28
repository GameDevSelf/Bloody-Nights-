shader_type canvas_item;
// Darkness over a room in normal view. A small radius around the player stays
// faintly visible so the character is not lost. Hidden while the camcorder is raised.

uniform vec2 player_pos = vec2(0.0);
uniform float reveal_radius = 44.0;
uniform float darkness : hint_range(0.0, 1.0) = 1.0;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float d = distance(world_pos, player_pos);
	float hole = smoothstep(reveal_radius, reveal_radius * 0.4, d);
	COLOR = vec4(0.0, 0.0, 0.0, darkness * (1.0 - hole * 0.85));
}
