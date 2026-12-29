shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float drunk = 0.0; // 0..1
uniform float flash = 0.0;
uniform float dark = 0.0;
uniform float grain = 0.022;
uniform float gloom = 0.0; // the bar closes in on you
uniform sampler2D mask : filter_linear, repeat_disable;
uniform float line = 0.0; // the orange line around the thing under the mouse
void fragment() {
	vec2 uv = SCREEN_UV;
	float d = drunk * drunk;
	uv += vec2(sin(uv.y * 7.0 + TIME * 1.3), cos(uv.x * 6.0 + TIME * 1.1)) * 0.006 * drunk;
	vec2 off = vec2(cos(TIME * 0.7), sin(TIME * 0.9) * 0.5) * 0.014 * d;
	vec3 a = texture(screen, uv).rgb;
	vec3 b = texture(screen, uv + off).rgb;
	vec3 c = mix(a, max(a, b) * 0.6 + b * 0.4, min(0.6, drunk));
	c.r = mix(c.r, texture(screen, uv + off * 0.5 + vec2(0.004, 0.0) * drunk).r, 0.6 * drunk);
	if (line > 0.0) {
		float r = max(1.6, 2.6 * (1.0 / SCREEN_PIXEL_SIZE.y) / 1080.0);
		vec3 mk = texture(mask, uv).rgb;
		float in_ = max(mk.r, mk.g); // green = a card in front, no line there
		float near = 0.0;
		float wide = 0.0;
		for (int i = 0; i < 12; i++) {
			float an = float(i) * 0.5236;
			vec2 o = vec2(cos(an), sin(an)) * SCREEN_PIXEL_SIZE * r;
			near = max(near, texture(mask, uv + o).r);
			wide += texture(mask, uv + o * 3.2).r;
		}
		float e = near * (1.0 - in_);
		c = mix(c, vec3(1.0, 0.50, 0.06), e * line);
		c += vec3(1.0, 0.42, 0.04) * (wide / 12.0) * (1.0 - in_) * 0.28 * line;
		c += vec3(0.05, 0.025, 0.006) * mk.r * line;
	}
	vec2 q = SCREEN_UV - 0.5;
	c *= 1.0 - dot(q, q) * (0.7 + 1.1 * gloom);
	c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))) * vec3(1.05, 0.95, 0.92), 0.35 * gloom);
	// the lamps stay warm, the dark goes to cold green-blue: the old single warm tint made everything one orange
	float lum = dot(c, vec3(0.3, 0.59, 0.11));
	c *= mix(vec3(0.80, 1.02, 1.16), vec3(1.05, 1.0, 0.93), smoothstep(0.0, 0.34, lum));
	c = mix(vec3(lum), c, 0.93); // a little less colour in the wood
	c += flash * vec3(0.35, 0.25, 0.08);
	// very fine grain: hides the steps in dark walls. Not in the lights, not in the menus
	float gr = fract(sin(dot(floor(SCREEN_UV / SCREEN_PIXEL_SIZE) + fract(TIME) * 61.0, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	c += gr * grain * (1.0 - smoothstep(0.0, 0.7, lum));
	c *= 1.0 - dark;
	COLOR = vec4(c, 1.0);
}
