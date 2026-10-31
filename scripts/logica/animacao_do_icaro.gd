class_name AnimacaoDoIcaro
extends RefCounted
## Qual animação do modelo de Ícaro (assets/models/icaro.glb) toca a cada instante.

const SUBINDO := "Subindo"
const CAINDO := "Caindo"


## Subindo enquanto a velocidade vertical é positiva; parado no ar ou caindo, Caindo.
static func clipe(velocidade_vertical: float) -> String:
	return SUBINDO if velocidade_vertical > 0.0 else CAINDO
