// O fundo da subida inteira num shader só (G-031, Grécia estilizada; proposta G-043): o céu é um
// degradê que muda com a ALTURA, sem corte de fase, e as camadas da paisagem ficam presas ao
// mundo, cada uma com o seu parallax. De baixo para cima: o chão de Creta com o palácio e as
// oliveiras; o mar Egeu com ilhas; as montanhas ao longe; o flanco do Olimpo de um lado, com
// terraços de templos (a Cidade) e depois penhascos (a Subida); o mar de nuvens e as nuvens de
// perto (Nuvens); e, lá no alto, o céu dourado com o Sol crescendo (o Céu). As cores vêm de
// scripts/paleta.gd. Tudo procedural, sem textura. "subida" = metros que a câmera subiu.
shader_type canvas_item;

uniform float subida = 0.0;
uniform float altura_total = 900.0;
uniform float lado_do_sol = -1.0;
uniform float aspecto = 1.7778;
uniform float parallax = 1.0;            // 0 = camadas paradas
uniform float sol_extra = 0.0;           // a batalha do chefe faz o Sol crescer além da subida
uniform float eclipse = 0.0;             // a batalha do chefe: 0 = dia, 1 = noite de eclipse (decisão E)

uniform vec3 ceu_no_alto[5];
uniform vec3 ceu_no_meio[5];
uniform vec3 ceu_no_horizonte[5];
uniform vec3 terracota : source_color = vec3(0.78, 0.39, 0.24);
uniform vec3 terracota_escura : source_color = vec3(0.56, 0.24, 0.14);
uniform vec3 marmore : source_color = vec3(0.94, 0.9, 0.82);
uniform vec3 marmore_na_sombra : source_color = vec3(0.66, 0.65, 0.77);
uniform vec3 egeu : source_color = vec3(0.12, 0.44, 0.61);
uniform vec3 egeu_claro : source_color = vec3(0.37, 0.71, 0.82);
uniform vec3 oliva : source_color = vec3(0.43, 0.49, 0.23);
uniform vec3 oliva_escura : source_color = vec3(0.25, 0.31, 0.16);
uniform vec3 pedra : source_color = vec3(0.55, 0.51, 0.59);
uniform vec3 nuvem : source_color = vec3(0.95, 0.93, 0.89);
uniform vec3 nuvem_na_sombra : source_color = vec3(0.73, 0.71, 0.84);
uniform vec3 dourado_claro : source_color = vec3(1.0, 0.87, 0.54);
uniform vec3 dourado : source_color = vec3(0.94, 0.7, 0.2);

float sorteio(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float ruido(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(sorteio(i), sorteio(i + 1.0), f * f * (3.0 - 2.0 * f));
}

float relevo(float x) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * ruido(x);
		x *= 2.03;
		a *= 0.5;
	}
	return v;
}

float ruido2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = sorteio(i.x + i.y * 57.0);
	float b = sorteio(i.x + 1.0 + i.y * 57.0);
	float c = sorteio(i.x + (i.y + 1.0) * 57.0);
	float d = sorteio(i.x + 1.0 + (i.y + 1.0) * 57.0);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float flocos(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * ruido2(p);
		p = p * 2.03 + vec2(13.7, 5.1);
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
	float a = clamp(subida / altura_total, 0.0, 1.0);
	float no_alto = smoothstep(0.78, 1.0, a);
	// Perto do Sol o ar treme (distorção de calor).
	uv.x += sin(uv.y * 60.0 + TIME * 2.5) * 0.0015 * no_alto;
	float x = uv.x * aspecto;
	float desce = subida * parallax;

	// --- céu: degradê contínuo por altura ---
	// Cinco paradas, uma no meio de cada fase; entre elas a cor muda aos poucos.
	float entre = a * 5.0 - 0.5;
	int i0 = clamp(int(floor(entre)), 0, 4);
	int i1 = min(i0 + 1, 4);
	float t = smoothstep(0.0, 1.0, clamp(entre - float(i0), 0.0, 1.0));
	vec3 topo = mix(ceu_no_alto[i0], ceu_no_alto[i1], t);
	vec3 meio = mix(ceu_no_meio[i0], ceu_no_meio[i1], t);
	vec3 horizonte = mix(ceu_no_horizonte[i0], ceu_no_horizonte[i1], t);
	vec3 cor = uv.y < 0.5 ? mix(topo, meio, smoothstep(0.0, 0.5, uv.y)) : mix(meio, horizonte, smoothstep(0.5, 0.95, uv.y));

	// --- o Sol: no alto, do lado de onde vem a luz; cresce e ganha raios perto do Céu ---
	float cresce = smoothstep(0.55, 1.0, a) + sol_extra;
	vec2 sol = vec2(lado_do_sol < 0.0 ? 0.3 : 0.7, 0.1 - 0.03 * cresce) * vec2(aspecto, 1.0);
	vec2 ate_o_sol = vec2(x, uv.y) - sol;
	float d = length(ate_o_sol);
	float raio = mix(0.062, 0.2, clamp(cresce, 0.0, 1.5));
	float angulo = atan(ate_o_sol.y, ate_o_sol.x);
	float raios = smoothstep(0.35, 0.9, sin(angulo * 14.0 + TIME * 0.15) * 0.5 + 0.5) * exp(-max(d - raio, 0.0) * 2.4);
	cor += dourado * exp(-d * mix(2.6, 1.3, clamp(cresce, 0.0, 1.0))) * mix(0.4, 0.55, cresce);
	cor += dourado_claro * raios * 0.16 * clamp(cresce + 0.08, 0.0, 1.2);
	cor = mix(cor, dourado_claro, smoothstep(raio + 0.012, raio, d) * 0.95);
	cor = mix(cor, mix(dourado_claro, vec3(1.0, 0.96, 0.84), 0.6), smoothstep(raio * 0.82, raio * 0.6, d) * 0.8);

	// --- nuvens finas e altas, em faixas (amanhecer e manhã) ---
	float faixa = smoothstep(0.55, 0.85, relevo(x * 1.5 + TIME * 0.01 + floor(uv.y * 14.0) * 3.1)) * smoothstep(0.15, 0.3, uv.y) * smoothstep(0.55, 0.35, uv.y);
	cor = mix(cor, mix(nuvem, meio, 0.35), faixa * 0.3 * (1.0 - smoothstep(0.3, 0.6, a)));

	// --- montanhas ao longe ---
	float base_m = 0.62 + desce * 0.0009;
	if (base_m < 1.25) {
		float crista = base_m - 0.2 * relevo(x * 1.1 + 4.0);
		if (uv.y > crista) {
			vec3 montanha = mix(egeu, pedra, 0.45 - 0.2 * smoothstep(crista, crista + 0.25, uv.y));
			cor = longe(montanha, meio, 0.42);
		}
	}

	// --- o mar Egeu, com ilhas e o brilho do Sol ---
	float base_mar = 0.7 + desce * 0.00075;
	if (base_mar < 1.05) {
		float ilha = base_mar - 0.045 * smoothstep(0.52, 0.8, relevo(x * 0.9 + 7.0));
		if (uv.y > ilha && uv.y <= base_mar) {
			cor = longe(mix(oliva, pedra, 0.5), horizonte, 0.4);
		} else if (uv.y > base_mar) {
			float fundo = smoothstep(base_mar, base_mar + 0.3, uv.y);
			vec3 mar = mix(egeu_claro, egeu, fundo);
			float onda = step(0.5, fract((uv.y - base_mar) * mix(90.0, 30.0, fundo) + sin(x * 9.0 + TIME * 0.6) * 0.25)) * 0.05;
			float reflexo = step(0.8, ruido(x * 55.0 + floor(TIME * 3.0) * 7.0 + uv.y * 300.0)) * exp(-abs(x - sol.x) * 3.2);
			cor = longe(mar + onda, horizonte, 0.3 * (1.0 - fundo)) + dourado_claro * reflexo * 0.45;
		}
	}

	// --- o mar de nuvens lá embaixo, quando Ícaro já passou delas ---
	float h_longe = subida * 0.4 * parallax + (1.0 - uv.y) * 90.0;
	float tapete = smoothstep(318.0, 300.0, h_longe) * smoothstep(0.5, 0.72, a);
	if (tapete > 0.0) {
		float f = flocos(vec2(x * 1.3 + TIME * 0.008, h_longe * 0.11));
		float borda = smoothstep(0.44, 0.58, f + (310.0 - h_longe) * 0.02);
		vec3 la = mix(nuvem_na_sombra, nuvem, smoothstep(0.45, 0.75, f));
		cor = mix(cor, longe(la, horizonte, 0.35), borda * tapete);
	}

	// --- o flanco do Olimpo, do lado contrário ao Sol: terraços com templos e, acima, penhascos ---
	float h = subida * 0.5 * parallax + (1.0 - uv.y) * 70.0;
	float da_borda = lado_do_sol < 0.0 ? aspecto - x : x;
	float cume = 350.0;
	if (h < cume + 12.0) {
		float perfil = 0.56 * pow(max(1.0 - h / cume, 0.0), 0.8) + 0.09 * relevo(h * 0.045 + 3.0) * smoothstep(cume, cume - 60.0, h) - 0.02;
		if (da_borda < perfil) {
			float dentro = perfil - da_borda;
			float estrato = sorteio(floor(h / 5.0));
			vec3 rocha = mix(terracota, terracota_escura, 0.35 + 0.3 * estrato);
			rocha = mix(rocha, pedra, smoothstep(190.0, 250.0, h));            // dos terraços para o penhasco
			rocha = mix(rocha, marmore_na_sombra, smoothstep(cume - 45.0, cume, h) * 0.7);
			rocha *= 0.9 + 0.1 * step(0.5, fract(h / 5.0 + relevo(da_borda * 9.0) * 0.6));
			// Terraços com templos, entre 40 e 215 m do flanco: colunata, entablamento e frontão.
			float andar = mod(h, 34.0);
			bool nos_terracos = h > 40.0 && h < 215.0 && dentro > 0.05 && dentro < 0.42;
			float celula = fract(dentro * 2.6);
			if (nos_terracos && andar < 0.9) {
				rocha = marmore;
			} else if (nos_terracos && andar < 6.0) {
				rocha = mix(mix(terracota_escura, vec3(0.1, 0.06, 0.06), 0.55), marmore, step(0.45, fract(dentro * 30.0)));
			} else if (nos_terracos && andar < 7.0) {
				rocha = mix(marmore, terracota, step(0.5, fract(dentro * 15.0)) * 0.6);
			} else if (nos_terracos && andar < 10.0 && (andar - 7.0) < 3.0 * (1.0 - abs(celula - 0.5) * 2.0)) {
				rocha = mix(marmore, egeu, 0.25);
			} else if (h < 215.0 && dentro > 0.03 && andar > 31.4 + 1.3 * abs(sin(dentro * 34.0 + floor(h / 34.0) * 2.0))) {
				// Copas de oliveira na beira de cada terraço.
				rocha = mix(oliva, oliva_escura, 0.3);
			}
			cor = longe(rocha, mix(horizonte, meio, 0.5), 0.46 + 0.1 * smoothstep(0.0, 0.5, dentro));
		}
	}

	// --- perto, só no começo: as colinas de Creta com o palácio de Cnossos ---
	float base_c = 0.82 + desce * 0.0028;
	if (base_c < 1.2) {
		float colina = base_c - 0.08 * relevo(x * 2.2 + 11.0);
		float palacio_x = fract((x + 0.4) / 2.6);
		bool no_palacio = palacio_x > 0.55 && palacio_x < 0.85;
		float telhado = colina - 0.07 - step(0.7, palacio_x) * 0.035;
		if (no_palacio && uv.y > telhado && uv.y < colina + 0.02) {
			float coluna = step(0.6, fract(x * 16.0)) * step(telhado + 0.014, uv.y) * step(uv.y, colina - 0.006);
			vec3 palacio = mix(marmore, terracota_escura, coluna);
			palacio = mix(palacio, egeu, step(uv.y, telhado + 0.008) * 0.8);
			cor = longe(palacio, horizonte, 0.18);
		} else if (uv.y > colina) {
			cor = longe(mix(terracota, oliva, 0.45), horizonte, 0.2);
		}
	}

	// --- mais perto ainda: chão de oliveiras e ciprestes ---
	float base_p = 0.93 + desce * 0.005;
	if (base_p < 1.25) {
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
			cor = longe(mix(terracota_escura, oliva_escura, 0.4), horizonte, 0.06);
		} else if (na_arvore) {
			cor = longe(mix(oliva, oliva_escura, cipreste), horizonte, 0.08);
		} else if (no_tronco) {
			cor = terracota_escura * 0.6;
		}
	}

	// --- as nuvens de perto: Ícaro passa por dentro delas nas Nuvens ---
	float h_perto = subida * 0.85 * parallax + (1.0 - uv.y) * 42.0;
	float banda = smoothstep(455.0, 500.0, h_perto) * (1.0 - smoothstep(640.0, 690.0, h_perto));
	if (banda > 0.0) {
		vec2 p = vec2(x * 1.1 + TIME * 0.02, h_perto * 0.085);
		float f = flocos(p + vec2(flocos(p * 0.6) * 0.8, 0.0));
		float corpo = smoothstep(0.54, 0.6, f * (0.55 + 0.45 * banda) + 0.04 * banda);
		float claro = smoothstep(0.0, 0.06, f - flocos(p + vec2(lado_do_sol * 0.08, 0.1)));
		vec3 flocos_de_nuvem = mix(nuvem_na_sombra, nuvem, 0.35 + 0.65 * claro);
		cor = mix(cor, flocos_de_nuvem, corpo * 0.85);
	}

	// eclipse (decisão E de 2026-11-16): o céu vira noite de bronze escuro, com um anel de coroa
	// onde o Sol estava; a luz do Senhor do Sol e dos ataques passa a ler bem por cima.
	if (eclipse > 0.0) {
		vec3 noite = mix(vec3(0.05, 0.035, 0.07), vec3(0.16, 0.08, 0.12), smoothstep(0.0, 1.0, uv.y));
		float coroa = exp(-abs(d - 0.11) * 60.0) * 0.8 + exp(-max(d - 0.11, 0.0) * 9.0) * 0.18;
		float disco = 1.0 - smoothstep(0.1, 0.11, d);
		vec3 com_eclipse = mix(noite, dourado, coroa);
		com_eclipse = mix(com_eclipse, vec3(0.02, 0.015, 0.02), disco);
		cor = mix(cor, com_eclipse, eclipse);
	}
	COLOR = vec4(cor, 1.0);
}
