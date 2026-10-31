class_name AnimacaoDoIcaro
extends RefCounted
## Qual clipe do modelo de Ícaro (assets/models/icaro.glb) toca a cada instante (G-027).

const PARADO := "Parado"
const ANDAR := "Andar"
const SUBINDO := "Subindo"
const CAINDO := "Caindo"
const PLANAR := "Planar"
const TODOS := [PARADO, ANDAR, SUBINDO, CAINDO, PLANAR]

## Abaixo disto (m/s para o lado), Ícaro no chão conta como parado (o fim da freada).
const LIMIAR_DE_ANDAR := 0.3


## No chão: Parado ou Andar; no ar: Subindo enquanto sobe, Caindo no resto; planando: Planar.
static func clipe(no_chao: bool, velocidade_lateral: float, velocidade_vertical: float, planando: bool) -> String:
	if no_chao:
		return ANDAR if absf(velocidade_lateral) > LIMIAR_DE_ANDAR else PARADO
	if planando:
		return PLANAR
	return SUBINDO if velocidade_vertical > 0.0 else CAINDO
