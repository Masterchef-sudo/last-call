shader_type spatial;
render_mode unshaded, shadows_disabled;
// A dark street behind a wet window: soft lamps, drops that sit and drops that run.
uniform vec2 size = vec2(8.0, 4.0);
uniform float seed = 0.0;
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 street(vec2 p) {
	float y = p.y / size.y;
	vec3 c = mix(vec3(0.004, 0.006, 0.011), vec3(0.010, 0.016, 0.030), smoothstep(0.15, 0.9, y));
	// houses on the other side are only darker shapes
	float roof = 0.50 + 0.16 * h(vec2(floor(p.x * 0.55 + seed), 3.0)) + 0.02 * n(p * 3.0);
	c *= mix(0.35, 1.0, smoothstep(-0.03, 0.03, y - roof));
	for (int k = 0; k < 3; k++) {
		float s = 1.15 + float(k) * 0.55;
		vec2 q = p * s + vec2(seed * 3.7 + float(k) * 9.1, float(k) * 4.3);
		vec2 id = floor(q);
		vec2 f = fract(q) - 0.5;
		float r = h(id + float(k) * 7.0);
		vec2 o = (vec2(h(id + 2.0), h(id + 5.0)) - 0.5) * 0.5;
		float d = length(f - o);
		float on = step(0.80, r) * smoothstep(0.86, 0.4, y) * smoothstep(0.12, 0.35, y);
		vec3 col = r > 0.955 ? vec3(0.50, 0.05, 0.03) : (r > 0.88 ? vec3(0.55, 0.27, 0.08) : vec3(0.12, 0.22, 0.38));
		c += col * on * smoothstep(0.23, 0.10, d) * 0.16;
		c += col * on * exp(-d * 9.0) * 0.12;
	}
	return c;
}
// xy = bend of the light, z = how much water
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
void fragment() {
	vec2 p = UV; p.y = 1.0 - p.y; p *= size;
	vec3 a = still_drops(p, 13.0) + still_drops(p + 3.3, 27.0) * 0.8;
	vec3 b = run_drops(p, 7.0, 0.10) + run_drops(p + 5.7, 12.0, 0.15);
	vec2 bend = a.xy + b.xy;
	float w = clamp(a.z + b.z, 0.0, 1.0);
	vec3 c = street(p);
	c = mix(c, street(p - bend * 0.55) * 1.7 + vec3(0.006, 0.008, 0.012) * (0.5 + bend.y), w * 0.85);
	ALBEDO = c;
}
