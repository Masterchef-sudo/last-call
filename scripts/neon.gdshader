shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Gas in a glass tube: hot in the middle, deep colour where you look along the glass.
uniform vec3 tint = vec3(1.0, 0.13, 0.12);
uniform float power = 1.0;
void fragment() {
	float f = pow(abs(dot(normalize(NORMAL), VIEW)), 1.7);
	vec3 deep = tint * tint * 0.95;
	vec3 hot = tint * 2.0 + vec3(0.10, 0.05, 0.01);
	ALBEDO = mix(deep, hot, f) * power + vec3(0.03, 0.02, 0.02);
}
