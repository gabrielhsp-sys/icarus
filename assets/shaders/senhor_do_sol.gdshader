shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix, depth_draw_never;
// O Senhor do Sol (decisão E de 2026-11-16): desenhado só com formas (distâncias com sinal), sem
// textura de terceiros. Luz dourada com contorno preto de figura negra, como a interface.
//   forma 0  a MÁSCARA de Hélios: rosto oval com coroa de raios e um olho no meio;
//   forma 1  a MÃO aberta, com um olho na palma (lado = -1 espelha);
//   forma 2  o CORAÇÃO do Sol, coberto por placas de bronze com meandro (placas = 0 a 6);
//   forma 3  o CORPO de luz atrás da arena: cabeça, ombros e peito, um brilho grande e macio;
//   forma 4  um OLHO DO SOL solto (fase do coração).
// abertura: o olho (0 fechado, 1 aberto); aviso: brilho branco antes do golpe (Radiance);
// ferido: pisca; caida: apagada e rachada; respira: o vaivém lento.
// Cores de scripts/paleta.gd, passadas por ParteDoSol.

uniform int forma = 0;
uniform float lado = 1.0;
uniform float abertura = 1.0;
uniform float aviso = 0.0;
uniform float ferido = 0.0;
uniform float caida = 0.0;
uniform float placas = 6.0;
uniform float respira = 0.0;
uniform vec2 olhar = vec2(0.0);
uniform vec4 ouro : source_color = vec4(0.941, 0.698, 0.196, 1.0);
uniform vec4 ouro_claro : source_color = vec4(1.0, 0.867, 0.541, 1.0);
uniform vec4 luz : source_color = vec4(1.0, 0.988, 0.957, 1.0);
uniform vec4 brasa : source_color = vec4(0.941, 0.459, 0.165, 1.0);
uniform vec4 bronze : source_color = vec4(0.702, 0.455, 0.169, 1.0);
uniform vec4 bronze_escuro : source_color = vec4(0.435, 0.267, 0.094, 1.0);
uniform vec4 negra : source_color = vec4(0.114, 0.075, 0.067, 1.0);
uniform vec4 vermelhao : source_color = vec4(0.847, 0.216, 0.122, 1.0);

const float TRACO = 0.022;   // largura do contorno de figura negra, em unidades da malha (-1 a 1)

float circulo(vec2 p, float r) { return length(p) - r; }

float elipse(vec2 p, vec2 ab) { return (length(p / ab) - 1.0) * min(ab.x, ab.y); }

float capsula(vec2 p, vec2 a, vec2 b, float r) {
	vec2 pa = p - a, ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - r;
}

// olho amendoado de largura w e altura h (h encolhe quando fecha)
float amendoa(vec2 p, float w, float h) {
	h = max(h, 0.004);
	float r = (w * w + h * h) / (2.0 * h);
	return max(circulo(p - vec2(0.0, h - r), r), circulo(p + vec2(0.0, h - r), r));
}

float dentro(float d) { return 1.0 - smoothstep(-0.006, 0.006, d); }

float contorno(float d) { return 1.0 - smoothstep(TRACO * 0.5, TRACO * 0.5 + 0.008, abs(d)); }

// pinta o olho: branco, íris dourada que segue Ícaro, pupila, pálpebra de figura negra
vec4 olho(vec2 p, float w, float h, vec3 cor) {
	float aberto = clamp(abertura, 0.0, 1.0);
	float d = amendoa(p, w, h * mix(0.06, 1.0, aberto));
	vec2 mira = olhar * w * 0.35;
	float iris = circulo(p - mira, h * 0.85);
	float pupila = circulo(p - mira, h * 0.35);
	vec3 c = mix(luz.rgb, cor, 0.0);
	c = mix(c, mix(ouro.rgb, brasa.rgb, 0.4), dentro(iris));
	c = mix(c, negra.rgb, dentro(pupila));
	float a = dentro(d);
	// fechado, o olho vira um risco
	c = mix(negra.rgb, c, smoothstep(0.15, 0.4, aberto));
	return vec4(c, a);
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	p.y = -p.y;
	p.x *= lado;
	float t = TIME;
	vec3 cor = vec3(0.0);
	float alfa = 0.0;
	float brilho = 0.0;          // halo de luz em volta da forma
	float d = 1.0;               // a forma (para o contorno)
	if (forma == 3) {
		// o corpo de luz: só brilho, sem contorno
		float cabeca = circulo(p - vec2(0.0, 0.5), 0.2);
		float ombros = elipse(p - vec2(0.0, 0.08), vec2(0.7, 0.28));
		float peito = elipse(p - vec2(0.0, -0.32), vec2(0.42, 0.55));
		float corpo = min(cabeca, min(ombros, peito));
		float raios = 0.5 + 0.5 * sin(atan(p.y - 0.5, p.x) * 14.0 + t * 0.4);
		float halo = exp(-max(corpo, 0.0) * 5.0) * (0.55 + 0.45 * respira);
		float miolo = dentro(corpo) * (0.35 + 0.1 * sin(t * 0.8));
		float coroa = exp(-abs(length(p - vec2(0.0, 0.5)) - 0.34) * 9.0) * raios * 0.35;
		cor = mix(ouro.rgb, ouro_claro.rgb, miolo);
		alfa = clamp(max(halo * 0.42, miolo) + coroa, 0.0, 0.85) * (1.0 - smoothstep(0.85, 1.0, length(p * vec2(0.9, 1.0))));
		ALBEDO = cor;
		ALPHA = alfa * (1.0 - caida * 0.6);
	} else {
		vec4 o = vec4(0.0);
		float vivo = 1.0 - caida;
		if (forma == 0) {
			// a máscara: rosto oval, coroa de raios, um olho, nariz e boca em traço
			float rosto = elipse(p - vec2(0.0, -0.1), vec2(0.5, 0.6));
			float r = length(p - vec2(0.0, -0.1));
			float a = atan(p.x, p.y + 0.1);
			float passo = 0.349;   // 20 graus entre os raios
			float setor = clamp(round(a / passo), -4.0, 4.0) * passo;
			float da = abs(a - setor) * r;
			float meio = 0.11 * (1.0 - clamp((r - 0.55) / 0.42, 0.0, 1.0));
			float raio = max(da - meio, max(0.55 - r, r - 0.97 - 0.03 * sin(t * 2.0 + setor * 3.0)));
			raio = max(raio, -(p.y + 0.15));
			d = min(rosto, raio);
			cor = mix(ouro.rgb, ouro_claro.rgb, smoothstep(0.0, -0.4, rosto));
			cor = mix(cor, ouro.rgb * 0.92, dentro(raio) * (1.0 - dentro(rosto)));
			float nariz = capsula(p, vec2(0.0, -0.08), vec2(0.0, -0.28), 0.012);
			float boca = capsula(p, vec2(-0.15, -0.43), vec2(0.15, -0.43), 0.012);
			float sobrancelha = abs(circulo(p - vec2(0.0, -0.32), 0.42)) - 0.012;
			sobrancelha = max(sobrancelha, -(p.y - 0.06));
			sobrancelha = max(sobrancelha, abs(p.x) - 0.3);
			cor = mix(cor, negra.rgb, max(dentro(nariz), max(dentro(boca), dentro(sobrancelha))));
			o = olho(p - vec2(0.0, 0.0), 0.2, 0.09, ouro.rgb);
		} else if (forma == 1) {
			// a mão aberta: palma, quatro dedos, polegar, olho na palma
			float palma = circulo(p - vec2(0.0, -0.18), 0.4);
			float dedos = 1.0;
			for (int i = 0; i < 4; i++) {
				float x = -0.27 + float(i) * 0.18;
				float alto = 0.62 + (i == 1 || i == 2 ? 0.1 : 0.0) + 0.02 * sin(t * 1.3 + float(i));
				dedos = min(dedos, capsula(p, vec2(x * 0.9, 0.05), vec2(x, alto), 0.075));
			}
			float polegar = capsula(p, vec2(0.28, -0.25), vec2(0.62, 0.05), 0.085);
			d = min(palma, min(dedos, polegar));
			cor = mix(ouro.rgb, ouro_claro.rgb, smoothstep(0.1, -0.3, palma));
			// linhas da palma, em traço
			float linha = abs(circulo(p - vec2(0.05, -0.75), 0.62)) - 0.01;
			linha = max(linha, abs(p.x) - 0.3);
			cor = mix(cor, negra.rgb, dentro(linha) * 0.7);
			o = olho(p - vec2(0.0, -0.2), 0.2, 0.1, ouro.rgb);
		} else if (forma == 4) {
			// um Olho do Sol solto (orbita o coração e atira)
			d = amendoa(p, 0.78, 0.4);
			cor = ouro_claro.rgb;
			o = olho(p, 0.6, 0.3, ouro.rgb);
		} else {
			// o coração: miolo de luz, casca de placas de bronze com meandro
			float pulso = 0.5 + 0.5 * sin(t * 6.0);
			float miolo = circulo(p, 0.42 + 0.02 * pulso * abertura);
			float r = length(p);
			float a = atan(p.y, p.x) / 6.2832 + 0.5;            // 0 a 1 em volta
			float placa = floor(a * 6.0);
			float tem = step(placa + 0.5, placas);               // as placas que restam
			float folga = abs(fract(a * 6.0) - 0.5) * 2.0;       // 1 nas juntas
			float anel = max(0.44 - r, r - 0.68);
			float casca = max(anel, (folga - 0.94) * 0.3);
			casca = mix(1.0, casca, tem);
			d = min(miolo, casca);
			vec3 fechado = mix(brasa.rgb * 0.6, vermelhao.rgb, 0.3);
			vec3 aberto = mix(ouro_claro.rgb, luz.rgb, smoothstep(0.3, 0.0, r));
			cor = mix(fechado, aberto, clamp(abertura, 0.0, 1.0));
			// o meandro (grega) na faixa da placa
			float u = fract(a * 6.0) * 4.0;
			float v = (r - 0.44) / 0.24;
			float g = fract(u);
			float meandro = max(max(step(abs(v - 0.3), 0.06) * step(g, 0.72), step(abs(v - 0.7), 0.06) * step(0.28, g)),
				step(abs(g - 0.28), 0.06) * step(0.3, v) * step(v, 0.7));
			meandro = max(meandro, step(abs(g - 0.72), 0.06) * step(0.3, v) * step(v, 0.7) * step(0.5, fract(u * 0.5)));
			vec3 de_bronze = mix(bronze.rgb, bronze_escuro.rgb, meandro);
			cor = mix(cor, de_bronze, dentro(casca) * tem);
			// aberto, uma íris de luz no meio
			o = vec4(luz.rgb, dentro(circulo(p - olhar * 0.06, 0.16 * clamp(abertura, 0.0, 1.0))) * step(0.3, abertura));
		}
		cor = mix(cor, o.rgb, o.a);
		// contorno de figura negra (a borda da forma e do olho)
		float traco = contorno(d);
		cor = mix(cor, negra.rgb, traco);
		alfa = max(dentro(d), traco);
		// halo dourado em volta e o brilho branco do aviso (estilo Radiance)
		float halo = exp(-max(d, 0.0) * 9.0) * (0.35 + 0.15 * respira) * vivo;
		float branco = exp(-max(d, 0.0) * 6.0) * aviso;
		cor = mix(cor, luz.rgb, clamp(aviso * 0.45 * dentro(d) + ferido * 0.7, 0.0, 1.0));
		vec3 fora = mix(ouro.rgb, luz.rgb, clamp(branco * 1.5, 0.0, 1.0));
		cor = mix(fora, cor, alfa);
		alfa = clamp(max(alfa, max(halo, branco)), 0.0, 1.0);
		// caída: apagada, rachada, meio transparente
		float racha = step(0.92, fract(sin(dot(floor(p * 9.0), vec2(12.9, 78.2))) * 437.5)) * dentro(d);
		cor = mix(cor, mix(bronze_escuro.rgb, negra.rgb, racha), caida * 0.75);
		alfa *= 1.0 - caida * 0.45;
		ALBEDO = cor;
		ALPHA = alfa * (1.0 - smoothstep(0.92, 1.0, max(abs(p.x), abs(p.y))));
	}
}
