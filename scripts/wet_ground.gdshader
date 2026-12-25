shader_type spatial;
// Wet stone outside: a real stone texture laid flat in metres, water standing in the low places.
uniform sampler2D dif : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float per_m = 0.4;
uniform vec3 tint : source_color = vec3(0.5);
uniform float water = 0.5; // how much of it lies under puddles
uniform float bump = 1.0;
varying vec2 at;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, -1.0);
}
void fragment() {
	vec2 uv = at * per_m;
	vec3 c = texture(dif, uv).rgb;
	// big soft patches, so that the same stones never look the same
	float big = texture(noise, at * 0.037).r;
	float mid = texture(noise, at * 0.11 + 0.37).r;
	float high = dot(c, vec3(0.333));
	float pud = smoothstep(1.0 - water, 1.0 - water + 0.20, mid * 0.75 + big * 0.35 - high * 0.35);
	ALBEDO = c * tint * mix(0.70, 1.30, big) * mix(1.0, 0.6, pud);
	ROUGHNESS = mix(clamp(texture(rgh, uv).r * 0.62, 0.25, 0.75), 0.09, pud);
	SPECULAR = 0.5;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = bump * mix(1.0, 0.06, pud);
}
