shader_type canvas_item;

uniform vec4 blood_color : source_color = vec4(0.65, 0.02, 0.02, 1.0);
uniform float pixel_size = 1.0;

uniform int hit_count = 0;
uniform vec2 hit_positions[1024];
uniform float hit_seeds[1024];

varying vec2 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec3 rgb_to_hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));

	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;

	return vec3(
		abs(q.z + (q.w - q.y) / (6.0 * d + e)),
		d / (q.x + e),
		q.x
	);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);

	if (original.a <= 0.0) {
		COLOR = original;
	} else {
		float blood = 0.0;

		for (int i = 0; i < 1024; i++) {
			if (i >= hit_count) {
				break;
			}

			vec2 local = floor((world_pos - hit_positions[i]) / pixel_size);
			float seed = hit_seeds[i];

			float distance_from_center = length(local);
			float angle = atan(local.y, local.x);

			float edge = 1.5
				+ 1.0 * sin(angle * 5.0 + seed)
				+ hash(vec2(seed, 4.0)) * 1.0;

			float noise = hash(local + vec2(seed * 13.7));

			float center = step(distance_from_center, edge)
				* step(noise, 0.8);

			blood = max(blood, center);

			for (int j = 0; j < 5; j++) {
				float id = float(j);

				float a = hash(vec2(seed, id)) * 6.28318;
				float d = 2.0 + hash(vec2(seed + 5.0, id)) * 5.0;
				float r = 0.5 + hash(vec2(seed + 10.0, id)) * 1.0;

				vec2 droplet = vec2(cos(a), sin(a)) * d;
				float droplet_distance = length(local - droplet);

				blood = max(blood, 1.0 - step(r, droplet_distance));
			}
		}

		vec3 hsv = rgb_to_hsv(original.rgb);

		hsv.x = 0.0;
		hsv.y = min(hsv.y + 0.4, 1.0);

		// Keep the original value unchanged.
		vec3 red = hsv_to_rgb(hsv);

		COLOR = original;
		COLOR.rgb = mix(original.rgb, red, blood);
	}
}