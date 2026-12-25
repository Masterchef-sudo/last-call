shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Flat white copy of a guest, only above the table top.
uniform float low = 1.0;
varying float h;

void vertex() {
	h = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	if (h < low) {
		discard;
	}
	ALBEDO = vec3(1.0);
}
