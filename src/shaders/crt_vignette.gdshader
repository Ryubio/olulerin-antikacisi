shader_type canvas_item;

uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.25;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.4;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec4 col = texture(screen_texture, SCREEN_UV);

	// Scanlines
	float scanline = sin(SCREEN_UV.y * 700.0) * 0.5 + 0.5;
	col.rgb -= scanline * scanline_intensity * 0.15;

	// Vignette
	vec2 uv = SCREEN_UV * (1.0 - SCREEN_UV.yx);
	float vig = uv.x * uv.y * 15.0;
	vig = clamp(pow(vig, vignette_intensity), 0.0, 1.0);
	col.rgb *= vig;

	COLOR = col;
}
