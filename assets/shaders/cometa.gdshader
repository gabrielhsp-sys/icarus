shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix, depth_draw_never;
// Bola de fogo em forma de cometa (decisão H de 2026-11-16): sem disco chapado. Uma malha de
// `tamanho` metros, com a cabeça na frente (+x) e o rastro atrás. Cabeça: núcleo branco, depois
// laranja, borda que some no transparente. Rastro: afina e esfria para trás, com tremor; brasas
// pequenas soltam do rastro e ficam para trás piscando. Tudo no shader (nenhum sorteio na CPU).
// Cores de scripts/paleta.gd (passadas pelo Cometa).

uniform vec4 nucleo : source_color = vec4(1.0, 0.988, 0.957, 1.0);
uniform vec4 fogo : source_color = vec4(0.941, 0.459, 0.165, 1.0);
uniform vec4 borda : source_color = vec4(0.847, 0.216, 0.122, 1.0);
uniform vec2 tamanho = vec2(1.8, 0.8);   // metros (x ao longo do voo)
uniform float raio = 0.3;                // metros da cabeça
uniform float semente = 0.0;
uniform float forca = 1.0;               // 0 a 1: nascendo (o orbe cresce no aviso)

float sorteio(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorteio(i), sorteio(i + vec2(1.0, 0.0)), f.x),
		mix(sorteio(i + vec2(0.0, 1.0)), sorteio(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 m = (UV - vec2(0.5)) * tamanho;            // metros a partir do meio da malha
	m.y = -m.y;
	vec2 cabeca = vec2(tamanho.x * 0.5 - raio * 1.25, 0.0);
	vec2 rel = m - cabeca;
	float t = TIME * 1.0 + semente * 13.0;
	// cabeça: núcleo branco, laranja, borda transparente (com chama tremendo na borda)
	float tremor = (ruido(vec2(atan(rel.y, rel.x) * 2.0, t * 6.0)) - 0.5) * 0.18 * raio;
	float r = length(rel) / max(raio + tremor, 0.001);
	float a_cabeca = 1.0 - smoothstep(0.75, 1.0, r);
	float branco = 1.0 - smoothstep(0.18, 0.5, r);
	// rastro: atrás da cabeça, afinando e sumindo
	float atras = max(-rel.x, 0.0);
	float comprimento = tamanho.x - raio * 2.5;
	float fracao = clamp(atras / max(comprimento, 0.001), 0.0, 1.0);
	float meia = raio * mix(0.95, 0.12, fracao);
	float ondula = (ruido(vec2(atras * 4.0 - t * 9.0, m.y * 3.0)) - 0.5) * 0.35 * raio;
	float lado = abs(m.y + ondula) / max(meia, 0.001);
	float a_rastro = (1.0 - smoothstep(0.55, 1.0, lado)) * (1.0 - smoothstep(0.35, 1.0, fracao)) * step(0.0, -rel.x) * 0.85;
	// brasas: pontinhos que soltam do rastro, para trás, piscando
	float brasas = 0.0;
	for (int i = 0; i < 5; i++) {
		float fi = float(i);
		float vida = fract(t * 0.9 + fi * 0.21 + semente);
		vec2 p = cabeca + vec2(-raio * 0.6 - vida * comprimento * 1.1, (sorteio(vec2(fi, floor(t * 0.9 + fi * 0.21 + semente))) - 0.5) * raio * 1.6 * (0.4 + vida));
		float d = length(m - p) / (raio * 0.13);
		brasas += (1.0 - smoothstep(0.4, 1.0, d)) * (1.0 - vida) * (0.6 + 0.4 * sin(t * 30.0 + fi * 7.0));
	}
	float alfa = max(a_cabeca, max(a_rastro, clamp(brasas, 0.0, 1.0)));
	vec3 cor_do_rastro = mix(fogo.rgb, borda.rgb, smoothstep(0.2, 0.9, fracao));
	vec3 cor = mix(cor_do_rastro, fogo.rgb, a_cabeca);
	cor = mix(cor, nucleo.rgb, branco);
	cor = mix(cor, mix(nucleo.rgb, fogo.rgb, 0.4), clamp(brasas, 0.0, 1.0) * (1.0 - a_cabeca));
	ALBEDO = cor;
	ALPHA = clamp(alfa, 0.0, 1.0) * forca;
}
