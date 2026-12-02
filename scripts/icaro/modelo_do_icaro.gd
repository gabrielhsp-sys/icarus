class_name ModeloDoIcaro
extends Node3D
## O modelo de Ícaro (assets/models/icaro_novo.glb), usado no jogo, na tela inicial e no Voo de Ouro.
## A escala e o deslocamento ficam no filho Modelo, para o modelo ter a altura da colisão (1,6)
## com os pés na origem; a raiz fica livre para quem a usa mexer na escala e na rotação.
## Os clipes (Parado, Andar, Subindo, Caindo, Planar) são os do .glb; nenhum é feito ou completado
## por script. 2026-11-27 (G-083): o modelo novo de Gabriel (Icaro.blend de 27/11) com os clipes do
## icaro.glb convertidos para o repouso novo, o mesmo movimento (teste_icaro_novo); o icaro.glb fica
## no repositório como oráculo do teste, e o icaro_animado.glb, fora de uso.

const ASAS := ["Asa_Dir", "Asa_Esq"]   ## as malhas das asas

var _clipe := ""
var _faiscas := {}   ## partículas -> a asa que elas seguem

@onready var _animacoes: AnimationPlayer = $Modelo/AnimationPlayer


## Os clipes vêm do .glb sem repetição; os cinco foram feitos para tocar em loop. Ligado aqui,
## e não nas configurações de importação, porque o Godot grava milhares de linhas de padrões
## no .import ao mudar uma opção de animação.
func _ready() -> void:
	for nome in AnimacaoDoIcaro.TODOS:
		_animacoes.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_por_a_referencia_da_mistura()


## 2026-12-02 (bug do A/D): a mistura entre clipes do Godot soma o giro de cada clipe a partir do
## RESET da biblioteca e, sem ele, a partir do giro zero. As peças espelhadas do modelo novo
## (Braço_Esq, Perna_Esq, G-083) ficam perto de 180°, onde o caminho curto vira de lado: no meio da
## troca de direção (Andar -> Parado -> Andar) o braço e a perna davam a volta e levantavam, até 172°
## fora do caminho entre as duas poses. Este RESET só dá a pose de referência da mistura, com o primeiro
## quadro do Parado (uma chave por trilha); nunca toca, e os clipes não mudam.
func _por_a_referencia_da_mistura() -> void:
	var biblioteca := _animacoes.get_animation_library("")
	if biblioteca.has_animation("RESET"):
		return
	var parado := _animacoes.get_animation(AnimacaoDoIcaro.PARADO)
	var reset := Animation.new()
	for t in parado.get_track_count():
		var trilha := reset.add_track(parado.track_get_type(t))
		reset.track_set_path(trilha, parado.track_get_path(t))
		reset.track_insert_key(trilha, 0.0, parado.track_get_key_value(t, 0))
	biblioteca.add_animation("RESET", reset)


## Toca o clipe; se ele já está tocando, não faz nada, para não reiniciar a animação a cada quadro.
## A troca mistura os dois clipes por um instante: a troca seca pulava a pose no topo do salto.
## `velocidade` toca o clipe mais rápido (o voo de ouro bate as asas com o Subindo; 1 = como veio).
func tocar(clipe: String, velocidade := 1.0) -> void:
	_animacoes.speed_scale = velocidade
	if clipe != _clipe:
		_clipe = clipe
		_animacoes.play(clipe, Ajustes.TRANSICAO_ENTRE_CLIPES)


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
		faiscas.top_level = true   # segue a asa por _process (a escala do modelo encolheria tudo)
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
