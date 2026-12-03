shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// A MATÉRIA do Senhor do Sol (veja senhor_do_sol.gdshaderinc): o preenchimento dourado, o
// contorno de figura negra, o olho e o bronze. Sem halo (o halo é da luz, aditiva). Recebe a névoa
// da cena e a `tinta` do céu (o eclipse escurece o contorno e o bronze, não a luz). O dourado passa
// um pouco do branco (HDR) para o bloom da cena tocar o rosto; o contorno e o bronze não brilham.
// abertura: o olho; aviso: o rosto clareia antes do golpe (na própria fonte); ferido: pisca;
// caida: apagada e rachada.

#include "res://assets/shaders/senhor_do_sol.gdshaderinc"

uniform vec3 tinta = vec3(1.0);        // a luz da cena sobre o que não brilha (contorno, bronze)
uniform float energia = 1.0;           // quanto o dourado passa do branco (menos clarões reduz)

void fragment() {
	vec2 p = ponto_da_forma(UV);
	vec3 cor;
	vec4 o;
	float de_bronze;
	float d = desenho(p, TIME, cor, o, de_bronze);
	if (forma == 3) {
		discard;
	}
	cor = mix(cor, o.rgb, o.a);
	// o aviso e o ferido clareiam o rosto (a fonte avisa)
	cor = mix(cor, luz.rgb, clamp(aviso * 0.55 + ferido * 0.7, 0.0, 1.0) * (1.0 - de_bronze * 0.5));
	float acende = (1.0 - de_bronze) * (1.0 - caida) * (1.0 + 0.6 * aviso);
	cor *= mix(vec3(1.0), vec3(1.0 + 0.32 * energia), acende);
	cor = mix(cor, cor * tinta, de_bronze);
	// contorno de figura negra (a borda da forma e do olho), na tinta da cena
	float traco = contorno(d);
	cor = mix(cor, negra.rgb * tinta, traco);
	float alfa = max(dentro(d), traco);
	// caída: apagada, rachada, meio transparente
	float racha = step(0.92, fract(sin(dot(floor(p * 9.0), vec2(12.9, 78.2))) * 437.5)) * dentro(d);
	cor = mix(cor, mix(bronze_escuro.rgb, negra.rgb, racha) * tinta, caida * 0.75);
	alfa *= 1.0 - caida * 0.45;
	ALBEDO = cor;
	ALPHA = clamp(alfa, 0.0, 1.0);
}
