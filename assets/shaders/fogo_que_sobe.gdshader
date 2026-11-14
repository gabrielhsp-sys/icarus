// O fogo que sobe por baixo na batalha do chefe (ato da subida): um quadrado largo no plano do
// jogo; a borda de cima são línguas de fogo (ruído animado), embaixo é brasa cheia. UV.y = 0 em cima.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix;

uniform vec3 claro : source_color = vec3(1.0, 0.87, 0.54);
uniform vec3 chama : source_color = vec3(0.94, 0.46, 0.16);
uniform vec3 brasa : source_color = vec3(0.85, 0.22, 0.12);
uniform float largura = 30.0;   // metros
uniform float altura = 24.0;    // metros

float sorteio(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorteio(i), sorteio(i + vec2(1.0, 0.0)), f.x), mix(sorteio(i + vec2(0.0, 1.0)), sorteio(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float x = UV.x * largura;
	float fundo = UV.y * altura;                     // metros abaixo do topo do quadrado
	float lingua = 1.6 * ruido(vec2(x * 0.7, TIME * 1.6)) + 0.8 * ruido(vec2(x * 1.9 + 4.0, TIME * 2.6));
	float dentro = fundo - (2.4 - lingua);           // > 0 = dentro do fogo
	float corpo = smoothstep(0.0, 0.25, dentro);
	vec3 cor = mix(claro, chama, smoothstep(0.0, 0.9, dentro));
	cor = mix(cor, brasa, smoothstep(0.8, 3.5, dentro));
	// faíscas que sobem
	float faisca = step(0.985, ruido(vec2(x * 3.0, fundo * 2.0 + TIME * 5.0))) * step(dentro, 0.0) * step(-2.5, dentro);
	ALBEDO = mix(cor, claro, faisca);
	ALPHA = max(corpo * 0.95, faisca);
}
