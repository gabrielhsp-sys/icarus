// Fundo de luz e sombra: um plano atrás do jogo que mostra onde a luz do Sol bate e onde há
// sombra, com raios de luz que correm na direção do Sol. A sombra vem do shadow map da luz
// direcional (em tempo real), pelo ATTENUATION do light(): onde as caixas de FazSombra (uma por cobertura, só no chefe) tapam o
// Sol, o fundo escurece; onde não tapam, clareia. Só a luz do Sol alcança este plano (camada 11).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_disabled, ambient_light_disabled, fog_disabled;

uniform vec4 cor_da_luz : source_color = vec4(1.0, 0.86, 0.55, 1.0);
uniform vec4 cor_da_sombra : source_color = vec4(0.12, 0.08, 0.28, 1.0);
uniform float opacidade = 0.3;          // quanto o fundo puxa para a luz ou para a sombra
uniform float forca_dos_raios = 0.6;    // 0 = luz lisa
uniform float olhar = 0.0;              // 0 calmo, 1 no fim do aviso, mais na explosão (HDR, brilha no bloom)
uniform vec2 rumo_ao_sol = vec2(-0.42, 0.91);
uniform bool depurar = false;           // branco = luz, preto = sombra (menu de teste e sonda)

varying vec2 no_mundo;

void vertex() {
	no_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xy;
}

void fragment() {
	vec2 de_lado = vec2(rumo_ao_sol.y, -rumo_ao_sol.x);
	float s = dot(no_mundo, de_lado);
	float ao_longo = dot(no_mundo, rumo_ao_sol);
	// Raios: faixas finas na direção do Sol, que andam devagar e mudam ao longo do comprimento.
	float faixas = 0.5 + 0.5 * sin(s * 1.9 + TIME * 0.35) * sin(s * 0.71 - TIME * 0.21 + 1.3);
	faixas *= 0.75 + 0.25 * sin(ao_longo * 0.15 + s * 0.3 - TIME * 0.5);
	float raios = mix(1.0, 0.35 + faixas * 1.3, forca_dos_raios);
	if (depurar) {
		ALBEDO = vec3(1.0);
		EMISSION = vec3(0.0);
		ALPHA = 1.0;
	} else {
		ALBEDO = cor_da_luz.rgb * raios * (1.0 + olhar * 3.0);
		EMISSION = cor_da_sombra.rgb * 0.3;
		ALPHA = opacidade * (1.0 + olhar * 0.8);
	}
}

void light() {
	// Ignora a normal: a luz corre paralela ao plano; vale só se o ponto vê o Sol (sombra).
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION;
}
