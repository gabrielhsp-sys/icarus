// O chefe Sol (docs/REWORK.md: "feito quase todo de shader: coroa, distorção, raios de luz"). Um
// quadrado de frente para a câmera: o disco, a coroa de chamas (ruído em coordenadas polares,
// animado), os raios e um olho que se abre quando o Sol olha. `raiva` (0 a 1) esquenta a cor de
// ato em ato; `ferido` pisca a cada flechada; `exausto` apaga a coroa depois da supernova.
// As cores vêm de scripts/paleta.gd. Sem textura.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix;

uniform vec3 miolo : source_color = vec3(1.0, 0.87, 0.54);
uniform vec3 disco : source_color = vec3(0.94, 0.7, 0.2);
uniform vec3 chama : source_color = vec3(0.94, 0.46, 0.16);
uniform vec3 brasa : source_color = vec3(0.85, 0.22, 0.12);
uniform vec3 pupila : source_color = vec3(0.11, 0.07, 0.07);
uniform float raiva = 0.0;
uniform float ferido = 0.0;
uniform float exausto = 0.0;
uniform float olho = 0.0;        // 0 = fechado, 1 = o Sol está olhando
uniform float brilho = 1.0;      // a supernova passa de 1 (HDR: brilha no bloom)
// Sun Lord (2026-11-16): o núcleo. Coroa de raios girando (star_09 da Kenney, CC0) e a casca de
// bronze fechada sobre o disco enquanto o núcleo não leva dano.
uniform sampler2D tex_coroa : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 casca : source_color = vec3(0.7, 0.45, 0.17);
uniform float fechado = 0.0;     // 1 = a casca cobre o disco

float sorteio(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorteio(i), sorteio(i + vec2(1.0, 0.0)), f.x), mix(sorteio(i + vec2(0.0, 1.0)), sorteio(i + vec2(1.0, 1.0)), f.x), f.y);
}

float flocos(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * ruido(p);
		p = p * 2.07 + vec2(7.3, 1.9);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	p.y = -p.y;
	float r = length(p);
	float angulo = atan(p.y, p.x);
	float vivo = 1.0 - exausto;
	// Distorção de calor: a borda do disco treme.
	float tremor = (flocos(vec2(angulo * 3.0, TIME * 0.9)) - 0.5) * 0.03 * vivo;
	float raio = 0.4 + tremor;
	// Coroa: línguas de fogo que saem do disco, em coordenadas polares.
	float linguas = flocos(vec2(angulo * 2.6 + sin(TIME * 0.4) * 0.6, r * 3.2 - TIME * (0.9 + raiva)));
	float alcance = raio + (0.2 + 0.2 * raiva) * linguas * vivo + 0.03;
	float coroa = smoothstep(alcance, alcance - 0.12, r) * step(raio - 0.02, r);
	// Raios: faixas angulares que giram devagar.
	float raios = smoothstep(0.55, 0.95, sin(angulo * 9.0 + TIME * 0.35) * 0.5 + 0.5) * exp(-max(r - raio, 0.0) * 3.2) * vivo;
	// Coroa de raios: duas cópias da estrela girando em sentidos opostos.
	float giro_a = TIME * 0.25;
	float giro_b = -TIME * 0.17 + 0.4;
	vec2 qa = vec2(cos(giro_a) * p.x - sin(giro_a) * p.y, sin(giro_a) * p.x + cos(giro_a) * p.y) * 0.5 + 0.5;
	vec2 qb = vec2(cos(giro_b) * p.x - sin(giro_b) * p.y, sin(giro_b) * p.x + cos(giro_b) * p.y) * 0.62 + 0.5;
	float estrela = (texture(tex_coroa, qa).r + texture(tex_coroa, qb).r * 0.7) * vivo * step(raio - 0.02, r);
	raios = max(raios, estrela * 0.85);

	vec3 quente = mix(chama, brasa, raiva * 0.75);
	vec3 cor = mix(disco, miolo, smoothstep(raio, 0.0, r));
	cor = mix(cor, mix(disco, quente, 0.4 + 0.4 * raiva), smoothstep(raio * 0.55, raio, r) * 0.6);
	float alfa = smoothstep(raio + 0.008, raio - 0.008, r);
	// fora do disco: coroa e raios
	vec3 fora = mix(quente, disco, smoothstep(alcance - 0.02, raio, r));
	cor = mix(fora, cor, alfa);
	alfa = max(alfa, max(coroa * 0.95, raios * 0.45));

	// O olho: uma amêndoa escura que se abre na horizontal, com a íris em brasa.
	float abertura = olho * 0.13;
	float amendoa = step(abs(p.y), abertura * (1.0 - smoothstep(0.0, 0.3, abs(p.x)) ));
	float iris = step(length(p / vec2(1.0, 1.0)), min(abertura * 0.9, 0.11));
	cor = mix(cor, pupila, amendoa * step(0.001, olho));
	cor = mix(cor, brasa, iris * amendoa);
	cor = mix(cor, pupila, step(length(p), min(abertura * 0.4, 0.045)) * amendoa);

	// A casca de bronze: gomos sobre o disco, o olho fica por baixo.
	float dc = r / (raio * 0.98);
	float na_casca = (1.0 - smoothstep(0.96, 1.0, dc)) * fechado;
	float gomos = 0.5 + 0.5 * cos(angulo * 8.0);
	vec3 tinta_da_casca = casca * (0.7 + 0.3 * gomos) * (0.75 + 0.45 * (1.0 - dc));
	tinta_da_casca = mix(tinta_da_casca, pupila, smoothstep(0.9, 0.97, dc) + (1.0 - smoothstep(0.0, 0.05, abs(sin(angulo * 4.0)) * dc)) * 0.5);
	cor = mix(cor, tinta_da_casca, na_casca);

	cor = mix(cor, vec3(1.0, 0.97, 0.9), ferido * 0.75);
	cor = mix(cor, mix(cor, vec3(dot(cor, vec3(0.33))), 0.6) * 0.75, exausto);
	ALBEDO = cor * brilho;
	ALPHA = clamp(alfa, 0.0, 1.0);
}
