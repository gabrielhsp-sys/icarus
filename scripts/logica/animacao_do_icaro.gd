class_name AnimacaoDoIcaro
extends RefCounted
## Qual animação do modelo de Ícaro (assets/models/icaro.glb) toca a cada instante.

const SUBINDO := "Subindo"
const CAINDO := "Caindo"


## Subindo enquanto a velocidade vertical é positiva; parado no ar ou caindo, Caindo.
static func clipe(velocidade_vertical: float) -> String:
	return SUBINDO if velocidade_vertical > 0.0 else CAINDO


## Os clipes vêm do .glb sem repetição; os dois foram feitos para tocar em loop. Ligado aqui,
## e não nas configurações de importação, porque o Godot grava milhares de linhas de padrões
## no .import ao mudar uma opção de animação.
static func repetir_os_clipes(animacoes: AnimationPlayer) -> void:
	for nome in [SUBINDO, CAINDO]:
		animacoes.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
