shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// Riscos de vento (corrente de vento, 2026-11-17): a mesma linguagem da ventania, riscos brancos
// longos e finos correndo no sentido do vento, aqui para cima. Em shader, junto das partículas de
// sempre, para a corrente ler cheia como a ventania sem mexer no sorteio da subida. Some nas
// beiradas e nas pontas da malha (sem borda reta). UV.y = 0 no topo.

uniform vec4 cor : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float velocidade = 8.0;     // metros por segundo
uniform vec2 tamanho = vec2(2.0, 7.0);
uniform float colunas = 9.0;

float sorteio(float n) { return fract(sin(n * 91.345) * 47453.21); }

void fragment() {
	vec2 m = vec2(UV.x * tamanho.x, (1.0 - UV.y) * tamanho.y);   // metros, y para cima
	float coluna = floor(UV.x * colunas);
	float dentro = fract(UV.x * colunas) - 0.5;
	float s = sorteio(coluna + 1.0);
	float largura = 0.05 / (tamanho.x / colunas);              // 5 cm, em fração da coluna
	float fio = 1.0 - smoothstep(largura * 0.4, largura, abs(dentro + (s - 0.5) * 0.5));
	float passo = 2.6 + s * 1.6;                                 // um risco a cada isto de altura
	float y = m.y - TIME * velocidade * (0.85 + 0.3 * s) - s * 7.0;
	float fase = fract(y / passo);
	float risco = smoothstep(0.0, 0.08, fase) * (1.0 - smoothstep(0.45, 0.62, fase));
	float beira = smoothstep(0.0, 0.15, UV.x) * smoothstep(0.0, 0.15, 1.0 - UV.x);
	float pontas = smoothstep(0.0, 0.12, UV.y) * smoothstep(0.0, 0.18, 1.0 - UV.y);
	ALBEDO = cor.rgb;
	ALPHA = fio * risco * beira * pontas * 0.7 * cor.a;
}
