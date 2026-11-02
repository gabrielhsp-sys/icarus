// Fundo das Nuvens (G-028): fim da manhã, azul profundo no alto, e um mar de nuvens embaixo.
// As nuvens são fBm 2D com distorção de domínio (o ruído desloca as coordenadas de outro ruído),
// em três camadas que descem em ritmos diferentes; a borda de cada nuvem clareia do lado do Sol.
shader_type canvas_item;

uniform float subida = 0.0;
uniform float lado_do_sol = -1.0;
uniform float aspecto = 1.7778;
uniform float parallax = 1.0;
uniform float altura_da_fase = 180.0;

float aleatorio(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ruido(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(aleatorio(i), aleatorio(i + vec2(1, 0)), u.x), mix(aleatorio(i + vec2(0, 1)), aleatorio(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * ruido(p); p *= 2.02; a *= 0.5; }
	return v;
}
float nuvem(vec2 p) {
	vec2 q = vec2(fbm(p + vec2(0.0, TIME * 0.01)), fbm(p + vec2(5.2, 1.3)));
	return fbm(p + 1.6 * q);
}

void fragment() {
	vec2 uv = UV;
	vec2 p = vec2(uv.x * aspecto, uv.y);
	float dia = clamp(subida / altura_da_fase, 0.0, 1.0);
	vec3 topo = mix(vec3(0.12, 0.32, 0.85), vec3(0.1, 0.28, 0.82), dia);
	vec3 horizonte = vec3(0.86, 0.93, 1.0);
	vec3 cor = mix(topo, horizonte, smoothstep(0.0, 0.8, uv.y));
	vec2 sol = vec2(lado_do_sol < 0.0 ? 0.3 : 0.7, 0.05) * vec2(aspecto, 1.0);
	float d = distance(p, sol);
	cor += vec3(1.0, 0.95, 0.8) * exp(-d * 1.8) * 0.6;
	cor = mix(cor, vec3(1.0, 1.0, 0.95), smoothstep(0.095, 0.085, d));
	float desce = subida * parallax;
	vec2 luz = normalize(vec2(lado_do_sol < 0.0 ? -1.0 : 1.0, -1.0));
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float base = 0.45 + 0.15 * fi + desce * (0.0015 + 0.0025 * fi);
		vec2 q = p * vec2(1.5 + fi, 3.0 + fi) + vec2(fi * 7.0, -desce * 0.01);
		float n = nuvem(q);
		float corpo = smoothstep(0.45, 0.6, n + (uv.y - base) * 2.5);
		float borda = clamp(nuvem(q + luz * 0.05) - n, 0.0, 1.0) * 4.0;
		vec3 branco = mix(vec3(0.8, 0.85, 0.95), vec3(1.0), 0.6 + 0.4 * borda) - fi * 0.04;
		cor = mix(cor, mix(branco, horizonte, 0.3 - 0.1 * fi), corpo);
	}
	COLOR = vec4(cor, 1.0);
}
