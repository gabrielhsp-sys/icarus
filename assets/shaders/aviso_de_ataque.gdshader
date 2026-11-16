shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled, blend_mix;
// O aviso de ataque dos inimigos (G-032; desenho da decisão F de 2026-11-16): uma malha de 1 × 1
// esticada por LinhaDeAviso (x ao longo do caminho, y na largura). A malha é mais larga que a
// linha (MARGEM) para caber o halo.
// Linha: um fio fino e contínuo, sem setas, tracejado nem segmentos. Miolo na cor (dourado
// seguindo, branco travada), um fio de nanquim que só aparece sobre fundo claro e um halo suave.
// Travada, o halo cresce e respira devagar.
// Faixa larga (a investida do grifo): miolo translúcido liso e as duas beiradas como a linha.
// forma = 1 é a marca do alvo: um ponto de luz macio (sem anel nem dentes) que fica mais forte.
// Sem teste de profundidade: aparece na frente de plataformas e do fundo.

uniform vec4 cor : source_color = vec4(0.941, 0.698, 0.196, 1.0);
uniform vec4 cor_da_borda : source_color = vec4(0.141, 0.075, 0.059, 1.0);
uniform float comprimento = 1.0;      // metros
uniform float largura = 0.07;         // metros: a largura do fio (ou da faixa)
uniform float travada = 0.0;          // 0 = seguindo o alvo, 1 = travada
uniform float progresso = 0.0;        // 0 = o aviso começou, 1 = o ataque sai
uniform int forma = 0;                // 0 = linha ou faixa, 1 = marca do alvo

const float MARGEM = 5.0;             // a malha da linha tem MARGEM × a largura do fio (halo)

void fragment() {
	float alfa = 0.0;
	vec3 tinta = cor.rgb;
	float respira = 0.5 + 0.5 * sin(TIME * 7.0);
	if (forma == 1) {
		float r = length(UV - vec2(0.5)) * 2.0;
		float miolo = 1.0 - smoothstep(0.12, 0.2, r);
		float halo = exp(-r * r * 6.0) * mix(0.35, 0.7, progresso) * (1.0 + 0.3 * travada * respira);
		alfa = max(miolo, halo);
		tinta = mix(cor.rgb, vec3(1.0), miolo * 0.5);
	} else {
		float de_lado = abs(UV.y - 0.5);           // 0 no meio, 0,5 na beira da malha
		if (largura < 0.5) {
			float d = de_lado * MARGEM;             // em larguras do fio a partir do meio
			float fio = 1.0 - smoothstep(0.42, 0.5, d);
			float traco = (1.0 - smoothstep(0.62, 0.72, d)) * (1.0 - fio);
			float halo = exp(-d * d * mix(1.6, 0.9, travada)) * mix(0.28, 0.5, travada) * (1.0 + 0.25 * travada * respira);
			// as pontas não terminam em quina: somem em 6 cm
			float pontas = smoothstep(0.0, 0.06, UV.x * comprimento) * smoothstep(0.0, 0.06, (1.0 - UV.x) * comprimento);
			alfa = max(fio, max(traco * 0.55, halo)) * pontas;
			tinta = mix(cor.rgb, cor_da_borda.rgb, traco);
			tinta = mix(tinta, cor.rgb, halo * (1.0 - fio) * (1.0 - traco));
		} else {
			float meia = largura * 0.5;
			float metros = de_lado * largura;       // a faixa não tem margem de halo
			float beira = smoothstep(meia - 0.09, meia - 0.05, metros) * (1.0 - smoothstep(meia - 0.02, meia, metros));
			float corpo = 1.0 - smoothstep(meia - 0.02, meia, metros);
			alfa = corpo * max(beira, mix(0.12, 0.22, progresso) + 0.1 * travada);
			tinta = cor.rgb;
		}
	}
	ALBEDO = tinta;
	ALPHA = clamp(alfa, 0.0, 1.0) * cor.a;
}
