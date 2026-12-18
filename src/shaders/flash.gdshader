shader_type canvas_item;

instance uniform float value: hint_range(0.0, 1.0, 0.01) = 0.0;
instance uniform vec3 color: source_color = vec3(1.0);
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);

	if (c.a > 0.0001) {
		c.rgb /= c.a;
	}

	COLOR *= c;

	COLOR = vec4(mix(color, COLOR.rgb, 1.0 - value), COLOR.a);
}
