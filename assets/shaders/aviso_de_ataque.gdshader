shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled, blend_mix;
// O aviso de ataque dos inimigos (G-032; visual de 2026-11-16): uma malha de 1 × 1 esticada por
// LinhaDeAviso (x ao longo do caminho, y na largura). Cores da paleta: vermelhão é perigo e o
// contorno é o nanquim da cerâmica, para ler sobre céu claro e sobre pedra.
// Linha fina: afina no inimigo e abre no alvo, com pontas de seta que correm para o alvo; quando
// a mira trava, vira um risco cheio com miolo claro que pulsa.
// Faixa larga (a investida do grifo): beiradas marcadas, miolo translúcido e chevrons.
// forma = 1 é a marca do alvo: um anel com quatro dentes que fecham conforme o aviso avança.
// Sem teste de profundidade: aparece na frente de plataformas e do fundo.

uniform vec4 cor : source_color = vec4(0.847, 0.216, 0.122, 1.0);
uniform vec4 cor_da_borda : source_color = vec4(0.141, 0.075, 0.059, 1.0);
uniform vec4 cor_quente : source_color = vec4(0.965, 0.914, 0.788, 1.0);
uniform float comprimento = 1.0;      // metros
uniform float largura = 0.07;         // metros
uniform float travada = 0.0;          // 0 = seguindo o alvo, 1 = travada
uniform float progresso = 0.0;        // 0 = o aviso começou, 1 = o ataque sai
uniform int forma = 0;                // 0 = linha ou faixa, 1 = marca do alvo
uniform float passo = 0.9;            // metros entre duas setas
uniform float velocidade = 5.0;       // m/s com que as setas correm para o alvo

float seta(float ao_longo, float de_lado_rel) {
	// uma ponta de seta (chevron) por passo, apontando para +x
	float f = fract(ao_longo / passo - TIME * velocidade / passo);
	float v = f - (1.0 - abs(de_lado_rel)) * 0.35;
	return smoothstep(0.0, 0.05, v) * (1.0 - smoothstep(0.16, 0.22, v));
}

void fragment() {
	float alfa = 0.0;
	vec3 tinta = cor.rgb;
	float pulso = 0.5 + 0.5 * sin(TIME * 22.0);
	if (forma == 1) {
		vec2 c = UV - vec2(0.5);
		float raio = length(c) * 2.0;
		float angulo = atan(c.y, c.x);
		// anel com contorno de nanquim
		float anel = smoothstep(0.6, 0.66, raio) * (1.0 - smoothstep(0.86, 0.92, raio));
		float contorno = smoothstep(0.54, 0.6, raio) * (1.0 - smoothstep(0.92, 0.98, raio));
		// quatro dentes que fecham do anel para o centro com o progresso
		float dentro = mix(0.55, 0.18, clamp(progresso, 0.0, 1.0));
		float dente = (1.0 - smoothstep(0.08, 0.14, abs(sin(angulo * 2.0 + 0.785))))
			* smoothstep(dentro - 0.02, dentro + 0.02, raio) * (1.0 - smoothstep(0.6, 0.64, raio));
		float miolo = (1.0 - smoothstep(0.14, 0.22, raio)) * travada;
		alfa = max(max(contorno, dente), miolo);
		tinta = mix(cor_da_borda.rgb, cor.rgb, max(anel, dente));
		tinta = mix(tinta, cor_quente.rgb, miolo * (0.6 + 0.4 * pulso));
	} else {
		float ao_longo = UV.x * comprimento;
		float de_lado = abs(UV.y - 0.5) * largura;
		if (largura < 0.5) {
			// afina perto do inimigo (40%) e abre no alvo
			float meia = largura * 0.5 * mix(0.4, 1.0, smoothstep(0.0, min(2.5, comprimento), ao_longo));
			float rel = de_lado / max(meia, 0.001);
			float corpo = 1.0 - smoothstep(0.9, 1.0, rel);
			float nucleo = 1.0 - smoothstep(0.5, 0.62, rel);
			float setas = seta(ao_longo, rel) * nucleo;
			float base = mix(0.7, 1.0, travada);
			alfa = corpo * max(base, setas);
			tinta = mix(cor_da_borda.rgb, cor.rgb, nucleo);
			tinta = mix(tinta, cor_quente.rgb, max(setas * (1.0 - travada) * 0.8, travada * nucleo * (1.0 - smoothstep(0.0, 0.3, rel)) * (0.5 + 0.5 * pulso)));
		} else {
			float meia = largura * 0.5;
			float corpo = 1.0 - smoothstep(meia - 0.02, meia, de_lado);
			float beira = smoothstep(meia - 0.12, meia - 0.08, de_lado);
			float setas = seta(ao_longo, de_lado / meia);
			alfa = corpo * max(beira, 0.14 + 0.36 * setas);
			tinta = mix(cor.rgb, cor_da_borda.rgb, smoothstep(meia - 0.05, meia - 0.02, de_lado));
		}
	}
	ALBEDO = tinta;
	ALPHA = clamp(alfa, 0.0, 1.0) * cor.a;
}
