shader_type canvas_item;

uniform vec2 lens_center = vec2(0.5, 0.5);
uniform float lens_radius = 0.22;
uniform float zoom_factor = 1.7;
uniform vec4 rim_color : source_color = vec4(0.85, 0.75, 0.35, 1.0);
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec2 diff = SCREEN_UV - lens_center;
	float dist = length(diff);

	if (dist < lens_radius) {
		// Inside magnifying glass: zoomed in
		vec2 zoomed_uv = lens_center + (diff / zoom_factor);
		vec4 col = texture(screen_texture, zoomed_uv);
		// Subtle glass tint and highlight
		col.rgb += vec3(0.04, 0.08, 0.1);
		COLOR = col;
	} else if (dist < lens_radius + 0.015) {
		// Brass rim of magnifying glass
		COLOR = rim_color;
	} else {
		// Normal outside glass
		COLOR = texture(screen_texture, SCREEN_UV);
	}
}
