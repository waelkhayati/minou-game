shader_type canvas_item;
render_mode unshaded;

uniform sampler2D observatory : source_color, filter_linear;
uniform float art_strength = 0.0;
uniform vec2 viewport_size = vec2(365.0, 650.0);
uniform float stars = 0.0;
uniform float bloom_progress = 0.0;
uniform float bloom_light = 0.0;
uniform float clock = 0.0;
uniform float vignette_strength = 0.82;
uniform vec4 vignette_tone : source_color = vec4(0.031, 0.051, 0.098, 1.0);

vec3 star_seed(vec2 cell) {
	vec3 seed = fract(cell.xyx * vec3(0.1031, 0.1030, 0.0973));
	seed += dot(seed, seed.yxz + 33.33);
	return fract((seed.xxy + seed.yzz) * seed.zyx);
}

float star_layer(vec2 point, float density, vec2 drift, float cutoff, float size, float sparkle) {
	vec2 grid = (point - drift * clock) * density;
	vec3 seed = star_seed(floor(grid));
	vec2 offset = fract(grid) - mix(vec2(0.24), vec2(0.76), seed.xy);
	float distance_to_star = length(offset);
	float wave = sin(seed.z * 43.0 + clock * mix(1.25, 2.75, seed.x));
	float twinkle = 0.58 + 0.26 * wave;
	float flare = smoothstep(0.45, 0.98, wave);
	float core = 1.0 - smoothstep(size * 0.22, size, distance_to_star);
	float halo = 1.0 - smoothstep(size * 0.5, size * 2.1, distance_to_star);
	return step(cutoff, seed.z) * (core * twinkle + halo * flare * sparkle);
}

void fragment() {
	vec2 point = (UV - vec2(0.5)) * viewport_size / min(viewport_size.x, viewport_size.y);
	float radius = length(point);
	vec3 sky = vec3(8.0, 13.0, 25.0) / 255.0;

	if (art_strength > 0.0) {
		vec2 art_size = vec2(textureSize(observatory, 0));
		float ratio = (viewport_size.x / viewport_size.y) / (art_size.x / art_size.y);
		vec2 crop = vec2(min(1.0, ratio), min(1.0, 1.0 / ratio));
		vec3 art = texture(observatory, (UV - vec2(0.5)) * crop + vec2(0.5)).rgb;
		sky = mix(sky, art * vec3(0.86, 0.87, 0.96), art_strength);
	}

	if (stars > 0.0) {
		vec2 haze_center = vec2(sin(clock * 0.34), sin(clock * 0.27)) * 0.12;
		vec2 haze = point - haze_center;
		sky = mix(sky, vec3(0.388, 0.400, 0.945), exp(-7.0 * dot(haze, haze)) * 0.07 * stars);
		// The galaxy's dust runs diagonally behind the wordmark.
		vec2 galaxy = vec2(dot(haze, vec2(0.82, 0.57)), dot(haze, vec2(-0.57, 0.82)));
		float ridge = galaxy.x + 0.045 * sin(galaxy.y * 11.0);
		float veil = exp(-ridge * ridge * 17.0 - galaxy.y * galaxy.y * 1.8);
		float dust = 0.70 + 0.30 * sin(galaxy.y * 13.0 + sin(galaxy.x * 19.0 + clock * 0.40));
		vec3 tint = mix(vec3(0.081, 0.118, 0.224), vec3(0.12, 0.065, 0.174),
			smoothstep(-0.35, 0.52, galaxy.y));
		sky += tint * veil * dust * stars * 0.52;

		float far_stars = star_layer(point, 49.0, vec2(0.005, -0.008), 0.86, 0.084, 0.10);
		float middle_stars = star_layer(point + vec2(7.4, 5.8), 30.0,
			vec2(0.011, -0.016), 0.89, 0.10, 0.22);
		float near_stars = star_layer(point + vec2(3.7, 9.2), 14.0,
			vec2(0.024, -0.032), 0.91, 0.085, 0.48);
		sky += stars * (vec3(0.40, 0.47, 0.76) * far_stars * (0.20 + veil * 0.24)
			+ vec3(0.55, 0.73, 1.0) * middle_stars * 0.58
			+ vec3(0.78, 0.88, 1.0) * near_stars * 0.82);
	}

	if (bloom_light > 0.0) {
		float angle = atan(point.y, point.x);
		float wave = (0.15 + 0.91 * bloom_progress) * (1.0 + 0.065 * cos(angle * 6.0));
		float flare = 1.0 - smoothstep(0.005, 0.045, abs(radius - wave));
		sky += vec3(0.404, 0.910, 0.976) * flare * bloom_light * 0.24;
	}
	float edge_falloff = smoothstep(0.22, 0.74, length(UV - vec2(0.5)));
	sky = mix(sky, vignette_tone.rgb, edge_falloff * vignette_strength);
	// Reveal the vignette with the observatory while preserving the opening color.
	vec2 vignette_uv = (UV - vec2(0.5, 0.46)) * vec2(1.05, 0.92);
	float vignette = smoothstep(0.25, 0.68, length(vignette_uv));
	sky *= 1.0 - 0.57 * vignette * art_strength;
	COLOR = vec4(sky, 1.0);
}
