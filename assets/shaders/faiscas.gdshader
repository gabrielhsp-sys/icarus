shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled, blend_add;
// Faíscas no ponto onde o raio de Zeus vai cair (tempestade da subida, 2026-11-17): estalos
// pequenos e azulados que pulam em volta do ponto, mais e mais fortes até o golpe. Só shader (nada
// de partícula na CPU: o sorteio da subida não muda). Some em círculo antes da beira da malha.

uniform vec4 cor : source_color = vec4(0.7, 0.88, 1.0, 1.0);
uniform float progresso = 0.0;
uniform float semente = 0.0;
uniform float intensidade = 1.6;

float sorteio(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float luz = 0.0;
	for (int i = 0; i < 7; i++) {
		float fi = float(i);
		float quadro = floor(TIME * 18.0 + fi * 3.1 + semente);
		vec2 c = (vec2(sorteio(vec2(quadro, fi)), sorteio(vec2(fi, quadro))) - 0.5) * 1.2;
		float vive = step(1.0 - progresso * 0.9, sorteio(vec2(quadro * 0.37, fi + semente)));
		luz += exp(-length(p - c) * 22.0) * vive;
		// um risquinho de cada faísca até o centro
		vec2 ab = -c;
		float h = clamp(dot(p - c, ab) / dot(ab, ab), 0.0, 0.35);
		luz += exp(-length(p - c - ab * h) * 60.0) * vive * 0.6;
	}
	luz += exp(-length(p) * 5.0) * 0.35 * progresso;
	luz *= 1.0 - smoothstep(0.7, 0.98, length(p));
	ALBEDO = cor.rgb * luz * intensidade * smoothstep(0.0, 0.25, progresso);
	ALPHA = 1.0;
}
