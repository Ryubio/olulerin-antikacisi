shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec4 stone_color_1 : source_color = vec4(0.24, 0.22, 0.28, 1.0);
uniform vec4 stone_color_2 : source_color = vec4(0.18, 0.16, 0.22, 1.0);
uniform vec4 mortar_color : source_color = vec4(0.08, 0.07, 0.1, 1.0);
uniform vec2 brick_scale = vec2(6.0, 10.0);
uniform float mortar_size = 0.06;

void fragment() {
	vec2 uv = UV * brick_scale;
	// Offset every second row of bricks
	if (mod(floor(uv.y), 2.0) == 1.0) {
		uv.x += 0.5;
	}

	vec2 brick_uv = fract(uv);
	// Edge detection for mortar lines
	float is_mortar = step(brick_uv.x, mortar_size) + step(1.0 - mortar_size, brick_uv.x) +
	                  step(brick_uv.y, mortar_size * 1.5) + step(1.0 - (mortar_size * 1.5), brick_uv.y);
	is_mortar = clamp(is_mortar, 0.0, 1.0);

	// Subtle pseudo-random variation per brick
	float brick_rand = fract(sin(dot(floor(uv), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 brick_col = mix(stone_color_1.rgb, stone_color_2.rgb, brick_rand);

	ALBEDO = mix(brick_col, mortar_color.rgb, is_mortar);
	ROUGHNESS = 0.85;
}
