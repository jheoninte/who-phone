shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform vec4 tint : source_color = vec4(0.05, 0.06, 0.09, 0.45);

void fragment() {
	float lod = amount * 4.5;
	vec2 px = SCREEN_PIXEL_SIZE * exp2(lod) * 1.1;
	vec3 sum = textureLod(screen, SCREEN_UV, lod).rgb * 0.25;
	sum += (textureLod(screen, SCREEN_UV + vec2(px.x, 0.0), lod).rgb + textureLod(screen, SCREEN_UV - vec2(px.x, 0.0), lod).rgb
			+ textureLod(screen, SCREEN_UV + vec2(0.0, px.y), lod).rgb + textureLod(screen, SCREEN_UV - vec2(0.0, px.y), lod).rgb) * 0.125;
	sum += (textureLod(screen, SCREEN_UV + px, lod).rgb + textureLod(screen, SCREEN_UV - px, lod).rgb
			+ textureLod(screen, SCREEN_UV + vec2(px.x, -px.y), lod).rgb + textureLod(screen, SCREEN_UV + vec2(-px.x, px.y), lod).rgb) * 0.0625;
	COLOR = vec4(mix(sum, tint.rgb, tint.a * amount), 1.0);
}
