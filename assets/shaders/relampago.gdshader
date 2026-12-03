shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled, blend_add;
// O relâmpago de Zeus (tempestade da subida, 2026-11-17): uma fita ao longo do traço do raio,
// com miolo quase branco, corpo azul do Egeu e um brilho largo que some ANTES da beira da fita
// (sem borda reta). Aditivo e em HDR: o bloom da cena faz o resto. `forca` apaga o raio (com o
// tremeluzir do script) e `intensidade` já vem reduzida com "menos clarões".
// UV.y atravessa a fita (0 a 1); UV.x corre do céu (0) ao chão (1).

uniform vec4 miolo : source_color = vec4(0.95, 0.98, 1.0, 1.0);
uniform vec4 corpo : source_color = vec4(0.55, 0.78, 0.95, 1.0);
uniform float forca = 1.0;
uniform float intensidade = 2.0;
uniform float fina = 0.18;          // fração da fita ocupada pelo traço (o resto é brilho)

void fragment() {
	float d = abs(UV.y - 0.5) * 2.0;                  // 0 no meio, 1 na beira
	float traco = exp(-pow(d / fina, 2.0) * 2.2);
	float brilho = exp(-d * 3.4) * 0.45;
	float beira = 1.0 - smoothstep(0.6, 1.0, d);
	vec3 luz = miolo.rgb * traco * 1.6 + corpo.rgb * (traco * 0.6 + brilho);
	ALBEDO = luz * beira * forca * intensidade;
	ALPHA = 1.0;
}
