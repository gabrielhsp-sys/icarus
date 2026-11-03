class_name InimigoVoador
extends Area3D
## Base dos inimigos que voam (G-028, tabela em docs/REWORK.md): harpia, grifo, espírito de fogo e
## fênix. Vida e elite em TiposDeInimigo. Todo ataque é anunciado: o estado "mirando" da
## MiraDoGuarda é o aviso (linha vermelha até onde o golpe vai, tremor e som); depois vem o
## ataque e, recarregando, a volta para o ninho. Encostar é um golpe. Pisca a cada flechada,
## mostra a barrinha, estoura e dá dracmas ao cair. Encostar só fere no meio do ataque. A elite tem borda dourada, é maior e aguenta
## mais. O boneco de cera (Alvo) atrai o ataque. Cada tipo muda _ve, _comecar_ataque,
## _mover_atacando e _mover_vigiando.

const COR_DO_OURO := Color(1.0, 0.78, 0.15)
const Estado := MiraDoGuarda.Estado

@export var tipo := "harpia"
@export var elite := false

var vida: VidaDoInimigo
var ataque: MiraDoGuarda
var ninho: Vector3
var atacando := false   ## no meio do golpe (mergulho, investida); depois volta ao ninho
var _icaro: Icaro
var _luz: LuzESombra
var _encostado := false
var _piscando := 0.0
var _renascendo := 0.0
var _tempo := 0.0
var _virado := 1.0
var _asas: Array[Node3D] = []
var _cheio: MeshInstance3D
var _barra: Node3D
var _linha: MeshInstance3D
var _material_da_linha: StandardMaterial3D
var _ponto := Vector3.ZERO      ## onde o alvo está agora (Ícaro ou a isca)
var _alvo_do_ataque := Vector3.ZERO

@onready var _visual: Node3D = $Visual


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	ninho = global_position
	vida = TiposDeInimigo.vida(tipo, elite)
	ataque = MiraDoGuarda.new(_tempo_de_aviso(), _recarga(), Ajustes.MEMORIA_DA_MIRA, Ajustes.TEMPO_PARA_VER)
	if elite:
		_visual.scale *= Ajustes.ESCALA_DA_ELITE
		EstiloToon.aplicar(_visual, COR_DO_OURO, Ajustes.ESPESSURA_DO_CONTORNO * 2.5)
	else:
		EstiloToon.aplicar(_visual)
	for nome in ["Asa_Esq", "Asa_Dir"]:
		var asa := _visual.find_child(nome, true, false) as Node3D
		if asa != null:
			_asas.append(asa)
	_montar_barra()
	_montar_linha()
	_tempo = randf() * TAU


func _physics_process(delta: float) -> void:
	_tempo += delta
	_piscar(delta)
	_bater_asas()
	if _renascendo > 0.0:
		_renascer(delta)
		return
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
		_luz = LuzESombra.da_cena(self)
	if _icaro == null or _luz == null or not Partida.em_andamento:
		return
	var isca := Alvo.isca_perto(get_tree(), global_position, _alcance())
	_ponto = isca.global_position + Vector3(0.0, 0.8, 0.0) if isca != null else _icaro.peito()
	var ve := isca != null or (not _icaro.caido and _ve())
	var antes := ataque.estado
	if not atacando and ataque.passo(delta, ve):
		_alvo_do_ataque = _ponto
		atacando = true
		_comecar_ataque()
	elif ataque.estado != antes and ataque.estado == Estado.MIRANDO:
		Sons.tocar(tipo + "_aviso")
	if atacando:
		atacando = _mover_atacando(delta)
	elif ataque.estado == Estado.MIRANDO:
		_tremer_no_aviso()
	else:
		_mover_vigiando(delta)
	_virar(delta)
	_mostrar_aviso()
	_encostar()


## Quem vê Ícaro: perto e, para a maioria, com ele na luz (cada tipo muda).
func _ve() -> bool:
	return global_position.distance_to(_ponto) <= _alcance()


func _alcance() -> float:
	return Ajustes.ALCANCE_DOS_VOADORES


func _tempo_de_aviso() -> float:
	return Ajustes.TEMPO_DO_AVISO_DOS_VOADORES


func _recarga() -> float:
	return Ajustes.RECARGA_DOS_VOADORES


func _comecar_ataque() -> void:
	pass


## Um quadro do ataque; devolve false quando o golpe acabou.
func _mover_atacando(_delta: float) -> bool:
	return false


## Parado no ar perto do ninho, balançando (ou voltando para ele depois de um ataque).
func _mover_vigiando(delta: float) -> void:
	var alvo := ninho + Vector3(0.0, sin(_tempo * 1.7) * 0.35, 0.0)
	global_position = global_position.move_toward(alvo, Ajustes.VELOCIDADE_DE_VOLTA_DOS_VOADORES * delta)


## Ponto de onde o aviso sai (o meio do corpo).
func centro() -> Vector3:
	return global_position + Vector3(0.0, 0.8, 0.0)


func _tremer_no_aviso() -> void:
	_visual.position = Vector3(randf_range(-0.05, 0.05), randf_range(-0.05, 0.05), 0.0)


## A linha vermelha do aviso, do inimigo até onde o golpe vai, cada vez mais forte.
func _mostrar_aviso() -> void:
	var avisando := ataque.estado == Estado.MIRANDO and not atacando
	if not avisando:
		_visual.position = Vector3.ZERO
	_linha.visible = avisando and Ajustes.MIRA_ANUNCIADA
	if not _linha.visible:
		return
	var de := centro()
	var ate := _fim_da_linha()
	var comprimento := maxf(0.1, de.distance_to(ate))
	_linha.global_position = (de + ate) / 2.0
	_linha.global_basis = Basis(Quaternion(Vector3.UP, (ate - de).normalized())).scaled(Vector3(1.0, comprimento, 1.0))
	var piscar := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
	_material_da_linha.albedo_color = Color(1.0, 0.15, 0.1, lerpf(0.25, 0.9, ataque.progresso()) * (0.7 + 0.3 * piscar))


## Até onde a linha do aviso vai (o grifo marca a faixa inteira; os outros, o alvo).
func _fim_da_linha() -> Vector3:
	return _ponto


func _virar(delta: float) -> void:
	var dx := _ponto.x - global_position.x
	if absf(dx) > 0.3 and not atacando:
		_virado = signf(dx)
	var alvo := (0.0 if _virado > 0.0 else PI) - 0.4 * _virado
	_visual.rotation.y = lerp_angle(_visual.rotation.y, alvo, 1.0 - exp(-8.0 * delta))


func _bater_asas() -> void:
	var rapido := 2.0 if atacando else 1.0
	var a := sin(_tempo * Ajustes.BATIDA_DAS_ASAS_DOS_VOADORES * rapido) * 0.7 + 0.15
	for asa in _asas:
		asa.rotation.x = a if asa.name == "Asa_Esq" else -a


## Encostar dá um golpe (um por encontro) só no meio do ataque, que foi anunciado (G-028:
## todo ataque é anunciado; como o guarda, o voador parado não fere quem passa por ele).
func _encostar() -> void:
	var icaro: Icaro = null
	for corpo in get_overlapping_bodies():
		if corpo is Icaro:
			icaro = corpo
	if icaro != null and not _encostado and atacando:
		icaro.inimigo_encostou()
	_encostado = icaro != null


## Atingido por uma flecha de Ícaro.
func atingido(direcao := Vector3.ZERO) -> void:
	if _renascendo > 0.0:
		return
	match vida.acertar(direcao, _virado):
		VidaDoInimigo.Resultado.FERIDO:
			Sons.tocar("acerto")
			_piscando = Ajustes.TEMPO_DO_PISCAR_DO_INIMIGO
			_atualizar_barra()
		VidaDoInimigo.Resultado.RENASCEU:
			_comecar_renascimento()
		VidaDoInimigo.Resultado.DERRUBADO:
			_cair()


func _cair() -> void:
	Sons.tocar(tipo + "_derrubado")
	if Ajustes.ESTOURO_DO_INIMIGO:
		Efeitos.estouro(centro(), _cor_do_estouro(), 34 if elite else 26, 6.0)
		Efeitos.anel(centro(), COR_DO_OURO if elite else Color(1.0, 1.0, 1.0, 0.9), 2.4 if elite else 2.0)
	var dracmas := TiposDeInimigo.dracmas(tipo, elite)
	Partida.ganhar_dracmas(dracmas)
	Sons.tocar("dracmas")
	Efeitos.numero_flutuante(centro() + Vector3(0.0, 0.6, 0.0), "+%d" % dracmas, COR_DO_OURO)
	Efeitos.hit_stop()
	queue_free()


func _cor_do_estouro() -> Color:
	return Color(0.6, 0.35, 0.65)


## A fênix: some em brasa por TEMPO_DO_RENASCIMENTO_DA_FENIX, sem encostar nem levar flecha.
func _comecar_renascimento() -> void:
	_renascendo = Ajustes.TEMPO_DO_RENASCIMENTO_DA_FENIX
	atacando = false
	ataque = MiraDoGuarda.new(_tempo_de_aviso(), _recarga(), Ajustes.MEMORIA_DA_MIRA, Ajustes.TEMPO_PARA_VER)
	_visual.visible = false
	_linha.visible = false
	remove_from_group(Inimigo.GRUPO)
	Sons.tocar("fenix_cinzas")
	if Ajustes.ESTOURO_DO_INIMIGO:
		Efeitos.estouro(centro(), Color(1.0, 0.45, 0.08), 30, 3.0)
	_atualizar_barra()


func _renascer(delta: float) -> void:
	_renascendo -= delta
	if _renascendo > 0.0:
		return
	_visual.visible = true
	add_to_group(Inimigo.GRUPO)
	Sons.tocar("fenix_renasce")
	Efeitos.anel(centro(), Color(1.0, 0.6, 0.15, 0.95), 3.0)


## Renascendo (o teste de fumaça olha isto).
func renascendo() -> bool:
	return _renascendo > 0.0


func _piscar(delta: float) -> void:
	if _piscando <= 0.0:
		return
	_piscando -= delta
	_visual.visible = _piscando <= 0.0 or fmod(_piscando, 0.1) < 0.05


func _montar_barra() -> void:
	_barra = Node3D.new()
	_barra.position = Vector3(0.0, 2.1, 0.4)
	add_child(_barra)
	var fundo := MeshInstance3D.new()
	fundo.mesh = _quad(Vector2(0.9, 0.16), Color(0.09, 0.05, 0.04))
	_barra.add_child(fundo)
	_cheio = MeshInstance3D.new()
	_cheio.mesh = _quad(Vector2(0.8, 0.09), COR_DO_OURO if elite else Color(0.85, 0.2, 0.12))
	_cheio.position.z = 0.01
	_barra.add_child(_cheio)
	_barra.visible = vida.mostra_barra()


func _atualizar_barra() -> void:
	_cheio.scale.x = vida.fracao()
	_cheio.position.x = -0.4 * (1.0 - vida.fracao())


func _quad(tamanho: Vector2, cor: Color) -> QuadMesh:
	var malha := QuadMesh.new()
	malha.size = tamanho
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = cor
	malha.material = material
	return malha


func _montar_linha() -> void:
	_linha = MeshInstance3D.new()
	_linha.top_level = true
	var malha := CylinderMesh.new()
	malha.top_radius = 0.04
	malha.bottom_radius = 0.04
	malha.height = 1.0
	malha.radial_segments = 6
	malha.rings = 1
	_linha.mesh = malha
	_material_da_linha = StandardMaterial3D.new()
	_material_da_linha.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material_da_linha.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_linha.material_override = _material_da_linha
	_linha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_linha.visible = false
	add_child(_linha)
