// Raio de luz do Sun Lord (2026-11-16): a chuva de raios e os feixes. Uma malha de 1 × 1 esticada
// por LinhaDeAviso.transformacao (x ao longo do raio, da origem ao fim; y na largura). Lê como
// luz, não como imagem: miolo quase branco, corpo dourado, halo de brasa que se espalha, energia
// correndo da origem para o fim, bordas que tremem. `vida` de 0 a 1 conduz tudo:
//   0 a NASCER     o raio sai da origem e corre até o fim, ainda fino;
//   NASCER a ARDER engrossa até a largura cheia e pulsa;
//   ARDER a 1      afina e some.
// Soma luz (blend_add): sobre o céu claro vira clarão, sobre a sombra azulada fica dourado.
// Cores de scripts/paleta.gd (passadas por RaioDeLuz).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled, blend_add;

uniform vec4 miolo : source_color = vec4(1.0, 0.97, 0.88, 1.0);
uniform vec4 corpo : source_color = vec4(0.94, 0.7, 0.2, 1.0);
uniform vec4 halo : source_color = vec4(0.94, 0.46, 0.16, 1.0);
uniform float vida = 0.5;
uniform float comprimento = 10.0;   // metros
uniform float largura = 1.5;        // metros (a largura do golpe; o halo vai além dela)
uniform float intensidade = 1.4;    // >1 passa do branco no bloom

const float NASCER = 0.18;
const float ARDER = 0.7;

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
	float ao_longo = UV.x;                       // 0 na origem, 1 no fim
	float metros = ao_longo * comprimento;
	float de_lado = (UV.y - 0.5) * 2.0;          // -1 a 1 na malha (a malha é o dobro do golpe)
	// alcance: até onde a frente do raio já chegou
	float frente = smoothstep(0.0, NASCER, vida);
	float chegou = 1.0 - smoothstep(frente - 0.04, frente, ao_longo);
	// espessura: fina nascendo, cheia ardendo (com pulso), afinando no fim
	float cheia = smoothstep(NASCER * 0.6, NASCER + 0.08, vida) * (1.0 - smoothstep(ARDER, 1.0, vida));
	float pulso = 1.0 + 0.08 * sin(TIME * 38.0) * cheia;
	float meia = mix(0.08, 0.5, cheia) * pulso;   // fração da malha ocupada pelo golpe
	// a borda treme: ruído correndo junto com a energia
	float fluxo = metros * 0.9 - TIME * 14.0;
	float tremor = (ruido(vec2(fluxo, UV.y * 6.0)) - 0.5) * 0.18 * meia;
	float d = abs(de_lado) / max(meia + tremor, 0.001);
	// camadas: miolo estreito, corpo, halo largo e suave
	float m = exp(-d * d * 18.0);
	float c = exp(-d * d * 3.2);
	float h = exp(-d * 1.6) * 0.55;
	// energia: faixas claras correndo da origem para o fim
	float energia = 0.75 + 0.25 * ruido(vec2(fluxo * 0.7, 0.0)) + 0.2 * sin(fluxo * 2.0) * cheia;
	// o fim brilha (impacto) e a origem também (de onde sai)
	float pontas = exp(-pow((ao_longo - frente) * comprimento * 0.6, 2.0)) * 0.6 + exp(-metros * 1.2) * 0.4;
	float apaga = 1.0 - smoothstep(0.85, 1.0, vida);
	vec3 luz = miolo.rgb * m * 1.3 + corpo.rgb * c * energia + halo.rgb * h;
	luz += corpo.rgb * pontas * (c + h);
	// sem borda reta (2026-11-17): o halo some antes da beira da malha e as pontas somem em 0,4 m
	float beiras = 1.0 - smoothstep(0.7, 1.0, abs(de_lado));
	float extremos = smoothstep(0.0, 0.4, metros) * smoothstep(0.0, 0.4, comprimento - metros);
	ALBEDO = luz * chegou * apaga * intensidade * beiras * extremos;
	ALPHA = 1.0;
}
