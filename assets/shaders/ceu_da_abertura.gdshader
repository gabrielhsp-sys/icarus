shader_type canvas_item;
// O céu de cada quadro da abertura (decisão L): um degradê em duas cores, estrelas que piscam
// (noite) e um brilho de luz que respira (sol, fogo). As cores vêm de scripts/paleta.gd.

uniform vec4 alto : source_color = vec4(0.07, 0.15, 0.27, 1.0);
uniform vec4 baixo : source_color = vec4(0.11, 0.07, 0.07, 1.0);
uniform float estrelas = 0.0;
uniform vec4 cor_da_luz : source_color = vec4(1.0, 0.87, 0.54, 1.0);
uniform vec2 luz = vec2(0.5, 0.3);
uniform float forca_da_luz = 0.0;
uniform float aspecto = 1.7778;

float sorteio(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec3 cor = mix(alto.rgb, baixo.rgb, smoothstep(0.0, 1.0, UV.y));
	vec2 p = UV * vec2(aspecto, 1.0) * 90.0;
	vec2 celula = floor(p);
	float s = sorteio(celula);
	float estrela = step(0.985, s) * (1.0 - smoothstep(0.02, 0.12, length(fract(p) - 0.5))) * (0.6 + 0.4 * sin(TIME * (1.0 + s * 3.0) + s * 40.0));
	cor += vec3(0.95, 0.92, 0.85) * estrela * estrelas * (1.0 - UV.y);
	float d = length((UV - luz) * vec2(aspecto, 1.0));
	float brilho = exp(-d * 3.2) * forca_da_luz * (0.9 + 0.1 * sin(TIME * 1.3));
	cor = mix(cor, cor_da_luz.rgb, clamp(brilho, 0.0, 1.0));
	COLOR = vec4(cor, 1.0);
}
