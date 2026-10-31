// Aviso do olhar do Sol: a tela fica dourada de cima para baixo, com um clarão no alto, e na
// explosão um clarão branco-dourado que some. "aviso" vai de 0 a 1; "explosao" de 1 a 0.
shader_type canvas_item;

uniform float aviso = 0.0;
uniform float explosao = 0.0;
uniform vec4 cor : source_color = vec4(1.0, 0.78, 0.25, 1.0);

void fragment() {
	vec2 sol = vec2(0.5, -0.15);
	float perto = 1.0 - clamp(distance(UV * vec2(1.78, 1.0), sol * vec2(1.78, 1.0)) / 1.4, 0.0, 1.0);
	float pulso = 0.85 + 0.15 * sin(TIME * (8.0 + aviso * 16.0));
	float dourado = aviso * aviso * (0.25 + 0.55 * perto * perto) * pulso;
	float borda = smoothstep(0.35, 0.75, length((UV - 0.5) * vec2(1.0, 0.75))) * aviso * 0.5;
	vec3 tinta = mix(cor.rgb, vec3(1.0, 0.97, 0.88), explosao);
	// O clarão fica fraco: a sombra tem de continuar visível durante a explosão.
	COLOR = vec4(tinta, clamp(max(dourado + borda, explosao * 0.4), 0.0, 1.0));
}
