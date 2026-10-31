// Fundo de Creta: céu de amanhecer com o Sol no alto, do lado da luz, e quatro camadas de
// paisagem em silhueta (montanhas do Ida, mar, colinas com o palácio de Cnossos, oliveiras e
// ciprestes). Cada camada desce num ritmo próprio enquanto a câmera sobe (parallax): a de perto
// some primeiro, as montanhas ficam mais. As cores mais longe se misturam com o horizonte
// (perspectiva atmosférica). Tudo procedural, sem textura. "subida" = metros que a câmera subiu.
shader_type canvas_item;

uniform float subida = 0.0;
uniform float lado_do_sol = -1.0;
uniform float aspecto = 1.7778;
uniform float parallax = 1.0;            // 0 = camadas paradas
uniform float altura_da_fase = 270.0;    // o céu clareia até o fim de Creta

float ruido(float x) {
	float i = floor(x);
	float f = fract(x);
	float a = fract(sin(i * 127.1) * 43758.5453);
	float b = fract(sin((i + 1.0) * 127.1) * 43758.5453);
	return mix(a, b, f * f * (3.0 - 2.0 * f));
}

float relevo(float x) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * ruido(x);
		x *= 2.03;
		a *= 0.5;
	}
	return v;
}

// Mistura a cor da camada com o horizonte (névoa), mais quanto mais longe.
vec3 longe(vec3 cor, vec3 horizonte, float quanto) {
	return mix(cor, horizonte, quanto);
}

void fragment() {
	vec2 uv = UV;
	float x = uv.x * aspecto;
	float dia = clamp(subida / altura_da_fase, 0.0, 1.0);

	// Céu: violeta no alto, rosa no meio, dourado no horizonte; clareia para o dia ao subir.
	vec3 topo = mix(vec3(0.24, 0.18, 0.46), vec3(0.28, 0.48, 0.88), dia);
	vec3 meio = mix(vec3(0.96, 0.56, 0.52), vec3(0.62, 0.76, 0.98), dia);
	vec3 horizonte = mix(vec3(1.0, 0.8, 0.5), vec3(0.95, 0.9, 0.8), dia);
	vec3 cor = uv.y < 0.5 ? mix(topo, meio, smoothstep(0.0, 0.5, uv.y)) : mix(meio, horizonte, smoothstep(0.5, 0.95, uv.y));

	// O Sol: no alto, do lado de onde vem a luz (o mesmo das sombras), com halo.
	vec2 sol = vec2(lado_do_sol < 0.0 ? 0.3 : 0.7, 0.09) * vec2(aspecto, 1.0);
	float d = distance(vec2(x, uv.y), sol);
	cor += vec3(1.0, 0.72, 0.42) * exp(-d * 2.2) * 0.55;
	cor = mix(cor, vec3(1.0, 0.97, 0.86), smoothstep(0.075, 0.065, d));

	// Nuvens finas de amanhecer, em faixas.
	float faixa = smoothstep(0.55, 0.85, relevo(x * 1.5 + TIME * 0.01 + floor(uv.y * 14.0) * 3.1)) * smoothstep(0.15, 0.3, uv.y) * smoothstep(0.55, 0.35, uv.y);
	cor = mix(cor, vec3(1.0, 0.75, 0.68), faixa * 0.35 * (1.0 - dia * 0.6));

	float desce = subida * parallax;

	// Montanhas do Ida, lá longe.
	float base_m = 0.6 + desce * 0.0011;
	float crista = base_m - 0.2 * relevo(x * 1.1 + 4.0);
	if (uv.y > crista) {
		vec3 montanha = mix(vec3(0.58, 0.44, 0.66), vec3(0.42, 0.32, 0.55), smoothstep(crista, crista + 0.25, uv.y));
		cor = longe(montanha, horizonte, 0.45);
	}

	// O mar, com o brilho do Sol.
	float base_mar = 0.68 + desce * 0.0016;
	if (uv.y > base_mar) {
		vec3 mar = mix(vec3(0.42, 0.45, 0.72), vec3(0.24, 0.3, 0.6), smoothstep(base_mar, base_mar + 0.3, uv.y));
		float reflexo = step(0.82, ruido(x * 55.0 + floor(TIME * 3.0) * 7.0 + uv.y * 300.0)) * exp(-abs(x - sol.x) * 3.0);
		cor = longe(mar, horizonte, 0.25) + vec3(1.0, 0.85, 0.6) * reflexo * 0.5;
	}

	// Colinas com o palácio de Cnossos: terraços, telhado reto, colunas vermelhas.
	float base_c = 0.8 + desce * 0.0028;
	float colina = base_c - 0.08 * relevo(x * 2.2 + 11.0);
	float palacio_x = fract((x + 0.4) / 2.6);
	bool no_palacio = palacio_x > 0.55 && palacio_x < 0.85;
	float telhado = colina - 0.07 - step(0.7, palacio_x) * 0.035;
	if (no_palacio && uv.y > telhado && uv.y < colina + 0.02) {
		vec3 muro = vec3(0.93, 0.82, 0.62);
		float coluna = step(0.6, fract(x * 16.0)) * step(telhado + 0.014, uv.y) * step(uv.y, colina - 0.006);
		vec3 palacio = mix(muro, vec3(0.62, 0.16, 0.12), coluna);
		palacio = mix(palacio, vec3(0.3, 0.12, 0.1), step(uv.y, telhado + 0.008));
		cor = longe(palacio, horizonte, 0.2);
	} else if (uv.y > colina) {
		cor = longe(vec3(0.62, 0.48, 0.36), horizonte, 0.2);
	}

	// Perto: chão de oliveiras e ciprestes, quase em silhueta.
	float base_p = 0.92 + desce * 0.005;
	float chao = base_p - 0.04 * relevo(x * 4.0 + 20.0);
	float arvore_x = fract(x * 2.3);
	float id = floor(x * 2.3);
	float cipreste = step(0.7, ruido(id * 3.7));
	float largura = mix(0.18, 0.06, cipreste);
	float altura = mix(0.07, 0.16, cipreste) * (0.8 + 0.4 * ruido(id * 1.3));
	vec2 copa = vec2((arvore_x - 0.5) / largura, (uv.y - (chao - altura * 0.6)) / altura);
	bool na_arvore = length(copa * vec2(1.0, mix(1.6, 0.7, cipreste))) < 0.6;
	bool no_tronco = abs(arvore_x - 0.5) < 0.012 && uv.y > chao - altura * 0.4 && uv.y < chao + 0.01;
	if (uv.y > chao) {
		cor = longe(vec3(0.38, 0.3, 0.24), horizonte, 0.08);
	} else if (na_arvore) {
		cor = longe(mix(vec3(0.32, 0.38, 0.22), vec3(0.2, 0.28, 0.18), cipreste), horizonte, 0.1);
	} else if (no_tronco) {
		cor = vec3(0.3, 0.22, 0.16);
	}

	COLOR = vec4(cor, 1.0);
}
