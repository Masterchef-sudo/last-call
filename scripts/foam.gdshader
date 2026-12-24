shader_type spatial;
uniform sampler2D nrm : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = VERTEX; }
void fragment() {
	vec2 u = vec2(atan(wp.z, wp.x) * 0.5, wp.y * 14.0);
	u = mix(u, wp.xz * 14.0, step(0.7, abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y)));
	NORMAL_MAP = texture(nrm, u * 1.6).rgb;
	NORMAL_MAP_DEPTH = 0.9;
	ALBEDO = vec3(0.80, 0.70, 0.52);
	EMISSION = vec3(0.10, 0.065, 0.03);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	BACKLIGHT = vec3(0.25, 0.17, 0.08);
}
