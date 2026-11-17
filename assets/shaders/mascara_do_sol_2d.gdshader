shader_type canvas_item;
// A máscara do Senhor do Sol desenhada em 2D (abertura, quadro 7, 2026-11-17): o mesmo desenho do
// chefe (senhor_do_sol.gdshaderinc), mas num quadro da cena 2D, sem o mundo 3D (antes era o chefe
// num SubViewport, e o brilho dele aparecia como um quadrado). A matéria por cima, a luz em volta
// somando, e tudo some em círculo antes da borda.

#include "res://assets/shaders/senhor_do_sol.gdshaderinc"

void fragment() {
	vec2 p = ponto_da_forma(UV);
	vec3 cor;
	vec4 o;
	float de_bronze;
	float d = desenho(p, TIME, cor, o, de_bronze);
	cor = mix(cor, o.rgb, o.a);
	cor = mix(cor, luz.rgb, clamp(aviso * 0.55, 0.0, 1.0));
	float traco = contorno(d);
	cor = mix(cor, negra.rgb, traco);
	float alfa = max(dentro(d), traco);
	float fora = max(d, 0.0);
	float halo = (exp(-fora * 9.0) * 0.6 + exp(-fora * 2.6) * 0.3 + aviso * exp(-fora * 4.0) * 0.6) * sem_borda(p);
	vec3 luz_em_volta = mix(ouro.rgb, luz.rgb, clamp(aviso, 0.0, 1.0));
	COLOR = vec4(mix(luz_em_volta, cor, alfa), clamp(max(alfa, halo), 0.0, 1.0));
}
