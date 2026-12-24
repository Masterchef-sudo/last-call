shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform float strength = 0.3;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float p = 0.75 + 0.25 * sin(TIME * 2.4);
	ALBEDO = vec3(1.0, 0.72, 0.3) * (f * 0.9 + 0.07) * strength * p;
}
