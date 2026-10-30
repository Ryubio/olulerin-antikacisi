shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec4 albedo_color : source_color = vec4(0.8, 0.75, 0.65, 1.0);
uniform float roughness : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	ALBEDO = albedo_color.rgb;
	ROUGHNESS = roughness;
}

void light() {
	float NdotL = dot(NORMAL, LIGHT);
	float light_intensity = smoothstep(0.0, 0.05, NdotL);
	DIFFUSE_LIGHT += LIGHT_COLOR * ALBEDO * light_intensity * ATTENUATION;
}
