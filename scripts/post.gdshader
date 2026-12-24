shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float drunk = 0.0; // 0..1
uniform float flash = 0.0;
uniform float dark = 0.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	float d = drunk * drunk;
	uv += vec2(sin(uv.y * 7.0 + TIME * 1.3), cos(uv.x * 6.0 + TIME * 1.1)) * 0.012 * drunk;
	vec2 off = vec2(cos(TIME * 0.7), sin(TIME * 0.9) * 0.5) * 0.028 * d;
	vec3 a = texture(screen, uv).rgb;
	vec3 b = texture(screen, uv + off).rgb;
	vec3 c = mix(a, max(a, b) * 0.6 + b * 0.4, min(0.6, drunk));
	c.r = mix(c.r, texture(screen, uv + off * 0.5 + vec2(0.004, 0.0) * drunk).r, 0.6 * drunk);
	vec2 q = SCREEN_UV - 0.5;
	c *= 1.0 - dot(q, q) * 0.7;
	c = c * mix(vec3(1.0), vec3(1.05, 1.0, 0.92), 0.6);
	c += flash * vec3(0.35, 0.25, 0.08);
	c *= 1.0 - dark;
	COLOR = vec4(c, 1.0);
}
