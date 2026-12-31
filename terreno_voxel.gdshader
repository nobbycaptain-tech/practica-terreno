shader_type spatial;
// Colorea según la inclinación: llano = hierba, pared o techo = tierra.

varying vec3 normal_mundo;

void vertex() {
	normal_mundo = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	float llano = smoothstep(0.6, 0.85, normalize(normal_mundo).y);
	ALBEDO = mix(vec3(0.30, 0.22, 0.15), vec3(0.16, 0.34, 0.09), llano);
	ROUGHNESS = 1.0;
}
