shader_type canvas_item;
render_mode unshaded;

uniform int wave_count = 0;
uniform int capture_count = 0;
uniform float motion = 0.0;
uniform float phase = 0.0;
uniform float amplitude = 0.15;
uniform float target = 3.0;
uniform float drift_time = 0.0;
uniform float cue = 0.0;
uniform float bloom = 0.0;
uniform float light_scale = 1.0;
uniform float glow_scale = 1.0;
uniform float effects_level = 1.0;
uniform int shockwaves = 0;
uniform vec4 accent : source_color = vec4(0.369, 0.918, 0.831, 1.0);
uniform vec4 waves[10];
uniform vec2 harmonics[10];
uniform vec4 captures[9];
uniform vec3 capture_colors[9];
uniform vec3 wave_colors[10];

void fragment() {
	// The 365-unit artwork field uses the documented 96.7-unit base radius.
	vec2 point = (UV - vec2(0.5)) / 0.265;
	float radius = length(point);
	float angle = atan(point.y, point.x);
	float aa = max(fwidth(radius), 0.001);
	vec3 light = vec3(0.0);
	float opacity = 0.0;
	float outline_light = mix(light_scale, 1.0, cue);
	float halo_light = mix(glow_scale, 1.0, cue);

	if (radius > 0.24) {
		for (int index = 0; index < wave_count; index++) {
			vec4 wave = waves[index];
			vec2 harmonic = harmonics[index];
			float z = angle - phase - wave.x * motion;
			float frequency = max(1.0, target + wave.y * motion);
			float lower = floor(frequency);
			float lobes = mix(cos(lower * z), cos((lower + 1.0) * z), frequency - lower);
			float edge = (1.0 + (amplitude + wave.z * motion) * lobes + 0.035 * cos(z)
				+ harmonic.x * motion * cos((target + 2.0 + float(index % 3)) * z + harmonic.y))
				* (1.0 + wave.w * motion);
			float distance_to_edge = abs(radius - edge);
			float half_width = wave_count > 7 ? 0.0085 : 0.0114;
			float line = 1.0 - smoothstep(half_width - aa, half_width + aa, distance_to_edge);
			float glow_width = mix(0.03, 0.08, cue);
			float glow = (1.0 - smoothstep(half_width, glow_width, distance_to_edge))
				* mix(0.18, 0.42, cue);
			float strength = max(line, glow);
			light += mix(wave_colors[index], accent.rgb, cue) * max(line * outline_light, glow * halo_light);
			opacity = max(opacity, strength);
		}
	}

	if (radius < 1.0) {
		for (int index = 0; index < capture_count; index++) {
			vec4 capture = captures[index];
			float direction = index % 2 == 0 ? -1.0 : 1.0;
			float z = angle - capture.y + direction * drift_time * 0.045;
			float edge = capture.w * (1.0 + bloom * 0.09)
				* (1.0 + capture.z * 0.8 * cos(capture.x * z) + 0.025 * cos(z));
			float line = (1.0 - smoothstep(0.0065 - aa, 0.0065 + aa, abs(radius - edge))) * 0.83;
			light += capture_colors[index] * line * light_scale;
			opacity = max(opacity, line);
		}
	}

	if (bloom > 0.0) {
		float progress = 1.0 - bloom;
		float ripple = 1.0 + 0.06 * cos(target * (angle - phase));
		for (int index = 0; index < shockwaves; index++) {
			float offset = 0.15 * float(index);
			if (progress >= offset) {
				float time = (progress - offset) / (1.0 - offset);
				float edge = (0.72 + 0.35 * time) * ripple;
				float flash = (1.0 - smoothstep(0.008, 0.04, abs(radius - edge)))
					* (1.0 - time) * 0.7 * effects_level;
				light += accent.rgb * flash;
				opacity = max(opacity, flash);
			}
		}
	}
	COLOR = vec4(light / max(0.001, opacity), opacity);
}
