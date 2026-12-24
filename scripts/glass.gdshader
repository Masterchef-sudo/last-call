shader_type spatial;
render_mode cull_back, specular_schlick_ggx, depth_draw_opaque;
// Clear glass: you see the edges and the lamps in it, not a milky wall.
uniform vec3 tint : source_color = vec3(1.0);
uniform float fill = 0.0;
uniform sampler2D label : source_color, filter_linear_mipmap_anisotropic;
uniform bool has_label = false;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	ALBEDO = tint * mix(0.05, 0.30, f);
	ALPHA = mix(0.05 + fill, 0.62, f);
	ROUGHNESS = 0.04;
	SPECULAR = 0.9;
	METALLIC = 0.0;
	if (has_label) {
		vec4 l = texture(label, UV);
		float on = step(0.5, l.a);
		ALBEDO = mix(ALBEDO, l.rgb * 0.85, on);
		ALPHA = mix(ALPHA, 1.0, on);
		ROUGHNESS = mix(ROUGHNESS, 0.7, on);
		SPECULAR = mix(SPECULAR, 0.3, on);
	}
}
