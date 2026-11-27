class_name ModeloDoIcaro
extends Node3D
## O Ícaro animado (assets/models/icaro_animado.glb, 2026-11-26), usado no jogo e na tela inicial.
## Vem como o arquivo veio: modelo, esqueleto, arco e clipes; a cópia parada e o objeto Text ficam
## fora na importação (icaro_animado.glb.import). A escala e o deslocamento ficam no filho Modelo,
## para o modelo ter a altura da colisão (1,6) com os pés na origem; a raiz fica livre para quem a
## usa mexer na escala e na rotação.
## Animação (AnimacaoDoIcaro): o Idle em loop e, por cima, dois OneShot com filtro: o pulo (pernas)
## e o arco (braços). Nenhuma animação é feita ou completada por script.

var _arvore: AnimationTree

@onready var _animacoes: AnimationPlayer = $Modelo/AnimationPlayer


func _ready() -> void:
	# O Idle veio sem repetição; ligado aqui, e não nas configurações de importação, porque o Godot
	# grava milhares de linhas de padrões no .import ao mudar uma opção de animação.
	_animacoes.get_animation(AnimacaoDoIcaro.IDLE).loop_mode = Animation.LOOP_LINEAR
	_arvore = AnimationTree.new()
	_arvore.name = "Animacoes"
	add_child(_arvore)
	_arvore.root_node = _arvore.get_path_to($Modelo)
	_arvore.anim_player = _arvore.get_path_to(_animacoes)
	_arvore.tree_root = _montar()
	_arvore.set("parameters/VelocidadeDoArco/scale", Ajustes.VELOCIDADE_DO_ARCO)
	_arvore.active = true


## Idle → PuloShot (pernas) → ArcoShot (braços, na velocidade do arco) → saída.
func _montar() -> AnimationNodeBlendTree:
	var raiz := AnimationNodeBlendTree.new()
	raiz.add_node("Idle", _clipe(AnimacaoDoIcaro.IDLE), Vector2(0, 0))
	raiz.add_node("Pulo", _clipe(AnimacaoDoIcaro.PULO), Vector2(0, 200))
	raiz.add_node("Arco", _clipe(AnimacaoDoIcaro.ARCO), Vector2(0, 400))
	raiz.add_node("VelocidadeDoArco", AnimationNodeTimeScale.new(), Vector2(200, 400))
	raiz.add_node("PuloShot", _one_shot(AnimacaoDoIcaro.OSSOS_DO_PULO), Vector2(300, 100))
	raiz.add_node("ArcoShot", _one_shot(AnimacaoDoIcaro.OSSOS_DO_ARCO), Vector2(500, 200))
	raiz.connect_node("PuloShot", 0, "Idle")
	raiz.connect_node("PuloShot", 1, "Pulo")
	raiz.connect_node("VelocidadeDoArco", 0, "Arco")
	raiz.connect_node("ArcoShot", 0, "PuloShot")
	raiz.connect_node("ArcoShot", 1, "VelocidadeDoArco")
	raiz.connect_node("output", 0, "ArcoShot")
	return raiz


func _clipe(nome: String) -> AnimationNodeAnimation:
	var no := AnimationNodeAnimation.new()
	no.animation = nome
	return no


func _one_shot(ossos: Array) -> AnimationNodeOneShot:
	var no := AnimationNodeOneShot.new()
	no.fadein_time = Ajustes.MISTURA_DOS_CLIPES_DO_ICARO
	no.fadeout_time = Ajustes.MISTURA_DOS_CLIPES_DO_ICARO
	no.filter_enabled = true
	for osso: String in ossos:
		no.set_filter_path(NodePath("Armature/Skeleton3D:" + osso), true)
	return no


## Cada pulo (manual, segurado, automático, pula-pula): as pernas do IcaroJump por cima do Idle.
func pular() -> void:
	_arvore.set("parameters/PuloShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


## O clique: os braços do Icaro_Arco por cima do Idle (a flecha sai na soltura, em Icaro).
func puxar_o_arco() -> void:
	_arvore.set("parameters/ArcoShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func pulando() -> bool:
	return _arvore.get("parameters/PuloShot/active")


func puxando_o_arco() -> bool:
	return _arvore.get("parameters/ArcoShot/active")


## Liga ou para a animação (a tela inicial para junto com Ajustes.TELA_INICIAL_ANIMADA).
func animar(sim: bool) -> void:
	_arvore.active = sim


## Avança a animação à mão (os testes rodam antes de a árvore de cenas começar).
func avancar(delta: float) -> void:
	_arvore.advance(delta)
