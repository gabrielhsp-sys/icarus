// Sol pequeno sobre a cabeça de Ícaro quando ele está na luz durante o olhar do Sol: diz "saia
// da luz". Sempre de frente para a câmera, por cima de tudo.
shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_disabled, blend_mix, shadows_disabled, fog_disabled;

uniform float forca = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float disco = 1.0 - smoothstep(0.36, 0.4, r);
	float borda = smoothstep(0.36, 0.4, r) * (1.0 - smoothstep(0.44, 0.48, r));
	float raios = step(0.55, 0.5 + 0.5 * cos(a * 8.0 + TIME * 4.0)) * step(0.5, r) * (1.0 - smoothstep(0.85, 0.95, r));
	vec3 cor = mix(vec3(1.0, 0.5, 0.08), vec3(1.0, 0.92, 0.45), disco);
	cor = mix(cor, vec3(0.13, 0.05, 0.16), borda);
	ALBEDO = cor;
	ALPHA = max(max(disco, borda), raios) * forca;
}
