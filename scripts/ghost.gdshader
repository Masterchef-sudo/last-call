shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Flat white copy of a person. Parts that the table hides from the eye get no line.
uniform vec4 area = vec4(0.23, 4.04, 1.56, 5.40); // the table top: x0, z0, x1, z1
uniform float top = 1.0; // how high it is
uniform bool disc = false; // a round table
uniform bool cut = false; // hair: only what you really see
uniform sampler2D tex : filter_linear_mipmap;
varying vec3 w;

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (cut && texture(tex, UV).a < 0.45) {
		discard;
	}
	if (w.y < top) {
		vec3 c = CAMERA_POSITION_WORLD;
		vec2 at = mix(c.xz, w.xz, (c.y - top) / max(c.y - w.y, 0.001));
		vec2 k = (at - (area.xy + area.zw) * 0.5) / ((area.zw - area.xy) * 0.5);
		if (disc ? dot(k, k) < 1.0 : max(abs(k.x), abs(k.y)) < 1.0) {
			discard;
		}
	}
	ALBEDO = vec3(1.0);
}
