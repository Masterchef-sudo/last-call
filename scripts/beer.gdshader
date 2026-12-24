shader_type spatial;
// Beer in a glass: dark at the edges, light in the middle and under the foam. Bubbles go up.
uniform sampler2D bubbles : source_color, repeat_enable, filter_linear_mipmap;
varying float hgt;
void vertex() { hgt = VERTEX.y / 0.134; }
void fragment() {
	float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 deep = vec3(0.16, 0.040, 0.004);
	vec3 mid = vec3(0.62, 0.23, 0.020);
	vec3 top = vec3(0.95, 0.50, 0.075);
	vec3 a = mix(mid, top, smoothstep(0.45, 1.0, hgt));
	a = mix(a, vec3(0.80, 0.36, 0.04), smoothstep(0.22, 0.0, hgt) * 0.6);
	a = mix(deep, a, smoothstep(0.05, 0.75, c));
	float b = texture(bubbles, vec2(UV.x * 1.5, UV.y + TIME * 0.05)).b;
	ALBEDO = a * 0.55;
	EMISSION = a * (0.16 + 0.55 * c * c) * 0.42 + vec3(1.0, 0.75, 0.35) * smoothstep(0.45, 0.8, b) * 0.10 * c;
	ROUGHNESS = 0.08;
	SPECULAR = 0.55;
}
