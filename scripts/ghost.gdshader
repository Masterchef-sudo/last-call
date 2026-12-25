shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Flat white copy of a guest. Parts that the table hides from the eye get no line.
uniform vec2 table = vec2(1.56, 1.0);
varying vec3 w;

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (w.y < table.y) {
		vec3 c = CAMERA_POSITION_WORLD;
		vec2 at = mix(c.xz, w.xz, (c.y - table.y) / max(c.y - w.y, 0.001));
		if (at.x > 0.23 && at.x < table.x && at.y > 4.04 && at.y < 5.40) {
			discard;
		}
	}
	ALBEDO = vec3(1.0);
}
