shader_type canvas_item;
// Recorte de um vaso grego em domínio público (Met Open Access, decisão L de 2026-11-16) virado
// figura negra: o que é escuro na foto (o verniz preto das figuras) vira tinta preta; o fundo
// claro (a argila, o branco do fundo, o cinza do estúdio) fica transparente. Num vaso de figuras
// vermelhas, `inverter` troca: a figura clara vira tinta e o verniz preto some. A borda some
// devagar (sem quina de recorte) e `revelar` (0 a 1) faz a figura aparecer de baixo para cima,
// como tinta que corre. Só desenho: a figura fica parada.

uniform vec4 tinta : source_color = vec4(0.114, 0.075, 0.067, 1.0);
uniform float limiar = 0.34;      // luminância que separa tinta e fundo
uniform float suave = 0.07;
uniform bool inverter = false;    // vaso de figuras vermelhas
uniform float borda = 0.12;       // fração da imagem em que a borda some
uniform float revelar = 1.0;

void fragment() {
	vec4 foto = texture(TEXTURE, UV);
	float l = dot(foto.rgb, vec3(0.299, 0.587, 0.114));
	float a;
	if (inverter) {
		// a figura clara (laranja) vira tinta; o preto do verniz e o cinza claro do estúdio, não
		a = smoothstep(limiar - suave, limiar + suave, l) * (1.0 - smoothstep(0.72, 0.85, l));
	} else {
		a = 1.0 - smoothstep(limiar - suave, limiar + suave, l);
	}
	vec2 d = min(UV, 1.0 - UV);
	float mascara = smoothstep(0.0, borda, d.x) * smoothstep(0.0, borda, d.y);
	float onda = 0.04 * sin(UV.x * 20.0);
	float aparece = smoothstep(UV.y - 0.08, UV.y + 0.02, mix(-0.1, 1.15, revelar) + onda);
	COLOR = vec4(tinta.rgb, a * mascara * aparece * foto.a * tinta.a);
}
