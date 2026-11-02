// Fundo do Céu (G-028): meio-dia ofuscante. O Sol enorme no alto, raios radiais (soma de faixas
// angulares animadas) e o ar tremendo de calor: as coordenadas da tela são deslocadas por ondas
// senoidais antes de desenhar (distorção de UV), mais forte perto do Sol. Fiapos de nuvem lá
// embaixo descem com a subida. Tudo puxa para o branco-dourado, que o bloom faz brilhar.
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

void fragment() {
	float meio_dia = clamp(subida / altura_da_fase, 0.0, 1.0);
	vec2 sol = vec2(lado_do_sol < 0.0 ? 0.36 : 0.64, -0.02);
	// Calor: desloca o UV com ondas, mais perto do Sol.
	vec2 uv = UV;
	float perto = exp(-distance(uv, sol) * 2.0);
	uv.x += sin(uv.y * 60.0 + TIME * 3.0) * 0.003 * (0.4 + perto);
	uv.y += sin(uv.x * 45.0 + TIME * 2.3) * 0.002 * (0.4 + perto);
	vec2 p = vec2(uv.x * aspecto, uv.y);
	vec2 s = sol * vec2(aspecto, 1.0);
	vec3 topo = mix(vec3(0.42, 0.64, 1.0), vec3(0.9, 0.88, 0.8), meio_dia * 0.5);
	vec3 cor = mix(topo, vec3(0.98, 0.86, 0.62), smoothstep(0.0, 1.0, uv.y));
	float d = distance(p, s);
	float angulo = atan(p.y - s.y, p.x - s.x);
	float raios = 0.5 + 0.5 * sin(angulo * 18.0 + TIME * 0.4) * sin(angulo * 7.0 - TIME * 0.25);
	cor += vec3(1.0, 0.9, 0.6) * raios * exp(-d * 1.8) * (0.18 + 0.14 * meio_dia);
	cor += vec3(1.0, 0.95, 0.8) * exp(-d * 4.0) * 0.8;
	cor = mix(cor, vec3(1.0, 1.0, 0.95), smoothstep(0.2, 0.17, d));
	float desce = subida * parallax;
	for (int i = 0; i < 2; i++) {
		float fi = float(i);
		float base = 0.7 + 0.15 * fi + desce * (0.002 + 0.003 * fi);
		float fio = ruido(vec2(p.x * (2.0 + fi * 2.0) + TIME * 0.02, (uv.y - base) * 18.0));
		float faixa = smoothstep(0.03, 0.0, abs(uv.y - base - 0.03 * sin(p.x * 3.0 + fi))) * smoothstep(0.35, 0.7, fio);
		cor = mix(cor, vec3(1.0, 0.98, 0.92), faixa * 0.8);
	}
	COLOR = vec4(min(cor, vec3(1.15)), 1.0);
}
