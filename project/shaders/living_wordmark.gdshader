shader_type canvas_item;
render_mode unshaded;

uniform float clock = 0.0;
uniform float sync_progress : hint_range(0.0, 1.0) = 0.0;
uniform float phase = 0.0;
uniform float lobes : hint_range(3.0, 14.0, 1.0) = 6.0;
uniform int depth : hint_range(1, 24, 1) = 7;

const vec3 SAPPHIRE[3] = {
	vec3(0.3765, 0.6471, 0.9804),
	vec3(0.4039, 0.9098, 0.9765),
	vec3(0.5059, 0.5490, 0.9725)
};

void fragment() {
	vec2 point = UV - vec2(0.5);
	float distance_from_center = length(point);
	float angle = atan(point.y, point.x);
	float aa = max(fwidth(distance_from_center), 0.001);
	vec3 color = vec3(0.0);
	float opacity = 0.0;
	for (int index = 0; index < depth; index++) {
		float i = float(index);
		float radius = mix(0.245 * (0.22 + 0.78 * (i + 1.0) / float(depth)), 0.215, sync_progress);
		float frequency = mix(lobes + 0.75 + 0.75 * sin(clock * 0.5 + i * 0.12), lobes, sync_progress);
		float k = floor(frequency);
		float blend = frequency - k;
		float rotation = index % 2 == 0 ? 0.4 : -0.4;
		float z = angle + phase + mix(i * 0.13 + clock * rotation, 0.24 * clock, sync_progress);
		float wave = mix(cos(k * z), cos((k + 1.0) * z), blend);
		float amplitude = mix(0.10 + 0.035 * sin(clock * 1.3 + i * 0.5), 0.18, sync_progress);
		float edge = radius * (1.0 + amplitude * wave);
		float line = 1.0 - smoothstep(0.004 - aa, 0.004 + aa, abs(distance_from_center - edge));
		color = mix(color, mix(SAPPHIRE[index % 3], vec3(0.69, 0.92, 1.0), sync_progress), line);
		opacity = max(opacity, line);
	}
	COLOR = vec4(color / max(opacity, 0.001), opacity) * COLOR;
}
