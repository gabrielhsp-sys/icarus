// Uma parte do Sun Lord (2026-11-16): as mãos e o olho, na estrutura do Moon Lord (olho na palma,
// olho na cabeça). Um quadrado de frente para a câmera, montado com texturas de partículas da
// Kenney (Particle Pack, CC0) e cor da paleta:
//   halo (light_02) e chamas (flame_03) girando, o sigilo de quatro pontas (magic_03) girando ao
//   contrário, o redemoinho (twirl_02) e, no meio, o olho: branco creme, íris, pupila que olha
//   para Ícaro (`olhar`), pálpebra (`aberto`).
// `vulneravel` 0 desenha a casca de bronze fechada por cima do olho (a flecha só bate);
// `ferido` pisca a cada flechada; `caida` apaga a parte (cinza, olho fechado, sem giro);
// `aviso` acende o sigilo antes de a parte atacar.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix;

uniform sampler2D tex_halo : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D tex_chama : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D tex_sigilo : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D tex_redemoinho : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 quente : source_color = vec3(0.94, 0.7, 0.2);
uniform vec3 claro : source_color = vec3(1.0, 0.87, 0.54);
uniform vec3 brasa : source_color = vec3(0.94, 0.46, 0.16);
uniform vec3 branco : source_color = vec3(0.96, 0.91, 0.79);
uniform vec3 iris : source_color = vec3(0.85, 0.22, 0.12);
uniform vec3 pupila : source_color = vec3(0.11, 0.07, 0.07);
uniform vec3 casca : source_color = vec3(0.7, 0.45, 0.17);
uniform vec2 olhar = vec2(0.0);      // -1 a 1: para onde a pupila vai
uniform float aberto = 1.0;
uniform float vulneravel = 1.0;
uniform float ferido = 0.0;
uniform float caida = 0.0;
uniform float aviso = 0.0;
uniform float giro = 1.0;            // sentido e velocidade do giro
uniform float tamanho_do_olho = 0.2; // raio do olho, em fração do quadrado

vec2 girar(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

float tex(sampler2D t, vec2 p, float escala, float a) {
	vec2 q = girar(p, a) / escala + 0.5;
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
		return 0.0;
	}
	return texture(t, q).r;
}

void fragment() {
	vec2 p = UV - 0.5;
	float vivo = 1.0 - caida;
	float t = TIME * giro * vivo;
	float halo = tex(tex_halo, p, 1.0, t * 0.2);
	float chama = tex(tex_chama, p, 0.95, -t * 0.9) * 0.8 + tex(tex_chama, p, 0.85, t * 1.3 + 2.0) * 0.6;
	float sigilo = tex(tex_sigilo, p, 0.78, -t * 0.6);
	float redemoinho = tex(tex_redemoinho, p, 0.62, t * 1.8);
	vec3 cor = brasa * halo * 0.9 + brasa * chama * 0.9 + quente * redemoinho * 0.9;
	cor += mix(quente, claro, aviso) * sigilo * (1.0 + aviso * 1.5);
	float alfa = clamp(halo * 0.85 + chama * 0.7 + redemoinho * 0.8 + sigilo, 0.0, 1.0);
	// o olho
	float r = tamanho_do_olho;
	float alto = r * mix(0.08, 0.62, aberto * vivo);
	vec2 e = vec2(p.x / r, p.y / alto);
	float olho = 1.0 - smoothstep(0.92, 1.0, length(e));
	vec2 centro_da_iris = olhar * r * 0.35;
	float di = length(p - centro_da_iris) / r;
	float na_iris = 1.0 - smoothstep(0.48, 0.52, di);
	float na_pupila = 1.0 - smoothstep(0.22, 0.26, di);
	float contorno = smoothstep(0.86, 0.92, length(e)) * olho;
	vec3 tinta_do_olho = mix(branco, iris, na_iris);
	tinta_do_olho = mix(tinta_do_olho, pupila, na_pupila);
	tinta_do_olho = mix(tinta_do_olho, pupila, contorno);
	tinta_do_olho += claro * (1.0 - smoothstep(0.0, 0.1, length(p - centro_da_iris - vec2(-0.25, 0.25) * r))) * 0.8;
	cor = mix(cor, tinta_do_olho, olho);
	alfa = max(alfa, olho);
	// a casca de bronze sobre o olho, quando a parte não leva dano
	float dc = length(p) / (r * 1.25);
	float na_casca = (1.0 - smoothstep(0.96, 1.0, dc)) * (1.0 - vulneravel);
	float gomos = 0.5 + 0.5 * cos(atan(p.y, p.x) * 6.0);
	vec3 tinta_da_casca = casca * (0.75 + 0.25 * gomos) * (0.8 + 0.4 * (1.0 - dc));
	tinta_da_casca = mix(tinta_da_casca, pupila, smoothstep(0.9, 0.96, dc));
	cor = mix(cor, tinta_da_casca, na_casca);
	alfa = max(alfa, na_casca);
	// ferido: clarão; caída: cinza e transparente
	cor = mix(cor, vec3(1.0), ferido * 0.7);
	float cinza = dot(cor, vec3(0.3, 0.59, 0.11));
	cor = mix(cor, vec3(cinza) * vec3(0.66, 0.65, 0.77), caida * 0.85);
	ALBEDO = cor;
	ALPHA = alfa * mix(1.0, 0.35, caida);
}
