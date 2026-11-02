// Fundo da Cidade (G-028): manhã cedo, céu azul-claro com horizonte pêssego. Camadas em silhueta
// com parallax: colinas com templos ao longe, a cidade (casas de telhado de terracota em alturas
// sorteadas por bloco), os aquedutos (arcos repetidos com fract) e telhados perto. Mais longe =
// mais misturado com o horizonte (perspectiva atmosférica). "subida" = metros subidos na fase.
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

void fragment() {
	vec2 uv = UV;
	float x = uv.x * aspecto;
	float manha = clamp(subida / altura_da_fase, 0.0, 1.0);
	vec3 topo = mix(vec3(0.3, 0.5, 0.88), vec3(0.24, 0.5, 0.95), manha);
	vec3 horizonte = mix(vec3(1.0, 0.82, 0.66), vec3(0.95, 0.9, 0.82), manha);
	vec3 cor = mix(topo, horizonte, smoothstep(0.0, 0.9, uv.y));
	vec2 sol = vec2(lado_do_sol < 0.0 ? 0.28 : 0.72, 0.12 - 0.05 * manha) * vec2(aspecto, 1.0);
	float d = distance(vec2(x, uv.y), sol);
	cor += vec3(1.0, 0.8, 0.5) * exp(-d * 2.4) * 0.45;
	cor = mix(cor, vec3(1.0, 0.97, 0.88), smoothstep(0.07, 0.06, d));
	float desce = subida * parallax;

	// Colinas com templos.
	float base_c = 0.62 + desce * 0.0012;
	float colina = base_c - 0.08 * ruido(x * 1.3 + 3.0) - 0.04 * ruido(x * 4.0);
	float templo_x = fract(x * 0.45 + 0.2);
	float templo = step(0.4, templo_x) * step(templo_x, 0.6);
	float topo_templo = colina - 0.05;
	bool frontao = templo > 0.5 && uv.y > topo_templo - 0.025 * (1.0 - abs(templo_x - 0.5) / 0.1) && uv.y < topo_templo;
	bool colunas = templo > 0.5 && uv.y > topo_templo && uv.y < colina && step(0.5, fract(templo_x * 40.0)) > 0.5;
	if (uv.y > colina || frontao || colunas) cor = mix(vec3(0.62, 0.55, 0.62), horizonte, 0.5);

	// A cidade: blocos de casas, cada um com altura e telhado.
	float base_t = 0.74 + desce * 0.0022;
	float bloco = floor(x * 9.0);
	float altura = 0.05 + 0.07 * aleatorio(bloco);
	float casa = base_t - altura;
	float bx = fract(x * 9.0);
	float telhado = casa - 0.02 * (1.0 - abs(bx - 0.5) * 2.0);
	if (uv.y > telhado) {
		vec3 parede = mix(vec3(0.95, 0.88, 0.74), vec3(0.85, 0.76, 0.62), aleatorio(bloco + 7.0));
		vec3 c = uv.y < casa ? vec3(0.78, 0.36, 0.22) : parede;
		bool janela = uv.y > casa + 0.012 && uv.y < casa + 0.03 && abs(bx - 0.5) < 0.12;
		if (janela) c = vec3(0.35, 0.22, 0.18);
		cor = mix(c, horizonte, 0.3);
	}

	// Aquedutos: arcos repetidos sobre pilares.
	float base_a = 0.84 + desce * 0.0036;
	float topo_a = base_a - 0.11;
	float ax = fract(x * 3.2);
	float arco = topo_a + 0.03 + 0.06 * (1.0 - sqrt(max(0.0, 1.0 - pow((ax - 0.5) / 0.38, 2.0))));
	bool pilar = abs(ax - 0.5) > 0.38;
	if (uv.y > topo_a && (uv.y < topo_a + 0.03 || pilar || uv.y < arco) && uv.y < base_a + 0.2) {
		cor = mix(vec3(0.82, 0.7, 0.55), horizonte, 0.15);
		if (uv.y < topo_a + 0.006) cor *= 0.85;
	}

	// Perto: telhados de terracota em silhueta.
	float base_p = 0.94 + desce * 0.006;
	float px = fract(x * 1.6);
	float pb = floor(x * 1.6);
	float alto = base_p - 0.04 - 0.05 * aleatorio(pb + 3.0) - 0.04 * (1.0 - abs(px - 0.5) * 2.0);
	if (uv.y > alto) cor = mix(vec3(0.55, 0.24, 0.16), vec3(0.42, 0.2, 0.15), smoothstep(alto, alto + 0.08, uv.y));

	COLOR = vec4(cor, 1.0);
}
