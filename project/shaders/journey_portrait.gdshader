shader_type canvas_item;
render_mode unshaded;

uniform vec2 portrait_size = vec2(1.0);
varying vec2 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	float side = max(1.0, min(portrait_size.x, portrait_size.y));
	vec2 from_center = abs(local_position - portrait_size * 0.5) / side;
	float edge = max(from_center.x, from_center.y) + min(from_center.x, from_center.y) * 0.15;
	// Ink and bright particles sit directly on the UI surface.
	float light = max(COLOR.r, max(COLOR.g, COLOR.b));
	float ink_opacity = smoothstep(0.06, 0.27, light);
	COLOR.a *= ink_opacity * (1.0 - smoothstep(0.39, 0.53, edge));
}
