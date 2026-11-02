// Fundo da Subida (G-028): meio da manhã, céu azul forte. Penhascos dos dois lados, com bordas de
// ruído "ridged" (1 − |ruído|, cristas afiadas) em três camadas de parallax, e o mar lá embaixo,
// que vai sumindo enquanto Ícaro sobe. Gaivotas distantes em V.
shader_type canvas_item;

uniform float subida = 0.0;
uniform float lado_do_sol = -1.0;
uniform float aspecto = 1.7778;
uniform float parallax = 1.0;
uniform float altura_da_fase = 180.0;

float aleatorio(float x) { return fract(sin(x * 127.1) * 43758.5453); }
float ruido(float x) {
	float i = floor(x); float f = fract(x);
	return mix(aleatorio(i), aleatorio(i + 1.0), f * f * (3.0 - 2.0 * f));
}
float cristas(float y) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * (1.0 - abs(ruido(y) * 2.0 - 1.0)); y *= 2.1; a *= 0.5; }
	return v;
}

void fragment() {
	vec2 uv = UV;
	float x = uv.x * aspecto;
	float dia = clamp(subida / altura_da_fase, 0.0, 1.0);
	vec3 topo = mix(vec3(0.2, 0.45, 0.92), vec3(0.16, 0.42, 0.95), dia);
	vec3 horizonte = vec3(0.8, 0.9, 1.0);
	vec3 cor = mix(topo, horizonte, smoothstep(0.0, 1.0, uv.y));
	vec2 sol = vec2(lado_do_sol < 0.0 ? 0.3 : 0.7, 0.06) * vec2(aspecto, 1.0);
	float d = distance(vec2(x, uv.y), sol);
	cor += vec3(1.0, 0.92, 0.7) * exp(-d * 2.0) * 0.5;
	cor = mix(cor, vec3(1.0, 0.98, 0.9), smoothstep(0.085, 0.075, d));
	float desce = subida * parallax;

	// O mar lá embaixo, que some com a subida.
	float base_mar = 0.8 + desce * 0.0025;
	if (uv.y > base_mar) {
		vec3 mar = mix(vec3(0.2, 0.45, 0.7), vec3(0.12, 0.3, 0.55), smoothstep(base_mar, base_mar + 0.2, uv.y));
		float brilho = step(0.85, ruido(x * 60.0 + floor(TIME * 2.0) * 5.0 + uv.y * 200.0)) * 0.3;
		cor = mix(mar + brilho, horizonte, 0.35);
	}

	// Gaivotas em V, longe.
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		vec2 g = vec2(fract(0.2 + fi * 0.31 + TIME * 0.01) * aspecto, 0.25 + 0.08 * fi + desce * 0.001);
		vec2 q = vec2(x, uv.y) - g;
		if (abs(q.y + abs(q.x) * 0.5) < 0.002 && abs(q.x) < 0.012) cor = vec3(0.25, 0.3, 0.4);
	}

	// Penhascos: três camadas, as de perto mais escuras, mais largas e descendo mais rápido.
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float y = uv.y - desce * (0.002 + 0.003 * fi);
		float largura = 0.035 + 0.03 * fi + 0.05 * cristas(y * (3.0 + fi) + fi * 13.0);
		float bx = min(uv.x, 1.0 - uv.x);
		if (bx < largura) {
			vec3 rocha = mix(vec3(0.74, 0.64, 0.56), vec3(0.5, 0.4, 0.34), fi / 2.0);
			float veio = step(0.8, ruido(y * 25.0 + fi * 7.0)) * 0.04;
			cor = mix(rocha - veio, horizonte, 0.5 - 0.15 * fi);
			if (bx > largura - 0.006) cor *= 0.8;
		}
	}
	COLOR = vec4(cor, 1.0);
}
