shader_type canvas_item;

uniform float wipe_progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 wipe_color : source_color = vec4(0.05, 0.04, 0.08, 1.0);

const mat4 BAYER4 = mat4(
	vec4(0.0 / 16.0,  8.0 / 16.0,  2.0 / 16.0, 10.0 / 16.0),
	vec4(12.0 / 16.0, 4.0 / 16.0, 14.0 / 16.0,  6.0 / 16.0),
	vec4(3.0 / 16.0, 11.0 / 16.0,  1.0 / 16.0,  9.0 / 16.0),
	vec4(15.0 / 16.0, 7.0 / 16.0, 13.0 / 16.0,  5.0 / 16.0)
);

void fragment() {
	if (wipe_progress <= 0.001) {
		COLOR = vec4(0.0);
	} else if (wipe_progress >= 0.999) {
		COLOR = wipe_color;
	} else {
		ivec2 pos = ivec2(FRAGCOORD.xy) % 4;
		float threshold = BAYER4[pos.x][pos.y];
		if (wipe_progress > threshold) {
			COLOR = wipe_color;
		} else {
			COLOR = vec4(0.0);
		}
	}
}
