shader_type canvas_item;

uniform float grain = 0.075;
uniform float gain = 1.0;
uniform float radius = 0.0;
uniform vec2 extent = vec2(0.0);
varying vec2 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec4 base = COLOR;
	vec2 cell = floor(local * 1.6);
	float n = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	float dark = 1.0 - dot(base.rgb, vec3(0.3, 0.59, 0.11));
	base.rgb = base.rgb * gain + n * grain * (0.35 + dark);
	if (radius > 0.0) {
		vec2 q = abs(local - extent * 0.5) - extent * 0.5 + radius;
		float edge = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
		base.a *= clamp(0.5 - edge / max(fwidth(edge), 0.0001), 0.0, 1.0);
	}
	COLOR = base;
}
