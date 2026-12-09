
shader_type canvas_item;

uniform sampler2D blood_mask : filter_nearest, repeat_disable;

uniform sampler2D protection_mask : filter_nearest, repeat_disable;

uniform vec2 blood_origin = vec2(0.0);
uniform vec2 blood_size = vec2(2048.0);

uniform vec4 blood_color : source_color = vec4(0.65, 0.02, 0.02, 1.0);

varying vec2 world_pos;


void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}


void fragment() {

	vec4 original = texture(TEXTURE, UV);

	if (original.a <= 0.0) {
		COLOR = original;
	} else {
		vec2 mask_uv = (world_pos - blood_origin) / blood_size;

		float inside = step(0.0, mask_uv.x)
			* step(0.0, mask_uv.y)
			* step(mask_uv.x, 1.0)
			* step(mask_uv.y, 1.0);

		float blood = texture(blood_mask, mask_uv).a * inside;
		float protected = texture(protection_mask, mask_uv).a;

		blood *= 1.0 - protected;

		float brightness = dot(
			original.rgb,
			vec3(0.299, 0.587, 0.114)
		);

		vec3 shaded_blood = blood_color.rgb * (0.35 + 0.65 * brightness);

		COLOR = original;
		COLOR.rgb = mix(
			original.rgb,
			shaded_blood,
			blood * blood_color.a
		);
	}

}

