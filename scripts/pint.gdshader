shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_prepass_alpha;
uniform sampler2D a : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D b : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float mixing = 0.0;
uniform vec3 light : source_color = vec3(0.80, 0.74, 0.66);

void fragment() {
	vec4 p = texture(a, UV);
	vec4 q = texture(b, UV);
	float al = mix(p.a, q.a, mixing);
	ALBEDO = mix(p.rgb * p.a, q.rgb * q.a, mixing) / max(al, 0.001) * light;
	ALPHA = al;
}
