// Ícone de escudo sobre a cabeça do guarda com escudo (2026-11-26, decisão 3): um escudete de
// bronze (a forma que todo jogo usa para "defesa"; redondo, lia como a dracma do HUD), contorno de
// figura negra e aro claro, sempre de frente para a câmera e por cima do
// cenário. As cores vêm da Paleta (guarda.gd).
shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_disabled, blend_mix, shadows_disabled, fog_disabled;

uniform vec4 bronze : source_color = vec4(0.70, 0.45, 0.17, 1.0);
uniform vec4 aro : source_color = vec4(1.0, 0.87, 0.54, 1.0);
uniform vec4 tinta : source_color = vec4(0.11, 0.07, 0.07, 1.0);
uniform float forca = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

// Distância (negativa dentro) ao escudete: topo reto com cantos, lados que descem e ponta embaixo.
float escudete(vec2 p) {
	p.x = abs(p.x);
	float corpo = max(p.x - 0.62, -p.y - 0.62);                  // a caixa de cima
	corpo = max(corpo, p.y - 0.15 - (0.62 - p.x) * 0.0);
	float ponta = dot(p - vec2(0.0, 0.9), normalize(vec2(0.95, 0.75)));   // as duas linhas até a ponta
	return max(max(p.x - 0.62, -0.62 - p.y), max(ponta, p.y - 0.9));
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, 1.0);
	float pulso = 0.5 + 0.5 * sin(TIME * 4.0);
	float d = escudete(p);
	float fora = 1.0 - smoothstep(0.0, 0.03, d - 0.14);           // com o contorno
	float corpo = 1.0 - smoothstep(0.0, 0.03, d);                 // o bronze
	float borda = (1.0 - smoothstep(0.0, 0.03, d)) * smoothstep(0.0, 0.03, d + 0.12);   // o aro claro
	float faixa = (1.0 - smoothstep(0.0, 0.02, abs(p.x) - 0.07)) * corpo * step(d, -0.12);   // a faixa do meio
	vec3 cor = tinta.rgb;
	cor = mix(cor, bronze.rgb * (0.85 + 0.3 * (0.5 - p.y * 0.5)), corpo);
	cor = mix(cor, aro.rgb * (0.9 + 0.2 * pulso), borda);
	cor = mix(cor, tinta.rgb, faixa);
	ALBEDO = cor;
	ALPHA = fora * forca;
}
