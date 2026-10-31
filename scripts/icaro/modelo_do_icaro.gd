class_name ModeloDoIcaro
extends Node3D
## O modelo de Ícaro (assets/models/icaro.glb), usado no jogo, na cutscene final e na tela inicial.
## A escala e o deslocamento ficam no filho Modelo, para o modelo ter a altura da colisão (1,6)
## com os pés na origem; a raiz fica livre para quem a usa mexer na escala e na rotação.

var _clipe := ""

@onready var _animacoes: AnimationPlayer = $Modelo/AnimationPlayer


## Os clipes vêm do .glb sem repetição; os dois foram feitos para tocar em loop. Ligado aqui,
## e não nas configurações de importação, porque o Godot grava milhares de linhas de padrões
## no .import ao mudar uma opção de animação.
func _ready() -> void:
	for nome in [AnimacaoDoIcaro.SUBINDO, AnimacaoDoIcaro.CAINDO]:
		_animacoes.get_animation(nome).loop_mode = Animation.LOOP_LINEAR


## Toca o clipe; se ele já está tocando, não faz nada, para não reiniciar a animação a cada quadro.
## A troca mistura os dois clipes por um instante: a troca seca pulava a pose no topo do salto.
func tocar(clipe: String) -> void:
	if clipe != _clipe:
		_clipe = clipe
		_animacoes.play(clipe, Ajustes.TRANSICAO_ENTRE_CLIPES)
