shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 centered_uv = (UV - vec2(0.5)) * vec2(1.0, 1.65);
	float distance_from_center = length(centered_uv);
	float pulse = sin(TIME * 0.8) * 0.008;
	float rings = 0.0;
	rings += 1.0 - smoothstep(0.0, 0.006, abs(distance_from_center - (0.12 + pulse)));
	rings += 0.75 * (1.0 - smoothstep(0.0, 0.006, abs(distance_from_center - (0.23 - pulse))));
	rings += 0.5 * (1.0 - smoothstep(0.0, 0.006, abs(distance_from_center - (0.34 + pulse))));
	float halo = exp(-distance_from_center * 5.5) * 0.08;
	vec3 background = vec3(0.031, 0.051, 0.098);
	vec3 cyan = vec3(0.404, 0.91, 0.976);
	vec3 blue = vec3(0.376, 0.647, 0.984);
	COLOR = vec4(background + cyan * rings * 0.42 + blue * halo, 1.0);
}