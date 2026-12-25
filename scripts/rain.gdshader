shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
// Wet window glass. What is behind it is the real street, bent by the drops.
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec2 size = vec2(8.0, 4.0);
uniform float seed = 0.0;
uniform float tint = 0.32;
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec3 still_drops(vec2 p, float s) {
	vec2 q = p * s;
	vec2 id = floor(q);
	vec2 o = vec2(h(id + 1.7), h(id + 8.3)) * 0.7 + 0.15;
	vec2 d = fract(q) - o;
	float r = 0.08 + 0.20 * h(id + 3.1);
	float life = fract(h(id) * 7.0 + TIME * 0.035);
	float m = smoothstep(r, r * 0.55, length(d)) * step(0.45, h(id + 6.0)) * smoothstep(1.0, 0.8, life);
	return vec3(d / r * m, m);
}
vec3 run_drops(vec2 p, float s, float speed) {
	vec2 q = p * vec2(s, s * 0.28);
	float c = floor(q.x);
	float k = h(vec2(c, seed + 1.0));
	q.y += TIME * speed * (0.5 + k) + k * 20.0;
	q.x += sin(p.y * 5.0 + k * 30.0) * 0.12;
	vec2 id = floor(q);
	vec2 f = fract(q) - vec2(0.5, 0.2);
	float on = step(0.72, h(id + 4.0));
	vec2 d = f * vec2(1.0, 3.6);
	float m = smoothstep(0.17, 0.09, length(d)) * on;
	float tail = smoothstep(0.07, 0.0, abs(f.x)) * step(0.0, f.y) * smoothstep(0.75, 0.0, f.y) * on * 0.35;
	return vec3(d * 5.0 * m, m + tail);
}
float far(vec2 uv, mat4 ip) {
	vec4 v = ip * vec4(uv * 2.0 - 1.0, texture(dep, uv).r, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 p = UV; p.y = 1.0 - p.y; p *= size;
	vec3 a = still_drops(p, 13.0) + still_drops(p + 3.3, 27.0) * 0.8;
	vec3 b = run_drops(p, 7.0, 0.10) + run_drops(p + 5.7, 12.0, 0.15);
	vec2 bend = a.xy + b.xy;
	float w = clamp(a.z + b.z, 0.0, 1.0);
	vec2 off = -bend * vec2(0.035, -0.055) / max(0.6, -VERTEX.z * 0.6);
	vec2 uv = SCREEN_UV + off;
	if (far(uv, INV_PROJECTION_MATRIX) < -VERTEX.z || uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) uv = SCREEN_UV;
	vec3 c = texture(scr, uv).rgb;
	// a little dirt and breath on the glass
	c = c * mix(0.80, 0.95, w) * vec3(0.92, 0.96, 1.0) + vec3(0.0022, 0.0028, 0.0038);
	c += w * vec3(0.010, 0.012, 0.016) * smoothstep(-0.2, 0.9, bend.y);
	ALBEDO = mix(vec3(0.004, 0.005, 0.008), c, smoothstep(0.0, 0.25, w));
	ALPHA = clamp(w * 1.4, tint, 1.0);
}
