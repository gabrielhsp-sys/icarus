shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// O aviso do raio de Zeus (tempestade da subida, 2026-11-17), no lugar da coluna amarela: uma
// nuvem escura que se fecha no alto, no x do raio, e clareia por dentro (o raio se formando)
// quanto mais perto do golpe. Forma macia de várias bolhas, sem borda: some em círculo antes da
// beira da malha. Recebe a névoa da cena. `progresso` vai de 0 (marcou) a 1 (cai).

uniform vec4 escura : source_color = vec4(0.22, 0.24, 0.33, 1.0);
uniform vec4 clara : source_color = vec4(0.75, 0.88, 1.0, 1.0);
uniform float progresso = 0.0;
uniform float semente = 0.0;

float bolha(vec2 p, vec2 c, float r) { return 1.0 - smoothstep(r * 0.55, r, length(p - c)); }

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;                  // -1 a 1
	float t = TIME * 0.6 + semente;
	float n = bolha(p, vec2(0.0, 0.05), 0.62);
	n = max(n, bolha(p, vec2(-0.42 + 0.03 * sin(t), -0.05), 0.46));
	n = max(n, bolha(p, vec2(0.45 + 0.03 * cos(t * 1.3), -0.02), 0.44));
	n = max(n, bolha(p, vec2(-0.15, 0.32 + 0.02 * sin(t * 0.7)), 0.4));
	n = max(n, bolha(p, vec2(0.22, 0.28), 0.38));
	n *= 1.0 - smoothstep(0.75, 0.98, length(p));
	float fecha = smoothstep(0.0, 0.5, progresso);
	// por dentro, o raio se formando: lampejos curtos cada vez mais fortes
	float lampejo = step(0.82, fract(sin(floor(TIME * 14.0 + semente) * 91.7) * 4375.5)) * smoothstep(0.45, 1.0, progresso);
	float miolo = exp(-length(p - vec2(0.0, -0.1)) * 3.0);
	vec3 cor = mix(escura.rgb, clara.rgb, miolo * (0.15 + 0.85 * lampejo) * progresso);
	ALBEDO = cor;
	ALPHA = n * mix(0.25, 0.92, fecha);
}
