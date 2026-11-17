shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_add, depth_draw_never;
// A LUZ do Senhor do Sol (veja senhor_do_sol.gdshaderinc): o halo em volta de cada parte, o
// brilho branco do aviso (na própria fonte, estilo Radiance) e o corpo de luz atrás da arena.
// Aditiva e em HDR (passa do limiar do glow da cena): quem faz o brilho é o bloom, não um
// quadrado pintado. Tudo cai a zero em círculo bem antes da borda da malha (sem_borda): nenhum
// brilho mostra a borda reta. `intensidade` já vem reduzida com "menos clarões".

#include "res://assets/shaders/senhor_do_sol.gdshaderinc"

uniform float intensidade = 1.0;

void fragment() {
	vec2 p = ponto_da_forma(UV);
	float t = TIME;
	vec3 soma = vec3(0.0);
	float vivo = 1.0 - caida;
	if (forma == 3) {
		// o corpo de luz: cabeça, ombros e peito, um brilho grande e macio, sem contorno
		float cabeca = circulo(p - vec2(0.0, 0.5), 0.2);
		float ombros = elipse(p - vec2(0.0, 0.08), vec2(0.7, 0.28));
		float peito = elipse(p - vec2(0.0, -0.32), vec2(0.42, 0.55));
		float corpo = min(cabeca, min(ombros, peito));
		float raios = 0.5 + 0.5 * sin(atan(p.y - 0.5, p.x) * 14.0 + t * 0.4);
		float halo = exp(-max(corpo, 0.0) * 5.5) * (0.6 + 0.4 * respira);
		float miolo = (1.0 - smoothstep(-0.25, 0.05, corpo)) * (0.55 + 0.1 * sin(t * 0.8));
		float coroa = exp(-abs(length(p - vec2(0.0, 0.5)) - 0.34) * 9.0) * raios;
		soma = ouro.rgb * halo * 0.13 + ouro_claro.rgb * miolo * 0.2 + ouro_claro.rgb * coroa * 0.16;
		soma *= vivo * 0.4 + 0.6 * (1.0 - caida * 0.6);
	} else {
		vec3 cor;
		vec4 o;
		float de_bronze;
		float d = desenho(p, t, cor, o, de_bronze);
		float fora = max(d, 0.0);
		// o halo dourado em volta (perto, forte; longe, macio) e um pouco de luz dentro
		float perto = exp(-fora * 14.0) * 0.55;
		float longe = exp(-fora * 3.0) * (0.28 + 0.12 * respira);
		float miolo = dentro(d) * (1.0 - de_bronze) * 0.12;
		soma = (ouro.rgb * longe + ouro_claro.rgb * (perto + miolo)) * vivo;
		// o aviso: a fonte acende em branco e pulsa (sem linha no caminho)
		float pulso = 0.75 + 0.25 * sin(t * 18.0);
		soma += luz.rgb * (exp(-fora * 5.0) * 1.1 + dentro(d) * 0.35) * aviso * pulso;
		// o olho aberto brilha um pouco mais (é ele que ataca)
		soma += luz.rgb * o.a * clamp(abertura, 0.0, 1.0) * 0.25 * vivo;
	}
	ALBEDO = soma * intensidade * sem_borda(p);
	ALPHA = 1.0;
}
