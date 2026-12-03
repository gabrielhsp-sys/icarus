// O item de poder (G-017: o item é 2D), no estilo de cerâmica (G-031): um medalhão de terracota
// com aro pintado e uma figura negra que diz qual é o poder, desenhada por distância (SDF), sem
// textura. simbolo: 0 = velocidade (asa), 1 = pulo alto (duas setas para cima), 2 = escudo.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform int simbolo = 0;
uniform vec3 fundo : source_color = vec3(0.89, 0.6, 0.42);
uniform vec3 aro : source_color = vec3(0.94, 0.7, 0.2);
uniform vec3 tinta : source_color = vec3(0.11, 0.07, 0.07);

float elipse(vec2 p, vec2 centro, vec2 raios, float giro) {
	vec2 q = p - centro;
	float c = cos(giro);
	float s = sin(giro);
	q = vec2(c * q.x + s * q.y, -s * q.x + c * q.y);
	return length(q / raios);
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	p.y = -p.y;
	float r = length(p);
	float figura = 0.0;
	if (simbolo == 0) {
		for (int k = 0; k < 3; k++) {
			float f = float(k);
			figura = max(figura, step(elipse(p, vec2(-0.02 - 0.05 * f, 0.24 - 0.21 * f), vec2(0.46 - 0.07 * f, 0.09), -0.35), 1.0));
		}
		figura = max(figura, step(length(p - vec2(0.36, -0.3)), 0.13));
	} else if (simbolo == 1) {
		for (int k = 0; k < 2; k++) {
			float topo = 0.3 - 0.36 * float(k);
			float y = p.y + abs(p.x) * 0.95;
			figura = max(figura, step(abs(y - topo), 0.085) * step(abs(p.x), 0.44));
		}
	} else {
		figura = max(step(abs(r - 0.5), 0.06), max(step(abs(r - 0.29), 0.035), step(r, 0.13)));
	}
	vec3 cor = fundo;
	cor = mix(cor, tinta, figura * step(r, 0.66));
	cor = mix(cor, aro, step(0.7, r) * step(r, 0.86));
	// dentes do meandro no aro
	float dente = step(0.5, fract(atan(p.y, p.x) / 6.2832 * 16.0)) * step(0.74, r) * step(r, 0.82);
	cor = mix(cor, tinta, dente);
	cor = mix(cor, tinta, step(0.86, r));
	ALBEDO = cor;
	ALPHA = step(r, 0.96);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
