shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled, blend_mix;
// O aviso de ataque dos inimigos (G-032): uma malha de 1 × 1 esticada por LinhaDeAviso (x ao
// longo do caminho, y na largura). Fina: traços que correm para o alvo e viram um risco inteiro
// quando a mira trava. Larga (a faixa do grifo): borda marcada, miolo translúcido e setas.
// forma = 1 desenha a marca do alvo (um anel). Sem teste de profundidade: aparece na frente de
// plataformas e do fundo.

uniform vec4 cor : source_color = vec4(0.86, 0.2, 0.12, 1.0);
uniform vec4 cor_da_borda : source_color = vec4(0.5, 0.06, 0.04, 1.0);
uniform float comprimento = 1.0;      // metros
uniform float largura = 0.07;         // metros
uniform float travada = 0.0;          // 0 = seguindo o alvo, 1 = travada
uniform int forma = 0;                // 0 = linha ou faixa, 1 = marca do alvo
uniform float passo = 0.8;            // metros de um traço mais o vão
uniform float velocidade = 4.0;       // m/s com que os traços correm para o alvo

void fragment() {
	float alfa = 0.0;
	vec3 tinta = cor.rgb;
	if (forma == 1) {
		float raio = length(UV - vec2(0.5)) * 2.0;
		float anel = smoothstep(0.62, 0.7, raio) * (1.0 - smoothstep(0.92, 1.0, raio));
		float miolo = (1.0 - smoothstep(0.12, 0.2, raio)) * travada;
		alfa = max(anel, miolo);
		tinta = mix(cor_da_borda.rgb, cor.rgb, smoothstep(0.7, 0.8, raio) * (1.0 - smoothstep(0.84, 0.92, raio)) + miolo);
	} else {
		float ao_longo = UV.x * comprimento;
		float de_lado = abs(UV.y - 0.5) * largura;
		float meia = largura * 0.5;
		float corpo = 1.0 - smoothstep(meia - 0.012, meia, de_lado);
		float fase = fract((ao_longo + de_lado) / passo - TIME * velocidade / passo);
		float traco = smoothstep(0.0, 0.08, fase) * (1.0 - smoothstep(0.66, 0.74, fase));
		if (largura < 0.5) {
			alfa = corpo * mix(traco, 1.0, travada);
			// miolo claro e beirada escura, para ler sobre céu claro e sobre pedra
			tinta = mix(cor.rgb, cor_da_borda.rgb, smoothstep(meia * 0.45, meia * 0.85, de_lado));
		} else {
			float beira = smoothstep(meia - 0.1, meia - 0.07, de_lado);
			alfa = corpo * max(beira, 0.16 + 0.3 * traco);
			tinta = mix(cor.rgb, cor_da_borda.rgb, beira * 0.5);
		}
	}
	ALBEDO = tinta;
	ALPHA = clamp(alfa, 0.0, 1.0) * cor.a;
}
