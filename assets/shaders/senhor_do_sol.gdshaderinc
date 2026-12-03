// O desenho do Senhor do Sol (decisão E de 2026-11-16), só com formas (distâncias com sinal), sem
// textura de terceiros. Usado por dois shaders (2026-11-17, integração ao céu):
//   senhor_do_sol.gdshader      a MATÉRIA: o preenchimento, o contorno de figura negra, o olho, o
//                               bronze; mistura alfa, com a névoa e a tinta da cena;
//   senhor_do_sol_luz.gdshader  a LUZ: o halo, o brilho branco do aviso e o corpo de luz; mistura
//                               aditiva em HDR (acima do limiar do glow), para o bloom da cena fazer
//                               o brilho. Cai a zero bem antes da borda do quadrado (sem borda reta).
//   forma 0  a MÁSCARA de Hélios: rosto oval com coroa de raios e um olho no meio;
//   forma 1  a MÃO aberta, com um olho na palma (lado = -1 espelha);
//   forma 2  o CORAÇÃO do Sol, coberto por placas de bronze com meandro (placas = 0 a 6);
//   forma 3  o CORPO de luz atrás da arena (só na luz);
//   forma 4  um OLHO DO SOL solto (fase do coração).
// As formas ocupam -1 a 1; a malha tem `espaco` vezes isso de cada lado (folga do halo).
// Cores de scripts/paleta.gd, passadas por ParteDoSol.

uniform int forma = 0;
uniform float lado = 1.0;
uniform float espaco = 1.8;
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

const float TRACO = 0.022;   // largura do contorno de figura negra, em unidades da forma (-1 a 1)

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

// o ponto na forma (-1 a 1), com y para cima e o lado espelhado
vec2 ponto_da_forma(vec2 uv) {
	vec2 p = (uv - vec2(0.5)) * 2.0 * espaco;
	p.y = -p.y;
	p.x *= lado;
	return p;
}

// some em círculo antes da borda da malha: nenhum brilho mostra a borda reta do quadrado
float sem_borda(vec2 p) {
	return 1.0 - smoothstep(espaco * 0.62, espaco * 0.96, length(p));
}

// pinta o olho: branco, íris dourada que segue Ícaro, pupila, pálpebra de figura negra
vec4 olho(vec2 p, float w, float h) {
	float aberto = clamp(abertura, 0.0, 1.0);
	float d = amendoa(p, w, h * mix(0.06, 1.0, aberto));
	vec2 mira = olhar * w * 0.35;
	float iris = circulo(p - mira, h * 0.85);
	float pupila = circulo(p - mira, h * 0.35);
	vec3 c = luz.rgb;
	c = mix(c, mix(ouro.rgb, brasa.rgb, 0.4), dentro(iris));
	c = mix(c, negra.rgb, dentro(pupila));
	c = mix(negra.rgb, c, smoothstep(0.15, 0.4, aberto));
	return vec4(c, dentro(d));
}

// A forma: devolve a distância (d < 0 dentro), a cor do preenchimento, o olho por cima (o.a) e
// quanto do preenchimento é bronze (matéria que não brilha).
float desenho(vec2 p, float t, out vec3 cor, out vec4 o, out float de_bronze) {
	float d = 1.0;
	cor = ouro.rgb;
	o = vec4(0.0);
	de_bronze = 0.0;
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
		o = olho(p, 0.2, 0.09);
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
		float linha = abs(circulo(p - vec2(0.05, -0.75), 0.62)) - 0.01;
		linha = max(linha, abs(p.x) - 0.3);
		cor = mix(cor, negra.rgb, dentro(linha) * 0.7);
		o = olho(p - vec2(0.0, -0.2), 0.2, 0.1);
	} else if (forma == 4) {
		// um Olho do Sol solto (orbita o coração e atira)
		d = amendoa(p, 0.78, 0.4);
		cor = ouro_claro.rgb;
		o = olho(p, 0.6, 0.3);
	} else if (forma == 2) {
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
		float u = fract(a * 6.0) * 4.0;
		float v = (r - 0.44) / 0.24;
		float g = fract(u);
		float meandro = max(max(step(abs(v - 0.3), 0.06) * step(g, 0.72), step(abs(v - 0.7), 0.06) * step(0.28, g)),
			step(abs(g - 0.28), 0.06) * step(0.3, v) * step(v, 0.7));
		meandro = max(meandro, step(abs(g - 0.72), 0.06) * step(0.3, v) * step(v, 0.7) * step(0.5, fract(u * 0.5)));
		de_bronze = dentro(casca) * tem;
		cor = mix(cor, mix(bronze.rgb, bronze_escuro.rgb, meandro), de_bronze);
		o = vec4(luz.rgb, dentro(circulo(p - olhar * 0.06, 0.16 * clamp(abertura, 0.0, 1.0))) * step(0.3, abertura));
	}
	return d;
}
