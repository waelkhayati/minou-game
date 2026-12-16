shader_type canvas_item;
render_mode unshaded;

uniform sampler2D galaxy_atlas : source_color, filter_linear;
uniform int galaxy_index = 0;
uniform float galaxy_clock = 0.0;
uniform vec4 background : source_color = vec4(0.031, 0.051, 0.098, 1.0);
uniform vec4 tint : source_color = vec4(0.388, 0.400, 0.945, 1.0);
uniform vec2 viewport_size = vec2(365.0, 650.0);
uniform float corner_radius = 0.0;
uniform float intensity = 0.09;
uniform float nebula_light = 1.0;
uniform float timer_vignette = 0.0;
uniform float ascension = 0.0;
uniform vec4 ascension_color : source_color = vec4(0.369, 0.918, 0.831, 1.0);

vec3 moving_galaxy(vec2 centered) {
	vec2 atlas_grid = vec2(3.0, 2.0);
	vec2 atlas_size = vec2(textureSize(galaxy_atlas, 0));
	vec2 tile_size = atlas_size / atlas_grid;
	float ratio = (viewport_size.x / viewport_size.y) / (tile_size.x / tile_size.y);
	vec2 crop = vec2(min(1.0, ratio), min(1.0, 1.0 / ratio));
	float time = galaxy_clock * 0.22;
	float angle = 0.048 * sin(time * 0.54);
	mat2 turn = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
	vec2 drift = vec2(sin(time) * 0.042, (cos(time * 0.78) - 1.0) * 0.023);
	vec2 view = (turn * centered) * crop * 0.86 + drift + vec2(0.5);
	vec2 tile = vec2(float(galaxy_index % 3), float(galaxy_index / 3));
	vec2 texel_margin = vec2(2.0) / tile_size;
	vec2 tile_uv = clamp(view, texel_margin, vec2(1.0) - texel_margin);
	return texture(galaxy_atlas, (tile + tile_uv) / atlas_grid).rgb;
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float radius = length(centered * viewport_size) / (0.7 * max(viewport_size.x, viewport_size.y));
	float falloff = radius < 0.5 ? mix(1.0, 0.4, radius * 2.0) : max(0.0, 0.8 * (1.0 - radius));
	float center_distance = length(centered);
	float vignette = smoothstep(0.15, 0.7071, center_distance) * 0.22;
	float timer_shade = smoothstep(0.18, 0.50, center_distance) * timer_vignette;
	vec3 nebula = mix(tint.rgb, ascension_color.rgb, ascension);
	float illumination = mix(nebula_light, 1.0, ascension);
	vec3 color = mix(background.rgb, nebula, intensity * falloff * illumination);
	vec3 painted = moving_galaxy(centered);
	float safe_center = smoothstep(0.15, 0.51, length(centered * vec2(1.0, 1.25)));
	// The sky stays luminous at the edges while the active centre remains clear.
	float safe_hud = smoothstep(0.02, 0.26, min(UV.y, 1.0 - UV.y));
	float art_light = mix(0.34, 0.83, safe_center) * mix(0.38, 1.0, illumination) * mix(0.64, 1.0, safe_hud);
	color = (color + painted * art_light) * (1.0 - vignette);
	float alpha = 1.0;
	if (corner_radius > 0.0) {
		vec2 edge = abs(centered) * viewport_size - (viewport_size * 0.5 - vec2(corner_radius));
		float distance_to_corner = length(max(edge, vec2(0.0))) - corner_radius;
		alpha = 1.0 - smoothstep(-1.0, 0.0, distance_to_corner);
	}
	COLOR = vec4(color * (1.0 - timer_shade), alpha);
}
