shader_type canvas_item;

uniform float tiles : hint_range(1.0, 30.0) = 8.0;
uniform float aspect_ratio = 4.65;
uniform float depth_offset = 0.35;

uniform vec4 light_tile : source_color = vec4(0.16, 0.15, 0.18, 1.0);
uniform vec4 dark_tile : source_color = vec4(0.06, 0.06, 0.08, 1.0);

uniform float fade_end = 0.85;

void fragment() {
	float depth = UV.y + depth_offset;

	vec2 pos;
	pos.x = (UV.x - 0.5) * aspect_ratio / depth;
	pos.y = 1.0 / depth;

	pos *= tiles;

	float checker = mod(
		floor(pos.x) + floor(pos.y), 2.0
	);

	vec3 floor_color = mix(
		dark_tile.rgb,
		light_tile.rgb,
		checker
	);

	float fade = smoothstep(0.0, fade_end, UV.y);

	COLOR = vec4(floor_color * fade, 1.0);
}
