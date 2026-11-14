// Toon shading do Icarus (G-031, Grécia estilizada): cor chapada em faixas, como tinta sobre
// cerâmica e mármore pintado. A luz vira faixas em vez de degradê; a faixa escura não escurece
// para o cinza: é multiplicada por um tom azul-violeta (sombra mediterrânea); e a borda do
// objeto ganha um brilho (rim) que o separa do fundo. Escrito para o projeto, sem plugin. Os
// valores vêm de scripts/ajustes.gd e de scripts/paleta.gd.
shader_type spatial;
render_mode cull_back, specular_disabled;

uniform vec4 cor : source_color = vec4(1.0);
uniform sampler2D textura : source_color, hint_default_white;
uniform float faixas = 3.0;
uniform float sombra_minima = 0.5;
uniform vec3 cor_da_sombra : source_color = vec3(0.6, 0.57, 0.78);
uniform float borda_de_luz = 0.35;
uniform vec4 brilho_extra : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
	ALBEDO = cor.rgb * texture(textura, UV).rgb;
	ROUGHNESS = 1.0;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = ALBEDO * step(0.62, rim) * borda_de_luz + brilho_extra.rgb;
}

void light() {
	float luz = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float faixa = ceil(luz * faixas) / faixas;
	vec3 na_sombra = cor_da_sombra * sombra_minima / max(max(cor_da_sombra.r, cor_da_sombra.g), cor_da_sombra.b);
	DIFFUSE_LIGHT += LIGHT_COLOR * mix(na_sombra, vec3(1.0), faixa) / PI;
}
