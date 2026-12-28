shader_type spatial;

uniform vec3 tinte_frio = vec3(0.72, 0.82, 0.80);
uniform vec3 tinte_calido = vec3(1.15, 1.10, 0.92);
uniform float escala = 0.5;

varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			   mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int k = 0; k < 4; k++) {
		v += amp * ruido(p);
		p *= 2.0;
		amp *= 0.5;
	}
	return v;
}

void fragment() {
	float n = fbm(pos.xz * escala);
	ALBEDO = mix(COLOR.rgb * tinte_frio, COLOR.rgb * tinte_calido, n);
}
