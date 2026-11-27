class_name ModeloDoIcaro
extends Node3D
## O Ícaro animado (assets/models/icaro_animado.glb, 2026-11-26), usado no jogo e na tela inicial.
## Vem como o arquivo veio: modelo, esqueleto, arco e clipes; a cópia parada e o objeto Text ficam
## fora na importação (icaro_animado.glb.import). A escala e o deslocamento ficam no filho Modelo,
## para o modelo ter a altura da colisão (1,6) com os pés na origem; a raiz fica livre para quem a
## usa mexer na escala e na rotação.
## Animação (AnimacaoDoIcaro): o Idle em loop e, por cima, dois OneShot com filtro: o pulo (pernas)
## e o arco (braços). Nenhuma animação é feita ou completada por script.

const ASAS := ["Asa_Dir_001", "Asa_Esq_001"]   ## as malhas das asas (nos ossos Wing_R e wing_L)

var _arvore: AnimationTree
var _faiscas := {}   ## partículas -> a asa que elas seguem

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


## Voo de ouro (decisão 4): as asas DO MODELO tingidas de ouro, com brilho, luz e faíscas que
## seguem cada asa. Só material, luz e partículas: nenhum osso é mexido por script.
func asas_de_ouro() -> void:
	var ouro := StandardMaterial3D.new()
	ouro.albedo_color = Paleta.DOURADO
	ouro.metallic = 0.7
	ouro.roughness = 0.3
	ouro.emission_enabled = true
	ouro.emission = Paleta.DOURADO_CLARO
	ouro.emission_energy_multiplier = Ajustes.BRILHO_DAS_ASAS_DE_OURO
	for nome in ASAS:
		var asa := find_child(nome, true, false) as MeshInstance3D
		if asa == null:
			continue
		asa.material_override = ouro
		if not Ajustes.FAISCAS_DAS_ASAS_DE_OURO:
			_faiscas[asa] = asa   # só para tem_asas_de_ouro(); sem partículas
			continue
		var faiscas := CPUParticles3D.new()
		faiscas.name = "Faiscas"
		faiscas.amount = 30
		faiscas.lifetime = 0.8
		faiscas.local_coords = false
		faiscas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		faiscas.emission_sphere_radius = 0.35
		faiscas.gravity = Vector3(0.0, -1.5, 0.0)
		faiscas.initial_velocity_min = 0.2
		faiscas.initial_velocity_max = 0.8
		faiscas.scale_amount_min = 0.04
		faiscas.scale_amount_max = 0.09
		var bolinha := SphereMesh.new()
		bolinha.radius = 0.5
		bolinha.height = 1.0
		bolinha.radial_segments = 6
		bolinha.rings = 3
		var brilho := StandardMaterial3D.new()
		brilho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		brilho.albedo_color = Paleta.DOURADO_CLARO
		bolinha.material = brilho
		faiscas.mesh = bolinha
		faiscas.top_level = true   # segue a asa por _process (a escala do esqueleto encolheria tudo)
		add_child(faiscas)
		_faiscas[faiscas] = asa
	if not Ajustes.FAISCAS_DAS_ASAS_DE_OURO:
		return
	var luz := OmniLight3D.new()
	luz.name = "LuzDasAsas"
	luz.light_color = Paleta.DOURADO_CLARO
	luz.light_energy = 2.0
	luz.omni_range = 4.0
	luz.position = Vector3(0.0, 1.1, -0.2)
	add_child(luz)


func tem_asas_de_ouro() -> bool:
	return not _faiscas.is_empty()


func _process(_delta: float) -> void:
	for faiscas: Node3D in _faiscas:
		var asa: MeshInstance3D = _faiscas[faiscas]
		if faiscas == asa:
			continue
		faiscas.global_position = asa.global_transform * asa.get_aabb().get_center()


## Liga ou para a animação (a tela inicial para junto com Ajustes.TELA_INICIAL_ANIMADA).
func animar(sim: bool) -> void:
	_arvore.active = sim


## Avança a animação à mão (os testes rodam antes de a árvore de cenas começar).
func avancar(delta: float) -> void:
	_arvore.advance(delta)
